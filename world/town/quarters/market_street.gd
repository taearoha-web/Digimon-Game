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
			var col: Color = M.RAINBOW[n - 1 - i]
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
			k.post(Vector3(s * 2.5, 6.0, 0.1), Vector3(s * 2.5, 5.55, 0.1), 0.05, 0.05, TownKit.TRIM_GOLD, 4))
	k.light(Vector3(0, 8.75, 0.3), TownKit.WARM_LIGHT, 1.6)
	# The name board.
	M.board(k, Vector3(0, 5.35, 0.1), 5.9, 1.05, Color("5a2f78"), TownKit.TRIM_GOLD, 0.26)
	for s: float in [-1.0, 1.0]:
		M.paper(k, Vector3(s * 3.4, 5.75, 0.1), 0.95, M.RAINBOW[0] if s < 0.0 else M.RAINBOW[4], 0, true)
		k.of(TownKit.GOLD, func() -> void: k.post(Vector3(s * 2.9, 5.8, 0.1), Vector3(s * 3.5, 5.8, 0.1), 0.04, 0.04, TownKit.TRIM_GOLD, 4))
	# Clouds at its feet, and flowers in them.
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			for i in 7:
				var c := Vector3(s * (7.05 + [0.0, -0.75, 0.85, 0.1, -0.2, 0.7, 0.1][i]), [0.55, 0.45, 0.5, 0.45, 1.25, 1.1, 0.35][i], [0.0, 0.1, 0.0, 0.85, 0.0, 0.1, -0.85][i])
				k.ball(c, Vector3.ONE * [1.7, 1.15, 1.25, 1.1, 1.2, 0.9, 1.0][i], Color("ffffff"), Color("ffd3e6"), 9, 6))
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

## A round carpet flush with the ground, its border, field and star in `col`'s shades.
static func carpet(k: TownKit, c: Vector3, col: Color, turn := 0.0) -> void:
	k.of(TownKit.PAINT, func() -> void:
		_band(k, c, 1.38, 1.26, 0.02, 0.035, Color("fff3dc"), Color("fff3dc"))
		_band(k, c, 1.26, 1.08, 0.035, 0.04, col.darkened(0.12), col.darkened(0.04))
		_band(k, c, 1.08, 1.02, 0.04, 0.04, Color("ffd978"), Color("ffd978"))
		_band(k, c, 1.02, 0.0, 0.04, 0.042, col.lightened(0.42), col.lightened(0.1))
		# An eight-petalled flower in its middle, scallops round it.
		for i in 8:
			var a := turn + TAU * i / 8.0
			var out := Vector3(sin(a), 0, cos(a))
			var side := Vector3(cos(a), 0, -sin(a))
			var y := Vector3(0, 0.046, 0)
			k.quad(c + y + out * 0.78, c + y + out * 0.45 + side * 0.17, c + y, c + y + out * 0.45 - side * 0.17, Color("fffaf0"), col.lightened(0.55)))


static func _band(k: TownKit, c: Vector3, r0: float, r1: float, y0: float, y1: float, a: Color, b: Color) -> void:
	var sides := 16
	var base := k.v.size()
	for i in sides + 1:
		var t := TAU * i / sides
		var out := Vector3(sin(t), 0, cos(t))
		k._p(c + out * r0 + Vector3(0, y0, 0), Vector3.UP, a)
		k._p(c + out * r1 + Vector3(0, y1, 0), Vector3.UP, b)
	for i in sides:
		k._face(base + i * 2, base + i * 2 + 1, base + i * 2 + 3, base + i * 2 + 2)


# --- Lantern posts --------------------------------------------------------------------------------

## A curled post out of a tub of flowers, three paper lanterns on its arms; `way` (-1, 1)
## is the side the street is on (z).
static func lantern_post(k: TownKit, foot: Vector3, way: float, cols: Array) -> void:
	k.of(TownKit.STONE, func() -> void: k.lathe(foot, [[0.5, 0.0], [0.56, 0.4], [0.62, 0.42], [0.62, 0.55], [0.45, 0.52]], TownKit.MARBLE_LOW, 9, TownKit.MARBLE))
	M.bush(k, foot + Vector3(0, 0.68, 0), Vector3(1.25, 0.62, 1.25), [M.PETALS[0], M.PETALS[2], M.PETALS[1]], 9, foot.x)
	k.of(TownKit.PAINT, func() -> void:
		k.tube([foot + Vector3(0, 0.4, 0), foot + Vector3(0, 2.4, 0), foot + Vector3(0, 3.7, 0), foot + Vector3(0, 4.35, way * 0.3), foot + Vector3(0, 4.45, way * 0.85), foot + Vector3(0, 4.15, way * 1.1)], [0.1, 0.08, 0.07, 0.06, 0.05, 0.03], M.IRON, 6, Color("6a62a0"))
		for s: float in [-1.0, 1.0]:
			k.tube([foot + Vector3(0, 3.2, 0), foot + Vector3(s * 0.45, 3.5, 0), foot + Vector3(s * 0.8, 3.45, 0)], [0.05, 0.045, 0.03], M.IRON, 4))
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [1.4, 3.15]:
			k.lathe(foot + Vector3(0, y, 0), [[0.08, -0.08], [0.15, 0.0], [0.08, 0.08]], TownKit.TRIM_GOLD, 6))
	M.paper(k, foot + Vector3(0, 4.17, way * 1.08), 1.0, cols[0], 0, true, 0.08)
	M.paper(k, foot + Vector3(0.78, 3.47, 0), 0.75, cols[1], 1, false, 0.06, 6)
	M.paper(k, foot + Vector3(-0.78, 3.47, 0), 0.75, cols[2], 1, false, 0.06, 6)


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
	var bark := Color("b08468")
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
				rad.append(lerpf(0.52, 0.2, t))
			k.tube(pts, rad, bark.darkened(0.12), 7, bark.lightened(0.15))
		for i in 4:
			var a := TAU * i / 4.0
			k.tube([Vector3(cos(a) * 0.3, 4.2, sin(a) * 0.3), Vector3(cos(a) * 1.8, 5.6, sin(a) * 1.8), Vector3(cos(a) * 3.4, 6.2, sin(a) * 3.4)], [0.24, 0.17, 0.1], bark, 5))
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
		k.foliage(c, Vector3(4.4, 3.7, 4.4), tones[i].lightened(0.22), tones[i].darkened(0.1), 1.7, i * 1.1, 10, 7)
	for i in 4:
		var a := TAU * i / 4.0 + 0.5
		var tone: Color = tones[(i * 2 + 1) % n].lerp(Color("fff0f4"), 0.35)
		k.foliage(Vector3(cos(a) * 1.9, 11.0, sin(a) * 1.9), Vector3(4.2, 3.6, 4.2), tone.lightened(0.2), tone.darkened(0.08), 1.7, i * 1.7, 9, 6)
	k.foliage(Vector3(0, 13.1, 0), Vector3(3.6, 3.2, 3.6), Color("fffaf0"), Color("ffd0e4"), 1.7, 0.7, 9, 6)
	k.of(TownKit.GOLD, func() -> void: _star(k, Vector3(0, 15.2, 0), 0.95, 0.35, TownKit.TRIM_GOLD))
	k.light(Vector3(0, 15.2, 0), TownKit.WARM_LIGHT, 2.4)
	for i in 14:
		var a := TAU * i / 14.0 + PI
		var r := 4.4 if i % 2 else 2.9
		var long := 0.5 + 0.9 * absf(sin(i * 1.7))
		M.paper(k, Vector3(cos(a) * r, 6.9, sin(a) * r), 1.25 if i % 2 else 1.0, M.rainbow(fposmod(i / 14.0, 1.0)), i % 3, i % 2 == 0, long, 7)


## Hedge, flowers and a bench in the corner between the last shop and the promenade.
static func corner(k: TownKit) -> void:
	k.of(TownKit.STONE, func() -> void: k.lathe(Vector3.ZERO, [[2.5, 0.0], [2.5, 0.42], [2.3, 0.5], [2.2, 0.36]], TownKit.MARBLE_LOW, 14, TownKit.MARBLE))
	for i in 6:
		var a := TAU * i / 6.0
		M.bush(k, Vector3(cos(a) * 1.4, 0.55, sin(a) * 1.4), Vector3(1.8, 0.95, 1.8), [M.RAINBOW[i], M.RAINBOW[i].lightened(0.5)], 8, i * 1.3)
	M.sapling(k, Vector3(0, 0.4, 0), 5.2, Color("ff8ab8"), Color("ffe0ec"), 4)
