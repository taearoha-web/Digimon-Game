extends RefCounted
## Priest Lv.5 "Healing": an angel's embrace. Wind-up: a seal of jade and gold, pluses drawn
## in. Release: two white wings tipped with jade open behind the priest, a halo hangs over
## the head and green pluses rise round the body.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.35, "jade", T.JADE)
	if r:
		T.face(r, T.wings("jade", T.PEARL, T.JADE, [[42.0, 1.6, 0.0]]), Vector3.UP * 1.25 - r.toward_camera() * 0.4, 1.0, 0.0, duration + 0.06, {"pop": duration, "out": 0.01, "priority": -1}, {"spread": 0.0})
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.5)
	var r := c.root(T.ground(origin), 1.35, "Embrace", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.face(r, T.wings("jade", T.PEARL, T.JADE, [[42.0, 1.6, 0.0]]), Vector3.UP * 1.25 - cam * 0.4, 1.0, 0.0, 1.15,
		{"scale_curve": [0.0, 0.9, 0.16, 1.18, 0.3, 1.08, 0.95, 1.08, 1.15, 0.2], "priority": -1, "curves": {"spread": [0.0, 0.0, 0.2, 1.05, 0.85, 1.0, 1.15, 0.1], "flap": [0.0, 0.0, 0.3, 0.0, 0.5, 0.5, 1.0, 0.1]}})
	T.show(r, T.halo(), Vector3.UP * 2.35, 0.42, Vector3(-PI / 2 + 0.25, 0, 0), 0.08, 1.0, {"bob": 0.04, "yaw_cam": true})
	T.pool(r, 1.9, T.JADE.lo, T.JADE.hi, 0.0, 1.2, 0.55)
	T.printed(r, T.seal("jade", T.JADE), 1.6, 0.0, 1.15, 0.5, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 2.3, T.JADE, 0.02, 0.5)
	var fx := T.bits(c, r)
	fx.float_up("plus", Vector3.ZERO, 1.15, 11, T.JADE, 0.02, 0.95, 0.34, 1.6, 0.3, 0.7)
	fx.float_up("spark", Vector3.ZERO, 1.2, 6, T.GOLD, 0.05, 0.9, 0.24, 1.9, 0.3, 0.6)
	fx.flush()
	return true
