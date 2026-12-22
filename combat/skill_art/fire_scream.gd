extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.40: Fire Scream. Out of the burning ring the demon of the scream lifts its head
## over the foes, horned and all flame, and roars. The second form of Fire Burst.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 4.6)
	var art := open(c, c.point, t, "windup")
	if art:
		toon(art, demon(), -eye(art) * (r * 0.4) + Vector3.UP * 0.9, 1.3, Vector3(0.15, yaw_to_eye(art), 0), t, {"initial": 0.5, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.99, "slide": Vector3(0, -1.6, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, seal("fire"), Vector3.UP * 0.05, r, t, {"initial": 0.15, "grow_time": 0.7, "decay": 0.99, "spin": 0.8})
		M.show(art)
	var feet := gather(c, duration, 0.05)
	if feet:
		paint(feet, seal("fire"), Vector3.UP * 0.04, 1.5, t, {"decay": 0.94, "spin": 1.5})
		ink(feet, coil("staff"), FIRE_INK, Vector3.UP * 0.1, Vector3(1.0, 2.1, 1.0), Vector3.ZERO, t, {"draw": t * 0.6, "hold": t, "spin": -3.0})
		M.show(feet)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 4.6)
	var art := open(c, center, 1.3, "Scream")
	if art:
		toon(art, demon(), -eye(art) * (r * 0.4) + Vector3.UP * 2.5, 1.65, Vector3(-0.1, yaw_to_eye(art), 0), 1.15, {"initial": 0.8, "grow_time": 0.12, "pop": 0.0, "decay": 0.7, "slide": Vector3(0, -1.6, 0), "slide_time": 0.12, "slide_ease": -2.0})
		toon(art, fires(r, 14, 1.9), Vector3.ZERO, 1.0, Vector3.ZERO, 1.1, {"pop": 0.15, "decay": 0.62, "sway": 0.05, "spin": 0.5})
		paint(art, seal("fire"), Vector3.UP * 0.05, r, 1.2, {"initial": 0.98, "decay": 0.58, "spin": 0.8})
		throw(art, flurry("lord_scream", FIRES, 24, 5.0, 7.0, 0.46, "petal", 0.32, r * 0.6), Vector3.ZERO, 1.0, 1.1, {"gravity": 5.0})
		ink(art, arc("fire", -0.3, 5.6, 0.24), FIRE_CUT, Vector3.UP * 0.4, r, Vector3.ZERO, 0.6, {"draw": 0.13, "hold": 0.14, "wipe": 0.28})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.95, 4, "fire")
