extends RefCounted
## Defender Lv.72 "Grand Provoke" (8 m, taunt): the king of lions. Wind-up: crimson banners start
## up on the rim. Release: a crowned lion twice a man's height roars over the defender in a mane
## of flame, banners stand planted round the whole field, three jagged rings of fire run out.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 2.8, "ember", T.GOLD, T.CRIMSON)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.45)
	var r := c.root(T.ground(origin), 1.35, "King", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var reach := float(skill.get("radius", 8.0))
	var head := Vector3.UP * 3.3 - cam * 1.3
	T.face(r, _mane(), head - cam * 0.15, 2.3, 0.0, 1.15, {"spin": Vector3(0, 0, 0.7), "scale_curve": [0.0, 0.2, 0.1, 1.2, 0.2, 1.0, 0.95, 1.05, 1.15, 0.1], "fout": 0.05, "priority": -1})
	T.face(r, _king(), head, 1.6, 0.0, 1.15, {"scale_curve": [0.0, 0.3, 0.08, 1.25, 0.16, 1.08, 0.22, 1.2, 0.28, 1.08, 0.34, 1.16, 0.5, 1.0, 1.0, 1.0, 1.15, 0.1], "fout": 0.05})
	T.printed(r, T.plan("ember", T.GOLD, T.CRIMSON), 3.0, 0.0, 1.2, 0.5, {}, Vector3.ZERO, T.upright(r))
	T.shock(r, Vector3.ZERO, reach, T.CRIMSON, 0.0, 0.5, 0.9, 22.0)
	T.shock(r, Vector3.UP * 0.01, reach, T.FIRE, 0.12, 0.5, 0.7, 22.0)
	T.shock(r, Vector3.UP * 0.02, reach * 0.8, T.GOLD, 0.26, 0.5, 0.6, 22.0)
	var spots := []
	var late := []
	var n := c.n(6, 8, 8)
	for k in n:
		var a := TAU * (float(k) + 0.5) / float(n)
		var turn := T.A.S.face_camera(r) + 0.35 * sin(a)
		spots.append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * 1.15), Vector3(sin(a), 0, cos(a)) * (reach - 0.4)))
		late.append(0.05 + 0.02 * float(k))
	var fx := T.bits(c, r)
	fx.copies(_banner(), spots, late, 1.1, {"motion": 2, "hold": 0.75}, "banner")
	fx.wave("spark", Vector3.UP * 0.3, reach * 0.8, 18, T.FIRE, 0.0, 0.65, 0.5, 0.3)
	fx.flush()
	T.light(r, head, Color("ff8a3a"), 2.4, 8.0, 0.0, 0.4)
	return true


static func _king() -> Mesh:
	return T.keep("df_king", func():
		var b := T._new()
		T._lion(b, Transform3D.IDENTITY)
		b.xf = T.at(0, 0.66, 0, 1.0, 0.17)
		T.sticker(b, T.crown2(0.52, 0.55), T.GOLD, 0.05, 0.05, 0.014, true)
		for k in 3:
			b.xf = T.at(-0.28 + 0.28 * float(k), 0.8, 0, 1.0, 0.21)
			T.sticker(b, T.disc2(0.07, 8), T.CRIMSON if k != 1 else T.LAPIS, 0.0, 0.025, 0.006, false)
		return b.commit())


static func _mane() -> Mesh:
	return T.keep("df_mane", func():
		var b := T._new(1.0)
		for k in 14:
			b.xf = T.at(0, 0, TAU * float(k) / 14.0, 1.0, 0.002 * float(k % 2)) * T.at(0, 0.5)
			T.sticker(b, T.flame2(0.52 if k % 2 == 0 else 0.4, 0.17), T.FIRE, 0.035, 0.035, 0.01, true)
		return b.commit())


## A banner on a pole, 2 high.
static func _banner() -> Mesh:
	return T.keep("df_banner", func():
		var b := T._new(0.85)
		b.tube([Vector3(0, -0.1, 0), Vector3(0, 2.05, 0)], [0.045, 0.04], 6, T.ROCK.ink, T.ROCK.edge)
		b.cone(Vector3(0, 2.02, 0), Vector3(0, 2.35, 0), 0.09, 5, T.GOLD.edge, T.GOLD.hi)
		b.xf = T.at(0, 1.95, 0, 1.0, 0.03)
		T.sticker(b, T.poly([[-0.42, 0], [0.42, 0], [0.42, -1.0], [0, -1.28], [-0.42, -1.0]]), T.CRIMSON, 0.05, 0.05, 0.012, true)
		b.xf = T.at(0, 1.42, 0, 0.3, 0.06)
		T.sticker(b, T.star2(8, 0.4, 0.9), T.GOLD, 0.07, 0.06, 0.02, false)
		return b.commit())


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 0.9, "fire", T.FIRE, T.GOLD, "spark")
	var r := c.root(at, 0.95, "Anger", at + Vector3.BACK)
	if r:
		T.face(r, T.anger(), Vector3(0.45, 1.55, 0), 0.9, 0.05, 0.85, {"scale_curve": [0.0, 0.2, 0.1, 1.3, 0.2, 0.9, 0.36, 1.12, 0.5, 0.95, 0.7, 1.0, 0.85, 0.0]})
