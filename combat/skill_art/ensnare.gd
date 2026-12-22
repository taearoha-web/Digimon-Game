extends RefCounted
## Archer Lv.20 "Ensnare": the hunter's trap closes. Thorned vines burst out of the ground in a ring at the
## edge of the trap and round every foe, curl over them and hold.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.LEAF, "leaf", 1.3, 3, 0.2)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 2)
	var r := N.root(c, center, center, 1.9, "Trap")
	if not r:
		return true
	var land := impact_delay
	N.skyward(parent, skill, origin, center, N.LEAF, "leaf", c.n(1, 3, 3))
	var reach := float(skill.get("radius", 6.0))
	P.shower(r, N.planted("leaf"), [Vector3.ZERO], [0.0], Vector3(0.1, -1, 0.3), 2.6, 0.22, land - 0.03, 0.9, 12.0)
	P.card(r, P.ring(N.LEAF, 0.045, 22, 0.13, 0.35, true, 0.35), Vector3.UP * 0.06, reach, 0.1, land + 1.0, {}, {"grow": land - 0.1, "from": 0.05, "fout": 0.35, "priority": -1})
	N.vines(r, P.circle(c.n(7, 12, 18), reach - 0.5, 0.0, 0.2), Vector3.ZERO, 1.7, land, 1.15, true)
	var held := []
	for foe in P.foes(r, parent, center, reach, c.n(2, 5, 7)):
		for spot in P.circle(3, 0.75, 0.0, (foe as Vector3).x):
			held.append(foe + spot)
	N.vines(r, held, r.to_local(center), 1.35, land, 1.1, true, true, 0.06)
	N.plumage(r, Vector3.UP * 0.4, 1.8, N.LEAF, land, c.n(0, 7, 12), true)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	N.struck(parent, skill, at, N.LEAF, 0.75)
