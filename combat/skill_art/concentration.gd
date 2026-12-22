extends RefCounted
## Warrior Lv.30 "Concentration": the mind sharpened like steel. A great golden sword rises behind the
## warrior, light runs up its edge to a star at the point, and tongues of will burn in a ring round him.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(W.GOLD, 0.07, 16, 0.24, 0.22), Vector3.UP * 0.05, 1.7, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 2.0, 0)})
		P.gather(r, Vector3(0, 1.2, 0), 2.0, W.GOLD, 0.0, duration, c.n(4, 8, 12), 0.24)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.2000000000000002)
	var r := W.root(c, origin, center, 1.1, "Edge")
	if not r:
		return true
	P.card(r, P.ring(W.GOLD, 0.07, 16, 0.24, 0.22, true, 0.35), Vector3.UP * 0.05, 1.7, 0.0, 1.0, {}, {"spin": Vector3(0, 1.2, 0), "fout": 0.3})
	var at := r.stage(0.0, -0.9, 0.0)
	P.thing(r, W.sword("gold"), at + Vector3.UP * -2.2, 3.4, Vector3(0, atan2(r.toward_camera().x, r.toward_camera().z), 0), 0.0, 0.95, {}, {"travel": Vector3.UP * 2.7, "tw": Vector2(0, 0.14), "ease": 2, "fout": 0.25})
	P.card(r, P.glint(W.GOLD), at + Vector3.UP * 3.9, 1.5, 0.14, 0.5, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.2, "life": 0.5}, {"priority": 3})
	P.fires(r, P.halo(r, c.n(4, 6, 8), 1.3), A.delays(10, 0.12), 0.8, W.HOLY, 0.02, 0.75, 0.8)
	P.sparks(r, Vector3(0, 0.6, 0), 0.3, W.GOLD, 0.05, c.n(0, 6, 9), 5.0, Vector3.UP, 0.5, 0.6, 1.0)
	return true
