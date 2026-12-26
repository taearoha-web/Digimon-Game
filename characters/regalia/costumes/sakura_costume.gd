extends RefCounted
## ชุดซากุระบาน: the lady (or lord) of the cherry in full bloom. A flowering bough laid round
## the head like a crown; crossed collars from snow to plum; a skirt of petals, short before
## and trailing behind, that blushes towards its hem; tulip sleeves under petal caps; a deep
## plum obi tied behind in one great bow; and on the back four petals spread like a
## butterfly's wings. The strands by the cheek and the bow's long ends sway (CostumeArt).
const C := preload("res://characters/regalia/court_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const Shoes := preload("res://characters/regalia/fort_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
## The cut of the wrapped gown is the umbrella mage's; what is worn over it is not.
const Gown := preload("res://characters/regalia/parasol_regalia.gd")

const PALETTE := {"metal": Color("eeb556"), "edge": Color("ffe3a0"), "cloth": Color("fff3f6"), "gem": Color("ff5f98"), "dark": Color("7c1440"), "light": Color("ffb0d0"),
	"blush": Color("ffd0df"), "pink": Color("ff9dbf"), "rose": Color("f0588c"), "plum": Color("a81c56"), "bark": Color("6b4636"), "leaf": Color("8cc878")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "sakura"
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var q := p.duplicate()
	q.snow = F.satin(p.cloth)
	q.silk = F.brocade(p.cloth)
	for key in ["blush", "pink", "rose", "plum"]:
		q[key] = F.satin(p[key])
	q.sash = F.brocade(p.plum)
	q.pearl = F.pearl(Color("fff4f4"))
	# Flowers: two of blush, one of rose, so that a cluster is never one patch of colour.
	q.pale = [Color("ff8fb6"), Color("ffe6ee"), Color("fffafb")]
	q.warm = [Color("d8356f"), Color("ff86b0"), Color("ffc3d8")]
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _arm(b, q, side)
		"helm": _head(b, q)
		"boots": _boots(b, q)
		"shoe": Shoes.shoe(b, side, q.plum, q.rose, q.metal, {"sole": Color("5a2c22")})
		"back": _back(b, q)


static func _flower(b: Dictionary, at: Vector3, face: Basis, r: float, tones: Array, q: Dictionary, o := {}) -> void:
	B.blossom(b, at, face, r, tones, q.metal, o)


# --- The gown ---------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	Gown._nape(b, q.snow)
	Gown._bodice(b, [q.snow, q.silk, q.blush])
	# A yoke of blush silk over the shoulders, its edge cut in petals.
	C.robe(b, Vector3(0, 0, -0.008), I, [Vector4(0.09, 0.094, 0.088, 0), Vector4(0.06, 0.142, 0.122, 0), Vector4(0.006, 0.166, 0.142, 0)], [q.snow, q.blush, q.pink], {"from": 44.0, "to": 316.0, "n": 40, "steps": 4, "cut": "petal", "teeth": 8.0, "drop": 0.03, "bite": 1.4, "trim": q.metal, "band": 0.007, "side": 0.006})
	Gown._wrap(b, [[[q.snow, q.snow], null], [[q.pink, q.pink], null], [[q.rose, q.rose], null], [[q.sash, q.sash], q.metal]], 0.03, 0.0165)
	# A spray on the heart's side, two buds hanging from it.
	var face := Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -0.12)
	var at := Vector3(0.079, 0.026, 0.128)
	for k in 2:
		C.petal(b, at, face * Basis(Vector3.BACK, 2.2 + 0.9 * k), 0.056, 0.026, "leaf", [q.leaf, (q.leaf as Color).lightened(0.2)], null, {"rows": 3, "both": true})
	_flower(b, at, face, 0.046, q.pale, q, {"trim": q.metal, "inner": q.warm})
	_flower(b, at + face * Vector3(-0.036, -0.034, 0.002), face, 0.028, q.warm, q)
	B.strand(b, at + face * Vector3(0.006, -0.036, 0.004), I, 0.07, 2, 0.02, [q.warm, q.pale], q.metal, q.gem)


## The petals of the skirt fall longest behind; every tier ends in a row of petals.
static func _tier(b: Dictionary, q: Dictionary, gap: float, top: float, low: float, wide: float, trail: float, teeth: float, ramp: Array, o := {}) -> void:
	var set := {"from": gap, "to": 360.0 - gap, "n": int(teeth) * 4, "steps": 4, "folds": teeth, "deep": 0.05, "gather": 0.1, "shade": 0.16, "trim": q.metal, "band": 0.008, "side": 0.007, "bite": 1.5,
		"drop": 1.0, "cut": func(f: float, a: float) -> float: return trail * pow(0.5 - 0.5 * cos(a), 1.3) + 0.036 * pow(absf(sin(PI * f * teeth)), 0.6)}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(top + 0.03, 0.118, 0.108, -0.018), Vector4(top, 0.132, 0.121, -0.018), Vector4(lerpf(top, low, 0.45), lerpf(0.132, wide, 0.68), lerpf(0.121, wide, 0.68), -0.018), Vector4(low, wide, wide * 0.98, -0.018)], ramp, set)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	# The plum under-silk, closed in front and short: the knees come through under it.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.118, 0.108, -0.018), Vector4(0.02, 0.15, 0.142, -0.018), Vector4(-0.115, 0.186, 0.182, -0.018)], [q.plum, q.sash, q.sash], {"n": 30, "steps": 3, "folds": 10.0, "deep": 0.035, "trim": q.metal, "band": 0.008, "cut": "back", "drop": 0.02})
	_tier(b, q, 21.0, 0.05, -0.135, 0.262, 0.125, 9.0, [q.pink, q.pink, q.rose, q.rose], {"lining": q.blush, "inset": 0.014})
	_tier(b, q, 27.0, 0.065, -0.085, 0.262, 0.1, 9.0, [q.blush, q.blush, q.pink, q.rose])
	_tier(b, q, 33.0, 0.08, -0.03, 0.238, 0.078, 8.0, [q.snow, q.silk, q.blush, q.pink])
	# The sash, its cord, and the flower that holds it.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.152, 0.13, 0.133, -0.014), Vector4(0.098, 0.141, 0.141, -0.016), Vector4(0.046, 0.142, 0.138, -0.018)], [q.sash, q.sash, q.sash], {"n": 24, "steps": 3, "trim": q.metal, "band": 0.008})
	C.circlet(b, Vector3(0, 0.15, -0.014), I, Vector2(0.131, 0.134), 0.007, q.metal, null, 20)
	C.circlet(b, Vector3(0, 0.099, -0.016), I, Vector2(0.142, 0.142), 0.013, q.metal, q.blush, 20)
	_flower(b, Vector3(0, 0.099, 0.142), I, 0.05, q.pale, q, {"trim": q.metal, "inner": q.warm})
	for s: float in [-1.0, 1.0]:
		_flower(b, Vector3(s * 0.052, 0.093, 0.133), Basis(Vector3.UP, s * 0.4), 0.025, q.warm, q)
		# Two sash ends in front, cut like petals.
		C.petal(b, Vector3(s * 0.036, 0.062, 0.128), C.down(Basis(Vector3.UP, s * 0.2) * Basis(Vector3.RIGHT, -0.24) * Basis(Vector3.BACK, s * 0.14)), 0.16 if s > 0.0 else 0.19, 0.068, "heart", [q.snow, q.blush, q.pink], q.metal, {"rows": 6, "edge": 0.007, "notch": 0.09})
		C.tassel(b, Vector3(s * 0.088, 0.086, 0.112), Basis(Vector3.BACK, s * 0.12), 0.1, q.rose, q.metal)
	# The great bow: two loops like petals over two that droop, a blossom for its knot.
	var knot := Vector3(0, 0.11, -0.2)
	var back := Basis(Vector3.UP, PI)
	for s: float in [-1.0, 1.0]:
		_loop(b, q, knot, back * Basis(Vector3.BACK, -s * 2.1), 0.23, 0.17, [q.plum, q.plum, q.rose], s)
		_loop(b, q, knot + Vector3(0, 0.016, -0.02), back * Basis(Vector3.BACK, -s * 1.16), 0.33, 0.25, [q.plum, q.rose, q.rose, q.pink], s)
	C.petal(b, knot + Vector3(0, 0.055, -0.05), C.down(back), 0.115, 0.085, "tongue", [q.sash, q.sash], q.metal, {"rows": 4, "bulge": 0.4, "edge": 0.007})
	_flower(b, knot + Vector3(0, 0.0, -0.088), back, 0.058, q.pale, q, {"trim": q.metal, "inner": q.warm})


## One loop of the bow standing along the basis' +y: the silk outside, its dark inside.
static func _loop(b: Dictionary, q: Dictionary, at: Vector3, turn: Basis, long: float, wide: float, ramp: Array, s: float) -> void:
	C.petal(b, at, turn * Basis(Vector3.RIGHT, 0.14), long, wide, "heart", ramp, q.metal, {"rows": 7, "bulge": 0.26, "edge": 0.009, "notch": 0.1, "both": true, "back": [q.plum, q.plum]})
	for k in 2:
		# The gathers that run out from the knot.
		C.strip(b, [at + turn * Vector3((k - 0.5) * wide * 0.16, long * 0.12, wide * 0.17), at + turn * Vector3((k - 0.5) * wide * 0.36, long * 0.4, wide * 0.27), at + turn * Vector3((k - 0.5) * wide * 0.52, long * 0.66, wide * 0.25)], turn * Vector3(0, 0, 1), func(u: float) -> float: return 0.014 * (1.0 - u * 0.8), [q.plum, q.plum], {"bulge": 0.2})


# --- The sleeves ------------------------------------------------------------------------

static func _arm(b: Dictionary, q: Dictionary, side: float) -> void:
	Gown._swing(b, side, 0.112, 0.156, 0.1, [q.rose, q.plum], q.metal, q.plum, {"n": 16, "steps": 3})
	Gown._swing(b, side, 0.112, 0.124, 0.12, [q.snow, q.silk, q.blush, q.pink], q.metal, q.blush, {"n": 25, "cut": "petal", "teeth": 5.0, "drop": 0.06, "folds": 5.0})
	# The cap: three petals laid over the shoulder, the middle one on top.
	var at := Vector3(side * 0.012, 0.058, -0.016)
	for k in 3:
		var yaw: float = [-52.0, 52.0, 0.0][k]
		C.petal(b, at + Vector3(0, 0.008 if k == 2 else 0.0, 0), C.down(Basis(Vector3.UP, side * PI * 0.5 + deg_to_rad(yaw)) * Basis(Vector3.RIGHT, -0.92 if k < 2 else -1.12)), 0.145 if k < 2 else 0.17, 0.128 if k < 2 else 0.14, "heart", [q.rose, q.pink, q.blush, q.snow], q.metal, {"rows": 6, "edge": 0.007, "bulge": 0.2, "notch": 0.12, "lean": -0.035, "both": true, "back": q.rose})
	var face := Gown._out(side, 0.95, 0.4)
	_flower(b, Vector3(side * 0.046, 0.088, 0.02), face, 0.056, q.pale, q, {"trim": q.metal, "inner": q.warm})
	_flower(b, Vector3(side * 0.018, 0.074, 0.062), Gown._out(side, 0.7, 1.0), 0.034, q.warm, q)
	C.tassel(b, Vector3(side * 0.082, 0.03, 0.074), Basis(Vector3.BACK, side * 0.2), 0.09, q.rose, q.metal)


# --- The head ---------------------------------------------------------------------------

static func _head(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	# The bough: from behind the left ear over the crown, its tip free beyond the right.
	var line := [Vector3(0.226, 0.13, -0.07), Vector3(0.252, 0.25, -0.03), Vector3(0.196, 0.31, 0.02), Vector3(0.07, 0.368, 0.045), Vector3(-0.075, 0.38, 0.03), Vector3(-0.205, 0.42, -0.01), Vector3(-0.29, 0.51, -0.05)]
	S.bough(b, line, 0.02, [q.bark, q.bark, (q.bark as Color).lightened(0.22)], [[0.5, Vector3(0.25, 1.0, -0.1), 0.12], [0.68, Vector3(-0.5, 0.6, 0.5), 0.085], [0.3, Vector3(0.9, 0.55, -0.1), 0.11], [0.84, Vector3(-0.9, 0.12, 0.1), 0.1]], 3, 6)
	var hub := Vector3(0, 0.16, -0.01)
	# Where the flowers sit: place, how big, which kind, how far each turns to the front.
	for f in [[Vector3(0.262, 0.262, 0.0), 0.062, 1, 0.4], [Vector3(0.2, 0.31, 0.052), 0.088, 0, 0.75], [Vector3(0.122, 0.355, 0.075), 0.06, 1, 0.8], [Vector3(0.03, 0.378, 0.074), 0.072, 0, 0.75], [Vector3(-0.062, 0.388, 0.058), 0.054, 1, 0.7], [Vector3(-0.142, 0.406, 0.036), 0.066, 0, 0.65], [Vector3(-0.232, 0.45, 0.0), 0.05, 1, 0.5], [Vector3(-0.296, 0.52, -0.045), 0.056, 0, 0.5],
		[Vector3(0.118, 0.48, 0.03), 0.046, 0, 0.7], [Vector3(-0.31, 0.442, -0.01), 0.04, 1, 0.5], [Vector3(0.342, 0.29, -0.03), 0.042, 0, 0.5], [Vector3(0.24, 0.17, -0.085), 0.05, 0, -0.2], [Vector3(0.14, 0.35, -0.06), 0.06, 1, -0.8], [Vector3(-0.02, 0.39, -0.035), 0.058, 0, -0.8], [Vector3(-0.17, 0.418, -0.04), 0.05, 1, -0.7]]:
		var at: Vector3 = f[0]
		var way := ((at - hub).normalized() * 0.7 + Vector3(0, 0, float(f[3]) * 1.5)).normalized()
		var x := Vector3.UP.cross(way).normalized()
		var tones: Array = q.pale if int(f[2]) == 0 else q.warm
		_flower(b, at, Basis(x, way.cross(x), way), f[1], tones, q, {"turn": at.x * 9.0, "trim": gold, "inner": q.warm} if float(f[1]) > 0.064 else {"turn": at.x * 9.0})
	for l in [[Vector3(0.24, 0.26, 0.03), 1.0, 0.075], [Vector3(0.1, 0.39, 0.03), -0.3, 0.07], [Vector3(-0.1, 0.41, 0.02), 0.5, 0.065], [Vector3(-0.25, 0.48, -0.03), 1.6, 0.06], [Vector3(0.16, 0.37, 0.03), 0.4, 0.06]]:
		C.petal(b, l[0], Basis(Vector3.BACK, -float(l[1])) * Basis(Vector3.RIGHT, 0.2), l[2], float(l[2]) * 0.42, "leaf", [q.leaf, (q.leaf as Color).lightened(0.22)], null, {"rows": 3, "both": true, "back": (q.leaf as Color).darkened(0.12)})
	# A flat gold pin and a small flower answer it on the right.
	var turn := Basis(Vector3.UP, -1.0) * Basis(Vector3.RIGHT, -0.15)
	_flower(b, Vector3(-0.196, 0.228, 0.088), turn, 0.05, q.pale, q, {"trim": gold, "inner": q.warm})
	_flower(b, Vector3(-0.214, 0.196, 0.044), Basis(Vector3.UP, -1.3), 0.032, q.warm, q)
	# Behind, a comb of pearl holds the hair.
	C.plaque(b, Vector3(0, 0.235, -0.196), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.35), Gown._comb(0.09), gold, q.sash, 0.012, 0.78)
	for k in 5:
		C.ball(b, Vector3((k - 2) * 0.034, 0.272 - 0.008 * absf(k - 2.0), -0.2 + 0.01 * absf(k - 2.0)), 0.014, q.pearl, 7)


# --- The feet ---------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var mid := Vector3(0, -0.02, -0.008)
	C.robe(b, mid, I, [Vector4(0.04, 0.052, 0.058, 0), Vector4(-0.02, 0.058, 0.064, 0), Vector4(-0.085, 0.052, 0.058, 0)], [q.snow, q.snow, q.blush], {"n": 14, "steps": 2})
	C.robe(b, mid, I, [Vector4(0.02, 0.06, 0.066, 0), Vector4(0.034, 0.066, 0.072, 0), Vector4(0.052, 0.078, 0.084, 0)], [q.rose, q.pink, q.blush], {"n": 30, "steps": 2, "trim": q.metal, "band": 0.006, "cut": "petal", "teeth": 6.0, "drop": -0.02, "lining": q.rose})
	# Plum ribbons crossed up the shin.
	for k in 2:
		for s: float in [-1.0, 1.0]:
			var y := -0.012 - 0.034 * k
			C.strip(b, Tailor.curve([mid + Vector3(-s * 0.057, y + 0.016, 0.022), mid + Vector3(0, y, 0.071), mid + Vector3(s * 0.057, y - 0.016, 0.022)], 3), [Vector3(-s, 0, 0.5), Vector3(0, 0, 1), Vector3(s, 0, 0.5)], 0.012, [q.sash, q.sash], {"bulge": 0.4})
	_flower(b, mid + Vector3(0, 0.03, 0.078), Basis(Vector3.RIGHT, -0.1), 0.03, q.pale, q, {"trim": q.metal})


# --- The back ---------------------------------------------------------------------------

## A petal of the wings: a pale one with a deeper, smaller one laid on its heart, veins of
## gold running out from it to the stamens. The same on both faces.
static func _wing(b: Dictionary, q: Dictionary, at: Vector3, turn: Basis, long: float, wide: float) -> void:
	var tones := [q.plum, q.rose, F.satin(Color("ff92b8")), F.satin(Color("ffb0cc")), F.satin(Color("ff9cc0"))]
	C.petal(b, at, turn, long, wide, "heart", tones, q.metal, {"rows": 9, "bulge": 0.1, "edge": 0.012, "notch": 0.15, "both": true, "back": tones})
	for face: float in [1.0, -1.0]:
		var lift := Vector3(0, 0, 0.012 * face)
		C.petal(b, at + turn * lift, turn if face > 0.0 else turn * Basis(Vector3.UP, PI), long * 0.62, wide * 0.6, "heart", [q.plum, q.rose, q.pink, q.blush], q.metal, {"rows": 5, "bulge": 0.1 if face > 0.0 else -0.05, "edge": 0.006, "notch": 0.15})
		for k in 5:
			var x: float = [-0.62, -0.32, 0.0, 0.32, 0.62][k]
			var far: float = [0.66, 0.78, 0.6, 0.78, 0.66][k]
			var path := []
			for i in 4:
				var u := lerpf(0.2, far, i / 3.0)
				var half: float = C.cut("heart", u) * wide
				var puff := wide * 0.1 * sin(PI * minf(0.14 + u * 0.86, 1.0))
				var w := x * u / far
				path.append(at + turn * Vector3(w * half, long * (u - 0.15 * u * u * (1.0 - absf(w))), (puff * (1.0 - w * w) + 0.02) if face > 0.0 else puff * (1.0 - w * w) * 0.6 - 0.024))
			C.strip(b, path, turn * Vector3(0, 0, face), func(u: float) -> float: return wide * 0.026 * (1.0 - 0.6 * u), [q.rose, q.metal], {"bulge": 0.3})
			C.ball(b, path[-1], wide * (0.022 if k % 2 == 0 else 0.03), q.metal, 6)


static func _back(b: Dictionary, q: Dictionary) -> void:
	var at := Vector3(0, 0.02, -0.165)
	for s: float in [-1.0, 1.0]:
		var sweep := Basis(Vector3.UP, s * 0.36)
		_wing(b, q, at + Vector3(s * 0.05, -0.02, 0.01), sweep * Basis(Vector3.BACK, -s * 1.72), 0.5, 0.36)
		_wing(b, q, at + Vector3(s * 0.04, 0.05, -0.012), sweep * Basis(Vector3.BACK, -s * 0.86), 0.78, 0.5)
	_flower(b, at + Vector3(0, 0.05, -0.045), Basis(Vector3.UP, PI), 0.07, q.pale, q, {"trim": q.metal, "inner": q.warm})
