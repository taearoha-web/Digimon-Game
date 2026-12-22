extends RefCounted
## Archer Lv.90 "Spirit of the Wind": the archer grows the wind's own wings. Great teal wings open behind him,
## the wind climbs round him in ribbons and lifts a crown of feathers.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(N.WIND, 0.05, 14, 0.26, 0.34, true, 0.3), Vector3.UP * 0.05, 2.1, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 3.0, 0)})
		P.gather(r, Vector3(0, 1.2, 0), 2.4, N.WIND, 0.0, duration, c.n(4, 8, 12), 0.26)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.5)
	var r := N.root(c, origin, center, 1.4, "Wings")
	if not r:
		return true
	P.card(r, P.ring(N.WIND, 0.05, 14, 0.26, 0.34, true, 0.4), Vector3.UP * 0.05, 2.1, 0.0, 1.25, {}, {"spin": Vector3(0, 2.0, 0), "fout": 0.35})
	P.card(r, P.wings(N.WIND, 8), r.stage(0.0, -0.45, 1.35), 2.3, 0.0, 1.15, {"face": 2}, {"scale_curve": [0.0, 0.25, 0.16, 1.14, 0.28, 1.0, 0.5, 0.93, 0.7, 1.04], "fout": 0.25, "priority": -1})
	P.card(r, P.coil(N.WIND, 1.0, 0.75, 1.5, 0.1, 2), Vector3.UP * 0.05, Vector3(1.35, 3.0, 1.35), 0.04, 0.9, {"sweep": 0.3, "tail": 1.7}, {"spin": Vector3(0, 7.0, 0), "fout": 0.2})
	P.card(r, P.glint(N.WIND), Vector3(0, 3.0, 0), 1.3, 0.08, 0.45, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.2, "life": 0.45}, {"priority": 3})
	N.plumage(r, Vector3(0, 1.8, 0), 1.8, N.WIND, 0.1, c.n(0, 7, 11), false, 1.1)
	return true
