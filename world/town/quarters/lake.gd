extends RefCounted
## หมู่บ้านเห็ดริมทะเลสาบ: a village of mushroom houses round a shining lake. Over the water,
## beside the willow as one comes from the plaza, stands the giant red mushroom (three storeys, an outer
## stair); on the north shore the twins with their bridge; an island with a willow and the
## moon lantern in the middle, a waterfall in the north-west, jetties, boats and a
## fisherman's hut on stilts. The lake is solid; the ring of flagstones round it is walked.

const Wild := preload("res://world/town/quarters/wild_kit.gd")
const House := preload("res://world/town/quarters/mushroom_house.gd")

const L := TownPlan.LAKE
const PINKS := [Color("ff8fbf"), Color("ffd7ea"), Color("ffe27a")]
const BLUES := [Color("8fb4ff"), Color("e3dcff"), Color("ffffff")]
const SUNNY := [Color("ffc04a"), Color("fff0a8"), Color("ff8f6a")]
## The waterfall's rocks, in the north-west of the shore, from the lake's middle.
const FALLS := Vector3(-11.6, 0, -10.4)


static func build(t: TownBuild) -> void:
	_lake(t)
	await t.pace()
	_giant(t)
	await t.pace()
	_twins(t)
	await t.pace()
	_honey(t)
	_spire(t)
	await t.pace()
	_pagoda(t)
	_bell(t)
	await t.pace()
	_rosy(t)
	_hut(t)
	await t.pace()
	_gate(t)
	_shore(t)


## The water, its bank, the island and the falls.
static func _lake(t: TownBuild) -> void:
	var foam_col := Color("a6f4e6")
	var turquoise := Color("7af0dc")
	var blue := Color("4cc4ea")
	var deep := Color("4da3e8")
	Wild.water(t, "LakeWater", L + Vector3(0, 0.09, 0), func(k: TownKit) -> void:
		Wild.ring_water(k, Vector3.ZERO, [[2.7, -0.2, foam_col], [3.2, 0.3, turquoise], [4.4, 1.5, blue], [6.2, 3.3, deep], [8.6, 4.6, deep], [10.6, 2.6, blue], [12.1, 1.1, turquoise], [13.2, 0.0, foam_col], [13.5, -0.3, foam_col]], 48, 0.05)
		Wild.fall(k, [FALLS + Vector3(-1.5, 5.0, -1.3), FALLS + Vector3(-0.5, 4.95, -0.45), FALLS + Vector3(0.0, 4.4, 0.0), FALLS + Vector3(0.25, 3.2, 0.22), FALLS + Vector3(0.35, 2.4, 0.3)], 2.2, Color("66cfe6"), Vector3(0.66, 0, -0.75))
		Wild.fall(k, [FALLS + Vector3(0.3, 2.35, 0.26), FALLS + Vector3(1.0, 2.3, 0.9), FALLS + Vector3(1.4, 1.8, 1.26), FALLS + Vector3(1.6, 0.7, 1.44), FALLS + Vector3(1.7, 0.0, 1.5)], 3.0, Color("66cfe6"), Vector3(0.66, 0, -0.75))
		Wild.foam(k, FALLS + Vector3(2.3, 0.03, 2.05), 2.3))
	t.solid_round(L, 13.2, 2.0)
	t.piece("LakeBank", L, 0.0, func(k: TownKit) -> void:
		# A bank of pale sand and grass, round stones on it.
		var base := k.v.size()
		var rows := [[12.9, 0.0, Color("f6e7bd")], [13.35, 0.16, Color("f2dfae")], [13.8, 0.14, Color("a5d877")], [14.5, 0.01, Color("8fce69")]]
		for row: Array in rows:
			for i in 65:
				var a := TAU * i / 64.0
				var r: float = float(row[0]) + 0.16 * sin(a * 7.0) + 0.10 * sin(a * 16.0 + 1.0)
				k._p(Vector3(cos(a) * r, row[1], sin(a) * r), Vector3.UP, row[2])
		for j in 3:
			for i in 64:
				var q := base + j * 65 + i
				k._face(q, q + 65, q + 66, q + 1)
		for i in 34:
			var a := TAU * (i + 0.6 * Wild.dice(i, 1.0)) / 34.0
			var s := 0.45 + 0.75 * Wild.dice(i, 2.0) * Wild.dice(i, 9.0)
			if absf(angle_difference(a, atan2(FALLS.z, FALLS.x))) > 0.2:
				Wild.rock(k, Vector3(cos(a) * 13.25, 0.08, sin(a) * 13.25), Vector3(s * 1.2, s * 0.8, s), i, 0.45, Wild.STONE_COL.lerp(Color("e7dcf2"), Wild.dice(i, 4.0)), 5, 3))
	t.piece("Falls", L + FALLS, 0.0, func(k: TownKit) -> void:
		for r: Array in [
				[Vector3(-1.9, 1.7, -1.7), Vector3(4.6, 6.2, 4.2), 1.0], [Vector3(-2.7, 1.2, 1.7), Vector3(3.4, 5.6, 3.2), 2.0], [Vector3(1.5, 1.2, -2.9), Vector3(3.2, 5.2, 3.4), 3.0],
				[Vector3(-0.3, 0.6, 2.7), Vector3(2.4, 3.2, 2.2), 4.0], [Vector3(2.7, 0.5, -1.2), Vector3(2.0, 2.8, 2.2), 5.0], [Vector3(-4.6, 0.6, 0.0), Vector3(3.0, 3.4, 3.4), 6.0],
				[Vector3(-0.2, 0.5, -4.4), Vector3(3.2, 3.0, 2.8), 7.0], [Vector3(0.2, 0.7, 0.3), Vector3(2.6, 3.0, 2.6), 8.0], [Vector3(1.2, 0.1, 3.2), Vector3(1.6, 1.4, 1.4), 9.0], [Vector3(3.6, 0.1, 0.2), Vector3(1.5, 1.2, 1.4), 10.0]]:
			Wild.rock(k, r[0], r[1], r[2], 0.75, Wild.STONE_COL, 7, 4)
		for c: Array in [[Vector3(-3.3, 1.8, 2.7), 0.28, 1.5, 0.5, "7fe8ff"], [Vector3(-2.7, 1.6, 3.2), 0.2, 1.0, 0.9, "b69bff"], [Vector3(3.1, 1.6, -2.1), 0.26, 1.4, -0.4, "7fe8ff"], [Vector3(3.6, 1.0, -1.5), 0.18, 0.9, -0.8, "ff9fdc"], [Vector3(-3.6, 1.4, 2.2), 0.18, 0.9, 1.0, "7fe8ff"]]:
			k.crystal(c[0], c[1], c[2], Color(c[4] as String), Basis(Vector3(0.6, 0, 0.7).normalized(), c[3]))
		for f: Array in [[Vector3(-3.0, 4.2, -2.4), 2.2], [Vector3(-3.7, 3.6, 1.0), 1.8], [Vector3(2.2, 3.6, -3.6), 1.7], [Vector3(-0.9, 4.3, -3.1), 1.5]]:
			k.foliage(f[0], Vector3(float(f[1]) * 1.3, f[1], float(f[1]) * 1.2), Color("9be07a"), Color("3f9a6a"), 2.4, (f[0] as Vector3).x, 8, 5)
		k.mushroom(Vector3(-0.8, 2.0, 2.9), 0.7, 1.3, House.RED[0])
		k.mushroom(Vector3(-0.1, 1.8, 3.1), 0.45, 0.8, House.RED[0], Color("fff6e6"), false, 1.0)
		k.mushroom(Vector3(2.7, 1.7, -0.6), 0.55, 1.0, House.HONEY[0])
		k.flowers(Vector3(-2.0, 3.9, 1.5), 1.2, PINKS, 8, 0.5, 3)
		k.light(Vector3(-3.0, 2.8, 3.0), Color("8fe9ff"), 1.6))
	t.solid_round(L + FALLS + Vector3(-1.5, 0, -1.3), 3.8)
	t.piece("Island", L, 0.0, _island)


## The island: a mound with a weeping willow and the crescent moon that lights the lake.
static func _island(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[3.3, -0.05], [3.0, 0.22], [2.2, 0.55], [1.0, 0.82], [0.0, 0.88]], Color("f2dfae"), 18, Color("86cf62")))
	for i in 11:
		var a := TAU * i / 11.0
		var s := 0.6 + 0.6 * Wild.dice(i, 6.0)
		Wild.rock(k, Vector3(cos(a) * 2.95, 0.12, sin(a) * 2.95), Vector3(s * 1.3, s, s * 1.1), i + 40, 0.5, Wild.STONE_COL, 6, 3)
	var top := Vector3(-0.5, 4.7, -0.2)
	k.of(TownKit.PAINT, func() -> void:
		k.tube([Vector3(-1.2, 0.5, -0.6), Vector3(-1.5, 1.5, -0.7), Vector3(-1.0, 2.8, -0.5), top], [0.62, 0.42, 0.36, 0.2], TownKit.BARK, 8, TownKit.BARK.lightened(0.16))
		for b: Array in [[Vector3(1.3, 5.3, 0.6)], [Vector3(-2.5, 5.0, 0.7)], [Vector3(-0.9, 5.4, -2.1)]]:
			k.tube([Vector3(-1.0, 2.8, -0.5), (Vector3(-0.9, 4.2, -0.4)).lerp(b[0], 0.45), b[0]], [0.24, 0.16, 0.06], TownKit.BARK, 5))
	var leaf := Color("dcf8b4")
	var low := Color("7fcfa0")
	for p: Array in [[Vector3(-0.7, 6.0, -0.4), 3.6, 2.2], [Vector3(1.0, 5.5, 0.6), 2.6, 1.8], [Vector3(-2.4, 5.3, 0.6), 2.6, 1.8], [Vector3(-0.8, 5.5, -2.0), 2.6, 1.8]]:
		k.foliage(p[0], Vector3(p[1], p[2], p[1]), leaf, low, 2.4, (p[0] as Vector3).x, 9, 5)
	var free := k.sway
	k.sway = 1.8
	for i in 26:
		var a := TAU * i / 26.0
		# The curtain opens to the south-east, where the moon hangs.
		var ahead := absf(angle_difference(a, 0.75))
		var r := 2.3 + 0.35 * sin(i * 2.3)
		var long := 3.6 + 0.9 * sin(i * 1.7)
		if ahead < 0.95:
			long = 1.5
		var foot := Vector3(-0.7 + cos(a) * r, 5.95 - long * 0.5, -0.4 + sin(a) * r)
		k.foliage(foot, Vector3(0.5, long, 0.5), leaf.lightened(0.1), low, 4.0, i * 1.3, 5, 5)
	k.sway = free
	# The moon on its curl of gold.
	var hang := Vector3(1.55, 2.75, 1.45)
	var turn := Basis(Vector3.UP, PI * 0.62)
	k.of(TownKit.GOLD, func() -> void:
		k.tube([Vector3(1.0, 0.6, 1.9), Vector3(0.7, 2.0, 2.2), Vector3(0.6, 3.6, 2.2), Vector3(1.1, 4.55, 1.8), Vector3(1.65, 4.45, 1.35), Vector3(1.6, 4.05, 1.4)], [0.13, 0.09, 0.08, 0.07, 0.05, 0.03], TownKit.TRIM_GOLD, 6)
		k.post(Vector3(1.6, 4.1, 1.4), hang + Vector3(0, 1.0, 0), 0.02, 0.02, TownKit.TRIM_GOLD, 3))
	Wild.moon(k, hang, turn, 1.0, 0.36, Color("ffe08a"))
	Wild.star(k, hang + turn * Vector3(0.42, 0.05, 0), turn, 0.27)
	k.light(hang, Color("ffdf90"), 2.2)
	for s: Array in [[Vector3(-0.2, 0.75, 1.5), 0.5, 0.9, 0], [Vector3(0.4, 0.7, 1.9), 0.3, 0.55, 1], [Vector3(1.9, 0.5, -0.9), 0.55, 1.0, 1]]:
		k.mushroom(s[0], s[1], s[2], Color("ff8fc8") if s[3] else Color("7fd8ff"), Color("fff6e6"), true, 1.0)
	k.flowers(Vector3(0.9, 0.62, 0.2), 1.3, [Color("ffffff"), Color("ffd9f0"), Color("fff0a0")], 14, 0.4, 5)


## The landmark: a red mushroom of three storeys, 15 m high, with small ones grown on it, a
## stair winding round it and balconies under its lanterns.
static func _giant(t: TownBuild) -> void:
	# Beside the willow as one comes in from the plaza, not behind it.
	var at := L + Vector3(-26.5, 0, 11.5)
	t.piece("GiantMushroom", at, PI * 0.63, func(k: TownKit) -> void:
		var wall := [[3.75, 0.0], [3.35, 0.8], [3.0, 2.2], [2.85, 4.6], [2.65, 6.6], [2.4, 8.4], [2.5, 9.6], [3.1, 10.6]]
		House.stem(k, wall, House.PLASTER, 20, 0.6)
		House.cap(k, Vector3(0, 9.5, 0), 7.2, 5.8, House.RED, {"neck": 2.7, "lean": Vector3(0.9, 0.2, -0.4), "sides": 32, "rows": 10, "full": 0.80, "phase": 1.0, "droop": 0.12, "dormers": [[-0.62, 0.22, 0.62], [0.5, 0.30, 0.62], [2.4, 0.3, 0.6]]})
		# The ground floor: the great door under its porch, windows either side.
		House.door(k, House.on_wall(wall, 0.0, 0.0, 0.12), Basis.IDENTITY, 1.2, Color("2f9a94"), House.FRAME, 3)
		House.porch(k, House.on_wall(wall, 0.0, 0.0, 0.2), Basis.IDENTITY, 3.2, 3.1, House.HONEY, 0.9)
		for a: float in [-0.95, -1.9]:
			House.window(k, House.on_wall(wall, a, 1.9), House.turn_to(a), 0.52, House.FRAME, PINKS)
		# The stair starts right of the door and comes round to the front balcony.
		House.stair(k, wall, 0.78, 0.0, TAU - 1.15, 4.9, 1.25)
		House.balcony(k, wall, 4.9, 1.7, -1.2, 1.1)
		House.stair(k, wall, 1.1, 4.9, 1.1 + 3.6, 8.2, 0.95)
		# First floor: a door and windows onto the balcony; the second under the cap.
		House.door(k, House.on_wall(wall, 0.15, 4.9, 0.06), House.turn_to(0.15), 0.85, Color("d9506a"), House.FRAME, 0)
		for a: float in [-0.62, 0.88]:
			House.window(k, House.on_wall(wall, a, 6.2), House.turn_to(a), 0.42)
		for a: float in [-0.35, 0.42, 1.9, 3.2]:
			House.window(k, House.on_wall(wall, a, 8.3), House.turn_to(a), 0.46)
		House.window(k, House.on_wall(wall, 2.0, 4.4), House.turn_to(2.0), 0.45)
		# Small mushrooms grown out of its side, each a room of its own.
		_bud(k, wall, 1.05, 2.4, 2.5, 1.9, 1.75, House.HONEY)
		_bud(k, wall, -1.42, 3.5, 2.1, 2.3, 1.55, House.TEAL)
		_bud(k, wall, -0.75, 6.9, 1.3, 1.1, 1.0, House.VIOLET)
		House.creeper(k, wall, -0.55, 0.2, -0.95, 4.4, [Color("ff8fbf"), Color("ffffff")])
		# Dormers, the chimney and a golden star on top.
		House.chimney(k, Vector3(-3.6, 13.4, -1.6), 1.9, Vector3(-0.18, 0, 0.05), House.HONEY, 0.46)
		k.of(TownKit.GOLD, func() -> void: k.post(Vector3(0.9, 15.2, -0.4), Vector3(0.9, 16.6, -0.4), 0.07, 0.04, TownKit.TRIM_GOLD, 5))
		Wild.star(k, Vector3(0.9, 17.0, -0.4), Basis.IDENTITY, 0.6)
		k.light(Vector3(0.9, 17.0, -0.4), Color("ffe9a8"), 1.6)
		# Lanterns on long strings from the rim.
		for i in 7:
			var a := -1.35 + i * 0.45
			var long := 1.2 + 1.5 * absf(sin(i * 1.9))
			var hook := Vector3(sin(a) * 6.2, 9.1, cos(a) * 6.2)
			k.of(TownKit.PAINT, func() -> void: k.post(hook, hook - Vector3(0, long, 0), 0.018, 0.018, Color("7d553c"), 3))
			k.lantern(hook - Vector3(0, long, 0), [TownKit.WARM_LIGHT, Color("ff9fc8"), Color("8fe9e0")][i % 3], 1.35)
		House.mailbox(k, Vector3(-1.9, 0, 5.4), 0.3, House.RED)
		k.barrel(House.on_wall(wall, -0.62, 0.0, 0.8), 0.4, 0.95, House.PLANK)
		k.crate(House.on_wall(wall, -1.25, 0.0, 1.0), 0.8, 0.4, House.PLANK), {"view": TownBuild.SKYLINE})
	t.solid_round(at, 4.6, 6.0)


## A small mushroom grown out of a wall at angle `a`, its foot at `y`: a bent stem `h` high,
## a lit window, a cap of radius `r`.
static func _bud(k: TownKit, wall: Array, a: float, y: float, out: float, h: float, r: float, cols: Array) -> void:
	var turn := House.turn_to(a)
	var from := House.on_wall(wall, a, y, -0.4)
	var far := House.on_wall(wall, a, y + h * 0.42, out * 0.75)
	var top := House.on_wall(wall, a, y + h, out * 0.9)
	k.of(TownKit.PAINT, func() -> void: k.tube([from, from.lerp(far, 0.55) + Vector3(0, -0.12, 0), far, top + Vector3(0, r * 0.2, 0)], [r * 0.42, r * 0.44, r * 0.52, r * 0.44], House.PLASTER.darkened(0.05), 10, House.PLASTER.lightened(0.1)))
	House.window(k, far + turn * Vector3(0, r * 0.28, r * 0.47), turn, r * 0.25)
	k.on(top, turn, func() -> void: House.cap(k, Vector3.ZERO, r, r * 0.82, cols, {"sides": 15, "rows": 6, "neck": r * 0.36, "phase": a, "bands": House.FEW, "dots": 1.2}))


## The twins on the north shore: violet and tall, teal and stout, a bridge between them.
static func _twins(t: TownBuild) -> void:
	var a_at := Vector3(-4.6, 0, 0)
	var b_at := Vector3(4.6, 0, 0.6)
	var at := L + Vector3(1.0, 0, -24.5)
	t.piece("Twins", at, 0.0, func(k: TownKit) -> void:
		k.on(a_at, 0.0, func() -> void:
			var wall := [[2.1, 0.0], [1.8, 0.7], [1.55, 2.4], [1.45, 4.2], [1.6, 5.2], [2.0, 5.9]]
			House.stem(k, wall)
			House.cap(k, Vector3(0, 5.0, 0), 3.7, 4.2, House.VIOLET, {"full": 1.25, "lean": Vector3(-0.7, 0.3, 0.2), "neck": 1.7, "phase": 2.0, "sides": 22, "dots": 0.9, "dormers": [[-0.1, 0.34, 0.42]]})
			House.door(k, House.on_wall(wall, -0.25, 0.0, 0.10), House.turn_to(-0.25), 0.98, Color("ffb648"))
			House.window(k, House.on_wall(wall, -0.2, 3.7), House.turn_to(-0.2), 0.44, House.FRAME, BLUES)
			House.window(k, House.on_wall(wall, 1.0, 1.9), House.turn_to(1.0), 0.36)
			House.window(k, House.on_wall(wall, -1.4, 3.0), House.turn_to(-1.4), 0.4)
			House.creeper(k, wall, 0.55, 0.2, 0.45, 4.4, BLUES, 8)
			House.chimney(k, Vector3(-1.9, 7.2, -0.8), 1.2, Vector3(-0.2, 0, 0), House.ROSE))
		k.on(b_at, 0.0, func() -> void:
			var wall := [[2.9, 0.0], [2.8, 0.9], [2.45, 2.4], [2.3, 3.6], [2.6, 4.5]]
			House.stem(k, wall)
			House.cap(k, Vector3(0, 3.8, 0), 4.7, 3.2, House.TEAL, {"full": 0.72, "neck": 2.4, "phase": 4.0, "sides": 24, "lean": Vector3(0.4, 0, 0), "dormers": [[0.12, 0.34, 0.5], [2.4, 0.3, 0.5]]})
			House.door(k, House.on_wall(wall, 0.1, 0.0, 0.10), House.turn_to(0.1), 1.05, Color("f0698c"))
			House.window(k, House.on_wall(wall, -0.72, 1.75), House.turn_to(-0.72), 0.48, House.FRAME, PINKS)
			House.window(k, House.on_wall(wall, 0.95, 1.75), House.turn_to(0.95), 0.48, House.FRAME, PINKS)
			House.window(k, House.on_wall(wall, 2.4, 1.75), House.turn_to(2.4), 0.44, House.FRAME, PINKS)
			House.chimney(k, Vector3(2.0, 6.0, -1.2), 1.2, Vector3(0.15, 0, 0), House.VIOLET))
		# The bridge from the tall one's side to the stout one's roof.
		var from := a_at + Vector3(1.3, 3.0, 0.4)
		var to := b_at + Vector3(-2.3, 3.0, 0.2)
		k.of(TownKit.PAINT, func() -> void:
			var rails := [[], []]
			var n := 14
			for i in n + 1:
				var s := float(i) / n
				var p := from.lerp(to, s) + Vector3(0, 0.55 * sin(s * PI), 0)
				k.box(p, Vector3(0.36, 0.10, 1.2), House.PLANK.lightened(0.18 + 0.12 * (i % 2)), Basis(Vector3.BACK, 0.35 * cos(s * PI)))
				for side in 2:
					var z := 0.56 * (side * 2 - 1)
					rails[side].append(p + Vector3(0, 0.85, z))
					if i % 2 == 0:
						k.post(p + Vector3(0, 0, z), p + Vector3(0, 0.85, z), 0.04, 0.035, TownKit.IVORY, 4)
			var rad := []
			rad.resize(n + 1)
			rad.fill(0.055)
			for side in 2:
				k.tube(rails[side], rad, TownKit.IVORY, 5))
		var mid := from.lerp(to, 0.5) + Vector3(0, 0.45, 0.6)
		k.lantern(mid + Vector3(-1.0, -0.1, 0), TownKit.WARM_LIGHT, 1.1)
		k.lantern(mid + Vector3(0.9, -0.1, 0), Color("ff9fc8"), 1.1)
		k.bunting(a_at + Vector3(1.5, 4.7, 1.2), b_at + Vector3(-3.6, 4.0, 2.4), [Color("ff8fbf"), Color("ffd977"), Color("7fe0d2"), Color("bd9aff")], 0.5)
		House.mailbox(k, a_at + Vector3(-1.4, 0, 3.0), -0.2, House.VIOLET)
		House.washing(k, b_at + Vector3(4.0, 0, 2.4), b_at + Vector3(7.6, 0, 1.4), [Color("ffffff"), Color("ff9fb8"), Color("8fd0ff")])
		k.bench(b_at + Vector3(-1.9, 0, 3.6), Basis(Vector3.UP, -0.4), 1.6, House.PLANK)
		k.barrel(a_at + Vector3(2.2, 0, 1.3), 0.38, 0.85, House.PLANK))
	t.solid_round(at + a_at, 2.3)
	t.solid_round(at + b_at, 3.1)


## The stout honey house on the east shore, a small one leaning on it.
static func _honey(t: TownBuild) -> void:
	var at := L + Vector3(24.5, 0, -10.0)
	t.piece("HoneyHouse", at, -PI * 0.5 - 0.15, func(k: TownKit) -> void:
		var wall := [[3.0, 0.0], [3.1, 1.0], [2.75, 2.4], [2.4, 3.2], [2.7, 4.0]]
		House.stem(k, wall, Color("fff1d2"))
		House.cap(k, Vector3(0, 3.3, 0), 4.9, 3.6, House.HONEY, {"full": 0.9, "neck": 2.5, "phase": 0.6, "sides": 24, "lean": Vector3(-0.5, 0, 0.3), "dormers": [[-0.1, 0.32, 0.52], [-2.5, 0.30, 0.52]]})
		House.door(k, House.on_wall(wall, 0.0, 0.0, 0.10), Basis.IDENTITY, 1.08, Color("4d8be0"))
		for a: float in [-0.85, 0.85]:
			House.window(k, House.on_wall(wall, a, 1.7), House.turn_to(a), 0.5, House.FRAME, SUNNY)
		House.chimney(k, Vector3(1.8, 5.8, -1.0), 1.5, Vector3(0.12, 0, 0), House.RED, 0.4)
		# The little one at its side.
		k.on(Vector3(4.0, 0, 1.2), 0.35, func() -> void:
			var small := [[1.2, 0.0], [1.0, 1.0], [0.9, 1.9], [1.1, 2.4]]
			House.stem(k, small, House.PLASTER, 12, 0.4)
			House.cap(k, Vector3(0, 2.0, 0), 2.0, 1.9, House.ROSE, {"sides": 18, "rows": 6, "phase": 3.0, "neck": 1.0})
			House.window(k, House.on_wall(small, 0.0, 1.25), Basis.IDENTITY, 0.34, House.FRAME, PINKS))
		House.window(k, House.on_wall(wall, -2.5, 1.7), House.turn_to(-2.5), 0.46, House.FRAME, PINKS)
		House.creeper(k, wall, -0.45, 0.2, -0.50, 3.0, SUNNY, 6)
		House.mailbox(k, Vector3(-1.9, 0, 4.4), 0.2, House.HONEY)
		k.barrel(Vector3(-3.0, 0, 2.2), 0.4, 0.95, House.PLANK)
		k.barrel(Vector3(-3.6, 0, 1.5), 0.34, 0.75, House.PLANK)
		k.of(TownKit.PAINT, func() -> void: k.ball(Vector3(-3.0, 1.0, 2.2), Vector3(0.7, 0.4, 0.7), Color("ff9a4a"), Color("e0662a"), 8, 4)))
	t.solid_round(at, 3.3)
	t.solid_round(at + Vector3(4.0, 0, 1.2).rotated(Vector3.UP, -PI * 0.5 - 0.15), 1.3)


## A slim red one, two storeys, a balcony and a ladder to its roof.
static func _spire(t: TownBuild) -> void:
	var at := L + Vector3(23.5, 0, 8.0)
	t.piece("SpireHouse", at, -PI * 0.5 + 0.25, func(k: TownKit) -> void:
		var wall := [[1.95, 0.0], [1.6, 0.9], [1.35, 2.6], [1.3, 4.4], [1.75, 5.6]]
		House.stem(k, wall)
		House.cap(k, Vector3(0, 4.7, 0), 3.3, 3.0, House.RED, {"full": 0.95, "neck": 1.5, "phase": 5.0, "lean": Vector3(0.5, 0.2, 0.2), "sides": 24})
		House.door(k, House.on_wall(wall, 0.0, 0.0, 0.10), Basis.IDENTITY, 0.95, Color("8a5ad8"))
		House.balcony(k, wall, 3.0, 1.0, -1.0, 1.0)
		House.door(k, House.on_wall(wall, 0.0, 3.0, 0.04), Basis.IDENTITY, 0.62, Color("ffb648"), House.FRAME, 0)
		House.window(k, House.on_wall(wall, -0.95, 1.5), House.turn_to(-0.95), 0.36, House.FRAME, PINKS)
		House.window(k, House.on_wall(wall, 1.0, 1.5), House.turn_to(1.0), 0.36, House.FRAME, PINKS)
		House.ladder(k, Vector3(2.4, 0, 1.4), Vector3(1.75, 3.1, 1.1), Vector3(0.5, 0, -0.85).normalized())
		House.chimney(k, Vector3(-1.2, 6.6, -0.6), 1.0, Vector3(-0.2, 0, 0), House.TEAL, 0.3)
		k.lantern(Vector3(-1.0, 2.75, 2.1), TownKit.WARM_LIGHT, 1.0)
		k.lantern(Vector3(1.0, 2.75, 2.1), TownKit.WARM_LIGHT, 1.0)
		House.washing(k, Vector3(-2.4, 0, 1.6), Vector3(-6.0, 0, 0.6), [Color("ffe08a"), Color("8fd0ff"), Color("ffffff"), Color("ff9fb8")])
		House.mailbox(k, Vector3(1.5, 0, 3.1), -0.2, House.RED))
	t.solid_round(at, 2.1)


## The teal house of two caps, one over the other.
static func _pagoda(t: TownBuild) -> void:
	var at := L + Vector3(15.5, 0, 17.0)
	t.piece("PagodaHouse", at, PI + 0.72, func(k: TownKit) -> void:
		var wall := [[2.4, 0.0], [2.2, 0.9], [2.0, 2.2], [2.2, 3.2]]
		House.stem(k, wall, Color("fdf3e4"))
		House.cap(k, Vector3(0, 2.8, 0), 4.0, 1.9, House.TEAL, {"full": 0.8, "neck": 2.0, "phase": 1.6, "sides": 26, "rows": 6, "dots": 0.9})
		var upper := [[1.6, 4.0], [1.35, 4.8], [1.3, 5.6], [1.6, 6.2]]
		k.tower(Vector3.ZERO, upper, House.PLASTER, TownKit.PAINT, 14)
		House.cap(k, Vector3(0, 5.7, 0), 2.7, 2.7, House.TEAL, {"full": 1.1, "neck": 1.4, "phase": 0.2, "sides": 22, "lean": Vector3(0.4, 0.2, 0)})
		House.door(k, House.on_wall(wall, 0.0, 0.0, 0.10), Basis.IDENTITY, 1.0, Color("e4566e"))
		for a: float in [-0.9, 0.9]:
			House.window(k, House.on_wall(wall, a, 1.6), House.turn_to(a), 0.42, House.FRAME, PINKS)
		for a: float in [-0.6, 0.6, 2.2]:
			House.window(k, House.on_wall(upper, a, 5.0), House.turn_to(a), 0.34)
		House.chimney(k, Vector3(-1.9, 4.4, -1.2), 1.2, Vector3(-0.2, 0, 0), House.HONEY, 0.32)
		for i in 5:
			var a := -1.2 + 0.6 * i
			k.lantern(Vector3(sin(a) * 3.6, 2.62, cos(a) * 3.6), [TownKit.WARM_LIGHT, Color("8fe9e0")][i % 2], 0.8)
		k.crate(Vector3(-2.6, 0, 1.9), 0.75, 0.3, House.PLANK)
		k.crate(Vector3(-3.3, 0, 1.4), 0.6, 0.8, House.PLANK)
		House.mailbox(k, Vector3(1.7, 0, 3.3), -0.2, House.TEAL))
	t.solid_round(at, 2.6)


## The violet bell across the promenade in the west.
static func _bell(t: TownBuild) -> void:
	var at := L + Vector3(-29.5, 0, -7.0)
	t.piece("BellHouse", at, PI * 0.5 + 0.1, func(k: TownKit) -> void:
		var wall := [[2.3, 0.0], [2.2, 0.8], [1.85, 2.2], [1.75, 3.4], [2.0, 4.0]]
		House.stem(k, wall)
		House.cap(k, Vector3(0, 3.0, 0), 3.4, 5.0, House.VIOLET, {"full": 0.95, "rise": 0.8, "neck": 1.9, "phase": 2.4, "droop": 0.05, "wave": 0.06, "lean": Vector3(0.9, 0, 0.3), "dot": Color("fff0c4"), "sides": 22, "dormers": [[0.0, 0.26, 0.46]]})
		House.door(k, House.on_wall(wall, 0.0, 0.0, 0.10), Basis.IDENTITY, 0.98, Color("2f9a94"))
		for a: float in [-0.95, 0.95]:
			House.window(k, House.on_wall(wall, a, 1.6), House.turn_to(a), 0.38, House.FRAME, BLUES)
		House.creeper(k, wall, 0.55, 0.1, 0.62, 2.7, PINKS, 5)
		k.on(Vector3(-3.1, 0, 1.0), -0.3, func() -> void:
			k.mushroom(Vector3.ZERO, 1.3, 2.5, House.HONEY[0], House.DOTS, false, 0.4)
			k.mushroom(Vector3(-1.2, 0, 0.6), 0.7, 1.4, House.HONEY[0], House.DOTS, false, 1.4))
		House.mailbox(k, Vector3(1.6, 0, 3.2), 0.0, House.VIOLET))
	t.solid_round(at, 2.5)


## The rose-pink pair south of the promenade.
static func _rosy(t: TownBuild) -> void:
	var at := L + Vector3(-3.0, 0, 35.0)
	t.piece("RosyHouse", at, PI - 0.1, func(k: TownKit) -> void:
		var wall := [[2.5, 0.0], [2.4, 0.9], [2.0, 2.4], [2.1, 3.4]]
		House.stem(k, wall)
		House.cap(k, Vector3(0, 2.9, 0), 4.2, 3.3, House.ROSE, {"full": 0.75, "neck": 2.1, "phase": 3.3, "sides": 24, "lean": Vector3(-0.3, 0, 0), "dormers": [[0.15, 0.33, 0.46]]})
		House.door(k, House.on_wall(wall, 0.0, 0.0, 0.10), Basis.IDENTITY, 1.0, Color("3fae7a"))
		for a: float in [-0.9, 0.9]:
			House.window(k, House.on_wall(wall, a, 1.65), House.turn_to(a), 0.44, House.FRAME, PINKS)
		House.chimney(k, Vector3(-1.6, 5.2, -0.8), 1.2, Vector3(-0.15, 0, 0), House.AZURE)
		k.on(Vector3(-4.6, 0, 0.6), 0.2, func() -> void:
			var slim := [[1.35, 0.0], [1.1, 1.2], [0.95, 3.0], [1.2, 3.8]]
			House.stem(k, slim, House.PLASTER, 12, 0.4)
			House.cap(k, Vector3(0, 3.2, 0), 2.3, 2.2, House.AZURE, {"full": 1.0, "neck": 1.05, "phase": 0.8, "sides": 20, "rows": 7})
			House.door(k, House.on_wall(slim, 0.0, 0.0, 0.08), Basis.IDENTITY, 0.75, Color("ffb648"), House.FRAME, 1)
			House.window(k, House.on_wall(slim, 0.0, 2.5), Basis.IDENTITY, 0.32))
		House.washing(k, Vector3(3.2, 0, 1.6), Vector3(6.6, 0, 0.8), [Color("fff0a8"), Color("ffffff"), Color("ff9fb8")])
		k.bench(Vector3(-2.2, 0, 2.9), Basis(Vector3.UP, -0.5), 1.5, House.PLANK))
	t.solid_round(at, 2.7)
	t.solid_round(at + Vector3(-4.6, 0, 0.6).rotated(Vector3.UP, PI - 0.1), 1.5)


## The fisherman's hut on stilts in the south-east of the lake, its jetty and his things;
## the landing at the end of the way from the plaza; the boats.
static func _hut(t: TownBuild) -> void:
	t.piece("FishersHut", L, 0.0, func(k: TownKit) -> void:
		k.on(Vector3(6.8, 0, 8.0), PI * 0.75 + 0.35, func() -> void:
			for x: float in [-1.8, 1.8]:
				for z: float in [-1.8, 1.8]:
					k.of(TownKit.PAINT, func() -> void: k.post(Vector3(x * 1.05, -0.1, z * 1.05), Vector3(x, 1.2, z), 0.15, 0.13, Color("7d553c"), 6))
			k.block(Vector3(0, 1.1, 0), Vector3(4.6, 0.2, 4.6), House.PLANK.lightened(0.2), TownKit.WOOD)
			k.on(Vector3(-0.2, 1.2, -0.4), 0.0, func() -> void:
				var wall := [[1.55, 0.0], [1.5, 1.2], [1.35, 2.2], [1.5, 2.7]]
				k.tower(Vector3.ZERO, wall, Color("e9c79a"), TownKit.WOOD, 12)
				House.cap(k, Vector3(0, 2.2, 0), 2.5, 2.0, House.AZURE, {"full": 0.9, "neck": 1.4, "phase": 1.2, "sides": 22, "rows": 7})
				House.door(k, House.on_wall(wall, 0.0, 0.0, 0.05), Basis.IDENTITY, 0.8, Color("e4566e"), House.FRAME, 0)
				House.window(k, House.on_wall(wall, -1.3, 1.3), House.turn_to(-1.3), 0.36)
				House.window(k, House.on_wall(wall, 1.3, 1.3), House.turn_to(1.3), 0.36)
				House.chimney(k, Vector3(0.9, 3.4, -0.7), 0.9, Vector3(0.2, 0, 0), House.RED, 0.26))
			k.rail(Vector3(-2.2, 1.2, 2.2), Vector3(-2.2, 1.2, -2.2), 0.8)
			k.rail(Vector3(2.2, 1.2, 2.2), Vector3(2.2, 1.2, -2.2), 0.8)
			k.barrel(Vector3(1.7, 1.2, 1.3), 0.32, 0.7, House.PLANK)
			# The rod over the water, a line of fish drying.
			k.of(TownKit.PAINT, func() -> void:
				k.tube([Vector3(-2.1, 1.7, 1.0), Vector3(-3.3, 2.9, 1.3), Vector3(-4.6, 3.3, 1.6)], [0.05, 0.035, 0.015], House.FRAME, 4)
				k.post(Vector3(-4.6, 3.3, 1.6), Vector3(-4.6, 0.1, 1.6), 0.008, 0.008, TownKit.IVORY, 3)
				k.ball(Vector3(-4.6, 0.12, 1.6), Vector3.ONE * 0.2, Color("ff5a6a"), Color("ffffff"), 6, 4)
				for i in 4:
					var p := Vector3(2.25, 1.75, -1.6 + i * 0.75)
					k.ball(p, Vector3(0.08, 0.42, 0.2), Color("8fd0ff"), Color("ffb0a0"), 5, 4)
					k.tri(p + Vector3(0, -0.18, 0), p + Vector3(0, -0.36, -0.12), p + Vector3(0, -0.36, 0.12), Color("ffb0a0"), Color("ff8f7a"), Color("ff8f7a")))
			k.lantern(Vector3(1.5, 3.3, 1.2), TownKit.WARM_LIGHT, 1.1))
		# His jetty to the south-east bank.
		_jetty(k, Vector3(9.9, 0, 10.1), Vector3(8.3, 0, 8.6), 1.5)
		# The landing where the way from the plaza ends.
		_jetty(k, Vector3(9.6, 0, -9.6), Vector3(6.1, 0, -6.1), 2.0)
		# West: a small one for the giant's folk.
		_jetty(k, Vector3(-10.0, 0, 9.4), Vector3(-7.6, 0, 7.1), 1.5)
		k.on(Vector3(8.6, 0.02, -5.0), PI * 0.25 + 0.15, func() -> void:
			Wild.boat(k, 3.6, 1.5, Color("ff7f8f"))
			k.on(Vector3(0, 0.3, -0.2), 0.0, func() -> void:
				k.of(TownKit.PAINT, func() -> void: k.post(Vector3.ZERO, Vector3(0, 1.9, 0), 0.05, 0.04, TownKit.IVORY, 5))
				House.cap(k, Vector3(0, 1.75, 0), 1.0, 0.65, House.HONEY, {"sides": 13, "rows": 5, "neck": 0.1, "bands": House.FEW}))
			k.lantern(Vector3(0, 1.35, 1.62), TownKit.WARM_LIGHT, 0.8)
			k.of(TownKit.GOLD, func() -> void: k.tube([Vector3(0, 0.7, 1.7), Vector3(0, 1.3, 1.85), Vector3(0, 1.38, 1.6)], [0.035, 0.03, 0.02], TownKit.TRIM_GOLD, 4)))
		k.on(Vector3(3.3, 0.02, -8.4), PI * 0.25 + 0.6, func() -> void: Wild.boat(k, 3.2, 1.35, Color("4fb8d8"), TownKit.IVORY))
		k.on(Vector3(-8.7, 0.02, 4.6), 0.9, func() -> void: Wild.boat(k, 3.0, 1.3, Color("8f6ae0")))
		# Stepping stones from the south shore to the island.
		for i in 7:
			var s := i / 6.0
			Wild.slab(k, Vector3(lerpf(-1.6, -0.6, s) + 0.45 * sin(i * 1.9), 0.0, lerpf(11.6, 3.9, s)), 0.62 + 0.10 * sin(i * 2.0), 0.24, Wild.STONE_COL.lightened(0.15), i))


## Planks on posts from the bank `a` over the water to `b`, lanterns at its end, a chain of
## flowers and barrels where it starts.
static func _jetty(k: TownKit, a: Vector3, b: Vector3, wide: float) -> void:
	var along := (b - a).normalized()
	var side := Vector3(-along.z, 0, along.x)
	var length := a.distance_to(b)
	var yaw := atan2(along.x, along.z)
	k.block(a.lerp(b, 0.5) + Vector3(0, 0.42, 0), Vector3(0.1, 0.1, 0.1), House.FRAME, TownKit.WOOD)
	k.of(TownKit.PAINT, func() -> void:
		var n := int(length / 0.42)
		for i in n:
			k.box(a + along * (i + 0.5) * length / n + Vector3(0, 0.46, 0), Vector3(wide * (1.0 + 0.06 * sin(i * 2.7)), 0.09, length / n * 0.88), House.PLANK.lightened(0.16 + 0.14 * Wild.dice(i, wide)), Basis(Vector3.UP, yaw), 0.1)
		for s: float in [-1.0, 1.0]:
			for f: float in [0.05, 0.52, 0.97]:
				var p := a.lerp(b, f) + side * s * (wide * 0.5 + 0.02)
				k.post(p + Vector3(0, -0.1, 0), p + Vector3(0, 1.0, 0), 0.10, 0.085, House.FRAME, 6)
				k.lathe(p + Vector3(0, 0.98, 0), [[0.13, 0.0], [0.15, 0.06], [0.0, 0.14]], TownKit.IVORY, 6)
			k.tube([a.lerp(b, 0.05) + side * s * wide * 0.5 + Vector3(0, 0.9, 0), a.lerp(b, 0.28) + side * s * wide * 0.5 + Vector3(0, 0.66, 0), a.lerp(b, 0.52) + side * s * wide * 0.5 + Vector3(0, 0.9, 0), a.lerp(b, 0.75) + side * s * wide * 0.5 + Vector3(0, 0.66, 0), a.lerp(b, 0.97) + side * s * wide * 0.5 + Vector3(0, 0.9, 0)], [0.03, 0.03, 0.03, 0.03, 0.03], Color("f0dcae"), 4))
	var end := b + side * (wide * 0.5 + 0.02)
	k.of(TownKit.PAINT, func() -> void: k.tube([end + Vector3(0, 0.9, 0), end + Vector3(0, 2.1, 0), end + along * 0.35 + Vector3(0, 2.5, 0)], [0.06, 0.05, 0.03], House.FRAME, 5))
	k.lantern(end + along * 0.35 + Vector3(0, 2.5, 0), TownKit.WARM_LIGHT, 1.1)


## The way in: two tall mushrooms leaning together over the road, the village's name between.
static func _gate(t: TownBuild) -> void:
	var at := Vector3(-43.0, 0, 43.0)
	t.piece("VillageGate", at, PI * 0.75, func(k: TownKit) -> void:
		for s: float in [-1.0, 1.0]:
			var foot := Vector3(s * 4.7, 0, 0)
			k.of(TownKit.PAINT, func() -> void: k.tube([foot, foot + Vector3(s * 0.4, 1.6, 0), foot + Vector3(s * 0.25, 3.4, 0), foot + Vector3(-s * 0.65, 5.0, 0)], [0.66, 0.44, 0.36, 0.30], House.PLASTER.darkened(0.06), 10, House.PLASTER))
			k.on(foot + Vector3(-s * 0.75, 4.85, 0), Basis(Vector3.BACK, s * 0.30), func() -> void: House.cap(k, Vector3.ZERO, 2.0 if s < 0.0 else 1.75, 1.6, House.RED if s < 0.0 else House.TEAL, {"sides": 20, "rows": 7, "neck": 0.35, "phase": s}))
			House.window(k, foot + Vector3(s * 0.38, 1.6, 0.44), Basis.IDENTITY, 0.2, House.FRAME)
			k.mushroom(foot + Vector3(s * 0.9, 0, 0.7), 0.55, 1.1, House.HONEY[0] if s < 0.0 else House.VIOLET[0])
			k.mushroom(foot + Vector3(s * 0.2, 0, 1.0), 0.34, 0.65, House.ROSE[0])
			k.foliage(foot + Vector3(s * 0.7, 0.3, -0.5), Vector3(1.7, 1.0, 1.4), TownKit.GRASS, TownKit.GRASS_LOW, 2.6, s, 8, 4)
			k.flowers(foot + Vector3(0, 0.05, 0.9), 0.8, PINKS, 7, 0.55, 2)
		# The board on its ropes, a garland of leaves over it.
		k.of(TownKit.PAINT, func() -> void:
			k.tube([Vector3(-3.7, 4.95, 0), Vector3(-1.8, 5.45, 0), Vector3(0, 5.6, 0), Vector3(1.8, 5.45, 0), Vector3(3.7, 4.95, 0)], [0.12, 0.11, 0.10, 0.11, 0.12], Color("7a8f4a"), 6)
			for s: float in [-1.0, 1.0]:
				k.post(Vector3(s * 1.7, 5.4, 0), Vector3(s * 1.7, 5.0, 0), 0.03, 0.03, Color("7d553c"), 4))
		k.block(Vector3(0, 4.5, 0), Vector3(4.3, 0.95, 0.16), Color("a8714a"), TownKit.WOOD)
		k.of(TownKit.GOLD, func() -> void:
			k.tube([Vector3(-2.2, 3.97, 0.06), Vector3(-2.2, 5.03, 0.06), Vector3(2.2, 5.03, 0.06), Vector3(2.2, 3.97, 0.06), Vector3(-2.2, 3.97, 0.06)], [0.06, 0.06, 0.06, 0.06, 0.06], TownKit.TRIM_GOLD, 5))
		for i in 9:
			var x := (i - 4) * 0.82
			k.foliage(Vector3(x, 5.62 - 0.045 * x * x, 0), Vector3(1.0, 0.55, 0.7), TownKit.GRASS, TownKit.GRASS_LOW, 3.0, i, 6, 4)
			k.flower(Vector3(x + 0.2, 5.70 - 0.045 * x * x, 0.36), 0.22, PINKS[i % 3], Color("ffe27a"), Basis(Vector3.RIGHT, 1.2))
		k.lantern(Vector3(-2.6, 5.2, 0), TownKit.WARM_LIGHT, 1.0)
		k.lantern(Vector3(2.6, 5.2, 0), TownKit.WARM_LIGHT, 1.0), {"open": true})
	var side := Vector3(0.707, 0, 0.707)
	t.solid_round(at + side * 4.75, 0.55)
	t.solid_round(at - side * 4.75, 0.55)
	t.sign("หมู่บ้านเห็ด", at + Vector3(0.707, 0, -0.707) * 0.12 + Vector3(0, 4.51, 0), PI * 0.75, 1.5)


## What grows and stands along the shore: lilies, lotus, reeds, lamps, flagstones, toadstools.
static func _shore(t: TownBuild) -> void:
	var pads: Array[Transform3D] = []
	var blooms: Array[Transform3D] = []
	for g: Array in [[-3.4, -9.4, 7], [9.8, 1.6, 7], [-10.2, 0.8, 6], [2.6, 10.2, 4], [-5.0, 9.6, 6], [5.0, -4.4, 3]]:
		for i in int(g[2]):
			var a := i * 2.4
			var r := 0.62 * sqrt(i + 0.3)
			var p := Vector2(L.x + float(g[0]) + cos(a) * r * 1.25, L.z + float(g[1]) + sin(a) * r)
			pads.append(TownBuild.put(p.x, p.y, 0.75 + 0.5 * Wild.dice(i, float(g[0])), a, 0.09))
			if i % 3 == 0:
				blooms.append(TownBuild.put(p.x + 0.1, p.y, 0.8 + 0.4 * Wild.dice(i, 7.0), a, 0.12))
	t.scatter("LilyPads", func(k: TownKit) -> void: Wild.lily_pad(k), pads)
	t.scatter("Lotus", func(k: TownKit) -> void: Wild.lotus(k), blooms)
	var reeds: Array[Transform3D] = []
	for i in 30:
		var a := -0.35 + TAU * i / 30.0 + 0.10 * sin(i * 3.0)
		var free := true
		for gap: float in [-PI * 0.25, 0.82, PI * 0.755, atan2(FALLS.z, FALLS.x)]:
			free = free and absf(angle_difference(a, gap)) > 0.28
		if free and i % 5 != 2:
			reeds.append(TownBuild.put(L.x + cos(a) * 12.5, L.z + sin(a) * 12.5, 0.8 + 0.4 * Wild.dice(i, 2.0), i * 1.3, 0.05))
	t.scatter("Reeds", func(k: TownKit) -> void: Wild.reeds(k), reeds)
	# The way round the lake and to each door.
	var flags: Array[Transform3D] = []
	var way := func(x: float, z: float, i: int) -> void:
		if TownPlan.off_street(Vector2(x, z)) > -0.3:
			flags.append(TownBuild.put(x, z, 0.75 + 0.35 * Wild.dice(i, 4.0), i * 1.1))
	for i in 62:
		var a := TAU * i / 62.0
		if absf(angle_difference(a, atan2(FALLS.z, FALLS.x))) > 0.42:
			way.call(L.x + cos(a) * (15.3 + 0.5 * (i % 2) * 1.6), L.z + sin(a) * (15.3 + 0.5 * (i % 2) * 1.6), i)
	for d: Array in [[Vector3(-3.7, 0, -21.6), Vector3(-2.4, 0, -16.6)], [Vector3(5.9, 0, -20.4), Vector3(4.6, 0, -16.2)], [Vector3(19.4, 0, -7.4), Vector3(16.6, 0, -5.6)], [Vector3(21.2, 0, 7.4), Vector3(16.8, 0, 5.8)], [Vector3(13.6, 0, 14.6), Vector3(12.4, 0, 11.4)]]:
		var n := int((d[0] as Vector3).distance_to(d[1]) / 0.9) + 1
		for i in n + 1:
			var p: Vector3 = L + (d[0] as Vector3).lerp(d[1], float(i) / n)
			way.call(p.x + 0.35 * sin(i * 2.4), p.z + 0.3 * cos(i * 1.9), i + 90)
	t.scatter("Flagstones", func(k: TownKit) -> void: Wild.slab(k, Vector3.ZERO, 0.52, 0.055, Color("d9cfe2")), flags)
	var lamps: Array[Transform3D] = []
	for i in 9:
		var a := -0.62 + TAU * i / 9.0
		var p := Vector2(L.x + cos(a) * 14.4, L.z + sin(a) * 14.4)
		if absf(angle_difference(a, atan2(FALLS.z, FALLS.x))) > 0.4 and TownPlan.off_street(p) > 0.2:
			lamps.append(TownBuild.put(p.x, p.y, 1.0, -a + PI * 0.5))
	t.scatter("ShoreLamps", _shore_lamp, lamps, {"shadow": true})
	_green(t)


## A lamp like a bent mushroom, its cap over a drop of light (it leans to +z).
static func _shore_lamp(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[0.34, 0.0], [0.30, 0.12], [0.14, 0.24]], Wild.STONE_LOW, 7, Wild.STONE_COL)
		k.tube([Vector3(0, 0.1, 0), Vector3(0, 1.2, -0.16), Vector3(0, 2.3, 0.0), Vector3(0, 2.75, 0.45), Vector3(0, 2.62, 0.78)], [0.12, 0.085, 0.07, 0.055, 0.04], TownKit.IVORY.darkened(0.05), 5))
	House.cap(k, Vector3(0, 2.38, 0.80), 0.55, 0.38, House.RED, {"sides": 9, "rows": 4, "neck": 0.08, "bands": House.FEW})
	k.of(TownKit.MAGIC, func() -> void: k.ball(Vector3(0, 2.28, 0.80), Vector3(0.36, 0.40, 0.36), TownKit.WARM_LIGHT.lightened(0.2), TownKit.WARM_LIGHT, 7, 5))
	k.light(Vector3(0, 2.25, 0.80), TownKit.WARM_LIGHT, 1.1)


## Grass, flowers, toadstools and bushes between the houses, off every way.
static func _green(t: TownBuild) -> void:
	var tufts: Array[Transform3D] = []
	var stools: Array[Transform3D] = []
	var big: Array[Transform3D] = []
	var bushes: Array[Transform3D] = []
	for i in 190:
		var a := i * 2.39996
		var r := lerpf(14.6, 31.0, sqrt((i + 0.5) / 190.0))
		var p := Vector2(L.x + cos(a) * r, L.z + sin(a) * r)
		if TownPlan.off_street(p) < 0.5 or p.y < 31.0 or _taken(t, p, 0.35):
			continue
		if i % 9 == 4 and r > 21.0 and TownPlan.off_street(p) > 3.0 and not _taken(t, p, 1.8):
			big.append(TownBuild.put(p.x, p.y, 0.8 + 0.5 * Wild.dice(i, 8.0), a))
		elif i % 7 == 3 and r > 17.5 and not _taken(t, p, 1.0):
			bushes.append(TownBuild.put(p.x, p.y, 0.8 + 0.5 * Wild.dice(i, 3.0), a))
		elif i % 5 == 1:
			stools.append(TownBuild.put(p.x, p.y, 0.8 + 0.6 * Wild.dice(i, 5.0), a))
		elif r < 15.0 or r > 17.0:
			tufts.append(TownBuild.put(p.x, p.y, 0.9 + 0.5 * Wild.dice(i, 6.0), a))
	t.scatter("LakeTufts", func(k: TownKit) -> void: Wild.tuft(k, Color("4fa75a"), Color("b7ea7a"), PINKS), tufts)
	t.scatter("LakeToadstools", func(k: TownKit) -> void: Wild.toadstools(k, House.RED[0]), stools)
	t.scatter("LakeBushes", func(k: TownKit) -> void:
		k.foliage(Vector3(0, 0.45, 0), Vector3(1.7, 1.2, 1.5), Color("c4f4a4"), Color("74c084"), 3.4, 0.0, 8, 5)
		k.foliage(Vector3(0.75, 0.3, 0.35), Vector3(1.1, 0.8, 1.0), Color("d2f8ae"), Color("80ca8a"), 3.6, 1.0, 7, 4)
		for i in 7:
			var a := i * 2.4
			k.flower(Vector3(cos(a) * 0.7, 0.62 + 0.3 * sin(i * 1.7), sin(a) * 0.62), 0.17, PINKS[i % 3], Color("ffe27a"), Basis(Vector3(sin(a), 0, -cos(a)), 0.9)), bushes, {"shadow": true})
	t.scatter("LakeGiants", func(k: TownKit) -> void:
		k.on(Vector3.ZERO, 0.0, func() -> void:
			k.of(TownKit.PAINT, func() -> void: k.tube([Vector3.ZERO, Vector3(0.12, 0.9, 0), Vector3(0, 1.9, 0)], [0.36, 0.24, 0.22], House.PLASTER.darkened(0.06), 8, House.PLASTER))
			House.cap(k, Vector3(0, 1.7, 0), 1.35, 1.1, House.ROSE, {"sides": 13, "rows": 5, "neck": 0.24, "bands": House.FEW, "dots": 1.2}))
		k.mushroom(Vector3(0.95, 0, 0.45), 0.55, 1.15, House.HONEY[0])
		k.mushroom(Vector3(-0.6, 0, 0.75), 0.38, 0.75, House.VIOLET[0]), big, {"shadow": true, "view": TownBuild.NEAR})


## Something solid stands at `p`, or closer than `room` to it.
static func _taken(t: TownBuild, p: Vector2, room: float) -> bool:
	for s: Array in t.solids:
		if s.size() == 2 and p.distance_to(s[0]) < float(s[1]) + room:
			return true
	return false


## A family of ducks swims in a slow round before the falls, all on one turning node.
static func life(t: TownBuild) -> void:
	var family := t.piece("Ducks", L + Vector3(-6.3, 0.08, -3.4), 0.0, func(k: TownKit) -> void:
		Wild.duck(k, Vector3(2.4, 0, 0), PI, 1.25, Color("ffffff"), Color("ffffff"))
		for i in 4:
			var a := 0.46 + i * 0.33
			var r := 2.4 + 0.22 * sin(i * 2.0)
			Wild.duck(k, Vector3(cos(a) * r, 0, sin(a) * r), PI - a, 0.62, Color("ffe27a"), Color("ffe88f"))
		Wild.duck(k, Vector3(-1.7, 0, -1.5), PI - atan2(-1.5, -1.7), 1.15, Color("d8bca0"), Color("4fc49a")), {"view": TownBuild.NEAR, "shadow": false})
	family.create_tween().set_loops().tween_property(family, "rotation:y", TAU, 70.0).from(0.0)
