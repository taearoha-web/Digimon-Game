extends RefCounted
## Priest Lv.96 "Miracle" (the greatest healing): the grail runs over. Wind-up: a jade seal,
## stars drawn together over the head. Release: the holy grail appears between two wings above
## the priest and tips; the water of life pours down all round in ribbons, runs out over the
## grass, and pluses, stars and petals rise from it.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 2.0, "jade", T.JADE)
	if r:
		var fx := T.bits(c, r)
		fx.gather_in("star", Vector3.UP * 3.0, 2.2, 12, T.GOLD, 0.0, maxf(duration, 0.2), 0.4)
		fx.flush()
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.9)
	var r := c.root(T.ground(origin), 1.8, "Grail", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var top := Vector3.UP * 2.75 - cam * 0.35
	T.face(r, T.wings("grail", T.PEARL, T.GOLD, [[36.0, 2.3, 0.0]]), top + Vector3.UP * 0.6 - cam * 0.25, 1.0, 0.0, 1.55, {"scale_curve": [0.0, 0.2, 0.16, 1.15, 0.3, 1.0, 1.25, 1.0, 1.55, 0.1], "priority": -1, "curves": {"spread": [0.0, 0.0, 0.2, 1.15, 0.4, 1.0], "flap": [0.0, 0.0, 0.4, 0.35]}})
	T.face(r, T.nimbus(), top + Vector3.UP * 0.6 - cam * 0.45, 1.5, 0.02, 1.5, {"spin": Vector3(0, 0, 0.8), "priority": -2, "pop": 0.18})
	T.show(r, T.grail(), top, 1.3, Vector3.ZERO, 0.0, 1.5, {"yaw_cam": true, "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.3, 0.2, -0.14, 0.45, 0.1, 0.8, -0.05, 1.2, 0.0], "pop": 0.12}, T.BODY)
	T.silk(r, T.spill(), -cam * 0.1, Vector3(2.3, 4.0, 2.3), Vector3.ZERO, T.JADE.lo, T.JADE.hi, 0.06, 0.3, 0.75)
	if c.has(1):
		T.silk(r, T.spill(), Vector3.ZERO, Vector3(1.7, 4.0, 1.7), Vector3(0, 0.45, 0), T.GOLD.lo, T.IVORY.hi, 0.16, 0.3, 0.65)
	T.pool(r, 4.0, T.JADE.lo, T.JADE.hi, 0.1, 1.6, 0.8)
	T.printed(r, T.seal("jade", T.JADE), 3.2, 0.0, 1.7, 0.35, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 4.8, T.JADE, 0.3, 0.6)
	T.shock(r, Vector3.UP * 0.01, 3.6, T.GOLD, 0.45, 0.6, 0.7)
	var fx := T.bits(c, r)
	fx.float_up("plus", Vector3.ZERO, 2.3, 16, T.JADE, 0.3, 1.1, 0.46, 1.7, 0.35, 0.6)
	fx.float_up("star", Vector3.ZERO, 2.5, 12, T.GOLD, 0.3, 1.1, 0.36, 1.9, 0.35, 0.8)
	fx.flush()
	T.light(r, Vector3.UP * 3.0, Color("d8ffd8"), 1.8, 8.0, 0.0, 0.7)
	return true
