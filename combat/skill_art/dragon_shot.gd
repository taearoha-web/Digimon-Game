extends RefCounted
## Archer Lv.90 "Dragon Shot": ten dragons on one string. Emerald dragons' heads fly out of the bow on long
## winding bodies of wind, one for each foe, and bite in a burst of jade fire.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.LEAF, "leaf", 1.7, 3, 0.3)
		P.thing(r, N.dragon(), r.stage(0.0, -0.9, 2.6), 1.9, A.along(r.toward_camera().cross(Vector3.UP) * -1.0 + Vector3.UP * 0.25), 0.0, duration + 0.02, N.JADE, {"grow": duration, "from": 0.2, "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.LEAF, 1.7)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var c := A.cast(parent, skill, from, seconds + 0.5, null, false)
	var made := P.fly(c, N.dragon(), from, to, seconds, 1.75 * size, N.JADE)
	var path: Vector3 = made[2]
	var t := c.root(from, seconds + 0.35, "Trail", from - (to - from)) if made[0] else null
	if t:
		P.card(t, P.coil(N.WIND, 0.3, 0.3, 2.2, 0.16, 1), Vector3.ZERO, Vector3(1.0, path.length(), 1.0), 0.0, seconds + 0.3, {"sweep": seconds, "tail": 0.7}, {"fout": 0.12}, A.along(path))
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.9, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 1.05, N.LEAF, 0.0, c.n(0, 4, 7))
	P.fires(r, P.circle(c.n(2, 3, 4), 0.7, -1.0), [0.0, 0.04, 0.02, 0.06], 1.15, N.WIND, 0.02, 0.6)
