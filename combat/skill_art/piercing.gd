extends RefCounted
## Warrior Lv.60 "Piercing": the thrown sword that does not stop. A great steel sword darts from foe to foe,
## a gold trail stitched through all of them and a star at every wound.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.thing(r, W.sword(), W.hand(c, r) + Vector3(0, 0, -0.9), 1.9, Vector3(PI / 2, 0, 0), 0.0, duration + 0.02, {}, {"grow": duration * 0.7, "from": 0.2, "fout": 0.01, "travel": Vector3(0, 0, -0.4)})
		W.ready(c, r, duration, W.GOLD)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := W.root(c, origin, center, 0.6, "Throw")
	if not r:
		return true
	var h := W.hand(c, r)
	P.card(r, P.ring(W.GOLD, 0.12, 10, 0.25, 0.1, false), h + Vector3(0, 0, 0.5), 1.1, 0.0, 0.3, {}, {"grow": 0.2, "from": 0.2, "fout": 0.14}, Vector3(PI / 2, 0, 0))
	P.sparks(r, h, 0.26, W.GOLD, 0.0, c.n(0, 5, 8), 7.0, Vector3(0, 0, 1), 0.5)
	return true


static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var c := A.cast(parent, skill, from, 0.0, null, false)
	var r := c.root(from, 0.6, "Link", from - (to - from))
	if not r:
		return
	var path := r.to_local(to)
	var angles := A.along(path)
	P.card(r, P.trail(W.GOLD, 1.0), Vector3.ZERO, Vector3(0.9, path.length(), 0.9), 0.0, 0.5, {"sweep": 0.06, "tail": 6.0, "near": 0.6}, {"fout": 0.14, "priority": 1}, angles)
	P.thing(r, W.sword(), -path.normalized() * 1.7, 2.4, angles, 0.0, 0.34, {}, {"travel": path + path.normalized() * 0.3, "tw": Vector2(0, 0.06), "fout": 0.16, "priority": 2})
	P.hit(r, path, 0.75, W.GOLD, 0.03, c.n(0, 4, 6), path.normalized(), 0.6)


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # the link draws its own wound
