extends RefCounted
## Warrior Lv.50 "Rage of Zecram": the buried arsenal answers. A crimson crescent tears round the warrior
## and a crown of great crimson swords bursts out of the ground along the edge of the blow, on fire.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.cracks(W.FIRE, 9, 4), Vector3.UP * 0.05, 2.6, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.15, "fout": 0.02})
		W.ready(c, r, duration, W.CRIMSON)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.2000000000000002)
	var r := W.root(c, origin, center, 1.1, "Arsenal")
	if not r:
		return true
	var reach := float(skill.get("radius", 4.8))
	P.card(r, P.crescent(W.CRIMSON, 1.0, -2.6, 3.5, 0.26, 0.8), Vector3(0, 0.8, 0), reach * 0.8, 0.0, 0.45, {"sweep": 0.13, "tail": 2.0}, {"fout": 0.1, "priority": 1})
	var n := c.n(6, 9, 12)
	var xf := []
	var data := []
	for i in n:
		var a := TAU * float(i) / float(n)
		var out := Vector3(sin(a), 0, cos(a))
		xf.append(Transform3D(Basis(Vector3.UP.cross(out), 0.16) * Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * (2.7 if i % 2 == 0 else 2.1)), out * (reach - 0.55) + Vector3.DOWN * 0.45))
		data.append(Color(0.05 * float(i) / float(n), 0, 0, 0))
	P.things(r, W.sword("crimson"), xf, data, 0.0, 1.0, {"motion": 2, "hold": 0.55, "glow": Color("ff9a50")})
	P.card(r, P.ring(W.CRIMSON, 0.03, 24, 0.09, 0.16, false), Vector3.UP * 0.06, reach, 0.0, 0.8, {}, {"grow": 0.1, "from": 0.5, "fout": 0.3})
	P.fires(r, P.circle(c.n(0, 8, 12), reach - 0.7, 0.0, PI / 12.0), A.delays(12, 0.1), 1.0, W.FIRE, 0.03, 0.7)
	P.card(r, P.cracks(W.FIRE, 9, 4), Vector3.UP * 0.05, reach * 0.8, 0.0, 0.9, {}, {"grow": 0.08, "from": 0.5, "fout": 0.35, "priority": -1})
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	W.struck(parent, skill, at, W.CRIMSON, 0.85)
