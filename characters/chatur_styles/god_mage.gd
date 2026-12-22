extends RefCounted

const NAME := "คทาตรีเนตรมหาเทพ"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const FACE := -22.0

const LID := [0.03, 1.56, 0.24, 1.64, 0.44, 1.82, 0.57, 2.05, 0.62, 2.3, 0.6, 2.5, 0.8, 2.72, 0.55, 2.68, 0.46, 2.84, 0.41, 3.16, 0.2, 2.86, 0.31, 2.62, 0.4, 2.3, 0.35, 2.02, 0.22, 1.84, 0.03, 1.74]

const VEIN := [0.3, 1.84, 0.45, 2.04, 0.51, 2.3, 0.49, 2.5, 0.42, 2.68, 0.45, 2.3, 0.4, 2.06]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "staff":
		return false
	_staff(b, p)
	return true


static func _staff(b: Dictionary, p: Dictionary) -> void:
	ChaturDivineMage._haft(b, p, -0.96, 1.4, 0.115, [-0.5, 0.36, 0.9])
	ChaturDivineMage._cup(b, p, 1.42, 0.28)
	var turn := Basis(Vector3.UP, deg_to_rad(FACE))
	var eye := Vector3(0, 2.26, 0)
	var light: Color = (p.glow as Color).lerp(Color.WHITE, 0.35)
	for s in [-1.0, 1.0]:
		var lid := _flip(LID, s)
		ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(lid, 0.05), Vector3.ZERO, 0.15, 0.035, GOLD, false, turn)
		ChaturGearArt._mw_slab(b, lid, Vector3.ZERO, 0.22, 0.03, p.main, false, turn)
		ChaturGearArt._mw_slab(b, _flip(VEIN, s), Vector3.ZERO, 0.29, 0.0, light, true, turn)
	ChaturGearArt._mw_band(b, eye, 0.3, 0.23, 0.1, 0.025, GOLD, false, turn, 10)
	ChaturDivineMage._halo(b, p, eye, 0.2, 0.028, turn, 14)
	ChaturDivineMage._gem(b, p, eye + Vector3(0, -0.06, 0), 0.15, 0.9, turn, Color(0, 0, 0, 0), 6, 0.56)
	ChaturGearArt._mw_slab(b, [-0.2, 2.8, 0.2, 2.8, 0.1, 3.0, -0.1, 3.0], Vector3.ZERO, 0.24, 0.03, GOLD, false, turn)
	ChaturDivineMage._gem(b, p, Vector3(0, 3.02, 0), 0.1, 0.54, turn, (p.hot as Color).lerp(p.glow, 0.35), 4, 0.8)


static func _flip(flat: Array, s: float) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		out.append_array([float(flat[i]) * s, float(flat[i + 1])])
	return out
