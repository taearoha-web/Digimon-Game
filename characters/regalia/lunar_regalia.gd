extends RefCounted
## The regalia of the moon's own priest: crossed silk over silk, sleeves as wide as the
## night, a crescent on brow and shoulders, the phases round the waist, long ribbons. Each
## tier is another moon: the novice's paper crescent, the acolyte's comb, the priest's horned
## circlet, the high priest's tiara; the moonflower, the tide the moon pulls, the harvest
## moon and its rabbit, the eclipse and its moth; the three moons of the oracle; the great
## crescent of Moonlit Night, the flying loops of the Cloud Moon, the full moon of heaven,
## and for the Chatur the Moon Goddess crowned before her crescents.

const R := preload("res://characters/regalia/robe_kit.gd")
const M := preload("res://characters/regalia/mage_regalia.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY
const HEAD := Vector3(0, 0.208, 0.0)
const BROW := Vector2(0.192, 0.186)
const WHITE := Color("ffffff")
## The designs, in the ladder's order.
enum {NOVICE, ACOLYTE, PRIEST, HIGH, BLOOM, TIDE, HARVEST, MOTH, ORACLE, NIGHT, CLOUD, FULL, GODDESS}


static func design(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return [0, 0, 0, 1, 1, 1, 2, 2, 2, 3][clampi(rank - Regalia.PLAIN, 0, 9)]
	return [BLOOM, TIDE, HARVEST, MOTH, NIGHT, CLOUD, FULL, GODDESS, ORACLE, NIGHT][rank]


## The silks and metals of a rank: main (the robe), deep, pale (the layer beneath), second
## (the sash), band, lining, metal, trim (the other metal), gem, gem2, moon (its pearl).
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var g := design(rank)
	var F := GearFinish
	var q := {"g": g, "rank": rank}
	match g:
		NOVICE:
			var t := clampi(rank - Regalia.PLAIN, 0, 2)
			q.merge({"main": [Color("b9aedb"), Color("a9b2dd"), Color("c3a6d8")][t], "deep": Color("43357c"), "pale": Color("f4f0ff"), "second": Color("6b53b4"), "metal": [Color("9a90a8"), Color("aab0c4"), Color("bac2d6")][t], "trim": Color("bac2d6"), "gem": Color("b48cff"), "gem2": Color("9ad0ff")})
		ACOLYTE:
			var warm: Color = p.cloth
			q.merge({"main": M._rich(warm.lerp(Color("8a4a9e"), 0.72), 0.5, 0.56), "deep": Color("35184e"), "pale": Color("f8ecf6"), "second": Color("d2689c"), "metal": Color("c2cadf"), "trim": Color("e2a63e"), "gem": Color("ff7ab8"), "gem2": Color("c8b0ff")})
		PRIEST:
			var cool: Color = p.cloth
			q.merge({"main": M._rich(cool.lerp(Color("3f4cb4"), 0.8), 0.6, 0.6), "deep": Color("171c50"), "pale": Color("e8eeff"), "second": Color("7f9cf0"), "metal": Color("cad4ea"), "trim": Color("e2a63e"), "gem": Color("62b8ff"), "gem2": Color("b8a0ff")})
		HIGH:
			q.merge({"main": Color("ece8f8"), "deep": Color("2c2272"), "pale": Color("6a58bc"), "second": Color("6a58bc"), "metal": Color("e6ac40"), "trim": Color("ccd6ec"), "gem": Color("9a6cff"), "gem2": Color("8ad4ff")})
		BLOOM:
			q.merge({"main": Color("1f7f6c"), "deep": Color("0d3836"), "pale": Color("fbfdf2"), "second": Color("f0a6c6"), "metal": Color("e8b55c"), "trim": Color("cfdcec"), "gem": Color("5cecc8"), "gem2": Color("ff8cc0")})
		TIDE:
			q.merge({"main": Color("2f78c0"), "deep": Color("103260"), "pale": Color("e8f8ff"), "second": Color("84d2ee"), "metal": Color("b8d0ea"), "trim": Color("eaf4ff"), "gem": Color("34d4ff"), "gem2": Color("9af0e8")})
		HARVEST:
			q.merge({"main": Color("c4601c"), "deep": Color("3a1a40"), "pale": Color("fff0d4"), "second": Color("f0ac44"), "metal": Color("f0b23e"), "trim": Color("ffe6b0"), "gem": Color("ffae2e"), "gem2": Color("7ad0ff")})
		MOTH:
			q.merge({"main": Color("33205c"), "deep": Color("120a24"), "pale": Color("d6c2f2"), "second": Color("8a3aa8"), "metal": Color("d29a44"), "trim": Color("b9a6e0"), "gem": Color("ff5cc8"), "gem2": Color("a87cff")})
		ORACLE:
			q.merge({"main": Color("f6f2fd"), "deep": Color("4c3f96"), "pale": Color("cfc4f2"), "second": Color("a994e4"), "metal": Color("eab67e"), "trim": Color("dfe4f4"), "gem": Color("b884ff"), "gem2": Color("ffb0c8")})
		NIGHT:
			q.merge({"main": Color("1f2f78"), "deep": Color("0c1236"), "pale": Color("dfe8ff"), "second": Color("4a66c8"), "metal": Color("cfdaf0"), "trim": Color("e8c868"), "gem": Color("8a9cff"), "gem2": Color("b8f0ff")})
		CLOUD:
			q.merge({"main": Color("8fc4ee"), "deep": Color("3e6cae"), "pale": Color("ffffff"), "second": Color("ffc6b4"), "metal": Color("f0cc90"), "trim": Color("e6eefa"), "gem": Color("5aa8ff"), "gem2": Color("ffa8a0")})
		FULL:
			q.merge({"main": Color("fffaf2"), "deep": Color("6a58b8"), "pale": Color("ffffff"), "second": Color("cbbcf4"), "metal": Color("f0c878"), "trim": Color("eef2fc"), "gem": Color("34c09a"), "gem2": Color("b898ff")})
		GODDESS:
			q.merge({"main": Color("2a9ae4"), "deep": Color("0b2a6c"), "pale": Color("eafaff"), "second": Color("6ad4ff"), "metal": Color("f6b832"), "trim": Color("dcecfa"), "gem": Color("4ad8ff"), "gem2": Color("ff86c0")})
	q.moon = F.pearl(Color("fff6de") if g in [HARVEST, ACOLYTE] else WHITE)
	var silk: float = F.CLOTH if g == NOVICE else (F.PEARL if g == FULL else F.SATIN)
	q.main = F.tag(q.main, silk)
	q.pale = F.tag(q.pale, F.CLOTH if g == NOVICE else F.SATIN)
	q.second = F.tag(q.second, F.CLOTH if g == NOVICE else F.SATIN)
	q.band = F.tag(q.deep, F.CLOTH if g == NOVICE else (F.SATIN if g == ACOLYTE else F.BROCADE))
	q.lining = F.tag((q.deep as Color).darkened(0.1), F.CLOTH)
	q.deep = F.tag(q.deep, F.CLOTH if g == NOVICE else F.SATIN)
	q.metal = F.metal(q.metal)
	q.trim = F.metal(q.trim)
	q.steel = q.trim
	q.gem = F.gem(q.gem)
	q.gem2 = F.gem(q.gem2)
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


# --- Moons and flowers -------------------------------------------------------------------

## The full moon: a pearl disc in a rolled rim.
static func _full(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, n := 10) -> void:
	R.stone(b, at, basis, Vector3(r * 2.0, r * 2.0, r * 0.7), q.moon, q.metal, "oval", n)


## The sign of the class: a crescent that holds a stone.
static func _sign(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, both := false, field: Variant = null) -> void:
	R.crescent(b, at, basis, r, 0.42, 96.0, r * 0.16, q.metal, field, both, 13)
	R.stone(b, at + basis * Vector3(0, r * 0.08, r * 0.06), basis, Vector3(r * 0.8, r * 0.8, r * 0.36), q.gem, null, "oval", 9)


## One of the moon's phases: [param k] 0 the full, 1 and 2 the waning, -1 and -2 the waxing.
static func _phase(b: Dictionary, at: Vector3, basis: Basis, r: float, k: int, q: Dictionary) -> void:
	if k == 0:
		_full(b, at, basis, r, q)
		return
	var s := signf(k)
	R.crescent(b, at, basis * R.spun(s * 90.0), r, 0.95 if absi(k) == 1 else 0.6, 36.0 if absi(k) == 1 else 84.0, r * 0.24, q.metal, q.moon if absi(k) == 1 else null, false, 8)


## A moon lily: six long petals, blushing at the throat, a stone in its heart.
static func _lily(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, n := 6) -> void:
	var white := GearFinish.satin(Color("fffdf6"))
	var blush: Color = q.second
	for k in n:
		var turn := basis * R.spun(360.0 / n * k)
		var long := r if k % 2 == 0 else r * 0.88
		var lean := 0.42 if k % 2 == 0 else 0.7
		var pts := []
		var cols := []
		for row in [[0.0, 0.05, 0.0, blush], [0.36, 0.27, 0.2, blush.lerp(white, 0.75)], [0.72, 0.22, 0.27, white], [1.0, 0.0, 0.16, blush.lerp(white, 0.5)]]:
			var line := []
			for x: float in [-1.0, 0.0, 1.0]:
				var out := Vector3(x * float(row[1]) * r, float(row[0]) * long, 0)
				line.append(at + turn * (out * Vector3(1, cos(lean), 1) + Vector3(0, 0, sin(lean) * float(row[2]) * r * 2.0 - 0.05 * r * (1.0 - absf(x)))))
			pts.append(line)
			var tone := GearFinish.satin(row[3])
			cols.append([tone, tone.darkened(0.07), tone])
		R.weave(b, pts, cols, turn.z)
		var low := []
		for line: Array in pts:
			low.append(line.map(func(v: Vector3) -> Vector3: return v - turn.z * 0.0012))
		R.weave(b, low, cols, -turn.z)
	R.stone(b, at + basis.z * r * 0.12, basis, Vector3(r * 0.42, r * 0.42, r * 0.26), q.gem, q.metal, "oval", 7)


## A silk ribbon that falls and turns: [param way] sideways, swung back by [param back].
static func _fall(b: Dictionary, root: Vector3, long: float, way: float, back: float, width: float, field: Array, rim: Variant, face := Vector3.BACK, foot := 1.35, steps := 3) -> void:
	R.sash(b, Tailor.curve([root, root + Vector3(way * 0.5, -long * 0.26, back * 0.55), root + Vector3(way * 0.42, -long * 0.62, back * 0.72), root + Vector3(way, -long, back * 1.25)], steps), Vector3(1, 0, 0.5 * signf(way)) if absf(face.z) > 0.5 else Vector3(0, 0, 1), width, field, rim, foot, face)


# --- Crowns ----------------------------------------------------------------------------

static func _helm(b: Dictionary, q: Dictionary) -> void:
	var t := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	match int(q.g):
		NOVICE: _crown_novice(b, q, t)
		ACOLYTE: _crown_acolyte(b, q, t)
		PRIEST: _crown_priest(b, q, t)
		HIGH: _crown_high(b, q, t)
		BLOOM: _crown_bloom(b, q, t)
		TIDE: _crown_tide(b, q, t)
		HARVEST: _crown_harvest(b, q, t)
		MOTH: _crown_moth(b, q, t)
		ORACLE: _crown_oracle(b, q, t)
		NIGHT: _crown_night(b, q, t)
		CLOUD: _crown_cloud(b, q, t)
		FULL: _crown_full(b, q, t)
		GODDESS: _crown_goddess(b, q, t)


static func _band(b: Dictionary, q: Dictionary, t: Basis, high: float, rim: Color, field: Color) -> void:
	R.girdle(b, HEAD, t, BROW, high, rim, field, 24, 0.009)


## Where an ornament sits on the brow.
static func _brow(t: Basis, y := 0.0, z := 0.014) -> Vector3:
	return HEAD + t * Vector3(0, y, BROW.y + z)


## Ribbons falling behind the hair from the back of the crown.
static func _streamers(b: Dictionary, q: Dictionary, long: float, width: float, n := 1, field := []) -> void:
	for s: float in [-1.0, 1.0]:
		for k in n:
			var root := HEAD + Vector3(s * (0.15 - 0.06 * k), 0.0, -0.13 - 0.045 * k)
			_fall(b, root, long * (1.0 - 0.16 * k), s * (0.12 - 0.03 * k), -0.1, width, field if not field.is_empty() else ([q.second, q.second, q.pale] if k == 0 else [q.pale, q.main]), q.metal, Vector3(0, 0, -1))


static func _drops(b: Dictionary, q: Dictionary, long: float, y := 0.0) -> void:
	for s: float in [-1.0, 1.0]:
		var ear := HEAD + Vector3(s * 0.21, y, 0.03)
		R.crescent(b, ear, R.turned(s * 62.0), 0.026, 0.44, 90.0, 0.006, q.metal, null, true, 8)
		R.drop(b, ear + Vector3(0, -0.02, 0), long, q.gem, q.metal)


## A novice's ribbon, a crescent of tin on it, tied in a bow over the ear.
static func _crown_novice(b: Dictionary, q: Dictionary, t: Basis) -> void:
	R.girdle(b, HEAD, t, BROW, 0.034, q.deep, q.second, 22, 0.008)
	R.crescent(b, _brow(t, 0.03), t * R.spun(-28.0), 0.05, 0.46, 96.0, 0.012, q.metal, null, false, 12)
	R.stone(b, _brow(t, 0.034, 0.018), t, Vector3(0.024, 0.024, 0.012), q.gem, q.metal)
	var knot := HEAD + Vector3(0.2, 0.004, -0.01)
	var out := R.turned(76.0)
	for s: float in [-1.0, 1.0]:
		R.leaf(b, knot, out * R.spun(s * 68.0), 0.12, 0.085, "round", q.deep, [q.second, q.second], 0.0, 0.34, 0.0, 0.0, 4, 0.12, q.deep)
		_fall(b, knot + out * Vector3(s * 0.014, 0, 0.004), 0.2 + 0.03 * s, s * 0.03 + 0.03, -0.02, 0.038, [q.second, q.second, q.pale], q.deep, Vector3(1, 0, 0.2), 1.3, 2)
	R.ball(b, knot + out.z * 0.012, 0.018, [q.deep], 7, 4)


## An acolyte's comb: a silver moon rises behind the hair between two long pins.
static func _crown_acolyte(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.032, q.metal, q.band)
	var comb := HEAD + Vector3(0, 0.12, -0.11)
	R.crescent(b, comb, I, 0.175, 0.34, 92.0, 0.022, q.metal, q.second, true, 20)
	_full(b, comb + Vector3(0, 0.0, 0.0), I, 0.058, q, 12)
	_full(b, comb + Vector3(0, 0.0, -0.004), R.turned(180.0), 0.058, q, 12)
	for s: float in [-1.0, 1.0]:
		var pin := HEAD + Vector3(s * 0.17, 0.05, -0.03)
		var way := Vector3(s, 0.32, -0.1).normalized()
		R.tube(b, [pin, pin + way * 0.07, pin + way * 0.12], [0.009, 0.009, 0.012], [q.metal, q.metal], 6)
		R.ball(b, pin + way * 0.132, 0.023, [q.gem], 8, 5)
		R.beads(b, pin + way * 0.12, pin + way * 0.12 + Vector3(s * 0.006, -0.1, 0), 0.0, 4, 0.0115, [q.moon, q.gem])
		R.leaf(b, _brow(t, 0.0) + t * Vector3(s * 0.05, 0, -0.012), t * R.turned(s * 16.0) * R.spun(s * 52.0), 0.09, 0.04, "leaf", q.metal, [q.metal, q.metal], 0.0, 0.18, 0.0, 0.0, 3)
	_sign(b, _brow(t, 0.028), t, 0.04, q)
	_streamers(b, q, 0.26, 0.055)


## A priest's circlet, its crescent a pair of horns over the brow; a veil behind.
static func _crown_priest(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.034, q.metal, q.band)
	R.crescent(b, _brow(t, 0.118, -0.012), t, 0.125, 0.34, 110.0, 0.018, q.metal, q.second, true, 18)
	_full(b, _brow(t, 0.03), t, 0.032, q)
	R.stone(b, _brow(t, 0.13, -0.016), t, Vector3(0.05, 0.07, 0.024), q.gem, q.metal, "drop", 10)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var deg := s * (38.0 + 26.0 * k)
			R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.0, 0.194), t * R.turned(deg, -6.0) * R.spun(s * 26.0), 0.115 - 0.03 * k, 0.05, "leaf", q.metal, [q.metal, q.second], 0.0, 0.18, 0.0, 0.0, 3, 0.24, q.metal)
	_drops(b, q, 0.07)
	_streamers(b, q, 0.36, 0.075, 1, [q.pale, q.pale, q.second])


## A high priest's tiara: the moon full between the horns of the new, crescents climbing to
## it from either side.
static func _crown_high(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.042, q.metal, q.band)
	R.crescent(b, _brow(t, 0.165, -0.014), t, 0.165, 0.3, 104.0, 0.022, q.metal, q.band, true, 22)
	_full(b, _brow(t, 0.16, -0.012), t, 0.062, q, 12)
	R.stone(b, _brow(t, 0.024), t, Vector3(0.034, 0.046, 0.02), q.gem, q.metal, "drop", 9)
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var deg := s * (46.0 + 27.0 * k)
			R.crescent(b, HEAD + t * R.turned(deg) * Vector3(0, 0.06 - 0.008 * k, 0.196), t * R.turned(deg) * R.spun(s * -18.0), 0.058 - 0.008 * k, 0.4, 96.0, 0.012, q.trim, null, true, 11)
			R.stone(b, HEAD + t * R.turned(deg) * Vector3(0, 0.06 - 0.008 * k, 0.2), t * R.turned(deg), Vector3(0.022, 0.022, 0.012), q.gem2, null, "oval", 7)
		_full(b, HEAD + Vector3(s * 0.208, 0.012, 0.012), R.turned(s * 80.0), 0.034, q)
	_drops(b, q, 0.085, -0.028)
	_streamers(b, q, 0.42, 0.085, 2)


## ★50: the moonflower: lilies at the temples, their buds climbing a crescent of gold.
static func _crown_bloom(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.034, q.metal, q.band)
	var green := [GearFinish.satin(Color("1f7a4c")), GearFinish.satin(Color("9ad87a"))]
	var hoop := HEAD + Vector3(0, 0.12, -0.05)
	R.crescent(b, hoop, I, 0.235, 0.2, 116.0, 0.026, q.metal, null, true, 24)
	for s: float in [-1.0, 1.0]:
		_lily(b, HEAD + Vector3(s * 0.198, 0.07, 0.07), R.turned(s * 48.0, 12.0), 0.112, q)
		for k in 3:
			var deg := s * (72.0 + 21.0 * k)
			var at := hoop + R.spun(180.0 - deg) * Vector3(0, 0.215, 0)
			R.leaf(b, at, R.spun(s * (96.0 - 26.0 * k)) * Basis(Vector3.UP, 0.2 * s), 0.12 - 0.012 * k, 0.062, "leaf", q.metal, green, 0.012, 0.2, 0.0, 0.006, 3, 0.16, green[0])
		_lily(b, hoop + R.spun(s * 57.0) * Vector3(0, 0.23, 0.01), R.turned(s * 10.0) * R.spun(s * 20.0), 0.07, q, 5)
		R.drop(b, HEAD + Vector3(s * 0.212, -0.01, 0.05), 0.075, q.gem, q.metal)
	for k in 4:
		var deg := [-32.0, -17.0, 17.0, 32.0][k] as float
		R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.006, 0.194), t * R.turned(deg, -8.0) * R.spun(deg * 0.9), 0.085, 0.045, "leaf", q.metal, green, 0.0, 0.18, 0.0, 0.0, 3, 0.18, green[0])
	_sign(b, _brow(t, 0.034), t, 0.05, q)
	_streamers(b, q, 0.36, 0.08, 1, [q.pale, q.pale, q.second])


## ★100: the tide: two waves that rise at the temples and break on the moon.
static func _crown_tide(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.04, q.metal, q.band)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var deg := s * (47.0 + 43.0 * k)
			var r := [0.094, 0.074][k] as float
			var turn := t * R.turned(deg)
			R.scroll(b, HEAD + turn * Vector3(0, 0.03 + r, 0.186), turn, r, 1.25, r * 0.3, r * 0.34, q.trim if k == 0 else q.metal, q.main if k == 0 else null, 180.0, -s, true, 14)
			R.leaf(b, HEAD + turn * Vector3(s * -0.02, 0.0, 0.196), turn * R.turned(0.0, -4.0) * R.spun(s * 40.0), r * 1.5, r * 0.9, "flame", q.trim, [q.main, q.second], 0.0, 0.2, s * 0.02, 0.0, 3, 0.16, q.main)
		R.leaf(b, _brow(t, 0.0) + t * Vector3(s * 0.052, 0, -0.01), t * R.turned(s * 16.0) * R.spun(s * 26.0), 0.1, 0.056, "flame", q.trim, [q.main, q.second], 0.0, 0.18, s * 0.012, 0.0, 3, 0.18)
		R.beads(b, HEAD + Vector3(s * 0.208, 0.0, 0.04), HEAD + Vector3(s * 0.21, -0.11, 0.045), 0.0, 5, 0.0105, [q.moon, q.gem])
	R.crescent(b, _brow(t, 0.14, -0.03), t, 0.115, 0.36, 100.0, 0.02, q.metal, q.main, true, 18)
	R.ball(b, _brow(t, 0.15, -0.03), 0.056, [q.moon], 12, 8)
	R.stone(b, _brow(t, 0.012), t, Vector3(0.036, 0.05, 0.022), q.gem, q.metal, "drop", 10)
	_streamers(b, q, 0.4, 0.085, 1, [q.main, q.second, q.pale])


## ★150: the harvest moon stands behind the head, a wide crescent open to the sky, the rabbit
## in its lap, and its ears stand on the crown.
static func _crown_harvest(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.042, q.metal, q.band)
	var moon := HEAD + Vector3(0, 0.236, -0.11)
	for face in 2:
		R.crescent(b, moon, R.turned(180.0 * face), 0.182, 0.44, 92.0, 0.026, q.metal, GearFinish.pearl(Color("ffe2a0")), false, 20)
	R.ring(b, moon, I, 0.175, 0.007, 0.012, q.metal, null, true, 10, -46.0, 46.0)
	_rabbit_one(b, moon + Vector3(0, -0.032, 0.0), I, 0.132, GearFinish.satin(Color("fffaf0")))
	_rabbit_one(b, moon + Vector3(0, -0.032, 0.0), R.turned(180.0), 0.132, GearFinish.satin(Color("fffaf0")))
	for s: float in [-1.0, 1.0]:
		# The ears, one folding a little at its tip.
		var root := HEAD + Vector3(s * 0.085, 0.13, 0.03)
		var turn := R.turned(s * 12.0, -4.0) * R.spun(s * 15.0)
		R.leaf(b, root, turn, 0.34, 0.12, "leaf", q.metal, [GearFinish.satin(Color("fff6e6")), GearFinish.satin(Color("fffaf0"))], -0.03, 0.26, s * 0.05, 0.0, 6, 0.1, GearFinish.satin(Color("f4dcb8")))
		R.leaf(b, root + turn * Vector3(0, 0.03, 0.02), turn, 0.25, 0.056, "leaf", q.second, [q.main, q.second], -0.022, 0.2, s * 0.036, 0.0, 5, 0.2)
		R.lathe(b, root + turn * Vector3(0, 0.012, 0.004), turn, [[0.02, 0.034, q.metal], [0.0, 0.042, q.metal], [-0.02, 0.034, q.metal]], 9)
		R.stone(b, root + turn * Vector3(0, 0.012, 0.046), turn, Vector3(0.026, 0.026, 0.014), q.gem2, q.metal)
		for k in 2:
			var deg := s * (40.0 + 27.0 * k)
			R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.0, 0.196), t * R.turned(deg, -6.0) * R.spun(s * 24.0), 0.115 - 0.025 * k, 0.056, "leaf", q.metal, [q.second, q.main], 0.0, 0.18, 0.0, 0.0, 3, 0.2, q.metal)
	_sign(b, _brow(t, 0.04), t, 0.056, q)
	_drops(b, q, 0.08)
	_streamers(b, q, 0.4, 0.085, 1, [q.main, q.second, q.pale])


## ★200: the eclipse, its fire in a ring round the last black sliver of the moon, and the moth
## that flies to it.
static func _crown_moth(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.042, q.metal, q.band)
	var moon := HEAD + Vector3(0, 0.25, -0.11)
	for k in 13:
		var turn := R.spun((k - 6) * 24.0)
		var big := k % 2 == 0
		R.leaf(b, moon + turn * Vector3(0, 0.148, 0), turn, 0.13 if big else 0.082, 0.06, "flame", q.metal if big else q.gem, [q.gem, q.gem2] if not big else [q.metal, q.metal], 0.0, 0.16, 0.018, 0.0, 3, 0.2, q.metal)
	for face in 2:
		R.crescent(b, moon, R.turned(180.0 * face) * R.spun(28.0 - 56.0 * face), 0.153, 0.62, 74.0, 0.022, q.gem, GearFinish.gem(Color("1a0f30")), false, 16)
	R.ring(b, moon, I, 0.155, 0.012, 0.02, q.gem, null, true, 26)
	# The moth's feathered horns.
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([HEAD + Vector3(s * 0.05, 0.075, 0.16), HEAD + Vector3(s * 0.11, 0.17, 0.17), HEAD + Vector3(s * 0.21, 0.23, 0.13), HEAD + Vector3(s * 0.32, 0.21, 0.09)], 3)
		R.tube(b, path, range(path.size()).map(func(i: int) -> float: return 0.0095 - 0.0055 * i / path.size()), [q.metal, q.metal], 6)
		for i in range(2, path.size()):
			var along: Vector3 = (path[i] - path[i - 1]).normalized()
			for e: float in [-1.0, 1.0]:
				var way := (along * 0.75 + along.cross(Vector3.BACK) * e).normalized()
				var turn := Basis(way.cross(Vector3.BACK).normalized(), way, Vector3.BACK).orthonormalized()
				R.leaf(b, path[i - 1], turn, 0.085 * (1.0 - 0.07 * i), 0.034, "leaf", q.second, [q.second, q.gem2], 0.0, 0.2, 0.0, 0.0, 2, 0.1, q.second)
		R.ball(b, path[-1], 0.015, [q.gem], 7, 4)
		for k in 2:
			var deg := s * (42.0 + 27.0 * k)
			R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.0, 0.196), t * R.turned(deg, -6.0) * R.spun(s * 30.0), 0.13 - 0.03 * k, 0.062, "flame", q.metal, [q.main, q.second], 0.0, 0.18, 0.0, 0.0, 3, 0.2, q.metal)
	R.leaf(b, _brow(t, -0.012, 0.006), t, 0.14, 0.085, "flame", q.metal, [q.deep, q.main], 0.0, 0.14, 0.0, 0.0, 4, 0.2, q.metal)
	R.stone(b, _brow(t, 0.036, 0.018), t, Vector3(0.04, 0.056, 0.024), q.gem, q.metal, "drop", 10)
	_drops(b, q, 0.085)
	_streamers(b, q, 0.44, 0.09, 1, [q.deep, q.main, q.second])


## เทพ: three moons on the brow, the waxing, the full and the waning, and a long white veil.
static func _crown_oracle(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.034, q.metal, q.pale)
	_full(b, _brow(t, 0.1, -0.01), t, 0.062, q, 14)
	R.ring(b, _brow(t, 0.1, -0.016), t, 0.078, 0.007, 0.012, q.metal, null, true, 18)
	for s: float in [-1.0, 1.0]:
		var turn := t * R.turned(s * 30.0)
		R.crescent(b, HEAD + turn * Vector3(s * 0.012, 0.1, BROW.y + 0.004), turn * R.spun(s * -78.0), 0.075, 0.42, 96.0, 0.015, q.metal, q.moon, true, 14)
		R.leaf(b, HEAD + t * R.turned(s * 62.0) * Vector3(0, 0.004, 0.194), t * R.turned(s * 62.0, -4.0) * R.spun(s * 18.0), 0.13, 0.05, "leaf", q.metal, [q.pale, q.second], 0.0, 0.18, 0.0, 0.0, 4, 0.2, q.metal)
	R.stone(b, _brow(t, 0.004), t, Vector3(0.03, 0.044, 0.018), q.gem, q.metal, "drop", 9)
	R.leaf(b, _brow(t, 0.172, -0.012), t, 0.1, 0.042, "flame", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 3)
	# The veil, hung from the band behind the hair and drawn open to either side of it.
	for s: float in [-1.0, 1.0]:
		var veil := R.cut(HEAD, [Vector4(0.02, 0.2, 0.198, 0), Vector4(-0.1, 0.24, 0.245, 0), Vector4(-0.24, 0.255, 0.27, -0.01), Vector4(-0.42, 0.28, 0.31, -0.02)], 180.0 + (28.0 if s > 0.0 else -78.0), 180.0 + (78.0 if s > 0.0 else -28.0), 3, 0.012, func(d: float) -> float: return -0.0022 * (absf(d - 180.0) - 28.0) + 0.05)
		R.cloth(b, veil, [[0.0, q.main], [0.6, q.main], [1.0, q.pale]], 9, 4, q.pale, 0.16)
		R.border(b, veil, 0.945, 1.015, q.metal, 0.005, 9)
		R.edges(b, veil, 0.011, q.metal, 0.004, 4)
	R.crescent(b, HEAD + t * Vector3(0, 0.03, -0.2), t * R.turned(180.0), 0.066, 0.42, 96.0, 0.014, q.metal, q.moon, false, 12)
	R.stone(b, HEAD + t * Vector3(0, 0.036, -0.204), t * R.turned(180.0), Vector3(0.036, 0.036, 0.02), q.gem, q.metal, "oval", 8)
	_drops(b, q, 0.075)


## ★250, Moonlit Night: a crescent of silver as wide as the shoulders rises behind the
## head, the phases on a thread of light between its horns.
static func _crown_night(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.042, q.metal, q.band)
	var moon := HEAD + Vector3(0, 0.27, -0.12)
	R.crescent(b, moon, I, 0.235, 0.34, 104.0, 0.03, q.metal, q.band, true, 24)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			R.stone(b, moon + R.spun(s * (112.0 - 27.0 * k)) * Vector3(0, 0.199 + 0.005 * k, 0.014), I, Vector3(0.031, 0.031, 0.018) * (1.0 - 0.2 * k), q.gem2 if k == 1 else q.moon, q.metal, "oval", 7)
	# The phases arch from horn to horn.
	R.ring(b, moon, I, 0.228, 0.006, 0.01, q.trim, null, true, 12, -50.0, 50.0)
	for k in 5:
		var turn := R.spun((k - 2) * 22.0)
		_phase(b, moon + turn * Vector3(0, 0.228, 0.004), I, 0.031 if k != 2 else 0.05, k - 2, q)
	_full(b, moon + Vector3(0, 0.228, -0.006), R.turned(180.0), 0.05, q)
	Weaver.star(b, moon + Vector3(0, 0.318, 0), I, 0.048, 8, q.trim, false, 0.34, 0.3, 1.5)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var deg := s * (36.0 + 28.0 * k)
			R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.0, 0.196), t * R.turned(deg, -6.0) * R.spun(s * 26.0), 0.14 - 0.03 * k, 0.058, "leaf", q.metal, [q.main, q.second], 0.0, 0.18, 0.0, 0.0, 3, 0.2, q.metal)
	R.crescent(b, _brow(t, 0.066, -0.004), t, 0.07, 0.4, 100.0, 0.016, q.trim, null, true, 14)
	R.stone(b, _brow(t, 0.066, 0.004), t, Vector3(0.05, 0.05, 0.028), q.gem, q.metal, "oval", 10)
	_drops(b, q, 0.09)
	_streamers(b, q, 0.46, 0.09, 2, [q.main, q.second, q.pale])


## ★350, Cloud Moon: the two flying loops of a heavenly dancer, a moon sunk in cloud.
static func _crown_cloud(b: Dictionary, q: Dictionary, t: Basis) -> void:
	var foam := GearFinish.pearl(WHITE)
	_band(b, q, t, 0.036, q.metal, q.main)
	for s: float in [-1.0, 1.0]:
		var lie := R.turned(s * 14.0) * R.spun(s * 20.0)
		var foot := HEAD + Vector3(s * 0.085, 0.13, -0.05)
		for loop in 2:
			var big := [1.0, 0.56][loop] as float
			var path := []
			var outs := []
			for i in 15:
				var a := deg_to_rad(lerpf(-172.0, 172.0, i / 14.0))
				path.append(foot + lie * (Vector3(sin(a) * 0.092, 0.185 + cos(a) * 0.185, 0.0) * big + Vector3(0, 0, 0.012 * loop)))
				outs.append(lie * Vector3(sin(a), cos(a) * 0.8, 0))
			R.sash(b, path, outs, 0.05 - 0.012 * loop, [q.deep, q.main, q.pale, q.main, q.deep] if loop == 0 else [q.second, q.pale, q.second], q.metal, 1.0, lie.z)
		R.stone(b, foot + lie * Vector3(0, 0.012, 0.022), lie, Vector3(0.052, 0.052, 0.03), q.gem2, q.metal)
		_full(b, foot + lie * Vector3(0, 0.372, 0.012), lie, 0.026, q, 8)
		for k in 3:
			var deg := s * (42.0 + 34.0 * k)
			var r := [0.06, 0.052, 0.046][k] as float
			R.scroll(b, HEAD + t * R.turned(deg) * Vector3(0, 0.03 + r * 0.4, 0.194), t * R.turned(deg, -6.0), r, 1.35, r * 0.27, 0.018, foam, null, s * 200.0, s, true, 13)
		R.drop(b, HEAD + Vector3(s * 0.212, -0.004, 0.04), 0.08, q.gem, q.metal)
	R.ball(b, _brow(t, 0.1, -0.03), 0.07, [q.moon], 12, 8)
	R.crescent(b, _brow(t, 0.1, -0.034), t * R.spun(-20.0), 0.098, 0.3, 90.0, 0.014, q.metal, null, true, 16)
	for s: float in [-1.0, 1.0]:
		R.scroll(b, _brow(t, 0.052, 0.0) + t * Vector3(s * 0.056, 0, -0.01), t * R.turned(s * 16.0), 0.05, 1.3, 0.0135, 0.02, foam, null, 90.0, -s, true, 13)
	R.stone(b, _brow(t, 0.03, 0.014), t, Vector3(0.034, 0.046, 0.022), q.gem, q.metal, "drop", 10)
	_streamers(b, q, 0.46, 0.085, 1, [q.main, q.pale, q.second])


## ★500: the full moon itself risen over the head in an open ring of white gold, its phases
## round it; pearls hang at the temples from a lotus of the same gold.
static func _crown_full(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.036, q.metal, q.second)
	var moon := HEAD + Vector3(0, 0.262, -0.11)
	var full := moon + Vector3(0, 0.1, 0)
	for face in 2:
		var turn := R.turned(180.0 * face)
		R.stone(b, full + turn.z * 0.004, turn, Vector3(0.23, 0.23, 0.05), q.moon, q.metal, "oval", 18)
		# The moon's seas, laid in lilac.
		for v in [[-0.045, 0.03, 0.036], [0.034, 0.05, 0.026], [0.042, -0.02, 0.018], [-0.03, -0.045, 0.02]]:
			var spot := Vector2(v[0], v[1])
			R.stone(b, full + turn * Vector3(spot.x, spot.y, 0.05 - 0.1 * spot.length()), turn * Basis(Vector3(spot.y, -spot.x, 0).normalized(), -0.16), Vector3(float(v[2]) * 2.0, float(v[2]) * 1.8, 0.006), GearFinish.pearl(Color("dccff8")), null, "oval", 8)
		R.ring(b, moon, turn, 0.215, 0.022, 0.02, q.metal, q.moon, false, 26)
	for k in 7:
		var turn := R.spun((k - 3) * 36.0)
		var at := moon + turn * Vector3(0, 0.252, 0)
		if k == 3:
			R.leaf(b, at - turn.y * 0.02, turn, 0.15, 0.075, "leaf", q.metal, [q.gem, q.gem], 0.0, 0.2, 0.0, 0.004, 4, 0.24, q.metal)
		elif k % 2 == 0:
			R.crescent(b, at + turn.y * 0.024, turn, 0.05, 0.44, 96.0, 0.013, q.metal, null, true, 9)
			R.ball(b, at + turn.y * 0.028, 0.018, [q.moon], 7, 4)
		else:
			R.leaf(b, at - turn.y * 0.016, turn, 0.1, 0.056, "leaf", q.metal, [q.moon, q.moon], 0.0, 0.2, 0.0, 0.0, 3, 0.2, q.metal)
	# The lotus crown.
	for k in 7:
		var deg := (k - 3) * 25.0
		R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.0, 0.194), t * R.turned(deg, -8.0), 0.15 - 0.022 * absf(k - 3.0), 0.082, "leaf", q.metal, [q.second, q.moon], 0.0, 0.2, 0.0, 0.005, 4, 0.18, q.metal)
	R.stone(b, _brow(t, 0.036, 0.022), t, Vector3(0.042, 0.058, 0.026), q.gem, q.metal, "drop", 10)
	for s: float in [-1.0, 1.0]:
		_full(b, HEAD + Vector3(s * 0.208, 0.012, 0.02), R.turned(s * 78.0), 0.036, q)
		for k in 2:
			R.beads(b, HEAD + Vector3(s * 0.21, -0.02, 0.045 - 0.034 * k), HEAD + Vector3(s * 0.216, -0.15 + 0.03 * k, 0.05 - 0.036 * k), 0.0, 5, 0.0105, [q.moon, q.moon, q.gem])
	_streamers(b, q, 0.46, 0.09, 1, [q.pale, q.pale, q.second])


## Chatur, the Moon Goddess: a Thai crown of three tiers before a great fan of crescents,
## one within the other, edged in golden flame.
static func _crown_goddess(b: Dictionary, q: Dictionary, t: Basis) -> void:
	_band(b, q, t, 0.05, q.metal, q.band)
	var hub := HEAD + Vector3(0, 0.2, -0.165)
	for k in 2:
		var r := [0.22, 0.136][k] as float
		for face in 2:
			R.crescent(b, hub + Vector3(0, 0.02 * k, 0.0), R.turned(180.0 * face), r, [0.27, 0.3][k], [96.0, 104.0][k], 0.022, q.metal, [q.main, q.pale][k], false, [22, 14][k])
	for k in 9:
		var turn := R.spun(180.0 + (k - 4) * 31.0)
		R.leaf(b, hub + turn * Vector3(0, 0.216, 0), turn, 0.095 if k % 2 == 0 else 0.07, 0.058, "flame", q.metal, [q.second, q.gem] if k % 2 == 0 else [q.metal, q.metal], 0.0, 0.2, 0.024 * signf(k - 4.0), 0.0, 3, 0.22, q.metal)
	for s: float in [-1.0, 1.0]:
		var tip := hub + R.spun(s * 49.0) * Vector3(0, 0.216, 0)
		R.leaf(b, tip, R.spun(s * 10.0), 0.11, 0.058, "flame", q.metal, [q.second, q.gem], 0.0, 0.2, s * 0.03, 0.0, 4, 0.22, q.metal)
		R.ball(b, tip, 0.022, [q.moon], 8, 5)
	# The crown.
	var cap := R.cut(HEAD, [Vector4(0.17, 0.05, 0.05, 0), Vector4(0.14, 0.105, 0.102, 0), Vector4(0.08, 0.168, 0.162, 0), Vector4(0.015, 0.194, 0.188, 0)], -180.0, 180.0, 0, 0.0, Callable(), t)
	R.cloth(b, cap, [[0.0, q.main], [1.0, q.deep]], 20, 3, null, 0.0)
	for ring in 2:
		var r := [0.166, 0.112][ring] as float
		R.band(b, HEAD + t * Vector3(0, [0.082, 0.137][ring], 0), t, Vector2(r, r * 0.97), [[0.012, -0.002], [0.0, 0.012], [-0.012, 0.0]], [q.metal, q.metal, q.metal], 16)
	R.lathe(b, HEAD + t * Vector3(0, 0.17, 0), t, [[0.145, 0.002, q.metal], [0.085, 0.014, q.metal], [0.075, 0.028, q.metal], [0.065, 0.019, q.metal], [0.05, 0.031, q.metal], [0.04, 0.046, q.metal], [0.03, 0.032, q.metal], [0.015, 0.051, q.metal], [0.0, 0.066, q.metal]], 9)
	for k in 7:
		var deg := (k - 3) * 24.0
		R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.012, 0.196), t * R.turned(deg, -10.0), 0.13 - 0.02 * absf(k - 3.0), 0.07, "flame", q.metal, [q.metal, q.main] if k != 3 else [q.metal, q.metal], 0.0, 0.18, 0.0, 0.0, 3, 0.22, q.metal)
	R.crescent(b, _brow(t, 0.14, -0.012), t, 0.07, 0.42, 96.0, 0.016, q.trim, null, true, 14)
	R.stone(b, _brow(t, 0.034, 0.02), t, Vector3(0.046, 0.062, 0.028), q.gem, q.metal, "drop", 10)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			R.leaf(b, HEAD + t * Vector3(s * 0.202, -0.01, 0.03 - 0.05 * k), t * R.turned(s * 70.0) * R.spun(s * -14.0), 0.17 - 0.03 * k, 0.075, "flame", q.metal, [q.metal, q.second], 0.05, 0.2, 0.0, 0.0, 4, 0.26, q.metal)
	_drops(b, q, 0.095, -0.006)


# --- The robe --------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	M._bodice(b, {"g": maxi(g, 1), "metal": q.metal if g > 0 else q.deep, "main": q.main}, q.pale if g != HIGH else q.main, q.main, 14.0)
	if g == 0:
		M._tails(b, q.pale, q.main, 14.0)
	_crossed(b, q)
	match g:
		NOVICE: _robe_novice(b, q)
		ACOLYTE: _robe_acolyte(b, q)
		PRIEST: _robe_priest(b, q)
		HIGH: _robe_high(b, q)
		BLOOM: _robe_bloom(b, q)
		TIDE: _robe_tide(b, q)
		HARVEST: _robe_harvest(b, q)
		MOTH: _robe_moth(b, q)
		ORACLE: _robe_oracle(b, q)
		NIGHT: _robe_night(b, q)
		CLOUD: _robe_cloud(b, q)
		FULL: _robe_full(b, q)
		GODDESS: _robe_goddess(b, q)


## The collars cross on the breast, the left over the right, pale within dark.
static func _crossed(b: Dictionary, q: Dictionary) -> void:
	var rim: Color = q.metal if int(q.g) > 0 else q.deep
	for e in [[1.0, 0.0, q.pale], [-1.0, 0.0045, q.pale]]:
		var s: float = e[0]
		var z: float = e[1]
		var line := []
		for v: Vector3 in [Vector3(0.07, 0.098, 0.05), Vector3(0.062, 0.05, 0.104), Vector3(0.026, -0.012, 0.124), Vector3(-0.028, -0.066, 0.128), Vector3(-0.062, -0.106, 0.116)]:
			line.append(Vector3(v.x * s, v.y, v.z + z))
		var path := Tailor.curve(line, 2)
		var outs := []
		var widths := []
		for i in path.size():
			var v: Vector3 = path[i]
			outs.append(Vector3(v.x * 2.2, 0.06, 1.0).normalized())
			widths.append(0.021)
		R.strap(b, path, outs, widths, 0.006, rim, q.band, false)
	# The white of the shirt at the throat.
	for s: float in [-1.0, 1.0]:
		R.strap(b, [Vector3(s * 0.052, 0.1, 0.056), Vector3(s * 0.036, 0.056, 0.106), Vector3(s * 0.002, 0.006, 0.125)], [Vector3(s * 0.8, 0.1, 1), Vector3(s * 0.4, 0.1, 1), Vector3(0, 0.1, 1)], [0.011, 0.012, 0.009], 0.004, q.pale if int(q.g) != HIGH else q.main, null, false)


## A long coat behind, bordered; the moon's sign on the back at [param at_u].
static func _train(b: Dictionary, q: Dictionary, c: Dictionary, n: int, tints: Array, inner: Color, rows := 4, sign_u := 0.5, sign_r := 0.07) -> void:
	R.cloth(b, c, tints, n, rows, inner, 0.22)
	R.border(b, c, 0.948, 1.015, q.metal, 0.0065, n)
	R.edges(b, c, 0.014, q.metal, 0.005, 5)
	if sign_r > 0.0:
		var s := R.seat(c, 180.0, sign_u, 0.01)
		_sign(b, s.origin, s.basis, sign_r, q)


## The cloud collar: lobes of silk round the shoulders, a moon hung from each.
static func _lobes(b: Dictionary, q: Dictionary, n: int, long: float, wide: float, field: Array, shape := "round", lift := 40.0) -> void:
	R.petals(b, Vector3(0, 0.082, -0.008), Vector2(0.11, 0.094), n, 20.0, 340.0, lift, long, wide, shape, q.metal, field, 0.02, 0.15, 0.0, 3, 0.14)


## Long scarves that fall from the shoulders behind the arms.
static func _scarves(b: Dictionary, q: Dictionary, long: float, width: float, field: Array, n := 1) -> void:
	for s: float in [-1.0, 1.0]:
		for k in n:
			var root := Vector3(s * (0.15 - 0.04 * k), 0.05, -0.1 - 0.012 * k)
			_fall(b, root, long * (1.0 - 0.13 * k), s * (0.17 + 0.05 * k), -0.13 - 0.02 * k, width, field, q.metal, Vector3(0, 0, -1), 1.5, 3)


static func _robe_novice(b: Dictionary, q: Dictionary) -> void:
	# A short scholar's cape over the crossed robe, a cord and a paper moon.
	var m := M._mantle(q, 0.012, Vector2(0.176, 0.148), 34.0, func(d: float) -> float: return 0.012 * maxf(0.0, -cos(deg_to_rad(d))))
	R.cloth(b, m, [[0.0, q.second], [0.76, q.second], [0.76, q.pale], [1.0, q.pale]], 26, 3, q.deep)
	R.edges(b, m, 0.01, q.deep, 0.004, 3)
	R.crescent(b, Vector3(0, -0.012, -0.162), R.turned(180.0), 0.036, 0.44, 96.0, 0.008, q.metal, null, false, 10)


static func _robe_acolyte(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.32, 0.22, 0.222, 50.0, 8, 0.011, func(d: float) -> float: return 0.03 * maxf(0.0, -cos(deg_to_rad(d))))
	_train(b, q, c, 24, [[0.0, q.main], [0.8, q.main], [0.8, q.band], [1.0, q.band]], q.second, 4, 0.55, 0.06)
	_lobes(b, q, 10, 0.12, 0.098, [q.second, q.pale])
	_ruche(b, q, 0.03, 38.0)


## A low standing collar.
static func _ruche(b: Dictionary, q: Dictionary, high: float, gap: float, field: Variant = null) -> void:
	var c := M._collar(b, q, high, 0.03, gap, field if field is Color else q.band, q.pale)
	R.border(b, c, -0.05, 0.13, q.metal, 0.004, 18)


static func _robe_priest(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.42, 0.25, 0.235, 54.0, 9, 0.013, func(d: float) -> float: return 0.02 * absf(sin(deg_to_rad(d * 4.5))))
	_train(b, q, c, 28, [[0.0, q.main], [0.8, q.main], [0.8, q.band], [1.0, q.band]], q.second, 4, 0.5, 0.075)
	_lobes(b, q, 10, 0.145, 0.108, [q.main, q.second])
	_lobes(b, q, 9, 0.085, 0.085, [q.pale, q.pale], "round", 56.0)
	_ruche(b, q, 0.05, 44.0)
	_scarves(b, q, 0.4, 0.075, [q.second, q.second, q.pale])


static func _robe_high(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.47, 0.285, 0.275, 57.0, 9, 0.014, func(d: float) -> float: return 0.05 * maxf(0.0, -cos(deg_to_rad(d))) - 0.03)
	_train(b, q, c, 30, [[0.0, q.main], [0.55, q.main], [0.78, q.pale], [0.78, q.band], [1.0, q.band]], q.pale, 4, 0.5, 0.085)
	_lobes(b, q, 11, 0.16, 0.112, [q.band, q.band], "shield")
	_lobes(b, q, 10, 0.1, 0.088, [q.main, q.main], "round", 54.0)
	_ruche(b, q, 0.07, 50.0)
	_scarves(b, q, 0.44, 0.085, [q.pale, q.second, q.main])


static func _robe_bloom(b: Dictionary, q: Dictionary) -> void:
	var white := GearFinish.satin(Color("fffdf6"))
	var c := M._back(0.45, 0.285, 0.275, 57.0, 9, 0.014, func(d: float) -> float: return 0.055 * pow(absf(cos(deg_to_rad(d * 4.5))), 1.5) - 0.03)
	_train(b, q, c, 32, [[0.0, q.main], [0.6, q.main], [0.8, q.second], [1.0, q.pale]], q.second, 4, 0.52, 0.075)
	# A lily turned upside down over the shoulders.
	R.petals(b, Vector3(0, 0.08, -0.008), Vector2(0.112, 0.096), 9, 22.0, 338.0, 44.0, 0.19, 0.135, "leaf", white, [q.second, white, white], 0.05, 0.2, 0.008, 5, 0.07, GearFinish.satin(Color("f2cfdc")))
	R.petals(b, Vector3(0, 0.1, -0.008), Vector2(0.088, 0.078), 9, 18.0, 342.0, 58.0, 0.1, 0.07, "leaf", q.metal, [GearFinish.satin(Color("1f7a4c")), GearFinish.satin(Color("8ed070"))], 0.02, 0.18, 0.0, 3, 0.16)
	_ruche(b, q, 0.055, 50.0)
	_lily(b, Vector3(0, 0.012, 0.142), Basis(Vector3.RIGHT, -0.1), 0.062, q)
	_scarves(b, q, 0.42, 0.08, [q.pale, q.pale, q.second])


static func _robe_tide(b: Dictionary, q: Dictionary) -> void:
	var foam := GearFinish.pearl(WHITE)
	var c := M._back(0.47, 0.31, 0.3, 58.0, 9, 0.016, func(d: float) -> float: return 0.04 * absf(sin(deg_to_rad(d * 4.5))) - 0.02)
	R.cloth(b, c, [[0.0, q.main], [0.35, q.main], [0.62, q.deep], [0.86, q.second], [1.0, foam]], 32, 5, q.second)
	R.border(b, c, 0.95, 1.02, foam, 0.01, 32)
	R.edges(b, c, 0.014, q.metal, 0.005, 6)
	# Rollers coming in along the hem.
	for k in 5:
		var s := R.seat(c, 180.0 + (k - 2) * 21.0, 0.72 - 0.05 * (k % 2), 0.008)
		R.scroll(b, s.origin, s.basis, 0.052, 1.4, 0.0125, 0.012, q.trim, null, -110.0, 1.0 if k < 3 else -1.0, false, 13)
	var e := R.seat(c, 180.0, 0.36, 0.01)
	_sign(b, e.origin, e.basis, 0.062, q)
	_lobes(b, q, 11, 0.15, 0.105, [q.main, q.second])
	R.petals(b, Vector3(0, 0.1, -0.008), Vector2(0.088, 0.078), 10, 18.0, 342.0, 58.0, 0.09, 0.08, "round", q.trim, [q.pale, q.pale], 0.02, 0.16, 0.0, 3, 0.16)
	_ruche(b, q, 0.06, 50.0)
	_scarves(b, q, 0.45, 0.085, [q.main, q.second, q.pale])


static func _robe_harvest(b: Dictionary, q: Dictionary) -> void:
	var white := Color("fffaf0")
	var c := M._back(0.48, 0.3, 0.29, 58.0, 9, 0.014, func(d: float) -> float: return 0.03 * absf(cos(deg_to_rad(d * 4.5))))
	_train(b, q, c, 32, [[0.0, q.main], [0.72, q.main], [0.72, q.second], [0.79, q.second], [0.79, q.band], [1.0, q.band]], q.second, 4, 0.5, 0.0)
	var e := R.seat(c, 180.0, 0.46, 0.008)
	R.stone(b, e.origin, e.basis, Vector3(0.17, 0.17, 0.03), GearFinish.pearl(Color("ffe6ac")), q.metal, "oval", 16)
	_rabbit_one(b, e.origin + e.basis.z * 0.024, e.basis, 0.066, GearFinish.satin(white))
	_lobes(b, q, 11, 0.17, 0.116, [q.main, q.second], "shield")
	# The rabbit's own fur for a collar.
	R.fur(b, Vector3(0, 0.092, -0.008), Vector2(0.104, 0.088), 15, 18.0, 342.0, 46.0, func(d: float) -> float: return 0.1 * (1.0 - 0.3 * maxf(0.0, cos(deg_to_rad(d)))), 0.08, Color("f0d6ae"), white)
	R.fur(b, Vector3(0, 0.116, -0.01), Vector2(0.08, 0.072), 11, 30.0, 330.0, 64.0, 0.078, 0.076, Color("f6e2c2"), white, 0.0, 1.0)
	_scarves(b, q, 0.44, 0.085, [q.second, q.main, q.second])
	for s: float in [-1.0, 1.0]:
		R.ball(b, Vector3(s * 0.026, 0.026, 0.156), 0.024, [white, white, Color("f0d6ae")], 9, 6)


static func _rabbit_one(b: Dictionary, at: Vector3, basis: Basis, r: float, color: Color) -> void:
	R.stone(b, at + basis * Vector3(0.12, -0.24, 0) * r, basis, Vector3(0.95, 0.78, 0.26) * r, color, null, "oval", 9)
	R.stone(b, at + basis * Vector3(-0.27, 0.08, 0) * r, basis, Vector3(0.52, 0.46, 0.24) * r, color, null, "oval", 8)
	for k in 2:
		R.stone(b, at + basis * Vector3(-0.14 + 0.2 * k, 0.45 - 0.08 * k, 0) * r, basis * R.spun(10.0 + 24.0 * k), Vector3(0.2, 0.62, 0.16) * r, color, null, "leaf", 6)


static func _robe_moth(b: Dictionary, q: Dictionary) -> void:
	# The moth sleeps on the shoulders: two pairs of wings folded for a cloak.
	for pair in 2:
		var low := [0.5, 0.31][pair] as float
		for s: float in [-1.0, 1.0]:
			var from := 180.0 if s > 0.0 else 118.0 - 6.0 * pair
			var to := 242.0 + 6.0 * pair if s > 0.0 else 180.0
			var c := R.cut(Vector3(0, 0, -0.008 - 0.012 * pair), [Vector4(0.09, 0.12, 0.09, 0), Vector4(-0.01, 0.178, 0.148, 0), Vector4(-low * 0.5, 0.25 + 0.03 * pair, 0.21, 0), Vector4(-low, 0.33, 0.3 - 0.07 * pair, 0)], from, to, 3, 0.009, func(d: float) -> float:
				var u := absf(d - 180.0) / 62.0
				return 0.13 * u * u - 0.045 * absf(sin(u * PI * 2.0)) * (1.0 - 0.4 * u))
			R.cloth(b, c, [[0.0, q.deep], [0.42, q.main], [0.7, q.second], [0.7, q.band], [0.88, q.band], [0.88, q.gem2], [1.0, q.gem2]] if pair == 0 else [[0.0, q.main], [0.5, q.main], [0.78, q.second], [0.78, q.band], [1.0, q.band]], 16, 5, q.second, 0.2)
			R.border(b, c, 0.95, 1.02, q.metal, 0.0065, 16)
			R.edges(b, c, 0.013, q.metal, 0.005, 5)
			# The eye on each wing is a moon.
			var eye := R.seat(c, 180.0 + s * (35.0 if pair == 0 else 30.0), 0.66 if pair == 0 else 0.6, 0.008)
			var r := 0.05 if pair == 0 else 0.038
			R.stone(b, eye.origin, eye.basis, Vector3(r * 2.0, r * 2.0, r * 0.5), GearFinish.pearl(Color("f0dcff")), q.metal, "oval", 12)
			R.crescent(b, eye.origin + eye.basis.z * 0.016, eye.basis * R.spun(s * 70.0), r * 0.94, 0.66, 70.0, 0.008, q.gem, null, false, 10)
			for k in 2:
				var ray := R.seat(c, 180.0 + s * (18.0 + 30.0 * k), 0.36, 0.005)
				R.petal(b, ray.origin, ray.basis, low * 0.32, 0.016, "leaf", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 2)
	# Its furred neck, and the collar.
	R.fur(b, Vector3(0, 0.092, -0.008), Vector2(0.104, 0.088), 14, 20.0, 340.0, 44.0, 0.11, 0.086, q.deep, Color("b890e0"))
	R.fur(b, Vector3(0, 0.114, -0.01), Vector2(0.08, 0.072), 10, 34.0, 326.0, 62.0, 0.084, 0.08, Color("3a2460"), Color("dcc4f6"), 0.0, 1.0)
	_sign(b, Vector3(0, 0.03, 0.15), Basis(Vector3.RIGHT, -0.08), 0.05, q)


static func _robe_oracle(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.45, 0.255, 0.24, 52.0, 8, 0.012)
	_train(b, q, c, 26, [[0.0, q.main], [0.82, q.main], [0.82, q.band], [1.0, q.band]], q.second, 4, 0.62, 0.066)
	var m := M._mantle(q, 0.036, Vector2(0.2, 0.17), 22.0, func(d: float) -> float: return 0.04 * maxf(0.0, -cos(deg_to_rad(d))))
	R.cloth(b, m, [[0.0, q.main], [0.4, q.main], [0.86, q.second], [1.0, q.second]], 30, 4)
	R.border(b, m, 0.92, 1.03, q.metal, 0.006, 30)
	R.edges(b, m, 0.012, q.metal, 0.005, 4)
	for k in 5:
		var s := R.seat(m, 180.0 + (k - 2) * 46.0, 0.74, 0.008)
		_phase(b, s.origin, s.basis, 0.022, k - 2, q)
	_ruche(b, q, 0.05, 46.0, q.main)
	_sign(b, Vector3(0, 0.03, 0.144), I, 0.042, q)


static func _robe_night(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.5, 0.325, 0.315, 60.0, 9, 0.015, func(d: float) -> float: return 0.06 * pow(absf(cos(deg_to_rad(d * 4.5))), 1.4) - 0.035)
	R.cloth(b, c, [[0.0, q.band], [0.5, q.band], [0.78, q.main], [0.93, q.second], [1.0, q.second]], 34, 5, q.second)
	R.border(b, c, 0.945, 1.018, q.metal, 0.007, 34)
	R.edges(b, c, 0.016, q.metal, 0.005, 6)
	# The great moon on the back, its phases under it.
	var e := R.seat(c, 180.0, 0.42, 0.012)
	R.crescent(b, e.origin, e.basis * R.spun(24.0), 0.105, 0.44, 80.0, 0.014, q.metal, q.moon, false, 20)
	Weaver.star(b, e.origin + e.basis * Vector3(0.02, 0.02, 0), e.basis, 0.034, 8, q.trim, false, 0.36, 0.24, 1.4)
	for k in 5:
		var s := R.seat(c, 180.0 + (k - 2) * 17.0, 0.76 - 0.03 * absf(k - 2.0), 0.008)
		_phase(b, s.origin, s.basis, 0.026 if k != 2 else 0.033, k - 2, q)
	_lobes(b, q, 11, 0.175, 0.118, [q.main, q.second], "shield", 38.0)
	_lobes(b, q, 10, 0.108, 0.09, [q.pale, q.pale], "round", 54.0)
	M._fan(b, q, 7, 0.16, 0.074, "leaf", [q.band, q.main], 78.0, 40.0)
	_scarves(b, q, 0.47, 0.09, [q.pale, q.second, q.pale], 2)
	_sign(b, Vector3(0, 0.028, 0.146), Basis(Vector3.RIGHT, -0.08), 0.05, q)


static func _robe_cloud(b: Dictionary, q: Dictionary) -> void:
	var foam := GearFinish.pearl(WHITE)
	var c := M._back(0.48, 0.32, 0.32, 60.0, 8, 0.02, func(d: float) -> float: return 0.045 * absf(sin(deg_to_rad(d * 4.0))) - 0.02)
	R.cloth(b, c, [[0.0, q.main], [0.42, q.main], [0.7, q.pale], [1.0, q.second]], 32, 5, q.second)
	R.border(b, c, 0.945, 1.02, foam, 0.012, 32)
	R.edges(b, c, 0.014, q.metal, 0.005, 6)
	var e := R.seat(c, 180.0, 0.4, 0.012)
	R.stone(b, e.origin, e.basis, Vector3(0.13, 0.13, 0.03), q.moon, q.metal, "oval", 14)
	for k in 4:
		var s := R.seat(c, 180.0 + [-20.0, -7.0, 8.0, 21.0][k], [0.5, 0.55, 0.54, 0.49][k], 0.02)
		R.scroll(b, s.origin, s.basis, [0.034, 0.042, 0.038, 0.03][k], 1.3, 0.0105, 0.012, foam, null, -95.0, 1.0 if k < 2 else -1.0, false, 11)
	R.petals(b, Vector3(0, 0.082, -0.008), Vector2(0.11, 0.094), 9, 22.0, 338.0, 42.0, 0.155, 0.13, "round", foam, [q.main, q.pale], 0.026, 0.18, 0.0, 4, 0.16, q.main)
	R.petals(b, Vector3(0, 0.1, -0.008), Vector2(0.088, 0.078), 8, 18.0, 342.0, 58.0, 0.1, 0.104, "round", foam, [q.second, q.pale], 0.02, 0.18, 0.0, 3, 0.16)
	_ruche(b, q, 0.05, 50.0, q.pale)
	# The flying scarf, a great loop behind the shoulders and out under the arms.
	for s: float in [-1.0, 1.0]:
		var line := []
		var ways := []
		for i in 13:
			var u := i / 12.0
			var a := deg_to_rad(lerpf(0.0, 150.0, u))
			var out := Vector3(sin(a) * s, cos(a), 0)
			line.append(Vector3(out.x * (0.3 + 0.13 * u), out.y * 0.26 - 0.04, -0.21 + 0.09 * u * u - 0.03 * sin(u * PI)))
			ways.append(out + Vector3(0, 0, 0.5 - 0.7 * u))
		R.sash(b, line, ways, 0.078, [q.pale, q.main, q.main, q.pale, q.second], q.metal, 1.35, Vector3(0, 0, -1))
	_sign(b, Vector3(0, 0.03, 0.144), I, 0.046, q)


static func _robe_full(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.51, 0.33, 0.325, 60.0, 9, 0.016, func(d: float) -> float: return 0.04 * absf(cos(deg_to_rad(d * 4.5))) - 0.02)
	_train(b, q, c, 34, [[0.0, q.main], [0.66, q.main], [0.66, q.second], [0.78, q.second], [0.78, q.band], [1.0, q.band]], q.second, 4, 0.5, 0.0)
	R.border(b, c, 0.645, 0.68, q.metal, 0.004, 34)
	R.border(b, c, 0.765, 0.8, q.metal, 0.004, 34)
	var e := R.seat(c, 180.0, 0.4, 0.012)
	_sign(b, e.origin, e.basis, 0.085, q)
	for k in 5:
		var a := (k - 2) * 0.42
		R.drop(b, e.origin + e.basis * Vector3(sin(a) * 0.1, -cos(a) * 0.09, 0.0), 0.05 if k == 2 else 0.036, q.moon, q.metal)
	# Shells of pearl, three deep.
	R.petals(b, Vector3(0, 0.076, -0.008), Vector2(0.116, 0.098), 11, 20.0, 340.0, 36.0, 0.18, 0.122, "round", q.metal, [q.second, q.moon], 0.026, 0.16, 0.0, 3, 0.13)
	R.petals(b, Vector3(0, 0.094, -0.008), Vector2(0.096, 0.084), 10, 18.0, 342.0, 50.0, 0.12, 0.1, "round", q.metal, [q.gem, q.moon], 0.022, 0.16, 0.0, 3, 0.14)
	M._fan(b, q, 7, 0.17, 0.09, "round", [q.second, q.moon], 78.0, 40.0)
	_scarves(b, q, 0.48, 0.09, [q.pale, q.second, q.pale], 1)
	_sign(b, Vector3(0, 0.03, 0.146), Basis(Vector3.RIGHT, -0.08), 0.052, q)
	R.beads(b, Vector3(-0.1, 0.064, 0.118), Vector3(0.1, 0.064, 0.118), 0.075, 11, 0.0105, [q.moon])


static func _robe_goddess(b: Dictionary, q: Dictionary) -> void:
	var c := M._back(0.5, 0.33, 0.32, 60.0, 9, 0.015, func(d: float) -> float: return 0.07 * pow(absf(cos(deg_to_rad(d * 4.5))), 1.4) - 0.04)
	R.cloth(b, c, [[0.0, q.main], [0.5, q.main], [0.64, q.second], [0.64, q.band], [1.0, q.band]], 36, 4, q.second)
	R.border(b, c, 0.945, 1.018, q.metal, 0.009, 36)
	R.border(b, c, 0.625, 0.665, q.metal, 0.005, 36)
	R.edges(b, c, 0.02, q.metal, 0.007, 6)
	var e := R.seat(c, 180.0, 0.36, 0.012)
	_sign(b, e.origin, e.basis, 0.085, q)
	for k in 5:
		var s := R.seat(c, 180.0 + (k - 2) * 19.0, 0.8, 0.008)
		_phase(b, s.origin, s.basis, 0.026 if k != 2 else 0.034, k - 2, q)
	# Flames of silver, sea and gold round the shoulders.
	R.petals(b, Vector3(0, 0.078, -0.008), Vector2(0.114, 0.096), 11, 20.0, 340.0, 38.0, 0.18, 0.116, "flame", q.metal, [q.main, q.second], 0.03, 0.15, 0.004, 4, 0.18)
	R.petals(b, Vector3(0, 0.097, -0.008), Vector2(0.088, 0.078), 9, 14.0, 346.0, 54.0, 0.115, 0.09, "flame", q.metal, [q.pale, q.pale], 0.022, 0.16, 0.0, 3, 0.2)
	M._fan(b, q, 7, 0.17, 0.082, "flame", [q.main, q.second], 74.0, 38.0)
	# The chain of the goddess: moons across the breast.
	var heart := Vector3(0, 0.016, 0.146)
	for s: float in [-1.0, 1.0]:
		R.scroll(b, heart + Vector3(s * 0.052, 0.004, -0.01), R.turned(s * 18.0), 0.034, 1.3, 0.01, 0.012, q.metal, null, 90.0, -s, false, 12)
		R.leaf(b, heart + Vector3(s * 0.024, 0.012, 0), R.turned(s * 8.0) * R.spun(s * 38.0), 0.07, 0.032, "flame", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 3)
	R.crescent(b, heart, I, 0.052, 0.44, 92.0, 0.013, q.metal, q.moon, false, 14)
	R.stone(b, heart + Vector3(0, 0.004, 0.006), I, Vector3(0.044, 0.044, 0.026), q.gem, q.metal, "oval", 10)
	_scarves(b, q, 0.46, 0.085, [q.pale, q.second, q.main], 1)


# --- Shoulders ---------------------------------------------------------------------------

static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	var at := Vector3(side * 0.012, 0.01, 0.0)
	var out := Basis(Vector3.UP, side * PI * 0.5)
	var from := side * 90.0
	var w := M._sleeve(b, {"g": maxi(g, 1), "metal": q.metal if g > 0 else q.deep, "main": q.main}, side, [0.098, 0.108, 0.12, 0.128, 0.132, 0.136, 0.13, 0.135, 0.14, 0.138, 0.142, 0.142, 0.13][g], [0.145, 0.16, 0.172, 0.178, 0.18, 0.182, 0.18, 0.182, 0.19, 0.185, 0.185, 0.188, 0.18][g], [0.05, 0.08, 0.1, 0.11, 0.11, 0.115, 0.105, 0.115, 0.125, 0.125, 0.125, 0.13, 0.1][g],
		_sleeve_tints(q), q.pale if g not in [HIGH, MOTH] else q.second, 0.008, 6, 22, 0.1)
	if g in [PRIEST, HIGH, HARVEST, MOTH, ORACLE, NIGHT, FULL, GODDESS]:
		R.border(b, w, 0.6, 0.65, q.metal, 0.004, 22)
	match g:
		NOVICE:
			R.K.dome(b, at, out, Vector3(0.076, 0.05, 0.068), 108.0, 88.0, 4.0, [q.second, q.second], q.pale, 0.0, 0.08, 9, 3, 0.18)
			R.crescent(b, at + Vector3(side * 0.05, 0.046, 0.03), Basis(Vector3.UP, side * 0.8) * Basis(Vector3.RIGHT, -0.6), 0.024, 0.44, 96.0, 0.007, q.metal, null, false, 9)
		ACOLYTE:
			_silk_cap(b, q, at, from, 5, 0.105, 0.09, [q.second, q.pale])
			_moon_plate(b, q, at, side, 0.088, 0.3, q.second)
		PRIEST:
			_silk_cap(b, q, at, from, 6, 0.13, 0.092, [q.main, q.second])
			R.K.dome(b, at + Vector3(0, 0.012, 0), out, Vector3(0.082, 0.062, 0.076), 108.0, 88.0, 12.0, [q.band, q.band], q.metal, 14.0, 0.1, 11, 3, 0.2)
			_moon_plate(b, q, at, side, 0.108, 0.32, q.second)
		HIGH:
			_silk_cap(b, q, at, from, 6, 0.14, 0.098, [q.band, q.band])
			R.K.dome(b, at + Vector3(0, 0.012, 0), out, Vector3(0.09, 0.066, 0.084), 110.0, 88.0, 12.0, [q.band, q.band], q.metal, 16.0, 0.1, 11, 3, 0.2)
			_moon_plate(b, q, at, side, 0.128, 0.32, q.band)
			R.crescent(b, at + Vector3(side * 0.05, 0.058, 0.035), R.spun(side * 34.0), 0.075, 0.4, 100.0, 0.014, q.trim, null, true, 12)
		BLOOM:
			var white := GearFinish.satin(Color("fffdf6"))
			R.petals(b, at + Vector3(side * 0.006, 0.026, 0), Vector2(0.044, 0.048), 6, from - 118.0, from + 118.0, 48.0, 0.15, 0.108, "leaf", white, [q.second, white], 0.045, 0.2, 0.006, 4, 0.08, GearFinish.satin(Color("f2cfdc")))
			R.petals(b, at + Vector3(0, 0.044, 0), Vector2(0.034, 0.036), 5, from - 120.0, from + 120.0, 56.0, 0.09, 0.07, "leaf", q.metal, [GearFinish.satin(Color("1f7a4c")), GearFinish.satin(Color("8ed070"))], 0.016, 0.2, 0.0, 3, 0.18)
			_moon_plate(b, q, at, side, 0.118, 0.26, null)
			_lily(b, at + Vector3(side * 0.05, 0.076, 0.045), Basis(Vector3.UP, side * 0.5) * Basis(Vector3.RIGHT, -0.7), 0.068, q)
		TIDE:
			_silk_cap(b, q, at, from, 6, 0.14, 0.096, [q.main, q.second])
			R.K.dome(b, at + Vector3(0, 0.012, 0), out, Vector3(0.09, 0.068, 0.084), 110.0, 88.0, 10.0, [q.main, q.main], q.trim, 16.0, 0.1, 11, 3, 0.2)
			# The wave gathers over the shoulder and curls.
			for k in 2:
				var r := [0.09, 0.064][k] as float
				R.scroll(b, at + Vector3(side * [0.1, 0.1][k], [0.034, 0.012][k], [-0.07, 0.04][k]), R.turned(side * [14.0, 34.0][k]), r, 1.2, r * 0.32, r * 0.36, q.trim, q.main if k == 0 else null, -side * 100.0, -side, true, 15)
			R.stone(b, at + Vector3(side * 0.02, 0.05, 0.08), R.turned(side * 20.0, -36.0), Vector3(0.036, 0.05, 0.022), q.gem, q.metal, "drop", 9)
		HARVEST:
			_silk_cap(b, q, at, from, 6, 0.145, 0.1, [q.main, q.second])
			R.fur(b, at + Vector3(side * 0.004, 0.034, 0), Vector2(0.046, 0.05), 10, from - 132.0, from + 132.0, 46.0, 0.105, 0.082, Color("f0d6ae"), Color("fffaf0"))
			R.ball(b, at + Vector3(side * 0.094, 0.088, -0.05), 0.05, [GearFinish.pearl(Color("ffe2a0"))], 12, 8)
			_moon_plate(b, q, at, side, 0.12, 0.3, q.band)
		MOTH:
			# A small pair of wings opens on each shoulder.
			for k in 3:
				var turn := R.turned(side * 10.0) * R.spun(side * [24.0, 58.0, 92.0][k])
				R.leaf(b, at + Vector3(side * 0.018, 0.04 - 0.01 * k, -0.02 + 0.006 * k), turn, [0.24, 0.25, 0.2][k], [0.135, 0.13, 0.11][k], "leaf", q.metal, [q.main, q.second, q.gem2], -0.03, 0.16, side * 0.02, 0.004, 5, 0.12, q.main)
				R.stone(b, at + Vector3(side * 0.018, 0.04 - 0.01 * k, -0.02 + 0.006 * k) + turn * Vector3(0, [0.15, 0.155, 0.122][k], 0.004), turn, Vector3(0.05, 0.05, 0.02), GearFinish.pearl(Color("f0dcff")), q.gem, "oval", 9)
			R.fur(b, at + Vector3(side * 0.004, 0.034, 0), Vector2(0.046, 0.05), 9, from - 128.0, from + 128.0, 44.0, 0.1, 0.082, q.deep, Color("b890e0"))
			R.stone(b, at + Vector3(side * 0.03, 0.062, 0.05), Basis(Vector3.UP, side * 0.5) * Basis(Vector3.RIGHT, -0.6), Vector3(0.036, 0.05, 0.022), q.gem, q.metal, "drop", 9)
		ORACLE:
			_silk_cap(b, q, at, from, 5, 0.12, 0.11, [q.main, q.second])
			_moon_plate(b, q, at, side, 0.1, 0.28, q.moon)
			_fall(b, at + Vector3(side * 0.06, 0.02, -0.05), 0.34, side * 0.09, -0.06, 0.07, [q.main, q.main, q.second], q.metal, Vector3(side * 0.4, 0, -1), 1.4)
		NIGHT:
			_silk_cap(b, q, at, from, 6, 0.15, 0.1, [q.main, q.second])
			R.K.dome(b, at + Vector3(0, 0.012, 0), out, Vector3(0.094, 0.07, 0.088), 110.0, 88.0, 12.0, [q.band, q.band], q.metal, 18.0, 0.12, 12, 3, 0.2)
			_moon_plate(b, q, at, side, 0.142, 0.34, q.band)
			R.crescent(b, at + Vector3(side * 0.055, 0.06, 0.04), R.spun(side * 34.0), 0.085, 0.4, 100.0, 0.016, q.trim, null, true, 13)
			Weaver.star(b, at + Vector3(side * 0.105, 0.135, 0.0), R.spun(side * 30.0), 0.036, 8, q.trim, false, 0.34, 0.3, 1.4)
		CLOUD:
			var foam := GearFinish.pearl(WHITE)
			R.petals(b, at + Vector3(side * 0.006, 0.024, 0), Vector2(0.046, 0.05), 5, from - 116.0, from + 116.0, 42.0, 0.135, 0.12, "round", foam, [q.main, q.pale], 0.02, 0.2, 0.0, 4, 0.16)
			for k in 3:
				var deg: float = from + [-62.0, 0.0, 62.0][k]
				R.scroll(b, at + Vector3(sin(deg_to_rad(deg)) * 0.074, 0.062 if k == 1 else 0.046, cos(deg_to_rad(deg)) * 0.07), R.turned(deg, -38.0), 0.062 if k == 1 else 0.05, 1.4, 0.016, 0.022, foam, null, -110.0, -side if k != 2 else side, false, 13)
			_moon_plate(b, q, at, side, 0.112, 0.28, q.second)
			R.ball(b, at + Vector3(side * 0.066, 0.106, -0.004), 0.03, [q.moon], 10, 6)
		FULL:
			for row in 2:
				R.petals(b, at + Vector3(side * 0.008, 0.022 + 0.022 * row, 0), Vector2(0.05, 0.053) * (1.0 - 0.24 * row), 6 - row, from - 118.0, from + 118.0, 38.0 + 16.0 * row, 0.15 - 0.045 * row, 0.108 - 0.02 * row, "round", q.metal, [q.second, q.moon] if row == 0 else [q.gem, q.moon], 0.022, 0.2, 0.0, 4, 0.14)
			_moon_plate(b, q, at, side, 0.136, 0.3, q.moon)
			_full(b, at + Vector3(side * 0.088, 0.086, 0.0), R.turned(side * 16.0), 0.046, q, 12)
			_full(b, at + Vector3(side * 0.088, 0.086, -0.004), R.turned(180.0 + side * 16.0), 0.046, q, 12)
			for k in 3:
				R.drop(b, at + Vector3(side * (0.12 + 0.012 * absf(k - 1.0)), 0.0, -0.04 + 0.04 * k), 0.05, q.moon, q.metal)
		GODDESS:
			_silk_cap(b, q, at, from, 6, 0.15, 0.1, [q.main, q.second], "flame")
			R.K.dome(b, at + Vector3(0, 0.012, 0), out, Vector3(0.1, 0.074, 0.094), 110.0, 88.0, 8.0, [q.band, q.band], q.metal, 22.0, 0.14, 12, 3, 0.24)
			for k in 2:
				_moon_plate(b, {"metal": q.metal, "gem": q.gem}, at + Vector3(0, 0.01 * k, -0.026 + 0.034 * k), side, [0.142, 0.1][k], 0.32, [q.pale, q.deep][k])
			for k in 3:
				var turn := R.turned(side * 24.0) * R.spun(side * [36.0, 66.0, 96.0][k])
				R.leaf(b, at + Vector3(side * 0.07, 0.05, -0.07) + turn * Vector3(0, 0.06, 0), turn, [0.15, 0.14, 0.11][k], 0.062, "flame", q.metal, [q.second, q.gem], 0.0, 0.2, side * -0.03, 0.0, 4, 0.24, q.metal)


static func _sleeve_tints(q: Dictionary) -> Array:
	match int(q.g):
		NOVICE: return [[0.0, q.main], [0.7, q.main], [0.7, q.pale], [1.0, q.pale]]
		BLOOM: return [[0.0, q.main], [0.6, q.main], [0.86, q.second], [1.0, q.pale]]
		TIDE: return [[0.0, q.main], [0.55, q.main], [0.8, q.second], [1.0, GearFinish.pearl(WHITE)]]
		NIGHT: return [[0.0, q.band], [0.6, q.band], [0.6, q.main], [0.88, q.second], [1.0, q.second]]
		CLOUD: return [[0.0, q.main], [0.6, q.pale], [1.0, q.second]]
		MOTH: return [[0.0, q.main], [0.6, q.main], [0.6, q.band], [0.86, q.band], [0.86, q.gem2], [1.0, q.gem2]]
	return [[0.0, q.main], [0.62, q.main], [0.62, q.band], [1.0, q.band]]


static func _silk_cap(b: Dictionary, q: Dictionary, at: Vector3, from: float, n: int, long: float, wide: float, field: Array, shape := "round") -> void:
	R.petals(b, at + Vector3(signf(from) * 0.006, 0.024, 0), Vector2(0.05, 0.054), n, from - 116.0, from + 116.0, 36.0, long, wide, shape, q.metal, field, 0.012, 0.18, 0.0, 3, 0.16)


## The crescent that rides on the shoulder, horns up and out, a stone in its lap.
static func _moon_plate(b: Dictionary, q: Dictionary, at: Vector3, side: float, r: float, waist: float, field: Variant) -> void:
	# Set low and well back, the upper horn out over the arm: it clears the jaw from the side.
	var turn := R.turned(side * 38.0) * R.spun(side * 110.0)
	var hub := at + Vector3(side * (0.05 + r * 0.32), 0.022 + r * 0.16, -0.08)
	R.crescent(b, hub, turn, r, waist, 100.0, r * 0.17, q.metal, field, true, 14)
	R.stone(b, hub + turn * Vector3(0, -r * (1.0 - waist * 0.5), r * 0.09), turn, Vector3(r * 0.34, r * 0.34, r * 0.17), q.gem, q.metal, "oval", 8)


# --- The skirts and the belt of phases ----------------------------------------------------

static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var low := [0.09, 0.14, 0.165, 0.18, 0.18, 0.19, 0.185, 0.19, 0.215, 0.2, 0.2, 0.21, 0.205][g] as float
	var wide := [0.2, 0.212, 0.225, 0.238, 0.246, 0.254, 0.25, 0.252, 0.25, 0.258, 0.266, 0.268, 0.266][g] as float
	var top := Vector3(0, 0.092, -0.005)
	# The pleated underskirt shows at the opening and below the robe.
	var under := M._skirt(low + 0.026, Vector2(wide - 0.012, wide - 0.022), 13.0, 12, 0.0085, Callable(), -0.006)
	var c: Color = q.pale
	R.cloth(b, under, [[0.0, c], [0.8, c], [1.0, c if g not in [BLOOM, TIDE, CLOUD] else q.second]], 26, 2)
	R.border(b, under, 0.93, 1.015, q.metal if g > 0 else q.second, 0.005, 26)
	var hem := func(d: float) -> float: return 0.03 * pow(maxf(0.0, cos(deg_to_rad(d))), 3.0) + 0.0
	match g:
		BLOOM: hem = func(d: float) -> float: return 0.05 * pow(absf(cos(deg_to_rad(d * 3.5))), 1.5) - 0.028
		TIDE: hem = func(d: float) -> float: return 0.036 * absf(sin(deg_to_rad(d * 4.0))) - 0.02
		MOTH, GODDESS: hem = func(d: float) -> float: return 0.05 * pow(absf(cos(deg_to_rad(d * 4.0))), 1.4) - 0.03
		NIGHT: hem = func(d: float) -> float: return 0.045 * pow(absf(cos(deg_to_rad(d * 4.0))), 1.4) - 0.026
		CLOUD: hem = func(d: float) -> float: return 0.035 * absf(sin(deg_to_rad(d * 4.0))) - 0.03
		FULL: hem = func(d: float) -> float: return 0.03 * absf(cos(deg_to_rad(d * 4.0))) - 0.02
	var over := M._skirt(low, Vector2(wide, wide - 0.01), 27.0 if g < 4 else 34.0, 8, 0.011, hem)
	var tints := [[0.0, q.main], [0.76, q.main], [0.76, q.band], [1.0, q.band]]
	match g:
		NOVICE: tints = [[0.0, q.main], [0.82, q.main], [0.82, q.second], [1.0, q.second]]
		BLOOM: tints = [[0.0, q.main], [0.6, q.main], [0.84, q.second], [1.0, q.pale]]
		TIDE: tints = [[0.0, q.main], [0.5, q.deep], [0.8, q.second], [1.0, GearFinish.pearl(WHITE)]]
		NIGHT: tints = [[0.0, q.band], [0.5, q.band], [0.78, q.main], [0.94, q.second], [1.0, q.second]]
		CLOUD: tints = [[0.0, q.main], [0.6, q.pale], [1.0, q.second]]
		MOTH: tints = [[0.0, q.main], [0.6, q.main], [0.6, q.band], [0.86, q.band], [0.86, q.gem2], [1.0, q.gem2]]
	var n := 26 if g < 4 else 32
	R.cloth(b, over, tints, n, 4, null)
	R.border(b, over, 0.94, 1.02, (q.metal if g not in [TIDE, CLOUD] else GearFinish.pearl(WHITE)) if g > 0 else q.deep, 0.006, n)
	if g in [ACOLYTE, PRIEST, HIGH, HARVEST, ORACLE, FULL, GODDESS]:
		R.border(b, over, 0.735, 0.782, q.metal, 0.004, n)
	R.edges(b, over, 0.013, q.metal if g > 0 else q.deep, 0.005, 5)
	# The robe goes on up under the bodice, so that no waist shows when the arms rise.
	R.band(b, top + Vector3(0, 0.05, 0), I, Vector2(0.128, 0.112), [[0.035, 0.0], [-0.04, 0.004]], [q.main, q.main], 16)
	_hips(b, q, wide)
	_front(b, q, low)
	_girdle(b, q, top)


## What lies over the hips, on either side of the train: [param n] petals a side.
static func _hip(b: Dictionary, q: Dictionary, n: int, lift: float, long: float, wide: float, shape: String, field: Array, y := 0.0, rim: Variant = null, rows := 4) -> void:
	for s: float in [-1.0, 1.0]:
		R.petals(b, Vector3(0, 0.1 + y, -0.005), Vector2(0.144, 0.126), n, s * 44.0, s * 134.0, lift, long, wide, shape, rim if rim is Color else q.metal, field, long * 0.13, 0.17, 0.0, rows, 0.15)


static func _hips(b: Dictionary, q: Dictionary, wide: float) -> void:
	var foam := GearFinish.pearl(WHITE)
	match int(q.g):
		ACOLYTE: _hip(b, q, 3, 24.0, 0.095, 0.1, "round", [q.second, q.pale])
		PRIEST: _hip(b, q, 3, 24.0, 0.12, 0.112, "round", [q.second, q.main])
		HIGH: _hip(b, q, 3, 24.0, 0.125, 0.112, "shield", [q.band, q.band])
		BLOOM: _hip(b, q, 3, 30.0, 0.16, 0.124, "leaf", [q.second, GearFinish.satin(Color("fffdf6"))], 0.0, GearFinish.satin(Color("fffdf6")))
		TIDE:
			_hip(b, q, 3, 26.0, 0.125, 0.114, "round", [q.main, q.second], 0.0, q.trim)
			for s: float in [-1.0, 1.0]:
				R.scroll(b, R.turned(s * 74.0) * Vector3(0, 0, wide * 0.8), R.turned(s * 74.0, -20.0), 0.06, 1.3, 0.017, 0.022, q.trim, null, -s * 100.0, -s, false, 13)
		HARVEST:
			for s: float in [-1.0, 1.0]:
				R.fur(b, Vector3(0, 0.1, -0.005), Vector2(0.144, 0.126), 6, s * 40.0, s * 136.0, 36.0, 0.085, 0.088, Color("f0d6ae"), Color("fffaf0"))
		MOTH: _hip(b, q, 2, 26.0, 0.17, 0.15, "leaf", [q.main, q.second, q.gem2], 0.0, null, 5)
		ORACLE: _hip(b, q, 3, 22.0, 0.115, 0.12, "round", [q.main, q.second])
		NIGHT:
			_hip(b, q, 3, 26.0, 0.155, 0.116, "shield", [q.main, q.second])
			for s: float in [-1.0, 1.0]:
				R.crescent(b, R.turned(s * 58.0) * Vector3(0, 0, 0.178) + Vector3(0, 0.062, 0), R.turned(s * 58.0, -20.0), 0.044, 0.42, 96.0, 0.011, q.trim, null, false, 12)
		CLOUD: _hip(b, q, 3, 26.0, 0.13, 0.13, "round", [q.second, q.pale], 0.0, foam)
		FULL:
			_hip(b, q, 3, 26.0, 0.155, 0.122, "round", [q.second, q.moon])
			_hip(b, q, 3, 38.0, 0.09, 0.09, "round", [q.gem, q.moon], 0.004, null, 3)
		GODDESS:
			_hip(b, q, 3, 24.0, 0.17, 0.124, "flame", [q.main, q.second], 0.0, null, 5)
			_hip(b, q, 3, 36.0, 0.1, 0.086, "flame", [q.pale, q.pale], 0.004)


## The panel before the knees and the two ends of the sash over it.
static func _front(b: Dictionary, q: Dictionary, low: float) -> void:
	var g: int = q.g
	var turn := Basis(Vector3.RIGHT, deg_to_rad(-20.0))
	var fall := low + 0.055
	var root := Vector3(0, 0.082, 0.124)
	R.petal(b, root, turn, fall, 0.11 + 0.002 * g, "straight" if g not in [MOTH, GODDESS, BLOOM] else "point", q.metal if g > 0 else q.deep, [q.band, q.band] if g > 0 else [q.second, q.second], 0.012, 0.1, 0.0, 0.0, 5, 0.13, q.lining)
	var low_at := root + turn * Vector3(0, -fall * 0.7, 0.012)
	if g == NOVICE:
		R.crescent(b, low_at, turn, 0.026, 0.44, 96.0, 0.006, q.metal, null, false, 9)
	else:
		_sign(b, low_at, turn, 0.028 + 0.001 * g, q)
	# The sash's own ends, one longer than the other, and a jade disc on a cord.
	for s: float in [-1.0, 1.0]:
		var knot := Vector3(s * 0.03, 0.086, 0.146)
		R.sash(b, Tailor.curve([knot, knot + Vector3(s * 0.03, -0.07, 0.034), knot + Vector3(s * 0.036, -0.15, 0.062), knot + Vector3(s * 0.06, -(0.17 if g == 0 else low + (0.03 if s > 0.0 else -0.01)), 0.09)], 2), Vector3(1, 0, -0.3 * s), 0.036, [q.second, q.second, q.pale] if g != HIGH else [q.main, q.main], q.metal if g > 0 else q.deep, 1.5, Vector3(0, 0, 1))


## The girdle: wide silk, a cord of metal round it, the moon's phases on the front.
static func _girdle(b: Dictionary, q: Dictionary, top: Vector3) -> void:
	var g: int = q.g
	R.girdle(b, top, I, Vector2(0.141, 0.123), 0.046 if g == 0 else 0.056, q.metal if g > 0 else q.deep, q.second if g in [NOVICE, ACOLYTE] else q.band, 24, 0.011)
	var wing := 1 if g == NOVICE else 2
	for k in range(-wing, wing + 1):
		var deg := k * 24.0
		var a := deg_to_rad(deg)
		var at := top + Vector3(sin(a) * 0.153, 0, cos(a) * 0.137)
		_phase(b, at, R.turned(deg), 0.026 + 0.0006 * g if k == 0 else 0.0185, k, q)
	if g >= BLOOM:
		R.stone(b, top + Vector3(0, 0, 0.152), I, Vector3(0.024, 0.024, 0.012), q.gem, null, "oval", 8)
	# The novice's bow behind, its loops and tails.
	if g == NOVICE:
		var knot := top + Vector3(0, 0, -0.142)
		for s: float in [-1.0, 1.0]:
			R.leaf(b, knot, R.turned(180.0, 14.0) * R.spun(s * 74.0), 0.13, 0.085, "round", q.deep, [q.second, q.second], 0.02, 0.34, 0.0, 0.0, 4, 0.12, q.deep)
			_fall(b, knot + Vector3(s * 0.014, 0, 0), 0.24, s * 0.06, -0.07, 0.05, [q.second, q.second, q.pale], q.deep, Vector3(0, 0, -1), 1.4)
	# A cord with a disc of jade at the hip.
	var hang := R.turned(-44.0, -16.0)
	var hip := R.turned(-44.0) * Vector3(0, 0, 0.15) + Vector3(0, 0.07, -0.005)
	R.ring(b, hip + hang * Vector3(0, -0.02, 0.012), hang, 0.02, 0.0065, 0.008, q.moon if g != BLOOM else q.gem, null, false, 12)
	R.tassel(b, hip + hang * Vector3(0, -0.042, 0.012), 0.08, q.second if g != HIGH else q.gem, q.metal)


# --- Slippers ------------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.008)
	var leg := R.cut(c, [Vector4(0.004, 0.06, 0.062, 0), Vector4(-0.04, 0.057, 0.061, 0), Vector4(-0.084, 0.056, 0.062, 0.002)])
	var tone: Color = q.pale if g not in [HIGH, MOTH, NIGHT, GODDESS, FULL] else (q.band if g != FULL else q.second)
	R.cloth(b, leg, [[0.0, tone], [1.0, tone]], 12, 1, null, 0.0)
	# Ribbons crossed up the shin.
	for s: float in [-1.0, 1.0]:
		var line := []
		var outs := []
		for i in 7:
			var u := i / 6.0
			var a := s * lerpf(-1.9, 1.9, u)
			outs.append(Vector3(sin(a), 0, cos(a)))
			line.append(c + Vector3(sin(a) * 0.062, lerpf(-0.078, -0.01, u), cos(a) * 0.067))
		R.strap(b, line, outs, [0.007, 0.007, 0.007, 0.007, 0.007, 0.007, 0.007], 0.004, q.metal if g > 0 else q.second, null, false)
	R.band(b, c + Vector3(0, 0.002, 0), I, Vector2(0.062, 0.064), [[0.013, 0.0], [0.0, 0.01], [-0.013, 0.0]], [q.metal if g > 0 else q.second, q.metal if g > 0 else q.second, q.metal if g > 0 else q.second], 14)
	if g >= ACOLYTE:
		var shape: String = {BLOOM: "leaf", MOTH: "leaf", GODDESS: "flame"}.get(g, "round")
		R.petals(b, c + Vector3(0, -0.002, 0), Vector2(0.056, 0.058), 7, -180.0, 180.0, 15.0, 0.048 + 0.0015 * g, 0.06, shape, q.metal, [q.second, q.pale] if g not in [HIGH, FULL] else ([q.band, q.band] if g == HIGH else [q.second, q.moon]), 0.01, 0.16, 0.0, 3, 0.16)
	var knee := c + Vector3(0, -0.01, 0.067)
	if g == NOVICE:
		R.crescent(b, knee, I, 0.022, 0.44, 96.0, 0.006, q.metal, null, false, 9)
	else:
		_sign(b, knee, I, 0.026 + 0.0006 * g, q, false)
	if g >= HIGH:
		# A crescent on the outer ankle, horns back.
		for s: float in [-1.0, 1.0]:
			R.crescent(b, c + Vector3(s * 0.066, -0.055, -0.008), R.turned(s * 90.0) * R.spun(s * -60.0), 0.034, 0.4, 100.0, 0.009, q.trim, null, false, 9)


# --- Jewels ----------------------------------------------------------------------------------

static func _ring(b: Dictionary, q: Dictionary) -> void:
	R.K.finger_ring(b, 0.024, 0.005, q.metal)
	R.crescent(b, Vector3(0, 0.002, 0.03), I, 0.016, 0.44, 92.0, 0.005, q.metal, null, false, 10)
	R.stone(b, Vector3(0, 0.0035, 0.031), I, Vector3(0.015, 0.015, 0.01), q.gem if int(q.g) > 0 else q.moon, null, "oval", 9)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var at := Vector3(0, -0.014 if g < BLOOM else 0.0, 0.138 if g < BLOOM else 0.136)
	var chain := Tailor.curve([Vector3(-0.062, 0.088, 0.07), Vector3(-0.038, at.y + 0.044, 0.122), at + Vector3(0, 0.022, 0), Vector3(0.038, at.y + 0.044, 0.122), Vector3(0.062, 0.088, 0.07)], 3)
	var widths := []
	for i in chain.size():
		widths.append(0.0036)
	R.strap(b, chain, Vector3(0, 0.1, 1), widths, 0.003, q.metal, null, false)
	if g == NOVICE:
		R.crescent(b, at, I, 0.024, 0.46, 96.0, 0.007, q.metal, null, false, 11)
		R.stone(b, at + Vector3(0, 0.002, 0.002), I, Vector3(0.014, 0.014, 0.008), q.gem)
	else:
		_sign(b, at, I, 0.03, q)
		R.drop(b, at + Vector3(0, -0.028, 0), 0.03, q.moon, q.metal)
