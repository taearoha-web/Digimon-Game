extends RefCounted
## Mage Lv.60 "Slow Speed": time itself is stopped. A great clock is written on the ground under the foes, its
## hands whirl and stick, and ghost stars hang over everyone caught in the hour.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.ARCANE, 6, 1.8, true)
		var at := r.to_local(Vector3(aim.x, origin.y, aim.z))
		P.card(r, G.clock(G.ARCANE), at + Vector3.UP * 0.06, float(skill.get("radius", 7.0)), 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "priority": -1})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.7)
	var r := G.root(c, center, center, 1.6, "Clock")
	if not r:
		return true
	var reach := float(skill.get("radius", 7.0))
	P.card(r, G.clock(G.ARCANE), Vector3.UP * 0.06, reach, 0.0, 1.45, {}, {"fout": 0.4, "priority": -1})
	P.card(r, G.clock_hand(G.HOLY), Vector3.UP * 0.1, reach * 0.84, 0.0, 1.35, {}, {"rot_curve": [0.0, 0.0, 0.12, -3.2, 0.3, -5.2, 0.55, -5.9, 0.62, -5.82, 0.72, -5.88], "rot_axis": Vector3.UP, "fout": 0.35})
	P.card(r, G.clock_hand(G.HOLY), Vector3.UP * 0.12, reach * 0.55, 0.0, 1.35, {}, {"rot_curve": [0.0, 1.0, 0.3, -0.6, 0.55, -1.0, 0.62, -0.95, 0.72, -1.0], "rot_axis": Vector3.UP, "fout": 0.35})
	P.shock(r, Vector3.ZERO, reach, G.ARCANE, 0.0, 0.5, 0.03, 24, 0.07, 0.0)
	for foe in P.foes(r, parent, center, reach, c.n(2, 5, 7)):
		P.card(r, G.rune(G.ARCANE, 6, 2, 0.09, 0.0), foe + Vector3(0, 0.55, 0), 0.95, 0.03, 1.0, {}, {"scale_curve": [0.0, 1.7, 0.14, 1.0], "spin": Vector3(0, -2.0, 0), "fout": 0.3})
	P.sparks(r, Vector3.UP * 0.5, 0.34, G.HOLY, 0.0, c.n(0, 7, 10), 10.0)
	return true
