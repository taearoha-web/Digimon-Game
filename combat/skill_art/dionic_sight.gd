extends RefCounted
## Archer Lv.60 "Dionic Sight": the hawk god's eye opens. A great golden eye opens over the archer, looks, and
## the mark of its sight settles round his feet.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.reticle(N.GOLD), Vector3.UP * 0.06, 1.9, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.3, "fout": 0.02, "spin": Vector3(0, 0, 3.0)}, Vector3(-PI / 2, 0, 0))
		P.gather(r, Vector3(0, 2.4, 0), 2.0, N.GOLD, 0.0, duration, c.n(4, 8, 12), 0.24)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.4)
	var r := N.root(c, origin, center, 1.3, "Eye")
	if not r:
		return true
	P.card(r, P.reticle(N.GOLD), Vector3.UP * 0.06, 1.9, 0.0, 1.15, {}, {"fout": 0.3}, Vector3(-PI / 2, 0, 0))
	var at := r.stage(0.0, -0.9, 3.0)
	P.card(r, P.ring(N.GOLD, 0.05, 20, 0.3, 0.0, false, 0.0), at, 1.75, 0.08, 0.9, {"roll": 0.8}, {"grow": 0.16, "from": 0.4, "fout": 0.25}, Vector3(PI / 2 - 0.3, atan2(r.toward_camera().x, r.toward_camera().z), 0))
	P.card(r, P.eye(N.GOLD, N.WIND), at + r.toward_camera() * 0.3, Vector3(1.25, 1.25, 1.25), 0.0, 1.05, {"face": 2}, {"curves": {}, "scale_curve": [0.0, 0.3, 0.12, 1.15, 0.22, 1.0, 0.6, 1.04], "fout": 0.25, "priority": 1})
	P.card(r, P.glint(N.GOLD), at + r.toward_camera() * 0.6, 1.5, 0.12, 0.45, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.2, "life": 0.45}, {"priority": 3})
	return true
