extends RefCounted
## Lancer Lv.90 "Gale Cyclone" (7.5 m round, slows): three whirlwinds. Wind-up: a pinwheel as
## wide as a house and the first ribbon. Release: a great whirlwind opens round the lancer,
## three small ones run round the rim, blades of wind sweep between them.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := c.root(T.ground(origin), duration + 0.1, "Gather", T.ground(origin), duration)
	T.printed(r, T.pinwheel("wind", T.TEAL, T.STEEL), 2.8, 0.0, duration + 0.08, 8.0, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.06})
	T.stretch(r, T.show(r, T.twist("cyclone", T.TEAL, 1.5, 0.11, 0.42, 1.0, 2), Vector3.ZERO, 1.0, Vector3.ZERO, 0.0, duration + 0.02, {"spin": Vector3(0, -11.0, 0), "scale_curve": [0.0, 0.1, duration, 0.7], "fout": 0.01}), Vector3(2.2, 3.4, 2.2))
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.4)
	var r := c.root(T.ground(origin), 1.4 - 0.1, "Cyclone", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var rad := float(skill.get("radius", 7.5))
	T.stretch(r, T.show(r, T.twist("cyclone", T.TEAL, 1.5, 0.11, 0.42, 1.0, 2), Vector3.ZERO, 1.0, Vector3.ZERO, 0.0, 0.8, {"spin": Vector3(0, -12.0, 0), "scale_curve": [0.0, 0.6, 0.14, 1.08, 0.55, 1.0, 0.8, 1.3], "fout": 0.26}), Vector3(2.9, 4.0, 2.9))
	# The three little ones ride one turning mesh round the rim.
	T.stretch(r, T.show(r, _trio(), Vector3.ZERO, 1.0, Vector3.ZERO, 0.03, 0.85, {"spin": Vector3(0, -3.6, 0), "scale_curve": [0.0, 0.3, 0.2, 1.0, 0.6, 1.0, 0.85, 1.2], "fout": 0.28}), Vector3(rad * 0.72, 2.3, rad * 0.72))
	T.show(r, T.blades("wind4", T.TEAL, 4, 0.3), Vector3.UP * 0.3, rad, Vector3.ZERO, 0.0, 0.7, {"spin": Vector3(0, -6.0, 0), "scale_curve": [0.0, 0.3, 0.16, 0.97, 0.7, 1.03], "fout": 0.32})
	if c.has(1):
		T.show(r, T.blades("pearl", T.PEARL, 3, 0.26), Vector3.UP * 0.55, rad * 0.62, Vector3(0.0, 0.6, 0), 0.06, 0.62, {"spin": Vector3(0, -9.0, 0), "scale_curve": [0.0, 0.3, 0.16, 1.0], "fout": 0.28})
	T.printed(r, T.pinwheel("wind", T.TEAL, T.STEEL), rad * 0.55, 0.0, 1.1, -4.0)
	T.pool(r, rad, T.TEAL.lo, T.TEAL.hi, 0.0, 1.1, 0.4)
	T.shock(r, Vector3.ZERO, rad, T.TEAL, 0.0, 0.6, 0.8)
	T.shock(r, Vector3.UP * 0.01, rad * 0.8, T.PEARL, 0.16, 0.55, 0.6)
	var fx := T.bits(c, r)
	fx.whirl("leaf", rad * 0.8, 2.6, 24, T.TEAL, 0.0, 1.0, 0.46, 7.0, 1.2)
	fx.flush()
	return true


static func _trio() -> Mesh:
	return T.keep("ln_trio", func():
		var st := SurfaceTool.new()
		for k in 3:
			var a := TAU * float(k) / 3.0
			st.append_from(T.twist("small", T.SKY, 1.7, 0.17, 0.35, 1.0, 1), 0, Transform3D(Basis.from_scale(Vector3(0.17, 1, 0.17)), Vector3(sin(a), 0, cos(a))))
		return st.commit())


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.1, "teal", T.TEAL, T.IVORY, "leaf", false)
