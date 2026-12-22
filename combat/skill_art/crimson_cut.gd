extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.60: Crimson Cut. One crimson moon of a cut, taller than two men, goes through the foe
## in a single stroke, and spider lilies open in its wake.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, knife(true), c.local(art, c.hand()) + Vector3(0, 0.25, 1.1), 1.5, Vector3.ZERO, t, {"pop": t * 0.7, "decay": 0.97})
		ink(art, arc("gather", 0.6, 4.8, 0.16, 0.6), RED_CUT, Vector3.UP * 0.8, 1.35, Vector3.ZERO, t, {"draw": t * 0.8, "hold": t, "spin": -4.0})
		paint(art, seal("red"), Vector3.UP * 0.04, 1.45, t, {"decay": 0.94, "spin": 4.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, center, 1.0, "Cut")
	if art:
		var mid := Vector3.UP * 1.25 + eye(art) * 0.6
		slash(art, RED_CUT, mid, 2.5, 1.05, 0.9, {"draw": 0.1, "hold": 0.38, "wipe": 0.3}, 0.4, 1.15)
		toon(art, lily(), Vector3.UP * 0.05, 1.8, Vector3.ZERO, 0.95, {"pop": 0.2, "decay": 0.7, "delay": 0.05})
		throw(art, flurry("shade_crimson", PETALS, 20, 5.0, 5.0, 0.42, "petal", 0.28, 0.4), Vector3.UP * 1.1, 1.0, 0.95, {"gravity": 7.0})
		paint(art, seal("red"), Vector3.UP * 0.04, 1.9, 0.9, {"initial": 0.4, "grow_time": 0.15, "decay": 0.55, "spin": 1.5})
		M.show(art)
	return true
