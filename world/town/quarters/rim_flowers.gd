extends RefCounted
## ทุ่งดอกไม้สายรุ้ง: seven bands of tulips and poppies, a rainbow laid in the grass round a
## lawn with the heart-shaped gate of roses; behind them the glass house in its golden frame,
## a white gazebo and sunflowers taller than people.

const Kit := preload("res://world/town/quarters/rim_kit.gd")
const Lavender := preload("res://world/town/quarters/rim_lavender.gd")
const GOLD_TRIM := TownKit.TRIM_GOLD
const BARK := Color("b28c6a")
const RAINBOW: Array[Color] = [Color("ff5a6a"), Color("ff9a3c"), Color("ffe04a"), Color("ffffff"), Color("6ab8ff"), Color("9a7aff"), Color("ff8ad0")]
## The bands are arcs round this spot (x, z in the place's own measures).
const HUB := Vector2(0.0, 5.0)
const FIRST := 9.0
const BAND := 1.42
## Each band stands so much higher than the one before it (metres), so all seven show.
const RISE := 0.10
const HOUSE := Vector2(-10.5, -17.5)
const GAZEBO := Vector2(11.5, -15.5)


static func build(t: TownBuild) -> void:
	var c := TownPlan.FLOWERS
	var yaw := Kit.inward(c)
	_bands(t, c, yaw)
	await t.pace()
	t.piece("HeartGate", Kit.spot(c, yaw, 0, -0.6), yaw, _heart, {"view": 95.0})
	t.piece("GlassHouse", Kit.spot(c, yaw, HOUSE.x, HOUSE.y), yaw + 0.42, _glass_house, {"view": 130.0})
	await t.pace()
	t.piece("Gazebo", Kit.spot(c, yaw, GAZEBO.x, GAZEBO.y), yaw - 0.5, _gazebo, {"view": 120.0, "open": true})
	t.piece("FlowerThings", c, yaw, _things, {"view": 85.0})
	t.sign("ทุ่งดอกไม้สายรุ้ง", Kit.spot(c, yaw, -6.2, 5.62, 1.02), yaw, 0.95)
	t.solid(Kit.spot(c, yaw, HOUSE.x, HOUSE.y), Vector3(8.6, 4.0, 5.2), yaw + 0.42)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		if i in [0, 7]:
			continue
		t.solid_round(Kit.spot(Kit.spot(c, yaw, GAZEBO.x, GAZEBO.y), yaw - 0.5, sin(a) * 2.9, cos(a) * 2.9), 0.25)
	for s: float in [-1.0, 1.0]:
		t.solid_round(Kit.spot(c, yaw, s * 2.6, -0.4), 0.45)
	t.solid(Kit.spot(c, yaw, 0, -0.7), Vector3(1.8, 1.4, 0.8), yaw)
	for r in [Vector3(0, -9, 14.5), Vector3(14, -5, 11), Vector3(-14, -4, 11), Vector3(0, -2, 8), Vector3(0, -16, 12)]:
		var p := Kit.spot(c, yaw, r.x, r.y)
		t.keep(p.x, p.z, r.z + 1.0)


# --- The rainbow ------------------------------------------------------------------------------

## True where a path runs through the bands: one to the glass house, one to the gazebo.
static func _path(p: Vector3) -> bool:
	for goal: Vector2 in [HOUSE, GAZEBO]:
		var way := (goal - HUB).normalized()
		var off := Vector2(p.x, p.z) - HUB
		if off.dot(way) > 0.0 and absf(off.cross(way)) < 1.45:
			return true
	return false


static func _bands(t: TownBuild, c: Vector3, yaw: float) -> void:
	var rows: Array = []
	for i in RAINBOW.size():
		var r := FIRST + i * BAND
		var line := []
		for p: Vector3 in Kit.arc(HUB.x, HUB.y, r, PI * 0.985, PI * 2.015, 1.46):
			if not _path(p) and p.z < 4.4 and absf(p.x) < 17.4:
				line.append(p)
				continue
			if line.size() > 2:
				rows.append([line, i])
			line = []
		if line.size() > 2:
			rows.append([line, i])
	t.piece("RainbowBeds", c, yaw, func(k: TownKit) -> void:
		for row in rows:
			var col := RAINBOW[row[1]]
			Kit.row(k, row[0], BAND * 0.99, 0.28 + RISE * row[1], Kit.LEAF_LOW.lightened(0.1), Kit.LEAF.lerp(col, 0.62), 3.4), {"view": 130.0, "shadow": false})
	var places: Array[Transform3D] = []
	var tints: Array[Color] = []
	for row in rows:
		var line: Array = row[0]
		var col := RAINBOW[row[1]]
		for i in line.size() - 1:
			for j in 2:
				var p: Vector3 = (line[i] as Vector3).lerp(line[i + 1], 0.25 + 0.5 * j)
				places.append(TownBuild.put(p.x + t.rng.randf_range(-0.36, 0.36), p.z + t.rng.randf_range(-0.36, 0.36), t.rng.randf_range(0.95, 1.25), t.rng.randf() * TAU, 0.06 + RISE * 0.9 * row[1]))
				tints.append(col.lightened(t.rng.randf_range(0.0, 0.25)))
	Kit.grow(t, "Tulips", c, yaw, _tulips, places, {"view": 72.0, "tints": tints})


## A clump of tulip heads (white: each clump is tinted): cups of four petals.
static func _tulips(k: TownKit) -> void:
	k.sway = 1.0
	k.kind = TownKit.PAINT
	for i in 6:
		var a := i * 2.4
		var at := Vector3(cos(a), 0, sin(a)) * (0.10 + 0.115 * i) + Vector3(0, 0.26 + 0.13 * float((i * 2) % 3), 0)
		var r := 0.135 + 0.015 * (i % 3)
		var lean := Vector3(cos(a), 0, sin(a)) * 0.05
		var base := k._p(at, Vector3.UP, Color("c4c4c4"))
		for q in 4:
			var b := a + TAU * q / 4.0
			var out := Vector3(cos(b), 0, sin(b))
			k._p(at + lean * 0.4 + out * r + Vector3(0, r * 0.85, 0), (out + Vector3.UP * 0.6).normalized(), Color("e6e6e6"))
		for q in 4:
			var b := a + TAU * (q + 0.5) / 4.0
			var out := Vector3(cos(b), 0, sin(b))
			k._p(at + lean + out * r * 0.86 + Vector3(0, r * 2.35, 0), (out + Vector3.UP).normalized(), Color("ffffff"))
		for q in 4:
			var next := (q + 1) % 4
			k.ix.append_array(PackedInt32Array([base, base + 1 + next, base + 1 + q, base + 1 + q, base + 1 + next, base + 5 + q]))


# --- The heart --------------------------------------------------------------------------------

static func _heart(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[2.9, 0.0], [2.85, 0.09], [2.3, 0.1], [2.25, 0.2], [0.0, 0.21]], TownKit.MARBLE_LOW, 20, TownKit.MARBLE, true)
		k.lathe(Vector3(0, 0.2, 0), [[0.75, 0.0], [0.6, 0.12], [0.5, 0.5], [0.72, 0.68]], TownKit.MARBLE_LOW, 12, TownKit.MARBLE))
	var line := Kit.heart_line(4.9, 34)
	var pts := []
	var rad := []
	for p: Vector3 in line:
		pts.append(p + Vector3(0, 0.75, 0))
		rad.append(0.14)
	k.of(TownKit.GOLD, func() -> void: k.tube(pts, rad, GOLD_TRIM, 6))
	var n := 0
	for i in line.size() - 1:
		var p: Vector3 = pts[i]
		var s := 0.92 + 0.14 * sin(i * 2.1)
		k.foliage(p, Vector3(s, s, s * 0.8), Kit.LEAF, Kit.LEAF_LOW, 3.0, i * 1.3, 7, 4)
		for j in 3:
			var a := i * 1.7 + j * 2.1
			var at := p + Vector3(cos(a) * 0.26, sin(a) * 0.26, 0.36)
			Kit.bloom(k, at, 0.29 - 0.035 * j, [Color("ff7a9c"), Color("ffc8d8"), Color("ff9cb8"), Color("fff4ee"), Color("ff6286")][n % 5], Vector3(cos(a) * 0.4, sin(a) * 0.4, 1.0).normalized(), TownKit.MAGIC)
			n += 1
		if i % 2 == 0:
			Kit.bloom(k, p + Vector3(0, 0.05, -0.38), 0.26, Color("ff9ab8"), Vector3(0, 0.1, -1), TownKit.MAGIC)
	# Bulbs of light on the inner edge, a crystal where the lobes meet.
	for i in range(3, line.size() - 3, 4):
		var p: Vector3 = (pts[i] as Vector3).lerp(Vector3(0, 3.2, 0), 0.2)
		k.of(TownKit.MAGIC, func() -> void: k.ball(p, Vector3.ONE * 0.2, Color("fff2c0"), Color("ffc860"), 6, 4))
		k.light(p, Color("ffc890"), 0.8)
	k.shard(Vector3(0, 4.05, 0.1), 0.24, 0.85, Color("ff9ad8"))
	k.light(Vector3(0, 4.05, 0.2), Color("ffa8d8"), 1.0)
	# Two marble vases beside it.
	for s: float in [-1.0, 1.0]:
		var foot := Vector3(s * 2.6, 0.0, 0.2)
		k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[0.42, 0.0], [0.4, 0.14], [0.18, 0.3], [0.2, 0.5], [0.52, 0.95], [0.6, 1.02], [0.5, 1.0]], TownKit.MARBLE_LOW, 12, TownKit.MARBLE))
		k.of(TownKit.GOLD, func() -> void: k.lathe(foot, [[0.6, 0.98], [0.64, 1.03], [0.6, 1.08]], GOLD_TRIM, 12))
		k.foliage(foot + Vector3(0, 1.22, 0), Vector3(1.2, 0.8, 1.2), Kit.LEAF, Kit.LEAF_LOW, 3.0, s, 8, 4)
		for i in 9:
			var a := i * 2.4
			var d := Vector3(cos(a), 0.9 + 0.3 * sin(i * 1.9), sin(a)).normalized()
			Kit.bloom(k, foot + Vector3(0, 1.2, 0) + d * Vector3(0.6, 0.45, 0.6), 0.2, RAINBOW[i % 7], d)


# --- The glass house --------------------------------------------------------------------------

## 8.4 by 5 m: two round-topped wings and a dome between them, golden ribs over pale glass
## with the green of the palms behind it.
static func _glass_house(k: TownKit) -> void:
	var pale := Color("e8fbff")
	var deep := Color("8fdcd8")
	k.block(Vector3(0, 0.3, 0), Vector3(8.8, 0.6, 5.0), TownKit.MARBLE, TownKit.STONE)
	# The long vault, side to side.
	var rings := []
	for r in 9:
		var x := -4.2 + r * 1.05
		var ring := []
		for i in 11:
			var p := _vault(i / 10.0)
			ring.append(Vector3(x, p.y, p.x))
		rings.append(ring)
	k.of(TownKit.WINDOW, func() -> void:
		Kit.skin(k, rings, func(r: int, i: int) -> Color: return deep.lerp(pale, clampf(1.0 - absf(i - 5.0) / 5.0 + 0.12 * (r % 2), 0.0, 1.0)))
		for s: float in [-1.0, 1.0]:
			var edge: Array = rings[0 if s < 0.0 else 8]
			for i in 10:
				k.tri(Vector3(s * 4.2, 1.6, 0), edge[i], edge[i + 1], pale, deep, deep))
	# Leaves and flowers behind the panes, painted on them.
	k.of(TownKit.PAINT, func() -> void:
		for i in 14:
			var x := -3.85 + i * 0.59
			if absf(x) < 1.75:
				continue
			var h := 0.75 + 0.45 * absf(sin(i * 2.1))
			var leaf := Color("6fcf8a") if i % 2 else Color("8fe09a")
			for q in 3:
				var lean := (q - 1) * 0.42
				k.tri(Vector3(x - 0.09, 0.65, 2.33), Vector3(x + 0.09, 0.65, 2.33), Vector3(x + lean, 0.65 + h * (1.0 - 0.15 * absf(q - 1)), 2.33), leaf.darkened(0.12), leaf, leaf.lightened(0.15))
			if i % 2:
				Kit.bloom(k, Vector3(x, 0.72 + h, 2.33), 0.17, RAINBOW[i % 7], Vector3(0, 0, 1)))
	# The gold frame.
	k.of(TownKit.GOLD, func() -> void:
		for r in 9:
			var pts := []
			var rad := []
			for p: Vector3 in rings[r]:
				pts.append(p * Vector3(1, 1, 1.015))
				rad.append(0.075 if r % 4 == 0 else 0.05)
			k.tube(pts, rad, GOLD_TRIM, 4)
		for i in [0, 2, 3, 5, 7, 8, 10]:
			var p := _vault(i / 10.0)
			k.post(Vector3(-4.25, p.y, p.x * 1.01), Vector3(4.25, p.y, p.x * 1.01), 0.06 if i == 5 else 0.045, 0.06 if i == 5 else 0.045, GOLD_TRIM, 4)
		for s: float in [-1.0, 1.0]:
			k.ball(Vector3(s * 4.25, 4.3, 0), Vector3(0.3, 0.5, 0.3), GOLD_TRIM, Color(0, 0, 0, 0), 6, 4)
			for z: float in [-1.0, 0.0, 1.0]:
				k.post(Vector3(s * 4.24, 0.6, z), Vector3(s * 4.24, 3.6 if z == 0.0 else 3.3, z), 0.045, 0.045, GOLD_TRIM, 4))
	# The dome.
	var sides := 12
	k.of(TownKit.WINDOW, func() -> void: k.lathe(Vector3.ZERO, [[2.15, 0.6], [2.15, 3.3], [2.0, 4.1], [1.55, 4.9], [0.85, 5.45], [0.55, 5.6]], deep, sides, pale))
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[2.35, 0.0], [2.35, 0.62], [2.1, 0.7]], TownKit.MARBLE_LOW, sides, TownKit.MARBLE))
	k.of(TownKit.GOLD, func() -> void:
		for i in sides:
			var a := TAU * i / sides
			var d := Vector3(cos(a), 0, sin(a))
			k.tube([d * 2.18 + Vector3(0, 0.6, 0), d * 2.18 + Vector3(0, 3.3, 0), d * 2.03 + Vector3(0, 4.12, 0), d * 1.57 + Vector3(0, 4.92, 0), d * 0.86 + Vector3(0, 5.48, 0)], [0.07, 0.07, 0.06, 0.05, 0.05], GOLD_TRIM, 4)
		for row in [[2.2, 3.3, 0.1], [2.2, 2.0, 0.04], [2.04, 4.1, 0.05], [1.58, 4.9, 0.05]]:
			k.lathe(Vector3.ZERO, [[row[0], float(row[1]) - float(row[2])], [float(row[0]) + float(row[2]), row[1]], [row[0], float(row[1]) + float(row[2])]], GOLD_TRIM, sides)
		k.lathe(Vector3(0, 5.5, 0), [[0.7, -0.05], [0.75, 0.05], [0.5, 0.12], [0.45, 0.55], [0.62, 0.62], [0.3, 0.95], [0.08, 1.15], [0.05, 1.7], [0.0, 1.75]], GOLD_TRIM, 10))
	# Palms painted behind the dome's glass.
	k.of(TownKit.PAINT, func() -> void:
		for i in 7:
			var a := PI * 0.5 + (i - 3) * 0.42
			if i == 3:
				continue
			var d := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-sin(a), 0, cos(a))
			for q in 3:
				var tip := d * 2.175 + side * (q - 1) * 0.42 + Vector3(0, 2.3 - 0.35 * absf(q - 1) + 0.3 * (i % 2), 0)
				k.tri(d * 2.175 - side * 0.08 + Vector3(0, 0.7, 0), d * 2.175 + side * 0.08 + Vector3(0, 0.7, 0), tip, Color("57b878"), Color("6fcf8a"), Color("a8f0b0")))
	# The porch: a door of glass and gold, tubs of lemons.
	k.of(TownKit.WINDOW, func() -> void: k.panel(Vector3(0, 0.1, 2.36), Basis.IDENTITY, 1.5, 2.6, Color("f4ffff"), Color("b0ece8")))
	k.of(TownKit.GOLD, func() -> void:
		k.rim(Vector3(0, 0.1, 2.34), Basis.IDENTITY, 1.5, 2.6, 0.12, 0.12, GOLD_TRIM)
		k.box(Vector3(0, 1.3, 2.4), Vector3(0.07, 2.5, 0.06), GOLD_TRIM, Basis.IDENTITY, 0.0)
		k.box(Vector3(0, 1.0, 2.4), Vector3(1.5, 0.07, 0.06), GOLD_TRIM, Basis.IDENTITY, 0.0)
		for s: float in [-1.0, 1.0]:
			k.ball(Vector3(s * 0.16, 1.25, 2.46), Vector3.ONE * 0.12, GOLD_TRIM, Color(0, 0, 0, 0), 6, 4))
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 0.07, 2.9), Vector3(2.4, 0.14, 1.1), TownKit.MARBLE))
	for s: float in [-1.0, 1.0]:
		var foot := Vector3(s * 1.75, 0, 3.1)
		k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[0.3, 0.0], [0.42, 0.55], [0.46, 0.6], [0.38, 0.55]], Color("e8845a"), 9, Color("ffb08a")))
		k.of(TownKit.PAINT, func() -> void: k.post(foot + Vector3(0, 0.5, 0), foot + Vector3(0, 1.3, 0), 0.07, 0.05, BARK, 5))
		k.foliage(foot + Vector3(0, 1.75, 0), Vector3(1.15, 1.15, 1.15), Color("9ae07a"), Kit.LEAF_LOW, 3.0, s, 8, 5)
		k.of(TownKit.PAINT, func() -> void:
			for i in 7:
				var a := i * 2.4
				k.ball(foot + Vector3(cos(a) * 0.52, 1.75 + 0.3 * sin(i * 1.7), sin(a) * 0.52), Vector3(0.18, 0.22, 0.18), Color("fff06a"), Color("ffc83a"), 5, 4))
		k.light(Vector3(s * 3.0, 2.0, 2.4), Color("ffe6b0"), 1.2)


## The vault's outline: z and height at `w`.
static func _vault(w: float) -> Vector2:
	var a := PI * (1.0 - w)
	return Vector2(cos(a) * 2.3, 0.6 + 1.5 * minf(1.0, sin(a) * 3.0) + 2.1 * pow(maxf(0.0, sin(a)), 1.3))


# --- The gazebo -------------------------------------------------------------------------------

static func _gazebo(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[3.6, 0.0], [3.55, 0.07], [3.25, 0.08], [3.2, 0.14], [0.0, 0.15]], TownKit.MARBLE_LOW, 16, TownKit.MARBLE, true))
	Kit.star(k, Vector3(0, 0.16, 0), Basis(Vector3.RIGHT, -PI * 0.5), 1.5, Color("ffb3c8"), TownKit.PAINT, 8)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var d := Vector3(sin(a), 0, cos(a)) * 2.9
		k.of(TownKit.PAINT, func() -> void: k.lathe(d, [[0.26, 0.1], [0.26, 0.35], [0.15, 0.5], [0.13, 2.7], [0.24, 2.95]], TownKit.MARBLE_LOW, 8, TownKit.MARBLE))
		var e := Vector3(sin(a + TAU / 8.0), 0, cos(a + TAU / 8.0)) * 2.9
		# Arches between the columns, rails below (open to the front).
		var pts := []
		var rad := []
		for j in 7:
			var w := j / 6.0
			pts.append(d.lerp(e, w) + Vector3(0, 2.6 + 0.5 * sin(PI * w), 0))
			rad.append(0.06)
		k.of(TownKit.GOLD, func() -> void: k.tube(pts, rad, GOLD_TRIM, 4))
		if i != 7:
			k.of(TownKit.PAINT, func() -> void:
				for y: float in [0.5, 0.95]:
					k.post(d + Vector3(0, y, 0), e + Vector3(0, y, 0), 0.05, 0.05, TownKit.MARBLE, 5)
				for j in 3:
					var p := d.lerp(e, (j + 1) / 4.0)
					k.post(p + Vector3(0, 0.14, 0), p + Vector3(0, 0.95, 0), 0.045, 0.045, TownKit.MARBLE, 4))
		if i % 2 == 0:
			k.foliage(d * 1.05 + Vector3(0, 1.0, 0), Vector3(0.6, 1.5, 0.6), Kit.LEAF, Kit.LEAF_LOW, 3.0, i, 6, 5)
			k.foliage(d * 1.05 + Vector3(0, 2.3, 0), Vector3(0.7, 1.2, 0.7), Kit.LEAF, Kit.LEAF_LOW, 3.0, i, 6, 4)
			for j in 6:
				var b := j * 2.1
				var out := (d.normalized() + Vector3(cos(b), 0.2, sin(b)) * 0.8).normalized()
				Kit.bloom(k, d * 1.05 + Vector3(0, 0.6 + j * 0.36, 0) + out * 0.33, 0.17, [Kit.ROSE, Color("fff0f4"), Color("ff6f9a")][j % 3], out)
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[3.05, 2.95], [3.2, 3.05], [3.2, 3.3], [3.0, 3.35]], TownKit.MARBLE_LOW, 16, TownKit.MARBLE))
	k.hat(Vector3(0, 3.35, 0), 3.7, 3.5, TownKit.ROOFS.rose, 0.0, 0.0, 16)
	k.lantern(Vector3(0, 3.7, 0), TownKit.WARM_LIGHT, 1.6)
	# Tea for two.
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3(0, 0.15, -1.2), [[0.3, 0.0], [0.07, 0.08], [0.07, 0.68], [0.62, 0.72], [0.62, 0.78], [0.0, 0.79]], TownKit.IVORY, 12)
		k.ball(Vector3(0.05, 1.07, -1.2), Vector3(0.34, 0.28, 0.28), Color("ffb3c8"), Color("ff86a8"), 8, 5)
		for s: float in [-1.0, 1.0]:
			k.lathe(Vector3(s * 1.05, 0.15, -1.25), [[0.24, 0.0], [0.24, 0.42], [0.3, 0.46], [0.0, 0.5]], Color("ff9ab8"), 10, Color("ffd0de")))


# --- What stands about ------------------------------------------------------------------------

static func _things(k: TownKit) -> void:
	# The name, under a little rainbow.
	k.on(Vector3(-6.2, 0, 5.5), 0.0, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.lathe(Vector3(s * 1.6, 0, 0), [[0.15, 0.0], [0.1, 0.3], [0.1, 1.6]], TownKit.IVORY, 6)
			for i in 6:
				var r := 1.55 - i * 0.17
				var outer := []
				var inner := []
				for j in 15:
					var a := PI * j / 14.0
					outer.append(Vector3(cos(a) * r, 1.45 + sin(a) * r, 0))
					inner.append(Vector3(cos(a) * (r - 0.17), 1.45 + sin(a) * (r - 0.17), 0))
				var col: Color = [Color("ff6a7a"), Color("ffa04a"), Color("ffe25a"), Color("7fdc7a"), Color("6ab8ff"), Color("a98aff")][i]
				Kit.skin(k, [outer, inner], func(_r: int, _i: int) -> Color: return col, Callable(), Vector3(0, 0, 1))
			for s: float in [-1.0, 1.0]:
				k.ball(Vector3(s * 1.15, 1.6, 0.05), Vector3(1.0, 0.5, 0.5), Color("ffffff"), Color("dfe8ff"), 9, 5)
				k.ball(Vector3(s * 0.8, 1.75, 0.05), Vector3(0.6, 0.45, 0.45), Color("ffffff"), Color("dfe8ff"), 8, 5))
		Kit.board(k, Vector3(0, 1.02, 0.02), Basis.IDENTITY, 3.1, 0.8, Color("e0608f"))
		for i in 6:
			Kit.tuft(k, Vector3(-1.6 + i * 0.64, 0, 0.35), 0.35, RAINBOW, 4, 0.45, i * 3))
	_sunflowers(k)
	# Benches that look at the rainbow, a watering can, baskets of cut flowers.
	for s: float in [-1.0, 1.0]:
		k.bench(Vector3(s * 5.9, 0, 0.9), Basis(Vector3.UP, s * 2.2), 2.0, TownKit.IVORY)
	k.of(TownKit.GOLD, func() -> void:
		var foot := Vector3(4.7, 0, 3.4)
		k.lathe(foot, [[0.3, 0.0], [0.3, 0.5], [0.2, 0.6]], Kit.BRASS, 9)
		k.post(foot + Vector3(0.25, 0.15, 0), foot + Vector3(0.8, 0.65, 0), 0.06, 0.05, Kit.BRASS, 5)
		k.lathe(foot + Vector3(0.8, 0.65, 0), [[0.05, 0.0], [0.15, 0.1], [0.0, 0.12]], Kit.BRASS, 7, Color(0, 0, 0, 0), false, Basis(Vector3(0, 0, 1), -0.9))
		k.tube([foot + Vector3(-0.25, 0.15, 0), foot + Vector3(-0.55, 0.5, 0), foot + Vector3(-0.1, 0.85, 0), foot + Vector3(0.15, 0.6, 0)], [0.04, 0.04, 0.04, 0.04], Kit.BRASS, 4))
	Kit.basket(k, Vector3(5.6, 0, 3.7), 0.45, RAINBOW)
	Kit.basket(k, Vector3(-3.6, 0, 1.2), 0.4, RAINBOW)
	# Butterflies.
	for b in [[-2.6, 2.3, 2.0, 0.44], [2.2, 2.9, 1.4, 0.36], [-5.5, 1.5, -2.6, 0.5], [6.0, 1.8, -4.0, 0.42], [1.6, 1.4, -5.0, 0.4], [-9.5, 1.6, 1.0, 0.45], [10.5, 1.9, 0.5, 0.45]]:
		Lavender.butterfly(k, Vector3(b[0], b[1], b[2]), b[3], [Color("ffb03a"), Color("8fdcff"), Color("ff8ad0"), Color("ffffff"), Color("c79aff")][int(absf(b[0]) * 2.0) % 5], b[0])


## Sunflowers taller than people behind the last band.
static func _sunflowers(k: TownKit) -> void:
	for f in [[5.0, -13.4, 3.6], [6.3, -14.6, 4.7], [3.9, -14.9, 4.4], [5.4, -16.4, 5.5], [-4.6, -13.6, 3.9], [-3.4, -14.8, 4.8], [-5.0, -15.6, 5.5], [16.4, -13.4, 4.4], [17.4, -11.9, 3.6]]:
		var foot := Vector3(f[0], 0, f[1])
		var h: float = f[2]
		var lean := 0.12 * sin(float(f[0]) * 3.0)
		var face := Basis(Vector3.UP, lean * 2.0) * Basis(Vector3.RIGHT, PI * 0.5 - 0.22)
		k.sway = 0.8
		k.of(TownKit.PAINT, func() -> void:
			k.tube([foot, foot + Vector3(lean, h * 0.55, 0), foot + Vector3(lean * 2.0, h, -0.05)], [0.1, 0.085, 0.07], Color("6fb85a"), 5)
			for i in 4:
				var a := i * 2.6 + float(f[0])
				var at := foot + Vector3(lean * 0.6, h * (0.25 + 0.16 * i), 0)
				var out := Vector3(cos(a), 0.25, sin(a))
				var side := Vector3(-sin(a), 0, cos(a)) * 0.27
				k.tri(at, at + out * 0.55 - side, at + out * 1.1 - Vector3(0, 0.2, 0), Kit.LEAF_LOW, Kit.LEAF, Kit.LEAF)
				k.tri(at, at + out * 1.1 - Vector3(0, 0.2, 0), at + out * 0.55 + side, Kit.LEAF_LOW, Kit.LEAF, Kit.LEAF))
		k.sway = 1.4
		var c := foot + Vector3(lean * 2.0, h + 0.1, 0.1)
		k.of(TownKit.WINDOW, func() -> void:
			for ring in 2:
				for i in 12:
					var a := TAU * (i + ring * 0.5) / 12.0
					var d := Vector3(cos(a), 0, sin(a))
					var side := Vector3(-sin(a), 0, cos(a)) * 0.2
					var r := 1.02 - ring * 0.16
					var y := 0.02 + ring * 0.07
					k.tri(c + face * (d * 0.36 - side + Vector3(0, y, 0)), c + face * (d * r + Vector3(0, y + 0.1, 0)), c + face * (d * 0.36 + side + Vector3(0, y, 0)), Color("ffc02e"), Color("fff07a"), Color("ffc02e")))
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(c, [[0.5, 0.0], [0.46, 0.14], [0.26, 0.2], [0.0, 0.19]], Color("9a6236"), 10, Color("d0924c"), false, face, Vector2(6.0, 0.3)))
	k.sway = 0.0
