extends RefCounted
## Priest Lv.60 "Chain Lightning": the thunderhead. Wind-up: a storm cloud lined with gold
## draws together over the priest and strikes the raised hand. Release: each jump of the real
## chain (link) is a fat forked bolt, a second one drops on that foe from a cloud of its own
## and leaves a star burnt in the grass.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


const STEP := 0.04
static var _frame := -1
static var _step := 0


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.5)
	if r:
		var hand := r.to_local(c.hand())
		var cloud := Vector3(0, 3.7, 0) - r.toward_camera() * 0.5
		T.face(r, T.storm_cloud(), cloud, 1.35, 0.0, duration + 0.25, {"pop": duration * 0.6, "priority": -1})
		for k in c.n(1, 2, 3):
			T.strike(r, T.thunder(k, 0.2, 2), cloud + Vector3(0.3 * float(k) - 0.3, -0.1, 0), hand, 1.0, duration * (0.4 + 0.22 * float(k)), 0.12)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 0.5)
	var r := c.toward(origin, center, 0.45, "Loose")
	if r:
		T.glint(r, r.to_local(c.hand()), 1.0, T.THUNDER)
		T.shock(r, Vector3.ZERO, 2.4, T.THUNDER, 0.0, 0.4)
	return true


## The star a bolt burns into the grass.
static func _scar() -> Mesh:
	return T.keep("pr_scar", func():
		var b := T._new(0.96)
		T.sticker(b, T.star2(8, 0.34, 1.0, PI / 2, 0.35), T.THUNDER, 0.07, 0.05, 0.006, false)
		return b.commit())


## One jump of the chain.
static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var frame := Engine.get_process_frames()
	if frame != _frame:
		_frame = frame
		_step = 0
	var delay := STEP * float(_step)
	_step += 1
	var c := T.cast(parent, skill, from, 0.0, null, false)
	var r := c.root(to, delay + 0.75, "Link%d" % _step, to)
	if not r:
		return
	var foot := Vector3.UP * -to.y
	T.strike(r, T.thunder(_step % 3, 0.2, 2), r.to_local(from), Vector3.ZERO, 1.5, delay, 0.26)
	T.strike(r, T.thunder((_step + 1) % 3, 0.2, 2), foot + Vector3(0.7, 6.4, 0), foot, 2.0, delay + 0.02, 0.28)
	T.printed(r, _scar(), 1.25, delay + 0.02, 0.62, 0.0, {}, foot)
	if c.has(1) or _step <= 4:
		T.hit(c, r, Vector3.ZERO, 1.0, "thunder", T.THUNDER, T.IVORY, delay + 0.02, "spark", 7)
	if c.has(1):
		T.shock(r, foot, 2.1, T.LAPIS, delay + 0.04, 0.4)


static func contact(_parent: Node3D, _skill: Dictionary, _at: Vector3, _crit: bool) -> void:
	pass # each link draws its own strike
