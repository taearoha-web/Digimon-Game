extends RefCounted
## Archer Lv.60 "Perforation": the arrow that drills. A steel arrow spins inside a tight golden screw, goes
## clean through the foe and out behind him, three rings bursting round the hole.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.GOLD, "steel", 1.5, 1, 0.16)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.GOLD, 1.3)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var made := N.shot(parent, skill, from, to, seconds, size, "steel", N.GOLD, 2.8, 0.5)
	if made[1]:
		P.card(made[1], P.coil(N.GOLD, 0.7, 0.8, 5.0, 0.05, 2), Vector3.ZERO, Vector3(0.42, (made[2] as Vector3).length(), 0.42), 0.0, seconds + 0.3, {"sweep": seconds, "tail": 0.8}, {"fout": 0.1}, A.along(made[2]))
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var from := c.caster.global_position if is_instance_valid(c.caster) else at + Vector3.FORWARD
	var away := A.flat(at - from)
	var r := c.root(at, 0.9, "Hit", at - away)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 1.2, N.GOLD, 0.0, c.n(3, 7, 10), Vector3(0, 0.1, 1), 0.7)
	P.thing(r, N.arrow("steel"), Vector3(0, 0, -0.6), 2.8, Vector3(PI / 2, 0, 0), 0.0, 0.3, {}, {"travel": Vector3(0, 0, 3.4), "tw": Vector2(0, 0.12), "ease": 2, "fout": 0.14})
	for k in c.n(1, 3, 3):
		P.card(r, P.ring(N.GOLD, 0.1, 10, 0.2, 0.3, false), Vector3(0, 0, 0.5 + 0.8 * float(k)), 1.5 - 0.35 * float(k), 0.04 * float(k), 0.38, {"roll": 6}, {"grow": 0.14, "from": 0.2, "fout": 0.18}, Vector3(PI / 2, 0, 0))
