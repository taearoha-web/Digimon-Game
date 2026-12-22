class_name ChaturRoyalRanged

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const KRANOK := [-0.42, 0.0, 0.42, 0.0, 0.54, 0.22, 0.3, 0.42, 0.38, 0.6, 0.08, 0.74, -0.2, 1.04, -0.16, 0.8, -0.32, 0.64, -0.46, 0.4, -0.5, 0.18]

const NAGA := [-0.14, -0.16, 0.18, -0.17, 0.42, -0.12, 0.64, -0.08, 0.42, 0.0, 0.66, 0.1, 0.64, 0.22, 0.46, 0.2, 0.3, 0.29, 0.1, 0.31, -0.1, 0.25, -0.2, 0.06]


static func build(b: Dictionary, p: Dictionary, kind: String, cls: String) -> bool:
	var g := _gold(cls)
	g["alt"] = (p.main as Color).darkened(0.16) if cls != "priest" else Color("fff0b4")
	match kind:
		"bow": _bow(b, p, g)
		"staff": _staff(b, p, g)
		"wand": _wand(b, p, g)
		"lantern": _lantern(b, p, g)
		"lute": _lute(b, p, g)
		"pistol": _pistol(b, p, g)
		"crescent": _crescent(b, p, g)
		_: return false
	return true


static func _gold(cls: String) -> Dictionary:
	if cls == "priest":
		return {"gold": ChaturGearArt.PLATINUM, "dk": GOLD_DK}
	return {"gold": GOLD, "dk": GOLD_DK}


static func _bow(b: Dictionary, p: Dictionary, g: Dictionary) -> void:
	var gold: Color = g.gold
	ChaturGearArt._rw_bar(b, [0.0, -0.8, 0.085, 0.0, -0.3, 0.105, 0.0, 0.3, 0.105, 0.0, 0.8, 0.085], p.main, 1.0, gold)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3.ZERO, Vector3(0.23, 0.34, 0.23))
	for y in [-0.21, 0.21]:
		ChaturGearArt._p(b, MeshKit.cylinder(), gold, Vector3(0, y, 0), Vector3(0.27, 0.08, 0.27))
	var seal := [0.05, 0.6, -0.14, 0.52, -0.3, 0.34, -0.43, 0.14, -0.54, 0.0, -0.43, -0.14, -0.3, -0.34, -0.14, -0.52, 0.05, -0.6]
	ChaturGearArt._mw_slab(b, seal, Vector3(0, 0, -0.01), 0.15, 0.03, gold)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(seal, Vector2(0.74, 0.78), Vector2(-0.22, 0)), Vector3(0, 0, -0.01), 0.2, 0.02, p.main)
	ChaturGearArt._mw_band(b, Vector3(-0.22, 0, 0), 0.2, 0.135, 0.24, 0.025, gold, false, Basis.IDENTITY, 6)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.14, 8, 22.5), Vector3(-0.22, 0, 0), 0.22, 0.0, p.hot, true)
	ChaturGearArt._crystal(b, Vector3(-0.22, 0, 0), 0.22, 0.4, p.glow, true, 0.0)
	for s in [-1.0, 1.0]:
		var limb := [-0.03, 0.62, 0.15, -0.15, 0.88, 0.155, -0.26, 1.14, 0.145, -0.3, 1.4, 0.13, -0.24, 1.62, 0.11, -0.1, 1.78, 0.09, 0.06, 1.86, 0.075]
		for i in range(1, limb.size(), 3):
			limb[i] = float(limb[i]) * s
		ChaturGearArt._rw_bar(b, limb, p.main, 0.9, gold)
		for k in 3:
			var root := Vector2(-0.2 - 0.05 * k, s * (0.74 + 0.27 * k))
			var way := 0.66 - 0.12 * k
			_kranok(b, Vector3(root.x, root.y, -0.03), 0.62 - 0.08 * k, 0.38 - 0.04 * k, way if s > 0.0 else PI - way, p.main if k != 1 else g.alt, gold, 0.09, s)
		_naga(b, p, g, Vector3(0.02, s * 1.82, 0), 0.6, 0.3 if s > 0.0 else PI - 0.3, s, 0.15)
	ChaturGearArt._l(b, [0.31, -1.8, 0, 0.24, 0, 0, 0.31, 1.8, 0], 0.024, p.glow, true)


static func _staff(b: Dictionary, p: Dictionary, g: Dictionary) -> void:
	var gold: Color = g.gold
	_haft(b, p, g, -0.96, 1.42, 0.12, [-0.5, 0.36, 0.9])
	_lotus(b, p, g, Vector3(0, 1.43, 0), 0.34, 0.28)
	var arch := [0.0, 3.06, 0.08]
	var side := [0.14, 2.98, 0.085, 0.34, 2.78, 0.09, 0.5, 2.5, 0.095, 0.56, 2.18, 0.1, 0.48, 1.9, 0.095, 0.3, 1.7, 0.09, 0.12, 1.62, 0.085]
	var path: Array = []
	for i in range(side.size() - 3, -1, -3):
		path.append_array([-float(side[i]), side[i + 1], side[i + 2]])
	path.append_array(arch)
	path.append_array(side)
	ChaturGearArt._rw_bar(b, path, p.main, 1.2, gold)
	ChaturGearArt._rw_bar(b, path, p.main, 1.2, gold, Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3(0.84, 1.0, 0.84)), Vector3.ZERO))
	for s in [-1.0, 1.0]:
		_kranok(b, Vector3(s * 0.5, 1.96, -0.02), 0.32, 0.26, -s * 1.45, p.main, gold, 0.09, s)
		_kranok(b, Vector3(s * 0.55, 2.3, -0.02), 0.36, 0.28, -s * 1.05, g.alt, gold, 0.09, s)
		_kranok(b, Vector3(s * 0.42, 2.66, -0.02), 0.34, 0.26, -s * 0.62, p.main, gold, 0.09, s)
	ChaturGearArt._crystal(b, Vector3(0, 2.3, 0), 0.5, 1.12, p.hot)
	ChaturGearArt._crystal(b, Vector3(0, 2.3, 0), 0.22, 0.76, p.glow, true, 0.0)
	_prang(b, p, g, Vector3(0, 3.0, 0), 0.24, 0.5)


static func _wand(b: Dictionary, p: Dictionary, g: Dictionary) -> void:
	var gold: Color = g.gold
	_haft(b, p, g, -0.34, 0.72, 0.1, [0.5])
	_lotus(b, p, g, Vector3(0, 0.74, 0), 0.26, 0.2)
	var c := Vector3(0, 1.18, 0)
	for k in 8:
		var a := TAU * k / 8.0
		var long := k % 2 == 0
		var root := c + Vector3(-sin(a), cos(a), 0) * 0.24
		_kranok(b, root + Vector3(0, 0, -0.01), 0.3 if long else 0.22, 0.2 if long else 0.17, a, (p.main as Color).lightened(0.2) if long else g.alt, gold, 0.08, 1.0, long)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.3, 16), c, 0.15, 0.03, gold)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.23, 16), c, 0.19, 0.02, p.main)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.165, 12), c, 0.23, 0.015, p.hot, true)
	ChaturGearArt._mw_star(b, c, 0.13, (p.glow as Color).lerp(Color.WHITE, 0.5), true, 0.7, 0.28)
	_prang(b, p, g, c + Vector3(0, 0.26, 0), 0.2, 0.46)


static func _lantern(b: Dictionary, p: Dictionary, g: Dictionary) -> void:
	var gold: Color = g.gold
	_haft(b, p, g, -0.92, 1.14, 0.11, [0.76])
	_lotus(b, p, g, Vector3(0, 1.14, 0), 0.3, 0.2)
	for s in [-1.0, 1.0]:
		var body := [s * 0.1, 1.24, 0.075, s * 0.36, 1.27, 0.09, s * 0.54, 1.46, 0.09, s * 0.56, 1.72, 0.085, s * 0.46, 1.96, 0.08, s * 0.44, 2.12, 0.075]
		ChaturGearArt._rw_bar(b, body, p.main, 1.0, gold)
		_naga(b, p, g, Vector3(s * 0.43, 2.12, 0), 0.58, s * 0.4, s, 0.16)
	var m := Vector3(0, 1.62, 0)
	ChaturGearArt._p(b, MeshKit.box(), gold, m + Vector3(0, -0.27, 0), Vector3(0.48, 0.08, 0.48))
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			ChaturGearArt._p(b, MeshKit.box(), gold, m + Vector3(x * 0.18, -0.02, z * 0.18), Vector3(0.08, 0.42, 0.08))
	ChaturGearArt._crystal(b, m + Vector3(0, -0.02, 0), 0.3, 0.42, p.hot, true)
	ChaturGearArt._flame(b, m + Vector3(0, -0.12, 0), 0.32, 0.18, 0.0, p.glow, 1.0, 0.07)
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.main, m + Vector3(0, 0.31, 0), Vector3(0.76, 0.24, 0.76), Vector3(0, 45, 0))
	ChaturGearArt._p(b, MeshKit.box(), gold, m + Vector3(0, 0.21, 0), Vector3(0.52, 0.06, 0.52))
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.deep, m + Vector3(0, 0.48, 0), Vector3(0.46, 0.2, 0.46), Vector3(0, 45, 0))
	ChaturGearArt._p(b, MeshKit.box(), gold, m + Vector3(0, 0.4, 0), Vector3(0.32, 0.05, 0.32))
	_prang(b, p, g, m + Vector3(0, 0.5, 0), 0.16, 0.36)


static func _lute(b: Dictionary, p: Dictionary, g: Dictionary) -> void:
	var gold: Color = g.gold
	var face := 0.065
	var rose := Vector3(0, -0.3, 0.068)
	var body := [0.0, -0.04, 0.17, -0.07, 0.28, -0.15, 0.33, -0.28, 0.31, -0.44, 0.22, -0.58, 0.1, -0.7, 0.0, -0.8, -0.1, -0.7, -0.22, -0.58, -0.31, -0.44, -0.33, -0.28, -0.28, -0.15, -0.17, -0.07]
	for s in [-1.0, 1.0]:
		_kranok(b, Vector3(s * 0.24, -0.16, -0.04), 0.52, 0.32, -s * 0.85, p.main, gold, 0.08, s)
		_kranok(b, Vector3(s * 0.29, -0.38, -0.06), 0.42, 0.28, -s * 1.7, g.alt, gold, 0.08, s)
	ChaturGearArt._p(b, MeshKit.hemisphere(), (p.deep as Color).darkened(0.25), Vector3(0, -0.4, -0.03), Vector3(0.6, 0.7, 0.62), Vector3(-90, 0, 0))
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(body, 0.06), Vector3(0, 0, 0.0), 0.1, 0.02, gold)
	ChaturGearArt._mw_slab(b, body, Vector3(0, 0, 0.0), 0.13, 0.0, p.main)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(body, Vector2(0.6, 0.42), Vector2(0, -0.62)), Vector3(0, 0, 0.0), 0.136, 0.0, g.alt)
	ChaturGearArt._rw_bar(b, [0.0, -0.1, 0.06, 0.0, 0.38, 0.054], p.deep, 0.8, gold)
	ChaturGearArt._p(b, MeshKit.box(), gold, Vector3(0, -0.07, 0.0), Vector3(0.18, 0.08, 0.13))
	ChaturGearArt._p(b, MeshKit.box(), gold, Vector3(0, 0.37, 0.0), Vector3(0.15, 0.05, 0.12))
	for y in [0.07, 0.15, 0.23, 0.3]:
		ChaturGearArt._p(b, MeshKit.box(), g.dk, Vector3(0, y, 0.044), Vector3(0.1, 0.012, 0.008))
	_naga(b, p, g, Vector3(-0.06, 0.42, 0), 0.5, 0.75, 1.0, 0.13)
	for s in [-1.0, 1.0]:
		ChaturGearArt._p(b, MeshKit.sphere_low(), gold, Vector3(s * 0.12, 0.44, 0.0), Vector3(0.07, 0.07, 0.07))
	ChaturGearArt._p(b, MeshKit.cylinder(), p.hot, rose, Vector3(0.18, 0.006, 0.18), Vector3(90, 0, 0), true)
	ChaturGearArt._rw_ring(b, rose + Vector3(0, 0, 0.006), 0.105, 0.032, 1.0, gold, g.dk, Basis.IDENTITY, false, 12)
	ChaturGearArt._rw_star(b, rose + Vector3(0, 0, 0.01), 0.08, gold, false, 0.012)
	ChaturGearArt._p(b, MeshKit.box(), gold, Vector3(0, -0.6, face + 0.02), Vector3(0.18, 0.035, 0.03))
	for k in 4:
		var x := (float(k) - 1.5) * 0.016
		ChaturGearArt._l(b, [x * 0.8, 0.37, 0.058, x * 1.8, -0.6, face + 0.03], 0.005, p.glow, true)
	ChaturGearArt._crystal(b, Vector3(0, -0.86, 0.0), 0.11, 0.18, p.hot)


static func _pistol(b: Dictionary, p: Dictionary, g: Dictionary) -> void:
	var gold: Color = g.gold
	var mz := TwinPistols.MUZZLE
	ChaturGearArt._rw_bar(b, [-0.03, 0.1, 0.078, -0.05, -0.1, 0.074, -0.085, -0.22, 0.07], p.deep, 0.9, g.dk)
	for side in [-1.0, 1.0]:
		ChaturGearArt._rw_plate(b, [-0.015, 0.05, -0.08, -0.19, -0.11, -0.16, -0.055, 0.04], Vector3(0, 0, side * 0.066), 0.014, p.main, gold, 0.012)
	_kranok(b, Vector3(-0.08, -0.2, 0), 0.2, 0.17, PI - 0.7, p.main, gold, 0.11, -1.0)
	ChaturGearArt._rw_bar(b, [0.04, 0.04, 0.022, 0.11, -0.05, 0.025, 0.21, -0.04, 0.022, 0.24, 0.04, 0.02], gold, 1.4)
	ChaturGearArt._rw_bar(b, [-0.2, 0.21, 0.1, -0.02, 0.215, 0.13, 0.36, 0.215, 0.13, 0.42, 0.205, 0.12], p.main, 0.9, gold)
	ChaturGearArt._rw_bar(b, [-0.08, 0.06, 0.07, 0.44, 0.06, 0.07], p.deep, 1.2, g.dk)
	ChaturGearArt._p(b, MeshKit.cylinder(), gold, Vector3(0.07, 0.12, 0), Vector3(0.28, 0.17, 0.28), Vector3(0, 0, 90))
	for k in 6:
		var a := TAU * k / 6.0 + PI / 6.0
		ChaturGearArt._p(b, MeshKit.sphere_low(), p.hot, Vector3(0.07, 0.12 + cos(a) * 0.128, sin(a) * 0.128), Vector3(0.15, 0.055, 0.055), Vector3.ZERO, true)
	for k in 2:
		_kranok(b, Vector3(0.22 - 0.22 * k, 0.3, 0), 0.3 - 0.04 * k, 0.24, 1.2, p.main if k == 0 else g.alt, gold, 0.07)
	_naga(b, p, g, Vector3(0.27, mz.y - 0.01, 0), 0.5, 0.0, 1.0, 0.24)
	ChaturGearArt._p(b, MeshKit.cylinder(), (p.dark as Color).darkened(0.5), Vector3(mz.x - 0.01, mz.y, 0), Vector3(0.13, 0.03, 0.13), Vector3(0, 0, 90))
	ChaturGearArt._rw_ring(b, Vector3(mz.x, mz.y, 0), 0.075, 0.026, 1.0, p.hot, p.hot, Basis(Vector3.UP, PI * 0.5), true, 10)
	ChaturGearArt._rw_bar(b, [-0.18, 0.23, 0.045, -0.25, 0.31, 0.028, -0.23, 0.36, 0.01], gold, 1.0)
	for side in [-1.0, 1.0]:
		ChaturGearArt._rw_bar(b, [0.0, 0.21, 0.024, 0.34, 0.21, 0.024], p.glow, 0.6, Color(0, 0, 0, 0), Transform3D(Basis.IDENTITY, Vector3(0, 0, side * 0.118)), true)


static func _crescent(b: Dictionary, p: Dictionary, g: Dictionary) -> void:
	var gold: Color = g.gold
	var c := Vector3(0.08, 0.0, 0.0)
	var radius := 0.5
	var sweep := 112.0
	ChaturGearArt._p(b, TwinCrescents.crescent_mesh(0.46, sweep, 28), p.main, c, Vector3(radius, radius, 0.15))
	ChaturGearArt._p(b, TwinCrescents.crescent_mesh(0.3, sweep * 0.92, 24), gold, c + Vector3(-0.02, 0, 0), Vector3(radius * 0.8, radius * 0.8, 0.19))
	ChaturGearArt._p(b, TwinCrescents.crescent_mesh(0.34, sweep * 0.84, 22), g.alt, c + Vector3(-0.03, 0, 0), Vector3(radius * 0.7, radius * 0.7, 0.21))
	ChaturGearArt._p(b, TwinCrescents.crescent_mesh(0.06, sweep * 0.98, 28), p.glow, c, Vector3(radius * 1.02, radius * 1.02, 0.05), Vector3.ZERO, true)
	ChaturGearArt._rw_bar(b, [0.0, -0.13, 0.042, 0.0, 0.13, 0.042], p.deep, 1.0, g.dk)
	for k in 3:
		ChaturGearArt._p(b, MeshKit.cylinder(), gold, Vector3(0, -0.07 + 0.07 * k, 0), Vector3(0.1, 0.03, 0.1))
	var hu := deg_to_rad(sweep * 0.97)
	for s in [1.0, -1.0]:
		_prang(b, p, g, Vector3(0, s * 0.13, 0), 0.1, 0.16 * s)
		var a := -1.0 if s > 0.0 else PI + 1.0
		_kranok(b, Vector3(0.0, s * 0.12, 0), 0.3, 0.17, a, p.main, gold, 0.07, s)
		var tip := c + Vector3(cos(hu), s * sin(hu), 0) * radius * 0.86
		_kranok(b, tip, 0.2, 0.15, hu - 0.95 if s > 0.0 else PI - (hu - 0.95), p.main, gold, 0.08, s)
	ChaturGearArt._rw_ring(b, Vector3(0.2, 0, 0), 0.08, 0.028, 1.4, gold, g.dk, Basis.IDENTITY, false, 12)
	ChaturGearArt._p(b, MeshKit.sphere_low(), p.glow, Vector3(0.2, 0, 0), Vector3(0.14, 0.14, 0.11), Vector3.ZERO, true)


static func _xf(flat: Array, at: Vector2, angle: float, k: Vector2, flip := 1.0) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		var q := Vector2(float(flat[i]) * k.x * flip, float(flat[i + 1]) * k.y).rotated(angle)
		out.append_array([at.x + q.x, at.y + q.y])
	return out


static func _kranok(b: Dictionary, root: Vector3, length: float, width: float, angle: float, inlay: Color, gold: Color, thick: float, flip := 1.0, bevel := true) -> void:
	var shape := _xf(KRANOK, Vector2(root.x, root.y), angle, Vector2(width, length), flip)
	var rim := minf(width, length) * 0.13
	var at := Vector3(0, 0, root.z)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(shape, rim), at, thick, rim * 0.45 if bevel else 0.0, gold)
	ChaturGearArt._mw_slab(b, shape, at, thick + 0.035, 0.0, inlay)


static func _naga(b: Dictionary, p: Dictionary, g: Dictionary, at: Vector3, k: float, angle: float, flip: float, thick: float) -> void:
	var gold: Color = g.gold
	var o := Vector2(at.x, at.y)
	var head := _xf(NAGA, o, angle, Vector2(k, k), flip)
	var crest := [[0.04, 0.24, 0.56, 0.4, 1.0], [-0.14, 0.1, 0.46, 0.36, 1.7]]
	for i in crest.size():
		var c: Array = crest[i]
		var r := o + Vector2(float(c[0]) * flip, float(c[1])).rotated(angle) * k
		_kranok(b, Vector3(r.x, r.y, at.z - 0.01), float(c[2]) * k, float(c[3]) * k, angle + float(c[4]) * flip, gold if i == 0 else (gold as Color).darkened(0.08), g.dk, thick * 0.7, flip)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(head, k * 0.06), Vector3(0, 0, at.z), thick, k * 0.025, gold)
	ChaturGearArt._mw_slab(b, head, Vector3(0, 0, at.z), thick + 0.03, 0.0, p.main)
	var eye := o + Vector2(0.3 * flip, 0.17).rotated(angle) * k
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.glow, Vector3(eye.x, eye.y, at.z), Vector3(k * 0.16, k * 0.14, thick + 0.05), Vector3(90, 0, 0), true)


static func _prang(b: Dictionary, p: Dictionary, g: Dictionary, at: Vector3, w: float, h: float) -> void:
	var up := signf(h)
	var tall := absf(h)
	var y := 0.0
	var widths := [1.0, 0.86, 0.7, 0.52]
	for i in widths.size():
		var hh := tall * (0.14 if i == 0 else 0.11)
		var ww: float = w * float(widths[i])
		ChaturGearArt._p(b, MeshKit.box(), g.gold if i % 2 == 0 else p.main, at + Vector3(0, (y + hh * 0.5) * up, 0), Vector3(ww, hh, ww), Vector3(0, 45, 0))
		y += hh
	ChaturGearArt._p(b, ChaturGearArt._pyr(), g.gold, at + Vector3(0, (y + tall * 0.25) * up, 0), Vector3(w * 0.46, tall * 0.5, w * 0.46), Vector3(0 if up > 0.0 else 180, 45, 0))
	ChaturGearArt._crystal(b, at + Vector3(0, (y + tall * 0.1) * up, 0), w * 0.36, tall * 0.2, p.hot)


static func _lotus(b: Dictionary, p: Dictionary, g: Dictionary, at: Vector3, r: float, h: float) -> void:
	ChaturGearArt._p(b, MeshKit.cylinder(), p.main, at + Vector3(0, 0.04, 0), Vector3(r * 1.1, 0.1, r * 1.1))
	ChaturGearArt._p(b, MeshKit.cone(), g.gold, at + Vector3(0, h * 0.5 + 0.06, 0), Vector3(r * 1.9, h, r * 1.9), Vector3(180, 0, 0))
	ChaturGearArt._p(b, MeshKit.cylinder(), g.dk, at + Vector3(0, h + 0.06, 0), Vector3(r * 1.85, 0.05, r * 1.85))


static func _haft(b: Dictionary, p: Dictionary, g: Dictionary, bottom: float, top: float, half: float, bands: Array) -> void:
	ChaturGearArt._rw_bar(b, [0.0, bottom, half, 0.0, top, half], p.deep, 1.0, p.main)
	ChaturGearArt._p(b, MeshKit.cylinder(), (p.deep as Color).darkened(0.2), Vector3.ZERO, Vector3(half * 2.1, 0.42, half * 2.1))
	for y in [-0.08, 0.08]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, y, 0), Vector3(half * 2.3, 0.07, half * 2.3))
	for y in [-0.25, 0.25] + bands:
		ChaturGearArt._p(b, MeshKit.cylinder(), g.gold, Vector3(0, y, 0), Vector3(half * 2.8, 0.12, half * 2.8))
	ChaturGearArt._p(b, MeshKit.cylinder(), g.gold, Vector3(0, bottom + 0.03, 0), Vector3(half * 3.0, 0.12, half * 3.0))
	ChaturGearArt._p(b, ChaturGearArt._pyr(), g.gold, Vector3(0, bottom - 0.12, 0), Vector3(half * 2.0, 0.3, half * 2.0), Vector3(180, 45, 0))
