class_name EndgameFields
extends RefCounted
## The two ★200-300 fields, วิหารบัวดารา (DivineRegionData) and ห้วงสมุทรอสูร
## (DrownedAbyssData), share one difficulty band and one drop table, so players
## are happy to farm either (MapPlan.feature doubles other finds in each: MapLoot.extra). Each keeps its own look, bestiary and boss moves;
## the numbers live here.
##
## Band: entry at ENTRY_STAR, camps Lv.CAMP_MIN-CAMP_MAX, the boss at BOSS_LEVEL,
## the same field tuning (MonsterData.ZONE_TUNING / LATE_HP read TUNING and
## LATE_HP), the same EXP boost (GEAR_STAR) and per-role monster multipliers
## inside the same ranges (tests/integration/drowned_abyss_test.gd checks).
##
## Drops of every kill (kill_drops, besides gold, the mount materials, feathers
## and the jewels Zone.jewel_drops rolls from the zone's "jewel_drop" and
## "set_core_drop"): the class's divine pieces (DivineGearData rates), 200★ rings
## and amulets, Lotus Scales (เกล็ดบัวดารา, the 250★ set's jewellery material,
## SetGearData.recipe), the 20,000 HP potion and Lv.100 wings.

const ZONES: Array[StringName] = [&"lotus_sanctum", &"drowned_abyss"]
const ENTRY_STAR := 200
## Experience boost of a kill (Zone: 1 + gear_star / 25).
const GEAR_STAR := 250
const TOUGH_HP := 10.0
const CAMP_MIN := 180
const CAMP_MAX := 200
const BOSS_LEVEL := 210
const BOSS_RESPAWN := 150.0
## MonsterData.ZONE_TUNING row of both fields: [normal HP, normal attack, boss HP,
## boss attack], and their MonsterData.LATE_HP. Measured with
## tests/tools/balance_probe.tscn (a 200★ hero in 200★ gear: ~175 basic hits a
## normal monster, ~450 strongest-skill hits the boss).
const TUNING := [0.0411, 80.0, 0.0686, 78.0]
const LATE_HP := 6.0

## Forge jewels a kill (Zone.jewel_drops): three times the purple and chaos and
## twice the pink of the other fields.
const JEWEL_DROP := {"purple": 0.03, "pink": 0.01, "chaos": 0.03}
## The set core (ItemData.JEWELS "set_core"): 0.1% a kill.
const SET_CORE := "set_core"
const SET_CORE_DROP := 0.001
## The Lotus Scale (ItemData.JEWELS "lotus_scale"): the 250★ ring and amulet
## need SetGearData.SCALES each. 0.5% an ordinary monster, 3% an elite, a sure
## SCALE_BOSS from the boss (fortune raises the first two).
const SCALE := "lotus_scale"
const SCALE_NORMAL := 0.005
const SCALE_ELITE := 0.03
const SCALE_BOSS := 2
## 200★ rings and amulets (the divine set has no jewellery): every boss, else
## these chances.
const JEWELRY_NORMAL := 0.10
const JEWELRY_ELITE := 0.40
## The 20,000 HP potion.
const POTION_NORMAL := 0.08
const POTION_ELITE := 0.20
const POTION_BOSS := 5
## The mana potion: rolled when the HP one fails, and the boss's count.
const MANA_NORMAL := 0.05
const MANA_BOSS := 3
## Lv.100 wings (as in the ★ regions).
const WING_NORMAL := 0.006
const WING_BOSS := 0.6


static func has(zone_id: StringName) -> bool:
	return ZONES.has(zone_id)


## The keys both zone dictionaries share (ZoneData): gate, EXP boost, drop table.
static func zone_fields() -> Dictionary:
	return {"star": ENTRY_STAR, "gear_star": GEAR_STAR, "divine_region": true, "endgame_loot": true,
		"jewel_drop": JEWEL_DROP.duplicate(), "set_core_drop": SET_CORE_DROP}


## Camp i of n spread over CAMP_MIN..CAMP_MAX (each camp spans 6-8 levels).
static func camp_levels(i: int, n: int) -> Array:
	var span := CAMP_MAX - CAMP_MIN - 8
	var low := CAMP_MIN + int(round(float(span) * float(i) / float(maxi(n - 1, 1))))
	return [low, mini(low + (8 if i == n - 1 else 6), CAMP_MAX)]


## Lotus Scales one kill drops (0, 1 or SCALE_BOSS).
static func scale_count(boss: bool, elite: bool, fortune: float, roll: RandomNumberGenerator) -> int:
	if boss:
		return SantaBox.jewel_n(SCALE_BOSS)
	return 1 if roll.randf() < SantaBox.jewel((SCALE_ELITE if elite else SCALE_NORMAL) * (1.0 + maxf(fortune, 0.0))) else 0


## Potions of a kill (the drowned abyss's table before the merge).
static func supply_drops(boss: bool, elite: bool, fortune: float, roll: RandomNumberGenerator) -> Array:
	var out: Array = []
	var luck := 1.0 + maxf(fortune, 0.0)
	if boss:
		out.append(ItemData.potion("hp_god", SantaBox.gear_n(POTION_BOSS)))
		out.append(ItemData.potion("mp_xxl", SantaBox.gear_n(MANA_BOSS)))
		return out
	if roll.randf() < SantaBox.gear((POTION_ELITE if elite else POTION_NORMAL) * luck):
		out.append(ItemData.potion("hp_god", 1))
	elif roll.randf() < SantaBox.gear(MANA_NORMAL * luck):
		out.append(ItemData.potion("mp_xxl", 1))
	return out


## Everything a kill in either field drops besides gold and Zone._drop_jewels:
## divine pieces, 200★ jewellery, Lotus Scales, potions and wings, for a
## hero of class [param cls] (pieces may be any class, ItemData.drop_class).
static func kill_drops(cls: StringName, boss: bool, elite: bool, fortune: float, roll: RandomNumberGenerator) -> Array:
	var out: Array = []
	out.append_array(DivineGearData.drops(ItemData.drop_class(cls, roll), boss, elite, roll))
	out.append_array(jewelry(cls, boss, elite, roll))
	var scales := scale_count(boss, elite, fortune, roll)
	if scales > 0 and ItemData.JEWELS.has(SCALE):
		out.append(ItemData.jewel(SCALE, scales))
	out.append_array(supply_drops(boss, elite, fortune, roll))
	if roll.randf() < SantaBox.gear((WING_BOSS if boss else WING_NORMAL) * (1.0 + maxf(fortune, 0.0))):
		out.append(ItemData.wings(roll, String(ItemData.drop_class(cls, roll))))
	return out


## The 200★ ring / amulet of a kill: a boss's sure one (a Santa item boost may add copies,
## SantaBox.copies), else JEWELRY_* (raised by the boost).
static func jewelry(cls: StringName, boss: bool, elite: bool, roll: RandomNumberGenerator) -> Array:
	var out: Array = []
	if boss or roll.randf() < SantaBox.gear(JEWELRY_ELITE if elite else JEWELRY_NORMAL):
		for c in (SantaBox.copies(roll) if boss else 1):
			var slot := "ring" if roll.randf() < 0.5 else "amulet"
			out.append(StarProgression.item(ItemData.drop_class(cls, roll), 200, slot, roll))
	return out


## The drop table as numbers (tests, the world players' gear model, help text).
static func table() -> Dictionary:
	return {"jewel_drop": JEWEL_DROP.duplicate(), "set_core": SET_CORE_DROP,
		"scale": [SCALE_NORMAL, SCALE_ELITE, SCALE_BOSS],
		"divine": [DivineGearData.DROP_NORMAL, DivineGearData.DROP_ELITE, DivineGearData.DROP_BOSS],
		"jewelry": [JEWELRY_NORMAL, JEWELRY_ELITE, 1.0],
		"potion": [POTION_NORMAL, POTION_ELITE, POTION_BOSS], "wing": [WING_NORMAL, WING_NORMAL, WING_BOSS]}


## One Thai line for signs and help: what field [param zone_id] drops, its doubled finds
## marked (MapPlan.feature; both fields drop all of it). The divine pieces also come from the
## blacksmith's upgrade of the Eclipse set (GearUpgrade).
static func drop_text(zone_id: StringName = &"lotus_sanctum") -> String:
	return "ดรอปชุดประจำอาชีพ%s (หรืออัปเกรดจากชุดสุริยคราส 200 ดาวที่ช่างตีเหล็ก) · แก่นเทพหลอมเซต%s · เกล็ดบัวดารา%s · เพชรดรอปเยอะ%s" % [
		_twice(zone_id, "divine"), _twice(zone_id, "core"), _twice(zone_id, "scale"), _twice(zone_id, "jewel")]


## The same for the sign over the boss's court, in a few words.
static func sign_text(zone_id: StringName) -> String:
	return "ดรอปชุดประจำอาชีพ%s · แก่นเทพ%s · เกล็ดบัว%s · เพชร%s" % [
		_twice(zone_id, "divine"), _twice(zone_id, "core"), _twice(zone_id, "scale"), _twice(zone_id, "jewel")]


static func _twice(zone_id: StringName, what: String) -> String:
	return " x2" if MapLoot.doubled(zone_id, what, WorldPresence.clock()) else ""
