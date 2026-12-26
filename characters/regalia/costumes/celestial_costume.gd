extends RefCounted
## ชุดเทวดาแสงดาว: an angel of the stars. A white robe that falls into the blue of dawn, stars
## of gold sewn along its hem; feathers in rows round the shoulders; a compass star on the
## brow and one ring of sun behind the head; two great white wings on arms of pale gold.
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")
const M := preload("res://characters/regalia/mage_regalia.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY
const HEAD := Vector3(0, 0.208, 0.0)
const BROW := Vector2(0.192, 0.186)

const PALETTE := {"metal": Color("f2ca72"), "edge": Color("fff0c4"), "cloth": Color("fcfbff"), "gem": Color("3fa4ff"), "dark": Color("3c56ae"), "light": Color("bfe0ff"),
	"sky": Color("a3c8f6"), "dusk": Color("b6acee"), "dawn": Color("7f9ce8")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "celestial"


static func _dye(p: Dictionary) -> Dictionary:
	var g := GearFinish
	return {"metal": p.metal, "edge": p.edge, "gem": p.gem, "white": g.satin(p.cloth), "sky": g.satin(p.sky), "dusk": g.satin(p.dusk),
		"night": g.brocade(p.dark), "pearl": g.pearl(Color("ffffff")), "down": Color("fbfcff"), "shade": Color("bdb9f0"),
		"blue": Color("a9cffa"), "tip": Color("ffffff"),
		# The wings are light more than feather.
		"ray": g.gem(Color("c9d6f0")), "dusk_ray": g.gem(Color("9a97e2")), "sky_ray": g.gem(Color("86b6f4")), "end": g.gem(Color("e2ecfc"))}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var q := _dye(p)
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _pauldron(b, q, side)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"shoe": F.shoe(b, side, q.pearl, q.white, q.metal, {"toe": 0.008, "sole": Color("8f9fd0")})
		"back": _wings(b, q)


## The sign of the costume: a star of eight rays, four of them long, a blue stone in it.
static func _star(b: Dictionary, q: Dictionary, at: Vector3, basis: Basis, r: float, tall := 1.0) -> void:
	Weaver.star(b, at, basis, r, 8, q.metal, false, 0.36, 0.24, 1.55, tall)
	R.stone(b, at + basis.z * r * 0.16, basis, Vector3(r * 0.62, r * 0.62, r * 0.36), q.gem, q.edge, "oval", 8)


# --- The robe ------------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var c := Vector3(0, 0, -0.006)
	var front := R.cut(c, [Vector4(0.094, 0.084, 0.078, 0.004), Vector4(0.05, 0.12, 0.102, 0.002), Vector4(-0.03, 0.132, 0.113, 0), Vector4(-0.125, 0.136, 0.116, 0)], -104.0, 104.0, 18, 0.0045)
	R.cloth(b, front, [[0.0, q.white], [1.0, q.white]], 26, 3, null, 0.26)
	var back := R.cut(c, [Vector4(0.112, 0.09, 0.088, 0), Vector4(0.076, 0.158, 0.13, 0), Vector4(0.0, 0.162, 0.136, 0), Vector4(-0.125, 0.14, 0.12, 0)], 92.0, 268.0, 18, 0.005)
	R.cloth(b, back, [[0.0, q.white], [1.0, q.white]], 20, 3, null, 0.26)
	# Bands of gold and blue that cross on the breast, under the star.
	for s: float in [-1.0, 1.0]:
		for e in [[[Vector3(0.084, 0.094, 0.062), Vector3(0.06, 0.044, 0.114), Vector3(0.026, 0.0, 0.127), Vector3(0.0, -0.028, 0.128)], 0.0125], [[Vector3(0.0, -0.03, 0.128), Vector3(0.056, -0.072, 0.123), Vector3(0.104, -0.112, 0.094)], 0.0105]]:
			var path := Tailor.curve((e[0] as Array).map(func(v: Vector3) -> Vector3: return Vector3(v.x * s, v.y, v.z)), 3)
			R.strap(b, path, path.map(func(v: Vector3) -> Vector3: return Vector3(v.x * 2.0, 0.06, 1.0)), path.map(func(_v: Vector3) -> float: return e[1]), 0.006, q.metal, q.night, false)
	_star(b, q, Vector3(0, -0.026, 0.139), Basis(Vector3.RIGHT, -0.06), 0.05)
	# Three rows of feathers round the shoulders, open at the throat.
	for row in [[0.05, 0.128, 0.108, 13, 0.135, 0.082, 30.0, q.shade, q.tip], [0.077, 0.108, 0.094, 12, 0.105, 0.074, 42.0, q.blue, q.down], [0.1, 0.086, 0.078, 10, 0.076, 0.064, 56.0, q.shade, q.down]]:
		C.plumage(b, c, I, [[row[0], row[1], row[2], row[3], row[4], row[5]]], [row[7], q.down, q.down], row[8], 34.0, 326.0, row[6], 0.0, 0.012)
	R.band(b, Vector3(0, 0.104, -0.01), I, Vector2(0.074, 0.069), [[0.011, 0.0], [0.0, 0.009], [-0.011, 0.0]], [q.metal, q.edge, q.metal], 18)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var under := M._skirt(0.216, Vector2(0.226, 0.214), 12.0, 14, 0.009, Callable(), -0.006)
	R.cloth(b, under, [[0.0, q.dusk], [0.7, q.dusk], [1.0, q.sky]], 28, 2)
	R.border(b, under, 0.95, 1.012, q.metal, 0.005, 28)
	var hem := func(d: float) -> float: return 0.05 * pow(absf(cos(deg_to_rad(d * 3.5))), 1.5) - 0.032
	var over := M._skirt(0.196, Vector2(0.262, 0.25), 38.0, 14, 0.011, hem)
	R.cloth(b, over, [[0.0, q.white], [0.42, q.white], [0.7, q.sky], [0.7, q.night], [1.0, q.night]], 34, 4, q.sky, 0.24)
	R.border(b, over, 0.95, 1.02, q.metal, 0.007, 34)
	R.border(b, over, 0.685, 0.72, q.metal, 0.005, 34)
	R.edges(b, over, 0.014, q.metal, 0.005, 5)
	R.band(b, Vector3(0, 0.142, -0.005), I, Vector2(0.13, 0.114), [[0.035, 0.0], [-0.04, 0.004]], [q.white, q.white], 16)
	# The panel before the knees, a star falling on it.
	var turn := Basis(Vector3.RIGHT, deg_to_rad(-19.0))
	var root := Vector3(0, 0.086, 0.126)
	R.petal(b, root, turn, 0.25, 0.115, "point", q.metal, [q.white, q.sky, q.night], 0.012, 0.1, 0.0, 0.0, 6, 0.13, q.dusk)
	_star(b, q, root + turn * Vector3(0, -0.15, 0.018), turn, 0.021, 1.25)
	# The girdle and its star.
	var top := Vector3(0, 0.092, -0.005)
	R.girdle(b, top, I, Vector2(0.141, 0.123), 0.046, q.metal, q.night, 24, 0.011)
	for deg: float in [-78.0, -52.0, -27.0, 27.0, 52.0, 78.0, 180.0]:
		var a := deg_to_rad(deg)
		R.stone(b, top + Vector3(sin(a) * 0.15, 0, cos(a) * 0.132), R.turned(deg), Vector3(0.019, 0.019, 0.011), q.pearl if absf(deg) != 52.0 else q.gem, q.metal, "oval", 7)
	_star(b, q, top + Vector3(0, 0, 0.15), I, 0.035)


# --- Shoulders -----------------------------------------------------------------------------

static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var at := Vector3(side * 0.012, 0.01, 0.0)
	var w := M._sleeve(b, {"metal": q.metal}, side, 0.088, 0.17, 0.05, [[0.0, q.white], [0.5, q.white], [0.72, q.sky], [0.72, q.night], [1.0, q.night]], q.dusk, 0.006, 6, 22, 0.1)
	R.border(b, w, 0.69, 0.74, q.metal, 0.004, 22)
	# Feathers over feathers, falling out over the arm.
	for row in [[0.012, 0.05, 6, 0.17, 0.094, 26.0, q.shade, q.metal], [0.034, 0.042, 6, 0.122, 0.082, 38.0, q.blue, null], [0.054, 0.032, 5, 0.084, 0.07, 52.0, q.shade, null]]:
		var n: int = row[2]
		for k in n:
			var deg := side * 90.0 + lerpf(-112.0, 112.0, (k + 0.5) / n)
			var mid := 1.0 - 0.22 * absf(k - (n - 1) * 0.5) / (n * 0.5)
			var turn := R.turned(deg, -float(row[5]))
			var from := at + R.turned(deg) * Vector3(0, 0, row[1]) + Vector3(side * 0.006, row[0], 0)
			if row[7] is Color:
				K.blade(b, from, -turn.y, turn.z, float(row[3]) * mid, row[4], [row[6], q.down], row[7], {"shape": "feather", "rows": 4, "bend": turn.z * -0.12, "ridge": 0.1, "edge": 0.0055})
			else:
				C.feather(b, from, turn, float(row[3]) * mid, row[4], [row[6], q.down, q.down], q.tip, -0.012)
	var up := Basis(Vector3.UP, side * 0.55) * Basis(Vector3.RIGHT, -0.75)
	_star(b, q, at + Vector3(side * 0.03, 0.082, 0.042), up, 0.034)


# --- The star on the brow and the ring of sun ---------------------------------------------

static func _helm(b: Dictionary, q: Dictionary) -> void:
	var t := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	R.girdle(b, HEAD, t, BROW, 0.03, q.metal, q.night, 24, 0.009)
	_star(b, q, HEAD + t * Vector3(0, 0.046, BROW.y + 0.014), t, 0.056, 1.5)
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var deg := s * [21.0, 39.0, 58.0][k] as float
			R.leaf(b, HEAD + t * R.turned(deg) * Vector3(0, 0.008, 0.194), t * R.turned(deg, -7.0) * R.spun(s * 12.0), [0.115, 0.09, 0.066][k], 0.032, "leaf", q.metal, [q.sky, q.white], 0.0, 0.2, 0.0, 0.0, 3, 0.24, q.metal)
			R.stone(b, HEAD + t * R.turned(deg) * Vector3(0, 0.0, 0.203), t * R.turned(deg), Vector3(0.016, 0.016, 0.01), q.gem if k == 1 else q.pearl, null, "oval", 6)
		# A folded wing over each ear, lying along the hair.
		for k in 4:
			var way := Vector3(s * (0.3 - 0.03 * k), 0.95 - 0.34 * k, -0.62 - 0.1 * k)
			K.blade(b, HEAD + Vector3(s * 0.208, -0.012 - 0.012 * k, 0.03 - 0.012 * k), way, Vector3(s, 0.12, 0.34), [0.19, 0.185, 0.16, 0.12][k], 0.056, [q.dusk_ray, q.ray, q.end], q.metal, {"shape": "feather", "rows": 4, "bend": Vector3(s * 0.05, 0.1, -0.12), "edge": 0.0035})
		R.stone(b, HEAD + Vector3(s * 0.222, -0.008, 0.032), R.turned(s * 72.0), Vector3(0.032, 0.032, 0.018), q.gem, q.metal, "oval", 8)
	_halo(b, q, HEAD + Vector3(0, -0.05, -0.225), Basis(Vector3.RIGHT, deg_to_rad(-5.0)))


## One ring behind the crown of the head, open below so that it never crosses the nape; the
## rays of the sun stand on it, a star between every two.
static func _halo(b: Dictionary, q: Dictionary, hub: Vector3, turn: Basis) -> void:
	var r := 0.335
	R.ring(b, hub, turn, r, 0.0165, 0.014, q.metal, q.down, true, 30, -104.0, 104.0)
	for k in 11:
		var deg := (k - 5) * 19.0
		var way := turn * R.spun(deg)
		var tall: float = [0.2, 0.1, 0.17, 0.09, 0.14, 0.08][absi(k - 5)]
		if k != 5:
			K.blade(b, hub + way * Vector3(0, r + 0.004, 0), way.y, turn.z, tall, 0.046, [q.metal, q.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.3})
	_star(b, q, hub + turn * Vector3(0, r + 0.012, 0.0), turn, 0.074, 1.35)
	_star(b, q, hub + turn * Vector3(0, r + 0.012, -0.004), turn * Basis(Vector3.UP, PI), 0.05)
	for s: float in [-1.0, 1.0]:
		Weaver.star(b, hub + turn * R.spun(s * 104.0) * Vector3(0, r, 0), turn, 0.038, 8, q.edge, false, 0.36, 0.3, 1.4)


# --- Feet ----------------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var c := Vector3(0, 0, -0.008)
	var leg := R.cut(c, [Vector4(0.012, 0.062, 0.064, 0), Vector4(-0.04, 0.058, 0.062, 0), Vector4(-0.098, 0.058, 0.064, 0.002)])
	R.cloth(b, leg, [[0.0, q.white], [0.55, q.white], [1.0, q.sky]], 14, 2, null, 0.0)
	R.band(b, c + Vector3(0, 0.006, 0), I, Vector2(0.063, 0.065), [[0.012, 0.0], [0.0, 0.009], [-0.012, 0.0]], [q.metal, q.edge, q.metal], 16)
	R.band(b, c + Vector3(0, -0.092, 0.002), I, Vector2(0.059, 0.065), [[0.009, 0.0], [0.0, 0.007], [-0.009, 0.0]], [q.metal, q.edge, q.metal], 16)
	_star(b, q, c + Vector3(0, 0.0, 0.072), I, 0.024, 1.2)
	# A little wing on either side of the ankle.
	for s: float in [-1.0, 1.0]:
		for k in 3:
			K.blade(b, c + Vector3(s * 0.066, -0.078 + 0.008 * k, 0.012), Vector3(s * 0.38, [0.9, 0.62, 0.3][k], [-0.45, -0.7, -0.9][k]), Vector3(s, 0.1, 0.2), [0.09, 0.085, 0.07][k], 0.034, [q.dusk_ray, q.ray, q.end], null, {"shape": "feather", "rows": 3, "ridge": 0.2})


# --- The wings -----------------------------------------------------------------------------

## Two wings half raised: the flight feathers fan from the wrist, white falling to a gold edge,
## with the lesser rows over them before and behind; an arm of pale gold, a star at the wrist.
static func _wings(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var x := Vector3(s * 0.915, 0.0, -0.4).normalized()
		var y := Vector3(0, 0.975, -0.22).normalized()
		var z := x.cross(y).normalized() * s
		var root := Vector3(s * 0.05, 0.035, -0.158)
		var spot := func(v: Vector3) -> Vector3: return root + x * v.x + y * v.y + z * v.z
		var arm := Tailor.curve([Vector3(0, 0, 0), Vector3(0.09, 0.125, 0), Vector3(0.21, 0.235, 0), Vector3(0.33, 0.275, 0), Vector3(0.42, 0.22, 0)], 4)
		# [how many, from, to along the arm, the turn of the first and the last (0 out, 90 up),
		#  the length near the body, at the wrist, at the tip, width, before / behind, ramp, rim]
		var rows := [
			[11, 0.2, 1.0, -96.0, 34.0, 0.2, 0.4, 0.44, 0.09, 0.0, [q.dusk_ray, q.ray, q.ray, q.end], q.metal],
			[9, 0.12, 0.96, -92.0, 30.0, 0.15, 0.27, 0.29, 0.08, 0.014, [q.sky_ray, q.ray, q.ray], null],
			[8, 0.08, 0.92, -84.0, 34.0, 0.11, 0.17, 0.18, 0.07, 0.026, [q.dusk_ray, q.ray], null],
			[7, 0.05, 0.9, -74.0, 44.0, 0.08, 0.1, 0.1, 0.058, 0.036, [q.sky_ray, q.ray], null]]
		for row: Array in rows:
			for face: float in ([0.0] if row[9] == 0.0 else [1.0, -1.0]):
				for k in int(row[0]):
					var u := float(k) / (int(row[0]) - 1)
					var f := lerpf(row[1], row[2], pow(u, 0.85)) * (arm.size() - 1)
					var i := mini(int(f), arm.size() - 2)
					var at: Vector3 = (arm[i] as Vector3).lerp(arm[i + 1], f - i)
					var a := deg_to_rad(lerpf(row[3], row[4], pow(u, 1.25)))
					var long := lerpf(row[5], row[6], u / 0.6) if u < 0.6 else lerpf(row[6], row[7], (u - 0.6) / 0.4)
					var way: Vector3 = x * cos(a) + y * sin(a)
					var root_at: Vector3 = spot.call(at + Vector3(0, 0, face * float(row[9]) + 0.0025 * (k % 2)))
					if row[11] is Color:
						K.blade(b, root_at, way, z, long, row[8], row[10], row[11], {"shape": "feather", "rows": 5, "bend": y * 0.1 * cos(a) + z * 0.14, "ridge": 0.1, "edge": 0.005})
					else:
						var out: Vector3 = z * face
						C.feather(b, root_at, Basis(out.cross(way).normalized(), -way, out), long, row[8], row[10], q.end, 0.02 + 0.1 * long * face)
		var line := arm.map(func(v: Vector3) -> Vector3: return spot.call(v + Vector3(0, 0.004, 0)))
		K.tube(b, line, range(line.size()).map(func(i: int) -> float: return 0.019 - 0.009 * i / line.size()), [q.metal, q.edge, q.metal], 7)
		for face: float in [1.0, -1.0]:
			_star(b, q, spot.call(Vector3(0.3, 0.27, face * 0.028)), Basis(x * s * face, y, z * face), 0.045)
	_star(b, q, Vector3(0, 0.03, -0.17), Basis(Vector3.UP, PI), 0.062)
