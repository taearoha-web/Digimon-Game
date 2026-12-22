extends RefCounted
## Priest Lv.64 "Blessing Aura": the coronation. Wind-up: a gold seal opens, stars gather.
## Release: a saint's nimbus of sixteen rays opens behind the priest and a jewelled crown
## comes down over the head, ribbons of light wind up the body.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.7)
	return r != null or true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.6)
	var r := c.root(T.ground(origin), 1.5, "Crowning", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.face(r, T.nimbus(), Vector3.UP * 1.55 - cam * 0.5, 1.75, 0.0, 1.4, {"spin": Vector3(0, 0, 0.5), "priority": -1, "pop": 0.16})
	T.show(r, T.crown(), Vector3.UP * 3.5, 0.5, Vector3(0.18, 0, 0), 0.04, 1.3, {"yaw_cam": true, "travel": Vector3.UP * -1.05, "tw": Vector2(0.05, 0.4), "ease": 2, "pop": 0.12}, T.BODY)
	T.printed(r, T.seal(), 2.4, 0.0, 1.4, 0.45, {}, Vector3.ZERO, T.upright(r))
	T.pool(r, 2.9, T.GOLD.lo, T.GOLD.hi, 0.0, 1.3, 0.55)
	T.silk(r, T.coil("bless_a", 1.4, 0.16, 1.0, 0.75), Vector3.ZERO, Vector3(1.25, 2.4, 1.25), Vector3.ZERO, T.GOLD.lo, T.IVORY.hi, 0.02, 0.45, 0.4)
	if c.has(1):
		T.silk(r, T.coil("bless_a", 1.4, 0.16, 1.0, 0.75), Vector3.ZERO, Vector3(1.25, 2.4, 1.25), Vector3(0, PI, 0), T.LAPIS.lo, T.LAPIS.hi, 0.06, 0.45, 0.4)
	T.shock(r, Vector3.ZERO, 3.6, T.GOLD, 0.02, 0.55)
	var fx := T.bits(c, r)
	fx.float_up("star", Vector3.ZERO, 1.8, 12, T.GOLD, 0.1, 1.0, 0.36, 1.6, 0.35, 0.8)
	fx.float_up("spark", Vector3.ZERO, 1.8, 8, T.LAPIS, 0.1, 1.0, 0.3, 1.8, 0.35, 0.8)
	fx.flush()
	return true
