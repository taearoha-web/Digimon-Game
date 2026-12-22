extends RefCounted

const NAME := "ศรครุฑพรหมาสตร์"
const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const ARM := [0.0, 0.5, 0.085, -0.13, 0.8, 0.09, -0.25, 1.08, 0.085, -0.3, 1.34, 0.075, -0.25, 1.58, 0.062, -0.12, 1.76, 0.05, 0.05, 1.86, 0.036, 0.22, 1.9, 0.0]

const WING := [0.0, 0.5, -0.11, 0.8, -0.21, 1.08, -0.25, 1.34, -0.2, 1.57, -0.08, 1.74, 0.04, 1.83,
	-0.46, 2.08, -0.37, 1.78, -0.84, 1.92, -0.53, 1.5, -1.0, 1.52, -0.57, 1.16, -0.95, 1.04, -0.5, 0.74, -0.16, 0.5]

const VEINS := [[-0.16, 1.8, -0.43, 2.04, 0.07], [-0.34, 1.56, -0.79, 1.89, 0.1], [-0.4, 1.27, -0.94, 1.5, 0.11], [-0.36, 0.92, -0.89, 1.04, 0.1]]

const COVERT := [-0.02, 0.56, -0.13, 0.82, -0.23, 1.08, -0.27, 1.34, -0.22, 1.56, -0.1, 1.72,
	-0.34, 1.72, -0.3, 1.5, -0.5, 1.46, -0.38, 1.2, -0.54, 1.1, -0.36, 0.9, -0.42, 0.72, -0.12, 0.58]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "bow":
		return false
	var hot: Color = p.hot
	var pale: Color = (p.glow as Color).lerp(Color.WHITE, 0.4)
	ChaturGearArt._rw_bar(b, [0.0, -0.62, 0.08, 0.0, -0.3, 0.1, 0.0, 0.3, 0.1, 0.0, 0.62, 0.08], p.main, 1.0, GOLD)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3.ZERO, Vector3(0.22, 0.34, 0.22))
	for y in [-0.21, 0.21]:
		ChaturGearArt._p(b, MeshKit.cylinder(), GOLD, Vector3(0, y, 0), Vector3(0.27, 0.08, 0.27))
	for s in [-1.0, 1.0]:
		var wing := _flip2(WING, s)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(wing, 0.035), Vector3(0, 0, -0.05), 0.07, 0.02, GOLD)
		ChaturGearArt._mw_slab(b, wing, Vector3(0, 0, -0.05), 0.11, 0.02, (p.main as Color).lightened(0.1))
		for k in VEINS.size():
			var v: Array = VEINS[k]
			var mid := Vector2(lerpf(v[0], v[2], 0.4), lerpf(v[1], v[3], 0.4))
			ChaturDivineArcher._blade(b, p, [v[0], s * float(v[1]), float(v[4]) * 0.6, mid.x, s * mid.y, v[4], v[2], s * float(v[3]), 0.0], 0.5, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.0)), hot.lerp(p.glow, 0.7))
		ChaturGearArt._mw_slab(b, _flip2(COVERT, s), Vector3(0, 0, 0.0), 0.1, 0.022, GOLD)
		ChaturGearArt._rw_bar(b, ChaturDivineArcher._flip(ARM, s), GOLD, 1.0, GOLD_DK)
		ChaturGearArt._rw_bar(b, ChaturDivineArcher._flip([-0.02, 0.56, 0.03, -0.13, 0.8, 0.036, -0.25, 1.08, 0.034, -0.3, 1.34, 0.03, -0.25, 1.57, 0.022, -0.13, 1.74, 0.0], s), p.main, 2.6, p.deep)
		ChaturDivineArcher._gem(b, p, Vector3(0.07, s * 1.86, 0.06), 0.06, 0.09, Basis(Vector3.RIGHT, PI * 0.5), pale, 6, 0.5)
	var c := Vector3(-0.26, 0, 0.0)
	for s in [-1.0, 1.0]:
		ChaturGearArt._rw_bar(b, [-0.36, s * 0.2, 0.055, -0.52, s * 0.25, 0.05, -0.68, s * 0.17, 0.036, -0.76, s * 0.04, 0.0], GOLD, 1.0, GOLD_DK)
		ChaturGearArt._rw_bar(b, [0.0, s * 0.4, 0.05, -0.14, s * 0.3, 0.05, -0.24, s * 0.2, 0.045], GOLD, 1.0, GOLD_DK)
	ChaturDivineArcher._blade(b, p, [-0.4, 0.0, 0.06, -0.58, 0.0, 0.13, -0.98, 0.0, 0.0], 0.7, Transform3D.IDENTITY, hot.lerp(p.glow, 0.35))
	ChaturGearArt._mw_band(b, c, 0.27, 0.185, 0.16, 0.03, GOLD, false, Basis.IDENTITY, 8)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.19, 12), c, 0.12, 0.02, p.deep)
	ChaturDivineArcher._gem(b, p, c + Vector3(0, 0, 0.06), 0.17, 0.22, Basis(Vector3.RIGHT, PI * 0.5), hot.lerp(p.glow, 0.4), 8, 0.5)
	ChaturGearArt._mw_star(b, c + Vector3(0, 0, 0.17), 0.11, pale.lerp(Color.WHITE, 0.5), true, 0.7, 0.03)
	ChaturGearArt._l(b, [0.24, -1.9, 0, 0.24, 0, 0, 0.24, 1.9, 0], 0.024, p.glow, true)
	return true


static func _flip2(flat: Array, s: float) -> Array:
	var out := flat.duplicate()
	for i in range(1, out.size(), 2):
		out[i] = float(out[i]) * s
	return out
