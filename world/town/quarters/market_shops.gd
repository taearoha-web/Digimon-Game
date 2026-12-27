extends RefCounted
## The market's six shops. Each has a body (the house, seen from far) and a front (what is
## worth seeing from near: door, awning, sign, goods), both drawn standing at the shop's
## place in TownPlan, the front wall at z 3.8, the street beyond it.

const M := preload("res://world/town/quarters/market_kit.gd")
const FRONT := 3.8


# --- ร้านค้า: the general store -----------------------------------------------------------------

## A gabled house over a jetty, a round turret with a witch's hat at its street corner.
static func store_body(k: TownKit) -> void:
	var red: Array = TownKit.ROOFS.rose
	k.block(Vector3(0, 0.25, 0), Vector3(9.9, 0.5, 7.8), TownKit.ROCK.lightened(0.1))
	k.block(Vector3(0, 1.95, -0.1), Vector3(9.6, 3.1, 7.6), TownKit.IVORY)
	M.band(k, Vector3(0.6, 3.5, 0.05), 8.6, 7.9, M.WOOD)
	# The jettied floor, its half timber on the street and on the side that shows.
	k.block(Vector3(1.0, 5.1, 0.05), Vector3(7.6, 3.0, 7.9), TownKit.CREAM.lightened(0.25), TownKit.PAINT)
	M.timber(k, Vector3(1.0, 3.62, 4.0), 7.6, 2.95, 4)
	for x: float in [-1.2, 1.0, 3.2]:
		M.pane(k, Vector3(x, 4.35, 4.03), 0.0, 1.0, 1.6)
	for z: float in [-1.8, 1.6]:
		M.pane(k, Vector3(4.8, 4.35, z), PI * 0.5, 0.9, 1.5)
	M.pane(k, Vector3(1.0, 4.3, -3.95), PI, 1.0, 1.6)
	M.pane(k, Vector3(-1.4, 1.2, -3.95), PI, 1.0, 1.6)
	k.gable_wall(Vector3(1.0, 6.6, 0), 7.6, 4.6, 4.0, TownKit.CREAM.lightened(0.25))
	k.gable_wall(Vector3(1.0, 6.6, 0), 7.6, 4.6, -3.9, TownKit.CREAM)
	k.of(TownKit.PAINT, func() -> void:
		M.beam(k, Vector3(1.0, 6.6, 4.0), Vector3(1.0, 9.6, 4.0), 0.22, M.WOOD)
		for s: float in [-1.0, 1.0]:
			M.beam(k, Vector3(1.0 + s * 2.6, 6.7, 4.0), Vector3(1.0 + s * 0.15, 8.4, 4.0), 0.18, M.WOOD))
	M.porthole(k, Vector3(1.0, 7.9, 4.1), 0.0, 0.62, TownKit.TRIM_GOLD, TownKit.WARM_LIGHT)
	M.gable(k, Vector3(1.0, 6.45, 0.05), 7.6, 7.9, 4.8, red)
	M.dormer(k, Vector3(3.9, 7.5, 0.6), PI * 0.5, 1.5, 1.3, 1.6, TownKit.CREAM.lightened(0.25), red)
	M.chimney(k, Vector3(3.2, 7.6, -2.2), 0.9, 3.6, Color("c98a78"))
	# The turret.
	k.tower(Vector3(-3.7, 0, 2.2), [[2.0, 0.0], [1.85, 0.6], [1.75, 5.7], [2.1, 6.3], [2.1, 8.3]], TownKit.IVORY, TownKit.STONE, 14)
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(Vector3(-3.7, 0, 2.2), [[1.85, 3.45], [1.98, 3.55], [1.83, 3.68]], TownKit.TRIM_GOLD, 14)
		k.lathe(Vector3(-3.7, 0, 2.2), [[2.1, 6.3], [2.2, 6.4], [2.1, 6.5]], TownKit.TRIM_GOLD, 14))
	for a: float in [-0.75, 0.15]:
		k.on(Vector3(-3.7, 0, 2.2), a, func() -> void:
			M.pane(k, Vector3(0, 4.3, 1.72), 0.0, 0.8, 1.3)
			M.pane(k, Vector3(0, 6.75, 2.08), 0.0, 0.7, 1.1))
	M.pane(k, Vector3(-5.65, 1.3, 2.2), -PI * 0.5, 0.9, 1.5)
	k.hat(Vector3(-3.7, 8.2, 2.2), 2.65, 5.2, TownKit.ROOFS.teal, 0.7, 2.6, 14)


static func store_front(k: TownKit) -> void:
	M.door(k, Vector3(0, 0.5, FRONT - 0.05), 0.0, 1.5, 2.4, Color("3f9d94"))
	k.of(TownKit.STONE, func() -> void: k.box(Vector3(0, 0.12, FRONT + 0.6), Vector3(2.4, 0.24, 0.9), TownKit.MARBLE_LOW))
	# The bay window with its shelves of wares.
	k.block(Vector3(3.05, 1.0, FRONT + 0.2), Vector3(3.0, 1.0, 0.8), Color("3f9d94"), TownKit.PAINT)
	k.of(TownKit.WINDOW, func() -> void: k.quad(Vector3(1.6, 3.1, FRONT + 0.55), Vector3(4.5, 3.1, FRONT + 0.55), Vector3(4.5, 1.5, FRONT + 0.55), Vector3(1.6, 1.5, FRONT + 0.55), Color("ffe9b0"), Color("ffc66e")))
	k.of(TownKit.PAINT, func() -> void:
		for i in 4:
			k.box(Vector3(1.6 + i * 0.967, 2.3, FRONT + 0.58), Vector3(0.09, 1.65, 0.1), Color("2f7d78"))
		k.box(Vector3(3.05, 2.28, FRONT + 0.58), Vector3(2.9, 0.07, 0.1), Color("2f7d78"))
		k.box(Vector3(3.05, 1.52, FRONT + 0.62), Vector3(3.2, 0.12, 0.3), Color("ffe9c4"))
		for i in 6:
			var col: Color = M.RAINBOW[i]
			var x := 1.9 + i * 0.46
			k.lathe(Vector3(x, 1.58, FRONT + 0.7), [[0.13, 0.0], [0.17, 0.12], [0.06, 0.28], [0.08, 0.36]], col, 6, col.lightened(0.3)))
	M.awning(k, Vector3(1.35, 3.95, FRONT + 0.15), 0.0, 6.9, 1.5, 0.75, Color("f0556a"), Color("fff3e2"), 13)
	M.board(k, Vector3(1.35, 4.0, FRONT + 1.25), 3.6, 0.82, Color("7a3a5a"))
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.post(Vector3(1.35 + s * 1.5, 3.7, FRONT + 1.2), Vector3(1.35 + s * 1.5, 3.95, FRONT + 0.2), 0.045, 0.045, M.IRON, 4))
	for x: float in [-1.2, 1.0, 3.2]:
		M.flower_box(k, Vector3(x, 4.33, 4.05), 0.0, 1.3, [M.PETALS[0], M.PETALS[1], M.PETALS[2]], Color("3f9d94"), x)
	# A purse as big as a man, its coins falling out.
	M.arm(k, Vector3(-1.75, 5.7, FRONT), 1.7, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3(0, -1.75, 0), [[0.0, 0.0], [0.5, 0.05], [0.72, 0.45], [0.56, 0.95], [0.24, 1.22], [0.42, 1.55]], Color("b8543f"), 10, Color("f08a5a")))
		k.of(TownKit.GOLD, func() -> void:
			k.lathe(Vector3(0, -0.62, 0), [[0.26, 0.0], [0.33, 0.07], [0.26, 0.14]], TownKit.TRIM_GOLD, 10)
			for s: float in [-1.0, 1.0]:
				M.disc(k, Vector3(0, -1.2, s * 0.68), Basis(Vector3.UP, 0.0 if s > 0.0 else PI), 0.34, TownKit.TRIM_GOLD.lightened(0.3), TownKit.TRIM_GOLD, 10)))
	M.fruit_stand(k, Vector3(2.9, 0, FRONT + 1.25), 0.0, [Color("ff5a4e"), Color("ffb43c"), Color("8fd64f")])
	k.barrel(Vector3(-1.55, 0, FRONT + 0.55), 0.42, 0.95, M.WOOD)
	M.cat(k, Vector3(-1.55, 0.95, FRONT + 0.55), 0.5, Color("f0a050"))
	M.sack(k, Vector3(-2.3, 0, FRONT + 0.95), 1.0, Color("ead6a8"), Color("ffcf6a"))
	M.sack(k, Vector3(-2.95, 0, FRONT + 1.0), 0.85, Color("ead6a8"), Color("d2643c"))
	M.vine(k, Vector3(-4.6, 0.3, 4.1), Vector3(-4.4, 5.4, 3.95), -0.35, 1.5, [M.PETALS[1], M.PETALS[0]], 60, 2.0)
	M.pot(k, Vector3(5.0, 0, FRONT + 0.5), 0.42, [M.PETALS[2], M.PETALS[3]])
	M.paper(k, Vector3(-0.95, 3.5, FRONT + 1.2), 0.75, M.RAINBOW[0], 0, true)
	M.paper(k, Vector3(1.1, 3.5, FRONT + 1.2), 0.75, M.RAINBOW[1], 0, true)


# --- โรงตีเหล็ก: the smithy ---------------------------------------------------------------------

## A long dark hall, its roof's eave to the street, and a great bottle kiln that smokes.
static func forge_body(k: TownKit) -> void:
	var stone := Color("8078a0")
	var ember: Array = [Color("d2452f"), Color("ff9a52")]
	k.block(Vector3(0, 0.35, 0), Vector3(10.0, 0.7, 7.8), stone.darkened(0.3))
	k.block(Vector3(0, 2.4, -0.1), Vector3(9.6, 3.6, 7.6), stone, TownKit.STONE, 0.98)
	for x: float in [-4.7, 4.7]:
		k.block(Vector3(x, 1.7, FRONT - 0.1), Vector3(1.0, 3.4, 1.0), stone.darkened(0.12), TownKit.STONE, 0.8)
		k.of(TownKit.GOLD, func() -> void: k.box(Vector3(x, 3.5, FRONT - 0.1), Vector3(0.95, 0.2, 0.95), Color("e88a4a")))
	M.band(k, Vector3(0, 4.25, 0), 9.9, 7.8, Color("6b3a3a"))
	k.on(Vector3(0, 4.35, 0), PI * 0.5, func() -> void: M.gable(k, Vector3.ZERO, 7.6, 9.4, 4.4, ember, Color("ffb45a"), 0.36, 0.6))
	for s: float in [-1.0, 1.0]:
		k.on(Vector3(0, 4.35, 0), s * PI * 0.5, func() -> void: k.gable_wall(Vector3.ZERO, 7.6, 4.2, 4.65, Color("8a4a42")))
		k.on(Vector3(s * 4.8, 1.3, -0.4), s * PI * 0.5, func() -> void: M.pane(k, Vector3.ZERO, 0.0, 1.2, 1.7, M.IRON, Color("ff9a4a")))
	M.dormer(k, Vector3(-2.6, 5.3, 2.75), 0.0, 1.8, 1.4, 2.2, Color("a05848"), ember, M.IRON)
	M.pane(k, Vector3(-1.6, 1.4, -3.92), PI, 1.2, 1.7, M.IRON, Color("ff9a4a"))
	# The kiln: a bottle of dark brick, hooped with copper, fire in its mouth.
	var kiln := Vector3(2.5, 0, -0.9)
	k.tower(kiln, [[2.7, 0.0], [2.6, 4.6], [2.3, 6.4], [1.45, 8.6], [1.05, 10.6], [1.3, 11.1], [1.3, 11.6]], Color("9a6a78"), TownKit.STONE, 12, Color("c98a80"))
	k.of(TownKit.GOLD, func() -> void:
		for ring: Vector2 in [Vector2(2.4, 6.1), Vector2(1.45, 8.6), Vector2(1.32, 11.1)]:
			k.lathe(kiln, [[ring.x, ring.y - 0.12], [ring.x + 0.12, ring.y], [ring.x - 0.05, ring.y + 0.14]], Color("ff9f4f"), 12))
	k.of(TownKit.MAGIC, func() -> void: k.lathe(kiln, [[1.28, 11.62], [0.7, 11.9], [0.0, 12.2]], Color("ff7a2e"), 9, Color("ffe27a")))
	for a: float in [-0.5, 0.45]:
		k.on(kiln, a, func() -> void: M.porthole(k, Vector3(0, 7.35, 1.98), 0.0, 0.42, Color("ffb45a"), Color("ff8a3c"), true, 10))
	M.puffs(k, kiln + Vector3(0.2, 12.9, 0), 1.25, 5, Color("fff2ea"))
	k.light(kiln + Vector3(0, 12.0, 0), Color("ff8a3c"), 2.2)


static func forge_front(k: TownKit) -> void:
	var stone := Color("8078a0")
	M.door(k, Vector3(-1.5, 0.35, FRONT - 0.05), 0.0, 1.7, 2.5, Color("8a4238"), M.IRON_LIGHT)
	# The furnace's mouth: a deep glow in a ring of heavy stones, coals on its hearth.
	k.of(TownKit.MAGIC, func() -> void:
		k.panel(Vector3(2.6, 0.75, FRONT + 0.02), Basis.IDENTITY, 2.5, 2.7, Color("ff6a2c"), Color("ffd45e"))
		for i in 3:
			var x := 1.95 + i * 0.65
			k.tri(Vector3(x, 1.9 + 0.45 * (i % 2), FRONT + 0.12), Vector3(x + 0.42, 0.95, FRONT + 0.16), Vector3(x - 0.42, 0.95, FRONT + 0.16), Color("ffb03c"), Color("fff0a0"), Color("fff0a0"))
		for i in 7:
			k.ball(Vector3(1.75 + i * 0.29, 0.98 + 0.05 * (i % 2), FRONT + 0.42 + 0.1 * sin(i * 2.0)), Vector3(0.36, 0.26, 0.34), Color("ffb84a"), Color("ff5a24"), 5, 3))
	k.light(Vector3(2.6, 1.7, FRONT + 0.7), Color("ff8a3c"), 2.6)
	k.of(TownKit.PAINT, func() -> void:
		var line := TownKit.arch_line(2.9, 2.95, 9)
		for i in line.size() - 1:
			var p: Vector2 = line[i].lerp(line[i + 1], 0.5)
			var along: Vector2 = line[i + 1] - line[i]
			var long := along.length()
			var parts := maxi(1, int(round(long / 0.62)))
			for j in parts:
				var q: Vector2 = line[i].lerp(line[i + 1], (j + 0.5) / parts) if parts > 1 else p
				k.box(Vector3(2.6 + q.x, 0.7 + q.y, FRONT + 0.14), Vector3(long / parts * 0.94, 0.46, 0.42), stone.lightened(0.16 + 0.08 * sin(i * 5.0 + j * 3.0)), Basis(Vector3(0, 0, 1), along.angle())))
	k.block(Vector3(2.6, 0.42, FRONT + 0.45), Vector3(3.4, 0.84, 0.9), stone.darkened(0.08))
	# The big anvil and hammer over the way in, on a board of iron.
	k.on(Vector3(-0.1, 5.0, FRONT + 0.75), 0.0, func() -> void:
		M.board(k, Vector3(0, 0.12, 0), 3.9, 0.92, Color("4a2c3e"), Color("ffb45a"), 0.24)
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.post(Vector3(s * 1.7, -0.2, -0.1), Vector3(s * 1.7, -0.6, -0.9), 0.07, 0.07, M.IRON, 4))
		_anvil(k, Vector3(0, 0.66, 0), 1.25)
		_hammer(k, Vector3(0.35, 1.72, 0.05), 1.35, Basis(Vector3(0, 0, 1), 0.62)))
	# The hammer over the street.
	M.arm(k, Vector3(-3.6, 4.35, FRONT), 1.8, func() -> void:
		_hammer(k, Vector3(0, -0.75, 0), 1.05, Basis(Vector3(0, 0, 1), 0.5))
		k.of(TownKit.GOLD, func() -> void: M.ring(k, Vector3(0, -0.85, 0), Basis.IDENTITY, 0.95, 0.07, Color("ffb45a"), 14)))
	# The work before the furnace: anvil, quenching tub, blades and shields.
	k.tower(Vector3(4.35, 0, FRONT + 1.15), [[0.4, 0.0], [0.34, 0.55]], M.WOOD, TownKit.WOOD, 8)
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(4.35, 0.55, FRONT + 1.15), [[0.34, 0.0], [0.0, 0.01]], M.WOOD, 8))
	_anvil(k, Vector3(4.35, 0.56, FRONT + 1.15), 0.62)
	k.of(TownKit.MAGIC, func() -> void: k.box(Vector3(4.42, 0.94, FRONT + 1.15), Vector3(0.62, 0.05, 0.09), Color("ff8a3a"), Basis(Vector3.UP, 0.5)))
	k.barrel(Vector3(-4.2, 0, FRONT + 0.95), 0.46, 0.9, Color("7a4a3c"))
	for i in 4:
		_sword(k, Vector3(-4.35 + i * 0.1, 0.62, FRONT + 0.85 + 0.12 * (i % 2)), 1.25, Basis(Vector3(0, 0, 1), -0.32 + i * 0.2), M.RAINBOW[(i * 2) % 7])
	for i in 2:
		var c := Vector3(-3.35, 1.55 + i * 1.35, FRONT + 0.06)
		k.of(TownKit.PAINT, func() -> void: M.disc(k, c + Vector3(0, 0, 0.08), Basis.IDENTITY, 0.5, ([Color("4f9cff"), Color("ff5a5f")][i] as Color).lightened(0.15), [Color("4f9cff"), Color("ff5a5f")][i], 10))
		k.of(TownKit.GOLD, func() -> void:
			M.ring(k, c + Vector3(0, 0, 0.08), Basis.IDENTITY, 0.52, 0.07, TownKit.TRIM_GOLD, 10)
			k.ball(c + Vector3(0, 0, 0.12), Vector3(0.26, 0.26, 0.2), TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 6, 4))
	for i in 5:
		k.of(TownKit.GOLD if i > 2 else TownKit.PAINT, func() -> void:
			k.box(Vector3(0.62 + 0.3 * (i % 3), 0.1 + 0.2 * int(i / 3), FRONT + 0.85), Vector3(0.24, 0.16, 0.56), [M.IRON_LIGHT, Color("ffc85a")][int(i > 2)], Basis.IDENTITY, 0.2, 0.8))
	for x: float in [-2.75, 0.55]:
		M.paper(k, Vector3(x, 3.75, FRONT + 0.5), 0.8, M.RAINBOW[0].lerp(M.RAINBOW[1], 0.4), 1, true)


static func _anvil(k: TownKit, foot: Vector3, s: float) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.box(foot + Vector3(0, 0.08, 0) * s, Vector3(0.95, 0.16, 0.5) * s, M.IRON, Basis.IDENTITY, 0.1, 0.9)
		k.box(foot + Vector3(0, 0.25, 0) * s, Vector3(0.5, 0.2, 0.32) * s, M.IRON.lightened(0.1))
		k.box(foot + Vector3(0.04, 0.47, 0) * s, Vector3(0.98, 0.26, 0.44) * s, M.IRON_LIGHT, Basis.IDENTITY, 0.3)
		k.tube([foot + Vector3(-0.42, 0.49, 0) * s, foot + Vector3(-0.72, 0.53, 0) * s, foot + Vector3(-1.02, 0.6, 0) * s], [0.15 * s, 0.11 * s, 0.02 * s], M.IRON_LIGHT, 6))


static func _hammer(k: TownKit, head: Vector3, s: float, turn: Basis) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.post(head + turn * Vector3(0, 0.3, 0) * s, head + turn * Vector3(0, -1.0, 0) * s, 0.07 * s, 0.09 * s, M.WOOD.lightened(0.1), 6)
		k.box(head, Vector3(0.82, 0.42, 0.42) * s, M.IRON_LIGHT, turn, 0.3))
	k.of(TownKit.GOLD, func() -> void:
		for x: float in [-0.44, 0.44]:
			k.box(head + turn * Vector3(x, 0, 0) * s, Vector3(0.12, 0.5, 0.5) * s, Color("ffc85a"), turn))


## A blade standing in something, its hilt up.
static func _sword(k: TownKit, foot: Vector3, s: float, turn: Basis, grip: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.box(foot + turn * Vector3(0, 0.3, 0) * s, Vector3(0.12, 0.7, 0.03) * s, Color("d5dcf4"), turn)
		k.post(foot + turn * Vector3(0, 0.66, 0) * s, foot + turn * Vector3(0, 0.88, 0) * s, 0.035 * s, 0.035 * s, grip, 4))
	k.of(TownKit.GOLD, func() -> void: k.box(foot + turn * Vector3(0, 0.66, 0) * s, Vector3(0.34, 0.06, 0.08) * s, TownKit.TRIM_GOLD, turn))


# --- ร้านปรุงยา: the alchemist --------------------------------------------------------------------

## A tower of three crooked drums under a drooping hat, and a flask as big as a room.
static func alchemy_body(k: TownKit) -> void:
	var lilac := Color("dccdf6")
	var plum: Array = TownKit.ROOFS.plum
	var green := Color("7df08a")
	k.tower(Vector3(-1.3, 0, 0), [[3.7, 0.0], [3.4, 0.7], [3.1, 3.4], [3.5, 4.1]], lilac, TownKit.STONE, 14)
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(-1.3, 0, 0), [[3.5, 4.1], [3.5, 4.3], [0.0, 4.35]], M.WOOD_LOW, 14))
	k.on(Vector3(-1.05, 4.2, 0.1), Basis(Vector3(0, 0, 1), 0.07), func() -> void:
		k.tower(Vector3.ZERO, [[3.0, 0.0], [2.65, 0.5], [2.5, 2.9], [3.0, 3.5]], Color("f0e6ff"), TownKit.PAINT, 14)
		k.of(TownKit.PAINT, func() -> void:
			for i in 9:
				var a := -1.75 + i * 0.44
				var out := Vector3(sin(a), 0, cos(a))
				k.tube([out * 3.0, out * 2.66 + Vector3(0, 0.5, 0), out * 2.52 + Vector3(0, 2.9, 0), out * 3.0 + Vector3(0, 3.45, 0)], [0.1, 0.1, 0.1, 0.1], Color("7a56a8"), 4))
		k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3.ZERO, [[3.0, 3.42], [3.14, 3.55], [2.95, 3.68]], TownKit.TRIM_GOLD, 14))
		for a: float in [-0.78, 0.0, 0.78]:
			k.on(Vector3.ZERO, a, func() -> void: M.porthole(k, Vector3(0, 1.75, 2.6), 0.0, 0.62, TownKit.TRIM_GOLD, green))
		k.on(Vector3(-0.35, 3.55, 0), Basis(Vector3(0, 0, 1), 0.08), func() -> void:
			k.tower(Vector3.ZERO, [[2.3, 0.0], [1.95, 0.4], [1.85, 2.3], [2.2, 2.75]], lilac, TownKit.STONE, 12)
			for a: float in [-0.7, 0.3]:
				k.on(Vector3.ZERO, a, func() -> void: M.pane(k, Vector3(0, 0.75, 1.9), 0.0, 0.75, 1.3, Color("7a56a8"), Color("c8ff9a")))
			k.hat(Vector3(0, 2.65, 0), 3.0, 5.6, plum, 2.3, PI * 0.96, 14)
			k.of(TownKit.GOLD, func() -> void:
				# A moon at the hat's tip.
				var tip := Vector3(-2.3, 8.55, 0)
				var pts := []
				var rad := []
				for i in 8:
					var a := -2.2 + i * 0.63
					pts.append(tip + Vector3(cos(a) * 0.62, 0.62 + sin(a) * 0.62, 0))
					rad.append(0.16 * sin((i + 0.3) / 7.6 * PI) + 0.02)
				k.tube(pts, rad, TownKit.TRIM_GOLD, 5))))
	# The annex, the flask on its roof and the pipe that feeds the tower.
	k.block(Vector3(3.0, 1.75, 0.3), Vector3(3.7, 3.5, 6.6), lilac)
	M.band(k, Vector3(3.0, 3.6, 0.3), 4.1, 7.0, Color("7a56a8"))
	M.pane(k, Vector3(4.86, 1.1, 0.0), PI * 0.5, 1.2, 1.7, Color("7a56a8"), Color("c8ff9a"))
	M.pane(k, Vector3(3.0, 1.1, -3.05), PI, 1.2, 1.7, Color("7a56a8"), Color("c8ff9a"))
	var f := Vector3(3.15, 3.75, 1.3)
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(f, [[1.15, 0.0], [1.0, 0.18], [0.8, 0.4]], TownKit.TRIM_GOLD, 12)
		k.lathe(f, [[0.44, 3.32], [0.52, 3.4], [0.44, 3.48]], TownKit.TRIM_GOLD, 10))
	k.of(TownKit.CRYSTAL, func() -> void: k.lathe(f, [[0.55, 0.22], [1.3, 0.75], [1.55, 1.45], [1.42, 2.0]], Color("33c878"), 14, Color("9dffa0")))
	k.of(TownKit.CRYSTAL, func() -> void: k.lathe(f, [[1.42, 2.0], [1.1, 2.5], [0.5, 2.95], [0.42, 3.9], [0.55, 4.0]], Color("bff5ee"), 14, Color("f2ffff")))
	k.of(TownKit.PAINT, func() -> void: k.lathe(f, [[0.36, 3.9], [0.44, 4.35], [0.0, 4.4]], M.WOOD.lightened(0.2), 9))
	k.of(TownKit.MAGIC, func() -> void:
		for i in 7:
			var a := i * 2.1
			k.ball(f + Vector3(cos(a) * 0.8, 1.2 + i * 0.13, sin(a) * 0.5 + 1.1), Vector3.ONE * (0.2 + 0.07 * (i % 3)), Color("eaffb0"), Color("a4ff8a"), 6, 4))
	k.light(f + Vector3(0, 1.5, 0.9), green, 2.4)
	k.of(TownKit.GOLD, func() -> void: k.tube([f + Vector3(-0.4, 3.6, 0), f + Vector3(-1.1, 4.2, -0.2), f + Vector3(-1.7, 3.7, -0.4), f + Vector3(-1.9, 2.8, -0.5), f + Vector3(-2.5, 2.6, -0.6)], [0.13, 0.13, 0.13, 0.13, 0.13], Color("f0a860"), 6))


static func alchemy_front(k: TownKit) -> void:
	var violet := Color("7a56a8")
	var green := Color("7df08a")
	k.block(Vector3(-0.9, 1.45, 3.3), Vector3(2.5, 2.9, 1.0), Color("e8dcff"))
	M.door(k, Vector3(-0.9, 0.1, 3.8), 0.0, 1.5, 2.45, violet, Color("b9a4e4"))
	M.porthole(k, Vector3(-3.05, 2.1, 2.75), -0.6, 0.72, TownKit.TRIM_GOLD, green)
	M.little_gable(k, Vector3(-0.9, 2.95, 3.75), 3.3, 1.7, 1.25, TownKit.ROOFS.plum)
	k.gable_wall(Vector3(-0.9, 2.9, 0), 2.5, 1.05, 3.8, Color("e8dcff"))
	M.board(k, Vector3(-0.9, 4.75, 3.85), 3.7, 0.8, Color("4a2c6e"))
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(-0.9 + s * 1.2, 1.9, 3.8), Vector3(-0.9 + s * 1.25, 2.4, 4.1), Vector3(-0.9 + s * 1.35, 2.95, 4.5)], [0.08, 0.08, 0.07], violet, 4))
	# The window with its row of potions.
	M.pane(k, Vector3(3.1, 1.15, FRONT - 0.18), 0.0, 2.2, 2.0, violet, Color("d8ffb0"))
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(3.1, 1.05, FRONT + 0.1), Vector3(2.8, 0.14, 0.6), violet.lightened(0.2)))
	k.of(TownKit.CRYSTAL, func() -> void:
		for i in 5:
			var col: Color = [M.RAINBOW[0], M.RAINBOW[4], M.RAINBOW[2], M.RAINBOW[6], M.RAINBOW[3]][i]
			k.lathe(Vector3(2.1 + i * 0.5, 1.12, FRONT + 0.15), [[0.1, 0.0], [0.2, 0.14], [0.07, 0.34], [0.09, 0.44]], col, 7, col.lightened(0.4)))
	# The cauldron on its fire.
	var c := Vector3(1.05, 0, FRONT + 0.95)
	k.of(TownKit.MAGIC, func() -> void:
		for i in 3:
			var a := i * 2.1
			k.tri(c + Vector3(cos(a) * 0.3, 0.55, sin(a) * 0.3), c + Vector3(cos(a + 0.5) * 0.5, 0.05, sin(a + 0.5) * 0.5), c + Vector3(cos(a - 0.5) * 0.5, 0.05, sin(a - 0.5) * 0.5), Color("ffd45e"), Color("ff7a2e"), Color("ff7a2e"))
		k.lathe(c + Vector3(0, 1.04, 0), [[0.62, 0.0], [0.4, 0.06], [0.0, 0.08]], Color("58e87a"), 10, Color("d8ffa0"))
		for i in 5:
			var a := i * 2.4
			k.ball(c + Vector3(cos(a) * 0.32, 1.16 + 0.2 * (i % 3), sin(a) * 0.32), Vector3.ONE * (0.3 - 0.05 * (i % 3)), Color("d8ffa0"), Color("6cf084"), 6, 4))
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(c, [[0.2, 0.22], [0.62, 0.42], [0.74, 0.75], [0.62, 1.0], [0.74, 1.06], [0.74, 1.14], [0.6, 1.1]], M.IRON, 12, M.IRON.lightened(0.2))
		for i in 4:
			var a := i * PI * 0.5 + 0.4
			k.post(c + Vector3(cos(a) * 0.65, 0.09, sin(a) * 0.65), c + Vector3(-cos(a) * 0.3, 0.12, -sin(a) * 0.3), 0.08, 0.08, M.WOOD, 5))
	k.light(c + Vector3(0, 1.3, 0), green, 1.7)
	# A flask hung over the street.
	M.arm(k, Vector3(1.9, 5.0, FRONT - 0.3), 2.0, func() -> void:
		k.of(TownKit.CRYSTAL, func() -> void:
			k.lathe(Vector3(0, -1.7, 0), [[0.0, 0.0], [0.5, 0.12], [0.66, 0.5], [0.58, 0.72]], Color("b04fe8"), 10, Color("ff9af0"))
			k.lathe(Vector3(0, -1.7, 0), [[0.58, 0.72], [0.2, 1.08], [0.18, 1.42], [0.26, 1.48]], Color("d8f0ff"), 10, Color("ffffff")))
		k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0, -0.24, 0), [[0.2, 0.0], [0.24, 0.1], [0.05, 0.24]], TownKit.TRIM_GOLD, 8)))
	for i in 4:
		M.toadstool(k, Vector3([-3.6, -4.25, -2.65, 4.55][i], 0, FRONT + [0.1, -0.6, 0.45, 0.4][i]), [0.52, 0.36, 0.32, 0.48][i], [0.95, 0.6, 0.5, 0.85][i], [Color("a56dff"), Color("5fe0b0"), Color("ff7ac8"), Color("5fe0b0")][i], i)
	M.vine(k, Vector3(-3.6, 0.6, 2.2), Vector3(-3.4, 5.6, 2.1), -0.75, 1.7, [Color("c69bff"), Color("fff0f6")], 54, 1.0)
	for x: float in [-2.2, 0.4]:
		M.paper(k, Vector3(x, 3.05, 4.3), 0.75, M.RAINBOW[3] if x < 0.0 else M.RAINBOW[6], 0, true)


# --- สำนักทะเบียน: the registry -----------------------------------------------------------------

## A little marble palace, a clock over its door and a golden quill for a spire.
static func registry_body(k: TownKit) -> void:
	var blue: Array = TownKit.ROOFS.azure
	k.block(Vector3(0, 0.25, 0), Vector3(10.2, 0.5, 8.0), TownKit.MARBLE_LOW)
	k.block(Vector3(0, 2.6, -0.1), Vector3(9.4, 4.3, 7.4), Color("cfe0ff"), TownKit.PAINT)
	k.of(TownKit.PAINT, func() -> void:
		for x: float in [-4.6, -2.95, 2.95, 4.6]:
			k.box(Vector3(x, 2.6, FRONT - 0.08), Vector3(0.5, 4.3, 0.36), Color("ffffff"), Basis.IDENTITY, 0.1)
		for s: float in [-1.0, 1.0]:
			for z: float in [-3.4, 0.0, 3.4]:
				k.box(Vector3(s * 4.72, 2.61, z * 1.04), Vector3(0.24, 4.28, 0.5), Color("ffffff"), Basis.IDENTITY, 0.1))
	M.band(k, Vector3(0, 4.85, -0.05), 10.0, 7.9, Color("ffffff"), 0.34)
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			M.plate(k, Vector3(s * 3.78, 4.3, FRONT - 0.08), 1.3, 0.08, TownKit.TRIM_GOLD)
			M.plate(k, Vector3(s * 1.9, 4.3, FRONT - 0.08), 1.7, 0.08, TownKit.TRIM_GOLD))
	for s: float in [-1.0, 1.0]:
		M.pane(k, Vector3(s * 3.78, 1.25, FRONT - 0.1), 0.0, 1.05, 2.5, Color("3f78d6"), Color("fff0b8"))
		for z: float in [-1.7, 1.7]:
			M.pane(k, Vector3(s * 4.7, 1.25, z), s * PI * 0.5, 1.05, 2.5, Color("3f78d6"), Color("fff0b8"))
	M.pane(k, Vector3(0, 1.25, -3.8), PI, 1.05, 2.5, Color("3f78d6"), Color("fff0b8"))
	M.hip(k, Vector3(0, 5.0, -0.05), 10.6, 8.5, 2.7, 6.0, 4.0, blue)
	# The attic with the clock, its own steep roof, the quill.
	k.block(Vector3(0, 7.2, 0.6), Vector3(3.6, 3.6, 3.6), Color("cfe0ff"), TownKit.PAINT)
	for x: float in [-1.0, 1.0]:
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(x * 1.7, 7.2, 2.35), Vector3(0.36, 3.6, 0.3), Color("ffffff"), Basis.IDENTITY, 0.1))
	M.band(k, Vector3(0, 9.05, 0.6), 4.2, 4.2, Color("ffffff"), 0.3)
	for turn: float in [0.0, PI * 0.5, -PI * 0.5]:
		k.on(Vector3(0, 7.55, 0.6), turn, func() -> void:
			k.of(TownKit.WINDOW, func() -> void: M.disc(k, Vector3(0, 0, 1.84), Basis.IDENTITY, 1.0, Color("fffbe8"), Color("ffe9b0"), 14))
			k.of(TownKit.GOLD, func() -> void: M.ring(k, Vector3(0, 0, 1.88), Basis.IDENTITY, 1.05, 0.12, TownKit.TRIM_GOLD, 14, 5))
			k.of(TownKit.PAINT, func() -> void:
				M.beam(k, Vector3(0, 0, 1.84), Vector3(0.42, 0.36, 1.84), 0.11, Color("2f4f9a"))
				M.beam(k, Vector3(0, 0, 1.84), Vector3(0.0, 0.74, 1.84), 0.09, Color("2f4f9a"))))
	M.hip(k, Vector3(0, 9.2, 0.6), 4.7, 4.7, 2.6, 0.9, 0.9, blue, 0.7)
	_quill(k, Vector3(0, 11.6, 0.6), 4.6, Basis(Vector3(0, 0, 1), -0.32), Color("ffffff"), Color("8fc4ff"))
	for s: float in [-1.0, 1.0]:
		k.on(Vector3(s * 4.1, 5.35, 3.0), 0.0, func() -> void:
			k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 0.35, 0), Vector3(0.7, 0.9, 0.7), Color("ffffff"))
			)
			k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(0, 1.15, 0), Vector3.ONE * 0.75, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 9, 6)))


static func registry_front(k: TownKit) -> void:
	M.door(k, Vector3(0, 0.4, FRONT - 0.05), 0.0, 1.8, 2.7, Color("3f6fc8"), Color("ffffff"))
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 0.2, FRONT + 0.4), Vector3(4.6, 0.4, 0.8), TownKit.MARBLE, Basis.IDENTITY, 0.12)
		k.box(Vector3(0, 0.1, FRONT + 0.62), Vector3(4.0, 0.2, 0.9), Color("ffffff"), Basis.IDENTITY, 0.12)
		for s: float in [-1.0, 1.0]:
			k.lathe(Vector3(s * 1.75, 0.4, FRONT + 0.42), [[0.36, 0.0], [0.27, 0.2], [0.25, 1.6], [0.21, 3.0], [0.36, 3.2], [0.36, 3.35]], Color("e9e4f6"), 10, Color("ffffff"))
		k.box(Vector3(0, 3.95, FRONT + 0.4), Vector3(4.6, 0.42, 0.95), Color("ffffff"), Basis.IDENTITY, 0.1))
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.lathe(Vector3(s * 1.75, 3.45, FRONT + 0.42), [[0.27, 0.0], [0.34, 0.08], [0.27, 0.16]], TownKit.TRIM_GOLD, 10))
	# The great scroll over the porch, unrolled, with its seal.
	var paper_low := Color("f4dca4")
	k.of(TownKit.PAINT, func() -> void:
		M.patch(k, 10, 1, func(u: float, t: float) -> Vector3: return Vector3((u - 0.5) * 4.6, 4.3 + t * 1.5, FRONT + 0.82 + 0.1 * sin(u * TAU)), paper_low, Color("fff6d8"))
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(s * 2.36, 4.12, FRONT + 0.85), Vector3(s * 2.36, 5.98, FRONT + 0.85)], [0.24, 0.24], Color("f8e4b2"), 8)
			M.disc(k, Vector3(s * 2.36, 5.98, FRONT + 0.85), Basis(Vector3.RIGHT, -PI * 0.5), 0.24, Color("d9b26a"), Color("f8e4b2"), 8))
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			for y: float in [3.95, 6.12]:
				k.ball(Vector3(s * 2.36, y, FRONT + 0.85), Vector3(0.24, 0.3, 0.24), TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 6, 4))
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 5.05, FRONT + 0.95), Vector3(3.7, 0.86, 0.14), Color("2f55a8"), Basis.IDENTITY, 0.1))
	# The stamp and the quill over the street.
	M.arm(k, Vector3(-2.95, 5.2, FRONT - 0.1), 1.9, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3(0, -1.75, 0), [[0.55, 0.0], [0.6, 0.12], [0.52, 0.34], [0.2, 0.46], [0.15, 0.85], [0.32, 1.12], [0.24, 1.36], [0.0, 1.42]], Color("3a62c8"), 10, Color("7fb0ff"))
			k.lathe(Vector3(0, -1.86, 0), [[0.0, 0.0], [0.5, 0.0], [0.5, 0.12]], Color("ff5a6a"), 10))
		k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0, -1.75, 0), [[0.56, 0.1], [0.66, 0.18], [0.54, 0.26]], TownKit.TRIM_GOLD, 10))
		k.of(TownKit.PAINT, func() -> void: k.post(Vector3(0, 0, 0), Vector3(0, -0.35, 0), 0.03, 0.03, M.IRON, 3)))
	for s: float in [-1.0, 1.0]:
		k.banner(Vector3(s * 2.95, 4.55, FRONT + 0.2), Basis.IDENTITY, 0.72, 2.9, Color("3f78d6"))
		k.of(TownKit.GOLD, func() -> void: M.ring(k, Vector3(s * 2.95, 3.5, FRONT + 0.27), Basis.IDENTITY, 0.2, 0.05, TownKit.TRIM_GOLD, 8, 3))
		M.topiary(k, Vector3(s * 4.55, 0, FRONT + 0.75), 1.9, [Color("ffffff"), Color("9fc8ff")])
		M.paper(k, Vector3(s * 1.0, 3.72, FRONT + 0.5), 0.72, M.RAINBOW[5] if s > 0.0 else M.RAINBOW[4], 0, true)
	# Rolls of parchment in a basket, a desk's worth of books.
	k.on(Vector3(-3.65, 0, FRONT + 0.75), 0.0, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3.ZERO, [[0.3, 0.0], [0.38, 0.6], [0.42, 0.62], [0.34, 0.58]], Color("c99a62"), 8, Color("e6bf86"))
			for i in 5:
				var a := i * 1.26
				k.post(Vector3(cos(a) * 0.16, 0.3, sin(a) * 0.16), Vector3(cos(a) * 0.36, 1.05 + 0.1 * (i % 2), sin(a) * 0.36), 0.09, 0.09, Color("fff1cc"), 6)))
	k.on(Vector3(3.6, 0, FRONT + 0.8), -0.2, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			for i in 5:
				k.box(Vector3(0.05 * sin(i * 2.0), 0.1 + i * 0.19, 0), Vector3(0.85, 0.18, 0.6), M.RAINBOW[(i * 3 + 4) % 7].lightened(0.1), Basis(Vector3.UP, 0.3 * sin(i * 1.7)), 0.12)))


## A feather standing on its nib.
static func _quill(k: TownKit, foot: Vector3, h: float, turn: Basis, col: Color, tip: Color) -> void:
	k.on(foot, turn, func() -> void:
		k.of(TownKit.GOLD, func() -> void: k.tube([Vector3(0, 0, 0), Vector3(0, h * 0.3, 0), Vector3(0.08 * h, h * 0.7, 0), Vector3(0.22 * h, h, 0)], [0.05, 0.1, 0.07, 0.03], TownKit.TRIM_GOLD, 6))
		k.of(TownKit.PAINT, func() -> void:
			for face: float in [0.0, 1.0]:
				M.patch(k, 6, 7, func(u: float, t: float) -> Vector3:
					var y := h * (0.28 + 0.76 * t)
					var bend := 0.22 * h * pow(clampf((y / h - 0.25) / 0.75, 0.0, 1.2), 1.8)
					var wide := 0.17 * h * sqrt(maxf(0.0, sin(pow(t, 0.8) * PI))) * (1.0 + 0.10 * sin(t * 26.0))
					var s := (u * 2.0 - 1.0) * (1.0 if face == 0.0 else -1.0)
					return Vector3(bend + s * wide, y - absf(s) * 0.07 * h, (0.05 + 0.1 * (1.0 - absf(s))) * (1.0 if face == 0.0 else -1.0)), col, tip)))


# --- โรงเตี๊ยม: the inn ----------------------------------------------------------------------------

## Three storeys of half timber, each leaning further out, two gables of different height
## and a round oriel at the corner.
static func inn_body(k: TownKit) -> void:
	var amber: Array = TownKit.ROOFS.amber
	var wall := Color("ffeabc")
	k.block(Vector3(0, 0.25, 0), Vector3(10.0, 0.5, 7.8), TownKit.ROCK)
	k.block(Vector3(0, 2.2, -0.1), Vector3(9.6, 2.6, 7.6), Color("ffe2b4"), TownKit.PAINT)
	k.block(Vector3(0, 0.75, -0.1), Vector3(9.7, 0.7, 7.7), Color("fff0dc"))
	k.of(TownKit.PAINT, func() -> void:
		for x: float in [-4.7, -1.55, 1.55, 4.7]:
			M.beam(k, Vector3(x, 1.0, FRONT - 0.1), Vector3(x, 3.45, FRONT - 0.1), 0.26, M.WOOD, 0.12))
	M.band(k, Vector3(0, 3.55, 0.0), 10.0, 8.0, M.WOOD)
	k.block(Vector3(0, 5.0, 0.05), Vector3(9.8, 2.8, 7.9), wall, TownKit.PAINT)
	M.timber(k, Vector3(-1.95, 3.68, 4.0), 5.9, 2.75, 3)
	M.timber(k, Vector3(2.95, 3.68, 4.0), 3.9, 2.75, 1)
	for s: float in [-1.0, 1.0]:
		k.on(Vector3(s * 4.9, 3.68, 0), s * PI * 0.5, func() -> void: M.timber(k, Vector3.ZERO, 7.9, 2.75, 3))
		M.pane(k, Vector3(s * 4.9, 4.3, 2.0), s * PI * 0.5, 0.9, 1.5)
		M.pane(k, Vector3(s * 4.9, 4.3, -2.0), s * PI * 0.5, 0.9, 1.5)
	for x: float in [-3.9, -1.95, 0.0]:
		M.pane(k, Vector3(x, 4.25, 4.02), 0.0, 1.0, 1.6)
	# The third floor on the west half, under the tall gable.
	M.band(k, Vector3(-1.95, 6.5, 0.1), 6.3, 8.2, M.WOOD)
	k.block(Vector3(-1.95, 7.9, 0.1), Vector3(6.1, 2.6, 8.1), wall, TownKit.PAINT)
	M.timber(k, Vector3(-1.95, 6.62, 4.15), 6.1, 2.6, 3)
	for x: float in [-3.4, -0.5]:
		M.pane(k, Vector3(x, 7.05, 4.17), 0.0, 1.0, 1.6)
	M.pane(k, Vector3(-5.0, 7.05, 1.4), -PI * 0.5, 1.0, 1.6)
	M.pane(k, Vector3(-1.95, 7.05, -3.95), PI, 1.0, 1.6)
	M.pane(k, Vector3(2.5, 4.25, -3.9), PI, 1.0, 1.6)
	k.gable_wall(Vector3(-1.95, 9.2, 0), 6.1, 4.3, 4.15, wall)
	k.gable_wall(Vector3(-1.95, 9.2, 0), 6.1, 4.3, -3.95, wall)
	M.porthole(k, Vector3(-1.95, 10.2, 4.2), 0.0, 0.6, M.WOOD, TownKit.WARM_LIGHT, false)
	M.gable(k, Vector3(-1.95, 9.05, 0.1), 6.1, 8.1, 4.6, amber, TownKit.TRIM_GOLD, 0.34, 0.55)
	# The lower gable, across, behind the terrace over the east half.
	k.block(Vector3(3.0, 7.0, -1.6), Vector3(3.8, 1.3, 4.6), wall, TownKit.PAINT)
	k.gable_wall(Vector3(3.0, 7.6, 0), 3.8, 3.0, 0.7, wall)
	M.pane(k, Vector3(3.0, 6.75, 0.72), 0.0, 1.2, 2.0, M.WOOD, TownKit.WARM_LIGHT, false)
	M.gable(k, Vector3(3.0, 7.5, -1.6), 3.8, 4.6, 3.1, amber, TownKit.TRIM_GOLD, 0.34, 0.4)
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(3.0, 6.48, 2.4), Vector3(4.0, 0.2, 3.4), M.WOOD.lightened(0.15)))
	M.chimney(k, Vector3(1.3, 6.4, -2.4), 1.0, 6.4, Color("c98a78"))


static func inn_front(k: TownKit) -> void:
	M.door(k, Vector3(0, 0.45, FRONT - 0.05), 0.0, 1.7, 2.5, Color("a5543c"), M.WOOD)
	k.of(TownKit.STONE, func() -> void: k.box(Vector3(0, 0.12, FRONT + 0.6), Vector3(2.6, 0.24, 0.9), TownKit.MARBLE_LOW))
	for x: float in [-3.3, 3.2]:
		M.pane(k, Vector3(x, 1.25, FRONT - 0.08), 0.0, 1.9, 1.9, M.WOOD, Color("ffcf7a"))
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				M.beam(k, Vector3(x + s * 0.45, 1.25, FRONT), Vector3(x + s * 0.45, 2.9, FRONT), 0.06, M.WOOD))
		M.flower_box(k, Vector3(x, 1.2, FRONT), 0.0, 2.3, [M.PETALS[0], M.PETALS[2], M.PETALS[1]], M.WOOD, x)
	# Balconies: a long one over the door, one under the tall gable, the terrace's rail.
	M.balcony(k, Vector3(-1.95, 3.75, 4.0), 0.0, 5.7, 0.8, M.WOOD, Color("fff3df"))
	M.balcony(k, Vector3(-1.95, 6.66, 4.15), 0.0, 3.2, 0.75, M.WOOD, Color("fff3df"))
	M.balcony(k, Vector3(3.0, 6.6, 3.9), 0.0, 3.9, 0.3, M.WOOD, Color("fff3df"))
	for i in 4:
		M.bush(k, Vector3(1.5 + i * 1.0, 6.9, 3.6), Vector3(1.0, 0.7, 0.7), [M.PETALS[i], M.PETALS[1]], 5, i * 1.3)
	for x: float in [-4.0, 0.1]:
		M.flower_box(k, Vector3(x, 4.35, 4.72), 0.0, 1.3, [M.PETALS[3], M.PETALS[1], M.PETALS[0]], M.WOOD, x + 1.0)
	M.flower_box(k, Vector3(-1.95, 7.2, 4.85), 0.0, 2.6, [M.PETALS[0], M.PETALS[2]], M.WOOD, 4.0)
	# The round oriel at the corner with its little hat.
	k.tower(Vector3(3.05, 3.75, 4.0), [[1.05, 0.0], [1.05, 2.4]], Color("fff0c8"), TownKit.PAINT, 10)
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(3.05, 3.75, 4.0), [[0.0, -0.75], [0.4, -0.6], [0.95, -0.12], [1.14, -0.08], [1.14, 0.1]], M.WOOD, 10))
	for a: float in [-0.95, 0.0, 0.95]:
		k.on(Vector3(3.05, 4.25, 4.0), a, func() -> void: M.pane(k, Vector3(0, 0, 1.02), 0.0, 0.62, 1.45))
	k.hat(Vector3(3.05, 6.1, 4.0), 1.4, 1.9, TownKit.ROOFS.amber, 0.0, 0.0, 10)
	M.board(k, Vector3(-1.95, 6.05, 4.2), 3.6, 0.78, Color("6e3a2a"))
	# A barrel with a mug on it over the street.
	M.arm(k, Vector3(1.35, 6.0, FRONT + 0.1), 2.1, func() -> void:
		k.tower(Vector3(0, -2.35, 0), [[0.5, 0.0], [0.62, 0.5], [0.5, 1.0]], Color("b9774a"), TownKit.WOOD, 10)
		k.of(TownKit.GOLD, func() -> void:
			for y: float in [0.14, 0.82]:
				k.lathe(Vector3(0, -2.35, 0), [[0.56, y - 0.05], [0.6, y], [0.56, y + 0.05]], TownKit.TRIM_GOLD, 10)
			k.tube([Vector3(0.42, -1.16, 0), Vector3(0.78, -1.1, 0), Vector3(0.78, -0.72, 0), Vector3(0.42, -0.66, 0)], [0.07, 0.07, 0.07, 0.07], TownKit.TRIM_GOLD, 5))
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3(0, -1.35, 0), [[0.0, 0.0], [0.36, 0.0], [0.42, 0.78], [0.34, 0.8]], Color("ffb53c"), 10, Color("ffe08a"))
			for i in 5:
				var a := i * 1.26
				k.ball(Vector3(cos(a) * 0.24, -0.5, sin(a) * 0.24), Vector3(0.42, 0.34, 0.42), Color("ffffff"), Color("fff0d8"), 6, 4)))
	k.barrel(Vector3(-1.75, 0, FRONT + 0.6), 0.44, 1.0, M.WOOD)
	k.barrel(Vector3(-1.35, 0, FRONT + 1.3), 0.38, 0.85, M.WOOD)
	k.bench(Vector3(3.2, 0, FRONT + 0.75), Basis.IDENTITY, 2.2, M.WOOD.lightened(0.1))
	M.pot(k, Vector3(4.75, 0, FRONT + 0.6), 0.42, [M.PETALS[0], M.PETALS[1]])
	M.sack(k, Vector3(-4.6, 0, FRONT + 0.7), 1.0)
	k.crate(Vector3(-3.85, 0, FRONT + 0.75), 0.72, 0.25, M.WOOD)
	for x: float in [-1.1, 1.1]:
		M.paper(k, Vector3(x, 3.45, FRONT + 0.65), 0.85, Color("ffb03c"), 0, true)
	M.vine(k, Vector3(4.6, 0.4, FRONT + 0.05), Vector3(4.55, 3.2, FRONT + 0.1), 0.0, 1.1, [M.PETALS[4], M.PETALS[1]], 34, 1.0)


# --- ร้านขนม: the sweet shop --------------------------------------------------------------------

## A cake of three tiers, icing running down each, a cherry on top.
static func sweets_body(k: TownKit) -> void:
	var pink := Color("ffb3cf")
	var cream := Color("fff4e2")
	var c := Vector3(0, 0, -0.1)
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(c, [[4.95, 0.0], [5.0, 0.3], [4.7, 0.42], [4.4, 0.42]], Color("c98a5a"), 20, Color("f2c48a"))
		k.lathe(c, [[4.25, 0.4], [4.25, 3.5]], cream.darkened(0.04), 20, cream)
		k.lathe(c, [[3.05, 4.3], [3.05, 6.9]], pink.darkened(0.06), 18, pink.lightened(0.15))
		k.lathe(c, [[1.75, 7.6], [1.75, 9.4]], cream.darkened(0.04), 14, cream)
		# A ribbon of sponge and jam round the lower tiers.
		k.lathe(c, [[4.29, 1.5], [4.29, 1.95]], Color("ff8fb4"), 20)
		k.lathe(c, [[3.09, 5.4], [3.09, 5.7]], Color("ffffff"), 18))
	_icing(k, c + Vector3(0, 3.5, 0), 4.25, 3.0, 0.95, 20, Color("ff86b0"), Color("ffc4da"))
	_icing(k, c + Vector3(0, 6.9, 0), 3.05, 1.7, 0.85, 16, Color("8fe0d0"), Color("d4fff2"))
	_icing(k, c + Vector3(0, 9.4, 0), 1.75, 0.5, 0.65, 11, Color("ff86b0"), Color("ffc4da"))
	# A swirl of cream and the cherry.
	k.of(TownKit.PAINT, func() -> void:
		for i in 4:
			k.ball(c + Vector3(0.08 * sin(i * 2.0), 10.35 + i * 0.52, 0), Vector3(2.3 - i * 0.52, 0.86, 2.3 - i * 0.52), Color("ffffff"), Color("ffe6d6"), 10, 4)
		k.tube([c + Vector3(0, 12.9, 0), c + Vector3(0.18, 13.5, 0), c + Vector3(0.62, 13.95, 0)], [0.06, 0.05, 0.05], M.LEAF_LOW, 4)
		# Strawberries on the ledges.
		for i in 9:
			var a := i * TAU / 9.0 + 0.2
			var p := c + Vector3(sin(a) * 3.62, 4.42, cos(a) * 3.62)
			k.lathe(p, [[0.3, 0.05], [0.36, 0.2], [0.2, 0.55], [0.0, 0.68]], Color("ff4a5e"), 7, Color("ff8088"))
			k.lathe(p + Vector3(0, -0.04, 0), [[0.42, 0.0], [0.3, 0.14]], Color("ffffff"), 7)
		for i in 7:
			var a := i * TAU / 7.0
			k.ball(c + Vector3(sin(a) * 2.38, 7.75, cos(a) * 2.38), Vector3.ONE * 0.56, M.RAINBOW[i].lightened(0.25), M.RAINBOW[i], 7, 5))
	k.of(TownKit.GOLD, func() -> void: k.lathe(c, [[1.8, 7.55], [1.88, 7.66], [1.76, 7.78]], TownKit.TRIM_GOLD, 14))
	k.of(TownKit.CRYSTAL, func() -> void: k.ball(c + Vector3(0, 12.5, 0), Vector3.ONE * 1.05, Color("ff6a78"), Color("e8304c"), 10, 7))
	# Windows: biscuits with sugar panes.
	for a: float in [-0.95, -0.42, 0.42, 0.95, 2.4, -2.4]:
		k.on(c, a, func() -> void: M.pane(k, Vector3(0, 4.85, 3.04), 0.0, 0.85, 1.35, Color("d9905a"), Color("ffe9a8")))
	for a: float in [-1.15, 1.15, 2.2, -2.2]:
		k.on(c, a, func() -> void: M.porthole(k, Vector3(0, 2.1, 4.24), 0.0, 0.72, Color("d9905a"), Color("ffe9a8"), false))
	for a: float in [-0.8, 0.0, 0.8]:
		k.on(c, a, func() -> void: M.porthole(k, Vector3(0, 8.45, 1.74), 0.0, 0.42, Color("ff86b0"), Color("ffe9a8"), false, 10))


## Icing over a tier's edge: a flat top `out` to `inner`, and drops running down `drop`.
static func _icing(k: TownKit, c: Vector3, out: float, inner: float, drop: float, drips: int, col: Color, top: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		var r := out + 0.16
		k.lathe(c, [[r, 0.0], [r + 0.02, 0.2], [r - 0.2, 0.42], [inner, 0.55], [0.0, 0.9]], col, drips, top)
		# The running edge: soft drops, each of its own length.
		var n := drips * 4
		M.patch(k, n, 2, func(u: float, t: float) -> Vector3:
			var i := roundi(u * n) % n
			var a := TAU * i / n
			var long := drop * (0.6 + 0.4 * sin((i / 4) * 2.4))
			var low := [0.12, 0.75, 1.0, 0.75][i % 4] * long + 0.1 as float
			var rr := r + [-0.06, 0.07, 0.02][roundi(t * 2.0)] as float
			return c + Vector3(sin(a) * rr, 0.05 - low * (1.0 - t), cos(a) * rr), col, col.lightened(0.08)))


static func sweets_front(k: TownKit) -> void:
	var z := 4.05
	M.door(k, Vector3(0, 0.35, z), 0.0, 1.7, 2.5, Color("d9885a"), Color("ff86b0"))
	# Candy canes hold up a biscuit porch.
	for s: float in [-1.0, 1.0]:
		var foot := Vector3(s * 1.45, 0, z + 0.75)
		_cane(k, foot, 3.0, 0.17, M.RAINBOW[0].lightened(0.1))
		_lolly(k, Vector3(s * 3.1, 0, z + 0.25), 2.3, 0.62, M.RAINBOW[4] if s > 0.0 else M.RAINBOW[2])
		_lolly(k, Vector3(s * 3.95, 0, z - 0.45), 1.6, 0.46, M.RAINBOW[6] if s > 0.0 else M.RAINBOW[0])
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 3.1, z + 0.35), Vector3(3.7, 0.26, 1.5), Color("e6a868"), Basis.IDENTITY, 0.15))
	M.awning(k, Vector3(0, 3.42, z - 0.2), 0.0, 3.9, 1.45, 0.3, Color("ff86b0"), Color("ffffff"), 9)
	M.board(k, Vector3(0, 4.15, z + 0.7), 3.3, 0.82, Color("c2456e"), Color("fff0c8"), 0.2)
	k.of(TownKit.PAINT, func() -> void:
		# Two macarons and a cup cake sit on the board.
		for s: float in [-1.0, 1.0]:
			var p := Vector3(s * 1.3, 4.75, z + 0.7)
			var col := M.RAINBOW[4] if s > 0.0 else M.RAINBOW[6]
			k.ball(p + Vector3(0, 0.2, 0), Vector3(0.72, 0.34, 0.5), col.lightened(0.35), col.lightened(0.15), 9, 4)
			k.ball(p + Vector3(0, 0.0, 0), Vector3(0.62, 0.2, 0.44), Color("fff6e0"), Color("ffe2c4"), 8, 3)
			k.ball(p + Vector3(0, -0.14, 0), Vector3(0.72, 0.3, 0.5), col.lightened(0.35), col.lightened(0.15), 9, 4)
		k.lathe(Vector3(0, 4.56, z + 0.7), [[0.34, 0.0], [0.5, 0.5]], Color("d9905a"), 9, Color("f2c48a"))
		for i in 3:
			k.ball(Vector3(0, 5.14 + i * 0.22, z + 0.7), Vector3(1.1 - i * 0.32, 0.42, 1.1 - i * 0.32), Color("ffd6e6"), Color("ff9ec2"), 9, 4)
		k.ball(Vector3(0, 5.78, z + 0.7), Vector3.ONE * 0.26, Color("ff5a6a"), Color("d8304c"), 6, 4))
	# A wrapped sweet over the street.
	M.arm(k, Vector3(2.75, 5.2, 2.7), 3.0, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			for y: float in [-0.35, -1.9]:
				var up := 1.0 if y > -1.0 else -1.0
				for i in 5:
					var x := (i - 2) * 0.2
					k.tri(Vector3(0, -1.12 + up * 0.5, 0), Vector3(x + 0.13, y, 0.12 * (i % 2)), Vector3(x - 0.13, y, 0.12 * ((i + 1) % 2)), Color("ffffff"), Color("ff86b0"), Color("ffc4da"))
			k.ball(Vector3(0, -1.12, 0), Vector3(1.15, 1.15, 0.8), Color("ff9ec2"), Color("ff6a9c"), 12, 6)
			for s: float in [-1.0, 1.0]:
				_swirl(k, Vector3(0, -1.12, s * 0.36), 0.0 if s > 0.0 else PI, 0.42, Color("ffffff"))))
	# Jars of sweets and gum drops by the wall.
	for i in 3:
		var p := Vector3(-2.2 - i * 0.02, 0, z + 0.55)
		if i < 2:
			p = Vector3(-2.35 + i * 4.7, 0, z + 0.6)
			k.crate(p, 0.62, 0.2, Color("f0a8c0"))
			k.of(TownKit.CRYSTAL, func() -> void: k.lathe(p + Vector3(0, 0.62, 0), [[0.22, 0.0], [0.28, 0.12], [0.28, 0.4], [0.18, 0.5]], M.RAINBOW[2 + i * 2], 8, M.RAINBOW[3 + i * 2].lightened(0.3)))
			k.of(TownKit.GOLD, func() -> void: k.lathe(p + Vector3(0, 1.12, 0), [[0.2, 0.0], [0.2, 0.08], [0.0, 0.12]], TownKit.TRIM_GOLD, 8))
	k.of(TownKit.CRYSTAL, func() -> void:
		for i in 10:
			var a := -1.0 + i * 0.222
			if absf(a) < 0.42:
				continue
			k.lathe(Vector3(sin(a) * 4.75, 0.3, -0.1 + cos(a) * 4.75), [[0.24, 0.0], [0.26, 0.16], [0.16, 0.38], [0.0, 0.44]], M.RAINBOW[i % 7], 7, M.RAINBOW[i % 7].lightened(0.35)))
	for s: float in [-1.0, 1.0]:
		M.paper(k, Vector3(s * 1.45, 3.0, z + 1.05), 0.7, M.RAINBOW[6] if s > 0.0 else Color("ff7ac8"), 0, true)


## A striped candy cane, its crook toward the door.
static func _cane(k: TownKit, foot: Vector3, h: float, r: float, col: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.post(foot, foot + Vector3(0, h, 0), r, r, Color("ffffff"), 8)
		for strand in 2:
			var base := k.v.size()
			var steps := 18
			for i in steps + 1:
				for e in 2:
					var y := h * (float(i) / steps) + e * h / steps * 1.6
					var a := TAU * 2.5 * float(i) / steps + strand * PI
					var out := Vector3(cos(a), 0, sin(a))
					k._p(foot + out * (r + 0.015) + Vector3(0, minf(y, h), 0), out, col)
			for i in steps:
				k._face(base + i * 2, base + i * 2 + 1, base + i * 2 + 3, base + i * 2 + 2))


## A lollipop with a swirl on both sides.
static func _lolly(k: TownKit, foot: Vector3, h: float, r: float, col: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.post(foot, foot + Vector3(0, h, 0), 0.06, 0.06, Color("ffffff"), 5)
		k.ball(foot + Vector3(0, h, 0), Vector3(r * 2.0, r * 2.0, r * 0.7), col.lightened(0.3), col, 12, 5)
		_swirl(k, foot + Vector3(0, h, r * 0.33), 0.0, r * 0.78, Color("ffffff")))
	k.of(TownKit.GOLD, func() -> void: k.ball(foot + Vector3(0, h - r - 0.08, 0), Vector3(0.36, 0.16, 0.12), TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 6, 3))


## A white spiral on something round, facing `yaw`.
static func _swirl(k: TownKit, c: Vector3, yaw: float, r: float, col: Color) -> void:
	k.on(c, yaw, func() -> void:
		var base := k.v.size()
		var steps := 16
		for i in steps + 1:
			var t := float(i) / steps
			var a := t * TAU * 1.6
			for e: float in [0.0, 1.0]:
				var rr := r * (0.08 + 0.92 * t) + (e - 0.5) * r * 0.2 * sin(PI * minf(1.0, t * 1.2 + 0.1))
				k._p(Vector3(cos(a) * rr, sin(a) * rr, 0.05 - 0.16 * t * t), Vector3(0, 0, 1), col)
		for i in steps:
			k._face(base + i * 2, base + i * 2 + 1, base + i * 2 + 3, base + i * 2 + 2))
