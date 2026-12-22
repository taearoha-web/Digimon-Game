extends RefCounted
## Lancer Lv.1 "Thrust": one clean stab. Wind-up: the lance is drawn back, points of light
## run to its head. Release: a barbed streak of wind shoots down the whole line, two hoops
## tear open on it, a small comic burst on every foe it runs through.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, T.steel(), 0.8, T.TEAL, 1.1)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.6)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(center), 0.6 - 0.05, "Stab")
	if not r:
		return true
	T.stab(c, r, far, T.steel(), T.spike("wind", T.TEAL, T.PEARL), T.hoop("wind", T.TEAL), {"size": 0.8, "width": 0.95, "hoops": 2, "hoop": 0.6})
	T.shock(r, Vector3.ZERO, 1.6, T.TEAL, 0.0, 0.35)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 0.95, "teal", T.TEAL, T.IVORY)
