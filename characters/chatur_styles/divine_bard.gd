class_name ChaturDivineBard

const NAMES := ["พิณกินรีทิพย์", "พิณปทุมเทพ", "พิณดาราจตุรเทพ"]

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const KEY := Vector3(-0.62, 0.5, 0.6)

const ROSE := {"base": Color("ff6cc6"), "hi": Color("ffd9f3"), "deep": Color("d9278e")}

const ROSE_DEEP := {"base": Color("f2479f"), "hi": Color("ffb3e2"), "deep": Color("b8166f")}

const ROSE_AT := Vector2(0.0, -0.3)

const PINK := Color("ff6fc6")


static func build(b: Dictionary, p: Dictionary, kind: String, style: int) -> bool:
	if kind != "lute":
		return false
	match style:
		4: _kinnari(b, p)
		5: _lotus(b, p)
		6: _star(b, p)
		_: return false
	return true


static func _tone(e: Dictionary, n: Vector3) -> Color:
	var t := (n.normalized().dot(KEY.normalized()) - 0.45) / 0.45
	if t >= 0.0:
		return (e.base as Color).lerp(e.hi, clampf(t, 0.0, 1.0) * 0.85)
	return (e.base as Color).lerp(e.deep, clampf(-t, 0.0, 1.0))


static func _tri(b: Dictionary, e: Dictionary, a: Vector3, c: Vector3, d: Vector3, hint: Vector3) -> void:
	var n := (c - a).cross(d - a)
	if n.length_squared() < 1.0e-12:
		return
	if n.dot(hint) < 0.0:
		n = -n
	ChaturGearArt._rw_tri(b, true, _tone(e, n), a, c, d, hint)


static func _quad(b: Dictionary, e: Dictionary, a: Vector3, c: Vector3, d: Vector3, f: Vector3, hint: Vector3) -> void:
	var n := (c - a).cross(d - a)
	if n.length_squared() < 1.0e-12:
		n = (d - a).cross(f - a)
	if n.dot(hint) < 0.0:
		n = -n
	var tone := _tone(e, n)
	ChaturGearArt._rw_tri(b, true, tone, a, c, d, hint)
	ChaturGearArt._rw_tri(b, true, tone, a, d, f, hint)


static func _cplate(b: Dictionary, e: Dictionary, flat: Array, z: float, depth: float, k := 0.5) -> void:
	var pts: Array[Vector2] = []
	for i in range(0, flat.size() - 1, 2):
		pts.append(Vector2(float(flat[i]), float(flat[i + 1])))
	var n := pts.size()
	var mid := Vector2.ZERO
	for q in pts:
		mid += q
	mid /= float(n)
	var apex := Vector3(mid.x, mid.y, z + depth)
	for i in n:
		var j := (i + 1) % n
		var o0 := Vector3(pts[i].x, pts[i].y, z)
		var o1 := Vector3(pts[j].x, pts[j].y, z)
		if k <= 0.0:
			_tri(b, e, o0, o1, apex, Vector3.BACK)
			continue
		var q0 := mid + (pts[i] - mid) * k
		var q1 := mid + (pts[j] - mid) * k
		var i0 := Vector3(q0.x, q0.y, z + depth * 0.62)
		var i1 := Vector3(q1.x, q1.y, z + depth * 0.62)
		_quad(b, e, o0, o1, i1, i0, Vector3.BACK)
		_tri(b, e, i0, i1, apex, Vector3.BACK)


static func _cblade(b: Dictionary, e: Dictionary, flat: Array, depth := 0.45, z := 0.0) -> void:
	var pts: Array[Vector2] = []
	var half: Array[float] = []
	for i in range(0, flat.size() - 2, 3):
		pts.append(Vector2(float(flat[i]), float(flat[i + 1])))
		half.append(float(flat[i + 2]))
	var n := pts.size()
	var prof := [Vector2(-1, 0), Vector2(-0.42, 1), Vector2(0.42, 1), Vector2(1, 0), Vector2(0.42, -1), Vector2(-0.42, -1)]
	var rings: Array = []
	var centres: Array[Vector3] = []
	for i in n:
		var t := (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-t.y, t.x)
		var ring: Array[Vector3] = []
		for q: Vector2 in prof:
			var u := side * q.x * half[i]
			ring.append(Vector3(pts[i].x + u.x, pts[i].y + u.y, z + q.y * half[i] * depth))
		rings.append(ring)
		centres.append(Vector3(pts[i].x, pts[i].y, z))
	for i in n - 1:
		var r0: Array[Vector3] = rings[i]
		var r1: Array[Vector3] = rings[i + 1]
		var mid := (centres[i] + centres[i + 1]) * 0.5
		for j in 6:
			var j2 := (j + 1) % 6
			var hint := (r0[j] + r0[j2] + r1[j] + r1[j2]) * 0.25 - mid
			_quad(b, e, r0[j], r0[j2], r1[j2], r1[j], hint)


static func _cgem(b: Dictionary, e: Dictionary, at: Vector3, r: float, h: float, basis := Basis.IDENTITY, sides := 6, high := 0.64) -> void:
	var lo := at + basis * Vector3(0, -h * (1.0 - high), 0)
	var hi := at + basis * Vector3(0, h * high, 0)
	var centre := at + basis * Vector3(0, h * high * 0.12, 0)
	var g0: Array[Vector3] = []
	var g1: Array[Vector3] = []
	for k in sides:
		var a := TAU * (float(k) + 0.5) / float(sides)
		g0.append(at + basis * Vector3(cos(a) * r, 0, sin(a) * r))
		g1.append(at + basis * Vector3(cos(a) * r * 0.86, h * high * 0.3, sin(a) * r * 0.86))
	for k in sides:
		var k2 := (k + 1) % sides
		var hint := (g0[k] + g0[k2]) * 0.5 - centre
		_tri(b, e, lo, g0[k], g0[k2], hint)
		_quad(b, e, g0[k], g0[k2], g1[k2], g1[k], hint)
		_tri(b, e, g1[k], g1[k2], hi, (g1[k] + g1[k2] + hi) / 3.0 - centre)


static func _leaf(root: Vector2, angle: float, length: float, width: float, waist := 0.4, bend := 0.0, steps := 6) -> Array:
	var left := []
	var right := []
	for i in steps + 1:
		var t := float(i) / float(steps)
		var u := t / waist * 0.5 if t < waist else 0.5 + (t - waist) / (1.0 - waist) * 0.5
		var w := width * 0.5 * sin(PI * u)
		var x := -bend * t * t
		var y := length * t
		var l := Vector2(x - w, y).rotated(angle) + root
		var r := Vector2(x + w, y).rotated(angle) + root
		if i == 0 or i == steps:
			left.append_array([l.x, l.y])
			continue
		left.append_array([l.x, l.y])
		right = [r.x, r.y] + right
	return left + right


static func _star_flat(c: Vector2, up: float, down: float, side: float, waist: float) -> Array:
	return [c.x, c.y + up, c.x + waist, c.y + waist, c.x + side, c.y, c.x + waist, c.y - waist,
		c.x, c.y - down, c.x - waist, c.y - waist, c.x - side, c.y, c.x - waist, c.y + waist]


static func _turned(flat: Array, c: Vector2, angle: float) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		var q := (Vector2(float(flat[i]), float(flat[i + 1])) - c).rotated(angle) + c
		out.append_array([q.x, q.y])
	return out


static func _gilt(b: Dictionary, e: Dictionary, flat: Array, z: float, rim := 0.025, depth := 0.05) -> void:
	if rim > 0.0:
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(flat, rim), Vector3(0, 0, z), 0.04, 0.012, GOLD)
	_cplate(b, e, flat, z + 0.02, depth, 0.5)


static func _body(b: Dictionary, flat: Array, rim := 0.035, depth := 0.05) -> void:
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(flat, Vector2(0.9, 0.9), ROSE_AT), Vector3(0, 0, -0.06), 0.16, 0.035, PINK)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(flat, rim), Vector3(0, 0, 0.02), 0.06, 0.015, GOLD)
	_cplate(b, ROSE, flat, 0.05, depth, 0.55)


static func _neck(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_bar(b, [0.0, -0.1, 0.06, 0.0, 0.36, 0.052], p.dark, 0.8, (p.dark as Color).lightened(0.25))
	ChaturGearArt._p(b, MeshKit.box(), GOLD, Vector3(0, -0.07, 0.0), Vector3(0.17, 0.07, 0.12))
	ChaturGearArt._p(b, MeshKit.box(), GOLD, Vector3(0, 0.35, 0.0), Vector3(0.14, 0.04, 0.11))
	for y in [0.07, 0.15, 0.23, 0.3]:
		ChaturGearArt._p(b, MeshKit.box(), p.main, Vector3(0, y, 0.044), Vector3(0.1, 0.014, 0.01))


static func _rosette(b: Dictionary, p: Dictionary, z: float, r: float) -> void:
	var c := Vector3(ROSE_AT.x, ROSE_AT.y, z)
	ChaturGearArt._mw_star(b, c, r * 1.3, GOLD, false, 0.62, 0.03, 0.012, 0.24)
	_cplate(b, ROSE_DEEP, _star_flat(ROSE_AT, r, r, r * 0.62, r * 0.2), z + 0.015, 0.04, 0.0)
	ChaturGearArt._mw_star(b, c + Vector3(0, 0, 0.045), r * 0.55, (p.glow as Color).lerp(Color.WHITE, 0.6), true, 0.62, 0.02, 0.0, 0.22)


static func _strings(b: Dictionary, p: Dictionary, tail: float, z: float) -> void:
	ChaturGearArt._mw_slab(b, [-0.07, tail + 0.03, 0.07, tail + 0.03, 0.035, tail - 0.03, 0.0, tail - 0.08, -0.035, tail - 0.03], Vector3(0, 0, z), 0.04, 0.012, GOLD)
	for k in 4:
		var x := (float(k) - 1.5) * 0.016
		ChaturGearArt._l(b, [x * 0.8, 0.35, 0.054, x * 1.6, tail + 0.02, z + 0.025], 0.005, p.glow, true)


static func _pegs(b: Dictionary, y: float, x: float) -> void:
	for s in [-1.0, 1.0]:
		ChaturGearArt._p(b, MeshKit.sphere_low(), GOLD, Vector3(s * x, y, 0.0), Vector3(0.065, 0.065, 0.065))


static func _kinnari(b: Dictionary, p: Dictionary) -> void:
	var body := [0.0, -0.03, 0.15, -0.08, 0.26, -0.19, 0.29, -0.33, 0.25, -0.48, 0.15, -0.62, 0.0, -0.74, -0.15, -0.62, -0.25, -0.48, -0.29, -0.33, -0.26, -0.19, -0.15, -0.08]
	for s in [-1.0, 1.0]:
		for i in range(3, -1, -1):
			var root := Vector2(s * (0.24 - 0.01 * i), -0.2 - 0.05 * i)
			var leaf := _leaf(root, -s * (1.38 + 0.36 * i), [0.62, 0.58, 0.5, 0.4][i], [0.25, 0.24, 0.22, 0.2][i], 0.42, -s * 0.08, 5)
			_gilt(b, ROSE if i < 2 else ROSE_DEEP, leaf, -0.14 + 0.014 * (3 - i), 0.02 if i < 3 else 0.0)
		ChaturGearArt._rw_bar(b, [s * 0.18, -0.17, 0.035, s * 0.42, -0.14, 0.04, s * 0.64, -0.1, 0.03, s * 0.8, -0.07, 0.0], GOLD, 0.9, GOLD_DK)
	_body(b, body)
	_neck(b, p)
	for s in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, _leaf(Vector2(s * 0.08, 0.44), -s * 0.85, 0.2, 0.1, 0.4, -s * 0.04), Vector3(0, 0, -0.02), 0.04, 0.01, GOLD)
	_gilt(b, ROSE, [-0.08, 0.37, 0.08, 0.37, 0.11, 0.47, 0.08, 0.56, 0.0, 0.62, -0.08, 0.56, -0.11, 0.47], -0.03, 0.03, 0.04)
	_pegs(b, 0.44, 0.14)
	_cgem(b, ROSE, Vector3(0, 0.66, 0.0), 0.055, 0.18, Basis.IDENTITY, 4, 0.7)
	_rosette(b, p, 0.1, 0.11)
	_strings(b, p, -0.6, 0.1)


static func _lotus(b: Dictionary, p: Dictionary) -> void:
	var heart := _leaf(Vector2(0, -0.76), 0.0, 0.76, 0.56, 0.46)
	for s in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, _leaf(Vector2(s * 0.04, -0.72), -s * 2.25, 0.24, 0.13, 0.45), Vector3(0, 0, -0.1), 0.05, 0.015, GOLD)
		_gilt(b, ROSE, _leaf(Vector2(s * 0.08, -0.7), -s * 1.06, 0.8, 0.38, 0.5, s * 0.05), -0.1)
		_gilt(b, ROSE_DEEP, _leaf(Vector2(s * 0.05, -0.72), -s * 0.45, 0.7, 0.38, 0.5), -0.06)
	_body(b, heart)
	ChaturGearArt._mw_slab(b, [-0.1, -0.73, 0.1, -0.73, 0.06, -0.8, -0.06, -0.8], Vector3.ZERO, 0.14, 0.02, GOLD)
	_cgem(b, ROSE, Vector3(0, -0.83, 0.0), 0.045, 0.12, Basis(Vector3.RIGHT, PI), 4, 0.7)
	_neck(b, p)
	_prang(b, p, Vector3(0, 0.37, 0), 0.17, 0.32)
	_pegs(b, 0.43, 0.13)
	_rosette(b, p, 0.1, 0.11)
	_strings(b, p, -0.6, 0.1)


static func _star(b: Dictionary, p: Dictionary) -> void:
	var star := _star_flat(ROSE_AT, 0.3, 0.46, 0.68, 0.15)
	var cross := _turned(_star_flat(ROSE_AT, 0.4, 0.4, 0.4, 0.11), ROSE_AT, PI * 0.25)
	_gilt(b, ROSE_DEEP, cross, -0.1, 0.025, 0.06)
	ChaturGearArt._mw_slab(b, _star_flat(ROSE_AT, 0.22, 0.32, 0.4, 0.16), Vector3(0, 0, -0.06), 0.14, 0.03, PINK)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(star, 0.03), Vector3(0, 0, 0.02), 0.06, 0.015, GOLD)
	_cplate(b, ROSE, star, 0.05, 0.1, 0.0)
	ChaturGearArt._mw_band(b, Vector3(ROSE_AT.x, ROSE_AT.y, -0.12), 0.43, 0.38, 0.03, 0.0, (ROSE.base as Color).lerp(ROSE.hi, 0.6), true, Basis.IDENTITY, 14)
	_neck(b, p)
	_gilt(b, ROSE_DEEP, [-0.08, 0.37, 0.08, 0.37, 0.1, 0.46, 0.0, 0.52, -0.1, 0.46], -0.03, 0.03, 0.04)
	_pegs(b, 0.43, 0.13)
	_gilt(b, ROSE, _star_flat(Vector2(0, 0.6), 0.13, 0.1, 0.1, 0.035), -0.01, 0.02, 0.05)
	_rosette(b, p, 0.12, 0.1)
	_strings(b, p, -0.6, 0.11)


static func _prang(b: Dictionary, p: Dictionary, at: Vector3, w: float, h: float) -> void:
	var y := 0.0
	var widths := [1.0, 0.82, 0.64]
	for i in widths.size():
		var hh := h * (0.16 if i == 0 else 0.12)
		var ww: float = w * float(widths[i])
		ChaturGearArt._p(b, MeshKit.box(), GOLD if i % 2 == 0 else PINK, at + Vector3(0, y + hh * 0.5, 0), Vector3(ww, hh, ww), Vector3(0, 45, 0))
		y += hh
	ChaturGearArt._p(b, ChaturGearArt._pyr(), GOLD, at + Vector3(0, y + h * 0.15, 0), Vector3(w * 0.5, h * 0.3, w * 0.5), Vector3(0, 45, 0))
	_cgem(b, ROSE, at + Vector3(0, y + h * 0.36, 0), w * 0.22, h * 0.34, Basis.IDENTITY, 4, 0.7)
