extends RefCounted
## Defender Lv.60 "Titan Quake" (6.5 m, stun): a titan's fists. Wind-up: two fists of stone
## bigger than a man gather in the sky on either side. Release: both come down at once, fire
## shows in the broken ground, three rings of slabs heave up to the rim.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 2.2, "stone", T.ROCK, T.FIRE)
	if r:
		var side := r.toward_camera().cross(Vector3.UP)
		for s: float in [-1.0, 1.0]:
			T.show(r, T.fist(), side * s * 2.3 + Vector3.UP * 2.2, 1.2, Vector3.ZERO, 0.0, duration + 0.02, {"yaw_cam": true, "travel": Vector3(0, 0.9, 0), "tw": Vector2(0, duration), "ease": 2, "scale_curve": [0.0, 0.2, duration * 0.6, 1.0], "fout": 0.01}, T.BODY)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.4)
	var r := c.root(T.ground(origin), 1.25, "Fists", T.ground(origin))
	if not r:
		return true
	var side := r.toward_camera().cross(Vector3.UP)
	var reach := float(skill.get("radius", 6.5))
	for s: float in [-1.0, 1.0]:
		var spot: Vector3 = side * s * 2.3
		T.trail(r, spot + Vector3.UP * 5.5, spot + Vector3.UP * 1.0, 1.5, T.FIRE.lo, T.GOLD.hi, 0.0, 0.05, 0.16)
		T.show(r, T.fist(), spot + Vector3.UP * 2.6, 1.35, Vector3.ZERO, 0.0, 0.95, {"yaw_cam": true, "travel": Vector3.UP * -2.6, "tw": Vector2(0, 0.05), "ease": 1, "scale_curve": [0.0, 1.0, 0.06, 1.12, 0.14, 1.0, 0.6, 1.0, 0.95, 0.05], "fout": 0.04}, T.BODY)
		T.shock(r, spot, 2.8, T.FIRE, 0.03, 0.42, 1.0)
	T.printed(r, T.cracks("fire", T.FIRE), reach, 0.02, 1.1, 0.0, {"fout": 0.35})
	T.shock(r, Vector3.ZERO, reach, T.STONE, 0.05, 0.55, 1.0)
	T.upheaval(c, r, [[9, reach * 0.66, 1.2], [14, reach * 0.96, 1.7]], 0.5, 0.06)
	var fx := T.bits(c, r)
	fx.wave("rock", Vector3.ZERO, reach * 0.75, 16, T.STONE, 0.03, 0.6, 0.46, 0.8)
	fx.burst("spark", side * 2.3 + Vector3.UP * 0.4, 7, T.FIRE, 0.03, 8.0, 0.6, 0.42)
	fx.burst("spark", side * -2.3 + Vector3.UP * 0.4, 7, T.FIRE, 0.03, 8.0, 0.6, 0.42)
	fx.flush()
	T.light(r, Vector3.UP * 1.5, Color("ff9a4a"), 2.2, 8.0, 0.02, 0.4)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 0.95, "fire", T.FIRE, T.IVORY, "rock")
