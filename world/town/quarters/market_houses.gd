extends RefCounted
## The houses between the market's shops, six groups of them, each one mesh: no two alike,
## joined by arches, bridge rooms and stairs. A group stands where the shops do, its fronts
## at z 3.8 or a little behind.

const M := preload("res://world/town/quarters/market_kit.gd")
const FRONT := 3.8


## One town house, `x` its middle, `w` wide. Options: "z" its front, "floors" (2, 3), "stone"
## the ground floor's colour ("low": plaster over a stone foot), "wall" the plaster, "wood"
## the timber (none: smooth plaster), "roof" ("gable" to the street, "eave", "hip", "flat"),
## "cols" its tiles, "awning" two colours, "door" its x, "shop" a wide window's x, "balcony"
## the floor it is on, "boxes" flowers under the windows, "side" (-1, 1) a flank the plaza
## sees, "flank" one half hidden by a shop, "glass", "seed".
static func house(k: TownKit, x: float, w: float, o: Dictionary) -> void:
	var front: float = o.get("z", FRONT)
	var floors: int = o.get("floors", 2)
	var stone: Color = o.get("stone", TownKit.IVORY)
	var wall: Color = o.get("wall", TownKit.IVORY)
	var wood: Color = o.get("wood", Color(0, 0, 0, 0))
	var frame: Color = o.get("frame", M.WOOD)
	var cols: Array = o.get("cols", TownKit.ROOFS.teal)
	var glass: Color = o.get("glass", TownKit.WARM_LIGHT)
	var seed_value: float = o.get("seed", x)
	var blooms: Array = o.get("blooms", M.PETALS)
	var back := -3.6
	var d := front - back
	var mid := (front + back) * 0.5
	if o.has("low"):
		# Plaster down to a stone foot: brighter than stone where the sun never comes.
		k.block(Vector3(x, 2.05, mid), Vector3(w - 0.1, 2.5, d - 0.1), o.low, TownKit.PAINT)
		k.block(Vector3(x, 0.4, mid), Vector3(w, 0.8, d), stone)
	else:
		k.block(Vector3(x, 1.65, mid), Vector3(w, 3.3, d), stone)
	var door_x: float = o.get("door", 0.0)
	M.door(k, Vector3(x + door_x, 0.05, front), 0.0, 1.25, 2.3, o.get("leaf", frame), stone.darkened(0.22), false)
	if o.has("shop"):
		M.pane(k, Vector3(x + float(o.shop), 0.95, front), 0.0, minf(1.9, w * 0.42), 1.9, frame, glass)
		M.flower_box(k, Vector3(x + float(o.shop), 0.9, front), 0.0, minf(2.0, w * 0.45), blooms, frame, seed_value)
	if o.has("awning"):
		M.awning(k, Vector3(x, 3.35, front + 0.02), 0.0, w * 0.94, 1.15, 0.6, o.awning[0], o.awning[1], int(w * 1.7) | 1)
	M.pane(k, Vector3(x - w * 0.12, 1.1, back), PI, 1.1, 1.6, frame, glass)
	var y := 3.3
	var f := front
	for i in floors - 1:
		f += 0.22
		var h := 2.7
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(x, y + 0.1, (f + back) * 0.5), Vector3(w + 0.12, 0.24, f - back + 0.1), frame, Basis.IDENTITY, 0.2))
		k.block(Vector3(x, y + h * 0.5, (f + back) * 0.5), Vector3(w, h, f - back), wall, TownKit.PAINT)
		var n := maxi(1, int(w / 1.65))
		if wood.a > 0.0:
			M.timber(k, Vector3(x, y + 0.1, f), w, h - 0.1, n - 1, wood, i == 0)
		for j in n:
			var at := x + ((j + 0.5) / n - 0.5) * w
			M.pane(k, Vector3(at, y + 0.72, f), 0.0, minf(0.95, w / n * 0.58), 1.5, frame, glass, not o.get("boxes", false))
			if o.get("boxes", false):
				M.flower_box(k, Vector3(at, y + 0.7, f), 0.0, minf(1.25, w / n * 0.8), blooms, frame, seed_value + j + i * 3.0)
			elif o.has("shutters"):
				M.shutters(k, Vector3(at, y + 0.72, f), 0.0, 0.85, 1.4, o.shutters)
		if int(o.get("balcony", -1)) == i + 1:
			M.balcony(k, Vector3(x, y + 0.2, f), 0.0, w * 0.9, 0.7, frame, o.get("rail", TownKit.IVORY))
		y += h
	if o.has("side"):
		# The end of a row shows its flank: windows, timber, a climbing rose.
		var s: float = o.side
		k.on(Vector3(x + s * w * 0.5, 0, 0), s * PI * 0.5, func() -> void:
			for z: float in [-1.9, 0.2]:
				M.pane(k, Vector3(-s * z, 1.15, 0.0), 0.0, 1.0, 1.6, frame, glass)
				for i in floors - 1:
					M.pane(k, Vector3(-s * z, 4.0 + i * 2.7, 0.0), 0.0, 0.95, 1.5, frame, glass, false)
					M.flower_box(k, Vector3(-s * z, 3.98 + i * 2.7, 0.0), 0.0, 1.25, blooms, frame, z + i)
			M.awning(k, Vector3(s * 0.85, 3.3, 0.02), 0.0, 3.9, 0.95, 0.5, o.awning[0], o.awning[1], 7)
			for i in 3:
				M.bush(k, Vector3(s * (3.2 - i * 1.25), 0.3, 0.35), Vector3(1.25, 0.8 - 0.12 * (i % 2), 0.8), [blooms[i], blooms[(i + 2) % 5]], 5, i * 2.1)
			for i in floors - 1:
				if wood.a > 0.0:
					M.timber(k, Vector3(-s * mid, 3.4 + i * 2.7, 0.0), d, 2.6, 2, wood)
			M.vine(k, Vector3(s * 3.1, 0.2, 0.0), Vector3(s * 2.7, 4.8 + 2.0 * (floors - 2), 0.0), 0.0, 1.5, [M.PETALS[0], M.PETALS[1]], 56, 1.0))
	if o.has("flank"):
		# A flank only seen past the next shop: timber, windows upstairs, some ivy.
		var s: float = o.flank
		k.on(Vector3(x + s * w * 0.5, 0, 0), s * PI * 0.5, func() -> void:
			for i in floors - 1:
				M.timber(k, Vector3(-s * mid, 3.4 + i * 2.7, 0.0), d, 2.6, 2, wood)
				M.pane(k, Vector3(-s * 1.9, 4.0 + i * 2.7, 0.0), 0.0, 0.95, 1.5, frame, glass, false)
			M.vine(k, Vector3(-s * 3.2, 0.2, 0.0), Vector3(-s * 3.0, 5.4, 0.0), 0.0, 1.0, blooms, 26, 1.0))
	match String(o.get("roof", "gable")):
		"gable":
			var h := w * 0.82
			k.gable_wall(Vector3(x, y, 0), w, h, f, wall)
			k.gable_wall(Vector3(x, y, 0), w, h, back, wall)
			M.porthole(k, Vector3(x, y + h * 0.3, f + 0.02), 0.0, 0.42, frame, glass, false, 10)
			M.gable(k, Vector3(x, y - 0.1, (f + back) * 0.5), w, f - back, h, cols, TownKit.TRIM_GOLD, 0.32, 0.38)
		"eave":
			var h := d * 0.52
			for s: float in [-1.0, 1.0]:
				k.on(Vector3(x, y, (f + back) * 0.5), s * PI * 0.5, func() -> void: k.gable_wall(Vector3.ZERO, f - back, h, w * 0.5, wall))
			k.on(Vector3(x, y - 0.1, (f + back) * 0.5), PI * 0.5, func() -> void: M.gable(k, Vector3.ZERO, f - back, w, h, cols, TownKit.TRIM_GOLD, 0.3, 0.3))
			var n := 2 if w > 4.4 else 1
			for j in n:
				M.dormer(k, Vector3(x + ((j + 0.5) / n - 0.5) * w * 0.95, y + 0.75, f - 0.75), 0.0, 1.35, 1.15, 1.8, wall, cols, frame)
		"hip":
			M.hip(k, Vector3(x, y, (f + back) * 0.5), w + 0.9, f - back + 0.9, 3.4, w * 0.3, 1.0, cols, 0.6)
			k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(x, y + 3.35, (f + back) * 0.5), [[0.3, 0.0], [0.1, 0.25], [0.2, 0.5], [0.0, 0.95]], TownKit.TRIM_GOLD, 6))
		"flat":
			# A garden on the roof: hedge, flowers and two small trees behind a rail.
			k.of(TownKit.PAINT, func() -> void: k.box(Vector3(x, y + 0.15, (f + back) * 0.5), Vector3(w + 0.5, 0.34, f - back + 0.5), wall.lightened(0.1), Basis.IDENTITY, 0.15))
			M.balcony(k, Vector3(x, y + 0.4, f - 0.35), 0.0, w + 0.3, 0.55, frame, o.get("rail", TownKit.IVORY))
			for j in 3:
				M.bush(k, Vector3(x + (j - 1) * w * 0.32, y + 0.75, f - 0.35), Vector3(w * 0.36, 0.95, 0.8), [blooms[j], blooms[(j + 1) % 3]], 5, j * 2.0)
			M.sapling(k, Vector3(x - w * 0.22, y + 0.3, f - 2.2), 3.4, Color("ff8ab8"), Color("ffd9ea"))
			M.sapling(k, Vector3(x + w * 0.26, y + 0.3, f - 2.9), 2.8, Color("6cc45e"), Color("d6f78e"), 2)


## A way in between two houses: an arch, steps up to a lit gate, a room over it.
static func passage(k: TownKit, x: float, w: float, stone: Color, wall: Color, cols: Array) -> void:
	var z := FRONT - 0.6
	k.block(Vector3(x, 1.9, -1.4), Vector3(w + 0.4, 3.8, 1.0), stone.darkened(0.08))
	k.of(TownKit.PAINT, func() -> void:
		for i in 7:
			var y := 0.24 * (i + 1)
			var s := z + 0.35 - i * 0.44
			k.quad(Vector3(x - w * 0.5, y, s - 0.44), Vector3(x + w * 0.5, y, s - 0.44), Vector3(x + w * 0.5, y, s), Vector3(x - w * 0.5, y, s), TownKit.MARBLE)
			k.quad(Vector3(x - w * 0.5, y, s), Vector3(x + w * 0.5, y, s), Vector3(x + w * 0.5, y - 0.24, s), Vector3(x - w * 0.5, y - 0.24, s), TownKit.MARBLE_LOW))
	M.pane(k, Vector3(x, 1.7, -0.88), 0.0, w * 0.5, 1.8, M.WOOD, TownKit.WARM_LIGHT, false)
	k.arch(Vector3(x, 0, z), Basis.IDENTITY, w, 3.35, 0.42, stone.lightened(0.05), TownKit.PAINT)
	for s: float in [-1.0, 1.0]:
		M.vine(k, Vector3(x + s * w * 0.6, 0.3, z + 0.18), Vector3(x + s * w * 0.42, 3.3, z + 0.2), 0.0, 0.6, M.PETALS, 20, s + x)
	k.block(Vector3(x, 4.95, z - 1.4), Vector3(w + 0.3, 2.6, 3.2), wall, TownKit.PAINT)
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(x, 3.7, z - 1.4), Vector3(w + 0.4, 0.26, 3.5), M.WOOD))
	M.pane(k, Vector3(x, 4.4, z + 0.2), 0.0, w * 0.52, 1.5)
	M.flower_box(k, Vector3(x, 4.35, z + 0.2), 0.0, w * 0.75, M.PETALS, M.WOOD, x)
	k.on(Vector3(x, 6.2, z - 1.4), PI * 0.5, func() -> void: M.little_gable(k, Vector3.ZERO, 4.2, w + 0.5, 1.7, cols))
	M.paper(k, Vector3(x, 3.5, z + 0.1), 0.8, Color("ffc24a"), 0, true)


## Round and slim, with a hat: a corner's tower. `h` to its eave.
static func turret(k: TownKit, c: Vector3, r: float, h: float, wall: Color, cols: Array, bend := 0.4, tip := 2.1, faces: Array = [-0.7, 0.35]) -> void:
	k.tower(c, [[r * 1.12, 0.0], [r, 0.5], [r * 0.96, h * 0.62], [r * 1.16, h * 0.7], [r * 1.16, h]], wall, TownKit.STONE, 12)
	k.of(TownKit.GOLD, func() -> void: k.lathe(c, [[r * 1.16, h * 0.7], [r * 1.23, h * 0.71], [r * 1.16, h * 0.725]], TownKit.TRIM_GOLD, 12))
	for a: float in faces:
		k.on(c, a, func() -> void:
			M.pane(k, Vector3(0, h * 0.4, r * 0.97), 0.0, 0.66, 1.25)
			M.pane(k, Vector3(0, h * 0.77, r * 1.15), 0.0, 0.66, h * 0.15))
	k.hat(c + Vector3(0, h - 0.05, 0), r * 1.5, r * tip * 1.3, cols, bend, 2.4, 12)


# --- The backs, toward the meadow -------------------------------------------------------------

## The upper windows of the backs: [x, y, how far behind the shops' middle line], the north
## side's, then the south's.
const BACK_WINDOWS := [
	[[46.6, 4.0, 3.6], [46.6, 6.7, 3.6], [55.0, 4.3, 3.9], [53.2, 4.3, 3.9], [56.8, 4.3, 3.9], [55.0, 7.3, 3.9], [61.0, 4.0, 3.6], [67.0, 4.0, 3.6], [67.0, 6.7, 3.6], [81.65, 4.0, 3.6], [86.35, 4.0, 3.6], [86.35, 6.7, 3.6]],
	[[46.7, 4.0, 3.6], [61.0, 4.0, 3.6], [67.0, 4.0, 3.6], [67.0, 6.7, 3.6], [71.5, 4.25, 3.9], [76.45, 4.25, 3.9], [75.95, 7.05, 3.95], [81.65, 4.0, 3.6], [86.4, 4.0, 3.6], [86.4, 6.7, 3.6]],
]
## Their half timber: [x, foot, how far behind, width, height].
const BACK_TIMBER := [
	[[46.6, 3.4, 3.6, 4.6, 2.6], [46.6, 6.1, 3.6, 4.6, 2.6], [55.0, 3.62, 3.9, 7.6, 2.95], [61.0, 3.4, 3.6, 3.9, 2.6], [86.35, 3.4, 3.6, 4.2, 2.6], [86.35, 6.1, 3.6, 4.2, 2.6]],
	[[46.7, 3.4, 3.6, 4.6, 2.6], [67.0, 3.4, 3.6, 3.9, 2.6], [67.0, 6.1, 3.6, 3.9, 2.6], [71.55, 3.68, 3.9, 4.9, 2.75], [76.45, 3.68, 3.9, 4.9, 2.75], [75.95, 6.62, 3.95, 6.1, 2.6], [86.4, 3.4, 3.6, 4.4, 2.6], [86.4, 6.1, 3.6, 4.4, 2.6]],
]
## Where ivy climbs them, by x.
const BACK_IVY := [[49.0, 59.1, 64.4, 69.1, 79.0, 88.7], [49.1, 58.9, 64.6, 69.0, 84.2, 88.9]]


## A window with a box of flowers.
static func back_window(k: TownKit) -> void:
	M.pane(k, Vector3.ZERO, 0.0, 1.0, 1.5, M.WOOD, TownKit.WARM_LIGHT, false)
	M.flower_box(k, Vector3(0, -0.02, 0), 0.0, 1.3, M.PETALS)


## One floor's timber, 4 m wide and 2.6 high: each wall stretches it to its own size.
static func back_timber(k: TownKit) -> void:
	M.timber(k, Vector3.ZERO, 4.0, 2.6, 2)


## Ivy up a wall out of a bush.
static func back_ivy(k: TownKit) -> void:
	M.vine(k, Vector3(0, 0.3, 0), Vector3(0.25, 4.7, 0), 0.0, 1.5, M.PETALS, 38, 2.0)
	M.bush(k, Vector3(0.1, 0.3, 0.3), Vector3(1.7, 0.9, 0.9), [M.PETALS[0], M.PETALS[2]], 4)


# --- The six groups ---------------------------------------------------------------------------

## The lantern maker's, the market's first house on the north side: racks full of lanterns.
static func north_west(k: TownKit) -> void:
	house(k, 1.1, 4.6, {"floors": 3, "stone": Color("ffe8c8"), "wall": Color("fff2da"), "wood": M.WOOD, "cols": TownKit.ROOFS.azure, "awning": [Color("4f9cff"), Color("fff6e6")], "door": -1.2, "shop": 1.0, "leaf": Color("3f78d6"), "boxes": true, "side": -1.0})
	turret(k, Vector3(-2.3, 0, 2.0), 1.35, 8.6, Color("ffdcae"), TownKit.ROOFS.amber, 0.6, 2.1, [-1.45, -0.5, 0.45])
	for i in 7:
		M.paper(k, Vector3(-0.85 + i * 0.66, 2.62, FRONT + 1.12), 0.6, M.RAINBOW[i], i % 3, i % 3 == 1, 0.1, 6)
	for i in 4:
		M.paper(k, Vector3(-3.35 + i * 0.32, 3.3 - 0.9 * (i % 2), FRONT - 0.3 + i * 0.1), 0.55, M.RAINBOW[(i * 2 + 1) % 7], i % 2, false, 0.05, 6)
	M.pot(k, Vector3(2.95, 0, FRONT + 0.55), 0.4, [M.PETALS[4], M.PETALS[1]])


## A baker's under a green roof, an arch with steps, a tall blue house.
static func north_middle(k: TownKit) -> void:
	house(k, -3.0, 3.9, {"z": FRONT - 0.5, "floors": 2, "stone": Color("ffe4c4"), "wall": Color("ffe9cc"), "wood": Color("a0633c"), "roof": "eave", "cols": TownKit.ROOFS.moss, "awning": [Color("86c95e"), Color("fffbe8")], "door": 1.0, "shop": -0.75, "boxes": true, "leaf": Color("5a9f56")})
	passage(k, 0.0, 2.1, TownKit.IVORY, Color("ffe2d6"), TownKit.ROOFS.rose)
	house(k, 3.0, 3.9, {"floors": 3, "stone": TownKit.IVORY, "wall": Color("d8ecff"), "roof": "gable", "cols": TownKit.ROOFS.azure, "frame": Color("ffffff"), "leaf": Color("e2607f"), "door": -0.9, "shop": 0.85, "shutters": Color("3f78d6"), "balcony": 2})
	M.vine(k, Vector3(4.75, 0.4, FRONT + 0.1), Vector3(4.55, 5.6, FRONT + 0.3), 0.0, 1.1, [M.PETALS[0], M.PETALS[1]], 46, 3.0)
	k.barrel(Vector3(-4.6, 0, FRONT + 0.1), 0.4, 0.9, M.WOOD)
	M.sack(k, Vector3(-3.75, 0, FRONT + 0.1), 0.9)
	M.pot(k, Vector3(3.0, 0, FRONT + 0.5), 0.36, [M.PETALS[2], M.PETALS[1]])


## A flower seller's with a garden for a roof, a slim plum tower house.
static func north_east(k: TownKit) -> void:
	house(k, -2.35, 5.0, {"floors": 2, "stone": Color("ffe9ef"), "wall": Color("fff4f6"), "roof": "flat", "frame": Color("e2607f"), "rail": Color("ffffff"), "awning": [Color("ff8fb4"), Color("ffffff")], "door": 1.35, "shop": -1.0, "boxes": true})
	house(k, 2.35, 4.2, {"z": FRONT - 0.3, "floors": 3, "stone": Color("e6dcf6"), "wall": Color("fff2da"), "wood": Color("7a4a8a"), "frame": Color("6d4a9a"), "roof": "hip", "cols": TownKit.ROOFS.plum, "door": -1.0, "shop": 0.9, "balcony": 1, "flank": 1.0})
	M.flower_cart(k, Vector3(-3.6, 0, FRONT + 1.0), 0.12, Color("8fd6c0"), [M.PETALS[0], M.PETALS[2], M.PETALS[4], M.PETALS[1]])
	M.pot(k, Vector3(0.35, 0, FRONT + 0.5), 0.42, [M.PETALS[2], M.PETALS[3]])
	M.pot(k, Vector3(-1.9, 0, FRONT + 0.75), 0.32, [M.PETALS[4], M.PETALS[1]])


## The tea house across from the lantern maker's.
static func south_west(k: TownKit) -> void:
	house(k, -1.2, 4.6, {"floors": 2, "stone": Color("ffe8cc"), "low": Color("fff3d6"), "wall": Color("dcf7ee"), "wood": Color("c0704a"), "frame": Color("c0704a"), "roof": "hip", "cols": TownKit.ROOFS.teal, "awning": [Color("38b8ac"), Color("fffbe8")], "door": 1.1, "shop": -0.9, "balcony": 1, "leaf": Color("2f9fa6"), "side": 1.0})
	turret(k, Vector3(2.35, 0, 1.9), 1.4, 7.4, Color("ffd2cc"), TownKit.ROOFS.rose, 0.5, 2.0, [1.45, 0.5, -0.45])
	k.bench(Vector3(-2.2, 0, FRONT + 0.75), Basis.IDENTITY, 1.9, Color("c0744a"))
	M.pot(k, Vector3(-3.35, 0, FRONT + 0.5), 0.38, [M.PETALS[0], M.PETALS[1]])
	M.paper(k, Vector3(0.75, 3.0, FRONT + 1.05), 0.7, M.RAINBOW[4], 0, true)
	M.paper(k, Vector3(-3.1, 3.0, FRONT + 1.05), 0.7, M.RAINBOW[0], 0, true)


## A tailor's and a book binder's, a bridge room between.
static func south_middle(k: TownKit) -> void:
	house(k, -3.0, 3.9, {"floors": 3, "stone": Color("ffe8cc"), "low": Color("ffdcc0"), "wall": Color("ffe9b8"), "wood": Color("c07a50"), "roof": "gable", "cols": TownKit.ROOFS.plum, "door": 1.0, "shop": -0.8, "awning": [Color("b98aff"), Color("fffbe8")], "boxes": true, "leaf": Color("7a56c8")})
	passage(k, 0.0, 2.1, Color("ffeedd"), Color("d4f2ff"), TownKit.ROOFS.teal)
	house(k, 3.0, 3.9, {"z": FRONT - 0.5, "floors": 2, "stone": Color("ffeedd"), "low": Color("fff6e4"), "wall": Color("ffdde4"), "roof": "eave", "cols": TownKit.ROOFS.rose, "frame": Color("b8607a"), "door": -0.95, "shop": 0.8, "shutters": Color("f08aa0"), "leaf": Color("e2607f")})
	k.crate(Vector3(4.4, 0, FRONT + 0.1), 0.7, 0.3, M.WOOD)
	k.crate(Vector3(3.6, 0, FRONT + 0.15), 0.55, -0.2, M.WOOD)
	M.cat(k, Vector3(4.4, 0.7, FRONT + 0.1), -0.4, Color("f4eee6"), false)
	M.pot(k, Vector3(-3.0, 0, FRONT + 0.5), 0.38, [M.PETALS[4], M.PETALS[1]])


## A roof garden over the toy maker's and a tall amber house.
static func south_east(k: TownKit) -> void:
	house(k, -2.4, 4.4, {"floors": 3, "stone": Color("ffe8cc"), "low": Color("fff0cc"), "wall": Color("e2f5cc"), "wood": Color("c98a58"), "roof": "gable", "cols": TownKit.ROOFS.moss, "door": -1.05, "shop": 0.8, "balcony": 1, "flank": -1.0, "awning": [Color("ffb03c"), Color("fffbe8")], "leaf": Color("5a9f56")})
	house(k, 2.35, 4.9, {"z": FRONT - 0.2, "floors": 2, "stone": Color("ffeedd"), "low": Color("fff4f0"), "wall": Color("ffd3e2"), "roof": "flat", "frame": Color("d07a9e"), "rail": Color("ffffff"), "door": 1.4, "shop": -0.9, "boxes": true})
	k.barrel(Vector3(0.05, 0, FRONT + 0.5), 0.42, 0.95, M.WOOD)
	M.cat(k, Vector3(0.05, 0.95, FRONT + 0.5), 0.3, Color("8a86a8"))
	M.pot(k, Vector3(4.5, 0, FRONT + 0.4), 0.42, [M.PETALS[0], M.PETALS[2]])
