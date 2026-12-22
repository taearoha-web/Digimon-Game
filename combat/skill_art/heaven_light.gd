extends RefCounted
## Priest Lv.70 "Heaven Light" (8 m round the priest, heals): the great window. Wind-up: a rose
## window of stained glass wakes behind the priest and its picture spreads on the grass.
## Release: the window opens to its full size, its coloured light covers the whole area, and
## a shaft of light falls on every foe within.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func _window(r: K) -> Vector3:
	return Vector3.UP * 2.55 - r.toward_camera() * 0.7


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.6)
	if r:
		T.face(r, T.rose_window("great"), _window(r), 1.5, 0.0, duration + 0.02, {"pop": duration, "out": 0.0, "scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.01, "spin": Vector3(0, 0, 1.4), "priority": -1})
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.5)
	var rad := float(skill.get("radius", 8.0))
	var r := c.root(T.ground(origin), 1.4, "Window", T.ground(origin))
	if not r:
		return true
	T.face(r, T.rose_window("great"), _window(r), 1.75, 0.0, 0.85, {"scale_curve": [0.0, 0.85, 0.1, 1.1, 0.2, 1.0, 0.62, 1.0, 0.85, 0.1], "spin": Vector3(0, 0, 0.7), "priority": -1})
	T.pool(r, rad, T.LAPIS.hi, T.IVORY.hi, 0.0, 1.0, 0.3)
	T.printed(r, T.rose_window("light", 2, 12, 0.55), rad, 0.0, 1.05, 0.12, {"scale_curve": [0.0, 0.2, 0.14, 1.0], "fout": 0.4})
	T.shock(r, Vector3.UP * 0.02, rad, T.GOLD, 0.0, 0.5, 0.7)
	var fx := T.bits(c, r)
	for spot in A.foes(r, T.ground(origin), rad, c.n(2, 4, 7)):
		var at: Vector3 = r.to_local(spot)
		T.trail(r, at + Vector3(1.2, 8.0, 0), at, 1.1, T.GOLD.lo, T.IVORY.hi, 0.0, 0.07, 0.3)
		T.shock(r, at + Vector3.UP * 0.02, 1.6, T.GOLD, 0.05, 0.4)
	fx.float_up("plus", Vector3.ZERO, 1.4, 8, T.JADE, 0.1, 1.0, 0.36, 1.7, 0.3, 0.7)
	fx.float_up("star", Vector3.ZERO, rad * 0.75, 14, T.GOLD, 0.05, 1.0, 0.36, 1.5, 0.35, 0.4)
	fx.flush()
	T.light(r, Vector3.UP * 3.0, Color("ffe6b0"), 2.0, 9.0, 0.0, 0.5)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.65, "Hit", at + Vector3.BACK)
	T.hit(c, r, Vector3.ZERO, 0.95, "gold", T.GOLD, T.IVORY, 0.0, "star", 7)
