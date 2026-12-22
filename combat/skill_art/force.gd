extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.1: Force. A dark world in a gold ring swells before the hand, is thrown whole, and
## bursts on the foe into shards of night and ring.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, planet(), c.local(art, c.hand()) + Vector3(0, 0.35, 0.9), 1.35, Vector3(0.3, 0, 0.3), t, {"initial": 0.1, "grow_time": 0.85, "pop": 0.0, "decay": 0.98, "spin": 5.0})
		paint(art, seal(), Vector3.UP * 0.04, 1.4, t, {"decay": 0.92, "spin": 1.5})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.5, "Loose", c.caster) if not c.lite else null
	if art:
		ink(art, arc("force", -1.3, 1.3, 0.3), DARK_CUT, Vector3(0, 1.0, 0.2), 1.4, Vector3.ZERO, 0.45, {"draw": 0.07, "hold": 0.12, "wipe": 0.2})
		paint(art, seal(), Vector3.UP * 0.04, 1.4, 0.45, {"initial": 1.0, "decay": 0.3, "spin": 1.5})
		M.show(art)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	if not fly_ok(skill): return parent
	var art := beat(parent, skill, from, seconds + linger(0.26), "Flight")
	if art == null:
		return null
	var way := lay(from, to)
	toon(art, planet(), Vector3.ZERO, 1.7, Vector3(0.3, 0, 0.3), seconds + 0.02, {"travel": to - from, "decay": 0.98, "pop": 0.0, "spin": 8.0})
	ink(art, dash("force", 1.4), DARK_INK, Vector3.ZERO, Vector3(0.8, 0.8, way[1]), way[0], seconds + 0.24, {"draw": seconds, "hold": 0.06, "wipe": seconds + 0.12})
	M.show(art)
	return art


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60):
		return
	var art := beat(parent, skill, at, 0.85, "Hit")
	if art == null:
		return
	toon(art, pow_star("lord_force", LILAC, VIOLET, INKED, 9, 0.5), eye(art) * 0.5, 1.5, Vector3(-0.35, yaw_to_eye(art), 0.2), 0.32, {"pop": 0.08, "decay": 0.6})
	throw(art, flurry("lord_force", ROYAL, 18, 5.0, 4.6, 0.48, "fang", 0.3, 0.3), Vector3.ZERO, 1.0, 0.85, {"gravity": 8.0})
	ink(art, arc("force_ring", 0.0, 6.2, 0.16), GOLD_CUT, Vector3.ZERO, 1.5, Vector3(0.3, 0, 0.25), 0.5, {"initial": 0.4, "grow_time": 0.4, "draw": 0.1, "hold": 0.2, "wipe": 0.2})
	M.show(art)
