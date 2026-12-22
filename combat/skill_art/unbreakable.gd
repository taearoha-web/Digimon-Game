extends RefCounted
## Defender Lv.76 "Unbreakable" (defence, healing): the diamond. Wind-up: splinters of light run
## in. Release: a cut diamond taller than a man closes round the defender, its edges flash one
## after another, cut stones turn round it, green pluses rise inside.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 2.0, "ice", T.PEARL, T.ICE)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.6)
	var r := c.root(T.ground(origin), 1.5, "Diamond", T.ground(origin))
	if not r:
		return true
	T.stretch(r, T.show(r, T.diamond(), Vector3.UP * -0.35, 1.0, Vector3.ZERO, 0.0, 1.35, {"spin": Vector3(0, 0.9, 0), "scale_curve": [0.0, 0.2, 0.1, 1.18, 0.2, 1.0, 1.1, 1.0, 1.35, 1.35], "fout": 0.18, "priority": 1}), Vector3(1.75, 1.75, 1.75))
	T.show(r, _stones(), Vector3.UP * 1.5, 2.15, Vector3(0.12, 0, 0), 0.08, 1.2, {"spin": Vector3(0, 2.4, 0), "scale_curve": [0.0, 0.3, 0.16, 1.1, 0.26, 1.0, 1.0, 1.0, 1.2, 1.4], "fout": 0.18})
	T.printed(r, T.plan("ice", T.PEARL, T.ICE), 2.6, 0.0, 1.4, 0.4, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, 4.0, T.ICE, 0.03, 0.5, 0.9)
	T.glint(r, Vector3(-0.7, 2.6, 0), 1.0, T.ICE, 0.12, 0.35)
	T.glint(r, Vector3(0.8, 1.9, 0), 0.8, T.ICE, 0.45, 0.35)
	var fx := T.bits(c, r)
	fx.float_up("plus", Vector3.ZERO, 1.3, 9, T.JADE, 0.15, 1.0, 0.34, 1.8, 0.3, 0.8)
	fx.burst("shard", Vector3.UP * 1.4, 10, T.ICE, 0.02, 6.5, 0.6, 0.36)
	fx.flush()
	return true


## Six cut stones in a ring of radius 1.
static func _stones() -> Mesh:
	return T.keep("df_stones", func():
		var b := T._new()
		for k in 6:
			var turn := Basis(Vector3.UP, TAU * float(k) / 6.0)
			b.xf = Transform3D(turn, turn * Vector3(0, 0, 1)) * T.at(0, 0, 0, 0.19 if k % 2 == 0 else 0.13)
			T.sticker(b, T.mirrored([[0, 1.0], [0.62, 0.3], [0.5, -0.2], [0, -1.0]]), T.ICE if k % 2 == 0 else T.GOLD, 0.1, 0.1, 0.03, true)
			b.xf = b.xf * T.at(-0.14, 0.24, 0.3, 0.32, 0.06)
			T.sticker(b, T.mirrored([[0, 1.0], [0.4, 0.3], [0, -1.0]]), T.IVORY, 0.0, 0.0, 0.01, false)
		return b.commit())


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # nothing is struck
