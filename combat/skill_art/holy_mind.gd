extends RefCounted
## Priest Lv.20 "Holy Mind": three hoops of vow close round the foe (slow). Wind-up: a halo
## turns over the hand. Release: a ring with a star in it flies out; at the hit three hoops
## of lapis hemmed in gold drop round the foe and draw tight, a seal holding under it.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.2)
	if r:
		T.show(r, T.hoop(), r.to_local(c.hand()) + Vector3.UP * 0.5, 0.5, Vector3(0.25, 0, 0.2), 0.0, duration + 0.04, {"pop": duration * 0.7, "out": 0.02, "spin": Vector3(0, 8.0, 0)})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.4)
	var r := c.toward(origin, center, 0.35, "Loose")
	if r:
		T.glint(r, r.to_local(c.hand()) + Vector3.UP * 0.4, 0.7, T.LAPIS)
		T.shock(r, Vector3.ZERO, 1.5, T.LAPIS, 0.0, 0.35)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	var c := T.cast(parent, skill, from, seconds + 0.5, null, false)
	return T.fly(c, from, to, seconds, T.hoop(), 0.55, [T.LAPIS.edge, T.LAPIS.hi], 0.8, {"roll": 0.3})


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 1.2, "Hit", at + Vector3.BACK)
	if not r:
		return
	var foot := Vector3.UP * -at.y
	for k in c.n(1, 2, 3):
		var tilt := [0.16, -0.14, 0.1][k] as float
		T.show(r, T.hoop(), foot + Vector3.UP * (0.3 + 0.62 * float(k)), [1.0, 0.86, 0.72][k], Vector3(tilt, 0, -tilt), 0.03 * float(k), 1.05 - 0.05 * float(k),
			{"spin": Vector3(0, 5.0 if k % 2 == 0 else -5.0, 0), "scale_curve": [0.0, 2.3, 0.16, 0.92, 0.24, 1.0, 0.85, 1.0, 1.0, 1.5], "fin": 0.04, "fout": 0.14})
	T.printed(r, T.seal(), 1.5, 0.02, 1.05, -0.6, {}, foot, T.upright(r))
	T.shock(r, foot, 2.0, T.LAPIS, 0.1, 0.4)
	T.hit(c, r, Vector3.ZERO, 0.9, "lapis", T.LAPIS, T.IVORY, 0.0, "star", 7)
