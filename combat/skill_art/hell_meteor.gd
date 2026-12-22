extends RefCounted
## Mage Lv.90 "Hell Meteor": hell drops its gate. A monstrous rock with two smaller ones beside it falls on a
## nine-pointed seal, and a skull of fire laughs up out of the crater.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.FIRE, 9, 2.3, true)
		P.card(r, G.skull(G.FIRE), r.stage(0.0, -0.9, 3.0), 0.75, 0.0, duration + 0.02, {"face": 2}, {"grow": duration, "from": 0.2, "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 2.1)
	var r := G.root(c, center, center, 2, "Hell")
	if not r:
		return true
	var land := impact_delay
	var reach := float(skill.get("radius", 9.0))
	G.fall(r, Vector3.ZERO, 1.75, land, 0.52, Vector3(3.0, 10.5, -3.5))
	P.card(r, G.rune(G.FIRE, 9, 4), Vector3.UP * 0.05, reach * 0.62, 0.0, land, {}, {"grow": land * 0.6, "from": 0.2, "spin": Vector3(0, 1.4, 0), "fout": 0.05, "priority": -1})
	P.card(r, P.hit_star(G.FIRE, 13), Vector3(0, 1.2, 0), 3.4, land, 0.3, {"face": 2, "pop": 0.07, "shrink": 0.5, "life": 0.3, "near": 0.5}, {"priority": 3, "fout": 0.04})
	P.shock(r, Vector3.ZERO, reach, G.FIRE, land, 0.75, 0.05, 26, 0.12, 0.14)
	P.card(r, P.cracks(G.FIRE, 11, 4), Vector3.UP * 0.05, reach * 0.86, land, 1.05, {}, {"grow": 0.1, "from": 0.3, "fout": 0.4, "priority": -1})
	P.fires(r, P.circle(c.n(4, 6, 8), reach * 0.26, 0.0, 0.3), A.delays(8, 0.05), 2.6, G.FIRE, land, 0.75)
	P.fires(r, P.circle(c.n(7, 12, 16), reach * 0.62), A.delays(16, 0.08), 1.4, G.FIRE, land + 0.06, 0.75)
	P.dust(r, Vector3.ZERO, reach * 0.4, c.n(0, 8, 12), G.SMOKE, land + 0.1, 0.8, 0.8, 5.0)
	if c.has(0):
		r.add(P.debris("m_meteor", "rock", 18, 0.3, 1.6, 4.5, 8.5, [Color("6a3a2c"), Color("9a5a40"), Color("ff8a1e")], 0.4, 5), P.BITS, {"life": 0.9, "gravity": 15.0, "piece": 0.4, "floor_y": 0.05, "shrink": 0.75, "spin": 7.0}, Vector3.ZERO, Vector3.ONE, Vector3.ZERO, land, 1.0, {"fin": 0.01})
	G.fall(r, Vector3(-reach * 0.5, 0, 1.0), 0.7, land + 0.07, 0.4, Vector3(2.5, 10.0, -3.0))
	G.fall(r, Vector3(reach * 0.45, 0, -reach * 0.3), 0.7, land + 0.12, 0.4, Vector3(2.5, 10.0, -3.0))
	P.card(r, G.skull(G.FIRE), -r.toward_camera() * 3.5 + Vector3(0, 2.7, 0), 1.7, land + 0.12, 0.85, {"face": 2}, {"scale_curve": [0.0, 0.3, 0.14, 1.15, 0.24, 1.0, 0.34, 1.08, 0.46, 1.0], "travel": Vector3(0, 1.0, 0), "fout": 0.3, "priority": 2})
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	G.struck(parent, skill, at, G.FIRE, 1.0, 0)


## Its area's mark on the ground during the cast (SkillInk.telegraph).
static func ground(_skill: Dictionary) -> Mesh:
	return P.zone(G.FIRE, 32)
