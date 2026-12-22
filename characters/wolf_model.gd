class_name WolfModel
extends RefCounted
## หมาป่าสายฟ้า's body (MountVisual.build): a storm-blue wolf pup grown big enough to ride.
## Every part is a skin over a formula (_body_pt, _leg_pt, _head_pt, _tail_pt), so the
## markings (cream face and belly, socks, lightning bolts) are laid on the very same skin
## with crisp edges instead of being blurred into the vertices. Faces +Z, feet on y = 0.

const X := Vector3.RIGHT
const UP := Vector3.UP
const FWD := Vector3.BACK

# Where the moving parts hang.
const HEAD_AT := Vector3(0, 1.6, 0.98)
const FRONT_HIP := Vector3(0.25, 0.8, 0.5)
const HIND_HIP := Vector3(0.29, 0.84, -0.48)
const DOCK := Vector3(0, 1.12, -0.74)
const SEAT := Vector3(0, 1.45, -0.08)
const CHARM_AT := Vector3(0, 1.14, 1.06)

# Palette. The sun lights the toon paint up by about a half: the creams are painted as pale
# blue-greys and the blues a shade deep, so they come out icy and rich instead of blown out.
const INDIGO := Color("1b1e58")
const ROYAL := Color("2a43a0")
const STORM := Color("3f61bd")
const SKY := Color("6f98e2")
const CREAM := Color("b2bcd4")
const CREAM_LOW := Color("8296cb")
const PINK := Color("bd7699")
const PINK_DEEP := Color("ad609c")
const BLUSH := Color("d97f9d")
const INK := Color("1f1838")
const GOLD := Color("cf9226")
const GOLD_HI := Color("e8bd4c")
const GOLD_LOW := Color("965c1c")
const NAVY := Color("26317e")
const NAVY_LOW := Color("171c50")
const CRIMSON := Color("8c1c34")
const CRIMSON_LOW := Color("5c1230")
const LEATHER := Color("6e3c26")
const LEATHER_TOP := Color("935a36")
const LEATHER_LOW := Color("4a271e")
const AMBER := Color("ffb21f")
const AMBER_LOW := Color("c4560f")
const AMBER_HOT := Color("ffe978")
const BOLT := Color("ffd92e")
const BOLT_HOT := Color("fff7a8")
const BOLT_EDGE := Color("f09a1a")

## The barrel from the rump to the breast: [z, centre height, half width, up, down].
const BODY := [
	[-0.84, 1.0, 0.02, 0.02, 0.02],
	[-0.81, 1.0, 0.15, 0.14, 0.15],
	[-0.72, 0.99, 0.29, 0.27, 0.28],
	[-0.55, 0.98, 0.39, 0.36, 0.36],
	[-0.3, 0.97, 0.41, 0.38, 0.36],
	[0.0, 0.97, 0.41, 0.385, 0.35],
	[0.25, 0.98, 0.42, 0.41, 0.36],
	[0.48, 1.02, 0.42, 0.45, 0.4],
	[0.66, 1.07, 0.38, 0.44, 0.41],
	[0.8, 1.1, 0.28, 0.34, 0.32],
	[0.88, 1.12, 0.14, 0.17, 0.17],
	[0.91, 1.12, 0.02, 0.02, 0.02],
]
## The legs under the hip: [y, z, half width, half depth].
const LEG_FRONT := [
	[0.2, 0.0, 0.03, 0.04],
	[0.14, 0.0, 0.11, 0.14],
	[0.0, 0.0, 0.165, 0.2],
	[-0.2, 0.0, 0.155, 0.18],
	[-0.4, 0.0, 0.132, 0.145],
	[-0.56, 0.01, 0.13, 0.14],
	[-0.7, 0.02, 0.13, 0.14],
]
const LEG_HIND := [
	[0.26, 0.0, 0.03, 0.05],
	[0.2, 0.0, 0.12, 0.17],
	[0.04, 0.02, 0.2, 0.28],
	[-0.14, 0.04, 0.2, 0.275],
	[-0.3, 0.02, 0.16, 0.2],
	[-0.44, -0.03, 0.128, 0.145],
	[-0.58, -0.03, 0.128, 0.14],
	[-0.74, 0.0, 0.13, 0.14],
]
## The tail from the dock to the tip: [along, x, y, z, radius] (the dock's space).
const TAIL := [
	[0.0, 0.0, -0.03, 0.12, 0.1],
	[0.14, 0.0, -0.01, -0.14, 0.15],
	[0.3, 0.09, 0.09, -0.36, 0.24],
	[0.46, 0.2, 0.33, -0.48, 0.3],
	[0.62, 0.18, 0.62, -0.5, 0.29],
	[0.78, 0.03, 0.84, -0.52, 0.22],
	[0.91, -0.15, 0.93, -0.58, 0.12],
	[1.0, -0.27, 0.92, -0.64, 0.004],
]
## A lightning bolt, 2 high, its point down (the shape of every bolt on the wolf).
const BOLT_SHAPE: Array[Vector2] = [Vector2(-0.1, 1.0), Vector2(-0.62, -0.14), Vector2(-0.1, -0.14), Vector2(-0.34, -1.0), Vector2(0.62, 0.26), Vector2(0.1, 0.26), Vector2(0.52, 1.0)]
## Half the cream face's outline (yaw, pitch in degrees), from the bridge of the nose over
## the eye, out to the cheek and under the chin.
const FACE_MASK: Array[Vector2] = [Vector2(0, -6), Vector2(7, 2), Vector2(18, 14), Vector2(32, 15), Vector2(46, 6), Vector2(62, 2), Vector2(74, -10), Vector2(80, -28), Vector2(70, -48), Vector2(45, -66), Vector2(20, -76), Vector2(0, -79)]
const EYE_YAW := 27.0
const EYE_PITCH := -4.0
const EYE_SIZE := 0.135


static func build(v: MountVisual) -> void:
	v.sculpt(v.body, "wolf/body", _body)
	v.seat = MeshKit.pivot(v.body, "Seat", SEAT)
	var charm := MeshKit.pivot(v.body, "Charm", CHARM_AT)
	v.sculpt(charm, "wolf/charm", _charm, false, true)
	v._sway.append([charm, 0.6, 1.3])
	v.head = MeshKit.pivot(v.body, "Head", HEAD_AT)
	v.sculpt(v.head, "wolf/head", _head)
	# The forehead's bolt is in both, so it stays lit through a blink.
	v.blinks(v.sculpt(v.head, "wolf/eyes", _eyes_open, true), v.sculpt(v.head, "wolf/eyes_shut", _eyes_shut, true))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var ear := MeshKit.pivot(v.head, "Ear", _ear_root(side))
		v.sculpt(ear, "wolf/ear_" + tag, _ear.bind(side))
		v._sway.append([ear, side * 0.9, 0.9])
	for spec: Array in [[FRONT_HIP, 0.0], [FRONT_HIP * Vector3(-1, 1, 1), 0.45], [HIND_HIP, PI], [HIND_HIP * Vector3(-1, 1, 1), PI + 0.45]]:
		var at: Vector3 = spec[0]
		var leg := v._leg(at, spec[1], 0.62)
		if at.z > 0.0:
			v.sculpt(leg, "wolf/leg_front", _leg_front)
		else:
			v.sculpt(leg, "wolf/leg_hind", _leg_hind)
			v.sculpt(leg, "wolf/thigh_bolt_" + ("l" if at.x > 0.0 else "r"), _thigh_bolt.bind(signf(at.x)), true)
	v.tail = MeshKit.pivot(v.body, "Tail", DOCK)
	v.sculpt(v.tail, "wolf/tail", _tail)
	v.sculpt(v.tail, "wolf/tail_tip", _tail_tip, true)


# ---------------------------------------------------------------------------
# Tools
# ---------------------------------------------------------------------------

## A skin through a grid of points: rows[i][j], colours alike; `wrap` joins each row's ends.
## The skin's outside is where (along a row) x (row to row) points.
static func _grid(s: MountSculpt, rows: Array[PackedVector3Array], cols: Array[PackedColorArray], wrap: bool) -> void:
	var n := rows[0].size()
	var last := rows.size() - 1
	var base := s.verts.size()
	for i in last + 1:
		var row := rows[i]
		var before := rows[maxi(i - 1, 0)]
		var after := rows[mini(i + 1, last)]
		# A row drawn together to a point (the end of a skin) faces along the skin's axis.
		var pole := row[0].distance_squared_to(row[n / 2]) < 0.00001
		var axis := (after[0] + after[n / 2] - before[0] - before[n / 2]).normalized() * (1.0 if i == last else -1.0)
		s.verts.append_array(row)
		s.cols.append_array(cols[i])
		for j in n:
			if pole:
				s.norms.append(axis)
				continue
			var a := row[(j + 1) % n if wrap else mini(j + 1, n - 1)] - row[(j + n - 1) % n if wrap else maxi(j - 1, 0)]
			s.norms.append(a.cross(after[j] - before[j]).normalized())
	for i in last:
		for j in (n if wrap else n - 1):
			var a := base + i * n + j
			var b := base + i * n + (j + 1) % n
			s.idx.append_array([a, a + n, b, b, a + n, b + n])


## A tube along `path` (MountSculpt.tube's shape, but its skin faces outward, which the
## lit paint needs): radii are (across `ref`, along `ref`).
static func _tube(s: MountSculpt, path: Array, radii: Array, tones: Array, sides := 6, ref := UP) -> void:
	var rings := []
	var last := path.size() - 1
	for i in last + 1:
		var t: Vector3 = ((path[mini(i + 1, last)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var u := t.cross(ref)
		if u.length_squared() < 0.0001:
			u = t.cross(X)
		u = u.normalized()
		var r: Vector2 = radii[mini(i, radii.size() - 1)]
		rings.append({"c": path[i], "u": u.cross(t).normalized() * maxf(r.y, 0.0006), "w": u * maxf(r.x, 0.0006), "col": tones[mini(i, tones.size() - 1)]})
	s.loft(rings, sides)


## A clump of fur lying on a skin: a leaf from `root` along `dir`, its tip bending by
## `fall`; `n` is the skin's outward direction there. `size` is (half width, half thickness).
static func _fur(s: MountSculpt, root: Vector3, dir: Vector3, n: Vector3, fall: Vector3, length: float, size: Vector2, from: Color, to: Color) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in 5:
		var h: float = [0.0, 0.22, 0.48, 0.76, 1.0][i]
		path.append(root + (dir + fall * h) * length * h)
		radii.append(size * [0.78, 1.0, 0.86, 0.5, 0.02][i])
		tones.append(from.lerp(to, h))
	_tube(s, path, radii, tones, 6, n)


## A flat shape laid on a skin: `poly` cut into small triangles, each corner placed by
## `place`(Vector2) -> Vector3; `out` is roughly outward. Colour from `low` up to `top`.
static func _decal(s: MountSculpt, poly: PackedVector2Array, place: Callable, out: Vector3, top: Color, low: Color, cuts := 3) -> void:
	var box := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		box = box.expand(p)
	var tri := Geometry2D.triangulate_polygon(poly)
	for t in range(0, tri.size(), 3):
		var a := poly[tri[t]]
		var b := poly[tri[t + 1]]
		var c := poly[tri[t + 2]]
		var base := s.verts.size()
		for i in cuts + 1:
			for j in cuts + 1 - i:
				var q := a + (b - a) * (float(i) / cuts) + (c - a) * (float(j) / cuts)
				s.verts.append(place.call(q))
				s.norms.append(out)
				s.cols.append(low.lerp(top, (q.y - box.position.y) / box.size.y))
		# The skin's front is where the corners run clockwise.
		var flip := (s.verts[base + cuts + 1] - s.verts[base]).cross(s.verts[base + 1] - s.verts[base]).dot(out) > 0.0
		var at := base
		for i in cuts:
			var wide := cuts + 1 - i
			for j in wide - 1:
				var tris := [at + j, at + wide + j, at + j + 1]
				if j < wide - 2:
					tris.append_array([at + j + 1, at + wide + j, at + wide + j + 1])
				if flip:
					tris.reverse()
				s.idx.append_array(tris)
			at += wide


## A lightning bolt laid on a skin: an amber edge, the bolt, a hot heart. `place` takes
## (Vector2, lift). `size` is half its height.
static func _bolt(s: MountSculpt, place: Callable, out: Vector3, size: float, mirror := 1.0) -> void:
	var poly := PackedVector2Array()
	for p in BOLT_SHAPE:
		poly.append(Vector2(p.x * mirror, p.y) * size)
	if mirror < 0.0:
		poly.reverse()
	for layer: Array in [[0.13, 0.008, BOLT_EDGE, BOLT_EDGE], [0.0, 0.013, BOLT, BOLT_HOT], [-0.13, 0.017, BOLT_HOT, Color.WHITE]]:
		for shape: PackedVector2Array in (Geometry2D.offset_polygon(poly, float(layer[0]) * size, Geometry2D.JOIN_MITER) if float(layer[0]) != 0.0 else [poly]):
			_decal(s, shape, func(q: Vector2) -> Vector3: return place.call(q, float(layer[1])), out, layer[2], layer[3])


# ---------------------------------------------------------------------------
# Body
# ---------------------------------------------------------------------------

## A point of the barrel's skin at z and angle a (radians; PI/2 the spine), grown by `k`.
static func _body_pt(z: float, a: float, k := 1.0) -> Vector3:
	var r := MountSculpt.sample(BODY, z)
	return _ring_pt(r, a, k)


static func _ring_pt(r: Array, a: float, k := 1.0) -> Vector3:
	var sn := sin(a)
	return Vector3(float(r[2]) * cos(a) * k, float(r[1]) + (float(r[3]) if sn > 0.0 else float(r[4])) * sn * k, float(r[0]))


## The coat's colour at height `h` (-1 the belly, 1 the spine).
static func _coat(h: float) -> Color:
	if h > 0.0:
		return STORM.lerp(ROYAL, minf(h * 1.8, 1.0)).lerp(INDIGO, smoothstep(0.45, 1.0, h))
	return STORM.lerp(SKY, -h)


static func _body(s: MountSculpt) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	var tone := PackedColorArray()
	for j in 24:
		tone.append(_coat(sin(TAU * j / 24.0)))
	for i in 25:
		# Closer rings at the two round ends.
		var h := float(i) / 24.0
		var z := lerpf(-0.84, 0.91, h - 0.09 * sin(h * TAU))
		var r := MountSculpt.sample(BODY, z)
		var row := PackedVector3Array()
		for j in 24:
			row.append(_ring_pt(r, TAU * j / 24.0))
		rows.append(row)
		cols.append(tone)
	_grid(s, rows, cols, true)
	_belly(s)
	_neck(s)
	_saddle(s)


## The cream underside, from under the tail to the breast, its edge scalloped like fur.
static func _belly(s: MountSculpt) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 37:
		var h := float(i) / 36.0
		var z := lerpf(-0.835, 0.9, h)
		var r := MountSculpt.sample(BODY, z)
		# Clear of the barrel at its two round ends as well (and closed under the tail).
		var ends := 0.02 * (smoothstep(0.85, 1.0, h) - smoothstep(0.2, 0.0, h))
		var half := deg_to_rad(66.0 - 9.0 * absf(sin(h * PI * 9.0)) + 26.0 * smoothstep(0.7, 1.0, h) + 62.0 * smoothstep(0.2, 0.06, h))
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in 13:
			var side := float(j) / 6.0 - 1.0
			var p := _ring_pt(r, -PI * 0.5 + side * half, 0.02 if i == 0 else (0.985 if absf(side) > 0.99 else 1.022))
			row.append(Vector3(p.x, p.y, p.z + ends))
			tone.append(CREAM.lerp(CREAM_LOW, pow(absf(side), 2.0) * 0.8))
		rows.append(row)
		cols.append(tone)
	_grid(s, rows, cols, false)


## The neck and its thick ruff: three rows of fur flowing down from the collar, cream on the
## breast, storm blue on the sides, indigo towards the withers; the collar above them.
static func _neck(s: MountSculpt) -> void:
	var from := Vector3(0, 1.08, 0.5)
	var to := Vector3(0, 1.52, 0.9)
	var axis := (to - from).normalized()
	var front := X.cross(axis).normalized()
	if front.z < 0.0:
		front = -front
	var rings := []
	for step: Array in [[0.0, 0.4], [0.3, 0.385], [0.6, 0.34], [1.0, 0.3]]:
		var r := float(step[1])
		rings.append({"c": from.lerp(to, float(step[0])), "u": X * r, "w": -front * r, "top": INDIGO, "mid": STORM, "low": CREAM})
	s.loft(rings, 18)
	for row in 3:
		var count: int = [15, 14, 13][row]
		var c := from.lerp(to, [0.22, 0.42, 0.62][row])
		var r: float = [0.375, 0.35, 0.325][row]
		for n in count:
			var a := TAU * (float(n) + 0.5 * float(row % 2)) / float(count)
			var out := X * sin(a) + front * cos(a)
			var f := cos(a)
			# Long on the breast, short at the withers (the rider's knees and the saddle).
			var length := lerpf(0.2, 0.36, smoothstep(-0.7, 0.6, f)) * (1.05 + 0.2 * sin(float(n) * 2.4 + float(row)))
			var tone := INDIGO.lerp(ROYAL, smoothstep(-1.0, -0.3, f)).lerp(STORM, smoothstep(-0.4, 0.2, f))
			var tip := ROYAL.lerp(SKY, smoothstep(-0.6, 0.3, f))
			if f > 0.42:
				tone = CREAM_LOW
				tip = CREAM
			_fur(s, c + out * r * 0.93 + axis * 0.03, (out * 0.42 - axis * 0.9).normalized(), out, -axis * 0.1 - out * 0.35, length, Vector2(0.09, 0.048), tone, tip)
	# The collar: a navy band between two gold cords.
	var mid := from.lerp(to, 0.7)
	rings = []
	for step: Array in [[-0.05, 0.3], [-0.05, 0.365], [0.05, 0.352], [0.05, 0.3]]:
		var r := float(step[1])
		rings.append({"c": mid + axis * float(step[0]), "u": X * r, "w": -front * r, "top": NAVY_LOW, "mid": NAVY, "low": NAVY})
	s.loft(rings, 22)
	for edge: float in [-0.05, 0.05]:
		var path := []
		for i in 23:
			var a := TAU * float(i) / 22.0
			path.append(mid + axis * edge + (X * cos(a) + front * sin(a)) * 0.362)
		_tube(s, path, [Vector2(0.017, 0.017)], [GOLD_HI, GOLD], 5, axis)
	# Gold studs along the band.
	for i in 7:
		var a := deg_to_rad(-60.0 + 20.0 * float(i))
		if i != 3:
			var out := X * sin(a) + front * cos(a)
			s.dome(mid + out * 0.357, out, axis, 0.022, 0.022, 0.016, GOLD_HI, GOLD, 8, 2)


# ---------------------------------------------------------------------------
# Saddle
# ---------------------------------------------------------------------------

## A shell over the back: `steps` of [z, half width's growth, height's growth], from angle
## a0 to a1 (degrees; 90 = the spine).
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
	_grid(s, rows, cols, false)


## The saddle: a crimson blanket draped to the flanks, gold-edged, a bolt on each side of
## its tail end; a padded leather seat between pommel and cantle; girth and stirrup straps.
static func _saddle(s: MountSculpt) -> void:
	var z0 := -0.52
	var z1 := 0.28
	var a0 := 12.0
	var steps := []
	for i in 11:
		steps.append([lerpf(z0, z1, float(i) / 10.0), 1.045, 1.045])
	_shell(s, steps, a0, 180.0 - a0, CRIMSON, CRIMSON, CRIMSON_LOW, 18)
	# One gold cord all the way round.
	var cord := []
	for i in 19:
		cord.append(_body_pt(z0, deg_to_rad(lerpf(a0, 180.0 - a0, float(i) / 18.0)), 1.05))
	for i in range(1, 10):
		cord.append(_body_pt(lerpf(z0, z1, float(i) / 10.0), deg_to_rad(180.0 - a0), 1.05))
	for i in 19:
		cord.append(_body_pt(z1, deg_to_rad(lerpf(180.0 - a0, a0, float(i) / 18.0)), 1.05))
	for i in range(1, 11):
		cord.append(_body_pt(lerpf(z1, z0, float(i) / 10.0), deg_to_rad(a0), 1.05))
	_tube(s, cord, [Vector2(0.02, 0.02)], [GOLD_HI, GOLD], 5, UP)
	for side: float in [-1.0, 1.0]:
		var at := deg_to_rad(26.0)
		var n := Vector3(side * 0.88, 0.46, 0.0)
		var poly := PackedVector2Array()
		for p in BOLT_SHAPE:
			poly.append(p * 0.088)
		_decal(s, poly, func(q: Vector2) -> Vector3:
			var p := _body_pt(-0.4 + q.x, at + q.y / 0.4, 1.065)
			return Vector3(p.x * side, p.y, p.z), n, GOLD_HI, GOLD)
	# The seat: low in the middle, rising to the pommel and the cantle.
	_shell(s, [[-0.36, 1.03, 1.1], [-0.35, 1.08, 1.32], [-0.3, 1.09, 1.34], [-0.22, 1.09, 1.2], [-0.1, 1.09, 1.13], [0.04, 1.09, 1.13], [0.12, 1.08, 1.2], [0.17, 1.08, 1.3], [0.21, 1.07, 1.28], [0.22, 1.03, 1.08]],
		40.0, 140.0, LEATHER_TOP, LEATHER, LEATHER_LOW, 14)
	for step: Array in [[-0.33, 1.35], [0.19, 1.31]]:
		var r := MountSculpt.sample(BODY, float(step[0]))
		var arc := []
		for i in 13:
			var a := deg_to_rad(lerpf(40.0, 140.0, float(i) / 12.0))
			arc.append(Vector3(float(r[2]) * 1.09 * cos(a), float(r[1]) + float(r[3]) * float(step[1]) * sin(a), float(step[0])))
		_tube(s, arc, [Vector2(0.026, 0.026)], [GOLD, GOLD_HI, GOLD_HI, GOLD], 6, FWD)
	s.blob(Vector3(0, 1.56, 0.19), X * 0.05, UP * 0.05, FWD * 0.05, GOLD_HI, GOLD, 10, 6)
	# The girth, a gold buckle on each side, and the stirrup leathers.
	_shell(s, [[-0.04, 1.03, 1.035], [0.06, 1.03, 1.035]], 168.0, 372.0, LEATHER, LEATHER, LEATHER_LOW, 18)
	for side: float in [-1.0, 1.0]:
		var strap := []
		for i in 6:
			var p := _body_pt(0.13, deg_to_rad(lerpf(36.0, -26.0, float(i) / 5.0)), 1.075)
			strap.append(Vector3(p.x * side, p.y, p.z))
		_tube(s, strap, [Vector2(0.034, 0.012)], [LEATHER, LEATHER_LOW], 6, X)
		var foot: Vector3 = strap[5] + Vector3(side * 0.012, 0.0, 0.0)
		var bow := []
		for i in 13:
			var a := TAU * float(i) / 12.0
			bow.append(foot + Vector3(0, -0.075 + cos(a) * 0.078, sin(a) * 0.072))
		_tube(s, bow, [Vector2(0.016, 0.016)], [GOLD_HI, GOLD, GOLD_LOW, GOLD], 5, X)


## The collar's charm (hung under the chin, it swings): a round golden bell with a bolt.
static func _charm(s: MountSculpt) -> void:
	s.blob(Vector3(0, -0.02, 0), X * 0.03, UP * 0.035, FWD * 0.03, GOLD_HI, GOLD, 8, 4)
	s.blob(Vector3(0, -0.115, 0.01), X * 0.098, UP * 0.094, FWD * 0.09, GOLD_HI, GOLD, 16, 10)
	var band := []
	for i in 17:
		var a := TAU * float(i) / 16.0
		band.append(Vector3(cos(a) * 0.1, -0.135, 0.01 + sin(a) * 0.092))
	_tube(s, band, [Vector2(0.012, 0.012)], [GOLD_HI], 5, UP)
	var poly := PackedVector2Array()
	for p in BOLT_SHAPE:
		poly.append(p * 0.062)
	_decal(s, poly, func(q: Vector2) -> Vector3:
		return Vector3(q.x, -0.112 + q.y, 0.016 + 0.092 * sqrt(maxf(1.0 - pow(q.x / 0.1, 2.0) - pow(q.y / 0.1, 2.0), 0.05))), FWD, NAVY, NAVY_LOW)


# ---------------------------------------------------------------------------
# Legs
# ---------------------------------------------------------------------------

static func _leg_front(s: MountSculpt) -> void:
	_leg(s, LEG_FRONT, -FRONT_HIP.y)


static func _leg_hind(s: MountSculpt) -> void:
	_leg(s, LEG_HIND, -HIND_HIP.y)
	# Breeches: fur down the back of the thigh.
	for n in 4:
		var y := 0.02 - 0.09 * float(n)
		var k := MountSculpt.sample(LEG_HIND, y)
		var x := (float(n % 2) - 0.5) * 0.09
		_fur(s, Vector3(x, y, float(k[1]) - float(k[3]) * 0.85), Vector3(0, -0.8, -0.6).normalized(), Vector3(0, 0.3, -1), Vector3(0, -0.2, 0.3), 0.25, Vector2(0.08, 0.05), ROYAL, SKY)


## A chubby leg on a chunky cream-socked paw, its sole at `ground`.
static func _leg(s: MountSculpt, keys: Array, ground: float) -> void:
	var top := float(keys[0][0])
	var low := float(keys[keys.size() - 1][0])
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 18:
		var y := lerpf(top, low, float(i) / 17.0)
		var k := MountSculpt.sample(keys, y)
		# As the barrel is at this height, so the thigh flows out of the flank.
		var tone := _coat(clampf((y - ground - 0.98) / 0.38, 0.0, 1.0)).lerp(ROYAL, 0.55 * smoothstep(-0.1, -0.4, y))
		if y < ground + 0.28:
			tone = CREAM
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 16:
			# Turned the other way round, as the rows run down.
			var a := -TAU * j / 16.0
			row.append(Vector3(float(k[2]) * cos(a), y, float(k[1]) + float(k[3]) * sin(a)))
			col.append(tone)
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, true)
	# The sock: a cream sleeve with a tufted top edge.
	rows = []
	cols = []
	for i in 6:
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 20:
			var a := -TAU * j / 20.0
			var y := lerpf(ground + 0.4 + (0.05 if j % 2 == 0 else -0.03), ground + 0.1, float(i) / 5.0)
			var k := MountSculpt.sample(keys, maxf(y, low))
			var grow := 0.97 if i == 0 else (0.94 if i == 5 else 1.09)
			row.append(Vector3(float(k[2]) * grow * cos(a), y - (0.0 if i > 0 else 0.012), float(k[1]) + float(k[3]) * grow * sin(a)))
			col.append(CREAM.lerp(CREAM_LOW, 0.5 - 0.1 * i))
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, true)
	_paw(s, ground)


## The paw: a soft loaf with three round toes, pink pads under it (seen at a gallop).
static func _paw(s: MountSculpt, ground: float) -> void:
	var c := Vector3(0, ground + 0.105, 0.065)
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 10:
		var phi := PI * float(i) / 9.0
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 20:
			var a := -TAU * j / 20.0
			var d := Vector3(cos(a) * sin(phi), cos(phi), sin(a) * sin(phi))
			# The toes: three swells round the front.
			var toe := maxf(d.z, 0.0) * (0.5 + 0.5 * cos(atan2(d.x, maxf(d.z, 0.001)) * 6.6)) * sin(phi)
			var p := Vector3(d.x * (0.17 + 0.012 * toe), d.y * (0.12 if d.y > 0.0 else 0.13), d.z * (0.2 + 0.03 * toe))
			p.y = maxf(p.y, -0.105)
			row.append(c + p)
			col.append(CREAM.lerp(CREAM_LOW, smoothstep(0.3, -0.9, d.y)))
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, true)
	for side: float in [-1.0, 1.0]:
		var line := []
		for i in 5:
			var e := deg_to_rad(lerpf(52.0, 4.0, float(i) / 4.0))
			line.append(c + Vector3(side * (0.045 + 0.012 * cos(e)), sin(e) * 0.12, cos(e) * 0.196))
		_tube(s, line, [Vector2(0.004, 0.004), Vector2(0.009, 0.007), Vector2(0.009, 0.007), Vector2(0.004, 0.004)], [Color("6f7fc0")], 5, FWD)
	for pad: Array in [[0.0, -0.045, 0.075, 0.055], [-0.082, 0.07, 0.03, 0.034], [0.0, 0.105, 0.032, 0.034], [0.082, 0.07, 0.03, 0.034]]:
		var poly := PackedVector2Array()
		for i in 10:
			var a := TAU * i / 10.0
			poly.append(Vector2(float(pad[0]) + cos(a) * float(pad[2]), float(pad[1]) + sin(a) * float(pad[3])))
		_decal(s, poly, func(q: Vector2) -> Vector3:
			var y := -0.13 * sqrt(maxf(1.0 - pow(q.x / 0.17, 2.0) - pow(q.y / 0.2, 2.0), 0.0))
			return c + Vector3(q.x, maxf(y, -0.105) - 0.004, q.y), Vector3.DOWN, PINK, PINK_DEEP, 1)


## The bolt on a hind thigh's outer side.
static func _thigh_bolt(s: MountSculpt, side: float) -> void:
	_bolt(s, func(q: Vector2, lift: float) -> Vector3:
		var y := -0.04 + q.y
		var k := MountSculpt.sample(LEG_HIND, y)
		var across := clampf(q.x / (float(k[3]) + lift), -0.95, 0.95)
		return Vector3(side * (float(k[2]) + lift) * sqrt(1.0 - across * across), y, float(k[1]) + q.x), X * side, 0.17, side)


# ---------------------------------------------------------------------------
# Tail
# ---------------------------------------------------------------------------

## The tail's ring at `t`: centre and the two half axes (its size in them).
static func _tail_ring(t: float) -> Array[Vector3]:
	var a := MountSculpt.sample(TAIL, maxf(t - 0.03, 0.0))
	var b := MountSculpt.sample(TAIL, minf(t + 0.03, 1.0))
	var k := MountSculpt.sample(TAIL, t)
	var dir := Vector3(float(b[1]) - float(a[1]), float(b[2]) - float(a[2]), float(b[3]) - float(a[3])).normalized()
	var u := (X - dir * dir.x).normalized()
	return [Vector3(k[1], k[2], k[3]), u * float(k[4]), dir.cross(u).normalized() * float(k[4])]


## The skin's swell at angle a: soft locks winding round the brush.
static func _tail_swell(t: float, a: float) -> float:
	return absf(sin(a * 3.5 + t * 5.0))


static func _tail(s: MountSculpt) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	# It stops inside the glowing tip (_tail_tip), which carries on to the end.
	for i in 23:
		var t := 0.88 * float(i) / 22.0
		var r := _tail_ring(t)
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 28:
			var a := TAU * j / 28.0
			var swell := _tail_swell(t, a)
			row.append(r[0] + (r[1] * cos(a) + r[2] * sin(a)) * (0.9 + 0.13 * swell))
			# Dark along the back of the tail (its outer curve is up at the root), light inside.
			var tone := INDIGO.lerp(ROYAL, smoothstep(0.05, 0.35, t)).lerp(STORM, smoothstep(0.3, 0.75, t))
			col.append(tone.darkened(0.16 * (1.0 - swell)))
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, true)
	# Locks standing off the brush in rings, their tips lighter (a ragged, fluffy outline).
	for ring in 4:
		var t: float = [0.2, 0.34, 0.48, 0.6][ring]
		var r := _tail_ring(t)
		var on := _tail_ring(minf(t + 0.1, 1.0))
		var along := (on[0] - r[0]).normalized()
		var count: int = [6, 8, 8, 8][ring]
		for n in count:
			# Uneven, as fur is: each lock a little longer or shorter, further or nearer round.
			var stray := sin(float(n) * 2.7 + float(ring) * 4.1)
			var a := TAU * (float(n) + 0.5 * float(ring % 2) + 0.16 * stray) / float(count)
			var out := r[1] * cos(a) + r[2] * sin(a)
			var round := r[2] * cos(a) - r[1] * sin(a)
			var big := out.length()
			var from := INDIGO.lerp(ROYAL, smoothstep(0.05, 0.35, t)).lerp(STORM, smoothstep(0.3, 0.75, t))
			_fur(s, r[0] + out * 0.84, (along + out.normalized() * 0.4 + round.normalized() * 0.32).normalized(), out.normalized(), -(out + round).normalized() * 0.28, big * (1.5 + 0.22 * stray), Vector2(big * 0.33, big * 0.16), from, from.lerp(SKY, 0.62))


## The bolt-yellow tip (glow): the end of the same brush, its edge ragged.
static func _tail_tip(s: MountSculpt) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 11:
		var h := float(i) / 10.0
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 28:
			var a := TAU * j / 28.0
			var t := lerpf(0.7 + (0.05 if j % 4 == 0 else (-0.05 if j % 4 == 2 else 0.0)), 1.0, h)
			var r := _tail_ring(t)
			var swell := _tail_swell(t, a)
			row.append(r[0] + (r[1] * cos(a) + r[2] * sin(a)) * ((0.9 + 0.13 * swell) * (0.97 if i == 0 else 1.09)))
			col.append(BOLT_EDGE.lerp(BOLT, 0.35 + 0.65 * swell).lerp(BOLT_HOT, h * 0.7))
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, true)
	# Sparks of fur standing off it.
	for n in 7:
		var a := TAU * float(n) / 7.0
		var r := _tail_ring(0.8)
		var along := (_tail_ring(0.9)[0] - r[0]).normalized()
		var out := r[1] * cos(a) + r[2] * sin(a)
		_fur(s, r[0] + out * 0.9, (along + out.normalized() * 0.5).normalized(), out.normalized(), -out.normalized() * 0.2, 0.22, Vector2(0.06, 0.03), BOLT, BOLT_HOT)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------

static func _dir(yaw: float, pitch: float) -> Vector3:
	var y := deg_to_rad(yaw)
	var p := deg_to_rad(pitch)
	return Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))


## The head's skin in direction `d` from its middle: a wide round skull, a short soft
## muzzle, full cheeks.
static func _head_pt(d: Vector3) -> Vector3:
	var p := d / sqrt(d.x * d.x / 0.225 + d.y * d.y / 0.18 + d.z * d.z / 0.18)
	var side := 1.0 if d.x >= 0.0 else -1.0
	var muzzle := exp(-(d - Vector3(0, -0.34, 0.94)).length_squared() / 0.11)
	# Nothing of the cheeks on the middle line, where the two halves meet.
	var cheek := smoothstep(0.0, 0.25, absf(d.x)) * exp(-(d - Vector3(side * 0.74, -0.46, 0.49)).length_squared() / 0.2)
	return p + Vector3(d.x * 0.05, -0.008, 0.125) * muzzle + Vector3(side * 0.05, -0.02, 0.01) * cheek


static func _face(yaw: float, pitch: float, lift := 0.0) -> Vector3:
	var d := _dir(yaw, pitch)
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
			# Indigo over the crown and down the nape, lighter towards the cheeks.
			col.append(STORM.lerp(ROYAL, smoothstep(-0.1, 0.4, d.y)).lerp(INDIGO, smoothstep(0.35, 0.95, d.y - d.z * 0.25)))
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, true)
	_mask(s)
	_muzzle(s)
	for side: float in [-1.0, 1.0]:
		# Cheek tufts, two blue over three cream, sweeping out and back.
		for tuft: Array in [[86.0, 2.0, 0.27, 0.085, ROYAL, SKY, 0.16], [90.0, -16.0, 0.34, 0.1, STORM, SKY, -0.06], [80.0, -32.0, 0.33, 0.1, CREAM_LOW, CREAM, -0.34], [64.0, -48.0, 0.26, 0.085, CREAM_LOW, CREAM, -0.75]]:
			var d := _dir(side * float(tuft[0]), float(tuft[1]))
			_fur(s, _head_pt(d) * 0.88, Vector3(side * 0.9, float(tuft[6]), -0.42).normalized(), Vector3(side * 0.3, 0.2, 0.95), Vector3(0, 0.12, -0.2), tuft[2], Vector2(tuft[3], 0.055), tuft[4], tuft[5])
		# A cream brow spot over each eye.
		_spot(s, side * 24.0, 25.0, 7.5, 5.0, CREAM)
	# The forelock: a little crest of fur between the ears.
	for lock: Array in [[0.0, 0.24, 0.0], [-20.0, 0.18, -0.35], [20.0, 0.19, 0.35]]:
		var d := _dir(float(lock[0]), 68.0)
		_fur(s, _head_pt(d) * 0.93, Vector3(float(lock[2]), 0.8, 0.35).normalized(), Vector3(0, 0.3, 1), Vector3(0, 0.1, -0.9), lock[1], Vector2(0.075, 0.05), INDIGO, STORM)


## The cream face: FACE_MASK's outline laid on the skin, a blush on each cheek.
static func _mask(s: MountSculpt) -> void:
	var line := PackedVector2Array()
	var last := FACE_MASK.size() - 1
	for i in last:
		for k in 2:
			line.append(FACE_MASK[i].cubic_interpolate(FACE_MASK[i + 1], FACE_MASK[i - 1] if i > 0 else FACE_MASK[1] * Vector2(-1, 1), FACE_MASK[i + 2] if i + 2 <= last else FACE_MASK[last - 1] * Vector2(-1, 1), float(k) / 2.0))
	line.append(FACE_MASK[last])
	var full := line.duplicate()
	for i in range(line.size() - 2, 0, -1):
		full.append(line[i] * Vector2(-1, 1))
	var mid := Vector2(0, -30)
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 9:
		# From the outline in to the middle.
		var h: float = [1.0, 0.975, 0.9, 0.78, 0.65, 0.5, 0.34, 0.17, 0.0][i]
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for q in full:
			var at := mid + (q - mid) * h
			row.append(_face(at.x, at.y, -0.008 if i == 0 else 0.007))
			var tone := CREAM.lerp(CREAM_LOW, smoothstep(-30.0, -75.0, at.y))
			var d := Vector2((absf(at.x) - 49.0) / 15.0, (at.y + 23.0) / 10.0).length_squared()
			col.append(tone.lerp(BLUSH, 0.85 * exp(-d)))
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, true)


## A small oval of `tone` on the head's skin (degrees).
static func _spot(s: MountSculpt, yaw: float, pitch: float, rx: float, ry: float, tone: Color) -> void:
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 4:
		var h := 1.0 - float(i) / 3.0
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 16:
			var a := -TAU * j / 16.0
			row.append(_face(yaw + cos(a) * rx * h, pitch + sin(a) * ry * h, -0.004 if i == 0 else 0.008))
			col.append(tone)
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, true)


## The heart nose, the smile under it and one small fang.
static func _muzzle(s: MountSculpt) -> void:
	var c := _face(0, -14.0)
	var n := Vector3(0, 0.12, 1).normalized()
	var y := n.cross(X).normalized() * -1.0
	if y.y < 0.0:
		y = -y
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	for i in 6:
		var h := 1.0 - float(i) / 5.0
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 24:
			var a := PI * 0.5 - TAU * j / 24.0
			# A soft heart: two lobes above, a round point below.
			var q := Vector2(cos(a) * 0.072, sin(a) * 0.05)
			q.y += 0.02 * absf(cos(a)) - (0.012 if sin(a) < 0.0 else 0.0) * absf(sin(a))
			q.x *= 1.0 - 0.3 * maxf(-sin(a), 0.0)
			row.append(c + X * q.x * h + y * q.y * h + n * (0.05 * sqrt(1.0 - h * h) - 0.012))
			col.append(INK.lerp(Color("4b3f78"), 0.7 * smoothstep(0.0, 0.8, sin(a)) * h))
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, true)
	# The smile: from under the nose, two soft curves up into the cheeks.
	var fall := []
	for i in 3:
		fall.append(_face(0, lerpf(-19.0, -26.5, float(i) / 2.0), 0.008))
	_tube(s, fall, [Vector2(0.008, 0.008)], [INK], 5, FWD)
	for side: float in [-1.0, 1.0]:
		var path := []
		for i in 9:
			var h := float(i) / 8.0
			path.append(_face(side * 21.0 * h, -26.5 - 5.5 * sin(h * PI * 0.72) + 3.0 * h * h, 0.009))
		_tube(s, path, [Vector2(0.008, 0.008), Vector2(0.009, 0.009), Vector2(0.009, 0.009), Vector2(0.009, 0.009), Vector2(0.009, 0.009), Vector2(0.009, 0.009), Vector2(0.008, 0.008), Vector2(0.007, 0.007), Vector2(0.004, 0.004)], [INK], 5, FWD)
	# A little open laugh between them: dark within, the tongue, one small fang.
	rows = []
	cols = []
	for i in 6:
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 13:
			var x := float(j) / 6.0 - 1.0
			var top := -26.5 - 5.5 * sin(absf(x) * 10.0 / 21.0 * PI * 0.72)
			row.append(_face(x * 10.0, lerpf(-30.6 - 9.5 * sqrt(1.0 - x * x), top, float(i) / 5.0), 0.016))
			col.append(Color("6e1f3c").lerp(Color("45102c"), float(i) / 5.0))
		rows.append(row)
		cols.append(col)
	_grid(s, rows, cols, false)
	var tongue := PackedVector2Array()
	for i in 14:
		var a := TAU * float(i) / 14.0
		tongue.append(Vector2(cos(a) * 6.4, -36.4 + sin(a) * 2.9))
	_decal(s, tongue, func(q: Vector2) -> Vector3: return _face(q.x, q.y, 0.021), Vector3(0, -0.3, 0.95), Color("d06a86"), Color("d06a86"), 4)
	_decal(s, PackedVector2Array([Vector2(3.6, -29.0), Vector2(8.4, -31.0), Vector2(6.4, -35.6)]), func(q: Vector2) -> Vector3: return _face(q.x, q.y, 0.025), Vector3(0, -0.3, 0.95), CREAM, CREAM, 1)


## The eyes lie on the skin like the rest of the face's paint, so they keep their shape from
## every side: a lash rim, an amber iris glowing from below, a big pupil, two highlights.
static func _eyes_open(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var e := EYE_SIZE
		_oval(s, side, Vector2(0, 0.012), Vector2(e * 0.9, e * 1.06), 0.01, INK, INK)
		# The outer lashes' flick.
		for flick: Array in [[Vector2(0.075, 0.09), Vector2(0.165, 0.118), Vector2(0.105, 0.035)]]:
			var poly := PackedVector2Array()
			for p: Vector2 in flick:
				poly.append(Vector2(p.x * side, p.y))
			_decal(s, poly, func(q: Vector2) -> Vector3: return _on_eye(side, q, 0.009), FWD, INK, INK)
		_oval(s, side, Vector2(0, -0.006), Vector2(e * 0.78, e * 0.92), 0.014, AMBER_LOW, AMBER)
		_oval(s, side, Vector2(0, -0.055), Vector2(e * 0.58, e * 0.46), 0.017, AMBER, AMBER_HOT)
		_oval(s, side, Vector2(0, 0.008), Vector2(e * 0.42, e * 0.56), 0.02, INK, Color("5a2414"))
		_oval(s, side, Vector2(0.034, 0.056), Vector2(e * 0.28, e * 0.3), 0.024, Color.WHITE, Color.WHITE)
		_oval(s, side, Vector2(-0.036, -0.058), Vector2(e * 0.14, e * 0.15), 0.024, Color.WHITE, Color.WHITE)
	_brow_bolt(s)


static func _eyes_shut(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var arc := []
		for i in 11:
			var h := float(i) / 5.0 - 1.0
			arc.append(_on_eye(side, Vector2(h * 0.115, 0.03 - 0.07 * h * h), 0.012))
		_tube(s, arc, [Vector2(0.005, 0.005), Vector2(0.011, 0.011), Vector2(0.014, 0.012), Vector2(0.015, 0.012), Vector2(0.015, 0.012), Vector2(0.015, 0.012), Vector2(0.015, 0.012), Vector2(0.015, 0.012), Vector2(0.014, 0.012), Vector2(0.011, 0.011), Vector2(0.005, 0.005)], [INK], 6, FWD)
	_brow_bolt(s)


## The head's skin `q` metres from the middle of an eye.
static func _on_eye(side: float, q: Vector2, lift: float) -> Vector3:
	return _face(side * EYE_YAW + rad_to_deg(q.x / 0.42), EYE_PITCH + rad_to_deg(q.y / 0.43), lift)


## An oval of an eye, from `top` down to `low`.
static func _oval(s: MountSculpt, side: float, at: Vector2, size: Vector2, lift: float, top: Color, low: Color) -> void:
	var base := s.verts.size()
	s.verts.append(_on_eye(side, at, lift))
	s.norms.append(FWD)
	s.cols.append(low.lerp(top, 0.5))
	for ring in 2:
		for j in 28:
			var a := TAU * j / 28.0
			var r := 0.5 + 0.5 * ring
			s.verts.append(_on_eye(side, at + Vector2(cos(a) * size.x, sin(a) * size.y) * r, lift))
			s.norms.append(FWD)
			s.cols.append(low.lerp(top, 0.5 + 0.5 * sin(a) * r))
	for j in 28:
		var k := (j + 1) % 28
		s.idx.append_array([base, base + 1 + k, base + 1 + j, base + 1 + j, base + 1 + k, base + 29 + j, base + 1 + k, base + 29 + k, base + 29 + j])


## The bolt on the forehead, and the light on the nose.
static func _brow_bolt(s: MountSculpt) -> void:
	_bolt(s, func(q: Vector2, lift: float) -> Vector3: return _face(rad_to_deg(q.x / 0.44), 33.0 + rad_to_deg(q.y / 0.43), lift), FWD, 0.115)
	s.dome(_face(0, -14.0) + Vector3(0.026, 0.03, 0.034), Vector3(0.1, 0.5, 1), UP, 0.016, 0.01, 0.004, Color.WHITE, Color.WHITE, 8, 1)


# ---------------------------------------------------------------------------
# Ears
# ---------------------------------------------------------------------------

static func _ear_root(side: float) -> Vector3:
	return _face(side * 58.0, 47.0) * 0.9


## A big soft ear leaning out: a cupped leaf, blue behind and pink-lilac within, a tuft of
## cream at its foot and a dark tufted tip.
static func _ear(s: MountSculpt, side: float) -> void:
	var up := Vector3(side * 0.5, 0.86, -0.08).normalized()
	var out := Vector3(side * 0.55, 0.0, 1.0)
	out = (out - up * out.dot(up)).normalized()
	var across := up.cross(out).normalized()
	var shape := [[0.0, 0.12, 0.09], [0.12, 0.165, 0.085], [0.3, 0.18, 0.07], [0.55, 0.145, 0.052], [0.8, 0.078, 0.034], [0.94, 0.03, 0.02], [1.0, 0.003, 0.003]]
	var tall := 0.45
	var rows: Array[PackedVector3Array] = []
	var cols: Array[PackedColorArray] = []
	var inner: Array[PackedVector3Array] = []
	var pink: Array[PackedColorArray] = []
	for i in 13:
		var h := float(i) / 12.0
		var k := MountSculpt.sample(shape, h)
		var wide := float(k[1])
		var deep := float(k[2])
		# The tip bends a little forward.
		var c := up * tall * h + out * 0.07 * h * h
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 16:
			var a := TAU * j / 16.0
			var sn := sin(a)
			# In front the leaf is hollow, behind it is round.
			row.append(c + across * cos(a) * wide + out * (deep * (0.35 * sn - 0.75 * (1.0 - cos(a) * cos(a)) * 0.9) if sn > 0.0 else deep * sn))
			col.append(STORM.lerp(ROYAL, h).lerp(INDIGO, smoothstep(0.55, 1.0, h)))
		rows.append(row)
		cols.append(col)
		if h <= 0.86:
			row = PackedVector3Array()
			col = PackedColorArray()
			for j in 9:
				var x := 1.0 - float(j) / 4.0
				var w := x * 0.74
				var sn := sqrt(1.0 - w * w)
				row.append(c + across * w * wide * smoothstep(0.95, 0.6, h) + out * (deep * (0.35 * sn - 0.675 * (1.0 - w * w)) + (0.008 if absf(x) < 0.99 else -0.004)))
				col.append(PINK_DEEP.lerp(PINK, smoothstep(0.0, 0.6, h)).lerp(CREAM, 0.35 * absf(x)))
			inner.append(row)
			pink.append(col)
	_grid(s, rows, cols, true)
	_grid(s, inner, pink, false)
	# Cream fluff at the ear's foot, dark fur at its tip.
	for n in 3:
		var x := (float(n) - 1.0)
		_fur(s, up * 0.05 + across * x * 0.07 + out * 0.03, (up + across * x * 0.25 + out * 0.2).normalized(), out, -out * 0.3, 0.2 - absf(x) * 0.04, Vector2(0.045, 0.025), CREAM_LOW, CREAM)
	_fur(s, up * tall * 0.86 + out * 0.04, (up + across * side * 0.1).normalized(), out, out * 0.3, 0.13, Vector2(0.032, 0.022), INDIGO, INDIGO)
