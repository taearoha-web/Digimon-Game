class_name MapLoot
extends RefCounted
## What a map is hunted for (MapPlan.feature), as drops: `extra` gives a kill's finds ON TOP
## of its old ones (Zone._feature_drop, on dice of its own), `rows` tells everything a map
## drops (the map card, the chat) from the same constants the kill path rolls.
##
## The features start at MapPlan.OPEN_UNIX; before it `extra` is empty and `rows` tells the
## old table. Every extra roll takes the same boosts as the old roll beside it (the drop
## luck, a Santa box, a candy, the festivals), each once.

const BOOK := "book"
const GEAR := "gear"
const WING := "wing100"
## The rows told last: what every map has plenty of.
const POTIONS := ["potion", "hp_god", "mp_xxl", "candy", "halloween"]


# --- The extra finds of a kill ---------------------------------------------------------

## What the feature of map [param zone] adds to one kill of a level-[param level] monster
## at [param t], for a hero of class [param class_id]; [] before MapPlan.open(t) and on a map
## whose own table is its feature. [param is_boss]: the field's own boss.
static func extra(zone: StringName, level: int, class_id, is_boss: bool, elite: bool, fortune: float, rng: RandomNumberGenerator, t: float) -> Array:
	var out: Array = []
	var f := MapPlan.feature(zone)
	if f.is_empty() or not MapPlan.open(t):
		return out
	var cls := StringName(class_id)
	var luck := 1.0 + maxf(fortune, 0.0)
	match String(f.kind):
		"slot":
			# The boss's is one more sure piece, rolled like its others (Zone._drop_loot).
			if is_boss:
				for c in SantaBox.copies(rng):
					out.append(_piece(f, level, cls, 0.3, rng))
			elif rng.randf() < SantaBox.gear(float(f.chance) * luck):
				out.append(_piece(f, level, cls, 0.0, rng))
		"book":
			var book := SkillBook.drop_for(level, is_boss, rng, (float(f.times) - 1.0) * luck * WorldEvents.drop_multiplier(t))
			if not book.is_empty():
				out.append(book)
		"wing":
			if rng.randf() < SantaBox.gear(float(f.chance) * luck):
				out.append(ItemData.wings(rng, String(ItemData.drop_class(cls, rng))))
		"double":
			# The map's own functions once more: a boss's sure scales come twice as well.
			var data := ZoneData.get_zone(zone)
			var what: Array = f.what
			if what.has("divine"):
				out.append_array(DivineGearData.drops(ItemData.drop_class(cls, rng), is_boss, elite, rng))
			if what.has("scale"):
				var scales := EndgameFields.scale_count(is_boss, elite, fortune, rng)
				if scales > 0:
					out.append(ItemData.jewel(EndgameFields.SCALE, scales))
			if what.has("jewel"):
				out.append_array(Zone.jewel_drops({"jewel_drop": data.get("jewel_drop", ItemData.JEWEL_DROP)}, fortune, WorldEvents.jewel_multiplier(t), rng))
			if what.has("core") and Zone.set_core_roll(data, fortune, rng):
				out.append(ItemData.jewel(EndgameFields.SET_CORE))
	return out


static func _piece(f: Dictionary, level: int, cls: StringName, boost: float, rng: RandomNumberGenerator) -> Dictionary:
	return ItemData.generate(level, ItemData.drop_class(cls, rng), rng, maxi(int(f.rarity), ItemData.roll_rarity(rng, boost)), String(f.slot))


## The line of a rare extra find, as the same find of the old table has ("" for the rest).
static func line(item: Dictionary, is_boss: bool) -> String:
	if SkillBook.is_item(item):
		return "%sตกแล้ว!" % ItemData.name_of(item)
	if String(item.get("slot", "")) == "wings":
		return "ปีกเทพตกจากบอส!" if is_boss else "ปีกเทพตกจากมอนสเตอร์!"
	if DivineGearData.is_item(item):
		var tag := ItemData.class_tag(item, String(Game.class_id()))
		return "ชุดประจำอาชีพ 200 ดาวตกแล้ว! (ใช้ +10 ผสมชุดเซต 250 ดาว)%s" % (" (%s)" % tag if tag != "" else "")
	if String(item.get("kind", "")) == "jewel":
		match String(item.get("id", "")):
			EndgameFields.SCALE:
				return "%sตกแล้ว! ใช้ผสมแหวน/สร้อยชุดเซต 250 ดาวที่ช่างตีเหล็ก" % ItemData.name_of(item)
			EndgameFields.SET_CORE:
				return "%sตกแล้ว! วัตถุดิบหายากสำหรับผสมชุดเซตที่ช่างตีเหล็ก" % ItemData.name_of(item)
	return ""


# --- What drops here -------------------------------------------------------------------

## Everything map [param zone] drops at [param t], the finds it is hunted for first, potions last:
## [{"name", "chance", "boss", "featured", "id"}].
## "chance": how many an ordinary monster drops a kill, all its rolls together (0.06 = 6%),
## with the world's events of that moment (the weekend jewels, a festival) and without the
## hero's own luck (a candy, a Santa box, a potion). "boss": what the field's boss surely
## gives, "" when nothing is sure. "featured": what the map is hunted for. "id": a jewel's or
## potion's item id, or the kind of thing ("gear", "book", "wing100", "slot", "star_gear" ...).
## "อุปกรณ์ทุกช่อง" counts the featured slot's pieces too.
static func rows(zone: StringName, t: float) -> Array:
	var out: Array = []
	if not MapPlan.has(zone):
		return out
	var data := ZoneData.get_zone(zone)
	var f: Dictionary = MapPlan.feature(zone) if MapPlan.open(t) else {}
	if bool(data.get("underworld_loot", false)):
		_underworld(out, t)
	else:
		if bool(data.get("endgame_loot", false)):
			_endgame(out, f, true, t)
		elif bool(data.get("heaven_loot", false)):
			_heaven(out, t)
		elif bool(data.get("sky_isle_loot", false)):
			_isle(out, t)
		elif StarProgression.is_region(zone):
			_star(out, data, t)
		else:
			_field(out, data, f, t)
		_common(out, zone, data, f, t)
	_events(out, data, t)
	var first := out.filter(func(r): return r.featured)
	first.append_array(out.filter(func(r): return not r.featured and not POTIONS.has(r.id)))
	first.append_array(out.filter(func(r): return not r.featured and POTIONS.has(r.id)))
	return first


## The map's best finds in one short line, with their chance a kill now.
static func text(zone: StringName) -> String:
	var parts: PackedStringArray = []
	for r in rows(zone, WorldPresence.clock()):
		parts.append("%s %s%%" % [r.name, ChatFacts.pct(float(r.chance))])
		if parts.size() >= 3:
			break
	return " · ".join(parts)


## "วิหารบัวดารา (โอกาส x2) และห้วงสมุทรอสูร": where a find of both ★200-300 fields drops,
## [param what] as in MapPlan's "double" ("divine", "scale", "jewel", "core").
static func fields_text(what: String) -> String:
	var parts: PackedStringArray = []
	for id in EndgameFields.ZONES:
		parts.append(String(ZoneData.get_zone(id).name) + (" (โอกาส x2) " if doubled(id, what, WorldPresence.clock()) else ""))
	return "และ".join(parts).strip_edges()


## Whether map [param zone] rolls the named find [param what] twice at [param t].
static func doubled(zone: StringName, what: String, t: float) -> bool:
	return MapPlan.open(t) and (MapPlan.feature(zone).get("what", []) as Array).has(what)


## Lotus Scales the boss of map [param zone] surely gives at [param t].
static func boss_scales(zone: StringName, t: float) -> int:
	return EndgameFields.SCALE_BOSS * (2 if doubled(zone, "scale", t) else 1)


## "4 หรือ 2": the same for both ★200-300 fields, in their order ("2" when they are alike).
static func boss_scales_text() -> String:
	var parts: PackedStringArray = []
	for id in EndgameFields.ZONES:
		var n := str(boss_scales(id, WorldPresence.clock()))
		if not parts.has(n):
			parts.append(n)
	return " หรือ ".join(parts)


static func _add(out: Array, id: String, name: String, chance: float, boss := "", featured := false) -> void:
	if chance > 0.0 or boss != "":
		# (ยมโลก's diamonds reach past a sure drop on a jewel weekend.)
		out.append({"name": name, "chance": minf(chance, 1.0), "boss": boss, "featured": featured, "id": id})


static func _sure(n: int) -> String:
	return "%d ชิ้นแน่นอน" % n if n > 0 else ""


static func _jewel_name(id: String) -> String:
	return String(ItemData.JEWELS[id].name)


## A chance under the festival of `t` (SantaBox.gear / jewel without the hero's own boosts).
static func _at(chance: float, t: float) -> float:
	return SantaBox.scaled(chance, WorldEvents.drop_multiplier(t))


## Maps 1-11: gear, potions, wings and the void's shards (Zone._drop_loot).
static func _field(out: Array, data: Dictionary, f: Dictionary, t: float) -> void:
	var loot: Dictionary = data.get("loot", {})
	var kind := String(f.get("kind", ""))
	var gear := _at(float(loot.get("gear", Zone.DROP_RATE_GEAR)), t)
	var boss_n := int(loot.get("boss_items", 3))
	var plus := 0.0
	if kind == "slot":
		plus = _at(float(f.chance), t)
		var slot := String(f.slot)
		var r := int(f.rarity)
		# The old table's pieces of that slot and grade, and the boss's sure ones.
		var share := ItemData.SLOT_WEIGHTS[ItemData.SLOTS.find(slot)] / 100.0 * ItemData.RARITY_ODDS[r]
		var sure := 1
		for i in boss_n:
			if r <= 1 and BossLootData.slot_for(StringName(data.boss.monster), i) == slot:
				sure += 1
		_add(out, "slot", "%sระดับ%sขึ้นไป" % [ItemData.SLOT_NAMES[slot], ItemData.RARITY_NAMES[r]], gear * share + plus, _sure(sure), true)
		boss_n += 1
	var wing := _at(float(loot.get("wing", 0.0)), t) + (_at(float(f.chance), t) if kind == "wing" else 0.0)
	_add(out, WING, "ปีก Lv.%d" % ItemData.WING_DROP_LEVEL, wing, "", kind == "wing")
	_add(out, GEAR, "อุปกรณ์ทุกช่อง", gear + plus, _sure(boss_n))
	if loot.has("shard"):
		var most := int(loot.get("boss_shards", 0))
		_add(out, "shard", "ผลึกห้วงวิบัติ", _at(float(loot.shard), t), "%d–%d ชิ้นแน่นอน" % [most / 2, most] if most > 0 else "")
	_add(out, "potion", "ยา HP/MP", _at(float(loot.get("potion", Zone.DROP_RATE_POTION)), t), "5 ขวดแน่นอน")


## The four ★ regions (Zone._star_loot).
static func _star(out: Array, data: Dictionary, t: float) -> void:
	_add(out, "star_gear", "อุปกรณ์ดาว %d" % int(data.gear_star), _at(Zone.STAR_GEAR_NORMAL, t), _sure(Zone.STAR_BOSS_PIECES), true)
	_add(out, WING, "ปีก Lv.%d" % ItemData.WING_DROP_LEVEL, _at(Zone.STAR_WING_DROP, t))
	_add(out, "potion", "ยา HP/MP", _at(Zone.STAR_POTION, t), "3 ขวดแน่นอน")


## The ★200-300 table (EndgameFields.kill_drops; the isle's poseidon_drops has no wings).
static func _endgame(out: Array, f: Dictionary, wings: bool, t: float) -> void:
	var what: Array = f.get("what", [])
	var divine := 2 if what.has("divine") else 1
	var scale := 2 if what.has("scale") else 1
	_add(out, "divine", "ชุดประจำอาชีพ %d ดาว" % DivineGearData.STARS, _at(DivineGearData.DROP_NORMAL, t) * divine, "", divine > 1)
	_add(out, EndgameFields.SCALE, _jewel_name(EndgameFields.SCALE), _at(EndgameFields.SCALE_NORMAL, t) * scale, _sure(EndgameFields.SCALE_BOSS * scale), scale > 1)
	_add(out, "jewelry", "แหวน/สร้อยดาว 200", _at(EndgameFields.JEWELRY_NORMAL, t), _sure(1))
	if wings:
		_add(out, WING, "ปีก Lv.%d" % ItemData.WING_DROP_LEVEL, _at(EndgameFields.WING_NORMAL, t))
	_potions(out, EndgameFields.POTION_NORMAL, EndgameFields.POTION_BOSS, EndgameFields.MANA_NORMAL, EndgameFields.MANA_BOSS, t)


## The 20,000 HP potion, and the mana one rolled when that one fails.
static func _potions(out: Array, hp: float, hp_boss: int, mp: float, mp_boss: int, t: float) -> void:
	var c := _at(hp, t)
	_add(out, "hp_god", String(ItemData.POTIONS.hp_god.name), c, "%d ขวดแน่นอน" % hp_boss)
	_add(out, "mp_xxl", String(ItemData.POTIONS.mp_xxl.name), (1.0 - c) * _at(mp, t), "%d ขวดแน่นอน" % mp_boss)


## เกาะลอยฟ้าเทพมังกร (SkyIsleLoot.kill_drops).
static func _isle(out: Array, t: float) -> void:
	_add(out, "dragon_weapon", "อาวุธ" + DragonGearData.TAG, _at(SkyIsleLoot.WEAPON_DROP, t), "", true)
	_add(out, "dragon_wings", "ปีก%s %d ดาว" % [DragonGearData.TAG, DragonGearData.STARS], _at(SkyIsleLoot.WING_DROP, t), "", true)
	_add(out, "star350", "ชุด%s %d ดาว" % [Star350Gear.TAG, Star350Gear.STARS], _at(Star350Gear.DROP_NORMAL, t), "", true)
	_add(out, SkyIsleLoot.EGG, _jewel_name(SkyIsleLoot.EGG), _at(SkyIsleLoot.EGG_DROP, t))
	_add(out, SkyIsleLoot.CHEST, _jewel_name(SkyIsleLoot.CHEST), _at(SkyIsleLoot.CHEST_NORMAL, t), _sure(SkyIsleLoot.CHEST_BOSS))
	_add(out, SkyIsleLoot.FRAGMENT, _jewel_name(SkyIsleLoot.FRAGMENT), _at(SkyIsleLoot.FRAGMENT_DROP, t), _sure(SkyIsleLoot.BOSS_FRAGMENTS))
	_endgame(out, {}, false, t)


## ดินแดนเทวาลัย (HeavenRealmData.kill_drops): a ★500 piece, else its แก่นเทวาลัย.
static func _heaven(out: Array, t: float) -> void:
	if HeavenRealmData.star500_ready():
		var piece := _at(Star500Gear.PIECE_CHANCE, t)
		_add(out, "star500", "อุปกรณ์ดาว %d" % Star500Gear.STARS, piece, "", true)
		_add(out, Star500Gear.CORE, _jewel_name(Star500Gear.CORE), (1.0 - piece) * _at(Star500Gear.CORE_CHANCE, t), "", true)
	_add(out, EndgameFields.SCALE, _jewel_name(EndgameFields.SCALE), _at(HeavenRealmData.SCALE_NORMAL, t), _sure(HeavenRealmData.SCALE_BOSS))
	_add(out, WING, "ปีก Lv.%d" % ItemData.WING_DROP_LEVEL, _at(HeavenRealmData.WING_NORMAL, t))
	_potions(out, HeavenRealmData.POTION_NORMAL, HeavenRealmData.POTION_BOSS, HeavenRealmData.MANA_NORMAL, HeavenRealmData.MANA_BOSS, t)


## ยมโลก (UnderworldData.kill_drops): its own diamonds, จตุรเทพ and the steed's horn; no
## box or candy raises those, the festival does.
static func _underworld(out: Array, t: float) -> void:
	var fest := WorldEvents.drop_multiplier(t)
	if UnderworldData.chatur_ready():
		_add(out, ChaturGear.CORE, _jewel_name(ChaturGear.CORE), ChaturGear.CORE_CHANCE * fest, _sure(UnderworldData.BOSS_CORES), true)
		_add(out, "chatur_ring", "แหวน" + ChaturGear.TAG, ChaturGear.RING_CHANCE * fest, "", true)
		_add(out, "chatur_amulet", "สร้อย" + ChaturGear.TAG, ChaturGear.AMULET_CHANCE * fest, "", true)
	var horn := MountData.mat_of("dark_steed")
	_add(out, horn, _jewel_name(horn), MountData.DROP * fest, "", true)
	_add(out, "star500", "ชุดดาว %d" % Star500Gear.STARS, _at(UnderworldData.STAR500_DROP, t))
	for id in UnderworldData.DIAMOND_DROP:
		_add(out, id, _jewel_name(id), _at(float(UnderworldData.DIAMOND_DROP[id]) * WorldEvents.jewel_multiplier(t), t), _sure(int(UnderworldData.BOSS_DIAMONDS[id])))


## What every hunting field but ยมโลก drops: the forge jewels and the set core
## (Zone.jewel_drops), the books (Zone._book_drop), the mounts' materials and the feather.
static func _common(out: Array, zone: StringName, data: Dictionary, f: Dictionary, t: float) -> void:
	var what: Array = f.get("what", [])
	var times := 2 if what.has("core") else 1
	var core := float(data.get("set_core_drop", 0.0))
	_add(out, EndgameFields.SET_CORE, _jewel_name(EndgameFields.SET_CORE), _at(core * WorldEvents.core_multiplier(t), t) * times,
		_sure(HeavenRealmData.SET_CORE_BOSS) if bool(data.get("heaven_loot", false)) else "", times > 1)
	times = 2 if what.has("jewel") else 1
	var rates: Dictionary = data.get("jewel_drop", ItemData.JEWEL_DROP)
	for id in rates:
		_add(out, String(id), _jewel_name(String(id)), _at(float(rates[id]) * WorldEvents.jewel_multiplier(t), t) * times, "", times > 1)
	var books := float(f.get("times", 1.0))
	_add(out, BOOK, "หนังสือสกิล", SkillBook.DROP_CHANCE * WorldEvents.drop_multiplier(t) * books * _book_share(zone, data), "", books > 1.0)
	_add(out, "feather", _jewel_name("feather"), _at(ItemData.feather_chance(int(data.get("star", 0))), t))
	for id in MountData.ORDER:
		var mat := MountData.mat_of(id)
		_add(out, mat, _jewel_name(mat), _at(float(MountData.info(id).drop), t))


static var _shares := {}

## The share of a field's monsters that have a book to drop: none is written for the levels of
## the last ★ fields (SkillBook.drops_at).
static func _book_share(zone: StringName, data: Dictionary) -> float:
	if not _shares.has(zone):
		var has := {}
		var all := 0.0
		var some := 0.0
		for camp in data.camps:
			var low := int(camp.levels[0])
			var high := int(camp.levels[1])
			for level in range(low, high + 1):
				if not has.has(level):
					has[level] = SkillBook.drops_at(level)
				var w := float(camp.count) / float(high - low + 1)
				all += w
				some += w if has[level] else 0.0
		_shares[zone] = some / all if all > 0.0 else 0.0
	return float(_shares[zone])


## The events' finds: a candy always, the festivals' and the week's in their time.
static func _events(out: Array, data: Dictionary, t: float) -> void:
	_add(out, Candy.ID, String(ItemData.POTIONS[Candy.ID].name), _at(Candy.DROP_CHANCE, t))
	if WorldEvents.halloween_on(t):
		_add(out, "halloween", String(ItemData.POTIONS.halloween.name), _at(WorldEvents.HALLOWEEN_DROP, t))
	if Christmas.on(t):
		_add(out, Christmas.GIFT, _jewel_name(Christmas.GIFT), Christmas.gift_chance(t), "%d กล่องแน่นอน" % Christmas.GIFT_BOSS)
	if WeeklyCollect.on(t):
		var sum := 0.0
		for k in WeeklyCollect.PIECES:
			sum += _at(WeeklyCollect.chance(k, data), t)
		_add(out, "weekly", "ของสะสมประจำสัปดาห์", sum)
