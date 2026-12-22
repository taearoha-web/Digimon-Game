extends RefCounted
## Archer Lv.30 "Scout Hawk": the hawk goes up. A great hawk opens its wings over the archer, feathers falling,
## and a ring of wind marks the ground it watches.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(N.HAWK, 0.05, 14, 0.24, 0.3), Vector3.UP * 0.05, 1.7, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 2.0, 0)})
		P.card(r, P.bird(N.HAWK), Vector3(0, 1.3, 0), 0.7, 0.0, duration + 0.02, {"face": 2}, {"grow": duration, "from": 0.2, "travel": Vector3(0, 0.8, 0), "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.4)
	var r := N.root(c, origin, center, 1.3, "Hawk")
	if not r:
		return true
	P.card(r, P.ring(N.HAWK, 0.05, 14, 0.24, 0.3, true, 0.35), Vector3.UP * 0.05, 1.8, 0.0, 1.1, {}, {"spin": Vector3(0, 1.5, 0), "fout": 0.3})
	var at := r.stage(0.0, -1.3, 0.0)
	P.card(r, P.bird(N.HAWK), at + Vector3.UP * 1.9, 1.4, 0.0, 1.15, {"face": 2}, {"travel": Vector3(0, 1.3, 0), "tw": Vector2(0, 0.25), "ease": 2, "scale_curve": [0.0, 0.5, 0.12, 1.15, 0.2, 1.0, 0.42, 0.93, 0.62, 1.04, 0.85, 0.95], "fout": 0.3})
	N.plumage(r, at + Vector3.UP * 2.6, 1.2, N.HAWK, 0.12, c.n(0, 6, 9), false, 1.0)
	return true
