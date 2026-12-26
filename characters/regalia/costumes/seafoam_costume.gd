extends RefCounted
## ชุดคลื่นทะเล: the child of the coral sea. A gown of scales that breaks into foam, short in
## front and long behind; a scallop on either shoulder and a pearl in an open shell on the
## breast; branches of coral for a crown. Behind, a fighting fish's veil: its rays stand here,
## the veil itself and the fins at the ears sway (CostumeArt).
## Silver, pearl, sea green and one warm colour, the coral's.

const C := preload("res://characters/regalia/court_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const Fort := preload("res://characters/regalia/fort_kit.gd")
const R := preload("res://characters/regalia/regal_kit.gd")
const S := preload("res://characters/regalia/swift_kit.gd")

const PALETTE := {"metal": Color("e4ebf3"), "edge": Color("ffffff"), "cloth": Color("8fe0ea"), "gem": Color("ff7a72"), "dark": Color("1b7f9e"), "light": Color("8ff2ff"),
	"deep": Color("1f8db0"), "aqua": Color("4cc9dc"), "pale": Color("b4f0f0"), "foam": Color("f5fcfb"), "blush": Color("ffd9cc"), "coral": Color("ff8272")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "seafoam"

const I := Basis.IDENTITY
const CZ := -0.008
const HZ := -0.018


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	match part:
		"chest": _chest(b, p)
		"belt": _gown(b, p)
		"pauldron": _arm(b, p, side)
		"helm": _crown(b, p)
		"boots": _boots(b, p, side)
		"shoe": Fort.shoe(b, side, F.pearl(p.foam), F.pearl(p.pale), p.metal, {"sole": p.deep})
		"back": _back(b, p)


## A scallop shell facing the basis' +z, its hinge at [param at], fanned up +y: [param n]
## flutes over a dome, its lip bordered in [param trim].
static func scallop(b: Dictionary, at: Vector3, basis: Basis, r: float, ramp: Array, trim: Color, o := {}) -> void:
	var n: int = o.get("n", 7)
	var span: float = deg_to_rad(o.get("span", 80.0))
	var dome: float = o.get("dome", 0.34)
	var wide: float = o.get("wide", 1.0)
	var per: int = o.get("per", 3)
	var pts := []
	var cols := []
	var outs := []
	for q in [[0.05, 0], [0.3, 0], [0.55, 0], [0.78, 0], [0.92, 0], [0.92, 1], [0.97, 2], [1.0, 1]]:
		var v: float = q[0]
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for k in n * per + 1:
			var x := float(k) / (n * per)
			var a := lerpf(-span, span, x)
			var flute := absf(sin(PI * n * x))
			var long := r * v * (0.88 + 0.12 * cos(a)) * (1.0 + 0.07 * flute * v)
			var high := r * (dome * sin(PI * 0.66 * v) * (0.55 + 0.45 * cos(a)) + 0.06 * flute * v) + (0.002 if int(q[1]) == 2 else 0.0)
			line.append(at + basis * Vector3(sin(a) * long * wide, cos(a) * long, high))
			tint.append(trim.lightened(0.1 * int(q[1])) if int(q[1]) > 0 else Tailor.shade(ramp, v / 0.92).darkened(0.2 * (1.0 - flute)))
			out.append(basis * Vector3(sin(a) * 0.5 * v, cos(a) * 0.5 * v, 1.0))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	C.sheet(b, pts, cols, outs)
	if o.get("both", false):
		var behind := []
		var dye := []
		for i in [0, 2, 4, 7]:
			var line: PackedVector3Array = []
			var tint: PackedColorArray = []
			for k in range(0, n * per + 1, 2):
				line.append(pts[i][k] - basis.z * 0.004)
				tint.append((ramp[-1] as Color).darkened(0.1 if k % 4 == 0 else 0.0))
			behind.append(line)
			dye.append(tint)
		C.sheet(b, behind, dye, -basis.z)


## A great pearl, round from every side.
static func _pearl(b: Dictionary, at: Vector3, r: float, color: Color) -> void:
	var line := []
	for i in 9:
		line.append(Vector2(sin(PI * i / 8.0), cos(PI * i / 8.0)) * r)
	C.turn(b, at, I, line, [color], 14)


## Pearls strung from [param from] to [param to], sagging by [param sag].
static func _string(b: Dictionary, p: Dictionary, from: Vector3, to: Vector3, sag: Vector3, n: int, r: float) -> void:
	for k in n:
		var u := (k + 0.5) / n
		C.ball(b, from.lerp(to, u) + sag * 4.0 * u * (1.0 - u), r * (1.0 if k % 2 == 0 else 0.76), F.pearl(p.foam), 5)


# --- The gown -----------------------------------------------------------------------------

static func _chest(b: Dictionary, p: Dictionary) -> void:
	var foam := F.pearl(p.foam)
	var metal: Color = p.metal
	C.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.108, 0.1, CZ), Vector4(-0.02, 0.122, 0.12, CZ), Vector4(-0.075, 0.127, 0.127, CZ), Vector4(-0.13, 0.131, 0.137, CZ)], [F.scale(p.pale), F.scale(p.aqua), F.scale(p.deep)], {"n": 20, "steps": 5})
	# Two waves breaking on the shoulders, the foam over the water.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.08, 0.098, 0.09, CZ), Vector4(0.046, 0.14, 0.12, CZ), Vector4(0.0, 0.168, 0.142, CZ)], [F.satin(p.aqua), F.satin(p.aqua), F.satin(p.pale)], {"n": 36, "steps": 3, "trim": metal, "band": 0.008, "cut": "scallop", "teeth": 9.0, "drop": 0.026, "bite": 1.4})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.108, 0.072, 0.072, CZ), Vector4(0.088, 0.112, 0.104, CZ), Vector4(0.054, 0.152, 0.138, CZ)], [foam, foam, F.pearl(p.pale)], {"n": 36, "steps": 2, "trim": F.satin(p.coral), "band": 0.007, "cut": "scallop", "teeth": 9.0, "drop": 0.02, "bite": 1.4})
	# A ruff of foam behind the neck, open in front.
	C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.078, 0.084, 0.082, 0), Vector4(0.108, 0.098, 0.096, 0), Vector4(0.142, 0.132, 0.13, 0)], [F.pearl(p.pale), foam], {"from": 54.0, "to": 306.0, "n": 30, "steps": 3, "folds": 7.0, "deep": 0.05, "trim": F.satin(p.coral), "band": 0.006, "cut": "back", "drop": -0.02, "lining": F.pearl(p.pale)})
	# The pearl in its open shell.
	var at := Vector3(0, -0.022, 0.128)
	var tilt := Basis(Vector3.RIGHT, -0.1)
	scallop(b, at, tilt, 0.096, [F.pearl(p.coral), F.pearl(p.blush), foam], metal, {"dome": 0.2})
	scallop(b, at + Vector3(0, -0.002, 0.002), tilt * Basis(Vector3.BACK, PI), 0.056, [F.pearl(p.coral), F.pearl(p.blush), foam], metal, {"dome": 0.3, "n": 5, "span": 72.0, "per": 2})
	_pearl(b, at + tilt * Vector3(0, 0.012, 0.034), 0.036, F.pearl(Color("fffaf6")))
	for s: float in [-1.0, 1.0]:
		_string(b, p, Vector3(s * 0.05, -0.012, 0.14), Vector3(s * 0.128, 0.044, 0.07), Vector3(s * 0.012, -0.016, 0.018), 5, 0.0095)


static func _tier(b: Dictionary, front: float, back: float, wide: float, ramp: Array, o := {}) -> void:
	var set := {"n": 40, "steps": 3, "folds": 10.0, "deep": 0.07, "gather": 0.05, "cut": func(f: float, a: float) -> float: return pow(0.5 - 0.5 * cos(a), 0.8) * (front - back) + 0.02 * absf(sin(PI * 10.0 * f)), "drop": 1.0, "bite": 1.6}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.112, 0.102, HZ), Vector4(0.07, 0.128, 0.118, HZ), Vector4(lerpf(0.07, front, 0.5), 0.146, 0.136, HZ), Vector4(front, wide, wide * 0.97, HZ)], ramp, set)


## Scales to the hips, then two falls of foam, the hem rising to the knee in front.
static func _gown(b: Dictionary, p: Dictionary) -> void:
	var foam := F.pearl(p.foam)
	var metal: Color = p.metal
	var coral := F.satin(p.coral)
	_tier(b, -0.165, -0.29, 0.206, [F.satin(p.aqua), F.satin(p.aqua), F.satin(p.pale), F.satin(p.foam)], {"trim": metal, "band": 0.009, "line": [coral, 0.008], "steps": 4, "lining": F.satin(p.aqua), "inset": 0.016})
	_tier(b, -0.098, -0.2, 0.2, [F.satin(p.deep), F.satin(p.aqua), F.satin(p.pale), F.satin(p.foam)], {"trim": metal, "band": 0.008, "folds": 9.0, "n": 36, "cut": func(f: float, a: float) -> float: return pow(0.5 - 0.5 * cos(a), 0.8) * 0.1 + 0.022 * absf(sin(PI * 9.0 * f))})
	_tier(b, -0.038, -0.11, 0.182, [F.satin(p.deep), F.satin(p.deep), F.satin(p.aqua), F.satin(p.pale)], {"trim": F.pearl(p.foam), "band": 0.008, "folds": 8.0, "n": 32, "cut": func(f: float, a: float) -> float: return pow(0.5 - 0.5 * cos(a), 0.8) * 0.072 + 0.02 * absf(sin(PI * 8.0 * f))})
	for row in 2:
		C.ring(b, Vector3(0, 0, HZ), I, 0.046 + 0.03 * row, Vector2(0.142 - 0.008 * row, 0.132 - 0.008 * row), 14, 0.066, 0.068, "round", [F.scale(p.pale), F.scale(p.aqua)] if row == 0 else [F.scale(p.aqua), F.scale(p.deep)], metal, -20.0, 12.0 * (row % 2), 360.0 + 12.0 * (row % 2), {"edge": 0.0045, "rows": 2, "bulge": 0.16}, true)
	# The fin that hangs in front.
	C.petal(b, Vector3(0, 0.074, 0.118), C.down(Basis(Vector3.RIGHT, -0.22)), 0.15, 0.074, "leaf", [F.pearl(p.pale), foam, F.pearl(p.blush)], coral, {"rows": 5, "edge": 0.007, "bulge": 0.16})
	for k in 3:
		C.petal(b, Vector3(0, 0.07, 0.128), C.down(Basis(Vector3.BACK, (k - 1) * 0.24) * Basis(Vector3.RIGHT, -0.21)), 0.112 - 0.016 * absf(k - 1.0), 0.008, "leaf", [metal, metal], null, {"rows": 2, "bulge": 0.5})
	C.circlet(b, Vector3(0, 0.094, HZ), I, Vector2(0.138, 0.136), 0.013, metal, coral, 28)
	for s: float in [-1.0, 1.0]:
		_string(b, p, Vector3(s * 0.04, 0.086, 0.13), Vector3(s * 0.142, 0.082, 0.016), Vector3(s * 0.05, -0.034, 0.05), 6, 0.01)
	# A starfish for the buckle.
	C.plaque(b, Vector3(0, 0.094, 0.13), Basis(Vector3.BACK, 0.12), C.star_line(0.046, 5, 0.46), F.satin((p.coral as Color).darkened(0.08)), F.satin((p.coral as Color).lightened(0.2)), 0.009, 0.7)
	C.ball(b, Vector3(0, 0.094, 0.148), 0.0135, foam, 7)


# --- Shoulders and boots ---------------------------------------------------------------------

static func _arm(b: Dictionary, p: Dictionary, side: float) -> void:
	var foam := F.pearl(p.foam)
	var metal: Color = p.metal
	var along := Basis(Vector3.BACK, side * 0.5)
	var at := Vector3(side * 0.004, 0.004, -0.012)
	# Two short frills along the arm, the water under the foam.
	C.robe(b, at, along, [Vector4(0.02, 0.05, 0.052, 0), Vector4(-0.05, 0.064, 0.067, 0), Vector4(-0.12, 0.082, 0.086, 0)], [F.satin(p.aqua), F.satin(p.pale), F.satin(p.foam)], {"n": 28, "steps": 2, "folds": 7.0, "deep": 0.07, "gather": 0.0, "trim": metal, "band": 0.007, "line": [F.satin(p.coral), 0.006], "lining": F.satin(p.aqua)})
	C.robe(b, at, along, [Vector4(0.03, 0.04, 0.042, 0), Vector4(-0.02, 0.066, 0.069, 0), Vector4(-0.066, 0.079, 0.083, 0)], [F.satin(p.deep), F.satin(p.aqua), F.satin(p.pale)], {"n": 28, "steps": 2, "folds": 7.0, "deep": 0.05, "gather": 0.0, "trim": metal, "band": 0.006})
	# The scallop over the shoulder, a pearl at its hinge.
	var lie := Basis(Vector3(0, 0, -side), Vector3(side * 0.9, -0.42, 0.0).normalized(), Vector3(side * 0.42, 0.9, 0.0).normalized())
	scallop(b, Vector3(side * -0.018, 0.066, -0.006), lie, 0.176, [F.pearl(p.coral), F.pearl(p.blush), foam, foam], metal, {"dome": 0.36, "wide": 1.02, "both": true})
	C.ball(b, Vector3(side * -0.006, 0.084, -0.002), 0.02, foam, 8)
	for s: float in [-1.0, 1.0]:
		C.ball(b, Vector3(side * -0.008, 0.077, s * 0.03 - 0.002), 0.011, foam, 6)


static func _boots(b: Dictionary, p: Dictionary, side: float) -> void:
	var foam := F.pearl(p.foam)
	var metal: Color = p.metal
	var mid := Vector3(0, -0.012, -0.004)
	C.robe(b, mid, I, [Vector4(0.028, 0.058, 0.063, 0), Vector4(-0.02, 0.061, 0.067, 0), Vector4(-0.07, 0.054, 0.06, 0)], [F.scale(p.aqua), F.scale(p.aqua), F.scale(p.deep)], {"n": 14, "steps": 3})
	C.robe(b, mid, I, [Vector4(0.012, 0.06, 0.065, 0), Vector4(0.03, 0.063, 0.068, 0), Vector4(0.05, 0.073, 0.078, 0)], [foam, foam], {"n": 24, "steps": 2, "folds": 6.0, "deep": 0.05, "trim": metal, "band": 0.006, "lining": F.pearl(p.pale)})
	C.circlet(b, mid + Vector3(0, 0.01, 0), I, Vector2(0.061, 0.067), 0.007, metal, null, 14)
	# A fin off the calf.
	D.web(b, Vector3(side * 0.05, -0.012, -0.024), Vector3(side * 0.5, 0.0, 1.0).normalized(), [[Vector3(side * 0.5, 1.0, -0.3), 0.07], [Vector3(side * 0.9, 0.6, -0.5), 0.082], [Vector3(side * 1.0, 0.1, -0.5), 0.07], [Vector3(side * 0.8, -0.4, -0.4), 0.05]], F.pearl(p.pale), F.satin(p.coral), metal, {"r": 0.004, "sag": 0.24})
	scallop(b, mid + Vector3(0, -0.012, 0.064), Basis(Vector3.RIGHT, -0.05), 0.036, [F.pearl(p.coral), F.pearl(p.blush), foam], metal, {"n": 5, "dome": 0.3, "per": 2})
	C.ball(b, mid + Vector3(0, -0.012, 0.074), 0.0105, foam, 6)


# --- The head --------------------------------------------------------------------------------

const BROW := Vector3(0, 0.205, 0.004)


static func _on(deg: float, y: float, out := 0.2) -> Vector3:
	var a := deg_to_rad(deg)
	return BROW + Basis(Vector3.RIGHT, -0.14) * Vector3(sin(a) * out, y, cos(a) * (out - 0.01))


## A branch of coral: a stem and its twigs, pearls at some tips.
static func _coral(b: Dictionary, p: Dictionary, root: Vector3, points: Array, thick: float, twigs: Array) -> void:
	var line := [root]
	for q in points:
		line.append(root + (q as Vector3))
	var ramp := [F.satin((p.coral as Color).darkened(0.12)), F.satin(p.coral), F.satin((p.coral as Color).lerp(p.blush, 0.6))]
	S.bough(b, line, thick, ramp, twigs, 3, 6)
	C.ball(b, line[-1], thick * 0.95, F.pearl(p.foam), 6)


static func _crown(b: Dictionary, p: Dictionary) -> void:
	var foam := F.pearl(p.foam)
	var metal: Color = p.metal
	var lean := Basis(Vector3.RIGHT, -0.14)
	# A ring of little waves, higher towards the brow.
	R.standing(b, BROW, lean, Vector2(0.187, 0.177), -104.0, 104.0, 6.0, 0.3, func(deg: float) -> float: return 0.02 + (0.026 + 0.014 * cos(deg_to_rad(deg))) * pow(absf(cos(deg_to_rad(deg) * 5.5)), 0.7), [F.satin(p.deep), F.satin(p.aqua), F.satin(p.pale)], F.satin(p.aqua), foam, 0.0075, 38, 2)
	C.circlet(b, BROW, lean, Vector2(0.192, 0.182), 0.011, metal, null, 22, -112.0, 112.0)
	for k in 11:
		var deg := (k - 5) * 17.0
		if k != 5:
			C.ball(b, _on(deg, 0.0, 0.203), 0.0115, foam, 6)
	# The coral grows higher towards the temples, like a stag's.
	for s: float in [-1.0, 1.0]:
		_coral(b, p, _on(s * 34.0, 0.01, 0.196), [Vector3(s * 0.02, 0.06, -0.004), Vector3(s * 0.016, 0.12, -0.03), Vector3(s * 0.06, 0.205, -0.05)], 0.022, [[0.3, Vector3(-s * 0.45, 0.9, 0.1), 0.085], [0.5, Vector3(s * 0.9, 0.7, 0.0), 0.095], [0.72, Vector3(-s * 0.5, 0.85, -0.1), 0.065]])
		_coral(b, p, _on(s * 66.0, 0.01, 0.196), [Vector3(s * 0.03, 0.05, -0.01), Vector3(s * 0.05, 0.11, -0.03), Vector3(s * 0.11, 0.165, -0.05)], 0.019, [[0.4, Vector3(-s * 0.3, 0.9, 0.0), 0.075], [0.62, Vector3(s * 0.95, 0.4, -0.1), 0.065]])
	# A shell over the brow with its pearl.
	scallop(b, _on(0.0, 0.004, 0.204), lean * Basis(Vector3.RIGHT, -0.06), 0.088, [F.pearl(p.coral), F.pearl(p.blush), foam], metal, {"dome": 0.24, "both": true})
	_pearl(b, _on(0.0, 0.014, 0.226), 0.022, foam)


# --- The back, without wings ---------------------------------------------------------------------

## The clasp the veil hangs from: a shell between two sprays of coral, pearls across.
static func _back(b: Dictionary, p: Dictionary) -> void:
	var foam := F.pearl(p.foam)
	var turn := Basis(Vector3.UP, PI)
	var at := Vector3(0, 0.02, -0.17)
	for s: float in [-1.0, 1.0]:
		_string(b, p, at + Vector3(s * 0.03, 0.0, -0.01), Vector3(s * 0.12, 0.06, -0.1), Vector3(0, -0.02, -0.02), 4, 0.0105)
	scallop(b, at, turn, 0.078, [F.pearl(p.coral), F.pearl(p.blush), foam], p.metal, {"dome": 0.3})
	_pearl(b, at + Vector3(0, 0.006, -0.03), 0.024, foam)
