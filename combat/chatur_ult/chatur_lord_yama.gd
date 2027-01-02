extends "res://combat/chatur_ult/_chatur_ult.gd"
## ขี่อีกาจักรพรรดิถล่มฟ้า, the Dark Lord's: he and his raven, one. It leaves his arm and grows
## to a bird nine metres wide, sweeps back over him and he leaps on; twice they cross the foes
## in one figure of eight: its claws tear the ground and black fire falls off its wings while,
## in the same beat, his scepter throws forks of violet lightning. At the top he leaps off and
## the two come down side by side, black fire and violet light twined into one blow. Out of the
## crater the raven streams into him: from there on it is RavenForm's.
##
## Only the body flies (HeroVisual): the fighter itself stays where it cast, so no wall, gate or
## border is ever crossed and the landing is always the spot it left; foes there can still hit
## it, as in the other flying skills. It is held until it lands. However the cast ends, _land
## gives the body, the raven, the wings, the plate, the camera and the mount back.
const Giant := preload("res://combat/chatur_ult/_giant_raven.gd")
const Fx := preload("res://combat/chatur_ult/_raven_fx.gd")
const Flight := preload("res://combat/chatur_ult/_raven_flight.gd")

## Seconds after the release: the raven takes its lord up, the two passes (BEATS), the top of
## the last climb, the fall (BEATS), the lord back on his feet as the wings open.
const MOUNT := 1.2
const LEAP := 0.3
const PASS := [2.2, 3.45]
const TOP := 4.35
const FALL := 5.0
const HOME := 5.6
const SIZE := 1.28
const SMALL := 0.13
## How far the middle of the figure lies from the lord at most, towards the foes.
const FAR := 7.0
const CAMERA_BACK := 5.0
## Half the wing a curtain of fire falls from (m, at SIZE).
const WING := 3.5

var raven: Node3D
var _lord: HeroVisual
var _flight := Flight.new()
var _landed := false
var _left := false
var _rode := false
var _keys: Array = []
var _heart := Vector3.ZERO
var _right := Vector3.RIGHT
var _sent := {}
var _forks: Array = []
var _pieces: Array = []
var _cam: WeakRef
var _cam_back := 0.0


static func warm(slicer: SceneTree = null) -> void:
	await Giant.warm(slicer)
	await Fx.warm(slicer)
	await RavenForm.warm(slicer)


func linger() -> float:
	return HOME - FALL + 0.05


# ---------------------------------------------------------------------------
# Taking the lord and giving him back
# ---------------------------------------------------------------------------
func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	# A form still running ends here: its raven is needed.
	RavenForm.end_on(who)
	if who.has_method("is_riding") and bool(who.call("is_riding")):
		_rode = true
		who.call("dismount")
	_lord = MuayThai.visual_of(who)
	var bird := DarkRaven.of(who)
	if bird != null:
		bird.take(DarkRaven.Away.FLOWN)
	process_priority = 60
	super._begin(who, data, aim, target, hero_side, mult)
	_flight.hold(who)


func _process(delta: float) -> void:
	if gone:
		return
	var step := minf(delta, 0.1)
	if Kit.caster_ok(caster, _field, _zone):
		_flight.hold(caster)
		if _flight.on:
			Kit.with_room(own, _fly.bind(step))
	super._process(delta)


func _end() -> void:
	var whole := finished and Kit.caster_ok(caster, _field, _zone)
	_land(whole)
	super._end()
	if whole:
		RavenForm.begin(caster, skill, total_mult, _rode)
	elif _rode and is_instance_valid(caster) and caster.is_inside_tree() and caster.has_method("ride"):
		caster.call("ride", true)


func _exit_tree() -> void:
	_left = true
	_land(false)
	super._exit_tree()


## Back where he stood, as he was; [param whole]: the form takes the raven over.
func _land(whole: bool) -> void:
	if _landed:
		return
	_landed = true
	_flight.give()
	if not whole:
		Flight.bare(_lord, false)
	var bird := DarkRaven.of(caster) if is_instance_valid(caster) else null
	if bird != null and not whole:
		bird.take(DarkRaven.Away.HERE)
	if is_instance_valid(raven):
		# Broken off in the air: it falls apart where it is.
		if raven.gone < 0.9 and raven.is_inside_tree() and is_instance_valid(_field) and not whole and not _left:
			Fx.feathers(_field as Node3D, raven.global_position, 26, 2.4, 3.0, 0.2, 1.8, 2.2)
			Fx.flames(_field as Node3D, raven.global_position, 8, 1.8, 0.8, 1.6)
		raven.queue_free()
	raven = null
	if not whole:
		for piece in _pieces:
			if is_instance_valid(piece):
				piece.cut()
	_cam_back = Flight.zoom(_cam.get_ref() if _cam else null, 0.0, _cam_back)
	_flight.free_hold(caster)


# ---------------------------------------------------------------------------
# The flight, known from the start
# ---------------------------------------------------------------------------
func stage_open() -> void:
	if _lord == null or not is_instance_valid(_lord) or not is_instance_valid(_field):
		return
	_right = Vector3.UP.cross(cam_dir).normalized()
	_heart = _middle()
	_plan()
	_flight.take(caster, _lord)
	# His own wings would hide the bird he sits on.
	Flight.bare(_lord, true)
	if caster is Hero and is_instance_valid((caster as Hero).camera_rig):
		_cam = weakref((caster as Hero).camera_rig)
	var bird := DarkRaven.of(caster)
	raven = Giant.make(DarkRaven.palette(bird.look if bird else DarkRaven.Look.CROWN), SMALL)
	add_child(raven)
	raven.ground_y = mid.y
	raven.beat = 1.2
	raven.amp = 0.9
	_fly(0.0)
	Kit.sound(own, mid, &"cry_roar", -7.0)
	Kit.sound(own, mid, &"wind", -4.0)
	Fx.feathers(_field as Node3D, _at(0.0), 16, 0.5, 4.5, 0.35, 1.6, 1.7)
	for i in PASS.size():
		_lay(float(PASS[i]))


## The middle of the foes, no further than FAR from the lord.
func _middle() -> Vector3:
	var sum := Vector3.ZERO
	var n := 0
	for foe in _foes:
		if is_instance_valid(foe):
			sum += Kit.flat(foe.global_position) - mid
			n += 1
	var out := sum / float(maxi(n, 1))
	if n == 0:
		out = Kit.facing(caster) * 4.0
	# (Down the screen there is less room under the camera.)
	var near := out.dot(cam_dir)
	if near > 3.5:
		out -= cam_dir * (near - 3.5)
	return mid + out.limit_length(FAR)


func _spot(from: Vector3, right: float, up: float, near: float) -> Vector3:
	return from + _right * right + Vector3.UP * up + cam_dir * near


func _plan() -> void:
	var hand := _lord.perch_point()
	var o := mid
	var h := _heart
	# The bird comes at the lord out of the half of the screen away from the foes.
	var s := 1.0 if (_heart - mid).dot(_right) >= -0.5 else -1.0
	# The top: over the foes, but never above what the camera sees.
	var top := h + Vector3.UP * 8.6
	var near := (h - o).dot(cam_dir)
	if near < 1.5:
		top += cam_dir * (1.5 - near)
	_keys = [
		[0.0, hand + Vector3.UP * 0.2], [0.28, _spot(o, -1.6 * s, 3.6, 1.8)], [0.55, _spot(o, -4.6 * s, 4.9, 0.6)], [0.82, _spot(o, -6.6 * s, 3.8, -2.2)],
		[MOUNT, _spot(o, 0.0, 2.0, 0.1)], [1.5, _spot(h, 5.0 * s, 4.0, 0.4)], [1.78, _spot(h, 7.0 * s, 4.6, -3.0)], [1.98, _spot(h, 4.2 * s, 2.9, -3.2)],
		[PASS[0], _spot(h, 0.0, 1.8, 0.0)], [2.52, _spot(h, -4.8 * s, 3.9, 4.0)], [2.82, _spot(h, -8.0 * s, 5.2, 1.2)], [3.12, _spot(h, -6.0 * s, 3.8, -3.2)],
		[PASS[1], _spot(h, 0.0, 1.8, 0.0)], [3.76, _spot(h, 4.6 * s, 3.8, 3.8)], [4.05, _spot(h, 5.4 * s, 6.4, 2.6)], [TOP, top], [TOP + 0.25, top + Vector3.UP * 0.3 - _right * s]]


## Where the raven is [param t] seconds after the release.
func _at(t: float) -> Vector3:
	t = clampf(t, 0.0, float(_keys.back()[0]))
	var i := 0
	while i < _keys.size() - 2 and t > float(_keys[i + 1][0]):
		i += 1
	var a: Array = _keys[i]
	var b: Array = _keys[i + 1]
	var span := float(b[0]) - float(a[0])
	var f := (t - float(a[0])) / span
	var p0: Vector3 = a[1]
	var p1: Vector3 = b[1]
	var m0 := _slope(i) * span
	var m1 := _slope(i + 1) * span
	var f2 := f * f
	var f3 := f2 * f
	return p0 * (2.0 * f3 - 3.0 * f2 + 1.0) + m0 * (f3 - 2.0 * f2 + f) + p1 * (3.0 * f2 - 2.0 * f3) + m1 * (f3 - f2)


func _slope(i: int) -> Vector3:
	var a: Array = _keys[maxi(i - 1, 0)]
	var b: Array = _keys[mini(i + 1, _keys.size() - 1)]
	return ((b[1] as Vector3) - (a[1] as Vector3)) / maxf(float(b[0]) - float(a[0]), 0.01)


## How the raven lies in the air there: along its way, banked into its turn.
func _way(t: float) -> Basis:
	var h := 0.09
	var from := maxf(t - h, 0.0)
	var a := _at(from)
	var b := _at(t)
	var c := _at(t + h)
	var go := c - a
	if go.length() < 0.001:
		go = _right
	var z := go.normalized()
	# (Never nose up or down like a dart: a bird of this size leans into it.)
	z.y = clampf(z.y, -0.8, 0.72)
	z = z.normalized()
	var turn := ((c - b) - (b - a)) / (h * h) if t > h else Vector3.ZERO
	turn.y = 0.0
	turn -= z * turn.dot(z)
	var up := Vector3.UP * 26.0 + turn.limit_length(34.0)
	var y := (up - z * up.dot(z)).normalized()
	return Basis(y.cross(z), y, z)


# ---------------------------------------------------------------------------
# One frame
# ---------------------------------------------------------------------------
func _fly(delta: float) -> void:
	if not is_instance_valid(raven) or not is_instance_valid(_lord):
		return
	var t := clock + delta
	_cam_back = Flight.zoom(_cam.get_ref() if _cam else null, CAMERA_BACK * smoothstep(0.2, 1.3, t) * (1.0 - smoothstep(FALL + 0.1, HOME, t)), _cam_back)
	if t < TOP:
		_ride(t, delta)
	elif t < FALL:
		_dive(t, delta)
	else:
		_rise(t, delta)
	for i in range(_forks.size() - 1, -1, -1):
		var fork: Array = _forks[i]
		if not is_instance_valid(fork[0]):
			_forks.remove_at(i)
			continue
		var ends := []
		for foe in fork[1]:
			if is_instance_valid(foe):
				ends.append(Kit.hit_point(foe))
		fork[0].strike(_lord.skill_emission_position() if fork[2] == null else fork[2], ends, fork[3])


func _once(key: String, on: bool) -> bool:
	if not on or _sent.has(key):
		return false
	_sent[key] = true
	return true


func _ride(t: float, delta: float) -> void:
	var grown := smoothstep(0.02, 0.72, t)
	var size := lerpf(SMALL, SIZE, grown)
	var basis := _way(t)
	raven.global_transform = Transform3D(basis.scaled(Vector3.ONE * size), _at(t))
	var pass_ := 0.0
	for at: float in PASS:
		pass_ = maxf(pass_, smoothstep(at - 0.42, at - 0.12, t) * (1.0 - smoothstep(at + 0.12, at + 0.34, t)))
	var climb := maxf(basis.z.y, 0.0)
	raven.want = {"amp": lerpf(0.62 + 0.3 * climb, 0.16, pass_), "spread": 1.0, "rake": pass_, "fan": lerpf(0.35, 0.95, pass_), "tail": 0.1 * pass_,
		"dihedral": lerpf(0.14, 0.34, pass_), "rate": lerpf(8.0 + 6.0 * climb + 8.0 * (1.0 - grown), 4.0, pass_), "head": Vector2(0, -0.35 * pass_),
		"jaw": 1.0 if t < 0.5 or absf(t - float(PASS[0])) < 0.3 or absf(t - float(PASS[1])) < 0.3 else 0.0}
	raven.fire = lerpf(0.3, 1.0, grown)
	raven.pose(delta, -basis.z * 9.0)
	if _once("grow", t > 0.3):
		Fx.feathers(_field as Node3D, _at(t), 30, 1.2, 6.5, 0.25, 1.7, 2.0)
		Fx.flames(_field as Node3D, _at(t) - Vector3.UP * 0.6, 9, 1.8, 0.6, 1.5)
	if t < MOUNT - LEAP:
		if _once("call", t > 0.06):
			_lord.action("Spellcast_Raise", 1.3)
		return
	# He leaps as it sweeps by, and sits astride.
	if _once("leap", true):
		_lord.action("Jump_Start" if _lord.has_clip("Jump_Start") else "Spellcast_Raise", 1.4)
		Fx.flames(_field as Node3D, mid, 6, 0.9, 0.5, 0.9)
		Kit.sound(own, mid, &"wind", -6.0)
	var seat: Transform3D = raven.seat()
	if t < MOUNT:
		var f := clampf((t - (MOUNT - LEAP)) / LEAP, 0.0, 1.0)
		var from := _flight.spot()
		var at := from.origin.lerp(seat.origin, f * f * (3.0 - 2.0 * f)) + Vector3.UP * sin(f * PI) * 1.5
		var turned := from.basis.orthonormalized().slerp(seat.basis, smoothstep(0.2, 1.0, f))
		_flight.put(turned, at)
		return
	if _once("sit", true):
		_lord.set_seated(true)
		_lord.release()
		_lord.play("Idle", 0.12)
	for i in PASS.size():
		var at := float(PASS[i])
		if _once("raise%d" % i, t > at - 0.62):
			_lord.action("Spellcast_Raise", 1.7)
		if _once("volley%d" % i, t > at - 0.2):
			_throw(live_foes(), 0.42, i, true)
	if _once("raise_top", t > TOP - 0.35):
		_lord.action("Spellcast_Raise", 1.2)
	# He leans with the bird, low over its neck when it climbs.
	var lean := Basis(Vector3.RIGHT, 0.1 + 0.3 * climb)
	_flight.put(seat.basis * lean, seat.origin)


## Violet lightning from the scepter to the foes; the first volley of a pass to every other one.
func _throw(foes: Array, width: float, turn: int, half := false) -> void:
	var ends: Array = []
	for i in foes.size():
		if not half or i % 2 == turn % 2:
			ends.append(foes[i])
	if ends.is_empty():
		return
	var node := Fx.forks(_field as Node3D, 0.3 if half else 0.42)
	if node:
		_forks.append([node, ends, null, width])
	Kit.sound(own, mid, &"thunder", -9.0 if half else -5.0)


## The furrows and the curtains of one pass, laid along the way it will fly.
func _lay(at: float) -> void:
	var from := at - 0.46
	var steps := 9 if K.lean() else 16
	var points := []
	var sides := []
	var times := []
	var lefts := []
	var rights := []
	for i in steps + 1:
		var t := from + 0.86 * float(i) / float(steps)
		var p := _at(t)
		var b := _way(t)
		var out := Kit.flat(b.x).normalized()
		points.append(Vector3(p.x, mid.y + 0.07, p.z))
		sides.append(out)
		times.append(t)
		lefts.append(p - b.x * WING * SIZE + b.y * 0.9)
		rights.append(p + b.x * WING * SIZE + b.y * 0.9)
	var ground := 0
	var low := []
	for i in points.size():
		if _at(times[i]).y - mid.y < 2.5:
			low.append(i)
	if low.size() >= 2:
		ground = low[0]
		var n := low.size()
		_pieces.append(Fx.rake(_field as Node3D, points.slice(ground, ground + n), sides.slice(ground, ground + n), times.slice(ground, ground + n), 3.4, HOME + 0.9))
	_pieces.append(Fx.curtain(_field as Node3D, lefts, rights, times, mid.y + 0.02, at + 1.55))


# ---------------------------------------------------------------------------
# The fall: two comets
# ---------------------------------------------------------------------------
func _fall(t: float, side: float) -> Vector3:
	var s := clampf((t - TOP) / (FALL - TOP), 0.0, 1.0)
	var top := _at(TOP)
	var goal := _heart + Vector3.UP * 0.5
	var axis := (goal - top).normalized()
	var x := axis.cross(cam_dir).normalized()
	var y := axis.cross(x).normalized()
	var turn := side * PI * 0.5 + TAU * 1.15 * s
	var r := (0.35 + 2.0 * sin(minf(s * 1.6, 1.0) * PI * 0.5)) * pow(1.0 - s, 0.7)
	return top.lerp(goal, pow(s, 1.75)) + Vector3.UP * sin(minf(s * 3.0, 1.0) * PI) * 0.7 + (x * cos(turn) + y * sin(turn)) * r


func _dive(t: float, delta: float) -> void:
	var s := (t - TOP) / (FALL - TOP)
	if _once("fall", true):
		_lord.set_seated(false)
		_lord.action("Spellcast_Raise", 1.4)
		Kit.sound(own, mid, &"cry_roar", -5.0)
		for side in [-1.0, 1.0]:
			var points := []
			var times := []
			var n := 10 if K.lean() else 18
			for i in n + 1:
				var at := lerpf(TOP, FALL, float(i) / float(n))
				points.append(_fall(at, side))
				times.append(at - TOP)
			_pieces.append(Fx.tail(_field as Node3D, points, times, 3.2 if side < 0.0 else 2.2, Fx.BLACK_TAIL if side < 0.0 else Fx.LIGHT_TAIL, FALL - TOP + 0.55, 0.42))
		Fx.feathers(_field as Node3D, _at(TOP), 18, 1.6, 4.0, 0.1, 1.8, 2.4)
	var bird := _fall(t, -1.0)
	var way := (_fall(t + 0.03, -1.0) - bird)
	var z := way.normalized() if way.length() > 0.001 else Vector3.DOWN
	var y := cam_dir - z * cam_dir.dot(z)
	y = y.normalized() if y.length() > 0.05 else Vector3.UP
	var aim := Basis(y.cross(z), y, z)
	var now: Basis = raven.global_basis.orthonormalized().slerp(aim, 1.0 - exp(-delta * 16.0))
	raven.global_transform = Transform3D(now.scaled(Vector3.ONE * SIZE), bird)
	raven.want = {"amp": 0.04, "spread": 0.0, "rake": 0.0, "fan": 0.0, "tail": 0.0, "dihedral": 0.05, "rate": 3.0, "head": Vector2.ZERO, "jaw": 1.0}
	raven.pose(delta, -z * 14.0)
	if _once("smash", t > FALL - 0.26):
		_lord.action("1H_Melee_Attack_Chop", 1.75)
	var man := _fall(t, 1.0)
	var fall := (_fall(t + 0.03, 1.0) - man).normalized()
	var face := Kit.flat(fall)
	face = face.normalized() if face.length() > 0.15 else cam_dir
	var tall := (Vector3.UP - fall * 0.55 * s).normalized()
	face = (face - tall * face.dot(tall)).normalized()
	var stand := Basis(tall.cross(face), tall, face)
	stand = _lord.global_basis.orthonormalized().slerp(stand, 1.0 - exp(-delta * 14.0))
	_flight.put(stand, man - Vector3.UP * 0.5)


# ---------------------------------------------------------------------------
# Out of the crater: the raven opens its wings once more, burns, and streams into him
# ---------------------------------------------------------------------------
func _rise(t: float, delta: float) -> void:
	var s := clampf((t - FALL) / (HOME - FALL), 0.0, 1.0)
	var from := _flight.spot()
	var stand := from.basis.orthonormalized()
	var out := stand.z
	# It strikes the ground wings wide: a raven of black fire runs out flat over it, twice its
	# size, and comes apart.
	var wide := 1.0 - pow(1.0 - s, 3.0)
	var z := -cam_dir
	var flat := Basis(Vector3.UP.cross(z), Vector3.UP, z) * Basis.from_scale(Vector3(1.0, 0.1, 1.0) * lerpf(SIZE * 0.6, SIZE * 1.8, wide))
	raven.global_transform = Transform3D(flat, _heart - z * 0.8 + Vector3.UP * 0.22)
	raven.want = {"amp": 0.0, "spread": 1.0, "rake": 0.0, "fan": 1.0, "tail": 0.0, "dihedral": 0.0, "rate": 2.0, "head": Vector2.ZERO, "jaw": 1.0}
	raven.spread = lerpf(raven.spread, 1.0, 1.0 - exp(-delta * 26.0))
	raven.amp = 0.0
	raven.shadow(minf(s * 6.0, 1.0))
	raven.gone = smoothstep(0.5, 1.0, s)
	raven.pose(delta, z * -9.0)
	if _once("stream", t > FALL + 0.1):
		_stream(from.origin + Vector3.UP * 1.1 - out * 0.25)
	var f := clampf((t - FALL - 0.12) / (HOME - FALL - 0.12), 0.0, 1.0)
	f = f * f * (3.0 - 2.0 * f)
	var gap := Kit.flat(from.origin - _heart).length()
	var at := Vector3(_heart.x, from.origin.y, _heart.z).lerp(from.origin, f) + Vector3.UP * sin(f * PI) * minf(0.25 * gap, 1.6)
	var turned := _lord.global_basis.orthonormalized().slerp(stand, 1.0 - exp(-delta * 12.0))
	_flight.put(turned, at)


## Ribbons of black fire from the crater into the lord's back.
func _stream(to: Vector3) -> void:
	var start := FALL + 0.1
	var gap := (to - _heart).length()
	for k in (2 if K.lean() else 4):
		var g := TAU * float(k) / 4.0 + 0.6
		var out := (_right * cos(g) + cam_dir * sin(g))
		var points := []
		var times := []
		for i in 13:
			var f := float(i) / 12.0
			var p := (_heart + out * 1.5 + Vector3.UP * 0.4).lerp(to, f * f)
			p += out.rotated(Vector3.UP, f * 2.6) * sin(f * PI) * (1.5 + 0.12 * gap) + Vector3.UP * sin(f * PI) * (1.6 + 0.4 * float(k % 2))
			points.append(p)
			times.append(0.05 * float(k) + 0.42 * f)
		Fx.tail(_field as Node3D, points, times, 1.15, Fx.BLACK_TAIL, 0.95, 0.3)
	Kit.sound(own, _heart, &"shadow_dark", -5.0)


# ---------------------------------------------------------------------------
# The blows
# ---------------------------------------------------------------------------
func stage_beat(index: int, live: Array[Node3D]) -> void:
	var points := []
	for foe in live:
		if K.lean() and points.size() >= 6:
			break
		points.append(Kit.hit_point(foe))
	var cam := SkillFeel._camera(caster) if own else null
	if index < 2:
		_throw(live, 0.62, index)
		Fx.hits(_field as Node3D, points, 2.1)
		Fx.feathers(_field as Node3D, _at(float(PASS[index])), 16, 2.6, 5.0, 0.3, 1.7, 2.0)
		Kit.sound(own, _heart, &"blade_swish", -5.0)
		Kit.sound(own, _heart, &"fire", -7.0)
		if cam:
			cam.feel_shake(_right, ThirdPersonCamera.FEEL_MAX_OFFSET * 0.55, 0.28, 0.05)
		return
	_crater(live, points)
	if cam:
		cam.feel_shake(Vector3(0.1, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.6, 0.14)


func _crater(live: Array[Node3D], points: Array) -> void:
	var field := _field as Node3D
	Fx.hits(field, points, 2.6)
	var node := Fx.forks(field, 0.36)
	if node:
		_forks.append([node, live.duplicate(), _heart + Vector3.UP * 0.7, 0.55])
	Fx.flames(field, _heart, 20, 5.0, 0.95, 2.9)
	Fx.feathers(field, _heart + Vector3.UP * 0.6, 34, 1.6, 9.0, 0.72, 2.6, 1.6)
	Fx.feathers(field, _heart + Vector3.UP * 6.5, 30, 7.5, 0.6, -0.3, 3.4, 1.9, 0.9)
	var g := root(_heart, 3.4, "Crater")
	if g:
		g.add(K.mesh("quad"), K.GLOW, Fx.VIOLET.merged({"mode": 1, "p1": 0.8, "gain": 0.8}), Vector3.UP * 0.12, Vector3.ONE * ChaturSkillData.REACH, K.FLAT, 0.0, 0.6, {"fin": 0.0, "fout": 0.25})
		g.add(K.mesh("quad"), K.VEIL, Fx.DARK_FIRE.merged({"mode": 0, "p1": 1.1, "gain": 0.95}), Vector3.UP * 0.04, Vector3.ONE * 4.4, K.FLAT, 0.0, 3.2, {"grow": 0.12, "from": 0.4, "fin": 0.0, "fout": 1.0, "priority": -2})
		g.add(K.mesh("quad"), K.GLOW, Fx.VIOLET.merged({"mode": 7, "gain": 0.9}), Vector3.UP * 0.08, Vector3.ONE * 4.8, K.FLAT, 0.0, 2.8, {"grow": 0.15, "from": 0.3, "fin": 0.0, "fout": 1.2, "priority": -1})
		g.add(K.mesh("quad"), K.GLOW, Fx.VIOLET.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 0.9}), Vector3.UP * 0.8, Vector3.ONE * 3.0, Vector3.ZERO, 0.0, 0.3, {"fin": 0.0, "fout": 0.25, "priority": 2})
	Kit.sound(own, _heart, &"thunder", -2.0)
	Kit.sound(own, _heart, &"star_release", -4.0)
