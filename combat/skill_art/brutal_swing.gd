extends RefCounted
## Warrior Lv.10 "Brutal Swing": the whole circle in one swing. A great steel sword sweeps round the
## warrior dragging a gold crescent to the true edge of the blow, dust running after it.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.thing(r, W.sword(), Vector3(0, 0.95, 0), 2.2, Vector3(PI / 2, -2.6, 0), 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.3, "fout": 0.02, "spin": Vector3(0, -0.8, 0)})
		W.ready(c, r, duration, W.GOLD)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.0)
	var r := W.root(c, origin, center, 0.9, "Swing")
	if not r:
		return true
	var reach := float(skill.get("radius", 4.3))
	P.card(r, P.crescent(W.GOLD, 1.0, -2.6, 3.5, 0.34, 0.6), Vector3(0, 0.85, 0), reach, 0.0, 0.5, {"sweep": 0.15, "tail": 1.9}, {"fout": 0.12, "priority": 1})
	P.thing(r, W.sword(), Vector3(0, 0.9, 0), reach * 0.96, Vector3(PI / 2, -2.6, 0), 0.0, 0.24, {}, {"spin": Vector3(0, 6.1 / 0.15, 0), "fout": 0.08})
	P.shock(r, Vector3.ZERO, reach, W.CRIMSON, 0.03, 0.6, 0.035, 22, 0.09, 0.16)
	P.dust(r, Vector3.ZERO, reach * 0.72, c.n(0, 8, 12), W.DUST, 0.05, 0.5, 0.5, 3.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	W.struck(parent, skill, at, W.GOLD)
