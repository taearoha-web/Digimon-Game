extends RefCounted
## Archer Lv.90 "Phoenix Rain": the phoenix spreads over the field. The great bird hangs in the sky through the
## fall and beats its wings: burning arrows cover the whole ground and fires stand where they land.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.FIRE, "fire", 1.3, 3, 0.2)
		P.card(r, P.bird(N.FIRE, true), r.stage(0.0, -0.9, 3.2), 0.9, 0.0, duration + 0.02, {"face": 2}, {"grow": duration, "from": 0.2, "travel": Vector3(0, 0.6, 0), "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.85)
	var r := N.root(c, center, center, 1.75, "Rain")
	if not r:
		return true
	var land := impact_delay
	N.skyward(parent, skill, origin, center, N.FIRE, "fire", c.n(1, 3, 3))
	var reach := float(skill.get("radius", 8.5))
	P.card(r, P.bird(N.FIRE, true), -r.toward_camera() * 4.5 + Vector3(0, 3.3, 0), 2.1, 0.0, land + 0.55, {"face": 2}, {"scale_curve": [0.0, 0.3, 0.2, 1.1, 0.32, 1.0, land - 0.12, 1.06, land, 0.9, land + 0.14, 1.05], "fout": 0.3})
	var spots := P.strewn(c.n(9, 18, 28), reach * 0.94)
	var late := A.delays(spots.size(), 0.26)
	P.shower(r, N.planted("fire"), spots, late, Vector3(0.15, -1, 0.3), 2.1, 0.28, land - 0.06, 0.45, 9.0)
	P.fires(r, P.strewn(c.n(6, 12, 18), reach * 0.86, 2.0), A.delays(18, 0.24), 1.5, N.FIRE, land, 0.75)
	P.card(r, P.ring(N.FIRE, 0.035, 30, 0.1, 0.16, true, 0.35), Vector3.UP * 0.06, reach, land, 0.85, {}, {"grow": 0.12, "from": 0.4, "fout": 0.35, "priority": -1})
	N.plumage(r, -r.toward_camera() * 3.0 + Vector3(0, 3.6, 0), 3.0, N.FIRE, 0.2, c.n(0, 7, 12), false, 1.2)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	N.struck(parent, skill, at, N.FIRE, 1.0, 6)


## Its area's mark on the ground during the cast (SkillInk.telegraph).
static func ground(_skill: Dictionary) -> Mesh:
	return P.zone(N.FIRE, 28, true)
