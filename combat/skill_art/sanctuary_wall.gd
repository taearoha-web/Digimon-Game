extends RefCounted
## Defender Lv.96 "Sanctuary Wall" (attack, defence): the temple. Wind-up: the plan of a sacred
## court in gold. Release: a round temple of ivory columns rises about the defender, a crowned
## shield with wings opens over it, light and stars go up through the open roof.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 2.6, "gold", T.GOLD, T.LAPIS)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.7)
	var r := c.root(T.ground(origin), 1.6, "Temple", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.stretch(r, T.show(r, T.temple(), Vector3.UP * -2.6, 1.0, Vector3.ZERO, 0.0, 1.5, {"yaw_cam": true, "travel": Vector3.UP * 2.6, "tw": Vector2(0, 0.18), "ease": 1, "scale_curve": [0.0, 1.0, 0.18, 1.04, 0.28, 1.0, 1.2, 1.0, 1.5, 0.02], "fout": 0.02}, T.BODY), Vector3(2.1, 2.35, 2.1))
	T.face(r, T.shield_wings("gold", T.GOLD), Vector3.UP * 3.55 - cam * 2.0, 0.95, 0.18, 1.25, {"scale_curve": [0.0, 0.2, 0.16, 1.12, 0.26, 1.0, 1.05, 1.03, 1.25, 0.1], "fout": 0.05, "priority": -1}, {}, 0.0, 0.0)
	T.face(r, T.shield("star", T.LAPIS, T.GOLD, "star"), Vector3.UP * 3.55 - cam * 1.9, 0.9, 0.14, 1.29, {"scale_curve": [0.0, 0.2, 0.12, 1.15, 0.22, 1.0, 1.05, 1.0, 1.29, 0.1], "fout": 0.05}, {}, 0.0, 0.0)
	T.printed(r, T.plan("gold", T.GOLD, T.LAPIS), 3.7, 0.0, 1.5, 0.3, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 5.0, T.GOLD, 0.02, 0.55, 0.9)
	T.shock(r, Vector3.ZERO, 3.8, T.LAPIS, 0.18, 0.45, 0.6)
	var fx := T.bits(c, r)
	fx.float_up("star", Vector3.ZERO, 1.6, 12, T.GOLD, 0.15, 1.0, 0.36, 2.4, 0.35, 1.2)
	fx.wave("rock", Vector3.ZERO, 2.8, 10, T.ROCK, 0.02, 0.5, 0.34, 0.8)
	fx.flush()
	T.light(r, Vector3.UP * 2.4, Color("ffe6a0"), 2.0, 7.0, 0.05, 0.6)
	return true


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # nothing is struck
