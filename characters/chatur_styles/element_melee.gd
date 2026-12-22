class_name ChaturElementMelee

const KEY := Vector3(-0.62, 0.5, 0.6)


static func build(b: Dictionary, p: Dictionary, kind: String, cls: String) -> bool:
	var e := _energy(p, cls)
	match kind:
		"sword": _sword(b, p, e)
		"spear": _spear(b, p, e)
		"dagger": _dagger(b, p, e)
		"scepter": _scepter(b, p, e)
		"wraps": _wraps(b, p, e)
		"hammer": _hammer(b, p, e)
		"greatshield": _greatshield(b, p, e)
		_: return false
	return true


static func _energy(p: Dictionary, cls: String) -> Dictionary:
	var base: Color = p.hot
	var hi: Color = p.glow
	if cls == "mechanic":
		base = p.glow
		hi = (p.glow as Color).lightened(0.5)
	elif cls == "defender":
		base = (p.glow as Color).lerp(Color("3d9bff"), 0.45)
		hi = (p.glow as Color).lightened(0.55)
	elif cls == "darklord":
		base = (p.hot as Color).lerp(p.glow, 0.45)
		hi = (p.glow as Color).lightened(0.25)
	return {"base": base, "hi": hi, "deep": base.darkened(0.38)}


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


static func _blade(b: Dictionary, e: Dictionary, rows: Array, xf := Transform3D.IDENTITY) -> void:
	var cuts: Array = []
	for r in rows:
		cuts.append(_cut(r))
	for f in [1.0, -1.0]:
		for i in rows.size() - 1:
			var c0: Array = cuts[i]
			var c1: Array = cuts[i + 1]
			for j in 4:
				var a := _side(c0[j], f)
				var c := _side(c0[j + 1], f)
				var d := _side(c1[j + 1], f)
				var g := _side(c1[j], f)
				var out := Vector3((c0[j] + c0[j + 1]).x * 0.5 - float(rows[i][3]), 0, f * 2.0)
				_quad(b, e, xf * a, xf * c, xf * d, xf * g, xf.basis * out)
	var c0: Array = cuts[0]
	var mid := xf * Vector3(float(rows[0][3]), float(rows[0][0]), 0)
	for f in [1.0, -1.0]:
		for j in 4:
			_tri(b, e, mid, xf * _side(c0[j], f), xf * _side(c0[j + 1], f), xf.basis * Vector3.DOWN)


static func _vein(b: Dictionary, e: Dictionary, rows: Array, half: float, proud := 0.012, from := 0.14) -> void:
	var n := rows.size()
	var left := []
	var right := []
	var d_max := 0.0
	for i in n - 1:
		var r: Array = rows[i]
		var y := float(r[0]) + (from if i == 0 else 0.0)
		var w := half * (1.0 - 0.35 * float(i) / float(n - 1))
		left.append_array([float(r[3]) - w, y])
		right = [float(r[3]) + w, y] + right
		d_max = maxf(d_max, float(r[4]))
	var a: Array = rows[n - 2]
	var z: Array = rows[n - 1]
	var tip := [lerpf(float(a[3]), float(z[3]), 0.55), lerpf(float(a[0]), float(z[0]), 0.55)]
	ChaturGearArt._mw_slab(b, left + tip + right, Vector3.ZERO, d_max * 2.0 + proud * 2.0, proud * 0.8, (e.hi as Color).lerp(Color.WHITE, 0.4), true)


static func _cut(r: Array) -> Array:
	var y := float(r[0])
	var xl := float(r[1])
	var xr := float(r[2])
	var xc := float(r[3])
	var d := float(r[4])
	return [Vector3(xl, y, 0), Vector3(lerpf(xc, xl, 0.5), y, d * 0.78), Vector3(xc, y, d), Vector3(lerpf(xc, xr, 0.5), y, d * 0.78), Vector3(xr, y, 0)]


static func _side(v: Vector3, f: float) -> Vector3:
	return Vector3(v.x, v.y, v.z * f)


static func _gem(b: Dictionary, e: Dictionary, xf: Transform3D, rings: Array, sides := 6, turn := 0.0) -> void:
	var loops: Array = []
	for r in rings:
		var loop: Array[Vector3] = []
		for k in sides:
			var a := TAU * float(k) / float(sides) + deg_to_rad(turn)
			loop.append(xf * Vector3(cos(a) * float(r[1]), float(r[0]), sin(a) * float(r[1])))
		loops.append(loop)
	var axis := xf * Vector3(0, float(rings[0][0]), 0)
	var top := xf * Vector3(0, float(rings[rings.size() - 1][0]), 0)
	for i in rings.size() - 1:
		var l0: Array[Vector3] = loops[i]
		var l1: Array[Vector3] = loops[i + 1]
		var y_mid := (float(rings[i][0]) + float(rings[i + 1][0])) * 0.5
		var centre := xf * Vector3(0, y_mid, 0)
		for k in sides:
			var k2 := (k + 1) % sides
			var hint := (l0[k] + l0[k2] + l1[k] + l1[k2]) * 0.25 - centre
			if float(rings[i][1]) < 0.0001:
				_tri(b, e, l0[k], l1[k2], l1[k], hint)
			elif float(rings[i + 1][1]) < 0.0001:
				_tri(b, e, l0[k], l0[k2], l1[k], hint)
			else:
				_quad(b, e, l0[k], l0[k2], l1[k2], l1[k], hint)
	if float(rings[0][1]) > 0.0001:
		var l: Array[Vector3] = loops[0]
		for k in sides:
			_tri(b, e, axis, l[k], l[(k + 1) % sides], axis - top)
	if float(rings[rings.size() - 1][1]) > 0.0001:
		var l: Array[Vector3] = loops[rings.size() - 1]
		for k in sides:
			_tri(b, e, top, l[k], l[(k + 1) % sides], top - axis)


static func _shard(b: Dictionary, e: Dictionary, at: Vector3, angle: float, length: float, width: float, flat := 0.55, high := 0.6) -> void:
	var basis := Basis(Vector3.BACK, deg_to_rad(angle)) * Basis.from_scale(Vector3(width, length, width * flat))
	_gem(b, e, Transform3D(basis, at), [[-0.5, 0.0], [high - 0.5, 0.5], [0.5, 0.0]], 4)


static func _frame(b: Dictionary, p: Dictionary, flat: Array, at: Vector3, thick: float, basis := Basis.IDENTITY, rim := 0.035) -> void:
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(flat, rim), at, thick * 0.7, 0.025, p.metal, false, basis)
	ChaturGearArt._mw_slab(b, flat, at, thick, 0.03, p.dark, false, basis)


static func _halo(b: Dictionary, e: Dictionary, c: Vector3, r: float, band: float, basis: Basis) -> void:
	ChaturGearArt._mw_band(b, c, r + band * 0.5, r - band * 0.5, band * 0.6, 0.0, (e.base as Color).lerp(e.hi, 0.75), true, basis, 12)


static func _mirror(flat: Array) -> Array:
	var out := []
	for i in range(flat.size() - 2, -1, -2):
		out.append_array([-float(flat[i]), float(flat[i + 1])])
	return out


static func _sword(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	ChaturGearArt._grip(b, p, -0.3, 0.3, 0.17, 3)
	_frame(b, p, [0, -0.26, 0.2, -0.36, 0.13, -0.46, -0.13, -0.46, -0.2, -0.36], Vector3.ZERO, 0.22)
	_gem(b, e, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -0.44, 0)), [[0, 0.11], [0.08, 0.12], [0.3, 0.0]], 4, 45.0)
	var rows := [[0.62, -0.4, 0.4, 0, 0.14], [0.92, -0.5, 0.5, 0, 0.15], [2.3, -0.46, 0.46, 0, 0.15], [3.12, 0, 0, 0, 0]]
	_blade(b, e, rows)
	_vein(b, e, rows, 0.075)
	_shard(b, e, Vector3(-0.6, 1.66, 0), 40.0, 0.7, 0.25, 0.7, 0.5)
	_shard(b, e, Vector3(0.58, 2.08, 0), -38.0, 0.6, 0.22, 0.7, 0.5)
	var right := [0.0, 0.22, 0.34, 0.24, 0.68, 0.38, 0.94, 0.78, 0.6, 0.62, 0.36, 0.66]
	var guard := right + [0.0, 0.76] + _mirror(right).slice(0, 10)
	_frame(b, p, guard, Vector3.ZERO, 0.28)
	for s in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, [s * 0.36, 0.32, s * 0.64, 0.45, s * 0.78, 0.66, s * 0.56, 0.55, s * 0.34, 0.58], Vector3.ZERO, 0.34, 0.025, p.main)
		_frame(b, p, [s * 0.2, 0.6, s * 0.5, 0.7, s * 0.56, 1.04, s * 0.44, 1.42, s * 0.38, 1.06, s * 0.3, 0.86], Vector3.ZERO, 0.26)
	ChaturGearArt._mw_core(b, p, Vector3(0, 0.48, 0), 0.15, 0.38)
	_shard(b, e, Vector3(-0.68, 2.62, 0.02), 14.0, 0.56, 0.21)
	_shard(b, e, Vector3(0.62, 3.02, 0.02), -16.0, 0.42, 0.17)
	_halo(b, e, Vector3(0, 1.3, 0), 0.68, 0.1, Basis(Vector3.BACK, deg_to_rad(-14)) * Basis(Vector3.RIGHT, deg_to_rad(64)))


static func _spear(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.72, 1.2, 0.1, [0.62])
	ChaturGearArt._p(b, MeshKit.cylinder(), p.metal, Vector3(0, 1.2, 0), Vector3(0.32, 0.16, 0.32))
	var rows := [[1.36, -0.14, 0.14, 0, 0.11], [1.9, -0.39, 0.39, 0, 0.15], [3.02, 0, 0, 0, 0]]
	_blade(b, e, rows)
	_vein(b, e, rows, 0.06)
	_frame(b, p, [-0.12, 1.16, 0.12, 1.16, 0.19, 1.36, 0.12, 1.58, -0.12, 1.58, -0.19, 1.36], Vector3.ZERO, 0.24)
	for s in [-1.0, 1.0]:
		_frame(b, p, [s * 0.1, 1.26, s * 0.36, 1.24, s * 0.66, 1.0, s * 0.56, 1.38, s * 0.34, 1.62, s * 0.14, 1.56], Vector3.ZERO, 0.2)
		ChaturGearArt._mw_slab(b, [s * 0.18, 1.32, s * 0.36, 1.3, s * 0.5, 1.2, s * 0.46, 1.36, s * 0.32, 1.5, s * 0.18, 1.46], Vector3.ZERO, 0.26, 0.02, p.main)
		_shard(b, e, Vector3(s * 0.66, 1.74, 0.02), s * -30.0, 0.6, 0.2)
	ChaturGearArt._mw_core(b, p, Vector3(0, 1.36, 0), 0.1, 0.32)
	_halo(b, e, Vector3(0, 1.95, -0.04), 0.52, 0.075, Basis.IDENTITY)


static func _dagger(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	ChaturGearArt._grip(b, p, -0.22, 0.22, 0.15, 3)
	_frame(b, p, [0, -0.18, 0.16, -0.27, 0.1, -0.36, -0.1, -0.36, -0.16, -0.27], Vector3.ZERO, 0.2)
	_gem(b, e, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -0.34, 0)), [[0, 0.09], [0.06, 0.1], [0.24, 0.0]], 4, 45.0)
	var rows := [[0.34, -0.2, 0.2, 0, 0.11], [0.72, -0.28, 0.25, -0.02, 0.13], [1.0, -0.25, 0.25, 0.0, 0.13], [1.3, -0.1, 0.3, 0.11, 0.11], [1.52, 0.08, 0.37, 0.24, 0.08], [1.74, 0.46, 0.46, 0.46, 0]]
	_blade(b, e, rows)
	_vein(b, e, rows, 0.05)
	var right := [0.0, 0.2, 0.2, 0.2, 0.42, 0.42, 0.22, 0.48]
	_frame(b, p, right + [0.0, 0.42] + _mirror(right).slice(0, 6), Vector3.ZERO, 0.24)
	for s in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, [s * 0.16, 0.26, s * 0.34, 0.4, s * 0.2, 0.42], Vector3.ZERO, 0.3, 0.015, p.main)
	ChaturGearArt._mw_core(b, p, Vector3(0, 0.32, 0), 0.085, 0.29, Basis.IDENTITY, false)
	_shard(b, e, Vector3(-0.44, 0.98, 0.02), 22.0, 0.56, 0.2)


static func _scepter(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.36, 0.74, 0.12, [])
	ChaturGearArt._p(b, MeshKit.cylinder(), p.metal, Vector3(0, 0.74, 0), Vector3(0.38, 0.13, 0.38))
	ChaturGearArt._p(b, MeshKit.cone(), p.dark, Vector3(0, 0.87, 0), Vector3(0.46, 0.18, 0.46), Vector3(180, 0, 0))
	for k in 2:
		var turn := Basis(Vector3.UP, PI * (0.25 if k == 0 else -0.25))
		for s in [-1.0, 1.0]:
			var claw := [s * 0.08, 0.82, s * 0.42, 0.92, s * 0.6, 1.2, s * 0.56, 1.5, s * 0.4, 1.7, s * 0.42, 1.46, s * 0.4, 1.22, s * 0.1, 1.02]
			_frame(b, p, claw, Vector3.ZERO, 0.17, turn)
			ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(claw, Vector2(0.42, 0.6), Vector2(s * 0.47, 1.24)), Vector3.ZERO, 0.22, 0.01, p.hot, true, turn)
	_gem(b, e, Transform3D(Basis.IDENTITY, Vector3(0, 0.98, 0)), [[0, 0.0], [0.4, 0.33], [0.62, 0.33], [1.24, 0.0]], 6, 30.0)
	_shard(b, e, Vector3(0, 2.5, 0), 0.0, 0.46, 0.2)
	for s in [-1.0, 1.0]:
		_shard(b, e, Vector3(s * 0.46, 2.22, 0), s * -30.0, 0.4, 0.17)
	_halo(b, e, Vector3(0, 1.5, 0), 0.56, 0.06, Basis(Vector3.BACK, deg_to_rad(-10)) * Basis(Vector3.RIGHT, deg_to_rad(70)))


static func _wraps(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	var roles := {"metal": p.dark, "accent": p.main, "gem": p.hot, "glow": p.glow}
	for part in HandWraps.pieces(0, false):
		DragonGearArt._put(b, part[0], roles[part[1]], part[2], part[1] in ["gem", "glow"])
	var k := 2.1
	var c := HandWraps.HAND_CENTRE
	var grow := Basis.from_scale(Vector3.ONE * k)
	var to_x := grow * Basis(Vector3.UP, PI * 0.5)
	var face := HandWraps.KNUCKLES
	var at := func(v: Vector3) -> Vector3: return c + (v - c) * k
	var block := [-0.04, -0.112, 0.03, -0.112, 0.044, -0.094, 0.044, 0.064, 0.03, 0.082, -0.04, 0.082, -0.052, 0.064, -0.052, -0.094]
	var front: Vector3 = at.call(Vector3(face.x + 0.008, 0, 0))
	ChaturGearArt._mw_slab(b, block, front, 0.026, 0.006, p.metal, false, to_x)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(block, Vector2(0.84, 0.88), Vector2(-0.004, -0.015)), front, 0.034, 0.005, p.dark, false, to_x)
	var bar: Vector3 = at.call(Vector3(face.x + 0.03, face.y + 0.002, face.z + 0.004))
	var span := (HandWraps.ring_y(3) - HandWraps.ring_y(0) + HandWraps.RING_STEP * 1.3) * k
	_gem(b, e, Transform3D(Basis.from_scale(Vector3(0.9, 1.0, 1.2)), bar - Vector3(0, span * 0.5, 0)), [[0, 0.0], [span * 0.16, 0.032 * k], [span * 0.84, 0.032 * k], [span, 0.0]], 6, 0.0)
	for i in 3:
		var y := lerpf(HandWraps.ring_y(0), HandWraps.ring_y(3), (float(i) + 0.5) / 3.0) * k + c.y * (1.0 - k)
		var big := 1.0 if i == 1 else 0.82
		var root := Vector3(bar.x + 0.04 * k * 0.6, y, bar.z)
		_gem(b, e, Transform3D(Basis(Vector3.BACK, -PI * 0.5), root), [[0, 0.03 * k * big], [0.062 * k * big, 0.0]], 4, 45.0)
	var z := c.z + HandWraps.HAND_RZ - 0.002
	var shell := [0.0, -0.1, 0.0, 0.07, -0.06, 0.084, -0.135, 0.05, -0.142, -0.07, -0.066, -0.112]
	ChaturGearArt._mw_slab(b, shell, at.call(Vector3(0, 0, z)), 0.022, 0.006, p.metal, false, grow)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(shell, Vector2(0.86, 0.86), Vector2(-0.068, -0.016)), at.call(Vector3(0, 0, z)), 0.032, 0.005, p.dark, false, grow)
	var gem_at: Vector3 = at.call(Vector3(-0.066, -0.016, z + 0.018))
	_gem(b, e, Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(1.0, 1.0, 0.55)), gem_at + Vector3(0.075 * k, 0, 0)), [[0, 0.0], [0.055 * k, 0.05 * k], [0.15 * k, 0.0]], 4, 45.0)
	var w: Vector3 = at.call(Vector3(-0.14, c.y, c.z - 0.006))
	ChaturGearArt._mw_band(b, w, 0.05, 0.034, 0.056, 0.006, p.main, false, to_x, 4)
	for dx in [-0.032, 0.032]:
		ChaturGearArt._mw_band(b, w + Vector3(dx * k, 0, 0), 0.055, 0.036, 0.012, 0.004, p.metal, false, to_x, 4)
	ChaturGearArt._mw_band(b, w, 0.054, 0.044, 0.014, 0.0, p.glow, true, to_x, 4)


static func _hammer(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	var bottom := GearedHammer.POMMEL_Y
	var top := GearedHammer.HANDLE_TOP
	var half := 0.11
	ChaturGearArt._rw_haft(b, p, bottom, top, half, [GearedHammer.SUPPORT + 0.16, 0.98])
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3(0, GearedHammer.SUPPORT, 0), Vector3(half * 2.3, 0.26, half * 2.3))
	for y in [-0.08, 0.0, 0.08]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, GearedHammer.SUPPORT + y, 0), Vector3(half * 2.45, 0.045, half * 2.45))
	var up := Basis(Vector3.RIGHT, PI * 0.5)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.17, 6, 30.0), Vector3(0, top - 0.02, 0), 0.22, 0.03, p.metal, false, up)
	var h := GearedHammer.HEAD
	var along := Basis(Vector3.UP, PI * 0.5)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.3, 6, 30.0), h, 0.5, 0.04, p.dark, false, along)
	for s in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.33, 6, 30.0), h + Vector3(s * 0.12, 0, 0), 0.12, 0.025, p.main, false, along)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.36, 6, 30.0), h + Vector3(s * 0.28, 0, 0), 0.1, 0.03, p.metal, false, along)
		var to_end := Basis(Vector3.BACK, -s * PI * 0.5)
		_gem(b, e, Transform3D(to_end, h + Vector3(s * 0.3, 0, 0)), [[0, 0.24], [0.05, 0.32], [0.24, 0.32], [0.33, 0.22]], 6, 0.0)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.13, 6, 0.0), h + Vector3(s * 0.635, 0, 0), 0.02, 0.01, (e.hi as Color).lerp(Color.WHITE, 0.3), true, along)
		for v in [-1.0, 1.0]:
			_frame(b, p, [s * 0.24, v * 0.26, s * 0.5, v * 0.3, s * 0.56, v * 0.4, s * 0.3, v * 0.42], h, 0.16, Basis.IDENTITY, 0.025)
		ChaturGearArt._mw_core(b, p, h + Vector3(0, 0, s * 0.25), 0.14, 0.06)
	ChaturGearArt._mw_slab(b, [-0.26, 0, -0.1, 0.12, 0, 0.2, 0.1, 0.12, 0.26, 0], h + Vector3(0, 0.25, 0), 0.14, 0.025, p.dark)
	_shard(b, e, h + Vector3(0, 0.62, 0), 0.0, 0.36, 0.17)


static func _greatshield(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	var c := Vector3(0.44, 0.04, 0.14)
	for s in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, [s * 0.3, 0.6, s * 0.5, 1.04, s * 0.54, 0.56], c, 0.12, 0.03, p.metal)
	var kite := [-0.5, 0.62, -0.22, 0.7, 0, 0.92, 0.22, 0.7, 0.5, 0.62, 0.53, 0.08, 0.37, -0.42, 0, -0.8, -0.37, -0.42, -0.53, 0.08]
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(kite, 0.03), c, 0.12, 0.03, p.metal)
	ChaturGearArt._mw_slab(b, kite, c, 0.16, 0.04, p.main)
	var inner := ChaturGearArt._mw_scale([-0.41, 0.53, -0.19, 0.59, 0, 0.76, 0.19, 0.59, 0.41, 0.53, 0.43, 0.06, 0.29, -0.35, 0, -0.65, -0.29, -0.35, -0.43, 0.06], Vector2(0.9, 0.9), Vector2(0, 0.08))
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(inner, 0.028), c, 0.2, 0.02, p.dark)
	var heart := Vector2(0, 0.08)
	var n := inner.size() / 2
	var apex := c + Vector3(heart.x, heart.y, 0.24)
	for i in n:
		var j := (i + 1) % n
		var o0 := Vector2(float(inner[i * 2]), float(inner[i * 2 + 1]))
		var o1 := Vector2(float(inner[j * 2]), float(inner[j * 2 + 1]))
		var m0 := heart.lerp(o0, 0.52)
		var m1 := heart.lerp(o1, 0.52)
		var a := c + Vector3(o0.x, o0.y, 0.1)
		var d := c + Vector3(o1.x, o1.y, 0.1)
		var ma := c + Vector3(m0.x, m0.y, 0.19)
		var md := c + Vector3(m1.x, m1.y, 0.19)
		var out := Vector3(((o0 + o1) * 0.5 - heart).x, ((o0 + o1) * 0.5 - heart).y, 0).normalized() * 0.4 + Vector3(0, 0, 1)
		_quad(b, e, a, d, md, ma, out)
		_tri(b, e, ma, md, apex, out + Vector3(0, 0, 1))
	ChaturGearArt._mw_core(b, p, c + Vector3(heart.x, heart.y, 0.12), 0.1, 0.26)
	_halo(b, e, c + Vector3(heart.x, heart.y, 0.2), 0.24, 0.035, Basis.IDENTITY)
	for s in [-1.0, 1.0]:
		_shard(b, e, c + Vector3(s * 0.25, 0.97, 0.02), s * -22.0, 0.34, 0.15)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3(0.06, 0, 0), Vector3(0.09, 0.26, 0.09), Vector3(0, 0, 90))
