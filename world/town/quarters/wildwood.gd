extends RefCounted
## Shapes of the glowing wood, drawn with a TownKit `k`: great trees with light in their
## bark, tree houses, bell flowers, ferns, rune stones, the white stag. Fronts face +z.

const Wild := preload("res://world/town/quarters/wild_kit.gd")
const House := preload("res://world/town/quarters/mushroom_house.gd")

## Crowns, dark below and light on top, and the light in the veins under them.
const AQUA := [Color("35b8b8"), Color("b8fff0"), Color("6ff5e4")]
const LILAC := [Color("8f6ae0"), Color("e6d0ff"), Color("c49cff")]
const BLUSH := [Color("ee7fb0"), Color("ffe0ec"), Color("ff9fd0")]
const BARK := Color("cdb6d2")
const BARK_LOW := Color("9680aa")


## The trunk's radius at height `y` and angle `a`: buttress roots at the foot, a fluted bole.
static func _girth(r: float, y: float, a: float, roots: int) -> float:
	var ridge := pow(0.5 + 0.5 * cos(a * roots), 2.0)
	return r * (0.60 + 0.40 * exp(-y / 1.8)) * (1.0 + (1.35 * exp(-y / 0.55) + 0.14) * ridge)


## Where the trunk's middle is at height `y`.
static func _spine(y: float, lean: Vector3, h: float) -> Vector3:
	var t := y / h
	return Vector3(0.35 * sin(t * 5.0), y, 0.30 * sin(t * 4.0 + 1.0) - 0.25) + lean * t * t - Vector3(0, 0, 0.0025 * y)


## A point on the bark, `out` metres off it.
static func on_bark(r: float, y: float, a: float, lean: Vector3, h: float, roots := 6, out := 0.0) -> Vector3:
	var g := _girth(r, y, a, roots) + out
	return _spine(y, lean, h) + Vector3(sin(a + y * 0.10) * g, 0, cos(a + y * 0.10) * g)


## A great old tree, `h` to its crown's middle: roots, veins of light, boughs, clouds of
## leaves in `cols` ([dark, light, glow]) and strands of blossom hanging from them.
static func great_tree(k: TownKit, h: float, r: float, cols: Array, o := {}) -> void:
	var lean: Vector3 = o.get("lean", Vector3.ZERO)
	var turn: float = o.get("turn", 0.0)
	var roots: int = o.get("roots", 6)
	var spread: float = o.get("spread", 5.2)
	var sides := roots * 4
	var trunk_h := h * 0.80
	var levels := [0.0, 0.12, 0.35, 0.75, 1.4, 2.6, 4.4, 6.8, trunk_h]
	k.of(TownKit.PAINT, func() -> void:
		var base := k.v.size()
		for y: float in levels:
			for i in sides + 1:
				var a := TAU * i / sides
				var p := on_bark(r, y, a, lean, h, roots)
				var ridge := pow(0.5 + 0.5 * cos(a * roots), 2.0)
				var around := a + y * 0.10
				var normal := Vector3(sin(around), 0.5 * exp(-y / 0.9), cos(around)) + Vector3(cos(around), 0, -sin(around)) * 0.55 * sin(a * roots)
				k._p(p, normal, BARK_LOW.lerp(BARK, clampf(0.25 + 0.55 * ridge + y * 0.05, 0.0, 1.0)))
		for j in levels.size() - 1:
			for i in sides:
				var q := base + j * (sides + 1) + i
				k._face(q, q + sides + 1, q + sides + 2, q + 1)
		# The roots run on over the ground.
		for i in roots:
			var a := TAU * i / roots
			var g := _girth(r, 0.12, a, roots)
			var side := a + 0.35 * sin(i * 2.3 + turn)
			var from := Vector3(sin(a) * g * 0.66, 0.16, cos(a) * g * 0.66 - 0.05)
			k.tube([from, from + Vector3(sin(a), 0, cos(a)) * r * 0.85 + Vector3(0, -0.06, 0), from + Vector3(sin(a), 0, cos(a)) * r * 1.05 + Vector3(sin(side), 0, cos(side)) * r * 0.6 + Vector3(0, -0.20, 0)], [r * 0.15, r * 0.12, 0.03], BARK.darkened(0.06), 6, BARK)
		# Boughs.
		for i in 5:
			var a := turn + TAU * i / 5.0
			var from := _spine(trunk_h * (0.80 + 0.04 * i), lean, h)
			var to := _spine(h, lean, h) + Vector3(sin(a) * spread * 0.95, -h * 0.02 + 0.5 * sin(i * 2.0), cos(a) * spread * 0.95)
			k.tube([from, from.lerp(to, 0.5) + Vector3(0, 0.5, 0), to], [r * 0.34, r * 0.22, r * 0.08], BARK.darkened(0.12), 6))
	# Light in the bark, winding up between the ridges, forking.
	k.of(TownKit.MAGIC, func() -> void:
		var light: Color = cols[2]
		for i in roots:
			var a := TAU * (i + 0.5) / roots
			var pts := []
			var rad := []
			for j in 9:
				var y := 0.10 + 0.085 * j * j * (1.0 + 0.2 * (i % 2))
				pts.append(on_bark(r, y, a + 0.13 * sin(j * 1.9 + i) * minf(1.0, y), lean, h, roots, 0.015))
				rad.append(lerpf(0.075, 0.022, j / 8.0))
			k.tube(pts, rad, light, 4, light.lightened(0.35))
			var fork := []
			for j in 5:
				var y := 1.1 + 0.42 * j
				fork.append(on_bark(r, y, a + 0.13 * sin(3.4 + i) * (1.0 - j * 0.25) + 0.085 * j * (1.0 if i % 2 else -1.0), lean, h, roots, 0.02))
			k.tube(fork, [0.04, 0.045, 0.04, 0.03, 0.012], light, 4))
	# The crown: clouds of leaves, the lower ones reaching out.
	var top := _spine(h, lean, h)
	var low: Color = cols[0]
	var high: Color = cols[1]
	k.foliage(top + Vector3(0, spread * 0.52, 0), Vector3(spread * 1.6, spread * 1.1, spread * 1.6), high, low.lerp(high, 0.35), 1.5, turn, 11, 7)
	for i in 6:
		var a := turn + TAU * i / 6.0
		var size := spread * (1.02 + 0.14 * sin(i * 2.1))
		k.foliage(top + Vector3(sin(a) * spread * 0.86, 0.35 * sin(i * 1.7) - 0.1, cos(a) * spread * 0.86), Vector3(size, size * 0.72, size), low.lerp(high, 0.62), low, 1.6, a, 9, 6)
	# Strands of blossom and drops of light under it.
	var free := k.sway
	var strands: int = o.get("strands", 14)
	k.sway = 1.6
	for i in strands:
		var a := turn + TAU * i / strands + 0.15 * sin(i * 3.1)
		var out := spread * (0.78 + 0.50 * Wild.dice(i, r))
		var long: float = float(o.get("long", 3.2)) * (0.6 + 0.6 * Wild.dice(i, r + 3.0))
		var hook := top + Vector3(sin(a) * out, -spread * 0.22, cos(a) * out)
		k.foliage(hook - Vector3(0, long * 0.5, 0), Vector3(0.48, long, 0.48), low.lerp(high, 0.5), high, 4.0, i, 5, 4)
		if i % 2 == 0:
			var drop := hook - Vector3(0, long + 0.35, 0)
			k.of(TownKit.MAGIC, func() -> void: k.lathe(drop, [[0.0, -0.26], [0.13, 0.0], [0.0, 0.22]], cols[2], 5, (cols[2] as Color).lightened(0.4), true))
			if i % 4 == 0:
				k.light(drop, cols[2], 0.9)
	k.sway = free


# --- Tree houses ------------------------------------------------------------------------------

## A round hut of planks under a pointed roof, its door and window lit.
static func hut(k: TownKit, foot: Vector3, yaw: float, r: float, h: float, roof: Array, door := Color("e4566e"), bend := 0.3) -> void:
	k.on(foot, yaw, func() -> void:
		var wall := [[r * 0.94, 0.0], [r * 1.04, h * 0.45], [r * 0.92, h]]
		k.tower(Vector3.ZERO, wall, Color("e6c79c"), TownKit.WOOD, 12, Color("f6dfb8"))
		k.hat(Vector3(0, h - 0.05, 0), r * 1.42, r * 1.75, roof, bend, 0.6, 12)
		House.door(k, House.on_wall(wall, 0.0, 0.0, 0.05), Basis.IDENTITY, minf(0.72, h * 0.36), door, House.FRAME, 0)
		for a: float in [-1.15, 1.15]:
			House.window(k, House.on_wall(wall, a, h * 0.55), House.turn_to(a), r * 0.24, House.FRAME, [Color("ff9fcf"), Color("ffffff")]))


## A little round house hung in the air on a rope from `hook`.
static func pod(k: TownKit, hook: Vector3, long: float, yaw: float, r: float, roof: Array) -> void:
	var mid := hook - Vector3(0, long, 0)
	k.of(TownKit.PAINT, func() -> void: k.post(hook, mid + Vector3(0, r * 1.7, 0), 0.05, 0.05, Color("e8d3a4"), 4))
	k.on(mid, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void: k.ball(Vector3.ZERO, Vector3(r * 2.0, r * 1.8, r * 2.0), Color("ffeccb"), Color("d9ac78"), 11, 7))
		k.hat(Vector3(0, r * 0.42, 0), r * 1.22, r * 1.35, roof, 0.18, 2.0, 11)
		House.window(k, Vector3(0, -r * 0.10, r * 0.93), Basis.IDENTITY, r * 0.40, House.FRAME)
		House.window(k, Vector3(-r * 0.90, -r * 0.05, 0.1), House.turn_to(-1.5), r * 0.24, House.FRAME)
		k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(0, -r * 0.80, 0), [[0.0, -r * 0.35], [r * 0.30, -r * 0.08], [r * 0.46, 0.04]], House.FRAME, 8))
		k.lantern(Vector3(0, -r * 1.1, 0), TownKit.WARM_LIGHT, 0.9))


## A swaying bridge of planks on ropes from `a` to `b`.
static func rope_bridge(k: TownKit, a: Vector3, b: Vector3, wide: float, sag: float) -> void:
	var along := (b - a).normalized()
	var side := Vector3(-along.z, 0, along.x).normalized()
	var n := int(a.distance_to(b) / 0.42)
	var spot := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
	k.of(TownKit.PAINT, func() -> void:
		for i in n:
			var t := (i + 0.5) / n
			k.box(spot.call(t), Vector3(wide * (1.0 + 0.05 * sin(i * 2.7)), 0.07, 0.30), Wild.PLANK.lightened(0.20 * Wild.dice(i, 4.0)), Basis(Vector3.UP, atan2(along.x, along.z)), 0.1)
		for s: float in [-1.0, 1.0]:
			var pts := []
			var rad := []
			for i in 9:
				var t := i / 8.0
				var p: Vector3 = (spot.call(t) as Vector3) + side * s * wide * 0.54
				pts.append(p + Vector3(0, 0.95, 0))
				rad.append(0.045)
				k.post(p, p + Vector3(0, 0.95, 0), 0.022, 0.022, Color("e8d3a4"), 3)
			k.tube(pts, rad, Color("e8d3a4"), 4))
	for i in 3:
		var t := (i + 1) * 0.25
		k.lantern((spot.call(t) as Vector3) + side * wide * 0.54 + Vector3(0, 0.02, 0), [Color("8ff0e4"), TownKit.WARM_LIGHT, Color("ff9fd0")][i], 0.9)


# --- What grows below -------------------------------------------------------------------------

## A slim tree of the wood, 5 to 6 m: a bent pale trunk, bright leaves low enough to be seen.
static func glow_tree(k: TownKit, cols: Array) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.tube([Vector3.ZERO, Vector3(0.22, 1.1, 0), Vector3(-0.05, 2.4, 0.08), Vector3(0.12, 3.7, 0)], [0.34, 0.20, 0.16, 0.08], BARK, 7, BARK.lightened(0.2))
		k.tube([Vector3(0, 2.2, 0.05), Vector3(0.7, 2.9, 0.3), Vector3(1.2, 3.4, 0.4)], [0.11, 0.08, 0.04], BARK, 5)
		k.tube([Vector3(0, 2.5, 0.05), Vector3(-0.7, 3.1, -0.2), Vector3(-1.2, 3.5, -0.4)], [0.11, 0.08, 0.04], BARK, 5))
	k.of(TownKit.MAGIC, func() -> void: k.tube([Vector3(0.26, 0.1, 0.22), Vector3(0.36, 0.8, 0.10), Vector3(0.18, 1.5, 0.17), Vector3(0.05, 2.3, 0.22)], [0.045, 0.04, 0.035, 0.01], cols[2], 4))
	var low: Color = cols[0]
	var high: Color = cols[1]
	k.foliage(Vector3(0.1, 4.8, 0), Vector3(3.0, 2.4, 3.0), high, low.lerp(high, 0.45), 3.0, 0.0, 10, 6)
	k.foliage(Vector3(1.3, 3.95, 0.4), Vector3(2.1, 1.6, 2.1), high.lerp(low, 0.15), low.lerp(high, 0.2), 3.2, 1.0, 9, 6)
	k.foliage(Vector3(-1.3, 4.1, -0.35), Vector3(2.2, 1.7, 2.2), high.lerp(low, 0.15), low.lerp(high, 0.2), 3.2, 2.0, 9, 6)
	k.sway = 1.5
	k.of(TownKit.MAGIC, func() -> void:
		for i in 5:
			var a := i * 2.4 + 0.6
			var p := Vector3(cos(a) * 1.5, 2.9 - 0.35 * (i % 3), sin(a) * 1.1)
			k.lathe(p, [[0.0, -0.17], [0.085, 0.0], [0.0, 0.15]], cols[2], 5, (cols[2] as Color).lightened(0.4), true))
	k.sway = 0.0


## A tall shining mushroom with a small one at its foot.
static func glow_shroom(k: TownKit, cap: Array, light: Color) -> void:
	for s: Array in [[Vector3.ZERO, 1.30, 3.0, 0.15], [Vector3(1.15, 0, 0.5), 0.62, 1.35, -0.12], [Vector3(-0.75, 0, 0.8), 0.40, 0.8, 0.1]]:
		var foot: Vector3 = s[0]
		var r: float = s[1]
		var h: float = s[2]
		var bend: float = s[3]
		var top := foot + Vector3(bend * 0.6, h * 0.82, 0)
		k.of(TownKit.PAINT, func() -> void: k.tube([foot, foot + Vector3(bend, h * 0.42, 0), top + Vector3(0, r * 0.2, 0)], [r * 0.28, r * 0.17, r * 0.17], Color("d6ccf0"), 7, Color("fbf4ff")))
		k.of(TownKit.CRYSTAL, func() -> void: k.lathe(top, [[r * 0.94, -r * 0.10], [r, 0.0], [r * 0.90, r * 0.34], [r * 0.58, r * 0.64], [0.0, r * 0.78]], cap[0], 12, cap[1]))
		k.of(TownKit.MAGIC, func() -> void:
			k.lathe(top, [[r * 0.17, r * 0.12], [r * 0.94, -r * 0.10]], light.lightened(0.2), 12, light)
			for i in 6:
				var a := TAU * i / 6.0 + r
				var up := 0.36 if i % 2 else 0.62
				var out := 0.88 if i % 2 else 0.56
				k.ball(top + Vector3(cos(a) * r * out, r * up, sin(a) * r * out), Vector3(0.24, 0.14, 0.24) * r, light.lightened(0.55), light.lightened(0.4), 6, 3, Basis(Vector3(-sin(a), 0, cos(a)), -0.9 if i % 2 else -0.5)))
	k.light(Vector3(0.1, 2.2, 0), light, 1.2)


## Bell flowers taller than a hero, light in every bell.
static func bells(k: TownKit, col: Color, light: Color) -> void:
	k.sway = 0.8
	for s: Array in [[0.0, 3.0, 1.0], [2.3, 2.2, 0.8]]:
		var turn := Basis(Vector3.UP, s[0])
		var h: float = s[1]
		var size: float = s[2]
		var pts := [Vector3.ZERO, turn * Vector3(0.10, h * 0.45, 0), turn * Vector3(0.32, h * 0.85, 0), turn * Vector3(0.85, h, 0), turn * Vector3(1.40, h * 0.90, 0), turn * Vector3(1.75, h * 0.72, 0)]
		k.of(TownKit.PAINT, func() -> void:
			k.tube(pts, [0.09, 0.07, 0.055, 0.04, 0.03, 0.015], Color("3f9f86"), 4, Color("8fe0a8"))
			for i in 3:
				var a := float(s[0]) + i * 2.1
				var out := Vector3(cos(a), 0, sin(a))
				var across := Vector3(-out.z, 0, out.x) * 0.20
				var mid := out * 0.50 + Vector3(0, 0.75, 0)
				k.tri(mid - across, out * 1.15 + Vector3(0, 0.62, 0), mid + across, Color("5fc79a"), Color("b8f5c0"), Color("5fc79a"))
				k.tri(mid + across, Vector3.ZERO, mid - across, Color("5fc79a"), Color("2f8a78"), Color("5fc79a")))
		for i in 3:
			var hook: Vector3 = pts[3 + i] if i < 2 else pts[5]
			var r := (0.30 - 0.045 * i) * size
			var top := hook - Vector3(0, 0.10, 0)
			k.of(TownKit.CRYSTAL, func() -> void: k.lathe(top, [[r * 1.25, -r * 2.0], [r * 0.85, -r * 1.55], [r * 0.78, -r * 0.8], [r * 0.45, -r * 0.15], [0.02, 0.0]], col.lightened(0.30), 6, col))
			k.of(TownKit.MAGIC, func() -> void: k.ball(top - Vector3(0, r * 1.75, 0), Vector3.ONE * r * 0.75, light.lightened(0.3), light, 5, 3))
		k.light((pts[4] as Vector3) - Vector3(0, 0.6, 0), light, 0.9 * size)
	k.sway = 0.0


## Ferns with curled young fronds.
static func fern(k: TownKit, low: Color, top: Color, light: Color) -> void:
	k.sway = 0.9
	k.of(TownKit.PAINT, func() -> void:
		for i in 7:
			var a := i * TAU / 7.0 + 0.2 * sin(i * 2.0)
			var out := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-sin(a), 0, cos(a))
			var long := 0.95 + 0.25 * Wild.dice(i, 3.0)
			var base := k.v.size()
			for j in 5:
				var t := j / 4.0
				var p := out * long * t + Vector3(0, long * (1.05 * t - 0.75 * t * t) + 0.02, 0)
				var w := 0.20 * sin(minf(1.0, t * 0.9 + 0.12) * PI)
				var tone := low.lerp(top, t)
				k._p(p - side * w + Vector3(0, 0.05, 0), Vector3(0, 1, 0) + side * 0.4, tone, Vector2(j * 1.5, 0.16))
				k._p(p, Vector3.UP, tone.darkened(0.10), Vector2(j * 1.5, 0.16))
				k._p(p + side * w + Vector3(0, 0.05, 0), Vector3(0, 1, 0) - side * 0.4, tone, Vector2(j * 1.5, 0.16))
			for j in 4:
				var q := base + j * 3
				k._face(q, q + 3, q + 4, q + 1)
				k._face(q + 1, q + 4, q + 5, q + 2)
		for i in 2:
			var a := i * 2.6 + 0.9
			var out := Vector3(cos(a), 0, sin(a))
			var h := 0.80 + 0.25 * i
			var pts := [out * 0.05, out * 0.12 + Vector3(0, h * 0.7, 0)]
			var rad := [0.05, 0.045]
			for j in 7:
				var b := j * 0.85
				var r := 0.16 * (1.0 - j / 8.5)
				pts.append(out * (0.12 + 0.16 - cos(b) * r) + Vector3(0, h + sin(b) * r, 0))
				rad.append(0.042 - j * 0.004)
			k.tube(pts, rad, low.lerp(top, 0.4), 4, top))
	k.of(TownKit.MAGIC, func() -> void:
		for i in 2:
			var a := i * 2.6 + 0.9
			k.ball(Vector3(cos(a), 0, sin(a)) * 0.32 + Vector3(0, 0.80 + 0.25 * i, 0), Vector3.ONE * 0.10, light, light, 5, 3))
	k.sway = 0.0


## Crystals grown out of the ground together.
static func cluster(k: TownKit, cols: Array) -> void:
	for i in 6:
		var a := i * 2.4
		var out := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 0 else 0.42)
		k.crystal(out - Vector3(0, 0.1, 0), 0.24 - 0.022 * i, 1.7 - 0.20 * i, cols[i % cols.size()], Basis(Vector3(sin(a), 0, -cos(a)), 0.0 if i == 0 else 0.42), 6)
	k.light(Vector3(0, 0.8, 0), cols[0], 1.0)


## Motes of light in the air: small diamonds drifting.
static func motes(k: TownKit, cols: Array) -> void:
	k.of(TownKit.MAGIC, func() -> void:
		for i in 7:
			var a := i * 2.4
			var p := Vector3(cos(a) * 0.75 * sqrt(i + 0.4), 0.7 + 3.1 * Wild.dice(i, 8.0), sin(a) * 0.75 * sqrt(i + 0.4))
			var r := 0.045 + 0.04 * Wild.dice(i, 2.0)
			k.sway = 4.0 + 3.0 * Wild.dice(i, 6.0)
			var col: Color = cols[i % cols.size()]
			k.lathe(p, [[0.0, -r * 1.7], [r, 0.0], [0.0, r * 1.7]], col, 4, col.lightened(0.5), true))
	k.sway = 0.0


## A fallen trunk along x under moss, hollow at its ends, mushrooms on it.
static func fallen_log(k: TownKit, long: float, r: float, cap: Array, light: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.tube([Vector3(-long * 0.5, r * 0.85, 0.05), Vector3(-long * 0.15, r * 0.78, 0), Vector3(long * 0.2, r * 0.8, -0.08), Vector3(long * 0.5, r * 0.72, 0.05)], [r * 1.08, r, r * 0.96, r * 0.82], BARK_LOW, 11, BARK, 0.0, 0.0)
		for s: Array in [[-long * 0.5, r * 1.08, r * 0.85, 1.0], [long * 0.5, r * 0.82, r * 0.72, -1.0]]:
			var turn := Basis(Vector3.BACK, PI * 0.5 * float(s[3]))
			k.lathe(Vector3(s[0], s[2], 0.05), [[float(s[1]), 0.0], [float(s[1]) * 0.74, 0.02]], Color("f0d8b0"), 11, Color(0, 0, 0, 0), false, turn)
			k.lathe(Vector3(s[0], s[2], 0.05), [[float(s[1]) * 0.74, 0.02], [0.0, 0.03]], Color("5a4468"), 11, Color(0, 0, 0, 0), false, turn)
		k.post(Vector3(long * 0.12, r * 1.4, 0), Vector3(long * 0.22, r * 2.5, 0.3), r * 0.30, r * 0.16, BARK, 6))
	for i in 5:
		var x := (i - 2) * long * 0.19
		k.foliage(Vector3(x, r * 1.62, 0.1 * sin(i * 2.0)), Vector3(long * 0.26, r * 0.7, r * 1.7), Color("9be88a"), Color("3fa07a"), 2.8, i, 8, 4)
	for s: Array in [[-0.30, 0.44, 0.8], [-0.17, 0.28, 0.5], [0.34, 0.36, 0.7]]:
		var foot := Vector3(float(s[0]) * long, r * 1.75, r * 0.35)
		k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[0.10, -0.1], [0.07, float(s[2]) * 0.8]], Color("fbf4ff"), 5))
		k.of(TownKit.CRYSTAL, func() -> void: k.lathe(foot + Vector3(0, float(s[2]) * 0.75, 0), [[0.06, 0.05], [float(s[1]), 0.0], [float(s[1]) * 0.8, float(s[1]) * 0.5], [0.0, float(s[1]) * 0.8]], cap[0], 8, cap[1]))
	k.light(Vector3(-0.28 * long, r * 2.6, r * 0.3), light, 0.8)


# --- The spring -------------------------------------------------------------------------------

## A standing stone with a rune of light on both faces.
static func rune_stone(k: TownKit, foot: Vector3, yaw: float, h: float, col: Color, sign_no: int) -> void:
	k.on(foot, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.box(Vector3(0, h * 0.5, 0), Vector3(0.95, h, 0.42), Wild.STONE_COL, Basis(Vector3.BACK, 0.05 * sin(sign_no * 2.0)), 0.25, 0.72)
			k.box(Vector3(0, 0.10, 0), Vector3(1.25, 0.3, 0.75), Wild.STONE_LOW, Basis.IDENTITY, 0.2, 0.9))
		k.foliage(Vector3(0.05, h + 0.02, 0), Vector3(0.85, 0.24, 0.5), Wild.MOSS, Wild.MOSS_LOW, 3.0, sign_no, 7, 3)
		var signs := [
			[[-0.18, 0.72, 0.0, 0.85], [0.0, 0.85, 0.18, 0.72], [0.0, 0.85, 0.0, 0.35], [-0.16, 0.48, 0.16, 0.48]],
			[[-0.16, 0.80, 0.16, 0.62], [0.16, 0.62, -0.16, 0.48], [-0.16, 0.48, 0.16, 0.32]],
			[[0.0, 0.84, 0.18, 0.62], [0.18, 0.62, 0.0, 0.40], [0.0, 0.40, -0.18, 0.62], [-0.18, 0.62, 0.0, 0.84], [0.0, 0.40, 0.0, 0.28]],
			[[-0.14, 0.84, -0.14, 0.34], [-0.14, 0.62, 0.16, 0.84], [-0.14, 0.62, 0.16, 0.36]]]
		k.of(TownKit.MAGIC, func() -> void:
			for face: float in [-1.0, 1.0]:
				for l: Array in signs[sign_no % 4]:
					k.post(Vector3(l[0], float(l[1]) * h, face * 0.215), Vector3(l[2], float(l[3]) * h, face * 0.215), 0.035, 0.035, col, 4)))


## A white stag, about 2.6 m to its antlers' tips, its near foreleg raised; light in the
## antlers and on its brow.
static func stag(k: TownKit, light: Color) -> void:
	var coat := Color("f3f1ff")
	var low := Color("c4c6ee")
	k.of(TownKit.PAINT, func() -> void:
		k.tube([Vector3(0, 1.32, -0.92), Vector3(0, 1.36, -0.72), Vector3(0, 1.36, -0.35), Vector3(0, 1.33, 0.05), Vector3(0, 1.40, 0.42), Vector3(0, 1.62, 0.66), Vector3(0, 1.95, 0.80), Vector3(0, 2.25, 0.88), Vector3(0, 2.42, 0.95)], [0.10, 0.29, 0.33, 0.30, 0.34, 0.27, 0.18, 0.145, 0.13], coat, 10)
		k.tube([Vector3(0, 2.42, 0.86), Vector3(0, 2.44, 1.02), Vector3(0, 2.36, 1.22), Vector3(0, 2.28, 1.40), Vector3(0, 2.26, 1.45)], [0.10, 0.155, 0.12, 0.085, 0.03], coat, 8)
		k.ball(Vector3(0, 2.275, 1.45), Vector3(0.10, 0.08, 0.07), Color("7a7fb8"), Color("7a7fb8"), 6, 4)
		# The mane on its breast, the tail.
		k.ball(Vector3(0, 1.62, 0.78), Vector3(0.42, 0.80, 0.34), Color("ffffff"), low.lightened(0.3), 8, 5, Basis(Vector3.RIGHT, -0.35))
		k.ball(Vector3(0, 1.42, -1.00), Vector3(0.20, 0.36, 0.20), Color("ffffff"), low, 6, 4, Basis(Vector3.RIGHT, -0.5))
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(s * 0.17, 1.25, -0.66), Vector3(s * 0.19, 0.86, -0.62), Vector3(s * 0.17, 0.55, -0.86), Vector3(s * 0.17, 0.05, -0.80)], [0.19, 0.12, 0.065, 0.055], low, 6, coat.lerp(low, 0.4))
			if s < 0.0:
				k.tube([Vector3(s * 0.17, 1.22, 0.44), Vector3(s * 0.18, 0.62, 0.50), Vector3(s * 0.17, 0.05, 0.50)], [0.16, 0.075, 0.055], low, 6, coat.lerp(low, 0.4))
			else:
				k.tube([Vector3(s * 0.17, 1.22, 0.44), Vector3(s * 0.18, 0.98, 0.84), Vector3(s * 0.17, 0.62, 0.72), Vector3(s * 0.17, 0.50, 0.66)], [0.16, 0.085, 0.055, 0.05], low, 6, coat.lerp(low, 0.4))
			k.ball(Vector3(s * 0.24, 2.47, 0.86), Vector3(0.30, 0.10, 0.14), coat, low, 6, 4, Basis(Vector3.BACK, s * 0.35))
			k.ball(Vector3(s * 0.135, 2.43, 1.08), Vector3(0.05, 0.07, 0.07), Color("4a5aa8"), Color("4a5aa8"), 5, 4))
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(Vector3(0, 1.98, 0.81), [[0.20, -0.05], [0.225, 0.0], [0.19, 0.05]], TownKit.TRIM_GOLD, 10, Color(0, 0, 0, 0), false, Basis(Vector3.RIGHT, 0.3)))
	k.of(TownKit.MAGIC, func() -> void:
		var glow := light.lightened(0.35)
		for s: float in [-1.0, 1.0]:
			var beam := [Vector3(s * 0.07, 2.55, 0.94), Vector3(s * 0.26, 2.78, 0.82), Vector3(s * 0.50, 3.02, 0.80), Vector3(s * 0.62, 3.32, 0.90), Vector3(s * 0.52, 3.62, 1.02)]
			k.tube(beam, [0.050, 0.048, 0.042, 0.034, 0.012], glow, 5)
			for b: Array in [[beam[1], Vector3(s * 0.20, 3.05, 1.06)], [beam[2], Vector3(s * 0.42, 3.34, 1.12)], [beam[2], Vector3(s * 0.86, 3.20, 0.66)], [beam[3], Vector3(s * 0.88, 3.52, 0.84)]]:
				k.tube([b[0], (b[0] as Vector3).lerp(b[1], 0.55) + Vector3(0, -0.03, 0), b[1]], [0.036, 0.030, 0.010], glow, 4)
		k.ball(Vector3(0, 2.54, 1.10), Vector3(0.09, 0.09, 0.06), Color("ffffff"), light, 5, 4))
	k.light(Vector3(0, 3.0, 0.9), Color("6f9cff"), 0.9)
