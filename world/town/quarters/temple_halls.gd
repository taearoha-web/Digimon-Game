extends RefCounted
## The star temple's buildings (temple.gd puts them up): the great house under its blue dome,
## the arcaded wings, the stair of crystal behind it, the moon houses on its street.
## Every function draws into the TownKit `k`, the front facing +z.

const Arcane := preload("res://world/town/quarters/arcane_shapes.gd")
const Halls := preload("res://world/town/quarters/academy_halls.gd")
const GOLD := Color("ffcf5c")
const MARBLE := Color("f3eefa")
const SHADE := Color("cfc8ea")
const NIGHT := Color("5a5cc0")
const NIGHT_LOW := Color("43419c")
const ROOF := [Color("4a5cd6"), Color("8f9cff")]
const PLUM := [Color("8a6cf0"), Color("ccb4ff")]
const LIGHTS := [Color("8fc4ff"), Color("c0a0ff"), Color("fff0b8"), Color("8ff0ff")]


## A pale block with a crisp lighter top edge.
static func slab(k: TownKit, centre: Vector3, size: Vector3, col := MARBLE) -> void:
	k.of(TownKit.PAINT, func() -> void: k.box(centre, size, col, Basis.IDENTITY, 0.14))


## A row of gold stars along x.
static func star_row(k: TownKit, from: Vector3, to: Vector3, count: int, r: float) -> void:
	k.of(TownKit.GOLD, func() -> void:
		for i in count:
			Arcane.star(k, from.lerp(to, (i + 0.5) / count), Basis.IDENTITY, r if i % 2 == 0 else r * 0.6, r * 0.36 if i % 2 == 0 else r * 0.24, 4, GOLD, GOLD.darkened(0.2), 0.04))


## The great house: a wide flight of steps with a carpet of night, six columns under a star
## gable, a door that opens on the starry sky, a drum of lit windows, the dome.
static func house(k: TownKit) -> void:
	slab(k, Vector3(0, 0.5, -2.0), Vector3(24.0, 1.0, 19.0), Color("dcd5ee"))
	k.of(TownKit.GOLD, func() -> void: k.box(Vector3(0, 0.98, 7.52), Vector3(24.0, 0.10, 0.08), GOLD))
	for i in 5:
		var deep := (5 - i) * 0.8
		slab(k, Vector3(0, 0.1 * (i + 1), 7.5 + deep * 0.5), Vector3(15.6, 0.2 * (i + 1), deep), Color("ece6f8") if i % 2 else Color("d8d0ec"))
		# The carpet.
		k.of(TownKit.PAINT, func() -> void:
			var y := 0.2 * (i + 1)
			for c: Array in [[1.75, GOLD, 0.012], [1.58, NIGHT, 0.018]]:
				var w: float = c[0]
				var up: float = c[2]
				k.quad(Vector3(-w, y + up, 7.5 + deep - 0.8), Vector3(w, y + up, 7.5 + deep - 0.8), Vector3(w, y + up, 7.5 + deep + up), Vector3(-w, y + up, 7.5 + deep + up), c[1])
				k.quad(Vector3(-w, y + up, 7.5 + deep + up), Vector3(w, y + up, 7.5 + deep + up), Vector3(w, y - 0.2, 7.5 + deep + up), Vector3(-w, y - 0.2, 7.5 + deep + up), c[1]))
		k.of(TownKit.MAGIC, func() -> void:
			for s in 3:
				Arcane.star(k, Vector3((s - 1) * 0.95 + 0.3 * sin(i * 2.0), 0.2 * (i + 1) + 0.03, 7.1 + deep), Arcane.FLOOR, 0.17, 0.06, 4, Arcane.STARLIGHT, GOLD, 0.01))
	# Moons on the piers either side of the steps.
	for s: float in [-1.0, 1.0]:
		slab(k, Vector3(s * 8.7, 0.75, 9.4), Vector3(1.8, 1.5, 4.2))
		slab(k, Vector3(s * 8.7, 1.56, 9.4), Vector3(2.1, 0.16, 4.5), Color("ece6f8"))
		k.of(TownKit.GOLD, func() -> void:
			k.lathe(Vector3(s * 8.7, 1.64, 10.4), [[0.5, 0.0], [0.42, 0.12], [0.14, 0.3], [0.2, 0.42]], GOLD, 10)
			Arcane.ring(k, Vector3(s * 8.7, 2.75, 10.4), Basis.IDENTITY, 0.86, 0.15, GOLD, 18, 5, PI * 0.72, PI * 2.1, 0.95)
			Arcane.star(k, Vector3(s * 8.7, 0.85, 11.52), Basis.IDENTITY, 0.5, 0.19, 8, GOLD, GOLD.darkened(0.2), 0.06))
		k.of(TownKit.MAGIC, func() -> void: k.ball(Vector3(s * 8.7, 2.78, 10.4), Vector3.ONE * 1.12, Color("f4f8ff"), Color("a8c8ff"), 12, 8))
		k.light(Vector3(s * 8.7, 2.78, 10.4), Color("c8dcff"), 1.2)
	# The body and its front: windows, the door of night.
	slab(k, Vector3(0, 3.3, -1.4), Vector3(16.4, 4.6, 9.8), Color("e6dff4"))
	for s: float in [-1.0, 1.0]:
		for x: float in [3.7, 6.5]:
			Halls.lancet(k, Vector3(s * x, 1.55, 3.52), Basis.IDENTITY, 1.25, 3.0, LIGHTS[1], LIGHTS[3])
	k.of(TownKit.MAGIC, func() -> void:
		k.panel(Vector3(0, 1.0, 3.56), Basis.IDENTITY, 2.9, 4.1, Color("8f7cf4"), Color("3c44b8"))
		for i in 9:
			Arcane.star(k, Vector3(sin(i * 2.4) * 1.05, 1.5 + i * 0.36, 3.6), Basis.IDENTITY, 0.10 + 0.06 * (i % 3), 0.05, 4, Color("fffbe0"), Arcane.STARLIGHT, 0.02)
		Arcane.ring(k, Vector3(0.0, 3.55, 3.6), Basis.IDENTITY, 0.62, 0.17, Color("fff0b8"), 14, 4, PI * 0.3, PI * 1.7, 1.0))
	k.of(TownKit.PAINT, func() -> void: k.rim(Vector3(0, 1.0, 3.55), Basis.IDENTITY, 3.1, 4.2, 0.24, 0.2, MARBLE, 0.0, 6))
	k.of(TownKit.GOLD, func() -> void: k.rim(Vector3(0, 1.0, 3.62), Basis.IDENTITY, 2.86, 4.05, 0.075, 0.2, GOLD, 0.0, 4))
	# The portico.
	for x: float in [-7.9, -5.1, -2.3, 2.3, 5.1, 7.9]:
		Arcane.column(k, Vector3(x, 1.0, 6.2), 0.44, 4.7, MARBLE, 12)
	slab(k, Vector3(0, 6.05, 5.0), Vector3(17.6, 0.75, 3.4))
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 6.05, 6.72), Vector3(17.2, 0.5, 0.06), NIGHT, Basis.IDENTITY, 0.1))
	star_row(k, Vector3(-8.5, 6.05, 6.78), Vector3(8.5, 6.05, 6.78), 17, 0.24)
	slab(k, Vector3(0, 6.52, 5.0), Vector3(18.4, 0.2, 4.2))
	k.of(TownKit.GOLD, func() -> void: k.box(Vector3(0, 6.42, 7.12), Vector3(18.4, 0.07, 0.07), GOLD))
	k.gable(Vector3(0, 6.62, 1.6), 17.6, 10.4, 3.4, ROOF, GOLD, 0.0, 0.35)
	k.gable_wall(Vector3(0, 6.62, 0), 17.2, 3.3, 6.75, NIGHT)
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, Vector3(0, 7.85, 6.8), Basis.IDENTITY, 0.98, 0.09, GOLD, 22, 5)
		Arcane.star(k, Vector3(0, 7.85, 6.82), Basis.IDENTITY, 0.86, 0.3, 8, GOLD, GOLD.darkened(0.22), 0.12)
		for s: float in [-1.0, 1.0]:
			Arcane.ring(k, Vector3(s * 2.3, 7.45, 6.82), Basis.IDENTITY, 0.42, 0.14, GOLD, 12, 4, (0.3 if s < 0.0 else -0.7) * PI, (1.7 if s < 0.0 else 0.7) * PI, 1.0)
			for i in 3:
				Arcane.star(k, Vector3(s * (3.4 + i * 0.95), 7.35 - i * 0.13, 6.82), Basis.IDENTITY, 0.26 - 0.05 * i, 0.1 - 0.02 * i, 4, GOLD, GOLD.darkened(0.2), 0.04))
	for s: float in [-1.0, 1.0]:
		Arcane.night_banner(k, Vector3(s * 6.5, 5.55, 6.35), Basis.IDENTITY, 1.35, 3.7, s > 0.0, NIGHT_LOW, Color("8f78ea"))
	# A slim spire either side, a crystal floating over each.
	for s: float in [-1.0, 1.0]:
		k.on(Vector3(s * 10.4, 1.0, 1.6), 0.0, func() -> void:
			k.tower(Vector3.ZERO, [[1.35, 0.0], [1.25, 0.9], [1.05, 1.0], [0.95, 9.6], [1.3, 10.4], [1.3, 11.0]], MARBLE, TownKit.PAINT, 12)
			k.tower(Vector3(0, 11.0, 0), [[0.82, 0.0], [0.80, 2.0]], MARBLE, TownKit.PAINT, 10)
			for y: float in [6.4, 8.2]:
				Halls.lancet(k, Vector3(0, y, 0.99), Basis.IDENTITY, 0.42, 1.2, LIGHTS[1], LIGHTS[3])
			for i in 5:
				var a := (i - 2) * 0.7
				k.of(TownKit.WINDOW, func() -> void: k.panel(Vector3(sin(a) * 0.84, 11.3, cos(a) * 0.84), Basis(Vector3.UP, a), 0.34, 1.3, Color("fff6d0"), LIGHTS[2]))
			k.of(TownKit.GOLD, func() -> void:
				for y: Array in [[1.0, 1.1], [5.6, 1.02], [10.4, 1.33], [11.05, 1.33]]:
					Arcane.ring(k, Vector3(0, y[0], 0), Arcane.FLOOR, y[1], 0.06, GOLD, 14, 4))
			k.hat(Vector3(0, 12.9, 0), 1.45, 4.6, ROOF, 0.0, 0.0, 12)
			k.shard(Vector3(0, 18.6, 0), 0.26, 1.1, LIGHTS[0] if s < 0.0 else LIGHTS[1]))
	# The drum and the dome.
	k.tower(Vector3(0, 5.6, -3.5), [[6.5, 0.0], [6.4, 0.7], [6.1, 0.8], [6.0, 4.0]], MARBLE, TownKit.PAINT, 24)
	for i in 14:
		var a := TAU * i / 14.0
		k.window(Vector3(sin(a) * 6.04, 7.1, cos(a) * 6.04 - 3.5), Basis(Vector3.UP, a), 0.95, 1.9, Color("fff8ea"), LIGHTS[2], false)
	Arcane.star_dome(k, Vector3(0, 9.7, -3.5), 6.7, 6.4, 64, 24, 9, NIGHT_LOW, Color("7a84f0"), 0.16)
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, Vector3(0, 6.5, -3.5), Arcane.FLOOR, 6.3, 0.09, GOLD, 26, 4)
		k.lathe(Vector3(0, 17.0, -3.5), [[1.0, 0.0], [0.5, 0.4], [0.2, 0.8], [0.1, 1.6]], GOLD, 10))


## The wings: an arcade before painted night skies, a low blue roof, and at each end a round
## pavilion with a dome of its own and a crystal floating in it.
static func wings(k: TownKit) -> void:
	for s: float in [-1.0, 1.0]:
		slab(k, Vector3(s * 13.9, 0.2, 0.9), Vector3(10.2, 0.4, 5.4), Color("dcd5ee"))
		slab(k, Vector3(s * 13.6, 2.5, -1.4), Vector3(9.6, 4.2, 0.5), Color("e6dff4"))
		slab(k, Vector3(s * 13.6, 4.45, 3.0), Vector3(9.6, 0.5, 0.8))
		star_row(k, Vector3(s * 13.6 - 4.6, 4.45, 3.42), Vector3(s * 13.6 + 4.6, 4.45, 3.42), 9, 0.2)
		for i in 5:
			Arcane.column(k, Vector3(s * (9.4 + i * 2.1), 0.4, 3.0), 0.21, 3.0, MARBLE, 8)
		for i in 4:
			var x := s * (10.45 + i * 2.1)
			k.arch(Vector3(x, 2.2, 3.0), Basis.IDENTITY, 1.66, 1.9, 0.26, MARBLE)
			if i % 2 == 0:
				k.of(TownKit.PAINT, func() -> void: k.panel(Vector3(x, 0.8, -1.12), Basis.IDENTITY, 1.55, 3.0, Color("8a7cf0"), NIGHT_LOW))
				k.of(TownKit.MAGIC, func() -> void:
					for j in 6:
						Arcane.star(k, Vector3(x + sin(j * 2.4 + i) * 0.5, 1.2 + j * 0.4, -1.08), Basis.IDENTITY, 0.10 + 0.05 * (j % 2), 0.045, 4, Color("fffbe0"), Arcane.STARLIGHT, 0.02))
				k.of(TownKit.GOLD, func() -> void: k.rim(Vector3(x, 0.8, -1.12), Basis.IDENTITY, 1.55, 3.0, 0.07, 0.1, GOLD, 0.0, 4))
			else:
				Halls.lancet(k, Vector3(x, 0.95, -1.12), Basis.IDENTITY, 1.1, 2.7, LIGHTS[2], Color("fff6d0"))
		k.on(Vector3(s * 13.6, 4.7, 0.9), PI * 0.5, func() -> void: k.gable(Vector3.ZERO, 5.0, 9.8, 2.3, ROOF, GOLD, 0.25, 0.4))
		k.on(Vector3(s * 20.9, 0, 2.2), 0.0, func() -> void:
			k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[2.9, 0.0], [2.9, 0.2], [2.6, 0.2], [2.6, 0.45], [0.0, 0.45]], SHADE, 20, MARBLE, true))
			for i in 6:
				var a := TAU * (i + 0.5) / 6.0
				Arcane.column(k, Vector3(sin(a) * 2.15, 0.45, cos(a) * 2.15), 0.18, 3.6, MARBLE, 8)
			k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(0, 4.05, 0), [[2.0, 0.0], [2.5, 0.0], [2.5, 0.42], [2.3, 0.42]], MARBLE, 18, MARBLE, true))
			Arcane.star_dome(k, Vector3(0, 4.5, 0), 2.45, 2.2, 18, 16, 5, NIGHT_LOW, Color("6f80f0"))
			k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(0, 0.45, 0), [[0.7, 0.0], [0.6, 0.15], [0.34, 0.3], [0.3, 0.8], [0.6, 1.0], [0.6, 1.1], [0.0, 1.1]], SHADE, 10, MARBLE))
			k.shard(Vector3(0, 2.5, 0), 0.42, 1.5, LIGHTS[0] if s < 0.0 else LIGHTS[1])
			k.light(Vector3(0, 2.5, 0), LIGHTS[0] if s < 0.0 else LIGHTS[1], 0.9)
			k.of(TownKit.GOLD, func() -> void:
				for f in 2:
					Arcane.star(k, Vector3(0, 7.75, 0), Basis(Vector3.UP, PI * f), 0.6, 0.22, 8, GOLD, GOLD.darkened(0.2), 0.12)))


## The stair of crystal: steps of light that leave the ground beside the temple, wind round
## behind it and end 30 m up before a gate of stars. (0, 0, 0) is the temple's middle.
static func sky_stair(k: TownKit) -> void:
	var steps := 44
	for i in steps:
		var t := float(i) / (steps - 1)
		var p := stair_at(t)
		var q := stair_at(minf(t + 0.02, 1.02))
		var yaw := atan2(q.x - p.x, q.z - p.z)
		var r := lerpf(2.0, 1.75, t)
		var col: Color = [LIGHTS[0], LIGHTS[1], Color("d8e4ff")][i % 3]
		k.of(TownKit.CRYSTAL, func() -> void:
			k.lathe(p, [[0.0, -0.55 - 0.25 * (i % 3)], [r * 0.62, -0.16], [r, 0.04], [r * 0.90, 0.16], [0.0, 0.17]], col.darkened(0.15), 6, col.lightened(0.5), true, Basis(Vector3.UP, yaw)))
		if i % 4 == 2:
			k.shard(p + Vector3(sin(yaw + 1.57) * 2.9, 0.5, cos(yaw + 1.57) * 2.9), 0.22, 1.1, LIGHTS[(i / 4) % 4])
			k.shard(p - Vector3(sin(yaw + 1.57) * 2.8, 0.3, cos(yaw + 1.57) * 2.8), 0.17, 0.85, LIGHTS[(i / 4 + 1) % 4])
	# Two threads of light along it, and motes between them.
	k.of(TownKit.MAGIC, func() -> void:
		for s: float in [-1.0, 1.0]:
			var pts := []
			var rad := []
			for i in 41:
				var p := stair_at(i / 40.0)
				var q := stair_at(i / 40.0 + 0.02)
				var side := Vector3(q.z - p.z, 0, p.x - q.x).normalized()
				pts.append(p + side * s * lerpf(2.2, 1.95, i / 40.0) + Vector3(0, 0.55 + 0.16 * sin(i * 1.3), 0))
				rad.append(0.085)
			k.tube(pts, rad, Color("cfe0ff"), 3, Color("fff0b8")))
	# The gate of stars.
	var top := stair_at(1.05)
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, top + Vector3(0, 3.2, 0), Basis.IDENTITY, 3.4, 0.24, GOLD, 30, 5)
		for i in 8:
			var a := TAU * i / 8.0
			Arcane.star(k, top + Vector3(cos(a) * 3.4, 3.2 + sin(a) * 3.4, 0.24), Basis.IDENTITY, 0.62, 0.22, 4, GOLD, GOLD.darkened(0.2), 0.08))
	k.of(TownKit.MAGIC, func() -> void:
		Arcane.band(k, top + Vector3(0, 3.2, 0), Basis.IDENTITY, 0.0, 3.25, Color("fff8d8"), Color("9ab4ff"), 24)
		Arcane.star(k, top + Vector3(0, 3.2, 0.1), Basis.IDENTITY, 2.4, 0.6, 8, Color("ffffff"), Color("fff0b0"), 0.1))


## Where the stair of crystal is at `t` (0 the ground, 1 the top).
static func stair_at(t: float) -> Vector3:
	var a := lerpf(0.62, -2.25, t)
	var r := lerpf(19.5, 13.0, sqrt(t))
	return Vector3(cos(a) * r * 1.22, 0.25 + 28.0 * pow(t, 1.2), sin(a) * r - 2.0)


## The golden star-ring over the dome (it turns: life): nested hoops with a star at every
## hour and a great star in the middle, `r` metres in radius.
static func star_ring(k: TownKit, r: float) -> void:
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, Vector3.ZERO, Basis.IDENTITY, r, r * 0.05, GOLD, 40, 6)
		Arcane.ring(k, Vector3.ZERO, Basis.IDENTITY, r * 0.88, r * 0.02, GOLD, 32, 4)
		Arcane.ring(k, Vector3.ZERO, Basis(Vector3.UP, 1.0).rotated(Vector3.BACK, 0.35), r * 0.78, r * 0.035, GOLD, 30, 5)
		Arcane.ring(k, Vector3.ZERO, Arcane.FLOOR.rotated(Vector3.BACK, 0.4), r * 1.1, r * 0.028, GOLD, 36, 4)
		for i in 12:
			var a := TAU * i / 12.0
			var out := Vector3(cos(a), sin(a), 0)
			k.post(out * r * 0.88, out * r, r * 0.014, r * 0.014, GOLD, 4)
			for f in 2:
				Arcane.star(k, out * r * (1.0 if i % 3 else 1.04) + Vector3(0, 0, r * 0.05 * (1 - 2 * f)), Basis(Vector3.UP, PI * f), r * (0.09 if i % 3 else 0.2), r * (0.035 if i % 3 else 0.07), 4, GOLD, GOLD.darkened(0.22), r * 0.03))
	k.of(TownKit.MAGIC, func() -> void:
		for f in 2:
			Arcane.star(k, Vector3.ZERO, Basis(Vector3.UP, PI * f), r * 0.42, r * 0.13, 8, Color("fffbe0"), Color("ffe08a"), r * 0.09))
	for i in 3:
		var a := 0.7 + i * 2.1
		k.shard(Arcane.FLOOR.rotated(Vector3.BACK, 0.4) * Vector3(cos(a), sin(a), 0) * r * 1.1, r * 0.07, r * 0.22, LIGHTS[i])


## A moon house: a white round room under a star dome with a gabled hall beside it.
## `glass`: a telescope looks out of the dome.
static func moon_house(k: TownKit, side: float, glass: bool, roof: Array, bloom: Color) -> void:
	var beam := Color("7f86d4")
	k.tower(Vector3.ZERO, [[3.25, 0.0], [3.15, 0.55], [2.95, 0.62], [2.9, 3.5]], MARBLE, TownKit.PAINT, 18)
	k.of(TownKit.GOLD, func() -> void: Arcane.ring(k, Vector3(0, 0.62, 0), Arcane.FLOOR, 3.05, 0.06, GOLD, 20, 4))
	Arcane.star_dome(k, Vector3(0, 3.6, 0), 3.15, 2.5, 26, 18, 6, NIGHT_LOW, Color("6f80f0"))
	k.on(Vector3(0, 0, 2.92), 0.0, func() -> void:
		k.door(Vector3(0, 0, 0.05), Basis.IDENTITY, 1.3, 2.3, Color("8f9cf0"), GOLD, MARBLE)
		Arcane.little_roof(k, Vector3(0, 2.6, 0.45), 2.2, 1.2, 0.9, roof)
		k.of(TownKit.GOLD, func() -> void: Arcane.ring(k, Vector3(0, 2.86, 1.08), Basis.IDENTITY, 0.22, 0.07, GOLD, 10, 4, PI * 0.3, PI * 1.7, 1.0)))
	for a: float in [-0.95, 0.95]:
		Halls.pane(k, Vector3(sin(a) * 2.93, 1.15, cos(a) * 2.93), Basis(Vector3.UP, a), 0.95, 1.5, beam, LIGHTS[2])
		Halls.window_box(k, Vector3(sin(a) * 2.93, 1.1, cos(a) * 2.93), Basis(Vector3.UP, a), 1.2, [bloom, Color("ffffff"), Color("a8c4ff")])
	# The hall.
	k.on(Vector3(side * 4.3, 0, -0.5), 0.0, func() -> void:
		k.block(Vector3(0, 0.3, 0), Vector3(4.6, 0.6, 5.0), SHADE, TownKit.PAINT)
		k.block(Vector3(0, 1.65, 0), Vector3(4.3, 2.1, 4.7), MARBLE, TownKit.PAINT)
		k.gable(Vector3(0, 2.7, 0), 4.3, 4.7, 2.9, roof, GOLD, 0.34, 0.45)
		k.gable_wall(Vector3(0, 2.7, 0), 4.3, 2.9, 2.35, MARBLE)
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 2.72, 2.38), Vector3(4.4, 0.2, 0.16), beam))
		Halls.pane(k, Vector3(0, 0.95, 2.36), Basis.IDENTITY, 1.5, 1.6, beam, LIGHTS[2])
		Halls.window_box(k, Vector3(0, 0.9, 2.36), Basis.IDENTITY, 1.8, [Color("ffffff"), bloom, Color("a8c4ff")])
		k.of(TownKit.WINDOW, func() -> void: Arcane.band(k, Vector3(0, 3.75, 2.40), Basis.IDENTITY, 0.0, 0.45, Color("fff0c0"), LIGHTS[2], 14))
		k.of(TownKit.GOLD, func() -> void:
			Arcane.ring(k, Vector3(0, 3.75, 2.42), Basis.IDENTITY, 0.47, 0.07, GOLD, 16, 4)
			Arcane.star(k, Vector3(0, 3.75, 2.43), Basis.IDENTITY, 0.44, 0.08, 4, GOLD, GOLD.darkened(0.2), 0.03)))
	if glass:
		var tilt := Basis(Vector3.UP, -side * 0.55) * Basis(Vector3.RIGHT, 0.9)
		var foot := Vector3(0, 5.0, 0.4)
		k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[0.42, 0.0], [0.42, 2.2], [0.52, 2.2], [0.56, 3.2]], Color("8f9cf0"), 10, MARBLE, true, tilt))
		k.of(TownKit.GOLD, func() -> void:
			for y: float in [1.0, 2.2, 3.15]:
				k.lathe(foot, [[0.5 if y < 2.0 else 0.6, y - 0.07], [0.5 if y < 2.0 else 0.6, y + 0.07]], GOLD, 10, GOLD, true, tilt))
		k.of(TownKit.MAGIC, func() -> void: k.lathe(foot, [[0.5, 3.12], [0.0, 3.16]], Color("8fc4ff"), 10, Color("e8f8ff"), true, tilt))
