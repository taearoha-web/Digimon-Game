extends RefCounted
## What stands before the star temple and along its street (temple.gd places it): the moon
## gate, the star pools, the great compass, the scholar's telescope and chart, the orrery.
## Every function draws into the TownKit `k`, the front facing +z.

const Arcane := preload("res://world/town/quarters/arcane_shapes.gd")
const Temple := preload("res://world/town/quarters/temple_halls.gd")
const GOLD := Color("ffcf5c")
const MARBLE := Color("f3eefa")
const NIGHT := Color("5a5cc0")


## The moon gate over the way: a white ring one walks through, a gold crescent riding on it,
## the name board hung in it (its face at z 0.35, middle at y 5.0).
static func moon_gate(k: TownKit) -> void:
	var hub := Vector3(0, 2.5, 0)
	k.of(TownKit.PAINT, func() -> void:
		Arcane.ring(k, hub, Basis.IDENTITY, 4.5, 0.42, MARBLE, 34, 8, -PI * 0.20, PI * 1.20))
	k.of(TownKit.GOLD, func() -> void:
		for z: float in [-0.36, 0.36]:
			Arcane.ring(k, hub + Vector3(0, 0, z), Basis.IDENTITY, 4.28, 0.07, GOLD, 34, 4, -PI * 0.19, PI * 1.19)
		Arcane.ring(k, hub + Vector3(0, 0.45, 0), Basis.IDENTITY, 5.05, 0.34, GOLD, 34, 6, -PI * 0.06, PI * 1.06, 0.96)
		for f in 2:
			Arcane.star(k, hub + Vector3(0, 6.35, 0), Basis(Vector3.UP, PI * f), 0.85, 0.3, 8, GOLD, GOLD.darkened(0.22), 0.16)
		for i in 8:
			var a := PI * (i + 0.5) / 8.0
			Arcane.star(k, hub + Vector3(cos(a) * 4.5, sin(a) * 4.5, 0.42), Basis.IDENTITY, 0.3, 0.11, 4, GOLD, GOLD.darkened(0.2), 0.05)
		for s: float in [-1.0, 1.0]:
			k.post(Vector3(s * 1.55, 5.45, 0.2), Vector3(s * 1.55, 6.6, 0.1), 0.035, 0.035, GOLD, 4))
	for s: float in [-1.0, 1.0]:
		Temple.slab(k, Vector3(s * 4.2, 0.45, 0), Vector3(1.7, 0.9, 1.7), Color("dcd5ee"))
		Temple.slab(k, Vector3(s * 4.2, 0.96, 0), Vector3(1.95, 0.14, 1.95))
		k.of(TownKit.GOLD, func() -> void: Arcane.star(k, Vector3(s * 4.2, 0.48, 0.86), Basis.IDENTITY, 0.34, 0.13, 8, GOLD, GOLD.darkened(0.2), 0.05))
		# Crystals growing at its feet.
		for i in 4:
			k.crystal(Vector3(s * (5.3 + 0.32 * i), -0.05, 0.25 * (i % 2)), 0.17 + 0.05 * ((i + 1) % 2), 1.3 - 0.28 * i, Temple.LIGHTS[i % 4], Basis(Vector3.BACK, -s * (0.12 + 0.1 * i)))
		k.lantern(Vector3(s * 2.75, 5.85, 0), Color("cfe0ff"), 1.1)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 5.0, 0.18), Vector3(4.1, 0.95, 0.14), NIGHT, Basis.IDENTITY, 0.25)
		for s: float in [-1.0, 1.0]:
			k.lathe(Vector3(s * 2.05, 5.0, 0.11), [[0.475, 0.0], [0.475, 0.14], [0.0, 0.14]], NIGHT.darkened(0.15), 12, NIGHT, true, Basis(Vector3.RIGHT, PI * 0.5)))
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [-0.475, 0.475]:
			k.box(Vector3(0, 5.0 + y, 0.2), Vector3(4.1, 0.08, 0.18), GOLD)
		for s: float in [-1.0, 1.0]:
			Arcane.ring(k, Vector3(s * 2.05, 5.0, 0.25), Basis.IDENTITY, 0.475, 0.055, GOLD, 12, 4, -PI * 0.5 if s > 0.0 else PI * 0.5, PI * 0.5 if s > 0.0 else PI * 1.5)
			Arcane.star(k, Vector3(s * 2.08, 5.0, 0.28), Basis.IDENTITY, 0.28, 0.1, 4, GOLD, GOLD.darkened(0.2), 0.05))


## A long pool that holds the night sky, `w` by `d`: stars and a constellation in dark
## water, lilies in flower and candles afloat. Its rim is 0.4 high.
static func star_pool(k: TownKit, w: float, d: float, turn: int) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(s * (w * 0.5 - 0.17), 0.2, 0), Vector3(0.34, 0.4, d), Color("ded7ee"), Basis.IDENTITY, 0.16)
			k.box(Vector3(0, 0.2, s * (d * 0.5 - 0.17)), Vector3(w, 0.4, 0.34), Color("ded7ee"), Basis.IDENTITY, 0.16)
			for z: float in [-1.0, 1.0]:
				k.box(Vector3(s * (w * 0.5 - 0.17), 0.28, z * (d * 0.5 - 0.17)), Vector3(0.62, 0.56, 0.62), MARBLE, Basis.IDENTITY, 0.16)
		# The water, dark in the middle and bright along its edges.
		var hw := w * 0.5 - 0.34
		var hd := d * 0.5 - 0.34
		var xs := [-1.0, -0.55, 0.55, 1.0]
		var zs := [-1.0, -0.88, 0.0, 0.88, 1.0]
		for i in 4:
			for j in 3:
				var tone := func(x: int, z: int) -> Color:
					return Color("9ae8ff") if x == 0 or x == 3 or z == 0 or z == 4 else (Color("5a78d8") if z != 2 else Color("6a5cc8"))
				k.ix.append_array(PackedInt32Array([k.v.size(), k.v.size() + 1, k.v.size() + 2, k.v.size(), k.v.size() + 2, k.v.size() + 3]))
				for c: Vector2i in [Vector2i(j, i), Vector2i(j + 1, i), Vector2i(j + 1, i + 1), Vector2i(j, i + 1)]:
					k._p(Vector3(float(xs[c.x]) * hw, 0.16, float(zs[c.y]) * hd), Vector3.UP, tone.call(c.x, c.y)))
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(s * (w * 0.5 - 0.17), 0.41, 0), Vector3(0.1, 0.03, d), GOLD)
			for z: float in [-1.0, 1.0]:
				k.ball(Vector3(s * (w * 0.5 - 0.17), 0.72, z * (d * 0.5 - 0.17)), Vector3.ONE * 0.4, GOLD, Color(0, 0, 0, 0), 8, 5))
	# A constellation under the surface, and loose stars.
	var line: Array[Vector2] = []
	for i in 8:
		line.append(Vector2(sin(i * 2.1 + turn) * w * 0.24, (i / 7.0 - 0.5) * d * 0.82))
	k.of(TownKit.MAGIC, func() -> void:
		for i in 7:
			Arcane.stroke(k, Vector3(0, 0.175, 0), Basis(Vector3.RIGHT, Vector3.BACK, Vector3.UP), line[i], line[i + 1], 0.045, Color("a8c0ff"))
		for i in 8:
			Arcane.star(k, Vector3(line[i].x, 0.18, line[i].y), Arcane.FLOOR, 0.34 if i % 3 == 0 else 0.22, 0.09, 4, Color("ffffff"), Arcane.STARLIGHT, 0.01)
		for i in 16:
			Arcane.star(k, Vector3(sin(i * 4.7 + turn) * w * 0.38, 0.178, (fmod(i * 0.618, 1.0) - 0.5) * d * 0.9), Arcane.FLOOR, 0.10 + 0.04 * (i % 2), 0.04, 4, Color("e8f0ff"), Color("b8d0ff"), 0.005))
	for i in 7:
		var p := Vector3((0.30 if i % 2 else -0.30) * w + 0.2 * sin(i * 3.0), 0.19, ((i + 0.5) / 7.0 - 0.5) * d * 0.9)
		lily(k, p, 0.34 + 0.07 * (i % 3), i + turn, [Color("ffd0ea"), Color("ffffff"), Color("e0d0ff")][i % 3])
	for i in 6:
		candle(k, Vector3((-0.24 if i % 2 else 0.26) * w, 0.17, ((i + 0.9) / 7.0 - 0.5) * d * 0.9))


## A water lily in flower on two leaves.
static func lily(k: TownKit, at: Vector3, r: float, phase: float, col: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for i in 2:
			var a := phase * 1.7 + i * 2.6
			Arcane.band(k, at + Vector3(cos(a) * r * 1.25, 0.005 + 0.004 * i, sin(a) * r * 1.25), Arcane.FLOOR.rotated(Vector3.UP, a), 0.0, r * (1.1 - 0.2 * i), Color("8fe0a0"), Color("4fae84"), 9, 0.35, TAU - 0.1)
		for ring in 2:
			var n := 7 - ring * 2
			for i in n:
				var a := phase + TAU * i / n + ring * 0.4
				var out := Vector3(cos(a), 0, sin(a))
				var side := Vector3(-sin(a), 0, cos(a)) * r * 0.30
				var reach := r * (1.0 - 0.38 * ring)
				var lift := r * (0.35 + 0.35 * ring)
				var mid := at + out * reach * 0.55 + Vector3(0, lift * 0.45, 0)
				var tip := at + out * reach + Vector3(0, lift, 0)
				k.tri(at, mid - side, tip, col.darkened(0.06), col, col.lightened(0.4))
				k.tri(at, tip, mid + side, col.darkened(0.06), col.lightened(0.4), col))
	k.of(TownKit.MAGIC, func() -> void: k.ball(at + Vector3(0, r * 0.32, 0), Vector3.ONE * r * 0.42, Color("fff0a0"), Color("ffcf5c"), 6, 4))


## A candle afloat in a small gold cup.
static func candle(k: TownKit, at: Vector3) -> void:
	k.of(TownKit.GOLD, func() -> void: k.lathe(at, [[0.10, 0.0], [0.24, 0.06], [0.22, 0.12], [0.0, 0.10]], GOLD, 8))
	k.of(TownKit.PAINT, func() -> void: k.lathe(at + Vector3(0, 0.08, 0), [[0.10, 0.0], [0.10, 0.26], [0.0, 0.26]], Color("fff6e6"), 7, Color("ffffff")))
	k.of(TownKit.MAGIC, func() -> void: k.lathe(at + Vector3(0, 0.36, 0), [[0.0, 0.0], [0.065, 0.08], [0.0, 0.26]], Color("ffb84a"), 5, Color("fff6c0")))
	k.light(at + Vector3(0, 0.48, 0), Color("ffd08a"), 0.6)


## The great compass of the court, 7.4 m in radius, all flat: moons in all their phases
## round a white field, a star of eight winds, constellations.
static func compass(k: TownKit) -> void:
	var up := Arcane.FLOOR
	var ink := Color("7f86d2")
	k.of(TownKit.PAINT, func() -> void:
		Arcane.band(k, Vector3(0, 0.024, 0), up, 0.0, 6.1, Color("f6f0f4"), Color("d2cdf0"), 48)
		Arcane.band(k, Vector3(0, 0.030, 0), up, 6.1, 7.2, ink, ink, 56)
		Arcane.star(k, Vector3(0, 0.032, 0), up, 3.9, 1.1, 4, Color("b4a4f4"), Color("8f84e4"), 0.004, PI * 0.25)
		Arcane.star(k, Vector3(0, 0.042, 0), up, 5.7, 1.0, 4, Color("8ea4ff"), Color("5f70dc"), 0.006))
	k.of(TownKit.GOLD, func() -> void:
		for r: Array in [[7.2, 0.16], [6.0, 0.12], [2.55, 0.08], [4.4, 0.05]]:
			Arcane.band(k, Vector3(0, 0.036, 0), up, r[0], float(r[0]) + float(r[1]), GOLD, GOLD, 56)
		Arcane.star(k, Vector3(0, 0.054, 0), up, 1.25, 0.45, 8, GOLD, GOLD.darkened(0.22), 0.012)
		for i in 8:
			var a := TAU * (i + 0.5) / 8.0
			Arcane.star(k, Vector3(cos(a) * 6.65, 0.038, sin(a) * 6.65), up.rotated(Vector3.UP, -a), 0.34, 0.12, 4, GOLD, GOLD.darkened(0.2), 0.01))
	# New moon to full and back.
	for i in 8:
		var a := TAU * i / 8.0 - PI * 0.5
		var p := Vector3(cos(a) * 6.65, 0.036, sin(a) * 6.65)
		var b := up.rotated(Vector3.UP, -a - PI * 0.5)
		k.of(TownKit.MAGIC, func() -> void: Arcane.band(k, p, b, 0.0, 0.42, Color("ffffff"), Color("ffe9a8"), 14))
		if i == 4:
			continue
		k.of(TownKit.PAINT, func() -> void:
			var away := (i / 4.0) * 0.8 * (1.0 if i < 4 else 0.0) + (-(8 - i) / 4.0 * 0.8 if i > 4 else 0.0)
			Arcane.band(k, p + Vector3(0, 0.006, 0) + b * Vector3(away if i > 0 else 0.0, 0, 0), b, 0.0, 0.40 if i else 0.34, ink, ink, 14))
	k.of(TownKit.MAGIC, func() -> void:
		var was := Vector2.ZERO
		for i in 9:
			var a := i * 0.7 + 0.35
			var r := 3.2 + 1.5 * sin(i * 2.3)
			var here := Vector2(cos(a), sin(a)) * maxf(r, 2.9)
			if i > 0 and i != 5:
				Arcane.stroke(k, Vector3(0, 0.050, 0), up, was, here, 0.05, Color("8fb0ff"))
			Arcane.band(k, Vector3(here.x, 0.052, -here.y), up, 0.0, 0.13, Color("ffffff"), Color("8fc4ff"), 7)
			was = here)


## The scholar's telescope: a great tube of blue enamel and gold on a turning stand.
static func telescope(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[1.75, 0.0], [1.75, 0.18], [1.45, 0.18], [1.45, 0.36], [0.0, 0.36]], Color("d6cfee"), 16, MARBLE, true))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, Vector3(0, 0.36, 0), Arcane.FLOOR, 1.42, 0.05, GOLD, 18, 4)
		for i in 3:
			var a := TAU * i / 3.0 + 0.5
			k.tube([Vector3(cos(a) * 1.0, 0.36, sin(a) * 1.0), Vector3(cos(a) * 0.45, 1.0, sin(a) * 0.45), Vector3(0, 1.75, 0)], [0.10, 0.07, 0.10], GOLD, 6)
		k.ball(Vector3(0, 1.85, 0), Vector3.ONE * 0.62, GOLD, Color(0, 0, 0, 0), 10, 6)
		Arcane.ring(k, Vector3(0, 1.05, 0), Arcane.FLOOR, 0.46, 0.04, GOLD, 12, 4))
	var aim := Basis(Vector3.UP, 0.75) * Basis(Vector3.RIGHT, 0.88)
	var foot := Vector3(0, 2.05, 0) - aim.y * 1.75
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(foot, [[0.20, 0.5], [0.27, 0.5], [0.27, 1.7], [0.36, 1.75], [0.38, 3.0], [0.47, 3.05], [0.52, 4.1], [0.44, 4.1], [0.42, 3.8]], Color("7f92f4"), 14, Color("a8b8ff"), true, aim)
		k.lathe(foot, [[0.11, -0.05], [0.13, 0.5]], Color("5a5fb0"), 9, Color("7f92f4"), true, aim))
	k.of(TownKit.GOLD, func() -> void:
		for y: Array in [[0.0, 0.17], [0.52, 0.31], [1.72, 0.40], [3.02, 0.50], [4.08, 0.56]]:
			k.lathe(foot, [[y[1], float(y[0]) - 0.08], [float(y[1]) + 0.03, y[0]], [y[1], float(y[0]) + 0.08]], GOLD, 14, GOLD, false, aim)
		Arcane.star(k, foot + aim * Vector3(0, 2.4, 0.40), Basis(aim.x, aim.y, aim.z), 0.26, 0.1, 8, GOLD, GOLD.darkened(0.2), 0.04)
		k.post(foot + aim * Vector3(0.36, 0.9, 0), foot + aim * Vector3(0.44, 1.9, 0), 0.07, 0.08, GOLD, 6)
		Arcane.ring(k, Vector3(0, 1.95, 0) + aim * Vector3(-0.48, 0, 0), Basis(Vector3.UP, 0.75 + PI * 0.5), 0.34, 0.04, GOLD, 14, 4))
	k.of(TownKit.MAGIC, func() -> void: k.lathe(foot, [[0.44, 3.95], [0.0, 4.08]], Color("6fa8ff"), 12, Color("e8f8ff"), true, aim))
	k.light(foot + aim * Vector3(0, 4.2, 0), Color("b8dcff"), 0.7)


## The scholar's table: a chart of the stars let into its top, scrolls, a candle, a globe.
static func chart_table(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[0.62, 0.0], [0.58, 0.1], [0.2, 0.22], [0.17, 0.66], [0.5, 0.78]], Color("8f86d8"), 10, Color("b8b0f4"))
		k.lathe(Vector3(0, 0.78, 0), [[1.15, 0.0], [1.2, 0.05], [1.15, 0.1], [0.0, 0.1]], Color("d6cfee"), 20, MARBLE)
		Arcane.band(k, Vector3(0, 0.89, 0), Arcane.FLOOR, 0.0, 1.0, Color("7a6ce0"), NIGHT, 20)
		# Scrolls.
		for i in 3:
			k.post(Vector3(-0.72 + 0.1 * i, 0.97 + 0.1 * (i % 2), 0.45 - 0.14 * i), Vector3(-0.18 + 0.1 * i, 0.97 + 0.1 * (i % 2), 0.78 - 0.14 * i), 0.07, 0.07, Color("fff3d0"), 7)
		k.lathe(Vector3(0.72, 0.89, 0.42), [[0.09, 0.0], [0.09, 0.3], [0.0, 0.3]], Color("ffffff"), 7))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, Vector3(0, 0.9, 0), Arcane.FLOOR, 1.02, 0.025, GOLD, 20, 3)
		k.lathe(Vector3(0.42, 0.89, -0.5), [[0.22, 0.0], [0.05, 0.08], [0.04, 0.26]], GOLD, 8)
		Arcane.ring(k, Vector3(0.42, 1.46, -0.5), Basis.IDENTITY.rotated(Vector3.BACK, 0.4), 0.36, 0.03, GOLD, 16, 4))
	k.of(TownKit.PAINT, func() -> void: k.ball(Vector3(0.42, 1.46, -0.5), Vector3.ONE * 0.6, Color("8fb4ff"), Color("5a68d8"), 12, 7))
	k.of(TownKit.MAGIC, func() -> void:
		var dots: Array[Vector2] = [Vector2(-0.6, 0.1), Vector2(-0.3, 0.42), Vector2(0.05, 0.2), Vector2(0.3, 0.5), Vector2(0.62, 0.1), Vector2(0.1, -0.3), Vector2(-0.35, -0.45)]
		for i in dots.size():
			Arcane.star(k, Vector3(dots[i].x, 0.905, -dots[i].y), Arcane.FLOOR, 0.10, 0.04, 4, Color("ffffff"), Arcane.STARLIGHT, 0.005)
			if i > 0:
				Arcane.stroke(k, Vector3(0, 0.9, 0), Arcane.FLOOR, dots[i - 1], dots[i], 0.022, Color("b8d0ff"))
		k.lathe(Vector3(0.72, 1.2, 0.42), [[0.0, 0.0], [0.05, 0.07], [0.0, 0.22]], Color("ffb84a"), 5, Color("fff6c0")))
	k.light(Vector3(0.72, 1.3, 0.42), Color("ffd08a"), 0.9)


## The orrery's stand and its sun, 2.6 m up; the planets go round it (life).
static func orrery_stand(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[1.9, 0.0], [1.9, 0.18], [1.6, 0.18], [1.6, 0.36], [0.0, 0.36]], Color("d6cfee"), 18, MARBLE, true)
		Arcane.band(k, Vector3(0, 0.37, 0), Arcane.FLOOR, 0.0, 1.45, Color("8a7ce8"), NIGHT, 18))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.star(k, Vector3(0, 0.375, 0), Arcane.FLOOR, 1.3, 0.4, 8, GOLD, GOLD.darkened(0.2), 0.02)
		k.lathe(Vector3(0, 0.36, 0), [[0.5, 0.0], [0.4, 0.14], [0.12, 0.4], [0.09, 1.0], [0.18, 1.1], [0.08, 1.2], [0.07, 1.9]], GOLD, 10)
		for i in 10:
			var a := TAU * i / 10.0
			var out := Vector3(cos(a), sin(a), 0)
			k.post(Vector3(0, 2.6, 0) + out * 0.42, Vector3(0, 2.6, 0) + out * (0.72 if i % 2 else 0.62), 0.05, 0.005, GOLD, 4))
	k.of(TownKit.MAGIC, func() -> void: k.ball(Vector3(0, 2.6, 0), Vector3.ONE * 0.9, Color("fff6c8"), Color("ffc04a"), 12, 8))
	k.light(Vector3(0, 2.6, 0), Color("ffe08a"), 1.2)


## The orrery's planets on their gold arms, round the sun at (0, 0, 0).
static func planets(k: TownKit) -> void:
	var worlds := [[1.0, 0.24, "ff9ac8", 0.4, -0.28], [1.45, 0.34, "6fd8e8", 2.5, -0.12], [1.95, 0.30, "ffb06a", 4.3, 0.10], [2.5, 0.52, "9a8cff", 5.8, -0.05], [2.9, 0.26, "8fe0a0", 1.4, 0.2]]
	for w: Array in worlds:
		var a: float = w[3]
		var out := Vector3(cos(a), 0, sin(a))
		var p: Vector3 = out * float(w[0]) + Vector3(0, w[4], 0)
		var col := Color(w[2])
		k.of(TownKit.GOLD, func() -> void:
			k.tube([Vector3(0, -0.62, 0), out * float(w[0]) * 0.7 + Vector3(0, -0.62, 0), p - Vector3(0, float(w[1]) * 0.6, 0)], [0.03, 0.03, 0.025], GOLD, 4))
		k.of(TownKit.PAINT, func() -> void: k.ball(p, Vector3.ONE * float(w[1]) * 1.3, col.lightened(0.25), col.darkened(0.1), 11, 7))
		if w[1] > 0.5:
			k.of(TownKit.GOLD, func() -> void: Arcane.band(k, p, Arcane.FLOOR.rotated(Vector3.BACK, 0.35), 0.46, 0.68, Color("ffe9a8"), GOLD, 20))


## A tall white post with a banner of the night sky and a crescent on top.
static func pylon(k: TownKit, foot: Vector3, moon: bool) -> void:
	Temple.slab(k, foot + Vector3(0, 0.3, 0), Vector3(1.1, 0.6, 1.1), Color("dcd5ee"))
	Arcane.column(k, foot + Vector3(0, 0.6, 0), 0.22, 4.8, MARBLE, 8)
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, foot + Vector3(0, 6.05, 0), Basis.IDENTITY, 0.52, 0.12, GOLD, 14, 5, -PI * 1.22, PI * 0.36, 0.92))
	k.of(TownKit.MAGIC, func() -> void: k.ball(foot + Vector3(0.05, 6.08, 0), Vector3.ONE * 0.42, Color("ffffff"), Color("bcd8ff"), 8, 5))
	k.light(foot + Vector3(0.05, 6.08, 0), Color("c8dcff"), 1.2)
	Arcane.night_banner(k, foot + Vector3(0, 4.7, 0.42), Basis.IDENTITY, 1.2, 3.3, moon, Color("3a3f9c"), Color("8f78ea"))
