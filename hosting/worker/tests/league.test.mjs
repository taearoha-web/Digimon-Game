/** The guild league's official round results (/api/league/*, hosting/worker/league.mjs):
 * an ended round is stored once (first writer wins, later posts get the stored one back),
 * malformed posts are refused, rounds still running are refused, per-IP limits, and the
 * server's constants match the game's. Run: node hosting/worker/tests/league.test.mjs */
import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import worker from '../worker.mjs';
import {handleLeagueRequest, firstRound, isSlot, cleanResult, DURATION, END_MARGIN, LIMITS, SLOTS, TZ, slotSecond, EXTRA_ROUNDS, LEAGUE_START, EARLY_FINAL_DAY, START_UNIX, MAX_RANGE, FOUGHT_GRACE} from '../league.mjs';
import {D1Sqlite} from '../../accounts/tests/d1-sqlite.mjs';

const ORIGIN = 'https://toon.example';
// A real round: the 18:00 Thai round of a day after the world opened.
const DAY = 86400;
const AT = (Math.floor((START_UNIX + TZ) / DAY) + 3) * DAY - TZ + SLOTS[1];
const AFTER = AT + DURATION + 5;

function result(at = AT, extra = {}) {
  return {at, g: [1, 2, 3, 4], k: [30, 12, 5, 8], c: [2, 0, 1, 0], held: 1, own: 3, ...extra};
}

function harness() {
  const DB = new D1Sqlite();
  const env = {DB};
  let ip = 0;
  return {
    DB, env,
    async post(body, {now = AFTER, from = '203.0.113.1', headers = {}} = {}) {
      // Every game says which opening of the world it knows (`w`).
      const raw = typeof body === 'string' ? body : JSON.stringify(Array.isArray(body) ? body : {w: START_UNIX, ...body});
      const request = new Request(`${ORIGIN}/api/league/round`, {method: 'POST', body: raw,
        headers: {'content-type': 'application/json', 'cf-connecting-ip': from, ...headers}});
      const answer = await handleLeagueRequest(request, env, {now});
      return {status: answer.status, body: await answer.json(), headers: answer.headers};
    },
    async get(query, {now = AFTER, from = '203.0.113.1'} = {}) {
      const request = new Request(`${ORIGIN}/api/league/rounds?${query}`, {headers: {'cf-connecting-ip': from}});
      const answer = await handleLeagueRequest(request, env, {now});
      return {status: answer.status, body: await answer.json()};
    },
    nextIp() {return `198.51.100.${++ip}`;},
  };
}

test('the server\'s league constants are the game\'s', () => {
  const league = readFileSync(new URL('../../../data/guild_league.gd', import.meta.url), 'utf8');
  const war = readFileSync(new URL('../../../data/guild_war_data.gd', import.meta.url), 'utf8');
  const players = readFileSync(new URL('../../../data/world_players.gd', import.meta.url), 'utf8');
  assert.match(league, /const SLOTS: Array\[int\] = \[12 \* 3600, 18 \* 3600, 20 \* 3600 \+ 30 \* 60\]/);
  assert.equal(Number(league.match(/const EARLY_FINAL_DAY := (\d+)/)[1]), EARLY_FINAL_DAY);
  assert.deepEqual(league.match(/const EXTRA_ROUNDS: Array\[int\] = \[([\d, ]*)\]/)[1].split(',').filter(x => x.trim()).map(Number), EXTRA_ROUNDS);
  assert.deepEqual(SLOTS, [12 * 3600, 18 * 3600, 20 * 3600 + 30 * 60]);
  assert.equal(Number(war.match(/const DURATION := ([\d.]+)/)[1]), DURATION);
  assert.equal(Number(players.match(/const START_UNIX := (\d+)/)[1]), START_UNIX);
  assert.equal(Number(players.match(/const TZ := 7 \* 3600/) ? 7 * 3600 : -1), TZ);
});

test('round starts: 12:00, 18:00 and 20:30 Thai (21:30 before EARLY_FINAL_DAY) from the world\'s first round only', () => {
  assert.ok(isSlot(AT));
  const atDay = Math.floor((AT + TZ) / DAY);
  assert.ok(isSlot(AT - SLOTS[1] + SLOTS[0]) && isSlot(AT - SLOTS[1] + slotSecond(atDay, 2)));
  const late = EARLY_FINAL_DAY * DAY - TZ;
  // EARLY_FINAL_DAY (11 Nov 2026) is before the world reopened (START_UNIX): every day of the
  // reopened world ends at 20:30, and nothing before the reopening is a round any more.
  assert.ok(late < START_UNIX && !isSlot(late + 20 * 3600 + 1800) && !isSlot(late - DAY + 21 * 3600 + 1800), 'no round before the reopening');
  assert.ok(isSlot(AT - SLOTS[1] + 20 * 3600 + 1800) && !isSlot(AT - SLOTS[1] + 21 * 3600 + 1800), 'the last round is 20:30');
  assert.ok(!isSlot(AT + 60) && !isSlot(AT - 3600) && !isSlot(AT + 0.5) && !isSlot(String(AT)));
  assert.ok(firstRound() >= START_UNIX && isSlot(firstRound()) && !isSlot(firstRound() - DAY));
});

test('an ended round is stored once: first writer wins, later posts get the stored one', async () => {
  const h = harness();
  const first = await h.post({at: AT, result: result()});
  assert.equal(first.status, 201);
  assert.equal(first.body.stored, true);
  assert.deepEqual(first.body.round, {at: AT, result: result()});
  const other = result(AT, {held: 2, c: [0, 2, 0, 0]});
  const second = await h.post({at: AT, result: other}, {from: h.nextIp()});
  assert.equal(second.status, 200);
  assert.equal(second.body.stored, false);
  assert.deepEqual(second.body.round.result, result(), 'the stored result comes back, unchanged');
  const list = await h.get(`from=${AT - DAY}&to=${AT + DAY}`);
  assert.equal(list.status, 200);
  assert.deepEqual(list.body.rounds, [{at: AT, result: result()}]);
  assert.equal(list.body.now, AFTER);
  assert.equal(h.DB.sqlite.prepare('SELECT count(*) AS n FROM toon_league_rounds').get().n, 1);
});

test('a fought round replaces a seeded one posted before it, once, within the grace', async () => {
  const h = harness();
  const seeded = result();
  assert.equal((await h.post({at: AT, result: seeded})).status, 201);
  const fought = {...result(AT, {held: 2, c: [0, 2, 0, 0]}), f: 1};
  const claim = await h.post({at: AT, result: fought}, {from: h.nextIp()});
  assert.equal(claim.status, 201);
  assert.equal(claim.body.stored, true);
  assert.deepEqual(claim.body.round.result, fought, 'the fought result is the round now');
  // A second fought result does not replace the first, nor does a seeded one.
  const late = {...result(AT, {held: 3, c: [0, 0, 1, 0]}), f: 1};
  const again = await h.post({at: AT, result: late}, {from: h.nextIp()});
  assert.equal(again.body.stored, false);
  assert.deepEqual(again.body.round.result, fought);
  assert.deepEqual((await h.post({at: AT, result: seeded}, {from: h.nextIp()})).body.round.result, fought);
  assert.equal(h.DB.sqlite.prepare('SELECT count(*) AS n FROM toon_league_rounds').get().n, 1);
  // After the grace a seeded round stays whatever comes.
  const h2 = harness();
  await h2.post({at: AT, result: seeded});
  const tooLate = await h2.post({at: AT, result: fought}, {now: AT + DURATION + FOUGHT_GRACE + 1, from: h2.nextIp()});
  assert.equal(tooLate.body.stored, false);
  assert.deepEqual(tooLate.body.round.result, seeded);
  // f must be 1 when present.
  assert.equal((await h2.post({at: AT, result: {...seeded, f: 2}}, {from: h2.nextIp()})).status, 400);
});

test('the deciding round (Sunday 20:30, ×2 in the game) is stored raw like any other round', async () => {
  // The game doubles its placement and capture points when it scores the round
  // (GuildLeague.side_points / mult_of); the server keeps the falls and captures as fought.
  const league = readFileSync(new URL('../../../data/guild_league.gd', import.meta.url), 'utf8');
  assert.match(league, /const FINAL_MULT := 2/);
  assert.match(league, /\* m\b/, 'the multiplier is applied when scoring');
  const h = harness();
  // Sunday of the week AT falls in: Thai day of the epoch's day 0 was a Thursday, so
  // (day + 3) % 7 === 6 is a Sunday.
  let day = Math.floor((AT + TZ) / DAY);
  while ((day + 3) % 7 !== 6) day += 1;
  const at = day * DAY - TZ + slotSecond(day, 2);
  assert.ok(isSlot(at));
  const raw = result(at, {c: [1, 0, 2, 0]});
  const answer = await h.post({at, result: raw}, {now: at + DURATION + 5});
  assert.equal(answer.status, 201);
  assert.deepEqual(answer.body.round.result, raw, 'nothing doubled in the stored result');
  assert.equal(cleanResult(at, {...raw, mult: 2}), 'unknown key mult', 'no multiplier is accepted from a device');
});

test('a round nobody could fight (no guild at Lv.100) is stored too', async () => {
  const h = harness();
  const at = firstRound();
  const empty = {at, g: [], k: [], c: [], held: 0, own: 0};
  const answer = await h.post({at, result: empty}, {now: at + DURATION});
  assert.equal(answer.status, 201);
  assert.deepEqual(answer.body.round.result, empty);
});

test('a round still being fought (or in the future) is refused; a small clock margin is allowed', async () => {
  const h = harness();
  assert.equal((await h.post({at: AT, result: result()}, {now: AT + 60})).status, 409);
  assert.equal((await h.post({at: AT, result: result()}, {now: AT - DAY})).body.error.code, 'round_not_over');
  assert.equal((await h.post({at: AT, result: result()}, {now: AT + DURATION - END_MARGIN})).status, 201);
});

test('a game of an older world (a page left open over the reopening) cannot post a round', async () => {
  const h = harness();
  for (const w of [undefined, null, START_UNIX - 1, 'x']) {
    const answer = await h.post({at: AT, result: result(), w}, {from: h.nextIp()});
    assert.equal(answer.status, 400, String(w));
    assert.equal(answer.body.error.code, 'old_world');
  }
  assert.equal(h.DB.sqlite.prepare('SELECT count(*) AS n FROM toon_league_rounds').get().n, 0);
  assert.equal((await h.post({at: AT, result: result()}, {from: h.nextIp()})).status, 201);
});

test('malformed posts are refused and store nothing', async () => {
  const h = harness();
  const bad = [
    ['not json', '{at:'],
    ['array', []],
    ['extra key', {at: AT, result: result(), x: 1}],
    ['not a slot', {at: AT + 60, result: result(AT + 60)}],
    ['before the world', {at: firstRound() - DAY, result: result(firstRound() - DAY)}],
    ['at as text', {at: String(AT), result: result()}],
    ['result.at differs', {at: AT, result: result(AT - DAY)}],
    ['no result', {at: AT}],
    ['guild 5', {at: AT, result: result(AT, {g: [1, 2, 3, 5]})}],
    ['guild 0', {at: AT, result: result(AT, {g: [0, 2, 3, 4]})}],
    ['twice the same guild', {at: AT, result: result(AT, {g: [1, 1, 3, 4]})}],
    ['one guild', {at: AT, result: result(AT, {g: [1], k: [1], c: [0], held: 1})}],
    ['five guilds', {at: AT, result: result(AT, {g: [1, 2, 3, 4, 1], k: [1, 1, 1, 1, 1], c: [0, 0, 0, 0, 0]})}],
    ['short k', {at: AT, result: result(AT, {k: [1, 2, 3]})}],
    ['negative falls', {at: AT, result: result(AT, {k: [-1, 2, 3, 4]})}],
    ['huge falls', {at: AT, result: result(AT, {k: [1e9, 2, 3, 4]})}],
    ['fractional captures', {at: AT, result: result(AT, {c: [0.5, 0, 0, 0]})}],
    ['huge captures', {at: AT, result: result(AT, {c: [5000, 0, 0, 0]})}],
    ['holder not in the round', {at: AT, result: result(AT, {g: [2, 3, 4], k: [1, 1, 1], c: [0, 0, 0], held: 1})}],
    ['holder 9', {at: AT, result: result(AT, {held: 9})}],
    ['own 7', {at: AT, result: result(AT, {own: 7})}],
    ['unknown result key', {at: AT, result: {...result(), real: true}}],
    ['numbers as text', {at: AT, result: result(AT, {k: ['1', '2', '3', '4']})}],
  ];
  for (const [name, body] of bad) {
    const answer = await h.post(body, {from: h.nextIp()});
    assert.equal(answer.status, 400, name);
    assert.ok(answer.body.error?.code, name);
  }
  assert.equal((await h.post(JSON.stringify({at: AT, result: result()}), {headers: {'content-type': 'text/plain'}})).status, 415);
  assert.equal((await h.post({at: AT, result: {...result(), pad: 'x'.repeat(4000)}})).status, 413);
  assert.equal(h.DB.sqlite.prepare('SELECT count(*) AS n FROM toon_league_rounds').get().n, 0);
  assert.equal(typeof cleanResult(AT, result()), 'object');
});

test('GET checks its range', async () => {
  const h = harness();
  assert.equal((await h.get('from=abc&to=1')).status, 400);
  assert.equal((await h.get(`from=${AT}&to=${AT - 1}`)).status, 400);
  assert.equal((await h.get(`from=${AT}&to=${AT + MAX_RANGE + 1}`)).status, 400);
  assert.deepEqual((await h.get(`from=${AT}&to=${AT + MAX_RANGE}`)).body.rounds, []);
});

test('per-IP rate limits on posts and reads', async () => {
  const h = harness();
  const [postLimit] = LIMITS.league_post;
  for (let i = 0; i < postLimit; i++) {
    const answer = await h.post({at: AT, result: result()}, {from: '192.0.2.7'});
    assert.ok(answer.status === 201 || answer.status === 200, `post ${i}`);
  }
  const over = await h.post({at: AT, result: result()}, {from: '192.0.2.7'});
  assert.equal(over.status, 429);
  assert.ok(Number(over.headers.get('retry-after')) > 0);
  assert.equal((await h.post({at: AT, result: result()}, {from: '192.0.2.8'})).status, 200, 'another IP is not limited');
  const [getLimit] = LIMITS.league_get;
  for (let i = 0; i < getLimit; i++) assert.equal((await h.get(`from=${AT}&to=${AT}`, {from: '192.0.2.9'})).status, 200);
  assert.equal((await h.get(`from=${AT}&to=${AT}`, {from: '192.0.2.9'})).status, 429);
});

test('worker: /api/league/* is routed, methods and origin are checked, no DB is 503', async () => {
  const DB = new D1Sqlite();
  const call = (path, init = {}) => worker.fetch(new Request(`${ORIGIN}${path}`, init), {DB});
  assert.equal((await call('/api/league/rounds?from=1&to=2')).status, 200);
  assert.equal((await call('/api/league/rounds?from=1&to=2', {method: 'POST'})).status, 405);
  assert.equal((await call('/api/league/round')).status, 405);
  assert.equal((await call('/api/league/nope')).status, 404);
  const foreign = await call('/api/league/round', {method: 'POST', body: '{}', headers: {'content-type': 'application/json', origin: 'https://evil.example'}});
  assert.equal(foreign.status, 403);
  const none = await worker.fetch(new Request(`${ORIGIN}/api/league/rounds?from=1&to=2`), {});
  assert.equal(none.status, 503);
});

test('wrangler config sends /api/league/* to the Worker', () => {
  const config = JSON.parse(readFileSync(new URL('../wrangler.example.jsonc', import.meta.url), 'utf8'));
  assert.ok(config.assets.run_worker_first.includes('/api/league/*'));
  const migration = readFileSync(new URL('../../accounts/drizzle/0001_league_rounds.sql', import.meta.url), 'utf8');
  assert.match(migration, /CREATE TABLE `toon_league_rounds`/);
});

test('the one-off extra round (21 Nov 2026 13:00 Thai) was before the reopening: no longer a round; 13:00 on other days is not either', () => {
  assert.deepEqual(EXTRA_ROUNDS, [1795240800, 1798554600]);
  assert.ok(1795240800 < START_UNIX && !isSlot(1795240800));
  assert.ok(!isSlot(1795240800 + DAY) && !isSlot(1795240800 + 2 * DAY));
});

test('rounds kept from before the world reopened (START_UNIX) are never handed out again', async () => {
  const h = harness();
  const old = firstRound() - DAY;
  h.DB.sqlite.prepare('INSERT INTO toon_league_rounds (at, result, created_at) VALUES (?, ?, ?)').run(old, JSON.stringify({...result(), at: old}), old);
  assert.equal((await h.post({at: AT, result: result()})).status, 201);
  const list = await h.get(`from=${old - DAY}&to=${AT + DAY}`);
  assert.equal(list.status, 200);
  assert.deepEqual(list.body.rounds.map(r => r.at), [AT], 'only the reopened world\'s rounds');
  assert.notEqual((await h.post({at: old, result: {...result(), at: old}})).status, 201, 'no round before the reopening can be posted');
});

test('the league starts with the opening day\'s 18:00 round (as GuildLeague.LEAGUE_START)', () => {
  const league = readFileSync(new URL('../../../data/guild_league.gd', import.meta.url), 'utf8');
  assert.equal(Number(league.match(/const LEAGUE_START := (\d+)/)[1]), LEAGUE_START);
  assert.equal(firstRound(), LEAGUE_START);
  assert.ok(!isSlot(LEAGUE_START - 6 * 3600) && isSlot(LEAGUE_START));
});
