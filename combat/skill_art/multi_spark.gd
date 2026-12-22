extends RefCounted
## Priest Lv.10 "Multi Spark": four stars. Wind-up: four gold stars with ivory hearts light
## one arc over the priest. Release: each flies at its foe on a streak of blue and bursts.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.15)
	if r:
		T.face(r, T.stars(4, 0.42), Vector3.UP * 1.55 - r.toward_camera() * 0.3, 1.05, 0.0, duration + 0.05, {"pop": duration * 0.8, "out": 0.02, "priority": -1})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.4)
	var r := c.toward(origin, center, 0.35, "Loose")
	if r:
		T.glint(r, r.to_local(c.hand()), 0.8, T.GOLD)
		T.shock(r, Vector3.ZERO, 1.7, T.LAPIS, 0.0, 0.35)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	var c := T.cast(parent, skill, from, seconds + 0.5, null, false)
	return T.fly(c, from, to, seconds, T.stars(1), 0.46, [T.LAPIS.lo, T.GOLD.hi], 0.5, {"face": true, "yaw_cam": true, "spin": Vector3(0, 0, 14.0)})


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.65, "Hit", at + Vector3.BACK)
	if not r:
		return
	T.hit(c, r, Vector3.ZERO, 0.95, "gold", T.GOLD, T.IVORY, 0.0, "star", 8)
	T.shock(r, Vector3.UP * -at.y, 1.4, T.LAPIS, 0.02, 0.4)
