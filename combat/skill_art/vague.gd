extends RefCounted
## Mage Lv.70 "Vague": the mage becomes a moonlit rumour. A great crescent moon rises behind him, stars turn
## round him in a slow ring and a mist of night rolls over his feet.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.NIGHT, 8, 1.8, false)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.5)
	var r := G.root(c, origin, center, 1.4, "Moon")
	if not r:
		return true
	P.card(r, G.rune(G.ARCANE, 8, 3), Vector3.UP * 0.05, 2.0, 0.0, 1.3, {}, {"spin": Vector3(0, 0.6, 0), "fout": 0.35})
	P.card(r, G.moon(G.HOLY), r.stage(0.0, -1.0, 2.75), 1.35, 0.0, 1.15, {"face": 2, "turn": 0.35}, {"scale_curve": [0.0, 0.3, 0.16, 1.1, 0.26, 1.0], "travel": Vector3(0, 0.45, 0), "tw": Vector2(0, 0.6), "ease": 2, "fout": 0.3, "priority": -1})
	var xf := []
	var data := []
	for i in c.n(4, 6, 8):
		var a := TAU * float(i) / float(c.n(4, 6, 8))
		xf.append(Transform3D(Basis.from_scale(Vector3.ONE * (0.3 if i % 2 == 0 else 0.2)), Vector3(sin(a) * 1.55, 1.1 + 0.35 * sin(a * 2.0), cos(a) * 1.55)))
		data.append(Color(0.03 * float(i), G.K.rand(float(i)), 0, 0))
	P.many(r, P.star5(G.ARCANE), xf, data, 0.05, 0.9, {"face": 2, "roll": 2.0, "pop": 0.12, "shrink": 0.25}, {"spin": Vector3(0, 2.4, 0)})
	P.dust(r, Vector3.ZERO, 1.2, c.n(0, 6, 9), G.ARCANE, 0.0, 0.42, 1.0, 1.0)
	P.card(r, P.glint(G.HOLY), r.stage(0.0, -0.6, 3.6), 1.1, 0.25, 0.5, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.0, "life": 0.5}, {"priority": 3})
	return true
