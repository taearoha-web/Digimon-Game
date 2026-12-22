extends RefCounted
## Priest Lv.1 "Holy Bolt": a cross with its halo. Wind-up: the class's seal under the feet,
## the haloed cross forms over the raised hand. Release: it flies at the foe on a gold
## streak; the hit stamps a great cross of gold over the foe, a ring runs out on the ground.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.15)
	if r:
		T.face(r, T.halo_cross(), r.to_local(c.hand()) + Vector3.UP * 0.55, 0.42, 0.0, duration + 0.04, {"pop": duration * 0.7, "out": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.4)
	var r := c.toward(origin, center, 0.35, "Loose")
	if r:
		T.glint(r, r.to_local(c.hand()) + Vector3.UP * 0.4, 0.7, T.GOLD)
		T.shock(r, Vector3.ZERO, 1.5, T.GOLD, 0.0, 0.35)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	var c := T.cast(parent, skill, from, seconds + 0.5, null, false)
	return T.fly(c, from, to, seconds, T.halo_cross(), 0.45, [T.GOLD.edge, T.GOLD.hi], 0.62, {"yaw_cam": true, "face": true})


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.75, "Hit", at + Vector3.BACK)
	if not r:
		return
	T.hit(c, r, Vector3.ZERO, 1.15, "gold", T.GOLD, T.IVORY, 0.0, "spark", 9)
	T.face(r, T.halo_cross(), Vector3.UP * 0.25 + r.toward_camera() * 0.7, 0.95, 0.04, 0.55, {"priority": 2, "pop": 0.08})
	T.shock(r, Vector3.UP * -at.y, 2.0, T.GOLD, 0.02, 0.45)
