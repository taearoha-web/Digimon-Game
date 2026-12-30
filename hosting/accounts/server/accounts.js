/** Portable Cloudflare Worker / Vinext account API. No framework dependencies. */
const ITERATIONS = 100_000;
const SESSION_SECONDS = 30 * 24 * 60 * 60;
const COOKIE = '__Host-toon_session';
const MAX_PROFILE_BYTES = 1_048_576;
// Character slots per account (Game.SLOT_COUNT in the game).
const MAX_SLOTS = 10;
// A bag holds at most 100 pieces, plus Game.BAG_OVERFLOW (8) a pair of the Legendary Guild
// Wings can leave past its size when the bag and the shared storage are both full.
const MAX_INV = 108;
// The storage every character shares (SharedStorage in the game): a top-level list of
// items. SharedStorage.SIZE (150) is the room for deposits; the game moves the old
// per-character storages (80 each) in without losing any, so it may hold up to
// 150 + 10 * 80. "storageMigrated" records the moved items ({key: count}), "storageGold"
// the gold lying in it (as much as one character may carry).
const MAX_SHARED_STORAGE = 950;
const MAX_STORAGE_KEYS = 4000;
// D1 limits each row / string to approximately 2 MB. Leave space for revision,
// user ID and timestamp columns, and return an explicit size error beforehand.
const MAX_BUNDLE_BYTES = 1_800_000;
const MAX_REQUEST_BYTES = MAX_BUNDLE_BYTES + 8192;
const ENCODER = new TextEncoder();
const EMPTY_BUNDLE = JSON.stringify({slots: {}, selectedSlot: 1});
/** The world reopened for Friday 25 Dec 2026, 08:00 Thai time; the epoch is 06:00 that day
 * (the game's Game.WORLD_EPOCH; the test reads systems/core/game.gd): every character and
 * shared storage from before it was deleted. A character carries it as "world_epoch", the
 * bundle's shared storage as "storageEpoch". An upload holding a character or a non-empty
 * storage from before it is refused (old_world: an old build or an old device), and a save
 * stored before it is handed out without them (currentWorld). */
export const WORLD_EPOCH = 1798153200;
const CLASSES = new Set(['vagabond', 'warrior', 'archer', 'mage', 'priest', 'summoner', 'lancer', 'defender', 'assassin', 'darklord', 'bard', 'muaythai', 'gunslinger', 'lunar', 'mechanic', 'parasol']);
// Game.PARAGON_MAX (the star cap, ★500) and JobData: four level advancements, then the
// God promotion (adv 5, "เทพเจ้าแห่ง<อาชีพ>") that needs Lv.100 and 300 stars.
const MAX_STARS = 500;
// Game.SPECIAL_STATS: the special pool of ★301-★500 (paragon.special), one point a star
// past BASE_STARS, at most SPECIAL_CAP points a stat.
const BASE_STARS = 300;
const SPECIAL_STATS = new Set(['cdmg', 'pierce', 'guard', 'leech', 'cdr']);
const SPECIAL_CAP = 40;
// The Ascension (adv 6, JobData.ASCEND_ADV, "เปลี่ยนอาชีพขั้นที่ 6"): the ★500 trial's step.
const MAX_ADV = 6;
const GOD_ADV = 5;
const ASCEND_ADV = 6;
const ASCEND_STARS = 500;
const GOD_STARS = 300;
const COMMON_HEADERS = {
  'content-type': 'application/json; charset=utf-8',
  'cache-control': 'no-store, private',
  'pragma': 'no-cache',
  'x-content-type-options': 'nosniff',
  'referrer-policy': 'no-referrer',
};

class ApiError extends Error {
  constructor(status, code, message, details = {}) {
    super(message);
    this.status = status;
    this.code = code;
    this.details = details;
  }
}

function response(body, status = 200, extra = {}) {
  return new Response(JSON.stringify(body), {status, headers: {...COMMON_HEADERS, ...extra}});
}

function fail(status, code, message, details) {
  throw new ApiError(status, code, message, details);
}

function randomBytes(length) {
  return crypto.getRandomValues(new Uint8Array(length));
}

function hex(bytes) {
  return Array.from(bytes, byte => byte.toString(16).padStart(2, '0')).join('');
}

function fromHex(value) {
  if (typeof value !== 'string' || !/^[0-9a-f]+$/.test(value) || value.length % 2) return new Uint8Array();
  return Uint8Array.from(value.match(/../g), pair => parseInt(pair, 16));
}

function token() {
  return btoa(String.fromCharCode(...randomBytes(32))).replaceAll('+', '-').replaceAll('/', '_').replaceAll('=', '');
}

function recoveryCode() {
  return hex(randomBytes(20)).toUpperCase().match(/.{1,5}/g).join('-');
}

function cleanRecovery(value) {
  return typeof value === 'string' ? value.toUpperCase().replace(/[\s-]/g, '') : '';
}

async function sha256(value) {
  return hex(new Uint8Array(await crypto.subtle.digest('SHA-256', ENCODER.encode(value))));
}

async function passwordHash(password, salt, iterations = ITERATIONS) {
  const key = await crypto.subtle.importKey('raw', ENCODER.encode(password), 'PBKDF2', false, ['deriveBits']);
  const bytes = await crypto.subtle.deriveBits({name: 'PBKDF2', hash: 'SHA-256', salt: fromHex(salt), iterations}, key, 256);
  return hex(new Uint8Array(bytes));
}

function equalSecret(left, right) {
  // Always inspect a fixed 32-byte digest; no early exits on the first mismatch.
  const a = fromHex(left), b = fromHex(right);
  let difference = a.length ^ b.length;
  for (let i = 0; i < 32; i++) difference |= (a[i] ?? 0) ^ (b[i] ?? 0);
  return difference === 0 && a.length === 32;
}

function setCookie(sessionToken) {
  return `${COOKIE}=${sessionToken}; Path=/; Max-Age=${SESSION_SECONDS}; HttpOnly; Secure; SameSite=Strict`;
}

function clearCookie() {
  return `${COOKIE}=; Path=/; Max-Age=0; HttpOnly; Secure; SameSite=Strict`;
}

function readCookie(request) {
  const matches = (request.headers.get('cookie') ?? '').split(';').map(part => part.trim())
    .filter(part => part.startsWith(`${COOKIE}=`));
  if (matches.length !== 1) return null;
  const value = matches[0].slice(COOKIE.length + 1);
  return /^[A-Za-z0-9_-]{43}$/.test(value) ? value : null;
}

function dictionary(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

// Text length as the game counts it (characters, not UTF-16 units: an emoji is one).
function chars(value) {
  return [...value].length;
}

function integer(value, minimum = 0, maximum = 1_000_000_000_000) {
  return Number.isSafeInteger(value) && value >= minimum && value <= maximum;
}

function credentials(body) {
  const username = typeof body.username === 'string' ? body.username.trim().toLowerCase() : '';
  if (!/^[a-z0-9_]{3,24}$/.test(username)) fail(400, 'invalid_username', 'Use 3–24 letters, digits or underscores for the ID.');
  if (typeof body.password !== 'string' || body.password.length < 10 || body.password.length > 128) {
    fail(400, 'invalid_password', 'The password must contain 10–128 characters.');
  }
  return {username, password: body.password};
}

async function jsonBody(request, maxBytes = 4096) {
  if (!/^application\/json(?:\s*;|\s*$)/i.test(request.headers.get('content-type') ?? '')) {
    fail(415, 'json_required', 'Send application/json.');
  }
  const length = request.headers.get('content-length');
  if (length && (!/^\d+$/.test(length) || Number(length) > maxBytes)) fail(413, 'request_too_large', 'The request is too large.');
  const reader = request.body?.getReader();
  if (!reader) fail(400, 'invalid_json', 'Send a JSON object.');
  let size = 0;
  const chunks = [];
  try {
    for (;;) {
      const {value, done} = await reader.read();
      if (done) break;
      size += value.byteLength;
      if (size > maxBytes) {
        await reader.cancel();
        fail(413, 'request_too_large', 'The request is too large.');
      }
      chunks.push(value);
    }
  } finally {
    reader.releaseLock();
  }
  const bytes = new Uint8Array(size);
  let offset = 0;
  for (const chunk of chunks) {bytes.set(chunk, offset); offset += chunk.byteLength;}
  let body;
  try {body = JSON.parse(new TextDecoder('utf-8', {fatal: true}).decode(bytes));}
  catch {fail(400, 'invalid_json', 'Send valid JSON.');}
  if (!dictionary(body)) fail(400, 'invalid_json', 'Send a JSON object.');
  return body;
}

function validateJsonTree(value) {
  const pending = [[value, 0]];
  let visited = 0;
  while (pending.length) {
    const [node, depth] = pending.pop();
    if (++visited > 100_000 || depth > 40) fail(400, 'invalid_save', 'The save is too complex.');
    if (typeof node === 'number' && !Number.isFinite(node)) fail(400, 'invalid_save', 'Save numbers must be finite.');
    if (node && typeof node === 'object') {
      for (const [key, child] of Object.entries(node)) {
        if (key === '__proto__' || key === 'constructor' || key === 'prototype') fail(400, 'invalid_save', 'The save contains an invalid field.');
        pending.push([child, depth + 1]);
      }
    }
  }
}

function validateProfile(profile) {
  if (!dictionary(profile) || !CLASSES.has(profile.class) || !integer(profile.level, 1, 100)
      || !integer(profile.version ?? 1, 1, 1)) fail(400, 'invalid_save', 'The character class, level or save version is invalid.');
  for (const key of ['exp', 'points', 'skill_points', 'gold', 'hp', 'mp', 'kills', 'deaths', 'saved_at']) {
    if (key in profile && !integer(profile[key])) fail(400, 'invalid_save', `The character field ${key} is invalid.`);
  }
  if ('play_time' in profile && (typeof profile.play_time !== 'number' || profile.play_time < 0 || profile.play_time > 1e12)) fail(400, 'invalid_save', 'The character play time is invalid.');
  if ('adv' in profile && !integer(profile.adv, 0, MAX_ADV)) fail(400, 'invalid_save', 'The character advancement is invalid.');
  if ('bag_slots' in profile && !integer(profile.bag_slots, 40, 100)) fail(400, 'invalid_save', 'The bag capacity is invalid.');
  for (const key of ['name', 'zone', 'job', 'spawn_override', 'mount', 'pet']) {
    if (key in profile && typeof profile[key] !== 'string') fail(400, 'invalid_save', `The character field ${key} must be text.`);
  }
  // The pet (PetData in the game): a short id ("fire", "water", "earth"), "" before one is chosen.
  if ('pet' in profile && profile.pet.length > 16) fail(400, 'invalid_save', 'The character pet is invalid.');
  for (const key of ['resume', 'job3']) {
    if (key in profile && typeof profile[key] !== 'boolean') fail(400, 'invalid_save', `The character field ${key} must be boolean.`);
  }
  for (const key of ['attrs', 'skills', 'equip', 'quests', 'flags', 'boss_kills', 'pvp', 'tower', 'paragon', 'ach', 'look', 'daily']) {
    if (key in profile && !dictionary(profile[key])) fail(400, 'invalid_save', `The character field ${key} must be an object.`);
  }
  for (const key of ['inv', 'storage', 'loadout', 'party']) {
    if (key in profile && !Array.isArray(profile[key])) fail(400, 'invalid_save', `The character field ${key} must be a list.`);
  }
  const stars = profile.paragon?.level ?? 0;
  if (!integer(stars, 0, MAX_STARS)) fail(400, 'invalid_save', `The character stars must be 0 to ${MAX_STARS}.`);
  if (profile.paragon && 'special' in profile.paragon) {
    const special = profile.paragon.special;
    const values = dictionary(special) ? Object.entries(special) : null;
    if (!values || values.some(([key, value]) => !SPECIAL_STATS.has(key) || !integer(value, 0, SPECIAL_CAP))
        || values.reduce((sum, [, value]) => sum + value, 0) > Math.max(0, stars - BASE_STARS)) fail(400, 'invalid_save', 'The character special star points are invalid.');
  }
  if ((profile.adv ?? 0) >= GOD_ADV && (profile.level !== 100 || stars < GOD_STARS)) fail(400, 'invalid_save', `The God promotion needs level 100 and ${GOD_STARS} stars.`);
  if ((profile.adv ?? 0) >= ASCEND_ADV && stars < ASCEND_STARS) fail(400, 'invalid_save', `The Ascension (adv 6) needs ${ASCEND_STARS} stars.`);
  // Mounts: {id: level 0-5}; saves from before mount levels kept a list of owned ids.
  if ('mounts' in profile) {
    const mounts = profile.mounts;
    const ok = Array.isArray(mounts)
      ? mounts.length <= 64 && mounts.every(value => typeof value === 'string')
      : dictionary(mounts) && Object.keys(mounts).length <= 64 && Object.values(mounts).every(value => integer(value, 0, 5));
    if (!ok) fail(400, 'invalid_save', 'The character mounts are invalid.');
  }
  for (const key of ['attrs', 'skills', 'boss_kills', 'pvp', 'tower', 'look']) {
    if (Object.values(profile[key] ?? {}).some(value => !integer(value))) fail(400, 'invalid_save', `The character field ${key} has invalid values.`);
  }
  if ((profile.inv?.length ?? 0) > MAX_INV || (profile.storage?.length ?? 0) > 80
      || (profile.loadout ?? []).some(value => typeof value !== 'string')
      || (profile.inv ?? []).some(value => !dictionary(value))
      || (profile.storage ?? []).some(value => !dictionary(value))
      || Object.values(profile.equip ?? {}).some(value => !dictionary(value))) fail(400, 'invalid_save', 'The inventory or skill loadout is invalid.');
  // The player's item lock (ItemData.LOCK_KEY in the game): only ever true where it is set.
  if ([...(profile.inv ?? []), ...(profile.storage ?? []), ...Object.values(profile.equip ?? {})]
      .some(item => 'lock' in item && item.lock !== true)) fail(400, 'invalid_save', 'An item lock is invalid.');
  // The gem system is gone from the game: no gem item and no gear with gems or sockets,
  // in the bag, an old storage, worn or on the stall (Game._valid_item refuses them too).
  if ([...(profile.inv ?? []), ...(profile.storage ?? []), ...Object.values(profile.equip ?? {}),
       ...(Array.isArray(profile.stall?.lots) ? profile.stall.lots.map(lot => lot?.item) : [])]
      .some(gemItem)) fail(400, 'invalid_save', 'Gems and gem sockets are no longer part of the game.');
  // Reward-shop costumes are items (RewardShop.costume_item in the game): in the bag or an
  // old storage, never worn as gear (the worn one is rshop.cos) and never on a stall.
  if ([...(profile.inv ?? []), ...(profile.storage ?? [])].some(item => costumeItem(item) && !validCostumeItem(item))
      || Object.values(profile.equip ?? {}).some(costumeItem)) fail(400, 'invalid_save', 'A costume item is invalid.');
  // The Dragon God's gear (DragonGearData in the game): the weapon and the 300-star wings.
  if ([...(profile.inv ?? []), ...(profile.storage ?? []), ...Object.values(profile.equip ?? {}),
       ...(Array.isArray(profile.stall?.lots) ? profile.stall.lots.map(lot => lot?.item) : [])]
      .some(item => dragonGear(item) && !validDragonGear(item))) fail(400, 'invalid_save', 'A Dragon God item is invalid.');
  // The 500-star class sets (Star500Gear in the game).
  if ([...(profile.inv ?? []), ...(profile.storage ?? []), ...Object.values(profile.equip ?? {}),
       ...(Array.isArray(profile.stall?.lots) ? profile.stall.lots.map(lot => lot?.item) : [])]
      .some(item => star500Gear(item) && !validStar500Gear(item))) fail(400, 'invalid_save', 'A 500-star set item is invalid.');
  // The Four Gods' set (ChaturGearData in the game).
  if ([...(profile.inv ?? []), ...(profile.storage ?? []), ...Object.values(profile.equip ?? {}),
       ...(Array.isArray(profile.stall?.lots) ? profile.stall.lots.map(lot => lot?.item) : [])]
      .some(item => chaturGear(item) && !validChaturGear(item))) fail(400, 'invalid_save', 'A Four Gods set item is invalid.');
  // The 350-star class sets (Star350Gear in the game).
  if ([...(profile.inv ?? []), ...(profile.storage ?? []), ...Object.values(profile.equip ?? {}),
       ...(Array.isArray(profile.stall?.lots) ? profile.stall.lots.map(lot => lot?.item) : [])]
      .some(item => star350Gear(item) && !validStar350Gear(item))) fail(400, 'invalid_save', 'A 350-star set item is invalid.');
  // The hero's guild (flags.guild): none (0) or one of the world's four (Alpha 1, Neverdie 2,
  // Titan 3, 3DLnw 4); flags.guild4 marks a save that went through the four-guild re-pick.
  if (profile.flags && 'guild' in profile.flags && !integer(profile.flags.guild, 0, GUILD_COUNT)) fail(400, 'invalid_save', 'The character guild is invalid.');
  // Who leads each guild (Game.set_guild_leader): {"<guild id>": "<member name>" | ""}.
  if ('guild_leaders' in profile) {
    const leaders = profile.guild_leaders;
    if (!dictionary(leaders) || Object.keys(leaders).length > 8
        || Object.keys(leaders).some(key => !GUILD_ID.test(key))
        || Object.values(leaders).some(value => typeof value !== 'string' || chars(value) > 64)) fail(400, 'invalid_save', 'The guild leaders are invalid.');
  }
  // The weekly guild league record (GuildLeague in the game): season numbers, up to 64
  // real wars a season (ints under fixed keys) and the secret shop's buy counts.
  if ('league' in profile && !validLeague(profile.league)) fail(400, 'invalid_save', 'The guild league record is invalid.');
  // The Legendary Guild Wings record (LegendWings in the game): who holds each season's pair.
  if ('legend_wings' in profile && !validLegendRecord(profile.legend_wings)) fail(400, 'invalid_save', 'The legendary guild wings record is invalid.');
  // The reward exchange (RewardShop in the game): league coins, event points, the unlocked
  // cosmetics and what is worn, the stones bought this week and the rounds already paid.
  if ('rshop' in profile && !validRewardShop(profile.rshop)) fail(400, 'invalid_save', 'The reward shop record is invalid.');
  // หนึ่งในใต้หล้า's weekly crown (MazeCrown in the game): the weeks worked out and the title's end.
  if ('mcrown' in profile && !validMazeCrown(profile.mcrown)) fail(400, 'invalid_save', 'The maze crown record is invalid.');
  // The weekly rare collection (WeeklyCollect in the game): the week's record and its pieces
  // (stackable jewels "wk<theme>_<rank>") in the bag, an old storage and on the stall.
  if ('wcol' in profile && !validWeeklyCollect(profile.wcol)) fail(400, 'invalid_save', 'The weekly collection record is invalid.');
  if ([...(profile.inv ?? []), ...(profile.storage ?? []),
       ...(Array.isArray(profile.stall?.lots) ? profile.stall.lots.map(lot => lot?.item) : [])]
      .some(item => weeklyPiece(item) && !validWeeklyPiece(item))) fail(400, 'invalid_save', 'A weekly collection piece is invalid.');
  // The Loy Krathong festival (LoyKrathong in the game): its record and its stackables
  // (jewel stacks "lk_*": materials, krathongs, the costume piece) wherever items go.
  if ('loyk' in profile && !validLoyKrathong(profile.loyk)) fail(400, 'invalid_save', 'The Loy Krathong record is invalid.');
  if ([...(profile.inv ?? []), ...(profile.storage ?? []),
       ...(Array.isArray(profile.stall?.lots) ? profile.stall.lots.map(lot => lot?.item) : [])]
      .some(item => loyKrathongItem(item) && !validLoyKrathongItem(item))) fail(400, 'invalid_save', 'A Loy Krathong item is invalid.');
  // The guild hall's notice the hero wrote as its guild's leader (GuildHallData.NOTICE_MAX).
  if ('hall_notice' in profile && (typeof profile.hall_notice !== 'string' || chars(profile.hall_notice) > HALL_NOTICE_MAX)) fail(400, 'invalid_save', 'The guild hall notice is invalid.');
  // Daily / weekly quests and the monthly reward pass (DailyPass in the game).
  if ('dpass' in profile) {
    const pass = profile.dpass;
    const lists = dictionary(pass) ? [pass.dq ?? [], pass.wq ?? []] : null;
    if (!lists || lists.some(list => !Array.isArray(list) || list.length > 8 || list.some(entry => !dictionary(entry)
          || typeof entry.id !== 'string' || !integer(entry.p ?? 0) || !integer(entry.t ?? 1, 1) || typeof (entry.c ?? false) !== 'boolean'))
        || ['day', 'week', 'month', 'pts', 'warn'].some(key => key in pass && !integer(pass[key], -1))
        || ('got' in pass && !integer(pass.got, 0, 2 ** 30 - 1))) fail(400, 'invalid_save', 'The daily quests or reward pass are invalid.');
  }
  // The dragon hunt week's record (DragonHunt in the game): the hunt, points, claimed
  // milestones (7 bits) and kill counters, all integers.
  if ('dhunt' in profile) {
    const hunt = profile.dhunt;
    if (!dictionary(hunt) || Object.keys(hunt).some(key => !['n', 'pts', 'got', 'kills', 'golden'].includes(key))
        || ('n' in hunt && !integer(hunt.n, -1, 100000))
        || ('got' in hunt && !integer(hunt.got, 0, 2 ** 7 - 1))
        || ['pts', 'kills', 'golden'].some(key => key in hunt && !integer(hunt[key], 0, 10000000))) fail(400, 'invalid_save', 'The dragon hunt record is invalid.');
  }
  // The hero's friends among the world players (Friends in the game): {list, asked}, each
  // {name: unix time}.
  if ('friends' in profile) {
    const book = profile.friends;
    if (!dictionary(book) || Object.entries(book).some(([key, names]) => !['list', 'asked'].includes(key) || !dictionary(names)
        || Object.keys(names).length > (key === 'list' ? 100 : 50)
        || Object.entries(names).some(([name, at]) => !name || name.length > 24 || !integer(at, 0, 100000000000)))) fail(400, 'invalid_save', 'The friends list is invalid.');
  }
  // The field bosses the hero saw fall (BossWorld in the game): {zone: {at, by}}.
  if ('bossw' in profile && !validBossWorld(profile.bossw)) fail(400, 'invalid_save', 'The field boss record is invalid.');
  // The maze war's record (MazeWar in the game): the hero's kills a week and the champions seen.
  if ('mazew' in profile && !validMaze(profile.mazew)) fail(400, 'invalid_save', 'The maze war record is invalid.');
  // The hero's stall (PlayerStall in the game): at most 10 lots of items with a price.
  if ('stall' in profile) {
    const stall = profile.stall;
    const lots = dictionary(stall) ? (stall.lots ?? []) : null;
    const log = dictionary(stall) ? (stall.log ?? []) : null;
    if (!Array.isArray(lots) || lots.length > 10 || !Array.isArray(log) || log.length > 40
        || lots.some(lot => !dictionary(lot) || !dictionary(lot.item) || costumeItem(lot.item) || !integer(lot.lot, 1) || !integer(lot.price, 1))
        || log.some(entry => !dictionary(entry))) fail(400, 'invalid_save', 'The character stall is invalid.');
  }
  // What the hero sold to the shop and can buy back (Buyback in the game).
  if ('buyback' in profile && !validBuyback(profile.buyback)) fail(400, 'invalid_save', 'The list of sold items is invalid.');
  if (ENCODER.encode(JSON.stringify(profile)).byteLength > MAX_PROFILE_BYTES) fail(413, 'save_too_large', 'Each character save must be at most 1 MiB.');
}

// The Dragon God's gear (DragonGearData in the game: keep these equal): a weapon of the
// class's own kind or a pair of 300-star wings, marked dragon: 1, Lv.400 (worn from 300
// stars), mythic (4), of one class, +0 to +15, and never a star, divine, set or legend piece.
const DRAGON_LEVEL = 400;
const DRAGON_WEAPONS = {warrior: 'sword', archer: 'bow', lancer: 'spear', mage: 'staff', priest: 'wand', summoner: 'lantern',
  defender: 'greatshield', assassin: 'dagger', darklord: 'scepter', bard: 'lute', muaythai: 'wraps', gunslinger: 'pistol',
  lunar: 'crescent', mechanic: 'hammer', parasol: 'umbrella'};
const DRAGON_STATS = new Set(['atk', 'matk', 'def', 'hp', 'mp', 'crit']);
const dragonGear = item => dictionary(item) && 'dragon' in item;
function validDragonGear(item) {
  if (item.dragon !== 1 || item.kind !== 'equip' || item.level !== DRAGON_LEVEL || item.rarity !== 4) return false;
  if (typeof item.class !== 'string' || !(item.class in DRAGON_WEAPONS) || !Object.hasOwn(DRAGON_WEAPONS, item.class)) return false;
  if (['star_tier', 'star_class', 'set_gear', 'collection', 'legend_week', 'legend_guild'].some(key => key in item)) return false;
  if (!integer(item.plus ?? 0, 0, 15)) return false;
  if (item.slot === 'weapon') {
    if (item.base !== DRAGON_WEAPONS[item.class]) return false;
  } else if (item.slot !== 'wings' || item.base !== 'wings' || item.wing !== item.class) return false;
  const stats = item.stats ?? {};
  return dictionary(stats) && Object.entries(stats).every(([key, value]) => DRAGON_STATS.has(key)
    && typeof value === 'number' && Number.isFinite(value) && value >= 0 && value <= 100_000);
}

// The 500-star class sets (Star500Gear in the game: keep these equal): the class weapon,
// armour, helm, boots, ring, amulet or wings, marked star500: 1, Lv.600 (worn from 500
// stars), mythic (4), of one class, +0 to +15, and never a star, divine, set, dragon or
// legend piece.
const STAR500_LEVEL = 600;
const STAR500_SLOTS = new Set(['weapon', 'armor', 'helm', 'boots', 'ring', 'amulet', 'wings']);
const star500Gear = item => dictionary(item) && 'star500' in item;
function validStar500Gear(item) {
  if (item.star500 !== 1 || item.kind !== 'equip' || item.level !== STAR500_LEVEL || item.rarity !== 4) return false;
  if (typeof item.class !== 'string' || !Object.hasOwn(DRAGON_WEAPONS, item.class)) return false;
  if (['star_tier', 'star_class', 'set_gear', 'collection', 'dragon', 'star350', 'chatur', 'legend_week', 'legend_guild'].some(key => key in item)) return false;
  if (!integer(item.plus ?? 0, 0, 15) || !STAR500_SLOTS.has(item.slot)) return false;
  if (item.slot === 'weapon') {
    if (item.base !== DRAGON_WEAPONS[item.class]) return false;
  } else if (item.slot === 'wings') {
    if (item.base !== 'wings' || item.wing !== item.class) return false;
  } else if (item.base !== item.slot) return false;
  const stats = item.stats ?? {};
  return dictionary(stats) && Object.entries(stats).every(([key, value]) => DRAGON_STATS.has(key)
    && typeof value === 'number' && Number.isFinite(value) && value >= 0 && value <= 100_000);
}

// The Four Gods' set (ChaturGearData in the game): one class's weapon, armour, helm, boots,
// ring, amulet or wings, marked chatur: 1, Lv.600, mythic (4); the ring and the amulet
// stay +0; never any other set's piece.
const CHATUR_LEVEL = 600;
const CHATUR_STAT_MAX = 1_000_000;
const chaturGear = item => dictionary(item) && 'chatur' in item;
function validChaturGear(item) {
  if (item.chatur !== 1 || item.kind !== 'equip' || item.level !== CHATUR_LEVEL || item.rarity !== 4) return false;
  if (typeof item.class !== 'string' || !Object.hasOwn(DRAGON_WEAPONS, item.class)) return false;
  if (['star_tier', 'star_class', 'set_gear', 'collection', 'dragon', 'star350', 'star500', 'legend_week', 'legend_guild'].some(key => key in item)) return false;
  if (!STAR500_SLOTS.has(item.slot) || !integer(item.plus ?? 0, 0, item.slot === 'ring' || item.slot === 'amulet' ? 0 : 15)) return false;
  if (item.slot === 'weapon') {
    if (item.base !== DRAGON_WEAPONS[item.class]) return false;
  } else if (item.slot === 'wings') {
    if (item.base !== 'wings' || item.wing !== item.class) return false;
  } else if (item.base !== item.slot) return false;
  const stats = item.stats ?? {};
  return dictionary(stats) && Object.entries(stats).every(([key, value]) => DRAGON_STATS.has(key)
    && typeof value === 'number' && Number.isFinite(value) && value >= 0 && value <= CHATUR_STAT_MAX);
}

// The world's guilds: Alpha 1, Neverdie 2, Titan 3, 3DLnw 4 (WorldPlayers.GUILDS in the game).
const GUILD_COUNT = 4;
// The guild hall notice (GuildHallData.NOTICE_MAX in the game: keep the two equal).
const HALL_NOTICE_MAX = 160;
const GUILD_ID = /^[1-4]$/;
// reg: the start (unix) of the league round the hero registered for; told: the round it was told about;
// emp_claimed: the season whose emperor bonus (League Champion and Castle King both) was taken
// (GuildLeague.INT_KEYS in the game: keep the two lists equal).
const LEAGUE_INTS = new Set(['week', 'prev_week', 'claimed', 'emp_claimed', 'ann', 'shop_week', 'reg', 'told']);
const LEAGUE_WAR_KEYS = ['at', 'a', 'b', 'win', 'ca', 'cb', 'held', 'ka', 'kb'];
// A round of the four-guild war (GuildLeague.ROUND_KEYS): its guilds g1-g4 (0 for none),
// falls k1-k4, captures c1-c4, the holder at the bell and the holder it began with.
const LEAGUE_ROUND_KEYS = ['at', 'g1', 'g2', 'g3', 'g4', 'k1', 'k2', 'k3', 'k4', 'c1', 'c2', 'c3', 'c4', 'held', 'own'];
const MAX_LEAGUE_NUMBER = 1_000_000_000_000;
function leagueRecord(war) {
  if (!dictionary(war)) return false;
  const keys = 'g1' in war ? LEAGUE_ROUND_KEYS : LEAGUE_WAR_KEYS;
  if (Object.keys(war).length !== keys.length || !keys.every(key => integer(war[key], 0, MAX_LEAGUE_NUMBER))) return false;
  if (keys === LEAGUE_ROUND_KEYS) {
    return ['g1', 'g2', 'g3', 'g4', 'held', 'own'].every(key => integer(war[key], 0, GUILD_COUNT));
  }
  return integer(war.a, 1, GUILD_COUNT) && integer(war.b, 1, GUILD_COUNT) && integer(war.win, 0, GUILD_COUNT) && integer(war.held, 0, GUILD_COUNT);
}

// BossWorld.valid in the game (keep these equal): at most 256 zones (ids up to 48
// characters), each {at: unix seconds, by: a name up to 64 characters}.
function validBossWorld(book) {
  if (!dictionary(book) || Object.keys(book).length > 256) return false;
  return Object.entries(book).every(([zone, entry]) => chars(zone) <= 48 && dictionary(entry)
    && typeof entry.at === 'number' && Number.isFinite(entry.at) && entry.at >= 0 && entry.at <= 1e11
    && (entry.by === undefined || (typeof entry.by === 'string' && chars(entry.by) <= 64)));
}

// MazeWar.valid in the game (keep these equal): {weeks: {"<week>": {k, at, d, live: {name:
// [kills, at]}, held: {name: [slot, ...]}}} (at most 4 weeks), champs: {"<week>": {name,
// kills, hero, index, slot}} (at most 30)}: a champion's `hero` is a character of the account,
// `slot` its save slot (another character of the account keeps its week when not played).
const MAZE_KILLS_MAX = 100000;
const MAZE_LIVE_MAX = 64;
function validMaze(book) {
  if (!dictionary(book) || !Object.keys(book).every(key => key === 'weeks' || key === 'champs')) return false;
  const weeks = book.weeks ?? {};
  const champs = book.champs ?? {};
  if (!dictionary(weeks) || Object.keys(weeks).length > 4 || !dictionary(champs) || Object.keys(champs).length > 30) return false;
  const weekKey = key => /^-?[0-9]{1,9}$/.test(key);
  const named = (map, check) => dictionary(map) && Object.keys(map).length <= MAZE_LIVE_MAX
    && Object.entries(map).every(([name, value]) => chars(name) <= 24 && check(value));
  for (const [key, week] of Object.entries(weeks)) {
    if (!weekKey(key) || !dictionary(week) || !Object.keys(week).every(k => ['k', 'at', 'd', 'live', 'held'].includes(k))) return false;
    if (('k' in week && !integer(week.k, 0, MAZE_KILLS_MAX)) || ('d' in week && !integer(week.d, 0, MAZE_KILLS_MAX)) || ('at' in week && !integer(week.at, 0, 1e11))) return false;
    if ('live' in week && !named(week.live, v => Array.isArray(v) && v.length === 2 && integer(v[0], 0, MAZE_KILLS_MAX) && integer(v[1], 0, 1e11))) return false;
    if ('held' in week && !named(week.held, v => Array.isArray(v) && v.length <= 1100 && v.every(k => integer(k, 0, 10000000)))) return false;
  }
  return Object.entries(champs).every(([key, c]) => weekKey(key) && dictionary(c)
    && (c.name === undefined || (typeof c.name === 'string' && chars(c.name) <= 64))
    && (c.kills === undefined || integer(c.kills, 0, MAZE_KILLS_MAX))
    && (c.hero === undefined || typeof c.hero === 'boolean')
    && (c.index === undefined || integer(c.index, -1, 1000000))
    && (c.slot === undefined || integer(c.slot, 0, 64)));
}

function validLeague(league) {
  if (!dictionary(league) || Object.keys(league).length > 16) return false;
  const wars = list => Array.isArray(list) && list.length <= 64 && list.every(leagueRecord);
  return Object.entries(league).every(([key, value]) => {
    if (LEAGUE_INTS.has(key)) return integer(value, -1);
    if (key === 'wars' || key === 'prev_wars') return wars(value);
    if (key === 'shop') return dictionary(value) && Object.keys(value).length <= 16 && Object.values(value).every(count => integer(count, 0, 1000));
    return false;
  });
}

// The Legendary Guild Wings (LegendWings in the game): one pair a league season, minted for
// the champion guild's leader, stamped with the season (legend_week, from the first season
// with the deciding round, GuildLeague.FINAL_FROM_WEEK: keep them equal) and the guild (1-4). Its fields and stats are fixed
// (LegendWings.STATS / MODELS: keep these equal), it is Lv.1, of no class, mythic (4), and
// an account may hold one pair of a season across every character, the shared storage and
// what is worn.
const LEGEND_FROM_WEEK = 2973;
// The 350-star class sets (Star350Gear in the game: keep these equal): the class weapon,
// armour, helm, boots, ring or amulet, marked star350: 1, Lv.450 (worn from 350 stars),
// mythic (4), of one class, +0 to +15, and never a star, divine, set, dragon, 500-star or
// legend piece.
const STAR350_LEVEL = 450;
const STAR350_SLOTS = new Set(['weapon', 'armor', 'helm', 'boots', 'ring', 'amulet']);
const star350Gear = item => dictionary(item) && 'star350' in item;
function validStar350Gear(item) {
  if (item.star350 !== 1 || item.kind !== 'equip' || item.level !== STAR350_LEVEL || item.rarity !== 4) return false;
  if (typeof item.class !== 'string' || !Object.hasOwn(DRAGON_WEAPONS, item.class)) return false;
  if (['star_tier', 'star_class', 'set_gear', 'collection', 'dragon', 'star500', 'chatur', 'legend_week', 'legend_guild'].some(key => key in item)) return false;
  if (!integer(item.plus ?? 0, 0, 15) || !STAR350_SLOTS.has(item.slot)) return false;
  if (item.base !== (item.slot === 'weapon' ? DRAGON_WEAPONS[item.class] : item.slot)) return false;
  const stats = item.stats ?? {};
  return dictionary(stats) && Object.entries(stats).every(([key, value]) => DRAGON_STATS.has(key)
    && typeof value === 'number' && Number.isFinite(value) && value >= 0 && value <= 100_000);
}

const LEGEND_MAX_WEEK = 100_000;
const LEGEND_STATS = {atk: 1414, matk: 1456, hp: 5822, def: 624, mp: 2391, crit: 0.2};
const LEGEND_MODELS = new Set(['priest', 'warrior', 'mage', 'archer', 'lancer', 'assassin', 'defender', 'summoner', 'bard']);
const LEGEND_MAX_RECORDS = 64;
function legendWings(item) {
  return dictionary(item) && ('legend_week' in item || 'legend_guild' in item);
}

function validLegendWings(item) {
  if (!integer(item.legend_week, LEGEND_FROM_WEEK, LEGEND_MAX_WEEK) || !integer(item.legend_guild, 1, GUILD_COUNT)) return false;
  if (item.kind !== 'equip' || item.slot !== 'wings' || item.base !== 'wings' || !LEGEND_MODELS.has(item.wing)) return false;
  if (item.level !== 1 || item.rarity !== 4 || (item.class ?? '') !== '') return false;
  if ('star_tier' in item || 'set_gear' in item || 'collection' in item) return false;
  const stats = item.stats;
  if (!dictionary(stats) || Object.keys(stats).length !== Object.keys(LEGEND_STATS).length) return false;
  return Object.entries(LEGEND_STATS).every(([key, want]) => typeof stats[key] === 'number' && Number.isFinite(stats[key])
    && (key === 'crit' ? Math.abs(stats[key] - want) <= 0.0001 : stats[key] === want));
}

function validLegendRecord(record) {
  if (!dictionary(record) || Object.keys(record).length > 3) return false;
  const week = key => /^(0|[1-9]\d*)$/.test(key) && Number(key) <= LEGEND_MAX_WEEK;
  return Object.entries(record).every(([key, value]) => {
    if (key === 'done') return integer(value, -1, LEGEND_MAX_WEEK);
    if (key === 'hold') {
      return dictionary(value) && Object.keys(value).length <= LEGEND_MAX_RECORDS && Object.entries(value).every(([w, h]) => week(w)
        && dictionary(h) && Object.keys(h).length === 3 && integer(h.g, 1, GUILD_COUNT) && typeof h.n === 'string' && chars(h.n) <= 64 && integer(h.s, 1, LEGEND_MAX_WEEK));
    }
    if (key === 'hand') {
      return dictionary(value) && Object.keys(value).length <= LEGEND_MAX_RECORDS && Object.entries(value).every(([w, n]) => week(w) && typeof n === 'string' && chars(n) <= 64);
    }
    return false;
  });
}

// RewardShop.INT_KEYS / TEXT_KEYS in the game: keep the lists equal. own: the cosmetics
// the hero bought (a costume is an item too, see costumeItem); cos: the costume in the
// costume slot (its id: the item carries nothing else); buy: {stone id: count this week};
// paid: {round start: coins paid}.
// cx: the end (unix seconds) of the timed costume in the costume slot (MazeCrown's crown).
const RSHOP_INTS = new Set(['lc', 'ep', 'week', 'ev_day', 'ev_pts', 'boss_day', 'bonus_week', 'cx']);
const RSHOP_TEXTS = new Set(['cos', 'trail', 'ncol']);
const RSHOP_ID_MAX = 32;
const rshopId = value => typeof value === 'string' && chars(value) <= RSHOP_ID_MAX;
// A costume item (RewardShop.costume_item / valid_costume_item in the game): exactly its
// kind, its id and its grade 0-4, and for หนึ่งในใต้หล้า's crown costume (MazeCrown in the game:
// keep these equal) its end `expires` (unix seconds), never further ahead than one crown can
// last; no other costume carries an end.
const COSTUME_KEYS = new Set(['kind', 'id', 'rarity', 'expires']);
const MAZE_COSTUME = 'maze_sovereign';
const MAZE_EXPIRES_MIN = 1_700_000_000;
const MAZE_EXPIRES_MAX = 4_102_444_800;
const MAZE_MAX_LIFE = 15 * 86_400;
const MAZE_MAX_WEEK = 100_000;
const mazeEnd = value => integer(value, MAZE_EXPIRES_MIN, MAZE_EXPIRES_MAX) && value <= Date.now() / 1000 + MAZE_MAX_LIFE;
const costumeItem = item => dictionary(item) && item.kind === 'costume';
// A gem, or gear carrying gems or sockets: the game removed the gem system (refused).
const gemItem = item => dictionary(item) && (item.kind === 'gem' || 'gems' in item || 'sockets' in item);
function validCostumeItem(item) {
  return Object.keys(item).every(key => COSTUME_KEYS.has(key)) && rshopId(item.id) && chars(item.id) > 0
    && integer(item.rarity ?? 1, 0, 4)
    && (item.id === MAZE_COSTUME ? mazeEnd(item.expires) : !('expires' in item));
}

// หนึ่งในใต้หล้า's crown record (MazeCrown.valid_record in the game): {done, last: week -1..,
// wins: weeks won, until: the title's end, 0 or a unix time no further ahead than a crown lasts}.
function validMazeCrown(record) {
  if (!dictionary(record) || Object.keys(record).length > 4) return false;
  return Object.entries(record).every(([key, value]) => {
    if (key === 'done' || key === 'last') return integer(value, -1, MAZE_MAX_WEEK);
    if (key === 'wins') return integer(value, 0, MAZE_MAX_WEEK);
    if (key === 'until') return value === 0 || mazeEnd(value);
    return false;
  });
}

function validRewardShop(shop) {
  if (!dictionary(shop) || Object.keys(shop).length > 16) return false;
  // The crown costume worn keeps its end in cx (RewardShop._put_on in the game).
  if (shop.cos === MAZE_COSTUME && !mazeEnd(shop.cx)) return false;
  return Object.entries(shop).every(([key, value]) => {
    if (RSHOP_INTS.has(key)) return integer(value, -1);
    if (RSHOP_TEXTS.has(key)) return rshopId(value);
    if (key === 'own') return Array.isArray(value) && value.length <= 64 && value.every(rshopId);
    if (key === 'buy' || key === 'paid') {
      return dictionary(value) && Object.keys(value).length <= 32 && Object.keys(value).every(rshopId)
        && Object.values(value).every(count => integer(count, 0, key === 'buy' ? 1000 : MAX_LEAGUE_NUMBER));
    }
    return false;
  });
}

// The weekly rare collection (WeeklyCollect in the game). A piece is a jewel stack with an id
// "wk<theme 0-7>_<rank 0-4>" (WeeklyCollect.THEMES / PIECES) and nothing else; the record is
// {week, pts, got: [5 counts], ex: {option id: times this week}} (WeeklyCollect.valid).
const WCOL_THEMES = 8;
const WCOL_PIECES = 5;
const WCOL_PIECE = new RegExp(`^wk[0-${WCOL_THEMES - 1}]_[0-${WCOL_PIECES - 1}]$`);
// 'lock': the player's item lock (ItemData.LOCK_KEY in the game), only ever true.
const WCOL_KEYS = new Set(['kind', 'id', 'count', 'lock']);
const lockOk = item => !('lock' in item) || item.lock === true;
const weeklyPiece = item => dictionary(item) && item.kind === 'jewel' && typeof item.id === 'string' && item.id.startsWith('wk');
function validWeeklyPiece(item) {
  return WCOL_PIECE.test(item.id) && Object.keys(item).every(key => WCOL_KEYS.has(key)) && lockOk(item) && integer(item.count ?? 1, 1, 1_000_000);
}
function validWeeklyCollect(record) {
  if (!dictionary(record) || Object.keys(record).length > 8) return false;
  return Object.entries(record).every(([key, value]) => {
    if (key === 'week') return integer(value, -1, 100_000);
    if (key === 'pts') return integer(value, 0, 1_000_000_000);
    if (key === 'got') return Array.isArray(value) && value.length === WCOL_PIECES && value.every(n => integer(n, 0, 1_000_000));
    if (key === 'ex') {
      return dictionary(value) && Object.keys(value).length <= 16
        && Object.entries(value).every(([id, n]) => chars(id) <= 16 && integer(n, 0, 1000));
    }
    return false;
  });
}

// The Loy Krathong festival (LoyKrathong in the game: keep LK_IDS equal to its MATS,
// KRATHONGS ids and PIECE). Its stackables are jewel stacks of these ids and nothing else;
// the record is {day, n, fl, pts, pg, pgd, pgg, got}, all integers (LoyKrathong.valid).
const LK_IDS = new Set(['lk_leaf', 'lk_lotus', 'lk_candle', 'lk_scale', 'lk_k0', 'lk_k1', 'lk_k2', 'lk_k3', 'lk_piece']);
const LK_MAX = 1_000_000;
const LK_RANGES = {day: [-1, 100_000], pgd: [-1, 100_000], n: [0, 100], pgg: [0, 1], got: [0, 3], fl: [0, LK_MAX], pts: [0, LK_MAX], pg: [0, LK_MAX]};
const loyKrathongItem = item => dictionary(item) && item.kind === 'jewel' && typeof item.id === 'string' && item.id.startsWith('lk_');
function validLoyKrathongItem(item) {
  return LK_IDS.has(item.id) && Object.keys(item).every(key => WCOL_KEYS.has(key)) && lockOk(item) && integer(item.count ?? 1, 1, 1_000_000);
}
function validLoyKrathong(record) {
  if (!dictionary(record) || Object.keys(record).length > Object.keys(LK_RANGES).length) return false;
  return Object.entries(record).every(([key, value]) => key in LK_RANGES && integer(value, LK_RANGES[key][0], LK_RANGES[key][1]));
}

// Buyback.valid in the game (keep these equal): at most 30 sales, each {item, gold, at (unix
// seconds)}: an item a shop takes, whole and by its own set's rules, never a locked one.
const BUYBACK_MAX = 30;
const BUYBACK_KINDS = new Set(['equip', 'potion', 'jewel', 'book']);
function validBuyback(list) {
  return Array.isArray(list) && list.length <= BUYBACK_MAX && list.every(entry => dictionary(entry)
    && Object.keys(entry).length === 3 && integer(entry.gold) && integer(entry.at) && soldItem(entry.item));
}
function soldItem(item) {
  return dictionary(item) && BUYBACK_KINDS.has(item.kind) && !('lock' in item) && integer(item.count ?? 1, 1)
    && !gemItem(item) && !legendWings(item)
    && (!dragonGear(item) || validDragonGear(item)) && (!star500Gear(item) || validStar500Gear(item))
    && (!chaturGear(item) || validChaturGear(item)) && (!star350Gear(item) || validStar350Gear(item))
    && (!weeklyPiece(item) || validWeeklyPiece(item)) && (!loyKrathongItem(item) || validLoyKrathongItem(item));
}

// Every pair in the bundle (bags, worn gear, old storages, stall lots, the shared storage)
// is well formed and no two pairs carry one season.
function validateLegendWings(bundle) {
  const items = [];
  for (const profile of Object.values(bundle.slots ?? {})) {
    if (!dictionary(profile)) continue;
    items.push(...(Array.isArray(profile.inv) ? profile.inv : []), ...(Array.isArray(profile.storage) ? profile.storage : []));
    items.push(...Object.values(dictionary(profile.equip) ? profile.equip : {}));
    for (const lot of (dictionary(profile.stall) && Array.isArray(profile.stall.lots)) ? profile.stall.lots : []) {
      if (dictionary(lot) && legendWings(lot.item)) fail(400, 'invalid_save', 'The legendary guild wings cannot be set out on a stall.');
    }
  }
  items.push(...(Array.isArray(bundle.storage) ? bundle.storage : []));
  const weeks = new Set();
  for (const item of items) {
    if (!legendWings(item)) continue;
    if (!validLegendWings(item)) fail(400, 'invalid_save', 'A pair of legendary guild wings is invalid.');
    if (weeks.has(item.legend_week)) fail(400, 'invalid_save', `Two pairs of legendary guild wings carry season ${item.legend_week}; one pair a season an account.`);
    weeks.add(item.legend_week);
  }
}

function validateSharedStorage(bundle) {
  if ('storage' in bundle && (!Array.isArray(bundle.storage) || bundle.storage.length > MAX_SHARED_STORAGE
      || bundle.storage.some(item => !dictionary(item) || typeof item.kind !== 'string'))) {
    fail(400, 'invalid_save', `The shared storage must be a list of at most ${MAX_SHARED_STORAGE} items.`);
  }
  if ((bundle.storage ?? []).some(item => costumeItem(item) && !validCostumeItem(item))) fail(400, 'invalid_save', 'A costume item in the shared storage is invalid.');
  if ((bundle.storage ?? []).some(gemItem)) fail(400, 'invalid_save', 'Gems and gem sockets are no longer part of the game.');
  if ((bundle.storage ?? []).some(item => dragonGear(item) && !validDragonGear(item))) fail(400, 'invalid_save', 'A Dragon God item in the shared storage is invalid.');
  if ((bundle.storage ?? []).some(item => star500Gear(item) && !validStar500Gear(item))) fail(400, 'invalid_save', 'A 500-star set item in the shared storage is invalid.');
  if ((bundle.storage ?? []).some(item => chaturGear(item) && !validChaturGear(item))) fail(400, 'invalid_save', 'A Four Gods set item in the shared storage is invalid.');
  if ((bundle.storage ?? []).some(item => star350Gear(item) && !validStar350Gear(item))) fail(400, 'invalid_save', 'A 350-star set item in the shared storage is invalid.');
  if ((bundle.storage ?? []).some(item => weeklyPiece(item) && !validWeeklyPiece(item))) fail(400, 'invalid_save', 'A weekly collection piece in the shared storage is invalid.');
  if ((bundle.storage ?? []).some(item => loyKrathongItem(item) && !validLoyKrathongItem(item))) fail(400, 'invalid_save', 'A Loy Krathong item in the shared storage is invalid.');
  if ('storageGold' in bundle && !integer(bundle.storageGold)) fail(400, 'invalid_save', 'The gold in the shared storage is invalid.');
  if ('storageMigrated' in bundle) {
    const record = bundle.storageMigrated;
    if (!dictionary(record) || Object.keys(record).length > MAX_STORAGE_KEYS
        || Object.entries(record).some(([key, count]) => key.length > 64 || !integer(count, 1, 100_000))) {
      fail(400, 'invalid_save', 'The shared storage record is invalid.');
    }
  }
}

function currentProfile(profile) {
  return dictionary(profile) && Number.isSafeInteger(profile.world_epoch) && profile.world_epoch >= WORLD_EPOCH;
}

/** The bundle as the reopened world has it: characters from before WORLD_EPOCH removed and
 * a shared storage from before it emptied. Returns {bundle, changed}. */
export function currentWorld(bundle) {
  if (!dictionary(bundle)) return {bundle: JSON.parse(EMPTY_BUNDLE), changed: true};
  const next = {...bundle, slots: {}};
  let changed = false;
  for (const [slot, profile] of Object.entries(dictionary(bundle.slots) ? bundle.slots : {})) {
    if (currentProfile(profile)) next.slots[slot] = profile;
    else changed = true;
  }
  if (!(Number.isSafeInteger(bundle.storageEpoch) && bundle.storageEpoch >= WORLD_EPOCH)) {
    if (Array.isArray(bundle.storage) && bundle.storage.length > 0) changed = true;
    if (dictionary(bundle.storageMigrated) && Object.keys(bundle.storageMigrated).length > 0) changed = true;
    if (bundle.storageGold > 0) changed = true;
    if ('storageGold' in bundle) next.storageGold = 0;
    if ('storage' in bundle || changed) {
      next.storage = [];
      next.storageMigrated = {};
      next.storageEpoch = WORLD_EPOCH;
    }
  }
  if (!next.slots[String(next.selectedSlot)]) {
    const left = Object.keys(next.slots).map(Number).sort((x, y) => x - y);
    if (left.length || changed) next.selectedSlot = left.length ? left[0] : 1;
  }
  return {bundle: next, changed};
}

function validateWorld(bundle) {
  if (Object.values(bundle.slots).some(profile => !currentProfile(profile))) {
    fail(400, 'old_world', 'This save holds characters from before the world reopened. Reload the page to update the game.');
  }
  if ('storageEpoch' in bundle && !Number.isSafeInteger(bundle.storageEpoch)) fail(400, 'invalid_save', 'The shared storage epoch is invalid.');
  const current = Number.isSafeInteger(bundle.storageEpoch) && bundle.storageEpoch >= WORLD_EPOCH;
  if (!current && ((bundle.storage ?? []).length > 0 || bundle.storageGold > 0 || Object.keys(bundle.storageMigrated ?? {}).length > 0)) {
    fail(400, 'old_world', 'This shared storage is from before the world reopened. Reload the page to update the game.');
  }
}

export function validateBundle(bundle) {
  if (!dictionary(bundle) || !dictionary(bundle.slots) || !integer(bundle.selectedSlot, 1, MAX_SLOTS)) fail(400, 'invalid_save', `Send up to ${MAX_SLOTS} character slots and a selected slot from 1 to ${MAX_SLOTS}.`);
  validateJsonTree(bundle);
  for (const [slot, profile] of Object.entries(bundle.slots)) {
    if (!/^(?:[1-9]|10)$/.test(slot)) fail(400, 'invalid_save', `Character slots must be numbered 1 to ${MAX_SLOTS}.`);
    validateProfile(profile);
  }
  validateSharedStorage(bundle);
  validateLegendWings(bundle);
  validateWorld(bundle);
  const kept = {slots: bundle.slots, selectedSlot: bundle.selectedSlot};
  if ('storage' in bundle) kept.storage = bundle.storage;
  if ('storageGold' in bundle) kept.storageGold = bundle.storageGold;
  if ('storageMigrated' in bundle) kept.storageMigrated = bundle.storageMigrated;
  if ('storageEpoch' in bundle) kept.storageEpoch = bundle.storageEpoch;
  const serialized = JSON.stringify(kept);
  if (ENCODER.encode(serialized).byteLength > MAX_BUNDLE_BYTES) fail(413, 'save_too_large', 'The full save must be at most 1.8 MB.');
  return serialized;
}

async function rateLimit(db, request, username, action, now) {
  // CF-Connecting-IP is platform-authenticated on a Cloudflare Worker. Never
  // trust X-Forwarded-For. A platform without this header uses a global bucket.
  const source = request.headers.get('cf-connecting-ip') ?? 'unknown-platform-ip';
  const rules = action === 'register'
    ? [[`register:ip:${source}`, 5, 3600]]
    : [[`${action}:ip:${source}`, 30, 900]];
  const statements = [];
  for (const [subject, limit, seconds] of rules) {
    const window = Math.floor(now / seconds);
    const bucket = `${action}:${window}:${await sha256(subject)}`;
    statements.push(db.prepare(`INSERT INTO toon_rate_limits (bucket, count, expires_at)
      VALUES (?, 1, ?) ON CONFLICT(bucket) DO UPDATE SET count = MIN(count + 1, 1000000)
      RETURNING count`).bind(bucket, (window + 1) * seconds));
  }
  statements.push(db.prepare('DELETE FROM toon_rate_limits WHERE bucket IN (SELECT bucket FROM toon_rate_limits WHERE expires_at <= ? LIMIT 100)').bind(now));
  const result = await db.batch(statements);
  for (let i = 0; i < rules.length; i++) {
    if (result[i].results[0].count > rules[i][1]) {
      const retryAfter = (Math.floor(now / rules[i][2]) + 1) * rules[i][2] - now;
      fail(429, 'too_many_attempts', 'Too many attempts. Please try again later.', {retryAfter});
    }
  }
}

/** The signed-in account of a request ({user:{id, username}, tokenHash}) or null; also used
 * by the online play endpoint (hosting/worker/worker.mjs). */
export async function currentSession(request, db, now = Math.floor(Date.now() / 1000)) {
  const raw = readCookie(request);
  if (!raw) return null;
  const tokenHash = await sha256(raw);
  const user = await db.prepare(`SELECT u.id, u.username FROM toon_sessions s JOIN toon_users u ON u.id = s.user_id
    WHERE s.token_hash = ? AND s.expires_at > ?`).bind(tokenHash, now).first();
  return user ? {user, tokenHash} : null;
}

async function requireSession(request, db, now) {
  const session = await currentSession(request, db, now);
  if (!session) fail(401, 'not_authenticated', 'Sign in to your game account.');
  // Cookies are shared between tabs: an A tab must never upload its save into B
  // after another tab signs in as B. This is a precondition, never an auth key.
  if (request.headers.get('x-toon-account-id') !== session.user.id) {
    fail(409, 'account_changed', 'The signed-in game account changed. Sign in again before continuing.', {userId: session.user.id});
  }
  return session;
}

function sessionPruning(db, userId, now) {
  return [
    db.prepare('DELETE FROM toon_sessions WHERE token_hash IN (SELECT token_hash FROM toon_sessions WHERE expires_at <= ? LIMIT 100)').bind(now),
    db.prepare(`DELETE FROM toon_sessions WHERE user_id = ? AND token_hash NOT IN
      (SELECT token_hash FROM toon_sessions WHERE user_id = ? ORDER BY created_at DESC, rowid DESC LIMIT 10)`).bind(userId, userId),
  ];
}

// Snapshots kept per account: the SNAPSHOT_RECENT newest revisions, and the last revision
// of each of the SNAPSHOT_DAYS most recent (Thai) days saved on. The game uploads every few
// seconds while played, so the newest five alone covered barely a minute: a hero that lost
// a day's progress (★300 back to ★250) could not be brought back from the server.
export const SNAPSHOT_RECENT = 5;
export const SNAPSHOT_DAYS = 14;
const THAI_OFFSET = 7 * 3600;
export const SNAPSHOT_PRUNE_SQL = `DELETE FROM toon_save_snapshots WHERE user_id = ?
  AND revision NOT IN (SELECT revision FROM toon_save_snapshots WHERE user_id = ? ORDER BY revision DESC LIMIT ${SNAPSHOT_RECENT})
  AND revision NOT IN (SELECT MAX(revision) FROM toon_save_snapshots WHERE user_id = ?
    GROUP BY (updated_at + ${THAI_OFFSET}) / 86400 ORDER BY MAX(revision) DESC LIMIT ${SNAPSHOT_DAYS})`;
const SNAPSHOT_MAX = SNAPSHOT_RECENT + SNAPSHOT_DAYS;

function snapshotStatements(db, userId, revision, now) {
  return [
    db.prepare(`INSERT OR IGNORE INTO toon_save_snapshots (user_id, revision, bundle, updated_at)
      SELECT user_id, revision, bundle, updated_at FROM toon_saves WHERE user_id = ? AND revision = ? AND updated_at = ?`).bind(userId, revision, now),
    db.prepare(SNAPSHOT_PRUNE_SQL).bind(userId, userId, userId),
  ];
}

// Until 26 Dec 2026 07:00 Thai time a game that started on a device without its own note of
// the world's reopening deleted the shared storage of the new world and sent the empty one
// up. The snapshots from before still hold it: what the account had in it, and has nowhere
// now, comes back, once per account (recoverStorage).
export const STORAGE_LOSS_UNTIL = WORLD_EPOCH + 25 * 3600;
const RECOVERY_KEPT_SECONDS = 90 * 86400;

/** What tells one item from another: a gear's uid, a costume's id, else all of it but how many. */
function itemKey(item) {
  if (typeof item.uid === 'string' && item.uid !== '') return `u:${item.uid}`;
  if (costumeItem(item)) return `c:${item.id}`;
  const {count, locked, lock, ...rest} = item;
  return `k:${JSON.stringify(Object.fromEntries(Object.keys(rest).sort().map(key => [key, rest[key]])))}`;
}
const itemCount = item => Number.isFinite(Number(item.count ?? 1)) ? Math.max(1, Math.floor(Number(item.count ?? 1))) : 1;

/** How many of each item (itemKey) the bundle holds anywhere: bags, worn, stalls, storage,
 * and what was sold and can be bought back. */
function countItems(bundle) {
  const have = new Map();
  const add = item => {if (dictionary(item)) have.set(itemKey(item), (have.get(itemKey(item)) ?? 0) + itemCount(item));};
  for (const profile of Object.values(dictionary(bundle.slots) ? bundle.slots : {})) {
    if (!dictionary(profile)) continue;
    for (const list of [profile.inv, profile.storage]) if (Array.isArray(list)) list.forEach(add);
    if (dictionary(profile.equip)) Object.values(profile.equip).forEach(add);
    if (dictionary(profile.stall) && Array.isArray(profile.stall.lots)) profile.stall.lots.forEach(lot => add(lot?.item));
    if (Array.isArray(profile.buyback)) profile.buyback.forEach(entry => add(entry?.item));
    if (dictionary(profile.rshop) && typeof profile.rshop.cos === 'string' && profile.rshop.cos !== '') add({kind: 'costume', id: profile.rshop.cos});
  }
  if (Array.isArray(bundle.storage)) bundle.storage.forEach(add);
  return have;
}

/** What the account held in the storage of [before] and has nowhere in [now]. Only for a
 * storage that was wiped: nothing of it is in the storage now, and most of it is nowhere (one
 * that was only used, or moved to the bags, gives []). Gear tells best: a piece has its own
 * uid. Stacks do not, and a player who hunted on after the wipe has more of them in the bags
 * than ever, which once made a wiped storage look like one moved to the bags, and nothing
 * came back. So a storage with gear in it is judged by its gear alone; and with every piece
 * of it nowhere, nothing was taken out before the wipe: its stacks come back whole. */
export function lostStorage(now, before) {
  const kept = (Array.isArray(before.storage) ? before.storage : []).filter(dictionary);
  const stored = new Set((Array.isArray(now.storage) ? now.storage : []).filter(dictionary).map(itemKey));
  if (!kept.length || kept.some(item => typeof item.uid === 'string' && stored.has(itemKey(item)))) return [];
  const missing = countItems(before), have = countItems(now);
  for (const [key, count] of have) if (missing.has(key)) missing.set(key, missing.get(key) - count);
  const gear = kept.filter(item => itemKey(item).startsWith('u:'));
  const gone = gear.filter(item => !have.has(itemKey(item))).length;
  const whole = gear.length > 0 && gone === gear.length;
  const lost = [];
  for (const item of kept) {
    const key = itemKey(item);
    if (whole && 'count' in item) { lost.push(item); continue; }
    const count = Math.min(itemCount(item), missing.get(key) ?? 0);
    if (count <= 0) continue;
    missing.set(key, missing.get(key) - count);
    lost.push('count' in item ? {...item, count} : item);
  }
  return (gear.length ? gone * 2 >= gear.length : lost.length * 2 >= kept.length) ? lost : [];
}

async function recoverStorage(db, user, expectedRevision, now) {
  const mark = `storage-recovered:${await sha256(user.id)}`;
  const nothing = {userId: user.id, revision: expectedRevision, recovered: 0};
  // Also what a repeated request gets whose first answer was lost: the page reads the save again.
  const held = await db.prepare('SELECT revision FROM toon_saves WHERE user_id = ?').bind(user.id).first();
  if ((held?.revision ?? 0) !== expectedRevision) await conflict(db, user.id);
  if (await db.prepare('SELECT 1 AS done FROM toon_rate_limits WHERE bucket = ?').bind(mark).first()) return nothing;
  const kept = await db.prepare(`SELECT revision FROM toon_save_snapshots
    WHERE user_id = ? AND updated_at <= ? AND json_extract(bundle, '$.storageEpoch') >= ? AND json_array_length(bundle, '$.storage') > 0
    ORDER BY revision DESC`).bind(user.id, STORAGE_LOSS_UNTIL, WORLD_EPOCH).all();
  if (!kept.results.length) return nothing;
  const save = await db.prepare('SELECT revision, bundle FROM toon_saves WHERE user_id = ?').bind(user.id).first();
  if (!save || save.revision !== expectedRevision) await conflict(db, user.id);
  const bundle = currentWorld(JSON.parse(save.bundle)).bundle;
  let lost = [];
  for (const {revision} of kept.results) {
    const row = await db.prepare('SELECT bundle FROM toon_save_snapshots WHERE user_id = ? AND revision = ?').bind(user.id, revision).first();
    lost = row ? lostStorage(bundle, currentWorld(JSON.parse(row.bundle)).bundle) : [];
    if (lost.length) break;
  }
  if (!lost.length) return nothing;
  const storage = Array.isArray(bundle.storage) ? [...bundle.storage] : [];
  for (const item of lost) {
    const pile = 'count' in item ? storage.findIndex(entry => dictionary(entry) && 'count' in entry && itemKey(entry) === itemKey(item)) : -1;
    if (pile >= 0) storage[pile] = {...storage[pile], count: itemCount(storage[pile]) + item.count};
    else storage.push(item);
  }
  const next = validateBundle({...bundle, storage, storageMigrated: bundle.storageMigrated ?? {}, storageEpoch: WORLD_EPOCH});
  const result = await db.batch([
    db.prepare(`UPDATE toon_saves SET revision = revision + 1, bundle = ?, updated_at = ?
      WHERE user_id = ? AND revision = ? AND NOT EXISTS (SELECT 1 FROM toon_rate_limits WHERE bucket = ?)
      RETURNING revision`).bind(next, now, user.id, expectedRevision, mark),
    db.prepare(`INSERT OR IGNORE INTO toon_rate_limits (bucket, count, expires_at)
      SELECT ?, 1, ? FROM toon_saves WHERE user_id = ? AND revision = ? AND bundle = ?`).bind(mark, now + RECOVERY_KEPT_SECONDS, user.id, expectedRevision + 1, next),
    ...snapshotStatements(db, user.id, expectedRevision + 1, now),
  ]);
  if (!result[0].results.length) await conflict(db, user.id);
  return {userId: user.id, revision: result[0].results[0].revision, bundle: JSON.parse(next), recovered: lost.length, updatedAt: new Date(now * 1000).toISOString()};
}

async function conflict(db, userId) {
  const current = await db.prepare('SELECT revision, updated_at FROM toon_saves WHERE user_id = ?').bind(userId).first();
  fail(409, 'save_conflict', 'A newer save exists. Load it before saving again.', {
    revision: current?.revision ?? 0, updatedAt: current?.updated_at == null ? null : new Date(current.updated_at * 1000).toISOString(),
  });
}

async function route(request, env) {
  const url = new URL(request.url);
  const path = url.pathname;
  const method = request.method.toUpperCase();
  if (!path.startsWith('/api/account/')) fail(404, 'not_found', 'Endpoint not found.');
  if (!env?.DB) fail(503, 'service_unavailable', 'Game accounts are temporarily unavailable.');
  const db = env.DB;
  const now = Math.floor(Date.now() / 1000);
  if (method !== 'GET' && method !== 'POST') fail(405, 'method_not_allowed', 'Use GET or POST.');
  if (method === 'POST' && request.headers.get('origin') !== url.origin) fail(403, 'invalid_origin', 'This request must come from the game website.');

  if (path === '/api/account/session' && method === 'GET') {
    const session = await currentSession(request, db, now);
    return response({user: session?.user ?? null}, 200, session ? {} : {'set-cookie': clearCookie()});
  }
  if (path === '/api/account/logout' && method === 'POST') {
    await jsonBody(request);
    const session = await requireSession(request, db, now);
    await db.prepare('DELETE FROM toon_sessions WHERE token_hash = ?').bind(session.tokenHash).run();
    return response({ok: true}, 200, {'set-cookie': clearCookie()});
  }
  if (path === '/api/account/register' && method === 'POST') {
    const body = await jsonBody(request);
    const {username, password} = credentials(body);
    await rateLimit(db, request, username, 'register', now);
    const user = {id: crypto.randomUUID(), username};
    const salt = hex(randomBytes(16));
    const passwordDigest = await passwordHash(password, salt);
    const code = recoveryCode();
    const recoveryDigest = await sha256(`${user.id}:${cleanRecovery(code)}`);
    const raw = token();
    try {
      await db.batch([
        db.prepare(`INSERT INTO toon_users (id, username, password_salt, password_hash, password_iterations, recovery_hash, created_at)
          VALUES (?, ?, ?, ?, ?, ?, ?)`).bind(user.id, username, salt, passwordDigest, ITERATIONS, recoveryDigest, now),
        db.prepare('INSERT INTO toon_sessions (token_hash, user_id, created_at, expires_at) VALUES (?, ?, ?, ?)').bind(await sha256(raw), user.id, now, now + SESSION_SECONDS),
      ]);
    } catch (error) {
      if (/UNIQUE constraint failed: toon_users\.username/.test(String(error))) fail(409, 'id_unavailable', 'This game ID is already in use.');
      throw error;
    }
    return response({user, recoveryCode: code}, 201, {'set-cookie': setCookie(raw)});
  }
  if (path === '/api/account/login' && method === 'POST') {
    const body = await jsonBody(request);
    const {username, password} = credentials(body);
    await rateLimit(db, request, username, 'login', now);
    const stored = await db.prepare('SELECT * FROM toon_users WHERE username = ?').bind(username).first();
    const digest = await passwordHash(password, stored?.password_salt ?? '00000000000000000000000000000000', stored?.password_iterations ?? ITERATIONS);
    if (!stored || !equalSecret(digest, stored.password_hash)) fail(401, 'invalid_credentials', 'The game ID or password is incorrect.');
    const raw = token();
    const result = await db.batch([
      db.prepare(`INSERT INTO toon_sessions (token_hash, user_id, created_at, expires_at)
        SELECT ?, id, ?, ? FROM toon_users WHERE id = ? AND password_hash = ?
        RETURNING user_id`).bind(await sha256(raw), now, now + SESSION_SECONDS, stored.id, stored.password_hash),
      ...sessionPruning(db, stored.id, now),
    ]);
    if (!result[0].results.length) fail(401, 'invalid_credentials', 'The game ID or password is incorrect.');
    return response({user: {id: stored.id, username: stored.username}}, 200, {'set-cookie': setCookie(raw)});
  }
  if (path === '/api/account/reset-password' && method === 'POST') {
    const body = await jsonBody(request);
    const {username, password} = credentials(body);
    await rateLimit(db, request, username, 'reset', now);
    const stored = await db.prepare('SELECT id, username, recovery_hash FROM toon_users WHERE username = ?').bind(username).first();
    const candidateRecovery = await sha256(`${stored?.id ?? 'missing-user'}:${cleanRecovery(body.recoveryCode)}`);
    if (!stored || !equalSecret(candidateRecovery, stored.recovery_hash)) fail(401, 'invalid_credentials', 'The game ID or recovery code is incorrect.');
    const salt = hex(randomBytes(16));
    const digest = await passwordHash(password, salt);
    const code = recoveryCode();
    const recoveryDigest = await sha256(`${stored.id}:${cleanRecovery(code)}`);
    const raw = token();
    const result = await db.batch([
      db.prepare(`UPDATE toon_users SET password_salt = ?, password_hash = ?, password_iterations = ?, recovery_hash = ?
        WHERE id = ? AND recovery_hash = ? RETURNING id`).bind(salt, digest, ITERATIONS, recoveryDigest, stored.id, stored.recovery_hash),
      db.prepare(`DELETE FROM toon_sessions WHERE user_id = ? AND EXISTS
        (SELECT 1 FROM toon_users WHERE id = ? AND password_hash = ?)`).bind(stored.id, stored.id, digest),
      db.prepare(`INSERT INTO toon_sessions (token_hash, user_id, created_at, expires_at)
        SELECT ?, id, ?, ? FROM toon_users WHERE id = ? AND password_hash = ?`).bind(await sha256(raw), now, now + SESSION_SECONDS, stored.id, digest),
    ]);
    if (!result[0].results.length) fail(401, 'invalid_credentials', 'The game ID or recovery code is incorrect.');
    return response({user: {id: stored.id, username: stored.username}, recoveryCode: code}, 200, {'set-cookie': setCookie(raw)});
  }
  if (path === '/api/account/save' && method === 'GET') {
    const {user} = await requireSession(request, db, now);
    const save = await db.prepare('SELECT revision, bundle, updated_at FROM toon_saves WHERE user_id = ?').bind(user.id).first();
    return response(save ? {
      userId: user.id, revision: save.revision, bundle: currentWorld(JSON.parse(save.bundle)).bundle,
      updatedAt: save.updated_at == null ? null : new Date(save.updated_at * 1000).toISOString(),
    } : {userId: user.id, revision: 0, bundle: JSON.parse(EMPTY_BUNDLE), updatedAt: null});
  }
  if (path === '/api/account/save' && method === 'POST') {
    const {user} = await requireSession(request, db, now);
    const body = await jsonBody(request, MAX_REQUEST_BYTES);
    if (!integer(body.expectedRevision, 0, Number.MAX_SAFE_INTEGER - 1)) fail(400, 'invalid_revision', 'Send the last loaded save revision.');
    let bundle = validateBundle(body.bundle);
    const revision = body.expectedRevision + 1;
    // A game from before the shared storage held gold sends its items without "storageGold":
    // the gold the replaced save holds stays (read at the revision the update below replaces).
    if ('storage' in body.bundle && !('storageGold' in body.bundle)) {
      const held = await db.prepare(`SELECT json_extract(bundle, '$.storageGold') AS gold FROM toon_saves
        WHERE user_id = ? AND revision = ? AND json_extract(bundle, '$.storageEpoch') >= ?`).bind(user.id, body.expectedRevision, WORLD_EPOCH).first();
      if (held?.gold > 0) bundle = validateBundle({...body.bundle, storageGold: held.gold});
    }
    // A game from before the shared storage sends no "storage": it must never replace
    // a save that has one (that would drop every character's stored items).
    const sendsStorage = 'storage' in body.bundle ? 1 : 0;
    const result = await db.batch([
      db.prepare('INSERT INTO toon_saves (user_id, revision, bundle, updated_at) VALUES (?, 0, ?, NULL) ON CONFLICT(user_id) DO NOTHING').bind(user.id, EMPTY_BUNDLE),
      db.prepare(`UPDATE toon_saves SET revision = revision + 1, bundle = ?, updated_at = ?
        WHERE user_id = ? AND revision = ? AND (? = 1 OR json_type(bundle, '$.storage') IS NULL)
        RETURNING revision, updated_at`).bind(bundle, now, user.id, body.expectedRevision, sendsStorage),
      ...snapshotStatements(db, user.id, revision, now),
    ]);
    if (!result[1].results.length) {
      if (!sendsStorage) {
        const current = await db.prepare(`SELECT revision, json_type(bundle, '$.storage') AS storage FROM toon_saves WHERE user_id = ?`).bind(user.id).first();
        if (current?.revision === body.expectedRevision && current.storage != null) {
          fail(409, 'client_outdated', 'This save holds the shared storage, which this game version does not know. Reload the page to update the game.');
        }
      }
      await conflict(db, user.id);
    }
    return response({revision: result[1].results[0].revision, updatedAt: new Date(now * 1000).toISOString()});
  }
  if (path === '/api/account/save/recover-storage' && method === 'POST') {
    const {user} = await requireSession(request, db, now);
    const body = await jsonBody(request);
    if (!integer(body.expectedRevision, 0, Number.MAX_SAFE_INTEGER - 1)) fail(400, 'invalid_revision', 'Send the last loaded save revision.');
    return response(await recoverStorage(db, user, body.expectedRevision, now));
  }
  if (path === '/api/account/save/history' && method === 'GET') {
    const {user} = await requireSession(request, db, now);
    // (storage: how many entries the shared storage held; null in a save from before the world
    // reopened, or from before there was one. gold: what lay in it.)
    const result = await db.prepare(`SELECT revision, updated_at, CASE WHEN json_extract(bundle, '$.storageEpoch') >= ? THEN json_array_length(bundle, '$.storage') END AS storage,
      CASE WHEN json_extract(bundle, '$.storageEpoch') >= ? THEN json_extract(bundle, '$.storageGold') END AS gold
      FROM toon_save_snapshots WHERE user_id = ? ORDER BY revision DESC LIMIT ${SNAPSHOT_MAX}`).bind(WORLD_EPOCH, WORLD_EPOCH, user.id).all();
    return response({userId: user.id, snapshots: result.results.map(row => ({revision: row.revision, updatedAt: new Date(row.updated_at * 1000).toISOString(), storage: row.storage ?? null, gold: row.gold ?? 0}))});
  }
  if (path === '/api/account/save/restore' && method === 'POST') {
    const {user} = await requireSession(request, db, now);
    const body = await jsonBody(request);
    if (!integer(body.expectedRevision, 0, Number.MAX_SAFE_INTEGER - 1) || !integer(body.revision, 1)) fail(400, 'invalid_revision', 'Send the current revision and the snapshot revision.');
    const kept = await db.prepare('SELECT bundle FROM toon_save_snapshots WHERE user_id = ? AND revision = ?').bind(user.id, body.revision).first();
    if (!kept) fail(404, 'snapshot_not_found', 'This backup is no longer available.');
    // A backup from before the world reopened holds nothing for this world: taking it back
    // would only empty the save.
    const left = currentWorld(JSON.parse(kept.bundle));
    if (left.changed && !Object.keys(left.bundle.slots).length) fail(404, 'snapshot_not_found', 'This backup is from before the world reopened.');
    const result = await db.batch([
      db.prepare(`UPDATE toon_saves SET revision = revision + 1, updated_at = ?, bundle =
        (SELECT bundle FROM toon_save_snapshots WHERE user_id = ? AND revision = ?)
        WHERE user_id = ? AND revision = ? AND EXISTS
        (SELECT 1 FROM toon_save_snapshots WHERE user_id = ? AND revision = ?)
        RETURNING revision, bundle, updated_at`).bind(now, user.id, body.revision, user.id, body.expectedRevision, user.id, body.revision),
      ...snapshotStatements(db, user.id, body.expectedRevision + 1, now),
    ]);
    if (!result[0].results.length) await conflict(db, user.id);
    const save = result[0].results[0];
    return response({userId: user.id, revision: save.revision, bundle: currentWorld(JSON.parse(save.bundle)).bundle, updatedAt: new Date(save.updated_at * 1000).toISOString()});
  }
  fail(404, 'not_found', 'Endpoint not found.');
}

/** The account checks a feature outside this file (the AI chat, hosting/worker/chat.mjs)
 * runs before it spends anything: a POST from the game's own page, a signed-in session
 * owned by the account the page says it is, and per-account limits (each [subject, limit,
 * seconds]: at most `limit` calls in the window). Throws ApiError; answer it with
 * accountError(). Returns {user, now}. */
export async function accountGate(request, env, action, limits) {
  const url = new URL(request.url);
  if (!env?.DB) fail(503, 'service_unavailable', 'Game accounts are temporarily unavailable.');
  if (request.method.toUpperCase() !== 'POST') fail(405, 'method_not_allowed', 'Use POST.');
  if (request.headers.get('origin') !== url.origin) fail(403, 'invalid_origin', 'This request must come from the game website.');
  const now = Math.floor(Date.now() / 1000);
  const session = await requireSession(request, env.DB, now);
  const statements = [];
  for (const [subject, , seconds] of limits) {
    const window = Math.floor(now / seconds);
    const bucket = `${action}:${window}:${await sha256(`${subject}:${session.user.id}`)}`;
    statements.push(env.DB.prepare(`INSERT INTO toon_rate_limits (bucket, count, expires_at)
      VALUES (?, 1, ?) ON CONFLICT(bucket) DO UPDATE SET count = MIN(count + 1, 1000000)
      RETURNING count`).bind(bucket, (window + 1) * seconds));
  }
  statements.push(env.DB.prepare('DELETE FROM toon_rate_limits WHERE bucket IN (SELECT bucket FROM toon_rate_limits WHERE expires_at <= ? LIMIT 100)').bind(now));
  const result = await env.DB.batch(statements);
  for (let i = 0; i < limits.length; i++) {
    if (result[i].results[0].count > limits[i][1]) {
      const retryAfter = (Math.floor(now / limits[i][2]) + 1) * limits[i][2] - now;
      fail(429, 'too_many_messages', 'Too many messages. Please wait a little.', {retryAfter, limit: limits[i][0]});
    }
  }
  return {user: session.user, now};
}

/** The JSON answer for an error thrown by accountGate or a feature built on it. */
export function accountError(error) {
  if (error instanceof ApiError) {
    const extra = error.status === 429 ? {'retry-after': String(error.details.retryAfter)} : {};
    return response({error: {code: error.code, message: error.message}, ...error.details}, error.status, extra);
  }
  return response({error: {code: 'service_unavailable', message: 'The service is temporarily unavailable. Please try again.'}}, 503);
}

/** A JSON answer with the account API's headers. */
export function accountResponse(body, status = 200) {
  return response(body, status);
}

/** Throws the account API's error (status, code, message) from a feature built on it. */
export function accountFail(status, code, message, details) {
  fail(status, code, message, details);
}

/** A request body as JSON, at most maxBytes. */
export function accountJson(request, maxBytes) {
  return jsonBody(request, maxBytes);
}

export async function handleAccountRequest(request, env) {
  try {return await route(request, env);}
  catch (error) {
    if (error instanceof ApiError) {
      const extra = error.status === 429 ? {'retry-after': String(error.details.retryAfter)} : {};
      return response({error: {code: error.code, message: error.message}, ...error.details}, error.status, extra);
    }
    // Do not expose SQL, account existence, passwords, cookies or request bodies.
    return response({error: {code: 'service_unavailable', message: 'Game accounts are temporarily unavailable. Please try again.'}}, 503);
  }
}

export default {fetch: handleAccountRequest};
