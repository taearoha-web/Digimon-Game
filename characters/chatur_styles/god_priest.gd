extends RefCounted

const NAME := "คทาเศวตฉัตรพรหม"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")
const PEARL := Color("fff8e6")
const PEARL_DK := Color("ecdcae")
const SIDES := 8


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	match kind:
		"wand": _wand(b, p)
		"book": _book(b, p)
		_: return false
	return true


static func _wand(b: Dictionary, p: Dictionary) -> void:
	var g := p.duplicate()
	g.metal = GOLD
	ChaturGearArt._rw_haft(b, g, -0.34, 0.72, 0.1, [0.5])
	_ring(b, 0.72, 0.13, 0.88, 0.3, GOLD, false)
	_ring(b, 0.88, 0.3, 0.93, 0.26, GOLD_DK, false)
	_ring(b, 0.93, 0.26, 0.93, 0.0, GOLD_DK, false)
	ChaturDivineMage._gem(b, p, Vector3(0, 1.07, 0), 0.17, 0.42, Basis.IDENTITY, Color("fff6d2"), 6, 0.55)
	_ring(b, 1.2, 0.06, 2.0, 0.045, p.glow, true)
	_tier(b, p, 1.33, 0.58, 0.18, true)
	_tier(b, p, 1.61, 0.43, 0.15, false)
	_tier(b, p, 1.85, 0.29, 0.12, false)
	_ring(b, 2.0, 0.09, 2.05, 0.11, GOLD_DK, false)
	_ring(b, 2.05, 0.11, 2.3, 0.0, GOLD, false)
	ChaturGearArt._crystal(b, Vector3(0, 2.33, 0), 0.09, 0.18, p.glow)


static func _tier(b: Dictionary, p: Dictionary, y: float, r: float, h: float, drops: bool) -> void:
	_ring(b, y - 0.07, r * 1.02, y, r * 1.07, GOLD, false)
	_ring(b, y - 0.07, r * 1.02, y - 0.03, r * 0.45, GOLD_DK, false)
	_ring(b, y - 0.04, r * 0.8, y - 0.04, 0.0, p.hot, true)
	_ring(b, y, r, y + h * 0.55, r * 0.56, PEARL, false)
	_ring(b, y + h * 0.55, r * 0.6, y + h, r * 0.3, GOLD, false)
	_ring(b, y + h, r * 0.3, y + h + 0.05, r * 0.2, GOLD_DK, false)
	if drops:
		for k in range(0, SIDES, 2):
			var a := TAU * (float(k) + 0.5) / float(SIDES)
			ChaturGearArt._crystal(b, Vector3(cos(a) * r, y - 0.17, sin(a) * r), 0.08, 0.2, p.glow, true, 45.0, 0.3)


static func _ring(b: Dictionary, y0: float, r0: float, y1: float, r1: float, color: Color, glow: bool) -> void:
	for k in SIDES:
		var a0 := TAU * (float(k) + 0.5) / float(SIDES)
		var a1 := TAU * (float(k) + 1.5) / float(SIDES)
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var up := Vector3(0, 1, 0) * (1.0 if r0 >= r1 else -1.0)
		var hint := (d0 + d1) * 0.5 + (up if absf(y1 - y0) < absf(r1 - r0) else Vector3.ZERO)
		var tone := color if k % 2 == 0 else color.darkened(0.05)
		var lo0 := d0 * r0 + Vector3(0, y0, 0)
		var lo1 := d1 * r0 + Vector3(0, y0, 0)
		var hi0 := d0 * r1 + Vector3(0, y1, 0)
		var hi1 := d1 * r1 + Vector3(0, y1, 0)
		if r1 <= 0.0001:
			ChaturGearArt._rw_tri(b, glow, tone, lo0, lo1, hi0, hint)
		elif r0 <= 0.0001:
			ChaturGearArt._rw_tri(b, glow, tone, lo0, hi1, hi0, hint)
		else:
			ChaturGearArt._rw_quad(b, glow, tone, lo0, lo1, hi1, hi0, hint)


static func _book(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0, 0.05, 0.03)
	ChaturGearArt._p(b, MeshKit.box(), ChaturGearArt.PAGE, c + Vector3(0.02, 0, 0), Vector3(0.58, 0.74, 0.16))
	for z in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, [-0.32, -0.4, 0.32, -0.4, 0.32, 0.4, -0.32, 0.4], c + Vector3(0, 0, z * 0.095), 0.045, 0.012, GOLD)
		ChaturGearArt._mw_slab(b, [-0.24, -0.33, 0.26, -0.33, 0.26, 0.33, -0.24, 0.33], c + Vector3(0, 0, z * 0.11), 0.03, 0.012, PEARL)
	ChaturGearArt._p(b, MeshKit.box(), PEARL_DK, c + Vector3(-0.32, 0, 0), Vector3(0.07, 0.82, 0.24))
	for y in [-0.33, 0.33]:
		ChaturGearArt._p(b, MeshKit.box(), GOLD, c + Vector3(-0.32, y, 0), Vector3(0.1, 0.16, 0.27))
	var side := Basis(Vector3.UP, -PI * 0.5)
	ChaturGearArt._mw_slab(b, [0, 0.2, 0.1, 0, 0, -0.2, -0.1, 0], c + Vector3(-0.36, 0, 0), 0.03, 0.012, GOLD, false, side)
	ChaturGearArt._p(b, ChaturGearArt._pyr(), p.glow, c + Vector3(-0.385, 0, 0), Vector3(0.1, 0.05, 0.2), Vector3(0, 0, 90), true)
	ChaturGearArt._p(b, MeshKit.box(), GOLD, c + Vector3(0.32, 0, 0.02), Vector3(0.05, 0.14, 0.26))
	var f := c + Vector3(0.01, 0, 0.135)
	for t in [[0.02, 0.21, 0.1], [0.13, 0.15, 0.09], [0.23, 0.09, 0.08]]:
		var y: float = t[0]
		var w: float = t[1]
		var h: float = t[2]
		ChaturGearArt._mw_slab(b, [-w, y, w, y, w * 0.4, y + h, -w * 0.4, y + h], f, 0.03, 0.01, GOLD)
	ChaturGearArt._mw_slab(b, [0, 0.3, 0.03, 0.31, 0, 0.4, -0.03, 0.31], f, 0.03, 0.0, GOLD)
	ChaturGearArt._mw_slab(b, [0, -0.02, 0.1, -0.14, 0, -0.27, -0.1, -0.14], f, 0.03, 0.01, GOLD_DK)
	ChaturGearArt._crystal(b, f + Vector3(0, -0.145, 0.01), 0.11, 0.16, p.glow)
