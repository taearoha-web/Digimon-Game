extends RefCounted
## The wind-up of ล็อกเป้าจากฟ้า (the gunslinger's จตุรเทพ skill, combat/chatur_ult/
## chatur_thunderbolt.gd): two great thunder guns form over the gunslinger, cross, spin and
## snap up at the sky, rings of electricity running up their barrels (combat/chatur_ult/
## _sky_guns.gd). They stay to send the rockets. No seal, nothing on the ground.

const Guns := preload("res://combat/chatur_ult/_sky_guns.gd")
const SkyLock := preload("res://combat/chatur_ult/_sky_lock.gd")


static func telegraph(art: StarSkillArt, caster: Node3D, _skill: Dictionary, _point: Vector3, time: float) -> bool:
	var field := art.get_parent() as Node3D if is_instance_valid(art) else null
	if field != null and is_instance_valid(caster):
		SkyLock.warm_shaders()
		Guns.draw(field, caster, time)
	return true


static func warm(slicer: SceneTree = null) -> void:
	await SkyLock.warm(slicer)
