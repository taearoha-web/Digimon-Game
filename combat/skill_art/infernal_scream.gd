extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.50: Infernal Scream. The demon rises behind the Lord as tall as a tower; its scream
## goes out over the ground in rings and the whole rim answers in fire.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 7.0)
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, demon(), -eye(art) * 1.6 + Vector3.UP * 2.8, 1.5, Vector3(0.1, yaw_to_eye(art), 0), t, {"initial": 0.6, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98, "slide": Vector3(0, -2.4, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, field("fire"), Vector3.UP * 0.05, r, t, {"initial": 0.12, "grow_time": 0.85, "decay": 0.98, "spin": 0.5})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 7.0)
	var art := open(c, origin, 1.4, "Scream", c.caster)
	if art:
		toon(art, fires(r, 20, 2.3, false, false), Vector3.ZERO, 1.0, Vector3.ZERO, 1.2, {"pop": 0.16, "decay": 0.66, "sway": 0.05, "spin": 0.3})
		toon(art, demon(), -eye(art) * 1.6 + Vector3.UP * 2.8, 1.85, Vector3(-0.1, yaw_to_eye(art), 0), 1.25, {"initial": 0.82, "grow_time": 0.12, "pop": 0.0, "decay": 0.72})
		paint(art, field("fire"), Vector3.UP * 0.05, r, 1.3, {"initial": 0.98, "decay": 0.6, "spin": 0.5})
		ink(art, arc("fire", -0.3, 5.6, 0.24), FIRE_CUT, Vector3.UP * 0.35, r * 0.95, Vector3.ZERO, 0.7, {"initial": 0.3, "grow_time": 0.35, "draw": 0.12, "hold": 0.2, "wipe": 0.3})
		throw(art, flurry("lord_infernal", FIRES, 30, 5.0, 7.5, 0.5, "petal", 0.32, r * 0.6), Vector3.ZERO, 1.0, 1.2, {"gravity": 6.0})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 1.0, 4, "fire")
