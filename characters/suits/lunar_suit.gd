extends RefCounted
## The moon goddess's Chatur set (ClassSuit): sky-blue silk, silver-white and silver, cut
## after the robes of the old immortals but close to the body. Both wear the new moon on the
## brow. He, a prince: a fighting robe open before the knees, moons of silver on his arms.
## She: petals of mist over her skirt, long sashes afloat behind. A crescent blade in each hand.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const C := preload("res://characters/regalia/couture.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const W := preload("res://characters/regalia/weaver.gd")
const R := preload("res://characters/regalia/robe_kit.gd")

const PALETTE := {"metal": Color("d3dff2"), "edge": Color("f6faff"), "cloth": Color("8fd0ff"), "gem": Color("58b8ff"),
	"dark": Color("3c66b4"), "glow": Color("c8e8ff"), "azure": Color("6aaaf4"), "white": Color("e2f1ff"), "mist": Color("bde0ff")}
const PARTS := {"armor": ["belt", "pauldron", "thigh"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"crescent": 1.0}
const I := Basis.IDENTITY
## The silk's finish (alpha): a little of GearFinish.GEM, a soft light in it like the moon's.
const SHEEN := 0.66
## The crescent blade: its middle from the hand, its radius, how far each horn reaches round.
const HUB := Vector3(0.018, 0, 0)
const RADIUS := 0.4
const SPAN := 2.3


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _diadem(b, p, girl)
		"pauldron":
			if girl:
				_scarf(b, p, side)
			else:
				_shoulder(b, p, side)
		"belt": _train(b, p, girl)
		"thigh":
			if girl:
				_petals(b, p, side)
			else:
				_robe(b, p, side)


static func _silk(c: Color) -> Color:
	return Color(c, SHEEN)


static func _border(p: Dictionary) -> Array:
	return [[0.0042, p.metal], [0.0045, p.white], [0.0025, p.metal]]


# --- The head ------------------------------------------------------------------------------

static func _diadem(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var line := []
	for k in 27:
		# (Behind the ears it slips under the hair.)
		var deg := lerpf(-128.0, 128.0, k / 26.0)
		line.append(ClassSuit.skull(deg, 0.212 - 0.022 * maxf(0.0, cos(deg_to_rad(deg))) - 0.007 * exp(-pow(deg / 10.0, 2.0)), 0.002 + 0.004 * smoothstep(60.0, 95.0, absf(deg)) - 0.011 * exp(-pow(deg / 18.0, 2.0)) - 0.055 * smoothstep(98.0 if girl else 74.0, 128.0 if girl else 112.0, absf(deg))))
	K.tube(b, line, [0.0042 if girl else 0.006], [p.metal, p.edge, p.metal], 6)
	# The new moon on the brow, a star lying in it.
	var r := 0.047 if girl else 0.052
	var at := ClassSuit.skull(0, 0.19 + r * 0.72, 0.0)
	W.moon(b, at, Basis(Vector3.RIGHT, -0.3), r, 0.34 if girl else 0.46, p.metal, false, 112.0 if girl else 128.0, 0.16, p.edge, 18)
	K.stone(b, at + Vector3(0, -r * 0.12, 0.005), Basis(Vector3.RIGHT, -0.3), Vector3(0.0105, 0.0135, 0.009) * (1.0 if girl else 1.1), p.gem, p.metal, "drop")
	for s: float in [-1.0, 1.0]:
		if girl:
			# Pins behind the temples, pearls let down from them.
			for k in 3:
				K.stone(b, ClassSuit.skull(s * (22.0 + 13.0 * k), 0.197 + 0.003 * k, 0.009), Basis(Vector3.UP, deg_to_rad(s * (22.0 + 13.0 * k))), Vector3(0.006, 0.006, 0.005) * (1.1 - 0.12 * k), p.white if k % 2 == 1 else p.gem, p.metal, "round")
			var pin := ClassSuit.skull(s * 84.0, 0.215, 0.016)
			W.moon(b, pin, Basis(Vector3.UP, s * 1.45) * Basis(Vector3.BACK, 0.5 * s), 0.026, 0.4, p.metal, false, 110.0, 0.2, p.edge, 12)
			for q in 2:
				var x := (q - 0.5) * 11.0
				var drop: float = 0.05 + 0.02 * q
				K.tube(b, [ClassSuit.skull(s * 84.0 + x, 0.196, 0.014), ClassSuit.skull(s * 84.0 + x, 0.196 - drop, 0.014)], [0.0014], [p.metal], 3)
				for k in 3:
					C.ball(b, ClassSuit.skull(s * 84.0 + x, 0.196 - drop * (0.3 + 0.3 * k), 0.014), 0.0054, GearFinish.pearl(p.white), false, 6)
				K.stone(b, ClassSuit.skull(s * 84.0 + x, 0.184 - drop, 0.015), Basis(Vector3.UP, s * 1.45), Vector3(0.006, 0.011, 0.006), p.gem, p.metal, "drop")
		else:
			# Two long blades of silver swept back along the band, like a wing at rest.
			for k in 2:
				var deg := s * (19.0 + 19.0 * k)
				var root := ClassSuit.skull(deg, 0.197 + 0.004 * k, 0.006)
				var tip := ClassSuit.skull(deg + s * (30.0 - 4.0 * k), 0.236 - 0.002 * k, 0.014)
				var out := Vector3(sin(deg_to_rad(deg + s * 14.0)), 0, cos(deg_to_rad(deg + s * 14.0)))
				K.blade(b, root, (tip - root).normalized(), out, root.distance_to(tip), 0.021 - 0.003 * k, [p.metal, p.edge], null, {"shape": "fang", "rows": 5, "ridge": 0.25, "bend": out * 0.16, "back": true})
			var side := ClassSuit.skull(s * 62.0, 0.205, 0.008)
			K.stone(b, side, Basis(Vector3.UP, deg_to_rad(s * 62.0)), Vector3(0.0075, 0.0095, 0.006), p.gem, p.metal, "drop")


# --- The shoulders and the sashes ------------------------------------------------------------

## A lame of sky blue close along the arm, and round its foot a moon of silver, horns up.
static func _shoulder(b: Dictionary, p: Dictionary, side: float) -> void:
	var frame := Basis(Vector3(0.8, side * 0.6, 0), Vector3(-side * 0.6, 0.8, 0), Vector3.BACK)
	var r := 0.047
	var blue := [_silk(p.cloth), _silk(p.cloth), _silk(p.azure)]
	var hem := func(j: float) -> float: return -0.034 * pow(absf(j * 2.0 - 1.0), 1.5)
	K.coat(b, Vector3.ZERO, frame, [Vector3(0.052, 0.02, 0.022), Vector3(0.038, r * 0.72, r * 0.76), Vector3(0.016, r * 0.97, r), Vector3(-0.012, r * 1.02, r * 1.05), Vector3(-0.062, r * 1.07, r * 1.09)], 90.0 * side - 84.0, 90.0 * side + 84.0, blue, _border(p), {"n": 14, "hem": hem})
	# The moon is rolled to the arm's round.
	var size := 0.047
	var n := 22
	var span := 2.42
	var pts := [[], [], []]
	var cols := [[], [], []]
	var outs := [[], [], []]
	for i in n + 1:
		var t := float(i) / n * 2.0 - 1.0
		var a := t * span
		var wide := size * 0.48 * pow(maxf(0.0, cos(t * PI * 0.5)), 0.75)
		for e in 3:
			var q: float = size - wide * [0.0, 0.5, 1.0][e]
			var x: float = sin(a) * q / (r * 1.1)
			var lift: float = r * 1.1 + 0.0035 + (0.007 * wide / size / 0.48 if e == 1 else 0.0)
			pts[e].append(frame * Vector3(side * cos(x) * lift, -0.006 - cos(a) * q, sin(x) * lift))
			cols[e].append([p.metal, p.edge, p.metal][e])
			outs[e].append(frame * (Vector3(side * cos(x), 0, sin(x)) + Vector3(0, -cos(a), sin(a) * 0.6) * (0.7 - 0.7 * e)))
	H.grid(b, pts, cols, outs)
	var at := frame * Vector3(side * (r * 1.1 + 0.004), 0.0, 0)
	var z := (frame * Vector3(side, 0.1, 0)).normalized()
	K.stone(b, at, Basis((frame.y).cross(z).normalized(), z.cross(frame.y.cross(z).normalized()), z), Vector3(0.011, 0.013, 0.009), p.gem, p.metal, "drop")


## Silk let fall behind her arms, floating.
static func _scarf(b: Dictionary, p: Dictionary, side: float) -> void:
	var path := T.curve([Vector3(-side * 0.02, -0.012, -0.05), Vector3(side * 0.028, -0.055, -0.068), Vector3(side * 0.06, -0.125, -0.088), Vector3(side * 0.044, -0.21, -0.098), Vector3(side * 0.046, -0.285, -0.118), Vector3(side * 0.088, -0.35, -0.136), Vector3(side * 0.082, -0.41, -0.16)], 4)
	K.sash(b, path, 0.036, 0.058, [_silk(p.azure), _silk(p.cloth), _silk(p.cloth), _silk(p.mist)], p.metal, Vector3(side * 0.35, 0.1, -1.0).normalized(), 0.0036, 0.034)


# --- The long cloths -----------------------------------------------------------------------

## What falls from the girdle behind: his robe's two tails or her train, and two sashes.
static func _train(b: Dictionary, p: Dictionary, girl: bool) -> void:
	if girl:
		var rows := [Vector3(0.112, 0.1, 0.058), Vector3(0.06, 0.12, 0.08), Vector3(-0.02, 0.118, 0.096), Vector3(-0.11, 0.118, 0.106), Vector3(-0.18, 0.13, 0.122), Vector3(-0.222, 0.145, 0.14)]
		var hem := func(j: float) -> float: return 0.045 - 0.12 * pow(absf(j * 2.0 - 1.0), 1.4)
		K.coat(b, Vector3.ZERO, I, rows, 148.0, 212.0, [_silk(p.azure), _silk(p.cloth), _silk(p.mist)], _border(p), {"n": 16, "folds": 4.0, "deep": 0.009, "lining": p.mist, "hem": hem})
		_phases(b, p)
	else:
		var rows := [Vector3(0.112, 0.112, 0.06), Vector3(0.055, 0.134, 0.08), Vector3(-0.06, 0.138, 0.103), Vector3(-0.15, 0.142, 0.122), Vector3(-0.205, 0.148, 0.138)]
		for s: float in [1.0, -1.0]:
			var hem := func(j: float) -> float: return 0.02 - 0.085 * pow(1.0 - j if s > 0.0 else j, 1.2)
			var from := 182.0 if s < 0.0 else 360.0 - 182.0 - 40.0
			K.coat(b, Vector3.ZERO, I, rows, from, from + 40.0, [_silk(p.azure), _silk(p.cloth), _silk(p.azure)], _border(p), {"n": 9, "folds": 1.5, "deep": 0.007, "lining": p.white, "hem": hem})
	if girl:
		return
	for s: float in [1.0, -1.0]:
		var path := T.curve([Vector3(s * 0.094, 0.12, -0.046), Vector3(s * 0.116, 0.07, -0.078), Vector3(s * 0.126, -0.01, -0.108), Vector3(s * 0.134, -0.08, -0.128), Vector3(s * 0.15, -0.14, -0.15)], 3)
		K.sash(b, path, 0.024, 0.036, [_silk(p.mist), _silk(p.white), _silk(p.white)], p.metal, Vector3(s * 0.45, 0.1, -1.0).normalized(), 0.0032, 0.024)


## The panel down the front of her skirt, the moon waxing and waning on it, under a clasp.
static func _phases(b: Dictionary, p: Dictionary) -> void:
	var line := [Vector3(0, 0.16, 0.085), Vector3(0, 0.14, 0.106), Vector3(0, 0.06, 0.11), Vector3(0, -0.03, 0.11), Vector3(0, -0.11, 0.113)]
	K.sash(b, line, 0.034, 0.05, [_silk(p.white), _silk(p.white), _silk(p.mist)], p.metal, Vector3.BACK, 0.0036, 0.026)
	for k in 5:
		var at := Vector3(0, 0.07 - 0.041 * k, 0.1165 + 0.0008 * k)
		var size := 0.0085 + 0.001 * k
		if k == 2:
			K.stone(b, at, I, Vector3(size, size, 0.005), GearFinish.pearl(p.white), p.metal, "round")
		else:
			W.moon(b, at, Basis(Vector3.BACK, PI * (0.5 if k < 2 else -0.5)), size, 0.34 if k in [0, 4] else 0.6, p.azure, false, 120.0, 0.2, p.dark, 8)
	var clasp := Vector3(0, 0.134, 0.114)
	C.hoop(b, clasp, I, 0.024, 0.0036, 0.006, p.metal, 0.0, 360.0, 18)
	W.moon(b, clasp, I, 0.0205, 0.42, p.edge, false, 110.0, 0.22, p.metal, 12)
	K.stone(b, clasp + Vector3(0, 0.002, 0.002), I, Vector3(0.008, 0.01, 0.008), p.gem, p.metal, "drop")


## His robe's side, on the thigh: open before the knees, down to the boot behind them.
static func _robe(b: Dictionary, p: Dictionary, side: float) -> void:
	var rows := [Vector3(0.072, 0.046, 0.072), Vector3(0.02, 0.07, 0.084), Vector3(-0.05, 0.089, 0.096), Vector3(-0.115, 0.095, 0.101), Vector3(-0.165, 0.098, 0.104)]
	var hem := func(j: float) -> float:
		var outer := j if side > 0.0 else 1.0 - j
		return 0.03 * outer - 0.07 * pow(1.0 - outer, 2.0)
	K.coat(b, Vector3.ZERO, I, rows, 22.0 if side > 0.0 else -116.0, 116.0 if side > 0.0 else -22.0, [_silk(p.azure), _silk(p.cloth), _silk(p.azure)], _border(p), {"n": 12, "folds": 2.5, "deep": 0.006, "lining": p.white, "hem": hem})


## Her skirt's petals, two on each thigh: a long one of mist, a short one of the sky over it.
static func _petals(b: Dictionary, p: Dictionary, side: float) -> void:
	for k in 2:
		var g := 0.005 * k
		var rows := [Vector3(0.075, 0.042 + g, 0.068 + g), Vector3(0.02, 0.06 + g, 0.082 + g), Vector3(-0.06, 0.074 + g, 0.09 + g), Vector3(-0.15, 0.086, 0.098), Vector3(-0.215, 0.094, 0.108)]
		if k == 1:
			rows.resize(3)
			rows.append(Vector3(-0.1, 0.087, 0.104))
		var hem := func(j: float) -> float:
			var q := j if side > 0.0 else 1.0 - j
			# (A petal: its point past the middle, towards the side.)
			return 0.03 - (0.1 if k == 0 else 0.085) * pow(absf(q - 0.66) / 0.66, 1.5)
		var a := -24.0 if k == 0 else 2.0
		var c := 84.0 if k == 0 else 100.0
		K.coat(b, Vector3.ZERO, I, rows, a if side > 0.0 else -c, c if side > 0.0 else -a, [_silk(p.cloth), _silk(p.mist), _silk(p.mist)] if k == 0 else [_silk(p.azure), _silk(p.cloth), _silk(p.cloth)], _border(p), {"n": 12, "folds": 2.5, "deep": 0.007, "lining": p.mist, "hem": hem})


# --- The crescents -------------------------------------------------------------------------

static func arm(b: Dictionary, _kind: String, p: Dictionary) -> void:
	_blade(b, p)
	_grip(b, p)


## A point of the blade: [param t] -1 the lower horn, 0 the belly, 1 the upper horn;
## [param f] 0 its edge, 1 its inner rim; [param z] off its middle.
static func _on(t: float, f: float, z := 0.0) -> Vector3:
	var a := t * SPAN
	return HUB + Vector3(cos(a), sin(a), 0) * RADIUS * (1.0 - 0.38 * f * pow(maxf(cos(t * PI * 0.5), 0.0), 0.72)) + Vector3(0, 0, z)


static func _blade(b: Dictionary, p: Dictionary) -> void:
	var n := 30
	var enamel: Color = GearFinish.gem(p.azure)
	for s: float in [1.0, -1.0]:
		var pts := []
		var cols := []
		var norms := []
		var vein := [[], []]
		for i in n + 1:
			var t := float(i) / n * 2.0 - 1.0
			var way := Vector3(cos(t * SPAN), sin(t * SPAN), 0)
			var high := lerpf(0.35, 1.3, pow(maxf(cos(t * PI * 0.5), 0.0), 0.7))
			var line := []
			var tint := []
			var norm := []
			for v in [[0.0, 0.0, p.edge, 2.0], [0.26, 0.016, p.edge, 1.0], [0.26, 0.016, p.metal, 0.5], [0.46, 0.026, p.metal, 0.3], [0.46, 0.026, p.edge, 0.9], [0.5, 0.031, p.edge, -0.3], [0.52, 0.022, enamel, -0.15], [0.78, 0.022, enamel, 0.15], [0.8, 0.032, p.edge, 0.5], [0.9, 0.032, p.metal, -0.5], [1.0, 0.0, p.metal, -1.5]]:
				line.append(_on(t, v[0], s * float(v[1]) * high))
				tint.append(v[2])
				norm.append((Vector3(0, 0, s) + way * float(v[3])).normalized())
			pts.append(line)
			cols.append(tint)
			norms.append(norm)
			for e in 2:
				vein[e].append(_on(t, 0.27 + 0.06 * e, s * (0.019 + 0.004 * e) * high))
		R.sew(b, pts, cols, norms)
		var row := []
		row.resize(n + 1)
		row.fill(p.glow)
		R.weave(b, vein, [row, row], Vector3(0, 0, s), false, true)
		# The moon's phases set in the enamel, full at the belly.
		for k: int in [-2, -1, 0, 1, 2]:
			var t := 0.2 * k
			var a := t * SPAN
			var y := Vector3(cos(a), sin(a), 0)
			var turn := Basis(y.cross(Vector3(0, 0, s)), y, Vector3(0, 0, s))
			var at := _on(t, 0.65, s * 0.03)
			if k == 0:
				K.stone(b, at, turn, Vector3(0.03, 0.03, 0.018), GearFinish.pearl(p.white), p.edge, "round")
			else:
				W.moon(b, at, turn * Basis(Vector3.BACK, PI * 0.5 * s * signf(k)), 0.02 - 0.002 * absf(k), 0.62 if absi(k) == 1 else 0.36, p.edge, false, 120.0, 0.25, p.edge, 8)


## The grip in white silk, its two arms curling like clouds into the blade, a tassel below.
static func _grip(b: Dictionary, p: Dictionary) -> void:
	var rows := [[0.16, 0.0, p.edge], [0.15, 0.02, p.edge], [0.125, 0.034, p.metal], [0.11, 0.024, p.metal]]
	for k in 6:
		var y := 0.088 - 0.035 * k
		rows.append_array([[y + 0.015, 0.024, p.mist], [y, 0.03, p.white], [y - 0.015, 0.024, p.mist]])
	rows.append_array([[-0.11, 0.024, p.metal], [-0.125, 0.034, p.metal], [-0.15, 0.02, p.edge], [-0.16, 0.0, p.edge]])
	K.lathe(b, Vector3.ZERO, I, rows, 8)
	for s: float in [-1.0, 1.0]:
		var root := Vector3(0.0, s * 0.128, 0)
		for k in 2:
			var foot := _on(s * (0.34 + 0.24 * k), 0.95)
			var line := T.curve([root, root.lerp(foot, 0.45) + Vector3(0.0 if k == 0 else -0.03, s * 0.035, 0), foot], 5)
			K.tube(b, line, [0.012 - 0.002 * k], [p.metal, p.edge, p.metal], 5)
		K.scroll(b, root + Vector3(-0.012, s * 0.012, 0), Vector3(-1, 0, 0), Vector3(0, s, 0), 0.036, 1.25, 0.0095, [p.metal, p.edge], 12, 5)
	var low := Vector3(0, -0.16, 0)
	C.ball(b, low + Vector3(0, -0.012, 0), 0.016, GearFinish.pearl(p.white), false, 8)
	for k in 2:
		W.ribbon(b, T.curve([low + Vector3(0, -0.02, 0), low + Vector3(-0.045 - 0.03 * k, -0.08, 0.012), low + Vector3(-0.03 - 0.05 * k, -0.15, -0.01), low + Vector3(-0.09 - 0.05 * k, -0.22 + 0.05 * k, 0.01)], 3), Vector3(1, 0, 0.3), 0.022, 0.036, [_silk(p.cloth if k == 0 else p.white), _silk(p.azure if k == 0 else p.mist)], p.metal)
