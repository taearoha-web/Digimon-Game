class_name ChaturDivineWarrior

const NAMES := ["ดาบสุริยเทพ", "ดาบปีกครุฑ", "ดาบอัคนีเทพ"]

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const KEY := Vector3(-0.62, 0.5, 0.6)

const KRANOK := [0.44, 0.0, 0.52, 0.26, 0.38, 0.58, 0.28, 0.76, 0.38, 1.0, 0.04, 0.94, -0.14, 0.8, -0.04, 0.68, -0.4, 0.7, -0.5, 0.46, -0.28, 0.4, -0.58, 0.34, -0.42, 0.0]

const WING := [0.18, 0.3, 0.22, 0.62, 0.38, 0.98, 0.56, 1.36, 0.76, 1.64, 0.94, 1.8, 0.84, 1.46, 1.0, 1.36, 0.76, 1.14, 0.96, 0.96, 0.7, 0.84, 0.88, 0.58, 0.6, 0.56, 0.7, 0.3, 0.42, 0.36]

const FLAME := [-0.5, 0.0, -0.4, 0.42, -0.12, 0.72, 0.08, 1.0, 0.12, 0.6, 0.44, 0.36, 0.5, 0.0]

const FEATHER := [0.0, 0.0, -0.42, 0.22, -0.5, 0.56, -0.3, 0.86, 0.06, 1.0, 0.22, 0.74, 0.36, 0.36, 0.22, 0.08]


static func build(b: Dictionary, p: Dictionary, kind: String, style: int) -> bool:
	var e := _energy(p)
	match [kind, style]:
		["sword", 4]: _sun_sword(b, p, e)
		["sword", 5]: _garuda_sword(b, p, e)
		["sword", 6]: _agni_sword(b, p, e)
		["shield", 4]: _sun_shield(b, p)
		["shield", 5]: _garuda_shield(b, p)
		["shield", 6]: _agni_shield(b, p)
		_: return false
	return true


static func _sun_sword(b: Dictionary, p: Dictionary, _e: Dictionary) -> void:
	var g := _gold(p)
	ChaturGearArt._grip(b, g, -0.3, 0.3, 0.17, 3)
	_sun(b, p, Vector3(0, -0.48, 0), 0.26, 0.15, 0.2, 4)
	var edge := [-0.36, 0.8, -0.46, 1.3, -0.48, 2.0, -0.42, 2.44, -0.26, 2.74, 0, 3.1, 0.26, 2.74, 0.42, 2.44, 0.48, 2.0, 0.46, 1.3, 0.36, 0.8]
	ChaturGearArt._mw_slab(b, edge, Vector3.ZERO, 0.17, 0.035, GOLD)
	ChaturGearArt._mw_slab(b, [-0.25, 0.86, -0.34, 1.3, -0.36, 2.0, -0.31, 2.38, -0.18, 2.62, 0, 2.88, 0.18, 2.62, 0.31, 2.38, 0.36, 2.0, 0.34, 1.3, 0.25, 0.86], Vector3.ZERO, 0.22, 0.03, p.main)
	var light := {"base": GOLD.lerp(Color.WHITE, 0.3), "hi": GOLD.lerp(Color.WHITE, 0.8), "deep": GOLD_DK}
	var rows := [[1.0, -0.16, 0.16, 0, 0.17], [1.3, -0.22, 0.22, 0, 0.19], [2.2, -0.2, 0.2, 0, 0.19], [2.76, 0, 0, 0, 0]]
	_blade(b, light, rows)
	_vein(b, light, rows, 0.045)
	var c := Vector3(0, 0.7, 0)
	_sun(b, p, c, 0.92, 0.46, 0.2, 8, 0.52, 1.3)
	_glow_rays(b, p, c + Vector3(0, 0, -0.03), 0.84, 0.4, 8, 0.52, 1.3)
	ChaturGearArt._mw_band(b, c, 0.37, 0.28, 0.32, 0.03, GOLD, false, Basis.IDENTITY, 8)
	ChaturGearArt._mw_core(b, p, c, 0.21, 0.38, Basis.IDENTITY, false)


static func _garuda_sword(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	var g := _gold(p)
	ChaturGearArt._grip(b, g, -0.3, 0.3, 0.17, 3)
	for k in [-1, 0, 1]:
		var a := PI + float(k) * 0.5
		_feather(b, p, Vector2(0, -0.32), 0.0, 0.4 if k == 0 else 0.32, 0.2, a, 1.0 if k >= 0 else -1.0, 0.13)
	_gem_core(b, p, Vector3(0, -0.36, 0), 0.08, 0.24)
	var rows := [[0.62, -0.32, 0.32, 0, 0.14], [1.0, -0.42, 0.42, 0, 0.16], [2.36, -0.36, 0.36, 0, 0.16], [3.1, 0, 0, 0, 0]]
	_blade(b, e, rows)
	_vein(b, e, rows, 0.06)
	for s in [-1.0, 1.0]:
		var wing := _mw_flip(WING, s)
		ChaturGearArt._mw_slab(b, wing, Vector3(0, 0, -0.07), 0.12, 0.03, GOLD)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(wing, Vector2(0.8, 0.8), Vector2(s * 0.42, 0.66)), Vector3(0, 0, -0.07), 0.18, 0.02, p.main)
	var crown := [-0.34, 0.22, 0.34, 0.22, 0.42, 0.46, 0.3, 0.7, 0.14, 0.84, 0, 1.14, -0.14, 0.84, -0.3, 0.7, -0.42, 0.46]
	ChaturGearArt._mw_slab(b, crown, Vector3.ZERO, 0.32, 0.04, GOLD)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(crown, Vector2(0.66, 0.72), Vector2(0, 0.62)), Vector3.ZERO, 0.38, 0.02, p.main)
	_gem_core(b, p, Vector3(0, 0.6, 0), 0.15, 0.44)


static func _agni_sword(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	var g := _gold(p)
	ChaturGearArt._grip(b, g, -0.3, 0.3, 0.17, 3)
	ChaturGearArt._mw_slab(b, [0, -0.26, 0.2, -0.34, 0.16, -0.46, -0.16, -0.46, -0.2, -0.34], Vector3.ZERO, 0.24, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, [0, -0.38, 0.12, -0.5, 0.08, -0.62, 0, -0.74, -0.08, -0.62, -0.12, -0.5], Vector3.ZERO, 0.2, 0.02, p.hot, true)
	var right := [0.32, 0.5, 0.36, 0.9, 0.52, 1.14, 0.34, 1.2, 0.38, 1.56, 0.54, 1.82, 0.34, 1.86, 0.34, 2.2, 0.44, 2.44, 0.24, 2.5, 0.16, 2.82]
	var flame := right + [-0.04, 3.14] + _mirror(right)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(flame, 0.05), Vector3.ZERO, 0.14, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, flame, Vector3.ZERO, 0.2, 0.035, p.dark)
	var heart := ChaturGearArt._mw_scale(flame, Vector2(0.6, 0.82), Vector2(0, 0.5))
	ChaturGearArt._mw_slab(b, heart, Vector3.ZERO, 0.28, 0.0, p.hot, true)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(flame, Vector2(0.3, 0.66), Vector2(0, 0.5)), Vector3.ZERO, 0.32, 0.0, p.glow, true)
	ChaturGearArt._mw_slab(b, [-0.03, 0.8, -0.035, 2.1, 0, 2.34, 0.035, 2.1, 0.03, 0.8], Vector3.ZERO, 0.35, 0.0, (p.glow as Color).lerp(Color.WHITE, 0.55), true)
	for s in [-1.0, 1.0]:
		_kranok(b, Vector2(s * 0.44, 0.34), 0.0, 0.78, 0.56, -s * 0.72, -s, 0.18, p.main)
	var guard := [-0.6, 0.22, 0.6, 0.22, 0.66, 0.34, 0.36, 0.52, 0, 0.62, -0.36, 0.52, -0.66, 0.34]
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(guard, 0.04), Vector3.ZERO, 0.24, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, guard, Vector3.ZERO, 0.3, 0.03, p.dark)
	ChaturGearArt._mw_core(b, g, Vector3(0, 0.44, 0), 0.15, 0.42)


static func _sun_shield(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0, 0.09, 0.15)
	_sun(b, p, c + Vector3(0, 0, -0.02), 0.94, 0.66, 0.14, 12)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.6, 16), c, 0.2, 0.03, p.main)
	ChaturGearArt._mw_band(b, c, 0.42, 0.33, 0.26, 0.03, GOLD, false, Basis.IDENTITY, 10)
	ChaturGearArt._mw_core(b, p, c, 0.17, 0.4, Basis.IDENTITY, false)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3.ZERO, Vector3(0.09, 0.32, 0.09), Vector3(0, 0, 90))


static func _garuda_shield(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0, 0.09, 0.15)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.66, 16), c, 0.16, 0.035, GOLD)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.55, 16), c, 0.22, 0.03, p.main)
	var shade := p.duplicate()
	shade.main = p.deep
	for s in [-1.0, 1.0]:
		var root := Vector2(s * 0.1, c.y + 0.02)
		_feather(b, shade, root, c.z + 0.05, 0.9, 0.36, -s * 0.62, s, 0.2)
		_feather(b, shade, root, c.z + 0.05, 0.74, 0.32, -s * 1.18, s, 0.22)
		_feather(b, shade, root, c.z + 0.05, 0.52, 0.28, -s * 1.8, s, 0.24)
	_feather(b, shade, Vector2(0, c.y - 0.06), c.z + 0.05, 0.56, 0.3, PI, 1.0, 0.22)
	_gem_core(b, p, c, 0.16, 0.5)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3.ZERO, Vector3(0.09, 0.32, 0.09), Vector3(0, 0, 90))


static func _agni_shield(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0, 0.09, 0.15)
	var inner := ChaturGearArt._mw_scale(FLAME, Vector2(0.5, 0.6), Vector2(0.0, 0.3))
	for k in 8:
		var a := TAU * k / 8.0
		var root := Vector2(c.x, c.y) + Vector2(-sin(a), cos(a)) * 0.5
		ChaturGearArt._mw_slab(b, _place(FLAME, root, Vector2(0.4, 0.44), a), Vector3(0, 0, c.z - 0.02), 0.13, 0.025, GOLD)
		ChaturGearArt._mw_slab(b, _place(inner, root, Vector2(0.4, 0.44), a), Vector3(0, 0, c.z - 0.02), 0.17, 0.0, p.hot, true)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.64, 16), c, 0.18, 0.035, GOLD)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.54, 16), c, 0.24, 0.03, p.dark)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.38, 12), c, 0.32, 0.0, p.hot, true)
	ChaturGearArt._mw_core(b, _gold(p), c, 0.17, 0.42)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3.ZERO, Vector3(0.09, 0.32, 0.09), Vector3(0, 0, 90))


static func _gold(p: Dictionary) -> Dictionary:
	var g := p.duplicate()
	g.metal = GOLD
	return g


static func _sun(b: Dictionary, p: Dictionary, at: Vector3, r: float, inner: float, thick: float, rays: int, low := 1.0, high := 1.0) -> void:
	var flat := []
	var n := rays * 4
	for k in n:
		var a := PI * 0.5 + TAU * float(k) / float(n)
		var rr: float = [r, inner * 1.08, r * 0.8, inner * 1.08][k % 4]
		rr *= lerpf(1.0, low, maxf(0.0, -sin(a))) * lerpf(1.0, high, maxf(0.0, sin(a)))
		flat.append_array([cos(a) * rr, sin(a) * rr])
	ChaturGearArt._mw_slab(b, flat, at, thick, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(inner, 16), at, thick + 0.05, 0.03, p.main)
	if r < 0.4:
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(inner * 0.55, 8), at, thick + 0.1, 0.0, p.glow, true)


static func _glow_rays(b: Dictionary, p: Dictionary, at: Vector3, r: float, inner: float, rays: int, low := 1.0, high := 1.0) -> void:
	var flat := []
	for k in rays * 2:
		var a := PI * 0.5 + PI / float(rays * 2) + PI * float(k) / float(rays)
		var rr := (r if k % 2 == 0 else inner) * lerpf(1.0, low, maxf(0.0, -sin(a))) * lerpf(1.0, high, maxf(0.0, sin(a)))
		flat.append_array([cos(a) * rr, sin(a) * rr])
	ChaturGearArt._mw_slab(b, flat, at, 0.12, 0.0, p.hot, true)


static func _feather(b: Dictionary, p: Dictionary, root: Vector2, z: float, length: float, width: float, angle: float, mirror: float, thick: float) -> void:
	var at := Vector3(0, 0, z)
	ChaturGearArt._mw_slab(b, _place(FEATHER, root, Vector2(width, length), angle, mirror), at, thick, minf(0.03, width * 0.1), GOLD)
	var vane := ChaturGearArt._mw_scale(FEATHER, Vector2(0.6, 0.7), Vector2(0.0, 0.5))
	ChaturGearArt._mw_slab(b, _place(vane, root, Vector2(width, length), angle, mirror), at, thick + 0.05, 0.0, p.main)


static func _kranok(b: Dictionary, root: Vector2, z: float, length: float, width: float, angle: float, mirror: float, thick: float, inlay: Color) -> void:
	var at := Vector3(0, 0, z)
	ChaturGearArt._mw_slab(b, _place(KRANOK, root, Vector2(width, length), angle, mirror), at, thick, minf(0.03, width * 0.08), GOLD)
	if inlay.a > 0.0:
		var inner := ChaturGearArt._mw_scale(KRANOK, Vector2(0.56, 0.62), Vector2(0.0, 0.36))
		ChaturGearArt._mw_slab(b, _place(inner, root, Vector2(width, length), angle, mirror), at, thick + 0.06, 0.0, inlay)


static func _gem_core(b: Dictionary, p: Dictionary, at: Vector3, r: float, thick: float) -> void:
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(r * 1.42, 10, 18.0), at, thick * 0.8, r * 0.16, GOLD)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(r, 10, 18.0), at, thick, r * 0.14, p.hot, true)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(r * 0.7, 8, 22.5), at, thick + r * 0.16, 0.0, p.glow, true)
	ChaturGearArt._mw_star(b, at, r * 0.82, (p.glow as Color).lerp(Color.WHITE, 0.55), true, 0.7, thick + r * 0.34)


static func _place(flat: Array, origin: Vector2, size: Vector2, angle := 0.0, mirror := 1.0) -> Array:
	var out := []
	var c := cos(angle)
	var s := sin(angle)
	for i in range(0, flat.size() - 1, 2):
		var x := float(flat[i]) * mirror * size.x
		var y := float(flat[i + 1]) * size.y
		out.append_array([origin.x + x * c - y * s, origin.y + x * s + y * c])
	return out


static func _mw_flip(flat: Array, s: float) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		out.append_array([float(flat[i]) * s, float(flat[i + 1])])
	return out


static func _mirror(flat: Array) -> Array:
	var out := []
	for i in range(flat.size() - 2, -1, -2):
		out.append_array([-float(flat[i]), float(flat[i + 1])])
	return out


static func _energy(p: Dictionary) -> Dictionary:
	var base: Color = p.hot
	return {"base": base, "hi": p.glow, "deep": base.darkened(0.38)}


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
