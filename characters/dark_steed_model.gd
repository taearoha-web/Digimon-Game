class_name DarkSteedModel
extends RefCounted
## ม้าทมิฬ's sculpted body (MountVisual.build): a chibi unicorn war horse, black and gold.
## A big round head with burning red eyes, a short arched neck, a plump barrel and sturdy
## legs feathered in gold, all lofted along smooth profiles (MountSculpt), the colours in
## the vertices. Two paints: the lit one (the violet-black coat, the tack, the gold) and the
## glowing one (the gold ลายกนก, the flame mane and tail, the eyes, the horn, the fires).
## What is the same on both sides is drawn once and mirrored (_mirror).
## The horse faces +Z, its feet on y = 0.

const X := Vector3.RIGHT
const UP := Vector3.UP
const FWD := Vector3.BACK

# Where the moving parts hang.
const POLL := Vector3(0, 1.87, 0.8)
const FRONT_HIP := Vector3(0.25, 0.92, 0.46)
const HIND_HIP := Vector3(0.27, 0.92, -0.56)
const DOCK := Vector3(0, 1.36, -0.88)
const SEAT := Vector3(0, 1.62, -0.1)
const FOOT := -0.92
## The barrel's two ends.
const FRONT := 0.89
const REAR := -0.98
## The head's line from the skull to the nose and its face side, and the skull's middle
## (head space: the pivot is the poll, where the neck enters the head).
const HEAD_DIR := Vector3(0, -0.342, 0.94)
const HEAD_FACE := Vector3(0, 0.94, 0.342)
const SKULL := Vector3(0, 0.2, 0.2)

# Palette: a black coat with a violet-blue sheen, gold, ruby, wine.
const COAT := Color("0f0d1a")
const COAT_TOP := Color("282343")
const COAT_LOW := Color("0a0812")
const MUZZLE := Color("39325a")
const BLUSH := Color("b84a7c")
const GOLD := Color("cf8e2c")
const GOLD_HI := Color("ecb75a")
const GOLD_LOW := Color("8f5616")
const WINE := Color("a01e3c")
const WINE_LOW := Color("5c1230")
const LEATHER := Color("34101c")
const LEATHER_TOP := Color("66222f")
const LINE := Color("ffc94a")
const LINE_HOT := Color("fff0b0")
const GEM := Color("c00a1e")
const GEM_HOT := Color("ff5a48")
const INK := Color("120c22")
# The flames' colours from root to tip: along the edges, down the middle.
const MANE_EDGE := [Color("9c3a08"), Color("cf6208"), Color("f79414"), Color("ffd06a")]
const MANE_CORE := [Color("d87410"), Color("ffab1a"), Color("ffcf4a"), Color("ffeba2"), Color("fffcec")]
const BLAZE_EDGE := [Color("ff7a14"), Color("ff3a10"), Color("f01410"), Color("d80814")]
const BLAZE_CORE := [Color("fff3b0"), Color("ffc22e"), Color("ff7a1a"), Color("ff3a14")]
const FLUFF_EDGE := [Color("7c4a10"), Color("a86a1e"), Color("dc9e40")]
const FLUFF_CORE := [Color("b0741f"), Color("dfa03e"), Color("f8d692")]

## The barrel from the rump to the breast: [z, centre height, half width, up, down].
const BODY := [
	[-0.98, 1.17, 0.03, 0.03, 0.03],
	[-0.93, 1.16, 0.2, 0.2, 0.22],
	[-0.8, 1.14, 0.36, 0.34, 0.37],
	[-0.58, 1.12, 0.465, 0.425, 0.43],
	[-0.32, 1.11, 0.45, 0.41, 0.41],
	[-0.06, 1.1, 0.43, 0.4, 0.4],
	[0.2, 1.1, 0.44, 0.42, 0.42],
	[0.44, 1.12, 0.455, 0.45, 0.43],
	[0.64, 1.15, 0.41, 0.42, 0.39],
	[0.78, 1.18, 0.3, 0.32, 0.3],
	[0.86, 1.2, 0.17, 0.19, 0.18],
	[0.89, 1.21, 0.0002, 0.0002, 0.0002],
]
## The neck's centre line (a cubic Bézier, withers to poll) and [t, half width, half depth].
const NECK_PATH := [Vector3(0, 1.18, 0.36), Vector3(0, 1.52, 0.48), Vector3(0, 1.76, 0.6), Vector3(0, 1.96, 0.88)]
const NECK := [[0.0, 0.36, 0.4], [0.3, 0.285, 0.325], [0.6, 0.235, 0.265], [1.0, 0.21, 0.23]]
## The head from the back of the skull to the nose:
## [along, half width, face side, jaw side, the ring's middle towards the face].
const HEAD := [
	[-0.38, 0.03, 0.03, 0.03, 0.0],
	[-0.33, 0.185, 0.18, 0.18, 0.0],
	[-0.2, 0.33, 0.315, 0.305, 0.0],
	[-0.02, 0.392, 0.365, 0.35, 0.0],
	[0.12, 0.38, 0.345, 0.335, -0.015],
	[0.22, 0.325, 0.3, 0.295, -0.035],
	[0.31, 0.25, 0.225, 0.24, -0.075],
	[0.4, 0.178, 0.15, 0.17, -0.12],
	[0.48, 0.16, 0.118, 0.142, -0.14],
	[0.55, 0.144, 0.102, 0.125, -0.145],
	[0.61, 0.1, 0.07, 0.085, -0.148],
	[0.64, 0.0002, 0.0002, 0.0002, -0.148],
]
## The legs from inside the body to the pastern: [y, z, half width, half depth].
const LEG_FRONT := [
	[0.22, 0.0, 0.04, 0.06],
	[0.13, 0.0, 0.13, 0.16],
	[-0.02, 0.0, 0.165, 0.205],
	[-0.2, 0.0, 0.15, 0.175],
	[-0.38, 0.012, 0.12, 0.132],
	[-0.5, 0.015, 0.112, 0.122],
	[-0.62, 0.01, 0.108, 0.114],
	[-0.8, 0.02, 0.12, 0.13],
]
const LEG_HIND := [
	[0.24, 0.0, 0.05, 0.08],
	[0.13, 0.0, 0.15, 0.2],
	[-0.04, 0.01, 0.185, 0.25],
	[-0.22, 0.015, 0.16, 0.205],
	[-0.38, -0.025, 0.125, 0.145],
	[-0.5, -0.05, 0.112, 0.124],
	[-0.62, -0.04, 0.108, 0.114],
	[-0.8, -0.015, 0.12, 0.13],
]


static func build(v: MountVisual) -> void:
	v.sculpt(v.body, "steed/body", _body)
	v.sculpt(v.body, "steed/body_glow", _body_glow, true)
	v.seat = MeshKit.pivot(v.body, "Seat", SEAT)
	# The mane: a crest of flames, and a fall of locks down each side of the neck. The falls
	# sway the other way round: their pivot is above them, so they stream back at a gallop.
	var top := MeshKit.pivot(v.body, "Crest", crest(0.45))
	v.sculpt(top, "steed/crest", _crest, true)
	v._sway.append([top, 0.0, 0.7])
	for side: float in [1.0, -1.0]:
		var fall := MeshKit.pivot(v.body, "Mane", crest(0.8))
		v.sculpt(fall, "steed/mane_%s" % ("l" if side > 0.0 else "r"), _sided(_fall, side), true)
		v._sway.append([fall, 1.4 + side * 0.5, -0.6])
	v.head = MeshKit.pivot(v.body, "Head", POLL)
	v.sculpt(v.head, "steed/head", _head)
	v.sculpt(v.head, "steed/head_glow", _head_glow, true)
	v.blinks(v.sculpt(v.head, "steed/eyes", _eyes_open, true), v.sculpt(v.head, "steed/eyes_shut", _eyes_shut, true))
	for side: float in [1.0, -1.0]:
		var key := "l" if side > 0.0 else "r"
		var turn := Vector3(side, 1, 1)
		var ear := MeshKit.pivot(v.head, "Ear", EAR * turn)
		v.sculpt(ear, "steed/ear_" + key, _sided(_ear, side))
		v._sway.append([ear, 0.6 + side * 0.9, 1.3])
		var fire := v.sculpt(v.head, "steed/eye_fire_" + key, _sided(_eye_fire, side), true, true)
		fire.position = eye_corner() * turn
		v.flickers(fire)
	for spec: Array in [[FRONT_HIP, 0.0], [FRONT_HIP * Vector3(-1, 1, 1), 0.45], [HIND_HIP, PI], [HIND_HIP * Vector3(-1, 1, 1), PI + 0.45]]:
		var hind := (spec[0] as Vector3).z < 0.0
		var leg := v._leg(spec[0], spec[1], 0.6)
		if hind:
			v.sculpt(leg, "steed/leg_hind", func(s: MountSculpt) -> void: _leg(s, LEG_HIND))
		else:
			v.sculpt(leg, "steed/leg_front", func(s: MountSculpt) -> void: _leg(s, LEG_FRONT))
		var fire := v.sculpt(leg, "steed/hoof_fire", _hoof_fire, true, true)
		fire.position = Vector3(0, FOOT + 0.14, (-0.17 if hind else -0.13))
		v.flickers(fire)
	v.tail = MeshKit.pivot(v.body, "Tail", DOCK)
	v.sculpt(v.tail, "steed/tail", _tail, true)


# ---------------------------------------------------------------------------
# Drawing helpers
# ---------------------------------------------------------------------------

## `draw` (made for the +X side) as it is, or flipped over to the -X side.
static func _sided(draw: Callable, side: float) -> Callable:
	if side > 0.0:
		return draw
	return func(s: MountSculpt) -> void:
		draw.call(s)
		_mirror(s, 0, 0, true)


## What `s` holds from vertex v0 and index i0 on, once more on the other side (x turned
## round); with `replace`, moved there instead.
static func _mirror(s: MountSculpt, v0: int, i0: int, replace := false) -> void:
	var count := s.verts.size()
	var ends := s.idx.size()
	var flip := Vector3(-1, 1, 1)
	if replace:
		for i in range(v0, count):
			s.verts[i] *= flip
			s.norms[i] *= flip
		for i in range(i0, ends, 3):
			var k := s.idx[i + 1]
			s.idx[i + 1] = s.idx[i + 2]
			s.idx[i + 2] = k
		return
	for i in range(v0, count):
		s.verts.append(s.verts[i] * flip)
		s.norms.append(s.norms[i] * flip)
	s.cols.append_array(s.cols.slice(v0, count))
	var shift := count - v0
	for i in range(i0, ends, 3):
		s.idx.append(s.idx[i] + shift)
		s.idx.append(s.idx[i + 2] + shift)
		s.idx.append(s.idx[i + 1] + shift)


## A closed ring of rope round `c` in the plane of `a` and `b` (half axes).
static func _hoop(s: MountSculpt, c: Vector3, a: Vector3, b: Vector3, thick: Vector2, n := 16, sides := 5) -> void:
	var path := []
	var tones := []
	for i in n + 1:
		var h := TAU * float(i) / float(n)
		path.append(c + a * cos(h) + b * sin(h))
		tones.append(GOLD.lerp(GOLD_HI, 0.5 + 0.5 * sin(h)))
	s.tube(path, [thick], tones, sides, a.cross(b))


## A colour along a list of them, h 0-1.
static func _mix(list: Array, h: float) -> Color:
	var f := clampf(h, 0.0, 1.0) * float(list.size() - 1)
	var i := mini(int(f), list.size() - 2)
	return (list[i] as Color).lerp(list[i + 1], f - float(i))


## A flame-shaped lock: a leaf along the Bézier p0-p1-p2-p3, its flat side turned to
## `face`: swelling to `width` a third of the way, then drawn out to a point. Bright down
## the middle and deeper along the edges, so a lock stands out from the ones behind it.
## `heat` starts it further up the colours (the upper layers are paler).
static func _flame(s: MountSculpt, p: Array, face: Vector3, width: float, thick: float, edge: Array, core: Array, heat := 0.0, steps := 9, sides := 8, root := 0.45) -> void:
	var a: Vector3 = p[0]
	var b: Vector3 = p[1]
	var c: Vector3 = p[2]
	var d: Vector3 = p[3]
	var rings := []
	for i in steps + 1:
		var h := float(i) / float(steps)
		var t := a.bezier_derivative(b, c, d, clampf(h, 0.02, 0.98)).normalized()
		var w := (face - t * face.dot(t)).normalized()
		var r := (root + (1.0 - root) * sin(minf(h / 0.4, 1.0) * PI * 0.5)) * pow(1.0 - pow(h, 1.9), 0.9) + 0.004
		var warm := heat + (1.0 - heat) * h
		var rim := _mix(edge, warm)
		rings.append({"c": a.bezier_interpolate(b, c, d, h), "u": w.cross(t) * width * r, "w": w * thick * r,
			"top": _mix(core, warm), "mid": rim, "low": _mix(core, warm * 0.8).lerp(rim, 0.5)})
	s.loft(rings, sides)


## A sheet of `nu` by `nv` cells: at(u, v) gives its points, u running right and v up as
## seen from its outer side; coloured from `low` to `top` along v.
static func _sheet(s: MountSculpt, nu: int, nv: int, at: Callable, low: Color, top: Color) -> void:
	var base := s.verts.size()
	var n := nu + 1
	for j in nv + 1:
		for i in n:
			s.verts.append(at.call(float(i) / float(nu), float(j) / float(nv)))
			s.cols.append(low.lerp(top, float(j) / float(nv)))
	for j in nv + 1:
		for i in n:
			var du := s.verts[base + j * n + mini(i + 1, nu)] - s.verts[base + j * n + maxi(i - 1, 0)]
			var dv := s.verts[base + mini(j + 1, nv) * n + i] - s.verts[base + maxi(j - 1, 0) * n + i]
			s.norms.append(du.cross(dv).normalized())
	for j in nv:
		for i in nu:
			var a := base + j * n + i
			s.idx.append_array([a, a + n, a + 1, a + 1, a + n, a + n + 1])


# ---------------------------------------------------------------------------
# Profiles
# ---------------------------------------------------------------------------

static func sample(keys: Array, t: float) -> Array:
	return MountSculpt.sample(keys, t)


static func neck_at(t: float) -> Vector3:
	return (NECK_PATH[0] as Vector3).bezier_interpolate(NECK_PATH[1], NECK_PATH[2], NECK_PATH[3], t)


static func neck_dir(t: float) -> Vector3:
	return (NECK_PATH[0] as Vector3).bezier_derivative(NECK_PATH[1], NECK_PATH[2], NECK_PATH[3], t).normalized()


## The neck's crest side at `t` (across its line, towards the mane).
static func neck_crest(t: float) -> Vector3:
	return neck_dir(t).cross(X).normalized()


## The point of the crest at `t` (where the mane grows).
static func crest(t: float) -> Vector3:
	return neck_at(t) + neck_crest(t) * float(sample(NECK, t)[2]) * 0.9


## The neck's ring at `t`, grown by k.
static func _neck_ring(t: float, k := 1.0) -> Dictionary:
	var row := sample(NECK, t)
	var up := neck_crest(t)
	return {"c": neck_at(t), "u": X * float(row[1]) * k, "w": up * float(row[2]) * 0.9 * k, "w2": up * float(row[2]) * 1.05 * k}


## A point on the barrel's skin: at z, height y, on the +X side, `lift` off it.
static func flank(z: float, y: float, lift := 0.012) -> Vector3:
	var k := sample(BODY, z)
	var dy := y - float(k[1])
	var ry := float(k[3]) if dy >= 0.0 else float(k[4])
	var q := clampf(dy / ry, -0.985, 0.985)
	var x := float(k[2]) * sqrt(1.0 - q * q)
	var n := Vector3(x / (float(k[2]) * float(k[2])), dy / (ry * ry), 0.0).normalized()
	return Vector3(x + n.x * lift, y + n.y * lift, z)


## A point on the breast as seen from the front: at x, height y, `lift` ahead of the coat.
static func breast(x: float, y: float, lift := 0.02) -> Vector3:
	var near := 0.4
	var far := FRONT
	for i in 9:
		var z := (near + far) * 0.5
		var k := sample(BODY, z)
		var dy := (y - float(k[1])) / float(k[3] if y >= float(k[1]) else k[4])
		var dx := x / float(k[2])
		if dx * dx + dy * dy < 1.0:
			near = z
		else:
			far = z
	return Vector3(x * (1.0 + lift), y, near + lift)


## The barrel's ring at z, grown by `ku` across and `kw` up and down.
static func _body_ring(z: float, ku := 1.0, kw := 1.0) -> Dictionary:
	var k := sample(BODY, z)
	return {"c": Vector3(0, float(k[1]), z), "u": X * float(k[2]) * ku, "w": UP * float(k[3]) * kw, "w2": UP * float(k[4]) * kw}


static func _toned(ring: Dictionary, top: Color, mid: Color, low: Color) -> Dictionary:
	ring["top"] = top
	ring["mid"] = mid
	ring["low"] = low
	return ring


## A point of a shell over the barrel at z and angle a (degrees; 0 = the +X flank, 90 = the
## spine).
static func _shell(z: float, a: float, k := 1.03) -> Vector3:
	var r := _body_ring(z, k, k)
	var s := sin(deg_to_rad(a))
	return (r.c as Vector3) + (r.u as Vector3) * cos(deg_to_rad(a)) + ((r.w if s >= 0.0 else r.w2) as Vector3) * s


# ---------------------------------------------------------------------------
# Body (the barrel, the neck and the tack)
# ---------------------------------------------------------------------------
static func _body(s: MountSculpt) -> void:
	# The barrel, its rings closer together towards the round ends.
	var rings := []
	for i in 29:
		var z := lerpf(REAR, FRONT, 0.5 - 0.5 * cos(PI * float(i) / 28.0))
		rings.append(_toned(_body_ring(z), COAT_TOP, COAT, COAT_LOW))
	s.loft(rings, 22)
	# The neck: a short thick arch.
	rings = []
	for i in 15:
		rings.append(_toned(_neck_ring(float(i) / 14.0), COAT_TOP, COAT, COAT.lerp(COAT_TOP, 0.25)))
	s.loft(rings, 18)
	# The gold torque where it leaves the shoulders.
	rings = []
	for step: Array in [[0.4, 1.0, GOLD_LOW], [0.4, 1.06, GOLD_LOW], [0.425, 1.12, GOLD_HI], [0.475, 1.12, GOLD], [0.5, 1.06, GOLD_LOW], [0.5, 1.0, GOLD_LOW]]:
		var r := _neck_ring(step[0], step[1])
		r["col"] = step[2]
		rings.append(r)
	s.loft(rings, 20)
	_saddle(s)
	_breastplate(s)
	# The strap from the saddle to the tail: wine, gold edges, gold studs.
	var v0 := s.verts.size()
	var i0 := s.idx.size()
	var edge := []
	for i in 9:
		edge.append(_shell(lerpf(-0.42, -0.86, float(i) / 8.0), 81.0, 1.035))
	s.tube(edge, [Vector2(0.016, 0.014)], [GOLD_HI, GOLD], 5, UP)
	_mirror(s, v0, i0)
	rings = []
	for i in 9:
		rings.append(_toned(_body_ring(lerpf(-0.86, -0.42, float(i) / 8.0), 1.03, 1.03), WINE, WINE, WINE_LOW))
	s.loft(rings, 4, deg_to_rad(81.0), deg_to_rad(99.0))
	# The dock: the tail's root in a gold cuff.
	s.loft([
		{"c": DOCK + Vector3(0, -0.1, 0.12), "u": X * 0.12, "w": Vector3(0, -0.1, -0.06), "col": COAT},
		{"c": DOCK + Vector3(0, -0.01, 0.0), "u": X * 0.1, "w": Vector3(0, -0.07, -0.07), "col": COAT_TOP},
		{"c": DOCK + Vector3(0, 0.0, -0.01), "u": X * 0.125, "w": Vector3(0, -0.09, -0.09), "col": GOLD_LOW},
		{"c": DOCK + Vector3(0, 0.03, -0.04), "u": X * 0.125, "w": Vector3(0, -0.09, -0.09), "col": GOLD_HI},
		{"c": DOCK + Vector3(0, 0.035, -0.045), "u": X * 0.05, "w": Vector3(0, -0.04, -0.04), "col": GOLD_LOW}], 12)


## The saddle cloth's lower edge at h (0 its back, 1 its front): the angle down the flank,
## a deep round drape.
static func _cloth_edge(h: float) -> float:
	return 30.0 - 42.0 * pow(sin(PI * lerpf(0.1, 0.9, h)), 0.8)


## The saddle set: a wine cloth in a deep round drape with a double gold border, a padded
## seat with a pommel and a cantle, a girth and stirrups.
static func _saddle(s: MountSculpt) -> void:
	var z0 := -0.5
	var z1 := 0.3
	_sheet(s, 16, 10, func(u: float, h: float) -> Vector3:
		var low := _cloth_edge(h)
		return _shell(lerpf(z0, z1, h), lerpf(low, 180.0 - low, u), 1.035), WINE_LOW.lerp(WINE, 0.6), WINE)
	var v0 := s.verts.size()
	var i0 := s.idx.size()
	# The border along the hem, up the front and the back to the spine; a thinner line in it.
	for lane: Array in [[0.0, 0.028, 0.016, 1.045], [1.0, 0.009, 0.007, 1.04]]:
		var inset := float(lane[0])
		var hem := []
		for i in 5:
			hem.append(_shell(z0 + inset * 0.06, lerpf(90.0, _cloth_edge(0.0) + inset * 9.0, float(i) / 5.0), lane[3]))
		for i in 13:
			var h := float(i) / 12.0
			hem.append(_shell(lerpf(z0 + inset * 0.06, z1 - inset * 0.06, h), _cloth_edge(h) + inset * 9.0, lane[3]))
		for i in range(4, -1, -1):
			hem.append(_shell(z1 - inset * 0.06, lerpf(90.0, _cloth_edge(1.0) + inset * 9.0, float(i) / 5.0), lane[3]))
		s.tube(hem, [Vector2(lane[1], lane[2])], [GOLD_HI, GOLD_HI, GOLD], 5, Vector3(0.8, 0.6, 0))
	# A tassel at the back corner and one at the front.
	for z: float in [z0 + 0.02, z1 - 0.02]:
		var at := _shell(z, _cloth_edge(0.0), 1.05)
		s.blob(at, X * 0.03, UP * 0.032, FWD * 0.03, GOLD_HI, GOLD, 8, 4)
		s.loft([
			{"c": at + Vector3(0.0, -0.02, 0), "u": X * 0.016, "w": FWD * 0.016, "col": GOLD_LOW},
			{"c": at + Vector3(0.008, -0.05, 0), "u": X * 0.028, "w": FWD * 0.028, "col": GOLD_HI},
			{"c": at + Vector3(0.014, -0.14, 0), "u": X * 0.036, "w": FWD * 0.036, "col": GOLD},
			{"c": at + Vector3(0.014, -0.145, 0), "u": X * 0.004, "w": FWD * 0.004, "col": GOLD_LOW}], 8)
	# The stirrup: a strap down the cloth, a gold bow at its end.
	var strap := [_shell(0.0, 40.0, 1.07), _shell(0.0, 15.0, 1.08), _shell(0.0, -12.0, 1.09)]
	s.tube(strap, [Vector2(0.03, 0.012)], [LEATHER_TOP, LEATHER], 4, X)
	var foot: Vector3 = strap[2]
	_hoop(s, foot + Vector3(0, -0.08, 0), UP * 0.085, FWD * 0.075, Vector2(0.015, 0.018), 10)
	_mirror(s, v0, i0)
	# The seat: a padded cushion, dipping in the middle, rising to the cantle and the pommel.
	var rings := []
	for step: Array in [[-0.4, 1.03, 1.06], [-0.41, 1.07, 1.24], [-0.385, 1.09, 1.31], [-0.34, 1.1, 1.29], [-0.27, 1.1, 1.18], [-0.14, 1.09, 1.12], [0.0, 1.09, 1.12], [0.1, 1.09, 1.17], [0.17, 1.08, 1.26], [0.21, 1.07, 1.28], [0.235, 1.05, 1.2], [0.23, 1.02, 1.05]]:
		rings.append(_toned(_body_ring(step[0], step[1], step[2]), LEATHER_TOP, LEATHER, LEATHER))
	s.loft(rings, 14, deg_to_rad(38.0), deg_to_rad(142.0))
	# Gold piping on the cantle and the pommel, a round knob.
	for step: Array in [[-0.392, 1.1, 1.32], [0.205, 1.08, 1.29]]:
		var arc := []
		for i in 11:
			var a := deg_to_rad(lerpf(38.0, 142.0, float(i) / 10.0))
			var r := _body_ring(step[0], step[1], step[2])
			arc.append((r.c as Vector3) + (r.u as Vector3) * cos(a) + (r.w as Vector3) * sin(a))
		s.tube(arc, [Vector2(0.02, 0.02)], [GOLD_HI], 6, FWD)
	s.blob(Vector3(0, 1.69, 0.215), X * 0.055, UP * 0.055, FWD * 0.055, GOLD_HI, GOLD_LOW, 10, 6)
	# The girth under the belly.
	rings = []
	for z: float in [-0.03, 0.07]:
		rings.append(_toned(_body_ring(z, 1.025, 1.025), LEATHER, LEATHER, LEATHER))
	s.loft(rings, 14, deg_to_rad(185.0), deg_to_rad(355.0))


## The breastplate's outline: half its width at h (0 its point below, 1 its top).
static func _shield(h: float) -> float:
	return 0.2 * pow(sin(PI * lerpf(0.02, 0.72, h)), 0.75)


const SHIELD_LOW := 0.86
const SHIELD_TOP := 1.3


## The breastplate: a gold shield on the breast (its ruby glows, _body_glow), hung from
## the torque and held by a wine strap round each shoulder to the saddle.
static func _breastplate(s: MountSculpt) -> void:
	_sheet(s, 6, 7, func(u: float, h: float) -> Vector3:
		return breast((u * 2.0 - 1.0) * _shield(h), lerpf(SHIELD_LOW, SHIELD_TOP, h), 0.035), GOLD_LOW, GOLD)
	# The ruby's setting.
	_hoop(s, breast(0.0, 1.1, 0.045), X * 0.1, UP * 0.125, Vector2(0.018, 0.02), 14)
	var v0 := s.verts.size()
	var i0 := s.idx.size()
	var rim := [breast(0.0, SHIELD_LOW - 0.005, 0.035)]
	for i in range(1, 9):
		var h := float(i) / 8.0
		rim.append(breast(_shield(h), lerpf(SHIELD_LOW, SHIELD_TOP, h), 0.035))
	rim.append(breast(0.1, SHIELD_TOP + 0.02, 0.035))
	rim.append(breast(0.0, SHIELD_TOP - 0.01, 0.035))
	s.tube(rim, [Vector2(0.02, 0.022)], [GOLD_LOW, GOLD, GOLD_HI], 6, FWD)
	# Two kanok flames a side sweeping out from behind the shield, over the strap's ends.
	for wing: Array in [[Vector2(0.14, 1.24), Vector2(0.23, 1.29), Vector2(0.3, 1.3), Vector2(0.31, 1.4), 0.042], [Vector2(0.15, 1.05), Vector2(0.26, 1.02), Vector2(0.36, 1.0), Vector2(0.4, 1.1), 0.042]]:
		var q := []
		for k in 4:
			var at: Vector2 = wing[k]
			q.append(breast(at.x, at.y, 0.03 if k < 3 else 0.02))
		_flame(s, q, Vector3(0.5, 0.0, 0.85), wing[4], 0.014, [GOLD_LOW, GOLD_LOW, GOLD], [GOLD, GOLD, GOLD_HI], 0.0, 6, 6, 0.8)
	# The shoulder strap: wine with gold edges, from the shield to the cloth.
	for lane: Array in [[0.0, 0.042, 0.012, WINE, 1.03], [0.045, 0.012, 0.013, GOLD_HI, 1.04], [-0.045, 0.012, 0.013, GOLD, 1.04]]:
		var path := []
		for i in 9:
			var h := float(i) / 8.0
			if i < 3:
				path.append(breast(lerpf(0.17, 0.33, h * 4.0), 1.2 + float(lane[0]) - h * 0.03, 0.012))
			else:
				path.append(flank(lerpf(0.72, 0.27, (h - 0.25) / 0.75), 1.19 + float(lane[0]) + h * 0.04, 0.012))
		s.tube(path, [Vector2(lane[1], lane[2])], [lane[3]], 5, Vector3(0.85, 0, 0.5))
	_mirror(s, v0, i0)


# ---------------------------------------------------------------------------
# The gold ลายกนก on the coat and the rubies (glow)
# ---------------------------------------------------------------------------

## A line laid on the flank through (z, y) points: thick where it starts, a fine point
## where it ends, gold to a pale tip.
static func _flank_line(s: MountSculpt, pts: Array, thick: float) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in pts.size():
		var h := float(i) / float(pts.size() - 1)
		var p: Vector2 = pts[i]
		path.append(flank(p.x, p.y, 0.012))
		radii.append(Vector2(thick * (0.15 + 0.85 * smoothstep(0.0, 0.3, h)) * pow(1.0 - h, 0.5), 0.009))
		tones.append(LINE.lerp(LINE_HOT, h * h))
	s.tube(path, radii, tones, 4, X)


## A scroll of (z, y) points: a lead-in stem from `from`, bent through `bend`, running into
## a spiral that starts under `centre` (radius r0) and winds `turns` in to its heart.
static func _scroll(from: Vector2, bend: Vector2, centre: Vector2, r0: float, turns: float) -> Array:
	var out := []
	var foot := centre + Vector2(0, -r0)
	for i in 7:
		out.append(from.bezier_interpolate(bend, foot - Vector2(signf(turns) * r0 * 0.9, 0.0), foot, float(i) / 7.0))
	for i in 17:
		var h := float(i) / 16.0
		out.append(centre + Vector2.from_angle(-PI * 0.5 + turns * TAU * h) * lerpf(r0, r0 * 0.16, pow(h, 0.8)))
	return out


## A flame tongue of (z, y) points: from `at` towards angle `to` (degrees), `length` long,
## curling by `curl`.
static func _tongue(at: Vector2, to: float, length: float, curl: float, n := 7) -> Array:
	var out := []
	var dir := Vector2.from_angle(deg_to_rad(to))
	for i in n + 1:
		var h := float(i) / float(n)
		out.append(at + dir * length * h + dir.orthogonal() * -curl * length * h * h)
	return out


static func _body_glow(s: MountSculpt) -> void:
	# The haunch: a kanok scroll with a ruby in its heart, flames licking off its back.
	var haunch := Vector2(-0.67, 1.16)
	_flank_line(s, _scroll(Vector2(-0.3, 0.86), Vector2(-0.42, 0.94), haunch, 0.15, -1.3), 0.034)
	_flank_line(s, _tongue(haunch + Vector2(0.13, -0.16), 28.0, 0.2, 0.7), 0.034)
	_flank_line(s, _tongue(haunch + Vector2(0.02, 0.15), 28.0, 0.22, -0.7), 0.03)
	# The shoulder: a smaller scroll the other way round, under the strap.
	var shoulder := Vector2(0.56, 1.03)
	_flank_line(s, _scroll(Vector2(0.16, 0.9), Vector2(0.3, 0.86), shoulder, 0.1, 1.25), 0.03)
	_flank_line(s, _tongue(shoulder + Vector2(-0.12, -0.09), 150.0, 0.18, -0.7), 0.03)
	for at: Vector2 in [haunch, shoulder]:
		s.blob(flank(at.x, at.y, 0.014), X * 0.022, UP * 0.03, FWD * 0.03, GEM_HOT, GEM, 8, 4)
	_mirror(s, 0, 0)
	# The breastplate's ruby, cut like a drop, with a light on it.
	var heart := breast(0.0, 1.1, 0.04)
	s.blob(heart, X * 0.09, UP * 0.115, FWD * 0.05, GEM_HOT, GEM, 12, 6)
	s.blob(heart + Vector3(-0.03, 0.045, 0.036), X * 0.02, UP * 0.026, FWD * 0.012, Color.WHITE, Color("ffd0c8"), 8, 3)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------

## The point of the head's skin under or over `p` (head space), `lift` out along `n`.
static func _skin(p: Vector3, n := Vector3.ZERO, lift := 0.0) -> Vector3:
	var along := clampf((p - SKULL).dot(HEAD_DIR), -0.37, 0.635)
	var row := sample(HEAD, along)
	var c := SKULL + HEAD_DIR * along + HEAD_FACE * float(row[4])
	var x := p.x
	var y := (p - c).dot(HEAD_FACE)
	var fit := maxf(sqrt(pow(x / float(row[1]), 2.0) + pow(y / float(row[2] if y >= 0.0 else row[3]), 2.0)), 0.001)
	return c + (X * x + HEAD_FACE * y) / fit + n * lift


## A point of the head's skin `along` it at angle a (degrees; 0 the +X cheek, 90 the face),
## the ring grown by k.
static func _head_pt(along: float, a: float, k := 1.0) -> Vector3:
	var row := sample(HEAD, along)
	var sn := sin(deg_to_rad(a))
	return SKULL + HEAD_DIR * along + HEAD_FACE * float(row[4]) + X * float(row[1]) * cos(deg_to_rad(a)) * k + HEAD_FACE * float(row[2] if sn >= 0.0 else row[3]) * sn * k


# The +X eye: its middle on the skin, the way it looks, and its own axes (out to its outer
# corner, up); half sizes.
const EYE_AT := Vector2(0.25, 25.0)
const EYE_N := Vector3(0.54, 0.1, 0.83)
const EYE_W := 0.138
const EYE_H := 0.158


## The way the +X eye looks, its axis to the outer corner and its axis up.
static func eye_axes() -> Array:
	var n := EYE_N.normalized()
	var x := UP.cross(n).normalized()
	return [n, x, n.cross(x)]


## The +X eye's outer corner, where its fire springs from.
static func eye_corner() -> Vector3:
	var ax := eye_axes()
	return _skin(_head_pt(EYE_AT.x, EYE_AT.y) + (ax[1] as Vector3) * EYE_W * 0.98 + (ax[2] as Vector3) * EYE_H * 0.62, ax[0], 0.02)


static func _head(s: MountSculpt) -> void:
	var rings := []
	for i in 29:
		var along := lerpf(-0.38, 0.64, 0.5 - 0.5 * cos(PI * float(i) / 28.0))
		var row := sample(HEAD, along)
		# The soft muzzle is paler than the coat.
		var nose := smoothstep(0.26, 0.5, along)
		rings.append({"c": SKULL + HEAD_DIR * along + HEAD_FACE * float(row[4]), "u": X * float(row[1]), "w": HEAD_FACE * float(row[2]), "w2": HEAD_FACE * float(row[3]),
			"top": COAT_TOP.lerp(MUZZLE, nose), "mid": COAT.lerp(COAT_TOP, 0.1).lerp(MUZZLE, nose), "low": COAT.lerp(MUZZLE, nose * 0.75)})
	s.loft(rings, 22)
	# The bridle: a gold noseband, a strap up each cheek, a gold rose where they meet.
	rings = []
	for step: Array in [[0.4, 1.0, GOLD_LOW], [0.4, 1.05, GOLD_HI], [0.445, 1.055, GOLD], [0.445, 1.0, GOLD_LOW]]:
		var row := sample(HEAD, step[0])
		var k := float(step[1])
		rings.append({"c": SKULL + HEAD_DIR * float(step[0]) + HEAD_FACE * float(row[4]), "u": X * float(row[1]) * k, "w": HEAD_FACE * float(row[2]) * k, "w2": HEAD_FACE * float(row[3]) * k, "col": step[2]})
	s.loft(rings, 20)
	var v0 := s.verts.size()
	var i0 := s.idx.size()
	var strap := []
	for i in 9:
		var h := float(i) / 8.0
		strap.append(_head_pt(lerpf(0.42, -0.12, h), lerpf(-38.0, 40.0, h * h), 1.015))
	s.tube(strap, [Vector2(0.02, 0.012)], [GOLD, GOLD_HI, GOLD], 5, X)
	s.blob(_head_pt(0.415, -34.0, 1.05), X * 0.03, HEAD_FACE * 0.042, HEAD_DIR * 0.042, GOLD_HI, GOLD_LOW, 10, 4)
	# The nostril.
	s.blob(_head_pt(0.55, 48.0, 0.97), X * 0.022, HEAD_FACE * 0.02, HEAD_DIR * 0.034, INK, INK, 8, 4)
	# Half of the smile, turned up at its end.
	var smile := []
	for i in 8:
		var h := float(i) / 7.0
		smile.append(_skin(SKULL + HEAD_DIR * lerpf(0.61, 0.46, h * h) + HEAD_FACE * (-0.215 + 0.06 * h * h) + X * lerpf(0.0, 0.15, h), Vector3(0.3 * h, -0.2, 1.0).normalized(), 0.004))
	s.tube(smile, [Vector2(0.01, 0.008), Vector2(0.01, 0.008), Vector2(0.01, 0.008), Vector2(0.009, 0.007), Vector2(0.008, 0.007), Vector2(0.007, 0.006), Vector2(0.006, 0.005), Vector2(0.002, 0.002)], [INK], 5, FWD)
	_mirror(s, v0, i0)


## The horn: its root on the brow, its way, length and girth.
const HORN_LENGTH := 0.56
const HORN_GIRTH := 0.078


static func _head_glow(s: MountSculpt) -> void:
	# A curl of gold on the cheek, a flame running back from it.
	var curl := []
	var radii := []
	var tones := []
	for i in 17:
		var h := float(i) / 16.0
		var a := deg_to_rad(150.0) + 1.25 * TAU * h
		var r := lerpf(0.082, 0.016, pow(h, 0.8))
		curl.append(_skin(_head_pt(-0.02, -12.0) + HEAD_DIR * cos(a) * r + HEAD_FACE * sin(a) * r, X, 0.008))
		radii.append(Vector2(0.014 * (1.0 - h * 0.6), 0.006))
		tones.append(LINE.lerp(LINE_HOT, h))
	s.tube(curl, radii, tones, 4, X)
	_mirror(s, 0, 0)
	_horn(s)
	_forelock(s)


## The horn: a smooth spiral. Each ring is a circle pushed out by one ridge that winds up
## it; the ridge bright, the groove deep gold, the whole paling to a white-hot tip.
static func _horn(s: MountSculpt) -> void:
	var root := _head_pt(0.1, 90.0, 0.93)
	var dir := Vector3(0, 0.88, 0.48).normalized()
	var e1 := X
	var e2 := dir.cross(e1).normalized()
	var sides := 12
	var rows := 28
	var base := s.verts.size()
	for i in rows + 1:
		var h := float(i) / float(rows)
		var girth := HORN_GIRTH * pow(1.0 - h, 0.8) + 0.004
		for j in sides + 1:
			var a := TAU * float(j) / float(sides)
			var ridge := 0.5 + 0.5 * cos(a * 2.0 - h * TAU * 5.0)
			var out := e1 * cos(a) + e2 * sin(a)
			s.verts.append(root + dir * HORN_LENGTH * h + out * girth * (0.86 + 0.26 * ridge))
			s.norms.append(out)
			var bright := GOLD_HI.lerp(Color("fffbe6"), 0.25 + h * 0.75)
			s.cols.append(Color("d4821c").lerp(Color("ffcf58"), h).lerp(bright, smoothstep(0.15, 0.7, ridge)))
	for i in rows:
		for j in sides:
			var p := base + i * (sides + 1) + j
			s.idx.append_array([p, p + sides + 1, p + 1, p + 1, p + sides + 1, p + sides + 2])
	# Its foot in a little gold crown, a ruby in front.
	_hoop(s, root + dir * 0.045, e1 * 0.092, e2 * 0.092, Vector2(0.026, 0.02), 14)
	for i in 5:
		var a := deg_to_rad(-90.0 + 72.0 * float(i))
		var out := e1 * cos(a) - e2 * sin(a)
		_flame(s, [root + dir * 0.04 + out * 0.09, root + dir * 0.08 + out * 0.12, root + dir * 0.11 + out * 0.12, root + dir * 0.15 + out * 0.1], out, 0.034, 0.012, [GOLD_LOW, GOLD, GOLD_HI], [GOLD, GOLD_HI, LINE_HOT], 0.0, 4, 6, 0.8)
	s.blob(root + dir * 0.02 - e2 * 0.115, X * 0.036, HEAD_FACE * 0.045, HEAD_DIR * 0.03, GEM_HOT, GEM, 8, 4)


## The forelock: flames parted by the horn, sweeping over the brow to frame the eyes.
static func _forelock(s: MountSculpt) -> void:
	var v0 := s.verts.size()
	var i0 := s.idx.size()
	var root := _head_pt(-0.06, 82.0, 0.97)
	for lock: Array in [[Vector3(0.12, 0.09, 0.08), Vector3(0.28, 0.04, 0.17), Vector3(0.36, -0.15, 0.18), 0.11, 0.1], [Vector3(0.05, 0.07, 0.14), Vector3(0.16, 0.02, 0.25), Vector3(0.23, -0.13, 0.31), 0.085, 0.25]]:
		_flame(s, [root, root + lock[0], root + lock[1], root + lock[2]], Vector3(0.45, 0.6, 0.7), lock[3], 0.045, MANE_EDGE, MANE_CORE, lock[4], 9, 8, 0.6)
	# Behind the ears: the mane's first locks, down the back of the skull.
	for lock: Array in [[0.05, Vector3(0.12, 0.05, -0.16), Vector3(0.22, -0.08, -0.34), Vector3(0.24, -0.3, -0.38), 0.11, 0.0], [0.0, Vector3(0.03, 0.1, -0.14), Vector3(0.09, 0.08, -0.36), Vector3(0.07, 0.0, -0.55), 0.1, 0.25]]:
		var from := _head_pt(-0.12, 86.0, 0.95) + X * float(lock[0])
		_flame(s, [from, from + lock[1], from + lock[2], from + lock[3]], Vector3(0.5, 0.6, -0.5), lock[4], 0.05, MANE_EDGE, MANE_CORE, lock[5], 9, 8, 0.6)
	# Two locks falling behind the cheeks: the dark face stands out against them.
	for lock: Array in [[Vector3(0.16, 0.44, -0.04), 0.62, 0.13, 0.0], [Vector3(0.22, 0.36, -0.02), 0.44, 0.095, 0.2]]:
		var from: Vector3 = lock[0]
		var length := float(lock[1])
		_flame(s, [from, Vector3(0.44, 0.42, -0.06), Vector3(0.5, 0.36 - length * 0.55, 0.0), Vector3(0.4 + float(lock[3]) * 0.6, 0.36 - length, -0.04)], Vector3(0.75, 0.2, 0.6), lock[2], 0.06, MANE_EDGE, MANE_CORE, lock[3], 9, 8, 0.6)
	_mirror(s, v0, i0)


## A flat shape painted on the skin at the eye: half sizes w, h, `top` to `low`, its middle
## moved by `off` (in eye sizes), its upper edge cut by a lid that slants down to the nose
## (`lid` 0 none - 1 full).
static func _eye_disc(s: MountSculpt, ax: Array, off: Vector2, w: float, h: float, lift: float, top: Color, low: Color, lid := 1.0, sides := 18, bands := 2) -> void:
	var c := _head_pt(EYE_AT.x, EYE_AT.y) + (ax[1] as Vector3) * off.x * EYE_W + (ax[2] as Vector3) * off.y * EYE_H
	var n: Vector3 = ax[0]
	var base := s.verts.size()
	s.verts.append(_skin(c, n, lift))
	s.norms.append(n)
	s.cols.append(top.lerp(low, 0.5))
	for b in range(1, bands + 1):
		var r := float(b) / float(bands)
		for j in sides:
			var a := TAU * float(j) / float(sides)
			var x := cos(a)
			var y := sin(a)
			var cut := 0.66 + 0.3 * x
			if y > cut * 0.7:
				y = lerpf(y, minf(y, cut * 0.7 + (y - cut * 0.7) * 0.45), lid)
			s.verts.append(_skin(c + (ax[1] as Vector3) * x * w * r + (ax[2] as Vector3) * y * h * r, n, lift))
			s.norms.append(n)
			s.cols.append(top.lerp(low, 0.5 - 0.5 * y * r))
	for j in sides:
		s.idx.append_array([base, base + 1 + (j + 1) % sides, base + 1 + j])
	for b in bands - 1:
		for j in sides:
			var p := base + 1 + b * sides + j
			var q := base + 1 + b * sides + (j + 1) % sides
			s.idx.append_array([p, q, p + sides, q, q + sides, p + sides])


## The eyes: gold-lined, burning from crimson to orange, a dark pupil, two bright lights.
static func _eyes_open(s: MountSculpt) -> void:
	var ax := eye_axes()
	_eye_disc(s, ax, Vector2.ZERO, EYE_W * 1.2, EYE_H * 1.17, 0.012, LINE_HOT, LINE)
	_eye_disc(s, ax, Vector2.ZERO, EYE_W * 1.07, EYE_H * 1.06, 0.017, INK, INK)
	_eye_disc(s, ax, Vector2(0, -0.04), EYE_W * 0.96, EYE_H * 0.95, 0.022, Color("b00012"), Color("ff7a1e"))
	_eye_disc(s, ax, Vector2(0, -0.5), EYE_W * 0.62, EYE_H * 0.36, 0.027, Color("ff4a18"), Color("ffd45a"), 0.0, 14)
	_eye_disc(s, ax, Vector2(-0.08, 0.0), EYE_W * 0.44, EYE_H * 0.5, 0.032, Color("2a0010"), Color("6a0412"), 0.0, 14)
	_eyes_lash(s, ax, 0.02)
	_blush(s, ax)
	_mirror(s, 0, 0)
	# Both eyes catch the same light (not mirrored).
	for side: float in [1.0, -1.0]:
		var v0 := s.verts.size()
		_eye_disc(s, ax, Vector2(-0.08 - 0.26 * side, 0.3), EYE_W * 0.3, EYE_H * 0.27, 0.038, Color.WHITE, Color.WHITE, 0.0, 12, 1)
		_eye_disc(s, ax, Vector2(0.0 + 0.36 * side, -0.42), EYE_W * 0.15, EYE_H * 0.13, 0.038, Color.WHITE, Color("fff0d0"), 0.0, 10, 1)
		if side < 0.0:
			for i in range(v0, s.verts.size()):
				s.verts[i].x *= -1.0


## A rosy cheek under the eye.
static func _blush(s: MountSculpt, ax: Array) -> void:
	_eye_disc(s, ax, Vector2(0.2, -1.42), 0.066, 0.036, 0.008, BLUSH.lerp(COAT_TOP, 0.45), BLUSH.lerp(COAT_TOP, 0.45), 0.0, 12, 1)
	_eye_disc(s, ax, Vector2(0.2, -1.42), 0.046, 0.024, 0.012, BLUSH, BLUSH, 0.0, 12, 1)


## The gold flick at an eye's outer corner.
static func _eyes_lash(s: MountSculpt, ax: Array, lift: float) -> void:
	var c := _head_pt(EYE_AT.x, EYE_AT.y)
	var x: Vector3 = ax[1]
	var y: Vector3 = ax[2]
	var path := []
	for p: Vector2 in [Vector2(0.75, 0.62), Vector2(1.15, 0.72), Vector2(1.45, 0.98), Vector2(1.62, 1.35)]:
		path.append(_skin(c + x * EYE_W * p.x + y * EYE_H * p.y, ax[0], lift))
	s.tube(path, [Vector2(0.03, 0.006), Vector2(0.026, 0.006), Vector2(0.015, 0.005), Vector2(0.002, 0.002)], [LINE, LINE_HOT], 4, ax[0])


## The eyes shut: a gold happy arc.
static func _eyes_shut(s: MountSculpt) -> void:
	var ax := eye_axes()
	var c := _head_pt(EYE_AT.x, EYE_AT.y)
	var path := []
	var radii := []
	for i in 9:
		var t := float(i) / 4.0 - 1.0
		path.append(_skin(c + (ax[1] as Vector3) * EYE_W * t * 1.05 + (ax[2] as Vector3) * EYE_H * (0.1 - 0.4 * t * t), ax[0], 0.014))
		radii.append(Vector2(0.02 * sqrt(1.05 - t * t), 0.008))
	s.tube(path, radii, [LINE], 5, ax[0])
	_eyes_lash(s, ax, 0.02)
	_blush(s, ax)
	_mirror(s, 0, 0)


## The fire at an eye's outer corner (its own space, the corner at the origin): three
## tongues licking up and back along the temple.
static func _eye_fire(s: MountSculpt) -> void:
	for t: Array in [[Vector3(0.05, 0.05, -0.03), Vector3(0.12, 0.13, -0.06), Vector3(0.09, 0.34, -0.16), 0.062, 0.0], [Vector3(0.07, 0.0, -0.05), Vector3(0.16, 0.05, -0.12), Vector3(0.17, 0.2, -0.26), 0.052, 0.12], [Vector3(0.01, 0.06, 0.0), Vector3(0.03, 0.14, 0.0), Vector3(0.0, 0.22, -0.06), 0.042, 0.2]]:
		_flame(s, [Vector3.ZERO, t[0], t[1], t[2]], EYE_N.normalized() + X * 0.5, t[3], 0.026, BLAZE_EDGE, BLAZE_CORE, t[4], 7, 8, 0.7)


## The +X ear's root (head space).
const EAR := Vector3(0.24, 0.45, 0.06)


## A soft leaf-shaped ear (its root at the origin): the coat outside, rose and gold within.
static func _ear(s: MountSculpt) -> void:
	var tilt := Vector3(0.68, 0.73, -0.12).normalized()
	var face := Vector3(0.3, -0.05, 0.95)
	face = (face - tilt * face.dot(tilt)).normalized()
	var across := face.cross(tilt)
	var rings := []
	var inner := []
	for step: Array in [[-0.06, 0.05], [0.0, 0.082], [0.07, 0.102], [0.14, 0.098], [0.2, 0.074], [0.25, 0.042], [0.285, 0.005]]:
		var h := float(step[0])
		var r := float(step[1])
		var c := tilt * h + X * 0.35 * h * h
		rings.append({"c": c, "u": across * r, "w": face * r * 0.42, "top": COAT_TOP, "mid": COAT.lerp(COAT_TOP, 0.4), "low": COAT})
		if h > -0.01 and h < 0.27:
			inner.append({"c": c + face * r * 0.3, "u": across * r * 0.62, "w": face * r * 0.2, "top": Color("80405a"), "mid": Color("561f3c"), "low": COAT})
	s.loft(rings, 12)
	inner.append({"c": tilt * 0.272 + X * 0.026 + face * 0.004, "u": across * 0.004, "w": face * 0.003, "col": COAT_TOP})
	s.loft(inner, 10)


# ---------------------------------------------------------------------------
# Legs
# ---------------------------------------------------------------------------
static func _leg(s: MountSculpt, keys: Array) -> void:
	var rings := []
	var bottom := float(keys[keys.size() - 1][0])
	for i in 21:
		var y := lerpf(keys[0][0], bottom, float(i) / 20.0)
		var k := sample(keys, y)
		rings.append({"c": Vector3(0, y, float(k[1])), "u": X * float(k[2]), "w": FWD * float(k[3]), "top": COAT.lerp(COAT_TOP, 0.7), "mid": COAT.lerp(COAT_TOP, 0.3), "low": COAT.lerp(COAT_LOW, 0.4)})
	s.loft(rings, 14)
	var pz := float(keys[keys.size() - 1][1])
	# The hoof: polished gold, broad and round.
	rings = []
	for step: Array in [[-0.74, 0.11, GOLD_LOW], [-0.77, 0.14, GOLD], [-0.82, 0.156, GOLD_HI], [-0.895, 0.17, GOLD], [FOOT, 0.162, GOLD_LOW], [FOOT, 0.004, GOLD_LOW]]:
		rings.append({"c": Vector3(0, step[0], pz + 0.02), "u": X * float(step[1]), "w": FWD * float(step[1]) * 1.12, "col": step[2]})
	s.loft(rings, 14)
	# The cuff over the feathering: a gold band.
	rings = []
	for step: Array in [[-0.5, 1.0, GOLD_LOW], [-0.505, 1.16, GOLD_HI], [-0.55, 1.18, GOLD], [-0.56, 1.0, GOLD_LOW]]:
		var k := sample(keys, step[0])
		rings.append({"c": Vector3(0, step[0], float(k[1])), "u": X * float(k[2]) * float(step[1]), "w": FWD * float(k[3]) * float(step[1]), "col": step[2]})
	s.loft(rings, 14)
	# The feathering: a golden bell of soft locks falling over the hoof, in two layers,
	# longest behind.
	var fet := sample(keys, -0.6)
	var mid := Vector3(0, 0, float(fet[1]))
	s.loft([
		{"c": mid + UP * -0.54, "u": X * 0.105, "w": FWD * 0.11, "col": FLUFF_CORE[1]},
		{"c": mid + UP * -0.62, "u": X * 0.165, "w": FWD * 0.175, "col": FLUFF_EDGE[1]},
		{"c": mid + UP * -0.7, "u": X * 0.182, "w": FWD * 0.192, "col": FLUFF_CORE[1]},
		{"c": mid + UP * -0.79, "u": X * 0.165, "w": FWD * 0.18, "col": FLUFF_CORE[0]}], 12)
	for n in 10:
		var a := TAU * (float(n) + 0.5) / 10.0 + PI * 0.5
		var out := X * cos(a) + FWD * sin(a)
		var back := clampf(-sin(a), 0.0, 1.0)
		var from := mid + UP * -0.55 + out * 0.09
		var length := 0.25 + 0.035 * float(n % 2) + back * 0.02
		_flame(s, [from, from + out * 0.12 + UP * -0.04, from + out * (0.12 + back * 0.03) + UP * -length * 0.7, from + out * (0.09 + back * 0.08) + UP * -length], out, 0.08, 0.034, FLUFF_EDGE, FLUFF_CORE, 0.0, 4, 6, 0.8)
	# Gold flames rising from the cuff up the leg: a crown of kanok, tall and short in turn.
	for n in 6:
		var a := TAU * float(n) / 6.0 + PI * 0.5
		var out := X * cos(a) + FWD * sin(a)
		var tall := 0.24 if n % 2 == 0 else 0.15
		var q := []
		for h: float in [0.0, 0.33, 0.66, 1.0]:
			var row := sample(keys, -0.51 + tall * h)
			q.append(Vector3(0, -0.51 + tall * h, float(row[1])) + X * cos(a) * float(row[2]) * 1.02 + FWD * sin(a) * float(row[3]) * 1.02)
		_flame(s, q, out, 0.05, 0.012, [GOLD_LOW, GOLD, GOLD_HI], [GOLD, GOLD_HI, GOLD_HI], 0.0, 4, 6, 0.9)


## The fire at a hoof's heel (its root at the origin): tongues licking up behind it.
static func _hoof_fire(s: MountSculpt) -> void:
	for t: Array in [[0.0, 0.0, 0.46, 0.13, 1.0], [1.0, 0.1, 0.33, 0.1, 0.9], [-1.0, -0.1, 0.36, 0.1, 0.9]]:
		var x := float(t[1])
		var tall := float(t[2])
		var side := float(t[0])
		var far := float(t[4])
		_flame(s, [Vector3(x, -0.06, 0.05), Vector3(x + side * 0.07, 0.0, -0.17 * far), Vector3(x + side * 0.02, tall * 0.62, -0.02 * far), Vector3(x + side * 0.08, tall, -0.2 * far)], Vector3(side * 0.8, 0.3, -1.0), t[3], 0.055, BLAZE_EDGE, BLAZE_CORE, 0.0, 8, 8, 0.85)


# ---------------------------------------------------------------------------
# Mane and tail (flame locks)
# ---------------------------------------------------------------------------

## The crest: flames standing along the top of the neck, licking back (its space: the
## pivot at crest(0.45)).
static func _crest(s: MountSculpt) -> void:
	var pivot := crest(0.45)
	for n in 5:
		var h := float(n) / 4.0
		var t := lerpf(0.5, 1.0, h)
		var up := neck_crest(t)
		var root := crest(t) - up * 0.09 - pivot
		var tall := lerpf(0.24, 0.32, h)
		var lean := 0.07 * (1.0 if n % 2 == 0 else -1.0)
		_flame(s, [root, root + up * tall * 0.7 + UP * 0.08, root + up * tall * 1.15 + UP * 0.02 + X * lean, root + up * tall * 1.2 + UP * 0.2 + X * lean * 1.4], X, 0.17, 0.09, MANE_EDGE, MANE_CORE, 0.12, 8, 8, 0.75)


## The mane's fall down the +X side of the neck (its space: the pivot at crest(0.8)):
## broad locks in two layers, curling out at their tips.
static func _fall(s: MountSculpt) -> void:
	var pivot := crest(0.8)
	# [where on the neck, length, width, how far out, heat]: the under layer, then the upper.
	for lock: Array in [[1.0, 0.6, 0.17, 0.3, 0.0], [0.75, 0.62, 0.19, 0.31, 0.0], [0.55, 0.52, 0.18, 0.32, 0.0], [0.42, 0.36, 0.15, 0.33, 0.0], [0.9, 0.46, 0.13, 0.36, 0.2], [0.62, 0.42, 0.135, 0.37, 0.2], [0.48, 0.32, 0.115, 0.38, 0.22]]:
		var t := float(lock[0])
		var length := float(lock[1])
		var out := float(lock[3])
		var root := crest(t) - neck_crest(t) * 0.05 - pivot
		_flame(s, [root, root + Vector3(out * 0.75, 0.14, -0.04), root + Vector3(out * 1.05, -length * 0.55, 0.0), root + Vector3(out * 1.2, -length, -0.16)], Vector3(1.0, 0.35, 0.35), lock[2], 0.075, MANE_EDGE, MANE_CORE, lock[4], 9, 8, 0.6)


## The tail (its space: the dock at the origin): a great flame, broad locks in layers that
## rise, sweep over and fall, their tips flicking up.
static func _tail(s: MountSculpt) -> void:
	var v0 := s.verts.size()
	var i0 := s.idx.size()
	# [spread, length, width, tip's lift, heat, how far the tip swings back in], the pairs.
	for lock: Array in [[0.42, 1.04, 0.18, 0.04, 0.0, 0.1], [0.85, 0.92, 0.17, 0.08, 0.0, 0.2], [1.1, 0.66, 0.13, 0.2, 0.0, 0.5], [0.55, 0.74, 0.14, 0.14, 0.12, 0.4]]:
		_tail_lock(s, lock)
	_mirror(s, v0, i0)
	for lock: Array in [[0.0, 1.16, 0.24, 0.02, 0.0, 0.5], [0.12, 0.92, 0.18, 0.1, 0.1, -0.9], [-0.1, 0.66, 0.14, 0.18, 0.22, -1.2]]:
		_tail_lock(s, lock)


static func _tail_lock(s: MountSculpt, lock: Array) -> void:
	var x := float(lock[0])
	var length := float(lock[1])
	var above := float(lock[4]) * 0.22
	var root := Vector3(x * 0.06, 0.02, -0.02)
	_flame(s, [root, root + Vector3(x * 0.2, 0.34 + above, -0.4), root + Vector3(x * 0.42, 0.1 - length * 0.75 + above, -0.42 - above * 0.5), root + Vector3(x * float(lock[5]), -length * 0.66 + float(lock[3]) * 0.6, -0.95 - float(lock[3]) * 0.4)],
		Vector3(x * 0.6, 0.75, -0.6), lock[2], 0.1, MANE_EDGE, MANE_CORE, lock[4], 12, 8, 0.45)
