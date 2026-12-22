extends RefCounted
## Priest Lv.90 "Prayer" (heals, guards): the lotus. Wind-up: a jade seal, petals drawn in.
## Release: a lotus as wide as the priest is tall opens round the feet, two wings fold open
## behind as hands in prayer, a halo settles; petals and pluses rise.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.8, "jade", T.JADE)
	if r:
		T.show(r, T.lotus(), Vector3.UP * 0.05, 1.5, Vector3.ZERO, 0.0, duration + 0.04, {"scale_curve": [0.0, 0.1, duration, 0.6], "fout": 0.01, "spin": Vector3(0, -2.0, 0)})
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.7)
	var r := c.root(T.ground(origin), 1.6, "Lotus", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.show(r, T.lotus(), Vector3.UP * 0.05, 1.75, Vector3.ZERO, 0.0, 1.5, {"scale_curve": [0.0, 0.52, 0.18, 1.1, 0.32, 1.0, 1.15, 1.0, 1.5, 0.2], "spin": Vector3(0, 0.6, 0), "fout": 0.2})
	T.face(r, T.wings("ivory", T.PEARL, T.IVORY, [[62.0, 2.1, 0.0]]), Vector3.UP * 1.35 - cam * 0.5, 1.0, 0.02, 1.4,
		{"scale_curve": [0.0, 0.3, 0.18, 1.12, 0.3, 1.0, 1.15, 1.0, 1.4, 0.2], "priority": -1, "curves": {"spread": [0.0, 0.1, 0.3, 1.1, 1.0, 1.0, 1.4, 0.3]}})
	T.show(r, T.halo(), Vector3.UP * 2.5, 0.55, Vector3(-PI / 2 + 0.25, 0, 0), 0.12, 1.25, {"yaw_cam": true, "bob": 0.05})
	T.pool(r, 3.0, T.JADE.lo, T.JADE.hi, 0.0, 1.5, 0.6)
	T.printed(r, T.seal("jade", T.JADE), 2.7, 0.0, 1.5, -0.35, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 4.0, T.JADE, 0.02, 0.55)
	if c.has(1):
		T.shock(r, Vector3.UP * 0.01, 3.0, T.ROSE, 0.18, 0.55, 0.6)
	var fx := T.bits(c, r)
	fx.float_up("leaf", Vector3.ZERO, 2.0, 12, T.ROSE, 0.05, 1.1, 0.34, 1.3, 0.35, 0.8)
	fx.float_up("plus", Vector3.ZERO, 1.6, 10, T.JADE, 0.08, 1.05, 0.4, 1.8, 0.35, 0.9)
	fx.flush()
	return true
