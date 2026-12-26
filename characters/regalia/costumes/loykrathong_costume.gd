extends RefCounted
## ชุดลอยกระทง: Thai court dress on the night of the floating lamps. A chada of gold tiers over
## rings of lotus petals, flame wings at the ears; the broad collar (krong so), a pleated gold
## sabai over the left shoulder, flame epaulettes (inthanu) and armlets; a brocade skirt with its
## pleated front (na nang) and the emerald cloths of the belt; slippers with upturned toes; and
## behind it all the krathong: folded leaves and lotus petals with candles alight round them.
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const M := preload("res://characters/regalia/mage_regalia.gd")
const I := Basis.IDENTITY
const HEAD := Vector3(0, 0.208, 0.0)
const BROW := Vector2(0.192, 0.186)

const PALETTE := {"metal": Color("f0a92a"), "edge": Color("ffdf8a"), "cloth": Color("a81230"), "gem": Color("ff2440"), "dark": Color("5e0a20"), "light": Color("ffc66a"),
	"leaf": Color("0b6a48"), "jade": Color("16b87e"), "lotus": Color("ff8fbc"), "ivory": Color("fff2d6"), "flame": Color("ffb424")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "loykrathong"


static func _dye(p: Dictionary) -> Dictionary:
	var g := GearFinish
	return {"metal": p.metal, "edge": p.edge, "ruby": p.gem, "jade": g.gem(p.jade), "silk": g.brocade(p.cloth), "wine": g.satin(p.dark), "leaf": g.satin(p.leaf),
		"band": g.brocade(p.leaf), "green": p.leaf, "fresh": (p.leaf as Color).lerp(p.jade, 0.5), "lotus": p.lotus, "pale": Color("ffdce8"), "gold": g.satin(Color("f3b843")),
		"ivory": g.satin(p.ivory), "flame": g.gem(p.flame), "heart": g.gem(Color("fff0b0"))}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var q := _dye(p)
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _pauldron(b, q, side)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"shoe": _shoe(b, q, side)
		"back": _krathong(b, q)


## A jewel in a flower of four gold leaves.
static func _jewel(b: Dictionary, q: Dictionary, at: Vector3, basis: Basis, s: float, stone: Color) -> void:
	for k in 4:
		R.leaf(b, at - basis.z * 0.002, basis * R.spun(90.0 * k), s * (1.15 if k % 2 == 0 else 0.95), s * 0.8, "flame", q.metal, [q.metal, q.edge], 0.0, 0.2, 0.0, 0.0, 2, 0.24)
	R.stone(b, at + basis.z * s * 0.12, basis, Vector3(s * 0.8, s * 0.95, s * 0.5), stone, q.edge, "oval", 7)


# --- The breast ----------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var c := Vector3(0, 0, -0.006)
	var front := R.cut(c, [Vector4(0.094, 0.084, 0.078, 0.004), Vector4(0.05, 0.12, 0.102, 0.002), Vector4(-0.03, 0.131, 0.112, 0), Vector4(-0.125, 0.135, 0.115, 0)], -104.0, 104.0)
	R.cloth(b, front, [[0.0, q.silk], [1.0, q.silk]], 16, 3, null, 0.0)
	var back := R.cut(c, [Vector4(0.112, 0.09, 0.088, 0), Vector4(0.076, 0.158, 0.13, 0), Vector4(0.0, 0.162, 0.136, 0), Vector4(-0.125, 0.139, 0.119, 0)], 92.0, 268.0)
	R.cloth(b, back, [[0.0, q.silk], [1.0, q.silk]], 14, 3, null, 0.0)
	_sabai(b, q)
	# The broad collar: rings of gold about green and crimson, flames hanging from it.
	var g := Color(q.metal)
	var ring := R.cut(Vector3(0, 0, -0.01), [Vector4(0.112, 0.07, 0.067, 0), Vector4(0.1, 0.098, 0.09, 0), Vector4(0.084, 0.132, 0.116, 0), Vector4(0.062, 0.16, 0.138, 0)], -180.0, 180.0, 0, 0.0, func(d: float) -> float: return 0.022 * exp(-pow(d / 40.0, 2.0)) + 0.012 * exp(-pow((absf(d) - 180.0) / 50.0, 2.0)))
	R.cloth(b, ring, [[0.0, g], [0.16, g], [0.16, q.wine], [0.44, q.wine], [0.44, g], [0.52, g], [0.52, q.band], [0.9, q.band], [0.9, g], [1.0, g]], 30, 4, null, 0.0)
	for u: float in [0.47, 0.98]:
		R.border(b, ring, u - 0.035, u + 0.035, q.edge, 0.007, 30)
	for k in 10:
		var deg := (k - 4.5) * 36.0
		var s := R.seat(ring, deg, 0.71, 0.006)
		R.stone(b, s.origin, s.basis, Vector3(0.022, 0.026, 0.014), q.ruby if k % 2 == 0 else q.jade, q.metal, "oval", 6)
	for k in 13:
		var deg := (k - 6) * 27.7
		var s := R.seat(ring, deg, 0.99, 0.002)
		R.petal(b, s.origin, s.basis, 0.044 if absi(k - 6) > 1 else 0.052, 0.046, "flame", q.edge, [q.metal, q.metal], 0.004, 0.16, 0.0, 0.0, 3, 0.2)
	# The breast jewel on its two chains.
	var heart := Vector3(0, -0.05, 0.142)
	for s: float in [-1.0, 1.0]:
		K.piping(b, Tailor.curve([Vector3(s * 0.096, 0.03, 0.098), Vector3(s * 0.056, -0.024, 0.128), heart + Vector3(s * 0.012, 0.012, 0)], 3), 0.0052, q.edge)
	_jewel(b, q, heart, I, 0.036, q.ruby)
	R.drop(b, heart + Vector3(0, -0.04, 0.006), 0.034, q.jade, q.metal)


## The sabai: a broad scarf of gold silk in pleats, from the right hip over the left shoulder
## and round again behind, edged in green.
static func _sabai(b: Dictionary, q: Dictionary) -> void:
	var turn := Basis(Vector3.BACK, deg_to_rad(43.0))
	var lanes := []
	for x: float in [-1.0, -0.86]:
		lanes.append([x, q.metal, 0.004])
	for k in 7:
		lanes.append([lerpf(-0.86, 0.86, k / 6.0), q.gold, 0.0075 if k % 2 == 1 else 0.001])
	lanes.append_array([[0.86, q.metal, 0.004], [1.0, q.metal, 0.0]])
	var pts := []
	var cols := []
	var outs := []
	for i in 25:
		var a := TAU * i / 24.0
		var out := turn * Vector3(sin(a), 0, cos(a))
		var fat := 1.0 + 0.16 * maxf(0.0, -cos(a)) + 0.06 * maxf(0.0, sin(a))
		var line := []
		var tint := []
		var way := []
		for l in lanes:
			line.append(Vector3(0, 0.0, -0.005) + turn * Vector3(sin(a) * (0.142 * fat + float(l[2])), float(l[0]) * 0.06, cos(a) * (0.124 * fat + float(l[2]))))
			tint.append((l[1] as Color).darkened(0.2 if float(l[2]) == 0.001 else 0.0))
			way.append(out)
		pts.append(line)
		cols.append(tint)
		outs.append(way)
	R.weave(b, pts, cols, outs)


# --- The belt and what hangs from it -------------------------------------------------------

static func _belt(b: Dictionary, q: Dictionary) -> void:
	var skirt := M._skirt(0.185, Vector2(0.238, 0.226), 17.0, 10, 0.006, Callable(), 0.0)
	R.cloth(b, skirt, [[0.0, q.silk], [0.66, q.silk], [0.66, q.band], [0.9, q.band], [0.9, q.wine], [1.0, q.wine]], 32, 4, q.wine, 0.16)
	R.border(b, skirt, 0.955, 1.02, q.metal, 0.007, 32)
	R.border(b, skirt, 0.64, 0.68, q.edge, 0.005, 32)
	R.border(b, skirt, 0.885, 0.915, q.edge, 0.005, 32)
	# A row of flames stands on the border of the cloth.
	for k in 12:
		var s := R.seat(skirt, 30.0 + 300.0 * (k + 0.5) / 12.0, 0.655, 0.004)
		K.blade(b, s.origin, s.basis.y, s.basis.z, 0.05, 0.034, [q.metal, q.edge], null, {"shape": "flame", "rows": 3, "ridge": 0.2})
	R.band(b, Vector3(0, 0.142, -0.005), I, Vector2(0.13, 0.114), [[0.035, 0.0], [-0.04, 0.004]], [q.silk, q.silk], 16)
	# The pleated front, spread at its foot like a fan.
	var turn := Basis(Vector3.RIGHT, deg_to_rad(-15.0))
	var root := Vector3(0, 0.088, 0.122)
	var pts := []
	var cols := []
	for i in 7:
		var u := minf(i / 5.0, 1.0) if i < 6 else 1.0
		var trim := i >= 5
		var line := []
		var tint := []
		for j in 15:
			var x := j / 7.0 - 1.0
			var half := lerpf(0.034, 0.088, pow(u, 1.3))
			line.append(root + turn * Vector3(x * half, -0.262 * u + 0.014 * x * x * u - (0.012 if i == 6 else 0.0), (0.009 if j % 2 == 0 else -0.004) * (0.4 + 0.6 * u) - 0.03 * x * x * u))
			var tone: Color = q.metal if trim else (q.gold as Color).lerp(q.ivory, 0.35 if j % 2 == 0 else 0.0)
			tint.append(tone if j % 2 == 0 else tone.darkened(0.3))
		pts.append(line)
		cols.append(tint)
	R.weave(b, pts, cols, turn.z)
	# The tongue of emerald before it, flames of silk to either side curling at their tips.
	R.petal(b, root + Vector3(0, 0, 0.018), turn, 0.17, 0.078, "point", q.metal, [q.leaf, q.band], 0.02, 0.14, 0.0, 0.0, 5, 0.16, q.leaf)
	_jewel(b, q, root + turn * Vector3(0, -0.092, 0.034), turn, 0.019, q.ruby)
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var deg := s * [35.0, 62.0, 90.0][k] as float
			var out := R.turned(deg).z
			var way := R.turned(deg).x * s
			K.blade(b, Vector3(out.x * 0.15, 0.084, out.z * 0.134 - 0.005), Vector3(0, -1, 0) + out * 0.36, out + Vector3(0, 0.3, 0), [0.21, 0.2, 0.17][k], 0.086, [q.band, q.leaf] if k != 1 else [q.metal, q.edge], q.metal if k != 1 else q.edge, {"shape": "flame", "rows": 6, "ridge": 0.12, "edge": 0.007, "bend": out * 0.08 + way * 0.14 + Vector3(0, 0.1, 0)})
			var at := Vector3(out.x * 0.17, 0.045, out.z * 0.154 - 0.005)
			R.stone(b, at + out * 0.012, R.turned(deg, -18.0), Vector3(0.02, 0.026, 0.014), q.ruby if k != 1 else q.jade, q.edge, "oval", 7)
		# Chains of gold swung over the hips, a drop where they meet.
		for k in 2:
			var line := []
			for i in 7:
				var u := i / 6.0
				var a := deg_to_rad(s * lerpf(48.0 + 62.0 * k, 104.0 + 62.0 * k, u))
				line.append(Vector3(sin(a) * (0.166 + 0.012 * sin(PI * u)), 0.066 - 0.056 * sin(PI * u), cos(a) * (0.15 + 0.012 * sin(PI * u)) - 0.005))
			K.piping(b, line, 0.0055, q.edge)
	# The girdle, its stones and the great buckle.
	var top := Vector3(0, 0.094, -0.005)
	R.girdle(b, top, I, Vector2(0.142, 0.124), 0.052, q.metal, q.wine, 26, 0.012)
	for k in 12:
		if k != 0:
			var a := TAU * k / 12.0
			R.stone(b, top + Vector3(sin(a) * 0.152, 0, cos(a) * 0.134), R.turned(k * 30.0), Vector3(0.024, 0.022, 0.012), q.jade if k % 2 == 0 else q.ruby, q.edge, "oval", 6)
	var buckle := top + Vector3(0, 0, 0.142)
	for k in 8:
		R.leaf(b, buckle, R.spun(45.0 * k), 0.052 if k % 2 == 0 else 0.044, 0.036, "leaf", q.metal, [q.metal, q.edge], 0.0, 0.22, 0.0, 0.0, 2, 0.24)
	R.stone(b, buckle + Vector3(0, 0, 0.008), I, Vector3(0.044, 0.044, 0.024), q.ruby, q.edge, "oval", 10)


# --- Shoulders -----------------------------------------------------------------------------

static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var arm := Basis(Vector3.BACK, side * 0.5)
	var sleeve := R.cut(Vector3(side * 0.004, 0, 0), [Vector4(0.045, 0.034, 0.044, 0), Vector4(0.0, 0.06, 0.068, 0), Vector4(-0.09, 0.055, 0.06, 0), Vector4(-0.165, 0.053, 0.057, 0)], -180.0, 180.0, 0, 0.0, Callable(), arm)
	R.cloth(b, sleeve, [[0.0, q.silk], [0.86, q.silk], [0.86, q.band], [1.0, q.band]], 16, 3, q.wine, 0.0, 0.7)
	R.border(b, sleeve, 0.955, 1.02, q.metal, 0.006, 16)
	R.border(b, sleeve, 0.83, 0.87, q.metal, 0.005, 16)
	# The armlet, a flame standing on its outer side.
	var cuff := Vector3(side * 0.004, 0, 0) + arm * Vector3(0, -0.094, 0)
	R.girdle(b, cuff, arm, Vector2(0.057, 0.062), 0.026, q.metal, q.leaf, 16, 0.009)
	var out := arm * R.turned(side * 62.0)
	K.kanok(b, cuff + out * Vector3(0, 0.0, 0.07), out * Vector3(0, 1, 0.1), out.z, 0.07, 0.036, [q.metal, q.edge], null, 0.0, q.ruby)
	# The epaulette: a great flame rising off the shoulder over a fall of lesser ones.
	var at := Vector3(side * 0.012, 0.012, 0.0)
	for k in 6:
		var deg := side * 90.0 + (k - 2.5) * 38.0
		R.petal(b, at + R.turned(deg) * Vector3(0, 0.018, 0.05), R.turned(deg, -34.0), 0.115, 0.072, "flame", q.metal, [q.band, q.leaf] if k % 2 == 0 else [q.silk, q.wine], 0.026, 0.18, 0.0, 0.0, 4, 0.18)
	for row in [[Vector3(0.052, 0.036, -0.012), Vector3(0.94, 0.3, -0.1), 0.2, 0.105, 0.5], [Vector3(0.03, 0.058, -0.02), Vector3(0.7, 0.62, -0.12), 0.15, 0.08, 0.42]]:
		var root: Vector3 = row[0]
		var way: Vector3 = row[1]
		var bend := Vector3(-side * 0.08, float(row[4]), -0.04)
		K.flare(b, at + Vector3(root.x * side, root.y, root.z), Vector3(way.x * side, way.y, way.z), Vector3(-side * 0.42, 0.5, 0.9), row[2], row[3], [q.metal, q.metal], q.edge, q.jade if row[2] > 0.18 else q.ruby, bend, side, 2, 0.006)
	_jewel(b, q, at + Vector3(side * 0.05, 0.062, 0.046), Basis(Vector3.UP, side * 0.6) * Basis(Vector3.RIGHT, -0.7), 0.026, q.ruby)


# --- The chada -----------------------------------------------------------------------------

static func _helm(b: Dictionary, q: Dictionary) -> void:
	var t := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	R.girdle(b, HEAD, t, BROW, 0.042, q.metal, q.silk, 24, 0.011)
	for k in 9:
		var deg := (k - 4) * 34.0
		R.stone(b, HEAD + t * R.turned(deg) * Vector3(0, 0, BROW.y + 0.012), t * R.turned(deg), Vector3(0.022, 0.024, 0.014), q.ruby if k % 2 == 1 else q.jade, q.edge, "oval", 6)
	# The frame of flames over the brow, rising to its middle.
	for k in 9:
		var deg := (k - 4) * 21.0
		var far := absf(k - 4.0) / 4.0
		var lean := t * R.turned(deg, -6.0)
		R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.014, 0.196), lean, lerpf(0.165, 0.07, far), 0.074 if k == 4 else 0.062, "flame", q.edge, [q.metal, q.metal], 0.0, 0.24, 0.0, 0.0, 4, 0.2)
		R.stone(b, HEAD + t * R.turned(deg) * Vector3(0, 0.048, 0.2) + lean.z * 0.01, lean, Vector3(0.02, 0.034, 0.014) * (1.5 if k == 4 else 1.0), q.ruby if k % 2 == 0 else q.jade, null, "drop", 6)
	# The crown over the hair, three rings of lotus petals on it, each closer than the last.
	var cap := R.cut(HEAD, [Vector4(0.31, 0.03, 0.03, 0), Vector4(0.24, 0.058, 0.056, 0), Vector4(0.16, 0.106, 0.103, 0), Vector4(0.08, 0.17, 0.176, -0.008), Vector4(0.01, 0.198, 0.204, -0.008)], -180.0, 180.0, 0, 0.0, Callable(), t)
	R.cloth(b, cap, [[0.0, q.metal], [1.0, q.metal]], 18, 4, null, 0.0)
	for row in [[0.082, 0.168, 11, 0.092, 0.092, -17.0, 0.0], [0.152, 0.11, 9, 0.08, 0.076, -11.0, 20.0], [0.216, 0.068, 7, 0.066, 0.058, -6.0, 0.0]]:
		R.band(b, HEAD + t * Vector3(0, row[0], 0), t, Vector2(row[1], float(row[1]) * 0.97), [[0.012, 0.0], [0.0, 0.012], [-0.012, 0.004]], [q.metal, q.edge, q.metal], 16)
		for k in int(row[2]):
			var deg := 360.0 * k / int(row[2]) + float(row[6])
			R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, float(row[0]) + 0.004, float(row[1]) + 0.004), t * R.turned(deg, float(row[5])), row[3], row[4], "leaf", q.metal, [q.lotus, q.lotus, q.pale], -0.004, 0.24, 0.0, 0.0, 4, 0.11)
	# The spire: tier on tier, each smaller, drawn to a needle.
	var spire := [[0.33, 0.001, q.edge], [0.2, 0.01, q.metal]]
	var y := 0.19
	for k in 5:
		var w := 0.02 + 0.0095 * k
		spire.append_array([[y, w * 0.8, q.metal], [y - 0.013, w * 1.3, q.edge], [y - 0.026, w * 1.05, q.metal]])
		y -= 0.036
	spire.append([y, 0.062, q.metal])
	R.lathe(b, HEAD + t * Vector3(0, 0.29, 0), t, spire, 10)
	# Flame wings beside the ears, and the flowers over the right one.
	for s: float in [-1.0, 1.0]:
		K.flare(b, HEAD + Vector3(s * 0.2, -0.04, -0.006), Vector3(s * 0.42, 1.0, -0.22), Vector3(s * 0.45, 0.1, 1.0), 0.29, 0.105, [q.metal, q.metal], q.edge, q.ruby, Vector3(s * 0.24, 0.02, -0.1), s, 2, 0.006)
		R.stone(b, HEAD + Vector3(s * 0.214, -0.016, 0.026), R.turned(s * 50.0), Vector3(0.032, 0.038, 0.02), q.jade, q.edge, "oval", 8)
	R.drop(b, HEAD + Vector3(0.214, -0.05, 0.022), 0.05, q.ruby, q.metal)
	for k in 3:
		var at := HEAD + Vector3(-0.2 - 0.012 * (k % 2), 0.048 - 0.036 * k, 0.078 - 0.022 * k)
		B.blossom(b, at, R.turned(-48.0 - 12.0 * k, 6.0), 0.042 if k == 1 else 0.034, [q.lotus, q.pale] if k == 1 else [q.ivory, q.pale], q.flame, {"n": 5, "cup": 0.4, "small": k != 1})


# --- Feet ----------------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var c := Vector3(0, 0, -0.008)
	var leg := R.cut(c, [Vector4(0.014, 0.064, 0.066, 0), Vector4(-0.04, 0.059, 0.063, 0), Vector4(-0.098, 0.057, 0.063, 0.002)])
	R.cloth(b, leg, [[0.0, q.band], [0.42, q.band], [0.42, q.ivory], [1.0, q.ivory]], 14, 3, null, 0.0)
	R.band(b, c + Vector3(0, 0.01, 0), I, Vector2(0.065, 0.067), [[0.012, 0.0], [0.0, 0.009], [-0.012, 0.0]], [q.metal, q.edge, q.metal], 16)
	R.petals(b, c + Vector3(0, 0.002, 0), Vector2(0.063, 0.066), 6, -180.0, 180.0, 10.0, 0.058, 0.066, "flame", q.metal, [q.silk, q.wine], 0.006, 0.16, 0.0, 3, 0.18)
	R.girdle(b, c + Vector3(0, -0.086, 0.002), I, Vector2(0.059, 0.065), 0.024, q.metal, q.leaf, 16, 0.009)
	_jewel(b, q, c + Vector3(0, -0.086, 0.074), I, 0.017, q.ruby)


static func _shoe(b: Dictionary, q: Dictionary, side: float) -> void:
	F.shoe(b, side, q.silk, q.leaf, q.metal, {"toe": 0.012, "sole": Color("6a3a12")})
	# The toe turned up in a curl of gold.
	var toe := Vector3(side * 0.007, -0.066, 0.112)
	K.tube(b, Tailor.curve([toe, toe + Vector3(0, 0.012, 0.046), toe + Vector3(0, 0.052, 0.074), toe + Vector3(0, 0.096, 0.062), toe + Vector3(0, 0.1, 0.034)], 2), K.taper(9, 0.034, 0.75, 0.005), [q.metal, q.edge], 6)


# --- The krathong --------------------------------------------------------------------------

## The krathong opened like a mandala behind the shoulders: folded banana leaf outside, two
## rings of lotus within, a wreath of gold at its heart, candles standing among the leaf tips.
static func _krathong(b: Dictionary, q: Dictionary) -> void:
	var turn := Basis(Vector3.RIGHT, deg_to_rad(-13.0))
	var hub := Vector3(0, 0.075, -0.22)
	for row in [[13, 122.0, 0.17, 0.33, 0.112, 0.0, "spear", [q.green, q.green, q.fresh], 0.06], [12, 114.0, 0.15, 0.26, 0.116, 0.022, "", [q.lotus, q.lotus, q.pale], 0.16], [11, 108.0, 0.13, 0.17, 0.096, 0.042, "", [q.lotus, q.pale, q.pale], 0.24]]:
		var n: int = row[0]
		for k in n:
			var deg := lerpf(-float(row[1]), float(row[1]), k / (n - 1.0))
			var way := turn * R.spun(deg)
			var long := float(row[3]) * (1.0 + 0.1 * cos(deg_to_rad(deg)))
			if n != 13:
				C.petal(b, hub + way * Vector3(0, row[2], row[5]), way, long, row[4], "lotus", row[7], q.metal, {"rows": 4, "lean": float(row[8]) * long, "bulge": 0.2, "edge": 0.0075})
				continue
			K.blade(b, hub + way * Vector3(0, row[2], row[5]), way.y, turn.z, long, row[4], row[7], q.metal, {"shape": row[6], "rows": 4, "bend": turn.z * float(row[8]), "ridge": 0.2, "edge": 0.0065})
			if k % 2 == 1:
				_candle(b, q, hub + way * Vector3(0, float(row[2]) + long - 0.004, 0) + turn.z * 0.06 * long, 1.12)
	# Behind: flames of gold between the leaves, and a lotus open round its light.
	for k in 12:
		var way := turn * R.spun(-111.8 + 20.33 * k)
		K.blade(b, hub + way * Vector3(0, 0.15, -0.014), way.y, -turn.z, 0.2, 0.05, [q.metal, q.edge], null, {"shape": "flame", "rows": 4, "bend": turn.z * 0.05, "ridge": 0.3})
	var back := turn * Basis(Vector3.UP, PI)
	for ring in [[12, 0.055, 0.175, 0.1, 0.026, [q.lotus, q.lotus, q.pale], 0.24, 15.0], [8, 0.02, 0.11, 0.084, 0.046, [q.lotus, q.pale], 0.4, 0.0]]:
		for k in int(ring[0]):
			var way := back * R.spun(360.0 * k / int(ring[0]) + float(ring[7]))
			C.petal(b, hub + way * Vector3(0, ring[1], ring[4]), way, ring[2], ring[3], "lotus", ring[5], q.metal, {"rows": 4, "lean": float(ring[6]) * float(ring[2]), "bulge": 0.2, "edge": 0.0065})
	R.stone(b, hub - turn.z * 0.066, back, Vector3(0.062, 0.062, 0.034), q.flame, q.edge, "oval", 9)


## A little candle in a cup of gold, its flame upright whatever it stands on.
static func _candle(b: Dictionary, q: Dictionary, at: Vector3, s: float) -> void:
	R.lathe(b, at, Basis.from_scale(Vector3.ONE * s), [[0.052, 0.0, q.ivory], [0.05, 0.0095, q.ivory], [0.008, 0.0095, q.ivory], [0.008, 0.024, q.edge], [-0.006, 0.017, q.metal], [-0.018, 0.004, q.metal]], 6)
	for k in 2:
		var face := R.turned(90.0 * k)
		K.blade(b, at + Vector3(0, 0.044 * s, 0), Vector3.UP, face.z, 0.066 * s, 0.036 * s, [q.heart, q.flame, q.flame], null, {"shape": "flame", "rows": 4, "ridge": 0.3})
