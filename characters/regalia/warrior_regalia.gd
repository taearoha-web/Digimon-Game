extends RefCounted
## The warrior's outfits: the lion king's knight. A squire's quilted coat and red
## neckerchief grow into a man-at-arms in half plate, an officer with a lion's mane round
## his neck, the champion in full plate. The stars: a lion of the dawn wood in leaf-cut
## lames, one of blue crystal with a standing collar, the king of the sky with winged lion
## shoulders and a half mantle, the king of the eclipse in a black coat to the ground with a
## roaring lion on his breast. The gods' own is a white and crimson toga over fluted plate;
## the Flame Sovereign wears scorched iron with fire in its cracks; the sky's lion feathers
## and floating scarves; heaven's white lion mother-of-pearl under a halo; the Infernal
## Sovereign a sun of flames behind horns. Drawn by Regalia for every tier, in ChibiGear's
## bone frames.
## The outfit has shoes of its own (the part "shoe"), worn on the Foot bones.
const SHOES := true
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")

const RED := Color("b3141f")
const WINE := Color("5a0a16")
const GOLD := Color("f0b23c")
const AURUM := Color("dd9a2c")
const LEATHER := Color("7d4a28")
const AMBER := Color("b4591a")
const MANE := Color("f7b53c")


## The rank's colours: plate (the main metal), low (its lower lames), trim, cape and its
## lining (wine), coat (the second cloth), enamel (inlaid fields), mane and its tips, fur
## (the lion's own gold), gem.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var g := K.grade(rank)
	var q := {"g": g, "plate": Color("9aa6b6"), "trim": AURUM, "cape": RED, "wine": WINE, "coat": Color("7a1420"), "enamel": Color("8f1220"), "mane": AMBER, "tip": MANE, "gem": p.get("gem", p.get("glow", GOLD)), "cloth": p.cloth, "dark": Color("38241c"), "fire": false, "fur": AURUM}
	if rank >= Regalia.PLAIN:
		q.plate = [LEATHER, Color("7d858f"), Color("87919c"), Color("8f9ba8"), Color("9aa8b8"), Color("a0afc2"), Color("93a6c8"), Color("b4bcc6"), Color("7f8896"), Color("a2afc0")][g]
		q.trim = [Color("9a6a38"), Color("9a6a38"), Color("a8743a"), Color("b8803a"), AURUM, AURUM, AURUM, AURUM, Color("e08a34"), AURUM][g]
		q.cape = [Color("a5382a"), Color("a5382a"), Color("a82c28"), RED, RED, RED, RED, RED, RED, RED][g]
		q.gem = Color("e8242e") if g >= 4 else q.gem
		return _finish(q)
	match rank:
		Regalia.STAR + 0:
			q.plate = Color("c88a35"); q.trim = Color("f2c658"); q.gem = Color("1fd68c"); q.dark = Color("123c30"); q.coat = Color("0e5a44"); q.enamel = Color("0f6a4c"); q.cape = Color("a81a22"); q.fur = Color("f0b848")
		Regalia.STAR + 1:
			q.plate = Color("93b4d6"); q.trim = Color("e4f0fa"); q.gem = Color("36c8ff"); q.mane = Color("6f9ccc"); q.tip = Color("eaf6ff"); q.cape = Color("2566bc"); q.coat = Color("1d4488"); q.enamel = Color("1f5fb0"); q.dark = Color("172a55"); q.fur = Color("dfe9f4"); q.wine = Color("142c62")
		Regalia.STAR + 2:
			q.plate = Color("2a56a8"); q.trim = Color("e6a636"); q.gem = Color("56d8ff"); q.cape = Color("b81a26"); q.coat = Color("16306e"); q.enamel = Color("b81a26"); q.dark = Color("16244c"); q.mane = Color("b4681e"); q.tip = Color("ffd07a")
		Regalia.STAR + 3:
			q.plate = Color("3c2a4e"); q.trim = Color("e0a03a"); q.gem = Color("d86bff"); q.cape = Color("7c1036"); q.wine = Color("24071c"); q.coat = Color("2c1640"); q.enamel = Color("5c1c7a"); q.mane = Color("7a2f12"); q.tip = Color("f0a03c"); q.dark = Color("1a1026")
		Regalia.DIVINE:
			q.plate = Color("d5d9e2"); q.trim = Color("dda848"); q.gem = Color("e8323a"); q.cape = Color("a8182a"); q.coat = Color("efe9dc"); q.enamel = Color("a8182a"); q.dark = Color("4a1620")
		Regalia.SET:
			q.plate = Color("4a1a18"); q.trim = Color("e8842a"); q.cape = Color("a81612"); q.wine = Color("1e0608"); q.coat = Color("2c0a0c"); q.enamel = Color("7c1410"); q.mane = Color("d8360f"); q.tip = Color("ffc83c"); q.gem = Color("ff8a1e"); q.fur = Color("f0962a"); q.dark = Color("1c0a0a"); q.fire = true
		Regalia.SKY:
			q.plate = Color("dce6f0"); q.trim = Color("e2a540"); q.cape = Color("2f7fd0"); q.wine = Color("174a94"); q.coat = Color("f0f5fa"); q.enamel = Color("2a8ad8"); q.mane = Color("e89a3a"); q.tip = Color("fff2cc"); q.gem = Color("4fdcff"); q.dark = Color("1c3c70")
		Regalia.HEAVEN:
			q.plate = Color("f4efe6"); q.trim = Color("e8b858"); q.cape = Color("fff8ea"); q.wine = Color("1f8a6c"); q.coat = Color("1f9a78"); q.enamel = Color("2aa884"); q.mane = Color("f0e6d4"); q.tip = Color("ffffff"); q.gem = Color("1fc894"); q.dark = Color("23584a"); q.fur = Color("f0cc84")
		Regalia.CHATUR:
			q.plate = Color("c4102a"); q.trim = Color("f0ac30"); q.cape = Color("c00f28"); q.wine = Color("20040c"); q.coat = Color("2a0610"); q.enamel = Color("3a0612"); q.mane = Color("e8200f"); q.tip = Color("ffd040"); q.gem = Color("ffdf6a"); q.dark = Color("1c060e"); q.fur = Color("f6b238"); q.fire = true
	return _finish(q)


static func _finish(q: Dictionary) -> Dictionary:
	var g: int = q.g
	# The field's sun turns a light gold yellow: all of them a little deeper.
	for key in ["plate", "trim", "fur"]:
		var c: Color = q[key]
		if c.s > 0.45 and c.h > 0.07 and c.h < 0.15:
			q[key] = c.lerp(Color("b86c24"), 0.24)
	for key in ["plate", "trim", "fur", "enamel"]:
		q[key] = GearFinish.metal(q[key])
	if g == 0:
		q.plate = GearFinish.tag(q.plate, GearFinish.CLOTH)
	if g == 18:
		q.plate = GearFinish.pearl(q.plate)
	q.gem = GearFinish.gem(q.gem)
	if g >= 4:
		q.cape = GearFinish.tag(q.cape, GearFinish.BROCADE if g >= 9 else GearFinish.SATIN)
		q.coat = GearFinish.satin(q.coat)
		q.wine = GearFinish.satin(q.wine)
	for key in ["mane", "tip"]:
		q[key] = GearFinish.feather(q[key])
	q["low"] = (q.plate as Color).darkened(0.22)
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"pauldron": _pauldron(b, q, side)
		"belt": _belt(b, q)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"shoe": _shoe(b, q, side)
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


# --- The chest -------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	if g < 4:
		_squire(b, q)
		return
	_cape(b, q)
	_cuirass(b, q)
	_neck(b, q)
	_emblem(b, q)
	if g in [11, 13, 15, 19]:
		_collar(b, q)


## Lv.1-30: a quilted coat with a red neckerchief, an iron heart plate on straps, then a
## half cuirass with the lion's crown on it and a short cape.
static func _squire(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var coat := Color("8f5f3c") if g < 2 else Color("6b2420")
	var hem := func(d: float) -> float: return 0.016 * maxf(0.0, 1.0 - absf(d) / 60.0)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.092, 0.094, 0.084, -0.004), Vector4(0.06, 0.127, 0.108, -0.006), Vector4(0.02, 0.134, 0.114, -0.007), Vector4(-0.03, 0.13, 0.111, -0.007), Vector4(-0.08, 0.13, 0.111, -0.007), Vector4(-0.1, 0.133, 0.114, -0.007)], [coat.lightened(0.12), coat.lightened(0.06), coat, coat.darkened(0.08), coat.darkened(0.12), coat.darkened(0.25)], -180.0, 180.0, 18)
	var ground := P.on(Vector3(0, 0, -0.007), Basis.IDENTITY)
	if g < 2:
		# Quilting: stitched ribs down the coat.
		for k in 7:
			var a := deg_to_rad(-66.0 + 22.0 * k)
			K.tuft(b, Vector3(sin(a) * 0.134, 0.06, cos(a) * 0.115 - 0.007), Vector3(0, -1, 0), Vector3(sin(a), 0, cos(a)), 0.15, 0.007, coat.darkened(0.3), coat.darkened(0.35), 0.0, 0.0, false, 2)
	else:
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.084, 0.102, 0.09, -0.004), Vector4(0.072, 0.124, 0.107, -0.007), Vector4(0.072, 0.124, 0.107, -0.007), Vector4(0.04, 0.142, 0.123, -0.008), Vector4(0.0, 0.144, 0.126, -0.008), Vector4(-0.034, 0.138, 0.12, -0.008), Vector4(-0.034, 0.141, 0.123, -0.008), Vector4(-0.048, 0.141, 0.123, -0.008)],
			[q.trim, (q.trim as Color).darkened(0.1), (q.plate as Color).lightened(0.14), q.plate, (q.plate as Color).darkened(0.06), (q.plate as Color).darkened(0.16), q.trim, (q.trim as Color).darkened(0.12)], -112.0, 112.0, 16, [[32.0, 0.018, 22.0, 0.032, 0.009]], hem)
		mark(b, Vector3(0, 0.0, 0.122), Basis.IDENTITY, 0.034, q.trim)
	# The harness.
	var strap := LEATHER.darkened(0.3)
	for side in ([-1.0] if g == 0 else [-1.0, 1.0]):
		var pts := []
		var cols := []
		for i in 8:
			var u := i / 7.0
			var a: float = deg_to_rad(lerpf(side * 62.0, side * -58.0, u))
			var r := (0.137 if g < 2 else 0.146) + (0.003 if side > 0.0 else 0.0)
			var y := lerpf(0.078, -0.092, u)
			var out := Vector3(sin(a), 0, cos(a) * 0.87)
			var way := Vector3(0.0075 * side, 0.0125, 0)
			pts.append([out * r - way + Vector3(0, y, -0.007), out * (r + 0.004) + Vector3(0, y, -0.007), out * r + way + Vector3(0, y, -0.007)])
			cols.append([strap.darkened(0.12), strap.lightened(0.14), strap])
		K.grid(b, pts, cols, Vector3(0, 0, 1))
	K.boss(b, Vector3(0, -0.008, 0.124 + (0.012 if g >= 2 else 0.0)), Basis.IDENTITY, 0.02, 0.011, q.trim, 10)
	if g == 1:
		var line := K.outline([Vector2(0, 0.05), Vector2(0.044, 0.04), Vector2(0.046, -0.008), Vector2(0.026, -0.04), Vector2(0, -0.056)], 2)
		P.framed(b, P.on(Vector3(0.05, 0.022, 0.108), Basis(Vector3.UP, 0.42), 0.12), line, 0.008, 0.008, q.trim, q.plate)
	# The neckerchief, knotted in front.
	var red: Color = q.cape
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.122, 0.074, 0.069, -0.002), Vector4(0.114, 0.094, 0.088, 0.0), Vector4(0.094, 0.108, 0.101, 0.0), Vector4(0.074, 0.102, 0.095, 0.0)], [red.darkened(0.2), red.lightened(0.14), red, red.darkened(0.35)], -180.0, 180.0, 16, [], func(d: float) -> float: return 0.03 * maxf(0.0, 1.0 - absf(d) / 50.0))
	for side in [-1.0, 1.0]:
		P.tress(b, Vector3(side * 0.008, 0.06, 0.112), Vector3(side * 0.36, -1, 0.1).normalized(), Vector3.BACK, 0.088 if side > 0.0 else 0.066, 0.044, red.lightened(0.05), red.darkened(0.12), 0.12 * side, 0.1, {"taper": 0.5, "rows": 3})
	K.boss(b, Vector3(0, 0.062, 0.114), Basis.IDENTITY, 0.017, 0.013, red.lightened(0.16))
	if g >= 2:
		var lie := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.06)
		P.cloth(b, Vector3(0, 0.086, -0.122), lie, 0.2 + 0.05 * (g - 2), 0.23, 0.32, [red.lightened(0.05), red, red.darkened(0.25)], q.trim if g == 3 else red.darkened(0.3), {"folds": 3.0, "back": 0.07, "band": 0.008, "line": false, "wrap": 0.24, "cut": "round"})


## The full cuirass: a deep breast over a waist of cloth, a pointed plackart, and the
## breastplate on it with its enamel field.
static func _cuirass(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var hem := func(d: float) -> float: return 0.03 * maxf(0.0, 1.0 - absf(d) / 50.0)
	var lumps := [[34.0, 0.024, 22.0, 0.03, 0.008]]
	if g == 14:
		# Fluted like a temple's column.
		lumps = []
		for k in 5:
			lumps.append([9.0 + 18.0 * k, 0.01, 5.0, 0.05, 0.005])
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(-0.026, 0.13, 0.113, -0.008), Vector4(-0.066, 0.124, 0.107, -0.008), Vector4(-0.15, 0.136, 0.117, -0.008)], [(q.coat as Color).darkened(0.3), q.coat, (q.coat as Color).darkened(0.2)], -180.0, 180.0, 12)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.094, 0.092, 0.081, -0.005), Vector4(0.076, 0.122, 0.104, -0.008), Vector4(0.076, 0.122, 0.104, -0.008), Vector4(0.046, 0.143, 0.123, -0.008), Vector4(0.006, 0.147, 0.129, -0.008), Vector4(-0.034, 0.137, 0.119, -0.008), Vector4(-0.034, 0.141, 0.123, -0.008), Vector4(-0.047, 0.139, 0.121, -0.008)],
		[trim, trim.darkened(0.1), plate.lightened(0.12), plate.lightened(0.05), plate, plate.darkened(0.14), trim, trim.darkened(0.12)], -180.0, 180.0, 18 if g != 14 else 36, lumps, hem)
	# The plackart over the belly.
	var belly := P.wrap(Vector2(0.133, 0.115), -0.068)
	if g != 14:
		P.framed(b, belly, K.outline([Vector2(0, -0.004), Vector2(0.05, 0.026), Vector2(0.064, 0.0), Vector2(0.034, -0.026), Vector2(0, -0.046)]), 0.007, 0.007, trim, plate.darkened(0.08), Vector2(0, -0.01), 0.4)
	if g == 15:
		var skin := P.wrap(Vector2(0.15, 0.132))
		for side in [-1.0, 1.0]:
			P.crack(b, skin, [Vector2(side * 0.2, 0.05), Vector2(side * 0.178, 0.026), Vector2(side * 0.19, 0.006), Vector2(side * 0.17, -0.014), Vector2(side * 0.176, -0.03)], 0.011, 0.0, Color("ff6a12"), Color("ffe08a"))


## Round the neck: a gorget with a red lining, a mane from the officers on, the gods' toga.
static func _neck(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var trim: Color = q.trim
	var plate: Color = q.plate
	var lining: Color = GearFinish.satin(q.enamel) if g in [10, 11, 13, 18] else GearFinish.satin(q.cape)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.134, 0.082, 0.077, -0.004), Vector4(0.12, 0.078, 0.073, -0.004), Vector4(0.12, 0.084, 0.079, -0.004), Vector4(0.112, 0.088, 0.082, -0.004), Vector4(0.112, 0.085, 0.079, -0.004), Vector4(0.088, 0.103, 0.092, -0.004), Vector4(0.074, 0.126, 0.108, -0.007)],
		[lining, lining.darkened(0.2), trim.lightened(0.1), trim.darkened(0.1), plate.lightened(0.1), plate, plate.darkened(0.15)], -180.0, 180.0, 14)
	if g == 14:
		_toga(b, q)
		return
	if g < 7:
		return
	# The mane lies over the shoulders and leaves the breast free: [reach in front, at the
	# sides, behind].
	var reach: Array = K.step(g, [[7, [0.05, 0.085, 0.1]], [9, [0.056, 0.1, 0.12]], [10, [0.05, 0.095, 0.115]], [12, [0.062, 0.12, 0.17]], [13, [0.05, 0.1, 0.12]], [15, [0.06, 0.125, 0.15]], [17, [0.056, 0.11, 0.14]], [18, [0.07, 0.135, 0.18]], [19, [0.066, 0.14, 0.17]]])
	var layers := 1 if g < 9 or g in [11, 13] else 2
	var root: Color = q.mane
	for r in range(layers - 1, -1, -1):
		var n := 13 if r == 0 else 12
		for k in n:
			var deg := lerpf(-180.0, 180.0, (k + 0.5) / n) if n % 2 == 1 else lerpf(-180.0, 180.0, (k + 0.0) / n)
			var a := deg_to_rad(deg)
			var c := cos(a)
			var long: float = (lerpf(reach[1], reach[0], c) if c > 0.0 else lerpf(reach[1], reach[2], -c)) * (1.0 + 0.42 * r)
			var out := Vector3(sin(a), 0, cos(a))
			var down := deg_to_rad(lerpf(66.0, 38.0, maxf(0.0, c)))
			var dir := out * sin(down) - Vector3.UP * cos(down)
			var face := out * cos(down) + Vector3.UP * sin(down)
			var way := signf(sin(a)) if absf(sin(a)) > 0.1 else 0.0
			P.tress(b, Vector3(sin(a) * 0.08, 0.118 - 0.012 * r - 0.016 * maxf(0.0, c), cos(a) * 0.077 - 0.004), dir, face, long, 0.062, root.darkened(0.2 * r), root.lerp(q.tip, 0.95 - 0.3 * r), 0.22 * way, -0.2, {"rows": 3, "crease": 0.24, "glow": g == 19 and r == 1})


## The crimson toga of the gods' knight: from the left shoulder across the breast, its end
## thrown over the back.
static func _toga(b: Dictionary, q: Dictionary) -> void:
	var red: Color = q.cape
	var trim: Color = q.trim
	for k in 3:
		var path := []
		var faces := []
		for i in 9:
			var u := i / 8.0
			var a := deg_to_rad(lerpf(96.0, -104.0, u))
			var y := lerpf(0.104 - 0.012 * k, -0.034 - 0.028 * k, sin(u * PI * 0.5)) - 0.012 * sin(PI * u) * k
			path.append(Vector3(sin(a) * (0.147 + 0.006 * (2 - k)), y, cos(a) * (0.131 + 0.006 * (2 - k)) - 0.008))
			faces.append(Vector3(sin(a), 0.25, cos(a)).normalized())
		P.sash(b, path, [0.05, 0.058, 0.044], faces, [red.lightened(0.04 - 0.05 * k), red.darkened(0.08 * k)], trim, 0.12 if k == 2 else 0.0)
	K.boss(b, Vector3(0.108, 0.094, 0.084), Basis(Vector3.UP, 0.8) * Basis(Vector3.RIGHT, -0.4), 0.034, 0.012, trim, 12)
	P.stone(b, P.on(Vector3(0.112, 0.098, 0.092), Basis(Vector3.UP, 0.8) * Basis(Vector3.RIGHT, -0.4)), Vector2.ZERO, Vector3(0.014, 0.014, 0.01), q.gem, trim, "oval")


## The breastplate's own shield of enamel and what it bears: the lion's crown, his mask
## among scrolls, his whole roaring head.
static func _emblem(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var trim: Color = q.trim
	var face := Basis(Vector3.RIGHT, -0.04)
	if g == 14:
		return
	var ground := P.wrap(Vector2(0.151, 0.135), 0.008)
	var line := K.outline([Vector2(0, 0.05), Vector2(0.034, 0.06), Vector2(0.07, 0.05), Vector2(0.096, 0.016), Vector2(0.078, -0.022), Vector2(0.038, -0.048), Vector2(0, -0.066)], 0 if g < 9 else 1)
	match g:
		11: line = K.outline([Vector2(0, 0.042), Vector2(0.04, 0.062), Vector2(0.098, 0.04), Vector2(0.084, -0.006), Vector2(0.05, -0.042), Vector2(0, -0.072)])
		15, 19: line = K.outline([Vector2(0, 0.04), Vector2(0.03, 0.062), Vector2(0.05, 0.046), Vector2(0.088, 0.058), Vector2(0.09, 0.016), Vector2(0.108, 0.0), Vector2(0.07, -0.022), Vector2(0.066, -0.048), Vector2(0.03, -0.046), Vector2(0, -0.074)])
	P.framed(b, ground, line, 0.0075, 0.006, trim, q.enamel, Vector2(0, 0.0), 0.3)
	if g < 9:
		mark(b, ground.call(Vector3(0, 0.0, 0.008)), face, 0.034 + 0.001 * (g - 4), trim.lightened(0.1))
		return
	if g == 15:
		for side in [-1.0, 1.0]:
			P.crack(b, ground, [Vector2(side * 0.1, 0.006), Vector2(side * 0.082, 0.014), Vector2(side * 0.074, 0.034), Vector2(side * 0.056, 0.036)], 0.01, 0.0115, Color("ff6a12"), Color("ffe08a"))
			P.crack(b, ground, [Vector2(side * 0.066, -0.036), Vector2(side * 0.056, -0.022), Vector2(side * 0.064, -0.008)], 0.008, 0.0115, Color("ff6a12"), Color("ffe08a"))
	elif g not in [13, 19]:
		for side in [-1.0, 1.0]:
			P.scroll(b, ground, [Vector2(side * 0.05, -0.02), Vector2(side * 0.076, 0.006), Vector2(side * 0.07, 0.03), Vector2(side * 0.052, 0.026), Vector2(side * 0.058, 0.014)], 0.009, 0.009, trim, 2)
	var s: float = K.step(g, [[9, 0.043], [10, 0.045], [13, 0.053], [15, 0.047], [17, 0.045], [18, 0.05], [19, 0.054]])
	P.lion(b, ground.call(Vector3(0, 0.002, 0.004)), face, s, q, {"mane": 1 if g < 13 or g == 17 else 2, "long": 1.0 if g < 13 or g == 17 else 0.72, "fall": 0.5, "sweep": 0.1, "roar": g in [13, 15, 19], "glow": g == 19, "lite": g < 13 or g == 15})


## A collar of plate standing behind the neck in two halves, open at the back for the wing
## roots: crystal-tipped, black with a corona, or a sun of flames.
static func _collar(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var trim: Color = q.trim
	var field: Color = q.enamel if g != 11 else q.coat
	if g == 19:
		# The sun of flames: three ranks of fire fanning up behind both shoulders.
		for side in [-1.0, 1.0]:
			for k in 6:
				var a := deg_to_rad(18.0 + 17.0 * k)
				var dir: Vector3 = Vector3(side * sin(a), cos(a), -0.32).normalized()
				var root := Vector3(side * (0.06 + 0.05 * sin(a)), 0.07 + 0.04 * cos(a), -0.105)
				var long: float = [0.2, 0.3, 0.36, 0.34, 0.27, 0.19][k]
				P.tress(b, root, dir, Vector3(side * 0.12, 0.1, 1).normalized(), long, 0.092, q.enamel, q.cape, -0.22 * side, -0.12, {"rim": trim, "edge": 0.22, "taper": 1.1, "rows": 4, "crease": 0.18})
				P.tress(b, root + Vector3(0, 0, 0.012), dir, Vector3(side * 0.12, 0.1, 1).normalized(), long * 0.66, 0.046, q.mane, q.tip, -0.2 * side, -0.1, {"taper": 1.2, "glow": true, "rows": 3, "crease": 0.2})
		return
	for side in [-1.0, 1.0]:
		var line := []
		var base := []
		var top := []
		var n := 7
		for i in n + 1:
			var u := float(i) / n
			var a: float = deg_to_rad(lerpf(58.0, 152.0, u)) * side
			var h: float = {11: 0.115, 13: 0.13, 15: 0.12}[g] * pow(sin(PI * clampf(0.12 + 0.8 * u, 0.0, 1.0)), 0.7) * (1.0 + 0.2 * u)
			if g == 15:
				h *= 1.0 if i % 2 == 1 else 0.72
			base.append(Vector3(sin(a) * 0.098, 0.088, cos(a) * 0.09 - 0.008))
			top.append(Vector3(sin(a) * (0.098 + h * 0.62), 0.088 + h, cos(a) * (0.09 + h * 0.5) - 0.008))
		var pts := []
		var cols := []
		var outs := []
		for row in [[0.0, field.darkened(0.3)], [0.5, field], [0.8, field.lightened(0.06)], [0.8, trim.darkened(0.05)], [0.92, trim.lightened(0.15)], [1.0, trim.darkened(0.1)]]:
			var l := []
			var c := []
			var o := []
			for i in n + 1:
				var p := (base[i] as Vector3).lerp(top[i], row[0])
				l.append(p + (base[i] as Vector3) * Vector3(1, 0, 1) * 0.35 * float(row[0]) * (1.0 - float(row[0])))
				c.append(row[1])
				o.append(-(base[i] as Vector3) * Vector3(1, 0, 1))
			pts.append(l)
			cols.append(c)
			outs.append(o)
		K.grid(b, pts, cols, outs)
		if g == 11:
			for i in [2, 4, 6]:
				_shard(b, (top[i] as Vector3) - Vector3(0, 0.02, 0), ((top[i] as Vector3) - base[i]).normalized(), 0.07 - 0.006 * absf(i - 4), 0.014, q.gem, q.trim)
		elif g == 13:
			for i in [1, 3, 5]:
				P.stone(b, P.on((base[i] as Vector3).lerp(top[i], 0.86) - (base[i] as Vector3) * Vector3(1, 0, 1) * 0.02, Basis.looking_at((base[i] as Vector3) * Vector3(1, 0, 1), Vector3.UP)), Vector2.ZERO, Vector3(0.01, 0.012, 0.009), q.gem, trim)


## A six-sided crystal in a gold cap, growing from [param at] along [param dir].
static func _shard(b: Dictionary, at: Vector3, dir: Vector3, long: float, r: float, color: Color, cap: Color) -> void:
	var y := dir.normalized()
	var x := y.cross(Vector3(0.13, 0.2, 0.97)).normalized()
	var turn := Basis(x, y, x.cross(y))
	for k in 6:
		var pts := []
		for q in [[0.0, 0.75], [0.62, 1.0], [1.0, 0.0]]:
			var line := []
			for e in 2:
				var a := TAU * (k + e) / 6.0
				line.append(at + turn * Vector3(cos(a) * r * float(q[1]), long * float(q[0]), sin(a) * r * float(q[1])))
			pts.append(line)
		var a := TAU * (k + 0.5) / 6.0
		var c := GearFinish.gem(color).darkened(0.08 * float(k % 3))
		K.grid(b, [pts[0], pts[1]], [[c.darkened(0.15), c.darkened(0.15)], [c, c]], turn * Vector3(cos(a), 0, sin(a)))
		K.grid(b, [pts[1], pts[2]], [[c.lightened(0.25), c.lightened(0.25)], [c.lightened(0.45), c.lightened(0.45)]], turn * Vector3(cos(a), 0.4, sin(a)))
	Tailor.turn(b, at, turn, [Vector2(r * 1.12, long * 0.2), Vector2(r * 1.35, long * 0.12), Vector2(r * 1.0, -long * 0.08)], [cap.lightened(0.15), cap, cap.darkened(0.15)], 6)


# --- The cape --------------------------------------------------------------------

## To the knee in one piece; from the champion on split round the wing roots and lined; the
## great ones to the ground, a short mantle over them.
static func _cape(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var red: Color = q.cape
	var ramp := [red.darkened(0.08), red, red.darkened(0.18)]
	var lie := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.05)
	var at := Vector3(0, 0.088, -0.143)
	if g < 9:
		P.cloth(b, at, lie, 0.3 + 0.014 * (g - 4), 0.24, 0.38 + 0.014 * (g - 4), ramp, q.trim, {"folds": 3.0, "back": 0.115, "curve": 1.4, "band": 0.011, "line": g >= 7, "wrap": 0.22, "deep": 0.012, "cut": "round", "cols": 10, "rows": 4})
		if g >= 5:
			mark(b, at + lie * Vector3(0, -0.15, 0.036), lie * Basis(Vector3.RIGHT, -0.16), 0.05, q.trim)
		return
	var long: float = K.step(g, [[9, 0.39], [10, 0.4], [11, 0.42], [12, 0.44], [13, 0.475], [14, 0.44], [15, 0.46], [17, 0.46], [18, 0.48], [19, 0.485]])
	var foot: float = K.step(g, [[9, 0.5], [10, 0.54], [11, 0.58], [12, 0.62], [13, 0.72], [14, 0.6], [15, 0.72], [17, 0.7], [18, 0.76], [19, 0.86]])
	var cutting: String = K.step(g, [[9, "round"], [10, "petal"], [11, "points"], [12, "round"], [13, "points"], [14, "round"], [15, "flame"], [17, "petal"], [18, "petal"], [19, "flame"]])
	if g == 15:
		ramp = [Color(q.wine).lerp(red, 0.2), Color(q.wine).lerp(red, 0.65), red.lerp(GearFinish.satin(q.mane), 0.4)]
		ramp = [GearFinish.satin(ramp[0]), GearFinish.satin(ramp[1]), GearFinish.satin(ramp[2])]
	elif g == 17:
		ramp = [red.darkened(0.1), red, red.lerp(GearFinish.brocade(Color("cdeaff")), 0.75)]
	elif g == 19:
		ramp = [GearFinish.brocade(Color(q.wine)), GearFinish.brocade(Color(q.wine).lerp(red, 0.3)), red]
	# The half on the shield's side is cut narrower, so the board hangs clear of it.
	var reach := clampf(0.42 / foot, 0.58, 0.8)
	for side in [-1.0, 1.0]:
		P.cloth(b, at, lie * Basis(Vector3.BACK, side * 0.04), long, 0.26, foot, ramp, q.trim, {"folds": 5.0, "back": 0.15 + 0.004 * (g - 9), "curve": 1.05, "band": 0.013, "line": g in [12, 18, 19], "x0": -reach if side < 0.0 else 0.05, "x1": -0.05 if side < 0.0 else 1.0, "deep": 0.013, "wrap": 0.02, "cut": cutting, "points": 3.0, "cols": 7 if cutting == "round" else 9, "lining": q.wine if g != 18 else GearFinish.satin(q.coat), "rows": 4})
	match g:
		12, 18:
			# The half mantle: the lion's own skin over the back.
			for r in [1, 0]:
				for side in [-1.0, 1.0]:
					for k in 5:
						var u: float = (k + 0.5 * r) / 4.6
						var x := lerpf(0.045, 0.19, u)
						P.tress(b, Vector3(side * x, 0.112 - 0.05 * r - 0.03 * u, -0.142 + 0.085 * u * u), Vector3(side * lerpf(0.1, 0.62, u), -1.0, -0.34 + 0.2 * u).normalized(), Vector3(side * lerpf(0.1, 0.8, u), 0.34, -1.0 + 0.5 * u).normalized(), 0.165 - 0.02 * u + 0.02 * r, 0.07, (q.mane as Color).darkened(0.18 * r), (q.tip as Color).darkened(0.08 * r), 0.16 * side, 0.12, {"rows": 3})
		14:
			# The toga's end over the left shoulder.
			P.cloth(b, Vector3(0.092, 0.1, -0.168), lie * Basis(Vector3.BACK, 0.06), 0.34, 0.09, 0.14, [red.lightened(0.05), red.darkened(0.1)], q.trim, {"folds": 2.0, "back": 0.13, "curve": 1.05, "deep": 0.01, "cut": "round", "line": false})
		13, 15, 19:
			for side in [-1.0, 1.0]:
				P.cloth(b, at + Vector3(0, 0.016, -0.02), lie * Basis(Vector3.BACK, side * 0.1), 0.2, 0.3, 0.46, [q.coat, (q.coat as Color).lightened(0.05)], q.trim, {"folds": 3.0, "back": 0.112, "curve": 1.05, "band": 0.012, "line": false, "x0": -1.0 if side < 0.0 else 0.12, "x1": -0.12 if side < 0.0 else 1.0, "wrap": 0.04, "cut": "flame" if q.fire else "points", "points": 2.0, "cols": 7, "rows": 2})
		17:
			# Scarves of wind that never touch the ground.
			for side in [-1.0, 1.0]:
				for k in 2:
					var path := Tailor.curve([Vector3(side * 0.11, 0.09, -0.12), Vector3(side * (0.24 + 0.05 * k), 0.12 - 0.1 * k, -0.19), Vector3(side * (0.33 + 0.03 * k), -0.03 - 0.13 * k, -0.2), Vector3(side * (0.3 + 0.1 * k), -0.17 - 0.12 * k, -0.24), Vector3(side * (0.4 + 0.06 * k), -0.26 - 0.1 * k, -0.22)], 3)
					if side > 0.0:  # behind the shield, never over it
						for i in path.size():
							path[i] = (path[i] as Vector3) * Vector3(0.62, 1, 1.35)
					P.sash(b, path, [0.03, 0.07, 0.062, 0.05, 0.004], Vector3(side * 0.5, 0.3, 1).normalized(), [Color("f4fbff"), Color("9ad4f6"), Color("e8f8ff")] if k == 0 else [q.cape, Color("8fd0f4")], q.trim, 0.14)


# --- The shoulders ---------------------------------------------------------------

static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	if g == 0 and side < 0.0:
		return  # the squire owns one shoulder pad
	var plate: Color = q.plate
	var trim: Color = q.trim
	# The arms hang back a little in every stance: the shoulder is cut leaning the other way.
	var lean := Basis(Vector3.RIGHT, -0.36)
	var out := lean * Basis(Vector3.UP, side * PI * 0.5)
	var size: float = K.step(g, [[0, 0.86], [1, 0.9], [2, 0.96], [4, 1.02], [7, 1.08], [9, 1.12], [10, 1.18], [13, 1.2], [19, 1.24]])
	var at := Vector3(side * 0.014, -0.002, 0.0)
	var spot := func(x: float, y: float, z: float) -> Vector3: return at + lean * Vector3(side * x, y, z) * size
	# The lames down the arm, lowest first.
	var count: int = K.step(g, [[0, 0], [1, 1], [4, 2]])
	var cutting: String = {10: "petal", 11: "point", 12: "round", 13: "point", 14: "banner", 15: "flame", 17: "petal", 18: "petal", 19: "flame"}.get(g, "")
	var low: Color = q.low if g < 9 else (q.enamel if g not in [15, 18] else q.plate)
	for k in range(count - 1, -1, -1):
		var tone := low if k == 0 or g < 9 else plate.darkened(0.06)
		var r := Vector3(0.091 - 0.008 * k, 0.082, 0.091 - 0.008 * k) * size
		P.lame(b, spot.call(0.0, -0.02 - 0.036 * k, 0.0), out, r, 118.0, 34.0, -18.0, [tone.darkened(0.3), tone, tone.lightened(0.06)], trim, {"cut": cutting, "points": 5.0, "drop": 9.0 if cutting != "" else 0.0, "flare": 0.15, "band": 0.2, "n": 8 if cutting in ["", "point", "banner", "round"] else 15, "rows": 1})
	var brim: float = K.step(g, [[0, 0.0], [4, 0.1], [9, 0.18], [10, 0.2], [11, 0.34], [12, 0.1], [13, 0.4], [14, 0.0], [15, 0.36], [17, 0.1], [18, 0.12], [19, 0.3]])
	P.lame(b, spot.call(0.004, 0.0, 0.0), out, Vector3(0.1, 0.086, 0.1) * size, 152.0, 89.0, 4.0, [plate.lightened(0.14), plate.lightened(0.05), plate.darkened(0.1)], trim, {"cut": cutting if g in [10, 11, 13, 15, 19] else "", "points": 5.0, "drop": 12.0 if g in [10, 11, 13, 15, 19] else 0.0, "flare": 0.12, "lift": brim, "band": 0.15, "line": g >= 12, "n": 10 if g not in [10, 11, 13, 15, 19] else 15, "rows": 3, "ridge": 0.05 if g >= 4 else 0.0})
	if g < 4:
		K.boss(b, spot.call(0.066, 0.056, 0.022), lean * Basis(Vector3.UP, side * 1.1) * Basis(Vector3.RIGHT, -0.7), 0.017, 0.012, trim)
		return
	var ahead := lean * Basis(Vector3.UP, side * 0.86) * Basis(Vector3.RIGHT, -0.1)
	var mask := func(s: float, o: Dictionary) -> void:
		o["sweep"] = 0.42
		P.lion(b, spot.call(0.004, 0.012, 0.0) + ahead * Vector3(0, 0.022, 0.106 - s * 0.2) * size, ahead, s * size, q, o)
	match g:
		4, 5, 6:
			P.framed(b, P.on(spot.call(0.074, 0.03, 0.05), lean * Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.3), 0.1), K.outline([Vector2(0, 0.034), Vector2(0.03, 0.028), Vector2(0.03, -0.008), Vector2(0, -0.036)], 1), 0.006, 0.007, trim, q.enamel)
			mark(b, spot.call(0.079, 0.032, 0.055), lean * Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.3), 0.018, trim.lightened(0.15))
		7, 8, 9, 10:
			mask.call(0.046 + 0.002 * (g - 7), {"mane": 1, "long": 1.1, "lite": g < 9})
			if g == 10:
				_leaves(b, q, spot, lean, side, size)
		11:
			mask.call(0.052, {"mane": 1, "long": 1.05})
			# Crystal grows out of the shoulder's crown.
			for k in 4:
				var a := deg_to_rad(62.0 - 26.0 * k)
				_shard(b, spot.call(0.03 + 0.02 * k, 0.07 - 0.014 * k, -0.034), lean * Vector3(side * cos(a), sin(a), -0.3), [0.115, 0.13, 0.1, 0.07][k] * size, [0.019, 0.021, 0.018, 0.014][k] * size, q.gem, trim)
		12, 17:
			_wing(b, q, spot, lean, side, size)
			mask.call(0.06, {"mane": 2 if g == 12 else 1, "long": 0.86, "fall": 0.5})
		13:
			_corona(b, q, spot, lean, side, size)
			mask.call(0.056, {"mane": 1, "roar": true, "long": 1.0})
			# A captive eclipse hovers over each shoulder.
			var hub: Vector3 = spot.call(0.12, 0.17, -0.06)
			var facing := lean * Basis(Vector3.UP, side * 0.3)
			K.arc(b, hub, facing, 0.034, 0.013, 0.006, -180.0, 180.0, trim, 14)
			P.stone(b, P.on(hub, facing), Vector2.ZERO, Vector3(0.02, 0.02, 0.012), q.gem, null, "oval")
			P.stone(b, P.on(hub, facing * Basis(Vector3.UP, PI)), Vector2.ZERO, Vector3(0.02, 0.02, 0.012), q.gem, null, "oval")
		14:
			# A laurel round a smooth cap.
			for k in 7:
				for way in [-1.0, 1.0]:
					var a: float = deg_to_rad(12.0 + 21.0 * k) * way
					var root: Vector3 = spot.call(0.004, 0.0, 0.0) + out * Vector3(sin(a) * 0.105, 0.028, cos(a) * 0.105) * size
					P.tress(b, root, out * Vector3(sin(a + 1.2 * way), 0.55, cos(a + 1.2 * way)).normalized(), out * Vector3(sin(a), 0.4, cos(a)).normalized(), 0.042 * size, 0.019 * size, trim.darkened(0.1), trim.lightened(0.15), 0.0, -0.2, {"rows": 2})
			P.stone(b, P.on(spot.call(0.112, 0.03, 0.0), out), Vector2.ZERO, Vector3(0.018, 0.022, 0.014) * size, q.gem, trim, "drop")
		15:
			_flames(b, q, spot, lean, side, size, [0.2, 0.17, 0.13, 0.1])
			mask.call(0.055, {"mane": 1, "roar": true, "long": 1.05})
			var skin := P.on(spot.call(0.004, 0.0, 0.0), out * Basis(Vector3.RIGHT, -0.5), 0.1 * size, 0.086 * size)
			for way in [-1.0, 1.0]:
				P.crack(b, skin, [Vector2(way * 0.05, -0.052), Vector2(way * 0.062, -0.03), Vector2(way * 0.048, -0.008), Vector2(way * 0.058, 0.016), Vector2(way * 0.036, 0.034)], 0.011, 0.105 * size - 0.1 * size + 0.004, Color("ff6a12"), Color("ffe08a"))
		18:
			mask.call(0.064, {"mane": 2, "long": 1.02, "fall": 0.7})
			# Three lotus petals of pearl open over the shoulder.
			for k in 3:
				var a := deg_to_rad(74.0 - 30.0 * k)
				P.tress(b, spot.call(0.03 + 0.016 * k, 0.05 - 0.01 * k, -0.045), lean * Vector3(side * cos(a), sin(a), -0.3).normalized(), lean * Vector3(side * 0.2, 0.15, 1).normalized(), (0.15 - 0.018 * k) * size, 0.074 * size, q.plate, (q.plate as Color).lightened(0.2), -0.14 * side, -0.1, {"rim": trim, "edge": 0.2, "crease": 0.22, "taper": 0.7})
		19:
			_flames(b, q, spot, lean, side, size, [0.26, 0.23, 0.19, 0.15, 0.11])
			mask.call(0.064, {"mane": 2, "roar": true, "long": 0.95, "glow": true, "lite": true})


## Leaves of gold standing at the shoulder's back: the dawn wood's.
static func _leaves(b: Dictionary, q: Dictionary, spot: Callable, lean: Basis, side: float, size: float) -> void:
	for k in 3:
		var a := deg_to_rad(66.0 - 32.0 * k)
		P.tress(b, spot.call(0.03 + 0.022 * k, 0.062 - 0.014 * k, -0.034), lean * Vector3(side * cos(a), sin(a), -0.35).normalized(), lean * Vector3(side * 0.2, 0.2, 1).normalized(), [0.125, 0.12, 0.095][k] * size, 0.056 * size, q.enamel, (q.enamel as Color).lightened(0.15), -0.18 * side, -0.15, {"rim": q.trim, "edge": 0.26, "crease": 0.26})


## A wing sweeping up and back off the shoulder: broad feathers in two ranks.
static func _wing(b: Dictionary, q: Dictionary, spot: Callable, lean: Basis, side: float, size: float) -> void:
	var sky: bool = int(q.g) == 17
	var face := lean * Vector3(side * 0.3, 0.12, 1).normalized()
	for k in 5:
		var a := deg_to_rad(84.0 - 23.0 * k)
		var dir := lean * Vector3(side * cos(a), sin(a), -0.38).normalized()
		var long: float = [0.2, 0.215, 0.19, 0.155, 0.12][k] * size * (1.0 if sky else 0.94)
		var root: Color = q.trim if not sky else GearFinish.feather(Color("8fc8ee"))
		P.tress(b, spot.call(0.022 + 0.014 * k, 0.05 - 0.016 * k, -0.046), dir, face, long, 0.06 * size, root.darkened(0.08), (q.trim as Color).lightened(0.2) if not sky else GearFinish.feather(Color("ffffff")), 0.2 * side, -0.12, {"rim": null if not sky else q.trim, "edge": 0.18, "taper": 0.62, "crease": 0.2})
	for k in 4:
		var a := deg_to_rad(72.0 - 25.0 * k)
		var dir := lean * Vector3(side * cos(a), sin(a), -0.3).normalized()
		P.tress(b, spot.call(0.03 + 0.014 * k, 0.05 - 0.014 * k, -0.03), dir, face, [0.11, 0.12, 0.1, 0.08][k] * size, 0.05 * size, q.enamel if not sky else q.trim, (q.enamel as Color).lightened(0.12) if not sky else (q.trim as Color).lightened(0.3), 0.2 * side, -0.1, {"rim": q.trim if not sky else null, "edge": 0.24, "taper": 0.62, "rows": 3, "crease": 0.2})


## The eclipse's corona behind the shoulder: a half sun of blades.
static func _corona(b: Dictionary, q: Dictionary, spot: Callable, lean: Basis, side: float, size: float) -> void:
	var face := lean * Vector3(side * 0.25, 0.1, 1).normalized()
	for k in 6:
		var a := deg_to_rad(98.0 - 24.0 * k)
		var dir := lean * Vector3(side * cos(a), sin(a), -0.34).normalized()
		var tall := k % 2 == 1
		P.tress(b, spot.call(0.034 + 0.03 * cos(a), 0.03 + 0.03 * sin(a), -0.045), dir, face, (0.165 if tall else 0.115) * size, (0.052 if tall else 0.044) * size, q.plate if tall else q.trim, (q.plate as Color).lightened(0.1) if tall else (q.trim as Color).lightened(0.2), 0.0, -0.1, {"rim": q.trim if tall else null, "edge": 0.3, "taper": 1.0, "belly": 0.28, "rows": 3})


## Fire standing on the shoulder, each tongue bordered and lit from within.
static func _flames(b: Dictionary, q: Dictionary, spot: Callable, lean: Basis, side: float, size: float, long: Array) -> void:
	var face := lean * Vector3(side * 0.25, 0.1, 1).normalized()
	for k in long.size():
		var a := deg_to_rad(80.0 - 96.0 * k / long.size())
		var dir := lean * Vector3(side * cos(a), sin(a), -0.36).normalized()
		var root: Vector3 = spot.call(0.026 + 0.018 * k, 0.056 - 0.014 * k, -0.04)
		P.tress(b, root, dir, face, float(long[k]) * size, 0.068 * size, q.plate, q.cape if int(q.g) == 19 else q.mane, 0.34 * side, -0.1, {"rim": q.trim, "edge": 0.24, "taper": 1.15, "belly": 0.3, "rows": 4, "crease": 0.2})
		P.tress(b, root + face * 0.012, dir, face, float(long[k]) * 0.62 * size, 0.034 * size, q.mane, q.tip, 0.3 * side, -0.08, {"taper": 1.2, "belly": 0.3, "rows": 3, "crease": 0.22, "glow": true})


# --- The belt and the skirts -------------------------------------------------------

static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var red: Color = q.cape
	var coat: Color = q.coat if g >= 4 else (Color("8f5f3c") if g < 2 else Color("6b2420"))
	var r0 := Vector2(0.134, 0.109)
	# The skirts, inmost first, open in front.
	if g < 4:
		P.skirt(b, 26.0, 334.0, 0.084, 0.1 + 0.01 * g, r0, Vector2(0.178, 0.156), [coat.darkened(0.1), coat, coat.darkened(0.12)], coat.darkened(0.35) if g < 2 else trim, {"folds": 9.0, "deep": 0.006, "band": 0.008, "cut": "round", "cols": 24, "rows": 3})
	else:
		var tail: float = K.step(g, [[4, 0.16], [7, 0.18], [9, 0.2], [10, 0.2], [11, 0.23], [12, 0.22], [13, 0.31], [14, 0.27], [15, 0.24], [17, 0.25], [18, 0.31], [19, 0.31]])
		var wide: float = K.step(g, [[4, 0.2], [9, 0.215], [11, 0.225], [13, 0.27], [14, 0.215], [15, 0.24], [17, 0.25], [18, 0.27], [19, 0.29]])
		var cutting: String = {10: "petal", 11: "points", 13: "round", 15: "flame", 17: "petal", 18: "petal", 19: "flame"}.get(g, "round")
		P.skirt(b, 34.0, 326.0, 0.084, tail, r0, Vector2(wide, wide * 0.9), [coat.darkened(0.2), coat, coat.lightened(0.04)], trim, {"folds": 9.0 if g != 14 else 16.0, "deep": 0.011, "band": 0.011, "cut": cutting, "points": 9.0, "cols": 18 if g in [4, 5, 6, 7, 8, 9, 12, 13] else (27 if g != 14 else 32), "behind": 0.1 if g < 11 else 0.0, "train": K.step(g, [[0, 0.02], [4, 0.04], [11, 0.075], [14, 0.11], [15, 0.08]]), "rows": 3})
		if g >= 13:
			# A second, shorter skirt over it in the cape's cloth.
			P.skirt(b, 40.0, 320.0, 0.086, tail * 0.56, r0 * 1.03, Vector2(wide * 0.9, wide * 0.82), [red.darkened(0.15), red, red.lightened(0.03)], trim, {"folds": 8.0, "deep": 0.009, "band": 0.011, "cut": cutting if cutting != "round" else "points", "points": 7.0, "cols": 21, "rows": 2})
	# The tabards in front.
	var bib: float = K.step(g, [[0, 0.1], [2, 0.12], [4, 0.17], [7, 0.185], [10, 0.2], [13, 0.215], [19, 0.225]])
	var hang := Basis(Vector3.RIGHT, -0.06)
	if g >= 9 and g != 14:
		for side in [-1.0, 1.0]:
			P.cloth(b, Vector3(side * 0.062, 0.078, 0.108), Basis(Vector3.UP, side * 0.5) * hang, bib * 0.8, 0.07, 0.092, [coat, coat.lightened(0.05)] if g not in [15, 19] else [q.enamel, q.enamel], trim, {"folds": 1.0, "deep": 0.004, "back": 0.03, "band": 0.009, "line": false, "cut": "flame" if q.fire else "point", "points": 1.0, "cols": 4, "rows": 2})
	P.cloth(b, Vector3(0, 0.08, 0.124), hang, bib, 0.08 if g < 9 else 0.088, 0.088 if g < 9 else 0.104, [red.darkened(0.06), red, red.darkened(0.12)], trim if g >= 2 else red.darkened(0.3), {"folds": 1.0, "deep": 0.004, "back": 0.034, "band": 0.0075 if g < 4 else 0.01, "line": g >= 9, "cut": "point" if g < 15 or g >= 17 else "flame", "points": 1.0, "cols": 4 if not q.fire else 6, "rows": 3})
	if g >= 4:
		mark(b, Vector3(0, 0.08 - bib * 0.52, 0.142 + bib * 0.02), hang * Basis(Vector3.RIGHT, -0.16), 0.026, trim)
	# Tassets: bordered plates over the hips, a second row over them from the stars on.
	if g >= 1:
		var shape := K.outline([Vector2(0, 0.012), Vector2(0.036, 0.008), Vector2(0.043, -0.03), Vector2(0.036, -0.074), Vector2(0, -0.108)])
		match g:
			10, 17, 18: shape = K.outline([Vector2(0, 0.012), Vector2(0.032, 0.006), Vector2(0.045, -0.026), Vector2(0.043, -0.056), Vector2(0.026, -0.09), Vector2(0, -0.12)])
			11: shape = K.outline([Vector2(0, 0.012), Vector2(0.036, 0.01), Vector2(0.044, -0.066), Vector2(0, -0.128)])
			13: shape = K.outline([Vector2(0, 0.012), Vector2(0.04, 0.008), Vector2(0.044, -0.05), Vector2(0.026, -0.078), Vector2(0.02, -0.09), Vector2(0, -0.13)])
			15, 19: shape = K.outline([Vector2(0, 0.012), Vector2(0.036, 0.008), Vector2(0.046, -0.05), Vector2(0.028, -0.066), Vector2(0.026, -0.1), Vector2(0, -0.14)])
		var big: float = K.step(g, [[1, 0.62], [2, 0.78], [4, 0.96], [7, 1.04], [9, 1.12], [10, 1.16], [13, 1.2], [19, 1.26]])
		shape = P.sized(shape, big)
		var degs: Array = K.step(g, [[1, [78.0]], [2, [62.0, 104.0]], [4, [56.0, 98.0]], [9, [54.0, 90.0, 126.0]]])
		if g == 14:
			degs = [50.0, 72.0, 94.0, 116.0, 138.0]
			shape = P.sized(K.outline([Vector2(0, 0.01), Vector2(0.026, 0.01), Vector2(0.026, -0.1), Vector2(0, -0.112)]), 1.0)
		for row in ([0] if g < 10 or g == 14 else [0, 1]):
			for deg in degs:
				var at_deg: float = deg if row == 0 else deg + 18.0
				if row == 1 and at_deg > 110.0:
					continue
				for side in [-1.0, 1.0]:
					var a: float = deg_to_rad(at_deg) * side
					var turn := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -deg_to_rad(20.0 + 7.0 * row))
					var stand: float = 1.1 + 0.05 * row
					var ground := P.on(Vector3(sin(a) * r0.x * stand, 0.08 + 0.004 * row, cos(a) * r0.y * stand - 0.008), turn, 0.09)
					var cut := shape if row == 0 else P.sized(shape, 0.66)
					var field := plate if row == 0 else (q.enamel as Color)
					if g == 14:
						field = q.enamel
					P.framed(b, ground, cut, 0.0075 if g >= 4 else 0.006, 0.007, trim, field.darkened(0.04), Vector2(0, -0.045), 0.35)
					if g == 14 or row == 1:
						P.stone(b, ground, Vector2(0, -0.03 if row == 1 else -0.09), Vector3(0.009, 0.011, 0.012), q.gem, trim)
					elif q.fire:
						P.crack(b, ground, [Vector2(0.004, -0.02), Vector2(-0.008, -0.042), Vector2(0.006, -0.062), Vector2(-0.002, -0.094)], 0.01, 0.0125, Color("ff6a12"), Color("ffe08a"))
	# The war belt: two rolled borders, a field of leather or enamel, roundels on it.
	var strap := LEATHER.darkened(0.28) if g < 9 else (q.dark as Color)
	var tall: float = K.step(g, [[0, 0.0], [4, 0.006], [9, 0.012], [13, 0.015]])
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.112 + tall * 0.4, 0.138, 0.113, -0.008), Vector4(0.106 + tall * 0.4, 0.15, 0.125, -0.008), Vector4(0.1 + tall * 0.3, 0.147, 0.122, -0.008), Vector4(0.1 + tall * 0.3, 0.147, 0.122, -0.008), Vector4(0.072 - tall * 0.5, 0.149, 0.124, -0.008), Vector4(0.072 - tall * 0.5, 0.149, 0.124, -0.008), Vector4(0.066 - tall * 0.6, 0.154, 0.129, -0.008), Vector4(0.058 - tall * 0.6, 0.146, 0.121, -0.008)],
		[trim, trim.lightened(0.12), trim.darkened(0.1), strap.lightened(0.06), strap.darkened(0.1), trim.darkened(0.05), trim.lightened(0.1), trim.darkened(0.2)] if g >= 4 else [strap.darkened(0.1), strap.lightened(0.14), strap, strap, strap, strap, strap.lightened(0.1), strap.darkened(0.25)], -180.0, 180.0, 16)
	if g < 4:
		P.framed(b, P.on(Vector3(0, 0.086, 0.117), Basis.IDENTITY), K.outline([Vector2(0, 0.026), Vector2(0.03, 0.022), Vector2(0.03, -0.022), Vector2(0, -0.026)]), 0.008, 0.008, trim, strap)
		# The squire's pouch.
		P.framed(b, P.on(Vector3(-0.118, 0.07, 0.066), Basis(Vector3.UP, -1.05) * Basis(Vector3.RIGHT, -0.1)), K.outline([Vector2(0, 0.02), Vector2(0.03, 0.018), Vector2(0.032, -0.03), Vector2(0, -0.04)], 1), 0.005, 0.018, LEATHER.darkened(0.2), LEATHER.lightened(0.06))
		return
	for deg in ([44.0] if g < 9 else [38.0, 72.0]):
		for side in [-1.0, 1.0]:
			var a: float = deg_to_rad(deg) * side
			var ground := P.on(Vector3(sin(a) * 0.15, 0.086, cos(a) * 0.125 - 0.008), Basis(Vector3.UP, a))
			P.stone(b, ground, Vector2.ZERO, Vector3(0.012, 0.012, 0.011), q.gem, trim, "oval" if g != 11 else "kite")
	if g < 7:
		P.framed(b, P.on(Vector3(0, 0.086, 0.117), Basis.IDENTITY), K.outline([Vector2(0, 0.04), Vector2(0.036, 0.024), Vector2(0.036, -0.02), Vector2(0, -0.042)], 1), 0.007, 0.01, trim, q.enamel)
		mark(b, Vector3(0, 0.086, 0.129), Basis.IDENTITY, 0.022, trim.lightened(0.15))
	else:
		P.lion(b, Vector3(0, 0.086, 0.114), Basis.IDENTITY, 0.03 if g < 10 else 0.034, q, {"mane": 1, "long": 0.95, "roar": g in [15, 19]})
	if g == 17:
		# Clouds curl at the hips.
		for side in [-1.0, 1.0]:
			var ground := P.on(Vector3(side * 0.158, 0.06, 0.03), Basis(Vector3.UP, side * 1.25))
			for k in 2:
				P.scroll(b, ground, [Vector2(-0.05, -0.01 - 0.03 * k), Vector2(0.0, 0.03 - 0.03 * k), Vector2(0.05, 0.01 - 0.03 * k), Vector2(0.036, -0.018 - 0.03 * k), Vector2(0.014, -0.004 - 0.03 * k)], 0.02, 0.01, GearFinish.pearl(Color("f4faff")), 3)


# --- The head --------------------------------------------------------------------

static func _helm(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0 if g < 2 else -5.0))
	var at := Vector3(0, 0.206, 0.0 if g <= 1 else -0.014)
	if g <= 1:
		# A red headband knotted behind, an iron plate on the brow.
		var red: Color = q.cape
		K.shell(b, at, tilt, [Vector4(0.024, 0.19, 0.185, 0), Vector4(0.01, 0.2, 0.195, 0), Vector4(-0.012, 0.201, 0.196, 0), Vector4(-0.024, 0.194, 0.189, 0)], [red.darkened(0.1), red.lightened(0.12), red, red.darkened(0.25)], -180.0, 180.0, 22)
		for side in [-1.0, 1.0]:
			P.tress(b, at + tilt * Vector3(side * 0.012, 0.0, -0.198), Vector3(side * 0.5, -1.0, -0.35).normalized(), Vector3(0, 0.2, -1).normalized(), 0.15 if side > 0 else 0.12, 0.042, red, red.darkened(0.15), 0.2 * side, 0.2, {"taper": 0.5})
		K.boss(b, at + tilt * Vector3(0, 0.0, -0.2), tilt * Basis(Vector3.UP, PI), 0.02, 0.014, red.lightened(0.1))
		if g == 1:
			P.framed(b, P.on(at + tilt * Vector3(0, 0, 0.196), tilt, 0.19), K.outline([Vector2(0, 0.034), Vector2(0.05, 0.022), Vector2(0.05, -0.016), Vector2(0, -0.03)]), 0.007, 0.006, trim, plate)
			K.boss(b, at + tilt * Vector3(0, 0.002, 0.205), tilt, 0.011, 0.008, trim)
		return
	# The crown is one sculpted band: [degrees from the brow, height, half width] of its leaves.
	var tips: Array = K.step(g, [[2, [[0.0, 0.016, 40.0]]], [4, [[0.0, 0.034, 30.0]]], [7, [[0.0, 0.05, 26.0], [44.0, 0.022, 16.0]]], [9, [[0.0, 0.05, 20.0], [32.0, 0.05, 15.0], [62.0, 0.034, 15.0]]],
		[10, [[0.0, 0.05, 20.0], [30.0, 0.062, 14.0], [57.0, 0.046, 14.0], [84.0, 0.03, 13.0]]], [11, [[0.0, 0.05, 18.0], [28.0, 0.07, 9.0], [48.0, 0.044, 9.0], [68.0, 0.056, 9.0]]], [12, [[0.0, 0.06, 22.0], [34.0, 0.058, 17.0], [68.0, 0.04, 17.0]]],
		[13, [[0.0, 0.05, 18.0], [27.0, 0.08, 9.0], [45.0, 0.046, 8.0], [62.0, 0.062, 9.0], [80.0, 0.034, 8.0]]], [14, []], [15, [[0.0, 0.05, 18.0], [26.0, 0.11, 12.0], [48.0, 0.072, 11.0], [69.0, 0.086, 11.0], [92.0, 0.05, 11.0]]],
		[17, [[0.0, 0.05, 20.0], [31.0, 0.056, 15.0], [60.0, 0.036, 15.0]]], [18, [[0.0, 0.06, 20.0], [31.0, 0.07, 15.0], [61.0, 0.052, 15.0], [90.0, 0.034, 14.0]]], [19, [[0.0, 0.05, 18.0], [25.0, 0.13, 12.0], [48.0, 0.085, 11.0], [70.0, 0.06, 11.0]]]])
	var bow: float = K.step(g, [[2, 1.0], [9, 0.8], [11, 1.0], [12, 0.75], [13, 1.0], [15, 1.35], [17, 0.7], [19, 1.35]])
	var high := P.leaves(0.013 if g < 9 else 0.016, tips, bow)
	var low := func(deg: float) -> float: return -0.013 - (0.008 if g >= 4 else 0.0) * pow(maxf(0.0, cos(deg_to_rad(deg))), 16.0)
	var field: Color = plate if g < 4 or g in [14, 18] else (q.enamel as Color)
	P.circlet(b, at, tilt, Vector2(0.191, 0.185), low, high, trim, field, 0.0065, 22 if g < 7 else (28 if g < 10 else 34), 0.05 if not q.fire else 0.16)
	var brow := at + tilt * Vector3(0, 0, 0.19)
	if g < 4:
		P.stone(b, P.on(brow + tilt * Vector3(0, 0.008, 0.004), tilt), Vector2.ZERO, Vector3(0.012, 0.014, 0.01), q.gem, trim)
		return
	var ring := func(deg: float, y: float, w := 0.194) -> Vector3: return at + tilt * Vector3(sin(deg_to_rad(deg)) * w, y, cos(deg_to_rad(deg)) * (w - 0.006))
	if g == 14:
		# The laurel crown of the gods, no crest: two sprays meeting over the brow.
		for side in [-1.0, 1.0]:
			for k in 9:
				var deg: float = side * (12.0 + 17.0 * k)
				var a := deg_to_rad(deg)
				var out := tilt * Vector3(sin(a), 0, cos(a))
				var along: Vector3 = tilt * Vector3(-cos(a), 0, sin(a)) * side
				for way in [1.0, -1.0]:
					P.tress(b, ring.call(deg, 0.008, 0.2), (along + Vector3.UP * 0.75 * way + out * 0.25).normalized(), (out + Vector3.UP * 0.3).normalized(), 0.07 if way > 0.0 else 0.042, 0.03, trim.darkened(0.12), trim.lightened(0.15), 0.12 * side * way, -0.2, {"rows": 3})
		P.stone(b, P.on(brow + tilt * Vector3(0, 0.02, 0.012), tilt), Vector2.ZERO, Vector3(0.019, 0.024, 0.016), q.gem, trim, "drop")
		return
	# A stone on every leaf, great locks of the mane sweeping back over the temples.
	if g >= 9:
		for k in range(1, mini(tips.size(), 4)):
			for side in [-1.0, 1.0]:
				var deg: float = side * float(tips[k][0])
				P.stone(b, P.on(ring.call(deg, 0.006, 0.197), tilt * Basis(Vector3.UP, deg_to_rad(deg))), Vector2.ZERO, Vector3(0.0085, 0.0105, 0.009), q.gem, trim, "drop" if g != 11 else "kite")
	if q.fire:
		for k in range(1, tips.size()):
			for side in [-1.0, 1.0]:
				var deg: float = side * float(tips[k][0])
				var out := tilt * Vector3(sin(deg_to_rad(deg)), 0, cos(deg_to_rad(deg)))
				P.tress(b, ring.call(deg, 0.02, 0.198), (tilt.y + out * 0.16).normalized(), (out - Vector3.UP * 0.2).normalized(), float(tips[k][1]) * 0.95, 0.03, q.mane, q.tip, -0.12 * side, 0.0, {"taper": 1.2, "glow": true, "rows": 2})
	if g in [9, 10, 13, 15, 19]:
		var n := 2 if g < 13 else 3
		for side in [-1.0, 1.0]:
			for k in n:
				var root: Vector3 = ring.call(side * (84.0 + 9.0 * k), 0.008 - 0.004 * k, 0.196)
				var face := tilt * Vector3(side, 0.12, 0.25).normalized()
				var dir := tilt * Vector3(side * 0.34, 0.92 - 0.42 * k, -0.8).normalized()
				var tone: Color = {9: q.trim, 10: q.enamel, 13: q.plate, 15: q.plate, 19: q.plate}[g]
				P.tress(b, root, dir, face, (0.135 - 0.02 * k) * (1.0 if g < 13 else 1.2), 0.058, tone, tone.lightened(0.12) if not q.fire else (q.mane as Color), 0.3 * side, 0.1, {"rim": trim if g != 9 else null, "edge": 0.24, "taper": 0.8 if not q.fire else 1.1, "crease": 0.24})
			K.boss(b, ring.call(side * 84.0, 0.006, 0.199), tilt * Basis(Vector3.UP, side * 1.46), 0.02, 0.012, trim, 10)
	# The lion at the brow.
	if g < 7:
		mark(b, brow + tilt * Vector3(0, 0.018, 0.004), tilt, 0.036, trim.lightened(0.1))
		P.stone(b, P.on(brow + tilt * Vector3(0, 0.014, 0.012), tilt), Vector2.ZERO, Vector3(0.0095, 0.012, 0.009), q.gem)
	else:
		var s: float = K.step(g, [[7, 0.038], [9, 0.044], [10, 0.045], [12, 0.052], [13, 0.05], [15, 0.05], [17, 0.05], [18, 0.055], [19, 0.056]])
		P.lion(b, brow + tilt * Vector3(0, 0.03, -0.012), tilt, s, q, {"mane": 1, "long": 0.92 if g < 12 else 1.1, "spread": 128.0, "fall": 0.25, "sweep": 0.1, "lite": g < 12, "roar": g in [15, 19]})
	match g:
		4, 5, 6, 7, 8, 9, 10, 12, 15, 19:
			_crest(b, q)
	match g:
		11:
			for side in [-1.0, 1.0]:
				for k in 2:
					_shard(b, ring.call(side * (78.0 + 16.0 * k), 0.016), tilt * Vector3(side * (0.5 + 0.2 * k), 1.0, -0.35), 0.105 - 0.026 * k, 0.017 - 0.002 * k, q.gem, trim)
		12, 17:
			_temple_wings(b, q, at, tilt)
		13:
			# The eclipse behind the crown.
			var hub := at + Vector3(0, 0.125, -0.165)
			K.arc(b, hub, tilt, 0.125, 0.026, 0.01, -118.0, 118.0, trim, 20)
			K.arc(b, hub, tilt, 0.105, 0.012, 0.012, -112.0, 112.0, q.gem, 18)
			for k in 7:
				var a := deg_to_rad(-99.0 + 33.0 * k)
				var dir := tilt * Vector3(sin(a), cos(a), 0)
				for face in [1.0, -1.0]:
					P.tress(b, hub + dir * 0.13, dir, tilt * Vector3(0, 0, face), 0.1 if k % 2 == 1 else 0.066, 0.036, q.plate if k % 2 == 1 else trim, trim.lightened(0.1), 0.0, 0.0, {"rows": 2, "taper": 1.0, "belly": 0.25})
		18:
			_temple_wings(b, q, at, tilt)
			var hub := at + Vector3(0, 0.1, -0.175)
			K.arc(b, hub, tilt, 0.155, 0.014, 0.008, -140.0, 140.0, trim, 26)
			K.arc(b, hub, tilt, 0.178, 0.008, 0.006, -140.0, 140.0, q.gem, 26)
			for k in 9:
				var a := deg_to_rad(-104.0 + 26.0 * k)
				var dir := tilt * Vector3(sin(a), cos(a), 0)
				for face in [1.0, -1.0]:
					P.tress(b, hub + dir * 0.186, dir, tilt * Vector3(0, 0, face), 0.075 if k % 2 == 0 else 0.045, 0.036, q.plate, q.plate, 0.0, 0.0, {"rows": 2, "rim": trim, "edge": 0.28})
		19:
			_horns(b, q, at, tilt)


## Wings at the temples, swept back over the ears: the king of the sky's, heaven's.
static func _temple_wings(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis) -> void:
	var g: int = q.g
	for side in [-1.0, 1.0]:
		var root := at + tilt * Vector3(side * 0.19, 0.012, 0.035)
		var face := tilt * Vector3(side, 0.1, 0.3).normalized()
		for k in 4:
			var a := deg_to_rad(68.0 - 24.0 * k)
			var dir := tilt * Vector3(side * (0.34 + 0.05 * k), sin(a), -cos(a)).normalized()
			var tone: Color = q.trim if g == 12 else (GearFinish.feather(Color("8fc8ee")) if g == 17 else q.plate)
			var tip: Color = (q.trim as Color).lightened(0.2) if g == 12 else GearFinish.tag(Color.WHITE, tone.a)
			P.tress(b, root + tilt * Vector3(side * 0.004, 0.0, -0.012 * k), dir, face, [0.18, 0.17, 0.142, 0.105][k] * (1.0 if g < 18 else 0.92), 0.06, tone.darkened(0.06), tip, 0.2 * side, 0.12, {"rim": null if g == 12 else q.trim, "edge": 0.2, "taper": 0.62, "crease": 0.2})
		K.boss(b, root + face * 0.004, tilt * Basis(Vector3.UP, side * 1.3), 0.026, 0.014, q.trim, 10)
		P.stone(b, P.on(root + face * 0.014, tilt * Basis(Vector3.UP, side * 1.3)), Vector2.ZERO, Vector3(0.011, 0.011, 0.01), q.gem, q.trim)


## The two great horns of the Infernal Sovereign.
static func _horns(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis) -> void:
	for side in [-1.0, 1.0]:
		var path := Tailor.curve([at + tilt * Vector3(side * 0.172, 0.018, 0.05), at + tilt * Vector3(side * 0.25, 0.034, 0.07), at + tilt * Vector3(side * 0.31, 0.12, 0.05), at + tilt * Vector3(side * 0.29, 0.23, 0.0), at + tilt * Vector3(side * 0.235, 0.31, -0.02)], 3)
		var radii := []
		for k in path.size():
			radii.append(0.034 * (1.0 - pow(float(k) / (path.size() - 1), 1.7)) + 0.001)
		Tailor.horn(b, path, radii, [GearFinish.metal(Color("2a0810")), GearFinish.metal(Color("7a0f1c")), q.trim, (q.trim as Color).lightened(0.3)], false, 8)
		for k in [1, 4]:
			K.arc(b, path[k], Basis.looking_at(((path[k + 1] as Vector3) - path[k]).normalized(), Vector3.UP), float(radii[k]) * 1.02, 0.014, 0.006, -180.0, 180.0, q.trim, 10)


## The red mane along the crown of the head, from the brow to the nape.
static func _crest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var tall: float = K.step(g, [[4, 0.06], [6, 0.072], [7, 0.085], [9, 0.105], [10, 0.105], [11, 0.1], [12, 0.12], [13, 0.12], [15, 0.15], [19, 0.17]])
	var n := 14 if g < 9 else 16
	var line := []
	for k in n + 1:
		var u := float(k) / n
		var a := deg_to_rad(lerpf(44.0, 196.0 if not q.fire else 172.0, u))
		var up := Vector3(0, sin(a), cos(a))
		line.append([Vector3(0, 0.155 + sin(a) * 0.184, cos(a) * 0.184 - 0.012), up, tall * (0.42 + 0.58 * sin(PI * pow(u, 0.62))) * (1.0 - 0.3 * u)])
	var red: Color = GearFinish.feather(q.cape)
	var root := red.darkened(0.3)
	var tip := red.lightened(0.12)
	if q.fire:
		root = q.mane
		tip = q.tip
	P.crest(b, line, 0.036 if not q.fire else 0.05, root, tip, 0.7, 0.26 if not q.fire else 0.42)
	if q.fire:
		# A mane, not a plate: a lower crest of flame leans out on either side, so the
		# helm has a body from behind too, where the play camera stands.
		for side: float in [-1.0, 1.0]:
			var flank := []
			for k in range(1, line.size() - 1):
				var lean := ((line[k][1] as Vector3) + Vector3(side * 0.95, 0, 0)).normalized()
				flank.append([(line[k][0] as Vector3) + Vector3(side * 0.036, -0.004, 0), lean, float(line[k][2]) * 0.66])
			P.crest(b, flank, 0.034, Color("a80f14"), root, 1.0, 0.52, Vector3(1, -side * 0.95, 0).normalized())
	var ridge := []
	var radii := []
	for q2 in line:
		ridge.append((q2[0] as Vector3) + (q2[1] as Vector3) * 0.002)
		radii.append(0.011)
	Tailor.horn(b, ridge, radii, [(q.trim as Color).lightened(0.05), q.trim], false, 5)


# --- The legs --------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	if g <= 1:
		var hide := LEATHER.lightened(0.05)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.008, 0.066, 0.07, 0), Vector4(-0.012, 0.074, 0.078, 0), Vector4(-0.038, 0.068, 0.072, 0), Vector4(-0.1, 0.06, 0.066, 0.002)], [hide.lightened(0.14), hide.lightened(0.05), hide.darkened(0.2), hide.darkened(0.1)], -180.0, 180.0, 12)
		for y in [-0.05, -0.08]:
			K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(y, 0.0695, 0.0735, 0.0005), Vector4(y - 0.011, 0.0685, 0.0725, 0.0005)], [hide.darkened(0.4), hide.darkened(0.45)], -180.0, 180.0, 12)
		if g == 1:
			P.framed(b, P.on(Vector3(0, -0.044, 0.07), Basis.IDENTITY, 0.07), K.outline([Vector2(0, 0.05), Vector2(0.034, 0.04), Vector2(0.03, -0.036), Vector2(0, -0.05)], 1), 0.006, 0.008, trim, plate)
		return
	var big: float = K.step(g, [[2, 0.0], [4, 0.003], [9, 0.006], [13, 0.008], [19, 0.01]])
	# The greave: a flared top, a waisted shin with a keel, a rolled foot.
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.014, 0.072 + big, 0.077 + big, 0.002), Vector4(-0.002, 0.075 + big, 0.081 + big, 0.002), Vector4(-0.008, 0.07 + big, 0.076 + big, 0.002), Vector4(-0.008, 0.069 + big, 0.075 + big, 0.002), Vector4(-0.045, 0.064 + big, 0.071 + big, 0.002), Vector4(-0.092, 0.059 + big, 0.066 + big, 0.002), Vector4(-0.092, 0.063 + big, 0.07 + big, 0.002), Vector4(-0.1, 0.066 + big, 0.074 + big, 0.002), Vector4(-0.112, 0.064 + big, 0.072 + big, 0.002)],
		[trim, trim.lightened(0.12), trim.darkened(0.12), plate.lightened(0.1), plate, plate.darkened(0.12), trim, trim.lightened(0.1), trim.darkened(0.18)], -140.0 if g < 9 else -180.0, 140.0 if g < 9 else 180.0, 10 if g < 9 else 13, [[0.0, -0.05, 16.0, 0.06, 0.009]])
	if g < 4:
		return
	# The knee: a pointed cop standing over the greave, the lion's mask on it from the stars on.
	var knee := P.on(Vector3(0, 0.012, 0.078 + big), Basis(Vector3.RIGHT, -0.08), 0.07)
	var shape := K.outline([Vector2(0, 0.064), Vector2(0.022, 0.034), Vector2(0.048, 0.03), Vector2(0.044, -0.012), Vector2(0.022, -0.036), Vector2(0, -0.054)], 1)
	match g:
		10, 17, 18: shape = K.outline([Vector2(0, 0.07), Vector2(0.03, 0.044), Vector2(0.046, 0.008), Vector2(0.03, -0.026), Vector2(0, -0.05)], 2)
		11: shape = K.outline([Vector2(0, 0.076), Vector2(0.024, 0.03), Vector2(0.054, 0.02), Vector2(0.03, -0.024), Vector2(0, -0.062)])
		15, 19: shape = K.outline([Vector2(0, 0.086), Vector2(0.014, 0.05), Vector2(0.034, 0.066), Vector2(0.034, 0.034), Vector2(0.056, 0.032), Vector2(0.044, -0.012), Vector2(0.024, -0.034), Vector2(0, -0.056)])
	P.framed(b, knee, P.sized(shape, 1.0 if g < 10 else 1.1), 0.007, 0.01, trim, plate if g < 9 else (q.enamel as Color), Vector2(0, 0.006))
	if g < 9:
		P.stone(b, knee, Vector2(0, 0.006), Vector3(0.009, 0.011, 0.017), q.gem, trim)
	else:
		P.lion(b, knee.call(Vector3(0, 0.008, 0.01)), Basis(Vector3.RIGHT, -0.08), 0.026, q, {"mane": 0})
	# Fins, leaves, feathers or flames sweeping back off the knee.
	var fins: int = K.step(g, [[4, 0], [9, 1], [10, 2], [14, 0], [15, 3], [17, 3], [18, 2], [19, 3]])
	for side in [-1.0, 1.0]:
		for k in fins:
			var tone: Color = trim
			var end: Color = trim.lightened(0.15)
			var rim: Variant = null
			if q.fire:
				tone = q.mane; end = q.tip
			elif g == 17:
				tone = GearFinish.feather(Color("8fc8ee")); end = GearFinish.feather(Color.WHITE); rim = trim
			elif g in [10, 13]:
				tone = q.enamel if g == 10 else q.plate; end = (tone as Color).lightened(0.1); rim = trim
			P.tress(b, Vector3(side * (0.066 + big), -0.004 - 0.026 * k, 0.012), Vector3(side * 0.62, 0.7 - 0.3 * k, -0.72).normalized(), Vector3(side * 0.85, 0.0, 0.5).normalized(), (0.1 - 0.012 * k) * (1.0 if g < 15 else 1.16), 0.042, tone, end, 0.3 * side, 0.0, {"rim": rim, "taper": 1.1 if q.fire else 0.75, "rows": 3, "glow": q.fire and k == 1})


## The shoe on the foot (the Foot bone's frame): leather, then plate with a pointed toe.
static func _shoe(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	if g < 4:
		var hide := LEATHER.lightened(0.05)
		F.shoe(b, side, hide, q.plate, hide.darkened(0.3) if g < 2 else GearFinish.metal(Color("8a919a")), {"lite": g < 2})
		return
	F.shoe(b, side, q.plate, (q.plate as Color).lightened(0.1) if g < 9 else q.enamel, q.trim, {"toe": 0.012, "sole": (q.dark as Color).lerp(LEATHER, 0.3)})


static func _ring(b: Dictionary, q: Dictionary) -> void:
	K.finger_ring(b, 0.022, 0.005, q.trim)
	if int(q.g) >= 9:
		for side in [-1.0, 1.0]:
			for k in 2:
				P.tress(b, Vector3(side * 0.006, 0.0, 0.025), Vector3(side * (1.0 - 0.45 * k), 0.25 + 0.75 * k, 0.1).normalized(), Vector3.BACK, 0.019, 0.01, q.trim, (q.trim as Color).lightened(0.2), 0.25 * side, 0.0, {"rows": 2})
	P.stone(b, P.on(Vector3(0, 0, 0.026), Basis.IDENTITY), Vector2.ZERO, Vector3(0.0095, 0.0115, 0.01), q.gem, q.trim)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	# A chain over the mane or gorget and a gem in the lion's crown.
	var z := 0.012 if g < 9 else 0.026
	var y := 0.0 if g < 9 else 0.022
	var chain := Tailor.curve([Vector3(-0.08, 0.104, 0.066 + z), Vector3(-0.044, 0.066 + y * 0.6, 0.108 + z), Vector3(0, 0.05 + y, 0.12 + z), Vector3(0.044, 0.066 + y * 0.6, 0.108 + z), Vector3(0.08, 0.104, 0.066 + z)], 2)
	Tailor.horn(b, chain, [0.0052, 0.0044, 0.0052, 0.0044, 0.0052, 0.0044, 0.0052, 0.0044, 0.0052], [(q.trim as Color).lightened(0.1), q.trim], false, 5)
	if g >= 9:
		for side in [-1.0, 1.0]:
			P.stone(b, P.on(Vector3(side * 0.03, 0.058 + y, 0.118 + z), Basis(Vector3.UP, side * 0.4)), Vector2.ZERO, Vector3(0.0055, 0.0055, 0.007), q.gem, q.trim)
	mark(b, Vector3(0, 0.048 + y, 0.122 + z), Basis.IDENTITY, 0.017 + 0.0003 * g, q.trim)
	P.stone(b, P.on(Vector3(0, 0.038 + y, 0.127 + z), Basis.IDENTITY), Vector2.ZERO, Vector3(0.0085, 0.01, 0.009) * (1.0 + 0.015 * g), q.gem, q.trim, "drop")
