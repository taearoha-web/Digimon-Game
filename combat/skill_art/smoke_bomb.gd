extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.30: Smoke Bomb. A round bomb with a spitting fuse is tossed at the feet; it bursts
## into a wall of painted smoke with eyes peering out of it.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 5.0)
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, bomb(), Vector3(0.0, 1.5, 0.5), 1.6, Vector3(0, 0, 0.2), t, {"initial": 0.5, "grow_time": 0.5, "pop": 0.0, "decay": 0.98, "spin": 5.0, "slide": Vector3(0.3, 1.1, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, field(), Vector3.UP * 0.05, r, t, {"initial": 0.15, "grow_time": 0.8, "decay": 0.97})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 5.0)
	var art := open(c, origin, 1.35, "Smoke", c.caster)
	if art:
		toon(art, smoke(r, 15, 0.78), Vector3.ZERO, 1.0, Vector3.ZERO, 1.25, {"initial": 0.4, "grow_time": 0.16, "pop": 0.2, "decay": 0.66, "spin": 0.35})
		toon(art, smoke(r * 0.55, 7, 0.6, 0), Vector3.ZERO, 1.0, Vector3.ZERO, 0.9, {"initial": 0.4, "grow_time": 0.2, "pop": 0.2, "decay": 0.5, "spin": -0.5, "delay": 0.04})
		paint(art, field(), Vector3.UP * 0.05, r, 1.2, {"initial": 0.98, "decay": 0.55})
		throw(art, flurry("shade_bomb", [[CRIMSON, GOLD, BLOOD], [GOLD, Color.WHITE, CRIMSON]], 16, 7.0, 5.0, 0.34, "fang", 0.3, 0.4), Vector3.UP * 0.3, 1.0, 0.6, {"gravity": 9.0})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.7, 3)
