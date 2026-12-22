class_name ChaturRoyalMelee

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")
const NONE := Color(0, 0, 0, 0)

const KRANOK := [0.44, 0.0, 0.52, 0.26, 0.38, 0.58, 0.28, 0.76, 0.38, 1.0, 0.04, 0.94, -0.14, 0.8, -0.04, 0.68, -0.4, 0.7, -0.5, 0.46, -0.28, 0.4, -0.58, 0.34, -0.42, 0.0]

const PRANG := [-1.0, 0.0, 1.0, 0.0, 0.86, 0.14, 0.62, 0.16, 0.82, 0.36, 0.5, 0.5, 0.36, 0.52, 0.42, 0.62, 0.2, 0.66, 0.0, 1.0,
	-0.2, 0.66, -0.42, 0.62, -0.36, 0.52, -0.5, 0.5, -0.82, 0.36, -0.62, 0.16, -0.86, 0.14]

const NAGA := [-0.2, 0.0, 0.14, 0.0, 0.22, 0.2, 0.7, 0.2, 0.78, 0.3, 0.42, 0.36, 0.92, 0.44, 0.88, 0.6, 0.66, 0.62, 0.5, 0.68, 0.52, 0.9, 0.34, 0.76, 0.22, 1.06, 0.1, 0.8, -0.2, 0.98, -0.12, 0.62, -0.28, 0.34]


static func build(b: Dictionary, p: Dictionary, kind: String, cls: String) -> bool:
	match kind:
		"sword": _sword(b, p)
		"spear": _spear(b, p)
		"dagger": _dagger(b, p)
		"scepter": _scepter(b, p)
		"wraps": _wraps(b, p)
		"hammer": _hammer(b, p)
		"greatshield": _greatshield(b, p)
		"shield": _shield(b, p)
		_: return false
	return true


static func _gold(p: Dictionary) -> Dictionary:
	var g := p.duplicate()
	g.metal = GOLD
	return g


static func _slab(b: Dictionary, flat: Array, at: Vector3, thick: float, bevel: float, color: Color, glow := false, basis := Basis.IDENTITY) -> void:
	ChaturGearArt._mw_slab(b, flat, at, thick, bevel, color, glow, basis)


static func _place(flat: Array, origin: Vector2, size: Vector2, angle := 0.0, mirror := 1.0) -> Array:
	var out := []
	var c := cos(angle)
	var s := sin(angle)
	for i in range(0, flat.size() - 1, 2):
		var x := float(flat[i]) * mirror * size.x
		var y := float(flat[i + 1]) * size.y
		out.append_array([origin.x + x * c - y * s, origin.y + x * s + y * c])
	return out


static func _kranok(b: Dictionary, root: Vector2, z: float, length: float, width: float, angle: float, mirror: float, thick: float, inlay: Color, rim := GOLD, basis := Basis.IDENTITY) -> void:
	var at := Vector3(0, 0, z)
	_slab(b, _place(KRANOK, root, Vector2(width, length), angle, mirror), at, thick, minf(0.03, width * 0.08), rim, false, basis)
	if inlay.a > 0.0:
		var inner := ChaturGearArt._mw_scale(KRANOK, Vector2(0.56, 0.62), Vector2(0.0, 0.36))
		_slab(b, _place(inner, root, Vector2(width, length), angle, mirror), at, thick + 0.06, 0.0, inlay, false, basis)


static func _prang(b: Dictionary, base: Vector3, w: float, h: float, thick: float, band: Color, angle := 0.0, crossed := true, bevel := 0.025) -> void:
	var flat := _place(PRANG, Vector2.ZERO, Vector2(w, h), angle)
	_slab(b, flat, base, thick, minf(bevel, w * 0.1), GOLD)
	if crossed:
		_slab(b, flat, base, thick, minf(bevel, w * 0.1), GOLD_DK, false, Basis(Vector3.UP, PI * 0.5))
	if band.a > 0.0:
		var up := Vector2(-sin(angle), cos(angle))
		_slab(b, ChaturGearArt._mw_ngon(w * 0.42, 8, 22.5), base + Vector3(up.x, up.y, 0) * h * 0.3, thick + w * 0.3, 0.0, band, true)


static func _naga(b: Dictionary, p: Dictionary, root: Vector2, z: float, size: float, angle: float, mirror: float, thick: float, basis := Basis.IDENTITY) -> void:
	var at := Vector3(0, 0, z)
	_slab(b, _place(NAGA, root, Vector2.ONE * size, angle, mirror), at, thick, size * 0.05, GOLD, false, basis)
	var hood := ChaturGearArt._mw_scale(NAGA, Vector2(0.5, 0.56), Vector2(0.12, 0.8))
	_slab(b, _place(hood, root, Vector2.ONE * size, angle, mirror), at, thick + size * 0.08, 0.0, p.main, false, basis)
	var eye := _place([0.6, 0.53], root, Vector2.ONE * size, angle, mirror)
	_slab(b, ChaturGearArt._mw_ngon(size * 0.085, 6), at + Vector3(eye[0], eye[1], 0), thick + size * 0.16, 0.0, p.glow, true, basis)


static func _gem(b: Dictionary, p: Dictionary, at: Vector3, r: float, thick: float, basis := Basis.IDENTITY, setting := true) -> void:
	if setting:
		_slab(b, ChaturGearArt._mw_ngon(r * 1.42, 10, 18.0), at, thick * 0.8, r * 0.16, GOLD, false, basis)
	_slab(b, ChaturGearArt._mw_ngon(r, 10, 18.0), at, thick, r * 0.14, p.hot, true, basis)
	_slab(b, ChaturGearArt._mw_ngon(r * 0.7, 8, 22.5), at, thick + r * 0.16, 0.0, p.glow, true, basis)
	ChaturGearArt._mw_star(b, at, r * 0.82, (p.glow as Color).lerp(Color.WHITE, 0.55), true, 0.7, thick + r * 0.34, 0.0, 0.2, basis)


static func _sword(b: Dictionary, p: Dictionary) -> void:
	var g := _gold(p)
	ChaturGearArt._grip(b, g, -0.3, 0.3, 0.17, 3)
	_prang(b, Vector3(0, -0.28, 0), 0.21, 0.46, 0.18, p.hot, PI, false)
	_slab(b, [-0.3, 0.6, -0.34, 1.0, -0.42, 1.6, -0.5, 2.2, -0.53, 2.44, -0.42, 2.6, -0.22, 2.8, 0, 3.1, 0.22, 2.8, 0.42, 2.6, 0.53, 2.44, 0.5, 2.2, 0.42, 1.6, 0.34, 1.0, 0.3, 0.6], Vector3.ZERO, 0.15, 0.035, GOLD)
	_slab(b, [-0.21, 0.66, -0.25, 1.0, -0.32, 1.6, -0.39, 2.2, -0.41, 2.42, -0.3, 2.56, 0, 2.86, 0.3, 2.56, 0.41, 2.42, 0.39, 2.2, 0.32, 1.6, 0.25, 1.0, 0.21, 0.66], Vector3.ZERO, 0.2, 0.03, p.main)
	var fuller := [-0.1, 1.3, -0.12, 1.68, -0.22, 1.86, -0.1, 1.94, -0.13, 2.2, 0, 2.6, 0.13, 2.2, 0.1, 1.94, 0.22, 1.86, 0.12, 1.68, 0.1, 1.3]
	_slab(b, fuller, Vector3.ZERO, 0.24, 0.015, p.deep)
	_slab(b, ChaturGearArt._mw_scale(fuller, Vector2(0.56, 0.86), Vector2(0, 1.9)), Vector3.ZERO, 0.27, 0.0, p.hot, true)
	_slab(b, [-0.02, 1.48, -0.026, 2.1, 0, 2.3, 0.026, 2.1, 0.02, 1.48], Vector3.ZERO, 0.29, 0.0, p.glow, true)
	var plate := [-0.32, 0.58, 0.32, 0.58, 0.36, 0.8, 0.24, 0.94, 0.34, 1.16, 0.14, 1.04, 0.1, 1.2, 0, 1.44, -0.1, 1.2, -0.14, 1.04, -0.34, 1.16, -0.24, 0.94, -0.36, 0.8]
	_slab(b, plate, Vector3.ZERO, 0.26, 0.03, GOLD)
	_slab(b, ChaturGearArt._mw_scale(plate, Vector2(0.68, 0.68), Vector2(0, 0.86)), Vector3.ZERO, 0.34, 0.0, p.main)
	_slab(b, [-0.56, 0.24, 0.56, 0.24, 0.62, 0.36, 0.4, 0.5, 0, 0.6, -0.4, 0.5, -0.62, 0.36], Vector3.ZERO, 0.26, 0.04, GOLD)
	_slab(b, [-0.44, 0.3, 0.44, 0.3, 0.32, 0.44, 0, 0.52, -0.32, 0.44], Vector3.ZERO, 0.36, 0.0, p.main)
	for s in [-1.0, 1.0]:
		_naga(b, p, Vector2(s * 0.46, 0.26), 0.0, 0.58, -s * 0.1, s, 0.22)
	_gem(b, p, Vector3(0, 0.44, 0), 0.15, 0.4)


static func _spear(b: Dictionary, p: Dictionary) -> void:
	var g := _gold(p)
	ChaturGearArt._rw_haft(b, g, -0.72, 1.14, 0.1, [0.62])
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD_DK, Vector3(0, 1.12, 0), Vector3(0.34, 0.1, 0.34))
	ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, 1.2, 0), Vector3(0.28, 0.08, 0.28))
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, 1.27, 0), Vector3(0.22, 0.07, 0.22))
	for s in [-1.0, 1.0]:
		_naga(b, p, Vector2(s * 0.1, 1.1), 0.0, 0.66, -s * 0.22, s, 0.16)
	_slab(b, [-0.1, 1.28, -0.28, 1.44, -0.46, 1.52, -0.36, 1.66, -0.4, 1.96, -0.24, 2.44, 0, 3.0, 0.24, 2.44, 0.4, 1.96, 0.36, 1.66, 0.46, 1.52, 0.28, 1.44, 0.1, 1.28], Vector3.ZERO, 0.13, 0.035, GOLD)
	_slab(b, [-0.07, 1.4, -0.22, 1.56, -0.28, 1.96, -0.16, 2.36, 0, 2.7, 0.16, 2.36, 0.28, 1.96, 0.22, 1.56, 0.07, 1.4], Vector3.ZERO, 0.18, 0.03, p.main)
	var vajra := [0, 1.5, 0.08, 1.78, 0.035, 1.95, 0.1, 2.16, 0, 2.56, -0.1, 2.16, -0.035, 1.95, -0.08, 1.78]
	_slab(b, vajra, Vector3.ZERO, 0.22, 0.012, p.hot, true)
	_slab(b, ChaturGearArt._mw_scale(vajra, Vector2(0.5, 0.86), Vector2(0, 2.0)), Vector3.ZERO, 0.25, 0.0, p.glow, true)
	_gem(b, p, Vector3(0, 1.38, 0), 0.1, 0.3)


static func _dagger(b: Dictionary, p: Dictionary) -> void:
	var g := _gold(p)
	ChaturGearArt._grip(b, g, -0.22, 0.22, 0.15, 3)
	_prang(b, Vector3(0, -0.2, 0), 0.16, 0.36, 0.15, NONE, PI, false, 0.0)
	_slab(b, [-0.17, 0.32, -0.25, 0.6, -0.48, 0.9, -0.22, 0.86, -0.2, 1.04, -0.38, 1.32, -0.12, 1.24, -0.02, 1.44, 0.14, 1.6, 0.42, 1.76, 0.3, 1.42, 0.27, 1.1, 0.3, 0.78, 0.24, 0.46, 0.17, 0.32], Vector3.ZERO, 0.13, 0.03, GOLD)
	_slab(b, [-0.1, 0.4, -0.17, 0.66, -0.14, 0.92, -0.08, 1.18, 0.04, 1.38, 0.24, 1.56, 0.19, 1.36, 0.17, 1.08, 0.2, 0.78, 0.15, 0.44], Vector3.ZERO, 0.18, 0.025, p.main)
	_slab(b, [0.17, 0.46, 0.24, 0.75, 0.21, 1.05, 0.23, 1.33, 0.32, 1.6, 0.17, 1.38, 0.14, 1.07, 0.17, 0.77, 0.11, 0.46], Vector3.ZERO, 0.21, 0.0, p.glow, true)
	_slab(b, [-0.26, 0.2, 0.26, 0.2, 0.22, 0.42, -0.22, 0.42], Vector3.ZERO, 0.22, 0.03, GOLD)
	for s in [-1.0, 1.0]:
		_kranok(b, Vector2(s * 0.16, 0.26), 0.0, 0.42, 0.3, -s * 1.1, -s, 0.16, p.main)
	_gem(b, p, Vector3(0, 0.32, 0), 0.1, 0.27, Basis.IDENTITY, false)


static func _scepter(b: Dictionary, p: Dictionary) -> void:
	var g := _gold(p)
	ChaturGearArt._rw_haft(b, g, -0.36, 0.74, 0.12, [])
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, 0.74, 0), Vector3(0.38, 0.13, 0.38))
	ChaturGearArt._p(b, MeshKit.cone(), GOLD_DK, Vector3(0, 0.87, 0), Vector3(0.5, 0.18, 0.5), Vector3(180, 0, 0))
	for k in 2:
		var turn := Basis(Vector3.UP, PI * (0.25 if k == 0 else -0.25))
		var big := 1.0 if k == 0 else 0.86
		for s in [-1.0, 1.0]:
			var flat := _place(KRANOK, Vector2(s * 0.15, 0.84), Vector2(0.56 * big, 1.08 * big), -s * 0.52, -s)
			_slab(b, ChaturGearArt._mw_grow(flat, 0.04), Vector3.ZERO, 0.12, 0.025, GOLD, false, turn)
			_slab(b, flat, Vector3.ZERO, 0.2, 0.03 if k == 0 else 0.0, p.main if k == 0 else p.deep, false, turn)
			var vein := _place(ChaturGearArt._mw_scale(KRANOK, Vector2(0.5, 0.66), Vector2(0.0, 0.42)), Vector2(s * 0.15, 0.84), Vector2(0.56 * big, 1.08 * big), -s * 0.52, -s)
			_slab(b, vein, Vector3.ZERO, 0.28, 0.0, p.hot, true, turn)
	ChaturGearArt._crystal(b, Vector3(0, 1.34, 0), 0.58, 1.06, p.hot)
	ChaturGearArt._crystal(b, Vector3(0, 1.34, 0), 0.34, 0.8, p.glow, true, 0.0)
	_prang(b, Vector3(0, 1.74, 0), 0.2, 0.62, 0.14, NONE)


static func _wraps(b: Dictionary, p: Dictionary) -> void:
	var roles := {"metal": GOLD, "accent": p.main, "gem": p.hot, "glow": p.glow}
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
	_slab(b, block, front, 0.026, 0.006, GOLD, false, to_x)
	_slab(b, ChaturGearArt._mw_scale(block, Vector2(0.84, 0.88), Vector2(-0.004, -0.015)), front, 0.036, 0.005, p.main, false, to_x)
	_slab(b, [-0.04, -0.1, -0.018, -0.1, -0.018, 0.07, -0.04, 0.07], front, 0.044, 0.003, (p.glow as Color).lerp(Color.WHITE, 0.35), true, to_x)
	for i in 4:
		var stud: Vector3 = at.call(Vector3(face.x + 0.028 + (0.024 if i in [1, 2] else 0.02), HandWraps.ring_y(i), face.z + 0.002))
		ChaturGearArt._p(b, ChaturGearArt._pyr(), GOLD, stud, Vector3(0.032, 0.05 if i in [1, 2] else 0.042, 0.032) * k, Vector3(0, 0, -90))
	var z := c.z + HandWraps.HAND_RZ - 0.002
	var back: Vector3 = at.call(Vector3(0, 0, z))
	var shell := [0.0, -0.1, 0.0, 0.07, -0.06, 0.086, -0.1, 0.072, -0.162, 0.088, -0.132, 0.036, -0.18, 0.016, -0.134, -0.034, -0.166, -0.084, -0.104, -0.092, -0.066, -0.112]
	_slab(b, ChaturGearArt._mw_grow(shell, 0.01), back, 0.022, 0.005, GOLD, false, grow)
	_slab(b, shell, back, 0.032, 0.005, p.main, false, grow)
	_gem(b, p, at.call(Vector3(-0.062, -0.016, z)), 0.024, 0.044, grow)
	var w: Vector3 = at.call(Vector3(-0.14, c.y, c.z - 0.006))
	ChaturGearArt._mw_band(b, w, 0.05, 0.034, 0.056, 0.006, p.main, false, to_x, 4)
	for dx in [-0.032, 0.032]:
		ChaturGearArt._mw_band(b, w + Vector3(dx * k, 0, 0), 0.055, 0.036, 0.012, 0.004, GOLD, false, to_x, 4)
	ChaturGearArt._mw_band(b, w, 0.054, 0.044, 0.014, 0.0, p.hot, true, to_x, 4)


static func _hammer(b: Dictionary, p: Dictionary) -> void:
	var g := _gold(p)
	var bottom := GearedHammer.POMMEL_Y
	var top := GearedHammer.HANDLE_TOP
	var half := 0.11
	ChaturGearArt._rw_haft(b, g, bottom, top, half, [GearedHammer.SUPPORT + 0.16, 0.98])
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3(0, GearedHammer.SUPPORT, 0), Vector3(half * 2.3, 0.26, half * 2.3))
	for y in [-0.08, 0.0, 0.08]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, GearedHammer.SUPPORT + y, 0), Vector3(half * 2.45, 0.045, half * 2.45))
	var h := GearedHammer.HEAD
	var along := Basis(Vector3.UP, PI * 0.5)
	_slab(b, ChaturGearArt._mw_ngon(0.32, 8, 22.5), h, 0.7, 0.04, p.main, false, along)
	for s in [-1.0, 1.0]:
		_slab(b, ChaturGearArt._mw_ngon(0.35, 8, 22.5), h + Vector3(s * 0.33, 0, 0), 0.05, 0.015, GOLD, false, along)
		_slab(b, ChaturGearArt._mw_ngon(0.42, 8, 22.5), h + Vector3(s * 0.45, 0, 0), 0.17, 0.04, p.main, false, along)
		_slab(b, ChaturGearArt._mw_ngon(0.4, 8, 22.5), h + Vector3(s * 0.55, 0, 0), 0.05, 0.015, GOLD, false, along)
		_slab(b, ChaturGearArt._mw_ngon(0.3, 8, 22.5), h + Vector3(s * 0.58, 0, 0), 0.05, 0.015, p.deep, false, along)
		_slab(b, ChaturGearArt._mw_ngon(0.2, 8, 22.5), h + Vector3(s * 0.6, 0, 0), 0.05, 0.0, p.hot, true, along)
		_slab(b, ChaturGearArt._mw_ngon(0.12, 8, 22.5), h + Vector3(s * 0.61, 0, 0), 0.06, 0.0, p.glow, true, along)
		for m in [-1.0, 1.0]:
			_slab(b, _place(KRANOK, Vector2(h.x + m * 0.06, h.y - 0.12), Vector2(0.2, 0.36), -m * 0.5, -m), Vector3(0, 0, s * 0.3), 0.05, 0.012, GOLD)
		_gem(b, p, h + Vector3(0, -0.04, s * 0.3), 0.13, 0.08)
	_prang(b, h + Vector3(0, 0.25, 0), 0.24, 0.48, 0.16, p.hot)


static func _greatshield(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0.44, 0.04, 0.14)
	var cc := Vector2(c.x, c.y)
	for s in [-1.0, 1.0]:
		_kranok(b, cc + Vector2(s * 0.3, 0.56), c.z - 0.02, 0.56, 0.34, -s * 0.5, -s, 0.12, NONE)
	_prang(b, c + Vector3(0, 0.8, -0.02), 0.14, 0.34, 0.12, NONE, 0.0, false)
	var rim := [0, 0.94, 0.22, 0.8, 0.42, 0.6, 0.54, 0.32, 0.56, 0.02, 0.46, -0.32, 0.26, -0.6, 0, -0.84, -0.26, -0.6, -0.46, -0.32, -0.56, 0.02, -0.54, 0.32, -0.42, 0.6, -0.22, 0.8]
	_slab(b, rim, c, 0.14, 0.04, GOLD)
	var field := ChaturGearArt._mw_scale(rim, Vector2(0.85, 0.87), Vector2(0, 0.04))
	_slab(b, ChaturGearArt._mw_grow(field, 0.03), c, 0.2, 0.0, p.glow, true)
	_slab(b, field, c, 0.22, 0.035, p.main)
	var e := c + Vector3(0, 0.06, 0)
	for s in [-1.0, 1.0]:
		var wing := _place([0.08, 0.06, 0.16, 0.24, 0.28, 0.36, 0.44, 0.46, 0.4, 0.3, 0.46, 0.24, 0.36, 0.14, 0.42, 0.06, 0.28, 0.0, 0.3, -0.1, 0.14, -0.06], Vector2.ZERO, Vector2.ONE, 0.0, s)
		_slab(b, ChaturGearArt._mw_grow(wing, 0.025), e, 0.27, 0.0, GOLD)
		_slab(b, wing, e, 0.31, 0.02, p.metal)
	_slab(b, [-0.12, -0.08, 0.12, -0.08, 0.1, -0.24, 0.05, -0.3, 0.07, -0.4, 0, -0.5, -0.07, -0.4, -0.05, -0.3, -0.1, -0.24], e, 0.28, 0.0, GOLD)
	_prang(b, e + Vector3(0, 0.15, 0), 0.1, 0.3, 0.28, NONE, 0.0, false, 0.0)
	_gem(b, p, e, 0.14, 0.36)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3(0.06, 0, 0), Vector3(0.09, 0.26, 0.09), Vector3(0, 0, 90))


static func _shield(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0, 0.09, 0.15)
	for k in 8:
		var a := TAU * k / 8.0 + PI / 8.0
		var root := Vector2(c.x, c.y) + Vector2(-sin(a), cos(a)) * 0.58
		_slab(b, _place(KRANOK, root, Vector2(0.42, 0.32), a), Vector3(0, 0, c.z - 0.02), 0.13, 0.03, GOLD)
	_slab(b, ChaturGearArt._mw_ngon(0.68, 16), c, 0.2, 0.04, GOLD)
	_slab(b, ChaturGearArt._mw_ngon(0.55, 16), c, 0.26, 0.03, p.main)
	for k in 4:
		var a := TAU * k / 4.0 + PI / 4.0
		var root := Vector2(c.x, c.y) + Vector2(-sin(a), cos(a)) * 0.1
		_slab(b, _place(KRANOK, root, Vector2(0.32, 0.36), a), Vector3(0, 0, c.z), 0.3, 0.02, GOLD)
	_gem(b, p, c, 0.17, 0.4)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3.ZERO, Vector3(0.09, 0.32, 0.09), Vector3(0, 0, 90))
