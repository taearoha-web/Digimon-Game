extends RefCounted
## Priest Lv.90 "Divine Judgment" (one foe, stun): weighed, and found wanting. Wind-up: the
## scales of justice hang over the foe and tip. Release: a sword as tall as a tower falls
## behind the foe and stands there, the ground cracks into a star, stars of the stun turn
## round the foe's head.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


const FALL := 0.12


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.8)
	var spot := T.ground(aim)
	var r := c.root(spot, duration + 0.05, "Scales", spot, duration)
	if not r:
		return true
	var back := -r.toward_camera() * 0.5 + Vector3.UP.cross(r.toward_camera()) * 1.0
	T.printed(r, T.seal(), 2.3, 0.0, duration + 0.04, 2.0, {"scale_curve": [0.0, 0.15, duration * 0.8, 1.0], "fout": 0.02}, Vector3.ZERO, T.upright(r))
	T.show(r, T.scales(), Vector3.UP * 3.6 - r.toward_camera() * 0.5, 1.15, Vector3(-0.2, 0, 0), 0.0, duration, {"yaw_cam": true, "pop": duration * 0.45, "out": 0.05, "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.12, duration * 0.5, -0.05, duration, -0.3]})
	var fall := minf(FALL, duration * 0.5)
	T.show(r, T.sword(), back + Vector3.UP * 8.0, 1.5, Vector3.ZERO, duration - fall, fall + 0.04, {"yaw_cam": true, "travel": Vector3.UP * -8.5, "tw": Vector2(0, fall), "ease": 1, "scale_curve": [0.0, 1.0], "fout": 0.01})
	T.trail(r, back + Vector3.UP * 9.0, back, 1.6, T.LAPIS.lo, T.IVORY.hi, duration - fall, fall, 0.05)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.3)
	var r := c.root(T.ground(center), 1.2, "Sword", T.ground(center))
	if not r:
		return true
	var back := -r.toward_camera() * 0.5 + Vector3.UP.cross(r.toward_camera()) * 1.0
	T.show(r, T.sword(), back - Vector3.UP * 0.5, 1.5, Vector3.ZERO, 0.0, 1.05, {"yaw_cam": true, "scale_curve": [0.0, 1.0, 0.05, 1.08, 0.14, 1.0, 0.85, 1.0, 1.05, 0.1], "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.0, 0.05, 0.13, 0.11, 0.04, 0.18, 0.08]})
	T.printed(r, T.seal(), 2.3, 0.0, 1.1, 0.4, {"scale_curve": [0.0, 1.0, 0.1, 1.15, 0.2, 1.05]}, Vector3.ZERO, T.upright(r))
	T.printed(r, _crack(), 2.6, 0.0, 0.9, 0.0, {"fout": 0.3}, back + Vector3.UP * 0.02)
	T.shock(r, back, 4.2, T.GOLD, 0.0, 0.5, 1.0)
	T.shock(r, back, 2.8, T.LAPIS, 0.08, 0.5, 0.8)
	T.hit(c, r, Vector3.UP * 1.0, 1.9, "gold", T.GOLD, T.IVORY, 0.0, "spark", 16)
	T.show(r, _dizzy(), Vector3.UP * 2.15, 0.75, Vector3(0.12, 0, 0), 0.12, 1.0, {"spin": Vector3(0, 6.0, 0)})
	var fx := T.bits(c, r)
	fx.wave("rock", back, 3.0, 10, T.GOLD, 0.0, 0.6, 0.4, 0.6)
	fx.float_up("feather", Vector3.UP * 1.0, 1.8, 7, T.PEARL, 0.15, 0.95, 0.4, 0.5, 0.2, 2.4)
	fx.flush()
	T.light(r, Vector3.UP * 2.0, Color("ffdc8a"), 2.4, 8.0, 0.0, 0.45)
	return true


## The ground split like a star under the blade.
static func _crack() -> Mesh:
	return T.keep("pr_crack", func():
		var b := T._new(0.96)
		T.sticker(b, T.star2(7, 0.16, 1.0, 0.4, 0.45), {"hi": Color("fffbe0"), "lo": Color("ffd65a"), "edge": T.GOLD.edge, "ink": T.GOLD.ink}, 0.03, 0.03, 0.005, false)
		return b.commit())


## Five stars in a ring for the stunned.
static func _dizzy() -> Mesh:
	return T.keep("pr_dizzy", func():
		var b := T._new()
		for k in 5:
			var turn := Basis(Vector3.UP, TAU * float(k) / 5.0)
			b.xf = Transform3D(turn, turn * Vector3(0, 0, 1))
			T.sticker(b, T.star2(5, 0.12, 0.27), T.GOLD, 0.03, 0.035, 0.01, true)
		return b.commit())


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # the sword is the hit
