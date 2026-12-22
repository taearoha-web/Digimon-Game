extends RefCounted
## มณีเมขลา, the goddess of the sea and the rain who plays with her jewel before the thunder:
## a pearl-white shaft, a gold wave breaking over the hand, a naga's tail for a pommel and,
## over the silk, her great jewel held up by lotus claws. The silk itself (three storeys)
## and its pearl strings are GearedUmbrella's.

const NAME := "ฉัตรมณีเมขลา"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("d9971c")
const PEARL := Color("f6fffb")
const SEA := Color("17a08c")

## A breaking wave, for the hero's left; mirrored for the right.
const WAVE := [0.04, -0.09, 0.2, -0.1, 0.33, -0.02, 0.42, 0.13, 0.41, 0.29, 0.31, 0.37, 0.21, 0.32, 0.2, 0.23, 0.26, 0.2, 0.29, 0.25, 0.33, 0.2, 0.31, 0.11, 0.23, 0.05, 0.13, 0.06, 0.04, 0.12]
const FOAM := [0.05, -0.05, 0.19, -0.055, 0.29, 0.01, 0.36, 0.14, 0.355, 0.25, 0.32, 0.12, 0.24, 0.025, 0.13, 0.015, 0.05, 0.05]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != GearedUmbrella.KIND:
		return false
	var s := GearedUmbrella.spec("chatur_umbrella_parasol")
	var q := GearedUmbrella.palette("chatur_umbrella_parasol")
	UmbrellaFrame.shaft(b, q, float(s.tip) - 0.5)
	_tail(b, q, p)
	_wave(b, q, p)
	_jewel(b, q, p, float(s.tip))
	return true


## The naga's tail: gold, coiling to a fin of three flames round a drop of light.
static func _tail(b: Dictionary, q: Dictionary, p: Dictionary) -> void:
	UmbrellaFrame._curve(b, GOLD, [0, -0.15, 0.0, -0.24, 0.05, -0.32, 0.02, -0.41, -0.05, -0.46], 0.04)
	for side: float in [-1.0, 0.0, 1.0]:
		ChaturGearArt._flame(b, Vector3(-0.04 + 0.03 * side, -0.42 - 0.02 * absf(side), 0), 0.24 - 0.05 * absf(side), 0.1, PI - 0.25 + side * 0.62, GOLD if side != 0.0 else p.main, side, 0.035)
	StarGearArt._ring_at(b, Vector3(0.0, -0.21, 0), 0.055, 0.2, GOLD_DK, Vector3.ZERO)
	UmbrellaFrame._b(b, q.gem, Vector3(0.045, -0.335, 0.03), Vector3.ONE * 0.05, true)


## The guard: a wave breaking to each side, foam of pearl on its back, the class light in
## the middle.
static func _wave(b: Dictionary, q: Dictionary, p: Dictionary) -> void:
	var y := 0.27
	for side: float in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, _flip(WAVE, side, 0.92), Vector3(0, y, 0), 0.07, 0.018, GOLD)
		ChaturGearArt._mw_slab(b, _flip(FOAM, side, 0.92), Vector3(0, y, 0), 0.095, 0.012, SEA)
		for d: Array in [[0.38, 0.33, 0.055], [0.43, 0.22, 0.045], [0.33, 0.4, 0.04]]:
			UmbrellaFrame._b(b, PEARL, Vector3(side * d[0] * 0.92, y + d[1] * 0.92, 0), Vector3.ONE * d[2])
	UmbrellaFrame._c(b, GOLD, Vector3(0, y - 0.05, 0), Vector3(0.15, 0.05, 0.15))
	UmbrellaFrame._petals(b, PEARL, Vector3(0, y - 0.03, 0), 8, 0.15, 0.075, 38.0)
	for z: float in [-1.0, 1.0]:
		ChaturGearArt._mw_star(b, Vector3(0, y + 0.03, z * 0.075), 0.1, q.glow, true, 0.7, 0.03)


## Her jewel: a great cut stone in lotus claws, two rings of light turning about it, a
## needle of gold over all.
static func _jewel(b: Dictionary, q: Dictionary, p: Dictionary, tip: float) -> void:
	var c := Vector3(0, tip - 0.27, 0)
	UmbrellaFrame._c(b, GOLD, c + Vector3(0, -0.26, 0), Vector3(0.17, 0.05, 0.17))
	UmbrellaFrame._c(b, GOLD_DK, c + Vector3(0, -0.22, 0), Vector3(0.11, 0.05, 0.11))
	UmbrellaFrame._petals(b, PEARL, c + Vector3(0, -0.22, 0), 8, 0.24, 0.12, 16.0)
	UmbrellaFrame._petals(b, p.main, c + Vector3(0, -0.2, 0), 8, 0.2, 0.09, 42.0, 0.5)
	for k in 4:
		var a := TAU * (float(k) + 0.5) / 4.0
		var out := Vector3(cos(a), 0, sin(a))
		StarGearArt._line(b, [c + Vector3(0, -0.2, 0) + out * 0.04, c + Vector3(0, -0.1, 0) + out * 0.15, c + Vector3(0, 0.04, 0) + out * 0.155, c + Vector3(0, 0.13, 0) + out * 0.1] as Array[Vector3], 0.016, GOLD)
	_stone(b, c, 0.135, 0.17, q.gem)
	StarGearArt._ring_at(b, c, 0.23, 0.05, q.glow, Vector3(26, 0, 16), true)
	StarGearArt._ring_at(b, c, 0.2, 0.05, GOLD, Vector3(-34, 0, 50))
	UmbrellaFrame._k(b, GOLD, c + Vector3(0, 0.22, 0), Vector3(0.05, 0.13, 0.05))
	ChaturGearArt._star4(b, c + Vector3(0, 0.27, 0), 0.1, Color("f4fffa"), true, 0.5, 0.02)


## A cut stone: eight sides, a flat crown and a pointed foot, each facet its own shade.
static func _stone(b: Dictionary, c: Vector3, r: float, h: float, color: Color) -> void:
	var st: SurfaceTool = b["glow"]
	var rows := [[-1.0, 0.0], [0.15, 1.0], [0.6, 0.72], [0.8, 0.0]]
	var n := 8
	for row in rows.size() - 1:
		for k in n:
			var a0 := TAU * float(k) / n
			var a1 := TAU * float(k + 1) / n
			var pts: Array[Vector3] = []
			for v: Array in [[row, a0], [row, a1], [row + 1, a1], [row + 1, a0]]:
				var w: Array = rows[v[0]]
				pts.append(c + Vector3(cos(v[1]) * r * float(w[1]), h * float(w[0]), sin(v[1]) * r * float(w[1])))
			var lit := [0.0, 0.55, 0.22, 0.75, 0.1, 0.42, -0.2, 0.32][(k + row * 3) % 8] as float
			var shade := color.lerp(Color.WHITE, lit) if lit >= 0.0 else color.darkened(-lit)
			for t: Array in [[0, 1, 2], [0, 2, 3]]:
				var nrm := (pts[t[2]] - pts[t[0]]).cross(pts[t[1]] - pts[t[0]])
				if nrm.length() < 0.000001:
					continue
				for i: int in t:
					st.set_color(shade)
					st.set_normal(nrm.normalized())
					st.add_vertex(pts[i])
				b["glow_count"] += 3


static func _flip(flat: Array, side: float, k: float) -> Array:
	var out := []
	for i in range(0, flat.size(), 2):
		out.append_array([float(flat[i]) * side * k, float(flat[i + 1]) * k])
	return out
