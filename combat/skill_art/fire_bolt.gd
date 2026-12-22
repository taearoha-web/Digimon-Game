extends RefCounted
## Mage Lv.1 "Fire Bolt": a true ball of fire. A burning comet leaves the star circle before the staff and
## bursts on the foe in a comic star, a tongue of flame left on him.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.FIRE, 5, 1.4, true)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := G.root(c, origin, center, 0.6, "Release")
	if not r:
		return true
	G.release(c, r, G.FIRE, 1.0)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var c := A.cast(parent, skill, from, seconds + 0.5, null, false)
	return P.fly(c, P.comet(G.FIRE), from, to, seconds, 1.9 * size, {}, G.FIRE, 0.4, {}, true)[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.9, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 1.1, G.FIRE, 0.0, c.n(3, 5, 8))
	P.fires(r, P.circle(c.n(2, 3, 4), 0.5, -1.0), [0.0, 0.05, 0.02, 0.07], 1.05, G.FIRE, 0.02, 0.6)
