class_name UmbrellaCanopy
extends RefCounted
## Builds GearedUmbrella's canopy: every vertex has two places, furled (a) and open (b),
## which become the mesh and its blend shape "open". Layer 0 is the painted silk, layer 1
## its goldwork, stones, flowers and tassels (GearFinish's material, shared with the gear).
## Furled, each panel is folded in two, laid over the next and wound round the shaft like a
## rose bud, a gold cord along every fold; the cords are the ribs of the open canopy.

const C := preload("res://characters/regalia/court_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const ACROSS := GearedUmbrella.ACROSS
const ALONG := GearedUmbrella.ALONG
const ACROSS_TOP := 4
const ALONG_TOP := 3
const OPEN := &"open"
const SILK := 0
const TRIM := 1
## The furled silk's half-width along the shaft: a full bud, tied with a sash near its hem.
const BUD := [[0.0, 0.034], [0.1, 0.07], [0.32, 0.13], [0.52, 0.138], [0.7, 0.1], [0.8, 0.07], [0.9, 0.12], [1.0, 0.19], [1.4, 0.25]]
const CINCH := 0.8
## How far a panel's fold is carried round over the next ones (in panels), and how far the
## whole bud is wound from top to hem (radians).
const LAP := 1.5
const WIND := 2.4
## Furled, the edge keeps this much of its petals or scallops: an even hem, no ragged leaves.
const TUCK := 0.35
## The upper storeys furl into small fluted bells, one over the other: their half-width, the
## depth of a flute and how far they are wound.
const BELL := [[0.0, 0.036], [0.22, 0.09], [0.6, 0.13], [0.9, 0.146], [1.0, 0.158]]
const FLUTE := 0.13
const BELL_WIND := 0.9

var _a: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
var _b: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
var _na: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
var _nb: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
var _col: Array[PackedColorArray] = [PackedColorArray(), PackedColorArray()]
var _uv: Array[PackedVector2Array] = [PackedVector2Array(), PackedVector2Array()]
var _idx: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array()]


func draw(s: Dictionary, p: Dictionary) -> void:
	var main := s.duplicate()
	main.apex = 1.22 if s.has("layers") else 1.36
	main.len = 0.86 if s.has("layers") else 0.98
	main.main = true
	_layer(main, p, 0.0)
	_sash(main, p)
	var k := 1
	for l: Array in s.get("layers", []):
		var top := s.duplicate()
		top.merge({"apex": l[0], "r": l[1], "drop": l[2], "len": l[3], "rim": l[4], "main": false, "up": float(s.get("up", 0.0)) * 0.7,
			"fringe": float(s.get("fringe", 0.0)) * 0.7}, true)
		_layer(top, p, 0.5 * float(k % 2))
		k += 1


# --- The silk's two shapes ---------------------------------------------------------------

## The edge's reach at a panel's [param f] (0 on a rib .. 1 in its middle).
static func _reach(s: Dictionary, f: float) -> float:
	var round := pow(sin(f * PI * 0.5), 0.8)
	return 1.0 + float(s.rim) * lerpf(round, f, float(s.get("sharp", 0.0)))


## The open silk at angle [param a], [param v] along the rib (0 crown .. 1 edge).
static func open_at(s: Dictionary, a: float, v: float, f: float) -> Vector3:
	var t := v * lerpf(1.0, _reach(s, f), smoothstep(0.35, 1.0, v))
	var r := t
	var h := t
	match String(s.prof):
		"dome":
			r = sin(minf(t * 1.22, 1.55)) / sin(1.22)
			h = (1.0 - cos(t * 1.22)) / (1.0 - cos(1.22))
		"bell":
			r = sin(minf(t * 1.42, 1.56)) / sin(1.42)
			h = pow(t, 2.5)
		"pagoda":
			h = 1.0 - pow(maxf(0.0, 1.0 - t), 1.9) - maxf(0.0, t - 1.0) * 0.3
		"bloom":
			# A flower's cup turned over: its petals' tips curl up again.
			r = sin(minf(t * 1.25, 1.56)) / sin(1.25)
			h = (1.0 - cos(minf(t, 1.0) * 1.35)) / (1.0 - cos(1.35)) - 1.1 * maxf(0.0, t - 0.94)
		_:
			h = t * 0.8 + t * t * 0.2
	# The silk swells between its ribs near the crown and hangs in a trough by the edge.
	var sag := 0.055 * f * sin(PI * minf(v, 1.0)) + 0.015 * f * v
	var up := float(s.get("up", 0.0)) * pow(v, 4.0) * (1.0 - f * f)
	return Vector3(cos(a) * r * float(s.r), float(s.apex) - h * float(s.drop) - sag * float(s.r) + up * float(s.r), sin(a) * r * float(s.r))


static func bud(v: float, rows: Array = BUD) -> float:
	for i in rows.size() - 1:
		if v <= float(rows[i + 1][0]):
			return lerpf(rows[i][1], rows[i + 1][1], smoothstep(rows[i][0], rows[i + 1][0], v))
	return rows[-1][1]


static func _wide(s: Dictionary, t: float) -> float:
	return bud(t, BUD if bool(s.main) else BELL) * (0.55 + 0.6 * float(s.r)) * (1.0 if bool(s.main) else 1.06)


## The furled silk: panel after panel from the rib at angle [param a] ([param step] to the
## next), [param x] across it: out to the fold (0.5), lying over the next panels, and back.
static func furled_at(s: Dictionary, a: float, step: float, x: float, v: float) -> Vector3:
	var f := 1.0 - absf(2.0 * x - 1.0)
	var t := v * lerpf(1.0, lerpf(1.0, _reach(s, f), TUCK), smoothstep(0.35, 1.0, v))
	if not bool(s.main):
		var flute := _wide(s, t) * (1.0 - FLUTE * (1.0 - sin(PI * x)) * smoothstep(0.1, 0.5, v))
		var at := a + x * step + v * BELL_WIND
		return Vector3(cos(at) * flute, float(s.apex) - 0.01 - t * float(s.len), sin(at) * flute)
	var round := (LAP * f if x <= 0.5 else lerpf(1.0, LAP, f)) * step
	var out := 0.8 + 0.2 * (smoothstep(0.05, 0.8, f) if x <= 0.5 else f * f)
	# The hem opens like a skirt, its folds fluttering out.
	out *= 1.0 + 0.12 * f * smoothstep(0.84, 1.0, v)
	var wide := _wide(s, t) * lerpf(1.0, out, smoothstep(0.0, 0.14, v))
	var turn := a + round * smoothstep(0.0, 0.1, v) + v * WIND
	return Vector3(cos(turn) * wide, float(s.apex) - 0.01 - t * float(s.len), sin(turn) * wide)


func _layer(s: Dictionary, p: Dictionary, shift: float) -> void:
	var n := int(s.ribs)
	# The upper storeys are small and never seen from below: coarser, and ribless.
	var across := ACROSS if bool(s.main) else ACROSS_TOP
	var along := ALONG if bool(s.main) else ALONG_TOP
	var cols := n * across
	var step := TAU / float(n)
	var inner := 0.0 if bool(s.main) else 0.32
	var start := _a[SILK].size()
	var h := along + 1
	for i in cols + 1:
		var q := float(i) / float(across)
		var panel := floorf(q)
		var x := q - panel
		var a := (q + shift) * step
		var f := 1.0 - absf(x * 2.0 - 1.0)
		for j in h:
			var v := pow(float(j) / float(along), 0.85)
			_a[SILK].append(furled_at(s, (panel + shift) * step, step, x, v))
			_b[SILK].append(open_at(s, a, v, f))
			_na[SILK].append(Vector3.ZERO)
			_nb[SILK].append(Vector3.ZERO)
			# Pressed pleats: shade in the depth of the fold, along each rib.
			var shade := 0.74 + 0.26 * smoothstep(0.0, 0.7, f)
			_col[SILK].append(Color(shade, shade, shade))
			var u := lerpf(inner, 1.0, v) * 0.485
			_uv[SILK].append(Vector2(0.5 + cos(a) * u, 0.5 + sin(a) * u))
	for i in cols:
		for j in along:
			var k := start + i * h + j
			_face(SILK, k, k + h, k + 1)
			_face(SILK, k + 1, k + h, k + h + 1)
	# One smooth seam where the last column meets the first.
	for j in h:
		var first := start + j
		var last := start + cols * h + j
		var sum_a := _na[SILK][first] + _na[SILK][last]
		var sum_b := _nb[SILK][first] + _nb[SILK][last]
		_na[SILK][first] = sum_a
		_na[SILK][last] = sum_a
		_nb[SILK][first] = sum_b
		_nb[SILK][last] = sum_b
	_hem(s, p, start, cols, across, h)
	_ribs(s, p, n, step, shift)
	_crown(s, p, n, step, shift)
	for k in n:
		_hang(s, p, (float(k) + shift) * step, step, k, 1.0 if bool(s.main) else 0.6)


## The border sewn along the edge, both sides of the silk, and the valance under it.
func _hem(s: Dictionary, p: Dictionary, start: int, cols: int, across: int, h: int) -> void:
	var main := bool(s.main)
	var fringe := float(s.get("fringe", 0.0))
	var band := (0.055 if main else 0.05) * float(s.get("band", 1.0))
	for side: float in ([1.0, -1.0] if main else [1.0]):
		var from := _a[TRIM].size()
		var rows := [[-0.012, 0.003, p.hem], [band * 0.5, 0.011, (p.hem as Color).lightened(0.3)], [band, 0.003, p.hem]] if side > 0.0 else [[-0.012, 0.003, p.hem], [band * 0.8, 0.004, p.hem]]
		var wide := rows.size()
		for i in cols + 1:
			var rim := start + i * h + h - 1
			var up_a := _na[SILK][rim].normalized() * side
			var up_b := _nb[SILK][rim].normalized() * side
			var in_a := (_a[SILK][rim - 1] - _a[SILK][rim]).normalized()
			var in_b := (_b[SILK][rim - 1] - _b[SILK][rim]).normalized()
			for row: Array in rows:
				_vertex(TRIM, _a[SILK][rim] + in_a * float(row[0]) * 0.8 + up_a * float(row[1]), _b[SILK][rim] + in_b * float(row[0]) + up_b * float(row[1]), row[2])
		for i in cols:
			for j in wide - 1:
				var k := from + i * wide + j
				if side > 0.0:
					_face(TRIM, k, k + 1, k + wide)
					_face(TRIM, k + 1, k + wide + 1, k + wide)
				else:
					_face(TRIM, k, k + wide, k + 1)
					_face(TRIM, k + 1, k + wide, k + wide + 1)
	if fringe <= 0.0:
		return
	# The valance: scallops of a second silk with a gold lip.
	var from := _a[TRIM].size()
	for i in cols + 1:
		var rim := start + i * h + h - 1
		var x := fposmod(float(i) / float(across), 1.0)
		var drop := fringe * (0.45 + 0.75 * sin(PI * x))
		var out := Vector3(_a[SILK][rim].x, 0, _a[SILK][rim].z).normalized()
		for row: Array in [[0.0, p.second], [0.74, (p.second as Color).lightened(0.12)], [0.74, p.hem], [1.0, (p.hem as Color).lightened(0.25)]]:
			_vertex(TRIM, _a[SILK][rim] + out * 0.014 * float(row[0]) - Vector3(0, drop * 0.55 * float(row[0]), 0), _b[SILK][rim] - Vector3(0, drop * float(row[0]) + 0.004, 0), row[1])
	for i in cols:
		for j: int in [0, 2]:
			var k := from + i * 4 + j
			_face(TRIM, k, k + 4, k + 1)
			_face(TRIM, k + 1, k + 4, k + 5)


## The gilded cord on every rib (furled: along the edge of every fold), the stretchers and
## the runner under it.
func _ribs(s: Dictionary, p: Dictionary, n: int, step: float, shift: float) -> void:
	var r := float(s.r)
	var apex := float(s.apex)
	var main := bool(s.main)
	var parts := 6 if main else 2
	var run_a := apex - float(s.len) * 0.62
	var run_b := _runner(s)
	for k in range(0, n, 1 if main or n < 8 else 2):
		var a := (float(k) + shift) * step
		var pa: Array[Vector3] = []
		var pb: Array[Vector3] = []
		for j in parts + 1:
			var v := lerpf(0.05, 1.0, float(j) / parts)
			# The small storeys fold their cords away inside.
			var at := furled_at(s, a, step, 0.5 if main else 0.0, v) * (Vector3.ONE if main else Vector3(0.8, 1, 0.8))
			pa.append(at + Vector3(at.x, 0, at.z).normalized() * 0.004)
			pb.append(open_at(s, a, v, 0.0) + Vector3(0, 0.003, 0))
		_tube(p.rib, pa, pb, 0.0105 if main else 0.009, 3)
		if main:
			# The stretcher from the runner on the shaft to the middle of the rib.
			var out := Vector3(cos(a), 0, sin(a))
			_tube(p.metal, [out * 0.03 + Vector3(0, run_a, 0), out * 0.04 + Vector3(0, apex - float(s.len) * 0.4, 0)],
				[out * 0.045 + Vector3(0, run_b, 0), open_at(s, a, 0.52, 0.0) - Vector3(0, 0.012, 0)], 0.008, 3)


static func _runner(s: Dictionary) -> float:
	return float(s.apex) - float(s.drop) * 0.9 - float(s.r) * 0.12


## The gold flower that holds the silk at the crown.
func _crown(s: Dictionary, p: Dictionary, n: int, step: float, shift: float) -> void:
	var main := bool(s.main)
	var count := mini(n, 8) if main else mini(n, 6)
	var ramp: Array = [p.metal, p.pale]
	var leaf := _shape(func(b: Dictionary) -> void: C.petal(b, Vector3.ZERO, Basis.IDENTITY, 1.0, 0.56, "lotus", ramp, null, {"rows": 4 if main else 3, "bulge": 0.2}))
	var long := 0.17 if main else 0.1 + 0.05 * float(s.r)
	for k in count:
		var a := TAU * (float(k) + shift) / count
		var out := Vector3(cos(a), 0, sin(a))
		var tip := open_at(s, a, minf(0.05 + long * 1.35 / float(s.r), 0.6), 0.5)
		var foot := Vector3(0, float(s.apex) + 0.014, 0) + out * 0.022
		var fall := (tip + Vector3(0, 0.02, 0) - foot).normalized()
		var fall_a := (out * (0.42 if main else 0.85) + Vector3.DOWN).normalized()
		_put(leaf, _facing(Vector3(0, float(s.apex) + 0.02, 0) + out * 0.018, fall_a, out, Vector3(long, long, long)), _facing(foot, fall, Vector3.UP, Vector3(long * 1.2, long, long)))


## The sash that ties the bud, its flowers and its bow; open, they sit on the runner, round
## the shaft.
func _sash(s: Dictionary, p: Dictionary) -> void:
	var y := float(s.apex) - 0.01 - CINCH * float(s.len)
	var r := _wide(s, CINCH) * 1.08
	var run := _runner(s)
	var ring := _shape(func(b: Dictionary) -> void: C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.86, 0.5), Vector2(1.05, 0.4), Vector2(1.08, 0.0), Vector2(1.05, -0.4), Vector2(0.86, -0.5)], [p.metal, p.second, p.second, p.second, p.metal], 12))
	_put(ring, _at(Vector3(0, y, 0), Vector3(r, 0.06, r)), _at(Vector3(0, run, 0), Vector3(0.062, 0.07, 0.062)))
	var knot := String(s.get("knot", ""))
	if knot == "":
		return
	var piece: Array
	match knot:
		"bow":
			piece = _shape(func(b: Dictionary) -> void: bow(b, Vector3.ZERO, Basis.IDENTITY, 1.0, p))
		"blossom":
			piece = _shape(func(b: Dictionary) -> void:
				B.blossom(b, Vector3.ZERO, Basis.IDENTITY, 0.72, p.bloom, p.metal, {"trim": p.metal})
				for side: float in [-1.0, 1.0]:
					C.petal(b, Vector3(side * 0.3, -0.2, -0.06), C.down(Basis(Vector3.BACK, side * 0.3) * Basis(Vector3.RIGHT, -0.24)), 1.6, 0.5, "straight", [p.second, p.light], p.metal, {"rows": 3, "edge": 0.07, "notch": 0.12, "bulge": 0.1}))
		"stone":
			piece = _shape(func(b: Dictionary) -> void:
				C.gem(b, Vector3.ZERO, Basis.IDENTITY, Vector3(0.8, 1.0, 0.5), p.gem, p.metal, "diamond")
				for side: float in [-1.0, 1.0]:
					C.petal(b, Vector3(side * 0.24, 0, -0.06), Basis(Vector3.BACK, -side * 1.3), 0.8, 0.4, "leaf", [p.metal, p.pale], null, {"rows": 3})
				C.petal(b, Vector3(0, -0.3, -0.04), C.down(Basis(Vector3.RIGHT, -0.2)), 1.5, 0.52, "spear", [p.second, p.light], p.metal, {"rows": 3, "edge": 0.07}))
	var count := int(s.get("knots", 3))
	var size := float(s.get("knot_size", 0.16))
	for k in count:
		var a := TAU * (float(k) + 0.25) / count
		var out := Vector3(cos(a), 0, sin(a))
		var face := Basis(Vector3.UP, PI * 0.5 - a)
		_put(piece, Transform3D(face * Basis(Vector3.RIGHT, -0.12) * Basis.from_scale(Vector3.ONE * size), out * (r + 0.012) + Vector3(0, y, 0)),
			Transform3D(face * Basis.from_scale(Vector3.ONE * size * 0.5), out * 0.072 + Vector3(0, run, 0)))


## A small bow facing the basis' +z, [param s] from its knot to a loop's end.
static func bow(b: Dictionary, at: Vector3, basis: Basis, s: float, p: Dictionary, tails := 1.6) -> void:
	for side: float in [-1.0, 1.0]:
		C.petal(b, at + basis * Vector3(side * 0.16, -0.06, -0.08) * s, basis * C.down(Basis(Vector3.BACK, side * 0.32) * Basis(Vector3.RIGHT, -0.22)), tails * s, 0.42 * s, "straight", [p.second, p.light], p.metal, {"rows": 3, "edge": 0.06 * s, "notch": 0.14, "bulge": 0.1})
		var up := basis * Basis(Vector3.BACK, -side * 1.22) * Basis(Vector3.RIGHT, 0.14)
		C.petal(b, at + basis * Vector3(side * 0.05, 0, 0.02) * s, up, s, 0.78 * s, "heart", [p.cloth, p.second, p.light], p.metal, {"rows": 4, "edge": 0.055 * s, "bulge": 0.34})
	C.gem(b, at + basis * Vector3(0, 0, 0.16) * s, basis, Vector3(0.34, 0.4, 0.2) * s, p.gem, p.pale, "oval", 6)


## What hangs from, or grows out of, a rib's end (furled: the tip of a fold).
func _hang(s: Dictionary, p: Dictionary, a: float, step: float, k: int, size: float) -> void:
	var ea := furled_at(s, a, step, 0.5, 1.0)
	var eb := open_at(s, a, 1.0, 0.0)
	var along_b := (eb - open_at(s, a, 0.86, 0.0)).normalized()
	var along_a := (ea - furled_at(s, a, step, 0.5, 0.86)).normalized()
	var out_a := Vector3(ea.x, 0, ea.z).normalized()
	var out_b := Vector3(eb.x, 0, eb.z).normalized()
	var main := size > 0.9
	var face_a := Basis(Vector3.UP, atan2(out_a.x, out_a.z))
	var face_b := Basis(Vector3.UP, atan2(out_b.x, out_b.z))
	var kind := String(s.get("hang", ""))
	if not main and (float(s.get("fringe", 0.0)) > 0.0 or kind == "strand"):
		kind = "stud"
	match kind:
		"stud":
			_put(_piece("stud", p, func(b: Dictionary) -> void: C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.0, 1.0), Vector2(0.95, 0.1), Vector2(0.0, -1.0)], [p.pale, p.metal, p.metal], 5)), _at(ea, Vector3.ONE * 0.022 * size), _at(eb, Vector3.ONE * 0.028 * size))
		"bead", "drop":
			var piece := _piece("bead", p, func(b: Dictionary) -> void:
				C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.0, 0.25), Vector2(0.26, 0.0), Vector2(0.0, -0.3)], [p.pale, p.metal, p.metal], 5)
				C.turn(b, Vector3(0, -0.3, 0), Basis.IDENTITY, [Vector2(0.0, 0.1), Vector2(0.28, -0.4), Vector2(0.0, -0.76)], [p.hang], 6))
			_put(piece, _at(ea, Vector3.ONE * 0.09 * size), _at(eb, Vector3.ONE * 0.13 * size))
		"tassel", "bell":
			var piece := _piece(kind, p, func(b: Dictionary) -> void:
				if kind == "tassel":
					C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.0, 0.1), Vector2(0.17, -0.08), Vector2(0.1, -0.24)], [p.pale, p.metal, p.metal], 6)
					C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.1, -0.22), Vector2(0.2, -0.5), Vector2(0.21, -1.08)], [(p.hang as Color).darkened(0.12), p.hang, (p.hang as Color).lightened(0.2)], 6)
				else:
					C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.0, 0.0), Vector2(0.17, -0.12), Vector2(0.2, -0.4), Vector2(0.32, -0.62)], [p.pale, p.metal, p.metal], 6)
					C.turn(b, Vector3(0, -0.6, 0), Basis.IDENTITY, [Vector2(0.1, 0.0), Vector2(0.12, -0.12), Vector2(0.0, -0.32)], [p.gem], 4))
			_put(piece, _at(ea, Vector3(0.12, 0.09, 0.12) * size), _at(eb, Vector3(0.17, 0.17, 0.17) * size))
		"flame", "spike", "claw", "ray", "crystal", "leaf":
			var long: float = {"flame": 0.2, "spike": 0.17, "claw": 0.17, "ray": 0.22, "crystal": 0.17, "leaf": 0.16}[kind] * (0.68 if kind in ["ray", "crystal"] and k % 2 == 1 else 1.0) * size
			var tone: Array = [p.gem, p.hang] if kind != "claw" and kind != "leaf" else [p.metal, p.hang]
			var piece := _piece(kind + str(k % 2), p, func(b: Dictionary) -> void:
				if kind in ["spike", "crystal"]:
					C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.0, 1.0), Vector2(0.2, 0.28), Vector2(0.0, -0.12)], [p.hang, p.gem], 4)
				else:
					C.petal(b, Vector3(0, -0.1, 0), Basis.IDENTITY, 1.1, 0.46, "leaf", tone if k % 2 == 0 else [p.metal, p.pale], p.metal, {"rows": 4, "edge": 0.06, "both": true, "back": p.metal, "sway": 0.16 if kind == "flame" else 0.0}))
			var lift := {"flame": 0.5, "claw": -0.5, "leaf": 0.2}.get(kind, 0.0) as float
			_put(piece, _facing(ea, (along_a + out_a * 0.4).normalized(), out_a, Vector3.ONE * long * 0.72), _facing(eb, (along_b + Vector3(0, lift, 0)).normalized(), Vector3.UP, Vector3.ONE * long))
		"rain", "flower", "strand":
			var piece := _piece(kind, p, func(b: Dictionary) -> void:
				if kind == "strand":
					for q: Array in [[-0.2, 0.3], [-0.62, 0.22]]:
						B.blossom(b, Vector3(0, q[0], 0), Basis(Vector3.BACK, float(q[0])), q[1], p.bloom if float(q[0]) > -0.4 else p.bloom2, p.metal, {"small": true})
					C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.02, 0.0), Vector2(0.02, -0.86)], [p.metal], 3)
					C.turn(b, Vector3(0, -0.84, 0), Basis.IDENTITY, [Vector2(0.0, 0.1), Vector2(0.12, -0.14), Vector2(0.0, -0.28)], [p.hang], 5)
				else:
					B.blossom(b, Vector3(0, 0, 0.03), Basis(Vector3.RIGHT, -0.3), 0.32, p.bloom, p.metal, {"trim": p.metal, "small": true} if main else {"small": true})
					if kind == "rain":
						C.turn(b, Vector3(0, -0.34, 0), Basis.IDENTITY, [Vector2(0.0, 0.16), Vector2(0.12, -0.18), Vector2(0.09, -0.3), Vector2(0.0, -0.36)], [p.hang], 6))
			var high := 0.3 if kind == "strand" and main else 0.2
			_put(piece, Transform3D(face_a * Basis.from_scale(Vector3(0.17, high * 0.55, 0.17) * size), ea), Transform3D(face_b * Basis.from_scale(Vector3(0.23, high, 0.23) * size), eb))
		"pearls":
			# A string of pearls swung from rib end to rib end, a jewel under each.
			var pearl := _piece("pearl", p, func(b: Dictionary) -> void: C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.0, 1.0), Vector2(0.85, 0.5), Vector2(0.85, -0.5), Vector2(0.0, -1.0)] if main else [Vector2(0.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, -1.0)], [p.hang], 5))
			var beads := 4 if main else 2
			for j in beads:
				var t := float(j) / float(beads)
				var low := 0.13 * sin(PI * t) + 0.02
				var at := eb.rotated(Vector3.UP, -step * t) * Vector3(0.99, 1, 0.99) - Vector3(0, low, 0) * size
				_put(pearl, _at(furled_at(s, a + step * t, step, 0.5, 1.0) - Vector3(0, low * 0.5, 0) * size, Vector3.ONE * (0.024 if j == 0 else 0.016) * size), _at(at, Vector3.ONE * (0.038 if j == 0 else 0.028) * size))
			if main:
				var stone := _piece("stone", p, func(b: Dictionary) -> void: C.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.06, 0.0), Vector2(0.3, -0.6), Vector2(0.0, -1.1)], [p.metal, p.gem, p.gem], 5))
				_put(stone, _at(ea - Vector3(0, 0.03, 0), Vector3.ONE * 0.08), _at(eb - Vector3(0, 0.04, 0), Vector3.ONE * 0.11))
		"cloud":
			var piece := _piece("cloud", p, func(b: Dictionary) -> void:
				for q: Array in [[0.0, 0.0, 0.42], [-0.44, -0.06, 0.3], [0.44, -0.04, 0.32]]:
					C.ball(b, Vector3(q[0], q[1], 0), q[2], p.hang, 6 if main else 5))
			_put(piece, Transform3D(face_a * Basis.from_scale(Vector3.ONE * 0.11 * size), ea), Transform3D(face_b * Basis.from_scale(Vector3.ONE * 0.19 * size), eb))


# --- Pieces with two places --------------------------------------------------------------

static func _at(pos: Vector3, size: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale(size), pos)


## A piece whose +y runs along [param dir] from [param foot], its face (+z) towards
## [param out].
static func _facing(foot: Vector3, dir: Vector3, out: Vector3, size: Vector3) -> Transform3D:
	var y := dir.normalized()
	var x := y.cross(out).normalized()
	return Transform3D(Basis(x, y, x.cross(y)) * Basis.from_scale(size), foot)


var _pieces := {}

func _piece(key: String, _p: Dictionary, make: Callable) -> Array:
	if not _pieces.has(key):
		_pieces[key] = _shape(make)
	return _pieces[key]


## What [param make] draws into a builder, as arrays to be placed twice.
static func _shape(make: Callable) -> Array:
	var b := StarGearArt._builder()
	make.call(b)
	var st: SurfaceTool = b.solid
	st.index()
	return st.commit_to_arrays()


func _put(arrays: Array, xa: Transform3D, xb: Transform3D) -> void:
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var start := _a[TRIM].size()
	var ba := xa.basis.inverse().transposed()
	var bb := xb.basis.inverse().transposed()
	for i in verts.size():
		_a[TRIM].append(xa * verts[i])
		_b[TRIM].append(xb * verts[i])
		_na[TRIM].append((ba * normals[i]).normalized())
		_nb[TRIM].append((bb * normals[i]).normalized())
		_col[TRIM].append(colors[i])
		_uv[TRIM].append(uvs[i] * 0.1)
	for i in arrays[Mesh.ARRAY_INDEX] as PackedInt32Array:
		_idx[TRIM].append(start + i)


func _tube(color: Color, pa: Array, pb: Array, radius: float, sides := 4) -> void:
	var start := _a[TRIM].size()
	for i in pa.size():
		for pts: Array in [pa, pb]:
			var along: Vector3 = ((pts[mini(i + 1, pts.size() - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
			var x := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
			var y := x.cross(along)
			for k in sides:
				var t := TAU * (float(k) + 0.25) / float(sides)
				var dir := x * cos(t) + y * sin(t)
				if pts == pa:
					_a[TRIM].append((pts[i] as Vector3) + dir * radius)
					_na[TRIM].append(dir)
				else:
					_b[TRIM].append((pts[i] as Vector3) + dir * radius)
					_nb[TRIM].append(dir)
		for k in sides:
			_col[TRIM].append(color)
			_uv[TRIM].append(Vector2.ZERO)
	for i in pa.size() - 1:
		for k in sides:
			var k2 := (k + 1) % sides
			var q := start + i * sides
			for v in [q + k, q + k2, q + sides + k, q + k2, q + sides + k2, q + sides + k]:
				_idx[TRIM].append(v)


func _vertex(layer: int, a: Vector3, b: Vector3, color: Color) -> void:
	_a[layer].append(a)
	_b[layer].append(b)
	_na[layer].append(Vector3.ZERO)
	_nb[layer].append(Vector3.ZERO)
	_col[layer].append(color)
	_uv[layer].append(Vector2.ZERO)


## A triangle whose corners gather its normal in both shapes (clockwise is the front).
func _face(layer: int, i: int, j: int, k: int) -> void:
	for idx in [i, j, k]:
		_idx[layer].append(idx)
	var na := (_a[layer][k] - _a[layer][i]).cross(_a[layer][j] - _a[layer][i])
	var nb := (_b[layer][k] - _b[layer][i]).cross(_b[layer][j] - _b[layer][i])
	for idx in [i, j, k]:
		_na[layer][idx] += na
		_nb[layer][idx] += nb


# --- Mesh ---------------------------------------------------------------------------------

func commit(silk: Material, fixed: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if fixed < 0.0:
		mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
		mesh.add_blend_shape(OPEN)
	for layer in 2:
		if _idx[layer].is_empty():
			continue
		var na := PackedVector3Array()
		var nb := PackedVector3Array()
		for i in _na[layer].size():
			na.append(_na[layer][i].normalized() if _na[layer][i] != Vector3.ZERO else Vector3.UP)
			nb.append(_nb[layer][i].normalized() if _nb[layer][i] != Vector3.ZERO else Vector3.UP)
		var base := _a[layer]
		if fixed >= 0.0:
			base = PackedVector3Array()
			for i in _a[layer].size():
				base.append(_a[layer][i].lerp(_b[layer][i], fixed))
				na[i] = na[i].lerp(nb[i], fixed).normalized()
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = base
		arrays[Mesh.ARRAY_NORMAL] = na
		arrays[Mesh.ARRAY_COLOR] = _col[layer]
		arrays[Mesh.ARRAY_TEX_UV] = _uv[layer]
		arrays[Mesh.ARRAY_INDEX] = _idx[layer]
		var shapes: Array[Array] = []
		if fixed < 0.0:
			var wide := []
			wide.resize(Mesh.ARRAY_MAX)
			wide[Mesh.ARRAY_VERTEX] = _b[layer]
			wide[Mesh.ARRAY_NORMAL] = nb
			shapes.append(wide)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, shapes)
		mesh.surface_set_material(mesh.get_surface_count() - 1, silk if layer == SILK else GearFinish.material(GearedUmbrella.MOTIF))
	return mesh
