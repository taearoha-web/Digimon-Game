extends RefCounted
## Mage Lv.30 "Enchant Weapon": three elements sworn to one staff. Fire, ice and thunder circle the mage in their
## own true shapes, meet over his staff and flash into one star.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.ARCANE, 3, 1.6, false)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.35)
	var r := G.root(c, origin, center, 1.25, "Oath")
	if not r:
		return true
	P.card(r, G.rune(G.ARCANE, 3, 1, 0.05), Vector3.UP * 0.05, 1.8, 0.0, 1.1, {}, {"spin": Vector3(0, 1.2, 0), "fout": 0.3})
	var top := r.stage(0.0, -0.5, 3.0)
	var side := r.toward_camera().cross(Vector3.UP).normalized()
	var beats := {"grow": 0.12, "from": 0.2, "tw": Vector2(0.35, 0.62), "ease": 1, "fout": 0.08}
	P.card(r, P.flame(G.FIRE), top + side * 1.35 + Vector3.DOWN * 1.0, 1.3, 0.0, 0.62, {"face": 1, "lick": 0.16}, beats.merged({"travel": -side * 1.35 + Vector3.UP * 0.5}))
	P.thing(r, G.ice(), top - side * 1.35 + Vector3.DOWN * 1.0, 1.25, Vector3.ZERO, 0.05, 0.6, G.COLD, beats.merged({"travel": side * 1.35 + Vector3.UP * 0.5, "tw": Vector2(0.3, 0.57), "spin": Vector3(0, 2, 0)}))
	P.card(r, P.bolt(G.STORM, 0, 2), top + Vector3.DOWN * 0.6, Vector3(3.6, 2.2, 3.6), 0.1, 0.55, {"face": 1, "sweep": 0.05}, beats.merged({"travel": Vector3.DOWN * 0.3, "tw": Vector2(0.25, 0.52)}))
	P.card(r, P.hit_star(G.ARCANE, 9), top, 1.2, 0.6, 0.3, {"face": 2, "pop": 0.08, "shrink": 0.5, "life": 0.3, "roll": 0.8}, {"priority": 3})
	P.card(r, P.glint(G.HOLY), top, 1.9, 0.62, 0.42, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.0, "life": 0.42}, {"priority": 3})
	for q in [[G.FIRE, 0.0], [G.ICE, 2.1], [G.STORM, 4.2]]:
		P.sparks(r, top + Vector3(sin(q[1]), 0, cos(q[1])) * 0.2, 0.3, q[0], 0.62, c.n(0, 3, 5), 5.0)
	return true
