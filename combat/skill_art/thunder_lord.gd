extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.70: Thunder Lord. The thunder god's hoop of drums swings up behind the Lord; they
## beat once, great bolts drop out of the sky on every foe and others leap between them. The
## second form of Electric Spike.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, drums(), -eye(art) * 0.9 + Vector3.UP * 1.9, 1.15, Vector3(-0.15, yaw_to_eye(art), 0), t, {"initial": 0.7, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98, "slide": Vector3(0, -1.2, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, seal("gold"), Vector3.UP * 0.04, 2.0, t, {"decay": 0.95, "spin": 2.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.15, "Drums", c.caster) if not c.lite else null
	if art:
		toon(art, drums(), -eye(art) * 0.9 + Vector3.UP * 1.9, 1.3, Vector3(-0.15, yaw_to_eye(art), 0), 1.05, {"initial": 0.88, "grow_time": 0.1, "pop": 0.0, "decay": 0.7})
		paint(art, seal("gold"), Vector3.UP * 0.04, 2.5, 1.05, {"initial": 0.8, "grow_time": 0.12, "decay": 0.55, "spin": 2.0})
		throw(art, flurry("lord_spark", GOLDS, 12, 4.0, 3.0, 0.34, "fang", 0.24, 0.3), Vector3.UP * 1.6, 1.3, 0.7)
		M.show(art)
	return true


static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var art := beat(parent, skill, from, 0.72, "Link") if link_ok(skill) else null
	if art == null:
		return
	var way := lay(from, to)
	toon(art, bolt("dark"), Vector3.ZERO, Vector3(1.15, 1.15, way[1]), way[0], 0.66, {"draw": 0.06, "hold": 0.36, "wipe": 0.2, "pop": 0.0, "decay": 0.98})
	M.show(art)


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60, 7 if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.95, "Bolt")
	if art == null:
		return
	toon(art, spike_bolt(5.4), Vector3(0, -at.y, 0), Vector3(1.35, 1.0, 1.35), Vector3(0, yaw_to_eye(art), 0), 0.88, {"draw": 0.06, "hold": 0.44, "wipe": 0.26, "pop": 0.0, "decay": 0.98})
	throw(art, flurry("lord_gold", GOLDS, 10, 5.0, 3.6, 0.36, "fang", 0.26, 0.3), Vector3.ZERO, 1.1, 0.7, {"gravity": 8.0})
	M.show(art)
