extends RefCounted
## ชุดจิ้งจอกเก้าหาง: the fox spirit of the shrine. A white robe over vermilion pleats, its
## panels dipped in the blue of fox-fire; a shrine's twisted rope for a belt with paper
## streamers and bells; wide sleeves laced with red cord; a narrow collar of fur. Great fox
## ears stand out of the hair, a fox's mask is tied at the side of the head. The nine tails
## sway (CostumeArt); without wings an arc of fox-fires floats round them.
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const Shoes := preload("res://characters/regalia/fort_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const Gown := preload("res://characters/regalia/parasol_regalia.gd")

const PALETTE := {"metal": Color("f2b440"), "edge": Color("ffe49a"), "cloth": Color("fffaf0"), "gem": Color("38c4ff"), "dark": Color("7a1414"), "light": Color("8fe0ff"),
	"red": Color("e23a22"), "fur": Color("fff6ea"), "fox": Color("f58a3c"), "ember": Color("c9481c"), "sky": Color("a8e6ff"), "tip": Color("4a2620")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "kitsune"
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var q := p.duplicate()
	q.white = F.satin(p.cloth)
	q.silk = F.brocade(p.cloth)
	q.scarlet = F.satin(p.red)
	q.hakama = F.brocade(p.red)
	q.deep = F.satin(p.dark)
	q.sky = F.satin(p.sky)
	q.azure = F.satin(Color("3fb2f2"))
	for key in ["fur", "fox", "ember", "tip"]:
		q[key] = F.feather(p[key])
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _arm(b, q, side)
		"helm": _head(b, q)
		"boots": _boots(b, q)
		"shoe": Shoes.shoe(b, side, q.scarlet, q.scarlet, q.metal, {"sole": Color("3a1a14")})
		"back": _back(b, q)


## A twisted rope along [param path] (round the axis when [param closed]): two strands.
static func _rope(b: Dictionary, path: Array, r: float, one: Color, two: Color, twist := 0.9, sides := 8) -> void:
	var n := path.size() - 1
	var up := Vector3.UP
	var pts := []
	var cols := []
	var outs := []
	for i in n + 1:
		var along: Vector3 = ((path[mini(i + 1, n)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
		var x := along.cross(up).normalized()
		var y := x.cross(along).normalized()
		var line := []
		var tint := []
		var out := []
		for k in sides + 1:
			var a := TAU * k / sides
			var turn := a - i * twist
			var d := x * cos(a) + y * sin(a)
			line.append((path[i] as Vector3) + d * r * (0.74 + 0.32 * absf(sin(turn))))
			tint.append((one if sin(turn) > 0.0 else two).darkened(0.24 * (1.0 - absf(sin(turn)))))
			out.append(d)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	C.sheet(b, pts, cols, outs)


## A shrine bell: a gold ball slit below, on a loop.
static func _bell(b: Dictionary, at: Vector3, r: float, q: Dictionary) -> void:
	C.ball(b, at, r, q.metal, 9)
	C.circlet(b, at, I, Vector2(r * 0.96, r * 0.96), r * 0.14, q.metal, null, 10)
	C.strip(b, [at + Vector3(0, -r * 0.28, r * 0.98), at + Vector3(0, -r * 0.62, r * 0.84), at + Vector3(0, -r * 0.95, r * 0.4)], Vector3(0, -0.6, 1), r * 0.26, [q.dark, q.dark])


## A folded paper streamer: one strip going left and right as it falls, [param n] folds.
static func _paper(b: Dictionary, at: Vector3, basis: Basis, s: float, n: int) -> void:
	for k in n:
		var hand := 1.0 if k % 2 == 0 else -1.0
		var tone := Color("fffdf8") if k % 2 == 0 else Color("e6dcd2")
		var pts := []
		for i in 2:
			var x := s * 0.42 * hand * (2.0 * i - 1.0)
			var y := -s * (0.72 * (k + i) + 0.1 * k)
			pts.append([at + basis * Vector3(x - s * 0.42, y, s * 0.12 * i), at + basis * Vector3(x + s * 0.42, y, s * 0.12 * i)])
		C.sheet(b, pts, [[tone, tone], [tone, tone]], basis.z)


## A tongue of fox-fire, the same on both faces: blue outside, white at its heart.
static func _fire(b: Dictionary, at: Vector3, basis: Basis, h: float, sway: float) -> void:
	for face: float in [1.0, -1.0]:
		var turn := basis if face > 0.0 else basis * Basis(Vector3.UP, PI)
		C.petal(b, at, turn, h, h * 0.52, "leaf", [Color("2f9cf4"), Color("2f9cf4"), Color("7fdcff")], null, {"rows": 6, "bulge": 0.16, "sway": sway * face, "glow": true})
		C.petal(b, at + turn * Vector3(0, h * 0.06, h * 0.07), turn, h * 0.62, h * 0.28, "leaf", [Color("eafcff"), Color("eafcff"), Color("7fdcff")], null, {"rows": 4, "bulge": 0.16, "sway": sway * 0.4 * face, "glow": true})


# --- The robe ---------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	Gown._nape(b, q.white)
	Gown._bodice(b, [q.white, q.silk, q.white])
	Gown._wrap(b, [[[q.white, q.white], null], [[q.scarlet, q.scarlet], q.metal], [[q.white, q.white], q.metal]], 0.034, 0.024)
	# The open over-robe on the shoulders, laced along its edge with red cord.
	C.robe(b, Vector3(0, 0, -0.008), I, [Vector4(0.09, 0.098, 0.094, 0), Vector4(0.056, 0.145, 0.13, 0), Vector4(-0.016, 0.166, 0.148, 0), Vector4(-0.06, 0.162, 0.146, 0)], [q.white, q.silk, q.silk], {"from": 56.0, "to": 304.0, "n": 26, "steps": 4, "trim": q.metal, "band": 0.008, "line": [q.scarlet, 0.012], "cut": "back", "drop": 0.03})
	# Fur round the neck: two close rows, longer behind, dipping to the bell.
	H.ruff(b, Vector3(0, 0.066, -0.006), Vector2(0.092, 0.084), 17, [0.05, 0.062], 0.05, q.fur, F.feather(Color("ffffff")), 38.0, 1.45, 0.0, -166.0, 166.0, false, 8.0, 0.012)
	H.ruff(b, Vector3(0, 0.084, -0.006), Vector2(0.082, 0.076), 15, [0.036, 0.05], 0.046, F.feather(Color("f6dcc4")), q.fur, 74.0, 1.3, 0.5, -158.0, 158.0, false, 12.0, 0.014)
	# A red cord with the bell and two curved jewels.
	_rope(b, Tailor.curve([Vector3(-0.082, 0.05, 0.086), Vector3(-0.044, 0.014, 0.126), Vector3(0, -0.004, 0.137), Vector3(0.044, 0.014, 0.126), Vector3(0.082, 0.05, 0.086)], 5), 0.0085, q.scarlet, (q.scarlet as Color).darkened(0.25), 0.9, 6)
	_bell(b, Vector3(0, -0.026, 0.146), 0.023, q)
	for s: float in [-1.0, 1.0]:
		C.gem(b, Vector3(s * 0.04, -0.006, 0.136), Basis(Vector3.UP, s * 0.3) * Basis(Vector3.BACK, s * 0.3), Vector3(0.018, 0.028, 0.013), q.gem, q.metal, "drop", 6)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	# The pleated hakama, parted at the knees.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.118, 0.106, -0.016), Vector4(0.02, 0.15, 0.14, -0.018), Vector4(-0.215, 0.222, 0.216, -0.018)], [q.scarlet, q.hakama, q.hakama], {"from": 15.0, "to": 345.0, "n": 48, "steps": 3, "folds": 16.0, "deep": 0.05, "gather": 0.35, "trim": q.metal, "band": 0.009, "side": 0.008, "line": [q.white, 0.01]})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.116, 0.104, -0.016), Vector4(-0.1, 0.17, 0.166, -0.018)], [q.deep, q.deep], {"from": -26.0, "to": 26.0, "n": 8, "steps": 2, "trim": q.metal, "band": 0.007})
	# White panels over it: beside the thighs and behind, their ends turning to fire.
	for k in 4:
		var deg: float = [62.0, 118.0, 242.0, 298.0][k]
		var a := deg_to_rad(deg)
		var turn := C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.36))
		var foot := Vector3(sin(a) * 0.134, 0.075, cos(a) * 0.124 - 0.018)
		C.petal(b, foot, turn, 0.27, 0.15, "leaf", [q.white, q.silk, q.silk, q.sky, q.azure], q.metal, {"rows": 8, "edge": 0.009, "bulge": 0.1})
	C.petal(b, Vector3(0, 0.078, 0.11), C.down(Basis(Vector3.RIGHT, -0.24)), 0.245, 0.112, "leaf", [q.white, q.silk, q.silk, q.sky, q.azure], q.metal, {"rows": 8, "edge": 0.009, "bulge": 0.1})
	C.gem(b, Vector3(0, -0.09, 0.168), Basis(Vector3.RIGHT, -0.24), Vector3(0.02, 0.034, 0.012), q.gem, q.metal, "drop", 6)
	# The sash, then the shrine's rope with its papers and bells.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.146, 0.13, 0.13, -0.014), Vector4(0.1, 0.139, 0.138, -0.016), Vector4(0.056, 0.142, 0.138, -0.018)], [q.scarlet, q.hakama, q.scarlet], {"n": 24, "steps": 2, "trim": q.metal, "band": 0.008})
	var ring := []
	for k in 41:
		var a := TAU * k / 40.0
		ring.append(Vector3(sin(a) * 0.158, 0.088 - 0.012 * cos(a), cos(a) * 0.156 - 0.016))
	_rope(b, ring, 0.024, Color("fff3d8"), Color("e8cf9c"), 0.72)
	for s: float in [-1.0, 1.0]:
		_paper(b, Vector3(s * 0.083, 0.062, 0.142), Basis(Vector3.UP, s * 0.5) * Basis(Vector3.RIGHT, -0.24), 0.046, 5)
		_bell(b, Vector3(s * 0.046, 0.058, 0.17), 0.019, q)
		C.tassel(b, Vector3(s * 0.118, 0.066, 0.115), Basis(Vector3.BACK, s * 0.14), 0.11, q.scarlet, q.metal)
	C.brooch(b, Vector3(0, 0.082, 0.168), I, 0.038, q.metal, q.gem, 8, q.scarlet)
	# Behind: the rope's knot and its two ends.
	for s: float in [-1.0, 1.0]:
		_rope(b, Tailor.curve([Vector3(0, 0.1, -0.19), Vector3(s * 0.05, 0.13, -0.2), Vector3(s * 0.086, 0.1, -0.196), Vector3(s * 0.05, 0.074, -0.196), Vector3(0, 0.1, -0.2)], 4), 0.015, Color("fff3d8"), Color("e8cf9c"), 0.72, 6)


# --- The sleeves ------------------------------------------------------------------------

static func _arm(b: Dictionary, q: Dictionary, side: float) -> void:
	Gown._swing(b, side, 0.112, 0.156, 0.08, [q.scarlet, q.scarlet], q.metal, q.deep, {"n": 16, "steps": 3})
	Gown._swing(b, side, 0.11, 0.128, 0.1, [q.white, q.silk, q.silk, q.sky], q.metal, q.scarlet, {"line": [q.azure, 0.014]})
	# The shoulder: a scarlet plate cut like a flame over a fringe of fur.
	var at := Vector3(side * 0.012, 0.0, -0.016)
	var turn := Basis(Vector3.BACK, -side * 0.3) * Basis(Vector3.UP, side * PI * 0.5)
	for k in 7:
		var yaw := (k - 3) * 30.0
		var out := Basis(Vector3.UP, side * PI * 0.5 + deg_to_rad(yaw))
		H.tuft(b, at + out * Vector3(0, 0.03, 0.078) + Vector3(side * 0.012, 0, 0), out * Vector3(0, -0.8, 0.62), out * Vector3(0, 0.62, 0.8), 0.074, 0.062, F.feather(Color("f6dcc4")), q.fur, 0.1 * (1.0 if k % 2 == 0 else -1.0), -0.1)
	C.cap(b, at, turn, Vector3(0.106, 0.104, 0.104), 104.0, 88.0, 14.0, [q.scarlet, q.hakama, q.scarlet], q.metal, 26.0, {"rows": 3, "n": 12, "band": 0.12})
	# Three flames of gold stand on it, the middle one the tallest, round a blue fire.
	for k in 3:
		var lean := Basis(Vector3.UP, side * 0.3) * Basis(Vector3.BACK, -side * (0.28 + 0.44 * k))
		C.petal(b, at + Vector3(side * (0.03 + 0.024 * k), 0.092 - 0.012 * k, 0.0), lean, [0.12, 0.145, 0.1][k], 0.056, "leaf", [q.scarlet, q.fox, q.metal], q.metal, {"both": true, "back": q.metal, "rows": 5, "edge": 0.006, "sway": side * 0.034, "bulge": 0.2})
	var face := Gown._out(side, 0.8, 0.45)
	C.brooch(b, at + Vector3(side * 0.07, 0.074, 0.044), face, 0.034, q.metal, q.gem, 8, q.scarlet)
	_bell(b, at + Vector3(side * 0.104, 0.012, 0.066), 0.018, q)
	C.tassel(b, at + Vector3(side * 0.104, -0.004, 0.066), Basis(Vector3.BACK, side * 0.2), 0.08, q.scarlet, q.metal)


# --- The head ---------------------------------------------------------------------------

## A fox's ear: a shell of fur, open in front, pale inside with long down at its root.
static func _ear(b: Dictionary, q: Dictionary, s: float) -> void:
	var at := Vector3(s * 0.112, 0.272, -0.012)
	var turn := Basis(Vector3.UP, s * 0.34) * Basis(Vector3.BACK, -s * 0.3) * Basis(Vector3.RIGHT, -0.08)
	var tall := 0.285
	var wide := 0.098
	var rows := 9
	var shell := func(u: float, x: float, deep: float) -> Vector3:
		var half := wide * (1.0 - pow(u, 1.9)) * (0.86 + 0.22 * sin(PI * minf(u * 1.5, 1.0)))
		var arc := x * 1.25
		var back := deep * half * (cos(arc) - cos(1.25))
		return at + turn * Vector3(sin(arc) / sin(1.25) * half + s * 0.03 * u * u, tall * u, -back - 0.05 * u * u + 0.02)
	for face in 2:
		var pts := []
		var cols := []
		var outs := []
		for i in rows + 1:
			var u := float(i) / rows
			var line := []
			var tint := []
			var out := []
			for k in 9:
				var x := (k - 4) / 4.0
				var here: Vector3 = shell.call(u * (1.0 if face == 0 else 0.86), x * (1.0 if face == 0 else 0.7), 1.15 if face == 0 else 0.8)
				line.append(here + (Vector3.ZERO if face == 0 else turn * Vector3(0, 0.004, 0.008)))
				if face == 0:
					var c: Color = (q.ember as Color).lerp(q.fox, smoothstep(0.0, 0.5, u)).lerp(q.tip, smoothstep(0.7, 0.86, u))
					tint.append(c.lerp(q.fur, 0.75 * smoothstep(0.86, 1.0, absf(x)) * (1.0 - smoothstep(0.62, 0.8, u))))
				else:
					tint.append(F.feather(Color("ffd6c4")).lerp(F.feather(Color("f4a58e")), smoothstep(0.35, 0.0, absf(x))).lerp(q.fur, smoothstep(0.6, 1.0, absf(x))).lerp(q.fox, smoothstep(0.75, 1.0, u)))
				out.append(turn * (Vector3(x, 0.1, -1.0) if face == 0 else Vector3(-x * 0.6, 0.1, 1.0)))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		C.sheet(b, pts, cols, outs)
	# The down that fills it, longest on its inner side.
	for k in 4:
		var x: float = [-0.55, 0.55, -0.2, 0.2][k]
		var root: Vector3 = shell.call(0.05, x, 0.5) + turn * Vector3(0, -0.012, 0.012)
		H.tuft(b, root, turn * Vector3(-x * 0.36, 1.0, 0.12), turn * Vector3(0, -0.1, 1), [0.1, 0.1, 0.13, 0.12][k], 0.046, q.fur, F.feather(Color("ffffff")), -0.1 * x, 0.06)


static func _head(b: Dictionary, q: Dictionary) -> void:
	var lean := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var brow := Vector3(0, 0.212, 0.004)
	for s: float in [-1.0, 1.0]:
		_ear(b, q, s)
		# Gold rings and a drop of fire in either ear.
		C.hoop(b, Vector3(s * 0.196, 0.35, 0.012), Basis(Vector3.UP, s * 0.9), 0.02, 0.0045, q.metal, 0.0, 360.0, 12)
		C.gem(b, Vector3(s * 0.2, 0.32, 0.02), Basis(Vector3.UP, s * 0.5), Vector3(0.016, 0.028, 0.012), q.gem, q.metal, "drop", 6)
	# A twisted cord of red and gold round the brow, a flame of blue stone in the middle.
	var ring := []
	for k in 21:
		var a := deg_to_rad((k - 10) * 9.4)
		ring.append(brow + lean * Vector3(sin(a) * 0.176, 0.036 * pow(sin(a), 2.0) - 0.006, cos(a) * 0.186))
	_rope(b, ring, 0.0125, q.scarlet, q.metal, 0.8, 6)
	# It ends in a bell on the right; on the left the mask hides the knot.
	_bell(b, (ring[0] as Vector3) + Vector3(-0.006, -0.004, 0), 0.022, q)
	C.tassel(b, (ring[0] as Vector3) + Vector3(-0.01, -0.022, 0), Basis(Vector3.BACK, -0.08), 0.085, q.scarlet, q.metal)
	var front := brow + lean * Vector3(0, 0.03, 0.2)
	for k in 5:
		var d := k - 2.0
		C.petal(b, front + lean * Vector3(d * 0.012, -0.012, -0.008 * absf(d)), lean * Basis(Vector3.BACK, -d * 0.52), 0.115 - 0.022 * absf(d), 0.036, "leaf", [q.metal, q.edge], null, {"both": true, "back": q.metal, "rows": 4, "bulge": 0.24, "sway": d * 0.006})
	C.gem(b, front + lean * Vector3(0, 0.012, 0.008), lean, Vector3(0.034, 0.05, 0.022), q.gem, q.metal, "drop")
	# The mask, tied over the left temple and tilted back, its cords hanging behind the ear.
	var turn := Basis(Vector3.UP, 0.86) * Basis(Vector3.RIGHT, -0.28) * Basis(Vector3.BACK, -0.26)
	var at := Vector3(0.2, 0.224, 0.118)
	R.mask(b, at, turn, 0.112, Color("fffaf2"), Color("d8301e"), q.metal, F.gem(Color("38c4ff")), true)
	for k in 2:
		C.tassel(b, Vector3(0.226, 0.16 - 0.006 * k, 0.012 - 0.03 * k), Basis(Vector3.BACK, 0.06), 0.11, q.scarlet, q.metal)
	C.ball(b, Vector3(0.224, 0.166, 0.0), 0.014, q.metal, 7)


# --- The feet ---------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var mid := Vector3(0, -0.02, -0.008)
	C.robe(b, mid, I, [Vector4(0.044, 0.052, 0.058, 0), Vector4(-0.02, 0.058, 0.064, 0), Vector4(-0.085, 0.052, 0.058, 0)], [q.white, q.white, q.white], {"n": 14, "steps": 2})
	for k in 2:
		for s: float in [-1.0, 1.0]:
			var y := -0.014 - 0.034 * k
			C.strip(b, Tailor.curve([mid + Vector3(-s * 0.057, y + 0.016, 0.022), mid + Vector3(0, y, 0.071), mid + Vector3(s * 0.057, y - 0.016, 0.022)], 3), [Vector3(-s, 0, 0.5), Vector3(0, 0, 1), Vector3(s, 0, 0.5)], 0.012, [q.scarlet, q.scarlet], {"bulge": 0.4})
	H.ruff(b, mid + Vector3(0, 0.044, 0), Vector2(0.056, 0.062), 10, [0.042, 0.042], 0.044, F.feather(Color("f6dcc4")), q.fur, 26.0)
	C.gem(b, mid + Vector3(0, 0.018, 0.082), I, Vector3(0.018, 0.024, 0.012), q.gem, q.metal, "drop", 6)


# --- The back ---------------------------------------------------------------------------

## Six fires in an arc, each in the gap between two tails' tips.
static func _back(b: Dictionary, _q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var a := s * deg_to_rad([41.0, 69.0, 96.0][k] as float)
			var r: float = [0.84, 0.78, 0.7][k]
			_fire(b, Vector3(sin(a) * r, -0.18 + cos(a) * r, -0.32), Basis(Vector3.BACK, -a * 0.3), 0.15 - 0.012 * k, 0.024 * s)
