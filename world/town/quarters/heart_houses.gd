extends RefCounted
## The four pavilions of the plaza (heart.gd): the elder's manor, the healing spring, the
## vault and the reward shop. Each is drawn at its own origin with its front at +z; what
## stands higher than a hero in front of the walls is in the "open" half of it.

const Kit := preload("res://world/town/quarters/heart_kit.gd")

const UP := Basis.IDENTITY
const DARK := Color("7a4c36")


# --- The elder's manor ------------------------------------------------------------------------

static func elder(k: TownKit) -> void:
	var wall := Color("fff0d2")
	var amber: Array = [Color("e2703a"), Color("ffb968")]
	var teal: Array = TownKit.ROOFS["teal"]
	k.block(Vector3(0, 0.3, -0.5), Vector3(9.4, 0.6, 6.4), TownKit.ROCK.lightened(0.12))
	# The long house, its ridge along the front.
	k.block(Vector3(0, 2.0, -0.7), Vector3(8.6, 2.8, 5.2), wall, TownKit.PAINT)
	Kit.timbers(k, Vector3(2.3, 0.6, 1.9), UP, 4.0, 2.8, 3, " x ")
	Kit.timbers(k, Vector3(-4.3, 0.6, -0.7), Basis(Vector3.UP, -PI * 0.5), 5.2, 2.8, 4, "/  \\")
	Kit.timbers(k, Vector3(4.3, 0.6, -0.7), Basis(Vector3.UP, PI * 0.5), 5.2, 2.8, 4, "/  \\")
	k.on(Vector3(0, 3.3, -0.7), PI * 0.5, func() -> void:
		k.gable_wall(Vector3.ZERO, 5.2, 4.3, 4.28, wall)
		k.gable_wall(Vector3.ZERO, 5.2, 4.3, -4.28, wall)
		k.gable(Vector3.ZERO, 5.2, 8.6, 4.5, amber, TownKit.TRIM_GOLD, 0.34, 0.7)
		k.of(TownKit.PAINT, func() -> void: Kit.eaves(k, Vector3.ZERO, 5.2, 8.6, 4.5, wall, 0.34, 0.7)))
	# The front wing with the door, its upper floor out over it.
	k.block(Vector3(-1.9, 1.9, 1.5), Vector3(3.6, 2.7, 3.4), TownKit.IVORY, TownKit.STONE)
	k.block(Vector3(-1.9, 4.1, 1.65), Vector3(4.2, 1.9, 3.7), wall, TownKit.PAINT)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(-1.9, 3.2, 1.65), Vector3(4.4, 0.2, 3.9), TownKit.TIMBER)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(-1.9 + s * 1.6, 2.95, 3.4), Vector3(0.2, 0.5, 0.42), DARK, UP, 0.1, 1.5))
	Kit.timbers(k, Vector3(-1.9, 3.25, 3.5), UP, 4.2, 1.8, 4, "\\  /")
	k.gable_wall(Vector3(-1.9, 5.05, 1.65), 4.2, 3.6, 1.86, wall)
	k.gable(Vector3(-1.9, 5.05, 1.65), 4.2, 3.7, 3.8, amber, TownKit.TRIM_GOLD, 0.34, 0.6)
	k.of(TownKit.PAINT, func() -> void: Kit.eaves(k, Vector3(-1.9, 5.05, 1.65), 4.2, 3.7, 3.8, wall, 0.34, 0.6))
	k.window(Vector3(-1.9, 3.55, 3.52), UP, 1.3, 1.35, DARK)
	Kit.window_box(k, Vector3(-1.9, 3.42, 3.56), UP, 1.9, [Color("ff7f9e"), Color("fff2f6"), Color("ffd35c")], 2)
	Kit.star(k, Vector3(-1.9, 6.35, 3.62), UP, 0.5)
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(-1.9, 3.1, 3.76), Vector3(3.0, 0.62, 0.1), Color("9a5f3e"), UP, 0.08))
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [-0.33, 0.33]:
			k.box(Vector3(-1.9, 3.1 + y, 3.78), Vector3(3.14, 0.07, 0.14), TownKit.TRIM_GOLD))
	k.door(Vector3(-1.9, 0.55, 3.2), UP, 1.5, 2.2, Color("3f9a92"), TownKit.TRIM_GOLD, DARK)
	Kit.wreath(k, Vector3(-1.9, 2.0, 3.32), UP, 0.34, [Color("ff7f9e"), Color("ffd35c")])
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(-1.9, 0.4, 3.75), Vector3(2.8, 0.34, 0.9), TownKit.MARBLE)
		k.box(Vector3(-1.9, 0.14, 4.1), Vector3(3.4, 0.28, 1.3), TownKit.MARBLE.darkened(0.06)))
	for s: float in [-1.0, 1.0]:
		k.lantern(Vector3(-1.9 + s * 1.35, 2.95, 3.75), TownKit.WARM_LIGHT, 1.0)
		Kit.pot(k, Vector3(-1.9 + s * 2.0, 0.0, 4.2), 0.34, [Color("ff7f9e"), Color("fff2f6"), Color("ffb04a")], int(s) + 3)
	for x: float in [-2.6, 0.0, 2.6]:
		Kit.pane(k, Vector3(x, 1.5, -3.3), Basis(Vector3.UP, PI), 1.0, 1.4, DARK)
	# The clock turret on the corner.
	k.on(Vector3(3.5, 0, 1.7), 0.0, func() -> void:
		k.tower(Vector3.ZERO, [[1.75, 0.0], [1.6, 0.7], [1.5, 1.0], [1.45, 5.3]], TownKit.IVORY, TownKit.STONE, 14)
		k.of(TownKit.PAINT, func() -> void: Kit.lathe(k, Vector3.ZERO, [[1.46, 4.0], [1.62, 4.1], [1.62, 4.22], [1.46, 4.3]], TownKit.TIMBER, 14))
		k.tower(Vector3.ZERO, [[1.45, 5.2], [1.78, 5.6], [1.78, 7.2]], wall, TownKit.PAINT, 14)
		k.of(TownKit.GOLD, func() -> void: Kit.lathe(k, Vector3.ZERO, [[1.78, 5.55], [1.88, 5.62], [1.78, 5.7]], TownKit.TRIM_GOLD, 14))
		k.hat(Vector3(0, 7.15, 0), 2.35, 4.6, teal, 0.7, 0.5, 14)
		_clock(k, Vector3(0, 6.42, 1.84), UP, 0.82)
		_clock(k, Vector3(-1.84, 6.42, 0), Basis(Vector3.UP, -PI * 0.5), 0.82)
		k.window(Vector3(0, 2.0, 1.5), UP, 0.8, 1.5, DARK)
		Kit.window_box(k, Vector3(0, 1.88, 1.5), UP, 1.2, [Color("ffd35c"), Color("ff9f6e")], 7)
		Kit.pane(k, Vector3(-1.02, 4.45, 1.02), Basis(Vector3.UP, -PI * 0.25), 0.5, 0.7, DARK))
	# Between wing and turret: a window over a bench among roses.
	k.window(Vector3(1.0, 1.35, 1.92), UP, 1.2, 1.5, DARK)
	Kit.window_box(k, Vector3(1.0, 1.24, 1.95), UP, 1.7, [Color("ff7f9e"), Color("fff2f6"), Color("c39bff")], 5)
	k.bench(Vector3(1.0, 0.0, 2.75), UP, 1.7, TownKit.TIMBER)
	# A dormer, and the chimney of a house where something is always on the hearth.
	k.on(Vector3(1.4, 4.35, 0.9), 0.0, func() -> void:
		k.block(Vector3(0, 0.6, 0), Vector3(1.4, 1.2, 1.4), wall, TownKit.PAINT)
		Kit.pane(k, Vector3(0, 0.2, 0.7), UP, 0.75, 0.95, DARK)
		k.gable_wall(Vector3(0, 1.15, 0), 1.4, 1.1, 0.7, wall)
		Kit.cap(k, Vector3(0, 1.15, 0), 1.4, 1.5, 1.2, amber))
	k.block(Vector3(-3.4, 6.2, -2.0), Vector3(1.0, 5.0, 1.0), TownKit.ROCK, TownKit.STONE, 0.86)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(-3.4, 8.7, -2.0), Vector3(1.15, 0.24, 1.15), TownKit.ROCK_LOW)
		Kit.lathe(k, Vector3(-3.4, 8.8, -2.0), [[0.26, 0.0], [0.2, 0.5], [0.27, 0.56]], Color("d97f56"), 8))
	Kit.climber(k, [Vector3(-3.9, 0.2, 3.3), Vector3(-4.0, 1.5, 3.42), Vector3(-3.8, 2.7, 3.5), Vector3(-4.0, 3.6, 3.62)], Vector3(0, 0, 1), [Color("ff7f9e"), Color("ffc8d8")], 0.62, 2)
	Kit.climber(k, [Vector3(2.0, 0.2, 2.75), Vector3(2.1, 1.6, 2.4), Vector3(2.0, 3.0, 2.2), Vector3(2.4, 4.2, 2.65)], Vector3(-0.4, 0, 1).normalized(), [Color("fff2f6"), Color("ffd35c")], 0.55, 5)


## A clock's face: ivory in a gold ring, twelve marks, two hands.
static func _clock(k: TownKit, centre: Vector3, turn: Basis, r: float) -> void:
	var facing := turn * Basis(Vector3.RIGHT, PI * 0.5)
	k.of(TownKit.WINDOW, func() -> void: Kit.lathe(k, centre, [[r, 0.0], [0.0, 0.04]], Color("fff4d6"), 16, Color(0, 0, 0, 0), true, facing))
	k.of(TownKit.GOLD, func() -> void:
		Kit.lathe(k, centre, [[r, -0.1], [r * 1.18, 0.02], [r * 1.12, 0.12], [r * 0.96, 0.08]], TownKit.TRIM_GOLD, 16, Color(0, 0, 0, 0), false, facing))
	k.of(TownKit.PAINT, func() -> void:
		for i in 12:
			var a := TAU * i / 12.0
			k.box(centre + turn * Vector3(sin(a) * r * 0.8, cos(a) * r * 0.8, 0.07), Vector3(0.07, 0.14 if i % 3 == 0 else 0.07, 0.03), Color("5b3a6a"), turn * Basis(Vector3.BACK, -a), 0.0)
		k.box(centre + turn * Vector3(sin(0.9) * r * 0.26, cos(0.9) * r * 0.26, 0.09), Vector3(0.09, r * 0.6, 0.03), Color("5b3a6a"), turn * Basis(Vector3.BACK, -0.9), 0.0)
		k.box(centre + turn * Vector3(sin(-0.6) * r * 0.34, cos(-0.6) * r * 0.34, 0.1), Vector3(0.06, r * 0.82, 0.03), Color("5b3a6a"), turn * Basis(Vector3.BACK, 0.6), 0.0))


# --- The healing spring -----------------------------------------------------------------------

static func spring(k: TownKit) -> void:
	var white := Color("fbfaff")
	var shade := Color("cfe6f0")
	var aqua := Color("6ff0e4")
	# Round steps, a ring of water in the topmost.
	k.of(TownKit.PAINT, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[5.5, 0.0], [5.5, 0.2], [5.1, 0.22], [5.1, 0.42], [4.7, 0.44], [4.7, 0.64], [2.5, 0.66]], shade, 28, white)
		Kit.lathe(k, Vector3.ZERO, [[2.5, 0.64], [2.62, 0.7], [2.62, 1.15], [2.42, 1.25], [2.28, 1.15], [2.2, 0.8]], shade, 24, white))
	k.of(TownKit.GOLD, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[5.52, 0.14], [5.56, 0.18], [5.5, 0.22]], TownKit.TRIM_GOLD, 28)
		Kit.lathe(k, Vector3.ZERO, [[4.72, 0.58], [4.76, 0.62], [4.7, 0.66]], TownKit.TRIM_GOLD, 28)
		Kit.lathe(k, Vector3.ZERO, [[2.64, 1.1], [2.52, 1.3], [2.36, 1.2]], TownKit.TRIM_GOLD, 24))
	k.of(TownKit.MAGIC, func() -> void:
		Kit.ring(k, Vector3(0, 1.08, 0), 0.0, 1.2, Color("f4fffb"), Color("b8fff2"), 20)
		Kit.ring(k, Vector3(0, 1.08, 0), 1.2, 2.3, Color("b8fff2"), aqua, 20)
		Kit.ring(k, Vector3(0, 2.17, 0), 0.0, 0.88, Color("f4fffb"), aqua, 12))
	# The water falls from the upper bowl in arcs.
	Kit.arcs(k, Vector3.ZERO, 0.9, 2.18, 1.5, 1.1, 12, 0.06)
	k.of(TownKit.PAINT, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[0.3, 1.0], [0.24, 1.5], [0.4, 1.9], [0.95, 2.1], [0.98, 2.18], [0.8, 2.16]], white, 14))
	# The healing drop over it, a leaf of light either side.
	k.of(TownKit.CRYSTAL, func() -> void: Kit.lathe(k, Vector3(0, 2.35, 0), [[0.0, 0.0], [0.42, 0.3], [0.46, 0.52], [0.3, 0.92], [0.0, 1.5]], Color("35d8c4"), 8, Color("d8fff6"), true))
	k.light(Vector3(0, 2.9, 0), aqua, 1.7)
	# Eight columns.
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var p := Vector3(cos(a) * 3.95, 0.64, sin(a) * 3.95)
		k.of(TownKit.PAINT, func() -> void: Kit.lathe(k, p, [[0.42, 0.0], [0.42, 0.16], [0.27, 0.3], [0.25, 1.8], [0.22, 3.1], [0.4, 3.35], [0.4, 3.45]], shade, 9, white))
		k.of(TownKit.GOLD, func() -> void:
			Kit.lathe(k, p, [[0.3, 0.28], [0.34, 0.36], [0.28, 0.44]], TownKit.TRIM_GOLD, 9)
			Kit.lathe(k, p, [[0.23, 3.0], [0.33, 3.08], [0.42, 3.36]], TownKit.TRIM_GOLD, 9))
	# Flowers in the outer steps.
	for i in 14:
		var a := PI * 0.5 + TAU * (i + 0.5) / 14.0
		if absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.45:
			continue
		Kit.cushion(k, Vector3(cos(a) * 5.0, 0.42, sin(a) * 5.0), Vector3(1.3, 0.6, 0.9), [Color("fff7ff"), Color("9ee8ff"), Color("ffc8ec")], 6, 0.2, i, Color("7fd89a"))
	for s: float in [-1.0, 1.0]:
		k.of(TownKit.PAINT, func() -> void: Kit.lathe(k, Vector3(s * 2.0, 0.2, 5.1), [[0.3, 0.0], [0.2, 0.2], [0.2, 0.7], [0.34, 0.9]], shade, 8, white))
		k.crystal(Vector3(s * 2.0, 1.08, 5.1), 0.26, 0.95, aqua, UP, 6)
		k.light(Vector3(s * 2.0, 1.5, 5.1), aqua, 0.8)


## The dome on its ring, the wings over the way in.
static func spring_top(k: TownKit) -> void:
	var white := Color("fbfaff")
	var shade := Color("c4e2ee")
	var aqua := Color("6ff0e4")
	k.of(TownKit.PAINT, func() -> void:
		Kit.lathe(k, Vector3(0, 4.05, 0), [[3.5, 0.0], [4.35, 0.0], [4.4, 0.3], [4.6, 0.42], [4.6, 0.6], [4.2, 0.66]], shade, 24, white)
		Kit.lathe(k, Vector3(0, 4.7, 0), [[4.2, 0.0], [4.12, 0.7], [3.65, 1.7], [2.7, 2.6], [1.5, 3.15], [0.9, 3.25]], Color("7fcdea"), 24, white)
		Kit.lathe(k, Vector3(0, 7.9, 0), [[0.95, 0.0], [0.7, 0.12], [0.62, 0.9], [0.85, 1.0]], shade, 10, white))
	k.of(TownKit.GOLD, func() -> void:
		Kit.lathe(k, Vector3(0, 4.05, 0), [[4.6, 0.4], [4.7, 0.5], [4.6, 0.62]], TownKit.TRIM_GOLD, 24)
		for i in 8:
			var a := TAU * (i + 0.5) / 8.0
			var out := Vector3(cos(a), 0, sin(a))
			k.tube([out * 4.2 + Vector3(0, 4.72, 0), out * 4.14 + Vector3(0, 5.4, 0), out * 3.68 + Vector3(0, 6.42, 0), out * 2.72 + Vector3(0, 7.34, 0), out * 1.5 + Vector3(0, 7.9, 0), out * 0.9 + Vector3(0, 8.0, 0)], [0.1, 0.09, 0.08, 0.07, 0.06, 0.05], TownKit.TRIM_GOLD, 5)
			k.ball(out * 4.4 + Vector3(0, 4.85, 0), Vector3.ONE * 0.34, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 7, 5)
		Kit.lathe(k, Vector3(0, 8.9, 0), [[0.9, 0.0], [0.7, 0.3], [0.3, 0.7], [0.12, 1.1]], TownKit.TRIM_GOLD, 10))
	k.shard(Vector3(0, 10.7, 0), 0.42, 1.6, aqua)
	k.light(Vector3(0, 10.7, 0), aqua, 1.4)
	k.light(Vector3(0, 8.4, 0), aqua, 0.9)
	# The wings: three rows of long feathers from a gem.
	for s: float in [-1.0, 1.0]:
		for row in 3:
			var many: int = [9, 7, 5][row]
			for i in many:
				var f := float(i) / (many - 1)
				var a := lerpf(-0.42, 1.22, f)
				var root := Vector3(s * (0.35 + 1.15 * f), 5.05 + 0.75 * f - 0.05 * row, 4.72 + 0.07 * row)
				var along := Vector3(s * cos(a), sin(a), 0.1).normalized()
				var long: float = [2.2, 1.55, 0.95][row] * (0.62 + 0.5 * sin(PI * (0.25 + 0.6 * f)))
				k.kind = TownKit.PAINT
				Kit.leaf(k, root, Vector3(0, 0, 1), along, long, 0.42, [Color("bfeaf2"), Color("e2f6fb"), Color("ffffff")][row], Color("ffffff"))
	k.of(TownKit.GOLD, func() -> void: Kit.medal(k, Vector3(0, 5.2, 4.86), UP, Kit.star_line(0.95, 8, 0.6), Vector2.ZERO, 0.2, TownKit.TRIM_GOLD, Color("fff0b0")))
	k.shard(Vector3(0, 5.2, 5.05), 0.36, 1.15, aqua)
	k.light(Vector3(0, 5.2, 5.2), aqua, 1.0)
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 4.38, 4.6), Vector3(2.8, 0.56, 0.12), Color("2a9aa8"), UP, 0.08))
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [-0.3, 0.3]:
			k.box(Vector3(0, 4.38 + y, 4.62), Vector3(2.94, 0.07, 0.16), TownKit.TRIM_GOLD))
	# Garlands between the columns, open in front.
	for i in 8:
		if i == 1:
			continue
		var a := TAU * (i + 0.5) / 8.0
		var b := TAU * (i + 1.5) / 8.0
		Kit.garland(k, Vector3(cos(a) * 3.95, 3.95, sin(a) * 3.95), Vector3(cos(b) * 3.95, 3.95, sin(b) * 3.95), 0.55, [Color("fff7ff"), Color("9ee8ff"), Color("ffc8ec")], 0.17, 7)


# --- The vault --------------------------------------------------------------------------------

static func vault(k: TownKit) -> void:
	var wall := Color("ded4f4")
	var plum: Array = [Color("7a5cd8"), Color("c4a8ff")]
	var gold := TownKit.TRIM_GOLD
	k.tower(Vector3.ZERO, [[5.0, 0.0], [4.9, 0.8]], TownKit.ROCK, TownKit.STONE, 24)
	k.tower(Vector3.ZERO, [[4.75, 0.8], [4.5, 1.2], [4.45, 4.4]], wall, TownKit.STONE, 24)
	k.of(TownKit.PAINT, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[4.9, 0.78], [4.98, 0.86], [4.7, 0.94]], TownKit.MARBLE, 24)
		Kit.lathe(k, Vector3.ZERO, [[4.45, 4.3], [4.95, 4.6], [5.0, 4.9], [4.6, 5.0]], TownKit.MARBLE_LOW, 24, TownKit.MARBLE))
	k.of(TownKit.GOLD, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[4.52, 3.5], [4.62, 3.6], [4.52, 3.7]], gold, 24)
		Kit.lathe(k, Vector3.ZERO, [[4.95, 4.62], [5.06, 4.74], [4.98, 4.86]], gold, 24))
	# Stout buttresses, a gold ball on each, a coin between them.
	for i in 8:
		var a := TAU * i / 8.0 + PI / 8.0
		k.on(Vector3(sin(a) * 4.75, 0, cos(a) * 4.75), a, func() -> void:
			k.block(Vector3(0, 1.75, 0), Vector3(0.95, 3.5, 1.1), wall.lightened(0.2), TownKit.STONE, 0.72)
			k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(0, 3.72, 0), Vector3.ONE * 0.6, gold, Color(0, 0, 0, 0), 8, 6)))
		var b := TAU * i / 8.0
		if i > 0:
			Kit.coin(k, Vector3(sin(b) * 4.55, 2.5, cos(b) * 4.55), Basis(Vector3.UP, b), 0.62, 0.08)
	# A crown of gold points round the roof.
	for i in 16:
		var a := TAU * i / 16.0
		var out := Vector3(sin(a), 0, cos(a))
		k.of(TownKit.GOLD, func() -> void: Kit.lathe(k, out * 4.78 + Vector3(0, 4.95, 0), [[0.24, 0.0], [0.3, 0.3], [0.0, 1.0 if i % 2 else 0.7]], gold, 5, Color("fff0b0"), true))
	k.of(TownKit.SHINGLE, func() -> void: _dome(k, Vector3(0, 4.95, 0), 4.45, 2.9, plum, 24))
	k.of(TownKit.GOLD, func() -> void:
		for i in 8:
			var a := TAU * i / 8.0 + PI / 8.0
			var out := Vector3(sin(a), 0, cos(a))
			var pts := []
			for j in 7:
				var b := PI * 0.5 * j / 6.5
				pts.append(out * 4.47 * cos(b) + Vector3(0, 4.97 + 2.92 * sin(b), 0))
			k.tube(pts, [0.1, 0.1, 0.09, 0.08, 0.07, 0.06, 0.05], gold, 5)
		Kit.lathe(k, Vector3(0, 7.75, 0), [[0.95, 0.0], [1.0, 0.16], [0.5, 0.36], [0.4, 0.7], [0.62, 0.85], [0.3, 0.95]], gold, 12))
	# The great round door.
	k.on(Vector3(0, 2.35, 4.4), 0.0, func() -> void:
		var facing := Basis(Vector3.RIGHT, PI * 0.5)
		k.of(TownKit.PAINT, func() -> void: Kit.lathe(k, Vector3.ZERO, [[2.3, -0.4], [2.3, 0.3], [2.05, 0.46], [1.84, 0.4], [1.8, 0.1]], Color("6a5aa0"), 24, Color("9a8ad0"), false, facing))
		k.of(TownKit.GOLD, func() -> void:
			Kit.lathe(k, Vector3.ZERO, [[2.32, 0.2], [2.4, 0.3], [2.26, 0.4]], gold, 24, Color(0, 0, 0, 0), false, facing)
			Kit.lathe(k, Vector3.ZERO, [[1.78, 0.16], [1.74, 0.44], [1.45, 0.5], [1.38, 0.36], [0.95, 0.36], [0.88, 0.52], [0.6, 0.58], [0.0, 0.62]], Color("e8a93c"), 24, Color("ffe08a"), false, facing)
			for i in 12:
				var a := TAU * i / 12.0
				k.ball(Vector3(sin(a) * 1.6, cos(a) * 1.6, 0.5), Vector3.ONE * 0.22, Color("fff0b0"), gold, 6, 4)
			# The wheel that opens it.
			for i in 5:
				var a := TAU * i / 5.0
				var out := Vector3(sin(a), cos(a), 0)
				k.tube([Vector3(0, 0, 0.72), out * 1.08 + Vector3(0, 0, 0.78)], [0.09, 0.07], Color("fff0b0"), 5)
				k.ball(out * 1.14 + Vector3(0, 0, 0.78), Vector3.ONE * 0.26, Color("fff0b0"), gold, 7, 5)
			k.ball(Vector3(0, 0, 0.72), Vector3(0.5, 0.5, 0.4), Color("fff0b0"), gold, 9, 6))
		k.of(TownKit.CRYSTAL, func() -> void: k.ball(Vector3(0, 0, 0.92), Vector3(0.3, 0.3, 0.16), Color("d8a8ff"), Color("8a4fe8"), 6, 4)))
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 0.12, 5.35), Vector3(4.2, 0.24, 1.3), TownKit.MARBLE.darkened(0.06))
		k.box(Vector3(0, 0.34, 5.1), Vector3(3.4, 0.22, 1.0), TownKit.MARBLE))
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 4.76, 5.06), Vector3(2.9, 0.62, 0.12), Color("5a3fb0"), UP, 0.08))
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [-0.33, 0.33]:
			k.box(Vector3(0, 4.76 + y, 5.08), Vector3(3.04, 0.08, 0.16), gold))
	# Banners, and open chests spilling their gold.
	for s: float in [-1.0, 1.0]:
		var a := s * PI / 4.0
		k.banner(Vector3(sin(a) * 5.0, 4.4, cos(a) * 5.0), Basis(Vector3.UP, a), 1.1, 2.9, Color("6a45c8"))
		Kit.coin(k, Vector3(sin(a) * 5.06, 3.4, cos(a) * 5.06), Basis(Vector3.UP, a), 0.34, 0.05)
		k.on(Vector3(s * 2.75, 0, 5.75), s * -0.5, func() -> void: _chest(k, int(s) + 2))


## The coin on the vault's roof and the star on the reward shop's (they turn, heart.gd).
static func vault_coin(k: TownKit) -> void:
	Kit.coin(k, Vector3.ZERO, UP, 1.35, 0.18)


static func reward_star(k: TownKit) -> void:
	Kit.star(k, Vector3.ZERO, UP, 1.45, Color("ffd35c"), TownKit.MAGIC)


## A shingled dome over `centre`, `r` wide and `h` high.
static func _dome(k: TownKit, centre: Vector3, r: float, h: float, cols: Array, sides: int) -> void:
	var rows := 6
	var base := k.v.size()
	for j in rows + 1:
		var b := PI * 0.5 * j / rows
		for i in sides + 1:
			var a := TAU * i / sides
			var out := Vector3(sin(a), 0, cos(a))
			k._p(centre + out * r * cos(b) + Vector3(0, h * sin(b), 0), out * cos(b) + Vector3(0, sin(b) * r / h, 0), (cols[0] as Color).lerp(cols[1], float(j) / rows), Vector2(roundf(TAU * r / 0.62) * i / sides, -h * 1.4 * float(j) / rows / 0.5 + 20.0))
	for j in rows:
		for i in sides:
			var q := base + j * (sides + 1) + i
			k._face(q, q + sides + 1, q + sides + 2, q + 1)


## An open chest full of coins and jewels.
static func _chest(k: TownKit, seed_value: int) -> void:
	var wood := Color("a8683c")
	k.block(Vector3(0, 0.36, 0), Vector3(1.5, 0.72, 0.95), wood, TownKit.WOOD)
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 1.0, -0.56), Vector3(1.5, 0.75, 0.3), wood.lightened(0.08), Basis(Vector3.RIGHT, -0.35)))
	k.of(TownKit.GOLD, func() -> void:
		for x in [-0.66, 0.0, 0.66]:
			k.box(Vector3(x, 0.37, 0.02), Vector3(0.12, 0.76, 0.98), TownKit.TRIM_GOLD)
		k.ball(Vector3(0, 0.74, 0), Vector3(1.36, 0.62, 0.84), Color("ffe08a"), Color("e8a93c"), 9, 5, UP, 0.12, 1.0)
		for i in 9:
			var a := i * 2.4 + seed_value
			var p := Vector3(cos(a) * (0.4 + 0.07 * i), 0.96 - 0.02 * i if i < 5 else 0.05, sin(a) * 0.26 if i < 5 else 0.62 + 0.05 * i)
			Kit.lathe(k, p, [[0.15, -0.03], [0.15, 0.03], [0.0, 0.04]], TownKit.TRIM_GOLD, 7, Color("fff0b0"), true, Basis(Vector3(cos(a), 0, sin(a)), 0.5 if i < 5 else 0.12)))
	k.crystal(Vector3(-0.3, 0.9, 0.1), 0.13, 0.42, Color("ff5f8e"), Basis(Vector3.BACK, 0.3), 5)
	k.crystal(Vector3(0.32, 0.92, 0.05), 0.12, 0.38, Color("4fd8ff"), Basis(Vector3.BACK, -0.35), 5)


# --- The reward shop --------------------------------------------------------------------------

static func reward(k: TownKit) -> void:
	var pink := Color("ffb0d0")
	var cream := Color("fff3ea")
	var ribbon := Color("ffd35c")
	var mint := Color("8fe8d2")
	var w := 7.0
	# A box of candy stripes, wrapped in gold ribbon.
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 0.18, 0), Vector3(w + 0.7, 0.36, w + 0.7), TownKit.MARBLE)
		for f in 4:
			var turn := Basis(Vector3.UP, f * PI * 0.5)
			var n := 11
			for i in n:
				var x0 := w * (float(i) / n - 0.5)
				var x1 := w * (float(i + 1) / n - 0.5)
				var col := pink if i % 2 == 0 else cream
				k.quad(turn * Vector3(x0, 4.5, w * 0.5), turn * Vector3(x1, 4.5, w * 0.5), turn * Vector3(x1, 0.3, w * 0.5), turn * Vector3(x0, 0.3, w * 0.5), col, col.darkened(0.08)))
	k.of(TownKit.GOLD, func() -> void:
		for f in 4:
			var turn := Basis(Vector3.UP, f * PI * 0.5)
			if f > 0:
				k.box(turn * Vector3(0, 2.4, w * 0.5 + 0.04), Vector3(1.1, 4.3, 0.1), ribbon, turn)
			k.box(turn * Vector3(0, 0.42, w * 0.5 + 0.05), Vector3(w + 0.2, 0.18, 0.12), ribbon, turn))
	# The lid.
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 4.95, 0), Vector3(w + 0.9, 1.0, w + 0.9), Color("ff6fa6"), UP, 0.1)
		k.box(Vector3(0, 5.5, 0), Vector3(w + 0.5, 0.14, w + 0.5), Color("ff8fbb"), UP, 0.1))
	k.of(TownKit.GOLD, func() -> void:
		for y in [4.48, 5.42]:
			for f in 4:
				var turn := Basis(Vector3.UP, f * PI * 0.5)
				k.box(turn * Vector3(0, y, w * 0.5 + 0.46), Vector3(w + 1.0, 0.13, 0.1), ribbon, turn)
		for f in 4:
			var turn := Basis(Vector3.UP, f * PI * 0.5)
			k.box(turn * Vector3(0, 4.95, w * 0.5 + 0.47), Vector3(1.2, 1.0, 0.1), ribbon, turn)
			k.box(turn * Vector3(0, 5.6, w * 0.25 + 0.1), Vector3(1.2, 0.09, w * 0.5 + 0.2), ribbon, turn))
	# The bow, and the star over it.
	for f in 4:
		var big := f % 2 == 0
		var turn := Basis(Vector3.UP, f * PI * 0.5) * Basis(Vector3.BACK, 0.42 if big else 0.2)
		var foot := Vector3(0, 6.1, 0)
		k.of(TownKit.PAINT, func() -> void:
			Kit.medal(k, foot, turn, _loop(3.2 if big else 2.5, 2.3 if big else 1.7), Vector2(1.7 if big else 1.3, 0.0), 0.5, Color("ffcf56"), Color("fff0b4"), 0.2)
			Kit.medal(k, foot + turn * Vector3(0.85 if big else 0.7, 0, 0), turn, _loop(1.6 if big else 1.2, 1.0 if big else 0.75), Vector2(0.9, 0.0), 0.62, Color("e89a34"), Color("f0ac42"), 0.38))
	k.of(TownKit.PAINT, func() -> void:
		# Its tails, down over the lid.
		for s: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				k.quad(Vector3(s * 0.3, 6.2, z * 0.4), Vector3(s * 1.2, 6.2, z * 0.2), Vector3(s * 2.8, 5.66, z * 2.6), Vector3(s * 1.7, 5.66, z * 3.2), ribbon.lightened(0.15), ribbon))
	k.of(TownKit.PAINT, func() -> void: k.ball(Vector3(0, 6.2, 0), Vector3(1.4, 1.25, 1.4), Color("fff0b0"), ribbon, 10, 6))
	k.of(TownKit.PAINT, func() -> void: k.post(Vector3(0, 6.6, 0), Vector3(0, 8.0, 0), 0.1, 0.07, cream, 6))
	k.light(Vector3(0, 9.3, 0), Color("ffe08a"), 1.8)
	# Little stars dotted over the lid.
	for f in 4:
		var turn := Basis(Vector3.UP, f * PI * 0.5)
		for x in [-3.2, -2.3, 2.3, 3.2]:
			Kit.star(k, turn * Vector3(x, 4.95, w * 0.5 + 0.47), turn, 0.28, cream, TownKit.PAINT)
	# The name board on the lid.
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 4.95, w * 0.5 + 0.56), Vector3(3.4, 0.86, 0.08), Color("fffaf4"), UP, 0.04))
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [-0.43, 0.43]:
			k.box(Vector3(0, 4.95 + y, w * 0.5 + 0.58), Vector3(3.5, 0.08, 0.12), ribbon)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(s * 1.72, 4.95, w * 0.5 + 0.58), Vector3(0.08, 0.9, 0.12), ribbon))
	# The shop front: a mint door between two round windows full of prizes, candy canes.
	k.door(Vector3(0, 0.36, w * 0.5 + 0.06), UP, 1.5, 2.3, Color("4fc4b0"), ribbon, cream)
	Kit.star(k, Vector3(0, 2.05, w * 0.5 + 0.16), UP, 0.3)
	for s: float in [-1.0, 1.0]:
		var at := Vector3(s * 2.25, 1.0, w * 0.5 + 0.06)
		k.window(at, UP, 1.6, 1.9, cream, Color("ffe6a8"))
		k.on(at + Vector3(0, 0.02, 0.22), 0.0, func() -> void:
			gift(k, Vector3(-0.38, 0, 0), 0.42, mint, Color("ff6fa6"))
			gift(k, Vector3(0.12, 0, 0.02), 0.34, Color("c39bff"), ribbon)
			k.of(TownKit.PAINT, func() -> void: k.ball(Vector3(0.52, 0.2, 0), Vector3.ONE * 0.4, Color("ff9f6e"), Color("e8703a"), 7, 5)))
		_cane(k, Vector3(s * 1.16, 0.36, w * 0.5 + 0.62), 2.9, s)
		_cane(k, Vector3(s * 3.45, 0.0, w * 0.5 + 0.75), 3.1, s)
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 0.12, w * 0.5 + 0.85), Vector3(3.0, 0.24, 1.1), TownKit.MARBLE.darkened(0.05)))
	# Presents piled up either side, and balloons on them.
	gift(k, Vector3(-4.3, 0, 3.1), 1.15, Color("8fd8ff"), Color("ff6fa6"), 0.3)
	gift(k, Vector3(-4.2, 1.15, 3.0), 0.72, Color("ffe08a"), Color("7a56c8"), 0.8)
	gift(k, Vector3(-4.7, 0, 4.15), 0.66, Color("c39bff"), cream, -0.2)
	gift(k, Vector3(4.4, 0, 3.0), 0.95, mint, ribbon, -0.4)
	gift(k, Vector3(4.5, 0, 4.0), 0.6, Color("ff8fb8"), cream, 0.5)
	for b: Array in [[-4.5, 4.3, 3.2, "ff7fae"], [-4.0, 5.0, 2.8, "8fd8ff"], [-4.9, 3.6, 2.7, "ffd35c"], [4.3, 4.0, 3.1, "c39bff"], [4.8, 4.7, 2.8, "8fe8d2"]]:
		_balloon(k, Vector3(b[0], b[1], b[2]), Color(String(b[3])))


## The striped awning over the shop's front.
static func reward_awning(k: TownKit) -> void:
	var n := 12
	var w := 6.6
	k.of(TownKit.PAINT, func() -> void:
		for i in n:
			var x0 := w * (float(i) / n - 0.5)
			var x1 := w * (float(i + 1) / n - 0.5)
			var col := Color("ff6fa6") if i % 2 == 0 else Color("fffaf4")
			k.quad(Vector3(x0, 4.05, 3.55), Vector3(x1, 4.05, 3.55), Vector3(x1, 3.3, 5.0), Vector3(x0, 3.3, 5.0), col, col.lightened(0.1))
			var mid := (x0 + x1) * 0.5
			k.quad(Vector3(x0, 3.3, 5.0), Vector3(x1, 3.3, 5.0), Vector3(x1, 3.05, 5.0), Vector3(x0, 3.05, 5.0), col, col.darkened(0.06))
			k.tri(Vector3(x0, 3.05, 5.0), Vector3(x1, 3.05, 5.0), Vector3(mid, 2.82, 5.0), col, col, col.darkened(0.08)))
	k.of(TownKit.GOLD, func() -> void:
		k.post(Vector3(-w * 0.5, 3.32, 5.0), Vector3(w * 0.5, 3.32, 5.0), 0.05, 0.05, TownKit.TRIM_GOLD, 5)
		for i in 3:
			Kit.star(k, Vector3((i - 1) * 2.2, 4.42, 3.7 + 0.3), UP, 0.34))


## The outline of one loop of a bow, `long` out from its knot and `high`.
static func _loop(long: float, high: float) -> Array:
	var out := []
	for i in 12:
		var a := TAU * i / 12.0
		out.append(Vector2((1.0 - cos(a)) * 0.5 * long, -sin(a) * pow(sin(a * 0.5), 1.2) * high * 0.5))
	return out


## A wrapped present, `s` wide.
static func gift(k: TownKit, foot: Vector3, s: float, col: Color, band: Color, yaw := 0.0) -> void:
	k.on(foot, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.box(Vector3(0, s * 0.42, 0), Vector3(s, s * 0.84, s), col)
			k.box(Vector3(0, s * 0.88, 0), Vector3(s * 1.08, s * 0.2, s * 1.08), col.lightened(0.12))
			k.box(Vector3(0, s * 0.5, 0), Vector3(s * 0.2, s * 0.98, s * 1.1), band, UP, 0.08)
			k.box(Vector3(0, s * 0.5, 0), Vector3(s * 1.1, s * 0.98, s * 0.2), band, UP, 0.08)
			for t: float in [-1.0, 1.0]:
				k.ball(Vector3(t * s * 0.2, s * 1.12, 0), Vector3(s * 0.42, s * 0.28, s * 0.24), band.lightened(0.1), band, 6, 4, Basis(Vector3.BACK, t * 0.5))))


## A candy cane as a post, red and white in turns.
static func _cane(k: TownKit, foot: Vector3, h: float, side: float) -> void:
	var pts := []
	for i in 9:
		pts.append(foot + Vector3(0, (h - 0.4) * i / 8.0, 0))
	for i in 5:
		var a := PI * (i + 1) / 5.0
		pts.append(foot + Vector3(-side * 0.32 * (1.0 - cos(a)), h - 0.4 + 0.36 * sin(a), 0))
	k.of(TownKit.PAINT, func() -> void:
		for i in pts.size() - 1:
			k.tube([pts[i], pts[i + 1]], [0.13, 0.13], Color("ff5f8e") if i % 2 == 0 else Color("fffaf4"), 7))


static func _balloon(k: TownKit, at: Vector3, col: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		var was := k.sway
		k.sway = 1.4
		k.ball(at, Vector3(0.95, 1.12, 0.95), col.lightened(0.18), col.darkened(0.06), 9, 7)
		k.tri(at + Vector3(-0.1, -0.68, 0), at + Vector3(0.1, -0.68, 0), at + Vector3(0, -0.5, 0), col, col, col)
		k.sway = 0.5
		k.post(at + Vector3(0, -0.6, 0), Vector3(at.x * 0.98, 1.2, at.z), 0.014, 0.014, TownKit.IVORY, 3)
		k.sway = was)
