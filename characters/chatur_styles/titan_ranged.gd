class_name ChaturTitanRanged


static func build(b: Dictionary, p: Dictionary, kind: String, _cls: String) -> bool:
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


static func _slab(b: Dictionary, flat: Array, at: Vector3, thick: float, bevel: float, color: Color, glow := false, basis := Basis.IDENTITY) -> void:
	ChaturGearArt._mw_slab(b, flat, at, thick, bevel, color, glow, basis)


static func _plate(b: Dictionary, flat: Array, at: Vector3, thick: float, color: Color, rim: Color, d := 0.045, basis := Basis.IDENTITY) -> void:
	_slab(b, ChaturGearArt._mw_grow(flat, d), at, thick, minf(0.03, d * 0.6), rim, false, basis)
	_slab(b, flat, at, thick + 0.05, 0.025, color, false, basis)


static func _bolt(b: Dictionary, color: Color, at: Vector3, r: float, basis := Basis.IDENTITY) -> void:
	_slab(b, ChaturGearArt._mw_ngon(r, 6, 30.0), at, r * 0.9, r * 0.22, color, false, basis)


static func _ribbon(line: Array, hw: Array) -> Array:
	var pts: Array[Vector2] = []
	for i in range(0, line.size() - 1, 2):
		pts.append(Vector2(float(line[i]), float(line[i + 1])))
	var left := []
	var right := []
	for i in pts.size():
		var t := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var n := Vector2(-t.y, t.x) * float(hw[i])
		left.append_array([pts[i].x + n.x, pts[i].y + n.y])
		right = [pts[i].x - n.x, pts[i].y - n.y] + right
	return left + right


static func _flip(flat: Array, s: float) -> Array:
	var out := flat.duplicate()
	for i in range(1, out.size(), 2):
		out[i] = float(out[i]) * s
	return out


static func _moon(c: Vector3, r: float, w: float, deg: float, tip: float, steps: int) -> Array:
	var outer := []
	var inner := []
	for k in steps + 1:
		var a := lerpf(-deg, deg, float(k) / float(steps))
		var ra := deg_to_rad(a)
		var ri := r - (tip + (w - tip) * cos(a / deg * PI * 0.5))
		outer.append_array([c.x + cos(ra) * r, c.y + sin(ra) * r])
		inner = [c.x + cos(ra) * ri, c.y + sin(ra) * ri] + inner
	return outer + inner


static func _bow(b: Dictionary, p: Dictionary) -> void:
	_slab(b, [0.12, -0.86, 0.12, 0.86, -0.06, 0.96, -0.27, 0.64, -0.38, 0.22, -0.38, -0.22, -0.27, -0.64, -0.06, -0.96], Vector3.ZERO, 0.2, 0.035, p.dark)
	_slab(b, [0.0, 0.76, -0.22, 0.54, -0.33, 0.2, -0.33, -0.2, -0.22, -0.54, 0.0, -0.76], Vector3.ZERO, 0.27, 0.03, p.main)
	ChaturGearArt._mw_core(b, p, Vector3(-0.17, 0, 0), 0.11, 0.34)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3.ZERO, Vector3(0.22, 0.42, 0.22))
	for y in [-0.1, 0.0, 0.1]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, y, 0), Vector3(0.245, 0.05, 0.245))
	for y in [-0.25, 0.25]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.metal, Vector3(0, y, 0), Vector3(0.28, 0.08, 0.28))
	var line := [0.02, 0.9, -0.16, 1.16, -0.3, 1.44, -0.26, 1.72, -0.06, 1.9, 0.14, 1.96]
	var hw := [0.15, 0.145, 0.135, 0.115, 0.095, 0.08]
	var limb := _ribbon(line, hw)
	var inlay := _ribbon(line.slice(0, 10), [0.11, 0.107, 0.1, 0.083, 0.06])
	for s in [-1.0, 1.0]:
		_slab(b, _flip([0.12, 0.62, 0.14, 0.96, -0.08, 1.04, -0.24, 0.84, -0.2, 0.62], s), Vector3.ZERO, 0.26, 0.035, p.metal)
		_bolt(b, p.dark, Vector3(-0.05, s * 0.82, 0.13), 0.045)
		_slab(b, _flip(limb, s), Vector3.ZERO, 0.15, 0.03, p.metal)
		_slab(b, _flip(inlay, s), Vector3.ZERO, 0.21, 0.025, p.main)
		for i in [1, 2]:
			var at := Vector2(float(line[i * 2]), float(line[i * 2 + 1]))
			var t := (Vector2(float(line[i * 2 + 2]), float(line[i * 2 + 3])) - Vector2(float(line[i * 2 - 2]), float(line[i * 2 - 1]))).normalized()
			var n := Vector2(-t.y, t.x)
			var h := float(hw[i])
			var a0 := at + n * h * 0.7 - t * 0.13
			var a1 := at + n * h * 0.7 + t * 0.13
			var c0 := at + n * (h + 0.2) + t * 0.03
			var c1 := at + n * (h + 0.2) + t * 0.11
			_slab(b, _flip([a0.x, a0.y, c0.x, c0.y, c1.x, c1.y, a1.x, a1.y], s), Vector3.ZERO, 0.13, 0.03, p.dark)
		var cam := Vector3(0.16, s * 1.96, 0)
		_slab(b, ChaturGearArt._mw_ngon(0.14, 8, 22.5), cam, 0.2, 0.03, p.dark)
		ChaturGearArt._mw_band(b, cam, 0.16, 0.1, 0.24, 0.025, p.metal, false, Basis.IDENTITY, 4)
		_bolt(b, p.main, cam + Vector3(0, 0, 0.11), 0.05)
	ChaturGearArt._l(b, [0.3, 1.96, 0, 0.26, 0, 0, 0.3, -1.96, 0], 0.022, p.glow, true)


static func _staff(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.96, 1.42, 0.13, [-0.5, 0.36, 0.9])
	var up := Basis(Vector3.RIGHT, PI * 0.5)
	_slab(b, ChaturGearArt._mw_ngon(0.28, 6, 0.0), Vector3(0, 1.44, 0), 0.16, 0.035, p.metal, false, up)
	_slab(b, ChaturGearArt._mw_ngon(0.23, 6, 30.0), Vector3(0, 1.56, 0), 0.1, 0.02, p.dark, false, up)
	var fork := [-0.24, 1.58, 0.24, 1.58, 0.55, 1.84, 0.68, 2.3, 0.63, 2.8, 0.49, 3.1, 0.34, 2.8, 0.37, 2.3, 0.26, 2.02, -0.26, 2.02, -0.37, 2.3, -0.34, 2.8, -0.49, 3.1, -0.63, 2.8, -0.68, 2.3, -0.55, 1.84]
	_plate(b, ChaturGearArt._mw_scale(fork, Vector2(0.9, 0.5), Vector2(0, 1.58)), Vector3.ZERO, 0.13, p.main, p.metal, 0.05, Basis(Vector3.UP, PI * 0.5))
	_plate(b, fork, Vector3.ZERO, 0.13, p.main, p.metal, 0.05)
	for s in [-1.0, 1.0]:
		_slab(b, [s * 0.45, 1.95, s * 0.57, 2.3, s * 0.53, 2.78, s * 0.47, 2.76, s * 0.51, 2.3, s * 0.4, 1.99], Vector3.ZERO, 0.2, 0.0, p.glow, true)
		_bolt(b, p.metal, Vector3(s * 0.32, 1.8, 0.1), 0.05)
	ChaturGearArt._mw_band(b, Vector3(0, 2.06, 0), 0.4, 0.28, 0.12, 0.025, p.metal, false, up, 4)
	ChaturGearArt._crystal(b, Vector3(0, 2.5, 0), 0.5, 1.5, p.hot)
	ChaturGearArt._crystal(b, Vector3(0, 2.5, 0), 0.26, 1.1, p.glow, true, 0.0)


static func _wand(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.36, 0.74, 0.11, [0.5])
	var up := Basis(Vector3.RIGHT, PI * 0.5)
	_slab(b, ChaturGearArt._mw_ngon(0.2, 6, 0.0), Vector3(0, 0.8, 0), 0.1, 0.02, p.dark, false, up)
	_slab(b, ChaturGearArt._mw_ngon(0.25, 8, 22.5), Vector3(0, 1.12, 0), 0.56, 0.045, p.metal, false, up)
	var flange := [0.14, 0.86, 0.32, 0.9, 0.52, 1.0, 0.44, 1.1, 0.54, 1.22, 0.42, 1.32, 0.3, 1.42, 0.14, 1.44]
	for k in 4:
		_plate(b, flange, Vector3.ZERO, 0.11, p.main, p.dark, 0.04, Basis(Vector3.UP, PI * 0.25 + PI * 0.5 * k))
	ChaturGearArt._mw_core(b, p, Vector3(0, 1.12, 0.24), 0.1, 0.08, Basis.IDENTITY, true, 6)
	_bolt(b, p.main, Vector3(0, 1.12, -0.24), 0.1)
	_slab(b, ChaturGearArt._mw_ngon(0.21, 6, 0.0), Vector3(0, 1.44, 0), 0.08, 0.02, p.metal, false, up)
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.main, Vector3(0, 1.66, 0), Vector3(0.34, 0.4, 0.34), Vector3(0, 45, 0))


static func _lantern(b: Dictionary, p: Dictionary) -> void:
	ChaturGearArt._rw_haft(b, p, -0.92, 1.12, 0.12, [-0.48, 0.34, 0.76])
	var m := Vector3(0, 1.58, 0)
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.dark, m + Vector3(0, -0.5, 0), Vector3(0.62, 0.22, 0.62), Vector3(180, 45, 0))
	ChaturGearArt._p(b, MeshKit.box(), p.dark, m + Vector3(0, -0.4, 0), Vector3(0.5, 0.1, 0.5))
	ChaturGearArt._p(b, MeshKit.box(), p.metal, m + Vector3(0, -0.32, 0), Vector3(0.66, 0.08, 0.66))
	ChaturGearArt._p(b, MeshKit.box(), p.main, m + Vector3(0, -0.21, 0), Vector3(0.56, 0.14, 0.56))
	ChaturGearArt._p(b, MeshKit.box(), p.main, m + Vector3(0, 0.22, 0), Vector3(0.56, 0.1, 0.56))
	ChaturGearArt._p(b, MeshKit.sphere_low(), p.glow, m, Vector3(0.36, 0.38, 0.36), Vector3.ZERO, true)
	ChaturGearArt._flame(b, m + Vector3(0, -0.14, 0), 0.34, 0.2, 0.0, (p.glow as Color).lerp(Color.WHITE, 0.5), 1.0, 0.08)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			ChaturGearArt._p(b, MeshKit.box(), p.dark, m + Vector3(x * 0.25, 0.0, z * 0.25), Vector3(0.13, 0.56, 0.13))
	ChaturGearArt._p(b, MeshKit.box(), p.metal, m + Vector3(0, 0.3, 0), Vector3(0.76, 0.07, 0.76))
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.main, m + Vector3(0, 0.46, 0), Vector3(0.88, 0.26, 0.88), Vector3(0, 45, 0))
	ChaturGearArt._p(b, MeshKit.box(), p.metal, m + Vector3(0, 0.6, 0), Vector3(0.36, 0.06, 0.36))
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.dark, m + Vector3(0, 0.72, 0), Vector3(0.32, 0.2, 0.32), Vector3(0, 45, 0))
	ChaturGearArt._mw_band(b, m + Vector3(0, 0.92, 0), 0.12, 0.07, 0.06, 0.012, p.metal, false, Basis.IDENTITY, 4)
	var shield := [0.0, -0.36, 0.24, -0.32, 0.46, 0.08, 0.42, 0.52, 0.2, 0.38, 0.02, 0.32]
	for s in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, -s * 0.5)
		var at := m + Vector3(s * 0.3, 0.0, 0.0)
		_plate(b, ChaturGearArt._mw_scale(shield, Vector2(s, 1.0)), at, 0.1, p.main, p.metal, 0.045, turn)
		_bolt(b, p.metal, at + turn * Vector3(s * 0.15, -0.1, 0.08), 0.045, turn)
		_bolt(b, p.metal, at + turn * Vector3(s * 0.24, 0.22, 0.08), 0.045, turn)
		ChaturGearArt._p(b, MeshKit.box(), p.dark, m + Vector3(s * 0.31, 0.0, 0), Vector3(0.1, 0.5, 0.12))
		var tip := at + turn * Vector3(s * 0.42, 0.1, 0.0)
		ChaturGearArt._p(b, ChaturGearArt._pyr(), p.metal, tip + turn * Vector3(s * 0.1, 0.03, 0), Vector3(0.13, 0.22, 0.13), Vector3(0, rad_to_deg(-s * 0.5), -s * 74.0))


static func _lute(b: Dictionary, p: Dictionary) -> void:
	var body := [0.0, -0.04, 0.17, -0.07, 0.3, -0.18, 0.34, -0.34, 0.3, -0.5, 0.2, -0.64, 0.0, -0.72, -0.2, -0.64, -0.3, -0.5, -0.34, -0.34, -0.3, -0.18, -0.17, -0.07]
	for s in [-1.0, 1.0]:
		_plate(b, ChaturGearArt._mw_scale([0.22, -0.06, 0.4, 0.04, 0.6, 0.07, 0.84, 0.02, 0.64, -0.16, 0.32, -0.25], Vector2(s, 1.0)), Vector3(0, 0, -0.06), 0.06, p.main, p.metal, 0.035)
		_plate(b, ChaturGearArt._mw_scale([0.3, -0.35, 0.56, -0.35, 0.8, -0.54, 0.52, -0.53, 0.32, -0.56], Vector2(s, 1.0)), Vector3(0, 0, -0.06), 0.06, p.deep, p.metal, 0.035)
	_slab(b, ChaturGearArt._mw_scale(body, Vector2(0.94, 0.94), Vector2(0, -0.38)), Vector3(0, 0, -0.07), 0.12, 0.03, p.dark)
	_slab(b, ChaturGearArt._mw_grow(body, 0.05), Vector3.ZERO, 0.1, 0.03, p.metal)
	_slab(b, body, Vector3.ZERO, 0.13, 0.02, p.main)
	ChaturGearArt._mw_core(b, p, Vector3(0, -0.3, 0), 0.085, 0.17)
	_slab(b, [-0.2, -0.52, 0.2, -0.52, 0.18, -0.59, -0.18, -0.59], Vector3.ZERO, 0.18, 0.025, p.metal)
	ChaturGearArt._rw_bar(b, [0.0, -0.1, 0.06, 0.0, 0.38, 0.052], p.dark, 0.8, p.dark.lightened(0.22))
	ChaturGearArt._p(b, MeshKit.box(), p.metal, Vector3(0, -0.07, 0.0), Vector3(0.18, 0.08, 0.13))
	for y in [0.07, 0.15, 0.23, 0.3]:
		ChaturGearArt._p(b, MeshKit.box(), p.metal, Vector3(0, y, 0.044), Vector3(0.1, 0.01, 0.008))
	for k in 4:
		var x := (float(k) - 1.5) * 0.018
		ChaturGearArt._l(b, [x * 0.8, 0.36, 0.056, x * 1.8, -0.54, 0.11], 0.005, p.glow, true)
	_plate(b, [-0.1, 0.36, 0.1, 0.36, 0.15, 0.5, 0.21, 0.66, 0.08, 0.6, 0.0, 0.74, -0.08, 0.6, -0.21, 0.66, -0.15, 0.5], Vector3.ZERO, 0.08, p.main, p.metal, 0.035)
	for s in [-1.0, 1.0]:
		_bolt(b, p.metal, Vector3(s * 0.08, 0.46, 0.07), 0.032)
	_slab(b, ChaturGearArt._mw_ngon(0.075, 6, 0.0), Vector3(0, -0.75, 0), 0.08, 0.015, p.metal, false, Basis(Vector3.RIGHT, PI * 0.5))
	ChaturGearArt._spike(b, Vector3(0, -0.78, 0), Vector2(0, -1), 0.14, 0.12, p.metal)


static func _pistol(b: Dictionary, p: Dictionary) -> void:
	var mz := TwinPistols.MUZZLE
	_slab(b, [0.05, 0.08, -0.01, -0.18, -0.16, -0.18, -0.13, 0.1], Vector3.ZERO, 0.17, 0.025, p.dark)
	_slab(b, [0.01, 0.04, -0.03, -0.14, -0.13, -0.14, -0.11, 0.06], Vector3.ZERO, 0.2, 0.02, p.main)
	_slab(b, [-0.2, -0.16, 0.04, -0.16, 0.06, -0.22, 0.01, -0.3, -0.19, -0.3, -0.23, -0.22], Vector3.ZERO, 0.2, 0.03, p.metal)
	_bolt(b, p.dark, Vector3(-0.08, -0.23, 0.1), 0.035)
	ChaturGearArt._rw_bar(b, [0.04, 0.04, 0.022, 0.1, -0.06, 0.026, 0.22, -0.05, 0.022, 0.25, 0.04, 0.02], p.metal, 1.4)
	_slab(b, [-0.12, 0.02, 0.5, 0.02, 0.5, 0.29, -0.12, 0.29], Vector3.ZERO, 0.2, 0.03, p.dark)
	_slab(b, [-0.28, 0.22, -0.22, 0.42, 0.38, 0.42, 0.47, 0.34, 0.47, 0.22], Vector3.ZERO, 0.26, 0.035, p.main)
	_slab(b, [-0.16, 0.4, 0.34, 0.4, 0.3, 0.48, -0.1, 0.48], Vector3.ZERO, 0.1, 0.02, p.metal)
	_slab(b, [0.24, 0.46, 0.34, 0.46, 0.33, 0.54, 0.26, 0.52], Vector3.ZERO, 0.06, 0.01, p.metal)
	_slab(b, [-0.24, 0.28, -0.3, 0.32, -0.36, 0.44, -0.3, 0.46, -0.22, 0.38], Vector3.ZERO, 0.08, 0.015, p.metal)
	for z in [-1.0, 1.0]:
		ChaturGearArt._p(b, MeshKit.box(), p.glow, Vector3(0.33, 0.13, z * 0.126), Vector3(0.2, 0.026, 0.01), Vector3.ZERO, true)
	ChaturGearArt._mw_core(b, p, Vector3(-0.12, 0.32, 0), 0.055, 0.3)
	var along := Basis(Vector3.UP, PI * 0.5)
	_slab(b, ChaturGearArt._mw_ngon(0.175, 6, 0.0), Vector3(0.08, 0.1, 0), 0.22, 0.03, p.metal, false, along)
	_slab(b, ChaturGearArt._mw_ngon(0.19, 6, 0.0), Vector3(0.08, 0.1, 0), 0.035, 0.0, p.hot, true, along)
	_slab(b, [0.44, 0.0, mz.x, 0.0, mz.x, 0.32, 0.44, 0.32], Vector3.ZERO, 0.28, 0.035, p.metal)
	for x in [0.48, 0.53]:
		ChaturGearArt._p(b, MeshKit.box(), p.dark, Vector3(x, mz.y, 0), Vector3(0.03, 0.2, 0.3))
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark.darkened(0.5), Vector3(mz.x + 0.005, mz.y, 0), Vector3(0.13, 0.02, 0.13), Vector3(0, 0, 90))
	ChaturGearArt._rw_ring(b, Vector3(mz.x + 0.01, mz.y, 0), 0.08, 0.022, 1.0, p.hot, p.hot, Basis(Vector3.UP, PI * 0.5), true)


static func _crescent(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0.08, 0.0, 0.0)
	_slab(b, _moon(c, 0.55, 0.06, 108.0, 0.02, 12), Vector3.ZERO, 0.05, 0.0, p.glow, true)
	_slab(b, _moon(c, 0.52, 0.22, 112.0, 0.06, 12), Vector3.ZERO, 0.14, 0.035, p.metal)
	_slab(b, _moon(c, 0.465, 0.12, 98.0, 0.03, 12), Vector3.ZERO, 0.19, 0.025, p.main)
	for s in [-1.0, 1.0]:
		_slab(b, _flip([0.03, 0.1, 0.0, 0.18, 0.25, 0.35, 0.29, 0.27], s), Vector3.ZERO, 0.11, 0.025, p.dark)
	_slab(b, [0.17, -0.25, 0.23, -0.25, 0.23, 0.25, 0.17, 0.25], Vector3.ZERO, 0.08, 0.015, p.dark)
	ChaturGearArt._mw_core(b, p, Vector3(0.2, 0, 0), 0.075, 0.13)
	ChaturGearArt._rw_bar(b, [0.0, -0.14, 0.044, 0.0, 0.14, 0.044], p.dark, 1.0, p.dark.lightened(0.25))
	for k in 3:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, -0.07 + 0.07 * k, 0), Vector3(0.1, 0.03, 0.1))
	var up := Basis(Vector3.RIGHT, PI * 0.5)
	for s in [-1.0, 1.0]:
		_slab(b, ChaturGearArt._mw_ngon(0.075, 6, 0.0), Vector3(0, s * 0.17, 0), 0.07, 0.015, p.metal, false, up)
		ChaturGearArt._spike(b, Vector3(-0.01, s * 0.2, 0), Vector2(-0.35, s), 0.14, 0.1, p.metal)
