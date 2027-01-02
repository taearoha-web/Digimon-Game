extends RefCounted
## The gunslinger's Chatur set (ClassSuit): an ace of the frontier in charcoal navy, lemon and
## gunsteel. He: a cattleman's hat with a star on its band, holsters on both thighs, the long
## tails of his duster. She: the hat pinned up on one side under a plume, tails cut like a
## swallow's. In both hands a long-barrelled revolver, blued steel inlaid with lemon gold.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const C := preload("res://characters/regalia/couture.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const PALETTE := {"metal": Color("aab4c4"), "edge": Color("dbe2ec"), "gold": Color("ffd02a"), "cloth": Color("35425f"), "gem": Color("ffd61f"),
	"dark": Color("191f2d"), "glow": Color("20283a"), "lemon": Color("ffd61f"), "deep": Color("1f2739"), "blued": Color("38445c")}
const PARTS := {"armor": ["waist", "thigh"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"pistol": 1.0}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _hat(b, p, girl)
		"waist":
			_tails(b, p, girl)
			_kerchief(b, p, girl)
		"thigh": _holster(b, p, side)


# --- The hat ------------------------------------------------------------------------------

## Where the crown meets the brim, and how the hat sits: tipped back off his brow.
const SEAT := Vector3(0, 0.208, -0.004)
const ROUND := Vector2(0.164, 0.172)


## Her crown runs a little deeper in front, over a quiff.
static func _round(a: float, girl: bool) -> Vector2:
	return Vector2(ROUND.x, ROUND.y + (0.02 * smoothstep(0.1, 1.0, cos(a)) if girl else 0.0))


static func _sit(girl: bool) -> Basis:
	return Basis(Vector3.RIGHT, -0.11) * Basis(Vector3.BACK, -0.06 if girl else 0.03)


## A point of the crown: [param a] round it (radians, 0 in front), [param u] up its wall
## (0..1), then over the top to its middle (1..2); [param out] off the felt.
static func _felt(a: float, u: float, girl: bool, out := 0.0) -> Vector3:
	const TALL := 0.172
	var base := _round(a, girl)
	var s := sin(a)
	var c := cos(a)
	# The front is pinched between finger and thumb.
	var pinch := (exp(-pow((absf(a) - 0.72) / 0.36, 2.0))) * (0.1 if girl else 0.2)
	if u <= 1.0:
		var f := 1.0 - (0.07 if girl else 0.13) * u - 0.12 * pow(u, 3.4)
		f -= pinch * smoothstep(0.3, 1.0, u)
		var y := TALL * (u - 0.07 * u * u) * (1.0 - (0.04 if girl else 0.1) * maxf(0.0, c) * u)
		return Vector3(s * (base.x * f + out), y, c * (base.y * f + out))
	var k := 2.0 - u
	var w := (0.81 if girl else 0.75) - pinch
	var x := s * w * k
	var z := c * w * k
	var rim := TALL * 0.93 * (1.0 - (0.04 if girl else 0.1) * maxf(0.0, c) * k)
	var swell := 0.016 * sin(PI * minf(1.0, (1.0 - k) * 2.2))
	var crease := 0.036 * exp(-pow(x / 0.25, 2.0)) * (1.0 - pow(absf(z) / 0.95, 5.0)) * smoothstep(0.0, 0.28, 1.0 - k)
	return Vector3(x * base.x, rim + swell * (1.0 - exp(-pow(x / 0.3, 2.0))) - crease, z * base.y)


## A point of the brim, [param u] from the crown out to its edge.
static func _brim(a: float, u: float, girl: bool) -> Vector3:
	var base := _round(a, girl)
	var s := absf(sin(a))
	var curl := 0.058 * pow(s, 2.4)
	var wide := 0.08 - 0.01 * pow(s, 2.0)
	var fall := 0.014 * pow(maxf(0.0, cos(a)), 2.0) + 0.008 * pow(maxf(0.0, -cos(a)), 2.0)
	if girl and sin(a) > 0.0:
		# Pinned up on her left.
		var pin := exp(-pow((a - 1.45) / 0.62, 2.0))
		curl = lerpf(curl, 0.105, pin)
		wide = lerpf(wide, 0.036, pin)
	return Vector3(sin(a) * (base.x + wide * u), curl * pow(u, 1.9) - fall * u * u, cos(a) * (base.y + wide * u))


static func _hat(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var sit := _sit(girl)
	var felt: Color = p.cloth
	const N := 36
	# The crown, darker in its creases.
	var pts := []
	var cols := []
	var outs := []
	for u: float in [0.0, 0.25, 0.5, 0.72, 0.88, 1.0, 1.12, 1.3, 1.5, 1.74, 2.0]:
		var line := []
		var tint := []
		var out := []
		for k in N + 1:
			var a := -PI + TAU * k / N
			line.append(SEAT + sit * _felt(a, u, girl))
			var deep := 0.0
			if u > 1.05:
				deep = 0.34 * exp(-pow(sin(a) * (2.0 - u) / 0.3, 2.0)) * smoothstep(1.05, 1.3, u)
			else:
				deep = 0.24 * exp(-pow((absf(a) - 0.72) / 0.3, 2.0)) * smoothstep(0.3, 0.8, u) + 0.16 * (1.0 - smoothstep(0.0, 0.3, u))
			tint.append(felt.lightened(0.10 * smoothstep(0.5, 1.0, u) * (1.0 - smoothstep(1.0, 1.4, u))).darkened(deep))
			out.append(sit * Vector3(sin(a), 0.15 if u < 0.95 else 2.0, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)
	# The brim, both faces, bound in lemon.
	for face in 2:
		pts = []
		cols = []
		for u: float in [0.0, 0.3, 0.58, 0.82, 1.0]:
			var line := []
			var tint := []
			for k in N + 1:
				var a := -PI + TAU * k / N
				line.append(SEAT + sit * (_brim(a, u, girl) + Vector3(0, 0.0 if face == 0 else -0.006 * (1.0 - 0.8 * u), 0)))
				tint.append(felt.darkened(0.26 * (1.0 - smoothstep(0.0, 0.5, u))) if face == 0 else (p.deep as Color).darkened(0.35 * (1.0 - u)))
			pts.append(line)
			cols.append(tint)
		H.grid(b, pts, cols, sit.y * (1.0 if face == 0 else -1.0))
	var rim := []
	for k in N + 1:
		rim.append(SEAT + sit * _brim(-PI + TAU * k / N, 1.0, girl))
	K.tube(b, rim, [0.0052], [p.lemon], 5)
	# The band: lemon silk between two cords of steel.
	pts = []
	cols = []
	outs = []
	for row: Array in [[0.015, 0.002, p.metal], [0.03, 0.0065, p.edge], [0.05, 0.0065, p.metal], [0.05, 0.0045, (p.lemon as Color).darkened(0.18)], [0.13, 0.0052, p.lemon], [0.205, 0.0045, (p.lemon as Color).darkened(0.1)], [0.205, 0.0065, p.edge], [0.235, 0.0065, p.metal], [0.245, 0.001, p.metal]]:
		var line := []
		var tint := []
		var out := []
		for k in N + 1:
			var a := -PI + TAU * k / N
			line.append(SEAT + sit * _felt(a, row[0], girl, row[1]))
			tint.append(row[2])
			out.append(sit * Vector3(sin(a), 0, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)
	if girl:
		_plume(b, p, sit)
	else:
		_crest(b, p, sit)


## A frame on the crown at [param deg], its z out of the felt.
static func _on(sit: Basis, deg: float, u: float, out: float, girl := false) -> Transform3D:
	var a := deg_to_rad(deg)
	var turn := sit * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.07)
	return Transform3D(turn, SEAT + sit * _felt(a, u, girl, out))


## The ace's star: five bevelled points over a ring.
static func _star(b: Dictionary, at: Transform3D, r: float, p: Dictionary) -> void:
	K.lathe(b, at.origin, at.basis * Basis(Vector3.RIGHT, PI * 0.5), [[0.006, 0.0, p.deep], [0.006, r * 0.66, p.deep], [0.009, r * 0.7, p.metal], [0.009, r * 0.84, p.edge], [0.0, r * 0.92, p.metal]], 18)
	var mid := at.origin + at.basis.z * 0.016
	for k in 5:
		var a := TAU * k / 5.0
		var tip := at.origin + at.basis * Vector3(sin(a) * r * 1.16, cos(a) * r * 1.16, 0.008)
		for s in [-1.0, 1.0]:
			var w: float = a + s * PI / 5.0
			var notch := at.origin + at.basis * Vector3(sin(w) * r * 0.46, cos(w) * r * 0.46, 0.009)
			var tone: Color = p.edge if s < 0.0 else (p.metal as Color).darkened(0.1)
			H.grid(b, [[mid, mid], [tip, notch]], [[tone, tone], [tone, tone]], at.basis.z + at.basis * Vector3(sin(w), cos(w), 0) * 0.6)
	K.stone(b, mid - at.basis.z * 0.003, at.basis, Vector3(r * 0.3, r * 0.3, 0.008), p.gem, p.gold, "round")


## His: the star on his brow, steel feathers swept back along the band.
static func _crest(b: Dictionary, p: Dictionary, sit: Basis) -> void:
	for s in [1.0, -1.0]:
		for k in 3:
			var at := _on(sit, s * (9.0 + 3.0 * k), 0.19, 0.008 + 0.002 * (2 - k))
			K.blade(b, at.origin, at.basis * Vector3(s, [0.5, 0.2, -0.12][k], -0.24), at.basis.z, [0.078, 0.092, 0.07][k], 0.026, [p.metal, p.edge], p.gold, {"shape": "feather", "rows": 5, "ridge": 0.14, "edge": 0.0028, "bend": at.basis * Vector3(0, 0.1, -0.24)})
	_star(b, _on(sit, 0.0, 0.2, 0.012), 0.036, p)


## Hers: the brim held up by a star, a lemon plume swept back from it.
static func _plume(b: Dictionary, p: Dictionary, sit: Basis) -> void:
	var at := _on(sit, 70.0, 0.14, 0.01, true)
	# (Along the crown, then curling off behind.)
	var ways := [[Vector3(0.012, 0.07, -0.05), Vector3(0.018, 0.128, -0.13), Vector3(0.03, 0.14, -0.215), Vector3(0.05, 0.105, -0.275)], [Vector3(0.022, 0.035, -0.055), Vector3(0.04, 0.066, -0.13), Vector3(0.062, 0.062, -0.19), Vector3(0.085, 0.03, -0.225)]]
	for k in 2:
		var path := [at.origin]
		for v: Vector3 in ways[k]:
			path.append(at.origin + sit * v)
		C.plume(b, T.curve(path, 3), [0.07, 0.055][k], [[(p.lemon as Color).darkened(0.25), p.lemon, (p.lemon as Color).lightened(0.45)], [(p.metal as Color).darkened(0.2), p.metal, p.edge]][k].map(func(c: Color) -> Color: return F.feather(c)), sit * Vector3(0.9, 0.5, 0.1), p.edge if k == 0 else p.gold)
	_star(b, at.translated_local(Vector3(0, 0, 0.006)), 0.03, p)


# --- The coat and the belt ----------------------------------------------------------------

## The tails: narrow, each lined in lemon; they start inside the coat's own waist.
static func _tails(b: Dictionary, p: Dictionary, girl: bool) -> void:
	for s in [1.0, -1.0]:
		for k in (1 if girl else 2):
			var deg: float = [156.0, 112.0][k]
			var a := deg_to_rad(s * deg)
			var d := Vector3(sin(a), 0, cos(a))
			var long: float = ([0.285, 0.25][k]) if not girl else 0.30
			var mid := Vector3(0, 0, -0.012)
			var path := T.curve([mid + d * 0.07 + Vector3(0, -0.004, 0), mid + d * 0.112 + Vector3(0, -0.05, 0), mid + d * 0.134 + Vector3(0, -long * 0.55, 0), mid + d * (0.158 if not girl else 0.17) + Vector3(0, -long, 0)], 3)
			var wide := Vector2(0.088, 0.096) if k == 0 else Vector2(0.072, 0.086)
			_leaf(b, p, path, d, wide, 0.03 * s * (1.0 if k == 0 else -0.6), girl)


## One tail along [param path], [param d] outward: navy outside, lemon inside, piped round its
## edge; its foot cut aslant by [param slant].
static func _leaf(b: Dictionary, p: Dictionary, path: Array, d: Vector3, wide: Vector2, slant: float, girl: bool) -> void:
	var x := Vector3.UP.cross(d).normalized()
	var last := path.size() - 1
	var at := func(i: int, j: float, lift: float) -> Vector3:
		var u := float(i) / last
		var w := lerpf(wide.x, wide.y, u) * 0.5
		var foot := (slant * j + (0.016 * (absf(j) - 1.0) if not girl else -0.05 * (1.0 - absf(j)) * -1.0)) * u * u * u
		return (path[i] as Vector3) + x * w * j + d * (lift + 0.010 * (1.0 - j * j)) + Vector3.UP * foot
	for face in 2:
		var pts := []
		var cols := []
		for i in last + 1:
			var u := float(i) / last
			var line := []
			var tint := []
			for j: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				line.append(at.call(i, j, 0.0 if face == 0 else -0.005))
				tint.append((p.cloth as Color).darkened(0.14 * (1.0 - u) + 0.08 * absf(j)) if face == 0 else (p.lemon as Color).darkened(0.34 - 0.26 * u))
			pts.append(line)
			cols.append(tint)
		H.grid(b, pts, cols, d * (1.0 if face == 0 else -1.0))
	var edge := []
	for i in last + 1:
		edge.append(at.call(i, -1.0, 0.0))
	for j: float in [-0.5, 0.0, 0.5]:
		edge.append(at.call(last, j, 0.0))
	for i in range(last, -1, -1):
		edge.append(at.call(i, 1.0, 0.0))
	K.tube(b, edge, [0.0036], [p.lemon], 4)


## The kerchief round his neck, its point on the breast; hers is knotted, its ends let down.
static func _kerchief(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var silk: Color = p.lemon
	var fold := silk.lerp(Color("b87a00"), 0.55)
	# The roll, twisted, going in under the collar behind.
	var at := Vector3(0, 0.212, -0.016)
	var pts := []
	var cols := []
	var outs := []
	const N := 22
	const M := 10
	for i in M + 1:
		var e := TAU * i / M
		var line := []
		var tint := []
		var out := []
		for k in N + 1:
			var a := deg_to_rad(lerpf(-118.0, 118.0, float(k) / N))
			var d := Vector3(sin(a), 0, cos(a))
			var wave := sin(a * 9.0 + e * 2.0)
			var fat := ((0.0088 if girl else 0.0105) + 0.0016 * wave) * (1.0 - 0.5 * pow(absf(a) / 2.06, 3.0))
			line.append(at + d * 0.066 + Vector3.UP * 0.014 * (1.0 - cos(a)) + d * cos(e) * fat + Vector3.UP * sin(e) * fat * 1.15)
			tint.append(silk.lerp(fold, clampf(0.5 - 0.6 * wave, 0.0, 1.0) * 0.8).lightened(0.14 * maxf(0.0, sin(e))))
			out.append(d * cos(e) + Vector3.UP * sin(e))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)
	if not girl:
		# The point: folds drawn from the roll to its tip, a navy border.
		pts = []
		cols = []
		for u: float in [0.0, 0.16, 0.34, 0.52, 0.7, 0.86, 0.93, 1.0]:
			var line := []
			var tint := []
			var w := 0.058 * pow(1.0 - u, 0.72) + 0.0015
			for x: float in [-1.0, -0.86, -0.86, -0.6, -0.36, -0.12, 0.12, 0.36, 0.6, 0.86, 0.86, 1.0]:
				var wave := cos(x * 9.5)
				line.append(Vector3(x * w, 0.21 - 0.078 * u + 0.012 * x * x * (1.0 - u), 0.056 + 0.032 * sin(PI * 0.5 * minf(1.0, u * 1.3)) - 0.016 * x * x * (1.0 - 0.6 * u) + 0.004 * wave * (1.0 - 0.7 * u)))
				tint.append(silk.lerp(fold, (0.5 - 0.5 * wave) * (0.85 - 0.3 * u)).lightened(0.12 * u))
			for k in [0, 1, 10, 11]:
				tint[k] = p.cloth
			if u > 0.9:
				tint.fill(p.cloth)
			pts.append(line)
			cols.append(tint)
		H.grid(b, pts, cols, Vector3.BACK)
		return
	# A soft knot and two ends, full enough to lie against a flat chest or a round one.
	var knot := Vector3(0.008, 0.2, 0.063)
	for s in [1.0, -1.0]:
		var line := []
		for v: Array in [[0.0, 0.0, 0.006], [0.01, -0.016, 0.0125], [0.019, -0.036, 0.0165], [0.0235, -0.052 - 0.007 * s, 0.0178], [0.0235, -0.052 - 0.007 * s, 0.0178], [0.025, -0.058 - 0.008 * s, 0.018]]:
			line.append(knot + Vector3(s * float(v[0]), v[1], v[2]))
		var wide := [0.0055, 0.0095, 0.0145, 0.0172, 0.0172, 0.018]
		var top := []
		var dye := []
		var rim := [[], []]
		for k in 6:
			var mid: Vector3 = line[k]
			var across := Vector3(1.0, s * 0.3, 0.0).normalized() * float(wide[k])
			var drop := Vector3(0, -0.012, 0) if k >= 3 else Vector3.ZERO
			top.append([mid - across, mid - across * 0.45 + Vector3(0, 0, 0.0035) + drop * 0.5, mid + Vector3(0, 0, 0.001) + drop, mid + across * 0.45 + Vector3(0, 0, 0.0035) + drop * 0.5, mid + across])
			dye.append([fold, silk.lightened(0.08), fold.lerp(silk, 0.35 + 0.15 * k), silk.lightened(0.08), fold] if k < 4 else [p.cloth, p.cloth, p.cloth, p.cloth, p.cloth])
		H.grid(b, top, dye, Vector3.BACK)
		for e in 2:
			for k in 6:
				var q: Vector3 = top[k][0 if e == 0 else 4]
				rim[e].append([q, Vector3(lerpf(q.x, knot.x, 0.25), q.y + 0.004, 0.03)])
			H.grid(b, rim[e], range(6).map(func(_k: int) -> Array: return [fold, fold.darkened(0.3)]), Vector3(-1.0 if e == 0 else 1.0, 0, 0))
		var foot := [[], []]
		for q: Vector3 in top[5]:
			foot[0].append(q)
			foot[1].append(Vector3(lerpf(q.x, knot.x, 0.25), q.y + 0.004, 0.03))
		var dark := fold.darkened(0.3)
		H.grid(b, foot, [[p.cloth, p.cloth, p.cloth, p.cloth, p.cloth], [dark, dark, dark, dark, dark]], Vector3.DOWN)
	T.plate(b, knot + Vector3(0, 0, -0.004), Basis.IDENTITY, Vector3(0.0125, 0.012, 0.026), 180.0, 89.0, -89.0, [silk.lightened(0.1), silk, fold], null, 0.0, 0.0, 0.0, 0.0, false, 10, 5)


## A holster on the outside of the thigh, lying close along it: lemon stitching, a steel tip.
static func _holster(b: Dictionary, p: Dictionary, side: float) -> void:
	var hide := (p.cloth as Color).darkened(0.25)
	var turn := Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, 0.05) * Basis(Vector3.BACK, side * 0.12)
	var at := Vector3(side * 0.06, -0.04, 0.01)
	var flat := Basis(turn.x, turn.y, turn.z * 0.56)
	K.lathe(b, at, flat, [[0.05, 0.02, p.dark], [0.052, 0.036, p.lemon], [0.046, 0.0395, p.lemon], [0.046, 0.038, hide.lightened(0.14)], [0.02, 0.0395, hide.lightened(0.08)], [-0.02, 0.034, hide], [-0.046, 0.026, hide.darkened(0.1)], [-0.046, 0.028, p.edge], [-0.06, 0.022, p.metal], [-0.068, 0.0, p.edge]], 14)
	_star(b, Transform3D(turn, at + turn * Vector3(0, 0.02, 0.0205)), 0.015, p)


# --- The revolvers ------------------------------------------------------------------------

const ALONG := Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1))
const BORE := 0.16


static func arm(b: Dictionary, _kind: String, p: Dictionary) -> void:
	var end := TwinPistols.MUZZLE.x + 0.03
	var steel: Color = p.metal
	var lit: Color = p.edge
	var gold: Color = p.gold
	var blue := F.metal(p.blued)
	var deep := F.metal((p.blued as Color).darkened(0.35))
	# The barrel, blued, a crown at its mouth and a collar at its root.
	K.lathe(b, Vector3(0, BORE, 0), ALONG, [[end - 0.014, 0.0, Color("06080d")], [end - 0.002, 0.017, Color("06080d")], [end, 0.019, lit], [end - 0.003, 0.031, lit], [end - 0.018, 0.034, steel], [end - 0.03, 0.028, steel], [end - 0.032, 0.031, gold], [end - 0.04, 0.031, gold], [end - 0.042, 0.0255, blue], [0.304, 0.028, blue], [0.302, 0.033, gold], [0.294, 0.033, gold], [0.292, 0.037, steel], [0.27, 0.037, lit], [0.262, 0.033, steel], [0.225, 0.036, steel]], 14)
	# A lug swept along under it, edged in gold.
	_slab(b, _smooth([Vector2(0.225, BORE - 0.012), Vector2(end - 0.05, BORE - 0.012), Vector2(end - 0.052, BORE - 0.034), Vector2(0.5, BORE - 0.05), Vector2(0.38, BORE - 0.056), Vector2(0.3, BORE - 0.07), Vector2(0.225, BORE - 0.078)], 1), 0.013, blue, steel, 0.1)
	K.tube(b, T.curve([Vector3(0.226, BORE - 0.078, 0), Vector3(0.3, BORE - 0.07, 0), Vector3(0.38, BORE - 0.056, 0), Vector3(0.5, BORE - 0.05, 0), Vector3(end - 0.05, BORE - 0.03, 0)], 2), [0.0058, 0.0055, 0.005, 0.0045, 0.004], [gold], 5)
	# The rib above, cut with slots, and the sight.
	_slab(b, [Vector2(0.222, BORE + 0.026), Vector2(0.222, BORE + 0.056), Vector2(0.3, BORE + 0.044), Vector2(end - 0.07, BORE + 0.04), Vector2(end - 0.05, BORE + 0.07), Vector2(end - 0.036, BORE + 0.066), Vector2(end - 0.034, BORE + 0.024)], 0.0085, steel, lit)
	for k in 5:
		_slab(b, [Vector2(0.318 + 0.04 * k, BORE + 0.03), Vector2(0.342 + 0.04 * k, BORE + 0.03), Vector2(0.338 + 0.04 * k, BORE + 0.0365), Vector2(0.314 + 0.04 * k, BORE + 0.0375)], 0.0092, deep, deep)
	# The frame, a blued field let into its side, and the drum standing out of it.
	_slab(b, _smooth([Vector2(0.232, BORE + 0.03), Vector2(0.226, BORE + 0.062), Vector2(0.19, BORE + 0.071), Vector2(0.06, BORE + 0.071), Vector2(0.018, BORE + 0.058), Vector2(-0.016, BORE + 0.03), Vector2(-0.05, BORE + 0.014), Vector2(-0.058, BORE - 0.012), Vector2(-0.034, BORE - 0.04), Vector2(-0.016, BORE - 0.078), Vector2(0.05, BORE - 0.084), Vector2(0.19, BORE - 0.082), Vector2(0.232, BORE - 0.07), Vector2(0.238, BORE - 0.02)], 2), 0.032, steel, lit)
	K.lathe(b, Vector3(0, BORE, 0), ALONG, [[0.084, 0.05, deep], [0.08, 0.064, lit], [0.066, 0.066, steel], [0.044, 0.05, steel], [0.036, 0.03, steel]], 18)
	_drum(b, p)
	for s in [1.0, -1.0]:
		var face := Vector3(0, 0, s)
		# Saddler's scrolls in gold on the frame, a long flame down the barrel.
		K.scroll(b, Vector3(0.006, BORE - 0.066, s * 0.0325), Vector3(1, 0.05, 0).normalized(), Vector3(0, 1, 0), 0.021, 1.3, 0.0052, [gold], 13, 4, 0.03)
		K.blade(b, Vector3(0.0, BORE - 0.022, s * 0.0325), Vector3(-1, 0.5, 0), face, 0.044, 0.016, [gold], null, {"shape": "flame", "rows": 4, "ridge": 0.2, "bend": Vector3(0, -0.3, 0)})
		for k in 3:
			K.blade(b, Vector3(0.316 + 0.062 * k, BORE + 0.002, s * (0.0285 - 0.0008 * k)), Vector3(1, 0, 0), face, 0.098 - 0.01 * k, 0.026 - 0.003 * k, [gold, gold.lightened(0.15)], null, {"shape": "flame", "rows": 6, "ridge": 0.1, "wave": 0.1 * (1.0 if k % 2 == 0 else -1.0) * s})
		K.stone(b, Vector3(0.246, BORE - 0.036, s * 0.014), Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), Vector3(0.02, 0.014, 0.012), p.gem, lit, "oval")
	# The hammer with its spur, the guard, the trigger.
	_slab(b, _smooth([Vector2(0.03, BORE + 0.044), Vector2(0.012, BORE + 0.082), Vector2(-0.016, BORE + 0.1), Vector2(-0.052, BORE + 0.104), Vector2(-0.088, BORE + 0.124), Vector2(-0.094, BORE + 0.114), Vector2(-0.062, BORE + 0.088), Vector2(-0.03, BORE + 0.078), Vector2(-0.018, BORE + 0.05), Vector2(-0.014, BORE + 0.02)], 2), 0.0115, steel, lit)
	K.tube(b, T.curve([Vector3(-0.004, 0.082, 0), Vector3(0.012, 0.026, 0), Vector3(0.062, 0.004, 0), Vector3(0.116, 0.024, 0), Vector3(0.136, 0.08, 0)], 4), [0.0082, 0.0085, 0.009], [steel, lit, steel], 7, {"hint": Vector3.BACK})
	T.horn(b, T.curve([Vector3(0.05, 0.084, 0), Vector3(0.066, 0.056, 0), Vector3(0.05, 0.026, 0)], 2), [0.01, 0.0095, 0.008, 0.007, 0.004], [gold], false, 6)
	# The stock: pale horn between straps of steel, a star on each cheek.
	var horn := Color("ffffff")
	var spine := T.curve([Vector3(-0.016, 0.12, 0), Vector3(-0.014, 0.05, 0), Vector3(-0.034, -0.03, 0), Vector3(-0.08, -0.1, 0)], 3)
	K.tube(b, spine, [0.033, 0.034, 0.035, 0.034, 0.033, 0.033, 0.035, 0.038, 0.042, 0.044], [horn, horn, horn.darkened(0.1)], 12, {"hint": Vector3.BACK})
	K.tube(b, spine.map(func(v: Vector3) -> Vector3: return v + Vector3(-0.0265, 0.006, 0)), [0.012, 0.0125, 0.013, 0.0125, 0.012, 0.012, 0.0125, 0.0135, 0.015, 0.016], [steel, lit, steel], 7, {"hint": Vector3.BACK})
	K.lathe(b, Vector3(-0.085, -0.108, 0), Basis(Vector3.BACK, 2.5), [[0.022, 0.0, gold], [0.018, 0.022, gold], [0.012, 0.03, lit], [0.008, 0.045, lit], [-0.004, 0.05, steel], [-0.014, 0.047, steel]], 14)
	for s in [1.0, -1.0]:
		_star(b, Transform3D(Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), Vector3(-0.02, 0.0, s * 0.031)), 0.018, p)


## A closed outline drawn smooth through its points.
static func _smooth(line: Array, steps: int) -> Array:
	var out := []
	var n := line.size()
	for i in n:
		for k in steps:
			out.append((line[i] as Vector2).cubic_interpolate(line[(i + 1) % n], line[(i + n - 1) % n], line[(i + 2) % n], float(k) / steps))
	return out


## A plate of the gun seen from the side, bevelled on both faces.
static func _slab(b: Dictionary, line: Array, half: float, skin: Color, edge: Color, band := 0.06) -> void:
	var mid := Vector2.ZERO
	for v: Vector2 in line:
		mid += v / line.size()
	for z: float in [1.0, -1.0]:
		var pts := []
		for v: Vector2 in line:
			pts.append(Vector2((v.x - mid.x) * z, v.y - mid.y))
		H.board(b, Vector3(mid.x, mid.y, 0), Basis.IDENTITY if z > 0.0 else Basis(Vector3.UP, PI), pts, [[1.0, 0.0, skin.darkened(0.1)], [1.0, half * 0.7, skin], [1.0 - band, half, edge], [0.96 - band, half, skin], [0.0, half * 1.01, skin]])


## The drum: six flutes, six rounds looking out in front.
static func _drum(b: Dictionary, p: Dictionary) -> void:
	const N := 42
	const R := 0.063
	var pts := []
	var cols := []
	var outs := []
	var steel: Color = p.metal
	var lit: Color = p.edge
	var blue := F.metal((p.blued as Color).darkened(0.1))
	for row: Array in [[0.207, 0.0, 0.0, steel], [0.207, 0.8, 0.3, steel], [0.203, 0.95, 0.9, lit], [0.196, 1.0, 1.0, steel], [0.15, 1.0, 1.0, steel], [0.138, 1.0, 0.5, lit], [0.131, 1.0, 0.0, steel], [0.13, 1.035, 0.0, p.gold], [0.119, 1.035, 0.0, p.gold], [0.118, 1.0, 0.0, steel], [0.097, 1.0, 0.0, steel], [0.094, 1.035, 0.0, lit], [0.088, 1.035, 0.0, lit], [0.086, 0.9, 0.0, steel]]:
		var line := []
		var tint := []
		var out := []
		for k in N + 1:
			var a := TAU * k / N
			var flute := pow(maxf(0.0, cos(a * 6.0)), 1.2) * 0.2 * float(row[2])
			var d := Vector3(0, cos(a), sin(a))
			line.append(Vector3(row[0], BORE, 0) + d * R * (float(row[1]) - flute))
			tint.append((row[3] as Color).lerp(blue, clampf(flute * 9.0, 0.0, 1.0)))
			out.append(d + Vector3(1.0 if row[0] > 0.2 else 0.0, 0, 0))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		K.lathe(b, Vector3(0.207, BORE, 0) + Vector3(0, cos(a), sin(a)) * R * 0.66, ALONG, [[0.004, 0.0, p.gold], [0.003, 0.008, p.gold], [0.0005, 0.0115, Color("0a0d14")]], 8)
