extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.5: Vine Lash. Three living whips uncoil from the staff, snap round to their
## foes and crack a rose-red leaf blade on each.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, leaf_cup("lash", 6, 0.75, 0.9, 1.1, 0.24), Vector3.ZERO, 1.0, Vector3.ZERO, t, {"pop": t * 0.9, "decay": 0.95, "spin": -3.0})
		paint(art, seal(), Vector3.UP * 0.04, 1.45, t, {"decay": 0.92, "spin": 2.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.55, "Uncoil", c.caster) if not c.lite else null
	if art:
		toon(art, leaf_cup("lash", 6, 0.75, 0.9, 1.1, 0.24), Vector3.ZERO, 1.0, Vector3(0, -0.9, 0), 0.4, {"pop": 0.0, "decay": 0.3, "spin": -3.0})
		throw(art, flurry("grove_lash", LEAVES, 10, 3.6, 2.4, 0.38), Vector3(0, 1.0, 0.4), 1.0, 0.55)
		M.show(art)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	if not fly_ok(skill): return parent
	var life := seconds + linger(0.36)
	var art := beat(parent, skill, from, life, "Whip")
	if art == null:
		return null
	var way := lay(from, to)
	var bend := 0.9 if int(absf(to.x * 3.0) + absf(to.z)) % 2 == 0 else -0.9
	toon(art, whip(bend), Vector3.ZERO, Vector3(1.15, 1.15, way[1]), way[0], life, {"draw": seconds, "hold": seconds + 0.12, "wipe": 0.22, "pop": 0.0, "decay": 0.97})
	M.show(art)
	return art


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 1.05, 60, 3)
