extends RefCounted
## Lancer Lv.60 "Typhoon Spear" (6.5 m round, slows): the typhoon. Wind-up: a pinwheel and a
## rising ribbon. Release: a whirlwind of solid ribbons opens round the lancer like a cup,
## lances ride it round, crescent blades sweep to the rim.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := c.root(T.ground(origin), duration + 0.1, "Gather", T.ground(origin), duration)
	T.printed(r, T.pinwheel("wind", T.TEAL, T.STEEL), 2.2, 0.0, duration + 0.08, 8.0, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.06})
	T.stretch(r, T.show(r, T.twist("typhoon", T.TEAL, 1.5, 0.14, 0.5, 1.0, 2), Vector3.ZERO, 1.0, Vector3.ZERO, 0.0, duration + 0.02, {"spin": Vector3(0, -10.0, 0), "scale_curve": [0.0, 0.1, duration, 0.7], "fout": 0.01}), Vector3(1.9, 2.6, 1.9))
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.2)
	var r := c.root(T.ground(origin), 1.2 - 0.1, "Typhoon", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var rad := float(skill.get("radius", 6.5))
	T.stretch(r, T.show(r, T.twist("typhoon", T.TEAL, 1.5, 0.14, 0.5, 1.0, 2), Vector3.ZERO, 1.0, Vector3.ZERO, 0.0, 0.7, {"spin": Vector3(0, -11.0, 0), "scale_curve": [0.0, 0.6, 0.14, 1.08, 0.5, 1.0, 0.7, 1.3], "fout": 0.24}), Vector3(2.6, 3.4, 2.6))
	T.show(r, T.blades("wind4", T.TEAL, 4, 0.3), Vector3.UP * 0.3, rad, Vector3.ZERO, 0.0, 0.6, {"spin": Vector3(0, -7.0, 0), "scale_curve": [0.0, 0.3, 0.16, 0.97, 0.6, 1.03], "fout": 0.28})
	if c.has(1):
		T.show(r, T.blades("sky", T.SKY, 3, 0.28), Vector3.UP * 0.6, rad * 0.66, Vector3(0.0, 0.6, 0), 0.05, 0.55, {"spin": Vector3(0, -10.0, 0), "scale_curve": [0.0, 0.3, 0.16, 1.0], "fout": 0.26})
	T.show(r, _wheel(), Vector3.UP * 1.25, rad * 0.6, Vector3.ZERO, 0.02, 0.75, {"spin": Vector3(0, -9.0, 0), "scale_curve": [0.0, 0.4, 0.16, 1.0], "fout": 0.25})
	T.printed(r, T.pinwheel("wind", T.TEAL, T.STEEL), rad * 0.5, 0.0, 0.95, -4.0)
	T.shock(r, Vector3.ZERO, rad, T.TEAL, 0.0, 0.55, 0.8)
	T.shock(r, Vector3.UP * 0.01, rad * 0.8, T.SKY, 0.14, 0.5, 0.6)
	var fx := T.bits(c, r)
	fx.whirl("leaf", rad * 0.75, 2.2, 20, T.TEAL, 0.0, 0.85, 0.42, 8.0, 1.0)
	fx.flush()
	return true


## Five lances flying in a ring, each along its tangent.
static func _wheel() -> Mesh:
	return T.keep("ln_lance_wheel", func():
		var b := T._new(0.9)
		for k in 5:
			var a := TAU * float(k) / 5.0
			b.xf = Transform3D(Basis(Vector3.UP, a), Vector3(sin(a), 0, cos(a))) * Transform3D(Basis(Vector3.BACK, PI / 2).scaled(Vector3.ONE * 0.24), Vector3.ZERO)
			var base := b.xf
			b.tube([Vector3(0, -1.6, 0), Vector3(0, 1.0, 0)], [0.09, 0.08], 6, T.SHAFT, T.SHAFT)
			T._head(b, base * Transform3D(Basis.IDENTITY, Vector3(0, 0.95, 0)), T.STEEL, T.GOLD, 1.35)
		return b.commit())


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.0, "teal", T.TEAL, T.IVORY, "leaf", false)
