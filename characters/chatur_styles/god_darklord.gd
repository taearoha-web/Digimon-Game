extends RefCounted

const NAME := "ยมทัณฑ์มหิงสา"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const HORN := [0.1, 0.84, 0.5, 0.86, 0.78, 1.04, 0.9, 1.36, 0.86, 1.74, 0.54, 2.22, 0.66, 1.76, 0.62, 1.46, 0.5, 1.26, 0.34, 1.16, 0.1, 1.12]

const VEIN := [0.4, 0.99, 0.66, 1.13, 0.77, 1.38, 0.75, 1.72, 0.66, 1.94, 0.7, 1.42, 0.58, 1.2]

const SPIRE := [0.0, 1.7, 0.23, 1.84, 0.16, 2.0, 0.0, 2.3, -0.16, 2.0, -0.23, 1.84]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "scepter":
		return false
	var e := {"base": Color("e0203c"), "hi": Color("ff8f8f"), "deep": Color("8e1026")}
	var g := p.duplicate()
	g.metal = GOLD
	ChaturGearArt._rw_haft(b, g, -0.36, 0.74, 0.12, [])
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, 0.74, 0), Vector3(0.4, 0.13, 0.4))
	ChaturGearArt._p(b, MeshKit.cone(), p.dark, Vector3(0, 0.88, 0), Vector3(0.5, 0.2, 0.5), Vector3(180, 0, 0))
	for s in [-1.0, 1.0]:
		var horn := _flip(HORN, s * 0.92)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(horn, 0.05), Vector3.ZERO, 0.16, 0.04, GOLD)
		ChaturGearArt._mw_slab(b, horn, Vector3.ZERO, 0.24, 0.035, p.main)
		ChaturGearArt._mw_slab(b, _flip(VEIN, s * 0.92), Vector3.ZERO, 0.28, 0.01, p.hot, true)
	for k in 4:
		var turn := Basis(Vector3.UP, PI * 0.5 * k + PI * 0.25)
		ChaturGearArt._mw_slab(b, [0.06, 0.9, 0.34, 0.96, 0.42, 1.2, 0.36, 1.44, 0.3, 1.2, 0.22, 1.08, 0.06, 1.04], Vector3.ZERO, 0.1, 0.02, GOLD, false, turn)
	ChaturElementMelee._gem(b, e, Transform3D(Basis.IDENTITY, Vector3(0, 0.96, 0)), [[0, 0.0], [0.34, 0.33], [0.5, 0.33], [0.92, 0.0]], 6, 30.0)
	ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, 1.8, 0), Vector3(0.24, 0.1, 0.24))
	for k in 2:
		var turn := Basis(Vector3.UP, PI * 0.5 * k)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(SPIRE, 0.035), Vector3.ZERO, 0.08, 0.02, GOLD, false, turn)
		ChaturGearArt._mw_slab(b, SPIRE, Vector3.ZERO, 0.14, 0.02, p.main, false, turn)
	ChaturGearArt._mw_band(b, Vector3(0, 1.46, 0), 0.53, 0.46, 0.045, 0.0, Color("ff3550"), true, Basis(Vector3.BACK, deg_to_rad(-12)) * Basis(Vector3.RIGHT, deg_to_rad(68)), 12)
	return true


static func _flip(flat: Array, s: float) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		out.append_array([float(flat[i]) * s, float(flat[i + 1])])
	return out
