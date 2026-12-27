extends RefCounted
## What stands in and over the market street itself: the rainbow at its entry, the stall
## places, lantern posts, the strings of lanterns, the paper dragon and the lantern tree.

const M := preload("res://world/town/quarters/market_kit.gd")


# --- The entry --------------------------------------------------------------------------------

## A rainbow over the street's mouth, rising out of flowering clouds, the market's name
## hung in it on gold chains. Its front (+z) looks at the plaza; 12 m wide inside.
static func rainbow_gate(k: TownKit) -> void:
	var n := M.RAINBOW.size()
	var steps := 18
	k.of(TownKit.CRYSTAL, func() -> void:
		for i in n:
			# The red band outside, as in the sky.
			var col: Color = M.RAINBOW[n - 1 - i].lightened(0.2)
			var pts := []
			var rad := []
			for j in steps + 1:
				var a := PI * j / steps
				pts.append(Vector3(cos(a) * (6.15 + i * 0.27), sin(a) * (6.35 + i * 0.27), 0))
				rad.append(0.15)
			k.tube(pts, rad, col, 5))
	k.of(TownKit.GOLD, func() -> void:
		for e: Vector2 in [Vector2(5.95, 6.15), Vector2(8.0, 8.2)]:
			var pts := []
			var rad := []
			for j in steps + 1:
				var a := PI * j / steps
				pts.append(Vector3(cos(a) * e.x, sin(a) * e.y, 0))
				rad.append(0.1)
			k.tube(pts, rad, TownKit.TRIM_GOLD, 5)
		# A star at the crown.
		_star(k, Vector3(0, 8.75, 0), 1.0, 0.36, TownKit.TRIM_GOLD)
		for s: float in [-1.0, 1.0]:
			_star(k, Vector3(s * 5.75, 6.6, 0), 0.5, 0.2, TownKit.TRIM_GOLD)
			k.post(Vector3(s * 2.2, 6.6, 0.1), Vector3(s * 2.2, 6.1, 0.1), 0.05, 0.05, TownKit.TRIM_GOLD, 4))
	k.light(Vector3(0, 8.75, 0.3), TownKit.WARM_LIGHT, 1.6)
	# The name board.
	M.board(k, Vector3(0, 5.75, 0.1), 5.4, 1.0, Color("5a2f78"), TownKit.TRIM_GOLD, 0.26)
	for s: float in [-1.0, 1.0]:
		k.of(TownKit.GOLD, func() -> void: k.post(Vector3(s * 2.7, 5.8, 0.1), Vector3(s * 3.6, 5.8, 0.1), 0.04, 0.04, TownKit.TRIM_GOLD, 4))
	# Clouds at its feet, and flowers in them.
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			for i in 6:
				var c := Vector3(s * (7.05 + [-0.75, 0.85, 0.1, -0.2, 0.6, 0.1][i]), [0.45, 0.5, 0.45, 1.2, 1.05, 0.45][i], [0.1, 0.0, 0.7, 0.0, 0.1, -0.7][i])
				k.ball(c, Vector3.ONE * [1.25, 1.35, 1.4, 1.45, 1.1, 1.4][i], Color("ffffff"), Color("ffd3e6"), 8, 5))
	for s: float in [-1.0, 1.0]:
		for i in 3:
			M.bush(k, Vector3(s * (7.0 + (i - 1) * 0.95), 0.25, 1.15 if i == 1 else 0.75), Vector3(1.0, 0.75, 0.9), [M.PETALS[i], M.PETALS[(i + 2) % 5]], 6, i * 1.7 + s)


## A five-pointed star facing both ways along z.
static func _star(k: TownKit, c: Vector3, r: float, deep: float, col: Color) -> void:
	for face: float in [1.0, -1.0]:
		for i in 5:
			var a := PI * 0.5 + TAU * i / 5.0
			var tip := c + Vector3(cos(a), sin(a), 0) * r
			var mid := c + Vector3(0, 0, face * deep)
			for s: float in [-1.0, 1.0]:
				var b := a + s * PI / 5.0
				k.tri(mid, tip, c + Vector3(cos(b), sin(b), 0) * r * 0.45, col.lightened(0.25), col, col.darkened(0.1))


# --- The stall places ---------------------------------------------------------------------------

## A round carpet flush with the ground, white: each place gives it its colour.
static func carpet(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		var c := Vector3.ZERO
		_band(k, c, 1.27, 1.06, 0.034, 0.038, Color(0.86, 0.86, 0.86), Color(0.96, 0.96, 0.96))
		_band(k, c, 0.99, 0.0, 0.040, 0.042, Color(1, 1, 1), Color(0.8, 0.8, 0.8)))


## What is the same on every carpet: the ivory hem, gold lines and the flower in the middle.
static func carpet_trim(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		var c := Vector3.ZERO
		_band(k, c, 1.38, 1.26, 0.02, 0.036, Color("e9d3ae"), Color("fff6e2"))
		_band(k, c, 1.07, 0.98, 0.041, 0.041, Color("ffdc80"), Color("ffdc80"))
		for ring in 2:
			for i in 8:
				var a := TAU * (i + 0.5 * ring) / 8.0
				var out := Vector3(sin(a), 0, cos(a))
				var side := Vector3(cos(a), 0, -sin(a))
				var y := Vector3(0, 0.046 + 0.004 * (1 - ring), 0)
				var long: float = [0.52, 0.82][ring]
				k.quad(y + out * long, y + out * long * 0.55 + side * 0.15, y, y + out * long * 0.55 - side * 0.15, Color("fffaf0") if ring else Color("ffe08a"), Color("ffe9b8") if ring else Color("ffb84a"))
		for i in 16:
			var a := TAU * (i + 0.5) / 16.0
			var p := Vector3(sin(a) * 1.16, 0.044, cos(a) * 1.16)
			k.quad(p + Vector3(0.05, 0, 0.05), p + Vector3(0.05, 0, -0.05), p + Vector3(-0.05, 0, -0.05), p + Vector3(-0.05, 0, 0.05), Color("fff6e2")))


static func _band(k: TownKit, c: Vector3, r0: float, r1: float, y0: float, y1: float, a: Color, b: Color) -> void:
	var sides := 24
	var base := k.v.size()
	for i in sides + 1:
		var t := TAU * i / sides
		var out := Vector3(sin(t), 0, cos(t))
		k._p(c + out * r0 + Vector3(0, y0, 0), Vector3.UP, a)
		k._p(c + out * r1 + Vector3(0, y1, 0), Vector3.UP, b)
	for i in sides:
		k._face(base + i * 2, base + i * 2 + 1, base + i * 2 + 3, base + i * 2 + 2)


# --- Lantern posts --------------------------------------------------------------------------------

## Where the lanterns hang on a lantern post, by its foot: [place, size].
const POST_HOOKS := [[Vector3(0, 3.72, 1.32), 0.95], [Vector3(0.95, 3.2, -0.05), 0.68], [Vector3(-0.95, 3.2, -0.05), 0.68]]


## A curled post out of a tub of flowers, its long arm toward +z.
static func lantern_post(k: TownKit) -> void:
	k.of(TownKit.STONE, func() -> void: k.lathe(Vector3.ZERO, [[0.5, 0.0], [0.56, 0.4], [0.64, 0.42], [0.64, 0.56], [0.45, 0.52]], TownKit.MARBLE_LOW, 12, TownKit.MARBLE))
	M.bush(k, Vector3(0, 0.68, 0), Vector3(1.3, 0.66, 1.3), [M.PETALS[0], M.PETALS[2], M.PETALS[1], M.PETALS[4]], 12, 0.0, M.LEAF, M.LEAF_LOW, 9, 5)
	k.of(TownKit.PAINT, func() -> void:
		var pts := [Vector3(0, 0.4, 0), Vector3(0, 1.9, 0), Vector3(0, 3.5, 0)]
		var rad := [0.11, 0.08, 0.075]
		# The crook: over, down and rolled up at its end.
		for i in 9:
			var a := PI - i * 0.42
			pts.append(Vector3(0, 4.05 + sin(a) * 0.62, 0.68 + cos(a) * 0.68))
			rad.append(0.07 - i * 0.004)
		k.tube(pts, rad, M.IRON, 7, M.IRON_LIGHT)
		for s: float in [-1.0, 1.0]:
			var arm := []
			var thick := []
			for i in 7:
				var a := -1.5 + i * 0.52
				arm.append(Vector3(s * (0.48 + sin(a) * 0.48), 3.35 - cos(a) * 0.3 + 0.1, 0))
				thick.append(0.05 - i * 0.004)
			k.tube(arm, thick, M.IRON, 5, M.IRON_LIGHT))
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [0.85, 2.2, 3.05]:
			k.lathe(Vector3(0, y, 0), [[0.09, -0.1], [0.17, 0.0], [0.09, 0.1]], TownKit.TRIM_GOLD, 8)
		k.ball(Vector3(0, 4.8, 0.62), Vector3(0.22, 0.34, 0.22), TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 7, 5))


# --- Overhead ---------------------------------------------------------------------------------------

## A long paper dragon swimming along -x over the street: hoops of paper in the rainbow's
## order, fins, whiskers and lit eyes. About 15 m long, its middle at the origin.
static func dragon(k: TownKit) -> void:
	var n := 26
	var sides := 7
	k.sway = 1.4
	var spot := func(t: float) -> Vector3: return Vector3(lerpf(-6.2, 8.2, t), sin(t * TAU * 1.35 + 0.5) * 0.75, sin(t * TAU * 1.1) * 1.9)
	var girth := func(t: float) -> float: return 0.62 * pow(sin(clampf(0.16 + t * 0.84, 0.0, 1.0) * PI), 0.55) * (1.0 - 0.45 * t)
	k.of(TownKit.WINDOW, func() -> void:
		var base := k.v.size()
		for i in n + 1:
			var t := float(i) / n
			var p: Vector3 = spot.call(t)
			var ahead := ((spot.call(minf(t + 0.02, 1.0)) as Vector3) - (spot.call(maxf(t - 0.02, 0.0)) as Vector3)).normalized()
			var side := ahead.cross(Vector3.UP).normalized()
			var up := side.cross(ahead)
			var r: float = float(girth.call(t)) * (1.0 if i % 2 else 0.86) + 0.02
			var col := M.rainbow(t)
			for j in sides + 1:
				var a := TAU * j / sides
				var out := up * cos(a) + side * sin(a)
				k._p(p + out * r, out, col.lightened(0.18).lerp(Color("fff3d0"), clampf(-cos(a), 0.0, 1.0) * 0.8) if i % 2 else col.darkened(0.08))
		for i in n:
			for j in sides:
				var q := base + i * (sides + 1) + j
				k._face(q, q + 1, q + sides + 2, q + sides + 1))
	k.of(TownKit.GOLD, func() -> void:
		for i in 12:
			var t := 0.06 + i * 0.075
			var p: Vector3 = spot.call(t)
			var r: float = girth.call(t)
			k.tri(p + Vector3(-0.28, r * 0.85, 0), p + Vector3(0.3, r + 0.5, 0), p + Vector3(0.32, r * 0.85, 0), Color("ffb43c"), Color("ffe27a"), Color("ffb43c")))
	# The tail's fan.
	var end: Vector3 = spot.call(1.0)
	k.of(TownKit.PAINT, func() -> void:
		for i in 5:
			var a := (i - 2) * 0.42
			k.tri(end, end + Vector3(cos(a) * 1.5, sin(a) * 1.5 + 0.2, 0.2 * (i % 2)), end + Vector3(cos(a + 0.3) * 0.9, sin(a + 0.3) * 0.9, 0), M.RAINBOW[6], M.RAINBOW[i].lightened(0.3), M.RAINBOW[5])
		# Little fins like paper fans where legs would be.
		for t: float in [0.2, 0.55]:
			var p: Vector3 = spot.call(t)
			for s: float in [-1.0, 1.0]:
				for i in 3:
					k.tri(p + Vector3(0, -0.1, s * 0.4), p + Vector3(0.2 + i * 0.35, -0.5 - 0.1 * i, s * (1.15 - i * 0.15)), p + Vector3(0.55 + i * 0.3, -0.35, s * (0.95 - i * 0.2)), Color("ffcb3d"), Color("ff7a6a"), Color("ffcb3d")))
	# The head, looking at whoever comes in from the plaza.
	var h: Vector3 = spot.call(0.0)
	k.on(h + Vector3(-0.45, 0.12, 0), 0.0, func() -> void:
		k.of(TownKit.WINDOW, func() -> void:
			k.ball(Vector3.ZERO, Vector3(1.5, 1.2, 1.3), Color("ff7a70"), Color("ff4f5c"), 10, 6)
			k.ball(Vector3(-0.72, -0.16, 0), Vector3(1.0, 0.66, 1.0), Color("ffd98a"), Color("ffb04a"), 9, 5)
			for s: float in [-1.0, 1.0]:
				k.ball(Vector3(-0.5, 0.36, s * 0.4), Vector3(0.46, 0.5, 0.36), Color("ffffff"), Color("ffffff"), 7, 5))
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.ball(Vector3(-0.7, 0.36, s * 0.44), Vector3(0.18, 0.3, 0.2), Color("2c2440"), Color("2c2440"), 6, 4)
				k.ball(Vector3(-1.2, 0.02, s * 0.2), Vector3(0.12, 0.12, 0.12), Color("a8433c"), Color("a8433c"), 5, 3)
				k.tube([Vector3(-1.05, -0.12, s * 0.42), Vector3(-1.5, 0.1, s * 1.0), Vector3(-1.3, 0.5, s * 1.5), Vector3(-0.9, 0.4, s * 1.8)], [0.05, 0.04, 0.03, 0.015], Color("ffd24a"), 4)
				for i in 3:
					k.tri(Vector3(0.1, 0.1 - i * 0.2, s * 0.6), Vector3(0.75, 0.42 - i * 0.42, s * (1.15 - i * 0.12)), Vector3(0.35, -0.12 - i * 0.2, s * 0.55), Color("ffcb3d"), Color("fff0a8"), Color("ff9a3c")))
		k.of(TownKit.GOLD, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.tube([Vector3(0.05, 0.5, s * 0.3), Vector3(0.3, 0.95, s * 0.45), Vector3(0.25, 1.35, s * 0.7), Vector3(0.55, 1.65, s * 0.75)], [0.1, 0.08, 0.06, 0.02], TownKit.TRIM_GOLD, 5)))
	k.light(h + Vector3(-0.8, 0.2, 0), Color("ffb45a"), 1.6)
	k.sway = 0.0


# --- The lantern tree --------------------------------------------------------------------------------

## The round square's fountain and the old tree's trunk in its middle.
static func tree_foot(k: TownKit) -> void:
	k.of(TownKit.STONE, func() -> void:
		k.lathe(Vector3.ZERO, [[2.95, 0.0], [2.9, 0.42], [3.05, 0.46], [3.05, 0.62], [2.6, 0.62], [2.55, 0.3]], TownKit.MARBLE_LOW, 18, TownKit.MARBLE))
	k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3.ZERO, [[3.06, 0.48], [3.1, 0.54], [3.06, 0.6]], TownKit.TRIM_GOLD, 18))
	k.of(TownKit.CRYSTAL, func() -> void: k.lathe(Vector3.ZERO, [[2.58, 0.42], [1.4, 0.45], [0.0, 0.46]], Color("52c8ee"), 18, Color("b8f4ff")))
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[1.55, 0.4], [1.35, 0.62], [0.9, 0.78], [0.0, 0.85]], Color("7cc95f"), 11, Color("a8e57a")))
	var bark := Color("e0b48e")
	k.of(TownKit.PAINT, func() -> void:
		# Three stems wound round each other, their roots over the islet, their arms wide.
		for i in 3:
			var a := TAU * i / 3.0 + 0.4
			var pts := []
			var rad := []
			for j in 9:
				var t := j / 8.0
				var turn := a + t * 3.4
				var out := 1.35 * pow(1.0 - minf(t * 2.6, 1.0), 2.0) + 0.34 + 2.9 * pow(maxf(0.0, t - 0.55) / 0.45, 1.5)
				pts.append(Vector3(cos(turn) * out, 0.45 + t * 7.4, sin(turn) * out))
				rad.append(lerpf(0.42, 0.17, pow(t, 0.7)))
			k.tube(pts, rad, bark.darkened(0.12), 7, bark.lightened(0.15))
		for i in 4:
			var a := TAU * i / 4.0
			k.tube([Vector3(cos(a) * 0.3, 4.2, sin(a) * 0.3), Vector3(cos(a) * 1.8, 5.6, sin(a) * 1.8), Vector3(cos(a) * 3.4, 6.2, sin(a) * 3.4)], [0.24, 0.17, 0.1], bark, 5))
	# Six arcs of water into the basin.
	k.of(TownKit.CRYSTAL, func() -> void:
		for i in 6:
			var a := TAU * (i + 0.5) / 6.0
			var out := Vector3(cos(a), 0, sin(a))
			var pts := []
			var rad := []
			for j in 9:
				var u := j / 8.0
				pts.append(out * lerpf(1.15, 2.3, u) + Vector3(0, 0.62 - 0.2 * u + 4.0 * u * (1.0 - u) * 0.95, 0))
				rad.append(0.035 + 0.035 * u)
			k.tube(pts, rad, Color("a8ecff"), 3, Color("eafcff")))
	# Lanterns afloat in the basin.
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		var p := Vector3(cos(a) * 2.05, 0.46, sin(a) * 2.05)
		k.of(TownKit.PAINT, func() -> void: M.disc(k, p, Basis(Vector3.RIGHT, -PI * 0.5), 0.36, Color("8fd66a"), Color("5cb862"), 7))
		k.of(TownKit.WINDOW, func() -> void: k.lathe(p, [[0.14, 0.0], [0.24, 0.14], [0.2, 0.32], [0.0, 0.42]], M.RAINBOW[i].lightened(0.1), 6, M.RAINBOW[i].lightened(0.45)))


## The tree's crown: clouds of blossom from rose through gold to blue, lanterns under every
## branch in the rainbow's order.
static func tree_crown(k: TownKit) -> void:
	var tones: Array[Color] = [Color("ff8fae"), Color("ffb08a"), Color("ffd97a"), Color("b8ec8a"), Color("86e0d8"), Color("9cc0ff"), Color("cfa4ff")]
	var n := tones.size()
	for i in n:
		var a := TAU * i / n + PI
		var c := Vector3(cos(a) * 3.7, 8.3 + 0.5 * sin(i * 2.6), sin(a) * 3.7)
		k.foliage(c, Vector3(4.4, 3.7, 4.4), tones[i].lightened(0.45), tones[i].lightened(0.12), 2.4, i * 1.1, 11, 7)
	for i in 4:
		var a := TAU * i / 4.0 + 0.5
		var tone: Color = tones[(i * 2 + 1) % n].lerp(Color("fff0f4"), 0.35)
		k.foliage(Vector3(cos(a) * 1.9, 11.0, sin(a) * 1.9), Vector3(4.2, 3.6, 4.2), tone.lightened(0.4), tone.lightened(0.1), 2.4, i * 1.7, 10, 6)
	k.foliage(Vector3(0, 13.1, 0), Vector3(3.6, 3.2, 3.6), Color("fffaf0"), Color("ffd0e4"), 2.4, 0.7, 10, 6)
	k.of(TownKit.GOLD, func() -> void: _star(k, Vector3(0, 15.2, 0), 0.95, 0.35, TownKit.TRIM_GOLD))
	k.light(Vector3(0, 15.2, 0), TownKit.WARM_LIGHT, 2.4)


## A bed of flowers round a blossoming tree, in the corner between the last shop and the
## promenade; a bench before it (+z).
static func corner(k: TownKit) -> void:
	k.of(TownKit.STONE, func() -> void: k.lathe(Vector3.ZERO, [[2.5, 0.0], [2.5, 0.42], [2.3, 0.5], [2.2, 0.36]], TownKit.MARBLE_LOW, 16, TownKit.MARBLE))
	for i in 7:
		var a := TAU * i / 7.0
		M.bush(k, Vector3(cos(a) * 1.5, 0.55, sin(a) * 1.5), Vector3(1.75, 0.95, 1.75), [M.RAINBOW[i].lightened(0.15), M.RAINBOW[i].lightened(0.5)], 10, i * 1.3, M.LEAF, M.LEAF_LOW, 8, 5)
	M.sapling(k, Vector3(0, 0.4, 0), 5.2, Color("ff9cc4"), Color("fff0f6"), 4)
	k.bench(Vector3(0, 0, 3.1), Basis.IDENTITY, 2.4, M.WOOD)
