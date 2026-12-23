extends RefCounted
## The shaman's spirit lanterns (Arsenal: the hand at the origin, +Y up the shaft; the lamp
## hangs from the crook at LAMP), each the kin of its regalia: a paper lamp on a sapling, an
## ember caged under a ram's horn, the fox shrine, the stag's antler; then the living bud,
## the wolf that carries ice, the elk's sun, the raven's cage; the oracle's shrine lamp, fox
## fire under a silver moon, a dragon that holds its pearl in its jaws, the moon in the
## clouds, heaven's moon over jade, and the Naga King reared above the ocean's pearl. In the
## lamps burns a spirit that is awake: it has eyes.

const R := preload("res://characters/regalia/robe_kit.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const Shaman := preload("res://characters/regalia/summoner_regalia.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const LAMP := Vector3(-0.6, 0.85, 0)
const HOOK := Vector3(-0.6, 1.24, 0)
const FACE := Basis.IDENTITY
## What looks ahead, looks this way: carried, the staff leans its lamp out before the bearer.
const WARD := Basis(Vector3(0.446, 0, 0.895), Vector3.UP, Vector3(-0.895, 0, 0.446))
## The arm that carries the lamp stands 12 degrees off the way the bearer looks, outward: the
## lamp hangs beside the face, never before it.
const SWING := Transform3D(Vector3(0.9781, 0, 0.2079), Vector3(0, 1, 0), Vector3(-0.2079, 0, 0.9781), Vector3.ZERO)


static func draw(to: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var b := StarGearArt._builder()
	b["motif"] = to.get("motif", "")
	_staff(b, Shaman.dress(p, rank), rank)
	R.K.add(to, b, SWING)


static func _staff(b: Dictionary, q: Dictionary, rank: int) -> void:
	if rank == Regalia.DRAGON:
		_dragon(b, q)
		return
	match int(q.g):
		Shaman.TWIG: _sapling(b, q, rank - Regalia.PLAIN)
		Shaman.RAM: _ram(b, q)
		Shaman.FOX: _fox(b, q)
		Shaman.STAG: _stag(b, q)
		Shaman.GROVE: _grove(b, q)
		Shaman.WOLF: _wolf(b, q)
		Shaman.ELK: _elk(b, q)
		Shaman.RAVEN: _raven(b, q)
		Shaman.ORACLE: _oracle(b, q)
		Shaman.SPECTRE: _spectre(b, q)
		Shaman.MIST: _mist(b, q)
		Shaman.MOONSTAG: _moonstag(b, q)
		Shaman.NAGA: _naga(b, q)


# --- Pieces ---------------------------------------------------------------------------

## The shaft: lacquer between metal rings, a grip bound in cloth, a spike below.
static func _shaft(b: Dictionary, q: Dictionary, lacquer: Color, metal: Color, top := 1.08) -> void:
	var g: int = q.g
	var w := 0.044 + 0.0012 * g
	var grip: Color = GearFinish.tag(q.second if g != Shaman.MOONSTAG else q.deep, GearFinish.CLOTH)
	var rows := [[top, w * 0.9, metal], [top - 0.03, w * 1.5, metal], [top - 0.1, w * 1.5, metal], [top - 0.13, w * 0.95, metal], [top - 0.13, w * 0.92, lacquer], [0.66, w, lacquer], [0.66, w * 1.3, metal], [0.6, w * 1.3, metal], [0.6, w, lacquer], [0.24, w, lacquer], [0.24, w * 1.4, metal], [0.17, w * 1.4, metal], [0.17, w * 1.15, grip], [0.06, w * 1.28, grip], [-0.06, w * 1.15, grip], [-0.17, w * 1.2, grip],
		[-0.17, w * 1.4, metal], [-0.24, w * 1.4, metal], [-0.24, w, lacquer], [-0.62, w * 0.95, lacquer], [-0.62, w * 1.25, metal], [-0.7, w * 1.4, metal], [-0.76, w * 0.7, metal]]
	R.lathe(b, Vector3.ZERO, FACE, rows, 9)
	if g < Shaman.GROVE:
		R.lathe(b, Vector3.ZERO, FACE, [[-0.75, 0.03, metal], [-0.79, 0.042, metal], [-0.88, 0.002, metal]], 7)
	else:
		Weaver.crystal(b, Vector3(0, -0.72, 0), Basis(Vector3.BACK, PI), 0.095, 0.16, q.gem, false, 6, 0.3)


## The way over from the shaft to the lamp, a tube of [param thick] that thins to the hook.
static func _crook(b: Dictionary, thick: float, ramp: Array, rib := 0.0, sides := 8) -> Array:
	var hook := Tailor.curve([Vector3(0, 1.05, 0), Vector3(-0.015, 1.36, 0), Vector3(-0.19, 1.6, 0), Vector3(-0.45, 1.6, 0), Vector3(-0.62, 1.42, 0), HOOK], 3)
	var radii := []
	for i in hook.size():
		radii.append(lerpf(thick, 0.016, pow(float(i) / (hook.size() - 1), 1.5)) * (1.0 + rib * (i % 2)))
	R.tube(b, hook, radii, ramp, sides)
	return hook


static func _chain(b: Dictionary, metal: Color, from := HOOK, n := 2) -> void:
	for k in n:
		R.ring(b, from - Vector3(0, 0.012 + 0.042 * k, 0), Basis(Vector3.UP, 0.4 + PI * 0.5 * k), 0.026, 0.009, 0.014, metal, null, true, 8)


## The light in the lamp: a spirit of fire with side tongues and, if it is [param awake], a
## pair of dark eyes on the side the staff leans to, and behind.
static func _spirit(b: Dictionary, at: Vector3, r: float, color: Color, tall := 1.7, awake := true, ears := 0.0) -> void:
	var c := Color.from_hsv(color.h, maxf(0.55, color.s), 1.0)
	var tints := [c.darkened(0.28), c.darkened(0.06), c.lightened(0.18), c.lightened(0.45), c.lightened(0.75)]
	var path := []
	var radii := []
	for e in [[-0.92, 0.12], [-0.75, 0.6], [-0.4, 0.93], [0.0, 1.0], [0.4, 0.84], [0.78, 0.5], [1.15, 0.24], [1.0, 0.0]]:
		var y: float = e[0]
		if y == 1.0 and float(e[1]) == 0.0:
			y = tall
		path.append(at + Vector3(sin(maxf(0.0, y) * 2.0) * 0.13, y, 0) * r)
		radii.append(maxf(0.004, float(e[1]) * r))
	R.tube(b, path, radii, tints, 9, true)
	for s: float in [-1.0, 1.0]:
		if ears > 0.0:
			R.tube(b, [at + Vector3(s * 0.4, 0.5, 0) * r, at + Vector3(s * 0.66, 0.9, 0.0) * r, at + Vector3(s * 0.74, 0.95 + ears, 0.0) * r], [r * 0.4, r * 0.27, 0.003], [tints[2], tints[3], tints[4]], 6, true)
		else:
			R.tube(b, [at + Vector3(s * 0.7, -0.1, 0) * r, at + Vector3(s * 1.0, 0.3, 0.0) * r, at + Vector3(s * 0.92, 0.95, 0.0) * r], [r * 0.32, r * 0.2, 0.003], [tints[1], tints[3]], 6, true)
	if awake:
		var ink := c.darkened(0.82)
		for face in 2:
			var turn := Basis(Vector3.UP, PI * (face - 0.3))
			for s: float in [-1.0, 1.0]:
				R.stone(b, at + turn * Vector3(s * 0.34, 0.08, 0.96) * r, turn * Basis(Vector3.UP, s * 0.34) * R.spun(s * 14.0), Vector3(0.24, 0.4, 0.1) * r, ink, null, "leaf", 6)


## Bars bent round the lamp: [param line] holds Vector2(out, up) from the top down, widths
## one a point.
static func _cage(b: Dictionary, at: Vector3, n: int, line: Array, widths: Array, thick: float, rim: Color, face: Variant = null, from := 0.0) -> void:
	for k in n:
		var turn := R.turned(360.0 * k / n + from)
		var path := []
		var outs := []
		for i in line.size():
			var v: Vector2 = line[i]
			var way: Vector2 = (line[mini(i + 1, line.size() - 1)] as Vector2) - (line[maxi(i - 1, 0)] as Vector2)
			path.append(at + turn * Vector3(0, v.y, v.x))
			outs.append(turn * Vector3(0, way.x, -way.y).normalized())
		R.strap(b, path, outs, widths, thick, rim, face, true)


## A roof of [param n] sides with lifted corners, a rim of metal, a knob on top.
static func _roof(b: Dictionary, at: Vector3, r: float, high: float, n: int, tile: Color, rim: Color) -> void:
	var pts := [[], [], [], []]
	var cols := [[], [], [], []]
	for k in 2 * n + 1:
		var a := TAU * k / (2.0 * n)
		var corner := k % 2 == 0
		for e in 4:
			var u := e / 3.0
			var out := lerpf(0.1, 1.0, u) * r * (1.0 if corner else lerpf(0.97, 0.88, u))
			var up := high * pow(1.0 - u, 1.7) + (0.16 * high * u * u if corner else 0.0) * 1.8
			pts[e].append(at + Vector3(sin(a) * out, up, cos(a) * out))
			cols[e].append(tile.darkened(0.0 if corner else 0.12))
	R.sew(b, pts, cols, _round(pts, at))
	# The underside, and the gilt edge.
	var under := [[], []]
	var dark := [[], []]
	for k in 2 * n + 1:
		under[0].append(pts[3][k])
		under[1].append(at + Vector3(0, -0.01, 0) + ((pts[3][k] as Vector3) - at) * Vector3(0.3, 0, 0.3))
		dark[0].append(rim)
		dark[1].append(rim)
	R.sew(b, under, dark, [_all(Vector3.DOWN, 2 * n + 1), _all(Vector3.DOWN, 2 * n + 1)])
	var outs := []
	var widths := []
	for k in 2 * n + 1:
		outs.append((((pts[3][k] as Vector3) - at) * Vector3(1, 0, 1)).normalized() + Vector3(0, 0.4, 0))
		widths.append(r * 0.05)
	R.strap(b, pts[3], outs, widths, r * 0.05, rim, null, true)
	R.lathe(b, at + Vector3(0, high, 0), FACE, [[r * 0.34, 0.002, rim], [r * 0.18, r * 0.09, rim], [r * 0.08, r * 0.06, rim], [0.0, r * 0.15, rim], [-r * 0.06, r * 0.16, rim]], 8)


static func _round(pts: Array, at: Vector3) -> Array:
	var out := []
	for row in pts:
		var line := []
		for v: Vector3 in row:
			line.append(((v - at) * Vector3(1, 0, 1)).normalized() * 0.7 + Vector3.UP)
		out.append(line)
	return out


static func _all(v: Vector3, n: int) -> Array:
	var out := []
	for k in n:
		out.append(v)
	return out


## A plume or two tied under the neck of the staff.
static func _plumes(b: Dictionary, q: Dictionary, root: Color, tip: Color, y := 0.98, n := 3) -> void:
	for k in n:
		Shaman._plume(b, Vector3(0.05, y, 0.03 - 0.03 * k), R.spun(154.0 - 24.0 * k) * Basis(Vector3.UP, 0.3), 0.36 - 0.05 * k, 0.1, GearFinish.feather(root), GearFinish.feather(tip), q.metal, 0.02, 0.02)


# --- The plain staffs ------------------------------------------------------------------

## Lv.1-30: a sapling still in leaf, a round paper lantern on it.
static func _sapling(b: Dictionary, q: Dictionary, t: int) -> void:
	var wood := [Color("7c5433"), Color("6e4a2e"), Color("5e4230")][clampi(t, 0, 2)] as Color
	var path := Tailor.curve([Vector3(0.02, -0.85, 0), Vector3(-0.02, -0.4, 0.01), Vector3(0, 0, 0), Vector3(0.025, 0.55, -0.01), Vector3(-0.015, 1.05, 0), Vector3(0.02, 1.38, 0), Vector3(-0.17, 1.62, 0), Vector3(-0.44, 1.6, 0), Vector3(-0.62, 1.42, 0), HOOK], 3)
	var radii := []
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append(lerpf(0.055, 0.014, pow(u, 2.0)) * (1.0 + 0.12 * sin(u * 41.0)))
	R.tube(b, path, radii, [wood.darkened(0.3), wood, wood.lightened(0.12)], 8)
	R.tube(b, Tailor.curve([Vector3(-0.01, 1.2, 0), Vector3(0.12, 1.4, 0.01), Vector3(0.13, 1.6, 0)], 2), [0.034, 0.03, 0.024, 0.016, 0.004], [wood, wood.lightened(0.1)], 6)
	for k in 4 + t:
		var at := [Vector3(0.13, 1.56, 0), Vector3(-0.12, 1.56, 0.02), Vector3(-0.4, 1.61, 0.02), Vector3(0.1, 1.4, 0.02), Vector3(-0.58, 1.48, 0.02), Vector3(0.02, 0.8, 0.03)][k] as Vector3
		R.leaf(b, at, R.spun([14.0, -20.0, -52.0, 76.0, -96.0, 60.0][k]), 0.2, 0.1, "leaf", Color("3f7a3c"), [Color("5fa548"), Color("a4d060")], 0.02, 0.2, 0.0, 0.006, 4, 0.12, Color("4f9040"))
	for y: float in [-0.17, 0.17]:
		R.lathe(b, Vector3(0, y, 0), FACE, [[0.028, 0.054, q.metal], [0.016, 0.068, q.metal], [-0.016, 0.068, q.metal], [-0.028, 0.054, q.metal]], 8)
	R.lathe(b, Vector3.ZERO, FACE, [[0.14, 0.06, q.second], [0.07, 0.068, q.second], [0.0, 0.06, q.second], [-0.07, 0.068, q.second], [-0.14, 0.06, q.second]], 8)
	_chain(b, q.metal)
	# The lamp: oiled paper on three hoops.
	var paper := [Color("d8641e"), Color("ffb640"), Color("ffe08a"), Color("ffb640"), Color("d8641e")]
	R.ball(b, LAMP, 0.27, paper, 12, 8, FACE, 0.86, true)
	for y: float in [-0.11, 0.0, 0.11]:
		var r := 0.275 * sqrt(1.0 - pow(y / 0.235, 2.0) * 0.9)
		R.band(b, LAMP + Vector3(0, y, 0), FACE, Vector2(r, r), [[0.009, -0.004], [0.0, 0.008], [-0.009, -0.004]], [wood, wood, wood], 14)
	for s: float in [-1.0, 1.0]:
		R.lathe(b, LAMP + Vector3(0, s * 0.225, 0), FACE, [[0.045, 0.06, wood], [0.03, 0.12, wood.darkened(0.1)], [-0.03, 0.12, wood.darkened(0.1)], [-0.045, 0.06, wood]], 9)
	R.tassel(b, LAMP + Vector3(0, -0.27, 0), 0.2, q.second if t < 2 else q.main, q.metal)


## Lv.40-60: a ram's horn, ringed in bronze, an ember caged under it.
static func _ram(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, Color("5a3626"), q.metal)
	var line := Tailor.curve([Vector3(0.1, 1.32, 0), Vector3(0.0, 1.13, 0), Vector3(-0.0, 1.38, 0), Vector3(-0.19, 1.63, 0), Vector3(-0.47, 1.61, 0), Vector3(-0.64, 1.42, 0), Vector3(-0.57, 1.25, 0), Vector3(-0.44, 1.29, 0), Vector3(-0.46, 1.4, 0)], 3).slice(3)
	var radii := []
	for i in line.size():
		radii.append(0.074 * pow(1.0 - float(i) / line.size(), 0.72) * (1.0 + 0.09 * (i % 2)))
	R.tube(b, line, radii, [(q.bone as Color).darkened(0.45), (q.bone as Color).darkened(0.12), q.bone, (q.bone as Color).lightened(0.3)], 9)
	R.lathe(b, Vector3(0.0, 1.1, 0), FACE, [[0.09, 0.076, q.metal], [0.06, 0.1, q.metal], [0.0, 0.1, q.metal], [-0.05, 0.05, q.metal]], 10)
	R.fur(b, Vector3(0, 1.0, 0), Vector2(0.05, 0.05), 8, -180.0, 180.0, 16.0, 0.17, 0.08, q.fur, q.tip)
	_chain(b, q.metal)
	_spirit(b, LAMP + Vector3(0, -0.06, 0), 0.155, q.gem, 1.6, false)
	_cage(b, LAMP, 5, [Vector2(0.05, 0.3), Vector2(0.2, 0.2), Vector2(0.262, 0.0), Vector2(0.21, -0.18), Vector2(0.1, -0.26)], [0.02, 0.028, 0.032, 0.03, 0.022], 0.024, q.metal)
	R.lathe(b, LAMP + Vector3(0, 0.27, 0), FACE, [[0.08, 0.02, q.metal], [0.06, 0.05, q.metal], [0.03, 0.06, q.metal], [0.0, 0.15, q.metal], [-0.03, 0.16, q.metal], [-0.03, 0.0, q.metal]], 10)
	R.lathe(b, LAMP + Vector3(0, -0.22, 0), FACE, [[0.05, 0.0, q.metal], [0.05, 0.2, q.metal], [0.02, 0.2, q.metal], [-0.05, 0.1, q.metal], [-0.08, 0.03, q.metal], [-0.14, 0.002, q.metal]], 10)
	for s: float in [-1.0, 1.0]:
		R.tube(b, Tailor.curve([LAMP + Vector3(s * 0.13, 0.28, 0), LAMP + Vector3(s * 0.27, 0.31, 0), LAMP + Vector3(s * 0.33, 0.44, 0)], 2), [0.03, 0.028, 0.022, 0.013, 0.002], [q.bone, q.bone], 6)


## Lv.70-90: the fox shrine: a six-cornered lamp with a sweeping roof, the mask on the neck.
static func _fox(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, GearFinish.satin(Color("6e2a1c")), q.metal)
	var hook := _crook(b, 0.058, [q.second, q.second, q.metal])
	_swirl(b, q, hook)
	_chain(b, q.metal)
	_lamp_house(b, q, 6, 0.23, GearFinish.satin(q.main), q.metal)
	_spirit(b, LAMP + Vector3(0, -0.02, 0), 0.13, q.gem, 1.4)
	R.mask(b, WARD * Vector3(0.0, 1.08, 0.075), WARD * Basis(Vector3.RIGHT, -0.12), 0.15, GearFinish.pearl(Color("fbf6ea")), q.second, q.metal, q.gem)
	_plumes(b, q, q.second, q.pale, 0.96, 3)
	R.tassel(b, LAMP + Vector3(0, -0.32, 0), 0.24, q.second, q.metal)


## A curl of metal in the bend of the crook.
static func _swirl(b: Dictionary, q: Dictionary, _hook: Array) -> void:
	R.scroll(b, Vector3(-0.16, 1.37, 0), FACE, 0.12, 1.4, 0.026, 0.03, q.metal, null, 40.0, 1.0, true, 14)
	R.lathe(b, HOOK + Vector3(0.0, 0.06, 0), FACE, [[0.04, 0.02, q.metal], [0.02, 0.036, q.metal], [-0.03, 0.036, q.metal], [-0.05, 0.016, q.metal]], 7)


## A shrine lamp of [param n] sides: posts, a railed floor and the roof; its light shows
## through the open sides.
static func _lamp_house(b: Dictionary, q: Dictionary, n: int, r: float, tile: Color, rim: Color, roofs := 1) -> void:
	for k in n:
		var turn := R.turned(360.0 * k / n)
		R.strap(b, [LAMP + turn * Vector3(0, 0.2, r), LAMP + turn * Vector3(0, -0.21, r)], turn.z, [0.016, 0.016], 0.024, rim, null, true)
		# A curved bracket at either side of each post makes the windows round-headed.
		var side := R.turned(360.0 * (k + 0.5) / n)
		var half := r * tan(PI / n) * 0.98
		var deep := r * cos(PI / n)
		R.strap(b, [LAMP + side * Vector3(-half, 0.05, deep), LAMP + side * Vector3(-half * 0.62, 0.16, deep), LAMP + side * Vector3(0, 0.2, deep), LAMP + side * Vector3(half * 0.62, 0.16, deep), LAMP + side * Vector3(half, 0.05, deep)], side.z, [0.012, 0.017, 0.022, 0.017, 0.012], 0.014, rim, null, true)
		R.strap(b, [LAMP + side * Vector3(-half, -0.13, deep), LAMP + side * Vector3(half, -0.13, deep)], side.z, [0.012, 0.012], 0.014, rim, null, true)
	R.lathe(b, LAMP + Vector3(0, -0.24, 0), FACE, [[0.05, 0.0, rim], [0.05, r * 1.02, rim], [0.03, r * 1.16, rim], [0.0, r * 1.16, rim], [-0.02, r * 0.9, tile], [-0.07, r * 0.45, tile], [-0.09, 0.03, rim]], n * 2)
	for k in roofs:
		_roof(b, LAMP + Vector3(0, 0.2 + 0.125 * k, 0), (r + 0.13) * (1.0 - 0.28 * k), 0.13, n, tile, rim)


## Lv.100: the white stag's antler bends over a gourd of golden leaves.
static func _stag(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, q.deep, q.metal)
	_antler_crook(b, q, [(q.bone as Color).darkened(0.3), q.bone, q.bone, q.metal], q.metal)
	R.fur(b, Vector3(0, 1.0, 0), Vector2(0.05, 0.05), 9, -180.0, 180.0, 18.0, 0.19, 0.085, q.fur, q.tip)
	_chain(b, q.metal)
	_spirit(b, LAMP + Vector3(0, -0.05, 0), 0.15, q.gem)
	_petal_lamp(b, q, 6, q.metal, [q.metal, q.metal])
	R.tassel(b, LAMP + Vector3(0, -0.3, 0), 0.24, q.second, q.metal)


## An antler for a crook, its tines climbing the bend.
static func _antler_crook(b: Dictionary, q: Dictionary, ramp: Array, tip: Color, size := 1.0) -> Array:
	var hook := _crook(b, 0.066, ramp, 0.0, 9)
	for e in [[2, Vector3(0.8, 0.7, 0), 0.24], [5, Vector3(0.45, 1.0, 0), 0.34], [8, Vector3(0.0, 1.0, 0), 0.32], [11, Vector3(-0.75, 0.85, 0), 0.24]]:
		var at: Vector3 = hook[e[0]]
		var way := (e[1] as Vector3).normalized()
		var long: float = float(e[2]) * size
		var bend := Vector3(-0.35 if way.x >= 0.0 else 0.3, 0.5, 0) * long * 0.5
		R.tube(b, Tailor.curve([at, at + way * long * 0.5, at + way * long * 0.85 + bend], 2), [0.044, 0.042, 0.036, 0.024, 0.003], [ramp[1], ramp[2], tip], 7)
	R.lathe(b, Vector3(0, 1.08, 0), FACE, [[0.09, 0.066, q.metal], [0.06, 0.092, q.metal], [0.0, 0.092, q.metal], [-0.05, 0.05, q.metal]], 10)
	return hook


## A lamp of leaves: [param n] bars shaped like petals that open round the light, a cap of
## leaves and a cup beneath.
static func _petal_lamp(b: Dictionary, q: Dictionary, n: int, rim: Color, field: Array, r := 0.235) -> void:
	_cage(b, LAMP, n, [Vector2(0.06, 0.3), Vector2(r * 0.8, 0.2), Vector2(r * 1.08, 0.0), Vector2(r * 0.85, -0.17), Vector2(0.1, -0.25)], [0.012, 0.022, 0.03, 0.026, 0.014], 0.02, rim)
	for k in n:
		var turn := R.turned(360.0 * (k + 0.5) / n)
		R.leaf(b, LAMP + turn * Vector3(0, -0.27, 0.05), turn * Basis(Vector3.RIGHT, 0.95), 0.27, 0.17, "leaf", rim, field, -0.08, 0.2, 0.0, 0.0, 4, 0.2, field[0])
		R.petal(b, LAMP + turn * Vector3(0, 0.29, 0.03), turn * Basis(Vector3.RIGHT, -0.95), 0.2, 0.15, "leaf", rim, field, 0.03, 0.2, 0.0, 0.0, 3, 0.22)
	R.lathe(b, LAMP + Vector3(0, 0.29, 0), FACE, [[0.09, 0.012, rim], [0.06, 0.04, rim], [0.03, 0.03, rim], [0.0, 0.07, rim]], 8)
	R.lathe(b, LAMP + Vector3(0, -0.25, 0), FACE, [[0.02, 0.09, rim], [-0.02, 0.1, rim], [-0.06, 0.03, rim], [-0.12, 0.002, rim]], 8)


# --- The star staves -------------------------------------------------------------------

## ★50: a living bough, its lamp a bud about to open.
static func _grove(b: Dictionary, q: Dictionary) -> void:
	var green := [GearFinish.satin(Color("1f7a3c")), GearFinish.satin(Color("9ad04a"))]
	_shaft(b, q, q.bone, q.metal)
	var hook := _antler_crook(b, q, [(q.bone as Color).darkened(0.35), q.bone, (q.bone as Color).lightened(0.15), q.bone], q.metal, 0.9)
	for k in 6:
		var at: Vector3 = hook[[3, 6, 7, 9, 10, 13][k]]
		R.leaf(b, at, R.spun([64.0, -48.0, 34.0, -30.0, 20.0, -84.0][k]) * Basis(Vector3.UP, 0.3 * (1.0 if k % 2 == 0 else -1.0)), 0.21 - 0.01 * k, 0.12, "leaf", q.metal if k % 2 == 0 else green[0], green, 0.03, 0.2, 0.0, 0.008, 4, 0.14, green[0])
	Shaman._blossom(b, (hook[5] as Vector3) + Vector3(-0.02, -0.02, 0.07), Basis(Vector3.UP, -0.2), 0.105, q)
	Shaman._blossom(b, (hook[5] as Vector3) + Vector3(-0.02, -0.02, -0.07), Basis(Vector3.UP, PI + 0.2), 0.105, q)
	_chain(b, q.metal)
	_spirit(b, LAMP + Vector3(0, 0.0, 0), 0.155, q.gem, 1.6)
	for k in 5:
		var turn := R.turned(72.0 * k + 36.0)
		R.leaf(b, LAMP + turn * Vector3(0, -0.3, 0.05), turn * Basis(Vector3.RIGHT, 0.52), 0.48, 0.27, "leaf", q.metal, green, -0.17, 0.2, 0.0, 0.012, 5, 0.14, green[0])
		R.petal(b, LAMP + turn * R.turned(36.0) * Vector3(0, 0.34, 0.02), turn * R.turned(36.0) * Basis(Vector3.RIGHT, -1.0), 0.26, 0.17, "leaf", q.metal, green, 0.05, 0.2, 0.0, 0.008, 4, 0.16)
	R.lathe(b, LAMP + Vector3(0, 0.33, 0), FACE, [[0.07, 0.012, q.metal], [0.045, 0.036, q.metal], [0.0, 0.055, q.metal]], 8)
	R.lathe(b, LAMP + Vector3(0, -0.29, 0), FACE, [[0.05, 0.05, q.metal], [0.0, 0.08, q.metal], [-0.04, 0.03, q.metal]], 8)
	R.drop(b, LAMP + Vector3(0, -0.32, 0), 0.13, q.gem, q.metal)


## A beast's head for the end of a crook, looking along the basis' +z: "wolf" or "raven".
static func _beast(b: Dictionary, at: Vector3, basis: Basis, s: float, kind: String, q: Dictionary) -> void:
	var coat: Color = q.tip if kind == "wolf" else q.fur
	if kind == "wolf":
		D.hull(b, at, basis, [[-0.7, 0.44, 0.42, 0.06, -0.36], [-0.15, 0.56, 0.5, 0.08, -0.36], [0.28, 0.36, 0.3, 0.02, -0.28], [0.8, 0.25, 0.17, -0.02, -0.24], [1.06, 0.15, 0.06, -0.06, -0.18], [1.12, 0.02, 0.0, -0.06, -0.1]], s, coat, coat)
		R.stone(b, at + basis * Vector3(0, 0.06, 1.1) * s, basis, Vector3(0.2, 0.16, 0.1) * s, Color("1c2436"), null, "oval", 6)
		for e: float in [-1.0, 1.0]:
			R.leaf(b, at + basis * Vector3(e * 0.32, 0.36, -0.2) * s, basis * R.spun(e * 18.0), 0.7 * s, 0.4 * s, "point", coat, [q.main, q.second], -0.06, 0.2, 0.0, 0.0, 3, 0.22, q.fur)
			R.lock(b, at + basis * Vector3(e * 0.4, 0.1, -0.3) * s, basis * Basis(Vector3.UP, e * 1.1) * R.spun(e * -60.0), 0.75 * s, 0.4 * s, q.fur, q.tip, 0.04)
	else:
		D.hull(b, at, basis, [[-0.7, 0.4, 0.4, 0.06, -0.36], [-0.15, 0.48, 0.48, 0.06, -0.34], [0.28, 0.3, 0.32, 0.0, -0.24]], s, coat, coat)
		D.hull(b, at, basis, [[0.24, 0.27, 0.27, 0.0, -0.22], [0.66, 0.18, 0.2, -0.04, -0.2], [1.05, 0.1, 0.02, -0.16, -0.28], [1.24, 0.02, -0.2, -0.28, -0.36]], s, q.metal, q.metal)
		for k in 3:
			Shaman._plume(b, at + basis * Vector3(0, 0.3, -0.16 - 0.16 * k) * s, basis * Basis(Vector3.RIGHT, -0.7 - 0.35 * k), (0.95 - 0.1 * k) * s, 0.34 * s, q.fur, q.tip, q.metal, -0.03)
	for e: float in [-1.0, 1.0]:
		R.stone(b, at + basis * Vector3(e * 0.4, 0.2, 0.18) * s, basis * Basis(Vector3.UP, e * 1.0) * R.spun(e * 40.0), Vector3(0.18, 0.28, 0.1) * s, q.gem, q.metal, "leaf", 6)


## ★100: a silver wolf leans out of the shaft with a lamp of ice in its jaws.
static func _wolf(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, q.main, q.steel)
	_crook(b, 0.066, [q.steel, q.steel, q.main, q.tip], 0.0, 9)
	R.lathe(b, Vector3(0, 1.08, 0), FACE, [[0.09, 0.066, q.metal], [0.06, 0.092, q.metal], [0.0, 0.092, q.metal], [-0.05, 0.05, q.metal]], 10)
	_beast(b, Vector3(-0.53, 1.5, 0), Basis(Vector3(0, 0, 1), Vector3(-0.62, 0.78, 0), Vector3(-0.78, -0.62, 0)), 0.17, "wolf", q)
	# The mane is ice.
	for e in [[Vector3(0.03, 1.32, 0), -62.0, 0.2], [Vector3(-0.02, 1.48, 0), -36.0, 0.27], [Vector3(-0.16, 1.61, 0), -12.0, 0.3], [Vector3(-0.33, 1.65, 0), 12.0, 0.22]]:
		Weaver.crystal(b, e[0], R.spun(-float(e[1])), 0.09, e[2], q.gem if float(e[2]) > 0.25 else q.gem2, false, 6, 0.4)
	_chain(b, q.steel, HOOK + Vector3(-0.03, 0.04, 0), 3)
	# The lamp: one great crystal between two claws of silver.
	var at := LAMP - Vector3(0, 0.3, 0)
	Weaver.crystal(b, at, FACE, 0.36, 0.6, q.gem, false, 8, 0.6)
	_spirit(b, LAMP + Vector3(0, -0.04, 0), 0.2, q.gem, 1.3, true)
	for k in 3:
		var turn := R.turned(120.0 * k + 60.0)
		Weaver.crystal(b, LAMP + turn * Vector3(0, -0.22, 0.13), turn * Basis(Vector3.RIGHT, 0.55), 0.11, 0.33, q.gem2, false, 6, 0.42)
	_cage(b, LAMP, 4, [Vector2(0.04, 0.32), Vector2(0.17, 0.27), Vector2(0.25, 0.12), Vector2(0.235, -0.02)], [0.03, 0.045, 0.034, 0.004], 0.026, q.steel, q.main, 45.0)
	_cage(b, LAMP, 4, [Vector2(0.03, -0.36), Vector2(0.16, -0.32), Vector2(0.25, -0.18), Vector2(0.24, -0.03)], [0.03, 0.045, 0.034, 0.004], 0.026, q.steel, q.main, 45.0)
	R.lathe(b, LAMP + Vector3(0, 0.33, 0), FACE, [[0.06, 0.014, q.steel], [0.04, 0.045, q.steel], [0.0, 0.08, q.steel], [-0.03, 0.06, q.steel]], 8)
	Weaver.crystal(b, LAMP + Vector3(0, -0.33, 0), Basis(Vector3.BACK, PI), 0.09, 0.26, q.gem2, false, 6, 0.3)


## ★150: the elk's sun, its rays of beaten gold, bells beneath.
static func _elk(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, q.main, q.metal)
	_crook(b, 0.066, [q.metal, q.metal], 0.0, 9)
	# The palm of the antler rises from the bend.
	for k in 5:
		var a: float = [-58.0, -32.0, -6.0, 20.0, 46.0][k]
		var way := R.spun(-a)
		R.leaf(b, Vector3(-0.17, 1.57, 0.006 * (k - 2)) + way.y * 0.02, way, [0.22, 0.32, 0.36, 0.32, 0.22][k], 0.115, "flame", q.metal, [q.metal, q.second] if k % 2 == 0 else [q.metal, q.metal], 0.0, 0.14, 0.02, 0.008, 4, 0.22, q.metal)
	for face in 2:
		R.stone(b, Vector3(-0.17, 1.6, 0.05 - 0.1 * face), R.turned(180.0 * face), Vector3(0.1, 0.1, 0.045), q.gem2, q.metal)
	_chain(b, q.metal)
	# The sun.
	_spirit(b, LAMP, 0.17, q.gem, 1.18, true)
	R.ring(b, LAMP, FACE, 0.265, 0.03, 0.04, q.metal, q.main, true, 26)
	R.ring(b, LAMP, R.turned(90.0), 0.225, 0.018, 0.026, q.metal, null, true, 20)
	for k in 12:
		var turn := R.spun(30.0 * k + 15.0)
		R.leaf(b, LAMP + turn * Vector3(0, 0.28, 0), turn, 0.17 if k % 2 == 0 else 0.11, 0.085 if k % 2 == 0 else 0.066, "flame", q.metal, [q.metal, q.metal] if k % 2 == 0 else [q.second, q.second], 0.0, 0.2, 0.0, 0.006, 3, 0.22, q.metal)
	for face in 2:
		for s: float in [-1.0, 1.0]:
			R.stone(b, LAMP + Vector3(s * 0.265, 0, 0.026 - 0.052 * face), R.turned(180.0 * face), Vector3(0.05, 0.05, 0.026), q.gem2, q.metal)
	for s: float in [-1.0, 1.0]:
		Shaman._bell(b, LAMP + Vector3(s * 0.2, -0.24, 0), 0.15, q)
	_plumes(b, q, q.second, q.pale)


## ★200: the raven's cage: black wings over a violet ghost.
static func _raven(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, q.deep, q.metal)
	_crook(b, 0.066, [q.main, q.fur, q.fur], 0.0, 9)
	R.lathe(b, Vector3(0, 1.08, 0), FACE, [[0.09, 0.066, q.metal], [0.06, 0.092, q.metal], [0.0, 0.092, q.metal], [-0.05, 0.05, q.metal]], 10)
	_beast(b, Vector3(-0.53, 1.5, 0), Basis(Vector3(0, 0, 1), Vector3(-0.62, 0.78, 0), Vector3(-0.78, -0.62, 0)), 0.17, "raven", q)
	for k in 4:
		Shaman._plume(b, [Vector3(0.04, 1.26, 0), Vector3(0.0, 1.42, 0), Vector3(-0.09, 1.55, 0), Vector3(-0.23, 1.63, 0)][k], R.spun([58.0, 40.0, 20.0, -2.0][k]), [0.24, 0.3, 0.32, 0.27][k], 0.11, q.fur, q.tip, q.metal, 0.0, 0.03)
	_chain(b, q.metal, HOOK + Vector3(-0.03, 0.02, 0), 2)
	_spirit(b, LAMP + Vector3(0, -0.06, 0), 0.165, q.gem)
	_cage(b, LAMP, 6, [Vector2(0.03, 0.33), Vector2(0.17, 0.26), Vector2(0.24, 0.1), Vector2(0.24, -0.2)], [0.016, 0.018, 0.02, 0.02], 0.022, q.metal)
	R.ring(b, LAMP + Vector3(0, 0.08, 0), Basis(Vector3.RIGHT, PI * 0.5), 0.245, 0.012, 0.03, q.metal, null, true, 18)
	R.lathe(b, LAMP + Vector3(0, -0.22, 0), FACE, [[0.04, 0.0, q.metal], [0.04, 0.255, q.metal], [0.0, 0.27, q.metal], [-0.03, 0.24, q.main], [-0.09, 0.1, q.main], [-0.12, 0.04, q.metal], [-0.2, 0.002, q.metal]], 12)
	R.lathe(b, LAMP + Vector3(0, 0.32, 0), FACE, [[0.08, 0.014, q.metal], [0.05, 0.05, q.metal], [0.02, 0.04, q.metal], [-0.02, 0.13, q.metal], [-0.05, 0.14, q.main]], 9)
	for s: float in [-1.0, 1.0]:
		for k in 3:
			Shaman._plume(b, LAMP + Vector3(s * 0.1, 0.27 - 0.02 * k, 0.0), R.spun(s * (62.0 + 27.0 * k)), 0.34 - 0.05 * k, 0.12, q.fur, q.tip if k != 1 else GearFinish.feather(q.second), q.metal, 0.0, -s * 0.05)


## เทพ: the oracle's shrine lamp.
static func _oracle(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, q.main, q.metal)
	_swirl(b, q, _crook(b, 0.062, [q.metal, q.metal]))
	_chain(b, q.metal)
	_lamp_house(b, q, 6, 0.23, q.second, q.metal, 2)
	_spirit(b, LAMP + Vector3(0, -0.02, 0), 0.13, q.gem, 1.4)
	Shaman._rosette(b, WARD * Vector3(0, 1.08, 0.075), WARD, 0.1, q)
	R.tassel(b, LAMP + Vector3(0, -0.32, 0), 0.26, q.second, q.metal)


## ★250, Spectral Moon: fox fire under a moon of silver, its crescents for a cage.
static func _spectre(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, q.main, q.metal, 1.12)
	# The moon is the crook: it stands on the shaft and holds the lamp in its lower horn.
	R.crescent(b, Vector3(-0.27, 1.36, 0), R.spun(20.0), 0.37, 0.36, 76.0, 0.07, q.metal, q.main, true, 26, 180.0)
	for k in 3:
		for face in 2:
			R.stone(b, Vector3(-0.27, 1.36, 0) + R.spun(20.0 + [-34.0, 0.0, 34.0][k]) * Vector3(0, 0.29, 0.036 - 0.072 * face), R.turned(180.0 * face) , Vector3(0.07, 0.07, 0.035) * (1.25 if k == 1 else 0.9), q.gem2, q.metal)
	for k in 3:
		Shaman._fire(b, Vector3(-0.27, 1.36, 0) + R.spun(20.0 + [-40.0, -4.0, 32.0][k]) * Vector3(0, 0.37, 0), R.spun([-26.0, -2.0, 18.0][k]), [0.2, 0.29, 0.2][k], q)
	R.mask(b, WARD * Vector3(0.0, 1.1, 0.08), WARD * Basis(Vector3.RIGHT, -0.1), 0.17, GearFinish.pearl(Color("eafcff")), q.main, q.metal, q.gem)
	_chain(b, q.metal)
	_spirit(b, LAMP + Vector3(0, -0.04, 0), 0.19, q.gem, 1.55, true, 0.75)
	for k in 3:
		R.crescent(b, LAMP, R.turned(60.0 * k + 30.0) * R.spun(180.0), 0.3, 0.26, 60.0, 0.022, q.metal, null, true, 16)
	R.lathe(b, LAMP + Vector3(0, 0.3, 0), FACE, [[0.1, 0.014, q.metal], [0.07, 0.045, q.metal], [0.03, 0.04, q.metal], [0.0, 0.13, q.metal], [-0.035, 0.15, q.main]], 10)
	R.lathe(b, LAMP + Vector3(0, -0.29, 0), FACE, [[0.035, 0.12, q.main], [0.0, 0.1, q.metal], [-0.04, 0.03, q.metal]], 10)
	Weaver.crystal(b, LAMP + Vector3(0, -0.31, 0), Basis(Vector3.BACK, PI), 0.11, 0.3, q.gem, false, 6, 0.3)
	_plumes(b, q, q.main, q.tip, 0.94, 3)


## ★300, the dragon's own: it winds up the staff, arches over it and carries its lamp in
## its jaws.
static func _dragon(b: Dictionary, q: Dictionary) -> void:
	var gold := GearFinish.metal(Color("ecae34"))
	var jade := GearFinish.gem(Color("35e0b0"))
	var d := {"hide": GearFinish.scale(Color("16946c")), "belly": GearFinish.metal(Color("f0c860")), "fin": GearFinish.feather(Color("2fd0a0")), "horn": gold, "gem": GearFinish.gem(Color("ff4ec4"))}
	q = q.duplicate()
	q.merge({"g": Shaman.SPECTRE, "metal": gold, "main": GearFinish.satin(Color("0c5444")), "second": GearFinish.satin(Color("b0283a")), "gem": jade}, true)
	_shaft(b, q, q.main, gold, 1.0)
	var path := []
	var outs := []
	var radii := []
	for i in 18:
		var u := i / 17.0
		var a := TAU * 2.1 * u - 0.6
		outs.append(Vector3(sin(a), 0.25, cos(a)))
		path.append(Vector3(sin(a), 0, cos(a)) * (0.082 + 0.012 * u) + Vector3(0, lerpf(0.3, 1.06, u), 0))
		radii.append(lerpf(0.016, 0.066, pow(u, 0.8)))
	var arch := Tailor.curve([path[-1], Vector3(0.06, 1.3, 0.02), Vector3(-0.04, 1.54, 0), Vector3(-0.24, 1.66, 0), Vector3(-0.44, 1.58, 0)], 3).slice(1)
	for i in arch.size():
		path.append(arch[i])
		outs.append([Vector3(0.9, 0.3, 0), Vector3(1, 0.4, 0), Vector3(1, 0.5, 0), Vector3(0.9, 0.7, 0), Vector3(0.8, 0.8, 0), Vector3(0.6, 1, 0), Vector3(0.4, 1, 0), Vector3(0.2, 1, 0), Vector3(0.0, 1, 0), Vector3(-0.2, 1, 0), Vector3(-0.3, 1, 0), Vector3(-0.4, 1, 0)][i])
		radii.append([0.07, 0.074, 0.078, 0.08, 0.08, 0.078, 0.076, 0.073, 0.07, 0.068, 0.066, 0.064][i])
	R.wyrm(b, path, outs, radii, d, 2)
	R.wyrm_head(b, Vector3(-0.47, 1.52, 0), Basis(Vector3(0, 0, 1), Vector3(-0.6, 0.8, 0), Vector3(-0.8, -0.6, 0)), 0.2, d)
	# A claw braces the neck of the staff.
	R.talons(b, Vector3(-0.06, 1.2, 0.03), Vector3(-0.15, 1.2, 0.03), 0.075, d, 3, 0.85)
	R.ball(b, Vector3(-0.15, 1.2, 0.03), 0.062, [jade], 9, 6)
	# The lamp from its jaws: a pearl of living light in flames of gold.
	_chain(b, gold, HOOK + Vector3(0.0, 0.04, 0), 2)
	_spirit(b, LAMP + Vector3(0, -0.02, 0), 0.18, Color("35e0b0"), 1.35)
	_cage(b, LAMP, 5, [Vector2(0.05, 0.3), Vector2(0.18, 0.22), Vector2(0.25, 0.02), Vector2(0.2, -0.17), Vector2(0.09, -0.26)], [0.016, 0.026, 0.032, 0.026, 0.014], 0.022, gold)
	for k in 5:
		var turn := R.turned(72.0 * k + 36.0)
		R.leaf(b, LAMP + turn * Vector3(0, -0.29, 0.05), turn * Basis(Vector3.RIGHT, 0.95), 0.28, 0.17, "flame", gold, [q.second, q.second], -0.09, 0.2, 0.0, 0.0, 4, 0.22, gold)
	R.lathe(b, LAMP + Vector3(0, 0.27, 0), FACE, [[0.08, 0.014, gold], [0.06, 0.05, gold], [0.03, 0.045, gold], [0.0, 0.14, gold], [-0.035, 0.16, q.second]], 9)
	R.tassel(b, LAMP + Vector3(0, -0.28, 0), 0.28, q.second, gold)


## ★350, Moon Mist: a stem of cloud, a pearl moon resting in its curls.
static func _mist(b: Dictionary, q: Dictionary) -> void:
	var pearl := GearFinish.pearl(q.pale)
	_shaft(b, q, q.main, q.metal)
	_crook(b, 0.066, [q.main, q.second, pearl, pearl], 0.0, 9)
	for e in [[Vector3(-0.1, 1.68, 0), 0.17, 150.0, 1.0], [Vector3(0.12, 1.42, 0), 0.115, 200.0, 1.0], [Vector3(-0.38, 1.72, 0), 0.115, 170.0, -1.0], [Vector3(-0.17, 1.38, 0), 0.1, 20.0, 1.0]]:
		R.scroll(b, e[0], FACE, e[1], 1.45, float(e[1]) * 0.25, float(e[1]) * 0.42, pearl, null, e[2], e[3], true, 16)
	_chain(b, q.metal)
	# The moon.
	R.ball(b, LAMP + Vector3(0, 0.02, 0), 0.175, [pearl, pearl, q.gem2], 14, 9)
	R.crescent(b, LAMP + Vector3(0, 0.02, 0), R.spun(24.0), 0.27, 0.32, 84.0, 0.036, q.metal, q.main, true, 20)
	for k in 5:
		var turn := R.turned(72.0 * k + 36.0)
		R.scroll(b, LAMP + turn * Vector3(0, -0.2, 0.17), turn * Basis(Vector3.RIGHT, 0.4), 0.1, 1.35, 0.026, 0.036, pearl if k % 2 == 0 else q.second, null, -95.0, 1.0, true, 13)
	_wisps(b, q.gem, 0.235)
	R.lathe(b, LAMP + Vector3(0, 0.25, 0), FACE, [[0.1, 0.014, q.metal], [0.07, 0.045, q.metal], [0.03, 0.04, q.metal], [0.0, 0.1, q.metal], [-0.05, 0.12, q.main]], 10)
	R.drop(b, LAMP + Vector3(0, -0.27, 0), 0.17, q.gem, q.metal)
	for s: float in [-1.0, 1.0]:
		var root := Vector3(s * 0.05, 1.0, -0.02)
		R.sash(b, Tailor.curve([root, root + Vector3(s * 0.15, -0.14, -0.03), root + Vector3(s * 0.12, -0.34, 0.03), root + Vector3(s * 0.23, -0.55, -0.02)], 3), Vector3(1, 0, 0.4 * s), 0.09, [q.main, q.second, q.pale], q.metal, 1.35, Vector3(0, 0, 1))


## Three little lights that circle the lamp.
static func _wisps(b: Dictionary, color: Color, r: float) -> void:
	for k in 3:
		var a := TAU * k / 3.0 + 0.5
		_spirit(b, LAMP + Vector3(sin(a) * r, 0.1 * sin(a * 2.0), cos(a) * r), 0.042, color, 2.0, false)


## ★500: heaven's full moon in a ring of white gold, a lotus of jade under it.
static func _moonstag(b: Dictionary, q: Dictionary) -> void:
	var pearl := GearFinish.pearl(Color("ffffff"))
	var jade := [GearFinish.satin(Color("128a6c")), GearFinish.satin(Color("7fe0b8"))]
	_shaft(b, q, pearl, q.metal)
	var hook := _antler_crook(b, q, [q.metal, q.bone, q.bone, q.metal], q.metal)
	for k in 5:
		var at: Vector3 = hook[[3, 6, 8, 10, 12][k]]
		R.leaf(b, at, R.spun([70.0, -40.0, 30.0, -24.0, -76.0][k]), 0.17, 0.095, "leaf", q.metal, jade, 0.02, 0.2, 0.0, 0.006, 4, 0.18, jade[0])
	_chain(b, q.metal)
	R.ball(b, LAMP, 0.185, [pearl, pearl, GearFinish.pearl(q.gem2)], 14, 9)
	R.ring(b, LAMP, FACE, 0.3, 0.026, 0.034, q.metal, pearl, true, 28)
	for k in 7:
		var turn := R.spun((k - 3) * 36.0)
		R.leaf(b, LAMP + turn * Vector3(0, 0.315, 0), turn, 0.14 if k % 2 == 1 else 0.09, 0.075, "leaf", q.metal, [pearl, pearl] if k % 2 == 1 else jade, 0.0, 0.18, 0.0, 0.006, 3, 0.2, q.metal)
	for ring in 2:
		for k in 6:
			var turn := R.turned(60.0 * k + 30.0 * ring)
			R.leaf(b, LAMP + turn * Vector3(0, -0.27, 0.03), turn * Basis(Vector3.RIGHT, 0.62 + 0.5 * ring), 0.27, 0.17, "leaf", q.metal, jade if ring == 0 else [pearl, q.second], -0.1, 0.2, 0.0, 0.006, 4, 0.18, jade[0])
	R.lathe(b, LAMP + Vector3(0, -0.26, 0), FACE, [[0.03, 0.09, q.metal], [-0.02, 0.1, q.metal], [-0.07, 0.03, q.metal]], 10)
	_wisps(b, q.gem, 0.235)
	R.drop(b, LAMP + Vector3(0, -0.33, 0), 0.17, q.gem, q.metal)
	for s: float in [-1.0, 1.0]:
		R.beads(b, LAMP + Vector3(s * 0.3, -0.02, 0), LAMP + Vector3(s * 0.3, -0.3, 0), 0.0, 4, 0.026, [pearl, q.gem])


## Chatur: the Naga King rears from the staff, his hood of three heads over the ocean's
## pearl.
static func _naga(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, q.deep, q.metal, 1.0)
	var d := {"hide": q.hide, "belly": q.metal, "fin": q.metal}
	var path := []
	var outs := []
	var radii := []
	for i in 16:
		var u := i / 15.0
		var a := TAU * 1.9 * u
		outs.append(Vector3(sin(a), 0.25, cos(a)))
		path.append(Vector3(sin(a), 0, cos(a)) * (0.08 + 0.012 * u) + Vector3(0, lerpf(0.3, 1.05, u), 0))
		radii.append(lerpf(0.016, 0.072, pow(u, 0.8)))
	for e in [Vector3(0.02, 1.2, 0.03), Vector3(-0.02, 1.36, -0.02), Vector3(-0.05, 1.5, -0.04)]:
		path.append(e)
		outs.append(Vector3(0, 0.2, -1))
		radii.append(0.082)
	R.wyrm(b, path, outs, radii, d, 3)
	# The hood, and the three heads before it.
	var hood := Vector3(-0.05, 1.3, -0.05)
	R.leaf(b, hood, R.spun(3.0), 0.78, 0.66, "leaf", q.metal, [q.deep, q.hide, q.hide], 0.05, 0.12, 0.0, 0.0, 7, 0.08, q.hide)
	for k in 3:
		var u := k - 1.0
		Shaman.naga(b, [hood + Vector3(u * 0.07, 0.1, 0.03), hood + Vector3(u * 0.2, 0.36 - 0.05 * absf(u), 0.0), hood + Vector3(u * 0.27, 0.6 - 0.14 * absf(u), 0.1)], Vector3(u * 0.45, -0.2, 1.0), 0.062 if k == 1 else 0.05, q, 0.9)
	# A golden arm of flame carries the pearl.
	R.tube(b, Tailor.curve([Vector3(-0.03, 1.12, 0.02), Vector3(-0.24, 1.34, 0.03), Vector3(-0.48, 1.4, 0.02), HOOK], 3), [0.05, 0.05, 0.048, 0.046, 0.044, 0.04, 0.036, 0.031, 0.025, 0.018], [q.metal, q.metal], 8)
	for k in 3:
		R.leaf(b, [Vector3(-0.2, 1.33, 0.02), Vector3(-0.36, 1.4, 0.02), Vector3(-0.52, 1.39, 0.02)][k], R.spun([20.0, 34.0, 62.0][k]), 0.2, 0.09, "flame", q.metal, [q.second, q.main], 0.0, 0.2, 0.04, 0.0, 4, 0.24, q.metal)
	_chain(b, q.metal)
	R.ball(b, LAMP, 0.2, [q.gem], 14, 9)
	_wisps(b, q.gem, 0.245)
	for k in 6:
		var turn := R.turned(60.0 * k + 30.0)
		R.leaf(b, LAMP + turn * Vector3(0, -0.3, 0.05), turn * Basis(Vector3.RIGHT, 0.85), 0.36, 0.2, "flame", q.metal, [q.second, q.main], -0.13, 0.2, 0.0, 0.006, 4, 0.2, q.metal)
		R.petal(b, LAMP + turn * Vector3(0, 0.29, 0.02), turn * Basis(Vector3.RIGHT, -0.95), 0.23, 0.15, "flame", q.metal, [q.second, q.main], 0.05, 0.2, 0.0, 0.0, 3, 0.22)
	R.lathe(b, LAMP + Vector3(0, 0.29, 0), FACE, [[0.14, 0.004, q.metal], [0.08, 0.03, q.metal], [0.05, 0.05, q.metal], [0.03, 0.035, q.metal], [0.0, 0.08, q.metal]], 9)
	R.lathe(b, LAMP + Vector3(0, -0.28, 0), FACE, [[0.03, 0.08, q.metal], [-0.02, 0.1, q.metal], [-0.08, 0.03, q.metal]], 9)
	R.drop(b, LAMP + Vector3(0, -0.35, 0), 0.2, q.gem, q.metal)
