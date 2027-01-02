/** The pack that arrives in stages (tools/web/pack_store.js with the `later`, `chips` and
 * `old` of tools/web_pack.py), on a small made-up pack in Chromium:
 *  - the game starts with the first pieces and its own kind of textures; the rest follows
 *    one piece at a time, the files a map asks for first;
 *  - a lost network is told and healed, pieces of a build that is no longer served are told
 *    apart, and a second visit goes on where the first one stopped;
 *  - a read of a piece that is not here is answered all the same; with no network the page is
 *    told once, and then takes the whole pack before it starts;
 *  - where nothing can be stored, later pieces come only when a map asks;
 *  - a device with the pieces of the old pack downloads only what has changed, works without
 *    a network, and does without them when they are lost or the store gives out.
 * CHROMIUM_PATH picks the browser (default: Playwright's Chromium). */
import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import fs from 'node:fs';
import http from 'node:http';
import {createRequire} from 'node:module';
const require = createRequire(import.meta.url);
let chromium;
try { ({chromium} = require('playwright')); }
catch { ({chromium} = require('/opt/codex/runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright')); }
const source = fs.readFileSync(new URL('./web/pack_store.js', import.meta.url), 'utf8');
let checks = 0;
function ok(value, message) { assert.ok(value, message); checks++; console.log('  ok', checks, message); }
const sha = bytes => crypto.createHash('sha256').update(bytes).digest('hex');

// ----- two packs of the same files -----------------------------------------------
const filled = (name, size) => { const out = Buffer.alloc(size); for (let i = 0, h = Buffer.alloc(0); i < size; i += 32) { h = crypto.createHash('sha256').update(h).update(name).digest(); h.copy(out, i); } return out; };
const served = new Map();
function makePack(groups) { // [[[name, bytes], ...], ...]: every group is a piece
  const files = groups.flat(), names = files.map(([name]) => Buffer.from(name + '\0'.repeat(-name.length & 3)));
  let base = 100 + names.reduce((sum, name) => sum + 4 + name.length + 36, 0);
  base += -base & 15;
  const head = Buffer.alloc(base);
  head.write('GDPC'); head.writeUInt32LE(2, 4); head.writeBigUInt64LE(BigInt(base), 24); head.writeUInt32LE(files.length, 96);
  let at = 100, offset = 0;
  files.forEach(([, bytes], i) => {
    head.writeUInt32LE(names[i].length, at); names[i].copy(head, at + 4); at += 4 + names[i].length;
    head.writeBigUInt64LE(BigInt(offset), at); head.writeBigUInt64LE(BigInt(bytes.length), at + 8); at += 36;
    offset += bytes.length;
  });
  const pieces = [head, ...groups.map(group => Buffer.concat(group.map(([, bytes]) => bytes)))].map(bytes => {
    const name = 'pack.' + sha(bytes).slice(0, 16) + '.wasm';
    served.set(name, bytes);
    return [name, bytes.length];
  });
  return {pieces, size: pieces.reduce((sum, piece) => sum + piece[1], 0), files: files.map(([name]) => name)};
}
const file = (name, size, version = '') => [name, filled(name + version, size)];
const NEW = {a: file('a.scn', 300000), b: file('b.gdc', 200000), s3: file('t.s3tc', 150000), etc: file('t.etc2', 140000),
  one: file('one.res', 700000), two: file('two.res', 120000), three: file('three.ogg', 500000)};
const now = makePack([[NEW.a], [NEW.b], [NEW.s3], [NEW.etc], [NEW.one], [NEW.two], [NEW.three]]);
// The old one: another order, other bytes for the same content; b has changed since.
const WAS = {a: file('a.scn', 330000, 'was'), b: file('b.gdc', 190000, 'was'), one: file('one.res', 800000, 'was'), two: file('two.res', 130000, 'was'), x: file('x.glb', 90000)};
const was = makePack([[WAS.two, NEW.s3], [WAS.a, WAS.b], [WAS.one, NEW.etc], [WAS.x]]);
const LIST = {pieces: was.pieces, files: [[0, 2, 0, 330000], [2, 1, 130000, 150000], [3, 3, 800000, 140000], [4, 3, 0, 800000], [5, 1, 0, 130000]]};
const OLD = 'pack.old-' + sha(JSON.stringify(LIST)).slice(0, 16) + '.json';
served.set(OLD, Buffer.from(JSON.stringify(LIST)));
const CONFIG = {id: 'now', size: now.size, pieces: now.pieces, later: 5, old: OLD, chips: {s3tc: [3], etc2: [4]},
  files: {'one.res': [5], 'two.res': [6], 'three.ogg': [7]}};
const piece = i => now.pieces[i][0];

const net = {served: [], down: false, gone: new Set(), slow: new Set(), held: []};
const server = http.createServer((req, res) => {
  const name = decodeURIComponent(new URL(req.url, 'http://x').pathname.slice(1));
  if (name === '' || name === 'was') {
    res.writeHead(200, {'Content-Type': 'text/html'});
    res.end('<script>window.TOON_PACK = ' + JSON.stringify(name ? {id: 'was', size: was.size, pieces: was.pieces} : CONFIG) + ';</script><script>' + source + '</script>');
    return;
  }
  if (name !== 'favicon.ico') net.served.push(name);
  if (net.down) { req.socket.destroy(); return; }
  if (!served.has(name) || net.gone.has(name)) { res.writeHead(404); res.end(); return; }
  const send = () => { res.writeHead(200, {'Content-Type': 'application/wasm', 'Content-Length': served.get(name).length}); res.end(served.get(name)); };
  if (net.slow.has(name)) net.held.push(send); else send();
});
await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
const origin = 'http://127.0.0.1:' + server.address().port + '/';
const browser = await chromium.launch({headless: true, ...(process.env.CHROMIUM_PATH ? {executablePath: process.env.CHROMIUM_PATH} : {channel: 'chromium'}), args: ['--no-sandbox']});

const CHIP = () => { // a phone's graphics chip
  HTMLCanvasElement.prototype.getContext = () => ({getExtension: name => name === 'WEBGL_lose_context' ? {loseContext() { window.freed = true; }} : null});
};
async function open(context, at = '', before = []) {
  const page = await context.newPage();
  for (const script of [CHIP].concat(before)) await page.addInitScript(script);
  await page.goto(origin + at);
  return page;
}
const MOUNT = () => {
  let node = null;
  window.toonPack.mount({create: () => node = {stream_ops: {}}, ErrnoError: class extends Error {}}, 'index.pck');
  window.testRead = (offset, length) => { const buffer = new Uint8Array(length), got = node.stream_ops.read({}, buffer, 0, length, offset); return buffer.subarray(0, got); };
  const head = window.testRead(0, 4096), view = new DataView(head.buffer), base = view.getUint32(24, true);
  window.testFiles = {};
  for (let at = 100, left = view.getUint32(96, true); left; left--) {
    const length = view.getUint32(at, true), name = new TextDecoder().decode(head.subarray(at + 4, at + 4 + length)).replace(/\0+$/, '');
    at += 4 + length;
    window.testFiles[name] = [base + view.getUint32(at, true), view.getUint32(at + 8, true)];
    at += 36;
  }
  window.testFile = name => crypto.subtle.digest('SHA-256', window.testRead(...window.testFiles[name]).slice())
    .then(hash => Array.from(new Uint8Array(hash), byte => byte.toString(16).padStart(2, '0')).join(''));
};
const start = async page => { await page.evaluate(() => window.toonPack.ensure()); await page.evaluate(MOUNT); };
const reads = async (page, name) => page.evaluate(name => window.testFile(name), name);
const status = page => page.evaluate(() => window.toonPack.status());
const want = (page, files) => page.evaluate(files => window.toonPack.want(files), files);
const until = (page, test) => page.waitForFunction(test, null, {timeout: 30000});
const sum = list => list.reduce((total, i) => total + now.pieces[i][1], 0);

try {
  // 1. The stages.
  let context = await browser.newContext();
  [5, 6, 7].forEach(i => net.slow.add(piece(i)));
  let page = await open(context);
  const seen = await page.evaluate(async () => { const all = []; await window.toonPack.ensure((done, size) => all.push([done, size])); return all; });
  await page.evaluate(MOUNT);
  ok(JSON.stringify(net.served.slice(0, 4).sort()) === JSON.stringify([0, 1, 2, 4].map(piece).sort()), 'the start needs the first pieces and the textures for this chip alone');
  ok(seen.at(-1)[0] === sum([0, 1, 2, 4]) && seen.at(-1)[1] === seen.at(-1)[0] && await page.evaluate(() => window.toonPack.size) === seen.at(-1)[1] && await page.evaluate(() => window.toonPack.total) === sum([0, 1, 2, 4, 5, 6, 7]), 'and counts only them');
  ok(await page.evaluate(() => window.freed === true), 'the look at the chip gives its context back');
  for (const name of ['a', 'b', 'etc']) assert.equal(await reads(page, NEW[name][0]), sha(NEW[name][1]));
  ok(await page.evaluate(() => window.testRead(window.testFiles['b.gdc'][0], 201024).length) === 200000 && (await status(page)).fetched === 0, 'a read that runs past its file does not fetch the next piece');
  await until(page, () => window.toonPack.status().missing === 3);
  await new Promise(resolve => setTimeout(resolve, 200));
  ok(net.held.length === 1 && net.served.at(-1) === piece(5), 'the later ones follow one at a time');
  ok(await page.evaluate(() => window.toonPack.startable()) && !await page.evaluate(() => window.toonPack.stored()), 'what the start needs is on the device, the whole is not');
  ok(await want(page, ['res://a.scn']) === '0,0,0', 'a file of the start is never waited for');
  ok(await want(page, ['res://three.ogg', 'res://a.scn']) === '0,500000,0', 'a map asks for its files');
  await new Promise(resolve => setTimeout(resolve, 200));
  ok(net.served.at(-1) === piece(7) && net.held.length === 2, 'which come next, beside the one on its way');
  net.held.splice(1, 1)[0]();
  await until(page, () => window.toonPack.has(['res://three.ogg']) === '500000,500000,0');
  ok(await reads(page, 'three.ogg') === sha(NEW.three[1]) && (await status(page)).fetched === 0, 'then they are read from disk');
  // 2. A lost network, a visit cut short.
  net.slow.clear();
  net.down = true;
  net.held.splice(0).forEach(send => send());
  await until(page, () => window.toonPack.has(['res://one.res']).startsWith('700000'));
  await until(page, () => window.toonPack.want(['res://two.res']) === '0,120000,1');
  ok(true, 'a network that fails twice is told');
  net.down = false;
  await page.evaluate(() => window.dispatchEvent(new Event('online')));
  await until(page, () => window.toonPack.status().missing === 0);
  ok(await reads(page, 'two.res') === sha(NEW.two[1]) && await page.evaluate(() => window.toonPack.stored()), 'and the download goes on by itself when it is back');
  const before = net.served.length;
  ok(await reads(page, 't.s3tc') === sha(NEW.s3[1]) && net.served.length === before + 1, "the other chip's textures could still be read");
  await page.close();
  net.served.length = 0;
  page = await open(context);
  await start(page);
  ok(net.served.length === 0 && await want(page, ['res://one.res']) === '700000,700000,0', 'a second visit downloads nothing');
  await context.close();

  // 3. Reads ahead of the download; no network at all.
  context = await browser.newContext();
  net.gone.add(piece(5));
  page = await open(context);
  await start(page);
  await until(page, () => window.toonPack.want(['res://one.res']) === '0,700000,2');
  ok(true, 'pieces that are on no server any more are told apart');
  net.gone.clear();
  net.slow.add(piece(6));
  await page.evaluate(() => { const real = window.setTimeout; window.setTimeout = (work, ms) => real(work, ms > 400 ? 1e9 : ms); window.toonPack.hold(); });
  const request = page.evaluate(() => window.testFile('two.res'));
  while (!net.held.length) await new Promise(resolve => setTimeout(resolve, 20));
  net.slow.clear();
  net.held.splice(0).forEach(send => send());
  ok(await request === sha(NEW.two[1]) && (await status(page)).fetched >= 1, 'a piece nobody asked for is read from the network on the spot');
  await context.close();
  context = await browser.newContext();
  [5, 6, 7].forEach(i => net.gone.add(piece(i)));
  page = await open(context);
  await start(page);
  const told = await page.evaluate(() => { let lost = 0, threw = 0; window.toonContextLost = () => lost++; for (const name of ['one.res', 'two.res']) { try { window.testRead(...window.testFiles[name]); } catch (_) { threw++; } } return {lost, threw}; });
  ok(told.lost === 1 && told.threw === 2, 'neither device nor network: the page is told once');
  await page.close();
  net.gone.clear();
  page = await open(context);
  await start(page);
  ok(await page.evaluate(() => window.toonPack.size === window.toonPack.total) && (await status(page)).missing === 0 && await page.evaluate(() => window.toonPack.stored()), 'and the next start takes the whole pack first');
  await context.close();

  // 4. Nothing can be stored.
  const bare = () => { Object.defineProperty(window, 'indexedDB', {value: undefined}); };
  context = await browser.newContext();
  page = await open(context, '', [bare]);
  net.served.length = 0;
  await start(page);
  await new Promise(resolve => setTimeout(resolve, 300));
  ok(net.served.length === 4 && (await status(page)).heldBytes === sum([0, 1, 2, 4]), 'in memory the later pieces wait until a map asks');
  await want(page, ['res://two.res']);
  await until(page, () => window.toonPack.has(['res://two.res']) === '120000,120000,0');
  ok(net.served.length === 5 && await reads(page, 'two.res') === sha(NEW.two[1]), 'then that one comes alone');
  await context.close();

  // 5. A device that has the old pack.
  const stored = page => page.evaluate(() => new Promise(resolve => { const request = indexedDB.open('toon-pack'); request.onsuccess = () => { const all = request.result.transaction('pieces').objectStore('pieces').getAllKeys(); all.onsuccess = () => { request.result.close(); resolve(all.result); }; }; }));
  async function veteran(before = []) {
    const context = await browser.newContext();
    let page = await open(context, 'was');
    await page.evaluate(() => window.toonPack.ensure());
    await page.close();
    net.served.length = 0;
    return [context, await open(context, '', before)];
  }
  [context, page] = await veteran();
  await start(page);
  ok(JSON.stringify(net.served.filter(name => name !== piece(7)).sort()) === JSON.stringify([OLD, piece(0), piece(2)].sort()), 'old pieces: the list, the directory and the changed file are downloaded, nothing more');
  await until(page, () => window.toonPack.has(['res://three.ogg']) === '500000,500000,0');
  ok(net.served.length === 4 && net.served.at(-1) === piece(7), 'and the later piece that was not in them');
  const right = {a: WAS, b: NEW, etc: NEW, one: WAS, two: WAS, three: NEW};
  for (const name of Object.keys(right)) assert.equal(await reads(page, right[name][name] ? right[name][name][0] : NEW[name][0]), sha((right[name][name] || NEW[name])[1]), name);
  ok(true, 'every file reads back whole, from the new pieces or the old');
  const keys = await stored(page);
  ok([2, 3].every(i => keys.includes(was.pieces[i][0])) && !keys.includes(was.pieces[4][0]), 'old pieces with nothing of use are deleted');
  await page.close();
  net.down = true;
  page = await open(context).catch(() => null);
  net.down = false;
  ok(await page.evaluate(() => window.toonPack.startable()) && await page.evaluate(() => window.toonPack.stored()), 'all of it is on the device');
  net.served.length = 0;
  net.down = true;
  await start(page);
  ok(await reads(page, 'one.res') === sha(WAS.one[1]) && net.served.length === 0, 'the next visit works without a network');
  // The browser loses the Blobs. The site still has the old pieces: the game goes on.
  net.down = false;
  const saved = await page.evaluate(() => {
    let lost = 0; const make = URL.createObjectURL; window.toonContextLost = () => lost++;
    URL.createObjectURL = () => 'blob:' + location.origin + '/gone';
    const data = window.testRead(...window.testFiles['two.res']).slice(); URL.createObjectURL = make;
    return crypto.subtle.digest('SHA-256', data).then(hash => [lost, Array.from(new Uint8Array(hash), byte => byte.toString(16).padStart(2, '0')).join('')]);
  });
  ok(saved[0] === 0 && saved[1] === sha(WAS.two[1]), 'an old piece that is lost is read from the site');
  // And when it is on no server any more:
  served.delete(was.pieces[2][0]);
  served.delete(was.pieces[1][0]);
  served.delete(was.pieces[3][0]);
  const gone = await page.evaluate(() => { let lost = 0; window.toonContextLost = () => lost++; URL.createObjectURL = () => 'blob:' + location.origin + '/gone'; try { window.testRead(...window.testFiles['a.scn']); } catch (_) {} return lost; });
  ok(gone === 1, 'an old piece that is lost cannot be had again: the page is told');
  await page.close();
  page = await open(context);
  await start(page);
  await until(page, () => window.toonPack.status().missing === 0);
  for (const name of ['a', 'b', 'etc', 'one', 'two', 'three']) assert.equal(await reads(page, NEW[name][0]), sha(NEW[name][1]));
  ok((await status(page)).lent === 0 && !(await stored(page)).some(key => was.pieces.some(old => old[0] === key)), 'the next start does without them and is whole');
  await context.close();
  // The store gives out while the changed file is written.
  makePack([[WAS.two, NEW.s3], [WAS.a, WAS.b], [WAS.one, NEW.etc], [WAS.x]]); // served again
  [context, page] = await veteran([() => {
    const put = IDBObjectStore.prototype.put;
    IDBObjectStore.prototype.put = function (value, key) { if (value instanceof Blob && value.size === 200000) throw new DOMException('full', 'QuotaExceededError'); return put.call(this, value, key); };
  }]);
  await start(page);
  for (const name of ['a', 'b', 'etc']) assert.equal(await reads(page, NEW[name][0]), sha(NEW[name][1]));
  ok((await status(page)).mode === 'memory' && (await status(page)).lent === 0, 'a store that is full: nothing is lent, the start is whole in memory');
  await context.close();
  console.log(`Web stages: ${checks} checks passed`);
} finally {
  await browser.close();
  server.close();
}
