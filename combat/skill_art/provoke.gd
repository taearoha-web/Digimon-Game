extends RefCounted
## Defender Lv.15 "Provoke" (7 m, taunt): the lion on the shield roars. Wind-up: a crimson plan
## opens and embers run in. Release: a lion's head rears up behind the defender and roars, the
## roar runs out in jagged rings over the whole area, the mark of anger jumps up over every foe.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 2.2, "ember", T.GOLD, T.CRIMSON)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.3)
	var r := c.root(T.ground(origin), 1.2, "Roar", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var reach := float(skill.get("radius", 7.0))
	T.face(r, T.lion(), Vector3.UP * 2.7 - cam * 0.9, 1.15, 0.0, 1.0, {"scale_curve": [0.0, 0.3, 0.08, 1.3, 0.16, 1.12, 0.22, 1.24, 0.28, 1.12, 0.34, 1.2, 0.5, 1.0, 0.85, 1.0, 1.0, 0.1], "fout": 0.05})
	T.printed(r, T.plan("ember", T.GOLD, T.CRIMSON), 2.2, 0.0, 1.0, 0.5, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, reach, T.CRIMSON, 0.0, 0.5, 0.9, 18.0)
	T.shock(r, Vector3.UP * 0.01, reach * 0.85, T.FIRE, 0.12, 0.5, 0.7, 18.0)
	T.shock(r, Vector3.UP * 2.6 - cam * 0.8, 2.9, T.FIRE, 0.03, 0.4, 0.5, 0.0, Vector3(-0.3, A.S.face_camera(r), 0))
	var fx := T.bits(c, r)
	fx.wave("spark", Vector3.UP * 0.3, reach * 0.8, 16, T.FIRE, 0.0, 0.6, 0.46, 0.3)
	fx.flush()
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 0.8, "fire", T.FIRE, T.GOLD, "spark")
	var r := c.root(at, 0.95, "Anger", at + Vector3.BACK)
	if r:
		T.face(r, T.anger(), Vector3(0.45, 1.55, 0), 0.75, 0.05, 0.85, {"scale_curve": [0.0, 0.2, 0.1, 1.3, 0.2, 0.9, 0.36, 1.12, 0.5, 0.95, 0.7, 1.0, 0.85, 0.0]})
