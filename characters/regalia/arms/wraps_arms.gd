extends RefCounted
## The Muay Thai fighter's fists. Hemp rope bound on the hand (khat chueak) with an iron bar
## over the knuckles, the palace guard's golden gauntlet; then lotus and emerald, a swan's
## wing of silver, a naga whose head is the fist, the king's gauntlet under its own crown;
## the courtier's bells and ivory, black iron on fire, the jade naga over its pearl, cloud
## and crystal claws, the thep's pearl lotus, and the flame tiger's own head. Drawn by
## HandWraps in its grip space (a right fist: knuckles to +X, back of the hand to +Z), a
## little bigger each tier round HandWraps.HAND_CENTRE so the fists read from afar.
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const DRESS := preload("res://characters/regalia/muaythai_regalia.gd")

## The fist's own frame: x across the knuckles, y out of them, z the back of the hand.
const FIST := Basis(Vector3.DOWN, Vector3.RIGHT, Vector3.BACK)
## The knuckle bar's height over the hand's middle, towards the back of the hand.
const BAR := -0.014


## How much bigger than the bare hand the gauntlet is at stage [param s].
static func grow(s: int) -> float:
	return 1.2 + 0.034 * s


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls := "muaythai") -> void:
	b["motif"] = "muaythai"
	var q: Dictionary = DRESS.dress(p, rank)
	var s: int = q.s
	q["g"] = grow(s)
	match rank:
		0: _lotus(b, q)
		1: _swan(b, q)
		2: _naga(b, q, GearFinish.scale(Color("1f8a78")), q.silk)
		3: _king(b, q)
		8: _bells(b, q)
		4: _fire(b, q)
		9: _jade(b, q)
		5: _storm(b, q)
		6: _heaven(b, q)
		7: _tiger(b, q)
		_: _plain(b, q)


static func _at(q: Dictionary, x: float, y: float, z: float) -> Vector3:
	return HandWraps.HAND_CENTRE + FIST * Vector3(x, y, z) * float(q.g)


## The gloved hand from the wrist to the knuckles.
static func _glove(b: Dictionary, q: Dictionary, c: Color) -> void:
	var g: float = q.g
	H.shell(b, _at(q, 0, 0, 0), FIST, [Vector4(0.056, 0.05, 0.03, 0) * g, Vector4(0.044, 0.084, 0.054, 0) * g, Vector4(0.014, 0.096, 0.067, 0) * g, Vector4(-0.022, 0.094, 0.067, 0) * g, Vector4(-0.062, 0.072, 0.062, 0) * g, Vector4(-0.1, 0.067, 0.063, 0) * g], [c, c.lightened(0.08), c, c, c.darkened(0.15), c.darkened(0.25)], -180, 180, 14)


## Rope wound over the hand, [param n] turns, crossed on its back.
static func _cord(b: Dictionary, q: Dictionary, n: int, c: Color, thick := 0.0095) -> void:
	var g: float = q.g
	for k in n:
		var y := lerpf(0.03, -0.066, float(k) / maxi(n - 1, 1))
		var r := Vector2(lerpf(0.097, 0.074, clampf(-y / 0.066, 0.0, 1.0)), 0.067) * g
		var tilt := FIST * Basis(Vector3.BACK, 0.16 * (1.0 if k % 2 == 0 else -1.0))
		var line := []
		for j in 15:
			var a := TAU * j / 14.0
			line.append(_at(q, 0, y, 0) + tilt * Vector3(sin(a) * r.x, 0, cos(a) * r.y))
		K.tube(b, line, [thick * g], [c, c.darkened(0.1), c], 5, {"ring": -0.12})


## The knuckle guard: one rolled bar, a boss on every knuckle.
static func _bar(b: Dictionary, q: Dictionary, c: Color, thick := 0.026) -> void:
	var g: float = q.g
	var line := []
	for x: float in [-0.108, -0.096, -0.05, 0.0, 0.05, 0.096, 0.108]:
		line.append(_at(q, x, 0.052 - 1.1 * x * x, BAR))
	K.tube(b, line, [0.002 * g, thick * g, thick * g, thick * g, thick * g, thick * g, 0.002 * g], [c, c.lightened(0.12), c], 8, {"hint": FIST * Vector3.BACK})


static func _knuckle(k: int) -> float:
	return (k - 1.5) * 0.05


## Studs, cut stones or claws on the four knuckles.
static func _studs(b: Dictionary, q: Dictionary, tall: float, wide: float, sides := 6) -> void:
	var g: float = q.g
	for k in 4:
		var x := _knuckle(k)
		K.lathe(b, _at(q, x, 0.052 - 1.1 * x * x + 0.012, BAR), FIST, [[tall * g, 0.0, q.edge], [tall * 0.45 * g, wide * 0.72 * g, q.metal], [0.012 * g, wide * g, q.metal], [0.004 * g, wide * 1.12 * g, q.edge], [-0.006 * g, wide * g, q.metal]], sides)


static func _gems(b: Dictionary, q: Dictionary, r := 0.021) -> void:
	for k in 4:
		var x := _knuckle(k)
		K.stone(b, _at(q, x, 0.052 - 1.1 * x * x + 0.016, BAR), FIST * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(r, r * 1.1, r * 1.0) * float(q.g), q.gem, q.metal, "oval")


## Four claws from the knuckles, [param curl] towards the palm (-) or the back of the hand (+).
static func _claws(b: Dictionary, q: Dictionary, long: float, thick: float, curl: float, ramp: Array, sides := 6) -> void:
	var g: float = q.g
	for k in 4:
		var x := _knuckle(k)
		var l := long * (1.0 if absf(x) < 0.03 else 0.84)
		var root := _at(q, x, 0.052 - 1.1 * x * x + 0.004, BAR)
		var path := T.curve([root, root + FIST * Vector3(x * 0.16, l * 0.42, -curl * l * 0.12) * g, root + FIST * Vector3(x * 0.34, l * 0.8, curl * l * 0.1) * g, root + FIST * Vector3(x * 0.42, l, curl * l * 0.36) * g], 2)
		K.tube(b, path, K.taper(path.size(), thick * g, 0.62), ramp, sides, {"hint": FIST * Vector3.BACK})


## Flames of gold and silk standing on the knuckles like a crown's front, facing up.
static func _crest(b: Dictionary, q: Dictionary, long: float, ramp: Array) -> void:
	var g: float = q.g
	for k in 4:
		var x := _knuckle(k)
		var l := long * (1.0 if absf(x) < 0.03 else 0.78) * g
		K.blade(b, _at(q, x, 0.05 - 1.1 * x * x, BAR + 0.008), FIST * Vector3(x * 1.4, 1, 0.3), FIST * Vector3(0, -0.3, 1), l, 0.056 * g, ramp, q.metal, {"shape": "flame", "rows": 5, "bend": FIST * Vector3(x * 0.6, 0, 0.42), "ridge": 0.24, "edge": 0.0055 * g})


## The cuff: a flared band with rolled rims and a field of [param field], from the wrist back.
static func _cuff(b: Dictionary, q: Dictionary, field: Color, long := 0.07, flare := 0.03) -> void:
	var g: float = q.g
	var y := -0.078
	var r := Vector2(0.076, 0.071)
	var at := func(u: float, up: float) -> Vector4: return Vector4(y - long * u, r.x + flare * u * u + up, r.y + flare * u * u + up, 0) * g
	# (Its mouth is closed by a disc of silk ringed in gold: it shows from behind and in the
	# clips that bend the wrist.)
	H.shell(b, _at(q, 0, 0, 0), FIST, [at.call(0.0, -0.008), at.call(0.03, 0.008), at.call(0.16, 0.002), at.call(0.16, 0.001), at.call(0.78, 0.001), at.call(0.78, 0.002), at.call(0.93, 0.01), at.call(1.0, 0.0), at.call(0.93, -0.02), at.call(0.93, -0.021), at.call(0.96, -0.036), at.call(0.96, -0.037), at.call(1.02, -0.045), at.call(0.96, -0.054), at.call(0.96, -0.055), Vector4(y - long * 1.04, 0.001, 0.001, 0) * g],
		[q.metal, q.edge, q.metal, field, field.darkened(0.08), q.metal, q.edge, q.metal, q.metal, q.silk, q.silk, q.metal, q.edge, q.metal, q.second, q.second], -180, 180, 13)


## The plate over the back of the hand: rim, field, a stone in its middle.
static func _plate(b: Dictionary, q: Dictionary, field: Color, gem: float, shape := "") -> void:
	var g: float = q.g
	var half := [Vector2(0, 0.05), Vector2(0.05, 0.046), Vector2(0.076, 0.018), Vector2(0.062, -0.028), Vector2(0, -0.082)]
	if shape == "petal":
		half = [Vector2(0, 0.056), Vector2(0.044, 0.038), Vector2(0.07, 0.0), Vector2(0.05, -0.044), Vector2(0, -0.09)]
	var line := H.outline(half, 2)
	for k in line.size():
		line[k] = (line[k] as Vector2) * g
	H.board(b, _at(q, 0, 0, 0.056), FIST, line, [[1.0, 0.0, (q.metal as Color).darkened(0.2)], [0.98, 0.014 * g, q.metal], [0.88, 0.02 * g, q.edge], [0.78, 0.018 * g, q.metal], [0.78, 0.014 * g, field], [0.0, 0.026 * g, field.lightened(0.08)]], Vector2(0, -0.012) * g)
	if gem > 0.0:
		K.stone(b, _at(q, 0, -0.01, 0.056) + FIST * Vector3(0, 0, 0.027 * g), FIST, Vector3(gem, gem * 1.25, gem * 0.8) * g, q.gem, q.metal, "drop")


## Flames swept back from the wrist over the forearm, [param n] a side.
static func _mane(b: Dictionary, q: Dictionary, n: int, long: float, wide: float, ramp: Array, rim: Variant, shape := "flame", from := 26.0, to := 118.0, lift := 0.0) -> void:
	var g: float = q.g
	for x: float in [-1.0, 1.0]:
		for k in n:
			var u := float(k) / maxi(n - 1, 1)
			var a := deg_to_rad(lerpf(from, to, u))
			var out := FIST * Vector3(x * sin(a), 0, cos(a))
			K.blade(b, _at(q, x * sin(a) * (0.072 + lift), -0.07 + lift, cos(a) * (0.066 + lift)), FIST * Vector3(0, -1, 0) + out * (0.62 + lift * 9.0), out + FIST * Vector3(0, 0.55, 0), long * (1.0 - 0.16 * u) * g, wide * g, ramp, rim, {"shape": shape, "rows": 5, "bend": out * 0.12, "ridge": 0.14, "edge": 0.005 * g})


# --- The plain ranks -------------------------------------------------------------------------

static func _plain(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var g: float = q.g
	if s < 3:
		# Hemp on the bare hand, its end flying; a leather bar, then iron.
		var hemp: Color = q.second
		_glove(b, q, hemp.darkened(0.22))
		_cord(b, q, 5, hemp, 0.0105)
		A.ball(b, _at(q, 0.0, -0.066, 0.076), FIST, Vector3.ONE * 0.017 * g, [hemp], false, 6, 4)
		for x: float in [-1.0, 1.0]:
			K.sash(b, [_at(q, 0, -0.066, 0.078), _at(q, x * 0.03, -0.1, 0.1), _at(q, x * 0.045, -0.15, 0.098)], 0.016 * g, 0.026 * g, [hemp, q.silk], hemp.darkened(0.25), FIST * Vector3(0, 0, 1), 0.003 * g)
		if s >= 1:
			_bar(b, q, (q.silk as Color).darkened(0.3) if s == 1 else q.metal, 0.021)
		if s >= 1:
			_studs(b, q, 0.014 + 0.01 * (s - 1), 0.018)
		return
	_glove(b, q, q.silk)
	if s < 6:
		_cord(b, q, 3, q.second, 0.0085)
		_cuff(b, q, q.second, 0.05, 0.014)
		_bar(b, q, q.metal, 0.023)
		_studs(b, q, 0.034 + 0.006 * (s - 3), 0.021)
		_plate(b, q, q.silk, 0.02 if s >= 4 else 0.0)
		return
	_cuff(b, q, q.second, 0.065, 0.026)
	_bar(b, q, q.metal, 0.025)
	_plate(b, q, q.silk, 0.022)
	_mane(b, q, 2 if s < 9 else 3, 0.1 + 0.01 * (s - 6), 0.066, [q.silk, q.silk2], q.metal)
	if s < 9:
		_studs(b, q, 0.05 + 0.006 * (s - 6), 0.023, 5)
	else:
		_crest(b, q, 0.12, [q.second, q.second])


# --- The star houses --------------------------------------------------------------------------

## ★50: an emerald on every knuckle, a lotus opening at the wrist.
static func _lotus(b: Dictionary, q: Dictionary) -> void:
	_glove(b, q, q.silk)
	_cuff(b, q, q.second, 0.06, 0.022)
	_mane(b, q, 4, 0.13, 0.084, [q.silk, q.silk2], q.metal, "petal", 12.0, 150.0)
	_mane(b, q, 3, 0.085, 0.074, [q.second, q.second], q.metal, "petal", 30.0, 130.0)
	_bar(b, q, q.metal, 0.029)
	_gems(b, q, 0.022)
	_plate(b, q, q.silk, 0.028, "petal")


## ★100: a swan's wing folded along the forearm, four silver blades.
static func _swan(b: Dictionary, q: Dictionary) -> void:
	var g: float = q.g
	_glove(b, q, q.silk)
	_cuff(b, q, q.silk, 0.05, 0.016)
	for x: float in [-1.0, 1.0]:
		for k in 4:
			var u := k / 3.0
			K.blade(b, _at(q, x * (0.018 + 0.05 * u), -0.03 - 0.012 * k, 0.074 - 0.014 * u), FIST * Vector3(x * (0.2 + 0.62 * u), -1, 0.34 - 0.2 * u), FIST * Vector3(x * 0.4 * u, 0.3, 1), (0.21 - 0.03 * k) * g, 0.07 * g, [q.bloom, q.second, q.second], q.metal, {"rows": 5, "bend": FIST * Vector3(x * 0.06, 0, 0.16), "ridge": 0.14, "edge": 0.005 * g})
	_bar(b, q, q.metal, 0.026)
	_claws(b, q, 0.11, 0.021, 0.35, [q.metal, q.metal, q.edge], 5)
	_plate(b, q, q.silk, 0.03, "petal")


## ★150: the naga's head is the fist, its body wound about the wrist.
static func _naga(b: Dictionary, q: Dictionary, hide: Color, crest: Color) -> void:
	var g: float = q.g
	_glove(b, q, q.silk)
	var path := []
	for k in 17:
		var u := k / 16.0
		var a := TAU * (1.5 * u) + PI
		path.append(_at(q, sin(a) * lerpf(0.086, 0.094, u), lerpf(-0.128, -0.02, u), cos(a) * lerpf(0.082, 0.08, u)))
	path.append_array([_at(q, 0.02, 0.0, 0.1), _at(q, 0.0, 0.03, 0.094)])
	var radii := []
	for k in path.size():
		radii.append(lerpf(0.008, 0.026, minf(1.0, k / 9.0)) * g)
	var mid := _at(q, 0, 0, 0)
	K.serpent(b, path, radii, [hide.darkened(0.2), hide, hide], q.metal, q.metal, func(i: int) -> Vector3:
		var d: Vector3 = mid - (path[i] as Vector3)
		return d - FIST.y * d.dot(FIST.y) if d.length() > 0.001 else -FIST.z, 7, 1.5, 7)
	_bar(b, q, q.metal, 0.028)
	_claws(b, q, 0.095, 0.022, -0.3, [q.metal, Color("fff6e0"), Color("fffdf4")], 5)
	K.naga(b, _at(q, 0, 0.03, 0.088), FIST * Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)) * Basis(Vector3.RIGHT, 0.06), 0.125 * g, {"hide": hide, "belly": q.metal, "crest": crest, "rim": q.metal, "gem": q.gem})
	_mane(b, q, 2, 0.1, 0.07, [crest, crest], q.metal, "flame", 70.0, 130.0)


## ★200: the king's gauntlet: lames of gold, a crown over the knuckles, a great stone.
static func _king(b: Dictionary, q: Dictionary) -> void:
	var g: float = q.g
	_glove(b, q, q.silk)
	_cuff(b, q, q.silk, 0.085, 0.036)
	_mane(b, q, 3, 0.17, 0.092, [q.second, q.second], q.metal, "flame", 22.0, 112.0)
	_bar(b, q, q.metal, 0.029)
	_crest(b, q, 0.15, [q.silk, q.silk2])
	_plate(b, q, q.second, 0.036, "petal")
	K.flare(b, _at(q, 0, -0.062, 0.076), FIST * Vector3(0, -0.72, 1), FIST * Vector3(0, 1, 0.7), 0.17 * g, 0.092 * g, [q.silk, q.silk2], q.metal, q.metal, FIST * Vector3(0, 0.2, 0.28), 1.0, 1, 0.006 * g)


## The courtier's: ivory brocade and crimson bound in gold, a golden sun on the back of the
## hand, a claw of gold flame behind the stone on every knuckle, a row of bells at the wrist.
static func _bells(b: Dictionary, q: Dictionary) -> void:
	var g: float = q.g
	var gold := [q.metal, q.edge]
	_glove(b, q, q.second)
	_cuff(b, q, q.silk, 0.085, 0.036)
	for k in 9:
		var a := TAU * (k + 0.5) / 9.0
		A.ball(b, _at(q, sin(a) * 0.111, -0.17, cos(a) * 0.106), FIST, Vector3.ONE * 0.0165 * g, [q.edge, q.metal], false, 6, 3)
	_mane(b, q, 3, 0.2, 0.108, [q.silk, q.silk], q.metal, "flame", 20.0, 122.0)
	_mane(b, q, 2, 0.145, 0.086, [q.second, q.second], q.metal, "petal", 42.0, 104.0, 0.02)
	for x: float in [-1.0, 1.0]:
		for k in 4:
			# The sun's rays, the long ones along the arm and out over the knuckles.
			var a := deg_to_rad([24.0, 62.0, 104.0, 148.0][k])
			var d := FIST * Vector3(x * sin(a), cos(a), 0)
			K.blade(b, _at(q, x * sin(a) * 0.03, -0.012 + cos(a) * 0.036, 0.074), d + FIST * Vector3(0, 0, 0.16 - 0.3 * sin(a)), FIST * Vector3(x * sin(a) * 0.4, 0, 1), [0.098, 0.078, 0.09, 0.125][k] * g, 0.05 * g, gold, null, {"shape": "flame", "rows": 4, "bend": FIST * Vector3(0, 0.1, 0.2), "ridge": 0.26})
	_bar(b, q, q.metal, 0.03)
	for k in 4:
		var x := _knuckle(k)
		var l := (0.155 if absf(x) < 0.03 else 0.125) * g
		K.blade(b, _at(q, x, 0.046 - 1.1 * x * x, BAR + 0.018), FIST * Vector3(x * 1.7, 1, 0.34), FIST * Vector3(0, -0.34, 1), l, 0.056 * g, gold, null, {"shape": "flame", "rows": 5, "bend": FIST * Vector3(x * 0.7, 0, 0.5), "ridge": 0.34, "back": true})
	_gems(b, q, 0.023)
	_plate(b, q, q.silk, 0.04, "petal")


# --- The sets --------------------------------------------------------------------------------

## ★250: black iron split by fire, burning from the knuckles to the wrist.
static func _fire(b: Dictionary, q: Dictionary) -> void:
	var g: float = q.g
	var iron := GearFinish.metal(Color("52261a"))
	_glove(b, q, q.silk)
	_cuff(b, q, iron, 0.08, 0.036)
	_mane(b, q, 3, 0.15, 0.09, [iron, iron, q.second], q.metal, "flame", 24.0, 116.0)
	for x: float in [-1.0, 1.0]:
		K.fire(b, _at(q, x * 0.07, -0.07, 0.05), FIST * Vector3(x * 0.5, -1, 0.5), FIST * Vector3(x * 0.6, 0.4, 1), 0.21 * g, 0.075 * g, q.bloom)
	_bar(b, q, iron, 0.03)
	_claws(b, q, 0.14, 0.027, 0.5, [iron, q.metal, q.gem], 6)
	for k in 3:
		K.fire(b, _at(q, (k - 1) * 0.05, 0.055, 0.004), FIST * Vector3((k - 1) * 0.16, 1, 0.55), FIST * Vector3(0, -0.4, 1), (0.15 if k == 1 else 0.12) * g, 0.05 * g, q.bloom)
	_plate(b, q, iron, 0.036)
	for x: float in [-1.0, 1.0]:
		K.blade(b, _at(q, x * 0.03, 0.0, 0.08), FIST * Vector3(x, -0.35, 0.2), FIST * Vector3(0, 0.3, 1), 0.075 * g, 0.03 * g, [q.gem, q.metal], null, {"shape": "flame", "rows": 4, "bend": FIST * Vector3(0, -0.4, 0), "ridge": 0.2})


## ★300: the jade naga reared over the fist, the pearl held in its claws on the knuckles.
static func _jade(b: Dictionary, q: Dictionary) -> void:
	var g: float = q.g
	var hide := GearFinish.scale(Color("1fae88"))
	_naga(b, q, hide, GearFinish.feather(Color("54e8bc")))
	_plate_ring(b, q)
	var pearl := GearFinish.pearl(Color("eafff6"))
	var at := _at(q, 0, 0.098, BAR)
	A.ball(b, at, FIST, Vector3.ONE * 0.036 * g, [Color(1, 1, 1, pearl.a), pearl, pearl.darkened(0.08)], false, 10, 6)
	K.talons(b, at, FIST, 0.036 * g, 4, 118.0, 0.011 * g, [q.metal, q.metal, q.edge], PI * 0.25)
	var breath := Color("4affc4")
	for x: float in [-1.0, 0.0, 1.0]:
		# The pearl's own breath, burning over the fist.
		K.fire(b, at + FIST * Vector3(x * 0.022, 0.0, 0.02) * g, FIST * Vector3(x * 0.6, 1, 0.75), FIST * Vector3(0, -0.6, 1), (0.13 - 0.03 * absf(x)) * g, 0.05 * g, breath, 0.1 * x)


## A rolled ring of gold behind the wrist.
static func _plate_ring(b: Dictionary, q: Dictionary) -> void:
	_cuff(b, q, q.silk, 0.06, 0.026)


## ★350: cloud curling off the wrist, claws of crystal, a bolt on the back of the hand.
static func _storm(b: Dictionary, q: Dictionary) -> void:
	var g: float = q.g
	_glove(b, q, q.silk)
	_cuff(b, q, q.second, 0.07, 0.03)
	for x: float in [-1.0, 1.0]:
		for k in 2:
			var r := (0.042 if k == 0 else 0.032) * g
			K.scroll(b, _at(q, x * (0.05 + 0.03 * k), -0.085 - 0.03 * k, 0.07 - 0.05 * k), FIST * Vector3(x * 0.55, -0.8, 0.2).normalized(), FIST * Vector3(x * 0.4, 0.3, 0.86).normalized(), r, 1.25, r * 0.36, [q.metal, q.second, q.edge], 12, 5, r * 1.1)
	_bar(b, q, q.metal, 0.028)
	for k in 4:
		var x := _knuckle(k)
		K.crystal(b, _at(q, x, 0.05 - 1.1 * x * x, BAR), FIST * Vector3(x * 1.6, 1, 0.12), (0.135 if absf(x) < 0.03 else 0.108) * g, 0.042 * g, q.gem, 0.42, 5)
	_plate(b, q, q.silk, 0.0, "petal")
	D.bolt(b, _at(q, 0, -0.012, 0.056) + FIST * Vector3(0, 0, 0.03 * g), FIST, 0.062 * g, q.metal, (q.bloom as Color).lightened(0.2))


## ★500: a lotus of pearl round the fist, claws of white gold.
static func _heaven(b: Dictionary, q: Dictionary) -> void:
	var g: float = q.g
	var white := Color(1, 1, 1, (q.silk as Color).a)
	_glove(b, q, q.second)
	_cuff(b, q, q.second, 0.08, 0.034)
	_mane(b, q, 4, 0.17, 0.1, [q.bloom, q.silk, white], q.metal, "petal", 14.0, 142.0)
	_mane(b, q, 3, 0.115, 0.084, [q.second, q.second], q.metal, "petal", 32.0, 126.0, 0.018)
	_bar(b, q, q.metal, 0.03)
	_claws(b, q, 0.14, 0.024, 0.4, [q.metal, q.edge, Color(1, 1, 1, (q.metal as Color).a)], 6)
	_plate(b, q, q.silk, 0.036, "petal")


## Chatur: the flame tiger's head over the fist, its claws let out.
static func _tiger(b: Dictionary, q: Dictionary) -> void:
	var g: float = q.g
	_glove(b, q, q.second)
	_cuff(b, q, q.second, 0.08, 0.034)
	_mane(b, q, 4, 0.17, 0.09, [GearFinish.feather(Color("f8780f")), GearFinish.feather(Color("f8780f")), q.bloom], null, "flame", 20.0, 140.0)
	for x: float in [-1.0, 1.0]:
		K.flare(b, _at(q, x * 0.07, -0.06, 0.03), FIST * Vector3(x * 0.75, -1, 0.35), FIST * Vector3(x * 0.4, 0.3, 1), 0.2 * g, 0.08 * g, [q.second, q.second], q.metal, q.metal, FIST * Vector3(-x * 0.1, 0, 0.36), -x, 1, 0.006 * g)
	_bar(b, q, q.metal, 0.03)
	_claws(b, q, 0.15, 0.027, -0.55, [q.metal, q.metal, Color("fff2d8"), Color("fffdf6")], 6)
	K.tiger(b, _at(q, 0, 0.0, 0.075), FIST * Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)) * Basis(Vector3.RIGHT, -0.5), 0.19 * g, DRESS._cat(q), false)
