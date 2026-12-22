extends RefCounted
## Lancer Lv.40 "Iron Resolve" (defence, healing): the hedge of lances. Wind-up: a steel seal
## opens. Release: eight lances drop point up out of the light and stand in a ring round the
## lancer, a band of steel closes on them, green pluses rise.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := c.root(T.ground(origin), duration + 0.1, "Gather", T.ground(origin), duration)
	T.printed(r, T.pinwheel("steel", T.STEEL, T.GOLD), 1.9, 0.0, duration + 0.08, -4.0, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.06})
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.5)
	var r := c.root(T.ground(origin), 1.5 - 0.1, "Hedge", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var spots := []
	var late := []
	for k in 8:
		var a := TAU * (float(k) + 0.5) / 8.0
		var out := Vector3(sin(a), 0, cos(a))
		spots.append(Transform3D((Basis(out.cross(Vector3.UP), -0.16) * Basis.IDENTITY).scaled(Vector3(0.8, 0.62, 0.8)), out * 1.55 - Vector3.UP * 0.1))
		late.append(0.025 * float(k))
	var fx := T.bits(c, r)
	fx.copies(T.lance("hedge", T.STEEL, T.GOLD, T.CRIMSON), spots, late, 1.35, {"motion": 2, "hold": 0.85}, "hedge")
	fx.float_up("plus", Vector3.ZERO, 1.2, 9, T.JADE, 0.12, 1.0, 0.36, 1.7, 0.3, 0.7)
	fx.wave("spark", Vector3.UP * 0.3, 1.8, 10, T.GOLD, 0.2, 0.5, 0.32, 0.4)
	fx.flush()
	T.show(r, _girdle(), Vector3.UP * 0.75, 1.62, Vector3.ZERO, 0.16, 1.05, {"scale_curve": [0.0, 1.9, 0.12, 0.95, 0.2, 1.0, 0.85, 1.0, 1.05, 1.3], "spin": Vector3(0, 0.8, 0)}, T.BODY)
	T.printed(r, T.pinwheel("steel", T.STEEL, T.GOLD), 2.3, 0.0, 1.3, -0.8)
	T.shock(r, Vector3.ZERO, 3.2, T.STEEL, 0.02, 0.5)
	T.shock(r, Vector3.UP * 0.6, 2.4, T.GOLD, 0.28, 0.35, 0.6)
	return true


## The band of steel, studded with gold.
static func _girdle() -> Mesh:
	return T.keep("ln_girdle", func():
		var b := T._new(0.7)
		T.lathe(b, [[-0.13, 1.0, T.STEEL.ink], [-0.1, 1.02, T.STEEL.ink], [-0.1, 1.02, T.STEEL.edge], [-0.03, 1.04, T.STEEL.hi], [0.05, 1.04, T.STEEL.lo], [0.1, 1.02, T.STEEL.edge], [0.1, 1.02, T.STEEL.ink], [0.13, 1.0, T.STEEL.ink]], 30)
		b.emit = 0.9
		for k in 8:
			b.xf = Transform3D(Basis(Vector3.UP, TAU * float(k) / 8.0), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.06))
			T.sticker(b, T.star2(4, 0.05, 0.15), T.GOLD, 0.02, 0.03, 0.01, true)
		return b.commit())
