extends RefCounted
## Priest Lv.60 "Hand of God" (great healing): two hands of God, cuffs of lapis and gold, rise
## behind the priest and cup them. Wind-up: a jade seal, the fingertips come up. Release: the
## hands lift, a jade light pools in the palms, pluses pour up, a halo settles on the head.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.7, "jade", T.JADE)
	return r != null or true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.6)
	var r := c.root(T.ground(origin), 1.5, "Hands", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var side := Vector3.UP.cross(cam)
	for s: float in [-1.0, 1.0]:
		T.show(r, T.hands(-s), side * s * 1.2 - cam * 0.45 - Vector3.UP * 1.9, 1.65, Vector3(-0.12, 0, s * -0.12), 0.0, 1.35,
			{"yaw_cam": true, "travel": Vector3.UP * 2.2, "tw": Vector2(0, 0.24), "ease": 2, "scale_curve": [0.0, 0.8, 0.2, 1.06, 0.32, 1.0, 1.1, 1.0, 1.35, 0.5], "fout": 0.22, "bob": 0.05, "priority": -1})
	T.show(r, T.halo(), Vector3.UP * 2.45, 0.5, Vector3(-PI / 2 + 0.25, 0, 0), 0.15, 1.1, {"yaw_cam": true, "bob": 0.05})
	T.pool(r, 2.6, T.JADE.lo, T.JADE.hi, 0.0, 1.4, 0.6)
	T.printed(r, T.seal("jade", T.JADE), 2.1, 0.0, 1.4, 0.4, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 3.2, T.JADE, 0.02, 0.55)
	T.shock(r, Vector3.UP * 0.01, 2.4, T.GOLD, 0.16, 0.5, 0.6)
	var fx := T.bits(c, r)
	fx.float_up("plus", Vector3.ZERO, 1.5, 16, T.JADE, 0.05, 1.05, 0.42, 1.8, 0.35, 0.9)
	fx.float_up("star", Vector3.ZERO, 1.5, 8, T.GOLD, 0.1, 1.0, 0.3, 2.0, 0.35, 0.9)
	fx.flush()
	return true
