class_name SetBonus
extends RefCounted
## The one set bonus of every class set from ★50 up (the owner's rule), in one table:
## the ★50 / ★100 / ★150 / ★200 star collections (StarGearData), the ★200 class set
## ชุดประจำอาชีพ (DivineGearData), the ★250 ชุดเซต (SetGearData), the ★350 ชุดมังกรฟ้า
## (Star350Gear) and the ★500 ชุดเทวาลัย (Star500Gear). The ordinary Lv.1-100 sets (ItemData.set_id_for) keep their own flat
## 2/3/4 piece bonus (HeroStats.gear_bonus) and are not counted here.
##
## Pieces of one set id worn among the six slots (weapon, armour, helm, boots, ring,
## amulet) give, cumulatively:
##   2 pieces: max HP +x%
##   4 pieces: attack and defence +y% and the class's own 4-piece line
##             (StarProgression.set_bonus_text: has_class_line, read by the hero's skills)
##   6 pieces: crit +c% and crit damage +d%
## and the ★500 set's wings make a 7th piece (WINGS). Only sets of the wearer's own class
## count (no other class's piece can be worn: Game.equip_problem).
##
## Set membership is worked out from what a piece is (set_of), never from a stored field,
## so star rings and amulets saved before they joined their set count too. The Dragon God
## weapon of the class stands in for the ★250 set's weapon (DragonGearData.counts_for_set).
##
## HeroStats.compute applies it for the hero, its companions, rivals and every world
## player (WorldPlayers sheets), so all are measured alike (tests/tools/set_bonus_probe).

## The slots a set counts (the ★500 set's wings come on top: WINGS).
const SLOTS: Array[String] = ["weapon", "armor", "helm", "boots", "ring", "amulet"]
const PIECES := 6

## Per tier, cumulative shares by pieces worn. ★250 and ★500 are anchored on the bonus
## they gave before the shared format (HP +6% / ATK +12% / DEF +6% / crit +4% / crit
## damage +15% and HP +8% / ATK +14% / DEF +8% / crit +5% / +20%): the same full-set
## power within 1-2% (tests/tools/set_bonus_probe); the lower tiers step up to them.
const S50 := {2: {"hp": 0.02}, 4: {"atk": 0.02, "def": 0.02}, 6: {"crit": 0.01, "crit_dmg": 0.04}}
const S100 := {2: {"hp": 0.03}, 4: {"atk": 0.03, "def": 0.03}, 6: {"crit": 0.01, "crit_dmg": 0.06}}
const S150 := {2: {"hp": 0.03}, 4: {"atk": 0.05, "def": 0.05}, 6: {"crit": 0.02, "crit_dmg": 0.08}}
const S200 := {2: {"hp": 0.04}, 4: {"atk": 0.06, "def": 0.06}, 6: {"crit": 0.02, "crit_dmg": 0.10}}
const DIVINE := {2: {"hp": 0.05}, 4: {"atk": 0.08, "def": 0.08}, 6: {"crit": 0.03, "crit_dmg": 0.12}}
const S250 := {2: {"hp": 0.06}, 4: {"atk": 0.10, "def": 0.10}, 6: {"crit": 0.04, "crit_dmg": 0.15}}
## The ★350 rung between them (Star350Gear).
const S350 := {2: {"hp": 0.07}, 4: {"atk": 0.11, "def": 0.11}, 6: {"crit": 0.045, "crit_dmg": 0.18}}
## The ★500 set's wings, the 7th piece, add WINGS on top of the six.
const S500 := {2: {"hp": 0.08}, 4: {"atk": 0.12, "def": 0.12}, 6: {"crit": 0.05, "crit_dmg": 0.20},
	7: {"atk": 0.05, "def": 0.05, "hp": 0.05, "lifesteal": 0.02}}

const CHATUR := {2: {"hp": 0.1}, 4: {"atk": 0.15, "def": 0.15}, 6: {"crit": 0.06, "crit_dmg": 0.25},
	7: {"atk": 0.07, "def": 0.07, "hp": 0.07, "lifesteal": 0.03}}
const TABLE := {"s50": S50, "s100": S100, "s150": S150, "s200": S200, "divine": DIVINE, "s250": S250, "s350": S350, "s500": S500, "chatur": CHATUR}

const STARS := {"s50": 50, "s100": 100, "s150": 150, "s200": 200, "divine": 200, "s250": 250, "s350": 350, "s500": 500, "chatur": 500}
## Thai name of each share key in the lines.
const WORDS := {"hp": "HP สูงสุด", "atk": "พลังโจมตี", "def": "พลังป้องกัน", "crit": "คริติคอล", "crit_dmg": "ดาเมจคริติคอล", "lifesteal": "ดูดเลือด"}

## Off only for the probe (tests/tools/set_bonus_probe): the sheet without any set bonus.
static var enabled := true


# --- Membership --------------------------------------------------------------------

## The set id [param item] counts for ("" for none): "star_<class>_<50-200>",
## "divine_<class>_200", "setgear_<class>_250" (the Dragon God weapon too),
## "sky_<class>_350" or "heaven_<class>_500" (its wings too).
static func set_of(item: Variant) -> String:
	if not item is Dictionary:
		return ""
	var it: Dictionary = item
	if it.get("kind", "equip") != "equip":
		return ""
	var slot := String(it.get("slot", ""))
	if ChaturGear.is_item(it):
		return ChaturGear.set_id(ChaturGear.item_class(it)) if SLOTS.has(slot) or slot == "wings" else ""
	if Star500Gear.is_item(it):
		return "heaven_%s_%d" % [Star500Gear.item_class(it), Star500Gear.STARS] if SLOTS.has(slot) or slot == "wings" else ""
	if not SLOTS.has(slot):
		return ""
	if Star350Gear.is_item(it):
		return Star350Gear.set_id(Star350Gear.item_class(it))
	if SetGearData.is_item(it):
		return SetGearData.set_id(SetGearData.item_class(it))
	if DragonGearData.is_weapon(it):
		var cls := String(it.get("class", ""))
		return SetGearData.set_id(cls) if SetGearData.THEMES.has(cls) else ""
	if DivineGearData.is_item(it):
		return DivineGearData.set_id(StarGearData.item_class(it))
	if StarGearData.is_star(it):
		return StarGearData.set_id(StarGearData.item_class(it), StarGearData.item_tier(it))
	return ""


## "s50" ... "s200", "divine", "s250", "s350", "s500" ("" for an unknown id).
static func tier_of(set_id: String) -> String:
	if set_id.begins_with(ChaturGear.KEY + "_"):
		return ChaturGear.KEY
	if set_id.begins_with("heaven_"):
		return "s500"
	if set_id.begins_with("sky_"):
		return "s350"
	if set_id.begins_with("setgear_"):
		return "s250"
	if set_id.begins_with("divine_"):
		return "divine"
	if set_id.begins_with("star_"):
		var key := "s" + set_id.get_slice("_", 2)
		return key if TABLE.has(key) else ""
	return ""


static func class_of(set_id: String) -> String:
	return set_id.get_slice("_", 1)


static func stars_of(set_id: String) -> int:
	return int(STARS.get(tier_of(set_id), 0))


## Pieces the set can have: 6, the ★500 set 7 (its wings).
static func pieces_of(set_id: String) -> int:
	return PIECES + 1 if tier_of(set_id) in ["s500", ChaturGear.KEY] else PIECES


## Pieces worn per set: {set_id: count}.
static func counts(equip: Variant) -> Dictionary:
	var out := {}
	if not equip is Dictionary:
		return out
	for slot in equip:
		var id := set_of(equip[slot])
		if id != "":
			out[id] = int(out.get(id, 0)) + 1
	return out


## Pieces of [param set_id] worn in [param equip].
static func worn(equip: Variant, set_id: String) -> int:
	return int(counts(equip).get(set_id, 0))


# --- The bonus ---------------------------------------------------------------------

## The cumulative shares of [param tier] ("s50" ... "s500") for [param count] pieces.
static func shares(tier: String, count: int) -> Dictionary:
	var out := {}
	var table: Dictionary = TABLE.get(tier, {})
	for need in table:
		if count >= int(need):
			for key in table[need]:
				out[key] = float(out.get(key, 0.0)) + float(table[need][key])
	return out


## The whole set bonus of [param profile] (its own class's sets): {hp, atk, def, crit,
## crit_dmg, lifesteal} shares, a key missing is 0. HeroStats.compute applies it.
static func bonus(profile: Dictionary) -> Dictionary:
	var out := {}
	if not enabled:
		return out
	var cls := String(profile.get("class", ""))
	var worn_sets := counts(profile.get("equip", {}))
	var chatur_id := ChaturGear.set_id(cls)
	var heaven_id := "heaven_%s_%d" % [cls, Star500Gear.STARS]
	var nc := int(worn_sets.get(chatur_id, 0))
	var nh := int(worn_sets.get(heaven_id, 0))
	if nc > 0 and nh > 0:
		worn_sets.erase(chatur_id)
		worn_sets.erase(heaven_id)
		for need in S500:
			var step: Dictionary = CHATUR[need] if nc >= int(need) else (S500[need] if nc + nh >= int(need) else {})
			for key in step:
				out[key] = float(out.get(key, 0.0)) + float(step[key])
	for id in worn_sets:
		if class_of(id) != cls:
			continue
		var add := shares(tier_of(id), int(worn_sets[id]))
		for key in add:
			out[key] = float(out.get(key, 0.0)) + float(add[key])
	return out


## Whether [param profile] wears 4 pieces of one [param cls] set of any tier: the class's
## own 4-piece line (StarProgression.set_bonus_text; StarProgression.has_full_set).
static func has_class_line(profile: Dictionary, cls: String) -> bool:
	var equip: Variant = profile.get("equip", {})
	if not equip is Dictionary:
		return false
	# Asked for by every skill button's cost, cast and blow: kept by what is worn.
	var key: int = (equip as Dictionary).hash()
	var by: Variant = _lines.get(key)
	if by == null:
		if _lines.size() >= 64:
			_lines.clear()
		by = {}
		_lines[key] = by
	var hit: Variant = (by as Dictionary).get(cls)
	if hit == null:
		hit = _class_line(equip, cls)
		by[cls] = hit
	return hit


## The worn gear's hash -> class -> has_class_line.
static var _lines := {}


static func _class_line(equip: Variant, cls: String) -> bool:
	var worn_sets := counts(equip)
	if int(worn_sets.get(ChaturGear.set_id(cls), 0)) + int(worn_sets.get("heaven_%s_%d" % [cls, Star500Gear.STARS], 0)) >= 4:
		return true
	for id in worn_sets:
		if class_of(id) == cls and int(worn_sets[id]) >= 4:
			return true
	return false


# --- Text --------------------------------------------------------------------------

## "+5%" / "+1.5%".
static func pct(share: float) -> String:
	var v := share * 100.0
	return "+%d%%" % int(round(v)) if is_equal_approx(v, round(v)) else "+%.1f%%" % v


## The label with its tier first: "★200 ชุดราชสีห์สุริยคราส", "★500 ชุดเทวาลัยสุริยราชันย์".
static func label(set_id: String) -> String:
	var name := Star500Gear.set_label(class_of(set_id)) if tier_of(set_id) == "s500" else ItemData.set_label(set_id)
	if tier_of(set_id) == ChaturGear.KEY:
		name = ChaturGear.set_label(class_of(set_id))
	return "★%d %s" % [stars_of(set_id), name]


## One line per step of [param tier] for [param cls]: "2 ชิ้น: HP สูงสุด +4%",
## "4 ชิ้น: พลังโจมตี +6% พลังป้องกัน +6% · <the class line>", "6 ชิ้น: ...".
static func step_lines(tier: String, cls: String) -> Array[String]:
	var out: Array[String] = []
	var table: Dictionary = TABLE.get(tier, {})
	for need in table:
		var parts: PackedStringArray = []
		var step: Dictionary = table[need]
		if int(need) == 7:
			parts.append("พลังโจมตี/ป้องกัน/HP อีก %s %s %s" % [pct(float(step.atk)), WORDS.lifesteal, pct(float(step.lifesteal))])
		else:
			for key in step:
				parts.append("%s %s" % [WORDS[key], pct(float(step[key]))])
		var line := "%d ชิ้น%s: %s" % [int(need), " (รวมปีก)" if int(need) == 7 else "", " ".join(parts)]
		if int(need) == 4:
			var own := StarProgression.set_bonus_text(cls).trim_prefix("4 ชิ้น: ")
			if own != "":
				line += " · " + own
			if tier == "s250" or tier == "s350" or tier == "s500":
				line += " · ออร่ารอบตัว"
		out.append(line)
	return out


## The steps in one line (help texts): "2 ชิ้น: ... · 4 ชิ้น: ... · 6 ชิ้น: ...".
static func summary(tier: String, cls := "") -> String:
	return " · ".join(step_lines(tier, cls))


## An item's tooltip lines (ItemData.detail_lines): the set, how many of it the hero
## wears now (of its own class, pieces whose stat need is met), and each step, marked
## "(ได้แล้ว)" when reached.
static func detail_lines(item: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var id := set_of(item)
	if id == "":
		return out
	var cls := class_of(id)
	var own := Game.has_profile and String(Game.profile.get("class", "")) == cls
	var n := worn(StatBuild.usable(Game.profile).get("equip", {}), id) if own else 0
	if own:
		out.append("โบนัสเซต %s (สวมอยู่ %d/%d ชิ้น)" % [label(id), n, pieces_of(id)])
	else:
		out.append("โบนัสเซต %s (สำหรับ%s)" % [label(id), String(ClassData.get_class_data(StringName(cls)).name) if ClassData.CLASSES.has(StringName(cls)) else "อาชีพอื่น"])
	var table: Dictionary = TABLE.get(tier_of(id), {})
	var lines := step_lines(tier_of(id), cls)
	var k := 0
	for need in table:
		out.append(lines[k] + (" (ได้แล้ว)" if own and n >= int(need) else ""))
		k += 1
	return out


# --- Names -------------------------------------------------------------------------

## The ★ a piece's name starts with (ItemData.name_of): its set's tier (0 for none; the
## Dragon God weapon, which only stands in for a ★250 piece, keeps its own name).
static func name_stars(item: Dictionary) -> int:
	if DragonGearData.is_item(item):
		return 0
	return stars_of(set_of(item))


## [param name] with "★<stars> " in front (unchanged when it already starts with ★).
static func titled(name: String, stars: int) -> String:
	if stars <= 0 or name.begins_with("★"):
		return name
	return "★%d %s" % [stars, name]
