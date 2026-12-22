extends RefCounted
## Archer Lv.90 "Lightning Arrow": the arrow calls the thunder after it. A storm arrow strikes and a trunk of
## violet-gold lightning falls on the same spot, the ground split and crackling round it.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.STORM, "storm", 1.65, 1, 0.16)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.STORM, 1.5)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var made := N.shot(parent, skill, from, to, seconds, size, "storm", N.STORM, 2.9, 0.8)
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 1.0, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.card(r, P.bolt(N.STORM, 1, 2), Vector3(0, -1.0, 0), Vector3(8.5, 9.5, 8.5), 0.0, 0.42, {"face": 1, "sweep": 0.05, "near": 0.4}, {"fout": 0.16, "priority": 2, "curves": {"gain": [0.0, 1.5, 0.12, 1.0, 0.16, 1.5, 0.24, 1.0]}})
	P.card(r, P.bolt(N.STORM, 5, 2), Vector3(0.35, -1.0, 0.1), Vector3(6.0, 8.0, 6.0), 0.13, 0.3, {"face": 1, "sweep": 0.05, "near": 0.4}, {"fout": 0.14, "priority": 2})
	P.hit(r, Vector3.ZERO, 1.6, N.STORM, 0.0, c.n(4, 8, 13))
	P.shock(r, Vector3(0, -1.0, 0), 2.8, N.STORM, 0.0, 0.5, 0.06, 18, 0.18, 0.0)
	P.card(r, P.cracks(N.STORM, 9, 6), Vector3(0, -0.95, 0), 2.6, 0.0, 0.9, {}, {"grow": 0.06, "from": 0.4, "fout": 0.4, "priority": -1})
