extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.10: Shadow Step. The Assassin's own shadow leaves on a stroke of ink, crosses to the
## foe in a blink and cuts straight down through it.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		paint(art, seal(), Vector3.UP * 0.04, 1.5, t, {"decay": 0.94, "spin": 5.0})
		toon(art, phantom(), Vector3(-0.95, 1.35, 1.3), 1.15, Vector3(-0.1, 0.25, 0), t, {"pop": t * 0.8, "decay": 0.97})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var way := center - origin
	way.y = 0.0
	var from := origin + Vector3.UP * 0.95
	var art := open(c, center, 0.85, "Cut")
	if art:
		var mid := Vector3.UP * 1.15 + eye(art) * 0.55
		slash(art, CUT, mid, 1.9, PI / 2 + 0.15, 0.8, {})
		toon(art, phantom(), -eye(art) * 0.2 + Vector3.UP * 1.15, 1.15, M.toward(art.global_basis.inverse() * way) if way.length() > 0.5 else Vector3.ZERO, 0.5, {"pop": 0.0, "decay": 0.45, "travel": art.global_basis.inverse() * way.normalized() * 1.8})
		throw(art, shards(), Vector3.UP * 1.0, 1.0, 0.75, {"gravity": 8.0})
		paint(art, seal(), Vector3.UP * 0.04, 1.5, 0.75, {"initial": 0.7, "grow_time": 0.1, "decay": 0.5, "spin": 3.0})
		M.show(art)
	var trail := beat(parent, skill, from, 0.6, "Streak") if c.hero and way.length() > 1.0 else null
	if trail:
		var lie := lay(from, center + Vector3.UP * 0.95)
		ink(trail, dash("step", 1.5), STREAK, Vector3.ZERO, Vector3(0.95, 0.95, lie[1]), lie[0], 0.55, {"draw": 0.05, "hold": 0.16, "wipe": 0.3})
		M.show(trail)
	return true
