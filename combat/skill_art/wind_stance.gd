extends RefCounted
## Lancer Lv.30 "Wind Stance" (speed, crit, attack): in the eye of the wind. Wind-up: the
## pinwheel turns under the feet. Release: two solid ribbons of wind wind up round the body,
## small wings open at the shoulders, leaves whirl.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := c.root(T.ground(origin), duration + 0.1, "Gather", T.ground(origin), duration)
	T.printed(r, T.pinwheel("wind", T.TEAL, T.STEEL), 1.6, 0.0, duration + 0.08, 7.0, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.06})
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.45)
	var r := c.root(T.ground(origin), 1.45 - 0.1, "Wind", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.stretch(r, T.show(r, T.twist("stance", T.TEAL, 1.6, 0.17, 1.0, 0.72, 2), Vector3.UP * 0.1, 1.0, Vector3.ZERO, 0.0, 1.05, {"spin": Vector3(0, -7.0, 0), "scale_curve": [0.0, 0.3, 0.16, 1.1, 0.26, 1.0, 0.8, 1.0, 1.05, 1.25], "fout": 0.3}), Vector3(1.35, 2.3, 1.35))
	T.face(r, T.wings("wind", T.PEARL, T.TEAL, [[30.0, 1.45, 0.0]]), Vector3.UP * 1.3 - cam * 0.42, 1.0, 0.03, 1.15, {"scale_curve": [0.0, 0.2, 0.16, 1.15, 0.28, 1.0, 0.95, 1.0, 1.15, 0.1], "priority": -1, "curves": {"spread": [0.0, 0.1, 0.2, 1.1, 1.15, 0.9], "flap": [0.0, 0.0, 0.3, 0.6]}}, {"flap_rate": 9.0})
	T.printed(r, T.pinwheel("wind", T.TEAL, T.STEEL), 2.0, 0.0, 1.25, 3.0)
	T.shock(r, Vector3.ZERO, 2.8, T.TEAL, 0.0, 0.5)
	var fx := T.bits(c, r)
	fx.whirl("leaf", 1.7, 1.6, 14, T.TEAL, 0.0, 1.0, 0.34, 7.0, 1.1, Vector2(0.6, 1.0))
	fx.flush()
	return true
