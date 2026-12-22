extends RefCounted
## Lancer Lv.15 "Charge Dash" (stun): the ram. Wind-up: five chevrons light one after another
## down the line. Release: a cone of wind with the lance for a nose bursts down it, dust
## flies off both sides, the foes are knocked with a gold burst.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, T.steel(), 0.9, T.TEAL, 1.2)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(aim), duration + 0.1, "Way", duration)
	if r:
		T.stretch(r, T.show(r, T.chevrons("wind", T.TEAL, 5), Vector3.UP * 0.06, 1.0, Vector3.ZERO, 0.0, duration + 0.1, {"scale_curve": [0.0, 0.05, duration * 0.8, 1.0], "priority": -1, "fout": 0.1}), Vector3(1.5, 1.0, far / 5.4))
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.75)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(center), 0.75 - 0.05, "Stab")
	if not r:
		return true
	T.stretch(r, T.show(r, T.ram("wind", T.TEAL), Vector3(0, 1.1, -1.6), 1.35, Vector3.ZERO, 0.0, 0.42, {"travel": Vector3(0, 0, far - 1.6), "tw": Vector2(0, 0.13), "ease": 2, "spin": Vector3(0, 0, 14.0), "scale_curve": [0.0, 0.8, 0.13, 1.1, 0.42, 1.35], "fout": 0.24, "priority": 1}), Vector3(1.35, 1.35, 3.6))
	T.stab(c, r, far, T.steel(), null, T.hoop("wind", T.TEAL), {"size": 1.0, "hoops": 3, "hoop": 0.95, "time": 0.13})
	T.trail(r, Vector3(0, 0.12, 0), Vector3(0, 0.12, far), 1.3, T.TEAL.edge, T.TEAL.hi, 0.0, 0.12, 0.4)
	T.shock(r, Vector3.ZERO, 2.3, T.TEAL, 0.0, 0.4)
	var fx := T.bits(c, r)
	for k in 4:
		var z := far * (0.15 + 0.22 * float(k))
		for side: float in [-1.0, 1.0]:
			fx.burst("rock", Vector3(side * 0.5, 0.2, z), 3, T.STONE, 0.03 * float(k), 4.5, 0.55, 0.3, Vector3(side, 0.7, 0.2), 0.4, 8.0)
	fx.flush()
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.15, "gold", T.GOLD, T.IVORY, "star")
