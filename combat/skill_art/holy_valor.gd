extends RefCounted
## Warrior Lv.40 "Holy Valor": the knight's vow. A crimson lion shield stands up behind the warrior in a
## turning sun of gold, then sinks into him as the seal at his feet closes.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(W.HOLY, 0.05, 8, 0.3, 0.0), Vector3.UP * 0.05, 1.8, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02})
		P.gather(r, Vector3(0, 1.4, 0), 2.0, W.HOLY, 0.0, duration, c.n(4, 8, 12), 0.24)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.3)
	var r := W.root(c, origin, center, 1.2, "Vow")
	if not r:
		return true
	P.card(r, P.ring(W.HOLY, 0.05, 8, 0.3, 0.0, true, 0.4), Vector3.UP * 0.05, 1.8, 0.0, 1.1, {}, {"spin": Vector3(0, 0.5, 0), "fout": 0.3})
	var at := r.stage(0.0, -0.8, 3.1)
	var yaw := atan2(r.toward_camera().x, r.toward_camera().z)
	P.card(r, P.ring(W.GOLD, 0.1, 18, 0.34, 0.0, true, 0.6), at, 1.55, 0.0, 0.95, {}, {"grow": 0.16, "from": 0.2, "spin": Vector3(0, 0.9, 0), "fout": 0.2}, Vector3(PI / 2 - 0.3, yaw, 0))
	P.thing(r, W.shield(), at + Vector3.DOWN * 0.85, 1.75, Vector3(-0.3, yaw, 0), 0.02, 0.92, {}, {"grow": 0.16, "from": 0.2, "scale_curve": [0.0, 1.0, 0.16, 1.15, 0.26, 1.0], "travel": Vector3(0, -1.0, 0), "tw": Vector2(0.55, 0.9), "ease": 1, "priority": 1, "fout": 0.15})
	P.card(r, P.glint(W.HOLY), at + Vector3(0, 0.55, 0) + r.toward_camera() * 0.3, 1.1, 0.14, 0.45, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.5, "life": 0.45}, {"priority": 3})
	P.sparks(r, Vector3(0, 0.5, 0), 0.32, W.HOLY, 0.75, c.n(0, 7, 11), 5.0, Vector3.UP, 0.7, 0.5, 2.0)
	return true
