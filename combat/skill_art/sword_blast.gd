extends RefCounted
## Warrior Lv.20 "Sword Blast": the cut that leaves the sword. A great golden crescent flies off the
## blade, a crimson one at its heart, and bursts on the foe.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	W.ready(c, r, duration + 0.05, W.GOLD, 1.2)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.6)
	var r := W.root(c, origin, center, 0.5, "Swing")
	W.slash(r, W.CRIMSON, Vector3(0, 1.0, 0), 1.7, Vector3(0, 0, 0.75), 0.0, 0.06, 0.45, -1.4, 1.4, 0.5, 2.4)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var c := A.cast(parent, skill, from, seconds + 0.5, null, false)
	var made := P.fly(c, P.wave(W.GOLD, 0.62), from, to, seconds, 1.75 * size, {}, W.CRIMSON, 0.9, {"rot": 0.0}, true)
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.8, "Hit", at + Vector3.BACK)
	P.hit(r, Vector3.ZERO, 1.25, W.GOLD, 0.0, c.n(3, 7, 10))
	P.card(r, P.ring(W.CRIMSON, 0.14, 0, 0.2, 0.0, false), Vector3(0, -1.0, 0), 1.7, 0.0, 0.35, {}, {"grow": 0.25, "from": 0.2, "fout": 0.16})
