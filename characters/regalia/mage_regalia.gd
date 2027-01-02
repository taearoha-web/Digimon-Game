extends RefCounted
## The mage's regalia: the archmage of the stars. Every tier has its own hat and its own
## line of shoulder: an apprentice's floppy felt, the scholar's quill, the officer's cocked
## brim, the champion's crown of stars; the star-brimmed hat, the crystal crown, the
## astrolabe, the eclipse between two horns; the veiled spire of the temple, a planet with
## its rings (Infinite Galaxy), a cloud with the wind in it, heaven's floating diadem, and
## for the Chatur the nine-tiered spire of the Infinite Arcana.

const R := preload("res://characters/regalia/robe_kit.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY
## The staff's cloth (staff_arms): Weaver.dress reads it.
const OWN := {"tint": Color("4a35a8"), "deep": Color("1d1650"), "pale": Color("e8dcff"), "heaven": Color("fffaf0"),
	"chatur": Color("7a2cf0"), "abyss": Color("24105c"), "royal": Color("ffcb4d"), "star": Color("ffe9a8")}
## The designs, in the ladder's order.
enum {NOVICE, SCHOLAR, OFFICER, CHAMPION, STAR, CRYSTAL, ASTROLABE, ECLIPSE, TEMPLE, GALAXY, CLOUD, HEAVEN, ARCANA}


static func design(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return [0, 0, 0, 1, 1, 1, 2, 2, 2, 3][clampi(rank - Regalia.PLAIN, 0, 9)]
	return [STAR, CRYSTAL, ASTROLABE, ECLIPSE, GALAXY, CLOUD, HEAVEN, ARCANA, TEMPLE, GALAXY][rank]


## The cloths and metals of a rank: main (the robe), deep (linings, bands), pale (the under
## robe), second (its accent), metal, dark metal, gem and a second stone.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var g := design(rank)
	var F := GearFinish
	var q := {"g": g, "rank": rank, "metal": Color("e2a136"), "steel": Color("b9c6da")}
	if g <= CHAMPION:
		var cloth: Color = p.cloth
		var t := rank - Regalia.PLAIN
		q.main = _rich(cloth.lerp(Color("4a3a9c"), [0.42, 0.36, 0.5, 0.75][g]), [0.3, 0.62, 0.62, 0.7][g], [0.46, 0.5, 0.5, 0.56][g])
		q.deep = _rich(cloth.lerp(Color("1d1650"), 0.66), 0.7 if g > 0 else 0.4, 0.26)
		q.pale = cloth.lerp(Color("f3e9d4"), 0.8)
		q.second = Color("8c5a34") if g == 0 else _rich(cloth.lerp(Color("5b2a6e"), 0.4), 0.45, 0.62)
		q.metal = [Color("a9743e"), Color("a9743e"), Color("b98446"), Color("c08c46"), Color("d09a40"), Color("d8a040"), Color("dba33c"), Color("dfa53a"), Color("e2a83a"), Color("e6aa38")][t]
		q.gem = [Color("5a9ae8"), Color("e8a03a"), Color("3fc8e8"), Color("9a5aff")][g]
		q.gem2 = q.gem
		if g == 0:
			return _tag(q, F.CLOTH, F.CLOTH)
		return _tag(q, F.SATIN if g >= 2 else F.CLOTH, F.BROCADE if g >= 2 else F.SATIN)
	match g:
		STAR:
			q.merge({"main": Color("17635f"), "deep": Color("0f2f3c"), "pale": Color("f4ead0"), "second": Color("2b8f7c"), "metal": Color("e6a63a"), "gem": Color("22d696"), "gem2": Color("9affe0")}, true)
		CRYSTAL:
			q.merge({"main": Color("2850ae"), "deep": Color("14234f"), "pale": Color("d8eafc"), "second": Color("5f9fe0"), "metal": Color("a8c4e4"), "gem": Color("2cc4ff"), "gem2": Color("b8f0ff")}, true)
		ASTROLABE:
			q.merge({"main": Color("3a2f9e"), "deep": Color("151448"), "pale": Color("fbefd6"), "second": Color("2f6cc8"), "metal": Color("eaa838"), "gem": Color("38c6ff"), "gem2": Color("ff9a4a")}, true)
		ECLIPSE:
			q.merge({"main": Color("4b2076"), "deep": Color("170a2e"), "pale": Color("ecd2f2"), "second": Color("96266e"), "metal": Color("dc9430"), "gem": Color("ff5ed8"), "gem2": Color("ffc25a")}, true)
		TEMPLE:
			q.merge({"main": Color("eceefa"), "deep": Color("3c4a94"), "pale": Color("ffffff"), "second": Color("7f8fd0"), "metal": Color("e3bd6a"), "gem": Color("8f7cff"), "gem2": Color("c8d4ff")}, true)
		GALAXY:
			q.merge({"main": Color("2a1266"), "deep": Color("0d0828"), "pale": Color("ff9ee4"), "second": Color("c22f9e"), "metal": Color("c3a6f2"), "gem": Color("ff4ec4"), "gem2": Color("6ad4ff")}, true)
		CLOUD:
			q.merge({"main": Color("4f94e6"), "deep": Color("234f9c"), "pale": Color("fbfdff"), "second": Color("a9d4ff"), "metal": Color("d8e2f2"), "gem": Color("23b8f4"), "gem2": Color("ffd27a")}, true)
		HEAVEN:
			q.merge({"main": Color("fff8ec"), "deep": Color("7a62cc"), "pale": Color("ffffff"), "second": Color("c9b6f6"), "metal": Color("f0c878"), "gem": Color("27c294"), "gem2": Color("a886ff")}, true)
		ARCANA:
			q.merge({"main": Color("7420e0"), "deep": Color("1c0846"), "pale": Color("f2e6ff"), "second": Color("b03cff"), "metal": Color("f4ae2c"), "gem": Color("f4e6ff"), "gem2": Color("ff52d6")}, true)
	return _tag(q, F.PEARL if g == HEAVEN else F.SATIN, F.BROCADE)


static func _rich(c: Color, s: float, v: float) -> Color:
	return Color.from_hsv(c.h, maxf(c.s, s), minf(c.v, v))


static func _tag(q: Dictionary, cloth: float, band: float) -> Dictionary:
	q.main = GearFinish.tag(q.main, cloth)
	q.pale = GearFinish.tag(q.pale, GearFinish.PEARL if q.g == HEAVEN else (GearFinish.SATIN if q.g >= 1 else GearFinish.CLOTH))
	q.second = GearFinish.tag(q.second, cloth if q.g != HEAVEN else GearFinish.SATIN)
	q.band = GearFinish.tag(q.deep, band)      # hem bands, tabards, stoles
	q.lining = GearFinish.tag((q.deep as Color).darkened(0.1), GearFinish.CLOTH)
	q.deep = GearFinish.tag(q.deep, cloth if q.g != HEAVEN else GearFinish.SATIN)
	q.metal = GearFinish.metal(q.metal)
	q.steel = GearFinish.metal(q.steel)
	q.gem = GearFinish.gem(q.gem)
	q.gem2 = GearFinish.gem(q.gem2)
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


## A compass star of cut gold with a stone in its heart.
static func _star(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, n := 8, stone := true, long := 1.4) -> void:
	Weaver.star(b, at, basis, r, n, q.metal, false, 0.36 if n == 8 else 0.45, 0.24, long if n == 8 else 1.0)
	if stone:
		R.stone(b, at + basis * Vector3(0, 0, r * 0.17), basis, Vector3(r * 0.62, r * 0.62, r * 0.26), q.gem, null, "oval", 8)


## A constellation on a cut of cloth: gold thread between set stars.
## [param points]: Vector3(deg, u, size).
static func _constellation(b: Dictionary, c: Dictionary, points: Array, q: Dictionary, lift := 0.006) -> void:
	for k in points.size() - 1:
		var a: Vector3 = points[k]
		var e: Vector3 = points[k + 1]
		var path := []
		for i in 4:
			var v := i / 3.0
			path.append(R.on(c, lerpf(a.x, e.x, v), lerpf(a.y, e.y, v), lift))
		var out := R.seat(c, (a.x + e.x) * 0.5, (a.y + e.y) * 0.5).basis.z
		R.strap(b, path, out, [0.0022, 0.0022, 0.0022, 0.0022], 0.002, q.metal, null, false)
	for k in points.size():
		var s := R.seat(c, (points[k] as Vector3).x, (points[k] as Vector3).y, lift + 0.002)
		Weaver.star(b, s.origin, s.basis, (points[k] as Vector3).z, 4, q.metal, false, 0.36, 0.3)


## An astrolabe facing +z: two graved rings, a tilted ecliptic, the sun in its middle.
static func _astrolabe(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, fine := true) -> void:
	R.ring(b, at, basis, r, r * 0.13, r * 0.13, q.metal, q.band if fine else null, false, 20)
	for k in (8 if fine else 0):
		var turn := basis * R.spun(45.0 * k)
		R.knob(b, at + turn * Vector3(0, r, r * 0.08), turn, r * 0.05, r * 0.07, q.metal, 5)
	R.ring(b, at + basis * Vector3(0, -r * 0.2, r * 0.1), basis, r * 0.58, r * 0.06, r * 0.1, q.metal, null, false, 18)
	Weaver.star(b, at + basis * Vector3(0, 0, r * 0.12), basis, r * 0.52, 8, q.metal, false, 0.34, 0.24, 1.5)
	R.stone(b, at + basis * Vector3(0, 0, r * 0.2), basis, Vector3(r * 0.5, r * 0.5, r * 0.24), q.gem, q.metal)


## The sign of infinity in relief, [param s] half its width.
static func _infinity(b: Dictionary, at: Vector3, basis: Basis, s: float, half: float, thick: float, q: Dictionary, face: Variant = null, both := false) -> void:
	var path := []
	var widths := []
	for i in 23:
		var a := TAU * i / 22.0
		var d := 1.0 + sin(a) * sin(a)
		path.append(at + basis * Vector3(cos(a) / d * s, sin(a) * cos(a) / d * s * 1.15, sin(a) * 0.12 * s))
		widths.append(half * (0.75 + 0.25 * absf(cos(a))))
	R.strap(b, path, basis.z, widths, thick, q.metal, face, both, true)


# --- Hats --------------------------------------------------------------------------

## The cone of a hat along [param line] (from the crown up), [param thin] how soon it
## narrows, with soft creases.
static func _cone(b: Dictionary, at: Vector3, basis: Basis, line: Array, crown: float, tip: float, thin: float, tints: Array, crease := 0.05, steps := 2, sides := 12) -> Array:
	var curve := Tailor.curve(line, steps)
	var path := []
	var radii := []
	for i in curve.size():
		var u := float(i) / (curve.size() - 1)
		path.append(at + basis * (curve[i] as Vector3))
		radii.append(lerpf(crown, tip, pow(u, thin)) * (1.0 + crease * sin(u * 17.0) * sin(PI * u)))
	R.tube(b, path, radii, tints, sides)
	return path


static func _helm(b: Dictionary, q: Dictionary) -> void:
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-14.0))
	var at := Vector3(0, 0.247, -0.03)
	match int(q.g):
		NOVICE: _hat_novice(b, at, tilt, q)
		SCHOLAR: _hat_scholar(b, at, tilt, q)
		OFFICER: _hat_officer(b, at, tilt, q)
		CHAMPION: _hat_champion(b, at, tilt, q)
		STAR: _hat_star(b, at, tilt, q)
		CRYSTAL: _hat_crystal(b, at, tilt, q)
		ASTROLABE: _hat_astrolabe(b, at, tilt, q)
		ECLIPSE: _hat_eclipse(b, at, tilt, q)
		TEMPLE: _hat_temple(b, at, tilt, q)
		GALAXY: _hat_galaxy(b, at, tilt, q)
		CLOUD: _hat_cloud(b, at, tilt, q)
		HEAVEN: _diadem(b, q)
		ARCANA: _hat_arcana(b, at, tilt, q)


## An apprentice's felt: a tired tip with a wooden star on it, a leather band, a patch.
static func _hat_novice(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	R.brim(b, at, t, Vector2(0.17, 0.168), func(d: float) -> float: return 0.265 + 0.012 * cos(deg_to_rad(d * 3.0) + 0.6),
		func(d: float, u: float) -> float: return u * u * (0.018 * cos(deg_to_rad(d * 3.0) + 1.0) - 0.03 * absf(sin(deg_to_rad(d)))),
		[[0.0, (q.main as Color).darkened(0.25)], [1.0, q.main]], [[0.0, (q.pale as Color).darkened(0.45)], [1.0, (q.pale as Color).darkened(0.25)]], (q.main as Color).darkened(0.3), 0.007, 28, 3)
	var path := _cone(b, at, t, [Vector3(0, -0.012, 0), Vector3(0, 0.085, -0.012), Vector3(0.018, 0.165, -0.045), Vector3(0.075, 0.2, -0.1), Vector3(0.12, 0.145, -0.15)], 0.187, 0.012, 0.8, [q.main, q.main, (q.main as Color).darkened(0.18)], 0.09)
	Weaver.star(b, path[-1] + Vector3(0.004, -0.024, -0.004), Basis(Vector3.UP, 0.5), 0.034, 5, Color("d8b070"), false, 0.46, 0.3)
	R.girdle(b, at + t * Vector3(0, 0.024, 0), t, Vector2(0.18, 0.178), 0.034, (q.second as Color).darkened(0.2), q.second, 22, 0.008)
	# A felt star stitched on, and a sprig of hedge herb.
	Weaver.star(b, at + t * Vector3(-0.07, 0.03, 0.172), t * R.turned(-22.0), 0.034, 5, q.pale, false, 0.48, 0.16)
	for k in 3:
		R.leaf(b, at + t * Vector3(0.115, 0.03, 0.142), t * R.turned(42.0) * R.spun(-18.0 + 26.0 * k), 0.085 - 0.008 * k, 0.03, "leaf", Color("4c8a46"), [Color("7fb850"), Color("a8d468")], 0.012, 0.2, 0.0, 0.0, 3)


## The scholar's: a trim round brim, a broad satin band with a buckle, a great quill.
static func _hat_scholar(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	R.brim(b, at, t, Vector2(0.17, 0.168), func(_d: float) -> float: return 0.282,
		func(d: float, u: float) -> float: return u * u * (0.024 - 0.05 * absf(sin(deg_to_rad(d)))),
		[[0.0, q.deep], [0.7, q.main], [1.0, q.main]], [[0.0, (q.pale as Color).darkened(0.35)], [0.72, (q.pale as Color).darkened(0.12)], [0.72, q.band], [1.0, q.band]], q.metal, 0.0075, 28, 3)
	var path := _cone(b, at, t, [Vector3(0, -0.012, 0), Vector3(0, 0.1, -0.005), Vector3(0.0, 0.2, -0.04), Vector3(-0.02, 0.262, -0.105), Vector3(-0.035, 0.25, -0.165)], 0.186, 0.014, 0.85, [q.main, q.main, q.deep], 0.06)
	R.tassel(b, path[-1] + Vector3(0, -0.006, -0.004), 0.085, q.pale, q.metal)
	R.girdle(b, at + t * Vector3(0, 0.032, 0), t, Vector2(0.178, 0.176), 0.05, q.metal, q.band, 24, 0.009)
	var brow := at + t * Vector3(0, 0.032, 0.187)
	R.stone(b, brow, t, Vector3(0.036, 0.036, 0.016), q.gem, q.metal, "square", 8)
	# The quill sweeps back from behind the buckle.
	var side := t * R.turned(58.0)
	var root := at + t * Vector3(0.15, 0.02, 0.1)
	R.leaf(b, root, side * R.spun(16.0) * R.turned(0.0, -14.0), 0.23, 0.075, "leaf", GearFinish.feather(Color("f6ecd6")), [GearFinish.feather(Color("d8c8a8")), GearFinish.feather(Color("fffaf0"))], -0.05, 0.2, 0.05, 0.004, 6, 0.14, GearFinish.feather(Color("d8c8a8")))
	R.stone(b, root + side * Vector3(0, 0.012, 0.012), side, Vector3(0.026, 0.026, 0.012), q.gem, q.metal, "oval", 8)


## The officer's: both sides of the brim turned up and pinned with a star, a plume behind.
static func _hat_officer(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	R.brim(b, at, t, Vector2(0.17, 0.168), func(d: float) -> float: return 0.262 + 0.075 * pow(absf(cos(deg_to_rad(d))), 1.5),
		func(d: float, u: float) -> float: return u * u * 0.125 * pow(absf(sin(deg_to_rad(d))), 1.6) - u * 0.004,
		[[0.0, q.deep], [0.6, q.main], [1.0, q.main]], [[0.0, q.band], [1.0, q.band]], q.metal, 0.009, 32, 4)
	_cone(b, at, t, [Vector3(0, -0.012, 0), Vector3(0, 0.1, 0.0), Vector3(0.0, 0.21, -0.025), Vector3(0.012, 0.295, -0.075), Vector3(0.02, 0.315, -0.13)], 0.184, 0.01, 0.8, [q.main, q.main, q.deep], 0.05)
	R.girdle(b, at + t * Vector3(0, 0.03, 0), t, Vector2(0.176, 0.174), 0.04, q.metal, q.pale, 24, 0.009)
	for s: float in [-1.0, 1.0]:
		var face := t * R.turned(s * 62.0, -8.0)
		var pin := at + t * Vector3(s * 0.196, 0.066, 0.104)
		_star(b, pin, face, 0.05 if s > 0.0 else 0.036, q)
	# Two plumes from the right-hand star.
	for k in 2:
		var line := Tailor.curve([at + t * Vector3(0.18, 0.06, 0.06), at + t * Vector3(0.25, 0.17 + 0.03 * k, -0.02), at + t * Vector3(0.24 - 0.05 * k, 0.2 + 0.06 * k, -0.14), at + t * Vector3(0.17 - 0.09 * k, 0.12 + 0.07 * k, -0.24)], 3)
		var c := GearFinish.feather(q.pale if k == 0 else q.second)
		var wide := []
		for i in line.size():
			wide.append(0.034 * sin(PI * clampf(0.12 + 0.86 * float(i) / (line.size() - 1), 0.0, 1.0)))
		R.strap(b, line, Vector3(0.75, 0.55, 0.2).normalized(), wide, 0.012, c)


## The champion's: a crown of stars standing on the brim, gold thread winding up the cone.
static func _hat_champion(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	R.brim(b, at, t, Vector2(0.17, 0.168), func(_d: float) -> float: return 0.3,
		func(d: float, u: float) -> float: return u * u * (0.03 * cos(deg_to_rad(d)) - 0.028 * absf(sin(deg_to_rad(d))) + 0.012),
		[[0.0, q.deep], [0.74, q.main], [0.74, q.band], [1.0, q.band]], [[0.0, q.deep], [0.2, q.band], [1.0, q.band]], q.metal, 0.0095, 32, 3)
	var path := _cone(b, at, t, [Vector3(0, -0.012, 0), Vector3(0, 0.12, 0), Vector3(0.0, 0.25, -0.02), Vector3(0.0, 0.35, -0.075), Vector3(0.0, 0.37, -0.14)], 0.186, 0.012, 0.75, [q.main, q.main, q.deep], 0.03)
	_helix(b, at, t, [Vector3(0, -0.012, 0), Vector3(0, 0.12, 0), Vector3(0.0, 0.25, -0.02), Vector3(0.0, 0.35, -0.075)], 0.19, 0.045, 0.75, 1.6, q)
	Weaver.star(b, path[-1] + t * Vector3(0, -0.012, -0.012), t * Basis(Vector3.UP, 0.3), 0.045, 5, q.metal, false, 0.46, 0.34)
	R.girdle(b, at + t * Vector3(0, 0.026, 0), t, Vector2(0.178, 0.176), 0.034, q.metal, q.band, 24, 0.01)
	for k in 7:
		var deg := (k - 3) * 40.0
		var turn := t * R.turned(deg, 8.0)
		var tall := 0.088 if k == 3 else 0.06
		var root := at + t * Vector3(sin(deg_to_rad(deg)) * 0.186, 0.036, cos(deg_to_rad(deg)) * 0.184)
		R.leaf(b, root, turn, tall, 0.03, "point", q.metal, [q.metal, q.metal], 0.008, 0.2, 0.0, 0.0, 3)
		Weaver.star(b, root + turn * Vector3(0, tall + 0.012, 0.01), turn, 0.034 if k == 3 else 0.026, 5, q.metal, false, 0.46, 0.3)
	R.stone(b, at + t * Vector3(0, 0.03, 0.19), t, Vector3(0.036, 0.042, 0.018), q.gem, q.metal, "drop")


## Gold thread winding round a cone.
static func _helix(b: Dictionary, at: Vector3, t: Basis, line: Array, crown: float, tip: float, thin: float, turns: float, q: Dictionary, half := 0.0055) -> void:
	var curve := Tailor.curve(line, 6)
	var path := []
	var outs := []
	var widths := []
	for i in range(3, curve.size()):
		var u := float(i) / (curve.size() - 1)
		var a := TAU * turns * u + 0.4
		var out := Vector3(sin(a), 0.25, cos(a))
		path.append(at + t * ((curve[i] as Vector3) + Vector3(sin(a), 0, cos(a)) * (lerpf(crown, tip, pow(u, thin)) + 0.003)))
		outs.append(t * out)
		widths.append(half)
	R.strap(b, path, outs, widths, 0.004, q.metal, null, false)


## ★50: the brim itself is a star of eight points, a gold sun opens round the crown.
static func _hat_star(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	var points := func(d: float) -> float: return 0.262 + 0.105 * pow(absf(cos(deg_to_rad(d * 4.0))), 1.7)
	R.brim(b, at, t, Vector2(0.17, 0.168), points,
		func(d: float, u: float) -> float: return u * u * (0.03 + 0.03 * absf(cos(deg_to_rad(d * 4.0))) - 0.055 * absf(sin(deg_to_rad(d)))),
		[[0.0, q.deep], [0.45, q.main], [0.7, q.main], [1.0, q.second]], [[0.0, q.band], [1.0, q.band]], q.metal, 0.0095, 48, 4)
	var path := _cone(b, at, t, [Vector3(0, -0.012, 0), Vector3(0, 0.12, -0.002), Vector3(0.012, 0.23, -0.035), Vector3(0.055, 0.3, -0.09), Vector3(0.11, 0.285, -0.14)], 0.184, 0.012, 0.75, [q.main, q.main, q.deep], 0.05)
	_star(b, path[-1] + Vector3(0.012, -0.012, -0.004), t * Basis(Vector3.UP, 0.5), 0.042, q, 5, true)
	# Gold rays lie round the foot of the cone.
	for k in 12:
		var deg := 30.0 * k
		var big := k % 2 == 0
		R.leaf(b, at + t * Vector3(sin(deg_to_rad(deg)) * 0.179, 0.022, cos(deg_to_rad(deg)) * 0.177), t * R.turned(deg, -10.0), 0.115 if big else 0.075, 0.062 if big else 0.05, "point", q.metal, [q.metal, q.metal] if big else [q.second, q.gem2], -0.03, 0.2, 0.0, 0.004, 3)
	R.girdle(b, at + t * Vector3(0, 0.022, 0), t, Vector2(0.18, 0.178), 0.036, q.metal, q.band, 24, 0.01)
	_star(b, at + t * Vector3(0, 0.094, 0.352), t, 0.062, q)


## ★100: a brim curled up into a bowl of silver points round spires of ice.
static func _hat_crystal(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	R.brim(b, at, t, Vector2(0.17, 0.168), func(d: float) -> float: return 0.272 + 0.02 * absf(cos(deg_to_rad(d * 4.5 + 90.0))),
		func(d: float, u: float) -> float: return u * u * u * (0.075 + 0.045 * absf(cos(deg_to_rad(d * 4.5 + 90.0)))) - 0.02 * u,
		[[0.0, q.deep], [1.0, q.main]], [[0.0, q.band], [1.0, q.band]], q.metal, 0.009, 48, 5)
	var line := [Vector3(0, -0.012, 0), Vector3(0, 0.15, 0), Vector3(0, 0.29, -0.02), Vector3(0, 0.38, -0.045)]
	_cone(b, at, t, line, 0.182, 0.034, 0.9, [q.main, q.main, q.deep], 0.0, 3, 12)
	# Six silver ribs hold the spire's crystal.
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		var path := []
		var outs := []
		var widths := []
		for i in 7:
			var u := i / 6.0
			var c := Tailor.curve(line, 2)[i] as Vector3
			path.append(at + t * (c + Vector3(sin(a), 0, cos(a)) * (lerpf(0.186, 0.038, pow(u, 0.9)))))
			outs.append(t * Vector3(sin(a), 0.3, cos(a)))
			widths.append(lerpf(0.011, 0.005, u))
		R.strap(b, path, outs, widths, 0.006, q.metal, null, false)
	Weaver.crystal(b, at + t * Vector3(0, 0.36, -0.042), t, 0.085, 0.2, q.gem, false, 6, 0.4)
	for k in 7:
		var deg := (k - 3) * 25.0
		var turn := t * R.turned(deg, 14.0)
		var tall := [0.09, 0.12, 0.1, 0.17, 0.1, 0.12, 0.09][k] as float
		Weaver.crystal(b, at + t * Vector3(sin(deg_to_rad(deg)) * 0.19, 0.02, cos(deg_to_rad(deg)) * 0.188), turn, 0.048 if k % 2 == 1 else 0.036, tall, q.gem if k % 2 == 1 else q.gem2, false, 6, 0.45)
	R.girdle(b, at + t * Vector3(0, 0.018, 0), t, Vector2(0.184, 0.182), 0.034, q.metal, q.band, 24, 0.012)
	for s: float in [-1.0, 1.0]:
		var root := at + t * Vector3(s * 0.06, 0.01, -0.18)
		R.sash(b, Tailor.curve([root, root + Vector3(s * 0.03, -0.07, -0.05), root + Vector3(s * 0.05, -0.15, -0.035), root + Vector3(s * 0.09, -0.23, -0.07)], 3), Vector3(1, 0, 0.2 * s), 0.05, [q.main, q.second, q.pale], q.metal, 1.3, Vector3(0, 0.2, -1))


## ★150: a disc of a brim graved like an astrolabe, a small heaven turning on the cone.
static func _hat_astrolabe(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	R.brim(b, at, t, Vector2(0.17, 0.168), func(_d: float) -> float: return 0.345,
		func(d: float, u: float) -> float: return u * u * (0.045 * cos(deg_to_rad(d)) - 0.02 * absf(sin(deg_to_rad(d)))),
		[[0.0, q.deep], [0.4, q.main], [0.52, q.main], [0.52, q.metal], [0.6, q.metal], [0.6, q.band], [1.0, q.band]], [[0.0, q.deep], [0.3, q.band], [1.0, q.band]], q.metal, 0.011, 36, 3)
	for k in 12:
		var deg := 30.0 * k + 15.0
		var a := deg_to_rad(deg)
		var y := 0.62 * (0.045 * cos(a) - 0.02 * absf(sin(a)))
		var spot := at + t * Vector3(sin(a) * 0.306, y + 0.003, cos(a) * 0.306)
		var flat := t * R.turned(deg) * Basis(Vector3.RIGHT, -PI * 0.5)
		Weaver.star(b, spot, flat, 0.021, 4, q.metal, false, 0.36, 0.3)
	var path := _cone(b, at, t, [Vector3(0, -0.012, 0), Vector3(0, 0.13, 0), Vector3(-0.004, 0.27, -0.03), Vector3(-0.03, 0.37, -0.09), Vector3(-0.07, 0.375, -0.15)], 0.184, 0.013, 0.72, [q.main, q.main, q.deep], 0.03, 3)
	R.ball(b, path[-1], 0.03, [q.gem2, q.gem2], 8, 4)
	R.girdle(b, at + t * Vector3(0, 0.03, 0), t, Vector2(0.178, 0.176), 0.046, q.metal, q.band, 24, 0.011)
	var hub := at + t * Vector3(0, 0.2, -0.018)
	for k in 2:
		var turn := t * Basis.from_euler([Vector3(0.34, 0, 0.3), Vector3(-0.42, 0.3, -0.36)][k]) * Basis(Vector3.RIGHT, PI * 0.5)
		R.ring(b, hub, turn, 0.215 - 0.03 * k, 0.013, 0.008, q.metal, null, true, 26)
		for e in 2:
			var a := deg_to_rad([35.0, 200.0][e] + 70.0 * k)
			R.ball(b, hub + turn * Vector3(sin(a), cos(a), 0) * (0.215 - 0.03 * k), [0.032, 0.022][e], [[q.gem, q.gem2][(k + e) % 2]], 8, 4)
	_astrolabe(b, at + t * Vector3(0, 0.094, 0.335), t, 0.062, q, false)


## ★200: the cone parts into two gold-wound horns, and the eclipse hangs between them.
static func _hat_eclipse(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	R.brim(b, at, t, Vector2(0.17, 0.168), func(d: float) -> float: return 0.285 + 0.075 * pow(absf(sin(deg_to_rad(d))), 3.0),
		func(d: float, u: float) -> float: return u * u * (0.03 - 0.075 * pow(absf(sin(deg_to_rad(d))), 2.0)),
		[[0.0, q.deep], [0.5, q.main], [0.76, q.main], [0.76, q.band], [1.0, q.band]], [[0.0, q.deep], [0.3, q.second], [1.0, q.second]], q.metal, 0.0105, 36, 4)
	_cone(b, at, t, [Vector3(0, -0.012, 0), Vector3(0, 0.045, 0), Vector3(0, 0.092, -0.004), Vector3(0, 0.122, -0.006)], 0.185, 0.03, 2.4, [q.main, q.main], 0.0, 2)
	for s: float in [-1.0, 1.0]:
		var line := Tailor.curve([Vector3(s * 0.055, 0.05, -0.005), Vector3(s * 0.15, 0.12, -0.01), Vector3(s * 0.205, 0.225, -0.02), Vector3(s * 0.185, 0.335, -0.035), Vector3(s * 0.105, 0.415, -0.05)], 3)
		var path := []
		var radii := []
		for i in line.size():
			var u := float(i) / (line.size() - 1)
			path.append(at + t * (line[i] as Vector3))
			radii.append(lerpf(0.105, 0.007, pow(u, 0.8)))
		R.tube(b, path, radii, [q.main, q.main, q.deep, q.deep], 10)
		for k in 4:
			var i := 4 + 2 * k
			var along: Vector3 = ((path[i + 1] as Vector3) - path[i - 1]).normalized()
			R.band(b, path[i], Basis(along.cross(Vector3.BACK).normalized(), along, along.cross(Vector3.BACK).normalized().cross(along)), Vector2(radii[i], radii[i]), [[0.009, -0.002], [0.0, 0.007], [-0.009, 0.0]], [q.metal, q.metal, q.metal], 10)
		_star(b, path[-1], t, 0.032, q, 8, false)
	# The black sun in its burning ring.
	var sun := at + t * Vector3(0, 0.262, -0.025)
	R.ball(b, sun, 0.062, [GearFinish.gem(Color("1a0a26")), GearFinish.gem(Color("2a0c34"))], 12, 6)
	R.ring(b, sun, t, 0.077, 0.015, 0.012, q.metal, q.gem, true, 24)
	for k in 8:
		var turn := t * R.spun(45.0 * k)
		R.leaf(b, sun + turn * Vector3(0, 0.088, 0), turn, 0.042 if k % 2 == 0 else 0.026, 0.024, "point", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 2, 0.2, q.metal)
	R.girdle(b, at + t * Vector3(0, 0.022, 0), t, Vector2(0.18, 0.178), 0.036, q.metal, q.band, 24, 0.011)
	R.crescent(b, at + t * Vector3(0, 0.076, 0.282), t, 0.058, 0.55, 96.0, 0.011, q.metal, null, false)
	R.stone(b, at + t * Vector3(0, 0.086, 0.284), t, Vector3(0.042, 0.042, 0.02), q.gem, q.metal)


## เทพ: the temple's spire, white and slender, a veil falling from its tip.
static func _hat_temple(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	var line := [Vector3(0, -0.02, 0), Vector3(0, 0.12, -0.01), Vector3(0, 0.27, -0.045), Vector3(0, 0.42, -0.1)]
	var path := _cone(b, at, t, line, 0.186, 0.02, 0.9, [q.main, q.main, q.main], 0.0, 3)
	for k in 3:
		var i := 2 + 2 * k
		var u := float(i) / 9.0
		var r := lerpf(0.186, 0.02, pow(u, 0.9))
		var along: Vector3 = ((path[i + 1] as Vector3) - path[i - 1]).normalized()
		R.girdle(b, path[i], Basis(Vector3.RIGHT, along, Vector3.RIGHT.cross(along)), Vector2(r, r), 0.026, q.metal, q.band, 18, 0.007)
	# The turned-up brow, cut like a mitre, blue silk in gold.
	var up := R.cut(at, [Vector4(-0.012, 0.187, 0.187, 0), Vector4(0.03, 0.2, 0.2, 0), Vector4(0.06, 0.216, 0.216, 0)], -180.0, 180.0, 0, 0.0, func(d: float) -> float: return -0.075 * pow(maxf(0.0, cos(deg_to_rad(d))), 5.0) - 0.03 * pow(maxf(0.0, -cos(deg_to_rad(d))), 3.0), t)
	R.cloth(b, up, [[0.0, q.band], [1.0, q.band]], 32, 3, q.deep, 0.0)
	R.border(b, up, 0.84, 1.02, q.metal, 0.007, 32)
	R.border(b, up, -0.02, 0.2, q.metal, 0.006, 32)
	_star(b, at + t * Vector3(0, 0.066, 0.218), t, 0.05, q)
	# The veil.
	var top: Vector3 = path[-2]
	for s: float in [-1.0, 1.0]:
		R.sash(b, Tailor.curve([top, top + Vector3(s * 0.065, -0.1, -0.12), top + Vector3(s * 0.11, -0.28, -0.13), top + Vector3(s * 0.165, -0.5, -0.17)], 4), Vector3(1, 0, 0.35 * s), 0.042, [q.pale, q.main, q.second], q.metal, 3.6, Vector3(0, 0.3, -1))
	R.ball(b, path[-1], 0.026, [q.metal], 8, 4)
	_star(b, path[-1] + t * Vector3(0, 0.045, -0.012), t, 0.034, q, 8, false)


## ★250 Infinite Galaxy: a planet for a hat, its rings turning free round it, the peak
## drawn out into a spiral arm.
static func _hat_galaxy(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	var arm := [Vector3(0, -0.015, 0)]
	for k in 5:
		arm.append(Vector3(0, [0.09, 0.175, 0.225, 0.27, 0.32][k], [0.0, -0.005, -0.012, -0.02, -0.03][k]))
	R.tube(b, arm.map(func(v: Vector3) -> Vector3: return at + t * v), [0.188, 0.185, 0.148, 0.1, 0.062, 0.042], [q.deep, q.main, q.second, q.pale], 16)
	# The spiral arm: it winds out of the pole.
	var path := []
	var outs := []
	var widths := []
	var pole := at + t * Vector3(0, 0.385, -0.036)
	for i in 23:
		var u := i / 22.0
		var a := -PI * 0.5 - u * TAU * 1.35
		path.append(pole + t * Vector3(cos(a) * lerpf(0.075, 0.016, u) + 0.0, sin(a) * lerpf(0.075, 0.016, u), 0.0))
		widths.append(lerpf(0.024, 0.006, u))
	R.strap(b, path, t.z, widths, 0.022, q.metal, q.gem, true)
	R.stone(b, pole + t * Vector3(0, 0, 0.012), t, Vector3(0.03, 0.03, 0.018), q.gem2, null, "oval", 8)
	# Rings: silk nebula within, a band of lilac silver without.
	var tilt := t * Basis.from_euler(Vector3(0.02, 0.0, -0.16)) * Basis(Vector3.RIGHT, PI * 0.5)
	var hub := at + t * Vector3(0, 0.042, 0)
	_disc(b, hub, tilt, 0.218, 0.302, [[0.0, q.deep], [0.35, q.second], [0.7, q.pale], [1.0, q.second]], 36)
	R.ring(b, hub, tilt, 0.334, 0.017, 0.008, q.metal, null, true, 30)
	R.ring(b, hub, tilt, 0.219, 0.007, 0.007, q.metal, null, false, 24)
	for k in 5:
		var a := deg_to_rad([20.0, 95.0, 150.0, 215.0, 300.0][k])
		R.ball(b, hub + tilt * Vector3(sin(a), cos(a), 0) * 0.334, [0.034, 0.02, 0.028, 0.02, 0.026][k], [[q.gem2, q.gem, q.metal, q.gem2, q.gem][k]], 8, 5)
	for k in 6:
		var a := deg_to_rad([-52.0, -18.0, 24.0, 60.0, 130.0, 215.0][k])
		var y := [0.085, 0.14, 0.12, 0.07, 0.1, 0.11][k] as float
		var r: float = 0.187 if y < 0.1 else 0.168
		Weaver.star(b, at + t * Vector3(sin(a) * r, y, cos(a) * r), t * R.turned(rad_to_deg(a), -18.0), [0.018, 0.026, 0.02, 0.024, 0.024, 0.028][k], 4, q.metal, false, 0.34, 0.3)


## A flat band of cloth between two radii in the basis' face, seen from both sides.
static func _disc(b: Dictionary, at: Vector3, basis: Basis, r0: float, r1: float, tints: Array, n: int) -> void:
	for s: float in [1.0, -1.0]:
		var pts := []
		var cols := []
		for stop in R._stops(tints, 3):
			var line := []
			var tint := []
			for k in n + 1:
				var a := TAU * k / n
				line.append(at + basis * Vector3(sin(a), cos(a), 0) * lerpf(r0, r1, stop[0]) + basis.z * 0.002 * s)
				tint.append(stop[1])
			pts.append(line)
			cols.append(tint)
		R.weave(b, pts, cols, basis.z * s, true)


## ★350: a cloud with the wind in it: a brim of scrolling billows blown back, a curling peak.
static func _hat_cloud(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	var lobes := func(d: float) -> float: return 0.268 + 0.035 * absf(sin(deg_to_rad(d * 4.0))) + 0.085 * pow(0.5 - 0.5 * cos(deg_to_rad(d)), 2.0)
	R.brim(b, at, t, Vector2(0.17, 0.168), lobes,
		func(d: float, u: float) -> float: return u * u * (0.05 * absf(sin(deg_to_rad(d * 4.0))) + 0.02 - 0.03 * absf(sin(deg_to_rad(d)))),
		[[0.0, q.main], [0.55, q.second], [1.0, q.pale]], [[0.0, q.band], [0.75, q.band], [0.75, q.pale], [1.0, q.pale]], GearFinish.pearl(q.pale), 0.017, 48, 4)
	var line := [Vector3(0, -0.012, 0), Vector3(-0.004, 0.1, -0.008), Vector3(-0.026, 0.2, -0.025), Vector3(-0.012, 0.295, -0.04), Vector3(0.062, 0.34, -0.05), Vector3(0.125, 0.3, -0.055), Vector3(0.118, 0.235, -0.055), Vector3(0.07, 0.235, -0.055)]
	var peak := _cone(b, at, t, line, 0.184, 0.012, 0.72, [q.main, q.main, q.second, q.pale, q.pale], 0.0, 2)
	R.ball(b, peak[-1], 0.02, [q.gem2], 8, 4)
	# Billows rolled round the crown.
	for k in 7:
		var deg := (k - 3) * 38.0
		var turn := t * R.turned(deg, 4.0)
		var big := k % 2 == 1
		var root := at + t * Vector3(sin(deg_to_rad(deg)) * 0.188, 0.045 if big else 0.032, cos(deg_to_rad(deg)) * 0.186)
		R.scroll(b, root, turn, 0.052 if big else 0.038, 1.4, 0.013, 0.016, GearFinish.pearl(q.pale), null, -100.0, 1.0 if deg >= 0.0 else -1.0, false, 11)
	R.girdle(b, at + t * Vector3(0, 0.008, 0), t, Vector2(0.182, 0.18), 0.026, q.metal, q.band, 24, 0.011)
	# Crystal feathers at the temples, blown back.
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var turn := t * Basis(Vector3.UP, s * (PI * 0.5 - 0.1)) * R.spun(s * (62.0 - 24.0 * k))
			R.leaf(b, at + t * Vector3(s * 0.197, 0.03 + 0.012 * k, 0.03 - 0.02 * k), turn, 0.19 - 0.03 * k, 0.05, "leaf", q.metal, [q.main, q.second], 0.02, 0.2, 0.0, 0.003, 4, 0.2, q.second)
	R.stone(b, at + t * Vector3(0, 0.05, 0.212), t, Vector3(0.046, 0.058, 0.024), q.gem, q.metal, "drop")


## ★500: no hat at all: a diadem of white gold on the brow, a star floating over the head
## and heaven's armillary standing behind it.
static func _diadem(b: Dictionary, q: Dictionary) -> void:
	var t := Basis(Vector3.RIGHT, deg_to_rad(-12.0))
	var at := Vector3(0, 0.222, -0.022)
	R.girdle(b, at, t, Vector2(0.205, 0.2), 0.026, q.metal, GearFinish.pearl(Color("ffffff")), 30, 0.009)
	for k in 9:
		var deg := (k - 4) * 21.0
		var turn := t * R.turned(deg, 6.0)
		var tall := [0.05, 0.062, 0.055, 0.085, 0.13, 0.085, 0.055, 0.062, 0.05][k] as float
		var root := at + t * Vector3(sin(deg_to_rad(deg)) * 0.209, 0.01, cos(deg_to_rad(deg)) * 0.204)
		R.leaf(b, root, turn, tall, tall * 0.42, "leaf", q.metal, [GearFinish.pearl(Color("ffffff")), q.second] if k % 2 == 0 else [q.metal, q.metal], 0.012, 0.18, 0.0, 0.0, 4, 0.24, q.metal)
		if k % 2 == 1:
			R.stone(b, root + turn * Vector3(0, tall + 0.008, 0.01), turn, Vector3(0.02, 0.02, 0.014), GearFinish.pearl(Color("fffaff")), null, "oval", 8)
	R.stone(b, at + t * Vector3(0, 0.018, 0.216), t, Vector3(0.04, 0.054, 0.022), q.gem, q.metal, "drop")
	for s: float in [-1.0, 1.0]:
		R.stone(b, at + t * (R.turned(s * 42.0) * Vector3(0, 0.0, 0.214)), t * R.turned(s * 42.0), Vector3(0.026, 0.026, 0.014), q.gem2, q.metal, "oval", 8)
	# The armillary over the crown: a great ring of days standing clear round the hair, its
	# two ecliptics level above the head (upright behind it they caged the hair in play).
	var sun := Vector3(0, 0.36, -0.16)
	R.ring(b, sun, I, 0.262, 0.017, 0.011, q.metal, GearFinish.pearl(Color("ffffff")), true, 32, -124.0, 124.0)
	var globe := Vector3(0, 0.485, -0.04)
	R.ring(b, globe, Basis.from_euler(Vector3(1.36, 0.0, 0.3)), 0.176, 0.0085, 0.008, q.metal, null, true, 24)
	R.ring(b, globe, Basis.from_euler(Vector3(1.78, 0.0, -0.3)), 0.176, 0.0085, 0.008, q.metal, null, true, 24)
	for k in 12:
		if k in [5, 6, 7]:
			continue
		var turn := R.spun(30.0 * k)
		var big := k % 3 == 0
		R.leaf(b, sun + turn * Vector3(0, 0.274, 0), turn, 0.13 if big else 0.07, 0.046 if big else 0.034, "point", q.metal, [GearFinish.pearl(Color("ffffff")), q.second] if big else [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 3, 0.24, q.metal)
		if big:
			R.stone(b, sun + turn * Vector3(0, 0.262, 0.01), turn, Vector3(0.028, 0.028, 0.014), q.gem, q.metal, "oval", 8)
	# The star that never touches the head.
	var high := Vector3(0, 0.485, -0.04)
	Weaver.star(b, high, I, 0.062, 8, q.metal, false, 0.34, 0.3, 1.5, 1.25)
	R.ball(b, high, 0.024, [GearFinish.pearl(Color("ffffff"))], 8, 5)


## Chatur, the Infinite Arcana: the archmage's hat grown into a temple spire: a brim swept
## up in flames of gold, seven tiers narrowing to a star.
static func _hat_arcana(b: Dictionary, at: Vector3, t: Basis, q: Dictionary) -> void:
	R.brim(b, at, t, Vector2(0.17, 0.168), func(d: float) -> float: return 0.285 + 0.075 * pow(absf(sin(deg_to_rad(d))), 2.0),
		func(d: float, u: float) -> float: return u * u * (0.115 * pow(absf(sin(deg_to_rad(d))), 2.2) + 0.018) - u * 0.006,
		[[0.0, q.deep], [0.5, q.main], [0.7, q.main], [0.7, q.band], [1.0, q.band]], [[0.0, q.deep], [0.25, q.band], [1.0, q.band]], q.metal, 0.012, 40, 4)
	# The tiers: a bowl of night silk, a gold ring with leaves, again and again.
	var y := -0.01
	var r := 0.186
	for k in 5:
		var tall := [0.072, 0.048, 0.038, 0.031, 0.026][k] as float
		var next := r * [0.74, 0.74, 0.72, 0.7, 0.62][k] as float
		var c := R.cut(at, [Vector4(y + tall, next, next, 0), Vector4(y + tall * 0.55, lerpf(next, r, 0.7), lerpf(next, r, 0.7), 0), Vector4(y, r, r, 0)], -180.0, 180.0, 0, 0.0, Callable(), t)
		R.cloth(b, c, [[0.0, q.deep], [1.0, q.main]], 16, 2, null, 0.0)
		R.band(b, at + t * Vector3(0, y, 0), t, Vector2(r, r), [[0.016, -0.004], [0.002, 0.012], [-0.014, 0.0]], [q.metal, q.metal, q.metal], 18)
		var n := [8, 8, 6, 6, 0][k] as int
		for j in n:
			var deg := 360.0 * j / n
			if k == 0 and j == 0:
				continue
			R.leaf(b, at + t * Vector3(sin(deg_to_rad(deg)) * (r + 0.008), y + 0.004, cos(deg_to_rad(deg)) * (r + 0.008)), t * R.turned(deg, -12.0), tall * 1.05, r * 0.42, "flame", q.metal, [q.gem2, q.second] if j % 2 == 0 else [q.metal, q.metal], -0.004, 0.2, 0.0, 0.0, 2, 0.26)
		y += tall
		r = next
	R.tube(b, [at + t * Vector3(0, y - 0.005, 0), at + t * Vector3(0, y + 0.022, 0), at + t * Vector3(0, y + 0.075, 0)], [r * 1.25, r * 0.7, 0.003], [q.metal, q.metal], 8)
	Weaver.star(b, at + t * Vector3(0, y + 0.092, 0), t, 0.046, 8, q.metal, false, 0.34, 0.3, 1.5)
	# Flames of gold at the temples.
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var turn := t * Basis(Vector3.UP, s * 0.55) * R.spun(s * (16.0 + 24.0 * k))
			R.leaf(b, at + t * Vector3(s * (0.2 + 0.018 * k), 0.012 + 0.006 * k, 0.03 - 0.035 * k), turn, 0.2 - 0.03 * k, 0.07, "flame", q.metal, [q.main, q.second], 0.0, 0.2, -s * 0.055, 0.004, 5, 0.26, q.metal)
	_star(b, at + t * Vector3(0, 0.07, 0.288), t, 0.066, q)


# --- The robe ----------------------------------------------------------------------

## A mantle over the shoulders: [param r] half widths at its hem, [param low] how far down.
static func _mantle(q: Dictionary, low: float, r: Vector2, gap: float, hem := Callable(), folds := 0, deep := 0.0, top := 0.112) -> Dictionary:
	return R.cut(Vector3(0, 0, -0.008), [Vector4(top, 0.054, 0.056, 0), Vector4(top - 0.022, 0.098, 0.082, 0), Vector4(lerpf(top - 0.022, -low, 0.45), lerpf(0.098, r.x, 0.72), lerpf(0.082, r.y, 0.72), 0), Vector4(-low, r.x, r.y, 0)], gap, 360.0 - gap, folds, deep, hem)


## The back: a cape or a train, from the shoulders to [param foot] below the chest bone.
static func _back(foot: float, wide: float, out: float, spread := 56.0, folds := 9, deep := 0.013, hem := Callable()) -> Dictionary:
	return R.cut(Vector3(0, 0, -0.008), [Vector4(0.088, 0.125, 0.088, 0), Vector4(-0.01, 0.17, 0.14, 0), Vector4(-foot * 0.45, lerpf(0.17, wide, 0.45), lerpf(0.14, out, 0.4), 0), Vector4(-foot * 0.78, lerpf(0.17, wide, 0.8), lerpf(0.14, out, 0.74), 0), Vector4(-foot, wide, out, 0)], 180.0 - spread, 180.0 + spread, folds, deep, hem)


## The tails of a short coat with no cape over it, and of the shirt in its opening: they stay
## in the belt when the hero leans into a run, so the body's own clothes never show there.
static func _tails(b: Dictionary, tunic: Color, coat: Color, open: float) -> void:
	var rows := [Vector4(-0.095, 0.133, 0.113, 0), Vector4(-0.138, 0.128, 0.105, 0), Vector4(-0.2, 0.114, 0.086, 0)]
	var c := Vector3(0, 0, -0.006)
	R.cloth(b, R.cut(c, rows, open, 360.0 - open), [[0.0, coat.darkened(0.1)], [1.0, coat.darkened(0.2)]], 20, 3, null, 0.0)
	R.cloth(b, R.cut(c, rows.map(func(v: Vector4) -> Vector4: return Vector4(v.x, v.y - 0.004, v.z - 0.004, v.w)), -open - 10.0, open + 10.0), [[0.0, tunic.darkened(0.08)], [1.0, tunic.darkened(0.16)]], 6, 3, null, 0.0)


## The tunic under everything, open at the throat, and a waistcoat over it.
static func _bodice(b: Dictionary, q: Dictionary, tunic: Color, coat: Color, open := 24.0) -> void:
	var c := Vector3(0, 0, -0.006)
	var rows := [Vector4(0.092, 0.084, 0.078, 0.004), Vector4(0.05, 0.118, 0.1, 0.002), Vector4(-0.03, 0.13, 0.11, 0), Vector4(-0.115, 0.134, 0.114, 0)]
	var under := R.cut(c, rows.map(func(v: Vector4) -> Vector4: return Vector4(v.x, v.y - 0.004, v.z - 0.004, v.w)), -open - 10.0, open + 10.0)
	R.cloth(b, under, [[0.0, tunic], [1.0, tunic.darkened(0.1)]], 8, 3, null, 0.0)
	var over := R.cut(c, rows, open, 360.0 - open)
	R.cloth(b, over, [[0.0, coat], [1.0, coat.darkened(0.12)]], 22, 3, null, 0.0)
	if q.g == 0:
		_tails(b, tunic, coat, open)
	R.edges(b, over, 0.013, q.metal if q.g > 0 else (q.main as Color).darkened(0.3), 0.005, 4)


## A collar standing round the neck, open in front by [param gap] degrees: [param high] at
## the back, leaning out.
static func _collar(b: Dictionary, q: Dictionary, high: float, wide: float, gap: float, field: Color, inner: Color, peak := Callable()) -> Dictionary:
	var c := R.cut(Vector3(0, 0.092, -0.012), [Vector4(0.0, 0.074, 0.068, 0), Vector4(high * 0.5, 0.074 + wide * 0.34, 0.068 + wide * 0.34, 0), Vector4(high, 0.074 + wide, 0.068 + wide, 0)], gap, 360.0 - gap, 0, 0.0, peak)
	R.cloth(b, c, [[0.0, field], [1.0, field]], 20, 2, inner, 0.0)
	return c


static func _chest(b: Dictionary, q: Dictionary) -> void:
	match int(q.g):
		NOVICE: _chest_novice(b, q)
		SCHOLAR: _chest_scholar(b, q)
		OFFICER: _chest_officer(b, q)
		CHAMPION: _chest_champion(b, q)
		STAR: _chest_star(b, q)
		CRYSTAL: _chest_crystal(b, q)
		ASTROLABE: _chest_astrolabe(b, q)
		ECLIPSE: _chest_eclipse(b, q)
		TEMPLE: _chest_temple(b, q)
		GALAXY: _chest_galaxy(b, q)
		CLOUD: _chest_cloud(b, q)
		HEAVEN: _chest_heaven(b, q)
		ARCANA: _chest_arcana(b, q)


static func _chest_novice(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.main, 20.0)
	var m := _mantle(q, 0.012, Vector2(0.186, 0.158), 16.0, func(d: float) -> float: return 0.018 * sin(deg_to_rad(d * 3.0)), 8, 0.007)
	R.cloth(b, m, [[0.0, q.deep], [0.8, q.main], [1.0, q.main]], 32, 3)
	R.border(b, m, 0.9, 1.01, (q.second as Color).darkened(0.1), 0.004, 32)
	# A hood lies on the back.
	var hood := R.cut(Vector3(0, 0.02, -0.03), [Vector4(0.09, 0.07, 0.05, 0), Vector4(0.06, 0.1, 0.09, 0), Vector4(-0.01, 0.105, 0.105, 0), Vector4(-0.07, 0.045, 0.07, 0)], 100.0, 260.0, 0, 0.0, func(d: float) -> float: return 0.05 * pow(maxf(0.0, -cos(deg_to_rad(d))), 4.0))
	R.cloth(b, hood, [[0.0, q.main], [1.0, q.deep]], 14, 4, null, 0.0)
	R.border(b, hood, -0.02, 0.14, (q.second as Color).darkened(0.1), 0.006, 14)
	R.knob(b, Vector3(0, 0.072, 0.092), I, 0.017, 0.012, Color("d8b070"))
	# The satchel's strap and a roll of maps across the back.
	var strap := []
	var outs := []
	for i in 9:
		var a := deg_to_rad(lerpf(-46.0, 118.0, i / 8.0))
		strap.append(Vector3(sin(a) * 0.142, lerpf(0.075, -0.1, i / 8.0), cos(a) * 0.122 - 0.006))
		outs.append(Vector3(sin(a), 0, cos(a)))
	R.strap(b, strap, outs, [0.012, 0.012, 0.012, 0.012, 0.012, 0.012, 0.012, 0.012, 0.012], 0.005, q.second, null, false)


static func _chest_scholar(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.main, 24.0)
	var m := _mantle(q, 0.03, Vector2(0.182, 0.152), 20.0, Callable(), 8, 0.007)
	R.cloth(b, m, [[0.0, q.main], [0.76, q.main], [0.76, q.band], [1.0, q.band]], 32, 3)
	R.border(b, m, 0.93, 1.02, q.metal, 0.005, 32)
	R.border(b, m, 0.72, 0.78, q.metal, 0.003, 32)
	R.edges(b, m, 0.012, q.metal, 0.005, 5)
	_collar(b, q, 0.042, 0.02, 30.0, q.band, q.deep)
	# A cravat with a pin.
	for k in 2:
		R.petal(b, Vector3(0, 0.086 - 0.02 * k, 0.088 + 0.006 * k), I, 0.1 - 0.026 * k, 0.062 - 0.012 * k, "point", q.pale, [q.pale, (q.pale as Color).darkened(0.08)], 0.006, 0.2, 0.0, 0.0, 4)
	R.stone(b, Vector3(0, 0.072, 0.108), I, Vector3(0.026, 0.026, 0.013), q.gem, q.metal)
	var c := _back(0.36, 0.246, 0.252, 52.0, 9, 0.011)
	R.cloth(b, c, [[0.0, q.main], [0.84, q.deep], [0.84, q.band], [1.0, q.band]], 26, 5, q.lining)
	R.border(b, c, 0.96, 1.015, q.metal, 0.005, 26)


static func _chest_officer(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.main, 26.0)
	for k in 2:
		var m := _mantle(q, 0.05 - 0.055 * k, Vector2(0.196 - 0.028 * k, 0.166 - 0.022 * k), 22.0, Callable(), 8, 0.007, 0.112 + 0.006 * k)
		R.cloth(b, m, [[0.0, q.main], [0.78, q.main], [0.78, q.band], [1.0, q.band]] if k == 0 else [[0.0, q.second], [1.0, q.second]], 32, 3)
		R.border(b, m, 0.92, 1.02, q.metal, 0.005, 32)
		R.edges(b, m, 0.012, q.metal, 0.005, 5)
	_collar(b, q, 0.052, 0.026, 32.0, q.band, q.deep)
	var peg := R.cut(Vector3(0, 0.092, -0.012), [Vector4(0.045, 0.1, 0.094, 0), Vector4(0.056, 0.102, 0.096, 0)], 32.0, 328.0)
	R.border(b, peg, 0.0, 1.0, q.metal, 0.005, 22)
	# Aiguillettes: gold cords looped from shoulder to clasp.
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var line := Tailor.curve([Vector3(s * 0.112, 0.078, 0.074), Vector3(s * (0.1 - 0.01 * k), 0.0 - 0.028 * k, 0.13), Vector3(s * 0.04, -0.005 - 0.024 * k, 0.142), Vector3(s * 0.012, 0.062, 0.112)], 3)
			var radii := []
			for i in line.size():
				radii.append(0.0055)
			R.strap(b, line, Vector3(s * 0.3, 0.1, 1), radii, 0.006, q.metal, null, false)
	_star(b, Vector3(0, 0.064, 0.116), I, 0.04, q)
	var c := _back(0.4, 0.255, 0.245, 54.0, 9, 0.012)
	R.cloth(b, c, [[0.0, q.main], [0.82, q.deep], [0.82, q.band], [1.0, q.band]], 28, 5, q.lining)
	R.border(b, c, 0.955, 1.015, q.metal, 0.006, 28)
	R.border(b, c, 0.8, 0.84, q.metal, 0.004, 28)
	R.edges(b, c, 0.014, q.metal, 0.005, 6)


static func _chest_champion(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.main, 26.0)
	var c := _back(0.43, 0.275, 0.27, 56.0, 9, 0.013, func(d: float) -> float: return 0.03 * absf(cos(deg_to_rad(d * 4.5))))
	R.cloth(b, c, [[0.0, q.main], [0.5, q.deep], [0.8, q.deep], [0.8, q.band], [1.0, q.band]], 28, 4, q.pale)
	R.border(b, c, 0.95, 1.015, q.metal, 0.006, 32)
	R.border(b, c, 0.78, 0.82, q.metal, 0.004, 32)
	R.edges(b, c, 0.014, q.metal, 0.005, 6)
	_constellation(b, c, [Vector3(148, 0.44, 0.02), Vector3(163, 0.56, 0.016), Vector3(180, 0.5, 0.024), Vector3(196, 0.62, 0.016), Vector3(212, 0.54, 0.022)], q)
	var star := func(d: float) -> float: return 0.045 * absf(cos(deg_to_rad(d * 5.0)))
	var m := _mantle(q, 0.03, Vector2(0.2, 0.17), 18.0, star, 0, 0.0)
	R.cloth(b, m, [[0.0, q.main], [0.72, q.main], [0.72, q.band], [1.0, q.band]], 36, 3)
	R.border(b, m, 0.93, 1.03, q.metal, 0.006, 36)
	R.border(b, m, 0.69, 0.75, q.metal, 0.004, 36)
	R.edges(b, m, 0.013, q.metal, 0.005, 5)
	var k := _collar(b, q, 0.07, 0.04, 42.0, q.band, q.main)
	R.border(b, k, 0.82, 1.04, q.metal, 0.005, 20)
	_stole(b, q, 0.1, 9.0, 32.0)
	_star(b, Vector3(0, 0.062, 0.12), I, 0.046, q)


## Two bands of brocade down the front.
static func _stole(b: Dictionary, q: Dictionary, low: float, from: float, to: float) -> void:
	var c := R.cut(Vector3(0, 0, -0.006), [Vector4(0.08, 0.1, 0.09, 0.002), Vector4(0.04, 0.128, 0.114, 0), Vector4(-0.03, 0.14, 0.124, 0), Vector4(-low, 0.148, 0.134, 0)])
	for s: float in [-1.0, 1.0]:
		R.stripe(b, c, s * from, s * to, 0.0, 1.0, q.band, q.metal, 0.005, 4, 0.2)


## ★50: a mantle of great star leaves over the shoulders.
static func _chest_star(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.main, 26.0)
	var c := _back(0.42, 0.285, 0.275, 56.0, 9, 0.013, func(d: float) -> float: return 0.05 * absf(cos(deg_to_rad(d * 2.0))))
	R.cloth(b, c, [[0.0, q.main], [0.55, q.deep], [0.8, q.deep], [0.8, q.band], [1.0, q.band]], 28, 4, q.pale)
	R.border(b, c, 0.95, 1.015, q.metal, 0.0065, 32)
	R.border(b, c, 0.78, 0.82, q.metal, 0.004, 32)
	R.edges(b, c, 0.015, q.metal, 0.005, 6)
	_constellation(b, c, [Vector3(146, 0.5, 0.022), Vector3(160, 0.62, 0.017), Vector3(178, 0.55, 0.026), Vector3(194, 0.68, 0.018), Vector3(214, 0.56, 0.024)], q)
	# Two courses of leaves, silk under gold-edged brocade.
	R.petals(b, Vector3(0, 0.086, -0.008), Vector2(0.1, 0.088), 10, 24.0, 336.0, 40.0, 0.15, 0.115, "point", q.metal, [q.second, q.second, q.main], 0.02, 0.14, 0.0, 4, 0.18)
	R.petals(b, Vector3(0, 0.1, -0.008), Vector2(0.078, 0.07), 9, 14.0, 346.0, 52.0, 0.105, 0.085, "point", q.metal, [q.deep, q.band], 0.018, 0.14, 0.0, 4, 0.2)
	var k := _collar(b, q, 0.06, 0.035, 40.0, q.band, q.second)
	R.border(b, k, 0.8, 1.04, q.metal, 0.005, 20)
	_stole(b, q, 0.1, 9.0, 34.0)
	_star(b, Vector3(0, 0.05, 0.13), I, 0.062, q)


## ★100: a fan of silver and ice standing behind the head.
static func _chest_crystal(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.main, 26.0)
	var c := _back(0.45, 0.29, 0.285, 56.0, 9, 0.013, func(d: float) -> float: return 0.045 * absf(cos(deg_to_rad(d * 4.5))))
	R.cloth(b, c, [[0.0, q.main], [0.6, q.deep], [0.82, q.second], [1.0, q.pale]], 32, 5, q.second)
	R.border(b, c, 0.95, 1.015, q.metal, 0.0065, 36)
	R.edges(b, c, 0.016, q.metal, 0.005, 6)
	for k in 3:
		var s := R.seat(c, [152.0, 180.0, 208.0][k], [0.6, 0.7, 0.6][k], 0.006)
		R.stone(b, s.origin, s.basis, Vector3(0.04, 0.09, 0.02) if k == 1 else Vector3(0.028, 0.064, 0.016), q.gem, q.metal, "leaf")
	for k in 2:
		var m := _mantle(q, 0.045 - 0.055 * k, Vector2(0.202 - 0.026 * k, 0.172 - 0.02 * k), 20.0, func(d: float) -> float: return 0.034 * absf(cos(deg_to_rad(d * 4.5))), 0, 0.0, 0.112 + 0.006 * k)
		R.cloth(b, m, [[0.0, q.main], [1.0, q.main]] if k == 0 else [[0.0, q.band], [1.0, q.band]], 36, 3)
		R.border(b, m, 0.91, 1.03, q.metal, 0.006, 36)
		R.edges(b, m, 0.013, q.metal, 0.005, 5)
	_fan(b, q, 9, 0.17, 0.066, "point", [q.band, q.second])
	_stole(b, q, 0.1, 9.0, 32.0)
	_star(b, Vector3(0, 0.054, 0.126), I, 0.05, q, 8, false)
	R.stone(b, Vector3(0, 0.052, 0.138), I, Vector3(0.036, 0.066, 0.022), q.gem, q.metal, "leaf")


## A standing collar of [param n] tall leaves, fanned behind the head.
static func _fan(b: Dictionary, q: Dictionary, n: int, high: float, wide: float, shape: String, field: Array, from := 74.0, lean := 34.0) -> void:
	for k in n:
		var deg := lerpf(from, 360.0 - from, (k + 0.5) / n)
		var mid := 1.0 - absf(deg - 180.0) / (180.0 - from)
		var turn := R.turned(deg, lean)
		R.leaf(b, Vector3(sin(deg_to_rad(deg)) * 0.098, 0.07, cos(deg_to_rad(deg)) * 0.086 - 0.014), turn, high * (0.72 + 0.28 * mid), wide, shape, q.metal, field, 0.012, 0.12, 0.0, 0.0, 3, 0.2, (field[-1] as Color).darkened(0.1))


## ★150: a half mantle over the left shoulder, held by a great astrolabe.
static func _chest_astrolabe(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.main, 26.0)
	var c := _back(0.47, 0.3, 0.31, 58.0, 9, 0.014)
	R.cloth(b, c, [[0.0, q.main], [0.5, q.deep], [0.78, q.deep], [0.78, q.band], [1.0, q.band]], 30, 5, q.pale)
	R.border(b, c, 0.95, 1.015, q.metal, 0.007, 34)
	R.border(b, c, 0.755, 0.8, q.metal, 0.004, 34)
	R.edges(b, c, 0.016, q.metal, 0.005, 6)
	var s := R.seat(c, 180.0, 0.56, 0.01)
	R.ring(b, s.origin, s.basis, 0.066, 0.009, 0.008, q.metal, null, false, 24)
	_star(b, s.origin, s.basis, 0.05, q, 8, false)
	_constellation(b, c, [Vector3(140, 0.36, 0.02), Vector3(152, 0.5, 0.022), Vector3(147, 0.66, 0.018)], q)
	_constellation(b, c, [Vector3(220, 0.36, 0.02), Vector3(208, 0.5, 0.022), Vector3(213, 0.66, 0.018)], q)
	# One side of the mantle falls to the hip over the left arm: a half cloak.
	var lean := func(d: float) -> float: return pow(sin(PI * clampf((d - 14.0) / 176.0, 0.0, 1.0)), 1.6)
	var m := _mantle(q, 0.03, Vector2(0.196, 0.166), 20.0, func(d: float) -> float: return 0.135 * float(lean.call(d)), 9, 0.007)
	m.swell = func(d: float) -> float: return 0.062 * float(lean.call(d))
	R.cloth(b, m, [[0.0, q.second], [0.76, q.second], [0.76, q.band], [1.0, q.band]], 36, 3)
	R.border(b, m, 0.93, 1.03, q.metal, 0.006, 36)
	R.border(b, m, 0.73, 0.785, q.metal, 0.004, 36)
	R.edges(b, m, 0.013, q.metal, 0.005, 5)
	var k := _collar(b, q, 0.085, 0.05, 44.0, q.band, q.second, func(d: float) -> float: return -0.03 * pow(absf(sin(deg_to_rad(d))), 6.0))
	R.border(b, k, 0.84, 1.03, q.metal, 0.006, 20)
	_stole(b, q, 0.1, 9.0, 32.0)
	_astrolabe(b, Vector3(0, 0.02, 0.13), Basis(Vector3.RIGHT, -0.08), 0.062, q)


## ★200: the eclipse over the heart, a train to the ground, a collar like two horns.
static func _chest_eclipse(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.second, q.main, 28.0)
	var c := _back(0.485, 0.33, 0.38, 60.0, 9, 0.016, func(d: float) -> float: return 0.02 * absf(cos(deg_to_rad(d * 4.5))) - 0.02)
	R.cloth(b, c, [[0.0, q.main], [0.4, q.deep], [0.72, q.deep], [0.72, q.second], [0.8, q.second], [0.8, q.band], [1.0, q.band]], 32, 5, q.second)
	R.border(b, c, 0.955, 1.015, q.metal, 0.0075, 36)
	R.border(b, c, 0.7, 0.735, q.metal, 0.004, 36)
	R.border(b, c, 0.785, 0.815, q.metal, 0.004, 36)
	R.edges(b, c, 0.017, q.metal, 0.006, 7)
	var s := R.seat(c, 180.0, 0.5, 0.012)
	R.ring(b, s.origin, s.basis, 0.07, 0.014, 0.01, q.metal, q.gem, false, 24)
	R.crescent(b, s.origin, s.basis, 0.052, 0.5, 90.0, 0.01, q.metal, null, false)
	for side: float in [-1.0, 1.0]:
		_constellation(b, c, [Vector3(180 + side * 40, 0.34, 0.02), Vector3(180 + side * 28, 0.46, 0.022), Vector3(180 + side * 34, 0.6, 0.02)], q)
	for k in 2:
		var m := _mantle(q, 0.05 - 0.06 * k, Vector2(0.206 - 0.03 * k, 0.176 - 0.024 * k), 22.0, func(d: float) -> float: return 0.04 * pow(absf(cos(deg_to_rad(d * 3.5))), 1.5), 0, 0.0, 0.112 + 0.006 * k)
		R.cloth(b, m, [[0.0, q.main], [1.0, q.deep]] if k == 0 else [[0.0, q.band], [1.0, q.band]], 36, 3)
		R.border(b, m, 0.91, 1.03, q.metal, 0.006, 36)
		R.edges(b, m, 0.013, q.metal, 0.005, 5)
	var k := _collar(b, q, 0.084, 0.062, 66.0, q.band, q.second, func(d: float) -> float: return -0.045 * pow(absf(sin(deg_to_rad(d))), 5.0) * (1.0 if cos(deg_to_rad(d)) < 0.0 else 1.12))
	R.border(b, k, 0.86, 1.03, q.metal, 0.007, 20)
	_stole(b, q, 0.1, 10.0, 34.0)
	# The emblem.
	var heart := Vector3(0, 0.026, 0.132)
	R.ring(b, heart, I, 0.05, 0.013, 0.014, q.metal, q.gem, false, 22)
	R.stone(b, heart, I, Vector3(0.076, 0.076, 0.02), GearFinish.gem(Color("1a0a26")), null)
	R.crescent(b, heart + Vector3(0, 0, 0.012), R.spun(-35.0), 0.036, 0.5, 90.0, 0.008, q.metal, null, false, 10)
	for j in 5:
		var turn := R.spun(180.0 + (j - 2) * 32.0)
		R.leaf(b, heart + turn * Vector3(0, 0.058, 0), turn, 0.034 if j != 2 else 0.055, 0.022, "point", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 2)


## เทพ: a chasuble of white with one broad band of blue down it, a round collar of pearls.
static func _chest_temple(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.main, 20.0)
	var c := _back(0.46, 0.29, 0.29, 56.0, 7, 0.012)
	R.cloth(b, c, [[0.0, q.main], [0.84, q.main], [0.84, q.band], [1.0, q.band]], 26, 4, q.second)
	R.border(b, c, 0.955, 1.015, q.metal, 0.006, 30)
	R.border(b, c, 0.82, 0.86, q.metal, 0.004, 30)
	R.stripe(b, c, 170.0, 190.0, 0.12, 0.85, q.band, q.metal, 0.006, 7, 0.14)
	R.edges(b, c, 0.013, q.metal, 0.005, 6)
	# The chasuble: pointed before and behind, broad on the shoulders.
	var m := _mantle(q, 0.05, Vector2(0.215, 0.168), 0.0, func(d: float) -> float: return 0.075 * pow(absf(cos(deg_to_rad(d))), 3.0))
	R.cloth(b, m, [[0.0, q.main], [0.8, q.main], [0.8, q.band], [1.0, q.band]], 36, 3)
	R.border(b, m, 0.94, 1.025, q.metal, 0.006, 36)
	R.border(b, m, 0.775, 0.815, q.metal, 0.004, 36)
	R.stripe(b, m, -13.0, 13.0, 0.3, 0.97, q.band, q.metal, 0.006, 5, 0.18)
	var neck := R.cut(Vector3(0, 0, -0.008), [Vector4(0.118, 0.062, 0.062, 0), Vector4(0.098, 0.1, 0.086, 0), Vector4(0.074, 0.122, 0.104, 0)])
	R.cloth(b, neck, [[0.0, q.band], [1.0, q.band]], 24, 2, null, 0.0)
	R.border(b, neck, 0.84, 1.08, q.metal, 0.007, 24)
	R.border(b, neck, -0.06, 0.16, q.metal, 0.006, 24)
	for k in 9:
		var s := R.seat(neck, (k - 4) * 26.0, 1.05, 0.006)
		R.stone(b, s.origin, s.basis, Vector3(0.018, 0.018, 0.013), GearFinish.pearl(Color("ffffff")), null, "oval", 6)
	_star(b, Vector3(0, 0.022, 0.146), Basis(Vector3.RIGHT, -0.16), 0.058, q)


## ★250: a galaxy's arm thrown round the shoulders, a nebula for a train.
static func _chest_galaxy(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.second, q.deep, 26.0)
	var c := _back(0.485, 0.335, 0.38, 60.0, 7, 0.018, func(d: float) -> float: return 0.035 * sin(deg_to_rad(d * 6.0)) - 0.03)
	R.cloth(b, c, [[0.0, q.deep], [0.4, q.deep], [0.62, q.main], [0.8, q.second], [1.0, q.pale]], 36, 7, q.second, 0.3)
	R.border(b, c, 0.955, 1.015, q.metal, 0.0075, 36)
	R.edges(b, c, 0.014, q.metal, 0.005, 7)
	var s := R.seat(c, 180.0, 0.5, 0.012)
	for arm in 2:
		R.scroll(b, s.origin, s.basis * R.spun(180.0 * arm), 0.085, 0.8, 0.012, 0.01, q.metal, q.gem if arm == 0 else q.gem2, 0.0, 1.0, false, 12, 0.2)
	R.stone(b, s.origin, s.basis, Vector3(0.036, 0.036, 0.02), q.gem2, q.metal)
	for k in 9:
		var spot := R.seat(c, [134.0, 146.0, 158.0, 166.0, 197.0, 206.0, 216.0, 226.0, 180.0][k], [0.36, 0.6, 0.3, 0.72, 0.74, 0.32, 0.62, 0.4, 0.8][k], 0.004)
		Weaver.star(b, spot.origin, spot.basis, [0.02, 0.016, 0.022, 0.018, 0.02, 0.018, 0.022, 0.016, 0.024][k], 4, q.metal, false, 0.34, 0.3)
	var m := _mantle(q, 0.045, Vector2(0.21, 0.178), 18.0, func(d: float) -> float: return 0.028 * sin(deg_to_rad(d * 5.0)), 0, 0.0)
	R.cloth(b, m, [[0.0, q.deep], [0.5, q.main], [1.0, q.second]], 36, 3)
	R.border(b, m, 0.92, 1.03, q.metal, 0.006, 36)
	R.edges(b, m, 0.012, q.metal, 0.005, 5)
	# The arm: a broad wave of silver and night rising from the right hip side round the neck.
	var path := []
	var outs := []
	var widths := []
	for i in 23:
		var u := i / 22.0
		var a := deg_to_rad(lerpf(52.0, 318.0, u))
		var r := lerpf(0.118, 0.215, pow(u, 1.2))
		path.append(Vector3(sin(a) * r, lerpf(0.135, 0.02, u) + 0.055 * sin(PI * u), cos(a) * r * 0.84 - 0.008))
		outs.append(Vector3(sin(a), 0.75, cos(a)))
		widths.append(0.006 + 0.034 * pow(sin(PI * clampf(u * 1.02, 0.0, 1.0)), 0.7))
	R.strap(b, path, outs, widths, 0.014, q.metal, q.second, true)
	_spiral(b, Vector3(0, 0.036, 0.142), Basis(Vector3.RIGHT, -0.1), 0.062, q)


## A spiral galaxy in relief: two arms round a lit heart.
static func _spiral(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, disc := true) -> void:
	if disc:
		R.K.board(b, at, basis, _circle(r * 1.02, 16), [[1.0, 0.0, q.metal], [0.92, r * 0.13, q.metal], [0.84, r * 0.05, q.deep], [0.0, r * 0.2, q.main]])
	for arm in 2:
		R.scroll(b, at + basis.z * r * 0.12, basis * R.spun(180.0 * arm + 20.0), r * 0.84, 0.82, r * 0.17, r * 0.16, q.gem if arm == 0 else q.gem2, (q.gem if arm == 0 else q.gem2) if r > 0.05 else null, 0.0, 1.0, false, 11, 0.24)
	R.stone(b, at + basis.z * r * 0.2, basis, Vector3(r * 0.5, r * 0.5, r * 0.3), q.gem2, null)


static func _circle(r: float, n: int) -> Array:
	var out := []
	for k in n:
		var a := TAU * k / n
		out.append(Vector2(sin(a), cos(a)) * r)
	return out


## ★350: a cloud collar, and a sash the wind holds up behind the shoulders.
static func _chest_cloud(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.main, 26.0)
	var c := _back(0.47, 0.31, 0.32, 58.0, 7, 0.016, func(d: float) -> float: return 0.05 * absf(sin(deg_to_rad(d * 3.0))) - 0.03)
	R.cloth(b, c, [[0.0, q.deep], [0.45, q.main], [0.75, q.second], [1.0, q.pale]], 36, 6, q.second)
	R.border(b, c, 0.95, 1.015, GearFinish.pearl(q.pale), 0.011, 36)
	for k in 5:
		var s := R.seat(c, 180.0 + (k - 2) * 23.0, [0.72, 0.62, 0.76, 0.62, 0.72][k], 0.004)
		R.scroll(b, s.origin, s.basis, 0.034 if k % 2 == 0 else 0.026, 1.3, 0.0085, 0.009, q.metal, null, -95.0, 1.0 if k < 3 else -1.0, false, 13)
	# The cloud collar: four great lobes, pearl on blue.
	var lobes := func(d: float) -> float: return 0.07 * pow(absf(cos(deg_to_rad(d * 2.0))), 0.6) - 0.02
	var m := _mantle(q, 0.03, Vector2(0.205, 0.172), 12.0, lobes, 0, 0.0)
	R.cloth(b, m, [[0.0, q.main], [0.68, q.main], [0.68, q.band], [1.0, q.band]], 36, 3)
	R.border(b, m, 0.9, 1.04, GearFinish.pearl(q.pale), 0.01, 36)
	R.border(b, m, 0.65, 0.71, q.metal, 0.004, 36)
	var k2 := _collar(b, q, 0.07, 0.045, 40.0, q.pale, q.second)
	R.border(b, k2, 0.8, 1.05, q.metal, 0.006, 20)
	# The sash: a great loop behind the shoulders, its ends blown past the hips.
	var line := []
	var ways := []
	for i in 21:
		var a := deg_to_rad(lerpf(-152.0, 152.0, i / 20.0))
		var out := Vector3(sin(a), cos(a), 0)
		line.append(Vector3(out.x * 0.36, out.y * 0.33 + 0.0, -0.17 - 0.09 * cos(a) + 0.1 * pow(absf(a) / 2.65, 3.0)))
		ways.append(out + Vector3(0, 0, 0.35))
	R.sash(b, line, ways, 0.075, [q.pale, q.main, q.second, q.pale, q.second, q.main, q.pale], q.metal, 1.0, Vector3(0, 0, -1))
	_star(b, Vector3(0, 0.062, 0.128), I, 0.05, q, 8, false)
	R.stone(b, Vector3(0, 0.06, 0.138), I, Vector3(0.042, 0.05, 0.022), q.gem, q.metal, "drop")


## ★500: petals of mother-of-pearl, a pectoral of jade, a white train.
static func _chest_heaven(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.pale, q.deep, 28.0)
	var c := _back(0.488, 0.345, 0.4, 60.0, 9, 0.016, func(d: float) -> float: return 0.03 * absf(cos(deg_to_rad(d * 4.5))) - 0.025)
	R.cloth(b, c, [[0.0, q.main], [0.7, q.main], [0.7, q.second], [0.79, q.second], [0.79, q.band], [1.0, q.band]], 36, 5, q.deep, 0.14)
	R.border(b, c, 0.955, 1.015, q.metal, 0.008, 40)
	R.border(b, c, 0.685, 0.715, q.metal, 0.004, 40)
	R.border(b, c, 0.775, 0.805, q.metal, 0.004, 40)
	R.edges(b, c, 0.016, q.metal, 0.006, 7)
	var s := R.seat(c, 180.0, 0.48, 0.01)
	_astrolabe(b, s.origin, s.basis, 0.085, q, false)
	for side: float in [-1.0, 1.0]:
		_constellation(b, c, [Vector3(180 + side * 42, 0.32, 0.022), Vector3(180 + side * 30, 0.44, 0.024), Vector3(180 + side * 38, 0.58, 0.022)], q)
	var pearl := GearFinish.pearl(Color("ffffff"))
	R.petals(b, Vector3(0, 0.082, -0.008), Vector2(0.104, 0.09), 11, 22.0, 338.0, 38.0, 0.165, 0.112, "round", q.metal, [q.second, q.second], 0.024, 0.16, 0.0, 5, 0.14)
	R.petals(b, Vector3(0, 0.094, -0.008), Vector2(0.088, 0.078), 10, 14.0, 346.0, 48.0, 0.125, 0.095, "round", q.metal, [pearl, pearl], 0.024, 0.18, 0.0, 5, 0.16)
	_fan(b, q, 7, 0.15, 0.085, "leaf", [pearl, q.second], 82.0, 30.0)
	# The pectoral.
	var heart := Basis(Vector3.RIGHT, -0.12)
	R.ring(b, Vector3(0, 0.05, 0.128), heart, 0.066, 0.012, 0.012, q.metal, pearl, false, 18, 96.0, 264.0)
	_star(b, Vector3(0, 0.03, 0.14), heart, 0.052, q, 8, false)
	R.stone(b, Vector3(0, 0.03, 0.15), heart, Vector3(0.046, 0.046, 0.024), q.gem, q.metal)
	for k in 5:
		var a := deg_to_rad(180.0 + (k - 2) * 32.0)
		R.drop(b, Vector3(sin(a) * 0.072, 0.05 + cos(a) * 0.076, 0.136), 0.034 if k != 2 else 0.05, q.gem if k == 2 else pearl, q.metal)


## Chatur: the sign of infinity over the heart, a collar of gold flame, plates and a train
## worked with the arcana.
static func _chest_arcana(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, q, q.deep, q.main, 26.0)
	var c := _back(0.49, 0.36, 0.42, 62.0, 9, 0.017, func(d: float) -> float: return 0.045 * pow(absf(cos(deg_to_rad(d * 4.5))), 1.4) - 0.045)
	R.cloth(b, c, [[0.0, q.main], [0.32, q.deep], [0.66, q.deep], [0.66, q.main], [0.78, q.main], [0.78, q.band], [1.0, q.band]], 36, 4, q.second)
	R.border(b, c, 0.95, 1.018, q.metal, 0.0095, 36)
	R.border(b, c, 0.645, 0.68, q.metal, 0.005, 36)
	R.border(b, c, 0.765, 0.8, q.metal, 0.005, 36)
	R.edges(b, c, 0.02, q.metal, 0.007, 7)
	var s := R.seat(c, 180.0, 0.46, 0.012)
	_infinity(b, s.origin, s.basis, 0.125, 0.017, 0.014, q, q.second)
	_star(b, s.origin + s.basis.z * 0.012, s.basis, 0.034, q, 8, false)
	for k in 7:
		var spot := R.seat(c, 180.0 + (k - 3) * 17.0, 0.72, 0.004)
		R.stone(b, spot.origin, spot.basis, Vector3(0.024, 0.036, 0.012), q.gem if k % 2 == 1 else q.gem2, q.metal, "leaf", 8)
	R.petals(b, Vector3(0, 0.084, -0.008), Vector2(0.106, 0.092), 11, 22.0, 338.0, 36.0, 0.172, 0.112, "flame", q.metal, [q.main, q.second], 0.03, 0.15, 0.004, 5, 0.2)
	R.petals(b, Vector3(0, 0.097, -0.008), Vector2(0.086, 0.076), 10, 14.0, 346.0, 48.0, 0.12, 0.09, "point", q.metal, [q.band, q.band], 0.022, 0.16, 0.0, 4, 0.22)
	_fan(b, q, 9, 0.21, 0.075, "flame", [q.main, q.second], 72.0, 36.0)
	_fan(b, q, 7, 0.135, 0.06, "flame", [q.band, q.metal], 80.0, 30.0)
	var heart := Basis(Vector3.RIGHT, -0.08)
	_stole(b, q, 0.1, 10.0, 34.0)
	_infinity(b, Vector3(0, 0.03, 0.15), heart, 0.112, 0.014, 0.014, q, q.gem2)
	_star(b, Vector3(0, 0.03, 0.166), heart, 0.056, q)


# --- Shoulders and sleeves ------------------------------------------------------------

## A sleeve flaring from the shoulder, short before the elbow, falling long behind it.
static func _sleeve(b: Dictionary, q: Dictionary, side: float, wide: float, long: float, fall: float, tints: Array, inner: Color, puff := 0.0, folds := 6, n := 24, hem := 0.1) -> Dictionary:
	var arm := Basis(Vector3.BACK, side * 0.56)
	var c := R.cut(Vector3(side * 0.004, 0.0, 0.0), [Vector4(0.045, 0.034, 0.044, 0), Vector4(0.0, 0.056 + puff, 0.066 + puff, 0), Vector4(-long * 0.5, 0.054 + puff * 0.6, 0.064 + puff * 0.6, 0), Vector4(-long * 0.78, lerpf(0.056, wide, 0.55), lerpf(0.066, wide, 0.55), -0.004), Vector4(-long, wide, wide * 1.08, -0.014)], -180.0, 180.0, folds, 0.006,
		func(d: float) -> float: return fall * pow(maxf(0.0, cos(deg_to_rad(d - side * 150.0))), 1.6) - 0.012, arm)
	R.cloth(b, c, tints, n, 5, inner, 0.2, 0.5)
	if hem > 0.0:
		R.border(b, c, 1.0 - hem, 1.02, q.metal, 0.0055, n)
	return c


## Where a shoulder's plates sit: on top of the arm, facing out and up.
static func _seat(side: float, lean := 0.0) -> Array:
	return [Vector3(side * 0.012, 0.01, 0.0), Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, lean)]


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var at := Vector3(side * 0.012, 0.01, 0.0)
	var out := Basis(Vector3.UP, side * PI * 0.5)
	var face := Basis(Vector3.UP, side * 0.62)
	match int(q.g):
		NOVICE:
			_sleeve(b, q, side, 0.066, 0.12, 0.012, [[0.0, q.main], [0.8, q.main], [0.8, (q.second as Color).darkened(0.1)], [1.0, (q.second as Color).darkened(0.1)]], q.pale, 0.012, 5, 20, 0.0)
		SCHOLAR:
			var c := _sleeve(b, q, side, 0.082, 0.14, 0.03, [[0.0, q.main], [0.7, q.main], [0.7, q.band], [1.0, q.band]], q.pale, 0.012, 6, 24)
			R.border(b, c, 0.67, 0.73, q.metal, 0.004, 24)
			R.K.dome(b, at, out, Vector3(0.08, 0.062, 0.072), 104.0, 88.0, 6.0, [q.second, q.main], q.metal, 10.0, 0.08, 10, 3, 0.2)
			R.stone(b, at + Vector3(side * 0.062, 0.036, 0.034), face * Basis(Vector3.RIGHT, -0.5), Vector3(0.022, 0.022, 0.011), q.gem, q.metal, "oval", 8)
		OFFICER:
			var c := _sleeve(b, q, side, 0.09, 0.15, 0.045, [[0.0, q.main], [0.66, q.main], [0.66, q.band], [1.0, q.band]], q.pale, 0.012, 6, 24)
			R.border(b, c, 0.63, 0.69, q.metal, 0.004, 24)
			# A stiff board with a fringe of gold.
			R.petals(b, at + Vector3(side * 0.05, 0.03, 0), Vector2(0.042, 0.066), 7, side * 90.0 - 88.0, side * 90.0 + 88.0, 14.0, 0.05, 0.026, "straight", q.metal, [q.metal, q.metal], 0.006, 0.2, 0.0, 2)
			R.K.dome(b, at, out, Vector3(0.094, 0.066, 0.084), 104.0, 88.0, 16.0, [q.second, q.main], q.metal, 0.0, 0.1, 10, 3, 0.24)
			_star(b, at + Vector3(side * 0.05, 0.062, 0.022), face * Basis(Vector3.RIGHT, -0.9), 0.034, q)
		CHAMPION:
			var c := _sleeve(b, q, side, 0.1, 0.16, 0.06, [[0.0, q.main], [0.64, q.main], [0.64, q.band], [1.0, q.band]], q.pale, 0.012, 6, 24)
			R.border(b, c, 0.61, 0.67, q.metal, 0.004, 24)
			R.K.dome(b, at + Vector3(side * 0.01, -0.02, 0), out, Vector3(0.1, 0.07, 0.092), 100.0, 60.0, -12.0, [q.deep, q.main], q.metal, 16.0, 0.12, 12, 3, 0.2)
			R.K.dome(b, at, out, Vector3(0.094, 0.07, 0.088), 106.0, 88.0, 10.0, [q.metal, q.metal], q.metal, 14.0, 0.1, 12, 3, 0.2)
			_star(b, at + Vector3(side * 0.066, 0.056, 0.026), face * Basis(Vector3.RIGHT, -0.7), 0.05, q)
		STAR: _shoulder_star(b, q, side, at, out, face)
		CRYSTAL: _shoulder_crystal(b, q, side, at, out)
		ASTROLABE: _shoulder_globe(b, q, side, at, out)
		ECLIPSE: _shoulder_eclipse(b, q, side, at, out)
		TEMPLE: _shoulder_temple(b, q, side, at)
		GALAXY: _shoulder_galaxy(b, q, side, at, out)
		CLOUD: _shoulder_cloud(b, q, side, at, out)
		HEAVEN: _shoulder_heaven(b, q, side, at, out)
		ARCANA: _shoulder_arcana(b, q, side, at, out)


## The points of a star thrown over the shoulder, one great leaf outward.
static func _shoulder_star(b: Dictionary, q: Dictionary, side: float, at: Vector3, out: Basis, face: Basis) -> void:
	var c := _sleeve(b, q, side, 0.115, 0.165, 0.075, [[0.0, q.main], [0.6, q.main], [0.6, q.band], [1.0, q.band]], q.pale, 0.012, 6, 24)
	R.border(b, c, 0.57, 0.63, q.metal, 0.004, 24)
	R.petals(b, at + Vector3(side * 0.012, 0.024, 0), Vector2(0.03, 0.04), 5, side * 90.0 - 118.0, side * 90.0 + 118.0, 50.0, func(d: float) -> float: return 0.15 if absf(wrapf(d - side * 90.0, -180.0, 180.0)) < 20.0 else 0.118, 0.094, "point", q.metal, [q.second, q.main], 0.03, 0.18, 0.006, 5, 0.2)
	R.K.dome(b, at + Vector3(0, 0.012, 0), out, Vector3(0.076, 0.066, 0.074), 180.0, 88.0, 22.0, [q.metal, q.metal], q.metal, 0.0, 0.08, 14, 3, 0.2)
	_star(b, at + Vector3(side * 0.05, 0.064, 0.03), face * Basis(Vector3.RIGHT, -0.75), 0.046, q)


## Two tiers of silver lames, a crest of ice.
static func _shoulder_crystal(b: Dictionary, q: Dictionary, side: float, at: Vector3, out: Basis) -> void:
	var c := _sleeve(b, q, side, 0.112, 0.17, 0.075, [[0.0, q.main], [0.6, q.main], [0.6, q.second], [1.0, q.pale]], q.second, 0.012, 6, 24)
	R.border(b, c, 0.57, 0.63, q.metal, 0.004, 24)
	R.K.dome(b, at + Vector3(side * 0.012, -0.03, 0), out, Vector3(0.112, 0.074, 0.1), 100.0, 56.0, -16.0, [q.main, q.second], q.metal, 22.0, 0.16, 12, 3, 0.2)
	R.K.dome(b, at + Vector3(side * 0.004, 0.0, 0), out, Vector3(0.102, 0.076, 0.094), 106.0, 88.0, 14.0, [q.steel, q.steel], q.metal, 20.0, 0.14, 12, 3, 0.2)
	for k in 3:
		var lean := Basis(Vector3.BACK, -side * [0.1, 0.55, 1.05][k]) * Basis(Vector3.RIGHT, -0.12)
		Weaver.crystal(b, at + Vector3(side * [0.018, 0.05, 0.078][k], [0.055, 0.05, 0.026][k], -0.004), lean, [0.042, 0.05, 0.036][k], [0.115, 0.15, 0.1][k], q.gem if k == 1 else q.gem2, false, 6, 0.42)
	R.stone(b, at + Vector3(side * 0.07, 0.03, 0.052), Basis(Vector3.UP, side * 0.8) * Basis(Vector3.RIGHT, -0.4), Vector3(0.028, 0.044, 0.018), q.gem, q.metal, "leaf")


## The globe of heaven on each shoulder, its gold meridians, its horizon.
static func _shoulder_globe(b: Dictionary, q: Dictionary, side: float, at: Vector3, out: Basis) -> void:
	var c := _sleeve(b, q, side, 0.118, 0.17, 0.08, [[0.0, q.main], [0.58, q.main], [0.58, q.band], [1.0, q.band]], q.pale, 0.008, 6, 24)
	R.border(b, c, 0.55, 0.61, q.metal, 0.004, 24)
	R.K.dome(b, at + Vector3(side * 0.012, -0.034, 0), out, Vector3(0.116, 0.07, 0.104), 104.0, 58.0, -14.0, [q.second, q.main], q.metal, 20.0, 0.16, 12, 3, 0.2)
	var hub := at + Vector3(side * 0.03, 0.022, 0)
	var tilt := Basis(Vector3.BACK, -side * 0.45)
	R.ball(b, hub, 0.083, [q.main, q.main, q.deep], 14, 7, tilt)
	for k in 3:
		var turn := tilt * Basis(Vector3.UP, PI * k / 3.0 + 0.3)
		_meridian(b, hub, turn, 0.0835, 0.0055, q.metal)
	R.ring(b, hub, tilt * Basis(Vector3.RIGHT, PI * 0.5), 0.104, 0.013, 0.008, q.metal, q.band, true, 20)
	R.ball(b, hub + tilt * Vector3(0, 0.094, 0), 0.016, [q.metal], 8, 4)
	R.ball(b, hub + tilt * Vector3(side * 0.09, 0.0, 0.052), 0.02, [q.gem2], 8, 4)


## A gold hoop bound close round a globe.
static func _meridian(b: Dictionary, at: Vector3, basis: Basis, r: float, half: float, metal: Color) -> void:
	var path := []
	var outs := []
	var widths := []
	for i in 19:
		var a := TAU * i / 18.0
		outs.append(basis * Vector3(sin(a), cos(a), 0))
		path.append(at + outs[-1] * r)
		widths.append(half)
	R.strap(b, path, outs, widths, 0.004, metal, null, false, true)


## Crescent blades rising off two plates of night.
static func _shoulder_eclipse(b: Dictionary, q: Dictionary, side: float, at: Vector3, out: Basis) -> void:
	var c := _sleeve(b, q, side, 0.125, 0.175, 0.09, [[0.0, q.main], [0.56, q.main], [0.56, q.band], [1.0, q.band]], q.second, 0.01, 6, 24)
	R.border(b, c, 0.53, 0.59, q.metal, 0.004, 24)
	R.K.dome(b, at + Vector3(side * 0.014, -0.036, 0), out, Vector3(0.12, 0.074, 0.108), 102.0, 56.0, -18.0, [q.second, q.second], q.metal, 24.0, 0.18, 12, 3, 0.18)
	R.K.dome(b, at + Vector3(side * 0.006, 0.0, 0), out, Vector3(0.108, 0.078, 0.1), 108.0, 88.0, 12.0, [q.main, q.deep], q.metal, 22.0, 0.14, 12, 4, 0.18)
	var moon := at + Vector3(side * 0.082, 0.075, 0.0)
	var turn := Basis(Vector3.BACK, -side * 0.5) * Basis(Vector3.UP, side * 0.35)
	R.crescent(b, moon, turn, 0.092, 0.42, 88.0, 0.014, q.metal, q.gem, true, 16)
	R.ball(b, moon + turn * Vector3(0, 0.004, 0), 0.034, [GearFinish.gem(Color("1a0a26")), GearFinish.gem(Color("38104a"))], 10, 6)
	# A shard of the corona floats over it.
	R.ball(b, moon + turn * Vector3(0, 0.115, 0), 0.02, [q.gem], 8, 5)


## Broad temple shoulders: three stiff leaves of silk, one over another, tasselled.
static func _shoulder_temple(b: Dictionary, q: Dictionary, side: float, at: Vector3) -> void:
	var c := _sleeve(b, q, side, 0.11, 0.18, 0.05, [[0.0, q.main], [0.62, q.main], [0.62, q.band], [1.0, q.band]], q.second, 0.008, 6, 24)
	R.border(b, c, 0.59, 0.65, q.metal, 0.004, 24)
	for k in 2:
		R.petals(b, at + Vector3(-side * 0.02, 0.04 + 0.018 * k, 0), Vector2(0.03, 0.02), 3, side * 90.0 - 88.0, side * 90.0 + 88.0, 62.0 + 8.0 * k, 0.165 - 0.05 * k, 0.12 - 0.02 * k, "shield", q.metal, [q.band, q.band] if k == 0 else [q.main, q.main], -0.02, 0.16, 0.0, 5, 0.16)
	R.stone(b, at + Vector3(side * 0.03, 0.082, 0.02), Basis(Vector3.UP, side * 0.6) * Basis(Vector3.RIGHT, -1.0), Vector3(0.036, 0.036, 0.018), q.gem, q.metal)
	R.tassel(b, at + Vector3(side * 0.142, -0.022, 0.0), 0.06, q.second, q.metal)


## A spiral of stars turning on the shoulder.
static func _shoulder_galaxy(b: Dictionary, q: Dictionary, side: float, at: Vector3, out: Basis) -> void:
	var c := _sleeve(b, q, side, 0.13, 0.18, 0.095, [[0.0, q.deep], [0.5, q.main], [0.8, q.second], [1.0, q.pale]], q.second, 0.01, 5, 24)
	c.merge({})
	R.K.dome(b, at + Vector3(side * 0.012, -0.03, 0), out, Vector3(0.116, 0.074, 0.104), 104.0, 60.0, -16.0, [q.main, q.second], q.metal, 18.0, 0.16, 12, 3, 0.18)
	var tilt := Basis(Vector3.BACK, -side * 0.62) * Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, side * 0.6)
	_spiral(b, at + Vector3(side * 0.04, 0.05, 0), tilt, 0.112, q)
	# A small ringed world adrift.
	var world := at + Vector3(side * 0.13, 0.115, -0.02)
	R.ball(b, world, 0.026, [q.gem2, q.gem], 9, 5)
	R.ring(b, world, Basis.from_euler(Vector3(1.2, 0, side * 0.4)), 0.042, 0.008, 0.005, q.metal, null, true, 18)


## Rolled cloud in three billows, a gull's feather of crystal behind them.
static func _shoulder_cloud(b: Dictionary, q: Dictionary, side: float, at: Vector3, out: Basis) -> void:
	_sleeve(b, q, side, 0.128, 0.18, 0.09, [[0.0, q.main], [0.6, q.second], [1.0, q.pale]], q.main, 0.01, 5, 24)
	R.K.dome(b, at + Vector3(side * 0.006, -0.012, 0), out, Vector3(0.106, 0.078, 0.098), 106.0, 88.0, -8.0, [q.main, q.second], q.metal, 14.0, 0.12, 12, 3, 0.16)
	var pearl := GearFinish.pearl(q.pale)
	for k in 3:
		var deg: float = side * 90.0 + [-58.0, 0.0, 58.0][k]
		var turn := R.turned(deg, -34.0)
		var spot := at + Vector3(sin(deg_to_rad(deg)) * 0.092, 0.036 if k == 1 else 0.022, cos(deg_to_rad(deg)) * 0.086)
		R.scroll(b, spot, turn, 0.06 if k == 1 else 0.046, 1.45, 0.017 if k == 1 else 0.013, 0.02, pearl, null, -110.0, -side if k != 2 else side, false, 15)
	for k in 3:
		var turn := Basis(Vector3.BACK, -side * (0.5 + 0.34 * k)) * Basis(Vector3.UP, -side * 0.3)
		R.leaf(b, at + Vector3(side * (0.03 + 0.016 * k), 0.056 - 0.008 * k, -0.03), turn, 0.17 - 0.025 * k, 0.05, "leaf", q.metal, [q.main, q.second], 0.0, 0.18, side * 0.03, 0.004, 4, 0.2, q.second)


## Shells of pearl opening like a flower, a wing of white gold.
static func _shoulder_heaven(b: Dictionary, q: Dictionary, side: float, at: Vector3, out: Basis) -> void:
	var pearl := GearFinish.pearl(Color("ffffff"))
	var c := _sleeve(b, q, side, 0.135, 0.185, 0.1, [[0.0, q.main], [0.6, q.main], [0.6, q.second], [0.76, q.second], [0.76, q.band], [1.0, q.band]], q.deep, 0.01, 6, 24)
	R.border(b, c, 0.575, 0.625, q.metal, 0.004, 24)
	R.border(b, c, 0.74, 0.785, q.metal, 0.004, 24)
	R.petals(b, at + Vector3(side * 0.02, 0.014, 0), Vector2(0.05, 0.05), 5, side * 90.0 - 115.0, side * 90.0 + 115.0, 44.0, 0.13, 0.1, "round", q.metal, [q.second, q.second], 0.024, 0.2, 0.0, 5, 0.14)
	R.petals(b, at + Vector3(side * 0.008, 0.04, 0), Vector2(0.034, 0.036), 5, side * 90.0 - 140.0, side * 90.0 + 140.0, 58.0, 0.098, 0.084, "round", q.metal, [pearl, pearl], 0.02, 0.22, 0.0, 5, 0.16)
	R.stone(b, at + Vector3(side * 0.024, 0.074, 0.012), Basis(Vector3.UP, side * 0.6) * Basis(Vector3.RIGHT, -1.1), Vector3(0.044, 0.044, 0.024), q.gem, q.metal)
	for k in 3:
		var turn := Basis(Vector3.BACK, -side * (0.32 + 0.36 * k)) * Basis(Vector3.UP, -side * 0.35)
		R.leaf(b, at + Vector3(side * (0.02 + 0.02 * k), 0.06 - 0.008 * k, -0.034), turn, 0.185 - 0.028 * k, 0.052, "leaf", q.metal, [pearl, q.second], 0.0, 0.18, side * 0.03, 0.003, 4, 0.2, q.metal)


## Three tiers of plate, each lip a tongue of gold flame.
static func _shoulder_arcana(b: Dictionary, q: Dictionary, side: float, at: Vector3, out: Basis) -> void:
	var c := _sleeve(b, q, side, 0.138, 0.185, 0.105, [[0.0, q.main], [0.54, q.main], [0.54, q.deep], [0.7, q.deep], [0.7, q.band], [1.0, q.band]], q.second, 0.01, 6, 24)
	R.border(b, c, 0.51, 0.57, q.metal, 0.005, 24)
	R.border(b, c, 0.68, 0.73, q.metal, 0.005, 24)
	R.K.dome(b, at + Vector3(side * 0.016, -0.05, 0), out, Vector3(0.128, 0.076, 0.112), 104.0, 52.0, -18.0, [q.deep, q.main], q.metal, 26.0, 0.2, 12, 3, 0.2)
	R.K.dome(b, at + Vector3(side * 0.01, -0.014, 0), out, Vector3(0.12, 0.08, 0.108), 106.0, 70.0, 2.0, [q.second, q.main], q.metal, 24.0, 0.18, 12, 3, 0.2)
	R.K.dome(b, at + Vector3(0, 0.016, 0), out, Vector3(0.1, 0.078, 0.096), 120.0, 88.0, 16.0, [q.metal, q.metal], q.metal, 18.0, 0.12, 12, 3, 0.2)
	for k in 4:
		var turn := Basis(Vector3.BACK, -side * (0.16 + 0.36 * k)) * Basis(Vector3.UP, side * 0.25)
		R.leaf(b, at + Vector3(side * (0.028 + 0.026 * k), 0.078 - 0.016 * k, -0.004), turn, [0.2, 0.17, 0.135, 0.1][k], 0.066, "flame", q.metal, [q.second, q.main], 0.0, 0.2, side * -0.045, 0.004, 5, 0.26, q.metal)
	_star(b, at + Vector3(side * 0.07, 0.052, 0.062), Basis(Vector3.UP, side * 0.6) * Basis(Vector3.RIGHT, -0.4), 0.044, q)


# --- The skirts ----------------------------------------------------------------------

## A skirt from the waist to [param low] below the hip bone, open in front by
## [param gap] degrees; it stands off a little there, to clear a lifted knee.
static func _skirt(low: float, r: Vector2, gap: float, folds: int, deep: float, hem := Callable(), waist := 0.0) -> Dictionary:
	return R.cut(Vector3(0, 0, -0.005), [Vector4(0.098, 0.138 + waist, 0.12 + waist, 0), Vector4(0.04, lerpf(0.138, r.x, 0.3) + waist, lerpf(0.12, r.y, 0.3) + waist, 0), Vector4(lerpf(0.04, -low, 0.55), lerpf(0.138, r.x, 0.7), lerpf(0.12, r.y, 0.7) - 0.008, 0.008), Vector4(-low, r.x, r.y - 0.016, 0.02)], gap, 360.0 - gap, folds, deep, hem, I, func(d: float) -> float: return 0.042 * pow(maxf(0.0, cos(deg_to_rad(d))), 4.0))


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var low := [0.055, 0.1, 0.13, 0.16, 0.175, 0.18, 0.19, 0.2, 0.2, 0.205, 0.2, 0.21, 0.215][g] as float
	var wide := [0.205, 0.215, 0.225, 0.235, 0.245, 0.25, 0.255, 0.262, 0.255, 0.265, 0.262, 0.272, 0.28][g] as float
	var top := Vector3(0, 0.092, -0.005)
	# The under robe.
	if g >= 1:
		var under := _skirt(low + 0.022, Vector2(wide - 0.012, wide - 0.02), 12.0, 8, 0.01, func(d: float) -> float: return -0.03 * pow(maxf(0.0, cos(deg_to_rad(d))), 2.0), -0.006)
		var c: Color = q.pale if g not in [ECLIPSE, ARCANA] else q.second
		if g == TEMPLE:
			c = q.second
		R.cloth(b, under, [[0.0, c], [1.0, c]], 20, 2)
		if g >= 3:
			R.border(b, under, 0.94, 1.015, q.metal, 0.005, 20)
	# The robe.
	var hem := Callable()
	match g:
		STAR: hem = func(d: float) -> float: return 0.05 * absf(cos(deg_to_rad(d * 4.0))) - 0.03
		CRYSTAL: hem = func(d: float) -> float: return 0.04 * absf(cos(deg_to_rad(d * 5.0))) - 0.025
		ECLIPSE: hem = func(d: float) -> float: return 0.045 * pow(absf(cos(deg_to_rad(d * 3.0))), 1.5) - 0.025
		GALAXY: hem = func(d: float) -> float: return 0.022 * sin(deg_to_rad(d * 6.0)) - 0.012
		CLOUD: hem = func(d: float) -> float: return 0.035 * absf(sin(deg_to_rad(d * 4.0))) - 0.03
		HEAVEN: hem = func(d: float) -> float: return 0.03 * absf(cos(deg_to_rad(d * 4.0))) - 0.02
		ARCANA: hem = func(d: float) -> float: return 0.055 * pow(absf(cos(deg_to_rad(d * 4.0))), 1.4) - 0.035
	var gap := 24.0 if g < 2 else 36.0
	var over := _skirt(low, Vector2(wide, wide - 0.01), gap, 8, 0.011, hem)
	var tints := [[0.0, q.main], [1.0, q.deep]]
	if g >= 1:
		tints = [[0.0, q.main], [0.76, q.main], [0.76, q.band], [1.0, q.band]]
	if g == GALAXY:
		tints = [[0.0, q.deep], [0.45, q.main], [0.75, q.second], [1.0, q.pale]]
	elif g == CLOUD:
		tints = [[0.0, q.main], [0.6, q.second], [1.0, q.pale]]
	var n := 26 if g < 4 else 32
	R.cloth(b, over, tints, n, 4 if g != GALAXY else 6, q.pale if g == 0 else null)
	if g > 0:
		R.border(b, over, 0.94, 1.02, q.metal if g != CLOUD else GearFinish.pearl(q.pale), 0.006 if g != CLOUD else 0.01, n)
		if g not in [GALAXY, CLOUD]:
			R.border(b, over, 0.735, 0.785, q.metal, 0.004, n)
		R.edges(b, over, 0.013, q.metal, 0.005, 6)
	# From ★100 a peplum over the hips, cut like the shoulders.
	if g in [CRYSTAL, ASTROLABE, ECLIPSE, HEAVEN, ARCANA]:
		# (It follows the robe down, a finger's breadth outside its folds: cut narrower, the
		# robe came through it at the hips.)
		var rows: Array = []
		for y: float in [0.098, 0.07, 0.04, 0.005, -0.01 if g < 7 else -0.03]:
			var down: float = remap(y, 0.098, 0.04, 0.0, 0.3) if y > 0.04 else remap(y, 0.04, lerpf(0.04, -low, 0.55), 0.3, 0.7)
			var clear: float = lerpf(0.006, 0.019, clampf(down / 0.3, 0.0, 1.0))
			var plain: float = remap(y, 0.098, -0.01 if g < 7 else -0.03, 0.0, 1.0)
			rows.append(Vector4(y, maxf(lerpf(0.138, wide, down) + clear, lerpf(0.144, 0.242, plain)), maxf(lerpf(0.12, wide - 0.01, down) + clear, lerpf(0.126, 0.214, plain)), 0.012 * plain))
		var short := R.cut(Vector3(0, 0, -0.005), rows, 44.0, 316.0, 0, 0.0, func(d: float) -> float: return 0.045 * pow(absf(cos(deg_to_rad(d * 3.5))), 1.3))
		var field: Color = {CRYSTAL: q.second, ASTROLABE: q.second, ECLIPSE: q.band, HEAVEN: q.second, ARCANA: q.band}[g]
		R.cloth(b, short, [[0.0, field], [1.0, field]], 30, 2)
		R.border(b, short, 0.9, 1.03, q.metal, 0.006, 30)
		R.edges(b, short, 0.012, q.metal, 0.005, 4)
	if g == STAR or g == GALAXY or g == CLOUD:
		R.petals(b, Vector3(0, 0.09, -0.005), Vector2(0.142, 0.124), 6, 50.0, 310.0, 22.0, 0.125 if g != CLOUD else 0.11, 0.115, {STAR: "point", GALAXY: "shield", CLOUD: "round"}[g], q.metal, {STAR: [q.second, q.second], GALAXY: [q.deep, q.main], CLOUD: [q.pale, q.second]}[g], 0.02, 0.12, 0.0, 4, 0.16)
	# The tabard.
	if g >= 1:
		var fall := low + 0.055
		var turn := Basis(Vector3.RIGHT, deg_to_rad(-23.0))
		R.petal(b, Vector3(0, 0.082, 0.124), turn, fall, 0.098 + 0.002 * g, {TEMPLE: "straight", CLOUD: "round", GALAXY: "shield"}.get(g, "point"), q.metal, [q.band, q.band], 0.012, 0.1, 0.0, 0.0, 6, 0.16, q.lining)
		if g >= 3:
			var spot := Vector3(0, 0.082, 0.124) + turn * Vector3(0, -fall * 0.6, 0.02)
			match g:
				GALAXY: _spiral(b, spot, turn, 0.034, q, false)
				ARCANA: _infinity(b, spot + turn * Vector3(0, 0, 0.004), turn * R.spun(90.0), 0.04, 0.008, 0.007, q, null)
				CLOUD: R.scroll(b, spot, turn, 0.028, 1.4, 0.007, 0.008, q.metal, null, -90.0)
				_: _star(b, spot, turn, 0.026, q, 8, g >= 4)
	# The girdle and its clasp.
	if g == 0:
		R.girdle(b, top, I, Vector2(0.141, 0.123), 0.036, (q.second as Color).darkened(0.25), q.second, 24, 0.009)
		R.stone(b, top + Vector3(0, 0, 0.136), I, Vector3(0.04, 0.034, 0.012), q.metal, q.metal, "square", 8)
		_satchel(b, q)
		return
	R.girdle(b, top, I, Vector2(0.141, 0.123), 0.044 if g < 4 else 0.052, q.metal, q.band if g != TEMPLE else q.second, 28, 0.011)
	var clasp := top + Vector3(0, 0, 0.142)
	match g:
		GALAXY: _spiral(b, clasp, I, 0.046, q)
		ASTROLABE: _astrolabe(b, clasp, I, 0.044, q, false)
		ARCANA:
			for side: float in [-1.0, 1.0]:
				R.scroll(b, clasp + Vector3(side * 0.05, 0, -0.008), R.turned(side * 16.0), 0.03, 1.2, 0.009, 0.01, q.metal, null, -90.0, side)
			_star(b, clasp + Vector3(0, 0, 0.006), I, 0.054, q)
		ECLIPSE:
			R.ring(b, clasp, I, 0.036, 0.01, 0.012, q.metal, q.gem, false, 18)
			R.stone(b, clasp, I, Vector3(0.054, 0.054, 0.018), GearFinish.gem(Color("1a0a26")), null)
		_: _star(b, clasp, I, 0.04 + 0.002 * g, q)
	# Chains of small lights at the hips.
	if g >= 3:
		for s: float in [-1.0, 1.0]:
			var root := R.turned(s * 44.0) * Vector3(0, 0, 0.142) + Vector3(0, 0.07, -0.005)
			var turn := R.turned(s * 44.0, -18.0)
			if g in [TEMPLE, CLOUD]:
				R.tassel(b, root + turn * Vector3(0, -0.01, 0.012), 0.085, q.pale if g == CLOUD else q.second, q.metal, turn)
			else:
				R.drop(b, root + turn * Vector3(0, -0.012, 0.014), 0.056, q.gem if g != HEAVEN else GearFinish.pearl(Color("ffffff")), q.metal, turn)
			R.knob(b, root + turn * Vector3(0, 0.0, 0.006), turn, 0.014, 0.01, q.metal)


## The apprentice's satchel: a spell book in leather at the hip, a flask beside it.
static func _satchel(b: Dictionary, q: Dictionary) -> void:
	var turn := R.turned(64.0, -10.0)
	var at := turn * Vector3(0, 0, 0.168) + Vector3(0, 0.03, 0)
	StarGearArt._part(b, MeshKit.box(), q.pale, at, Vector3(0.07, 0.088, 0.026), Vector3(-10, 64, 0))
	for z: float in [-0.016, 0.016]:
		StarGearArt._part(b, MeshKit.box(), Color("6e3a7a"), at + turn * Vector3(0, 0, z), Vector3(0.078, 0.094, 0.008), Vector3(-10, 64, 0))
	StarGearArt._part(b, MeshKit.box(), Color("6e3a7a"), at + turn * Vector3(-0.037, 0, 0), Vector3(0.01, 0.094, 0.036), Vector3(-10, 64, 0))
	Weaver.star(b, at + turn * Vector3(0, 0, 0.021), turn, 0.025, 5, GearFinish.metal(Color("c8923e")), false, 0.46, 0.2)
	R.strap(b, [at + turn * Vector3(0.0, 0.08, -0.012), at + turn * Vector3(0, 0.045, 0.022), at + turn * Vector3(0, -0.05, 0.022)], turn.z, [0.007, 0.007, 0.007], 0.003, q.second, null, false)
	var flask := R.turned(-58.0, -10.0) * Vector3(0, 0, 0.17) + Vector3(0, 0.03, 0)
	R.ball(b, flask, 0.03, [GearFinish.gem(Color("3f8fe0"))], 9, 5)
	Tailor.turn(b, flask, I, [Vector2(0.009, 0.056), Vector2(0.012, 0.046), Vector2(0.009, 0.026)], [Color("c89a5e")], 7)


# --- Boots ---------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	# Set low on the shin: a lifted knee keeps the cuff behind the front cloth.
	var c := Vector3(0, -0.042, -0.017)
	# The leg in cloth, so the greave sits on something.
	if g >= 1:
		var leg := R.cut(c, [Vector4(0.02, 0.06, 0.062, 0), Vector4(-0.03, 0.058, 0.062, 0), Vector4(-0.082, 0.056, 0.062, 0.002)])
		R.cloth(b, leg, [[0.0, q.deep], [1.0, q.deep]], 12, 1, null, 0.0)
	# A turned-down cuff in the shape of the tier.
	var hem := Callable()
	match g:
		CHAMPION, STAR, ECLIPSE, ARCANA: hem = func(d: float) -> float: return 0.03 * pow(maxf(0.0, cos(deg_to_rad(d))), 3.0) + 0.012 * absf(cos(deg_to_rad(d * 3.0)))
		CRYSTAL, ASTROLABE, HEAVEN: hem = func(d: float) -> float: return 0.028 * pow(maxf(0.0, cos(deg_to_rad(d))), 3.0)
	var flare := 0.066 + 0.0005 * g
	var cuff := R.cut(c, [Vector4(0.03, 0.058, 0.058, -0.003), Vector4(0.01, 0.065, 0.066, 0), Vector4(-0.024 - 0.001 * g, flare, flare + 0.004, 0)], -180.0, 180.0, 0, 0.0, hem)
	var tone: Color = q.pale if g in [NOVICE, CLOUD, HEAVEN] else q.main
	R.cloth(b, cuff, [[0.0, tone], [1.0, tone if g < 2 else (q.band if g not in [CLOUD, HEAVEN, GALAXY] else q.second)]], 16, 2, null, 0.0)
	R.border(b, cuff, 0.84, 1.04, q.metal if g > 0 else q.second, 0.005, 16)
	if g >= 2:
		# A greave to the instep, a knee piece over it.
		var plate: Color = q.metal if g not in [CRYSTAL] else q.steel
		var field: Color = plate if g < 7 else (q.deep if g != HEAVEN else GearFinish.pearl(Color("ffffff")))
		R.K.dome(b, c + Vector3(0, -0.05, 0), I, Vector3(0.068, 0.085, 0.076), 66.0, 30.0, -34.0, [field, field], q.metal, 16.0, 0.08, 8, 3, 0.2, 0.05)
	if g >= 1:
		var knee := c + Vector3(0, -0.012, 0.069)
		match g:
			GALAXY: _spiral(b, knee, I, 0.026, q, false)
			CLOUD: R.scroll(b, knee, I, 0.026, 1.4, 0.007, 0.009, q.metal, null, -90.0)
			CRYSTAL: R.stone(b, knee, I, Vector3(0.026, 0.044, 0.016), q.gem, q.metal, "leaf")
			_: _star(b, knee, I, 0.022 + 0.0013 * g, q, 5 if g < 3 else 8, g >= 2)
	if g in [STAR, ASTROLABE, ECLIPSE, CLOUD, HEAVEN, ARCANA]:
		# Little wings (or flames) at the calf's outer sides.
		for s: float in [-1.0, 1.0]:
			for k in 2:
				var turn := Basis(Vector3.UP, s * 1.9) * R.spun(s * (24.0 + 26.0 * k))
				R.leaf(b, c + Vector3(s * 0.066, -0.028 - 0.012 * k, -0.02), turn, 0.085 - 0.02 * k, 0.03, "flame" if g in [ECLIPSE, ARCANA] else "leaf", q.metal, [q.second, q.metal] if g != HEAVEN else [q.pale, q.second], 0.0, 0.2, 0.0, 0.0, 3, 0.24, q.metal)


# --- Jewels --------------------------------------------------------------------------

static func _ring(b: Dictionary, q: Dictionary) -> void:
	R.K.finger_ring(b, 0.024, 0.005, q.metal)
	var g: int = q.g
	if g == GALAXY:
		_spiral(b, Vector3(0, 0, 0.029), I, 0.018, q, false)
		return
	if g >= 1:
		Weaver.star(b, Vector3(0, 0, 0.028), I, 0.014 + 0.0008 * g, 5 if g < 4 else 8, q.metal, false, 0.42, 0.28, 1.0 if g < 4 else 1.35)
	R.stone(b, Vector3(0, 0, 0.03), I, Vector3(0.017, 0.017, 0.011), q.gem, q.metal, "oval", 8)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	# Under the great breast pieces it hangs behind the emblem.
	var at := Vector3(0, -0.012 if g < ECLIPSE else 0.02, 0.128 if g < ECLIPSE else 0.126)
	var chain := Tailor.curve([Vector3(-0.062, 0.088, 0.07), Vector3(-0.036, at.y + 0.042, 0.118), at + Vector3(0, 0.014, 0), Vector3(0.036, at.y + 0.042, 0.118), Vector3(0.062, 0.088, 0.07)], 3)
	var widths := []
	for i in chain.size():
		widths.append(0.0036)
	R.strap(b, chain, Vector3(0, 0.1, 1), widths, 0.003, q.metal, null, false)
	match g:
		GALAXY: _spiral(b, at, I, 0.03, q, false)
		CLOUD: R.scroll(b, at, I, 0.03, 1.4, 0.008, 0.009, q.metal, null, -90.0)
		_: R.crescent(b, at, I, 0.024 + 0.0008 * g, 0.5, 100.0, 0.006, q.metal, null, false, 10)
	if g >= ECLIPSE and g not in [GALAXY, CLOUD]:
		_star(b, at + Vector3(0, 0.002, 0.004), I, 0.026, q, 8, false)
	R.stone(b, at + Vector3(0, 0.002, 0.004), I, Vector3(0.02, 0.02, 0.012), q.gem, null, "oval", 8)
