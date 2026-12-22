extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.40: Killing Focus. A crimson eye opens over the Assassin, its slit pupil fixed on the
## prey, while seven blades take up their orbit.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, eye_mark(), -eye(art) * 0.6 + Vector3.UP * 2.95, Vector3(1.0, 0.25, 1.0), Vector3(-0.3, yaw_to_eye(art), 0), t, {"initial": 0.4, "grow_time": 0.9, "pop": 0.0, "decay": 0.98})
		paint(art, seal("red"), Vector3.UP * 0.04, 1.5, t, {"decay": 0.96, "spin": 4.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.4, "Focus", c.caster)
	if art:
		toon(art, eye_mark(), -eye(art) * 0.6 + Vector3.UP * 3.0, 1.35, Vector3(-0.3, yaw_to_eye(art), 0), 1.25, {"pop": 0.2, "decay": 0.72})
		toon(art, ring(7, 1.35, 1.0, "chase", true), Vector3.UP * 1.0, 1.0, Vector3(0.12, 0, 0), 1.3, {"pop": 0.18, "decay": 0.7, "spin": -5.0})
		paint(art, seal("red"), Vector3.UP * 0.04, 2.1, 1.35, {"initial": 0.72, "grow_time": 0.15, "decay": 0.6, "spin": 2.0})
		ink(art, coil("focus", 3), RED_STREAK, Vector3.UP * 0.1, Vector3(1.25, 2.2, 1.25), Vector3.ZERO, 0.9, {"draw": 0.25, "hold": 0.2, "wipe": 0.4, "spin": -3.0})
		throw(art, shards("red", PETALS), Vector3.UP * 0.8, 0.9, 1.0, {"gravity": 4.0})
		M.show(art)
	return true
