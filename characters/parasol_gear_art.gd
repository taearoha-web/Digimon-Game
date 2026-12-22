class_name ParasolGearArt
extends RefCounted
## What the umbrella mage wears, in every armour family (StarGearArt, SetGearArt,
## Star500GearArt, DivineOutfitArt and ChaturGearArt call in here for "parasol"): a silk
## wrap bodice, half parasols on the shoulders, a sash tied in a bow over a skirt of
## painted petals, petal cuffs and a small parasol worn on the hair, which grows into a
## lotus crown under a royal tiered parasol. Everything goes into the family's own builder
## (StarGearArt's solid and glow surfaces, vertex colours), in ChibiGear bone frames.
##
## [param p] is the family's palette (metal, edge, cloth, gem, dark); [param rank] how
## grand: 0-3 the star tiers, 4 the ★250 set, 5 the ★350, 6 the ★500.

const PINK := Color("ff9ab8")
const PEARL := Color("fff8f0")


## The family palette with the silks of the class drawn from it.
static func dress(p: Dictionary) -> Dictionary:
	var out := p.duplicate()
	var cloth: Color = p.cloth
	out["silk"] = cloth
	var tint: Color = p.get("tint", PINK)
	out["blush"] = cloth.lerp(tint, 0.72)
	out["light"] = (p.edge as Color).lerp(tint, 0.12)
	out["leaf"] = p.gem
	return out


# --- Geometry -------------------------------------------------------------------

static func _tri(b: Dictionary, a: Vector3, c: Vector3, d: Vector3, ca: Color, cc: Color, cd: Color, hint: Vector3, glow := false) -> void:
	var normal := (c - a).cross(d - a)
	if normal.length_squared() < 1.0e-14:
		return
	normal = normal.normalized()
	# Wound clockwise seen from the lit side: the material is two-sided and turns the
	# normal of a back face.
	var row := [[a, ca], [c, cc], [d, cd]]
	if normal.dot(hint) < 0.0:
		normal = -normal
	else:
		row = [[a, ca], [d, cd], [c, cc]]
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	for v in row:
		st.set_color(v[1])
		st.set_normal(normal)
		st.add_vertex(v[0])
	b[layer + "_count"] += 3


static func _quad(b: Dictionary, a: Vector3, c: Vector3, d: Vector3, e: Vector3, c0: Color, c1: Color, hint: Vector3, glow := false) -> void:
	# a, c on the near edge (c0), d, e on the far one (c1): a-c-d-e round the quad.
	_tri(b, a, c, d, c0, c0, c1, hint, glow)
	_tri(b, a, d, e, c0, c1, c1, hint, glow)


## A silk petal hanging down from [param at] in [param basis] (x across, -y down, z out):
## narrow at the waist, full and round at the hem, creased down its middle, kicked out by
## [param kick] at the hem and trimmed in [param rim]. A flower is painted on when
## [param flower] is given.
static func petal(b: Dictionary, at: Vector3, basis: Basis, length: float, w: float, kick: float, silk: Array, rim: Color, edge := 0.006, flower: Variant = null, heart := Color("ffc93c"), glow := false) -> void:
	var rows := 7
	var mid := []
	var lefts := []
	var rights := []
	var rims_l := []
	var rims_r := []
	var cols := []
	for i in rows + 1:
		var u := float(i) / rows
		var half := w * 0.5 * (lerpf(0.52, 1.0, smoothstep(0.0, 0.62, u)) if u < 0.62 else sqrt(maxf(0.0, 1.0 - pow((u - 0.62) / 0.38, 2.0))))
		var z := kick * u * u
		var y := -length * u
		var bulge := w * 0.13 * sin(PI * minf(u * 1.05, 1.0))
		mid.append(at + basis * Vector3(0, y, z + bulge))
		lefts.append(at + basis * Vector3(-half, y, z))
		rights.append(at + basis * Vector3(half, y, z))
		rims_l.append(at + basis * Vector3(-half - edge, y - edge * u, z - 0.001))
		rims_r.append(at + basis * Vector3(half + edge, y - edge * u, z - 0.001))
		cols.append((silk[0] as Color).lerp(silk[1], u / 0.5) if u < 0.5 else (silk[1] as Color).lerp(silk[2], (u - 0.5) / 0.5))
	var out := basis * Vector3(0, 0.2, 1)
	for i in rows:
		_quad(b, lefts[i], mid[i], mid[i + 1], lefts[i + 1], cols[i], cols[i + 1], out + basis * Vector3(-0.6, 0, 0), glow)
		_quad(b, mid[i], rights[i], rights[i + 1], mid[i + 1], (cols[i] as Color).darkened(0.06), (cols[i + 1] as Color).darkened(0.06), out + basis * Vector3(0.6, 0, 0), glow)
		if edge > 0.0 and i > 0:
			_quad(b, rims_l[i], lefts[i], lefts[i + 1], rims_l[i + 1], rim, rim, out)
			_quad(b, rights[i], rims_r[i], rims_r[i + 1], rights[i + 1], rim, rim, out)
	if flower is Color:
		var u := 0.7
		var lean := atan2(2.0 * kick * u, length)
		blossom(b, at + basis * Vector3(0, -length * u, kick * u * u + w * 0.13 * sin(PI * u * 1.05) + 0.002), basis * Basis(Vector3.RIGHT, -lean), w * 0.27, flower, heart)


## A flat five-petalled flower facing the basis' +z.
static func blossom(b: Dictionary, at: Vector3, basis: Basis, r: float, color: Color, heart: Color, glow := false) -> void:
	var n := basis * Vector3.BACK
	for k in 5:
		var a := TAU * k / 5.0
		var d := basis * Vector3(sin(a), cos(a), 0)
		var s := basis * Vector3(cos(a), -sin(a), 0)
		var mid := at + d * r * 0.62 + n * r * 0.1
		_tri(b, at, mid + s * r * 0.36, at + d * r, color, color, color, n, glow)
		_tri(b, at, at + d * r, mid - s * r * 0.36, color, color.darkened(0.05), color.darkened(0.05), n, glow)
	for k in 5:
		var a := TAU * k / 5.0
		var c := TAU * (k + 1) / 5.0
		_tri(b, at + n * r * 0.2, at + n * r * 0.12 + basis * Vector3(sin(a), cos(a), 0) * r * 0.26, at + n * r * 0.12 + basis * Vector3(sin(c), cos(c), 0) * r * 0.26, heart, heart, heart, n, glow)


## An open parasol: the canopy's rim lies in the basis' xz plane at [param at], its crown
## up +y. Panels take the colours of [param silks] in turn, scalloped between the ribs.
## [param from] and [param to] (degrees) cut it to a sector.
static func canopy(b: Dictionary, at: Vector3, basis: Basis, r: float, h: float, n: int, silks: Array, rib: Color, hem: Variant = null, from := 0.0, to := 360.0, beads := true, glow := false) -> void:
	var rings := 3
	var point := func(u: float, deg: float, dip: float) -> Vector3:
		var a := deg_to_rad(deg)
		var out := sin(u * 1.4) / sin(1.4) * (1.0 - dip * 0.1 * u)
		return at + basis * Vector3(sin(a) * r * out, h * (cos(u * 1.4) - cos(1.4)) / (1.0 - cos(1.4)) + dip * h * 0.1 * u, cos(a) * r * out)
	var step := (to - from) / n
	for i in n:
		var a0 := from + step * i
		var a1 := a0 + step
		var am := (a0 + a1) * 0.5
		var silk: Color = silks[i % silks.size()]
		var hint := basis * Vector3(sin(deg_to_rad(am)), 1.0, cos(deg_to_rad(am)))
		for j in rings:
			var u0 := float(j) / rings
			var u1 := float(j + 1) / rings
			var c0 := silk.darkened(0.14 - 0.14 * u0)
			var c1 := silk.darkened(0.14 - 0.14 * u1)
			_quad(b, point.call(u0, a0, 0.0), point.call(u0, am, 1.0), point.call(u1, am, 1.0), point.call(u1, a0, 0.0), c0, c1, hint, glow)
			_quad(b, point.call(u0, am, 1.0), point.call(u0, a1, 0.0), point.call(u1, a1, 0.0), point.call(u1, am, 1.0), c0.darkened(0.07), c1.darkened(0.07), hint, glow)
		if hem is Color:
			var lift := basis * Vector3(0, r * 0.012, 0) + hint.normalized() * r * 0.012
			for half in 2:
				var h0 := a0 if half == 0 else am
				var h1 := am if half == 0 else a1
				var d0 := 0.0 if half == 0 else 1.0
				var d1 := 1.0 - d0
				_quad(b, (point.call(0.86, h0, d0) as Vector3) + lift, (point.call(0.86, h1, d1) as Vector3) + lift, (point.call(1.0, h1, d1) as Vector3) + lift, (point.call(1.0, h0, d0) as Vector3) + lift, hem, hem, hint, glow)
	var count := n if to - from >= 359.0 else n + 1
	for i in count:
		var deg := from + step * i
		var a := deg_to_rad(deg)
		var side := basis * Vector3(cos(a), 0, -sin(a)) * r * 0.028
		var hint := basis * Vector3(sin(a), 1.0, cos(a))
		var up := hint.normalized() * r * 0.03
		for j in rings:
			var p0: Vector3 = (point.call(float(j) / rings, deg, 0.0) as Vector3) + up
			var p1: Vector3 = (point.call(float(j + 1) / rings, deg, 0.0) as Vector3) + up
			_quad(b, p0 - side, p0 + side, p1 + side, p1 - side, rib, rib, hint)
		if beads:
			var tip: Vector3 = point.call(1.03, deg, 0.0)
			bead(b, tip, basis, r * 0.075, rib)


## A small eight-faced bead.
static func bead(b: Dictionary, at: Vector3, basis: Basis, r: float, color: Color, glow := false) -> void:
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var hint := basis * Vector3(sx, sy, sz)
				_tri(b, at + basis * Vector3(sx * r, 0, 0), at + basis * Vector3(0, sy * r * 1.2, 0), at + basis * Vector3(0, 0, sz * r), color, color.lightened(0.12) if sy > 0.0 else color.darkened(0.12), color, hint, glow)


## The class emblem: an open parasol seen from above, facing +z.
static func emblem(b: Dictionary, at: Vector3, r: float, p: Dictionary, glow := false, n := 8) -> void:
	var q := dress(p)
	canopy(b, at, Basis(Vector3.RIGHT, PI * 0.5), r, r * 0.32, n, [q.silk, q.light] if not glow else [PINK, PEARL], p.metal, null, 0.0, 360.0, r > 0.03, glow)
	bead(b, at + Vector3(0, 0, r * 0.36), Basis.IDENTITY, r * 0.17, p.gem, true)


## A folded ribbon loop (one side of a bow) lying in the basis' xy plane.
static func _loop(b: Dictionary, at: Vector3, basis: Basis, side: float, s: float, color: Color, rim: Color) -> void:
	var up := basis * Vector3(0, 1, 0)
	var out := basis * Vector3(side, 0.12, 0)
	var n := basis * Vector3.BACK
	var tip_u := at + out * s + up * s * 0.42
	var tip_d := at + out * s * 0.94 - up * s * 0.3
	var mid := at + out * s * 0.62 + n * s * 0.2 + up * s * 0.05
	for t in [[at + up * s * 0.09, tip_u, mid, color.lightened(0.08)], [tip_u, tip_d, mid, color.darkened(0.1)], [tip_d, at - up * s * 0.09, mid, color]]:
		_tri(b, t[0], t[1], t[2], t[3], t[3], t[3], n)
	var trim := up * s * 0.06
	_quad(b, at + up * s * 0.09 + n * 0.001, tip_u + n * 0.001, tip_u + trim, at + up * s * 0.13, rim, rim, n)
	_quad(b, tip_u + n * 0.001, tip_d + n * 0.001, tip_d + out * s * 0.05, tip_u + out * s * 0.05, rim, rim, n)


## A bow with two falling tails.
static func bow(b: Dictionary, at: Vector3, basis: Basis, s: float, color: Color, rim: Color, tails: float) -> void:
	for side in [-1.0, 1.0]:
		_loop(b, at, basis, side, s, color, rim)
		if tails > 0.0:
			ribbon(b, at + basis * Vector3(side * s * 0.1, -s * 0.05, -0.002), basis * Basis(Vector3.BACK, side * 0.2), tails * (1.0 if side < 0.0 else 0.86), s * 0.34, color, rim)
	bead(b, at + basis * Vector3(0, 0, s * 0.1), basis, s * 0.17, rim)


## A falling silk ribbon with a swallow-tail end and a gold hem.
static func ribbon(b: Dictionary, at: Vector3, basis: Basis, length: float, w: float, color: Color, rim: Color) -> void:
	var n := basis * Vector3.BACK
	var last_l := at + basis * Vector3(-w * 0.32, 0, 0)
	var last_r := at + basis * Vector3(w * 0.32, 0, 0)
	for i in range(1, 6):
		var u := i / 5.0
		var sway := sin(u * 4.2) * w * 0.35
		var half := lerpf(0.32, 0.55, u) * w
		var l := at + basis * Vector3(sway - half, -length * u, sin(u * 5.0) * w * 0.2)
		var r := at + basis * Vector3(sway + half, -length * u, sin(u * 5.0 + 0.6) * w * 0.2)
		var c := rim if i == 5 else (color.lightened(0.05) if i % 2 == 0 else color.darkened(0.05))
		_quad(b, last_l, last_r, r, l, c, c, n)
		if i == 5:
			_tri(b, l, l.lerp(r, 0.5), l - basis * Vector3(0, w * 0.5, 0), color, color, color, n)
			_tri(b, r, l.lerp(r, 0.5), r - basis * Vector3(0, w * 0.5, 0), color, color, color, n)
		last_l = l
		last_r = r


## A tassel on a cord with a gold cap.
static func tassel(b: Dictionary, at: Vector3, length: float, color: Color, cap: Color) -> void:
	StarGearArt._part(b, MeshKit.box(), cap, at - Vector3(0, length * 0.2, 0), Vector3(0.003, length * 0.4, 0.003))
	bead(b, at - Vector3(0, length * 0.42, 0), Basis.IDENTITY, length * 0.1, cap)
	var top := at - Vector3(0, length * 0.46, 0)
	for k in 5:
		var a := TAU * k / 5.0
		var c := TAU * (k + 1) / 5.0
		var d0 := Vector3(sin(a), 0, cos(a)) * length * 0.13
		var d1 := Vector3(sin(c), 0, cos(c)) * length * 0.13
		_quad(b, top + d0 * 0.4, top + d1 * 0.4, top + d1 - Vector3(0, length * 0.54, 0), top + d0 - Vector3(0, length * 0.54, 0), color, color.lightened(0.15), d0 + d1)


# --- Worn pieces ----------------------------------------------------------------

## The wrap bodice: two lapels crossing over a pearl underlayer, a gold-hemmed collar, the
## parasol brooch, and at the back two petals hanging clear of the wing roots.
static func chest(b: Dictionary, p: Dictionary, rank: int) -> void:
	var q := dress(p)
	var g: Color = p.metal
	StarGearArt._shape(b, [Vector2(-0.09, 0.07), Vector2(0, 0.03), Vector2(0.09, 0.07), Vector2(0.084, -0.07), Vector2(0, -0.1), Vector2(-0.084, -0.07)], Vector3(0, 0, 0.07), 0.018, q.light)
	for side in [-1.0, 1.0]:
		# The right lapel lies over the left.
		var z := 0.083 if side < 0.0 else 0.09
		var lapel := [Vector2(side * 0.098, 0.088), Vector2(side * 0.05, 0.088), Vector2(-side * 0.052, -0.05), Vector2(-side * 0.02, -0.098), Vector2(side * 0.082, -0.07), Vector2(side * 0.106, -0.01), Vector2(side * 0.112, 0.05)]
		var pts: Array[Vector2] = []
		pts.assign(lapel)
		StarGearArt._shape(b, pts, Vector3(0, 0, z), 0.02, q.silk if side > 0.0 else (q.silk as Color).lerp(q.blush, 0.45))
		StarGearArt._line(b, [Vector3(side * 0.052, 0.092, z + 0.004), Vector3(side * 0.012, 0.03, z + 0.02), Vector3(-side * 0.05, -0.052, z + 0.008)], 0.0058, g)
		StarGearArt._line(b, [Vector3(side * 0.07, 0.088, z + 0.006), Vector3(side * 0.03, 0.026, z + 0.02), Vector3(-side * 0.032, -0.06, z + 0.01)], 0.0026, q.light)
	blossom(b, Vector3(0.068, 0.02, 0.112), Basis(Vector3.UP, 0.25), 0.024, PEARL, p.gem)
	if rank >= 1:
		blossom(b, Vector3(0.082, -0.026, 0.104), Basis(Vector3.UP, 0.3), 0.015, q.blush, p.metal)
	emblem(b, Vector3(0, -0.046, 0.124), 0.027 + 0.002 * rank, p)
	# The back: the bodice, two long petals beside the wing roots and a bow over them.
	var back := Basis(Vector3.UP, PI)
	StarGearArt._shape(b, [Vector2(-0.1, 0.086), Vector2(0.1, 0.086), Vector2(0.086, -0.06), Vector2(0, -0.09), Vector2(-0.086, -0.06)], Vector3(0, 0, -0.094), 0.014, q.silk)
	for side in [-1.0, 1.0]:
		var lean := back * Basis(Vector3.BACK, side * 0.16) * Basis(Vector3.RIGHT, 0.1)
		petal(b, Vector3(side * 0.05, 0.075, -0.108), lean, 0.2 + 0.012 * rank, 0.095, 0.03, [q.silk, q.silk, q.blush], g, 0.005, PEARL, p.metal)
	if rank >= 4:
		StarGearArt._ring_at(b, Vector3(0, -0.046, 0.12), 0.047, 0.004, p.get("glow", PINK), Vector3(90, 0, 0), true)


## Half parasols for pauldrons, over a petal sleeve; two tiers of them from the sets on.
static func pauldron(b: Dictionary, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p)
	var tilt := Basis(Vector3.BACK, -side * 0.62)
	var top := Vector3(side * 0.03, 0.006, 0)
	for k in 5:
		var yaw := side * (PI * 0.5) + (float(k) - 2.0) * 0.72
		var out := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.5)
		petal(b, top + Vector3(sin(yaw) * 0.045, 0.0, cos(yaw) * 0.045), out, 0.088, 0.066, 0.012, [q.blush, q.light, q.light], p.metal, 0.0035)
	var r := 0.088 + 0.004 * rank
	canopy(b, top + tilt * Vector3(0, 0.0, 0), tilt, r, r * 0.62, 8, [q.silk, q.light], p.metal, p.metal if rank >= 2 else null)
	var crown := top + tilt * Vector3(0, r * 0.62, 0)
	if rank >= 4:
		canopy(b, top + tilt * Vector3(0, r * 0.56, 0), tilt, r * 0.52, r * 0.38, 8, [q.light, q.blush], p.metal, null, 0.0, 360.0, false)
		crown = top + tilt * Vector3(0, r * 0.94, 0)
	StarGearArt._part(b, MeshKit.cone(), p.metal, crown + tilt * Vector3(0, 0.018, 0), Vector3(0.014, 0.04, 0.014), Vector3(0, 0, -side * rad_to_deg(0.62)))
	bead(b, crown + tilt * Vector3(0, 0.044, 0), tilt, 0.011, p.gem, true)
	if rank >= 1:
		tassel(b, top + tilt * Vector3(side * r * 1.0, 0.0, 0.0), 0.06 + 0.005 * rank, q.silk if rank < 6 else PINK, p.metal)


## The sash and the petal skirt: long at the back and sides, parted in front for the legs.
static func belt(b: Dictionary, p: Dictionary, rank: int) -> void:
	var q := dress(p)
	var g: Color = p.metal
	StarGearArt._ring_at(b, Vector3(0, 0.088, -0.005), 0.146, 0.075, q.dark, Vector3.ZERO)
	StarGearArt._ring_at(b, Vector3(0, 0.09, -0.005), 0.151, 0.018, g, Vector3.ZERO)
	var grow := 0.008 * mini(rank, 4)
	# The under-petals, light and longer, showing between the painted ones.
	for deg in [66.0, 111.0, 156.0, 204.0, 249.0, 294.0]:
		_skirt(b, deg, 0.142, 0.27 + grow, 0.118, 0.07, [q.blush, q.light, q.light], g, null, p.metal)
	for deg in [48.0, 88.5, 133.5, 180.0, 226.5, 271.5, 312.0]:
		var near := absf(deg - 180.0) > 120.0
		_skirt(b, deg, 0.15, (0.18 if near else 0.225) + grow, 0.12 if not near else 0.1, 0.075, [q.silk, q.silk, q.blush], g, PEARL, p.metal)
	# Two short petals in front under the knot, and the sash's tails at the hip.
	for side in [-1.0, 1.0]:
		petal(b, Vector3(side * 0.034, 0.07, 0.132), Basis(Vector3.UP, side * 0.2) * Basis(Vector3.BACK, side * 0.14), 0.13 + grow, 0.075, 0.01, [q.silk, q.blush, q.light], g, 0.004)
	var hip := Vector3(0.09, 0.085, 0.118)
	var turn := Basis(Vector3.UP, 0.62)
	bow(b, hip, turn, 0.062, q.blush, g, 0.19 + grow)
	emblem(b, Vector3(0, 0.086, 0.14), 0.034, p)
	# The great bow of the sash behind.
	var back := Basis(Vector3.UP, PI)
	bow(b, Vector3(0, 0.095, -0.162), back, 0.1 + 0.004 * rank, q.blush, g, 0.2 + grow)
	if rank >= 2:
		for side in [-1.0, 1.0]:
			tassel(b, Vector3(side * 0.142, 0.07, 0.066), 0.1, q.silk if rank < 6 else PINK, g)
	if rank >= 4:
		StarGearArt._ring_at(b, Vector3(0, 0.066, -0.005), 0.154, 0.007, p.get("glow", PINK), Vector3.ZERO, true)


static func _skirt(b: Dictionary, deg: float, r: float, length: float, w: float, kick: float, silk: Array, rim: Color, flower: Variant, heart: Color) -> void:
	var yaw := deg_to_rad(deg)
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.16)
	petal(b, Vector3(sin(yaw) * r, 0.082, cos(yaw) * r - 0.005), basis, length, w, kick, silk, rim, 0.005, flower, heart)


## The headpiece: a circlet with a flower at the brow and a parasol worn tilted on the hair
## with blossoms and ribbons; a hat of it for the sets; the ★500's lotus crown under a
## royal tiered parasol.
static func helm(b: Dictionary, p: Dictionary, rank: int) -> void:
	var q := dress(p)
	var g: Color = p.metal
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	StarGearArt._ring_at(b, Vector3(0, 0.205, 0.01), 0.2, 0.018, g, Vector3(-8, 0, 0))
	var brow := Vector3(0, 0.222, 0.206)
	if rank < 4:
		for side in [-1.0, 1.0]:
			_leaf(b, brow + Vector3(side * 0.02, 0.0, -0.004), Basis(Vector3.BACK, -side * 1.15), 0.05, 0.026, q.blush, g)
		blossom(b, brow, tilt, 0.034, PEARL, p.gem)
		# The parasol, tilted over the left ear.
		var r := 0.125 + 0.012 * rank
		var lean := Basis(Vector3.BACK, -0.7) * Basis(Vector3.RIGHT, -0.12)
		var at := Vector3(0.13, 0.31, -0.015)
		canopy(b, at, lean, r, r * 0.52, 8, [q.silk, q.light], g, g if rank >= 1 else null)
		_finial(b, at + lean * Vector3(0, r * 0.52, 0), lean, 0.05 + 0.006 * rank, p)
		StarGearArt._line(b, [at + lean * Vector3(0, r * 0.4, 0), at - lean * Vector3(0, 0.12, 0)], 0.006, g)
		var root := Vector3(0.196, 0.238, 0.06)
		var face := Basis(Vector3.UP, 0.85)
		for k in 2:
			ribbon(b, root + Vector3(0.004, -0.01, -0.02 * k), face * Basis(Vector3.BACK, 0.1 + 0.16 * k), 0.15 + 0.012 * rank - 0.03 * k, 0.03, q.blush if k == 0 else q.silk, g)
		blossom(b, root + face * Vector3(0, 0, 0.012), face, 0.044, PEARL, p.gem)
		blossom(b, root + face * Vector3(-0.036, 0.034, 0.006), face, 0.028, q.blush, g)
		if rank >= 1:
			blossom(b, root + face * Vector3(0.032, 0.026, 0.0), face, 0.024, q.silk, g)
		if rank >= 2:
			_leaf(b, Vector3(-0.194, 0.225, 0.05), Basis(Vector3.UP, -0.85) * Basis(Vector3.BACK, 0.5), 0.08, 0.036, q.blush, g)
			_leaf(b, Vector3(-0.194, 0.225, 0.045), Basis(Vector3.UP, -0.85) * Basis(Vector3.BACK, -0.35), 0.07, 0.032, q.light, g)
		if rank == 3:
			for k in 8:
				var a := TAU * k / 8.0
				tassel(b, at + lean * Vector3(sin(a) * r, 0, cos(a) * r), 0.04, q.blush, g)
		return
	if rank < 6:
		# The sets' parasol hat: worn well back, its rim clear of the face.
		var lean := Basis(Vector3.RIGHT, -0.3)
		var at := Vector3(0, 0.305, -0.045)
		canopy(b, at, lean, 0.235, 0.125, 10, [q.silk, q.light], g, g)
		canopy(b, at + lean * Vector3(0, 0.1, 0), lean, 0.105, 0.075, 10, [q.light, q.blush], g, null, 0.0, 360.0, false)
		_finial(b, at + lean * Vector3(0, 0.175, 0), lean, 0.07, p)
		for side in [-1.0, 1.0]:
			tassel(b, at + lean * Vector3(side * 0.232, 0.0, 0.03), 0.13, q.silk, g)
			_leaf(b, brow + Vector3(side * 0.022, 0.0, -0.006), Basis(Vector3.BACK, -side * 1.05), 0.066, 0.032, q.blush, g)
			for k in 2:
				ribbon(b, Vector3(side * (0.06 + 0.05 * k), 0.24, -0.2), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, side * (0.1 + 0.14 * k)), 0.2 - 0.04 * k, 0.032, q.blush if k == 0 else q.silk, g)
		blossom(b, brow + Vector3(0, 0.008, 0.004), tilt, 0.044, PEARL, p.gem)
		if rank == 5:
			# The sky set: a rainbow over the hat.
			var tints := [Color("ff9ab8"), Color("ffe08a"), Color("9af0c8"), Color("8ad8ff"), Color("b89aff")]
			for k in tints.size():
				_arc(b, Vector3(0, 0.3, -0.13), 0.31 - 0.013 * k, 24.0, 156.0, 0.0072, tints[k])
		return
	# ★500: an open lotus round the head and the three-tiered royal parasol over it.
	for k in 9:
		var a := deg_to_rad((k - 4) * 26.0)
		var tall := 0.15 - 0.013 * absf(k - 4.0)
		var basis := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.24)
		_leaf(b, Vector3(sin(a) * 0.202, 0.2, cos(a) * 0.202 + 0.008), basis, tall, 0.062, PINK if k % 2 == 0 else q.light, g)
	blossom(b, brow + Vector3(0, 0.006, 0.02), tilt, 0.034, PEARL, p.gem)
	chatra(b, Vector3(0, 0.365, -0.03), Basis(Vector3.RIGHT, -0.1), 0.135, p, [q.light, PINK])
	for side in [-1.0, 1.0]:
		var face := Basis(Vector3.UP, side * 0.95)
		blossom(b, Vector3(side * 0.205, 0.2, 0.05), face, 0.046, PINK, g)
		tassel(b, Vector3(side * 0.215, 0.175, 0.05), 0.13, PINK, g)
	StarGearArt._ring_at(b, Vector3(0, 0.435, -0.035), 0.215, 0.007, p.get("gold", PEARL), Vector3(-6, 0, 0), true)


## The royal parasol: three canopies, each smaller, on a gold staff.
static func chatra(b: Dictionary, at: Vector3, basis: Basis, r: float, p: Dictionary, silks: Array) -> void:
	var y := 0.0
	for k in 3:
		var s := r * (1.0 - 0.27 * k)
		canopy(b, at + basis * Vector3(0, y, 0), basis, s, s * 0.52, 8, silks if k % 2 == 0 else [silks[1], silks[0]], p.metal, p.metal, 0.0, 360.0, k == 0)
		y += s * 0.52
	StarGearArt._part(b, MeshKit.cylinder(), p.metal, at + basis * Vector3(0, y * 0.35, 0), Vector3(0.014, y * 1.1, 0.014), basis.get_euler() * 180.0 / PI)
	_finial(b, at + basis * Vector3(0, y, 0), basis, r * 0.5, p)


static func _finial(b: Dictionary, at: Vector3, basis: Basis, h: float, p: Dictionary) -> void:
	bead(b, at + basis * Vector3(0, h * 0.12, 0), basis, h * 0.2, p.metal)
	StarGearArt._part(b, MeshKit.cone(), p.metal, at + basis * Vector3(0, h * 0.5, 0), Vector3(h * 0.22, h * 0.6, h * 0.22), basis.get_euler() * 180.0 / PI)
	bead(b, at + basis * Vector3(0, h * 0.9, 0), basis, h * 0.17, p.gem, true)


## An upright petal with a gold rim, facing the basis' +z.
static func _leaf(b: Dictionary, at: Vector3, basis: Basis, h: float, w: float, fill: Color, rim: Color) -> void:
	var outline := [Vector2(0, -0.04), Vector2(0.42, 0.22), Vector2(0.5, 0.46), Vector2(0.3, 0.76), Vector2(0, 1.0), Vector2(-0.3, 0.76), Vector2(-0.5, 0.46), Vector2(-0.42, 0.22)]
	var n := basis * Vector3.BACK
	for face: float in [1.0, -1.0]:
		for i in outline.size():
			var o0: Vector2 = outline[i]
			var o1: Vector2 = outline[(i + 1) % outline.size()]
			var a := at + basis * Vector3(o0.x * w, o0.y * h, 0)
			var c := at + basis * Vector3(o1.x * w, o1.y * h, 0)
			var mid := Vector2(0, 0.45)
			var ia := mid + (o0 - mid) * 0.74
			var ic := mid + (o1 - mid) * 0.74
			var lift := n * face * w * 0.05
			var a2 := at + basis * Vector3(ia.x * w, ia.y * h, 0) + lift
			var c2 := at + basis * Vector3(ic.x * w, ic.y * h, 0) + lift
			_quad(b, a, c, c2, a2, rim, rim, n * face)
			_tri(b, a2, c2, at + basis * Vector3(0, h * 0.4, 0) + n * face * w * 0.16, fill, fill, fill.lightened(0.18), n * face)


static func _arc(b: Dictionary, c: Vector3, r: float, a0: float, a1: float, thick: float, color: Color) -> void:
	for i in 18:
		var u0 := deg_to_rad(lerpf(a0, a1, i / 18.0))
		var u1 := deg_to_rad(lerpf(a0, a1, (i + 1) / 18.0))
		var d0 := Vector3(cos(u0), sin(u0), 0)
		var d1 := Vector3(cos(u1), sin(u1), 0)
		_quad(b, c + d0 * (r - thick), c + d1 * (r - thick), c + d1 * (r + thick), c + d0 * (r + thick), color, color, Vector3.BACK, true)


## Petals opening round the cuff over a gold band, the parasol on the shin.
static func boots(b: Dictionary, p: Dictionary, rank: int) -> void:
	var q := dress(p)
	var g: Color = p.metal
	StarGearArt._ring_at(b, Vector3(0, -0.014, 0), 0.066, 0.026, q.silk, Vector3.ZERO)
	StarGearArt._ring_at(b, Vector3(0, -0.004, 0), 0.069, 0.009, g, Vector3.ZERO)
	var n := 7
	for k in n:
		var yaw := TAU * k / n
		var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.5)
		petal(b, Vector3(sin(yaw) * 0.064, -0.012, cos(yaw) * 0.064), basis, 0.07 + 0.004 * rank, 0.064, 0.012, [q.silk, q.blush, q.light], g, 0.0035)
	if rank >= 2:
		for k in 5:
			var yaw := TAU * (k + 0.5) / 5.0
			_leaf(b, Vector3(sin(yaw) * 0.066, 0.0, cos(yaw) * 0.066), Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.42), 0.05 + 0.004 * rank, 0.036, q.light if k % 2 else q.blush, g)
	emblem(b, Vector3(0, 0.002, 0.082), 0.026 + 0.0015 * rank, p)
	if rank >= 4:
		StarGearArt._ring_at(b, Vector3(0, 0.01, 0), 0.071, 0.005, p.get("glow", PINK), Vector3.ZERO, true)


static func ring(b: Dictionary, p: Dictionary, rank: int) -> void:
	StarGearArt._ring_at(b, Vector3.ZERO, 0.024, 0.015, p.metal, Vector3(0, 0, 90))
	var at := Vector3(0, 0, 0.03)
	if rank >= 2:
		for k in 8:
			_leaf(b, at - Vector3(0, 0, 0.004), Basis(Vector3.BACK, TAU * (k + 0.5) / 8.0), 0.03, 0.014, dress(p).blush, p.metal)
	emblem(b, at, 0.02 + 0.0008 * rank, p)


static func amulet(b: Dictionary, p: Dictionary, rank: int) -> void:
	var q := dress(p)
	StarGearArt._line(b, [Vector3(-0.075, 0.09, 0.053), Vector3(-0.04, 0.022, 0.105), Vector3(0, -0.012, 0.12), Vector3(0.04, 0.022, 0.105), Vector3(0.075, 0.09, 0.053)], 0.0038, p.metal)
	for side in [-1.0, 1.0]:
		bead(b, Vector3(side * 0.04, 0.022, 0.107), Basis.IDENTITY, 0.009, p.gem, true)
	var at := Vector3(0, -0.02, 0.134)
	if rank >= 2:
		for k in 8:
			_leaf(b, at - Vector3(0, 0, 0.004), Basis(Vector3.BACK, TAU * (k + 0.5) / 8.0), 0.046, 0.02, q.blush if k % 2 else q.light, p.metal)
	emblem(b, at, 0.03 + 0.001 * rank, p)
	tassel(b, at - Vector3(0, 0.03, 0), 0.05, q.silk if rank < 6 else PINK, p.metal)


## One piece into a family's builder; false when the part is not one of these.
static func add(b: Dictionary, part: String, p: Dictionary, rank: int, side := 1.0) -> void:
	match part:
		"chest": chest(b, p, rank)
		"pauldron": pauldron(b, p, rank, side)
		"belt": belt(b, p, rank)
		"helm": helm(b, p, rank)
		"boots": boots(b, p, rank)
		"ring": ring(b, p, rank)
		"amulet": amulet(b, p, rank)


## The ★200 divine edition's pieces, over DivineOutfitArt's dyed trims.
static func divine_piece(part: String, colors: Dictionary, side := 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Parasol_" + part
	var key := "parasoldivine_%s_%d" % [part, int(side)]
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		add(b, part, {"metal": colors.metal, "edge": PEARL, "cloth": Color("e0405c"), "gem": colors.gem, "dark": colors.pants}, 3, side)
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	return root


# --- The ★ chatur regalia: Manimekhala, goddess of the sea and its rain ----------

const SEA := Color("2fd6a8")
const ABYSS := Color("0f5a5e")
const LOTUS := Color("ff8fb4")


## The regalia's silks: aquamarine and pearl on gold, with the class's pink lotuses.
static func chatur_palette() -> Dictionary:
	return {"metal": ChaturGearArt.GA_GOLD, "edge": ChaturGearArt.GA_PEARL, "cloth": SEA, "gem": Color("7ae8ff"), "dark": ABYSS,
		"glow": Color("b0ffe8"), "gold": Color("ffe9a8"), "tint": Color("a8ffe4")}


## One regalia piece: the class's own cut, with Thai gold flame-work, pearls and her jewel.
static func chatur(b: Dictionary, part: String, side := 1.0) -> void:
	var p := chatur_palette()
	var gold: Color = p.metal
	match part:
		"chest":
			chest(b, p, 6)
			# The jewelled collar.
			for k in 7:
				var a := deg_to_rad((k - 3) * 24.0)
				ChaturGearArt._ga_leaf(b, Vector3(sin(a) * 0.07, 0.112 - cos(a) * 0.05, 0.104 - absf(k - 3.0) * 0.012), 0.042, 0.056, PI + a * 0.9, gold, SEA if k % 2 == 1 else PEARL, 0.006)
			jewel(b, Vector3(0, 0.045, 0.128), 0.026, gold)
		"pauldron":
			pauldron(b, p, 6, side)
			for k in 3:
				ChaturGearArt._ga_kranok(b, Vector3(side * (0.03 + 0.045 * k), 0.05 - 0.035 * k, -0.05), 0.2 - 0.035 * k, 0.1 - 0.012 * k, -side * (0.35 + 0.5 * k), gold if k != 1 else SEA, side, false, 0.01)
			blossom(b, Vector3(side * 0.05, 0.03, 0.098), Basis(Vector3.UP, side * 0.3), 0.034, LOTUS, gold)
		"belt":
			belt(b, p, 6)
			# The long front panel under the knot, pearls round the girdle.
			ChaturGearArt._ga_leaf(b, Vector3(0, 0.06, 0.142), 0.082, 0.25, PI, gold, SEA, 0.007)
			blossom(b, Vector3(0, -0.07, 0.162), Basis.IDENTITY, 0.026, LOTUS, gold)
			for s in [-1.0, 1.0]:
				ChaturGearArt._ga_kranok(b, Vector3(s * 0.045, 0.08, 0.14), 0.1, 0.052, -s * 1.9, gold, s, false, 0.007)
			for k in 16:
				var a := TAU * k / 16.0
				bead(b, Vector3(sin(a) * 0.158, 0.052 - 0.012 * absf(sin(a * 4.0)), cos(a) * 0.158 - 0.005), Basis.IDENTITY, 0.0085, PEARL)
			jewel(b, Vector3(0, 0.088, 0.152), 0.03, gold)
		"helm":
			_mekhala_crown(b, p)
		"boots":
			boots(b, p, 6)
			for s in [-1.0, 1.0]:
				ChaturGearArt._ga_kranok(b, Vector3(s * 0.062, -0.01, -0.02), 0.11, 0.055, -s * 0.5, gold, s, false, 0.007, Basis(Vector3.UP, s * 0.9))
			jewel(b, Vector3(0, 0.02, 0.09), 0.02, gold)
		"ring":
			ring(b, p, 6)
		"amulet":
			amulet(b, p, 6)


## Her jewel: a cut stone in gold that throws a small cross of light.
static func jewel(b: Dictionary, at: Vector3, r: float, gold: Color) -> void:
	ChaturGearArt._ga_gem(b, at, r * 1.5, r * 2.0, Color("7ae8ff"), Basis.IDENTITY, gold)
	ChaturGearArt._star4(b, at + Vector3(0, 0, 0.014), r * 1.5, Color("e8fff8"), true, 0.4)


## The Thai crown: a pearl band with flame-work, lotus petals, ear ornaments, and tiers of
## parasols climbing into a gold spire.
static func _mekhala_crown(b: Dictionary, p: Dictionary) -> void:
	var gold: Color = p.metal
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	StarGearArt._ring_at(b, Vector3(0, 0.203, 0.01), 0.2, 0.03, gold, Vector3(-8, 0, 0))
	StarGearArt._ring_at(b, Vector3(0, 0.224, 0.008), 0.197, 0.014, SEA, Vector3(-8, 0, 0))
	for k in 11:
		var a := deg_to_rad((k - 5) * 17.0)
		bead(b, Vector3(sin(a) * 0.214, 0.206 + cos(a) * 0.028, cos(a) * 0.211 + 0.01), Basis.IDENTITY, 0.009, PEARL)
	for k in 9:
		var a := deg_to_rad((k - 4) * 25.0)
		var tall := (0.135 if k % 2 == 0 else 0.1) - 0.006 * absf(k - 4.0)
		var basis := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.18)
		_leaf(b, Vector3(sin(a) * 0.2, 0.225, cos(a) * 0.2 + 0.008), basis, tall, 0.06, SEA if k % 2 == 0 else PEARL, gold)
	chatra(b, Vector3(0, 0.35, -0.03), Basis(Vector3.RIGHT, -0.1), 0.15, p, [SEA, PEARL])
	StarGearArt._part(b, MeshKit.cone(), gold, Vector3(0, 0.665, -0.062), Vector3(0.022, 0.16, 0.022), Vector3(-5.7, 0, 0))
	for s: float in [-1.0, 1.0]:
		var face := Basis(Vector3.UP, s * 0.75)
		ChaturGearArt._ga_kranok(b, Vector3(s * 0.212, 0.15, 0.045), 0.2, 0.09, -s * 0.42, gold, s, false, 0.01, face)
		ChaturGearArt._ga_kranok(b, Vector3(s * 0.216, 0.165, 0.052), 0.12, 0.05, -s * 0.42, SEA, s, false, 0.012, face)
		blossom(b, Vector3(s * 0.214, 0.168, 0.07), face, 0.034, LOTUS, gold)
		tassel(b, Vector3(s * 0.216, 0.14, 0.055), 0.12, Color("a8ffe4"), gold)
	# Rain behind the head: a rainbow arch, as thin as the other crowns' halos.
	var tints := [LOTUS, Color("ffe08a"), Color("8affd0"), Color("7ad8ff")]
	for k in tints.size():
		_arc(b, Vector3(0, 0.27, -0.12), 0.335 - 0.013 * k, 8.0, 172.0, 0.0056, tints[k])
	jewel(b, Vector3(0, 0.245, 0.222), 0.03, gold)
