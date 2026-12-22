extends RefCounted
## Archer Lv.60 "Fierce Wind": the gale let off the string. A fan of teal arrows goes out on a bow wave of wind
## and every foe is spun in a small whirl.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.WIND, "wind", 1.5, 5, 0.24)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.WIND, 1.4)
	P.card(r, P.crescent(N.WIND, 1.0, -1.1, 1.1, 0.3, 0.8), Vector3(0, 0.7, 0), 1.6, 0.0, 0.4, {"sweep": 0.06}, {"scale_curve": [0.0, 1.0, 0.4, 3.2], "fout": 0.25})
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var made := N.shot(parent, skill, from, to, seconds, size, "wind", N.WIND, 2.1, 0.5)
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.9, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 0.85, N.WIND, 0.0, c.n(0, 3, 5))
	N.gust(c, r, Vector3.ZERO, 1.15, N.WIND, N.WIND)
