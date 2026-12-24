class_name FoxMountModel
extends RefCounted
## จิ้งจอกเก้าหาง's body (MountVisual.build "nine_tail_fox"): the little one of the world boss's
## kind, a cream-white fox with vermilion and gold markings. A shrine rope with tassels
## and a golden bell round its neck, a cushion on its back, and nine tails spread low and wide
## behind it like a bowl, each ending in blue foxfire, so the rider's back stays in sight.
## Skins over formulas as WolfModel's (its _grid, _tube, _fur and _decal draw them): the
## markings lie on the very same skin with crisp edges. Faces +Z, feet on y = 0.

const X := Vector3.RIGHT
const UP := Vector3.UP
const FWD := Vector3.BACK

# Where the moving parts hang.
const HEAD_AT := Vector3(0, 1.63, 0.93)
const FRONT_HIP := Vector3(0.21, 0.84, 0.47)
const HIND_HIP := Vector3(0.24, 0.86, -0.46)
const DOCK := Vector3(0, 1.1, -0.66)
const SEAT := Vector3(0, 1.45, -0.08)
const BELL_AT := Vector3(0, 1.17, 0.95)

# Palette. The sun lights the toon paint up by about a half: the white is painted as a warm
# grey with lilac shadows, so it comes out as cream and not blown out.
const WHITE := Color("b9ad9f")
const WHITE_LOW := Color("9a8695")
const PEACH := Color("c79a86")
const RED := Color("aa2a1c")
const RED_HI := Color("c43e22")
const RED_LOW := Color("741a20")
const PINK := Color("d0707a")
const BLUSH := Color("d86a72")
const INK := Color("2c1626")
const GOLD := Color("cf9226")
const GOLD_HI := Color("e8bd4c")
const GOLD_LOW := Color("965c1c")
const ROPE := Color("c4a469")
const ROPE_LOW := Color("8f6b3c")
const PURPLE := Color("4a3490")
const PURPLE_HI := Color("6a4cb8")
const PURPLE_LOW := Color("2c1f62")
const IRIS := Color("d9791a")
const IRIS_LOW := Color("ffcf3a")
const IRIS_HOT := Color("fff0a0")
const FIRE_EDGE := Color("2468e0")
const FIRE := Color("5cc8ff")
const FIRE_HOT := Color("e6fbff")

## The barrel from the rump to the breast: [z, centre height, half width, up, down]. Deep in
## the chest, tucked up at the waist.
const BODY := [
	[-0.78, 1.04, 0.02, 0.02, 0.02],
	[-0.75, 1.04, 0.14, 0.13, 0.13],
	[-0.66, 1.02, 0.27, 0.25, 0.25],
	[-0.5, 1.0, 0.355, 0.34, 0.31],
	[-0.28, 1.0, 0.365, 0.355, 0.29],
	[-0.02, 1.0, 0.36, 0.355, 0.29],
	[0.22, 1.0, 0.365, 0.38, 0.33],
	[0.44, 1.03, 0.36, 0.42, 0.38],
	[0.6, 1.08, 0.32, 0.41, 0.38],
	[0.73, 1.11, 0.23, 0.31, 0.29],
	[0.8, 1.13, 0.12, 0.16, 0.16],
	[0.83, 1.13, 0.02, 0.02, 0.02],
]
## The legs under the hip: [y, z, half width, half depth]. Slim shanks on small round paws.
const LEG_FRONT := [
	[0.2, 0.0, 0.03, 0.04],
	[0.14, 0.0, 0.1, 0.125],
	[0.0, 0.0, 0.142, 0.17],
	[-0.2, 0.0, 0.126, 0.145],
	[-0.4, 0.0, 0.1, 0.11],
	[-0.58, 0.01, 0.094, 0.102],
	[-0.75, 0.02, 0.1, 0.11],
]
const LEG_HIND := [
	[0.26, 0.0, 0.03, 0.05],
	[0.2, 0.0, 0.12, 0.17],
	[0.04, 0.02, 0.18, 0.265],
	[-0.14, 0.04, 0.172, 0.25],
	[-0.31, 0.02, 0.13, 0.17],
	[-0.46, -0.04, 0.098, 0.115],
	[-0.6, -0.04, 0.094, 0.105],
	[-0.77, 0.0, 0.1, 0.11],
]
## A tail's thickness from the dock to the tip: a slim root, a full brush, a point.
const PLUME := [[0.0, 0.055], [0.1, 0.08], [0.26, 0.15], [0.46, 0.2], [0.64, 0.2], [0.78, 0.155], [0.9, 0.08], [1.0, 0.004]]
const TAILS := 9
const EYE_YAW := 27.0
const EYE_PITCH := -3.0
const EYE_SIZE := 0.138


static func build(v: MountVisual) -> void:
	v.sculpt(v.body, "fox/body", _body)
	v.seat = MeshKit.pivot(v.body, "Seat", SEAT)
	var bell := MeshKit.pivot(v.body, "Bell", BELL_AT)
	v.sculpt(bell, "fox/bell", _bell, false, true)
	v._sway.append([bell, 0.6, 1.3])
	v.head = MeshKit.pivot(v.body, "Head", HEAD_AT)
	v.sculpt(v.head, "fox/head", _head)
	v.blinks(v.sculpt(v.head, "fox/eyes", _eyes_open, true), v.sculpt(v.head, "fox/eyes_shut", _eyes_shut, true))
	for side: float in [-1.0, 1.0]:
		var ear := MeshKit.pivot(v.head, "Ear", _ear_root(side))
		v.sculpt(ear, "fox/ear_" + ("l" if side > 0.0 else "r"), _ear.bind(side))
		v._sway.append([ear, side * 0.9, 0.9])
	for spec: Array in [[FRONT_HIP, 0.0], [FRONT_HIP * Vector3(-1, 1, 1), 0.45], [HIND_HIP, PI], [HIND_HIP * Vector3(-1, 1, 1), PI + 0.45]]:
		var at: Vector3 = spec[0]
		var leg := v._leg(at, spec[1], 0.64)
		if at.z > 0.0:
			v.sculpt(leg, "fox/leg_front", _leg_front)
		else:
			v.sculpt(leg, "fox/leg_hind_" + ("l" if at.x > 0.0 else "r"), _leg_hind.bind(signf(at.x)))
	# Three fans of three tails, each swaying on its own; the foxfire at their tips glows.
	v.tail = MeshKit.pivot(v.body, "Tail", DOCK)
	for fan in 3:
		var pivot := MeshKit.pivot(v.tail, "Fan%d" % fan, Vector3.ZERO)
		v.sculpt(pivot, "fox/tails_%d" % fan, _tails.bind(fan))
		v.sculpt(pivot, "fox/fire_%d" % fan, _fires.bind(fan), true)
		v._sway.append([pivot, float(fan) * 1.9, 1.0])


# ---------------------------------------------------------------------------
# Body
# ---------------------------------------------------------------------------

static func _ring_pt(r: Array, a: float, k := 1.0) -> Vector3:
	var sn := sin(a)
	return Vector3(float(r[2]) * cos(a) * k, float(r[1]) + (float(r[3]) if sn > 0.0 else float(r[4])) * sn * k, float(r[0]))


static func _body_pt(z: float, a: float, k := 1.0) -> Vector3:
	return _ring_pt(MountSculpt.sample(BODY, z), a, k)


## The coat's colour at height `h` (-1 the belly, 1 the spine).
static func _coat(h: float) -> Color:
	return WHITE.lerp(WHITE_LOW, smoothstep(0.1, -0.95, h))


static func _body(s: MountSculpt) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	var tone := PackedColorArray()
	for j in 22:
		tone.append(_coat(sin(TAU * j / 22.0)))
	for i in 18:
		var h := float(i) / 17.0
		var r := MountSculpt.sample(BODY, lerpf(-0.78, 0.83, h - 0.09 * sin(h * TAU)))
		var row := PackedVector3Array()
		for j in 22:
			row.append(_ring_pt(r, TAU * j / 22.0))
		rows.append(row)
		cols.append(tone)
	WolfModel._grid(s, rows, cols, true)
	_neck(s)
	_rope(s)
	_saddle(s)


const NECK_FROM := Vector3(0, 1.1, 0.46)
const NECK_TO := Vector3(0, 1.52, 0.85)


## [the neck's axis, its front].
static func _neck_axes() -> Array[Vector3]:
	var axis := (NECK_TO - NECK_FROM).normalized()
	var front := X.cross(axis).normalized()
	return [axis, front if front.z > 0.0 else -front]


## The neck in its big soft ruff: rows of fur flowing down, longest on the breast.
static func _neck(s: MountSculpt) -> void:
	var ax := _neck_axes()
	var axis := ax[0]
	var front := ax[1]
	var rings := []
	for step: Array in [[0.0, 0.34], [0.3, 0.325], [0.6, 0.29], [1.0, 0.25]]:
		var r := float(step[1])
		rings.append({"c": NECK_FROM.lerp(NECK_TO, float(step[0])), "u": X * r, "w": -front * r, "top": WHITE, "mid": WHITE, "low": WHITE_LOW})
	s.loft(rings, 16)
	for row in 3:
		var count: int = [13, 13, 11][row]
		var c := NECK_FROM.lerp(NECK_TO, [0.16, 0.36, 0.56][row])
		var r: float = [0.33, 0.315, 0.29][row]
		for n in count:
			var a := TAU * (float(n) + 0.5 * float(row % 2)) / float(count)
			var out := X * sin(a) + front * cos(a)
			var f := cos(a)
			var length := lerpf(0.17, 0.38, smoothstep(-0.6, 0.7, f)) * (1.05 + 0.18 * sin(float(n) * 2.4 + float(row)))
			_lock(s, c + out * r * 0.93 + axis * 0.03, (out * 0.46 - axis * 0.9).normalized(), out, -axis * 0.1 - out * 0.4, length, Vector2(0.1, 0.05),
				WHITE_LOW.lerp(WHITE, 0.35), WHITE.lerp(Color.WHITE, 0.12))


## The shrine's rope: two straw strands twisted round the neck, a tassel on each side.
static func _rope(s: MountSculpt) -> void:
	var ax := _neck_axes()
	var axis := ax[0]
	var front := ax[1]
	var mid := NECK_FROM.lerp(NECK_TO, 0.68)
	for strand in 2:
		var path := []
		var tones := []
		for i in 41:
			var a := TAU * float(i) / 40.0
			var out := X * sin(a) + front * cos(a)
			var twist := a * 7.0 + PI * strand
			path.append(mid + out * (0.318 + 0.03 * cos(twist)) + axis * 0.034 * sin(twist))
			tones.append(ROPE.lerp(ROPE_LOW, 0.5 - 0.5 * cos(twist)))
		WolfModel._tube(s, path, [Vector2(0.036, 0.036)], tones, 4, axis)
	for at: float in [-58.0, 58.0]:
		var a := deg_to_rad(at)
		var out := X * sin(a) + front * cos(a)
		_tassel(s, mid + out * 0.36 - axis * 0.03, signf(at), 1.25)


# ---------------------------------------------------------------------------
# Saddle
# ---------------------------------------------------------------------------

## A shell over the back (WolfModel._shell on this barrel): `steps` of [z, half width's growth,
## height's growth] from angle a0 to a1 (degrees; 90 = the spine).
static func _shell(s: MountSculpt, steps: Array, a0: float, a1: float, top: Color, mid: Color, low: Color, sides := 16) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	var tone := PackedColorArray()
	for j in sides + 1:
		var sn := sin(deg_to_rad(lerpf(a0, a1, float(j) / sides)))
		tone.append(low.lerp(mid, clampf(sn * 1.6, 0.0, 1.0)).lerp(top, pow(maxf(sn, 0.0), 3.0)))
	for step: Array in steps:
		var r := MountSculpt.sample(BODY, float(step[0]))
		var row := PackedVector3Array()
		for j in sides + 1:
			var a := deg_to_rad(lerpf(a0, a1, float(j) / sides))
			row.append(Vector3(float(r[2]) * float(step[1]) * cos(a), float(r[1]) + (float(r[3]) if a < PI and a > 0.0 else float(r[4])) * float(step[2]) * sin(a), float(r[0])))
		rows.append(row)
		cols.append(tone)
	WolfModel._grid(s, rows, cols, false)


const CLOTH_BACK := -0.56
const CLOTH_FRONT := 0.27
const CLOTH_LOW := 4.0


## The saddle: a vermilion cloth with a gold cord round it, a foxfire crest on each side and
## tassels at its corners; a plump purple cushion, tied on with a cord and a girth.
static func _saddle(s: MountSculpt) -> void:
	var steps := []
	for i in 10:
		steps.append([lerpf(CLOTH_BACK, CLOTH_FRONT, float(i) / 9.0), 1.05, 1.05])
	_shell(s, steps, CLOTH_LOW, 180.0 - CLOTH_LOW, RED, RED, RED_LOW, 18)
	var cord := []
	for i in 17:
		cord.append(_body_pt(CLOTH_BACK, deg_to_rad(lerpf(CLOTH_LOW, 180.0 - CLOTH_LOW, float(i) / 16.0)), 1.055))
	for i in range(1, 9):
		cord.append(_body_pt(lerpf(CLOTH_BACK, CLOTH_FRONT, float(i) / 9.0), deg_to_rad(180.0 - CLOTH_LOW), 1.055))
	for i in 17:
		cord.append(_body_pt(CLOTH_FRONT, deg_to_rad(lerpf(180.0 - CLOTH_LOW, CLOTH_LOW, float(i) / 16.0)), 1.055))
	for i in range(1, 10):
		cord.append(_body_pt(lerpf(CLOTH_FRONT, CLOTH_BACK, float(i) / 9.0), deg_to_rad(CLOTH_LOW), 1.055))
	WolfModel._tube(s, cord, [Vector2(0.021, 0.021)], [GOLD_HI, GOLD], 5, UP)
	for side: float in [-1.0, 1.0]:
		# The crest: a golden foxfire comma.
		_comma(s, func(q: Vector2, lift: float) -> Vector3:
			var p := _body_pt(-0.4 + q.x, deg_to_rad(24.0) + q.y / 0.36, 1.065 + lift)
			return Vector3(p.x * side, p.y, p.z), Vector3(side * 0.88, 0.46, 0.0), 0.085, 1.0, GOLD_HI, GOLD)
		for z: float in [CLOTH_BACK, CLOTH_FRONT]:
			var p := _body_pt(z, deg_to_rad(CLOTH_LOW), 1.08)
			_tassel(s, Vector3(p.x * side, p.y, p.z), side)
	# The cushion: a pillow pinched at its four corners.
	_shell(s, [[-0.35, 1.02, 1.08], [-0.34, 1.07, 1.17], [-0.29, 1.12, 1.24], [-0.2, 1.13, 1.21], [-0.06, 1.13, 1.18], [0.06, 1.13, 1.2], [0.14, 1.12, 1.24], [0.19, 1.07, 1.17], [0.2, 1.02, 1.08]],
		42.0, 138.0, PURPLE_HI, PURPLE, PURPLE_LOW, 14)
	for z: float in [-0.345, 0.195]:
		var r := MountSculpt.sample(BODY, z)
		var arc := []
		for i in 11:
			var a := deg_to_rad(lerpf(42.0, 138.0, float(i) / 10.0))
			arc.append(Vector3(float(r[2]) * 1.09 * cos(a), float(r[1]) + float(r[3]) * 1.16 * sin(a), z))
		WolfModel._tube(s, arc, [Vector2(0.018, 0.018)], [GOLD, GOLD_HI, GOLD_HI, GOLD], 5, FWD)
	# The girth: a twisted straw rope under the belly.
	var girth := []
	var tones := []
	for i in 25:
		var a := deg_to_rad(lerpf(178.0, 362.0, float(i) / 24.0))
		girth.append(_body_pt(0.05, a, 1.045))
		tones.append(ROPE if i % 2 == 0 else ROPE_LOW)
	WolfModel._tube(s, girth, [Vector2(0.034, 0.026)], tones, 5, FWD)


## A gold bead and a vermilion tassel hanging from `c`, `k` times the saddle's.
static func _tassel(s: MountSculpt, c: Vector3, side: float, k := 1.0) -> void:
	s.blob(c + Vector3(side * 0.01, -0.03, 0) * k, X * 0.024 * k, UP * 0.026 * k, FWD * 0.024 * k, GOLD_HI, GOLD, 7, 4)
	s.tube([c + Vector3(side * 0.012, -0.045, 0) * k, c + Vector3(side * 0.016, -0.08, 0) * k, c + Vector3(side * 0.02, -0.17, 0) * k, c + Vector3(side * 0.02, -0.172, 0) * k],
		[Vector2.ONE * 0.014 * k, Vector2.ONE * 0.026 * k, Vector2.ONE * 0.034 * k, Vector2.ONE * 0.004 * k], [RED_LOW, RED, RED_HI, RED_LOW], 7, X)


## The mark the fox wears (a flame bent like a comma), `size` half its height; `place` takes
## (Vector2, lift).
static func _comma(s: MountSculpt, place: Callable, out: Vector3, size: float, mirror: float, top: Color, low: Color, edge := Color.TRANSPARENT) -> void:
	var poly := PackedVector2Array()
	# A round head low on one side, its tail swept up and over to a point.
	for i in 11:
		var a := deg_to_rad(lerpf(35.0, -205.0, float(i) / 10.0))
		poly.append(Vector2(-0.1 + 0.5 * cos(a), -0.45 + 0.5 * sin(a)))
	poly.append_array([Vector2(-0.5, 0.12), Vector2(-0.16, 0.62), Vector2(0.5, 1.0), Vector2(0.18, 0.5), Vector2(0.16, 0.14)])
	for i in poly.size():
		poly[i] = Vector2(poly[i].x * mirror, poly[i].y) * size
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	if edge.a > 0.0:
		for shape: PackedVector2Array in Geometry2D.offset_polygon(poly, 0.16 * size, Geometry2D.JOIN_ROUND):
			WolfModel._decal(s, shape, func(q: Vector2) -> Vector3: return place.call(q, 0.0), out, edge, edge, 2)
	WolfModel._decal(s, poly, func(q: Vector2) -> Vector3: return place.call(q, 0.006), out, top, low, 2)


## The bell under the chin (it swings): round and golden with its slit, a red bow above it.
static func _bell(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		s.blob(Vector3(side * 0.07, 0.0, 0.01), Vector3(side * 0.06, 0.018, 0), Vector3(-0.012, 0.045, 0), FWD * 0.03, RED_HI, RED, 10, 5)
		s.tube([Vector3(side * 0.02, -0.01, 0.0), Vector3(side * 0.05, -0.08, 0.015), Vector3(side * 0.085, -0.14, 0.01)], [Vector2(0.02, 0.01), Vector2(0.028, 0.01), Vector2(0.034, 0.008)], [RED, RED_LOW], 6, FWD)
	s.blob(Vector3(0, 0, 0.02), X * 0.032, UP * 0.036, FWD * 0.03, RED_HI, RED_LOW, 8, 4)
	s.blob(Vector3(0, -0.115, 0.02), X * 0.092, UP * 0.088, FWD * 0.086, GOLD_HI, GOLD, 16, 10)
	var band := []
	for i in 17:
		var a := TAU * float(i) / 16.0
		band.append(Vector3(cos(a) * 0.095, -0.118, 0.02 + sin(a) * 0.089))
	WolfModel._tube(s, band, [Vector2(0.011, 0.011)], [GOLD_HI], 5, UP)
	s.blob(Vector3(0, -0.155, 0.093), X * 0.017, UP * 0.017, FWD * 0.012, INK, INK, 8, 4)
	WolfModel._tube(s, [Vector3(0, -0.155, 0.1), Vector3(0, -0.2, 0.052)], [Vector2(0.008, 0.008)], [INK], 5, FWD)


# ---------------------------------------------------------------------------
# Legs
# ---------------------------------------------------------------------------

static func _leg_front(s: MountSculpt) -> void:
	_leg(s, LEG_FRONT, -FRONT_HIP.y)


static func _leg_hind(s: MountSculpt, side: float) -> void:
	_leg(s, LEG_HIND, -HIND_HIP.y)
	for n in 3:
		var y := 0.0 - 0.1 * float(n)
		var k := MountSculpt.sample(LEG_HIND, y)
		var x := (float(n % 2) - 0.5) * 0.08
		WolfModel._fur(s, Vector3(x, y, float(k[1]) - float(k[3]) * 0.85), Vector3(0, -0.8, -0.6).normalized(), Vector3(0, 0.3, -1), Vector3(0, -0.2, 0.3), 0.22, Vector2(0.075, 0.045), WHITE_LOW, WHITE)
	# The vermilion mark on the thigh, edged in gold.
	_comma(s, func(q: Vector2, lift: float) -> Vector3:
		var y := -0.03 + q.y
		var k := MountSculpt.sample(LEG_HIND, y)
		var wide := 0.01 + lift
		var across := clampf(q.x / (float(k[3]) + wide), -0.95, 0.95)
		return Vector3(side * (float(k[2]) + wide) * sqrt(1.0 - across * across), y, float(k[1]) + q.x), X * side, 0.13, -1.0, RED_HI, RED, GOLD)


## A slim leg in a ragged vermilion sock with a golden anklet, its sole at `ground`.
static func _leg(s: MountSculpt, keys: Array, ground: float) -> void:
	var top := float(keys[0][0])
	var low := float(keys[keys.size() - 1][0])
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 11:
		var y := lerpf(top, low, float(i) / 10.0)
		var k := MountSculpt.sample(keys, y)
		var tone := WHITE.lerp(WHITE_LOW, 0.75 * smoothstep(0.1, -0.35, y))
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 14:
			var a := -TAU * j / 14.0
			row.append(Vector3(float(k[2]) * cos(a), y, float(k[1]) + float(k[3]) * sin(a)))
			col.append(tone)
		rows.append(row)
		cols.append(col)
	WolfModel._grid(s, rows, cols, true)
	rows = []
	cols = []
	for i in 6:
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 18:
			var a := -TAU * j / 18.0
			var y := lerpf(ground + 0.36 + (0.06 if j % 2 == 0 else -0.035), ground + 0.09, float(i) / 5.0)
			var k := MountSculpt.sample(keys, maxf(y, low))
			var grow := 0.97 if i == 0 else (0.95 if i == 5 else 1.1)
			row.append(Vector3(float(k[2]) * grow * cos(a), y - (0.0 if i > 0 else 0.012), float(k[1]) + float(k[3]) * grow * sin(a)))
			col.append(RED_HI.lerp(RED, 0.2 * i))
		rows.append(row)
		cols.append(col)
	WolfModel._grid(s, rows, cols, true)
	var at := ground + 0.2
	var k := MountSculpt.sample(keys, at)
	var ring := []
	for i in 15:
		var a := TAU * float(i) / 14.0
		ring.append(Vector3(cos(a) * (float(k[2]) * 1.1 + 0.012), at, float(k[1]) + sin(a) * (float(k[3]) * 1.1 + 0.012)))
	WolfModel._tube(s, ring, [Vector2(0.02, 0.02)], [GOLD_HI, GOLD], 5, UP)
	_paw(s, ground)


## The paw: a small soft loaf with three toes, pink pads under it.
static func _paw(s: MountSculpt, ground: float) -> void:
	var c := Vector3(0, ground + 0.09, 0.05)
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 9:
		var phi := PI * float(i) / 8.0
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 18:
			var a := -TAU * j / 18.0
			var d := Vector3(cos(a) * sin(phi), cos(phi), sin(a) * sin(phi))
			var toe := maxf(d.z, 0.0) * (0.5 + 0.5 * cos(atan2(d.x, maxf(d.z, 0.001)) * 6.6)) * sin(phi)
			var p := Vector3(d.x * (0.142 + 0.012 * toe), d.y * (0.11 if d.y > 0.0 else 0.115), d.z * (0.172 + 0.028 * toe))
			p.y = maxf(p.y, -0.09)
			row.append(c + p)
			col.append(RED_HI.lerp(RED_LOW, smoothstep(0.5, -0.9, d.y)))
		rows.append(row)
		cols.append(col)
	WolfModel._grid(s, rows, cols, true)
	for side: float in [-1.0, 1.0]:
		var line := []
		for i in 5:
			var e := deg_to_rad(lerpf(52.0, 4.0, float(i) / 4.0))
			line.append(c + Vector3(side * (0.038 + 0.012 * cos(e)), sin(e) * 0.11, cos(e) * 0.17))
		WolfModel._tube(s, line, [Vector2(0.004, 0.004), Vector2(0.008, 0.006), Vector2(0.008, 0.006), Vector2(0.004, 0.004)], [RED_LOW.darkened(0.3)], 5, FWD)
	for pad: Array in [[0.0, -0.035, 0.062, 0.046], [-0.068, 0.06, 0.025, 0.029], [0.0, 0.09, 0.027, 0.029], [0.068, 0.06, 0.025, 0.029]]:
		var poly := PackedVector2Array()
		for i in 10:
			var a := TAU * i / 10.0
			poly.append(Vector2(float(pad[0]) + cos(a) * float(pad[2]), float(pad[1]) + sin(a) * float(pad[3])))
		WolfModel._decal(s, poly, func(q: Vector2) -> Vector3: return c + Vector3(q.x, -0.094, q.y), Vector3.DOWN, PINK, PINK, 1)


# ---------------------------------------------------------------------------
# Tails
# ---------------------------------------------------------------------------

## The middle line of tail n (0..8, from the fox's right to its left) at `t`: out from the dock
## in two layers, the odd four above and the even five below, so each is seen by itself. The
## outer ones reach wide and curl up, the middle ones trail low behind the saddle.
static func _tail_mid(n: int, t: float) -> Vector3:
	var u := float(n - TAILS / 2) / float(TAILS / 2)
	var wide := absf(u)
	var above := n % 2 == 1
	var yaw := u * deg_to_rad(88.0 if above else 82.0)
	var out := Vector3(sin(yaw), 0, -cos(yaw))
	var reach := lerpf(0.98, 1.14, wide) if above else lerpf(1.12, 1.22, wide)
	var rise := (lerpf(-0.08, 0.86, wide) if above else lerpf(-0.24, 0.46, wide * wide))
	# A dip out of the dock, a long sweep, the tip curling up.
	var lift := 0.2 * sin(t * PI * 0.5) - (0.2 if above else 0.26) * sin(t * PI) + rise * pow(t, 1.7) + 0.14 * pow(t, 5.0)
	return out * reach * (t - 0.12 * t * t * t) + UP * lift


## Tail n's ring at `t`: centre and two half axes, their length its thickness there.
static func _tail_ring(n: int, t: float) -> Array[Vector3]:
	var a := _tail_mid(n, maxf(t - 0.03, 0.0))
	var b := _tail_mid(n, minf(t + 0.03, 1.0))
	var dir := (b - a).normalized()
	var side := dir.cross(UP).normalized()
	var r := float(MountSculpt.sample(PLUME, t)[1])
	return [_tail_mid(n, t), side * r, side.cross(dir).normalized() * r]


static func _tail_pt(r: Array[Vector3], a: float, k := 1.0) -> Vector3:
	return r[0] + (r[1] * cos(a) + r[2] * sin(a)) * k


static func _tails(s: MountSculpt, fan: int) -> void:
	for n in range(fan * 3, fan * 3 + 3):
		_tail(s, n)


static func _tail(s: MountSculpt, n: int) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 9:
		var t := 0.84 * float(i) / 8.0
		var r := _tail_ring(n, t)
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 12:
			var a := TAU * j / 12.0
			var swell := absf(sin(a * 2.0 + t * 4.0))
			row.append(_tail_pt(r, a, 0.92 + 0.12 * swell))
			col.append(WHITE_LOW.lerp(WHITE, smoothstep(-0.7, 0.5, sin(a)) * (0.7 + 0.3 * swell)))
		rows.append(row)
		cols.append(col)
	WolfModel._grid(s, rows, cols, true)
	# A vermilion sleeve with a ragged edge under the foxfire.
	rows = []
	cols = []
	for i in 4:
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 16:
			var a := TAU * j / 16.0
			var t := lerpf(0.735 + (0.03 if j % 2 == 0 else -0.03), 0.87, float(i) / 3.0)
			var r := _tail_ring(n, t)
			row.append(_tail_pt(r, a, (0.96 if i == 0 else 1.1) + 0.06 * absf(sin(a * 2.0 + t * 4.0))))
			col.append(RED.lerp(RED_HI, 0.5 + 0.5 * sin(a)).lerp(RED_LOW, 0.25 * float(i) / 3.0))
		rows.append(row)
		cols.append(col)
	WolfModel._grid(s, rows, cols, true)
	# Locks standing off the brush: a fluffy, uneven outline.
	for ring in 3:
		var t: float = [0.2, 0.38, 0.54][ring]
		var r := _tail_ring(n, t)
		var along := (_tail_mid(n, t + 0.1) - r[0]).normalized()
		var count: int = [4, 5, 5][ring]
		for k in count:
			var stray := sin(float(k) * 2.7 + float(ring) * 4.1 + float(n))
			var a := TAU * (float(k) + 0.5 * float(ring) + 0.16 * stray) / float(count)
			var out := r[1] * cos(a) + r[2] * sin(a)
			var big := out.length()
			_lock(s, r[0] + out * 0.8, (along + out.normalized() * 0.42).normalized(), out.normalized(), -out.normalized() * 0.28, big * (1.7 + 0.25 * stray), Vector2(big * 0.48, big * 0.22), WHITE_LOW, WHITE)


## WolfModel._fur with fewer sides (there are over a hundred of them).
static func _lock(s: MountSculpt, root: Vector3, dir: Vector3, n: Vector3, fall: Vector3, length: float, size: Vector2, from: Color, to: Color) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in 4:
		var h: float = [0.0, 0.35, 0.72, 1.0][i]
		path.append(root + (dir + fall * h) * length * h)
		radii.append(size * [0.8, 1.0, 0.55, 0.02][i])
		tones.append(from.lerp(to, h))
	WolfModel._tube(s, path, radii, tones, 4, n)


static func _fires(s: MountSculpt, fan: int) -> void:
	for n in range(fan * 3, fan * 3 + 3):
		_fire(s, n)


## The foxfire at a tail's tip: one soft flame, deep blue at its ragged edge, white-hot at its
## heart, bending over at the point.
static func _fire(s: MountSculpt, n: int) -> void:
	var dir := (_tail_mid(n, 1.0) - _tail_mid(n, 0.9)).normalized()
	var bend := Vector3(-signf(float(n - TAILS / 2) + 0.1), 0.0, 0.0)
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 9:
		var h := float(i) / 8.0
		var row := PackedVector3Array()
		var col := PackedColorArray()
		var wide := 0.148 * (sin(PI * pow(lerpf(0.34, 1.0, h), 0.8)) + 0.16 * (1.0 - h)) + 0.002
		var r := _tail_ring(n, 0.82)
		var c := _tail_mid(n, 0.84) + (dir + UP * 0.4 * h) * 0.34 * h + bend * 0.09 * sin(h * PI * 1.5) * h
		for j in 12:
			var a := TAU * j / 12.0
			var fray := (0.035 if j % 2 == 0 else -0.035) * (1.0 - h) * (1.0 - h)
			row.append(c + dir * fray + (r[1].normalized() * cos(a) + r[2].normalized() * sin(a)) * wide * (1.0 + 0.08 * cos(a * 3.0 + h * 4.0)))
			col.append(FIRE_EDGE.lerp(FIRE, smoothstep(0.05, 0.55, h)).lerp(FIRE_HOT, smoothstep(0.45, 0.95, h)))
		rows.append(row)
		cols.append(col)
	WolfModel._grid(s, rows, cols, true)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------

## The head's skin in direction `d` from its middle: a wide skull, a neat pointed muzzle,
## broad cheeks.
static func _head_pt(d: Vector3) -> Vector3:
	var p := d / sqrt(d.x * d.x / 0.228 + d.y * d.y / 0.166 + d.z * d.z / 0.17)
	var side := 1.0 if d.x >= 0.0 else -1.0
	var muzzle := exp(-(d - Vector3(0, -0.3, 0.95)).length_squared() / 0.095)
	var nose := exp(-(d - Vector3(0, -0.24, 0.97)).length_squared() / 0.02)
	var cheek := smoothstep(0.0, 0.25, absf(d.x)) * exp(-(d - Vector3(side * 0.78, -0.4, 0.45)).length_squared() / 0.2)
	# The chin tucks in under the muzzle.
	var chin := exp(-(d - Vector3(0, -0.8, 0.55)).length_squared() / 0.12)
	return p + Vector3(d.x * 0.02, -0.012, 0.15) * muzzle + Vector3(0, 0.004, 0.035) * nose + Vector3(side * 0.06, -0.012, 0.0) * cheek + Vector3(0, 0.035, -0.02) * chin


static func _face(yaw: float, pitch: float, lift := 0.0) -> Vector3:
	var d := WolfModel._dir(yaw, pitch)
	return _head_pt(d) + d * lift


static func _head(s: MountSculpt) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 23:
		var th := PI * (1.0 - float(i) / 22.0)
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 32:
			var a := TAU * j / 32.0
			var d := Vector3(sin(th) * cos(a), sin(th) * sin(a), cos(th))
			row.append(_head_pt(d))
			var tone := WHITE.lerp(WHITE_LOW, maxf(smoothstep(-0.35, -0.95, d.y), 0.6 * smoothstep(0.1, -0.9, d.z)))
			# A blush on each cheek.
			var b := Vector2((absf(d.x) - 0.7) / 0.2, (d.y + 0.36) / 0.14).length_squared()
			col.append(tone.lerp(BLUSH, exp(-b) * smoothstep(0.1, 0.4, d.z)))
		rows.append(row)
		cols.append(col)
	WolfModel._grid(s, rows, cols, true)
	_muzzle(s)
	_paint(s)
	for side: float in [-1.0, 1.0]:
		# Cheek fur, sweeping out and back to points.
		for tuft: Array in [[88.0, 6.0, 0.24, 0.08, 0.2], [92.0, -12.0, 0.34, 0.1, 0.02], [84.0, -30.0, 0.36, 0.105, -0.26], [68.0, -46.0, 0.28, 0.09, -0.62]]:
			var d := WolfModel._dir(side * float(tuft[0]), float(tuft[1]))
			WolfModel._fur(s, _head_pt(d) * 0.88, Vector3(side * 0.92, float(tuft[4]), -0.34).normalized(), Vector3(side * 0.3, 0.2, 0.95), Vector3(0, 0.12, -0.2), tuft[2], Vector2(tuft[3], 0.055), WHITE_LOW.lerp(WHITE, 0.3), WHITE.lerp(Color.WHITE, 0.1))
	# The forelock between the ears.
	for lock: Array in [[0.0, 0.26, 0.0], [-22.0, 0.19, -0.4], [22.0, 0.2, 0.4]]:
		var d := WolfModel._dir(float(lock[0]), 68.0)
		WolfModel._fur(s, _head_pt(d) * 0.93, Vector3(float(lock[2]), 0.8, 0.35).normalized(), Vector3(0, 0.3, 1), Vector3(0, 0.1, -0.9), lock[1], Vector2(0.075, 0.05), WHITE, WHITE.lerp(Color.WHITE, 0.15))


## A brush stroke of face paint through `pts` (yaw, pitch in degrees), `w` its widest half
## width in degrees, thin at both ends.
static func _stroke(s: MountSculpt, pts: Array, w: float, tone: Color, to: Color, lift := 0.008) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	var steps := 9
	var last := pts.size() - 1
	for i in steps + 1:
		var h := float(i) / steps * last
		var k := mini(int(h), last - 1)
		var p: Vector2 = (pts[k] as Vector2).cubic_interpolate(pts[k + 1], pts[maxi(k - 1, 0)], pts[mini(k + 2, last)], h - k)
		var q: Vector2 = (pts[k] as Vector2).cubic_interpolate(pts[k + 1], pts[maxi(k - 1, 0)], pts[mini(k + 2, last)], minf(h - k + 0.05, 1.0))
		if q.distance_squared_to(p) < 0.0001:
			q = p + (p - ((pts[last - 1]) as Vector2)) * 0.05
		var side := (q - p).normalized().orthogonal() * w * maxf(sin(PI * (0.06 + 0.9 * float(i) / steps)), 0.04)
		rows.append(PackedVector3Array([_face(p.x - side.x, p.y - side.y, lift - 0.004), _face(p.x, p.y, lift + 0.002), _face(p.x + side.x, p.y + side.y, lift - 0.004)]))
		var c := tone.lerp(to, float(i) / steps)
		cols.append(PackedColorArray([c, c, c]))
	var base := s.norms.size()
	WolfModel._grid(s, rows, cols, false)
	for i in range(base, s.norms.size()):
		s.norms[i] = s.verts[i].normalized()


## The shrine fox's face paint: a flame on the forehead with a golden heart, a dot on each
## brow, a wing from each eye and two whisker strokes on each cheek.
static func _paint(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		_stroke(s, [Vector2(side * 45, 1), Vector2(side * 56, 8), Vector2(side * 63, 21)], 3.6, RED, RED_HI)
		_stroke(s, [Vector2(side * 14, -13), Vector2(side * 9, -4), Vector2(side * 8, 6)], 2.0, RED, RED_HI)
		_stroke(s, [Vector2(side * 50, -27), Vector2(side * 62, -25), Vector2(side * 74, -17)], 2.3, RED_HI, RED)
		_stroke(s, [Vector2(side * 48, -36), Vector2(side * 60, -36), Vector2(side * 71, -30)], 2.0, RED_HI, RED)
		_dot(s, side * 25.0, 27.0, 5.2, 4.0, RED)
	# The flame: three tongues.
	_stroke(s, [Vector2(-3, 17), Vector2(-9, 28), Vector2(-7, 40)], 3.0, RED, RED_HI)
	_stroke(s, [Vector2(3, 17), Vector2(9, 28), Vector2(7, 40)], 3.0, RED, RED_HI)
	_stroke(s, [Vector2(0, 13), Vector2(0, 30), Vector2(0, 52)], 5.0, RED, RED_HI, 0.012)
	_stroke(s, [Vector2(0, 19), Vector2(0, 29), Vector2(0, 41)], 2.4, GOLD_HI, GOLD_HI, 0.017)


## A small oval of paint on the head's skin (degrees).
static func _dot(s: MountSculpt, yaw: float, pitch: float, rx: float, ry: float, tone: Color, lift := 0.008) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 3:
		var h := 1.0 - float(i) / 2.0
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 14:
			var a := -TAU * j / 14.0
			row.append(_face(yaw + cos(a) * rx * h, pitch + sin(a) * ry * h, -0.004 if i == 0 else lift))
			col.append(tone)
		rows.append(row)
		cols.append(col)
	WolfModel._grid(s, rows, cols, true)


## The small dark nose and the smile under it, a tiny tongue showing.
static func _muzzle(s: MountSculpt) -> void:
	var c := _face(0, -12.0)
	s.blob(c + Vector3(0, 0.004, -0.004), X * 0.062, UP * 0.042, FWD * 0.036, Color("4a2c44"), INK, 14, 7)
	var fall := []
	for i in 3:
		fall.append(_face(0, lerpf(-17.0, -24.5, float(i) / 2.0), 0.007))
	WolfModel._tube(s, fall, [Vector2(0.007, 0.007)], [INK], 5, FWD)
	for side: float in [-1.0, 1.0]:
		var path := []
		var radii := []
		for i in 9:
			var h := float(i) / 8.0
			path.append(_face(side * 20.0 * h, -24.5 - 5.0 * sin(h * PI * 0.72) + 4.5 * h * h, 0.008))
			radii.append(Vector2.ONE * (0.009 * sin(PI * (0.25 + 0.68 * h))))
		WolfModel._tube(s, path, radii, [INK], 5, FWD)
	var mouth := PackedVector2Array()
	for i in 9:
		var x := lerpf(-7.5, 7.5, float(i) / 8.0)
		mouth.append(Vector2(x, -24.9 - 5.0 * sin(absf(x) / 20.0 * PI * 0.72)))
	for i in 9:
		var a := PI * float(i + 1) / 10.0
		mouth.append(Vector2(7.5 * cos(a), -28.0 - 8.0 * sin(a)))
	WolfModel._decal(s, mouth, func(q: Vector2) -> Vector3: return _face(q.x, q.y, 0.009), Vector3(0, -0.3, 0.95), Color("8a2a44"), Color("6a1c38"), 2)
	var tongue := PackedVector2Array()
	for i in 12:
		var a := TAU * float(i) / 12.0
		tongue.append(Vector2(cos(a) * 4.6, -33.0 + sin(a) * 2.6))
	WolfModel._decal(s, tongue, func(q: Vector2) -> Vector3: return _face(q.x, q.y, 0.013), Vector3(0, -0.3, 0.95), BLUSH, BLUSH, 2)


## The head's skin `q` metres from the middle of an eye, the eye tilted up at its outer end.
static func _on_eye(side: float, q: Vector2, lift: float) -> Vector3:
	q.y += q.x * side * 0.22
	return _face(side * EYE_YAW + rad_to_deg(q.x / 0.43), EYE_PITCH + rad_to_deg(q.y / 0.42), lift)


static func _oval(s: MountSculpt, side: float, at: Vector2, size: Vector2, lift: float, top: Color, low: Color, sides := 26) -> void:
	var base := s.verts.size()
	s.verts.append(_on_eye(side, at, lift))
	s.norms.append(FWD)
	s.cols.append(low.lerp(top, 0.5))
	for ring in 2:
		for j in sides:
			var a := TAU * j / float(sides)
			var r := 0.5 + 0.5 * ring
			s.verts.append(_on_eye(side, at + Vector2(cos(a) * size.x, sin(a) * size.y) * r, lift))
			s.norms.append(FWD)
			s.cols.append(low.lerp(top, 0.5 + 0.5 * sin(a) * r))
	for j in sides:
		var k := (j + 1) % sides
		var ring := base + 1 + sides
		s.idx.append_array([base, base + 1 + k, base + 1 + j, base + 1 + j, base + 1 + k, ring + j, base + 1 + k, ring + k, ring + j])


## Big golden eyes: a dark lash with a flick, the iris glowing from below, two highlights.
static func _eyes_open(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var e := EYE_SIZE
		_oval(s, side, Vector2(0, 0.012), Vector2(e * 0.92, e * 1.04), 0.012, INK, INK)
		var poly := PackedVector2Array()
		for p: Vector2 in [Vector2(0.07, 0.095), Vector2(0.175, 0.105), Vector2(0.11, 0.03)]:
			poly.append(Vector2(p.x * side, p.y))
		WolfModel._decal(s, poly, func(q: Vector2) -> Vector3: return _on_eye(side, q, 0.012), FWD, INK, INK)
		_oval(s, side, Vector2(0, -0.008), Vector2(e * 0.79, e * 0.9), 0.016, IRIS, IRIS_LOW)
		_oval(s, side, Vector2(0, -0.058), Vector2(e * 0.57, e * 0.44), 0.019, IRIS_LOW, IRIS_HOT)
		_oval(s, side, Vector2(0, 0.008), Vector2(e * 0.4, e * 0.56), 0.022, INK, Color("6a2a18"))
		_oval(s, side, Vector2(0.034, 0.056), Vector2(e * 0.29, e * 0.3), 0.026, Color.WHITE, Color.WHITE, 14)
		_oval(s, side, Vector2(-0.036, -0.056), Vector2(e * 0.14, e * 0.15), 0.026, Color.WHITE, Color.WHITE, 14)
	_nose_light(s)


static func _eyes_shut(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var arc := []
		var radii := []
		for i in 11:
			var h := float(i) / 5.0 - 1.0
			arc.append(_on_eye(side, Vector2(h * 0.115, 0.03 - 0.07 * h * h), 0.013))
			radii.append(Vector2.ONE * (0.015 * sqrt(maxf(1.0 - h * h * 0.88, 0.1))))
		WolfModel._tube(s, arc, radii, [INK], 6, FWD)
	_nose_light(s)


static func _nose_light(s: MountSculpt) -> void:
	s.dome(_face(0, -12.0) + Vector3(0.02, 0.03, 0.026), Vector3(0.1, 0.6, 1), UP, 0.014, 0.009, 0.004, Color.WHITE, Color.WHITE, 8, 1)


# ---------------------------------------------------------------------------
# Ears
# ---------------------------------------------------------------------------

static func _ear_root(side: float) -> Vector3:
	return _face(side * 52.0, 47.0) * 0.9


## A tall ear leaning out: a cupped leaf, cream behind with a vermilion tip, coral within
## behind cream fluff; the left one wears a golden ring.
static func _ear(s: MountSculpt, side: float) -> void:
	var up := Vector3(side * 0.42, 0.9, -0.06).normalized()
	var out := Vector3(side * 0.5, 0.0, 1.0)
	out = (out - up * out.dot(up)).normalized()
	var across := up.cross(out).normalized()
	var shape := [[0.0, 0.12, 0.09], [0.1, 0.175, 0.09], [0.28, 0.2, 0.075], [0.52, 0.165, 0.056], [0.78, 0.09, 0.036], [0.93, 0.034, 0.02], [1.0, 0.003, 0.003]]
	var tall := 0.58
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	var inner: Array[PackedVector3Array] = []
	var pink: Array[PackedColorArray] = []
	for i in 14:
		# (Two rings close together where the vermilion tip starts: a crisp edge.)
		var h: float = [0.0, 0.08, 0.16, 0.26, 0.36, 0.46, 0.56, 0.61, 0.62, 0.7, 0.8, 0.88, 0.95, 1.0][i]
		var k := MountSculpt.sample(shape, h)
		var wide := float(k[1])
		var deep := float(k[2])
		var c := up * tall * h + out * 0.06 * h * h
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 16:
			var a := TAU * j / 16.0
			var sn := sin(a)
			row.append(c + across * cos(a) * wide + out * (deep * (0.35 * sn - 0.675 * sn * sn) if sn > 0.0 else deep * sn))
			col.append(WHITE_LOW.lerp(WHITE, smoothstep(0.0, 0.3, h)) if i < 8 else RED.lerp(RED_HI, h * 0.6))
		rows.append(row)
		cols.append(col)
		if h <= 0.88:
			row = PackedVector3Array()
			col = PackedColorArray()
			for j in 9:
				var x := 1.0 - float(j) / 4.0
				var w := x * 0.74
				var sn := sqrt(1.0 - w * w)
				row.append(c + across * w * wide * smoothstep(0.97, 0.6, h) + out * (deep * (0.35 * sn - 0.675 * (1.0 - w * w)) + (0.008 if absf(x) < 0.99 else -0.004)))
				col.append(PINK.lerp(RED_HI, 0.7 * smoothstep(0.35, 0.95, h)).lerp(PEACH, 0.3 * absf(x)))
			inner.append(row)
			pink.append(col)
	WolfModel._grid(s, rows, cols, true)
	WolfModel._grid(s, inner, pink, false)
	for n in 3:
		var x := float(n) - 1.0
		WolfModel._fur(s, up * 0.05 + across * x * 0.08 + out * 0.03, (up + across * x * 0.25 + out * 0.2).normalized(), out, -out * 0.3, 0.27 - absf(x) * 0.06, Vector2(0.05, 0.026), WHITE_LOW.lerp(WHITE, 0.5), WHITE.lerp(Color.WHITE, 0.15))
	if side > 0.0:
		var hoop := []
		var at := up * tall * 0.36 + across * -0.185 * (1.0 if across.x < 0.0 else -1.0)
		for i in 13:
			var a := TAU * float(i) / 12.0
			hoop.append(at + X * cos(a) * 0.045 + UP * (sin(a) * 0.045 - 0.03))
		WolfModel._tube(s, hoop, [Vector2(0.011, 0.011)], [GOLD_HI, GOLD], 5, FWD)
