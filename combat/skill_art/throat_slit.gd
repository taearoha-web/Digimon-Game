extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.70: Throat Slit. No swing is seen, only its line: a white razor stroke right across the
## view at the neck. A breath later it opens, crimson, and lilies fall from it. The second
## form of Twin Fang.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		paint(art, seal("red"), Vector3.UP * 0.04, 1.6, t, {"decay": 0.94, "spin": 6.0})
		toon(art, phantom(true), Vector3(-0.95, 1.35, 1.3), 1.2, Vector3(-0.1, 0.25, 0), t, {"pop": t * 0.8, "decay": 0.97})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, center, 1.15, "Slit")
	if art:
		var neck := Vector3.UP * 1.35 + eye(art) * 0.65
		var across := Vector3(0, yaw_to_eye(art) + PI / 2, 0)
		var out := Vector3(-eye(art).z, 0, eye(art).x)
		ink(art, dash("razor", 0.9), CUT.merged({"beam": 1.0}), neck - out * 3.0 * signf(1.0), Vector3(0.34, 0.34, 6.0), M.toward(out), 0.42, {"draw": 0.05, "hold": 0.16, "wipe": 0.16})
		slash(art, RED_CUT, neck - Vector3.UP * 0.1, 2.0, 0.12, 0.85, {"delay": 0.1, "draw": 0.07, "hold": 0.34, "wipe": 0.28}, 0.26)
		toon(art, shade(), -eye(art) * 1.0 + Vector3.UP * 1.8, 1.0, Vector3(across.x, yaw_to_eye(art), 0), 0.8, {"pop": 0.14, "decay": 0.6})
		throw(art, flurry("shade_slit", PETALS, 22, 4.6, 4.6, 0.42, "petal", 0.28, 0.4), Vector3.UP * 1.3, 1.0, 1.0, {"gravity": 6.0, "delay": 0.1})
		paint(art, seal("red"), Vector3.UP * 0.04, 2.0, 1.05, {"initial": 0.4, "grow_time": 0.15, "decay": 0.55, "spin": 1.5})
		M.show(art)
	return true
