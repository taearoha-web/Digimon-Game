class_name ChaturDivineArcher

const NAMES := ["ศรสุริยเทพ", "ศรอินทรธนู", "ศรจันทราเทพ"]
const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const LIGHT := Vector3(-0.38, 0.55, 0.74)


static func build(b: Dictionary, p: Dictionary, kind: String, style: int) -> bool:
	if kind != "bow":
		return false
	match style:
		4: _sun_bow(b, p)
		5: _indra_bow(b, p)
		6: _moon_bow(b, p)
		_: return false
	return true


static func _sun_bow(b: Dictionary, p: Dictionary) -> void:
	_riser(b, p)
	var c := Vector3(-0.22, 0, -0.05)
	for k in 11:
		var a := deg_to_rad(lerpf(96.0, 264.0, float(k) / 10.0))
		var d := Vector2(cos(a), sin(a))
		var n := Vector2(-d.y, d.x)
		if k % 2 == 0:
			var r1 := 0.47 if k == 0 or k == 10 else 0.56
			var q0 := d * 0.24 + n * 0.085
			var q1 := d * r1
			var q2 := d * 0.24 - n * 0.085
			ChaturGearArt._mw_slab(b, [c.x + q0.x, q0.y, c.x + q1.x, q1.y, c.x + q2.x, q2.y], Vector3(0, 0, c.z), 0.08, 0.022, GOLD)
		else:
			_blade(b, p, [c.x + d.x * 0.22, d.y * 0.22, 0.05, c.x + d.x * 0.3, d.y * 0.3, 0.065, c.x + d.x * 0.48, d.y * 0.48, 0.0], 0.6, Transform3D(Basis.IDENTITY, Vector3(0, 0, c.z - 0.01)))
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.28, 16), c, 0.12, 0.03, GOLD)
	ChaturGearArt._mw_band(b, c + Vector3(0, 0, 0.02), 0.23, 0.18, 0.15, 0.02, GOLD_DK, false, Basis.IDENTITY, 8)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.19, 16), c, 0.15, 0.02, p.deep)
	_gem(b, p, c + Vector3(0, 0, 0.08), 0.16, 0.2, Basis(Vector3.RIGHT, PI * 0.5), (p.hot as Color).lerp(p.glow, 0.5), 8, 0.5)
	ChaturGearArt._mw_star(b, c + Vector3(0, 0, 0.15), 0.12, (p.glow as Color).lerp(Color.WHITE, 0.6), true, 0.7, 0.03)
	for s in [-1.0, 1.0]:
		var fire := _flip([-0.06, 0.6, 0.06, -0.2, 0.86, 0.13, -0.31, 1.12, 0.14, -0.34, 1.38, 0.12, -0.27, 1.6, 0.09, -0.14, 1.77, 0.055, 0.0, 1.86, 0.0], s)
		var spine := _flip([0.0, 0.62, 0.06, -0.1, 0.86, 0.06, -0.19, 1.12, 0.058, -0.21, 1.38, 0.052, -0.15, 1.6, 0.046, -0.03, 1.76, 0.04, 0.1, 1.86, 0.034, 0.2, 1.9, 0.026], s)
		_blade(b, p, fire, 0.55, Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.01)))
		ChaturGearArt._rw_bar(b, spine, GOLD, 1.2, GOLD_DK)
		var tip := Vector3(0.22, s * 1.9, 0)
		ChaturGearArt._mw_star(b, tip, 0.15, GOLD, false, 1.0, 0.07, 0.015, 0.22)
		ChaturGearArt._mw_star(b, tip, 0.1, GOLD_DK, false, 1.0, 0.06, 0.0, 0.25, Basis(Vector3.BACK, PI * 0.25))
		_gem(b, p, tip + Vector3(0, 0, 0.04), 0.055, 0.08, Basis(Vector3.RIGHT, PI * 0.5), (p.glow as Color), 6, 0.5)
	_string(b, p)


static func _indra_bow(b: Dictionary, p: Dictionary) -> void:
	var d := 0.6
	var h := 1.9
	var r := (h * h + d * d) / (2.0 * d)
	var cx := -0.3 + r
	var top := asin(h / r)
	var hot: Color = p.hot
	var back := Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.07))
	var bands := [[0.24, 0.036, "gold"], [0.15, 0.06, hot.darkened(0.42)], [0.035, 0.07, hot], [-0.085, 0.055, (p.glow as Color).lerp(Color.WHITE, 0.45)], [-0.17, 0.032, "gold"]]
	for band in bands:
		var flat := []
		var steps := 14
		for i in steps + 1:
			var t := float(i) / float(steps)
			var a := PI + lerpf(-top, top, t)
			var taper := lerpf(1.0, 0.7, absf(t - 0.5) * 2.0)
			var rr := r + float(band[0]) * taper
			flat.append_array([cx + cos(a) * rr, sin(a) * rr, float(band[1]) * taper])
		if band[2] is String:
			ChaturGearArt._rw_bar(b, flat, GOLD, 1.3, GOLD_DK, back)
		else:
			_blade(b, p, flat, 0.9, back, band[2])
	for s in [-1.0, 1.0]:
		var a: float = PI - top * s
		var tip := Vector3(cx + cos(a) * r, sin(a) * r, -0.07)
		var out: Vector2 = Vector2(-sin(a), cos(a)) * -s
		var xf := Transform3D(Basis(Vector3.BACK, atan2(-out.x, out.y)), tip)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.1, 8, 22.5), tip, 0.15, 0.025, GOLD)
		_gem(b, p, xf * Vector3(0, 0.14, 0), 0.065, 0.34, xf.basis, Color(0, 0, 0, 0), 4, 0.75)
		for x in [-1.0, 1.0]:
			ChaturGearArt._rw_bar(b, [x * 0.07, 0.04, 0.03, x * 0.12, 0.16, 0.028, x * 0.03, 0.32, 0.0], GOLD, 1.0, GOLD_DK, xf)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3.ZERO, Vector3(0.2, 0.34, 0.2))
	for y in [-0.08, 0.08]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, y, 0), Vector3(0.22, 0.05, 0.22))
	for s in [-1.0, 1.0]:
		ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, s * 0.2, 0), Vector3(0.27, 0.08, 0.27))
		var bulb := _flip([0.0, 0.22, 0.0, 0.15, 0.3, 0.0, 0.17, 0.38, 0.0, 0.1, 0.46, 0.0, -0.1, 0.46, 0.0, -0.17, 0.38, 0.0, -0.15, 0.3, 0.0], s)
		var flat := []
		for i in range(0, bulb.size(), 3):
			flat.append_array([bulb[i], bulb[i + 1]])
		ChaturGearArt._mw_slab(b, flat, Vector3.ZERO, 0.17, 0.03, GOLD)
		_gem(b, p, Vector3(0, s * 0.355, 0.09), 0.075, 0.12, Basis(Vector3.RIGHT, PI * 0.5), hot.lerp(p.glow, 0.3), 6, 0.5)
		_blade(b, p, [0.0, s * 0.42, 0.08, 0.0, s * 0.6, 0.12, 0.0, s * 0.94, 0.0], 0.7)
		for x in [-1.0, 1.0]:
			ChaturGearArt._rw_bar(b, [x * 0.1, s * 0.44, 0.06, x * 0.19, s * 0.58, 0.058, x * 0.17, s * 0.76, 0.045, x * 0.05, s * 0.93, 0.0], GOLD, 1.0, GOLD_DK)
	var c := Vector3(-0.32, 0, -0.06)
	ChaturGearArt._mw_band(b, c, 0.17, 0.11, 0.2, 0.025, GOLD, false, Basis.IDENTITY, 8)
	_gem(b, p, c + Vector3(0, 0, 0.06), 0.12, 0.18, Basis(Vector3.RIGHT, PI * 0.5), hot.lerp(p.glow, 0.5), 8, 0.5)
	_string(b, p)


static func _moon_bow(b: Dictionary, p: Dictionary) -> void:
	var d := 0.62
	var h := 1.93
	var r := (h * h + d * d) / (2.0 * d)
	var cx := -0.34 + r
	var top := asin(h / r)
	var mid := []
	var pale := []
	var lip := []
	var rim := []
	var steps := 16
	for i in steps + 1:
		var t := float(i) / float(steps)
		var a := PI + lerpf(-top, top, t)
		var w := 0.175 * pow(sin(t * PI), 0.85)
		mid.append_array([cx + cos(a) * r, sin(a) * r, w])
		var wp := w * 0.42
		pale.append_array([cx + cos(a) * (r - w + wp), sin(a) * (r - w + wp), wp])
		var edge := 0.03 * pow(sin(t * PI), 0.4) + 0.006
		lip.append_array([cx + cos(a) * (r - w - 0.015), sin(a) * (r - w - 0.015), edge])
		rim.append_array([cx + cos(a) * (r + w + 0.012), sin(a) * (r + w + 0.012), edge * 0.85])
	_blade(b, p, mid, 0.5)
	_blade(b, p, pale, 0.9, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.02)), (p.glow as Color).lerp(Color.WHITE, 0.35))
	ChaturGearArt._rw_bar(b, lip, GOLD, 1.6, GOLD_DK)
	ChaturGearArt._rw_bar(b, rim, GOLD, 1.6, GOLD_DK)
	_riser(b, p, 0.62)
	for s in [-1.0, 1.0]:
		ChaturGearArt._rw_bar(b, [0.0, s * 0.56, 0.055, -0.08, s * 0.74, 0.05, -0.16, s * 0.9, 0.04], GOLD, 1.1, GOLD_DK)
		var a: float = PI - top * s * 0.97
		ChaturGearArt._mw_star(b, Vector3(cx + cos(a) * r + 0.02, sin(a) * r, 0.0), 0.16, GOLD, false, 0.7, 0.07, 0.015)
		ChaturGearArt._mw_star(b, Vector3(-0.66, s * 0.5, 0.0), 0.13, GOLD.lerp(Color.WHITE, 0.2), true, 0.62, 0.05)
	var c := Vector3(-0.36, 0, 0.1)
	ChaturGearArt._mw_star(b, c - Vector3(0, 0, 0.04), 0.42, GOLD, false, 0.62, 0.08, 0.02, 0.2)
	ChaturGearArt._mw_band(b, c, 0.2, 0.14, 0.16, 0.025, GOLD, false, Basis.IDENTITY, 8)
	_gem(b, p, c + Vector3(0, 0, 0.04), 0.15, 0.16, Basis(Vector3.RIGHT, PI * 0.5), (p.glow as Color).lerp(Color.WHITE, 0.45), 10, 0.5)
	_string(b, p)


static func _riser(b: Dictionary, p: Dictionary, reach := 0.8) -> void:
	ChaturGearArt._rw_bar(b, [0.0, -reach, 0.075, 0.0, -0.3, 0.1, 0.0, 0.3, 0.1, 0.0, reach, 0.075], p.main, 1.0, GOLD)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3.ZERO, Vector3(0.22, 0.34, 0.22))
	for y in [-0.21, 0.21]:
		ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, y, 0), Vector3(0.27, 0.08, 0.27))


static func _string(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._l(b, [0.3, -1.88, 0, 0.24, 0, 0, 0.3, 1.88, 0], 0.024, p.glow, true)


static func _flip(flat: Array, s: float) -> Array:
	var out := flat.duplicate()
	for i in range(1, out.size(), 3):
		out[i] = float(out[i]) * s
	return out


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
