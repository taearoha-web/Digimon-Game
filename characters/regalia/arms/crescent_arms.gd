extends RefCounted
## The twin crescents (TwinCrescents, in its held units: the hand at the origin on a grip
## along +Y, the blade's belly to +X, the horns sweeping back past the hand). Each is
## worked in section: a bright edge, a line of moonlight, the bevel, an engraved field
## between raised rims, the moon's phases set along it; and each echoes the robe it is worn
## with (lunar_regalia.gd): the novice's plain moon, enamel, brocade, white gold; the
## moonflower, the breaking tide, the harvest rabbit, the moth's eyed wing; the three moons,
## the night's double arc, the cloud's scrolls, the pearl of heaven, the goddess's flames;
## and the Dragon God's, whose jade dragon lies along the moon with its pearl in its claws.

const R := preload("res://characters/regalia/robe_kit.gd")
const Moon := preload("res://characters/regalia/lunar_regalia.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const FACE := Basis.IDENTITY
const HUB := Vector3(0.05, 0, 0)
## How far each horn reaches round from the belly, in radians.
const SPAN := 2.06
const DRAGON := 13
## The section of the blade, [how far in, how high], and how much fuller than that it is
## forged: seen edge-on, from before the hero, it is still a blade and not a line.
const SECTION: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(0.15, 0.0105), Vector2(0.33, 0.022), Vector2(0.39, 0.03), Vector2(0.41, 0.022), Vector2(0.76, 0.022), Vector2(0.78, 0.034), Vector2(0.9, 0.034), Vector2(1.0, 0.0)]
const SWELL := 0.85


## [param rank] is Regalia's; [param steel] and [param cloth] colour the plain tiers.
static func draw(b: Dictionary, rank: int, steel := Color("cdd5de"), cloth := Color("4a3a5a")) -> void:
	var F := GearFinish
	b["motif"] = "lunar"
	var d := DRAGON if rank == Regalia.DRAGON else Moon.design(rank)
	var q := Moon.dress({"cloth": cloth}, rank)
	var looks := {
		Moon.NOVICE: [steel, F.metal(steel.darkened(0.3).lerp(Color("5a48a8"), 0.5)), 0.35, 0.37, Color("a98cff")],
		Moon.ACOLYTE: [steel, q.band, 0.365, 0.42, Color("ff86c4")],
		Moon.PRIEST: [steel, q.band, 0.38, 0.45, Color("6ab4ff")],
		Moon.HIGH: [Color("eef0fa"), q.band, 0.395, 0.47, Color("a884ff")],
		Moon.BLOOM: [Color("eefaf0"), q.band, 0.4, 0.46, Color("5cf0cc")],
		Moon.TIDE: [Color("a4d8f8"), F.gem(Color("1c6cc8")), 0.4, 0.46, Color("4ae0ff")],
		Moon.HARVEST: [Color("ffe4b0"), q.band, 0.405, 0.46, Color("7ad0ff")],
		Moon.MOTH: [Color("4a3480"), q.second, 0.4, 0.52, Color("ff5cc8")],
		Moon.ORACLE: [Color("f4f0ff"), q.band, 0.405, 0.47, Color("b884ff")],
		Moon.NIGHT: [Color("c4d2f0"), q.band, 0.4, 0.46, Color("8aa4ff")],
		Moon.CLOUD: [Color("d4ecff"), q.main, 0.405, 0.47, Color("62b4ff")],
		Moon.FULL: [Color("fff8f0"), q.second, 0.41, 0.48, Color("b898ff")],
		Moon.GODDESS: [Color("d4f0ff"), q.main, 0.42, 0.42, Color("4ad4ff")],
		DRAGON: [Color("8ff0d0"), F.scale(Color("0c5a4a")), 0.4, 0.44, Color("3affc8")],
	}
	var row: Array = looks[d]
	q.merge({"d": d, "steel": F.metal(row[0]), "field": row[1], "r": row[2], "wide": row[3], "light": row[4]}, true)
	if d == DRAGON:
		q.merge({"metal": F.metal(Color("ecae34")), "gem": F.gem(Color("35e0b0")), "main": F.satin(Color("0c5444")), "second": F.satin(Color("b0283a")), "band": F.satin(Color("0a3f36")), "moon": F.pearl(Color("eafff6"))}, true)
	match d:
		Moon.NOVICE: _novice(b, q)
		Moon.ACOLYTE: _acolyte(b, q)
		Moon.PRIEST: _priest(b, q)
		Moon.HIGH: _high(b, q)
		Moon.BLOOM: _bloom(b, q)
		Moon.TIDE: _tide(b, q)
		Moon.HARVEST: _harvest(b, q)
		Moon.MOTH: _moth(b, q)
		Moon.ORACLE: _oracle(b, q)
		Moon.NIGHT: _night(b, q)
		Moon.CLOUD: _cloud(b, q)
		Moon.FULL: _full(b, q)
		Moon.GODDESS: _goddess(b, q)
		DRAGON: _dragon(b, q)


# --- The blade ----------------------------------------------------------------------------

## How deep the moon is at [param t] (-1 the lower horn, 0 the belly, 1 the upper horn).
static func _body(t: float) -> float:
	return pow(maxf(cos(t * PI * 0.5), 0.0), 0.66)


## A point of the blade: [param f] 0 its edge, 1 its inner rim.
static func _on(q: Dictionary, t: float, f := 0.56, z := 0.0) -> Vector3:
	var a := t * SPAN
	var r: float = q.r
	var out := 0.0
	if q.has("out"):
		out = (q.out as Callable).call(t)
	if z != 0.0 and f > 0.0 and f < 1.0:
		z += signf(z) * SWELL * _section(f) * _rise(t)
	return HUB + Vector3(cos(a), sin(a), 0) * lerpf(r + out, r - r * float(q.wide) * _body(t), f) + Vector3(0, 0, z)


## The blade's section: how far its face stands off the middle [param f] of the way in, and
## how that grows from the horns to the belly.
static func _section(f: float) -> float:
	for i in range(1, SECTION.size()):
		if f <= SECTION[i].x:
			return remap(f, SECTION[i - 1].x, SECTION[i].x, SECTION[i - 1].y, SECTION[i].y)
	return 0.0


static func _rise(t: float) -> float:
	return lerpf(0.4, 1.25, _body(t))


## Turned so that +y points out of the blade at [param t], facing side [param s].
static func _way(t: float, s := 1.0) -> Basis:
	var a := t * SPAN
	var y := Vector3(cos(a), sin(a), 0)
	return Basis(y.cross(Vector3(0, 0, s)), y, Vector3(0, 0, s))


## The blade itself on both faces. q.out: Callable(t) -> how far the edge stands out.
static func _blade(b: Dictionary, q: Dictionary, n := 24) -> void:
	var steel: Color = q.steel
	var bright := GearFinish.metal((steel as Color).lerp(Color.WHITE, 0.72))
	var rim: Color = q.metal
	for s: float in [1.0, -1.0]:
		var pts := []
		var cols := []
		var norms := []
		var vein := [[], []]
		for i in n + 1:
			var t := -1.0 + 2.0 * float(i) / n
			var way := _way(t).y
			var high := _rise(t)
			var tone: Color = Tailor.shade(q.field, absf(t)) if q.field is Array else q.field
			var line := []
			var tint := []
			var norm := []
			for v in [[0.0, 0.0, bright, 2.2], [0.15, 0.0105, bright, 1.1], [0.15, 0.0105, steel, 0.85], [0.33, 0.022, steel, 0.7], [0.33, 0.022, rim, 1.2], [0.39, 0.03, rim, -0.2], [0.41, 0.022, tone, -0.12], [0.76, 0.022, tone, 0.12], [0.78, 0.034, rim, 0.6], [0.9, 0.034, rim, -0.6], [1.0, 0.0, rim, -1.4]]:
				line.append(_on(q, t, v[0], s * float(v[1]) * high))
				tint.append(v[2])
				norm.append((Vector3(0, 0, s) + way * float(v[3])).normalized())
			pts.append(line)
			cols.append(tint)
			norms.append(norm)
			for e in 2:
				vein[e].append(_on(q, t, 0.13 + 0.05 * e, s * (0.0125 + 0.004 * e) * high))
		R.sew(b, pts, cols, norms)
		var light: Color = q.light
		var row := []
		for i in n + 1:
			row.append(light)
		R.weave(b, vein, [row, row], Vector3(0, 0, s), false, true)


## A line of leather, silk and metal: the grip, its caps, and the arms that carry the blade.
static func _grip(b: Dictionary, q: Dictionary, wrap: Color, cap: Color, reach := 0.46, bold := 1.0) -> void:
	var dark := wrap.darkened(0.22)
	var rows := []
	for k in 6:
		var y := 0.1 - 0.04 * k
		rows.append([y + 0.018, 0.026, wrap])
		rows.append([y, 0.033, wrap])
		rows.append([y - 0.018, 0.026, dark])
	R.lathe(b, Vector3.ZERO, FACE, rows, 7)
	for s: float in [-1.0, 1.0]:
		var end := Basis(Vector3(s, 0, 0), Vector3(0, s, 0), Vector3(0, 0, 1))
		R.lathe(b, Vector3(0, s * 0.125, 0), end, [[0.058 * bold, 0.004, cap], [0.036 * bold, 0.022 * bold, cap], [0.02, 0.026 * bold, cap], [0.01, 0.044 * bold, cap], [-0.008, 0.044 * bold, cap], [-0.016, 0.027, cap]], 9)
		# The arm: a strap that swings from the cap into the rim.
		var foot := _on(q, s * reach, 0.92)
		var line := Tailor.curve([Vector3(0.012, s * 0.128, 0), Vector3(0.012, s * 0.128, 0).lerp(foot, 0.5) + Vector3(-0.02, s * 0.04, 0), foot], 4)
		var widths := []
		for i in line.size():
			widths.append(lerpf(0.017, 0.024, absf(i / 4.0 - 1.0)) * bold)
		R.strap(b, line, Vector3(0, 0, 1), widths, 0.026, cap)


## The jewel of the belly on both faces: a stone, or the full moon, in its own setting.
static func _seal(b: Dictionary, q: Dictionary, size: float, stone: Color, shape := "oval", f := 0.56, n := 12) -> void:
	for s: float in [1.0, -1.0]:
		var turn := _way(0.0, s)
		R.stone(b, _on(q, 0.0, f, s * 0.026), turn, Vector3(size, size, size * 0.42), stone, q.metal, shape, n)


## The phases along the field, waning from the belly to both horns.
static func _phases(b: Dictionary, q: Dictionary, spots: Array, r: float) -> void:
	for s: float in [1.0, -1.0]:
		for k in spots.size():
			for e: float in [-1.0, 1.0]:
				var t: float = e * float(spots[k])
				var size := r * (1.0 - 0.13 * k)
				var turn := _way(t, s)
				if k == 0 and spots.size() > 2:
					R.stone(b, _on(q, t, 0.585, s * 0.026), turn, Vector3(size * 1.7, size * 1.7, size * 0.6), q.moon, null, "oval", 9)
				else:
					R.crescent(b, _on(q, t, 0.585, s * 0.027), turn * R.spun(e * s * 90.0), size, 0.95 if k <= 1 else 0.6, 36.0 if k <= 1 else 80.0, size * 0.3, q.moon if k <= 1 else q.metal, null, false, 7)


## Small crescents that guard the wrist above and below.
static func _guard(b: Dictionary, q: Dictionary, r: float, field: Variant = null) -> void:
	for s: float in [-1.0, 1.0]:
		R.crescent(b, Vector3(-0.03, s * (0.15 + r * 0.72), 0), FACE if s > 0.0 else R.spun(180.0), r, 0.42, 104.0, r * 0.22, q.metal, field, true, 12)


## Silk from the lower cap.
static func _silk(b: Dictionary, q: Dictionary, long: float, fields: Array, width := 0.05) -> void:
	for k in fields.size():
		var root := Vector3(-0.008, -0.165, 0.004 - 0.008 * k)
		var x := -0.07 - 0.075 * k
		var fall := long * (1.0 - 0.2 * k)
		R.sash(b, Tailor.curve([root, root + Vector3(x, -fall * 0.32, 0.018), root + Vector3(x * 0.65, -fall * 0.68, -0.012), root + Vector3(x * 1.7, -fall, 0.02)], 2), Vector3(1, 0, 0.3), width, fields[k], q.metal, 1.5)


static func _tassel(b: Dictionary, q: Dictionary, long: float, color: Color) -> void:
	R.tassel(b, Vector3(-0.004, -0.2, 0), long, color, q.metal)


# --- The ladder ----------------------------------------------------------------------------

## Lv.1-30: a plain steel moon, its field left dark, the grip bound in violet cloth.
static func _novice(b: Dictionary, q: Dictionary) -> void:
	_blade(b, q, 20)
	_grip(b, q, GearFinish.tag(q.second, GearFinish.CLOTH), q.metal, 0.46, 0.8)
	_seal(b, q, 0.042, q.gem, "oval", 0.58, 8)
	_silk(b, q, 0.17, [[q.second, q.pale]], 0.036)


## Lv.40-60: plum enamel between silver rims, three moons, a rose tassel.
static func _acolyte(b: Dictionary, q: Dictionary) -> void:
	_blade(b, q, 22)
	_grip(b, q, q.second, q.metal, 0.46, 0.9)
	_seal(b, q, 0.066, q.moon)
	_phases(b, q, [0.26, 0.45], 0.028)
	_tassel(b, q, 0.17, q.second)


## Lv.70-90: midnight brocade, five phases, a crescent over either side of the wrist.
static func _priest(b: Dictionary, q: Dictionary) -> void:
	_blade(b, q)
	_grip(b, q, q.main, q.metal)
	_seal(b, q, 0.076, q.gem)
	_phases(b, q, [0.21, 0.37, 0.52], 0.03)
	_guard(b, q, 0.068)
	_spurs(b, q, [0.5], 0.1, 0.05, [q.metal, q.metal])
	_tassel(b, q, 0.2, q.second)


## Flames that stand off the edge towards the horns.
static func _spurs(b: Dictionary, q: Dictionary, spots: Array, long: float, wide: float, field: Array, shape := "flame", lean := 48.0) -> void:
	for t: float in spots:
		for e: float in ([-1.0, 1.0] if t != 0.0 else [1.0]):
			for s: float in [1.0, -1.0]:
				R.leaf(b, _on(q, t * e, 0.1, s * 0.004), _way(t * e, s) * R.spun(-e * s * (lean if t != 0.0 else 0.0)), long, wide, shape, q.metal, field, 0.0, 0.14, 0.0, 0.0, 3, 0.24)


## Lv.100: silver-white between rims of gold, violet brocade, silk.
static func _high(b: Dictionary, q: Dictionary) -> void:
	_blade(b, q)
	_grip(b, q, q.pale, q.metal)
	_seal(b, q, 0.092, q.moon)
	for s: float in [1.0, -1.0]:
		R.stone(b, _on(q, 0.0, 0.56, s * 0.058), _way(0.0, s), Vector3(0.036, 0.036, 0.018), q.gem, null, "oval", 8)
	_phases(b, q, [0.23, 0.38, 0.52], 0.032)
	_guard(b, q, 0.08, q.band)
	_spurs(b, q, [0.44, 0.6], 0.12, 0.055, [q.metal, q.metal])
	_silk(b, q, 0.28, [[q.pale, q.second, q.main]], 0.055)


## ★50: the moonflower climbs the moon: a lily at the belly, buds and leaves to the horns.
static func _bloom(b: Dictionary, q: Dictionary) -> void:
	var green := [GearFinish.satin(Color("1f7a4c")), GearFinish.satin(Color("9ad87a"))]
	_blade(b, q)
	_grip(b, q, GearFinish.satin(Color("1f6a4c")), q.metal)
	for s: float in [1.0, -1.0]:
		for k in 4:
			var t := [-0.17, 0.17, -0.3, 0.3][k] as float
			R.leaf(b, _on(q, t * 0.5, 0.7, s * 0.03), _way(t * 0.5, s) * R.spun(-s * signf(t) * (118.0 if k < 2 else 62.0)), 0.15, 0.07, "leaf", q.metal, green, 0.0, 0.16, 0.0, 0.0, 3, 0.16)
		Moon._lily(b, _on(q, 0.0, 0.62, s * 0.036), _way(0.0, s), 0.108, q)
		for e: float in [-1.0, 1.0]:
			Moon._lily(b, _on(q, e * 0.43, 0.7, s * 0.03), _way(e * 0.43, s) * R.spun(e * 20.0), 0.062, q, 5)
	for e: float in [-1.0, 1.0]:
		for k in 3:
			var t := e * (0.52 + 0.13 * k)
			for s: float in [1.0, -1.0]:
				R.leaf(b, _on(q, t, 0.9, s * 0.004), _way(t, s) * R.spun(180.0 + e * s * 46.0), 0.115 - 0.018 * k, 0.052, "leaf", q.metal, green, 0.0, 0.16, 0.0, 0.0, 3, 0.16)
	_silk(b, q, 0.28, [[q.pale, q.pale, q.second]], 0.052)


## ★100: the tide the moon draws: its edge is a run of breaking waves.
static func _tide(b: Dictionary, q: Dictionary) -> void:
	var foam := GearFinish.pearl(Color.WHITE)
	q.out = func(t: float) -> float:
		var u := fposmod(absf(t) * 3.4 + 0.72, 1.0)
		var high := pow(sin(u / 0.72 * PI * 0.5), 1.6) if u < 0.72 else pow(cos((u - 0.72) / 0.28 * PI * 0.5), 0.8)
		return 0.07 * high * (1.0 - 0.4 * absf(t)) * minf(1.0, (1.0 - absf(t)) * 6.0)
	_blade(b, q, 50)
	_grip(b, q, q.main, q.trim)
	for s: float in [1.0, -1.0]:
		for e: float in [-1.0, 1.0]:
			R.scroll(b, _on(q, e * 0.24, 0.6, s * 0.026), _way(e * 0.24, s), 0.056, 1.35, 0.013, 0.014, foam, null, 190.0, -e * s, false, 12)
			R.stone(b, _on(q, e * 0.5, 0.6, s * 0.024), _way(e * 0.5, s), Vector3(0.036, 0.036, 0.022), q.moon, null, "oval", 8)
			R.stone(b, _on(q, e * 0.6, 0.6, s * 0.022), _way(e * 0.6, s), Vector3(0.026, 0.026, 0.016), q.moon, null, "oval", 7)
	_seal(b, q, 0.084, q.gem, "drop")
	for e: float in [-1.0, 1.0]:
		var at := Vector3(-0.045, e * 0.225, 0)
		R.scroll(b, at, FACE, 0.08, 1.3, 0.021, 0.022, q.trim, q.main, 90.0 if e > 0.0 else 90.0, e, true, 14)
	_silk(b, q, 0.28, [[q.main, q.second, q.pale]], 0.055)


## ★150: the harvest moon and its rabbit; ripe ears of grain bend to the horns.
static func _harvest(b: Dictionary, q: Dictionary) -> void:
	var amber := GearFinish.pearl(Color("ffe2a0"))
	var white := GearFinish.satin(Color("fffaf0"))
	_blade(b, q)
	_grip(b, q, q.main, q.metal)
	for s: float in [1.0, -1.0]:
		var turn := _way(0.0, s) * R.spun(-s * 90.0)
		var at := _on(q, 0.0, 0.62, s * 0.026)
		R.stone(b, at, turn, Vector3(0.18, 0.18, 0.034), amber, q.metal, "oval", 16)
		Moon._rabbit_one(b, at + turn.z * 0.032 - turn.y * 0.008, turn, 0.078, white)
		for e: float in [-1.0, 1.0]:
			# An ear of grain: a stem of seeds in pairs.
			for k in 4:
				var t := e * (0.32 + 0.085 * k)
				for w: float in [-1.0, 1.0]:
					R.stone(b, _on(q, t, 0.585 + w * 0.09, s * 0.024), _way(t, s) * R.spun(-e * s * (90.0 - w * 24.0)), Vector3(0.024, 0.052, 0.022) * (1.0 - 0.1 * k), q.trim, null, "leaf", 6)
	_spurs(b, q, [0.52, 0.66], 0.15, 0.046, [q.metal, q.trim], "leaf", 60.0)
	_guard(b, q, 0.074)
	R.ball(b, Vector3(-0.004, -0.215, 0), 0.04, [white, white, Color("f0d6ae")], 9, 6)
	_silk(b, q, 0.27, [[q.second, q.main, q.second]], 0.05)


## ★200: a moth's wing: scalloped, eyed with moons, its horns two feelers.
static func _moth(b: Dictionary, q: Dictionary) -> void:
	q.out = func(t: float) -> float: return 0.07 * absf(sin(t * PI * 2.5 + PI * 0.5)) * (1.0 - t * t)
	q.field = [q.gem2, q.second, q.main, q.band]
	_blade(b, q, 34)
	_grip(b, q, q.main, q.metal)
	for s: float in [1.0, -1.0]:
		for k in 3:
			var t := [0.0, -0.36, 0.36][k] as float
			var size := 0.1 if k == 0 else 0.078
			var turn := _way(t, s)
			R.stone(b, _on(q, t, 0.58, s * 0.024), turn, Vector3(size, size * 1.15, size * 0.24), GearFinish.pearl(Color("f0dcff")), q.metal, "oval", 12)
			R.stone(b, _on(q, t, 0.58, s * (0.024 + size * 0.19)), turn, Vector3(size * 0.52, size * 0.6, size * 0.2), q.gem, null, "oval", 9)
		for t: float in [-0.56, -0.18, 0.18, 0.56]:
			R.petal(b, _on(q, t, 0.42, s * 0.024), _way(t, s), 0.085, 0.014, "leaf", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.0, 2)
	for e: float in [-1.0, 1.0]:
		R.scroll(b, _on(q, e * 0.93, 0.5) + Vector3(-0.035, e * 0.022, 0), FACE, 0.055, 1.25, 0.011, 0.014, q.metal, null, 60.0, -e, true, 12)
		for k in 2:
			for s: float in [1.0, -1.0]:
				R.leaf(b, Vector3(-0.004, e * 0.16, s * 0.004), R.turned(0.0 if s > 0.0 else 180.0) * R.spun(s * (-58.0 - 34.0 * k if e > 0.0 else -122.0 + 34.0 * k)), 0.17 - 0.03 * k, 0.075, "leaf", q.metal, [q.main, q.second, q.gem2], 0.0, 0.14, 0.0, 0.0, 4, 0.16)
	_silk(b, q, 0.29, [[q.deep, q.main, q.second]], 0.055)


## เทพ: three moons on white and rose gold.
static func _oracle(b: Dictionary, q: Dictionary) -> void:
	_blade(b, q)
	_grip(b, q, q.main, q.metal)
	_seal(b, q, 0.104, q.moon, "oval", 0.6, 14)
	for s: float in [1.0, -1.0]:
		for e: float in [-1.0, 1.0]:
			R.crescent(b, _on(q, e * 0.3, 0.58, s * 0.026), _way(e * 0.3, s) * R.spun(e * s * 90.0), 0.052, 0.5, 90.0, 0.013, q.metal, null, false, 12)
			R.stone(b, _on(q, e * 0.52, 0.58, s * 0.024), _way(e * 0.52, s), Vector3(0.034, 0.05, 0.02), q.gem, q.metal, "leaf", 8)
	_guard(b, q, 0.08, q.moon)
	_silk(b, q, 0.3, [[q.main, q.second], [q.second, q.pale]], 0.052)


## ★250, Moonlit Night: a second arc of silver stands off the first, stars between them.
static func _night(b: Dictionary, q: Dictionary) -> void:
	_blade(b, q)
	_grip(b, q, q.main, q.metal)
	R.crescent(b, HUB + Vector3(0.028, 0, 0), R.spun(-90.0), 0.485, 0.13, 170.0, 0.02, q.metal, null, true, 22)
	for k in 5:
		var t := (k - 2) * 0.2
		Weaver.star(b, _on(q, t, 0.0) + _way(t).y * 0.032, _way(t), 0.056 if k == 2 else 0.042, 8, q.trim, false, 0.36, 0.4, 1.4)
	_seal(b, q, 0.09, q.moon)
	for s: float in [1.0, -1.0]:
		R.crescent(b, _on(q, 0.0, 0.56, s * 0.05), _way(0.0, s) * R.spun(s * 90.0), 0.042, 0.62, 70.0, 0.011, q.metal, null, false, 11)
	_phases(b, q, [0.23, 0.38, 0.52], 0.034)
	_guard(b, q, 0.085, q.band)
	_silk(b, q, 0.31, [[q.main, q.second, q.pale], [q.pale, q.second]], 0.055)


## ★350, Cloud Moon: the moon rests in the curls of a cloud.
static func _cloud(b: Dictionary, q: Dictionary) -> void:
	var foam := GearFinish.pearl(Color.WHITE)
	_blade(b, q)
	_grip(b, q, q.second, q.metal)
	R.ball(b, _on(q, 0.0, 0.66), 0.078, [q.moon], 14, 9)
	for e: float in [-1.0, 1.0]:
		for k in 3:
			var t: float = e * float([0.2, 0.38, 0.55][k])
			var r := [0.084, 0.07, 0.052][k] as float
			for s: float in [1.0, -1.0]:
				R.scroll(b, _on(q, t, [0.6, 0.66, 0.72][k], s * 0.026), _way(t, s), r, 1.35, r * 0.27, 0.02, foam, null, 180.0, -e * s, false, 12)
		R.scroll(b, Vector3(-0.04, e * 0.215, 0), FACE, 0.07, 1.35, 0.018, 0.024, foam, null, 90.0, e, true, 13)
		R.scroll(b, _on(q, e * 0.13, -0.05), _way(e * 0.13), 0.064, 1.2, 0.018, 0.022, foam, null, 180.0, -e, true, 11)
		for s: float in [1.0, -1.0]:
			R.stone(b, _on(q, e * 0.64, 0.58, s * 0.02), _way(e * 0.64, s), Vector3(0.026, 0.044, 0.018), q.gem, q.metal, "leaf", 7)
	# A scarf that flies in a loop behind the hand.
	_silk(b, q, 0.33, [[q.pale, q.main, q.second], [q.second, q.pale]], 0.056)


## ★500: the full moon of pearl set in the new, jade leaves, small moons along its edge.
static func _full(b: Dictionary, q: Dictionary) -> void:
	_blade(b, q)
	_grip(b, q, q.main, q.metal)
	for s: float in [1.0, -1.0]:
		var turn := _way(0.0, s)
		var at := _on(q, 0.0, 0.72, s * 0.024)
		R.stone(b, at, turn, Vector3(0.21, 0.21, 0.05), q.moon, null, "oval", 18)
		R.ring(b, at + turn.z * 0.004, turn, 0.112, 0.012, 0.026, q.metal, null, false, 20)
		R.stone(b, at + turn.z * 0.046, turn, Vector3(0.05, 0.07, 0.026), q.gem, q.metal, "drop", 10)
		for e: float in [-1.0, 1.0]:
			for k in 2:
				R.leaf(b, _on(q, e * (0.3 + 0.13 * k), 0.58, s * 0.026), _way(e * (0.3 + 0.13 * k), s) * R.spun(-e * s * 90.0), 0.1 - 0.02 * k, 0.05, "leaf", q.metal, [q.gem, q.gem], 0.0, 0.14, 0.0, 0.004, 3, 0.2)
			R.stone(b, _on(q, e * 0.6, 0.58, s * 0.022), _way(e * 0.6, s), Vector3(0.032, 0.032, 0.02), q.moon, q.metal, "oval", 8)
	for k in 5:
		var t := (k - 2) * 0.2
		var turn := _way(t)
		if k % 2 == 0:
			R.crescent(b, _on(q, t, 0.0) + turn.y * 0.04, turn, 0.046, 0.44, 96.0, 0.014, q.metal, null, true, 10)
			R.ball(b, _on(q, t, 0.0) + turn.y * 0.044, 0.019, [q.moon], 8, 5)
		else:
			for s: float in [1.0, -1.0]:
				R.leaf(b, _on(q, t, 0.08, s * 0.003), _way(t, s), 0.09, 0.052, "leaf", q.metal, [q.moon, q.moon], 0.0, 0.16, 0.0, 0.0, 3, 0.22)
	_guard(b, q, 0.086, q.moon)
	for e: float in [-1.0, 1.0]:
		R.beads(b, Vector3(-0.02, e * 0.18, 0), _on(q, e * 0.8, 0.6), 0.02, 7, 0.0115, [q.moon])
	_silk(b, q, 0.33, [[q.pale, q.second, q.pale], [q.second, q.pale]], 0.055)


## Chatur, the Moon Goddess: moon within moon, wreathed in golden flame.
static func _goddess(b: Dictionary, q: Dictionary) -> void:
	_blade(b, q)
	_grip(b, q, q.band, q.metal, 0.4)
	# The lesser moon within, its horns turned the same way.
	R.crescent(b, HUB + Vector3(0.012, 0, 0), R.spun(-90.0), 0.262, 0.17, 150.0, 0.026, q.metal, q.pale, true, 18)
	# Flames that lengthen and lean back from the belly to the horns.
	for k in 4:
		for e: float in [-1.0, 1.0]:
			for s: float in [1.0, -1.0]:
				var t := e * (0.17 + 0.155 * k)
				R.leaf(b, _on(q, t, 0.12, s * 0.004), _way(t, s) * R.spun(-e * s * (30.0 + 9.0 * k)), 0.115 + 0.024 * k, 0.074, "flame", q.metal, [q.main, q.second] if k % 2 == 0 else [q.metal, q.metal], 0.0, 0.14, e * s * 0.02, 0.0, 4, 0.22)
	for s: float in [1.0, -1.0]:
		var turn := _way(0.0, s)
		var at := _on(q, 0.0, 0.58, s * 0.026)
		for e: float in [-1.0, 1.0]:
			for k in 3:
				var t := e * (0.17 + 0.145 * k)
				R.leaf(b, _on(q, t, 0.6, s * 0.024), _way(t, s) * R.spun(-e * s * 84.0), 0.12 - 0.018 * k, 0.062, "flame", q.metal, [q.metal, q.metal], 0.0, 0.16, e * s * 0.016, 0.0, 3, 0.24)
		R.crescent(b, at, turn * R.spun(180.0), 0.084, 0.36, 90.0, 0.016, q.metal, q.moon, false, 14)
		R.stone(b, at, turn, Vector3(0.09, 0.09, 0.05), q.gem, q.metal, "oval", 12)
	for e: float in [-1.0, 1.0]:
		var tip := _on(q, e * 0.97, 0.5)
		for s: float in [1.0, -1.0]:
			R.leaf(b, tip + Vector3(0.03, e * -0.01, s * 0.004), R.turned(0.0 if s > 0.0 else 180.0) * R.spun(s * (-72.0 if e > 0.0 else -108.0)), 0.15, 0.07, "flame", q.metal, [q.second, q.gem], 0.0, 0.16, s * e * -0.03, 0.0, 4, 0.22)
	_guard(b, q, 0.088, q.main)
	_silk(b, q, 0.33, [[q.pale, q.second, q.main], [q.main, q.second]], 0.056)


## ★300, the Dragon God's: a jade dragon lies along the inside of the moon, its tail round
## the lower horn, its claws on the pearl of the belly, and rears its head over the edge.
static func _dragon(b: Dictionary, q: Dictionary) -> void:
	var d := {"hide": GearFinish.scale(Color("16946c")), "belly": GearFinish.metal(Color("f0c860")), "fin": GearFinish.feather(Color("2fd0a0")), "horn": q.metal, "gem": GearFinish.gem(Color("ff4ec4"))}
	_blade(b, q)
	_grip(b, q, q.second, q.metal, 0.4)
	var path := []
	var outs := []
	var radii := []
	for i in 23:
		var u := i / 22.0
		var t := lerpf(-0.98, 0.42, u)
		var weave := sin(u * PI * 4.0)
		var clear := exp(-pow((t + 0.02) / 0.2, 2.0))
		path.append(_on(q, t, lerpf(0.8 - 0.34 * absf(weave) * u, 1.1, clear), 0.07 * weave * sin(PI * clampf(u * 1.05, 0.0, 1.0)) * (1.0 - 0.8 * clear)))
		outs.append(_way(t).y * (-0.35 if absf(weave) < 0.5 else 0.3) + Vector3(0, 0, signf(weave) * absf(weave)))
		radii.append(lerpf(0.01, 0.054, pow(u, 0.7)))
	# It climbs over the edge and rears, looking where the blade will go.
	var neck := Tailor.curve([path[-1], Vector3(0.2, 0.36, 0.05), Vector3(0.235, 0.455, 0.02), Vector3(0.33, 0.475, 0.0)], 2).slice(1)
	for i in neck.size():
		path.append(neck[i])
		outs.append([Vector3(-0.6, -0.4, 0.8), Vector3(-0.9, -0.1, 0.6), Vector3(-1, 0.1, 0.2), Vector3(-0.8, 0.6, 0), Vector3(-0.5, 0.9, 0), Vector3(-0.1, 1, 0)][i])
		radii.append(lerpf(0.053, 0.043, i / 5.0))
	R.wyrm(b, path, outs, radii, d, 2)
	R.wyrm_head(b, Vector3(0.365, 0.478, 0), Basis(Vector3(0, 0, -1), Vector3(0.16, 1, 0).normalized(), Vector3(1, -0.16, 0).normalized()), 0.142, d)
	# The pearl, gripped from both faces.
	var pearl := _on(q, -0.02, 0.46)
	R.ball(b, pearl, 0.08, [q.moon, q.moon, q.gem], 12, 8, FACE)
	for s: float in [1.0, -1.0]:
		R.talons(b, pearl + Vector3(-0.105, 0, s * 0.05), pearl + Vector3(0, 0, s * 0.01), 0.084, d, 3, 0.9)
		for e: float in [-1.0, 1.0]:
			R.leaf(b, _on(q, e * 0.2, 0.5, s * 0.024), _way(e * 0.2, s) * R.spun(-e * s * 86.0), 0.13, 0.066, "flame", q.metal, [q.gem, q.gem], 0.0, 0.16, 0.0, 0.0, 3, 0.24)
	for t: float in [-0.46, -0.3, 0.56, 0.7]:
		for s: float in [1.0, -1.0]:
			R.leaf(b, _on(q, t, 0.1, s * 0.004), _way(t, s) * R.spun(-signf(t) * s * 48.0), 0.12, 0.056, "flame", q.metal, [q.metal, q.metal], 0.0, 0.14, 0.0, 0.0, 3, 0.24)
	_tassel(b, q, 0.22, q.second)
