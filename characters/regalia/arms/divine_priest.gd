extends RefCounted
## The priest's divine pair, after the uploaded models: the ivory wand under its winged
## cross of gold, a sky-blue stone at the heart, a gloria of sunbeams behind and two
## haloes afloat above; and the open gospel on feathered wings, gold at the corners, a
## circle of light behind it. DivineGearArt asks here first.
const Dress := preload("res://characters/regalia/priest_regalia.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY
const BACK := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))
const HEAD := Vector3(0, 0.7, 0)
const LIGHT := Color("fff3c8")


static func draw(root: Node3D, kind: String) -> bool:
	if kind not in ["wand", "book"]:
		return false
	var key := "arms_divine_priest_" + kind
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		b["motif"] = "priest"
		var q := Dress.dress(DivineOutfitArt.palette("priest"), Regalia.DIVINE)
		q.merge({"gold": F.metal(Color("f7c54c")), "sky": F.gem(Color("3fb4ff")), "ice": F.gem(Color("bfeaff")), "plume": F.feather(Color("fffdf8")), "tip": F.feather(Color("d8eefa")), "ivory": F.satin(Color("fff8e8"))}, true)
		if kind == "wand":
			_wand(b, q)
		else:
			_book(b, q)
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	var art := root.get_child(-1)
	art.set_meta("divine_gear", true)
	art.set_meta("polished", true)
	return true


# --- The wand ---------------------------------------------------------------------------

static func _wand(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.gold
	var pale: Color = q.pale
	# The ivory shaft and the vine of gold climbing it.
	C.turn(b, Vector3.ZERO, I, [Vector2(0.044, 0.38), Vector2(0.034, 0.3), Vector2(0.038, 0.14)], [q.ivory, q.ivory], 9)
	var vine := []
	for k in 19:
		var u := k / 18.0
		var a := 0.4 + u * TAU * 1.5
		vine.append(Vector3(sin(a) * 0.044, lerpf(0.165, 0.37, u), cos(a) * 0.044))
	Tailor.horn(b, vine, vine.map(func(_v: Vector3) -> float: return 0.0085), [gold, pale], false, 4)
	# The grip: silk of the vestment between two knops, a jewelled orb for a pommel.
	C.turn(b, Vector3.ZERO, I, [Vector2(0.042, 0.13), Vector2(0.049, 0.06), Vector2(0.043, 0.0), Vector2(0.049, -0.06), Vector2(0.042, -0.14)], [q.accent, q.accent], 9)
	for y: float in [0.145, -0.145]:
		C.turn(b, Vector3(0, y, 0), I, [Vector2(0.036, 0.034), Vector2(0.062, 0.018), Vector2(0.072, 0.0), Vector2(0.062, -0.018), Vector2(0.036, -0.034)], [gold, pale, gold, gold.darkened(0.1)], 10)
	C.turn(b, Vector3(0, -0.17, 0), I, [Vector2(0.034, 0.0), Vector2(0.074, -0.05), Vector2(0.082, -0.09), Vector2(0.06, -0.13), Vector2(0.024, -0.152), Vector2(0.0, -0.19)], [pale, gold, gold.darkened(0.12)], 10)
	for k in 4:
		C.gem(b, Vector3(sin(TAU * k / 4.0), 0, cos(TAU * k / 4.0)) * 0.074 + Vector3(0, -0.25, 0), Basis(Vector3.UP, TAU * k / 4.0), Vector3(0.05, 0.05, 0.026), q.sky, pale, "oval", 7)
	# The chalice under the head, its lip a ring of lily petals.
	C.turn(b, Vector3(0, 0.36, 0), I, [Vector2(0.092, 0.092), Vector2(0.07, 0.04), Vector2(0.044, 0.006), Vector2(0.066, -0.02), Vector2(0.04, -0.044)], [pale, gold, gold.darkened(0.08)], 12)
	C.ring(b, Vector3(0, 0.36, 0), I, 0.03, Vector2(0.046, 0.046), 6, 0.15, 0.09, "lotus", [q.ivory, q.plume], gold, 34.0, -180.0, 180.0, {"both": true, "back": gold, "edge": 0.011, "rows": 4})
	# The gloria: broad beams and slim ones from a ring of gold, a thread of light inside.
	for k in 16:
		if k == 8:
			continue
		var great := k % 2 == 1
		C.beam(b, HEAD, I, TAU * k / 16.0, 0.205, 0.105 if great else 0.06, 0.058 if great else 0.04, gold if great else pale)
	C.hoop(b, HEAD, I, 0.2, 0.017, gold, 0.0, 360.0, 26)
	C.hoop(b, HEAD, I, 0.168, 0.0085, LIGHT, 0.0, 360.0, 26, false, 1.0, true)
	# Four wings of white: a great pair raised, a small one folded under it.
	for s: float in [-1.0, 1.0]:
		var out := I if s > 0.0 else BACK
		C.wing(b, HEAD + Vector3(s * 0.075, 0.0, 0), out, 0.44, 5, [q.plume, q.plume], q.tip, 60.0, 2.0, 0.27)
		C.wing(b, HEAD + Vector3(s * 0.07, -0.1, 0.0), out, 0.29, 3, [q.plume, q.plume], q.tip, -16.0, -54.0, 0.3)
	# The cross, seen from both sides: pearl in gold, a drop of sky at the end of each arm.
	for turn: Basis in [I, BACK]:
		C.plaque(b, HEAD + turn.z * 0.012, turn, C.cross_line(0.27, 1.2, 0.46, 0.2), gold, q.ivory, 0.034, 0.76)
		for k in 4:
			var a := TAU * k / 4.0
			C.gem(b, HEAD + turn * Vector3(sin(a) * 0.196, cos(a) * (0.196 if k != 2 else 0.235), 0.044), turn * Basis(Vector3.BACK, -a), Vector3(0.052, 0.078, 0.03), q.sky, pale, "drop")
		C.brooch(b, HEAD + turn.z * 0.046, turn, 0.098, gold, q.sky, 10, q.ice)
	# The haloes afloat above, tipped to be seen, a star between them.
	var tip := Basis(Vector3.RIGHT, 1.12)
	C.hoop(b, HEAD + Vector3(0, 0.325, 0), tip, 0.105, 0.0095, LIGHT, 0.0, 360.0, 22, false, 1.0, true)
	C.hoop(b, HEAD + Vector3(0, 0.375, 0), tip, 0.062, 0.0075, LIGHT, 0.0, 360.0, 16, false, 1.0, true)
	C.plaque(b, HEAD + Vector3(0, 0.375, 0), I, C.star_line(0.042, 4, 0.36), pale, null, 0.012, 0.8, true)
	# Stole ends tied under the chalice.
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(s * 0.02, 0.335, 0.04), Vector3(s * 0.085, 0.31, 0.062), Vector3(s * 0.115, 0.17, 0.05), Vector3(s * 0.165, 0.01, 0.035)], 2)
		C.strip(b, path, Vector3(s * 0.35, 0.2, 1), 0.075, [q.white, q.accent], {"trim": gold, "edge": 0.012, "end": "swallow", "tip": 0.045, "bulge": 0.2})
		C.strip(b, path.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0, 0.012)), Vector3(-s * 0.35, -0.2, -1), 0.075, [q.white, q.accent], {"end": "swallow", "tip": 0.045})


# --- The gospel -------------------------------------------------------------------------

const PAGE := [Vector2(0.008, 0.0), Vector2(0.032, 0.044), Vector2(0.08, 0.064), Vector2(0.15, 0.066), Vector2(0.22, 0.054), Vector2(0.285, 0.028)]


static func _book(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.gold
	var pale: Color = q.pale
	var h := 0.5
	# The circle of light behind it: a hoop of gold, the six-pointed star inside.
	var back := Vector3(0, 0, -0.082)
	C.hoop(b, back, I, 0.375, 0.013, gold, 0.0, 360.0, 34)
	C.hoop(b, back, I, 0.347, 0.007, LIGHT, 0.0, 360.0, 34, false, 1.0, true)
	for tri in 2:
		for k in 3:
			var ends := []
			for e in 2:
				var a := TAU * ((k + e) / 3.0 + tri / 6.0)
				ends.append(back + Vector3(sin(a), cos(a), 0) * 0.345)
			C.strip(b, ends, Vector3(0, 0, 1), 0.017, [LIGHT, LIGHT], {"glow": true, "cols": 1, "bulge": 0.0})
	for k in 6:
		var a := TAU * k / 6.0
		C.gem(b, back + Vector3(sin(a), cos(a), 0) * 0.375 + Vector3(0, 0, 0.004), Basis(Vector3.BACK, -a), Vector3(0.05, 0.07, 0.028), q.sky, pale, "drop")
	for s: float in [-1.0, 1.0]:
		# The covers: white brocade in a frame of gold, open a little towards the reader.
		var lie := Basis(Vector3.UP, -s * 0.09)
		var at := Vector3(s * 0.165, 0, -0.022)
		var white := F.brocade(Color("fff8ea"))
		C.tablet(b, at, lie, 0.33, h + 0.07, 0.03, [[0.0, -0.014, gold.darkened(0.1)], [0.0, 0.006, gold], [0.01, 0.016, pale], [0.03, 0.012, gold]])
		C.tablet(b, at - lie.z * 0.008, lie * BACK, 0.33, h + 0.07, 0.03, [[0.0, -0.01, gold], [0.012, 0.012, pale], [0.032, 0.01, gold], [0.032, 0.006, white]])
		C.plaque(b, at - lie.z * 0.018, lie * BACK, C.cross_line(0.11, 1.35, 0.44, 0.18), gold, null, 0.016)
		C.gem(b, at - lie.z * 0.05 + Vector3(0, 0, 0), lie * BACK, Vector3(0.07, 0.07, 0.03), q.sky, pale)
		_pages(b, q, s, h)
		# Corner mounts over the outer corners, a stone in each.
		for sy: float in [-1.0, 1.0]:
			var tip := at + lie * Vector3(s * 0.169, sy * (h * 0.5 + 0.039), 0.0)
			var line := C.corner_line(0.15).map(func(v: Vector2) -> Vector2: return Vector2(v.x * s, v.y * sy))
			var heart := Vector2(-s, -sy) * 0.042
			C.K.board(b, tip, lie, line, [[1.0, -0.012, gold.darkened(0.1)], [1.0, 0.03, gold], [0.8, 0.044, pale], [0.0, 0.05, gold]], heart)
			C.gem(b, tip + lie * Vector3(heart.x, heart.y, 0.046), lie, Vector3(0.056, 0.056, 0.026), q.sky, pale)
		# The wings it rides on.
		C.wing(b, Vector3(s * 0.27, 0.0, -0.045), I if s > 0.0 else BACK, 0.33, 5, [q.plume, q.plume], q.tip, 74.0, 10.0, 0.32)
		C.gem(b, Vector3(s * 0.335, 0.0, 0.012), Basis(Vector3.UP, s * 0.3), Vector3(0.075, 0.1, 0.042), q.sky, gold)
	# The spine with its bands.
	C.robe(b, Vector3(0, 0, -0.02), BACK, [Vector4(h * 0.5 + 0.035, 0.05, 0.036, 0), Vector4(-h * 0.5 - 0.035, 0.05, 0.036, 0)], [q.accent, q.accent], {"from": -90.0, "to": 90.0, "n": 5, "steps": 1})
	for k in 3:
		C.robe(b, Vector3(0, (k - 1) * h * 0.42, -0.02), BACK, [Vector4(0.024, 0.052, 0.038, 0), Vector4(0.0, 0.062, 0.05, 0), Vector4(-0.024, 0.052, 0.038, 0)], [gold, pale, gold], {"from": -90.0, "to": 90.0, "n": 5, "steps": 1})
	# The marker of silk down the gutter.
	C.strip(b, [Vector3(0.0, 0.25, 0.02), Vector3(0.0, 0.0, 0.03), Vector3(0.0, -0.25, 0.026), Vector3(0.012, -0.33, 0.03), Vector3(-0.01, -0.43, 0.026)], Vector3(0, 0, 1), 0.046, [q.accent, q.accent], {"trim": gold, "edge": 0.008, "end": "swallow", "tip": 0.03, "bulge": 0.2})


## One half of the open book: the swell of its leaves, their gilt edges, and what is
## written there (the miniature on the left, the gold hand on the right).
static func _pages(b: Dictionary, q: Dictionary, s: float, h: float) -> void:
	var gold: Color = q.gold
	var paper := Color("fff7e4")
	var gilt := F.metal(Color("f4cf78"))
	var tops := []
	var feet := []
	for v: Vector2 in PAGE:
		tops.append(Vector3(s * v.x, h * 0.5, v.y))
		feet.append(Vector3(s * v.x, -h * 0.5, v.y))
	var tint := []
	for k in PAGE.size():
		tint.append(paper.darkened([0.42, 0.12, 0.0, 0.0, 0.02, 0.08][k]))
	C.sheet(b, [tops, feet], [tint, tint], Vector3(0, 0, 1))
	for y: float in [1.0, -1.0]:
		var edge: Array = tops if y > 0.0 else feet
		var low := edge.map(func(v: Vector3) -> Vector3: return Vector3(v.x, v.y, -0.012))
		var dye := edge.map(func(_v: Vector3) -> Color: return gilt)
		C.sheet(b, [edge, low], [dye, dye], Vector3(0, y, 0))
	C.sheet(b, [[tops[-1], tops[-1] - Vector3(0, 0, 0.04)], [feet[-1], feet[-1] - Vector3(0, 0, 0.04)]], [[gilt, gilt], [gilt, gilt]], Vector3(s, 0, 0))
	var face := Vector3(s * 0.148, 0, 0.068)
	if s < 0.0:
		C.plaque(b, face, I, C.arch_line(0.2, 0.4), gold, F.satin(Color("2f8fdc")), 0.014, 0.84)
		for k in 8:
			C.beam(b, face + Vector3(0, 0.012, 0.016), I, TAU * (k + 0.5) / 8.0, 0.03, 0.05, 0.026, q.pale)
		C.plaque(b, face + Vector3(0, 0.012, 0.018), I, C.cross_line(0.092, 1.35, 0.44, 0.18), gold, null, 0.014)
		C.gem(b, face + Vector3(0, 0.012, 0.046), I, Vector3(0.05, 0.05, 0.024), q.sky, q.pale)
		return
	C.tablet(b, face + Vector3(-0.055, 0.135, 0.0), I, 0.085, 0.1, 0.012, [[0.0, -0.004, gold], [0.008, 0.012, q.pale], [0.014, 0.008, q.accent]])
	C.plaque(b, face + Vector3(-0.055, 0.135, 0.008), I, C.star_line(0.032, 4, 0.4), q.pale, null, 0.008)
	for k in 6:
		var y := 0.17 - 0.058 * k - (0.02 if k >= 2 else 0.0)
		var x0 := 0.005 if k < 2 else -0.095
		var x1 := 0.095 if k != 5 else 0.03
		C.strip(b, [face + Vector3(x0, y, 0.004), face + Vector3(x1, y, 0.0)], Vector3(0, 0, 1), 0.02, [gold, gold], {"cols": 1, "bulge": 0.0})
