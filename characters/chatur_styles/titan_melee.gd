class_name ChaturTitanMelee


static func build(b: Dictionary, p: Dictionary, kind: String, cls: String) -> bool:
	match kind:
		"sword": _sword(b, p)
		"spear": _spear(b, p)
		"dagger": _dagger(b, p)
		"scepter": _scepter(b, p)
		"wraps": _wraps(b, p)
		"hammer": _hammer(b, p)
		"greatshield": _greatshield(b, p)
		_: return false
	return true


static func _slab(b: Dictionary, flat: Array, at: Vector3, thick: float, bevel: float, color: Color, glow := false, basis := Basis.IDENTITY) -> void:
	ChaturGearArt._mw_slab(b, flat, at, thick, bevel, color, glow, basis)


static func _sc(flat: Array, kx: float, ky: float, ox := 0.0, oy := 0.0) -> Array:
	return ChaturGearArt._mw_scale(flat, Vector2(kx, ky), Vector2(ox, oy))


static func _mx(flat: Array, side: float) -> Array:
	return ChaturGearArt._mirror(flat, side)


static func _bolt(b: Dictionary, color: Color, at: Vector3, s: float, both := true) -> void:
	for f in ([1.0, -1.0] if both else [1.0]):
		ChaturGearArt._p(b, MeshKit.box(), color, Vector3(at.x, at.y, at.z * f), Vector3(s, s, s * 0.7), Vector3(0, 0, 45))


static func _sword(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._grip(b, p, -0.3, 0.3, 0.21, 3)
	_slab(b, ChaturGearArt._mw_ngon(0.22, 6, 90.0), Vector3(0, -0.5, 0), 0.28, 0.045, p.metal)
	_slab(b, ChaturGearArt._mw_ngon(0.13, 6, 90.0), Vector3(0, -0.5, 0), 0.34, 0.03, p.main)
	var tooth := func(y: float) -> Array: return [-0.5, y + 0.13, -0.68, y + 0.05, -0.68, y - 0.09, -0.5, y - 0.15]
	var edge := [-0.5, 0.7, 0.5, 0.7, 0.56, 0.86, 0.5, 1.0, 0.5, 2.36, 0.06, 3.04, -0.5, 2.62]
	for y in [2.24, 1.84, 1.44]:
		edge.append_array(tooth.call(y))
	edge.append_array([-0.5, 1.0, -0.56, 0.86])
	_slab(b, edge, Vector3.ZERO, 0.17, 0.04, p.metal)
	var panel := [-0.35, 0.8, 0.35, 0.8, 0.36, 2.28, 0.03, 2.78, -0.36, 2.48]
	_slab(b, ChaturGearArt._mw_grow(panel, 0.045), Vector3.ZERO, 0.2, 0.02, p.deep)
	_slab(b, panel, Vector3.ZERO, 0.25, 0.035, p.main)
	_slab(b, [-0.065, 1.3, 0.065, 1.3, 0.065, 2.36, 0.0, 2.5, -0.065, 2.36], Vector3.ZERO, 0.29, 0.015, p.dark)
	_slab(b, [-0.025, 1.36, 0.025, 1.36, 0.025, 2.33, 0.0, 2.42, -0.025, 2.33], Vector3.ZERO, 0.32, 0.006, p.hot, true)
	_slab(b, [-0.42, 0.72, 0.42, 0.72, 0.42, 1.06, 0.0, 1.24, -0.42, 1.06], Vector3.ZERO, 0.3, 0.035, p.dark)
	_slab(b, [-0.42, 1.06, 0.0, 1.24, 0.42, 1.06, 0.42, 1.18, 0.0, 1.36, -0.42, 1.18], Vector3.ZERO, 0.33, 0.025, p.metal)
	var guard := [-0.8, 0.46, -0.66, 0.24, -0.24, 0.2, 0.0, 0.16, 0.24, 0.2, 0.66, 0.24, 0.8, 0.46, 0.66, 0.68, 0.28, 0.74, -0.28, 0.74, -0.66, 0.68]
	_slab(b, guard, Vector3.ZERO, 0.32, 0.05, p.metal)
	_slab(b, _sc(guard, 0.8, 0.66, 0.0, 0.46), Vector3.ZERO, 0.38, 0.035, p.dark)
	for x in [-0.5, 0.5]:
		_bolt(b, p.metal, Vector3(x, 0.46, 0.215), 0.085)
	ChaturGearArt._mw_core(b, p, Vector3(0, 0.46, 0), 0.15, 0.44)


static func _spear(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.72, 1.12, 0.11, [0.62])
	_slab(b, [-0.2, 1.02, 0.2, 1.02, 0.28, 1.18, 0.28, 1.44, -0.28, 1.44, -0.28, 1.18], Vector3.ZERO, 0.34, 0.05, p.metal)
	for s in [-1.0, 1.0]:
		var fluke := _mx([0.22, 1.1, 0.62, 0.96, 0.8, 1.04, 0.64, 1.24, 0.74, 1.44, 0.48, 1.56, 0.22, 1.52], s)
		_slab(b, fluke, Vector3.ZERO, 0.18, 0.03, p.metal)
		_slab(b, _mx([0.3, 1.16, 0.6, 1.06, 0.68, 1.1, 0.56, 1.25, 0.63, 1.4, 0.46, 1.48, 0.3, 1.45], s), Vector3.ZERO, 0.23, 0.025, p.main)
	_slab(b, [-0.18, 1.4, -0.5, 1.66, -0.5, 2.16, -0.23, 2.62, 0.0, 3.02, 0.23, 2.62, 0.5, 2.16, 0.5, 1.66, 0.18, 1.4], Vector3.ZERO, 0.18, 0.045, p.metal)
	_slab(b, [-0.11, 1.5, -0.37, 1.7, -0.37, 2.14, -0.15, 2.52, 0.0, 2.78, 0.15, 2.52, 0.37, 2.14, 0.37, 1.7, 0.11, 1.5], Vector3.ZERO, 0.24, 0.035, p.main)
	_slab(b, [-0.1, 1.48, 0.1, 1.48, 0.12, 2.18, 0.0, 2.66, -0.12, 2.18], Vector3.ZERO, 0.28, 0.025, p.dark)
	_slab(b, [-0.03, 2.5, 0.07, 2.02, 0.012, 2.02, 0.05, 1.58, -0.065, 2.08, -0.008, 2.08], Vector3.ZERO, 0.31, 0.006, p.hot, true)
	_slab(b, [-0.3, 1.1, 0.3, 1.1, 0.3, 1.2, -0.3, 1.2], Vector3.ZERO, 0.38, 0.02, p.dark)
	ChaturGearArt._mw_core(b, p, Vector3(0, 1.31, 0), 0.1, 0.44)


static func _dagger(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._grip(b, p, -0.22, 0.22, 0.17, 3)
	_slab(b, [-0.16, -0.22, 0.16, -0.22, 0.21, -0.36, 0.1, -0.56, -0.1, -0.56, -0.21, -0.36], Vector3.ZERO, 0.22, 0.04, p.metal)
	_slab(b, [-0.08, -0.29, 0.08, -0.29, 0.11, -0.37, 0.05, -0.48, -0.05, -0.48, -0.11, -0.37], Vector3.ZERO, 0.27, 0.02, p.main)
	_slab(b, [-0.22, 0.42, -0.3, 0.6, -0.5, 0.66, -0.5, 0.84, -0.3, 0.94, -0.27, 1.16, -0.07, 1.44, 0.46, 1.76, 0.4, 1.38, 0.35, 1.04, 0.37, 0.7, 0.27, 0.42], Vector3.ZERO, 0.16, 0.035, p.metal)
	var panel := [-0.14, 0.5, -0.2, 0.92, -0.16, 1.14, -0.02, 1.35, 0.3, 1.56, 0.27, 1.36, 0.23, 1.03, 0.25, 0.7, 0.18, 0.5]
	_slab(b, ChaturGearArt._mw_grow(panel, 0.035), Vector3.ZERO, 0.19, 0.015, p.deep)
	_slab(b, panel, Vector3.ZERO, 0.23, 0.03, p.main)
	_slab(b, [0.21, 0.5, 0.27, 0.5, 0.315, 0.7, 0.29, 1.03, 0.33, 1.36, 0.39, 1.66, 0.31, 1.58, 0.27, 1.36, 0.25, 1.03, 0.27, 0.7], Vector3.ZERO, 0.21, 0.008, p.hot, true)
	_slab(b, [-0.24, 0.44, 0.27, 0.44, 0.29, 0.56, 0.0, 0.68, -0.26, 0.58], Vector3.ZERO, 0.27, 0.03, p.dark)
	var guard := [-0.44, 0.34, -0.36, 0.18, 0.0, 0.16, 0.36, 0.18, 0.48, 0.36, 0.36, 0.5, -0.3, 0.48]
	_slab(b, guard, Vector3.ZERO, 0.28, 0.04, p.metal)
	_slab(b, _sc(guard, 0.78, 0.6, 0.0, 0.34), Vector3.ZERO, 0.33, 0.025, p.dark)
	ChaturGearArt._mw_core(b, p, Vector3(0, 0.34, 0), 0.085, 0.38, Basis.IDENTITY, false)


static func _scepter(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.36, 0.76, 0.13, [])
	ChaturGearArt._p(b, MeshKit.cylinder(), p.metal, Vector3(0, 0.76, 0), Vector3(0.42, 0.14, 0.42))
	ChaturGearArt._p(b, MeshKit.cone(), p.dark, Vector3(0, 0.88, 0), Vector3(0.5, 0.16, 0.5), Vector3(180, 0, 0))
	_slab(b, [-0.17, 0.86, 0.17, 0.86, 0.21, 1.0, 0.21, 1.74, 0.17, 1.88, -0.17, 1.88, -0.21, 1.74, -0.21, 1.0], Vector3.ZERO, 0.4, 0.04, p.dark)
	for k in 2:
		var turn := Basis(Vector3.UP, PI * (0.25 if k == 0 else -0.25))
		for s in [-1.0, 1.0]:
			var flange := _mx([0.1, 0.9, 0.42, 0.96, 0.52, 1.1, 0.66, 1.24, 0.52, 1.34, 0.52, 1.56, 0.68, 1.68, 0.48, 1.84, 0.1, 1.92], s)
			if k == 1:
				flange = _sc(flange, 0.86, 1.0, 0.0, 1.4)
			_slab(b, ChaturGearArt._mw_grow(flange, 0.06), Vector3.ZERO, 0.13, 0.025, p.metal, false, turn)
			if k == 0:
				_slab(b, ChaturGearArt._mw_grow(flange, 0.022), Vector3.ZERO, 0.17, 0.0, p.hot, true, turn)
			_slab(b, flange, Vector3.ZERO, 0.22, 0.03, p.main if k == 0 else p.deep, false, turn)
	ChaturGearArt._mw_core(b, p, Vector3(0, 1.37, 0), 0.13, 0.5)
	for y in [1.0, 1.74]:
		_bolt(b, p.metal, Vector3(0, y, 0.215), 0.08)
	_slab(b, [-0.24, 1.86, 0.24, 1.86, 0.16, 1.98, -0.16, 1.98], Vector3.ZERO, 0.44, 0.03, p.metal)
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.metal, Vector3(0, 2.15, 0), Vector3(0.3, 0.36, 0.3), Vector3(0, 45, 0))


static func _wraps(b: Dictionary, p: Dictionary) -> void:
	var roles := {"metal": p.metal, "accent": p.main, "gem": p.hot, "glow": p.glow}
	for part in HandWraps.pieces(0, false):
		DragonGearArt._put(b, part[0], roles[part[1]], part[2], part[1] in ["gem", "glow"])
	var k := 2.1
	var c := HandWraps.HAND_CENTRE
	var grow := Basis.from_scale(Vector3.ONE * k)
	var to_x := grow * Basis(Vector3.UP, PI * 0.5)
	var face := HandWraps.KNUCKLES
	var at := func(v: Vector3) -> Vector3: return c + (v - c) * k
	var block := [-0.046, -0.118, 0.034, -0.118, 0.05, -0.1, 0.05, 0.068, 0.034, 0.088, -0.046, 0.088, -0.06, 0.068, -0.06, -0.1]
	var front: Vector3 = at.call(Vector3(face.x + 0.008, 0, 0))
	_slab(b, block, front, 0.026, 0.006, p.dark, false, to_x)
	_slab(b, _sc(block, 0.9, 0.92, -0.005, -0.015), front, 0.036, 0.005, p.metal, false, to_x)
	_slab(b, _sc(block, 0.72, 0.8, -0.005, -0.015), front, 0.046, 0.005, p.main, false, to_x)
	_slab(b, [-0.03, -0.1, -0.022, -0.1, -0.022, 0.07, -0.03, 0.07], front, 0.05, 0.002, p.hot, true, to_x)
	for i in 4:
		var stud: Vector3 = at.call(Vector3(face.x + 0.052, HandWraps.ring_y(i), face.z + 0.002))
		ChaturGearArt._p(b, ChaturGearArt._pyr(), p.metal, stud, Vector3(0.05, 0.042, 0.05) * k, Vector3(0, 0, -90))
	var z := c.z + HandWraps.HAND_RZ - 0.002
	var shell := [0.004, -0.106, 0.004, 0.074, -0.06, 0.09, -0.142, 0.054, -0.15, -0.074, -0.068, -0.118]
	var core: Vector3 = at.call(Vector3(-0.07, -0.016, z))
	_slab(b, shell, at.call(Vector3(0, 0, z)), 0.022, 0.006, p.dark, false, grow)
	_slab(b, _sc(shell, 0.88, 0.88, -0.07, -0.016), at.call(Vector3(0, 0, z)), 0.03, 0.005, p.metal, false, grow)
	_slab(b, _sc(shell, 0.72, 0.72, -0.07, -0.016), at.call(Vector3(0, 0, z)), 0.038, 0.005, p.main, false, grow)
	ChaturGearArt._mw_core(b, p, core, 0.022, 0.05, grow, true, 5)
	var w: Vector3 = at.call(Vector3(-0.14, c.y, c.z - 0.006))
	ChaturGearArt._mw_band(b, w, 0.054, 0.034, 0.06, 0.006, p.main, false, to_x, 4)
	for dx in [-0.034, 0.034]:
		ChaturGearArt._mw_band(b, w + Vector3(dx * k, 0, 0), 0.06, 0.036, 0.014, 0.004, p.metal, false, to_x, 4)
	ChaturGearArt._mw_band(b, w, 0.057, 0.048, 0.01, 0.0, p.hot, true, to_x, 4)


static func _hammer(b: Dictionary, p: Dictionary) -> void:
	var half := 0.11
	ChaturGearArt._rw_haft(b, p, GearedHammer.POMMEL_Y, GearedHammer.HANDLE_TOP, half, [GearedHammer.SUPPORT + 0.16, 0.98])
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3(0, GearedHammer.SUPPORT, 0), Vector3(half * 2.3, 0.26, half * 2.3))
	for y in [-0.08, 0.0, 0.08]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, GearedHammer.SUPPORT + y, 0), Vector3(half * 2.45, 0.045, half * 2.45))
	var h := GearedHammer.HEAD
	var along := Basis(Vector3.UP, PI * 0.5)
	_slab(b, [-0.44, -0.2, -0.4, -0.26, 0.4, -0.26, 0.44, -0.2, 0.44, 0.2, 0.4, 0.26, -0.4, 0.26, -0.44, 0.2], h, 0.48, 0.05, p.main)
	for s in [-1.0, 1.0]:
		_slab(b, [-0.3, -0.18, 0.3, -0.18, 0.34, -0.12, 0.34, 0.12, 0.3, 0.18, -0.3, 0.18, -0.34, 0.12, -0.34, -0.12], h + Vector3(0, 0, s * 0.24), 0.06, 0.02, p.deep)
		for x in [-0.26, 0.26]:
			for y in [-0.12, 0.12]:
				_bolt(b, p.metal, h + Vector3(x, y, s * 0.275), 0.05, false)
		ChaturGearArt._mw_core(b, p, h + Vector3(0, 0, s * 0.27), 0.12, 0.06)
		var sq := func(r: float, cut: float) -> Array: return [-r + cut, -r, r - cut, -r, r, -r + cut, r, r - cut, r - cut, r, -r + cut, r, -r, r - cut, -r, -r + cut]
		_slab(b, sq.call(0.3, 0.07), h + Vector3(s * 0.46, 0, 0), 0.05, 0.0, p.glow, true, along)
		_slab(b, sq.call(0.3, 0.07), h + Vector3(s * 0.565, 0, 0), 0.13, 0.03, p.metal, false, along)
		_slab(b, sq.call(0.24, 0.06), h + Vector3(s * 0.66, 0, 0), 0.07, 0.022, p.metal, false, along)
		_slab(b, sq.call(0.16, 0.05), h + Vector3(s * 0.695, 0, 0), 0.03, 0.012, p.dark, false, along)
	_slab(b, [-0.36, 0.0, 0.36, 0.0, 0.28, 0.1, -0.28, 0.1], h + Vector3(0, 0.25, 0), 0.2, 0.03, p.metal)


static func _greatshield(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0.44, 0.04, 0.14)
	var wall := [-0.54, 0.86, -0.54, 1.04, -0.32, 1.04, -0.32, 0.94, -0.11, 0.94, -0.11, 1.04, 0.11, 1.04, 0.11, 0.94, 0.32, 0.94, 0.32, 1.04, 0.54, 1.04, 0.54, 0.86, 0.56, -0.36, 0.3, -0.7, 0.0, -0.86, -0.3, -0.7, -0.56, -0.36]
	_slab(b, wall, c, 0.16, 0.045, p.metal)
	var field := [-0.42, 0.82, 0.42, 0.82, 0.44, -0.3, 0.24, -0.6, 0.0, -0.72, -0.24, -0.6, -0.44, -0.3]
	_slab(b, ChaturGearArt._mw_grow(field, 0.024), c, 0.25, 0.0, p.glow, true)
	_slab(b, field, c, 0.27, 0.04, p.main)
	_slab(b, [-0.11, 0.8, 0.11, 0.8, 0.11, -0.66, 0.0, -0.72, -0.11, -0.66], c, 0.32, 0.03, p.metal)
	_slab(b, [-0.42, 0.2, 0.42, 0.2, 0.42, 0.0, -0.42, 0.0], c, 0.32, 0.03, p.metal)
	for q in [Vector2(-0.32, 0.1), Vector2(0.32, 0.1), Vector2(0, 0.66), Vector2(0, -0.5)]:
		_bolt(b, p.dark, c + Vector3(q.x, q.y, 0.175), 0.07, false)
	for q in [Vector2(-0.49, 0.6), Vector2(0.49, 0.6), Vector2(-0.5, -0.1), Vector2(0.5, -0.1), Vector2(-0.26, -0.72), Vector2(0.26, -0.72)]:
		_bolt(b, p.dark, c + Vector3(q.x, q.y, 0.1), 0.055, false)
	ChaturGearArt._mw_core(b, p, c + Vector3(0, 0.1, 0), 0.15, 0.42)
	_slab(b, [-0.12, -0.76, 0.12, -0.76, 0.0, -1.0], c, 0.16, 0.03, p.metal)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3(0.06, 0, 0), Vector3(0.09, 0.26, 0.09), Vector3(0, 0, 90))
