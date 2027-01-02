/* Toon Tale's game pack (index.pck, about 120 MB), kept on disk instead of in memory.
 *
 * Godot's web loader copies the whole pack into the page's memory and keeps it there for
 * the session: on an iPhone that alone is a large part of what Safari allows a page before
 * it closes it. Here the pack is published as small content-named pieces
 * (tools/package_web.py), each stored once as a Blob in IndexedDB. Browsers keep such Blobs
 * in files, so holding all of them costs no memory. The engine sees an ordinary index.pck
 * whose read() fetches only the 256 KB blocks it asks for (a synchronous request to a blob:
 * URL, 2-3 ms) and keeps the latest ones up to CACHE_BYTES.
 *
 * - A new build downloads only the pieces that changed.
 * - Where Blobs cannot be stored (a private window) or read that way, the pieces are held
 *   in memory, once: the engine then reads straight from them.
 * - iOS may end the process that holds the Blobs while the game is in the background. A
 *   failed read is answered from the network, and the Blobs are opened again.
 *
 * Not everything is downloaded before the game starts (tools/web_pack.py sorts the pack):
 * - the first pieces are the game itself, the village and the first field;
 * - the last ones, from `later` on, hold what single maps need (monsters' bodies, music,
 *   pictures). They follow one by one while the player signs in and plays. Before a trip the
 *   game asks for the map's files (want, PackWait in the game) and waits for them behind its
 *   loading screen. A read of a piece that is not here is answered from the network on the
 *   spot; if the network fails too, the page opens again and then takes the whole pack first;
 * - textures for the graphics chip come in two kinds, and a device downloads only its own.
 *
 * - a device that still holds the pieces of the pack as it was before it was sorted so (one
 *   order, 61 pieces; `old` names a list of what is in them) goes on using them: files that
 *   have not changed are read from there, and pieces made only of such files are not
 *   downloaded (lend).
 * window.TOON_PACK = {id, size, pieces: [[file, bytes], ...], later, files: {path: [piece,
 * ...]}, chips: {s3tc: [piece, ...], etc2: [...]}, old} is written into the page by
 * tools/package_web.py; the pieces, in order, are the bytes of index.pck. Without `later` the
 * whole pack is there before the start. */
(function () {
  'use strict';
  const PACK = window.TOON_PACK;
  if (!PACK) return;
  const DB_NAME = 'toon-pack', STORE = 'pieces', PROBE = 'probe', MODE_KEY = 'toon_pack_memory', LOCK = 'toon-pack-in-use';
  const BLOCK = 262144;
  const ua = navigator.userAgent || '';
  const phone = /iPhone|iPad|iPod|Android/.test(ua) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
  const CACHE_BYTES = phone ? 24 * 1048576 : 64 * 1048576;
  const PARALLEL = 3, ATTEMPTS = 4;
  // This build is taken whole before the game starts (see lost).
  const WHOLE_KEY = 'toon_pack_whole';
  // No old pieces are used for this build (see rescue).
  const NO_LEND_KEY = 'toon_pack_no_lend';
  const nativeFetch = window.fetch.bind(window);
  const pieces = PACK.pieces;
  const starts = [];
  pieces.reduce((at, piece) => { starts.push(at); return at + piece[1]; }, 0);
  let staged = Number.isInteger(PACK.later) && PACK.later < pieces.length;
  try { if (localStorage.getItem(WHOLE_KEY) === PACK.id) staged = false; } catch (_) {}
  const later = staged ? PACK.later : pieces.length;
  // The texture kind the engine will ask for (Config in Godot's gles3 storage: S3TC where the
  // browser has it, ETC2 otherwise). A wrong guess costs a download, nothing else.
  const foreign = new Set();
  function chip() {
    try {
      const context = document.createElement('canvas').getContext('webgl2');
      if (!context) return '';
      const kind = context.getExtension('WEBGL_compressed_texture_s3tc') ? 's3tc' : 'etc2';
      const lose = context.getExtension('WEBGL_lose_context');
      if (lose) lose.loseContext();
      return kind;
    } catch (_) { return ''; }
  }
  if (PACK.chips) {
    const own = chip();
    if (PACK.chips[own]) for (const kind of Object.keys(PACK.chips)) if (kind !== own) PACK.chips[kind].forEach(i => foreign.add(i));
  }
  const firstOnes = [], laterOnes = [];
  pieces.forEach((_, i) => { if (!foreign.has(i)) (i < later ? firstOnes : laterOnes).push(i); });
  const bytesOf = list => list.reduce((sum, i) => sum + pieces[i][1], 0);
  const firstBytes = bytesOf(firstOnes), allBytes = firstBytes + bytesOf(laterOnes);
  // One per piece: a Blob (on disk) or a Uint8Array (in memory), null while it is not here.
  // (After lend() the old pieces follow those of this build, in `pieces` and `starts` too.)
  const COUNT = pieces.length;
  let sources = new Array(COUNT).fill(null), size = PACK.size;
  const lent = new Set(); // pieces of this build whose files are all read from old ones
  const here = i => !!sources[i] || lent.has(i);
  const stats = {mode: 'closed', downloaded: 0, blocks: 0, ms: 0, slowest: 0, rescued: 0, reopened: 0, fetched: 0, error: ''};

  // ----- the store -----------------------------------------------------------
  function openDb() {
    return new Promise((resolve, reject) => {
      if (!window.indexedDB) { reject(new Error('no IndexedDB')); return; }
      const request = indexedDB.open(DB_NAME, 1);
      request.onupgradeneeded = () => request.result.createObjectStore(STORE);
      request.onsuccess = () => resolve(request.result);
      request.onerror = () => reject(request.error || new Error('IndexedDB'));
      request.onblocked = () => reject(new Error('IndexedDB blocked'));
    });
  }
  async function transact(mode, work) {
    const db = await openDb();
    try {
      return await new Promise((resolve, reject) => {
        const tx = db.transaction(STORE, mode);
        const out = work(tx.objectStore(STORE));
        tx.oncomplete = () => resolve(Array.isArray(out) ? out.map(request => request.result) : out && out.result);
        tx.onerror = tx.onabort = () => reject(tx.error || new Error('IndexedDB write'));
      });
    } finally { db.close(); }
  }

  // ----- synchronous reads ---------------------------------------------------
  // A window may not ask a synchronous request for an ArrayBuffer; text in the
  // x-user-defined charset carries every byte in the low half of a character.
  function readSync(url) {
    const request = new XMLHttpRequest();
    request.open('GET', url, false);
    request.overrideMimeType('text/plain; charset=x-user-defined');
    request.send();
    const text = request.responseText, out = new Uint8Array(text.length);
    for (let i = 0; i < text.length; i++) out[i] = text.charCodeAt(i);
    return out;
  }
  function readBlob(blob, from, to) {
    const url = URL.createObjectURL(blob.slice(from, to));
    try {
      const bytes = readSync(url);
      if (bytes.length !== to - from) throw new Error('short read ' + bytes.length + '/' + (to - from));
      return bytes;
    } finally { URL.revokeObjectURL(url); }
  }

  // What this browser can do, tried once with a few bytes: keep Blobs, read them.
  let abilities = null;
  function able() {
    if (!abilities) abilities = (async () => {
      const can = {store: false, page: false};
      try {
        const sample = new Uint8Array([0, 127, 128, 255, 26, 13, 10, 200]);
        await transact('readwrite', store => store.put(new Blob([sample]), PROBE));
        const blob = await transact('readonly', store => store.get(PROBE));
        can.store = blob instanceof Blob && blob.size === sample.length;
        let refused = '';
        try { refused = localStorage.getItem(MODE_KEY) || ''; } catch (_) {}
        if (can.store && refused !== PACK.id) can.page = readBlob(blob, 1, 8).every((byte, i) => byte === sample[i + 1]);
      } catch (error) { stats.error = String(error && error.message || error); }
      return can;
    })();
    return abilities;
  }

  // ----- filling -------------------------------------------------------------
  const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));
  let done = 0, filling = null;
  const listeners = new Set();
  function progress(bytes) {
    done += bytes;
    for (const listener of listeners) listener(done, firstBytes);
  }
  async function download(piece, progress, attempts) {
    let last;
    for (let attempt = 0; attempt < attempts; attempt++) {
      let count = 0;
      try {
        // Not kept in the browser's HTTP cache as well: the store is the one copy on disk.
        const response = await nativeFetch(piece[0], {cache: 'no-store', credentials: 'same-origin'});
        if (!response.ok || !response.body) throw Object.assign(new Error('HTTP ' + response.status), {gone: response.status === 404});
        const chunks = [], reader = response.body.getReader();
        for (;;) {
          const part = await reader.read();
          if (part.done) break;
          chunks.push(part.value);
          count += part.value.byteLength;
          progress(part.value.byteLength);
        }
        if (count !== piece[1]) throw new Error('ไฟล์เกมไม่สมบูรณ์ (' + count + '/' + piece[1] + ')');
        stats.downloaded += count;
        return new Blob(chunks);
      } catch (error) {
        last = error;
        progress(-count);
        if (attempt + 1 < attempts) await sleep(1000 * 2 ** attempt);
      }
    }
    throw last;
  }
  // Pieces of older builds go when no other tab is playing from them.
  let releaseLock = null;
  async function clean(keys) {
    const current = new Set(pieces.map(piece => piece[0]).concat(lent.size ? [PACK.old] : []));
    const old = keys.filter(key => key !== PROBE && !current.has(key));
    const remove = () => old.length ? transact('readwrite', store => { for (const key of old) store.delete(key); }) : null;
    if (!navigator.locks) { await remove(); return; }
    if (releaseLock) return;
    await navigator.locks.request(LOCK, {ifAvailable: true}, async lock => { if (lock) await remove(); });
    navigator.locks.request(LOCK, {mode: 'shared'}, () => new Promise(resolve => { releaseLock = resolve; })).catch(() => {});
  }
  async function openStored() {
    const blobs = await transact('readonly', store => pieces.map(piece => store.get(piece[0])));
    return blobs.map((blob, i) => blob instanceof Blob && blob.size === pieces[i][1] ? blob : null);
  }
  // The old pieces on this device, put to use: see the top. The directory of the pack (its
  // first piece) is changed in memory so that the files of lent pieces are found in them.
  const u32 = (view, at) => view.getUint32(at, true), u64 = (view, at) => u32(view, at) + u32(view, at + 4) * 4294967296;
  async function lend(keys) {
    const spare = new Set(keys.filter(key => /^pack\.[0-9a-f]+\.wasm$/.test(key)));
    pieces.forEach(piece => spare.delete(piece[0]));
    if (!PACK.old || !spare.size || !can.page || firstOnes.concat(laterOnes).every(i => sources[i])) return;
    try { if (localStorage.getItem(NO_LEND_KEY) === PACK.id) return; } catch (_) {}
    // Kept on disk as well: the game opens without a network.
    let list = await transact('readonly', store => store.get(PACK.old));
    if (!(list instanceof Blob)) {
      const response = await nativeFetch(PACK.old, {cache: 'no-store', credentials: 'same-origin'});
      if (!response.ok) throw new Error('HTTP ' + response.status);
      list = await response.blob();
    }
    const old = JSON.parse(await list.text()); // {pieces: [[file, bytes], ...], files: [[number in the directory, piece, offset, bytes], ...]}
    if (!old.pieces.some(piece => spare.has(piece[0]))) return;
    const blobs = await transact('readonly', store => old.pieces.map(piece => store.get(piece[0])));
    const usable = blobs.map((blob, i) => blob instanceof Blob && blob.size === old.pieces[i][1]);
    const where = new Map();
    for (const [file, piece, offset, bytes] of old.files) if (usable[piece]) where.set(file, [piece, offset, bytes]);
    if (!where.size) return;
    if (!sources[0]) await take(0, () => {}, ATTEMPTS);
    const directory = await toMemory(sources[0]), view = new DataView(directory.buffer);
    const base = u64(view, 24), files = [];
    for (let at = 100, left = u32(view, 96), number = 0; left; left--, number++) {
      at += 4 + u32(view, at);
      files.push({at, number, piece: pieceAt(base + u64(view, at)), bytes: u64(view, at + 8)});
      at += 36;
    }
    for (const i of firstOnes.concat(laterOnes)) if (i && !sources[i]) lent.add(i);
    for (const file of files) if (file.bytes && !where.has(file.number)) lent.delete(file.piece);
    if (!lent.size) return;
    const place = new Map();
    for (const file of files) {
      if (!file.bytes || !lent.has(file.piece)) continue;
      const [piece, offset, bytes] = where.get(file.number);
      if (!place.has(piece)) {
        place.set(piece, size);
        starts.push(size);
        pieces.push(old.pieces[piece]);
        sources.push(blobs[piece]);
        size += old.pieces[piece][1];
      }
      const position = place.get(piece) + offset - base;
      view.setUint32(file.at, position % 4294967296, true);
      view.setUint32(file.at + 4, Math.floor(position / 4294967296), true);
      view.setUint32(file.at + 8, bytes, true);
      view.setUint32(file.at + 12, 0, true);
    }
    sources[0] = directory;
    await transact('readwrite', store => store.put(list, PACK.old));
  }
  // Without the old pieces after all: what was lent is missing again.
  function giveBack() {
    lent.clear();
    pieces.length = starts.length = sources.length = COUNT;
    size = PACK.size;
    sources[0] = null;
  }
  async function toMemory(source) {
    return source instanceof Uint8Array ? source : new Uint8Array(await source.arrayBuffer());
  }
  let can = null, opening = null;
  // What is on this device, looked up once.
  function look() {
    return opening = opening || (async () => {
      can = await able();
      if (!can.store) return;
      try {
        const keys = await transact('readonly', store => store.getAllKeys());
        sources = await openStored();
        try { await lend(keys); } catch (error) { stats.error = String(error && error.message || error); giveBack(); sources = await openStored(); }
      } catch (error) { stats.error = String(error && error.message || error); can.store = can.page = false; }
    })();
  }
  // One piece from the network to where it is kept.
  async function take(i, progress, attempts) {
    let blob = await download(pieces[i], progress, attempts);
    if (can.store) {
      try {
        await transact('readwrite', store => store.put(blob, pieces[i][0]));
        // The stored copy is the one on disk; the downloaded one can go.
        blob = await transact('readonly', store => store.get(pieces[i][0]));
      } catch (error) { stats.error = String(error && error.message || error); can.store = can.page = false; }
    }
    sources[i] = can.page ? blob : await toMemory(blob);
  }
  async function fill() {
    await look();
    if (can.store) {
      try { await clean(await transact('readonly', store => store.getAllKeys())); }
      catch (error) { stats.error = String(error && error.message || error); can.store = can.page = false; }
    }
    done = 0;
    progress(bytesOf(firstOnes.filter(here)));
    const queue = firstOnes.filter(i => !here(i));
    async function worker() {
      while (queue.length) {
        try { await take(queue.shift(), progress, ATTEMPTS); }
        catch (error) { queue.length = 0; throw error; }
      }
    }
    await Promise.all(Array.from({length: PARALLEL}, worker));
    // The store gave out on the way: nothing is lent from it, everything is held in memory.
    if (!can.page && lent.size) { giveBack(); return fill(); }
    if (!can.page) for (let i = 0; i < sources.length; i++) if (sources[i]) sources[i] = await toMemory(sources[i]);
    stats.mode = can.page ? 'disk' : 'memory';
    goOn();
  }

  // ----- the later pieces ------------------------------------------------------
  // One at a time while the game runs (a piece is 1 to 3 MB, so that little of the page's
  // memory goes to it); what the game waits for comes first, and three at a time. Never
  // given up: a failed one is tried again, at once when the network is back.
  const urgent = new Set(), coming = new Map();
  let onlyWanted = false; // a new build waits: no more of this one than the game asks for
  let trouble = 0, retryTimer = null, restDone = null, restListener = null;
  let gone = false; // the server has another build and no longer this one's pieces
  const missingLater = () => laterOnes.filter(i => !here(i));
  function goOn() {
    if (stats.mode === 'closed' || retryTimer) return;
    const missing = missingLater();
    for (const i of urgent) if (here(i)) urgent.delete(i);
    if (restListener) restListener(allBytes - bytesOf(missing));
    if (!missing.length) { if (restDone) restDone(); return; }
    // Held in memory, a piece is only worth its room once a map asks for it.
    const wanted = missing.filter(i => urgent.has(i)).concat(can.page && !onlyWanted ? missing.filter(i => !urgent.has(i)) : []);
    for (const i of wanted) {
      if (coming.size >= (urgent.has(i) ? PARALLEL : 1)) return;
      if (coming.has(i)) continue;
      coming.set(i, 0);
      take(i, bytes => coming.set(i, coming.get(i) + bytes), 1).then(() => { trouble = 0; gone = false; coming.delete(i); goOn(); }, error => {
        stats.error = String(error && error.message || error);
        coming.delete(i);
        gone = !!error.gone;
        trouble++;
        if (!retryTimer) retryTimer = setTimeout(retry, Math.min(15000, 1000 * 2 ** Math.min(trouble, 4)));
      });
    }
  }
  function retry() { clearTimeout(retryTimer); retryTimer = null; goOn(); }
  window.addEventListener('online', () => { if (retryTimer) retry(); });
  /** Resolves when the later pieces are on the device as well. */
  function rest(listener) {
    restListener = listener || null;
    return new Promise(resolve => { restDone = resolve; goOn(); });
  }
  // What the game asks (PackWait): "bytes here,bytes in all,1 when the network fails or 2
  // when these files are to be had no more (a newer build is out)".
  function standing(files) {
    let have = 0, total = 0;
    const seen = new Set();
    for (const file of files) for (const i of PACK.files && PACK.files[file.replace(/^res:\/\//, '')] || []) {
      if (seen.has(i) || stats.mode === 'closed') continue;
      seen.add(i);
      total += pieces[i][1];
      have += here(i) ? pieces[i][1] : Math.min(coming.get(i) || 0, pieces[i][1] - 1);
    }
    return {missing: Array.from(seen).filter(i => !here(i)), line: have + ',' + total + ',' + (gone ? 2 : trouble > 1 || navigator.onLine === false ? 1 : 0)};
  }
  const has = files => standing(files).line;
  function want(files) {
    const now = standing(files), before = urgent.size;
    now.missing.forEach(i => urgent.add(i));
    if (urgent.size > before) goOn();
    return now.line;
  }
  /** Every piece the start needs at hand: downloads what is missing. Calls share one run; a failed run
   * can be started again and goes on from the pieces that arrived. */
  function ensure(listener) {
    if (listener) { listeners.add(listener); listener(done, firstBytes); }
    if (!filling) filling = fill().catch(error => { filling = null; throw error; });
    const drop = () => { listeners.delete(listener); };
    filling.then(drop, drop);
    return filling;
  }
  async function onDevice(list) {
    await look();
    if (!can.store) return false;
    try {
      const keys = new Set(await transact('readonly', store => store.getAllKeys()));
      return list.every(i => lent.has(i) || keys.has(pieces[i][0]));
    } catch (_) { return false; }
  }
  /** Whether the whole pack of this build is on this device (everything works without a network). */
  const stored = () => onDevice(firstOnes.concat(laterOnes));
  /** Whether what the start needs is: the game opens without a download. */
  const startable = () => onDevice(firstOnes);

  // ----- the engine's index.pck ------------------------------------------------
  const blocks = new Map(); // piece * 65536 + block -> bytes, oldest first
  let held = 0, lastKey = -1, lastBlock = null, lastPiece = 0;
  function pieceAt(position) {
    if (position >= starts[lastPiece] && position < starts[lastPiece] + pieces[lastPiece][1]) return lastPiece;
    let low = 0, high = starts.length - 1;
    while (low < high) {
      const middle = (low + high + 1) >> 1;
      if (starts[middle] <= position) low = middle; else high = middle - 1;
    }
    return lastPiece = low;
  }
  function keep(key, bytes) {
    blocks.set(key, bytes);
    held += bytes.length;
    for (const [old, dropped] of blocks) {
      if (held <= CACHE_BYTES || old === key) break;
      blocks.delete(old);
      held -= dropped.length;
    }
  }
  // The Blobs are gone (iOS ended the process that held them): take the bytes from the
  // network this once, and open the store again for the next read.
  function rescue(index, error) {
    stats.error = String(error && error.message || error);
    reopen();
    let bytes;
    try {
      bytes = readSync(pieces[index][0]);
      if (bytes.length !== pieces[index][1]) throw new Error('piece ' + pieces[index][0] + ' ' + bytes.length + '/' + pieces[index][1]);
    } catch (failed) {
      // (The site keeps the old pieces for a while, package_web.py. An old piece that is on no
      // server any more: the page opens again, without them.)
      if (index >= COUNT) { try { localStorage.setItem(NO_LEND_KEY, PACK.id); } catch (_) {} }
      throw failed;
    }
    stats.rescued++;
    return bytes;
  }
  // A piece that has not come yet, read all the same (nobody asked for it ahead of time): the
  // engine cannot wait, so the whole piece is fetched here and now. It is stored afterwards.
  function fetchNow(index) {
    let last;
    for (let attempt = 0; attempt < 3; attempt++) {
      try {
        const bytes = readSync(pieces[index][0]);
        if (bytes.length !== pieces[index][1]) throw new Error('piece ' + pieces[index][0] + ' ' + bytes.length + '/' + pieces[index][1]);
        stats.fetched++;
        if (!foreign.has(index) && !urgent.has(index)) { urgent.add(index); setTimeout(goOn, 0); }
        return bytes;
      } catch (error) { last = error; }
    }
    try { localStorage.setItem(WHOLE_KEY, PACK.id); } catch (_) {}
    throw last;
  }
  let reopening = null;
  function reopen() {
    if (!reopening) reopening = openStored().then(fresh => {
      fresh.forEach((blob, i) => { if (blob && sources[i] && !(sources[i] instanceof Uint8Array)) sources[i] = blob; });
      stats.reopened++;
    }).catch(error => { stats.error = String(error && error.message || error); }).then(() => { reopening = null; });
    return reopening;
  }
  function block(index, number) {
    const key = index * 65536 + number;
    if (key === lastKey) return lastBlock;
    let bytes = blocks.get(key);
    if (bytes) {
      blocks.delete(key); // back in as the newest
      blocks.set(key, bytes);
    } else {
      const from = number * BLOCK, to = Math.min(pieces[index][1], from + BLOCK), began = performance.now();
      let whole = null;
      if (!sources[index]) whole = fetchNow(index);
      else {
        try { bytes = readBlob(sources[index], from, to); }
        catch (error) { whole = rescue(index, error); }
      }
      if (whole) {
        bytes = whole.slice(from, to);
        for (let i = 0; i * BLOCK < whole.length; i++) {
          if (i !== number && !blocks.has(index * 65536 + i)) keep(index * 65536 + i, whole.slice(i * BLOCK, (i + 1) * BLOCK));
        }
      }
      const ms = performance.now() - began;
      stats.blocks++;
      stats.ms += ms;
      stats.slowest = Math.max(stats.slowest, ms);
      keep(key, bytes);
    }
    lastKey = key;
    lastBlock = bytes;
    return bytes;
  }
  function read(position, out, offset, length) {
    length = Math.min(length, size - position);
    let got = 0;
    while (got < length) {
      const index = pieceAt(position + got), inside = position + got - starts[index], source = sources[index];
      // The engine reads a little past the file it wants (C's stdio fills its buffer). That
      // must not fetch the next piece: the read ends here, and a file that does go on asks again.
      if (!source && got) break;
      let bytes, from;
      if (source instanceof Uint8Array) { bytes = source; from = inside; }
      else { bytes = block(index, Math.floor(inside / BLOCK)); from = inside % BLOCK; }
      const count = Math.min(length - got, bytes.length - from);
      out.set(bytes.subarray(from, from + count), offset + got);
      got += count;
    }
    return Math.max(0, got);
  }
  /** Called by the engine's loader in place of copying the pack into its file system
   * (tools/package_web.py patches copy_to_fs): a file whose bytes come from the pieces. */
  function mount(FS, path) {
    if (stats.mode === 'closed' || !/(^|\/)index\.pck$/.test(path)) return false;
    const node = FS.create(path, 0o444);
    node.usedBytes = size; // what stat() and SEEK_END report
    node.stream_ops = Object.assign({}, node.stream_ops, {
      read(stream, buffer, offset, length, position) {
        if (position >= size) return 0;
        try { return read(position, buffer, offset, length); }
        catch (error) { lost(error); throw new FS.ErrnoError(29); }
      },
      write() { throw new FS.ErrnoError(63); },
      allocate() { throw new FS.ErrnoError(138); },
      mmap() { throw new FS.ErrnoError(43); },
    });
    return true;
  }
  // Neither the store nor the network answers: the game cannot go on. The pieces are
  // still on disk, so opening the page again brings it back.
  let told = false;
  function lost(error) {
    if (told) return;
    told = true;
    try { window.toonSession.error('game pack unreadable: ' + (error && error.message || error)); } catch (_) {}
    // Twice in one visit: this browser does not keep its promise, hold this build in memory.
    try {
      if (sessionStorage.getItem(MODE_KEY)) localStorage.setItem(MODE_KEY, PACK.id);
      sessionStorage.setItem(MODE_KEY, PACK.id);
    } catch (_) {}
    if (window.toonContextLost) window.toonContextLost();
  }
  // Back from the background: try the Blobs before the game needs them.
  function wake() {
    if (stats.mode !== 'disk' || document.visibilityState !== 'visible') return;
    try { readBlob(sources.find(source => source instanceof Blob), 0, 16); } catch (_) { reopen(); }
  }
  document.addEventListener('visibilitychange', wake);
  window.addEventListener('pageshow', wake);

  window.toonPack = {
    /** Bytes the start needs, and bytes in all, on this device. */
    size: firstBytes, total: allBytes,
    ensure, rest, stored, startable, has, want, mount, read,
    hold() { onlyWanted = true; },
    storable: async () => (await able()).store,
    /** For the session report: how the pack is held and what reading it costs. */
    status: () => Object.assign({}, stats, {ms: Math.round(stats.ms), slowest: Math.round(stats.slowest), heldBytes: stats.mode === 'memory' ? bytesOf(pieces.map((_, i) => i).filter(i => sources[i])) : held, missing: missingLater().length, lent: lent.size}),
  };
}());
