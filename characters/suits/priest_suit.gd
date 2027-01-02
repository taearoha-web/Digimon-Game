extends RefCounted
## The priest's Chatur set (ClassSuit): the sun's own clergy, in radiant ivory and sun gold
## with lilac in its folds. Both wear a halo thin as a line of light, held by their circlet.
## He: a cassock with long tails behind, the two ends of a slim stole before it. She: a
## slender gown in narrow panels, a short veil. A sceptre with the risen sun, and the gospel.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const C := preload("res://characters/regalia/couture.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const W := preload("res://characters/regalia/weaver.gd")

const PALETTE := {"metal": Color("f0b93a"), "edge": Color("ffe39a"), "cloth": Color("fff6e2"), "gem": Color("ff9a2e"),
	"dark": Color("8d7bb8"), "glow": Color("ffe9a8"), "lilac": Color("d9c8f8"), "warm": Color("efe0c6"), "sun": Color("ffd766")}
const PARTS := {"armor": ["belt", "pauldron", "thigh"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"wand": 1.0, "book": 1.0}
const I := Basis.IDENTITY
## Silk: cloth with a little of GearFinish.PEARL's sheen on it.
const SILK := Color(1.0, 0.985, 0.91, 0.628)


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm":
			_circlet(b, p, girl)
			_halo(b, p, girl)
			if girl:
				_veil(b, p)
		"pauldron":
			if not girl:
				_shoulder(b, p, side)
		"belt": _train(b, p, girl)
		"thigh":
			if girl:
				_gown(b, p, side)
			else:
				_stole(b, p, side)


# --- The head ------------------------------------------------------------------------------

static func _circlet(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var line := []
	for k in 33:
		# (His slips under the hair past the halo's arms; hers carries the veil all round.)
		var deg := lerpf(-1.0, 1.0, k / 32.0) * (180.0 if girl else 134.0)
		var out := 0.003 + (0.014 if girl else 0.01) * smoothstep(60.0, 95.0, absf(deg)) - 0.011 * exp(-pow(deg / 18.0, 2.0))
		if not girl:
			out -= 0.06 * smoothstep(112.0, 134.0, absf(deg))
		line.append(ClassSuit.skull(deg, 0.212 - 0.022 * maxf(0.0, cos(deg_to_rad(deg))) - 0.008 * exp(-pow(deg / 9.0, 2.0)), out))
	K.tube(b, line, [0.0046 if girl else 0.0062], [p.metal, p.edge, p.metal], 6)
	# The sun coming up over the brow.
	var n := 7 if girl else 9
	var at := ClassSuit.skull(0, 0.188, -0.001)
	for k in n:
		var j := k - (n - 1) * 0.5
		var a := j * (0.36 if girl else 0.33)
		var long := (0.046 if girl else 0.062) * (1.0 - 0.09 * absf(j)) * (1.0 if k % 2 == n / 2 % 2 else 0.66)
		K.blade(b, at + Vector3(sin(a), cos(a), 0) * 0.008, Vector3(sin(a), cos(a), -0.06), Vector3(0, 0.1, 1), long, 0.0135 if girl else 0.018, [p.metal, p.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.3, "back": true})
	K.stone(b, at + Vector3(0, 0.002, 0.004), I, Vector3(0.011, 0.014, 0.01) * (1.0 if girl else 1.15), p.gem, p.metal, "round" if not girl else "drop")


## A hoop of gold behind the head with fine rays on it; two arms bring it to the circlet.
static func _halo(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var mid := Vector3(0, 0.2, -0.178) if not girl else Vector3(0, 0.236, -0.206)
	var r := 0.196 if not girl else 0.178
	var ring := func(radius: float, thick: float, glow: bool) -> void:
		var line := []
		for k in 49:
			var a := TAU * k / 48.0
			line.append(mid + Vector3(sin(a), cos(a), 0) * radius)
		K.tube(b, line, [thick], [p.glow if glow else p.metal, p.edge, p.glow if glow else p.metal], 5, {"glow": glow})
	ring.call(r, 0.0042, false)
	ring.call(r - 0.015, 0.0018, true)
	var n := 24 if not girl else 16
	for k in n:
		var a := TAU * k / n
		var d := Vector3(sin(a), cos(a), 0)
		var up := 0.5 + 0.5 * cos(a)
		if girl:
			# Small stars set round it, the greatest overhead.
			if k % 2 == 0:
				W.star(b, mid + d * (r + 0.004), Basis(Vector3.BACK, -a), 0.013 + 0.011 * up * up, 4, p.edge, false, 0.3, 0.16)
			else:
				C.ball(b, mid + d * r, 0.0058, p.edge, false, 6)
		else:
			var long := (0.05 if k % 2 == 0 else 0.028) * (0.45 + 0.55 * up)
			K.blade(b, mid + d * (r + 0.002), d, Vector3.BACK, long, 0.011, [p.metal, p.edge], null, {"shape": "fang", "rows": 3, "ridge": 0.3, "back": true})
	for s: float in [-1.0, 1.0]:
		var from := ClassSuit.skull(s * 128.0, 0.212, 0.008 if not girl else 0.02)
		var to := mid + Vector3(s * sin(1.5), cos(1.5), 0) * r
		K.tube(b, T.curve([from, from.lerp(to, 0.45) + Vector3(s * 0.014, 0.012, -0.012), to], 4), [0.0046, 0.0036], [p.metal, p.edge], 5)
		K.stone(b, to + Vector3(0, 0, -0.004), Basis(Vector3.UP, PI), Vector3(0.008, 0.008, 0.007), p.gem, p.metal, "round")


## Thin cloth let down from the circlet behind her ears, over the hair, to the shoulders.
static func _veil(b: Dictionary, p: Dictionary) -> void:
	var rows := [[0.222, 0.168], [0.196, 0.18], [0.15, 0.19], [0.1, 0.196], [0.05, 0.198], [0.01, 0.202]]
	var n := 36
	var pts := []
	var cols := []
	var outs := []
	var silk := SILK
	for i in rows.size():
		var u := float(i) / (rows.size() - 1)
		var line := []
		var tint := []
		var out := []
		for k in n + 1:
			var x := float(k) / n * 2.0 - 1.0
			var a := deg_to_rad(180.0 + x * lerpf(82.0, 66.0, u))
			var fold := cos(x * PI * 6.0)
			var r: float = rows[i][1] + fold * 0.007 * (0.25 + u)
			line.append(Vector3(sin(a) * r, float(rows[i][0]) + 0.085 * u * u * x * x - 0.02 * u - 0.009 * u * fold, cos(a) * r))
			tint.append(silk.lerp(Color(p.lilac, SILK.a), 0.1 + 0.3 * u - 0.24 * fold))
			out.append(Vector3(sin(a), 0.15, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)
	K.piping(b, pts[-1], 0.0032, p.metal, 4)
	K.piping(b, pts[0], 0.0036, p.metal, 4)
	for e in [0, n]:
		K.piping(b, pts.map(func(line: Array) -> Vector3: return line[e]), 0.0028, p.metal, 4)


# --- The shoulders -------------------------------------------------------------------------

## Two pointed lames laid close along the arm from the point of the shoulder, a sun on them.
static func _shoulder(b: Dictionary, p: Dictionary, side: float) -> void:
	var frame := Basis(Vector3(0.8, side * 0.6, 0), Vector3(-side * 0.6, 0.8, 0), Vector3.BACK)
	for k in 2:
		var r := 0.0495 + 0.0035 * k
		var foot := -0.066 + 0.03 * k
		var rows := [Vector3(0.052, 0.02, 0.022), Vector3(0.038, r * 0.72, r * 0.76), Vector3(0.016, r * 0.97, r), Vector3(-0.012, r * 1.02, r * 1.05), Vector3(foot, r * 1.06, r * 1.08)]
		var hem := func(j: float) -> float: return -0.036 * pow(absf(j * 2.0 - 1.0), 1.5)
		K.coat(b, Vector3.ZERO, frame, rows, 90.0 * side - 84.0, 90.0 * side + 84.0, [p.cloth, SILK, SILK.lerp(Color(p.lilac, SILK.a), 0.25)], [[0.0042, p.metal], [0.0035, p.cloth], [0.002, p.edge]], {"n": 14, "hem": hem})
	var n := (frame * Vector3(side * 0.9, 0.45, 0)).normalized()
	var face := Basis(Vector3.BACK * -side, n.cross(Vector3.BACK * -side), n)
	var at := frame * Vector3(side * 0.0505, 0.02, 0)
	for k in 12:
		var a := TAU * k / 12.0
		K.blade(b, at, face * Vector3(sin(a), cos(a), -0.24), n, 0.029 if k % 2 == 0 else 0.021, 0.0095, [p.metal, p.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.3})
	K.stone(b, at, face, Vector3(0.0105, 0.0105, 0.009), p.gem, p.metal, "round")


# --- The long cloths -----------------------------------------------------------------------

static func _border(p: Dictionary) -> Array:
	return [[0.0045, p.metal], [0.005, p.cloth], [0.003, p.edge]]


## The cassock's tails or her gown's back, from the belt down.
static func _train(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var rows := [Vector3(0.112, 0.112, 0.06), Vector3(0.055, 0.136, 0.08), Vector3(-0.06, 0.142, 0.104), Vector3(-0.15, 0.146, 0.124), Vector3(-0.205, 0.152, 0.14)]
	if girl:
		rows = [Vector3(0.112, 0.1, 0.058), Vector3(0.06, 0.12, 0.08), Vector3(-0.02, 0.118, 0.096), Vector3(-0.11, 0.118, 0.106), Vector3(-0.19, 0.13, 0.122), Vector3(-0.25, 0.15, 0.148)]
	var ivory := [SILK, SILK, SILK.lerp(Color(p.lilac, SILK.a), 0.35)]
	for s: float in [1.0, -1.0]:
		var near := 183.0 if girl else 181.5
		var wide := 34.0 if girl else 46.0
		# (Cut away towards the outside, clear of the heels as they come up.)
		var hem := func(j: float) -> float: return -(0.11 if girl else 0.1) * pow(1.0 - j if s > 0.0 else j, 1.3)
		var from := near if s < 0.0 else 360.0 - near - wide
		K.coat(b, Vector3.ZERO, I, rows, from, from + wide, ivory, _border(p), {"n": 12, "folds": 2.5, "deep": 0.013 if girl else 0.006, "lining": p.lilac, "hem": hem})
	if girl:
		# The stole falls on from her belt, down the middle, under a clasp of the sun.
		_band(b, p, [Vector3(0, 0.16, 0.085), Vector3(0, 0.14, 0.106), Vector3(0, 0.06, 0.11), Vector3(0, -0.03, 0.11), Vector3(0, -0.095, 0.113)], 0.03, 0.04)
		var at := Vector3(0, 0.134, 0.113)
		for k in 12:
			var a := TAU * k / 12.0
			K.blade(b, at, Vector3(sin(a), cos(a), 0), Vector3.BACK, 0.036 if k % 2 == 0 else 0.026, 0.0115, [p.metal, p.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.3})
		K.stone(b, at + Vector3(0, 0, 0.002), I, Vector3(0.0125, 0.0125, 0.01), p.gem, p.metal, "round")


## An end of his stole, from under the cassock's hem down the front of the thigh.
static func _stole(b: Dictionary, p: Dictionary, side: float) -> void:
	var x := side * -0.018
	var line := [Vector3(x, 0.072, 0.094), Vector3(x, 0.03, 0.104), Vector3(x, -0.03, 0.1), Vector3(x, -0.082, 0.094)]
	_band(b, p, line, 0.032, 0.04)


## A hanging band of sun gold: its border, a sun near its foot, a fringe.
static func _band(b: Dictionary, p: Dictionary, line: Array, w0: float, w1: float) -> void:
	var gold: Color = GearFinish.metal(p.sun)
	K.sash(b, line, w0, w1, [gold, gold, gold.darkened(0.06)], p.cloth, Vector3.BACK, 0.0035, 0.0)
	var foot: Vector3 = line[-1]
	var along: Vector3 = (foot - (line[-2] as Vector3)).normalized()
	W.star(b, foot - along * w1 * 0.85 + Vector3(0, 0, 0.005), I, w1 * 0.34, 8, p.cloth, false, 0.45, 0.14)
	K.sash(b, [foot - along * 0.007 + Vector3(0, 0, 0.0015), foot + along * 0.016 + Vector3(0, 0, 0.0015)], w1 * 1.04, w1 * 1.1, [p.edge, p.metal], p.metal, Vector3.BACK, 0.003, 0.0)


## Her gown's front, a long leaf on each thigh that wraps to its outer side: it opens before
## the knees and goes with her stride.
static func _gown(b: Dictionary, p: Dictionary, side: float) -> void:
	var silk := [SILK, SILK, SILK.lerp(Color(p.lilac, SILK.a), 0.35)]
	var rows := [Vector3(0.075, 0.044, 0.07), Vector3(0.02, 0.062, 0.084), Vector3(-0.06, 0.076, 0.092), Vector3(-0.15, 0.088, 0.1), Vector3(-0.225, 0.096, 0.11)]
	# (Short at the middle, long at the side.)
	var hem := func(j: float) -> float: return -0.085 * pow(1.0 - j if side > 0.0 else j, 1.6)
	K.coat(b, Vector3.ZERO, I, rows, -26.0 if side > 0.0 else -82.0, 82.0 if side > 0.0 else 26.0, silk, _border(p), {"n": 14, "folds": 3.5, "deep": 0.009, "lining": p.lilac, "hem": hem})


# --- The arms ------------------------------------------------------------------------------

static func arm(b: Dictionary, kind: String, p: Dictionary) -> void:
	match kind:
		"wand": _sceptre(b, p)
		"book": _gospel(b, p)


static func _sceptre(b: Dictionary, p: Dictionary) -> void:
	var m: Color = p.metal
	var e: Color = p.edge
	var w: Color = GearFinish.pearl(p.cloth)
	var d: Color = m.darkened(0.25)
	K.lathe(b, Vector3.ZERO, I, [[0.75, 0.014, m], [0.62, 0.02, m], [0.6, 0.03, e], [0.57, 0.022, m], [0.54, 0.05, e], [0.52, 0.052, m], [0.49, 0.026, d], [0.49, 0.022, w], [0.12, 0.024, w], [0.12, 0.034, e], [0.1, 0.036, m], [0.1, 0.029, w], [-0.1, 0.029, w], [-0.1, 0.036, e], [-0.12, 0.034, m], [-0.12, 0.024, w], [-0.42, 0.02, w], [-0.42, 0.03, e], [-0.45, 0.038, m], [-0.48, 0.022, m], [-0.56, 0.0, e]], 8)
	# A thread of gold winding up the shaft.
	for s in 2:
		var line := []
		for k in 25:
			var u := k / 24.0
			var a := TAU * 2.0 * u + PI * s
			line.append(Vector3(sin(a) * 0.026, lerpf(0.13, 0.48, u), cos(a) * 0.026))
		K.piping(b, line, 0.0055, m, 3)
	var top := Vector3(0, 0.9, 0)
	# The sun: a stone of light in a ring, long rays and waving ones round it.
	C.hoop(b, top, I, 0.17, 0.016, 0.018, m, 0.0, 360.0, 28)
	C.hoop(b, top, I, 0.125, 0.006, 0.01, e, 0.0, 360.0, 24)
	W.orb(b, top, 0.082, p.glow, true, 12)
	for k in 16:
		var a := TAU * k / 16.0
		var dir := Vector3(sin(a), cos(a), 0)
		var great := k % 4 == 0
		var long := 0.2 if k == 0 else (0.155 if great else (0.12 if k % 2 == 0 else 0.085))
		if k == 8:
			continue
		K.blade(b, top + dir * 0.172, dir, Vector3.BACK, long, 0.052 if k % 2 == 0 else 0.044, [m, e], null, {"shape": "spear" if k % 2 == 0 else "flame", "rows": 4, "wave": 0.0 if k % 2 == 0 else 0.16, "ridge": 0.28, "back": true})
		if k % 2 == 0:
			K.tube(b, [top + dir * 0.082, top + dir * 0.165], [0.007, 0.009], [e, m], 5)


static func _gospel(b: Dictionary, p: Dictionary) -> void:
	var mid := Vector3(0, 0.04, 0.03)
	var w := 0.44
	var h := 0.58
	var deep := 0.085
	StarGearArt._part(b, MeshKit.box(), GearFinish.satin(Color("fff0cc")), mid + Vector3(0.01, 0, 0), Vector3(w - 0.03, h - 0.04, deep))
	var white: Color = p.cloth
	var lilac: Color = p.lilac
	for face: float in [1.0, -1.0]:
		var turn := Basis(Vector3.UP, 0.0 if face > 0.0 else PI)
		var at := mid + turn.z * deep * 0.5
		var line := [Vector2(-w * 0.5, h * 0.5), Vector2(w * 0.5, h * 0.5), Vector2(w * 0.5, -h * 0.5), Vector2(-w * 0.5, -h * 0.5)]
		H.board(b, at, turn, line, [[1.0, 0.0, p.metal], [1.0, 0.016, p.metal], [0.95, 0.02, p.edge], [0.93, 0.016, white], [0.82, 0.018, white], [0.815, 0.02, p.metal], [0.8, 0.02, p.metal], [0.795, 0.018, lilac], [0.0, 0.02, white]])
		for k in 16:
			var a := TAU * k / 16.0
			K.blade(b, at + turn * Vector3(sin(a) * 0.05, cos(a) * 0.05, 0.02), turn * Vector3(sin(a), cos(a), 0), turn.z, 0.1 if k % 2 == 0 else 0.07, 0.026, [p.metal, p.edge], null, {"shape": "spear" if k % 2 == 0 else "flame", "rows": 3, "ridge": 0.24})
		K.stone(b, at + turn.z * 0.022, turn, Vector3(0.05, 0.05, 0.03), p.gem, p.metal, "round")
		for sx: float in [-1.0, 1.0]:
			for sy: float in [-1.0, 1.0]:
				var tip := at + turn * Vector3(sx * w * 0.5, sy * h * 0.5, 0.018)
				C.tri(b, tip, tip - turn.x * sx * 0.1, tip - turn.y * sy * 0.1, p.metal, turn.z)
				C.ball(b, tip - turn * Vector3(sx * 0.03, sy * 0.03, 0), 0.013, p.edge, false, 6)
	# The back, rounded, with gold bands.
	var back := mid - Vector3(w * 0.5 - 0.004, 0, 0)
	C.loft(b, back, Basis(Vector3.UP, -PI * 0.5), [Vector3(h * 0.5, deep * 0.5 + 0.014, 0.036), Vector3(0, deep * 0.5 + 0.014, 0.036), Vector3(-h * 0.5, deep * 0.5 + 0.014, 0.036)], [white, white], null, -90.0, 90.0, 0, 0.0, 8)
	for y: float in [-0.2, -0.07, 0.07, 0.2]:
		C.loft(b, back + Vector3(0, y, 0), Basis(Vector3.UP, -PI * 0.5), [Vector3(0.012, deep * 0.5 + 0.015, 0.037), Vector3(0.0, deep * 0.5 + 0.022, 0.044), Vector3(-0.012, deep * 0.5 + 0.015, 0.037)], [p.metal, p.edge, p.metal], null, -90.0, 90.0, 0, 0.0, 8)
	for s: float in [1.0, -1.0]:
		W.ribbon(b, [mid + Vector3(0.05 * s, -h * 0.5 + 0.02, 0), mid + Vector3(0.06 * s, -h * 0.5 - 0.06, 0.012), mid + Vector3(0.05 * s, -h * 0.5 - 0.13 - 0.02 * s, 0)], Vector3.RIGHT, 0.03, 0.034, [p.sun if s > 0.0 else lilac, (p.sun if s > 0.0 else lilac)], p.edge)
