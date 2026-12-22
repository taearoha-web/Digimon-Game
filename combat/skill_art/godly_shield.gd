extends RefCounted
## Warrior Lv.90 "Godly Shield": the kings' wall. Four royal tower shields stand up round the warrior, the
## golden lion looks out over them and a ring of holy light closes at their feet.
const W := preload("res://combat/skill_art/_warrior_kit.gd")
const P := W.P
const A := W.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := W.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(W.HOLY, 0.06, 4, 0.3, 0.0, true, 0.3), Vector3.UP * 0.05, 2.4, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, PI / 4 / duration, 0)})
		P.gather(r, Vector3(0, 1.2, 0), 2.4, W.HOLY, 0.0, duration, c.n(4, 8, 12), 0.26)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.5)
	var r := W.root(c, origin, center, 1.4, "Wall")
	if not r:
		return true
	P.card(r, P.ring(W.HOLY, 0.06, 16, 0.18, 0.0, true, 0.45), Vector3.UP * 0.05, 2.5, 0.0, 1.3, {}, {"grow": 0.12, "from": 0.6, "fout": 0.35})
	var cam := r.toward_camera()
	var yaw := atan2(cam.x, cam.z)
	var xf := []
	var data := []
	for i in 4:
		var a := yaw + PI / 4 + PI / 2 * float(i)
		var front := i == 0 or i == 3
		var out := Vector3(sin(a), 0, cos(a))
		xf.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.12) * Basis.from_scale(Vector3.ONE * (1.35 if front else 2.0)), out * 1.75))
		data.append(Color(0.05 * float(i), 0, 0, 0))
	P.things(r, W.shield("royal"), xf, data, 0.0, 1.3, {"motion": 2, "hold": 0.85})
	P.card(r, W.lion(W.GOLD, W.FACE), r.stage(0.0, -1.2, 3.4), 1.15, 0.12, 0.95, {"face": 2, "pop": 0.14, "shrink": 0.18, "life": 0.95})
	P.card(r, P.coil(W.HOLY, 1.0, 1.0, 1.0, 0.08, 2), Vector3.UP * 0.1, Vector3(1.6, 2.4, 1.6), 0.08, 0.9, {"sweep": 0.4, "tail": 1.4}, {"spin": Vector3(0, 2.4, 0), "fout": 0.2})
	P.sparks(r, Vector3(0, 0.6, 0), 0.32, W.HOLY, 0.06, c.n(0, 7, 11), 6.0, Vector3.UP, 0.8, 0.6, 2.0)
	return true
