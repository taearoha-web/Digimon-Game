extends RefCounted

const NAME := "โล่จักรแก้วจตุรทิศ"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")
const C := Vector3(0.44, 0.04, 0.14)

const MID := Vector2(0, 0.08)
const R := 0.49

const FLAME := [-0.5, -0.14, 0.5, -0.14, 0.52, 0.2, 0.36, 0.5, 0.7, 1.0, 0.0, 0.74, -0.32, 0.5, -0.56, 0.2]

const TONGUE := [-0.24, 0.0, 0.24, 0.0, 0.2, 0.3, 0.44, 0.74, 0.0, 0.52, -0.26, 0.26]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "greatshield":
		return false
	var e := ChaturDivineDefender._energy(p)
	for f in [[0.0, 0.34, 0.5], [90.0, 0.3, 0.32], [-90.0, 0.3, 0.32], [180.0, 0.36, 0.58], [45.0, 0.2, 0.25], [-45.0, 0.2, 0.25], [135.0, 0.2, 0.25], [-135.0, 0.2, 0.25]]:
		var a := deg_to_rad(float(f[0]))
		var root := MID + Vector2(-sin(a), cos(a)) * (R + 0.03)
		var size := Vector2(float(f[1]), float(f[2]))
		_slab(b, ChaturDivineDefender._place(FLAME, root, size, a), -0.02, 0.12, 0.025, GOLD)
		if size.y > 0.28:
			_slab(b, ChaturDivineDefender._place(TONGUE, root, size, a), -0.02, 0.17, 0.0, (e.base as Color).lerp(e.hi, 0.35), true)
	_disc(b, R + 0.075, -0.02, 0.1, 0.025, GOLD)
	_disc(b, R + 0.04, -0.01, 0.15, 0.0, e.hi, true)
	_disc(b, R + 0.018, 0, 0.13, 0.02, p.metal)
	_disc(b, R, 0, 0.16, 0.04, p.main)
	_disc(b, R - 0.1, 0, 0.2, 0.02, p.dark)
	ChaturDivineDefender._field(b, e, _round(R - 0.125, 16, 11.25), MID, [[1.0, 0.1], [0.6, 0.18]], 0.25)
	var h := C + Vector3(MID.x, MID.y, 0.16)
	ChaturGearArt._mw_star(b, h, R - 0.13, GOLD.darkened(0.14), false, 1.0, 0.16, 0.0, 0.12, Basis(Vector3.BACK, PI * 0.25))
	ChaturGearArt._mw_star(b, h, R - 0.04, GOLD, false, 1.0, 0.2, 0.02, 0.17)
	ChaturDivineDefender._core(b, p, h + Vector3(0, 0, 0.04), 0.1, 0.2)
	ChaturGearArt._p(b, MeshKit.cylinder(), p.dark, Vector3(0.06, 0, 0), Vector3(0.09, 0.26, 0.09), Vector3(0, 0, 90))
	return true


static func _round(r: float, sides: int, start := 0.0) -> Array:
	var out := []
	for k in sides:
		var a := deg_to_rad(start) + TAU * k / float(sides)
		out.append_array([MID.x + cos(a) * r, MID.y + sin(a) * r])
	return out


static func _disc(b: Dictionary, r: float, z: float, thick: float, bevel: float, color: Color, glow := false) -> void:
	_slab(b, _round(r, 20, 9.0), z, thick, bevel, color, glow)


static func _slab(b: Dictionary, flat: Array, z: float, thick: float, bevel: float, color: Color, glow := false) -> void:
	ChaturGearArt._mw_slab(b, flat, C + Vector3(0, 0, z), thick, bevel, color, glow)
