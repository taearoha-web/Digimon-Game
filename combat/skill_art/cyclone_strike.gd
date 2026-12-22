extends RefCounted
## Warrior Lv.60 "Cyclone Strike": the warrior is the eye of a storm of steel. A funnel of gold ribbon
## winds up round him while great swords ride its rim and two crescents sweep to the edge of the skill.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.coil(W.GOLD, 0.8, 1.0, 1.4, 0.1), Vector3.UP * 0.1, Vector3(1.4, 1.8, 1.4), 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 9, 0)})
		W.ready(c, r, duration, W.GOLD, 1.2)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.3)
	var r := W.root(c, origin, center, 1.2, "Storm")
	if not r:
		return true
	var reach := float(skill.get("radius", 6.5))
	P.card(r, P.crescent(W.GOLD, 1.0, -2.6, 3.4, 0.24, 0.8), Vector3(0, 0.7, 0), reach, 0.0, 0.62, {"sweep": 0.18, "tail": 2.0}, {"fout": 0.14, "priority": 1})
	P.card(r, P.crescent(W.STEEL, 1.0, 0.5, 5.6, 0.13, 0.6), Vector3(0, 1.2, 0), reach * 0.66, 0.05, 0.6, {"sweep": 0.18, "tail": 2.0}, {"fout": 0.14, "priority": 1})
	P.card(r, P.coil(W.GOLD, 0.42, 1.0, 1.25, 0.1, 2), Vector3.UP * 0.1, Vector3(2.5, 3.2, 2.5), 0.0, 0.85, {"sweep": 0.2, "tail": 3.0}, {"spin": Vector3(0, 11, 0), "fout": 0.25})
	var n := c.n(3, 4, 6)
	var xf := []
	for i in n:
		var a := TAU * float(i) / float(n)
		var out := Vector3(sin(a), 0, cos(a))
		xf.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.BACK, -0.9) * Basis.from_scale(Vector3.ONE * 2.6), out * (reach - 2.9) + Vector3.UP * 1.0))
	P.things(r, W.sword(), xf, [], 0.0, 0.7, {}, {"spin": Vector3(0, 9.5, 0), "fout": 0.2})
	P.shock(r, Vector3.ZERO, reach, W.GOLD, 0.05, 0.6, 0.03, 30, 0.07, 0.14)
	P.dust(r, Vector3.ZERO, reach * 0.55, c.n(0, 9, 14), W.DUST, 0.05, 0.6, 0.6, 6.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	W.struck(parent, skill, at, W.GOLD, 0.9)
