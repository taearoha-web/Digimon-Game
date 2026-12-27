extends RefCounted
## What stands along the promenade between the great places, always on its outer side: look-outs
## with a telescope, crystal shrines, signposts, arches of roses over the way, a brook with
## its bridge; and on the quiet north and west rim a chapel, a watch tower, a ruined arch
## and a ring of standing stones, with wild meadows round them.

const Kit := preload("res://world/town/quarters/rim_kit.gd")
const IVORY := TownKit.IVORY
const GOLD_TRIM := TownKit.TRIM_GOLD
const WOOD := Color("c08a5a")
const PALE := Color("e6dfee")
const ROSES: Array[Color] = [Color("ff86a8"), Color("fff0f4"), Color("ff6f92")]

const LOOKOUTS := [Vector3(114.6, 0, -23.5), Vector3(-61.8, 0, 95.6), Vector3(-83.4, 0, -76.0)]
const SHRINES := [Vector3(114.6, 0, 21.5), Vector3(-81.6, 0, 81.0)]
## The arches: where on the way, and which way it runs there.
const ARCHES := [[Vector3(85.6, 0, 55.6), Vector3(-12, 0, 18)], [Vector3(27.6, 0, 98.1), Vector3(-20, 0, 4)], [Vector3(-43.6, 0, -86.7), Vector3(18, 0, -10)]]
## The signposts: where, what each looks at, and [name, x of the arrow's point] of its boards.
const POSTS := [
	[Vector3(112.8, 0, -14.5), Vector3(108, 0, -14.5), "ทุ่งลาเวนเดอร์", 1.0, "ท่าเรือเหาะ", -1.0],
	[Vector3(-28.6, 0, 103.0), Vector3(-29.4, 0, 97.8), "สวนสายรุ้ง", 1.0, "ถนนประตูเมือง", -1.0],
	[Vector3(-94.0, 0, 41.0), Vector3(-87, 0, 41), "สถาบันเวท", 1.0, "ทะเลสาบ", -1.0],
]
const STONES := Vector3(-107, 0, 48)
const RUIN := Vector3(-104, 0, -44)
const CHAPEL := Vector3(-47, 0, -103)
const WATCH := Vector3(40, 0, -107)
## The brook: from its spring outside the way, under the bridge, to a pool inside it.
const BROOK: Array[Vector3] = [Vector3(-24.4, 0, 113.0), Vector3(-23.8, 0, 109.0), Vector3(-22.4, 0, 104.4), Vector3(-23.0, 0, 99.2), Vector3(-21.4, 0, 94.2), Vector3(-22.0, 0, 90.6)]


static func build(t: TownBuild) -> void:
	for p: Vector3 in LOOKOUTS:
		var yaw := Kit.inward(p)
		t.piece("Lookout", p, yaw, _lookout, {"view": 70.0})
		for i in 5:
			var a := PI * (1.1 + 0.2 * i)
			t.solid(Kit.spot(p, yaw, cos(a) * 3.7, sin(a) * 3.7), Vector3(2.4, 1.1, 0.4), yaw - a - PI * 0.5)
		t.lawn(p.x, p.z, 5.0)
		t.keep(p.x, p.z, 6.0)
	for p: Vector3 in SHRINES:
		t.piece("CrystalShrine", p, Kit.inward(p), _shrine, {"view": 80.0})
		t.solid_round(p, 1.1)
	var n := 0
	for a in ARCHES:
		var along: Vector3 = a[1]
		var yaw := atan2(along.x, along.z)
		t.piece("RoseArch", a[0], yaw, _rose_arch, {"view": 95.0, "open": true})
		for s: float in [-1.0, 1.0]:
			t.solid_round(Kit.spot(a[0], yaw, s * 4.3, 0), 0.6)
		n += 1
	await t.pace()
	for s in POSTS:
		var p: Vector3 = s[0]
		var to: Vector3 = s[1] - p
		var yaw := atan2(to.x, to.z)
		t.piece("Signpost", p, yaw, _signpost, {"view": 60.0})
		t.sign(s[2], Kit.spot(p, yaw, 0.25 * float(s[3]), 0.17, 2.6), yaw, 0.55)
		t.sign(s[4], Kit.spot(p, yaw, 0.25 * float(s[5]), 0.17, 2.0), yaw, 0.55)
		t.solid_round(p, 0.3)
	_brook(t)
	await t.pace()
	var facing := func(p: Vector3, to: Vector3) -> float: return atan2(to.x - p.x, to.z - p.z)
	var turn: float = facing.call(CHAPEL, Vector3(-40, 0, -88))
	t.piece("Chapel", CHAPEL, turn, _chapel, {"view": 130.0})
	t.solid(Kit.spot(CHAPEL, turn, 0, -0.6), Vector3(5.6, 5.0, 8.4), turn)
	turn = facing.call(WATCH, Vector3(33, 0, -92))
	t.piece("WatchTower", WATCH, turn, _watch_tower, {"view": 150.0})
	t.solid_round(WATCH, 2.4)
	turn = facing.call(RUIN, Vector3(-90, 0, -42))
	t.piece("RoseRuin", RUIN, turn, _ruin, {"view": 95.0})
	for s in [[-2.7, 0.0, 0.8], [2.7, 0.0, 0.8], [5.4, -0.6, 0.9], [-5.2, 0.8, 0.6]]:
		t.solid_round(Kit.spot(RUIN, turn, s[0], s[1]), s[2])
	turn = facing.call(STONES, Vector3(-88, 0, 46))
	t.piece("StandingStones", STONES, turn, _stones, {"view": 100.0})
	for i in 8:
		if i == 0:
			continue
		var a := TAU * i / 8.0
		t.solid_round(Kit.spot(STONES, turn, sin(a) * 5.6, cos(a) * 5.6), 0.8)
	t.solid_round(STONES, 1.0)
	for r: Vector3 in [CHAPEL, WATCH, RUIN, STONES]:
		t.lawn(r.x, r.z, 8.0)
		t.keep(r.x, r.z, 8.5)
	_meadow(t, "MeadowWest", RUIN, 11.0, 19)
	_meadow(t, "MeadowSouthWest", STONES, 11.5, 19)
	_meadow(t, "MeadowNorth", CHAPEL, 11.0, 19)


# --- Along the way ----------------------------------------------------------------------------

## A half-round terrace with a balustrade, a bench either side and a telescope.
static func _lookout(k: TownKit) -> void:
	var post_at := func(i: int) -> Vector3:
		var a := PI * (0.98 + 1.04 * i / 8.0)
		return Vector3(cos(a), 0, sin(a)) * 3.8
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[4.1, 0.0], [4.05, 0.05], [0.0, 0.055]], TownKit.MARBLE_LOW, 16, TownKit.MARBLE, true)
		for i in 9:
			var p: Vector3 = post_at.call(i)
			k.lathe(p, [[0.2, 0.0], [0.11, 0.2], [0.12, 0.86]], TownKit.MARBLE_LOW, 5, TownKit.MARBLE)
		for y: float in [0.25, 0.95]:
			var pts := []
			var rad := []
			for i in 9:
				pts.append((post_at.call(i) as Vector3) + Vector3(0, y, 0))
				rad.append(0.11 if y > 0.5 else 0.06)
			k.tube(pts, rad, TownKit.MARBLE, 5))
	for i in [0, 8]:
		var p: Vector3 = post_at.call(i)
		k.of(TownKit.PAINT, func() -> void: k.lathe(p, [[0.36, 0.0], [0.3, 0.9], [0.5, 1.15], [0.42, 1.12]], TownKit.MARBLE_LOW, 9, TownKit.MARBLE))
		k.foliage(p + Vector3(0, 1.32, 0), Vector3(0.95, 0.7, 0.95), Kit.LEAF, Kit.LEAF_LOW, 3.0, i, 7, 4)
		for j in 6:
			var a := j * 2.4
			var d := Vector3(cos(a), 0.8, sin(a)).normalized()
			Kit.bloom(k, p + Vector3(0, 1.34, 0) + d * Vector3(0.48, 0.36, 0.48), 0.17, [Color("ff9ab8"), Color("ffe27a"), Color("ffffff")][j % 3], d)
	Kit.star(k, Vector3(0, 0.065, 0), Basis(Vector3.RIGHT, -PI * 0.5), 1.7, Color("8fc4ff"), TownKit.PAINT, 8)
	for s: float in [-1.0, 1.0]:
		k.bench(Vector3(s * 2.5, 0.05, -1.4), Basis(Vector3.UP, -s * 1.05), 1.9, WOOD.lightened(0.15))
	# The telescope on its stand, looking out over the world.
	k.of(TownKit.GOLD, func() -> void:
		for i in 3:
			var d := Vector3(cos(TAU * i / 3.0), 0, sin(TAU * i / 3.0)) * 0.42
			k.post(Vector3(0, 1.15, -2.6), Vector3(d.x, 0.05, d.z - 2.6), 0.045, 0.045, Kit.BRASS, 4)
		k.tube([Vector3(0, 1.05, -2.0), Vector3(0, 1.3, -2.6), Vector3(0, 1.34, -2.7), Vector3(0, 1.7, -3.6)], [0.09, 0.1, 0.15, 0.19], Kit.BRASS, 8, GOLD_TRIM))


## A wayside shrine: a little ivory house for a crystal, flowers and candles before it.
static func _shrine(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[1.7, 0.0], [1.65, 0.14], [1.25, 0.16], [1.2, 0.34], [0.0, 0.35]], TownKit.MARBLE_LOW, 10, TownKit.MARBLE, true))
	k.block(Vector3(0, 0.75, -0.1), Vector3(1.4, 0.85, 1.1), PALE, TownKit.STONE)
	k.of(TownKit.PAINT, func() -> void:
		for x: float in [-0.58, 0.58]:
			for z: float in [-0.52, 0.34]:
				k.lathe(Vector3(x, 1.15, z), [[0.12, 0.0], [0.08, 0.12], [0.08, 1.2], [0.13, 1.34]], TownKit.MARBLE_LOW, 6, TownKit.MARBLE)
		k.box(Vector3(0, 1.8, -0.55), Vector3(1.2, 1.3, 0.08), Color("5a62b8")))
	k.on(Vector3(0, 2.5, -0.1), 0.0, func() -> void: k.gable(Vector3.ZERO, 1.4, 1.2, 1.15, TownKit.ROOFS.teal, GOLD_TRIM, 0.4, 0.3))
	k.shard(Vector3(0, 1.85, -0.05), 0.27, 1.05, Color("6fe4ff"))
	k.shard(Vector3(-0.3, 1.45, 0.0), 0.12, 0.42, Color("c79aff"), Basis(Vector3(0, 0, 1), 0.3))
	k.shard(Vector3(0.3, 1.42, 0.02), 0.12, 0.4, Color("ff9ad8"), Basis(Vector3(0, 0, 1), -0.3))
	k.light(Vector3(0, 1.85, 0.2), Color("8fe8ff"), 1.5)
	k.of(TownKit.MAGIC, func() -> void:
		for x: float in [-0.95, -0.75, 0.85]:
			k.ball(Vector3(x, 0.62, 0.75), Vector3(0.07, 0.14, 0.07), Color("fff0b0"), Color("ffa84a"), 5, 3))
	k.of(TownKit.PAINT, func() -> void:
		for x: float in [-0.95, -0.75, 0.85]:
			k.lathe(Vector3(x, 0.34, 0.75), [[0.06, 0.0], [0.055, 0.22], [0.0, 0.22]], Color("fff6e6"), 6))
	Kit.tuft(k, Vector3(0.35, 0.33, 0.8), 0.3, [Color("ff9ab8"), Color("ffffff"), Color("ffe27a")], 5, 0.35, 2)
	for s: float in [-1.0, 1.0]:
		k.foliage(Vector3(s * 1.75, 0.3, 0.2), Vector3(1.1, 0.8, 1.0), Kit.LEAF, Kit.LEAF_LOW, 3.0, s, 7, 4)


## An arch over the way: two stone piers and a bow all grown over with roses.
static func _rose_arch(k: TownKit) -> void:
	for s: float in [-1.0, 1.0]:
		k.block(Vector3(s * 4.3, 0.35, 0), Vector3(1.15, 0.7, 1.15), TownKit.MARBLE_LOW, TownKit.STONE)
		k.block(Vector3(s * 4.3, 1.55, 0), Vector3(0.85, 1.7, 0.85), PALE, TownKit.STONE, 0.94)
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(s * 4.3, 2.48, 0), Vector3(1.1, 0.18, 1.1), TownKit.MARBLE))
		k.lantern(Vector3(s * 3.35, 3.2, 0.0), TownKit.WARM_LIGHT, 1.3)
	var bow := func(w: float) -> Vector3:
		var a := PI * w
		return Vector3(-cos(a) * 4.3, 2.55 + 2.35 * pow(sin(a), 0.85), 0)
	k.of(TownKit.GOLD, func() -> void:
		for z: float in [-0.34, 0.34]:
			var pts := []
			var rad := []
			for i in 10:
				pts.append((bow.call(i / 9.0) as Vector3) + Vector3(0, 0, z))
				rad.append(0.06)
			k.tube(pts, rad, GOLD_TRIM, 4))
	for i in 12:
		var w := (i + 0.5) / 12.0
		var p: Vector3 = bow.call(w)
		var s := 1.25 + 0.2 * sin(i * 2.3)
		k.foliage(p, Vector3(s, s * 0.75, s * 0.85), Kit.LEAF, Kit.LEAF_LOW, 3.0, i, 6, 4)
		for j in 4:
			var z := -1.0 if j == 3 else 1.0
			var a := i * 1.3 + j * 2.1
			var d := Vector3(cos(a) * 0.6, sin(a) * 0.45, z * 0.8).normalized()
			Kit.bloom(k, p + d * s * 0.42, 0.25, ROSES[(i + j) % 3], d)
	for s: float in [-1.0, 1.0]:
		k.foliage(Vector3(s * 4.55, 0.55, 0.35), Vector3(1.2, 1.3, 1.1), Kit.LEAF, Kit.LEAF_LOW, 3.0, s, 7, 4)
		for j in 4:
			Kit.bloom(k, Vector3(s * 4.5 + 0.25 * cos(j * 2.0), 0.6 + 0.28 * sin(j * 2.0), 0.9), 0.19, ROSES[j % 3], Vector3(0.2, 0.3, 1).normalized())


static func _signpost(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[0.5, 0.0], [0.42, 0.2], [0.14, 0.26], [0.1, 0.5], [0.09, 3.1]], WOOD, 7, WOOD.lightened(0.2))
		for b in [[2.6, 1.0, Color("4f8fd0")], [2.0, -1.0, Color("c06a9a")]]:
			var s: float = b[1]
			var y: float = b[0]
			k.box(Vector3(s * 0.25, y, 0.1), Vector3(2.0, 0.44, 0.09), b[2])
			k.tri(Vector3(s * 1.25, y + 0.32, 0.13), Vector3(s * 1.25 + s * 0.42, y, 0.13), Vector3(s * 1.25, y - 0.32, 0.13), b[2], b[2], b[2]))
	k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(0, 3.22, 0), Vector3(0.3, 0.38, 0.3), GOLD_TRIM, Color(0, 0, 0, 0), 7, 5))
	k.lantern(Vector3(-1.05, 3.42, 0.05), TownKit.WARM_LIGHT, 1.0)
	k.of(TownKit.GOLD, func() -> void: k.post(Vector3(0, 3.0, 0.02), Vector3(-1.1, 3.44, 0.05), 0.035, 0.03, GOLD_TRIM, 3))
	Kit.tuft(k, Vector3(0.2, 0, 0.45), 0.55, [Color("ff9ab8"), Color("ffffff"), Color("ffe27a")], 6, 0.42, 5)


## The brook from its spring to its pool, and the bridge the promenade crosses it by.
static func _brook(t: TownBuild) -> void:
	var c := BROOK[3]
	var line := []
	for i in BROOK.size() - 1:
		for j in 4:
			line.append(BROOK[i].cubic_interpolate(BROOK[i + 1], BROOK[maxi(i - 1, 0)], BROOK[mini(i + 2, BROOK.size() - 1)], j / 4.0) - c)
	line.append(BROOK[BROOK.size() - 1] - c)
	var way := Vector3(-20, 0, -4)
	var yaw := atan2(way.x, way.z)
	t.piece("BrookBridge", c, 0.0, func(k: TownKit) -> void:
		var bank := []
		var water := []
		for i in line.size():
			var p: Vector3 = line[i]
			var ahead: Vector3 = ((line[mini(i + 1, line.size() - 1)] as Vector3) - (line[maxi(i - 1, 0)] as Vector3)).normalized()
			var side := Vector3(-ahead.z, 0, ahead.x)
			var w := 1.15 + 0.2 * sin(i * 1.7)
			bank.append([p - side * (w + 0.35) + Vector3(0, 0.02, 0), p + side * (w + 0.35) + Vector3(0, 0.02, 0)])
			water.append([p - side * w + Vector3(0, 0.035, 0), p - side * w * 0.3 + Vector3(0, 0.04, 0), p + side * w * 0.4 + Vector3(0, 0.04, 0), p + side * w + Vector3(0, 0.035, 0)])
		k.of(TownKit.PAINT, func() -> void:
			Kit.skin(k, bank, func(_r: int, _i: int) -> Color: return Color("d8cdb0"), Callable(), Vector3.UP)
			k.lathe(line[line.size() - 1], [[3.1, 0.0], [2.9, 0.03], [0.0, 0.032]], Color("d8cdb0"), 16))
		k.of(TownKit.CRYSTAL, func() -> void:
			Kit.skin(k, water, func(r: int, i: int) -> Color: return Color("4fb4e0") if (r + i) % 3 else Color("9fe4f4"), Callable(), Vector3.UP)
			k.lathe(line[line.size() - 1], [[2.6, 0.04], [1.7, 0.045], [0.0, 0.05]], Color("9fe4f4"), 16, Color("4fb4e0")))
		# The spring: rocks with a small fall.
		var head: Vector3 = line[0]
		k.of(TownKit.PAINT, func() -> void:
			for r in [[-1.5, 0.5, -0.4, 2.2, 1.9], [1.4, 0.4, -0.5, 2.0, 1.5], [0.0, 0.7, -1.4, 2.6, 2.6], [-2.2, 0.2, 0.7, 1.3, 0.9], [2.0, 0.2, 0.8, 1.1, 0.8]]:
				k.ball(head + Vector3(r[0], r[1], r[2] * -1.0), Vector3(r[3], r[4], r[3]), Color("c8c2d4"), TownKit.ROCK_LOW, 7, 5, Basis(Vector3.UP, r[0]), 0.12, r[0]))
		k.of(TownKit.CRYSTAL, func() -> void: Kit.skin(k, [[head + Vector3(-0.5, 1.7, 0.75), head + Vector3(0.5, 1.7, 0.75)], [head + Vector3(-0.55, 1.45, 0.15), head + Vector3(0.55, 1.45, 0.15)], [head + Vector3(-0.7, 0.05, -0.2), head + Vector3(0.7, 0.05, -0.2)]],
			func(r: int, _i: int) -> Color: return [Color("7fd4f0"), Color("c8f4ff"), Color("ffffff")][r], Callable(), Vector3(0, 0, -1)))
		# Lilies on the pool, reeds and iris on the banks.
		var pool: Vector3 = line[line.size() - 1]
		for i in 4:
			var a := i * 1.8
			var p := pool + Vector3(cos(a) * 1.5, 0.07, sin(a) * 1.4)
			k.of(TownKit.PAINT, func() -> void: k.lathe(p, [[0.42, 0.0], [0.0, 0.01]], Color("5fb86a"), 8))
			Kit.bloom(k, p + Vector3(0, 0.12, 0), 0.24, [Color("ffc0dc"), Color("ffffff")][i % 2], Vector3.UP)
		for i in 9:
			var p: Vector3 = line[1 + (i * 2) % (line.size() - 2)]
			if absf(p.z) < 4.6:
				continue
			Kit.tuft(k, p + Vector3(1.75 if i % 2 else -1.75, 0, 0), 0.5, [Color("8a9aff"), Color("ffffff"), Color("c79aff")], 4, 0.75, i)
		# The bridge: planks level with the way, humped parapets of ivory.
		k.on(Vector3.ZERO, yaw, func() -> void:
			k.on(Vector3(0, 0.07, 0), PI * 0.5, func() -> void: Kit.deck(k, Vector3.ZERO, 4.6, 7.4, Color("dcae7c")))
			for s: float in [-1.0, 1.0]:
				var top := []
				var rad := []
				var foot := []
				for i in 9:
					var z := -2.7 + i * 0.675
					var y := 0.55 + 0.75 * sin(PI * i / 8.0)
					top.append(Vector3(s * 3.75, y, z))
					foot.append(Vector3(s * 3.75, 0.0, z))
					rad.append(0.15)
				k.of(TownKit.STONE, func() -> void:
					Kit.skin(k, [foot, top], func(r: int, _i: int) -> Color: return PALE.darkened(0.12 * (1 - r)), func(r: int, i: int) -> Vector2: return Vector2(i * 0.675, (top[i] as Vector3).y * r), Vector3(-s, 0, 0)))
				k.of(TownKit.PAINT, func() -> void:
					k.tube(top, rad, TownKit.MARBLE, 5)
					for z: float in [-2.8, 2.8]:
						k.lathe(Vector3(s * 3.75, 0, z), [[0.36, 0.0], [0.3, 0.2], [0.27, 0.95], [0.38, 1.05], [0.0, 1.2]], TownKit.MARBLE_LOW, 8, TownKit.MARBLE))
				k.lamp(Vector3(s * 3.75, 1.1, 2.8 * s), 1.7, TownKit.WARM_LIGHT, Color("b4a8d4"))), {"view": 85.0})
	for s: float in [-1.0, 1.0]:
		t.solid(Kit.spot(c, yaw, s * 3.75, 0), Vector3(0.5, 1.2, 5.8), yaw)
	t.solid_round(BROOK[0] + Vector3(0, 0, 1.0), 1.9)
	t.lawn(BROOK[0].x, BROOK[0].z, 5.0)
	t.lawn(BROOK[2].x, BROOK[2].z + 1.5, 4.0)
	t.lawn(BROOK[5].x, BROOK[5].z, 4.0)
	for p: Vector3 in BROOK:
		t.keep(p.x, p.z, 4.0)


# --- The quiet rim ----------------------------------------------------------------------------

## A small chapel of pale stone: a steep blue roof, a bell in its turret, a window like a rose.
static func _chapel(k: TownKit) -> void:
	k.block(Vector3(0, 0.25, -0.6), Vector3(5.8, 0.5, 8.4), TownKit.MARBLE_LOW, TownKit.STONE)
	k.block(Vector3(0, 2.2, -0.9), Vector3(4.8, 3.6, 7.0), PALE, TownKit.STONE)
	k.gable_wall(Vector3(0, 4.0, 0), 4.8, 4.0, 2.6, PALE)
	k.on(Vector3(0, 3.95, -0.9), 0.0, func() -> void: k.gable(Vector3.ZERO, 4.8, 7.0, 4.1, TownKit.ROOFS.azure, GOLD_TRIM, 0.22, 0.4))
	# The turret over the porch.
	k.block(Vector3(0, 3.6, 2.9), Vector3(2.3, 7.2, 1.3), IVORY, TownKit.STONE, 0.92)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 7.25, 2.9), Vector3(2.5, 0.2, 1.6), TownKit.MARBLE)
		for x: float in [-0.9, 0.9]:
			for z: float in [2.35, 3.45]:
				k.lathe(Vector3(x, 7.3, z), [[0.17, 0.0], [0.12, 0.15], [0.12, 1.35], [0.18, 1.5]], TownKit.MARBLE_LOW, 6, TownKit.MARBLE))
	k.hat(Vector3(0, 8.8, 2.9), 1.65, 3.2, TownKit.ROOFS.azure, 0.0, 0.0, 10)
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(Vector3(0, 7.55, 2.9), [[0.52, 0.0], [0.42, 0.12], [0.34, 0.5], [0.2, 0.75], [0.0, 0.82]], GOLD_TRIM, 10)
		k.ball(Vector3(0, 7.52, 2.9), Vector3.ONE * 0.2, GOLD_TRIM, Color(0, 0, 0, 0), 6, 4)
		k.lathe(Vector3(0, 4.75, 3.52), [[0.85, -0.06], [0.92, 0.04], [0.78, 0.1]], GOLD_TRIM, 14, Color(0, 0, 0, 0), false, Basis(Vector3.RIGHT, PI * 0.5)))
	k.of(TownKit.WINDOW, func() -> void: k.lathe(Vector3(0, 4.75, 3.52), [[0.8, 0.02], [0.45, 0.03], [0.0, 0.04]], Color("9ad0ff"), 14, Color("ffc8ec"), true, Basis(Vector3.RIGHT, PI * 0.5)))
	Kit.star(k, Vector3(0, 4.75, 3.58), Basis.IDENTITY, 0.72, Color("ffe6a0"), TownKit.WINDOW, 6)
	k.door(Vector3(0, 0.1, 3.56), Basis.IDENTITY, 1.4, 2.6, Color("4f6cc8"), GOLD_TRIM, TownKit.MARBLE)
	for s: float in [-1.0, 1.0]:
		for z: float in [-3.4, -1.2, 1.0]:
			k.window(Vector3(s * 2.42, 1.4, z), Basis(Vector3.UP, s * PI * 0.5), 0.8, 2.1, TownKit.MARBLE, Color("ffd0a0") if z < 0.0 else Color("a8d8ff"), false)
		k.block(Vector3(s * 1.85, 1.6, 2.75), Vector3(0.6, 3.2, 0.7), TownKit.MARBLE_LOW, TownKit.STONE, 0.7)
		k.lantern(Vector3(s * 1.25, 3.3, 3.75), TownKit.WARM_LIGHT, 1.1)
		Kit.roses(k, [Vector3(s * 2.0, 0.55, 3.4), Vector3(s * 2.25, 1.35, 3.1)], 1.15, [Color("ffffff"), Color("a8c8ff"), Color("ffc0dc")], Vector3(0.2 * s, 0.2, 1).normalized(), 4)
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(0, 0, 4.6), [[1.9, 0.0], [1.85, 0.07], [0.0, 0.075]], TownKit.MARBLE_LOW, 12, TownKit.MARBLE, true))


## An old watch tower, ivy up its side, a lantern room of timber under a green hat.
static func _watch_tower(k: TownKit) -> void:
	k.tower(Vector3.ZERO, [[2.5, 0.0], [2.3, 0.8], [1.8, 2.4], [1.65, 6.6], [2.0, 7.4]], PALE, TownKit.STONE, 12)
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[1.9, 7.35], [2.7, 7.5], [2.7, 7.7], [0.0, 7.72]], WOOD, 12, WOOD.lightened(0.15), true)
		for i in 6:
			var d := Vector3(sin(TAU * i / 6.0), 0, cos(TAU * i / 6.0))
			k.post(d * 2.4 + Vector3(0, 7.7, 0), d * 2.2 + Vector3(0, 9.9, 0), 0.1, 0.09, WOOD, 5)
			k.post(d * 1.8 + Vector3(0, 6.6, 0), d * 2.6 + Vector3(0, 7.45, 0), 0.09, 0.09, WOOD, 4)
		k.lathe(Vector3.ZERO, [[2.5, 8.5], [2.6, 8.58], [2.5, 8.66]], WOOD.lightened(0.2), 12))
	k.hat(Vector3(0, 9.8, 0), 3.0, 4.2, TownKit.ROOFS.teal, 0.6, 2.0, 12)
	k.of(TownKit.MAGIC, func() -> void: k.ball(Vector3(0, 8.6, 0), Vector3(0.9, 1.1, 0.9), Color("fff0b0"), Color("ffb84a"), 8, 6))
	k.light(Vector3(0, 8.6, 0), TownKit.WARM_LIGHT, 3.0)
	k.door(Vector3(0, 0, 2.38), Basis.IDENTITY, 1.2, 2.2, Color("4f9e8a"), GOLD_TRIM, TownKit.MARBLE_LOW)
	for w in [[0.0, 4.0, 1.75], [2.0, 3.0, 1.78], [-1.2, 5.2, 1.7]]:
		var turn := Basis(Vector3.UP, float(w[0]))
		k.window(turn * Vector3(0, w[1], w[2]), turn, 0.6, 1.1, WOOD)
	for i in 6:
		var a := 0.8 + 0.12 * sin(i * 2.0)
		k.foliage(Vector3(sin(a) * (2.25 - 0.08 * i), 0.6 + i * 0.95, cos(a) * (2.25 - 0.08 * i)), Vector3.ONE * (1.35 - 0.12 * i), Kit.LEAF, Kit.LEAF_LOW, 3.0, i, 7, 4)
	var top := Vector3(cos(2.0), 0, sin(2.0)) * 0.6 + Vector3(0, 14.2, 0)
	k.of(TownKit.PAINT, func() -> void: k.post(top, top + Vector3(0, 1.5, 0), 0.05, 0.04, WOOD, 4))
	Kit.ribbon(k, top + Vector3(0, 1.2, 0), Vector3(2.2, 0.1, 0), 0.7, Color("ff7f9e"), Color("ffd98a"), 3.0)


## Two broken arches of an older town, roses all over them.
static func _ruin(k: TownKit) -> void:
	var old := Color("ece6f0")
	for s: float in [-1.0, 1.0]:
		k.block(Vector3(s * 2.7, 0.35, 0), Vector3(1.5, 0.7, 1.4), old.darkened(0.12), TownKit.STONE)
		k.block(Vector3(s * 2.7, 2.1, 0), Vector3(1.05, 2.8, 1.05), old, TownKit.STONE, 0.95)
	var bow := func(w: float) -> Vector3: return Vector3(-cos(PI * w) * 2.7, 3.4 + sin(PI * w) * 2.7, 0)
	k.of(TownKit.STONE, func() -> void:
		var pts := []
		var rad := []
		for i in 10:
			pts.append(bow.call(i / 9.0 * 0.70))
			rad.append(0.55 if i < 9 else 0.4)
		k.tube(pts, rad, old, 6)
		k.tube([bow.call(1.0), bow.call(0.9), bow.call(0.84)], [0.55, 0.5, 0.38], old, 6))
	# The wall beside it, stepped where it fell, and the drums of a column.
	for b in [[4.2, 1.5, 2.0, 3.0], [5.6, 0.95, 1.2, 1.9], [6.6, 0.45, 1.0, 0.9]]:
		k.block(Vector3(b[0], b[1], -0.5), Vector3(b[2], b[3], 0.8), old, TownKit.STONE)
	k.tower(Vector3(-5.2, 0, 0.8), [[0.62, 0.0], [0.55, 0.3], [0.5, 1.6], [0.44, 1.8]], old, TownKit.STONE, 9)
	k.on(Vector3(-4.0, 0.42, 2.4), Basis(Vector3.UP, 0.6) * Basis(Vector3(0, 0, 1), PI * 0.5), func() -> void: k.tower(Vector3.ZERO, [[0.45, -0.9], [0.45, 0.9]], old, TownKit.STONE, 9))
	k.block(Vector3(1.4, 0.25, 2.6), Vector3(1.0, 0.5, 0.7), old, TownKit.STONE)
	var vine := []
	for i in 9:
		vine.append((bow.call(0.02 + i * 0.08) as Vector3) + Vector3(0, 0.2, 0.2))
	Kit.roses(k, vine, 1.25, ROSES, Vector3(0, 0.15, 1).normalized(), 4)
	Kit.roses(k, [Vector3(-2.9, 0.6, 0.8), Vector3(-3.1, 1.6, 0.6), Vector3(-2.9, 2.6, 0.55), Vector3(2.6, 0.6, 0.8), Vector3(3.6, 1.1, 0.2), Vector3(4.4, 2.6, 0.1), Vector3(5.7, 1.6, 0.1)], 1.3, ROSES, Vector3(0, 0.2, 1).normalized(), 4)
	k.wisteria(Vector3(-1.9, 5.3, 0.1), Vector3(0.9, 5.7, 0.1), 1.3, Color("ffc4dc"), Color("fff4f8"), 5)
	k.bench(Vector3(0, 0, -1.6), Basis.IDENTITY, 2.2, TownKit.MARBLE)
	k.light(Vector3(0, 2.6, 0), Color("ffc8d8"), 1.6)


## Eight old stones in a ring, runes alight on them, and a crystal hanging over the altar.
static func _stones(k: TownKit) -> void:
	var rock := Color("e6e0ee")
	for i in 8:
		# The way in is open.
		if i == 0:
			continue
		var a := TAU * i / 8.0
		var h := 3.4 + 0.9 * sin(i * 2.3)
		k.on(Vector3(sin(a) * 5.6, 0, cos(a) * 5.6), Basis(Vector3.UP, a + PI) * Basis(Vector3(0, 0, 1), 0.05 * sin(i * 3.1)), func() -> void:
			k.block(Vector3(0, h * 0.5 - 0.1, 0), Vector3(1.45, h, 0.85), rock, TownKit.PAINT, 0.74, 0.22)
			k.foliage(Vector3(0, h - 0.05, 0), Vector3(1.2, 0.34, 0.8), Color("a8d87a"), Kit.LEAF_LOW, 3.0, i, 7, 4)
			k.of(TownKit.MAGIC, func() -> void:
				var glow: Color = [Color("6fe4ff"), Color("9ad0ff"), Color("b79aff")][i % 3]
				var lines := [[[-0.2, 1.4, 0.2, 2.0], [0.2, 2.0, -0.2, 2.5], [0.0, 1.2, 0.0, 2.7]], [[-0.25, 1.4, 0.25, 1.4], [-0.25, 1.4, 0.0, 2.3], [0.25, 1.4, 0.0, 2.3]], [[0.0, 1.3, 0.0, 2.5], [0.0, 2.5, 0.26, 2.1], [0.0, 2.0, 0.26, 1.6]]]
				for l in lines[i % 3]:
					var z := func(y: float) -> float: return 0.43 * lerpf(1.0, 0.74, y / h) + 0.015
					k.post(Vector3(l[0], l[1], z.call(l[1])), Vector3(l[2], l[3], z.call(l[3])), 0.045, 0.045, glow, 4)))
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[2.4, 0.0], [2.3, 0.06], [0.0, 0.065]], rock.darkened(0.1), 14, rock.lightened(0.15), true)
		k.lathe(Vector3.ZERO, [[0.95, 0.0], [0.8, 0.2], [0.7, 0.75], [1.0, 0.9], [0.0, 0.95]], rock.darkened(0.15), 9, rock.lightened(0.2)))
	k.of(TownKit.MAGIC, func() -> void: k.lathe(Vector3.ZERO, [[1.85, 0.07], [1.97, 0.072]], Color("7fdcff"), 18))
	k.shard(Vector3(0, 2.1, 0), 0.42, 1.5, Color("6fe4ff"))
	for i in 3:
		var a := TAU * i / 3.0
		k.shard(Vector3(cos(a) * 0.9, 1.75 + 0.2 * i, sin(a) * 0.9), 0.13, 0.45, Color("b79aff"), Basis(Vector3(0, 0, 1), 0.3 * i))
	k.light(Vector3(0, 2.1, 0), Color("8fe8ff"), 2.2)
	for m in [[2.4, 3.6, 0.36], [2.9, 3.3, 0.24], [-3.4, 2.4, 0.4], [-3.0, 2.9, 0.22]]:
		k.mushroom(Vector3(m[0], 0, m[1]), m[2], float(m[2]) * 1.7, Color("7fd8ff"), Color(0, 0, 0, 0), true, m[0])


## Tall grass and wild flowers in a ring round `c`, `r` metres out.
static func _meadow(t: TownBuild, node_name: String, c: Vector3, r: float, count: int) -> void:
	var places: Array[Transform3D] = []
	for i in count * 3:
		if places.size() >= count:
			break
		var a := t.rng.randf() * TAU
		var p := c + Vector3(cos(a), 0, sin(a)) * r * t.rng.randf_range(0.72, 1.25)
		if TownPlan.off_street(Vector2(p.x, p.z)) < 1.2 or Vector2(p.x, p.z).length() > 134.0:
			continue
		places.append(TownBuild.put(p.x - c.x, p.z - c.z, t.rng.randf_range(0.9, 1.5), t.rng.randf() * TAU))
	Kit.grow(t, node_name, c, 0.0, func(k: TownKit) -> void:
		k.sway = 1.6
		k.of(TownKit.PAINT, func() -> void:
			for i in 9:
				var a := i * 2.4
				var d := Vector3(cos(a), 0, sin(a))
				var side := Vector3(-sin(a), 0, cos(a)) * 0.07
				var foot := d * 0.09 * i
				k.tri(foot - side, foot + d * 0.22 + Vector3(0, 0.55 + 0.1 * (i % 3), 0), foot + side, Kit.LEAF_LOW, Color("c8f08a"), Kit.LEAF_LOW))
		for i in 4:
			var a := i * 1.9
			var p := Vector3(cos(a) * 0.45, 0.62 + 0.12 * (i % 2), sin(a) * 0.45)
			Kit.bloom(k, p, 0.17, [Color("ff7a7a"), Color("ffffff"), Color("8a9aff"), Color("ffd95a")][i], Vector3(cos(a) * 0.4, 1, sin(a) * 0.4).normalized()), places, {"view": 60.0})
