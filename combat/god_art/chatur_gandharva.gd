extends RefCounted
## Bard จตุรเทพ สายพิณตัดฟ้า (combat/chatur_ult/chatur_gandharva.gd): its wind-up, cosmetic. The
## bard strikes one clear note: a single string of gold runs from the hand out to both sides of
## the field, and where it ends the two swan harps stir and rise half out of the ground. The
## release takes the same instrument over (SkyHarp.claim); a cast broken off lets it go.

const SkyHarp := preload("res://combat/chatur_ult/_sky_harp.gd")
const Ult := preload("res://combat/chatur_ult/chatur_gandharva.gd")
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
## Harps of AI players on the field at once (as many as their casts are drawn).
const MAX_AI := 2


static func warm(slicer: SceneTree = null) -> void:
	await SkyHarp.warm(slicer)


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, _point: Vector3, time: float) -> bool:
	if not is_instance_valid(art) or not is_instance_valid(caster):
		return true
	# An AI's wind-up comes with its visual: the fighter is over it.
	var who := caster.get_parent() as Node3D if caster is HeroVisual else caster
	var field := who.get_parent() as Node3D if is_instance_valid(who) else null
	if field == null:
		return true
	var own := Kit.own(who)
	Ult.note(own, who.global_position, 5, -3.0)
	if not ChaturGhost.seen(who) and (VfxBudget.quality() <= 0 or who.get_tree().get_nodes_in_group(SkyHarp.GROUP).size() >= MAX_AI):
		return true
	Kit.with_room(own, func():
		var at := Kit.flat(who.global_position)
		var toward := Ult._toward_camera(who, at)
		var harp: Node3D = SkyHarp.stand(field, at, atan2(toward.x, toward.z), own and not SkyHarp.K.lean())
		if harp:
			harp.draw_to(who.global_position + Vector3.UP * 1.25 + Kit.facing(who) * 0.35)
			harp.rouse(who, String(skill.get("id", "")), time))
	return true
