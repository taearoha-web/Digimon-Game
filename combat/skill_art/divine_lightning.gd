extends RefCounted
## Priest Lv.15 "Divine Lightning": thunder drawn like a paper cut, gold with a navy line.
## Wind-up: a halo over the hand, small bolts strike down into it. Release: every jump of the
## real chain (link) is a jagged bolt, and heaven's own falls on each foe in turn.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


const STEP := 0.045
static var _frame := -1
static var _step := 0


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.2)
	if r:
		var hand := r.to_local(c.hand())
		T.show(r, T.halo(), hand + Vector3.UP * 0.5, 0.42, Vector3(-PI / 2 + 0.3, 0, 0), 0.0, duration + 0.05, {"yaw_cam": true, "out": 0.02})
		for k in c.n(1, 2, 3):
			var side := (float(k) - 1.0) * 0.5
			T.strike(r, T.thunder(k, 0.3), hand + Vector3(side, 1.5, 0), hand + Vector3(side * 0.2, 0.3, 0), 0.55, duration * 0.3 * float(k), 0.14)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.4)
	var r := c.toward(origin, center, 0.35, "Loose")
	if r:
		T.glint(r, r.to_local(c.hand()), 0.8, T.THUNDER)
		T.shock(r, Vector3.ZERO, 1.7, T.GOLD, 0.0, 0.35)
	return true


## One jump of the chain.
static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var frame := Engine.get_process_frames()
	if frame != _frame:
		_frame = frame
		_step = 0
	var delay := STEP * float(_step)
	_step += 1
	var c := T.cast(parent, skill, from, 0.0, null, false)
	var r := c.root(to, delay + 0.6, "Link%d" % _step, to)
	if not r:
		return
	T.strike(r, T.thunder(_step % 3, 0.2), r.to_local(from), Vector3.ZERO, 1.1, delay, 0.24)
	var foot := Vector3.UP * -to.y
	T.strike(r, T.thunder((_step + 1) % 3, 0.2), foot + Vector3(0.5, 5.6, 0), foot, 1.5, delay + 0.02, 0.26)
	T.shock(r, foot, 1.6, T.THUNDER, delay + 0.03, 0.4)
	T.hit(c, r, Vector3.ZERO, 0.8, "thunder", T.THUNDER, T.IVORY, delay + 0.02, "spark", 7)


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # each link draws its own strike
