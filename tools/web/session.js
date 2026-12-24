/* Small, local-only session record. Never stores accounts, inventory or saves. */
(function () {
  'use strict';
  const KEY = 'toon_session_v1', PREVIOUS = KEY + '_previous';
  const MAX_SAMPLES = 60, MAX_EVENTS = 24, MAX_BYTES = 24000;
  let current = null, timer = null, heap = () => null, metrics = {}, wake = null;
  let wakePending = false, reportOpen = false, metricsAt = 0, pendingError = null;
  let previousFrame = null, raf = null, lastWasm = null;
  let frames = {count: 0, over50: 0, over100: 0, maxMs: 0};
  function read(key) {
    try {
      const raw = localStorage.getItem(key);
      if (!raw || raw.length > MAX_BYTES) return null;
      const data = JSON.parse(raw);
      return data.schema === 1 && Array.isArray(data.samples) && Array.isArray(data.events) ? data : null;
    } catch (_) { return null; }
  }
  // The game's own refresh (window.toonRefresh below): the mark of the page before this one,
  // taken once. A page iOS closes while it loads finds none and opens at the start screen.
  const REFRESH_KEY = 'toon_self_refresh_v1', REFRESH_TEST = 'toon_self_refresh_test', REFRESH_LIFE_MS = 120000;
  const back = (() => {
    try {
      const mark = JSON.parse(sessionStorage.getItem(REFRESH_KEY));
      sessionStorage.removeItem(REFRESH_KEY);
      const age = mark ? Date.now() - mark.at : -1;
      return mark && typeof mark.id === 'string' && age >= 0 && age < REFRESH_LIFE_MS ? mark : null;
    } catch (_) { return null; }
  })();
  let refresh = 'idle';
  const interrupted = read(KEY);
  // --- Back after the page was closed under the player (SelfRefresh in the game) -----------
  // iOS closes a page without a word, takes its graphics, or drops it while the phone is
  // locked; a new version, a stopped engine and the player's own reload end one too. While a
  // hero plays, the game leaves here where it is (toonRefresh.keep: place, map, party, never
  // a save). The page that opens next goes straight on from there, as after a refresh:
  // without the start button, the account screen and the title.
  const KEPT_KEY = 'toon_kept_v1', COMEBACK_KEY = 'toon_comeback_v1';
  // Opened again this long after: a page that is loaded again in its own tab, or a new one
  // (the home-screen icon). A page closed by hand and opened anew starts at its start screen.
  const RELOADED_LIFE_MS = 12 * 3600000, OPENED_LIFE_MS = 30 * 60000;
  // A page that came back and was closed within this time is not brought back again: whatever
  // closed it may still be there, and the start screen is always the way out.
  const SHORT_LIFE_MS = 90000;
  // The page before opened this one by its address, because its own reload did not come
  // (offline.js, leave): the same as a reload.
  const readdressed = (() => {
    try {
      const at = Number(sessionStorage.getItem('toon_readdressed')) || 0; sessionStorage.removeItem('toon_readdressed');
      return at > 0 && Math.abs(Date.now() - at) < 120000;
    } catch (_) { return false; }
  })();
  const fell = (() => {
    try {
      const before = Number(localStorage.getItem(COMEBACK_KEY)) || 0;
      if (back) { localStorage.setItem(COMEBACK_KEY, String(Date.now())); return null; }
      const kept = JSON.parse(localStorage.getItem(KEPT_KEY));
      if (!kept || typeof kept.note !== 'string' || !Number.isFinite(kept.at)) return null;
      const seen = Math.max(kept.at, interrupted ? interrupted.lastSeenAt : 0), age = Date.now() - seen;
      const type = window.performance?.getEntriesByType?.('navigation')?.[0]?.type;
      const again = document.wasDiscarded === true || type === 'reload' || type === 'back_forward' || readdressed;
      if (!(age >= 0 && age < (again ? RELOADED_LIFE_MS : OPENED_LIFE_MS))) return null;
      if (!again && !(interrupted && ['running', 'hidden'].includes(interrupted.status))) return null;
      if (before && seen - before < SHORT_LIFE_MS) return null;
      localStorage.setItem(COMEBACK_KEY, String(Date.now()));
      return { id: 'fell', fell: true, note: kept.note, full: kept.full === true, awaySeconds: Math.round(age / 1000) };
    } catch (_) { return null; }
  })();
  // The game saves at once and leaves its place (Game.page_leaving): called as the page is
  // hidden or closed, when its own loop does not run any more.
  function gameLeaving() {
    if (refresh !== 'idle' && refresh !== 'failed') return; // it has just saved, and reads that back
    // A stopped engine is asked nothing more: its last save and its last place belong together.
    if (!current || stopped || faultAt > aliveAt) return;
    try { if (window.toonLeaving) window.toonLeaving(); } catch (_) {}
    try { if (window.toonAccountsLeaving) window.toonAccountsLeaving(); } catch (_) {}
  }
  // The engine's loop has stopped for good (out of memory, a fault inside the engine): the
  // picture stands still and nothing in the game can say so. Its sample every five seconds
  // is the sign of life; frames of the page are counted, and each adds a second at most, so
  // that a page that was itself held up or hidden, a computer that slept with the page on
  // show or a clock put forward is not mistaken for it.
  const SILENT_MS = 25000, SILENT_AFTER_FAULT_MS = 9000, SILENT_FRAMES = 60;
  let quietFrames = 0, quietMs = 0, quietAt = 0, aliveAt = 0, faultAt = 0, stopped = false;
  // Hidden, or a panel of the page over the game: its loop rests, and that is no silence.
  function engineRests() { quietFrames = quietMs = quietAt = 0; if (aliveAt) aliveAt = Date.now(); }
  function watchEngine() {
    if (stopped || !aliveAt || (refresh !== 'idle' && refresh !== 'failed')) { quietFrames = quietMs = quietAt = 0; return; }
    quietFrames++;
    const now = Date.now();
    if (quietAt) quietMs += Math.min(1000, Math.max(0, now - quietAt));
    quietAt = now;
    if (quietFrames < SILENT_FRAMES || quietMs < (faultAt > aliveAt ? SILENT_AFTER_FAULT_MS : SILENT_MS)) return;
    stopped = true;
    event('engine_stopped'); snapshot();
    if (window.toonEngineStopped) window.toonEngineStopped();
  }
  // A page the game refreshed itself was not interrupted, unless the next one never came up.
  let previous = interrupted && (['running', 'hidden', 'page_hidden'].includes(interrupted.status) || (interrupted.status === 'refreshed' && !back)) ? interrupted : read(PREVIOUS);
  const over = () => !current || current.status === 'ended' || current.status === 'refreshed';
  function persist() {
    if (!current) return;
    try {
      let raw = JSON.stringify(current);
      while (raw.length > MAX_BYTES && current.samples.length > 1) {
        current.samples.shift(); raw = JSON.stringify(current);
      }
      if (raw.length <= MAX_BYTES) localStorage.setItem(KEY, raw);
    } catch (_) { /* Storage restrictions must never stop gameplay. */ }
  }
  function event(type, details = {}) {
    if (!current) return;
    const item = { seconds: Math.round((Date.now() - current.startedAt) / 1000), type, ...details };
    current.events.push(item);
    if (current.events.length > MAX_EVENTS) current.events.shift();
    return item;
  }
  // The game pack on disk (tools/web/pack_store.js): how it is read, and what it holds.
  function packFacts() {
    try {
      const s = window.toonPack.status(), n = value => Number.isFinite(value) ? value : 0;
      // One short text, a sample each: the record has a fixed size.
      return { pack: `${/^[a-z]{1,12}$/.test(s.mode) ? s.mode : '?'} blocks=${n(s.blocks)} ms=${n(s.ms)} slowest=${n(s.slowest)} rescued=${n(s.rescued)} reopened=${n(s.reopened)} held=${(n(s.heldBytes) / 1048576).toFixed(1)}M` };
    } catch (_) { return {}; }
  }
  function snapshot() {
    if (!current) return;
    let wasmBytes = null;
    try { const n = heap(); if (Number.isFinite(n) && n > 0) wasmBytes = n; } catch (_) {}
    // The game's memory only grows (an iPhone report closed soon after 166 -> 199 MB):
    // each step is kept as an event with what the game was doing.
    if (wasmBytes !== null && lastWasm !== null && wasmBytes > lastWasm)
      event('wasm_grow', { fromMB: Math.round(lastWasm / 1048576), toMB: Math.round(wasmBytes / 1048576), ...(metrics.zone ? { zone: metrics.zone } : {}) });
    if (wasmBytes !== null) lastWasm = wasmBytes;
    const canvas = document.getElementById('canvas');
    current.samples.push({ seconds: Math.round((Date.now() - current.startedAt) / 1000),
      visibility: document.visibilityState, wasmBytes, width: canvas.width, height: canvas.height, ...metrics,
      metricsAgeSeconds: metricsAt ? Math.round((Date.now() - metricsAt) / 1000) : null,
      frameCount: frames.count, framesOver50: frames.over50, framesOver100: frames.over100,
      maxFrameMs: Math.round(frames.maxMs), ...packFacts() });
    frames = {count: 0, over50: 0, over100: 0, maxMs: 0};
    if (current.samples.length > MAX_SAMPLES) current.samples.shift();
    current.lastSeenAt = Date.now();
    persist();
  }
  // Store a fixed category, never error text that could contain credentials or save data.
  function errorCategory(value) {
    const message = String(value || '');
    if (/out of memory|cannot enlarge memory|allocation failed/i.test(message)) return 'memory_allocation_error';
    if (/memory access out of bounds/i.test(message)) return 'wasm_bounds_error';
    if (/unreachable|runtimeerror|abort\(/i.test(message)) return 'runtime_abort';
    if (/^\s*WARNING:/i.test(message)) return 'engine_warning';
    if (/^\s*(?:USER )?SCRIPT ERROR:/i.test(message)) return 'script_error';
    // Release builds prefix a script's own runtime faults with "USER ERROR:".
    if (/^\s*USER ERROR:/i.test(message)) return 'script_runtime_error';
    if (/^\s*ERROR:/i.test(message)) return 'engine_error';
    return 'runtime_error';
  }
  // Keep only fixed issue codes and engine/project source locations. Never
  // store raw messages, identifiers, URLs, query strings, stacks or save data.
  function safeIssue(message) {
    for (const [pattern, code] of [
      [/Lambda capture .{0,20} was freed/i, 'freed_capture'],
      [/previously freed|freed instance/i, 'freed_instance'],
      [/!is_inside_tree|outside.*scene tree/i, 'outside_tree'],
      [/null instance|Parameter .{0,40} is null/i, 'null_instance'],
      [/invalid (?:access|assignment).*?(?:index|key|property)/i, 'invalid_property'],
      [/invalid call|nonexistent function/i, 'invalid_call'],
      [/shader.*(?:error|failed)|failed.*shader/i, 'shader_error'],
      [/WebGL|GL_INVALID|Framebuffer/i, 'graphics_error'],
    ]) if (pattern.test(message)) return code;
    return null;
  }
  function safeLocation(message) {
    const path = message.match(/res:\/\/((?:characters|combat|data|monsters|scenes|systems|ui|vfx|world)\/[a-z0-9_\/]{1,120}\.gd):([0-9]{1,6})/i);
    if (path) return {file: 'res://' + path[1], line: Number(path[2])};
    const native = message.match(/\(((?:scene|servers|core|drivers|platform|modules|main)\/[a-z0-9_\/]{1,160}\.(?:cpp|h)):([0-9]{1,6})\)/i);
    return native ? {file: native[1], line: Number(native[2])} : {};
  }
  // Engine function that reported the fault ("at: get_path (scene/main/node.cpp:835)"):
  // a fixed identifier of the engine, never a message, node name or save value.
  function safeFunction(message) {
    const m = message.match(/^\s*at:\s+([A-Za-z_][A-Za-z0-9_:~]{0,60})\s*\(/);
    return m ? m[1] : null;
  }
  function recordError(value) {
    if (!current) return;
    const message = String(value || '').slice(0, 4096), location = safeLocation(message);
    // Godot prints a fault and its "at:" location as separate callbacks.
    if (/^\s*at:/.test(message) && pendingError && Date.now() - pendingError.at <= 2000) {
      Object.assign(pendingError.item, location);
      const fn = safeFunction(message);
      if (fn) pendingError.item.fn = fn;
      persist(); return;
    }
    // A GDScript backtrace line ("[0] func _x (res://combat/a.gd:12)") names the game
    // code that triggered the fault. Keep only the first one: file and line.
    if (/^\s*(?:GDScript backtrace.*|\[\d+\]\s+.*)$/.test(message) && pendingError && Date.now() - pendingError.at <= 2000) {
      if (!pendingError.item.script && location.file && location.file.startsWith('res://')) {
        pendingError.item.script = {file: location.file, line: location.line}; persist();
      }
      return;
    }
    const category = errorCategory(message), issue = safeIssue(message);
    if (['memory_allocation_error', 'wasm_bounds_error', 'runtime_abort'].includes(category)) faultAt = Date.now();
    // A shader that failed to compile is named in the engine's own message (the shader's
    // name and the GLSL line): keep the first few such lines, nothing else.
    if ((issue === 'shader_error' || issue === 'graphics_error') && current) {
      const line = message.replace(/\s+/g, ' ').replace(/[^\x20-\x7E]/g, '?').slice(0, 220);
      current.graphicsErrors = current.graphicsErrors || [];
      if (current.graphicsErrors.length < 8 && !current.graphicsErrors.includes(line)) current.graphicsErrors.push(line);
    }
    if (category === 'engine_warning') current.warningCount = (current.warningCount || 0) + 1;
    else { current.lastErrorCategory = category; current.errorCount = (current.errorCount || 0) + 1; }
    const last = current.events.at(-1);
    let item;
    if (last && last.type === category && (last.issue || null) === issue &&
        (last.file || null) === (location.file || null) && last.seconds === Math.round((Date.now() - current.startedAt) / 1000)) {
      item = last; item.count = (item.count || 1) + 1;
    } else item = event(category, {...(issue ? {issue} : {}), ...location});
    pendingError = {item, at: Date.now()};
    persist();
  }
  function frame(timestamp) {
    if (over()) return;
    if (document.visibilityState === 'visible' && !reportOpen &&
        !(typeof window.toonCloudModalOpen === 'function' && window.toonCloudModalOpen())) {
      watchEngine();
      if (previousFrame !== null) {
        const delta = timestamp - previousFrame;
        if (Number.isFinite(delta) && delta >= 0) {
          frames.count++; frames.maxMs = Math.max(frames.maxMs, delta);
          if (delta > 50) frames.over50++;
          if (delta > 100) frames.over100++;
        }
      }
      previousFrame = timestamp;
    } else { previousFrame = null; engineRests(); }
    raf = window.requestAnimationFrame(frame);
  }
  async function keepAwake() {
    if (!current || current.status !== 'running' || document.visibilityState !== 'visible' || wake || wakePending || !navigator.wakeLock) return;
    wakePending = true;
    try {
      const requested = await navigator.wakeLock.request('screen');
      if (document.visibilityState !== 'visible' || current.status !== 'running') { await requested.release(); return; }
      wake = requested;
      wake.addEventListener('release', () => { if (wake === requested) wake = null; });
    } catch (_) { /* Optional: battery policy and older iOS may deny a wake lock. */ }
    finally { wakePending = false; }
  }
  function releaseWake() {
    if (wake) { const held = wake; wake = null; held.release().catch(() => {}); }
  }
  // Pasted reports get cut short by chat apps, so the facts that explain an
  // interruption come first: how it ended, its errors, and its last minutes.
  const mb = (bytes) => Number.isFinite(bytes) ? Math.round(bytes / 1048576) + 'M' : '-';
  // The device's WebGL limits and renderer name (a flat 3D world on one phone and not
  // another is often a limit the scene shader runs into there).
  function webglFacts() {
    try {
      const probe = document.createElement('canvas');
      const gl = probe.getContext('webgl2');
      if (!gl) return { webgl2: false };
      const info = gl.getExtension('WEBGL_debug_renderer_info');
      const facts = { webgl2: true,
        renderer: String(info ? gl.getParameter(info.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER)).slice(0, 80),
        maxTextureSize: gl.getParameter(gl.MAX_TEXTURE_SIZE), maxTextureUnits: gl.getParameter(gl.MAX_TEXTURE_IMAGE_UNITS),
        maxVertexTextureUnits: gl.getParameter(gl.MAX_VERTEX_TEXTURE_IMAGE_UNITS),
        maxVaryings: gl.getParameter(gl.MAX_VARYING_VECTORS), maxVertexUniforms: gl.getParameter(gl.MAX_VERTEX_UNIFORM_VECTORS),
        maxFragmentUniforms: gl.getParameter(gl.MAX_FRAGMENT_UNIFORM_VECTORS), maxUniformBlockSize: gl.getParameter(gl.MAX_UNIFORM_BLOCK_SIZE),
        maxSamples: gl.getParameter(gl.MAX_SAMPLES), maxRenderbufferSize: gl.getParameter(gl.MAX_RENDERBUFFER_SIZE),
        floatColorBuffer: !!gl.getExtension('EXT_color_buffer_float'), floatLinear: !!gl.getExtension('OES_texture_float_linear') };
      const lose = gl.getExtension('WEBGL_lose_context');
      if (lose) lose.loseContext();
      return facts;
    } catch (_) { return { webgl2: null }; }
  }
  function summary(record) {
    if (!record) return null;
    const last = record.samples.at(-1), first = record.samples[0];
    return { version: record.version, ios: record.ios, standalone: record.standalone, status: record.status,
      refreshed: record.refreshed || null, webgl: record.webgl || null, graphicsErrors: record.graphicsErrors || [],
      seconds: Math.round((record.lastSeenAt - record.startedAt) / 1000),
      errorCount: record.errorCount || 0, warningCount: record.warningCount || 0, lastErrorCategory: record.lastErrorCategory || null,
      contextLost: record.contextLost === true, events: record.events,
      firstSample: first || null, lastSamples: record.samples.slice(-5),
      // One short line per sample: the whole session's trend in a few hundred bytes.
      timeline: record.samples.map(s => `${s.seconds}s wasm=${mb(s.wasmBytes)} video=${mb(s.videoBytes)} obj=${s.objects ?? '-'} nodes=${s.nodes ?? '-'} fps=${s.fps ?? '-'} maxMs=${s.maxFrameMs ?? '-'} p=${s.pressure ?? '-'} ${s.flatScreens || s.starvedFrames ? 'flat=' + (s.flatScreens ?? 0) + ' starved=' + (s.starvedFrames ?? 0) + ' fb=' + (s.renderFallback ?? 0) + ' ' : ''}${s.camOwn === 0 ? 'cam=foreign ' : ''}${s.hot ? 'hot ' : ''}${s.paused ? 'paused ' : ''}${s.heroDead ? 'dead ' : ''}${s.screenOpen ? 'screen ' : ''}${s.audioStallSeconds > 1 ? 'nosound ' : ''}${s.visibility === 'visible' ? '' : s.visibility + ' '}${s.zone || ''}`),
      pressureRaises: last ? (last.pressureRaises ?? null) : null,
      growth: first && last && last !== first ? { seconds: last.seconds - first.seconds, wasmBytes: (last.wasmBytes || 0) - (first.wasmBytes || 0),
        videoBytes: (last.videoBytes || 0) - (first.videoBytes || 0), nodes: (last.nodes || 0) - (first.nodes || 0),
        objects: (last.objects || 0) - (first.objects || 0), resources: (last.resources || 0) - (first.resources || 0) } : null };
  }
  function report() {
    return JSON.stringify({ note: 'An interrupted record does not prove an out-of-memory crash. Reports stay on this device until shared.',
      previousSummary: summary(previous), previousSession: previous, currentSession: current }, null, 2);
  }
  function showReport() {
    if (reportOpen) return;
    reportOpen = true;
    const overlay = document.createElement('div');
    overlay.className = 'toon-report';
    const panel = document.createElement('div');
    const title = document.createElement('h2');
    title.textContent = 'รายงานการหลุด';
    const note = document.createElement('p');
    note.textContent = 'เก็บข้อมูลการทำงานบนเครื่องนี้ ไม่มีรหัสผ่านหรือข้อมูลตัวละคร กดคัดลอกแล้วส่งรายงานนี้ให้ผู้พัฒนา';
    const text = document.createElement('textarea');
    text.readOnly = true; text.value = report(); text.setAttribute('aria-label', 'รายงานการทำงาน');
    const copy = document.createElement('button');
    copy.textContent = 'คัดลอกรายงาน';
    copy.onclick = async () => {
      try { await navigator.clipboard.writeText(text.value); copy.textContent = 'คัดลอกแล้ว'; }
      catch (_) { text.focus(); text.select(); copy.textContent = 'กดค้างที่ข้อความเพื่อคัดลอก'; }
    };
    const close = document.createElement('button');
    close.textContent = 'ปิด';
    close.onclick = () => { overlay.remove(); reportOpen = false; };
    panel.append(title, note, text, copy, close); overlay.append(panel); document.body.append(overlay);
    overlay.setAttribute('role', 'dialog'); overlay.setAttribute('aria-modal', 'true');
    close.focus();
  }
  window.toonSession = {
    begin(version, readHeap) {
      if (current) return;
      heap = readHeap;
      if (previous) { try { localStorage.setItem(PREVIOUS, JSON.stringify(previous)); } catch (_) {} }
      const ios = (navigator.userAgent || '').match(/OS (\d+[_\.]\d+(?:[_\.]\d+)?)/);
      current = { schema: 1, version, startedAt: Date.now(), lastSeenAt: Date.now(), status: document.visibilityState === 'hidden' ? 'hidden' : 'running',
        ios: ios ? ios[1].replaceAll('_', '.') : null,
        standalone: navigator.standalone === true || window.matchMedia('(display-mode: standalone)').matches,
        samples: [], events: [] };
      const navigation = window.performance?.getEntriesByType?.('navigation')?.[0]?.type;
      if (['navigate', 'reload', 'back_forward'].includes(navigation)) current.navigationType = navigation;
      current.wasDiscarded = document.wasDiscarded === true;
      current.diagnostics = 3;
      current.webgl = webglFacts();
      // This page is the game's own refresh of the one before: why, and what it held then.
      if (back) current.refreshed = refreshFacts(back, ((interrupted && interrupted.refreshed && interrupted.refreshed.count) || 0) + 1);
      if (fell) event('came_back', { awaySeconds: fell.awaySeconds });
      event('started'); snapshot(); timer = setInterval(snapshot, 30000); keepAwake();
      if (window.requestAnimationFrame) raf = window.requestAnimationFrame(frame);
    },
    sample(raw) {
      try {
        const data = typeof raw === 'string' ? JSON.parse(raw) : raw;
        // An allowlist prevents this hook from copying any player/profile data.
        metrics = {}; metricsAt = aliveAt = Date.now(); quietFrames = quietMs = 0;
        for (const key of ['staticBytes', 'videoBytes', 'nodes', 'objects', 'resources', 'orphans', 'loot', 'quality', 'fps', 'auto', 'kills', 'saveAgeSeconds', 'drawCalls', 'triangles', 'renderObjects', 'processMs', 'physicsMs', 'soundPlayRequests', 'audioStreamMode', 'audioStallSeconds', 'paused', 'heroDead', 'screenOpen', 'hot']) {
          if (typeof data[key] === 'boolean' || (typeof data[key] === 'number' && Number.isFinite(data[key]) && data[key] >= 0)) metrics[key] = data[key];
        }
        for (const key of ['towerFloor', 'pendingSpawns', 'spawnWorkMs', 'spawnPeakMs', 'saveWorkMs', 'savePeakMs', 'pressure', 'pressureRaises', 'heapMB', 'scale3d', 'particles', 'decorations', 'lights', 'emitters', 'renderFallback', 'flatScreens', 'starvedFrames', 'stallSaves', 'hotSeconds', 'pixelReads']) {
          if (typeof data[key] === 'number' && Number.isFinite(data[key]) && data[key] >= 0) metrics[key] = Math.round(data[key] * 100) / 100;
        }
        // The drawing camera (RenderWatchdog.camera_report): height and pitch can be negative.
        for (const key of ['camOwn', 'camY', 'camPitch', 'camDist', 'camFar']) {
          if (typeof data[key] === 'number' && Number.isFinite(data[key])) metrics[key] = Math.round(data[key] * 10) / 10;
        }
        for (const key of ['zone', 'class', 'towerState', 'lastSkill', 'audioState']) if (typeof data[key] === 'string' && /^[a-z_]{1,48}$/.test(data[key])) metrics[key] = data[key];
      } catch (_) {}
    },
    error: recordError,
    // Game-side moments worth a timestamp (fixed names only, never free text).
    mark(type) { if (['audio_stall', 'audio_back', 'hot'].includes(type)) { event(type); snapshot(); } },
    end() { if (current) { current.status = 'ended'; event('engine_exit'); snapshot(); } clearInterval(timer); if (raf !== null) window.cancelAnimationFrame?.(raf); releaseWake(); },
    report, showReport,
  };
  // --- The game refreshes itself (systems/core/self_refresh.gd) --------------------------
  // Memory nearly full on an iPhone: at a map change the game saves, hands what a save does
  // not hold to the next page in a file, and the page reloads and goes straight on.
  function refreshFacts(from, count) {
    const number = value => Number.isFinite(value) ? value : null;
    return { reason: ['heap', 'video', 'grown', 'long', 'asked', 'test'].includes(from.reason) ? from.reason : 'other',
      seconds: number(from.seconds), heapMB: number(from.heapMB), videoMB: number(from.videoMB), count };
  }
  const pause = ms => new Promise(resolve => setTimeout(resolve, ms));
  const account = () => { try { return JSON.parse(window.toonCloudStatus()); } catch (_) { return {}; } };
  // The engine copies its files to IndexedDB on its own time and tells nobody when: read
  // them back until every one is there as the game wrote it ([{path, sha256}]).
  async function filesStored(files, until) {
    const db = await new Promise((resolve, reject) => {
      const open = indexedDB.open('/userfs');
      open.onupgradeneeded = () => open.transaction.abort();
      open.onsuccess = () => resolve(open.result);
      open.onerror = () => reject(new Error('storage'));
    });
    try {
      for (let left = files.slice(); ;) {
        const store = db.transaction('FILE_DATA', 'readonly').objectStore('FILE_DATA');
        const rows = await Promise.all(left.map(file => new Promise((resolve, reject) => {
          const get = store.get(file.path);
          get.onsuccess = () => resolve(get.result); get.onerror = () => reject(get.error);
        })));
        const hashes = await Promise.all(rows.map(async row => row && row.contents
          ? Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256', row.contents)), n => n.toString(16).padStart(2, '0')).join('') : ''));
        left = left.filter((file, i) => hashes[i] !== file.sha256);
        if (!left.length) return true;
        if (Date.now() > until || refresh !== 'saving') return false;
        await pause(120);
      }
    } finally { db.close(); }
  }
  // iOS gives a page's graphics memory back late: hand it over on the way out.
  function dropGraphics() {
    window.toonContextLost = () => {};
    try { document.getElementById('canvas').getContext('webgl2').getExtension('WEBGL_lose_context').loseContext(); } catch (_) {}
  }
  function refreshFailed(why) {
    if (refresh !== 'saving' && refresh !== 'leaving') return; // given up already
    try { sessionStorage.removeItem(REFRESH_KEY); } catch (_) {}
    if (current && current.status === 'refreshed') current.status = 'running';
    refresh = 'failed'; event('refresh_failed', { why }); snapshot();
  }
  async function leavePage(job) {
    if (!await filesStored(job.files, Date.now() + 8000)) return refreshFailed('files');
    // The account's own copy, and an upload under way: its answer is waited for a moment
    // (lost, the next page knows the save it sent: accounts.js noteSent).
    if (window.toonAccountsSettle) await Promise.race([window.toonAccountsSettle(), pause(3000)]);
    for (const until = Date.now() + 5000; account().syncing && Date.now() < until;) await pause(100);
    if (refresh !== 'saving') return;
    if (toonRefresh.problem(true)) return refreshFailed('page');
    const mark = JSON.stringify({ id: job.id, at: Date.now(), reason: job.reason, seconds: job.seconds, heapMB: job.heapMB, videoMB: job.videoMB,
      full: !!(document.fullscreenElement || document.webkitFullscreenElement) });
    sessionStorage.setItem(REFRESH_KEY, mark);
    if (sessionStorage.getItem(REFRESH_KEY) !== mark) return refreshFailed('storage');
    refresh = 'leaving';
    if (current) {
      const { reason, heapMB, videoMB } = refreshFacts(job, 0);
      event('self_refresh', { reason, heapMB, videoMB, ...(/^[a-z_0-9]{1,48}$/.test(job.zone) ? { zone: job.zone } : {}) });
      snapshot(); current.status = 'refreshed'; persist();
    }
    location.reload();
    setTimeout(() => refreshFailed('reload'), 10000);
  }
  // WebKit keeps the page that left, its whole heap included, until its collector runs, and
  // a page that only loads gives it no reason to: measured in WebKitGTK, 600 MB were still
  // held half a minute later, beside the new page's own. Buffers asked for and dropped make
  // it run (freed every time, heaps up to 900 MB); never written to, they take no memory.
  async function makeRoom() {
    try { for (let i = 0; i < 48; i++) { new ArrayBuffer(64 << 20); await pause(10); } } catch (_) {}
  }
  const toonRefresh = window.toonRefresh = {
    // The mark of the refresh this page comes from (artifact_shell.html, accounts.js), or of
    // the page that was closed under the player ({fell: true}), or null.
    returning: back || fell,
    // Settled once the page that left has given its memory back: the engine starts after it.
    room: back || fell ? makeRoom() : Promise.resolve(),
    // Why the page cannot be reopened now ('' = it can). By itself (not `asked` for) only
    // with every file of the game on the device: it never costs a download.
    problem(asked) {
      if (document.visibilityState !== 'visible') return 'hidden';
      if (!window.indexedDB || !window.crypto || !crypto.subtle) return 'storage';
      try { sessionStorage.setItem(REFRESH_KEY + '_probe', '1'); sessionStorage.removeItem(REFRESH_KEY + '_probe'); } catch (_) { return 'storage'; }
      const cloud = account();
      if (cloud.conflict || cloud.accountChanged || cloud.authExpired || cloud.modalOpen) return 'account';
      let ready = false;
      try { ready = JSON.parse(window.toonOffline.status()).ready === true; } catch (_) {}
      return ready || (asked && navigator.onLine !== false) ? '' : 'files';
    },
    // Testing on a device: sessionStorage.setItem('toon_self_refresh_test', '1') in the
    // console makes the next map change refresh the page, once.
    forced() {
      try { const on = sessionStorage.getItem(REFRESH_TEST) === '1'; sessionStorage.removeItem(REFRESH_TEST); return on ? '1' : ''; }
      catch (_) { return ''; }
    },
    begin(raw) {
      if (refresh === 'saving' || refresh === 'leaving') return '';
      refresh = 'saving';
      leavePage(JSON.parse(raw)).catch(() => refreshFailed('error'));
      return '';
    },
    // 'saving', 'leaving' (the page is about to go), 'failed' or 'idle'.
    state: () => refresh,
    cancel() { if (refresh === 'saving') refreshFailed('slow'); return ''; },
    // The id of the refresh this page comes from, for the game to match with its file, or
    // 'fell': the page before was closed under the player, and `kept` says where it was.
    back: () => back ? back.id : fell ? fell.id : '',
    kept: () => fell ? fell.note : '',
    // Where the hero is now, for the page after this one ('' while none plays).
    keep(note) {
      try {
        if (note) localStorage.setItem(KEPT_KEY, JSON.stringify({ at: Date.now(), full: !!(document.fullscreenElement || document.webkitFullscreenElement), note }));
        else localStorage.removeItem(KEPT_KEY);
      } catch (_) { /* The next page opens at its start screen. */ }
      return '';
    },
    // Signed out, or another account from here on: the next page asks who plays.
    forget() { try { localStorage.removeItem(KEPT_KEY); } catch (_) {} },
    // The game is back in play: how long the whole refresh took.
    arrived() {
      if (back && current) { event('refresh_back', { tookSeconds: Math.round((Date.now() - back.at) / 100) / 10 }); snapshot(); }
      return '';
    },
  };
  if (back || fell) {
    // The loading screen without its start button and help: the game goes on by itself.
    const style = document.createElement('style');
    style.textContent = 'body.returning .go, body.returning #fs-note, body.returning #session-report, body.returning .lede:not(#returning-note), body.returning .stage, body.returning .ember { display: none; }'
      + ' body:not(.returning) #returning-note { display: none; }';
    const note = document.createElement('p');
    note.id = 'returning-note'; note.className = 'lede'; note.textContent = back ? 'กำลังคืนหน่วยความจำ แล้วกลับไปเล่นต่อ' : 'หน้าเกมถูกปิดไป กำลังพากลับไปเล่นต่อจากที่ค้างไว้';
    document.head.append(style);
    document.querySelector('#loader h1').after(note);
    document.body.classList.add('returning');
    // The browser may keep the screen on only after a touch.
    document.addEventListener('pointerup', () => keepAwake(), { capture: true, passive: true });
  }
  // A primitive boolean avoids serializing the full account state five times per second.
  window.toonRuntimePauseMask = () => (document.visibilityState === 'hidden' ? 1 : 0) |
    (typeof window.toonCloudModalOpen === 'function' && window.toonCloudModalOpen() ? 2 : 0) | (reportOpen ? 4 : 0);
  document.addEventListener('visibilitychange', () => {
    if (over()) return;
    const hidden = document.visibilityState === 'hidden';
    previousFrame = null; engineRests();
    if (hidden) gameLeaving();
    current.status = hidden ? 'hidden' : 'running'; event(hidden ? 'hidden' : 'visible'); snapshot();
    if (hidden) releaseWake(); else keepAwake();
  });
  window.addEventListener('pagehide', () => {
    if (!over()) { gameLeaving(); current.status = 'page_hidden'; event('pagehide'); snapshot(); }
    releaseWake();
    if (refresh === 'leaving') dropGraphics();
  });
  window.addEventListener('pageshow', () => {
    if (!over()) { current.status = document.visibilityState === 'hidden' ? 'hidden' : 'running'; event('pageshow'); snapshot(); keepAwake(); }
  });
  window.addEventListener('error', (e) => window.toonSession.error(e.message));
  window.addEventListener('unhandledrejection', (e) => window.toonSession.error(e.reason));
  document.getElementById('canvas').addEventListener('webglcontextlost', () => { if (refresh === 'leaving') return; if (current) current.contextLost = true; event('webgl_context_lost'); snapshot(); });
  document.getElementById('canvas').addEventListener('webglcontextrestored', () => { event('webgl_context_restored'); previousFrame = null; snapshot(); });
  const button = document.getElementById('session-report');
  if (button) { button.hidden = !previous; button.addEventListener('click', showReport); }
})();
