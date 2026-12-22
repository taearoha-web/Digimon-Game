extends RefCounted
## Warrior Lv.90 "Sword of Justice": the verdict. A holy sword the height of a tower hangs over the foe
## through the wind-up, drops and stands in the ground; a cross of light flares and the seal splits.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		var at := r.to_local(Vector3(aim.x, origin.y, aim.z))
		P.card(r, P.ring(W.HOLY, 0.05, 8, 0.3, 0.0, true, 0.3), at + Vector3.UP * 0.05, 2.3, 0.0, duration + 0.02, {}, {"grow": duration * 0.8, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 1.4, 0)})
		W.plunge(r, "holy", at, 5.4, duration, 0.02, Vector3.ZERO, duration, 1.8)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.5)
	var r := W.root(c, origin, center, 1.4, "Verdict")
	if not r:
		return true
	var at := Vector3(0, 0, A.flat(center - origin).length())
	W.plunge(r, "holy", at, 5.4, 0.0, 1.05, Vector3.ZERO, 0.001, 0.0)
	P.card(r, P.ring(W.HOLY, 0.05, 8, 0.3, 0.0, true, 0.4), at + Vector3.UP * 0.05, 2.3, 0.0, 1.2, {}, {"spin": Vector3(0, 0.6, 0), "fout": 0.35})
	P.shock(r, at, 3.4, W.HOLY, 0.0, 0.5, 0.05, 16, 0.16, 0.0)
	P.card(r, P.glint(W.HOLY), at + Vector3(0, 3.0, 0) + r.toward_camera() * 0.5, Vector3(1.8, 2.4, 1.8), 0.0, 0.42, {"face": 2, "pop": 0.07, "shrink": 0.6, "life": 0.42}, {"priority": 3})
	W.smash(c, r, at, 2.8, W.HOLY, 0.0, 14)
	P.sparks(r, at + Vector3.UP * 0.8, 0.42, W.HOLY, 0.0, c.n(3, 8, 12), 9.0)
	P.daze(r, at + Vector3.UP * 2.2, W.HOLY, 0.2, 0.8, c.n(0, 3, 3))
	return true
