/** The Durable Object `WorldRoom`: the one room every online player of Toon Tale is in
 * (docs/ONLINE_PROTOCOL.md). It wraps the pure room logic (room.mjs) with the WebSocket
 * Hibernation API, so an idle room costs nothing:
 *
 * - each socket is accepted with ctx.acceptWebSocket and carries an attachment
 *   (serializeAttachment) with its connection key, account and the player record the
 *   room exports (last hello / look / zone, online-since, party, zone host and world
 *   host last sent, stall), so it survives hibernation; positions come back with the
 *   next `state` frame;
 * - when the object wakes up (the constructor runs again) the room is rebuilt from
 *   ctx.getWebSockets() and their attachments (zone hosts from the players' zones, the
 *   world host from who has been online the longest);
 * - an alarm every 10 s while anyone is connected drops sockets silent for 30 s;
 * - the parties are also kept in storage (key PARTIES_KEY), so a party outlives the
 *   object restarting (a deploy, an eviction): its members are "away" until they
 *   reconnect (Room PARTY_GRACE_MS);
 * - so are the field bosses' last kills (key BOSSES_KEY, Room boss_kill) and the maze's
 *   weekly board of the real players' kills (key MAZE_KEY, Room maze_kill / maze_down);
 * - and a finished trade until both games acknowledged it (a key each, DEAL_PREFIX + id,
 *   Room trade_ack);
 * - and the players' friends (a key per account that has any, FRIEND_PREFIX + account id,
 *   Room friend_req): written when a list changes and when the player leaves.
 *
 * A plain class (no `cloudflare:workers` import) so node can load worker.mjs and test it.
 * The Worker (worker.mjs) checks the session cookie and forwards the upgrade request with
 * x-toon-user-id / x-toon-username; nothing else reaches this object. */
import {Room} from './room.mjs';

export const ALARM_MS = 10_000;
export const PARTIES_KEY = 'parties';
export const BOSSES_KEY = 'bosses';
export const MAZE_KEY = 'maze';
export const AI_STALLS_KEY = 'ai_stalls';
export const DEAL_PREFIX = 'deal:';
export const FRIEND_PREFIX = 'friend:';
// serializeAttachment holds at most 2,048 bytes.
const ATTACHMENT_BYTES = 2000;
const ENCODER = new TextEncoder();

function jsonResponse(body, status = 200) {
  return new Response(JSON.stringify(body), {status, headers: {'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store'}});
}

function socketOf(ws) {
  return {
    send(text) {ws.send(text);},
    close(code, reason) {ws.close(code, reason);},
  };
}

/** The record cut to the attachment limit: the stall goes first, then the look. */
export function fitAttachment(record) {
  const size = value => ENCODER.encode(JSON.stringify(value)).length;
  if (size(record) <= ATTACHMENT_BYTES) return record;
  const smaller = {...record, stall: null};
  if (size(smaller) <= ATTACHMENT_BYTES) return smaller;
  if (smaller.p) smaller.p = {...smaller.p, look: {}};
  if (size(smaller) <= ATTACHMENT_BYTES) return smaller;
  return {k: record.k, id: record.id, user: record.user, at: record.at, on: record.on, wh: record.wh, ak: record.ak, party: record.party, host: record.host};
}

export class WorldRoom {
  constructor(ctx, env, {now} = {}) {
    this.ctx = ctx;
    this.env = env;
    this.room = new Room(now ? {now} : {});
    this.sockets = new Map();   // key -> WebSocket
    this.keys = new WeakMap();  // WebSocket -> key
    if (typeof ctx.blockConcurrencyWhile === 'function' && ctx.storage?.get) {
      ctx.blockConcurrencyWhile(async () => {
        let saved = null;
        try {saved = await ctx.storage.get(PARTIES_KEY);} catch {}
        this.room.importParties(saved);
        let bosses = null;
        try {bosses = await ctx.storage.get(BOSSES_KEY);} catch {}
        this.room.importBosses(bosses);
        let maze = null;
        try {maze = await ctx.storage.get(MAZE_KEY);} catch {}
        this.room.importMaze(maze);
        let sold = null;
        try {sold = await ctx.storage.get(AI_STALLS_KEY);} catch {}
        this.room.importAiSold(sold);
        let deals = null;
        try {deals = await ctx.storage.list?.({prefix: DEAL_PREFIX});} catch {}
        this.room.importDeals(deals ? [...deals.values()] : null);
        await this.loadFriends();
        this.wake();
      });
    } else {
      this.wake();
    }
  }

  /** The players' friends. Until they could be read the room does without them (friendsOn):
   * lists begun from nothing would be stored over the real ones. The alarm tries again. */
  async loadFriends() {
    this.room.friendsOn = false;
    let books = null;
    try {books = await this.ctx.storage.list?.({prefix: FRIEND_PREFIX});} catch {return;}
    this.room.importFriends(books ? [...books.values()] : null);
  }

  /** Rebuilds the room from the sockets that survived (hibernation). */
  wake() {
    const ctx = this.ctx;
    for (const ws of ctx.getWebSockets()) {
      let record = null;
      try {record = ws.deserializeAttachment();} catch {}
      if (!record?.k || !record.id) {
        try {ws.close(1011, 'lost');} catch {}
        continue;
      }
      this.track(record.k, ws);
      this.room.restore(record.k, socketOf(ws), record);
    }
    this.room.finishRestore();
    this.flush();
  }

  track(key, ws) {
    this.sockets.set(key, ws);
    this.keys.set(ws, key);
  }

  keyOf(ws) {
    let key = this.keys.get(ws);
    if (key === undefined) {
      try {key = ws.deserializeAttachment()?.k;} catch {}
      if (key) this.keys.set(ws, key);
    }
    return key;
  }

  async fetch(request) {
    const url = new URL(request.url);
    if (url.pathname.endsWith('/status')) return jsonResponse({online: this.room.count});
    if ((request.headers.get('upgrade') ?? '').toLowerCase() !== 'websocket') {
      return jsonResponse({error: {code: 'upgrade_required', message: 'Open a WebSocket.'}}, 426);
    }
    const id = request.headers.get('x-toon-user-id');
    const user = request.headers.get('x-toon-username');
    if (!id || !user) return jsonResponse({error: {code: 'not_authenticated', message: 'Sign in to your game account.'}}, 401);
    // eslint-disable-next-line no-undef
    const [client, server] = Object.values(new WebSocketPair());
    this.ctx.acceptWebSocket(server);
    this.accept(server, id, user);
    await this.ensureAlarm();
    return new Response(null, {status: 101, webSocket: client});
  }

  /** An accepted server-side socket joins the room. */
  accept(ws, id, user) {
    const key = crypto.randomUUID();
    ws.serializeAttachment({k: key, id, user, at: Date.now()});
    this.track(key, ws);
    this.room.connect(key, socketOf(ws), {id, user});
    this.flush();
  }

  async webSocketMessage(ws, message) {
    const key = this.keyOf(ws);
    if (!key) return;
    this.room.message(key, typeof message === 'string' ? message : null);
    this.flush();
  }

  async webSocketClose(ws, code, reason) {
    this.gone(ws);
    try {ws.close(code === 1005 || code === 1006 ? 1000 : code, reason);} catch {}
  }

  async webSocketError(ws) {
    this.gone(ws);
  }

  gone(ws) {
    const key = this.keyOf(ws);
    if (!key) return;
    this.room.close(key);
    this.sockets.delete(key);
    this.flush();
  }

  async alarm() {
    if (!this.room.friendsOn) await this.loadFriends();
    this.room.tick();
    this.flush();
    if (this.room.count || this.room.parties.size) await this.ctx.storage.setAlarm(Date.now() + ALARM_MS);
  }

  async ensureAlarm() {
    if (await this.ctx.storage.getAlarm() == null) await this.ctx.storage.setAlarm(Date.now() + ALARM_MS);
  }

  /** Stores the changed records with their sockets and forgets sockets the room closed. */
  flush() {
    for (const key of this.room.takeDirty()) {
      const ws = this.sockets.get(key);
      const record = this.room.exportSession(key);
      if (!ws || !record) continue;
      try {ws.serializeAttachment(fitAttachment(record));} catch {}
    }
    for (const key of this.sockets.keys()) if (!this.room.byKey.has(key)) this.sockets.delete(key);
    if (this.room.partiesChanged) {
      this.room.partiesChanged = false;
      try {this.ctx.storage?.put?.(PARTIES_KEY, this.room.exportParties())?.catch?.(() => {});} catch {}
    }
    if (this.room.bossesChanged) {
      this.room.bossesChanged = false;
      try {this.ctx.storage?.put?.(BOSSES_KEY, this.room.exportBosses())?.catch?.(() => {});} catch {}
    }
    if (this.room.aiSoldChanged) {
      this.room.aiSoldChanged = false;
      try {this.ctx.storage?.put?.(AI_STALLS_KEY, this.room.exportAiSold())?.catch?.(() => {});} catch {}
    }
    for (const id of this.room.dealsChanged) {
      const deal = this.room.deals.get(id);
      try {
        if (deal) this.ctx.storage?.put?.(DEAL_PREFIX + id, deal)?.catch?.(() => {});
        else this.ctx.storage?.delete?.(DEAL_PREFIX + id)?.catch?.(() => {});
      } catch {}
    }
    this.room.dealsChanged.clear();
    for (const id of this.room.friendsChanged) {
      const book = this.room.exportFriends(id);
      try {
        if (book) this.ctx.storage?.put?.(FRIEND_PREFIX + id, book)?.catch?.(() => {});
        else this.ctx.storage?.delete?.(FRIEND_PREFIX + id)?.catch?.(() => {});
      } catch {}
    }
    this.room.friendsChanged.clear();
    if (this.room.mazeChanged) {
      this.room.mazeChanged = false;
      try {this.ctx.storage?.put?.(MAZE_KEY, this.room.exportMaze())?.catch?.(() => {});} catch {}
    }
  }
}
