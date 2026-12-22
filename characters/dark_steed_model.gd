class_name DarkSteedModel
extends RefCounted
## ม้าทมิฬ's sculpted body (MountVisual._build_dark_steed): where the other mounts are put
## together from MeshKit's primitives, this one is lofted, ring by ring along smooth
## profiles, into a real horse's shape (deep chest, tucked belly, arched neck, a tapering
## head, legs with knees, hocks and fetlocks), with its colours in the vertices. Two
## materials draw all of it: lit() (the black coat, the dark plate armour, the gold) and
## glow() (unshaded: the gold ลายกนก on the coat, the flame mane and tail, the eyes).
## Meshes are built once and shared (mesh()); the horse faces +Z, its feet on y = 0.

const X := Vector3.RIGHT
const FWD := Vector3.BACK

# Where MountVisual hangs the moving parts.
const POLL := Vector3(0, 2.68, 1.04)
const FRONT_HIP := Vector3(0.24, 1.12, 0.6)
const HIND_HIP := Vector3(0.26, 1.16, -0.66)
const DOCK := Vector3(0, 1.64, -1.0)
const SEAT := Vector3(0, 1.87, -0.08)
## The barrel's two ends.
const FRONT := 1.04
const REAR := -1.06
## The head's line from the poll to the muzzle, and its face side (head space).
const HEAD_DIR := Vector3(0, -0.8, 0.6)
const HEAD_FACE := Vector3(0, 0.6, 0.8)
## The three mane groups' pivots (MountVisual sways each): where on the neck (0-1).
const MANE_AT: Array[float] = [0.2, 0.52, 0.84]
const MANE_LOCKS := 11

# Palette: a black coat with a cold blue sheen, black plate, gold, ruby.
const COAT := Color("1b1826")
const COAT_TOP := Color("353150")
const COAT_LOW := Color("0d0b14")
const MUZZLE := Color("2c2840")
const PLATE := Color("211e30")
const PLATE_TOP := Color("443f66")
const PLATE_LOW := Color("110f1c")
const GOLD := Color("e3b24c")
const GOLD_HI := Color("ffe08c")
const GOLD_LOW := Color("9a6a20")
const WINE := Color("7a1830")
const WINE_LOW := Color("3c0e20")
const LEATHER := Color("1e1830")
const LEATHER_TOP := Color("3a2f58")
const LINE := Color("ffd36b")
const LINE_HOT := Color("fff2bc")
# The mane and tail: gold flame, dark at the root.
const FIRE0 := Color("3a2410")
const FIRE1 := Color("c88a18")
const FIRE2 := Color("ffcb3e")
const FIRE3 := Color("fff6cf")
# The eyes' fire and the hooves': red.
const BLAZE0 := Color("ff1c10")
const BLAZE1 := Color("ff6418")
const BLAZE2 := Color("ffcf5a")
const GEM := Color("b80814")
const GEM_HOT := Color("ff4a3a")

## The barrel from the rump to the breast: [z, centre height, half width, up, down].
const BODY := [
	[-1.06, 1.56, 0.03, 0.03, 0.03],
	[-1.0, 1.54, 0.2, 0.22, 0.24],
	[-0.86, 1.51, 0.34, 0.33, 0.37],
	[-0.64, 1.48, 0.41, 0.38, 0.4],
	[-0.36, 1.47, 0.37, 0.36, 0.31],
	[-0.08, 1.45, 0.37, 0.37, 0.34],
	[0.2, 1.43, 0.39, 0.4, 0.41],
	[0.46, 1.43, 0.4, 0.44, 0.45],
	[0.68, 1.45, 0.38, 0.45, 0.43],
	[0.86, 1.48, 0.31, 0.39, 0.37],
	[0.98, 1.5, 0.19, 0.25, 0.25],
	[1.04, 1.51, 0.03, 0.03, 0.03],
]
## The neck's centre line (a cubic Bézier, withers to poll) and [t, half width, half depth].
const NECK_PATH := [Vector3(0, 1.54, 0.56), Vector3(0, 2.08, 0.46), Vector3(0, 2.54, 0.66), Vector3(0, 2.68, 1.04)]
const NECK := [[0.0, 0.27, 0.37], [0.25, 0.22, 0.3], [0.5, 0.175, 0.24], [0.75, 0.15, 0.2], [1.0, 0.135, 0.175]]
## The head from the poll to the muzzle: [along, half width, face side, jaw side].
const HEAD := [
	[-0.13, 0.02, 0.02, 0.02],
	[-0.07, 0.125, 0.13, 0.12],
	[0.03, 0.17, 0.165, 0.19],
	[0.16, 0.185, 0.17, 0.23],
	[0.3, 0.165, 0.15, 0.2],
	[0.44, 0.125, 0.12, 0.135],
	[0.58, 0.108, 0.105, 0.1],
	[0.68, 0.114, 0.107, 0.107],
	[0.76, 0.09, 0.085, 0.09],
	[0.8, 0.02, 0.02, 0.02],
]
## The legs from inside the body to the pastern: [y, z, half width, half depth].
const LEG_FRONT := [
	[0.34, 0.0, 0.05, 0.09],
	[0.2, 0.0, 0.11, 0.18],
	[0.02, 0.0, 0.13, 0.2],
	[-0.2, 0.01, 0.1, 0.14],
	[-0.4, 0.02, 0.076, 0.09],
	[-0.53, 0.02, 0.068, 0.076],
	[-0.6, 0.025, 0.076, 0.084],
	[-0.67, 0.02, 0.055, 0.06],
	[-0.84, 0.015, 0.048, 0.052],
	[-0.92, 0.01, 0.062, 0.07],
	[-1.0, 0.03, 0.052, 0.058],
]
const LEG_HIND := [
	[0.36, 0.02, 0.05, 0.09],
	[0.2, 0.02, 0.12, 0.21],
	[0.0, 0.03, 0.145, 0.25],
	[-0.22, 0.05, 0.115, 0.18],
	[-0.42, 0.0, 0.082, 0.11],
	[-0.58, -0.09, 0.066, 0.078],
	[-0.66, -0.12, 0.07, 0.082],
	[-0.74, -0.11, 0.054, 0.06],
	[-0.9, -0.08, 0.048, 0.052],
	[-0.98, -0.07, 0.062, 0.07],
	[-1.04, -0.045, 0.052, 0.058],
]

static var _meshes: Dictionary = {}
static var _lit: StandardMaterial3D
static var _glow: StandardMaterial3D


## The lit paint: toon light, the colours in the vertices, a strong rim (the sheen of a
## black coat and of polished plate), both faces drawn (the armour's shells are open).
static func lit() -> StandardMaterial3D:
	if _lit == null:
		_lit = StandardMaterial3D.new()
		_lit.vertex_color_use_as_albedo = true
		_lit.vertex_color_is_srgb = true
		_lit.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		_lit.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		_lit.roughness = 1.0
		_lit.rim_enabled = true
		_lit.rim = 0.3
		_lit.rim_tint = 0.3
		_lit.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _lit


## The glowing paint: unshaded, the colours in the vertices (bright in daylight and in
## ยมโลก's dark alike).
static func glow() -> StandardMaterial3D:
	if _glow == null:
		_glow = StandardMaterial3D.new()
		_glow.vertex_color_use_as_albedo = true
		_glow.vertex_color_is_srgb = true
		_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _glow


## "body" / "body_glow" / "head" / "head_glow" / "leg_front" / "leg_hind" / "tail" /
## "mane0".."mane2" / "hoof_fire" / "eye_fire".
static func mesh(kind: String) -> ArrayMesh:
	if not _meshes.has(kind):
		var s := Sculpt.new()
		match kind:
			"body": _body(s)
			"body_glow": _body_glow(s)
			"head": _head(s)
			"head_glow": _head_glow(s)
			"leg_front": _leg(s, LEG_FRONT, false)
			"leg_hind": _leg(s, LEG_HIND, true)
			"tail": _tail(s)
			"hoof_fire": _hoof_fire(s)
			"eye_fire": _eye_fire(s)
			_: _mane(s, int(kind.trim_prefix("mane")))
		_meshes[kind] = s.commit()
	return _meshes[kind]


# ---------------------------------------------------------------------------
# The sculpting tool
# ---------------------------------------------------------------------------
class Sculpt:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()

	## A skin over `rings` ({c: centre, u, w: half axes, w2: the half axis below (optional),
	## col | top/mid/low: colours by height on the ring}), `sides` round, from angle a0 to
	## a1 (a full turn closes it). Smooth normals, measured on the skin itself.
	func loft(rings: Array, sides: int, a0 := 0.0, a1 := TAU) -> void:
		var closed := absf((a1 - a0) - TAU) < 0.001
		var n := sides + 1
		var base := verts.size()
		var count := rings.size()
		for i in count:
			var r: Dictionary = rings[i]
			var c: Vector3 = r.c
			var u: Vector3 = r.u
			var w: Vector3 = r.w
			var w2: Vector3 = r.get("w2", w)
			for j in n:
				var a := lerpf(a0, a1, float(j) / float(sides))
				var s := sin(a)
				verts.append(c + u * cos(a) + (w if s >= 0.0 else w2) * s)
				cols.append(_tone(r, s))
				norms.append(Vector3.UP)
		for i in count:
			var c: Vector3 = rings[i].c
			var axis: Vector3 = (rings[mini(i + 1, count - 1)].c as Vector3) - (rings[maxi(i - 1, 0)].c as Vector3)
			for j in n:
				var jn := (j + 1) % sides if closed else mini(j + 1, sides)
				var jp := (j - 1 + sides) % sides if closed else maxi(j - 1, 0)
				var p := verts[base + i * n + j]
				var ta := verts[base + i * n + jn] - verts[base + i * n + jp]
				var ts := verts[base + mini(i + 1, count - 1) * n + j] - verts[base + maxi(i - 1, 0) * n + j]
				var nn := ts.cross(ta)
				var out := p - c
				if nn.length_squared() < 1e-12 or out.length_squared() < 1e-7:
					# A closed end: along the axis, away from the rest.
					nn = axis.normalized() * (1.0 if i == count - 1 else -1.0)
					if nn.length_squared() < 0.5:
						nn = Vector3.UP
				else:
					nn = nn.normalized()
					if nn.dot(out) < 0.0:
						nn = -nn
				norms[base + i * n + j] = nn
		for i in count - 1:
			for j in sides:
				var a := base + i * n + j
				idx.append(a)
				idx.append(a + n)
				idx.append(a + 1)
				idx.append(a + 1)
				idx.append(a + n)
				idx.append(a + n + 1)

	static func _tone(r: Dictionary, s: float) -> Color:
		if r.has("col"):
			return r.col
		var mid: Color = r.mid
		if s >= 0.0:
			return mid.lerp(r.top, pow(s, 1.6))
		return mid.lerp(r.low, pow(-s, 1.3))

	## A tube along `path`: radii[i] is Vector2(in the plane across `ref`, along `ref`),
	## tones[i] its colour. `ref` is the direction the path never runs along. With
	## `shade`, each ring runs from a darker edge to a lighter one across the first axis
	## (a ribbon with depth: the flame locks).
	func tube(path: Array, radii: Array, tones: Array, sides := 6, ref := Vector3.RIGHT, shade := 0.0) -> void:
		var rings := []
		for i in path.size():
			var t: Vector3 = ((path[mini(i + 1, path.size() - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
			var u := t.cross(ref)
			if u.length_squared() < 0.0001:
				u = t.cross(Vector3.UP)
			u = u.normalized()
			var w := u.cross(t).normalized()
			var r: Vector2 = radii[mini(i, radii.size() - 1)]
			var tone: Color = tones[mini(i, tones.size() - 1)]
			if shade > 0.0:
				rings.append({"c": path[i], "u": w * maxf(r.y, 0.0006), "w": u * maxf(r.x, 0.0006),
					"top": tone.darkened(shade), "mid": tone, "low": tone.lightened(shade * 0.7)})
			else:
				rings.append({"c": path[i], "u": u * maxf(r.x, 0.0006), "w": w * maxf(r.y, 0.0006), "col": tone})
		loft(rings, sides)

	## An ellipsoid: half axes ax, ay, az, `top` at +ay to `low` at -ay.
	func blob(c: Vector3, ax: Vector3, ay: Vector3, az: Vector3, top: Color, low: Color, sides := 8, bands := 5) -> void:
		var rings := []
		for i in bands + 1:
			var phi := PI * float(i) / float(bands)
			var rr := maxf(sin(phi), 0.03)
			rings.append({"c": c + ay * cos(phi), "u": ax * rr, "w": az * rr, "col": top.lerp(low, float(i) / float(bands))})
		loft(rings, sides)

	func commit() -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		arrays[Mesh.ARRAY_COLOR] = cols
		arrays[Mesh.ARRAY_INDEX] = idx
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return out


# ---------------------------------------------------------------------------
# Profiles
# ---------------------------------------------------------------------------

## A profile's row at `t` (its first column), smooth through its keys.
static func sample(keys: Array, t: float) -> Array:
	var last := keys.size() - 1
	var up := float(keys[last][0]) > float(keys[0][0])
	var i := 0
	while i < last - 1 and (float(keys[i + 1][0]) < t if up else float(keys[i + 1][0]) > t):
		i += 1
	var a: Array = keys[i]
	var b: Array = keys[i + 1]
	var pre: Array = keys[maxi(i - 1, 0)]
	var post: Array = keys[mini(i + 2, last)]
	var span := float(b[0]) - float(a[0])
	var k := clampf((t - float(a[0])) / span, 0.0, 1.0) if absf(span) > 0.00001 else 0.0
	var out := [t]
	for n in range(1, a.size()):
		var lo := minf(float(a[n]), float(b[n]))
		var hi := maxf(float(a[n]), float(b[n]))
		# Never past the two keys it lies between (no bulge beside a sharp step).
		out.append(clampf(cubic_interpolate(float(a[n]), float(b[n]), float(pre[n]), float(post[n]), k), lo - (hi - lo) * 0.08, hi + (hi - lo) * 0.08))
	return out


static func neck_at(t: float) -> Vector3:
	var a: Vector3 = NECK_PATH[0]
	var b: Vector3 = NECK_PATH[1]
	var c: Vector3 = NECK_PATH[2]
	var d: Vector3 = NECK_PATH[3]
	return a.bezier_interpolate(b, c, d, t)


static func neck_dir(t: float) -> Vector3:
	var a: Vector3 = NECK_PATH[0]
	var b: Vector3 = NECK_PATH[1]
	var c: Vector3 = NECK_PATH[2]
	var d: Vector3 = NECK_PATH[3]
	return a.bezier_derivative(b, c, d, t).normalized()


## The neck's crest side at `t` (across its line, towards the mane).
static func neck_crest(t: float) -> Vector3:
	return neck_dir(t).cross(X).normalized()


## The point of the crest at `t` (where the mane grows).
static func crest(t: float) -> Vector3:
	var k := sample(NECK, clampf(t, 0.0, 1.0))
	return neck_at(t) + neck_crest(t) * float(k[2]) * 0.9


## A point on the barrel's skin: at z, height y, on side (+1 / -1), `lift` off it.
static func flank(z: float, y: float, side: float, lift := 0.012) -> Vector3:
	var k := sample(BODY, z)
	var dy := y - float(k[1])
	var ry := float(k[3]) if dy >= 0.0 else float(k[4])
	var q := clampf(dy / ry, -0.985, 0.985)
	var x := float(k[2]) * sqrt(1.0 - q * q)
	var n := Vector3(x / (float(k[2]) * float(k[2])), dy / (ry * ry), 0.0).normalized()
	return Vector3(side * (x + n.x * lift), y + n.y * lift, z)


## The barrel's ring at z, grown by `ku` / `kw` (armour, saddle, straps).
static func _body_ring(z: float, ku := 1.0, kw := 1.0) -> Dictionary:
	var k := sample(BODY, z)
	return {"c": Vector3(0, float(k[1]), z), "u": X * float(k[2]) * ku, "w": Vector3.UP * float(k[3]) * kw, "w2": Vector3.UP * float(k[4]) * kw}


static func _toned(ring: Dictionary, top: Color, mid: Color, low: Color) -> Dictionary:
	ring["top"] = top
	ring["mid"] = mid
	ring["low"] = low
	return ring


## A point of a shell over the barrel at z and angle a (degrees; 90 = the spine).
static func _shell(z: float, a: float, k := 1.03) -> Vector3:
	var r := _body_ring(z, k, k)
	var s := sin(deg_to_rad(a))
	return (r.c as Vector3) + (r.u as Vector3) * cos(deg_to_rad(a)) + ((r.w if s >= 0.0 else r.w2) as Vector3) * s


static func _fire(h: float) -> Color:
	if h < 0.14:
		return FIRE0.lerp(FIRE1, h / 0.14)
	if h < 0.6:
		return FIRE1.lerp(FIRE2, (h - 0.14) / 0.46)
	return FIRE2.lerp(FIRE3, (h - 0.6) / 0.4)


static func _blaze(h: float) -> Color:
	if h < 0.55:
		return BLAZE0.lerp(BLAZE1, h / 0.55)
	return BLAZE1.lerp(BLAZE2, (h - 0.55) / 0.45)


## A flame's width along its length (0-1): `root` wide where it starts, full a quarter
## of the way up, a fine point at the end.
static func _taper(h: float, root := 0.35, power := 0.7) -> float:
	return (root + (1.0 - root) * smoothstep(0.0, 0.25, h)) * pow(maxf(1.0 - h, 0.0), power)


## A point of the neck's skin at `t` along it and angle a round it (0 the +X side,
## PI/2 the crest), on `side`, grown by k.
static func neck_pt(t: float, a: float, side: float, k := 1.04) -> Vector3:
	var row := sample(NECK, t)
	var sn := sin(a)
	return neck_at(t) + X * side * float(row[1]) * cos(a) * k + neck_crest(t) * float(row[2]) * (0.9 if sn >= 0.0 else 1.1) * sn * k


# ---------------------------------------------------------------------------
# Body (the barrel, the neck, the armour and the saddle)
# ---------------------------------------------------------------------------
static func _body(s: Sculpt) -> void:
	# The barrel.
	var rings := []
	for i in 45:
		var z := lerpf(REAR, FRONT, float(i) / 44.0)
		rings.append(_toned(_body_ring(z), COAT_TOP, COAT, COAT_LOW))
	s.loft(rings, 22)
	# The neck: a high arch, deep where it leaves the shoulders; its crest catches the
	# light, its throat stays as dark as the coat (not a black slab from the front).
	rings = []
	for i in 19:
		var t := float(i) / 18.0 * 1.05
		var k := sample(NECK, minf(t, 1.0))
		var close := 1.0 if t <= 1.0 else 0.25
		var crest_dir := neck_crest(minf(t, 1.0))
		rings.append({"c": neck_at(minf(t, 1.0)) + neck_dir(1.0) * maxf(t - 1.0, 0.0) * 2.4, "u": X * float(k[1]) * close, "w": crest_dir * float(k[2]) * 0.9 * close,
			"w2": crest_dir * float(k[2]) * 1.1 * close, "top": COAT_TOP, "mid": COAT, "low": COAT.lerp(COAT_LOW, 0.4)})
	s.loft(rings, 16)
	# A gold collar where the neck leaves the shoulders.
	rings = []
	for step: Array in [[0.15, 1.0, GOLD_LOW], [0.155, 1.09, GOLD_HI], [0.2, 1.09, GOLD], [0.205, 1.0, GOLD_LOW]]:
		var t := float(step[0])
		var k := sample(NECK, t)
		var grow := float(step[1])
		rings.append({"c": neck_at(t), "u": X * float(k[1]) * grow, "w": neck_crest(t) * float(k[2]) * 0.9 * grow, "w2": neck_crest(t) * float(k[2]) * 1.1 * grow, "col": step[2]})
	s.loft(rings, 16)
	_peytral(s)
	_crupper(s)
	_saddle(s)
	# The tail's dark root, gold-ringed.
	s.tube([DOCK + Vector3(0, -0.06, 0.1), DOCK + Vector3(0, 0.04, -0.06), DOCK + Vector3(0, 0.06, -0.2)], [Vector2(0.1, 0.1), Vector2(0.085, 0.085), Vector2(0.07, 0.07)], [COAT, COAT, FIRE0], 8)
	s.tube([DOCK + Vector3(0, 0.035, -0.07), DOCK + Vector3(0, 0.05, -0.12)], [Vector2(0.105, 0.105), Vector2(0.1, 0.1)], [GOLD_HI, GOLD], 8)


## The breastplate: black plate over the chest, a gold rim behind it and a gold boss.
static func _peytral(s: Sculpt) -> void:
	var back := FRONT - 0.36
	var rings := []
	for step: Array in [[0.0, 1.0], [0.005, 1.07], [0.045, 1.07], [0.05, 1.045]]:
		rings.append(_toned(_body_ring(back + float(step[0]), float(step[1]), float(step[1])), GOLD_HI, GOLD, GOLD_LOW))
	s.loft(rings, 22)
	rings = []
	for i in 9:
		var z := lerpf(back + 0.05, FRONT, float(i) / 8.0)
		rings.append(_toned(_body_ring(z, 1.045, 1.045), PLATE_TOP, PLATE, PLATE_LOW))
	# The plate closes over the breast a little ahead of the coat.
	rings.append({"c": Vector3(0, 1.51, FRONT + 0.025), "u": X * 0.02, "w": Vector3.UP * 0.02, "col": PLATE})
	s.loft(rings, 22)
	# The boss: a gold diamond on the breast (its ruby glows, _body_glow).
	s.blob(Vector3(0, 1.49, FRONT), X * 0.11, FWD * 0.045, Vector3.UP * 0.17, GOLD_HI, GOLD_LOW, 4, 3)
	# Two gold ribs sweeping back from the boss along the plate.
	for side: float in [-1.0, 1.0]:
		var path := []
		for i in 7:
			var h := float(i) / 6.0
			path.append(_shell(lerpf(FRONT - 0.04, back + 0.03, h), 90.0 - side * lerpf(74.0, 96.0, h), 1.06))
		s.tube(path, [Vector2(0.028, 0.014), Vector2(0.022, 0.012), Vector2(0.01, 0.008)], [GOLD_HI, GOLD, GOLD_LOW], 5, FWD)


## The croup plate: black plate over the haunches, gold-edged, a row of gold studs.
static func _crupper(s: Sculpt) -> void:
	var z0 := -0.94
	var z1 := -0.5
	var rings := []
	for i in 9:
		var z := lerpf(z0, z1, float(i) / 8.0)
		rings.append(_toned(_body_ring(z, 1.04, 1.04), PLATE_TOP, PLATE, PLATE_LOW))
	s.loft(rings, 12, deg_to_rad(38.0), deg_to_rad(142.0))
	for side: float in [-1.0, 1.0]:
		var edge := []
		for i in 9:
			edge.append(_shell(lerpf(z0, z1, float(i) / 8.0), 90.0 - side * 52.0, 1.05))
		s.tube(edge, [Vector2(0.02, 0.016)], [GOLD], 5, Vector3.UP)
	for z: float in [z0, z1]:
		var rim := []
		for i in 11:
			rim.append(_shell(z, lerpf(38.0, 142.0, float(i) / 10.0), 1.05))
		s.tube(rim, [Vector2(0.02, 0.016)], [GOLD_HI], 5, FWD)
	for i in 4:
		var z := lerpf(z0 + 0.08, z1 - 0.08, float(i) / 3.0)
		s.blob(_shell(z, 90.0, 1.055), X * 0.038, Vector3.UP * 0.032, FWD * 0.038, GOLD_HI, GOLD, 6, 3)


## The saddle: a wine cloth with a gold border and tassels, a dark leather seat with a
## gold-knobbed pommel and a raised cantle, a girth and two stirrups.
static func _saddle(s: Sculpt) -> void:
	var z0 := -0.46
	var z1 := 0.3
	var rings := []
	for i in 12:
		var z := lerpf(z0, z1, float(i) / 11.0)
		rings.append(_toned(_body_ring(z, 1.03, 1.03), WINE, WINE.lerp(WINE_LOW, 0.4), WINE_LOW))
	s.loft(rings, 14, deg_to_rad(20.0), deg_to_rad(160.0))
	# Its gold border, all the way round, and a tassel at each corner.
	for side: float in [-1.0, 1.0]:
		var edge := []
		for i in 12:
			edge.append(_shell(lerpf(z0, z1, float(i) / 11.0), 90.0 - side * 70.0, 1.04))
		s.tube(edge, [Vector2(0.026, 0.014)], [GOLD_HI], 5, Vector3.UP)
		for z: float in [z0, z1]:
			var corner := _shell(z, 90.0 - side * 70.0, 1.04)
			s.tube([corner, corner + Vector3(side * 0.01, -0.07, 0), corner + Vector3(side * 0.012, -0.15, 0)], [Vector2(0.012, 0.012), Vector2(0.03, 0.03), Vector2(0.004, 0.004)], [GOLD, GOLD_HI, GOLD_LOW], 6, FWD)
	for z: float in [z0, z1]:
		var rim := []
		for i in 13:
			rim.append(_shell(z, lerpf(20.0, 160.0, float(i) / 12.0), 1.04))
		s.tube(rim, [Vector2(0.026, 0.014)], [GOLD], 5, FWD)
	# The seat: low in the middle, rising to the pommel and the cantle.
	rings = []
	for step: Array in [[-0.4, 1.04, 1.2], [-0.36, 1.09, 1.3], [-0.3, 1.09, 1.19], [-0.18, 1.08, 1.1], [-0.06, 1.08, 1.085], [0.08, 1.08, 1.1], [0.17, 1.08, 1.17], [0.22, 1.07, 1.22], [0.25, 1.03, 1.12]]:
		rings.append(_toned(_body_ring(float(step[0]), float(step[1]), float(step[2])), LEATHER_TOP, LEATHER, LEATHER))
	s.loft(rings, 12, deg_to_rad(42.0), deg_to_rad(138.0))
	# Gold piping on the cantle and the pommel, a knob on the pommel.
	for step: Array in [[-0.36, 1.3], [0.22, 1.22]]:
		var arc := []
		for i in 11:
			var a := deg_to_rad(lerpf(42.0, 138.0, float(i) / 10.0))
			var r := _body_ring(float(step[0]), 1.1, float(step[1]) + 0.01)
			arc.append((r.c as Vector3) + (r.u as Vector3) * cos(a) + (r.w as Vector3) * sin(a))
		s.tube(arc, [Vector2(0.022, 0.022)], [GOLD_HI], 5, FWD)
	var top := sample(BODY, 0.22)
	s.blob(Vector3(0, float(top[1]) + float(top[3]) * 1.22 + 0.05, 0.22), X * 0.05, Vector3.UP * 0.06, FWD * 0.05, GOLD_HI, GOLD, 8, 4)
	# The girth under the belly, a gold buckle on each side.
	rings = []
	for z: float in [0.05, 0.14]:
		rings.append(_toned(_body_ring(z, 1.025, 1.025), LEATHER, LEATHER, LEATHER.lerp(COAT_LOW, 0.5)))
	s.loft(rings, 16, deg_to_rad(160.0), deg_to_rad(380.0))
	for side: float in [-1.0, 1.0]:
		s.blob(_shell(0.095, 90.0 - side * 84.0, 1.045), X * 0.02, Vector3.UP * 0.05, FWD * 0.045, GOLD_HI, GOLD, 6, 3)
		# The stirrup: a leather strap down the flank, a gold bow at its end.
		var from := _shell(0.0, 90.0 - side * 66.0, 1.045)
		var foot := Vector3(from.x + side * 0.07, 1.2, 0.0)
		s.tube([from, from.lerp(foot, 0.5) + Vector3(side * 0.015, 0, 0), foot], [Vector2(0.03, 0.012)], [LEATHER_TOP, LEATHER, LEATHER], 4, FWD)
		var bow := []
		for i in 11:
			var a := TAU * float(i) / 10.0
			bow.append(foot + Vector3(0, -0.1 + cos(a) * 0.1, sin(a) * 0.085))
		s.tube(bow, [Vector2(0.016, 0.016)], [GOLD_HI, GOLD, GOLD_LOW, GOLD, GOLD_HI, GOLD, GOLD_LOW, GOLD, GOLD_HI, GOLD, GOLD_HI], 5, X)
		s.tube([foot + Vector3(-side * 0.02, -0.19, -0.08), foot + Vector3(-side * 0.02, -0.19, 0.08)], [Vector2(0.014, 0.04)], [GOLD_LOW], 4, X)


# ---------------------------------------------------------------------------
# The gold ลายกนก on the coat and the rubies (glow)
# ---------------------------------------------------------------------------

## A line laid on a flank through (z, y) points: thick where it starts, a fine point
## where it ends, glowing gold to a pale tip.
static func _flank_line(s: Sculpt, pts: Array, side: float, thick: float) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in pts.size():
		var h := float(i) / float(pts.size() - 1)
		var p: Vector2 = pts[i]
		path.append(flank(p.x, p.y, side, 0.014))
		radii.append(Vector2(thick * _taper(h, 0.45, 0.55), 0.009))
		tones.append(LINE.lerp(LINE_HOT, pow(h, 1.5)))
	s.tube(path, radii, tones, 4, X * side)


## A spiral of (z, y) points: from radius r0 at angle `from` (degrees) winding `turns`
## in to r1.
static func _spiral(centre: Vector2, r0: float, r1: float, from: float, turns: float, n := 22) -> Array:
	var out := []
	for i in n + 1:
		var h := float(i) / float(n)
		var a := deg_to_rad(from) + turns * TAU * h
		var r := lerpf(r0, r1, pow(h, 0.75))
		out.append(centre + Vector2(cos(a), sin(a)) * r)
	return out


## A flame tongue of (z, y) points: from `at` towards angle `to` (degrees), `length`
## long, curling by `curl`.
static func _tongue(at: Vector2, to: float, length: float, curl: float, n := 9) -> Array:
	var out := []
	var dir := Vector2(cos(deg_to_rad(to)), sin(deg_to_rad(to)))
	var across := Vector2(-dir.y, dir.x)
	for i in n + 1:
		var h := float(i) / float(n)
		out.append(at + dir * length * h + across * curl * length * h * h)
	return out


static func _body_glow(s: Sculpt) -> void:
	for side: float in [-1.0, 1.0]:
		# The shoulder: a kanok curl, flames streaming back off it under the saddle cloth.
		var shoulder := Vector2(0.47, 1.42)
		_flank_line(s, _spiral(shoulder, 0.18, 0.026, 205.0, -1.45), side, 0.03)
		_flank_line(s, _tongue(shoulder + Vector2(-0.17, -0.06), 168.0, 0.26, -0.35), side, 0.026)
		_flank_line(s, _tongue(shoulder + Vector2(-0.15, -0.14), 196.0, 0.34, -0.3), side, 0.028)
		_flank_line(s, _tongue(shoulder + Vector2(-0.07, -0.2), 222.0, 0.22, -0.4), side, 0.022)
		_flank_line(s, _tongue(shoulder + Vector2(0.09, -0.18), 285.0, 0.15, 0.5), side, 0.02)
		# The haunch: its mirror, the flames streaming forward and down the thigh.
		var haunch := Vector2(-0.68, 1.45)
		_flank_line(s, _spiral(haunch, 0.18, 0.026, -25.0, 1.45), side, 0.03)
		_flank_line(s, _tongue(haunch + Vector2(0.18, -0.05), 8.0, 0.24, 0.35), side, 0.026)
		_flank_line(s, _tongue(haunch + Vector2(0.16, -0.14), -18.0, 0.3, 0.3), side, 0.028)
		_flank_line(s, _tongue(haunch + Vector2(0.08, -0.2), -44.0, 0.2, 0.4), side, 0.022)
		# The belly line: a long wave between the two, a small curl in its middle.
		var wave := []
		for i in 15:
			var h := float(i) / 14.0
			wave.append(Vector2(lerpf(0.26, -0.46, h), 1.26 + sin(h * TAU) * 0.035 + h * 0.03))
		_flank_line(s, wave, side, 0.018)
		_flank_line(s, _spiral(Vector2(-0.1, 1.2), 0.07, 0.016, 80.0, 1.2, 14), side, 0.016)
		# Rubies in the hearts of the two curls.
		s.blob(flank(shoulder.x, shoulder.y, side, 0.02), X * 0.022, Vector3.UP * 0.034, FWD * 0.034, GEM_HOT, GEM, 6, 3)
		s.blob(flank(haunch.x, haunch.y, side, 0.02), X * 0.022, Vector3.UP * 0.034, FWD * 0.034, GEM_HOT, GEM, 6, 3)
		# The neck: two long flames running up it, under the mane.
		for n in 2:
			var path := []
			var radii := []
			var tones := []
			for i in 15:
				var h := float(i) / 14.0
				var t := lerpf(0.16 + n * 0.1, 0.74 + n * 0.14, h)
				var a := lerpf(-0.95, -0.45, h) + n * 0.5 + sin(h * PI) * 0.1
				path.append(neck_pt(t, a, side))
				radii.append(Vector2((0.026 - n * 0.006) * _taper(h, 0.3, 0.6), 0.009))
				tones.append(LINE.lerp(LINE_HOT, h * h))
			s.tube(path, radii, tones, 4, X * side)
		# The breastplate's wings: a curl on each side of the boss.
		var wing := []
		var wing_r := []
		var wing_c := []
		for i in 12:
			var h := float(i) / 11.0
			wing.append(_shell(lerpf(FRONT - 0.1, FRONT - 0.26, h) + sin(h * PI) * 0.03, 90.0 - side * lerpf(60.0, 150.0, h), 1.06))
			wing_r.append(Vector2(0.02 * (1.0 - h * 0.8), 0.008))
			wing_c.append(LINE.lerp(LINE_HOT, h))
		s.tube(wing, wing_r, wing_c, 4, FWD)
	# The boss's ruby.
	s.blob(Vector3(0, 1.49, FRONT + 0.04), X * 0.05, FWD * 0.03, Vector3.UP * 0.085, GEM_HOT, GEM, 4, 3)
	# A gold thread down the croup plate's spine.
	s.tube([_shell(-0.54, 90.0, 1.065), _shell(-0.72, 90.0, 1.065), _shell(-0.9, 90.0, 1.065)], [Vector2(0.012, 0.008)], [LINE, LINE_HOT, LINE], 4, X)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------

## A point of the head's skin `along` it, at angle a (radians: 0 the +X cheek, PI/2 the
## face line), grown by k.
static func _head_pt(along: float, a: float, k := 1.0) -> Vector3:
	var row := sample(HEAD, along)
	var s := sin(a)
	return HEAD_DIR * along + X * float(row[1]) * cos(a) * k + HEAD_FACE * (float(row[2]) if s >= 0.0 else float(row[3])) * s * k


## The centre of an eye (head space).
static func eye_at(side: float) -> Vector3:
	return _head_pt(0.21, PI * 0.5 - side * 0.94)


## The way an eye's fire streams (head space): back past the cheek, out and up a little.
static func eye_fire_dir(side: float) -> Vector3:
	return Vector3(side * 0.5, 0.5, -0.72).normalized()


static func _head(s: Sculpt) -> void:
	var rings := []
	for i in 30:
		var along := lerpf(-0.13, 0.8, float(i) / 29.0)
		var row := sample(HEAD, along)
		var nose := smoothstep(0.5, 0.78, along)
		rings.append({"c": HEAD_DIR * along, "u": X * float(row[1]), "w": HEAD_FACE * float(row[2]), "w2": HEAD_FACE * float(row[3]),
			"top": COAT_TOP.lerp(MUZZLE, nose), "mid": COAT.lerp(MUZZLE, nose * 0.8), "low": COAT.lerp(COAT_LOW, 0.5).lerp(MUZZLE, nose * 0.5)})
	s.loft(rings, 16)
	# The chamfron: black plate down the face, narrowing to the nose, gold-edged, a gold
	# ridge down its middle.
	rings = []
	for i in 12:
		var h := float(i) / 11.0
		var along := lerpf(-0.02, 0.56, h)
		var row := sample(HEAD, along)
		var narrow := lerpf(1.0, 0.5, h * h)
		rings.append({"c": HEAD_DIR * along, "u": X * float(row[1]) * 1.07 * narrow, "w": HEAD_FACE * (float(row[2]) * 1.07 + 0.006), "top": PLATE_TOP, "mid": PLATE, "low": PLATE_LOW})
	s.loft(rings, 8, deg_to_rad(38.0), deg_to_rad(142.0))
	var ridge := []
	for i in 8:
		ridge.append(_head_pt(lerpf(0.33, 0.56, float(i) / 7.0), PI * 0.5, 1.09) + HEAD_FACE * 0.008)
	s.tube(ridge, [Vector2(0.012, 0.014), Vector2(0.009, 0.01), Vector2(0.004, 0.004)], [GOLD_HI, GOLD, GOLD], 5, X)
	for side: float in [-1.0, 1.0]:
		var edge := []
		for i in 12:
			var h := float(i) / 11.0
			var along := lerpf(-0.02, 0.56, h)
			var row := sample(HEAD, along)
			var a := deg_to_rad(90.0 - side * 52.0)
			edge.append(HEAD_DIR * along + X * float(row[1]) * 1.08 * lerpf(1.0, 0.5, h * h) * cos(a) + HEAD_FACE * (float(row[2]) * 1.08 + 0.008) * sin(a))
		s.tube(edge, [Vector2(0.014, 0.012)], [GOLD_HI, GOLD], 5, HEAD_FACE)
	# The noseband and the cheek straps.
	rings = []
	for along: float in [0.5, 0.54]:
		var row := sample(HEAD, along)
		rings.append({"c": HEAD_DIR * along, "u": X * float(row[1]) * 1.06, "w": HEAD_FACE * float(row[2]) * 1.06, "w2": HEAD_FACE * float(row[3]) * 1.06, "top": GOLD_HI, "mid": GOLD, "low": GOLD_LOW})
	s.loft(rings, 14)
	for side: float in [-1.0, 1.0]:
		var strap := []
		for i in 8:
			var h := float(i) / 7.0
			strap.append(_head_pt(lerpf(0.52, 0.02, h), (PI * 0.5 - side * PI * 0.5) + side * lerpf(-0.25, 0.5, h), 1.05))
		s.tube(strap, [Vector2(0.014, 0.008)], [GOLD, GOLD_LOW], 4, X * side)
		# The bit ring.
		var bit := _head_pt(0.6, PI * 0.5 - side * PI * 0.5 - side * 0.5, 1.08)
		var loop := []
		for i in 9:
			var a := TAU * float(i) / 8.0
			loop.append(bit + HEAD_DIR * cos(a) * 0.04 + HEAD_FACE * sin(a) * 0.04)
		s.tube(loop, [Vector2(0.009, 0.009)], [GOLD_HI], 4, X)
		# The ear: a pointed leaf, gold inside.
		var root := _head_pt(0.0, PI * 0.5 - side * 0.62, 0.9)
		var up := (HEAD_FACE * 0.55 + Vector3.UP * 0.75 + X * side * 0.28 - HEAD_DIR * 0.25).normalized()
		var across := up.cross(HEAD_DIR).normalized() * side
		var thick := across.cross(up).normalized()
		rings = []
		for step: Array in [[0.0, 0.028], [0.06, 0.056], [0.13, 0.06], [0.2, 0.046], [0.26, 0.024], [0.3, 0.003]]:
			var r := float(step[1])
			rings.append({"c": root + up * float(step[0]), "u": across * r, "w": thick * r * 0.5, "top": GOLD, "mid": COAT_TOP, "low": COAT})
		s.loft(rings, 8)
		# The brow: a gold ridge over the eye, slanting down to the nose (a fierce look).
		var eye := eye_at(side)
		var brow := []
		for i in 6:
			var h := float(i) / 5.0
			brow.append(eye + HEAD_DIR * lerpf(-0.11, 0.12, h) + HEAD_FACE * lerpf(0.1, 0.045, h) + X * side * lerpf(-0.012, 0.014, sin(h * PI)))
		s.tube(brow, [Vector2(0.012, 0.012), Vector2(0.024, 0.017), Vector2(0.02, 0.015), Vector2(0.004, 0.004)], [GOLD_LOW, GOLD_HI, GOLD, GOLD], 5, X * side)
		# The eye's black socket.
		s.blob(eye, X * 0.034, HEAD_FACE * 0.066, HEAD_DIR * 0.092, COAT_LOW, COAT_LOW, 8, 4)
	_horn(s)


## The horn: twisted (an oval turning as it rises: two ridges winding to the tip), gold
## light on the ridges and dark in the grooves, on a little gold crown.
static func horn_dir() -> Vector3:
	return (HEAD_FACE * 0.62 + Vector3.UP * 0.6 - HEAD_DIR * 0.02).normalized()


static func horn_root() -> Vector3:
	return _head_pt(0.1, PI * 0.5) - horn_dir() * 0.03


const HORN_LENGTH := 0.64
const HORN_GIRTH := 0.056
const HORN_TURNS := 2.0


static func _horn(s: Sculpt) -> void:
	var dir := horn_dir()
	var root := horn_root()
	var e1 := dir.cross(X).normalized()
	var rings := []
	for i in 29:
		var h := float(i) / 28.0
		var r := HORN_GIRTH * pow(1.0 - h, 0.85) + 0.003
		var turn := h * TAU * HORN_TURNS
		var u := X * cos(turn) + e1 * sin(turn)
		var w := dir.cross(u).normalized()
		# The long axis' ends are the ridges (bright), the short one's the grooves.
		rings.append({"c": root + dir * h * HORN_LENGTH, "u": u * r * 1.28, "w": w * r * 0.78, "top": GOLD_LOW, "mid": GOLD_HI, "low": GOLD_LOW})
	s.loft(rings, 12)
	# The crown at its foot: a gold band and five points.
	var band := []
	for i in 13:
		var a := TAU * float(i) / 12.0
		band.append(root + dir * 0.045 + (X * cos(a) + e1 * sin(a)) * 0.066)
	s.tube(band, [Vector2(0.018, 0.022)], [GOLD_HI, GOLD], 5, dir)
	for i in 5:
		var a := TAU * (float(i) + 0.5) / 5.0
		var out := X * cos(a) + e1 * sin(a)
		s.tube([root + dir * 0.05 + out * 0.064, root + dir * 0.13 + out * 0.09], [Vector2(0.017, 0.017), Vector2(0.002, 0.002)], [GOLD, GOLD_HI], 5, out.cross(dir))


static func _head_glow(s: Sculpt) -> void:
	for side: float in [-1.0, 1.0]:
		# The eye: burning red, a white-hot pupil.
		var eye := eye_at(side) + X * side * 0.016 + HEAD_FACE * 0.008
		s.blob(eye, X * 0.032, HEAD_FACE * 0.052, HEAD_DIR * 0.074, Color("ff5a2a"), Color("d40c0c"), 8, 4)
		s.blob(eye + X * side * 0.018 + HEAD_FACE * 0.008 + HEAD_DIR * 0.012, X * 0.018, HEAD_FACE * 0.022, HEAD_DIR * 0.03, Color("fff3c4"), Color("ffb347"), 6, 3)
		# An ember in the nostril.
		s.blob(_head_pt(0.71, PI * 0.5 - side * 0.75, 1.0), X * 0.012, HEAD_FACE * 0.014, HEAD_DIR * 0.022, BLAZE1, BLAZE0, 6, 3)
		# A curl on the cheek.
		var curl := []
		var radii := []
		var tones := []
		for i in 14:
			var h := float(i) / 13.0
			var a := deg_to_rad(250.0) - 1.3 * TAU * h
			var r := lerpf(0.075, 0.014, pow(h, 0.75))
			var along := 0.3 + cos(a) * r
			var ang := (PI * 0.5 - side * PI * 0.5) + side * (-0.45 + sin(a) * r * 5.0)
			curl.append(_head_pt(along, ang, 1.04))
			radii.append(Vector2(0.013 * (1.0 - h * 0.7), 0.006))
			tones.append(LINE.lerp(LINE_HOT, h))
		s.tube(curl, radii, tones, 4, X * side)
		# The forelock: two flames falling over the brow beside the horn.
		var from := _head_pt(-0.03, PI * 0.5 - side * 0.35, 1.0)
		var lock := []
		var lr := []
		var lc := []
		for i in 9:
			var h := float(i) / 8.0
			lock.append(from + HEAD_DIR * 0.27 * h + HEAD_FACE * (0.07 * sin(h * PI) + 0.02) + X * side * (0.04 + 0.05 * h * h))
			lr.append(Vector2(0.05, 0.024) * _taper(h, 0.5, 0.7))
			lc.append(_fire(0.2 + h * 0.8))
		s.tube(lock, lr, lc, 6, X * side, 0.18)
	# The ruby on the brow, under the horn.
	s.blob(_head_pt(0.27, PI * 0.5, 1.1), X * 0.032, HEAD_FACE * 0.02, HEAD_DIR * 0.046, GEM_HOT, GEM, 8, 4)
	# A thread of light winding up the horn, a spark at its tip.
	var dir := horn_dir()
	var root := horn_root()
	var e1 := dir.cross(X).normalized()
	var thread := []
	var radii := []
	var tones := []
	for i in 41:
		var h := float(i) / 40.0
		var r := (HORN_GIRTH * pow(1.0 - h, 0.85) + 0.003) * 1.3 + 0.003
		var turn := h * TAU * HORN_TURNS
		thread.append(root + dir * h * HORN_LENGTH + (X * cos(turn) + e1 * sin(turn)) * r)
		radii.append(Vector2(0.007, 0.007) * (1.0 - h * 0.5))
		tones.append(LINE.lerp(LINE_HOT, h))
	s.tube(thread, radii, tones, 4, dir)
	var tip := root + dir * (HORN_LENGTH + 0.005)
	s.blob(tip, X * 0.03, dir * 0.045, e1 * 0.03, Color.WHITE, LINE_HOT, 8, 4)


## The fire an eye burns with: three tongues along +Y (MountVisual turns it along
## eye_fire_dir and flickers it), curling to -Z, red to a gold tip.
static func _eye_fire(s: Sculpt) -> void:
	for n in 3:
		var k := float(n) - 1.0
		var tall := 0.4 - absf(k) * 0.15
		var path := []
		var radii := []
		var tones := []
		for i in 10:
			var h := float(i) / 9.0
			path.append(Vector3(sin(h * PI * 1.4 + k * 1.3) * 0.022 * h, tall * h, k * 0.04 * (1.0 - h * 0.3) - 0.1 * h * h))
			radii.append(Vector2(0.04, 0.034) * _taper(h, 0.55, 0.85) * (1.0 - absf(k) * 0.25))
			tones.append(_blaze(h))
		s.tube(path, radii, tones, 6, X)


# ---------------------------------------------------------------------------
# Legs
# ---------------------------------------------------------------------------
static func _leg(s: Sculpt, keys: Array, hind: bool) -> void:
	var top := float(keys[0][0])
	var bottom := float(keys[keys.size() - 1][0])
	var rings := []
	for i in 34:
		var y := lerpf(top, bottom, float(i) / 33.0)
		var k := sample(keys, y)
		rings.append({"c": Vector3(0, y, float(k[1])), "u": X * float(k[2]), "w": FWD * float(k[3]), "top": COAT.lerp(COAT_TOP, 0.6), "mid": COAT, "low": COAT.lerp(COAT_LOW, 0.5)})
	s.loft(rings, 12)
	# The hoof: gold, flaring to the ground.
	var foot := bottom - 0.12
	var toe := 0.03
	var pz := float(keys[keys.size() - 1][1])
	rings = [
		{"c": Vector3(0, bottom + 0.02, pz), "u": X * 0.056, "w": FWD * 0.062, "col": GOLD_HI},
		{"c": Vector3(0, bottom - 0.005, pz + 0.006), "u": X * 0.07, "w": FWD * 0.08, "col": GOLD_HI},
		{"c": Vector3(0, foot + 0.02, pz + toe), "u": X * 0.086, "w": FWD * 0.104, "col": GOLD},
		{"c": Vector3(0, foot, pz + toe), "u": X * 0.088, "w": FWD * 0.106, "col": GOLD_LOW},
		{"c": Vector3(0, foot, pz + toe), "u": X * 0.004, "w": FWD * 0.004, "col": GOLD_LOW},
	]
	s.loft(rings, 12)
	# The cannon's guard: a band of black plate between two gold rims.
	var y0 := (-0.7 if not hind else -0.77)
	rings = []
	for step: Array in [[0.0, 1.0, GOLD_HI], [-0.004, 1.34, GOLD_HI], [-0.028, 1.34, GOLD], [-0.032, 1.22, PLATE_TOP], [-0.1, 1.22, PLATE], [-0.104, 1.34, GOLD], [-0.128, 1.34, GOLD_HI], [-0.132, 1.0, GOLD_LOW]]:
		var y := y0 + float(step[0])
		var k := sample(keys, y)
		rings.append({"c": Vector3(0, y, float(k[1])), "u": X * float(k[2]) * float(step[1]), "w": FWD * float(k[3]) * float(step[1]), "col": step[2]})
	s.loft(rings, 12)
	# The knee / hock cap: a gold boss on its front.
	var joint := (-0.6 if not hind else -0.66)
	var jk := sample(keys, joint)
	s.blob(Vector3(0, joint, float(jk[1]) + (float(jk[3]) if not hind else -float(jk[3])) * 0.82), X * 0.05, Vector3.UP * 0.058, FWD * 0.026, GOLD_HI, GOLD_LOW, 8, 4)
	# A gold wing off the fetlock, sweeping back and up.
	var fet := sample(keys, bottom + 0.07)
	for n in 3:
		var from := Vector3(0, bottom + 0.1 - n * 0.035, float(fet[1]) - float(fet[3]) * 0.7)
		var path := []
		var radii := []
		var tones := []
		for i in 7:
			var h := float(i) / 6.0
			path.append(from + Vector3(0, (0.1 - n * 0.02) * h * h, -(0.16 - n * 0.035) * h))
			radii.append(Vector2(0.03 - n * 0.004, 0.014) * _taper(h, 0.6, 0.8))
			tones.append(GOLD.lerp(GOLD_HI, h))
		s.tube(path, radii, tones, 5, X)


## The fire a hoof trails: three tongues rising behind it (MountVisual flickers it).
static func _hoof_fire(s: Sculpt) -> void:
	for n in 3:
		var side := float(n) - 1.0
		var path := []
		var radii := []
		var tones := []
		var tall := 0.34 - absf(side) * 0.1
		for i in 9:
			var h := float(i) / 8.0
			path.append(Vector3(side * (0.05 + 0.02 * h), tall * h, -0.05 * h - 0.08 * h * h + sin(h * PI * 1.5 + side) * 0.012))
			radii.append(Vector2(0.055, 0.045) * _taper(h, 0.6, 0.85))
			tones.append(_blaze(0.1 + h * 0.9))
		s.tube(path, radii, tones, 6, X)


# ---------------------------------------------------------------------------
# Mane and tail (flame locks)
# ---------------------------------------------------------------------------

## A flame lock: from `root` along `dir`, bending by `fall` (per length squared) and
## waving sideways, `length` long, `size` its (height, thickness); its colours run the
## gold fire's from `heat` at the root to pale gold at the tip.
static func _lock(s: Sculpt, root: Vector3, dir: Vector3, fall: Vector3, length: float, size: Vector2, sway: float, phase: float, heat := 0.0) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in 14:
		var h := float(i) / 13.0
		path.append(root + dir * length * h + fall * length * h * h + X * sway * sin(h * PI * 1.25 + phase) * h)
		var swell := _taper(h, 0.4, 0.75)
		radii.append(Vector2(size.x * swell, size.y * swell))
		tones.append(_fire(heat + (1.0 - heat) * h))
	s.tube(path, radii, tones, 6, X, 0.2)


## The mane lock n's root on the neck (0 = by the withers).
static func mane_t(n: int) -> float:
	return lerpf(0.1, 0.99, float(n) / float(MANE_LOCKS - 1))


## The locks of mane group g (around MANE_AT[g]), in that pivot's space: a long lock
## falling down one side of the neck (the sides taking turns), a flame standing off the
## crest and streaming back, a short lock down the other side.
static func _mane(s: Sculpt, g: int) -> void:
	var pivot := crest(MANE_AT[g])
	for n in MANE_LOCKS:
		var t := mane_t(n)
		var near := 0
		for k in MANE_AT.size():
			if absf(MANE_AT[k] - t) < absf(MANE_AT[near] - t):
				near = k
		if near != g:
			continue
		var side := -1.0 if n % 2 == 0 else 1.0
		var up := neck_crest(t)
		var root := crest(t) - up * 0.06 - pivot
		var length := lerpf(0.74, 0.98, sin(PI * t)) * (0.92 + 0.08 * float(n % 3))
		_lock(s, root + X * side * 0.04, (up * 0.6 + X * side * 0.34 - FWD * 0.25 + Vector3.UP * 0.15).normalized(), Vector3(side * 0.04, -0.82, -0.3), length, Vector2(0.14, 0.05), 0.05 * side, float(n) * 1.3, 0.0)
		_lock(s, root, (up * 0.8 + Vector3.UP * 0.35 - FWD * 0.35).normalized(), Vector3(0, -0.28, -0.5), length * 0.66, Vector2(0.11, 0.045), 0.04 * side, float(n) * 2.1, 0.22)
		_lock(s, root - X * side * 0.04, (up * 0.5 - X * side * 0.36 - FWD * 0.3).normalized(), Vector3(-side * 0.04, -0.78, -0.25), length * 0.6, Vector2(0.1, 0.04), -0.04 * side, float(n) * 0.7, 0.08)


## The tail (in the dock's space): flame locks arching out and cascading to the hocks
## (thick enough to read from behind, where the game's camera mostly looks from).
static func _tail(s: Sculpt) -> void:
	for n in 7:
		var spread := (float(n) - 3.0) / 3.0
		var dir := (Vector3(spread * 0.17, 0.42 - absf(spread) * 0.1, -1.0)).normalized()
		var length := 1.3 - absf(spread) * 0.2 + (0.1 if n % 2 == 0 else 0.0)
		_lock(s, Vector3(spread * 0.04, 0.05, -0.16), dir, Vector3(spread * 0.05, -1.08, 0.28), length, Vector2(0.15 - absf(spread) * 0.03, 0.14 - absf(spread) * 0.03), 0.06 * (1.0 if n % 2 == 0 else -1.0), float(n) * 1.7, 0.0)
	for n in 4:
		var spread := (float(n) - 1.5) / 1.5
		var dir := (Vector3(spread * 0.1, 0.5, -1.0)).normalized()
		_lock(s, Vector3(spread * 0.02, 0.06, -0.15), dir, Vector3(spread * 0.04, -1.0, 0.24), 1.05, Vector2(0.1, 0.09), 0.05 * (1.0 if n % 2 == 0 else -1.0), float(n) * 2.3 + 1.0, 0.25)
