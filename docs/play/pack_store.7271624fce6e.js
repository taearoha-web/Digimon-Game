/* Toon Tale's game pack (index.pck, about 160 MB), kept on disk instead of in memory.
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
 * window.TOON_PACK = {id, size, pieces: [[file, bytes], ...]} is written into the page by
 * tools/package_web.py; the pieces, in order, are the bytes of index.pck. */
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
  const nativeFetch = window.fetch.bind(window);
  const pieces = PACK.pieces;
  const starts = [];
  pieces.reduce((at, piece) => { starts.push(at); return at + piece[1]; }, 0);
  // One per piece: a Blob (on disk) or a Uint8Array (in memory).
  let sources = new Array(pieces.length).fill(null);
  const stats = {mode: 'closed', downloaded: 0, blocks: 0, ms: 0, slowest: 0, rescued: 0, reopened: 0, error: ''};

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
    for (const listener of listeners) listener(done, PACK.size);
  }
  async function download(piece) {
    let last;
    for (let attempt = 0; attempt < ATTEMPTS; attempt++) {
      let count = 0;
      try {
        // Not kept in the browser's HTTP cache as well: the store is the one copy on disk.
        const response = await nativeFetch(piece[0], {cache: 'no-store', credentials: 'same-origin'});
        if (!response.ok || !response.body) throw new Error('HTTP ' + response.status);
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
        if (attempt + 1 < ATTEMPTS) await sleep(1000 * 2 ** attempt);
      }
    }
    throw last;
  }
  // Pieces of older builds go when no other tab is playing from them.
  let releaseLock = null;
  async function clean(keys) {
    const current = new Set(pieces.map(piece => piece[0]));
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
  async function toMemory(source) {
    return source instanceof Uint8Array ? source : new Uint8Array(await source.arrayBuffer());
  }
  async function fill() {
    const can = await able();
    if (can.store) {
      try {
        await clean(await transact('readonly', store => store.getAllKeys()));
        sources = await openStored();
      } catch (error) { stats.error = String(error && error.message || error); can.store = can.page = false; }
    }
    done = 0;
    progress(sources.reduce((sum, source, i) => sum + (source ? pieces[i][1] : 0), 0));
    const queue = [];
    sources.forEach((source, i) => { if (!source) queue.push(i); });
    async function worker() {
      while (queue.length) {
        const i = queue.shift();
        try {
          let blob = await download(pieces[i]);
          if (can.store) {
            try {
              await transact('readwrite', store => store.put(blob, pieces[i][0]));
              // The stored copy is the one on disk; the downloaded one can go.
              blob = await transact('readonly', store => store.get(pieces[i][0]));
            } catch (error) { stats.error = String(error && error.message || error); can.store = can.page = false; }
          }
          sources[i] = can.page ? blob : await toMemory(blob);
        } catch (error) { queue.length = 0; throw error; }
      }
    }
    await Promise.all(Array.from({length: PARALLEL}, worker));
    if (!can.page) for (let i = 0; i < sources.length; i++) sources[i] = await toMemory(sources[i]);
    stats.mode = can.page ? 'disk' : 'memory';
  }
  /** Every piece at hand: downloads what is missing. Calls share one run; a failed run
   * can be started again and goes on from the pieces that arrived. */
  function ensure(listener) {
    if (listener) { listeners.add(listener); listener(done, PACK.size); }
    if (!filling) filling = fill().catch(error => { filling = null; throw error; });
    const drop = () => { listeners.delete(listener); };
    filling.then(drop, drop);
    return filling;
  }
  /** Whether the whole pack of this build is on this device (so it opens without a network). */
  async function stored() {
    if (!(await able()).store) return false;
    try {
      const keys = new Set(await transact('readonly', store => store.getAllKeys()));
      return pieces.every(piece => keys.has(piece[0]));
    } catch (_) { return false; }
  }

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
    const bytes = readSync(pieces[index][0]);
    if (bytes.length !== pieces[index][1]) throw new Error('piece ' + pieces[index][0] + ' ' + bytes.length + '/' + pieces[index][1]);
    stats.rescued++;
    return bytes;
  }
  let reopening = null;
  function reopen() {
    if (!reopening) reopening = openStored().then(fresh => {
      fresh.forEach((blob, i) => { if (blob && !(sources[i] instanceof Uint8Array)) sources[i] = blob; });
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
      try { bytes = readBlob(sources[index], from, to); }
      catch (error) {
        const whole = rescue(index, error);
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
    length = Math.min(length, PACK.size - position);
    let got = 0;
    while (got < length) {
      const index = pieceAt(position + got), inside = position + got - starts[index], source = sources[index];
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
    node.usedBytes = PACK.size; // what stat() and SEEK_END report
    node.stream_ops = Object.assign({}, node.stream_ops, {
      read(stream, buffer, offset, length, position) {
        if (position >= PACK.size) return 0;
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
    try { readBlob(sources[0], 0, 16); } catch (_) { reopen(); }
  }
  document.addEventListener('visibilitychange', wake);
  window.addEventListener('pageshow', wake);

  window.toonPack = {
    size: PACK.size,
    ensure, stored, mount, read,
    storable: async () => (await able()).store,
    /** For the session report: how the pack is held and what reading it costs. */
    status: () => Object.assign({}, stats, {ms: Math.round(stats.ms), slowest: Math.round(stats.slowest), heldBytes: stats.mode === 'memory' ? PACK.size : held}),
  };
}());
