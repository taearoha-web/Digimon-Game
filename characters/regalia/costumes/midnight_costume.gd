extends RefCounted
## ชุดราตรีสีนิล: a noble of the night. A slim tailcoat of midnight silk worked in silver
## moons, its front cut away over a pale waistcoat, its tails long behind; a tall collar
## with a bat's peaks; crescents laid over the shoulders; two horns of the moon rising from
## a silver circlet with the moon itself held between them; and behind the back one great
## crescent hung with stars. The star-strewn cape (CostumeArt) sways in front of it.
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const W := preload("res://characters/regalia/weaver.gd")
const Shoes := preload("res://characters/regalia/fort_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const PALETTE := {"metal": Color("d3dcf2"), "edge": Color("f4f8ff"), "cloth": Color("202a66"), "gem": Color("9fc4ff"), "dark": Color("0d1132"), "light": Color("8ea6ff"),
	"violet": Color("4a3f9e"), "pale": Color("eef1ff"), "moon": Color("fff8e6")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "midnight"
const I := Basis.IDENTITY
const MID := Vector3(0, 0, -0.008)


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var q := p.duplicate()
	q.night = F.satin(p.cloth)
	q.coat = F.brocade(p.cloth)
	q.deep = F.satin(p.dark)
	q.lining = F.satin(p.violet)
	q.white = F.satin(p.pale)
	q.damask = F.brocade(p.pale)
	q.pearl = F.pearl(p.moon)
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _arm(b, q, side)
		"helm": _head(b, q)
		"boots": _boots(b, q)
		"shoe": Shoes.shoe(b, side, q.night, q.deep, q.metal, {"toe": 0.012, "sole": Color("0a0c1e")})
		"back": _back(b, q)


## A bat with its wings spread, [param s] from its middle to a wing's tip.
static func _bat(b: Dictionary, at: Vector3, basis: Basis, s: float, metal: Color, both := false) -> void:
	var line := []
	var half := [Vector2(0, 0.16), Vector2(0.09, 0.36), Vector2(0.16, 0.2), Vector2(0.34, 0.24), Vector2(0.62, 0.46), Vector2(1.0, 0.3), Vector2(0.84, 0.1), Vector2(0.76, -0.16), Vector2(0.58, -0.02), Vector2(0.42, -0.24), Vector2(0.26, -0.08), Vector2(0.12, -0.3)]
	for v: Vector2 in half:
		line.append(v * s)
	line.append(Vector2(0, -0.42) * s)
	for i in range(half.size() - 1, 0, -1):
		line.append(Vector2(-(half[i] as Vector2).x, (half[i] as Vector2).y) * s)
	C.plaque(b, at, basis, line, metal, null, s * 0.07, 0.8, both)


## The moon: a round pearl in a crescent of silver.
static func _moon(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, both := false) -> void:
	R.crescent(b, at, basis, r, 0.42, 92.0, r * 0.16, q.metal, null, both, 14)
	R.ball(b, at + basis * Vector3(0, r * 0.1, r * 0.1), r * 0.42, [q.pearl], 10, 6)


## The lit face of a crescent laid out as R.crescent lays its own, with the moon's grey seas.
static func _moonlight(b: Dictionary, at: Vector3, basis: Basis, r: float, waist: float, open: float, high: float) -> void:
	var pts := []
	var cols := []
	for i in 31:
		var u := i / 30.0
		var a := deg_to_rad(180.0 + (u - 0.5) * (360.0 - open))
		var w := r * waist * 0.5 * pow(maxf(sin(PI * u), 0.0), 0.8)
		var line := []
		var tint := []
		for k in 4:
			var x := (k / 3.0 * 2.0 - 1.0) * 0.6
			line.append(at + basis * (Vector3(sin(a), cos(a), 0) * (r - w + x * w) + Vector3(0, 0, high)))
			tint.append(Color("f3e4b8").lerp(Color("c9b78e"), 0.8 * smoothstep(0.35, 0.9, sin(u * 37.0 + k * 1.9) * cos(u * 13.0 - k * 1.3))))
		pts.append(line)
		cols.append(tint)
	C.sheet(b, pts, cols, basis.z, true)


static func _star(b: Dictionary, at: Vector3, basis: Basis, r: float, color: Color) -> void:
	W.star(b, at, basis, r, 8, color, false, 0.36, 0.22, 1.0, 1.25)


# --- The coat ---------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	# The waistcoat and its silver buttons.
	C.robe(b, MID, I, [Vector4(0.09, 0.076, 0.074, 0), Vector4(0.05, 0.11, 0.104, 0), Vector4(-0.03, 0.124, 0.124, 0), Vector4(-0.135, 0.128, 0.13, 0)], [q.white, q.damask, q.damask], {"from": -62.0, "to": 62.0, "n": 14, "steps": 4})
	for k in 3:
		C.gem(b, Vector3(0, -0.044 - 0.032 * k, 0.123 + 0.003 * k), I, Vector3(0.013, 0.013, 0.009), q.gem, q.metal, "oval", 6)
	# The coat, open over it, with an embroidered border.
	K.coat(b, MID, I, [Vector3(0.096, 0.08, 0.076), Vector3(0.066, 0.13, 0.108), Vector3(0.0, 0.144, 0.128), Vector3(-0.06, 0.137, 0.13), Vector3(-0.105, 0.134, 0.134), Vector3(-0.15, 0.136, 0.138)], 25.0, 335.0, [q.night, q.coat, q.coat], [[0.007, q.metal], [0.01, q.lining], [0.004, q.metal]], {"n": 22})
	# The yoke hides the hero's own padded shoulders.
	C.robe(b, MID, I, [Vector4(0.106, 0.088, 0.092, 0), Vector4(0.084, 0.132, 0.126, 0), Vector4(0.04, 0.165, 0.146, 0), Vector4(-0.004, 0.158, 0.142, 0)], [q.night, q.coat, q.coat], {"from": 54.0, "to": 306.0, "n": 30, "steps": 4, "trim": q.metal, "band": 0.007, "cut": "scallop", "teeth": 6.0, "drop": -0.02})
	for s: float in [-1.0, 1.0]:
		# Broad lapels of violet, notched like a wing.
		K.blade(b, Vector3(s * 0.076, 0.098, 0.056), Vector3(-s * 0.2, -1, 0.56), Vector3(s * 0.45, 0.12, 1), 0.205, 0.072, [q.lining, q.lining, q.violet], q.metal, {"shape": "point", "rows": 5, "ridge": 0.05, "edge": 0.0055, "bend": Vector3(-s * 0.1, 0, -0.3)})
		K.blade(b, Vector3(s * 0.07, 0.056, 0.092), Vector3(s * 0.95, 0.42, -0.42), Vector3(s * 0.4, 0.25, 1), 0.078, 0.046, [q.lining, q.lining], q.metal, {"shape": "point", "rows": 4, "ridge": 0.05, "edge": 0.005, "bend": Vector3(0, 0, -0.3)})
		for k in 3:
			C.ball(b, Vector3(s * (0.079 - 0.004 * k), -0.05 - 0.028 * k, 0.119 + 0.003 * k), 0.0085, q.edge, 6)
	# A fall of white lace at the throat under the moon.
	for k in 3:
		C.robe(b, Vector3(0, 0.044 - 0.022 * (2 - k), 0.072 + 0.005 * k), Basis(Vector3.RIGHT, -0.2), [Vector4(0.02, 0.014, 0.03, 0), Vector4(-0.012, 0.034, 0.05, 0), Vector4(-0.036, 0.052 - 0.006 * k, 0.056, 0)], [(q.white as Color).darkened(0.1), q.white, q.white], {"from": -100.0, "to": 100.0, "n": 20, "steps": 2, "folds": 9.0, "deep": 0.12, "cut": "scallop", "teeth": 9.0, "drop": 0.006})
	_moon(b, Vector3(0, 0.054, 0.126), Basis(Vector3.RIGHT, -0.3), 0.034, q)
	# The neckcloth, closed over whatever the hero wears beneath.
	C.robe(b, MID, I, [Vector4(0.122, 0.07, 0.07, 0), Vector4(0.098, 0.08, 0.08, 0), Vector4(0.066, 0.094, 0.088, 0)], [q.white, q.white, (q.white as Color).darkened(0.08)], {"n": 20, "steps": 2, "folds": 2.0, "deep": 0.02, "trim": q.metal, "band": 0.004})
	# A chain of state from the moon to the left shoulder, stars on it.
	var chain := Tailor.curve([Vector3(0.022, 0.046, 0.128), Vector3(0.056, 0.004, 0.132), Vector3(0.098, 0.006, 0.112), Vector3(0.122, 0.05, 0.07)], 4)
	K.chain(b, chain, 0.0052, q.metal)
	_star(b, Vector3(0.056, -0.012, 0.135), Basis(Vector3.UP, 0.4), 0.02, q.edge)
	# The collar: a bat's two peaks beside the head, low behind it.
	K.standing(b, Vector3(0, 0.074, -0.014), I, Vector2(0.094, 0.082), 40, 320, 24, 0.42, func(d: float) -> float:
		var u := absf(d - 180.0)
		return 0.105 + 0.125 * exp(-pow((u - 92.0) / 26.0, 2.0)) + 0.02 * absf(sin(deg_to_rad(d * 2.6))), [q.night, q.coat], q.lining, q.metal, 0.0062, 34, 3)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	# Dark silk under the coat, short enough for a stride.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.118, 0.106, -0.016), Vector4(0.02, 0.146, 0.136, -0.016), Vector4(-0.125, 0.172, 0.166, -0.016)], [q.deep, q.deep, q.deep], {"n": 28, "steps": 3, "folds": 9.0, "deep": 0.03, "trim": q.metal, "band": 0.007})
	# The waistcoat's two points.
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.038, 0.085, 0.122), C.down(Basis(Vector3.UP, s * 0.16) * Basis(Vector3.RIGHT, -0.2) * Basis(Vector3.BACK, s * 0.12)), 0.1, 0.086, "spear", [q.damask, q.damask], q.metal, {"rows": 4, "edge": 0.006})
	# The coat's skirts: cut away in front, two long tails behind, violet inside.
	for s: float in [1.0, -1.0]:
		var hem := func(j: float) -> float:
			var u := j if s > 0.0 else 1.0 - j
			return 0.19 * smoothstep(0.1, 0.78, u) + 0.055 * smoothstep(0.62, 0.86, u) * (1.0 - smoothstep(0.86, 1.0, u)) - 0.03 * smoothstep(0.86, 1.0, u)
		K.coat(b, Vector3(0, 0, -0.012), I, [Vector3(0.125, 0.13, 0.12), Vector3(0.07, 0.152, 0.146), Vector3(-0.02, 0.19, 0.19), Vector3(-0.085, 0.218, 0.224)], 34.0 if s > 0.0 else 183.0, 177.0 if s > 0.0 else 326.0, [q.night, q.coat, q.coat], [[0.007, q.metal], [0.014, q.lining], [0.0045, q.metal]], {"n": 20, "folds": 3.0, "deep": 0.012, "lining": q.lining, "hem": hem})
		# A flap on the hip and the buttons at the vent.
		C.petal(b, Vector3(s * 0.142, 0.07, 0.03), C.down(Basis(Vector3.UP, s * 1.36) * Basis(Vector3.RIGHT, -0.24)), 0.075, 0.11, "shield", [q.night, q.lining], q.metal, {"rows": 4, "edge": 0.006, "bulge": 0.1})
		_star(b, Vector3(s * 0.168, 0.034, 0.036), Basis(Vector3.UP, s * 1.36) * Basis(Vector3.RIGHT, -0.24), 0.016, q.edge)
		C.ball(b, Vector3(s * 0.034, 0.1, -0.154), 0.013, q.edge, 7)
	# The sash and the moon that buckles it, a chain of stars over the hip.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.124, 0.134, 0.126, -0.01), Vector4(0.095, 0.142, 0.136, -0.012), Vector4(0.066, 0.143, 0.137, -0.014)], [q.lining, q.lining, q.lining], {"n": 24, "steps": 2, "trim": q.metal, "band": 0.007, "folds": 3.0, "deep": 0.01, "gather": 1.0})
	C.circlet(b, Vector3(0, 0.124, -0.01), I, Vector2(0.135, 0.127), 0.0065, q.metal, null, 22)
	_moon(b, Vector3(0, 0.094, 0.134), I, 0.04, q)
	var chain := Tailor.curve([Vector3(0.036, 0.082, 0.136), Vector3(0.082, 0.028, 0.13), Vector3(0.13, 0.034, 0.086), Vector3(0.15, 0.082, 0.02)], 4)
	K.chain(b, chain, 0.0055, q.metal)
	_star(b, Vector3(0.083, 0.012, 0.136), Basis(Vector3.UP, 0.5), 0.021, q.edge)
	C.gem(b, Vector3(0.132, 0.012, 0.098), Basis(Vector3.UP, 0.9), Vector3(0.014, 0.022, 0.01), q.gem, q.metal, "drop", 6)
	_bat(b, Vector3(0, 0.098, -0.154), Basis(Vector3.UP, PI), 0.075, q.metal)


# --- The shoulders ----------------------------------------------------------------------

static func _arm(b: Dictionary, q: Dictionary, side: float) -> void:
	var lean := Basis(Vector3.BACK, side * 0.5)
	# A close sleeve with a turned cuff at the elbow.
	C.robe(b, Vector3(side * 0.004, 0.004, -0.016), lean, [Vector4(0.03, 0.036, 0.04, 0), Vector4(0.0, 0.062, 0.066, 0), Vector4(-0.07, 0.066, 0.07, 0), Vector4(-0.135, 0.07, 0.074, 0)], [q.night, q.coat, q.coat], {"n": 16, "steps": 3})
	C.robe(b, Vector3(side * 0.004, 0.004, -0.016), lean, [Vector4(-0.142, 0.069, 0.073, 0), Vector4(-0.118, 0.078, 0.082, 0), Vector4(-0.094, 0.086, 0.09, 0)], [q.lining, q.lining, q.lining], {"n": 20, "steps": 2, "trim": q.metal, "band": 0.007, "lining": q.deep, "cut": "points", "teeth": 4.0, "drop": -0.016})
	# The cap: two plates of night silk, a crescent lying over them with its horns up.
	var set := {"rows": 3, "n": 12, "band": 0.1}
	C.cap(b, Vector3(side * 0.012, 0.0, -0.016), Basis(Vector3.BACK, -side * 0.3) * Basis(Vector3.UP, side * PI * 0.5), Vector3(0.106, 0.098, 0.102), 112.0, 88.0, -12.0, [q.deep, q.night, q.coat], q.metal, 18.0, set)
	C.cap(b, Vector3(side * 0.016, 0.014, -0.016), Basis(Vector3.BACK, -side * 0.3) * Basis(Vector3.UP, side * PI * 0.5), Vector3(0.094, 0.09, 0.092), 106.0, 88.0, 20.0, [q.lining, q.lining], q.metal, 16.0, set)
	var face := Basis(Vector3.UP, side * (PI * 0.5 - 0.42)) * Basis(Vector3.RIGHT, -0.62)
	var at := Vector3(side * 0.082, 0.078, 0.012)
	R.crescent(b, at, face * Basis(Vector3.BACK, -side * 0.3), 0.116, 0.4, 100.0, 0.014, q.metal, null, true, 16)
	R.ball(b, at + face * Vector3(0, 0.006, 0.008), 0.033, [q.pearl], 10, 6)
	# Three stars hang from it on silver threads.
	for k in 3:
		var root := Vector3(side * (0.122 - 0.012 * absf(k - 1.0)), 0.03, 0.05 - 0.044 * k)
		var long := 0.055 if k == 1 else 0.036
		K.tube(b, [root, root - Vector3(-side * 0.004, long, 0)], [0.0022], [q.metal, q.metal], 3)
		_star(b, root - Vector3(-side * 0.004, long + 0.014, 0), Basis(Vector3.UP, side * 1.2), 0.017, q.edge)


# --- The head ---------------------------------------------------------------------------

static func _head(b: Dictionary, q: Dictionary) -> void:
	var lean := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var brow := Vector3(0, 0.214, 0.004)
	# A diadem, lowest over the brow, its ends lost in the hair behind the horns.
	var band := []
	var outs := []
	for k in 17:
		var a := deg_to_rad((k - 8) * 11.5)
		band.append(brow + lean * Vector3(sin(a) * 0.177, 0.034 * pow(sin(a), 2.0) - 0.008, cos(a) * 0.184))
		outs.append(lean * Vector3(sin(a), 0, cos(a)))
	C.strip(b, band, outs, func(u: float) -> float: return 0.024 * (0.45 + 0.55 * sin(PI * u)), [q.lining, q.lining], {"trim": q.metal, "edge": 0.006, "bulge": 0.3})
	var on := func(deg: float, y: float, out := 0.2) -> Vector3:
		var a := deg_to_rad(deg)
		return brow + lean * Vector3(sin(a) * out, y, cos(a) * (out - 0.01))
	var face := func(deg: float) -> Basis: return lean * Basis(Vector3.UP, deg_to_rad(deg))
	for s: float in [-1.0, 1.0]:
		# The horns: two blades of the moon, flat and sharp, closing towards each other.
		var line := Tailor.curve([on.call(s * 47.0, 0.004, 0.196), on.call(s * 52.0, 0.085, 0.235), Vector3(s * 0.206, 0.4, 0.03), Vector3(s * 0.165, 0.5, 0.012), Vector3(s * 0.085, 0.57, 0.01)], 4)
		var widths := []
		for i in line.size():
			var u := float(i) / (line.size() - 1)
			widths.append(0.042 * pow(1.0 - u, 0.72) * (0.62 + 0.38 * sin(PI * minf(u * 1.6 + 0.2, 1.0))) + 0.0006)
		R.strap(b, line, Vector3(s * 0.28, 0.1, 1), widths, 0.02, q.metal, null, true)
		# A bat's wing folded over the temple.
		for k in 3:
			K.blade(b, on.call(s * (66.0 + 9.0 * k), 0.006, 0.202), Vector3(s * (0.55 + 0.3 * k), 0.95 - 0.36 * k, -0.35), Vector3(s, 0.1, 0.55), 0.115 - 0.018 * k, 0.05, [q.night, q.lining, q.violet], q.metal, {"shape": "spear", "rows": 5, "ridge": 0.12, "edge": 0.0055, "bend": Vector3(0, 0.12, -0.12), "back": true})
		C.gem(b, on.call(s * 63.0, 0.0, 0.204), face.call(s * 63.0), Vector3(0.026, 0.026, 0.014), q.gem, q.metal)
		for k in 2:
			_star(b, on.call(s * (16.0 + 15.0 * k), 0.03 - 0.008 * k, 0.201), face.call(s * (16.0 + 15.0 * k)), 0.021 - 0.004 * k, q.edge)
	# The moon between them, over the brow.
	var at: Vector3 = on.call(0.0, 0.076, 0.206)
	R.crescent(b, at, lean, 0.07, 0.44, 96.0, 0.011, q.metal, null, true, 18)
	R.ball(b, at + lean * Vector3(0, 0.012, 0.004), 0.034, [q.pearl], 12, 7)
	_star(b, at + lean * Vector3(0, 0.094, 0), lean, 0.026, q.edge)
	C.gem(b, on.call(0.0, 0.0, 0.204), lean, Vector3(0.02, 0.03, 0.012), q.gem, q.metal, "drop", 6)


# --- The feet ---------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var mid := Vector3(0, -0.012, -0.008)
	C.robe(b, mid, I, [Vector4(0.046, 0.054, 0.06, 0), Vector4(-0.02, 0.06, 0.066, 0), Vector4(-0.09, 0.053, 0.059, 0)], [q.night, q.night, q.deep], {"n": 14, "steps": 3})
	C.robe(b, mid, I, [Vector4(0.016, 0.062, 0.068, 0), Vector4(0.034, 0.07, 0.076, 0), Vector4(0.054, 0.078, 0.084, 0)], [q.lining, q.lining, q.lining], {"n": 24, "steps": 2, "trim": q.metal, "band": 0.007, "lining": q.deep, "cut": "front", "drop": -0.022})
	C.circlet(b, mid + Vector3(0, 0.012, 0), I, Vector2(0.062, 0.068), 0.006, q.metal, null, 16)
	C.circlet(b, mid + Vector3(0, -0.064, 0), I, Vector2(0.056, 0.062), 0.006, q.metal, null, 16)
	_moon(b, mid + Vector3(0, 0.04, 0.09), Basis(Vector3.RIGHT, -0.1), 0.022, q)
	for k in 2:
		C.ball(b, mid + Vector3(0, -0.012 - 0.024 * k, 0.066 - 0.001 * k), 0.007, q.edge, 6)


# --- The back ---------------------------------------------------------------------------

static func _back(b: Dictionary, q: Dictionary) -> void:
	var at := Vector3(0, 0.2, -0.27)
	var turn := Basis(Vector3.BACK, 0.62)
	var r := 0.56
	# The moon, shining in its silver rim, its horns towards the hero's right.
	for face: float in [1.0, -1.0]:
		var look := turn if face > 0.0 else turn * Basis(Vector3.UP, PI)
		R.crescent(b, at, look, r, 0.32, 112.0, 0.026, q.metal, q.white, false, 30)
		_moonlight(b, at, look, r, 0.32, 112.0, 0.0175)
	# A finer line of light inside it, small stones along its belly.
	R.ring(b, at, turn, r * 0.62, 0.006, 0.006, q.metal, null, true, 26, 84.0, 276.0, true)
	for k in 7:
		var a := deg_to_rad(180.0 + (k - 3) * 24.0)
		var spot := at + turn * Vector3(sin(a), cos(a), 0) * r * 0.62
		for face: float in [1.0, -1.0]:
			C.gem(b, spot + turn * Vector3(0, 0, 0.004 * face), turn if face > 0.0 else turn * Basis(Vector3.UP, PI), Vector3(0.024, 0.024, 0.014) * (1.0 if k % 2 == 1 else 0.7), q.gem, q.metal, "oval", 6)
	# Stars hanging from the upper horn, the largest nearest its tip.
	for f in [[26.0, 0.1, 0.05], [38.0, 0.19, 0.036], [50.0, 0.07, 0.03]]:
		var a := deg_to_rad(float(f[0]) + 40.0)
		var root := at + turn * Vector3(sin(a), cos(a), 0) * r * 0.93
		var low := root - Vector3(0, f[1], 0)
		K.tube(b, [root, low], [0.003], [q.metal, q.metal], 3)
		_star(b, low - Vector3(0, float(f[2]) * 1.1, 0), I, f[2], q.edge)
	# A bat perched on the lower horn, two over the belly.
	_bat(b, at + turn * Vector3(0, -r * 0.84, -0.032), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -0.62), 0.15, F.metal(q.cloth), false)
	for s: float in [-1.0, 1.0]:
		var a := deg_to_rad(180.0 + s * 58.0)
		_star(b, at + turn * Vector3(sin(a), cos(a), 0) * r * 0.87 - Vector3(0, 0, 0.03), Basis(Vector3.UP, PI), 0.05, q.metal)
