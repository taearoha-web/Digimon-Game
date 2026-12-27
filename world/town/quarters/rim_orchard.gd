extends RefCounted
## สวนผลไม้ทองคำ: apple and orange trees in loose rows either side of a lawn that leads to the
## old golden apple tree; a round-topped barn, the fruit press, a picnic, a scarecrow among
## his pumpkins and a few rabbits.

const Kit := preload("res://world/town/quarters/rim_kit.gd")
const IVORY := TownKit.IVORY
const GOLD_TRIM := TownKit.TRIM_GOLD
const WOOD := Color("c08a5a")
const APPLE := Color("ff5a4a")
const APPLE_LOW := Color("c8283a")
const ORANGE := Color("ffa62e")
const GOLDEN := Color("ffd84a")
## Where no fruit tree grows: [x, z, radius].
const FREE := [[0.0, -15.5, 6.6], [-13.5, -11.0, 7.2], [0.0, 1.0, 6.2], [0.0, -6.0, 4.6], [5.5, -3.0, 4.2], [-6.2, -3.6, 3.8], [10.5, 4.0, 4.6], [-6.0, 6.4, 3.6], [-9.0, -3.5, 4.2], [7.0, 6.0, 4.0]]


static func build(t: TownBuild) -> void:
	var c := TownPlan.ORCHARD
	var yaw := Kit.inward(c)
	_trees(t, c, yaw)
	await t.pace()
	t.piece("GoldenAppleTree", Kit.spot(c, yaw, 0, -15.5), yaw, _golden, {"view": 170.0})
	t.piece("Barn", Kit.spot(c, yaw, -13.5, -11.0), yaw + 0.62, _barn, {"view": 120.0})
	await t.pace()
	t.piece("OrchardThings", c, yaw, _things, {"view": 72.0})
	t.sign("สวนผลไม้ทองคำ", Kit.spot(c, yaw, -6.0, 6.52, 1.62), yaw, 0.95)
	t.solid_round(Kit.spot(c, yaw, 0, -15.5), 2.3)
	t.solid(Kit.spot(c, yaw, -13.5, -11.0), Vector3(7.0, 5.0, 8.0), yaw + 0.62)
	t.solid(Kit.spot(c, yaw, -6.2, -3.6), Vector3(2.4, 2.4, 2.0), yaw)
	t.solid_round(Kit.spot(c, yaw, 10.5, 4.0), 0.4)
	for r in [Vector3(0, -10, 17), Vector3(14, -4, 11), Vector3(-14, -4, 11), Vector3(0, 0, 6)]:
		var p := Kit.spot(c, yaw, r.x, r.y)
		t.lawn(p.x, p.z, r.z)
		t.keep(p.x, p.z, r.z + 1.0)


# --- The trees --------------------------------------------------------------------------------

static func _trees(t: TownBuild, c: Vector3, yaw: float) -> void:
	var apples: Array[Transform3D] = []
	var oranges: Array[Transform3D] = []
	for row in 6:
		for col in 9:
			var x := -21.0 + col * 5.2 + (2.2 if row % 2 else 0.0) + t.rng.randf_range(-0.6, 0.6)
			var z := 5.5 - row * 4.9 + t.rng.randf_range(-0.5, 0.5)
			if z > 7.2 + 0.05 * absf(x) or Vector2(x, z + 4.0).length() > 23.0 or absf(x) > 22.0:
				continue
			var ok := true
			for f in FREE:
				if Vector2(x - float(f[0]), z - float(f[1])).length() < float(f[2]):
					ok = false
			if not ok:
				continue
			var place := TownBuild.put(x, z, t.rng.randf_range(0.88, 1.14), t.rng.randf() * TAU)
			if row % 2 == 0:
				apples.append(place)
			else:
				oranges.append(place)
			var p := Kit.spot(c, yaw, x, z)
			t.solid_round(p, 0.35)
	Kit.grow(t, "AppleTrees", c, yaw, func(k: TownKit) -> void: _tree(k, APPLE, APPLE_LOW, Color("c0f088"), Color("62b45c"), 0.0), apples, {"view": 110.0, "shadow": true, "open": true})
	Kit.grow(t, "OrangeTrees", c, yaw, func(k: TownKit) -> void: _tree(k, ORANGE, Color("ef7a1a"), Color("a8ea98"), Color("4aa56c"), 1.0), oranges, {"view": 110.0, "shadow": true, "open": true})


## One fruit tree, 4.7 m high.
static func _tree(k: TownKit, fruit: Color, fruit_low: Color, leaf: Color, low: Color, turn: float) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.tube([Vector3(0, -0.05, 0), Vector3(0.08, 0.7, 0), Vector3(-0.08, 1.5, 0), Vector3(0, 2.4, 0)], [0.34, 0.2, 0.17, 0.12], TownKit.BARK, 6, TownKit.BARK.lightened(0.15))
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(-0.05, 1.4, 0), Vector3(s * 0.7, 2.2, s * 0.25)], [0.12, 0.07], TownKit.BARK, 5))
	var crowns := [[0.0, 3.55, 0.0, 2.5, 2.1], [1.05, 2.75, 0.35, 1.9, 1.5], [-1.0, 2.85, 0.3, 1.9, 1.5], [0.0, 2.75, -1.0, 1.9, 1.5]]
	for p in crowns:
		k.foliage(Vector3(p[0], p[1], p[2]), Vector3(p[3], p[4], p[3]), leaf, low, 2.4, turn + float(p[0]), 8, 5)
	k.of(TownKit.PAINT, func() -> void:
		for i in 14:
			var p: Array = crowns[i % 4]
			var a := i * 2.4 + turn
			var d := Vector3(cos(a), -0.35 + 0.28 * float(i % 4), sin(a)).normalized()
			if i % 4 == 2 and d.x > 0.0 or i % 4 == 1 and d.x < 0.0:
				d.x = -d.x
			k.ball(Vector3(p[0], p[1], p[2]) + d * Vector3(p[3], p[4], p[3]) * 0.51, Vector3.ONE * 0.38, fruit, fruit_low, 5, 4))


## The old golden apple tree, 12 m high: leaves of pale gold, apples that shine, a round
## bench and lanterns.
static func _golden(k: TownKit) -> void:
	k.of(TownKit.STONE, func() -> void: k.lathe(Vector3.ZERO, [[3.0, 0.0], [3.0, 0.16], [2.6, 0.2]], TownKit.MARBLE_LOW, 18, TownKit.MARBLE))
	k.foliage(Vector3(0, 0.1, 0), Vector3(4.6, 0.7, 4.6), Kit.LEAF, Kit.LEAF_LOW, 2.6, 0.0, 12, 4)
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[2.0, 0.42], [2.0, 0.52], [1.4, 0.54]], WOOD, 14, WOOD.lightened(0.2), true)
		for i in 7:
			var d := Vector3(cos(TAU * i / 7.0), 0, sin(TAU * i / 7.0)) * 1.8
			k.post(d, d + Vector3(0, 0.45, 0), 0.08, 0.08, WOOD.darkened(0.15), 4)
		var bark := Color("a87a56")
		k.tube([Vector3(0, -0.1, 0), Vector3(0.3, 1.4, 0), Vector3(-0.35, 3.2, 0.1), Vector3(0.2, 5.4, 0), Vector3(0, 7.6, 0)], [1.35, 0.85, 0.72, 0.5, 0.2], bark, 10, bark.lightened(0.18))
		for b in [[Vector3(-0.3, 3.0, 0.1), Vector3(-2.0, 4.3, 0.8), Vector3(-3.6, 5.2, 1.1)], [Vector3(-0.1, 3.4, 0), Vector3(1.9, 4.7, 0.6), Vector3(3.5, 5.3, 0.9)], [Vector3(0, 4.2, 0), Vector3(0.6, 5.4, 1.6), Vector3(0.9, 6.0, 2.7)], [Vector3(0, 4.0, 0), Vector3(-0.5, 5.0, -1.8), Vector3(-0.8, 5.8, -3.0)]]:
			k.tube(b, [0.45, 0.3, 0.12], bark, 6, bark.lightened(0.18))
		for i in 6:
			var a := i * 1.047
			k.tube([Vector3(cos(a) * 0.7, 0.8, sin(a) * 0.7), Vector3(cos(a) * 1.3, 0.25, sin(a) * 1.3), Vector3(cos(a) * 2.2, 0.12, sin(a) * 2.2)], [0.35, 0.22, 0.05], bark, 5))
	var top := Color("fff4b0")
	var low := Color("ffc850")
	var crowns := [[0.0, 9.0, 0.0, 6.4, 4.8], [-3.4, 6.7, 1.0, 4.2, 3.2], [3.4, 6.8, 0.8, 4.3, 3.3], [0.8, 6.9, 2.7, 4.0, 3.0], [-0.8, 7.0, -2.9, 4.2, 3.2], [-2.0, 8.6, 1.4, 3.6, 2.9], [2.2, 8.7, 0.4, 3.7, 2.9]]
	for p in crowns:
		k.foliage(Vector3(p[0], p[1], p[2]), Vector3(p[3], p[4], p[3]), top, low, 2.0, p[0], 11, 7)
	for i in 26:
		var p: Array = crowns[1 + i % 6]
		var a := i * 2.4
		var d := Vector3(cos(a), -0.55 + 0.2 * float(i % 5), sin(a) + 0.35).normalized()
		var at := Vector3(p[0], p[1], p[2]) + d * Vector3(p[3], p[4], p[3]) * 0.52
		k.of(TownKit.MAGIC, func() -> void: k.ball(at, Vector3(0.52, 0.5, 0.52), Color("ffe680"), Color("ffae2a"), 7, 5))
		k.of(TownKit.PAINT, func() -> void: k.tri(at + Vector3(0, 0.22, 0), at + Vector3(0.32, 0.42, 0.05), at + Vector3(0.1, 0.45, 0.05), Kit.LEAF, Kit.LEAF, Kit.LEAF))
		if i % 4 == 0:
			k.light(at, Color("ffd86a"), 1.1)
	for l: Vector3 in [Vector3(-3.0, 4.9, 1.6), Vector3(2.9, 5.0, 1.5), Vector3(0.9, 5.6, 2.9)]:
		k.lantern(l, TownKit.WARM_LIGHT, 1.7)


# --- The barn ---------------------------------------------------------------------------------

## The outline of its round top: x and height at `w` (0 the left eave, 1 the right).
static func _hood(w: float, wide: float, high: float) -> Vector2:
	var a := PI * (1.0 - w)
	return Vector2(cos(a) * wide * (1.0 + 0.06 * pow(absf(cos(a)), 6.0)), pow(sin(a), 0.8) * high)


static func _barn(k: TownKit) -> void:
	var red := Color("e8705a")
	k.block(Vector3(0, 0.25, 0), Vector3(7.2, 0.5, 8.2), TownKit.MARBLE_LOW, TownKit.STONE)
	k.block(Vector3(0, 1.9, 0), Vector3(6.6, 3.0, 7.6), red, TownKit.WOOD)
	# The round roof, its shingles running over the top, and its gold rims.
	var rings := []
	for r in 5:
		var z := -4.3 + r * 2.15
		var ring := []
		for i in 13:
			var p := _hood(i / 12.0, 3.85, 3.9)
			ring.append(Vector3(p.x, 3.05 + p.y, z))
		rings.append(ring)
	k.of(TownKit.SHINGLE, func() -> void:
		Kit.skin(k, rings, func(_r: int, i: int) -> Color: return Color("e88a3a").lerp(Color("ffcf7a"), sin(PI * i / 12.0)), func(r: int, i: int) -> Vector2: return Vector2(r * 3.6, (absf(i - 6.0) * 1.9))))
	for z: float in [-4.3, 4.3]:
		var pts := []
		var rad := []
		for i in 13:
			var p := _hood(i / 12.0, 3.88, 3.95)
			pts.append(Vector3(p.x, 3.05 + p.y, z))
			rad.append(0.13)
		k.of(TownKit.GOLD, func() -> void: k.tube(pts, rad, GOLD_TRIM, 5))
	# The end walls under it.
	for s: float in [-1.0, 1.0]:
		var front := []
		var foot := []
		for i in 13:
			var p := _hood(i / 12.0, 3.45, 3.7)
			front.append(Vector3(p.x, 3.05 + p.y, s * 3.8))
			foot.append(Vector3(p.x, 3.05, s * 3.8))
		k.of(TownKit.WOOD, func() -> void: Kit.skin(k, [foot, front], func(_r: int, _i: int) -> Color: return red, func(r: int, i: int) -> Vector2: return Vector2((front[i] as Vector3).x / 0.32, r * 3.0), Vector3(0, 0, s)))
	# The big doors, half timbered in cream.
	var cream := Color("fff0d8")
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 1.9, 3.84), Vector3(3.5, 3.1, 0.1), cream)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(s * 0.84, 1.9, 3.92), Vector3(1.52, 2.85, 0.08), red.darkened(0.12))
			for d: float in [-1.0, 1.0]:
				k.box(Vector3(s * 0.84, 1.9, 3.98), Vector3(0.16, 3.1, 0.06), cream, Basis(Vector3(0, 0, 1), d * 0.48), 0.0)
			for y: float in [0.55, 3.25]:
				k.box(Vector3(s * 0.84, y, 3.98), Vector3(1.55, 0.18, 0.08), cream, Basis.IDENTITY, 0.0)
			k.box(Vector3(s * 3.32, 1.9, 3.82), Vector3(0.22, 3.1, 0.22), cream)
			k.box(Vector3(s * 3.32, 1.9, -3.82), Vector3(0.22, 3.1, 0.22), cream)
		k.box(Vector3(0, 3.5, 3.86), Vector3(7.0, 0.22, 0.2), cream))
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.lathe(Vector3(s * 0.22, 1.8, 4.0), [[0.12, 0.0], [0.12, 0.07], [0.0, 0.1]], GOLD_TRIM, 8, Color(0, 0, 0, 0), true, Basis(Vector3.RIGHT, PI * 0.5)))
	# The loft: a round-headed window heaped with hay, a hoist over it.
	k.window(Vector3(0, 4.05, 3.84), Basis.IDENTITY, 1.5, 1.75, cream, TownKit.WARM_LIGHT)
	k.of(TownKit.PAINT, func() -> void:
		k.post(Vector3(0, 6.3, 3.6), Vector3(0, 6.45, 5.0), 0.1, 0.08, WOOD, 5)
		k.post(Vector3(0, 6.4, 4.9), Vector3(0, 5.5, 4.9), 0.03, 0.03, Color("e6cf9a"), 3)
		k.ball(Vector3(0, 5.35, 4.9), Vector3(0.6, 0.5, 0.5), Color("ffdc82"), Color("d8a03c"), 7, 4))
	for z: float in [-2.0, 1.4]:
		for s: float in [-1.0, 1.0]:
			k.window(Vector3(s * 3.32, 1.3, z), Basis(Vector3.UP, s * PI * 0.5), 1.1, 1.3, cream)
	# A cockerel of gold on the ridge.
	k.of(TownKit.GOLD, func() -> void:
		var top := Vector3(0, 6.95, 3.2)
		k.post(top, top + Vector3(0, 1.3, 0), 0.05, 0.04, GOLD_TRIM, 4)
		k.ball(top + Vector3(0, 1.55, 0), Vector3(0.8, 0.55, 0.22), GOLD_TRIM, Color(0, 0, 0, 0), 8, 5)
		k.ball(top + Vector3(-0.42, 1.92, 0), Vector3(0.3, 0.34, 0.2), GOLD_TRIM, Color(0, 0, 0, 0), 6, 4)
		k.tri(top + Vector3(0.25, 1.55, 0), top + Vector3(0.95, 2.35, 0), top + Vector3(0.85, 1.6, 0), GOLD_TRIM, GOLD_TRIM, GOLD_TRIM)
		k.tri(top + Vector3(-0.55, 1.98, 0), top + Vector3(-0.8, 1.88, 0), top + Vector3(-0.55, 1.84, 0), GOLD_TRIM, GOLD_TRIM, GOLD_TRIM))
	k.of(TownKit.PAINT, func() -> void: k.ball(Vector3(-0.45, 9.06, 3.2), Vector3(0.24, 0.2, 0.1), APPLE, APPLE_LOW, 6, 4))
	# Hay bales, a ladder and a cart wheel against the wall.
	for b in [[2.5, 0.0, 4.9, 0.2], [3.7, 0.0, 4.4, 0.7], [3.0, 0.78, 4.7, 0.4]]:
		_bale(k, Vector3(b[0], b[1], b[2]), b[3])
	Kit.ladder(k, Vector3(-2.7, 0, 4.9), Vector3(-2.6, 4.4, 3.95), 0.6, WOOD)
	Kit.basket(k, Vector3(-1.9, 0, 4.9), 0.42, [APPLE, GOLDEN])


## A round bale of hay lying on its side.
static func _bale(k: TownKit, foot: Vector3, turn: float) -> void:
	k.on(foot + Vector3(0, 0.42, 0), turn, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			var face := Basis(Vector3(0, 0, 1), PI * 0.5)
			k.lathe(Vector3.ZERO, [[0.0, -0.56], [0.44, -0.55], [0.44, 0.55], [0.0, 0.56]], Color("f0bf5a"), 11, Color("ffd987"), true, face, Vector2(9.0, 0.22))
			for x: float in [-0.25, 0.25]:
				k.lathe(Vector3.ZERO, [[0.455, x - 0.03], [0.455, x + 0.03]], Color("c8703c"), 11, Color(0, 0, 0, 0), true, face)))


# --- What stands about ------------------------------------------------------------------------

static func _things(k: TownKit) -> void:
	_name_board(k)
	_press(k)
	_picnic(k)
	_scarecrow(k)
	# A split-rail fence along the front, open in the middle.
	for f in [[-21.0, 8.4, -9.6, 7.0], [7.4, 7.0, 21.0, 9.0]]:
		_fence(k, Vector3(f[0], 0, f[1]), Vector3(f[2], 0, f[3]))
	# Ladders in the first rows, baskets at their feet, fruit in the grass.
	for l in [[9.6, -7.0, -0.7], [-9.3, 0.6, 0.9]]:
		var foot := Vector3(l[0], 0, l[1])
		Kit.ladder(k, foot, foot + Vector3(float(l[2]), 2.9, -0.6), 0.55, WOOD.lightened(0.1))
		Kit.basket(k, foot + Vector3(0.9, 0, 0.4), 0.45, [APPLE, APPLE, GOLDEN])
		Kit.basket(k, foot + Vector3(-0.8, 0, 0.7), 0.38, [ORANGE, ORANGE, Color("ffc24a")])
	k.of(TownKit.PAINT, func() -> void:
		for i in 14:
			var a := i * 2.4
			var p := Vector3(cos(a) * (4.4 + 0.25 * i), 0.13, -8.0 + sin(a) * (3.0 + 0.3 * i))
			k.ball(p, Vector3.ONE * 0.27, [APPLE, GOLDEN, ORANGE][i % 3], ([APPLE, GOLDEN, ORANGE][i % 3] as Color).darkened(0.25), 5, 3))
	# Tufts of meadow flowers along the lawn.
	for f in [[-3.6, 5.6], [3.5, 5.4], [-3.8, -8.4], [3.6, -9.0], [7.9, -0.4], [-9.6, -5.6]]:
		k.flowers(Vector3(f[0], 0, f[1]), 0.8, [Color("ffffff"), Color("ffd95a"), Color("ff9ab8")], 7, 0.42, int(f[0] * 3.0))
	for r in [[2.6, 1.6, 2.3, false], [3.5, 2.3, -2.2, true], [-4.2, -9.6, 0.6, false], [-2.6, 2.7, 1.2, false]]:
		_rabbit(k, Vector3(r[0], 0, r[1]), r[2], r[3], Color("fff4e8") if r[3] else Color("e0b894"))


static func _name_board(k: TownKit) -> void:
	k.on(Vector3(-6.0, 0, 6.4), 0.0, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.tube([Vector3(s * 1.85, 0, 0), Vector3(s * 1.95, 1.2, 0), Vector3(s * 1.7, 2.3, 0), Vector3(s * 1.2, 2.75, 0)], [0.18, 0.13, 0.11, 0.05], TownKit.BARK, 6, TownKit.BARK.lightened(0.15)))
		Kit.board(k, Vector3(0, 1.62, 0.02), Basis.IDENTITY, 3.3, 0.85, Color("5fb35a"))
		for i in 7:
			var x := -1.8 + i * 0.6
			k.foliage(Vector3(x, 2.45 + 0.35 * cos(x * 0.8), 0), Vector3(0.95, 0.7, 0.8), Color("a6e070"), Color("4f9e4c"), 3.0, i, 7, 4)
			k.of(TownKit.PAINT, func() -> void: k.ball(Vector3(x + 0.15, 2.3 + 0.35 * cos(x * 0.8), 0.38), Vector3.ONE * 0.28, [APPLE, GOLDEN, ORANGE][i % 3], [APPLE_LOW, Color("e89a1a"), Color("e8781a")][i % 3], 6, 4))
		Kit.basket(k, Vector3(-2.7, 0, 0.3), 0.5, [APPLE, GOLDEN, APPLE])
		Kit.basket(k, Vector3(2.6, 0, 0.3), 0.42, [ORANGE, Color("ffc24a")]))


static func _fence(k: TownKit, a: Vector3, b: Vector3) -> void:
	var n := int(a.distance_to(b) / 2.3)
	k.of(TownKit.PAINT, func() -> void:
		for i in n + 1:
			var p := a.lerp(b, float(i) / n)
			k.lathe(p, [[0.13, 0.0], [0.1, 1.0], [0.0, 1.12]], WOOD, 5, WOOD.lightened(0.2))
			if i < n:
				var q := a.lerp(b, float(i + 1) / n)
				for y: float in [0.4, 0.8]:
					k.post(p + Vector3(0, y + 0.03 * sin(i * 2.0), 0), q + Vector3(0, y - 0.04 * sin(i * 1.3), 0), 0.065, 0.055, WOOD.lightened(0.1), 4))


## The fruit press: an oak tub under a brass screw, juice running into a pail.
static func _press(k: TownKit) -> void:
	k.on(Vector3(-6.2, 0, -3.6), 0.25, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3.ZERO, [[1.05, 0.0], [1.05, 0.34], [0.95, 0.4], [0.9, 0.34], [0.0, 0.34]], TownKit.MARBLE_LOW, 12, TownKit.MARBLE)
			for s: float in [-1.0, 1.0]:
				k.box(Vector3(s * 1.15, 1.5, 0), Vector3(0.24, 3.0, 0.3), WOOD)
			k.box(Vector3(0, 2.85, 0), Vector3(2.9, 0.34, 0.4), WOOD.lightened(0.08))
			k.lathe(Vector3(0, 1.62, 0), [[0.0, 0.0], [0.66, 0.0], [0.66, 0.16], [0.0, 0.18]], WOOD.lightened(0.2), 12, Color(0, 0, 0, 0), true)
			for i in 9:
				var a := i * 2.4
				k.ball(Vector3(cos(a) * 0.42, 1.52, sin(a) * 0.42), Vector3.ONE * 0.32, APPLE, APPLE_LOW, 6, 4))
		k.tower(Vector3.ZERO, [[0.74, 0.4], [0.78, 1.5]], WOOD.lightened(0.15), TownKit.WOOD, 14)
		k.of(TownKit.GOLD, func() -> void:
			for y: float in [0.6, 1.3]:
				k.lathe(Vector3.ZERO, [[0.80, y - 0.05], [0.83, y], [0.80, y + 0.05]], Kit.BRASS, 14)
			k.tube([Vector3(0, 1.75, 0), Vector3(0, 3.5, 0)], [0.11, 0.11], Kit.BRASS, 7, Color(0, 0, 0, 0), 5.0, 0.4)
			k.post(Vector3(-0.85, 3.45, 0), Vector3(0.85, 3.45, 0), 0.07, 0.07, Kit.BRASS, 5)
			for s: float in [-0.85, 0.85]:
				k.ball(Vector3(s, 3.45, 0), Vector3.ONE * 0.26, GOLD_TRIM, Color(0, 0, 0, 0), 6, 4)
			k.post(Vector3(0, 0.3, 0.95), Vector3(0, 0.22, 1.35), 0.09, 0.08, Kit.BRASS, 6))
		k.of(TownKit.MAGIC, func() -> void: k.post(Vector3(0, 0.24, 1.33), Vector3(0, 0.02, 1.42), 0.05, 0.05, Color("ffb84a"), 5))
		k.barrel(Vector3(1.9, 0, 0.5), 0.46, 1.05, WOOD)
		k.barrel(Vector3(2.5, 0, -0.35), 0.46, 1.05, WOOD.darkened(0.1))
		k.crate(Vector3(-2.1, 0, 0.4), 0.8, 0.3, WOOD)
		k.of(TownKit.PAINT, func() -> void:
			for i in 5:
				k.ball(Vector3(-2.1 + 0.24 * cos(i * 1.3), 0.9, 0.4 + 0.24 * sin(i * 1.3)), Vector3.ONE * 0.32, [APPLE, ORANGE][i % 2], APPLE_LOW, 6, 4)
			for i in 3:
				k.lathe(Vector3(1.75 + i * 0.16, 1.06, 0.45 + 0.1 * (i % 2)), [[0.07, 0.0], [0.07, 0.2], [0.03, 0.28], [0.03, 0.36]], Color("ffb84a"), 6, Color("ffe6a0"))))


## A chequered cloth on the lawn, a hamper, a pie, cups and cushions.
static func _picnic(k: TownKit) -> void:
	k.on(Vector3(5.5, 0, -3.0), 0.35, func() -> void:
		var n := 6
		k.of(TownKit.PAINT, func() -> void:
			for i in n:
				for j in n:
					var x := (i - n * 0.5) * 0.62
					var z := (j - n * 0.5) * 0.62
					var col := Color("fff6ea") if (i + j) % 2 else Color("ff7a86")
					k.quad(Vector3(x, 0.05, z), Vector3(x + 0.62, 0.05, z), Vector3(x + 0.62, 0.05, z + 0.62), Vector3(x, 0.05, z + 0.62), col)
			# The hamper, its lid open.
			k.box(Vector3(-0.9, 0.36, -0.8), Vector3(1.0, 0.6, 0.65), Color("d8a860"))
			k.box(Vector3(-0.9, 0.86, -1.18), Vector3(1.04, 0.08, 0.68), Color("e8bc78"), Basis(Vector3.RIGHT, 1.15))
			k.ball(Vector3(-1.05, 0.7, -0.75), Vector3(0.3, 0.3, 0.7), Color("e8b060"), Color("c07a30"), 7, 4)
			k.ball(Vector3(-0.7, 0.68, -0.75), Vector3.ONE * 0.3, APPLE, APPLE_LOW, 6, 4)
			# The pie.
			k.lathe(Vector3(0.35, 0.05, 0.2), [[0.36, 0.0], [0.46, 0.16], [0.4, 0.22], [0.0, 0.28]], Color("f0b45a"), 12, Color("ffd890"))
			for i in 5:
				k.ball(Vector3(0.35 + 0.2 * cos(i * 1.256), 0.32, 0.2 + 0.2 * sin(i * 1.256)), Vector3.ONE * 0.12, APPLE, APPLE_LOW, 5, 3)
			for c in [[1.1, -0.5, Color("8fd0ff")], [-0.5, 0.9, Color("ffc6da")], [1.2, 0.8, Color("fff0a8")]]:
				k.lathe(Vector3(c[0], 0.05, c[1]), [[0.26, 0.0], [0.3, 0.03], [0.0, 0.03]], Color("ffffff"), 9)
				k.lathe(Vector3(c[0], 0.08, c[1]), [[0.1, 0.0], [0.15, 0.2], [0.11, 0.17]], c[2], 8)
			for c in [[-1.9, 0.9, Color("c79aff")], [2.0, -0.6, Color("ffcf5c")], [0.6, 2.0, Color("7fd8c8")]]:
				k.ball(Vector3(c[0], 0.17, c[1]), Vector3(0.95, 0.34, 0.95), (c[2] as Color).lightened(0.2), c[2], 9, 4)))


## The scarecrow in his patch of pumpkins.
static func _scarecrow(k: TownKit) -> void:
	k.on(Vector3(10.5, 0, 4.0), -0.35, func() -> void:
		var coat := Color("4f8fd0")
		k.of(TownKit.PAINT, func() -> void:
			k.post(Vector3.ZERO, Vector3(0, 2.2, 0), 0.08, 0.07, WOOD, 5)
			k.post(Vector3(-1.15, 1.72, 0), Vector3(1.15, 1.72, 0), 0.06, 0.06, WOOD, 5)
			k.lathe(Vector3.ZERO, [[0.52, 0.72], [0.4, 1.2], [0.36, 1.7], [0.2, 1.92]], coat, 9, coat.lightened(0.15))
			for s: float in [-1.0, 1.0]:
				k.post(Vector3(s * 0.2, 1.72, 0), Vector3(s * 0.98, 1.72, 0), 0.2, 0.22, coat, 7)
				for i in 5:
					k.post(Vector3(s * 0.95, 1.72, 0), Vector3(s * 1.35, 1.72 + sin(i * 1.3) * 0.18, cos(i * 1.3) * 0.18), 0.04, 0.015, Color("ffdc82"), 3)
			for i in 9:
				var d := Vector3(cos(i * 0.7), 0, sin(i * 0.7))
				k.post(d * 0.4 + Vector3(0, 0.85, 0), d * 0.55 + Vector3(0, 0.42, 0), 0.06, 0.02, Color("ffdc82"), 3)
			k.box(Vector3(0.12, 1.15, 0.38), Vector3(0.26, 0.26, 0.04), Color("ffcf5c"), Basis(Vector3(0, 0, 1), 0.2))
			k.lathe(Vector3(0, 1.86, 0), [[0.3, 0.0], [0.34, 0.08], [0.2, 0.16]], APPLE, 8)
			# His round head, face and hat.
			k.ball(Vector3(0, 2.36, 0), Vector3(0.84, 0.78, 0.8), Color("ffe6b4"), Color("e8bf84"), 10, 7)
			for s: float in [-1.0, 1.0]:
				k.ball(Vector3(s * 0.16, 2.42, 0.37), Vector3(0.11, 0.15, 0.06), Color("4a3450"), Color("4a3450"), 6, 4)
				k.ball(Vector3(s * 0.27, 2.28, 0.33), Vector3(0.14, 0.09, 0.06), Color("ff9a9a"), Color("ff9a9a"), 6, 4)
			k.tube([Vector3(-0.15, 2.24, 0.36), Vector3(0, 2.18, 0.39), Vector3(0.15, 2.24, 0.36)], [0.02, 0.025, 0.02], Color("a8483a"), 4)
			k.lathe(Vector3(0, 2.6, 0), [[0.72, -0.02], [0.66, 0.06], [0.36, 0.08], [0.3, 0.4], [0.0, 0.62]], Color("e0a848"), 11, Color("ffd88a"), false, Basis(Vector3(0, 0, 1), -0.12), Vector2(8.0, 0.2))
			k.lathe(Vector3(0, 2.6, 0), [[0.38, 0.09], [0.36, 0.2]], APPLE, 11, Color(0, 0, 0, 0), false, Basis(Vector3(0, 0, 1), -0.12))
			# The crow is his friend.
			k.ball(Vector3(0.75, 2.02, 0), Vector3(0.24, 0.24, 0.42), Color("5a5480"), Color("3a3460"), 7, 4)
			k.ball(Vector3(0.75, 2.2, 0.16), Vector3.ONE * 0.2, Color("5a5480"), Color("3a3460"), 6, 4)
			k.post(Vector3(0.75, 2.19, 0.24), Vector3(0.75, 2.17, 0.38), 0.04, 0.005, Color("ffb52e"), 4))
		for p in [[-1.3, 0.9, 0.95], [1.2, 0.9, 0.75], [0.2, 1.25, 0.6], [-1.9, -0.1, 0.65], [2.0, 0.1, 1.05]]:
			pumpkin(k, Vector3(p[0], 0, p[1]), p[2]))


static func pumpkin(k: TownKit, foot: Vector3, wide: float) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for i in 6:
			var a := TAU * i / 6.0
			k.ball(foot + Vector3(cos(a) * wide * 0.24, wide * 0.36, sin(a) * wide * 0.24), Vector3(wide * 0.5, wide * 0.74, wide * 0.5), Color("ffb060"), Color("f07a28"), 5, 4)
		k.tube([foot + Vector3(0, wide * 0.65, 0), foot + Vector3(0.04, wide * 0.88, 0), foot + Vector3(0.14, wide * 0.98, 0)], [0.07, 0.05, 0.04], Kit.LEAF_LOW, 5))


## A rabbit, `up` on its hind legs or sitting in the grass.
static func _rabbit(k: TownKit, foot: Vector3, turn: float, up: bool, col: Color) -> void:
	k.on(foot, turn, func() -> void:
		var low := col.darkened(0.2)
		k.of(TownKit.PAINT, func() -> void:
			var head := Vector3(0, 0.78, 0.1) if up else Vector3(0, 0.5, 0.3)
			k.ball(Vector3(0, 0.34 if up else 0.27, 0), Vector3(0.44, 0.7, 0.46) if up else Vector3(0.46, 0.5, 0.7), col, low, 8, 5)
			k.ball(head, Vector3(0.36, 0.33, 0.38), col, low, 8, 5)
			for s: float in [-1.0, 1.0]:
				k.tube([head + Vector3(s * 0.08, 0.1, -0.04), head + Vector3(s * 0.14, 0.38, -0.08), head + Vector3(s * 0.17, 0.52, -0.05)], [0.05, 0.075, 0.02], col, 5, Color("ffc8c8"))
				k.ball(head + Vector3(s * 0.12, 0.04, 0.14), Vector3.ONE * 0.065, Color("3a2a40"), Color("3a2a40"), 5, 3)
				k.ball(Vector3(s * 0.15, 0.07, 0.2 if up else 0.3), Vector3(0.13, 0.12, 0.26), col, low, 6, 3)
			k.ball(head + Vector3(0, -0.01, 0.19), Vector3(0.06, 0.05, 0.05), Color("ff8aa0"), Color("ff8aa0"), 5, 3)
			k.ball(Vector3(0, 0.2, -0.34 if not up else -0.24), Vector3.ONE * 0.2, Color("ffffff"), Color("f0e4e0"), 6, 4)))
