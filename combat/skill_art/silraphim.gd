extends RefCounted
## Mage Lv.60 "Silraphim": the seraph's favour. Three pairs of rose-white wings open behind the mage under a
## golden halo, and feathers fall on the star at his feet.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.ROSE, 5, 1.8, false)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.5)
	var r := G.root(c, origin, center, 1.4, "Seraph")
	if not r:
		return true
	P.card(r, G.rune(G.ROSE, 5), Vector3.UP * 0.05, 2.0, 0.0, 1.3, {}, {"spin": Vector3(0, 0.8, 0), "fout": 0.35})
	var back := r.stage(0.0, -0.45, 1.35)
	P.card(r, P.wings(G.ROSE, 7), back, 2.05, 0.0, 1.15, {"face": 2}, {"scale_curve": [0.0, 0.25, 0.16, 1.12, 0.28, 1.0, 0.6, 0.95, 0.85, 1.03], "fout": 0.25, "priority": -1})
	P.card(r, P.wings(G.HOLY, 6), back + Vector3.DOWN * 0.35 + r.toward_camera() * 0.05, Vector3(1.35, 1.0, 1.35), 0.05, 1.1, {"face": 2, "turn": PI}, {"scale_curve": [0.0, 0.25, 0.16, 1.12, 0.28, 1.0], "fout": 0.25, "priority": -1})
	P.card(r, P.ring(G.HOLY, 0.16, 12, 0.24, 0.0, false), Vector3(0, 2.6, 0), 0.75, 0.1, 1.0, {"roll": 1.4}, {"grow": 0.14, "from": 0.2, "fout": 0.25}, Vector3(0.35, atan2(r.toward_camera().x, r.toward_camera().z), 0))
	if c.has(1):
		var xf := []
		var data := []
		for i in c.n(0, 6, 10):
			var a := float(i) * 2.4
			xf.append(Transform3D(Basis.from_scale(Vector3.ONE * 0.42), Vector3(sin(a), 0, cos(a)) * (0.9 + 0.1 * float(i)) + Vector3.UP * (2.3 + 0.1 * float(i % 4))))
			data.append(Color(0.06 * float(i), G.K.rand(float(i)), 0, 0))
		P.many(r, P.feather(G.ROSE), xf, data, 0.15, 0.95, {"face": 2, "drift": Vector3(0, -1.6, 0), "sway": 0.5, "roll": 1.6, "scatter": 1.0, "pop": 0.1, "shrink": 0.3})
	return true
