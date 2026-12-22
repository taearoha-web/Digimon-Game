extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.60: Thousand Cuts. The air round the Assassin is ruled with cut after cut, every
## one a single brush stroke, until a dome of crossing blades stands over the whole ring. The
## second form of Blade Flurry.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 6.2)
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, ring(12, 1.5, 0.95, "chase"), Vector3.UP * 0.9, 1.0, Vector3.ZERO, t, {"initial": 0.4, "grow_time": 0.9, "pop": t * 0.7, "decay": 0.98, "spin": -9.0})
		paint(art, field(), Vector3.UP * 0.05, r, t, {"initial": 0.15, "grow_time": 0.8, "decay": 0.97})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 6.2)
	var art := open(c, origin, 1.1, "Cuts", c.caster)
	if art:
		ink(art, cuts("thousand", 20, r, 2.6, 0.42, 0.26), CUT, Vector3.ZERO, 1.0, Vector3.ZERO, 0.8, {"draw": 0.07, "hold": 0.2, "wipe": 0.2, "decay": 0.98})
		toon(art, ring(12, r * 0.8, 1.2, "chase"), Vector3.UP * 0.7, 1.0, Vector3.ZERO, 0.8, {"initial": 0.3, "grow_time": 0.16, "pop": 0.0, "decay": 0.7, "spin": -9.0})
		paint(art, field(), Vector3.UP * 0.05, r, 1.05, {"initial": 0.98, "decay": 0.55})
		ink(art, arc("flurry", -0.4, 4.6, 0.26, 0.5), CUT, Vector3.UP * 0.9, r, Vector3.ZERO, 0.6, {"draw": 0.16, "hold": 0.16, "wipe": 0.26, "spin": -2.0})
		throw(art, flurry("shade_thousand", NIGHTS, 24, 4.5, 5.0, 0.46, "fang", 0.26, r * 0.7), Vector3.UP * 0.5, 1.0, 1.0, {"gravity": 8.0})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.9, 4)
