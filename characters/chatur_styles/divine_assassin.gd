class_name ChaturDivineAssassin

const NAMES := ["กริชวชิระ", "เขี้ยวราหู", "กริชปีกครุฑ"]

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const KEY := Vector3(-0.62, 0.5, 0.6)

const FEATHER := [0.0, 0.0, 0.34, 0.16, 0.42, 0.5, 0.3, 0.8, 0.0, 1.0, -0.22, 0.72, -0.3, 0.36, -0.2, 0.1]


static func build(b: Dictionary, p: Dictionary, kind: String, style: int) -> bool:
	if kind != "dagger":
		return false
	match style:
		4: _vajra_kris(b, p)
		5: _rahu_fang(b, p)
		6: _garuda_feather(b, p)
		_: return false
	return true


static func _energy(p: Dictionary) -> Dictionary:
	var base: Color = p.hot
	return {"base": base, "hi": p.glow, "deep": base.darkened(0.38)}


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


static func _blade(b: Dictionary, e: Dictionary, rows: Array) -> void:
	var cuts: Array = []
	for r in rows:
		cuts.append(_cut(r))
	for f in [1.0, -1.0]:
		for i in rows.size() - 1:
			var c0: Array = cuts[i]
			var c1: Array = cuts[i + 1]
			for j in 4:
				var out := Vector3((c0[j] + c0[j + 1]).x * 0.5 - float(rows[i][3]), 0, f * 2.0)
				_quad(b, e, _side(c0[j], f), _side(c0[j + 1], f), _side(c1[j + 1], f), _side(c1[j], f), out)
	var c0: Array = cuts[0]
	var mid := Vector3(float(rows[0][3]), float(rows[0][0]), 0)
	for f in [1.0, -1.0]:
		for j in 4:
			_tri(b, e, mid, _side(c0[j], f), _side(c0[j + 1], f), Vector3.DOWN)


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
	_slab(b, left + tip + right, Vector3.ZERO, d_max * 2.0 + proud * 2.0, proud * 0.8, (e.hi as Color).lerp(Color.WHITE, 0.4), true)


static func _outline(rows: Array) -> Array:
	var left := []
	var right := []
	for r in rows:
		left.append_array([float(r[1]), float(r[0])])
		right = [float(r[2]), float(r[0])] + right
	return left + right.slice(2)


static func _cut(r: Array) -> Array:
	var y := float(r[0])
	var xl := float(r[1])
	var xr := float(r[2])
	var xc := float(r[3])
	var d := float(r[4])
	return [Vector3(xl, y, 0), Vector3(lerpf(xc, xl, 0.5), y, d * 0.78), Vector3(xc, y, d), Vector3(lerpf(xc, xr, 0.5), y, d * 0.78), Vector3(xr, y, 0)]


static func _side(v: Vector3, f: float) -> Vector3:
	return Vector3(v.x, v.y, v.z * f)


static func _cgem(b: Dictionary, e: Dictionary, xf: Transform3D, rings: Array, sides := 6, turn := 0.0) -> void:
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
		var centre := xf * Vector3(0, (float(rings[i][0]) + float(rings[i + 1][0])) * 0.5, 0)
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


static func _gem(b: Dictionary, p: Dictionary, at: Vector3, r: float, thick: float, setting := true) -> void:
	if setting:
		_slab(b, ChaturGearArt._mw_ngon(r * 1.42, 10, 18.0), at, thick * 0.8, r * 0.16, GOLD)
	_slab(b, ChaturGearArt._mw_ngon(r, 10, 18.0), at, thick, r * 0.14, p.hot, true)
	_slab(b, ChaturGearArt._mw_ngon(r * 0.7, 8, 22.5), at, thick + r * 0.16, 0.0, p.glow, true)
	ChaturGearArt._mw_star(b, at, r * 0.82, (p.glow as Color).lerp(Color.WHITE, 0.55), true, 0.7, thick + r * 0.34)


static func _pommel(b: Dictionary, e: Dictionary, metal: Color) -> void:
	_slab(b, [0, -0.19, 0.16, -0.27, 0.11, -0.37, -0.11, -0.37, -0.16, -0.27], Vector3.ZERO, 0.21, 0.03, metal)
	_cgem(b, e, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -0.35, 0)), [[0, 0.09], [0.06, 0.1], [0.24, 0.0]], 4, 45.0)


static func _vajra_kris(b: Dictionary, p: Dictionary) -> void:
	var e := _energy(p)
	ChaturGearArt._grip(b, _gold(p), -0.22, 0.22, 0.15, 3)
	var rows := []
	var n := 12
	for i in n:
		var t := float(i) / float(n - 1)
		var half := lerpf(0.21, 0.11, t)
		var cx := 0.075 * sin(t * PI * 3.0) + 0.05 * t * t
		rows.append([lerpf(0.36, 1.56, t), cx - half, cx + half, cx, lerpf(0.12, 0.07, t)])
	rows.append([1.78, 0.16, 0.16, 0.16, 0.0])
	_slab(b, ChaturGearArt._mw_grow(_outline(rows), 0.028), Vector3.ZERO, 0.09, 0.0, GOLD)
	_blade(b, e, rows)
	_vein(b, e, rows, 0.04)
	var prong := [0.1, 0.0, 0.28, 0.04, 0.42, 0.16, 0.46, 0.34, 0.38, 0.52, 0.22, 0.64, 0.31, 0.46, 0.33, 0.32, 0.27, 0.19, 0.1, 0.12]
	for s in [-1.0, 1.0]:
		_slab(b, _place(prong, Vector2(0, 0.24), Vector2.ONE, 0.0, s), Vector3.ZERO, 0.17, 0.025, GOLD)
		_slab(b, _place(ChaturGearArt._mw_scale(prong, Vector2(0.84, 0.8), Vector2(0.3, 0.3)), Vector2(0, 0.24), Vector2.ONE, 0.0, s), Vector3.ZERO, 0.21, 0.0, p.main)
		_slab(b, _place(prong, Vector2(0, -0.2), Vector2(0.5, 0.5), PI, -s), Vector3.ZERO, 0.17, 0.02, GOLD)
	_slab(b, [-0.22, 0.2, -0.12, 0.15, 0.12, 0.15, 0.22, 0.2, 0.18, 0.38, -0.18, 0.38], Vector3.ZERO, 0.24, 0.03, GOLD)
	_gem(b, p, Vector3(0, 0.28, 0), 0.09, 0.28, false)
	_slab(b, [0, -0.19, 0.14, -0.25, 0.0, -0.31, -0.14, -0.25], Vector3.ZERO, 0.2, 0.02, GOLD_DK)
	_cgem(b, e, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -0.44, 0)), [[0, 0.07], [0.04, 0.075], [0.16, 0.0]], 4, 45.0)


static func _rahu_fang(b: Dictionary, p: Dictionary) -> void:
	var e := _energy(p)
	ChaturGearArt._grip(b, p, -0.22, 0.22, 0.15, 3)
	_pommel(b, e, p.metal)
	var c := Vector3(0, 0.36, 0)
	ChaturGearArt._mw_star(b, c, 0.46, GOLD_DK, false, 1.0, 0.12, 0.02, 0.2, Basis(Vector3.BACK, PI * 0.25))
	ChaturGearArt._mw_star(b, c, 0.4, GOLD, false, 1.0, 0.14, 0.02, 0.22)
	var rows := [[0.5, -0.17, 0.17, 0.0, 0.11], [0.72, -0.27, 0.13, -0.07, 0.13], [0.96, -0.3, 0.09, -0.1, 0.13], [1.2, -0.25, 0.1, -0.07, 0.12], [1.4, -0.12, 0.16, 0.02, 0.1], [1.56, 0.04, 0.27, 0.15, 0.08], [1.76, 0.44, 0.44, 0.44, 0.0]]
	var back := [0.0, 0.46, -0.24, 0.62, -0.335, 0.9, -0.315, 1.2, -0.185, 1.44, 0.04, 1.61, 0.42, 1.75, 0.06, 1.52, -0.1, 1.38, -0.2, 1.18, -0.23, 0.94, -0.17, 0.72]
	_slab(b, ChaturGearArt._mw_grow(back, 0.028), Vector3.ZERO, 0.12, 0.0, GOLD_DK)
	_slab(b, back, Vector3.ZERO, 0.17, 0.025, p.dark)
	_blade(b, e, rows)
	_vein(b, e, rows, 0.04)
	ChaturGearArt._mw_band(b, c, 0.27, 0.2, 0.24, 0.03, p.metal, false, Basis.IDENTITY, 10)
	_slab(b, ChaturGearArt._mw_ngon(0.205, 20), c, 0.22, 0.0, (p.glow as Color).lerp(Color.WHITE, 0.3), true)
	_slab(b, ChaturGearArt._mw_ngon(0.16, 20), c, 0.28, 0.02, p.dark)
	ChaturGearArt._mw_star(b, c, 0.1, (p.glow as Color).lerp(Color.WHITE, 0.55), true, 0.7, 0.34)


static func _garuda_feather(b: Dictionary, p: Dictionary) -> void:
	var e := _energy(p)
	ChaturGearArt._grip(b, _gold(p), -0.22, 0.22, 0.15, 3)
	_pommel(b, e, GOLD)
	for s in [-1.0, 1.0]:
		for k in 3:
			var root := Vector2(s * [0.12, 0.2, 0.25][k], [0.32, 0.36, 0.39][k])
			var ang: float = -s * [0.2, 0.52, 0.82][k]
			var length: float = [0.64, 0.5, 0.34][k]
			var z := -0.04 + 0.015 * k
			_slab(b, _place(FEATHER, root, Vector2(0.3, length), ang, s), Vector3(0, 0, z), 0.12, 0.025, GOLD if k != 1 else GOLD_DK)
			if k < 2:
				_slab(b, _place(ChaturGearArt._mw_scale(FEATHER, Vector2(0.5, 0.62), Vector2(0.04, 0.42)), root, Vector2(0.3, length), ang, s), Vector3(0, 0, z), 0.18, 0.0, p.main)
		_slab(b, ChaturGearArt._mirror([0.1, 0.22, 0.3, 0.3, 0.4, 0.42, 0.3, 0.46, 0.12, 0.44], s), Vector3.ZERO, 0.2, 0.0, GOLD)
	var right := [0.15, 0.36, 0.23, 0.62, 0.25, 0.9, 0.22, 1.1, 0.13, 1.05, 0.18, 1.3, 0.14, 1.48, 0.07, 1.44, 0.07, 1.62]
	var edge := right + [0.0, 1.84] + _reverse_mirror(right)
	_slab(b, edge, Vector3.ZERO, 0.13, 0.03, p.metal)
	_slab(b, ChaturGearArt._mw_scale(edge, Vector2(0.62, 0.9), Vector2(0, 0.36)), Vector3.ZERO, 0.18, 0.025, p.main)
	_slab(b, [-0.035, 0.42, 0.035, 0.42, 0.02, 1.4, 0.0, 1.6, -0.02, 1.4], Vector3.ZERO, 0.22, 0.008, (p.glow as Color).lerp(Color.WHITE, 0.4), true)
	_slab(b, [-0.24, 0.24, -0.12, 0.18, 0.12, 0.18, 0.24, 0.24, 0.18, 0.42, -0.18, 0.42], Vector3.ZERO, 0.22, 0.03, GOLD)
	_gem(b, p, Vector3(0, 0.32, 0), 0.1, 0.28, false)


static func _reverse_mirror(flat: Array) -> Array:
	var out := []
	for i in range(flat.size() - 2, -1, -2):
		out.append_array([-float(flat[i]), float(flat[i + 1])])
	return out
