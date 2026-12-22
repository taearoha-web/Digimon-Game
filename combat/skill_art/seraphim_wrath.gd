extends RefCounted
## Priest Lv.90 "Seraphim Wrath": six wings and nine suns. Wind-up: three pairs of wings, white
## tipped with gold, unfold behind the priest before a nimbus. Release: the wings beat once
## and nine little suns on wings of their own fly at the foes, bursting in fire and feathers.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


const PAIRS := [[58.0, 2.5, 0.35], [14.0, 2.3, 0.1], [-26.0, 1.9, -0.15]]


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.9)
	if r:
		var back := Vector3.UP * 1.45 - r.toward_camera() * 0.5
		T.face(r, T.wings("seraph", T.PEARL, T.GOLD, PAIRS), back, 0.85, 0.0, duration + 0.03, {"scale_curve": [0.0, 0.2, duration, 1.0], "fout": 0.01, "priority": -1, "curves": {"spread": [0.0, 0.0, duration, 0.85]}})
		T.face(r, T.nimbus(), back + Vector3.UP * 0.4 - r.toward_camera() * 0.2, 1.0, duration * 0.3, duration * 0.7 + 0.03, {"pop": duration * 0.6, "out": 0.0, "fout": 0.01, "priority": -2})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.1)
	var r := c.toward(origin, center, 1.0, "Wings")
	if not r:
		return true
	var back := Vector3.UP * 1.45 - r.toward_camera() * 0.5
	T.face(r, T.wings("seraph", T.PEARL, T.GOLD, PAIRS), back, 0.85, 0.0, 0.62, {"scale_curve": [0.0, 1.0, 0.1, 1.15, 0.24, 1.05, 0.42, 1.0, 0.62, 0.1], "priority": -1, "curves": {"spread": [0.0, 0.85, 0.08, 1.2, 0.22, 0.95, 0.4, 0.8, 0.62, 0.0]}})
	T.face(r, T.nimbus(), back + Vector3.UP * 0.4 - r.toward_camera() * 0.2, 1.0, 0.0, 0.62, {"spin": Vector3(0, 0, 1.2), "priority": -2, "scale_curve": [0.0, 1.0, 0.1, 1.3, 0.25, 1.1, 0.45, 1.0, 0.62, 0.1]})
	T.shock(r, Vector3.ZERO, 3.4, T.GOLD, 0.0, 0.5)
	var fx := T.bits(c, r)
	fx.burst("feather", Vector3.UP * 1.9, 12, T.PEARL, 0.0, 6.0, 0.8, 0.45, Vector3.UP, 1.2, 3.0)
	fx.flush()
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	var c := T.cast(parent, skill, from, seconds + 0.5, null, false)
	return T.fly(c, from, to, seconds, T.winged_orb(), 0.5, [T.FIRE.edge, T.GOLD.hi], 0.7, {"face": true, "yaw_cam": true}, 0.26)


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.75, "Hit", at + Vector3.BACK)
	if not r:
		return
	T.hit(c, r, Vector3.ZERO, 1.25, "fire", T.FIRE, T.IVORY, 0.0, "feather", 8)
	T.shock(r, Vector3.UP * -at.y, 2.0, T.FIRE, 0.02, 0.45)
