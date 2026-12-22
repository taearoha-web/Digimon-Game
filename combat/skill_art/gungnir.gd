extends RefCounted
## Lancer Lv.50 "Gungnir" (15 m, five foes): the god's spear is thrown. Wind-up: a great spear
## of gold forms over the shoulder in a wheel of runes. Release: it flies the whole line with
## thunder crawling along it, gates of gold tear open one after another, and it bursts at the
## end of its flight.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func _spear() -> Mesh:
	return T.lance("gungnir", T.GOLD, T.LAPIS, T.LAPIS, 4.2, 1.45, Color("a8641a"))


## A gate of runes (radius 1) facing the flight.
static func _gate() -> Mesh:
	return T.keep("ln_rune_gate", func():
		var b := T._new(1.0)
		T.band(b, 0.86, 1.0, T.GOLD, 0.03, 0.035, 0.012, 40, true)
		T.band(b, 0.62, 0.68, T.LAPIS, 0.015, 0.025, 0.012, 36, true)
		for k in 8:
			var a := TAU * float(k) / 8.0
			b.xf = T.at(cos(a) * 0.77, sin(a) * 0.77, a)
			T.sticker(b, T.star2(4, 0.03, 0.1), T.IVORY, 0.0, 0.02, 0.01, true)
			b.xf = T.at(cos(a) * 1.0, sin(a) * 1.0, a - PI / 2)
			T.sticker(b, T.poly([[-0.09, 0], [0.09, 0], [0, 0.26]]), T.GOLD, 0.02, 0.03, 0.01, true)
		return b.commit())


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, _spear(), 0.85, T.GOLD, 1.7, T.pinwheel("gold", T.GOLD, T.LAPIS))
	var r := c.toward(T.ground(origin), T.ground(aim), duration + 0.05, "Wheel", duration)
	T.show(r, _gate(), Vector3(0.55, 1.4, 1.3), 1.0, Vector3.ZERO, 0.0, duration + 0.04, {"spin": Vector3(0, 0, 6.0), "scale_curve": [0.0, 0.1, duration * 0.8, 1.0], "fout": 0.03})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.0)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(center), 1.0 - 0.05, "Throw")
	if not r:
		return true
	T.stab(c, r, far, _spear(), T.spike("gold", T.GOLD, T.IVORY), _gate(), {"size": 1.6, "long": 4.2, "width": 1.35, "hoops": 3, "hoop": 1.3, "time": 0.18, "hold": 0.5})
	for k in c.n(0, 1, 2):
		T.stretch(r, T.show(r, _thunder(), Vector3(0, 1.1, 0), 1.0, Vector3(0, 0, 1.1 + 2.6 * float(k)), 0.06 + 0.07 * float(k), 0.3, {"scale_curve": [0.0, 1.0], "fout": 0.12, "priority": 2}), Vector3(1, 1, far / 5.0))
	T.shock(r, Vector3.ZERO, 3.0, T.GOLD, 0.0, 0.45)
	var end := Vector3(0, 0, far)
	T.hit(c, r, end + Vector3.UP * 1.1, 2.0, "gold", T.GOLD, T.IVORY, 0.12, "star", 14)
	T.shock(r, end, 3.4, T.GOLD, 0.13, 0.5)
	T.light(r, end + Vector3.UP * 1.5, Color("ffd76a"), 2.2, 7.0, 0.12, 0.35)
	return true


## Thunder crawling along +Z, 5 long.
static func _thunder() -> Mesh:
	return T.keep("ln_thunder", func():
		var b := T._new(1.0)
		b.xf = Transform3D(T.LAY, Vector3(0, 0.45, 0))
		T.sticker(b, T.bolt2(5.0, 0.12, 9, 1.3), {"hi": Color.WHITE, "lo": Color("bfe0ff"), "edge": T.LAPIS.lo, "ink": T.LAPIS.edge}, 0.03, 0.05, 0.01, true)
		return b.commit())


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.25, "gold", T.GOLD, T.IVORY, "star")
