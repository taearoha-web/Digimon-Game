extends RefCounted
## Archer Lv.10 "Arrow of Rage": three angry arrows at once. The bow fans three burning arrows and each lands
## in a burst of fire with flames left standing at the foe's feet.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.FIRE, "fire", 1.35, 3, 0.3)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.FIRE, 1.2)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var made := N.shot(parent, skill, from, to, seconds, size, "fire", N.FIRE, 2.1, 0.6)
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.9, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 1.0, N.FIRE, 0.0, c.n(2, 4, 7))
	P.fires(r, P.circle(c.n(2, 3, 4), 0.6, -1.0), [0.0, 0.05, 0.02, 0.07], 0.95, N.FIRE, 0.02, 0.6)
