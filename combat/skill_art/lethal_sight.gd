extends RefCounted
## Archer Lv.90 "Lethal Sight": one look, one arrow. A sight closes on the foe through the wind-up; the golden
## arrow goes through its very middle and the mark shatters in gold.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		N.draw(c, r, duration, N.GOLD, "gold", 1.7, 1, 0.16)
		var at := r.to_local(Vector3(aim.x, origin.y, aim.z)) + Vector3.UP * 1.1
		P.card(r, P.reticle(N.FIRE), at, 1.5, 0.0, duration + 0.02, {"face": 2, "roll": 5.0, "near": 0.8, "pop": 0.1, "life": 1.0}, {"scale_curve": [0.0, 1.9, duration, 1.0], "fout": 0.02, "priority": 3})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := N.root(c, origin, center, 0.6, "Loose")
	if not r:
		return true
	N.loose(c, r, N.GOLD, 1.6)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var made := N.shot(parent, skill, from, to, seconds, size, "gold", N.GOLD, 3.2, 0.9)
	return made[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.9, "Hit", at + Vector3.BACK)
	if not r:
		return
	P.card(r, P.reticle(N.FIRE), Vector3.ZERO, 1.5, 0.0, 0.5, {"face": 2, "near": 0.8, "turn": 0.4}, {"scale_curve": [0.0, 1.0, 0.08, 1.35, 0.5, 1.7], "fout": 0.32, "priority": 3})
	P.hit(r, Vector3.ZERO, 1.5, N.GOLD, 0.0, c.n(4, 9, 14))
	P.cut(r, Vector3.ZERO, 4.6, N.GOLD, 0.0, 0.03, 0.05, 0.3, 0.2)
	P.cut(r, Vector3.ZERO, 4.0, N.GOLD, PI / 2, 0.06, 0.05, 0.3, 0.2)
	N.plumage(r, Vector3.ZERO, 1.6, N.GOLD, 0.04, c.n(0, 6, 9))
