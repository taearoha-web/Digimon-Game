extends RefCounted
## Defender Lv.88 "Aegis of Ages" (defence, healing, a barrier): the shield of the ages. Wind-up:
## a gold plan. Release: a great round shield wrought in rings (the sun, the stars, the waves)
## rises behind the defender, its rings turning one against the other, eight heater shields go
## round the defender in their orbit.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 2.4, "gold", T.GOLD, T.LAPIS)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.7)
	var r := c.root(T.ground(origin), 1.6, "Ages", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var mid := Vector3.UP * 2.3 - cam * 1.1
	var swell := [0.0, 0.15, 0.13, 1.12, 0.24, 1.0, 1.2, 1.0, 1.45, 0.1]
	T.face(r, _rim(), mid - cam * 0.1, 2.1, 0.0, 1.45, {"spin": Vector3(0, 0, -0.55), "scale_curve": swell, "fout": 0.05, "priority": -1}, {}, 0.0, -0.1)
	T.face(r, _heart(), mid, 2.1, 0.05, 1.4, {"spin": Vector3(0, 0, 0.9), "scale_curve": swell, "fout": 0.05}, {}, 0.0, -0.1)
	T.show(r, T.shield_ring("orbit", 8, false, 0.22), Vector3.UP * 0.95, 2.0, Vector3(0.1, 0, 0), 0.1, 1.3, {"spin": Vector3(0, 1.5, 0), "scale_curve": [0.0, 0.3, 0.16, 1.12, 0.28, 1.0, 1.1, 1.0, 1.3, 1.5], "fout": 0.16})
	T.printed(r, T.plan("gold", T.GOLD, T.LAPIS), 3.0, 0.0, 1.45, 0.4, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 4.6, T.GOLD, 0.03, 0.55, 0.9)
	T.shock(r, Vector3.ZERO, 3.4, T.LAPIS, 0.18, 0.45, 0.6)
	var fx := T.bits(c, r)
	fx.float_up("plus", Vector3.ZERO, 1.4, 9, T.JADE, 0.2, 1.0, 0.36, 1.8, 0.3, 0.7)
	fx.burst("star", mid, 8, T.GOLD, 0.05, 6.5, 0.7, 0.36)
	fx.flush()
	T.light(r, Vector3.UP * 2.2, Color("ffe08a"), 1.8, 6.0, 0.0, 0.5)
	return true


## The outer rings: a gold hem with rivets, a sea of waves in lapis.
static func _rim() -> Mesh:
	return T.keep("df_ages_rim", func():
		var b := T._new()
		T.band(b, 0.82, 1.0, T.GOLD, 0.03, 0.03, 0.012, 48, true)
		b.xf = T.at(0, 0, 0, 1.0, 0.004)
		T.band(b, 0.56, 0.82, T.LAPIS, 0.02, 0.02, 0.008, 48, true)
		for k in 16:
			var a := TAU * float(k) / 16.0
			b.xf = T.at(cos(a) * 0.91, sin(a) * 0.91, 0, 1.0, 0.03)
			T.sticker(b, T.disc2(0.035, 8), T.IVORY, 0.0, 0.014, 0.006, false)
			b.xf = T.at(cos(a) * 0.69, sin(a) * 0.69, a - PI / 2, 0.085, 0.024)
			T.sticker(b, T.star2(4, 0.4, 1.0) if k % 2 == 0 else T.moon2(0.8, 0.5), T.IVORY if k % 2 == 0 else T.ICE, 0.0, 0.0, 0.01, false)
		return b.commit())


## The boss: a sun of sixteen rays on crimson.
static func _heart() -> Mesh:
	return T.keep("df_ages_heart", func():
		var b := T._new()
		T.sticker(b, T.disc2(0.56, 32), T.CRIMSON, 0.03, 0.03, 0.012, true)
		b.xf = T.at(0, 0, 0, 1.0, 0.03)
		T.sticker(b, T.star2(12, 0.3, 0.5, 0.0, 0.14), T.GOLD, 0.03, 0.025, 0.01, false)
		b.xf = T.at(0, 0, 0, 1.0, 0.05)
		T.sticker(b, T.disc2(0.22, 20), T.IVORY, 0.03, 0.03, 0.012, false)
		b.xf = T.at(0, 0, 0, 0.3, 0.08)
		T.sticker(b, T.cross2(0.5, 0.5, 0.5, 0.1, 1.9), T.LAPIS, 0.0, 0.04, 0.02, false)
		return b.commit())


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # nothing is struck
