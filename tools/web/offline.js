/* Toon Tale offline play (installed web app).
 * - Registers sw.js and fills this build's cache in the background, and the game
 *   pack's store on disk (tools/web/pack_store.js), so the whole game (page, engine,
 *   every piece of the pack) opens without a network.
 * - Shows a small Thai status: download progress, ready, offline, syncing.
 * - Offers a new build ("มีเวอร์ชันใหม่ แตะเพื่ออัปเดต"); a waiting build is
 *   also applied by itself on the next launch, before the game starts.
 * - Asks for persistent storage and shows the iPhone "add to home screen" hint once.
 * window.TOON_OFFLINE = {build, files: [[path, bytes, contentNamed, core]], total}
 * is written into the page by tools/package_web.py (null for builds without sw.js). */
(function () {
  'use strict';
  const CONFIG = window.TOON_OFFLINE;
  const netFetch = window.fetch.bind(window);
  const CACHE = CONFIG ? 'toon-tale-' + CONFIG.build : '';
  const state = {phase: CONFIG ? 'idle' : 'unsupported', done: 0, total: 0, ready: false, online: navigator.onLine !== false,
    update: false, game: 'menu', paused: false, persisted: null, sync: '', error: '', shown: []};
  let queuedOffline = false;
  let pill, pillText, updateButton, hideTimer, resumeFill = null, abortFill = null, stopFollowing = null, registration = null;
  let hadController = false, applying = false, interacted = false, wasPending = false, quiet = false;

  function safe(fn, fallback) { try { return fn(); } catch (_) { return fallback; } }
  function el(tag, attrs, text) {
    const node = document.createElement(tag);
    for (const key of Object.keys(attrs || {})) node.setAttribute(key, attrs[key]);
    if (text) node.textContent = text;
    return node;
  }
  function ui() {
    if (pill || !document.body) return;
    pill = el('div', {id: 'toon-offline', role: 'status', 'aria-live': 'polite', hidden: ''});
    pillText = el('span');
    pill.appendChild(pillText);
    updateButton = el('button', {id: 'toon-update', type: 'button', hidden: ''}, 'มีเวอร์ชันใหม่ แตะเพื่ออัปเดต');
    updateButton.addEventListener('click', () => applyUpdate());
    document.body.append(pill, updateButton);
  }

  // ----- status line -------------------------------------------------------
  function cloud() {
    return safe(() => window.toonCloudStatus ? JSON.parse(window.toonCloudStatus()) : null, null);
  }
  function message() {
    const account = cloud();
    if (!state.online || (account && account.offline && account.pending)) {
      if (!state.ready && state.game !== 'playing' && CONFIG) return 'ออฟไลน์ – ยังโหลดเกมไม่ครบ ต่ออินเทอร์เน็ตเพื่อโหลดต่อ';
      return 'ออฟไลน์ – เซฟไว้ในเครื่อง จะซิงก์เมื่อออนไลน์';
    }
    if (state.sync) return state.sync;
    // (Not over the game: what single maps need goes on arriving while the hero plays.)
    if (state.phase === 'filling' && state.total && state.game !== 'playing') {
      return 'กำลังเตรียมเล่นออฟไลน์ ' + Math.min(99, Math.floor(state.done * 100 / state.total)) + '%';
    }
    if (state.ready) return READY_TEXT;
    return '';
  }
  let lastText = '';
  // While playing, "ready for offline" is told once a session: after that each cloud
  // save cleared a sync line, the ready line came back and covered the top of the game.
  const READY_TEXT = 'พร้อมเล่นออฟไลน์ ✓';
  let readyTold = false;
  function render() {
    ui();
    if (!pill) return;
    let text = message();
    if (state.game === 'playing' && text === READY_TEXT) {
      if (readyTold && lastText !== READY_TEXT) text = '';
      readyTold = true;
    }
    pill.dataset.state = !state.online ? 'offline' : state.ready ? 'ready' : state.phase;
    if (text !== lastText) {
      lastText = text;
      if (text) { state.shown.push(text); if (state.shown.length > 30) state.shown.shift(); }
      pillText.textContent = text;
      pill.hidden = !text;
      // While playing, a change is shown for a few seconds and then gets out of
      // the way; on the start screen the line stays.
      clearTimeout(hideTimer);
      if (text && state.game === 'playing') hideTimer = setTimeout(() => { pill.hidden = true; }, state.online ? 4000 : 8000);
    }
    updateButton.hidden = !state.update || applying;
  }
  function pollCloud() {
    const account = cloud();
    if (!account) return;
    const pending = !!(account.user && account.pending && !account.conflict);
    // The sync lines are news only after the game was offline (saves queued); the
    // routine upload of every autosave goes by without a word.
    if (!state.online || account.offline) queuedOffline = true;
    if (pending && state.online && account.syncing && queuedOffline) state.sync = 'กำลังซิงก์เซฟ…';
    else if (!pending && wasPending && state.online && queuedOffline) {
      queuedOffline = false;
      state.sync = 'ซิงก์เซฟแล้ว ✓';
      setTimeout(() => { if (state.sync === 'ซิงก์เซฟแล้ว ✓') { state.sync = ''; render(); } }, 4000);
    } else if (state.sync === 'กำลังซิงก์เซฟ…' && !account.syncing) state.sync = '';
    wasPending = pending;
    render();
  }

  // ----- background fill ---------------------------------------------------
  function sleep(ms) { return new Promise(resolve => setTimeout(resolve, ms)); }
  function waitOnline() {
    return state.online ? Promise.resolve() : new Promise(resolve => window.addEventListener('online', resolve, {once: true}));
  }
  function waitResume() {
    return state.paused ? new Promise(resolve => { resumeFill = resolve; }) : Promise.resolve();
  }
  async function download(cache, path, size) {
    const controller = new AbortController();
    abortFill = () => controller.abort();
    try {
      const response = await netFetch(path, {cache: 'reload', credentials: 'same-origin', signal: controller.signal, headers: {'X-Toon-Precache': '1'}});
      if (!response.ok || !response.body) throw new Error('HTTP ' + response.status);
      const base = state.done;
      let count = 0;
      const counted = response.body.pipeThrough(new TransformStream({
        transform(chunk, out) { count += chunk.byteLength; state.done = base + Math.min(count, size || count); render(); out.enqueue(chunk); },
        flush() { if (size && count !== size) throw new Error('ไฟล์ไม่ครบ'); },
      }));
      const headers = new Headers();
      const type = response.headers.get('content-type');
      if (type) headers.set('content-type', type);
      await cache.put(path, new Response(counted, {status: 200, headers}));
      state.done = base + (size || count);
    } finally { abortFill = null; }
  }
  async function swBuild(worker) {
    if (!worker) return '';
    return new Promise(resolve => {
      const channel = new MessageChannel();
      const timer = setTimeout(() => resolve(''), 3000);
      channel.port1.onmessage = event => { clearTimeout(timer); resolve(event.data && event.data.build || ''); };
      worker.postMessage({type: 'BUILD'}, [channel.port2]);
    });
  }
  async function fill() {
    const ready = await navigator.serviceWorker.ready;
    if (await swBuild(ready.active) !== CONFIG.build) { state.phase = 'other-build'; render(); return; }
    const cache = await caches.open(CACHE);
    const pack = window.toonPack;
    let packed = 0;
    // Where the pack cannot be stored (a private window) the game needs the network.
    const keeps = !pack || await pack.storable();
    state.total = CONFIG.total + (pack ? pack.total : 0);
    async function scan() {
      const missing = [];
      let done = 0;
      for (const [path, size] of CONFIG.files) {
        if (await cache.match(path)) done += size; else missing.push([path, size]);
      }
      state.done = done + packed;
      return missing;
    }
    for (;;) {
      const missing = await scan();
      if (!missing.length) break;
      state.phase = 'filling';
      render();
      for (const [path, size] of missing) {
        if (state.update) { state.phase = 'update'; render(); return; }
        if (state.paused) {
          // The game is downloading these files itself and the worker copies
          // them into the cache as they arrive: follow that, then look again.
          const timer = setInterval(() => { scan().then(render, () => {}); }, 1500);
          await waitResume();
          clearInterval(timer);
          break;
        }
        await waitOnline();
        if (await cache.match(path)) { state.done += size; continue; }
        for (let attempt = 0; ; attempt++) {
          try { await download(cache, path, size); break; }
          catch (error) {
            state.error = String(error && error.message || error);
            if (state.paused || state.update) break;
            await sleep(Math.min(30000, 2000 * 2 ** attempt));
            await waitOnline();
          }
        }
        render();
      }
    }
    if (!keeps) { state.phase = 'unsupported'; render(); return; }
    // The pack comes after the small files. The start button joins this same download, so
    // it is not paused while the game loads.
    while (pack && !(await pack.stored())) {
      state.phase = 'filling';
      const files = state.done - packed;
      try {
        await waitOnline();
        const follow = bytes => { packed = bytes; state.done = files + bytes; render(); };
        await pack.ensure(follow);
        // Then what the start does not need (pack_store.js tries again by itself).
        await Promise.race([pack.rest(follow), new Promise(resolve => { stopFollowing = resolve; })]);
      } catch (error) {
        state.error = String(error && error.message || error);
        await sleep(5000);
      }
      if (state.update) { state.phase = 'update'; render(); return; }
    }
    state.phase = 'ready';
    state.ready = true;
    render();
  }
  function pauseFill() {
    state.paused = true;
    if (abortFill) abortFill();
  }
  function resume() {
    state.paused = false;
    if (resumeFill) { const go = resumeFill; resumeFill = null; go(); }
  }

  // ----- updates -----------------------------------------------------------
  function watch(worker) {
    if (!worker) return;
    const check = () => {
      if (worker.state === 'installed' && registration && registration.waiting === worker && hadController) offerUpdate();
    };
    worker.addEventListener('statechange', check);
    check();
  }
  async function offerUpdate() {
    const waiting = registration && registration.waiting;
    if (waiting && !quiet && await swBuild(waiting) === CONFIG.build) {
      // The page already is that build (it came from the network): the new worker
      // takes over without a reload or an offer.
      quiet = true;
      waiting.postMessage({type: 'SKIP_WAITING'});
      return;
    }
    if (quiet) return;
    state.update = true;
    if (stopFollowing) stopFollowing();
    if (window.toonPack) window.toonPack.hold();
    pauseFill();
    // Nothing is running yet (the start button was not tapped): take the new
    // build straight away instead of opening an old one.
    if (state.game === 'menu' && !interacted) { applyUpdate(); return; }
    render();
  }
  // Opens the page again, whatever it takes. A reload that waits for the service worker can
  // hang before it begins (seen once: eight minutes, the old game playing on under it). It is
  // asked for again after 6 s, then the page's own address is opened instead, then the same
  // without the service worker (the next page installs it again; the files it keeps stay).
  // False when the page is still here after all that; the last attempt is left to go on.
  let leaving = null;
  function leave() {
    const open = () => {
      // The next page goes back to the game as after a reload (session.js, readdressed).
      try { sessionStorage.setItem('toon_readdressed', String(Date.now())); } catch (_) {}
      location.replace(location.href.split('#')[0]);
    };
    return leaving = leaving || (async () => {
      location.reload();
      await sleep(6000); // the worker itself answers after 4 s at the latest (NAV_TIMEOUT)
      location.reload();
      await sleep(6000);
      open();
      await sleep(6000);
      if (navigator.onLine !== false && registration) { try { await Promise.race([registration.unregister(), sleep(2000)]); } catch (_) {} }
      open();
      await sleep(10000);
      leaving = null;
      return false;
    })();
  }
  async function applyUpdate() {
    if (applying) return;
    const waiting = registration && registration.waiting;
    if (!waiting) { leave(); return; }
    applying = true;
    render();
    if (state.game !== 'menu') {
      // The game saves and leaves its place, the new build goes on from there (session.js,
      // `fell`); give it and the save queue a moment. (It used to be told by a "blur" of the
      // window, which the engine's web build does not hand on: up to ten seconds were lost.)
      try { if (window.toonLeaving) window.toonLeaving(); } catch (_) {}
      await sleep(1200);
      if (window.toonAccountsSettle) { try { await Promise.race([window.toonAccountsSettle(), sleep(3000)]); } catch (_) {} }
    }
    waiting.postMessage({type: 'SKIP_WAITING'});
    await sleep(4000); // in case controllerchange never arrives
    await leave();
    // Still the old page: the offer comes back, for another try.
    applying = false;
    render();
  }
  async function checkForUpdate() {
    if (!registration) return false;
    try { await registration.update(); } catch (_) {}
    return !!(registration.installing || registration.waiting);
  }

  // ----- storage -----------------------------------------------------------
  async function persist() {
    if (!navigator.storage || !navigator.storage.persist) return;
    try {
      state.persisted = await navigator.storage.persisted();
      if (!state.persisted) state.persisted = await navigator.storage.persist();
    } catch (_) {}
  }

  // ----- install hints -----------------------------------------------------
  function standalone() {
    return navigator.standalone === true || safe(() => matchMedia('(display-mode: standalone)').matches || matchMedia('(display-mode: fullscreen)').matches, false);
  }
  function iosHint() {
    const ua = navigator.userAgent || '';
    const ios = /iPhone|iPad|iPod/.test(ua) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
    const help = document.querySelector('#help .foot');
    if (!ios || standalone() || !help) return;
    // In the start page's help, not over its picture; the line under the start button points here.
    const hint = el('div', {id: 'toon-install-hint', role: 'note'});
    hint.append(el('b', {}, 'เล่นเต็มจอ และเล่นได้แม้ไม่มีเน็ต'),
      el('span', {}, 'แตะปุ่มแชร์ของ Safari (สี่เหลี่ยมมีลูกศรขึ้น) แล้วเลือก “เพิ่มไปยังหน้าจอโฮม”'),
      // iOS keeps a home-screen app's files, login and saves apart from Safari's.
      el('span', {}, 'จากนั้นเปิดเกมจากไอคอนตอนยังมีเน็ต ล็อกอิน แล้วเปิดค้างไว้จนขึ้น “พร้อมเล่นออฟไลน์ ✓”'));
    help.before(hint);
  }
  let installPrompt = null;
  window.addEventListener('beforeinstallprompt', event => {
    event.preventDefault();
    installPrompt = event;
    const card = document.querySelector('#loader .progress');
    if (!card || document.getElementById('toon-install')) return;
    const button = el('button', {id: 'toon-install', type: 'button'}, 'ติดตั้งลงเครื่อง (เล่นออฟไลน์ได้)');
    button.addEventListener('click', async () => {
      if (!installPrompt) return;
      installPrompt.prompt();
      try { await installPrompt.userChoice; } catch (_) {}
      installPrompt = null;
      button.remove();
    });
    card.appendChild(button);
  });

  // ----- start -------------------------------------------------------------
  function setOnline(online) {
    state.online = online;
    if (!online) queuedOffline = true;
    render();
  }
  window.addEventListener('online', () => setOnline(true));
  window.addEventListener('offline', () => setOnline(false));
  ['pointerdown', 'keydown'].forEach(name => document.addEventListener(name, () => { interacted = true; }, {capture: true, passive: true, once: true}));

  async function boot() {
    render();
    iosHint();
    setInterval(pollCloud, 1500);
    if (!CONFIG || !('serviceWorker' in navigator) || !window.isSecureContext || !('caches' in window)) { render(); return; }
    hadController = !!navigator.serviceWorker.controller;
    navigator.serviceWorker.addEventListener('controllerchange', () => {
      // First install: the worker only took control; that is not an update.
      if (!hadController) { hadController = true; return; }
      // The page's own build took over quietly (offerUpdate): fill its cache now.
      if (quiet) { quiet = false; fill().catch(() => {}); return; }
      if (applying || state.game === 'menu') leave();
      else { state.update = true; render(); }
    });
    try {
      registration = await navigator.serviceWorker.register('sw.js', {scope: './', updateViaCache: 'none'});
    } catch (error) { state.phase = 'unsupported'; state.error = String(error); render(); return; }
    registration.addEventListener('updatefound', () => watch(registration.installing));
    if (registration.waiting && hadController) offerUpdate();
    watch(registration.installing);
    persist();
    // A home-screen app can stay open for days: look for a new build now and then.
    setInterval(() => { if (state.online && !state.update) checkForUpdate(); }, 30 * 60 * 1000);
    document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'visible' && state.online && !state.update) checkForUpdate(); });
    try { await fill(); }
    catch (error) { state.phase = 'error'; state.error = String(error && error.message || error); render(); }
  }

  window.toonOffline = {
    status: () => JSON.stringify(Object.assign({}, state, {build: CONFIG ? CONFIG.build : '', text: message()})),
    gameLoading() { state.game = 'loading'; interacted = true; pauseFill(); persist(); render(); },
    gameStarted() { state.game = 'playing'; lastText = null; if (!state.update) resume(); render(); },
    gameStopped() { state.game = 'menu'; if (!state.update) resume(); render(); },
    checkForUpdate,
    applyUpdate,
    leave,
  };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot, {once: true});
  else boot();
}());
