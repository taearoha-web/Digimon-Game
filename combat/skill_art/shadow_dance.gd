extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.50: Shadow Dance. The shadow leaves the Assassin and dances: it darts from foe to foe
## on strokes of ink, and leaves a cut standing across every one of them.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, phantom(), Vector3(-1.1, 1.35, 1.2), 1.1, Vector3(-0.1, 0.3, 0), t, {"pop": t * 0.7, "decay": 0.97})
		toon(art, phantom(), Vector3(1.1, 1.35, 1.2), 1.1, Vector3(-0.1, -0.3, 0), t, {"pop": t * 0.7, "decay": 0.97, "delay": 0.04})
		paint(art, seal(), Vector3.UP * 0.04, 1.8, t, {"decay": 0.94, "spin": 5.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.75, "Leave", c.caster) if not c.lite else null
	if art:
		paint(art, seal(), Vector3.UP * 0.04, 2.1, 0.7, {"initial": 0.86, "decay": 0.45, "spin": 5.0})
		throw(art, bats(), Vector3.UP * 0.3, 0.9, 0.7, {"gravity": -0.8, "drag": 1.0})
		M.show(art)
	return true


static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var art := beat(parent, skill, from, 0.7, "Link") if link_ok(skill) else null
	if art == null:
		return
	var way := lay(from, to)
	ink(art, dash("legion", 1.3), STREAK, Vector3.ZERO, Vector3(0.75, 0.75, way[1]), way[0], 0.6, {"draw": 0.06, "hold": 0.22, "wipe": 0.26})
	toon(art, phantom(), Vector3.ZERO, 0.95, way[0], 0.3, {"travel": (to - from) * 1.6, "pop": 0.0, "decay": 0.5})
	M.show(art)


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60, 6 if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.65, "Cut")
	if art == null:
		return
	slash(art, CUT, eye(art) * 0.5, 1.35, 0.8 if int(at.x * 3.0) % 2 == 0 else -0.8, 0.6, {"hold": 0.24})
	throw(art, shards(), Vector3.ZERO, 0.85, 0.65, {"gravity": 8.0})
	M.show(art)
