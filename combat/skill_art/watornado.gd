extends RefCounted
## Mage Lv.15 "Watornado": the sea stands on its tail. A waterspout winds up in the middle of the foes and a
## ring of curling waves breaks outward to the edge of the pool.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.WATER, 6, 1.7, true)
		var at := r.to_local(Vector3(aim.x, origin.y, aim.z))
		P.card(r, P.ring(G.WATER, 0.08, 14, 0.2, 0.4, true, 0.35), at + Vector3.UP * 0.06, 2.4, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.1, "spin": Vector3(0, 6.0, 0), "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.35)
	var r := G.root(c, center, center, 1.25, "Spout")
	if not r:
		return true
	var reach := float(skill.get("radius", 5.2))
	P.card(r, P.ring(G.WATER, 0.05, 20, 0.13, 0.4, true, 0.5), Vector3.UP * 0.06, reach, 0.0, 1.0, {}, {"grow": 0.14, "from": 0.4, "spin": Vector3(0, 1.6, 0), "fout": 0.35, "priority": -1})
	P.card(r, P.coil(G.WATER, 0.42, 1.0, 1.75, 0.17, 3), Vector3.ZERO, Vector3(2.1, 4.6, 2.1), 0.0, 1.05, {"sweep": 0.24, "tail": 3.3}, {"spin": Vector3(0, 10.0, 0), "fout": 0.25})
	G.breakers(r, c.n(6, 9, 12), reach - 0.7, 1.35, 0.03, 0.8)
	P.dust(r, Vector3.ZERO, 1.0, c.n(0, 6, 9), G.WATER, 0.0, 0.5, 0.6, 5.0)
	P.sparks(r, Vector3.UP * 0.8, 0.34, G.WATER, 0.02, c.n(0, 7, 12), 9.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	G.struck(parent, skill, at, G.WATER, 0.75, 4)
