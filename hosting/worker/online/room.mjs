/** The online world of Toon Tale (docs/ONLINE_PROTOCOL.md), without any Cloudflare API so
 * plain node can test it. hosting/worker/online/world_room.mjs wraps it in the Durable
 * Object `WorldRoom`.
 *
 * A connection is a `key` (unique per socket) plus a socket object with send(text) and
 * close(code, reason). The account (`id`, `user`) comes from the Worker's session check;
 * every `from` / `user` / `id` the room sends out is taken from the connection, never
 * from the frame. The room keeps who is online, their last hello / state / look, the
 * parties, the zone hosts (zone-wide in open zones, per party in INSTANCED_ZONES), the
 * world host (AI world chat), trades, duels, guild-war invites, the players' stalls and
 * their friends.
 *
 * Persistence: the wrapper reads `takeDirty()` after each call and stores
 * `exportSession(key)` with the socket (hibernation); `restore()` + `finishRestore()`
 * rebuild the room from those records when the object wakes up. */

export const MAX_FRAME_BYTES = 8192;
export const FRAMES_PER_SECOND = 30;
export const IDLE_MS = 30_000;
export const CHAT_MAX = 120;
export const NAME_MAX = 16;
export const PARTY_MAX = 5;
export const ASK_MS = 60_000;          // party invites, trade and duel requests stay valid this long
export const VIEW_MS = 5 * 60_000;     // a stall viewer gets pushed updates this long
export const BUY_MS = 60_000;          // a stall purchase waits this long for the seller
// A party member whose connection drops (phone locked, app switched, network blip, the
// room restarting) keeps its place this long; it is back in the party on reconnect.
export const PARTY_GRACE_MS = 15 * 60_000;
const MAX_LOTS = 40;
const MAX_TRADE_ITEMS = 30;
const MAX_GOLD = 1_000_000_000_000;
const TICK_EVERY_MS = 5_000;
// Zones played per party (Shared combat); every other zone is open: one host serves
// everyone in it (Shared world).
// ('arena': the wave arena the game no longer has; clients from before still ask for it.)
export const INSTANCED_ZONES = new Set(['tower', 'pvp', 'guildwar', 'arena', 'raid']);
// A guild league round's room: "guildwar_<round start unix>_<guild id>" (GuildLeague.war_room).
// Played per party like "guildwar", but its host is the member who came in first: the one
// running the round's war keeps it when the leader arrives later (a host change would make
// that war start over).
export const GUILD_ROOM = /^guildwar_[0-9]{9,11}_[0-9]{1,4}$/;
export function isGuildRoom(zone) {
  return typeof zone === 'string' && GUILD_ROOM.test(zone);
}
export function isInstanced(zone) {
  return INSTANCED_ZONES.has(zone) || isGuildRoom(zone);
}
// ai_chat: what one frame of the world host's AI world chat may carry.
export const AI_CHAT_LINES = 8;
export const AI_CHAT_TEXT = 200;
export const AI_SPEAKER_MAX = 24;

// boss_kill: the field bosses' last kills (BossWorld in the game), per open zone.
export const BOSS_ZONE = /^[a-z0-9_]{1,48}$/;
export const BOSS_GAP_MS = 30_000;          // the shortest respawn is a minute
export const BOSS_KEEP_MS = 60 * 60_000;    // older kills are forgotten (respawns are minutes)
export const BOSS_ZONES_MAX = 64;

// ai_stall_buy: the lots bought from the world players' market stalls (StallStock in the
// game: the same goods on every game), "keeper|window|lot", so a lot one player bought is
// gone for everyone until the keeper restocks (a window is 2 hours).
export const AI_STALL_KEY = /^[^|\n]{1,24}\|\d{1,9}\|\d{1,3}$/;
export const AI_STALL_KEEP_MS = 3 * 60 * 60_000;
export const AI_STALL_MAX = 4000;

// เขาวงกตหนึ่งในใต้หล้า (MazeWar in the game): the free-for-all zone and its weekly board of
// the real players' kills (the world players' are worked out by every game alike).
export const MAZE_ZONE = 'maze_war';
export const MAZE_NAMES_MAX = 256;
export const MAZE_CREDIT_GAP_MS = 1_500;   // one player's kills at most this often
export const MAZE_REKILL_MS = 60_000;      // the same killer on the same victim (MazeWar.REKILL_GAP)
export const MAZE_HITS_PER_SECOND = 15;
export const MAZE_HIT_MAX = 1e9;
export const MAZE_CHAMPS_MAX = 12;
/** The world's opening (WorldPlayers.START_UNIX in the game). A game says in its `hello`
 * which opening it knows (`w`): one of an older world (a page left open over the
 * reopening) would bring its old hero, and as a host its old world players and chat, into
 * the new one, so it is told to reload and closed (OLD_WORLD). */
export const START_UNIX = 1798160400;
/** Nothing kept from before it (ms) is shown: maze kills, boss kills, stall lots. */
export const MAZE_OPEN_MS = START_UNIX * 1000;
export const OLD_WORLD = 'old_world';
const DAY_MS = 86_400_000;
const TZ_MS = 7 * 3_600_000;
/** The week index of unix ms `ms`: weeks from Monday 00:00 Thai time (GuildLeague.week_of). */
export function mazeWeek(ms) {
  return Math.floor((Math.floor((ms + TZ_MS) / DAY_MS) + 3) / 7);
}

/** A finished trade (`trade_done`) is kept until both games said they have it in their save
 * (`trade_ack`): a phone whose line died just then gets it again on its next hello. */
export const DEAL_KEEP_MS = 7 * DAY_MS;
export const DEAL_MAX = 500;
/** How long after a trade one side's "I no longer have it" still takes the other's back. */
export const DEAL_UNDO_MS = 10 * 60_000;

/** Friends (friend_req / friend_answer / friend_del): real players' accounts, each list this
 * long, and this many asks waiting each way; an ask nobody answers goes after its month. */
export const FRIENDS_MAX = 100;
export const FRIEND_ASKS_MAX = 50;
export const FRIEND_ASK_KEEP_MS = 30 * DAY_MS;
/** New asks one account may make in an hour. Every change of the lists is a storage write
 * and starts with an ask, so one game asking and taking back in a loop cannot use up the
 * day's writes of the whole room (free tier). */
export const FRIEND_ASKS_PER_HOUR = 100;

export const CLOSE_ELSEWHERE = 4000;
export const CLOSE_IDLE = 4001;

const ERRORS = {
  not_online: 'ผู้เล่นคนนี้ไม่ได้ออนไลน์อยู่',
  self: 'ทำกับตัวเองไม่ได้',
  no_party: 'ยังไม่ได้อยู่ในปาร์ตี้',
  party_full: `ปาร์ตี้เต็มแล้ว (${PARTY_MAX} คน)`,
  in_party: 'ผู้เล่นคนนี้อยู่ในปาร์ตี้อื่นอยู่แล้ว',
  same_party: 'ผู้เล่นคนนี้อยู่ในปาร์ตี้เดียวกันแล้ว',
  not_leader: 'เฉพาะหัวหน้าปาร์ตี้เท่านั้น',
  no_invite: 'คำเชิญหมดอายุแล้ว',
  no_request: 'คำขอหมดอายุแล้ว',
  busy: 'ผู้เล่นคนนี้กำลังเทรดหรือดวลอยู่',
  no_trade: 'ไม่ได้เทรดอยู่',
  not_locked: 'ต้องล็อกทั้งสองฝ่ายก่อนยืนยัน',
  no_stall: 'ผู้เล่นคนนี้ไม่ได้เปิดแผงขายของ',
  too_large: 'ข้อมูลใหญ่เกินไป',
  friend_gone: 'ผู้เล่นไม่ได้ออนไลน์ หรือคำขอเป็นเพื่อนไม่มีแล้ว',
  friend_already: 'เป็นเพื่อนกันอยู่แล้ว',
  friend_full: `รายชื่อเพื่อนเต็มแล้ว ของคุณหรือของอีกฝ่าย (${FRIENDS_MAX} คน)`,
  friend_asks_full: 'คำขอเป็นเพื่อนที่รอตอบมีมากเกินไปแล้ว ไว้ลองใหม่ภายหลัง',
};

const dict = value => value !== null && typeof value === 'object' && !Array.isArray(value);

/** A string without control characters, trimmed, at most `max` characters. */
function str(value, max) {
  if (typeof value !== 'string') return '';
  // eslint-disable-next-line no-control-regex
  return [...value.replace(/[\u0000-\u001f\u007f]/g, ' ').trim()].slice(0, max).join('');
}

const finite = value => typeof value === 'number' && Number.isFinite(value);

/** Kept from before the world opened, now that it is open (both ms). */
const oldWorld = (at, now) => now >= MAZE_OPEN_MS && at < MAZE_OPEN_MS;

function int(value, min, max, fallback) {
  return Number.isInteger(value) && value >= min && value <= max ? value : fallback;
}

function vec3(value) {
  return Array.isArray(value) && value.length === 3 && value.every(finite) ? value.slice() : null;
}

/** An id the client names (a player id, a lot): a short string or an integer. */
function ref(value) {
  if (typeof value === 'string') return str(value, 64);
  if (Number.isSafeInteger(value)) return value;
  return null;
}

const idOf = value => (typeof value === 'string' ? str(value, 64) : Number.isSafeInteger(value) ? String(value) : '');

/** Lists with nobody in them (Room.friends): not kept. */
const noFriends = book => !book.friends.size && !book.asks.size && !book.asked.size;

function frameTooLarge(text) {
  if (text.length > MAX_FRAME_BYTES) return true;          // every UTF-16 unit is >= 1 UTF-8 byte
  if (text.length * 3 <= MAX_FRAME_BYTES) return false;    // and at most 3
  return new TextEncoder().encode(text).length > MAX_FRAME_BYTES;
}

function randomId() {
  return Math.random().toString(36).slice(2, 10) + Date.now().toString(36).slice(-4);
}

export class Room {
  constructor({now = () => Date.now()} = {}) {
    this.now = now;
    this.byKey = new Map();      // key -> session
    this.byId = new Map();       // account id -> session
    this.parties = new Map();    // party id -> {id, leader, members:[id], away:{id: since}, gw}
    this.partiesChanged = false; // the wrapper stores the parties when set
    this.invites = new Map();    // target id -> Map(from id -> time)   party invites
    this.tradeAsks = new Map();  // target id -> Map(from id -> time)
    this.duelAsks = new Map();   // target id -> Map(from id -> time)
    this.trades = new Map();     // id -> trade (both sides point at the same object)
    this.duels = new Map();      // id -> opponent id
    this.stalls = new Map();     // seller id -> lots
    this.viewers = new Map();    // seller id -> Map(viewer id -> time)
    this.buys = new Map();       // seller id -> Map(buyer + lot -> {buyer, lot, price, at})
    this.dirty = new Set();      // keys whose exported record changed
    this.seq = 0;
    this.lastTick = 0;
    this.bosses = new Map();     // zone -> {at, name}: the last kill of its field boss (BossWorld)
    this.bossesChanged = false;  // the wrapper stores the bosses when set
    this.aiSold = new Map();     // "keeper|window|lot" -> when it was bought (ms)
    this.aiSoldChanged = false;  // the wrapper stores them when set
    // The maze's week: {week, board: Map name -> {kills, at}, champs: [{week, name, kills}]}.
    this.maze = {week: mazeWeek(this.now()), board: new Map(), champs: []};
    this.mazeChanged = false;    // the wrapper stores the maze's board when set
    this.mazeCredit = new Map(); // credited id -> last credit (ms)
    this.mazePairs = new Map();  // "killer|victim" -> last kill (ms)
    this.mazeHits = new Map();   // sender id -> {sec, n}
    // Finished trades not yet taken by both: deal id -> {id, at, ab: [a, b], hero, give, owed, acks}
    // (hero / give / owed by account id; owed: 'done' | 'undo', gone once acknowledged; acks:
    // whose game acknowledges at all).
    this.deals = new Map();
    this.dealsChanged = new Set(); // ids of the deals the wrapper has to store (or delete)
    this.lastDeal = 0;
    // Account id -> {friends: Set(id), asks: Map(from -> at), asked: Map(to -> at), card: {name,
    // cls, level, stars, seen}}: only accounts with a friend or an ask. Both sides of a
    // friendship or an ask hold it, so whoever is in a list has a card.
    this.friends = new Map();
    this.friendsChanged = new Set(); // ids of the accounts the wrapper has to store (or delete)
    this.friendsOn = true;           // false while the wrapper could not read them
    this.friendRate = new Map();     // asker id -> {hour, n}: its new asks this hour
  }

  /** Connected sockets (one per account). */
  get count() {return this.byKey.size;}

  // ---------------------------------------------------------------- connections

  connect(key, socket, {id, user}) {
    id = String(id);
    this.pruneFriendAsks();   // nobody ticks an empty room: asks may have run out meanwhile
    const old = this.byId.get(id);
    const session = {
      key, socket, id, user: String(user), at: this.now(), lastSeen: this.now(), rate: {sec: -1, count: 0},
      player: null, partyId: null, zoneSeq: 0, sentHost: {zone: null, id: null},
      since: this.now(),     // online since (world host election); kept by a second socket
      sentWhost: undefined,  // the last whost id this socket got
    };
    if (old) {
      // Same account on a new socket: the old one is told and closed; the player keeps
      // its place, party and stall, but trades, duels and purchases in flight end.
      this.send(old, {t: 'kicked', reason: 'elsewhere'});
      this.endActivities(old);
      this.byKey.delete(old.key);
      this.dirty.delete(old.key);
      try {old.socket.close(CLOSE_ELSEWHERE, 'elsewhere');} catch {}
      Object.assign(session, {player: old.player, partyId: old.partyId, zoneSeq: old.zoneSeq, since: old.since});
    }
    this.byKey.set(key, session);
    this.byId.set(id, session);
    let rejoined = null;
    if (!old) {
      // Back within the grace: the party it dropped out of takes it back.
      for (const party of this.parties.values()) {
        if (party.members.includes(id) && party.away[id] !== undefined) {
          delete party.away[id];
          session.partyId = party.id;
          rejoined = party;
          this.partiesChanged = true;
          break;
        }
      }
    }
    this.dirty.add(key);
    this.send(session, {t: 'welcome', you: {id, user: session.user}, players: this.playerList(id), party: this.partyView(session.partyId)});
    if (this.friendsOn) this.sendFriends(id);   // empty too: the game learns this server has friends
    if (this.bosses.size) this.send(session, {t: 'boss_state', bosses: this.bossList()});
    if (this.aiSold.size) this.send(session, {t: 'ai_stall_state', keys: [...this.aiSold.keys()]});
    this.mazeRoll();
    if (this.maze.board.size) this.send(session, this.mazeBoard());
    this.syncWhost();
    if (rejoined) this.sendParty(rejoined);
    if (old || rejoined) this.syncHosts();
    return session;
  }

  /** The socket closed (or errored): everything the player had going ends. */
  close(key) {
    const session = this.byKey.get(key);
    if (session) this.drop(session);
  }

  /** Drops sockets silent for IDLE_MS. Called by the wrapper's alarm and on traffic. */
  tick() {
    const now = this.now();
    this.lastTick = now;
    let dropped = 0;
    for (const session of [...this.byKey.values()]) {
      if (now - session.lastSeen <= IDLE_MS) continue;
      try {session.socket.close(CLOSE_IDLE, 'idle');} catch {}
      this.drop(session);
      dropped++;
    }
    this.prune(now);
    return dropped;
  }

  /** Keys whose record (exportSession) changed since the last call. */
  takeDirty() {
    const keys = [...this.dirty].filter(key => this.byKey.has(key));
    this.dirty.clear();
    return keys;
  }

  /** What must survive hibernation for one connection (JSON-able). */
  exportSession(key) {
    const s = this.byKey.get(key);
    if (!s) return null;
    const party = this.parties.get(s.partyId);
    return {
      k: s.key, id: s.id, user: s.user, at: s.at, on: s.since, p: s.player, zs: s.zoneSeq, host: s.sentHost,
      ...(s.acks ? {ak: 1} : {}),
      ...(s.sentWhost === undefined ? {} : {wh: s.sentWhost}),
      party: party ? {id: party.id, leader: party.leader, members: party.members.slice(), away: {...party.away}} : null,
      stall: this.stalls.get(s.id) ?? null,
    };
  }

  /** Rebuilds one connection from its record after a wake-up (no frames are sent). */
  restore(key, socket, record) {
    const id = String(record.id);
    const old = this.byId.get(id);
    if (old) {
      // Two sockets of one account (the old one was closing): the newer wins.
      if ((old.at ?? 0) > (record.at ?? 0)) {try {socket.close(CLOSE_ELSEWHERE, 'elsewhere');} catch {} return;}
      this.byKey.delete(old.key);
      try {old.socket.close(CLOSE_ELSEWHERE, 'elsewhere');} catch {}
    }
    const now = this.now();
    const session = {
      key, socket, id, user: String(record.user ?? ''), at: record.at ?? now, lastSeen: now, rate: {sec: -1, count: 0},
      player: dict(record.p) ? {...record.p, id, user: String(record.user ?? '')} : null,
      partyId: null, zoneSeq: Number(record.zs) || 0,
      sentHost: dict(record.host) ? {zone: record.host.zone ?? null, id: record.host.id ?? null} : {zone: null, id: null},
      since: finite(record.on) ? record.on : finite(record.at) ? record.at : now,
      sentWhost: record.wh === undefined ? undefined : record.wh === null ? null : String(record.wh),
      acks: record.ak === 1,
    };
    this.seq = Math.max(this.seq, session.zoneSeq);
    if (dict(record.party) && typeof record.party.id === 'string' && Array.isArray(record.party.members)) {
      session.partyId = record.party.id;
      if (!this.parties.has(record.party.id)) {
        const away = {};
        if (dict(record.party.away)) for (const [k, v] of Object.entries(record.party.away)) if (finite(v)) away[String(k)] = v;
        this.parties.set(record.party.id, {id: record.party.id, leader: String(record.party.leader), members: record.party.members.map(String), away, gw: null});
      }
    }
    if (Array.isArray(record.stall)) this.stalls.set(id, record.stall);
    this.byKey.set(key, session);
    this.byId.set(id, session);
  }

  /** After every restore(): members that did not come back are away (PARTY_GRACE_MS to
   * return), then the zone hosts (from the players' zones) and the world host are checked. */
  finishRestore() {
    const now = this.now();
    for (const party of [...this.parties.values()]) {
      const before = JSON.stringify(party.away);
      for (const id of party.members) {
        const s = this.byId.get(id);
        if (s?.partyId === party.id) {
          delete party.away[id];
          if (s.player) s.player.party = party.id;
        } else if (party.away[id] === undefined) {
          party.away[id] = now;
        }
      }
      if (!this.online(party).length && !Object.keys(party.away).length) {this.dissolve(party); continue;}
      this.handOver(party);
      if (JSON.stringify(party.away) !== before) this.sendParty(party);
    }
    for (const s of this.byKey.values()) if (s.player && !s.partyId) s.player.party = null;
    this.syncHosts();
    this.syncWhost();
  }

  // ---------------------------------------------------------------- frames

  message(key, text) {
    const s = this.byKey.get(key);
    if (!s) return;
    const now = this.now();
    s.lastSeen = now;
    if (now - this.lastTick >= TICK_EVERY_MS) this.tick();
    if (!this.byKey.has(key)) return;
    const sec = Math.floor(now / 1000);
    if (s.rate.sec !== sec) {s.rate.sec = sec; s.rate.count = 0;}
    if (++s.rate.count > FRAMES_PER_SECOND) return;
    if (typeof text !== 'string') return;
    if (frameTooLarge(text)) {this.error(s, 'too_large'); return;}
    let msg;
    try {msg = JSON.parse(text);} catch {return;}
    if (!dict(msg) || typeof msg.t !== 'string' || !Object.hasOwn(HANDLERS, msg.t)) return;
    if (!s.player && msg.t !== 'hello' && msg.t !== 'who') return;
    HANDLERS[msg.t].call(this, s, msg);
  }

  // ---------------------------------------------------------------- helpers

  send(s, obj) {
    if (!s) return;
    try {s.socket.send(typeof obj === 'string' ? obj : JSON.stringify(obj));} catch {}
  }

  sendTo(id, obj) {this.send(this.byId.get(id), obj);}

  broadcast(obj, exceptId = null) {
    const text = JSON.stringify(obj);
    for (const s of this.byKey.values()) if (s.id !== exceptId) this.send(s, text);
  }

  error(s, code) {this.send(s, {t: 'error', code, text: ERRORS[code] ?? code});}

  /** A game of an older world: told so (`kicked`) and closed for good (a client does not
   * come back after CLOSE_ELSEWHERE until its page is loaded again). */
  turnAway(s) {
    this.send(s, {t: 'kicked', reason: OLD_WORLD});
    try {s.socket.close(CLOSE_ELSEWHERE, OLD_WORLD);} catch {}
    this.drop(s);
  }

  /** Online, has said hello, and is not me. Sends the error otherwise. */
  target(s, id) {
    if (!id) return null;
    if (id === s.id) {this.error(s, 'self'); return null;}
    const other = this.byId.get(id);
    if (!other?.player) {this.error(s, 'not_online'); return null;}
    return other;
  }

  playerList(exceptId) {
    const list = [];
    for (const s of this.byKey.values()) if (s.player && s.id !== exceptId) list.push(s.player);
    return list;
  }

  partyView(partyId) {
    const party = this.parties.get(partyId);
    return party ? {id: party.id, leader: party.leader, members: party.members.slice(), away: Object.keys(party.away)} : null;
  }

  /** The members of a party connected now. */
  online(party) {return party.members.filter(id => this.byId.get(id)?.partyId === party.id);}

  /** The lead passes to a connected member when the leader is away. */
  handOver(party) {
    if (party.away[party.leader] === undefined) return;
    const here = this.online(party);
    if (here.length) {party.leader = here[0]; party.gw = null;}
  }

  /** Every party, for storage (they survive the room restarting). */
  exportParties() {
    return [...this.parties.values()].map(p => ({id: p.id, leader: p.leader, members: p.members.slice(), away: {...p.away}}));
  }

  /** Parties from storage: every member is away until it reconnects. */
  importParties(list) {
    if (!Array.isArray(list)) return;
    const now = this.now();
    for (const p of list) {
      if (!dict(p) || typeof p.id !== 'string' || !Array.isArray(p.members) || this.parties.has(p.id)) continue;
      const members = p.members.map(String).slice(0, PARTY_MAX);
      if (members.length < 2) continue;
      const away = {};
      for (const id of members) away[id] = dict(p.away) && finite(p.away[id]) ? p.away[id] : now;
      this.parties.set(p.id, {id: p.id, leader: String(p.leader), members, away, gw: null});
    }
  }

  sendParty(party) {
    const text = JSON.stringify({t: 'party', party: this.partyView(party.id)});
    for (const id of party.members) {
      const s = this.byId.get(id);
      this.send(s, text);
      if (s) this.dirty.add(s.key);
    }
  }

  setParty(s, partyId) {
    s.partyId = partyId;
    if (s.player) s.player.party = partyId;
    this.dirty.add(s.key);
  }

  dissolve(party) {
    this.parties.delete(party.id);
    this.partiesChanged = true;
    for (const id of party.members) {
      const s = this.byId.get(id);
      if (s && s.partyId === party.id) {
        this.setParty(s, null);
        this.send(s, {t: 'party', party: null});
      }
    }
  }

  /** Removes a member; the next member leads when the leader goes; a party of one ends. */
  removeFromParty(s) {
    const party = this.parties.get(s.partyId);
    this.setParty(s, null);
    if (!party) return;
    this.send(s, {t: 'party', party: null});
    this.removeMember(party, s.id);
  }

  /** Takes member `id` (connected or away) out of `party`. */
  removeMember(party, id) {
    party.members = party.members.filter(m => m !== id);
    delete party.away[id];
    party.gw?.accepted.delete(id);
    this.partiesChanged = true;
    if (party.members.length < 2) {this.dissolve(party); return;}
    if (party.leader === id) {party.leader = party.members[0]; party.gw = null;}
    this.handOver(party);
    this.sendParty(party);
  }

  /** The connection of a party member dropped: it keeps its place for PARTY_GRACE_MS. */
  markAway(s) {
    const party = this.parties.get(s.partyId);
    if (!party) return;
    party.away[s.id] = this.now();
    party.gw?.accepted.delete(s.id);
    this.partiesChanged = true;
    if (!this.online(party).length) return;
    this.handOver(party);
    this.sendParty(party);
  }

  /** Connected players (with a hello) by zone. */
  zoneGroups() {
    const groups = new Map();
    for (const s of this.byKey.values()) {
      const zone = s.player?.zone;
      if (!zone) continue;
      if (!groups.has(zone)) groups.set(zone, []);
      groups.get(zone).push(s);
    }
    return groups;
  }

  /** The players that share s's monsters and AI world players (s included): everyone in
   * an open zone; the party members in that zone in an instanced one (s alone without a
   * party). `groups` (zoneGroups()) saves the walk when called for many players. */
  served(s, groups = null) {
    const zone = s.player?.zone;
    if (!zone) return [];
    if (!isInstanced(zone)) return (groups ?? this.zoneGroups()).get(zone) ?? [];
    const party = this.parties.get(s.partyId);
    return party ? this.membersInZone(party, zone) : [s];
  }

  /** Who simulates the shared entities of s's zone: in an open zone the player who arrived
   * there first; in an instanced zone the party leader if it is there, else the member who
   * arrived first. Null while fewer than two players share it (play alone). */
  hostFor(s, groups = null) {
    const here = this.served(s, groups);
    if (here.length < 2) return null;
    if (INSTANCED_ZONES.has(s.player.zone)) {
      const party = this.parties.get(s.partyId);
      if (party && here.some(m => m.id === party.leader)) return party.leader;
    }
    return here.reduce((a, b) => (b.zoneSeq < a.zoneSeq ? b : a)).id;
  }

  membersInZone(party, zone) {
    const here = [];
    for (const id of party.members) {
      const m = this.byId.get(id);
      if (m?.player && m.partyId === party.id && m.player.zone === zone) here.push(m);
    }
    return here;
  }

  /** Sends `host {zone, id}` to every player whose (zone, host) changed: a new zone, a new
   * host, the host gone (id null), the first hello. */
  syncHosts() {
    const groups = this.zoneGroups();
    for (const s of this.byKey.values()) {
      const zone = s.player?.zone;
      if (!zone) continue;
      const id = this.hostFor(s, groups);
      const sent = s.sentHost;
      if (sent.id === id && sent.zone === zone) continue;
      s.sentHost = {zone, id};
      this.dirty.add(s.key);
      this.send(s, {t: 'host', zone, id});
    }
  }

  /** The world host (makes the AI world chat): the connected player with a hello online
   * the longest; null when nobody has said hello. */
  worldHost() {
    let best = null;
    for (const s of this.byKey.values()) {
      if (!s.player) continue;
      if (!best || s.since < best.since || (s.since === best.since && s.id < best.id)) best = s;
    }
    return best ? best.id : null;
  }

  /** Sends `whost {id}` to every socket that has not got the current world host yet (a new
   * socket, or the world host changed). */
  syncWhost() {
    const id = this.worldHost();
    const text = JSON.stringify({t: 'whost', id});
    for (const s of this.byKey.values()) {
      if (s.sentWhost === id) continue;
      s.sentWhost = id;
      this.dirty.add(s.key);
      this.send(s, text);
    }
  }

  ask(map, to, from) {
    if (!map.has(to)) map.set(to, new Map());
    map.get(to).set(from, this.now());
  }

  /** Takes a pending ask from `from` to `to`; false when there is none or it expired. */
  takeAsk(map, to, from) {
    const asks = map.get(to);
    const at = asks?.get(from);
    if (at === undefined) return false;
    asks.delete(from);
    if (!asks.size) map.delete(to);
    return this.now() - at <= ASK_MS;
  }

  busy(id) {return this.trades.has(id) || this.duels.has(id);}

  endTrade(id, notify) {
    const trade = this.trades.get(id);
    if (!trade) return;
    this.trades.delete(trade.a);
    this.trades.delete(trade.b);
    if (notify) this.sendTo(trade.a === id ? trade.b : trade.a, {t: 'trade_cancel', from: id});
  }

  /** Both confirmed: each side is told what it gives and gets. A game that acknowledges
   * trades (hello `acks`) is owed the frame until its `trade_ack`. */
  closeDeal(trade) {
    const {a, b} = trade;
    const id = Math.max(this.lastDeal + 1, Math.floor(this.now() / 10));
    this.lastDeal = id;
    const deal = {id, at: this.now(), ab: [a, b], hero: {}, give: {[a]: trade.offer[a], [b]: trade.offer[b]}, owed: {}, acks: []};
    for (const who of deal.ab) {
      const s = this.byId.get(who);
      deal.hero[who] = s?.player?.name ?? '';
      if (!s?.acks) continue;
      deal.owed[who] = 'done';
      deal.acks.push(who);
    }
    if (Object.keys(deal.owed).length && this.deals.size < DEAL_MAX) {
      this.deals.set(id, deal);
      this.dealsChanged.add(id);
    }
    for (const who of deal.ab) this.sendDeal(deal, who, 'done');
  }

  /** `trade_done` or `trade_undo` of `deal` for `who`. */
  sendDeal(deal, who, kind) {
    const other = deal.ab[0] === who ? deal.ab[1] : deal.ab[0];
    this.sendTo(who, {t: `trade_${kind}`, id: deal.id, with: other, name: deal.hero[other], give: deal.give[who], get: deal.give[other]});
  }

  /** What `s` is still owed, to the hero that made the trade. */
  resendDeals(s) {
    if (!s.acks) return;
    for (const deal of this.deals.values()) {
      if (deal.owed[s.id] && deal.hero[s.id] === s.player.name) this.sendDeal(deal, s.id, deal.owed[s.id]);
    }
  }

  /** Finished trades still owed to someone, for storage. */
  importDeals(list) {
    const now = this.now();
    for (const deal of Array.isArray(list) ? list : []) {
      if (!dict(deal) || !Number.isSafeInteger(deal.id) || !finite(deal.at) || !Array.isArray(deal.ab) || !Array.isArray(deal.acks) || !dict(deal.owed) || !dict(deal.give) || !dict(deal.hero)) continue;
      if (now - deal.at > DEAL_KEEP_MS || oldWorld(deal.at, now) || this.deals.size >= DEAL_MAX) {this.dealsChanged.add(deal.id); continue;}
      this.deals.set(deal.id, deal);
      this.lastDeal = Math.max(this.lastDeal, deal.id);
    }
  }

  /** Trades, duels and stall purchases end when a player leaves or reconnects elsewhere. */
  endActivities(s) {
    this.endTrade(s.id, true);
    const foe = this.duels.get(s.id);
    if (foe) {
      this.duels.delete(s.id);
      this.duels.delete(foe);
      this.sendTo(foe, {t: 'duel_over', from: s.id, loser: s.id});
    }
    for (const map of [this.tradeAsks, this.duelAsks, this.invites]) {
      map.delete(s.id);
      for (const asks of map.values()) asks.delete(s.id);
    }
    const buys = this.buys.get(s.id);
    if (buys) {
      for (const buy of buys.values()) this.sendTo(buy.buyer, {t: 'stall_refuse', from: s.id, lot: buy.lot});
      this.buys.delete(s.id);
    }
    for (const sellerBuys of this.buys.values()) {
      for (const [k, buy] of sellerBuys) if (buy.buyer === s.id) sellerBuys.delete(k);
    }
  }

  drop(s) {
    if (this.byKey.get(s.key) !== s) return;
    this.byKey.delete(s.key);
    this.dirty.delete(s.key);
    if (this.byId.get(s.id) !== s) return;
    this.byId.delete(s.id);
    if (s.player && this.friends.has(s.id)) {
      // As its friends see it until it is back; level and last seen are only stored now.
      this.friends.get(s.id).card = this.friendCardOf(s.player);
      this.friendsChanged.add(s.id);
    }
    this.endActivities(s);
    if (s.partyId) this.markAway(s);
    if (this.stalls.delete(s.id)) this.pushStall(s.id, []);
    this.viewers.delete(s.id);
    for (const views of this.viewers.values()) views.delete(s.id);
    if (s.player) this.broadcast({t: 'leave', id: s.id});
    this.syncHosts();
    this.syncWhost();
  }

  pushStall(sellerId, lots) {
    const views = this.viewers.get(sellerId);
    if (!views) return;
    const now = this.now();
    const text = JSON.stringify({t: 'stall', seller: sellerId, lots});
    for (const [viewer, at] of views) {
      if (now - at > VIEW_MS) {views.delete(viewer); continue;}
      this.send(this.byId.get(viewer), text);
    }
  }

  /** Forgets expired asks, viewers and purchases. */
  prune(now) {
    for (const map of [this.invites, this.tradeAsks, this.duelAsks]) {
      for (const [to, asks] of map) {
        for (const [from, at] of asks) if (now - at > ASK_MS) asks.delete(from);
        if (!asks.size) map.delete(to);
      }
    }
    for (const [seller, views] of this.viewers) {
      for (const [viewer, at] of views) if (now - at > VIEW_MS) views.delete(viewer);
      if (!views.size) this.viewers.delete(seller);
    }
    for (const [seller, buys] of this.buys) {
      for (const [k, buy] of buys) if (now - buy.at > BUY_MS) buys.delete(k);
      if (!buys.size) this.buys.delete(seller);
    }
    for (const party of [...this.parties.values()]) {
      for (const [id, since] of Object.entries(party.away)) {
        if (now - since > PARTY_GRACE_MS && this.parties.has(party.id)) this.removeMember(party, id);
      }
    }
    for (const [id, deal] of this.deals) {
      if (now - deal.at > DEAL_KEEP_MS || oldWorld(deal.at, now)) {this.deals.delete(id); this.dealsChanged.add(id);}
    }
    for (const [zone, boss] of this.bosses) {
      if (now - boss.at > BOSS_KEEP_MS || oldWorld(boss.at, now)) {this.bosses.delete(zone); this.bossesChanged = true;}
    }
    for (const [key, at] of this.aiSold) {
      if (now - at > AI_STALL_KEEP_MS || oldWorld(at, now)) {this.aiSold.delete(key); this.aiSoldChanged = true;}
    }
    this.pruneFriendAsks();
    const hour = Math.floor(now / 3_600_000);
    for (const [id, rate] of this.friendRate) if (rate.hour !== hour) this.friendRate.delete(id);
  }

  // ---------------------------------------------------------------- friends

  /** What is kept of a player to show its friends while it is away. */
  friendCardOf(p) {return {name: p.name, cls: p.cls, level: p.level, stars: p.stars, seen: this.now()};}

  /** The account's lists, begun for a player here (`s`) that had none. */
  friendBook(s) {
    if (!this.friends.has(s.id)) this.friends.set(s.id, {friends: new Set(), asks: new Map(), asked: new Map(), card: this.friendCardOf(s.player)});
    return this.friends.get(s.id);
  }

  /** The whole of an account's lists as its game gets them: someone here as it is now, the
   * others by their last card. */
  friendLists(id) {
    const now = this.now();
    const card = who => {
      const p = this.byId.get(who)?.player;
      const c = p ?? this.friends.get(who).card;
      return {id: who, name: c.name, cls: c.cls, level: c.level, stars: c.stars, online: !!p, ago: p ? 0 : Math.max(0, Math.floor((now - c.seen) / 1000))};
    };
    const book = this.friends.get(id);
    return {
      t: 'friends',
      friends: book ? [...book.friends].map(card) : [],
      asks: book ? [...book.asks.keys()].map(card) : [],
      asked: book ? [...book.asked.keys()].map(card) : [],
    };
  }

  sendFriends(id) {
    if (this.byId.has(id)) this.sendTo(id, this.friendLists(id));
  }

  /** The lists of these accounts changed: stored again (an empty one goes), and sent to
   * those connected. */
  friendsTouched(ids) {
    for (const id of ids) {
      const book = this.friends.get(id);
      const p = this.byId.get(id)?.player;
      if (p) book.card = this.friendCardOf(p);
      if (noFriends(book)) this.friends.delete(id);
      this.friendsChanged.add(id);
    }
    for (const id of ids) this.sendFriends(id);
  }

  /** Ends the ask from `from` to `to`. */
  dropFriendAsk(from, to) {
    this.friends.get(to).asks.delete(from);
    this.friends.get(from).asked.delete(to);
  }

  friendsFull(...ids) {return ids.some(id => (this.friends.get(id)?.friends.size ?? 0) >= FRIENDS_MAX);}

  /** `s` says yes to the ask of `from`, who need not be here. */
  befriend(s, from) {
    if (this.friendsFull(s.id, from)) {this.error(s, 'friend_full'); return;}   // the ask waits on
    this.dropFriendAsk(from, s.id);
    this.friends.get(s.id).friends.add(from);
    this.friends.get(from).friends.add(s.id);
    this.friendsTouched([s.id, from]);
  }

  /** Forgets the asks nobody answered in FRIEND_ASK_KEEP_MS. */
  pruneFriendAsks() {
    const now = this.now();
    const touched = new Set();
    for (const [to, book] of this.friends) {
      for (const [from, at] of book.asks) {
        if (now - at <= FRIEND_ASK_KEEP_MS) continue;
        this.dropFriendAsk(from, to);
        touched.add(from).add(to);
      }
    }
    if (touched.size) this.friendsTouched(touched);
  }

  /** One account's lists and card, for storage; null when it has none left. */
  exportFriends(id) {
    const book = this.friends.get(id);
    return book ? {id, friends: [...book.friends], asks: [...book.asks], asked: [...book.asked], card: {...book.card}} : null;
  }

  /** Every account's lists from storage. */
  importFriends(list) {
    const now = this.now();
    for (const rec of Array.isArray(list) ? list : []) {
      if (!dict(rec) || typeof rec.id !== 'string' || !rec.id || !dict(rec.card)) continue;
      const asks = value => new Map((Array.isArray(value) ? value : [])
        .filter(e => Array.isArray(e) && typeof e[0] === 'string' && e[0] !== rec.id && finite(e[1])).map(([id, at]) => [id, Math.min(at, now)]));
      this.friends.set(rec.id, {
        friends: new Set((Array.isArray(rec.friends) ? rec.friends : []).filter(id => typeof id === 'string' && id !== rec.id)),
        asks: asks(rec.asks), asked: asks(rec.asked),
        card: {
          name: str(rec.card.name, NAME_MAX), cls: str(rec.card.cls, 24) || 'warrior', level: int(rec.card.level, 1, 1000, 1),
          stars: int(rec.card.stars, 0, 100_000, 0), seen: finite(rec.card.seen) ? Math.min(rec.card.seen, now) : now,
        },
      });
    }
    // Only what both sides hold counts: whoever is in a list has a card and can be let go.
    const touched = new Set();
    for (const [id, book] of this.friends) {
      for (const [mine, theirs] of [['friends', 'friends'], ['asks', 'asked'], ['asked', 'asks']]) {
        for (const who of book[mine].keys()) if (!this.friends.get(who)?.[theirs].has(id)) {book[mine].delete(who); touched.add(id);}
      }
      if (noFriends(book)) touched.add(id);
    }
    this.friendsOn = true;
    this.friendsTouched(touched);
    this.pruneFriendAsks();
    for (const id of this.byId.keys()) this.sendFriends(id);   // read late: those here have none yet
  }

  /** The lots bought from the world players' stalls, for storage. */
  exportAiSold() {
    return [...this.aiSold].map(([key, at]) => ({key, at}));
  }

  importAiSold(list) {
    if (!Array.isArray(list)) return;
    const now = this.now();
    for (const e of list.slice(0, AI_STALL_MAX)) {
      if (!dict(e) || typeof e.key !== 'string' || !AI_STALL_KEY.test(e.key) || !finite(e.at) || now - e.at > AI_STALL_KEEP_MS || oldWorld(e.at, now)) continue;
      this.aiSold.set(e.key, Math.min(e.at, now));
    }
  }

  /** The field bosses' last kills as the clients get them: how long ago, not when (the
   * clocks of the games need not agree with the server's). */
  bossList() {
    const now = this.now();
    return [...this.bosses].map(([zone, b]) => ({zone, name: b.name, ago: Math.max(0, now - b.at)}));
  }

  /** The bosses, for storage (a kill outlives the room restarting). */
  exportBosses() {
    return [...this.bosses].map(([zone, b]) => ({zone, at: b.at, name: b.name}));
  }

  importBosses(list) {
    if (!Array.isArray(list)) return;
    const now = this.now();
    for (const b of list.slice(0, BOSS_ZONES_MAX)) {
      if (!dict(b) || typeof b.zone !== 'string' || !BOSS_ZONE.test(b.zone) || !finite(b.at) || now - b.at > BOSS_KEEP_MS || oldWorld(b.at, now)) continue;
      this.bosses.set(b.zone, {at: Math.min(b.at, now), name: str(b.name, AI_SPEAKER_MAX)});
    }
  }

  /** A new week (Monday 00:00 Thai time) starts the maze's board again; the old week's
   * first is kept as a champion. */
  mazeRoll() {
    const week = mazeWeek(this.now());
    if (week === this.maze.week) return;
    let top = null;
    for (const [name, e] of this.maze.board) {
      if (e.at < MAZE_OPEN_MS) continue;
      if (!top || e.kills > top.kills || (e.kills === top.kills && e.at < top.at)) top = {name, kills: e.kills, at: e.at};
    }
    if (top) this.maze.champs = [{week: this.maze.week, name: top.name, kills: top.kills}, ...this.maze.champs].slice(0, MAZE_CHAMPS_MAX);
    this.maze.week = week;
    this.maze.board = new Map();
    this.mazePairs.clear();
    this.mazeChanged = true;
  }

  /** The week's board as the clients get it (`ago`: how long since each reached its count). */
  mazeBoard() {
    const now = this.now();
    const rows = [...this.maze.board].filter(([, e]) => e.at >= MAZE_OPEN_MS).map(([name, e]) => ({name, kills: e.kills, ago: Math.max(0, now - e.at)}));
    return {t: 'maze_board', week: this.maze.week, rows, champs: this.maze.champs.filter(c => c.week >= mazeWeek(MAZE_OPEN_MS))};
  }

  /** Credits player `credited` (a session) with a kill of `victim` (a name) in the maze,
   * once per MAZE_CREDIT_GAP_MS and once a MAZE_REKILL_MS per victim; tells everyone but
   * `except` (the sender, whose game counted it already). */
  mazeCredit_(credited, victim, ai, except) {
    const now = this.now();
    if (now < MAZE_OPEN_MS) return;
    this.mazeRoll();
    const last = this.mazeCredit.get(credited.id) ?? -Infinity;
    if (now - last < MAZE_CREDIT_GAP_MS) return;
    const name = str(credited.player?.name || credited.user, AI_SPEAKER_MAX);
    if (!name) return;
    const pair = `${name}|${victim}`;
    if (now - (this.mazePairs.get(pair) ?? -Infinity) < MAZE_REKILL_MS) return;
    const board = this.maze.board;
    if (!board.has(name) && board.size >= MAZE_NAMES_MAX) return;
    this.mazeCredit.set(credited.id, now);
    if (this.mazePairs.size > 512) this.mazePairs.clear();
    this.mazePairs.set(pair, now);
    const e = board.get(name) ?? {kills: 0, at: now};
    e.kills += 1;
    e.at = now;
    board.set(name, e);
    this.mazeChanged = true;
    this.broadcast({t: 'maze_kill', week: this.maze.week, name, kills: e.kills, ago: 0, by: credited.id, victim, ai}, except);
  }

  /** The maze's board, for storage (it outlives the room restarting). */
  exportMaze() {
    return {week: this.maze.week, board: [...this.maze.board].map(([name, e]) => ({name, kills: e.kills, at: e.at})), champs: this.maze.champs.slice()};
  }

  importMaze(saved) {
    if (!dict(saved) || !Number.isSafeInteger(saved.week)) return;
    const board = new Map();
    if (Array.isArray(saved.board)) {
      for (const e of saved.board.slice(0, MAZE_NAMES_MAX)) {
        const name = dict(e) ? str(e.name, AI_SPEAKER_MAX) : '';
        if (name && Number.isSafeInteger(e.kills) && e.kills > 0 && finite(e.at) && e.at >= MAZE_OPEN_MS) board.set(name, {kills: Math.min(e.kills, 1e6), at: e.at});
      }
    }
    const champs = Array.isArray(saved.champs) ? saved.champs.filter(c => dict(c) && Number.isSafeInteger(c.week) && c.week >= mazeWeek(MAZE_OPEN_MS) && str(c.name, AI_SPEAKER_MAX) && Number.isSafeInteger(c.kills))
      .slice(0, MAZE_CHAMPS_MAX).map(c => ({week: c.week, name: str(c.name, AI_SPEAKER_MAX), kills: c.kills})) : [];
    this.maze = {week: saved.week, board, champs};
    this.mazeRoll();
  }

  /** Copies the state fields of a hello / state frame; true when the zone changed. */
  applyState(s, msg) {
    const p = s.player;
    const pos = vec3(msg.pos);
    if (pos) p.pos = pos;
    if (finite(msg.yaw)) p.yaw = msg.yaw;
    if (typeof msg.anim === 'string') p.anim = str(msg.anim, 48);
    if (finite(msg.hp)) p.hp = msg.hp;
    if (finite(msg.max_hp)) p.max_hp = msg.max_hp;
    if (typeof msg.mount === 'string') p.mount = str(msg.mount, 48);
    else if (typeof msg.mount === 'boolean' || msg.mount === null || finite(msg.mount)) p.mount = msg.mount;
    const zone = typeof msg.zone === 'string' ? str(msg.zone, 64) : '';
    if (zone && zone !== p.zone) {
      p.zone = zone;
      s.zoneSeq = ++this.seq;
      this.dirty.add(s.key);
      return true;
    }
    return false;
  }
}

function sanitizeLots(value) {
  if (!Array.isArray(value)) return [];
  const lots = [];
  for (const entry of value.slice(0, MAX_LOTS)) {
    if (!dict(entry) || !dict(entry.item)) continue;
    const lot = ref(entry.lot);
    const price = int(entry.price, 0, MAX_GOLD, null);
    if (lot === null || lot === '' || price === null) continue;
    lots.push({lot, item: entry.item, price});
  }
  return lots;
}

/** An ai_chat line colour: a short string ("#ffcc00", "gold") or [r, g, b(, a)] numbers. */
function aiColor(value) {
  if (typeof value === 'string') return str(value, 16) || null;
  if (Array.isArray(value) && (value.length === 3 || value.length === 4) && value.every(finite)) return value.slice();
  return null;
}

/** The pets a player may show (PetData.ORDER in the game); anything else shows none. */
export const PETS = ['fire', 'water', 'earth'];

/** A pet id from a client frame: one of PETS, else '' (no pet shown). */
export function petId(value) {
  return typeof value === 'string' && PETS.includes(value) ? value : '';
}

/** The skills each pet may cast (PetData.PETS[id].skills in the game; a test keeps the two
 * the same): a `pet_act` names one of its owner's pet's, or "a" for a plain attack. */
export const PET_SKILLS = {
  fire: ['fireball', 'flame_bite', 'flame_breath', 'fire_burst', 'rally', 'fire_armor', 'mini_meteor', 'inferno'],
  water: ['water_jet', 'bubble', 'owner_heal', 'water_shield', 'wave', 'whirlpool', 'cleansing_rain', 'tsunami'],
  earth: ['rock_throw', 'root_bind', 'stone_wall', 'quake', 'earth_spikes', 'nature_power', 'stone_armor', 'mountain_fall'],
};
/** Most `pet_act` frames a player's pet may send in one second (the rest are dropped). */
export const PET_ACTS_PER_SECOND = 4;
/** No pets in the 1v1 duels and the guild war (PetData.allowed_in). */
export const NO_PET_ZONES = new Set(['pvp', 'guildwar']);
const PET_EID_MAX = 2 ** 31 - 1;
const PET_POINT_MAX = 5000;

/** A pet_act hit point [x, z] (flat, metres, 0.1 m steps), or null. */
function petPoint(value) {
  if (!Array.isArray(value) || value.length !== 2 || !value.every(finite)) return null;
  if (value.some(v => Math.abs(v) > PET_POINT_MAX)) return null;
  return value.map(v => Math.round(v * 10) / 10);
}

/** `announce`: a player's jackpot drop or rare-dragon kill, told to everyone online
 * (Announcer in the game). The frame carries no text: only a kind, what it is (one of
 * the kind's fixed words), the class of a gear piece and the zone; every client writes
 * the line itself from those, with the name the server knows the sender by. So it cannot
 * be used to push words, markup or another player's name at anyone. */
export const ANNOUNCE_KINDS = {
  jackpot: ['', 'weapon', 'wings', 'fragment', 'egg', 'chest'],
  rare: ['slain'],
};
/** Only from a zone that has such news (SkyIsleData.ID), by a player standing in it ... */
export const ANNOUNCE_ZONES = new Set(['sky_dragon_isle']);
/** ... who has the stars to enter it (SkyIsleData.ENTRY_STAR). */
export const ANNOUNCE_STARS = 300;
/** The classes a gear piece may be of (ClassData.IDS in the game; a test keeps them the same). */
export const ANNOUNCE_CLASSES = ['warrior', 'archer', 'mage', 'priest', 'summoner', 'lancer', 'defender', 'assassin', 'darklord', 'bard', 'muaythai', 'gunslinger', 'lunar', 'mechanic', 'parasol'];
/** At most this many a player a minute, never two within ANNOUNCE_GAP_MS; a rare-dragon
 * kill at most once in ANNOUNCE_RARE_GAP_MS (its window is longer). The rest are dropped. */
export const ANNOUNCE_PER_MINUTE = 4;
export const ANNOUNCE_GAP_MS = 1000;
export const ANNOUNCE_RARE_GAP_MS = 5 * 60_000;

const lotKey = (buyer, lot) => `${buyer}\u0000${String(lot)}`;

/** Relays a frame with `from` set by the server (whatever the client wrote in it); a
 * client-written `user` is dropped (names of accounts only ever come from the server). */
function relay(msg, from) {
  const {user, ...rest} = msg;
  return {...rest, from};
}

const HANDLERS = {
  hello(s, msg) {
    if (!(Number(msg.w) >= START_UNIX)) {this.turnAway(s); return;}
    const first = !s.player;
    const p = s.player ?? {id: s.id, user: s.user, zone: '', pos: [0, 0, 0], yaw: 0, anim: 'idle', hp: 0, max_hp: 0, mount: ''};
    p.id = s.id;
    p.user = s.user;
    p.name = str(msg.name, NAME_MAX) || s.user;
    p.cls = str(msg.cls, 24) || 'warrior';
    p.level = int(msg.level, 1, 1000, 1);
    p.stars = int(msg.stars, 0, 100_000, 0);
    p.look = dict(msg.look) ? msg.look : {};
    p.pet = petId(msg.pet);
    p.party = s.partyId;
    s.player = p;
    s.acks = msg.acks === true;
    this.applyState(s, msg);
    this.dirty.add(s.key);
    if (first && this.friends.has(s.id)) {
      // Stored as here now: a room restarted before it leaves would only know its last visit.
      this.friends.get(s.id).card = this.friendCardOf(p);
      this.friendsChanged.add(s.id);
    }
    this.broadcast({t: 'join', player: p}, s.id);
    this.syncHosts();
    this.syncWhost();
    this.resendDeals(s);
  },

  state(s, msg) {
    const zoneChanged = this.applyState(s, msg);
    const p = s.player;
    this.broadcast({t: 'state', id: s.id, pos: p.pos, yaw: p.yaw, anim: p.anim, hp: p.hp, max_hp: p.max_hp, zone: p.zone, mount: p.mount}, s.id);
    if (zoneChanged) this.syncHosts();
  },

  look(s, msg) {
    const p = s.player;
    if (dict(msg.look)) p.look = msg.look;
    p.level = int(msg.level, 1, 1000, p.level);
    p.stars = int(msg.stars, 0, 100_000, p.stars);
    if ('pet' in msg) p.pet = petId(msg.pet);
    this.dirty.add(s.key);
    this.broadcast({t: 'look', id: s.id, look: p.look, level: p.level, stars: p.stars, pet: p.pet ?? ''}, s.id);
  },

  chat(s, msg) {
    const text = str(msg.text, CHAT_MAX);
    if (!text) return;
    const line = {t: 'chat', ch: 'world', from: s.id, user: s.user, name: s.player.name, text};
    if (msg.ch === 'party') {
      const party = this.parties.get(s.partyId);
      if (!party) {this.error(s, 'no_party'); return;}
      line.ch = 'party';
      const out = JSON.stringify(line);
      for (const id of party.members) this.send(this.byId.get(id), out);
    } else if (msg.ch === 'whisper') {
      const other = this.target(s, idOf(msg.to));
      if (!other) return;
      Object.assign(line, {ch: 'whisper', to: other.id});
      this.send(s, line);
      this.send(other, line);
    } else {
      this.broadcast(line);
    }
  },

  who(s) {
    this.send(s, {t: 'players', players: this.playerList(s.id)});
  },

  party_invite(s, msg) {
    const other = this.target(s, idOf(msg.to));
    if (!other) return;
    const mine = this.parties.get(s.partyId);
    if (other.partyId && other.partyId === s.partyId) {this.error(s, 'same_party'); return;}
    if (other.partyId) {this.error(s, 'in_party'); return;}
    if (mine && mine.members.length >= PARTY_MAX) {this.error(s, 'party_full'); return;}
    this.ask(this.invites, other.id, s.id);
    this.send(other, {t: 'party_invite', from: s.id, name: s.player.name});
  },

  party_answer(s, msg) {
    const fromId = idOf(msg.from);
    if (!this.takeAsk(this.invites, s.id, fromId)) {this.error(s, 'no_invite'); return;}
    const inviter = this.byId.get(fromId);
    const ok = msg.ok === true;
    if (!inviter?.player) {if (ok) this.error(s, 'not_online'); return;}
    if (!ok) {this.send(inviter, {t: 'party_answer', from: s.id, ok: false}); return;}
    if (s.partyId) {this.error(s, 'in_party'); return;}
    let party = this.parties.get(inviter.partyId);
    if (party && party.members.length >= PARTY_MAX) {this.error(s, 'party_full'); return;}
    if (!party) {
      party = {id: randomId(), leader: inviter.id, members: [inviter.id], away: {}, gw: null};
      this.parties.set(party.id, party);
      this.setParty(inviter, party.id);
    }
    party.members.push(s.id);
    this.partiesChanged = true;
    this.setParty(s, party.id);
    this.send(inviter, {t: 'party_answer', from: s.id, ok: true});
    this.sendParty(party);
    this.syncHosts();
  },

  party_leave(s) {
    if (!s.partyId) return;
    this.removeFromParty(s);
    this.syncHosts();
  },

  party_kick(s, msg) {
    const party = this.parties.get(s.partyId);
    if (!party) {this.error(s, 'no_party'); return;}
    if (party.leader !== s.id) {this.error(s, 'not_leader'); return;}
    const who = idOf(msg.who);
    if (!who || who === s.id || !party.members.includes(who)) return;
    const member = this.byId.get(who);
    if (member?.partyId === party.id) this.removeFromParty(member); else this.removeMember(party, who);
    this.syncHosts();
  },

  ent_snap(s, msg) {this.relayFromHost(s, msg);},
  ent_event(s, msg) {this.relayFromHost(s, msg);},
  wp_snap(s, msg) {this.relayFromHost(s, msg);},
  wp_event(s, msg) {this.relayFromHost(s, msg);},

  ent_hit(s, msg) {
    if (typeof msg.zone !== 'string' || msg.zone !== s.player.zone) return;
    const host = this.hostFor(s);
    if (host && host !== s.id) this.sendTo(host, relay(msg, s.id));
  },

  /** The sender's own pet attacked / cast (its game deals the damage, through ent_hit like
   * the hero's own hits): the players who see the sender here get a picture of it. */
  pet_act(s, msg) {
    const p = s.player;
    if (!p.pet || !Object.hasOwn(PET_SKILLS, p.pet) || typeof msg.zone !== 'string' || msg.zone !== p.zone) return;
    if (NO_PET_ZONES.has(p.zone) || isGuildRoom(p.zone) || this.duels.has(s.id)) return;
    const k = msg.k === 'a' ? 'a' : typeof msg.k === 'string' && PET_SKILLS[p.pet].includes(msg.k) ? msg.k : '';
    const at = petPoint(msg.p);
    if (!k || !at) return;
    const sec = Math.floor(this.now() / 1000);
    s.petRate ??= {sec: -1, count: 0};
    if (s.petRate.sec !== sec) {s.petRate.sec = sec; s.petRate.count = 0;}
    if (++s.petRate.count > PET_ACTS_PER_SECOND) return;
    const out = JSON.stringify({t: 'pet_act', from: s.id, zone: p.zone, k, e: int(msg.e, 0, PET_EID_MAX, 0), p: at});
    for (const m of this.served(s)) if (m.id !== s.id) this.send(m, out);
  },

  /** The sender's jackpot or rare-dragon kill, to everyone else (see ANNOUNCE_KINDS). */
  announce(s, msg) {
    const p = s.player;
    if (typeof msg.kind !== 'string' || !Object.hasOwn(ANNOUNCE_KINDS, msg.kind)) return;
    const kind = msg.kind;
    if (typeof msg.what !== 'string' || !ANNOUNCE_KINDS[kind].includes(msg.what)) return;
    if (typeof msg.zone !== 'string' || msg.zone !== p.zone || !ANNOUNCE_ZONES.has(p.zone)) return;
    if (!(p.stars >= ANNOUNCE_STARS)) return;
    const cls = typeof msg.cls === 'string' && ANNOUNCE_CLASSES.includes(msg.cls) ? msg.cls : '';
    const now = this.now();
    const rate = s.announce ??= {min: -1, count: 0, last: -Infinity, rare: -Infinity};
    if (now - rate.last < ANNOUNCE_GAP_MS) return;
    if (kind === 'rare' && now - rate.rare < ANNOUNCE_RARE_GAP_MS) return;
    const min = Math.floor(now / 60_000);
    if (rate.min !== min) {rate.min = min; rate.count = 0;}
    if (++rate.count > ANNOUNCE_PER_MINUTE) return;
    rate.last = now;
    if (kind === 'rare') rate.rare = now;
    this.broadcast({t: 'announce', from: s.id, user: s.user, name: p.name, kind, what: msg.what, cls, zone: p.zone}, s.id);
  },

  /** The field boss of the sender's open zone fell (BossWorld in the game): only from the
   * game that runs that zone's monsters (its host, or a player alone there), at most once
   * in BOSS_GAP_MS a zone. The name is the server's: the sender's, a real player standing
   * in that zone (`by`, an id) or a world player of the host's game (`ai`, a short name,
   * like the AI world chat's speakers). Everyone online hears it. */
  /** The sender bought a lot of a world player's stall: it is gone for everyone online
   * (and for those who come online before the keeper restocks). */
  ai_stall_buy(s, msg) {
    const key = typeof msg.key === 'string' ? msg.key : '';
    if (!AI_STALL_KEY.test(key) || this.aiSold.has(key)) return;
    if (this.aiSold.size >= AI_STALL_MAX) this.prune(this.now());
    if (this.aiSold.size >= AI_STALL_MAX) return;
    this.aiSold.set(key, this.now());
    this.aiSoldChanged = true;
    this.broadcast({t: 'ai_stall_sold', key}, s.id);
  },

  boss_kill(s, msg) {
    const p = s.player;
    const zone = typeof msg.zone === 'string' ? msg.zone : '';
    if (!BOSS_ZONE.test(zone) || zone !== p.zone || isInstanced(zone)) return;
    const host = this.hostFor(s);
    if (host !== null && host !== s.id) return;
    const now = this.now();
    const last = this.bosses.get(zone);
    if (last && now - last.at < BOSS_GAP_MS) return;
    if (!last && this.bosses.size >= BOSS_ZONES_MAX) return;
    let name = p.name || s.user;
    const by = idOf(msg.by);
    const other = by ? this.byId.get(by) : null;
    const ai = str(msg.ai, AI_SPEAKER_MAX);
    if (other?.player && other.player.zone === zone) name = other.player.name || other.user;
    else if (ai) name = ai;
    this.bosses.set(zone, {at: now, name});
    this.bossesChanged = true;
    this.broadcast({t: 'boss_kill', zone, name, ago: 0}, s.id);
  },

  /** A hit of the sender on another real player in the maze, relayed while both stand in
   * it (at most MAZE_HITS_PER_SECOND a second); the victim's game applies its defence. */
  maze_hit(s, msg) {
    if (s.player.zone !== MAZE_ZONE || !finite(msg.dmg) || msg.dmg <= 0) return;
    const to = idOf(msg.to);
    const other = to && to !== s.id ? this.byId.get(to) : null;
    if (!other?.player || other.player.zone !== MAZE_ZONE) return;
    const sec = Math.floor(this.now() / 1000);
    const rate = this.mazeHits.get(s.id);
    if (rate && rate.sec === sec) {
      if (rate.n >= MAZE_HITS_PER_SECOND) return;
      rate.n += 1;
    } else {
      if (this.mazeHits.size > 512) this.mazeHits.clear();
      this.mazeHits.set(s.id, {sec, n: 1});
    }
    this.sendTo(to, {t: 'maze_hit', from: s.id, dmg: Math.min(msg.dmg, MAZE_HIT_MAX), crit: msg.crit === true});
  },

  /** A kill the sender's game saw in the maze: its own (no `by`), or, from the game that
   * runs the maze's world players (its host, or one alone there), a real player `by` of the
   * maze taking one of them. `victim` is the fallen one's name. */
  maze_kill(s, msg) {
    if (s.player.zone !== MAZE_ZONE) return;
    const victim = str(msg.victim, AI_SPEAKER_MAX);
    if (!victim) return;
    const by = idOf(msg.by);
    let credited = s;
    if (by && by !== s.id) {
      const host = this.hostFor(s);
      if (host !== null && host !== s.id) return;
      credited = this.byId.get(by);
      if (!credited?.player || credited.player.zone !== MAZE_ZONE) return;
    }
    this.mazeCredit_(credited, victim, msg.ai === true, s.id);
  },

  /** The sender fell in the maze to real player `by` (its own game decides its falls). */
  maze_down(s, msg) {
    if (s.player.zone !== MAZE_ZONE) return;
    const by = idOf(msg.by);
    const killer = by && by !== s.id ? this.byId.get(by) : null;
    if (!killer?.player || killer.player.zone !== MAZE_ZONE) return;
    this.mazeCredit_(killer, str(s.player.name || s.user, AI_SPEAKER_MAX), false, s.id);
  },

  ai_chat(s, msg) {
    if (this.worldHost() !== s.id || !Array.isArray(msg.lines)) return;
    const lines = [];
    for (const line of msg.lines.slice(0, AI_CHAT_LINES)) {
      if (!dict(line) || (line.ch !== undefined && line.ch !== 'world')) continue;
      const text = str(line.text, AI_CHAT_TEXT);
      if (!text) continue;
      const out = {ch: 'world', speaker: str(line.speaker, AI_SPEAKER_MAX), text};
      const color = aiColor(line.color);
      if (color !== null) out.color = color;
      if (Number.isSafeInteger(line.index) && line.index >= 0) out.index = line.index;
      lines.push(out);
    }
    if (lines.length) this.broadcast({t: 'ai_chat', lines, from: s.id}, s.id);
  },

  trade_req(s, msg) {
    const other = this.target(s, idOf(msg.to));
    if (!other) return;
    if (this.busy(s.id) || this.busy(other.id)) {this.error(s, 'busy'); return;}
    this.ask(this.tradeAsks, other.id, s.id);
    this.send(other, {t: 'trade_req', from: s.id});
  },

  trade_answer(s, msg) {
    const fromId = idOf(msg.from);
    if (!this.takeAsk(this.tradeAsks, s.id, fromId)) {this.error(s, 'no_request'); return;}
    const asker = this.byId.get(fromId);
    if (!asker?.player) {this.error(s, 'not_online'); return;}
    const ok = msg.ok === true;
    if (ok && (this.busy(s.id) || this.busy(asker.id))) {this.error(s, 'busy'); this.send(asker, {t: 'trade_answer', from: s.id, ok: false}); return;}
    if (ok) {
      const trade = {a: asker.id, b: s.id, offer: {}, locked: new Set(), confirmed: new Set()};
      trade.offer[asker.id] = {items: [], gold: 0};
      trade.offer[s.id] = {items: [], gold: 0};
      this.trades.set(asker.id, trade);
      this.trades.set(s.id, trade);
    }
    this.send(asker, {t: 'trade_answer', from: s.id, ok});
  },

  trade_offer(s, msg) {
    const trade = this.trades.get(s.id);
    if (!trade) {this.error(s, 'no_trade'); return;}
    const items = (Array.isArray(msg.items) ? msg.items : []).filter(dict).slice(0, MAX_TRADE_ITEMS);
    const gold = int(msg.gold, 0, MAX_GOLD, 0);
    trade.offer[s.id] = {items, gold};
    trade.locked.clear();
    trade.confirmed.clear();
    this.sendTo(trade.a === s.id ? trade.b : trade.a, {t: 'trade_offer', from: s.id, items, gold});
  },

  trade_lock(s) {
    const trade = this.trades.get(s.id);
    if (!trade) {this.error(s, 'no_trade'); return;}
    trade.locked.add(s.id);
    this.sendTo(trade.a === s.id ? trade.b : trade.a, {t: 'trade_lock', from: s.id});
  },

  trade_confirm(s) {
    const trade = this.trades.get(s.id);
    if (!trade) {this.error(s, 'no_trade'); return;}
    if (trade.locked.size < 2) {this.error(s, 'not_locked'); return;}
    trade.confirmed.add(s.id);
    const other = trade.a === s.id ? trade.b : trade.a;
    this.sendTo(other, {t: 'trade_confirm', from: s.id});
    if (trade.confirmed.size < 2) return;
    this.endTrade(s.id, false);
    this.closeDeal(trade);
  },

  /** The sender's game has `trade_done` / `trade_undo` number `id` in its save. `ok` false:
   * it no longer had what it gave, so nothing changed there, and the other side (within
   * DEAL_UNDO_MS) puts its half back too. */
  trade_ack(s, msg) {
    const deal = this.deals.get(msg.id);
    const owed = deal?.owed[s.id];
    if (!owed) return;
    const refused = msg.ok === false && msg.undo !== true;
    // Crossed on the way: it took the trade just before it was called off; the undo stands.
    if (owed === 'undo' && msg.undo !== true && !refused) return;
    delete deal.owed[s.id];
    this.dealsChanged.add(deal.id);
    if (refused && !deal.void) {
      deal.void = true;
      const other = deal.ab[0] === s.id ? deal.ab[1] : deal.ab[0];
      if (this.now() - deal.at <= DEAL_UNDO_MS) {
        if (deal.acks.includes(other)) {
          deal.owed[other] = 'undo';
          if (this.byId.get(other)?.player?.name === deal.hero[other]) this.sendDeal(deal, other, 'undo');
        } else {
          this.sendTo(other, {t: 'trade_cancel', from: s.id, reason: 'missing'});
        }
      }
    }
    if (!Object.keys(deal.owed).length) this.deals.delete(deal.id);
  },

  trade_cancel(s) {
    this.endTrade(s.id, true);
  },

  duel_req(s, msg) {
    const other = this.target(s, idOf(msg.to));
    if (!other) return;
    if (this.busy(s.id) || this.busy(other.id)) {this.error(s, 'busy'); return;}
    this.ask(this.duelAsks, other.id, s.id);
    this.send(other, {t: 'duel_req', from: s.id});
  },

  duel_answer(s, msg) {
    const fromId = idOf(msg.from);
    if (!this.takeAsk(this.duelAsks, s.id, fromId)) {this.error(s, 'no_request'); return;}
    const asker = this.byId.get(fromId);
    if (!asker?.player) {this.error(s, 'not_online'); return;}
    const ok = msg.ok === true;
    if (ok && (this.busy(s.id) || this.busy(asker.id))) {this.error(s, 'busy'); this.send(asker, {t: 'duel_answer', from: s.id, ok: false}); return;}
    if (ok) {
      this.duels.set(asker.id, s.id);
      this.duels.set(s.id, asker.id);
    }
    this.send(asker, {t: 'duel_answer', from: s.id, ok});
  },

  pvp_hit(s, msg) {
    const foe = this.duels.get(s.id);
    if (!foe || foe !== idOf(msg.to)) return;
    this.sendTo(foe, relay(msg, s.id));
  },

  duel_over(s) {
    const foe = this.duels.get(s.id);
    if (!foe) return;
    this.duels.delete(s.id);
    this.duels.delete(foe);
    this.sendTo(foe, {t: 'duel_over', from: s.id, loser: s.id});
  },

  gw_invite(s, msg) {
    const party = this.parties.get(s.partyId);
    if (!party) {this.error(s, 'no_party'); return;}
    if (party.leader !== s.id) {this.error(s, 'not_leader'); return;}
    party.gw = {accepted: new Set()};
    // A league round's invite names the leader's room (the members come in by themselves).
    const invite = {t: 'gw_invite', from: s.id};
    if (isGuildRoom(msg?.room)) invite.room = msg.room;
    const out = JSON.stringify(invite);
    for (const id of party.members) if (id !== s.id) this.send(this.byId.get(id), out);
  },

  gw_answer(s, msg) {
    const party = this.parties.get(s.partyId);
    if (!party?.gw || party.leader === s.id) return;
    const ok = msg.ok === true;
    if (ok) party.gw.accepted.add(s.id); else party.gw.accepted.delete(s.id);
    const out = JSON.stringify({t: 'gw_answer', from: s.id, ok});
    for (const id of party.members) if (id !== s.id) this.send(this.byId.get(id), out);
  },

  gw_start(s, msg) {
    const party = this.parties.get(s.partyId);
    if (!party?.gw || party.leader !== s.id) return;
    const out = JSON.stringify(relay(msg, s.id));
    for (const id of party.gw.accepted) if (party.members.includes(id)) this.send(this.byId.get(id), out);
    party.gw = null;
  },

  stall_list(s, msg) {
    const lots = sanitizeLots(msg.lots);
    if (lots.length) this.stalls.set(s.id, lots); else this.stalls.delete(s.id);
    this.dirty.add(s.key);
    this.pushStall(s.id, lots);
  },

  stall_view(s, msg) {
    const seller = idOf(msg.seller);
    if (!seller) return;
    if (seller !== s.id) {
      if (!this.viewers.has(seller)) this.viewers.set(seller, new Map());
      this.viewers.get(seller).set(s.id, this.now());
    }
    this.send(s, {t: 'stall', seller, lots: this.stalls.get(seller) ?? []});
  },

  stall_buy(s, msg) {
    const seller = this.target(s, idOf(msg.seller));
    if (!seller) return;
    const lot = ref(msg.lot);
    const price = int(msg.price, 0, MAX_GOLD, null);
    if (lot === null || lot === '' || price === null) return;
    if (!this.stalls.has(seller.id)) {this.error(s, 'no_stall'); return;}
    if (!this.buys.has(seller.id)) this.buys.set(seller.id, new Map());
    this.buys.get(seller.id).set(lotKey(s.id, lot), {buyer: s.id, lot, price, at: this.now()});
    this.send(seller, {t: 'stall_buy', from: s.id, seller: seller.id, lot, price});
  },

  stall_sold(s, msg) {
    const buyer = idOf(msg.to);
    const lot = ref(msg.lot);
    const buys = this.buys.get(s.id);
    const k = lotKey(buyer, lot);
    const buy = buys?.get(k);
    if (!buy) return;
    buys.delete(k);
    const listed = this.stalls.get(s.id)?.find(entry => String(entry.lot) === String(lot));
    const item = dict(msg.item) ? msg.item : listed?.item ?? {};
    // The buyer pays the price it agreed to, whatever the seller writes.
    this.sendTo(buyer, {t: 'stall_bought', seller: s.id, lot: buy.lot, item, price: buy.price});
  },

  stall_refuse(s, msg) {
    const buyer = idOf(msg.to);
    const lot = ref(msg.lot);
    const buys = this.buys.get(s.id);
    if (!buys?.delete(lotKey(buyer, lot))) return;
    this.sendTo(buyer, {t: 'stall_refuse', from: s.id, lot});
  },

  friend_req(s, msg) {
    const to = idOf(msg.to);
    if (!this.friendsOn || !to || to === s.id) return;
    const mine = this.friends.get(s.id);
    if (mine?.friends.has(to)) {this.error(s, 'friend_already'); return;}
    if (mine?.asked.has(to)) return;
    const other = this.byId.get(to);
    if (!other?.player) {this.error(s, 'friend_gone'); return;}
    if (mine?.asks.has(to)) {this.befriend(s, to); return;}
    if (this.friendsFull(s.id, to)) {this.error(s, 'friend_full'); return;}
    const hour = Math.floor(this.now() / 3_600_000);
    const rate = this.friendRate.get(s.id);
    const made = rate?.hour === hour ? rate.n : 0;
    if ((mine?.asked.size ?? 0) >= FRIEND_ASKS_MAX || (this.friends.get(to)?.asks.size ?? 0) >= FRIEND_ASKS_MAX || made >= FRIEND_ASKS_PER_HOUR) {
      this.error(s, 'friend_asks_full');
      return;
    }
    this.friendRate.set(s.id, {hour, n: made + 1});
    this.friendBook(s).asked.set(to, this.now());
    this.friendBook(other).asks.set(s.id, this.now());
    this.friendsTouched([s.id, to]);
  },

  friend_answer(s, msg) {
    const from = idOf(msg.from);
    // A malformed `ok` is no answer: taken for a no, it would throw the ask away.
    if (!this.friendsOn || !from || typeof msg.ok !== 'boolean') return;
    if (!this.friends.get(s.id)?.asks.has(from)) {this.error(s, 'friend_gone'); return;}
    if (msg.ok) {this.befriend(s, from); return;}
    this.dropFriendAsk(from, s.id);
    this.friendsTouched([s.id, from]);
  },

  /** Ends a friendship, or takes back the sender's own ask. Neither there: the other side was
   * first, and what the sender wanted is so already. */
  friend_del(s, msg) {
    const id = idOf(msg.id);
    const mine = this.friends.get(s.id);
    if (!id || !mine) return;
    if (mine.friends.has(id)) {
      mine.friends.delete(id);
      this.friends.get(id).friends.delete(s.id);
    } else if (mine.asked.has(id)) {
      this.dropFriendAsk(s.id, id);
    } else {
      return;
    }
    this.friendsTouched([s.id, id]);
  },
};

/** ent_snap / ent_event / wp_snap / wp_event: only from the host of the sender's zone, to
 * every other player it serves (the open zone, or the party there in an instanced one). */
Room.prototype.relayFromHost = function relayFromHost(s, msg) {
  if (typeof msg.zone !== 'string' || msg.zone !== s.player.zone) return;
  const groups = this.zoneGroups();
  if (this.hostFor(s, groups) !== s.id) return;
  const out = JSON.stringify(relay(msg, s.id));
  for (const m of this.served(s, groups)) if (m.id !== s.id) this.send(m, out);
};
