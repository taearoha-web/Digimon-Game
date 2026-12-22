extends RefCounted
## Lancer Lv.80 "Dragon Lance" (14 m, eight foes, burns): the dragon is loosed. Wind-up: the
## crimson lance drawn back, fire run in to its head. Release: a serpent of fire eight metres
## long swims down the whole line and out at its end; a street of flames is left standing.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, T.lance("dragon", T.CRIMSON, T.GOLD, T.CRIMSON), 1.15, T.FIRE, 1.9, T.pinwheel("fire", T.CRIMSON, T.GOLD))
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.15)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(center), 1.15 - 0.05, "Dragon")
	if not r:
		return true
	T.show(r, T.dragon_line("fire", T.FIRE_SKIN, T.GOLD), Vector3(0, 2.0, far * 0.36), 1.25, Vector3.ZERO, 0.0, 0.8, {"travel": Vector3(0, 0, far * 0.75), "tw": Vector2(0, 0.8), "lob": 0.7, "scale_curve": [0.0, 0.35, 0.1, 1.0, 0.65, 1.0, 0.8, 0.7], "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.35, 0.4, -0.35, 0.8, 0.25], "fout": 0.18, "priority": 2})
	T.stretch(r, T.show(r, T.rift("lava", T.FIRE), Vector3.UP * 0.05, 1.0, Vector3.ZERO, 0.0, 1.05, {"scale_curve": [0.0, 0.1, 0.12, 1.0], "fout": 0.35, "priority": -1}), Vector3(1.6, 1.0, far / 8.0))
	T.trail(r, Vector3(0, 0.9, 0), Vector3(0, 0.9, far), 1.7, T.CRIMSON.lo, T.FIRE.hi, 0.0, 0.14, 0.3)
	var spots := []
	var late := []
	var n := c.n(8, 12, 16)
	for k in n:
		var f := (float(k) + 0.5) / float(n)
		var side := -1.0 if k % 2 == 0 else 1.0
		spots.append(Transform3D(Basis(Vector3.UP, float(k)).scaled(Vector3.ONE * (0.7 + 0.45 * K.rand(float(k) * 1.9))), Vector3(side * (0.85 + 0.35 * K.rand(float(k) * 3.7)), 0, far * f)))
		late.append(0.03 + 0.14 * f)
	var fx := T.bits(c, r)
	fx.copies(T.fire_tongue(), spots, late, 1.05, {"motion": 2, "hold": 0.5}, "street")
	for k in 4:
		fx.burst("spark", Vector3(0, 1.0, far * (0.2 + 0.24 * float(k))), 4, T.FIRE, 0.03 * float(k), 6.0, 0.7, 0.4, Vector3.UP, 0.9, 3.0)
	fx.flush()
	T.shock(r, Vector3.ZERO, 3.2, T.FIRE, 0.0, 0.45)
	T.light(r, Vector3(0, 2.0, far * 0.5), Color("ff9a3a"), 2.4, 9.0, 0.04, 0.45)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.35, "fire", T.FIRE, T.IVORY, "spark")
