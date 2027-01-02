extends "res://combat/chatur_ult/_chatur_ult.gd"
## ล็อกเป้าจากฟ้า (locked from the sky): the skill of the gunslinger's full จตุรเทพ set, a shape
## of its own (ChaturSkillData.BEATS). A gunsight comes up on every foe in reach, the target
## first, then the nearest, twelve at most; two great guns empty themselves into the sky; a
## storm swallows the rockets; they fall back on every mark at once, in two small ripples,
## then one great rocket on each in the same instant. Every struck foe takes the whole.
##
## The blows are this script's (through its base: Hero._deal, Companion, Rival); all that is
## seen is _sky_lock.gd's, on the field, and its wind-up combat/god_art/chatur_thunderbolt.gd.

const SkyLock := preload("res://combat/chatur_ult/_sky_lock.gd")

var _sky: Node3D


static func warm(slicer: SceneTree = null) -> void:
	await SkyLock.warm(slicer)


func stage_open() -> void:
	_sky = SkyLock.open(_field as Node3D, caster, _foes, own, func(foe: Variant) -> bool: return Kit.valid(caster, by_hero, foe))


func stage_beat(index: int, _live: Array[Node3D]) -> void:
	if not own:
		return
	var great := index == _beats.size() - 1
	Kit.sound(true, mid, &"thunder" if great else &"mech_bomb", -2.0 if great else -9.0)
	if great:
		Kit.sound(true, mid, &"gun_execute", -3.0)
	var cam := SkillFeel._camera(caster)
	if cam:
		if great:
			cam.feel_shake(Vector3(0.15, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.6, 0.13)
		else:
			cam.feel_shake(Vector3(1.0 if index % 2 == 0 else -1.0, 0, 0.4), 0.045, 0.2, 0.03)


## Cut short: the sights, the storm and whatever still flies go with it.
func _end() -> void:
	if not finished and is_instance_valid(_sky):
		_sky.close()
	super._end()
