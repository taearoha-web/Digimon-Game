extends RefCounted
## The bard's lute, its rosette where WeaponKit.LUTE_ROSETTE puts it (the strumming hand
## and every note start there). A road lute of striped wood; the court's waisted vihuela;
## the cittern with its scrolled shoulders; then the stars' own instruments: the rose lute
## in leaf, the winter one framed in crystal, the flamenco heart in flame, the lyre-lute of
## the night; the aurora's fan; a naga round the bowl with the pearl in its jaws; cloud and
## crystal pipes; the swan of mother-of-pearl; and the Gandharva's lotus lute.
## Its hand closes on the neck between y 0.0 and 0.28: nothing stands out there.
const Dress := preload("res://characters/regalia/bard_regalia.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY
const FACE := 0.02
const ROSE := Vector3(0, -0.3, 0.03)
const HEART := Vector2(0, -0.34)

## The bodies' outlines, their right halves from the neck down.
const PEAR := [Vector2(0, -0.1), Vector2(0.045, -0.12), Vector2(0.106, -0.171), Vector2(0.172, -0.244), Vector2(0.2, -0.33), Vector2(0.186, -0.42), Vector2(0.142, -0.492), Vector2(0.076, -0.54), Vector2(0, -0.556)]
const WAIST := [Vector2(0, -0.1), Vector2(0.06, -0.106), Vector2(0.128, -0.134), Vector2(0.156, -0.196), Vector2(0.142, -0.262), Vector2(0.152, -0.33), Vector2(0.2, -0.4), Vector2(0.202, -0.476), Vector2(0.15, -0.542), Vector2(0.07, -0.566), Vector2(0, -0.57)]
const CITTERN := [Vector2(0, -0.1), Vector2(0.058, -0.118), Vector2(0.112, -0.13), Vector2(0.176, -0.112), Vector2(0.158, -0.186), Vector2(0.2, -0.27), Vector2(0.212, -0.37), Vector2(0.178, -0.468), Vector2(0.1, -0.545), Vector2(0, -0.572)]
const HEARTED := [Vector2(0, -0.13), Vector2(0.05, -0.102), Vector2(0.13, -0.106), Vector2(0.204, -0.162), Vector2(0.226, -0.258), Vector2(0.2, -0.366), Vector2(0.134, -0.468), Vector2(0.06, -0.546), Vector2(0, -0.592)]
const CLOUDED := [Vector2(0, -0.1), Vector2(0.07, -0.112), Vector2(0.124, -0.156), Vector2(0.122, -0.2), Vector2(0.182, -0.216), Vector2(0.212, -0.282), Vector2(0.184, -0.342), Vector2(0.222, -0.39), Vector2(0.212, -0.47), Vector2(0.15, -0.5), Vector2(0.118, -0.552), Vector2(0.05, -0.57), Vector2(0, -0.55)]
const LOTUS := [Vector2(0, -0.1), Vector2(0.05, -0.118), Vector2(0.11, -0.166), Vector2(0.182, -0.246), Vector2(0.214, -0.336), Vector2(0.194, -0.43), Vector2(0.128, -0.516), Vector2(0.05, -0.576), Vector2(0, -0.622)]


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Dress.dress(p, rank)
	var t: int = q.t
	var dragon := rank == Regalia.DRAGON
	if dragon:
		q.metal = F.metal(Color("eeb03a"))
		q.pale = F.metal(Color("ffe9b0"))
		q.gem = F.gem(Color("ff8ad8"))
		q.gem2 = F.gem(Color("6affe0"))
		q.light = Color("ffd0f0")
	var shape: Array = PEAR if t < 4 else (WAIST if t < 7 else CITTERN)
	if t >= 10:
		shape = [PEAR, PEAR, HEARTED, CITTERN, PEAR, PEAR, CLOUDED, PEAR, LOTUS][t - 10]
	var line := C.K.outline(shape, 2 if t >= 4 else 1)
	# Wood below, lacquer and pearl for the stage.
	var wood: Color = [Color("8a5228"), Color("9a5c2c"), Color("a4622e"), Color("7c3f22")][mini(t, 3)]
	var stripe: Color = [Color("c08a4c"), Color("d09a54"), Color("e0ae66"), Color("e8bc74")][mini(t, 3)]
	var board: Color = [Color("e0b070"), Color("e6ba78"), Color("ecc686"), Color("f2d298")][mini(t, 3)]
	var inlay: Color = q.second
	if t >= 4:
		wood = q.rich
		stripe = q.metal if t >= 10 else q.second
		board = Color("f4d9a0") if t < 7 else Color("f8e6c4")
		inlay = q.coat if t != 9 else q.second
	if t >= 10:
		board = [F.satin(Color("fff0cc")), F.pearl(Color("dff0ff")), F.satin(Color("ffd9a0")), F.satin(Color("2a1058")), board, F.pearl(Color("eae0ff")), F.pearl(Color("f4f8ff")), F.pearl(Color("fffaf2")), F.pearl(Color("fff0f6"))][t - 10]
		inlay = [q.second, q.coat, q.second, q.second, inlay, q.lining, q.coat, q.lining, F.satin(q.lining)][t - 10]
	if dragon:
		wood = F.brocade(Color("7a1244"))
		board = F.satin(Color("fff0d8"))
		inlay = F.satin(Color("8a1650"))
	_behind(b, q, line, dragon)
	_bowl(b, line, wood, stripe, t)
	_board(b, q, line, board, inlay)
	_neck(b, q, wood)
	_rose(b, q, dragon)
	_strings(b, q)
	_finery(b, q, dragon)


## The round back of ribs, striped.
static func _bowl(b: Dictionary, line: Array, wood: Color, stripe: Color, t: int) -> void:
	var n := line.size()
	var pts := []
	var cols := []
	var outs := []
	for i in 4:
		var u := deg_to_rad([0.0, 28.0, 58.0, 90.0][i])
		var row: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for j in n + 1:
			var d: Vector2 = (line[j % n] as Vector2) - HEART
			var o := HEART + d * maxf(cos(u), 0.02)
			row.append(Vector3(o.x, o.y, FACE - 0.008 - sin(u) * 0.15))
			tint.append((wood if (j / (2 if n > 20 else 1)) % 2 == 0 or t >= 4 and i > 1 else stripe).darkened(0.06 * i))
			out.append(Vector3(d.x, d.y, 0).normalized() * cos(u) + Vector3(0, 0, -sin(u) - 0.05))
		pts.append(row)
		cols.append(tint)
		outs.append(out)
	C.sheet(b, pts, cols, outs)


## The soundboard: a bevelled rim of metal, a band of inlay with its fine line, the wood.
static func _board(b: Dictionary, q: Dictionary, line: Array, board: Color, inlay: Color) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var pale: Color = q.pale if t >= 4 else metal
	var out := 1.03 + 0.004 * mini(t, 12)
	var layers := [[out - 0.01, FACE - 0.02, metal.darkened(0.14)], [out + 0.01, FACE - 0.002, metal], [out - 0.02, FACE + 0.014, metal.lightened(0.14)], [0.96, FACE + 0.008, metal]]
	if t >= 2:
		layers.append_array([[0.96, FACE + 0.007, inlay], [0.86, FACE + 0.007, inlay], [0.86, FACE + 0.01, pale], [0.835, FACE + 0.01, pale]])
	var edge := 0.835 if t >= 2 else 0.96
	layers.append_array([[edge, FACE + 0.008, board.darkened(0.16)], [edge * 0.72, FACE + 0.009, board], [0.0, FACE + 0.01, board.lightened(0.08)]])
	C.K.board(b, Vector3.ZERO, I, line, layers, HEART)


## Neck (bare where the hand closes), frets, the bent head and its pegs.
static func _neck(b: Dictionary, q: Dictionary, wood: Color) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var dark := wood.darkened(0.3) if t < 4 else (q.coat as Color).darkened(0.35)
	if t in [9, 17]:
		dark = Color("7a3a2a")
	C.turn(b, Vector3(0, 0, -0.004), Basis.from_scale(Vector3(1, 1, 0.82)), [Vector2(0.027, 0.33), Vector2(0.024, 0.1), Vector2(0.028, -0.13)], [dark.lightened(0.1), dark], 8)
	C.tablet(b, Vector3(0, 0.1, 0.0155), I, 0.05, 0.46, 0.006, [[0.0, -0.004, Color("2c1e2a")], [0.003, 0.005, Color("3a2a34")]])
	for y in [0.1, 0.16, 0.22, 0.28, -0.03, -0.09]:
		StarGearArt._part(b, MeshKit.box(), metal, Vector3(0, y, 0.0215), Vector3(0.048, 0.006, 0.003))
	# The pegbox: bent back, its cheeks curling to a scroll.
	var path := Tailor.curve([Vector3(0, 0.32, -0.004), Vector3(0, 0.38, -0.024), Vector3(0, 0.45, -0.07), Vector3(0, 0.5, -0.062), Vector3(0, 0.492, -0.022), Vector3(0, 0.466, -0.03)], 2)
	var radii := []
	for i in path.size():
		radii.append(0.034 * (1.0 - 0.56 * float(i) / (path.size() - 1)))
	Tailor.horn(b, path, radii, [dark, dark.lightened(0.08), metal, metal] if t >= 2 else [dark, dark], false, 6)
	C.circlet(b, Vector3(0, 0.325, -0.006), I, Vector2(0.027, 0.024), 0.012 + 0.0004 * t, metal, null, 10)
	for k in 3:
		for s: float in [-1.0, 1.0]:
			var peg := Vector3(s * 0.03, 0.356 + k * 0.03, -0.018 - k * 0.018)
			C.turn(b, peg, Basis(Vector3.BACK, -s * PI * 0.5), [Vector2(0.0, 0.042), Vector2(0.0125, 0.034), Vector2(0.0125, 0.026), Vector2(0.0055, 0.018), Vector2(0.0055, 0.0)], [q.gem if t >= 10 else metal, q.gem if t >= 10 else metal, metal, metal], 6)


## The rosette over the sound hole.
static func _rose(b: Dictionary, q: Dictionary, dragon: bool) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	C.K.board(b, ROSE - Vector3(0, 0, 0.0005), I, C.round_line(0.058, 0.058, 14), [[1.0, 0.0, Color("2a1622")], [0.0, 0.0, Color("1c0e18")]])
	C.hoop(b, ROSE, I, 0.058, 0.0075, metal, 0.0, 360.0, 16)
	if t < 2:
		return
	var n := 6 if t < 7 else 8
	for k in n:
		var a := TAU * k / n
		C.beam(b, ROSE + Vector3(0, 0, 0.001), I, a, 0.008, 0.046, 0.021, q.pale if t < 10 else q.gem if t != 11 else metal)
	if t < 7:
		return
	# Gold leaves lying round it.
	for k in n:
		var a := TAU * (k + 0.5) / n
		C.petal(b, ROSE + Vector3(sin(a), cos(a), 0) * 0.064 + Vector3(0, 0, -0.012), Basis(Vector3.BACK, -a), 0.036, 0.036, "lotus", [metal, q.pale], null, {"rows": 3, "bulge": 0.2})


static func _strings(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var light: Color = Color("fff6dc") if t < 10 else q.light
	var metal: Color = q.metal
	C.tablet(b, Vector3(0, -0.462, FACE + 0.014), I, 0.14, 0.026, 0.008, [[0.0, -0.006, metal.darkened(0.1)], [0.004, 0.008, metal.lightened(0.1)]] if t >= 2 else [[0.0, -0.006, Color("5a3218")], [0.004, 0.008, Color("6a3c1e")]])
	for k in 5:
		var x := (k - 2.0) * 0.0092
		Couture._bar(b, Vector3(x * 0.75, 0.32, 0.026), Vector3(x * 1.7, -0.462, FACE + 0.024), Vector3(0.0019, 0, 0), light, Vector3.BACK, true)
	if t >= 4:
		for s: float in [-1.0, 1.0]:
			C.gem(b, Vector3(s * 0.082, -0.462, FACE + 0.014), I, Vector3(0.024, 0.024, 0.012), q.gem, metal, "diamond")


## A point of the outline [param u] of the way round (0 the neck, clockwise) and the way
## out of it.
static func _edge(line: Array, u: float) -> Array:
	var f := fposmod(u, 1.0) * line.size()
	var i := int(f)
	var p: Vector2 = (line[i % line.size()] as Vector2).lerp(line[(i + 1) % line.size()], f - i)
	return [Vector3(p.x, p.y, 0), atan2(p.x - HEART.x, p.y - HEART.y)]


## Leaves standing out of the body's edge between [param from] and [param to] (shares of
## the way round), the longest in the middle.
static func _fan(b: Dictionary, line: Array, from: float, to: float, n: int, h: float, w: float, shape: String, ramps: Array, trim: Variant, z := -0.006, small := 0.6, o := {}) -> void:
	for k in n:
		var u := lerpf(from, to, (k + 0.5) / n)
		var at := _edge(line, u)
		var mid := 1.0 - absf((k + 0.5) / n * 2.0 - 1.0)
		var set := {"both": true, "back": trim if trim is Color else (ramps[k % ramps.size()] as Array)[-1], "rows": 4, "edge": 0.008, "bulge": 0.2}
		set.merge(o, true)
		C.petal(b, (at[0] as Vector3) * Vector3(0.96, 1, 1) + Vector3(0, HEART.y * 0.04, z), Basis(Vector3.BACK, -float(at[1])), h * lerpf(small, 1.0, sin(mid * PI * 0.5)), w, shape, ramps[k % ramps.size()], trim, set)


## What stands behind the bowl.
static func _behind(b: Dictionary, q: Dictionary, line: Array, dragon: bool) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	match t:
		10:
			var leaf := F.satin(Color("2f9a5a"))
			_fan(b, line, 0.14, 0.44, 4, 0.12, 0.085, "leaf", [[leaf, F.satin(Color("9ae08a"))]], metal)
			_fan(b, line, 0.56, 0.86, 4, 0.12, 0.085, "leaf", [[leaf, F.satin(Color("9ae08a"))]], metal)
		11:
			_fan(b, line, 0.12, 0.88, 13, 0.13, 0.076, "spear", [[q.gem, F.gem(Color("e8f8ff"))], [F.gem(Color("e8f8ff")), q.gem]], metal, -0.006, 0.7)
		12:
			for k in 11:
				var at := _edge(line, 0.16 + 0.068 * k)
				var s := 1.0 if k < 5 else (-1.0 if k > 5 else 0.0)
				var h := 0.15 if k % 2 == 0 else 0.1
				C.petal(b, (at[0] as Vector3) * 0.98 + Vector3(0, -0.006, -0.008), Basis(Vector3.BACK, -float(at[1])), h, 0.085, "leaf", [q.gem2, q.rich] if k % 2 == 0 else [metal, q.pale], metal, {"both": true, "back": metal, "sway": -s * h * 0.4, "rows": 4, "bulge": 0.2})
		13:
			for k in 9:
				var at := _edge(line, 0.22 + 0.07 * k)
				C.beam(b, (at[0] as Vector3) + Vector3(0, 0, -0.006), I, at[1], -0.02, 0.17 if k % 2 == 0 else 0.11, 0.058, metal if k % 2 == 0 else q.pale, q.gem if k % 2 == 0 else null)
		15:
			if dragon:
				return
			var lights: Array = q.aurora
			_fan(b, line, 0.1, 0.9, 11, 0.21, 0.13, "lancet", [[lights[0], lights[1], lights[2], lights[3]], [lights[1], lights[2], lights[3], F.satin(Color("d8fff0"))]], metal, -0.01, 0.66, {"rows": 5, "edge": 0.009})
		16:
			for s: float in [-1.0, 1.0]:
				# Crystals on the shoulder, cloud under them.
				for k in 4:
					Dress._crystal(b, Vector3(s * (0.13 + 0.036 * k), -0.2 - 0.03 * k, -0.02), Basis(Vector3.BACK, -s * (0.16 + 0.24 * k)), [0.15, 0.22, 0.25, 0.18][k], 0.026, [q.gem, F.gem(Color("a08aff")), F.gem(Color("ffffff")), q.gem2][k], metal)
		17:
			for s: float in [-1.0, 1.0]:
				_wing(b, Vector3(s * 0.15, -0.3, -0.012), s, 0.3, 6, [q.pearl, q.pearl], F.pearl(Color("ffc8de")), 62.0, -78.0, metal)
			_fan(b, line, 0.36, 0.64, 5, 0.1, 0.1, "round", [[q.pearl, q.pearl]], metal, -0.004, 0.8)
		18:
			_fan(b, line, 0.1, 0.9, 11, 0.17, 0.125, "lotus", [[F.satin(q.lining), F.satin(Color("a0206a"))], [q.coat, F.pearl(Color("fff0f8"))]], metal, -0.012, 0.62, {"rows": 5, "edge": 0.009})


## A wing of broad feathers laid beside the body, lit from both sides.
static func _wing(b: Dictionary, at: Vector3, side: float, long: float, n: int, ramp: Array, tip: Color, from: float, to: float, metal: Color) -> void:
	for row in 2:
		var count := n - row
		for k in count:
			var u := float(k) / (count - 1)
			var turned := Basis(Vector3.BACK, -side * deg_to_rad(90.0 - lerpf(from, to, u)))
			var h := long * (1.0 - 0.34 * absf(u - 0.35) * 1.6) * (1.0 if row == 0 else 0.58)
			C.petal(b, at + Vector3(0, -u * long * 0.16, 0.007 * k + 0.012 * row), turned, h, long * 0.3, "round", [ramp[0], ramp[-1], tip], null, {"both": true, "back": tip, "rows": 4, "bulge": 0.18, "sway": side * h * 0.12})
	C.gem(b, at + Vector3(side * 0.03, -0.02, 0.06), I, Vector3(0.05, 0.06, 0.026), metal, metal)


## The lyre's horns: from the lute's shoulders out and up, clear of the hand on the neck.
static func _horns(b: Dictionary, q: Dictionary, tall: float, wide: float, thick := 0.022) -> void:
	for s: float in [-1.0, 1.0]:
		C.scroll(b, Vector3(0, 0, -0.012), I, [Vector2(s * 0.15, -0.26), Vector2(s * (0.24 + wide * 0.4), -0.17), Vector2(s * (0.21 + wide * 0.5), -0.15 + tall * 0.5), Vector2(s * (0.19 + wide * 0.7), -0.15 + tall * 0.9), Vector2(s * (0.24 + wide), -0.15 + tall * 1.12), Vector2(s * (0.3 + wide), -0.15 + tall), Vector2(s * (0.28 + wide), -0.15 + tall * 0.84)], thick, q.metal, true, 2, 6)


static func _finery(b: Dictionary, q: Dictionary, dragon: bool) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var gem: Color = q.gem
	if t >= 2 and t < 10:
		# Ribbons tied at the head.
		for k in (1 if t < 7 else 2):
			var s := 1.0 - 2.0 * k
			C.strip(b, C.fall(Vector3(s * 0.014, 0.335, -0.034), Basis(Vector3.BACK, s * 0.5 + 0.3), 0.17 + 0.008 * t, 0.04, s * 0.03, 4), Vector3(0, 0, 1), 0.044, [q.second, q.second], {"trim": metal, "edge": 0.005, "end": "swallow", "tip": 0.024, "bulge": 0.2})
	elif t >= 10:
		for s: float in [-1.0, 1.0]:
			C.strip(b, C.fall(Vector3(s * 0.014, 0.335, -0.036), Basis(Vector3.BACK, s * 0.4 + 0.3), 0.24, 0.05, s * 0.05, 5), Vector3(0, 0, 1), 0.052, [q.second, q.coat] if s > 0.0 else [q.coat, q.second], {"trim": metal, "edge": 0.006, "end": "swallow", "tip": 0.03, "bulge": 0.2})
	if t >= 4 and not dragon:
		# Foliage in gold on the foot of the board.
		for s: float in [-1.0, 1.0]:
			C.scroll(b, Vector3(0, -0.512, FACE + 0.012), I, [Vector2(s * 0.01, -0.012), Vector2(s * 0.05, -0.016), Vector2(s * 0.09, 0.012), Vector2(s * 0.086, 0.042), Vector2(s * 0.062, 0.034)], 0.0065, metal, true, 2, 4)
	if t >= 7:
		C.gem(b, Vector3(0, -0.512, FACE + 0.012), I, Vector3(0.036, 0.046, 0.02), gem, metal, "drop")
	if t >= 7 and t < 10:
		for s: float in [-1.0, 1.0]:
			C.scroll(b, Vector3(0, 0, 0.0), I, [Vector2(s * 0.18, -0.13), Vector2(s * 0.222, -0.1), Vector2(s * 0.236, -0.05), Vector2(s * 0.206, -0.036), Vector2(s * 0.196, -0.066)], 0.014, metal, true, 2, 5)
		C.petal(b, Vector3(0, 0.44, -0.03), Basis(Vector3.RIGHT, -0.2), 0.11, 0.07, "lotus", [metal, q.pale], null, {"both": true, "back": metal, "rows": 4})
	if dragon:
		_naga(b, q)
		return
	match t:
		10:
			_horns(b, q, 0.17, 0.02, 0.02)
			for s: float in [-1.0, 1.0]:
				Dress._rose(b, Vector3(s * 0.176, -0.2, 0.026), Basis(Vector3.UP, s * 0.2), 0.062, q)
			_crest(b, q, "leaf")
		11:
			_horns(b, q, 0.21, 0.02, 0.021)
			C.plaque(b, Vector3(0, 0.485, -0.004), Basis(Vector3.RIGHT, -0.1), C.star_line(0.07, 8, 0.58), q.pale, q.coat, 0.01, 0.8, true)
			C.gem(b, Vector3(0, 0.485, 0.01), I, Vector3(0.05, 0.05, 0.024), gem, metal)
		12:
			_horns(b, q, 0.22, 0.03, 0.024)
			for s: float in [-1.0, 1.0]:
				C.gem(b, Vector3(s * 0.176, -0.19, 0.032), I, Vector3(0.046, 0.056, 0.024), gem, metal)
			_crest(b, q, "leaf")
		13:
			_horns(b, q, 0.27, 0.05, 0.026)
			for s: float in [-1.0, 1.0]:
				C.gem(b, Vector3(s * 0.166, -0.146, 0.026), I, Vector3(0.05, 0.05, 0.026), gem, metal, "diamond")
			C.clef(b, Vector3(0, 0.51, -0.02), I, 0.085, metal, gem)
		15:
			Dress._star(b, Vector3(0, 0.49, -0.004), I, 0.095, q)
			for s: float in [-1.0, 1.0]:
				C.gem(b, Vector3(s * 0.16, -0.196, 0.034), Basis(Vector3.BACK, -s * 0.7), Vector3(0.04, 0.062, 0.024), gem, metal, "drop")
		16:
			for s: float in [-1.0, 1.0]:
				for d in [[0.19, -0.23, 0.0, 0.05], [0.225, -0.29, -0.01, 0.046], [0.15, -0.18, -0.004, 0.04]]:
					C.ball(b, Vector3(s * d[0], d[1], d[2]), d[3], q.pearl, 9)
				C.scroll(b, Vector3(s * 0.2, -0.24, 0.046), I, [Vector2(s * -0.04, -0.034), Vector2(s * -0.024, 0.026), Vector2(s * 0.03, 0.03), Vector2(s * 0.036, -0.012), Vector2(s * 0.004, -0.02), Vector2(0.0, 0.006)], 0.008, metal, true, 2, 4)
			C.gem(b, Vector3(0, 0.49, 0.0), I, Vector3(0.076, 0.12, 0.05), gem, metal, "diamond")
			C.gem(b, Vector3(0, 0.49, -0.004), Basis(Vector3.UP, PI), Vector3(0.076, 0.12, 0.05), gem, metal, "diamond")
		17:
			_swan(b, q)
		18:
			for s: float in [-1.0, 1.0]:
				Dress._kranok(b, Vector3(s * 0.17, -0.22, 0.0), I, 0.27, s * 0.5, metal, s, q.coat)
				C.gem(b, Vector3(s * 0.164, -0.2, 0.034), Basis(Vector3.BACK, -s * 0.7), Vector3(0.044, 0.064, 0.026), gem, metal, "drop")
			# The long curled finial of the old lutes, a lotus at its root.
			var path := Tailor.curve([Vector3(0, 0.47, -0.05), Vector3(0, 0.56, -0.07), Vector3(0, 0.66, -0.045), Vector3(0, 0.72, 0.01), Vector3(0, 0.7, 0.05)], 3)
			var radii := []
			for i in path.size():
				radii.append(0.026 * (1.0 - 0.86 * pow(float(i) / (path.size() - 1), 1.3)))
			Tailor.horn(b, path, radii, [metal, q.pale, metal], false, 6)
			for k in 5:
				C.petal(b, Vector3(0, 0.5, -0.05), Basis(Vector3.UP, TAU * k / 5.0) * Basis(Vector3.RIGHT, 0.62), 0.09, 0.07, "lotus", [q.coat, F.pearl(Color("fff0f8"))], metal, {"both": true, "back": q.coat, "rows": 4, "edge": 0.006})


## Three leaves of gold and lacquer over the pegbox.
static func _crest(b: Dictionary, q: Dictionary, shape: String) -> void:
	for k in [-1, 1, 0]:
		C.petal(b, Vector3(k * 0.016, 0.45, -0.034 + (0.006 if k == 0 else 0.0)), Basis(Vector3.RIGHT, -0.12) * Basis(Vector3.BACK, -k * 0.75), 0.15 if k == 0 else 0.115, 0.074, shape, [q.rich, q.second] if k == 0 else [q.metal, q.pale], q.metal, {"both": true, "back": q.metal, "rows": 4, "sway": k * 0.03})
	C.gem(b, Vector3(0, 0.468, -0.012), Basis(Vector3.RIGHT, -0.1), Vector3(0.04, 0.052, 0.022), q.gem, q.pale)


## The swan's neck curving forward over the pegs.
static func _swan(b: Dictionary, q: Dictionary) -> void:
	var path := Tailor.curve([Vector3(0, 0.44, -0.07), Vector3(0, 0.54, -0.105), Vector3(0, 0.63, -0.07), Vector3(0, 0.655, 0.0), Vector3(0, 0.6, 0.046)], 3)
	var radii := []
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append(lerpf(0.036, 0.022, smoothstep(0.0, 0.7, u)) + (0.012 * smoothstep(0.76, 0.96, u)))
	Tailor.horn(b, path, radii, [q.pearl, q.pearl], false, 8)
	C.ball(b, Vector3(0, 0.6, 0.048), 0.036, q.pearl, 8)
	Tailor.horn(b, [Vector3(0, 0.592, 0.07), Vector3(0, 0.56, 0.104), Vector3(0, 0.535, 0.112)], [0.02, 0.012, 0.002], [q.metal, q.metal], false, 6)
	for s: float in [-1.0, 1.0]:
		C.gem(b, Vector3(s * 0.031, 0.61, 0.062), Basis(Vector3.UP, s * 1.2), Vector3(0.015, 0.015, 0.008), q.lining, q.metal)
	for k in 3:
		C.petal(b, Vector3(0, 0.63, 0.02), Basis(Vector3.BACK, (k - 1) * 0.6) * Basis(Vector3.RIGHT, -0.35), 0.08 if k == 1 else 0.06, 0.036, "leaf", [q.metal, q.pale], null, {"both": true, "back": q.metal, "rows": 3})
	C.circlet(b, Vector3(0, 0.505, -0.095), Basis(Vector3.RIGHT, -0.3), Vector2(0.032, 0.032), 0.012, q.metal, q.gem2, 10)


## ★300: the naga of the northern sea wound round the bowl, rearing at its shoulder; the
## pearl of songs on the head.
static func _naga(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var hide := F.scale(Color("16a58c"))
	var belly := F.metal(Color("f2c04e"))
	var fin := F.satin(Color("ff9ad8"))
	var path := []
	for q2 in [Vector3(0.1, -0.1, -0.02), Vector3(0.2, -0.17, -0.02), Vector3(0.262, -0.3, -0.03), Vector3(0.236, -0.45, -0.02), Vector3(0.13, -0.58, -0.01), Vector3(-0.02, -0.624, 0.0), Vector3(-0.17, -0.57, 0.0), Vector3(-0.262, -0.44, -0.01), Vector3(-0.286, -0.28, -0.01), Vector3(-0.25, -0.13, 0.0), Vector3(-0.275, -0.02, 0.02)]:
		path.append(q2)
	C.serpent(b, Tailor.curve(path, 4), func(u: float) -> float: return 0.012 + 0.036 * sin(PI * minf(u * 0.62 + 0.02, 0.5)) - 0.006 * smoothstep(0.86, 1.0, u), hide, belly, fin, Vector3(0, -0.34, 0), 13, 8)
	C.naga(b, Vector3(-0.27, 0.0, 0.04), Basis(Vector3.UP, 0.35) * Basis(Vector3.RIGHT, 0.1), 0.105, {"hide": hide, "belly": belly, "horn": gold, "fin": fin, "gem": q.gem})
	for s: float in [-1.0, 1.0]:
		C.gem(b, Vector3(s * 0.156, -0.2, 0.034), Basis(Vector3.BACK, -s * 0.7), Vector3(0.036, 0.05, 0.022), q.gem2, gold, "drop")
	# The pearl in a claw of gold.
	C.ball(b, Vector3(0, 0.53, -0.01), 0.046, F.pearl(Color("ffe8f6")), 10)
	C.hoop(b, Vector3(0, 0.53, -0.01), I, 0.066, 0.007, Color("ffb0e8"), 0.0, 360.0, 18, false, 1.0, true)
	for k in 4:
		C.petal(b, Vector3(0, 0.468, -0.02), Basis(Vector3.UP, TAU * k / 4.0 + 0.78) * Basis(Vector3.RIGHT, 0.62), 0.1, 0.04, "leaf", [gold, q.pale], null, {"both": true, "back": gold, "rows": 4, "curl": -0.05})
