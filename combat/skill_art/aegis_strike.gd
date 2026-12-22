extends RefCounted
## Defender Lv.60 "Aegis Strike": the winged shield. Wind-up: it opens gold-tipped wings beside
## the defender. Release: it dives into the foe wings swept wide, a sun bursts behind it and
## feathers and gold fly.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.5)
	if r:
		T.show(r, T.shield("star", T.LAPIS, T.GOLD, "star"), Vector3(0, 2.75, -0.5), 0.62, Vector3.ZERO, 0.0, duration + 0.02, {"yaw_cam": true, "travel": Vector3(0, 0.35, -0.2), "tw": Vector2(0, duration), "ease": 2, "scale_curve": [0.0, 0.2, duration * 0.5, 1.0], "fout": 0.01})
		T.show(r, T.shield_wings("gold", T.GOLD), Vector3(0, 2.75, -0.45), 0.62, Vector3.ZERO, 0.0, duration + 0.02, {"yaw_cam": true, "travel": Vector3(0, 0.35, -0.2), "tw": Vector2(0, duration), "ease": 2, "scale_curve": [0.0, 0.1, duration * 0.8, 1.0], "fout": 0.01})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.1)
	var r := c.root(T.ground(center), 1.0, "Dive", T.ground(origin))
	if not r:
		return true
	var way := T.ground(origin).distance_to(T.ground(center))
	var from := Vector3(0, 2.9, -way - 0.5)
	var to := Vector3(0, 1.15, -0.45)
	T.trail(r, from, to, 1.7, T.LAPIS.lo, T.GOLD.hi, 0.0, 0.05, 0.2)
	T.face(r, T.pow_mesh("sun", T.FIRE, T.IVORY, 13), Vector3(0, 1.35, 0) - r.toward_camera() * 0.3, 2.1, 0.02, 0.5, {"spin": Vector3(0, 0, 1.2), "pop": 0.06, "out": 0.2})
	T.show(r, T.shield("star", T.LAPIS, T.GOLD, "star"), from.lerp(to, 0.5) + r.toward_camera() * 0.3, 1.1, Vector3(-0.1, 0, 0), 0.0, 0.62, {"yaw_cam": true, "travel": (to - from) * 0.5, "tw": Vector2(0, 0.045), "ease": 1, "scale_curve": [0.0, 0.8, 0.06, 1.22, 0.14, 1.0, 0.46, 1.0, 0.62, 0.3], "fout": 0.08, "priority": 2})
	T.show(r, T.shield_wings("gold", T.GOLD), from.lerp(to, 0.5) + Vector3.UP * 0.1, 1.05, Vector3.ZERO, 0.0, 0.62, {"yaw_cam": true, "travel": (to - from) * 0.5, "tw": Vector2(0, 0.045), "ease": 1, "scale_curve": [0.0, 0.7, 0.08, 1.2, 0.18, 1.0, 0.46, 1.05, 0.62, 0.4], "fout": 0.08, "priority": 1})
	T.shock(r, Vector3.ZERO, 3.0, T.GOLD, 0.03, 0.45, 1.0)
	T.shock(r, Vector3.UP * 0.01, 2.0, T.LAPIS, 0.12, 0.4, 0.7)
	var fx := T.bits(c, r)
	fx.burst("spark", Vector3(0, 1.2, 0), 10, T.GOLD, 0.03, 9.0, 0.6, 0.4)
	fx.burst("feather", Vector3(0, 1.4, 0), 8, T.PEARL, 0.05, 5.0, 0.8, 0.42, Vector3.UP, 1.0, 2.0)
	fx.flush()
	return true


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # the blow is the hit
