extends RefCounted
## Warrior Lv.60 "Triple Impact": the lion's paw. Three great claw marks rake the foe one, two, three,
## gold, crimson and gold, and the last one tears the ground open.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, W.lion(W.CRIMSON), r.stage(0.0, -0.6, 2.9), 0.6, 0.0, duration + 0.02, {"face": 2}, {"grow": duration, "from": 0.2, "fout": 0.02})
		W.ready(c, r, duration, W.GOLD)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.2000000000000002)
	var r := W.root(c, origin, center, 1.1, "Claws")
	if not r:
		return true
	var d := A.flat(center - origin).length()
	W.slash(r, W.CRIMSON, Vector3(0, 1.0, 0), 1.8, Vector3(-0.35, 0, 0.5), 0.0, 0.06, 0.42, -1.4, 1.2)
	for k in 3:
		P.cut(r, Vector3(0, 1.15, d) + Vector3((float(k) - 1.0) * 0.7, 0.12 * float(k % 2), 0), 4.0 if k == 1 else 3.3, W.CRIMSON if k == 1 else W.GOLD, -1.05 + PI, 0.07 * float(k), 0.05, 0.34, 0.36)
	P.hit(r, Vector3(0, 1.1, d), 1.05, W.GOLD, 0.15, c.n(3, 7, 11))
	W.smash(c, r, Vector3(0, 0, d), 1.9, W.GOLD, 0.14, 8)
	return true
