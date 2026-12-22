extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.96: Emperor's Command. The black throne itself stands up behind the Lord, gold rays
## and obsidian horns, his standards on either hand and the crown over all. The last form of
## Commander's Aura.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, throne(), -eye(art) * 1.2 + Vector3.UP * 0.75, 1.25, Vector3(0, yaw_to_eye(art), 0), t, {"initial": 0.7, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98})
		paint(art, seal(), Vector3.UP * 0.04, 2.4, t, {"decay": 0.96, "spin": 0.8})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.7, "Throne", c.caster)
	if art:
		toon(art, throne(), -eye(art) * 1.2 + Vector3.UP * 0.75, 1.45, Vector3(0, yaw_to_eye(art), 0), 1.55, {"initial": 0.86, "grow_time": 0.12, "pop": 0.0, "decay": 0.76})
		toon(art, banners(2, 4.1, 2.9), -eye(art) * 1.6, 1.0, Vector3(0, yaw_to_eye(art), 0), 1.5, {"pop": 0.2, "decay": 0.75})
		paint(art, seal(), Vector3.UP * 0.04, 3.4, 1.6, {"initial": 0.7, "grow_time": 0.14, "decay": 0.65, "spin": 0.6})
		toon(art, crown(), Vector3.UP * 2.35, 0.6, Vector3.ZERO, 1.5, {"pop": 0.2, "decay": 0.75, "spin": 1.2, "slide": Vector3(0, 1.4, 0), "slide_time": 0.35, "slide_ease": -2.0})
		toon(art, sunburst(), Vector3.UP * 0.05, 2.1, Vector3.ZERO, 1.25, {"pop": 0.18, "decay": 0.68})
		throw(art, flurry("lord_emperor", ROYAL, 22, 3.0, 6.0, 0.42, "leaf", 0.26, 1.2), Vector3.ZERO, 1.2, 1.4, {"gravity": 4.0})
		M.show(art)
	return true
