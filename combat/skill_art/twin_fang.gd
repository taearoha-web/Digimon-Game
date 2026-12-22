extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.1: Twin Fang. Two ghost daggers rise crossed over the shoulders; both strike at once
## and an X of night steel, as tall as the foe, is cut through it.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, hand_fan(2, 1.7, false, 0.5), Vector3(0, 1.0, -0.35), 1.25, Vector3(-0.25, 0, 0), t, {"pop": t * 0.8, "decay": 0.97})
		paint(art, seal(), Vector3.UP * 0.04, 1.2, t, {"decay": 0.92, "spin": 4.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, center, 0.8, "Fangs")
	if art:
		var mid := Vector3.UP * 1.05 + eye(art) * 0.55
		slash(art, CUT, mid, 1.55, 0.85, 0.75, {})
		slash(art, CUT, mid + eye(art) * 0.05, 1.55, 0.85 + PI / 2, 0.8, {"delay": 0.05})
		toon(art, pow_star("shade0", Color.WHITE, LILAC, INKED, 4, 0.2), mid + eye(art) * 0.1, 1.25, Vector3(-0.35, yaw_to_eye(art), 0.0), 0.22, {"pop": 0.06, "decay": 0.5})
		throw(art, shards(), Vector3.UP * 1.0, 1.0, 0.7, {"gravity": 8.0})
		M.show(art)
	return true
