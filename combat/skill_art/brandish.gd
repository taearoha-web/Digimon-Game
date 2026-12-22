extends RefCounted
## Warrior Lv.90 "Brandish": the king's flourish. Two enormous crescents, crimson then gold, sweep across the
## whole front one after the other, the foe is cut through the middle and the arc on the ground burns.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.crescent(W.CRIMSON, 1.0, 1.4, 3.6, 0.3, 0.6), Vector3(0, 1.1, 0), 1.7, 0.0, duration + 0.02, {"sweep": duration}, {"fout": 0.02}, Vector3(0, 0, -0.2))
		W.ready(c, r, duration, W.CRIMSON, 1.3)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.2000000000000002)
	var r := W.root(c, origin, center, 1.1, "Flourish")
	if not r:
		return true
	var d := maxf(2.0, A.flat(center - origin).length())
	var reach := 3.5
	var at := Vector3(0, 1.0, d - reach + 0.45)
	W.slash(r, W.CRIMSON, at, reach, Vector3(-0.5, 0, 0.16), 0.0, 0.08, 0.46, -1.75, 1.75, 0.9, 4.2)
	W.slash(r, W.GOLD, at + Vector3.UP * 0.3, reach * 0.94, Vector3(-0.5, 0, -0.2), 0.1, 0.08, 0.36, 1.75, -1.75, 0.9, 4.0)
	P.cut(r, Vector3(0, 1.15, d), 3.8, W.GOLD, 0.16, 0.02, 0.06, 0.34, 0.3)
	P.hit(r, Vector3(0, 1.15, d), 1.35, W.GOLD, 0.05, c.n(4, 8, 13))
	var spots := []
	for i in c.n(0, 6, 9):
		var a := lerpf(-1.1, 1.1, float(i) / 8.0)
		spots.append(Vector3(sin(a) * reach, 0, at.z + cos(a) * reach))
	P.fires(r, spots, A.delays(9, 0.12), 0.95, W.FIRE, 0.08, 0.7)
	P.card(r, P.cracks(W.FIRE, 7, 6), Vector3(0, 0.05, d), 2.3, 0.04, 0.95, {}, {"grow": 0.08, "from": 0.3, "fout": 0.4, "priority": -1})
	return true
