extends RefCounted
## ป่าเรืองแสง: the glowing wood. Where the way from the plaza ends lies the moon spring, a
## round pool of silver light with a white stag before a standing moon and rune stones round
## it; west of it the tree-house village in the turquoise giant, a rope bridge over to the
## violet one; rose and lilac giants with fairy doors in their roots, shining mushrooms, bell
## flowers, ferns and crystals round the glades. The pet pen (PetPen) builds itself.

const Wild := preload("res://world/town/quarters/wild_kit.gd")
const House := preload("res://world/town/quarters/mushroom_house.gd")
const Wood := preload("res://world/town/quarters/wildwood.gd")

const S := TownPlan.SPRING
## The five great trees.
const HOME_TREE := Vector3(-79.0, 0, -54.0)
const BRIDGE_TREE := Vector3(-70.0, 0, -65.0)
const ROSE_TREE := Vector3(-44.5, 0, -68.0)
const LILAC_TREE := Vector3(-51.0, 0, -30.0)
const NORTH_TREE := Vector3(-62.0, 0, -89.5)
const SILVER := Color("c4e2ff")
## Rune stones round the spring.
const STONES := 8


static func build(t: TownBuild) -> void:
	_home(t)
	await t.pace()
	_bridge(t)
	await t.pace()
	_giants(t)
	await t.pace()
	_spring(t)
	await t.pace()
	_gate(t)
	_logs(t)
	await t.pace()
	_groves(t)
	_floor(t)


## The landmark: the turquoise giant with its tree houses on two decks, a stair round it.
static func _home(t: TownBuild) -> void:
	var yaw := PI * 0.5
	t.piece("HomeTree", HOME_TREE, yaw, func(k: TownKit) -> void:
		Wood.great_tree(k, 12.5, 2.1, Wood.AQUA, {"spread": 6.0, "turn": 0.3, "strands": 16, "long": 4.0})
		var bole := [[1.75, 0.0], [1.55, 3.0], [1.45, 9.0]]
		# The stair comes up from the front right, round the back, to the first deck.
		House.stair(k, bole, 0.95, 0.0, TAU - 1.75, 3.4, 1.15, House.PLANK, 0.25)
		House.balcony(k, bole, 3.4, 2.7, -1.72, 1.9)
		House.balcony(k, bole, 6.7, 1.9, -0.4, 3.4)
		for i in 9:
			var a := -1.6 + i * 0.42
			k.of(TownKit.PAINT, func() -> void: k.tube([House.on_wall(bole, a, 1.7, -0.1), House.on_wall(bole, a, 2.7, 0.9), House.on_wall(bole, a, 3.2, 2.2)], [0.16, 0.13, 0.10], Wood.BARK, 5))
		Wood.hut(k, Vector3(-1.75, 3.4, 2.55), -0.45, 1.05, 2.0, [Color("ef6f9d"), Color("ffc0d6")], Color("4d8be0"))
		Wood.hut(k, Vector3(2.35, 3.4, 1.9), 0.75, 0.95, 1.8, [Color("8a62dc"), Color("d6b8ff")], Color("ffb648"), -0.25)
		Wood.hut(k, Vector3(1.6, 6.7, 1.5), 0.6, 0.95, 1.8, TownKit.ROOFS.amber, Color("3fae7a"))
		House.ladder(k, Vector3(0.5, 3.4, 2.3), Vector3(0.4, 7.1, 1.75), Vector3.RIGHT)
		# A round door in the foot of the tree, windows up its bole.
		House.door(k, Wood.on_bark(2.1, 0.0, PI / 6.0, Vector3.ZERO, 12.5, 6, 0.1) * Vector3(1, 0, 1) + Vector3(0, 0, 0.1), House.turn_to(0.5), 0.92, Color("e4566e"), House.FRAME, 2)
		House.window(k, House.on_wall(bole, -0.55, 2.35, 0.12), House.turn_to(-0.55), 0.32)
		House.window(k, House.on_wall(bole, 0.1, 5.7, 0.05), House.turn_to(0.1), 0.38)
		House.window(k, House.on_wall(bole, -0.7, 7.6, 0.05), House.turn_to(-0.7), 0.32)
		# Little houses hung from the boughs.
		Wood.pod(k, Vector3(-4.6, 10.4, 2.0), 5.4, 0.2, 0.85, TownKit.ROOFS.amber)
		Wood.pod(k, Vector3(4.9, 10.2, -0.6), 4.7, 0.7, 0.75, [Color("ef6f9d"), Color("ffc0d6")])
		for i in 7:
			var a := -1.6 + i * 0.5
			k.lantern(House.on_wall(bole, a, 3.15, 2.62), [TownKit.WARM_LIGHT, Color("8ff0e4"), Color("ff9fd0")][i % 3], 1.1)
		k.bunting(House.on_wall(bole, -1.6, 5.9, 0.1), Vector3(-1.75, 6.6, 2.55), [Color("ffd977"), Color("ff9fd0"), Color("8ff0e4")], 0.3)
		House.mailbox(k, Vector3(2.6, 0, 3.9), 0.4, House.ROSE), {"view": TownBuild.SKYLINE})
	t.solid_round(HOME_TREE, 3.0, 6.0)


## The violet giant with its one hut, and the rope bridge to it.
static func _bridge(t: TownBuild) -> void:
	t.piece("BridgeTree", BRIDGE_TREE, PI * 0.25, func(k: TownKit) -> void:
		Wood.great_tree(k, 11.0, 1.7, Wood.LILAC, {"spread": 5.0, "turn": 1.0, "strands": 12, "long": 3.4, "roots": 5})
		var bole := [[1.35, 0.0], [1.2, 9.0]]
		House.balcony(k, bole, 3.7, 1.9, -2.2, 2.6)
		for i in 6:
			var a := -1.9 + i * 0.8
			k.of(TownKit.PAINT, func() -> void: k.tube([House.on_wall(bole, a, 2.3, -0.1), House.on_wall(bole, a, 3.4, 1.2)], [0.15, 0.10], Wood.BARK, 5))
		Wood.hut(k, Vector3(0.5, 3.7, 1.85), 0.15, 0.98, 1.9, [Color("2fb0a8"), Color("a0f2de")], Color("ffb648"))
		House.ladder(k, Vector3(-1.5, 0, 3.6), Vector3(-1.35, 3.9, 2.75), Vector3.RIGHT)
		_fairy_door(k, 1.7, 5, 0.3, 11.0, Color("4d8be0"))
		Wood.pod(k, Vector3(-3.6, 9.4, 1.6), 5.0, 0.2, 0.7, TownKit.ROOFS.azure)
		for i in 4:
			k.lantern(House.on_wall(bole, -1.6 + i * 1.0, 3.45, 1.85), [Color("ff9fd0"), TownKit.WARM_LIGHT][i % 2], 1.0))
	t.solid_round(BRIDGE_TREE, 2.2, 6.0)
	var from := HOME_TREE + (BRIDGE_TREE - HOME_TREE).normalized() * 4.2
	var to := BRIDGE_TREE - (BRIDGE_TREE - HOME_TREE).normalized() * 3.0
	t.piece("RopeBridge", from, 0.0, func(k: TownKit) -> void: Wood.rope_bridge(k, Vector3(0, 3.36, 0), to - from + Vector3(0, 3.66, 0), 1.2, 0.55), {"open": true})


## Rose by the way in, lilac before the pen, turquoise in the north.
static func _giants(t: TownBuild) -> void:
	t.piece("RoseTree", ROSE_TREE, -PI * 0.25, func(k: TownKit) -> void:
		Wood.great_tree(k, 12.0, 1.9, Wood.BLUSH, {"spread": 5.6, "turn": 0.5, "lean": Vector3(-1.0, 0, 0.6), "long": 4.2})
		_fairy_door(k, 1.9, 6, 0.5236, 12.0, Color("8a5ad8"))
		_fairy_window(k, 1.9, 6, 0.75, 2.3, 12.0)
		_fairy_window(k, 1.9, 6, -0.4, 3.3, 12.0)
		Wood.pod(k, Vector3(-3.8, 10.0, 2.6), 5.2, 0.1, 0.72, TownKit.ROOFS.teal)
		Wood.pod(k, Vector3(3.4, 9.8, 3.0), 5.7, 0.5, 0.6, TownKit.ROOFS.plum), {"view": 130.0})
	t.solid_round(ROSE_TREE, 2.3, 6.0)
	t.piece("LilacTree", LILAC_TREE, PI * 0.80, func(k: TownKit) -> void:
		Wood.great_tree(k, 11.0, 1.7, Wood.LILAC, {"spread": 5.0, "turn": 0.2, "lean": Vector3(0.6, 0, 0.4), "long": 3.6, "strands": 12})
		_fairy_door(k, 1.7, 6, 0.5236, 11.0, Color("3fae7a"))
		_fairy_window(k, 1.7, 6, 0.1, 2.4, 11.0)
		Wood.pod(k, Vector3(3.2, 9.2, 2.4), 4.7, 0.5, 0.62, TownKit.ROOFS.rose), {"view": 130.0})
	t.solid_round(LILAC_TREE, 2.1, 6.0)
	t.piece("NorthTree", NORTH_TREE, 0.2, func(k: TownKit) -> void:
		Wood.great_tree(k, 12.5, 2.0, Wood.AQUA, {"spread": 5.8, "turn": 0.9, "lean": Vector3(0.5, 0, 0.8), "long": 4.4})
		_fairy_door(k, 2.0, 6, 0.5236, 12.5, Color("ffb648"))
		_fairy_window(k, 2.0, 6, 0.8, 2.6, 12.5)
		Wood.pod(k, Vector3(-3.6, 10.4, 3.0), 5.6, 0.0, 0.7, TownKit.ROOFS.rose), {"view": 130.0})
	t.solid_round(NORTH_TREE, 2.4, 6.0)


## A fairy's door between two roots, with her step, lamps and toadstools.
static func _fairy_door(k: TownKit, r: float, roots: int, a: float, h: float, col: Color) -> void:
	var spot := Wood.on_bark(r, 0.0, a, Vector3.ZERO, h, roots, 0.0)
	var turn := House.turn_to(a)
	spot = spot + turn * Vector3(0, 0, 0.12)
	House.door(k, spot, turn, 0.46, col, House.FRAME, 2)
	k.on(spot + turn * Vector3(0, 1.22, 0.05), turn, func() -> void: House.cap(k, Vector3.ZERO, 0.75, 0.42, House.RED, {"sides": 11, "rows": 4, "neck": 0.1, "bands": House.FEW}))
	for s: float in [-1.0, 1.0]:
		var foot := spot + turn * Vector3(s * 0.85, 0, 0.55)
		k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[0.08, 0.0], [0.05, 0.5]], Color("fbf4ff"), 5))
		k.of(TownKit.MAGIC, func() -> void: k.lathe(foot + Vector3(0, 0.45, 0), [[0.04, 0.05], [0.24, 0.0], [0.19, 0.12], [0.0, 0.20]], TownKit.WARM_LIGHT, 7, TownKit.WARM_LIGHT.lightened(0.3)))
	k.light(spot + turn * Vector3(0, 0.6, 0.6), TownKit.WARM_LIGHT, 1.1)


static func _fairy_window(k: TownKit, r: float, roots: int, a: float, y: float, h: float) -> void:
	House.window(k, Wood.on_bark(r, y, a, Vector3.ZERO, h, roots, 0.04), House.turn_to(a + y * 0.10), 0.26, House.FRAME)


## The moon spring: the pool, its rim and steps, the stag on his rock, the moon behind him.
static func _spring(t: TownBuild) -> void:
	Wild.water(t, "SpringWater", S + Vector3(0, 0.30, 0), func(k: TownKit) -> void:
		Wild.ring_water(k, Vector3.ZERO, [[0.0, 3.0, Color("4f7ff0")], [1.6, 2.2, Color("6c9cfa")], [3.0, 1.0, Color("86bcfc")], [3.9, 0.1, Color("a8dcff")], [4.25, -0.2, Color("c4ecff")]], 36, 0.10)
		# A thin stream runs out of the rim toward the way.
		Wild.fall(k, [Vector3(1.55, 0.16, 4.05), Vector3(1.75, 0.10, 4.55), Vector3(1.84, -0.22, 4.78)], 0.9, Color("a8dcff"), Vector3(0.93, 0, -0.36))
		Wild.foam(k, Vector3(1.95, -0.25, 5.0), 0.75, 0.8, 10))
	t.piece("MoonSpring", S, 0.0, func(k: TownKit) -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3.ZERO, [[5.5, 0.0], [5.45, 0.10], [4.95, 0.12]], Wild.STONE_LOW, 28, Wild.STONE_COL)
			k.lathe(Vector3.ZERO, [[4.95, 0.10], [4.9, 0.42], [4.72, 0.52], [4.35, 0.50], [4.2, 0.40], [4.2, 0.1]], Color("9a8cba"), 28, Color("c0b2dc")))
		k.of(TownKit.MAGIC, func() -> void:
			for i in 24:
				var a := TAU * i / 24.0
				var out := Vector3(cos(a), 0, sin(a))
				var side := Vector3(-sin(a), 0, cos(a)) * 0.05
				var long := 0.13 if i % 3 == 0 else 0.07
				var p := out * 4.54 + Vector3(0, 0.545, 0)
				k.quad(p - out * long - side, p - out * long + side, p + out * long + side, p + out * long - side, Color("7fb4ff")))
		# The rock in the pool, the stag on it, the moon standing behind.
		for r: Array in [[Vector3(0, 0.35, -0.9), Vector3(3.0, 1.5, 2.6), 1.0], [Vector3(-1.4, 0.2, -1.6), Vector3(1.8, 1.1, 1.6), 2.0], [Vector3(1.4, 0.2, -1.5), Vector3(1.7, 1.3, 1.5), 3.0], [Vector3(0.9, 0.15, 0.3), Vector3(1.2, 0.7, 1.0), 4.0]]:
			Wild.rock(k, r[0], r[1], r[2], 0.45, Color("dcd6ea"), 9, 5)
		k.on(Vector3(0.0, 0.92, -0.9), 0.95, func() -> void: Wood.stag(k, SILVER), 1.12)
		Wild.moon(k, Vector3(0.0, 3.55, -2.6), Basis(Vector3.UP, 0.25) * Basis(Vector3.BACK, 0.55), 2.75, 0.44, Color("c6dcff"))
		k.light(Vector3(-1.6, 1.5, -2.6), Color("5f8cff"), 1.9)
		k.light(Vector3(0.6, 0.6, 1.6), Color("6fa8ff"), 1.6)
		for c: Array in [[Vector3(-2.3, 0.1, -2.2), 0.34, 1.9, 0.35, "9fd4ff"], [Vector3(-2.8, 0.1, -1.6), 0.24, 1.2, 0.6, "c4b4ff"], [Vector3(2.4, 0.1, -2.1), 0.34, 2.1, -0.35, "a8c4ff"], [Vector3(2.9, 0.1, -1.4), 0.22, 1.1, -0.6, "8ff0ff"], [Vector3(-1.8, 0.2, -2.8), 0.22, 1.3, 0.15, "9fd4ff"], [Vector3(1.9, 0.2, -2.8), 0.24, 1.5, -0.1, "c4b4ff"]]:
			k.crystal(c[0], c[1], c[2], Color(c[4] as String), Basis(Vector3.BACK, c[3]))
		for i in STONES:
			var a := _stone_at(i)
			var foot := Vector3(cos(a) * 6.5, 0, sin(a) * 6.5)
			Wood.rune_stone(k, foot, -a + PI * 0.5, 1.7 + 0.7 * Wild.dice(i, 2.0), [Color("8fe4ff"), Color("c4a8ff"), Color("9fffe8")][i % 3], i)
		for i in 6:
			var a := i * 2.4
			var p := Vector3(cos(a), 0, sin(a)) * (5.75 + 0.5 * Wild.dice(i, 1.0))
			if p.z < 3.5:
				k.flowers(p, 0.45, [Color("ffffff"), Color("cfe0ff"), Color("e0ccff")], 3, 0.45, i))
	var blooms: Array[Transform3D] = []
	for p: Vector2 in [Vector2(-2.4, 1.9), Vector2(-1.4, 2.7), Vector2(2.9, 0.7), Vector2(-3.2, 0.2)]:
		blooms.append(TownBuild.put(S.x + p.x, S.z + p.y, 0.75, p.x, 0.32))
	t.scatter("SpringLotus", func(k: TownKit) -> void: Wild.lotus(k, Color("cfe0ff"), Color("ffffff")), blooms)
	t.solid_round(S, 5.0, 1.2)
	for i in STONES:
		var a := _stone_at(i)
		t.solid_round(S + Vector3(cos(a) * 6.5, 0, sin(a) * 6.5), 0.5, 2.0)


## Where rune stone `i` stands round the pool: a ring open toward the way from the plaza.
static func _stone_at(i: int) -> float:
	return 1.326 + lerpf(0.66, TAU - 0.66, float(i) / (STONES - 1))


## The way in: two slender trees grown together over the road, the wood's name hung in them.
static func _gate(t: TownBuild) -> void:
	var at := Vector3(-43.0, 0, -43.0)
	t.piece("WoodGate", at, PI * 0.25, func(k: TownKit) -> void:
		for s: float in [-1.0, 1.0]:
			var cols: Array = Wood.AQUA if s < 0.0 else Wood.BLUSH
			var foot := Vector3(s * 4.8, 0, 0)
			k.of(TownKit.PAINT, func() -> void:
				k.tube([foot, foot + Vector3(s * 0.45, 1.6, 0), foot + Vector3(s * 0.2, 3.4, 0.05), foot + Vector3(-s * 1.0, 5.0, 0), foot + Vector3(-s * 3.0, 5.9, 0), foot + Vector3(-s * 5.0, 6.1, 0)], [0.62, 0.40, 0.33, 0.27, 0.20, 0.10], Wood.BARK, 9, Wood.BARK.lightened(0.15))
				for i in 4:
					var a := i * 1.57 + 0.4
					k.tube([foot + Vector3(0, 0.5, 0), foot + Vector3(cos(a) * 0.65, 0.18, sin(a) * 0.65), foot + Vector3(cos(a) * 1.25, 0.0, sin(a) * 1.25)], [0.30, 0.18, 0.04], Wood.BARK, 5))
			k.of(TownKit.MAGIC, func() -> void:
				k.tube([foot + Vector3(0.1, 0.2, 0.60), foot + Vector3(s * 0.32, 1.2, 0.42), foot + Vector3(s * 0.46, 2.2, 0.36), foot + Vector3(s * 0.1, 3.4, 0.36), foot + Vector3(-s * 0.75, 4.6, 0.30)], [0.06, 0.05, 0.05, 0.04, 0.015], cols[2], 4)
				k.tube([foot + Vector3(s * 0.46, 2.2, 0.36), foot + Vector3(s * 0.62, 2.9, 0.24), foot + Vector3(s * 0.55, 3.5, 0.10)], [0.04, 0.03, 0.01], cols[2], 4))
			for p: Array in [[Vector3(-s * 0.3, 5.9, 0), 3.0, 2.0], [Vector3(-s * 2.2, 6.5, 0.1), 2.6, 1.7], [Vector3(s * 0.9, 5.1, 0.2), 2.0, 1.5], [Vector3(-s * 3.9, 6.6, 0), 2.2, 1.4]]:
				k.foliage(foot + (p[0] as Vector3), Vector3(p[1], p[2], p[1]), cols[1], cols[0], 2.2, s + (p[0] as Vector3).y, 9, 5)
			k.wisteria(foot + Vector3(-s * 0.2, 5.1, 0.5), foot + Vector3(-s * 2.2, 5.8, 0.5), 1.5, (cols[0] as Color).lerp(cols[1], 0.5), cols[1], 5)
			for c: Array in [[Vector3(s * 0.8, 0, 0.9), 0.20, 1.1, 0.2], [Vector3(s * 1.15, 0, 0.6), 0.15, 0.75, -0.3]]:
				k.crystal(foot + (c[0] as Vector3), c[1], c[2], cols[2], Basis(Vector3.BACK, c[3]))
			k.lantern(foot + Vector3(-s * 1.3, 4.9, 0.35), TownKit.WARM_LIGHT, 1.2)
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.post(Vector3(s * 1.4, 6.0, 0), Vector3(s * 1.4, 4.9, 0), 0.03, 0.03, Color("e8d3a4"), 4))
		k.block(Vector3(0, 4.55, 0), Vector3(3.7, 0.9, 0.16), Color("a07cb8"), TownKit.WOOD)
		k.of(TownKit.MAGIC, func() -> void:
			k.tube([Vector3(-1.92, 4.05, 0.06), Vector3(-1.92, 5.05, 0.06), Vector3(1.92, 5.05, 0.06), Vector3(1.92, 4.05, 0.06), Vector3(-1.92, 4.05, 0.06)], [0.05, 0.05, 0.05, 0.05, 0.05], Color("9ffff0"), 5))
		for s: float in [-1.0, 1.0]:
			k.flower(Vector3(s * 1.95, 5.0, 0.14), 0.34, Color("ff9fd0"), Color("fff0a0"), Basis(Vector3.RIGHT, 1.4), 6), {"open": true})
	var side := Vector3(0.707, 0, -0.707)
	t.solid_round(at + side * 4.8, 0.6)
	t.solid_round(at - side * 4.8, 0.6)
	t.sign("ป่าเรืองแสง", at + Vector3(0.707, 0, 0.707) * 0.12 + Vector3(0, 4.56, 0), PI * 0.25, 1.4)


## Fallen trunks at the edge of the glades.
static func _logs(t: TownBuild) -> void:
	for l: Array in [[Vector3(-52.0, 0, -70.0), 0.5, 4.6, 0.62, Wood.AQUA], [Vector3(-77.0, 0, -44.5), 1.35, 3.6, 0.55, Wood.BLUSH]]:
		t.piece("FallenLog", l[0], l[1], func(k: TownKit) -> void: Wood.fallen_log(k, l[2], l[3], [l[4][0], l[4][1]], l[4][2]), {"view": TownBuild.NEAR})
		t.solid(l[0], Vector3(l[2], 1.2, float(l[3]) * 2.0), l[1])


## Slim trees, shining mushrooms and bell flowers between the giants, a grove a piece:
## [what, x, z, size, colours]. They frame the ways and leave the glades open.
static func _groves(t: TownBuild) -> void:
	var blue := [Color("58b0ea"), Color("d0f6ff"), Color("8ff0ff")]
	var pink := [Color("e283cf"), Color("ffdcf4"), Color("ffb4e8")]
	var mint := [Color("4fcfb4"), Color("d4ffe8"), Color("a4ffd8")]
	var gold := Color("fff0a8")
	var east := [["tree", -49.0, -62.5, 1.0, Wood.BLUSH], ["tree", -36.0, -52.0, 1.1, Wood.LILAC], ["tree", -33.5, -62.5, 1.0, Wood.AQUA], ["tree", -53.0, -76.0, 1.05, Wood.AQUA],
		["shroom", -46.8, -55.2, 1.0, blue], ["shroom", -44.0, -59.0, 1.15, pink], ["shroom", -37.6, -46.4, 1.05, mint], ["shroom", -57.4, -77.0, 0.8, pink],
		["bell", -41.6, -49.6, 1.0], ["bell", -52.8, -60.6, 0.85], ["bell", -55.2, -72.6, 0.9], ["bell", -47.0, -74.5, 1.1]]
	var west := [["tree", -88.5, -76.0, 1.1, Wood.AQUA], ["tree", -95.0, -61.0, 1.1, Wood.LILAC], ["tree", -76.0, -89.0, 1.05, Wood.BLUSH],
		["shroom", -84.0, -46.5, 1.15, pink], ["shroom", -72.5, -57.0, 0.8, blue], ["shroom", -92.5, -68.0, 1.2, mint], ["shroom", -58.5, -50.6, 0.95, pink],
		["bell", -74.0, -50.6, 1.0], ["bell", -68.4, -74.6, 0.8], ["bell", -82.0, -59.0, 1.0]]
	var south := [["tree", -76.5, -30.0, 1.05, Wood.AQUA], ["tree", -40.5, -27.5, 1.0, Wood.BLUSH], ["tree", -57.5, -25.5, 0.95, Wood.LILAC],
		["shroom", -46.0, -37.0, 0.95, blue], ["shroom", -79.5, -37.0, 1.0, mint], ["bell", -39.0, -33.0, 1.0], ["bell", -78.6, -41.5, 0.9]]
	for grove: Array in [["GroveEast", east, Vector3(-46, 0, -60)], ["GroveWest", west, Vector3(-80, 0, -60)], ["GroveSouth", south, Vector3(-60, 0, -32)]]:
		var middle: Vector3 = grove[2]
		t.piece(grove[0], middle, 0.0, func(k: TownKit) -> void:
			for i in (grove[1] as Array).size():
				var g: Array = grove[1][i]
				k.on(Vector3(g[1], 0, g[2]) - middle, i * 1.7, func() -> void:
					if g[0] == "tree":
						Wood.glow_tree(k, g[4])
					elif g[0] == "shroom":
						Wood.glow_shroom(k, [g[4][0], g[4][1]], g[4][2])
					else:
						Wood.bells(k, [Color("8f8cff"), Color("6fb8ff"), Color("d08cf0")][i % 3], gold), float(g[3])), {"view": 75.0})
		for g: Array in grove[1]:
			t.solid_round(Vector3(g[1], 0, g[2]), 0.45 if g[0] != "bell" else 0.3, 3.0)


## What covers the forest floor, off every way and out of the glades where people stand.
static func _floor(t: TownBuild) -> void:
	# The pen builds itself later; the ways are found round it, and nothing grows in it.
	t.solids.append([Vector2(TownPlan.PET_PEN.x, TownPlan.PET_PEN.z), PetPen.HALF, 0.0])
	var ferns: Array[Transform3D] = []
	var gems: Array[Transform3D] = []
	var tufts: Array[Transform3D] = []
	var stools: Array[Transform3D] = []
	var specks: Array[Transform3D] = []
	for i in 260:
		var a := i * 2.39996
		var r := 32.0 * sqrt((i + 0.5) / 260.0)
		var p := Vector2(-64.5 + cos(a) * r, -59.0 + sin(a) * r)
		var off := TownPlan.off_street(p)
		var from_spring := p.distance_to(Vector2(S.x, S.z))
		if off < 0.4 or p.y > -26.0 or from_spring < 7.2 or _taken(t, p, 0.35):
			continue
		# The keeper's place stays open.
		var open := Rect2(-59.0, -47.0, 9.0, 11.0).has_point(p) or Rect2(-65.0, -62.5, 9.0, 8.0).has_point(p)
		var size := 0.85 + 0.35 * Wild.dice(i, 6.0)
		if i % 13 == 3 and off > 0.7 and not open:
			gems.append(TownBuild.put(p.x, p.y, size * 0.9, a))
		elif i % 4 == 2 and not open:
			ferns.append(TownBuild.put(p.x, p.y, size, a))
		elif i % 8 == 5:
			stools.append(TownBuild.put(p.x, p.y, size * 1.2, a))
		else:
			tufts.append(TownBuild.put(p.x, p.y, size * 1.2, a))
		if i % 14 == 0:
			specks.append(TownBuild.put(p.x, p.y, 1.0, a))
	for p: Vector2 in [Vector2(-57, -62), Vector2(-66, -61), Vector2(-60, -52), Vector2(-54, -50), Vector2(-49, -47), Vector2(-62, -73), Vector2(-67, -69), Vector2(-74, -59)]:
		specks.append(TownBuild.put(p.x, p.y, 1.0, p.x))
	t.scatter("Ferns", func(k: TownKit) -> void: Wood.fern(k, Color("48b89c"), Color("b8f8c4"), Color("a8fff0")), ferns)
	t.scatter("CrystalClusters", func(k: TownKit) -> void: Wood.cluster(k, [Color("7fe4ff"), Color("b89cff"), Color("ff9fdc")]), gems)
	t.scatter("WoodTufts", func(k: TownKit) -> void: Wild.tuft(k, Color("3fae90"), Color("a8f4c4"), [Color("d8ccff"), Color("a8f4ff"), Color("ffffff")]), tufts)
	t.scatter("WoodToadstools", func(k: TownKit) -> void: Wild.toadstools(k, Color("7fd4f4"), true), stools)
	t.scatter("Motes", func(k: TownKit) -> void: Wood.motes(k, [Color("a8fff0"), Color("fff0a0"), Color("ffc0ec")]), specks)


## Something solid stands at `p`, or closer than `room` to it.
static func _taken(t: TownBuild, p: Vector2, room: float) -> bool:
	for s: Array in t.solids:
		if s.size() == 2:
			if p.distance_to(s[0]) < float(s[1]) + room:
				return true
		else:
			var q := (p - (s[0] as Vector2)).rotated(s[2])
			if absf(q.x) < (s[1] as Vector2).x + room and absf(q.y) < (s[1] as Vector2).y + room:
				return true
	return false
