extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.60: Nature's Wrath. The ground answers: a bridge of thorned briar leaps from the
## staff to the first foe and on from foe to foe, a rose breaking open on every one of them.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, leaf_cup("wrath", 9, 0.6, 1.1, 1.35, 0.26, MIXED), Vector3.ZERO, 1.1, Vector3.ZERO, t, {"pop": t * 0.9, "decay": 0.95, "spin": 2.0})
		paint(art, seal("root"), Vector3.UP * 0.04, 1.9, t, {"decay": 0.92, "spin": -1.5})
		ink(art, coil("wrath", 3), VINE_INK, Vector3.UP * 0.1, Vector3(1.3, 2.0, 1.3), Vector3.ZERO, t, {"draw": t * 0.8, "hold": t, "spin": -4.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.9, "Root", c.caster) if not c.lite else null
	if art:
		toon(art, leaf_cup("wrath", 9, 0.6, 1.1, 1.35, 0.26, MIXED), Vector3.ZERO, 1.1, Vector3.ZERO, 0.7, {"pop": 0.0, "decay": 0.55, "spin": 2.0})
		paint(art, seal("root"), Vector3.UP * 0.04, 2.2, 0.85, {"initial": 0.86, "decay": 0.5, "spin": -1.5})
		throw(art, flurry("grove_lash", LEAVES, 10, 3.6, 2.4, 0.38), Vector3(0, 1.0, 0.4), 1.2, 0.6)
		M.show(art)
	return true


static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var art := beat(parent, skill, from, 0.85, "Link") if link_ok(skill) else null
	if art == null:
		return
	var way := lay(from, to)
	toon(art, bramble_link(), Vector3.ZERO, Vector3(1.0, 1.0, way[1]), way[0], 0.8, {"draw": 0.1, "hold": 0.38, "wipe": 0.26, "pop": 0.0, "decay": 0.97})
	M.show(art)


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60, 6 if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.9, "Rose")
	if art == null:
		return
	toon(art, rose(), eye(art) * 0.45 - Vector3.UP * 0.1, 1.05, Vector3(PI / 2 - 0.75, yaw_to_eye(art), 0), 0.75, {"pop": 0.16, "decay": 0.6})
	throw(art, flurry("grove_rose", PETALS, 9, 4.0, 3.4, 0.34, "petal", 0.32), Vector3.ZERO, 1.0, 0.8)
	M.show(art)
