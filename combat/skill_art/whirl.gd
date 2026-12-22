extends RefCounted
## Lancer Lv.10 "Whirl" (4.6 m round): the lance swung in one full circle. Wind-up: a pinwheel
## of wind turns under the feet. Release: the lance itself sweeps round, three crescent
## blades chase it out to the rim, a ring of wind runs along the ground.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := c.root(T.ground(origin), duration + 0.1, "Gather", T.ground(origin), duration)
	T.printed(r, T.pinwheel("wind", T.TEAL, T.STEEL), 1.7, 0.0, duration + 0.08, 6.0, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.06})
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.9)
	var r := c.root(T.ground(origin), 0.9 - 0.1, "Whirl", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var rad := float(skill.get("radius", 4.6))
	T.show(r, T.steel(), Vector3(0, 1.05, 0), 1.15, Vector3(PI / 2, 0, 0), 0.0, 0.4, {"spin": Vector3(0, -17.0, 0), "scale_curve": [0.0, 1.0], "fout": 0.1})
	T.show(r, T.blades("wind", T.TEAL, 3, 0.34), Vector3.UP * 0.95, rad, Vector3.ZERO, 0.0, 0.5, {"spin": Vector3(0, -9.0, 0), "scale_curve": [0.0, 0.3, 0.12, 0.96, 0.5, 1.04], "fout": 0.22})
	if c.has(1):
		T.show(r, T.blades("pearl", T.PEARL, 3, 0.26), Vector3.UP * 1.3, rad * 0.62, Vector3(0.12, 1.0, 0), 0.03, 0.42, {"spin": Vector3(0, -13.0, 0), "scale_curve": [0.0, 0.3, 0.12, 1.0], "fout": 0.2})
	T.shock(r, Vector3.ZERO, rad, T.TEAL, 0.0, 0.5, 0.8)
	var fx := T.bits(c, r)
	fx.whirl("leaf", rad * 0.8, 1.2, 14, T.TEAL, 0.0, 0.6, 0.36, 9.0)
	fx.flush()
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 0.85, "teal", T.TEAL, T.IVORY, "spark", false)
