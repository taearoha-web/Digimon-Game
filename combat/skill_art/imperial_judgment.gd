extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.100: Imperial Judgment. The black throne rises behind the Lord, and the ground he
## judges becomes the inside of a crown: its golden points, each with a stone, stand up along
## the whole rim, and thunder is passed on everyone within. The last form of Earthshake.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 9.0)
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, throne(), -eye(art) * 1.5 + Vector3.UP * 0.9, 1.3, Vector3(0, yaw_to_eye(art), 0), t, {"initial": 0.7, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98})
		paint(art, field("gold"), Vector3.UP * 0.05, r, t, {"initial": 0.1, "grow_time": 0.9, "decay": 0.98, "spin": -0.3})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 9.0)
	var art := open(c, origin, 1.7, "Crown", c.caster)
	if art:
		toon(art, crown_wall(r), Vector3.ZERO, 1.0, Vector3.ZERO, 1.55, {"pop": 0.2, "decay": 0.76})
		toon(art, throne(), -eye(art) * 1.5 + Vector3.UP * 0.9, 1.5, Vector3(0, yaw_to_eye(art), 0), 1.55, {"initial": 0.87, "grow_time": 0.12, "pop": 0.0, "decay": 0.76})
		toon(art, verdict(r), Vector3.ZERO, 1.0, Vector3(0, yaw_to_eye(art) + PI, 0), 0.8, {"draw": 0.07, "hold": 0.32, "wipe": 0.24, "pop": 0.0, "decay": 0.98, "delay": 0.02})
		paint(art, field("gold"), Vector3.UP * 0.05, r, 1.6, {"initial": 0.98, "decay": 0.66, "spin": -0.3})
		throw(art, flurry("lord_judgment", ROYAL, 34, 5.0, 8.5, 0.52, "fang", 0.32, r * 0.6), Vector3.ZERO, 1.0, 1.4, {"gravity": 9.0})
		ink(art, arc("quake", -0.3, 5.6, 0.18), GOLD_CUT, Vector3.UP * 0.35, r * 0.96, Vector3.ZERO, 0.7, {"initial": 0.25, "grow_time": 0.35, "draw": 0.1, "hold": 0.24, "wipe": 0.3})
		M.show(art)
	return true


## Seven bolts over the far side (+Z) of a disc of [param radius] metres: none ever stands
## between the player and the Lord.
static func verdict(radius: float) -> ArrayMesh:
	return mesh("lord_verdict_%d" % int(radius * 10), func(b: K.Builder):
		for i in 7:
			var a := lerpf(-1.9, 1.9, i / 6.0)
			upright(b, Vector3(sin(a), 0, cos(a)) * radius * (0.86 if i % 2 == 0 else 0.6), 4.6))


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 1.15, 4, "gold")
