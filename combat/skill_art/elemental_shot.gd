extends RefCounted
## Archer Lv.5 "Elemental Shot": three elements on one string. A golden arrow flies with fire, ice and thunder
## in its wake; on the foe a tongue of flame, a burst of ice and a bolt go off together.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.GOLD, "gold", 1.35, 1, 0.16)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.GOLD, 1.0)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var made := N.shot(parent, skill, from, to, seconds, size, "gold", N.GOLD, 2.3, 0.5)
	if made[1]:
		var path: Vector3 = made[2]
		var k := 0
		for pal in [N.FIRE, N.FROST, N.STORM]:
			var a := TAU * float(k) / 3.0
			var side := (Basis.from_euler(A.along(path)) * Vector3(sin(a), 0, cos(a))) * 0.42
			P.card(made[1], P.trail(pal, 1.0), side, Vector3(0.3, path.length(), 0.3), 0.0, seconds + 0.2, {"sweep": seconds, "tail": 0.6}, {"fout": 0.1}, A.along(path))
			k += 1
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.9, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 0.9, N.GOLD, 0.0, 0)
	P.fires(r, [Vector3(-0.6, -1.0, 0.15), Vector3(-0.95, -1.0, -0.1)], [0.0, 0.05], 1.5, N.FIRE, 0.0, 0.55)
	P.card(r, P.bolt(N.STORM, 2), Vector3(0.1, -1.0, 0.0), Vector3(4.4, 4.6, 4.4), 0.03, 0.3, {"face": 1, "sweep": 0.05, "near": 0.5}, {"fout": 0.12, "priority": 3})
	P.sparks(r, Vector3(0.5, 0, 0), 0.34, N.FROST, 0.0, c.n(3, 5, 8), 7.0)
	P.sparks(r, Vector3(-0.4, 0, 0), 0.28, N.FIRE, 0.03, c.n(0, 4, 6), 6.0)
