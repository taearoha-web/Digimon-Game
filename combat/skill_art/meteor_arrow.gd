extends RefCounted
## Archer Lv.50 "Meteor Arrow": an arrow with a falling star for a head. It comes down burning on the foe, rock
## and fire burst out of the crater.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.FIRE, "fire", 1.6, 1, 0.16)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.FIRE, 1.5)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var made := N.shot(parent, skill, from, to, seconds, size, "fire", N.FIRE, 2.9, 0.9)
	if made[0]:
		P.card(made[0], P.comet(N.FIRE), Vector3.ZERO, Vector3(2.2, 3.2, 2.2) * size, 0.0, seconds + 0.02, {}, {"travel": made[2], "tw": Vector2(0, seconds), "fin": 0.01, "fout": 0.02, "priority": 1, "from": 1.0}, A.along(made[2]))
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 1.1, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 1.7, N.FIRE, 0.0, c.n(4, 8, 12))
	P.shock(r, Vector3(0, -1.0, 0), 2.7, N.FIRE, 0.0, 0.5, 0.08, 16, 0.2, 0.15)
	P.card(r, P.cracks(N.FIRE, 8, 4), Vector3(0, -0.95, 0), 2.4, 0.0, 0.95, {}, {"grow": 0.08, "from": 0.3, "fout": 0.4, "priority": -1})
	P.fires(r, P.circle(c.n(3, 6, 8), 1.2, -1.0), A.delays(8, 0.1), 1.5, N.FIRE, 0.02, 0.75)
	P.dust(r, Vector3(0, -1.0, 0), 0.9, c.n(0, 5, 8), N.DUST, 0.02, 0.6, 0.6, 4.0)
