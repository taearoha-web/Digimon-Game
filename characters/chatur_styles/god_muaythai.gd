extends RefCounted

const NAME := "สนับพยัคฆ์เพลิงกัลป์"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")
const K := 2.1

const CLAW := [[-0.03, 0.0, 0.046, 0.05], [0.09, 0.022, 0.046, 0.058], [0.2, 0.0, 0.034, 0.044], [0.275, -0.07, 0.016, 0.022], [0.295, -0.135, 0.0, 0.0]]

const SHELL := [0.006, -0.104, 0.006, 0.074, -0.06, 0.09, -0.125, 0.06, -0.15, -0.016, -0.125, -0.092, -0.066, -0.118]

const MANE := [-0.1, 0.01, -0.155, 0.026, -0.2, 0.056, -0.25, 0.128, -0.208, 0.1, -0.182, 0.098, -0.19, 0.15, -0.152, 0.114, -0.126, 0.088, -0.1, 0.07]

const STRIPES := [[-0.012, 0.058, 0.0], [-0.05, 0.07, 0.034], [-0.094, 0.056, 0.012]]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "wraps":
		return false
	var e := {"base": (p.hot as Color).lerp(Color("ff5a10"), 0.3), "hi": Color("ffe98a"), "deep": Color("d9360a")}
	var roles := {"metal": GOLD, "accent": p.main, "gem": p.hot, "glow": p.glow}
	for part in HandWraps.pieces(0, false):
		DragonGearArt._put(b, part[0], roles[part[1]], part[2], part[1] in ["gem", "glow"])
	var c := HandWraps.HAND_CENTRE
	var grow := Basis.from_scale(Vector3.ONE * K)
	var to_x := grow * Basis(Vector3.UP, PI * 0.5)
	var face := HandWraps.KNUCKLES
	var mid_y := c.y + (face.y - c.y) * K
	var block := [-0.04, -0.112, 0.03, -0.112, 0.044, -0.094, 0.044, 0.064, 0.03, 0.082, -0.04, 0.082, -0.052, 0.064, -0.052, -0.094]
	var front := _at(Vector3(face.x + 0.008, 0, 0))
	ChaturGearArt._mw_slab(b, block, front, 0.03, 0.007, GOLD, false, to_x)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(block, Vector2(0.8, 0.86), Vector2(-0.004, -0.015)), front, 0.04, 0.005, p.dark, false, to_x)
	var root := _at(Vector3(face.x + 0.022, face.y, face.z + 0.012))
	var step := HandWraps.RING_STEP * K * 1.18
	for i in 3:
		_claw(b, e, Vector3(root.x, mid_y + (float(i) - 1.0) * step, root.z), 1.12 if i == 1 else 0.92)
	var z := c.z + HandWraps.HAND_RZ - 0.002
	var plane := _at(Vector3(0, 0, z))
	var heart := Vector2(-0.07, -0.016)
	ChaturGearArt._mw_slab(b, SHELL, plane, 0.024, 0.007, GOLD, false, grow)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(SHELL, Vector2(0.84, 0.86), heart), plane, 0.034, 0.005, p.main, false, grow)
	for s: float in [-1.0, 1.0]:
		for stripe: Array in STRIPES:
			var x := float(stripe[0])
			var y0 := heart.y + (float(stripe[1]) - heart.y) * s
			var y1 := heart.y + (float(stripe[2]) - heart.y) * s
			ChaturGearArt._mw_slab(b, [x - 0.004, y0, x + 0.014, y0, x - 0.016, y1], plane, 0.052, 0.0, p.dark, false, grow)
	var at := _at(Vector3(heart.x, heart.y, z))
	ChaturGearArt._mw_slab(b, [0.05, 0, 0, 0.036, -0.04, 0, 0, -0.036], Vector3(at.x, at.y, plane.z), 0.056, 0.005, GOLD, false, grow)
	ChaturElementMelee._gem(b, e, Transform3D(Basis(Vector3.BACK, -PI * 0.5) * Basis.from_scale(Vector3(1.0, 1.0, 0.6)), at + Vector3(-0.034 * K, 0, 0.072)), [[0, 0.0], [0.03 * K, 0.03 * K], [0.08 * K, 0.0]], 4, 0.0)
	for s: float in [-1.0, 1.0]:
		var flame := []
		for i in range(0, MANE.size(), 2):
			flame.append_array([float(MANE[i]), heart.y + (float(MANE[i + 1]) - heart.y) * s])
		var back := _at(Vector3(0, 0, z - 0.012))
		ChaturGearArt._mw_slab(b, flame, back, 0.022, 0.006, GOLD, false, grow)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(flame, Vector2(0.6, 0.56), Vector2(-0.168, heart.y + 0.094 * s)), back, 0.042, 0.0, (e.base as Color).lerp(e.hi, 0.35), true, grow)
	var w := _at(Vector3(-0.14, c.y, c.z - 0.006))
	ChaturGearArt._mw_band(b, w, 0.05, 0.034, 0.056, 0.006, p.main, false, to_x, 4)
	for dx in [-0.032, 0.032]:
		ChaturGearArt._mw_band(b, w + Vector3(dx * K, 0, 0), 0.056, 0.036, 0.014, 0.004, GOLD, false, to_x, 4)
	ChaturGearArt._mw_band(b, w, 0.054, 0.044, 0.014, 0.0, e.hi, true, to_x, 4)
	return true


static func _at(v: Vector3) -> Vector3:
	return HandWraps.HAND_CENTRE + (v - HandWraps.HAND_CENTRE) * K


static func _claw(b: Dictionary, e: Dictionary, root: Vector3, size: float) -> void:
	var n := CLAW.size()
	var rings: Array = []
	var centres: Array[Vector3] = []
	for i in n:
		var r: Array = CLAW[i]
		var a: Array = CLAW[maxi(i - 1, 0)]
		var d: Array = CLAW[mini(i + 1, n - 1)]
		var t := Vector2(float(d[0]) - float(a[0]), float(d[1]) - float(a[1])).normalized()
		var up := Vector3(-t.y, 0, t.x) * float(r[3]) * size
		var side := Vector3(0, float(r[2]) * size, 0)
		var mid := root + Vector3(float(r[0]), 0, float(r[1])) * size
		centres.append(mid)
		rings.append([mid + up, mid + side, mid - up, mid - side])
	for i in n - 1:
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for j in 4:
			var j2 := (j + 1) % 4
			var hint: Vector3 = (r0[j] + r0[j2]) * 0.5 - centres[i]
			if i == n - 2:
				ChaturElementMelee._tri(b, e, r0[j], r0[j2], centres[n - 1], hint)
			else:
				ChaturElementMelee._quad(b, e, r0[j], r0[j2], r1[j2], r1[j], hint)
