extends RefCounted
## Priest Lv.100 "Last Judgement" (12 m round the aim, stun): the sword of heaven. Wind-up: the
## gate of heaven opens in the sky behind the field and the judgement seal is written over
## the whole circle. Release: one colossal sword falls through it into the middle of the
## field, swords of the host plant themselves round it, two rings of gold and blue roll out
## to the rim; stars of the stun turn over the foes, feathers fall.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


const FALL := 0.16
const TALL := 2.1


static func _radius(skill: Dictionary) -> float:
	return clampf(float(skill.get("radius", 12.0)), 4.0, 14.0)


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 2.0)
	var rad := _radius(skill)
	var spot := T.ground(aim)
	var r := c.root(spot, duration + 0.05, "Heavens", spot, duration)
	if not r:
		return true
	var cam := r.toward_camera()
	T.printed(r, T.grand_seal(), rad, 0.0, duration + 0.04, 0.5, {"scale_curve": [0.0, 0.05, duration * 0.8, 1.0], "fout": 0.02}, Vector3.ZERO, T.upright(r))
	T.pool(r, rad, T.GOLD.lo, T.GOLD.hi, 0.0, duration + 0.05, 0.4)
	T.show(r, T.gate(), -cam * 5.0 + Vector3.UP * 1.2, 1.7, Vector3.ZERO, 0.0, duration + 0.04, {"yaw_cam": true, "scale_curve": [0.0, 0.1, duration * 0.5, 1.08, duration * 0.7, 1.0], "fout": 0.02, "priority": -1})
	var back := -cam * 1.7
	var fall := minf(FALL, duration * 0.3)
	T.show(r, T.sword(), back + Vector3.UP * 11.0, TALL, Vector3.ZERO, duration - fall, fall + 0.04, {"yaw_cam": true, "travel": Vector3.UP * -12.0, "tw": Vector2(0, fall), "ease": 1, "scale_curve": [0.0, 1.0], "fout": 0.01})
	T.trail(r, back + Vector3.UP * 11.0, back, 2.6, T.GOLD.lo, T.IVORY.hi, duration - fall, fall, 0.05)
	var fx := T.bits(c, r)
	fx.gather_in("star", back + Vector3.UP * 4.0, 4.0, 14, T.GOLD, duration * 0.2, duration * 0.7, 0.5)
	fx.flush()
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.7)
	var rad := _radius(skill)
	var r := c.root(T.ground(center), 1.6, "Judgement", T.ground(center))
	if not r:
		return true
	var cam := r.toward_camera()
	var back := -cam * 1.7
	T.show(r, T.gate(), -cam * 5.0 + Vector3.UP * 1.2, 1.7, Vector3.ZERO, 0.0, 0.22, {"yaw_cam": true, "scale_curve": [0.0, 1.0, 0.05, 1.1, 0.22, 0.05], "priority": -1})
	T.show(r, T.sword(), back - Vector3.UP * 1.0, TALL, Vector3.ZERO, 0.0, 1.45, {"yaw_cam": true, "scale_curve": [0.0, 1.0, 0.05, 1.08, 0.14, 1.0, 1.2, 1.0, 1.45, 0.1], "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.0, 0.05, 0.05, 0.11, -0.04, 0.2, 0.0]})
	T.printed(r, T.grand_seal(), rad, 0.0, 1.45, 0.12, {"scale_curve": [0.0, 1.0], "fout": 0.5}, Vector3.ZERO, T.upright(r))
	T.pool(r, rad, T.GOLD.lo, T.GOLD.hi, 0.0, 1.4, 0.55)
	T.shock(r, back, rad, T.GOLD, 0.0, 0.65, 0.9)
	T.shock(r, back + Vector3.UP * 0.01, rad * 0.75, T.LAPIS, 0.14, 0.65, 0.7)
	if c.has(1):
		T.shock(r, back + Vector3.UP * 0.02, rad * 0.5, T.IVORY, 0.28, 0.55, 0.5)
	T.flash(r, back + Vector3.UP * 1.5, 5.0, T.GOLD, 0.0, 0.35)
	var spots := []
	var late := []
	var n := c.n(4, 5, 7)
	for k in n:
		var a := TAU * (float(k) + 0.5) / float(n)
		spots.append(Transform3D(Basis(Vector3.UP, T.upright(r) + K.rand(float(k)) - 0.5).scaled(Vector3.ONE * 0.85), Vector3(sin(a), 0, cos(a)) * rad * 0.62 - Vector3.UP * 0.45))
		late.append(0.02 + 0.03 * float(k))
	var fx := T.bits(c, r)
	fx.copies(T.sword(), spots, late, 1.3, {"motion": 1, "flight": 0.12, "travel": 9.0, "hold": 0.85, "accelerate": 1.0}, "sword")
	fx.wave("cross", back, rad * 0.8, 18, T.GOLD, 0.0, 0.8, 0.75, 0.4)
	fx.burst("rock", back, 12, T.GOLD, 0.0, 10.0, 0.8, 0.5, Vector3.UP, 0.8, 14.0)
	fx.float_up("feather", Vector3.UP * 1.5, rad * 0.6, 14, T.PEARL, 0.25, 1.1, 0.55, -0.6, 0.2, 2.6)
	fx.flush()
	T.light(r, back + Vector3.UP * 3.0, Color("ffdc8a"), 3.0, 12.0, 0.0, 0.6)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.65, "Hit", at + Vector3.BACK)
	T.hit(c, r, Vector3.ZERO, 1.1, "gold", T.GOLD, T.IVORY, 0.0, "star", 7)
