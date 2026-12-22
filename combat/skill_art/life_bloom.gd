extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.60: Life Bloom. A lotus big enough to stand in opens in two tiers under the
## Summoner and lets go a cloud of butterflies. The second form of Regrowth.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, leaf_cup("lotus_bud", 9, 1.2, 0.8, 1.6, 0.34, [[BLUSH, CREAM, ROSE], [ROSE, BLUSH, PLUM]]), Vector3.ZERO, 1.05, Vector3.ZERO, t, {"pop": t * 0.9, "decay": 0.98})
		paint(art, seal("rose"), Vector3.UP * 0.04, 1.9, t, {"decay": 0.96, "spin": 1.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.55, "Lotus", c.caster)
	if art:
		toon(art, lotus(), Vector3(0, -0.08, 0), 2.3, Vector3.ZERO, 1.3, {"initial": 0.55, "grow_time": 0.16, "pop": 0.0, "decay": 0.68, "spin": 0.3})
		throw(art, butterflies(), Vector3.ZERO, 1.0, 1.55, {"gravity": -0.4, "drag": 1.2, "decay": 0.95})
		paint(art, seal("rose"), Vector3.UP * 0.04, 2.7, 1.4, {"initial": 0.72, "grow_time": 0.15, "decay": 0.6, "spin": 0.8})
		ink(art, coil("bloom", 3, 1.0), ROSE_INK, Vector3.UP * 0.1, Vector3(1.4, 2.3, 1.4), Vector3.ZERO, 0.95, {"draw": 0.28, "hold": 0.25, "wipe": 0.42, "spin": 2.0})
		throw(art, hearts(), Vector3.ZERO, 1.0, 1.3, {"gravity": -0.3, "drag": 1.4, "decay": 0.95})
		M.show(art)
	return true
