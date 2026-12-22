extends RefCounted
## Warrior Lv.90 "Grand Cross": judgement in four directions. A cross of colossal holy blades is struck into the
## ground out to the edge of the skill, four great swords stand up at its ends and a cross of light opens.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, W.cross(W.HOLY), Vector3.UP * 0.06, 2.4, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, PI / 4 / duration, 0)}, Vector3(0, 0.0, 0))
		P.gather(r, Vector3(0, 1.4, 0), 2.8, W.HOLY, 0.0, duration, c.n(4, 9, 14), 0.3)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.5)
	var r := W.root(c, origin, center, 1.4, "Cross")
	if not r:
		return true
	var reach := float(skill.get("radius", 7.5))
	P.card(r, W.cross(W.HOLY), Vector3.UP * 0.07, reach, 0.0, 1.15, {"sweep": 0.09}, {"fout": 0.35}, Vector3(0, PI / 4, 0))
	P.card(r, P.ring(W.HOLY, 0.03, 32, 0.08, 0.0, true, 0.25), Vector3.UP * 0.06, reach, 0.04, 1.0, {}, {"grow": 0.12, "from": 0.4, "fout": 0.35, "priority": -1})
	var xf := []
	var data := []
	for i in 8:
		var a := TAU * float(i) / 8.0
		var big := i % 2 == 1
		if big or c.has(1):
			var out := Vector3(sin(a), 0, cos(a))
			var size := 3.4 if big else 1.8
			xf.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI) * Basis.from_scale(Vector3.ONE * size), out * (reach - 1.1) + Vector3.UP * size * 0.86))
			data.append(Color(0.08, 0, 0.8 if big else 0.6, 0))
	P.things(r, W.sword("holy"), xf, data, 0.0, 1.15, {}, {"travel": Vector3(0, 0, 0), "fin": 0.04, "fout": 0.3, "at": Vector3.ZERO})
	P.card(r, P.glint(W.HOLY), Vector3(0, 3.0, 0), Vector3(1.9, 2.6, 1.9), 0.0, 0.5, {"face": 2, "pop": 0.08, "shrink": 0.6, "life": 0.5}, {"priority": 3})
	P.shock(r, Vector3.ZERO, reach, W.GOLD, 0.02, 0.5, 0.03, 0, 0.1)
	P.sparks(r, Vector3.UP * 0.6, 0.42, W.HOLY, 0.02, c.n(0, 9, 14), 13.0)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	W.struck(parent, skill, at, W.HOLY, 1.0, 6)
