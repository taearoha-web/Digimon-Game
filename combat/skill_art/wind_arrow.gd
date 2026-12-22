extends RefCounted
## Archer Lv.1 "Wind Arrow": an arrow the wind itself carries. A teal arrow as long as a spear flies in a
## winding ribbon of wind; a small whirl spins the foe and hawk feathers fly.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.WIND, "wind", 1.35, 1, 0.16)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.WIND, 1.0)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var made := N.shot(parent, skill, from, to, seconds, size, "wind", N.WIND, 2.3, 0.5)
	if made[1]:
		P.card(made[1], P.coil(N.WIND, 0.5, 0.9, 1.6, 0.12, 2), Vector3.ZERO, Vector3(0.45, (made[2] as Vector3).length(), 0.45), 0.0, seconds + 0.25, {"sweep": seconds, "tail": 0.8}, {"spin": Vector3.ZERO, "fout": 0.1}, A.along(made[2]))
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.9, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 0.95, N.WIND, 0.0, c.n(3, 5, 8))
	N.gust(c, r, Vector3.ZERO, 1.2, N.WIND, N.HAWK)
