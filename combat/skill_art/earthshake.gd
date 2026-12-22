extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.10: Earthshake. The staff comes down and obsidian teeth, veined with gold, break out
## of the ground in two rings along cracks of molten gold.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 4.8)
	var art := gather(c, duration, 0.05)
	if art:
		paint(art, K.cracks("lord", UMBER, GOLD, 11, 0.18), Vector3.UP * 0.05, r, t, {"initial": 0.1, "grow_time": 0.95, "decay": 0.98})
		toon(art, crags(r, 11, 1.7), Vector3(0, -0.1, 0), Vector3(1.0, 0.2, 1.0), Vector3.ZERO, t, {"pop": t * 0.9, "decay": 0.98})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 4.8)
	var art := open(c, origin, 1.2, "Crags", c.caster)
	if art:
		toon(art, crags(r, 11, 1.7), Vector3.ZERO, 1.0, Vector3.ZERO, 1.1, {"pop": 0.13, "decay": 0.7})
		paint(art, K.cracks("lord", UMBER, GOLD, 11, 0.18), Vector3.UP * 0.05, r, 1.15, {"initial": 1.0, "decay": 0.58})
		throw(art, flurry("lord_quake", ROYAL, 20, 3.6, 7.0, 0.4, "fang", 0.42, r * 0.6), Vector3.ZERO, 1.0, 0.95, {"gravity": 14.0})
		ink(art, arc("quake", -0.3, 5.6, 0.18), GOLD_CUT, Vector3.UP * 0.3, r, Vector3.ZERO, 0.6, {"initial": 0.3, "grow_time": 0.35, "draw": 0.1, "hold": 0.16, "wipe": 0.28})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.85, 3, "gold")
