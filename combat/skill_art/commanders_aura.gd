extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.30: Commander's Aura. The imperial standard slams down behind the Lord, its cloth
## snapping open, and a gold sunburst spreads under his feet.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, banners(1, 4.2, 0.0), -eye(art) * 0.8 + Vector3.UP * 1.2, 1.0, Vector3(0, yaw_to_eye(art), 0), t, {"initial": 0.5, "grow_time": 0.9, "pop": 0.0, "decay": 0.98, "slide": Vector3(0, 0.6, 0), "slide_time": t})
		paint(art, seal("gold"), Vector3.UP * 0.04, 1.6, t, {"decay": 0.96, "spin": 1.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.35, "Standard", c.caster)
	if art:
		toon(art, banners(1, 4.2, 0.0), -eye(art) * 0.8, 1.0, Vector3(0, yaw_to_eye(art), 0), 1.25, {"pop": 0.0, "decay": 0.72, "slide": Vector3(0, 1.4, 0), "slide_time": 0.1, "slide_ease": 2.0})
		toon(art, sunburst(), Vector3.UP * 0.05, 1.5, Vector3.ZERO, 1.05, {"pop": 0.18, "decay": 0.66})
		paint(art, seal("gold"), Vector3.UP * 0.04, 2.3, 1.25, {"initial": 0.7, "grow_time": 0.12, "decay": 0.6, "spin": 0.8})
		ink(art, coil("command", 3), GOLD_INK, Vector3.UP * 0.1, Vector3(1.3, 2.3, 1.3), Vector3.ZERO, 0.95, {"draw": 0.28, "hold": 0.22, "wipe": 0.42, "spin": 2.0})
		throw(art, flurry("lord_command", GOLDS, 14, 2.6, 5.0, 0.36, "leaf", 0.26, 0.9), Vector3.ZERO, 1.0, 1.1, {"gravity": 4.0})
		M.show(art)
	return true
