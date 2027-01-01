class_name HuntPoints
extends RefCounted
## แต้มล่าประจำแมพ: every kill on a map of MapPlan fills that map's own purse
## (MapPlan.POINTS: an ordinary monster, an elite, the field's boss, a field event done),
## and the purse buys what the map is hunted for, for certain: luck is not the only way.
## Exchanges are not limited in number, and points never expire.
##
## Saved with the hero: profile KEY = {zone id: points}. Points count from MapPlan.open.
##
## OFFERS is the one list of what each map sells and for how many points (the page
## HuntPointsView, the map card, the world players). A price is about twice the points an
## average hunter earns while ONE such piece it can use falls by luck (its own class only,
## a chosen slot that slot only), never under one and a half times; in the levelling maps of
## chapters 1-2, passed in minutes, it is about one exchange or two for a hero who levels
## through the map. tests/integration/hunt_points_test works both out from the game's real
## chances and fails when a price no longer fits. แก่นอาชีพจตุรเทพ is dearer on purpose: one
## and a half times what a hunter who never fells the boss pays, so that points are no
## short cut to the Chatur set.

const KEY := "hunt"
const NAME := "แต้มล่า"
## The most one purse holds (a save is cleaned to it).
const MAX_POINTS := 9999999
## Grade of the gear chapters 1-2 sell.
const GEAR_RARITY := 3

## {id, what (see make), cost} and by kind: "item" + "n" (potion / jewel), "stars" (star),
## "slot_cost" {slot: cost} where a slot has its own price. The map's feature comes first,
## the small offer for the points left over last.
const OFFERS := {
	&"meadow": [{"id": "gear", "what": "gear", "cost": 30}, {"id": "small", "what": "potion", "item": "hp_s", "n": 1, "cost": 10}],
	&"dark_forest": [{"id": "gear", "what": "gear", "cost": 80}, {"id": "small", "what": "potion", "item": "hp_m", "n": 3, "cost": 35}],
	&"desert": [{"id": "gear", "what": "gear", "cost": 110}, {"id": "small", "what": "potion", "item": "hp_m", "n": 3, "cost": 35}],
	&"snow": [{"id": "gear", "what": "gear", "cost": 140}, {"id": "small", "what": "potion", "item": "hp_l", "n": 3, "cost": 35}],
	&"volcano": [{"id": "gear", "what": "gear", "cost": 200}, {"id": "small", "what": "potion", "item": "hp_l", "n": 3, "cost": 35}],
	&"graveyard": [{"id": "gear", "what": "gear", "cost": 300}, {"id": "small", "what": "potion", "item": "hp_l", "n": 3, "cost": 35}],
	&"swamp": [{"id": "book", "what": "book", "cost": 350}, {"id": "small", "what": "potion", "item": "hp_l", "n": 3, "cost": 35}],
	&"storm": [{"id": "gear", "what": "gear", "cost": 380}, {"id": "small", "what": "potion", "item": "hp_l", "n": 3, "cost": 35}],
	&"sky": [{"id": "gear", "what": "gear", "cost": 420}, {"id": "small", "what": "potion", "item": "hp_l", "n": 3, "cost": 35}],
	&"abyss": [{"id": "wing", "what": "wing", "cost": 1200}, {"id": "small", "what": "potion", "item": "hp_l", "n": 3, "cost": 35}],
	&"void": [{"id": "wing", "what": "wing", "cost": 600}, {"id": "small", "what": "potion", "item": "hp_xl", "n": 3, "cost": 30}],
	&"dawn_forest": [{"id": "star", "what": "star", "stars": 50, "cost": 370}, {"id": "small", "what": "potion", "item": "hp_xl", "n": 3, "cost": 50}],
	&"crystal_valley": [{"id": "star", "what": "star", "stars": 100, "cost": 370}, {"id": "small", "what": "potion", "item": "hp_xl", "n": 3, "cost": 50}],
	&"sky_citadel": [{"id": "star", "what": "star", "stars": 150, "cost": 370}, {"id": "small", "what": "potion", "item": "hp_xl", "n": 3, "cost": 50}],
	&"eclipse_realm": [{"id": "star", "what": "star", "stars": 200, "cost": 370}, {"id": "small", "what": "potion", "item": "hp_xl", "n": 3, "cost": 50}],
	&"lotus_sanctum": [{"id": "divine", "what": "divine", "cost": 2100}, {"id": "scale", "what": "jewel", "item": "lotus_scale", "n": 1, "cost": 20},
		{"id": "small", "what": "potion", "item": "hp_god", "n": 3, "cost": 40}],
	&"drowned_abyss": [{"id": "core", "what": "jewel", "item": "set_core", "n": 1, "cost": 4000}, {"id": "pink", "what": "jewel", "item": "pink", "n": 1, "cost": 450},
		{"id": "purple", "what": "jewel", "item": "purple", "n": 1, "cost": 150}, {"id": "chaos", "what": "jewel", "item": "chaos", "n": 1, "cost": 150},
		{"id": "small", "what": "potion", "item": "hp_god", "n": 3, "cost": 40}],
	&"sky_dragon_isle": [{"id": "weapon", "what": "dragon_weapon", "cost": 2700}, {"id": "wings", "what": "dragon_wings", "cost": 13000},
		{"id": "star350", "what": "star350", "cost": 22000}, {"id": "egg", "what": "jewel", "item": "sky_dragon_egg", "n": 1, "cost": 700},
		{"id": "fragment", "what": "jewel", "item": "dragon_fragment", "n": 1, "cost": 45}, {"id": "small", "what": "potion", "item": "hp_god", "n": 3, "cost": 45}],
	&"heaven_realm": [{"id": "star500", "what": "star500", "cost": 8000, "slot_cost": {"wings": 13000}}, {"id": "core", "what": "jewel", "item": "set_core", "n": 1, "cost": 85},
		{"id": "scale", "what": "jewel", "item": "lotus_scale", "n": 1, "cost": 30}, {"id": "small", "what": "potion", "item": "hp_god", "n": 3, "cost": 40}],
	&"underworld": [{"id": "core", "what": "jewel", "item": "chatur_core", "n": 1, "cost": 150}, {"id": "jewelry", "what": "chatur", "cost": 1600},
		{"id": "star500", "what": "star500", "cost": 4000, "slot_cost": {"wings": 6500}}, {"id": "horn", "what": "jewel", "item": "dark_steed_horn", "n": 1, "cost": 480},
		{"id": "small", "what": "jewel", "item": "purple", "n": 10, "cost": 30}],
}


# --- The purse ------------------------------------------------------------------------

## The hero's purses (the saved dictionary itself).
static func purses() -> Dictionary:
	if not Game.profile.get(KEY) is Dictionary:
		Game.profile[KEY] = {}
	return Game.profile[KEY]


static func points(zone: StringName) -> int:
	if not Game.has_profile or not Game.profile.get(KEY) is Dictionary:
		return 0
	return int((Game.profile[KEY] as Dictionary).get(String(zone), 0))


## `kind` (MapPlan.POINTS) happened on `zone` at time `t` (the world's clock by default):
## the points it gave (0 on a map that is not in the plan, or before the plan opens).
static func add(zone: StringName, kind: String, t := -1.0) -> int:
	if not Game.has_profile or not MapPlan.has(zone) or not MapPlan.POINTS.has(kind):
		return 0
	if not MapPlan.open(t if t >= 0.0 else WorldPresence.clock()):
		return 0
	var got := int(MapPlan.POINTS[kind])
	purses()[String(zone)] = mini(points(zone) + got, MAX_POINTS)
	Game.mark_dirty()
	return got


## Zone: a kill whose loot is the hero's. The field's own boss, an elite, or an ordinary
## monster; a boss's summoned help in ยมโลก drops nothing and so gives nothing.
static func on_kill(zone: StringName, mob: Mob, field_boss: bool) -> void:
	if zone == UnderworldData.ID and mob.has_meta("summoned"):
		return
	add(zone, "boss" if field_boss else ("elite" if bool(mob.template.get("elite", false)) else "normal"))


## One line for the map's card: "แต้มล่า 1,240 · แลกได้แล้ว: อาวุธในตำนาน".
static func line(zone: StringName) -> String:
	if not OFFERS.has(zone):
		return ""
	if not MapPlan.open(WorldPresence.clock()):
		return "%sเริ่ม %s" % [NAME, WeeklyCollect.date_text(float(MapPlan.OPEN_UNIX))]
	var have := points(zone)
	var e: Dictionary = OFFERS[zone][0]
	var cost := int(e.cost)
	var what := short_name(zone, e)
	if have >= cost:
		return "%s %s · แลก%sได้แล้ว" % [NAME, PlayerStall.thousands(have), what]
	return "%s %s/%s · แลก%s" % [NAME, PlayerStall.thousands(have), PlayerStall.thousands(cost), what]


# --- The offers -----------------------------------------------------------------------

static func entry(zone: StringName, id: String) -> Dictionary:
	for e in OFFERS.get(zone, []):
		if String(e.id) == id:
			return e
	return {}


## The price of an offer (of its chosen slot where that has its own). Any class, any player.
static func cost_of(zone: StringName, id: String, choice := "") -> int:
	var e := entry(zone, id)
	return int((e.get("slot_cost", {}) as Dictionary).get(choice, e.get("cost", 0)))


## What may be picked in an offer ([] = nothing to pick): gear slots, or the ids of the
## class's book stages not read yet (`books`: the profile's read ones).
static func choices_of(zone: StringName, e: Dictionary, cls: StringName, books := {}) -> Array[String]:
	var out: Array[String] = []
	match String(e.get("what", "")):
		"star": out.assign(ItemData.SLOTS)
		"divine": out.assign(DivineGearData.SLOTS)
		"star350": out.assign(Star350Gear.SLOTS)
		"star500": out.assign(Star500Gear.SLOTS)
		"chatur": out.assign(ChaturGear.DROP_SLOTS)
		"book":
			# The stages this map's monsters drop (SkillBook.drop_for), nearest level first.
			var m: Dictionary = MapPlan.MAPS[zone]
			var found: Array = SkillBook.stages(cls).filter(func(s):
				return int(s.level) >= int(m.from) - SkillBook.DROP_BELOW and int(s.level) <= int(m.to) + SkillBook.DROP_ABOVE and not books.has(String(s.id)))
			found.sort_custom(func(a, b): return int(a.level) > int(b.level))
			for s in found:
				out.append(String(s.id))
	return out


## The item an offer gives a hero of class `cls` and level `level`, rolled on `rng`
## ({} for a choice it does not have).
static func make(zone: StringName, id: String, choice: String, cls: StringName, level: int, rng: RandomNumberGenerator) -> Dictionary:
	var e := entry(zone, id)
	match String(e.get("what", "")):
		"potion": return ItemData.potion(String(e.item), int(e.n))
		"jewel": return ItemData.jewel(String(e.item), int(e.n))
		"gear":
			var m: Dictionary = MapPlan.MAPS[zone]
			# Of the map's level, and never above a hero who is still levelling through it.
			return ItemData.generate(clampi(level, int(m.from), int(m.to)), cls, rng, GEAR_RARITY, String(MapPlan.feature(zone).slot))
		"wing": return ItemData.wings(rng, String(cls))
		"dragon_weapon": return DragonGearData.weapon(cls, rng)
		"dragon_wings": return DragonGearData.wings(cls, rng)
		"book": return SkillBook.item(choice) if SkillBook.class_of(choice) == String(cls) else {}
		"star": return StarProgression.item(cls, int(e.stars), choice, rng) if ItemData.SLOTS.has(choice) else {}
		"divine": return DivineGearData.item(cls, choice, rng) if DivineGearData.SLOTS.has(choice) else {}
		"star350": return Star350Gear.item(String(cls), choice) if Star350Gear.SLOTS.has(choice) else {}
		"star500": return Star500Gear.item(String(cls), choice) if Star500Gear.SLOTS.has(choice) else {}
		"chatur": return ChaturGear.item(String(cls), choice) if ChaturGear.DROP_SLOTS.has(choice) else {}
	return {}


## The offer's short name ("อาวุธในตำนาน", "อุปกรณ์ดาว 150").
static func short_name(zone: StringName, e: Dictionary) -> String:
	match String(e.get("what", "")):
		"potion": return "%s ×%d" % [String(ItemData.POTIONS[e.item].name), int(e.n)]
		"jewel": return String(ItemData.JEWELS[e.item].name) + (" ×%d" % int(e.n) if int(e.n) > 1 else "")
		"gear": return "%s%s" % [String(ItemData.SLOT_NAMES[MapPlan.feature(zone).slot]), String(ItemData.RARITY_NAMES[GEAR_RARITY])]
		"wing": return "ปีก Lv.%d" % ItemData.WING_DROP_LEVEL
		"book": return "ตำราสกิล"
		"star": return "อุปกรณ์ดาว %d" % int(e.stars)
		"divine": return "ชุดประจำอาชีพ %d ดาว" % DivineGearData.STARS
		"dragon_weapon": return "อาวุธเทพมังกร"
		"dragon_wings": return "ปีกเทพมังกร"
		"star350": return "อุปกรณ์ดาว %d" % Star350Gear.STARS
		"star500": return "อุปกรณ์ดาว %d" % Star500Gear.STARS
		"chatur": return "แหวน/สร้อย%s" % ChaturGear.TAG
	return ""


static func _note(zone: StringName, e: Dictionary) -> String:
	match String(e.get("what", "")):
		"gear": return "ของอาชีพคุณ เลเวลพอดีตัวในช่วง %s" % MapPlan.band(zone)
		"book": return "เลือกตำราของอาชีพคุณที่ยังไม่ได้อ่าน"
		"wing", "dragon_weapon", "dragon_wings": return "ของอาชีพคุณ ค่าพลังสุ่มเหมือนที่ดรอป"
		"star", "divine": return "ของอาชีพคุณ เลือกช่องได้ ค่าพลังสุ่มเหมือนที่ดรอป"
		"star350", "star500": return "ของอาชีพคุณ เลือกช่องได้"
		"chatur": return "ของอาชีพคุณ เลือกแหวนหรือสร้อย"
		"potion": return "ของเล็กสำหรับแต้มที่เหลือ"
	match String(e.get("item", "")):
		"lotus_scale": return "ใช้ผสมแหวน/สร้อยชุดเซต 250 ดาว"
		"set_core": return "วัตถุดิบผสมชุดเซต 250 ดาว"
		"sky_dragon_egg": return "ใช้ทำสัตว์ขี่มังกรฟ้าเทพ และอัปเกรดชุดเป็น 350 ดาว"
		"dragon_fragment": return "ครบ %d ชิ้นแลกคอสตูมมังกรหยก" % SkyIsleLoot.COSTUME_FRAGMENTS
		"chatur_core": return "วัตถุดิบตีชุด%s" % ChaturGear.TAG
		"dark_steed_horn": return "ใช้ทำสัตว์ขี่ม้าทมิฬ"
	return "เพชรตีบวก"


static var _sample_rng := RandomNumberGenerator.new()


## What `zone` sells the hero: [{id, name, cost, note, item (what it looks like, for the
## icon), choices: [{id, name, cost, item}]}], [] on a map without a purse. Another class or
## level may be asked for (the world players).
static func offers(zone: StringName, cls := &"", level := -1) -> Array:
	var out: Array = []
	var own := cls == &""
	var c := Game.class_id() if own else cls
	var lv := level if level > 0 else (int(Game.profile.get("level", 1)) if Game.has_profile else 1)
	var books: Dictionary = Game.profile.get("books", {}) if own and Game.has_profile else {}
	for e in OFFERS.get(zone, []):
		var id := String(e.id)
		# The same sample each time the page is built (its roll is not the one given).
		_sample_rng.seed = 7
		var picks: Array = []
		for choice in choices_of(zone, e, c, books):
			var item := make(zone, id, choice, c, lv, _sample_rng)
			picks.append({"id": choice, "name": ItemData.name_of(item), "cost": cost_of(zone, id, choice), "item": item})
		out.append({"id": id, "name": short_name(zone, e), "cost": int(e.cost), "note": _note(zone, e), "choices": picks,
			"item": picks[0].item if not picks.is_empty() else ({} if String(e.what) == "book" else make(zone, id, "", c, lv, _sample_rng))})
	return out


# --- The exchange ---------------------------------------------------------------------

## Why the hero cannot have offer `id` now ("" when it can). Without a choice, an offer
## with slots is judged by its cheapest.
static func problem(zone: StringName, id: String, choice := "") -> String:
	if not Game.has_profile:
		return "ยังไม่มีตัวละคร"
	var e := entry(zone, id)
	if e.is_empty():
		return "แมพนี้ไม่มีของชิ้นนี้"
	var books: Variant = Game.profile.get("books", {})
	var picks := choices_of(zone, e, Game.class_id(), books if books is Dictionary else {})
	if String(e.what) == "book" and picks.is_empty():
		return "อ่านตำราช่วงเลเวลนี้ครบแล้ว"
	if choice != "" and not picks.has(choice):
		return "เลือกของก่อน"
	var short := cost_of(zone, id, choice) - points(zone)
	if short > 0:
		return "ขาดอีก %s แต้ม" % PlayerStall.thousands(short)
	return "" if _fits(e, choice) else "กระเป๋าเต็ม"


static func can(zone: StringName, id: String, choice := "") -> bool:
	return problem(zone, id, choice) == ""


## Room in the bag: a free slot, or the pile a stack joins (Game.add_item).
static func _fits(e: Dictionary, choice: String) -> bool:
	if Game.inventory_free() > 0:
		return true
	var kind := String(e.what) if String(e.what) in ["potion", "jewel"] else (SkillBook.KIND if String(e.what) == "book" else "")
	var id := choice if kind == SkillBook.KIND else String(e.get("item", ""))
	return kind != "" and Game.profile.inv.any(func(have): return have.get("kind", "") == kind and String(have.get("id", "")) == id)


## Buys offer `id` (`choice` where it has any): the item goes to the bag, then the points
## are taken. {ok, item, text}: nothing is taken when not ok, and `text` says why.
static func exchange(zone: StringName, id: String, choice := "") -> Dictionary:
	var why := problem(zone, id, choice)
	var e := entry(zone, id)
	if why == "" and choice == "" and not choices_of(zone, e, Game.class_id()).is_empty():
		why = "เลือกของก่อน"
	if why != "":
		return {"ok": false, "item": {}, "text": why}
	var item := make(zone, id, choice, Game.class_id(), int(Game.profile.level), Game.rng)
	if item.is_empty():
		return {"ok": false, "item": {}, "text": "แมพนี้ไม่มีของชิ้นนี้"}
	# What the page and the chat name: a stack is merged into its pile by add_item.
	var got := item.duplicate(true)
	if not Game.add_item(item):
		return {"ok": false, "item": {}, "text": "กระเป๋าเต็ม"}
	purses()[String(zone)] = points(zone) - cost_of(zone, id, choice)
	Game.save_soon()
	var n := int(got.get("count", 1))
	return {"ok": true, "item": got, "text": "แลก %s%s แล้ว" % [ItemData.name_of(got), " ×%d" % n if n > 1 else ""]}


# --- The save -------------------------------------------------------------------------

## Cleans the saved purses (Game._repair): only the plan's maps, whole points from 0 to
## MAX_POINTS. Anything else is dropped; a save is never refused for them.
static func repair(profile: Dictionary) -> void:
	if not profile.has(KEY):
		return
	if not profile[KEY] is Dictionary:
		profile.erase(KEY)
		return
	var clean := {}
	for zone in profile[KEY]:
		var n: Variant = profile[KEY][zone]
		if (zone is String or zone is StringName) and MapPlan.has(StringName(zone)) and (n is int or (n is float and is_finite(float(n)))):
			var whole := int(clampf(float(n), 0.0, float(MAX_POINTS)))
			if whole > 0:
				clean[String(zone)] = whole
	profile[KEY] = clean
