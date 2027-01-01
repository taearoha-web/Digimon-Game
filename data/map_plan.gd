class_name MapPlan
extends RefCounted
## The plan of the world: which map follows which, whom it suits and what it is hunted for.
## One table that the world map (WarpScreen), the drops (Zone._feature_drop), the hunt points
## (HuntPoints), the field events (FieldEvents), the world players (WorldPlayers.session_zone,
## WorldGear) and the chat (ChatFacts) all read, so they never tell different stories.
##
## Nothing here locks a map: entry is ZoneData.access_reason's as before. "from"/"to" are the
## levels (chapters 1-3) or stars (from chapter 4) a map SUITS.
##
## "feature" is what the map gives ON TOP of its old table (no old chance was lowered):
##   {"kind": "slot", "slot", "chance", "rarity"}  one more piece of that slot, its rarity at least
##   {"kind": "book", "times"}                     the skill book roll, `times` as often in all
##   {"kind": "wing", "chance"}                    one more Lv.100 wing roll
##   {"kind": "double", "what": [..]}              the named finds roll twice: "divine", "scale",
##                                                 "jewel", "core"
##   {"kind": "own"}                               its own table is the feature already
## `say` names it in a few words (the map card, the chat).

## The plan starts here, for the hero and the world players alike (2 Jan 2027 06:00 Thai).
const OPEN_UNIX := 1798844400

const CHAPTERS := [
	{"id": "start", "name": "เริ่มผจญภัย", "color": Color("7fd66b"), "zones": [&"meadow", &"dark_forest", &"desert", &"snow", &"volcano"]},
	{"id": "danger", "name": "แดนอันตราย", "color": Color("b98cff"), "zones": [&"graveyard", &"swamp", &"storm", &"sky"]},
	{"id": "gate", "name": "ประตูนรก", "color": Color("ff6a4a"), "zones": [&"abyss", &"void"]},
	{"id": "stars", "name": "เส้นทางดาว", "color": Color("6fc8ff"), "zones": [&"dawn_forest", &"crystal_valley", &"sky_citadel", &"eclipse_realm"]},
	{"id": "gods", "name": "แดนเทพ", "color": Color("ff9ed2"), "zones": [&"lotus_sanctum", &"drowned_abyss"]},
	{"id": "peak", "name": "จุดสูงสุด", "color": Color("ffc93c"), "zones": [&"sky_dragon_isle", &"heaven_realm", &"underworld"]},
]

const MAPS := {
	&"meadow": {"from": 1, "to": 6, "say": "อาวุธ", "feature": {"kind": "slot", "slot": "weapon", "chance": 0.03, "rarity": 1}},
	&"dark_forest": {"from": 7, "to": 14, "say": "ชุดเกราะ", "feature": {"kind": "slot", "slot": "armor", "chance": 0.03, "rarity": 1}},
	&"desert": {"from": 15, "to": 22, "say": "หมวก", "feature": {"kind": "slot", "slot": "helm", "chance": 0.03, "rarity": 1}},
	&"snow": {"from": 23, "to": 30, "say": "รองเท้า", "feature": {"kind": "slot", "slot": "boots", "chance": 0.03, "rarity": 1}},
	&"volcano": {"from": 31, "to": 40, "say": "แหวน", "feature": {"kind": "slot", "slot": "ring", "chance": 0.03, "rarity": 1}},
	&"graveyard": {"from": 41, "to": 52, "say": "สร้อยเกรดสูง", "feature": {"kind": "slot", "slot": "amulet", "chance": 0.03, "rarity": 2}},
	&"swamp": {"from": 53, "to": 64, "say": "หนังสือสกิล", "feature": {"kind": "book", "times": 2.0}},
	&"storm": {"from": 65, "to": 76, "say": "อาวุธเกรดสูง", "feature": {"kind": "slot", "slot": "weapon", "chance": 0.03, "rarity": 2}},
	&"sky": {"from": 77, "to": 88, "say": "ชุดเกราะเกรดสูง", "feature": {"kind": "slot", "slot": "armor", "chance": 0.03, "rarity": 2}},
	&"abyss": {"from": 89, "to": 99, "say": "ปีก Lv.100", "feature": {"kind": "wing", "chance": 0.003}},
	&"void": {"from": 100, "to": 100, "say": "ปีก Lv.100", "feature": {"kind": "wing", "chance": 0.003}},
	&"dawn_forest": {"from": 1, "to": 49, "say": "อุปกรณ์ดาว 50", "feature": {"kind": "own"}},
	&"crystal_valley": {"from": 50, "to": 99, "say": "อุปกรณ์ดาว 100", "feature": {"kind": "own"}},
	&"sky_citadel": {"from": 100, "to": 149, "say": "อุปกรณ์ดาว 150", "feature": {"kind": "own"}},
	&"eclipse_realm": {"from": 150, "to": 199, "say": "อุปกรณ์ดาว 200", "feature": {"kind": "own"}},
	&"lotus_sanctum": {"from": 200, "to": 249, "say": "ชุดประจำอาชีพ · เกล็ดบัวดารา x2", "feature": {"kind": "double", "what": ["divine", "scale"]}},
	&"drowned_abyss": {"from": 250, "to": 299, "say": "เพชร · แก่นเทพหลอมเซต x2", "feature": {"kind": "double", "what": ["jewel", "core"]}},
	&"sky_dragon_isle": {"from": 300, "to": 399, "say": "อาวุธ ปีก และชุดมังกร", "feature": {"kind": "own"}},
	&"heaven_realm": {"from": 400, "to": 499, "say": "อุปกรณ์ดาว 500", "feature": {"kind": "own"}},
	&"underworld": {"from": 500, "to": 500, "say": "จตุรเทพ · ม้าทมิฬ", "feature": {"kind": "own"}},
}

## Hunt points of a kill (HuntPoints), each map its own purse: an ordinary monster, an elite,
## the field's boss, and a field event done (FieldEvents.KINDS).
const POINTS := {"normal": 1, "elite": 3, "boss": 25, "chest": 15, "horde": 20, "leader": 30}

## The field events (FieldEvents): one in every map each EVENT_PERIOD seconds, EVENT_LENGTH
## long, at a moment and place read off the clock, so every device shows the same.
const EVENT_PERIOD := 720
const EVENT_LENGTH := 240
const EVENT_KINDS: Array[String] = ["chest", "horde", "leader"]


static func open(t: float) -> bool:
	return t >= float(OPEN_UNIX)


static func has(zone: StringName) -> bool:
	return MAPS.has(zone)


## Every map in travel order.
static func order() -> Array[StringName]:
	var out: Array[StringName] = []
	for ch in CHAPTERS:
		for z in ch.zones:
			out.append(z)
	return out


static func chapter_of(zone: StringName) -> int:
	for i in CHAPTERS.size():
		if (CHAPTERS[i].zones as Array).has(zone):
			return i
	return -1


## Whether the map's band counts stars (chapter 4 on).
static func by_stars(zone: StringName) -> bool:
	return chapter_of(zone) >= 3


static func feature(zone: StringName) -> Dictionary:
	return MAPS[zone].feature if MAPS.has(zone) else {}


static func say(zone: StringName) -> String:
	return String(MAPS[zone].say) if MAPS.has(zone) else ""


## "Lv.1–6", "★200–249", "★500".
static func band(zone: StringName) -> String:
	if not MAPS.has(zone):
		return ""
	var m: Dictionary = MAPS[zone]
	var head := "★" if by_stars(zone) else "Lv."
	return head + (str(m.from) if int(m.from) == int(m.to) else "%d–%d" % [m.from, m.to])


## The map that suits a hero of `level` and `stars` best.
static func best_for(level: int, stars: int) -> StringName:
	var starred := level >= 100 and stars >= 1
	var out: StringName = &"meadow"
	for z in order():
		if by_stars(z) != starred:
			continue
		if (stars if starred else level) >= int(MAPS[z].from):
			out = z
	return out


## -1 the map is below the hero, 0 it suits it, 1 it is still too hard.
static func fit(zone: StringName, level: int, stars: int) -> int:
	if not MAPS.has(zone):
		return 0
	if zone == best_for(level, stars):
		return 0
	var at := order()
	return -1 if at.find(zone) < at.find(best_for(level, stars)) else 1
