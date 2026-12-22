extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.90: Chaos Sovereign. The black crown hangs over the condemned; two greatswords fall
## crossed through it, crescents of violet and gold burst from the cross, and the crown comes
## down with them. The last form of Force.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, Shade.greatblade(), Vector3(0.95, 0.7, 0.0), Vector3(4.8, 3.8, 4.8), Vector3(-0.35, 0, -0.45), t, {"initial": 0.2, "grow_time": 0.7, "pop": 0.0, "decay": 0.98})
		toon(art, Shade.greatblade(), Vector3(-0.95, 0.7, 0.0), Vector3(4.8, 3.8, 4.8), Vector3(-0.35, 0, 0.45), t, {"initial": 0.2, "grow_time": 0.7, "pop": 0.0, "decay": 0.98})
		paint(art, seal(), Vector3.UP * 0.04, 2.3, t, {"decay": 0.94, "spin": 1.5})
		M.show(art)
	var doom := open(c, c.point, t + 0.03, "Doom")
	if doom:
		toon(doom, crown(), Vector3.UP * 3.0, 0.95, Vector3.ZERO, t + 0.03, {"initial": 0.2, "grow_time": 0.6, "pop": 0.0, "decay": 0.99, "spin": 2.0})
		paint(doom, seal("gold"), Vector3.UP * 0.05, 2.2, t + 0.03, {"initial": 0.2, "grow_time": 0.7, "decay": 0.98, "spin": -1.5})
		M.show(doom)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, center, 1.35, "Cross")
	if art:
		var turn := yaw_to_eye(art)
		var side := Vector3(eye(art).z, 0, -eye(art).x)
		toon(art, Shade.greatblade(), -eye(art) * 0.3 - side * 0.75 - Vector3.UP * 0.3, Vector3(5.4, 4.4, 5.4), Vector3(0.05, turn, -0.42), 1.15, {"pop": 0.0, "decay": 0.72, "slide": Vector3(0, 3.0, 0) + side * 1.3, "slide_time": 0.07, "slide_ease": 2.0})
		toon(art, Shade.greatblade(), -eye(art) * 0.45 + side * 0.75 - Vector3.UP * 0.3, Vector3(5.4, 4.4, 5.4), Vector3(0.05, turn, 0.42), 1.15, {"pop": 0.0, "decay": 0.72, "slide": Vector3(0, 3.0, 0) - side * 1.3, "slide_time": 0.09, "slide_ease": 2.0})
		toon(art, crown(), Vector3.UP * 2.7, 0.8, Vector3.ZERO, 1.2, {"pop": 0.0, "decay": 0.72, "spin": 1.5})
		slash(art, DARK_CUT, Vector3.UP * 1.3 + eye(art) * 0.8, 2.6, 0.75, 0.8, {})
		throw(art, flurry("lord_sovereign", ROYAL, 26, 6.4, 6.0, 0.52, "fang", 0.3, 0.5), Vector3.UP * 0.8, 1.0, 1.1, {"gravity": 9.0})
		paint(art, seal(), Vector3.UP * 0.04, 3.0, 1.25, {"initial": 0.4, "grow_time": 0.12, "decay": 0.6, "spin": 0.6})
		M.show(art)
	return true
