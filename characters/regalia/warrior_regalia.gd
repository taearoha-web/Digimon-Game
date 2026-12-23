extends RefCounted
## The warrior's outfits: the lion king's knight. A squire's leathers and red neckerchief
## grow into a red-caped man-at-arms, then a knight with a lion's mane for a collar, lion
## heads on his shoulders, a lion-eared crown under a red crest and a royal cape; the sets
## set the mane on fire, the heavens turn it white gold, and the Infernal Sovereign wears
## the flame itself. Drawn by Regalia for every tier, in ChibiGear's bone frames.
const K := preload("res://characters/regalia/heavy_kit.gd")

const RED := Color("c01f2a")
const WINE := Color("6f0f1c")
const GOLD := Color("f0b23c")
const LEATHER := Color("7d4a28")
const AMBER := Color("b4591a")
const MANE := Color("f7b53c")


## The rank's colours: plate (main metal), trim, cape and its shade, mane, gem.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var g := K.grade(rank)
	var q := {"g": g, "plate": Color("b9c4d0"), "trim": GOLD, "cape": RED, "wine": WINE, "mane": AMBER, "tip": MANE, "gem": p.get("gem", p.get("glow", GOLD)), "cloth": p.cloth, "dark": Color("38241c"), "fire": false, "fur": GOLD}
	if rank >= Regalia.PLAIN:
		q.plate = [LEATHER, Color("8d959e"), Color("9fa8b2"), Color("aab6c2"), Color("c6d0da"), Color("ccd4e2"), Color("aebbe0"), Color("f4ead2"), Color("5a2a2a"), Color("f3f4f6")][g]
		q.trim = [Color("a87a46"), Color("a87a46"), Color("c08a4a"), Color("d09a48"), GOLD, GOLD, GOLD, GOLD, Color("ff9a4a"), Color("ffc94a")][g]
		q.cape = [Color("b5402c"), Color("b5402c"), Color("b8322c"), RED, RED, RED, RED, RED, RED, RED][g]
		return _finish(q)
	match rank:
		Regalia.STAR + 0:
			q.plate = Color("efb94a"); q.trim = Color("fff1cc"); q.gem = Color("35dca0"); q.dark = Color("1f4a3c")
		Regalia.STAR + 1:
			q.plate = Color("b4d6f2"); q.trim = Color("f0f8ff"); q.gem = Color("4fd6ff"); q.mane = Color("b8642a"); q.tip = Color("ffd27a"); q.cape = Color("c22440")
		Regalia.STAR + 2:
			q.plate = Color("3f74c4"); q.trim = Color("f6be4c"); q.gem = Color("7fe2ff"); q.cape = Color("cc1f2c"); q.dark = Color("1f2f5a")
		Regalia.STAR + 3:
			q.plate = Color("4a3350"); q.trim = Color("eeb04a"); q.gem = Color("e08aff"); q.cape = Color("a3142e"); q.wine = Color("3a0a22"); q.mane = Color("8a3a14"); q.tip = Color("ffbf4a")
		Regalia.DIVINE:
			q.plate = Color("eef1f6"); q.trim = Color("e4b65a"); q.gem = Color("7fd6e6"); q.cape = Color("b81f30")
		Regalia.SET:
			q.plate = Color("a8221f"); q.trim = Color("f4ab38"); q.cape = Color("c8201c"); q.wine = Color("4a0c10"); q.mane = Color("e2461a"); q.tip = Color("ffd65a"); q.gem = Color("ffb03a"); q.fire = true
		Regalia.SKY:
			q.plate = Color("f2f4f8"); q.trim = Color("f0a848"); q.cape = Color("d6402c"); q.wine = Color("5a86c0"); q.mane = Color("f07a2e"); q.tip = Color("fff0c0"); q.gem = Color("6fe0ff"); q.fire = true
		Regalia.HEAVEN:
			q.plate = Color("fffaf0"); q.trim = Color("f4bf48"); q.cape = Color("fff3e0"); q.wine = Color("e0463a"); q.mane = Color("f0a030"); q.tip = Color("fffbe6"); q.gem = Color("2fd6a4"); q.fire = true
		Regalia.CHATUR:
			q.plate = Color("d3122e"); q.trim = Color("ffc23c"); q.cape = Color("e8162f"); q.wine = Color("4a0512"); q.mane = Color("ff3a1e"); q.tip = Color("ffe27a"); q.gem = Color("fff0b0"); q.dark = Color("2a0a16"); q.fire = true
	return _finish(q)


static func _finish(q: Dictionary) -> Dictionary:
	var g: int = q.g
	for key in ["plate", "trim", "fur"]:
		q[key] = GearFinish.metal(q[key])
	q.gem = GearFinish.gem(q.gem)
	if g >= 4:
		q.cape = GearFinish.tag(q.cape, GearFinish.BROCADE if g >= 9 else GearFinish.SATIN)
		q.wine = GearFinish.satin(q.wine)
	for key in ["mane", "tip"]:
		q[key] = GearFinish.feather(q[key])
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q, rank)
		"pauldron": _pauldron(b, q, rank, side)
		"belt": _belt(b, q, rank)
		"helm": _helm(b, q, rank)
		"boots": _boots(b, q, rank)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


## A lion's head facing the basis' +z, [param s] from its middle to its crown: a mane of
## tufts round a gold face with a heavy brow, a muzzle, fangs and glowing eyes.
## [param grand]: 0 the small one (buckles, knees, rings), 1 a full mane, 2 a double one.
static func lion(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary, grand := 1, crest := true) -> void:
	var fur: Color = q.get("fur", GOLD)
	var lite := grand == 0
	var spot := func(x: float, y: float, z: float) -> Vector3: return at + basis * Vector3(x, y, z) * s
	var rings := [[[9, 0.72, 0.62, 0.46, -0.1, 0.0]], [[12, 0.74, 0.62, 0.38, -0.1, 0.0]], [[13, 0.92, 0.6, 0.4, -0.22, 0.0], [10, 0.6, 0.6, 0.38, 0.04, 0.5]]][grand] as Array
	for r in rings.size():
		var ring: Array = rings[r]
		for k in ring[0]:
			var a: float = TAU * (k + float(ring[5])) / float(ring[0])
			var dir := (basis * Vector3(sin(a), cos(a), -0.28)).normalized()
			var long := float(ring[1]) * (1.0 - 0.22 * maxf(0.0, -cos(a))) * (1.0 if k % 2 == 0 else 0.86)
			var dark: Color = q.mane if r == rings.size() - 1 else (q.mane as Color).darkened(0.2)
			K.tuft(b, spot.call(sin(a) * float(ring[2]) * 0.8, cos(a) * float(ring[2]) * 0.8, float(ring[4])), dir, (basis * Vector3(sin(a) * 0.3, cos(a) * 0.3, 1.0)).normalized(), long * s, float(ring[3]) * s, dark, q.tip, 0.14, 0.0, false, 2 if r == 0 else 3)
	for side in [-1.0, 1.0]:
		K.tuft(b, spot.call(side * 0.36, 0.4, 0.05), (basis * Vector3(side * 0.6, 1.0, 0.0)).normalized(), basis * Vector3(0, 0, 1), 0.36 * s, 0.34 * s, fur, fur.lightened(0.2), 0.0, 0.0, false, 2)
	Tailor.plate(b, at, basis, Vector3(0.56, 0.6, 0.46) * s, 92.0, 80.0, -62.0, [fur.lightened(0.18), fur, fur.darkened(0.12)], null, 0.0, 0.0, 0.18, 0.0, false, 4 if lite else 6, 3 if lite else 4)
	if lite:
		Tailor.plate(b, spot.call(0, -0.2, 0.34), basis, Vector3(0.3, 0.18, 0.2) * s, 100.0, 80.0, -80.0, [fur.lightened(0.5), fur.lightened(0.3)], null, 0.0, 0.0, 0.18, 0.0, false, 4, 2)
	for side in [-1.0, 1.0]:
		if not lite:
			Tailor.plate(b, spot.call(side * 0.13, -0.2, 0.36), basis, Vector3(0.2, 0.17, 0.2) * s, 100.0, 80.0, -80.0, [fur.lightened(0.5), fur.lightened(0.3)], null, 0.0, 0.0, 0.18, 0.0, false, 4, 3)
			K.tuft(b, spot.call(side * 0.12, -0.3, 0.46), basis * Vector3(0, -1, 0.1), basis * Vector3(0, 0, 1), 0.17 * s, 0.09 * s, Color("fffaf0"), Color.WHITE, 0.0, 0.0, false, 1)
		# A frowning brow over a lit eye.
		K.tuft(b, spot.call(side * 0.05, 0.1, 0.47), (basis * Vector3(side * 0.9, 0.42, -0.35)).normalized(), basis * Vector3(0, -0.2, 1), 0.44 * s, 0.17 * s, fur.darkened(0.25), fur, 0.0, 0.0, false, 2)
		_eye(b, spot.call(side * 0.22, 0.03, 0.46), basis, side, s, q.gem)
	_tri_nose(b, spot, basis, q.dark)
	if crest and not lite:
		Tailor.jewel(b, spot.call(0, 0.36, 0.42), basis, Vector3(0.09, 0.14, 0.08) * s, q.gem, null, "square")


static func _eye(b: Dictionary, at: Vector3, basis: Basis, side: float, s: float, color: Color) -> void:
	var c := color.lightened(0.35)
	K.grid(b, [[at + basis * Vector3(-0.11 * side, -0.02, 0.05) * s, at + basis * Vector3(0.1 * side, 0.08, -0.03) * s], [at + basis * Vector3(-0.04 * side, -0.07, 0.04) * s, at + basis * Vector3(0.08 * side, -0.03, -0.02) * s]], [[c, c], [color, color]], basis * Vector3(0, 0, 1), true)


static func _tri_nose(b: Dictionary, spot: Callable, basis: Basis, dark: Color) -> void:
	K.grid(b, [[spot.call(-0.11, -0.04, 0.52), spot.call(0.0, -0.02, 0.6), spot.call(0.11, -0.04, 0.52)], [spot.call(0, -0.17, 0.57), spot.call(0, -0.17, 0.58), spot.call(0, -0.17, 0.57)]], [[dark, dark, dark], [dark, dark, dark]], basis * Vector3(0, 0, 1))


## The lion's crown mark in low relief, for plain breastplates, tabards and capes.
static func mark(b: Dictionary, at: Vector3, basis: Basis, s: float, color: Color) -> void:
	var line := K.outline([Vector2(0, 1.0), Vector2(0.26, 0.42), Vector2(0.52, 0.82), Vector2(0.64, 0.24), Vector2(1.0, 0.44), Vector2(0.72, -0.4), Vector2(0.0, -0.78)])
	for i in line.size():
		line[i] *= s
	K.board(b, at, basis, line, [[1.0, 0.0, color.darkened(0.12)], [0.55, s * 0.18, color], [0.0, s * 0.26, color.lightened(0.25)]], Vector2(0, -s * 0.15))


# --- Worn pieces ----------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var back := Basis(Vector3.UP, PI)
	_cape(b, q, back)
	if g <= 1:
		# A squire: a red neckerchief knotted over a leather harness, an iron heart plate.
		_harness(b, q)
		if g == 1:
			_heart(b, q)
		_scarf(b, q)
		return
	if g <= 3:
		# A half cuirass of iron on straps.
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.074, 0.1, 0.084, -0.004), Vector4(0.056, 0.121, 0.102, -0.006), Vector4(0.056, 0.121, 0.102, -0.006), Vector4(0.012, 0.13, 0.11, -0.006), Vector4(-0.036, 0.127, 0.107, -0.006), Vector4(-0.052, 0.126, 0.105, -0.006), Vector4(-0.052, 0.126, 0.105, -0.006), Vector4(-0.066, 0.126, 0.107, -0.006)],
			[trim, trim, plate.lightened(0.18), plate, plate.darkened(0.12), plate.darkened(0.16), trim, trim], -100.0, 100.0, 12, [[30.0, 0.01, 24.0, 0.035, 0.007]], func(d: float) -> float: return 0.03 * maxf(0.0, 1.0 - absf(d) / 50.0))
		_harness(b, q)
		mark(b, Vector3(0, 0.0, 0.113), Basis.IDENTITY, 0.03, trim)
		_scarf(b, q)
		return
	_cuirass(b, q)
	if g < 10:
		mark(b, Vector3(0, -0.028, 0.118), Basis.IDENTITY, 0.026 + 0.0012 * g, trim)
	else:
		lion(b, Vector3(0, -0.034, 0.116), Basis.IDENTITY, 0.04 + 0.001 * (g - 10), q, 0)
	if g >= 6:
		_mane(b, q)
	else:
		# The gorget's red lining and a gold clasp.
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.112, 0.082, 0.077, -0.004), Vector4(0.1, 0.088, 0.08, -0.004), Vector4(0.1, 0.088, 0.08, -0.004), Vector4(0.07, 0.112, 0.096, -0.006)], [trim, trim, q.cape, (q.cape as Color).darkened(0.25)])


## The full cuirass: a chest plate over two lames, bordered, with a ridge down its middle.
static func _cuirass(b: Dictionary, q: Dictionary) -> void:
	var plate: Color = q.plate
	var trim: Color = q.trim
	var low := plate.darkened(0.2)
	var hem := func(d: float) -> float: return 0.022 * maxf(0.0, 1.0 - absf(d) / 46.0)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.09, 0.09, 0.078, -0.006), Vector4(0.072, 0.115, 0.098, -0.008), Vector4(0.072, 0.115, 0.098, -0.008), Vector4(0.03, 0.131, 0.113, -0.008), Vector4(-0.008, 0.131, 0.114, -0.008), Vector4(-0.026, 0.128, 0.111, -0.008), Vector4(-0.026, 0.128, 0.111, -0.008), Vector4(-0.04, 0.13, 0.114, -0.008)],
		[trim, trim.darkened(0.08), plate.lightened(0.2), plate.lightened(0.08), plate, plate.darkened(0.1), trim, trim.darkened(0.1)], -180.0, 180.0, 18, [[27.0, 0.02, 24.0, 0.034, 0.008], [0.0, 0.0, 6.0, 0.06, 0.005]], hem)
	for k in 3:
		var y := -0.036 - 0.03 * k
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(y, 0.124, 0.107, -0.008), Vector4(y - 0.026, 0.128, 0.111, -0.008), Vector4(y - 0.026, 0.128, 0.111, -0.008), Vector4(y - 0.034, 0.129, 0.112, -0.008)],
			[low.darkened(0.15), low.lightened(0.12), trim, trim.darkened(0.1)], -180.0, 180.0, 16, [], hem)


static func _harness(b: Dictionary, q: Dictionary) -> void:
	var strap := LEATHER.darkened(0.2)
	for side in ([-1.0] if int(q.g) == 0 else [-1.0, 1.0]):
		var pts := []
		var cols := []
		for i in 7:
			var u := i / 6.0
			var x := lerpf(side * 0.095, side * -0.1, u)
			var y := lerpf(0.085, -0.095, u)
			var z := 0.1 - 5.0 * x * x + 0.012 * sin(PI * u) + (0.004 if side > 0.0 else 0.0) + (0.012 if int(q.g) >= 2 else 0.0)
			pts.append([Vector3(x - 0.012, y - 0.01, z), Vector3(x, y, z + 0.004), Vector3(x + 0.012, y + 0.01, z)])
			cols.append([strap.darkened(0.1), strap.lightened(0.12), strap])
		K.grid(b, pts, cols, Vector3(0, 0, 1))
	K.boss(b, Vector3(0, -0.004, 0.115 + (0.014 if int(q.g) >= 2 else 0.0)), Basis.IDENTITY, 0.016, 0.008, q.trim)


static func _heart(b: Dictionary, q: Dictionary) -> void:
	var line := K.outline([Vector2(0, 0.045), Vector2(0.04, 0.036), Vector2(0.042, -0.006), Vector2(0.024, -0.036), Vector2(0, -0.05)], 2)
	K.board(b, Vector3(0.052, 0.02, 0.092), Basis(Vector3.UP, 0.45), line, [[1.0, 0.0, q.trim], [0.84, 0.006, q.trim], [0.84, 0.006, q.plate], [0.45, 0.014, (q.plate as Color).lightened(0.12)], [0.0, 0.018, (q.plate as Color).lightened(0.3)]])


static func _scarf(b: Dictionary, q: Dictionary) -> void:
	var red: Color = q.cape
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.106, 0.074, 0.068, -0.002), Vector4(0.1, 0.09, 0.084, 0.0), Vector4(0.08, 0.102, 0.096, 0.0), Vector4(0.064, 0.094, 0.088, 0.0)], [red.darkened(0.2), red.lightened(0.12), red, red.darkened(0.3)], -180.0, 180.0, 14, [], func(d: float) -> float: return 0.026 * maxf(0.0, 1.0 - absf(d) / 45.0))
	for side in [-1.0, 1.0]:
		K.tuft(b, Vector3(side * 0.008, 0.05, 0.108), Vector3(side * 0.34, -1, 0.05).normalized(), Vector3.BACK, 0.075 if side > 0.0 else 0.058, 0.036, red.lightened(0.05), red.darkened(0.15))
	K.boss(b, Vector3(0, 0.054, 0.108), Basis.IDENTITY, 0.014, 0.01, red.lightened(0.15))


## The mane: a ruff of fur round the neck, two from the champion on, and a third that
## stands up behind the head and burns.
static func _mane(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var grow: float = K.step(g, [[6, 0.8], [8, 0.9], [9, 1.04], [11, 1.12], [12, 1.18], [13, 1.24], [15, 1.32], [18, 1.38], [19, 1.5]])
	var root: Color = q.mane
	if g >= 9:
		K.ruff(b, Vector3(0, 0.096, -0.006), Vector2(0.08, 0.08), 15, [0.074 * grow, 0.13 * grow], 0.066, root.darkened(0.3), root.lerp(q.tip, 0.5), 54.0, 1.0, 0.0, -180.0, 180.0, false, 44.0, 0.024)
	K.ruff(b, Vector3(0, 0.118, -0.004), Vector2(0.068, 0.07), 14, [0.056 * grow, 0.1 * grow], 0.06, root, q.tip, 54.0, 1.0, 0.5, -180.0, 180.0, false, 60.0, 0.026)
	if g >= 12:
		# Tall tufts beside the neck, standing up behind the cheeks.
		var tall: float = K.step(g, [[12, 0.1], [13, 0.12], [15, 0.14], [18, 0.16], [19, 0.18]])
		for side in [-1.0, 1.0]:
			for k in 4:
				var a: float = deg_to_rad(78.0 + 19.0 * k) * side
				var out := Vector3(sin(a), 0, cos(a))
				K.tuft(b, Vector3(0, 0.118, -0.01) + out * 0.078, (out + Vector3.UP * (0.45 + 0.12 * k)).normalized(), (Vector3.UP - out * 0.5 + Vector3(0, 0, 0.6)).normalized(), tall * (1.0 - 0.1 * absf(k - 1.0)), 0.056, root.lerp(q.tip, 0.35), (q.tip as Color).lightened(0.35), -0.15 * side, 0.0, q.fire and k % 2 == 1)
	# The clasp that holds it at the throat.
	Tailor.jewel(b, Vector3(0, 0.074, 0.118), Basis(Vector3.RIGHT, -0.3), Vector3(0.017, 0.021, 0.014), q.gem, q.trim, "oval")


## The royal cape: a shoulder cape, a cape to the knee, then split round the wings with a
## mantle over it, its hem cut into flames for the sets.
static func _cape(b: Dictionary, q: Dictionary, back: Basis) -> void:
	var g: int = q.g
	if g < 2:
		return
	var red: Color = q.cape
	var ramp := [red.lightened(0.04), red, (q.wine as Color).lerp(red, 0.45)]
	if g >= 18:
		ramp = [red, red, q.wine]
	var long: float = K.step(g, [[2, 0.17], [3, 0.21], [4, 0.28], [5, 0.3], [6, 0.32], [7, 0.34], [8, 0.35], [9, 0.37], [10, 0.38], [11, 0.39], [12, 0.4], [13, 0.405], [15, 0.41], [18, 0.415], [19, 0.42]])
	var hem: float = K.step(g, [[2, 0.27], [4, 0.33], [7, 0.38], [9, 0.45], [10, 0.49], [11, 0.53], [12, 0.57], [13, 0.61], [15, 0.65], [18, 0.7], [19, 0.78]])
	var at := Vector3(0, 0.084, -0.13)
	var cutting := "round" if g < 11 else ("points" if g < 15 else "flame")
	var lie := back * Basis(Vector3.RIGHT, 0.06)
	var folds := 5 if g < 9 else 6
	var kick := 0.07 + 0.004 * g
	if g < 9:
		K.mantle(b, at, lie, long, 0.23, hem, ramp, q.trim if g >= 4 else red.darkened(0.3), {"folds": folds, "back": kick, "cut": cutting, "band": 0.012 if g >= 4 else 0.007, "wrap": 0.2})
		if g >= 4:
			mark(b, K.on_mantle(at, lie, long, 0.42, kick), lie * Basis(Vector3.RIGHT, -0.12), 0.05, q.trim)
	else:
		# Two halves, leaving the middle free for the wing roots.
		for side in [-1.0, 1.0]:
			K.mantle(b, at, lie * Basis(Vector3.BACK, side * 0.045), long, 0.25, hem, ramp, q.trim, {"folds": folds, "back": kick, "cut": cutting, "band": 0.013 + 0.0006 * (g - 9), "x0": -1.0 if side < 0.0 else 0.06, "x1": -0.06 if side < 0.0 else 1.0, "points": 6.0, "deep": 0.013, "wrap": 0.1})
		if g >= 11:
			# The short mantle over the shoulders.
			K.mantle(b, at + Vector3(0, 0.012, -0.012), lie, 0.15 + 0.004 * (g - 11), 0.27, 0.36 + 0.008 * (g - 11), [q.wine, (q.wine as Color).lightened(0.08)] if g < 18 else [q.wine, q.wine], q.trim, {"folds": 5, "back": 0.03, "cut": "points", "band": 0.011, "points": 5.0, "wrap": 0.3})


static func _pauldron(b: Dictionary, q: Dictionary, rank: int, side: float) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var out := Basis(Vector3.UP, side * PI * 0.5)
	var size: float = K.step(g, [[0, 0.86], [2, 0.94], [4, 1.0], [7, 1.06], [10, 1.1], [12, 1.16], [15, 1.2], [18, 1.24], [19, 1.3]])
	if g == 0 and side < 0.0:
		return  # the squire owns one shoulder pad
	var at := Vector3(side * 0.012, 0.0, 0)
	# The lames down the arm, the lowest first, then the cap over them.
	var lames: int = K.step(g, [[0, 0], [1, 1], [4, 2], [10, 3], [18, 3]])
	for k in range(lames - 1, -1, -1):
		var r := Vector3(0.066 + 0.005 * k, 0.07, 0.07 + 0.004 * k) * size
		var tone := plate.darkened(0.08 + 0.07 * k)
		K.dome(b, at + Vector3(side * (0.008 + 0.012 * k), -0.018 - 0.027 * k, 0), out * Basis(Vector3.RIGHT, 0.18), r, 112.0, 40.0, -14.0, [tone, tone.lightened(0.08)], trim, 9.0, 0.1, 9, 2, 0.3)
	K.dome(b, at + Vector3(side * 0.004, 0.0, 0), out * Basis(Vector3.RIGHT, 0.24), Vector3(0.074, 0.07, 0.077) * size, 180.0, 88.0, 2.0, [plate.lightened(0.22), plate.lightened(0.06), plate.darkened(0.08)], trim, 10.0 if g >= 4 else 0.0, 0.08, 14, 4, 0.2)
	if g < 7:
		if g >= 4:
			# A raised collar guard and the lion's mark on the cap.
			mark(b, at + Vector3(side * 0.07, 0.022, 0.018) * size, Basis(Vector3.UP, side * 1.1) * Basis(Vector3.RIGHT, -0.35), 0.026, trim)
		else:
			K.boss(b, at + Vector3(side * 0.055, 0.045, 0.02) * size, Basis(Vector3.UP, side * 1.1) * Basis(Vector3.RIGHT, -0.7), 0.014, 0.01, trim)
		return
	# The lion on the shoulder, looking forward and out.
	var face := Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.22)
	var s: float = K.step(g, [[7, 0.05], [8, 0.053], [9, 0.057], [10, 0.06], [11, 0.062], [12, 0.065], [13, 0.068], [15, 0.071], [18, 0.074], [19, 0.08]])
	if g >= 12:
		_blades(b, q, at, side, size)
	lion(b, at + Vector3(side * 0.05, 0.028, 0.034) * size, face, s, q, 1 if g < 11 else 2, g >= 9)


## Swept plates rising behind the shoulder lion: two, three, then a sunburst of flame.
static func _blades(b: Dictionary, q: Dictionary, at: Vector3, side: float, size: float) -> void:
	var g: int = q.g
	var n: int = K.step(g, [[12, 2], [13, 3], [15, 4], [18, 5], [19, 6]])
	for k in n:
		var a := deg_to_rad(52.0 - 26.0 * k)
		var dir: Vector3 = Vector3(side * cos(a), sin(a), -0.35).normalized()
		var long := (0.15 - 0.014 * k) * size * (1.0 + 0.045 * (g - 12))
		K.tuft(b, at + Vector3(side * 0.03, 0.03 - 0.01 * k, -0.03), dir, Vector3(side * 0.2, 0.2, 1.0).normalized(), long, 0.046 * size, q.trim if not q.fire else q.mane, (q.trim as Color).lightened(0.4) if not q.fire else q.tip, 0.18 * side, 0.0, q.fire and k % 2 == 1, 4)


static func _belt(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var red: Color = q.cape
	var r := Vector2(0.138, 0.112)
	# The cloth under the plates: a short apron, then a surcoat with long tails.
	if g >= 2:
		var tail: float = K.step(g, [[2, 0.12], [4, 0.17], [7, 0.2], [9, 0.22], [11, 0.235], [15, 0.245], [19, 0.255]])
		for deg in ([150.0, 180.0, 210.0] if g < 4 else [98.0, 139.0, 180.0, 221.0, 262.0]):
			K.leaf(b, deg, r * 0.97, 0.082, tail, 0.088 if g < 4 else 0.115, [(q.wine as Color).lerp(red, 0.35), red.darkened(0.12), red.darkened(0.04)], trim if g >= 4 else null, "point" if g >= 11 else "round", 8.0, 0.05, 0.005)
	if g >= 9:
		for deg in [62.0, 298.0]:
			K.leaf(b, deg, r * 0.97, 0.082, 0.17 + 0.003 * (g - 9), 0.085, [(q.wine as Color).lerp(red, 0.35), red.darkened(0.1), red], trim, "point" if g >= 11 else "round", 9.0, 0.045, 0.005)
	# The tabard in front.
	var bib: float = K.step(g, [[0, 0.1], [2, 0.13], [4, 0.17], [7, 0.185], [10, 0.2], [13, 0.21], [19, 0.22]])
	K.leaf(b, 0.0, r, 0.084, bib, 0.084 if g < 9 else 0.092, [red, red, (q.wine as Color).lerp(red, 0.4)], trim if g >= 2 else null, "point", 5.0, 0.012, 0.006)
	if g >= 4:
		mark(b, Vector3(0, 0.084 - bib * 0.62, 0.137), Basis(Vector3.RIGHT, -0.09), 0.024, trim)
	# Tassets: iron leaves at the hips, a second row over them from the stars on.
	var degs: Array = K.step(g, [[0, []], [1, [82.0, 278.0]], [2, [52.0, 92.0, 268.0, 308.0]], [7, [42.0, 78.0, 114.0, 246.0, 282.0, 318.0]]])
	var drop: float = K.step(g, [[1, 0.075], [2, 0.088], [4, 0.105], [7, 0.115], [10, 0.13], [13, 0.138], [15, 0.145], [19, 0.155]])
	for deg in degs:
		K.leaf(b, deg, r * 1.06, 0.084, drop, 0.082, [plate.darkened(0.1), plate.lightened(0.08), plate.lightened(0.16)], trim, "shield", 14.0, 0.016, 0.0055, 0.006, 4)
	if g >= 10:
		for deg in [58.0, 96.0, 264.0, 302.0]:
			K.leaf(b, deg, r * 1.14, 0.088, drop * 0.62, 0.076, [trim, trim.lightened(0.12)], plate.lightened(0.2), "shield", 20.0, 0.012, 0.005, 0.006, 4)
	# The belt and its buckle: brass, a lion's mark, the lion himself.
	var strap := LEATHER.darkened(0.25) if g < 10 else (q.dark as Color)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.108, 0.138, 0.112, -0.008), Vector4(0.1, 0.145, 0.12, -0.008), Vector4(0.1, 0.145, 0.12, -0.008), Vector4(0.074, 0.146, 0.121, -0.008), Vector4(0.074, 0.146, 0.121, -0.008), Vector4(0.066, 0.142, 0.116, -0.008)],
		[trim, trim, strap, strap.darkened(0.12), trim, trim.darkened(0.15)] if g >= 4 else [strap.darkened(0.1), strap, strap, strap, strap, strap.darkened(0.2)], -180.0, 180.0, 18)
	if g < 4:
		K.boss(b, Vector3(0, 0.087, 0.113), Basis.IDENTITY, 0.024, 0.01, trim)
		if g < 2:
			# The squire's pouch.
			K.leaf(b, -62.0, r * 1.1, 0.082, 0.055, 0.055, [LEATHER.lightened(0.1), LEATHER], LEATHER.darkened(0.3), "shield", 4.0, 0.0, 0.004)
	elif g < 9:
		K.boss(b, Vector3(0, 0.087, 0.112), Basis.IDENTITY, 0.032, 0.008, trim.darkened(0.12), 10)
		mark(b, Vector3(0, 0.088, 0.121), Basis.IDENTITY, 0.021, plate.lightened(0.3))
	else:
		lion(b, Vector3(0, 0.09, 0.114), Basis.IDENTITY, 0.036 + 0.0007 * (g - 9), q, 0)


static func _helm(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0 if q.g < 2 else -5.0))
	var at := Vector3(0, 0.2, 0.0 if g <= 1 else -0.016)
	if g <= 1:
		# A red headband knotted behind, an iron plate on the brow.
		var red: Color = q.cape
		K.shell(b, at, tilt, [Vector4(0.02, 0.19, 0.185, 0), Vector4(0.008, 0.199, 0.194, 0), Vector4(-0.01, 0.2, 0.195, 0), Vector4(-0.02, 0.194, 0.189, 0)], [red.darkened(0.1), red.lightened(0.1), red, red.darkened(0.2)], -180.0, 180.0, 20)
		for side in [-1.0, 1.0]:
			K.tuft(b, at + tilt * Vector3(side * 0.012, 0.0, -0.198), Vector3(side * 0.5, -1.0, -0.35).normalized(), Vector3(0, 0.2, -1).normalized(), 0.11 if side > 0 else 0.085, 0.034, red, red.darkened(0.2))
		if g == 1:
			K.board(b, at + tilt * Vector3(0, 0, 0.194), tilt, K.outline([Vector2(0, 0.03), Vector2(0.045, 0.02), Vector2(0.045, -0.014), Vector2(0, -0.026)]), [[1.0, 0.0, q.trim], [0.78, 0.006, plate.lightened(0.2)], [0.0, 0.01, plate]])
		return
	# The circlet, rising to a peak over the brow.
	var high: float = K.step(g, [[2, 0.016], [4, 0.026], [6, 0.032], [9, 0.036], [12, 0.04], [15, 0.044], [19, 0.05]])
	var pts := [[], [], [], []]
	var cols := [[], [], [], []]
	var outs := [[], [], [], []]
	var n := 24
	for j in n + 1:
		var deg := lerpf(-180.0, 180.0, float(j) / n)
		var a := deg_to_rad(deg)
		var peak := high * pow(maxf(0.0, cos(a)), 6.0) + high * 0.2 * pow(absf(sin(a)), 4.0)
		for e in 4:
			var y: float = [0.012 + peak, 0.003 + peak * 0.8, 0.003 + peak * 0.8, -0.009][e]
			var w: float = [0.186, 0.193, 0.193, 0.188][e]
			pts[e].append(at + tilt * Vector3(sin(a) * w, y, cos(a) * (w - 0.006)))
			cols[e].append([trim.lightened(0.2), trim, trim.darkened(0.04), trim.darkened(0.22)][e] if g >= 4 else [plate.lightened(0.2), plate, plate, plate.darkened(0.15)][e])
			outs[e].append(Vector3(sin(a), 0, cos(a)))
	K.grid(b, pts, cols, outs)
	var brow := at + tilt * Vector3(0, high * 0.45, 0.194)
	if g < 6:
		Tailor.jewel(b, brow, tilt, Vector3(0.018, 0.022, 0.012), q.gem, trim, "oval")
	# The lion's ears stand on the band.
	if g >= 4:
		var ear: float = K.step(g, [[4, 0.075], [7, 0.088], [10, 0.1], [13, 0.108], [15, 0.114], [19, 0.125]])
		for side in [-1.0, 1.0]:
			_ear(b, at + tilt * Vector3(side * 0.146, 0.05, 0.03), side, ear, q)
	# The crest of red horsehair along the crown of the head: a mane from the brow to the nape.
	if g >= 6:
		_crest(b, q, g)
	# A lion (or its crown) at the brow.
	if g >= 6:
		if g < 10:
			mark(b, brow + Vector3(0, 0.008, 0.0), tilt, 0.034, trim.lightened(0.1))
			Tailor.jewel(b, brow + Vector3(0, 0.004, 0.012), tilt, Vector3(0.012, 0.015, 0.01), q.gem)
		else:
			lion(b, brow + Vector3(0, 0.024, -0.002), tilt, 0.04 + 0.001 * (g - 10), q, 0 if g < 15 else 1, true)
	if g == 19:
		_horns(b, q, at, tilt)
	# Crown points beside it: three, five, seven, swept back.
	var points: int = K.step(g, [[2, 0], [9, 2], [11, 3], [15, 4], [19, 5]])
	for k in points:
		for side in [-1.0, 1.0]:
			var a: float = deg_to_rad(24.0 + 15.0 * k) * side
			var root := at + tilt * Vector3(sin(a) * 0.189, 0.01 + high * pow(cos(a), 6.0), cos(a) * 0.189)
			var out := Vector3(sin(a), 0, cos(a))
			var hot: bool = q.fire and k % 2 == 1
			K.tuft(b, root, (Vector3.UP + out * 0.3).normalized(), (out - Vector3.UP * 0.2).normalized(), (0.074 - 0.007 * k) * (1.0 + 0.03 * (g - 9)), 0.03, trim if not hot else q.mane, trim.lightened(0.45) if not hot else q.tip, 0.0, -0.05, hot)


## The two great horns of flame-red gold on the Infernal Sovereign's crown.
static func _horns(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis) -> void:
	for side in [-1.0, 1.0]:
		var path := Tailor.curve([at + tilt * Vector3(side * 0.17, 0.02, 0.07), at + tilt * Vector3(side * 0.25, 0.05, 0.08), at + tilt * Vector3(side * 0.285, 0.14, 0.05), at + tilt * Vector3(side * 0.25, 0.24, 0.02)], 3)
		var radii := []
		for k in path.size():
			radii.append(0.03 * (1.0 - pow(float(k) / (path.size() - 1), 1.5)) + 0.001)
		Tailor.horn(b, path, radii, [q.wine, q.cape, q.trim, q.tip], false, 7)


static func _ear(b: Dictionary, at: Vector3, side: float, s: float, q: Dictionary) -> void:
	var basis := Basis(Vector3.BACK, -side * 0.42) * Basis(Vector3.UP, side * 0.25)
	var line := K.outline([Vector2(0, 1.0), Vector2(0.3, 0.72), Vector2(0.44, 0.3), Vector2(0.4, 0.0), Vector2(0, -0.12)], 2)
	for i in line.size():
		line[i] *= s
	var gold: Color = q.trim
	var inner: Color = q.cape if int(q.g) < 18 else q.wine
	K.board(b, at, basis, line, [[1.0, 0.0, gold.darkened(0.1)], [0.86, s * 0.09, gold.lightened(0.12)], [0.66, s * 0.07, gold], [0.66, s * 0.07, inner], [0.0, -s * 0.02, inner.darkened(0.25)]], Vector2(0, s * 0.36))
	K.board(b, at - basis * Vector3(0, 0, 0.002), basis * Basis(Vector3.UP, PI), line, [[1.0, 0.0, gold.darkened(0.1)], [0.0, s * 0.16, gold]], Vector2(0, s * 0.36))


static func _crest(b: Dictionary, q: Dictionary, g: int) -> void:
	var n: int = K.step(g, [[6, 7], [9, 9], [12, 10], [15, 11], [19, 12]])
	var long: float = K.step(g, [[6, 0.07], [7, 0.08], [9, 0.1], [11, 0.11], [13, 0.12], [15, 0.13], [18, 0.135], [19, 0.15]])
	var red: Color = q.cape if g < 18 else q.wine
	var ridge := []
	var radii := []
	for k in n + 1:
		var u := float(k) / n
		var a := deg_to_rad(lerpf(38.0, 205.0, u))
		var root := Vector3(0, 0.155 + sin(a) * 0.186, cos(a) * 0.186 - 0.012)
		var dir := Vector3(0, sin(a), cos(a))
		ridge.append(root + dir * 0.004)
		radii.append(0.012)
		if k == n:
			continue
		var lean := (dir + Vector3(0, -cos(a), sin(a)) * -0.75).normalized()
		var size := long * sin(PI * (0.2 + 0.68 * u))
		var tip: Color = q.tip if q.fire else red.lightened(0.25)
		var root_red := red if q.fire else red.darkened(0.15)
		var across := Vector3(0, -cos(a), sin(a))
		K.tuft(b, root, lean, across, size * 1.08, 0.07, root_red, tip, 0.0, 0.0, false, 2)
		for side in [-1.0, 1.0]:
			K.tuft(b, root + Vector3(side * 0.008, 0, 0), (lean + Vector3(side * 0.42, 0, 0)).normalized(), (Vector3(side, 0, 0) + dir * 0.4).normalized(), size * 0.88, 0.062, root_red.darkened(0.08), tip, 0.1 * side, 0.0, false, 2)
	Tailor.horn(b, ridge, radii, [(q.trim as Color).lightened(0.1), q.trim], false, 5)


static func _boots(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	if g <= 1:
		var hide := LEATHER.lightened(0.08)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.0, 0.062, 0.066, 0), Vector4(-0.014, 0.068, 0.072, 0), Vector4(-0.034, 0.064, 0.068, 0)], [hide.lightened(0.1), hide, hide.darkened(0.25)], -180.0, 180.0, 10)
		if g == 1:
			K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(-0.02, 0.06, 0.068, 0.002), Vector4(-0.1, 0.054, 0.062, 0.002)], [plate.lightened(0.15), plate.darkened(0.1)], -60.0, 60.0, 6)
		return
	# The greave, open behind, bordered top and foot.
	var tall: float = K.step(g, [[2, 0.09], [4, 0.105], [9, 0.112]])
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.004, 0.066, 0.071, 0.002), Vector4(-0.012, 0.067, 0.072, 0.002), Vector4(-0.012, 0.065, 0.07, 0.002), Vector4(-0.05, 0.063, 0.07, 0.002), Vector4(-tall + 0.012, 0.058, 0.064, 0.002), Vector4(-tall + 0.012, 0.061, 0.067, 0.002), Vector4(-tall, 0.061, 0.068, 0.002)],
		[trim.lightened(0.1), trim, plate.lightened(0.2), plate.lightened(0.05), plate.darkened(0.12), trim, trim.darkened(0.1)], -128.0, 128.0, 12, [[0.0, -0.04, 14.0, 0.05, 0.008]])
	if g < 4:
		return
	# The knee: a pointed cop, a lion's mask from the stars on.
	var knee := Vector3(0, 0.012, 0.06)
	if g < 10:
		K.dome(b, knee - Vector3(0, 0, 0.03), Basis.IDENTITY, Vector3(0.044, 0.046, 0.048), 85.0, 80.0, -45.0, [plate.lightened(0.25), plate], trim, 14.0, 0.0, 6, 3, 0.25, 0.05)
	else:
		lion(b, knee + Vector3(0, 0.006, 0.006), Basis(Vector3.RIGHT, -0.1), 0.034 + 0.0006 * (g - 10), q, 0)
	# Side blades sweeping back from the knee.
	var fins: int = K.step(g, [[4, 0], [7, 1], [12, 2], [18, 3]])
	for side in [-1.0, 1.0]:
		for k in fins:
			K.tuft(b, Vector3(side * 0.058, 0.0 - 0.022 * k, 0.012), Vector3(side * 0.75, 0.55 - 0.2 * k, -0.75).normalized(), Vector3(side * 0.8, 0.0, 0.6).normalized(), (0.07 - 0.008 * k) * (1.0 + 0.02 * (g - 7)), 0.032, trim if not q.fire else q.mane, trim.lightened(0.4) if not q.fire else q.tip, 0.0, 0.0, false)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	K.finger_ring(b, 0.022, 0.0045, q.trim)
	if int(q.g) >= 9:
		lion(b, Vector3(0, 0, 0.026), Basis.IDENTITY, 0.015, q, 0)
	else:
		Tailor.jewel(b, Vector3(0, 0, 0.026), Basis.IDENTITY, Vector3(0.013, 0.015, 0.01), q.gem, q.trim)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	# Over the mane or gorget of the armour: a chain and a gem with the lion's crown.
	var z := 0.0 if g < 6 else 0.02
	StarGearArt._line(b, [Vector3(-0.07, 0.085, 0.066 + z), Vector3(-0.036, 0.046, 0.11 + z), Vector3(0, 0.03, 0.122 + z), Vector3(0.036, 0.046, 0.11 + z), Vector3(0.07, 0.085, 0.066 + z)], 0.0036, q.trim)
	mark(b, Vector3(0, 0.03, 0.124 + z), Basis.IDENTITY, 0.017 + 0.0004 * g, q.trim)
	Tailor.jewel(b, Vector3(0, 0.022, 0.13 + z), Basis.IDENTITY, Vector3(0.009, 0.012, 0.008) * (1.0 + 0.02 * g), q.gem, (q.trim as Color).lightened(0.3), "drop")
