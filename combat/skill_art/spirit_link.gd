extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.72: Spirit Link (ประสานวิญญาณ). The forest's own spirit, a stag with golden
## antlers in leaf, raises its head behind the Summoner, and cords of gold run out from it to
## every creature and friend. The second form of Forest Blessing.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, stag(), -eye(art) * 1.0 + Vector3.UP * 2.95, 1.4, Vector3(0.12, yaw_to_eye(art), 0), t, {"initial": 0.7, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98, "slide": Vector3(0, -1.4, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, seal("gold"), Vector3.UP * 0.04, 1.8, t, {"decay": 0.96, "spin": 1.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.5, "Spirit", c.caster)
	if art:
		toon(art, stag(), -eye(art) * 1.0 + Vector3.UP * 2.95, 1.6, Vector3(0.12, yaw_to_eye(art), 0), 1.35, {"initial": 0.87, "grow_time": 0.12, "pop": 0.0, "decay": 0.72})
		paint(art, seal("gold"), Vector3.UP * 0.04, 2.4, 1.4, {"initial": 0.75, "grow_time": 0.15, "decay": 0.62, "spin": 1.0})
		toon(art, leaf_cup("link", 10, 0.5, 0.8, 1.0, 0.24, MIXED), Vector3.ZERO, 1.5, Vector3.ZERO, 1.15, {"pop": 0.2, "decay": 0.66})
		ink(art, coil("link", 3, 1.2), GOLD_INK, Vector3.UP * 0.1, Vector3(1.4, 2.5, 1.4), Vector3.ZERO, 1.05, {"draw": 0.3, "hold": 0.3, "wipe": 0.45, "spin": 2.0})
		throw(art, flurry("grove_link", [[AMBER, GOLD, Color("7a3a08")], [JADE, LIME, LINE]], 16, 2.4, 5.0, 0.38, "leaf", 0.26, 1.0), Vector3.ZERO, 1.0, 1.3, {"gravity": 3.0})
		M.show(art)
	var cords := open(c, origin, 0.9, "Cords") if c.hero else null
	if cords:
		for friend in M.allies(c, 12.0, 4):
			var from := origin + Vector3.UP * 1.3
			var way := lay(cords.to_local(from), cords.to_local((friend as Node3D).global_position + Vector3.UP * 0.9))
			ink(cords, dash("cord", 0.9), GOLD_INK, cords.to_local(from), Vector3(0.3, 0.3, way[1]), way[0], 0.85, {"draw": 0.2, "hold": 0.3, "wipe": 0.35})
		M.show(cords)
	return true
