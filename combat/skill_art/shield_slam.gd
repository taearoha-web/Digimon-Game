extends RefCounted
## Defender Lv.10 "Shield Slam" (stun): the clap. Wind-up: two shields stand up on either side of
## the foe and draw apart. Release: they clap together on it like cymbals: rings of sound,
## a gold burst, stars turning over its head.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.2)
	var r := c.root(T.ground(aim), duration + 0.05, "Apart", T.ground(origin), duration)
	if r:
		var right := -r.toward_camera().cross(Vector3.UP)
		for side: float in [-1.0, 1.0]:
			T.show(r, T.shield("crimson", T.CRIMSON) if side < 0.0 else T.shield("cross"), right * side * 1.0 + Vector3.UP * 1.1, 0.8, Vector3(0, A.S.face_camera(r) + side * -0.55, side * -0.12), 0.0, duration + 0.02, {"travel": right * side * 0.8, "tw": Vector2(0, duration), "ease": 2, "scale_curve": [0.0, 0.2, duration * 0.5, 1.0], "fout": 0.01})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.1)
	var r := c.root(T.ground(center), 1.0, "Clap", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var right := -cam.cross(Vector3.UP)
	for side: float in [-1.0, 1.0]:
		T.show(r, T.shield("crimson", T.CRIMSON) if side < 0.0 else T.shield("cross"), right * side * 0.62 + Vector3.UP * 1.1 + cam * 0.55, 0.95, Vector3(0, A.S.face_camera(r) + side * -0.7, 0), 0.0, 0.6, {"travel": right * side * 0.85, "tw": Vector2(0.1, 0.5), "ease": 2, "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.0, 0.1, 0.0, 0.5, side * -0.3], "scale_curve": [0.0, 1.0, 0.05, 1.18, 0.12, 1.0, 0.44, 1.0, 0.6, 0.2], "fout": 0.06, "priority": 1})
	T.hit(c, r, Vector3(0, 1.3, 0) - cam * 0.2, 2.0, "gold", T.GOLD, T.IVORY, 0.0, "star", 9)
	T.shock(r, Vector3.UP * 1.2, 2.2, T.GOLD, 0.02, 0.4, 0.5, 0.0, Vector3(-0.3, A.S.face_camera(r), 0))
	T.shock(r, Vector3.ZERO, 2.4, T.GOLD, 0.0, 0.42, 1.0)
	T.show(r, T.dizzy(), Vector3.UP * 2.3, 0.62, Vector3(0.14, 0, 0), 0.12, 0.85, {"spin": Vector3(0, 7.0, 0)})
	return true


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # the blow is the hit
