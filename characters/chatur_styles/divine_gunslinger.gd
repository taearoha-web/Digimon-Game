class_name ChaturDivineGunslinger

const NAMES := ["ปืนวัชระอินทร์", "ปืนสุริยจักร", "ปืนปีกครุฑ"]
const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const LIGHT := Vector3(-0.38, 0.55, 0.74)

const ROUND := Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0))

const SWEEP := 0.55

const WING := [0.0, 0.07, 0.07, 0.19, 0.17, 0.29, 0.33, 0.36, 0.25, 0.22, 0.34, 0.2, 0.22, 0.1, 0.29, 0.04, 0.14, -0.01, 0.0, -0.04]

const WING_VEINS := [[0.08, 0.13, 0.27, 0.32, 0.18, 0.2], [0.1, 0.06, 0.29, 0.18, 0.17, 0.1], [0.08, 0.0, 0.24, 0.05, 0.12, 0.03]]

const WING_SWEEP := 0.9

const WING_SIZE := 0.86


static func build(b: Dictionary, p: Dictionary, kind: String, style: int) -> bool:
	if kind != "pistol":
		return false
	match style:
		4: _vajra(b, p)
		5: _sun(b, p)
		6: _garuda(b, p)
		_: return false
	return true


static func _vajra(b: Dictionary, p: Dictionary) -> void:
	var mz := TwinPistols.MUZZLE
	var y := mz.y
	_frame(b, p, p.dark, (p.dark as Color).lightened(0.25), p.main, GOLD)
	ChaturGearArt._rw_bar(b, [-0.15, -0.26, 0.058, 0.0, -0.245, 0.058], GOLD, 1.3, GOLD_DK)
	ChaturGearArt._rw_bar(b, [-0.21, 0.21, 0.1, -0.02, 0.215, 0.13, 0.19, 0.215, 0.13], p.dark, 0.9, p.metal)
	ChaturGearArt._rw_bar(b, [-0.08, 0.06, 0.07, 0.2, 0.07, 0.07], p.main, 1.2, p.deep)
	for side in [-1.0, 1.0]:
		ChaturGearArt._rw_bar(b, [-0.19, 0.27, 0.02, 0.17, 0.27, 0.02], p.glow, 0.6, Color(0, 0, 0, 0), Transform3D(Basis.IDENTITY, Vector3(0, 0, side * 0.112)), true)
	for side in [-1.0, 1.0]:
		ChaturGearArt._rw_star(b, Vector3(0.0, 0.215, side * 0.122), 0.085, GOLD, false, 0.012)
		ChaturGearArt._rw_star(b, Vector3(0.0, 0.215, side * 0.132), 0.05, p.glow, true, 0.008)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.17, 8, 22.5), Vector3(0.21, y, 0), 0.07, 0.02, GOLD, false, ROUND)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.13, 8, 22.5), Vector3(0.255, y, 0), 0.05, 0.015, p.main, false, ROUND)
	_blade(b, p, [0.22, y, 0.07, 0.34, y, 0.105, 0.5, y, 0.085, mz.x + 0.08, y, 0.0], 1.0)
	for k in 4:
		var xf := Transform3D(Basis(Vector3.RIGHT, PI * 0.5 * k + PI * 0.25), Vector3(0, y, 0))
		ChaturGearArt._rw_bar(b, [0.22, 0.12, 0.036, 0.3, 0.215, 0.044, 0.4, 0.245, 0.044, 0.5, 0.2, 0.038, 0.58, 0.1, 0.028, mz.x + 0.05, 0.015, 0.014], GOLD, 1.0, GOLD_DK, xf)
	ChaturGearArt._rw_ring(b, Vector3(0.4, y, 0), 0.24, 0.02, 1.0, p.metal, p.metal, Basis(Vector3.UP, PI * 0.5), false, 16)
	_blade(b, p, [-0.17, 0.3, 0.0, -0.06, 0.37, 0.05, 0.02, 0.34, 0.04, 0.15, 0.45, 0.0], 0.6)
	ChaturGearArt._rw_bar(b, [-0.18, 0.23, 0.045, -0.25, 0.31, 0.028, -0.23, 0.36, 0.01], GOLD, 1.0, GOLD_DK)


static func _sun(b: Dictionary, p: Dictionary) -> void:
	var mz := TwinPistols.MUZZLE
	var y := mz.y
	_frame(b, p, p.deep, GOLD_DK, p.main, GOLD)
	ChaturGearArt._rw_bar(b, [-0.15, -0.26, 0.058, 0.0, -0.245, 0.058], GOLD, 1.3, GOLD_DK)
	ChaturGearArt._rw_bar(b, [-0.2, 0.21, 0.1, -0.02, 0.215, 0.13, 0.34, 0.215, 0.12, 0.42, 0.205, 0.1], p.main, 0.9, p.metal)
	for side in [-1.0, 1.0]:
		ChaturGearArt._rw_bar(b, [-0.06, 0.215, 0.026, 0.36, 0.215, 0.022], GOLD, 0.7, GOLD_DK, Transform3D(Basis.IDENTITY, Vector3(0, 0, side * 0.118)))
	ChaturGearArt._rw_bar(b, [-0.08, 0.06, 0.07, 0.4, 0.07, 0.065], p.dark, 1.2, (p.dark as Color).lightened(0.25))
	ChaturGearArt._rw_bar(b, [0.3, y, 0.075, mz.x - 0.03, y, 0.075], p.metal, 1.0, (p.metal as Color).darkened(0.1))
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0.07, 0.12, 0), Vector3(0.28, 0.17, 0.28), Vector3(0, 0, 90))
	for k in 6:
		var a := TAU * k / 6.0 + PI / 6.0
		ChaturGearArt._p(b, MeshKit.sphere_low(), p.hot, Vector3(0.07, 0.12 + cos(a) * 0.128, sin(a) * 0.128), Vector3(0.15, 0.055, 0.055), Vector3.ZERO, true)
	var c := Vector3(mz.x - 0.05, y, 0)
	for k in 8:
		var a := PI * 0.25 * k
		if k % 2 == 0:
			_ray(b, c, a, 0.13, 0.28, 0.08, GOLD, 0.06)
			_ray(b, c, a, 0.15, 0.25, 0.042, p.hot, 0.09, true)
		else:
			_ray(b, c, a, 0.13, 0.21, 0.055, GOLD, 0.05)
	ChaturGearArt._mw_band(b, c, 0.17, 0.115, 0.09, 0.018, GOLD, false, ROUND, 8)
	ChaturGearArt._mw_core(b, p, c + Vector3(0.02, 0, 0), 0.085, 0.1, ROUND, false, 8)
	ChaturGearArt._rw_plate(b, [-0.16, 0.32, 0.3, 0.32, 0.18, 0.37, 0.24, 0.42, 0.02, 0.46, 0.06, 0.4, -0.12, 0.38], Vector3.ZERO, 0.026, p.main, GOLD, 0.016)
	ChaturGearArt._rw_bar(b, [-0.18, 0.23, 0.045, -0.25, 0.31, 0.028, -0.23, 0.36, 0.01], GOLD, 1.0, GOLD_DK)


static func _garuda(b: Dictionary, p: Dictionary) -> void:
	var mz := TwinPistols.MUZZLE
	var y := mz.y
	_frame(b, p, p.dark, (p.dark as Color).lightened(0.25), p.main, GOLD)
	ChaturGearArt._rw_bar(b, [-0.15, -0.26, 0.058, 0.0, -0.245, 0.058], GOLD, 1.3, GOLD_DK)
	ChaturGearArt._rw_bar(b, [-0.2, 0.21, 0.1, -0.02, 0.215, 0.13, 0.44, 0.215, 0.12, 0.5, 0.205, 0.11], p.main, 0.9, p.metal)
	ChaturGearArt._rw_bar(b, [-0.08, 0.06, 0.07, 0.5, 0.07, 0.065], p.dark, 1.2, (p.dark as Color).lightened(0.25))
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0.07, 0.13, 0), Vector3(0.27, 0.25, 0.27), Vector3(90, 0, 0))
	for side in [-1.0, 1.0]:
		_gem(b, p, Vector3(0.07, 0.13, side * 0.125), 0.1, 0.12, Basis(Vector3.RIGHT, side * PI * 0.5), Color(0, 0, 0, 0), 6, 0.5)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.15, 8, 22.5), Vector3(mz.x - 0.07, y + 0.02, 0), 0.1, 0.022, GOLD, false, ROUND)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.glow, Vector3(mz.x - 0.01, y, 0), Vector3(0.13, 0.03, 0.13), Vector3(0, 0, 90), true)
	ChaturGearArt._rw_ring(b, Vector3(mz.x - 0.005, y, 0), 0.08, 0.026, 1.0, p.hot, p.hot, Basis(Vector3.UP, PI * 0.5), true, 10)
	for side in [-1.0, 1.0]:
		var out := Vector3(-sin(WING_SWEEP), 0, side * cos(WING_SWEEP))
		_wing(b, p, Vector3(0.22, 0.24, side * 0.1), Basis(out, Vector3.UP, out.cross(Vector3.UP)))
	ChaturGearArt._rw_plate(b, [-0.16, 0.32, 0.12, 0.32, 0.02, 0.38, -0.08, 0.44, -0.12, 0.38], Vector3.ZERO, 0.024, p.main, GOLD, 0.016)
	ChaturGearArt._rw_bar(b, [-0.18, 0.23, 0.045, -0.25, 0.31, 0.028, -0.23, 0.36, 0.01], GOLD, 1.0, GOLD_DK)


static func _frame(b: Dictionary, p: Dictionary, body: Color, rim: Color, plate: Color, trim: Color) -> void:
	ChaturGearArt._rw_bar(b, [-0.03, 0.1, 0.078, -0.05, -0.1, 0.074, -0.085, -0.22, 0.07], body, 0.9, rim)
	for side in [-1.0, 1.0]:
		ChaturGearArt._rw_plate(b, [-0.015, 0.05, -0.08, -0.19, -0.11, -0.16, -0.055, 0.04], Vector3(0, 0, side * 0.066), 0.014, plate, trim, 0.012)
	ChaturGearArt._rw_bar(b, [0.04, 0.04, 0.022, 0.11, -0.05, 0.025, 0.21, -0.04, 0.022, 0.24, 0.04, 0.02], trim, 1.4)


static func _ray(b: Dictionary, c: Vector3, angle: float, r0: float, r1: float, w: float, color: Color, thick: float, glow := false) -> void:
	var d := Vector2(-sin(angle), cos(angle))
	var n := Vector2(d.y, -d.x)
	var pts := [d * r0 - n * w * 0.5, d * (r0 + (r1 - r0) * 0.32) - n * w, d * r1, d * (r0 + (r1 - r0) * 0.32) + n * w, d * r0 + n * w * 0.5]
	var flat := []
	for q: Vector2 in pts:
		flat.append_array([q.x, q.y])
	var sweep := Basis(Vector3(n.x, n.y, 0), -SWEEP)
	var root := Vector3(d.x, d.y, 0) * r0
	ChaturGearArt._mw_slab(b, flat, c + ROUND * (root - sweep * root), thick, 0.0 if glow else 0.014, color, glow, ROUND * sweep)


static func _wing(b: Dictionary, p: Dictionary, root: Vector3, wing: Basis) -> void:
	var k := Vector2(WING_SIZE, WING_SIZE)
	var face := ChaturGearArt._mw_scale(WING, k)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(face, 0.024), root, 0.05, 0.016, GOLD, false, wing)
	ChaturGearArt._mw_slab(b, face, root, 0.07, 0.012, p.metal, false, wing)
	for vein in WING_VEINS:
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(vein, k), root, 0.09, 0.0, p.hot, true, wing)


static func _lit(p: Dictionary, base: Color, nrm: Vector3) -> Color:
	var t := nrm.normalized().dot(LIGHT.normalized())
	if t >= 0.0:
		return base.lerp(p.glow, minf(1.0, t * t * 0.95))
	return base.darkened(minf(0.5, -t * 0.5))


static func _quad_normal(a: Vector3, c: Vector3, d: Vector3, e: Vector3, hint: Vector3) -> Vector3:
	var n := (c - a).cross(d - a) + (d - a).cross(e - a)
	if n.length_squared() < 1.0e-12:
		return hint
	return n if n.dot(hint) >= 0.0 else -n


static func _blade(b: Dictionary, p: Dictionary, flat: Array, depth := 0.45, xf := Transform3D.IDENTITY, base := Color(0, 0, 0, 0)) -> void:
	var col: Color = base if base.a > 0.0 else p.hot
	var pts: Array[Vector2] = []
	var half: Array[float] = []
	for i in range(0, flat.size() - 2, 3):
		pts.append(Vector2(float(flat[i]), float(flat[i + 1])))
		half.append(float(flat[i + 2]))
	var n := pts.size()
	if n < 2:
		return
	var prof := [Vector2(-1, 0), Vector2(-0.42, 1), Vector2(0.42, 1), Vector2(1, 0), Vector2(0.42, -1), Vector2(-0.42, -1)]
	var rings: Array = []
	var centres: Array[Vector3] = []
	for i in n:
		var t := (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-t.y, t.x)
		var ring: Array[Vector3] = []
		for q: Vector2 in prof:
			var u := side * q.x * half[i]
			ring.append(xf * Vector3(pts[i].x + u.x, pts[i].y + u.y, q.y * half[i] * depth))
		rings.append(ring)
		centres.append(xf * Vector3(pts[i].x, pts[i].y, 0))
	for i in n - 1:
		var r0: Array[Vector3] = rings[i]
		var r1: Array[Vector3] = rings[i + 1]
		var mid := (centres[i] + centres[i + 1]) * 0.5
		var sparkle := 0.07 if i % 2 == 0 else 0.0
		for j in 6:
			var j2 := (j + 1) % 6
			var hint := (r0[j] + r0[j2] + r1[j] + r1[j2]) * 0.25 - mid
			var face := _quad_normal(r0[j], r0[j2], r1[j2], r1[j], hint)
			ChaturGearArt._rw_quad(b, true, _lit(p, col, face).lightened(sparkle), r0[j], r0[j2], r1[j2], r1[j], hint)
	for end in [0, n - 1]:
		if half[end] > 0.001:
			var ring: Array[Vector3] = rings[end]
			var out := centres[end] - centres[1 if end == 0 else n - 2]
			for j in 6:
				ChaturGearArt._rw_tri(b, true, _lit(p, col, out), centres[end], ring[j], ring[(j + 1) % 6], out)


static func _gem(b: Dictionary, p: Dictionary, at: Vector3, r: float, h: float, basis := Basis.IDENTITY, base := Color(0, 0, 0, 0), sides := 6, high := 0.64) -> void:
	var col: Color = base if base.a > 0.0 else p.hot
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
		var down := _quad_normal(lo, g0[k2], g0[k], lo, hint)
		ChaturGearArt._rw_tri(b, true, _lit(p, col, down).darkened(0.06), lo, g0[k], g0[k2], hint)
		var belt := _quad_normal(g0[k], g0[k2], g1[k2], g1[k], hint)
		ChaturGearArt._rw_quad(b, true, _lit(p, col, belt).lightened(0.05), g0[k], g0[k2], g1[k2], g1[k], hint)
		var hint_up := (g1[k] + g1[k2] + hi) / 3.0 - centre
		var up := _quad_normal(g1[k], g1[k2], hi, hi, hint_up)
		ChaturGearArt._rw_tri(b, true, _lit(p, col, up), g1[k], g1[k2], hi, hint_up)
