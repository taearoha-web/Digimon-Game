extends RefCounted
## Lancer Lv.76 "Dragon Stance" (attack, defence, healing): the dragon keeps the lancer.
## Wind-up: a crimson pinwheel, embers drawn in. Release: a crimson serpent winds up round
## the body and looks out over the shoulder; fire runs round the ground, pluses rise.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := c.root(T.ground(origin), duration + 0.1, "Gather", T.ground(origin), duration)
	if not r:
		return true
	T.printed(r, T.pinwheel("fire", T.CRIMSON, T.GOLD), 2.1, 0.0, duration + 0.08, -6.0, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.06})
	var fx := T.bits(c, r)
	fx.gather_in("spark", Vector3.UP * 1.0, 2.2, 10, T.FIRE, 0.0, maxf(duration, 0.2), 0.34)
	fx.flush()
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.7)
	var r := c.root(T.ground(origin), 1.7 - 0.1, "Dragon", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var yaw := A.S.face_camera(r)
	T.show(r, T.dragon_coil("red", T.CRIMSON, T.GOLD), Vector3.UP * -1.2, 1.12, Vector3(0, yaw - 2.6, 0), 0.0, 1.5, {"travel": Vector3.UP * 1.2, "tw": Vector2(0, 0.3), "ease": 2, "rot_axis": Vector3.UP, "rot_curve": [0.0, 0.0, 0.42, 2.6, 1.5, 2.85], "scale_curve": [0.0, 0.5, 0.2, 1.05, 0.34, 1.0, 1.2, 1.0, 1.5, 0.3], "fout": 0.3})
	T.printed(r, T.pinwheel("fire", T.CRIMSON, T.GOLD), 2.7, 0.0, 1.5, -1.2)
	T.pool(r, 3.2, T.FIRE.lo, T.GOLD.hi, 0.0, 1.4, 0.55)
	var spots := []
	var late := []
	for k in 10:
		var a := TAU * float(k) / 10.0
		spots.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (0.75 + 0.35 * K.rand(float(k)))), Vector3(sin(a), 0, cos(a)) * 2.35))
		late.append(0.03 * float(k))
	var fx := T.bits(c, r)
	fx.copies(T.fire_tongue(), spots, late, 1.1, {"motion": 2, "hold": 0.5}, "fire")
	fx.float_up("plus", Vector3.ZERO, 1.3, 9, T.JADE, 0.2, 1.0, 0.38, 1.7, 0.3, 0.8)
	fx.float_up("spark", Vector3.ZERO, 2.0, 10, T.FIRE, 0.1, 1.0, 0.34, 2.0, 0.35, 0.8)
	fx.flush()
	T.shock(r, Vector3.ZERO, 3.8, T.FIRE, 0.05, 0.55)
	return true
