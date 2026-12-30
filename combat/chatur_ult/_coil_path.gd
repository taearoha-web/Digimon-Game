extends RefCounted
## How the guardian dragon of มังกรขดพิทักษ์ bends (chatur_four_guardians.gd): the spine of
## _coil_dragon.gd, SPINE points an even step apart behind the nose, in metres round the
## middle of its coil. A kit, never a skill's own script.
##
##   arrive   out of the planted shield, up in a spiral and down into two coils round the team
##   coil     lying round the team, the neck raised, the head looking about (or biting)
##   leave    it rears, uncoils in one sweep round the field, climbs and falls on its goal
##
## Angles run round Y: x = sin, z = cos; the dragon lies along them with growing angle
## towards its head.

const Dragon := preload("res://combat/chatur_ult/_coil_dragon.gd")
const N := Dragon.SPINE
const STEP := Dragon.STEP
const SKULL := Dragon.SKULL
## The neck stands free of the coil up to here (metres behind the nose).
const NECK := 13.0
const COILED := Dragon.LENGTH - NECK
## The coil: the turn that lies on the ground, the one on top of it.
const LOW := 6.5
const HIGH := 5.85
## Where along the coiled part it steps down from the upper turn to the lower.
const DOWN_FROM := 27.0
const DOWN_TO := 37.0

## Out of the shield: how far the climbing spiral runs before the first coil, its turns, and
## when the nose is how far along [seconds, metres].
const SPIRAL := 30.0
const SPIRAL_TURNS := 1.15
const ARRIVE := [[0.0, -1.0], [0.22, 9.0], [0.5, 25.0], [0.95, 62.0], [1.3, 92.0], [1.62, SPIRAL + Dragon.LENGTH]]
const LAID := 1.62

## The leaving, seconds after the guard's end: it rears, lets go, sweeps the field once,
## climbs, falls.
const REAR := 0.45
const SWEEP_R := 8.2
const STRIKE := 1.8
const GONE := 2.75

var spine := PackedVector3Array()
var ups := PackedVector3Array()

var _rise := PackedVector3Array()
var _climb := PackedVector3Array()
var _climb_ups := PackedVector3Array()
var _leave_at := []
## The coil as it lay when it let go: angle, radius and height of each point.
var _held := PackedVector3Array()
var _held_ups := PackedVector3Array()
var _sweep_from := 0.0
var _exit := 0.0


func _init() -> void:
	spine.resize(N)
	ups.resize(N)


static func round_at(angle: float, r: float, y: float) -> Vector3:
	return Vector3(sin(angle) * r, y, cos(angle) * r)


## Metres of [param keys] ([seconds, metres] pairs) at [param t], with no stop between them.
static func along(keys: Array, t: float) -> float:
	var last := keys.size() - 1
	if t <= float(keys[0][0]):
		return float(keys[0][1])
	if t >= float(keys[last][0]):
		return float(keys[last][1])
	var i := 0
	while t >= float(keys[i + 1][0]):
		i += 1
	var slope := func(k: int) -> float:
		var a: Array = keys[maxi(k - 1, 0)]
		var b: Array = keys[mini(k + 1, last)]
		return (float(b[1]) - float(a[1])) / (float(b[0]) - float(a[0])) if k < last else 0.0
	var span := float(keys[i + 1][0]) - float(keys[i][0])
	var x := (t - float(keys[i][0])) / span
	var m0: float = slope.call(i) * span
	var m1: float = slope.call(i + 1) * span
	var x2 := x * x
	var x3 := x2 * x
	return float(keys[i][1]) * (2.0 * x3 - 3.0 * x2 + 1.0) + m0 * (x3 - 2.0 * x2 + x) + float(keys[i + 1][1]) * (3.0 * x2 - 2.0 * x3) + m1 * (x3 - x2)


# ---------------------------------------------------------------------------
# The coil
# ---------------------------------------------------------------------------

## Fills the spine with the coil: [param head] the angle the neck rises at, [param slim] how
## thick the body is, [param tight] how far it is drawn in (1 at rest).
func coil(head: float, slim: float, tight := 1.0, lift := 0.0) -> void:
	var a := head
	for i in N:
		var s := STEP * float(i)
		var q := s - NECK
		var f := smoothstep(DOWN_FROM, DOWN_TO, q)
		var r := lerpf(HIGH, LOW, f) * tight
		# (The radius the angle is measured on: one for the whole neck.)
		a = head - q / (lerpf(HIGH, lerpf(HIGH, LOW, 0.62), smoothstep(20.0, COILED, q)) * tight)
		var thick := Dragon.girth(clampf(s, SKULL, Dragon.BODY_END)) * slim
		var y := lerpf(0.94 * slim + 1.28 * slim, thick * 0.92, f) + lift * (1.0 - f * 0.6)
		var tail := smoothstep(COILED - 9.0, COILED, q)
		y += tail * tail * 1.5
		r += tail * 0.9
		spine[i] = round_at(a, r, y)
		ups[i] = Vector3(sin(a) * 0.62, 1.0, cos(a) * 0.62)


## Raises the neck off the coil: the skull's root at [param at], looking along [param gaze]
## (unit); [param w] how much of it (0 it still lies on the coil).
func neck(head: float, at: Vector3, gaze: Vector3, w := 1.0) -> void:
	if w <= 0.0:
		return
	var foot := int(ceil(NECK / STEP))
	var base := spine[foot]
	var tangent := (spine[foot - 1] - spine[foot + 1]).normalized()
	var from := STEP * float(foot)
	var length := from - SKULL
	var level := Vector3(gaze.x, 0.0, gaze.z)
	level = level.normalized() if level.length() > 0.05 else round_at(head, 1.0, 0.0)
	var crown := (Vector3.UP - gaze * gaze.y + level * -0.12).normalized()
	var nape := (level * -0.9 + Vector3.UP * 0.45).normalized()
	var ground: Vector3 = ups[foot]
	for i in foot:
		var s := STEP * float(i)
		var p: Vector3
		var up: Vector3
		if s <= SKULL:
			p = at + gaze * (SKULL - s)
			up = crown
		else:
			var u := (s - SKULL) / length
			var u2 := u * u
			var u3 := u2 * u
			p = at * (2.0 * u3 - 3.0 * u2 + 1.0) - gaze * length * 0.85 * (u3 - 2.0 * u2 + u) + base * (3.0 * u2 - 2.0 * u3) - tangent * length * 1.25 * (u3 - u2)
			up = crown.lerp(nape, smoothstep(0.05, 0.45, u)).lerp(ground, smoothstep(0.5, 1.0, u)).normalized()
		spine[i] = spine[i].lerp(p, w)
		ups[i] = (ups[i] as Vector3).lerp(up, w).normalized()


# ---------------------------------------------------------------------------
# Out of the shield
# ---------------------------------------------------------------------------

## Plans the climb: from [param from] (the shield, round the coil's middle) into a coil
## whose head will stand at [param head].
func plan_arrival(from: Vector3, head: float) -> void:
	coil(head, 1.0)
	# The lower coil's end: where the spiral must hand over.
	var q := COILED
	var goal := head - q / lerpf(HIGH, LOW, 0.62)
	var y1 := 1.0
	var line := PackedVector3Array()
	var start := atan2(from.x, from.z)
	var turn := fposmod(goal - start, TAU)
	if turn < TAU * (SPIRAL_TURNS - 0.55):
		turn += TAU
	for i in 121:
		var f := float(i) / 120.0
		var a := goal - turn * (1.0 - f)
		var r := lerpf(Vector2(from.x, from.z).length(), LOW, smoothstep(0.0, 0.95, f))
		var y := sin(minf(f * 1.02, 1.0) * PI * 0.94) * 5.4 + lerpf(from.y, y1, f)
		line.append(round_at(a, r, y))
	_rise = _even(line, SPIRAL)


## [param line] as points half a metre apart, stretched to [param metres].
static func _even(line: PackedVector3Array, metres: float) -> PackedVector3Array:
	var run := PackedFloat32Array([0.0])
	for i in range(1, line.size()):
		run.append(run[i - 1] + line[i].distance_to(line[i - 1]))
	var whole := run[run.size() - 1]
	var count := int(metres * 2.0) + 1
	var out := PackedVector3Array()
	var at := 0
	for i in count:
		var want := whole * float(i) / float(count - 1)
		while at < line.size() - 2 and run[at + 1] < want:
			at += 1
		out.append(line[at].lerp(line[at + 1], clampf((want - run[at]) / maxf(run[at + 1] - run[at], 0.0001), 0.0, 1.0)))
	return out


static func _pick(line: PackedVector3Array, metres: float) -> Vector3:
	var p := clampf(metres * 2.0, 0.0, float(line.size() - 1) - 0.001)
	var i := int(p)
	return line[i].lerp(line[i + 1], p - float(i))


## [param t] seconds after it bursts out; the neck rises to [param at] as it settles.
func arrive(t: float, head: float, at: Vector3, gaze: Vector3) -> void:
	var nose := along(ARRIVE, t)
	coil(head, 1.0)
	var behind := SPIRAL + Dragon.LENGTH - nose
	var line := spine.duplicate()
	var backs := ups.duplicate()
	for i in N:
		# Where on the coil this point is by now: it lies where the head's end will lie.
		var m := nose - STEP * float(i)
		if m >= SPIRAL:
			var p := (Dragon.LENGTH + SPIRAL - m) / STEP
			var k := mini(int(p), N - 2)
			spine[i] = line[k].lerp(line[k + 1], clampf(p - float(k), 0.0, 1.0))
			ups[i] = backs[k]
		elif m >= 0.0:
			var here := _pick(_rise, m)
			spine[i] = here
			var out := Vector3(here.x, 0.0, here.z)
			ups[i] = (out.normalized() * 0.7 + Vector3.UP).normalized() if out.length() > 0.1 else Vector3.UP
		else:
			spine[i] = _rise[0] + Vector3(0.0, m, 0.0)
			ups[i] = Vector3(sin(head), 0.0, cos(head))
	if behind <= 0.01:
		neck(head, at, gaze, 1.0)
	else:
		neck(head, at, gaze, smoothstep(1.2, LAID + 0.3, t))


# ---------------------------------------------------------------------------
# The end
# ---------------------------------------------------------------------------

## Plans the last flight from the spine as it lies now: one sweep round, up, and down on
## [param goal] (round the coil's middle, on the ground); [param view] the camera's side.
func plan_leaving(head: float, goal: Vector3, view: Vector3) -> void:
	_held.resize(N)
	_held_ups = ups.duplicate()
	var last := head
	for i in N:
		var p := spine[i]
		var a := atan2(p.x, p.z)
		a = last + wrapf(a - last, -PI, PI)
		last = a
		_held[i] = Vector3(a, Vector2(p.x, p.z).length(), p.y)
	_sweep_from = head + 0.25
	var around := TAU * 1.06
	_exit = _sweep_from + around
	var ring := SWEEP_R * around
	# Off the ring, up over the field, and down on the goal from the far side.
	var away := round_at(_exit, 1.0, 0.0)
	var ahead := round_at(_exit + PI * 0.5, 1.0, 0.0)
	var from := away * SWEEP_R + Vector3.UP * 1.0
	var over := goal - view * 2.2 + Vector3.UP * 11.5
	var line := [from, from + ahead * 4.0 + Vector3.UP * 1.0, from + ahead * 6.0 - away * 1.5 + Vector3.UP * 5.0,
			(from + ahead * 5.0).lerp(over, 0.62) + Vector3.UP * 3.0, over + Vector3.UP * 0.6, goal - view * 0.9 + Vector3.UP * 5.5, goal + Vector3.UP * 0.7]
	var backs := [away, away * 0.7 + Vector3.UP * 0.7, -ahead * 0.7 + view * 0.6, Vector3.UP * 0.5 + view * 0.6, view, view, view]
	var smooth := PackedVector3Array(Dragon.Sculpt._smooth(line, 14))
	var length := 0.0
	for i in range(1, smooth.size()):
		length += smooth[i].distance_to(smooth[i - 1])
	_climb = _even(smooth, length)
	_climb_ups.clear()
	for i in _climb.size():
		var f := float(i) / float(_climb.size() - 1) * float(backs.size() - 1)
		var k := mini(int(f), backs.size() - 2)
		_climb_ups.append((backs[k] as Vector3).normalized().lerp((backs[k + 1] as Vector3).normalized(), f - float(k)).normalized())
	_leave_at = [[REAR - 0.1, 0.0], [REAR + 0.2, ring * 0.24], [REAR + 0.62, ring * 0.86], [REAR + 0.8, ring * 1.06], [STRIKE - 0.18, ring + length * 0.72], [STRIKE, ring + length]]


## [param t] seconds after the guard's end (from REAR on; before it the coil draws in).
func leave(t: float) -> void:
	var nose := along(_leave_at, t)
	var ring := SWEEP_R * (_exit - _sweep_from)
	for i in N:
		var s := STEP * float(i)
		var m := nose - s
		if m > ring:
			var at := (m - ring) * 2.0
			var k := mini(int(at), _climb_ups.size() - 1)
			spine[i] = _pick(_climb, m - ring)
			ups[i] = _climb_ups[k]
			continue
		# Uncoiling: each point swings from where it lay out onto the sweep, the head first.
		var w := smoothstep(0.0, 0.34, t - REAR + 0.08 - s * 0.0022)
		var held := _held[i]
		var a := lerpf(held.x, _sweep_from + m / SWEEP_R, w)
		var r := lerpf(held.y, SWEEP_R + sin(m * 0.55) * 0.25, w)
		var y := lerpf(held.z, 1.05 + sin(m * 0.4) * 0.2, w)
		spine[i] = round_at(a, r, y)
		ups[i] = (_held_ups[i] as Vector3).lerp(Vector3(sin(a) * 0.9, 0.75, cos(a) * 0.9), w).normalized()
