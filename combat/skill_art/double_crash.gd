extends RefCounted
## Warrior Lv.80 "Double Crash": the two kings' swords. A golden and a crimson greatsword fall from the sky
## crossed on either side of the warrior; the ground splits and a ring of rock stands up where they rule.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		W.plunge(r, "gold", Vector3(-1.7, 0, 0.2), 4.4, duration, 0.02, Vector3(0, 0, 0.32), 0.14, 9.0)
		W.plunge(r, "crimson", Vector3(1.7, 0, 0.2), 4.4, duration, 0.02, Vector3(0, 0, -0.32), 0.14, 9.0)
		P.card(r, P.ring(W.GOLD, 0.05, 20, 0.12, 0.16), Vector3.UP * 0.05, 2.6, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.4000000000000001)
	var r := W.root(c, origin, center, 1.3, "Kings")
	if not r:
		return true
	var reach := float(skill.get("radius", 5.5))
	W.plunge(r, "gold", Vector3(-1.7, 0, 0.2), 4.4, 0.0, 0.95, Vector3(0, 0, 0.32), 0.001, 0.0)
	W.plunge(r, "crimson", Vector3(1.7, 0, 0.2), 4.4, 0.0, 0.95, Vector3(0, 0, -0.32), 0.001, 0.0)
	W.smash(c, r, Vector3.ZERO, reach, W.FIRE, 0.0, 18)
	P.shock(r, Vector3.ZERO, reach, W.GOLD, 0.0, 0.5, 0.045, 24, 0.1, 0.14)
	P.shock(r, Vector3.ZERO, reach * 0.75, W.CRIMSON, 0.14, 0.5, 0.045, 24, 0.1, 0.14)
	var xf := []
	var data := []
	var n := c.n(7, 11, 16)
	for i in n:
		var a := TAU * (float(i) + 0.4 * W.K.rand(float(i))) / float(n)
		var out := Vector3(sin(a), 0, cos(a))
		var tall := 1.0 + 0.9 * W.K.rand(float(i) * 2.3)
		xf.append(Transform3D(Basis(Vector3.UP.cross(out), 0.12) * Basis(Vector3.UP, a) * Basis.from_scale(Vector3(1.0, 1.0, 1.0) * tall), out * (reach - 0.4) + Vector3.DOWN * 0.05))
		data.append(Color(0.06 + 0.05 * W.K.rand(float(i)), 0, 0, 0))
	P.things(r, W.spike(1), xf, data, 0.0, 1.2, {"motion": 2, "hold": 0.6, "rim": 0.2})
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	W.struck(parent, skill, at, W.GOLD, 1.0, 6)
