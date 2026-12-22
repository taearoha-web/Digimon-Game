extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.100: Oblivion Requiem. The sun goes black behind the Assassin in a corona of
## crimson flame, a crown of giant swords stands up along the whole rim, and everything
## inside it is cut by one last storm of crimson strokes.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 9.0)
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, eclipse(), -eye(art) * 3.0 + Vector3.UP * 3.4, 1.7, Vector3(-0.15, yaw_to_eye(art), 0), t, {"initial": 0.3, "grow_time": 0.9, "pop": 0.0, "decay": 0.98, "slide": Vector3(0, -2.0, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, field("red"), Vector3.UP * 0.05, r, t, {"initial": 0.12, "grow_time": 0.85, "decay": 0.98, "spin": 0.4})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 9.0)
	var art := open(c, origin, 1.6, "Requiem", c.caster)
	if art:
		toon(art, swords(r), Vector3.ZERO, 1.0, Vector3.ZERO, 1.45, {"pop": 0.18, "decay": 0.74})
		toon(art, eclipse(), -eye(art) * 3.0 + Vector3.UP * 3.4, 2.2, Vector3(-0.15, yaw_to_eye(art), 0), 1.4, {"initial": 0.78, "grow_time": 0.12, "pop": 0.0, "decay": 0.72})
		ink(art, cuts("requiem", 22, r, 2.8, 0.55, 0.36), RED_CUT, Vector3.ZERO, 1.0, Vector3.ZERO, 0.95, {"draw": 0.08, "hold": 0.24, "wipe": 0.22, "decay": 0.98})
		paint(art, field("red"), Vector3.UP * 0.05, r, 1.5, {"initial": 0.98, "decay": 0.64, "spin": 0.4})
		throw(art, flurry("shade_requiem", PETALS, 34, 5.0, 7.5, 0.55, "petal", 0.3, r * 0.6), Vector3.UP * 0.3, 1.0, 1.4, {"gravity": 7.0})
		M.show(art)
	return true


## The crown of swords round a disc of [param radius] metres, points to the sky.
static func swords(radius: float) -> ArrayMesh:
	return mesh("shade_swords_%d" % int(radius * 10), func(b: K.Builder):
		for i in 22:
			var out := ring_dir(i, 22)
			var big := i % 2 == 0
			var side := Vector3(out.z, 0, -out.x)
			var y := (Vector3.UP + out * 0.2).normalized()
			var at := out * (radius - 0.5)
			foot(b, at, 0.06 * fposmod(i * 0.38, 1.0))
			dagger(b, Transform3D(Basis(side, y, side.cross(y)), at + Vector3.UP * 0.3), 3.0 if big else 1.9, not big)
		foot(b, Vector3.ZERO))


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 1.15, 4, true)
