extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.20: Thorn Storm. A great rose opens upside down in the sky over the foes and
## shakes its thorns loose: spears of briar hammer into the whole wreath below and stand there.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 6.0)
	var art := open(c, c.point, t, "windup")
	if art:
		toon(art, rose(), -eye(art) * 1.5 + Vector3.UP * 4.6, 2.2, Vector3(PI / 2 + 0.5, yaw_to_eye(art), 0), t, {"initial": 0.08, "grow_time": 0.9, "pop": 0.0, "decay": 0.98, "spin": 0.8})
		paint(art, field(), Vector3.UP * 0.05, r, t, {"initial": 0.12, "grow_time": 0.7, "decay": 0.98, "spin": 0.3})
		M.show(art)
	var staff := gather(c, duration, 0.05)
	if staff:
		paint(staff, seal("rose"), Vector3.UP * 0.04, 1.3, t, {"decay": 0.94, "spin": 1.6})
		ink(staff, coil("staff"), ROSE_INK, Vector3.UP * 0.1, Vector3(0.95, 2.0, 0.95), Vector3.ZERO, t, {"draw": t * 0.6, "hold": t, "spin": -3.0})
		M.show(staff)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 6.0)
	var land := maxf(impact_delay, 0.05)
	var art := open(c, center, land + 1.1, "Storm")
	if art:
		toon(art, spear_rain(r, 20, 0.24), Vector3.ZERO, 1.0, Vector3.ZERO, land + 0.95, {"fall": Vector3(0.6, 7.5, 0), "fall_time": maxf(land - 0.24, 0.05), "pop": 0.0, "decay": 0.8})
		paint(art, field(), Vector3.UP * 0.05, r, land + 0.8, {"initial": 0.98, "decay": 0.7, "spin": 0.3})
		toon(art, rose(), -eye(art) * 1.5 + Vector3.UP * 4.6, 2.4, Vector3(PI / 2 + 0.5, yaw_to_eye(art), 0), land + 0.25, {"initial": 0.92, "grow_time": 0.2, "pop": 0.0, "decay": 0.7, "spin": 0.8})
		throw(art, flurry("grove_storm", MIXED, 24, 4.0, 6.0, 0.45, "leaf", 0.26, r * 0.7), Vector3.ZERO, 1.0, 0.95, {"delay": land - 0.02, "gravity": 8.0})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.9, 60, 4)
