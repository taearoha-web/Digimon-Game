extends RefCounted

const NAME := "ค้อนสุริยกรรมวิษณุกรรม"

const GOLD := Color("ffc93c")
const HEAD_SCALE := 0.72
const GOLD_DK := Color("c98a12")

const FIRE := [-0.4, 0.36, -0.64, 0.44, -0.84, 0.56, -1.02, 0.74, -0.94, 0.42, -0.8, 0.2, -1.0, 0.08, -1.14, -0.08, -0.86, -0.14, -0.68, -0.24, -0.74, -0.48, -0.52, -0.4, -0.4, -0.34]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "hammer":
		return false
	var e := _energy(p)
	var g := p.duplicate()
	g.metal = GOLD.darkened(0.1)
	var bottom := GearedHammer.POMMEL_Y
	var top := GearedHammer.HANDLE_TOP
	var half := 0.11
	ChaturGearArt._rw_haft(b, g, bottom, top, half, [GearedHammer.SUPPORT + 0.16, 0.98])
	ChaturGearArt._p(b, MeshKit.cylinder(), p.deep, Vector3(0, GearedHammer.SUPPORT, 0), Vector3(half * 2.3, 0.26, half * 2.3))
	for y in [-0.08, 0.0, 0.08]:
		ChaturGearArt._p(b, MeshKit.cylinder(), p.main, Vector3(0, GearedHammer.SUPPORT + y, 0), Vector3(half * 2.45, 0.045, half * 2.45))
	# The great head is cut round its own middle, then set on the haft at HEAD_SCALE: a haft
	# as long as the other hammers' carries it out past the shoulder, clear of the face.
	var own := StarGearArt._builder()
	_head(own, p, e)
	var seat := Transform3D(Basis.from_scale(Vector3.ONE * HEAD_SCALE), GearedHammer.HEAD)
	for part: String in ["solid", "glow"]:
		(b[part] as SurfaceTool).append_from((own[part] as SurfaceTool).commit(), 0, seat)
		b[part + "_count"] += own[part + "_count"]
	return true


static func _head(b: Dictionary, p: Dictionary, e: Dictionary) -> void:
	var h := Vector3.ZERO
	ChaturGearArt._mw_slab(b, [-0.16, -0.5, 0.16, -0.5, 0.3, -0.26, -0.3, -0.26], h, 0.4, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, [-0.34, 0.2, -0.24, 0.32, 0.24, 0.32, 0.34, 0.2, 0.34, -0.2, 0.24, -0.32, -0.24, -0.32, -0.34, -0.2], h, 0.5, 0.05, p.dark)
	ChaturGearArt._mw_slab(b, [0.3, 0.34, 0.42, 0.34, 0.42, -0.34, 0.3, -0.34], h, 0.56, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, [0.4, 0.3, 0.52, 0.4, 0.68, 0.4, 0.68, -0.4, 0.52, -0.4, 0.4, -0.3], h, 0.64, 0.06, p.main)
	ChaturGearArt._mw_slab(b, [0.64, 0.44, 0.78, 0.4, 0.78, -0.4, 0.64, -0.44], h, 0.7, 0.04, GOLD)
	ChaturGearArt._mw_slab(b, [0.45, 0.045, 0.62, 0.07, 0.62, -0.07, 0.45, -0.045], h, 0.78, 0.0, e.base, true)
	var along := Basis(Vector3.UP, PI * 0.5)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.27, 8, 22.5), h + Vector3(0.785, 0, 0), 0.03, 0.01, e.base, true, along)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.16, 8, 22.5), h + Vector3(0.795, 0, 0), 0.03, 0.0, e.hi, true, along)
	ChaturGearArt._mw_slab(b, [-0.3, 0.36, -0.44, 0.36, -0.44, -0.34, -0.3, -0.34], h, 0.56, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, FIRE, h, 0.3, 0.04, GOLD)
	ChaturGearArt._mw_slab(b, [-0.48, 0.26, -0.68, 0.34, -0.84, 0.47, -0.95, 0.6, -0.85, 0.36, -0.7, 0.14, -0.48, 0.08], h, 0.36, 0.0, e.base, true)
	ChaturGearArt._mw_slab(b, [-0.48, 0.2, -0.66, 0.26, -0.8, 0.36, -0.66, 0.16, -0.48, 0.13], h, 0.4, 0.0, e.hi, true)
	ChaturGearArt._mw_slab(b, [-0.48, 0.0, -0.74, 0.04, -0.98, -0.04, -0.82, -0.09, -0.62, -0.18, -0.48, -0.2], h, 0.36, 0.0, e.base, true)
	ChaturGearArt._mw_slab(b, [-0.48, -0.04, -0.7, -0.02, -0.82, -0.05, -0.62, -0.12, -0.48, -0.14], h, 0.4, 0.0, e.hi, true)
	ChaturGearArt._mw_slab(b, [-0.3, 0.3, 0.3, 0.3, 0.22, 0.42, -0.22, 0.42], h, 0.42, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, [-0.19, 0.42, 0.19, 0.42, 0.13, 0.53, -0.13, 0.53], h, 0.3, 0.025, p.main)
	ChaturGearArt._mw_slab(b, [-0.12, 0.53, 0.12, 0.53, 0.07, 0.62, -0.07, 0.62], h, 0.2, 0.02, GOLD)
	ChaturElementMelee._shard(b, e, h + Vector3(0, 0.78, 0), 0.0, 0.38, 0.15)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.31, 12), h, 0.59, 0.0, e.base, true)
	ChaturGearArt._mw_slab(b, _gear(0.34, 0.25, 8), h, 0.6, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, ChaturGearArt._mw_ngon(0.2, 12), h, 0.64, 0.02, p.dark)
	for s in [-1.0, 1.0]:
		var xf := Transform3D(Basis(Vector3.RIGHT, s * PI * 0.5), h + Vector3(0, 0, s * 0.31))
		ChaturElementMelee._gem(b, e, xf, [[0, 0.17], [0.05, 0.11], [0.08, 0.0]], 8, 22.5)
		ChaturGearArt._mw_star(b, h + Vector3(0, 0, s * 0.39), 0.11, (e.hi as Color).lerp(Color.WHITE, 0.6), true, 1.0, 0.02)


static func _gear(r_out: float, r_in: float, n: int) -> Array:
	var out := []
	var step := TAU / float(n)
	for k in n:
		var a := step * k
		for q in [[-0.3, r_in], [-0.16, r_out], [0.16, r_out], [0.3, r_in]]:
			var t := a + step * float(q[0])
			out.append_array([cos(t) * float(q[1]), sin(t) * float(q[1])])
	return out


static func _energy(p: Dictionary) -> Dictionary:
	var base: Color = p.glow
	return {"base": base, "hi": base.lightened(0.5), "deep": (base as Color).lerp(Color("e0561a"), 0.6)}
