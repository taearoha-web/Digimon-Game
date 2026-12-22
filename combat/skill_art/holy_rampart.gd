extends RefCounted
## Defender Lv.80 "Holy Rampart" (7.5 m, stun): the wall that walks. Wind-up: the plan of a keep
## is drawn in gold. Release: a ring of ivory battlements bursts up round the defender and runs
## out to the rim driving the foes before it, a second of gold behind it, shields flying.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 2.8, "gold", T.GOLD, T.LAPIS)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.4)
	var r := c.root(T.ground(origin), 1.25, "Rampart", T.ground(origin))
	if not r:
		return true
	var reach := float(skill.get("radius", 7.5))
	var out := reach / 1.8
	T.show(r, T.rampart("ivory", T.IVORY, 6, 0.9, 0.16), Vector3.ZERO, 1.8, Vector3.ZERO, 0.0, 0.95, {"to": Vector3(out, 0.8, out), "scale_curve": [0.0, 0.9, 0.05, 1.0], "travel": Vector3(0, -1.5, 0), "tw": Vector2(0.6, 0.95), "ease": 1, "fout": 0.02}, T.BODY)
	if c.has(1):
		T.show(r, T.rampart("lapis", T.LAPIS, 6, 0.9, 0.16), Vector3.ZERO, 1.3, Vector3(0, 0.5, 0), 0.1, 0.9, {"to": Vector3(out * 0.85, 0.8, out * 0.85), "scale_curve": [0.0, 0.5, 0.08, 1.0], "travel": Vector3(0, -1.2, 0), "tw": Vector2(0.55, 0.9), "ease": 1, "fout": 0.02}, T.BODY)
	T.printed(r, T.plan("gold", T.GOLD, T.LAPIS), 3.0, 0.0, 1.15, 0.4, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, reach, T.GOLD, 0.0, 0.55, 1.0)
	T.shock(r, Vector3.UP * 0.01, reach * 0.8, T.LAPIS, 0.14, 0.5, 0.6)
	T.flash(r, Vector3.UP * 1.2, 3.0, T.GOLD, 0.0, 0.25)
	var fx := T.bits(c, r)
	fx.wave("star", Vector3.UP * 0.3, reach * 0.85, 16, T.GOLD, 0.0, 0.7, 0.55, 0.4)
	fx.flush()
	T.light(r, Vector3.UP * 2.0, Color("ffe08a"), 2.4, 8.0, 0.0, 0.4)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 0.95, "gold", T.GOLD, T.IVORY, "star")
