extends RefCounted
## Lancer Lv.60 "Dragon Tooth" (10 m, six foes): the jaws of the earth. Wind-up: the lance
## glows crimson over a red pinwheel. Release: the stab opens a red gum down the line and two
## rows of ivory fangs spring up and lean in over it, closing like a dragon's bite.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, T.lance("dragon", T.CRIMSON, T.GOLD, T.CRIMSON), 1.0, T.FIRE, 1.6, T.pinwheel("fire", T.CRIMSON, T.GOLD))
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.1)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(center), 1.1 - 0.05, "Jaws")
	if not r:
		return true
	T.stretch(r, T.show(r, T.rift("gum", {"hi": Color("ff9a9a"), "lo": Color("e02848"), "edge": T.CRIMSON.edge, "ink": T.CRIMSON.ink}), Vector3.UP * 0.05, 1.0, Vector3.ZERO, 0.0, 0.95, {"scale_curve": [0.0, 0.1, 0.1, 1.0], "fout": 0.3, "priority": -1}), Vector3(1.8, 1.0, far / 8.0))
	var spots := []
	var late := []
	var pairs := c.n(5, 6, 8)
	for k in pairs:
		var f := (float(k) + 0.5) / float(pairs)
		for side: float in [-1.0, 1.0]:
			var size := 1.0 + 0.75 * sin(f * PI) + (0.25 if k % 2 == 0 else 0.0)
			spots.append(Transform3D(Basis(Vector3.UP, 0.0 if side < 0.0 else PI).scaled(Vector3(1.15, 1.35, 1.15) * size), Vector3(side * 1.25, -0.05, far * f + (0.3 if side > 0.0 else 0.0))))
			late.append(0.1 * f)
	var fx := T.bits(c, r)
	fx.copies(T.fang(), spots, late, 0.95, {"motion": 2, "hold": 0.5}, "fangs")
	for k in 4:
		fx.burst("rock", Vector3(0, 0.2, far * (0.2 + 0.22 * float(k))), 4, T.CRIMSON, 0.03 * float(k), 6.0, 0.6, 0.32, Vector3.UP, 0.9, 10.0)
	fx.flush()
	T.stab(c, r, far, T.lance("dragon", T.CRIMSON, T.GOLD, T.CRIMSON), T.spike("fire", T.CRIMSON, T.FIRE), null, {"size": 1.0, "width": 1.0, "y": 1.2, "hold": 0.22})
	T.shock(r, Vector3.ZERO, 2.6, T.CRIMSON, 0.0, 0.42)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.2, "crimson", T.CRIMSON, T.IVORY, "shard", false)
