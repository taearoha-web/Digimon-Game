extends RefCounted
## Warrior Lv.60 "Bone Crash": the jaws of the beast. Two rows of great ivory fangs snap up out of the
## ground round the warrior, the outer one at the edge of the skill, and the earth cracks between them.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.cracks(W.IVORY, 10, 8), Vector3.UP * 0.05, 3.4, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.15, "fout": 0.02})
		P.dust(r, Vector3.ZERO, 0.9, c.n(0, 4, 6), W.DUST, duration * 0.5, 0.4, 0.3)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.3)
	var r := W.root(c, origin, center, 1.2, "Jaws")
	if not r:
		return true
	var reach := float(skill.get("radius", 5.2))
	var rows := [[c.n(9, 14, 18), reach - 0.25, 2.1, 0.0], [c.n(0, 8, 10), reach * 0.5, 1.25, 0.07]]
	for row in rows:
		var n: int = row[0]
		var xf := []
		var data := []
		for i in n:
			var a := TAU * (float(i) + 0.5) / float(n)
			var big := float(row[2]) * (1.0 if i % 2 == 0 else 0.68)
			xf.append(Transform3D(Basis(Vector3.UP, a + PI) * Basis(Vector3.RIGHT, -0.28) * Basis.from_scale(Vector3.ONE * big), Vector3(sin(a), 0, cos(a)) * float(row[1])))
			data.append(Color(float(row[3]) + 0.04 * W.K.rand(float(i)), 0, 0, 0))
		P.things(r, W.fang(), xf, data, 0.0, 1.05, {"motion": 2, "hold": 0.55, "shadow": Color("c89a78"), "rim": 0.25})
	P.card(r, P.cracks(W.IVORY, 10, 8), Vector3.UP * 0.05, reach, 0.0, 1.0, {}, {"grow": 0.08, "from": 0.6, "fout": 0.4, "priority": -1})
	P.dust(r, Vector3.ZERO, reach * 0.75, c.n(0, 6, 9), W.DUST, 0.02, 0.6, 0.55, 2.0)
	if c.has(0):
		r.add(P.debris("w_bone", "rock", 16, 0.6, 2.4, 3.0, 6.0, W.ROCKS + [Color("f2ddae")], 0.3, 9), P.BITS, {"life": 0.8, "gravity": 15.0, "piece": 0.3, "floor_y": 0.05, "shrink": 0.75}, Vector3.ZERO, Vector3.ONE, Vector3.ZERO, 0.02, 0.9, {"fin": 0.01})
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	W.struck(parent, skill, at, W.GOLD, 0.8)
