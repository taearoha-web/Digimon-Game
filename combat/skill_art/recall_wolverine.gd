extends RefCounted
## Archer Lv.60 "Recall Wolverine": the pack comes to the call. A snarling wolverine's head rears over the
## archer, and the ground is clawed open where each beast steps out.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(N.LEAF, 0.06, 14, 0.24, 0.3), Vector3.UP * 0.05, 1.9, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 1.4, 0)})
		P.card(r, N.beast(N.HAWK), r.stage(0.0, -0.9, 3.0), 0.7, 0.0, duration + 0.02, {"face": 2}, {"grow": duration, "from": 0.2, "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.3)
	var r := N.root(c, origin, center, 1.2, "Call")
	if not r:
		return true
	P.card(r, P.ring(N.LEAF, 0.06, 14, 0.24, 0.3, true, 0.35), Vector3.UP * 0.05, 1.9, 0.0, 0.9, {}, {"spin": Vector3(0, 0.8, 0), "fout": 0.3})
	P.card(r, N.beast(N.HAWK), r.stage(0.0, -0.9, 3.1), 1.3, 0.0, 0.9, {"face": 2}, {"scale_curve": [0.0, 0.5, 0.1, 1.15, 0.2, 1.0, 0.3, 1.08, 0.42, 1.0], "fout": 0.25})
	P.gates(c, 1.0, func(g: P.K, k: int) -> void:
		P.card(g, P.cracks(N.LEAF, 6, 3 + k), Vector3.UP * 0.06, 1.7, 0.0, 0.9, {}, {"grow": 0.08, "from": 0.3, "fout": 0.35, "priority": -1})
		for q in 3:
			P.cut(g, Vector3(0.45 * (float(q) - 1.0), 0.9, 0), 1.9, N.LEAF, -1.05, 0.04 * float(q), 0.05, 0.25, 0.26)
		P.dust(g, Vector3.ZERO, 0.6, c.n(0, 5, 7), N.DUST, 0.0, 0.5, 0.6, 3.0))
	return true
