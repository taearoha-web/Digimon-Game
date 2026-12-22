extends RefCounted
## Defender Lv.50 "Meteor Shield" (7 m, stun): the shield that falls from the stars. Wind-up: a
## ring marks the ground and the shield burns down the sky in a sheath of fire. Release: it
## stands point down in its crater, a wall of flame tongues runs out to the rim, the
## ground heaves.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.6, "ember", T.GOLD, T.CRIMSON)
	var r := c.root(T.ground(aim), duration + 0.06, "Fall", T.ground(origin), duration)
	if r:
		var cam := r.toward_camera()
		var from := Vector3(0, 9.5, 0) - cam * 3.5
		var to := Vector3(0, 2.0, 0) - cam * 0.3
		T.printed(r, T.plan("ember", T.GOLD, T.CRIMSON), 2.4, 0.0, duration + 0.05, 1.5, {"scale_curve": [0.0, 0.3, duration, 1.0], "fout": 0.01}, Vector3.ZERO, T.upright(r))
		T.face(r, _sheath(), from, 1.7, 0.0, duration + 0.02, {"travel": to - from, "tw": Vector2(0, duration), "ease": 1, "scale_curve": [0.0, 0.5, duration, 1.0], "fout": 0.01, "priority": -1}, {}, 0.0, 0.0)
		T.face(r, T.shield("ember", T.CRIMSON, T.GOLD, "star"), from + cam * 0.2, 1.35, 0.0, duration + 0.02, {"travel": to - from, "tw": Vector2(0, duration), "ease": 1, "scale_curve": [0.0, 0.5, duration, 1.0], "fout": 0.01}, {}, 0.0, 0.0)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.4)
	var r := c.root(T.ground(center), 1.3, "Meteor", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var reach := float(skill.get("radius", 7.0))
	T.trail(r, Vector3(0, 8.5, 0) - cam * 3.0, Vector3(0, 1.0, 0) - cam * 0.6, 2.6, T.FIRE.edge, T.FIRE.hi, 0.0, 0.04, 0.24)
	T.face(r, T.shield("ember", T.CRIMSON, T.GOLD, "star"), Vector3(0, 1.45, 0) - cam * 0.4, 1.5, 0.0, 1.1, {"scale_curve": [0.0, 1.0, 0.05, 1.18, 0.14, 1.0, 0.85, 1.0, 1.1, 0.1], "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.0, 0.08, 0.12, 0.18, -0.06, 0.28, 0.05], "fout": 0.05}, {}, 0.0, -0.15)
	T.printed(r, T.cracks("fire", T.FIRE), reach * 0.9, 0.0, 1.1, 0.0, {"fout": 0.35})
	T.shock(r, Vector3.ZERO, reach, T.FIRE, 0.0, 0.55, 1.0, 20.0)
	T.shock(r, Vector3.UP * 0.01, reach * 0.75, T.STONE, 0.12, 0.5, 0.7)
	T.show(r, _tongues(), Vector3.ZERO, 1.8, Vector3.ZERO, 0.0, 0.7, {"to": Vector3(reach / 1.9, 0.75, reach / 1.9), "scale_curve": [0.0, 0.5, 0.08, 1.0], "fout": 0.25})
	T.hit(c, r, Vector3(0, 1.2, 0), 2.6, "fire", T.FIRE, T.IVORY, 0.0, "star", 14)
	T.upheaval(c, r, [[9, reach * 0.33, 0.85], [15, reach * 0.8, 1.2]], 0.5, 0.07)
	var fx := T.bits(c, r)
	fx.wave("rock", Vector3.ZERO, reach * 0.8, 14, T.STONE, 0.02, 0.6, 0.46, 0.9)
	fx.flush()
	T.light(r, Vector3.UP * 2.0, Color("ff8a3a"), 3.0, 10.0, 0.0, 0.45)
	return true


## The fire about the falling shield, streaming up.
static func _sheath() -> Mesh:
	return T.keep("df_sheath", func():
		var b := T._new(1.0)
		b.xf = T.at(0, -0.35)
		T.sticker(b, T.mirrored([[0, 3.6], [0.3, 2.5], [0.42, 2.7], [0.72, 1.6], [0.86, 1.9], [1.12, 0.7], [1.0, -0.1], [0.6, -0.75], [0, -1.15]]), T.CRIMSON, 0.08, 0.07, 0.012, true)
		b.xf = T.at(0, -0.3, 0, 1.0, 0.03)
		T.sticker(b, T.mirrored([[0, 2.9], [0.24, 1.9], [0.36, 2.1], [0.6, 1.2], [0.86, 0.5], [0.8, -0.1], [0.5, -0.6], [0, -0.95]]), T.FIRE, 0.05, 0.0, 0.012, false)
		return b.commit())


## A ring (radius 1) of flame tongues, about 0.55 high, leaning out.
static func _tongues() -> Mesh:
	return T.keep("df_tongues", func():
		var b := T._new(1.0)
		for k in 18:
			var a := TAU * float(k) / 18.0
			b.xf = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.3), Vector3(sin(a), 0, cos(a)))
			T.sticker(b, T.flame2(0.62 if k % 2 == 0 else 0.44, 0.17), T.FIRE, 0.03, 0.03, 0.01, true)
		return b.commit())


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 0.95, "fire", T.FIRE, T.IVORY, "spark")
