extends RefCounted
## Warrior Lv.96 "Triumph of Valhalla": the hall of heroes hails its champion. Six painted round shields of the
## einherjar heave up round the warrior, a great horned war-helm shines over him, sparks of glory flying.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(W.GOLD, 0.06, 12, 0.2, 0.0, true, 0.3), Vector3.UP * 0.05, 2.9, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 1.0, 0)})
		P.gather(r, Vector3(0, 1.4, 0), 2.6, W.GOLD, 0.0, duration, c.n(4, 9, 14), 0.28)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.8)
	var r := W.root(c, origin, center, 1.7, "Hall")
	if not r:
		return true
	P.card(r, P.ring(W.GOLD, 0.06, 12, 0.2, 0.0, true, 0.45), Vector3.UP * 0.05, 2.9, 0.0, 1.6, {}, {"spin": Vector3(0, 0.6, 0), "fout": 0.35})
	var cam := r.toward_camera()
	var yaw := atan2(cam.x, cam.z)
	for k in 2:
		var xf := []
		var data := []
		for i in 3:
			var a := yaw + PI / 6 + TAU * (float(i * 2 + k)) / 6.0
			var out := Vector3(sin(a), 0, cos(a))
			var size := 0.72 if out.dot(cam) > 0.3 else 1.0
			xf.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.18) * Basis.from_scale(Vector3.ONE * size), out * 2.3 + Vector3.UP * size * 0.95))
			data.append(Color(0.04 * float(i * 2 + k), 0, 0, 0))
		P.things(r, W.round_shield(k), xf, data, 0.0, 1.5, {"motion": 2, "hold": 1.0})
	P.thing(r, W.helm(), r.stage(0.0, -0.9, 3.0), 1.9, Vector3(-0.15, yaw, 0), 0.06, 1.4, {}, {"grow": 0.2, "from": 0.2, "scale_curve": [0.0, 1.0, 0.2, 1.16, 0.3, 1.0], "fout": 0.25})
	P.card(r, P.glint(W.GOLD), r.stage(0.0, -0.2, 3.4), 1.7, 0.2, 0.5, {"face": 2, "pop": 0.1, "shrink": 0.6, "roll": 1.2, "life": 0.5}, {"priority": 3})
	P.sparks(r, Vector3(0, 1.0, 0), 0.4, W.GOLD, 0.05, c.n(3, 9, 14), 8.0, Vector3.UP, 0.8, 0.8, 6.0)
	return true
