extends RefCounted
## Warrior Lv.15 "Roar": the lion king roars. A golden lion's head bursts out over the warrior and
## three rings of jagged sound run to the true edge of the skill, dazing whoever they meet.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, W.lion(W.CRIMSON), r.stage(0.0, -0.9, 3.1), 0.75, 0.0, duration + 0.02, {"face": 2}, {"grow": duration, "from": 0.2, "fout": 0.02})
		P.gather(r, Vector3(0, 1.6, 0), 2.2, W.GOLD, 0.0, duration, c.n(5, 9, 14), 0.26)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.1)
	var r := W.root(c, origin, center, 1.0, "Roar")
	if not r:
		return true
	var reach := float(skill.get("radius", 6.0))
	P.card(r, W.lion(W.CRIMSON), r.stage(0.0, -0.9, 3.5), 1.35, 0.0, 0.8, {"face": 2, "pop": 0.12, "life": 0.8, "shrink": 0.2}, {"scale_curve": [0.0, 1.0, 0.16, 1.12, 0.24, 1.0, 0.32, 1.1, 0.42, 1.0], "priority": 1})
	for k in c.n(1, 2, 3):
		P.card(r, P.ring([W.GOLD, W.CRIMSON, W.GOLD][k], 0.035, 26, 0.12, 0.14, false), Vector3(0, 0.1 + 0.02 * float(k), 0), reach * (1.0 - 0.2 * float(k)), 0.09 * float(k), 0.5, {}, {"grow": 0.3, "from": 0.2, "fout": 0.2})
	P.dust(r, Vector3.ZERO, 1.3, c.n(0, 7, 10), W.DUST, 0.0, 0.5, 0.55, 8.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 1.0, "Daze", at + Vector3.BACK)
	if r:
		P.card(r, P.hit_star(W.GOLD, 7), Vector3.ZERO, 0.6, 0.04, 0.22, {"face": 2, "pop": 0.06, "shrink": 0.5, "life": 0.22})
		if c.has(1):
			P.daze(r, Vector3(0, 1.0, 0), W.GOLD, 0.1, 0.7, 2)
