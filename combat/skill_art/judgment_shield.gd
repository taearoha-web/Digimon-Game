extends RefCounted
## Defender Lv.90 "Judgment Shield": the verdict. Wind-up: a colossal shield bearing the sun
## turns in the sky over the condemned. Release: it comes down point first and stands on the
## foe with the sun's crown behind it, its seal is burnt into the ground, four small shields
## fall in round it as witnesses.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.6)
	var r := c.root(T.ground(aim), duration + 0.05, "Verdict", T.ground(origin), duration)
	if r:
		T.printed(r, T.plan("gold", T.GOLD, T.LAPIS), 2.6, 0.0, duration + 0.05, 1.0, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.01}, Vector3.ZERO, T.upright(r))
		T.face(r, T.shield("star", T.LAPIS, T.GOLD, "star"), Vector3(0, 5.4, 0), 1.7, 0.0, duration + 0.02, {"travel": Vector3(0, 0.5, 0), "tw": Vector2(0, duration), "scale_curve": [0.0, 0.15, duration * 0.7, 1.0], "fout": 0.01}, {}, 0.0, 0.0)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.3)
	var r := c.root(T.ground(center), 1.2, "Verdict", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.trail(r, Vector3(0, 8.0, 0) - cam * 0.2, Vector3(0, 1.0, 0) - cam * 0.2, 2.6, T.LAPIS.lo, T.GOLD.hi, 0.0, 0.05, 0.24)
	T.face(r, _crown(), Vector3(0, 2.5, 0) - cam * 0.9, 2.6, 0.04, 0.95, {"spin": Vector3(0, 0, 0.35), "pop": 0.12, "out": 0.25, "priority": -1}, {}, 0.0, 0.0)
	T.face(r, T.shield("star", T.LAPIS, T.GOLD, "star"), Vector3(0, 4.6, 0) - cam * 0.7, 1.75, 0.0, 0.98, {"travel": Vector3(0, -2.35, 0), "tw": Vector2(0, 0.05), "ease": 1, "scale_curve": [0.0, 1.0, 0.06, 1.12, 0.14, 1.0, 0.8, 1.0, 0.98, 0.7], "fout": 0.16}, {}, 0.0, 0.0)
	T.printed(r, T.plan("gold", T.GOLD, T.LAPIS), 3.0, 0.0, 1.1, 0.4, {}, Vector3.ZERO, T.upright(r))
	T.printed(r, T.cracks("gold", T.GOLD), 3.6, 0.0, 0.9, 0.0, {"priority": -2, "fout": 0.3}, Vector3.UP * -0.02)
	T.shock(r, Vector3.ZERO, 4.2, T.GOLD, 0.02, 0.5, 1.0)
	T.shock(r, Vector3.UP * 0.01, 3.0, T.LAPIS, 0.12, 0.45, 0.7)
	T.hit(c, r, Vector3(0, 1.1, 0), 1.9, "sun", T.GOLD, T.IVORY, 0.03, "star", 12)
	var spots := []
	for k in 4:
		var a := TAU * (float(k) + 0.5) / 4.0
		var out := Vector3(sin(a), 0, cos(a))
		spots.append(Transform3D(Basis(out.cross(Vector3.UP), -0.1) * Basis(Vector3.UP, a).scaled(Vector3.ONE * 0.55), out * 2.1 + Vector3.UP * 0.5))
	if c.has(1):
		var fx := T.bits(c, r)
		fx.copies(T.shield("cross"), spots, [0.1, 0.13, 0.16, 0.19], 0.85, {"motion": 2, "hold": 0.6}, "witness")
		fx.flush()
	T.light(r, Vector3.UP * 2.0, Color("ffe08a"), 2.6, 7.0, 0.0, 0.4)
	return true


## The sun's crown behind the shield: rays of two lengths round a ring.
static func _crown() -> Mesh:
	return T.keep("df_sun_crown", func():
		var b := T._new()
		T.sticker(b, T.star2(16, 0.66, 1.0, 0.0, 0.16), T.GOLD, 0.04, 0.04, 0.012, true)
		b.xf = T.at(0, 0, 0.1, 1.0, 0.03)
		T.sticker(b, T.star2(16, 0.6, 0.8), T.FIRE, 0.03, 0.0, 0.01, false)
		return b.commit())


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # the blow is the hit
