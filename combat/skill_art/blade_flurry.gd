extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.15: Blade Flurry. Twelve daggers fan out flat round the Assassin and whirl like a
## saw, two great cuts chasing each other along their points.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 4.2)
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, ring(12, r * 0.72, 1.15, "chase"), Vector3.UP * 0.85, 0.4, Vector3.ZERO, t, {"initial": 0.6, "grow_time": 0.9, "pop": t * 0.7, "decay": 0.98, "spin": -7.0})
		paint(art, field(), Vector3.UP * 0.05, r, t, {"initial": 0.2, "grow_time": 0.8, "decay": 0.97})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 4.2)
	var art := open(c, origin, 1.0, "Flurry", c.caster)
	if art:
		toon(art, ring(12, r * 0.72, 1.15, "chase"), Vector3.UP * 0.85, 1.0, Vector3.ZERO, 0.75, {"initial": 0.4, "grow_time": 0.13, "pop": 0.0, "decay": 0.68, "spin": -13.0})
		ink(art, arc("flurry", -0.4, 4.6, 0.26, 0.5), CUT, Vector3.UP * 0.9, r, Vector3.ZERO, 0.6, {"draw": 0.14, "hold": 0.16, "wipe": 0.26, "spin": -2.0})
		ink(art, arc("flurry", -0.4, 4.6, 0.26, 0.5), CUT, Vector3.UP * 1.25, r * 0.7, Vector3(0.12, PI, 0.1), 0.65, {"draw": 0.14, "hold": 0.16, "wipe": 0.26, "delay": 0.06, "spin": -2.0})
		paint(art, field(), Vector3.UP * 0.05, r, 0.95, {"initial": 0.98, "decay": 0.5})
		throw(art, flurry("shade_flurry", NIGHTS, 18, 4.0, 3.6, 0.42, "fang", 0.26, r * 0.7), Vector3.UP * 0.5, 1.0, 0.8, {"gravity": 7.0})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.85, 3)
