extends RefCounted
## Lancer Lv.70 "Vanguard Strike" (9 m, four foes, stun): the phalanx. Wind-up: two lances of
## light form up beside the lancer's own. Release: five lances abreast thrust down the line
## as one behind a wall of wind, and the front foe takes a burst of gold.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, T.lance("van", T.STEEL, T.GOLD, T.CRIMSON), 1.0, T.GOLD, 1.7, T.pinwheel("steel", T.STEEL, T.GOLD))
	var r := c.toward(T.ground(origin), T.ground(aim), duration + 0.05, "Ranks", duration)
	T.show(r, _ranks(), Vector3(0, 1.2, -1.9), 1.0, Vector3.ZERO, duration * 0.25, duration * 0.75 + 0.02, {"scale_curve": [0.0, 0.3, duration * 0.4, 1.0], "fout": 0.01})
	return true


## Four lances in a flying wedge beside the middle one (points to +Z).
static func _ranks() -> Mesh:
	return T.keep("ln_ranks", func():
		var b := T._new(0.9)
		for k in 4:
			var side := -1.0 if k % 2 == 0 else 1.0
			var row := float(k / 2) + 1.0
			var spot := Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * 0.95 * row, -0.12 * row, -0.75 * row))
			b.xf = spot
			b.tube([Vector3.ZERO, Vector3(0, 2.1, 0)], [0.07, 0.06], 6, T.SHAFT, T.SHAFT.lightened(0.15))
			T._head(b, spot * Transform3D(Basis.IDENTITY, Vector3(0, 2.05, 0)), T.STEEL, T.CRIMSON, 1.0)
		return b.commit())


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.0)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(center), 1.0 - 0.05, "Phalanx")
	if not r:
		return true
	T.show(r, _ranks(), Vector3(0, 1.2, -1.9), 1.15, Vector3.ZERO, 0.0, 0.5, {"travel": Vector3(0, 0, far - 1.6), "tw": Vector2(0, 0.12), "ease": 2, "scale_curve": [0.0, 1.0], "fout": 0.22, "priority": 1})
	T.stab(c, r, far, T.lance("van", T.STEEL, T.GOLD, T.CRIMSON), T.spike("steel", T.LAPIS, T.PEARL), T.hoop("gold", T.GOLD), {"size": 1.25, "width": 1.5, "hoops": 2, "hoop": 1.05, "time": 0.12, "hold": 0.38})
	for side: float in [-1.0, 1.0]:
		T.trail(r, Vector3(side * 1.35, 0.1, 0), Vector3(side * 1.35, 0.1, far * 0.85), 0.5, T.LAPIS.lo, T.PEARL.hi, 0.0, 0.12, 0.4)
	T.shock(r, Vector3.ZERO, 3.0, T.GOLD, 0.0, 0.45)
	var fx := T.bits(c, r)
	for k in 4:
		fx.burst("spark", Vector3(0, 0.9, far * (0.2 + 0.24 * float(k))), 4, T.GOLD, 0.03 * float(k), 6.0, 0.55, 0.36, Vector3(0, 0.6, 0.6), 0.9, 5.0)
	fx.flush()
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.35, "gold", T.GOLD, T.IVORY, "star")
