extends RefCounted
## ถนนประตูเมือง: the great gate with its two towers, the garden of the two heroes inside it,
## and the avenue of blossoming trees up to the plaza: homes set back on both sides, a little
## water channel before them, always the Tree of Light at its end.

const Kit := preload("res://world/town/quarters/heart_kit.gd")
const Homes := preload("res://world/town/quarters/avenue_houses.gd")

## Where the homes stand along the street (z): in turn west and east, as in Homes.HOUSES.
const HOME_ROWS: Array[float] = [90.0, 78.2, 66.4, 54.6]
## How far the homes' middles, the trees and the water stand from the street's middle.
const HOME_X := 12.6
const TREE_X := 6.3
const WATER_X := 4.3
## The gate's towers stand this far either side.
const TOWER_X := 8.4


static func build(t: TownBuild) -> void:
	_gate(t)
	await t.pace()
	for i in Homes.HOUSES.size():
		var side := -1.0 if i % 2 == 0 else 1.0
		var spec: Dictionary = Homes.HOUSES[i]
		var pos := Vector3(side * HOME_X, 0, HOME_ROWS[i / 2] + (0.0 if side < 0.0 else -0.8))
		t.piece("Home%d" % i, pos, -side * PI * 0.5, func(k: TownKit) -> void: Homes.house(k, spec))
		if spec.get("round", false):
			t.solid_round(pos, 4.0)
		else:
			t.solid(pos, Vector3(float(spec.w) + (3.4 if (spec.more as Dictionary).has("wing") else 0.8), 5.0, float(spec.d) + 0.8), -side * PI * 0.5)
		await t.pace()
	_street(t)
	await t.pace()
	_garden(t)


# --- The gate ---------------------------------------------------------------------------------

static func _gate(t: TownBuild) -> void:
	var gate := TownPlan.GATE
	t.piece("GateTowers", gate, 0.0, _towers, {"view": TownBuild.SKYLINE})
	t.piece("GateArch", gate, 0.0, _arch, {"view": TownBuild.SKYLINE, "open": true})
	t.piece("GateWalls", Vector3.ZERO, 0.0, _walls)
	for s: float in [-1.0, 1.0]:
		t.solid_round(gate + Vector3(s * TOWER_X, 0, 0), 3.4, 8.0)
		var a := gate + Vector3(s * 11.4, 0, 0)
		for i in 3:
			var from := _wall_at(s, i / 3.0)
			var to := _wall_at(s, (i + 1) / 3.0)
			var mid := (from + to) * 0.5
			t.solid(mid, Vector3(from.distance_to(to) + 0.4, 2.4, 1.6), atan2(-(to - from).z, (to - from).x))
		t.keep(a.x, a.z, 4.0)


## A point of the wall beside the gate, `f` 0 at the tower, 1 at its far end.
static func _wall_at(side: float, f: float) -> Vector3:
	var x := lerpf(10.8, 32.0, f)
	return Vector3(side * x, 0, sqrt(TownPlan.GATE.z * TownPlan.GATE.z - x * x) + 0.4)


static func _towers(k: TownKit) -> void:
	var stone := Color("f3ead8")
	var azure: Array = [Color("3568cc"), Color("8fc4ff")]
	for s: float in [-1.0, 1.0]:
		var at := Vector3(s * TOWER_X, 0, 0)
		k.tower(at, [[3.7, 0.0], [3.45, 0.9]], TownKit.ROCK, TownKit.STONE, 20)
		k.tower(at, [[3.3, 0.9], [3.05, 2.0], [2.95, 8.6], [3.5, 9.7]], stone, TownKit.STONE, 20)
		k.tower(at, [[3.5, 9.7], [3.5, 11.6]], TownKit.IVORY, TownKit.PAINT, 20)
		k.of(TownKit.GOLD, func() -> void:
			for y: Array in [[3.34, 0.9, 0.12], [3.02, 5.6, 0.1], [3.52, 9.7, 0.14], [3.52, 11.4, 0.12]]:
				Kit.lathe(k, at, [[y[0], float(y[1]) - float(y[2])], [float(y[0]) + 0.12, y[1]], [y[0], float(y[1]) + float(y[2])]], TownKit.TRIM_GOLD, 20))
		for i in 8:
			var a := TAU * (i + 0.5) / 8.0
			Kit.pane(k, at + Vector3(sin(a), 0, cos(a)) * 3.48 + Vector3(0, 10.05, 0), Basis(Vector3.UP, a), 0.9, 1.15, Color("8a6ab8"))
		k.hat(at + Vector3(0, 11.6, 0), 4.5, 8.2, azure, 0.0, 0.0, 20)
		# A long pennant at the tip.
		k.of(TownKit.PAINT, func() -> void:
			k.post(at + Vector3(0, 19.8, 0), at + Vector3(0, 21.8, 0), 0.06, 0.04, TownKit.TRIM_GOLD, 5)
			k.sway = 2.0
			k.tri(at + Vector3(0, 21.7, 0), at + Vector3(2.6, 21.2, 0), at + Vector3(0, 20.7, 0), Color("ff6a8a"), Color("ffb0c0"), Color("ff6a8a"))
			k.sway = 0.0)
		# Toward the way in and the way out: a banner over a lit window, lanterns, roses.
		for f: float in [1.0, -1.0]:
			var turn := Basis.IDENTITY if f > 0.0 else Basis(Vector3.UP, PI)
			var front := at + turn * Vector3(0, 0, 2.98)
			k.banner(front + turn * Vector3(0, 7.9, 0.18), turn, 1.7, 4.2, Color("3f78d6"))
			crest(k, front + turn * Vector3(0, 6.1, 0.26), turn, 0.74)
			k.window(front + turn * Vector3(0, 1.5, 0.12), turn, 1.0, 1.6, Color("8a6ab8"))
			Kit.window_box(k, front + turn * Vector3(0, 1.36, 0.16), turn, 1.7, [Color("ff8fb8"), Color("fff2f6"), Color("ffd35c")], int(s + f) + 4)
			Kit.climber(k, [front + turn * Vector3(1.4, 0.2, -0.1), front + turn * Vector3(1.55, 1.8, -0.35), front + turn * Vector3(1.35, 3.4, -0.3), front + turn * Vector3(1.6, 5.0, -0.5)], turn * Vector3(0.45, 0, 0.9), [Color("ff8fb8"), Color("ffd8e4")], 0.6, int(s * 2.0 + f))
			for x: float in [-1.0, 1.0]:
				k.lantern(front + turn * Vector3(x * 1.1, 4.0, 0.25), TownKit.WARM_LIGHT, 1.3)
		for i in 5:
			var a := PI * 0.5 * s + (i - 2) * 0.5 + PI
			Kit.cushion(k, at + Vector3(sin(a), 0, cos(a)) * 3.85 + Vector3(0, 0.15, 0), Vector3(1.5, 0.8, 1.2), [Color("ffd35c"), Color("ff8fb8"), Color("fff2f6")], 6, 0.19, i)


## The high arch between the towers, a lit gallery with its own roof over it, the crest.
static func _arch(k: TownKit) -> void:
	var stone := Color("fbf2e0")
	var half := TOWER_X - 2.7
	var foot := 9.2
	# The wall over the arch: its underside follows the curve.
	var n := 12
	for i in n:
		var a := PI * i / n
		var b := PI * (i + 1) / n
		var pa := Vector3(cos(a) * half, 5.0 + sin(a) * 3.1, 0)
		var pb := Vector3(cos(b) * half, 5.0 + sin(b) * 3.1, 0)
		for z: float in [1.0, -1.0]:
			var front := Vector3(0, 0, z)
			var ta := Vector3(pa.x, foot, 0)
			var tb := Vector3(pb.x, foot, 0)
			if z > 0.0:
				k.quad(tb + front, ta + front, pa + front, pb + front, stone, stone.darkened(0.1))
			else:
				k.quad(ta + front, tb + front, pb + front, pa + front, stone, stone.darkened(0.1))
		k.quad(pb + Vector3(0, 0, 1), pa + Vector3(0, 0, 1), pa - Vector3(0, 0, 1), pb - Vector3(0, 0, 1), Color("cdbfe0"))
	for z: float in [1.0, -1.0]:
		var pts := []
		var rad := []
		for i in n + 1:
			var a := PI * i / n
			pts.append(Vector3(cos(a) * half, 5.0 + sin(a) * 3.1, z * 1.05))
			rad.append(0.24)
		k.of(TownKit.PAINT, func() -> void: k.tube(pts, rad, TownKit.MARBLE, 6))
		k.of(TownKit.GOLD, func() -> void:
			k.tube([Vector3(-half, foot, z * 1.1), Vector3(half, foot, z * 1.1)], [0.14, 0.14], TownKit.TRIM_GOLD, 5)
			k.ball(Vector3(0, 8.1, z * 1.1), Vector3(0.9, 0.9, 0.5), TownKit.TRIM_GOLD))
	# The gallery and its roof.
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, foot + 0.95, 0), Vector3(half * 2.0, 1.9, 2.4), TownKit.IVORY))
	for z: float in [1.0, -1.0]:
		var turn := Basis.IDENTITY if z > 0.0 else Basis(Vector3.UP, PI)
		for x in [-4.2, -2.9, 2.9, 4.2]:
			Kit.pane(k, turn * Vector3(x, foot + 0.35, 1.2), turn, 0.8, 1.15, Color("8a6ab8"))
		# The crest: the shining tree on a blue shield in a sunburst.
		var mid := turn * Vector3(0, foot + 1.55, 1.42)
		k.of(TownKit.GOLD, func() -> void: Kit.medal(k, mid, turn, Kit.star_line(2.35, 16, 0.78), Vector2.ZERO, 0.12, TownKit.TRIM_GOLD, Color("fff0b0"), 0.06))
		k.of(TownKit.PAINT, func() -> void: Kit.medal(k, mid + turn * Vector3(0, 0, 0.1), turn, Kit.round_line(1.62, 18), Vector2.ZERO, 0.1, Color("3a6fd8"), Color("6fb0ff"), 0.08))
		crest(k, mid + turn * Vector3(0, 0, 0.26), turn, 1.25)
	k.on(Vector3(0, foot + 1.9, 0), PI * 0.5, func() -> void: k.gable(Vector3.ZERO, 2.6, half * 2.0 - 0.8, 2.6, [Color("3568cc"), Color("8fc4ff")], TownKit.TRIM_GOLD, 0.3, 0.45))
	k.light(Vector3(0, foot + 1.5, 1.9), Color("ffe6a0"), 1.6)
	k.light(Vector3(0, foot + 1.5, -1.9), Color("ffe6a0"), 1.6)
	# Garlands and lanterns under the arch.
	for z: float in [1.15, -1.15]:
		Kit.garland(k, Vector3(-half, 5.6, z), Vector3(half, 5.6, z), -1.2, [Color("ff8fb8"), Color("fff2f6"), Color("ffd35c")], 0.24, 22)
	for x in [-3.1, 0.0, 3.1]:
		k.lantern(Vector3(x, 7.9 if x == 0.0 else 7.2, 0), TownKit.WARM_LIGHT, 1.7)


## The town's crest: a shining tree in gold.
static func crest(k: TownKit, centre: Vector3, turn: Basis, r: float) -> void:
	k.of(TownKit.GOLD, func() -> void:
		k.box(centre + turn * Vector3(0, -r * 0.55, 0), Vector3(r * 0.24, r * 0.9, 0.05), TownKit.TRIM_GOLD, turn, 0.0, 0.6)
		for p: Array in [[0.0, 0.42, 0.62], [-0.5, 0.05, 0.46], [0.5, 0.05, 0.46]]:
			Kit.medal(k, centre + turn * Vector3(float(p[0]) * r, float(p[1]) * r, 0.0), turn, Kit.round_line(float(p[2]) * r, 9), Vector2.ZERO, 0.1, TownKit.TRIM_GOLD, Color("fff4c0")))


## Wall and hedge a little way out from the towers.
static func _walls(k: TownKit) -> void:
	for s: float in [-1.0, 1.0]:
		var n := 6
		for i in n:
			var a := _wall_at(s, float(i) / n)
			var b := _wall_at(s, float(i + 1) / n)
			var mid := (a + b) * 0.5
			var turn := atan2(-(b - a).z, (b - a).x)
			var long := a.distance_to(b)
			k.on(mid, turn, func() -> void:
				k.block(Vector3(0, 0.75, 0), Vector3(long, 1.5, 0.8), Color("e9dfd0"), TownKit.STONE)
				k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 1.58, 0), Vector3(long + 0.1, 0.18, 1.0), TownKit.IVORY))
				for j in 2:
					Kit.cloud(k, Vector3((j - 0.5) * long * 0.5, 1.9 + 0.2 * sin(i * 2.0 + j), 0), Vector3(long * 0.62, 1.9, 1.7), [Color("4fae72"), Color("86d070"), Color("c8f090")], 9, 5, i + j * 1.7, 2.0)
					for q in 5:
						var u := q * 2.4 + i
						Kit.bloom(k, Vector3((j - 0.5) * long * 0.5 + cos(u) * long * 0.22, 2.2 + 0.35 * sin(u), 0.78 * (1.0 if q % 2 else -1.0)), 0.22, [Color("fff2f6"), Color("ff8fb8")][q % 2], Vector3(0, 0.4, 1.0 if q % 2 else -1.0).normalized()))
			k.on(b, turn, func() -> void:
				k.block(Vector3(0, 1.1, 0), Vector3(1.0, 2.2, 1.0), TownKit.IVORY, TownKit.STONE, 0.9)
				k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(0, 2.55, 0), Vector3.ONE * 0.75, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 9, 6)))


# --- The street -------------------------------------------------------------------------------

static func _street(t: TownBuild) -> void:
	var water: Array[Transform3D] = []
	var pink: Array[Transform3D] = []
	var pale: Array[Transform3D] = []
	for s: float in [-1.0, 1.0]:
		for z in HOME_ROWS:
			water.append(TownBuild.put(s * WATER_X, z, 1.0, -s * PI * 0.5))
		var rows: Array[float] = [48.6, 60.4, 72.2, 84.0, 95.3, 104.9, 118.2]
		for i in rows.size():
			var z := rows[i]
			var place := TownBuild.put(s * (TREE_X + (0.9 if z > 100.0 else 0.0)), z, 1.0 + 0.09 * sin(i * 2.7 + s), -s * PI * 0.5 + 0.2 * sin(i * 1.9 + s))
			(pink if (i + (1 if s > 0.0 else 0)) % 2 == 0 else pale).append(place)
			t.solid_round(place.origin, 0.45, 3.0)
	t.scatter("AvenueWater", _water, water, {"shadow": false})
	t.scatter("AvenueCherry", func(k: TownKit) -> void: _blossom_tree(k, [Color("ffc0d8"), Color("ffd2e4"), Color("ffeaf3")], 3), pink, {"shadow": true, "view": TownBuild.FAR})
	t.scatter("AvenueLilac", func(k: TownKit) -> void: _blossom_tree(k, [Color("d2bcff"), Color("e2d2ff"), Color("f8f0ff")], 8), pale, {"shadow": true, "view": TownBuild.FAR})
	# Their crowns reach over the walk: they open where they would hide the hero.
	for node in t.root.get_children():
		if node is MultiMeshInstance3D and (String(node.name).begins_with("AvenueCherry") or String(node.name).begins_with("AvenueLilac")):
			(node as MultiMeshInstance3D).material_override = TownKit.material(true)
	t.piece("AvenueGarlands", Vector3.ZERO, 0.0, _garlands, {"open": true, "shadow": false})
	t.piece("AvenueBasins", Vector3.ZERO, 0.0, _basins, {"shadow": false})


## Twelve metres of the little channel before a home (+z is the street): marble kerbs, bright
## water, flowers along it, a small bridge to the door, a lamp.
static func _water(k: TownKit) -> void:
	var gap := 1.15
	for s: float in [-1.0, 1.0]:
		var x0 := s * gap
		var x1 := s * 5.9
		var mid := (x0 + x1) * 0.5
		k.of(TownKit.PAINT, func() -> void:
			for z: float in [-0.52, 0.52]:
				k.box(Vector3(mid, 0.08, z), Vector3(absf(x1 - x0) + 0.06, 0.2, 0.2), TownKit.IVORY, Basis.IDENTITY, 0.1))
		for i in 5:
			var f := (i + 0.5) / 5.0
			Kit.cushion(k, Vector3(lerpf(x0 + s * 0.4, x1, f), 0.12, -0.98 - 0.08 * sin(i * 2.0)), Vector3(1.2, 0.62 + 0.16 * sin(i * 2.6 + s), 0.95), [[Color("ff8fb8"), Color("fff2f6")], [Color("ffd35c"), Color("fff7e0")], [Color("c39bff"), Color("ffc8ec")]][(i + (1 if s > 0.0 else 0)) % 3], 6, 0.19, i)
	k.of(TownKit.MAGIC, func() -> void:
		# Two bands of water, a light one winding between them.
		var n := 14
		var base := k.v.size()
		for i in n + 1:
			var x := -5.9 + 11.8 * i / n
			var mid := 0.16 * sin(TAU * 2.0 * i / n)
			for z: float in [-0.44, mid, 0.44]:
				k._p(Vector3(x, 0.04, z), Vector3.UP, Color("d4fbf6") if z == mid else Color("52c4e4"))
		for i in n:
			for j in 2:
				var q := base + i * 3 + j
				k._face(q, q + 3, q + 4, q + 1))
	# The bridge: a low deck of planks between arched rails.
	k.of(TownKit.PAINT, func() -> void:
		for i in 7:
			var z := -0.84 + 0.28 * i
			k.box(Vector3(0, 0.13 + 0.06 * cos(z * 1.6), z), Vector3(1.9, 0.08, 0.25), TownKit.TIMBER.lightened(0.12 if i % 2 else 0.2))
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(s * 0.95, 0.3, -1.05), Vector3(s * 0.95, 0.68, -0.6), Vector3(s * 0.95, 0.82, 0), Vector3(s * 0.95, 0.68, 0.6), Vector3(s * 0.95, 0.3, 1.05)], [0.07, 0.07, 0.07, 0.07, 0.07], TownKit.IVORY, 5)
			for z in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				k.post(Vector3(s * 0.95, 0.0, z), Vector3(s * 0.95, 0.8 - 0.42 * z * z, z), 0.05, 0.045, TownKit.IVORY, 5))
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			for z in [-1.05, 1.05]:
				k.ball(Vector3(s * 0.95, 0.42, z), Vector3.ONE * 0.2, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 6, 4))
	k.lamp(Vector3(2.1, 0, -0.95), 3.5, TownKit.WARM_LIGHT, Color("7a6aa8"))


## A blossom tree leaning over the street (+z): a forked trunk, five clouds of petals, loose
## petals at their edges and hanging strands.
static func _blossom_tree(k: TownKit, tones: Array, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var low := Color("9a7262")
	var high := Color("ecd0b4")
	Kit.limb(k, Kit.smooth([Vector3(0, 0, 0), Vector3(-0.12, 1.4, -0.15), Vector3(0.1, 2.9, 0.1), Vector3(0.0, 4.6, 0.9), Vector3(0.1, 5.8, 2.0)], 2), Kit.smooth([0.55, 0.32, 0.28, 0.2, 0.08], 2), 7, 0.5, low, high)
	Kit.limb(k, [Vector3(0.08, 2.7, 0.05), Vector3(0.6, 4.0, -0.4), Vector3(1.3, 5.2, -0.7)], [0.22, 0.17, 0.08], 5, 0.0, low, high)
	Kit.limb(k, [Vector3(0.0, 2.9, 0.05), Vector3(-0.8, 4.2, 0.1), Vector3(-1.6, 5.2, 0.2)], [0.2, 0.15, 0.08], 5, 0.0, low, high)
	for c: Array in [[0.1, 6.7, 0.5, 2.3], [1.7, 5.7, -0.5, 1.75], [-1.8, 5.8, 0.0, 1.8], [0.2, 6.6, 2.4, 1.55], [-0.3, 5.7, -1.4, 1.6]]:
		var centre := Vector3(c[0], c[1], c[2])
		var size := Vector3(2.0, 1.55, 2.0) * float(c[3])
		Kit.cloud(k, centre, size, tones, 9, 6, float(c[0]) * 2.0 + seed_value, 1.9)
		Kit.fringe(k, centre, size, 22, 0.55, [tones[0], tones[1], (tones[1] as Color).lerp(tones[2], 0.6)], rng, -0.6)
	for p: Array in [[1.9, 4.9, 0.4, 1.3], [-2.1, 5.0, 0.7, 1.5], [0.7, 5.7, 2.6, 1.1], [-0.6, 5.7, 2.4, 1.4], [-1.2, 4.9, -1.2, 1.2]]:
		Kit.strand(k, Vector3(p[0], p[1], p[2]), p[3], (tones[0] as Color).darkened(0.06), tones[2], 0.34)


## Threads of flowers and little lights over the walk, high enough to walk and look under.
static func _garlands(k: TownKit) -> void:
	for z: float in [54.6, 78.2]:
		Kit.garland(k, Vector3(-5.6, 7.0, z), Vector3(5.6, 7.0, z), 0.5, [Color("ff8fb8"), Color("fff2f6"), Color("ffd35c"), Color("fff2f6")], 0.11, 30)
	for z: float in [48.7, 60.5, 72.3, 84.1, 95.4]:
		Kit.bulbs(k, Vector3(-6.0, 6.4, z), Vector3(6.0, 6.4, z), [Color("ffd98a"), Color("fff0c0"), Color("ffc8ec")], 0.35, 0.22)


## Where the channels begin and end: round marble basins, water welling up in them.
static func _basins(k: TownKit) -> void:
	for s: float in [-1.0, 1.0]:
		for z: float in [96.3, 48.3]:
			var at := Vector3(s * WATER_X, 0, z)
			k.of(TownKit.PAINT, func() -> void:
				Kit.lathe(k, at, [[1.0, 0.0], [1.0, 0.16], [0.92, 0.24], [0.8, 0.2], [0.78, 0.04]], TownKit.MARBLE_LOW, 14, TownKit.IVORY))
			k.of(TownKit.MAGIC, func() -> void:
				Kit.ring(k, at + Vector3(0, 0.12, 0), 0.0, 0.8, Color("f0fffc"), Color("62cce8"), 12)
				Kit.lathe(k, at, [[0.24, 0.12], [0.16, 0.32], [0.18, 0.5], [0.0, 0.56]], Color("9ff0f0"), 7, Color("f4fffe")))
			k.of(TownKit.GOLD, func() -> void: Kit.lathe(k, at, [[1.0, 0.12], [1.05, 0.18], [0.96, 0.23]], TownKit.TRIM_GOLD, 14))


# --- The heroes' garden ------------------------------------------------------------------------

## Inside the gate: two heroes of stone, flower carts, beds, a post that shows the ways.
static func _garden(t: TownBuild) -> void:
	for s: float in [-1.0, 1.0]:
		var at := Vector3(s * 7.6, 0, 110.6)
		t.piece("Hero%s" % ("West" if s < 0.0 else "East"), at, -s * 0.55, _knight if s < 0.0 else _mage)
		t.solid_round(at, 1.7, 3.0)
	var carts := [[Vector3(-7.4, 0, 98.0 - 1.9), 1.2], [Vector3(8.0, 0, 114.4), -1.9]]
	for i in carts.size():
		var c: Array = carts[i]
		t.piece("FlowerCart%d" % i, c[0], c[1], func(k: TownKit) -> void: _cart(k, i), {"view": TownBuild.NEAR})
		t.solid_round(c[0], 1.1, 1.6)
	t.piece("GateBeds", Vector3.ZERO, 0.0, _beds, {"view": TownBuild.NEAR + 15.0, "shadow": false})
	var post := Vector3(4.6, 0, 104.4)
	t.piece("WayPost", post, 0.0, _way_post, {"view": TownBuild.NEAR})
	t.solid_round(post, 0.3, 2.0)
	t.sign("ลานพฤกษาแสง", post + Vector3(0, 2.95, 0.1), 0.0, 0.52)
	t.sign("สวนผลไม้ทองคำ", post + Vector3(0.25, 2.45, 0.1), 0.0, 0.46)
	t.sign("ทุ่งดอกไม้สายรุ้ง", post + Vector3(-0.25, 1.95, 0.1), 0.0, 0.46)


## The plinth both heroes stand on, `k` ends on its top.
static func _plinth(k: TownKit, gem: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[1.75, 0.0], [1.75, 0.22], [1.45, 0.3], [1.3, 0.45], [1.22, 1.35], [1.45, 1.5], [1.45, 1.66], [1.2, 1.7], [0.0, 1.71]], TownKit.MARBLE_LOW, 14, TownKit.IVORY))
	k.of(TownKit.GOLD, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[1.45, 1.5], [1.53, 1.58], [1.45, 1.66]], TownKit.TRIM_GOLD, 14)
		Kit.medal(k, Vector3(0, 0.92, 1.28), Basis.IDENTITY, Kit.star_line(0.42, 8, 0.62), Vector2.ZERO, 0.08, TownKit.TRIM_GOLD, Color("fff0b0")))
	k.shard(Vector3(0, 0.92, 1.38), 0.15, 0.5, gem)
	for i in 9:
		var a := TAU * i / 9.0
		Kit.cushion(k, Vector3(cos(a) * 1.95, 0.12, sin(a) * 1.95), Vector3(1.25, 0.65, 1.0), [Color("fff2f6"), Color("9ec8ff")] if i % 2 else [Color("ffd35c"), Color("ff8fb8")], 5, 0.19, i)


## The body of a stone hero: boots, a coat, a round chibi head. Its feet stand at y 1.7.
static func _figure(k: TownKit, coat: float) -> void:
	var stone := Color("f4eef8")
	var low := Color("c4bada")
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			Kit.lathe(k, Vector3(s * 0.27, 1.7, 0.02), [[0.24, 0.0], [0.26, 0.16], [0.18, 0.34], [0.2, 0.8]], low, 8, stone)
			k.ball(Vector3(s * 0.28, 1.82, 0.16), Vector3(0.38, 0.28, 0.6), stone, low, 7, 4)
		Kit.lathe(k, Vector3(0, 2.2, 0), [[0.4 + coat, 0.0], [0.44 + coat * 0.6, 0.12], [0.34, 0.62], [0.4, 0.95], [0.38, 1.12], [0.16, 1.26]], low, 12, stone)
		k.ball(Vector3(0, 3.98, 0.02), Vector3(1.24, 1.16, 1.14), stone, Color("ded4ea"), 12, 8)
		# Eyes at rest, a small smile.
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(s * 0.12, 3.98, 0.585), Vector3(s * 0.22, 3.92, 0.575), Vector3(s * 0.33, 3.99, 0.535)], [0.022, 0.03, 0.022], Color("8a7aa8"), 4)
		k.tube([Vector3(-0.08, 3.74, 0.545), Vector3(0, 3.71, 0.55), Vector3(0.08, 3.74, 0.545)], [0.018, 0.022, 0.018], Color("8a7aa8"), 4))


## The knight who held the gate: hands on a great sword, shield at the back, a cape.
static func _knight(k: TownKit) -> void:
	_plinth(k, Color("ff7f9e"))
	_figure(k, 0.06)
	var stone := Color("f4eef8")
	var low := Color("c4bada")
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.ball(Vector3(s * 0.5, 3.22, 0), Vector3(0.52, 0.44, 0.5), stone, low, 8, 5)
			k.tube([Vector3(s * 0.52, 3.15, 0.02), Vector3(s * 0.52, 2.78, 0.3), Vector3(s * 0.1, 2.72, 0.62)], [0.15, 0.13, 0.12], stone, 7)
		# Hair swept back, and the cape.
		for h: Array in [[0.0, 0.42, -0.1, 1.3, 0.62, 1.2, 0.0], [-0.34, 0.24, 0.3, 0.5, 0.3, 0.42, 0.5], [0.3, 0.3, 0.32, 0.6, 0.3, 0.42, -0.4], [0.0, 0.0, -0.36, 1.24, 1.0, 0.72, 0.0]]:
			k.ball(Vector3(h[0], 3.98 + float(h[1]), h[2]), Vector3(h[3], h[4], h[5]), Color("dccff0"), Color("a89ac8"), 9, 5, Basis(Vector3.BACK, h[6]), 0.08, 1.0)
		for i in 4:
			var x0 := (i / 4.0 - 0.5)
			var x1 := ((i + 1) / 4.0 - 0.5)
			var fold := 0.08 if i % 2 else -0.06
			k.quad(Vector3(x0 * 0.8, 3.3, -0.32), Vector3(x1 * 0.8, 3.3, -0.32), Vector3(x1 * 1.9, 1.85, -0.75 + fold), Vector3(x0 * 1.9, 1.85, -0.75 - fold), Color("8fb4f0"), Color("6a90dc"))
		k.box(Vector3(0, 2.1, 0.66), Vector3(0.24, 1.0, 0.07), Color("fbf8ff"), Basis(Vector3.BACK, PI), 0.05, 0.35))
	k.of(TownKit.GOLD, func() -> void:
		k.box(Vector3(0, 2.62, 0.66), Vector3(0.72, 0.11, 0.13), TownKit.TRIM_GOLD)
		k.post(Vector3(0, 2.62, 0.66), Vector3(0, 2.98, 0.66), 0.06, 0.06, TownKit.TRIM_GOLD, 6)
		k.ball(Vector3(0, 3.04, 0.66), Vector3.ONE * 0.2, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 7, 5)
		Kit.lathe(k, Vector3(0, 2.68, 0), [[0.44, 0.0], [0.47, 0.06], [0.43, 0.12]], TownKit.TRIM_GOLD, 12)
		Kit.lathe(k, Vector3(0, 4.2, 0), [[0.63, 0.0], [0.66, 0.05], [0.62, 0.1]], TownKit.TRIM_GOLD, 14)
		k.crystal(Vector3(0, 4.22, 0.62), 0.09, 0.32, Color("ffe08a")))


## The mage who planted the tree: a wide pointed hat, a robe, a staff with a star.
static func _mage(k: TownKit) -> void:
	_plinth(k, Color("7fe8ff"))
	_figure(k, 0.34)
	var stone := Color("f4eef8")
	var low := Color("c4bada")
	k.of(TownKit.PAINT, func() -> void:
		k.tube([Vector3(-0.38, 3.2, 0.02), Vector3(-0.66, 2.9, 0.2), Vector3(-0.8, 3.1, 0.42)], [0.15, 0.17, 0.12], stone, 7)
		k.tube([Vector3(0.38, 3.2, 0.02), Vector3(0.7, 3.2, 0.3), Vector3(0.62, 3.62, 0.62)], [0.15, 0.17, 0.12], stone, 7)
		# Long hair, and a hat whose tip has slipped to one side.
		k.ball(Vector3(0, 3.6, -0.34), Vector3(1.32, 1.7, 0.7), Color("dccff0"), Color("a89ac8"), 9, 6, Basis.IDENTITY, 0.08, 2.0)
		for s: float in [-1.0, 1.0]:
			k.ball(Vector3(s * 0.55, 3.75, 0.12), Vector3(0.3, 1.0, 0.36), Color("dccff0"), Color("a89ac8"), 7, 5)
		Kit.lathe(k, Vector3(0, 4.22, 0), [[0.6, 0.02], [1.12, -0.06], [1.14, 0.02], [0.62, 0.14]], Color("8f86d8"), 14, Color("b4acf0"))
		k.tube([Vector3(0, 4.3, 0), Vector3(0, 4.75, -0.02), Vector3(0.08, 5.15, -0.06), Vector3(0.36, 5.42, -0.08), Vector3(0.66, 5.36, -0.06)], [0.62, 0.46, 0.3, 0.17, 0.03], Color("9a92e2"), 12, Color("c4bcff"))
		k.post(Vector3(-0.84, 1.72, 0.46), Vector3(-0.84, 4.1, 0.46), 0.06, 0.05, TownKit.TIMBER.lightened(0.15), 6))
	k.of(TownKit.GOLD, func() -> void:
		Kit.lathe(k, Vector3(0, 4.3, 0), [[0.62, 0.0], [0.65, 0.07], [0.59, 0.14]], TownKit.TRIM_GOLD, 14)
		Kit.lathe(k, Vector3(0, 2.8, 0), [[0.41, 0.0], [0.44, 0.05], [0.4, 0.1]], TownKit.TRIM_GOLD, 12)
		Kit.lathe(k, Vector3(-0.84, 4.05, 0.46), [[0.06, 0.0], [0.24, 0.12], [0.3, 0.34], [0.24, 0.34], [0.1, 0.16]], TownKit.TRIM_GOLD, 8))
	k.shard(Vector3(-0.84, 4.5, 0.46), 0.2, 0.75, Color("7fe8ff"))
	k.light(Vector3(-0.84, 4.5, 0.46), Color("9ff0ff"), 0.9)
	Kit.star(k, Vector3(0.62, 3.95, 0.68), Basis.IDENTITY, 0.28, Color("ffe08a"), TownKit.MAGIC)
	k.light(Vector3(0.62, 3.95, 0.68), Color("ffe08a"), 0.7)


## A flower seller's cart: two wheels, tiers of blossom under a small striped roof.
static func _cart(k: TownKit, i: int) -> void:
	var paint: Color = [Color("7ac8c0"), Color("f0a0b8")][i % 2]
	var cloth: Color = [Color("ff8fb0"), Color("8f9cff")][i % 2]
	k.block(Vector3(0, 0.78, 0), Vector3(2.3, 0.5, 1.2), paint, TownKit.WOOD)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 1.05, 0), Vector3(2.42, 0.08, 1.32), TownKit.IVORY)
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(1.1, 0.72, s * 0.45), Vector3(1.7, 0.7, s * 0.42), Vector3(2.2, 0.9, s * 0.36)], [0.05, 0.05, 0.04], TownKit.TIMBER, 5)
			for x: float in [-1.0, 1.0]:
				k.post(Vector3(x * 1.05, 1.05, s * 0.55), Vector3(x * 1.05, 2.3, s * 0.55), 0.045, 0.045, TownKit.IVORY, 5)
			# A wheel: rim, hub, spokes.
			var hub := Vector3(-0.35, 0.5, s * 0.72)
			var pts := []
			var rad := []
			for j in 13:
				var a := TAU * j / 12.0
				pts.append(hub + Vector3(cos(a), sin(a), 0) * 0.46)
				rad.append(0.055)
			k.tube(pts, rad, TownKit.TIMBER, 5)
			for j in 4:
				var out := Vector3(cos(PI * j / 4.0), sin(PI * j / 4.0), 0) * 0.45
				k.post(hub - out, hub + out, 0.035, 0.035, TownKit.TIMBER.lightened(0.2), 4)
			k.ball(hub, Vector3(0.2, 0.2, 0.24), TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 7, 4)
		for j in 6:
			var x0 := -1.25 + 2.5 * j / 6.0
			var x1 := -1.25 + 2.5 * (j + 1) / 6.0
			var col := cloth if j % 2 == 0 else Color("fffaf4")
			for s: float in [-1.0, 1.0]:
				var ridge := [Vector3(x0, 2.72, 0), Vector3(x1, 2.72, 0)]
				var eave := [Vector3(x0, 2.3, s * 0.85), Vector3(x1, 2.3, s * 0.85)]
				if s > 0.0:
					k.quad(ridge[0], ridge[1], eave[1], eave[0], col.lightened(0.1), col)
				else:
					k.quad(ridge[1], ridge[0], eave[0], eave[1], col.lightened(0.1), col)
				k.tri(eave[0], eave[1], Vector3((x0 + x1) * 0.5, 2.12, s * 0.85), col, col, col.darkened(0.06)))
	var many := [[Color("ff8fb8"), Color("fff2f6")], [Color("ffd35c"), Color("ffb08a")], [Color("c39bff"), Color("ffc8ec")], [Color("fff2f6"), Color("9ec8ff")]]
	for j in 8:
		Kit.cushion(k, Vector3(-0.84 + 0.56 * (j % 4), 1.22 + 0.22 * (j / 4), 0.32 - 0.6 * (j / 4)), Vector3(0.66, 0.6, 0.62), many[(j + i) % 4], 7, 0.14, j)
	for j in 3:
		Kit.pot(k, Vector3(-1.75 + 0.1 * j, 0, 0.75 - 0.72 * j), 0.27, many[(j + 1) % 4], j)


## Beds along the walk between the gate and the first homes.
static func _beds(k: TownKit) -> void:
	for s: float in [-1.0, 1.0]:
		for i in 14:
			var z := 105.6 + i * 0.98
			if absf(z - 114.4) < 0.4:
				continue
			Kit.cushion(k, Vector3(s * (4.5 + 0.12 * sin(i * 2.2)), 0.1, z), Vector3(1.05, 0.6 + 0.16 * sin(i * 1.7), 1.1), [[Color("ff8fb8"), Color("fff2f6")], [Color("ffd35c"), Color("fff7e0")], [Color("c39bff"), Color("ffc8ec")], [Color("ff9f6e"), Color("ffe0a0")]][(i / 2) % 4], 6, 0.19, i)
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(s * 3.86, 0.08, 112.0), Vector3(0.2, 0.2, 14.0), TownKit.IVORY, Basis.IDENTITY, 0.1))


## A signpost with three boards.
static func _way_post(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[0.22, 0.0], [0.12, 0.2], [0.09, 0.5], [0.08, 3.25]], DARK_WOOD, 7)
		for b: Array in [[0.0, 2.95, 1.9, 0.0], [0.25, 2.45, 1.9, 1.0], [-0.25, 1.95, 1.9, -1.0]]:
			var x: float = b[0]
			var y: float = b[1]
			var half: float = float(b[2]) * 0.5
			k.box(Vector3(x, y, 0.06), Vector3(half * 2.0, 0.42, 0.07), Color("b98056"), Basis.IDENTITY, 0.1)
			if float(b[3]) != 0.0:
				var e := x + half * float(b[3])
				k.tri(Vector3(e, y + 0.2, 0.09), Vector3(e + 0.32 * float(b[3]), y, 0.09), Vector3(e, y - 0.2, 0.09), Color("b98056"), Color("b98056"), Color("b98056")))
	k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(0, 3.38, 0), Vector3.ONE * 0.3, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 8, 5))
	Kit.cushion(k, Vector3(0, 0.12, 0), Vector3(1.2, 0.5, 1.2), [Color("ff8fb8"), Color("ffd35c"), Color("fff2f6")], 8, 0.17, 2)


const DARK_WOOD := Color("7a4c36")
