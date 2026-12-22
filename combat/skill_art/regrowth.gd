extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.40: Regrowth. A rosebud closes round the Summoner, swells, and opens into a rose;
## hearts float up out of it.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, leaf_cup("bud", 7, 1.25, 0.75, 1.45, 0.42, PETALS), Vector3.ZERO, 0.95, Vector3.ZERO, t, {"pop": t * 0.9, "decay": 0.98})
		paint(art, seal("rose"), Vector3.UP * 0.04, 1.5, t, {"decay": 0.96, "spin": 1.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.3, "Rose", c.caster)
	if art:
		toon(art, rose(), Vector3(0, -0.08, 0), 1.75, Vector3.ZERO, 1.1, {"initial": 0.6, "grow_time": 0.16, "pop": 0.0, "decay": 0.66, "spin": 0.4})
		throw(art, hearts(), Vector3.ZERO, 1.0, 1.3, {"gravity": -0.3, "drag": 1.4, "decay": 0.95})
		paint(art, seal("rose"), Vector3.UP * 0.04, 2.0, 1.15, {"initial": 0.75, "grow_time": 0.15, "decay": 0.6, "spin": 1.0})
		throw(art, flurry("grove_regrow", PETALS, 12, 2.4, 4.4, 0.36, "petal", 0.32, 1.0), Vector3.ZERO, 1.0, 1.1, {"gravity": 3.5})
		M.show(art)
	return true
