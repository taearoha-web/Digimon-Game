extends RefCounted

const NAME := "ปืนอสนีรามสูร"
const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const ROUND := Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0))

const AXE := [0.26, 0.08, 0.5, 0.08, 0.62, 0.02, 0.72, 0.06, 0.76, -0.1, 0.7, -0.26, 0.56, -0.4, 0.575, -0.24, 0.5, -0.12, 0.38, -0.06, 0.28, -0.04]

const ORB := Vector3(0.05, 0.53, 0.0)


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "pistol":
		return false
	var mz := TwinPistols.MUZZLE
	var y := mz.y
	var hot: Color = p.hot
	var pale: Color = (p.glow as Color).lerp(Color.WHITE, 0.45)
	ChaturDivineGunslinger._frame(b, p, p.dark, (p.dark as Color).lightened(0.25), p.main, GOLD)
	ChaturGearArt._rw_bar(b, [-0.15, -0.26, 0.058, 0.0, -0.245, 0.058], GOLD, 1.3, GOLD_DK)
	ChaturGearArt._rw_bar(b, [-0.2, 0.21, 0.1, -0.02, 0.215, 0.13, 0.3, 0.215, 0.13, 0.37, 0.2, 0.1], p.main, 0.9, GOLD)
	ChaturGearArt._rw_bar(b, [-0.08, 0.06, 0.07, 0.3, 0.06, 0.07], p.dark, 1.2, (p.dark as Color).lightened(0.25))
	ChaturGearArt._rw_bar(b, [0.3, y, 0.085, mz.x - 0.04, y, 0.085], p.metal, 1.0, (p.metal as Color).darkened(0.12))
	ChaturGearArt._rw_bar(b, [0.4, y, 0.1, 0.45, y, 0.1], GOLD, 1.0, GOLD_DK)
	for side in [-1.0, 1.0]:
		ChaturGearArt._rw_bar(b, [-0.15, 0.19, 0.012, 0.0, 0.28, 0.036, 0.1, 0.16, 0.036, 0.31, 0.25, 0.008], pale.lerp(Color.WHITE, 0.5), 0.5, Color(0, 0, 0, 0), Transform3D(Basis.IDENTITY, Vector3(0, 0, side * 0.118)), true)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.15, 8, 22.5), Vector3(mz.x - 0.07, y, 0), 0.1, 0.022, GOLD, false, ROUND)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.glow, Vector3(mz.x - 0.01, y, 0), Vector3(0.13, 0.03, 0.13), Vector3(0, 0, 90), true)
	ChaturGearArt._rw_ring(b, Vector3(mz.x - 0.005, y, 0), 0.08, 0.026, 1.0, hot, hot, Basis(Vector3.UP, PI * 0.5), true, 10)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(AXE, 0.026), Vector3.ZERO, 0.07, 0.02, GOLD)
	ChaturGearArt._mw_slab(b, AXE, Vector3.ZERO, 0.1, 0.022, p.metal)
	ChaturDivineGunslinger._blade(b, p, [0.72, 0.09, 0.0, 0.78, -0.1, 0.055, 0.72, -0.27, 0.055, 0.55, -0.44, 0.0], 0.7)
	for side in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.075, 8, 22.5), Vector3(0.61, -0.11, side * 0.045), 0.03, 0.01, GOLD)
		ChaturDivineGunslinger._gem(b, p, Vector3(0.61, -0.11, side * 0.06), 0.052, 0.06, Basis(Vector3.RIGHT, side * PI * 0.5), Color(0, 0, 0, 0), 6, 0.5)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.12, 8, 22.5), Vector3(ORB.x, 0.36, 0), 0.05, 0.015, GOLD, false, Basis(Vector3.RIGHT, PI * 0.5))
	for k in 4:
		var xf := Transform3D(Basis(Vector3.UP, PI * 0.5 * k), Vector3(ORB.x, 0.36, 0))
		ChaturGearArt._rw_bar(b, [0.07, 0.0, 0.04, 0.17, 0.08, 0.04, 0.19, 0.2, 0.03, 0.13, 0.31, 0.0], GOLD, 1.0, GOLD_DK, xf)
	ChaturDivineGunslinger._gem(b, p, ORB, 0.135, 0.29, Basis.IDENTITY, (p.glow as Color).lerp(Color.WHITE, 0.15), 8, 0.5)
	ChaturGearArt._rw_bar(b, [-0.18, 0.23, 0.045, -0.25, 0.31, 0.028, -0.23, 0.36, 0.01], GOLD, 1.0, GOLD_DK)
	return true
