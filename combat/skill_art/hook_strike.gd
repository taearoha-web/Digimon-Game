extends RefCounted
## Lancer Lv.60 "Hook Strike" (stun): the great bill. Wind-up: a hook as long as the lancer is
## raised over the shoulder. Release: it sweeps across the front in one flat arc, its path
## a crescent of wind, a chain runs taut from it, and the foe is left seeing stars.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.draw_back(c, aim, duration, T.steel(), 0.1, T.TEAL, 1.5)
	var r := c.toward(T.ground(origin), T.ground(aim), duration + 0.05, "Raise", duration)
	T.show(r, T.hook(), Vector3(0, 1.2, 0), 0.8, Vector3(0, 1.1, 0), 0.0, duration + 0.02, {"rot_axis": Vector3.UP, "rot_curve": [0.0, 0.0, duration, 0.9], "scale_curve": [0.0, 0.2, duration * 0.6, 1.0], "fout": 0.01})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.15)
	var r := c.toward(T.ground(origin), T.ground(center), 1.05, "Hook")
	if not r:
		return true
	var far := maxf(T.ground(center).distance_to(T.ground(origin)), 1.5)
	# One flat sweep across the front, the bill's belly passing through the foe.
	var size := maxf(far / 3.4, 0.8)
	T.show(r, T.hook(), Vector3(0, 1.0, 0), size, Vector3.ZERO, 0.0, 0.55, {"rot_axis": Vector3.UP, "rot_curve": [0.0, 1.5, 0.12, 0.05, 0.36, 0.0, 0.55, -0.25], "scale_curve": [0.0, 1.0, 0.4, 1.0, 0.55, 0.7], "fout": 0.14, "priority": 1})
	T.show(r, _arc(), Vector3(0, 0.95, 0), size * 4.1, Vector3.ZERO, 0.02, 0.42, {"rot_axis": Vector3.UP, "rot_curve": [0.0, 0.5, 0.11, 0.0], "scale_curve": [0.0, 0.9, 0.08, 1.0], "to": Vector3(1.05, 1.0, 1.05), "fout": 0.2})
	var links := []
	for k in 9:
		links.append(Transform3D(Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.UP, PI / 2 * float(k % 2)) * Basis.from_scale(Vector3.ONE * 0.55), Vector3(0, 1.1, 0.4 + (far - 0.6) * float(k) / 9.0)))
	var fx := T.bits(c, r)
	fx.copies(K.mesh("link"), links, [], 0.6, {"tint": Color("e6eefc"), "ember": Color.WHITE, "motion": 0}, "chain")
	fx.wave("rock", Vector3(0, 0, far), 2.0, 8, T.STONE, 0.06, 0.5, 0.32, 0.7)
	fx.flush()
	T.hit(c, r, Vector3(0, 1.0, far), 1.5, "teal", T.TEAL, T.IVORY, 0.03, "spark", 12)
	T.shock(r, Vector3(0, 0, far), 2.6, T.TEAL, 0.05, 0.42)
	T.show(r, T.dizzy(), Vector3(0, 2.2, far), 0.65, Vector3(0.14, 0, 0), 0.12, 0.9, {"spin": Vector3(0, 7.0, 0)})
	return true


## The path of the bill: a flat crescent of radius 1 from the right hand to the front.
static func _arc() -> Mesh:
	return T.keep("ln_hook_arc", func():
		var b := T._new(1.0)
		b.xf = Transform3D(T.LAY, Vector3.ZERO)
		var shape := PackedVector2Array()
		for i in 17:
			var a := lerpf(0.35, 1.72, float(i) / 16.0)
			shape.append(Vector2(-cos(a), sin(a)))
		for i in range(15, 0, -1):
			var f := float(i) / 16.0
			var a := lerpf(0.35, 1.72, f)
			shape.append(Vector2(-cos(a), sin(a)) * (1.0 - 0.36 * sin(pow(f, 0.8) * PI)))
		T.sticker(b, shape, T.TEAL, 0.022, 0.018, 0.01, true)
		return b.commit())


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 0.9, "teal", T.TEAL, T.IVORY, "spark", false)
