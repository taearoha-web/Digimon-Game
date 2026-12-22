extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.80: Midnight Execution. A clock's face is drawn under the foes; its hands meet at
## twelve, and the executioner's sword, as tall as a house, falls on the middle of it with
## twelve lesser blades on the hours.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 7.0)
	var art := open(c, c.point, t, "windup")
	if art:
		paint(art, clock(), Vector3.UP * 0.05, r, t, {"initial": 0.12, "grow_time": 0.6, "decay": 0.99})
		toon(art, greatblade(), Vector3.UP * 3.4, Vector3(8.0, 5.2, 7.0), Vector3(0, yaw_to_eye(art), 0), t, {"initial": 0.1, "grow_time": 0.6, "pop": 0.0, "decay": 0.99})
		M.show(art)
	var feet := gather(c, duration, 0.05)
	if feet:
		paint(feet, seal("red"), Vector3.UP * 0.04, 1.5, t, {"decay": 0.94, "spin": 4.0})
		M.show(feet)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 7.0)
	var art := open(c, center, 1.45, "Midnight")
	if art:
		toon(art, greatblade(), -Vector3.UP * 0.25, Vector3(8.0, 5.2, 7.0), Vector3(0, yaw_to_eye(art), 0), 1.25, {"pop": 0.0, "decay": 0.74, "slide": Vector3(0, 3.6, 0), "slide_time": 0.07, "slide_ease": 2.0})
		paint(art, clock(), Vector3.UP * 0.05, r, 1.35, {"initial": 0.98, "decay": 0.62})
		toon(art, hours(r), Vector3.ZERO, 1.0, Vector3.ZERO, 1.2, {"pop": 0.0, "decay": 0.72, "fall": Vector3(0, 5.0, 0), "fall_time": 0.08})
		ink(art, arc("midnight", -0.3, 5.6, 0.2), RED_CUT, Vector3.UP * 0.35, r, Vector3.ZERO, 0.65, {"draw": 0.14, "hold": 0.16, "wipe": 0.28})
		throw(art, flurry("shade_midnight", PETALS, 28, 6.0, 7.0, 0.5, "fang", 0.3, 1.2), Vector3.UP * 0.3, 1.0, 1.1, {"gravity": 10.0})
		M.show(art)
	return true


## The blades of the hours, planted point down round a disc of [param radius] metres.
static func hours(radius: float) -> ArrayMesh:
	return mesh("shade_hours_%d" % int(radius * 10), func(b: K.Builder):
		for i in 12:
			var out := ring_dir(i, 12)
			var big := i % 3 == 0
			var side := Vector3(out.z, 0, -out.x)
			var s := 2.0 if big else 1.4
			var at := out * radius * 0.82
			foot(b, at, 0.01 * i)
			var y := (Vector3.DOWN - out * 0.12).normalized()
			dagger(b, Transform3D(Basis(side, y, side.cross(y)), at + Vector3.UP * s * 0.82), s, big)
		foot(b, Vector3.ZERO))


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 1.0, 4, true)
