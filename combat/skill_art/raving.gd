extends RefCounted
## Warrior Lv.1 "Raving": the lion's first rage. Two quick crescents cross over the foe in an X, gold
## then crimson, and the crossing bursts in a comic star.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	W.ready(c, r, duration + 0.05, W.GOLD, 0.8)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := W.root(c, origin, center, 0.6, "Cut")
	if not r:
		return true
	var d := A.flat(center - origin).length()
	var at := Vector3(0, 1.1, d)
	W.slash(r, W.GOLD, Vector3(0, 0.95, 0), 1.5, Vector3(-0.35, 0, 0.5), 0.0, 0.06, 0.4, -1.3, 1.1)
	P.cut(r, at, 3.2, W.GOLD, -0.75, 0.0)
	P.cut(r, at, 3.2, W.CRIMSON, 0.75 + PI, 0.09)
	P.hit(r, Vector3(0, 1.1, d), 0.8, W.GOLD, 0.02, c.n(3, 5, 8))
	return true
