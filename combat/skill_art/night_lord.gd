extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.76: Night Lord. The hooded Shade itself rises behind the Assassin before a full
## violet moon, two blades crossed, and bats burst out from under its cloak. The second form
## of Killing Focus.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, shade(), -eye(art) * 1.1 + Vector3.UP * 2.35, 1.2, Vector3(-0.1, yaw_to_eye(art), 0), t, {"initial": 0.7, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98, "slide": Vector3(0, -1.7, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, seal(), Vector3.UP * 0.04, 1.8, t, {"decay": 0.96, "spin": 3.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.5, "Lord", c.caster)
	if art:
		toon(art, shade(), -eye(art) * 1.1 + Vector3.UP * 2.35, 1.4, Vector3(-0.1, yaw_to_eye(art), 0), 1.35, {"initial": 0.86, "grow_time": 0.12, "pop": 0.0, "decay": 0.74})
		toon(art, eclipse(false), -eye(art) * 2.0 + Vector3.UP * 3.1, 1.6, Vector3(-0.15, yaw_to_eye(art), 0), 1.3, {"pop": 0.2, "decay": 0.72})
		paint(art, seal(), Vector3.UP * 0.04, 2.5, 1.4, {"initial": 0.75, "grow_time": 0.15, "decay": 0.62, "spin": 1.5})
		throw(art, bats(), Vector3.UP * 0.6, 1.2, 1.3, {"gravity": -0.8, "drag": 1.0})
		ink(art, coil("night", 3), STREAK, Vector3.UP * 0.1, Vector3(1.35, 2.3, 1.35), Vector3.ZERO, 0.9, {"draw": 0.25, "hold": 0.2, "wipe": 0.4, "spin": -3.0})
		M.show(art)
	return true
