extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.90: Earth Dominion. The ground belongs to the empire: obelisks banded in gold rise
## along the whole border, crags of obsidian inside them, and the Lord's own standards plant
## themselves behind him. The second form of Earthshake.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 8.0)
	var art := gather(c, duration, 0.05)
	if art:
		paint(art, field("gold"), Vector3.UP * 0.05, r, t, {"initial": 0.12, "grow_time": 0.85, "decay": 0.98})
		toon(art, obelisks(r, 14, 3.4), Vector3(0, -0.1, 0), Vector3(1.0, 0.18, 1.0), Vector3.ZERO, t, {"pop": t * 0.9, "decay": 0.98})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 8.0)
	var art := open(c, origin, 1.45, "Obelisks", c.caster)
	if art:
		toon(art, obelisks(r, 14, 3.4), Vector3.ZERO, 1.0, Vector3.ZERO, 1.35, {"pop": 0.17, "decay": 0.74})
		toon(art, crags(r * 0.68, 13, 1.7, false), Vector3.ZERO, 1.0, Vector3.ZERO, 1.2, {"pop": 0.13, "decay": 0.7, "delay": 0.04})
		paint(art, field("gold"), Vector3.UP * 0.05, r, 1.4, {"initial": 0.98, "decay": 0.62})
		toon(art, banners(3, 3.8, 1.5), -eye(art) * 1.1, 1.0, Vector3(0, yaw_to_eye(art), 0), 1.3, {"pop": 0.18, "decay": 0.74})
		throw(art, flurry("lord_dominion", ROYAL, 28, 4.6, 8.5, 0.46, "fang", 0.42, r * 0.6), Vector3.ZERO, 1.0, 1.1, {"gravity": 14.0})
		ink(art, arc("quake", -0.3, 5.6, 0.18), GOLD_CUT, Vector3.UP * 0.3, r, Vector3.ZERO, 0.65, {"initial": 0.3, "grow_time": 0.35, "draw": 0.1, "hold": 0.2, "wipe": 0.3})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 1.0, 4, "gold")
