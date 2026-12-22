extends RefCounted
## Archer Lv.60 "Tempest": the storm answers the bow. Golden arrows and bolts of violet thunder come down
## together over the whole ground.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.STORM, "storm", 1.3, 3, 0.2)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.7)
	var r := N.root(c, center, center, 1.6, "Storm")
	if not r:
		return true
	var land := impact_delay
	N.skyward(parent, skill, origin, center, N.STORM, "storm", c.n(1, 3, 3))
	N.clouds(r, 7.0, 5.2, N.CLOUD, land + 0.45, c.n(4, 8, 12))
	var reach := float(skill.get("radius", 8.0))
	var spots := P.strewn(c.n(9, 18, 26), reach * 0.94)
	P.shower(r, N.planted("storm"), spots, A.delays(spots.size(), 0.28), Vector3(-0.2, -1, 0.3), 2.0, 0.28, land - 0.06, 0.5, 12.0)
	N.bolts(r, N.STORM, P.strewn(c.n(2, 4, 6), reach * 0.8, 3.0), land, 0.3, 7.0)
	P.card(r, P.ring(N.STORM, 0.035, 28, 0.08, 0.12, true, 0.3), Vector3.UP * 0.06, reach, land, 0.8, {}, {"grow": 0.12, "from": 0.4, "fout": 0.3, "priority": -1})
	P.sparks(r, Vector3.UP * 0.4, 0.4, N.STORM, land, c.n(0, 8, 12), 13.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	N.struck(parent, skill, at, N.STORM, 0.9)


## Its area's mark on the ground during the cast (SkillInk.telegraph).
static func ground(_skill: Dictionary) -> Mesh:
	return P.zone(N.STORM, 28, true)
