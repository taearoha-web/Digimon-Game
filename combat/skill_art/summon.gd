extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.40: Summon. The Lord calls his own to him: a gothic gate of obsidian and gold stands
## up behind him, the night turning inside it, and ravens fly out ahead of whoever comes.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, gate(), -eye(art) * 1.2, 1.1, Vector3(0, yaw_to_eye(art), 0), t, {"initial": 0.7, "grow_time": 0.9, "pop": t * 0.9, "decay": 0.98})
		paint(art, seal(), Vector3.UP * 0.04, 2.1, t, {"decay": 0.96, "spin": 1.5})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.6, "Gate", c.caster)
	if art:
		toon(art, gate(), -eye(art) * 1.2, 1.35, Vector3(0, yaw_to_eye(art), 0), 1.45, {"initial": 0.82, "grow_time": 0.12, "pop": 0.0, "decay": 0.74})
		paint(art, seal(), Vector3.UP * 0.04, 3.0, 1.5, {"initial": 0.7, "grow_time": 0.14, "decay": 0.62, "spin": 1.2})
		ink(art, coil("summon", 3), DARK_INK, Vector3.UP * 0.1, Vector3(1.5, 2.5, 1.5), Vector3.ZERO, 1.0, {"draw": 0.3, "hold": 0.24, "wipe": 0.42, "spin": 2.5})
		throw(art, flurry("lord_feathers", DARKS, 14, 3.6, 3.4, 0.5, "round", 0.16, 0.5), Vector3.UP * 0.8, 1.3, 1.2, {"gravity": 2.0})
		toon(art, raven(0.7), -eye(art) * 0.9 + Vector3.UP * 1.6, 0.9, Vector3(-0.4, yaw_to_eye(art) + 0.5, 0), 0.9, {"pop": 0.15, "decay": 0.7, "travel": (eye(art) * 0.3 + Vector3(eye(art).z, 0.7, -eye(art).x)) * 2.4})
		M.show(art)
	return true
