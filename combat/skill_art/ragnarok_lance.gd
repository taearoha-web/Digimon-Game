extends RefCounted
## Lancer Lv.100 "Ragnarok Lance" (15 m, ten foes): the last day. Wind-up: a black sun in a
## crown of fire rises behind the lancer, a lance of crimson and gold taller than any house is
## drawn back. Release: it goes down the line with two dragons wound round it, the ground
## splits to its fire, and the line's end goes up in one great burst.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


## The streak of the last day: night, hemmed with fire.
const NIGHT := {"hi": Color("7a1c44"), "lo": Color("2c0822"), "edge": Color("ff5a1e"), "ink": Color("ffd23c")}


static func _spear() -> Mesh:
	return T.lance("ragnarok", T.CRIMSON, T.GOLD, T.FIRE, 5.0, 1.9, Color("2a0a1c"))


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, _spear(), 1.05, T.FIRE, 2.4, T.pinwheel("fire", T.CRIMSON, T.GOLD))
	var r := c.root(T.ground(origin), duration + 0.05, "Eclipse", T.ground(origin), duration)
	if r:
		T.face(r, T.eclipse(), Vector3.UP * 2.7 - r.toward_camera() * 1.0, 1.7, 0.0, duration + 0.02, {"spin": Vector3(0, 0, 0.8), "scale_curve": [0.0, 0.05, duration, 1.0], "fout": 0.01, "priority": -2})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.45)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(center), 1.45 - 0.05, "Ragnarok")
	if not r:
		return true
	T.face(r, T.eclipse(), Vector3.UP * 2.7 - r.toward_camera() * 1.0, 1.7, 0.0, 0.32, {"spin": Vector3(0, 0, 0.8), "scale_curve": [0.0, 1.0, 0.08, 1.2, 0.32, 0.05], "priority": -2})
	T.stab(c, r, far, _spear(), T.spike("ragnarok", NIGHT, T.FIRE), T.hoop("fire", T.FIRE), {"size": 1.8, "long": 5.0, "width": 2.3, "hoops": 4, "hoop": 1.8, "time": 0.14, "hold": 0.5, "y": 1.4})
	for side: float in [-1.0, 1.0]:
		T.show(r, T.dragon_line("fire", T.FIRE_SKIN, T.GOLD) if side < 0.0 else T.dragon_line("red", T.CRIMSON, T.GOLD), Vector3(side * 1.5, 2.1, far * 0.34), 1.15, Vector3(0, side * -0.08, 0), 0.0, 0.85, {"travel": Vector3(side * -0.9, 0.3, far * 0.72), "tw": Vector2(0, 0.85), "scale_curve": [0.0, 0.35, 0.1, 1.0, 0.7, 1.0, 0.85, 0.7], "rot_axis": Vector3.BACK, "rot_curve": [0.0, side * 0.7, 0.85, side * -0.5], "fout": 0.2, "priority": 2})
	T.stretch(r, T.show(r, T.rift("lava", T.FIRE), Vector3.UP * 0.05, 1.0, Vector3.ZERO, 0.0, 1.3, {"scale_curve": [0.0, 0.1, 0.13, 1.0], "fout": 0.4, "priority": -1}), Vector3(2.5, 1.0, far / 8.0))
	var spots := []
	var late := []
	var n := c.n(8, 10, 14)
	for k in n:
		var f := (float(k) + 0.5) / float(n)
		var side := -1.0 if k % 2 == 0 else 1.0
		spots.append(Transform3D((Basis(Vector3.BACK, side * -0.45) * Basis(Vector3.UP, float(k))).scaled(Vector3(1.3, 1.0 + 0.9 * K.rand(float(k) * 1.9), 1.3)), Vector3(side * (1.7 + 0.4 * K.rand(float(k) * 3.7)), 0, far * f)))
		late.append(0.03 + 0.13 * f)
	var fx := T.bits(c, r)
	fx.copies(_rock(), spots, late, 1.25, {"motion": 2, "hold": 0.65, "shadow": Color("2a0a1c")}, "rocks")
	for k in 5:
		fx.burst("spark", Vector3(0, 1.0, far * (0.15 + 0.2 * float(k))), 4, T.FIRE, 0.03 * float(k), 7.5, 0.8, 0.48, Vector3.UP, 0.9, 3.0)
	fx.flush()
	var end := Vector3(0, 0, far)
	T.hit(c, r, end + Vector3.UP * 1.4, 3.0, "fire", T.FIRE, T.IVORY, 0.13, "star", 18)
	T.shock(r, end, 5.0, T.FIRE, 0.14, 0.6)
	T.shock(r, Vector3.ZERO, 4.2, T.CRIMSON, 0.0, 0.5)
	T.light(r, Vector3(0, 2.0, far * 0.6), Color("ff8a3a"), 3.0, 11.0, 0.05, 0.5)
	return true


## A shard of black rock with fire at its foot, 1 high.
static func _rock() -> Mesh:
	return T.keep("ln_rock", func():
		var b := T._new(0.35)
		b.loft([[Vector3(0, -0.1, 0), Vector3(0.34, 0, 0), Vector3(0, 0, 0.3), T.FIRE.hi, 1.0], [Vector3(0, 0.22, 0), Vector3(0.3, 0, 0), Vector3(0, 0, 0.26), T.FIRE.edge, 0.9], [Vector3(0, 0.3, 0), Vector3(0.27, 0, 0), Vector3(0, 0, 0.24), Color("5a2430")], [Vector3(0.05, 0.75, 0.02), Vector3(0.16, 0, 0), Vector3(0, 0, 0.15), Color("7a3a44")], [Vector3(0.08, 1.05, 0), Vector3(0.01, 0, 0), Vector3(0, 0, 0.01), Color("a85a58")]], 6)
		return b.commit())


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.6, "fire", T.FIRE, T.IVORY, "star")
