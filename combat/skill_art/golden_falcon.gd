extends RefCounted
## Archer Lv.40 "Golden Falcon": the falcon of the sun answers. A golden falcon stoops out of a turning sun
## over the archer, and a gate of gold opens where it takes its place.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(N.GOLD, 0.08, 16, 0.3, 0.0, true, 0.4), r.stage(0.0, -0.9, 3.0), 1.1, 0.0, duration + 0.02, {"roll": 2.0}, {"grow": duration, "from": 0.2, "fout": 0.02}, Vector3(PI / 2 - 0.3, atan2(r.toward_camera().x, r.toward_camera().z), 0))
		P.gather(r, Vector3(0, 2.4, 0), 2.2, N.GOLD, 0.0, duration, c.n(4, 8, 12), 0.26)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.4)
	var r := N.root(c, origin, center, 1.3, "Sun")
	if not r:
		return true
	var at := r.stage(0.0, -0.9, 3.0)
	var yaw := atan2(r.toward_camera().x, r.toward_camera().z)
	P.card(r, P.ring(N.GOLD, 0.08, 16, 0.3, 0.0, true, 0.5), at, 2.1, 0.0, 0.95, {"roll": 1.6}, {"grow": 0.12, "from": 0.6, "fout": 0.25}, Vector3(PI / 2 - 0.3, yaw, 0))
	P.card(r, P.bird(N.GOLD), at + r.toward_camera() * 0.4, 1.4, 0.0, 1.0, {"face": 2}, {"scale_curve": [0.0, 0.3, 0.14, 1.2, 0.24, 1.0, 0.45, 0.94, 0.65, 1.04], "fout": 0.25, "priority": 1})
	N.plumage(r, at, 1.4, N.GOLD, 0.1, c.n(0, 6, 10), false, 1.0)
	P.gates(c, 0.9, func(g: P.K, _k: int) -> void:
		P.card(g, P.ring(N.GOLD, 0.07, 12, 0.24, 0.0, true, 0.5), Vector3.UP * 0.06, 1.7, 0.0, 0.8, {}, {"grow": 0.15, "from": 0.2, "fout": 0.3})
		P.card(g, P.coil(N.GOLD, 1.0, 0.7, 1.2, 0.12, 2), Vector3.UP * 0.05, Vector3(1.0, 2.2, 1.0), 0.0, 0.7, {"sweep": 0.25, "tail": 1.6}, {"spin": Vector3(0, 6, 0), "fout": 0.2})
		P.sparks(g, Vector3.UP * 0.6, 0.34, N.GOLD, 0.0, c.n(0, 5, 8), 7.0))
	return true
