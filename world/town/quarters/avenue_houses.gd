extends RefCounted
## The homes along the avenue (avenue.gd): one way of building a storybook house from its
## measures (HOUSES), and the two round ones. Each stands at its own origin, front at +z.

const Kit := preload("res://world/town/quarters/heart_kit.gd")
const UP := Basis.IDENTITY
const DARK := Color("7a4c36")

## Eight homes, no two alike. "w" wide, "d" deep; "low" and "high" the heights of the ground
## and the upper floor ("out": how far the upper one stands out); "roof" [colours, height,
## "front" or "side": where the gable looks]; "door" [x, colour]; "glass" windows [x, y, w, h]
## with flowers under them; "more" what else it has.
const HOUSES: Array[Dictionary] = [
	{"w": 6.6, "d": 6.0, "low": 2.8, "high": 2.3, "out": 0.35, "stone": Color("f6e3c3"), "wall": Color("ffe9ee"), "roof": ["rose", 4.6, "front"], "door": [-1.7, Color("4f9ac0")],
		"glass": [[1.3, 1.1, 1.5, 1.4], [-2.2, 3.5, 0.8, 1.2], [2.2, 3.5, 0.8, 1.2]], "bays": [6, "x    x"], "blooms": [Color("ff7f9e"), Color("fff2f6")],
		"more": {"balcony": [0.0, 2.0], "chimney": [2.2, -1.4, 9.4], "vine": -3.1, "attic": 1.0}},
	{"w": 8.2, "d": 5.6, "low": 3.2, "high": 0.0, "out": 0.0, "stone": Color("fff4e0"), "wall": Color("fff4e0"), "roof": ["teal", 4.4, "side"], "door": [0.2, Color("e0785a")],
		"glass": [[3.0, 1.0, 1.1, 1.5]], "bays": [6, "/    \\"], "blooms": [Color("ffd35c"), Color("ff9f6e"), Color("fff2f6")],
		"more": {"bay": -2.4, "dormers": [-2.0, 1.6], "chimney": [3.2, -0.8, 9.0], "porch": 0.2, "vine": 3.95}},
	{"round": true, "roof": ["plum", 7.2, "hat"], "door": [0.0, Color("e8a83c")], "wall": Color("efe6ff"), "blooms": [Color("c39bff"), Color("fff2f6"), Color("ffc8ec")]},
	{"w": 5.4, "d": 5.4, "low": 3.0, "high": 4.6, "out": 0.3, "stone": Color("d9d4ea"), "wall": Color("e8f4ff"), "roof": ["azure", 4.2, "front"], "door": [-1.2, Color("d8607c")],
		"glass": [[1.2, 1.1, 1.0, 1.5], [-1.5, 3.55, 0.85, 1.3], [1.5, 3.55, 0.85, 1.3], [1.4, 5.9, 0.8, 1.1]], "bays": [4, "\\  /"], "blooms": [Color("ffd35c"), Color("fff2f6")],
		"more": {"balcony": [-0.6, 5.55], "turret": [3.0, 0.9, 1.35, 7.4, "teal", 0.6], "attic": 0.9, "chimney": [-1.6, -1.6, 12.4]}},
	{"w": 8.4, "d": 5.6, "low": 3.1, "high": 0.0, "out": 0.0, "stone": Color("eaf7df"), "wall": Color("eaf7df"), "roof": ["moss", 4.8, "side"], "door": [2.2, Color("e07aa0")],
		"glass": [], "bays": [4, "    "], "blooms": [Color("ff8fb8"), Color("ffd35c"), Color("c39bff"), Color("fff2f6")],
		"more": {"shop": -1.3, "dormers": [0.0], "chimney": [-3.2, -1.0, 8.6], "vine": 4.0}},
	{"w": 4.8, "d": 6.0, "low": 2.9, "high": 2.2, "out": 0.3, "stone": Color("fbe2b0"), "wall": Color("fff0c8"), "roof": ["amber", 4.4, "front"], "door": [0.0, Color("5a9f7c")],
		"glass": [[-1.5, 1.2, 0.8, 1.2], [1.5, 1.2, 0.8, 1.2], [0.0, 3.4, 1.5, 1.4]], "bays": [4, "x  x"], "blooms": [Color("ff9f6e"), Color("fff2f6"), Color("ff7f9e")], "shift": -1.6,
		"more": {"wing": [3.9, "wine"], "attic": 0.8, "chimney": [-1.4, -1.6, 9.8]}},
	{"w": 7.0, "d": 5.2, "low": 2.9, "high": 2.0, "out": 0.3, "stone": Color("d8d2e6"), "wall": Color("fff4e0"), "roof": ["wine", 4.0, "side"], "door": [0.3, Color("4a7ac8")],
		"glass": [[2.2, 1.1, 1.1, 1.4], [-0.6, 3.35, 0.9, 1.2], [1.2, 3.35, 0.9, 1.2], [2.8, 3.35, 0.7, 1.0]], "bays": [7, "\\     /"], "blooms": [Color("fff2f6"), Color("9ee8ff"), Color("ff8fb8")],
		"more": {"turret": [-3.1, 1.5, 1.7, 5.6, "azure", -0.8], "porch": 0.3, "chimney": [2.4, -1.0, 9.6]}},
	{"round": true, "roof": ["amber", 5.6, "hat"], "door": [0.0, Color("4fb09a")], "wall": Color("fff0d2"), "blooms": [Color("ff7f9e"), Color("ffd35c"), Color("fff2f6")], "squat": true},
]


static func house(k: TownKit, s: Dictionary) -> void:
	if s.get("round", false):
		_round_house(k, s)
		return
	k.on(Vector3(float(s.get("shift", 0.0)), 0, 0), 0.0, func() -> void: _house(k, s))


static func _house(k: TownKit, s: Dictionary) -> void:
	var w: float = s.w
	var d: float = s.d
	var low: float = s.low
	var high: float = s.high
	var out: float = s.out
	var more: Dictionary = s.more
	var blooms: Array = s.blooms
	var wall: Color = s.wall
	var front := d * 0.5
	var cols: Array = TownKit.ROOFS[s.roof[0]]
	k.block(Vector3(0, 0.2, 0), Vector3(w + 0.5, 0.4, d + 0.5), TownKit.ROCK.lightened(0.1))
	k.block(Vector3(0, low * 0.5 + 0.2, 0), Vector3(w, low, d), s.stone, TownKit.STONE if high > 0.0 else TownKit.PAINT)
	var top := low + 0.2
	var wide := w
	var deep := d
	var bays: Array = s.bays
	if high > 0.0:
		wide = w + out * 2.0
		deep = d + out * 2.0
		k.block(Vector3(0, top + high * 0.5, 0), Vector3(wide, high, deep), wall, TownKit.PAINT)
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, top, 0), Vector3(wide + 0.12, 0.2, deep + 0.12), TownKit.TIMBER))
		Kit.timbers(k, Vector3(0, top + 0.08, deep * 0.5), UP, wide, high - 0.1, bays[0], bays[1], DARK, 0.15)
		for side: float in [-1.0, 1.0]:
			Kit.timbers(k, Vector3(side * wide * 0.5, top + 0.08, 0), Basis(Vector3.UP, side * PI * 0.5), deep, high - 0.1, 3, "/ \\", DARK, 0.15)
		top += high
	else:
		Kit.timbers(k, Vector3(0, 0.4, front), UP, w, low - 0.2, bays[0], bays[1], DARK, 0.15)
		for side: float in [-1.0, 1.0]:
			Kit.timbers(k, Vector3(side * w * 0.5, 0.4, 0), Basis(Vector3.UP, side * PI * 0.5), d, low - 0.2, 3, "/ \\", DARK, 0.15)
	var rise: float = s.roof[1]
	if s.roof[2] == "front":
		k.gable_wall(Vector3(0, top, 0), wide, rise, deep * 0.5, wall)
		k.gable_wall(Vector3(0, top, 0), wide, rise, -deep * 0.5, wall)
		k.gable(Vector3(0, top, 0), wide, deep, rise, cols, TownKit.TRIM_GOLD, 0.34, 0.5)
		k.of(TownKit.PAINT, func() -> void:
			Kit.eaves(k, Vector3(0, top, 0), wide, deep, rise, wall)
			k.box(Vector3(0, top, -deep * 0.5), Vector3(wide, 0.16, 0.16), DARK))
		Kit.pane(k, Vector3(0, top + 0.5, -deep * 0.5), Basis(Vector3.UP, PI), 1.0, 1.4, DARK)
	else:
		k.on(Vector3(0, top, 0), PI * 0.5, func() -> void:
			k.gable_wall(Vector3.ZERO, deep, rise, wide * 0.5, wall)
			k.gable_wall(Vector3.ZERO, deep, rise, -wide * 0.5, wall)
			k.gable(Vector3.ZERO, deep, wide, rise, cols, TownKit.TRIM_GOLD, 0.34, 0.55)
			k.of(TownKit.PAINT, func() -> void: Kit.eaves(k, Vector3.ZERO, deep, wide, rise, wall, 0.34, 0.55)))
	# Windows in the walls to both sides, and high in the gable of a long house.
	for side: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, side * PI * 0.5)
		if not (more.has("wing") and side > 0.0):
			Kit.pane(k, Vector3(side * w * 0.5, 1.2, -0.2), turn, 1.0, 1.4, DARK)
			Kit.window_box(k, Vector3(side * w * 0.5, 1.08, -0.2), turn, 1.4, blooms, 8)
		if high > 0.0:
			Kit.pane(k, Vector3(side * wide * 0.5, low + 0.8, 0), turn, 0.9, 1.2, DARK)
		if s.roof[2] == "side":
			Kit.pane(k, Vector3(side * wide * 0.5, top + rise * 0.18, 0), turn, 0.95, 1.2, DARK)
	for x: float in [-0.27, 0.27]:
		Kit.pane(k, Vector3(x * w, 1.3, -front), Basis(Vector3.UP, PI), 0.95, 1.35, DARK)
	# The door, its step and two pots.
	var dx: float = s.door[0]
	k.door(Vector3(dx, 0.3, front), UP, 1.25, 2.2, s.door[1], TownKit.TRIM_GOLD, DARK)
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(dx, 0.14, front + 0.6), Vector3(2.1, 0.28, 1.0), TownKit.MARBLE.darkened(0.05)))
	for side: float in [-1.0, 1.0]:
		Kit.pot(k, Vector3(dx + side * 1.25, 0, front + 0.85), 0.26, blooms, int(side) + 5)
	k.lantern(Vector3(dx + 0.95, 2.6, front + 0.35), TownKit.WARM_LIGHT, 0.85)
	for g: Array in s.glass:
		var z := front if float(g[1]) < low else deep * 0.5
		if float(g[1]) < low:
			k.window(Vector3(g[0], g[1], z), UP, g[2], g[3], DARK)
		else:
			Kit.pane(k, Vector3(g[0], g[1], z), UP, g[2], g[3], DARK)
		Kit.window_box(k, Vector3(g[0], float(g[1]) - 0.12, z + 0.02), UP, float(g[2]) + 0.4, blooms, int(float(g[0]) * 3.0))
	if more.has("attic"):
		var a: float = more.attic
		Kit.pane(k, Vector3(0, top + rise * 0.2, deep * 0.5), UP, a, a * 1.25, DARK)
	if more.has("balcony"):
		_balcony(k, Vector3(more.balcony[0], more.balcony[1] if float(more.balcony[1]) > low else low + 0.2, deep * 0.5), blooms)
	if more.has("chimney"):
		_chimney(k, more.chimney)
	if more.has("dormers"):
		for x: float in more.dormers:
			k.on(Vector3(x, top + rise * 0.16, deep * 0.5 - 0.75), 0.0, func() -> void:
				k.block(Vector3(0, 0.6, -0.1), Vector3(1.4, 1.2, 1.5), wall, TownKit.PAINT)
				Kit.pane(k, Vector3(0, 0.15, 0.65), UP, 0.8, 1.0, DARK)
				k.gable_wall(Vector3(0, 1.15, 0), 1.4, 1.1, 0.65, wall)
				Kit.cap(k, Vector3(0, 1.15, -0.1), 1.4, 1.6, 1.2, cols))
	if more.has("bay"):
		_bay(k, Vector3(more.bay, 0.2, front), cols, blooms)
	if more.has("porch"):
		_porch(k, Vector3(more.porch, 0, front), cols)
	if more.has("turret"):
		_turret(k, more.turret, front, blooms)
	if more.has("wing"):
		_wing(k, more.wing, w, blooms)
	if more.has("shop"):
		_shop(k, Vector3(more.shop, 0, front), blooms)
	if more.has("vine"):
		var x: float = more.vine
		Kit.climber(k, [Vector3(x, 0.1, front + 0.1), Vector3(x - 0.15 * signf(x), 1.3, front + 0.1), Vector3(x + 0.05, 2.4, front + 0.15), Vector3(x - 0.5 * signf(x), top + 0.2, deep * 0.5 + 0.2)], Vector3(0, 0, 1), blooms, 0.5, int(x))


## A balcony of turned posts, flowers along its rail, a glass door behind it.
static func _balcony(k: TownKit, foot: Vector3, blooms: Array) -> void:
	Kit.pane(k, foot + Vector3(0, 0.12, 0.0), UP, 1.1, 1.75, DARK)
	k.of(TownKit.PAINT, func() -> void:
		k.box(foot + Vector3(0, -0.02, 0.5), Vector3(2.5, 0.16, 1.1), TownKit.TIMBER)
		for s: float in [-1.0, 1.0]:
			k.box(foot + Vector3(s * 0.95, -0.36, 0.35), Vector3(0.16, 0.55, 0.6), DARK, UP, 0.1, 1.4))
	k.of(TownKit.PAINT, func() -> void:
		for i in 6:
			k.post(foot + Vector3(-1.15 + 0.46 * i, 0.05, 0.98), foot + Vector3(-1.15 + 0.46 * i, 0.72, 0.98), 0.055, 0.045, TownKit.IVORY, 5)
		for s: float in [-1.0, 1.0]:
			k.post(foot + Vector3(s * 1.18, 0.72, 0.05), foot + Vector3(s * 1.18, 0.72, 0.98), 0.055, 0.055, TownKit.IVORY, 5)
		k.box(foot + Vector3(0, 0.74, 0.98), Vector3(2.5, 0.1, 0.14), TownKit.IVORY))
	Kit.window_box(k, foot + Vector3(0, 0.62, 0.98), UP, 2.3, blooms, 4)


static func _chimney(k: TownKit, c: Array) -> void:
	var top: float = c[2]
	k.block(Vector3(c[0], top - 2.6, c[1]), Vector3(0.9, 5.2, 0.9), Color("b9a0a8"), TownKit.STONE, 0.86)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(c[0], top, c[1]), Vector3(1.0, 0.22, 1.0), TownKit.ROCK_LOW)
		for s: float in [-1.0, 1.0]:
			Kit.lathe(k, Vector3(float(c[0]) + s * 0.2, top + 0.1, c[1]), [[0.17, 0.0], [0.13, 0.4], [0.18, 0.46]], Color("e08a5e"), 7))


## A bay of windows on a stone foot under its own little roof.
static func _bay(k: TownKit, foot: Vector3, cols: Array, blooms: Array) -> void:
	k.of(TownKit.STONE, func() -> void: k.tower(foot, [[1.35, 0.0], [1.35, 0.85]], TownKit.CREAM, TownKit.STONE, 10))
	k.tower(foot, [[1.25, 0.85], [1.25, 2.75]], TownKit.IVORY, TownKit.PAINT, 10)
	k.of(TownKit.PAINT, func() -> void:
		Kit.lathe(k, foot, [[1.36, 0.8], [1.45, 0.9], [1.3, 0.98]], DARK, 10)
		Kit.lathe(k, foot, [[1.25, 2.6], [1.4, 2.7], [1.4, 2.8]], DARK, 10))
	for i in 3:
		var a := (i - 1) * 0.86
		Kit.pane(k, foot + Vector3(sin(a), 0, cos(a)) * 1.2 + Vector3(0, 1.12, 0), Basis(Vector3.UP, a), 0.72, 1.35, DARK)
		Kit.cushion(k, foot + Vector3(sin(a), 0, cos(a)) * 1.45 + Vector3(0, 1.0, 0), Vector3(1.0, 0.34, 0.5), blooms, 5, 0.13, i)
	k.hat(foot + Vector3(0, 2.8, 0), 1.65, 1.6, cols, 0.0, 0.0, 10)


## A little roof on two posts over the door.
static func _porch(k: TownKit, foot: Vector3, cols: Array) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			Kit.lathe(k, foot + Vector3(s * 1.05, 0, 1.35), [[0.17, 0.0], [0.1, 0.25], [0.1, 2.5], [0.2, 2.75]], TownKit.IVORY, 7))
	k.gable_wall(foot + Vector3(0, 2.75, 0.75), 2.3, 1.3, 0.72, TownKit.IVORY)
	Kit.cap(k, foot + Vector3(0, 2.75, 0.75), 2.3, 1.5, 1.4, cols)
	Kit.star(k, foot + Vector3(0, 3.2, 1.52), UP, 0.28)


## A round turret on a corner: [x, z, radius, height, roof, bend].
static func _turret(k: TownKit, u: Array, front: float, blooms: Array) -> void:
	var r: float = u[2]
	var h: float = u[3]
	var at := Vector3(u[0], 0, u[1])
	k.tower(at, [[r * 1.15, 0.0], [r * 1.02, 0.6], [r, 1.0], [r, h - 1.9]], TownKit.CREAM, TownKit.STONE, 12)
	k.tower(at, [[r, h - 2.0], [r * 1.18, h - 1.6], [r * 1.18, h]], TownKit.IVORY, TownKit.PAINT, 12)
	k.of(TownKit.GOLD, func() -> void: Kit.lathe(k, at, [[r * 1.18, h - 1.66], [r * 1.26, h - 1.58], [r * 1.18, h - 1.5]], TownKit.TRIM_GOLD, 12))
	k.hat(at + Vector3(0, h, 0), r * 1.55, r * 2.9, TownKit.ROOFS[u[4]], u[5], 0.4, 12)
	for i in 3:
		var a := (i - 1) * 1.0
		Kit.pane(k, at + Vector3(sin(a), 0, cos(a)) * r * 1.16 + Vector3(0, h - 1.35, 0), Basis(Vector3.UP, a), 0.55, 1.0, DARK)
	k.window(at + Vector3(0, 1.3, r), UP, 0.7, 1.3, DARK)
	Kit.window_box(k, at + Vector3(0, 1.18, r), UP, 1.0, blooms, 6)


## A lower wing beside the house with a gable of its own: [middle x, roof].
static func _wing(k: TownKit, u: Array, w: float, blooms: Array) -> void:
	var x: float = u[0]
	var wide := (x - w * 0.5) * 2.0
	k.block(Vector3(x, 1.4, -0.3), Vector3(wide, 2.8, 4.6), Color("ffe8dc"), TownKit.PAINT)
	Kit.timbers(k, Vector3(x, 0.1, 2.0), UP, wide, 2.7, 3, "/ \\", DARK, 0.15)
	k.gable_wall(Vector3(x, 2.8, -0.3), wide, 2.8, 2.3, Color("ffe8dc"))
	k.gable(Vector3(x, 2.8, -0.3), wide, 4.6, 2.9, TownKit.ROOFS[u[1]], TownKit.TRIM_GOLD, 0.34, 0.45)
	k.window(Vector3(x, 1.0, 2.0), UP, 1.2, 1.4, DARK)
	Kit.window_box(k, Vector3(x, 0.88, 2.02), UP, 1.7, blooms, 9)
	Kit.star(k, Vector3(x, 3.6, 2.05), UP, 0.3)


## A flower seller's front: a wide window, a striped awning, tiers of pots.
static func _shop(k: TownKit, foot: Vector3, blooms: Array) -> void:
	k.window(foot + Vector3(0, 1.0, 0), UP, 3.0, 1.75, DARK)
	k.of(TownKit.PAINT, func() -> void:
		var n := 9
		var w := 4.0
		for i in n:
			var x0 := foot.x + w * (float(i) / n - 0.5)
			var x1 := foot.x + w * (float(i + 1) / n - 0.5)
			var col := Color("ff8fb0") if i % 2 == 0 else Color("fffaf0")
			k.quad(Vector3(x0, 3.05, foot.z + 0.05), Vector3(x1, 3.05, foot.z + 0.05), Vector3(x1, 2.5, foot.z + 1.3), Vector3(x0, 2.5, foot.z + 1.3), col, col.lightened(0.1))
			k.tri(Vector3(x0, 2.5, foot.z + 1.3), Vector3(x1, 2.5, foot.z + 1.3), Vector3((x0 + x1) * 0.5, 2.18, foot.z + 1.3), col, col, col.darkened(0.06))
		for tier in 2:
			k.box(foot + Vector3(0, 0.62 - 0.36 * tier, 0.45 + 0.5 * tier), Vector3(3.7, 0.1, 0.52), TownKit.TIMBER)
			for s: float in [-1.0, 1.0]:
				k.box(foot + Vector3(s * 1.7, 0.3 - 0.18 * tier, 0.45 + 0.5 * tier), Vector3(0.12, 0.6 - 0.36 * tier, 0.45), DARK))
	for i in 6:
		var tier := i / 3
		Kit.pot(k, foot + Vector3(-1.25 + 1.25 * (i % 3), 0.67 - 0.36 * tier, 0.45 + 0.5 * tier), 0.26, [blooms[i % blooms.size()], (blooms[(i + 1) % blooms.size()] as Color).lightened(0.2)], i, Color("8fc7d8") if i % 2 else Color("d98a5e"))


## A round house under a witch's hat; "squat": low, with a hat down over its ears.
static func _round_house(k: TownKit, s: Dictionary) -> void:
	var squat: bool = s.get("squat", false)
	var cols: Array = TownKit.ROOFS[s.roof[0]]
	var wall: Color = s.wall
	var blooms: Array = s.blooms
	var r := 3.7 if squat else 3.2
	var h := 3.0 if squat else 5.4
	k.tower(Vector3.ZERO, [[r * 1.1, 0.0], [r * 1.03, 0.55], [r, 0.9]], TownKit.ROCK.lightened(0.12), TownKit.STONE, 18)
	if squat:
		k.tower(Vector3.ZERO, [[r, 0.8], [r * 1.04, 1.8], [r, h]], wall, TownKit.PAINT, 18)
	else:
		k.tower(Vector3.ZERO, [[r, 0.8], [r * 0.97, 2.9]], TownKit.CREAM, TownKit.STONE, 18)
		k.tower(Vector3.ZERO, [[r * 0.97, 2.8], [r * 1.12, 3.15], [r * 1.12, h]], wall, TownKit.PAINT, 18)
		k.of(TownKit.PAINT, func() -> void:
			Kit.lathe(k, Vector3.ZERO, [[r * 1.1, 3.08], [r * 1.17, 3.18], [r * 1.12, 3.3]], TownKit.TIMBER, 18)
			for i in 12:
				var a := TAU * (i + 0.5) / 12.0
				k.box(Vector3(sin(a) * r * 1.125, 4.3, cos(a) * r * 1.125), Vector3(0.15, 2.2, 0.1), DARK, Basis(Vector3.UP, a), 0.0))
	k.hat(Vector3(0, h - 0.1, 0), r * 1.5, s.roof[1], cols, 1.5 if squat else 1.1, 2.6 if squat else 0.6, 18)
	k.door(Vector3(0, 0.3, r * 1.0), UP, 1.5, 2.2, s.door[1], TownKit.TRIM_GOLD, DARK)
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 0.14, r + 0.6), Vector3(2.3, 0.28, 1.0), TownKit.MARBLE.darkened(0.05)))
	for side: float in [-1.0, 1.0]:
		var a := side * 0.8
		k.window(Vector3(sin(a) * r, 1.2, cos(a) * r) * Vector3(1.035, 1, 1.035), Basis(Vector3.UP, a), 1.0, 1.35, DARK)
		Kit.window_box(k, Vector3(sin(a) * r, 1.08, cos(a) * r) * Vector3(1.01, 1, 1.01), Basis(Vector3.UP, a), 1.5, blooms, int(side) + 3)
		Kit.pot(k, Vector3(side * 1.4, 0, r + 0.85), 0.3, blooms, int(side) + 7)
		k.lantern(Vector3(side * 1.05, 2.75, r + 0.35), TownKit.WARM_LIGHT, 0.85)
		if not squat:
			var b := side * 0.52
			Kit.pane(k, Vector3(sin(b) * r * 1.12, 3.6, cos(b) * r * 1.12), Basis(Vector3.UP, b), 0.95, 1.3, DARK)
			Kit.window_box(k, Vector3(sin(b) * r * 1.12, 3.48, cos(b) * r * 1.12), Basis(Vector3.UP, b), 1.4, blooms, int(side) + 11)
	Kit.climber(k, [Vector3(-1.4, 0.1, r * 0.98), Vector3(-1.35, 1.6, r * 0.98), Vector3(-0.8, 2.85, r * 1.1), Vector3(0.3, 3.05, r * 1.16), Vector3(1.2, 2.7, r * 1.02)], Vector3(0, 0, 1), blooms, 0.42, 3)
	for a: float in [2.4, 3.9]:
		Kit.pane(k, Vector3(sin(a) * r, 1.4, cos(a) * r) * Vector3(1.035, 1, 1.035), Basis(Vector3.UP, a), 1.0, 1.35, DARK)
	# A dormer looking out of the hat, and a crooked chimney.
	k.on(Vector3(0, h + 0.55, r * 0.72), 0.0, func() -> void:
		k.block(Vector3(0, 0.55, -0.2), Vector3(1.5, 1.2, 1.6), wall, TownKit.PAINT)
		Kit.pane(k, Vector3(0, 0.12, 0.6), UP, 0.85, 1.0, DARK)
		k.gable_wall(Vector3(0, 1.1, 0), 1.5, 1.1, 0.6, wall)
		Kit.cap(k, Vector3(0, 1.1, -0.2), 1.5, 1.7, 1.2, cols))
	k.on(Vector3(-r * 0.62, h + 1.0, -0.4), Basis(Vector3.BACK, 0.12), func() -> void:
		k.block(Vector3(0, 0.9, 0), Vector3(0.8, 2.6, 0.8), Color("b9a0a8"), TownKit.STONE, 0.86)
		k.of(TownKit.PAINT, func() -> void:
			k.box(Vector3(0, 2.25, 0), Vector3(0.95, 0.2, 0.95), TownKit.ROCK_LOW)
			Kit.lathe(k, Vector3(0, 2.3, 0), [[0.24, 0.0], [0.18, 0.45], [0.25, 0.5]], Color("e08a5e"), 7)))
