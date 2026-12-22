extends RefCounted
## Defender Lv.5 "เบ่งเลือด" (the party's most HP, less damage taken): the great heart. Wind-up:
## blood-red light runs in. Release: a heart hemmed in gold swells behind the defender and
## beats twice, a ring goes out to the party with each beat, small hearts rise.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.7, "heart", T.GOLD, T.CRIMSON)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.45)
	var r := c.root(T.ground(origin), 1.35, "Heart", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.face(r, T.heart(), Vector3.UP * 2.05 - cam * 0.7, 1.35, 0.0, 1.25, {"scale_curve": [0.0, 0.3, 0.1, 1.25, 0.22, 0.95, 0.4, 1.0, 0.48, 1.22, 0.6, 0.96, 0.7, 1.0, 1.1, 1.0, 1.25, 0.1], "fout": 0.05})
	T.printed(r, T.plan("heart", T.GOLD, T.CRIMSON), 2.1, 0.0, 1.2, 0.5, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 4.2, T.CRIMSON, 0.04, 0.5, 0.9)
	T.shock(r, Vector3.ZERO, 4.2, T.GOLD, 0.44, 0.5, 0.7)
	var fx := T.bits(c, r)
	fx.float_up("heart", Vector3.ZERO, 1.5, 9, T.CRIMSON, 0.1, 1.0, 0.36, 1.7, 0.3, 0.7)
	fx.burst("spark", Vector3.UP * 2.0 - cam * 0.6, 8, T.GOLD, 0.05, 6.5, 0.6, 0.34)
	fx.flush()
	return true


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # nothing is struck
