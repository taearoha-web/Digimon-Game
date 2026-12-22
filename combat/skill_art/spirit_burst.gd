extends RefCounted
## Mage Lv.80 "Spirit Burst": every spirit at once. A colossal eight-pointed star opens on the ground to the edge
## of the skill and violet spirits tear out of the mage in all directions.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.ARCANE, 8, 2.4, false)
		P.card(r, P.hit_star(G.ARCANE, 8), Vector3(0, 2.9, 0), 0.8, 0.0, duration + 0.02, {"face": 2, "roll": 2.0, "life": 3.0}, {"grow": duration, "from": 0.1, "fout": 0.02, "priority": 2})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.4)
	var r := G.root(c, origin, center, 1.3, "Burst")
	if not r:
		return true
	var reach := float(skill.get("radius", 9.0))
	P.card(r, G.rune(G.ARCANE, 8, 3, 0.03, 0.2), Vector3.UP * 0.05, reach, 0.0, 1.1, {}, {"grow": 0.12, "from": 0.2, "fout": 0.4, "spin": Vector3(0, 0.5, 0), "priority": -1})
	G.spirits(r, Vector3.UP * 0.9, c.n(8, 12, 16), G.ARCANE, 0.0, 1.6, reach * 0.8, 0.62)
	P.card(r, P.hit_star(G.ARCANE, 12), Vector3(0, 2.9, 0), 1.7, 0.0, 0.32, {"face": 2, "pop": 0.08, "shrink": 0.5, "life": 0.36, "roll": 0.6}, {"priority": 2, "fout": 0.05})
	P.shock(r, Vector3.ZERO, reach, G.VOID, 0.03, 0.6, 0.035, 26, 0.1, 0.2)
	P.shock(r, Vector3.ZERO, reach * 0.7, G.ARCANE, 0.13, 0.55, 0.035, 26, 0.1, -0.2)
	P.sparks(r, Vector3.UP * 0.9, 0.42, G.HOLY, 0.0, c.n(0, 9, 14), 14.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	G.struck(parent, skill, at, G.ARCANE, 1.0, 6)
