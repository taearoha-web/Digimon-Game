extends RefCounted

const NAME := "ใบจันทร์แก้วจันทรกานต์"

const GOLD := Color("ffc93c")
const WHITE := Color("eefaff")

const MOONLIGHT := Color("fff2a8")
const GOLD_DK := Color("c98a12")
const C := Vector2(0.08, 0.0)
const RADIUS := 0.5

const SWEEP := 2.09
const WIDTH := 0.21
const DEPTH := 0.07

const PETAL := [0.0, 0.0, 0.34, 0.2, 0.5, 0.52, 0.3, 0.82, 0.0, 1.0, -0.3, 0.82, -0.5, 0.52, -0.34, 0.2]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "crescent":
		return false
	var e := {"base": (p.main as Color).lerp(Color("2f9bff"), 0.3), "hi": Color("f2fcff"), "deep": (p.main as Color).darkened(0.42)}
	_moon(b, e)
	_arc(b, RADIUS + 0.012, 0.03, SWEEP * 0.97, 0.05, 0.0, (p.glow as Color).lerp(Color.WHITE, 0.6), true, 16)
	_arc(b, RADIUS - WIDTH + 0.005, 0.085, SWEEP * 0.8, 0.17, 0.022, GOLD, false, 12)
	_arc(b, RADIUS - WIDTH - 0.02, 0.03, SWEEP * 0.62, 0.21, 0.0, p.deep, false, 10)
	ChaturGearArt._rw_bar(b, [0.0, -0.13, 0.042, 0.0, 0.13, 0.042], p.deep, 1.0, (p.deep as Color).darkened(0.3))
	for k in 3:
		ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, -0.07 + 0.07 * k, 0), Vector3(0.1, 0.022, 0.1))
	for s in [1.0, -1.0]:
		ChaturGearArt._p(b, MeshKit.sphere_low(), GOLD, Vector3(0, s * 0.15, 0), Vector3(0.1, 0.08, 0.1))
		ChaturGearArt._rw_bar(b, [0.0, s * 0.15, 0.032, 0.07, s * 0.235, 0.036, 0.17, s * 0.27, 0.042], GOLD, 1.0, GOLD_DK)
	var root := Vector2(C.x + RADIUS - WIDTH - 0.045, 0.0)
	for k in [2, -2, 1, -1, 0]:
		var a := deg_to_rad(43.0 * k)
		var length: float = [0.21, 0.2, 0.16][absi(k)]
		var petal := _place(PETAL, root, Vector2(0.14, length), a - PI * 0.5)
		var z := 0.2 + 0.03 * (2 - absi(k))
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(petal, 0.014), Vector3.ZERO, z - 0.03, 0.01, GOLD)
		ChaturGearArt._mw_slab(b, petal, Vector3.ZERO, z, 0.012, p.main if absi(k) == 2 else WHITE, absi(k) != 2)
	var pearl := Vector3(root.x - 0.005, 0, 0)
	ChaturGearArt._mw_band(b, pearl, 0.092, 0.068, 0.3, 0.012, GOLD, false, Basis.IDENTITY, 6)
	ChaturGearArt._p(b, MeshKit.sphere_low(), MOONLIGHT, pearl, Vector3(0.155, 0.155, 0.38), Vector3.ZERO, true)
	return true


static func _width(a: float) -> float:
	return WIDTH * pow(maxf(0.0, cos(a / SWEEP * PI * 0.5)), 0.75)


static func _moon(b: Dictionary, e: Dictionary) -> void:
	var steps := 14
	var rows: Array = []
	for i in steps + 1:
		var a := lerpf(-SWEEP, SWEEP, float(i) / float(steps))
		var w := _width(a)
		var dir := Vector2(cos(a), sin(a))
		var share := 0.42 if i % 2 == 0 else 0.6
		var o := C + dir * RADIUS
		var r := C + dir * (RADIUS - w * share)
		var n := C + dir * (RADIUS - w)
		rows.append([Vector3(o.x, o.y, 0), Vector3(r.x, r.y, DEPTH * sqrt(w / WIDTH)), Vector3(n.x, n.y, 0), Vector3(dir.x, dir.y, 0)])
	for f in [1.0, -1.0]:
		var flip := Vector3(1, 1, f)
		for i in steps:
			var r0: Array = rows[i]
			var r1: Array = rows[i + 1]
			var out: Vector3 = (r0[3] + r1[3]) * 0.5
			var front := Vector3(0, 0, f * 2.0)
			ChaturElementMelee._tri(b, e, r0[0], r1[0], r0[1] * flip, out + front)
			ChaturElementMelee._tri(b, e, r1[0], r1[1] * flip, r0[1] * flip, out + front)
			ChaturElementMelee._tri(b, e, r0[1] * flip, r1[1] * flip, r0[2], front - out)
			ChaturElementMelee._tri(b, e, r1[1] * flip, r1[2], r0[2], front - out)


static func _arc(b: Dictionary, r_out: float, band: float, half: float, thick: float, bevel: float, color: Color, glow := false, steps := 12) -> void:
	var outer := []
	var inner := []
	for i in steps + 1:
		var a := lerpf(-half, half, float(i) / float(steps))
		var w := band * pow(maxf(0.0, cos(a / half * PI * 0.5)), 0.6)
		outer.append_array([C.x + cos(a) * r_out, C.y + sin(a) * r_out])
		if i > 0 and i < steps:
			inner = [C.x + cos(a) * (r_out - w), C.y + sin(a) * (r_out - w)] + inner
	ChaturGearArt._mw_slab(b, outer + inner, Vector3.ZERO, thick, bevel, color, glow)


static func _place(flat: Array, origin: Vector2, size: Vector2, angle := 0.0) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		var q := Vector2(float(flat[i]) * size.x, float(flat[i + 1]) * size.y).rotated(angle)
		out.append_array([origin.x + q.x, origin.y + q.y])
	return out
