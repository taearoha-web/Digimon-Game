extends RefCounted
## The wind-up of ระบำเสี้ยวจันทร์: she lifts both hands, a full moon waxes behind her back and
## parts into eight crescent blades, one after another, each with a ring of steel
## (combat/chatur_ult/_crescent_dance.gd). The skill (combat/chatur_ult/chatur_moon_goddess.gd)
## takes the same blades over at the release.

const Dance := preload("res://combat/chatur_ult/_crescent_dance.gd")
const Ult := preload("res://combat/chatur_ult/_chatur_ult.gd")


static func telegraph(_art: StarSkillArt, caster: Node3D, _skill: Dictionary, _point: Vector3, time: float) -> bool:
	# An AI's cast hands over its visual: the dance goes round the fighter itself.
	var body: Node = caster
	while body != null and not (body is CharacterBody3D or body is RemotePlayer):
		body = body.get_parent()
	if body == null or not body.is_inside_tree():
		return true
	# (As many AI dances at once as the skill itself will show.)
	if ChaturGhost.seen(body) or VfxBudget.quality() > 0 and body.get_tree().get_nodes_in_group(Ult.GROUP).size() < Ult.MAX_AI_SHOWN:
		Dance.call_up(body.get_parent() as Node3D, body as Node3D, time, body is Hero)
	return true
