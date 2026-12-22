extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.15: Electric Spike. A cartoon bolt of gold leaps from the staff to the first foe and
## on from foe to foe, and a spike of lightning stands up through each.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, storm_star(), c.local(art, c.hand()) + Vector3(0, 0.5, 0.5), 0.8, Vector3.ZERO, t, {"initial": 0.2, "grow_time": 0.7, "pop": 0.0, "decay": 0.98, "spin": 9.0})
		paint(art, seal("gold"), Vector3.UP * 0.04, 1.5, t, {"decay": 0.92, "spin": 2.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.6, "Spark", c.caster) if not c.lite else null
	if art:
		paint(art, seal("gold"), Vector3.UP * 0.04, 1.7, 0.55, {"initial": 0.88, "decay": 0.4, "spin": 2.0})
		throw(art, flurry("lord_spark", GOLDS, 12, 4.0, 3.0, 0.34, "fang", 0.24, 0.3), c.local(art, c.hand()) + Vector3(0, 0.3, 0.4), 1.0, 0.5)
		M.show(art)
	return true


## A ball of short bolts round a pale heart (radius about 0.7).
static func storm_star() -> ArrayMesh:
	return pow_star("lord_storm", Color.WHITE, GOLD, UMBER, 6, 0.3)


static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var art := beat(parent, skill, from, 0.68, "Link") if link_ok(skill) else null
	if art == null:
		return
	var way := lay(from, to)
	toon(art, bolt(), Vector3.ZERO, Vector3(1.0, 1.0, way[1]), way[0], 0.62, {"draw": 0.05, "hold": 0.34, "wipe": 0.18, "pop": 0.0, "decay": 0.98})
	M.show(art)


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60, 5 if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.85, "Spike")
	if art == null:
		return
	toon(art, spike_bolt(3.0), Vector3(0, -at.y, 0), 1.0, Vector3(0, yaw_to_eye(art), 0), 0.8, {"draw": 0.06, "hold": 0.4, "wipe": 0.24, "pop": 0.0, "decay": 0.98})
	throw(art, flurry("lord_gold", GOLDS, 10, 5.0, 3.6, 0.36, "fang", 0.26, 0.3), Vector3.ZERO, 0.9, 0.6, {"gravity": 8.0})
	M.show(art)
