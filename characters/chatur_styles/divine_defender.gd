class_name ChaturDivineDefender

const NAMES := ["โล่สุริยเทพ", "โล่ปีกครุฑเทพ", "โล่จตุโลกบาล"]

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const C := Vector3(0.44, 0.04, 0.14)

const KEY := Vector3(-0.62, 0.5, 0.6)

const KITE := [-0.5, 0.62, -0.22, 0.7, 0, 0.92, 0.22, 0.7, 0.5, 0.62, 0.53, 0.08, 0.37, -0.42, 0, -0.8, -0.37, -0.42, -0.53, 0.08]


static func build(b: Dictionary, p: Dictionary, kind: String, style: int) -> bool:
	if kind != "greatshield":
		return false
	var e := _energy(p)
	match style:
		4: _suriya(b, p, e)
		5: _garuda(b, p, e)
		6: _lokaban(b, p, e)
		_: return false
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3(0.06, 0, 0), Vector3(0.09, 0.26, 0.09), Vector3(0, 0, 90))
	return true


static func _energy(p: Dictionary) -> Dictionary:
	var base := (p.glow as Color).lerp(Color("3d9bff"), 0.45)
	return {"base": base, "hi": (p.glow as Color).lightened(0.55), "deep": base.darkened(0.38)}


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


static func _field(b: Dictionary, e: Dictionary, outline: Array, heart: Vector2, tiers: Array, apex: float) -> void:
	var n := outline.size() / 2
	var loops: Array = []
	for t in tiers:
		var loop: Array[Vector3] = []
		for i in n:
			var q := heart.lerp(Vector2(float(outline[i * 2]), float(outline[i * 2 + 1])), float(t[0]))
			loop.append(C + Vector3(q.x, q.y, float(t[1])))
		loops.append(loop)
	var last: Array[Vector3] = loops[loops.size() - 1]
	var tip := C + Vector3(heart.x, heart.y, apex if apex >= 0.0 else float(tiers[tiers.size() - 1][1]))
	for i in n:
		var j := (i + 1) % n
		var mid := Vector2(float(outline[i * 2]) + float(outline[j * 2]), float(outline[i * 2 + 1]) + float(outline[j * 2 + 1])) * 0.5 - heart
		var out := Vector3(mid.x, mid.y, 0).normalized() * 0.4 + Vector3(0, 0, 1)
		for k in loops.size() - 1:
			var l0: Array[Vector3] = loops[k]
			var l1: Array[Vector3] = loops[k + 1]
			_quad(b, e, l0[i], l0[j], l1[j], l1[i], out)
		_tri(b, e, last[i], last[j], tip, out + Vector3(0, 0, 1))


static func _gem(b: Dictionary, e: Dictionary, xf: Transform3D, rings: Array, sides := 6, turn := 0.0) -> void:
	var loops: Array = []
	for r in rings:
		var loop: Array[Vector3] = []
		for k in sides:
			var a := TAU * float(k) / float(sides) + deg_to_rad(turn)
			loop.append(xf * Vector3(cos(a) * float(r[1]), float(r[0]), sin(a) * float(r[1])))
		loops.append(loop)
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


static func _shard(b: Dictionary, e: Dictionary, at: Vector3, angle: float, length: float, width: float, flat := 0.55, high := 0.6) -> void:
	var basis := Basis(Vector3.BACK, deg_to_rad(angle)) * Basis.from_scale(Vector3(width, length, width * flat))
	_gem(b, e, Transform3D(basis, at), [[-0.5, 0.0], [high - 0.5, 0.5], [0.5, 0.0]], 4)


static func _slab(b: Dictionary, flat: Array, z: float, thick: float, bevel: float, color: Color, glow := false) -> void:
	ChaturGearArt._mw_slab(b, flat, C + Vector3(0, 0, z), thick, bevel, color, glow)


static func _place(flat: Array, origin: Vector2, size: Vector2, angle := 0.0, mirror := 1.0) -> Array:
	var out := []
	var c := cos(angle)
	var s := sin(angle)
	for i in range(0, flat.size() - 1, 2):
		var x := float(flat[i]) * mirror * size.x
		var y := float(flat[i + 1]) * size.y
		out.append_array([origin.x + x * c - y * s, origin.y + x * s + y * c])
	return out


static func _core(b: Dictionary, p: Dictionary, at: Vector3, r: float, thick: float) -> void:
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(r * 1.42, 10, 18.0), at, thick * 0.8, r * 0.16, GOLD)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(r, 10, 18.0), at, thick, r * 0.14, p.hot, true)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(r * 0.7, 8, 22.5), at, thick + r * 0.16, 0.0, p.glow, true)
	ChaturGearArt._mw_star(b, at, r * 0.82, (p.glow as Color).lerp(Color.WHITE, 0.55), true, 0.7, thick + r * 0.34, 0.0, 0.2)


static func _sunburst(n: int, r_out: float, r_in: float) -> Array:
	var out := []
	for k in n * 2:
		var a := PI * float(k) / float(n)
		var r := r_out if k % 2 == 0 else r_in
		out.append_array([-sin(a) * r, cos(a) * r])
	return out


static func _suriya(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	var sun := Vector2(0, 0.28)
	var r := 0.45
	var drop := []
	for k in 13:
		var a := deg_to_rad(-118.0 + 236.0 * float(k) / 12.0)
		drop.append_array([sun.x - sin(a) * r, sun.y + cos(a) * r])
	drop.append_array([0.0, -0.72])
	for k in 9:
		var a := deg_to_rad(-64.0 + 16.0 * k)
		var dir := Vector3(-sin(a), cos(a), 0)
		var at := C + Vector3(sun.x, sun.y, -0.02) + dir * (r + 0.02)
		if k % 2 == 0:
			var length: float = [0.18, 0.3, 0.38, 0.3, 0.18][k / 2]
			_shard(b, e, at + dir * length * 0.5, rad_to_deg(a), length + 0.06, 0.19 if k == 4 else 0.17, 0.6, 0.36)
		else:
			var length := 0.26 if k in [3, 5] else 0.2
			ChaturGearArt._mw_slab(b, _place([-0.09, -0.05, 0.09, -0.05, 0.0, length], Vector2.ZERO, Vector2.ONE, a), at, 0.08, 0.015, GOLD)
	_slab(b, ChaturGearArt._mw_grow(drop, 0.055), -0.02, 0.1, 0.025, GOLD)
	_slab(b, ChaturGearArt._mw_grow(drop, 0.036), -0.01, 0.12, 0.0, e.hi, true)
	_slab(b, ChaturGearArt._mw_grow(drop, 0.016), 0, 0.13, 0.025, p.metal)
	_slab(b, drop, 0, 0.16, 0.04, p.main)
	var heart := sun + Vector2(0, -0.08)
	var inner := ChaturGearArt._mw_scale(drop, Vector2(0.84, 0.86), heart)
	_slab(b, ChaturGearArt._mw_grow(inner, 0.026), 0, 0.2, 0.02, p.dark)
	_field(b, e, inner, heart, [[1.0, 0.1], [0.6, 0.17]], 0.24)
	_shard(b, e, C + Vector3(0, -0.84, 0), 180.0, 0.24, 0.14, 0.6, 0.62)
	var h := C + Vector3(heart.x, heart.y, 0.18)
	ChaturGearArt._mw_slab(b, _sunburst(12, 0.27, 0.18), h, 0.1, 0.02, GOLD)
	ChaturGearArt._mw_slab(b, _sunburst(12, 0.2, 0.14), h, 0.13, 0.0, GOLD_DK)
	ChaturGearArt._mw_band(b, h, 0.35, 0.31, 0.12, 0.0, (e.base as Color).lerp(e.hi, 0.75), true, Basis.IDENTITY, 8)
	_core(b, p, h, 0.1, 0.18)


static func _garuda(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	var kite := ChaturGearArt._mw_scale(KITE, Vector2(0.84, 0.84), Vector2(0, -0.06))
	var wing := [0.0, 0.0, 0.06, 0.3, 0.14, 0.55, 0.24, 0.74, 0.26, 0.56, 0.38, 0.6, 0.32, 0.42, 0.44, 0.42, 0.34, 0.26, 0.44, 0.22, 0.3, 0.1, 0.32, -0.02, 0.12, -0.06]
	for s in [-1.0, 1.0]:
		var flat := _place(wing, Vector2(s * 0.16, 0.36), Vector2(1.0, 1.26), 0.0, s)
		_slab(b, flat, -0.08, 0.1, 0.02, GOLD)
		var root := Vector2(s * 0.24, 0.56)
		_field(b, e, ChaturGearArt._mw_scale(flat, Vector2(0.84, 0.86), root), root, [[1.0, -0.02], [0.5, 0.02]], 0.04)
	_slab(b, ChaturGearArt._mw_grow(kite, 0.05), -0.01, 0.11, 0.025, GOLD)
	_slab(b, ChaturGearArt._mw_grow(kite, 0.032), -0.005, 0.12, 0.0, e.hi, true)
	_slab(b, ChaturGearArt._mw_grow(kite, 0.014), 0, 0.13, 0.025, p.metal)
	_slab(b, kite, 0, 0.16, 0.04, p.main)
	var heart := Vector2(0, 0.02)
	var inner := ChaturGearArt._mw_scale(kite, Vector2(0.84, 0.84), heart)
	_slab(b, ChaturGearArt._mw_grow(inner, 0.026), 0, 0.2, 0.02, p.dark)
	_field(b, e, inner, heart, [[1.0, 0.1], [0.6, 0.17], [0.34, 0.21]], 0.24)
	var crown := _place([-1.0, 0.0, 1.0, 0.0, 0.8, 0.3, 0.45, 0.38, 0.5, 0.62, 0.0, 1.0, -0.5, 0.62, -0.45, 0.38, -0.8, 0.3], Vector2(0, 0.66), Vector2(0.15, 0.2))
	_slab(b, crown, 0.0, 0.14, 0.02, GOLD)
	_shard(b, e, C + Vector3(0, 0.98, 0.0), 0.0, 0.3, 0.15, 0.7, 0.4)
	var h := C + Vector3(heart.x, heart.y, 0.2)
	ChaturGearArt._mw_band(b, h, 0.25, 0.21, 0.1, 0.0, (e.base as Color).lerp(e.hi, 0.75), true, Basis.IDENTITY, 10)
	_core(b, p, h, 0.12, 0.2)


static func _lokaban(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	var body := [0, 0.62, 0.26, 0.48, 0.44, 0.14, 0.44, -0.06, 0.26, -0.4, 0, -0.56, -0.26, -0.4, -0.44, -0.06, -0.44, 0.14, -0.26, 0.48]
	var mid := Vector2(0, 0.03)
	for v in [1.0, -1.0]:
		var y := 0.62 if v > 0.0 else -0.56
		_slab(b, [-0.15, y - v * 0.04, 0.15, y - v * 0.04, 0.11, y + v * 0.1, -0.11, y + v * 0.1], -0.02, 0.18, 0.02, GOLD)
		var base := 0.0 if v > 0.0 else 180.0
		_shard(b, e, C + Vector3(0, y + v * 0.27, 0.0), base, 0.38, 0.17, 0.7, 0.4)
		for s in [-1.0, 1.0]:
			_shard(b, e, C + Vector3(s * 0.15, y + v * 0.2, -0.02), base + v * s * 16.0, 0.28, 0.13, 0.7, 0.4)
	for s in [-1.0, 1.0]:
		_slab(b, [s * 0.4, -0.08, s * 0.52, -0.04, s * 0.52, 0.12, s * 0.4, 0.16], -0.02, 0.16, 0.02, GOLD)
		_shard(b, e, C + Vector3(s * 0.54, mid.y + 0.01, -0.02), -s * 90.0, 0.14, 0.15, 0.7, 0.4)
	ChaturGearArt._mw_band(b, C + Vector3(mid.x, mid.y, -0.06), 0.58, 0.5, 0.08, 0.0, GOLD, false, Basis.IDENTITY, 10)
	_slab(b, ChaturGearArt._mw_grow(body, 0.065), -0.03, 0.1, 0.025, GOLD)
	_slab(b, ChaturGearArt._mw_grow(body, 0.04), -0.01, 0.12, 0.0, e.hi, true)
	_slab(b, ChaturGearArt._mw_grow(body, 0.018), 0, 0.13, 0.025, p.metal)
	_slab(b, body, 0, 0.16, 0.04, p.main)
	var inner := ChaturGearArt._mw_scale(body, Vector2(0.8, 0.8), mid)
	_slab(b, ChaturGearArt._mw_grow(inner, 0.026), 0, 0.2, 0.02, p.dark)
	_field(b, e, inner, mid, [[1.0, 0.1], [0.72, 0.16], [0.46, 0.21]], -1.0)
	var h := C + Vector3(mid.x, mid.y, 0.2)
	ChaturGearArt._mw_star(b, h, 0.47, GOLD, false, 0.78, 0.08, 0.02, 0.13)
	_core(b, p, h, 0.1, 0.16)
