/** The owner's desk (/api/league/desk, claim, open, close, hosting/worker/desk.mjs) and the
 * special rounds it opens in /api/league/rounds and /round (league.mjs): one owner for
 * good, the rules of a round's start, a round withdrawn in time, results of opened rounds,
 * and a database whose migration has not been applied yet.
 * Run: node hosting/worker/tests/desk.test.mjs */
import test from 'node:test';
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync, readdirSync} from 'node:fs';
import worker from '../worker.mjs';
import {handleLeagueRequest, isSlot, DURATION, SLOTS, TZ, START_UNIX, EXTRA_AHEAD} from '../league.mjs';
import {handleDeskRequest, fixedRounds, cleanCode, DESK_PATHS, LIMITS, LIST_BACK, MAX_AHEAD, MAX_A_DAY, WEEK_MARGIN, MIN_AHEAD, MIN_GAP, OWNER_CODE, OWNER_CODE_HASH} from '../desk.mjs';
import {D1Sqlite} from '../../accounts/tests/d1-sqlite.mjs';

const ORIGIN = 'https://toon.example';
const DAY = 86400;
// 09:00 Thai of a day after the world opened: the day's rounds are 12:00, 18:00 and 20:30.
const DAY0 = (Math.floor((START_UNIX + TZ) / DAY) + 9) * DAY - TZ;
const NOW = DAY0 + 9 * 3600;
const THREE = DAY0 + 15 * 3600;
// A code of these tests alone (never the owner's): its hash goes in through codeHash.
const CODE = 'TOON-TEST-2345-ABCD-WXYZ';
const sha = text => createHash('sha256').update(text).digest('hex');
const OLD_TABLES = readdirSync(new URL('../../accounts/drizzle/', import.meta.url)).filter(n => /^000[0-2].*\.sql$/.test(n)).sort();

function result(at, extra = {}) {
  return {at, g: [1, 2, 3, 4], k: [30, 12, 5, 8], c: [2, 0, 1, 0], held: 1, own: 3, ...extra};
}

function harness({desk = true} = {}) {
  const DB = new D1Sqlite();
  if (!desk) DB.sqlite.exec('DROP TABLE toon_owner_desk');
  const env = {DB};
  let ip = 0;
  const h = {
    DB, env,
    /** A signed-in account; its cookie. */
    account(name) {
      const token = name.padEnd(43, 'x');
      DB.sqlite.prepare('INSERT INTO toon_users (id, username, password_salt, password_hash, password_iterations, recovery_hash, created_at) VALUES (?, ?, ?, ?, 100000, ?, ?)')
        .run(`id-${name}`, name, 'aa', 'bb', 'cc', NOW);
      DB.sqlite.prepare('INSERT INTO toon_sessions (token_hash, user_id, created_at, expires_at) VALUES (?, ?, ?, ?)').run(sha(token), `id-${name}`, NOW, NOW + 90 * DAY);
      return `__Host-toon_session=${token}`;
    },
    async call(path, {method = 'GET', body, cookie = '', now = NOW, from = `198.51.100.${++ip % 250}`, headers = {}, codeHash = sha(CODE)} = {}) {
      const init = {method, headers: {'cf-connecting-ip': from, ...(cookie ? {cookie} : {}), ...headers}};
      if (body !== undefined) {
        init.body = typeof body === 'string' ? body : JSON.stringify(body);
        init.headers['content-type'] ??= 'application/json';
      }
      const request = new Request(`${ORIGIN}${path}`, init);
      const answer = await (DESK_PATHS.includes(path) ? handleDeskRequest(request, env, {now, codeHash}) : handleLeagueRequest(request, env, {now}));
      return {status: answer.status, body: await answer.json(), headers: answer.headers};
    },
    post(path, body, opts = {}) {return h.call(`/api/league/${path}`, {method: 'POST', body, ...opts});},
    desk(opts = {}) {return h.call('/api/league/desk', opts);},
    rounds(opts = {}) {
      const now = opts.now ?? NOW;
      return h.call(`/api/league/rounds?from=${now - 10 * DAY}&to=${now}`, opts);
    },
    rows() {return DB.sqlite.prepare('SELECT kind, at, user_id FROM toon_owner_desk ORDER BY kind, at').all().map(r => ({...r}));},
  };
  return h;
}

/** A harness with an owner; `post` as the owner. */
async function owned() {
  const h = harness();
  const cookie = h.account('owner');
  assert.equal((await h.post('claim', {code: CODE}, {cookie})).status, 200);
  return {h, cookie, open: (at, now = NOW) => h.post('open', {at}, {cookie, now}), close: (at, now = NOW) => h.post('close', {at}, {cookie, now})};
}

test('the first signed-in account with the code becomes the owner, for good', async () => {
  const h = harness();
  const [one, two] = [h.account('one'), h.account('two')];
  assert.deepEqual((await h.desk({cookie: one})).body, {owner: false, rounds: [], now: NOW});
  assert.deepEqual((await h.post('claim', {code: CODE})).body.error.code, 'not_authenticated');
  assert.equal((await h.post('claim', {code: CODE})).status, 401);
  assert.equal((await h.post('claim', {code: 'TOON-TEST-2345-ABCD-WXY2'}, {cookie: one})).body.error.code, 'wrong_code');
  assert.deepEqual(h.rows(), []);
  // Typed as people type: small letters and spaces.
  const claimed = await h.post('claim', {code: ' toon-test - 23 45-abcd-wxyz '}, {cookie: one});
  assert.equal(claimed.status, 200);
  assert.deepEqual(claimed.body, {owner: true});
  assert.deepEqual(h.rows(), [{kind: 'owner', at: 0, user_id: 'id-one'}]);
  // The same account again: fine. Anybody else: the code is dead.
  assert.equal((await h.post('claim', {code: CODE}, {cookie: one})).status, 200);
  const late = await h.post('claim', {code: CODE}, {cookie: two});
  assert.equal(late.status, 409);
  assert.equal(late.body.error.code, 'already_claimed');
  assert.deepEqual(h.rows(), [{kind: 'owner', at: 0, user_id: 'id-one'}]);
  assert.equal((await h.desk({cookie: one})).body.owner, true);
  assert.equal((await h.desk({cookie: two})).body.owner, false);
  assert.equal((await h.desk()).body.owner, false, 'not signed in');
  assert.match((await h.desk({cookie: one})).headers.get('cache-control'), /no-store, private/);
});

test('two accounts claiming at the same moment: exactly one owner', async () => {
  const h = harness();
  const cookies = ['a1', 'a2', 'a3'].map(name => h.account(name));
  const answers = await Promise.all(cookies.map(cookie => h.post('claim', {code: CODE}, {cookie})));
  assert.deepEqual(answers.map(a => a.status).sort(), [200, 409, 409]);
  assert.equal(h.rows().length, 1);
});

test('malformed codes, and the hash that ships until the real one is put in, open nothing', async () => {
  const h = harness();
  const cookie = h.account('one');
  for (const code of ['', null, 7, 'TOON', 'TOON-0000-1111-0000-1111', 'TOON-TEST-2345-ABCD', `${CODE}-WXYZ`, `x${CODE}`]) {
    const answer = await h.post('claim', {code}, {cookie, now: NOW + 3600 * h.rows().length});
    assert.equal(answer.status, 403, String(code));
    assert.equal(answer.body.error.code, 'wrong_code');
  }
  assert.match(OWNER_CODE_HASH, /^[0-9a-f]{64}$/);
  assert.notEqual(OWNER_CODE_HASH, sha(CODE));
  // As the Worker calls it, without the tests' own hash.
  const request = new Request(`${ORIGIN}/api/league/claim`, {method: 'POST', body: JSON.stringify({code: CODE}), headers: {'content-type': 'application/json', cookie}});
  assert.equal((await handleDeskRequest(request, h.env, {now: NOW})).status, 403);
  assert.deepEqual(h.rows(), []);
  assert.ok(OWNER_CODE.test(cleanCode(' toon - test-2345-abcd-WXYZ')));
});

test('the code is tried at most ten times an hour, by IP and by account', async () => {
  const h = harness();
  const [one, two] = [h.account('one'), h.account('two')];
  const [most] = LIMITS.claim;
  assert.equal(most, 10);
  const wrong = {code: 'TOON-AAAA-AAAA-AAAA-AAAA'};
  for (let i = 0; i < most; i++) assert.equal((await h.post('claim', wrong, {cookie: one})).status, 403, `another IP each time ${i}`);
  const over = await h.post('claim', {code: CODE}, {cookie: one});
  assert.equal(over.status, 429, 'the account is out of tries, from any IP');
  assert.ok(Number(over.headers.get('retry-after')) > 0);
  for (let i = 0; i < most; i++) await h.post('claim', wrong, {from: '192.0.2.5'});
  assert.equal((await h.post('claim', {code: CODE}, {cookie: two, from: '192.0.2.5'})).status, 429, 'and an IP, for any account');
  assert.equal((await h.post('claim', {code: CODE}, {cookie: two, now: NOW + 3600})).status, 200, 'an hour later it goes on');
});

test('only the owner opens and withdraws rounds', async () => {
  const {h, cookie, open} = await owned();
  const other = h.account('other');
  for (const path of ['open', 'close']) {
    assert.equal((await h.post(path, {at: THREE})).status, 401);
    const no = await h.post(path, {at: THREE}, {cookie: other});
    assert.equal(no.status, 403);
    assert.equal(no.body.error.code, 'not_owner');
  }
  const answer = await open(THREE);
  assert.equal(answer.status, 201);
  assert.deepEqual(answer.body, {ok: true, at: THREE, rounds: [THREE], now: NOW});
  const again = await open(THREE);
  assert.equal(again.status, 200, 'asked again: the same answer');
  assert.deepEqual(again.body, answer.body);
  assert.deepEqual(h.rows(), [{kind: 'owner', at: 0, user_id: 'id-owner'}, {kind: 'round', at: THREE, user_id: 'id-owner'}]);
  assert.deepEqual((await h.desk({cookie})).body, {owner: true, rounds: [THREE], now: NOW});
});

test('when a round may start: whole minutes, 10 minutes to 7 days ahead, 40 minutes from any other', async () => {
  const {h, cookie, open} = await owned();
  for (const at of [THREE + 1, THREE + 0.5, String(THREE), null, -60, 0]) {
    const no = await h.post('open', {at}, {cookie});
    assert.equal(no.status, 400, String(at));
    assert.equal(no.body.error.code, 'invalid_at');
  }
  assert.equal((await h.post('open', {at: THREE, x: 1}, {cookie})).status, 400);
  assert.equal((await open(NOW + MIN_AHEAD - 60)).body.error.code, 'too_soon');
  assert.equal((await open(NOW - DAY)).body.error.code, 'too_soon');
  assert.equal((await open(NOW + MIN_AHEAD)).status, 201, 'ten minutes ahead to the second');
  assert.equal((await open(NOW + MAX_AHEAD + 60)).body.error.code, 'too_far');
  assert.equal((await open(NOW + MAX_AHEAD)).status, 201);
  // 12:00, 18:00 and 20:30 are the day's own rounds.
  const noon = DAY0 + SLOTS[0];
  for (const [at, other] of [[noon, noon], [noon - MIN_GAP + 60, noon], [noon + MIN_GAP - 60, noon], [DAY0 + 21 * 3600, DAY0 + SLOTS[2]]]) {
    const no = await open(at);
    assert.equal(no.status, 409);
    assert.equal(no.body.error.code, 'too_close');
    assert.equal(no.body.error.other, other, 'the refusal says which round');
  }
  assert.equal((await open(noon - MIN_GAP)).status, 201, 'exactly 40 minutes before one is fine');
  assert.equal((await open(noon + MIN_GAP)).status, 201);
  const near = await open(noon + MIN_GAP + 1800);
  assert.equal(near.body.error.code, 'too_close');
  assert.equal(near.body.error.other, noon + MIN_GAP, 'an opened round counts too');
  // The constant extra rounds count like the rest.
  assert.ok(fixedRounds(1798554600, 1798554600).includes(1798554600));
});

test('no round runs over the end of the league week (Sunday midnight, Thai)', async () => {
  const {open} = await owned();
  assert.equal(new Date((DAY0 + TZ) * 1000).getUTCDay(), 0, 'the tests\' day is a Sunday');
  assert.equal((await open(DAY0 + 23 * 3600 + 31 * 60)).body.error.code, 'week_end');
  assert.equal((await open(DAY0 + DAY - 60)).body.error.code, 'week_end');
  assert.equal((await open(DAY0 + DAY - WEEK_MARGIN)).status, 201);
  assert.equal((await open(DAY0 + DAY + 600)).status, 201, 'the new week has begun');
  assert.equal((await open(DAY0 + 2 * DAY - 60)).status, 201, 'any other midnight is fine');
});

test('at most six opened rounds a Thai day', async () => {
  const {open} = await owned();
  const next = DAY0 + DAY;
  for (let k = 0; k < MAX_A_DAY; k++) assert.equal((await open(next + k * MIN_GAP)).status, 201, `round ${k}`);
  assert.equal((await open(next + MAX_A_DAY * MIN_GAP)).body.error.code, 'day_full');
  assert.equal((await open(next - MIN_GAP)).status, 201, 'the day before has its own six');
  assert.equal((await open(next + DAY)).status, 201);
});

test('two devices of the owner opening at the same moment keep the gap', async () => {
  const {h, open} = await owned();
  const answers = await Promise.all([open(THREE), open(THREE + 600), open(THREE + 1200)]);
  assert.equal(answers.filter(a => a.status === 201).length, 1);
  assert.equal(h.rows().filter(r => r.kind === 'round').length, 1);
});

test('a round is withdrawn until ten minutes before its start', async () => {
  const {h, open, close} = await owned();
  await open(THREE);
  const late = await close(THREE, THREE - MIN_AHEAD + 1);
  assert.equal(late.status, 409);
  assert.equal(late.body.error.code, 'too_late');
  assert.deepEqual((await h.rounds()).body.extra, [THREE]);
  const gone = await close(THREE, THREE - MIN_AHEAD);
  assert.equal(gone.status, 200);
  assert.deepEqual(gone.body, {ok: true, closed: true, at: THREE, rounds: [], now: THREE - MIN_AHEAD});
  assert.deepEqual((await h.rounds()).body.extra, []);
  assert.equal((await close(THREE)).body.closed, false, 'nothing left to withdraw');
  assert.equal((await close(DAY0 + SLOTS[1])).body.closed, false, 'the day\'s own rounds are not the desk\'s');
});

test('GET /rounds tells every device the opened rounds, whatever `to` is', async () => {
  const {h, cookie, open} = await owned();
  await open(THREE);
  await open(NOW + MAX_AHEAD);
  const list = await h.rounds();
  assert.equal(list.status, 200);
  assert.deepEqual(list.body, {rounds: [], extra: [THREE, NOW + MAX_AHEAD], now: NOW});
  assert.ok(EXTRA_AHEAD > MAX_AHEAD);
  assert.deepEqual((await h.call(`/api/league/rounds?from=${THREE + 1}&to=${THREE + 2}`)).body.extra, [NOW + MAX_AHEAD], 'none from before `from`');
  assert.deepEqual((await h.desk({cookie, now: THREE + LIST_BACK + 60})).body.rounds, [NOW + MAX_AHEAD], 'the desk lists three weeks back');
});

test('an opened round\'s result is stored like any other; a withdrawn or unknown one is refused', async () => {
  const {h, open, close} = await owned();
  await open(THREE);
  assert.ok(!isSlot(THREE), 'isSlot stays the code\'s own schedule');
  const over = THREE + DURATION + 5;
  const post = (at, now) => h.post('round', {w: START_UNIX, at, result: result(at)}, {now});
  assert.equal((await post(THREE, THREE + 60)).body.error.code, 'round_not_over');
  assert.equal((await post(THREE, over)).status, 201);
  assert.equal((await post(THREE, over)).status, 200, 'first writer wins');
  assert.deepEqual((await h.rounds({now: over})).body.rounds, [{at: THREE, result: result(THREE)}]);
  assert.equal((await post(THREE + 3600, over + 3600)).body.error.code, 'invalid_round');
  const four = THREE + DAY;
  await open(four);
  await close(four);
  assert.equal((await post(four, four + DURATION)).body.error.code, 'invalid_round');
  for (const at of [null, 'x', THREE + 0.5, 1e300]) assert.equal((await post(at, over)).status, 400, String(at));
});

test('before the migration: the rounds work as ever, there is no owner, the desk says so', async () => {
  const h = harness({desk: false});
  const cookie = h.account('one');
  const at = DAY0 + SLOTS[0];
  const now = at + DURATION + 5;
  assert.equal((await h.post('round', {w: START_UNIX, at, result: result(at)}, {now})).status, 201);
  assert.equal((await h.post('round', {w: START_UNIX, at: THREE, result: result(THREE)}, {now: THREE + DURATION})).status, 400, 'no special round');
  const list = await h.rounds({now});
  assert.equal(list.status, 200);
  assert.deepEqual(list.body, {rounds: [{at, result: result(at)}], extra: [], now});
  assert.deepEqual((await h.desk({cookie})).body, {owner: false, rounds: [], now: NOW});
  assert.equal((await h.post('claim', {code: CODE}, {cookie})).status, 503, 'nobody can become the owner yet');
  assert.equal((await h.post('open', {at: THREE}, {cookie})).status, 503);
});

test('a database that fails is an error, never "no special round" (that would withdraw it everywhere)', async () => {
  const {h, open} = await owned();
  await open(THREE);
  const prepare = h.DB.prepare.bind(h.DB);
  h.DB.prepare = sql => {
    if (/toon_owner_desk/.test(sql)) throw new Error('D1_ERROR: Network connection lost.');
    return prepare(sql);
  };
  assert.equal((await h.rounds()).status, 503);
  h.DB.prepare = sql => {
    if (/toon_owner_desk/.test(sql)) throw new Error('D1_ERROR: no such table: toon_owner_desk: SQLITE_ERROR');
    return prepare(sql);
  };
  assert.deepEqual((await h.rounds()).body.extra, [], 'as D1 words a missing table');
});

test('worker: the desk is routed; methods, origin, type and size are checked', async () => {
  const DB = new D1Sqlite();
  const call = (path, init = {}) => worker.fetch(new Request(`${ORIGIN}${path}`, init), {DB});
  assert.deepEqual(Object.keys(await (await call('/api/league/desk')).json()), ['owner', 'rounds', 'now']);
  assert.equal((await call('/api/league/desk', {method: 'POST'})).status, 405);
  const type = {'content-type': 'application/json'};
  for (const path of ['claim', 'open', 'close']) {
    assert.equal((await call(`/api/league/${path}`)).status, 405);
    assert.equal((await call(`/api/league/${path}`, {method: 'POST', body: '{}', headers: {...type, origin: 'https://evil.example'}})).status, 403);
    assert.equal((await call(`/api/league/${path}`, {method: 'POST', body: '{}', headers: {'content-type': 'text/plain'}})).status, 415);
    assert.equal((await call(`/api/league/${path}`, {method: 'POST', body: '{', headers: type})).status, 400);
    assert.equal((await call(`/api/league/${path}`, {method: 'POST', body: JSON.stringify({code: 'x'.repeat(4000)}), headers: type})).status, 413);
    assert.equal((await call(`/api/league/${path}`, {method: 'POST', body: '{}', headers: {...type, origin: ORIGIN}})).status, 401);
    assert.equal((await worker.fetch(new Request(`${ORIGIN}/api/league/${path}`, {method: 'POST', body: '{}', headers: type}), {})).status, 503);
  }
});

test('the migration makes one table and touches no other', () => {
  const migration = readFileSync(new URL('../../accounts/drizzle/0003_owner_desk.sql', import.meta.url), 'utf8');
  assert.match(migration, /^CREATE TABLE `toon_owner_desk`/);
  assert.match(migration, /PRIMARY KEY\(`kind`, `at`\)/);
  assert.equal(migration.match(/\b(CREATE|ALTER|DROP|DELETE|UPDATE|INSERT)\b/g).length, 1);
  const meta = name => JSON.parse(readFileSync(new URL(`../../accounts/drizzle/meta/${name}`, import.meta.url), 'utf8'));
  assert.ok(meta('_journal.json').entries.some(e => e.tag === '0003_owner_desk'));
  assert.equal(meta('0003_snapshot.json').prevId, meta('0002_snapshot.json').id);
  assert.ok('toon_owner_desk' in meta('0003_snapshot.json').tables);
  assert.equal(OLD_TABLES.length, 3);
});

test('the game knows the same numbers', () => {
  const rounds = readFileSync(new URL('../../../data/league_rounds.gd', import.meta.url), 'utf8');
  assert.equal(Number(rounds.match(/const OPEN_AHEAD := ([\d.]+)/)[1]), MIN_AHEAD);
  assert.equal(Number(rounds.match(/const EXTRA_AHEAD := ([\d.]+) \* 86400\.0/)[1]) * DAY, EXTRA_AHEAD);
  assert.equal(Number(rounds.match(/const WEEK_MARGIN := (\d+)/)[1]), WEEK_MARGIN);
  assert.equal(Number(rounds.match(/const MIN_GAP := (\d+)/)[1]), MIN_GAP);
  assert.equal(Number(rounds.match(/const MAX_A_DAY := (\d+)/)[1]), MAX_A_DAY);
  assert.ok(Number(rounds.match(/const FETCH_EVERY := ([\d.]+)/)[1]) <= 240);
});
