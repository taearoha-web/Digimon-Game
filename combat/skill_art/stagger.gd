extends RefCounted
## Lancer Lv.5 "Stagger" (stun): the butt of the lance. Wind-up: the lance turns end over
## end. Release: a hammer blow: a big gold comic burst, the ground cracks in a star under
## the foe, four stars turn over its head.
const T := preload("res://combat/skill_art/_lancer_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := c.toward(T.ground(origin), T.ground(aim), duration + 0.06, "Gather", duration)
	if r:
		T.printed(r, T.pinwheel("gold", T.GOLD, T.STEEL), 1.1, 0.0, duration + 0.06, -4.0, {"scale_curve": [0.0, 0.1, duration * 0.8, 1.0], "fout": 0.05})
		T.show(r, T.steel(), Vector3(0.7, 1.2, 0.3), 0.75, Vector3.ZERO, 0.0, duration + 0.02, {"rot_axis": Vector3.RIGHT, "rot_curve": [0.0, 0.0, duration, -4.4], "scale_curve": [0.0, 0.4, duration * 0.4, 1.0], "fout": 0.01})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.1)
	var r := c.root(T.ground(center), 1.0, "Blow", T.ground(origin))
	if not r:
		return true
	T.show(r, T.steel(), Vector3(0, 1.0, -0.2), 0.95, Vector3(-PI / 2, 0, 0), 0.0, 0.34, {"travel": Vector3(0, 0, -1.1), "tw": Vector2(0.06, 0.3), "ease": 2, "scale_curve": [0.0, 1.0], "fout": 0.12, "priority": 1})
	T.printed(r, _crack(), 1.7, 0.0, 0.75, 0.0, {"fout": 0.25})
	T.shock(r, Vector3.ZERO, 2.4, T.GOLD, 0.0, 0.42, 1.0)
	T.hit(c, r, Vector3(0, 1.0, -0.3), 1.55, "gold", T.GOLD, T.IVORY, 0.0, "star", 10)
	T.show(r, T.dizzy(), Vector3.UP * 2.2, 0.62, Vector3(0.14, 0, 0), 0.1, 0.85, {"spin": Vector3(0, 7.0, 0)})
	var fx := T.bits(c, r)
	fx.wave("rock", Vector3.ZERO, 1.8, 8, T.STONE, 0.0, 0.5, 0.3, 0.7)
	fx.flush()
	return true


## The ground split under the blow.
static func _crack() -> Mesh:
	return T.keep("ln_crack", func():
		var b := T._new(0.96)
		T.sticker(b, T.star2(6, 0.2, 1.0, 0.4, 0.4), {"hi": Color("fff3b0"), "lo": Color("ffc53a"), "edge": T.GOLD.edge, "ink": T.GOLD.ink}, 0.045, 0.045, 0.006, false)
		return b.commit())


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # the blow is the hit
