class_name MechanicSet
extends RefCounted

const CLASS := &"mechanic"

const GOLEM_KIND := "mech_golem"

const SET_GOLEM := 1.15

const SET_SHIELD := 0.05

const PLATING_LINE := "steel_plating"
const PLATING_STAR := "war_machine_frame"


static func star_set(unit: Variant) -> bool:
	if unit is Hero:
		return StarProgression.has_full_set(Game.profile, String(CLASS))
	if unit is Rival:
		return (unit as Rival)._full_set(String(CLASS))
	return false


static func is_golem(skill: Dictionary) -> bool:
	var spec: Variant = skill.get("summon")
	return spec is Dictionary and String((spec as Dictionary).get("kind", "")) == GOLEM_KIND


static func golem_mult(unit: Variant, skill: Dictionary) -> float:
	return SET_GOLEM if is_golem(skill) and star_set(unit) else 1.0


static func is_plating(skill_id: String) -> bool:
	return skill_id == PLATING_STAR or ClassData.line_of(CLASS, skill_id) == PLATING_LINE


static func plated(unit: Variant, skill_id: String, buff: Dictionary) -> Dictionary:
	if not is_plating(skill_id) or not star_set(unit):
		return buff
	var out := buff.duplicate()
	out["shield"] = float(out.get("shield", 0.0)) + SET_SHIELD
	return out
