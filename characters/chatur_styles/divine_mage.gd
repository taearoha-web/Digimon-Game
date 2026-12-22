class_name ChaturDivineMage

const NAMES := ["คทาจันทราเทพ", "คทาปทุมเทพ", "คทาจักรวาล"]
const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const FACE := -26.0

const LIGHT := Vector3(-0.38, 0.55, 0.74)


static func build(b: Dictionary, p: Dictionary, kind: String, style: int) -> bool:
	if kind != "staff":
		return false
	match style:
		4: _moon(b, p)
		5: _lotus(b, p)
		6: _world(b, p)
		_: return false
	return true


static func _moon(b: Dictionary, p: Dictionary) -> void:
	_haft(b, p, -0.96, 1.4, 0.115, [-0.5, 0.36, 0.9])
	_cup(b, p, 1.42, 0.3)
	var c := Vector3(0, 2.04, 0)
	var turn := Basis(Vector3.UP, deg_to_rad(FACE))
	var moon := _crescent(0.47, 0.17, 34.0, 10)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(moon, 0.05), c, 0.16, 0.035, GOLD, false, turn)
	ChaturGearArt._mw_slab(b, moon, c, 0.22, 0.03, p.main, false, turn)
	for s in [-1.0, 1.0]:
		var horn := c + turn * Vector3(s * 0.41, 0.31, 0)
		_gem(b, p, horn, 0.065, 0.32, Basis(Vector3.BACK, -s * 0.35) * Basis(Vector3.UP, PI * 0.25), p.glow, 4, 0.68)
	_gem(b, p, Vector3(0, 2.22, 0), 0.19, 0.88, turn, Color(0, 0, 0, 0), 6, 0.6)
	_halo(b, p, Vector3(0, 2.26, 0), 0.27, 0.028, Basis(Vector3.BACK, deg_to_rad(-14.0)) * Basis(Vector3.RIGHT, deg_to_rad(76.0)))
	_star(b, p, Vector3(0, 2.94, 0), 0.2)


static func _lotus(b: Dictionary, p: Dictionary) -> void:
	_haft(b, p, -0.96, 1.4, 0.115, [-0.5, 0.36, 0.9])
	_cup(b, p, 1.42, 0.26)
	for k in 6:
		_petal(b, deg_to_rad(60.0 * k), 0.09, 1.64, 0.54, 0.165, deg_to_rad(46.0), p.main)
	for k in 6:
		_petal(b, deg_to_rad(60.0 * k + 30.0), 0.05, 1.68, 0.6, 0.14, deg_to_rad(20.0), (p.main as Color).lightened(0.12))
	_gem(b, p, Vector3(0, 2.2, 0), 0.16, 1.2, Basis(Vector3.UP, PI / 6.0), Color(0, 0, 0, 0), 6, 0.62)
	_star(b, p, Vector3(0, 3.1, 0), 0.2)


static func _world(b: Dictionary, p: Dictionary) -> void:
	_haft(b, p, -0.96, 1.4, 0.115, [-0.5, 0.36, 0.9])
	_cup(b, p, 1.42, 0.3)
	var heart := Vector3(0, 2.16, 0)
	ChaturGearArt._p(b, MeshKit.cone(), GOLD, Vector3(0, 1.82, 0), Vector3(0.3, 0.24, 0.3), Vector3(180, 0, 0))
	_orb(b, p, heart, 0.27)
	var tilt_a := Basis(Vector3.BACK, deg_to_rad(-24.0))
	var tilt_b := Basis(Vector3.BACK, deg_to_rad(24.0)) * Basis(Vector3.RIGHT, deg_to_rad(72.0))
	ChaturGearArt._rw_ring(b, heart, 0.41, 0.042, 1.0, GOLD, GOLD_DK, tilt_a)
	ChaturGearArt._rw_ring(b, heart, 0.41, 0.042, 1.0, GOLD, GOLD_DK, tilt_b)
	for at: Vector3 in [tilt_a * Vector3(cos(deg_to_rad(200.0)), sin(deg_to_rad(200.0)), 0), tilt_b * Vector3(cos(deg_to_rad(-30.0)), sin(deg_to_rad(-30.0)), 0)]:
		_gem(b, p, heart + at * 0.41, 0.075, 0.2, Basis(Vector3.UP, PI * 0.25), p.glow, 4, 0.5)
	ChaturGearArt._p(b, ChaturGearArt._pyr(), GOLD, Vector3(0, 2.6, 0), Vector3(0.12, 0.22, 0.12), Vector3(0, 45, 0))
	_star(b, p, Vector3(0, 2.84, 0), 0.18)


static func _haft(b: Dictionary, p: Dictionary, bottom: float, top: float, half: float, bands: Array) -> void:
	ChaturGearArt._rw_bar(b, [0.0, bottom, half, 0.0, top, half], p.dark, 1.0, (p.dark as Color).lightened(0.22))
	for seg in [[bottom + 0.14, -0.26], [0.26, top - 0.06]]:
		var lo: float = seg[0]
		var hi: float = seg[1]
		for k in 4:
			var yaw := PI * 0.5 * k
			var at := Basis(Vector3.UP, yaw) * Vector3(0, 0, half + 0.004) + Vector3(0, (lo + hi) * 0.5, 0)
			ChaturGearArt._p(b, MeshKit.box(), p.hot, at, Vector3(half * 0.55, hi - lo, 0.016), Vector3(0, rad_to_deg(yaw), 0), true)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3.ZERO, Vector3(half * 2.1, 0.42, half * 2.1))
	for y in [-0.13, 0.0, 0.13]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, y, 0), Vector3(half * 2.3, 0.055, half * 2.3))
	for y in [-0.25, 0.25] + bands:
		ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, y, 0), Vector3(half * 2.75, 0.09, half * 2.75))
		ChaturGearArt._p(b, MeshKit.cylinder(), GOLD_DK, Vector3(0, y, 0), Vector3(half * 2.45, 0.15, half * 2.45))
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, bottom + 0.02, 0), Vector3(half * 2.9, 0.12, half * 2.9))
	ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, bottom + 0.1, 0), Vector3(half * 2.4, 0.05, half * 2.4))
	ChaturGearArt._crystal(b, Vector3(0, bottom - 0.1, 0), half * 2.0, 0.34, p.metal, false, 45.0, 0.25)


static func _cup(b: Dictionary, p: Dictionary, y: float, r: float) -> void:
	ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, y + 0.03, 0), Vector3(r * 1.05, 0.08, r * 1.05))
	ChaturGearArt._p(b, MeshKit.cone(), GOLD, Vector3(0, y + 0.15, 0), Vector3(r * 1.9, 0.2, r * 1.9), Vector3(180, 0, 0))
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD_DK, Vector3(0, y + 0.25, 0), Vector3(r * 1.85, 0.04, r * 1.85))


static func _crescent(r: float, lift: float, tip: float, steps: int) -> Array:
	var out := []
	var t := deg_to_rad(tip)
	var horn := Vector2(cos(t), sin(t)) * r
	var ri := Vector2(horn.x, horn.y - lift).length()
	var beta := atan2(horn.y - lift, horn.x)
	for i in steps + 1:
		var a := lerpf(PI - t, TAU + t, float(i) / float(steps))
		out.append_array([cos(a) * r, sin(a) * r])
	for i in range(1, steps):
		var a := lerpf(TAU + beta, PI - beta, float(i) / float(steps))
		out.append_array([cos(a) * ri, sin(a) * ri + lift])
	return out


static func _petal(b: Dictionary, yaw: float, r: float, y: float, length: float, half: float, tilt: float, color: Color) -> void:
	var w := half
	var l := length
	var shape := [0.0, 0.0, w * 0.62, l * 0.16, w, l * 0.46, w * 0.62, l * 0.84, 0.0, l, -w * 0.62, l * 0.84, -w, l * 0.46, -w * 0.62, l * 0.16]
	var turn := Basis(Vector3.UP, yaw)
	var basis := turn * Basis(Vector3.RIGHT, tilt)
	var at := turn * Vector3(0, 0, r) + Vector3(0, y, 0)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(shape, 0.028), at, 0.06, 0.018, GOLD, false, basis)
	ChaturGearArt._mw_slab(b, shape, at, 0.095, 0.015, color, false, basis)


static func _star(b: Dictionary, p: Dictionary, at: Vector3, r: float) -> void:
	var col: Color = (p.hot as Color).lerp(p.glow, 0.45)
	ChaturGearArt._rw_star(b, at, r, col, true, 0.035, FACE)
	ChaturGearArt._rw_star(b, at, r * 0.8, p.glow, true, 0.035, FACE + 90.0)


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


static func _halo(b: Dictionary, p: Dictionary, c: Vector3, r: float, half: float, basis := Basis.IDENTITY, steps := 16) -> void:
	var col: Color = (p.hot as Color).lerp(p.glow, 0.55)
	var prof := [Vector2(-1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(0, -1)]
	var rings: Array = []
	for i in steps:
		var a := TAU * float(i) / float(steps)
		var out := Vector3(cos(a), sin(a), 0)
		var ring: Array[Vector3] = []
		for q: Vector2 in prof:
			ring.append(c + basis * (out * (r + q.x * half) + Vector3(0, 0, q.y * half)))
		rings.append(ring)
	for i in steps:
		var r0: Array[Vector3] = rings[i]
		var r1: Array[Vector3] = rings[(i + 1) % steps]
		var mid := c + basis * Vector3(cos(TAU * (i + 0.5) / steps), sin(TAU * (i + 0.5) / steps), 0) * r
		for j in 4:
			var j2 := (j + 1) % 4
			var hint := (r0[j] + r0[j2] + r1[j] + r1[j2]) * 0.25 - mid
			var face := _quad_normal(r0[j], r0[j2], r1[j2], r1[j], hint)
			ChaturGearArt._rw_quad(b, true, _lit(p, col, face), r0[j], r0[j2], r1[j2], r1[j], hint)


static func _orb(b: Dictionary, p: Dictionary, at: Vector3, r: float, rows := 4, sides := 8) -> void:
	var col: Color = p.hot
	var rings: Array = []
	for i in rows + 1:
		var lat := lerpf(-PI * 0.5, PI * 0.5, float(i) / float(rows))
		var ring: Array[Vector3] = []
		for k in sides:
			var a := TAU * (float(k) + 0.5 * (i % 2)) / float(sides)
			ring.append(at + Vector3(cos(a) * cos(lat), sin(lat), sin(a) * cos(lat)) * r)
		rings.append(ring)
	for i in rows:
		var r0: Array[Vector3] = rings[i]
		var r1: Array[Vector3] = rings[i + 1]
		for k in sides:
			var k2 := (k + 1) % sides
			var hint := (r0[k] + r0[k2] + r1[k] + r1[k2]) * 0.25 - at
			var face := _quad_normal(r0[k], r0[k2], r1[k2], r1[k], hint)
			var tone := _lit(p, col, face).lightened(0.06 if (i + k) % 2 == 0 else 0.0)
			ChaturGearArt._rw_quad(b, true, tone, r0[k], r0[k2], r1[k2], r1[k], hint)
