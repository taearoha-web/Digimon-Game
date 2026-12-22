extends RefCounted

const NAME := "วชิราวุธอินทรา"

const GOLD := Color("ffc93c")

const PRONG := [0.08, 1.4, 0.4, 1.46, 0.63, 1.7, 0.7, 2.0, 0.6, 2.36, 0.3, 2.76, 0.42, 2.34, 0.47, 2.02, 0.42, 1.8, 0.28, 1.66, 0.08, 1.62]
const INLAY := [0.3, 1.54, 0.5, 1.72, 0.585, 2.0, 0.52, 2.3, 0.4, 2.5, 0.5, 2.02, 0.44, 1.74]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "spear":
		return false
	var e := {"base": (p.hot as Color).lerp(p.glow, 0.45), "hi": (p.glow as Color).lightened(0.45), "deep": (p.hot as Color).darkened(0.15)}
	var g := p.duplicate()
	g.metal = GOLD
	ChaturGearArt._rw_haft(b, g, -0.72, 1.2, 0.1, [0.62])
	ChaturGearArt._mw_slab(b, [0, -0.7, 0.2, -0.86, 0.12, -0.98, 0, -1.1, -0.12, -0.98, -0.2, -0.86], Vector3.ZERO, 0.2, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, [0, -0.8, 0.09, -0.88, 0, -1.04, -0.09, -0.88], Vector3.ZERO, 0.26, 0.0, p.hot, true)
	for s in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, _flip(PRONG, s), Vector3.ZERO, 0.18, 0.035, GOLD)
		ChaturGearArt._mw_slab(b, _flip(INLAY, s), Vector3.ZERO, 0.24, 0.015, p.main)
		var small := ChaturGearArt._mw_scale(_flip(PRONG, s), Vector2(0.5, 0.5), Vector2(0, 1.4))
		ChaturGearArt._mw_slab(b, small, Vector3.ZERO, 0.12, 0.025, GOLD, false, Basis(Vector3.UP, PI * 0.5))
	var rows := [[1.5, -0.12, 0.12, 0, 0.12], [2.24, -0.3, 0.3, 0, 0.17], [3.16, 0, 0, 0, 0]]
	ChaturElementMelee._blade(b, e, rows)
	ChaturElementMelee._vein(b, e, rows, 0.045)
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, 1.2, 0), Vector3(0.34, 0.16, 0.34))
	var lotus := [-0.16, 1.14, 0.16, 1.14, 0.3, 1.3, 0.4, 1.58, 0.2, 1.5, 0.12, 1.66, 0, 1.84, -0.12, 1.66, -0.2, 1.5, -0.4, 1.58, -0.3, 1.3]
	ChaturGearArt._mw_slab(b, lotus, Vector3.ZERO, 0.28, 0.035, GOLD)
	ChaturGearArt._mw_slab(b, [0, 1.2, 0.17, 1.44, 0, 1.72, -0.17, 1.44], Vector3.ZERO, 0.34, 0.02, p.main)
	ChaturGearArt._mw_core(b, g, Vector3(0, 1.44, 0), 0.1, 0.4, Basis.IDENTITY, false)
	ChaturElementMelee._halo(b, e, Vector3(0, 2.14, 0), 0.4, 0.09, Basis(Vector3.BACK, deg_to_rad(-8)) * Basis(Vector3.RIGHT, deg_to_rad(68)))
	return true


static func _flip(flat: Array, s: float) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		out.append_array([float(flat[i]) * s, float(flat[i + 1])])
	return out
