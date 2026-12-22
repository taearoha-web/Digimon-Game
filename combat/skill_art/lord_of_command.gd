extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.76: Lord of Command. Five standards rank up behind the Lord and the emperor's crown
## comes down over his head. The second form of Commander's Aura.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, banners(5, 4.1, 2.3), -eye(art) * 1.0, 1.0, Vector3(0, yaw_to_eye(art), 0), t, {"pop": t * 0.9, "decay": 0.98})
		paint(art, seal("gold"), Vector3.UP * 0.04, 1.9, t, {"decay": 0.96, "spin": 1.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.5, "Ranks", c.caster)
	if art:
		toon(art, banners(5, 4.1, 2.3), -eye(art) * 1.0, 1.0, Vector3(0, yaw_to_eye(art), 0), 1.4, {"pop": 0.0, "decay": 0.74, "slide": Vector3(0, 0.7, 0), "slide_time": 0.1, "slide_ease": 2.0})
		toon(art, crown(), Vector3.UP * 2.35, 0.55, Vector3.ZERO, 1.4, {"pop": 0.2, "decay": 0.74, "spin": 1.2, "slide": Vector3(0, 1.4, 0), "slide_time": 0.35, "slide_ease": -2.0})
		paint(art, seal("gold"), Vector3.UP * 0.04, 2.8, 1.4, {"initial": 0.7, "grow_time": 0.12, "decay": 0.62, "spin": 0.8})
		toon(art, sunburst(), Vector3.UP * 0.05, 1.8, Vector3.ZERO, 1.15, {"pop": 0.18, "decay": 0.66})
		throw(art, flurry("lord_command", GOLDS, 14, 2.6, 5.0, 0.36, "leaf", 0.26, 0.9), Vector3.ZERO, 1.2, 1.2, {"gravity": 4.0})
		M.show(art)
	return true
