extends RefCounted
## Mage Lv.10 "Fire Ball": the great ball comes down. A burning star falls through the wind-up onto the marked
## ground and bursts: a crown of toon flame as tall as the foes stands to the edge of the blast.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.FIRE, 5, 1.7, true)
		var at := r.to_local(Vector3(aim.x, origin.y, aim.z))
		G.fall(r, at, 0.62, duration, duration * 0.75, Vector3(1.5, 7.5, -1.5))
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.25)
	var r := G.root(c, center, center, 1.15, "Blast")
	if not r:
		return true
	var reach := float(skill.get("radius", 3.8))
	P.card(r, P.hit_star(G.FIRE, 11), Vector3(0, 1.0, 0), 2.6, 0.0, 0.26, {"face": 2, "pop": 0.07, "shrink": 0.5, "life": 0.26, "near": 0.5}, {"priority": 3, "fout": 0.04})
	P.shock(r, Vector3.ZERO, reach, G.FIRE, 0.0, 0.7, 0.07, 18, 0.18, 0.14)
	P.fires(r, P.circle(c.n(6, 10, 14), reach - 0.7), A.delays(14, 0.06), 1.15, G.FIRE, 0.03, 0.75)
	P.fires(r, P.circle(c.n(3, 5, 6), reach * 0.4, 0.0, 0.4), A.delays(6, 0.05), 1.7, G.FIRE, 0.0, 0.7)
	P.card(r, P.cracks(G.FIRE, 8, 5), Vector3.UP * 0.05, reach * 0.9, 0.0, 1.0, {}, {"grow": 0.08, "from": 0.3, "fout": 0.4, "priority": -1})
	P.dust(r, Vector3.ZERO, reach * 0.5, c.n(0, 6, 9), G.SMOKE, 0.12, 0.6, 0.7, 3.0)
	P.sparks(r, Vector3.UP * 0.6, 0.36, G.FIRE, 0.0, c.n(0, 7, 11), 10.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	G.struck(parent, skill, at, G.FIRE, 0.7, 0)
