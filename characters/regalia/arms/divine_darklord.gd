extends RefCounted
## The gods' scepter of the Dark Lord, after the one he has always carried: the crimson sun
## in its golden armillary, the crown with a violet crystal over it, the black raven's wings
## edged in light, the black rod with its five rings and the crystal under the pommel. Now
## of one house with the pontiff's robe: crimson lacquer and velvet, broad gold, the sun's
## own rays. Grip at the origin, the shaft along +Y (as scepter_arms.gd).
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const DRESS := preload("res://characters/regalia/darklord_regalia.gd")

const I := Basis.IDENTITY
const SUN := Vector3(0, 1.1, 0)
const ROSE := Color("ff6ae6")
const KEY := "divine_darklord_scepter"


static func draw(root: Node3D, kind: String) -> bool:
	if kind != "scepter":
		return false
	if not StarGearArt._cache.has(KEY):
		var b := StarGearArt._builder()
		b["motif"] = "darklord"
		_make(b, DRESS.dress(GearFinish.palette(StarGearData.palette(200, "darklord")), Regalia.DIVINE))
		StarGearArt._store(KEY, b)
	StarGearArt._attach(root, KEY)
	return true


static func _make(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var pale: Color = q.edge
	var night := GearFinish.metal(Color("241430"))
	var wine := GearFinish.metal(Color("8c1230"))
	_rod(b, q, night, wine)
	_wings(b, gold)
	_sun(b, gold, pale)
	_crown(b, gold, pale, wine)


## The rod: black lacquer, five gold rings over the crimson grip, a carved vine, the pommel
## with its crystal.
static func _rod(b: Dictionary, q: Dictionary, night: Color, wine: Color) -> void:
	var m: Color = q.metal
	var e: Color = q.edge
	var hi := night.lightened(0.12)
	var silk := GearFinish.tag(Color("9c1634"), 1.0)
	# The collar opens like a chalice under the sun.
	var rows := [[0.905, 0.05, m], [0.9, 0.1, e], [0.885, 0.104, m], [0.86, 0.07, m], [0.845, 0.066, wine], [0.8, 0.044, wine], [0.79, 0.05, m], [0.775, 0.062, e], [0.758, 0.05, m], [0.735, 0.036, m], [0.735, 0.032, hi], [0.42, 0.033, night], [0.42, 0.042, m], [0.405, 0.06, e], [0.385, 0.06, m], [0.37, 0.042, m], [0.37, 0.034, hi], [0.17, 0.035, night]]
	for k in 5:
		var y := 0.155 - 0.0775 * k
		rows.append_array([[y + 0.013, 0.045, m], [y, 0.056, e], [y - 0.013, 0.045, m]])
		if k < 4:
			rows.append([y - 0.039, 0.047, silk])
	rows.append_array([[-0.175, 0.035, hi], [-0.27, 0.033, night], [-0.27, 0.042, m], [-0.282, 0.062, e], [-0.296, 0.06, m], [-0.308, 0.042, m], [-0.324, 0.058, m], [-0.348, 0.064, e], [-0.372, 0.052, m], [-0.386, 0.03, m]])
	K.lathe(b, Vector3.ZERO, I, rows, 9)
	K.crystal(b, Vector3(0, -0.375, 0), Vector3.DOWN, 0.125, 0.066, Color("ff3d74"), 0.3)
	var vine := []
	for k in 16:
		var a := TAU * k / 5.6
		vine.append(Vector3(sin(a) * 0.04, 0.43 + 0.0198 * k, cos(a) * 0.04))
	K.piping(b, vine, 0.0095, m, 4)
	for f: float in [0.0, PI]:
		var turn := Basis(Vector3.UP, f)
		K.stone(b, turn * Vector3(0, 0.395, 0.056), turn, Vector3(0.026, 0.032, 0.02), Color("ff3d74"), m, "oval")
		K.stone(b, turn * Vector3(0, 0.826, 0.056), turn * Basis(Vector3.RIGHT, 0.45), Vector3(0.026, 0.03, 0.02), q.gem, m, "drop")
	for k in 2:
		# Crimson ribbons knotted under the collar.
		var x := 1.0 if k == 0 else -1.0
		K.sash(b, T.curve([Vector3(x * 0.03, 0.735, -0.02), Vector3(x * 0.085, 0.66, -0.055), Vector3(x * 0.075, 0.54 - 0.02 * k, -0.06), Vector3(x * 0.12, 0.43 - 0.03 * k, -0.05), Vector3(x * 0.1, 0.3 - 0.06 * k, -0.07)], 3), 0.046, 0.078, [q.coat, (q.coat as Color).darkened(0.15)], m, Vector3(x * 0.3, 0, -1), 0.006, 0.03)


## The raven's wings: long black feathers rimmed in gold, a blade of light behind each.
static func _wings(b: Dictionary, gold: Color) -> void:
	var quill := [GearFinish.feather(Color("120a1a")), GearFinish.feather(Color("2c1638")), GearFinish.feather(Color("6a1c50"))]
	var ember := [Color("c02a9c"), ROSE, Color("ffb4f4")]
	for x: float in [-1.0, 1.0]:
		for k in 5:
			var u := k / 4.0
			var a := deg_to_rad(lerpf(8.0, 62.0, u))
			var at := Vector3(x * lerpf(0.05, 0.085, u), lerpf(0.875, 0.935, u), -0.02 - 0.014 * k)
			var d := Vector3(x * cos(a), sin(a), 0)
			var n := Vector3(x * 0.28, 0, 1)
			var long := lerpf(0.23, 0.56, u)
			var wide := lerpf(0.075, 0.105, u)
			var bend := Vector3(-x * 0.2 * u, 0.26 - 0.16 * u, 0)
			K.blade(b, at, d, n, long, wide, quill, gold, {"rows": 6, "bend": bend, "ridge": 0.16, "edge": 0.0075})
			_lit(b, at, d, n, long, wide, bend, Vector3(0, 1, 0), ember)
		for k in 3:
			# Golden coverts over their roots.
			var a := deg_to_rad(4.0 + 27.0 * k)
			K.blade(b, Vector3(x * 0.045, 0.87 + 0.025 * k, 0.012 - 0.008 * k), Vector3(x * cos(a), sin(a), 0), Vector3(x * 0.3, 0, 1), 0.13 + 0.022 * k, 0.062, [gold.darkened(0.12), gold, gold.lightened(0.15)], null, {"rows": 4, "bend": Vector3(-x * 0.05, 0.2, 0), "ridge": 0.2})


## A line of light along a feather's upper edge (the curve is K.blade's own).
static func _lit(b: Dictionary, root: Vector3, dir: Vector3, normal: Vector3, long: float, wide: float, bend: Vector3, high: Vector3, ramp: Array) -> void:
	var d := dir.normalized()
	var x := d.cross(normal).normalized()
	if x.dot(high) < 0.0:
		x = -x
	var spot := func(u: float) -> Vector3: return root + d * long * u + bend * long * u * u
	var pts := []
	var cols := []
	for u: float in [0.12, 0.3, 0.5, 0.68, 0.84, 0.94, 1.0, 1.05]:
		var p: Vector3 = spot.call(u)
		var along: Vector3 = ((spot.call(u + 0.02) as Vector3) - spot.call(u - 0.02)).normalized()
		var across := (x - along * x.dot(along)).normalized()
		var half := K.girth("feather", minf(u, 1.0)) * wide * 0.5
		var w := 0.0 if u > 1.0 else lerpf(0.004, 0.016, smoothstep(0.12, 0.6, u))
		pts.append([p + across * maxf(half - 0.004, -0.004), p + across * (half + w)])
		cols.append([T.shade(ramp, minf(u, 1.0)), T.shade(ramp, minf(u, 1.0)).lightened(0.25)])
	H.grid(b, pts, cols, normal, true)


## The crimson sun in its golden spheres, rays about the great ring.
static func _sun(b: Dictionary, gold: Color, pale: Color) -> void:
	A.ball(b, SUN, I, Vector3.ONE * 0.112, [Color("ffd9cf"), Color("ff8a9a"), Color("ff4470"), Color("e01e5c"), Color("a80f4a")], true, 14, 8)
	H.arc(b, SUN, I, 0.17, 0.036, 0.014, 0.0, 360.0, gold, 26)
	H.arc(b, SUN, Basis(Vector3.UP, PI * 0.5), 0.158, 0.028, 0.012, 0.0, 360.0, gold, 22)
	# The ecliptic, a broad band aslant.
	var slant := Basis(Vector3.BACK, 0.62) * Basis(Vector3.RIGHT, PI * 0.5 - 0.3)
	H.arc(b, SUN, slant, 0.147, 0.03, 0.015, 0.0, 360.0, pale, 24)
	for k in 12:
		var a := TAU * k / 12.0
		if k in [0, 5, 6, 7]:
			continue
		var d := Vector3(sin(a), cos(a), 0)
		K.blade(b, SUN + d * 0.178, d, Vector3(0, 0, 1), 0.085 if k % 3 == 0 else 0.055, 0.044, [gold, pale], null, {"shape": "spear", "rows": 3, "ridge": 0.32})
	for x: float in [-1.0, 1.0]:
		for f: float in [0.0, PI]:
			var turn := Basis(Vector3.UP, f)
			K.stone(b, SUN + Vector3(x * 0.17, 0, 0) + turn.z * 0.012, turn, Vector3(0.02, 0.02, 0.016), ROSE, gold, "round")


## His crown over the sphere: ball-tipped points round a velvet cap, the violet crystal.
static func _crown(b: Dictionary, gold: Color, pale: Color, wine: Color) -> void:
	var at := SUN + Vector3(0, 0.178, 0)
	var velvet := GearFinish.tag(Color("a5163a"), 1.0)
	K.lathe(b, at, I, [[0.085, 0.0, pale], [0.082, 0.028, gold], [0.07, 0.03, gold], [0.068, 0.036, velvet], [0.035, 0.074, velvet], [0.03, 0.082, gold], [0.024, 0.094, pale], [0.012, 0.09, gold], [0.012, 0.086, wine], [-0.012, 0.084, wine], [-0.012, 0.09, gold], [-0.024, 0.094, pale], [-0.03, 0.07, gold], [-0.034, 0.0, gold]], 12)
	for k in 6:
		var a := TAU * k / 6.0
		var out := Vector3(sin(a), 0, cos(a))
		K.blade(b, at + out * 0.086, Vector3.UP + out * 0.42, out, 0.135, 0.058, [gold, pale], null, {"shape": "spear", "rows": 4, "ridge": 0.22, "bend": -out * 0.12})
		A.ball(b, at + out * 0.128 + Vector3(0, 0.13, 0), I, Vector3.ONE * 0.0185, [pale, gold, gold.darkened(0.15)], false, 6, 4)
		var gap := Basis(Vector3.UP, a + PI / 6.0)
		K.stone(b, at + gap.z * 0.084, gap, Vector3(0.017, 0.015, 0.016), ROSE, null, "oval")
	K.crystal(b, at + Vector3(0, 0.075, 0), Vector3.UP, 0.2, 0.088, Color("d44bff"), 0.4)
	for k in 4:
		var a := TAU * k / 4.0 + PI * 0.25
		var out := Vector3(sin(a), 0, cos(a))
		K.blade(b, at + Vector3(0, 0.075, 0) + out * 0.018, Vector3.UP * 0.8 + out, out, 0.075, 0.03, [gold, pale], null, {"shape": "spear", "rows": 3, "ridge": 0.3, "bend": Vector3(0, 0.45, 0) - out * 0.35})
