extends RefCounted
## Lancer Lv.88 "Valkyrie's Blessing" (attack, speed, crit): chosen. Wind-up: a gold pinwheel,
## feathers drawn in. Release: white wings tipped with the sky's blue open behind the lancer,
## two gold spears cross behind them, the winged helm comes down over the head.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := c.root(T.ground(origin), duration + 0.1, "Gather", T.ground(origin), duration)
	if not r:
		return true
	T.printed(r, T.pinwheel("gold", T.GOLD, T.SKY), 2.1, 0.0, duration + 0.08, 5.0, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.06})
	var fx := T.bits(c, r)
	fx.gather_in("feather", Vector3.UP * 1.4, 2.4, 9, T.PEARL, 0.0, maxf(duration, 0.2), 0.42)
	fx.flush()
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.7)
	var r := c.root(T.ground(origin), 1.7 - 0.1, "Valkyrie", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var spear := T.lance("valkyrie", T.GOLD, T.SKY, T.SKY, 4.2, 1.2, Color("a8641a"))
	for side: float in [-1.0, 1.0]:
		T.show(r, spear, Vector3.UP * 0.1 - cam * 0.75 + Vector3.UP.cross(cam) * side * 1.35, 1.0, Vector3(0, 0, side * 0.62), 0.05, 1.4, {"yaw_cam": true, "scale_curve": [0.0, 0.2, 0.14, 1.12, 0.24, 1.0, 1.2, 1.0, 1.4, 0.1], "priority": -2})
	T.face(r, T.wings("valkyrie", T.PEARL, T.SKY, [[50.0, 2.6, 0.2], [2.0, 2.0, -0.1]]), Vector3.UP * 1.4 - cam * 0.5, 1.0, 0.0, 1.45, {"scale_curve": [0.0, 0.3, 0.16, 1.14, 0.3, 1.0, 1.2, 1.0, 1.45, 0.1], "priority": -1, "curves": {"spread": [0.0, 0.0, 0.2, 1.15, 0.34, 1.0, 1.2, 1.0, 1.45, 0.3], "flap": [0.0, 0.0, 0.4, 0.3]}})
	T.face(r, T.helm(), Vector3.UP * 4.0 + cam * 0.1, 0.62, 0.1, 1.3, {"travel": Vector3.UP * -1.15, "tw": Vector2(0.02, 0.32), "ease": 2, "priority": 1}, {}, 0.0, -0.1)
	T.printed(r, T.pinwheel("gold", T.GOLD, T.SKY), 2.8, 0.0, 1.5, 1.2)
	T.pool(r, 3.3, T.SKY.lo, T.GOLD.hi, 0.0, 1.4, 0.5)
	T.shock(r, Vector3.ZERO, 4.0, T.GOLD, 0.02, 0.55)
	T.shock(r, Vector3.UP * 0.01, 3.0, T.SKY, 0.16, 0.5, 0.6)
	var fx := T.bits(c, r)
	fx.float_up("feather", Vector3.UP * 1.0, 2.4, 14, T.PEARL, 0.15, 1.15, 0.42, -0.35, 0.3, 2.6)
	fx.float_up("star", Vector3.ZERO, 1.8, 9, T.GOLD, 0.1, 1.05, 0.34, 1.9, 0.35, 0.8)
	fx.flush()
	return true
