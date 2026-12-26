/* Toon Tale accounts. Passwords stay in the form; sessions use server cookies.
 * Godot is started only after toonAccountsReady resolves. Game progress is
 * copied byte-for-byte as JSON, with compare-and-swap cloud revisions. */
(function () {
  'use strict';
  const FILE_ROOT = '/userfs/godot/app_userdata/Toon Tale';
  // Written by the game's SaveBackup.restore (user://backups/restored.json): the slots
  // restored from an offline backup since this page last cleared it, see restoreMarker.
  const RESTORE_MARKER = FILE_ROOT + '/backups/restored.json';
  // The storage every character shares (the game's SharedStorage.PATH). The bundle
  // carries it as "storage" (items), "storageGold" (the gold lying in it) and
  // "storageMigrated" (the old storages moved in); a bundle from before it has none of
  // these fields, and keeps having none.
  const STORAGE_FILE = 'toon_tale_storage.json';
  const CACHE_DB = 'toon_tale_accounts_v1';
  const CLASS_NAMES = {vagabond:'นักเดินทาง', warrior:'สายดาบ', archer:'สายธนู', mage:'นักเวทย์', priest:'นักบวช', summoner:'ผู้เรียกอสูร', lancer:'นักหอก', lance:'นักหอก', defender:'สายโล่', assassin:'นักฆ่า', darklord:'ดาร์กลอร์ด', bard:'นักดนตรี', muaythai:'นักมวยประเจียด', gunslinger:'นักแม่นปืน', lunar:'เทพธิดาจันทรา', mechanic:'ช่าง', parasol:'จอมเวทย์ร่ม'};
  // A request waits longer the more it carries: a full four-character save is
  // close to 1 MB and mobile uplinks are slow. 15 s, plus 1 s per 10 kB, at most 60 s.
  const REQUEST_TIMEOUT_MS = 15000, REQUEST_TIMEOUT_MAX_MS = 60000;
  const state = {user:null, revision:0, pending:false, conflict:false, offline:false, syncing:false, error:'', accountChanged:false, authExpired:false, panelOpen:false};
  let cacheDB, userFS, overlay, readyPromise, readyResolve, started = false;
  let draft = null, conflictSave = null, uploadPromise = null, saveTimer, initDone = false;
  let writeChain = Promise.resolve();
  // The uploads sent on top of one revision whose answers have not come back
  // ({revision, bundles}), also kept in the cache under 'sent:<identity>': when an answer
  // is lost (a phone drops off the network, or the page is killed mid-request) the server
  // may hold one of them at revision + 1. That is this device's own save, not another
  // device's, and must not stop the sync or be offered as "a newer save".
  let sent = null;
  // The save being played came without a word of the storage's gold (lacksGold) and the online
  // one could not be asked: until the player puts some in, uploads say nothing of it either.
  let goldUnknown = false;
  const SENT_MAX = 3;
  const sentKey = user => 'sent:' + identity(user);
  function isOwnUpload(record,serverBundle,revision) {
    if (!record || Number(record.revision) + 1 !== revision || !Array.isArray(record.bundles)) return false;
    const online = withGold(copy(serverBundle));
    return record.bundles.some(b => equal(withGold(copy(b),online),online));
  }
  function noteSent(bundle,revision) {
    if (!sent || sent.revision !== revision) sent = {revision,bundles:[]};
    if (!sent.bundles.some(b => equal(b,bundle))) sent.bundles = sent.bundles.concat([bundle]).slice(-SENT_MAX);
    queueWrite(sentKey(state.user),sent).catch(() => {});
  }
  let transitioning = false;
  const copy = value => JSON.parse(JSON.stringify(value));
  // Character slots per account (Game.SLOT_COUNT in the game, MAX_SLOTS on the server).
  const SLOT_COUNT = 10;
  // The world reopened for Friday 25 Dec 2026 (epoch 06:00 Thai time: Game.WORLD_EPOCH, the
  // server's WORLD_EPOCH): every character and shared storage from before it was deleted.
  // A character without this "world_epoch" (or an older one) and a storage without this
  // "storageEpoch" are dropped wherever a bundle is read (bundleOf), so neither an old
  // online save nor an old device save is ever installed, offered or uploaded again.
  const WORLD_EPOCH = 1798153200;
  // A gem item, or gear carrying gems or sockets (the server refuses them too).
  const gemItem = item => item.kind === 'gem' || Object.prototype.hasOwnProperty.call(item,'gems') || Object.prototype.hasOwnProperty.call(item,'sockets');
  const currentWorld = profile => Number.isFinite(Number(profile.world_epoch)) && Number(profile.world_epoch) >= WORLD_EPOCH;
  const blank = () => ({slots:{}, selectedSlot:1});
  const identity = user => user ? 'account:' + user.id : 'guest';
  const equal = (a,b) => JSON.stringify(canonical(a)) === JSON.stringify(canonical(b));
  function canonical(value) {
    if (Array.isArray(value)) return value.map(canonical);
    if (value && typeof value === 'object') return Object.fromEntries(Object.keys(value).sort().map(key => [key, canonical(value[key])]));
    return value;
  }
  function bundleOf(value) {
    if (typeof value === 'string') value = JSON.parse(value);
    if (!value || !value.slots || typeof value.slots !== 'object' || Array.isArray(value.slots)) throw new Error('รูปแบบเซฟไม่ถูกต้อง');
    const bundle = blank();
    for (let n = 1; n <= SLOT_COUNT; n++) {
      if (Object.prototype.hasOwnProperty.call(value.slots, String(n))) {
        const profile = value.slots[String(n)];
        if (!profile || typeof profile !== 'object' || Array.isArray(profile)) throw new Error('ข้อมูลตัวละครไม่ถูกต้อง');
        if (currentWorld(profile)) bundle.slots[String(n)] = copy(profile);
      }
    }
    if (Number.isInteger(value.selectedSlot) && value.selectedSlot >= 1 && value.selectedSlot <= SLOT_COUNT) bundle.selectedSlot = value.selectedSlot;
    if (Object.prototype.hasOwnProperty.call(value,'storage')) {
      if (!Array.isArray(value.storage) || value.storage.some(item => !item || typeof item !== 'object' || Array.isArray(item))) throw new Error('ข้อมูลคลังไม่ถูกต้อง');
      // The game removed the gem system: a gem, or gear with gems or sockets, is not taken in.
      if (value.storage.some(gemItem)) throw new Error('ข้อมูลคลังไม่ถูกต้อง');
      const record = value.storageMigrated;
      const current = Number(value.storageEpoch) >= WORLD_EPOCH;
      // A storage from before the reopening is emptied (kept as a field so the empty one
      // replaces it on the device and online).
      bundle.storage = current ? copy(value.storage) : [];
      bundle.storageMigrated = current && record && typeof record === 'object' && !Array.isArray(record) ? copy(record) : {};
      bundle.storageEpoch = WORLD_EPOCH;
      if (Number.isSafeInteger(value.storageGold) && value.storageGold >= 0) bundle.storageGold = current ? value.storageGold : 0;
    }
    return bundle;
  }
  function storageCount(bundle) { return Array.isArray(bundle.storage) ? bundle.storage.length : 0; }
  // A bundle written by a page from before the storage held gold says nothing of it. It was
  // played on from the online save, so the gold that one holds is its gold (the server
  // keeps it the same way when such a page uploads). Without this it would read as none,
  // and the next upload would empty the storage of it.
  function lacksGold(bundle) { return Array.isArray(bundle.storage) && !Object.prototype.hasOwnProperty.call(bundle,'storageGold'); }
  function withGold(bundle,online) {
    if (lacksGold(bundle)) bundle.storageGold = (online && online.storageGold) || 0;
    return bundle;
  }
  function escaped(value) {
    return String(value == null ? '' : value).replace(/[&<>"']/g, char => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[char]));
  }
  function hasHeroes(bundle) { return Object.keys(bundle.slots).length > 0; }
  // Heroes, or items or gold in the shared storage (kept even when every hero was deleted).
  function hasData(bundle) { return hasHeroes(bundle) || storageCount(bundle) > 0 || bundle.storageGold > 0; }
  function newest(bundle) { return Math.max(0, ...Object.values(bundle.slots).map(p => Number(p.saved_at) || 0)); }
  function request(req) { return new Promise((resolve,reject) => { req.onsuccess = () => resolve(req.result); req.onerror = () => reject(req.error); }); }
  function completed(tx) { return new Promise((resolve,reject) => { tx.oncomplete = resolve; tx.onerror = () => reject(tx.error); tx.onabort = () => reject(tx.error || new Error('บันทึกในเครื่องไม่สำเร็จ')); }); }
  function openDB(name, version, upgrade) {
    return new Promise((resolve,reject) => {
      const req = version ? indexedDB.open(name,version) : indexedDB.open(name);
      req.onupgradeneeded = () => upgrade(req.result);
      req.onsuccess = () => { req.result.onversionchange = () => req.result.close(); resolve(req.result); };
      req.onerror = () => reject(req.error);
      req.onblocked = () => reject(new Error('กรุณาปิดเกมในแท็บอื่นแล้วเปิดใหม่'));
    });
  }
  async function storage(needFiles = false) {
    if (!cacheDB) cacheDB = await openDB(CACHE_DB,1,db => db.createObjectStore('records'));
    if (needFiles && !userFS) userFS = await openDB('/userfs',undefined,db => {
      const files = db.createObjectStore('FILE_DATA');
      files.createIndex('timestamp','timestamp',{unique:false});
    });
    if (needFiles && !userFS.objectStoreNames.contains('FILE_DATA')) throw new Error('ไม่พบพื้นที่เก็บเซฟของเกม');
  }
  async function read(key) {
    await storage();
    return currentRecord(key,await request(cacheDB.transaction('records','readonly').objectStore('records').get(key)));
  }
  // A record of this device's cache as the reopened world has it (WORLD_EPOCH). An older
  // page wrote it: a player's draft ('guest', 'account:<id>') loses its old characters and
  // storage here, so they are never shown, offered, installed or sent up again (a page
  // closed before its last upload used to bring them back as "a newer save on this
  // device"). A draft with nothing left is no save waiting to be sent. The kept copies
  // ('backups:<identity>') of the old world are no longer listed: taking one back would
  // empty every slot.
  function currentRecord(key,value) {
    try {
      if (value && value.bundle && (key === 'guest' || key.startsWith('account:'))) {
        const bundle = bundleOf(value.bundle);
        const same = Object.keys(bundle.slots).length === Object.keys(value.bundle.slots).length && storageCount(bundle) === storageCount(value.bundle) && (bundle.storageGold || 0) === (value.bundle.storageGold || 0);
        return same ? value : {...value,bundle,dirty:!!value.dirty && hasData(bundle)};
      }
      if (key.startsWith('backups:') && Array.isArray(value)) return value.filter(entry => entry && entry.bundle && hasData(bundleOf(entry.bundle)));
    } catch (_) { /* Not a save this page can read: left as it is. */ }
    return value;
  }
  async function write(key,value) {
    await storage();
    const tx = cacheDB.transaction('records','readwrite');
    tx.objectStore('records').put(copy(value),key);
    await completed(tx);
  }
  function queueWrite(key,value) {
    const snapshot = copy(value);
    writeChain = writeChain.catch(() => {}).then(() => write(key,snapshot));
    return writeChain;
  }
  async function getLocalBundle() {
    await storage(true);
    const names = Array.from({length:SLOT_COUNT},(_,i) => 'toon_tale_slot_' + (i+1) + '.json').concat('toon_tale_meta.json','toon_tale_save.json',STORAGE_FILE);
    const tx = userFS.transaction('FILE_DATA','readonly'), store = tx.objectStore('FILE_DATA');
    const rows = await Promise.all(names.map(name => request(store.get(FILE_ROOT + '/' + name))));
    const decoder = new TextDecoder(), bundle = blank();
    rows.slice(0,SLOT_COUNT).forEach((row,i) => {
      if (!row || !row.contents) return;
      try { const p = JSON.parse(decoder.decode(row.contents)); if (p && typeof p === 'object' && !Array.isArray(p)) bundle.slots[String(i+1)] = p; } catch (_) { /* Keep unreadable local files untouched until a choice is made. */ }
    });
    if (!bundle.slots['1'] && rows[SLOT_COUNT + 1] && rows[SLOT_COUNT + 1].contents) {
      try { bundle.slots['1'] = JSON.parse(decoder.decode(rows[SLOT_COUNT + 1].contents)); } catch (_) {}
    }
    try { const meta = JSON.parse(decoder.decode(rows[SLOT_COUNT].contents)); if (meta.slot >= 1 && meta.slot <= SLOT_COUNT) bundle.selectedSlot = meta.slot; } catch (_) {}
    const shared = rows[SLOT_COUNT + 2];
    if (shared && shared.contents) {
      try {
        const file = JSON.parse(decoder.decode(shared.contents));
        if (file && Array.isArray(file.items)) { bundle.storage = file.items; bundle.storageMigrated = file.migrated && typeof file.migrated === 'object' && !Array.isArray(file.migrated) ? file.migrated : {}; bundle.storageEpoch = Number(file.epoch) || 0; if ('gold' in file) bundle.storageGold = file.gold; }
      } catch (_) { /* The game keeps an unreadable storage file aside itself. */ }
    }
    return bundleOf(bundle);
  }
  // {time, slots:[n]} when the game restored a slot from one of its offline backups and
  // the choice between that save and the online one has not been made yet, else null.
  // Only before Godot starts (like installBundle, which clears the marker).
  async function restoreMarker() {
    await storage(true);
    const row = await request(userFS.transaction('FILE_DATA','readonly').objectStore('FILE_DATA').get(RESTORE_MARKER));
    if (!row || !row.contents) return null;
    try {
      const marker = JSON.parse(new TextDecoder().decode(row.contents));
      if (!marker || typeof marker !== 'object') return null;
      const slots = (Array.isArray(marker.slots) ? marker.slots : []).map(Number).filter(n => Number.isInteger(n) && n >= 1 && n <= SLOT_COUNT);
      return {time:Number(marker.time) || 0,slots};
    } catch (_) { return null; }
  }
  async function installBundle(bundle) {
    // Only before Godot starts (or after a full page reload). Its in-memory
    // filesystem must never be changed beneath a running game.
    if (started) throw new Error('ต้องเปิดเกมใหม่เพื่อเปลี่ยนเซฟ');
    await storage(true);
    const tx = userFS.transaction('FILE_DATA','readwrite'), store = tx.objectStore('FILE_DATA');
    const now = new Date(), encoder = new TextEncoder();
    for (const path of ['/userfs','/userfs/godot','/userfs/godot/app_userdata',FILE_ROOT]) store.put({timestamp:now,mode:16877},path);
    for (let n = 1; n <= SLOT_COUNT; n++) {
      const path = FILE_ROOT + '/toon_tale_slot_' + n + '.json';
      if (bundle.slots[String(n)]) store.put({timestamp:now,mode:33188,contents:encoder.encode(JSON.stringify(bundle.slots[String(n)]))},path);
      else store.delete(path);
      store.delete(path + '.tmp');
    }
    store.delete(FILE_ROOT + '/toon_tale_save.json');
    // The shared storage goes with the characters it belongs to (or away with them).
    const storagePath = FILE_ROOT + '/' + STORAGE_FILE;
    if (Array.isArray(bundle.storage)) store.put({timestamp:now,mode:33188,contents:encoder.encode(JSON.stringify({version:1,epoch:WORLD_EPOCH,gold:bundle.storageGold || 0,items:bundle.storage,migrated:bundle.storageMigrated || {}}))},storagePath);
    else store.delete(storagePath);
    store.delete(storagePath + '.tmp');
    store.put({timestamp:now,mode:33188,contents:encoder.encode(JSON.stringify({slot:bundle.selectedSlot}))},FILE_ROOT + '/toon_tale_meta.json');
    // Whatever starts now was chosen with the restored save in view: the marker is spent.
    store.delete(RESTORE_MARKER);
    await completed(tx);
  }
  async function preserveActiveFiles() {
    const local = await getLocalBundle();
    const active = (await read('activeIdentity')) || 'guest';
    const old = await read(active);
    // The latest queued cloud draft may be ahead of Godot's asynchronous IDB
    // flush. Only recover files that are demonstrably newer than that draft.
    if (!old || (hasHeroes(local) && newest(local) > newest(old.bundle || blank()))) {
      await write(active,{bundle:local,revision:old ? old.revision : 0,dirty:active !== 'guest',savedAt:Date.now()});
      return;
    }
    // A hero file on this device that the draft lacks: an older game build left heroes it
    // could not read out of the bundle (the next start then deleted the file and the
    // upload deleted the hero online). Such a hero is kept: the draft takes it back.
    const draftBundle = old.bundle || blank();
    const missing = Object.keys(local.slots).filter(n => !Object.prototype.hasOwnProperty.call((draftBundle.slots || {}),n));
    if (missing.length) {
      const merged = bundleOf(draftBundle);
      for (const n of missing) merged.slots[n] = copy(local.slots[n]);
      await write(active,{bundle:merged,revision:old.revision,dirty:active !== 'guest',savedAt:Date.now()});
    }
  }
  async function backup(owner,bundle,label) {
    const backups = (await read('backups:' + owner)) || [];
    backups.push({bundle:copy(bundle),label,savedAt:Date.now()});
    await write('backups:' + owner,backups.slice(-12));
  }
  async function acquireSaveLock() {
    if (!navigator.locks || !navigator.locks.request) return false;
    return new Promise(resolve => {
      navigator.locks.request('toon-tale-userfs',{ifAvailable:true},async lock => {
        if (!lock) { resolve(false); return; }
        resolve(true);
        // A live Godot instance owns one origin-wide IDB filesystem. Hold the
        // lock for this document's full lifetime, including background time.
        // (Not "unload": Chrome refuses it, with an error in the console of every start. A
        // page that may still come back, persisted, keeps the lock.)
        await new Promise(release => window.addEventListener('pagehide',event => { if (!event.persisted) release(); }));
      }).catch(() => resolve(false));
    });
  }
  // The page after this one is another player's, or asks who plays (session.js, `fell`).
  const forgetPlace = () => { if (window.toonRefresh && window.toonRefresh.forget) window.toonRefresh.forget(); };
  function accountChanged() {
    state.accountChanged = true; state.conflict = true; state.pending = !!(draft && draft.dirty);
    state.error = 'บัญชีถูกเปลี่ยนในอีกแท็บ เซฟของคุณยังเก็บไว้ในเครื่อง';
    panel('บัญชีเปลี่ยนในอีกแท็บ','<p class="ta-intro">' + escaped(state.error) + ' ปิดแท็บเกมอื่น แล้วเปิดหน้าล็อกอินใหม่เพื่อเลือกบัญชีที่ถูกต้อง</p>',[
      {label:'เปิดหน้าล็อกอินใหม่',run:async () => { transitioning = true; await writeChain; await write('forceGate',true); forgetPlace(); location.reload(); }},
      ...(started ? [{label:'กลับเข้าเกม เก็บเซฟไว้ในเครื่อง',kind:'secondary',run:closePanel}] : [])
    ]);
  }
  function sessionExpired() {
    state.authExpired = true; state.conflict = true; state.pending = !!(draft && draft.dirty);
    panel('เข้าสู่ระบบอีกครั้ง','<p class="ta-intro">หมดเวลาล็อกอินแล้ว ความคืบหน้าของคุณเก็บไว้ในเครื่อง เข้าบัญชีเดิมเพื่อส่งเซฟออนไลน์ต่อ</p>',[
      {label:'เข้าสู่ระบบอีกครั้ง',run:() => credentialsScreen()},
      ...(started ? [{label:'กลับเข้าเกม เก็บเซฟไว้ในเครื่อง',kind:'secondary',run:closePanel}] : [])
    ]);
  }
  async function api(path,options = {}) {
    const controller = new AbortController();
    const bodyBytes = typeof options.body === 'string' ? options.body.length : 0;
    const limit = options.timeout || Math.min(REQUEST_TIMEOUT_MAX_MS,REQUEST_TIMEOUT_MS + Math.ceil(bodyBytes / 10000) * 1000);
    const timeout = setTimeout(() => controller.abort(),limit);
    options = {...options}; delete options.timeout;
    try {
      const ownerHeader = /^(save|history|restore|logout|chat)(?:\/|$)/.test(path) && state.user ? {'X-Toon-Account-ID':String(state.user.id)} : {};
      const response = await fetch('/api/account/' + path,{credentials:'same-origin',cache:'no-store',...options,signal:controller.signal,headers:{'Content-Type':'application/json',...ownerHeader,...(options.headers || {})}});
      const type = response.headers.get('content-type') || '';
      const data = type.includes('application/json') ? await response.json() : {};
      if (!response.ok) {
        const detail = data.error && typeof data.error === 'object' ? data.error : {};
        const serverMessage = detail.message || data.message || (typeof data.error === 'string' ? data.error : '');
        const error = new Error(serverMessage || 'ระบบบัญชีไม่พร้อมใช้งาน');
        error.status = response.status;
        error.code = detail.code || data.code || '';
        error.serverMessage = serverMessage;
        error.data = data;
        if (error.code === 'account_changed') accountChanged();
        else if (response.status === 401 && /^(save|history|restore|logout)(?:\/|$)/.test(path) && state.user) sessionExpired();
        throw error;
      }
      if (!type.includes('application/json')) throw new Error('ระบบบัญชีออนไลน์ยังไม่พร้อมใช้งาน');
      if (path === 'save' && (!options.method || options.method === 'GET') && state.user && String(data.userId) !== String(state.user.id)) {
        accountChanged(); const error = new Error(state.error); error.code = 'account_changed'; error.status = 409; throw error;
      }
      state.offline = false;
      return data;
    } catch (error) {
      if (!error.status && (error.name === 'AbortError' || error instanceof TypeError)) state.offline = true;
      throw error;
    } finally { clearTimeout(timeout); }
  }
  // "HTTP 400 invalid_save: The character field hp is invalid." — the server's
  // own words, so a refused save can be reported and fixed instead of guessed at.
  function serverDetail(error) {
    if (!error || !error.status) return '';
    return ' (HTTP ' + error.status + (error.code ? ' ' + error.code : '') + (error.serverMessage ? ': ' + error.serverMessage : '') + ')';
  }
  function thaiError(error) {
    if (!error) return 'เกิดข้อผิดพลาดที่ไม่ทราบสาเหตุ';
    if (error.name === 'QuotaExceededError') return 'พื้นที่เก็บข้อมูลในเครื่องไม่พอ กรุณาเพิ่มพื้นที่แล้วลองใหม่ เซฟเดิมจะไม่ถูกลบ';
    if (error.code === 'account_changed') return 'บัญชีถูกเปลี่ยนในอีกแท็บ เซฟในเครื่องยังอยู่ กรุณาเปิดหน้าล็อกอินใหม่';
    if (error.code === 'username_taken' || error.code === 'id_unavailable') return 'ไอดีนี้ถูกใช้แล้ว กรุณาเลือกไอดีอื่น';
    if (error.code === 'invalid_recovery') return 'ไอดีหรือรหัสกู้บัญชีไม่ถูกต้อง';
    if (error.code === 'invalid_credentials') return 'ไอดีหรือรหัสผ่านไม่ถูกต้อง';
    if (error.code === 'invalid_username') return 'ไอดีใช้ได้เฉพาะ a–z, 0–9 และ _ จำนวน 3–24 ตัว';
    if (error.code === 'invalid_password') return 'รหัสผ่านต้องยาว 10–128 ตัว';
    if (error.code === 'save_too_large') return 'เซฟมีขนาดเกินที่ระบบออนไลน์รองรับ เซฟในเครื่องยังอยู่' + serverDetail(error);
    if (error.code === 'invalid_save' || error.code === 'invalid_revision') return 'เซิร์ฟเวอร์ไม่รับเซฟนี้ เซฟในเครื่องยังอยู่ กรุณาแจ้งเจ้าของเกมพร้อมข้อความนี้' + serverDetail(error);
    if (error.code === 'save_conflict') return 'มีเซฟใหม่จากอีกเครื่อง เซฟในเครื่องยังอยู่' + serverDetail(error);
    if (error.code === 'old_world') return 'โลกเปิดใหม่แล้ว ตัวละครเดิมทั้งหมดถูกรีเซ็ต กรุณาโหลดหน้าเกมใหม่เพื่ออัปเดต' + serverDetail(error);
    if (error.code === 'client_outdated') return 'เซฟออนไลน์มีคลังรวมของทุกตัวละคร ซึ่งเซฟชุดนี้ไม่มี (มาจากเกมรุ่นเก่า) เลือกเซฟออนไลน์ หรือโหลดหน้าเกมใหม่เพื่ออัปเดต' + serverDetail(error);
    if (error.status === 401) return 'ไอดีหรือรหัสผ่านไม่ถูกต้อง หรือหมดเวลาล็อกอินแล้ว';
    if (error.status === 409) return 'ไอดีนี้ถูกใช้แล้ว หรือมีเซฟใหม่จากอีกเครื่อง' + serverDetail(error);
    if (error.status === 429) return 'ลองบ่อยเกินไป กรุณารอสักครู่แล้วลองใหม่';
    if (error.status === 403) return 'เซิร์ฟเวอร์ไม่รับคำขอจากหน้านี้ กรุณาเปิดเกมจากเว็บไซต์หลัก' + serverDetail(error);
    if (error.status === 400) return 'เซิร์ฟเวอร์ไม่รับข้อมูลนี้' + serverDetail(error);
    if (error.status >= 500) return 'เซิร์ฟเวอร์ไม่พร้อม กรุณาลองอีกครั้ง เซฟในเครื่องยังอยู่' + serverDetail(error);
    if (error.status) return 'ระบบบัญชีตอบกลับผิดพลาด เซฟในเครื่องยังอยู่' + serverDetail(error);
    if (error.name === 'AbortError') return 'รอเซิร์ฟเวอร์นานเกินไป (เครือข่ายช้า) เซฟในเครื่องยังอยู่ กรุณาลองใหม่';
    if (state.offline || !navigator.onLine) return 'เชื่อมต่อไม่ได้ เซฟในเครื่องยังอยู่ กรุณาตรวจอินเทอร์เน็ต';
    return error.message || 'เกิดข้อผิดพลาดที่ไม่ทราบสาเหตุ';
  }
  function panel(title,body,buttons = [],opts = {}) {
    if (!overlay) {
      overlay = document.createElement('div'); overlay.id = 'toon-account-layer';
      document.body.appendChild(overlay);
      overlay.addEventListener('keydown',trapFocus);
    }
    state.panelOpen = true;
    window.dispatchEvent(new CustomEvent('toonaccountpanelchange',{detail:{open:true}}));
    overlay.hidden = false;
    // (A list of heroes keeps its buttons in sight: ta-long, accounts.css.)
    overlay.innerHTML = '<section class="ta-card' + (body.includes('ta-heroes') ? ' ta-long' : '') + '" role="dialog" aria-modal="true" aria-labelledby="ta-title">' +
      '<div class="ta-brand"><img src="./icon-512.png" alt="Toon Tale"><div><span class="ta-eyebrow">TOON TALE</span><p>การผจญภัยของคุณ ไปได้ทุกเครื่อง</p></div></div>' +
      '<h2 id="ta-title">' + escaped(title) + '</h2><div class="ta-body">' + body + '</div>' +
      '<p class="ta-feedback" role="status" aria-live="polite"></p><div class="ta-actions"></div>' +
      (opts.foot ? '<p class="ta-foot">' + opts.foot + '</p>' : '') + '</section>';
    // A new page starts at its top, also when the one before was scrolled down.
    overlay.scrollTop = 0;
    const actions = overlay.querySelector('.ta-actions');
    buttons.forEach(spec => {
      const button = document.createElement('button'); button.type = 'button'; button.textContent = spec.label;
      button.className = 'ta-button ' + (spec.kind || 'primary');
      button.addEventListener('pointerdown',clearSelection); button.addEventListener('click',() => action(spec.run)); actions.appendChild(button);
    });
    requestAnimationFrame(() => { const el = overlay.querySelector(opts.focus || 'button,input'); if (el) el.focus({preventScroll:true}); });
    return overlay;
  }
  function trapFocus(event) {
    if (event.key !== 'Tab') return;
    const list = Array.from(overlay.querySelectorAll('button,input,select,textarea,[tabindex="0"]')).filter(el => !el.disabled && !el.hidden);
    if (list.length) {
      if (event.shiftKey && document.activeElement === list[0]) { event.preventDefault(); list[list.length-1].focus(); }
      else if (!event.shiftKey && document.activeElement === list[list.length-1]) { event.preventDefault(); list[0].focus(); }
    }
  }
  function feedback(text,isError = true) {
    const el = overlay && overlay.querySelector('.ta-feedback');
    if (el) { el.textContent = text; el.classList.toggle('error',isError); }
  }
  // iOS keeps a text selection alive over the dialog; its first tap on a button only
  // dismisses it, so drop any selection before running an action.
  function clearSelection() { const sel = window.getSelection && window.getSelection(); if (sel && sel.rangeCount) sel.removeAllRanges(); }
  async function action(fn) {
    const current = overlay;
    if (current) current.querySelectorAll('button').forEach(el => el.disabled = true);
    try { await fn(); }
    catch (error) { transitioning = false; state.error = thaiError(error); feedback(state.error); }
    finally { if (overlay === current && current) current.querySelectorAll('button').forEach(el => el.disabled = false); }
  }
  function closePanel() {
    if (overlay) overlay.hidden = true;
    state.panelOpen = false;
    window.dispatchEvent(new CustomEvent('toonaccountpanelchange',{detail:{open:false}}));
    const canvas = document.getElementById('canvas'); if (started && canvas) canvas.focus({preventScroll:true});
  }
  // ★ (paragon stars) and when the hero was last saved: two copies of a Lv.100 hero look
  // the same by level alone (a phone lost ★300 → ★250 on a choice screen that showed only
  // "เลเวล 100" for both).
  function starsText(p) {
    const stars = p && p.paragon && typeof p.paragon === 'object' ? Number(p.paragon.level) || 0 : 0;
    return stars > 0 ? ' · ★' + stars : '';
  }
  function savedText(p) {
    const at = Number(p && p.saved_at) || 0;
    if (at < 1e9) return '';
    try { return ' · บันทึก ' + new Date(at * 1000).toLocaleString('th-TH',{day:'numeric',month:'short',hour:'2-digit',minute:'2-digit'}); } catch (_) { return ''; }
  }
  function goldText(gold) { return gold > 0 ? ' · ' + escaped(Number(gold).toLocaleString('en-US')) + ' เหรียญ' : ''; }
  function summaries(bundle) {
    const stored = Array.isArray(bundle.storage) ? '<p class="ta-hint ta-storage">คลังรวมทุกตัวละคร: ' + escaped(storageCount(bundle)) + ' ชิ้น' + goldText(bundle.storageGold) + '</p>' : '';
    if (!hasHeroes(bundle)) return '<p class="ta-empty">ยังไม่มีตัวละคร</p>' + stored;
    return '<div class="ta-heroes">' + Object.entries(bundle.slots).map(([slot,p]) => '<div class="ta-hero"><span class="ta-slot">' + escaped(slot) + '</span><div><strong>' + escaped(p.name || 'นักผจญภัย') + '</strong><small>' + escaped(CLASS_NAMES[p.class] || p.class || 'ตัวละคร') + ' · เลเวล ' + escaped(p.level || 1) + escaped(starsText(p)) + escaped(savedText(p)) + '</small></div></div>').join('') + '</div>' + stored;
  }
  // A game that started on a device without its own note of the world's reopening once
  // deleted the shared storage and sent the empty one up. The server looks for what it held
  // in the account's kept saves and puts it back, once (hosting/accounts recoverStorage).
  // It never holds the player up: no answer means playing on, and the next start asks again
  // (a game that refreshed itself only until the first answer; "2": the server finds more
  // since 26 Dec 2026, so every device asks again).
  const STORAGE_RECOVERY_UNTIL = (WORLD_EPOCH + 60 * 86400) * 1000;
  async function recoverStorage(user,held,revision) {
    const refreshed = !!(window.toonRefresh && window.toonRefresh.returning), key = 'storageAsked2:' + (user ? user.id : '');
    if (!user || navigator.onLine === false || state.offline || Date.now() > STORAGE_RECOVERY_UNTIL || (refreshed && await read(key))) return null;
    let found = null;
    try {
      found = await api('save/recover-storage',{method:'POST',body:JSON.stringify({expectedRevision:revision}),timeout:refreshed ? 6000 : 12000});
      await write(key,true);
    } catch (error) {
      if (error.code === 'account_changed' || error.status === 401) throw error;
      if (error.status && error.status !== 409) return null;
      // No answer, or the browser asked twice: the server may have done it all the same. Its
      // save then is ahead of this one (nothing here waits to be sent), and is the one to play.
      try { found = await api('save',{timeout:6000}); } catch (_) { return null; }
      if (Number(found.revision) <= revision) return null;
      const newer = bundleOf(found.bundle);
      if ((newer.storage || []).length <= (held.storage || []).length) return {bundle:newer,revision:Number(found.revision)};
      found.recovered = 1;
    }
    if (!(found.recovered > 0)) return null;
    const bundle = bundleOf(found.bundle);
    await new Promise(resolve => panel('ของในคลังกลับมาแล้ว','<p class="ta-intro">ของที่หายไปจากคลังรวมเพราะข้อผิดพลาดของเกม กลับมาอยู่ในคลังแล้ว ตอนนี้ในคลังมี <strong>' + escaped((bundle.storage || []).length) + ' ช่อง</strong> ขออภัยที่ทำให้ตกใจ</p>' + summaries(bundle),[{label:'เข้าเกม',run:async () => resolve()}]));
    return {bundle,revision:Number(found.revision)};
  }
  async function finish(user,bundle,revision,pending = false) {
    const recovered = pending ? null : await recoverStorage(user,bundle,revision);
    if (recovered) { bundle = recovered.bundle; revision = recovered.revision; }
    goldUnknown = !!user && lacksGold(bundle);
    state.user = user; state.revision = revision; state.pending = pending; state.conflict = false; state.authExpired = false; state.accountChanged = false; state.error = '';
    draft = {bundle:copy(bundle),revision,dirty:pending,savedAt:Date.now()};
    await write(identity(user),draft);
    await write('stagedSwitch',{identity:identity(user),bundle});
    await installBundle(bundle);
    await write('activeIdentity',identity(user));
    await write('stagedSwitch',null);
    await write('lastUser',user);
    await write('guestMode',!user);
    await write('forceGate',false);
    if (userFS) { userFS.close(); userFS = null; }
    closePanel(); started = true;
    readyResolve();
    if (pending && navigator.onLine) scheduleUpload(500);
  }
  async function guest() {
    const cached = await read('guest');
    await finish(null,cached ? cached.bundle : blank(),0);
  }
  function credentialsScreen(mode = 'login') {
    const create = mode === 'register', reset = mode === 'reset-password';
    const title = create ? 'สร้างบัญชีผจญภัย' : reset ? 'ตั้งรหัสผ่านใหม่' : 'เข้าสู่เกมด้วยบัญชี';
    panel(title,'<p class="ta-intro">' + (create ? 'ใช้บัญชีนี้เล่นตัวละครเดิมต่อได้ทุกเครื่อง' : reset ? 'ใช้รหัสกู้บัญชีที่ได้รับตอนสมัคร' : 'ล็อกอินแล้วเล่นตัวละครเดิมต่อจากเซฟออนไลน์') + '</p>' +
      '<form id="ta-auth-form" autocomplete="on"><div class="ta-fields"><div><label class="ta-label" for="ta-username">ไอดี</label><input id="ta-username" name="username" autocomplete="username" autocapitalize="none" autocorrect="off" spellcheck="false" minlength="3" maxlength="24" required placeholder="เช่น toonhero17"></div>' +
      (reset ? '<div><label class="ta-label" for="ta-recovery">รหัสกู้บัญชี</label><input id="ta-recovery" name="recoveryCode" autocomplete="off" autocapitalize="none" spellcheck="false" required></div>' : '') +
      '<div><label class="ta-label" for="ta-password">' + (reset ? 'รหัสผ่านใหม่' : 'รหัสผ่าน') + '</label><div class="ta-password"><input id="ta-password" name="password" type="password" autocomplete="' + (create || reset ? 'new-password' : 'current-password') + '" minlength="10" maxlength="128" required><button type="button" class="ta-eye" aria-label="แสดงรหัสผ่าน">แสดง</button></div></div>' +
      (create || reset ? '<div><label class="ta-label" for="ta-confirm">ยืนยันรหัสผ่าน</label><input id="ta-confirm" type="password" autocomplete="new-password" minlength="10" maxlength="128" required></div>' : '') +
      '</div><p class="ta-hint">ไอดี 3–24 ตัว: a–z, 0–9 หรือ _ · รหัสผ่านอย่างน้อย 10 ตัว</p><button class="ta-button primary ta-submit" type="submit">' + (create ? 'สร้างบัญชี' : reset ? 'บันทึกรหัสผ่านใหม่' : 'เข้าสู่ระบบ') + '</button></form>' +
      '<div class="ta-auth-links"><button type="button" data-screen="' + (create || reset ? 'login' : 'register') + '">' + (create || reset ? 'กลับเข้าสู่ระบบ' : 'สร้างบัญชีใหม่') + '</button>' + (!reset ? '<button type="button" data-screen="reset-password">ลืมรหัสผ่าน</button>' : '') + '</div>',
      [{label:started ? 'กลับเข้าเกม' : 'เล่นในเครื่องนี้ก่อน',kind:'secondary',run:started ? closePanel : guest}],
      {focus:'#ta-username',foot:'การเล่นในเครื่องเก็บตัวละครไว้ที่เครื่องนี้ คุณสามารถนำเข้าบัญชีภายหลังได้'});
    const form = overlay.querySelector('form');
    form.addEventListener('submit',event => { event.preventDefault(); action(async () => {
      if (!form.reportValidity()) return;
      const username = form.username.value.trim().toLowerCase(), password = form.password.value;
      if (!/^[a-z0-9_]{3,24}$/.test(username)) throw new Error('ไอดีใช้ได้เฉพาะ a–z, 0–9 และ _ จำนวน 3–24 ตัว');
      const confirm = form.querySelector('#ta-confirm');
      if (confirm && confirm.value !== password) throw new Error('รหัสผ่านทั้งสองช่องไม่ตรงกัน');
      feedback('กำลังเชื่อมต่อบัญชี…',false);
      const payload = {username,password}; if (reset) payload.recoveryCode = form.recoveryCode.value.trim();
      if (started) { transitioning = true; await writeChain; if (uploadPromise) await uploadPromise; }
      const result = await api(mode,{method:'POST',body:JSON.stringify(payload)});
      form.password.value = ''; if (confirm) confirm.value = '';
      if (result.recoveryCode) return showRecovery(result.user,result.recoveryCode);
      await authenticated(result.user);
    }); });
    overlay.querySelector('.ta-eye').addEventListener('click',event => { const input = form.password; input.type = input.type === 'password' ? 'text' : 'password'; event.target.textContent = input.type === 'password' ? 'แสดง' : 'ซ่อน'; event.target.setAttribute('aria-label',input.type === 'password' ? 'แสดงรหัสผ่าน' : 'ซ่อนรหัสผ่าน'); });
    overlay.querySelectorAll('[data-screen]').forEach(button => button.addEventListener('click',() => credentialsScreen(button.dataset.screen)));
  }
  function showRecovery(user,code) {
    panel('เก็บรหัสกู้บัญชีของคุณ','<p class="ta-intro">บัญชี <strong>' + escaped(user.username) + '</strong> พร้อมแล้ว รหัสนี้ใช้ตั้งรหัสผ่านใหม่เมื่อลืมรหัสผ่าน ให้เก็บไว้ในที่ส่วนตัว</p><label class="ta-label" for="ta-code">รหัสกู้บัญชี (แสดงครั้งเดียว)</label><input id="ta-code" class="ta-recovery" readonly value="' + escaped(code) + '"><label class="ta-check"><input type="checkbox" id="ta-kept"> ฉันเก็บรหัสกู้บัญชีแล้ว</label>',[
      {label:'คัดลอกรหัส',kind:'secondary',run:async () => { const input = overlay.querySelector('#ta-code'); input.select(); if (navigator.clipboard && window.isSecureContext) await navigator.clipboard.writeText(code); else if (!document.execCommand('copy')) throw new Error('แตะรหัสค้างไว้แล้วเลือกคัดลอก'); const kept = overlay.querySelector('#ta-kept'); if (kept) kept.checked = true; feedback('คัดลอกแล้ว เก็บไว้ในที่ส่วนตัว',false); }},
      {label:'ไปต่อ',run:async () => { clearSelection(); if (!overlay.querySelector('#ta-kept').checked) throw new Error('กรุณาเก็บรหัสกู้บัญชี และติ๊กช่องยืนยันก่อน'); await authenticated(user); }}
    ]);
  }
  async function authenticated(user) {
    if (!user || !user.id || !user.username) throw new Error('ข้อมูลบัญชีไม่ถูกต้อง');
    user = {id:String(user.id),username:String(user.username)};
    if (started) { transitioning = true; await write('forceGate',false); await write('guestMode',false); forgetPlace(); location.reload(); return; }
    state.user = user;
    const cloud = await api('save');
    await chooseAccountSave(user,cloud);
  }
  async function chooseAccountSave(user,cloud) {
    const serverBundle = withGold(bundleOf(cloud.bundle || blank())), revision = Number(cloud.revision) || 0;
    const cached = await read(identity(user));
    if (cached && cached.bundle) withGold(cached.bundle,serverBundle);
    state.user = user; state.revision = revision;
    if (cached && cached.dirty) {
      // The server holds this device's own last upload (its answer was lost): the draft
      // continues from that revision instead of being treated as another device's save.
      if (cached.revision !== revision && isOwnUpload(await read(sentKey(user)),serverBundle,revision)) cached.revision = revision;
      draft = cached;
      if (equal(cached.bundle,serverBundle)) return finish(user,serverBundle,revision);
      // A slot restored from an offline backup in the game (saved_at = the restore
      // time, so preserveActiveFiles made it this dirty draft) is never sent up or
      // replaced by the online copy without asking; the restored save is the default.
      const restored = await restoreMarker();
      if (restored && newest(cached.bundle) > newest(serverBundle)) return showConflict(cloud,true,'',restored);
      if (cached.revision === revision) {
        try {
          const result = await api('save',{method:'POST',body:JSON.stringify({expectedRevision:revision,bundle:cached.bundle})});
          return finish(user,cached.bundle,result.revision);
        } catch (error) {
          if (error.code === 'account_changed' || error.status === 401) return;
          if (error.status === 409) return showConflict(await api('save'),true);
          if (state.offline) return offerOffline(user,cached);
          // A refused upload (e.g. 400 invalid_save) must not strand the player
          // at the login form: show both saves with the server's reason, so they
          // can retry, keep playing from the online copy or report the message.
          return showConflict(cloud,true,thaiError(error));
        }
      }
      return showConflict(cloud,true);
    }
    const guestDraft = await read('guest'), guestBundle = guestDraft ? guestDraft.bundle : blank();
    if (!hasData(serverBundle) && hasHeroes(guestBundle)) {
      panel('นำตัวละครเดิมเข้าบัญชี','<p class="ta-intro">บัญชี <strong>' + escaped(user.username) + '</strong> ยังไม่มีตัวละคร เลือกนำตัวละครในเครื่องนี้เข้าไป หรือเริ่มบัญชีใหม่ เซฟในเครื่องจะมีสำเนาแยกไว้</p>' + summaries(guestBundle),[
        {label:'นำตัวละครเหล่านี้เข้าบัญชี',run:async () => {
          await backup('guest',guestBundle,'นำเข้าบัญชี ' + user.username);
          try { const result = await api('save',{method:'POST',body:JSON.stringify({expectedRevision:revision,bundle:guestBundle})}); await finish(user,guestBundle,result.revision); }
          catch (error) { if (error.code === 'account_changed' || error.status === 401) return; if (error.status === 409) return chooseAccountSave(user,await api('save')); throw error; }
        }},
        {label:'เริ่มตัวละครใหม่ในบัญชีนี้',kind:'secondary',run:() => finish(user,serverBundle,revision)}
      ]);
      return;
    }
    if (hasData(serverBundle)) {
      const buttons = [{label:'เล่นต่อจากเซฟออนไลน์',run:() => finish(user,serverBundle,revision)}];
      if (hasHeroes(guestBundle) && Object.keys(serverBundle.slots).length < SLOT_COUNT) buttons.push({label:'นำตัวละครในเครื่องเข้าช่องว่าง',kind:'secondary',run:() => importGuest(user,serverBundle,revision,guestBundle)});
      // Signed in to the wrong account: back to the sign-in form for another ID.
      buttons.push({label:'เข้าสู่ระบบด้วยไอดีอื่น',kind:'quiet',run:logout});
      panel('ยินดีต้อนรับ ' + user.username,'<p class="ta-intro">ตัวละครในบัญชี พร้อมเล่นต่อบนเครื่องนี้</p>' + summaries(serverBundle),buttons,{foot:'เซฟในเครื่องและของบัญชีอื่นยังเก็บแยกไว้'});
      return;
    }
    await finish(user,serverBundle,revision);
  }
  function importGuest(user,serverBundle,revision,guestBundle) {
    const empty = Array.from({length:SLOT_COUNT},(_,i) => i + 1).filter(n => !serverBundle.slots[String(n)]);
    panel('เลือกตัวละครจากเครื่องนี้','<p class="ta-intro">นำเข้าได้ทีละตัว โดยใส่ช่องว่างของบัญชี ตัวละครออนไลน์เดิมจะไม่ถูกเขียนทับ</p>' + '<label class="ta-label" for="ta-import-source">ตัวละครในเครื่อง</label><select id="ta-import-source">' + Object.entries(guestBundle.slots).map(([slot,p]) => '<option value="' + slot + '">' + escaped(p.name || 'นักผจญภัย') + ' · เลเวล ' + escaped(p.level || 1) + '</option>').join('') + '</select><label class="ta-label" for="ta-import-target">ช่องว่างในบัญชี</label><select id="ta-import-target">' + empty.map(n => '<option value="' + n + '">ช่อง ' + n + '</option>').join('') + '</select>',[
      {label:'นำเข้าตัวละครที่เลือก',run:async () => {
        const source = overlay.querySelector('#ta-import-source').value, target = overlay.querySelector('#ta-import-target').value;
        const next = copy(serverBundle); next.slots[target] = copy(guestBundle.slots[source]); next.selectedSlot = Number(target);
        await backup(identity(user),serverBundle,'ก่อนนำเข้าตัวละคร');
        try { const result = await api('save',{method:'POST',body:JSON.stringify({expectedRevision:revision,bundle:next})}); await finish(user,next,result.revision); }
        catch (error) { if (error.code === 'account_changed') return; if (error.status === 409) { draft = {bundle:next,revision,dirty:true,savedAt:Date.now()}; await write(identity(user),draft); return showConflict(await api('save'),true); } throw error; }
      }},
      {label:'กลับ',kind:'secondary',run:() => chooseAccountSave(user,{bundle:serverBundle,revision})}
    ]);
  }
  // The account server cannot be reached: never hold the player at a wall.
  // The last signed-in account's own local copy starts by itself after a few
  // seconds; its progress stays queued and is sent when the server answers.
  const OFFLINE_AUTOSTART_SECONDS = 5;
  function playOffline(user,cached) {
    state.offline = true;
    return finish(user,cached.bundle,cached.revision,!!cached.dirty);
  }
  function offerOffline(user,cached) {
    const layer = panel('เล่นต่อขณะออฟไลน์','<p class="ta-intro">เชื่อมต่อเซฟออนไลน์ไม่ได้ แต่เครื่องนี้มีตัวละครของ <strong>' + escaped(user.username) + '</strong> เมื่อออนไลน์จะตรวจเซฟจากอีกเครื่องก่อนอัปโหลด</p>' + summaries(cached.bundle) + '<p class="ta-hint" id="ta-autostart"></p>',[
      {label:'เล่นเซฟของบัญชีในเครื่องนี้',run:() => playOffline(user,cached)},
      {label:'ลองเชื่อมต่ออีกครั้ง',kind:'secondary',run:() => authenticated(user)},
      {label:'ใช้บัญชีอื่น / เล่นในเครื่อง',kind:'quiet',run:() => credentialsScreen()}
    ]);
    const card = layer.querySelector('.ta-card');
    let left = OFFLINE_AUTOSTART_SECONDS;
    const tick = () => {
      if (started || layer.hidden || layer.querySelector('.ta-card') !== card) return;
      const note = card.querySelector('#ta-autostart');
      if (left <= 0) { action(() => playOffline(user,cached)); return; }
      if (note) note.textContent = 'จะเริ่มเล่นด้วยเซฟในเครื่องอัตโนมัติใน ' + left + ' วินาที';
      left--; setTimeout(tick,1000);
    };
    card.addEventListener('pointerdown',() => { left = Infinity; const note = card.querySelector('#ta-autostart'); if (note) note.textContent = ''; },{once:true});
    tick();
  }
  // `note` is shown under the buttons: why the previous attempt did not go
  // through. Every failure here leaves the local save and its draft untouched.
  // `restored` (restoreMarker()) means the local save was just restored from one of
  // the game's offline backups: the screen says so and the restored save is the
  // default (first, primary) button; the online copy is the second choice.
  async function showConflict(cloud,beforeStart = false,note = '',restored = null) {
    state.conflict = true; state.pending = true; conflictSave = cloud;
    if (note) state.error = note;
    const server = withGold(bundleOf(cloud.bundle || blank())), local = withGold(copy(draft.bundle),server), revision = Number(cloud.revision) || 0;
    // The copy saved last (the heroes' saved_at) is offered first: a local save newer than
    // the online one is not "a newer save from another device".
    const localFirst = !!restored || newest(local) > newest(server);
    const useOnline = {label:localFirst && !restored ? 'ใช้เซฟออนไลน์ (เก่ากว่า)' : 'ใช้เซฟออนไลน์ล่าสุด',kind:localFirst ? 'secondary' : 'primary',run:async () => {
      if (started) transitioning = true;
      await backup(identity(state.user),local,restored ? 'เซฟที่กู้คืน ก่อนเลือกเซฟออนไลน์' : 'ก่อนเลือกเซฟออนไลน์');
      draft = {bundle:server,revision,dirty:false,savedAt:Date.now()}; await write(identity(state.user),draft);
      state.conflict = false; state.pending = false; state.error = '';
      if (beforeStart) await finish(state.user,server,revision); else { await write('stagedSwitch',{identity:identity(state.user),bundle:server}); location.reload(); }
    }};
    const useLocal = {label:restored ? 'ใช้เซฟที่กู้คืน (ส่งขึ้นออนไลน์)' : localFirst ? 'ใช้เซฟในเครื่องนี้ (ใหม่กว่า)' : 'ยืนยันใช้เซฟในเครื่องแทนออนไลน์',kind:localFirst ? 'primary' : 'secondary',run:async () => {
      if (started) transitioning = true;
      feedback('กำลังส่งเซฟในเครื่องขึ้นออนไลน์…',false);
      await backup(identity(state.user),server,'ก่อนแทนเซฟออนไลน์ด้วยเซฟในเครื่อง');
      let result;
      try { result = await api('save',{method:'POST',body:JSON.stringify({expectedRevision:revision,bundle:local})}); }
      catch (error) {
        transitioning = false;
        if (error.code === 'account_changed' || error.status === 401) return;
        if (error.status === 409) {
          // The online copy moved again (another device is still uploading, or
          // this screen was stale). Re-read it and say so instead of a silent redraw.
          return showConflict(await api('save'),beforeStart,'ยังส่งไม่ได้: ออนไลน์มีเซฟใหม่กว่าอีกครั้ง ' + serverDetail(error).trim() + ' ถ้าอีกเครื่องยังเปิดเกมอยู่ ให้ปิดก่อน แล้วตรวจรายการด้านบนและกดยืนยันอีกครั้ง',restored);
        }
        throw error;
      }
      draft = {bundle:local,revision:result.revision,dirty:false,savedAt:Date.now()}; await write(identity(state.user),draft);
      state.conflict = false; state.pending = false; state.error = '';
      if (beforeStart) await finish(state.user,local,result.revision); else { await write('stagedSwitch',{identity:identity(state.user),bundle:local}); location.reload(); }
    }};
    const later = beforeStart ? {label:'เล่นเซฟในเครื่องก่อน ค่อยส่งออนไลน์ภายหลัง',kind:'quiet',run:() => finish(state.user,local,revision,true)}
      : {label:'กลับเข้าเกม เก็บเซฟไว้ในเครื่องก่อน',kind:'quiet',run:closePanel};
    const slotsNote = restored && restored.slots.length ? ' (ช่อง ' + escaped(restored.slots.join(', ')) + ')' : '';
    const intro = restored
      ? '<p class="ta-intro">คุณเพิ่งกู้คืนเซฟในเครื่อง — จะใช้เซฟที่กู้คืนหรือเซฟออนไลน์?</p><p class="ta-hint">เซฟที่กู้คืนจากสำเนาสำรองในเครื่องนี้' + slotsNote + ' ยังไม่ได้ส่งขึ้นออนไลน์ ตัวละครและไอเทมจะใช้ทั้งชุด ไม่มีการรวมข้อมูลอัตโนมัติ สำเนาอีกชุดจะเก็บในเครื่องนี้</p>'
      : '<p class="ta-intro">มีความคืบหน้าสองชุด กรุณาเลือกชุดที่จะเล่นต่อ ตัวละครและไอเทมจะใช้ทั้งชุด ไม่มีการรวมข้อมูลอัตโนมัติ สำเนาอีกชุดจะเก็บในเครื่องนี้</p>';
    panel(restored ? 'เซฟที่กู้คืน หรือเซฟออนไลน์' : localFirst ? 'เซฟในเครื่องนี้ใหม่กว่าเซฟออนไลน์' : 'พบเซฟใหม่จากอีกเครื่อง',intro + '<div class="ta-compare"><div><h3>' + (restored ? 'ที่กู้คืนในเครื่องนี้' : 'ในเครื่องนี้') + '</h3>' + summaries(local) + '</div><div><h3>' + (localFirst && !restored ? 'ออนไลน์ (เก่ากว่า)' : 'ออนไลน์ล่าสุด') + '</h3>' + summaries(server) + '</div></div>',
      localFirst ? [useLocal,useOnline,later] : [useOnline,useLocal,later],
      {foot:restored ? 'เซฟที่กู้คืนจะแทนข้อมูลออนไลน์ล่าสุด เลือกเซฟออนไลน์แทนได้ถ้ากู้คืนผิดชุด' : 'เลือกเซฟในเครื่องจะแทนข้อมูลออนไลน์ล่าสุด โปรดตรวจชื่อและเลเวลก่อนยืนยัน'});
    if (note) feedback(note);
  }
  function scheduleUpload(delay = 1200) {
    clearTimeout(saveTimer);
    if (state.user && state.pending && !state.conflict) saveTimer = setTimeout(() => { flush().catch(() => {}); },delay);
  }
  async function flush() {
    clearTimeout(saveTimer);
    if (uploadPromise) return uploadPromise;
    if (!state.user || !state.pending || state.conflict || !draft || !navigator.onLine) { if (!navigator.onLine) state.offline = true; return; }
    uploadPromise = (async () => {
      state.syncing = true;
      let lastOutgoing = null;
      try {
        while (state.pending && !state.conflict && navigator.onLine) {
          const outgoing = copy(draft.bundle), expectedRevision = state.revision;
          lastOutgoing = outgoing;
          noteSent(outgoing,expectedRevision);
          await writeChain;
          const result = await api('save',{method:'POST',body:JSON.stringify({expectedRevision,bundle:outgoing})});
          state.revision = result.revision; state.error = '';
          const unchanged = equal(outgoing,draft.bundle);
          draft = {bundle:copy(draft.bundle),revision:result.revision,dirty:!unchanged,savedAt:Date.now()};
          state.pending = !unchanged;
          await queueWrite(identity(state.user),draft);
        }
      } catch (error) {
        state.error = thaiError(error);
        if (error.code === 'account_changed' || error.status === 401) return;
        if (error.status === 409) {
          try {
            const latest = await api('save');
            const server = withGold(bundleOf(latest.bundle || blank()));
            withGold(draft.bundle,server); if (lastOutgoing) withGold(lastOutgoing,server);
            if (equal(server,draft.bundle) || (lastOutgoing && equal(server,lastOutgoing)) || isOwnUpload(sent,server,Number(latest.revision))) {
              const same = equal(server,draft.bundle);
              state.revision = latest.revision; state.pending = !same; state.error = '';
              draft = {bundle:copy(draft.bundle),revision:latest.revision,dirty:!same,savedAt:Date.now()};
              await queueWrite(identity(state.user),draft);
              if (!same) { scheduleUpload(100); return; }
            } else { state.conflict = true; await showConflict(latest); }
          } catch (_) {
            // The online save could not be read (still offline): never stop syncing over
            // it. The upload is tried again; its next 409 reads the online save again.
            // (This used to set conflict with no screen: nothing was uploaded for the rest
            // of the session, and the next start offered the stale online copy first.)
          }
        }
        if (state.pending && !state.conflict) scheduleUpload(30000);
        // Network failures retain the draft and retry on reconnect, never with
        // a server revision that was not actually acknowledged.
      } finally { state.syncing = false; uploadPromise = null; }
    })();
    return uploadPromise;
  }
  window.toonCloudSave = function (serializedBundle) {
    try {
      const bundle = bundleOf(serializedBundle);
      if (!initDone || transitioning) return;
      if (goldUnknown && !(bundle.storageGold > 0)) delete bundle.storageGold; else goldUnknown = false;
      if (!state.user) { draft = {bundle,revision:0,dirty:false,savedAt:Date.now()}; queueWrite('guest',draft).catch(error => { state.error = thaiError(error); }); return; }
      draft = {bundle,revision:state.revision,dirty:true,savedAt:Date.now()};
      state.pending = true;
      queueWrite(identity(state.user),draft).catch(error => { state.error = thaiError(error); });
      scheduleUpload();
    } catch (error) { state.error = thaiError(error); }
  };
  // The page is going (session.js, after the game's last save). The draft queued above and
  // the engine's own copy of its files take several turns to be stored, and are lost with
  // the page: up to ten seconds of play on every reload, new version or closed tab. WebKit
  // drops even what is put into IndexedDB within this very event; localStorage it keeps. The
  // next page takes the draft from there (takeLateSave).
  const LATE_KEY = 'toon_late_save_v1';
  window.toonAccountsLeaving = function () {
    if (!initDone || transitioning || !draft || !cacheDB) return;
    const key = state.user ? identity(state.user) : 'guest';
    try { localStorage.setItem(LATE_KEY,JSON.stringify({key,draft})); }
    catch (_) { // Full, or refused: Chrome still stores what is committed at once.
      try {
        const tx = cacheDB.transaction('records','readwrite');
        tx.objectStore('records').put(copy(draft),key);
        if (tx.commit) tx.commit();
      } catch (_) { /* The next page finds the last save that was stored. */ }
    }
  };
  async function takeLateSave() {
    let late = null;
    try { late = JSON.parse(localStorage.getItem(LATE_KEY)); } catch (_) { /* None. */ }
    if (late && typeof late.key === 'string' && late.draft && late.draft.bundle) {
      const stored = await read(late.key);
      // Kept in IndexedDB as well by now (the page lived on), or not.
      if (Number(late.draft.savedAt) > (Number(stored && stored.savedAt) || 0)) { const draft = currentRecord(late.key,late.draft); await write(late.key,{...draft,bundle:bundleOf(draft.bundle)}); }
    }
    try { localStorage.removeItem(LATE_KEY); } catch (_) {}
  }
  async function logout() {
    feedback('กำลังบันทึกก่อนออกจากบัญชี…',false);
    await writeChain;
    if (state.pending && !state.conflict && navigator.onLine) await flush();
    if (state.pending || state.conflict) {
      panel('มีเซฟที่ยังไม่ส่งออนไลน์','<p class="ta-intro">ความคืบหน้าของ <strong>' + escaped(state.user.username) + '</strong> เก็บอยู่ในเครื่องนี้ หากออกตอนนี้ เครื่องอื่นจะยังไม่เห็นเซฟล่าสุด ล็อกอินบัญชีเดิมบนเครื่องนี้เพื่อส่งเซฟภายหลังได้</p>',[
        {label:'กลับเข้าเกม รอส่งเซฟก่อน',run:closePanel},
        {label:'ออกโดยเก็บเซฟค้างส่งไว้ในเครื่อง',kind:'secondary',run:() => completeLogout(true)}
      ]); return;
    }
    await completeLogout(false);
  }
  async function completeLogout(allowOffline) {
    transitioning = true;
    await writeChain;
    try { await api('logout',{method:'POST',body:'{}'}); }
    catch (error) { if (!allowOffline) throw error; }
    await write('forceGate',true);
    await write('lastUser',null);
    forgetPlace();
    location.reload();
  }
  async function backupPanel() {
    const owner = identity(state.user), copies = (await read('backups:' + owner)) || [];
    if (!copies.length) {
      panel('สำเนาเซฟในเครื่อง','<p class="ta-intro">ยังไม่มีสำเนาย้อนหลัง สำเนาจะเก็บเมื่อเลือกแก้เซฟสองชุดหรือนำเข้าตัวละคร</p>',[{label:'กลับ',run:window.toonOpenAccountPanel}]);
      return;
    }
    const buttons = copies.slice().reverse().map(entry => ({
      label:entry.label + ' · ' + new Date(entry.savedAt).toLocaleDateString('th-TH'),kind:'secondary',
      run:async () => {
        if (uploadPromise) await uploadPromise;
        let current = draft ? draft.bundle : blank(), revision = state.revision;
        if (state.user && navigator.onLine) {
          const cloud = await api('save'); current = bundleOf(cloud.bundle || blank()); revision = cloud.revision;
        }
        panel('ตรวจสำเนาก่อนนำกลับมาใช้','<p class="ta-intro">เลือกสำเนานี้จะแทนตัวละครทั้ง ' + SLOT_COUNT + ' ช่องของ ' + escaped(state.user ? state.user.username : 'เซฟในเครื่อง') + ' จะเก็บชุดปัจจุบันเป็นสำเนาก่อน แล้วเปิดเกมใหม่</p><div class="ta-compare"><div><h3>ชุดปัจจุบัน</h3>' + summaries(current) + '</div><div><h3>สำเนาที่เลือก</h3>' + summaries(entry.bundle) + '</div></div>',[
          {label:'ยืนยันใช้สำเนานี้และเปิดใหม่',run:async () => {
            transitioning = true; await writeChain;
            await backup(owner,current,'ก่อนนำสำเนากลับมาใช้');
            // (A copy from before the storage held gold: none, as its heroes' own gold is from then.)
            const selected = withGold(bundleOf(entry.bundle));
            await write(owner,{bundle:selected,revision,dirty:!!state.user,savedAt:Date.now()});
            await write('stagedSwitch',{identity:owner,bundle:selected});
            // On the next gate, the normal revision check handles an update
            // made on another device while this review was open.
            location.reload();
          }},
          {label:'กลับ',kind:'secondary',run:backupPanel}
        ]);
      }
    }));
    panel('สำเนาเซฟในเครื่อง','<p class="ta-intro">เลือกดูตัวละครก่อนนำกลับมาใช้ สำเนาแยกตามบัญชี และเก็บล่าสุดได้ 12 ชุดบนเครื่องนี้</p>',buttons.concat([{label:'กลับ',kind:'quiet',run:window.toonOpenAccountPanel}]));
  }
  // The saves the server keeps of this account, and what the shared storage held in each.
  async function historyPanel() {
    feedback('กำลังดูประวัติเซฟออนไลน์…',false);
    const found = await api('save/history');
    const rows = (found.snapshots || []).map(row => {
      const at = new Date(row.updatedAt).toLocaleString('th-TH',{day:'numeric',month:'short',hour:'2-digit',minute:'2-digit'});
      return '<div class="ta-hero"><div><strong>' + escaped(at) + '</strong><small>' + (row.storage == null ? 'ไม่มีข้อมูลคลังรวม' : 'คลังรวม ' + escaped(row.storage) + ' ช่อง' + goldText(row.gold)) + '</small></div></div>';
    }).join('');
    panel('ประวัติเซฟออนไลน์','<p class="ta-intro">เซิร์ฟเวอร์เก็บเซฟล่าสุดไม่กี่ครั้ง และเซฟสุดท้ายของแต่ละวัน</p>' + (rows ? '<div class="ta-heroes">' + rows + '</div>' : '<p class="ta-empty">ยังไม่มีเซฟที่เก็บไว้</p>'),[{label:'กลับ',run:window.toonOpenAccountPanel}]);
  }
  window.toonOpenAccountPanel = function () {
    if (!initDone || transitioning) return;
    if (state.accountChanged) { accountChanged(); return; }
    if (state.authExpired) { sessionExpired(); return; }
    const current = state.user;
    const status = state.conflict ? 'มีเซฟสองชุด รอเลือกความคืบหน้า' : state.pending ? (state.offline ? 'ออฟไลน์ · เก็บเซฟไว้ในเครื่อง รอส่งออนไลน์' : 'กำลังรอส่งเซฟล่าสุดออนไลน์') : current ? 'เซฟออนไลน์พร้อมเล่นต่อบนเครื่องอื่น' : 'เซฟอยู่ในเครื่องนี้';
    panel(current ? 'บัญชี ' + current.username : 'เล่นในเครื่องนี้','<p class="ta-status-line"><span class="ta-status-dot ' + (state.conflict || state.pending ? 'pending' : '') + '"></span>' + escaped(status) + '</p>' + (state.error ? '<p class="ta-hint">' + escaped(state.error) + '</p>' : '') + (draft ? summaries(draft.bundle) : ''),[
      {label:'กลับเข้าเกม',run:closePanel},
      {label:'สำเนาเซฟในเครื่อง',kind:'secondary',run:backupPanel},
      ...(current ? [
        {label:'ประวัติเซฟออนไลน์',kind:'secondary',run:historyPanel},
        {label:state.conflict ? 'เลือกเซฟที่จะใช้' : 'ส่งเซฟออนไลน์ตอนนี้',kind:'secondary',run:async () => { if (state.conflict) await showConflict(conflictSave || await api('save')); else { await flush(); if (!state.panelOpen || state.conflict) return; feedback(state.pending ? state.error || 'ยังส่งไม่ได้ เซฟในเครื่องยังอยู่' : 'บันทึกออนไลน์แล้ว',state.pending); } }},
        {label:'ออกจากบัญชี / เปลี่ยนบัญชี',kind:'quiet',run:logout}
      ] : [{label:'เข้าสู่ระบบ / สร้างบัญชี',kind:'secondary',run:() => credentialsScreen()}])
    ]);
  };
  // Resolves once every queued local draft write has reached IndexedDB.
  window.toonAccountsSettle = () => writeChain.catch(() => {});
  window.toonCloudStatus = () => JSON.stringify({...state,modalOpen:state.panelOpen,user:state.user ? {id:state.user.id,username:state.user.username} : null});
  window.toonCloudModalOpen = () => state.panelOpen;
  // The page was closed under the player, maybe hours ago: has the account been played on
  // another device since, or is it signed out? One short look; no answer (offline, a slow
  // network) means going on with this device's save, as offline.
  async function movedOn(last,cached) {
    if (navigator.onLine === false) return false;
    try {
      const session = await api('session',{timeout:4000});
      if (!session.user || String(session.user.id) !== String(last.id)) return true;
      state.user = {id:String(last.id),username:String(last.username)};
      const cloud = await api('save',{timeout:6000}), revision = Number(cloud.revision) || 0;
      return revision !== cached.revision && !isOwnUpload(await read(sentKey(last)),bundleOf(cloud.bundle || blank()),revision);
    } catch (_) { return state.accountChanged; }
  }
  // The draft of a page from before the storage held gold, taken over by this one without a
  // look at the online save: what gold does that hold? Asked once; the drafts written from
  // now on say it themselves. No answer: goldUnknown.
  async function askGold(last,cached) {
    if (navigator.onLine === false) return;
    try {
      const cloud = await api('save',{timeout:6000}), revision = Number(cloud.revision) || 0, online = bundleOf(cloud.bundle || blank());
      if (String(cloud.userId) === String(last.id) && (revision === cached.revision || isOwnUpload(sent,online,revision))) withGold(cached.bundle,online);
    } catch (_) { /* Signed out or offline: this device's save goes on. */ }
  }
  window.toonAccountsReady = function () {
    if (readyPromise) return readyPromise;
    readyPromise = new Promise(resolve => { readyResolve = resolve; });
    // The game refreshed itself (session.js, window.toonRefresh): the same player goes on
    // with the save it just wrote. No screen to tap, no question, no wait for the network.
    const returning = !!(window.toonRefresh && window.toonRefresh.returning);
    (async () => {
      if (!returning) panel('เตรียมการผจญภัย','<p class="ta-intro">กำลังตรวจบัญชีและสำรองตัวละครในเครื่อง…</p>');
      try {
        let locked = await acquireSaveLock();
        // The page before this one may still be letting go of the lock.
        for (let tries = 0; !locked && returning && tries < 20; tries++) { await new Promise(resolve => setTimeout(resolve,150)); locked = await acquireSaveLock(); }
        if (!locked) {
          panel('เกมเปิดอยู่ในแท็บอื่น','<p class="ta-intro">กรุณาปิดเกมในแท็บหรือหน้าต่างอื่นก่อน เพื่อป้องกันตัวละครของแต่ละบัญชีเขียนทับกัน หากเบราว์เซอร์นี้ไม่รองรับระบบล็อกเซฟ ให้เปิดด้วย Safari รุ่นปัจจุบัน</p>',[{label:'ปิดแท็บอื่นแล้ว ลองใหม่',run:() => location.reload()}]);
          return;
        }
        await storage(); await takeLateSave();
        const staged = await read('stagedSwitch');
        if (staged) { await installBundle(bundleOf(staged.bundle)); await write('activeIdentity',staged.identity); await write('stagedSwitch',null); }
        await preserveActiveFiles(); initDone = true;
        const forceGate = await read('forceGate'), guestMode = await read('guestMode');
        // A save restored from a backup is asked about first, as on any start.
        if (returning && !forceGate && !await restoreMarker()) {
          if (guestMode) return await guest();
          const last = await read('lastUser'), cached = last && await read(identity(last));
          if (cached && !(window.toonRefresh.returning.fell && await movedOn(last,cached))) {
            // The answer to the last upload may have been lost with the page: the draft
            // then goes on from it (flush), as after any lost answer.
            sent = (await read(sentKey(last))) || null;
            if (lacksGold(cached.bundle)) await askGold(last,cached);
            return await finish(last,cached.bundle,cached.revision,!!cached.dirty);
          }
          if (state.accountChanged) return;
          state.user = null;
        }
        if (navigator.onLine === false) {
          // Offline (airplane mode): no login wall. Continue as the last
          // account or as the local player, whichever was used last.
          state.offline = true;
          const last = await read('lastUser');
          const cached = last && await read(identity(last));
          if (!forceGate && !guestMode && last && cached) return await playOffline(last,cached);
          if (!forceGate && guestMode) return await guest();
          credentialsScreen(); feedback('ออฟไลน์อยู่ · เข้าสู่ระบบได้เมื่อต่ออินเทอร์เน็ต หรือกด "เล่นในเครื่องนี้ก่อน"');
          return;
        }
        if (forceGate || guestMode) return credentialsScreen();
        try {
          const session = await api('session',{timeout:8000});
          if (session.user) return await authenticated(session.user);
          credentialsScreen();
        } catch (error) {
          if (error.code === 'account_changed') return;
          state.error = thaiError(error);
          const last = await read('lastUser');
          const cached = last && await read(identity(last));
          // Unreachable = no answer, a timeout, a server outage, or a page
          // instead of the API (captive portal Wi-Fi).
          const unreachable = state.offline || !error.status || error.status >= 500;
          if (unreachable && last && cached) { state.offline = true; offerOffline(last,cached); }
          else { credentialsScreen(); feedback(state.error); }
        }
      } catch (error) {
        panel('ยังเปิดเซฟในเครื่องไม่ได้','<p class="ta-intro">' + escaped(thaiError(error)) + '</p><p class="ta-hint">เซฟเดิมจะไม่ถูกลบ กรุณาปิดแท็บเกมอื่น ตรวจว่าพื้นที่จัดเก็บของ Safari เปิดใช้งาน แล้วลองใหม่</p>',[{label:'ลองใหม่',run:() => location.reload()}]);
      }
    })();
    return readyPromise;
  };
  // --- Talking to the world players (AI chat, hosting/worker/chat.mjs) ----------------
  // The game sends a line with toonChatSend and polls toonChatPoll for the answer; the
  // text is typed in an HTML bar (toonChatCompose) so Thai input works on iPhone.
  const chatReplies = new Map();
  let chatSeq = 0, composer = null, composed = null;
  function chatError(error) {
    if (error.code === 'too_many_messages') return 'คุยเร็วไปหน่อย รอสักครู่แล้วค่อยพิมพ์ใหม่นะ';
    if (error.code === 'chat_unavailable') return 'ระบบคุยกับผู้เล่น AI ยังไม่เปิดใช้งาน';
    if (error.code === 'chat_busy' || error.code === 'chat_failed') return 'ตอนนี้ตอบไม่ได้ ลองพิมพ์ใหม่อีกครั้งนะ';
    if (error.code === 'not_authenticated' || error.code === 'account_changed') return 'เข้าสู่ระบบบัญชีออนไลน์ก่อนถึงจะคุยกับผู้เล่นได้';
    if (state.offline || !error.status) return 'ออฟไลน์อยู่ ต่ออินเทอร์เน็ตก่อนถึงจะคุยได้';
    return 'ส่งข้อความไม่สำเร็จ ลองใหม่อีกครั้ง';
  }
  window.toonChatSend = function (requestJson) {
    const id = ++chatSeq;
    chatReplies.set(id, null);
    if (!state.user) {
      chatReplies.set(id, JSON.stringify({error:'signed_out', message:'เข้าสู่ระบบบัญชีออนไลน์ก่อนถึงจะคุยกับผู้เล่นได้'}));
      return id;
    }
    api('chat',{method:'POST', body:String(requestJson), timeout:30000})
      .then(data => chatReplies.set(id, JSON.stringify({reply:String(data.reply || ''), action:String(data.action || 'none')})))
      .catch(error => chatReplies.set(id, JSON.stringify({error:error.code || 'failed', message:chatError(error)})));
    return id;
  };
  window.toonChatPoll = function (id) {
    const value = chatReplies.get(Number(id));
    if (value == null) return '';
    chatReplies.delete(Number(id));
    return value;
  };
  window.toonChatCompose = function (optionsJson) {
    let options = {};
    try { options = JSON.parse(optionsJson || '{}'); } catch (error) { options = {}; }
    composed = null;
    if (!composer) {
      composer = document.createElement('form');
      composer.id = 'toon-chat-compose';
      composer.setAttribute('autocomplete','off');
      composer.style.cssText = 'position:fixed;left:50%;top:max(10px,env(safe-area-inset-top));transform:translateX(-50%);z-index:2147483000;display:none;'
        + 'width:min(720px,calc(100vw - 24px));box-sizing:border-box;padding:10px;border-radius:14px;background:rgba(10,16,34,.94);'
        + 'border:1px solid rgba(143,240,255,.5);box-shadow:0 8px 30px rgba(0,0,0,.45);font-family:inherit;color:#fff';
      composer.innerHTML = '<div data-title style="font-size:15px;margin:0 2px 8px;color:#8ff0ff"></div>'
        + '<div style="display:flex;gap:8px"><input data-text maxlength="200" enterkeyhint="send" style="flex:1;min-width:0;font-size:17px;padding:10px 12px;border-radius:10px;border:1px solid rgba(255,255,255,.3);background:#0b1430;color:#fff">'
        + '<button type="submit" style="font-size:16px;min-height:44px;padding:0 16px;border-radius:10px;border:0;background:#2bb3ff;color:#04122b;font-weight:700">ส่ง</button>'
        + '<button type="button" data-cancel style="font-size:16px;padding:0 12px;border-radius:10px;border:1px solid rgba(255,255,255,.35);background:transparent;color:#fff">ปิด</button></div>';
      const input = composer.querySelector('[data-text]');
      composer.addEventListener('submit', event => {
        event.preventDefault();
        const text = input.value.trim();
        if (!text) return;
        composed = JSON.stringify({text});
        input.value = '';
        input.blur();
        composer.style.display = 'none';
      });
      composer.querySelector('[data-cancel]').addEventListener('click', () => {
        composed = JSON.stringify({cancel:true});
        input.blur();
        composer.style.display = 'none';
      });
      // Keys typed here belong to the bar, not to the game under it.
      ['keydown','keyup','keypress'].forEach(type => composer.addEventListener(type, event => event.stopPropagation()));
      document.body.appendChild(composer);
    }
    composer.querySelector('[data-title]').textContent = String(options.title || 'พิมพ์ข้อความ');
    const input = composer.querySelector('[data-text]');
    input.placeholder = String(options.placeholder || 'พิมพ์ข้อความ…');
    composer.style.display = 'block';
    try { input.focus({preventScroll:true}); } catch (error) { input.focus(); }
    return true;
  };
  window.toonChatComposed = function () {
    if (composed === null) return '';
    const value = composed;
    composed = null;
    return value;
  };
  window.toonChatComposeClose = function () {
    if (composer) composer.style.display = 'none';
  };
  window.addEventListener('online',() => { state.offline = false; scheduleUpload(100); });
  window.addEventListener('offline',() => { state.offline = true; });
  document.addEventListener('visibilitychange',() => {
    if (document.visibilityState === 'hidden') flush().catch(() => {});
    else if (navigator.onLine) scheduleUpload(500);
  });
})();
