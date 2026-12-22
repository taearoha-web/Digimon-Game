extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.80: Eclipse Fang. The sun goes black behind the prey, and out of it two rows of steel
## fangs snap shut on it from above and below. The last form of Twin Fang.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, hand_fan(4, 2.4, true, 0.5), Vector3(0, 1.0, -0.35), 1.7, Vector3(-0.25, 0, 0), t, {"pop": t * 0.8, "decay": 0.97})
		paint(art, seal("red"), Vector3.UP * 0.04, 1.9, t, {"decay": 0.94, "spin": 5.0})
		M.show(art)
	var sun := open(c, c.point, t + 0.03, "Sun")
	if sun:
		toon(sun, eclipse(), -eye(sun) * 1.4 + Vector3.UP * 1.9, 1.6, Vector3(-0.15, yaw_to_eye(sun), 0), t + 0.03, {"initial": 0.2, "grow_time": 0.9, "pop": 0.0, "decay": 0.98})
		M.show(sun)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, center, 1.2, "Jaws")
	if art:
		var near := eye(art)
		var turn := yaw_to_eye(art)
		toon(art, jaws(), Vector3.UP * 1.15 + near * 0.35, 1.25, Vector3(0, turn, PI), 0.95, {"pop": 0.0, "decay": 0.7, "slide": Vector3(0, 1.7, 0), "slide_time": 0.1, "slide_ease": 2.0})
		toon(art, jaws(), Vector3.UP * 1.15 + near * 0.35, 1.25, Vector3(0, turn, 0), 0.95, {"pop": 0.0, "decay": 0.7, "slide": Vector3(0, -1.4, 0), "slide_time": 0.1, "slide_ease": 2.0})
		toon(art, eclipse(), -near * 1.4 + Vector3.UP * 1.9, 1.95, Vector3(-0.15, turn, 0), 1.1, {"initial": 0.82, "grow_time": 0.1, "pop": 0.0, "decay": 0.68})
		throw(art, flurry("shade_fang", PETALS, 22, 5.6, 5.0, 0.45, "fang", 0.3, 0.4), Vector3.UP * 1.1, 1.0, 1.0, {"gravity": 8.0})
		paint(art, seal("red"), Vector3.UP * 0.04, 2.3, 1.1, {"initial": 0.4, "grow_time": 0.15, "decay": 0.55, "spin": 1.5})
		M.show(art)
	return true


## The lower jaw: five steel fangs, points up to the origin (XY); the upper is the same
## turned over.
static func jaws() -> ArrayMesh:
	return mesh("shade_jaws", func(b: K.Builder):
		for i in 5:
			var x := (i - 2.0) * 0.46
			var long: float = [1.0, 1.45, 0.95, 1.45, 1.0][i]
			var top := -0.05 if i % 2 == 1 else -0.35
			vine(b, [Vector3(x * 1.25, top - long, -0.25), Vector3(x * 1.2, top - long * 0.5, 0.0), Vector3(x, top, 0.12)], 0.2, 0.01, MOONLIT, VIOLET, INKED, 0.04, 5, 6)
		vine(b, [Vector3(-1.35, -1.0, -0.4), Vector3(-0.7, -1.5, -0.1), Vector3(0, -1.62, 0.0), Vector3(0.7, -1.5, -0.1), Vector3(1.35, -1.0, -0.4)], 0.2, 0.2, CRIMSON, WINE, BLOOD, 0.045, 4, 6)
		b.phase = 0.0)
