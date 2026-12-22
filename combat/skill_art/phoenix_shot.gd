extends RefCounted
## Archer Lv.60 "Phoenix Shot": the arrow is a phoenix. A bird of fire leaves the bow, its long tail burning
## behind it, and folds its wings over the foe in a blaze of feathers.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.FIRE, "fire", 1.5, 1, 0.16)
		P.card(r, P.bird(N.FIRE, true), r.stage(0.0, -0.9, 2.9), 0.75, 0.0, duration + 0.02, {"face": 2}, {"grow": duration, "from": 0.2, "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.FIRE, 1.3)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var c := A.cast(parent, skill, from, seconds + 0.5, null, false)
	return P.fly(c, P.bird(N.FIRE, true), from, to, seconds, 1.5 * size, {}, N.FIRE, 0.7, {}, true)[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 1.1, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 1.2, N.FIRE, 0.0, c.n(3, 6, 9))
	P.card(r, P.bird(N.FIRE, true), Vector3(0, 1.7, 0), 1.45, 0.03, 0.75, {"face": 2, "near": 0.6}, {"scale_curve": [0.0, 0.4, 0.1, 1.15, 0.2, 1.0], "travel": Vector3(0, 1.3, 0), "tw": Vector2(0.1, 0.75), "ease": 1, "fout": 0.25, "priority": 2})
	P.fires(r, P.circle(c.n(3, 5, 7), 0.95, -1.0), A.delays(7, 0.1), 1.2, N.FIRE, 0.02, 0.7)
	N.plumage(r, Vector3.UP * 0.4, 1.4, N.FIRE, 0.05, c.n(0, 5, 8))
