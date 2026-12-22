extends RefCounted
## Mage Lv.20 "Flame Wave": the fire runs out from him. Two walls of flame rise ring after ring from the mage's
## feet to the true edge of the skill, over a burning star circle.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.FIRE, 6, 2.1, false)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.3)
	var r := G.root(c, origin, center, 1.2, "Wave")
	if not r:
		return true
	var reach := float(skill.get("radius", 7.0))
	P.card(r, G.rune(G.FIRE, 6, 2, 0.03, 0.14), Vector3.UP * 0.05, reach, 0.0, 1.05, {}, {"grow": 0.16, "from": 0.25, "fout": 0.35, "spin": Vector3(0, 0.6, 0), "priority": -1})
	P.fires(r, P.circle(c.n(6, 8, 10), reach * 0.42, 0.0, 0.3), A.delays(10, 0.03), 1.2, G.FIRE, 0.0, 0.45)
	P.fires(r, P.circle(c.n(8, 12, 16), reach * 0.7), A.delays(16, 0.04), 1.6, G.FIRE, 0.06, 0.55)
	P.fires(r, P.circle(c.n(10, 16, 22), reach - 0.6, 0.0, 0.14), A.delays(22, 0.05), 1.9, G.FIRE, 0.13, 0.75)
	P.sparks(r, Vector3.UP * 0.6, 0.4, G.FIRE, 0.0, c.n(0, 9, 14), 14.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	G.struck(parent, skill, at, G.FIRE, 0.85, 0)
