extends RefCounted
## Lancer Lv.64 "Lancer Rush" (attack, speed, crit): the banner goes up. Wind-up: a crimson
## pinwheel. Release: a war banner is planted behind the lancer, three chevrons of fire run up
## through the body, red wings beat at the heels.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := c.root(T.ground(origin), duration + 0.1, "Gather", T.ground(origin), duration)
	T.printed(r, T.pinwheel("fire", T.CRIMSON, T.GOLD), 1.9, 0.0, duration + 0.08, 6.0, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.06})
	return true


## A chevron standing up (2 wide), its point up.
static func _rise() -> Mesh:
	return T.keep("ln_rise", func():
		var b := T._new(1.0)
		T.sticker(b, T.mirrored([[0, 0.55], [1.0, -0.1], [1.0, -0.45], [0, 0.2]]), T.FIRE, 0.07, 0.06, 0.012, true)
		return b.commit())


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.5)
	var r := c.root(T.ground(origin), 1.5 - 0.1, "Rush", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.show(r, T.banner(), -cam * 0.75 + Vector3.UP * 3.5, 1.15, Vector3(0, 0, 0), 0.0, 1.3, {"yaw_cam": true, "travel": Vector3.UP * -3.6, "tw": Vector2(0, 0.13), "ease": 1, "scale_curve": [0.0, 0.9, 0.13, 1.0, 0.19, 1.08, 0.28, 1.0, 1.1, 1.0, 1.3, 0.1], "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.0, 0.14, 0.09, 0.24, -0.06, 0.36, 0.0], "priority": -1})
	for k in 3:
		T.face(r, _rise(), Vector3.UP * 0.2 + cam * 0.5, 0.95 - 0.14 * float(k), 0.1 + 0.11 * float(k), 0.6, {"travel": Vector3.UP * 2.6, "tw": Vector2(0, 0.6), "scale_curve": [0.0, 0.3, 0.12, 1.0, 0.6, 0.75], "fout": 0.3, "priority": 1}, {}, 0.0, -0.15)
	T.face(r, T.wings("heel", T.FIRE, T.CRIMSON, [[24.0, 1.2, 0.0]]), Vector3.UP * 0.42 - cam * 0.2, 1.0, 0.04, 1.1, {"scale_curve": [0.0, 0.2, 0.16, 1.15, 0.28, 1.0, 0.9, 1.0, 1.1, 0.1], "curves": {"spread": [0.0, 0.1, 0.2, 1.1], "flap": [0.0, 0.0, 0.3, 0.7]}}, {"flap_rate": 10.0})
	T.printed(r, T.pinwheel("fire", T.CRIMSON, T.GOLD), 2.4, 0.0, 1.3, 2.0)
	T.shock(r, Vector3.ZERO, 3.4, T.FIRE, 0.1, 0.5)
	var fx := T.bits(c, r)
	fx.float_up("spark", Vector3.ZERO, 1.7, 14, T.FIRE, 0.1, 0.9, 0.36, 2.2, 0.35, 0.8)
	fx.flush()
	return true
