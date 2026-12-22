extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.5: Fire Burst. A sunburst seal burns itself into the ground under the foes and a
## ring of tall storybook flames leaps out of it.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 3.6)
	var art := open(c, c.point, t, "windup")
	if art:
		paint(art, seal("fire"), Vector3.UP * 0.05, r, t, {"initial": 0.15, "grow_time": 0.7, "decay": 0.99, "spin": 1.0})
		toon(art, fires(r, 11, 1.9), Vector3.ZERO, Vector3(1.0, 0.2, 1.0), Vector3.ZERO, t, {"pop": t * 0.8, "decay": 0.99, "sway": 0.03, "delay": t * 0.25})
		M.show(art)
	var feet := gather(c, duration, 0.05)
	if feet:
		paint(feet, seal("fire"), Vector3.UP * 0.04, 1.3, t, {"decay": 0.94, "spin": 1.5})
		ink(feet, coil("staff"), FIRE_INK, Vector3.UP * 0.1, Vector3(0.95, 2.0, 0.95), Vector3.ZERO, t, {"draw": t * 0.6, "hold": t, "spin": -3.0})
		M.show(feet)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 3.6)
	var art := open(c, center, 1.1, "Fire")
	if art:
		toon(art, fires(r, 11, 1.9), Vector3.ZERO, 1.0, Vector3.ZERO, 1.0, {"pop": 0.15, "decay": 0.62, "sway": 0.05, "spin": 0.5})
		paint(art, seal("fire"), Vector3.UP * 0.05, r, 1.05, {"initial": 0.98, "decay": 0.55, "spin": 1.0})
		throw(art, flurry("lord_fire", FIRES, 20, 4.0, 6.0, 0.4, "petal", 0.32, r * 0.6), Vector3.ZERO, 1.0, 0.95, {"gravity": 4.0})
		ink(art, arc("fire", -0.3, 5.6, 0.24), FIRE_CUT, Vector3.UP * 0.4, r, Vector3.ZERO, 0.6, {"draw": 0.13, "hold": 0.14, "wipe": 0.28})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.85, 3, "fire")
