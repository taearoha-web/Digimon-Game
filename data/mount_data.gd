class_name MountData
extends RefCounted
## Mounts (สัตว์ขี่): crafted and levelled in the game menu (tab "สัตว์ขี่"), one picked
## as the active mount. All seven share the speed and the odds and price of every step (SPEED,
## CHAOS, CHANCE). The five ordinary ones are equal in stats too; the two that are hard to get
## start further up (HEAD_START, worth): ม้าทมิฬ at Lv.1 is better than any ordinary one at Lv.5,
## จิ้งจอกเก้าหาง than a ม้าทมิฬ one level above it. The material comes from a mount's own place,
## DROP a kill, but จิ้งจอกเก้าหาง's orb, which the world boss gives for certain (its hours are
## few: FoxShrineData, FoxLoot).
## Each has its own material (a stackable "jewel" item, ItemData.JEWELS): the four of ORDER
## drop in every hunting field (Zone.mount_mat_drops), มังกรฟ้าเทพ's egg on เกาะลอยฟ้าเทพมังกร
## (SkyIsleLoot), ม้าทมิฬ's horn in ยมโลก (UnderworldData), จิ้งจอกเก้าหาง's orb comes from the
## boss of that name (FoxLoot.ORB). Lv.1 is crafted and Lv.2-MAX_LEVEL are upgrades; every step takes one material and CHAOS chaos jewels and succeeds at CHANCE
## (a miss uses them up and keeps the level, Game.craft_mount).
## While a mount is the active one its HP / ATK / DEF / crit bonus (BONUS x worth) is
## part of the hero's stats (HeroStats.compute), ridden or not; riding only adds speed.
## Riding: the hero moves faster and fights from the saddle (attacks, skills, auto
## hunting and hits keep it riding, weapon in hand; SaddlePose keeps the legs seated
## while the upper body swings). Death puts it back on foot. The town, the hunting
## fields and the guild war (where the AI fighters ride too, GuildFighter) allow riding;
## the arena, ranked duels and the tower do not.
## Saved as profile["mounts"] ({id: level 1-MAX_LEVEL}; old saves kept a list of owned
## ids, which Game._repair turns into level 1) and profile["mount"] (active id, "" = none).

const MAX_LEVEL := 5

## What every mount shares. Move speed while riding:
const SPEED := 0.75
## The chance of its material, a kill where it drops (every mount but the fox: SURE).
const DROP := 0.01
## The fox's orb: given to every one who fought the boss, no roll.
const SURE := 1.0
## Chaos jewels of a step (with one material) and its success chance, craft and upgrades alike.
const CHAOS := 1
const CHANCE := 0.01
## Stat shares per level: hp / atk / def multiply the stat, crit adds crit chance.
const BONUS := {"hp": 0.10, "atk": 0.05, "def": 0.03, "crit": 0.03}
## The levels a hard one is ahead of an ordinary mount from its Lv.1 on (none: 0).
const HEAD_START := {"dark_steed": 5.0, "nine_tail_fox": 6.5}

## id -> name, mat (its material, an ItemData.JEWELS id), what it is and the colour of its
## card in the menu; speed, drop, chaos, chance and bonus are the shared ones above.
## MountVisual builds each body.
const MOUNTS := {
	"thunder_wolf": {"name": "หมาป่าสายฟ้า", "color": Color("5f7fd6"), "mat": "wolf_fang",
		"speed": SPEED, "drop": DROP, "chaos": CHAOS, "chance": CHANCE, "bonus": BONUS,
		"desc": "หมาป่าขนฟูลายสายฟ้า วิ่งไวดุจสายลม"},
	"glow_stag": {"name": "กวางเรืองแสง", "color": Color("7fe7d8"), "mat": "stag_antler",
		"speed": SPEED, "drop": DROP, "chaos": CHAOS, "chance": CHANCE, "bonus": BONUS,
		"desc": "กวางน้อยขาวนวล เขาเรืองแสงสีฟ้าในยามค่ำคืน"},
	"griffin": {"name": "กริฟฟิน", "color": Color("e8b24a"), "mat": "griffin_plume",
		"speed": SPEED, "drop": DROP, "chaos": CHAOS, "chance": CHANCE, "bonus": BONUS,
		"desc": "ครึ่งพญาอินทรีครึ่งสิงโต กระพือปีกพาทะยาน"},
	"fire_drake": {"name": "มังกรน้อยเพลิง", "color": Color("ff6a3d"), "mat": "drake_scale",
		"speed": SPEED, "drop": DROP, "chaos": CHAOS, "chance": CHANCE, "bonus": BONUS,
		"desc": "มังกรน้อยขี้เล่น หางมีเปลวไฟลุกโชน"},
	# Its egg (SkyIsleLoot.EGG) drops on เกาะลอยฟ้าเทพมังกร alone.
	"sky_dragon": {"name": "มังกรฟ้าเทพ", "color": Color("3fd6b4"), "mat": "sky_dragon_egg",
		"speed": SPEED, "drop": DROP, "chaos": CHAOS, "chance": CHANCE, "bonus": BONUS,
		"desc": "มังกรฟ้าเกล็ดหยกแผงคอทอง เหินเมฆพาทะยาน"},
	# Its horn drops in ยมโลก alone.
	"dark_steed": {"name": "ม้าทมิฬ", "color": Color("c9a24a"), "mat": "dark_steed_horn",
		"speed": SPEED, "drop": DROP, "chaos": CHAOS, "chance": CHANCE, "bonus": BONUS,
		"desc": "ม้าศึกทมิฬเขาเกลียวทองดั่งยูนิคอน ลวดลายทองทั่วกาย ตาแดงดั่งไฟ"},
	# Its orb (FoxLoot.ORB) comes from the world boss of ศาลเจ้าจิ้งจอกเก้าหาง alone, for certain.
	"nine_tail_fox": {"name": "จิ้งจอกเก้าหาง", "color": Color("e8573a"), "mat": "fox_orb",
		"speed": SPEED, "drop": SURE, "chaos": CHAOS, "chance": CHANCE, "bonus": BONUS,
		"desc": "จิ้งจอกขาวแต้มลายชาดทอง เก้าหางฟูปลายไฟจิ้งจอก กระดิ่งน้อยห้อยคอ"},
}

## The day the mounts became equal in price and odds, and what they took before it ("chaos"
## jewels and materials times the level of the step): a mount made before keeps its level, the
## world players' (WorldGear) as the players' own.
const EVEN_UNIX := 1797941700
const BEFORE := {
	"thunder_wolf": {"drop": 0.01, "chaos": 5, "chance": 1.0},
	"glow_stag": {"drop": 0.0075, "chaos": 8, "chance": 0.75},
	"griffin": {"drop": 0.005, "chaos": 10, "chance": 0.50},
	"fire_drake": {"drop": 0.005, "chaos": 15, "chance": 0.30},
	"sky_dragon": {"drop": 0.005, "chaos": 20, "chance": 0.20},
	"dark_steed": {"drop": 0.01, "chaos": 1, "chance": 0.01, "flat": true},
}
## The moment the hard ones got their HEAD_START: the world players' tries go by it from then
## on (WorldGear), the ones before it stay as they were made.
const RANK_UNIX := 1798207200
## The mounts whose material every hunting field drops (Zone.mount_mat_drops), in
## the menu's order.
const ORDER: Array[String] = ["thunder_wolf", "glow_stag", "griffin", "fire_drake"]

## Every mount in the menu's order. A new one goes last: the world players' materials are kept
## by place (WorldGear Sim.mats).
const ALL: Array[String] = ["thunder_wolf", "glow_stag", "griffin", "fire_drake", "sky_dragon", "dark_steed", "nine_tail_fox"]
const BONUS_ORDER: Array[String] = ["hp", "atk", "def", "crit"]


static func exists(id: String) -> bool:
	return MOUNTS.has(id)


static func info(id: String) -> Dictionary:
	return MOUNTS.get(id, {})


static func speed_bonus(id: String) -> float:
	return float(MOUNTS.get(id, {}).get("speed", 0.0))


## The material item id of a mount ("" for an unknown id).
static func mat_of(id: String) -> String:
	return String(MOUNTS.get(id, {}).get("mat", ""))


## The mount a material belongs to ("" when `mat` is no mount material).
static func mount_of_mat(mat: String) -> String:
	for id in ALL:
		if String(MOUNTS[id].mat) == mat:
			return id
	return ""


## Whether a mount's material is certain where it comes from (the world boss's orb) instead of
## a DROP chance a kill.
static func sure(id: String) -> bool:
	return float(MOUNTS.get(id, {}).get("drop", 0.0)) >= SURE


## Where a mount's material drops, for the menu.
static func drop_place(id: String) -> String:
	match id:
		"sky_dragon":
			return SkyIsleData.TITLE
		"dark_steed":
			return UnderworldData.TITLE
		"nine_tail_fox":
			return FoxShrineData.TITLE
	return "ทุกแผนที่ล่า"


## The same with its odds: "ดรอปที่ ยมโลก 1%" / "ได้แน่นอนจากบอสที่ ศาลเจ้าจิ้งจอกเก้าหาง".
static func drop_text(id: String) -> String:
	if sure(id):
		return "จากบอสโลกที่ %s ได้แน่นอน" % drop_place(id)
	return "ดรอปที่ %s %s%% ต่อตัว" % [drop_place(id), String.num(float(info(id).get("drop", 0.0)) * 100.0, 2).trim_suffix(".0")]


## What the step to `level` (1 = craft) takes: {mat: count, chaos: count}.
static func cost(id: String, level: int) -> Dictionary:
	if not exists(id) or level < 1 or level > MAX_LEVEL:
		return {}
	return {"mat": 1, "chaos": CHAOS}


## The same before EVEN_UNIX (a mount that came after it: as now).
static func cost_before(id: String, level: int) -> Dictionary:
	if not BEFORE.has(id):
		return cost(id, level)
	var was: Dictionary = BEFORE[id]
	var n := 1 if was.has("flat") else level
	return {"mat": n, "chaos": int(was.chaos) * n}


## Success chance (0-1) of every craft / level-up step of a mount (0 for an unknown id).
static func chance(id: String) -> float:
	return clampf(float(MOUNTS.get(id, {}).get("chance", 0.0)), 0.0, 1.0)


## "100%" / "35%": the success chance as the menu shows it.
static func chance_text(id: String) -> String:
	return "%d%%" % roundi(chance(id) * 100.0)


## What a mount at `level` is worth, in levels of an ordinary one (0 = not owned): the higher
## the better, and equal ones are equally good.
static func worth(id: String, level: int) -> float:
	if not exists(id) or level <= 0:
		return 0.0
	return float(mini(level, MAX_LEVEL)) + float(HEAD_START.get(id, 0.0))


## What one of the hard mounts beats, for its card ("" for an ordinary one).
static func beats_text(id: String) -> String:
	match id:
		"dark_steed":
			return "Lv.1 แกร่งกว่าสัตว์ขี่ทั่วไป Lv.%d" % MAX_LEVEL
		"nine_tail_fox":
			return "แกร่งกว่า%sที่สูงกว่า 1 เลเวล" % String(MOUNTS.dark_steed.name)
	return ""


## Stat shares of a mount at `level` (0 = not owned: {}): {hp, atk, def, crit}.
static func bonus(id: String, level: int) -> Dictionary:
	var out := {}
	var steps := worth(id, level)
	if steps <= 0.0:
		return out
	var per: Dictionary = MOUNTS[id].bonus
	for key in per:
		out[key] = float(per[key]) * steps
	return out


## "HP +3% · พลังโจมตี +1%" (speed while riding added with `with_speed`).
static func bonus_text(id: String, level: int, with_speed := true) -> String:
	var parts: PackedStringArray = []
	var b := bonus(id, level)
	for key in BONUS_ORDER:
		if b.has(key):
			parts.append("%s +%s%%" % [ItemData.STAT_LABELS.get(key, key), String.num(float(b[key]) * 100.0, 1).trim_suffix(".0")])
	if with_speed:
		parts.append("ความเร็วตอนขี่ +%d%%" % roundi(speed_bonus(id) * 100.0))
	return " · ".join(parts)


## True where heroes may ride: the town, the hunting fields and the guild war (not
## the arena, ranked duels or the tower).
static func zone_allows(zone_data: Dictionary) -> bool:
	# The guild war is flagged pvp too, but riding is allowed there.
	if bool(zone_data.get("guildwar", false)) or bool(zone_data.get("maze", false)):
		return true
	for key in ["pvp", "tower", "arena"]:
		if bool(zone_data.get(key, false)):
			return false
	return true
