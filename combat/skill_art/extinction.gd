extends RefCounted
## Priest Lv.40 "Extinction" (6.5 m round the priest, a little healing): the bell that washes
## sin away. Wind-up: a great gold bell comes down over the priest and swings back. Release:
## it tolls: rings of gold, ivory and blue run out over the whole area, crosses ride the
## first; the bell swings on twice and is gone.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 2.2)
	if r:
		var back := -r.toward_camera() * 0.35
		T.show(r, T.bell(), Vector3.UP * 5.6 + back, 0.95, Vector3.ZERO, 0.0, duration + 0.02, {"yaw_cam": true, "travel": Vector3.UP * -1.0, "tw": Vector2(0, duration * 0.8), "ease": 2, "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.0, duration * 0.4, 0.0, duration, 0.5], "scale_curve": [0.0, 0.4, duration * 0.5, 1.0], "out": 0.0, "fin": 0.05, "fout": 0.01}, T.BODY)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.4)
	var r := c.root(T.ground(origin), 1.3, "Toll", T.ground(origin))
	if not r:
		return true
	var reach := float(skill.get("radius", 6.5))
	var top := Vector3.UP * 4.6 - r.toward_camera() * 0.35
	T.show(r, T.bell(), top, 0.95, Vector3.ZERO, 0.0, 1.2, {"yaw_cam": true, "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.5, 0.14, -0.42, 0.42, 0.34, 0.7, -0.2, 1.0, 0.08, 1.2, 0.0], "scale_curve": [0.0, 1.0, 0.08, 1.12, 0.2, 1.0, 1.0, 1.0, 1.2, 0.3], "fout": 0.12}, T.BODY)
	T.shock(r, Vector3.ZERO, reach, T.GOLD, 0.0, 0.55, 0.9)
	T.shock(r, Vector3.UP * 0.01, reach * 0.8, T.LAPIS, 0.13, 0.55, 0.7)
	T.printed(r, T.seal(), reach * 0.55, 0.0, 1.1, 0.35, {}, Vector3.ZERO, T.upright(r))
	T.flash(r, top - Vector3.UP * 1.5, 3.0, T.GOLD, 0.0, 0.3)
	if c.has(1):
		T.shock(r, top - Vector3.UP * 1.0, 2.6, T.IVORY, 0.0, 0.4, 0.6, 0.0, Vector3(-0.3, A.S.face_camera(r), 0))
		T.shock(r, Vector3.UP * 0.02, reach * 0.6, T.IVORY, 0.26, 0.5, 0.5)
	var fx := T.bits(c, r)
	fx.wave("cross", Vector3.UP * 0.3, reach * 0.92, 20, T.GOLD, 0.0, 0.7, 0.62, 0.35)
	fx.float_up("plus", Vector3.ZERO, 1.2, 7, T.JADE, 0.1, 0.9, 0.32, 1.7, 0.2, 0.6)
	fx.flush()
	T.light(r, Vector3.UP * 2.6, Color("ffdc8a"), 2.0, 8.0, 0.0, 0.5)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.65, "Hit", at + Vector3.BACK)
	T.hit(c, r, Vector3.ZERO, 0.9, "gold", T.GOLD, T.IVORY, 0.0, "spark", 6)
