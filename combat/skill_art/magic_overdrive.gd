extends RefCounted
## Mage Lv.90 "Magic Overdrive": the forbidden book opens. A great grimoire spreads its pages over the mage,
## stars and runes pour out of it and wheel round him in two circles.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.ARCANE, 7, 2.1, false)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.7)
	var r := G.root(c, origin, center, 1.6, "Grimoire")
	if not r:
		return true
	P.card(r, G.rune(G.ARCANE, 7, 3), Vector3.UP * 0.05, 2.3, 0.0, 1.5, {}, {"spin": Vector3(0, 1.0, 0), "fout": 0.35})
	var at := r.stage(0.0, -0.9, 3.0)
	P.card(r, G.rune(G.HOLY, 7, 3, 0.05, 0.4), at, 1.75, 0.04, 1.3, {"roll": -1.6}, {"grow": 0.18, "from": 0.3, "fout": 0.3, "priority": -1}, Vector3(PI / 2 - 0.3, atan2(r.toward_camera().x, r.toward_camera().z), 0))
	P.card(r, G.book(G.VOID), at + r.toward_camera() * 0.3, 1.1, 0.0, 1.3, {"face": 2}, {"scale_curve": [0.0, 0.2, 0.14, 1.15, 0.24, 1.0, 0.6, 1.05, 0.9, 1.0], "fout": 0.25})
	var xf := []
	var data := []
	for i in c.n(5, 9, 13):
		var a := lerpf(-1.3, 1.3, float(i) / float(c.n(5, 9, 13) - 1))
		xf.append(G.K.card(at + r.toward_camera() * 0.5, 0.3 if i % 2 == 0 else 0.2, r.toward_camera().cross(Vector3.UP) * sin(a) + Vector3.UP * cos(a)))
		data.append(Color(0.04 * float(i % 5) + 0.12, G.K.rand(float(i)), 0, 0))
	P.many(r, P.star5(G.HOLY), xf, data, 0.05, 0.8, {"face": 2, "burst": 4.2, "brake": 2.0, "gravity": 2.0, "roll": 4.0, "pop": 0.08, "shrink": 0.4}, {"priority": 2})
	P.card(r, P.glint(G.HOLY), at + r.toward_camera() * 0.6, 2.0, 0.1, 0.45, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.0, "life": 0.45}, {"priority": 3})
	return true
