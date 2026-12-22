extends RefCounted
## Defender Lv.40 "Thorn Guard" (what strikes is struck back): the briar. Wind-up: a green plan,
## leaves run in. Release: two twined stems of briar whip up round the defender in rings, thorns
## out, crimson roses open on them, a green shield stands behind.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.9, "thorn", T.THORN, T.CRIMSON)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.5)
	var r := c.root(T.ground(origin), 1.4, "Briar", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.face(r, T.shield("thorn", T.THORN, T.GOLD, "star"), Vector3.UP * 2.0 - cam * 0.8, 0.95, 0.06, 1.2, {"scale_curve": [0.0, 0.2, 0.1, 1.15, 0.2, 1.0, 1.0, 1.0, 1.2, 0.1], "fout": 0.05}, {}, 0.0, 0.0)
	T.show(r, T.briar(), Vector3.UP * 0.22, 1.75, Vector3(0, 0, 0), 0.0, 1.3, {"spin": Vector3(0, 0.5, 0), "scale_curve": [0.0, 0.3, 0.14, 1.15, 0.24, 1.0, 1.05, 1.0, 1.3, 1.25], "fout": 0.2}, T.BODY)
	T.show(r, T.briar(), Vector3.UP * 1.15, 1.2, Vector3(0.1, 0.6, 0.06), 0.08, 1.2, {"spin": Vector3(0, -0.6, 0), "scale_curve": [0.0, 0.3, 0.14, 1.15, 0.24, 1.0, 1.0, 1.0, 1.2, 1.25], "fout": 0.2}, T.BODY)
	T.printed(r, T.plan("thorn", T.THORN, T.CRIMSON), 2.3, 0.0, 1.3, 0.5, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 3.4, T.THORN, 0.03, 0.5, 0.9, 14.0)
	var fx := T.bits(c, r)
	fx.whirl("leaf", 2.4, 1.8, 6, T.THORN, 0.02, 0.8, 0.36, 6.0)
	fx.flush()
	return true


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # nothing is struck
