extends RefCounted
## Archer Lv.70 "Hurricane": the archer is the still eye. A teal funnel climbs round him, two great crescents of
## wind sweep to the edge of the skill and leaves and arrows ride them round.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.coil(N.WIND, 0.8, 1.0, 1.4, 0.12), Vector3.UP * 0.05, Vector3(1.3, 1.8, 1.3), 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 9, 0)})
		P.gather(r, Vector3(0, 1.0, 0), 2.6, N.WIND, 0.0, duration, c.n(4, 8, 12), 0.26)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.3)
	var r := N.root(c, origin, center, 1.2, "Funnel")
	if not r:
		return true
	var reach := float(skill.get("radius", 7.0))
	P.card(r, P.crescent(N.WIND, 1.0, -2.6, 3.4, 0.2, 0.9), Vector3(0, 0.6, 0), reach, 0.0, 0.65, {"sweep": 0.18, "tail": 2.1}, {"fout": 0.16, "priority": 1})
	P.card(r, P.crescent(N.WIND, 1.0, 0.6, 6.0, 0.2, 0.9), Vector3(0, 1.1, 0), reach * 0.62, 0.06, 0.62, {"sweep": 0.18, "tail": 2.1}, {"fout": 0.16, "priority": 1})
	P.card(r, P.coil(N.WIND, 0.4, 1.0, 1.5, 0.12, 2), Vector3.UP * 0.05, Vector3(2.4, 3.4, 2.4), 0.0, 0.85, {"sweep": 0.2, "tail": 3.2}, {"spin": Vector3(0, 11, 0), "fout": 0.25})
	P.card(r, P.ring(N.WIND, 0.03, 26, 0.08, 0.2, true, 0.25), Vector3.UP * 0.06, reach, 0.03, 0.75, {}, {"grow": 0.16, "from": 0.3, "fout": 0.35, "spin": Vector3(0, 1.4, 0), "priority": -1})
	var xf := []
	var n := c.n(3, 6, 8)
	for i in n:
		var a := TAU * float(i) / float(n)
		var out := Vector3(sin(a), 0, cos(a))
		xf.append(Transform3D(Basis(Vector3.UP, a + PI / 2) * Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3.ONE * 2.1), out * (reach * (0.78 if i % 2 == 0 else 0.5)) + Vector3.UP * (0.8 + 0.5 * float(i % 3))))
	P.things(r, N.arrow("wind"), xf, [], 0.0, 0.75, {}, {"spin": Vector3(0, 8.0, 0), "fout": 0.2})
	N.plumage(r, Vector3.UP * 0.8, 3.2, N.LEAF, 0.02, c.n(0, 9, 14), true)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	N.struck(parent, skill, at, N.WIND, 0.9)
