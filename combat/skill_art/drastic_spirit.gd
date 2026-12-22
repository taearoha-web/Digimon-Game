extends RefCounted
## Warrior Lv.70 "Drastic Spirit": the guardian spirit's embrace. Great golden wings open behind the
## warrior, a ribbon of healing light winds up round him and white feathers settle on the seal.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(W.HOLY, 0.05, 12, 0.22, 0.0), Vector3.UP * 0.05, 2.0, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 1.0, 0)})
		P.gather(r, Vector3(0, 1.2, 0), 2.2, W.HOLY, 0.0, duration, c.n(4, 8, 12), 0.26)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.5)
	var r := W.root(c, origin, center, 1.4, "Embrace")
	if not r:
		return true
	P.card(r, P.ring(W.HOLY, 0.05, 12, 0.22, 0.0, true, 0.45), Vector3.UP * 0.05, 2.0, 0.0, 1.3, {}, {"spin": Vector3(0, 0.6, 0), "fout": 0.35})
	P.card(r, P.wings(W.HOLY, 7), r.stage(0.0, -0.45, 1.35), Vector3(2.0, 2.0, 2.0), 0.0, 1.1, {"face": 2}, {"scale_curve": [0.0, 0.25, 0.16, 1.12, 0.28, 1.0, 0.8, 1.04], "fout": 0.25, "priority": -1})
	P.card(r, P.coil(W.GOLD, 1.0, 0.7, 1.75, 0.1, 2), Vector3.UP * 0.1, Vector3(1.15, 3.0, 1.15), 0.05, 0.95, {"sweep": 0.4, "tail": 1.4}, {"spin": Vector3(0, 3.0, 0), "fout": 0.2})
	if c.has(1):
		var xf := []
		var data := []
		for i in c.n(0, 7, 11):
			var a := float(i) * 2.4
			xf.append(Transform3D(Basis.from_scale(Vector3.ONE * 0.42), Vector3(sin(a), 0, cos(a)) * (0.8 + 0.12 * float(i)) + Vector3.UP * (2.2 + 0.12 * float(i % 4))))
			data.append(Color(0.06 * float(i), W.K.rand(float(i)), 0, 0))
		P.many(r, P.feather(W.HOLY), xf, data, 0.15, 0.95, {"face": 2, "drift": Vector3(0, -1.6, 0), "sway": 0.5, "roll": 1.6, "scatter": 1.0, "pop": 0.1, "shrink": 0.3})
	P.card(r, P.glint(W.HOLY), Vector3(0, 2.9, 0), 1.2, 0.05, 0.45, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.0, "life": 0.45}, {"priority": 3})
	return true
