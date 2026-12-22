extends RefCounted
## Priest Lv.60 "Judgement" (one foe): a cross three metres tall falls out of the sky and
## plants itself behind the foe. Wind-up: the seal opens under the foe and the cross comes
## down in its last tenth of a second. Release: it lands, the ground rings, gold chips fly.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


const FALL := 0.13


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.4)
	var spot := T.ground(aim)
	var r := c.root(spot, duration + 0.05, "Mark", spot, duration)
	if not r:
		return true
	T.printed(r, T.seal(), 1.7, 0.0, duration + 0.05, 2.0, {"scale_curve": [0.0, 0.2, duration * 0.8, 1.0], "fout": 0.02}, Vector3.ZERO, T.upright(r))
	var foot := -r.toward_camera() * 0.75
	var fall := minf(FALL, duration * 0.6)
	T.show(r, _cross(), foot + Vector3.UP * 7.0, 1.4, Vector3.ZERO, duration - fall, fall + 0.05, {"yaw_cam": true, "travel": Vector3.UP * -7.0, "tw": Vector2(0, fall), "ease": 1, "scale_curve": [0.0, 1.0], "fout": 0.01})
	T.trail(r, foot + Vector3.UP * 7.0, foot, 1.5, T.GOLD.lo, T.IVORY.hi, duration - fall, fall, 0.06)
	return true


## The great cross: 3.2 tall with a halo at its heart, standing on the origin.
static func _cross() -> Mesh:
	return T.keep("pr_judge_cross", func():
		var b := T._new()
		b.xf = T.at(0, 2.15)
		T.band(b, 0.5, 0.68, T.LAPIS, 0.03, 0.035, 0.015, 40, true)
		b.xf = T.at(0, 2.15, 0, 1.0, 0.03)
		T.sticker(b, T.cross2(1.05, 2.25, 0.95, 0.17, 1.8), T.GOLD, 0.05, 0.05, 0.02, true)
		b.xf = T.at(0, 2.15, 0, 1.0, 0.085)
		T.sticker(b, T.star2(4, 0.13, 0.42), T.IVORY, 0.0, 0.0, 0.01, true)
		return b.commit())


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.1)
	var r := c.root(T.ground(center), 1.0, "Cross", T.ground(center))
	if not r:
		return true
	var cam := r.toward_camera()
	var foot := -cam * 0.75
	T.show(r, _cross(), foot, 1.4, Vector3.ZERO, 0.0, 0.85, {"yaw_cam": true, "scale_curve": [0.0, 1.0, 0.06, 1.1, 0.16, 1.0, 0.62, 1.0, 0.85, 0.1], "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.0, 0.05, 0.07, 0.12, -0.05, 0.2, 0.0]})
	T.printed(r, T.seal(), 1.7, 0.0, 0.9, 0.4, {"scale_curve": [0.0, 1.0, 0.1, 1.15, 0.2, 1.05]}, Vector3.ZERO, T.upright(r))
	T.shock(r, foot, 3.0, T.GOLD, 0.0, 0.45, 1.0)
	T.shock(r, foot, 2.0, T.LAPIS, 0.08, 0.45, 0.8)
	T.hit(c, r, Vector3.UP * 0.9, 1.5, "gold", T.GOLD, T.IVORY, 0.0, "spark", 14)
	var fx := T.bits(c, r)
	fx.wave("cross", Vector3.ZERO, 2.4, 9, T.GOLD, 0.0, 0.6, 0.42, 0.5)
	fx.flush()
	T.light(r, Vector3.UP * 1.5, Color("ffdc8a"), 2.0, 6.0, 0.0, 0.4)
	return true


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # the cross is the hit
