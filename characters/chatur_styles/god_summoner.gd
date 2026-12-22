extends RefCounted

const NAME := "ประทีปแก้วอนันตนาคราช"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")

const HOOD := [0.0, 1.3, 0.24, 1.34, 0.5, 1.5, 0.68, 1.72, 0.76, 1.98, 0.9, 2.36, 0.58, 2.18, 0.5, 2.64, 0.21, 2.36, 0.0, 2.8]

const PEARL := Vector3(0, 1.88, 0)


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "lantern":
		return false
	var g := {"gold": GOLD, "dk": GOLD_DK}
	var e := {"base": Color("45e6cf"), "hi": Color("dcfff7"), "deep": Color("1fb7a6")}
	var j_e := {"base": Color("8ff5e4"), "hi": Color.WHITE, "deep": Color("45e6cf")}
	ChaturRoyalRanged._haft(b, p, g, -0.92, 1.14, 0.11, [])
	var coil := []
	for i in 19:
		var t := float(i) / 18.0
		var a := TAU * 2.25 * t
		var r := lerpf(0.13, 0.17, t)
		coil.append_array([cos(a) * r, lerpf(0.36, 1.12, t), sin(a) * r])
	ChaturGearArt._l(b, coil, 0.05, GOLD)
	ChaturRoyalRanged._lotus(b, p, g, Vector3(0, 1.12, 0), 0.3, 0.2)
	var hood := HOOD + _mirror(HOOD).slice(2, HOOD.size() - 2)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_grow(hood, 0.055), Vector3.ZERO, 0.13, 0.04, GOLD)
	ChaturGearArt._mw_slab(b, hood, Vector3.ZERO, 0.2, 0.035, p.main)
	ChaturGearArt._mw_slab(b, [0, 1.42, 0.36, 1.58, 0.5, 1.9, 0.36, 2.18, 0, 2.42, -0.36, 2.18, -0.5, 1.9, -0.36, 1.58], Vector3.ZERO, 0.25, 0.02, p.deep)
	for j in [[0.0, 2.74, 0.15, 0.3], [0.48, 2.58, 0.12, 0.22], [-0.48, 2.58, 0.12, 0.22], [0.82, 2.3, 0.1, 0.18], [-0.82, 2.3, 0.1, 0.18]]:
		var tip := Vector2(float(j[0]), float(j[1]))
		var o := Vector2(PEARL.x, PEARL.y)
		var d := (tip - o).normalized()
		var n := Vector2(-d.y, d.x) * 0.05
		var foot := o + d * 0.4
		var end := o.lerp(tip, 0.93)
		ChaturGearArt._mw_slab(b, [foot.x - n.x, foot.y - n.y, foot.x + n.x, foot.y + n.y, end.x, end.y], Vector3.ZERO, 0.25, 0.012, GOLD)
		var at := o.lerp(tip, 0.72)
		var turn := Basis(Vector3.BACK, atan2(-d.x, d.y))
		ChaturElementMelee._gem(b, j_e, Transform3D(turn * Basis.from_scale(Vector3(float(j[2]), float(j[3]), 0.36)), Vector3(at.x, at.y, 0)), [[-0.5, 0.0], [0.1, 0.5], [0.5, 0.0]], 4)
	ChaturGearArt._mw_band(b, PEARL, 0.44, 0.33, 0.3, 0.035, GOLD, false, Basis.IDENTITY, 8)
	ChaturElementMelee._gem(b, e, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), PEARL), [[-0.32, 0.0], [-0.22, 0.24], [0.0, 0.33], [0.22, 0.24], [0.32, 0.0]], 8, 22.5)
	ChaturGearArt._mw_star(b, PEARL, 0.19, Color.WHITE, true, 0.7, 0.67)
	return true


static func _mirror(flat: Array) -> Array:
	var out := []
	for i in range(flat.size() - 2, -1, -2):
		out.append_array([-float(flat[i]), float(flat[i + 1])])
	return out
