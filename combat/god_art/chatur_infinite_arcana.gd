extends RefCounted

const Hands := preload("res://combat/chatur_ult/_ice_fire_hands.gd")


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, _point: Vector3, time: float) -> bool:
	Hands.open(art, caster, skill, time)
	return true
