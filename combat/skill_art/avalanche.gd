extends RefCounted
## Archer Lv.15 "Avalanche": the sky lets go of the snow. A shower of frost arrows falls slantwise over the
## whole area and stands in the ground, snow rolling out where they land.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.FROST, "steel", 1.3, 3, 0.2)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.7)
	var r := N.root(c, center, center, 1.6, "Snowfall")
	if not r:
		return true
	var land := impact_delay
	N.skyward(parent, skill, origin, center, N.FROST, "steel", c.n(1, 3, 3))
	N.clouds(r, 4.5, 4.6, N.FROST, land + 0.35, c.n(3, 6, 9))
	var reach := float(skill.get("radius", 4.5))
	var spots := P.strewn(c.n(8, 14, 20), reach * 0.92)
	var late := A.delays(spots.size(), 0.2)
	P.shower(r, N.planted("steel"), spots, late, Vector3(0.25, -1, 0.35), 1.7, 0.3, land - 0.06, 0.55, 11.0)
	P.card(r, P.ring(N.FROST, 0.05, 18, 0.12, 0.0, true, 0.45), Vector3.UP * 0.06, reach, land, 0.75, {}, {"grow": 0.12, "from": 0.4, "fout": 0.3, "priority": -1})
	P.dust(r, Vector3.ZERO, reach * 0.55, c.n(5, 9, 14), N.FROST, land, 0.62, 0.65, 4.5)
	P.sparks(r, Vector3.UP * 0.3, 0.32, N.FROST, land, c.n(0, 8, 12), 9.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	N.struck(parent, skill, at, N.FROST, 0.8)
