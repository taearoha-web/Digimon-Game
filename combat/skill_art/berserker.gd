extends RefCounted
## Warrior Lv.60 "Berserker": the beast let out. A crimson lion of fire rears over the warrior, his mane
## burning in a ring round him, and the ground under him cracks red.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.cracks(W.FIRE, 8, 2), Vector3.UP * 0.05, 2.0, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02})
		P.gather(r, Vector3(0, 1.2, 0), 2.2, W.FIRE, 0.0, duration, c.n(4, 8, 12), 0.28)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.4000000000000001)
	var r := W.root(c, origin, center, 1.3, "Beast")
	if not r:
		return true
	P.card(r, P.cracks(W.FIRE, 8, 2), Vector3.UP * 0.05, 2.0, 0.0, 1.2, {}, {"fout": 0.4, "priority": -1})
	P.card(r, P.ring(W.CRIMSON, 0.06, 18, 0.3, 0.3, false, 0.35), Vector3.UP * 0.06, 2.1, 0.0, 1.1, {}, {"grow": 0.14, "from": 0.4, "spin": Vector3(0, -1.6, 0), "fout": 0.3})
	P.card(r, W.lion(W.FIRE, W.CRIMSON, Color("fff6b0")), r.stage(0.0, -1.0, 3.2), 1.45, 0.0, 1.05, {"face": 2, "pop": 0.14, "shrink": 0.18, "life": 1.05}, {"scale_curve": [0.0, 1.0, 0.2, 1.12, 0.32, 1.0, 0.44, 1.08, 0.6, 1.0]})
	P.fires(r, P.halo(r, c.n(4, 6, 8), 1.45), A.delays(8, 0.14), 1.15, W.FIRE, 0.0, 0.95)
	P.sparks(r, Vector3(0, 0.8, 0), 0.34, W.FIRE, 0.04, c.n(0, 7, 11), 6.0, Vector3.UP, 0.7, 0.7, 3.0)
	return true
