extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.30: Forest Blessing. Two rows of great leaves rise and fold over the Summoner like
## cupped hands, then open wide as a laurel crown settles overhead.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, leaf_cup("bless", 9, 1.35, 0.7, 1.7, 0.36), Vector3.ZERO, 1.0, Vector3.ZERO, t, {"pop": t * 0.9, "decay": 0.98})
		paint(art, seal(), Vector3.UP * 0.04, 1.7, t, {"decay": 0.96, "spin": 1.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.35, "Blessing", c.caster)
	if art:
		toon(art, leaf_cup("bless_open", 9, 0.7, 0.75, 1.9, 0.42), Vector3.ZERO, 1.05, Vector3.ZERO, 1.15, {"pop": 0.2, "decay": 0.66})
		toon(art, laurel(), Vector3.UP * 2.35, 0.72, Vector3.ZERO, 1.25, {"pop": 0.25, "decay": 0.7, "spin": 0.9, "slide": Vector3(0, 1.1, 0), "slide_time": 0.3, "slide_ease": -2.0})
		paint(art, seal(), Vector3.UP * 0.04, 2.1, 1.3, {"initial": 0.8, "grow_time": 0.15, "decay": 0.6, "spin": 1.0})
		ink(art, coil("bless"), VINE_INK, Vector3.UP * 0.1, Vector3(1.35, 2.3, 1.35), Vector3.ZERO, 0.95, {"draw": 0.3, "hold": 0.25, "wipe": 0.45, "spin": 2.0})
		throw(art, flurry("grove_bless", LEAVES, 14, 2.0, 5.0, 0.38, "leaf", 0.26, 1.0), Vector3.ZERO, 1.0, 1.2, {"gravity": 3.0})
		M.show(art)
	return true
