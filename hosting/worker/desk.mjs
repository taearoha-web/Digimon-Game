/** /api/league/desk, claim, open, close: the game owner's desk for special guild war rounds
 * (docs/ONLINE_PROTOCOL.md, "Guild league: the owner's special rounds").
 *
 * The owner opens a league round on top of the day's own (league.mjs SLOTS) from inside
 * the game instead of a code change and a publish. Every device learns the opened rounds
 * with the GET /api/league/rounds it does anyway (`extra`).
 *
 *   GET  /api/league/desk           -> {owner, rounds: [at], now}   (not signed in: owner false)
 *   POST /api/league/claim  {code}  -> {owner: true}                this account is the owner from now on
 *   POST /api/league/open   {at}    -> 201 / 200 {ok, at, rounds, now}  (200: it was open already)
 *   POST /api/league/close  {at}    -> 200 {ok, closed, at, rounds, now}
 *
 * There is one owner, set once: the first signed-in account that sends the code whose
 * sha256 is OWNER_CODE_HASH. From then on the code is worth nothing to anybody. The code
 * itself is nowhere in this repository, and nothing here logs what was sent.
 *
 * Kept in the D1 table toon_owner_desk (hosting/accounts/drizzle/0003_owner_desk.sql):
 * kind 'owner' at 0 (user_id: who), kind 'round' at the round's unix start (user_id: who
 * opened it). Without that table there is no owner and no opened round. */
import {currentSession} from '../accounts/server/accounts.js';
import {TZ, SLOTS, slotSecond, EXTRA_ROUNDS, LEAGUE_START, firstRound, openedBetween, noDesk, json, failure, limited, readBody, sha256} from './league.mjs';

export const DESK_PATHS = ['/api/league/desk', '/api/league/claim', '/api/league/open', '/api/league/close'];
/** sha256 (hex) of the owner's code, normalised (cleanCode). All zeros would fit no code. */
export const OWNER_CODE_HASH = '6b4a5b40e4e5584f307e44b13b1f4ea4680d75bb8264afa21f1e886b2da77c5b';
export const OWNER_CODE = /^TOON(?:-[A-Z2-9]{4}){4}$/;
/** A round is opened, or withdrawn, at the latest this long before its start: every device
 * asks for the rounds each LeagueRounds.FETCH_EVERY (four minutes) and registration closes
 * five minutes before the start (GuildLeague.REGISTER_CLOSE). */
export const MIN_AHEAD = 600;
export const MAX_AHEAD = 7 * 86400;
/** Between the starts of two rounds, whatever kind they are: a round lasts twenty minutes,
 * goes into overtime, and the next one's waiting room opens five minutes early. */
export const MIN_GAP = 40 * 60;
/** Opened rounds a Thai day, at most. */
export const MAX_A_DAY = 6;
/** The last round of a league week (Monday 00:00 Thai to Sunday) starts this long before its
 * end: at midnight the week's champions are told and its prizes given, so every round of it
 * is over and its result known by then. */
export const WEEK_MARGIN = 1800;
/** The desk lists the opened rounds from this long ago on. */
export const LIST_BACK = 21 * 86400;
/** [at most, window seconds] an IP; the code also an account. */
export const LIMITS = {
  desk: [120, 600],
  claim: [10, 3600],
  open: [60, 600],
};

const DAY = 86400;
const PRIVATE = {'cache-control': 'no-store, private'};

function dayOf(t) {
  return Math.floor((t + TZ) / DAY);
}

/** When the league week of `at` ends (day 0 of the epoch was a Thursday). */
function weekEnd(at) {
  return (Math.floor((dayOf(at) + 3) / 7) * 7 + 4) * DAY - TZ;
}

/** The code as it is hashed: upper case, no spaces. */
export function cleanCode(code) {
  return typeof code === 'string' ? code.toUpperCase().replace(/\s/g, '') : '';
}

/** Two sha256 hex digests, compared without stopping at the first difference. */
function sameHash(a, b) {
  let difference = a.length ^ b.length;
  for (let i = 0; i < 64; i++) difference |= (a.charCodeAt(i) || 0) ^ (b.charCodeAt(i) || 0);
  return difference === 0 && a.length === 64;
}

/** The rounds the code itself knows (SLOTS of each day and EXTRA_ROUNDS) from `from` to `to`. */
export function fixedRounds(from, to) {
  const out = EXTRA_ROUNDS.filter(at => at >= LEAGUE_START && at >= from && at <= to);
  for (let day = dayOf(from); day <= dayOf(to); day++) {
    for (let k = 0; k < SLOTS.length; k++) {
      const at = day * DAY - TZ + slotSecond(day, k);
      if (at >= firstRound() && at >= from && at <= to && !out.includes(at)) out.push(at);
    }
  }
  return out.sort((a, b) => a - b);
}

/** A refusal that says which round is in the way (`other`, its unix start). */
function tooClose(other) {
  return json({error: {code: 'too_close', message: `Another round starts less than ${MIN_GAP / 60} minutes away.`, other}}, 409, PRIVATE);
}

async function ownerId(env) {
  const row = await env.DB.prepare("SELECT user_id FROM toon_owner_desk WHERE kind = 'owner' AND at = 0").first();
  return row ? String(row.user_id) : '';
}

async function answer(env, now, body, status = 200) {
  return json({...body, rounds: await openedBetween(env, now - LIST_BACK, now + MAX_AHEAD + DAY), now}, status, PRIVATE);
}

async function getDesk(request, env, now) {
  const busy = await limited(request, env, 'league_desk', now, LIMITS.desk);
  if (busy) return busy;
  const session = await currentSession(request, env.DB, now);
  let owner = false;
  if (session) {
    try {
      owner = await ownerId(env) === String(session.user.id);
    } catch (error) {
      if (!noDesk(error)) throw error;
    }
  }
  return answer(env, now, {owner});
}

async function claim(request, env, now, codeHash) {
  const body = await readBody(request, env, 'league_claim', now, LIMITS.claim);
  if (body instanceof Response) return body;
  const session = await currentSession(request, env.DB, now);
  if (!session) return failure(401, 'not_authenticated', 'Sign in to your game account.', PRIVATE);
  const user = String(session.user.id);
  const busy = await limited(request, env, 'league_claim_user', now, LIMITS.claim, `user:${user}`);
  if (busy) return busy;
  const held = await ownerId(env);
  if (held === user) return json({owner: true}, 200, PRIVATE);
  if (held) return failure(409, 'already_claimed', 'The game already has its owner.', PRIVATE);
  const code = cleanCode(body?.code);
  if (!OWNER_CODE.test(code) || !sameHash(await sha256(code), codeHash)) return failure(403, 'wrong_code', 'That is not the code.', PRIVATE);
  // One row for ever (the primary key): of two at the same moment the second reads the first's.
  await env.DB.prepare("INSERT OR IGNORE INTO toon_owner_desk (kind, at, user_id, created_at) VALUES ('owner', 0, ?, ?)").bind(user, now).run();
  if (await ownerId(env) !== user) return failure(409, 'already_claimed', 'The game already has its owner.', PRIVATE);
  return json({owner: true}, 200, PRIVATE);
}

/** The owner's {at} from a POST, or the Response that refuses it. */
async function ownerRound(request, env, now) {
  const body = await readBody(request, env, 'league_open', now, LIMITS.open);
  if (body instanceof Response) return body;
  const session = await currentSession(request, env.DB, now);
  if (!session) return failure(401, 'not_authenticated', 'Sign in to your game account.', PRIVATE);
  const user = String(session.user.id);
  if (await ownerId(env) !== user) return failure(403, 'not_owner', 'Only the owner of the game does this.', PRIVATE);
  const keys = body && typeof body === 'object' && !Array.isArray(body) ? Object.keys(body) : [];
  if (keys.length !== 1 || !Number.isSafeInteger(body.at) || body.at <= 0 || body.at % 60 !== 0) {
    return failure(400, 'invalid_at', 'Send {at}: a unix time on the whole minute.', PRIVATE);
  }
  return {at: body.at, user};
}

async function isOpened(env, at) {
  return (await openedBetween(env, at, at)).length > 0;
}

async function open(request, env, now) {
  const wish = await ownerRound(request, env, now);
  if (wish instanceof Response) return wish;
  const {at, user} = wish;
  // Asked again (an answer lost on the way): the same answer.
  if (await isOpened(env, at)) return answer(env, now, {ok: true, at});
  if (at < now + MIN_AHEAD) return failure(409, 'too_soon', `A round is opened at least ${MIN_AHEAD / 60} minutes ahead.`, PRIVATE);
  if (at > now + MAX_AHEAD) return failure(409, 'too_far', `A round is opened at most ${MAX_AHEAD / DAY} days ahead.`, PRIVATE);
  if (at < LEAGUE_START) return failure(409, 'too_soon', 'The league has not begun.', PRIVATE);
  if (at > weekEnd(at) - WEEK_MARGIN) return failure(409, 'week_end', 'The league week closes at midnight: the last round starts by 23:30.', PRIVATE);
  const near = async () => [...fixedRounds(at - MIN_GAP + 1, at + MIN_GAP - 1), ...await openedBetween(env, at - MIN_GAP + 1, at + MIN_GAP - 1)]
    .sort((a, b) => Math.abs(a - at) - Math.abs(b - at))[0];
  const other = await near();
  if (other) return tooClose(other);
  // The gap and the day's number are looked at again in the write itself: two opened at the
  // same moment (two devices of the owner) never both slip through.
  const day = dayOf(at) * DAY - TZ;
  const insert = await env.DB.prepare(`INSERT OR IGNORE INTO toon_owner_desk (kind, at, user_id, created_at)
    SELECT 'round', ?, ?, ?
    WHERE NOT EXISTS (SELECT 1 FROM toon_owner_desk WHERE kind = 'round' AND at > ? AND at < ?)
      AND (SELECT count(*) FROM toon_owner_desk WHERE kind = 'round' AND at >= ? AND at < ?) < ?`)
    .bind(at, user, now, at - MIN_GAP, at + MIN_GAP, day, day + DAY, MAX_A_DAY).run();
  if (Number(insert.meta?.changes ?? 0) > 0) return answer(env, now, {ok: true, at}, 201);
  if (await isOpened(env, at)) return answer(env, now, {ok: true, at});
  const late = await near();
  if (late) return tooClose(late);
  return failure(409, 'day_full', `At most ${MAX_A_DAY} special rounds a day.`, PRIVATE);
}

async function close(request, env, now) {
  const wish = await ownerRound(request, env, now);
  if (wish instanceof Response) return wish;
  const {at} = wish;
  if (!await isOpened(env, at)) return answer(env, now, {ok: true, closed: false, at});
  if (at < now + MIN_AHEAD) return failure(409, 'too_late', `A round is withdrawn at least ${MIN_AHEAD / 60} minutes before it starts.`, PRIVATE);
  await env.DB.prepare("DELETE FROM toon_owner_desk WHERE kind = 'round' AND at = ? AND at >= ?").bind(at, now + MIN_AHEAD).run();
  return answer(env, now, {ok: true, closed: true, at});
}

/** `codeHash`: the hash the owner's code must have (the tests bring one of their own). */
export async function handleDeskRequest(request, env, {now = Math.floor(Date.now() / 1000), codeHash = OWNER_CODE_HASH} = {}) {
  const url = new URL(request.url);
  if (!DESK_PATHS.includes(url.pathname)) return failure(404, 'not_found', 'Endpoint not found.');
  if (!env?.DB) return failure(503, 'desk_unavailable', 'The desk is temporarily unavailable.');
  try {
    if (url.pathname === '/api/league/desk') {
      if (request.method !== 'GET') return failure(405, 'method_not_allowed', 'Use GET.');
      return await getDesk(request, env, now);
    }
    if (request.method !== 'POST') return failure(405, 'method_not_allowed', 'Use POST.');
    // Browsers send Origin on a POST; another site's page may not use the owner's session.
    const origin = request.headers.get('origin');
    if (origin && origin !== url.origin) return failure(403, 'invalid_origin', 'This request must come from the game website.');
    if (url.pathname === '/api/league/claim') return await claim(request, env, now, codeHash);
    if (url.pathname === '/api/league/open') return await open(request, env, now);
    return await close(request, env, now);
  } catch {
    // Also a database without the table yet: nobody can be made owner before it is there.
    return failure(503, 'desk_unavailable', 'The desk is temporarily unavailable.');
  }
}
