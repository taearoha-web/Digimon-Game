extends RefCounted
## Mage Lv.70 "Ice Storm": winter falls all at once. Icicles come down over the whole ground through the wind-up's
## end, crags of ice burst up round every foe and great snow crystals turn in the air.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.ICE, 6, 2.0, true)
		var at := r.to_local(Vector3(aim.x, origin.y, aim.z))
		var reach := float(skill.get("radius", 9.0))
		P.card(r, G.rune(G.ICE, 6, 2, 0.03, 0.18), at + Vector3.UP * 0.05, reach, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.15, "fout": 0.02, "priority": -1})
		var spots := P.strewn(c.n(6, 12, 18), reach * 0.9).map(func(p: Vector3) -> Vector3: return p + at)
		P.shower(r, G.icicle(), spots, A.delays(spots.size(), 0.1), Vector3(0.2, -1, 0.25), 2.0, minf(0.3, duration * 0.5), duration - 0.1, 0.3, 11.0, G.COLD)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.6)
	var r := G.root(c, center, center, 1.5, "Winter")
	if not r:
		return true
	var reach := float(skill.get("radius", 9.0))
	P.card(r, P.ring(G.ICE, 0.035, 30, 0.1, 0.0, true, 0.4), Vector3.UP * 0.06, reach, 0.0, 1.2, {}, {"grow": 0.1, "from": 0.6, "fout": 0.4, "priority": -1})
	G.freeze(r, P.strewn(c.n(7, 12, 17), reach * 0.88, 1.0), 1.9, 0.0, 1.35)
	var held := []
	for foe in P.foes(r, parent, center, reach, c.n(2, 5, 7)):
		for spot in P.circle(3, 0.85, 0.0, (foe as Vector3).z):
			held.append(foe + spot)
	G.freeze(r, held, 1.15, 0.0, 1.25, 0.05, 1)
	G.snow(r, Vector3.UP * 1.0, reach * 0.8, c.n(0, 10, 16), 0.05, 0.42)
	P.dust(r, Vector3.ZERO, reach * 0.55, c.n(0, 8, 12), G.ICE, 0.0, 0.6, 0.6, 4.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	G.struck(parent, skill, at, G.ICE, 0.85, 4)
