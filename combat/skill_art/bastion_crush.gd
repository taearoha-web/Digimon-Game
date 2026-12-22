extends RefCounted
## Defender Lv.70 "Bastion Crush" (stun): a tower for a hammer. Wind-up: a stone bastion with a
## banner on top hangs in the sky over the foe. Release: it drops on the foe, the ground
## breaks in a star of fire, slabs stand up round it, then the tower sinks away.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.5)
	var r := c.root(T.ground(aim), duration + 0.05, "Tower", T.ground(origin), duration)
	if r:
		T.pool(r, 1.9, T.LAPIS.ink, T.LAPIS.ink, 0.0, duration + 0.05, 0.5)
		T.show(r, T.bastion(), Vector3(0, 5.0, 0), 2.2, Vector3.ZERO, 0.0, duration + 0.02, {"yaw_cam": true, "travel": Vector3(0, 0.7, 0), "tw": Vector2(0, duration), "scale_curve": [0.0, 0.15, duration * 0.7, 1.0], "fout": 0.01, "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.25, duration, 0.0]}, T.BODY)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.3)
	var r := c.root(T.ground(center), 1.2, "Tower", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	T.trail(r, Vector3(0, 7.0, 0) - cam * 0.3, Vector3(0, 0.6, 0) - cam * 0.3, 2.2, T.FIRE.lo, T.GOLD.hi, 0.0, 0.05, 0.2)
	T.show(r, T.bastion(), Vector3(0, 3.4, 0) - cam * 0.35, 2.2, Vector3.ZERO, 0.0, 1.1, {"yaw_cam": true, "travel": Vector3(0, -3.45, 0), "tw": Vector2(0, 0.05), "ease": 1, "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.0, 0.07, 0.07, 0.16, -0.05, 0.26, 0.0], "scale_curve": [0.0, 1.0, 0.06, 1.1, 0.14, 0.96, 0.22, 1.0, 0.6, 1.0, 0.95, 0.02], "fout": 0.02}, T.BODY)
	T.printed(r, T.cracks("fire", T.FIRE), 3.4, 0.0, 1.0, 0.0, {"fout": 0.3})
	T.hit(c, r, Vector3(0, 0.7, 0) + cam * 0.6, 1.9, "fire", T.FIRE, T.IVORY, 0.03, "rock", 10)
	T.shock(r, Vector3.ZERO, 3.8, T.STONE, 0.02, 0.5, 1.0)
	T.upheaval(c, r, [[9, 1.75, 0.95]], 0.55)
	T.show(r, T.dizzy(), Vector3.UP * 2.6 + cam * 0.2, 0.85, Vector3(0.14, 0, 0), 0.16, 0.8, {"spin": Vector3(0, 7.0, 0)})
	return true


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # the blow is the hit
