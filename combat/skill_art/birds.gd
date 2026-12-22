extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.20: Birds. Ravens gather on the Lord's shoulders and go out one to a foe, wings
## wide, trailing violet; each breaks on its mark into feathers.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, raven(0.8), Vector3(-0.95, 2.0, 0.1), 0.75, Vector3(-0.3, 0.2, 0), t, {"pop": t * 0.7, "decay": 0.98, "sway": 0.03})
		toon(art, raven(0.8), Vector3(0.95, 2.0, 0.1), 0.75, Vector3(-0.3, -0.2, 0), t, {"pop": t * 0.7, "decay": 0.98, "sway": 0.03, "delay": 0.04})
		paint(art, seal(), Vector3.UP * 0.04, 1.6, t, {"decay": 0.94, "spin": 1.5})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.75, "Loose", c.caster) if not c.lite else null
	if art:
		paint(art, seal(), Vector3.UP * 0.04, 1.8, 0.6, {"initial": 0.88, "decay": 0.4, "spin": 1.5})
		throw(art, feathers(), Vector3.UP * 1.3, 0.9, 0.75, {"gravity": 3.0})
		M.show(art)
	return true


static func feathers() -> ArrayMesh:
	return flurry("lord_feathers", DARKS, 14, 3.6, 3.4, 0.5, "round", 0.16, 0.5)


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	if not fly_ok(skill): return parent
	var art := beat(parent, skill, from, seconds + linger(0.24), "Flight")
	if art == null:
		return null
	var way := lay(from, to)
	toon(art, raven(), Vector3.ZERO, 0.95, way[0], seconds + 0.03, {"travel": to - from, "decay": 0.97, "pop": 0.0})
	ink(art, dash("raven", 1.2), DARK_INK, Vector3.ZERO, Vector3(0.35, 0.35, way[1]), way[0], seconds + 0.22, {"draw": seconds, "hold": 0.05, "wipe": seconds + 0.12})
	M.show(art)
	return art


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60, 5 if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.75, "Hit")
	if art == null:
		return
	toon(art, pow_star("lord_dark", Color.WHITE, VIOLET, INKED, 7), eye(art) * 0.6, 0.9, Vector3(-0.35, yaw_to_eye(art), fposmod(at.x * 3.0, 1.0)), 0.22, {"pop": 0.07, "decay": 0.55})
	throw(art, feathers(), Vector3.ZERO, 0.85, 0.75, {"gravity": 4.0})
	M.show(art)
