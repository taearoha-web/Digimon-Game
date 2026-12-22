extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.88: Raven Storm. The king of ravens, wide as a gate, opens its wings behind the Lord
## and beats them once; the whole flock goes out of it over the field. The second form of
## Birds.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, raven(0.75), -eye(art) * 1.0 + Vector3.UP * 2.7, 2.1, Vector3(-0.75, yaw_to_eye(art), 0), t, {"initial": 0.5, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98, "slide": Vector3(0, -1.5, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, seal(), Vector3.UP * 0.04, 2.2, t, {"decay": 0.95, "spin": 1.5})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.05, "King", c.caster) if not c.lite else null
	if art:
		toon(art, raven(0.45), -eye(art) * 1.0 + Vector3.UP * 2.9, 2.5, Vector3(-0.75, yaw_to_eye(art), 0), 0.9, {"initial": 0.84, "grow_time": 0.1, "pop": 0.0, "decay": 0.66})
		paint(art, seal(), Vector3.UP * 0.04, 2.7, 0.95, {"initial": 0.8, "grow_time": 0.12, "decay": 0.5, "spin": 1.5})
		throw(art, feathers(), Vector3.UP * 1.8, 1.6, 1.0, {"gravity": 3.0})
		M.show(art)
	return true


static func feathers() -> ArrayMesh:
	return flurry("lord_feathers", DARKS, 14, 3.6, 3.4, 0.5, "round", 0.16, 0.5)


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	if not fly_ok(skill): return parent
	var art := beat(parent, skill, from, seconds + linger(0.26), "Flight")
	if art == null:
		return null
	var way := lay(from, to)
	toon(art, raven(), Vector3.ZERO, 1.3, way[0], seconds + 0.03, {"travel": to - from, "decay": 0.97, "pop": 0.0})
	ink(art, dash("raven", 1.2), DARK_INK, Vector3.ZERO, Vector3(0.55, 0.55, way[1]), way[0], seconds + 0.24, {"draw": seconds, "hold": 0.06, "wipe": seconds + 0.14})
	M.show(art)
	return art


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60, 6 if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.85, "Hit")
	if art == null:
		return
	slash(art, DARK_CUT, eye(art) * 0.5, 1.3, 0.9 if int(at.x * 3.0) % 2 == 0 else -0.9, 0.6, {"hold": 0.24})
	throw(art, feathers(), Vector3.ZERO, 1.05, 0.85, {"gravity": 4.0})
	M.show(art)
