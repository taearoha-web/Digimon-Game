extends RefCounted
## The warrior's Chatur set (ClassSuit): the dragon's general, in crimson and black lacquer
## with old gold at the edges. He: laced shoulder lames, a browband with a dragon's horns,
## plates at the hip and three tongues of cloth behind. She: two pairs of slim horns, petals
## of plate on the shoulders, four flames of cloth behind. A broad sword of one edge, a
## shield with the dragon coiled on it.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")

const PALETTE := {"metal": Color("b8862e"), "edge": Color("dcae52"), "cloth": Color("b3121b"), "gem": Color("ff4a26"),
	"dark": Color("1c1418"), "glow": Color("ff6a3a"), "wine": Color("6e0a13"), "steel": Color("d9d4d2"), "horn": Color("2a1d22")}
const PARTS := {"armor": ["pauldron", "belt"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"sword": 1.0, "shield": 1.0}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _antlers(b, p) if girl else _horns(b, p)
		"pauldron": _shoulder(b, p, side, girl)
		"belt": _flames(b, p) if girl else _tassets(b, p)


# --- The head -----------------------------------------------------------------------

## A band of lacquer between two gold beads round the head, [param half] degrees either side
## of the brow; [param low] and [param high]: Callable(degrees) -> the height of its edges.
static func _brow(b: Dictionary, p: Dictionary, half: float, low: Callable, high: Callable, field: Color, bead := 0.0055, n := 30) -> void:
	var pts := []
	var cols := []
	var outs := []
	for r in 7:
		pts.append([])
		cols.append([])
		outs.append([])
	for j in n + 1:
		var deg: float = lerpf(-half, half, float(j) / n)
		var lo: float = low.call(deg)
		var hi: float = high.call(deg)
		var rows := [[hi, 0.002, p.metal], [hi - bead * 0.4, 0.0105, p.edge], [hi - bead, 0.0065, p.metal], [hi - bead, 0.0065, field.lightened(0.16)], [lo + bead, 0.0075, field], [lo + bead * 0.5, 0.0115, p.edge], [lo, 0.002, p.metal]]
		for r in 7:
			pts[r].append(ClassSuit.skull(deg, rows[r][0], rows[r][1]))
			cols[r].append(rows[r][2])
			outs[r].append(Vector3(sin(deg_to_rad(deg)), 0.1, cos(deg_to_rad(deg))))
	H.grid(b, pts, cols, outs)


static func _out(deg: float) -> Vector3:
	return Vector3(sin(deg_to_rad(deg)), 0, cos(deg_to_rad(deg)))


## A horn of lacquer through [param pts], dark at the root and gold at the tip, in a gold
## socket. Returns its path.
static func _horn(b: Dictionary, p: Dictionary, pts: Array, r: float) -> Array:
	var path := T.curve(pts, 3)
	K.tube(b, path, K.taper(path.size(), r, 0.6), [GearFinish.metal(p.horn), GearFinish.metal(p.horn), GearFinish.metal(p.wine), GearFinish.metal(p.cloth), p.edge], 8, {"ring": 0.1})
	K.tube(b, [(path[0] as Vector3).lerp(path[1], -0.1), (path[0] as Vector3).lerp(path[1], 0.35), (path[0] as Vector3).lerp(path[1], 0.9)], [r * 1.3, r * 1.34, r * 1.12], [p.metal, p.edge, p.metal], 9)
	return path


## Blades of gold sweeping up and back from the stone on the brow, each [degrees and height
## and distance of its tip, width], the first uppermost.
static func _whiskers(b: Dictionary, p: Dictionary, s: float, tips: Array) -> void:
	for k in tips.size():
		var q: Array = tips[k]
		var path := []
		for u: float in [0.0, 0.2, 0.42, 0.64, 0.84, 1.0]:
			path.append(ClassSuit.skull(s * lerpf(2.0, q[0], u), lerpf(0.204, q[1], pow(u, 1.5)), lerpf(0.011, q[2], u * u) - 0.0015 * k))
		P.lock(b, path, q[3], _out(s * float(q[0]) * 0.5), p.metal, p.edge, {"belly": 0.16, "start": 0.72, "taper": 0.85, "crease": 0.3})


static func _horns(b: Dictionary, p: Dictionary) -> void:
	_brow(b, p, 126.0, func(d: float) -> float: return 0.2 - 0.016 * exp(-d * d / 420.0) + 0.018 * absf(d) / 126.0,
		func(d: float) -> float: return 0.222 + 0.014 * absf(d) / 126.0, GearFinish.metal(p.dark), 0.0048)
	for s: float in [1.0, -1.0]:
		_horn(b, p, [ClassSuit.skull(s * 62.0, 0.222, -0.002), ClassSuit.skull(s * 72.0, 0.258, 0.018), ClassSuit.skull(s * 94.0, 0.284, 0.036), ClassSuit.skull(s * 117.0, 0.3, 0.062) + Vector3(0, 0.006, 0), ClassSuit.skull(s * 134.0, 0.3, 0.098) + Vector3(0, 0.022, 0)], 0.02)
		_whiskers(b, p, s, [[34.0, 0.322, 0.062, 0.031], [45.0, 0.268, 0.04, 0.024]])
	K.stone(b, ClassSuit.skull(0, 0.209, 0.013), Basis(Vector3.RIGHT, -0.08), Vector3(0.0125, 0.0185, 0.012), p.gem, p.edge, "drop")


static func _antlers(b: Dictionary, p: Dictionary) -> void:
	_brow(b, p, 116.0, func(d: float) -> float: return 0.205 - 0.016 * exp(-d * d / 420.0) + 0.012 * absf(d) / 116.0,
		func(d: float) -> float: return 0.219 + 0.01 * absf(d) / 116.0, GearFinish.metal(p.cloth), 0.0042)
	for s: float in [1.0, -1.0]:
		# Two pairs, slim, the lower one in the lee of the upper.
		_horn(b, p, [ClassSuit.skull(s * 54.0, 0.217, 0.0), ClassSuit.skull(s * 64.0, 0.256, 0.014), ClassSuit.skull(s * 86.0, 0.286, 0.03), ClassSuit.skull(s * 110.0, 0.302, 0.052) + Vector3(0, 0.01, 0), ClassSuit.skull(s * 128.0, 0.302, 0.08) + Vector3(0, 0.032, 0)], 0.0145)
		_horn(b, p, [ClassSuit.skull(s * 76.0, 0.215, 0.0), ClassSuit.skull(s * 84.0, 0.24, 0.014), ClassSuit.skull(s * 100.0, 0.254, 0.028), ClassSuit.skull(s * 116.0, 0.262, 0.05)], 0.0105)
		_whiskers(b, p, s, [[17.0, 0.292, 0.032, 0.016], [31.0, 0.28, 0.028, 0.0165], [43.0, 0.255, 0.022, 0.0155]])
		K.kanok(b, ClassSuit.skull(s * 92.0, 0.21, 0.008), Vector3(0, 0.6, -1), Vector3(s, 0, 0), 0.066, 0.04, [GearFinish.metal(p.cloth)], p.edge, 0.0, null, 0.0032)
		K.stone(b, ClassSuit.skull(s * 84.0, 0.186, 0.009), Basis(Vector3.UP, s * 1.4), Vector3(0.008, 0.013, 0.008), p.gem, p.metal, "drop")
	K.stone(b, ClassSuit.skull(0, 0.209, 0.012), Basis(Vector3.RIGHT, -0.08), Vector3(0.0115, 0.0175, 0.011), p.gem, p.edge, "drop")


# --- The body -----------------------------------------------------------------------

## Boards of lacquer hung one under the other, each [width, drop] from [param at] down the
## basis' -y, bent round a limb of radius [param bend]; black and red by turns, gold-lipped.
static func _boards(b: Dictionary, p: Dictionary, at: Vector3, basis: Basis, bend: float, cuts: Array, tall: float, tip := 0.006) -> void:
	for k in range(cuts.size() - 1, -1, -1):
		var w: float = cuts[k][0]
		var field := GearFinish.metal(p.cloth if k % 2 == 0 else p.dark)
		var map := P.on(at + basis * Vector3(0, -float(cuts[k][1]), 0), basis * Basis(Vector3.RIGHT, -0.13), bend)
		var line := H.outline([Vector2(0, tall * 0.5), Vector2(w * 0.5, tall * 0.5), Vector2(w - 0.004, tall * 0.5), Vector2(w, tall * 0.5 - 0.004), Vector2(w, -tall * 0.5), Vector2(w * 0.55, -tall * 0.5 - tip * 0.5), Vector2(0, -tall * 0.5 - tip)])
		P.board(b, map, line, [[0.0, -0.006, p.metal.darkened(0.25)], [0.0, 0.001, p.metal], [0.0022, 0.0032, p.edge], [0.0046, 0.0012, p.metal], [0.0046, 0.0012, field.darkened(0.3)], [0.008, 0.0036, field], [0.0135, 0.0058, field.lightened(0.14), 0.55]], Vector2(0, 0.002))
		# The cords that hold it to the next.
		if k < cuts.size() - 1:
			for x: float in [-0.62, -0.5, 0.5, 0.62]:
				K.blade(b, map.call(Vector3(x * w, -tall * 0.02, 0.0052)), basis * Vector3(0, -1, 0), (map.call(Vector3(x * w, 0, 1)) as Vector3) - map.call(Vector3(x * w, 0, 0)), tall * 0.52, 0.0052, [GearFinish.tag(p.edge if k % 2 == 0 else p.cloth, GearFinish.CLOTH)], null, {"shape": "", "rows": 3, "ridge": 0.3})


## The shoulder: a low cap with the dragon's claw on it. Under it his boards, down to the
## elbow; her three petals of plate along the arm.
static func _shoulder(b: Dictionary, p: Dictionary, side: float, girl: bool) -> void:
	var red := GearFinish.metal(p.cloth)
	var black := GearFinish.metal(p.dark)
	var face := Basis(Vector3.BACK, side * 0.06) * Basis(Vector3.UP, side * PI * 0.5)
	var at := Vector3(side * 0.008, -0.016, 0.0)
	var size := Vector3(0.044, 0.034, 0.052) if girl else Vector3(0.05, 0.036, 0.058)
	if girl:
		for k: int in [0, 2, 1]:
			var turn := (k - 1) * 0.8
			var out := face * Vector3(sin(turn), 0, cos(turn))
			K.blade(b, at + Vector3(0, 0.014 if k == 1 else 0.004, 0) + out * (0.046 if k == 1 else 0.041), out * 0.2 + Vector3(side * 0.3, -1, 0), out + Vector3(0, 0.3, 0), 0.078 if k == 1 else 0.056, 0.05 if k == 1 else 0.042, [red.lightened(0.12), red, red.darkened(0.2)] if k == 1 else [black.lightened(0.16), black], p.edge, {"shape": "point" if k == 1 else "petal", "rows": 5, "ridge": 0.2, "edge": 0.004, "bend": -out * 0.24})
	else:
		_boards(b, p, Vector3(side * 0.061, -0.002, 0.0), Basis(Vector3.BACK, side * 0.36) * Basis(Vector3.UP, side * PI * 0.5), 0.066, [[0.041, 0.014], [0.045, 0.039], [0.048, 0.064], [0.048, 0.089]], 0.03)
	P.lame(b, at, face, size, 160.0, 89.0, 16.0, [red.lightened(0.12), red, red.darkened(0.25)], p.edge, {"cut": "round", "drop": 9.0, "flare": 0.03, "band": 0.14, "n": 18, "rows": 3})
	for k in 3:
		var lon := (k - 1) * 0.7
		var path := []
		for u: float in [0.0, 0.3, 0.6, 0.85, 1.0]:
			var lat := lerpf(1.5, 0.5 + 0.16 * absi(k - 1), u)
			path.append(at + face * (Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat)) * size * (1.04 + 0.05 * sin(PI * u))))
		P.lock(b, path, 0.0145, face * Vector3(sin(lon) * 0.6, 0.7, 0.6), p.metal, p.edge, {"belly": 0.3, "start": 0.6, "taper": 0.9, "crease": 0.26})


## His: three boards on either hip, three tongues of cloth behind.
static func _tassets(b: Dictionary, p: Dictionary) -> void:
	for s: float in [1.0, -1.0]:
		_boards(b, p, Vector3(s * 0.128, 0.1, 0.004), Basis(Vector3.BACK, s * 0.14) * Basis(Vector3.UP, s * PI * 0.5), 0.12, [[0.044, 0.02], [0.048, 0.05], [0.052, 0.08]], 0.036, 0.009)
	_tongues(b, p, [[-0.058, 0.235, 0.056, 0.25], [0.058, 0.235, 0.056, -0.25], [0.0, 0.285, 0.072, 0.0]])


## Cloth let down behind from the belt, each [x, length, width, lean]: a flame's cut.
static func _tongues(b: Dictionary, p: Dictionary, cuts: Array) -> void:
	var red := GearFinish.satin(p.cloth)
	for c in cuts:
		var x: float = c[0]
		for face: float in [1.0, -1.0]:
			K.blade(b, Vector3(x, 0.118, -0.088 + absf(x) * 0.35), Vector3(float(c[3]) * -0.5, -1, -0.2), Vector3(x * 3.0, -0.1, -1) * face, c[1], c[2], [red.darkened(0.1), red, GearFinish.satin(p.wine)] if face > 0.0 else [GearFinish.satin(p.dark)], p.metal, {"shape": "flame", "rows": 8, "bend": Vector3(float(c[3]) * -0.3, 0, -0.14), "ridge": 0.07 * face, "edge": 0.0048, "wave": 0.05})


## Hers: four flames of cloth behind.
static func _flames(b: Dictionary, p: Dictionary) -> void:
	_tongues(b, p, [[-0.07, 0.19, 0.046, 0.24], [0.07, 0.19, 0.046, -0.24], [-0.034, 0.25, 0.058, 0.14], [0.034, 0.25, 0.058, -0.14]])


# --- The arms -----------------------------------------------------------------------

static func arm(b: Dictionary, kind: String, p: Dictionary) -> void:
	match kind:
		"sword": _sword(b, p)
		"shield": _shield(b, p)


## A blade of one edge: [param rows] of [y, its back's x, its edge's x, thickness], its cut
## from the back to the edge, [param cut] of [share across, share of the thickness, colour].
static func _edged(b: Dictionary, rows: Array, cut: Array) -> void:
	for face: float in [1.0, -1.0]:
		for s in cut.size() - 1:
			if is_equal_approx(cut[s][0], cut[s + 1][0]) and is_equal_approx(cut[s][1], cut[s + 1][1]):
				continue
			var pts := []
			var cols := []
			for r in rows:
				var line := []
				var tint := []
				for e in 2:
					var q: Array = cut[s + e]
					line.append(Vector3(lerpf(r[1], r[2], q[0]), r[0], float(r[3]) * float(q[1]) * face))
					tint.append(q[2])
				pts.append(line)
				cols.append(tint)
			H.grid(b, pts, cols, Vector3(0.5 if s == 0 else (-0.45 if s == cut.size() - 2 else 0.0), 0, face))
	var back := []
	var tone := []
	for r in rows:
		back.append([Vector3(r[1], r[0], float(r[3]) * float(cut[0][1])), Vector3(r[1], r[0], -float(r[3]) * float(cut[0][1]))])
		tone.append([cut[0][2], cut[0][2]])
	H.grid(b, back, tone, Vector3(1, 0, 0))


static func _sword(b: Dictionary, p: Dictionary) -> void:
	var black := GearFinish.metal(p.dark)
	var red := GearFinish.metal(p.cloth)
	var steel := GearFinish.metal(p.steel)
	var rows := [[0.2, 0.1, -0.1, 0.05], [0.42, 0.105, -0.105, 0.05], [0.7, 0.112, -0.122, 0.048], [0.96, 0.122, -0.15, 0.046], [1.17, 0.136, -0.174, 0.043], [1.34, 0.152, -0.178, 0.039], [1.47, 0.17, -0.154, 0.034], [1.59, 0.192, -0.096, 0.027], [1.68, 0.212, -0.008, 0.018], [1.75, 0.234, 0.234, 0.0]]
	_edged(b, rows, [[0.0, 0.6, p.metal], [0.05, 1.0, p.edge], [0.1, 0.92, p.metal], [0.1, 0.8, black], [0.44, 0.86, black.lightened(0.08)], [0.44, 1.0, p.edge], [0.49, 1.0, p.metal], [0.49, 0.86, red], [0.57, 0.84, red], [0.57, 0.8, steel.darkened(0.16)], [0.8, 0.5, steel.lightened(0.18)], [0.8, 0.54, steel.lightened(0.6)], [1.0, 0.0, steel.lightened(0.8)]])
	# Fins down its back.
	for k in 3:
		for face: float in [1.0, -1.0]:
			K.blade(b, Vector3(0.115 + 0.014 * k, 0.84 + 0.19 * k, 0), Vector3(0.62, 1, 0), Vector3(0, 0, face), 0.2 - 0.012 * k, 0.085, [p.metal, p.edge], null, {"shape": "fang", "rows": 4, "ridge": 0.24, "bend": Vector3(-0.12, 0.1, 0)})
	# The dragon's whiskers laid up the black.
	for face: float in [1.0, -1.0]:
		var map := func(q: Vector3) -> Vector3: return Vector3(q.x, q.y, (0.04 + q.z) * face)
		for k in 5:
			var y := 0.44 + 0.2 * k
			var w: float = 0.9 + 0.1 * k
			var x := 0.052 + 0.0021 * k * k
			var turn := 1.0 if k % 2 == 0 else -1.0
			P.scroll(b, map, [Vector2(x - 0.03 * turn, y - 0.07), Vector2(x + 0.036 * turn * w, y + 0.0), Vector2(x + 0.01 * turn, y + 0.1), Vector2(x - 0.03 * turn * w, y + 0.06), Vector2(x - 0.012 * turn, y + 0.025)], 0.022, 0.0, p.edge, 2)
	# The guard: two horns round a stone, claws up the blade.
	K.lathe(b, Vector3.ZERO, Basis.from_scale(Vector3(1.0, 1.0, 0.62)), [[0.27, 0.1, p.metal], [0.24, 0.125, p.edge], [0.2, 0.13, p.metal], [0.2, 0.12, black], [0.15, 0.1, black], [0.15, 0.085, p.edge], [0.12, 0.05, p.metal]], 12)
	for s: float in [1.0, -1.0]:
		var path := T.curve([Vector3(s * 0.07, 0.185, 0), Vector3(s * 0.19, 0.17, 0), Vector3(s * 0.3, 0.215, 0), Vector3(s * 0.345, 0.32, 0), Vector3(s * 0.315, 0.43, 0)], 3)
		K.tube(b, path, K.taper(path.size(), 0.05, 0.6), [p.metal, p.metal, p.edge], 8, {"ring": 0.07})
		for face: float in [1.0, -1.0]:
			K.blade(b, Vector3(s * 0.065, 0.2, face * 0.05), Vector3(s * 0.06, 1, 0), Vector3(s * 0.2, 0, face), 0.27, 0.085, [p.metal, p.edge], null, {"shape": "fang", "rows": 4, "ridge": 0.3, "bend": Vector3(-s * 0.1, 0, -face * 0.05)})
	for face: float in [1.0, -1.0]:
		K.stone(b, Vector3(0, 0.205, face * 0.066), Basis(Vector3.UP, 0.0 if face > 0.0 else PI), Vector3(0.05, 0.062, 0.045), p.gem, p.edge, "drop")
	# The grip, corded red on black; a claw shut on an ember.
	var cord := []
	for k in 12:
		var y := 0.125 - 0.029 * k
		cord.append_array([[y, 0.043, black if k % 2 == 0 else red], [y - 0.029, 0.043, black if k % 2 == 0 else red]])
	K.lathe(b, Vector3.ZERO, Basis.IDENTITY, cord, 8)
	K.lathe(b, Vector3.ZERO, Basis.IDENTITY, [[-0.215, 0.044, p.metal], [-0.235, 0.06, p.edge], [-0.255, 0.044, p.metal]], 9)
	K.stone(b, Vector3(0, -0.3, 0.02), Basis.IDENTITY, Vector3(0.046, 0.046, 0.036), p.gem, null, "round")
	K.stone(b, Vector3(0, -0.3, -0.02), Basis(Vector3.UP, PI), Vector3(0.046, 0.046, 0.036), p.gem, null, "round")
	K.talons(b, Vector3(0, -0.3, 0), Basis(Vector3.RIGHT, PI), 0.05, 4, 128.0, 0.018, [p.metal, p.edge], PI * 0.25)


static func _shield(b: Dictionary, p: Dictionary) -> void:
	var black := GearFinish.metal(p.dark)
	var red := GearFinish.metal(p.cloth)
	var ground := P.on(Vector3(0, 0.0, 0.07), Basis.IDENTITY, 1.1, 1.9)
	var line := H.outline([Vector2(0, 0.52), Vector2(0.2, 0.53), Vector2(0.36, 0.57), Vector2(0.47, 0.62), Vector2(0.505, 0.44), Vector2(0.5, 0.1), Vector2(0.42, -0.24), Vector2(0.24, -0.5), Vector2(0, -0.7)], 2)
	P.back(b, ground, line, p.metal, GearFinish.tag(p.wine, GearFinish.CLOTH), GearFinish.tag(Color("5a2a1c"), GearFinish.CLOTH))
	P.board(b, ground, line, [[0.0, 0.0, p.metal.darkened(0.2)], [0.012, 0.04, p.metal], [0.032, 0.054, p.edge], [0.052, 0.036, p.metal], [0.052, 0.036, red.darkened(0.3)], [0.07, 0.042, red], [0.07, 0.05, red, 0.0]], Vector2(0, 0.0))
	var heart := H.outline([Vector2(0, 0.39), Vector2(0.18, 0.395), Vector2(0.34, 0.425), Vector2(0.378, 0.3), Vector2(0.376, 0.09), Vector2(0.318, -0.19), Vector2(0.18, -0.4), Vector2(0, -0.555)], 2)
	P.board(b, ground, heart, [[0.0, 0.03, p.metal.darkened(0.2)], [0.0, 0.05, p.metal], [0.01, 0.06, p.edge], [0.02, 0.05, p.metal], [0.02, 0.05, black], [0.08, 0.072, black.lightened(0.04)], [0.08, 0.08, black.lightened(0.1), 0.0]], Vector2(0, 0.0))
	# The dragon across it, its head over the pearl.
	var gold: Color = p.metal
	var path := []
	for q: Vector3 in T.curve([Vector3(-0.1, -0.5, 0.03), Vector3(0.03, -0.53, 0.05), Vector3(0.17, -0.42, 0.06), Vector3(0.21, -0.26, 0.065), Vector3(0.08, -0.15, 0.085), Vector3(-0.12, -0.1, 0.09), Vector3(-0.28, 0.02, 0.07), Vector3(-0.3, 0.2, 0.06), Vector3(-0.17, 0.35, 0.065), Vector3(0.03, 0.39, 0.075), Vector3(0.18, 0.32, 0.1), Vector3(0.17, 0.23, 0.14)], 3):
		path.append(ground.call(q))
	var radii := []
	for k in path.size():
		var u := float(k) / (path.size() - 1)
		radii.append(0.006 + 0.052 * pow(sin(PI * minf(0.5, u * 0.62)), 0.9) * (1.0 - 0.14 * u * u))
	var belly := func(i: int) -> Vector3:
		var along: Vector3 = (path[mini(i + 1, path.size() - 1)] as Vector3) - path[maxi(i - 1, 0)]
		return along.cross(Vector3(0, 0, 1)).normalized() + Vector3(0, 0, 0.35)
	K.serpent(b, path, radii, [GearFinish.scale(gold), GearFinish.scale(gold)], p.edge, red, belly, 20, 2.0, 8)
	P.dragon(b, ground.call(Vector3(0.1, 0.17, 0.18)), Basis(Vector3.UP, -0.55) * Basis(Vector3.RIGHT, 0.34) * Basis(Vector3.BACK, 0.2), 0.18, {"hide": gold, "belly": p.edge, "horn": p.edge, "fin": red, "tip": GearFinish.metal(p.gem), "gem": p.gem, "dark": p.dark}, {"grand": 1, "jaw": 0.34})
	# Its claws.
	for c: Array in [[Vector3(-0.25, 0.0, 0.1), Vector3(-0.4, -0.75, 0)], [Vector3(0.18, -0.3, 0.1), Vector3(0.9, -0.1, 0)], [Vector3(-0.2, 0.32, 0.1), Vector3(-0.5, 0.8, 0)]]:
		var way: Vector3 = (c[1] as Vector3).normalized()
		for k in 3:
			var turn := way.rotated(Vector3.BACK, (k - 1) * 0.55)
			K.blade(b, ground.call(c[0]), turn, Vector3(0, 0, 1), 0.13 - 0.012 * absi(k - 1), 0.04, [gold, p.edge], null, {"shape": "fang", "rows": 4, "ridge": 0.5, "bend": Vector3(0, 0, -0.25)})
	K.stone(b, ground.call(Vector3(-0.13, 0.1, 0.08)), Basis.IDENTITY, Vector3(0.056, 0.056, 0.042), p.gem, p.edge, "round")
