extends RefCounted
## Warrior Lv.90 "Divine Piercing": the peacock of swords. Eight holy blades fan out behind the warrior and
## fly together, one to each foe, every wound a star of holy gold.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		var n := c.n(5, 7, 9)
		var cam := r.toward_camera()
		var yaw := atan2(cam.x, cam.z)
		var xf := []
		var data := []
		for i in n:
			var a := lerpf(-1.25, 1.25, float(i) / float(n - 1))
			var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, -a) * Basis.from_scale(Vector3.ONE * (2.0 - 0.25 * absf(a)))
			xf.append(Transform3D(basis, -cam * 0.55 + Vector3.UP * 1.15 + basis.y * 0.3))
			data.append(Color(0, 0, 0, 0))
		P.things(r, W.sword("holy"), xf, data, 0.0, duration + 0.02, {}, {"fin": duration * 0.5, "fout": 0.02})
		P.card(r, P.ring(W.HOLY, 0.05, 8, 0.3, 0.0, true, 0.35), Vector3.UP * 0.05, 2.0, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.0)
	var r := W.root(c, origin, center, 0.9, "Volley")
	if not r:
		return true
	P.card(r, P.ring(W.HOLY, 0.05, 8, 0.3, 0.0, true, 0.35), Vector3.UP * 0.05, 2.0, 0.0, 0.7, {}, {"spin": Vector3(0, 1.5, 0), "fout": 0.3})
	P.card(r, P.glint(W.HOLY), W.hand(c, r) + Vector3(0, 0.2, 0.5), 1.6, 0.0, 0.35, {"face": 2, "pop": 0.06, "shrink": 0.6, "life": 0.35, "roll": 1.5}, {"priority": 3})
	P.sparks(r, Vector3(0, 1.4, 0.4), 0.34, W.HOLY, 0.0, c.n(0, 6, 9), 9.0, Vector3(0, 0, 1), 0.6)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var c := A.cast(parent, skill, from, seconds + 0.5, null, false)
	return P.fly(c, W.sword("holy"), from, to, seconds, 1.9 * size, {}, W.HOLY, 0.5)[0]


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	W.struck(parent, skill, at, W.HOLY, 1.1, 7)
