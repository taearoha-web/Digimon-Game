extends RefCounted
## Warrior Lv.60 "Destroyer": one cleave that splits the field. A crimson greatsword taller than a house
## comes down over the foe, a rent runs through him and jagged rock stands up on either side.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.thing(r, W.sword("crimson"), Vector3(0, 1.3, -0.1), 3.4, Vector3(-0.5, 0, 0), 0.0, duration + 0.02, {}, {"grow": duration * 0.8, "from": 0.2, "fout": 0.01, "rot_curve": [0.0, 0.6, duration * 0.6, 0.0, duration, 0.25]})
		P.gather(r, Vector3(0, 3.0, 0), 1.8, W.CRIMSON, 0.0, duration, c.n(4, 7, 10), 0.26)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.3)
	var r := W.root(c, origin, center, 1.2, "Cleave")
	if not r:
		return true
	var d := maxf(1.6, A.flat(center - origin).length())
	var back := d - 3.0
	# The blade falls across the view, from high on the left down through the foe.
	P.thing(r, W.sword("crimson"), Vector3(2.7, 1.5, d - 0.35), 4.6, Vector3(0, 0, 1.95), 0.0, 0.62, {"glow": Color("ff9a50")}, {"rot_curve": [0.0, -1.5, 0.07, 0.06, 0.13, 0.0], "rot_axis": Vector3.BACK, "fout": 0.2, "fin": 0.005})
	P.card(r, P.crescent(W.CRIMSON, 1.0, -0.2, -2.1, 0.34, 0.7), Vector3(2.7, 1.5, d - 0.3), 4.5, 0.0, 0.36, {"sweep": 0.07, "tail": 3.4}, {"fout": 0.12, "priority": 1}, Vector3(-PI / 2, 0, 0))
	var xf := []
	var data := []
	for i in c.n(4, 7, 10):
		var side := -1.0 if i % 2 == 0 else 1.0
		var t := float(i) / 9.0
		xf.append(Transform3D(Basis(Vector3.BACK, -side * 0.5) * Basis(Vector3.UP, float(i)) * Basis.from_scale(Vector3(0.7, 1.0, 0.7) * (0.8 + 0.75 * t)), Vector3(side * (0.45 + 0.35 * t), -0.05, back + 1.6 + 2.6 * t)))
		data.append(Color(0.09 * t, 0, 0, 0))
	P.things(r, W.spike(), xf, data, 0.05, 1.0, {"motion": 2, "hold": 0.5, "rim": 0.2})
	W.smash(c, r, Vector3(0, 0, d), 2.7, W.FIRE, 0.05, 12)
	P.hit(r, Vector3(0, 1.1, d), 1.3, W.CRIMSON, 0.05, c.n(3, 8, 12))
	P.daze(r, Vector3(0, 2.2, d), W.GOLD, 0.2, 0.75, c.n(0, 3, 3))
	return true
