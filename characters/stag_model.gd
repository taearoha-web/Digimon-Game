class_name StagModel
extends RefCounted
## กวางเรืองแสง's sculpted body (MountVisual.build): a forest spirit's fawn. One skin runs from
## the rump over the barrel and the chest up the neck into the big round head; short legs in
## fluffy cuffs, a puffy plume of a tail, leaf ears, and lights in the unshaded glow paint:
## the fawn's spots, the antlers, the eyes and the crescent on its flower garland.
## The body is drawn from its silhouette (BODY: the back's line and the belly's line), so
## everything that lies on it (saddle, garland, spots) asks body_pt() for the skin and
## never sinks in or floats. The fawn faces +Z, its feet on y = 0.

const X := Vector3.RIGHT
const FWD := Vector3.BACK

# Where the moving parts hang (body space).
const SEAT := Vector3(0, 1.53, -0.1)
const NECK_TOP := Vector3(0, 1.49, 0.78)
const FRONT_HIP := Vector3(0.215, 0.84, 0.43)
const HIND_HIP := Vector3(0.24, 0.9, -0.58)
const DOCK := Vector3(0, 1.24, -0.92)
## The skull's middle and half axes, in the head pivot's space.
const SKULL := Vector3(0, 0.27, 0.22)
const SKULL_R := Vector3(0.45, 0.395, 0.39)
## The way an eye looks out of the skull (the +X one).
const EYE := Vector3(0.6, -0.06, 0.8)
const EAR_ROOT := Vector3(0.36, 0.44, 0.1)

# Palette. The sun doubles the lit paint (linear), so these are the colours of the shade: the
# ivory is a mid cream here and comes out ivory in the light, not a blown-out white.
const IVORY := Color("b3a797")
const CREAM := Color("b2927a")
const ROSE := Color("a87264")
const DEEP := Color("86565a")
const LAVENDER := Color("9184b0")
const BLUSH := Color("c06c78")
const EAR_PINK := Color("b8727f")
const NOSE := Color("8a4268")
const HOOF := Color("7364a8")
const HOOF_HI := Color("a99cc6")
const HOOF_LOW := Color("4f4083")
const TEAL := Color("256a63")
const TEAL_HI := Color("3a8a78")
const TEAL_LOW := Color("174650")
const LILAC := Color("7a68a6")
const LILAC_HI := Color("9486b8")
const LILAC_LOW := Color("554381")
const GOLD := Color("ad8238")
const GOLD_HI := Color("c0a55f")
const GOLD_LOW := Color("825627")
const LEAF := Color("4a7f4c")
const LEAF_HI := Color("7da264")
const LEAF_LOW := Color("2f6047")
const MINT := Color("83b29e")
const PETAL_PINK := Color("bd7c8e")
const PETAL_WHITE := Color("b9b0ba")
const TIP := Color("86b8bb")
const PETAL_LILAC := Color("8f7db4")
const POLLEN := Color("bd9440")
# The glow paint (unshaded: these are the colours seen).
const AQUA_DEEP := Color("27a9c9")
const AQUA := Color("4fe0e6")
const AQUA_HI := Color("b4fbf4")
const GLINT := Color("f4fffd")
const NOSE_GLINT := Color("ffd9ea")
const LASH := Color("3a2350")
const LASH_LOW := Color("7a5aa0")
const IRIS_TOP := Color("4a2c9c")
const IRIS := Color("9468e6")
const IRIS_LOW := Color("86ecf8")

## The skin from the rump to inside the head: [t, back's y, z, belly's y, z, half width].
const BODY := [
	[0.0, 1.12, -0.99, 1.04, -0.99, 0.02],
	[0.03, 1.27, -0.96, 0.9, -0.965, 0.17],
	[0.08, 1.37, -0.88, 0.77, -0.9, 0.3],
	[0.16, 1.43, -0.73, 0.68, -0.76, 0.395],
	[0.26, 1.45, -0.54, 0.65, -0.55, 0.425],
	[0.38, 1.42, -0.3, 0.665, -0.28, 0.41],
	[0.5, 1.4, -0.07, 0.67, 0.0, 0.4],
	[0.6, 1.41, 0.13, 0.665, 0.27, 0.4],
	[0.69, 1.45, 0.29, 0.7, 0.54, 0.385],
	[0.77, 1.51, 0.4, 0.83, 0.76, 0.33],
	[0.84, 1.58, 0.5, 1.02, 0.89, 0.265],
	[0.92, 1.66, 0.59, 1.2, 0.94, 0.205],
	[1.0, 1.78, 0.68, 1.4, 0.98, 0.18],
]
## The legs from inside the body down into the cuff: [y, z, half width, half depth].
const LEG_FRONT := [
	[0.24, -0.02, 0.03, 0.04],
	[0.17, -0.01, 0.1, 0.12],
	[0.02, 0.0, 0.15, 0.18],
	[-0.16, 0.01, 0.142, 0.165],
	[-0.32, 0.01, 0.114, 0.128],
	[-0.46, 0.0, 0.094, 0.102],
	[-0.6, 0.0, 0.09, 0.094],
	[-0.7, 0.0, 0.08, 0.085],
]
const LEG_HIND := [
	[0.26, 0.02, 0.03, 0.04],
	[0.18, 0.02, 0.11, 0.16],
	[0.02, 0.02, 0.18, 0.26],
	[-0.16, 0.03, 0.175, 0.24],
	[-0.33, 0.0, 0.135, 0.165],
	[-0.47, -0.05, 0.102, 0.116],
	[-0.6, -0.07, 0.092, 0.098],
	[-0.75, -0.06, 0.082, 0.087],
]
## The tail's curve from the dock (a Bézier): back, up and over.
const TAIL: Array[Vector3] = [Vector3(0, -0.05, 0.12), Vector3(0, -0.02, -0.36), Vector3(0, 0.38, -0.54), Vector3(0, 0.62, -0.16)]
## The saddle cloth's reach along the body (t).
const CLOTH := Vector2(0.285, 0.665)
## Where the garland lies on the neck (t).
const GARLAND := 0.835


static func build(v: MountVisual) -> void:
	v.sculpt(v.body, "stag/body", _body)
	v.sculpt(v.body, "stag/spots", _spots, true)
	v.seat = MeshKit.pivot(v.body, "Seat", SEAT)
	# The garland's crescent dangles over the chest's fluff.
	var charm := MeshKit.pivot(v.body, "Charm", body_pt(GARLAND, -PI * 0.5, 0.075))
	v.sculpt(charm, "stag/charm", _charm, true, true)
	v._sway.append([charm, 0.4, 1.0])
	v.head = MeshKit.pivot(v.body, "Head", NECK_TOP)
	v.sculpt(v.head, "stag/head", _head)
	v.sculpt(v.head, "stag/antlers", _antlers, true)
	v.blinks(v.sculpt(v.head, "stag/eyes", _eyes, true), v.sculpt(v.head, "stag/eyes_shut", _eyes_shut, true))
	for side: float in [-1.0, 1.0]:
		var ear := MeshKit.pivot(v.head, "Ear", EAR_ROOT * Vector3(side, 1, 1))
		v.sculpt(ear, "stag/ear_r" if side < 0.0 else "stag/ear_l", _ear.bind(side))
		v._sway.append([ear, side * 0.9, 1.3])
	for spec in [[FRONT_HIP, 0.0], [FRONT_HIP * Vector3(-1, 1, 1), 0.45], [HIND_HIP, PI], [HIND_HIP * Vector3(-1, 1, 1), PI + 0.45]]:
		var hind := (spec[0] as Vector3).z < 0.0
		var leg := v._leg(spec[0], spec[1], 0.58)
		v.sculpt(leg, "stag/leg_hind" if hind else "stag/leg_front", _leg.bind(hind))
	v.tail = MeshKit.pivot(v.body, "Tail", DOCK)
	v.sculpt(v.tail, "stag/tail", _tail)


# ---------------------------------------------------------------------------
# Tools of this file
# ---------------------------------------------------------------------------

## A skin over a grid of points: `rows` rows of `cols` + 1 points (with `wrap` the last
## column lies on the first). Seen from outside, the columns run anticlockwise when the rows
## come towards the eye: the normals and the winding both follow from that.
static func _sheet(s: MountSculpt, rows: int, cols: int, pts: PackedVector3Array, tones: PackedColorArray, wrap := false) -> void:
	var base := s.verts.size()
	var n := cols + 1
	var normals := PackedVector3Array()
	normals.resize(pts.size())
	for i in rows:
		var up := mini(i + 1, rows - 1) * n
		var down := maxi(i - 1, 0) * n
		for j in n:
			var right := (j + 1 if j < cols else 1) if wrap else mini(j + 1, cols)
			var left := (j - 1 if j > 0 else cols - 1) if wrap else maxi(j - 1, 0)
			normals[i * n + j] = (pts[i * n + right] - pts[i * n + left]).cross(pts[up + j] - pts[down + j]).normalized()
	# A row drawn together in a point has no normals of its own: it takes its neighbour's mean.
	for i: int in [0, rows - 1]:
		if pts[i * n].distance_squared_to(pts[i * n + cols / 2]) < 1e-5 and pts[i * n].distance_squared_to(pts[i * n + cols / 4]) < 1e-5:
			var near := (1 if i == 0 else rows - 2) * n
			var mean := Vector3.ZERO
			for j in cols:
				mean += normals[near + j]
			for j in n:
				normals[i * n + j] = mean.normalized()
	s.verts.append_array(pts)
	s.norms.append_array(normals)
	s.cols.append_array(tones)
	for i in rows - 1:
		for j in cols:
			var a := base + i * n + j
			s.idx.append_array([a, a + n, a + 1, a + 1, a + n, a + n + 1])


## A round-ended tube along `path`: radii[i] is Vector2(across `lit`, along it), tones[i] its
## colour. `lit` is the side the tube is lightest on (never along the path): with `shade` it
## runs from a darker underside to a lighter top, so that even glow paint looks round.
static func _tube(s: MountSculpt, path: Array, radii: Array, tones: Array, sides := 6, lit := Vector3.UP, shade := 0.0) -> void:
	var rings := []
	var last := path.size() - 1
	for i in path.size() + 2:
		var k := mini(i, last)
		var t := ((path[mini(k + 1, last)] as Vector3) - (path[maxi(k - 1, 0)] as Vector3)).normalized()
		var w := (lit - t * lit.dot(t)).normalized()
		var r: Vector2 = radii[mini(k, radii.size() - 1)]
		var tone: Color = tones[mini(k, tones.size() - 1)]
		var at: Vector3 = path[k]
		if i > last:
			# The round end.
			at += t * minf(r.x, r.y) * (0.65 if i == last + 1 else 0.95)
			r *= 0.7 if i == last + 1 else 0.05
		rings.append({"c": at, "u": w.cross(t) * maxf(r.x, 0.0006), "w": w * maxf(r.y, 0.0006),
			"top": tone.lightened(shade * 0.7), "mid": tone, "low": tone.darkened(shade)})
	s.loft(rings, sides)


## A lock of fluff: a plump drop from `root` along `dir`, bending by `fall` and running out
## in a soft point; `n` is the way it faces, `size` its half width and half thickness.
static func _fluff(s: MountSculpt, root: Vector3, dir: Vector3, fall: Vector3, n: Vector3, length: float, size: Vector2, from: Color, to: Color, sides := 7) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in 6:
		var h := float(i) / 5.0
		path.append(root + (dir * h + fall * h * h) * length)
		radii.append(size * (sin(PI * pow(0.16 + 0.84 * h, 0.8)) + 0.03))
		tones.append(from.lerp(to, smoothstep(0.1, 0.65, h)))
	_tube(s, path, radii, tones, sides, n, 0.08)


## A leaf: folded along its rib, bending down at the tip by `droop`.
static func _leaf(s: MountSculpt, root: Vector3, dir: Vector3, n: Vector3, length: float, width: float, from: Color, to: Color, droop := 0.25) -> void:
	dir = dir.normalized()
	var across := n.cross(dir).normalized()
	var up := dir.cross(across).normalized()
	var pts := PackedVector3Array()
	var tones := PackedColorArray()
	for i in 6:
		var h := float(i) / 5.0
		var w := width * pow(sin(PI * pow(h, 0.75)), 0.8) + 0.0008
		for j in 3:
			var k := 1.0 - float(j)
			pts.append(root + dir * length * h - up * (length * droop * h * h - absf(k) * w * 0.35) + across * k * w)
			tones.append(from.lerp(to, h * 0.7 + absf(k) * 0.3))
	# The rows run away from the root: turned round, the leaf's face looks along n.
	_sheet(s, 6, 2, pts, tones)


## A five-petalled flower lying on a surface: `n` the way it faces, r its half size.
static func _flower(s: MountSculpt, c: Vector3, n: Vector3, r: float, petal: Color, turn := 0.0) -> void:
	n = n.normalized()
	var x := n.cross(Vector3.UP if absf(n.y) < 0.9 else FWD).normalized()
	var y := n.cross(x)
	for i in 5:
		var a := turn + TAU * float(i) / 5.0
		var out := x * cos(a) + y * sin(a)
		s.dome(c + out * r * 0.56 + n * r * 0.1, n - out * 0.35, out, r * 0.42, r * 0.5, r * 0.2, petal.lightened(0.12), petal.darkened(0.14), 7, 2)
	s.dome(c + n * r * 0.14, n, y, r * 0.27, r * 0.27, r * 0.24, POLLEN.lightened(0.2), POLLEN, 7, 1)


# ---------------------------------------------------------------------------
# The body's skin
# ---------------------------------------------------------------------------

## A ring of the skin at t: [middle, half width, up to the back, up from the belly].
static func _ring(t: float) -> Array:
	var k := MountSculpt.sample(BODY, t)
	var top := Vector3(0, k[1], k[2])
	var low := Vector3(0, k[3], k[4])
	var c := low.lerp(top, 0.46)
	return [c, float(k[5]), top - c, c - low]


## A point on ring r at angle a (0 the +X flank, PI/2 the spine), `lift` off the skin.
static func _on(r: Array, a: float, lift := 0.0) -> Vector3:
	var w: Vector3 = r[2] if sin(a) >= 0.0 else r[3]
	var p := (r[0] as Vector3) + X * float(r[1]) * cos(a) + w * sin(a)
	return p + _out(r, a) * lift if lift != 0.0 else p


## The way out of the skin there.
static func _out(r: Array, a: float) -> Vector3:
	var w: Vector3 = r[2] if sin(a) >= 0.0 else r[3]
	return (X * cos(a) / float(r[1]) + w * sin(a) / w.length_squared()).normalized()


static func body_pt(t: float, a: float, lift := 0.0) -> Vector3:
	return _on(_ring(t), a, lift)


static func body_out(t: float, a: float) -> Vector3:
	return _out(_ring(t), a)


## The coat: rose along the back, cream flanks, an ivory belly and breast, the lavender of
## the shade low between the legs.
static func _coat(t: float, a: float) -> Color:
	var h := sin(a)
	var out := CREAM.lerp(ROSE, smoothstep(-0.15, 0.75, h))
	out = out.lerp(DEEP, smoothstep(0.86, 1.0, h) * 0.45)
	out = out.lerp(IVORY, smoothstep(0.0, -0.8, h))
	out = out.lerp(LAVENDER, smoothstep(-0.6, -1.0, h) * smoothstep(0.75, 0.6, t) * smoothstep(0.08, 0.2, t) * 0.55)
	# The breast.
	return out.lerp(IVORY, smoothstep(0.7, 0.85, t) * smoothstep(0.45, -0.2, h))


static func _body(s: MountSculpt) -> void:
	var rows := 38
	var cols := 24
	var pts := PackedVector3Array()
	var tones := PackedColorArray()
	for i in rows:
		# Closer together where the rump closes.
		var t := pow(float(i) / float(rows - 1), 1.5)
		var r := _ring(t)
		for j in cols + 1:
			var a := TAU * float(j) / float(cols)
			pts.append(_on(r, a))
			tones.append(_coat(t, a))
	_sheet(s, rows, cols, pts, tones, true)
	_breast(s)
	_saddle(s)
	_garland(s)


## The breast's heart of fluff: two bibs of fur, one over the other, long in the middle and
## short at the sides, soft grooves parting their locks down to a hem of points.
static func _breast(s: MountSculpt) -> void:
	# [length down the skin (t), half spread (radians), locks, how far it stands off]
	for bib: Array in [[0.215, 1.12, 9, 0.05], [0.115, 1.0, 8, 0.075]]:
		var locks := float(bib[2])
		var cols := int(bib[2]) * 4
		var pts := PackedVector3Array()
		var tones := PackedColorArray()
		for v: float in [0.0, 0.12, 0.32, 0.54, 0.75, 0.9, 1.0]:
			for j in cols + 1:
				var u := float(j) / float(cols) * 2.0 - 1.0
				var lock := absf(sin((u + 1.0) * 0.5 * locks * PI))
				var reach := float(bib[0]) * (1.0 - 0.6 * pow(absf(u), 1.6)) * (0.8 + 0.2 * lock)
				var puff := float(bib[3]) * pow(sin(PI * (0.06 + 0.92 * v * v * 0.35 + 0.6 * v)), 0.7) * (1.0 - pow(absf(u), 5.0))
				pts.append(body_pt(0.84 - v * reach, -PI * 0.5 + u * float(bib[1]), puff * (0.72 + 0.28 * lock) - (0.006 if v == 1.0 else 0.0)))
				var groove := (1.0 - lock) * smoothstep(0.1, 0.5, v)
				tones.append(CREAM.lerp(IVORY.lightened(0.05), smoothstep(0.0, 0.4, v)).lerp(ROSE.lerp(LAVENDER, 0.5), groove * 0.42))
		_sheet(s, 7, cols, pts, tones)


## The fawn's spots: two rows along the spine, more over the rump and a few on the shoulder.
static func _spots(s: MountSculpt) -> void:
	# [t, angle down from the spine (degrees), half size]
	for k: Array in [[0.245, 17.0, 0.034], [0.195, 24.0, 0.046], [0.14, 28.0, 0.05], [0.088, 36.0, 0.04],
			[0.25, 42.0, 0.052], [0.19, 52.0, 0.058], [0.125, 62.0, 0.05], [0.235, 68.0, 0.042], [0.17, 80.0, 0.044],
			[0.26, 88.0, 0.03], [0.21, 100.0, 0.03], [0.705, 50.0, 0.036], [0.7, 72.0, 0.046], [0.75, 66.0, 0.03], [0.68, 92.0, 0.03]]:
		for side: float in [-1.0, 1.0]:
			var a := PI * 0.5 - side * deg_to_rad(float(k[1]))
			var n := body_out(float(k[0]), a)
			var c := body_pt(float(k[0]), a, 0.003)
			var r := float(k[2])
			var first := s.cols.size()
			s.dome(c, n, Vector3.UP, r, r * 0.92, r * 0.3, AQUA, AQUA.lerp(AQUA_DEEP, 0.3), 12, 2)
			# Brightest in the middle: a light under the coat, not a button on it.
			for i in 13:
				s.cols[first + i] = GLINT if i == 0 else AQUA_HI


# ---------------------------------------------------------------------------
# The saddle
# ---------------------------------------------------------------------------

## How far down from the spine the cloth hangs at u (0 its back edge, 1 its front one).
static func _hem(u: float) -> float:
	return deg_to_rad(58.0 + 42.0 * pow(sin(PI * clampf(u, 0.0, 1.0)), 0.65))


static func _cloth_pt(u: float, k: float, lift: float) -> Vector3:
	return body_pt(lerpf(CLOTH.x, CLOTH.y, u), PI * 0.5 - k * _hem(u), lift)


static func _saddle(s: MountSculpt) -> void:
	# The cloth: moss teal, hanging in a round leaf's shape on each flank.
	var pts := PackedVector3Array()
	var tones := PackedColorArray()
	for i in 15:
		var u := float(i) / 14.0
		var r := _ring(lerpf(CLOTH.x, CLOTH.y, u))
		for j in 21:
			var k := 1.0 - float(j) / 10.0
			pts.append(_on(r, PI * 0.5 - k * _hem(u), 0.016))
			tones.append(TEAL_HI.lerp(TEAL, smoothstep(0.1, 0.6, absf(k))).lerp(TEAL_LOW, smoothstep(0.6, 1.0, absf(k)) * 0.7))
	_sheet(s, 15, 20, pts, tones)
	# Its trim: a gold cord round the edge, a thin mint line inside it.
	for band: Array in [[1.0, 0.0, 0.021, 0.015, GOLD_HI, GOLD], [0.86, 0.075, 0.008, 0.006, MINT, MINT]]:
		var path := []
		var tones2 := []
		var edge := float(band[1])
		for i in 41:
			var h := float(i) / 40.0 * 4.0
			var u := 0.0
			var k := 0.0
			if h < 1.0:
				u = edge
				k = lerpf(-1.0, 1.0, h)
			elif h < 2.0:
				u = lerpf(edge, 1.0 - edge, smoothstep(0.0, 1.0, h - 1.0))
				k = 1.0
			elif h < 3.0:
				u = 1.0 - edge
				k = lerpf(1.0, -1.0, h - 2.0)
			else:
				u = lerpf(1.0 - edge, edge, smoothstep(0.0, 1.0, h - 3.0))
				k = -1.0
			path.append(_cloth_pt(u, k * float(band[0]), 0.02))
			tones2.append(band[4] if h < 1.0 or (h > 2.0 and h < 3.0) else band[5])
		_cord(s, path, Vector2(band[2], band[3]), tones2, 6 if edge == 0.0 else 4)
	for side: float in [-1.0, 1.0]:
		# The motif: a sprig of three leaves on each flank, behind the rider's leg.
		var at := _cloth_pt(0.3, side * 0.7, 0.026)
		var out := body_out(lerpf(CLOTH.x, CLOTH.y, 0.3), PI * 0.5 - side * 0.7 * _hem(0.3))
		for turn: float in [-0.95, 0.0, 0.95]:
			var dir := (Vector3.DOWN * -cos(turn) - FWD * sin(turn)).slide(out).normalized()
			_leaf(s, at, dir, out, 0.13 if turn == 0.0 else 0.105, 0.032, GOLD, GOLD_HI, 0.04)
		s.dome(at, out, Vector3.UP, 0.02, 0.02, 0.014, GOLD_HI, GOLD, 8, 2)
	_seat(s)
	# The girth under the belly.
	pts = PackedVector3Array()
	tones = PackedColorArray()
	for t: float in [0.535, 0.54, 0.575, 0.58]:
		var r := _ring(t)
		for j in 19:
			pts.append(_on(r, lerpf(PI * 0.97, PI * 2.03, float(j) / 18.0), 0.012 if t == 0.54 or t == 0.575 else 0.0))
			tones.append(LILAC_LOW)
	_sheet(s, 4, 18, pts, tones)
	for side: float in [-1.0, 1.0]:
		# The stirrup: a strap down the cloth, a gold bow at its end.
		var a := PI * 0.5 - side * deg_to_rad(52.0)
		var strap := []
		for i in 5:
			strap.append(body_pt(0.52, a - side * deg_to_rad(9.0) * i, 0.03))
		var foot: Vector3 = strap[4]
		strap.append(foot + Vector3(side * 0.01, -0.09, 0))
		_tube(s, strap, [Vector2(0.026, 0.01)], [LILAC, LILAC_LOW], 6, X * side)
		foot += Vector3(side * 0.012, -0.09, 0)
		s.dome(foot + X * side * 0.006, X * side, Vector3.UP, 0.036, 0.036, 0.014, GOLD_HI, GOLD, 10, 2)
		var bow := []
		for i in 13:
			var b := TAU * float(i) / 12.0
			bow.append(foot + Vector3(side * 0.012, -0.105 + cos(b) * 0.085, sin(b) * 0.075))
		_cord(s, bow, Vector2(0.015, 0.015), [GOLD_HI, GOLD, GOLD_LOW, GOLD, GOLD_HI])


## A closed cord through `path` (its last point is its first).
static func _cord(s: MountSculpt, path: Array, size: Vector2, tones: Array, sides := 6) -> void:
	var rings := []
	var n := path.size() - 1
	var mid := Vector3.ZERO
	for i in n:
		mid += (path[i] as Vector3) / float(n)
	for i in path.size():
		var t := ((path[(i + 1) % n] as Vector3) - (path[(i - 1 + n) % n] as Vector3)).normalized()
		var at: Vector3 = path[i]
		var w := (at - mid).slide(t).normalized()
		var tone: Color = tones[i * (tones.size() - 1) / n]
		rings.append({"c": at, "u": w.cross(t) * size.x, "w": w * size.y, "col": tone})
	s.loft(rings, sides)


## The seat: a padded lilac saddle, low in the middle, rising to the pommel and the cantle,
## with gold piping.
static func _seat(s: MountSculpt) -> void:
	var span := deg_to_rad(50.0)
	# [t, height off the back in the middle, how wide]
	var rise := [[0.325, 0.03, 0.8], [0.335, 0.13, 0.92], [0.36, 0.165, 1.0], [0.4, 0.115, 1.0], [0.45, 0.075, 1.0], [0.51, 0.065, 1.0],
		[0.56, 0.085, 0.95], [0.6, 0.135, 0.84], [0.62, 0.13, 0.74], [0.628, 0.03, 0.6]]
	var pts := PackedVector3Array()
	var tones := PackedColorArray()
	for i in 19:
		var t := lerpf(0.325, 0.628, float(i) / 18.0)
		var row := MountSculpt.sample(rise, t)
		var r := _ring(t)
		for j in 15:
			var k := 1.0 - float(j) / 7.0
			var pad := pow(maxf(1.0 - pow(absf(k), 3.2), 0.0), 0.6)
			pts.append(_on(r, PI * 0.5 - k * span * float(row[2]), 0.018 + (float(row[1]) - 0.018) * pad))
			tones.append(LILAC_HI.lerp(LILAC, smoothstep(0.0, 0.6, absf(k))).lerp(LILAC_LOW, smoothstep(0.6, 1.0, absf(k))))
	_sheet(s, 19, 14, pts, tones)
	for step: Array in [[0.352, 0.166], [0.608, 0.137]]:
		var row := MountSculpt.sample(rise, float(step[0]))
		var arc := []
		for i in 13:
			var k := 1.0 - float(i) / 6.0
			var pad := pow(maxf(1.0 - pow(absf(k), 3.2), 0.0), 0.6)
			arc.append(body_pt(float(step[0]), PI * 0.5 - k * span * float(row[2]), 0.018 + (float(step[1]) - 0.012) * pad))
		_tube(s, arc, [Vector2(0.017, 0.017)], [GOLD_HI], 6, FWD)
	# The pommel's knob: a gold bud between two leaves.
	var top := body_pt(0.612, PI * 0.5, 0.14)
	s.blob(top + Vector3(0, 0.035, 0.0), X * 0.04, Vector3.UP * 0.05, FWD * 0.04, GOLD_HI, GOLD, 8, 5)


# ---------------------------------------------------------------------------
# The garland
# ---------------------------------------------------------------------------
static func _garland(s: MountSculpt) -> void:
	var r := _ring(GARLAND)
	var vine := []
	for i in 25:
		vine.append(_on(r, TAU * float(i) / 24.0, 0.022))
	_cord(s, vine, Vector2(0.024, 0.02), [LEAF_LOW, LEAF])
	var along := (body_pt(GARLAND + 0.03, 0.0) - body_pt(GARLAND - 0.03, 0.0)).normalized()
	for i in 14:
		var a := TAU * (float(i) + 0.5) / 14.0
		var at := _on(r, a, 0.03)
		var out := _out(r, a)
		var round_dir := (_on(r, a + 0.1) - _on(r, a - 0.1)).normalized()
		# Beside the rider's boots only small, flat leaves; full everywhere else.
		var full := 1.0 - 0.45 * smoothstep(0.0, 0.3, sin(a)) * smoothstep(0.98, 0.8, sin(a))
		# Leaves to both sides of the vine, under the flowers.
		for way: float in [-1.0, 1.0]:
			_leaf(s, at + round_dir * way * 0.02, (along * way + round_dir * 0.6 * way + out * (full - 0.75)).normalized(), out, 0.13 * full, 0.036 * full, LEAF_LOW if way < 0.0 else LEAF, LEAF_HI, 0.3)
		if full < 0.75:
			continue
		var petal: Color = [PETAL_PINK, PETAL_WHITE, PETAL_LILAC][i % 3]
		_flower(s, at + out * 0.018, out, float([0.082, 0.062, 0.07][i % 3]) * full, petal, float(i) * 1.1)


## The crescent moon and its drop of light, hung from the garland (in the charm's space).
static func _charm(s: MountSculpt) -> void:
	_tube(s, [Vector3(0, 0.02, 0), Vector3(0, -0.05, 0.02)], [Vector2(0.008, 0.008)], [AQUA_DEEP, AQUA], 5, FWD)
	var path := []
	var radii := []
	var tones := []
	for i in 13:
		var h := float(i) / 12.0
		var a := deg_to_rad(lerpf(158.0, 382.0, h))
		path.append(Vector3(cos(a) * 0.085, -0.14 + sin(a) * 0.085, 0.025))
		var thick := 0.003 + 0.034 * sin(PI * h)
		radii.append(Vector2(thick, thick * 0.7))
		tones.append(AQUA_HI.lerp(AQUA.lerp(AQUA_DEEP, 0.35), sin(PI * h)))
	_tube(s, path, radii, tones, 8, FWD, 0.25)
	s.blob(Vector3(0, -0.125, 0.03), X * 0.024, Vector3.UP * 0.034, FWD * 0.02, Color("fff6c8"), Color("ffc95e"), 8, 4)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------

## The head's skin along the unit direction d from the skull's middle: a round skull, plump
## cheeks and a tiny muzzle.
static func head_pt(d: Vector3, lift := 0.0) -> Vector3:
	var muzzle := maxf(d.dot(Vector3(0, -0.36, 0.933)), 0.0)
	var cheek := maxf(Vector3(absf(d.x), d.y, d.z).dot(Vector3(0.72, -0.5, 0.48)), 0.0)
	var k := 1.0 + 0.27 * pow(muzzle, 14.0) + 0.05 * pow(cheek, 6.0)
	return SKULL + d * SKULL_R * k + d * lift


static func _face_tone(d: Vector3) -> Color:
	var out := CREAM.lerp(ROSE, smoothstep(0.25, 0.95, d.y - d.z * 0.12))
	# A deeper blaze down the brow; ivory muzzle, cheeks and rings round the eyes.
	out = out.lerp(DEEP, 0.35 * smoothstep(0.26, 0.05, absf(d.x)) * smoothstep(0.35, 0.8, d.y))
	var around := Vector3(absf(d.x), d.y, d.z).distance_to(EYE.normalized())
	out = out.lerp(IVORY, smoothstep(0.62, 0.36, around) * 0.85)
	out = out.lerp(IVORY, smoothstep(-0.05, -0.45, d.y))
	out = out.lerp(IVORY, smoothstep(0.8, 0.93, d.dot(Vector3(0, -0.36, 0.933))))
	out = out.lerp(LAVENDER, smoothstep(-0.7, -1.0, d.y) * 0.5)
	var blush := Vector3(absf(d.x), d.y, d.z).distance_to(Vector3(0.72, -0.44, 0.54).normalized())
	return out.lerp(BLUSH, smoothstep(0.27, 0.05, blush) * 0.85)


static func _head(s: MountSculpt) -> void:
	var rows := 27
	var cols := 34
	var pts := PackedVector3Array()
	var tones := PackedColorArray()
	for i in rows:
		var phi := PI * float(i) / float(rows - 1)
		for j in cols + 1:
			var a := TAU * float(j) / float(cols)
			var d := Vector3(cos(a) * sin(phi), sin(a) * sin(phi), -cos(phi))
			pts.append(head_pt(d))
			tones.append(_face_tone(d))
	_sheet(s, rows, cols, pts, tones, true)
	# The nose: a small rosy violet button.
	var tip := head_pt(Vector3(0, -0.26, 0.966).normalized())
	s.blob(tip, X * 0.058, Vector3.UP * 0.036, FWD * 0.036, NOSE.lightened(0.18), NOSE.darkened(0.15), 12, 6)
	# The smile: two little curls under it.
	for side: float in [-1.0, 1.0]:
		var smile := []
		for i in 8:
			var h := float(i) / 7.0
			var d := Vector3(side * 0.13 * h, -0.4 - 0.055 * sin(h * PI * 0.8), 0.92).normalized()
			smile.append(head_pt(d, 0.003))
		_tube(s, smile, [Vector2(0.009, 0.007)], [NOSE.darkened(0.25)], 5, FWD)
		# The antlers' foot: a soft ring of fur.
		var root := antler_root(side)
		var dir := (root - SKULL).normalized()
		var x := dir.cross(FWD).normalized()
		var collar := []
		for i in 13:
			var a := TAU * float(i) / 12.0
			collar.append(root - dir * 0.004 + (x * cos(a) + dir.cross(x) * sin(a)) * 0.05)
		_cord(s, collar, Vector2(0.026, 0.024), [CREAM, IVORY, CREAM])
	# The forelock: three locks falling over the brow.
	for k: Array in [[-0.05, -0.32, 0.17], [0.05, 0.36, 0.16], [0.0, 0.05, 0.21]]:
		var from := head_pt(Vector3(float(k[0]), 0.96, 0.24).normalized(), -0.01)
		_fluff(s, from, Vector3(float(k[1]), 0.3, 0.85).normalized(), Vector3(float(k[1]) * 0.3, -0.75, 0.0), Vector3(0, 0.8, 0.6), float(k[2]), Vector2(0.045, 0.028), CREAM, IVORY)
	_antler_blossoms(s)


## The ear on `side` (its root's space): a big soft leaf, held out and a little back, its tip
## drooping; rosy inside.
static func _ear(s: MountSculpt, side: float) -> void:
	var rings := []
	var dir := Vector3(side * 0.88, 0.5, -0.16).normalized()
	var face := Vector3(side * 0.12, 0.12, 1.0).slide(dir).normalized()
	for i in 11:
		var h := float(i) / 10.0
		var width := 0.13 * pow(sin(PI * pow(0.12 + 0.88 * h, 0.8)), 0.9) + 0.002
		var c := dir * (0.5 * h - 0.05) + Vector3(side * 0.02, -0.17, -0.04) * h * h
		var t := (dir * 0.5 + Vector3(side * 0.02, -0.17, -0.04) * 2.0 * h).normalized()
		var w := face.slide(t).normalized()
		var pink := EAR_PINK.lerp(IVORY, smoothstep(0.75, 1.0, h))
		# Nearly flat in front, round behind.
		rings.append({"c": c, "u": w.cross(t) * width, "w": w * width * 0.1, "w2": w * width * 0.42,
			"top": pink.lerp(BLUSH, 0.4 * (1.0 - h)), "mid": IVORY, "low": ROSE.lerp(DEEP, h * 0.5)})
	s.loft(rings, 12)


# ---------------------------------------------------------------------------
# Antlers (glow)
# ---------------------------------------------------------------------------
static func antler_root(side: float) -> Vector3:
	return head_pt(Vector3(side * 0.42, 0.9, 0.02).normalized())


## The beam's curve: out, then up, its tip turning in again (a lyre round the rider).
static func _beam(side: float, h: float) -> Vector3:
	var root := antler_root(side) - Vector3(side * 0.01, 0.04, 0)
	return root.bezier_interpolate(root + Vector3(side * 0.13, 0.13, -0.04), root + Vector3(side * 0.5, 0.08, -0.1), root + Vector3(side * 0.45, 0.35, -0.12), h)


## A tine off the beam at h: from there by `to`, curving up by `bend`.
static func _tine(side: float, h: float, to: Vector3, bend: Vector3) -> Array:
	var from := _beam(side, h)
	var out := []
	for i in 8:
		var k := float(i) / 7.0
		out.append(from + Vector3(side * to.x, to.y, to.z) * k + Vector3(side * bend.x, bend.y, bend.z) * k * k)
	return out


## The tines of one antler: [where on the beam, reach, bend, thickness].
const TINES := [
	[0.2, Vector3(0.0, 0.05, 0.13), Vector3(0.02, 0.1, 0.0), 0.024],
	[0.46, Vector3(-0.02, 0.13, 0.03), Vector3(-0.05, 0.06, 0.02), 0.024],
	[0.7, Vector3(0.12, 0.05, 0.0), Vector3(-0.01, 0.13, 0.0), 0.021],
]


static func _glow_at(h: float) -> Color:
	if h < 0.55:
		return AQUA_DEEP.lerp(AQUA, h / 0.55)
	return AQUA.lerp(GLINT, (h - 0.55) / 0.45)


static func _antlers(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var path := []
		var radii := []
		var tones := []
		for i in 17:
			var h := float(i) / 16.0
			path.append(_beam(side, h))
			radii.append(Vector2.ONE * lerpf(0.043, 0.019, pow(h, 0.8)))
			tones.append(_glow_at(h))
		_tube(s, path, radii, tones, 8, Vector3(side * -0.5, 0.6, 0.6), 0.22)
		for k: Array in TINES:
			var tine := _tine(side, k[0], k[1], k[2])
			radii = []
			tones = []
			for i in tine.size():
				var h := float(i) / float(tine.size() - 1)
				radii.append(Vector2.ONE * float(k[3]) * lerpf(1.0, 0.62, h))
				tones.append(_glow_at(lerpf(float(k[0]), 1.0, h)))
			_tube(s, tine, radii, tones, 8, Vector3(side * -0.5, 0.6, 0.6), 0.22)
	# The mark on the brow: a leaf of light with two small drops.
	for k: Array in [[0.0, 0.5, 0.075, 0.13], [-0.13, 0.42, 0.034, 0.05], [0.13, 0.42, 0.034, 0.05]]:
		_decal(s, Vector3(float(k[0]), float(k[1]), 0.84).normalized(), Vector2.ZERO, Vector2(k[2], k[3]), 0.005, 0.008, AQUA_HI, AQUA, 12, true)


## The leaves and blossoms growing on the antlers (lit, in the head's mesh).
static func _antler_blossoms(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var at := _beam(side, 0.33) + Vector3(side * 0.01, 0.02, 0.035)
		_leaf(s, at, Vector3(side * 0.7, 0.35, 0.5), Vector3(0, 0.6, 0.8), 0.12, 0.034, LEAF, LEAF_HI)
		_leaf(s, at, Vector3(side * -0.75, 0.25, 0.5), Vector3(0, 0.6, 0.8), 0.1, 0.03, LEAF_LOW, LEAF_HI)
		_flower(s, at + Vector3(0, 0.0, 0.015), Vector3(side * 0.2, 0.35, 1.0), 0.062, PETAL_PINK if side > 0.0 else PETAL_WHITE, 0.3)
		var high := _beam(side, 0.74)
		_leaf(s, high, Vector3(side * -0.8, 0.3, 0.35), Vector3(0, 0.5, 0.9), 0.095, 0.027, LEAF, LEAF_HI)
		_flower(s, high + Vector3(0, 0, 0.026), Vector3(side * 0.3, 0.2, 1.0), 0.04, PETAL_WHITE if side > 0.0 else PETAL_LILAC, 0.0)


# ---------------------------------------------------------------------------
# Eyes (glow)
# ---------------------------------------------------------------------------

## A patch of paint lying on the head round the direction n: its middle `at` and half sizes
## `r` in the plane across n, `lift` off the skin, `bulge` more at its middle; `leaf` pinches
## it to a point above and below; `mid` is the colour halfway down.
static func _decal(s: MountSculpt, n: Vector3, at: Vector2, r: Vector2, lift: float, bulge: float, top: Color, low: Color, sides := 20, leaf := false, mid := Color.TRANSPARENT) -> void:
	var x := Vector3.UP.cross(n).normalized()
	var y := n.cross(x)
	var pts := PackedVector3Array()
	var tones := PackedColorArray()
	for i in 4:
		var k := float(i) / 3.0
		for j in sides + 1:
			var a := TAU * float(j) / float(sides)
			var p := Vector2(cos(a), sin(a)) * k
			if leaf:
				p.x *= 1.0 - absf(p.y) * 0.75
			var d := (n + x * (at.x + p.x * r.x) + y * (at.y + p.y * r.y)).normalized()
			pts.append(head_pt(d, lift + bulge * (1.0 - k * k)))
			var down := 0.5 - 0.5 * sin(a) * k
			if mid.a > 0.0:
				tones.append(top.lerp(mid, down * 2.0) if down < 0.5 else mid.lerp(low, smoothstep(0.5, 0.95, down)))
			else:
				tones.append(top.lerp(low, down))
	# From the middle outwards the columns run the other way round for the eye.
	var back := PackedVector3Array()
	var back_tones := PackedColorArray()
	for i in range(3, -1, -1):
		back.append_array(pts.slice(i * (sides + 1), (i + 1) * (sides + 1)))
		back_tones.append_array(tones.slice(i * (sides + 1), (i + 1) * (sides + 1)))
	_sheet(s, 4, sides, back, back_tones, true)


## A line of lash on the head round n, through points of the plane across n.
static func _lash(s: MountSculpt, n: Vector3, pts: Array, thick: Array, lift := 0.018) -> void:
	var x := Vector3.UP.cross(n).normalized()
	var y := n.cross(x)
	var path := []
	var radii := []
	for i in pts.size():
		var p: Vector2 = pts[i]
		path.append(head_pt((n + x * p.x + y * p.y).normalized(), lift))
		radii.append(Vector2.ONE * float(thick[mini(i, thick.size() - 1)]))
	_tube(s, path, radii, [LASH], 6, n)


static func _eyes(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var n := (EYE * Vector3(side, 1, 1)).normalized()
		_decal(s, n, Vector2.ZERO, Vector2(0.29, 0.36), 0.005, 0.012, LASH, LASH_LOW)
		# The iris: deep violet under the lid, violet, then the glow's aqua welling up from below.
		_decal(s, n, Vector2(0, -0.018), Vector2(0.262, 0.332), 0.01, 0.014, IRIS_TOP, IRIS_LOW, 20, false, IRIS)
		_decal(s, n, Vector2(0, 0.03), Vector2(0.135, 0.18), 0.017, 0.014, LASH, IRIS_TOP)
		# The light in it: a big glint above, a small one below, both towards the sun.
		_decal(s, n, Vector2(0.09, 0.14), Vector2(0.105, 0.115), 0.026, 0.012, Color.WHITE, Color.WHITE, 12)
		_decal(s, n, Vector2(-0.11, -0.15), Vector2(0.05, 0.055), 0.026, 0.01, Color.WHITE, Color.WHITE, 10)
		_lashes(s, n, side, false)
	# A wet glint on the nose.
	_decal(s, Vector3(0.03, -0.215, 0.975).normalized(), Vector2.ZERO, Vector2(0.035, 0.02), 0.038, 0.004, NOSE_GLINT, NOSE_GLINT, 8)


static func _eyes_shut(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var n := (EYE * Vector3(side, 1, 1)).normalized()
		_lashes(s, n, side, true)


## The upper lid's line and three lashes at its outer end; shut, the lid hangs in a happy arc.
static func _lashes(s: MountSculpt, n: Vector3, side: float, shut: bool) -> void:
	var lid := []
	var thick := []
	for i in 11:
		var k := float(i) / 10.0 * 2.0 - 1.0
		if shut:
			lid.append(Vector2(k * 0.29, 0.06 - 0.17 * k * k))
			thick.append(0.013 * sqrt(1.05 - k * k * 0.9))
		else:
			var a := PI * 0.5 - k * 1.2
			lid.append(Vector2(cos(a) * 0.285, sin(a) * 0.355))
			thick.append(0.015 * sqrt(1.05 - k * k * 0.95))
	_lash(s, n, lid, thick, 0.01)
	for i in 3:
		var a := lerpf(0.95, 0.25, float(i) / 2.0)
		var from := Vector2(cos(a) * 0.28 * side, sin(a) * 0.35)
		if shut:
			from = Vector2(side * lerpf(0.13, 0.27, float(i) / 2.0), lerpf(0.03, -0.08, float(i) / 2.0))
		var out := Vector2(side * lerpf(0.5, 1.0, float(i) / 2.0), lerpf(0.85, 0.3, float(i) / 2.0)).normalized()
		_lash(s, n, [from, from + out * 0.06, from + out * 0.12 + Vector2(0, 0.025)], [0.011, 0.008, 0.002], 0.012)


# ---------------------------------------------------------------------------
# Legs and tail
# ---------------------------------------------------------------------------
static func _leg(s: MountSculpt, hind: bool) -> void:
	var keys: Array = LEG_HIND if hind else LEG_FRONT
	var ground := -(HIND_HIP.y if hind else FRONT_HIP.y)
	var top := float(keys[0][0])
	var bottom := float(keys[keys.size() - 1][0])
	var rings := []
	for i in 17:
		var y := lerpf(top, bottom, float(i) / 16.0)
		var k := MountSculpt.sample(keys, y)
		# As pale as the flank where it leaves the body, rosier down to the cuff.
		var tone := CREAM.lerp(IVORY, 0.45 * smoothstep(-0.3, 0.0, y)).lerp(ROSE, smoothstep(-0.1, -0.55, y) * 0.7)
		rings.append({"c": Vector3(0, y, k[1]), "u": X * float(k[2]), "w": FWD * float(k[3]),
			"top": tone.lerp(IVORY, 0.35), "mid": tone, "low": tone.lerp(LAVENDER, 0.35)})
	s.loft(rings, 14)
	var foot := MountSculpt.sample(keys, ground + 0.24)
	var z := float(foot[1]) + 0.01
	# The hoof: two round pearly toes.
	for side: float in [-1.0, 1.0]:
		var toe := []
		for step: Array in [[0.17, 0.05, 0.075, HOOF_HI], [0.11, 0.058, 0.095, HOOF_HI], [0.055, 0.064, 0.112, HOOF], [0.015, 0.063, 0.115, HOOF_LOW], [0.0, 0.054, 0.1, HOOF_LOW], [0.0, 0.002, 0.004, HOOF_LOW]]:
			toe.append({"c": Vector3(side * 0.053, ground + float(step[0]), z + 0.02 + (0.17 - float(step[0])) * 0.14), "u": X * float(step[1]), "w": FWD * float(step[2]), "col": step[3]})
		s.loft(toe, 10)
	# The cuff: a collar of fluff over it, its locks parted by soft grooves.
	var locks := 8
	var cols := locks * 4
	var pts := PackedVector3Array()
	var tones := PackedColorArray()
	for step: Array in [[0.33, 0.07, 0.0], [0.325, 0.108, 0.2], [0.285, 0.142, 0.6], [0.225, 0.158, 0.9], [0.165, 0.154, 1.2], [0.125, 0.128, 1.5], [0.15, 0.06, 0.0]]:
		for j in cols + 1:
			var a := TAU * float(j) / float(cols)
			var lock := absf(cos(a * locks * 0.5))
			var deep := float(step[2])
			var r := float(step[1]) * (1.0 - 0.15 * deep * (1.0 - lock))
			pts.append(Vector3(cos(a) * r, ground + float(step[0]) - 0.04 * deep * lock, z + 0.005 + sin(a) * r * 1.06))
			tones.append(IVORY.lerp(LAVENDER, minf(0.7 * deep, 0.9) * (1.0 - lock)))
	_sheet(s, 7, cols, pts, tones, true)


## The tail (in the dock's space): a big soft plume standing up like a brush: long locks
## running side by side from the rosy root, each ending in its own point, ivory with a tinge
## of the spots' aqua at the very tips.
static func _tail(s: MountSculpt) -> void:
	# [angle round the plume (degrees, 90 = behind), how far along it ends, how far out it lies]
	for lock: Array in [[90.0, 1.0, 0.0], [90.0, 0.8, 1.0], [35.0, 0.88, 0.95], [145.0, 0.88, 0.95], [-15.0, 0.76, 1.0], [195.0, 0.76, 1.0],
			[-60.0, 0.86, 0.85], [240.0, 0.86, 0.85], [62.0, 0.64, 1.25], [118.0, 0.64, 1.25], [8.0, 0.58, 1.2], [172.0, 0.58, 1.2]]:
		var a := deg_to_rad(float(lock[0]))
		var path := []
		var radii := []
		var tones := []
		var face := X * cos(a) + Vector3(0, 0.25, -1.0) * sin(a)
		for i in 9:
			var h := float(i) / 8.0
			var at := h * float(lock[1])
			var t := TAIL[0].bezier_derivative(TAIL[1], TAIL[2], TAIL[3], at).normalized()
			var out := X * cos(a) + t.cross(X).normalized() * sin(a)
			var girth := 0.03 + 0.21 * sin(PI * pow(at * 0.9 + 0.05, 1.1))
			# The tips spring a little away from the plume.
			path.append(TAIL[0].bezier_interpolate(TAIL[1], TAIL[2], TAIL[3], at) + out * float(lock[2]) * (girth * 0.62 + 0.05 * h * h * h))
			var thick := (0.045 + 0.09 * sin(PI * pow(h, 0.9) * 0.8)) * pow(1.0 - pow(h, 3.5), 0.8) + 0.002
			radii.append(Vector2(thick * 1.15, thick * 0.9))
			tones.append(ROSE.lerp(CREAM, smoothstep(0.1, 0.35, h)).lerp(IVORY, smoothstep(0.3, 0.6, h)).lerp(TIP, smoothstep(0.75, 1.0, h) * 0.6))
		_tube(s, path, radii, tones, 8, face, 0.16)
