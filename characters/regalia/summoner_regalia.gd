extends RefCounted
## The summoner's regalia: shaman-noble of the spirit forest, crowned in antlers and cloaked
## in fur, feather and silk. Every tier walks with another spirit: the woodland child's
## twigs, the ram, the fox's friend, the white stag's champion; the living grove, the frost
## wolf's own hood, the elk of the sun, the night raven; the temple's lyre-horned oracle; the
## fox of the Spectral Moon with its five tails, the deer of Moon Mist, heaven's moon stag,
## and for the Chatur the Naga King of the ocean.

const R := preload("res://characters/regalia/robe_kit.gd")
const M := preload("res://characters/regalia/mage_regalia.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const I := Basis.IDENTITY
const HEAD := Vector3(0, 0.208, 0.0)
const BROW := Vector2(0.192, 0.186)
## The designs, in the ladder's order.
enum {TWIG, RAM, FOX, STAG, GROVE, WOLF, ELK, RAVEN, ORACLE, SPECTRE, MIST, MOONSTAG, NAGA}


static func design(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return [0, 0, 0, 1, 1, 1, 2, 2, 2, 3][clampi(rank - Regalia.PLAIN, 0, 9)]
	return [GROVE, WOLF, ELK, RAVEN, SPECTRE, MIST, MOONSTAG, NAGA, ORACLE, SPECTRE][rank]


## The cloths, furs and metals of a rank: main (the coat), deep, pale (the silk beneath),
## second (its accent), band, lining, metal, steel, gem, gem2, fur (its root), tip, bone.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var g := design(rank)
	var F := GearFinish
	var q := {"g": g, "rank": rank, "metal": Color("e2a136"), "steel": Color("b9c6da"), "gem2": Color("ffb45a")}
	if g <= STAG:
		var cloth: Color = p.cloth
		var t := rank - Regalia.PLAIN
		q.main = _rich(cloth.lerp(Color("1f6f5c"), [0.5, 0.3, 0.6, 0.85][g]), [0.32, 0.6, 0.66, 0.72][g], [0.42, 0.46, 0.44, 0.46][g])
		q.deep = _rich(cloth.lerp(Color("0f3a38"), 0.7), 0.6, 0.24)
		q.pale = [Color("efe2c4"), Color("f1e4c8"), Color("f4ead2"), Color("fbf4e2")][g]
		q.second = [Color("7a5230"), Color("a8552c"), Color("a8482c"), Color("3f9a84")][g]
		q.metal = [Color("a9743e"), Color("a9743e"), Color("b98446"), Color("c08c46"), Color("d09a40"), Color("d8a040"), Color("dba33c"), Color("dfa53a"), Color("e2a83a"), Color("e6aa38")][t]
		q.gem = [Color("ffab3f"), Color("ff8a3a"), Color("34c4ea"), Color("33e0b4")][g]
		q.gem2 = q.gem
		q.fur = [Color("5c3c24"), Color("74482a"), Color("8c8478"), Color("b8ac96")][g]
		q.tip = [Color("b08656"), Color("d8b07c"), Color("f2ece0"), Color("ffffff")][g]
		q.bone = [Color("8a6038"), Color("e6d3a4"), Color("efe0bc"), Color("fbf5e6")][g]
		if g == STAG:
			q.merge({"main": Color("ece2ca"), "deep": Color("0d463f"), "pale": Color("23786a"), "second": Color("23786a")}, true)
		return _tag(q, F.CLOTH if g < 2 else F.SATIN, F.BROCADE if g >= 2 else (F.CLOTH if g == 0 else F.SATIN))
	match g:
		GROVE:
			q.merge({"main": Color("1c6a48"), "deep": Color("10342c"), "pale": Color("f4ecd0"), "second": Color("6aa52e"), "metal": Color("e6a63a"), "gem": Color("3be08a"), "gem2": Color("ff9ac8"), "fur": Color("8a6a3c"), "tip": Color("ecdcb0"), "bone": Color("a87a48")}, true)
		WOLF:
			q.merge({"main": Color("2c5a9c"), "deep": Color("15294e"), "pale": Color("e4f0fc"), "second": Color("78aede"), "metal": Color("a8c4e4"), "gem": Color("36c2ff"), "gem2": Color("b8f0ff"), "fur": Color("90a8c8"), "tip": Color("ffffff"), "bone": Color("eef6ff")}, true)
		ELK:
			q.merge({"main": Color("1f5a86"), "deep": Color("132c4c"), "pale": Color("fff0d4"), "second": Color("d8791e"), "metal": Color("eaa838"), "gem": Color("ffa52a"), "gem2": Color("52ccff"), "fur": Color("a8642c"), "tip": Color("ffe2ac"), "bone": Color("f2cc80")}, true)
		RAVEN:
			q.merge({"main": Color("3c2266"), "deep": Color("150b28"), "pale": Color("d8c4f0"), "second": Color("7a2f9e"), "metal": Color("cf9238"), "gem": Color("c85cff"), "gem2": Color("ff6aa8"), "fur": Color("1c1430"), "tip": Color("7f5cc4"), "bone": Color("2e2244")}, true)
		ORACLE:
			q.merge({"main": Color("f4eedf"), "deep": Color("14605a"), "pale": Color("ffffff"), "second": Color("c23a34"), "metal": Color("e6b95c"), "gem": Color("ff6a4a"), "gem2": Color("4ae0c0"), "fur": Color("e6d8bc"), "tip": Color("ffffff"), "bone": Color("f0c868")}, true)
		SPECTRE:
			q.merge({"main": Color("145a68"), "deep": Color("0a222e"), "pale": Color("c8fbff"), "second": Color("2fa8bc"), "metal": Color("b4d0da"), "gem": Color("3fe6ff"), "gem2": Color("a8f8ff"), "fur": Color("3f9cb0"), "tip": Color("eaffff"), "bone": Color("9af0fa")}, true)
		MIST:
			q.merge({"main": Color("7d8fe0"), "deep": Color("44519e"), "pale": Color("fbfbff"), "second": Color("c4b0f4"), "metal": Color("dbe2f4"), "gem": Color("5ab8ff"), "gem2": Color("ffb0e4"), "fur": Color("b0bcec"), "tip": Color("ffffff"), "bone": Color("eef0ff")}, true)
		MOONSTAG:
			q.merge({"main": Color("fffaf0"), "deep": Color("1d8a74"), "pale": Color("ffffff"), "second": Color("a8e0cc"), "metal": Color("f0c878"), "gem": Color("1fc094"), "gem2": Color("fff0c8"), "fur": Color("ead8b4"), "tip": Color("ffffff"), "bone": Color("fff2cc")}, true)
		NAGA:
			q.merge({"main": Color("0f8a7a"), "deep": Color("05323c"), "pale": Color("d8fbf0"), "second": Color("14b89c"), "metal": Color("f4ae2c"), "gem": Color("42ffd8"), "gem2": Color("ff5a48"), "fur": Color("0a6a60"), "tip": Color("6af0d4"), "bone": Color("ffd25a")}, true)
	return _tag(q, F.PEARL if g == MOONSTAG else F.SATIN, F.BROCADE)


static func _rich(c: Color, s: float, v: float) -> Color:
	return Color.from_hsv(c.h, maxf(c.s, s), minf(c.v, v))


static func _tag(q: Dictionary, cloth: float, band: float) -> Dictionary:
	var g: int = q.g
	q.main = GearFinish.tag(q.main, cloth)
	q.pale = GearFinish.tag(q.pale, GearFinish.PEARL if g == MOONSTAG else (GearFinish.SATIN if g >= 1 else GearFinish.CLOTH))
	q.second = GearFinish.tag(q.second, GearFinish.CLOTH if g == 0 else GearFinish.SATIN)
	q.band = GearFinish.tag(q.deep, band)
	q.lining = GearFinish.tag((q.deep as Color).darkened(0.1), GearFinish.CLOTH)
	q.deep = GearFinish.tag(q.deep, GearFinish.CLOTH if g == 0 else GearFinish.SATIN)
	q.metal = GearFinish.metal(q.metal)
	q.steel = GearFinish.metal(q.steel)
	q.gem = GearFinish.gem(q.gem)
	q.gem2 = GearFinish.gem(q.gem2)
	q.fur = GearFinish.tag(q.fur, GearFinish.FEATHER if g == RAVEN else GearFinish.CLOTH)
	q.tip = GearFinish.tag(q.tip, GearFinish.FEATHER if g == RAVEN else GearFinish.CLOTH)
	q.hide = GearFinish.scale(q.main)
	if g in [ELK, ORACLE]:
		q.bone = GearFinish.metal(q.bone)
	elif g == SPECTRE:
		q.bone = GearFinish.gem(q.bone)
	elif g in [MIST, MOONSTAG]:
		q.bone = GearFinish.pearl(q.bone)
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _pauldron(b, q, side)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


# --- Emblems ---------------------------------------------------------------------------

## The shaman's sign: a stone between two little antlers, a moon beneath.
static func _totem(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, stone := true) -> void:
	for s: float in [-1.0, 1.0]:
		var line := Tailor.curve([Vector3(s * 0.1, -0.15, 0), Vector3(s * 0.62, 0.1, 0), Vector3(s * 0.72, 0.62, 0), Vector3(s * 0.4, 1.05, 0)], 3)
		var path := []
		var widths := []
		for i in line.size():
			path.append(at + basis * (line[i] as Vector3) * r)
			widths.append(r * 0.12 * (1.0 - 0.8 * float(i) / (line.size() - 1)))
		R.strap(b, path, basis.z, widths, r * 0.1, q.metal, null, false)
		var tine: Vector3 = path[4]
		R.strap(b, [tine, tine + basis * Vector3(s * 0.26, 0.16, 0) * r, tine + basis * Vector3(s * 0.4, 0.44, 0) * r], basis.z, [r * 0.09, r * 0.075, r * 0.01], r * 0.09, q.metal, null, false)
	R.crescent(b, at - basis.y * r * 0.12, basis, r * 0.5, 0.5, 120.0, r * 0.1, q.metal, null, false, 9)
	if stone:
		R.stone(b, at + basis * Vector3(0, 0.02, 0.05) * r, basis, Vector3(r * 0.5, r * 0.62, r * 0.24), q.gem, null, "drop", 8)


## A feather standing along the basis' +y: dark at the quill, its tip in another colour.
static func _plume(b: Dictionary, at: Vector3, basis: Basis, h: float, w: float, root: Color, tip: Color, quill: Color, kick := 0.0, sway := 0.0) -> void:
	root = GearFinish.feather(root)
	tip = GearFinish.feather(tip)
	R.leaf(b, at, basis, h, w, "leaf", root, [root, root, tip], kick, 0.16, sway, 0.0, 3, 0.28, root.darkened(0.15))
	R.strap(b, [at + basis * Vector3(0, 0, w * 0.17), at + basis * Vector3(sway * 0.2, h * 0.45, w * 0.18 + kick * 0.2), at + basis * Vector3(sway * 0.7, h * 0.84, w * 0.06 + kick * 0.7)], basis.z, [w * 0.055, w * 0.045, w * 0.01], w * 0.04, quill, null, false)


## A tongue of spirit fire, cut like a jewel.
static func _fire(b: Dictionary, at: Vector3, basis: Basis, h: float, q: Dictionary, sway := 0.0) -> void:
	R.leaf(b, at, basis, h, h * 0.46, "flame", q.gem, [q.gem, q.gem2, q.gem2], 0.0, 0.3, sway, 0.0, 4, 0.3, q.gem)


# --- Crowns ----------------------------------------------------------------------------

static func _helm(b: Dictionary, q: Dictionary) -> void:
	var t := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	match int(q.g):
		TWIG: _crown_twig(b, q, t)
		RAM: _crown_ram(b, q, t)
		FOX: _crown_fox(b, q, t)
		STAG: _crown_stag(b, q, t)
		GROVE: _crown_grove(b, q, t)
		WOLF: _crown_wolf(b, q, t)
		ELK: _crown_elk(b, q, t)
		RAVEN: _crown_raven(b, q, t)
		ORACLE: _crown_oracle(b, q, t)
		SPECTRE: _crown_spectre(b, q, t)
		MIST: _crown_mist(b, q, t)
		MOONSTAG: _crown_moonstag(b, q, t)
		NAGA: _crown_naga(b, q, t)


## The band round the brow every crown is built on, a plate rising over the forehead.
static func _browband(b: Dictionary, q: Dictionary, t: Basis, high: float, rim: Color, field: Color, plate := 0.0) -> void:
	R.girdle(b, HEAD, t, BROW, high, rim, field, 24, 0.009)
	if plate > 0.0:
		for k in 5:
			var deg := (k - 2) * 21.0
			var tall := plate * [0.52, 0.76, 1.0, 0.76, 0.52][k] as float
			R.leaf(b, HEAD + t * Vector3(sin(deg_to_rad(deg)) * (BROW.x + 0.01), high * 0.2, cos(deg_to_rad(deg)) * (BROW.y + 0.01)), t * R.turned(deg, -6.0), tall, 0.066, "flame", rim, [rim, field] if k != 2 else [rim, rim], 0.0, 0.14, 0.0, 0.0, 3, 0.24, rim)


## A child of the woods: two forked twigs in leaf, tied on with a thong.
static func _crown_twig(b: Dictionary, q: Dictionary, t: Basis) -> void:
	R.girdle(b, HEAD, t, BROW, 0.026, (q.second as Color).darkened(0.2), q.second, 22, 0.007)
	var bark := Color("7c5433")
	for s: float in [-1.0, 1.0]:
		var path := R.antler(b, HEAD + t * Vector3(s * 0.13, 0.008, 0.1), I, s, 0.15, [Vector3(0, 0, 0), Vector3(0.3, 0.4, 0.02), Vector3(0.38, 0.85, -0.05), Vector3(0.7, 1.25, -0.02)], [[0.45, Vector3(1.0, 0.5, 0.2), 0.5]], 0.017, [bark.darkened(0.2), bark, bark.lightened(0.1)], 6)
		for k in 3:
			var at: Vector3 = path[[5, 7, 9][k]]
			R.leaf(b, at, R.spun(s * [70.0, -40.0, 10.0][k]) * Basis(Vector3.UP, 0.2 * s), 0.075, 0.04, "leaf", Color("3f7a3c"), [Color("5fa548"), Color("a4d060")], 0.01, 0.2, 0.0, 0.004, 3, 0.14, Color("4f9040"))
	var knot := HEAD + t * Vector3(0, 0.0, BROW.y + 0.012)
	R.stone(b, knot, t, Vector3(0.03, 0.036, 0.016), q.gem, q.metal, "drop")
	for k in 2:
		_plume(b, HEAD + t * Vector3(0.198, 0.0, -0.03 - 0.02 * k), Basis(Vector3.UP, 1.1) * R.spun(150.0 - 22.0 * k), 0.15 - 0.02 * k, 0.05, q.pale, GearFinish.feather(q.second), Color("caa878"))


## The ram: horns curled round the ears, ringed in bronze, a tuft of wool behind.
static func _crown_ram(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_browband(b, q, t, 0.036, q.metal, q.band)
	R.fur(b, HEAD + t * Vector3(0, 0.02, -0.01), BROW * 1.0, 11, 70.0, 290.0, 34.0, 0.075, 0.075, q.fur, q.tip, 0.0, 0.4)
	for s: float in [-1.0, 1.0]:
		var line := [Vector3(s * 0.15, 0.245, 0.04), Vector3(s * 0.225, 0.325, -0.015), Vector3(s * 0.31, 0.29, -0.07), Vector3(s * 0.32, 0.175, -0.05), Vector3(s * 0.265, 0.115, 0.02), Vector3(s * 0.24, 0.165, 0.07), Vector3(s * 0.275, 0.215, 0.06)]
		var path := Tailor.curve(line, 3)
		var radii := []
		for i in path.size():
			radii.append(0.05 * pow(1.0 - float(i) / path.size(), 0.72) * (1.0 + 0.07 * (i % 2)))
		R.tube(b, path, radii, [(q.bone as Color).darkened(0.4), (q.bone as Color).darkened(0.12), q.bone, (q.bone as Color).lightened(0.3)], 9)
		for i in [2, 6]:
			var along: Vector3 = ((path[i + 1] as Vector3) - (path[i - 1] as Vector3)).normalized()
			var x := along.cross(Vector3.BACK).normalized()
			R.band(b, path[i], Basis(x, along, x.cross(along)), Vector2(radii[i], radii[i]), [[0.012, 0.001], [0.0, 0.008], [-0.012, 0.001]], [q.metal, q.metal, q.metal], 10)
	var brow := HEAD + t * Vector3(0, 0.004, BROW.y + 0.012)
	R.leaf(b, brow - t.y * 0.022, t, 0.075, 0.062, "shield", q.metal, [q.metal, q.metal], 0.0, 0.16, 0.0, 0.0, 4, 0.22)
	R.stone(b, brow + t * Vector3(0, 0.008, 0.012), t, Vector3(0.028, 0.034, 0.015), q.gem, q.metal, "drop")


## The fox's friend: long antelope horns, its mask pushed up on the brow, a crest of
## feathers.
static func _crown_fox(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_browband(b, q, t, 0.04, q.metal, q.band)
	for k in 5:
		var deg := 180.0 + (k - 2) * 24.0
		_plume(b, HEAD + t * R.turned(deg) * Vector3(0, 0.0, 0.188), t * R.turned(deg, 14.0), 0.21 - 0.022 * absf(k - 2.0), 0.072, GearFinish.feather(q.second) if k % 2 == 0 else GearFinish.feather(q.main), GearFinish.feather(q.pale), q.metal, 0.03)
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([HEAD + Vector3(s * 0.135, 0.03, 0.07), HEAD + Vector3(s * 0.2, 0.13, 0.03), HEAD + Vector3(s * 0.25, 0.24, -0.06), HEAD + Vector3(s * 0.225, 0.35, -0.11)], 4)
		var radii := []
		for i in path.size():
			radii.append(0.036 * pow(1.0 - float(i) / path.size(), 0.8) * (1.0 + 0.09 * (i % 2)))
		R.tube(b, path, radii, [(q.bone as Color).darkened(0.45), (q.bone as Color).darkened(0.1), q.bone], 8)
	R.mask(b, HEAD + Vector3(0, 0.092, 0.165), Basis(Vector3.RIGHT, -0.34), 0.115, GearFinish.pearl(Color("fbf6ea")), q.second, q.metal, q.gem)


## The white stag's champion: broad ivory antlers tipped in gold, beads swinging from them.
static func _crown_stag(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_browband(b, q, t, 0.04, q.metal, q.band, 0.1)
	R.fur(b, HEAD + t * Vector3(0, 0.022, -0.01), BROW * 1.0, 13, 62.0, 298.0, 40.0, 0.08, 0.075, q.fur, q.tip)
	for s: float in [-1.0, 1.0]:
		_stag_antler(b, HEAD + Vector3(s * 0.14, 0.03, 0.03), s, 0.31, 0.03, [(q.bone as Color).darkened(0.25), q.bone, q.bone, q.metal], 3)
		R.beads(b, HEAD + Vector3(s * 0.235, 0.17, 0.01), HEAD + Vector3(s * 0.225, 0.02, 0.02), -0.02, 4, 0.013, [q.gem, q.metal])
	var brow := HEAD + t * Vector3(0, 0.022, BROW.y + 0.024)
	R.stone(b, brow, t, Vector3(0.036, 0.05, 0.02), q.gem, q.metal, "drop", 10)


## A royal stag's antler.
static func _stag_antler(b: Dictionary, root: Vector3, s: float, size: float, thick: float, ramp: Array, tines := 4) -> Array:
	return R.antler(b, root, I, s, size, [Vector3(0, 0, 0), Vector3(0.34, 0.22, -0.1), Vector3(0.66, 0.6, -0.16), Vector3(0.62, 1.02, -0.06), Vector3(0.36, 1.3, 0.08)],
		[[0.14, Vector3(0.3, 0.6, 1.0), 0.3], [0.42, Vector3(1.0, 0.45, 0.35), 0.4], [0.62, Vector3(1.0, 0.75, 0.0), 0.4], [0.8, Vector3(0.75, 1.0, -0.2), 0.3]].slice(0, tines), thick, ramp, 8)


## ★50: the antlers live: a wide bough on either side, in leaf and in blossom.
static func _crown_grove(b: Dictionary, q: Dictionary, t: Basis) -> void:
	R.girdle(b, HEAD, t, BROW, 0.036, q.metal, q.band, 24, 0.009)
	var green := [GearFinish.satin(Color("2f8a3e")), GearFinish.satin(Color("9ad04a"))]
	# A garland of broad leaves on the band.
	for k in 11:
		var deg := (k - 5) * 32.0
		if absf(deg) < 12.0:
			continue
		R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.006, 0.196), t * R.turned(deg, -20.0) * R.spun(22.0 * (1.0 if deg > 0.0 else -1.0)), 0.092, 0.062, "leaf", q.metal if k % 2 == 0 else green[0], green, 0.0, 0.2, 0.0, 0.006, 3, 0.16, green[0])
	for s: float in [-1.0, 1.0]:
		var path := R.antler(b, HEAD + Vector3(s * 0.14, 0.03, 0.03), I, s, 0.3, [Vector3(0, 0, 0), Vector3(0.4, 0.26, -0.04), Vector3(0.72, 0.55, -0.12), Vector3(0.8, 0.98, -0.08), Vector3(0.62, 1.32, 0.0)],
			[[0.36, Vector3(-0.15, 1.0, 0.2), 0.42], [0.62, Vector3(1.0, 0.6, 0.0), 0.36], [0.8, Vector3(-0.8, 1.0, 0.0), 0.26]], 0.034, [(q.bone as Color).darkened(0.35), q.bone, (q.bone as Color).lightened(0.15), (q.bone as Color).lightened(0.25)], 7)
		R.leaf(b, (path[4] as Vector3) + Vector3(-s * 0.018, 0.13, 0.01), R.spun(-s * 8.0), 0.1, 0.058, "leaf", green[0], green, 0.012, 0.2, 0.0, 0.006, 3, 0.14, green[0])
		for k in 6:
			var at: Vector3 = path[[4, 6, 8, 9, 11, 12][k]]
			R.leaf(b, at, R.spun(s * [100.0, -14.0, 120.0, 40.0, 84.0, -4.0][k]) * Basis(Vector3.UP, 0.25 * s), 0.1 - 0.004 * k, 0.058, "leaf", green[0], green, 0.012, 0.2, 0.0, 0.006, 3, 0.14, green[0])
		_blossom(b, (path[5] as Vector3) + Vector3(0, 0.012, 0.03), R.turned(s * 18.0, -14.0), 0.046, q)
	var brow := HEAD + t * Vector3(0, 0.0, BROW.y + 0.012)
	R.leaf(b, brow - t.y * 0.02, t, 0.12, 0.085, "leaf", q.metal, [q.metal, q.second], 0.0, 0.16, 0.0, 0.006, 4, 0.2, q.metal)
	R.stone(b, brow + t * Vector3(0, 0.016, 0.014), t, Vector3(0.036, 0.05, 0.02), q.gem, q.metal, "drop", 10)


static func _blossom(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary) -> void:
	for k in 5:
		R.leaf(b, at, basis * R.spun(72.0 * k) * Basis(Vector3.RIGHT, 0.35), r, r * 0.86, "round", GearFinish.satin(Color("fff4f8")), [GearFinish.satin(Color("ff8ac0")), GearFinish.satin(Color("fff0f6"))], 0.0, 0.2, 0.0, 0.0, 2, 0.12)
	R.stone(b, at + basis.z * r * 0.14, basis, Vector3(r * 0.5, r * 0.5, r * 0.28), GearFinish.gem(Color("ffc83a")), null, "oval", 7)


## ★100: the frost wolf's own head, worn as a hood, its muzzle over the brow.
static func _crown_wolf(b: Dictionary, q: Dictionary, t: Basis) -> void:
	# Long behind, cut high over the brow: the face stays open.
	var back := func(d: float) -> float: return 0.2 * pow(maxf(0.0, -cos(deg_to_rad(d)) * 0.62 + 0.38), 1.2) - 0.062 * pow(maxf(0.0, cos(deg_to_rad(d))), 0.8)
	var cap := R.cut(Vector3(0, 0, -0.004), [Vector4(0.39, 0.02, 0.02, -0.02), Vector4(0.374, 0.118, 0.116, -0.016), Vector4(0.306, 0.206, 0.203, -0.009), Vector4(0.215, 0.23, 0.219, -0.004)], -180.0, 180.0, 0, 0.0, back)
	R.cloth(b, cap, [[0.0, q.fur], [0.5, (q.fur as Color).lerp(q.tip, 0.55)], [1.0, q.tip]], 24, 4, q.lining, 0.0, 0.5)
	R.fringe(b, cap, 0.9, 20, 0.072, 0.082, (q.fur as Color).lerp(q.tip, 0.4), q.tip, 16.0)
	# Behind, the pelt lies in locks to either side of a dark mane down its middle.
	for row in 3:
		for k in 5 - row:
			var seat := R.seat(cap, 180.0 + (k - 2.0 + 0.5 * row) * 27.0, 0.74 - 0.17 * row, 0.004)
			var mid := absf(k - 2.0 + 0.5 * row) < 0.6
			R.lock(b, seat.origin, seat.basis * Basis(Vector3.RIGHT, -0.24), 0.13, 0.085, q.main if mid else q.fur, q.second if mid else q.tip, 0.0, 0.01 * (k - 2.0))
	# The muzzle, its brows and a shut jaw's teeth along the rim.
	var skull := HEAD + Vector3(0, 0.112, 0.128)
	var look := Basis(Vector3.RIGHT, 0.24)
	D.hull(b, skull, look, [[-0.6, 0.72, 0.5, 0.1, -0.34], [-0.1, 0.66, 0.46, 0.06, -0.3], [0.32, 0.42, 0.24, 0.0, -0.26], [0.78, 0.3, 0.14, -0.04, -0.24], [1.02, 0.2, 0.06, -0.06, -0.2], [1.08, 0.02, -0.04, -0.08, -0.12]], 0.13, (q.fur as Color).lerp(q.tip, 0.75), q.tip)
	R.stone(b, skull + look * Vector3(0, 0.0, 0.142), look * Basis(Vector3.RIGHT, -0.3), Vector3(0.036, 0.028, 0.02), Color("1c2436"), null, "oval", 7)
	for s: float in [-1.0, 1.0]:
		R.stone(b, skull + look * Vector3(s * 0.052, 0.034, 0.042), look * Basis(Vector3.UP, s * 0.72) * Basis(Vector3.RIGHT, -0.55) * R.spun(s * 66.0), Vector3(0.022, 0.05, 0.012), q.gem, Color("2a3a5c"), "leaf")
		for k in 2:
			R.lock(b, skull + look * Vector3(s * (0.05 + 0.02 * k), 0.066 - 0.012 * k, 0.04 - 0.03 * k), look * Basis(Vector3.UP, s * 0.5) * R.spun(s * -115.0), 0.085, 0.05, q.fur, q.tip, 0.02)
		R.tube(b, [skull + look * Vector3(s * 0.034, -0.03, 0.098), skull + look * Vector3(s * 0.034, -0.052, 0.104), skull + look * Vector3(s * 0.031, -0.078, 0.1)], [0.0085, 0.007, 0.0008], [q.bone, q.bone], 5)
		# Ears, tufted, ringed in silver.
		var turn := R.turned(s * 24.0, -8.0) * R.spun(s * 13.0)
		var root := HEAD + Vector3(s * 0.112, 0.12, 0.0)
		R.leaf(b, root, turn, 0.17, 0.115, "point", q.tip, [(q.fur as Color).lerp(q.tip, 0.4), q.tip], 0.0, 0.26, s * 0.012, 0.0, 4, 0.2, q.fur)
		R.leaf(b, root + turn * Vector3(0, 0.02, 0.03), turn, 0.115, 0.06, "point", q.fur, [q.main, q.second], 0.0, 0.2, s * 0.01, 0.0, 3, 0.16)
		R.ring(b, root + turn * Vector3(s * 0.034, 0.05, 0.02), turn, 0.017, 0.0045, 0.004, q.metal, null, true, 10)
		R.drop(b, HEAD + Vector3(s * 0.222, -0.02, 0.06), 0.06, q.gem, q.metal)
	# Shards of ice for a mane.
	for k in 4:
		Weaver.crystal(b, HEAD + Vector3(0, 0.155 - 0.006 * k * k, 0.03 - 0.058 * k), Basis(Vector3.RIGHT, -0.12 - 0.36 * k), [0.05, 0.06, 0.055, 0.045][k], [0.11, 0.17, 0.15, 0.11][k], q.gem if k % 2 == 1 else q.gem2, false, 6, 0.4)


## ★150: the elk of the sun: palms of beaten gold, the sun between them.
static func _crown_elk(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_browband(b, q, t, 0.044, q.metal, q.band, 0.105)
	R.fur(b, HEAD + t * Vector3(0, 0.026, -0.01), BROW * 1.0, 13, 62.0, 298.0, 42.0, 0.08, 0.075, q.fur, q.tip)
	for s: float in [-1.0, 1.0]:
		var root := HEAD + Vector3(s * 0.14, 0.03, 0.02)
		var hub := root + Vector3(s * 0.15, 0.12, -0.03)
		R.tube(b, Tailor.curve([root, root + Vector3(s * 0.08, 0.04, 0.0), hub], 3), [0.034, 0.033, 0.032, 0.031, 0.03, 0.031, 0.034], [(q.metal as Color).darkened(0.15), q.metal], 8)
		var turn := R.turned(s * -16.0, -8.0)
		for k in 5:
			var a: float = [-34.0, -4.0, 26.0, 56.0, 88.0][k]
			var way := turn * R.spun(s * a)
			R.leaf(b, hub - way.y * 0.03 + turn.z * 0.004 * k, way, [0.2, 0.27, 0.28, 0.24, 0.17][k], [0.075, 0.09, 0.094, 0.088, 0.07][k], "flame", q.metal, [q.metal, q.metal] if k % 2 == 1 else [q.metal, q.second], 0.02, 0.12, s * 0.03, 0.006, 4, 0.22, q.metal)
		R.stone(b, hub + turn * Vector3(s * 0.01, 0.02, 0.03), turn, Vector3(0.044, 0.044, 0.022), q.gem2, q.metal)
		# A bell under each palm.
		_bell(b, hub + Vector3(s * 0.04, -0.03, 0.01), 0.07, q)
	# The sun rises behind the crown.
	var sun := HEAD + Vector3(0, 0.15, -0.14)
	R.ring(b, sun, I, 0.19, 0.022, 0.016, q.metal, q.second, true, 28)
	for k in 11:
		var turn := R.spun((k - 5) * 27.0)
		R.leaf(b, sun + turn * Vector3(0, 0.2, 0), turn, 0.15 if k % 2 == 1 else 0.09, 0.06 if k % 2 == 1 else 0.05, "flame", q.metal, [q.metal, q.metal] if k % 2 == 1 else [q.second, q.second], 0.0, 0.2, 0.0, 0.004, 3, 0.2, q.metal)
	for face in 2:
		R.stone(b, sun + Vector3(0, 0.19, 0.012 - 0.024 * face), R.turned(180.0 * face), Vector3(0.07, 0.07, 0.034), q.gem, q.metal, "oval", 10)
	R.stone(b, HEAD + t * Vector3(0, 0.024, BROW.y + 0.024), t, Vector3(0.038, 0.052, 0.022), q.gem, q.metal, "drop", 10)


static func _bell(b: Dictionary, at: Vector3, h: float, q: Dictionary) -> void:
	R.lathe(b, at, I, [[0.0, h * 0.06, q.metal], [-h * 0.18, h * 0.24, q.metal], [-h * 0.55, h * 0.3, q.metal], [-h * 0.75, h * 0.44, q.metal], [-h * 0.8, h * 0.3, q.metal]], 8)
	R.ball(b, at - Vector3(0, h * 0.86, 0), h * 0.13, [q.gem], 6, 4)


## ★200: the night raven: its beak over the brow, a fan of long black plumes, thin dark
## antlers through them.
static func _crown_raven(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_browband(b, q, t, 0.044, q.metal, q.band)
	for k in 9:
		var deg := (k - 4) * 21.0
		var turn := Basis(Vector3.RIGHT, -0.24) * R.spun(deg)
		var long := 0.36 - 0.022 * absf(k - 4.0)
		_plume(b, HEAD + Vector3(sin(deg_to_rad(deg)) * 0.09, 0.03, -0.1 - 0.006 * (k % 2)), turn, long, 0.098, q.fur, q.tip if k % 2 == 0 else GearFinish.feather(q.second), q.metal, -0.03)
		if k % 2 == 0:
			R.stone(b, HEAD + Vector3(sin(deg_to_rad(deg)) * 0.09, 0.03, -0.1) + turn * Vector3(0, long * 0.74, -0.002), turn, Vector3(0.03, 0.044, 0.016), q.gem, q.metal, "leaf")
	for s: float in [-1.0, 1.0]:
		_stag_antler(b, HEAD + Vector3(s * 0.14, 0.03, 0.04), s, 0.31, 0.027, [q.bone, q.bone, (q.bone as Color).lightened(0.12), q.metal], 3)
	# The mask of the raven: a hooked beak in black and gold.
	var root := HEAD + Vector3(0, 0.075, 0.16)
	var look := Basis(Vector3.RIGHT, 0.12)
	D.hull(b, root, look, [[-0.7, 0.66, 0.4, 0.06, -0.36], [-0.1, 0.6, 0.42, 0.06, -0.32], [0.24, 0.36, 0.3, 0.02, -0.22]], 0.12, q.fur, q.fur)
	D.hull(b, root, look, [[0.2, 0.34, 0.27, 0.0, -0.22], [0.55, 0.22, 0.2, -0.02, -0.2], [0.9, 0.12, 0.05, -0.12, -0.26], [1.08, 0.02, -0.16, -0.24, -0.34]], 0.12, q.metal, q.metal)
	for s: float in [-1.0, 1.0]:
		R.stone(b, root + look * Vector3(s * 0.052, 0.02, 0.026), look * Basis(Vector3.UP, s * 0.95) * Basis(Vector3.RIGHT, -0.2), Vector3(0.034, 0.034, 0.02), q.gem, q.metal)
		for k in 3:
			R.lock(b, root + look * Vector3(s * (0.04 + 0.018 * k), 0.036 - 0.014 * k, 0.0), look * Basis(Vector3.UP, s * 0.7) * R.spun(s * (-128.0 + 22.0 * k)), 0.115, 0.05, q.fur, q.tip, 0.03)


## เทพ: the oracle: lyre horns of slim gold holding a sun, red cords and bells at the ears.
static func _crown_oracle(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_browband(b, q, t, 0.04, q.metal, q.second, 0.12)
	for s: float in [-1.0, 1.0]:
		R.antler(b, HEAD + Vector3(s * 0.12, 0.04, 0.02), I, s, 0.32, [Vector3(0, 0, 0), Vector3(0.42, 0.3, -0.06), Vector3(0.52, 0.72, -0.1), Vector3(0.2, 1.06, -0.06), Vector3(0.34, 1.34, 0.02)], [[0.36, Vector3(1.0, 0.7, 0.2), 0.34], [0.62, Vector3(1.0, 0.7, 0.0), 0.3]], 0.024, [q.metal, q.metal], 7)
		var ear := HEAD + Vector3(s * 0.212, 0.0, 0.02)
		_rosette(b, ear, R.turned(s * 90.0), 0.052, q)
		_bell(b, ear + Vector3(s * 0.012, -0.045, 0.0), 0.05, q)
		R.sash(b, Tailor.curve([ear + Vector3(s * 0.008, -0.02, -0.03), ear + Vector3(s * 0.03, -0.13, -0.05), ear + Vector3(s * 0.012, -0.24, -0.07), ear + Vector3(s * 0.04, -0.35, -0.08)], 3), Vector3(0, 0, 1), 0.046, [q.second, q.second, q.pale], q.metal, 1.2, Vector3(s, 0, 0))
	# The horns close on a moon, the sun held in it.
	var sun := HEAD + Vector3(0, 0.235, -0.015)
	R.crescent(b, sun, I, 0.142, 0.36, 100.0, 0.018, q.metal, q.second, true, 18)
	for face in 2:
		R.stone(b, sun + Vector3(0, 0.012, 0), R.turned(180.0 * face), Vector3(0.12, 0.12, 0.05), q.gem, q.metal, "oval", 12)
	for k in 3:
		var turn := R.spun((k - 1) * 34.0)
		R.leaf(b, sun + turn * Vector3(0, 0.078, 0), turn, 0.09 if k == 1 else 0.06, 0.036, "flame", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 3, 0.2, q.metal)
	R.stone(b, HEAD + t * Vector3(0, 0.026, BROW.y + 0.024), t, Vector3(0.036, 0.05, 0.02), q.gem, q.metal, "drop", 10)


## A flower of knotted cord, a stone in its heart.
static func _rosette(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary) -> void:
	for k in 6:
		R.leaf(b, at, basis * R.spun(60.0 * k), r, r * 0.8, "round", q.metal, [q.second, q.second], 0.0, 0.2, 0.0, 0.0, 3, 0.2)
	R.stone(b, at + basis.z * r * 0.12, basis, Vector3(r * 0.66, r * 0.66, r * 0.3), q.gem, q.metal, "oval", 8)


## ★250, Spectral Moon: the ghost fox's great mask, antlers of clear spirit-glass, a slim
## moon of silver open round a ring of moonlight, and fox fire adrift.
static func _crown_spectre(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_browband(b, q, t, 0.042, q.metal, q.band)
	R.fur(b, HEAD + t * Vector3(0, 0.024, -0.01), BROW * 1.0, 13, 62.0, 298.0, 44.0, 0.09, 0.08, q.fur, q.tip)
	# The moon is open: the head and the hair are seen through it, before and behind.
	var moon := HEAD + Vector3(0, 0.215, -0.11)
	for face in 2:
		var s := 1.0 - 2.0 * face
		R.crescent(b, moon, R.turned(180.0 * face) * R.spun(s * -52.0), 0.2, 0.32, 84.0, 0.028, q.metal, GearFinish.pearl(Color("bdf6ff")), false, 20)
	Weaver.ring(b, moon, I, 0.182, 0.0075, Color("8ff6ff"), true, 0.0, 360.0, 24)
	R.ball(b, moon + R.spun(-52.0) * Vector3(0, 0.15, 0), 0.034, [GearFinish.pearl(Color("eafcff"))], 9, 6)
	for s: float in [-1.0, 1.0]:
		_stag_antler(b, HEAD + Vector3(s * 0.145, 0.04, 0.04), s, 0.34, 0.034, [q.metal, q.gem, q.bone, GearFinish.gem(Color("f2ffff"))], 4)
		_fire(b, moon + R.spun(s * 27.0) * Vector3(0, 0.19, 0), R.spun(s * 22.0), 0.12, q, s * 0.02)
		R.drop(b, HEAD + Vector3(s * 0.216, 0.0, 0.03), 0.075, q.gem, q.metal)
	_fire(b, moon + Vector3(0, 0.185, 0), I, 0.17, q)
	R.mask(b, HEAD + Vector3(0, 0.1, 0.168), Basis(Vector3.RIGHT, -0.32), 0.135, GearFinish.pearl(Color("eafcff")), q.main, q.metal, q.gem)


## ★350, Moon Mist: antlers that curl away into cloud, a little moon caught between them.
static func _crown_mist(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_browband(b, q, t, 0.036, q.metal, q.main)
	var pearl := GearFinish.pearl(q.pale)
	# A bank of cloud round the back of the head.
	for k in 7:
		var deg := 180.0 + (k - 3) * 31.0
		var big := k % 2 == 1
		R.scroll(b, HEAD + t * R.turned(deg) * Vector3(0, 0.03 if big else 0.018, 0.2), t * R.turned(deg, -10.0), 0.058 if big else 0.046, 1.4, 0.016, 0.018, pearl, null, -100.0, 1.0 if k < 4 else -1.0, false, 11)
	for s: float in [-1.0, 1.0]:
		var path := R.antler(b, HEAD + Vector3(s * 0.14, 0.03, 0.04), I, s, 0.33, [Vector3(0, 0, 0), Vector3(0.36, 0.26, -0.08), Vector3(0.66, 0.6, -0.14), Vector3(0.6, 0.98, -0.1)], [], 0.036, [(q.main as Color), q.second, q.bone, q.bone], 8)
		# Three curls where its tines would be.
		for e in [[4, 0.066, 60.0, 1.0], [7, 0.076, 30.0, 1.0], [9, 0.105, -30.0, 1.0]]:
			var at: Vector3 = path[e[0]]
			var r: float = e[1]
			var way: Vector3 = R.spun(s * float(e[2])).y
			for face in 2:
				var turn := R.turned(180.0 * face)
				R.scroll(b, at + way * r * 0.9 + turn.z * 0.002, turn, r, 1.3, r * 0.26, r * 0.24, pearl if int(e[0]) != 7 else q.bone, null, 180.0 + float(e[2]) * (1.0 if face == 0 else -1.0) * s * s, s * (1.0 if face == 0 else -1.0), false, 13)
		R.drop(b, HEAD + Vector3(s * 0.214, -0.004, 0.03), 0.075, q.gem, q.metal)
	var moon := HEAD + Vector3(0, 0.25, -0.05)
	R.crescent(b, moon, R.spun(-16.0), 0.135, 0.42, 84.0, 0.02, q.metal, q.main, true, 18)
	R.ball(b, moon + Vector3(0.0, 0.03, 0), 0.058, [pearl, pearl, q.gem2], 12, 7)
	var brow := HEAD + t * Vector3(0, 0.0, BROW.y + 0.012)
	for s: float in [-1.0, 1.0]:
		R.scroll(b, brow + t * Vector3(s * 0.046, 0.014, -0.004), t * R.turned(s * 14.0), 0.036, 1.3, 0.01, 0.012, pearl, null, 90.0 , -s, false, 11)
	R.stone(b, brow + t * Vector3(0, 0.014, 0.008), t, Vector3(0.038, 0.054, 0.022), q.gem, q.metal, "drop", 10)


## ★500: heaven's moon stag: great antlers of white gold in jade leaf, pearls hung between
## them, the full moon's halo behind.
static func _crown_moonstag(b: Dictionary, q: Dictionary, t: Basis) -> void:
	var pearl := GearFinish.pearl(Color("ffffff"))
	_browband(b, q, t, 0.036, q.metal, q.second, 0.115)
	var jade := [GearFinish.satin(Color("128a6c")), GearFinish.satin(Color("7fe0b8"))]
	var moon := HEAD + Vector3(0, 0.215, -0.135)
	R.ring(b, moon, I, 0.225, 0.02, 0.014, q.metal, pearl, true, 26)
	for k in 9:
		var turn := R.spun((k - 4) * 33.0)
		R.leaf(b, moon + turn * Vector3(0, 0.24, 0), turn, 0.1 if k % 2 == 0 else 0.066, 0.062 if k % 2 == 0 else 0.045, "leaf", q.metal, [pearl, pearl] if k % 2 == 0 else jade, 0.0, 0.18, 0.0, 0.004, 3, 0.2, q.metal)
	for s: float in [-1.0, 1.0]:
		var path := _stag_antler(b, HEAD + Vector3(s * 0.14, 0.035, 0.045), s, 0.37, 0.036, [q.metal, q.bone, q.bone, q.metal], 4)
		for k in 4:
			var at: Vector3 = path[[3, 5, 8, 11][k]]
			R.leaf(b, at, R.spun(s * [118.0, 20.0, 104.0, 66.0][k]) * Basis(Vector3.UP, 0.2 * s), 0.085 - 0.006 * k, 0.046, "leaf", q.metal, jade, 0.012, 0.2, 0.0, 0.005, 3, 0.18, jade[0])
		R.beads(b, (path[4] as Vector3) + Vector3(0, -0.02, 0.0), HEAD + Vector3(s * 0.216, 0.02, 0.05), 0.0, 5, 0.013, [pearl, q.gem])
		R.drop(b, HEAD + Vector3(s * 0.216, 0.0, 0.05), 0.075, q.gem, q.metal)
	R.stone(b, HEAD + t * Vector3(0, 0.026, BROW.y + 0.024), t, Vector3(0.04, 0.056, 0.024), q.gem, q.metal, "drop", 10)
	Weaver.star(b, HEAD + Vector3(0, 0.44, -0.08), I, 0.044, 8, q.metal, false, 0.34, 0.3, 1.5)


## One of the king's nagas: a scaled neck, a fanged head, a crest of gold flame.
static func naga(b: Dictionary, points: Array, look: Vector3, r: float, q: Dictionary, crest := 1.0, steps := 3) -> void:
	var path := Tailor.curve(points, steps)
	var last := path.size() - 1
	var pts := []
	var cols := []
	var norms := []
	var way := look.normalized()
	for i in path.size():
		var u := float(i) / last
		var along: Vector3 = ((path[mini(i + 1, last)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var front := (way - along * way.dot(along)).normalized()
		var x := along.cross(front)
		var thick := r * (1.0 + 0.35 * sin(PI * clampf(u * 1.2 - 0.2, 0.0, 1.0)))
		var line := []
		var tint := []
		var norm := []
		for e in [[0, 1], [38, 1], [38, 0], [90, 0], [180, 0], [270, 0], [322, 0], [322, 1], [360, 1]]:
			var a := deg_to_rad(e[0])
			var d := front * cos(a) + x * sin(a)
			line.append((path[i] as Vector3) + d * thick)
			tint.append((q.pale as Color).lerp(q.second, 0.34 * (i % 2)) if int(e[1]) == 1 else (q.hide as Color).darkened(0.12 * absf(sin(a))))
			norm.append(d)
		pts.append(line)
		cols.append(tint)
		norms.append(norm)
	R.sew(b, pts, cols, norms)
	var at: Vector3 = path[last]
	var x := Vector3.UP.cross(way).normalized()
	var face := Basis(x, way.cross(x), way)
	var s := r * 2.9
	D.hull(b, at, face, [[-0.42, 0.34, 0.4, 0.08, -0.32], [-0.05, 0.46, 0.5, 0.1, -0.3], [0.34, 0.32, 0.34, 0.06, -0.16], [0.72, 0.26, 0.24, 0.04, -0.1], [0.94, 0.12, 0.3, 0.1, -0.02]], s, q.hide, q.metal)
	D.hull(b, at + face * Vector3(0, -0.24, 0) * s, face * Basis(Vector3.RIGHT, 0.5), [[-0.1, 0.28, 0.06, -0.02, -0.12], [0.66, 0.12, 0.03, -0.01, -0.06]], s, q.gem2, q.metal)
	R.leaf(b, at + face * Vector3(0, 0.26, 0.02) * s, face * Basis(Vector3.RIGHT, -0.3), 1.6 * s * crest, 0.74 * s, "flame", q.metal, [q.metal, q.second], -0.2 * s, 0.2, 0.0, 0.0, 4, 0.28, q.metal)
	for e: float in [-1.0, 1.0]:
		R.leaf(b, at + face * Vector3(e * 0.3, 0.1, -0.14) * s, face * Basis(Vector3.UP, e * 0.4) * R.spun(e * 62.0), 0.8 * s * crest, 0.4 * s, "flame", q.metal, [q.metal, q.second], -0.1 * s, 0.2, 0.0, 0.0, 3, 0.28, q.metal)
		R.stone(b, at + face * Vector3(e * 0.34, 0.26, 0.2) * s, face * Basis(Vector3.UP, e * 0.9), Vector3(0.2, 0.2, 0.09) * s, q.gem2, q.metal, "oval", 6)


## Chatur, the Ocean Naga King: a tiered crown of gold before the hood of his five nagas.
static func _crown_naga(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_browband(b, q, t, 0.05, q.metal, q.band, 0.14)
	# The hood behind: one shield of scales edged in gold, the five rising from it.
	R.leaf(b, HEAD + Vector3(0, -0.05, -0.15), Basis(Vector3.RIGHT, -0.05), 0.33, 0.54, "leaf", q.metal, [q.deep, q.hide, q.hide], 0.03, 0.1, 0.0, 0.0, 6, 0.1, q.deep)
	for k in 5:
		var u := (k - 2) / 2.0
		var a := u * 1.12
		var wide := sin(a) * (0.36 - 0.03 * absf(u))
		var high := cos(a) * 0.215 + 0.04 * absf(u)
		var tip := HEAD + Vector3(wide, high + 0.02, -0.05 if k != 2 else -0.07)
		naga(b, [HEAD + Vector3(u * 0.13, 0.02, -0.13), HEAD + Vector3(wide * 0.7 + u * 0.04, high * 0.56 + 0.02, -0.14), tip], Vector3(u * 0.55, -0.16, 1.0), 0.044 if k == 2 else 0.036, q, 0.62)
	# The crown itself: one ring of gold over the other, closing on a low spire.
	var low := R.cut(HEAD, [Vector4(0.15, 0.09, 0.09, 0), Vector4(0.125, 0.135, 0.13, 0), Vector4(0.07, 0.18, 0.174, 0), Vector4(0.015, 0.197, 0.191, 0)], -180.0, 180.0, 0, 0.0, Callable(), t)
	R.cloth(b, low, [[0.0, q.main], [1.0, q.deep]], 18, 3, null, 0.0)
	R.band(b, HEAD + t * Vector3(0, 0.112, 0), t, Vector2(0.148, 0.143), [[0.012, -0.002], [0.0, 0.011], [-0.012, 0.0]], [q.metal, q.metal, q.metal], 16)
	R.lathe(b, HEAD + t * Vector3(0, 0.15, 0), t, [[0.085, 0.002, q.metal], [0.05, 0.014, q.metal], [0.04, 0.034, q.metal], [0.028, 0.022, q.metal], [0.012, 0.06, q.metal], [-0.008, 0.094, q.metal]], 9)
	R.stone(b, HEAD + t * Vector3(0, 0.03, BROW.y + 0.026), t, Vector3(0.048, 0.066, 0.028), q.gem, q.metal, "drop", 10)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			R.leaf(b, HEAD + t * Vector3(s * 0.204, -0.012, 0.03 - 0.05 * k), t * R.turned(s * 72.0) * R.spun(s * -14.0), 0.17 - 0.03 * k, 0.075, "flame", q.metal, [q.metal, q.second], 0.05, 0.2, 0.0, 0.0, 4, 0.26, q.metal)
		R.drop(b, HEAD + Vector3(s * 0.216, -0.01, 0.04), 0.085, q.gem, q.metal)


# --- The body --------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	M._bodice(b, _vest(q), q.pale if g != RAVEN else q.second, q.main if g not in [SPECTRE, NAGA] else (q.deep if g == SPECTRE else q.hide), 22.0)
	if g == TWIG:
		M._tails(b, q.pale, q.main, 22.0)
	match g:
		TWIG: _body_twig(b, q)
		RAM: _body_ram(b, q)
		FOX: _body_fox(b, q)
		STAG: _body_stag(b, q)
		GROVE: _body_grove(b, q)
		WOLF: _body_wolf(b, q)
		ELK: _body_elk(b, q)
		RAVEN: _body_raven(b, q)
		ORACLE: _body_oracle(b, q)
		SPECTRE: _body_spectre(b, q)
		MIST: _body_mist(b, q)
		MOONSTAG: _body_moonstag(b, q)
		NAGA: _body_naga(b, q)


static func _vest(q: Dictionary) -> Dictionary:
	return {"g": maxi(int(q.g), 1), "metal": q.metal if int(q.g) > 0 else q.second, "main": q.main}


## The great ruff: two rows of fur round the shoulders, thinner under the chin.
static func _ruff(b: Dictionary, q: Dictionary, long: float, rows := 2, n := 15, gap := 20.0) -> void:
	var reach := func(d: float) -> float: return long * (1.0 - 0.34 * pow(maxf(0.0, cos(deg_to_rad(d))), 2.0))
	var yoke := R.cut(Vector3(0, 0, -0.008), [Vector4(0.112, 0.058, 0.058, 0), Vector4(0.088, 0.1, 0.084, 0), Vector4(0.03, 0.162, 0.13, 0)], gap, 360.0 - gap)
	R.cloth(b, yoke, [[0.0, q.fur], [1.0, q.fur]], 16, 2, null, 0.0)
	R.fur(b, Vector3(0, 0.07, -0.008), Vector2(0.122, 0.1), n, gap, 360.0 - gap, 40.0, reach, 0.082, q.fur, q.tip, -0.01)
	if rows > 1:
		R.fur(b, Vector3(0, 0.108, -0.01), Vector2(0.082, 0.074), n - 4, gap + 4.0, 356.0 - gap, 56.0, func(d: float) -> float: return 0.8 * float(reach.call(d)), 0.076, (q.fur as Color).lerp(q.tip, 0.3), q.tip, -0.012, 1.3)


static func _clasp(b: Dictionary, q: Dictionary, at := Vector3(0, 0.054, 0.132), r := 0.034) -> void:
	R.ring(b, at, I, r, r * 0.2, r * 0.24, q.metal, null, false, 16)
	R.stone(b, at, I, Vector3(r * 1.5, r * 1.5, r * 0.5), q.gem, null, "oval", 10)


## A cloak from the shoulders, bordered, its band brocaded, the shaman's sign on it.
static func _cloak(b: Dictionary, q: Dictionary, c: Dictionary, n: int, tints: Array, inner: Color, rows := 4, sign_at := 0.52, sign_r := 0.06) -> void:
	R.cloth(b, c, tints, n, rows, inner, 0.22)
	R.border(b, c, 0.95, 1.015, q.metal, 0.0065, n)
	R.edges(b, c, 0.014, q.metal, 0.005, 5)
	if sign_r > 0.0:
		var s := R.seat(c, 180.0, sign_at, 0.01)
		_totem(b, s.origin, s.basis, sign_r, q)


static func _body_twig(b: Dictionary, q: Dictionary) -> void:
	# A hide poncho cut in points, laced at the throat, a scrap of fur for a collar.
	var m := M._mantle(q, 0.005, Vector2(0.172, 0.146), 14.0, func(d: float) -> float: return 0.045 * absf(sin(deg_to_rad(d * 4.0))), 0, 0.0)
	R.cloth(b, m, [[0.0, (q.second as Color).darkened(0.15)], [0.8, q.second], [1.0, (q.second as Color).lightened(0.12)]], 32, 3)
	R.border(b, m, 0.8, 0.86, q.pale, 0.003, 32)
	R.fur(b, Vector3(0, 0.1, -0.008), Vector2(0.09, 0.078), 11, 30.0, 330.0, 50.0, 0.06, 0.07, q.fur, q.tip)
	for s: float in [-1.0, 1.0]:
		R.tube(b, [Vector3(s * 0.052, 0.074, 0.098), Vector3(s * 0.022, 0.056, 0.118), Vector3(s * 0.004, 0.022, 0.124)], [0.008, 0.012, 0.001], [Color("f0e2bc"), Color("f0e2bc")], 6)


static func _body_ram(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.33, 0.232, 0.234, 54.0, 8, 0.011, func(d: float) -> float: return 0.02 * absf(sin(deg_to_rad(d * 5.0))))
	_cloak(b, q, c, 24, [[0.0, q.main], [0.8, q.main], [0.8, q.band], [1.0, q.band]], q.second, 4, 0.5, 0.05)
	_ruff(b, q, 0.092, 1)
	_lapels(b, q, q.second)
	_toggles(b, q, 3)


## Two lapels crossing from the shoulders to the waist.
static func _lapels(b: Dictionary, q: Dictionary, field: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var line := [Vector3(s * 0.066, 0.088, 0.074), Vector3(s * 0.05, 0.03, 0.12), Vector3(s * 0.016, -0.04, 0.13 + 0.002 * s), Vector3(-s * 0.014, -0.1, 0.128)]
		R.strap(b, Tailor.curve(line, 2), Vector3(s * 0.3, 0.05, 1), [0.012, 0.015, 0.0165, 0.017, 0.017, 0.016, 0.015], 0.006, q.metal, field, false)


## Bone toggles on loops of cord.
static func _toggles(b: Dictionary, q: Dictionary, n: int) -> void:
	for k in n:
		var at := Vector3(0, 0.0 - 0.036 * k, 0.139)
		R.tube(b, [at + Vector3(-0.024, 0.003, -0.002), at, at + Vector3(0.024, -0.003, -0.002)], [0.0035, 0.0075, 0.0035], [q.bone, q.bone], 6)


static func _body_fox(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.4, 0.245, 0.225, 54.0, 9, 0.012, func(d: float) -> float: return 0.05 * maxf(0.0, -cos(deg_to_rad(d))))
	_cloak(b, q, c, 26, [[0.0, q.main], [0.8, q.main], [0.8, q.band], [1.0, q.band]], q.second, 4, 0.55, 0.058)
	# A capelet of russet feathers under the white ruff.
	R.petals(b, Vector3(0, 0.086, -0.008), Vector2(0.108, 0.092), 12, 24.0, 336.0, 34.0, 0.165, 0.082, "leaf", GearFinish.feather(q.second), [GearFinish.feather(q.second), GearFinish.feather(q.second), GearFinish.feather(q.pale)], 0.02, 0.14, 0.0, 4, 0.24)
	_ruff(b, q, 0.078, 1, 13)
	_lapels(b, q, q.band)
	_clasp(b, q)


static func _body_stag(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.455, 0.275, 0.26, 56.0, 9, 0.013, func(d: float) -> float: return 0.024 * absf(sin(deg_to_rad(d * 4.5))))
	_cloak(b, q, c, 28, [[0.0, q.main], [0.55, q.main], [0.8, q.deep], [0.8, q.band], [1.0, q.band]], q.second, 4, 0.52, 0.072)
	_ruff(b, q, 0.105, 2)
	_lapels(b, q, q.band)
	_clasp(b, q, Vector3(0, 0.04, 0.142), 0.036)
	R.beads(b, Vector3(-0.09, 0.062, 0.112), Vector3(0.09, 0.062, 0.112), 0.062, 9, 0.0105, [q.gem, q.bone])


static func _body_grove(b: Dictionary, q: Dictionary) -> void:
	var green := [GearFinish.satin(Color("1f7a3c")), GearFinish.satin(Color("8cc83e"))]
	var c := M._back(0.45, 0.28, 0.27, 56.0, 9, 0.013, func(d: float) -> float: return 0.06 * pow(absf(cos(deg_to_rad(d * 4.5))), 1.5) - 0.035)
	_cloak(b, q, c, 30, [[0.0, q.main], [0.78, q.main], [0.78, q.band], [1.0, q.band]], q.second, 4, 0.56, 0.072)
	# A mantle of leaves as long as a hand, moss-coloured fur over them.
	R.petals(b, Vector3(0, 0.076, -0.008), Vector2(0.118, 0.098), 11, 22.0, 338.0, 42.0, 0.17, 0.115, "leaf", q.metal, green, 0.024, 0.18, 0.006, 4, 0.14, green[0])
	R.petals(b, Vector3(0, 0.096, -0.008), Vector2(0.09, 0.08), 10, 14.0, 346.0, 54.0, 0.115, 0.09, "leaf", green[1], [green[1], green[0]], 0.02, 0.18, 0.005, 4, 0.14)
	R.fur(b, Vector3(0, 0.118, -0.01), Vector2(0.072, 0.066), 9, 40.0, 320.0, 60.0, 0.062, 0.062, q.fur, q.tip)
	_lapels(b, q, q.second)
	_totem(b, Vector3(0, 0.026, 0.142), Basis(Vector3.RIGHT, -0.08), 0.044, q)


static func _body_wolf(b: Dictionary, q: Dictionary) -> void:
	# The pelt itself for a cloak: thick white fur in three falls over blue silk.
	var c := M._back(0.45, 0.282, 0.288, 58.0, 9, 0.014, func(d: float) -> float: return 0.05 * maxf(0.0, -cos(deg_to_rad(d * 3.0))) )
	R.cloth(b, c, [[0.0, q.main], [0.6, q.deep], [0.86, q.second], [1.0, q.pale]], 30, 5, q.second)
	R.border(b, c, 0.955, 1.015, q.metal, 0.0065, 30)
	R.edges(b, c, 0.014, q.metal, 0.005, 5)
	var pelt := R.cut(Vector3(0, 0, -0.016), [Vector4(0.1, 0.1, 0.086, 0), Vector4(0.0, 0.17, 0.15, 0), Vector4(-0.12, 0.17, 0.185, 0), Vector4(-0.24, 0.1, 0.22, 0)], 126.0, 234.0, 0, 0.0)
	R.cloth(b, pelt, [[0.0, q.fur], [1.0, q.tip]], 12, 3, null, 0.0)
	R.fringe(b, pelt, 0.95, 8, 0.1, 0.085, (q.fur as Color).lerp(q.tip, 0.5), q.tip, 14.0)
	R.fringe(b, pelt, 0.55, 9, 0.12, 0.085, q.fur, q.tip, 14.0)
	_ruff(b, q, 0.12, 2, 16, 16.0)
	_lapels(b, q, q.second)
	# Two paws knotted over the breast.
	for s: float in [-1.0, 1.0]:
		R.tube(b, Tailor.curve([Vector3(s * 0.1, 0.075, 0.09), Vector3(s * 0.055, 0.045, 0.135), Vector3(s * 0.028, -0.012, 0.15)], 3), [0.026, 0.026, 0.025, 0.024, 0.024, 0.026, 0.02], [q.fur, q.tip, q.tip], 7)
		for k in 3:
			R.tube(b, [Vector3(s * 0.028 + (k - 1) * 0.0125, -0.018, 0.162), Vector3(s * 0.028 + (k - 1) * 0.0135, -0.036, 0.164)], [0.0055, 0.0006], [q.gem2, q.gem], 5)
	_clasp(b, q, Vector3(0, 0.048, 0.146), 0.03)


static func _body_elk(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.48, 0.3, 0.285, 58.0, 9, 0.014, func(d: float) -> float: return 0.03 * absf(cos(deg_to_rad(d * 4.5))))
	_cloak(b, q, c, 30, [[0.0, q.main], [0.5, q.deep], [0.78, q.deep], [0.78, q.band], [1.0, q.band]], q.second, 4, 0.66, 0.05)
	# A short second cape of long sun-coloured feathers.
	for row in 2:
		var n := 9 - row
		for k in n:
			var deg := 180.0 + (k - (n - 1) * 0.5) * 13.5
			var s := R.seat(c, deg, 0.34 - 0.17 * row, 0.012 + 0.006 * row)
			_plume(b, s.origin, s.basis * R.spun(180.0) * Basis(Vector3.UP, 0.0), 0.2, 0.082, GearFinish.feather(q.second), GearFinish.feather(q.pale) if (k + row) % 2 == 0 else GearFinish.feather(q.metal), q.metal)
	_ruff(b, q, 0.112, 2)
	_lapels(b, q, q.band)
	# The sun on the breast.
	var heart := Vector3(0, 0.022, 0.142)
	R.ring(b, heart, I, 0.04, 0.009, 0.012, q.metal, q.band, false, 18)
	for k in 8:
		var turn := R.spun(45.0 * k)
		R.leaf(b, heart + turn * Vector3(0, 0.044, 0), turn, 0.034, 0.02, "flame", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 2)
	R.stone(b, heart, I, Vector3(0.056, 0.056, 0.024), q.gem, null, "oval", 10)


static func _body_raven(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.5, 0.31, 0.3, 58.0, 9, 0.013, func(d: float) -> float: return 0.07 * pow(absf(cos(deg_to_rad(d * 4.5))), 1.3) - 0.04)
	_cloak(b, q, c, 32, [[0.0, q.main], [0.4, q.deep], [0.72, q.deep], [0.72, q.second], [0.79, q.second], [0.79, q.band], [1.0, q.band]], q.second, 4, 0.6, 0.066)
	# Black plumes shingled down to the waist, each eye a stone.
	for row in 2:
		var n := 9 - 2 * row
		for k in n:
			var deg := 180.0 + (k - (n - 1) * 0.5) * 15.0
			var s := R.seat(c, deg, 0.36 - 0.18 * row, 0.012 + 0.007 * row)
			_plume(b, s.origin, s.basis * R.spun(180.0), 0.19, 0.088, q.fur, q.tip, q.metal)
	R.petals(b, Vector3(0, 0.084, -0.008), Vector2(0.106, 0.092), 12, 18.0, 342.0, 44.0, 0.16, 0.09, "leaf", q.fur, [q.fur, q.fur, q.tip], -0.02, 0.16, 0.0, 4, 0.24, q.deep)
	R.petals(b, Vector3(0, 0.104, -0.01), Vector2(0.08, 0.072), 9, 30.0, 330.0, 74.0, 0.115, 0.076, "leaf", q.fur, [q.fur, GearFinish.feather(q.second)], -0.03, 0.16, 0.0, 4, 0.24, q.deep)
	_lapels(b, q, q.band)
	_totem(b, Vector3(0, 0.022, 0.144), Basis(Vector3.RIGHT, -0.08), 0.05, q)


static func _body_oracle(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.44, 0.272, 0.272, 52.0, 8, 0.012)
	_cloak(b, q, c, 26, [[0.0, q.main], [0.82, q.main], [0.82, q.band], [1.0, q.band]], q.second, 4, 0.5, 0.072)
	# A stole over the shoulders, red cords knotted on the breast.
	var m := M._mantle(q, 0.03, Vector2(0.196, 0.168), 20.0, func(d: float) -> float: return 0.03 * maxf(0.0, -cos(deg_to_rad(d))))
	R.cloth(b, m, [[0.0, q.main], [0.72, q.main], [0.72, q.band], [1.0, q.band]], 32, 3)
	R.border(b, m, 0.93, 1.03, q.metal, 0.006, 32)
	R.border(b, m, 0.69, 0.75, q.metal, 0.004, 32)
	R.edges(b, m, 0.012, q.metal, 0.005, 4)
	R.fur(b, Vector3(0, 0.104, -0.01), Vector2(0.086, 0.076), 13, 30.0, 330.0, 54.0, 0.07, 0.07, q.fur, q.tip)
	_lapels(b, q, q.second)
	var knot := Vector3(0, 0.03, 0.146)
	for s: float in [-1.0, 1.0]:
		R.ring(b, knot + Vector3(s * 0.034, 0.002, 0), R.turned(s * 16.0), 0.024, 0.006, 0.007, q.second, null, false, 12)
		R.tassel(b, knot + Vector3(s * 0.018, -0.03, 0.002), 0.075, q.second, q.metal)
	R.stone(b, knot + Vector3(0, 0, 0.004), I, Vector3(0.034, 0.034, 0.018), q.gem, q.metal)


static func _body_spectre(b: Dictionary, q: Dictionary) -> void:
	# The cloak ends at the hip: below it the five tails are the train.
	var c := M._back(0.3, 0.235, 0.21, 58.0, 9, 0.013, func(d: float) -> float: return 0.05 * pow(absf(cos(deg_to_rad(d * 4.5))), 1.4) - 0.03)
	_cloak(b, q, c, 30, [[0.0, q.deep], [0.5, q.main], [0.8, q.second], [1.0, q.pale]], q.second, 5, 0.58, 0.06)
	_ruff(b, q, 0.128, 2, 16, 16.0)
	# Fox fire standing in the mantle.
	for k in 5:
		var deg := 180.0 + (k - 2) * 26.0
		_fire(b, Vector3(sin(deg_to_rad(deg)) * 0.1, 0.1, cos(deg_to_rad(deg)) * 0.09 - 0.012), R.turned(deg, 40.0), 0.15 - 0.018 * absf(k - 2.0), q, 0.0)
	_lapels(b, q, q.main)
	var heart := Vector3(0, 0.026, 0.144)
	R.crescent(b, heart, I, 0.05, 0.42, 92.0, 0.012, q.metal, q.gem, false, 14)
	R.stone(b, heart + Vector3(0, 0.004, 0.004), I, Vector3(0.042, 0.042, 0.022), q.gem2, q.metal)


static func _body_mist(b: Dictionary, q: Dictionary) -> void:
	var pearl := GearFinish.pearl(q.pale)
	var c := M._back(0.47, 0.32, 0.32, 60.0, 8, 0.02, func(d: float) -> float: return 0.045 * absf(sin(deg_to_rad(d * 4.0))) - 0.02)
	R.cloth(b, c, [[0.0, q.main], [0.4, q.main], [0.7, q.second], [1.0, q.pale]], 32, 5, q.second)
	R.border(b, c, 0.945, 1.02, pearl, 0.012, 32)
	R.edges(b, c, 0.014, q.metal, 0.005, 6)
	for k in 4:
		var s := R.seat(c, 180.0 + [-34.0, -12.0, 12.0, 34.0][k], [0.78, 0.7, 0.7, 0.78][k], 0.008)
		R.scroll(b, s.origin, s.basis, 0.042, 1.3, 0.0105, 0.01, pearl, null, -95.0, 1.0 if k < 2 else -1.0, false, 11)
	var e := R.seat(c, 180.0, 0.45, 0.012)
	_totem(b, e.origin, e.basis, 0.062, q)
	# A long sash drifts behind the shoulders and down past the hips.
	var line := []
	var ways := []
	for i in 17:
		var a := deg_to_rad(lerpf(-140.0, 140.0, i / 16.0))
		var out := Vector3(sin(a), cos(a), 0)
		line.append(Vector3(out.x * 0.33, out.y * 0.24 - 0.09, -0.2 - 0.05 * cos(a) + 0.1 * pow(absf(a) / 2.44, 3.0)))
		ways.append(out + Vector3(0, 0, 0.35))
	R.sash(b, line, ways, 0.066, [q.pale, q.second, q.main, q.second, q.main, q.second, q.pale], q.metal, 1.0, Vector3(0, 0, -1))
	_ruff(b, q, 0.108, 2, 15, 18.0)
	_lapels(b, q, q.main)
	R.stone(b, Vector3(0, 0.034, 0.146), I, Vector3(0.044, 0.06, 0.026), q.gem, q.metal, "drop", 10)
	for s: float in [-1.0, 1.0]:
		R.scroll(b, Vector3(s * 0.05, 0.036, 0.138), R.turned(s * 18.0), 0.032, 1.25, 0.009, 0.01, pearl, null, 90.0, -s, false, 11)


static func _body_moonstag(b: Dictionary, q: Dictionary) -> void:
	var pearl := GearFinish.pearl(Color("ffffff"))
	var c := M._back(0.4, 0.29, 0.28, 60.0, 9, 0.015, func(d: float) -> float: return 0.04 * absf(cos(deg_to_rad(d * 4.5))) - 0.02)
	_cloak(b, q, c, 32, [[0.0, q.main], [0.7, q.main], [0.7, q.second], [0.8, q.second], [0.8, q.band], [1.0, q.band]], q.deep, 4, 0.48, 0.078)
	R.border(b, c, 0.68, 0.72, q.metal, 0.004, 32)
	R.border(b, c, 0.785, 0.82, q.metal, 0.004, 32)
	R.petals(b, Vector3(0, 0.074, -0.008), Vector2(0.116, 0.098), 11, 22.0, 338.0, 38.0, 0.16, 0.112, "round", q.metal, [q.second, pearl], 0.024, 0.16, 0.0, 4, 0.14)
	_ruff(b, q, 0.1, 2, 15, 18.0)
	_lapels(b, q, q.band)
	var heart := Vector3(0, 0.022, 0.146)
	R.ring(b, heart, I, 0.042, 0.009, 0.012, q.metal, pearl, false, 18)
	R.stone(b, heart, I, Vector3(0.056, 0.056, 0.026), q.gem, null, "oval", 10)
	for k in 5:
		var a := (k - 2) * 0.5
		R.drop(b, heart + Vector3(sin(a) * 0.056, -cos(a) * 0.052 - 0.002, -0.002), 0.03 if k != 2 else 0.05, pearl, q.metal)


static func _body_naga(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.42, 0.3, 0.29, 58.0, 9, 0.013, func(d: float) -> float: return 0.07 * pow(absf(cos(deg_to_rad(d * 4.5))), 1.4) - 0.04)
	R.cloth(b, c, [[0.0, q.hide], [0.6, q.hide], [0.6, q.second], [0.72, q.second], [0.72, q.band], [1.0, q.band]], 34, 4, q.second)
	R.border(b, c, 0.945, 1.018, q.metal, 0.009, 34)
	R.border(b, c, 0.585, 0.625, q.metal, 0.005, 34)
	R.border(b, c, 0.705, 0.745, q.metal, 0.005, 34)
	R.edges(b, c, 0.02, q.metal, 0.007, 6)
	# Flames of gold and sea-green round the shoulders, a high collar of the same behind.
	R.petals(b, Vector3(0, 0.08, -0.008), Vector2(0.112, 0.094), 11, 20.0, 340.0, 40.0, 0.17, 0.11, "flame", q.metal, [q.second, q.main], 0.03, 0.15, 0.004, 4, 0.22)
	R.petals(b, Vector3(0, 0.097, -0.008), Vector2(0.088, 0.078), 9, 14.0, 346.0, 54.0, 0.115, 0.09, "flame", q.metal, [q.hide, q.hide], 0.022, 0.16, 0.0, 4, 0.24)
	M._fan(b, q, 7, 0.17, 0.082, "flame", [q.main, q.second], 74.0, 38.0)
	# The breastplate: scales, and the king's own mask in gold.
	var plate := R.cut(Vector3(0, 0, -0.006), [Vector4(0.06, 0.1, 0.112, 0), Vector4(0.0, 0.135, 0.136, 0), Vector4(-0.06, 0.13, 0.13, 0), Vector4(-0.1, 0.128, 0.122, 0)], -42.0, 42.0, 0, 0.0, func(d: float) -> float: return 0.03 * cos(deg_to_rad(d * 2.0)))
	R.cloth(b, plate, [[0.0, q.hide], [1.0, q.hide]], 10, 3, null, 0.0)
	R.border(b, plate, -0.02, 0.09, q.metal, 0.006, 10)
	R.border(b, plate, 0.93, 1.03, q.metal, 0.006, 10)
	R.edges(b, plate, 0.013, q.metal, 0.006, 4)
	var heart := Vector3(0, 0.012, 0.142)
	for s: float in [-1.0, 1.0]:
		R.scroll(b, heart + Vector3(s * 0.05, 0.006, -0.008), R.turned(s * 18.0), 0.034, 1.3, 0.01, 0.012, q.metal, null, 90.0, -s, false, 12)
		R.leaf(b, heart + Vector3(s * 0.024, 0.012, 0), R.turned(s * 8.0) * R.spun(s * 34.0), 0.07, 0.032, "flame", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 3)
	R.leaf(b, heart, I, 0.09, 0.04, "flame", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 3)
	R.stone(b, heart + Vector3(0, 0, 0.006), I, Vector3(0.05, 0.062, 0.03), q.gem, q.metal, "drop", 10)


# --- Shoulders ---------------------------------------------------------------------------

static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	var at := Vector3(side * 0.012, 0.01, 0.0)
	var out := Basis(Vector3.UP, side * PI * 0.5)
	var from := side * 90.0
	var w := M._sleeve(b, _vest(q), side, [0.066, 0.076, 0.088, 0.1, 0.105, 0.1, 0.11, 0.115, 0.135, 0.125, 0.13, 0.13, 0.125][g], [0.12, 0.14, 0.15, 0.16, 0.165, 0.165, 0.17, 0.175, 0.19, 0.18, 0.18, 0.185, 0.18][g], [0.012, 0.03, 0.045, 0.06, 0.07, 0.06, 0.075, 0.08, 0.1, 0.09, 0.09, 0.1, 0.09][g],
		_sleeve_tints(q), q.pale if g not in [RAVEN, SPECTRE, NAGA] else q.second, 0.008, 6, 22, 0.1 if g > 0 else 0.0)
	if g in [FOX, STAG, GROVE, ELK, RAVEN, ORACLE, MOONSTAG, NAGA]:
		R.border(b, w, 0.6, 0.655, q.metal, 0.004, 22)
	match g:
		TWIG:
			R.K.dome(b, at, out, Vector3(0.078, 0.056, 0.07), 104.0, 88.0, 6.0, [q.second, (q.second as Color).darkened(0.1)], q.pale, 16.0, 0.08, 9, 3, 0.16)
			R.fur(b, at + Vector3(0, 0.034, 0), Vector2(0.036, 0.036), 9, from - 150.0, from + 150.0, 48.0, 0.058, 0.056, q.fur, q.tip)
		RAM:
			_pelt_cap(b, q, at, side, 0.088, 1)
			R.K.dome(b, at + Vector3(0, 0.012, 0), out, Vector3(0.076, 0.06, 0.07), 108.0, 88.0, 14.0, [q.second, q.second], q.metal, 16.0, 0.08, 10, 3, 0.2)
			R.stone(b, at + Vector3(side * 0.062, 0.044, 0.02), Basis(Vector3.UP, side * 0.8) * Basis(Vector3.RIGHT, -0.7), Vector3(0.026, 0.03, 0.014), q.gem, q.metal, "drop")
		FOX:
			for row in 2:
				R.petals(b, at + Vector3(side * 0.006, 0.03 + 0.018 * row, 0), Vector2(0.046, 0.05) * (1.0 - 0.25 * row), 6 - row, from - 105.0, from + 105.0, 34.0 + 16.0 * row, 0.13 - 0.03 * row, 0.072, "leaf", GearFinish.feather(q.main), [GearFinish.feather(q.main), GearFinish.feather(q.second), GearFinish.feather(q.pale)] if row == 0 else [GearFinish.feather(q.second), GearFinish.feather(q.pale)], 0.01, 0.16, 0.0, 4, 0.24)
			_pelt_cap(b, q, at + Vector3(0, 0.028, 0), side, 0.062, 1)
			_claws(b, q, at, side, 2, 0.1)
		STAG:
			_pelt_cap(b, q, at, side, 0.115, 2)
			R.K.dome(b, at + Vector3(0, 0.018, 0), out, Vector3(0.086, 0.066, 0.08), 110.0, 88.0, 14.0, [q.metal, q.metal], q.metal, 18.0, 0.1, 11, 3, 0.2)
			_shoulder_antler(b, q, at, side, 0.17)
			R.stone(b, at + Vector3(side * 0.068, 0.05, 0.03), Basis(Vector3.UP, side * 0.8) * Basis(Vector3.RIGHT, -0.6), Vector3(0.034, 0.042, 0.018), q.gem, q.metal, "drop")
		GROVE:
			var green := [GearFinish.satin(Color("1f7a3c")), GearFinish.satin(Color("9ad04a"))]
			R.petals(b, at + Vector3(side * 0.012, 0.022, 0), Vector2(0.04, 0.045), 6, from - 116.0, from + 116.0, 50.0, 0.155, 0.104, "leaf", q.metal, green, 0.024, 0.2, 0.006, 4, 0.14, green[0])
			_pelt_cap(b, q, at + Vector3(0, 0.02, 0), side, 0.07, 1)
			R.K.dome(b, at + Vector3(0, 0.026, 0), out, Vector3(0.066, 0.056, 0.064), 180.0, 88.0, 18.0, [q.metal, q.metal], q.metal, 0.0, 0.1, 12, 3, 0.2)
			_blossom(b, at + Vector3(side * 0.045, 0.07, 0.03), Basis(Vector3.UP, side * 0.6) * Basis(Vector3.RIGHT, -0.75), 0.05, q)
			R.antler(b, at + Vector3(side * 0.02, 0.07, -0.02), I, side, 0.17, [Vector3(0, 0, 0), Vector3(0.3, 0.5, 0), Vector3(0.75, 0.9, -0.05)], [[0.5, Vector3(0.0, 1.0, 0.1), 0.42]], 0.015, [(q.bone as Color).darkened(0.2), q.bone, q.metal], 6)
		WOLF:
			_pelt_cap(b, q, at, side, 0.135, 2)
			R.K.dome(b, at + Vector3(0, 0.02, 0), out, Vector3(0.088, 0.068, 0.082), 110.0, 88.0, 12.0, [q.main, q.main], q.metal, 22.0, 0.12, 11, 3, 0.2)
			for k in 3:
				Weaver.crystal(b, at + Vector3(side * [0.016, 0.048, 0.072][k], [0.062, 0.058, 0.036][k], 0.0), Basis(Vector3.BACK, -side * [0.08, 0.5, 0.98][k]) * Basis(Vector3.RIGHT, -0.1), [0.042, 0.05, 0.036][k], [0.11, 0.14, 0.095][k], q.gem if k == 1 else q.gem2, false, 6, 0.42)
		ELK:
			_pelt_cap(b, q, at, side, 0.125, 1)
			R.K.dome(b, at + Vector3(side * 0.008, -0.014, 0), out, Vector3(0.108, 0.072, 0.1), 104.0, 66.0, -8.0, [q.second, q.second], q.metal, 22.0, 0.16, 12, 3, 0.2)
			R.K.dome(b, at + Vector3(0, 0.016, 0), out, Vector3(0.094, 0.07, 0.088), 112.0, 88.0, 14.0, [q.metal, q.metal], q.metal, 18.0, 0.12, 12, 3, 0.2)
			for k in 4:
				var turn := Basis(Vector3.BACK, -side * (0.12 + 0.36 * k)) * Basis(Vector3.UP, side * 0.2)
				R.leaf(b, at + Vector3(side * (0.022 + 0.024 * k), 0.066 - 0.014 * k, -0.01), turn, [0.15, 0.17, 0.15, 0.11][k], 0.058, "flame", q.metal, [q.metal, q.second] if k % 2 == 1 else [q.metal, q.metal], 0.0, 0.16, side * 0.02, 0.004, 4, 0.22, q.metal)
			R.stone(b, at + Vector3(side * 0.07, 0.044, 0.05), Basis(Vector3.UP, side * 0.7) * Basis(Vector3.RIGHT, -0.4), Vector3(0.036, 0.036, 0.02), q.gem2, q.metal)
		RAVEN:
			for k in 5:
				var turn := Basis(Vector3.BACK, -side * (0.22 + 0.34 * k)) * Basis(Vector3.UP, side * (0.15 - 0.12 * k))
				_plume(b, at + Vector3(side * (0.012 + 0.018 * k), 0.052 - 0.012 * k, -0.02 + 0.004 * k), turn, [0.21, 0.24, 0.235, 0.21, 0.17][k], 0.082, q.fur, q.tip if k % 2 == 0 else GearFinish.feather(q.second), q.metal, 0.0, -side * 0.03)
			R.petals(b, at + Vector3(side * 0.01, 0.024, 0), Vector2(0.05, 0.055), 6, from - 110.0, from + 110.0, 30.0, 0.13, 0.082, "leaf", q.fur, [q.fur, q.fur, q.tip], 0.012, 0.16, 0.0, 4, 0.24, q.deep)
			R.K.dome(b, at + Vector3(0, 0.014, 0), out, Vector3(0.09, 0.07, 0.084), 108.0, 88.0, 12.0, [q.main, q.main], q.metal, 24.0, 0.12, 11, 3, 0.22)
			R.stone(b, at + Vector3(side * 0.066, 0.05, 0.034), Basis(Vector3.UP, side * 0.75) * Basis(Vector3.RIGHT, -0.6), Vector3(0.034, 0.05, 0.02), q.gem, q.metal, "leaf")
		ORACLE:
			R.petals(b, at + Vector3(-side * 0.02, 0.036, 0), Vector2(0.03, 0.02), 3, from - 88.0, from + 88.0, 56.0, 0.155, 0.13, "shield", q.metal, [q.main, q.main], -0.01, 0.16, 0.0, 5, 0.14, q.second)
			_pelt_cap(b, q, at + Vector3(0, 0.022, 0), side, 0.066, 1)
			_rosette(b, at + Vector3(side * 0.045, 0.076, 0.028), Basis(Vector3.UP, side * 0.6) * Basis(Vector3.RIGHT, -0.8), 0.04, q)
			R.tassel(b, at + Vector3(side * 0.13, -0.034, 0.012), 0.075, q.second, q.metal)
		SPECTRE:
			_pelt_cap(b, q, at, side, 0.14, 2)
			R.mask(b, at + Vector3(side * 0.06, 0.05, 0.022), Basis(Vector3.UP, side * 0.85) * Basis(Vector3.RIGHT, -0.5), 0.088, GearFinish.pearl(Color("eafcff")), q.main, q.metal, q.gem)
			for k in 3:
				_fire(b, at + Vector3(side * (0.0 + 0.035 * k), 0.062 - 0.012 * k, -0.036), Basis(Vector3.BACK, -side * (0.12 + 0.4 * k)), [0.17, 0.15, 0.115][k], q, side * 0.02)
		MIST:
			var pearl := GearFinish.pearl(q.pale)
			_pelt_cap(b, q, at, side, 0.12, 1)
			R.K.dome(b, at + Vector3(0, 0.008, 0), out, Vector3(0.098, 0.074, 0.092), 108.0, 88.0, 0.0, [q.main, q.second], q.metal, 14.0, 0.12, 12, 3, 0.16)
			for k in 3:
				var deg: float = from + [-58.0, 0.0, 58.0][k]
				R.scroll(b, at + Vector3(sin(deg_to_rad(deg)) * 0.09, 0.05 if k == 1 else 0.034, cos(deg_to_rad(deg)) * 0.084), R.turned(deg, -34.0), 0.062 if k == 1 else 0.046, 1.4, 0.017 if k == 1 else 0.013, 0.02, pearl, null, -110.0, -side if k != 2 else side, false, 13)
			var horn := R.antler(b, at + Vector3(side * 0.02, 0.07, -0.03), I, side, 0.17, [Vector3(0, 0, 0), Vector3(0.3, 0.45, 0), Vector3(0.6, 0.95, -0.05)], [], 0.018, [q.second, q.bone], 7)
			R.scroll(b, (horn[-1] as Vector3) + Vector3(side * 0.012, 0.03, 0), I, 0.045, 1.3, 0.012, 0.013, pearl, null, 180.0, side, true, 12)
		MOONSTAG:
			var white := GearFinish.pearl(Color("ffffff"))
			_pelt_cap(b, q, at, side, 0.125, 1)
			R.petals(b, at + Vector3(side * 0.012, 0.028, 0), Vector2(0.042, 0.044), 5, from - 122.0, from + 122.0, 52.0, 0.115, 0.094, "round", q.metal, [q.second, white], 0.02, 0.2, 0.0, 4, 0.16)
			R.stone(b, at + Vector3(side * 0.016, 0.076, 0.01), Basis(Vector3.UP, side * 0.6) * Basis(Vector3.RIGHT, -1.0), Vector3(0.05, 0.05, 0.028), q.gem, q.metal, "oval", 10)
			_shoulder_antler(b, q, at, side, 0.19)
		NAGA:
			R.K.dome(b, at + Vector3(side * 0.014, -0.04, 0), out, Vector3(0.12, 0.074, 0.108), 104.0, 54.0, -18.0, [q.metal, q.metal], q.metal, 26.0, 0.2, 12, 3, 0.2)
			R.K.dome(b, at + Vector3(side * 0.006, 0.0, 0), out, Vector3(0.11, 0.078, 0.102), 110.0, 88.0, 6.0, [q.hide, q.hide], q.metal, 24.0, 0.14, 12, 3, 0.2)
			for k in 3:
				var turn := Basis(Vector3.BACK, -side * (0.5 + 0.42 * k)) * Basis(Vector3.UP, side * 0.2)
				R.leaf(b, at + Vector3(side * (0.04 + 0.024 * k), 0.066 - 0.022 * k, -0.034), turn, [0.17, 0.15, 0.11][k], 0.066, "flame", q.metal, [q.second, q.main], 0.0, 0.2, side * -0.04, 0.004, 4, 0.26, q.metal)
			# A naga rears from the plate.
			naga(b, [at + Vector3(side * 0.018, 0.05, -0.03), at + Vector3(side * 0.05, 0.1, -0.045), at + Vector3(side * 0.062, 0.15, -0.004)], Vector3(side * 0.55, -0.15, 1.0), 0.02, q, 0.9, 3)


static func _sleeve_tints(q: Dictionary) -> Array:
	match int(q.g):
		TWIG: return [[0.0, q.pale], [1.0, (q.pale as Color).darkened(0.12)]]
		RAM: return [[0.0, q.main], [0.7, q.main], [0.7, q.band], [1.0, q.band]]
		WOLF: return [[0.0, q.main], [0.6, q.main], [0.6, q.second], [1.0, q.pale]]
		SPECTRE: return [[0.0, q.deep], [0.5, q.main], [0.8, q.second], [1.0, q.pale]]
		MIST: return [[0.0, q.main], [0.6, q.second], [1.0, q.pale]]
	return [[0.0, q.main], [0.62, q.main], [0.62, q.band], [1.0, q.band]]


## Fur over the shoulder, one row or two.
static func _pelt_cap(b: Dictionary, q: Dictionary, at: Vector3, side: float, long: float, rows: int) -> void:
	R.fur(b, at + Vector3(side * 0.008, 0.026, 0), Vector2(0.05, 0.052), 9, side * 90.0 - 128.0, side * 90.0 + 128.0, 40.0, long, 0.078, q.fur, q.tip)
	if rows > 1:
		R.fur(b, at + Vector3(side * 0.002, 0.048, 0), Vector2(0.036, 0.038), 8, side * 90.0 - 138.0, side * 90.0 + 138.0, 62.0, long * 0.82, 0.072, (q.fur as Color).lerp(q.tip, 0.3), q.tip, 0.0, 1.1)


static func _claws(b: Dictionary, q: Dictionary, at: Vector3, side: float, n: int, long: float) -> void:
	for k in n:
		var a := 0.45 + 0.55 * k
		var way := Vector3(side * sin(a), cos(a), 0.0)
		var root := at + way * 0.05 + Vector3(0, 0.012, 0)
		R.tube(b, Tailor.curve([root, root + way * long * 0.55 + Vector3(side * 0.01, 0, 0), root + way * long + Vector3(-side * 0.014, long * 0.3, 0)], 2), [0.0185, 0.017, 0.0145, 0.009, 0.0008], [(q.bone as Color).darkened(0.25), q.bone, q.bone], 7)


## A small antler standing off the shoulder.
static func _shoulder_antler(b: Dictionary, q: Dictionary, at: Vector3, side: float, size: float) -> void:
	R.antler(b, at + Vector3(side * 0.024, 0.064, -0.02), I, side, size, [Vector3(0, 0, 0), Vector3(0.45, 0.3, -0.05), Vector3(0.85, 0.72, -0.05), Vector3(0.8, 1.15, 0.0)], [[0.34, Vector3(0.1, 1.0, 0.25), 0.44], [0.66, Vector3(1.0, 0.6, 0.0), 0.34]], 0.019, [q.metal, q.bone, q.bone, q.metal], 6)


# --- The skirts --------------------------------------------------------------------------

static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var low := [0.05, 0.1, 0.13, 0.155, 0.165, 0.17, 0.18, 0.185, 0.21, 0.19, 0.19, 0.2, 0.2][g] as float
	var wide := [0.205, 0.215, 0.225, 0.235, 0.245, 0.245, 0.252, 0.255, 0.262, 0.255, 0.262, 0.268, 0.27][g] as float
	var top := Vector3(0, 0.092, -0.005)
	_tails(b, q)
	if g >= 1:
		var under := M._skirt(low + 0.024, Vector2(wide - 0.012, wide - 0.02), 12.0, 8, 0.01, func(d: float) -> float: return -0.03 * pow(maxf(0.0, cos(deg_to_rad(d))), 2.0), -0.006)
		var c: Color = q.pale if g not in [RAVEN, ORACLE, NAGA] else q.second
		R.cloth(b, under, [[0.0, c], [1.0, c]], 20, 2)
		if g >= 3:
			R.border(b, under, 0.94, 1.015, q.metal, 0.005, 20)
	var hem := Callable()
	match g:
		TWIG: hem = func(d: float) -> float: return 0.05 * absf(sin(deg_to_rad(d * 3.0))) - 0.015
		RAM, WOLF: hem = func(d: float) -> float: return 0.03 * absf(sin(deg_to_rad(d * 4.0))) - 0.015
		GROVE, RAVEN: hem = func(d: float) -> float: return 0.045 * pow(absf(cos(deg_to_rad(d * 3.5))), 1.4) - 0.028
		SPECTRE, NAGA: hem = func(d: float) -> float: return 0.055 * pow(absf(cos(deg_to_rad(d * 4.0))), 1.4) - 0.035
		MIST: hem = func(d: float) -> float: return 0.035 * absf(sin(deg_to_rad(d * 4.0))) - 0.03
		MOONSTAG: hem = func(d: float) -> float: return 0.03 * absf(cos(deg_to_rad(d * 4.0))) - 0.02
	var over := M._skirt(low, Vector2(wide, wide - 0.01), 24.0 if g < 2 else 36.0, 8, 0.011, hem)
	var tints := [[0.0, q.main], [0.76, q.main], [0.76, q.band], [1.0, q.band]]
	match g:
		TWIG: tints = [[0.0, q.main], [1.0, (q.main as Color).darkened(0.1)]]
		SPECTRE: tints = [[0.0, q.deep], [0.45, q.main], [0.78, q.second], [1.0, q.pale]]
		MIST: tints = [[0.0, q.main], [0.6, q.second], [1.0, q.pale]]
		NAGA: tints = [[0.0, q.hide], [0.7, q.hide], [0.7, q.band], [1.0, q.band]]
	var n := 26 if g < 4 else 32
	R.cloth(b, over, tints, n, 4, q.pale if g == 0 else null)
	if g == TWIG:
		R.border(b, over, 0.8, 0.87, q.pale, 0.003, n)
	else:
		R.border(b, over, 0.94, 1.02, q.metal if g != MIST else GearFinish.pearl(q.pale), 0.006 if g != MIST else 0.01, n)
		if g not in [SPECTRE, MIST]:
			R.border(b, over, 0.735 if g != NAGA else 0.68, 0.785 if g != NAGA else 0.725, q.metal, 0.004, n)
		R.edges(b, over, 0.013, q.metal, 0.005, 5)
	_hips(b, q)
	# The totem cloth.
	var fall := low + 0.055 if g > 0 else 0.13
	var turn := Basis(Vector3.RIGHT, deg_to_rad(-23.0))
	R.petal(b, Vector3(0, 0.082, 0.124), turn, fall, 0.096 + 0.002 * g, {ORACLE: "straight", MIST: "round", SPECTRE: "flame", NAGA: "flame"}.get(g, "point"), q.metal if g > 0 else q.pale, [q.band, q.band] if g > 0 else [q.second, q.second], 0.012, 0.1, 0.0, 0.0, 5, 0.16, q.lining)
	_totem(b, Vector3(0, 0.082, 0.124) + turn * Vector3(0, -fall * 0.6, 0.02), turn, 0.02 + 0.0012 * g, q, g >= 2)
	# The girdle.
	if g == TWIG:
		R.girdle(b, top, I, Vector2(0.141, 0.123), 0.034, (q.second as Color).darkened(0.35), (q.second as Color).darkened(0.12), 22, 0.009)
		R.stone(b, top + Vector3(0, 0, 0.136), I, Vector3(0.036, 0.036, 0.012), q.metal, q.metal, "oval", 8)
		_pouch(b, q)
	else:
		R.girdle(b, top, I, Vector2(0.141, 0.123), 0.044 if g < 4 else 0.05, q.metal, q.band if g not in [ORACLE, MIST] else (q.second if g == ORACLE else q.main), 26, 0.011)
		_buckle(b, q, top + Vector3(0, 0, 0.142))
	# Charms on the hips.
	for s: float in [-1.0, 1.0]:
		var hang := R.turned(s * 42.0, -18.0)
		var root := R.turned(s * 42.0) * Vector3(0, 0, 0.146) + Vector3(0, 0.07, -0.005)
		if g in [TWIG, RAM, FOX]:
			_plume(b, root, hang * R.spun(180.0 - s * 14.0), 0.1, 0.04, GearFinish.feather(q.pale), GearFinish.feather(q.second), q.metal, 0.012)
			R.ball(b, root + hang * Vector3(0, 0.0, 0.01), 0.011, [q.gem], 7, 4)
		elif g in [ORACLE, ELK]:
			_bell(b, root + hang * Vector3(0, 0.0, 0.012), 0.06, q)
		else:
			R.beads(b, root + hang * Vector3(0, 0.0, 0.012), root + hang * Vector3(0, -0.062, 0.014), 0.0, 3, 0.012, [q.metal, q.gem])
			R.lock(b, root + hang * Vector3(0, -0.062, 0.012), hang, 0.07, 0.04, q.fur, q.tip, 0.01)


## What lies over the hips: fur, leaves, plumes or flames.
static func _hips(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var at := Vector3(0, 0.1, -0.005)
	var r := Vector2(0.144, 0.126)
	match g:
		RAM: R.fur(b, at, r, 12, 52.0, 308.0, 26.0, 0.07, 0.08, q.fur, q.tip)
		FOX: R.petals(b, at, r, 8, 50.0, 310.0, 26.0, 0.11, 0.084, "leaf", GearFinish.feather(q.main), [GearFinish.feather(q.main), GearFinish.feather(q.second), GearFinish.feather(q.pale)], 0.014, 0.14, 0.0, 4, 0.24)
		STAG, WOLF, MOONSTAG: R.fur(b, at, r, 14, 48.0, 312.0, 34.0, 0.092 if g != STAG else 0.08, 0.082, q.fur, q.tip)
		GROVE:
			var green := [GearFinish.satin(Color("1f7a3c")), GearFinish.satin(Color("9ad04a"))]
			R.petals(b, at, r, 8, 46.0, 314.0, 28.0, 0.14, 0.1, "leaf", q.metal, green, 0.016, 0.18, 0.006, 4, 0.16)
		ELK: R.petals(b, at, r, 9, 46.0, 314.0, 26.0, 0.135, 0.086, "leaf", GearFinish.feather(q.second), [GearFinish.feather(q.second), GearFinish.feather(q.second), GearFinish.feather(q.pale)], 0.016, 0.16, 0.0, 4, 0.24)
		RAVEN: R.petals(b, at, r, 9, 46.0, 314.0, 26.0, 0.16, 0.094, "leaf", q.fur, [q.fur, q.fur, q.tip], 0.02, 0.16, 0.0, 4, 0.24)
		ORACLE:
			for s: float in [-1.0, 1.0]:
				R.sash(b, Tailor.curve([Vector3(s * 0.05, 0.088, 0.132), Vector3(s * 0.07, 0.02, 0.162), Vector3(s * 0.088, -0.07, 0.19)], 3), Vector3(1, 0, -0.35 * s), 0.036, [q.second, q.second], q.metal, 1.2, Vector3(0, 0, 1))
		SPECTRE: R.fur(b, at, r, 14, 48.0, 312.0, 36.0, 0.11, 0.084, q.fur, q.tip)
		MIST:
			R.petals(b, at, r, 7, 46.0, 314.0, 26.0, 0.115, 0.12, "round", GearFinish.pearl(q.pale), [q.second, q.pale], 0.02, 0.18, 0.0, 4, 0.16)
		NAGA:
			R.petals(b, at, r, 7, 48.0, 312.0, 24.0, 0.16, 0.12, "flame", q.metal, [q.second, q.main], 0.024, 0.16, 0.004, 5, 0.2)
			R.petals(b, at + Vector3(0, 0.004, 0), r, 6, 56.0, 304.0, 34.0, 0.1, 0.086, "flame", q.metal, [q.metal, q.metal], 0.018, 0.16, 0.0, 4, 0.22)


static func _pouch(b: Dictionary, q: Dictionary) -> void:
	var at := R.turned(-60.0) * Vector3(0, 0, 0.168) + Vector3(0, 0.04, 0)
	R.ball(b, at, 0.034, [(q.second as Color).darkened(0.1), q.second, (q.second as Color).darkened(0.2)], 9, 5, I, 1.1)
	R.lathe(b, at + Vector3(0, 0.03, 0), I, [[0.016, 0.018, q.second], [0.004, 0.011, q.pale], [-0.006, 0.02, q.second]], 7)


static func _buckle(b: Dictionary, q: Dictionary, at: Vector3) -> void:
	var g: int = q.g
	match g:
		SPECTRE:
			R.crescent(b, at, I, 0.044, 0.42, 92.0, 0.012, q.metal, q.gem, false, 12)
			R.stone(b, at + Vector3(0, 0.004, 0.004), I, Vector3(0.036, 0.036, 0.02), q.gem2, q.metal)
		MIST:
			for s: float in [-1.0, 1.0]:
				R.scroll(b, at + Vector3(s * 0.04, 0, -0.006), R.turned(s * 16.0), 0.03, 1.2, 0.008, 0.01, GearFinish.pearl(q.pale), null, -90.0, s, false, 11)
			R.stone(b, at, I, Vector3(0.034, 0.044, 0.02), q.gem, q.metal, "drop")
		ORACLE: _rosette(b, at, I, 0.044, q)
		RAVEN, NAGA:
			for k in 5:
				var turn := R.spun((k - 2) * 44.0)
				R.leaf(b, at, turn, 0.075 - 0.008 * absf(k - 2.0), 0.034, "flame", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 3)
			R.stone(b, at + Vector3(0, 0, 0.006), I, Vector3(0.042, 0.052, 0.024), q.gem, q.metal, "drop")
		_:
			_totem(b, at - Vector3(0, 0.008, 0), I, 0.034 + 0.001 * g, q)


## The spirit's tails, or the train that takes their place.
static func _tails(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var root := Vector3(0, 0.05, -0.12)
	match g:
		RAM, FOX, STAG:
			# One tail, thrown to the side.
			var big := [0.0, 0.034, 0.05, 0.056][g] as float
			R.tail(b, [root + Vector3(0.03, 0, 0), root + Vector3(0.11, -0.09, -0.1), root + Vector3(0.21, -0.17, -0.15), root + Vector3(0.29, -0.12, -0.13), root + Vector3(0.33, -0.01, -0.1)] if g > RAM else [root, root + Vector3(0.04, -0.05, -0.09), root + Vector3(0.06, -0.14, -0.13)], big, q.fur if g != FOX else GearFinish.feather(q.second), q.tip)
		WOLF, ELK:
			for s: float in [-1.0, 1.0]:
				R.tail(b, [root + Vector3(s * 0.04, 0, 0), root + Vector3(s * 0.14, -0.08, -0.12), root + Vector3(s * 0.25, -0.17, -0.18), root + Vector3(s * 0.34, -0.14, -0.15), root + Vector3(s * 0.4, -0.03, -0.12)], 0.058 if g == WOLF else 0.05, q.fur, q.tip)
		SPECTRE, MOONSTAG:
			for k in 5:
				var u := (k - 2) / 2.0
				var a := u * 1.3
				var far := absf(u)
				var way := Vector3(sin(a), 0, -cos(a) * 0.78)
				var up := [-0.09, 0.02, 0.13][roundi(far * 2.0)] as float
				var long := 0.27 + 0.05 * far
				var tip := root + way * long * 1.32 + Vector3(0, up, 0)
				R.tail(b, [root + way * 0.05, root + way * long * 0.55 + Vector3(0, -0.11 + 0.03 * far, 0), root + way * long * 1.08 + Vector3(0, -0.2 + 0.1 * far, 0), root + way * long * 1.4 + Vector3(0, lerpf(-0.18 + 0.1 * far, up, 0.45), 0), tip], 0.058, q.fur if g == SPECTRE else Color("f4ead4"), q.tip if g == SPECTRE else Color("5fd0ac"), 7)
		MIST:
			# Tails of cloud that curl at the end.
			for s: float in [-1.0, 1.0]:
				var path := [root + Vector3(s * 0.05, 0, 0), root + Vector3(s * 0.17, -0.09, -0.11), root + Vector3(s * 0.29, -0.18, -0.15), root + Vector3(s * 0.39, -0.12, -0.13), root + Vector3(s * 0.37, -0.03, -0.12), root + Vector3(s * 0.31, -0.06, -0.12)]
				R.tail(b, path, 0.056, q.fur, q.tip, 8, 3)
		NAGA:
			# The king's own tail sweeps out behind and lifts its fin of flame.
			var path := Tailor.curve([root + Vector3(0, 0.0, 0.03), root + Vector3(0.02, -0.12, -0.14), root + Vector3(0.12, -0.27, -0.22), root + Vector3(0.29, -0.28, -0.17), root + Vector3(0.38, -0.2, -0.08), root + Vector3(0.4, -0.07, -0.06)], 4)
			var outs := []
			var radii := []
			for i in path.size():
				var u := float(i) / (path.size() - 1)
				outs.append(Vector3(0.1, 1.0, -0.5 * (1.0 - u)).normalized() if u < 0.75 else Vector3(1.0, 0.3, -0.2).normalized())
				radii.append(lerpf(0.075, 0.012, pow(u, 1.2)))
			R.wyrm(b, path, outs, radii, {"hide": q.hide, "belly": q.metal, "fin": q.metal}, 3)
			for k in 3:
				R.leaf(b, path[-1], Basis(Vector3.UP, 0.3) * R.spun((k - 1) * 34.0), 0.17 - 0.03 * absf(k - 1.0), 0.08, "flame", q.metal, [q.second, q.gem], 0.0, 0.2, 0.0, 0.004, 4, 0.24, q.metal)


# --- Boots ---------------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	# Set low on the shin: a lifted knee keeps the cuff behind the front cloth.
	var c := Vector3(0, -0.042, -0.017)
	if g >= 1:
		var leg := R.cut(c, [Vector4(0.02, 0.06, 0.062, 0), Vector4(-0.03, 0.058, 0.062, 0), Vector4(-0.082, 0.056, 0.062, 0.002)])
		R.cloth(b, leg, [[0.0, q.deep], [1.0, q.deep]], 12, 1, null, 0.0)
	if g in [GROVE, NAGA]:
		R.petals(b, c + Vector3(0, 0.01, 0), Vector2(0.056, 0.058), 7, -180.0, 180.0, 15.0, 0.072, 0.062, "leaf" if g == GROVE else "flame", q.metal, [GearFinish.satin(Color("1f7a3c")), GearFinish.satin(Color("9ad04a"))] if g == GROVE else [q.second, q.main], 0.01, 0.16, 0.0, 3, 0.18)
	elif g in [RAVEN, ELK, FOX]:
		R.petals(b, c + Vector3(0, 0.01, 0), Vector2(0.056, 0.058), 8, -180.0, 180.0, 15.0, 0.074, 0.055, "leaf", q.fur if g == RAVEN else GearFinish.feather(q.second), [q.fur, q.tip] if g == RAVEN else [GearFinish.feather(q.second), GearFinish.feather(q.pale)], 0.01, 0.16, 0.0, 3, 0.24)
	else:
		R.fur(b, c + Vector3(0, 0.008, 0), Vector2(0.056, 0.058), 9, -180.0, 180.0, 17.0, 0.058 + 0.002 * g, 0.056, q.fur, q.tip)
	R.band(b, c + Vector3(0, 0.008, 0), I, Vector2(0.057, 0.059), [[0.012, 0.0], [0.0, 0.009], [-0.012, 0.0]], [q.metal if g > 0 else q.second, q.metal if g > 0 else q.second, q.metal if g > 0 else q.second], 14)
	if g >= 2:
		var plate: Color = q.metal if g not in [WOLF, MOONSTAG, NAGA] else (q.steel if g == WOLF else (GearFinish.pearl(Color("ffffff")) if g == MOONSTAG else q.hide))
		R.K.dome(b, c + Vector3(0, -0.055, 0), I, Vector3(0.068, 0.08, 0.076), 66.0, 30.0, -34.0, [plate, plate], q.metal, 16.0, 0.08, 8, 3, 0.2, 0.05)
	var knee := c + Vector3(0, -0.004, 0.068)
	if g >= 3:
		_totem(b, knee, I, 0.026 + 0.0006 * g, q)
	else:
		R.stone(b, knee, I, Vector3(0.024, 0.03, 0.013), q.gem, q.metal, "drop")
	if g == NAGA:
		for s: float in [-1.0, 1.0]:
			R.leaf(b, c + Vector3(s * 0.064, -0.03, -0.016), Basis(Vector3.UP, s * 1.7) * R.spun(s * 20.0), 0.1, 0.045, "flame", q.metal, [q.metal, q.second], 0.0, 0.2, 0.0, 0.0, 3, 0.24, q.metal)


# --- Jewels ----------------------------------------------------------------------------------

static func _ring(b: Dictionary, q: Dictionary) -> void:
	R.K.finger_ring(b, 0.024, 0.005, q.metal)
	for s: float in [-1.0, 1.0]:
		R.tube(b, [Vector3(s * 0.006, 0.006, 0.026), Vector3(s * 0.017, 0.014, 0.032), Vector3(s * 0.015, 0.028, 0.034)], [0.0042, 0.0036, 0.0005], [q.metal, q.bone], 5)
	R.stone(b, Vector3(0, 0, 0.029), I, Vector3(0.017, 0.021, 0.011), q.gem, q.metal, "drop", 8)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var at := Vector3(0, -0.012 if g < GROVE else 0.014, 0.128 if g < GROVE else 0.13)
	var chain := Tailor.curve([Vector3(-0.062, 0.088, 0.07), Vector3(-0.036, at.y + 0.042, 0.118), at + Vector3(0, 0.014, 0), Vector3(0.036, at.y + 0.042, 0.118), Vector3(0.062, 0.088, 0.07)], 3)
	var widths := []
	for i in chain.size():
		widths.append(0.0036)
	R.strap(b, chain, Vector3(0, 0.1, 1), widths, 0.003, q.metal if g > 0 else q.second, null, false)
	if g <= RAM:
		for s: float in [-1.0, 1.0]:
			R.tube(b, [at + Vector3(s * 0.01, 0.01, 0.002), at + Vector3(s * 0.022, -0.004, 0.004), at + Vector3(s * 0.018, -0.03, 0.002)], [0.006, 0.0065, 0.0006], [q.bone if g > 0 else Color("f0e2bc"), Color("f6ecd0")], 6)
		R.stone(b, at, I, Vector3(0.02, 0.026, 0.012), q.gem, q.metal, "drop", 8)
	else:
		_totem(b, at, I, 0.026, q)
