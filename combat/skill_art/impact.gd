extends RefCounted
## Warrior Lv.5 "Impact": the shield of the lion. A great crimson shield rushes out of the guard and
## slams into the foe, a ring bursts off its face and stun stars spin over his head.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.thing(r, W.shield(), Vector3(0, 0.35, 0.55), 1.25, Vector3.ZERO, 0.0, duration + 0.02, {}, {"grow": duration * 0.8, "from": 0.2, "fout": 0.03, "travel": Vector3(0, 0, -0.25)})
		P.gather(r, Vector3(0, 1.0, 0.6), 1.5, W.GOLD, 0.0, duration, c.n(4, 7, 10), 0.2)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.1)
	var r := W.root(c, origin, center, 1.0, "Bash")
	if not r:
		return true
	var d := maxf(1.4, A.flat(center - origin).length())
	P.thing(r, W.shield(), Vector3(0, 0.05, 0.6), 2.0, Vector3.ZERO, 0.0, 0.42, {}, {"travel": Vector3(0, 0, d - 1.1), "tw": Vector2(0, 0.05), "from": 0.6, "grow": 0.05, "rot_curve": [0.05, 0.0, 0.1, 0.22, 0.2, 0.0], "fout": 0.14})
	P.card(r, P.ring(W.GOLD, 0.16, 12, 0.22, 0.0, false), Vector3(0, 1.0, d - 0.35), 1.7, 0.03, 0.3, {}, {"grow": 0.16, "from": 0.2, "fout": 0.14, "priority": 1}, Vector3(PI / 2, 0, 0))
	P.hit(r, Vector3(0, 1.05, d - 0.1), 1.05, W.GOLD, 0.03, c.n(3, 6, 9), Vector3(0, 0.3, 1), 0.8)
	P.dust(r, Vector3(0, 0, d - 0.3), 0.5, c.n(0, 4, 6), W.DUST, 0.03, 0.4)
	P.daze(r, Vector3(0, 2.1, d), W.GOLD, 0.12, 0.8, c.n(2, 3, 3))
	return true
