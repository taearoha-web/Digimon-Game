extends RefCounted
## The Dark Lord's scepters, each rank's with a head of its own: the herald's iron-shod rod,
## the officer's talon and stone, the crowned wings of the champion; the count's emerald in
## a lyre of raven wings, the duke's gothic lantern of sapphire, the crow prince's raven
## head, the king's raven before its eclipse, the abyss' horned skull over green fire, the
## naga coiled up to its pearl, the storm's crystal, the fallen angel's dark heart and Lord
## Yama's danda in the buffalo's horns. Grip at the origin, the shaft along +Y, the head by
## the hero's temple, narrow enough to leave his face free (StarGearArt._scepter's raw size).
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const DRESS := preload("res://characters/regalia/darklord_regalia.gd")

const I := Basis.IDENTITY
const ORB := Vector3(0, 0.87, 0)


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q: Dictionary = DRESS.dress(p, rank)
	_rod(b, q)
	match rank:
		0: _count(b, q)
		1: _duke(b, q)
		2: _prince(b, q)
		3: _king(b, q)
		4, 8: _abyss(b, q)
		9: _naga(b, q)
		5: _storm(b, q)
		6: _fallen(b, q)
		7: _yama(b, q)
		_: _plain(b, q)


## The rod: pommel, shaft, a grip bound in cloth between two rings, a carved neck.
static func _rod(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var m: Color = q.metal
	var e: Color = q.edge
	var c: Color = q.steel if s >= 6 else GearFinish.tag((q.coat as Color).darkened(0.1), 1.0)
	if s == 18:
		c = q.coat
	var c2 := c.lightened(0.1)
	var g: Color = q.lining
	var rows := [[0.7, 0.03, m], [0.69, 0.05, e], [0.672, 0.052, m], [0.655, 0.036, m], [0.63, 0.034, m], [0.612, 0.044, e], [0.594, 0.034, m], [0.594, 0.03, c2], [0.34, 0.031, c]]
	if s >= 5:
		rows.append_array([[0.34, 0.036, m], [0.325, 0.048, e], [0.305, 0.048, m], [0.29, 0.036, m], [0.29, 0.032, c2]])
	rows.append_array([[0.13, 0.034, c], [0.13, 0.044, m], [0.118, 0.054, e], [0.102, 0.052, m], [0.09, 0.042, m], [0.09, 0.041, g], [0.045, 0.045, g], [0.0, 0.041, g.darkened(0.1)], [-0.045, 0.045, g], [-0.09, 0.041, g.darkened(0.15)], [-0.09, 0.042, m], [-0.102, 0.052, e], [-0.118, 0.054, m], [-0.13, 0.044, m], [-0.13, 0.034, c2], [-0.31, 0.03, c]])
	# The pommel swells with his rank.
	var w := 0.044 + 0.0012 * s
	rows.append_array([[-0.31, 0.034, m], [-0.322, w, e], [-0.336, w, m], [-0.35, 0.034, m], [-0.372, w * 0.94, m], [-0.396, w * 0.66, m.darkened(0.1)], [-0.43 - 0.002 * s, 0.0, e]])
	K.lathe(b, Vector3.ZERO, I, rows, 8)
	if s >= 6:
		# Filigree climbing the upper shaft.
		var vine := []
		for k in 15:
			var a := TAU * k / 6.0
			vine.append(Vector3(sin(a) * 0.037, 0.35 + 0.0166 * k, cos(a) * 0.037))
		K.piping(b, vine, 0.0085, m, 4)
	if s >= 5:
		K.stone(b, Vector3(0, 0.316, 0.046), I, Vector3(0.022, 0.026, 0.018), q.gem, m, "oval")
	if s >= 3:
		# A ribbon knotted under the head.
		var tails := 1 if s < 10 else 2
		for k in tails:
			var x := 1.0 if k == 0 else -1.0
			K.sash(b, T.curve([Vector3(x * 0.03, 0.6, -0.02), Vector3(x * 0.075, 0.53, -0.05), Vector3(x * 0.07, 0.42 - 0.02 * k, -0.055), Vector3(x * 0.105, 0.33 - 0.03 * k, -0.045), Vector3(x * 0.09, 0.22 - 0.05 * k, -0.06)], 3), 0.04, 0.066, [g, g.darkened(0.12)], m, Vector3(x * 0.3, 0, -1), 0.005, 0.03)


static func _ball(b: Dictionary, at: Vector3, r: float, color: Color, n := 12) -> void:
	var c := GearFinish.gem(color)
	A.ball(b, at, I, Vector3.ONE * r, [c.lightened(0.45), c.lightened(0.1), c, c.darkened(0.25)], false, n, 7)


## Raven wings raised either side of the head, their tips drawn in: a lyre.
static func _lyre(b: Dictionary, root: Vector3, n: int, long: float, wide: float, ramp: Array, rim: Variant, low := 38.0, high := 74.0, z := 0.0) -> void:
	for x: float in [-1.0, 1.0]:
		for k in n:
			var u := float(k) / maxi(n - 1, 1)
			var a := deg_to_rad(lerpf(low, high, u))
			K.blade(b, root + Vector3(x * (0.05 - 0.02 * u), 0.03 * u, z - 0.012 * k), Vector3(x * cos(a), sin(a), 0), Vector3(x * 0.25, 0, 1), long * lerpf(0.62, 1.0, u), wide * lerpf(0.85, 1.0, u), ramp, rim, {"rows": 6, "bend": Vector3(-x * 0.42 * lerpf(1.0, 0.55, u), 0.12, 0), "ridge": 0.14, "edge": 0.0065})


## A small crown of [param n] points round the head at [param at].
static func _crown(b: Dictionary, q: Dictionary, at: Vector3, r: float, tall: float, n := 6) -> void:
	K.lathe(b, at, I, [[0.014, r * 0.92, q.metal], [0.011, r + 0.008, q.edge], [-0.011, r + 0.008, q.metal], [-0.014, r * 0.92, q.metal]], n * 2)
	for k in n:
		var a := TAU * k / n
		var out := Vector3(sin(a), 0, cos(a))
		K.blade(b, at + out * r, Vector3.UP + out * 0.3, out, tall, r * 0.98, [q.metal, q.edge], null, {"shape": "spear", "rows": 4, "ridge": 0.25, "bend": -out * 0.1})


# --- The plain ranks ----------------------------------------------------------------------

static func _plain(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var r := 0.078 + 0.0042 * s
	var at := Vector3(0, 0.7 + r * 1.35, 0)
	_ball(b, at, r, q.gem, 10)
	K.talons(b, at, I, r, 3 if s < 3 else 4, 118.0 if s < 6 else 132.0, 0.017 + 0.0009 * s, [q.metal, q.metal, q.edge], 0.0 if s < 3 else PI * 0.25)
	if s in [2, 3, 4, 5]:
		_lyre(b, Vector3(0, 0.67, -0.02), 2, 0.17 + 0.012 * s, 0.062, q.quill, q.metal if s >= 4 else null, 34.0, 62.0)
	if s >= 6:
		_lyre(b, Vector3(0, 0.67, -0.025), 3, 0.27 + 0.018 * (s - 6), 0.078, q.quill, q.metal, 34.0, 72.0)
		_crown(b, q, at + Vector3(0, r * 0.98, 0), 0.044 + 0.002 * (s - 6), 0.075 + 0.008 * (s - 6), 5)
	elif s >= 4:
		_crown(b, q, at + Vector3(0, r * 0.98, 0), 0.036, 0.05, 5)


# --- The star houses ----------------------------------------------------------------------

## ★50: an emerald in four talons, a lyre of raven wings about it, a crown.
static func _count(b: Dictionary, q: Dictionary) -> void:
	_ball(b, ORB, 0.115, q.gem)
	K.talons(b, ORB, I, 0.115, 4, 136.0, 0.026, [q.metal, q.metal, q.edge], PI * 0.25)
	_lyre(b, Vector3(0, 0.67, -0.03), 4, 0.42, 0.095, q.quill, q.metal, 24.0, 74.0)
	_crown(b, q, ORB + Vector3(0, 0.115, 0), 0.052, 0.1, 5)


## ★100: a sapphire spear standing in a gothic lantern of silver arches and pinnacles.
static func _duke(b: Dictionary, q: Dictionary) -> void:
	K.crystal(b, Vector3(0, 0.7, 0), Vector3.UP, 0.42, 0.15, q.gem, 0.4)
	for k in 4:
		var a := TAU * k / 4.0 + PI * 0.25
		var out := Vector3(sin(a), 0, cos(a))
		var side := Vector3(cos(a), 0, -sin(a))
		K.tube(b, T.curve([Vector3(0, 0.67, 0) + out * 0.04, Vector3(0, 0.75, 0) + out * 0.135, Vector3(0, 0.92, 0) + out * 0.142, Vector3(0, 1.08, 0) + out * 0.07, Vector3(0, 1.17, 0) + out * 0.012], 3), [0.017, 0.02, 0.021, 0.021, 0.02, 0.019, 0.018, 0.017, 0.015, 0.014, 0.013, 0.012, 0.01], [q.metal, q.edge, q.metal], 5)
		# A pinnacle on every arch.
		K.blade(b, Vector3(0, 0.86, 0) + out * 0.155, Vector3.UP * 1.0 + out * 0.5, side, 0.2, 0.066, [q.steel, q.metal], q.metal, {"shape": "spear", "rows": 5, "ridge": 0.16, "bend": -out * 0.12 + Vector3.UP * 0.1, "edge": 0.0065})
		K.stone(b, Vector3(0, 0.8, 0) + out * 0.158, Basis(side, Vector3.UP, out), Vector3(0.017, 0.02, 0.014), q.gem, q.metal, "round")
	K.lathe(b, Vector3(0, 1.17, 0), I, [[0.13, 0.0, q.edge], [0.045, 0.014, q.metal], [0.026, 0.028, q.edge], [0.008, 0.02, q.metal], [-0.014, 0.03, q.metal]], 6)
	for x: float in [-1.0, 1.0]:
		K.blade(b, Vector3(x * 0.03, 0.655, 0), Vector3(x * 1.0, 0.3, 0), Vector3(0, 0, 1), 0.17, 0.08, [q.steel, (q.steel as Color).lightened(0.12)], q.metal, {"rows": 5, "bend": Vector3(-x * 0.2, 0.5, 0), "ridge": 0.14, "edge": 0.006})


## ★150: a raven's head, crowned at the throat, its stone in the open beak's shadow.
static func _prince(b: Dictionary, q: Dictionary) -> void:
	_ball(b, Vector3(0, 0.785, 0), 0.092, q.gem)
	K.talons(b, Vector3(0, 0.785, 0), I, 0.092, 4, 128.0, 0.024, [q.metal, q.metal, q.edge], PI * 0.25)
	var at := Vector3(0, 1.0, 0.0)
	var hide := [q.sheen, q.plume, q.plume]
	_crown(b, q, Vector3(0, 0.9, 0), 0.082, 0.07, 6)
	A.raven(b, at, Basis(Vector3.RIGHT, -0.08), 0.27, hide, q.metal, q.gem, 0)
	for k in 5:
		# The crest, swept back.
		var x := (k - 2) * 0.5
		K.blade(b, at + Vector3(x * 0.06, 0.075, -0.03 - 0.01 * absf(x)), Vector3(x * 0.42, 1.0, -0.75), Vector3(x * 0.6, 0.6, 1), 0.27 - 0.07 * absf(x), 0.085, q.quill, q.metal, {"rows": 5, "bend": Vector3(x * 0.1, 0.05, -0.35), "ridge": 0.14, "edge": 0.0055})
	_lyre(b, Vector3(0, 0.7, -0.05), 3, 0.3, 0.09, q.quill, q.metal, 18.0, 58.0, -0.02)


## ★200: the king's raven, wings raised before a ring of eclipse, the stone over its brow.
static func _king(b: Dictionary, q: Dictionary) -> void:
	var c := Vector3(0, 0.97, -0.055)
	H.arc(b, c, I, 0.165, 0.034, 0.014, 0.0, 360.0, q.metal, 24)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var d := Vector3(sin(a), cos(a), 0)
		K.blade(b, c + d * 0.172, d, Vector3(0, 0, 1), 0.06, 0.05, [q.metal, q.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.3})
	var at := Vector3(0, 0.79, 0.01)
	var hide := [q.sheen, q.plume, q.plume]
	A.ball(b, Vector3(0, 0.735, 0), I, Vector3(0.07, 0.075, 0.066), hide, false, 8, 5)
	A.raven(b, at, I, 0.2, hide, q.metal, q.gem, 0)
	_lyre(b, Vector3(0, 0.71, -0.02), 5, 0.5, 0.1, q.quill, q.metal, 14.0, 74.0)
	var orb := Vector3(0, 0.985, 0.0)
	_ball(b, orb, 0.105, q.gem)
	K.talons(b, orb, I, 0.105, 5, 126.0, 0.023, [q.metal, q.metal, q.edge])
	_crown(b, q, orb + Vector3(0, 0.1, 0), 0.05, 0.12, 5)


## ★250: the horned skull of an abyssal raven over a cage of green fire.
static func _abyss(b: Dictionary, q: Dictionary) -> void:
	var bone := GearFinish.tag(Color("d2cbe2"), 1.0)
	var orb := Vector3(0, 0.8, 0)
	_ball(b, orb, 0.085, q.gem, 10)
	K.talons(b, orb, I, 0.1, 5, 120.0, 0.025, [q.steel, q.metal, q.edge])
	for k in 3:
		K.fire(b, orb + Vector3((k - 1) * 0.05, 0.03, -0.05), Vector3((k - 1) * 0.25, 1, -0.25), Vector3(0, 0.1, 1), 0.36 if k == 1 else 0.26, 0.11, q.gem, 0.1 * (k - 1))
	var at := Vector3(0, 0.985, 0.025)
	A.raven(b, at, Basis(Vector3.RIGHT, 0.12), 0.25, [bone, bone, bone.darkened(0.25)], bone.darkened(0.1), q.gem, 0)
	for x: float in [-1.0, 1.0]:
		# A ram's horns, ringed.
		var root := at + Vector3(x * 0.06, 0.06, -0.03)
		var line := T.curve([root, root + Vector3(x * 0.07, 0.07, -0.03), root + Vector3(x * 0.125, 0.02, -0.03), root + Vector3(x * 0.115, -0.08, 0.0), root + Vector3(x * 0.05, -0.085, 0.045)], 4)
		K.tube(b, line, K.taper(line.size(), 0.034, 0.55), [bone.darkened(0.25), q.steel, q.steel, q.metal, q.edge], 6, {"ring": 0.14})
		K.blade(b, at + Vector3(x * 0.04, 0.07, -0.02), Vector3(x * 0.3, 1, -0.25), Vector3(x * 0.4, 0, 1), 0.23, 0.052, [q.steel, q.metal], q.metal, {"shape": "fang", "rows": 4, "bend": Vector3(-x * 0.12, 0, 0), "edge": 0.005})
		for k in 2:
			K.blade(b, Vector3(x * 0.03, 0.42 + 0.12 * k, 0), Vector3(x, 0.8, 0), Vector3(0, 0, 1), 0.085, 0.034, [q.steel, q.metal], null, {"shape": "fang", "rows": 3, "bend": Vector3(0, 0.35, 0), "ridge": 0.4})
	K.blade(b, at + Vector3(0, 0.09, -0.02), Vector3(0, 1, -0.12), Vector3(0, 0, 1), 0.25, 0.062, [q.steel, q.metal], q.metal, {"shape": "fang", "rows": 4, "edge": 0.005})
	K.chain(b, T.curve([Vector3(0.04, 0.63, 0.02), Vector3(0.12, 0.5, 0.04), Vector3(0.1, 0.4, 0.03), Vector3(0.03, 0.33, 0.02)], 4), 0.012, q.metal)


## ★300: a naga of jade climbs the rod in coils and rears over the pearl in its claws.
static func _naga(b: Dictionary, q: Dictionary) -> void:
	var hide := GearFinish.scale(Color("1fa884"))
	var belly := GearFinish.metal(Color("f0d080"))
	var path := []
	for k in 25:
		var u := k / 24.0
		var a := TAU * 2.4 * u + 0.4
		var r := lerpf(0.05, 0.075, u)
		path.append(Vector3(sin(a) * r, lerpf(0.16, 0.7, u), cos(a) * r))
	path.append_array([Vector3(-0.115, 0.76, 0.03), Vector3(-0.135, 0.86, -0.02), Vector3(-0.115, 0.98, -0.07), Vector3(-0.05, 1.07, -0.085), Vector3(0.01, 1.1, -0.04)])
	var radii := []
	for k in path.size():
		var u := float(k) / (path.size() - 1)
		radii.append(0.047 * minf(1.0, 0.12 + u * 2.6) * lerpf(1.0, 0.94, u))
	var n := path.size()
	K.serpent(b, path, radii, [hide.darkened(0.25), hide, hide], belly, GearFinish.metal(Color("ffcf5a")), func(i: int) -> Vector3:
		var p: Vector3 = path[i]
		if i < n - 5:
			return Vector3(-p.x, 0.0, -p.z) + Vector3(0, -0.01, 0)
		return ORB + Vector3(0, 0.01, 0.02) - p, 13, 1.7, 8)
	D.dragon(b, Vector3(0.012, 1.11, 0.0), Basis(Vector3.RIGHT, 0.1), 0.12, {"hide": hide, "horn": GearFinish.metal(Color("ffcf5a")), "gem": Color("ff5a3a"), "fin": Color("7af0c8")}, 1)
	var pearl := GearFinish.pearl(Color("eafff6"))
	A.ball(b, ORB, I, Vector3.ONE * 0.105, [Color(1, 1, 1, pearl.a), pearl, pearl.darkened(0.08)], false, 12, 7)
	K.talons(b, ORB, I, 0.105, 4, 116.0, 0.025, [q.metal, q.metal, q.edge], PI * 0.25)
	for k in 5:
		# Its mane.
		var x := (k - 2) * 0.5
		K.blade(b, Vector3(x * 0.05, 1.13, -0.05), Vector3(x * 0.6, 0.8 - 0.2 * absf(x), -0.9), Vector3(x, 1, 0.4), 0.18 - 0.02 * absf(x), 0.06, [GearFinish.feather(Color("16806a")), GearFinish.feather(Color("9af5d4"))], null, {"shape": "flame", "rows": 4, "bend": Vector3(0, 0.3, 0), "wave": 0.1 * x})
	for x: float in [-1.0, 1.0]:
		K.tube(b, T.curve([Vector3(x * 0.03, 1.1, 0.1), Vector3(x * 0.1, 1.12, 0.14), Vector3(x * 0.14, 1.06, 0.13), Vector3(x * 0.17, 1.1, 0.1)], 3), K.taper(10, 0.009, 0.6), [q.metal, q.edge], 4)


## ★350: a spire of storm crystal between crystal wings, cloud rolling at its foot.
static func _storm(b: Dictionary, q: Dictionary) -> void:
	var ice := GearFinish.gem(q.gem)
	K.crystal(b, Vector3(0, 0.71, 0), Vector3.UP, 0.56, 0.14, q.gem, 0.36)
	_lyre(b, Vector3(0, 0.67, -0.03), 4, 0.46, 0.09, [q.metal, ice.darkened(0.2), ice.lightened(0.15)], q.metal, 20.0, 72.0)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			K.scroll(b, Vector3(x * 0.075, 0.665, z * 0.045), Vector3(x, 0.15, 0).normalized(), Vector3(0, 1, 0), 0.05 if z > 0.0 else 0.04, 1.2, 0.016, [q.metal, q.edge], 11, 5, 0.06)
	# The wind's ring, open at one side.
	H.arc(b, Vector3(0, 0.95, 0), Basis(Vector3.RIGHT, -1.2), 0.145, 0.026, 0.01, 30.0, 330.0, q.metal, 22, true)
	K.stone(b, Vector3(0, 0.72, 0.066), I, Vector3(0.026, 0.034, 0.02), q.gem, q.metal, "kite")


## ★500: a dark heart in thorns of gold between wings of pearl, a halo over it.
static func _fallen(b: Dictionary, q: Dictionary) -> void:
	var white := Color(1, 1, 1, (q.coat as Color).a)
	_lyre(b, Vector3(0, 0.67, -0.02), 5, 0.52, 0.108, [q.coat, q.coat, white], q.metal, 12.0, 74.0)
	_lyre(b, Vector3(0, 0.68, -0.055), 3, 0.36, 0.09, q.quill, q.metal, 2.0, 40.0, -0.02)
	var orb := Vector3(0, 0.89, 0.02)
	K.stone(b, orb, I, Vector3(0.092, 0.11, 0.08), q.gem, q.metal, "drop", 0.2)
	K.stone(b, orb - Vector3(0, 0, 0.03), Basis(Vector3.UP, PI), Vector3(0.092, 0.11, 0.05), q.gem, q.metal, "drop", 0.2)
	K.talons(b, orb - Vector3(0, 0, 0.01), I, 0.118, 5, 130.0, 0.021, [q.metal, q.metal, q.edge])
	H.arc(b, Vector3(0, 1.2, -0.02), Basis(Vector3.RIGHT, -1.12), 0.115, 0.028, 0.012, 0.0, 360.0, q.metal, 22)
	for k in 7:
		var a := deg_to_rad(-90.0 + 30.0 * k)
		var d := Basis(Vector3.RIGHT, -0.35) * Vector3(sin(a), cos(a), 0)
		K.blade(b, Vector3(0, 1.19, -0.05) + d * 0.1, d, Vector3(0, 0.2, 1), 0.075 if k % 2 == 1 else 0.05, 0.034, [q.metal, q.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.3})


## Chatur: Yama's danda. Buffalo horns embrace a black sun, a ruby flame burns before it.
static func _yama(b: Dictionary, q: Dictionary) -> void:
	var c := Vector3(0, 0.93, -0.03)
	# The sun: lacquer in a ring of gold flames.
	for f: float in [1.0, -1.0]:
		var turn := I if f > 0.0 else Basis(Vector3.UP, PI)
		var line := []
		for k in 20:
			var a := TAU * k / 20.0
			line.append(Vector2(sin(a), cos(a)) * 0.135)
		H.board(b, c, turn, line, [[1.0, 0.0, q.metal], [0.95, 0.018, q.edge], [0.8, 0.018, q.metal], [0.8, 0.01, q.coat], [0.0, 0.024, q.coat2]])
	for k in 7:
		var a := deg_to_rad(-105.0 + 35.0 * k)
		var d := Vector3(sin(a), cos(a), 0)
		K.kanok(b, c + d * 0.128, d, Vector3(0, 0, 1), 0.17 if k == 3 else 0.115, 0.08, [q.second, q.second], q.metal, signf(k - 3) * -0.8, null, 0.0065)
	K.stone(b, c + Vector3(0, -0.01, 0.024), I, Vector3(0.066, 0.078, 0.06), q.gem, q.metal, "drop", 0.24)
	K.stone(b, c - Vector3(0, 0.01, 0.024), Basis(Vector3.UP, PI), Vector3(0.066, 0.078, 0.05), q.gem, q.metal, "drop", 0.24)
	for x: float in [-1.0, 1.0]:
		var line := T.curve([Vector3(x * 0.02, 0.69, 0.02), Vector3(x * 0.13, 0.69, 0.03), Vector3(x * 0.215, 0.79, 0.03), Vector3(x * 0.23, 0.94, 0.03), Vector3(x * 0.165, 1.09, 0.03)], 4)
		K.tube(b, line, K.taper(line.size(), 0.046, 0.55), [q.metal, q.steel, q.coat, q.coat, q.metal, q.edge], 7, {"ring": 0.06})
		K.kanok(b, Vector3(x * 0.03, 0.645, 0.0), Vector3(x, 0.05, 0), Vector3(0, 0, 1), 0.15, 0.085, [q.second, q.second], q.metal, x, null, 0.006)
	# A small spire over the sun, like the king's own.
	K.lathe(b, Vector3(0, 1.21, -0.03), I, [[0.13, 0.0, q.edge], [0.05, 0.013, q.metal], [0.03, 0.03, q.edge], [0.018, 0.02, q.metal], [0.0, 0.034, q.metal], [-0.03, 0.02, q.metal]], 7)
