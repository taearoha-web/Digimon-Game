import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {handleAccountRequest, validateBundle, currentWorld, lostStorage, STORAGE_LOSS_UNTIL, WORLD_EPOCH} from '../server/accounts.js';
import {D1Sqlite} from './d1-sqlite.mjs';

const ORIGIN = 'https://toon-tale.example';
const PASSWORD = 'CuteDragonPass2026!';
const OTHER_PASSWORD = 'AnotherStrongPassword2026!';
const sample = (level = 12, name = 'น้องแมว') => ({version: 1, world_epoch: WORLD_EPOCH, class: 'mage', level, name,
  hp: 500, mp: 320, gold: 2000, attrs: {int: 15}, skills: {fireball: 2}, equip: {}, inv: [], storage: [],
  loadout: ['fireball', '', '', '', '', '', '', ''], zone: 'meadow', quests: {}, flags: {daily_last: '2026-10-11'},
  look: {skin: 1}, party: [], paragon: {}, play_time: 3200, future_field: {preserve: true},
});
const bundle = (profile = sample()) => ({slots: {'1': profile}, selectedSlot: 1, storageEpoch: WORLD_EPOCH});

function harness(t) {
  const DB = new D1Sqlite();
  const accountsByCookie = new Map();
  t.after(() => DB.close());
  async function call(path, {method = 'GET', body, cookie, origin = ORIGIN, type = 'application/json', ip = '203.0.113.20', raw, headers = {}} = {}) {
    const request = new Request(`${ORIGIN}/api/account/${path}`, {
      method, headers: {...(accountsByCookie.has(cookie) ? {'x-toon-account-id': accountsByCookie.get(cookie)} : {}),
        ...headers, ...(method === 'POST' ? {'content-type': type, origin} : {}),
        'cf-connecting-ip': ip, ...(cookie ? {cookie} : {})},
      body: method === 'POST' ? raw ?? JSON.stringify(body ?? {}) : undefined,
    });
    const response = await handleAccountRequest(request, {DB});
    const json = await response.json();
    const setCookie = response.headers.get('set-cookie');
    const responseCookie = setCookie?.split(';')[0];
    if (json.user?.id && responseCookie) accountsByCookie.set(responseCookie, json.user.id);
    return {status: response.status, body: json, headers: response.headers, cookie: responseCookie};
  }
  async function register(username = 'toonhero') {
    const created = await call('register', {method: 'POST', body: {username, password: PASSWORD}});
    assert.equal(created.status, 201, JSON.stringify(created.body));
    return created;
  }
  return {DB, call, register};
}

test('registration stores salted PBKDF2 hashes and hash-only secrets, cookie flags and no caching', async t => {
  const {DB, register, call} = harness(t);
  const account = await register(' ToonHero ');
  assert.equal(account.body.user.username, 'toonhero');
  assert.match(account.body.recoveryCode, /^(?:[A-F0-9]{5}-){7}[A-F0-9]{5}$/);
  assert.match(account.headers.get('set-cookie'), /^__Host-toon_session=[A-Za-z0-9_-]{43}; Path=\//);
  for (const flag of ['HttpOnly', 'Secure', 'SameSite=Strict', 'Max-Age=2592000']) assert.ok(account.headers.get('set-cookie').includes(flag));
  assert.equal(account.headers.get('cache-control'), 'no-store, private');
  const stored = DB.sqlite.prepare('SELECT * FROM toon_users').get();
  assert.equal(stored.password_iterations, 100000);
  assert.match(stored.password_salt, /^[a-f0-9]{32}$/);
  assert.match(stored.password_hash, /^[a-f0-9]{64}$/);
  assert.notEqual(stored.password_hash, PASSWORD);
  assert.notEqual(stored.recovery_hash, account.body.recoveryCode);
  const session = DB.sqlite.prepare('SELECT * FROM toon_sessions').get();
  assert.match(session.token_hash, /^[a-f0-9]{64}$/);
  assert.ok(!account.cookie.includes(session.token_hash));
  assert.equal(session.expires_at - session.created_at, 2592000);
  const state = await call('session', {cookie: account.cookie});
  assert.deepEqual(state.body, {user: account.body.user});
  const second = await register('another_id');
  const secondUser = DB.sqlite.prepare('SELECT * FROM toon_users WHERE username = ?').get('another_id');
  assert.notEqual(stored.password_salt, secondUser.password_salt);
  assert.notEqual(stored.password_hash, secondUser.password_hash);
  assert.notEqual(account.body.user.id, second.body.user.id);
});

test('existing IDs collide safely, concurrent duplicate register is atomic and malformed credentials rejected', async t => {
  const {DB, register, call} = harness(t);
  await register();
  const duplicate = await call('register', {method: 'POST', body: {username: 'TOONHERO', password: PASSWORD}});
  assert.equal(duplicate.status, 409);
  assert.equal(duplicate.body.error.code, 'id_unavailable');
  assert.equal(DB.sqlite.prepare('SELECT count(*) AS n FROM toon_sessions').get().n, 1);
  for (const username of ['ab', 'space name', 'ผู้เล่น', '__proto__!', 'a'.repeat(25)]) {
    const result = await call('register', {method: 'POST', body: {username, password: PASSWORD}});
    assert.equal(result.status, 400);
  }
  for (const password of ['short', 'x'.repeat(129), 12345]) {
    const result = await call('register', {method: 'POST', body: {username: 'validid', password}});
    assert.equal(result.status, 400);
  }
  const attempts = await Promise.all([0, 1].map(() => call('register', {method: 'POST', body: {username: 'race_id', password: PASSWORD}})));
  assert.deepEqual(attempts.map(attempt => attempt.status).sort(), [201, 409]);
  assert.equal(DB.sqlite.prepare("SELECT count(*) AS n FROM toon_users WHERE username = 'race_id'").get().n, 1);
});

test('login works across independent devices, wrong and missing IDs have identical errors', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const wrong = await call('login', {method: 'POST', body: {username: 'toonhero', password: OTHER_PASSWORD}});
  const absent = await call('login', {method: 'POST', body: {username: 'absenthero', password: OTHER_PASSWORD}});
  assert.equal(wrong.status, 401);
  assert.deepEqual(wrong.body, absent.body);
  const device2 = await call('login', {method: 'POST', body: {username: 'TOONHERO', password: PASSWORD}});
  assert.equal(device2.status, 200);
  assert.notEqual(device2.cookie, account.cookie);
  assert.deepEqual((await call('session', {cookie: device2.cookie})).body.user, account.body.user);
});

test('unauthenticated, spoofed account and cross-account access cannot access saves', async t => {
  const {register, call} = harness(t);
  const a = await register('account_a');
  const b = await register('account_b');
  assert.equal((await call('save')).status, 401);
  assert.equal((await call('save', {cookie: '__Host-toon_session=not-a-token'})).status, 401);
  assert.equal((await call('save', {cookie: `${a.cookie}; ${b.cookie}`})).status, 401);
  const write = await call('save', {method: 'POST', cookie: a.cookie, body: {expectedRevision: 0, bundle: bundle(), userId: b.body.user.id}});
  assert.equal(write.status, 200);
  assert.equal((await call(`save?userId=${a.body.user.id}`, {cookie: b.cookie})).body.revision, 0);
  assert.equal((await call('save', {cookie: a.cookie})).body.bundle.slots['1'].name, 'น้องแมว');
  const otherHistory = await call('save/history', {cookie: b.cookie});
  assert.deepEqual(otherHistory.body.snapshots, []);
  assert.equal((await call('save/restore', {method: 'POST', cookie: b.cookie, body: {expectedRevision: 0, revision: 1, userId: a.body.user.id}})).status, 404);
});

test('shared-cookie account switches reject stale-tab save/read/history/restore/logout even at matching revisions', async t => {
  const {register, call} = harness(t);
  const a = await register('tab_account_a');
  const b = await register('tab_account_b');
  for (const account of [a, b]) {
    assert.equal((await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle(sample(account === a ? 80 : 20))}})).status, 200);
  }
  // Browser tab A still believes A is signed in but the shared browser cookie
  // was replaced with B's cookie by tab B. The server must detect that switch.
  const staleHeader = {'x-toon-account-id': a.body.user.id};
  for (const path of ['save', 'save/history']) {
    const result = await call(path, {cookie: b.cookie, headers: staleHeader});
    assert.equal(result.status, 409);
    assert.equal(result.body.error.code, 'account_changed');
  }
  const staleSave = await call('save', {method: 'POST', cookie: b.cookie, headers: staleHeader, body: {expectedRevision: 1, bundle: bundle(sample(99))}});
  assert.equal(staleSave.status, 409);
  assert.equal(staleSave.body.error.code, 'account_changed');
  assert.equal((await call('save/restore', {method: 'POST', cookie: b.cookie, headers: staleHeader, body: {expectedRevision: 1, revision: 1}})).status, 409);
  assert.equal((await call('logout', {method: 'POST', cookie: b.cookie, headers: staleHeader})).status, 409);
  const bSave = await call('save', {cookie: b.cookie});
  assert.equal(bSave.body.userId, b.body.user.id);
  assert.equal(bSave.body.revision, 1);
  assert.equal(bSave.body.bundle.slots['1'].level, 20);
  assert.ok((await call('session', {cookie: b.cookie})).body.user);
  assert.equal((await call('save', {cookie: b.cookie, headers: {'x-toon-account-id': ''}})).status, 409);
  assert.equal((await call('save', {cookie: a.cookie})).body.bundle.slots['1'].level, 80);
});

test('ten-slot saves preserve profiles and CAS prevents stale and concurrent device overwrite', async t => {
  const {register, call, DB} = harness(t);
  const account = await register();
  const other = await call('login', {method: 'POST', body: {username: 'toonhero', password: PASSWORD}});
  assert.deepEqual((await call('save', {cookie: account.cookie})).body, {userId: account.body.user.id, revision: 0, bundle: {slots: {}, selectedSlot: 1}, updatedAt: null});
  const full = {slots: Object.fromEntries([1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map(n => [n, sample(n * 10, `Hero ${n}`)])), selectedSlot: 10};
  const first = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: full}});
  assert.equal(first.status, 200);
  assert.equal(first.body.revision, 1);
  assert.match(first.body.updatedAt, /^\d{4}-\d{2}-\d{2}T/);
  assert.deepEqual((await call('save', {cookie: other.cookie})).body.bundle, full);
  const stale = await call('save', {method: 'POST', cookie: other.cookie, body: {expectedRevision: 0, bundle: bundle(sample(1))}});
  assert.equal(stale.status, 409);
  assert.equal(stale.body.revision, 1);
  assert.deepEqual((await call('save', {cookie: account.cookie})).body.bundle, full);
  const race = await Promise.all([account.cookie, other.cookie].map((cookie, i) => call('save', {method: 'POST', cookie, body: {expectedRevision: 1, bundle: bundle(sample(50 + i))}})));
  assert.deepEqual(race.map(result => result.status).sort(), [200, 409]);
  const newest = await call('save', {cookie: account.cookie});
  assert.equal(newest.body.revision, 2);
  const winner = race.findIndex(result => result.status === 200);
  assert.equal(newest.body.bundle.slots['1'].level, 50 + winner);
  assert.equal(DB.sqlite.prepare('SELECT count(*) AS n FROM toon_save_snapshots').get().n, 2);
});

test('last five snapshots are bounded; restoring creates a new revision and stale restore is rejected', async t => {
  const {register, call, DB} = harness(t);
  const account = await register();
  for (let i = 0; i < 8; i++) {
    const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: i, bundle: bundle(sample(i + 1))}});
    assert.equal(saved.status, 200);
  }
  assert.equal(DB.sqlite.prepare('SELECT count(*) AS n FROM toon_save_snapshots').get().n, 5);
  const history = await call('save/history', {cookie: account.cookie});
  assert.deepEqual(history.body.snapshots.map(snapshot => snapshot.revision), [8, 7, 6, 5, 4]);
  assert.equal((await call('save/restore', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 8, revision: 1}})).status, 404);
  const restored = await call('save/restore', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 8, revision: 4}});
  assert.equal(restored.status, 200);
  assert.equal(restored.body.revision, 9);
  assert.equal(restored.body.bundle.slots['1'].level, 4);
  const stale = await call('save/restore', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 8, revision: 7}});
  assert.equal(stale.status, 409);
  assert.equal(stale.body.revision, 9);
  assert.equal((await call('save', {cookie: account.cookie})).body.bundle.slots['1'].level, 4);
  assert.equal(DB.sqlite.prepare('SELECT count(*) AS n FROM toon_save_snapshots').get().n, 5);
});

// A phone uploads every few seconds: the five newest snapshots covered about a minute, so a
// hero that went back from ★300 to ★250 could not be found on the server any more. The
// last save of each recent day is kept too, and can be restored.
test('the last save of each of the recent days is kept as a snapshot and can be restored', async t => {
  const {register, call, DB} = harness(t);
  const account = await register();
  let clock = Date.UTC(2026, 10, 1, 5);
  t.mock.method(Date, 'now', () => clock);
  const stars = level => ({...sample(100), paragon: {level, exp: 0, points: 0, spent: 0, alloc: {}}});
  let revision = 0;
  const save = async level => {
    const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, bundle: bundle(stars(level))}});
    assert.equal(saved.status, 200, JSON.stringify(saved.body));
    revision = saved.body.revision;
  };
  // 20 days of play, 30 autosaves a day; the hero reaches ★300 on day 18 and is at ★250 after.
  for (let day = 0; day < 20; day++) {
    for (let i = 0; i < 30; i++) { await save(day < 18 ? 100 + day * 10 : 250); clock += 10_000; }
    clock += 86_400_000 - 300_000;
  }
  const kept = DB.sqlite.prepare('SELECT revision, updated_at FROM toon_save_snapshots ORDER BY revision DESC').all();
  assert.ok(kept.length <= 5 + 14, `${kept.length} snapshots kept`);
  const days = new Set(kept.map(row => Math.floor((row.updated_at + 7 * 3600) / 86400)));
  assert.ok(days.size >= 14, `snapshots of ${days.size} days kept`);
  const history = await call('save/history', {cookie: account.cookie});
  assert.equal(history.body.snapshots.length, kept.length);
  // The ★270 day (day 17, the last before the loss) is still there and comes back.
  const day17 = kept.find(row => JSON.parse(DB.sqlite.prepare('SELECT bundle FROM toon_save_snapshots WHERE revision = ?').get(row.revision).bundle).slots['1'].paragon.level === 270);
  assert.ok(day17, 'the last save before the loss is kept');
  const restored = await call('save/restore', {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, revision: day17.revision}});
  assert.equal(restored.status, 200);
  assert.equal(restored.body.bundle.slots['1'].paragon.level, 270);
});

// The storage every character shares (SharedStorage in the game) rides in the bundle as
// "storage" (items) and "storageMigrated" (the old per-character storages moved in).
test('the shared storage is saved with the characters, validated, and never dropped by an old game', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const potion = {kind: 'potion', id: 'hp_s', count: 5};
  const sword = {kind: 'equip', uid: 'u1', slot: 'weapon', base: 'sword', class: 'warrior', level: 40, rarity: 2, stats: {atk: 120}};
  const shared = (items = [potion, sword], record = {'u:u1': 1}) => ({...bundle(), storage: items, storageMigrated: record});
  // An account saved by a game from before the shared storage takes the first shared save.
  assert.equal((await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle()}})).status, 200);
  const first = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: shared()}});
  assert.equal(first.status, 200, JSON.stringify(first.body));
  assert.deepEqual((await call('save', {cookie: account.cookie})).body.bundle, shared(), 'storage and record round-trip unchanged');
  // An empty shared storage is still a shared storage (and keeps the field).
  assert.equal((await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 2, bundle: shared([], {})}})).status, 200);
  assert.deepEqual((await call('save', {cookie: account.cookie})).body.bundle.storage, []);
  assert.equal((await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 3, bundle: shared()}})).status, 200);
  // Up to 150 + 10 * 80 entries (old storages moved in over a full shared one), no more.
  const full = Array.from({length: 950}, (_, i) => ({...potion, id: 'mp_s', count: i + 1}));
  assert.equal((await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 4, bundle: shared(full)}})).status, 200);
  for (const bad of [
    shared([...full, potion]), shared('items'), shared([42]), shared([[potion]]), shared([{id: 'hp_s'}]),
    shared([potion], []), shared([potion], {'u:u1': 0}), shared([potion], {'u:u1': 1.5}), shared([potion], {['x'.repeat(65)]: 1}),
  ]) {
    const refused = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 5, bundle: bad}});
    assert.equal(refused.status, 400, JSON.stringify(refused.body));
  }
  // A game from before the shared storage (no "storage" field) cannot replace it, even at
  // the right revision; a stale one still gets the usual conflict.
  const outdated = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 5, bundle: bundle(sample(30))}});
  assert.equal(outdated.status, 409);
  assert.equal(outdated.body.error.code, 'client_outdated');
  const stale = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 2, bundle: bundle(sample(30))}});
  assert.equal(stale.status, 409);
  assert.equal(stale.body.error.code, 'save_conflict');
  const kept = await call('save', {cookie: account.cookie});
  assert.equal(kept.body.revision, 5);
  assert.equal(kept.body.bundle.storage.length, 950);
  assert.equal(kept.body.bundle.slots['1'].level, 12);
  // A snapshot restore brings back the storage that revision had.
  const restored = await call('save/restore', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 5, revision: 4}});
  assert.equal(restored.status, 200);
  assert.deepEqual(restored.body.bundle.storage, [potion, sword]);
  assert.deepEqual(restored.body.bundle.storageMigrated, {'u:u1': 1});
});

// Gold in the shared storage ("storageGold"). A page from before it sends the items without
// it: the gold the account holds stays; a page that knows it decides.
test('the gold in the shared storage is saved, validated, and not wiped by an old page', async t => {
  const {register, call, DB} = harness(t);
  const account = await register();
  const shared = (gold, level = 12) => ({...bundle(sample(level)), storage: [{kind: 'potion', id: 'hp_s', count: 5}], storageMigrated: {}, ...(gold === undefined ? {} : {storageGold: gold})});
  let revision = 0;
  const save = async (value, status = 200) => {
    const result = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, bundle: value}});
    assert.equal(result.status, status, JSON.stringify(result.body));
    if (status === 200) revision = result.body.revision;
    return result;
  };
  const online = async () => (await call('save', {cookie: account.cookie})).body.bundle;
  // An old page on an account without stored gold: no field appears.
  await save(shared(undefined));
  assert.equal('storageGold' in await online(), false);
  await save(shared(250_000_000));
  assert.deepEqual(await online(), shared(250_000_000), 'round-trips unchanged');
  // The old page plays on and uploads twice: its heroes are taken, the gold stays.
  await save(shared(undefined, 20));
  await save(shared(undefined, 21));
  let now = await online();
  assert.deepEqual([now.storageGold, now.slots['1'].level], [250_000_000, 21]);
  // A page that knows the field takes gold out, down to none.
  await save(shared(1_000, 21));
  assert.equal((await online()).storageGold, 1_000);
  await save(shared(0, 21));
  await save(shared(undefined, 22));
  assert.equal((await online()).storageGold ?? 0, 0, 'taken out stays taken out');
  for (const bad of [-1, 1.5, '5', null, true, [], {}, 1_000_000_000_001]) {
    const refused = await save(shared(bad), 400);
    assert.equal(refused.body.error.code, 'invalid_save', JSON.stringify(bad));
  }
  await save(shared(1_000_000_000_000));
  // A stale old page gets the usual conflict, not the gold.
  const stale = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: shared(undefined)}});
  assert.deepEqual([stale.status, stale.body.error.code], [409, 'save_conflict']);
  // The history tells the gold of each copy; a restore brings that copy's gold, like its items.
  const history = (await call('save/history', {cookie: account.cookie})).body.snapshots;
  const rich = history.find(row => row.gold === 250_000_000);
  assert.ok(rich, JSON.stringify(history));
  const restored = await call('save/restore', {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, revision: rich.revision}});
  assert.equal(restored.status, 200, JSON.stringify(restored.body));
  assert.equal(restored.body.bundle.storageGold, 250_000_000);
  revision = restored.body.revision;
  // Gold a save from the old world holds is not kept.
  const old = {...shared(9_000), storageEpoch: WORLD_EPOCH - 1};
  DB.sqlite.prepare('UPDATE toon_saves SET bundle = ? WHERE user_id = ?').run(JSON.stringify(old), account.body.user.id);
  assert.equal((await online()).storageGold, 0, 'nor handed out');
  await save(shared(undefined));
  assert.equal((await online()).storageGold ?? 0, 0);
});

test('logout revokes current device only; expired sessions are rejected', async t => {
  const {register, call, DB} = harness(t);
  const account = await register();
  const other = await call('login', {method: 'POST', body: {username: 'toonhero', password: PASSWORD}});
  const loggedOut = await call('logout', {method: 'POST', cookie: account.cookie});
  assert.equal(loggedOut.status, 200);
  assert.match(loggedOut.headers.get('set-cookie'), /Max-Age=0/);
  assert.equal((await call('session', {cookie: account.cookie})).body.user, null);
  assert.equal((await call('save', {cookie: account.cookie})).status, 401);
  assert.ok((await call('session', {cookie: other.cookie})).body.user);
  DB.sqlite.prepare('UPDATE toon_sessions SET expires_at = 1').run();
  assert.equal((await call('session', {cookie: other.cookie})).body.user, null);
});

test('recovery resets password, rotates single-use recovery code and revokes all existing sessions', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const other = await call('login', {method: 'POST', body: {username: 'toonhero', password: PASSWORD}});
  await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle(sample(87))}});
  const incorrect = await call('reset-password', {method: 'POST', body: {username: 'toonhero', recoveryCode: 'WRONG', password: OTHER_PASSWORD}});
  assert.equal(incorrect.status, 401);
  const recovered = await call('reset-password', {method: 'POST', body: {username: 'toonhero', recoveryCode: account.body.recoveryCode.toLowerCase(), password: OTHER_PASSWORD}});
  assert.equal(recovered.status, 200);
  assert.notEqual(recovered.body.recoveryCode, account.body.recoveryCode);
  assert.equal((await call('session', {cookie: account.cookie})).body.user, null);
  assert.equal((await call('session', {cookie: other.cookie})).body.user, null);
  assert.equal((await call('save', {cookie: recovered.cookie})).body.bundle.slots['1'].level, 87);
  assert.equal((await call('reset-password', {method: 'POST', body: {username: 'toonhero', recoveryCode: account.body.recoveryCode, password: PASSWORD}})).status, 401);
  assert.equal((await call('login', {method: 'POST', body: {username: 'toonhero', password: PASSWORD}})).status, 401);
  assert.equal((await call('login', {method: 'POST', body: {username: 'toonhero', password: OTHER_PASSWORD}})).status, 200);
});

test('persistent atomic IP rate limits apply to signup/login/reset without targeted ID lockout', async t => {
  const {register, call, DB} = harness(t);
  // The limits count in fixed 15-minute windows of the wall clock: a run that straddles a
  // window's end would start a fresh count halfway (401 instead of 429). Begin just after
  // the boundary when one is less than 25 s away.
  const left = 900 - (Date.now() / 1000) % 900;
  if (left < 25) await new Promise(resolve => setTimeout(resolve, (left + 1) * 1000));
  await register();
  for (let i = 0; i < 30; i++) assert.equal((await call('login', {method: 'POST', body: {username: 'toonhero', password: OTHER_PASSWORD}})).status, 401);
  const limited = await call('login', {method: 'POST', body: {username: 'toonhero', password: OTHER_PASSWORD}});
  assert.equal(limited.status, 429);
  assert.ok(Number(limited.headers.get('retry-after')) > 0);
  assert.equal((await call('login', {method: 'POST', body: {username: 'toonhero', password: PASSWORD}, ip: '203.0.113.99'})).status, 200);
  for (let i = 0; i < 30; i++) assert.equal((await call('reset-password', {method: 'POST', body: {username: 'toonhero', recoveryCode: 'bad', password: PASSWORD}})).status, 401);
  assert.equal((await call('reset-password', {method: 'POST', body: {username: 'toonhero', recoveryCode: 'bad', password: PASSWORD}})).status, 429);
  for (let i = 0; i < 4; i++) assert.equal((await call('register', {method: 'POST', body: {username: `other_${i}`, password: PASSWORD}})).status, 201);
  assert.equal((await call('register', {method: 'POST', body: {username: 'too_many', password: PASSWORD}})).status, 429);
  DB.sqlite.prepare("INSERT INTO toon_rate_limits VALUES ('oldbucket',1,1)").run();
  await call('login', {method: 'POST', body: {username: 'differenthero', password: PASSWORD}, ip: '203.0.113.21'});
  assert.equal(DB.sqlite.prepare("SELECT count(*) AS n FROM toon_rate_limits WHERE bucket = 'oldbucket'").get().n, 0);
});

test('same-origin JSON-only writes block CSRF; request sizes, malformed JSON and unsupported methods bounded', async t => {
  const {register, call} = harness(t);
  const account = await register();
  assert.equal((await call('logout', {method: 'POST', cookie: account.cookie, origin: 'https://attacker.example'})).status, 403);
  assert.equal((await call('save', {method: 'POST', cookie: account.cookie, origin: 'null', body: {expectedRevision: 0, bundle: bundle()}})).status, 403);
  assert.equal((await call('login', {method: 'POST', type: 'text/plain', body: {username: 'toonhero', password: PASSWORD}})).status, 415);
  assert.equal((await call('login', {method: 'POST', raw: '{bad'})).status, 400);
  assert.equal((await call('login', {method: 'POST', raw: '[]'})).status, 400);
  assert.equal((await call('login', {method: 'POST', raw: '{}', headers: {'content-length': '10000000'}})).status, 413);
  assert.equal((await call('login', {method: 'POST', raw: 'x'.repeat(4097)})).status, 413);
  const request = new Request(`${ORIGIN}/api/account/save`, {method: 'DELETE', headers: {cookie: account.cookie, origin: ORIGIN}});
  assert.equal((await handleAccountRequest(request, {DB: new D1Sqlite()})).status, 405);
  assert.equal((await call('reserved-signin')).status, 404);
  assert.equal((await call('session', {cookie: account.cookie})).status, 200);
});

test('the sky isle collectibles are accepted: chest, fragment and egg stacks, the fragment costume, the sky dragon mount', async t => {
  const {register, call} = harness(t);
  const account = await register();
  // SkyIsleLoot in the game: three stackable "jewel" items, the costume dragon_god (an
  // item, worn through rshop.cos) and the mount sky_dragon at a level of 1-5.
  const isle = {...sample(), mounts: {sky_dragon: 5, fire_drake: 1}, mount: 'sky_dragon',
    inv: [{kind: 'jewel', id: 'dragon_chest', count: 12}, {kind: 'jewel', id: 'dragon_fragment', count: 49},
      {kind: 'jewel', id: 'sky_dragon_egg', count: 2}, {kind: 'costume', id: 'dragon_god', rarity: 4}],
    rshop: {lc: 0, ep: 0, own: ['dragon_god'], cos: 'dragon_god', trail: '', ncol: ''}, flags: {cos_item_dragon_god: 1}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle(isle)}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  const over = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: bundle({...isle, mounts: {sky_dragon: 6}})}});
  assert.equal(over.status, 400, 'a mount past Lv.5 is refused');
});

test('the dragon hunt record is accepted with its rewards and refused when malformed', async t => {
  const {register, call} = harness(t);
  const account = await register();
  // DragonHunt in the game: profile.dhunt {n, pts, got (7 milestone bits), kills, golden},
  // its rewards plain stacks, its title a flag counter.
  const hunter = {...sample(), dhunt: {n: 0, pts: 2150, got: 127, kills: 12, golden: 38}, flags: {dhunt_top: 1},
    inv: [{kind: 'jewel', id: 'set_core', count: 4}, {kind: 'jewel', id: 'sky_dragon_egg', count: 1}]};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle(hunter)}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  let revision = 1;
  for (const dhunt of [[], {got: 128}, {pts: -1}, {pts: 1.5}, {n: 'x'}, {n: -2}, {junk: 1}, {kills: 'many'}]) {
    const bad = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, bundle: bundle({...hunter, dhunt})}});
    assert.equal(bad.status, 400, JSON.stringify(dhunt));
  }
  const fresh = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, bundle: bundle({...sample(), dhunt: {n: -1, pts: 0, got: 0, kills: 0, golden: 0}})}});
  assert.equal(fresh.status, 200, JSON.stringify(fresh.body));
});

test('mount levels and the old list of owned mounts are both accepted', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const levels = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle({...sample(), mounts: {thunder_wolf: 5, griffin: 1}, mount: 'griffin'})}});
  assert.equal(levels.status, 200, JSON.stringify(levels.body));
  const legacy = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: bundle({...sample(), mounts: ['thunder_wolf'], mount: 'thunder_wolf'})}});
  assert.equal(legacy.status, 200, JSON.stringify(legacy.body));
  // The pet (PetData in the game): saves with one and old saves without one.
  const pet = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 2, bundle: bundle({...sample(), pet: 'earth'})}});
  assert.equal(pet.status, 200, JSON.stringify(pet.body));
});

// The dragon tomb's items (DungeonData in the game): the material เกล็ดมังกรโบราณ is a jewel,
// the exchange gear เครื่องรางมังกร / แหวนเขี้ยวมังกร is Lv.120 equipment of no class with
// a "dungeon" key; both save in the bag, the storage, the stall and the shared storage.
test('the dragon tomb\'s material, its gear and the tomb flags are accepted', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const scale = {kind: 'jewel', id: 'dragon_scale', count: 5};
  const charm = {kind: 'equip', uid: 'd1', slot: 'amulet', base: 'amulet', name: 'เครื่องรางมังกร', rarity: 4, level: 120, class: '',
    stats: {hp: 1900, mp: 1600, atk: 120, def: 110, crit: 0.05}, price: 60000, plus: 0, dungeon: 'dragon_tomb'};
  const ring = {...charm, uid: 'd2', slot: 'ring', base: 'ring', name: 'แหวนเขี้ยวมังกร', price: 50000};
  const profile = {...sample(100), inv: [charm, scale], storage: [ring], equip: {amulet: {...charm, uid: 'd3'}}, paragon: {level: 60, exp: 0},
    flags: {tomb_day: '2026-03-02', tomb_runs: 1, tomb_open: '2026-03-02#1', tomb_week: 2966, tomb_clears: 3, tomb_best: 250, tomb_fast: 1, tomb_shop: 1},
    stall: {lots: [{lot: 1, price: 90000, item: ring}], log: [], next: 2, tick: 0}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: {...bundle(profile), storage: [scale, charm], storageMigrated: {}}}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  const back = await call('save', {cookie: account.cookie});
  assert.deepEqual(back.body.bundle.slots['1'].inv, [charm, scale]);
  assert.deepEqual(back.body.bundle.slots['1'].flags.tomb_open, '2026-03-02#1');
  assert.deepEqual(back.body.bundle.storage, [scale, charm]);
});

const LEAGUE_WAR = {at: 1794200000, a: 1, b: 2, win: 1, ca: 2, cb: 0, held: 1, ka: 30, kb: 12};

test('the weekly guild league record is accepted', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const league = {week: 2966, wars: [LEAGUE_WAR], prev_week: 2965, prev_wars: [], claimed: 2965, ann: 2966, shop_week: 2966, shop: {set_core: 2, crown: 1}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle({...sample(), league})}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), league: {week: 1}})));
  // The four guilds: Titan (3) and 3DLnw (4) too, a registration for a round.
  const four = {...sample(), flags: {...(sample().flags ?? {}), guild: 4, guild4: 1}, guild_leaders: {'3': '', '4': 'Tor_Warrior'},
    league: {week: 2966, wars: [{...LEAGUE_WAR, a: 4, b: 3, win: 3, held: 0}], reg: 1794300000, told: -1}};
  const fourSaved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: bundle(four)}});
  assert.equal(fourSaved.status, 200, JSON.stringify(fourSaved.body));
  for (const g of [0, 1, 2, 3]) assert.doesNotThrow(() => validateBundle(bundle({...sample(), flags: {guild: g}})));
  // A round of the four-guild war the hero fought or watched (GuildLeague.ROUND_KEYS),
  // beside an older two-guild war in the same season.
  const round = {at: 1794135600, g1: 1, g2: 2, g3: 3, g4: 4, k1: 40, k2: 31, k3: 55, k4: 12, c1: 0, c2: 0, c3: 1, c4: 0, held: 3, own: 1};
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), league: {week: 2966, wars: [LEAGUE_WAR, round], prev_wars: [round]}})));
  const roundSaved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 2, bundle: bundle({...sample(), league: {week: 2966, wars: [round]}})}});
  assert.equal(roundSaved.status, 200, JSON.stringify(roundSaved.body));
  for (const bad of [{...round, g1: 5}, {...round, held: 7}, {...round, own: -1}, {...round, k1: 1.5}, {...round, extra: 1}, (({c4, ...rest}) => rest)(round)]) {
    assert.throws(() => validateBundle(bundle({...sample(), league: {wars: [bad]}})), /guild league record/);
  }
});

test('the guild hall notice (hall_notice) and the hall blessing flags are accepted, a long or non-text notice is not', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const hall = {...sample(), flags: {...(sample().flags ?? {}), guild: 2, guild4: 1, hall_until: 1794300000, hall_tier: 1},
    hall_notice: 'นัดรวมพลรอบ 21:30 คืนนี้ ยาเต็มกระเป๋า เราจะเอาปราสาทมาให้ได้!'};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle(hall)}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  const read = await call('save', {cookie: account.cookie});
  assert.equal(read.status, 200);
  assert.equal(read.body.bundle.slots['1'].hall_notice, hall.hall_notice);
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), hall_notice: ''})));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), hall_notice: 'ก'.repeat(160)})));
  for (const bad of [{...sample(), hall_notice: 'ก'.repeat(161)}, {...sample(), hall_notice: 5}, {...sample(), hall_notice: ['x']}]) {
    assert.throws(() => validateBundle(bundle(bad)), /guild hall notice/);
  }
});

test('the league emperor bonus season (emp_claimed) is accepted and checked like the other season numbers', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const league = {week: 2968, wars: [], prev_week: 2967, prev_wars: [], claimed: 2967, emp_claimed: 2967, ann: 2968};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle({...sample(), league, flags: {...(sample().flags ?? {}), lg_emperor: 1}})}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), league: {week: 2968, emp_claimed: -1}})));
  for (const bad of ['2967', 2967.5, -2, null, true]) {
    assert.throws(() => validateBundle(bundle({...sample(), league: {week: 2968, emp_claimed: bad}})), /guild league record/);
  }
  // The game's GuildLeague.INT_KEYS and the server's list name the same keys.
  const game = readFileSync(new URL('../../../data/guild_league.gd', import.meta.url), 'utf8');
  const keys = JSON.parse(game.match(/const INT_KEYS: Array\[String\] = (\[[^\]]*\])/)[1]);
  for (const key of keys) assert.doesNotThrow(() => validateBundle(bundle({...sample(), league: {[key]: 1}})), key);
  assert.ok(keys.includes('emp_claimed'));
});

const legendPair = (week = 2973, guild = 1, extra = {}) => ({kind: 'equip', uid: `lw${week}`, slot: 'wings', base: 'wings', wing: 'priest',
  plus: 0, set: '', name: 'ปีกตำนานแห่งกิลด์ Alpha', rarity: 4, level: 1, class: '',
  stats: {atk: 1414, matk: 1456, hp: 5822, def: 624, mp: 2391, crit: 0.2}, price: 0, legend_week: week, legend_guild: guild, look: 'legend_wings', ...extra});

test('the legendary guild wings are checked: fixed fields and stats, one pair a season an account', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const record = {done: 2974, hold: {'2973': {g: 1, n: '', s: 1}, '2974': {g: 1, n: 'Tor_Warrior', s: 2}}, hand: {'2974': 'Tor_Warrior'}};
  const worn = {...sample(), equip: {wings: legendPair(2973)}, legend_wings: record};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: {slots: {'1': worn, '2': {...sample(), inv: [legendPair(2974, 2)]}}, selectedSlot: 1, storageEpoch: WORLD_EPOCH, storage: [legendPair(2975, 3)]}}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  // The game's fixed stats and models are the server's.
  const game = readFileSync(new URL('../../../data/legend_wings.gd', import.meta.url), 'utf8');
  const stats = game.match(/const STATS := (\{[^}]*\})/)[1];
  assert.deepEqual(JSON.parse(stats), {atk: 1414, matk: 1456, hp: 5822, def: 624, mp: 2391, crit: 0.2});
  const models = JSON.parse(game.match(/const MODELS: Array\[String\] = (\[[^\]]*\])/)[1]);
  for (const model of models) assert.doesNotThrow(() => validateBundle(bundle({...sample(), inv: [legendPair(2973, 1, {wing: model})]})), model);
  assert.equal(models.length, 9);
  // The first season a pair is stamped with is the game's (LegendWings.FROM_WEEK =
  // GuildLeague.FINAL_FROM_WEEK, the season of the world's first round): it is accepted, the
  // season before is not.
  assert.match(game, /const FROM_WEEK := GuildLeague\.FINAL_FROM_WEEK/);
  const fromWeek = Number(readFileSync(new URL('../../../data/guild_league.gd', import.meta.url), 'utf8').match(/const FINAL_FROM_WEEK := (\d+)/)[1]);
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), inv: [legendPair(fromWeek)]})));
  assert.throws(() => validateBundle(bundle({...sample(), inv: [legendPair(fromWeek - 1)]})), /legendary guild wings/);
  // Two pairs of one season anywhere in the account are refused: two bags, bag and worn,
  // a bag and the shared storage.
  assert.throws(() => validateBundle({slots: {'1': {...sample(), inv: [legendPair(2973)]}, '2': {...sample(), inv: [legendPair(2973, 2)]}}, selectedSlot: 1}), /one pair a season/);
  assert.throws(() => validateBundle(bundle({...sample(), inv: [legendPair(2973)], equip: {wings: legendPair(2973)}})), /one pair a season/);
  assert.throws(() => validateBundle({slots: {'1': {...sample(), inv: [legendPair(2973)]}}, selectedSlot: 1, storageEpoch: WORLD_EPOCH, storage: [legendPair(2973)]}), /one pair a season/);
  assert.doesNotThrow(() => validateBundle({slots: {'1': {...sample(), inv: [legendPair(2973)]}}, selectedSlot: 1, storageEpoch: WORLD_EPOCH, storage: [legendPair(2974)]}));
  const rejected = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: {slots: {'1': worn, '2': {...sample(), inv: [legendPair(2973, 2)]}}, selectedSlot: 1}}});
  assert.equal(rejected.status, 400);
  assert.equal(rejected.body.error.code, 'invalid_save');
  assert.match(rejected.body.error.message, /one pair a season/);
  // A tampered pair: wrong stats, class lock, level, rarity, season, guild, model, extra stat.
  for (const bad of [{stats: {...legendPair().stats, atk: 9999}}, {class: 'mage'}, {level: 100}, {rarity: 3}, {legend_week: 2972}, {legend_guild: 5},
      {wing: 'darklord'}, {stats: {...legendPair().stats, speed: 1}}, {star_tier: 100}, {slot: 'armor', base: 'armor'}, {legend_week: '2973'}]) {
    assert.throws(() => validateBundle(bundle({...sample(), inv: [legendPair(2973, 1, bad)]})), /legendary guild wings/, JSON.stringify(bad));
  }
  // Never on a stall.
  assert.throws(() => validateBundle(bundle({...sample(), stall: {lots: [{lot: 1, price: 1, item: legendPair()}], log: []}})), /stall/);
  // The record: seasons, guilds 1-4, names, streaks.
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), legend_wings: {done: -1, hold: {}, hand: {}}})));
  for (const bad of [{done: 'x'}, {hold: {'2973': {g: 5, n: '', s: 1}}}, {hold: {'2973': {g: 1, n: 3, s: 1}}}, {hold: {'2973': {g: 1, n: ''}}},
      {hold: {abc: {g: 1, n: '', s: 1}}}, {hand: {'2973': 5}}, {other: 1}, []]) {
    assert.throws(() => validateBundle(bundle({...sample(), legend_wings: bad})), /legendary guild wings record/, JSON.stringify(bad));
  }
});

const dragonWeapon = (extra = {}) => ({kind: 'equip', uid: 'dg1', slot: 'weapon', base: 'staff', plus: 0, set: '',
  name: 'คทาเทพมังกรดารา', rarity: 4, level: 400, class: 'mage', dragon: 1, stats: {matk: 2100, hp: 900, mp: 500, crit: 0.07, def: 90}, price: 900000, ...extra});
const dragonWings = (extra = {}) => ({kind: 'equip', uid: 'dg2', slot: 'wings', base: 'wings', wing: 'mage', plus: 0, set: '',
  name: 'ปีกเทพมังกรดารา', rarity: 4, level: 400, class: 'mage', dragon: 1, stats: {matk: 1080, hp: 2850, def: 293, mp: 1700, crit: 0.125}, price: 900000, ...extra});

test('the Dragon God weapon and 300-star wings are checked: fixed fields, class weapon kind, never another tier', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const hero = {...sample(100), paragon: {level: 300}, equip: {weapon: dragonWeapon({plus: 15}), wings: dragonWings({plus: 7})},
    inv: [dragonWeapon({class: 'warrior', base: 'sword', uid: 'dg3'})], stall: {lots: [{lot: 1, price: 5000000, item: dragonWings({uid: 'dg4'})}], log: []}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: {slots: {'1': hero}, selectedSlot: 1, storageEpoch: WORLD_EPOCH, storage: [dragonWings({class: 'darklord', wing: 'darklord', uid: 'dg5'})]}}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  // The server's weapon kinds are the game's (StarGearData.WEAPON_KIND), and the level is DragonGearData's.
  const kinds = readFileSync(new URL('../../../data/star_gear_data.gd', import.meta.url), 'utf8').match(/const WEAPON_KIND := (\{[^}]*\})/)[1];
  for (const [cls, kind] of Object.entries(JSON.parse(kinds))) {
    assert.doesNotThrow(() => validateBundle(bundle({...sample(), inv: [dragonWeapon({class: cls, base: kind})]})), cls);
    assert.doesNotThrow(() => validateBundle(bundle({...sample(), inv: [dragonWings({class: cls, wing: cls})]})), cls);
  }
  const game = readFileSync(new URL('../../../data/dragon_gear_data.gd', import.meta.url), 'utf8');
  assert.match(game, /const STARS := 300\n/);
  assert.match(game, /const LEVEL := 100 \+ STARS\n/);
  assert.match(game, /const RARITY := 4\n/);
  // A look sent between players carries no stats: the fixed fields alone are enough.
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), inv: [dragonWeapon({stats: undefined})]})));
  for (const bad of [{dragon: 2}, {dragon: true}, {level: 300}, {level: 401}, {rarity: 3}, {class: ''}, {class: 'vagabond'}, {base: 'sword'}, {plus: 16},
      {star_tier: 200}, {set_gear: 'mage'}, {collection: 'lotus_200'}, {legend_week: 2967}, {slot: 'armor', base: 'armor'}, {kind: 'jewel'},
      {stats: {atk: -1}}, {stats: {speed: 5}}, {stats: {matk: 1e9}}, {stats: []}]) {
    assert.throws(() => validateBundle(bundle({...sample(), inv: [dragonWeapon(bad)]})), /Dragon God item is invalid/, JSON.stringify(bad));
  }
  for (const bad of [{wing: 'warrior'}, {base: 'staff'}, {level: 200}, {class: 'priest'}]) {
    assert.throws(() => validateBundle(bundle({...sample(), equip: {wings: dragonWings(bad)}})), /Dragon God item is invalid/, JSON.stringify(bad));
    assert.throws(() => validateBundle({...bundle(), storage: [dragonWings(bad)]}), /Dragon God item in the shared storage/, JSON.stringify(bad));
    assert.throws(() => validateBundle(bundle({...sample(), stall: {lots: [{lot: 1, price: 9, item: dragonWings(bad)}], log: []}})), /Dragon God item is invalid/, JSON.stringify(bad));
  }
  const rejected = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: bundle({...hero, equip: {weapon: dragonWeapon({level: 100})}})}});
  assert.equal(rejected.status, 400);
});

const star350Piece = (extra = {}) => ({kind: 'equip', uid: 's35', slot: 'armor', base: 'armor', plus: 0, set: '',
  name: 'เกราะมังกรฟ้าดาราเมฆา', rarity: 4, level: 450, class: 'mage', star350: 1, stats: {def: 900, hp: 4000}, price: 1000000, ...extra});

test('the 350-star set pieces are checked: fixed fields, class weapon kind, never another tier', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const hero = {...sample(100), paragon: {level: 350}, equip: {armor: star350Piece({plus: 12})},
    inv: [star350Piece({slot: 'weapon', base: 'staff', uid: 's36'}), star350Piece({slot: 'ring', base: 'ring', uid: 's37'})]};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: {slots: {'1': hero}, selectedSlot: 1, storageEpoch: WORLD_EPOCH, storage: [star350Piece({class: 'warrior', uid: 's38'})]}}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  const game = readFileSync(new URL('../../../data/star350_gear_data.gd', import.meta.url), 'utf8');
  assert.match(game, /const STARS := 350\n/);
  assert.match(game, /const LEVEL := 100 \+ STARS\n/);
  assert.match(game, /const RARITY := 4\n/);
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), inv: [star350Piece({stats: undefined})]})));
  for (const bad of [{star350: 2}, {level: 600}, {rarity: 3}, {class: 'vagabond'}, {base: 'helm'}, {slot: 'wings', base: 'wings'}, {plus: 16},
      {star_tier: 200}, {set_gear: 'mage'}, {dragon: 1}, {star500: 1}, {stats: {speed: 5}}, {stats: {def: -1}}]) {
    // (A piece marked dragon or star500 is refused by those checks first.)
    const why = 'dragon' in bad || 'star500' in bad ? /item is invalid/ : /350-star set item is invalid/;
    assert.throws(() => validateBundle(bundle({...sample(), inv: [star350Piece(bad)]})), why, JSON.stringify(bad));
    assert.throws(() => validateBundle({...bundle(), storage: [star350Piece(bad)]}), 'dragon' in bad || 'star500' in bad ? /item in the shared storage is invalid/ : /350-star set item in the shared storage/, JSON.stringify(bad));
  }
});

test('the reward exchange record (rshop) is accepted and checked', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const rshop = {lc: 420, ep: 160, own: ['sakura', 'sparkle', 'rose'], cos: 'sakura', trail: 'sparkle', ncol: 'rose',
    week: 2968, buy: {purple5: 2, ruby2: 1}, paid: {'1794200000': 38, '1794221600': 20}, ev_day: 20770, ev_pts: 60, boss_day: 20770, bonus_week: 2967};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle({...sample(), rshop})}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), rshop: {}})));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), rshop: {lc: 0, ep: 0, own: [], cos: '', trail: '', ncol: '', buy: {}, paid: {}}})));
  for (const bad of [[], {junk: 1}, {lc: -2}, {lc: 1.5}, {lc: '5'}, {cos: 7}, {cos: 'x'.repeat(33)}, {own: 'sakura'}, {own: [1]},
    {own: Array(65).fill('a')}, {buy: []}, {buy: {purple5: 1001}}, {buy: {purple5: -1}}, {paid: {'1': 'x'}}, {ev_pts: null}]) {
    assert.throws(() => validateBundle(bundle({...sample(), rshop: bad})), /reward shop record/, JSON.stringify(bad));
  }
  // The game's RewardShop.INT_KEYS / TEXT_KEYS and the server's lists name the same keys.
  const game = readFileSync(new URL('../../../data/reward_shop.gd', import.meta.url), 'utf8');
  const ints = JSON.parse(game.match(/const INT_KEYS: Array\[String\] = (\[[^\]]*\])/)[1]);
  const texts = JSON.parse(game.match(/const TEXT_KEYS: Array\[String\] = (\[[^\]]*\])/)[1]);
  for (const key of ints) assert.doesNotThrow(() => validateBundle(bundle({...sample(), rshop: {[key]: 1}})), key);
  for (const key of texts) assert.doesNotThrow(() => validateBundle(bundle({...sample(), rshop: {[key]: 'sakura'}})), key);
  const server = readFileSync(new URL('../server/accounts.js', import.meta.url), 'utf8');
  const serverInts = server.match(/const RSHOP_INTS = new Set\(\[([^\]]*)\]\)/)[1].split(',').map(s => s.trim().replace(/'/g, '')).sort();
  const serverTexts = server.match(/const RSHOP_TEXTS = new Set\(\[([^\]]*)\]\)/)[1].split(',').map(s => s.trim().replace(/'/g, '')).sort();
  assert.deepEqual(serverInts, [...ints].sort());
  assert.deepEqual(serverTexts, [...texts].sort());
  // Stones from the shop are ordinary jewels in the bag.
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), inv: [{kind: 'jewel', id: 'purple', count: 5}]})));
});

// The game removed the gem system: a gem item, or gear with gems or sockets, is refused
// wherever items go (the bag, an old storage, worn, the stall and the shared storage).
test('gems and gem sockets are refused everywhere', () => {
  const sword = {kind: 'equip', uid: 'g1', slot: 'weapon', base: 'sword', class: 'warrior', level: 40, rarity: 2, stats: {atk: 120}, plus: 0};
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), inv: [sword], equip: {weapon: {...sword, uid: 'g2'}}})));
  for (const bad of [{kind: 'gem', id: 'ruby_2', count: 1}, {...sword, gems: []}, {...sword, gems: ['ruby_2']}, {...sword, sockets: 3}]) {
    const label = JSON.stringify(bad);
    assert.throws(() => validateBundle(bundle({...sample(), inv: [bad]})), /no longer part of the game/, label);
    assert.throws(() => validateBundle(bundle({...sample(), storage: [bad]})), /no longer part of the game/, label);
    if (bad.kind === 'equip') assert.throws(() => validateBundle(bundle({...sample(), equip: {weapon: bad}})), /no longer part of the game/, label);
    assert.throws(() => validateBundle(bundle({...sample(), stall: {lots: [{lot: 1, price: 9, item: bad}], log: []}})), /no longer part of the game/, label);
    assert.throws(() => validateBundle({...bundle(), storage: [bad]}), /no longer part of the game/, label);
  }
});

test('the weekly rare collection: its pieces (wk<theme>_<rank> jewel stacks) and its record (wcol) are accepted and checked', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const wcol = {week: 0, pts: 128, got: [40, 18, 6, 2, 1], ex: {set: 1, p0: 3}};
  const hero = {...sample(), wcol, flags: {wcol_sets: 1, wcol_themes: 1},
    inv: [{kind: 'jewel', id: 'wk0_0', count: 12}, {kind: 'jewel', id: 'wk0_4', count: 1}, {kind: 'jewel', id: 'wk7_3', count: 2}],
    stall: {lots: [{lot: 1, item: {kind: 'jewel', id: 'wk1_2', count: 3}, price: 69000}]}};
  const shared = {...bundle(hero), storage: [{kind: 'jewel', id: 'wk5_1', count: 4}]};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: shared}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), wcol: {}})));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), wcol: {week: -1, pts: 0, got: [0, 0, 0, 0, 0], ex: {}}})));
  for (const bad of [[], {junk: 1}, {week: -2}, {week: 1.5}, {pts: -1}, {pts: '5'}, {got: [1, 2, 3]}, {got: [0, 0, 0, 0, -1]},
    {ex: []}, {ex: {set: 1001}}, {ex: {['x'.repeat(17)]: 1}}, {ex: {set: 'x'}}]) {
    assert.throws(() => validateBundle(bundle({...sample(), wcol: bad})), /weekly collection record/, JSON.stringify(bad));
  }
  for (const bad of [{kind: 'jewel', id: 'wk8_0', count: 1}, {kind: 'jewel', id: 'wk0_5', count: 1}, {kind: 'jewel', id: 'wk0_0', count: 0},
    {kind: 'jewel', id: 'wk0_0', count: 1.5}, {kind: 'jewel', id: 'wk00_0', count: 1}, {kind: 'jewel', id: 'wk0_0', count: 1, stats: {atk: 9}}]) {
    assert.throws(() => validateBundle(bundle({...sample(), inv: [bad]})), /weekly collection piece/, JSON.stringify(bad));
    assert.throws(() => validateBundle({...bundle(), storage: [bad]}), /weekly collection piece/, JSON.stringify(bad));
    assert.throws(() => validateBundle(bundle({...sample(), stall: {lots: [{lot: 1, item: bad, price: 10}]}})), /weekly collection piece/, JSON.stringify(bad));
  }
  // The game's themes and pieces are the server's.
  const game = readFileSync(new URL('../../../data/weekly_collect.gd', import.meta.url), 'utf8');
  const server = readFileSync(new URL('../server/accounts.js', import.meta.url), 'utf8');
  assert.equal(Number(game.match(/const PIECES := (\d+)/)[1]), Number(server.match(/const WCOL_PIECES = (\d+)/)[1]));
  const themes = game.slice(game.indexOf('const THEMES')).split('\n]')[0].match(/\{"name": /g).length;
  assert.equal(themes, Number(server.match(/const WCOL_THEMES = (\d+)/)[1]));
});

test('the Loy Krathong festival: its stackables (lk_* jewel stacks), its costume and its record (loyk) are accepted and checked', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const loyk = {day: 20416, n: 3, fl: 11, pts: 420, pg: 1234, pgd: 20416, pgg: 1, got: 3};
  const hero = {...sample(), loyk, flags: {lk_queen: 1, lk_naga: 81667},
    inv: [{kind: 'jewel', id: 'lk_leaf', count: 30}, {kind: 'jewel', id: 'lk_scale', count: 2}, {kind: 'jewel', id: 'lk_k3', count: 1},
      {kind: 'jewel', id: 'lk_piece', count: 12}, {kind: 'costume', id: 'loykrathong', rarity: 4}],
    stall: {lots: [{lot: 1, item: {kind: 'jewel', id: 'lk_lotus', count: 5}, price: 25000}]}};
  const shared = {...bundle(hero), storage: [{kind: 'jewel', id: 'lk_k0', count: 4}]};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: shared}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), loyk: {}})));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), loyk: {day: -1, n: 0, fl: 0, pts: 0, pg: 0, pgd: -1, pgg: 0, got: 0}})));
  for (const bad of [[], {junk: 1}, {day: -2}, {n: 101}, {n: 1.5}, {pts: -1}, {pts: '5'}, {pgg: 2}, {got: 4}, {pg: 1e9}]) {
    assert.throws(() => validateBundle(bundle({...sample(), loyk: bad})), /Loy Krathong record/, JSON.stringify(bad));
  }
  for (const bad of [{kind: 'jewel', id: 'lk_k4', count: 1}, {kind: 'jewel', id: 'lk_gold', count: 1}, {kind: 'jewel', id: 'lk_leaf', count: 0},
    {kind: 'jewel', id: 'lk_leaf', count: 1.5}, {kind: 'jewel', id: 'lk_leaf', count: 1, stats: {atk: 9}}]) {
    assert.throws(() => validateBundle(bundle({...sample(), inv: [bad]})), /Loy Krathong item/, JSON.stringify(bad));
    assert.throws(() => validateBundle({...bundle(), storage: [bad]}), /Loy Krathong item/, JSON.stringify(bad));
    assert.throws(() => validateBundle(bundle({...sample(), stall: {lots: [{lot: 1, item: bad, price: 10}]}})), /Loy Krathong item/, JSON.stringify(bad));
  }
  // The game's ids are the server's.
  const game = readFileSync(new URL('../../../data/loy_krathong.gd', import.meta.url), 'utf8');
  const server = readFileSync(new URL('../server/accounts.js', import.meta.url), 'utf8');
  const ids = [...game.match(/const MATS: Array\[String\] = \[([^\]]*)\]/)[1].matchAll(/"(lk_[a-z0-9]+)"/g)].map(m => m[1])
    .concat([...game.matchAll(/"id": "(lk_[a-z0-9]+)"/g)].map(m => m[1]), [game.match(/const PIECE := "(lk_[a-z0-9]+)"/)[1]]);
  const serverIds = server.match(/const LK_IDS = new Set\(\[([^\]]*)\]/)[1].match(/lk_[a-z0-9]+/g);
  assert.deepEqual([...new Set(ids)].sort(), [...new Set(serverIds)].sort());
  const keys = game.match(/const _KEYS := \[([^\]]*)\]/)[1].match(/"([a-z]+)"/g).map(k => k.slice(1, -1));
  const serverKeys = Object.keys(eval('(' + server.match(/const LK_RANGES = (\{[^\n]*\});/)[1].replace(/LK_MAX/g, '1') + ')'));
  assert.deepEqual([...keys].sort(), [...serverKeys].sort());
});

test('reward-shop costumes are items: in the bag, the shared storage and the costume slot (rshop.cos)', async t => {
  const {register, call} = harness(t);
  const account = await register();
  // Hero 1 wears the kitsune costume (its slot is rshop.cos) and has the royal one in the bag;
  // the sakura costume waits in the shared storage for another hero.
  const one = {...sample(), inv: [{kind: 'costume', id: 'royal', rarity: 4}, {kind: 'jewel', id: 'purple', count: 2}],
    rshop: {lc: 10, ep: 0, own: ['kitsune', 'royal', 'sakura'], cos: 'kitsune', trail: '', ncol: ''}, flags: {cos_item_kitsune: 1, cos_item_royal: 1, cos_item_sakura: 1}};
  const two = {...sample(20, 'น้องหมา'), rshop: {lc: 0, ep: 0, own: [], cos: 'celestial'}};
  const full = {slots: {'1': one, '2': two}, selectedSlot: 1, storageEpoch: WORLD_EPOCH, storage: [{kind: 'costume', id: 'sakura', rarity: 1}], storageMigrated: {}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: full}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  assert.doesNotThrow(() => validateBundle({...full, storage: [{kind: 'costume', id: 'sakura'}]}), 'a costume without its grade');
  for (const bad of [{kind: 'costume', id: 'royal', rarity: 4, count: 2}, {kind: 'costume', id: 'royal', rarity: 9}, {kind: 'costume', id: 7},
    {kind: 'costume', id: ''}, {kind: 'costume', id: 'x'.repeat(33)}, {kind: 'costume', id: 'royal', level: 1}]) {
    assert.throws(() => validateBundle(bundle({...sample(), inv: [bad]})), /costume item is invalid/, JSON.stringify(bad));
    assert.throws(() => validateBundle({...bundle(), storage: [bad]}), /costume item in the shared storage/, JSON.stringify(bad));
  }
  // Never worn as gear, never on a stall.
  assert.throws(() => validateBundle(bundle({...sample(), equip: {costume: {kind: 'costume', id: 'royal', rarity: 4}}})), /costume item is invalid/);
  assert.throws(() => validateBundle(bundle({...sample(), stall: {lots: [{lot: 1, price: 50, item: {kind: 'costume', id: 'royal', rarity: 4}}], log: []}})), /stall is invalid/);
});

test('หนึ่งในใต้หล้า: the timed crown costume (expires), the worn end (rshop.cx) and the crown record (mcrown) are accepted and checked', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const now = Math.floor(Date.now() / 1000);
  const ends = now + 5 * 86_400;
  const crown = {kind: 'costume', id: 'maze_sovereign', rarity: 4, expires: ends};
  const mcrown = {done: 3010, until: ends, wins: 2, last: 3010};
  // Hero 1 wears the crown; hero 2 has one in the bag (an old one, past its end: the game takes it on load).
  const one = {...sample(), mcrown, flags: {title: 39}, ach: {t_maze_crown: true}, rshop: {lc: 0, ep: 0, own: [], cos: 'maze_sovereign', cx: ends}};
  const two = {...sample(20, 'น้องหมา'), inv: [{...crown, expires: now - 86_400}], mcrown: {done: -1, until: 0, wins: 0, last: -1}};
  const full = {slots: {'1': one, '2': two}, selectedSlot: 1, storageEpoch: WORLD_EPOCH, storage: [crown], storageMigrated: {}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: full}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), mcrown: {}})));
  // Absurd ends, a crown without its end, an end on another costume.
  for (const bad of [{...crown, expires: now + 400 * 86_400}, {...crown, expires: 12}, {...crown, expires: ends + 0.5}, {...crown, expires: String(ends)},
    {kind: 'costume', id: 'maze_sovereign', rarity: 4}, {kind: 'costume', id: 'royal', rarity: 4, expires: ends}, {...crown, expires: 9e15}]) {
    assert.throws(() => validateBundle(bundle({...sample(), inv: [bad]})), /costume item is invalid/, JSON.stringify(bad));
    assert.throws(() => validateBundle({...bundle(), storage: [bad]}), /costume item in the shared storage/, JSON.stringify(bad));
  }
  // The crown never goes on a stall.
  assert.throws(() => validateBundle(bundle({...sample(), stall: {lots: [{lot: 1, price: 50, item: crown}], log: []}})), /stall is invalid/);
  // Worn: its end in cx, in range.
  for (const cx of [undefined, 0, now + 60 * 86_400, -1, 1.5]) {
    const rshop = {lc: 0, ep: 0, own: [], cos: 'maze_sovereign'};
    if (cx !== undefined) rshop.cx = cx;
    assert.throws(() => validateBundle(bundle({...sample(), rshop})), /reward shop record/, JSON.stringify(rshop));
  }
  for (const bad of [{done: -2}, {done: 1.5}, {wins: -1}, {until: 5}, {until: now + 90 * 86_400}, {last: 'x'}, {extra: 1}, [], {done: 1, until: 0, wins: 0, last: 1, more: 2}]) {
    assert.throws(() => validateBundle(bundle({...sample(), mcrown: bad})), /maze crown record/, JSON.stringify(bad));
  }
  // The game's limits are the server's.
  const game = readFileSync(new URL('../../../data/maze_crown.gd', import.meta.url), 'utf8');
  const server = readFileSync(new URL('../server/accounts.js', import.meta.url), 'utf8');
  assert.equal(game.match(/const COSTUME_ID := "([a-z_]+)"/)[1], server.match(/const MAZE_COSTUME = '([a-z_]+)'/)[1]);
  assert.equal(Number(game.match(/const EXPIRES_MIN := (\d+)/)[1]), Number(server.match(/const MAZE_EXPIRES_MIN = ([\d_]+)/)[1].replace(/_/g, '')));
  assert.equal(Number(game.match(/const EXPIRES_MAX := (\d+)/)[1]), Number(server.match(/const MAZE_EXPIRES_MAX = ([\d_]+)/)[1].replace(/_/g, '')));
  assert.equal(Number(game.match(/const MAX_LIFE := (\d+) \* 86400/)[1]), Number(server.match(/const MAZE_MAX_LIFE = (\d+) \* 86_400/)[1]));
});

test('stars go to 500 and the God promotion (adv 5) needs Lv.100 and 300 stars', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const god = {...sample(), class: 'darklord', level: 100, adv: 5, paragon: {level: 300, exp: 0, points: 300, spent: 0, alloc: {}}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle(god)}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  const legend = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: bundle({...god, adv: 4, paragon: {level: 250}})}});
  assert.equal(legend.status, 200, JSON.stringify(legend.body));
  for (const bad of [{...god, paragon: {level: 299}}, {...god, level: 99}, {...god, adv: 6}, {...god, adv: 4, paragon: {level: 501}}, {...god, paragon: {level: 300.5}}]) {
    const result = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 2, bundle: bundle(bad)}});
    assert.equal(result.status, 400, JSON.stringify(bad));
  }
  // ★301-★500: the special pool (Game.SPECIAL_STATS), 0-40 a stat, no more than stars past 300.
  const special = {cdmg: 40, pierce: 40, guard: 40, leech: 40, cdr: 40};
  const top = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 2, bundle: bundle({...god, paragon: {level: 500, exp: 0, points: 0, spent: 300, alloc: {}, special}})}});
  assert.equal(top.status, 200, JSON.stringify(top.body));
  for (const bad of [{level: 499, special}, {level: 310, special: {cdmg: 11}}, {level: 500, special: {cdmg: 41}}, {level: 500, special: {crit: 1}},
    {level: 500, special: {cdmg: 1.5}}, {level: 500, special: [1]}, {level: 300, special: {guard: 1}}]) {
    const result = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 3, bundle: bundle({...god, paragon: bad})}});
    assert.equal(result.status, 400, JSON.stringify(bad));
  }
  const some = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 3, bundle: bundle({...god, paragon: {level: 310, special: {cdmg: 6, pierce: 4}}})}});
  assert.equal(some.status, 200, JSON.stringify(some.body));
});

test('malformed, oversized and dangerous save structures are rejected without changing previous save', async t => {
  const {register, call} = harness(t);
  const account = await register();
  await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle()}});
  const invalid = [
    {slots: [], selectedSlot: 1}, {slots: {'11': sample()}, selectedSlot: 1}, {slots: {'0': sample()}, selectedSlot: 1}, {slots: {}, selectedSlot: 11},
    bundle({...sample(), class: 'unknown'}), bundle({...sample(), level: 101}), bundle({...sample(), level: '12'}),
    bundle({...sample(), version: 2}), bundle({...sample(), gold: -5}), bundle({...sample(), hp: []}),
    bundle({...sample(), attrs: {int: []}}), bundle({...sample(), inv: ['item']}), bundle({...sample(), equip: {weapon: null}}),
    bundle({...sample(), quests: []}), bundle({...sample(), loadout: [{}]}), bundle({...sample(), play_time: -1}),
    bundle({...sample(), bag_slots: 101}), bundle({...sample(), party: 'wrong'}),
    bundle({...sample(), mounts: 'thunder_wolf'}), bundle({...sample(), mounts: {thunder_wolf: 6}}), bundle({...sample(), mounts: {thunder_wolf: 1.5}}),
    bundle({...sample(), mounts: [3]}), bundle({...sample(), mount: 5}),
    bundle({...sample(), pet: 3}), bundle({...sample(), pet: 'x'.repeat(17)}),
    bundle({...sample(), guild_leaders: ['x']}), bundle({...sample(), guild_leaders: {'1': 5}}), bundle({...sample(), guild_leaders: {'1': 'x'.repeat(65)}}),
    bundle({...sample(), league: []}), bundle({...sample(), league: {week: 1.5}}), bundle({...sample(), league: {junk: 1}}),
    bundle({...sample(), league: {wars: [{at: 'x'}]}}), bundle({...sample(), league: {wars: Array(65).fill(LEAGUE_WAR)}}),
    bundle({...sample(), league: {shop: {set_core: 1001}}}),
    bundle({...sample(), flags: {guild: 5}}), bundle({...sample(), flags: {guild: -1}}), bundle({...sample(), guild_leaders: {'5': ''}}),
    bundle({...sample(), league: {wars: [{...LEAGUE_WAR, a: 11}]}}), bundle({...sample(), league: {reg: 'x'}}),
    bundle({...sample(), dpass: []}), bundle({...sample(), dpass: {dq: {}}}), bundle({...sample(), dpass: {dq: [{id: 5}]}}),
    bundle({...sample(), dpass: {wq: [{id: 'w_boss', c: 'yes'}]}}), bundle({...sample(), dpass: {got: 2 ** 31}}), bundle({...sample(), dpass: {pts: 'x'}}),
  ];
  for (const bad of invalid) {
    const result = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: bad}});
    assert.equal(result.status, 400, JSON.stringify(result.body));
  }
  const giant = bundle({...sample(), extra: 'x'.repeat(1_048_576)});
  assert.equal((await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: giant}})).status, 413);
  const d1Overflow = {slots: {'1': {...sample(), extra: 'x'.repeat(900_000)}, '2': {...sample(), extra: 'x'.repeat(900_000)}}, selectedSlot: 1};
  const oversizedBundle = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: d1Overflow}});
  assert.equal(oversizedBundle.status, 413);
  assert.equal(oversizedBundle.body.error.code, 'save_too_large');
  const deep = {}; let tip = deep; for (let i = 0; i < 45; i++) {tip.inner = {}; tip = tip.inner;}
  assert.equal((await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: bundle({...sample(), extra: deep})}})).status, 400);
  const dangerous = JSON.parse('{"slots":{"1":{"class":"mage","level":1,"__proto__":{"bad":true}}},"selectedSlot":1}');
  assert.equal((await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: dangerous}})).status, 400);
  const infinity = '{"expectedRevision":1,"bundle":{"slots":{"1":{"class":"mage","level":1,"gold":1e999}},"selectedSlot":1}}';
  assert.equal((await call('save', {method: 'POST', cookie: account.cookie, raw: infinity})).status, 400);
  const current = await call('save', {cookie: account.cookie});
  assert.equal(current.body.revision, 1);
  assert.deepEqual(current.body.bundle, bundle());
});

test('database failures return safe service unavailable JSON without leaking database or credentials', async () => {
  const request = new Request(`${ORIGIN}/api/account/login`, {method: 'POST', headers: {'content-type': 'application/json', origin: ORIGIN}, body: JSON.stringify({username: 'toonhero', password: PASSWORD})});
  const result = await handleAccountRequest(request, {DB: {prepare() {throw new Error(`SELECT password_hash ${PASSWORD}`);}}});
  assert.equal(result.status, 503);
  const body = JSON.stringify(await result.json());
  assert.ok(!body.includes(PASSWORD));
  assert.ok(!body.includes('SELECT'));
  assert.equal((await handleAccountRequest(new Request(`${ORIGIN}/api/account/session`), {})).status, 503);
});

async function shippedClasses() {
  const {readFile} = await import('node:fs/promises');
  const source = await readFile(new URL('../../../data/class_data.gd', import.meta.url), 'utf8');
  const ids = [...source.match(/^const IDS: Array\[StringName\] = \[(.*)\]$/m)[1].matchAll(/&"([a-z_]+)"/g)].map(m => m[1]);
  // The old starter class (ClassData.LEGACY): no new hero is one, but old saves still are
  // and must keep saving online.
  const start = source.match(/^const LEGACY(?:: StringName)? :?= &"([a-z_]+)"$/m)[1];
  assert.ok(ids.includes('defender') && ids.includes('assassin') && ids.length >= 8, ids.join(','));
  return [start, ...ids];
}

test('every class the game ships (data/class_data.gd) can be saved online', async t => {
  const {register, call} = harness(t);
  const account = await register();
  let revision = 0;
  for (const cls of await shippedClasses()) {
    const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, bundle: bundle({...sample(), class: cls})}});
    assert.equal(saved.status, 200, `${cls}: ${JSON.stringify(saved.body)}`);
    revision = saved.body.revision;
  }
});

// Saves written by the game itself (Game.save) for every class at Lv.1, Lv.23
// after the class change and Lv.100 with stars, companion, gear, wings,
// dailies, duels, tower, guild war progress and things sold. Regenerate after a save format
// change with: XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tests/tools/save_fixtures.tscn
// (TOON_SAVE_FIXTURES points the test at a freshly generated file instead.)
test('real game-generated saves of every class pass validation and round-trip unchanged', async t => {
  const {readFile} = await import('node:fs/promises');
  const path = process.env.TOON_SAVE_FIXTURES ?? new URL('./fixtures/game_profiles.json', import.meta.url);
  const fixtures = JSON.parse(await readFile(path, 'utf8'));
  const classes = await shippedClasses();
  assert.deepEqual(fixtures.classes, classes, 'the fixture file covers other classes than data/class_data.gd: regenerate it');
  const profiles = Object.entries(fixtures.profiles);
  assert.ok(Array.isArray(fixtures.storage) && fixtures.storage.length >= 3, 'the fixture carries the shared storage the game sends: regenerate it');
  assert.ok(profiles.length >= classes.length * 2, `only ${profiles.length} fixture profiles`);
  for (const cls of classes) {
    for (const stage of cls === classes[0] ? ['vagabond_lv5'] : [`${cls}_new`, `${cls}_lv23`, `${cls}_lv100_star`, `${cls}_god300`]) {
      assert.ok(fixtures.profiles[stage]?.class === cls, `fixture ${stage} is missing or not a ${cls}`);
    }
  }
  // Every Lv.100 save carries a forged 250★ set piece of its class and a spare set core.
  for (const cls of classes.slice(1)) {
    const profile = fixtures.profiles[`${cls}_lv100_star`];
    const items = [...(profile.inv ?? []), ...(profile.storage ?? []), ...Object.values(profile.equip ?? {})];
    assert.ok(items.some(item => item.set_gear === cls && item.class === cls && item.level === 350), `${cls}: no 250★ set piece in the fixture`);
    assert.ok(items.some(item => item.kind === 'jewel' && item.id === 'set_core'), `${cls}: no set core in the fixture`);
    // And what it sold to the shop, one of every kind (Buyback).
    assert.ok(profile.buyback?.length >= 9, `${cls}: nothing to buy back in the fixture`);
  }
  const {register, call} = harness(t);
  const account = await register();
  let revision = 0;
  for (const [key, profile] of profiles) {
    assert.doesNotThrow(() => validateBundle({slots: {'1': profile}, selectedSlot: 1}), `${key} (${profile.class} Lv.${profile.level})`);
  }
  // Ten at a time, as a full account of ten characters would be saved.
  for (let i = 0; i < profiles.length; i += 10) {
    const group = profiles.slice(i, i + 10);
    const full = {slots: Object.fromEntries(group.map(([, profile], n) => [String(n + 1), profile])), selectedSlot: group.length};
    // The shared storage the game wrote beside them (SharedStorage), when the fixture has it.
    if (Array.isArray(fixtures.storage)) Object.assign(full, {storage: fixtures.storage, storageMigrated: fixtures.storageMigrated ?? {}, storageEpoch: fixtures.storageEpoch});
    const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, bundle: full}});
    assert.equal(saved.status, 200, `${group.map(([key]) => key).join(', ')}: ${JSON.stringify(saved.body)}`);
    revision = saved.body.revision;
    const stored = await call('save', {cookie: account.cookie});
    assert.deepEqual(stored.body.bundle, full, `${group.map(([key]) => key).join(', ')} changed on the way through the server`);
  }
});

test('the maze war record (mazew, MazeWar in the game) is accepted and checked', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const mazew = {weeks: {'2967': {k: 12, at: 1795100000, d: 3, live: {Tor_Warrior: [2, 1795100100], 'แม่พระน้อย': [1, 1795100200]}, held: {Tor_Warrior: [40, 41, 42]}}},
    champs: {'2966': {name: 'Tor_Warrior', kills: 140, hero: false, index: 0}, '2965': {name: 'ลูน่า', kills: 90, hero: true, index: -1}, '2964': {name: 'ราชาวานร', kills: 75, hero: true, index: -1, slot: 3}}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle({...sample(), mazew})}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  const read = await call('save', {cookie: account.cookie});
  assert.deepEqual(read.body.bundle.slots['1'].mazew, mazew);
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), mazew: {}})));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), mazew: {weeks: {}, champs: {}}})));
  for (const bad of [[], 5, {other: {}}, {weeks: []}, {weeks: {x: {}}}, {weeks: {'1': {k: -1}}}, {weeks: {'1': {k: 1.5}}}, {weeks: {'1': {zap: 1}}},
    {weeks: {'1': {live: {Tor_Warrior: [1]}}}}, {weeks: {'1': {held: {Tor_Warrior: ['a']}}}}, {weeks: {'1': {live: {['N'.repeat(30)]: [1, 1]}}}},
    {weeks: {'1': {}, '2': {}, '3': {}, '4': {}, '5': {}}}, {champs: {'1': {name: 5}}}, {champs: {'1': {hero: 'yes'}}}, {champs: {'1': {index: -2}}}, {champs: {'1': {slot: -1}}}, {champs: {'1': {slot: 'x'}}}, {champs: {'1': {slot: 1.5}}}]) {
    assert.throws(() => validateBundle(bundle({...sample(), mazew: bad})), /maze war record/, JSON.stringify(bad));
  }
});

test('the field boss record (bossw, BossWorld in the game) is accepted and checked', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const bossw = {meadow: {at: 1795000000, by: 'ลูน่า'}, sky_dragon_isle: {at: 1795000100, by: 'ปาร์ตี้ของ HawkeyeTH'}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle({...sample(), bossw})}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  const read = await call('save', {cookie: account.cookie});
  assert.deepEqual(read.body.bundle.slots['1'].bossw, bossw);
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), bossw: {}})));
  for (const bad of [[], 5, {meadow: 5}, {meadow: {at: 'x'}}, {meadow: {at: -1}}, {meadow: {at: 1, by: 7}}, {meadow: {by: 'x'}},
    {['m'.repeat(60)]: {at: 1}}, {meadow: {at: 1, by: 'x'.repeat(65)}}]) {
    assert.throws(() => validateBundle(bundle({...sample(), bossw: bad})), /field boss record/, JSON.stringify(bad));
  }
});

test('what was sold and can be bought back (buyback, Buyback in the game) is accepted and checked', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const sword = {kind: 'equip', uid: 'bb1', slot: 'weapon', base: 'sword', level: 40, rarity: 3, plus: 7, set: '', name: 'ดาบ', class: 'warrior', stats: {atk: 120}, price: 5000};
  const sale = (item, gold = 100, at = 1798500000) => ({item, gold, at});
  const buyback = [sale(sword, 7000), sale({kind: 'jewel', id: 'purple', count: 12}, 1920), sale({kind: 'potion', id: 'hp_s', count: 1}, 10),
    sale({kind: 'book', id: 'fireball', class: 'mage', count: 2}, 400), sale(dragonWeapon({uid: 'bb2'}), 900000), sale(star350Piece({uid: 'bb3'}), 0),
    sale({kind: 'jewel', id: 'wk1_2', count: 3}, 69000)];
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle({...sample(), buyback})}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  const read = await call('save', {cookie: account.cookie});
  assert.deepEqual(read.body.bundle.slots['1'].buyback, buyback);
  // A page from before it (no list at all) and an empty list are both fine.
  assert.doesNotThrow(() => validateBundle(bundle()));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), buyback: []})));
  assert.doesNotThrow(() => validateBundle(bundle({...sample(), buyback: Array.from({length: 30}, () => sale(sword))})));
  assert.throws(() => validateBundle(bundle({...sample(), buyback: Array.from({length: 31}, () => sale(sword))})), /sold items/, 'too many');
  for (const bad of [5, 'x', {}, null, [5], [null], [{}], [sword], [{item: sword, gold: 5}], [{...sale(sword), x: 1}], [sale(sword, -1)], [sale(sword, 1.5)], [sale(sword, '5')],
    [sale(sword, 5, -1)], [sale(sword, 5, 'now')], [sale(null)], [sale({kind: 'costume', id: 'sakura', rarity: 1})], [sale({...sword, lock: true})], [sale({...sword, gems: []})],
    [sale({kind: 'gem', id: 'ruby'})], [sale(legendPair())], [sale(dragonWeapon({level: 5}))], [sale(star350Piece({rarity: 1}))], [sale({kind: 'jewel', id: 'wk9_9', count: 1})],
    [sale({kind: 'jewel', id: 'lk_x', count: 1})], [sale({kind: 'jewel', id: 'purple', count: 0})]]) {
    assert.throws(() => validateBundle(bundle({...sample(), buyback: bad})), /sold items/, JSON.stringify(bad));
  }
  // Refused whole, like every malformed field: the save before it stays.
  const refused = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: bundle({...sample(), buyback: [sale(sword, -1)]})}});
  assert.equal(refused.status, 400);
  assert.equal(refused.body.error.code, 'invalid_save');
  assert.deepEqual((await call('save', {cookie: account.cookie})).body.bundle.slots['1'].buyback, buyback);
  // The two size limits are one.
  const game = readFileSync(new URL('../../../data/buyback.gd', import.meta.url), 'utf8');
  const server = readFileSync(new URL('../server/accounts.js', import.meta.url), 'utf8');
  assert.equal(game.match(/const MAX := (\d+)/)[1], server.match(/const BUYBACK_MAX = (\d+);/)[1], 'the game and the server disagree on the size of the list');
  // Ten heroes with a full list are far from the limits of a save.
  const full = Array.from({length: 30}, (_, n) => sale(star350Piece({uid: `bb-full-${n}`}), 900000));
  assert.ok(JSON.stringify(full).length * 10 < 250_000);
});

test('the world reopening: characters and storage from before WORLD_EPOCH are refused, and never handed out', async t => {
  const game = readFileSync(new URL('../../../systems/core/game.gd', import.meta.url), 'utf8');
  assert.equal(Number(game.match(/const WORLD_EPOCH := (\d+)/)[1]), WORLD_EPOCH, 'WORLD_EPOCH is the game\'s Game.WORLD_EPOCH');
  const old = {...sample()};
  delete old.world_epoch;
  assert.throws(() => validateBundle(bundle(old)), /before the world reopened/);
  assert.throws(() => validateBundle(bundle({...sample(), world_epoch: WORLD_EPOCH - 1})), /before the world reopened/);
  assert.throws(() => validateBundle({slots: {}, selectedSlot: 1, storage: [{kind: 'jewel', id: 'chaos', count: 2}], storageMigrated: {}}), /shared storage is from before/);
  assert.throws(() => validateBundle({slots: {}, selectedSlot: 1, storage: [], storageGold: 5, storageMigrated: {}}), /shared storage is from before/);
  assert.doesNotThrow(() => validateBundle({slots: {}, selectedSlot: 1, storage: [], storageMigrated: {}}), 'an empty storage needs no epoch');
  assert.doesNotThrow(() => validateBundle({slots: {}, selectedSlot: 1, storage: [], storageGold: 0, storageMigrated: {}}), 'nor one without gold');
  assert.doesNotThrow(() => validateBundle(bundle()));
  // A save stored before the reopening is handed out without its old characters and storage.
  const stored = {slots: {'1': old, '2': sample(30, 'ใหม่')}, selectedSlot: 1, storage: [{kind: 'jewel', id: 'chaos', count: 2}], storageGold: 700, storageMigrated: {k: 1}};
  const cleaned = currentWorld(stored);
  assert.ok(cleaned.changed);
  assert.deepEqual(Object.keys(cleaned.bundle.slots), ['2']);
  assert.equal(cleaned.bundle.selectedSlot, 2);
  assert.deepEqual(cleaned.bundle.storage, []);
  assert.deepEqual(cleaned.bundle.storageMigrated, {});
  assert.equal(cleaned.bundle.storageGold, 0);
  assert.equal(currentWorld(cleaned.bundle).changed, false, 'the cleaned save is current');
  const {register, call, DB} = harness(t);
  const account = await register();
  // An upload from an old game (no world_epoch) is refused; the account itself stays.
  const refused = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle(old)}});
  assert.equal(refused.status, 400);
  assert.equal(refused.body.error.code, 'old_world');
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle()}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  // A backup kept of the old world is not taken back: it would only empty the save.
  DB.sqlite.prepare('INSERT INTO toon_save_snapshots (user_id, revision, bundle, updated_at) VALUES (?, 9, ?, 1)').run(account.body.user.id, JSON.stringify(bundle(old)));
  const kept = await call('save/restore', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, revision: 9}});
  assert.deepEqual([kept.status, kept.body.error.code], [404, 'snapshot_not_found']);
  const after = await call('save', {method: 'GET', cookie: account.cookie});
  assert.deepEqual([after.body.revision, Object.keys(after.body.bundle.slots).length], [1, 1], 'the save stays');
});

test('the Ascension (adv 6, the ★500 trial) needs 500 stars; adv 7 does not exist', async t => {
  const {register, call} = harness(t);
  const account = await register();
  const ascended = {...sample(), class: 'lancer', level: 100, adv: 6, paragon: {level: 500, exp: 0, points: 0, spent: 300, alloc: {}}};
  const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 0, bundle: bundle(ascended)}});
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  for (const bad of [{...ascended, paragon: {level: 499}}, {...ascended, adv: 7}, {...ascended, level: 99}]) {
    const result = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: 1, bundle: bundle(bad)}});
    assert.equal(result.status, 400, JSON.stringify(bad));
  }
});

// A device without its own note of the reopening emptied the new world's storage and sent the
// empty one up (Game.reopen_world, fixed 26 Dec 2026). What it held comes back, once.
test('a storage wiped by the reopening bug comes back once, without doubles', async t => {
  const {register, call, DB} = harness(t);
  let clock = (WORLD_EPOCH + 8 * 3600) * 1000;
  t.mock.method(Date, 'now', () => clock);
  const account = await register();
  let revision = 0;
  const save = async value => {
    const saved = await call('save', {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, bundle: value}});
    assert.equal(saved.status, 200, JSON.stringify(saved.body));
    revision = saved.body.revision;
    clock += 10_000;
  };
  const recover = (expectedRevision = revision, cookie = account.cookie) => call('save/recover-storage', {method: 'POST', cookie, body: {expectedRevision}});
  const potion = count => ({kind: 'potion', id: 'hp_l', count});
  const gear = uid => star350Piece({class: 'warrior', uid});
  const world = (storage, inv = [], more = {}) => ({slots: {'1': {...sample(), inv, ...more}}, selectedSlot: 1, storageEpoch: WORLD_EPOCH, storage, storageMigrated: {}});
  const full = [gear('a1'), gear('a2'), {...gear('a3'), locked: true}, potion(40), {kind: 'costume', id: 'sakura', rarity: 1}, gear('a4')];
  // Day one: the full storage, 5 potions in the bag. Nothing is lost: nothing comes back.
  await save(world(full, [potion(5)]));
  assert.deepEqual([(await recover()).body.recovered, (await recover()).body.revision], [0, revision]);
  // Next Thai morning the bug strikes; the player plays on for many autosaves, has a4 worn
  // (taken out before the wipe), wears a new sakura and stored one new thing.
  clock = (WORLD_EPOCH + 24 * 3600) * 1000;
  for (let i = 0; i < 12; i++) await save(world([], [potion(5)], {gold: 2000 + i, inv: [potion(5), gear('a4')]}));
  await save(world([gear('n1'), potion(2)], [potion(3), gear('a4')]));
  assert.equal((await recover(revision - 1)).status, 409, 'a stale page takes nothing');
  // The account's own list of kept saves says what the storage held in each.
  const history = await call('save/history', {cookie: account.cookie});
  assert.deepEqual(history.body.snapshots.map(row => row.storage), [2, 0, 0, 0, 0, 6]);
  assert.equal((await call('save/recover-storage', {method: 'POST', body: {expectedRevision: revision}})).status, 401);
  // The page asks long after the loss: only the snapshots from before the fix count.
  clock = (STORAGE_LOSS_UNTIL + 2 * 86400) * 1000;
  await save(world([gear('n1'), potion(2)], [potion(3), gear('a4')]));
  const back = await recover();
  assert.equal(back.status, 200, JSON.stringify(back.body));
  assert.deepEqual([back.body.recovered, back.body.revision, back.body.userId], [5, revision + 1, account.body.user.id]);
  const storage = back.body.bundle.storage;
  assert.deepEqual(storage.map(item => item.uid ?? `${item.id}x${item.count ?? 1}`), ['n1', 'hp_lx42', 'a1', 'a2', 'a3', 'sakurax1']);
  assert.deepEqual(back.body.bundle.slots['1'].inv.map(item => item.uid ?? item.count), [3, 'a4'], 'the bags stay as they are');
  assert.equal(storage.find(item => item.uid === 'a3').locked, true);
  const now = await call('save', {cookie: account.cookie});
  assert.deepEqual([now.body.revision, now.body.bundle.storage.length], [revision + 1, 6]);
  assert.equal(DB.sqlite.prepare('SELECT count(*) AS n FROM toon_save_snapshots WHERE revision = ?').get(revision + 1).n, 1);
  assert.equal((await recover()).status, 409, 'the same request again: read the save');
  // Once per account: the same loss again (or the items sold since) gives nothing more.
  revision++;
  await save(world([]));
  const again = await recover();
  assert.deepEqual([again.body.recovered, again.body.revision], [0, revision]);
  // Somebody else's account never sees any of it.
  const other = await register('otherhero');
  assert.deepEqual((await call('save/recover-storage', {method: 'POST', cookie: other.cookie, body: {expectedRevision: 0}})).body.recovered, 0);
});

test('the wiped storage of a player who hunted on comes back over the API, with its gear and stacks', async t => {
  const {register, call} = harness(t);
  let clock = (WORLD_EPOCH + 10 * 3600) * 1000;
  t.mock.method(Date, 'now', () => clock);
  const account = await register();
  let revision = 0;
  const post = (path, more) => call(path, {method: 'POST', cookie: account.cookie, body: {expectedRevision: revision, ...more}});
  const save = async (storage, inv) => {
    const saved = await post('save', {bundle: {slots: {'1': {...sample(), inv}}, selectedSlot: 1, storageEpoch: WORLD_EPOCH, storage, storageMigrated: {}}});
    assert.equal(saved.status, 200, JSON.stringify(saved.body));
    revision = saved.body.revision;
    clock += 10_000;
  };
  const potions = count => ['hp_s', 'hp_m', 'hp_l', 'mp_s', 'mp_m'].map(id => ({kind: 'potion', id, count}));
  await save([star350Piece({class: 'warrior', uid: 'w1'}), star350Piece({class: 'warrior', uid: 'w2'}), ...potions(20)], potions(30));
  clock = (WORLD_EPOCH + 23 * 3600) * 1000;
  for (let i = 0; i < 9; i++) await save([], potions(100 + i));
  clock = (STORAGE_LOSS_UNTIL + 6 * 3600) * 1000;
  for (let i = 0; i < 9; i++) await save([], potions(300 + i));
  const back = await post('save/recover-storage');
  assert.equal(back.status, 200, JSON.stringify(back.body));
  assert.deepEqual(back.body.bundle.storage.map(item => item.uid ?? item.count), ['w1', 'w2', 20, 20, 20, 20, 20]);
  assert.deepEqual(back.body.bundle.slots['1'].inv.map(item => item.count), [308, 308, 308, 308, 308]);
  revision = back.body.revision;
  assert.equal((await post('save/recover-storage')).body.recovered, 0, 'once');
});

test('a wiped storage comes back to a player who hunted on after the loss', () => {
  const mats = ['griffin', 'wolf', 'slime', 'bat', 'fox', 'boar'];
  const mat = (id, count) => ({kind: 'material', id, count});
  const gear = uid => ({kind: 'equip', uid, slot: 'ring'});
  const world = (storage, inv = []) => ({slots: {'1': {inv}}, storage});
  const names = list => list.map(item => item.uid ?? `${item.id}x${item.count}`);
  const before = world([gear('a'), gear('b'), ...mats.map(id => mat(id, 50))], mats.map(id => mat(id, 100)));
  // More of every material in the bag than the bag and the storage held together.
  const hunted = mats.map(id => mat(id, 400));
  assert.deepEqual(names(lostStorage(world([], hunted), before)), ['a', 'b', ...mats.map(id => `${id}x50`)]);
  assert.deepEqual(names(lostStorage(world([gear('new'), mat('wolf', 3)], hunted), before)), ['a', 'b', ...mats.map(id => `${id}x50`)]);
  // One of the two was taken out before the wipe: it stays where it is, and so do the stacks
  // that may have been taken out with it.
  assert.deepEqual(names(lostStorage(world([], [gear('a'), ...hunted]), before)), ['b']);
  // Both taken out: a storage emptied by hand.
  assert.deepEqual(lostStorage(world([], [gear('a'), gear('b'), ...hunted]), before), []);
});

test('a storage that was used, not wiped, gives nothing back', () => {
  const potion = count => ({kind: 'potion', id: 'hp_l', count});
  const gear = uid => ({kind: 'equip', uid, slot: 'ring'});
  const world = (storage, inv = [], more = {}) => ({slots: {'1': {inv, ...more}}, storage});
  const before = world([gear('a'), gear('b'), gear('c'), potion(10)], [potion(5)]);
  assert.deepEqual(lostStorage(world([gear('a')]), before), [], 'one of its pieces is still stored');
  assert.deepEqual(lostStorage(world([], [gear('a'), gear('b'), gear('c')]), before), [], 'moved to the bags');
  assert.deepEqual(lostStorage(world([], [gear('a')], {equip: {ring: gear('b')}, stall: {lots: [{item: gear('c')}]}}), before), [], 'worn and on the stall');
  assert.deepEqual(lostStorage(world([], [], {buyback: ['a', 'b', 'c'].map(uid => ({item: gear(uid), gold: 5, at: 1}))}), before), [], 'sold, and still there to buy back');
  assert.deepEqual(lostStorage(world([], [potion(5)]), before).map(item => item.uid ?? item.count), ['a', 'b', 'c', 10], 'wiped');
  assert.deepEqual(lostStorage(world([], [potion(8)]), before).map(item => item.uid ?? item.count), ['a', 'b', 'c', 10], 'wiped, and more potions found since');
  assert.deepEqual(lostStorage(world([]), world([])), []);
  assert.deepEqual(lostStorage(world([], [], {rshop: {cos: 'sakura'}}), world([{kind: 'costume', id: 'sakura', rarity: 1}])), [], 'worn');
});

test('the maps\' hunt points pass the live server as they are (an unknown record is kept)', () => {
  // HuntPoints in the game: profile.hunt {map id: points}. The game cleans them itself
  // (HuntPoints.repair), so the server needs no rule of its own: nothing to deploy first.
  const hunt = {meadow: 12, underworld: 9999999};
  assert.deepEqual(JSON.parse(validateBundle(bundle({...sample(), hunt}))).slots['1'].hunt, hunt);
});
