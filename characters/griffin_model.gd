class_name GriffinModel
extends RefCounted
## กริฟฟิน's sculpted body (MountVisual.build): a plump, proud baby griffin, a fluffy eaglet
## in front and a golden lion cub behind. The skins are lofted with MountSculpt; the plumage
## is laid on them feather by feather (_plume: a cupped, rounded vane), in rows like roof
## tiles, on two exact ellipsoids (the breast and the head), so that every feather's root is
## known to lie in the skin. Faces +Z, feet on y = 0.

const X := Vector3.RIGHT
const UP := Vector3.UP
const FWD := Vector3.BACK

# Where the moving parts hang.
const NECK := Vector3(0, 1.43, 0.62)
const SEAT := Vector3(0, 1.43, -0.14)
const DOCK := Vector3(0, 1.12, -0.86)
const FRONT_HIP := Vector3(0.24, 0.77, 0.46)
const HIND_HIP := Vector3(0.255, 0.77, -0.52)
const WING_ROOT := Vector3(0.33, 1.2, -0.4)
## The wrist, where a wing's outer half joins the inner one (the +X wing's space).
const WRIST := Vector3(0.44, 0.0, 0.05)

## The feathered breast: an ellipsoid. BREAST_AXIS points up the neck: the plumage runs
## away from it, down the breast and back along the flanks.
const BREAST := Vector3(0, 1.05, 0.43)
const BREAST_R := Vector3(0.465, 0.5, 0.5)
const BREAST_AXIS := Vector3(0, 0.82, 0.572)
## The head (in the head pivot's space). Its plumage runs back from HEAD_AXIS, the face.
const SKULL := Vector3(0, 0.27, 0.24)
const SKULL_R := Vector3(0.425, 0.39, 0.395)
const HEAD_AXIS := Vector3(0, 0.1, 0.995)

# Palette. The creams are tinted well below white: the toon light lifts them.
const CREAM := Color("bdae94")
const CREAM_HI := Color("c8bba3")
const CREAM_LOW := Color("a68a62")
const CREAM_ROOT := Color("8f7048")
## The cap on the crown.
const CAP := Color("b98f52")
const HONEY := Color("b5823a")
const HONEY_TOP := Color("9e6526")
const HONEY_LOW := Color("bfa06c")
const AMBER := Color("84501c")
const SKY := Color("4590c4")
const SKY_HI := Color("76a8c4")
const SKY_DEEP := Color("2f62ac")
const BEAK := Color("c8801e")
const BEAK_HI := Color("dc9c36")
const BEAK_LOW := Color("a86216")
const TALON := Color("c48e2c")
const TALON_LOW := Color("9c6418")
const CLAW := Color("4a382c")
const ROYAL := Color("2a4aa6")
const ROYAL_TOP := Color("365cbc")
const ROYAL_LOW := Color("1b2f76")
const LEATHER := Color("6a3e26")
const LEATHER_TOP := Color("84502f")
const LEATHER_LOW := Color("4a2a1a")
const GOLD := Color("b5832c")
const GOLD_HI := Color("d4a94c")
const GOLD_LOW := Color("80551c")
const BEAN := Color("b0656a")
const LASH := Color("2a1c2c")

## The lion half, rump to under the breast: [z, centre height, half width, up, down].
const BODY := [
	[-0.96, 1.01, 0.001, 0.001, 0.001],
	[-0.955, 1.01, 0.07, 0.06, 0.065],
	[-0.94, 1.01, 0.135, 0.12, 0.125],
	[-0.9, 1.005, 0.225, 0.2, 0.21],
	[-0.8, 1.0, 0.34, 0.295, 0.315],
	[-0.6, 0.98, 0.42, 0.365, 0.37],
	[-0.38, 0.965, 0.42, 0.37, 0.365],
	[-0.15, 0.96, 0.405, 0.37, 0.35],
	[0.1, 0.98, 0.41, 0.39, 0.37],
	[0.3, 1.01, 0.42, 0.42, 0.4],
	[0.5, 1.03, 0.38, 0.4, 0.38],
]
## The legs from inside the body down: [y, z, half width, half depth].
const LEG_FRONT := [
	[0.22, 0.0, 0.05, 0.06],
	[0.12, 0.0, 0.14, 0.16],
	[-0.06, 0.0, 0.165, 0.19],
	[-0.22, 0.0, 0.145, 0.165],
	[-0.34, 0.0, 0.11, 0.12],
	[-0.4, 0.0, 0.07, 0.075],
]
const LEG_HIND := [
	[0.24, 0.0, 0.05, 0.08],
	[0.15, 0.0, 0.15, 0.22],
	[0.0, 0.02, 0.195, 0.29],
	[-0.15, 0.02, 0.19, 0.26],
	[-0.31, -0.03, 0.138, 0.17],
	[-0.43, -0.06, 0.11, 0.128],
	[-0.54, -0.04, 0.125, 0.14],
	[-0.64, -0.01, 0.14, 0.16],
	[-0.72, 0.0, 0.12, 0.13],
]


static func build(v: MountVisual) -> void:
	v.sculpt(v.body, "griffin/body", _body)
	v.sculpt(v.body, "griffin/gems", _gems, true, true)
	v.seat = MeshKit.pivot(v.body, "Seat", SEAT)
	v.head = MeshKit.pivot(v.body, "Head", NECK)
	v.sculpt(v.head, "griffin/head", _head)
	v.blinks(v.sculpt(v.head, "griffin/eyes", _eyes, true), v.sculpt(v.head, "griffin/eyes_shut", _eyes_shut, true))
	var crest := MeshKit.pivot(v.head, "Crest", SKULL + Vector3(0, 0.27, -0.08))
	v.sculpt(crest, "griffin/crest", _crest)
	v._sway.append([crest, 0.6, 1.3])
	v.tail = MeshKit.pivot(v.body, "Tail", DOCK)
	v.sculpt(v.tail, "griffin/tail", _tail)
	for side: float in [1.0, -1.0]:
		# An inner half that carries the outer one: the tip whips after the arm. The pivots'
		# x and y turns are free (the beat turns z): swept back behind the rider's legs, the
		# trailing edge low.
		var tag := "l" if side > 0.0 else "r"
		var inner := MeshKit.pivot(v.body, "Wing", Vector3(side * WING_ROOT.x, WING_ROOT.y, WING_ROOT.z))
		inner.rotation = Vector3(-0.42, side * 0.3, 0)
		v.sculpt(inner, "griffin/wing_in_" + tag, _wing_inner.bind(side))
		var outer := MeshKit.pivot(inner, "WingTip", Vector3(side * WRIST.x, WRIST.y, WRIST.z))
		v.sculpt(outer, "griffin/wing_out_" + tag, _wing_outer.bind(side))
		v._wings.append([inner, side, 0.66])
		v._wings.append([outer, side, 0.1, 0.7, 0.9])
	v._wing_amp = 0.3
	for spec: Array in [[1.0, 0.0], [-1.0, 0.45]]:
		var leg := v._leg(Vector3(float(spec[0]) * FRONT_HIP.x, FRONT_HIP.y, FRONT_HIP.z), float(spec[1]), 0.6)
		v.sculpt(leg, "griffin/leg_front", _leg_front)
	for spec: Array in [[1.0, PI], [-1.0, PI + 0.45]]:
		var leg := v._leg(Vector3(float(spec[0]) * HIND_HIP.x, HIND_HIP.y, HIND_HIP.z), float(spec[1]), 0.6)
		v.sculpt(leg, "griffin/leg_hind", _leg_hind)


# ---------------------------------------------------------------------------
# Feathers
# ---------------------------------------------------------------------------

## A feather's colours, root to tip, from [[along 0-1, colour], ..]: the rows of _plume,
## each with its share of the full width (narrow at the root, a round tip).
static func _ramp(stops: Array) -> Array:
	var out := []
	for stop: Array in stops:
		var h := float(stop[0])
		var tip := maxf((h - 0.55) / 0.45, 0.0)
		out.append([h, (0.5 + 0.5 * smoothstep(0.0, 0.45, h)) * sqrt(maxf(1.0 - tip * tip, 0.0)), stop[1]])
	return out


## A short feather of the plumage: a shaded root under its neighbours, a bright round rim.
static func _down(root: Color, mid: Color, tip: Color) -> Array:
	return _ramp([[0.0, root], [0.45, mid], [0.8, tip], [0.92, tip], [0.98, tip], [1.0, tip]])


## A flight feather: cream to gold, then a clean band of sky blue at the tip.
static func _flight(root: Color, mid: Color, tip: Color, end: Color, at := 0.62) -> Array:
	return _ramp([[0.0, root], [at * 0.55, root.lerp(mid, 0.45)], [at, mid], [at + 0.01, tip], [lerpf(at, 1.0, 0.5), tip], [0.91, end], [0.975, end], [1.0, end]])


## One feather: a cupped vane from `root` along `dir`, its face to `n`, half width `w`,
## bending by `bend` (a share of its length) towards the tip, coloured by `rows` (_ramp).
## `cols` columns across; one edge is shaded, so that feathers lying over each other part.
static func _plume(s: MountSculpt, root: Vector3, dir: Vector3, n: Vector3, length: float, w: float, rows: Array, bend := Vector3.ZERO, cols := 2, cup := 0.22, edge := 0.16) -> void:
	var across := dir.cross(n).normalized()
	n = across.cross(dir).normalized()
	var base := s.verts.size()
	for row: Array in rows:
		var h := float(row[0])
		var ww := w * float(row[1])
		var c := root + (dir + bend * h) * length * h
		var tone: Color = row[2]
		# The face turns with the bend.
		var nn := (n - dir * (bend.dot(n) * 2.0 * h)).normalized()
		for j in cols + 1:
			var q := float(j) / float(cols) * 2.0 - 1.0
			# The bands of colour bow towards the tip, as a feather's barbs do.
			s.verts.append(c + across * ww * q - nn * w * cup * q * q - dir * (length * 0.3 * h * (1.0 - h) * q * q if cols > 2 else 0.0))
			s.norms.append((nn + across * q * cup * 1.5).normalized())
			s.cols.append(tone.darkened(edge * maxf(q, 0.0)) if q > 0.0 else tone.lightened(0.12 * (1.0 + q) if cols > 2 else 0.0))
	for i in rows.size() - 1:
		for j in cols:
			var a := base + i * (cols + 1) + j
			s.idx.append_array([a, a + cols + 1, a + 1, a + 1, a + cols + 1, a + cols + 2])


## The frame of an ellipsoid's plumage: [axis, the way angle phi = 0 faces]. Points are
## found by theta (from the axis) and phi (round it, towards +X).
static func _skin(c: Vector3, r: Vector3, axis: Vector3, theta: float, phi: float) -> Array:
	var front := X.cross(axis)
	var ring := front * cos(phi) + X * sin(phi)
	var d := axis * cos(theta) + ring * sin(theta)
	var along := (ring * cos(theta) - axis * sin(theta)) * r
	return [c + d * r, (d / r).normalized(), along.normalized()]


## A row of feathers round an ellipsoid at `theta`, from phi -span to +span (degrees);
## those on the far side of the axis (the crown of the head) in `crown`'s colours.
static func _row(s: MountSculpt, c: Vector3, r: Vector3, axis: Vector3, theta: float, span: float, count: int, length: float, w: float, rows: Array, lift := 0.012, hug := 0.62, stagger := 0.0, crown: Array = []) -> void:
	for i in count:
		var phi := deg_to_rad(lerpf(-span, span, (float(i) + 0.5) / float(count)) + stagger)
		# A little disorder: soft down, not armour.
		var wild := sin(float(i) * 2.4 + theta * 7.0)
		var at := _skin(c, r, axis, deg_to_rad(theta + wild * 1.6), phi)
		var n: Vector3 = at[1]
		var dir: Vector3 = ((at[2] as Vector3) + n.cross(at[2]) * wild * 0.09).normalized()
		_plume(s, (at[0] as Vector3) + n * lift, dir, n, length * (1.0 + wild * 0.07), w, crown if not crown.is_empty() and cos(phi) < -0.45 else rows, -n * length / (r.x * 2.0) * hug)


## A tube whose lit side is its outer one (MountSculpt.tube's shaded order of the axes).
static func _tube(s: MountSculpt, path: Array, radii: Array, tones: Array, sides := 6, ref := Vector3.RIGHT) -> void:
	s.tube(path, radii, tones, sides, ref, 0.001)


# ---------------------------------------------------------------------------
# Body
# ---------------------------------------------------------------------------

## The lion's ring at z, grown by `ku` / `kw` (saddle, straps).
static func _ring(z: float, ku := 1.0, kw := 1.0) -> Dictionary:
	var k := MountSculpt.sample(BODY, z)
	return {"c": Vector3(0, float(k[1]), z), "u": X * float(k[2]) * ku, "w": UP * float(k[3]) * kw, "w2": UP * float(k[4]) * kw}


static func _toned(ring: Dictionary, top: Color, mid: Color, low: Color) -> Dictionary:
	ring["top"] = top
	ring["mid"] = mid
	ring["low"] = low
	return ring


## A point over the lion's skin at z and angle a (degrees; 90 = the spine).
static func _shell(z: float, a: float, k := 1.03) -> Vector3:
	var r := _ring(z, k, k)
	var sn := sin(deg_to_rad(a))
	return (r.c as Vector3) + (r.u as Vector3) * cos(deg_to_rad(a)) + ((r.w if sn >= 0.0 else r.w2) as Vector3) * sn


## An ellipsoid's skin round its axis, coloured from the axis' end to the other.
static func _egg(s: MountSculpt, c: Vector3, r: Vector3, axis: Vector3, from: Color, to: Color, sides: int, bands: int) -> void:
	var front := X.cross(axis)
	var rings := []
	for i in bands + 1:
		var th := PI * float(i) / float(bands)
		var rr := maxf(sin(th), 0.0005)
		rings.append({"c": c + axis * r * cos(th), "u": X * r.x * rr, "w": front * r * rr, "col": from.lerp(to, float(i) / float(bands))})
	s.loft(rings, sides)


static func _body(s: MountSculpt) -> void:
	# The lion: honey gold, darker along the back, pale under the belly.
	var rings := []
	for i in 25:
		# Closer rings where the rump rounds off.
		var h := float(i) / 24.0
		rings.append(_toned(_ring(lerpf(-0.96, 0.5, pow(h, 1.35))), HONEY_TOP, HONEY, HONEY_LOW))
	s.loft(rings, 20)
	# The breast under its feathers.
	_egg(s, BREAST, BREAST_R, BREAST_AXIS, CREAM, CREAM_LOW, 18, 10)
	var soft := _down(CREAM_ROOT, CREAM, CREAM_HI)
	var edge := _down(CREAM_LOW, CREAM, CREAM.lerp(HONEY_LOW, 0.7))
	# Rows from the last to the first; the last ones run raggedly over the gold coat.
	_row(s, BREAST, BREAST_R, BREAST_AXIS, 126.0, 180.0, 13, 0.25, 0.1, _down(HONEY, CAP, HONEY_LOW), 0.0, 0.45, 8.0)
	_row(s, BREAST, BREAST_R, BREAST_AXIS, 114.0, 180.0, 14, 0.27, 0.105, edge, 0.006, 0.5)
	_row(s, BREAST, BREAST_R, BREAST_AXIS, 99.0, 180.0, 15, 0.25, 0.115, soft, 0.012, 0.6, 12.0)
	# (These three stop short of the saddle, or they would stand up through it.)
	_row(s, BREAST, BREAST_R, BREAST_AXIS, 82.0, 132.0, 11, 0.24, 0.115, soft)
	_row(s, BREAST, BREAST_R, BREAST_AXIS, 65.0, 140.0, 10, 0.23, 0.115, soft, 0.014, 0.6)
	_row(s, BREAST, BREAST_R, BREAST_AXIS, 48.0, 150.0, 9, 0.22, 0.105, soft, 0.016, 0.6)
	_ribbon(s)
	_saddle(s)


# ---------------------------------------------------------------------------
# The ribbon and its winged emblem
# ---------------------------------------------------------------------------

## A point of the ribbon at phi (radians; 0 = the breast), `up` across it.
static func _ribbon_at(phi: float, up := 0.0, k := 1.1) -> Vector3:
	var at := _skin(BREAST, BREAST_R * k, BREAST_AXIS, deg_to_rad(45.0 + 9.0 * maxf(cos(phi), 0.0) + up), phi)
	return at[0]


static func _emblem_at() -> Array:
	return _skin(BREAST, BREAST_R * 1.15, BREAST_AXIS, deg_to_rad(57.0), 0.0)


static func _ribbon(s: MountSculpt) -> void:
	# A band of royal blue silk between two gold cords.
	var rings := []
	for i in 33:
		var phi := TAU * float(i) / 32.0
		var a := _ribbon_at(phi, -5.5)
		var b := _ribbon_at(phi, 5.5)
		var n: Vector3 = ((a + b) * 0.5 - BREAST).normalized()
		rings.append({"c": (a + b) * 0.5, "u": (b - a) * 0.5, "w": n * 0.018, "top": ROYAL_TOP, "mid": ROYAL, "low": ROYAL_LOW})
	s.loft(rings, 6)
	for up: float in [-6.0, 6.0]:
		var cord := []
		for i in 33:
			cord.append(_ribbon_at(TAU * float(i) / 32.0, up, 1.112))
		_tube(s, cord, [Vector2(0.011, 0.011)], [GOLD_HI], 5, BREAST_AXIS)
	# The emblem: a gold boss and a small spread wing on each side of it.
	var at := _emblem_at()
	var c: Vector3 = at[0]
	var n: Vector3 = at[1]
	var down: Vector3 = at[2]
	var gold := _ramp([[0.0, GOLD_LOW], [0.4, GOLD], [0.85, GOLD_HI], [1.0, GOLD_HI]])
	for side: float in [1.0, -1.0]:
		for i in 4:
			var a := deg_to_rad(-58.0 + 26.0 * float(i))
			var dir := (X * side * cos(a) - down * sin(a)).normalized()
			_plume(s, c + X * side * 0.04 + n * (0.018 + 0.006 * float(i)), dir, n, 0.12 + 0.03 * float(i), 0.034, gold, -n * 0.12 - down * 0.2, 2, 0.3, 0.3)
	s.dome(c + n * 0.012, n, -down, 0.074, 0.088, 0.04, GOLD_HI, GOLD_LOW, 14, 3)


## The glowing gems: the emblem's and the pommel's, each with its sparkle.
static func _gems(s: MountSculpt) -> void:
	var at := _emblem_at()
	var n: Vector3 = at[1]
	var up: Vector3 = -(at[2] as Vector3)
	_gem(s, (at[0] as Vector3) + n * 0.036, n, up, 0.05)
	_gem(s, _pommel() + Vector3(0, 0.012, 0.03), Vector3(0, 0.5, 0.86), UP, 0.034)


static func _gem(s: MountSculpt, c: Vector3, n: Vector3, up: Vector3, r: float) -> void:
	n = n.normalized()
	s.dome(c, n, up, r, r * 1.2, r * 0.55, Color("2a7fe8"), Color("6fe6ff"), 12, 2)
	s.dome(c + n * r * 0.42 + up * r * 0.45 + up.cross(n) * r * 0.3, n, up, r * 0.26, r * 0.26, r * 0.2, Color.WHITE, Color.WHITE, 8, 1)


# ---------------------------------------------------------------------------
# Saddle
# ---------------------------------------------------------------------------
const CLOTH_BACK := -0.44
const CLOTH_FRONT := 0.2
## The cloth's hem, degrees down from the spine.
const CLOTH_HEM := 74.0


static func _pommel() -> Vector3:
	return Vector3(0, 1.505, 0.17)


static func _saddle(s: MountSculpt) -> void:
	# The cloth: royal blue, draped over the back.
	var rings := []
	for i in 10:
		var z := lerpf(CLOTH_BACK, CLOTH_FRONT, float(i) / 9.0)
		rings.append(_toned(_ring(z, 1.045, 1.045), ROYAL_TOP, ROYAL, ROYAL_LOW))
	s.loft(rings, 16, deg_to_rad(90.0 - CLOTH_HEM), deg_to_rad(90.0 + CLOTH_HEM))
	# Two gold borders, one on the hem, a fine one inside it.
	for step: Array in [[0.0, 0.022, GOLD_HI], [0.055, 0.008, GOLD]]:
		var inset := float(step[0])
		var r := float(step[1])
		var path := []
		var hem := CLOTH_HEM - inset * 140.0
		for i in 9:
			path.append(_shell(lerpf(CLOTH_BACK + inset, CLOTH_FRONT - inset, float(i) / 8.0), 90.0 - hem, 1.055))
		for i in range(1, 16):
			path.append(_shell(CLOTH_FRONT - inset, lerpf(90.0 - hem, 90.0 + hem, float(i) / 15.0), 1.055))
		for i in range(1, 9):
			path.append(_shell(lerpf(CLOTH_FRONT - inset, CLOTH_BACK + inset, float(i) / 8.0), 90.0 + hem, 1.055))
		for i in range(1, 16):
			path.append(_shell(CLOTH_BACK + inset, lerpf(90.0 + hem, 90.0 - hem, float(i) / 15.0), 1.055))
		path.append(path[1])
		_cord(s, path, r, step[2])
	# The seat: brown leather, low in the middle, rising to the pommel and the cantle.
	rings = []
	for step: Array in [[-0.36, 1.05, 1.1], [-0.35, 1.1, 1.3], [-0.31, 1.12, 1.33], [-0.26, 1.12, 1.24], [-0.17, 1.11, 1.13], [-0.06, 1.1, 1.1], [0.05, 1.1, 1.12], [0.12, 1.1, 1.2], [0.17, 1.09, 1.27], [0.2, 1.05, 1.1]]:
		rings.append(_toned(_ring(float(step[0]), float(step[1]), float(step[2])), LEATHER_TOP, LEATHER, LEATHER_LOW))
	s.loft(rings, 14, deg_to_rad(38.0), deg_to_rad(142.0))
	for step: Array in [[-0.33, 1.34], [0.17, 1.28]]:
		var arc := []
		for i in 11:
			var a := deg_to_rad(lerpf(38.0, 142.0, float(i) / 10.0))
			var r := _ring(float(step[0]), 1.12, float(step[1]))
			arc.append((r.c as Vector3) + (r.u as Vector3) * cos(a) + (r.w as Vector3) * sin(a))
		_tube(s, arc, [Vector2(0.02, 0.02)], [GOLD_HI], 5, FWD)
	s.blob(_pommel(), X * 0.055, UP * 0.055, FWD * 0.05, GOLD_HI, GOLD, 8, 5)
	# The girth under the belly.
	rings = []
	for z: float in [-0.12, -0.03]:
		rings.append(_toned(_ring(z, 1.03, 1.03), LEATHER, LEATHER, LEATHER_LOW))
	s.loft(rings, 14, deg_to_rad(162.0), deg_to_rad(378.0))
	var feather := _ramp([[0.0, GOLD_LOW], [0.45, GOLD], [0.85, GOLD_HI], [1.0, GOLD_HI]])
	for side: float in [1.0, -1.0]:
		# The motif: a spray of three gold feathers on the cloth's rear corner.
		for i in 3:
			var fan := float(i) - 1.0
			var root := _shell(-0.2, 90.0 - side * 70.0, 1.06)
			var to := _shell(-0.2 + 0.07 * fan, 90.0 - side * (53.0 + 4.0 * absf(fan)), 1.075)
			var n := Vector3(root.x, root.y - 0.93, 0).normalized()
			_plume(s, root, (to - root).normalized(), n, root.distance_to(to), 0.024, feather, Vector3.ZERO, 2, 0.2, 0.25)
		# The stirrup: a strap lying on the flank, a gold bow at its end.
		var strap := []
		for i in 5:
			strap.append(_shell(-0.02, 90.0 - side * lerpf(50.0, 112.0, float(i) / 4.0), 1.075))
		_tube(s, strap, [Vector2(0.009, 0.032)], [LEATHER_TOP, LEATHER_TOP, LEATHER], 4, FWD)
		var foot: Vector3 = strap[4]
		var bow := []
		for i in 13:
			var a := TAU * float(i) / 12.0
			bow.append(foot + Vector3(side * 0.012, -0.085 + cos(a) * 0.085, sin(a) * 0.075))
		_tube(s, bow, [Vector2(0.014, 0.014)], [GOLD_HI], 5, X)


## A thin round cord along a path that turns every way (the cloth's border).
static func _cord(s: MountSculpt, path: Array, r: float, tone: Color) -> void:
	var rings := []
	for i in path.size():
		var p: Vector3 = path[i]
		var t := ((path[mini(i + 1, path.size() - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var out := Vector3(p.x, p.y - 0.96, 0).normalized()
		var u := out.cross(t).normalized()
		rings.append({"c": p, "u": u * r, "w": -out * r * 0.7, "col": tone})
	s.loft(rings, 5)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------

## A point of the face's skin at x, y from the skull's middle, and its normal.
static func _face(x: float, y: float, k := 1.0) -> Array:
	var r := SKULL_R * k
	var z := sqrt(maxf(1.0 - (x * x) / (r.x * r.x) - (y * y) / (r.y * r.y), 0.0)) * r.z
	return [SKULL + Vector3(x, y, z), Vector3(x / (r.x * r.x), y / (r.y * r.y), z / (r.z * r.z)).normalized()]


static func _head(s: MountSculpt) -> void:
	_egg(s, SKULL, SKULL_R, HEAD_AXIS, CREAM_HI, CREAM, 24, 16)
	# A golden cap: the brow warms towards the crown, a peak of it down the forehead.
	for i in s.verts.size():
		var p := s.verts[i] - SKULL
		s.cols[i] = s.cols[i].lerp(CAP, smoothstep(0.17, 0.33, p.y - absf(p.x) * 0.25 + maxf(0.05 - absf(p.x), 0.0)))
	# The neck, down into the breast.
	_tube(s, [SKULL + Vector3(0, -0.12, -0.08), Vector3(0, 0.02, 0.06), Vector3(0, -0.14, -0.04)], [Vector2(0.3, 0.3), Vector2(0.3, 0.32), Vector2(0.32, 0.34)], [CREAM_LOW], 14)
	# The plumage: rows running back from the face, a ruff over the neck.
	var soft := _down(CREAM_ROOT.lerp(CREAM, 0.35), CREAM, CREAM_HI)
	var nape := _down(CREAM_ROOT, CREAM.lerp(HONEY, 0.25), CREAM.lerp(HONEY, 0.1))
	var cap := _down(HONEY_TOP, CAP, CAP.lerp(CREAM_HI, 0.45))
	_row(s, SKULL, SKULL_R, HEAD_AXIS, 148.0, 180.0, 8, 0.2, 0.1, nape)
	_row(s, SKULL, SKULL_R, HEAD_AXIS, 128.0, 180.0, 12, 0.21, 0.105, nape, 0.01, 0.6, 9.0, cap)
	_row(s, SKULL, SKULL_R, HEAD_AXIS, 108.0, 180.0, 15, 0.2, 0.1, soft, 0.01, 0.55, 0.0, cap)
	_row(s, SKULL, SKULL_R, HEAD_AXIS, 88.0, 180.0, 16, 0.19, 0.095, soft, 0.006, 0.5, 10.0, cap)
	_row(s, SKULL, SKULL_R, HEAD_AXIS, 70.0, 180.0, 15, 0.16, 0.085, _down(CREAM_LOW, CREAM, CREAM_HI), 0.004, 0.55, 0.0, _down(CAP, CAP, CAP.lerp(CREAM_HI, 0.45)))
	# The throat's down, over the ribbon.
	var throat := Vector3(0, 0.03, 0.07)
	for step: Array in [[114.0, 16, 0.16], [92.0, 15, 0.17], [70.0, 13, 0.17]]:
		_row(s, throat, Vector3(0.315, 0.3, 0.33), Vector3(0, 0.93, 0.367), float(step[0]), 180.0, int(step[1]), float(step[2]), 0.085, soft, 0.0, 0.3)
	_beak(s)
	for side: float in [1.0, -1.0]:
		# The brow: a soft gold feather arched over the eye, its outer end low (a kind look).
		var brow := []
		for i in 7:
			var h := float(i) / 6.0
			brow.append(_face(side * lerpf(0.12, 0.275, h), 0.15 + 0.035 * sin(h * PI * 0.8) - 0.035 * h * h, 1.012)[0])
		_tube(s, brow, [Vector2(0.006, 0.006), Vector2(0.015, 0.012), Vector2(0.019, 0.014), Vector2(0.018, 0.014), Vector2(0.015, 0.012), Vector2(0.01, 0.009), Vector2(0.002, 0.002)], [HONEY_TOP, HONEY_TOP, HONEY_TOP, HONEY, HONEY, HONEY, GOLD], 6, FWD)
		# Blush.
		var cheek := _face(side * 0.29, -0.158, 0.997)
		s.dome(cheek[0], cheek[1], UP, 0.062, 0.036, 0.008, Color("cc7d72"), Color("cc7d72"), 12, 2)


## The beak: short and round, a soft hook, a small smile at its corners.
static func _beak(s: MountSculpt) -> void:
	var rings := []
	for k: Array in [[0.3, -0.08, 0.112, 0.09, 0.055], [0.375, -0.085, 0.112, 0.09, 0.05], [0.43, -0.092, 0.1, 0.084, 0.042], [0.485, -0.105, 0.08, 0.07, 0.038], [0.525, -0.126, 0.054, 0.052, 0.036], [0.548, -0.152, 0.03, 0.034, 0.028], [0.552, -0.176, 0.008, 0.01, 0.01]]:
		rings.append({"c": SKULL + Vector3(0, float(k[1]), float(k[0])), "u": X * float(k[2]), "w": UP * float(k[3]), "w2": UP * float(k[4]), "top": BEAK_HI, "mid": BEAK, "low": BEAK_LOW})
	s.loft(rings, 14)
	s.blob(SKULL + Vector3(0, -0.145, 0.38), X * 0.07, UP * 0.036, FWD * 0.09, BEAK_LOW, BEAK_LOW.darkened(0.1), 10, 5)
	for side: float in [1.0, -1.0]:
		var smile := []
		for i in 5:
			var h := float(i) / 4.0
			smile.append(_face(side * lerpf(0.06, 0.15, h), -0.128 - 0.018 * sin(h * PI * 0.8) + 0.034 * h * h, 1.012)[0])
		_tube(s, smile, [Vector2(0.008, 0.008), Vector2(0.009, 0.009), Vector2(0.009, 0.009), Vector2(0.008, 0.008), Vector2(0.004, 0.004)], [LASH.lerp(BEAK_LOW, 0.3)], 5, FWD)
		s.dome(SKULL + Vector3(side * 0.045, -0.026, 0.446), Vector3(side * 0.55, 0.5, 0.65), UP, 0.012, 0.009, 0.003, LEATHER, LEATHER, 8, 1)


const EYE := Vector2(0.218, -0.012)
const EYE_SIZE := 0.124


static func _eye_at(side: float) -> Array:
	var at := _face(side * EYE.x, EYE.y)
	var n := ((at[1] as Vector3) + FWD * 0.35).normalized()
	return [(at[0] as Vector3) - n * 0.004, n]


static func _eyes(s: MountSculpt) -> void:
	for side: float in [1.0, -1.0]:
		var at := _eye_at(side)
		_eye(s, at[0], at[1], side)


## A sapphire eye: MountSculpt.eye's recipe with every layer clear of the one below (their
## rims cut into each other this big), a round baby pupil, light pooled low in the iris and
## a flick of lash at the outer corner.
static func _eye(s: MountSculpt, c: Vector3, n: Vector3, side: float) -> void:
	var x := UP.cross(n).normalized()
	var y := n.cross(x).normalized()
	var b := EYE_SIZE * 0.26
	var z := EYE_SIZE
	s.dome(c, n, y, z * 0.93, z * 1.08, b, LASH, LASH, 22)
	s.dome(c + n * z * 0.09 - y * z * 0.05, n, y, z * 0.79, z * 0.93, b, Color("1b3fae"), Color("49b4ff"), 22)
	s.dome(c + n * z * 0.13 - y * z * 0.5, n, y, z * 0.48, z * 0.36, b * 0.8, Color("49a8fb"), Color("a5efff"), 16, 2)
	s.dome(c + n * z * 0.17 + y * z * 0.06, n, y, z * 0.46, z * 0.56, b * 0.9, Color("141a4c"), Color("20358e"), 18)
	s.dome(c + n * z * 0.27 + y * z * 0.44 + x * z * 0.27, n, y, z * 0.32, z * 0.35, b * 0.6, Color.WHITE, Color.WHITE, 14, 2)
	s.dome(c + n * z * 0.27 - y * z * 0.42 - x * z * 0.3, n, y, z * 0.15, z * 0.16, b * 0.5, Color.WHITE, Color.WHITE, 10, 2)
	for i in 2:
		var from := c + x * side * z * (0.8 - 0.1 * float(i)) + y * z * (0.45 + 0.24 * float(i))
		_tube(s, [from, from + x * side * z * 0.2 + y * z * 0.1, from + x * side * z * 0.34 + y * z * 0.26 - n * z * 0.1], [Vector2(z * 0.1, z * 0.08), Vector2(z * 0.07, z * 0.06), Vector2(0.001, 0.001)], [LASH], 5, n)


static func _eyes_shut(s: MountSculpt) -> void:
	for side: float in [1.0, -1.0]:
		var at := _eye_at(side)
		s.eye_shut(at[0], at[1], UP, EYE_SIZE, LASH, 0.84)


## The crest: a feather "ear" swept back on each side, a small fan between them (the
## crest pivot's space, on top of the skull).
static func _crest(s: MountSculpt) -> void:
	var ear := _ramp([[0.0, CREAM_LOW], [0.3, CREAM_HI], [0.52, CREAM_HI.lerp(SKY_HI, 0.35)], [0.68, SKY_HI], [0.82, SKY], [0.92, SKY], [0.975, SKY_DEEP], [1.0, SKY_DEEP]])
	var gold := _flight(CREAM_LOW, HONEY, SKY, SKY_DEEP, 0.6)
	for side: float in [1.0, -1.0]:
		for i in 4:
			var k := float(i)
			var dir := Vector3(side * (0.56 + 0.1 * k), 0.72 - 0.13 * k, -0.42 - 0.06 * k).normalized()
			var n := Vector3(-side * 0.25, 0.5, 0.8).normalized()
			_plume(s, Vector3(side * (0.15 + 0.035 * k), -0.01 - 0.028 * k, 0.05 - 0.035 * k), dir, n, 0.5 - 0.085 * k, 0.07, ear, Vector3(side * 0.14, 0.06, -0.24), 4, 0.35)
			# Crossed by a narrower one: the tuft is as full from the side and from behind.
			_plume(s, Vector3(side * (0.15 + 0.035 * k), -0.015 - 0.028 * k, 0.03 - 0.035 * k), dir, dir.cross(n).normalized() * side, 0.46 - 0.085 * k, 0.055, ear, Vector3(side * 0.14, 0.06, -0.24), 2, 0.2)
	for i in 5:
		var k := float(i) - 2.0
		var dir := Vector3(k * 0.26, 0.72 - absf(k) * 0.08, -0.6).normalized()
		_plume(s, Vector3(k * 0.045, 0.085 - absf(k) * 0.01, 0.02 - absf(k) * 0.02), dir, Vector3(0, 0.6, 0.8), 0.27 - absf(k) * 0.04, 0.055, gold, Vector3(0, 0.0, -0.3), 4, 0.3)


# ---------------------------------------------------------------------------
# Wings (built for each side: x runs outward by `side`, the wing lies flat, its face up)
# ---------------------------------------------------------------------------

## The way a feather points on the wing: `a` degrees out from straight back.
static func _fan(side: float, a: float) -> Vector3:
	return Vector3(side * sin(deg_to_rad(a)), 0, -cos(deg_to_rad(a)))


static func _wing_row(s: MountSculpt, side: float, from: Vector3, to: Vector3, a0: float, a1: float, l0: float, l1: float, count: int, w: float, rows: Array, face := 1.0, cols := 2) -> void:
	for i in count:
		var h := float(i) / float(maxi(count - 1, 1))
		var root := from.lerp(to, h)
		root.x *= side
		# Rolled a little, each feather lies over its neighbour like a tile.
		var n := Vector3(-side * 0.16, face, 0.0).normalized()
		_plume(s, root, _fan(side, lerpf(a0, a1, h)), n, lerpf(l0, l1, sin(h * PI * 0.62) / sin(PI * 0.62) if l1 > l0 else h), w, rows, Vector3(0, -0.06, -0.1), cols, 0.16)


static func _wing_inner(s: MountSculpt, side: float) -> void:
	var flight := _flight(CREAM, HONEY, SKY, SKY_DEEP, 0.66)
	var covert := _flight(CREAM_LOW, CREAM_HI, GOLD, HONEY, 0.7)
	var small := _down(CREAM_ROOT, CREAM, CREAM_HI)
	_wing_row(s, side, Vector3(0.09, -0.01, -0.06), WRIST + Vector3(0.0, -0.01, -0.1), 9.0, 26.0, 0.44, 0.6, 6, 0.085, flight, 1.0, 4)
	_wing_row(s, side, Vector3(0.02, 0.012, -0.04), WRIST + Vector3(0.0, 0.012, -0.07), 4.0, 24.0, 0.3, 0.38, 6, 0.075, covert)
	_wing_row(s, side, Vector3(0.02, 0.03, 0.0), WRIST + Vector3(0.0, 0.03, -0.03), 6.0, 24.0, 0.2, 0.24, 6, 0.07, small)
	_wing_row(s, side, Vector3(0.0, -0.03, -0.02), WRIST + Vector3(0.0, -0.03, -0.06), 4.0, 24.0, 0.26, 0.32, 5, 0.08, small, -1.0)
	# The arm: a soft rounded leading edge, from inside the shoulder to the wrist.
	_tube(s, [Vector3(-side * 0.12, -0.02, -0.02), Vector3(side * 0.12, 0.0, 0.0), Vector3(side * 0.3, 0.0, 0.03), Vector3(side * (WRIST.x + 0.02), 0.0, WRIST.z)], [Vector2(0.06, 0.11), Vector2(0.055, 0.1), Vector2(0.05, 0.085), Vector2(0.045, 0.075)], [CREAM, CREAM, CREAM_HI], 8, FWD)


static func _wing_outer(s: MountSculpt, side: float) -> void:
	var flight := _flight(CREAM, HONEY, SKY, SKY_DEEP, 0.6)
	var covert := _flight(CREAM_LOW, CREAM_HI, GOLD, HONEY, 0.7)
	var small := _down(CREAM_ROOT, CREAM, CREAM_HI)
	_wing_row(s, side, Vector3(0.02, -0.01, -0.1), Vector3(0.17, -0.01, -0.03), 30.0, 82.0, 0.62, 0.84, 7, 0.085, flight, 1.0, 4)
	_wing_row(s, side, Vector3(0.0, 0.012, -0.08), Vector3(0.15, 0.012, 0.0), 28.0, 78.0, 0.38, 0.46, 6, 0.075, covert)
	_wing_row(s, side, Vector3(0.0, 0.03, -0.04), Vector3(0.12, 0.03, 0.02), 26.0, 80.0, 0.24, 0.28, 5, 0.07, small)
	_wing_row(s, side, Vector3(0.0, -0.03, -0.08), Vector3(0.14, -0.03, -0.01), 28.0, 78.0, 0.32, 0.4, 5, 0.08, small, -1.0)
	_tube(s, [Vector3(-side * 0.03, 0.0, 0.0), Vector3(side * 0.09, 0.0, 0.0), Vector3(side * 0.19, 0.0, -0.015), Vector3(side * 0.24, 0.0, -0.03)], [Vector2(0.045, 0.075), Vector2(0.042, 0.066), Vector2(0.03, 0.045), Vector2(0.004, 0.006)], [CREAM_HI], 8, FWD)


# ---------------------------------------------------------------------------
# Legs
# ---------------------------------------------------------------------------

static func _limb(s: MountSculpt, keys: Array, count: int, front: Color, mid: Color, back: Color, sides := 14) -> void:
	var rings := []
	for i in count:
		var k := MountSculpt.sample(keys, lerpf(float(keys[0][0]), float(keys[keys.size() - 1][0]), float(i) / float(count - 1)))
		rings.append({"c": Vector3(0, float(k[0]), float(k[1])), "u": X * float(k[2]), "w": FWD * float(k[3]), "top": front, "mid": mid, "low": back})
	s.loft(rings, sides)


## The eagle's leg: a feathered drumstick, a ragged cuff, a chubby yellow foot.
static func _leg_front(s: MountSculpt) -> void:
	_limb(s, LEG_FRONT, 14, CREAM, CREAM, CREAM_LOW)
	var soft := _down(CREAM_ROOT, CREAM, CREAM_HI)
	for row: Array in [[-0.25, 8, 0.19, 0.075, 0.0], [-0.12, 8, 0.19, 0.082, 0.5]]:
		var y := float(row[0])
		var k := MountSculpt.sample(LEG_FRONT, y)
		for i in int(row[1]):
			var a := TAU * (float(i) + float(row[4])) / float(int(row[1]))
			var out := Vector3(sin(a), 0, cos(a))
			_plume(s, Vector3(0, y, 0) + out * Vector3(float(k[2]), 0, float(k[3])) * 1.03, (Vector3.DOWN + out * 0.02).normalized(), out, float(row[2]), float(row[3]), soft, -out * 0.22)
	# The shank, two soft folds in it.
	var rings := []
	for k: Array in [[-0.32, 0.072], [-0.45, 0.07], [-0.49, 0.079], [-0.53, 0.07], [-0.57, 0.08], [-0.61, 0.073], [-0.67, 0.08], [-0.72, 0.09], [-0.76, 0.05]]:
		rings.append({"c": Vector3(0, float(k[0]), 0), "u": X * float(k[1]), "w": FWD * float(k[1]), "top": BEAK_HI, "mid": TALON, "low": TALON_LOW})
	s.loft(rings, 10)
	for spec: Array in [[-34.0, 0.2, 1.0], [0.0, 0.235, 1.0], [34.0, 0.2, 1.0], [180.0, 0.13, 0.85]]:
		var a := deg_to_rad(float(spec[0]))
		var dir := Vector3(sin(a), 0, cos(a))
		var l := float(spec[1])
		var r := 0.056 * float(spec[2])
		var low := -FRONT_HIP.y
		_tube(s, [Vector3(0, low + 0.075, 0), Vector3(0, low + r + 0.018, 0) + dir * l * 0.4, Vector3(0, low + r, 0) + dir * l * 0.75, Vector3(0, low + r, 0) + dir * l, Vector3(0, low + r, 0) + dir * (l + r * 0.55)],
			[Vector2(r * 1.05, r * 1.05), Vector2(r * 0.95, r * 0.95), Vector2(r, r * 1.08), Vector2(r * 0.9, r * 0.98), Vector2(r * 0.4, r * 0.4)], [TALON, TALON, BEAK_HI, TALON, TALON_LOW], 8, UP.cross(dir))
		var tip := Vector3(0, low + r, 0) + dir * (l + r * 0.2)
		_tube(s, [tip + UP * 0.012, tip + dir * 0.045 + UP * 0.008, tip + dir * 0.08 - UP * 0.03], [Vector2(0.03, 0.03), Vector2(0.024, 0.024), Vector2(0.004, 0.004)], [CLAW], 6, UP.cross(dir))


## The lion's leg: a plump haunch, a soft paw with toes.
static func _leg_hind(s: MountSculpt) -> void:
	_limb(s, LEG_HIND, 20, HONEY, HONEY, HONEY_TOP, 16)
	# Locks of fur falling over the hock.
	for i in 5:
		var a := (float(i) - 2.0) * 0.55
		var k := MountSculpt.sample(LEG_HIND, -0.34)
		var out := Vector3(sin(a), 0, -cos(a))
		var from := Vector3(0, -0.3 - 0.03 * absf(a), float(k[1])) + out * Vector3(float(k[2]), 0, float(k[3])) * 0.8
		var l := 0.2 - 0.045 * absf(a)
		_tube(s, [from, from + Vector3.DOWN * l * 0.4 + out * 0.035, from + Vector3.DOWN * l * 0.75 + out * 0.05, from + Vector3.DOWN * l + out * 0.085], [Vector2(0.03, 0.045), Vector2(0.034, 0.05), Vector2(0.022, 0.034), Vector2(0.002, 0.002)], [HONEY_TOP, HONEY, HONEY_LOW, CREAM], 6, UP.cross(out))
	var low := -HIND_HIP.y
	# The paw.
	var rings := []
	for k: Array in [[0.2, -0.01, 0.1, 0.11], [0.15, 0.03, 0.15, 0.165], [0.1, 0.055, 0.175, 0.2], [0.045, 0.06, 0.178, 0.205], [0.0, 0.055, 0.15, 0.175], [0.0, 0.055, 0.004, 0.004]]:
		rings.append({"c": Vector3(0, low + float(k[0]), float(k[1])), "u": X * float(k[2]), "w": FWD * float(k[3]), "top": HONEY_LOW, "mid": HONEY, "low": HONEY_TOP})
	s.loft(rings, 14)
	for i in 4:
		var x := (float(i) - 1.5) * 0.086
		s.blob(Vector3(x, low + 0.06, 0.225 - absf(x) * 0.35), X * 0.053, UP * 0.06, FWD * 0.07, HONEY_LOW, HONEY, 8, 6)
		# Pink beans under the paw: they show behind when it runs.
		s.dome(Vector3(x, low + 0.004, 0.2 - absf(x) * 0.35), Vector3.DOWN, FWD, 0.032, 0.036, 0.012, BEAN, BEAN, 10, 2)
	s.dome(Vector3(0, low + 0.004, 0.03), Vector3.DOWN, FWD, 0.09, 0.07, 0.014, BEAN, BEAN, 14, 2)


# ---------------------------------------------------------------------------
# Tail
# ---------------------------------------------------------------------------

## The tail's line (its pivot's space): out of the rump, down a little, then up in a curl.
const TAIL_PATH := [Vector3(0, 0.0, 0.14), Vector3(0, 0.02, -0.34), Vector3(0, 0.12, -0.6), Vector3(0, 0.42, -0.56)]


static func _tail(s: MountSculpt) -> void:
	var a: Vector3 = TAIL_PATH[0]
	var b: Vector3 = TAIL_PATH[1]
	var c: Vector3 = TAIL_PATH[2]
	var d: Vector3 = TAIL_PATH[3]
	var path := []
	var radii := []
	var tones := []
	for i in 11:
		var h := float(i) / 10.0
		path.append(a.bezier_interpolate(b, c, d, h))
		# Wide where it leaves the rump: it grows out of it.
		var r := lerpf(0.13, 0.05, pow(smoothstep(0.0, 0.7, h), 0.8))
		radii.append(Vector2(r, r))
		tones.append(HONEY_TOP.lerp(HONEY, h))
	_tube(s, path, radii, tones, 10)
	# The tuft: a flame of locks round the tail's end, gold outside, blue at the heart.
	var up := (d - c).normalized()
	var back := X.cross(up).normalized()
	for ring: Array in [[8, -0.04, 0.29, 0.66, 0.064, AMBER, GOLD_HI, 0.55], [8, 0.02, 0.38, 0.56, 0.068, HONEY_TOP, CREAM_HI, 0.3], [6, 0.07, 0.47, 0.42, 0.066, SKY_DEEP, SKY, 0.12], [3, 0.12, 0.54, 0.2, 0.066, SKY, SKY_HI, 0.0]]:
		var count := int(ring[0])
		for i in count:
			var phi := TAU * (float(i) + 0.5 * float(count % 2)) / float(count)
			var lock := []
			var lr := []
			var lc := []
			var l := float(ring[2]) * (1.0 + 0.1 * sin(float(i) * 2.4))
			for n in 7:
				var h := float(n) / 6.0
				# Out and up, all winding the same way round the tuft (a flame), the whole of it
				# leaning back.
				var out := X * cos(phi + h * 1.1) + back * sin(phi + h * 1.1)
				lock.append(d + up * (float(ring[1]) - 0.05 + l * h) + out * float(ring[3]) * l * (sin(h * PI * 0.62) * (1.0 - 0.5 * h) + float(ring[7]) * h * h * h) + back * 0.16 * h * h)
				var r := float(ring[4]) * (sin(PI * (0.2 + 0.8 * h)) + 0.02)
				lr.append(Vector2(r, r * 0.8))
				lc.append((ring[5] as Color).lerp(ring[6], h))
			_tube(s, lock, lr, lc, 6, X if absf(cos(phi + 0.5)) < 0.7 else back)
