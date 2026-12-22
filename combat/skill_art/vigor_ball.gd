extends RefCounted
## Priest Lv.40 "Vigor Ball": five white doves. Wind-up: they light in an arc over the priest,
## wings up. Release: each flies at its foe on a ribbon of blue; feathers burst at the hit.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.35)
	if r:
		T.face(r, T.doves(5, 0.44), Vector3.UP * 1.5 - r.toward_camera() * 0.35, 1.35, 0.0, duration + 0.05, {"pop": duration * 0.8, "out": 0.02, "priority": -1})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.8)
	var r := c.toward(origin, center, 0.7, "Loose")
	if r:
		T.glint(r, r.to_local(c.hand()), 0.9, T.PEARL)
		T.shock(r, Vector3.ZERO, 2.1, T.LAPIS, 0.0, 0.4)
		var fx := T.bits(c, r)
		fx.burst("feather", Vector3.UP * 1.4, 8, T.PEARL, 0.0, 4.5, 0.65, 0.34, Vector3.UP, 1.0, 2.5)
		fx.flush()
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	var c := T.cast(parent, skill, from, seconds + 0.5, null, false)
	return T.fly(c, from, to, seconds, T.doves(1), 0.62, [T.LAPIS.lo, T.PEARL.hi], 0.55, {"face": true, "yaw_cam": true, "bob": 0.12}, 0.28)


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.8, "Hit", at + Vector3.BACK)
	if not r:
		return
	T.hit(c, r, Vector3.ZERO, 1.05, "lapis", T.LAPIS, T.IVORY, 0.0, "feather", 7)
	T.shock(r, Vector3.UP * -at.y, 1.7, T.GOLD, 0.02, 0.4)
