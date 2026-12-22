extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.20: Fan of Knives. A hand fan of seven knives snaps open over the Assassin; they fly,
## each on its own stroke of violet, and stick where they land.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, hand_fan(7, 2.3), Vector3(0, 1.05, -0.3), 1.75, Vector3(-0.2, 0, 0), t, {"pop": t * 0.8, "decay": 0.97})
		paint(art, seal(), Vector3.UP * 0.04, 1.35, t, {"decay": 0.92, "spin": 4.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.5, "Throw", c.caster) if not c.lite else null
	if art:
		ink(art, arc("throw", -1.2, 1.2, 0.3), CUT, Vector3(0, 1.0, 0.1), 1.7, Vector3.ZERO, 0.45, {"draw": 0.07, "hold": 0.1, "wipe": 0.2})
		throw(art, shards(), Vector3(0, 1.0, 0.6), 0.7, 0.5)
		M.show(art)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	if not fly_ok(skill): return parent
	var art := beat(parent, skill, from, seconds + linger(0.24), "Flight")
	if art == null:
		return null
	var way := lay(from, to)
	toon(art, knife(), Vector3.ZERO, 1.25, way[0], seconds + 0.02, {"travel": to - from, "decay": 0.98, "pop": 0.0})
	ink(art, dash("shot"), STREAK, Vector3.ZERO, Vector3(0.3, 0.3, way[1]), way[0], seconds + 0.2, {"draw": seconds, "hold": 0.05, "wipe": seconds + 0.1})
	M.show(art)
	return art


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.95, 5)
