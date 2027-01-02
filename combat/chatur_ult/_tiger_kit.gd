extends RefCounted
## The flame tiger of หมัดพันพยัคฆ์ (chatur_kalpa_tiger.gd), sculpted in code once and kept:
##   head   a broad skull with heavy brows, slanted lit eyes, a wide muzzle, a jaw that opens
##          on curved fangs, round ears, ink stripes laid on the skin, a ruff of flame and a
##          tail of long flames streaming behind it;
##   paw    a striped fist of a paw with four hooked claws and flames off its wrist: what
##          every punch throws, and what the boxer wears over its own fists.
## Both lie along +Z (the way they strike) and are painted by shaders/chatur_tiger.gdshader:
## one draw each, a whole flurry of paws in one MultiMesh. The flat marks (claw slashes,
## furrows, rings, cracks, embers) are quads of shaders/chatur_tiger_mark.gdshader.

const Clay := preload("res://combat/ascend_ult/_sky_dragon.gd").Clay
const SPIRIT := preload("res://shaders/chatur_tiger.gdshader")
const MARK := preload("res://shaders/chatur_tiger_mark.gdshader")
## The parts, as the shader knows them.
enum {BODY, FACE, FLAME, BONE, LIGHT, STRIPE}
enum {SLASH, FURROW, CRACK, RING, EMBER, INHALE, HALO}

static var _meshes := {}


static func warm(slicer: SceneTree = null) -> void:
	var fine := VfxBudget.quality() > 0
	head_mesh(fine)
	await FrameSlicer.pace(slicer)
	paw_mesh(fine)
	await FrameSlicer.pace(slicer)
	card_mesh()
	await FrameSlicer.pace(slicer)
	ember_mesh()
	await FrameSlicer.pace(slicer)


## A skin over cross-sections along Z, pushed about with soft dabs like clay.
class Hide:
	## [z, half width, top, bottom, the height of its widest line], in order of z.
	var rows: Array = []
	## [where, push, radius]
	var dabs: Array = []
	var square := 0.86

	func dab(at_x: float, at_y: float, at_z: float, push: Vector3, radius: float) -> void:
		for side: float in ([1.0, -1.0] if at_x != 0.0 else [1.0]):
			dabs.append([Vector3(at_x * side, at_y, at_z), Vector3(push.x * side, push.y, push.z), 1.0 / (radius * radius)])

	func row(z: float) -> Array:
		var last := rows.size() - 1
		var i := 0
		while i < last - 1 and z > float(rows[i + 1][0]):
			i += 1
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		var before: Array = rows[maxi(i - 1, 0)]
		var after: Array = rows[mini(i + 2, last)]
		var span := float(b[0]) - float(a[0])
		var t := clampf((z - float(a[0])) / span, 0.0, 1.0)
		var out := [z]
		for c in range(1, 5):
			var m0 := (float(b[c]) - float(before[c])) / (float(b[0]) - float(before[0])) * span
			var m1 := (float(after[c]) - float(a[c])) / (float(after[0]) - float(a[0])) * span
			var t2 := t * t
			var t3 := t2 * t
			out.append(float(a[c]) * (2.0 * t3 - 3.0 * t2 + 1.0) + m0 * (t3 - 2.0 * t2 + t) + float(b[c]) * (3.0 * t2 - 2.0 * t3) + m1 * (t3 - t2))
		return out

	func on(r: Array, turn: float) -> Vector3:
		var c := cos(turn)
		var s := sin(turn)
		var y := pow(absf(s), square)
		var p := Vector3(signf(c) * pow(absf(c), square) * float(r[1]), lerpf(float(r[4]), float(r[2]) if s > 0.0 else float(r[3]), y), float(r[0]))
		var q := p
		for d: Array in dabs:
			var near := p.distance_squared_to(d[0]) * float(d[2])
			if near < 5.0:
				q += (d[1] as Vector3) * exp(-near)
		return q

	func at(z: float, degrees: float) -> Vector3:
		return on(row(z), deg_to_rad(degrees))

	## The outward normal at a point, and the two slopes of the skin there: [point, normal, by z, by degree].
	func frame(z: float, degrees: float) -> Array:
		var p := at(z, degrees)
		var by_z := (at(z + 0.02, degrees) - at(z - 0.02, degrees)) / 0.04
		var by_a := (at(z, degrees + 1.5) - at(z, degrees - 1.5)) / 3.0
		var n := by_a.cross(by_z).normalized()
		if n.dot(p - Vector3(0, 0.05, p.z)) < 0.0:
			n = -n
		return [p, n, by_z, by_a]


## The skin itself on [param k]: rings at [param zs], painted by [param paint] (a point -> tone).
static func _wrap(k: Clay, skin: Hide, zs: Array, sides: int, paint: Callable, cap := true) -> void:
	var from := k.v.size()
	var rings := []
	var turns := PackedFloat32Array()
	for z: float in zs:
		var r := skin.row(z)
		var ring := PackedVector3Array()
		for j in sides:
			ring.append(skin.on(r, TAU * j / sides))
		ring.append(ring[0])
		rings.append(ring)
		turns.append(z)
	k.loft(rings, [Vector2.ONE], turns, cap)
	for i in range(from, k.v.size()):
		k.c[i].r = clampf(float(paint.call(k.v[i])), 0.0, 1.0)


## A stripe of ink laid on the skin through [param way] (Vector3: z, degrees, half width).
static func _stripe(k: Clay, skin: Hide, way: Array, mirror := true, steps := 7) -> void:
	for side: float in ([1.0, -1.0] if mirror else [1.0]):
		var last := way.size() - 1
		var prev := []
		for i in steps + 1:
			var p := float(i) / steps * last
			var j := mini(int(p), last - 1)
			var f := p - j
			var p0: Vector3 = way[maxi(j - 1, 0)]
			var p1: Vector3 = way[j]
			var p2: Vector3 = way[j + 1]
			var p3: Vector3 = way[mini(j + 2, last)]
			var here := 0.5 * ((2.0 * p1) + (p2 - p0) * f + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * f * f + (3.0 * p1 - p0 - 3.0 * p2 + p3) * f * f * f)
			var turn := here.y if side > 0.0 else 180.0 - here.y
			var fr := skin.frame(here.x, turn)
			var step := p2 - p1
			var along: Vector3 = (fr[2] as Vector3) * step.x + (fr[3] as Vector3) * step.y * side
			var across := along.cross(fr[1]).normalized()
			var lift: Vector3 = fr[0] + (fr[1] as Vector3) * 0.016
			var w := maxf(here.z, 0.0)
			var now := [k.pt(lift + across * w, fr[1], 0.5, Vector2(0.0, float(i) / steps)), k.pt(lift + (fr[1] as Vector3) * 0.014, fr[1], 0.5, Vector2(1.0, float(i) / steps)),
					k.pt(lift - across * w, fr[1], 0.5, Vector2(0.0, float(i) / steps))]
			if i > 0:
				for h in 2:
					k.tri(prev[h], prev[h + 1], now[h + 1])
					k.tri(prev[h], now[h + 1], now[h])
			prev = now


## An almond (an eye and its lids) at [param at]: [param along] to its outer corner.
static func _almond(k: Clay, at: Vector3, along: Vector3, up: Vector3, tone: float, bulge: float) -> void:
	var n := along.cross(up).normalized()
	if n.z < 0.0:
		n = -n
	var hub := k.pt(at + n * bulge, n, tone, Vector2(0.5, 0.5))
	var ring := []
	for i in 15:
		var a := TAU * i / 14.0
		var high := sin(a)
		ring.append(k.pt(at + along * cos(a) + up * high * pow(absf(high), 0.35), n, tone * 0.72, Vector2(0.5, 0.5)))
	for i in 14:
		k.tri(hub, ring[i], ring[i + 1])


static func head_mesh(fine := true) -> ArrayMesh:
	var key := "head_%s" % fine
	if _meshes.has(key):
		return _meshes[key]
	var k := Clay.new()
	k.dice.seed = 41
	var skin := Hide.new()
	skin.rows = [[-1.2, 0.34, 0.45, -0.3, 0.08], [-0.98, 0.68, 0.74, -0.52, 0.08], [-0.62, 0.94, 0.96, -0.7, 0.05], [-0.28, 1.04, 1.02, -0.7, 0.0], [0.04, 1.02, 0.95, -0.54, 0.0],
			[0.28, 0.87, 0.79, -0.37, 0.04], [0.48, 0.65, 0.58, -0.27, 0.06], [0.68, 0.49, 0.42, -0.22, 0.05], [0.9, 0.43, 0.34, -0.2, 0.0], [1.08, 0.37, 0.27, -0.18, -0.02], [1.2, 0.2, 0.14, -0.1, 0.0]]
	# Whisker pads, brows, eye sockets, cheekbones, the furrow of the brow, the nose's bridge.
	skin.dab(0.24, -0.05, 1.04, Vector3(0.1, -0.02, 0.1), 0.2)
	skin.dab(0.37, 0.64, 0.44, Vector3(0.03, 0.1, 0.16), 0.2)
	skin.dab(0.43, 0.36, 0.58, Vector3(-0.03, -0.01, -0.12), 0.16)
	skin.dab(0.78, 0.08, 0.32, Vector3(0.12, 0.0, 0.1), 0.27)
	skin.dab(0.48, 0.02, 0.76, Vector3(-0.07, 0.0, -0.02), 0.15)
	skin.dab(0.0, 0.74, 0.4, Vector3(0.0, -0.05, -0.05), 0.13)
	skin.dab(0.0, 0.4, 0.74, Vector3(0.0, 0.07, 0.03), 0.17)
	k.part = BODY
	k.opacity = 0.85
	var zs := [1.2, 1.17, 1.12, 1.06, 0.99, 0.92, 0.84, 0.76, 0.68, 0.6, 0.53, 0.46, 0.39, 0.32, 0.24, 0.15, 0.05, -0.07, -0.2, -0.35, -0.52, -0.7, -0.87, -1.0, -1.12, -1.2] if fine \
			else [1.2, 1.12, 1.0, 0.86, 0.72, 0.58, 0.46, 0.34, 0.2, 0.02, -0.2, -0.5, -0.8, -1.05, -1.2]
	_wrap(k, skin, zs, 34 if fine else 22, func(p: Vector3) -> float:
		var tone := 0.46 + 0.1 * smoothstep(0.2, 0.9, p.y) - 0.12 * smoothstep(-0.3, -1.0, p.z)
		var x := absf(p.x)
		# Pale over the eyes, on the muzzle and down the cheeks.
		tone += 0.6 * exp(-(pow((x - 0.4) / 0.2, 2.0) + pow((p.y - 0.62) / 0.12, 2.0) + pow((p.z - 0.5) / 0.25, 2.0)))
		tone = maxf(tone, 1.05 * smoothstep(0.78, 0.98, p.z + maxf(0.0, 0.14 - p.y) * 0.6) * smoothstep(0.34, 0.16, p.y))
		tone = maxf(tone, 0.95 * smoothstep(0.05, -0.2, p.y - 0.1 * x) * smoothstep(-0.55, 0.0, p.z))
		return tone)
	k.opacity = 1.0
	_head_marks(k, skin, fine)
	_face(k, skin, fine)
	_jaw(k, fine)
	_ears(k)
	# A tiger's muzzle: broad and short.
	for i in k.v.size():
		var p := k.v[i]
		if p.z > 0.4:
			var snout := smoothstep(0.4, 0.95, p.z)
			k.v[i] = Vector3(p.x * (1.0 + 0.2 * snout), p.y * (1.0 + 0.12 * snout), 0.4 + (p.z - 0.4) * 0.84)
	_ruff(k, fine)
	_meshes[key] = k.mesh()
	return _meshes[key]


## The stripes: a mark on the brow, bars over the crown, cheeks and temples, lined eyes.
static func _head_marks(k: Clay, skin: Hide, fine: bool) -> void:
	k.part = STRIPE
	_stripe(k, skin, [Vector3(0.5, 90, 0.0), Vector3(0.36, 90, 0.05), Vector3(0.16, 90, 0.045), Vector3(-0.1, 90, 0.0)], false)
	for i in 3:
		var z: float = [0.4, 0.24, 0.05][i]
		_stripe(k, skin, [Vector3(z, 87, 0.0), Vector3(z - 0.05, 77, 0.055 + 0.01 * i), Vector3(z - 0.02, 64, 0.05), Vector3(z + 0.07, 54 - 3 * i, 0.0)])
	for i in 4:
		var z: float = [-0.16, -0.4, -0.64, -0.88][i]
		_stripe(k, skin, [Vector3(z + 0.05, 86, 0.0), Vector3(z, 72, 0.075), Vector3(z + 0.03, 52, 0.06), Vector3(z + 0.1, 36, 0.0)])
	for i in 4:
		var z: float = [0.17, -0.05, -0.28, -0.52][i]
		_stripe(k, skin, [Vector3(z - 0.05, 32 - 2 * i, 0.0), Vector3(z + 0.0, 18 - 2 * i, 0.06), Vector3(z + 0.07, 0, 0.065), Vector3(z + 0.16, -22, 0.0)])
	# Lines from the eyes: down the nose, back to the temple.
	_stripe(k, skin, [Vector3(0.6, 52, 0.03), Vector3(0.7, 58, 0.035), Vector3(0.84, 60, 0.02), Vector3(0.96, 58, 0.0)])
	_stripe(k, skin, [Vector3(0.44, 30, 0.03), Vector3(0.32, 24, 0.05), Vector3(0.2, 26, 0.04), Vector3(0.06, 36, 0.0)])
	if fine:
		for i in 3:
			for j in 2:
				var z := 1.0 - 0.09 * i
				var a := 2.0 - 17.0 * j - 3.0 * i
				_stripe(k, skin, [Vector3(z + 0.025, a, 0.0), Vector3(z, a, 0.017), Vector3(z - 0.03, a, 0.0)], true, 2)


static func _face(k: Clay, skin: Hide, fine: bool) -> void:
	for side: float in [-1.0, 1.0]:
		var at := skin.at(0.6, 42.0) * Vector3(side, 1, 1)
		at += Vector3(side * 0.01, 0.0, 0.035)
		var out := Vector3(side * 0.86, 0.36, -0.42).normalized()
		var up := Vector3(-side * 0.3, 0.86, -0.3).normalized()
		k.part = STRIPE
		_almond(k, at, out * 0.27, up * 0.18, 0.4, 0.03)
		k.part = LIGHT
		_almond(k, at + Vector3(0, 0, 0.03), out * 0.215, up * 0.13, 1.0, 0.05)
		_almond(k, at + Vector3(0, 0, 0.055) - out * 0.02, out * 0.034, up * 0.12, 0.0, 0.05)
		# The brow: a heavy fold low over the eye, its hair a row of flames.
		k.part = FACE
		k.tube([Vector3(side * 0.1, 0.42, 0.86), Vector3(side * 0.26, 0.5, 0.79), Vector3(side * 0.47, 0.62, 0.62), Vector3(side * 0.7, 0.72, 0.36)], [0.02, 0.075, 0.085, 0.0], 7, 0.62)
		k.part = FLAME
		for i in 4:
			var u := float(i) / 3.0
			var root := Vector3(side * lerpf(0.24, 0.64, u), lerpf(0.5, 0.7, u), lerpf(0.8, 0.44, u))
			k.phase = u * 3.0
			k.blade([root, root + Vector3(side * 0.05, 0.14, -0.04), root + Vector3(side * (0.1 + 0.1 * u), 0.3 + 0.05 * u, -0.16)], Vector3(side * 0.3, 0.3, 1.0), 0.07, 0.03, 0.85, 0.02, 3)
		k.phase = 0.0
		# Nostril and lip: dark, with a line of light along the lip's edge.
		k.part = LIGHT
		k.ball(Vector3(side * 0.1, 0.12, 1.27), Vector3(0.045, 0.035, 0.05), 0.0, 6, 4)
		k.tube([Vector3(side * 0.02, -0.02, 1.27), Vector3(side * 0.12, -0.16, 1.25), Vector3(side * 0.34, -0.18, 1.1), Vector3(side * 0.47, -0.13, 0.85), Vector3(side * 0.62, -0.18, 0.5), Vector3(side * 0.78, -0.1, 0.25)], [0.012, 0.026, 0.028, 0.026, 0.026, 0.0], 5, 0.04)
		# Fangs and the teeth behind them.
		k.part = BONE
		k.tube([Vector3(side * 0.25, -0.1, 1.05), Vector3(side * 0.27, -0.36, 1.1), Vector3(side * 0.255, -0.6, 1.03)], [0.085, 0.06, 0.0], 7, 1.0)
		for i in 3:
			k.spike(Vector3(side * (0.35 + 0.05 * i), -0.15, 0.86 - 0.15 * i), Vector3(side * (0.35 + 0.05 * i), -0.32, 0.85 - 0.15 * i), 0.055, 4, 0.9)
		for i in 2:
			k.spike(Vector3(side * (0.05 + 0.08 * i), -0.13, 1.17 - 0.02 * i), Vector3(side * (0.05 + 0.08 * i), -0.23, 1.17 - 0.02 * i), 0.036, 4, 0.9)
		k.part = LIGHT
		for i in (4 if fine else 2):
			var u := float(i)
			k.phase = u + side
			k.tube([Vector3(side * 0.38, 0.0 - 0.06 * u, 1.05 - 0.03 * u), Vector3(side * (0.85 + 0.05 * u), 0.14 - 0.12 * u, 1.05), Vector3(side * (1.35 - 0.04 * u), 0.12 - 0.22 * u, 0.72)], [0.014, 0.012, 0.004], 3, 0.9, 0.05)
		k.phase = 0.0
	# The nose: a broad dark wedge with a lit upper edge.
	k.part = LIGHT
	k.ball(Vector3(0, 0.15, 1.23), Vector3(0.17, 0.095, 0.1), 0.17, 10, 6)
	k.tube([Vector3(-0.15, 0.2, 1.23), Vector3(0, 0.255, 1.24), Vector3(0.15, 0.2, 1.23)], [0.0, 0.02, 0.0], 5, 0.7)
	k.tube([Vector3(0, 0.08, 1.3), Vector3(0, -0.04, 1.29)], [0.016, 0.014], 4, 0.02)
	# The roof of the mouth, and the fire down its throat.
	k.face([Vector3(-0.3, -0.13, 1.06), Vector3(0.3, -0.13, 1.06), Vector3(0.6, -0.24, 0.3), Vector3(-0.6, -0.24, 0.3)], Vector3.DOWN, 0.2)
	k.ball(Vector3(0, -0.34, 0.12), Vector3(0.42, 0.26, 0.16), 0.75, 10, 6)


## The lower jaw on its hinge: chin, teeth, a tongue of fire, a beard of flames.
static func _jaw(k: Clay, fine: bool) -> void:
	k.jaw = 1.0
	k.part = FACE
	var rings := []
	var tones := []
	var turns := PackedFloat32Array()
	for r: Array in [[1.02, 0.12, -0.26, -0.34], [0.97, 0.24, -0.22, -0.42], [0.8, 0.33, -0.21, -0.47], [0.5, 0.45, -0.22, -0.52], [0.2, 0.64, -0.22, -0.62], [-0.1, 0.78, -0.24, -0.68]]:
		var mid := (float(r[2]) + float(r[3])) * 0.5
		var ring := PackedVector3Array()
		for j in 13:
			var a := TAU * j / 12.0
			ring.append(Vector3(cos(a) * float(r[1]), mid + sin(a) * (float(r[2]) - mid), float(r[0])))
		rings.append(ring)
		tones.append(Vector2(0.95, 0.35))
		turns.append(float(r[0]))
	k.loft(rings, tones, turns, true)
	k.part = LIGHT
	k.face([Vector3(-0.2, -0.205, 0.92), Vector3(0.2, -0.205, 0.92), Vector3(0.5, -0.21, 0.15), Vector3(-0.5, -0.21, 0.15)], Vector3.UP, 0.16)
	k.blade([Vector3(0, -0.22, 0.2), Vector3(0, -0.12, 0.5), Vector3(0, -0.13, 0.78), Vector3(0, -0.2, 0.98)], Vector3.UP, 0.17, 0.05, 0.42, 0.01, 5)
	k.tube([Vector3(-0.62, -0.2, 0.25), Vector3(-0.42, -0.2, 0.6), Vector3(-0.27, -0.2, 0.93), Vector3(0, -0.21, 1.02), Vector3(0.27, -0.2, 0.93), Vector3(0.42, -0.2, 0.6), Vector3(0.62, -0.2, 0.25)], [0.0, 0.024, 0.026, 0.024, 0.026, 0.024, 0.0], 5, 0.05)
	k.part = BONE
	for side: float in [-1.0, 1.0]:
		k.tube([Vector3(side * 0.21, -0.24, 0.92), Vector3(side * 0.225, -0.04, 0.98), Vector3(side * 0.21, 0.16, 0.93)], [0.07, 0.05, 0.0], 7, 1.0)
		for i in 3:
			k.spike(Vector3(side * (0.3 + 0.05 * i), -0.2, 0.74 - 0.15 * i), Vector3(side * (0.3 + 0.05 * i), -0.06, 0.74 - 0.15 * i), 0.05, 4, 0.9)
		k.spike(Vector3(side * 0.06, -0.2, 0.98), Vector3(side * 0.06, -0.11, 1.0), 0.034, 4, 0.9)
	k.part = FLAME
	for i in (7 if fine else 5):
		var x := (float(i) - (3.0 if fine else 2.0)) * (0.14 if fine else 0.2)
		k.phase = float(i) * 0.9
		k.blade([Vector3(x, -0.4, 0.8 - absf(x) * 0.5), Vector3(x * 1.3, -0.66, 0.72 - absf(x) * 0.6), Vector3(x * 1.5, -0.98 + absf(x) * 0.5, 0.45 - absf(x) * 0.5)], Vector3(0, 0.1, 1), 0.1, 0.04, 0.8, 0.05, 4)
	k.phase = 0.0
	k.jaw = 0.0


## Round ears, cupped forward: a dark hollow with pale tufts, a lit rim.
static func _ears(k: Clay) -> void:
	for side: float in [-1.0, 1.0]:
		var base := Vector3(side * 0.66, 0.82, -0.12)
		var up := Vector3(side * 0.42, 0.9, -0.12).normalized()
		var out := Vector3(side * 0.86, -0.4, -0.28).normalized()
		var fwd := out.cross(up).normalized()
		if fwd.z < 0.0:
			fwd = -fwd
		var rim := []
		for i in 11:
			var a := lerpf(-0.35, PI + 0.35, float(i) / 10.0)
			rim.append(base + up * (0.12 + 0.4 * sin(a)) + out * cos(a) * 0.33 + fwd * 0.05)
		var hollow := base + up * 0.2 - fwd * 0.12
		var back := base + up * 0.22 - fwd * 0.26
		k.part = STRIPE
		var a0 := k.pt(hollow, fwd, 0.4, Vector2(1.0, 0.5))
		k.part = FACE
		var b0 := k.pt(back, -fwd, 0.35, Vector2(0.5, 0.5))
		for i in 10:
			k.part = STRIPE
			k.tri(a0, k.pt(rim[i], fwd, 0.4, Vector2(0.3, 0.2)), k.pt(rim[i + 1], fwd, 0.4, Vector2(0.3, 0.2)))
			k.part = FACE
			var n0: Vector3 = ((rim[i] as Vector3) - back).normalized()
			var n1: Vector3 = ((rim[i + 1] as Vector3) - back).normalized()
			k.tri(b0, k.pt(rim[i], n0, 0.75, Vector2(0.5, 0.5)), k.pt(rim[i + 1], n1, 0.75, Vector2(0.5, 0.5)))
		k.part = LIGHT
		var thin := []
		for i in 11:
			thin.append(0.03 * sin(PI * (0.12 + 0.76 * float(i) / 10.0)))
		k.tube(rim, thin, 5, 0.72)
		k.part = FLAME
		for i in 3:
			var u := float(i) - 1.0
			k.phase = u
			k.blade([base + out * u * 0.12 + fwd * 0.03, base + up * 0.18 + out * u * 0.16 + fwd * 0.08, base + up * (0.4 - 0.08 * absf(u)) + out * u * 0.2 + fwd * 0.02], fwd, 0.06, 0.02, 0.95, 0.02, 3)
		k.phase = 0.0


## The ruff: flames lying back off the cheeks and the skull in three rows, and the long tail
## of fire the head leaves behind it.
static func _ruff(k: Clay, fine: bool) -> void:
	k.part = FLAME
	# [flames, root z, how far out, length, half width, tone]
	for row: Array in [[13, -0.62, 1.3, 1.65, 0.31, 0.05], [12, -0.32, 1.32, 1.15, 0.28, 0.36], [11, 0.0, 1.18, 0.7, 0.21, 0.74]]:
		var count := int(row[0]) if fine else int(row[0]) * 3 / 4
		for i in count:
			var a := lerpf(-1.12, PI + 1.12, float(i) / float(count - 1))
			var out := Vector3(cos(a), sin(a), 0.0)
			# Longest on the cheeks, short between the ears.
			var cheek := 0.62 + 0.5 * smoothstep(0.75, -0.2, sin(a))
			var long := float(row[3]) * cheek * k.dice.randf_range(0.82, 1.18)
			var far := float(row[2]) * k.dice.randf_range(0.92, 1.1)
			var z := float(row[1])
			var root := out * 0.84 + Vector3(0, 0.1, z)
			var swirl := Vector3(-out.y, out.x, 0.0) * k.dice.randf_range(0.04, 0.2) * (1.0 if cos(a) > 0.0 else -1.0)
			k.phase = k.dice.randf() * TAU
			k.blade([root, out * far + swirl * 0.4 + Vector3(0, 0.08, z - long * 0.2), out * (far + 0.2 * long) + swirl + Vector3(0, 0.05, z - long * 0.55), out * (far + 0.5 * long) - swirl * 0.8 + Vector3(0, 0.12, z - long)],
					(out + Vector3(0, 0, 0.55)).normalized(), float(row[4]), 0.06, float(row[5]), 0.1, 7 if fine else 3)
	var many := 17 if fine else 11
	for i in many:
		var a := float(i) * 2.39996
		var ring := i % 3
		var out := Vector3(cos(a), sin(a), 0.0)
		var long: float = [3.9, 3.0, 2.0][ring] * k.dice.randf_range(0.8, 1.15)
		var wide: float = [0.3, 0.6, 0.84][ring]
		var bend := Vector3(-out.y, out.x, 0.0) * k.dice.randf_range(-0.35, 0.35)
		k.phase = k.dice.randf() * TAU
		k.blade([out * wide * 0.8 + Vector3(0, 0.1, -0.7), out * wide * 1.2 + bend * 0.4 + Vector3(0, 0.12, -0.8 - long * 0.28), out * wide * 0.95 + bend + Vector3(0, 0.16, -0.8 - long * 0.62), out * wide * 0.5 - bend * 0.5 + Vector3(0, 0.3, -0.8 - long)],
				(out + Vector3(0, 0, 0.1)).normalized(), [0.32, 0.28, 0.23][ring], 0.08, [0.1, 0.4, 0.72][ring], 0.24, 6 if fine else 4)
	k.phase = 0.0


## A paw: knuckles at the origin, the wrist behind, claws ahead.
static func paw_mesh(fine := true) -> ArrayMesh:
	var key := "paw_%s" % fine
	if _meshes.has(key):
		return _meshes[key]
	var k := Clay.new()
	k.dice.seed = 9
	_paw(k, fine)
	_meshes[key] = k.mesh()
	return _meshes[key]


static func _paw(k: Clay, fine: bool) -> void:
	var skin := Hide.new()
	skin.rows = [[-1.05, 0.2, 0.18, -0.18, 0.0], [-0.8, 0.27, 0.25, -0.24, 0.0], [-0.5, 0.33, 0.31, -0.27, 0.0], [-0.2, 0.46, 0.38, -0.3, 0.0], [0.02, 0.5, 0.36, -0.29, 0.0], [0.16, 0.46, 0.27, -0.24, 0.0], [0.24, 0.3, 0.14, -0.14, 0.0]]
	k.part = BODY
	k.opacity = 0.88
	_wrap(k, skin, [0.24, 0.17, 0.05, -0.08, -0.22, -0.38, -0.56, -0.8, -1.05] if fine else [0.24, 0.08, -0.2, -0.6, -1.05], 14 if fine else 10, func(p: Vector3) -> float: return 0.5 + 0.35 * smoothstep(0.1, -0.25, p.y))
	k.opacity = 1.0
	k.part = STRIPE
	for i in 3:
		var z: float = [0.0, -0.24, -0.48][i]
		_stripe(k, skin, [Vector3(z + 0.05, 164, 0.0), Vector3(z - 0.04, 132, 0.045), Vector3(z + 0.05, 90, 0.055), Vector3(z - 0.04, 48, 0.045), Vector3(z + 0.05, 16, 0.0)], false, 8 if fine else 4)
	for i in 4:
		var x := (float(i) - 1.5) * 0.235
		var mid := 1.0 - 0.32 * absf(float(i) - 1.5) / 1.5
		var toe := Vector3(x, -0.02 + 0.06 * mid, 0.1 + 0.14 * mid)
		k.part = FACE
		k.ball(toe, Vector3(0.145, 0.19, 0.24), 0.8, 8 if fine else 6, 5 if fine else 4)
		k.part = BONE
		k.tube([toe + Vector3(0, 0.07, 0.14), toe + Vector3(x * 0.12, 0.1, 0.32), toe + Vector3(x * 0.18, 0.0, 0.52), toe + Vector3(x * 0.16, -0.18, 0.62)], [0.07, 0.062, 0.036, 0.0], 5, 1.0)
	k.part = FACE
	k.ball(Vector3(-0.42, -0.1, -0.14), Vector3(0.12, 0.11, 0.17), 0.65, 6, 4)
	k.part = BONE
	k.tube([Vector3(-0.46, -0.1, 0.0), Vector3(-0.47, -0.12, 0.16), Vector3(-0.4, -0.22, 0.27)], [0.055, 0.04, 0.0], 4, 1.0)
	k.part = FACE
	k.ball(Vector3(0, 0, -0.98), Vector3(0.21, 0.19, 0.16), 0.3, 8, 4)
	k.part = FLAME
	var many := 9 if fine else 7
	for i in many:
		var a := TAU * float(i) / many
		var out := Vector3(cos(a), sin(a), 0.0)
		var ring := i % 2
		var long: float = [1.25, 0.8][ring] * k.dice.randf_range(0.85, 1.15)
		k.phase = k.dice.randf() * TAU
		k.blade([out * 0.2 + Vector3(0, 0, -0.55), out * 0.4 + Vector3(0, 0.02, -0.85), out * 0.36 + Vector3(0, 0.06, -0.85 - long * 0.5), out * [0.2, 0.5][ring] + Vector3(0, 0.12, -0.85 - long)],
				(out + Vector3(0, 0, 0.2)).normalized(), 0.19, 0.06, [0.2, 0.62][ring], 0.08, 4 if fine else 3)
	k.phase = 0.0


## A quad from -1 to 1 facing +Z; its UV 0..1.
static func card_mesh() -> Mesh:
	if not _meshes.has("card"):
		var q := QuadMesh.new()
		q.size = Vector2(2, 2)
		_meshes["card"] = q
	return _meshes.card


const EMBERS := 26

## The embers of the last blow: quads told apart by UV2 (a seed, a size); the shader throws them.
static func ember_mesh() -> ArrayMesh:
	if _meshes.has("ember"):
		return _meshes.ember
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var ix := PackedInt32Array()
	for i in EMBERS:
		var seeded := Vector2(float(i) / EMBERS + dice.randf() * 0.02, dice.randf_range(0.5, 1.0))
		var from := v.size()
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			v.append(Vector3(c.x * 2.0 - 1.0, c.y * 2.0 - 1.0, 0.0))
			uv.append(c)
			uv2.append(seeded)
		ix.append_array([from, from + 1, from + 2, from, from + 2, from + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = ix
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_meshes["ember"] = out
	return out


static func spirit(fine := true) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = SPIRIT
	if not fine:
		mat.set_shader_parameter("glass", 0.0)
	return mat


static func mark(kind: int, life := 1.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = MARK
	mat.set_shader_parameter("kind", kind)
	mat.set_shader_parameter("life", life)
	return mat


## One drawn piece under [param parent] (a VfxBudget decoration), or null without room.
static func piece(parent: Node, geometry: Mesh, mat: ShaderMaterial, label: String, priority := 0) -> MeshInstance3D:
	if not is_instance_valid(parent) or not VfxBudget.can_decorate():
		return null
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = geometry
	mat.render_priority = priority
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 8.0
	parent.add_child(node)
	VfxBudget.track_decoration(node)
	return node


## [param many] copies in one draw, each hidden until its transform and INSTANCE_CUSTOM are set.
static func many_of(parent: Node, geometry: Mesh, mat: ShaderMaterial, many: int, around: Vector3, label: String, priority := 0) -> MultiMeshInstance3D:
	if not is_instance_valid(parent) or not VfxBudget.can_decorate():
		return null
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	# Without its own colours a MultiMesh in the Compatibility renderer spoils the mesh's.
	multi.use_colors = true
	multi.use_custom_data = true
	multi.mesh = geometry
	multi.instance_count = many
	for i in many:
		multi.set_instance_color(i, Color.WHITE)
		multi.set_instance_transform(i, Transform3D(Basis.IDENTITY, around))
		multi.set_instance_custom_data(i, Color(-100.0, 0.0, 0.1, 1.0))
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = multi
	mat.render_priority = priority
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(around - Vector3(20, 10, 20), Vector3(40, 30, 40))
	parent.add_child(node)
	VfxBudget.track_decoration(node)
	return node


const WINGS := &"tiger_wings"
const FIGHTS := &"tiger_fists"


## Open wings hide the boxer and its fists: they are folded from the wind-up to the last
## punch, then open again as they were.
static func fold_wings(visual: HeroVisual) -> void:
	if visual == null or not visual.has_wings() or visual.wing_mode == HeroVisual.WING_FOLD:
		return
	if not visual.has_meta(WINGS):
		visual.set_meta(WINGS, visual.wing_mode)
	visual.set_wing_mode(HeroVisual.WING_FOLD)


static func open_wings(visual: HeroVisual) -> void:
	if not is_instance_valid(visual) or not visual.has_meta(WINGS):
		return
	var mode := int(visual.get_meta(WINGS))
	visual.remove_meta(WINGS)
	if visual.wing_mode == HeroVisual.WING_FOLD and visual.is_inside_tree():
		visual.set_wing_mode(mode)


## The paws of flame over both fists of a hero's body, one draw. They follow the arms by
## themselves; [member form] (0..1) how much of them has gathered, [member burnt] how much
## has burnt away.
class Arms extends MultiMeshInstance3D:
	const SIZE := 0.68
	var visual_ref: WeakRef
	var form := 0.0
	var burnt := 0.0
	var size := SIZE
	var clock := 0.0
	var _mat: ShaderMaterial
	var _hands: Array = []

	func wear(visual: HeroVisual, geometry: Mesh, mat: ShaderMaterial) -> bool:
		if visual == null or visual._skeleton == null:
			return false
		for side: String in ["Left", "Right"]:
			var hand := visual._skeleton.find_bone(visual._bone("wrist.l" if side == "Left" else "wrist.r"))
			if hand < 0:
				return false
			_hands.append([hand, visual._skeleton.get_bone_parent(hand)])
		visual_ref = weakref(visual)
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = geometry
		multi.instance_count = 2
		for i in 2:
			multi.set_instance_color(i, Color.WHITE)
		multimesh = multi
		_mat = mat
		material_override = _mat
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		extra_cull_margin = 4.0
		return true

	func _process(delta: float) -> void:
		clock += delta
		follow()

	func follow() -> void:
		var visual := visual_ref.get_ref() as HeroVisual if visual_ref else null
		visible = is_instance_valid(visual) and visual.is_visible_in_tree() and form > 0.01 and burnt < 1.0
		if not visible:
			return
		var skel := visual._skeleton
		var frame := global_transform.affine_inverse() * skel.global_transform
		for i in 2:
			var fist := frame * skel.get_bone_global_pose(int(_hands[i][0]))
			var elbow := frame * skel.get_bone_global_pose(int(_hands[i][1])).origin
			var z := (fist.origin - elbow).normalized()
			var x := Vector3.UP.cross(z)
			x = x.normalized() if x.length_squared() > 0.001 else Vector3.RIGHT
			var s := size * lerpf(0.6, 1.0, form)
			multimesh.set_instance_transform(i, Transform3D(Basis(x * s, z.cross(x) * s, z * s), fist.origin + z * 0.12))
		_mat.set_shader_parameter("now", Vector4(clock, 0.0, form, burnt))


## The Arms of [param visual] under [param parent], or null.
static func arms(parent: Node, visual: HeroVisual, fine: bool) -> Arms:
	if visual == null or not VfxBudget.can_decorate():
		return null
	var node := Arms.new()
	node.name = "Arms"
	if not node.wear(visual, paw_mesh(fine), spirit(fine)):
		node.free()
		return null
	parent.add_child(node)
	VfxBudget.track_decoration(node)
	return node


## The boxer's own body through the flurry: the contact frame of its punch, that frame
## mirrored for the other arm, the guard and the arm drawn back, blended bone by bone while
## its AnimationPlayer waits. Let go of at once when anything else takes the body (a hit, a
## fall, another skill: HeroVisual.skill_generation).
class Fists:
	const PUNCH := "Unarmed_Melee_Attack_Punch_A"
	const GUARD := "Unarmed_Idle"
	const CONTACT := 0.42
	const DRAWN := 0.2
	var visual: HeroVisual
	var skel: Skeleton3D
	var poses := {}
	var bones: Array[int] = []
	var hips := -1
	var rest := Transform3D.IDENTITY
	var ticket := -1

	static func of(who: HeroVisual) -> Fists:
		if who == null or not who.chibi or who.anim_lod > 1 or who._skeleton == null or who.model == null or not who.has_clip(PUNCH) or not who.has_clip(GUARD):
			return null
		var out := Fists.new()
		out.visual = who
		out.skel = who._skeleton
		out._take()
		return out

	func _take() -> void:
		visual.hold_last_frame(GUARD)
		ticket = visual.skill_generation
		rest = visual.model.transform
		hips = skel.find_bone("Hips")
		poses["punch"] = _sample(PUNCH, CONTACT)
		poses["drawn"] = _sample(PUNCH, DRAWN)
		poses["cross"] = _mirrored(poses.punch)
		poses["guard"] = _sample(GUARD, 0.0)
		for b in skel.get_bone_count():
			var q: Quaternion = poses.guard[0][b]
			for key: String in ["punch", "drawn", "cross"]:
				if absf(q.dot(poses[key][0][b])) < 0.99995:
					bones.append(b)
					break
		visual.anim.pause()

	## [local rotation of every bone, where the hips are]
	func _sample(clip: String, at: float) -> Array:
		skel.reset_bone_poses()
		visual.anim.play(clip, 0.0)
		visual.anim.seek(at, true)
		visual.anim.pause()
		var turns: Array[Quaternion] = []
		for b in skel.get_bone_count():
			turns.append(skel.get_bone_pose_rotation(b))
		return [turns, skel.get_bone_pose_position(hips) if hips >= 0 else Vector3.ZERO]

	func _mirrored(pose: Array) -> Array:
		var count := skel.get_bone_count()
		var still: Array[Quaternion] = []
		var moved: Array[Quaternion] = []
		for b in count:
			var up := skel.get_bone_parent(b)
			var q: Quaternion = pose[0][b]
			moved.append(moved[up] * q if up >= 0 else q)
			still.append(skel.get_bone_global_rest(b).basis.orthonormalized().get_rotation_quaternion())
		var done: Array[Quaternion] = []
		var turns: Array[Quaternion] = []
		for b in count:
			var called := skel.get_bone_name(b)
			var twin := called
			if called.begins_with("Left"):
				twin = "Right" + called.substr(4)
			elif called.begins_with("Right"):
				twin = "Left" + called.substr(5)
			var o := skel.find_bone(twin)
			o = o if o >= 0 else b
			var d: Quaternion = moved[o] * still[o].inverse()
			var here := Quaternion(d.x, -d.y, -d.z, d.w) * still[b]
			done.append(here)
			var up := skel.get_bone_parent(b)
			turns.append((done[up].inverse() * here if up >= 0 else here).normalized())
		var at: Vector3 = pose[1]
		return [turns, Vector3(-at.x, at.y, at.z)]

	func holds() -> bool:
		return is_instance_valid(visual) and is_instance_valid(skel) and visual.skill_generation == ticket

	## From one key pose to another by [param w]; the whole body turned by [param twist],
	## bent by [param lean] (radians), sunk and moved ahead (metres).
	func pose(from: String, to: String, w: float, twist: float, lean: float, sink: float, ahead: float) -> void:
		if not holds():
			return
		var a: Array = poses[from]
		var b: Array = poses[to]
		for i in bones:
			skel.set_bone_pose_rotation(i, (a[0][i] as Quaternion).slerp(b[0][i], w))
		if hips >= 0:
			skel.set_bone_pose_position(hips, (a[1] as Vector3).lerp(b[1], w))
		# In the saddle only the arms fight.
		var feet := 0.0 if visual.seated else 1.0
		var t := rest
		t.basis = Basis(Vector3.UP, twist * feet) * Basis(Vector3.RIGHT, lean * feet) * rest.basis
		t.origin += Vector3(0, -sink, ahead) * feet
		visual.model.transform = t

	func let_go() -> void:
		if ticket < 0 or not is_instance_valid(visual) or not is_instance_valid(skel):
			ticket = -1
			return
		if is_instance_valid(visual.model):
			visual.model.transform = rest
		for i in bones:
			skel.set_bone_pose_rotation(i, poses.guard[0][i])
		if hips >= 0:
			skel.set_bone_pose_position(hips, poses.guard[1])
		if visual.skill_generation == ticket:
			visual.release()
		ticket = -1
