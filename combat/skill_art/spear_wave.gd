extends RefCounted
## Lancer Lv.20 "Spear Wave" (11 m, five foes): a wave with lance heads for a crest. Wind-up:
## the lance drawn back over a pinwheel. Release: three crescents of wind, each wider than
## the last and set with spearheads, roll down the whole line.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, T.steel(), 0.95, T.SKY, 1.35)
	return true


## A crest: a crescent on the ground plane, its belly at +Z, five spearheads riding on it.
static func _crest() -> Mesh:
	return T.keep("ln_crest", func():
		var b := T._new(1.0)
		for lift in [0.0, 0.75]:
			b.xf = Transform3D(T.LAY * Basis(Vector3.RIGHT, lift), Vector3.ZERO)
			T.sticker(b, Transform2D(PI, Vector2(0, -0.9)) * T.moon2(1.0, 0.42, 1.2), T.SKY if lift == 0.0 else T.TEAL, 0.05, 0.045, 0.01, true)
		for k in 5:
			var a := (float(k) - 2.0) * 0.42
			b.xf = Transform3D(T.LAY, Vector3(0, 0.05, 0)) * T.at(-sin(a) * 0.98, cos(a) * 0.98 - 0.9, a)
			T.sticker(b, T.mirrored([[0, 0.62], [0.15, 0.22], [0.09, -0.05], [0, -0.05]]), T.STEEL, 0.035, 0.035, 0.012, true)
		return b.commit())


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.95)
	var far := T.reach(skill)
	var r := c.toward(T.ground(origin), T.ground(center), 0.95 - 0.05, "Stab")
	if not r:
		return true
	for k in 3:
		if k == 1 and not c.has(1):
			continue
		var wide := [1.0, 1.5, 2.0][k] as float
		T.show(r, _crest(), Vector3(0, 0.75, 0.2), wide, Vector3.ZERO, 0.0, 0.6, {"travel": Vector3(0, 0, far * [0.34, 0.66, 0.97][k]), "tw": Vector2(0, 0.16 + 0.05 * float(k)), "ease": 2, "scale_curve": [0.0, 0.35, 0.16, 1.0, 0.6, 1.15], "fout": 0.2, "priority": 1})
	T.trail(r, Vector3(0, 0.12, 0), Vector3(0, 0.12, far), 1.7, T.SKY.edge, T.SKY.hi, 0.0, 0.16, 0.45)
	T.stab(c, r, far, T.steel(), null, null, {"size": 0.95, "time": 0.16})
	T.shock(r, Vector3.ZERO, 2.4, T.SKY, 0.0, 0.4)
	var fx := T.bits(c, r)
	for k in 5:
		fx.burst("shard", Vector3(0, 0.6, far * (0.18 + 0.19 * float(k))), 3, T.SKY, 0.03 * float(k), 5.0, 0.55, 0.32, Vector3.UP, 0.9, 7.0)
	fx.flush()
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.05, "sky", T.SKY, T.IVORY)
