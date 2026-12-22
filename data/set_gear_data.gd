class_name SetGearData
extends RefCounted
## The 250-star class sets (ชุดเซต). They never drop: the blacksmith forges each
## piece from one set core (ItemData.JEWELS "set_core", the one material for every
## piece of every class) and jewels, at CRAFT_CHANCE (Game.craft_set_piece).
## Six pieces per class: the class weapon, armour, helm, boots, ring and amulet.
##
## The recipe (recipe(), the one place it is written down) also takes the class's
## sanctuary gear, so the divine set (ชุดประจำอาชีพ) stays worth hunting: the
## weapon, armour, helm and boots each use up the divine piece of the same class
## and slot at +DIVINE_PLUS or more; the ring and amulet use up SCALES Lotus Scales
## (ItemData.JEWELS "lotus_scale") or, instead, the class's divine ring / amulet (at any
## +: the forge never raises jewellery, EnhanceFx.FIXED_SLOTS). Both drop in the
## two 200-300 star fields (EndgameFields). A failed try loses the core and the
## jewels but keeps the divine piece / the scales. The set piece comes out at +0
## (its +0 already beats the divine piece at +10).
##
## Stats are fixed (no roll): every stat of a +0 piece is the best piece any other
## source can give in that slot at +10 (HeroStats.PLUS_BONUS, crit +4% a step),
## times MARGIN. The best pieces are the class's divine piece at its top roll
## (weapon, armour, helm, boots) and the mythic 200-star piece at its top roll
## (every slot), stat by stat (top_stats). (The divine ring and amulet, which no forge
## raises, sit 10% over that 200-star piece at +0, far under the set's +10 x MARGIN.)
##
## A piece is { kind:"equip", slot, base, set_gear:<class>, class:<class>, level:350,
## rarity:4, plus, stats, name, price, set:"" }: it carries no
## star_tier, so the 50-200 star collections, their set bonus and their checks
## never count it. Its 2/4/6 piece bonus is SetBonus's ★250 row (HeroStats.set_gear_bonus).

const STARS := 250
## Gear above Lv.100 needs a star per level (Game.equip_problem): 100 + 250.
const LEVEL := 100 + STARS
const SLOTS: Array[String] = ["weapon", "armor", "helm", "boots", "ring", "amulet"]
const RARITY := 4
## Every stat of a +0 set piece over the best other piece at +10.
const MARGIN := 1.15
## What one +1 adds at the forge (HeroStats.gear_bonus): +5% a step, crit +4%.
const PLUS_REF := 10
## Core and jewels of one piece (spent on every try, success or not).
const CRAFT_COST := {"set_core": 1, "purple": 20, "pink": 20, "chaos": 20}
const CRAFT_CHANCE := 0.5
const CORE := "set_core"
## The divine piece a weapon / armour / helm / boots takes: same class and slot, +10 up
## (a divine ring / amulet goes in at any +: divine_plus_for).
const DIVINE_PLUS := 10
## Lotus Scales a ring / amulet takes (or the divine ring / amulet instead).
const SCALE := "lotus_scale"
const SCALES := 5
const PRICE := 600000

const THEMES := {"warrior": "ราชันอัคนี", "archer": "พายุมรกต", "lancer": "มังกรอัสนี", "mage": "ดาราจักรอนันต์", "priest": "อรุณศักดิ์สิทธิ์",
	"summoner": "ภูตจันทร์เงา", "defender": "ปราการธารน้ำแข็ง", "assassin": "เงาโลหิต", "darklord": "จักรพรรดิอเวจี", "bard": "คีตาแสงเหนือ", "muaythai": "ราชันมวยเพลิง", "gunslinger": "ลำกล้องรูนอัสนี", "lunar": "จันทร์รัตติกาล", "mechanic": "เตาหลอมอัคนี", "parasol": "บุปผาพิรุณ"}
const ENGLISH := {"warrior": "Flame Sovereign", "archer": "Emerald Gale", "lancer": "Thunder Dragon", "mage": "Infinite Galaxy", "priest": "Holy Dawn",
	"summoner": "Spectral Moon", "defender": "Glacier Bastion", "assassin": "Blood Shadow", "darklord": "Abyss Emperor", "bard": "Aurora Song", "muaythai": "Blazing Mantra", "gunslinger": "Rune Thunder Barrel", "lunar": "Moonlit Night", "mechanic": "Forge Furnace", "parasol": "Blossom Rain"}
const PIECE_PREFIX := {"armor": "เกราะ", "helm": "มงกุฎ", "boots": "รองเท้า", "ring": "แหวน", "amulet": "สร้อย"}

## Worn pieces of one class's set: cumulative shares, the ★250 row of the one table every
## ★50-★500 set reads (SetBonus.S250, applied by HeroStats.compute through SetBonus.bonus).
const BONUS := SetBonus.S250
## Worn pieces from which the class aura shows (HeroVisual).
const AURA_PIECES := 4

## The look of each class's set (SetGearArt): metal, edge, cloth, gem, dark and
## the emissive glow of its trims, rune halos and aura.
const PALETTES := {
	"warrior": {"metal": Color("e8a23a"), "edge": Color("fff1d0"), "cloth": Color("9c1f1f"), "gem": Color("ff6a2a"), "dark": Color("3a1410"), "glow": Color("ff7a2e")},
	"archer": {"metal": Color("cfe8d8"), "edge": Color("f4fff6"), "cloth": Color("1f7a4d"), "gem": Color("5affb0"), "dark": Color("143a2a"), "glow": Color("6dffc4")},
	"lancer": {"metal": Color("8fa6c8"), "edge": Color("eef4ff"), "cloth": Color("1d3c8a"), "gem": Color("ffe34a"), "dark": Color("141c3a"), "glow": Color("ffe066")},
	"mage": {"metal": Color("c9b2ff"), "edge": Color("fbf4ff"), "cloth": Color("3b1f7a"), "gem": Color("ff7ae0"), "dark": Color("160f33"), "glow": Color("b98aff")},
	"priest": {"metal": Color("f2d27a"), "edge": Color("ffffff"), "cloth": Color("f4efe2"), "gem": Color("7ad9ff"), "dark": Color("8a7a5a"), "glow": Color("fff2a8")},
	"summoner": {"metal": Color("a9c6cc"), "edge": Color("eaffff"), "cloth": Color("1f5a63"), "gem": Color("7affff"), "dark": Color("102a30"), "glow": Color("6ef2ff")},
	"defender": {"metal": Color("d4ecff"), "edge": Color("ffffff"), "cloth": Color("3a78b8"), "gem": Color("a8f0ff"), "dark": Color("1c3350"), "glow": Color("9fe8ff")},
	"assassin": {"metal": Color("8c8c9c"), "edge": Color("ffd0d8"), "cloth": Color("1a1420"), "gem": Color("ff2a4a"), "dark": Color("0c0a10"), "glow": Color("ff3355")},
	"darklord": {"metal": Color("55506a"), "edge": Color("c8ffb0"), "cloth": Color("1e1030"), "gem": Color("7aff6a"), "dark": Color("0e0818"), "glow": Color("8aff5a")},
	"bard": {"metal": Color("f5b8d8"), "edge": Color("fff8ff"), "cloth": Color("b0307a"), "gem": Color("7affea"), "dark": Color("3a1a40"), "glow": Color("ff9ae8")},
	"muaythai": {"metal": Color("f0b040"), "edge": Color("fff2c8"), "cloth": Color("a8300f"), "gem": Color("ffd84a"), "dark": Color("3a140a"), "glow": Color("ff8a2a")},
	"gunslinger": {"metal": Color("b8c8d8"), "edge": Color("f0fbff"), "cloth": Color("16304a"), "gem": Color("5ae8f0"), "dark": Color("0a1420"), "glow": Color("3ae8e0")},
	"lunar": {"metal": Color("e8c868"), "edge": Color("ffffff"), "cloth": Color("e8eefc"), "gem": Color("b89aff"), "dark": Color("2a2050"), "glow": Color("c8d8ff")},
	"mechanic": {"metal": Color("d8a050"), "edge": Color("fff0c8"), "cloth": Color("6a3a1a"), "gem": Color("ff8a2a"), "dark": Color("2a1a10"), "glow": Color("ffb04a")},
	"parasol": {"metal": Color("e8c06a"), "edge": Color("fff6ee"), "cloth": Color("c8324a"), "gem": Color("7ae0ff"), "dark": Color("4a1226"), "glow": Color("ff9ab8")},
}

static var _stats_cache := {}


static func is_item(value: Variant) -> bool:
	return value is Dictionary and (value as Dictionary).has("set_gear")


static func item_class(item: Dictionary) -> String:
	var cls := String(item.get("set_gear", item.get("class", "warrior")))
	return cls if THEMES.has(cls) else "warrior"


static func palette(cls: String) -> Dictionary:
	return PALETTES.get(cls, PALETTES.warrior)


static func weapon_kind(cls: String) -> String:
	return String(StarGearData.WEAPON_KIND.get(cls, "sword"))


static func set_id(cls: String) -> String:
	return "setgear_%s_%d" % [cls, STARS]


static func set_label(cls: String) -> String:
	return "ชุดเซต" + String(THEMES.get(cls, THEMES.warrior))


static func item_name(cls: String, slot: String) -> String:
	var prefix: String = DivineGearData.PREFIXES.get(cls, "อาวุธ") if slot == "weapon" else String(PIECE_PREFIX.get(slot, ""))
	return prefix + String(THEMES.get(cls, THEMES.warrior))


## "set_sword_warrior", "set_armor_mage", ...: icon file and model id (SetGearArt).
static func look_of(item: Dictionary) -> String:
	var cls := item_class(item)
	var slot := String(item.get("slot", "weapon"))
	return "set_%s_%s" % [weapon_kind(cls) if slot == "weapon" else slot, cls]


static func caster(cls: String) -> bool:
	return ClassData.CLASSES.has(StringName(cls)) and String(ClassData.get_class_data(StringName(cls)).main) == "int"


## Spell casters fight with magic attack: their attack is stored as matk (as on
## the divine pieces), which HeroStats adds to their attack like atk.
static func _normalized(stats: Dictionary, cls: String) -> Dictionary:
	var out := {}
	for key in stats:
		out[key] = float(stats[key])
	if caster(cls):
		var offence := float(out.get("atk", 0.0)) + float(out.get("matk", 0.0))
		out.erase("atk")
		if offence > 0.0:
			out["matk"] = offence
	else:
		out.erase("matk")
	return out


## The best any other piece can be in [param slot] for the class, per stat.
static func top_stats(cls: String, slot: String) -> Dictionary:
	var sources: Array[Dictionary] = [StarProgression.top_stats(slot)]
	if DivineGearData.PLUS_SLOTS.has(slot):
		sources.append(DivineGearData.stats_for(StringName(cls), slot, StarProgression.ROLL_MAX))
	var top := {}
	for source in sources:
		var stats := _normalized(source, cls)
		for key in stats:
			top[key] = maxf(float(top.get(key, 0.0)), float(stats[key]))
	return top


## What the forge's +PLUS_REF makes of one stat (HeroStats.gear_bonus).
static func at_plus(key: String, value: float, plus := PLUS_REF) -> float:
	return value * (1.0 + 0.04 * plus if key == "crit" else 1.0 + HeroStats.PLUS_BONUS * plus)


## A +0 set piece's stats: every stat of top_stats at +10, times MARGIN.
static func stats_for(cls: String, slot: String) -> Dictionary:
	var key_id := cls + "/" + slot
	if not _stats_cache.has(key_id):
		var stats := {}
		var top := top_stats(cls, slot)
		for key in top:
			var value := at_plus(key, float(top[key])) * MARGIN
			stats[key] = ceilf(value * 1000.0) / 1000.0 if key == "crit" else int(ceil(value))
		_stats_cache[key_id] = stats
	return (_stats_cache[key_id] as Dictionary).duplicate()


static func item(cls: String, slot: String) -> Dictionary:
	if not THEMES.has(cls) or not SLOTS.has(slot):
		return {}
	var result := {
		"kind": "equip", "uid": ItemData.make_uid(), "slot": slot, "base": weapon_kind(cls) if slot == "weapon" else slot,
		"plus": 0, "set": "",
		"name": item_name(cls, slot), "rarity": RARITY, "level": LEVEL, "class": cls, "set_gear": cls,
		"stats": stats_for(cls, slot), "price": PRICE,
	}
	return result


## Whether a saved piece is a well-formed set piece (Game._valid_item).
static func valid(item: Dictionary) -> bool:
	var cls: Variant = item.get("set_gear")
	if not cls is String or not THEMES.has(cls) or item.get("class") != cls:
		return false
	var slot := String(item.get("slot", ""))
	if not SLOTS.has(slot) or int(item.get("level", 0)) != LEVEL:
		return false
	return String(item.get("base", "")) == (weapon_kind(cls) if slot == "weapon" else slot)


## Pieces of [param cls]'s set worn in [param equip].
static func worn_count(equip: Dictionary, cls: String) -> int:
	var n := 0
	for slot in equip:
		var piece: Variant = equip[slot]
		# The Dragon God weapon of the class stands in for the set's weapon (DragonGearData).
		if (is_item(piece) and item_class(piece) == cls) or DragonGearData.counts_for_set(piece, cls):
			n += 1
	return n


## The cumulative bonus shares for [param count] worn pieces (SetBonus.shares).
static func bonus(count: int) -> Dictionary:
	return SetBonus.shares("s250", count)


## "2 ชิ้น: HP สูงสุด +6% · 4 ชิ้น: ... · 6 ชิ้น: ..." ([param cls]'s 4-piece class line too).
static func bonus_text(cls := "") -> String:
	return SetBonus.summary("s250", cls)


static func cost_text() -> String:
	var parts: PackedStringArray = []
	for id in CRAFT_COST:
		parts.append("%s %d" % [ItemData.JEWELS[id].name, int(CRAFT_COST[id])])
	return " + ".join(parts)


## The whole recipe of [param cls]'s [param slot] piece ({} for an unknown class or
## slot): {"core": 1, "jewels": {id: n}, "divine_slot": slot, "divine_plus": the + the
## divine piece needs (divine_plus_for), "scales": n (0: the divine piece only), "either":
## the divine piece or the scales will do (ring, amulet), "scale_id", "chance",
## "keep_on_fail": what a failure leaves (the divine piece, the scales)}.
## Game.craft_set_piece and the world players' gear model both read it.
static func recipe(cls: String, slot: String) -> Dictionary:
	if not THEMES.has(cls) or not SLOTS.has(slot):
		return {}
	var jewels := CRAFT_COST.duplicate()
	jewels.erase(CORE)
	var either := not DivineGearData.PLUS_SLOTS.has(slot)
	return {"core": int(CRAFT_COST[CORE]), "jewels": jewels, "divine_slot": slot, "divine_plus": divine_plus_for(slot),
		"scales": SCALES if either else 0, "either": either, "scale_id": SCALE, "chance": CRAFT_CHANCE, "keep_on_fail": ["divine", "scales"]}


## The + the divine piece of [param slot] needs to go into a set piece: DIVINE_PLUS, or 0
## for the ring and amulet (never raised at the forge).
static func divine_plus_for(slot: String) -> int:
	return DIVINE_PLUS if DivineGearData.PLUS_SLOTS.has(slot) else 0


## Whether [param item] is a divine piece that can go into [param cls]'s [param slot]
## set piece: the same class and slot at divine_plus_for(slot) or more.
static func divine_fits(item: Variant, cls: String, slot: String) -> bool:
	if not DivineGearData.is_item(item):
		return false
	var it: Dictionary = item
	return String(it.get("slot", "")) == slot and String(it.get("star_class", it.get("class", ""))) == cls and int(it.get("plus", 0)) >= divine_plus_for(slot)


## "ดาบพันดาบเทวะ +10" / "แหวนพันดาบเทวะ": the divine piece the slot's recipe takes.
static func divine_need_text(cls: String, slot: String) -> String:
	if not DivineGearData.SLOTS.has(slot):
		return ""
	var name := DivineGearData.item_name(StringName(cls), slot)
	return "%s +%d" % [name, DIVINE_PLUS] if divine_plus_for(slot) > 0 else name


## "ต้องมี: ดาบพันดาบเทวะ +10 (ชุดประจำอาชีพ) + แก่นเทพหลอมเซต 1 + เพชรม่วง 20 + ..." /
## "ต้องมี: เกล็ดบัวดารา 5 หรือ แหวนพันดาบเทวะ (ชุดประจำอาชีพ) + ...".
static func requirement_text(cls: String, slot: String) -> String:
	var need := recipe(cls, slot)
	if need.is_empty():
		return ""
	var first := "%s (ชุดประจำอาชีพ ชิ้นใดก็ได้)" % divine_need_text(cls, slot)
	if bool(need.either):
		first = "%s %d หรือ %s (ชุดประจำอาชีพ)" % [ItemData.JEWELS[SCALE].name, int(need.scales), divine_need_text(cls, slot)]
	return "ต้องมี: %s + %s" % [first, cost_text()]


## Every set piece (for icons, previews and tests).
static func catalogue() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cls in StarGearData.CLASSES:
		for slot in SLOTS:
			out.append(item(cls, slot))
	return out
