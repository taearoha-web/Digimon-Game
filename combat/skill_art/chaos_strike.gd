extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.60: Chaos Strike. A greatsword of obsidian and gold twice the Lord's height falls
## through the foe on a violet crescent and breaks the ground under it. The second form of
## Force.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, Shade.greatblade(), Vector3(0.75, 0.7, 0.1), Vector3(4.6, 3.6, 4.6), Vector3(-0.35, 0, -0.35), t, {"initial": 0.2, "grow_time": 0.7, "pop": 0.0, "decay": 0.98})
		paint(art, seal(), Vector3.UP * 0.04, 1.8, t, {"decay": 0.94, "spin": 1.5})
		ink(art, coil("chaos", 3), DARK_INK, Vector3.UP * 0.1, Vector3(1.1, 2.2, 1.1), Vector3.ZERO, t, {"draw": t * 0.7, "hold": t, "spin": -4.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, center, 1.15, "Strike")
	if art:
		toon(art, Shade.greatblade(), -eye(art) * 0.35 - Vector3.UP * 0.2, Vector3(7.0, 5.0, 6.4), Vector3(0.12, yaw_to_eye(art), 0.12), 0.95, {"pop": 0.0, "decay": 0.7, "slide": Vector3(0.5, 2.8, 0), "slide_time": 0.07, "slide_ease": 2.0})
		slash(art, DARK_CUT, Vector3.UP * 1.3 + eye(art) * 0.7, 2.3, 1.15, 0.8, {})
		toon(art, crags(1.7, 7, 1.0, false), Vector3.ZERO, 1.0, Vector3.ZERO, 1.0, {"pop": 0.12, "decay": 0.68})
		throw(art, flurry("lord_chaos", ROYAL, 20, 5.6, 5.4, 0.46, "fang", 0.3, 0.4), Vector3.UP * 0.6, 1.0, 0.95, {"gravity": 9.0})
		paint(art, seal(), Vector3.UP * 0.04, 2.2, 1.05, {"initial": 0.4, "grow_time": 0.12, "decay": 0.58})
		M.show(art)
	return true
