class_name Star350Gear
extends RefCounted
## The 350-star class sets of เกาะลอยฟ้าเทพมังกร (ชุดมังกรฟ้า<theme>): six pieces a class,
## the class weapon, armour, helm, boots, ring and amulet, the rung of the ladder between
## the ★250 ชุดเซต (SetGearData) and the ★500 ชุดเทวาลัย (Star500Gear).
##
## A piece is { kind:"equip", slot, base, class:<class>, star350:1, level:450, rarity:4,
## plus, set:"", stats, name, price }. Worn from ★350 (Game.equip_problem: Lv.100 + a star a
## level; its stat need follows from that level, StatBuild.need). It carries no star_tier /
## collection / set_gear / dragon / star500 key, so the other sets, their recipes and checks
## never count it; its 2/4/6 piece bonus is SetBonus's ★350 row (HeroStats.compute).
## valid() is the save check (Game._valid_item; accounts.js validStar350Gear keeps the same
## fixed fields).
##
## Stats are fixed (no roll): every stat of a +0 piece is the ★250 set piece's (itself the
## best divine / mythic piece at +10 and 15% more) times MARGIN, and the weapon never under
## the Dragon God weapon's top roll times WEAPON_MARGIN (the ★300 weapon of the isle). The
## ★500 piece of the slot is 1.3 times the ★250 one (Star500Gear.MARGIN), so at any equal +
## the ladder reads ★250 < ★350 < ★500 in every stat. Up to +15 like any piece (the ring
## and amulet never: EnhanceFx.FIXED_SLOTS).
##
## Two ways to get one, as every rung:
## - drop() on the isle (SkyIsleLoot.kill_drops): DROP_NORMAL from an ordinary monster,
##   DROP_ELITE from an elite, DROP_BOSS from the Dragon God, a piece of any class
##   (ItemData.drop_class) in a random slot: a tenth of the divine set's odds
##   (DivineGearData.DROP_*), slower than forging the ★250 set (a set core per 1000 kills,
##   two tries a piece); announced to the server like the isle's other jackpots.
## - the blacksmith's tier upgrade (GearUpgrade, Game.upgrade_gear) from the same slot's
##   ★250 set piece of the hero's class, and on from a ★350 piece to the ★500 one.

const KEY := "star350"
const STARS := 350
## Gear above Lv.100 needs a star per level (Game.equip_problem): 100 + 350.
const LEVEL := 100 + STARS
const RARITY := 4
const SLOTS: Array[String] = ["weapon", "armor", "helm", "boots", "ring", "amulet"]
const TAG := "มังกรฟ้า"
const FIELD := "เกาะลอยฟ้าเทพมังกร"
## The tier's own colour in names and tiles (ItemData.color_of): the isle's sky blue.
const COLOR := Color("7ad8ff")
## Every stat over the ★250 set piece of the slot at the same +.
const MARGIN := 1.15
## The weapon over the Dragon God weapon's top roll (DragonGearData.WEAPON_ROLL).
const WEAPON_MARGIN := 1.1
const PRICE := 1000000

## The set's theme per class (ชุดมังกรฟ้า<theme>) and its English name.
const THEMES := {"warrior": "พายุเพลิง", "archer": "ลมหยก", "lancer": "สายฟ้าคราม", "mage": "ดาราเมฆา", "priest": "รุ้งศักดิ์สิทธิ์",
	"summoner": "หมอกจันทร์", "defender": "ผาหยก", "assassin": "เงาเมฆ", "darklord": "เมฆาทมิฬ", "bard": "ลำนำเมฆา", "muaythai": "หมัดอัสนี", "gunslinger": "ลำกล้องพายุ", "lunar": "จันทร์เมฆา", "mechanic": "เฟืองอัสนี", "parasol": "สายรุ้งเมฆา"}
const ENGLISH := {"warrior": "Firestorm", "archer": "Jade Wind", "lancer": "Azure Lightning", "mage": "Cloud Star", "priest": "Holy Rainbow",
	"summoner": "Moon Mist", "defender": "Jade Cliff", "assassin": "Cloud Shade", "darklord": "Dark Cloud", "bard": "Cloud Ballad", "muaythai": "Thunder Fist", "gunslinger": "Storm Barrel", "lunar": "Cloud Moon", "mechanic": "Thunder Gear", "parasol": "Rainbow Cloud"}
const PIECE_PREFIX := {"armor": "เกราะ", "helm": "มงกุฎ", "boots": "รองเท้า", "ring": "แหวน", "amulet": "สร้อย"}

## Worn pieces of the hero's own class: cumulative shares, the ★350 row of the one table
## every ★50-★500 set reads (SetBonus.S350, applied by HeroStats.compute through SetBonus).
const BONUS := SetBonus.S350
## Worn pieces from which the set's aura shows (HeroVisual: SetGearArt.aura in the sky tint).
const AURA_PIECES := 4

## The isle's drops (drop()): a tenth of the divine set's (DivineGearData.DROP_*).
const DROP_NORMAL := 0.001
const DROP_ELITE := 0.008
const DROP_BOSS := 0.06

## The sky tint the set's look takes over the ★250 set palette of the class (SetGearArt).
const SKY := Color("8fe3ff")
const JADE := Color("4dffc3")
const CLOUD := Color("f2fbff")

static var _stats_cache := {}


static func _class(cls: Variant) -> String:
	var id := String(cls)
	return id if THEMES.has(id) else "warrior"


static func is_item(item: Variant) -> bool:
	return item is Dictionary and int((item as Dictionary).get(KEY, 0)) > 0


static func is_weapon(item: Variant) -> bool:
	return is_item(item) and String((item as Dictionary).get("slot", "")) == "weapon"


static func item_class(item: Dictionary) -> String:
	return _class(item.get("class", "warrior"))


static func weapon_kind(cls: String) -> String:
	return SetGearData.weapon_kind(cls)


static func base_of(cls: String, slot: String) -> String:
	return weapon_kind(cls) if slot == "weapon" else slot


static func set_id(cls: String) -> String:
	return "sky_%s_%d" % [cls, STARS]


static func set_label(cls: String) -> String:
	return "ชุด" + TAG + String(THEMES.get(cls, THEMES.warrior))


static func item_name(cls: String, slot: String) -> String:
	var theme := TAG + String(THEMES.get(cls, THEMES.warrior))
	if slot == "weapon":
		return String(DivineGearData.PREFIXES.get(cls, "อาวุธ")) + theme
	return String(PIECE_PREFIX.get(slot, "")) + theme


## "sky_sword_warrior", "sky_armor_mage", ...: icon file and model id (SetGearArt in the
## sky tint, palette()).
static func look_of(item: Dictionary) -> String:
	return look_id(item_class(item), String(item.get("slot", "weapon")))


static func look_id(cls: String, slot: String) -> String:
	return "sky_%s_%s" % [weapon_kind(cls) if slot == "weapon" else slot, cls]


static func icon_ids() -> Array[String]:
	var out: Array[String] = []
	for cls in StarGearData.CLASSES:
		for slot in SLOTS:
			out.append(look_id(cls, slot))
	return out


## The look of [param cls]'s set: the ★250 set palette of the class washed in sky blue,
## its trims and glow in jade light (SetGearArt reads it for every "sky_" look).
static func palette(cls: String) -> Dictionary:
	var p: Dictionary = SetGearData.palette(cls)
	if cls == "parasol":  # vermilion toward the sky's blue turns muddy: a dawn pink instead
		p = p.merged({"cloth": Color("ff6f92")}, true)
	return {"metal": (p.metal as Color).lerp(CLOUD, 0.35), "edge": (p.edge as Color).lerp(CLOUD, 0.5), "cloth": (p.cloth as Color).lerp(SKY, 0.3 if cls != "parasol" else 0.06),
		"gem": (p.gem as Color).lerp(SKY, 0.45), "dark": (p.dark as Color).lerp(Color("123a4c"), 0.4), "glow": (p.glow as Color).lerp(SKY, 0.55)}


# --- Stats ---------------------------------------------------------------------

## A +0 piece's stats: the ★250 set piece's times MARGIN (the weapon never under the
## Dragon God weapon's top roll times WEAPON_MARGIN).
static func stats_for(cls: String, slot: String) -> Dictionary:
	var id := _class(cls)
	var key_id := id + "/" + slot
	if not _stats_cache.has(key_id):
		var top := {}
		var base := SetGearData.stats_for(id, slot)
		for key in base:
			top[key] = float(base[key]) * MARGIN
		if slot == "weapon":
			var ranges := DragonGearData.weapon_ranges(id)
			for key in ranges:
				top[key] = maxf(float(top.get(key, 0.0)), float(ranges[key][1]) * WEAPON_MARGIN)
		var stats := {}
		for key in top:
			var value := float(top[key])
			stats[key] = ceilf(value * 1000.0 - 0.0001) / 1000.0 if key == "crit" else int(ceil(value - 0.0001))
		_stats_cache[key_id] = stats
	return (_stats_cache[key_id] as Dictionary).duplicate()


## One piece of [param cls]'s set ({} for an unknown class or slot).
static func item(cls: String, slot: String) -> Dictionary:
	if not THEMES.has(cls) or not SLOTS.has(slot):
		return {}
	return {
		"kind": "equip", "uid": ItemData.make_uid(), "slot": slot, "base": base_of(cls, slot),
		"plus": 0, "set": "",
		"name": item_name(cls, slot), "rarity": RARITY, "level": LEVEL, "class": cls, KEY: 1,
		"stats": stats_for(cls, slot), "price": PRICE,
	}


static func _number(value: Variant, want: float) -> bool:
	return (value is int or value is float) and float(value) == want


## Whether a saved piece is a well-formed ★350 piece (Game._valid_item). A look sent over
## the network carries no stats (PlayerLook.WIRE_DROP): the fixed fields only. Stats must be
## the slot's own keys, none above what the table gives (a little room for a later retune).
static func valid(item: Dictionary) -> bool:
	if not _number(item.get(KEY), 1.0) or item.get("kind") != "equip":
		return false
	var cls: Variant = item.get("class")
	if not cls is String or not THEMES.has(cls):
		return false
	for key in ["star_tier", "star_class", "collection", "set_gear", DragonGearData.KEY, Star500Gear.KEY, ChaturGear.KEY, "legend_week", "legend_guild"]:
		if item.has(key):
			return false
	if not _number(item.get("level"), float(LEVEL)) or not _number(item.get("rarity"), float(RARITY)):
		return false
	var slot := String(item.get("slot", ""))
	if not SLOTS.has(slot) or String(item.get("base", "")) != base_of(cls, slot):
		return false
	var plus: Variant = item.get("plus", 0)
	if not (plus is int or plus is float) or float(plus) < 0.0 or float(plus) > float(ItemData.MAX_PLUS):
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


## Pieces of [param cls]'s ★350 set worn in [param equip].
static func worn_count(equip: Variant, cls: String) -> int:
	if not equip is Dictionary:
		return 0
	var n := 0
	for slot in equip:
		var piece: Variant = equip[slot]
		if is_item(piece) and item_class(piece) == cls:
			n += 1
	return n


static func bonus_text(cls := "") -> String:
	return SetBonus.summary("s350", cls)


## Tooltip lines (ItemData.detail_lines; the set bonus lines follow: SetBonus.detail_lines).
static func detail_lines(item: Dictionary) -> Array[String]:
	var cls := item_class(item)
	var out: Array[String] = [
		"%s (%s) · อุปกรณ์ %d ดาว · สวมใส่ได้ที่ ดาว %d" % [set_label(cls), String(ENGLISH.get(cls, "")), STARS, STARS],
		"ดรอปที่%s (บอสดรอปบ่อยกว่า) หรืออัปเกรดจากชุดเซต 250 ดาวช่องเดียวกันที่ช่างตีเหล็ก" % FIELD,
	]
	var step := GearUpgrade.step_of(item)
	if not step.is_empty():
		var after := GearUpgrade.preview(item)
		out.append("อัปเกรดเป็น%s ได้ที่ช่างตีเหล็ก: ครั้งละ %s · %s%s" % [SetBonus.titled(String(after.get("name", "")), SetBonus.name_stars(after)), GearUpgrade.cost_text(GearUpgrade.cost_of(item)), GearUpgrade.odds_text(item), " (สำเร็จแล้วชิ้นใหม่เริ่ม +0 ต้องตีบวกใหม่)" if EnhanceFx.can_enhance(item) else ""])
	return out


# --- Drops ---------------------------------------------------------------------------

static func drop_chance(elite: bool, boss := false) -> float:
	return DROP_BOSS if boss else (DROP_ELITE if elite else DROP_NORMAL)


## What one kill on the isle gives of this set: [] (the usual) or one piece of any class
## (ItemData.drop_class: the hero's own at OWN_CLASS_DROP) in a random slot. A Santa box's
## item boost raises the odds (SantaBox.gear).
static func drop(rng: RandomNumberGenerator, cls: StringName, boss: bool, elite: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if rng.randf() >= SantaBox.gear(drop_chance(elite, boss)):
		return out
	var for_class := _class(ItemData.drop_class(StringName(_class(cls)), rng))
	out.append(item(for_class, SLOTS[rng.randi() % SLOTS.size()]))
	return out


## "0.1%" / "6%": the published odds (help texts).
static func odds_text() -> String:
	return "มอนทั่วไป %s ตัวเก่ง %s บอส %s" % [SkyIsleLoot.percent(DROP_NORMAL), SkyIsleLoot.percent(DROP_ELITE), SkyIsleLoot.percent(DROP_BOSS)]


## Every piece (for icons, previews and tests).
static func catalogue() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cls in StarGearData.CLASSES:
		for slot in SLOTS:
			out.append(item(cls, slot))
	return out
