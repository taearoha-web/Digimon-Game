extends RefCounted
## Defender Lv.1 "Shield Bash": the shield's face. Wind-up: a heater shield of lapis and gold
## draws back beside the defender. Release: it is driven into the foe on a wedge of blue, a
## comic burst behind it.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.0)
	if r:
		T.show(r, T.shield("cross"), Vector3(0.55, 1.05, 0.55), 0.62, Vector3.ZERO, 0.0, duration + 0.02, {"travel": Vector3(0, 0, -0.9), "tw": Vector2(0, duration), "ease": 2, "scale_curve": [0.0, 0.3, duration * 0.5, 1.0], "fout": 0.01})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.8)
	var r := c.root(T.ground(center), 0.7, "Bash", T.ground(origin))
	if not r:
		return true
	var way := T.ground(origin).distance_to(T.ground(center))
	T.trail(r, Vector3(0, 0.95, -way + 0.4), Vector3(0, 0.95, -0.4), 1.15, T.LAPIS.lo, T.ICE.hi, 0.0, 0.05, 0.16)
	T.show(r, T.shield("cross"), Vector3(0, 1.0, -way * 0.6), 0.9, Vector3.ZERO, 0.0, 0.4, {"travel": Vector3(0, 0, way * 0.6 - 0.45), "tw": Vector2(0, 0.05), "ease": 1, "scale_curve": [0.0, 0.8, 0.06, 1.18, 0.14, 1.0, 0.28, 1.0, 0.4, 0.3], "fout": 0.06, "priority": 2})
	T.hit(c, r, Vector3(0, 1.1, 0.25), 1.6, "goldice", T.GOLD, T.ICE, 0.03, "spark", 9)
	T.shock(r, Vector3.ZERO, 1.9, T.LAPIS, 0.03, 0.38)
	return true


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # the blow is the hit
