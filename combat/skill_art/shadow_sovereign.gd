extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.96: Shadow Sovereign. The Shade is crowned: it rises in gold before the black sun with
## thirteen blades spread behind it like the wings of a throne. The last form of Killing
## Focus.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, shade(true), -eye(art) * 1.1 + Vector3.UP * 2.45, 1.25, Vector3(-0.1, yaw_to_eye(art), 0), t, {"initial": 0.7, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98, "slide": Vector3(0, -1.9, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, seal("red"), Vector3.UP * 0.04, 2.3, t, {"decay": 0.96, "spin": 3.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.7, "Throne", c.caster)
	if art:
		toon(art, shade(true), -eye(art) * 1.1 + Vector3.UP * 2.45, 1.5, Vector3(-0.1, yaw_to_eye(art), 0), 1.5, {"initial": 0.84, "grow_time": 0.12, "pop": 0.0, "decay": 0.76})
		toon(art, hand_fan(13, 4.0, false, 0.5), -eye(art) * 1.7 + Vector3.UP * 2.6, 2.7, Vector3(-0.1, yaw_to_eye(art), 0), 1.45, {"pop": 0.26, "decay": 0.74})
		paint(art, seal("red"), Vector3.UP * 0.04, 3.2, 1.6, {"initial": 0.74, "grow_time": 0.15, "decay": 0.64, "spin": 1.2})
		toon(art, eclipse(), -eye(art) * 2.4 + Vector3.UP * 3.0, 1.35, Vector3(-0.1, yaw_to_eye(art), 0), 1.45, {"pop": 0.2, "decay": 0.74})
		toon(art, ring(9, 1.9, 1.2, "up", true), Vector3.UP * 0.1, 1.0, Vector3.ZERO, 1.3, {"pop": 0.2, "decay": 0.7, "spin": 0.8})
		throw(art, bats(), Vector3.UP * 0.6, 1.3, 1.4, {"gravity": -0.8, "drag": 1.0})
		M.show(art)
	return true
