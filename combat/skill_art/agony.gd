extends RefCounted
## Mage Lv.5 "Agony": a ghost sent to wail. A violet skull flies out of the circle with its flame streaming
## behind, and screams over the foe in rings.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.VOID, 5, 1.4, true)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := G.root(c, origin, center, 0.6, "Release")
	if not r:
		return true
	G.release(c, r, G.VOID, 1.0)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var c := A.cast(parent, skill, from, seconds + 0.5, null, false)
	return P.fly(c, G.skull(G.VOID), from, to, seconds, 0.62 * size, {"face": 2}, G.VOID, 0.8, {}, true)[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.9, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.hit(r, Vector3.ZERO, 0.95, G.VOID, 0.0, c.n(2, 4, 7))
	P.card(r, G.skull(G.VOID), Vector3(0, 2.1, 0), 0.75, 0.04, 0.6, {"face": 2, "near": 0.5}, {"scale_curve": [0.0, 0.5, 0.1, 1.2, 0.2, 1.0, 0.3, 1.1, 0.4, 1.0], "travel": Vector3(0, 0.5, 0), "fout": 0.22, "priority": 2})
	P.shock(r, Vector3(0, -1.0, 0), 1.6, G.VOID, 0.03, 0.45, 0.09, 12, 0.24, 0.3)
