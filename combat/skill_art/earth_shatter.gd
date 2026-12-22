extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.64: Earth Shatter (ปฐพีแตกแยก). The staff strikes and slabs of the mountain heave
## out of the ground in two rings, moss on their shoulders and gold crystal between them. The
## second form of Spore Burst.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 6.0)
	var art := gather(c, duration, 0.05)
	if art:
		paint(art, K.cracks("grove", LINE, GOLD, 12, 0.18), Vector3.UP * 0.05, r, t, {"initial": 0.1, "grow_time": 0.95, "decay": 0.98})
		toon(art, slabs(r), Vector3(0, -0.1, 0), Vector3(1.0, 0.22, 1.0), Vector3.ZERO, t, {"pop": t * 0.9, "decay": 0.98})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 6.0)
	var art := open(c, origin, 1.35, "Slabs")
	if art:
		toon(art, slabs(r), Vector3.ZERO, 1.0, Vector3.ZERO, 1.2, {"pop": 0.13, "decay": 0.72})
		paint(art, K.cracks("grove", LINE, GOLD, 12, 0.18), Vector3.UP * 0.05, r, 1.3, {"initial": 1.0, "decay": 0.6})
		throw(art, rubble(), Vector3.ZERO, 1.0, 1.0, {"gravity": 16.0, "drag": 0.8})
		throw(art, flurry("grove_shatter", LEAVES, 22, 4.0, 6.0, 0.45, "leaf", 0.26, r * 0.7), Vector3.ZERO, 1.0, 1.0, {"gravity": 9.0})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.9, 60, 3)
