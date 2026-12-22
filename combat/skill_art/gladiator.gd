extends RefCounted
## Warrior Lv.100 "Gladiator": the last duel. A ring of champions' swords fences the warrior and his foe in on
## a crimson arena; gold and crimson cross on the foe in a giant X, then the great sword falls and splits the sand.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		var mid := Vector3(0, 0, A.flat(aim - origin).length() * 0.5)
		P.card(r, P.ring(W.CRIMSON, 0.035, 24, 0.09, 0.0, true, 0.3), mid + Vector3.UP * 0.05, 4.4, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.4, "fout": 0.02})
		W.arena(c, r, mid, 4.0, 0.0, duration + 0.02, 0.0)
		P.card(r, W.lion(W.CRIMSON), r.stage(0.0, -0.9, 3.2), 0.9, 0.0, duration + 0.02, {"face": 2}, {"grow": duration, "from": 0.2, "fout": 0.02})
		P.gather(r, Vector3(0, 1.2, 0), 2.2, W.CRIMSON, 0.0, duration, c.n(4, 8, 12), 0.28)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.7)
	var r := W.root(c, origin, center, 1.6, "Duel")
	if not r:
		return true
	var d := maxf(1.6, A.flat(center - origin).length())
	var mid := Vector3(0, 0, d * 0.5)
	P.card(r, P.ring(W.CRIMSON, 0.035, 24, 0.09, 0.0, true, 0.35), mid + Vector3.UP * 0.05, 4.4, 0.0, 1.5, {}, {"fout": 0.4, "priority": -1})
	W.arena(c, r, mid, 4.0, 0.0, 1.5, -1.0)
	var at := Vector3(0, 1.2, d)
	W.slash(r, W.CRIMSON, Vector3(0, 1.0, 0), 2.2, Vector3(-0.45, 0, 0.3), 0.0, 0.07, 0.46, -1.6, 1.5, 0.9)
	P.cut(r, at, 5.0, W.GOLD, -0.7, 0.0, 0.06, 0.34, 0.34)
	P.cut(r, at, 5.0, W.CRIMSON, 0.7 + PI, 0.07, 0.06, 0.34, 0.34)
	P.hit(r, at, 1.5, W.GOLD, 0.04, c.n(4, 9, 14))
	P.thing(r, W.sword("crimson"), Vector3(2.9, 1.5, d - 0.35), 5.0, Vector3(0, 0, 1.95), 0.17, 0.65, {"glow": Color("ff9a50")}, {"rot_curve": [0.0, -1.5, 0.07, 0.06, 0.13, 0.0], "rot_axis": Vector3.BACK, "fout": 0.2, "fin": 0.005})
	P.card(r, P.crescent(W.CRIMSON, 1.0, -0.2, -2.1, 0.34, 0.7), Vector3(2.9, 1.5, d - 0.3), 4.9, 0.17, 0.36, {"sweep": 0.07, "tail": 3.4}, {"fout": 0.12, "priority": 1}, Vector3(-PI / 2, 0, 0))
	W.smash(c, r, Vector3(0, 0, d), 3.4, W.FIRE, 0.23, 18)
	P.fires(r, P.circle(c.n(0, 6, 9), 2.2, 0.0, 0.3).map(func(p: Vector3) -> Vector3: return p + Vector3(0, 0, d)), A.delays(9, 0.12), 1.0, W.FIRE, 0.25, 0.8)
	return true
