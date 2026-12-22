class_name ChaturElementRanged

const LIGHT := Vector3(-0.38, 0.55, 0.74)


static func build(b: Dictionary, p: Dictionary, kind: String, cls: String) -> bool:
	match kind:
		"bow": _bow(b, p)
		"staff": _staff(b, p)
		"wand": _wand(b, p)
		"lantern": _lantern(b, p)
		"lute": _lute(b, p)
		"pistol": _pistol(b, p)
		"crescent": _crescent(b, p)
		_: return false
	return true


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


static func _blade(b: Dictionary, p: Dictionary, flat: Array, depth := 0.45, xf := Transform3D.IDENTITY, base := Color(0, 0, 0, 0), glow := true) -> void:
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
			ChaturGearArt._rw_quad(b, glow, _lit(p, col, face).lightened(sparkle), r0[j], r0[j2], r1[j2], r1[j], hint)
	for end in [0, n - 1]:
		if half[end] > 0.001:
			var ring: Array[Vector3] = rings[end]
			var out := centres[end] - centres[1 if end == 0 else n - 2]
			for j in 6:
				ChaturGearArt._rw_tri(b, glow, _lit(p, col, out), centres[end], ring[j], ring[(j + 1) % 6], out)


static func _gem(b: Dictionary, p: Dictionary, at: Vector3, r: float, h: float, basis := Basis.IDENTITY, base := Color(0, 0, 0, 0), sides := 6, high := 0.64, glow := true) -> void:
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
		ChaturGearArt._rw_tri(b, glow, _lit(p, col, down).darkened(0.06), lo, g0[k], g0[k2], hint)
		var belt := _quad_normal(g0[k], g0[k2], g1[k2], g1[k], hint)
		ChaturGearArt._rw_quad(b, glow, _lit(p, col, belt).lightened(0.05), g0[k], g0[k2], g1[k2], g1[k], hint)
		var hint_up := (g1[k] + g1[k2] + hi) / 3.0 - centre
		var up := _quad_normal(g1[k], g1[k2], hi, hi, hint_up)
		ChaturGearArt._rw_tri(b, glow, _lit(p, col, up), g1[k], g1[k2], hi, hint_up)


static func _halo(b: Dictionary, p: Dictionary, c: Vector3, r: float, half: float, basis := Basis.IDENTITY, arcs := 3, gap := 34.0, start := 90.0, steps := 6) -> void:
	var col: Color = (p.hot as Color).lerp(p.glow, 0.55)
	for k in arcs:
		var a0 := start + 360.0 * k / arcs + gap * 0.5
		var a1 := start + 360.0 * (k + 1) / arcs - gap * 0.5
		var flat := []
		for i in steps + 1:
			var t := float(i) / float(steps)
			var a := deg_to_rad(lerpf(a0, a1, t))
			flat.append_array([cos(a) * r, sin(a) * r, half * minf(1.0, sin(t * PI) * 1.8)])
		_blade(b, p, flat, 0.8, Transform3D(basis, c), col)


static func _shard(b: Dictionary, p: Dictionary, at: Vector3, r: float, h: float, angle: float, base := Color(0, 0, 0, 0)) -> void:
	_gem(b, p, at, r, h, Basis(Vector3.BACK, deg_to_rad(angle)) * Basis(Vector3.UP, PI * 0.25), base, 4, 0.6)


static func _iron(b: Dictionary, p: Dictionary, flat: Array, depth := 1.0, xf := Transform3D.IDENTITY) -> void:
	ChaturGearArt._rw_bar(b, flat, p.dark, depth, p.metal, xf)


static func _bow(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_bar(b, [0.0, -0.8, 0.075, 0.0, -0.3, 0.1, 0.0, 0.3, 0.1, 0.0, 0.8, 0.075], p.dark, 1.0, p.dark.lightened(0.3))
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3.ZERO, Vector3(0.22, 0.34, 0.22))
	for y in [-0.24, 0.24]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.metal, Vector3(0, y, 0), Vector3(0.26, 0.08, 0.26))
	var core := Vector3(-0.26, 0, 0)
	_gem(b, p, core, 0.18, 0.74, Basis.IDENTITY, Color(0, 0, 0, 0), 6, 0.55)
	_halo(b, p, core, 0.38, 0.075)
	for s in [-1.0, 1.0]:
		var spine := [-0.02, 0.7, 0.07, -0.15, 0.95, 0.075, -0.25, 1.2, 0.07, -0.26, 1.45, 0.06, -0.17, 1.67, 0.052, -0.02, 1.83, 0.045, 0.14, 1.92, 0.038]
		var blade := [-0.04, 0.62, 0.0, -0.24, 0.86, 0.15, -0.4, 1.14, 0.18, -0.43, 1.44, 0.15, -0.33, 1.68, 0.09, -0.17, 1.86, 0.0]
		var barb := [-0.06, 0.68, 0.0, -0.3, 0.62, 0.075, -0.64, 0.5, 0.0]
		for arr in [spine, blade, barb]:
			for i in range(1, arr.size(), 3):
				arr[i] = float(arr[i]) * s
		_blade(b, p, blade, 0.42, Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.01)))
		_blade(b, p, barb, 0.7, Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.02)))
		_iron(b, p, spine, 1.0)
		_blade(b, p, [0.1, s * 1.9, 0.045, 0.24, s * 1.97, 0.04, 0.36, s * 1.96, 0.0], 0.8)
	ChaturGearArt._l(b, [0.3, -1.93, 0, 0.24, 0, 0, 0.3, 1.93, 0], 0.024, p.glow, true)


static func _staff(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.96, 1.42, 0.12, [-0.5, 0.36, 0.9])
	ChaturGearArt._p(b, MeshKit.cylinder(), p.metal, Vector3(0, 1.46, 0), Vector3(0.34, 0.08, 0.34))
	ChaturGearArt._p(b, MeshKit.cone(), p.dark, Vector3(0, 1.6, 0), Vector3(0.58, 0.22, 0.58), Vector3(180, 0, 0))
	ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, 1.7, 0), Vector3(0.5, 0.05, 0.5))
	for yaw in [0.0, PI, PI * 0.5]:
		_iron(b, p, [0.12, 1.66, 0.075, 0.3, 1.86, 0.085, 0.4, 2.14, 0.08, 0.36, 2.44, 0.065, 0.24, 2.66, 0.035], 0.9, Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO))
	var heart := Vector3(0, 2.22, 0)
	_gem(b, p, heart, 0.27, 1.36, Basis.IDENTITY, Color(0, 0, 0, 0), 6, 0.6)
	_halo(b, p, heart + Vector3(0, -0.04, 0), 0.5, 0.055, Basis(Vector3.RIGHT, deg_to_rad(74.0)))
	for s in [-1.0, 1.0]:
		_shard(b, p, Vector3(s * 0.58, 2.6, 0.0), 0.085, 0.42, -s * 16.0)
	_shard(b, p, Vector3(0, 3.2, 0), 0.07, 0.3, 0.0)


static func _wand(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.34, 0.72, 0.1, [0.5])
	ChaturGearArt._p(b, MeshKit.cone(), p.dark, Vector3(0, 0.8, 0), Vector3(0.42, 0.18, 0.42), Vector3(180, 0, 0))
	ChaturGearArt._p(b, MeshKit.cylinder(), p.metal, Vector3(0, 0.75, 0), Vector3(0.28, 0.06, 0.28))
	var top := Vector3(0, 1.18, 0)
	ChaturGearArt._rw_ring(b, top, 0.3, 0.055, 1.1, p.dark, p.metal, Basis.IDENTITY, false, 12)
	_blade(b, p, [0, 1.3, 0.12, 0, 1.62, 0.115, 0, 2.02, 0.0], 0.6)
	_blade(b, p, [0, 1.06, 0.1, 0, 0.86, 0.0], 0.6)
	for s in [-1.0, 1.0]:
		_blade(b, p, [s * 0.1, 1.18, 0.11, s * 0.36, 1.18, 0.1, s * 0.62, 1.18, 0.0], 0.6)
		for v in [-1.0, 1.0]:
			var d := Vector2(s, v).normalized()
			_shard(b, p, top + Vector3(d.x, d.y, 0) * 0.46, 0.06, 0.26, rad_to_deg(atan2(-d.x, d.y)))
	_gem(b, p, top + Vector3(0, 0, 0.02), 0.17, 0.26, Basis(Vector3.RIGHT, PI * 0.5), (p.hot as Color).lerp(p.glow, 0.3), 8, 0.5)
	_halo(b, p, top, 0.6, 0.04, Basis(Vector3.RIGHT, deg_to_rad(72.0)))


static func _lantern(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.92, 1.14, 0.11, [-0.48, 0.34, 0.76])
	ChaturGearArt._p(b, MeshKit.cone(), p.dark, Vector3(0, 1.2, 0), Vector3(0.46, 0.16, 0.46), Vector3(180, 0, 0))
	var m := Vector3(0, 1.66, 0)
	var flat := Basis(Vector3.RIGHT, PI * 0.5)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.34, 6, 30.0), m + Vector3(0, -0.36, 0), 0.08, 0.025, p.dark, false, flat)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.38, 6, 30.0), m + Vector3(0, 0.37, 0), 0.07, 0.025, p.metal, false, flat)
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.dark, m + Vector3(0, 0.52, 0), Vector3(0.66, 0.24, 0.66), Vector3(0, 45, 0))
	for k in 4:
		var xf := Transform3D(Basis(Vector3.UP, PI * 0.25 + PI * 0.5 * k), Vector3.ZERO)
		_iron(b, p, [0.24, m.y - 0.34, 0.045, 0.36, m.y - 0.1, 0.055, 0.36, m.y + 0.12, 0.055, 0.26, m.y + 0.36, 0.045], 1.0, xf)
	_gem(b, p, m, 0.2, 0.68, Basis.IDENTITY, Color(0, 0, 0, 0), 6, 0.6)
	for s in [-1.0, 1.0]:
		_blade(b, p, [s * 0.24, m.y - 0.38, 0.0, s * 0.5, m.y - 0.22, 0.11, s * 0.66, m.y + 0.1, 0.13, s * 0.62, m.y + 0.46, 0.09, s * 0.42, m.y + 0.76, 0.0], 0.45, Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.14)))
	_halo(b, p, m, 0.52, 0.05, Basis(Vector3.RIGHT, deg_to_rad(76.0)), 3, 34.0, 90.0, 5)
	_shard(b, p, m + Vector3(0, 0.88, 0), 0.085, 0.36, 0.0)


static func _lute(b: Dictionary, p: Dictionary) -> void:
	var face := 0.045
	var rose := Vector3(0, -0.3, face)
	var body := [0.0, -0.05, 0.15, -0.08, 0.26, -0.17, 0.31, -0.3, 0.29, -0.46, 0.21, -0.6, 0.0, -0.7, -0.21, -0.6, -0.29, -0.46, -0.31, -0.3, -0.26, -0.17, -0.15, -0.08]
	for s in [-1.0, 1.0]:
		_blade(b, p, [s * 0.2, -0.2, 0.0, s * 0.38, -0.08, 0.1, s * 0.56, 0.1, 0.09, s * 0.66, 0.32, 0.0], 0.45, Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.06)))
		_blade(b, p, [s * 0.24, -0.38, 0.0, s * 0.46, -0.36, 0.08, s * 0.7, -0.24, 0.0], 0.45, Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.08)), p.deep.lerp(p.hot, 0.5))
	ChaturGearArt._p(b, MeshKit.hemisphere(), p.dark, Vector3(0, -0.38, -0.02), Vector3(0.6, 0.66, 0.66), Vector3(-90, 0, 0))
	_blade(b, p, [0.0, -0.04, 0.12, 0.0, -0.13, 0.24, 0.0, -0.28, 0.3, 0.0, -0.45, 0.28, 0.0, -0.6, 0.18, 0.0, -0.7, 0.0], 0.16)
	var rim: Array = []
	for i in range(0, body.size(), 2):
		rim.append_array([body[i], body[i + 1], 0.035])
	rim.append_array([body[0], body[1], 0.035])
	ChaturGearArt._rw_bar(b, rim, p.dark, 1.6, p.metal)
	ChaturGearArt._rw_bar(b, [0.0, -0.1, 0.06, 0.0, 0.36, 0.052], p.dark, 0.8, p.dark.lightened(0.22))
	ChaturGearArt._p(b, MeshKit.box(), p.metal, Vector3(0, -0.07, 0.0), Vector3(0.17, 0.07, 0.12))
	ChaturGearArt._p(b, MeshKit.box(), p.metal, Vector3(0, 0.35, 0.0), Vector3(0.14, 0.04, 0.11))
	for y in [0.07, 0.15, 0.23, 0.3]:
		ChaturGearArt._p(b, MeshKit.box(), p.metal, Vector3(0, y, 0.044), Vector3(0.1, 0.01, 0.008))
	ChaturGearArt._rw_plate(b, [-0.09, 0.36, 0.09, 0.36, 0.13, 0.5, 0.08, 0.6, -0.08, 0.6, -0.13, 0.5], Vector3.ZERO, 0.045, p.deep, p.metal, 0.03)
	for s in [-1.0, 1.0]:
		ChaturGearArt._p(b, MeshKit.sphere_low(), p.metal, Vector3(s * 0.14, 0.44, 0.0), Vector3(0.06, 0.06, 0.06))
	_gem(b, p, Vector3(0, 0.62, 0.0), 0.075, 0.32, Basis.IDENTITY, Color(0, 0, 0, 0), 4, 0.72)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.glow, rose + Vector3(0, 0, 0.016), Vector3(0.16, 0.008, 0.16), Vector3(90, 0, 0), true)
	ChaturGearArt._rw_ring(b, rose + Vector3(0, 0, 0.018), 0.095, 0.028, 1.2, p.dark, p.metal, Basis.IDENTITY, false, 12)
	ChaturGearArt._p(b, MeshKit.box(), p.metal, Vector3(0, -0.53, face + 0.028), Vector3(0.17, 0.03, 0.026))
	for k in 4:
		var x := (float(k) - 1.5) * 0.016
		ChaturGearArt._l(b, [x * 0.8, 0.35, 0.054, x * 1.8, -0.53, face + 0.042], 0.005, p.glow, true)
	_gem(b, p, Vector3(0, -0.76, 0.0), 0.06, 0.2, Basis(Vector3.RIGHT, PI), Color(0, 0, 0, 0), 4, 0.7)


static func _pistol(b: Dictionary, p: Dictionary) -> void:
	var mz := TwinPistols.MUZZLE
	ChaturGearArt._rw_bar(b, [-0.03, 0.1, 0.078, -0.05, -0.1, 0.074, -0.085, -0.22, 0.07], p.dark, 0.9, p.dark.lightened(0.25))
	for side in [-1.0, 1.0]:
		ChaturGearArt._rw_plate(b, [-0.015, 0.05, -0.08, -0.19, -0.11, -0.16, -0.055, 0.04], Vector3(0, 0, side * 0.066), 0.014, p.main, p.main, 0.01)
	ChaturGearArt._rw_bar(b, [-0.15, -0.26, 0.055, 0.0, -0.245, 0.055], p.metal, 1.3)
	ChaturGearArt._rw_bar(b, [0.04, 0.04, 0.022, 0.11, -0.05, 0.025, 0.21, -0.04, 0.022, 0.24, 0.04, 0.02], p.metal, 1.4)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3(0.04, 0.1, 0), Vector3(0.27, 0.16, 0.27), Vector3(0, 0, 90))
	for side in [-1.0, 1.0]:
		_gem(b, p, Vector3(0.04, 0.1, side * 0.07), 0.09, 0.1, Basis(Vector3.RIGHT, side * PI * 0.5), Color(0, 0, 0, 0), 6, 0.5)
	_iron(b, p, [-0.21, 0.2, 0.1, -0.02, 0.215, 0.12, 0.15, 0.215, 0.115], 0.95)
	_blade(b, p, [0.12, mz.y, 0.1, 0.3, mz.y, 0.112, 0.46, mz.y, 0.1, mz.x - 0.01, mz.y, 0.075, mz.x + 0.08, mz.y, 0.0], 1.0)
	_iron(b, p, [0.1, mz.y + 0.115, 0.03, mz.x - 0.06, mz.y + 0.1, 0.026], 1.3)
	_iron(b, p, [-0.04, 0.03, 0.05, 0.36, 0.03, 0.045], 1.2)
	for x in [0.16, mz.x - 0.07]:
		ChaturGearArt._p(b, MeshKit.box(), p.dark, Vector3(x, mz.y, 0), Vector3(0.06, 0.27, 0.25))
		ChaturGearArt._p(b, MeshKit.box(), p.metal, Vector3(x, mz.y, 0), Vector3(0.075, 0.22, 0.2))
	_halo(b, p, Vector3(mz.x + 0.02, mz.y, 0), 0.17, 0.022, Basis(Vector3.UP, PI * 0.5), 2, 24.0, 0.0, 8)
	_blade(b, p, [-0.17, 0.27, 0.0, 0.0, 0.34, 0.06, 0.2, 0.42, 0.0], 0.55)
	ChaturGearArt._rw_bar(b, [-0.18, 0.22, 0.045, -0.25, 0.3, 0.028, -0.23, 0.35, 0.01], p.metal, 1.0)
	_shard(b, p, Vector3(0.36, 0.42, 0), 0.06, 0.26, -64.0)


static func _crescent(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0.08, 0.0, 0.0)
	var arc := []
	for i in 11:
		var t := float(i) / 10.0
		var w := 0.13 * pow(sin(t * PI), 0.8)
		var a := deg_to_rad(lerpf(-76.0, 76.0, t))
		arc.append_array([c.x + cos(a) * (0.53 - w), sin(a) * (0.53 - w), w])
	_blade(b, p, arc, 0.42)
	ChaturGearArt._p(b, TwinCrescents.crescent_mesh(0.44, 82.0, 16), p.dark, c - Vector3(0.05, 0, 0), Vector3(0.5, 0.5, 0.1))
	ChaturGearArt._p(b, TwinCrescents.crescent_mesh(0.48, 80.0, 16), p.metal, c - Vector3(0.05, 0, 0), Vector3(0.5, 0.5, 0.07))
	ChaturGearArt._rw_bar(b, [0.0, -0.13, 0.042, 0.0, 0.13, 0.042], p.dark, 1.0, p.dark.lightened(0.25))
	for k in 3:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, -0.07 + 0.07 * k, 0), Vector3(0.1, 0.03, 0.1))
	for s in [1.0, -1.0]:
		ChaturGearArt._p(b, MeshKit.sphere_low(), p.metal, Vector3(0, s * 0.15, 0), Vector3(0.1, 0.08, 0.1))
		var a := deg_to_rad(46.0 * s)
		var joint := c + Vector3(cos(a), sin(a), 0) * 0.33
		_iron(b, p, [0.0, s * 0.15, 0.034, joint.x * 0.5 + 0.02, (s * 0.15 + joint.y) * 0.5, 0.038, joint.x, joint.y, 0.044], 1.0)
		var h := deg_to_rad(95.0 * s)
		_shard(b, p, c + Vector3(cos(h), sin(h), 0) * 0.46, 0.05, 0.2, rad_to_deg(h) + (0.0 if s > 0.0 else 180.0))
	_gem(b, p, Vector3(0.2, 0, 0.01), 0.08, 0.14, Basis(Vector3.RIGHT, PI * 0.5), (p.hot as Color).lerp(p.glow, 0.4), 6, 0.5)
	_halo(b, p, Vector3(0.2, 0, 0), 0.14, 0.03, Basis.IDENTITY, 2, 60.0, 0.0, 6)
