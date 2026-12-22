extends RefCounted

const W := preload("res://combat/chatur_ult/_chatur_windup.gd")


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	W.open(art, caster, skill, point, time)
	return true
