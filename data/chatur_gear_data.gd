class_name ChaturGear
extends RefCounted

const KEY := "chatur"
const TAG := "จตุรเทพ"
const CORE := "chatur_core"
const CORE_NAME := "แก่นอาชีพจตุรเทพ"
const ZONE: StringName = &"underworld"
const ZONE_TITLE := "ยมโลก"

const OPEN_UNIX := 1797036300
const STARS := 500
const LEVEL := 100 + STARS
const RARITY := 4
const SLOTS: Array[String] = ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]

const FORGE_CORES := {"weapon": 20, "armor": 10, "helm": 10, "boots": 10, "wings": 30}
const FORGE_CHANCE := 0.3
const FORGE_PLUS := 15

const CORE_CHANCE := 0.01
const RING_CHANCE := 0.01
const AMULET_CHANCE := 0.01

const COLOR := Color("ff5c7a")

const MARGIN := 1.15

const CRIT_PLUS := 0.04
const PRICE := 4000000

const DROP_SLOTS: Array[String] = ["ring", "amulet"]

const THEMES := {"warrior": "ราชันเพลิงโลกันตร์", "muaythai": "พยัคฆ์เพลิงกัลป์", "priest": "พรหมรังสี", "gunslinger": "อสนีบาตพิฆาต",
	"archer": "ครุฑมรกต", "summoner": "นาคราชสมุทร", "lunar": "จันทรเทวี", "lancer": "วชิรอินทรา", "mage": "มหาเวทอนันต์",
	"assassin": "มัจจุราชเงา", "bard": "คนธรรพ์ทิพย์", "defender": "จตุโลกบาล", "darklord": "พญายมราช", "mechanic": "วิษณุกรรม", "parasol": "มณีเมขลา"}
const ENGLISH := {"warrior": "Infernal Sovereign", "muaythai": "Kalpa-Flame Tiger", "priest": "Brahma's Radiance", "gunslinger": "Slaying Thunderbolt",
	"archer": "Emerald Garuda", "summoner": "Ocean Naga King", "lunar": "Moon Goddess", "lancer": "Indra's Vajra", "mage": "Infinite Arcana",
	"assassin": "Shadow Reaper", "bard": "Celestial Gandharva", "defender": "Guardian of the Four Quarters", "darklord": "Lord Yama", "mechanic": "Vishvakarman", "parasol": "Manimekhala"}

const CLASS_COLOR := {
	"warrior": Color("ff1f3d"),
	"muaythai": Color("ff8412"),
	"priest": Color("ffd93d"),
	"gunslinger": Color("ecff24"),
	"archer": Color("12ab2a"),
	"summoner": Color("128f80"),
	"lunar": Color("55c8ff"),
	"lancer": Color("2a62e8"),
	"mage": Color("8a35f0"),
	"assassin": Color("c41b8a"),
	"bard": Color("ff9fdc"),
	"defender": Color("eef3fb"),
	"darklord": Color("1a1420"),
	"mechanic": Color("8a5528"),
	"parasol": Color("ff7f6e"),
}

const CLASS_GLOW := {"darklord": Color("b0122a"), "defender": Color("9fd0ff"), "mechanic": Color("ffb43c"), "gunslinger": Color("f8ffb4"), "parasol": Color("ffd4c0")}


static func _class(cls: Variant) -> String:
	var id := String(cls)
	return id if CLASS_COLOR.has(id) else "warrior"


static func color_of(cls: Variant) -> Color:
	return CLASS_COLOR[_class(cls)]


static func glow_of(cls: Variant) -> Color:
	var id := _class(cls)
	return CLASS_GLOW.get(id, (CLASS_COLOR[id] as Color).lightened(0.35))


static func is_item(item: Variant) -> bool:
	return item is Dictionary and int((item as Dictionary).get(KEY, 0)) > 0


static func is_wings(item: Variant) -> bool:
	return is_item(item) and String((item as Dictionary).get("slot", "")) == "wings"


static func is_weapon(item: Variant) -> bool:
	return is_item(item) and String((item as Dictionary).get("slot", "")) == "weapon"


static func item_class(item: Dictionary) -> String:
	return _class(item.get("class", "warrior"))


static func base_of(cls: String, slot: String) -> String:
	return SetGearData.weapon_kind(cls) if slot == "weapon" else slot


static func look_id(cls: String, slot: String) -> String:
	return "chatur_%s_%s" % [base_of(_class(cls), slot), _class(cls)]


static func look_of(item: Dictionary) -> String:
	return look_id(item_class(item), String(item.get("slot", "weapon")))

static var _stats_cache := {}


static func set_label(cls: String) -> String:
	return "ชุด" + TAG + String(THEMES[_class(cls)])


static func set_id(cls: String) -> String:
	return "%s_%s_%d" % [KEY, _class(cls), STARS]


static func item_name(cls: String, slot: String) -> String:
	var id := _class(cls)
	var theme := TAG + String(THEMES[id])
	match slot:
		"weapon":
			return String(DivineGearData.PREFIXES.get(id, "อาวุธ")) + theme
		"wings":
			if id == "darklord":
				return "ผ้าคลุม" + theme
			if id == "muaythai":
				return "ผ้าคลุมนักมวย" + theme
	return String(Star500Gear.PIECE_PREFIX.get(slot, "")) + theme


static func icon_ids() -> Array[String]:
	var out: Array[String] = []
	for cls in StarGearData.CLASSES:
		for slot in SLOTS:
			out.append(look_id(cls, slot))
	return out


static func source(cls: String, slot: String) -> Dictionary:
	return Star500Gear.item(_class(cls), slot)


static func plus_scale(key: String, plus: int) -> float:
	return 1.0 + (CRIT_PLUS if key == "crit" else HeroStats.PLUS_BONUS) * float(plus)


static func stats_for(cls: String, slot: String) -> Dictionary:
	var id := _class(cls)
	var key_id := id + "/" + slot
	if not _stats_cache.has(key_id):
		var stats := {}
		var below := Star500Gear.stats_for(id, slot)
		var plus := 0 if EnhanceFx.FIXED_SLOTS.has(slot) else FORGE_PLUS
		for key in below:
			var value := float(below[key]) * plus_scale(String(key), plus) * MARGIN
			stats[key] = ceilf(value * 1000.0 - 0.0001) / 1000.0 if key == "crit" else int(ceil(value - 0.0001))
		_stats_cache[key_id] = stats
	return (_stats_cache[key_id] as Dictionary).duplicate()


static func item(cls: String, slot: String) -> Dictionary:
	if not THEMES.has(cls) or not SLOTS.has(slot):
		return {}
	var result := {
		"kind": "equip", "uid": ItemData.make_uid(), "slot": slot, "base": base_of(cls, slot) if slot != "wings" else "wings",
		"plus": 0, "set": "",
		"name": item_name(cls, slot), "rarity": RARITY, "level": LEVEL, "class": cls, KEY: 1,
		"stats": stats_for(cls, slot), "price": PRICE,
	}
	if slot == "wings":
		result["wing"] = cls
	return result


static func _number(value: Variant, want: float) -> bool:
	return (value is int or value is float) and float(value) == want


static func valid(item: Dictionary) -> bool:
	if not _number(item.get(KEY), 1.0) or item.get("kind") != "equip":
		return false
	var cls: Variant = item.get("class")
	if not cls is String or not THEMES.has(cls):
		return false
	for key in ["star_tier", "star_class", "collection", "set_gear", DragonGearData.KEY, Star350Gear.KEY, Star500Gear.KEY, "legend_week", "legend_guild"]:
		if item.has(key):
			return false
	if not _number(item.get("level"), float(LEVEL)) or not _number(item.get("rarity"), float(RARITY)):
		return false
	var slot := String(item.get("slot", ""))
	if not SLOTS.has(slot):
		return false
	if slot == "wings":
		if String(item.get("base", "")) != "wings" or item.get("wing") != cls:
			return false
	elif String(item.get("base", "")) != base_of(cls, slot):
		return false
	var plus: Variant = item.get("plus", 0)
	if not (plus is int or plus is float) or float(plus) < 0.0 or float(plus) > float(ItemData.MAX_PLUS):
		return false
	if EnhanceFx.FIXED_SLOTS.has(slot) and float(plus) != 0.0:
		return false
	var stats: Variant = item.get("stats", {})
	if not stats is Dictionary:
		return false
	var table := stats_for(cls, slot)
	for key in stats:
		var value: Variant = stats[key]
		if not table.has(key) or not (value is int or value is float):
			return false
		if float(value) < 0.0 or float(value) > float(table[key]) * 1.5 + 0.0005:
			return false
	return true


static func worn_count(equip: Variant, cls: String) -> int:
	if not equip is Dictionary:
		return 0
	var n := 0
	for slot in equip:
		var piece: Variant = equip[slot]
		if is_item(piece) and item_class(piece) == cls:
			n += 1
	return n


static func bonus(count: int) -> Dictionary:
	return SetBonus.shares(KEY, count)


static func bonus_text(cls := "") -> String:
	return SetBonus.summary(KEY, cls)


static func detail_lines(item: Dictionary) -> Array[String]:
	var cls := item_class(item)
	var slot := String(item.get("slot", ""))
	var how := ""
	if DROP_SLOTS.has(slot):
		how = "ดรอปที่%s (%s ต่อตัว) หรือลุ้นจากบอสโลก%s · หลอมไม่ได้ · ตีบวกไม่ได้" % [ZONE_TITLE, _pct(RING_CHANCE if slot == "ring" else AMULET_CHANCE), FoxShrineData.BOSS_NAME]
	else:
		how = "หลอมที่ช่างตีเหล็กจาก%s +%d ช่องเดียวกัน + %s %d (โอกาส %s) · ตีบวกได้ถึง +%d" % [
			Star500Gear.set_label(cls), FORGE_PLUS, CORE_NAME, int(FORGE_CORES.get(slot, 0)), _pct(FORGE_CHANCE), ItemData.MAX_PLUS]
	return ["%s (%s) · อุปกรณ์ %d ดาว ขั้นเหนือ%s · สวมใส่ได้ที่ ดาว %d" % [set_label(cls), String(ENGLISH.get(cls, "")), STARS, Star500Gear.set_label(cls), STARS], how]


static func _pct(share: float) -> String:
	var v := share * 100.0
	return "%d%%" % int(round(v)) if is_equal_approx(v, round(v)) else "%.1f%%" % v


static func core_item(count := 1) -> Dictionary:
	return ItemData.jewel(CORE, count)


static func kill_drops(cls: StringName, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	var own := StringName(_class(cls))
	# (No box or candy raises these; the festival's drop x3 does.)
	var fest := WorldEvents.drop_multiplier(WorldPresence.clock())
	if rng.randf() < CORE_CHANCE * fest:
		out.append(core_item(1))
	if rng.randf() < RING_CHANCE * fest:
		out.append(item(String(ItemData.drop_class(own, rng)), "ring"))
	if rng.randf() < AMULET_CHANCE * fest:
		out.append(item(String(ItemData.drop_class(own, rng)), "amulet"))
	return out


static func core_help(id: String) -> String:
	if id != CORE:
		return ""
	return "วัตถุดิบหลอม%s ที่ช่างตีเหล็ก ปุ่ม \"ผสมชุดเซต\" ในกระเป๋า: ใช้ชิ้น%s ★%d ของอาชีพตัวเองที่ตีบวกถึง +%d ช่องเดียวกัน · เกราะ/หมวก/รองเท้า %d แก่น · อาวุธ %d แก่น · ปีก %d แก่น · โอกาส %s (พลาดแล้วแก่นหาย ชิ้นเดิมยังอยู่ · สำเร็จแล้วเริ่ม +0) · ดรอปที่%s %s ต่อตัว หรือบอสโลก%s (ดาว %d ขึ้นไปได้ %d แก่นแน่นอน)" % [
		"ชุด" + TAG, "ชุด" + Star500Gear.TAG, Star500Gear.STARS, FORGE_PLUS, int(FORGE_CORES.armor), int(FORGE_CORES.weapon), int(FORGE_CORES.wings), _pct(FORGE_CHANCE), ZONE_TITLE, _pct(CORE_CHANCE), FoxShrineData.BOSS_NAME, STARS, FoxLoot.CORES]


static func can_forge_slot(slot: String) -> bool:
	return FORGE_CORES.has(slot)


static func forge_cost(slot: String) -> int:
	return int(FORGE_CORES.get(slot, 0))


static func cost_text(slot: String) -> String:
	return "%s %d" % [CORE_NAME, forge_cost(slot)]


static func source_problem(item: Variant, cls: String) -> String:
	if not item is Dictionary or String((item as Dictionary).get("kind", "")) != "equip":
		return "เลือกชิ้น%s ★%d ของอาชีพตัวเองที่ตีบวก +%d" % ["ชุด" + Star500Gear.TAG, Star500Gear.STARS, FORGE_PLUS]
	var piece: Dictionary = item
	if is_item(piece):
		return "ชิ้นนี้เป็น%sอยู่แล้ว" % ("ชุด" + TAG)
	var slot := String(piece.get("slot", ""))
	if DROP_SLOTS.has(slot):
		return "แหวนและสร้อย%sหลอมไม่ได้ ดรอปที่%sกับบอสโลก%s" % [TAG, ZONE_TITLE, FoxShrineData.BOSS_NAME]
	if not Star500Gear.is_item(piece) or not can_forge_slot(slot):
		return "หลอมได้เฉพาะจากชิ้น%s ★%d (อาวุธ เกราะ หมวก รองเท้า ปีก)" % ["ชุด" + Star500Gear.TAG, Star500Gear.STARS]
	if not THEMES.has(cls) or String(piece.get("class", "")) != cls:
		return "ใช้ได้เฉพาะ%sของอาชีพตัวเอง" % ("ชุด" + Star500Gear.TAG)
	if int(piece.get("plus", 0)) != FORGE_PLUS:
		return "ต้องตีบวกชิ้นนี้ให้ถึง +%d ก่อน (ตอนนี้ +%d)" % [FORGE_PLUS, int(piece.get("plus", 0))]
	return ""


static func can_forge(item: Variant, cls: String) -> bool:
	return source_problem(item, cls) == ""


static func forged(old: Dictionary) -> Dictionary:
	var piece := item(String(old.get("class", "")), String(old.get("slot", "")))
	if piece.is_empty() or not can_forge_slot(String(old.get("slot", ""))):
		return {}
	piece["plus"] = 0
	if old.has("uid"):
		piece["uid"] = old.uid
	if ItemData.is_locked(old):
		piece[ItemData.LOCK_KEY] = true
	return piece


static func forge_choices(slot: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not Game.has_profile or not can_forge_slot(slot):
		return out
	var cls := String(Game.profile.get("class", ""))
	for piece in Game.profile["inv"]:
		if Star500Gear.is_item(piece) and String(piece.get("slot", "")) == slot and String(piece.get("class", "")) == cls:
			out.append({"where": "bag", "item": piece})
	out.sort_custom(func(a, b): return int(a.item.get("plus", 0)) > int(b.item.get("plus", 0)))
	var worn: Variant = Game.profile["equip"].get(slot)
	if Star500Gear.is_item(worn) and String(worn.get("class", "")) == cls:
		out.append({"where": "equip", "item": worn})
	return out


static func forge_pick(slot: String) -> Dictionary:
	var choices := forge_choices(slot)
	for c in choices:
		if int(c.item.get("plus", 0)) == FORGE_PLUS:
			return c
	return choices[0] if not choices.is_empty() else {}


static func forge_problem(item: Variant, allow_worn := false) -> String:
	if not Game.has_profile:
		return "ยังไม่มีตัวละคร"
	var problem := source_problem(item, String(Game.profile.get("class", "")))
	if problem != "":
		return problem
	var where := Game._gear_up_where(item)
	if where == "":
		return "ใช้ชิ้นที่อยู่ในกระเป๋าหรือที่สวมอยู่ (นำออกจากคลังก่อน)"
	if where == "equip" and not allow_worn:
		return Game.GEAR_UP_WORN_CONFIRM
	var need := forge_cost(String((item as Dictionary).get("slot", "")))
	if Game.jewel_count(CORE) < need:
		return "%sไม่พอ (ต้องใช้ %d มี %d)" % [CORE_NAME, need, Game.jewel_count(CORE)]
	return ""


static func forge(item: Dictionary, roll := -1.0, allow_worn := false) -> String:
	var problem := forge_problem(item, allow_worn)
	if problem != "":
		return problem
	Game._spend_jewels(CORE, forge_cost(String(item.get("slot", ""))))
	if roll < 0.0:
		roll = Game.rng.randf()
	if roll >= FORGE_CHANCE:
		Game.inventory_changed.emit()
		Game.mark_dirty()
		return "fail"
	var piece := forged(item)
	item.clear()
	item.merge(piece)
	Game.clamp_vitals()
	Game.check_achievements()
	Game.inventory_changed.emit()
	Game.profile_changed.emit()
	Game.mark_dirty()
	return "ok"


static func catalogue() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cls in StarGearData.CLASSES:
		for slot in SLOTS:
			out.append(item(cls, slot))
	return out
