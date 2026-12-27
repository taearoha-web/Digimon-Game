extends RefCounted
## What stands in the academy's forecourt and along its street (academy.gd places it): the
## gate, the circle of magic, the three keepers' places, the training yard, the rune stones.
## Every function draws into the TownKit `k`, the front facing +z.

const Arcane := preload("res://world/town/quarters/arcane_shapes.gd")
const Halls := preload("res://world/town/quarters/academy_halls.gd")
const GOLD := Color("ffcf5c")
const WALL := Color("fffaf0")
const TRIM := Color("fff8ea")
const SAPPHIRE := Color("3f66e6")
const VIOLET := Color("8a5cf0")
const RUNE := Color("a8ecff")


## The gate over the street: a wide pointed arch between two crystal-topped piers, a small
## arch on each side, the name board hung in the crown (its face at z 0.5, middle at y 4.35).
static func gate(k: TownKit) -> void:
	for s: float in [-1.0, 1.0]:
		k.block(Vector3(s * 4.35, 0.4, 0), Vector3(1.9, 0.8, 1.9), Halls.FOOT)
		k.block(Vector3(s * 4.35, 2.7, 0), Vector3(1.45, 3.9, 1.45), WALL)
		k.of(TownKit.PAINT, func() -> void:
			k.box(Vector3(s * 4.35, 4.75, 0), Vector3(1.85, 0.26, 1.85), TRIM)
			k.box(Vector3(s * 4.35, 0.85, 0), Vector3(1.75, 0.16, 1.75), TRIM))
		k.of(TownKit.SHINGLE, func() -> void: k.lathe(Vector3(s * 4.35, 4.88, 0), [[1.35, 0.0], [0.62, 0.7], [0.34, 1.35], [0.0, 1.5]], Halls.AZURE[0], 4, Halls.AZURE[1], true, Basis(Vector3.UP, PI * 0.25)))
		k.of(TownKit.GOLD, func() -> void:
			k.lathe(Vector3(s * 4.35, 6.1, 0), [[0.12, 0.0], [0.42, 0.18], [0.2, 0.3]], GOLD, 8)
			for z: float in [-0.76, 0.76]:
				Arcane.ring(k, Vector3(s * 4.35, 2.0, z), Basis.IDENTITY, 0.44, 0.05, GOLD, 14, 4))
		k.shard(Vector3(s * 4.35, 7.0, 0), 0.36, 1.35, VIOLET.lightened(0.1) if s < 0.0 else Color("5f9cff"))
		k.light(Vector3(s * 4.35, 7.0, 0), Color("b8a8ff"), 1.4)
		# A lit niche with a star in each pier.
		for z: float in [-1.0, 1.0]:
			var face := Basis(Vector3.UP, 0.0 if z > 0.0 else PI)
			Halls.lancet(k, Vector3(s * 4.35, 1.35, z * 0.73), face, 0.72, 2.3, Halls.GLASS[0], Halls.GLASS[3])
		# The side arches and their end posts.
		k.arch(Vector3(s * 6.35, 0, 0), Basis.IDENTITY, 1.9, 3.0, 0.42, WALL, TownKit.PAINT, 0.3)
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(s * 6.35, 3.35, 0), Vector3(2.5, 0.2, 0.7), TRIM))
		k.block(Vector3(s * 7.75, 1.5, 0), Vector3(0.95, 3.0, 0.95), WALL)
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(s * 7.75, 3.05, 0), Vector3(1.2, 0.2, 1.2), TRIM))
		k.of(TownKit.GOLD, func() -> void:
			k.ball(Vector3(s * 7.75, 3.5, 0), Vector3.ONE * 0.66, GOLD, Color(0, 0, 0, 0), 9, 6)
			Arcane.ring(k, Vector3(s * 6.35, 2.2, 0), Basis.IDENTITY, 0.42, 0.04, GOLD, 12, 4)
			Arcane.star(k, Vector3(s * 6.35, 2.2, 0.02), Basis.IDENTITY, 0.4, 0.14, 4, GOLD, GOLD.darkened(0.2)))
		Halls.ivy(k, Vector3(s * 7.75, 0, 0.42), 3.2)
	# The great arch: a pale band edged with gold, a comb of stars in its crown.
	k.arch(Vector3.ZERO, Basis.IDENTITY, 7.0, 5.7, 0.55, WALL, TownKit.PAINT, 0.12)
	for z: float in [-0.3, 0.3]:
		k.of(TownKit.GOLD, func() -> void: k.rim(Vector3(0, 0, z), Basis.IDENTITY, 6.86, 5.62, 0.075, 0.0, GOLD, 0.12, 4))
	k.of(TownKit.GOLD, func() -> void:
		for i in 7:
			var a := PI * (i + 1.0) / 8.0
			Arcane.star(k, Vector3(cos(a) * 3.8, 2.24 + sin(a) * 3.85 * (1.0 + 0.12 * sin(a)), 0.32), Basis.IDENTITY, 0.30, 0.12, 4, GOLD, GOLD.darkened(0.2), 0.06)
		Arcane.star(k, Vector3(0, 7.0, 0), Basis.IDENTITY, 0.95, 0.36, 8, GOLD, GOLD.darkened(0.22), 0.18)
		Arcane.star(k, Vector3(0, 7.0, 0), Basis(Vector3.UP, PI), 0.95, 0.36, 8, GOLD, GOLD.darkened(0.22), 0.18)
		k.post(Vector3(0, 6.0, 0), Vector3(0, 6.7, 0), 0.1, 0.06, GOLD, 5)
		for s: float in [-1.0, 1.0]:
			k.post(Vector3(s * 1.7, 4.9, 0.28), Vector3(s * 1.7, 5.45, 0.2), 0.035, 0.035, GOLD, 4))
	# The board.
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 4.35, 0.28), Vector3(5.3, 1.0, 0.16), Color("2f3aa6"), Basis.IDENTITY, 0.25)
		for s: float in [-1.0, 1.0]:
			k.lathe(Vector3(s * 2.65, 4.35, 0.2), [[0.5, 0.0], [0.5, 0.16], [0.0, 0.16]], Color("2f3aa6"), 12, Color("4a56d0"), true, Basis(Vector3.RIGHT, PI * 0.5)))
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [-0.5, 0.5]:
			k.box(Vector3(0, 4.35 + y, 0.32), Vector3(5.3, 0.09, 0.2), GOLD)
		for s: float in [-1.0, 1.0]:
			Arcane.ring(k, Vector3(s * 2.65, 4.35, 0.36), Basis.IDENTITY, 0.5, 0.06, GOLD, 14, 4, -PI * 0.5 if s > 0.0 else PI * 0.5, PI * 0.5 if s > 0.0 else PI * 1.5)
			Arcane.star(k, Vector3(s * 2.72, 4.35, 0.4), Basis.IDENTITY, 0.28, 0.11, 5, GOLD, GOLD.darkened(0.2), 0.05))
	k.lantern(Vector3(-2.75, 4.0, 0.2), Color("b8ccff"), 1.2)
	k.lantern(Vector3(2.75, 4.0, 0.2), Color("b8ccff"), 1.2)


## The circle of magic let into the court's paving, 6 m in radius, all of it flat.
static func circle(k: TownKit) -> void:
	var up := Arcane.FLOOR
	var deep := Color("8496ee")
	var dark := Color("6468cc")
	k.of(TownKit.PAINT, func() -> void:
		Arcane.band(k, Vector3(0, 0.030, 0), up, 4.75, 5.75, deep, dark, 48)
		Arcane.band(k, Vector3(0, 0.024, 0), up, 1.75, 4.70, Color("f4f0ff"), Color("d3ccf6"), 48)
		Arcane.band(k, Vector3(0, 0.030, 0), up, 0.0, 1.75, Color("a48cf0"), dark, 28)
		# Eight pale rays between the bands.
		for i in 8:
			var b := up.rotated(Vector3.UP, TAU * i / 8.0)
			k.tri(Vector3(0, 0.028, 0) + b * Vector3(0.55, 1.7, 0), Vector3(0, 0.028, 0) + b * Vector3(-0.55, 1.7, 0), Vector3(0, 0.028, 0) + b * Vector3(0, 4.7, 0), Color("a9b8ff"), Color("8f98f4"), Color("c9c4ff")))
	k.of(TownKit.GOLD, func() -> void:
		for r: Array in [[5.75, 0.16], [4.62, 0.12], [1.80, 0.12], [3.20, 0.06]]:
			Arcane.band(k, Vector3(0, 0.036, 0), up, r[0], float(r[0]) + float(r[1]), GOLD, GOLD, 48)
		# Two squares make the eight-pointed star.
		for i in 8:
			var a := TAU * i / 8.0
			var b := a + TAU / 4.0
			Arcane.stroke(k, Vector3(0, 0.040, 0), up, Vector2(cos(a), sin(a)) * 4.62, Vector2(cos(b), sin(b)) * 4.62, 0.10, GOLD)
		Arcane.star(k, Vector3(0, 0.038, 0), up, 1.55, 0.6, 8, GOLD, GOLD.darkened(0.25), 0.02))
	k.of(TownKit.MAGIC, func() -> void:
		for i in 8:
			var a := TAU * (i + 0.5) / 8.0
			Arcane.band(k, Vector3(cos(a) * 3.26, 0.044, sin(a) * 3.26), up, 0.0, 0.20, Color("e8fbff"), RUNE, 8))
	for i in 16:
		var a := TAU * i / 16.0
		Arcane.rune(k, Vector3(cos(a) * 5.25, 0.044, sin(a) * 5.25), up.rotated(Vector3.UP, -a - PI * 0.5), 0.72, i, RUNE)


## The job master's hall of arms: a raised floor, four posts, a sweeping blue roof, crossed
## swords on the back wall, a drum and a rack.
static func dojo(k: TownKit) -> void:
	var wood := Color("a586d6")
	k.block(Vector3(0, 0.16, 0), Vector3(5.2, 0.32, 3.8), Halls.FOOT.lightened(0.3))
	k.of(TownKit.WOOD, func() -> void: k.quad(Vector3(-2.45, 0.33, -1.75), Vector3(2.45, 0.33, -1.75), Vector3(2.45, 0.33, 1.75), Vector3(-2.45, 0.33, 1.75), Color("e0b98a")))
	k.block(Vector3(0, 1.75, -1.5), Vector3(4.3, 2.8, 0.18), Color("fff3dd"), TownKit.PAINT)
	k.of(TownKit.PAINT, func() -> void:
		for x: float in [-2.15, 2.15]:
			for z: float in [-1.5, 1.5]:
				k.lathe(Vector3(x, 0.3, z), [[0.24, 0.0], [0.24, 0.16], [0.14, 0.3], [0.13, 3.0]], wood, 8, wood.lightened(0.12))
		for z: float in [-1.5, 1.5]:
			k.box(Vector3(0, 3.1, z), Vector3(5.0, 0.22, 0.2), wood)
		k.box(Vector3(0, 0.62, -1.42), Vector3(4.2, 0.5, 0.1), wood)
		# The round shield behind the swords.
		Arcane.band(k, Vector3(0, 1.95, -1.38), Basis.IDENTITY, 0.0, 0.88, Color("4a5fe0"), Color("2f3aa6"), 20)
		# The drum on its stand.
		k.lathe(Vector3(-1.45, 1.15, -0.75), [[0.40, -0.42], [0.50, -0.2], [0.50, 0.2], [0.40, 0.42]], Color("d8486a"), 14, Color("f0708a"), false, Basis(Vector3.RIGHT, PI * 0.5))
		k.lathe(Vector3(-1.45, 1.15, -0.75), [[0.40, 0.42], [0.0, 0.43]], Color("fff0d8"), 14, Color("fff0d8"), false, Basis(Vector3.RIGHT, PI * 0.5))
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(-1.45 + s * 0.4, 0.55, -0.75), Vector3(0.1, 0.55, 0.7), wood))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, Vector3(0, 1.95, -1.36), Basis.IDENTITY, 0.9, 0.07, GOLD, 20, 4)
		Arcane.star(k, Vector3(0, 1.95, -1.34), Basis.IDENTITY, 0.42, 0.16, 8, GOLD, GOLD.darkened(0.2))
		Arcane.ring(k, Vector3(-1.45, 1.15, -0.34), Basis.IDENTITY, 0.42, 0.045, GOLD, 14, 4))
	for s: float in [-1.0, 1.0]:
		sword(k, Vector3(s * 0.62, 1.32, -1.26), Basis(Vector3.BACK, s * 0.78), 1.75)
		k.lantern(Vector3(s * 1.75, 3.05, 1.55), TownKit.WARM_LIGHT, 1.0)
	weapon_rack(k, Vector3(1.35, 0.33, -0.95), Basis.IDENTITY, 1.3)


## The dojo's roof, its eaves at y 0 (a piece of its own that opens over the hero).
static func dojo_roof(k: TownKit) -> void:
	k.roof(Vector3.ZERO, 6.2, 4.9, 1.9, Color("4a72ee"), GOLD, 0.45, 0.13, 6, 4)
	k.of(TownKit.GOLD, func() -> void: Arcane.star(k, Vector3(0, 2.7, 0), Basis.IDENTITY, 0.5, 0.2, 8, GOLD, GOLD.darkened(0.2), 0.1))


## A sword standing on its point at `tip`, `h` long; `turn` leans it.
static func sword(k: TownKit, tip: Vector3, turn: Basis, h: float, blade := Color("dbe6ff"), grip := Color("5a3f8a")) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.box(tip + turn * Vector3(0, h * 0.40, 0), Vector3(h * 0.085, h * 0.68, 0.035), blade, turn * Basis(Vector3.RIGHT, PI), 0.05, 0.35)
		k.post(tip + turn * Vector3(0, h * 0.76, 0), tip + turn * Vector3(0, h * 0.95, 0), 0.032, 0.032, grip, 5))
	k.of(TownKit.GOLD, func() -> void:
		k.box(tip + turn * Vector3(0, h * 0.75, 0), Vector3(h * 0.26, 0.06, 0.07), GOLD, turn)
		k.ball(tip + turn * Vector3(0, h * 0.98, 0), Vector3.ONE * 0.11, GOLD, Color(0, 0, 0, 0), 5, 4))


## A rack of arms `w` wide: swords, a spear, a staff.
static func weapon_rack(k: TownKit, foot: Vector3, turn: Basis, w: float) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.box(foot + turn * Vector3(s * w * 0.5, 0.6, 0), Vector3(0.12, 1.2, 0.16), TownKit.TIMBER, turn)
			k.box(foot + turn * Vector3(s * w * 0.5, 0.05, 0), Vector3(0.16, 0.1, 0.6), TownKit.TIMBER, turn)
		for y: float in [0.35, 1.05]:
			k.box(foot + turn * Vector3(0, y, 0), Vector3(w, 0.1, 0.12), TownKit.TIMBER.lightened(0.1), turn))
	var n := maxi(3, int(w / 0.42))
	for i in n:
		var p := foot + turn * Vector3((i + 0.5) / n * w * 0.9 - w * 0.45, 0.08, 0.14)
		var lean := turn * Basis(Vector3.RIGHT, -0.10)
		if i % 3 == 1:
			k.of(TownKit.PAINT, func() -> void: k.post(p, p + lean * Vector3(0, 1.75, 0), 0.03, 0.03, Color("a0703c"), 5))
			k.of(TownKit.PAINT, func() -> void: k.lathe(p + lean * Vector3(0, 1.72, 0), [[0.03, 0.0], [0.09, 0.12], [0.0, 0.42]], Color("dbe6ff"), 4, Color("ffffff"), true, lean))
		else:
			sword(k, p, lean, 1.45 - 0.1 * (i % 2), Color("dbe6ff"), [Color("d0486a"), Color("3f66e6"), Color("5a3f8a")][i % 3])


## The skill master's lectern: a great open book on a crystal stand under a canopy of gold
## ribs and blue glass on five slim columns; shelves of books curve behind.
static func lectern(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[2.7, 0.0], [2.7, 0.16], [2.4, 0.16], [2.4, 0.32], [0.0, 0.32]], Color("d6cfee"), 20, WALL, true)
		Arcane.band(k, Vector3(0, 0.335, 0), Arcane.FLOOR, 0.0, 2.1, Color("6a55d8"), Color("3b46bc"), 20))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.band(k, Vector3(0, 0.34, 0), Arcane.FLOOR, 2.05, 2.18, GOLD, GOLD, 20)
		Arcane.ring(k, Vector3(0, 0.32, 0), Arcane.FLOOR, 2.42, 0.045, GOLD, 24, 4))
	for i in 5:
		var a := PI + (i - 2) * 0.98
		Arcane.column(k, Vector3(sin(a) * 2.1, 0.32, cos(a) * 2.1), 0.15, 3.0, WALL, 8)
	# Curved shelves between the back columns.
	for i in 4:
		var a := PI + (i - 1.5) * 0.98
		k.on(Vector3(sin(a) * 1.92, 0.32, cos(a) * 1.92), a + PI, func() -> void:
			k.of(TownKit.WOOD, func() -> void: k.box(Vector3(0, 0.75, -0.08), Vector3(1.55, 1.5, 0.12), Color("7a5aa0")))
			k.of(TownKit.PAINT, func() -> void:
				for y in 3:
					k.box(Vector3(0, 0.06 + y * 0.5, 0.1), Vector3(1.55, 0.07, 0.36), Color("8a6ab4"))
				for y in 2:
					for b in 6:
						var h := 0.30 + 0.09 * ((b * 3 + y + i) % 3) * 0.6
						k.box(Vector3(-0.62 + b * 0.245, 0.10 + y * 0.5 + h * 0.5, 0.1), Vector3(0.2, h, 0.26), [Color("ff8fb0"), Color("5f92ff"), Color("ffd070"), Color("63d6c4"), Color("b184ff")][(b + y * 2 + i) % 5]))
			k.of(TownKit.GOLD, func() -> void: k.box(Vector3(0, 1.56, 0.0), Vector3(1.6, 0.08, 0.34), GOLD)))
	# The book.
	k.crystal(Vector3(0, 0.3, 0.1), 0.34, 1.1, Color("8a6cff"))
	k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0, 0.95, 0.1), [[0.2, 0.0], [0.5, 0.18], [0.44, 0.22]], GOLD, 10))
	Arcane.open_book(k, Vector3(0, 1.42, 0.12), Basis(Vector3.RIGHT, 0.55), 1.9, Color("3f55d8"), Color("fff6d8"))
	k.light(Vector3(0, 1.9, 0.2), Color("fff0b8"), 1.8)
	for i in 5:
		Arcane.rune(k, Vector3(-0.8 + i * 0.4, 2.35 + 0.22 * sin(i * 1.9), 0.0), Basis(Vector3.UP, (i - 2) * -0.15), 0.42, i + 1, [RUNE, Color("ffe07a"), Color("d8a0ff")][i % 3])


## The lectern's canopy, its hoop at y 0.
static func canopy(k: TownKit) -> void:
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, Vector3.ZERO, Arcane.FLOOR, 2.15, 0.11, GOLD, 28, 5)
		for i in 10:
			var a := TAU * i / 10.0
			var out := Vector3(sin(a), 0, cos(a))
			k.tube([out * 2.15, out * 1.75 + Vector3(0, 0.72, 0), out * 1.0 + Vector3(0, 1.32, 0), out * 0.16 + Vector3(0, 1.75, 0)], [0.06, 0.05, 0.05, 0.06], GOLD, 4)
			k.ball(out * 2.15 + Vector3(0, -0.2, 0), Vector3(0.16, 0.26, 0.16), GOLD, Color(0, 0, 0, 0), 5, 4)
		k.lathe(Vector3(0, 1.7, 0), [[0.32, 0.0], [0.16, 0.18], [0.08, 0.5]], GOLD, 8))
	k.of(TownKit.PAINT, func() -> void:
		var cols := [Color("4a72ee"), Color("7a5cf0")]
		for i in 10:
			var a := TAU * i / 10.0
			var b := TAU * (i + 1) / 10.0
			var p := Vector3(sin(a), 0, cos(a))
			var q := Vector3(sin(b), 0, cos(b))
			var col: Color = cols[i % 2]
			var line := [[2.15, 0.0], [1.75, 0.72], [1.0, 1.32], [0.16, 1.75]]
			for j in 3:
				k.quad(p * float(line[j + 1][0]) + Vector3(0, line[j + 1][1], 0), q * float(line[j + 1][0]) + Vector3(0, line[j + 1][1], 0), q * float(line[j][0]) + Vector3(0, line[j][1], 0), p * float(line[j][0]) + Vector3(0, line[j][1], 0), col.lightened(0.16 * (j + 1)), col.lightened(0.16 * j)))
	k.shard(Vector3(0, 2.75, 0), 0.24, 0.9, Color("8fc4ff"))
	k.light(Vector3(0, 2.75, 0), Color("a8c8ff"), 1.0)


## The celestial sage's shrine: a round of white columns behind, a floating star of gold in
## a hoop of light, crystals at its foot.
static func star_shrine(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[2.3, 0.0], [2.3, 0.16], [2.0, 0.16], [2.0, 0.32], [0.0, 0.32]], Color("d6cfee"), 20, Color("ffffff"), true)
		Arcane.band(k, Vector3(0, 0.335, 0), Arcane.FLOOR, 0.0, 1.8, Color("4f5fe0"), Color("2b2f8c"), 20))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.star(k, Vector3(0, 0.34, 0), Arcane.FLOOR, 1.6, 0.5, 8, GOLD, GOLD.darkened(0.2), 0.02)
		Arcane.ring(k, Vector3(0, 0.32, 0), Arcane.FLOOR, 2.02, 0.045, GOLD, 24, 4))
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		Arcane.column(k, Vector3(sin(a) * 1.72, 0.32, cos(a) * 1.72), 0.14, 2.9, Color("ffffff"), 8)
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(0, 0.32, 0), [[0.62, 0.0], [0.56, 0.12], [0.34, 0.24], [0.30, 0.7], [0.55, 0.86], [0.55, 0.94], [0.0, 0.94]], Color("d6cfee"), 12, Color("ffffff")))
	k.of(TownKit.MAGIC, func() -> void:
		Arcane.star(k, Vector3(0, 2.05, 0.06), Basis.IDENTITY, 0.72, 0.27, 5, Color("fff0a8"), Color("ffcf5c"), 0.14)
		Arcane.star(k, Vector3(0, 2.05, -0.06), Basis(Vector3.UP, PI), 0.72, 0.27, 5, Color("fff0a8"), Color("ffcf5c"), 0.14))
	k.of(TownKit.GOLD, func() -> void: Arcane.ring(k, Vector3(0, 2.05, 0), Basis.IDENTITY, 0.98, 0.05, GOLD, 24, 4))
	k.light(Vector3(0, 2.05, 0.1), Color("ffe7a0"), 2.2)
	for s: float in [-1.0, 1.0]:
		for i in 3:
			k.crystal(Vector3(s * (2.25 + 0.28 * i), -0.05, 0.9 - i * 0.55), 0.14 + 0.05 * (i % 2), 0.6 + 0.5 * ((i + 1) % 2), [Color("ffd98a"), Color("b184ff"), Color("8fc4ff")][i], Basis(Vector3.BACK, -s * 0.22))


## The training yard: three straw men, a target, a rack of arms and a stand of shields.
static func training(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		Arcane.band(k, Vector3(0, 0.026, 0), Arcane.FLOOR, 0.0, 3.5, Color("fff0d0"), Color("f0dcb4"), 28)
		k.lathe(Vector3.ZERO, [[3.72, 0.0], [3.72, 0.07], [3.5, 0.07], [3.5, 0.0]], Color("cfc6ea"), 28, Color("f2edff"), true))
	for i in 3:
		var x := -2.0 + i * 1.9
		k.on(Vector3(x, 0, -0.5 - 0.7 * (i % 2)), 0.15 * (1 - i), func() -> void: dummy(k, i))
	# An archery target on three legs.
	k.on(Vector3(3.1, 0, -2.3), -0.5, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.post(Vector3(s * 0.62, 0, 0.12), Vector3(s * 0.18, 2.3, -0.1), 0.06, 0.05, TownKit.TIMBER, 5)
			k.post(Vector3(0, 0, -0.9), Vector3(0, 2.1, -0.12), 0.06, 0.05, TownKit.TIMBER, 5)
			var tilt := Basis(Vector3.RIGHT, -0.10)
			k.lathe(Vector3(0, 1.35, 0.08), [[0.85, -0.2], [0.88, 0.0], [0.0, 0.02]], Color("e6c07a"), 18, Color("f5dca0"), true, tilt * Basis(Vector3.RIGHT, PI * 0.5))
			for r: Array in [[0.80, "fff6e6", 0.03], [0.62, "4a72ee", 0.04], [0.43, "ff6f8a", 0.05], [0.22, "ffd45c", 0.06]]:
				Arcane.band(k, Vector3(0, 1.35, 0.08) + tilt.z * (float(r[2]) + 0.01), tilt, 0.0, r[0], Color(r[1]), Color(r[1]), 18)
			for i in 2:
				k.post(Vector3(-0.1 + 0.3 * i, 1.42 - 0.2 * i, 0.14), Vector3(-0.02 + 0.34 * i, 1.56 - 0.16 * i, 0.9), 0.02, 0.02, Color("a0703c"), 4)))
	weapon_rack(k, Vector3(-0.4, 0, -3.1), Basis.IDENTITY, 3.0)


## A straw man on a post: a painted face, a bucket helmet, a shield or a sword.
static func dummy(k: TownKit, which: int) -> void:
	var straw := Color("f2cf82")
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[0.42, 0.0], [0.38, 0.12], [0.1, 0.2], [0.09, 0.8]], TownKit.TIMBER, 8)
		k.lathe(Vector3(0, 0.62, 0), [[0.26, 0.0], [0.42, 0.24], [0.40, 0.62], [0.18, 0.86]], straw.darkened(0.12), 10, straw.lightened(0.1))
		k.tube([Vector3(-0.92, 1.24, 0.06), Vector3(0, 1.32, 0), Vector3(0.92, 1.24, 0.06)], [0.13, 0.17, 0.13], straw, 7)
		k.ball(Vector3(0, 1.78, 0), Vector3(0.70, 0.66, 0.66), straw.lightened(0.12), straw, 10, 6)
		for s: float in [-1.0, 1.0]:
			k.ball(Vector3(s * 0.13, 1.80, 0.31), Vector3(0.07, 0.11, 0.05), Color("4a3448"), Color(0, 0, 0, 0), 5, 3)
			k.lathe(Vector3(s * 0.90, 1.24, 0.06), [[0.0, -0.02], [0.2, 0.0], [0.17, 0.12]], straw.darkened(0.15), 6, straw, true, Basis(Vector3.BACK, s * PI * 0.5))
		k.lathe(Vector3(0, 0.96, 0), [[0.435, 0.0], [0.435, 0.1]], [Color("d8486a"), Color("3f66e6"), Color("7a4fd0")][which], 10)
		Arcane.band(k, Vector3(0, 1.16, 0.41), Basis.IDENTITY.rotated(Vector3.RIGHT, -0.05), 0.0, 0.2, Color("ffffff"), Color("ff6f8a"), 12))
	k.of(TownKit.GOLD if which == 1 else TownKit.PAINT, func() -> void:
		var steel := GOLD if which == 1 else Color("c4cdf0")
		k.lathe(Vector3(0, 1.92, 0), [[0.42, 0.0], [0.38, 0.06], [0.32, 0.26], [0.0, 0.40]], steel, 10, steel.lightened(0.2)))
	if which != 1:
		k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(-0.80, 1.18, 0.24), [[0.40, 0.0], [0.34, 0.08], [0.0, 0.16]], Color("3f66e6") if which == 0 else Color("7a4fd0"), 12, Color("8fb0ff"), false, Basis(Vector3.RIGHT, PI * 0.5)))
		k.of(TownKit.GOLD, func() -> void:
			Arcane.ring(k, Vector3(-0.80, 1.18, 0.26), Basis.IDENTITY, 0.40, 0.04, GOLD, 12, 4)
			Arcane.star(k, Vector3(-0.80, 1.18, 0.40), Basis.IDENTITY, 0.18, 0.07, 5, GOLD, GOLD.darkened(0.2)))
	else:
		sword(k, Vector3(0.95, 1.05, 0.16), Basis(Vector3.BACK, -0.2) * Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, 0.0), -1.3)


## The rune stones: six leaning stones with a rune alight in each, round a pool of light.
static func rune_stones(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void: Arcane.band(k, Vector3(0, 0.026, 0), Arcane.FLOOR, 0.0, 2.9, Color("a99cf0"), Color("8084dc"), 24))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.band(k, Vector3(0, 0.032, 0), Arcane.FLOOR, 2.86, 2.98, GOLD, GOLD, 24)
		Arcane.star(k, Vector3(0, 0.034, 0), Arcane.FLOOR, 1.5, 0.5, 6, GOLD, GOLD.darkened(0.2), 0.02))
	for i in 6:
		var a := 0.52 + TAU * i / 6.0
		var h := 1.25 + 0.55 * ((i * 2) % 3) * 0.5
		var out := Vector3(sin(a), 0, cos(a))
		var turn := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.10) * Basis(Vector3.BACK, 0.10 * (i % 3 - 1))
		k.of(TownKit.PAINT, func() -> void:
			k.box(out * 2.35 + Vector3(0, h * 0.5 - 0.05, 0), Vector3(0.92, h, 0.46), Color("d9d2fa"), turn, 0.28, 0.72)
			k.lathe(out * 2.35 + Vector3(0, -0.02, 0), [[0.72, 0.0], [0.6, 0.14], [0.0, 0.2]], Color("b4acdf"), 7, Color("d9d2fa"), true))
		for s: float in [-1.0, 1.0]:
			Arcane.rune(k, out * 2.35 + Vector3(0, h * 0.54, 0) + turn * Vector3(0, 0, s * 0.235), turn * Basis(Vector3.UP, 0.0 if s > 0.0 else PI), 0.62, i, [RUNE, Color("d8a0ff"), Color("ffe07a")][i % 3])
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[0.55, 0.0], [0.5, 0.16], [0.26, 0.3], [0.24, 0.62], [0.5, 0.82], [0.5, 0.9], [0.0, 0.9]], Color("d6cfee"), 10, WALL))
	k.shard(Vector3(0, 1.75, 0), 0.34, 1.3, Color("8a6cff"))
	k.light(Vector3(0, 1.75, 0), Color("c0a8ff"), 2.0)


## Six books flying in a ring, pages open, a rune over each (it turns: life).
static func flying_books(k: TownKit) -> void:
	for i in 6:
		var a := TAU * i / 6.0
		var out := Vector3(sin(a), 0, cos(a))
		var y := 0.35 * sin(i * 2.1)
		Arcane.open_book(k, out * 1.9 + Vector3(0, y, 0), Basis(Vector3.UP, a + PI) * Basis(Vector3.RIGHT, 0.45) * Basis(Vector3.BACK, 0.18 * (i % 3 - 1)), 0.95, [Color("d8486a"), Color("3f66e6"), Color("e8a83a"), Color("2f9fa6"), Color("7a4fd0"), Color("d060b0")][i])
		Arcane.rune(k, out * 1.9 + Vector3(0, y + 0.52, 0), Basis(Vector3.UP, a), 0.34, i, [RUNE, Color("ffe07a"), Color("d8a0ff")][i % 3])


## A cauldron bubbling on a small blue fire.
static func cauldron(k: TownKit, foot: Vector3) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(foot + Vector3(0, 0.22, 0), [[0.0, 0.0], [0.42, 0.06], [0.62, 0.34], [0.52, 0.62], [0.60, 0.70]], Color("4a4478"), 12, Color("6a62a4"))
		for i in 3:
			var a := TAU * i / 3.0
			k.post(foot + Vector3(cos(a) * 0.42, 0, sin(a) * 0.42), foot + Vector3(cos(a) * 0.36, 0.34, sin(a) * 0.36), 0.05, 0.05, Color("4a4478"), 5))
	k.of(TownKit.MAGIC, func() -> void:
		k.lathe(foot + Vector3(0, 0.84, 0), [[0.54, 0.0], [0.0, 0.03]], Color("6fe8a8"), 12, Color("c8ffd8"))
		for i in 4:
			k.ball(foot + Vector3(0.22 * cos(i * 2.2), 0.92 + 0.22 * i, 0.22 * sin(i * 2.2)), Vector3.ONE * (0.2 - 0.03 * i), Color("a8ffc8"), Color("6fe8a8"), 6, 4)
		k.lathe(foot, [[0.3, 0.0], [0.24, 0.12], [0.0, 0.3]], Color("5f8cff"), 6, Color("c8f2ff")))
	k.light(foot + Vector3(0, 1.0, 0), Color("a0ffc8"), 1.0)


## A washing line of little robes and socks between two posts, `w` apart.
static func washing(k: TownKit, w: float) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.post(Vector3(s * w * 0.5, 0, 0), Vector3(s * w * 0.5, 2.3, 0), 0.07, 0.05, TownKit.TIMBER, 6)
		k.tube([Vector3(-w * 0.5, 2.2, 0), Vector3(0, 2.0, 0), Vector3(w * 0.5, 2.2, 0)], [0.015, 0.015, 0.015], TownKit.TIMBER_LOW, 3)
		var cols := [Color("7a8cff"), Color("fff6e6"), Color("b184ff"), Color("ff9ac8"), Color("6fd0e8")]
		k.sway = 1.2
		for i in 5:
			var x := (i - 2.0) * w * 0.18
			var y := 2.02 + 0.03 * absf(i - 2.0)
			var col: Color = cols[i]
			k.quad(Vector3(x - 0.2, y, 0.01), Vector3(x + 0.2, y, 0.01), Vector3(x + 0.34, y - 0.85, 0.05), Vector3(x - 0.34, y - 0.85, 0.05), col, col.darkened(0.12))
			for s: float in [-1.0, 1.0]:
				k.quad(Vector3(x + s * 0.18, y, 0.02), Vector3(x + s * 0.46, y - 0.26, 0.02), Vector3(x + s * 0.36, y - 0.42, 0.02), Vector3(x + s * 0.16, y - 0.26, 0.02), col.darkened(0.06))
		k.sway = 0.0)
