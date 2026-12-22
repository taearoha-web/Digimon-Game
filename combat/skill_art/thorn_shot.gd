extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.1: Thorn Shot. A rose thorn as long as a spear grows on the staff, flies with
## its leaves streaming behind it, and bursts into a crown of thorns on the foe.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, spear(), c.local(art, c.hand()) + Vector3(0, 0.15, 1.1), 0.85, Vector3.ZERO, t, {"initial": 0.1, "grow_time": 0.8, "decay": 0.97})
		paint(art, seal(), Vector3.UP * 0.04, 1.25, t, {"decay": 0.9, "spin": 2.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.5, "Loose", c.caster)
	if art:
		throw(art, flurry("grove_loose", LEAVES, 8, 3.0, 2.0, 0.34), c.local(art, c.hand()) + Vector3(0, 0, 0.5), 1.0, 0.5)
		paint(art, seal(), Vector3.UP * 0.04, 1.25, 0.4, {"initial": 1.0, "decay": 0.3})
		M.show(art)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	var art := beat(parent, skill, from, seconds + linger(0.3), "Flight")
	if art == null:
		return null
	var way := lay(from, to)
	toon(art, spear(), Vector3.ZERO, 1.15, way[0], seconds, {"travel": to - from, "decay": 0.97, "pop": 0.0})
	ink(art, dash("shot"), VINE_INK, Vector3.ZERO, Vector3(0.42, 0.42, way[1]), way[0], seconds + 0.25, {"draw": seconds, "hold": 0.05, "wipe": seconds + 0.12})
	M.show(art)
	return art


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60):
		return
	var art := beat(parent, skill, at, 0.75, "Hit")
	if art == null:
		return
	toon(art, bramble(), Vector3(0, -0.15, 0), 1.75, Vector3(0, at.x * 3.0, 0), 0.7, {"pop": 0.12, "decay": 0.66})
	toon(art, pow_star("grove", CREAM, GOLD, Color("9a3a10")), eye(art) * 0.9, 0.85, Vector3(-0.35, yaw_to_eye(art), 0.3), 0.2, {"pop": 0.07, "decay": 0.55})
	throw(art, flurry("grove_thorn", MIXED, 14, 5.0, 4.0, 0.42), Vector3.ZERO, 1.0, 0.75, {"gravity": 7.0})
	M.show(art)
