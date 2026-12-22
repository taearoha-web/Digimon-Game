extends RefCounted

const NAME := "พระขรรค์เพลิงโลกันตร์"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const HALF := [0.19, 0.76, 0.33, 0.76, 0.3, 1.1, 0.39, 1.55, 0.48, 1.95, 0.7, 2.36, 0.49, 2.28, 0.44, 2.54, 0.24, 2.88, 0.29, 2.42, 0.22, 2.0, 0.19, 1.6]

const WING := [0.14, 0.22, 0.46, 0.2, 0.74, 0.34, 0.9, 0.62, 0.9, 1.04, 0.74, 0.8, 0.62, 0.72, 0.64, 0.98, 0.54, 1.32, 0.43, 0.98, 0.3, 0.78, 0.16, 0.72]

const LEAF := [0.0, 1.16, 0.16, 0.84, 0.46, 0.94, 0.42, 0.64, 0.76, 0.58, 0.8, 0.18, 0.7, -0.26, 0.46, -0.62, 0.0, -0.98]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	match kind:
		"sword": _sword(b, p)
		"shield": _shield(b, p)
		_: return false
	return true


static func _sword(b: Dictionary, p: Dictionary) -> void:
	var e := _energy(p)
	var g := p.duplicate()
	g.metal = GOLD
	ChaturGearArt._grip(b, g, -0.3, 0.3, 0.17, 3)
	ChaturGearArt._mw_slab(b, [0, -0.24, 0.22, -0.36, 0.14, -0.5, -0.14, -0.5, -0.22, -0.36], Vector3.ZERO, 0.24, 0.03, GOLD)
	ChaturElementMelee._gem(b, e, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -0.46, 0)), [[0, 0.11], [0.08, 0.13], [0.34, 0.0]], 4, 45.0)
	ChaturGearArt._mw_slab(b, [-0.2, 0.76, 0.2, 0.76, 0.28, 2.3, 0, 2.5, -0.28, 2.3], Vector3.ZERO, 0.1, 0.0, p.dark)
	for s in [-1.0, 1.0]:
		var half := _flip(HALF, s)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(half, 0.055), Vector3.ZERO, 0.15, 0.035, GOLD)
		ChaturGearArt._mw_slab(b, half, Vector3.ZERO, 0.21, 0.03, p.main)
		ChaturGearArt._mw_slab(b, [s * 0.245, 0.86, s * 0.275, 0.86, s * 0.255, 1.12, s * 0.345, 1.58, s * 0.425, 1.96, s * 0.41, 2.3, s * 0.33, 2.1, s * 0.25, 1.62], Vector3.ZERO, 0.25, 0.015, p.deep)
	var rows := [[0.8, -0.17, 0.17, 0, 0.15], [2.0, -0.2, 0.2, 0, 0.16], [2.5, -0.3, 0.3, 0, 0.18], [3.22, 0, 0, 0, 0]]
	ChaturElementMelee._blade(b, e, rows)
	ChaturElementMelee._vein(b, e, rows, 0.055)
	for s in [-1.0, 1.0]:
		var wing := _flip(WING, s)
		ChaturGearArt._mw_slab(b, wing, Vector3.ZERO, 0.2, 0.035, GOLD)
		ChaturGearArt._mw_slab(b, [s * 0.3, 0.32, s * 0.5, 0.32, s * 0.68, 0.44, s * 0.8, 0.66, s * 0.62, 0.56, s * 0.44, 0.6, s * 0.3, 0.6], Vector3.ZERO, 0.26, 0.02, p.main)
	var crown := [-0.3, 0.2, 0.3, 0.2, 0.42, 0.48, 0.26, 0.8, 0, 1.14, -0.26, 0.8, -0.42, 0.48]
	ChaturGearArt._mw_slab(b, crown, Vector3.ZERO, 0.32, 0.04, GOLD)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(crown, Vector2(0.68, 0.72), Vector2(0, 0.6)), Vector3.ZERO, 0.38, 0.02, p.deep)
	_heart(b, p, e, Vector3(0, 0.58, 0), 0.3, 0.44)


static func _shield(b: Dictionary, p: Dictionary) -> void:
	var e := _energy(p)
	var c := Vector3(0, 0.09, 0.15)
	var leaf := LEAF + _mirror(LEAF).slice(2, LEAF.size() - 2)
	ChaturGearArt._mw_slab(b, leaf, c, 0.14, 0.04, GOLD)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(leaf, Vector2(0.84, 0.84), Vector2(0, 0.02)), c, 0.2, 0.03, p.main)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_scale(leaf, Vector2(0.56, 0.6), Vector2(0, 0.0)), c, 0.25, 0.025, p.deep)
	_heart(b, p, e, c, 0.4, 0.31)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3.ZERO, Vector3(0.09, 0.32, 0.09), Vector3(0, 0, 90))


static func _heart(b: Dictionary, p: Dictionary, e: Dictionary, at: Vector3, r: float, thick: float) -> void:
	ChaturGearArt._mw_slab(b, [0, r * 1.4, r * 0.98, 0, 0, -r * 1.4, -r * 0.98, 0], at, thick, r * 0.14, GOLD)
	var deep := thick + r * 0.36
	var basis := Basis(Vector3(r * 1.5, 0, 0), Vector3(0, 0, deep), Vector3(0, r * 2.2, 0))
	ChaturElementMelee._gem(b, e, Transform3D(basis, at), [[-0.5, 0.26], [0.0, 0.5], [0.5, 0.26]], 4)
	ChaturGearArt._mw_star(b, at, r * 0.4, (p.glow as Color).lerp(Color.WHITE, 0.7), true, 0.7, deep + 0.02)


static func _energy(p: Dictionary) -> Dictionary:
	var base: Color = (p.hot as Color).lerp(Color("ff7a1a"), 0.35)
	return {"base": base, "hi": Color("ffe27a"), "deep": (p.hot as Color).darkened(0.25)}


static func _flip(flat: Array, s: float) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		out.append_array([float(flat[i]) * s, float(flat[i + 1])])
	return out


static func _mirror(flat: Array) -> Array:
	var out := []
	for i in range(flat.size() - 2, -1, -2):
		out.append_array([-float(flat[i]), float(flat[i + 1])])
	return out
