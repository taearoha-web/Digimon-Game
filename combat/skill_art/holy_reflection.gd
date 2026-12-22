extends RefCounted
## Priest Lv.30 "Holy Reflection" (defence): six panes of stained glass. Wind-up: a rose window
## opens under the priest. Release: the panes rise in a ring, turn once round the body with a
## glint, and sink into it.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.5)
	return r != null or true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.5)
	var r := c.root(T.ground(origin), 1.4, "Glass", T.ground(origin))
	if not r:
		return true
	T.show(r, T.glass_ring(), Vector3.UP * 0.1, 1.25, Vector3.ZERO, 0.0, 1.25, {"spin": Vector3(0, 2.6, 0), "scale_curve": [0.0, 0.15, 0.16, 1.08, 0.28, 1.0, 1.0, 1.0, 1.25, 0.35], "travel": Vector3(0, 0.35, 0), "tw": Vector2(0.0, 0.4), "ease": 2, "fout": 0.2})
	T.printed(r, T.rose_window("small", 1, 8), 1.9, 0.0, 1.3, -0.5, {}, Vector3.ZERO, T.upright(r))
	T.pool(r, 2.3, T.LAPIS.lo, T.ROSE.hi, 0.0, 1.2, 0.5)
	T.shock(r, Vector3.ZERO, 2.7, T.GOLD, 0.02, 0.5)
	var fx := T.bits(c, r)
	fx.float_up("spark", Vector3.ZERO, 1.4, 10, T.GOLD, 0.05, 0.9, 0.3, 1.5, 0.3, 0.9)
	fx.wave("spark", Vector3.UP * 0.8, 1.6, 10, T.LAPIS, 0.0, 0.5, 0.26, 0.4)
	fx.flush()
	return true
