class_name LunarPhase
extends RefCounted

const CLASS := &"lunar"
const FULL := 0
const NEW := 1
const BOTH := 2
const META := &"lunar_phase"

const COLORS := {
	FULL: [Color("dbe8ff"), Color("f4f8ff"), Color("5a7ad8")],
	NEW: [Color("9a7aff"), Color("e4d8ff"), Color("1a1040")],
	BOTH: [Color("c8d0ff"), Color("fff6dc"), Color("3a3070")],
}

const HURT := 0.6
const SAFE := 0.85


static func is_lunar(unit: Variant) -> bool:
	return ClassRoles.class_of(unit) == CLASS


static func side(unit: Variant) -> int:
	if unit == null or not is_instance_valid(unit) or not (unit as Object).has_meta(META):
		return FULL
	return int((unit as Object).get_meta(META))


static func both(unit: Variant) -> bool:
	return is_lunar(unit) and MuayThai.buff_total(unit, "moon_both") > 0.0


static func shown(unit: Variant) -> int:
	return BOTH if both(unit) else side(unit)


static func full(unit: Variant) -> bool:
	return both(unit) or side(unit) == FULL


static func new_moon(unit: Variant) -> bool:
	return both(unit) or side(unit) == NEW

const SET_HEAL := 1.15
const SET_EDGE := 1.1


static func star_set(unit: Variant) -> bool:
	if unit is Hero:
		return StarProgression.has_full_set(Game.profile, String(CLASS))
	if unit is Rival:
		return (unit as Rival)._full_set(String(CLASS))
	return false


static func form(unit: Variant) -> float:
	return MuayThai.buff_total(unit, "moon_form") if is_lunar(unit) else 0.0


static func set_side(unit: Variant, to: int) -> void:
	if unit == null or not is_instance_valid(unit):
		return
	(unit as Object).set_meta(META, to)
	sync(unit)


static func flip(unit: Variant) -> int:
	var to := NEW if side(unit) == FULL else FULL
	set_side(unit, to)
	if unit is Hero and is_instance_valid((unit as Hero).field):
		BattleVfx.floating_text((unit as Hero).field, (unit as Hero).global_position + Vector3(0, 2.9, 0),
			"จันทร์เพ็ญ" if to == FULL else "จันทร์ดับ", COLORS[to][0], 0.9)
	return to


static func prime(unit: Variant, skill: Dictionary) -> Dictionary:
	var fx: Variant = skill.get("fx")
	if not (fx is Dictionary) or not is_lunar(unit):
		return skill
	var f := fx as Dictionary
	var out := skill.duplicate()
	if f.has("moon_flip"):
		var to := flip(unit)
		if f.has("moon_split") and f.get("buff") is Dictionary:
			var buff: Dictionary = (f.buff as Dictionary).duplicate()
			for key in (["atk", "crit"] if to == FULL else ["regen"]):
				buff.erase(key)
			var nfx := f.duplicate()
			nfx["buff"] = buff
			out["fx"] = nfx
	var grow := 1.0 + form(unit)
	var full_set := star_set(unit)
	if f.has("moon_edge") and new_moon(unit):
		out["mult"] = float(skill.get("mult", 0.0)) * (1.0 + float(f.moon_edge) * grow * (SET_EDGE if full_set else 1.0))
	if f.has("moon_heal") and full(unit):
		out["moon_heal_now"] = float(f.moon_heal) * grow * (SET_HEAL if full_set else 1.0)
	out["moon_side"] = shown(unit)
	return out


static func wants_flip(unit: Variant, lowest_hp: float) -> bool:
	if not is_lunar(unit) or both(unit):
		return false
	if side(unit) == NEW:
		return lowest_hp < HURT
	return lowest_hp > SAFE


static func is_flip(skill: Dictionary) -> bool:
	var fx: Variant = skill.get("fx")
	return fx is Dictionary and (fx as Dictionary).has("moon_flip")


static func flip_score(unit: Variant, lowest_hp: float, score := 9.0) -> float:
	return score if wants_flip(unit, lowest_hp) else 0.0

const PARTY_REACH := 12.0


static func lowest_hp(unit: Variant) -> float:
	var low := ClassRoles.hp_ratio(unit)
	if not (unit is Node3D) or not (unit as Node).is_inside_tree():
		return low
	var body := unit as Node3D
	if unit is GuildFighter:
		return (unit as GuildFighter)._lowest_near(low)
	if unit is FieldPlayer and not (unit as FieldPlayer).party_mode:
		for mate in (unit as FieldPlayer).near_mates():
			low = minf(low, ClassRoles.hp_ratio(mate))
		return low
	if unit is Hero or (unit is Companion and body.is_in_group("companions")):
		var tree := body.get_tree()
		for m in tree.get_nodes_in_group("hero") + tree.get_nodes_in_group("companions"):
			if m == body or not (m is Node3D) or not is_instance_valid(m):
				continue
			if m.has_method("is_dead") and m.is_dead():
				continue
			if (m as Node3D).global_position.distance_to(body.global_position) <= PARTY_REACH:
				low = minf(low, ClassRoles.hp_ratio(m))
	return low


static func colors(unit: Variant) -> Array:
	return COLORS[shown(unit)]


static func sync(unit: Variant) -> void:
	var visual := MuayThai.visual_of(unit)
	if visual == null or not is_instance_valid(visual):
		return
	var sigil: Variant = visual.get(&"moon_sigil")
	if is_instance_valid(sigil) and sigil is Object and (sigil as Object).has_method(&"set_side"):
		sigil.set_side(shown(unit))
