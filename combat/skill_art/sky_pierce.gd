extends RefCounted
## Lancer Lv.90 "Sky Pierce" (13 m, eight foes): the lance that parts the clouds. Wind-up: a
## white lance and a wheel of blue sky. Release: it goes through a row of clouds, each blown
## aside in two halves off a ring of blue, a road of open sky left under it.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func _spear() -> Mesh:
	return T.lance("sky", T.PEARL, T.SKY, T.SKY, 4.0, 1.4, Color("3a6cb8"))


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, _spear(), 1.0, T.SKY, 2.0, T.pinwheel("sky", T.SKY, T.PEARL))
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.15)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(center), 1.15 - 0.05, "Pierce")
	if not r:
		return true
	T.stab(c, r, far, _spear(), T.spike("sky", T.SKY, T.PEARL), T.hoop("sky", T.SKY), {"size": 1.45, "long": 4.0, "width": 1.9, "hoops": 4, "hoop": 1.45, "time": 0.12, "hold": 0.45, "y": 1.25})
	var n := c.n(2, 3, 4)
	for side: float in [-1.0, 1.0]:
		var spots := []
		var late := []
		for k in n:
			var f := (float(k) + 0.6) / float(n)
			spots.append(Transform3D(Basis(Vector3.UP, A.S.face_camera(r)).scaled(Vector3.ONE * (0.85 + 0.4 * f)), Vector3(side * 0.6, 0.6 + 0.35 * float(k % 2), far * f)))
			late.append(0.12 * f)
		r.swarm(T.cloud(), K.SOLID, T.PAINT.merged({"motion": 2, "hold": 0.45}), spots, late.map(func(d): return Color(d, 0.5, 0, 0)), 0.0, 0.95, {"at": Vector3.ZERO, "travel": Vector3(side * 1.9, 0.5, 0), "tw": Vector2(0.05, 0.6), "ease": 2, "fin": 0.001, "fout": 0.3, "priority": 1})
	T.stretch(r, T.show(r, _road(), Vector3.UP * 0.05, 1.0, Vector3.ZERO, 0.0, 1.0, {"scale_curve": [0.0, 0.1, 0.12, 1.0], "fout": 0.35, "priority": -1}), Vector3(1.0, 1.0, far / 8.0))
	T.shock(r, Vector3.ZERO, 3.4, T.SKY, 0.0, 0.45)
	var end := Vector3(0, 1.25, far)
	T.hit(c, r, end, 2.2, "sky", T.SKY, T.IVORY, 0.12, "feather", 12)
	var fx := T.bits(c, r)
	fx.float_up("feather", Vector3(0, 0.8, far * 0.5), far * 0.4, 9, T.PEARL, 0.15, 0.95, 0.42, 0.6, 0.2, 1.4)
	fx.flush()
	return true


## A strip of open sky on the ground, stars in it (8 long along +Z).
static func _road() -> Mesh:
	return T.keep("ln_sky_road", func():
		var b := T._new(1.0)
		b.xf = Transform3D(T.LAY, Vector3.ZERO)
		T.sticker(b, T.mirrored([[0, 8.0], [0.42, 7.2], [0.7, 5.6], [0.62, 4.0], [0.78, 2.6], [0.5, 1.0], [0, 0.3]]), {"hi": T.SKY.hi, "lo": T.SKY.lo, "edge": T.PEARL.hi, "ink": T.SKY.edge}, 0.08, 0.07, 0.008, false)
		for k in 6:
			b.xf = Transform3D(T.LAY, Vector3(0, 0.02, 0)) * T.at((K.rand(float(k)) - 0.5) * 0.7, 1.4 + float(k) * 1.0, 0.0)
			T.sticker(b, T.star2(4, 0.05, 0.2), T.PEARL, 0.0, 0.0, 0.004, false)
		return b.commit())


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.35, "sky", T.SKY, T.IVORY, "star")
