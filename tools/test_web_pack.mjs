/** The game pack's store (tools/web/pack_store.js) on the packaged build (docs/play, or
 * the folder given as the first argument). Without a browser: the published pieces are
 * the whole index.pck, in order. In Chromium, with the first pieces of the pack:
 * (The stages in which a pack arrives, tools/web_pack.py: tools/test_web_stages.mjs.)
 *  - what the engine reads through mount() is the pack, byte for byte, from disk;
 *  - the blocks held in memory stay under their limit;
 *  - a second visit downloads nothing, a build with one changed piece only that piece,
 *    and the replaced piece is deleted;
 *  - a dropped connection is tried again;
 *  - where Blobs cannot be stored, the same bytes come from memory;
 *  - when the browser loses the Blobs, the bytes come from the network and the store is
 *    opened again; when that fails too, the page is told once.
 * CHROMIUM_PATH picks the browser (default: Playwright's Chromium). */
import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import {createRequire} from 'node:module';
const require = createRequire(import.meta.url);

const root = path.resolve(process.argv[2] || new URL('../docs/play', import.meta.url).pathname);
const html = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
const found = html.match(/window\.TOON_PACK = (\{.*?\});/);
if (!found) {
  // The published site is rebuilt from a Godot export; until then there is nothing to test.
  console.log('::warning::' + root + ' has no pack pieces yet: run tools/package_web.py --pages docs/play. Pack test skipped.');
  process.exit(0);
}
const pack = JSON.parse(found[1]);
const source = fs.readFileSync(new URL('./web/pack_store.js', import.meta.url), 'utf8');
let checks = 0;
function ok(value, message) { assert.ok(value, message); checks++; console.log('  ok', checks, message); }

const sha1 = crypto.createHash('sha1');
let total = 0, largest = 0, named = true;
for (const [file, size] of pack.pieces) {
  const bytes = fs.readFileSync(path.join(root, file));
  named = named && bytes.length === size && file === 'pack.' + crypto.createHash('sha256').update(bytes).digest('hex').slice(0, 16) + '.wasm';
  sha1.update(bytes);
  total += size;
  largest = Math.max(largest, size);
}
ok(named, 'every piece has its size and is named after its content');
ok(total === pack.size && sha1.digest('hex').slice(0, 8) === pack.id, 'the pieces in order are the whole index.pck');
ok(fs.readFileSync(path.join(root, pack.pieces[0][0])).subarray(0, 4).toString() === 'GDPC', 'the pack starts with its directory');
ok(largest <= 16 * 1048576, 'no piece is larger than 16 MiB');
const published = fs.readdirSync(root).filter(name => /^pack\..*\.wasm$/.test(name));
const known = new Set(pack.pieces.map(piece => piece[0]));
try { JSON.parse(fs.readFileSync(path.join(root, 'pack.kept.json'), 'utf8')).forEach(name => known.add(name)); } catch { /* a build from before pieces were kept */ }
ok(published.every(name => known.has(name)), 'no piece of a build nobody plays is left in the site');
if (pack.later !== undefined) {
  // tools/web_pack.py: the stages.
  const read = name => fs.readFileSync(new URL(name, import.meta.url), 'utf8').split('\n').filter(line => line && !line.startsWith('#'));
  const head = fs.readFileSync(path.join(root, pack.pieces[0][0])), base = Number(head.readBigUInt64LE(24)), starts = [], found = new Map(), list = [];
  pack.pieces.reduce((at, piece) => { starts.push(at); return at + piece[1]; }, 0);
  for (let at = 100, left = head.readUInt32LE(96); left; left--) {
    const length = head.readUInt32LE(at), name = head.toString('utf8', at + 4, at + 4 + length).replace(/\0+$/, '').replace('res://', '');
    at += 4 + length;
    const from = base + Number(head.readBigUInt64LE(at)), size = Number(head.readBigUInt64LE(at + 8));
    at += 36;
    const first = starts.findLastIndex(start => start <= from);
    found.set(name, {first, whole: from + size <= starts[first] + pack.pieces[first][1]});
    list.push(name);
  }
  ok([...found.values()].every(file => file.whole && file.first > 0), 'the first piece is the directory alone and no file is cut in two');
  const later = read('./web/pack_later.txt'), skipped = read('./web/pack_skip.txt');
  ok(later.every(name => pack.files[name] && pack.files[name].length && pack.files[name].every(i => i >= pack.later)), 'every file that single maps need is in the later pieces, and the page knows where');
  ok(skipped.every(name => !found.has(name) && !found.has(name + '.import')), 'nothing of the skip list is published');
  const kinds = {s3tc: [], etc2: []};
  for (const [name, file] of found) { const kind = name.match(/\.(s3tc|etc2)\.ctex/); if (kind) kinds[kind[1]].push(file.first); }
  ok(['s3tc', 'etc2'].every(kind => kinds[kind].length && kinds[kind].every(i => pack.chips[kind].includes(i) || i >= pack.later)) && !pack.chips.s3tc.some(i => pack.chips.etc2.includes(i)), 'the two kinds of textures lie in pieces of their own');
  if (pack.old) {
    const old = JSON.parse(fs.readFileSync(path.join(root, pack.old), 'utf8'));
    ok(old.files.every(([file, piece, offset, bytes]) => list[file] && offset + bytes <= old.pieces[piece][1]), 'the list of old pieces names files of this pack: ' + old.files.length + ' of ' + list.length);
  }
}
const worker = fs.readFileSync(path.join(root, 'sw.js'), 'utf8');
ok(!/"pack\.[0-9a-f]+\.wasm"/.test(worker), 'the service worker does not store the pieces a second time');

let chromium;
try { ({chromium} = require('playwright')); }
catch { ({chromium} = require('/opt/codex/runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright')); }
const pieces = pack.pieces.slice(0, 14);
const whole = Buffer.concat(pieces.map(piece => fs.readFileSync(path.join(root, piece[0]))));
// The next build: one piece in the middle changed.
const changed = Buffer.from(fs.readFileSync(path.join(root, pieces[3][0]))).fill(7, 1000, 2000);
const nextPieces = pieces.map((piece, i) => i === 3 ? ['pack.next.wasm', changed.length] : piece);
const nextWhole = Buffer.concat([whole.subarray(0, pieces.slice(0, 3).reduce((sum, piece) => sum + piece[1], 0)), changed,
  whole.subarray(pieces.slice(0, 4).reduce((sum, piece) => sum + piece[1], 0))]);
const net = {served: [], cut: ''};
const server = http.createServer((req, res) => {
  const url = new URL(req.url, 'http://x'), name = url.pathname.slice(1);
  if (name === '') {
    const next = url.searchParams.has('next');
    const config = {id: next ? 'next' : pack.id, size: whole.length, pieces: next ? nextPieces : pieces};
    res.writeHead(200, {'Content-Type': 'text/html'});
    res.end('<script>window.TOON_PACK = ' + JSON.stringify(config) + ';</script><script>' + source + '</script>');
    return;
  }
  const bytes = name === 'pack.next.wasm' ? changed : pieces.some(piece => piece[0] === name) ? fs.readFileSync(path.join(root, name)) : null;
  if (!bytes) { res.writeHead(404); res.end(); return; }
  net.served.push(name);
  res.writeHead(200, {'Content-Type': 'application/wasm', 'Content-Length': bytes.length});
  if (net.cut === name) { net.cut = ''; res.write(bytes.subarray(0, 1000)); setTimeout(() => res.destroy(), 50); return; }
  res.end(bytes);
});
await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
const origin = 'http://127.0.0.1:' + server.address().port + '/';
const browser = await chromium.launch({headless: true, ...(process.env.CHROMIUM_PATH ? {executablePath: process.env.CHROMIUM_PATH} : {channel: 'chromium'}), args: ['--no-sandbox']});

// A stand-in for the engine's file system, as much of it as mount() uses.
const READ = async () => {
  await window.toonPack.ensure();
  let node = null;
  const FS = {create: file => node = {file, stream_ops: {read: null, llseek: 1}}, ErrnoError: class extends Error {}};
  const other = window.toonPack.mount(FS, '/other.pck');
  const mounted = window.toonPack.mount(FS, 'index.pck');
  window.testRead = (offset, length, buffer = new Uint8Array(length + 4)) => {
    const got = node.stream_ops.read({}, buffer, 2, length, offset);
    return {got, bytes: buffer.subarray(2, 2 + got), clean: buffer[0] === 0 && buffer[got + 2] === 0};
  };
  return {other, mounted, size: node.usedBytes, seeks: node.stream_ops.llseek === 1};
};
const digest = (offset, length) => window.crypto.subtle.digest('SHA-256', window.testRead(offset, length).bytes.slice())
  .then(hash => Array.from(new Uint8Array(hash), byte => byte.toString(16).padStart(2, '0')).join(''));
const DIGEST = 'window.digest = ' + digest.toString();
async function same(page, bytes, offset, length) {
  return await page.evaluate(([a, b]) => window.digest(a, b), [offset, length]) ===
    crypto.createHash('sha256').update(bytes.subarray(offset, offset + length)).digest('hex');
}
async function open(context, query = '', before = null) {
  const page = await context.newPage();
  if (before) await page.addInitScript(before);
  await page.goto(origin + query);
  await page.evaluate(DIGEST);
  return page;
}
const status = page => page.evaluate(() => window.toonPack.status());
const boundary = pieces[0][1] + pieces[1][1];

try {
  const context = await browser.newContext();
  net.cut = pieces[2][0];
  let page = await open(context);
  ok(!await page.evaluate(() => window.toonPack.stored()), 'first visit: nothing on the device yet');
  const mount = await page.evaluate(READ);
  ok(mount.mounted && !mount.other && mount.size === whole.length && mount.seeks, 'index.pck is mounted with its size, any other file is left to the engine');
  ok(net.served.filter(name => name === pieces[2][0]).length === 2 && net.served.length === pieces.length + 1, 'a dropped connection is tried again, every other piece comes once');
  let state = await status(page);
  ok(state.mode === 'disk' && state.heldBytes === 0, 'the pieces are on disk, none is held in memory');
  ok(await same(page, whole, 0, 5000) && await same(page, whole, boundary - 70000, 140000), 'reads are right, also across two pieces');
  ok(await same(page, whole, 0, whole.length), 'the whole pack reads back byte for byte');
  const end = await page.evaluate(size => { const last = window.testRead(size - 10, 500); return {got: last.got, clean: last.clean, past: window.testRead(size + 5, 10).got}; }, whole.length);
  ok(end.got === 10 && end.clean && end.past === 0, 'a read at the end stops there');
  const spread = [];
  for (let i = 0; i < 40; i++) spread.push([Math.floor(whole.length * ((i * 0.618) % 1) * 0.99), 1 + (i * 7919) % 300000]);
  let right = 0;
  for (const [offset, length] of spread) right += await same(page, whole, offset, Math.min(length, whole.length - offset)) ? 1 : 0;
  ok(right === spread.length, 'reads all over the pack are right');
  state = await status(page);
  ok(state.heldBytes > 0 && state.heldBytes <= 64 * 1048576 && !state.rescued && !state.error, 'blocks held in memory stay under the limit: ' + Math.round(state.heldBytes / 1048576) + ' MB');
  await page.close();

  const phone = await browser.newContext({userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 Version/18.5 Mobile/15E148 Safari/604.1'});
  page = await open(phone);
  await page.evaluate(READ);
  ok(await same(page, whole, 0, whole.length) && (await status(page)).heldBytes <= 24 * 1048576, 'a phone holds 24 MB at most');
  await phone.close();

  net.served.length = 0;
  page = await open(context);
  ok(await page.evaluate(() => window.toonPack.stored()), 'second visit: the pack is on the device');
  const seen = await page.evaluate(async () => { const all = []; await window.toonPack.ensure(bytes => all.push(bytes)); return all; });
  ok(net.served.length === 0 && seen.at(-1) === whole.length, 'second visit downloads nothing');
  await page.close();

  page = await open(context, '?next');
  ok(!await page.evaluate(() => window.toonPack.stored()), 'a new build is not complete yet');
  await page.evaluate(READ);
  ok(net.served.length === 1 && net.served[0] === 'pack.next.wasm', 'a new build downloads only the piece that changed');
  ok(await same(page, nextWhole, 0, nextWhole.length), 'the new build reads back byte for byte');
  const keys = await page.evaluate(() => new Promise(resolve => {
    const request = indexedDB.open('toon-pack');
    request.onsuccess = () => { const all = request.result.transaction('pieces').objectStore('pieces').getAllKeys(); all.onsuccess = () => { request.result.close(); resolve(all.result); }; };
  }));
  ok(!keys.includes(pieces[3][0]) && keys.includes('pack.next.wasm'), 'the replaced piece is deleted from the device');

  // The browser loses the Blobs while the game runs.
  await page.close();
  page = await open(context, '?next');
  await page.evaluate(READ);
  net.served.length = 0;
  await page.evaluate(() => {
    const real = URL.createObjectURL.bind(URL);
    window.broken = 1;
    URL.createObjectURL = blob => window.broken-- > 0 ? 'blob:' + location.origin + '/gone' : real(blob);
  });
  const far = whole.length - 100000;
  ok(await same(page, nextWhole, 200, 3000) && await same(page, nextWhole, far, 90000), 'lost Blobs: the bytes are still right');
  state = await status(page);
  ok(state.rescued === 1 && net.served.length === 1, 'the piece came from the network once');
  await page.waitForFunction(() => window.toonPack.status().reopened === 1);
  ok(true, 'the store was opened again');
  await page.close();
  page = await open(context, '?next');
  await page.evaluate(READ);
  await page.route('**/pack.*', route => route.abort());
  const told = await page.evaluate(() => {
    let lost = 0;
    window.toonContextLost = () => lost++;
    URL.createObjectURL = () => 'blob:' + location.origin + '/gone';
    let threw = 0;
    for (const at of [0, 3000000]) { try { window.testRead(at, 100); } catch (_) { threw++; } }
    return {lost, threw};
  });
  ok(told.lost === 1 && told.threw === 2, 'neither store nor network: the page is told once');
  await context.close();

  // A browser that cannot store Blobs (a private window in Safari).
  const bare = await browser.newContext();
  net.served.length = 0;
  page = await open(bare, '', () => { Object.defineProperty(window, 'indexedDB', {value: undefined}); });
  ok(!await page.evaluate(() => window.toonPack.storable()), 'without a store the page knows it needs the network');
  await page.evaluate(READ);
  state = await status(page);
  ok(state.mode === 'memory' && net.served.length === pieces.length, 'without a store the pieces are held in memory');
  ok(await same(page, whole, 0, whole.length), 'and read back byte for byte');
  await bare.close();
  console.log(`Web pack: ${checks} checks passed`);
} finally {
  await browser.close();
  server.close();
}
