extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.88: Gaia's Blessing (พรแห่งแม่ธรณี). The Summoner stands crowned in the heart of a
## golden sunflower as wide as a house, a glory of gold and green leaves spread behind like the
## earth goddess herself. The last form of Forest Blessing.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, sunflower(), Vector3(0, -0.12, 0), 2.1, Vector3.ZERO, t, {"initial": 0.1, "grow_time": 0.95, "pop": 0.0, "decay": 0.98})
		paint(art, seal("gold"), Vector3.UP * 0.04, 2.5, t, {"decay": 0.96, "spin": 0.8})
		ink(art, coil("gaia", 3), GOLD_INK, Vector3.UP * 0.1, Vector3(1.4, 2.4, 1.4), Vector3.ZERO, t, {"draw": t * 0.8, "hold": t, "spin": -3.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.6, "Gaia", c.caster)
	if art:
		toon(art, mandorla(), -eye(art) * 0.7 + Vector3.UP * 1.45, 1.35, Vector3(-0.12, yaw_to_eye(art), 0), 1.4, {"pop": 0.24, "decay": 0.72})
		toon(art, sunflower(), Vector3(0, -0.12, 0), 2.7, Vector3.ZERO, 1.4, {"initial": 0.78, "grow_time": 0.15, "pop": 0.0, "decay": 0.68, "spin": 0.25})
		paint(art, seal("gold"), Vector3.UP * 0.04, 3.3, 1.5, {"initial": 0.76, "grow_time": 0.15, "decay": 0.62, "spin": 0.8})
		toon(art, laurel([[AMBER, GOLD, Color("7a3a08")], [GOLD, CREAM, AMBER]], "gold"), Vector3.UP * 2.3, 0.62, Vector3.ZERO, 1.4, {"pop": 0.25, "decay": 0.72, "spin": 0.9, "slide": Vector3(0, 0.9, 0), "slide_time": 0.35, "slide_ease": -2.0})
		throw(art, flurry("grove_gaia", [[AMBER, GOLD, Color("7a3a08")], [JADE, LIME, LINE], [GOLD, CREAM, AMBER]], 24, 2.6, 6.0, 0.42, "petal", 0.26, 1.4), Vector3.ZERO, 1.0, 1.5, {"gravity": 3.0})
		M.show(art)
	return true
