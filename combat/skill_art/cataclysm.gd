extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.96: Cataclysm (มหาวิบัติ). The forest rises: roots as thick as pillars, armed with
## gold thorns, tear out along the whole rim and arch over the foes, a second ring close
## behind, while a giant lotus lifts the Summoner. The last form of Spore Burst.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 9.0)
	var art := gather(c, duration, 0.05)
	if art:
		paint(art, field("root"), Vector3.UP * 0.05, r, t, {"initial": 0.1, "grow_time": 0.9, "decay": 0.98, "spin": 0.4})
		toon(art, lotus(), Vector3.ZERO, 1.9, Vector3.ZERO, t, {"initial": 0.15, "grow_time": 0.95, "pop": 0.0, "decay": 0.98})
		toon(art, claws("doom", r, 13, 2.5, 0.34), Vector3(0, -0.1, 0), Vector3(1.0, 0.3, 1.0), Vector3.ZERO, t, {"draw": t * 2.2, "pop": 0.0, "decay": 0.98, "delay": t * 0.2})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 9.0)
	var art := open(c, origin, 1.5, "Roots")
	if art:
		toon(art, claws("doom", r, 13, 2.5, 0.34), Vector3.ZERO, 1.0, Vector3.ZERO, 1.35, {"draw": 0.16, "hold": 0.78, "wipe": 0.45, "pop": 0.0, "decay": 0.97})
		toon(art, lotus(), Vector3.ZERO, 2.5, Vector3.ZERO, 1.25, {"initial": 0.76, "grow_time": 0.12, "pop": 0.0, "decay": 0.72, "spin": 0.3})
		paint(art, field("root"), Vector3.UP * 0.05, r, 1.4, {"initial": 0.98, "decay": 0.6, "spin": 0.4})
		toon(art, claws("doom_in", r * 0.55, 8, 1.7, 0.24), Vector3.ZERO, 1.0, Vector3(0, 0.3, 0), 1.2, {"draw": 0.14, "hold": 0.68, "wipe": 0.4, "pop": 0.0, "decay": 0.97, "delay": 0.07})
		throw(art, flurry("grove_doom", MIXED, 34, 6.0, 9.0, 0.62, "leaf", 0.26, r * 0.6), Vector3.ZERO, 1.0, 1.3, {"gravity": 10.0})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 1.1, 60, 4)
