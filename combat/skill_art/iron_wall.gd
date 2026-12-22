extends RefCounted
## Defender Lv.30 "Iron Wall" (defence): the shield wall. Wind-up: the plan of a keep under the
## feet. Release: eight tall shields spring up out of the ground shoulder to shoulder, close in
## round the defender with a clang and stand guard.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.9)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.5)
	var r := c.root(T.ground(origin), 1.4, "Wall", T.ground(origin))
	if not r:
		return true
	T.show(r, T.shield_ring("wall", 8, true, 0.36), Vector3.UP * -0.02, 2.0, Vector3(0, PI / 8.0, 0), 0.0, 1.3, {"scale_curve": [0.0, 1.5, 0.16, 0.92, 0.24, 1.0, 1.05, 1.0, 1.3, 0.05], "travel": Vector3(0, 0.02, 0), "fin": 0.04, "fout": 0.05}, T.BODY)
	T.printed(r, T.plan("lapis"), 2.7, 0.0, 1.3, 0.3, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 3.6, T.STEEL, 0.14, 0.45, 0.9)
	T.shock(r, Vector3.UP * 0.7, 2.7, T.GOLD, 0.16, 0.35, 0.5)
	var fx := T.bits(c, r)
	fx.wave("spark", Vector3.UP * 0.7, 2.6, 14, T.GOLD, 0.15, 0.5, 0.36, 0.5)
	fx.float_up("spark", Vector3.ZERO, 1.2, 7, T.ICE, 0.3, 0.9, 0.3, 1.6, 0.3, 0.7)
	fx.flush()
	return true


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # nothing is struck
