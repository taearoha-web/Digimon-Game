extends RefCounted
## Mage Lv.40 "Energy Shield": a hive of light. Hexagon plates of blue force snap into place one by one round
## the mage, front to back, over a six-pointed star.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.ICE, 6, 1.7, false)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.35)
	var r := G.root(c, origin, center, 1.25, "Hive")
	if not r:
		return true
	P.card(r, G.rune(G.ICE, 6, 2, 0.05), Vector3.UP * 0.05, 1.9, 0.0, 1.15, {}, {"spin": Vector3(0, 0.8, 0), "fout": 0.3})
	var xf := []
	var data := []
	for row in [[6, 0.75, 1.5, 0.0, 0.0], [6, 1.72, 1.32, 0.5, -0.42], [3, 2.45, 0.7, 0.0, -1.0]]:
		for i in int(row[0]):
			var a := TAU * (float(i) + float(row[3])) / float(row[0])
			var out := Vector3(sin(a), 0, cos(a))
			xf.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, float(row[4])) * Basis.from_scale(Vector3.ONE * 0.66), out * float(row[2]) + Vector3.UP * float(row[1])))
			data.append(Color(0.022 * float(data.size()), 0, 0, 0))
	P.many(r, G.hex(G.ICE), xf, data, 0.0, 0.85, {"pop": 0.12, "shrink": 0.15}, {"spin": Vector3(0, 0.5, 0)})
	P.card(r, P.glint(G.ICE), Vector3(0, 2.8, 0), 1.4, 0.36, 0.45, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.2, "life": 0.45}, {"priority": 3})
	P.sparks(r, Vector3.UP * 0.8, 0.28, G.ICE, 0.05, c.n(0, 6, 9), 5.0, Vector3.UP, 0.8, 0.6, 1.0)
	return true
