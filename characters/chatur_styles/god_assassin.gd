extends RefCounted

const NAME := "เขี้ยวราหูอมจันทร์"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const HEART := Vector3(0, 0.52, 0)
const MOON := 0.2

const JAW := [0.06, 0.19, 0.27, 0.19, 0.43, 0.3, 0.5, 0.5, 0.48, 0.68, 0.57, 0.92, 0.38, 0.8, 0.27, 0.9, 0.13, 0.8, 0.22, 0.72, 0.27, 0.6, 0.28, 0.5, 0.24, 0.37, 0.14, 0.28, 0.06, 0.26]

const FANG := [[0.7, -0.15, 0.17, 0.02, 0.07], [0.96, -0.25, 0.26, 0.04, 0.09], [1.22, -0.23, 0.29, 0.08, 0.09], [1.45, -0.11, 0.33, 0.15, 0.08], [1.63, 0.08, 0.38, 0.26, 0.055], [1.82, 0.46, 0.46, 0.46, 0.0]]

const SHADOW := [-0.13, 0.72, -0.25, 0.96, -0.23, 1.22, -0.11, 1.45, 0.08, 1.63, 0.24, 1.74, 0.04, 1.5, -0.01, 1.36, -0.1, 1.38, -0.13, 1.2, -0.06, 1.08, -0.15, 1.06, -0.15, 0.9, -0.07, 0.78, -0.08, 0.72]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "dagger":
		return false
	var e := {"base": p.hot, "hi": p.glow, "deep": (p.hot as Color).darkened(0.38)}
	var g := p.duplicate()
	g.metal = GOLD
	ChaturGearArt._grip(b, g, -0.22, 0.22, 0.15, 3)
	_slab(b, [0, -0.19, 0.16, -0.27, 0.11, -0.37, -0.11, -0.37, -0.16, -0.27], 0.21, 0.03, GOLD)
	ChaturElementMelee._gem(b, e, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -0.35, 0)), [[0, 0.09], [0.06, 0.1], [0.24, 0.0]], 4, 45.0)
	ChaturElementMelee._blade(b, e, FANG)
	ChaturElementMelee._vein(b, e, FANG.slice(1), 0.035, 0.014, 0.0)
	_slab(b, ChaturGearArt._mw_grow(SHADOW, 0.03), 0.17, 0.02, GOLD)
	_slab(b, SHADOW, 0.22, 0.025, p.dark)
	_slab(b, [-0.25, 0.9, -0.46, 1.16, -0.24, 1.08], 0.13, 0.025, GOLD)
	_slab(b, [-0.23, 1.2, -0.36, 1.46, -0.16, 1.36], 0.13, 0.025, GOLD)
	for s in [-1.0, 1.0]:
		var jaw := _flip(JAW, s)
		_slab(b, jaw, 0.22, 0.035, GOLD)
		_slab(b, [s * 0.3, 0.3, s * 0.4, 0.36, s * 0.44, 0.52, s * 0.42, 0.66, s * 0.47, 0.8, s * 0.36, 0.7, s * 0.34, 0.5], 0.28, 0.02, p.main)
	_slab(b, [-0.2, 0.18, 0.2, 0.18, 0.13, 0.3, -0.13, 0.3], 0.26, 0.03, GOLD_DK)
	_disc(b, HEART, 0.3, 14, 0.12, p.dark)
	ChaturGearArt._mw_band(b, HEART, MOON + 0.07, MOON + 0.03, 0.2, 0.0, p.hot, true, Basis.IDENTITY, 8)
	_disc(b, HEART, MOON, 16, 0.24, (p.glow as Color).lerp(Color.WHITE, 0.45), true)
	_disc(b, HEART + Vector3(-0.055, 0.055, 0), MOON * 0.86, 14, 0.3, p.dark)
	return true


static func _slab(b: Dictionary, flat: Array, thick: float, bevel: float, color: Color, glow := false) -> void:
	ChaturGearArt._mw_slab(b, flat, Vector3.ZERO, thick, bevel, color, glow)


static func _disc(b: Dictionary, at: Vector3, r: float, sides: int, thick: float, color: Color, glow := false) -> void:
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(r, sides), at, thick, r * 0.12, color, glow)


static func _flip(flat: Array, s: float) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		out.append_array([float(flat[i]) * s, float(flat[i + 1])])
	return out
