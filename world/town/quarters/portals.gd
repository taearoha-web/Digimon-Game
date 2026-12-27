extends RefCounted
## ลานประตูมิติ: four great gates on a round square of old magic, each its own world (tower,
## raid, dungeon, maze: portal_gates.gd). In the middle a cluster of crystals hangs in broken
## golden rings; lines of power run from it over the ground to every gate. Between the gates
## rocks float and rune pillars stand, and what is left of a ring wall closes the square but
## for the ways in.

const Art := preload("res://world/town/quarters/realm_art.gd")
const Gates := preload("res://world/town/quarters/portal_gates.gd")
const LIGHT := preload("res://shaders/town_portal.gdshader")

const STONE := Color("cfc6e6")
const STONE_LOW := Color("a79fcb")
const CYAN := Color("4fe0ff")
const AZURE := Color("6f9cff")
const VIOLET := Color("b08cff")
const PINK := Color("ff9ae0")
const DAIS := 3.4


static func build(t: TownBuild) -> void:
	for role: String in TownPlan.PORTAL_GATES:
		var p: Vector3 = TownPlan.PORTAL_GATES[role]
		var yaw := Art.face_to(p, TownPlan.PORTALS)
		t.piece("Gate_" + role, p, yaw, func(k: TownKit) -> void: Gates.draw(k, role), {"view": 150.0})
		t.solid(p, Vector3(10.0, 5.0, 5.0), yaw)
		if role == "maze":
			t.solid(p + Vector3(0, 0, -5.4).rotated(Vector3.UP, yaw), Vector3(9.8, 1.5, 6.4), yaw)
		await t.pace()
	_light(t)
	_dais(t)
	await t.pace()
	_walls(t)
	await t.pace()
	_rocks(t)
	_way_in(t)
	_growth(t)
	_trees(t)


## The light in the gates and the lines of power, one mesh with a shader of its own.
static func _light(t: TownBuild) -> void:
	var mi := t.piece("Light", TownPlan.PORTALS, 0.0, func(k: TownKit) -> void:
		for role: String in TownPlan.PORTAL_GATES:
			var off: Vector3 = TownPlan.PORTAL_GATES[role] - TownPlan.PORTALS
			k.on(off, Art.face_to(off, Vector3.ZERO), func() -> void: Gates.light(k, role))
			k.of(4.0, func() -> void:
				for line: Array in _lines(off):
					Art.ribbon(k, line[0], line[1], [CYAN.lerp(Gates.LIGHT[role], line[2]), CYAN.lerp(Gates.LIGHT[role], line[3])], line[4]))
		k.of(4.0, func() -> void: Art.ribbon(k, _circle(Vector3.ZERO, 5.0), 0.5, [CYAN, CYAN])),
		{"view": 150.0, "shadow": false})
	var light := ShaderMaterial.new()
	light.shader = LIGHT
	mi.material_override = light


static func _circle(centre: Vector3, r: float, steps := 48) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i in steps + 1:
		out.append(centre + Vector3(cos(TAU * i / steps) * r, 0.066, sin(TAU * i / steps) * r))
	return out


## The lines of power from the middle to the gate at `off`: [points, width, its colour at the
## start and the end (0 the middle's, 1 the gate's), metres run before it]. Each parts round
## the keeper and closes again before the gate.
static func _lines(off: Vector3) -> Array:
	var way := off.normalized()
	var side := Vector3(-way.z, 0, way.x)
	var up := Vector3(0, 0.055, 0)
	var far := off.length()
	var keeper := far - 5.0
	var out := []
	var first: Array[Vector3] = []
	for i in 13:
		var s := float(i) / 12.0
		first.append(way * lerpf(5.0, keeper - 1.9, s) + side * sin(s * TAU) * 0.55 + up)
	out.append([first, 0.72, 0.0, 0.75, 0.0])
	for s: float in [-1.0, 1.0]:
		var round: Array[Vector3] = []
		for i in 13:
			var a := PI * i / 12.0
			round.append(way * (keeper - cos(a) * 1.9) + side * s * sin(a) * 1.9 + up * 1.2)
		out.append([round, 0.5, 0.75, 1.0, 9.0])
	out.append([[way * (keeper + 1.9) + up, way * (far - 2.2) + up] as Array[Vector3], 0.72, 1.0, 1.0, 15.0])
	return out


## The middle: steps of pale stone round a well of light; over it four golden claws and the
## broken rings that hold the crystals (life() turns those).
static func _dais(t: TownBuild) -> void:
	t.piece("Dais", TownPlan.PORTALS, 0.0, func(k: TownKit) -> void:
		k.tower(Vector3.ZERO, [[DAIS, 0.0], [DAIS, 0.34]], STONE_LOW, TownKit.STONE, 24)
		k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[DAIS, 0.34], [2.75, 0.35]], STONE.lightened(0.2), 24))
		k.tower(Vector3.ZERO, [[2.75, 0.34], [2.6, 0.95]], STONE, TownKit.STONE, 24)
		k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3.ZERO, [[2.62, 0.9], [2.8, 0.97], [2.66, 1.06], [2.3, 1.08]], TownKit.TRIM_GOLD, 24))
		k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[2.35, 1.07], [1.7, 1.02]], Color("4a4a94"), 24))
		k.of(TownKit.MAGIC, func() -> void: k.lathe(Vector3.ZERO, [[1.7, 1.03], [0.9, 1.10], [0.0, 1.34]], CYAN, 18, Color("e8fdff")))
		for i in 12:
			var a := TAU * i / 12.0
			Art.rune(k, Vector3(cos(a), 0, sin(a)) * 2.70 + Vector3(0, 0.64, 0), Basis(Vector3.UP, PI * 0.5 - a), 0.36, i, CYAN)
		k.light(Vector3(0, 2.35, 0), CYAN, 1.5), {"view": 150.0})
	t.solid_round(TownPlan.PORTALS, DAIS, 1.2)
	var rings := t.piece("Rings", TownPlan.PORTALS, 0.0, func(k: TownKit) -> void:
		# The claws.
		for i in 4:
			var a := TAU * (i + 0.5) / 4.0
			var out := Vector3(cos(a), 0, sin(a))
			var up := Vector3.UP
			k.of(TownKit.GOLD, func() -> void: Art.limb(k, [out * 2.35 + up * 0.95, out * 3.0 + up * 1.9, out * 3.05 + up * 3.1, out * 2.45 + up * 4.15, out * 1.95 + up * 4.4], [0.30, 0.24, 0.18, 0.11, 0.02], TownKit.TRIM_GOLD, 7))
			k.of(TownKit.CRYSTAL, func() -> void: k.ball(out * 3.12 + up * 2.45, Vector3(0.42, 0.62, 0.42), PINK, VIOLET, 6, 4))
		k.light(Vector3(0, 7.6, 0), CYAN, 5.5)
		# The rings, broken: what is left of them, and the splinters between.
		_ring(k, Vector3(0, 6.3, 0), Basis(Vector3(1, 0, 0.4).normalized(), 0.34), 4.5, 0.74, [[0.1, 1.5], [1.72, 3.3], [3.75, 4.6], [4.85, 6.05]])
		_ring(k, Vector3(0, 9.4, 0), Basis(Vector3(-0.5, 0, 1).normalized(), 0.46), 3.7, 0.6, [[0.4, 2.0], [2.35, 3.2], [3.5, 5.3]])
		_ring(k, Vector3(0, 12.6, 0), Basis(Vector3(0.9, 0, -0.6).normalized(), 0.26), 2.5, 0.46, [[0.0, 1.7], [2.2, 4.1], [4.5, 5.8]]),
		{"view": TownBuild.SKYLINE, "open": true})
	rings.add_to_group(ThirdPersonCamera.FADE_GROUP)


static func _ring(k: TownKit, centre: Vector3, turn: Basis, r: float, h: float, parts: Array) -> void:
	for p: Array in parts:
		Art.hoop(k, centre, turn, r, p[0], p[1], h, 0.26, TownKit.TRIM_GOLD)
		Art.hoop(k, centre, turn, r, p[0], p[1], h * 0.42, 0.36, Color("fff0c0"), TownKit.PAINT)
		var n := maxi(2, int((p[1] - p[0]) * r / 1.0))
		for i in n:
			var a := lerpf(p[0], p[1], (i + 0.5) / n)
			Art.rune(k, centre + turn * (Vector3(cos(a), 0, sin(a)) * (r + 0.2)), turn * Basis(Vector3.UP, PI * 0.5 - a), h * 0.62, i + int(r * 3.0), Color("38c8f0"))
		# A splinter that broke off its end.
		var b: float = p[1] + 0.09
		k.of(TownKit.GOLD, func() -> void: k.box(centre + turn * (Vector3(cos(b), 0.05, sin(b)) * r), Vector3(0.2, h * 0.55, 0.22), TownKit.TRIM_GOLD, turn * Basis(Vector3.UP, b) * Basis(Vector3(1, 0, 0), 0.5)))


## The cluster of crystals itself, drawn round its own axis.
static func _crystals(k: TownKit) -> void:
	k.shard(Vector3(0, 8.6, 0), 1.75, 10.6, CYAN, Basis.IDENTITY, 7)
	for i in 6:
		var a := TAU * i / 6.0
		var out := Vector3(cos(a), 0, sin(a))
		var tilt := Basis(Vector3(out.z, 0, -out.x), 0.36 + 0.10 * sin(i * 2.6))
		k.shard(Vector3(0, 7.6 + 0.9 * sin(i * 1.9), 0) + out * 1.65, 0.78 + 0.14 * sin(i * 3.3), 5.4 + 1.3 * sin(i * 4.1), [AZURE, VIOLET, CYAN, PINK, AZURE, VIOLET][i], tilt, 6)
	for i in 5:
		var a := TAU * (i + 0.4) / 5.0
		var out := Vector3(cos(a), 0, sin(a))
		k.shard(Vector3(0, 11.8 + 0.5 * sin(i * 2.2), 0) + out * 0.95, 0.46, 3.4, [PINK, CYAN, VIOLET, AZURE, CYAN][i], Basis(Vector3(out.z, 0, -out.x), 0.26), 5)
	k.shard(Vector3(0, 16.4, 0), 0.72, 4.4, Color("c9f6ff"), Basis.IDENTITY, 6)
	for i in 9:
		var a := TAU * i / 9.0 + 0.3
		var r := 2.75 + 0.45 * sin(i * 2.7)
		k.shard(Vector3(cos(a) * r, 4.3 + i * 0.95, sin(a) * r), 0.22 + 0.06 * sin(i * 1.3), 0.95, [CYAN, PINK, AZURE][i % 3], Basis(Vector3(1, 0, 0), 0.3 * sin(i * 2.0)), 5)


## What is left of the ring wall, with glowing crystals at its foot: open where the ways
## come in (225: from the plaza, 306 and 132: the promenade) and before the gates.
static func _walls(t: TownBuild) -> void:
	var arcs := [[148.0, 210.0], [240.0, 293.0], [318.0, 333.0]]
	for w in arcs.size():
		var a0: float = arcs[w][0]
		var a1: float = arcs[w][1]
		var n := maxi(2, int(round(deg_to_rad(a1 - a0) * 21.0 / 3.3)))
		t.piece("RingWall", TownPlan.PORTALS, 0.0, func(k: TownKit) -> void:
			for i in n + 1:
				var deg := lerpf(a0, a1, float(i) / n)
				var p := Art.compass(deg, 21.0)
				var wild := absf(sin(i * 2.7 + w * 1.9))
				var tall := 1.5 + 2.7 * wild
				var whole := wild > 0.62
				var yaw := Art.face_to(p, Vector3.ZERO)
				k.on(p, yaw, func() -> void:
					_column(k, 4.3 if whole else tall, whole, i + w)
					if i == n:
						return
					var q := Art.compass(lerpf(a0, a1, (i + 0.5) / n), 21.0)
					k.on((q - p).rotated(Vector3.UP, -yaw), deg_to_rad(-(a1 - a0) / n * 0.5), func() -> void:
						var low := 0.75 + 0.55 * absf(sin(i * 1.7 + w))
						k.block(Vector3(0, low * 0.5, 0), Vector3(2.5, low, 0.62), STONE_LOW, TownKit.STONE)
						k.of(TownKit.PAINT, func() -> void: k.box(Vector3(-0.2, low + 0.09, 0), Vector3(1.9 + 0.5 * sin(i * 3.0), 0.2, 0.86), STONE.lightened(0.15)))
						Art.rune(k, Vector3(0, low * 0.5, 0.33), Basis.IDENTITY, low * 0.5, i, CYAN)))
				if i % 2 == w % 2:
					Art.geode(k, Art.compass(deg + 3.6, 19.7 + 0.4 * sin(i * 2.0)), 1.5 + 0.7 * wild, [CYAN, VIOLET, PINK, AZURE] if i % 4 < 2 else [VIOLET, CYAN, AZURE, PINK], 5, i * 1.3)
					k.light(Art.compass(deg + 3.6, 19.7, 1.1), CYAN if i % 4 < 2 else VIOLET, 0.85), {"open": true})
		for i in n:
			var deg := lerpf(a0, a1, (i + 0.5) / n)
			var p := Art.compass(deg, 21.0)
			t.solid(TownPlan.PORTALS + p, Vector3(3.6, 2.0, 1.0), Art.face_to(p, Vector3.ZERO))


## A pillar of the ring wall; `whole`: with its capital and a floating crystal over it.
static func _column(k: TownKit, h: float, whole: bool, which: int) -> void:
	k.block(Vector3(0, 0.28, 0), Vector3(1.25, 0.56, 1.25), STONE_LOW, TownKit.STONE)
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(0, 0.56, 0), [[0.52, 0.0], [0.42, 0.16], [0.40, h * 0.5], [0.36, h - 0.56]], STONE_LOW, 9, STONE.lightened(0.1)))
	if whole:
		k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0, h - 0.12, 0), [[0.37, 0.0], [0.6, 0.2], [0.6, 0.32]], TownKit.TRIM_GOLD, 9))
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, h + 0.3, 0), Vector3(1.15, 0.24, 1.15), STONE.lightened(0.12)))
		k.shard(Vector3(0, h + 1.3, 0), 0.3, 1.25, [CYAN, PINK, VIOLET][which % 3])
	else:
		k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(0, h, 0), [[0.36, 0.0], [0.3, 0.28], [0.0, 0.06]], STONE, 7, Color(0, 0, 0, 0), true))


## Between and behind the gates: rune pillars at different heights, and rocks in the air.
static func _rocks(t: TownBuild) -> void:
	t.piece("RunePillars", TownPlan.PORTALS, 0.0, func(k: TownKit) -> void:
		for p: Array in [[-32.0, 20.6, 4.6, VIOLET], [5.0, 20.4, 5.8, CYAN], [45.0, 20.6, 4.9, PINK], [85.0, 20.4, 5.6, CYAN], [122.0, 21.0, 4.4, VIOLET]]:
			var at := Art.compass(p[0], p[1])
			k.on(at, Art.face_to(at, Vector3.ZERO), func() -> void: _pillar(k, p[2], p[3]))
			k.light(at + Vector3(0, float(p[2]) + 0.95, 0), p[3], 1.4),
		{"view": 130.0})
	for deg: float in [-32.0, 5.0, 45.0, 85.0, 122.0]:
		t.solid_round(TownPlan.PORTALS + Art.compass(deg, 20.6), 0.95)
	t.piece("FloatingRocks", TownPlan.PORTALS, 0.0, func(k: TownKit) -> void:
		var i := 0
		for p: Array in [[-24.0, 24.5, 5.4, 1.5], [3.0, 25.0, 7.6, 1.9], [7.5, 23.0, 3.4, 0.9], [44.0, 25.5, 6.8, 2.3], [49.0, 23.5, 3.3, 1.0], [84.0, 25.0, 7.2, 1.8], [90.0, 23.4, 4.2, 0.9], [118.0, 24.0, 5.6, 1.4],
				[262.0, 24.0, 5.2, 1.6], [250.0, 23.0, 7.4, 0.9], [168.0, 24.0, 4.8, 1.5], [186.0, 23.5, 7.0, 1.0], [325.0, 24.0, 6.2, 1.1]]:
			var at := Art.compass(p[0], p[1], p[2])
			var r: float = p[3]
			Art.isle(k, at, r, r * 1.9, STONE_LOW, Color("8ddc8e"), i * 1.3)
			Art.geode(k, at + Vector3(0, r * 0.2, 0), r * 1.25, [[CYAN, AZURE], [VIOLET, PINK], [PINK, CYAN]][i % 3], 4, i * 0.9)
			if r > 1.3:
				k.foliage(at + Vector3(r * 0.45 * cos(i), r * 0.35, r * 0.45 * sin(i)), Vector3.ONE * r * 0.75, Color("8ddc8e"), Color("3f9a7c"), 2.4, i, 7, 4)
				k.of(TownKit.PAINT, func() -> void: k.lathe(at + Vector3(r * 1.35, -r * 0.9, 0.3), [[0.0, -0.5 * r], [0.26 * r, 0.0], [0.0, 0.14 * r]], STONE_LOW.darkened(0.2), 5, STONE, true))
			i += 1,
		{"view": 150.0, "shadow": false})


## An obelisk with runes of light, a gold cap and a crystal in the air over it.
static func _pillar(k: TownKit, h: float, col: Color) -> void:
	k.block(Vector3(0, 0.22, 0), Vector3(1.9, 0.44, 1.9), STONE_LOW, TownKit.STONE)
	k.block(Vector3(0, 0.44 + h * 0.5, 0), Vector3(1.2, h, 1.2), STONE_LOW, TownKit.STONE, 0.66)
	k.of(TownKit.GOLD, func() -> void:
		k.box(Vector3(0, 0.62, 0), Vector3(1.32, 0.16, 1.32), TownKit.TRIM_GOLD)
		k.box(Vector3(0, h + 0.4, 0), Vector3(0.94, 0.14, 0.94), TownKit.TRIM_GOLD))
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(0, h + 0.44, 0), [[0.56, 0.0], [0.0, 0.62]], STONE, 4, STONE.lightened(0.2), true, Basis(Vector3.UP, PI * 0.25)))
	for f in 4:
		var turn := Basis(Vector3.UP, f * PI * 0.5)
		for i in 3:
			var y := 1.35 + i * (h - 1.2) / 3.0
			var out := lerpf(0.6, 0.4, (y - 0.44) / h) + 0.03
			Art.rune(k, turn * Vector3(0, y, out), turn, 0.62 - 0.06 * i, i + f * 2, col)
	k.shard(Vector3(0, h + 1.85, 0), 0.34, 1.35, col)


## The way in from the plaza: two rune pillars and between them, in the air, the square's
## name on a slab of old stone held by crystals.
static func _way_in(t: TownBuild) -> void:
	var at := TownPlan.PORTALS + Art.compass(225.0, 21.0)
	var yaw := Art.face_to(TownPlan.PORTALS, at)
	t.piece("WayIn", at, yaw, func(k: TownKit) -> void:
		for s: float in [-1.0, 1.0]:
			k.on(Vector3(s * 5.0, 0, 0), 0.0, func() -> void: _pillar(k, 4.2, CYAN if s < 0.0 else VIOLET))
			k.light(Vector3(s * 5.0, 6.0, 0), CYAN if s < 0.0 else VIOLET, 1.5)
			Art.geode(k, Vector3(s * 6.5, 0, 0.7), 1.7, [VIOLET, CYAN, PINK], 5, s)
			k.lamp(Vector3(s * 4.4, 0, 3.2), 3.2, Color("a8f0ff")), {"view": 120.0})
	var slab := t.piece("NameStone", at, yaw, func(k: TownKit) -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.box(Vector3(0, 5.15, 0), Vector3(5.6, 1.25, 0.42), Color("5a52a6"), Basis.IDENTITY, 0.12)
			for s: float in [-1.0, 1.0]:
				k.box(Vector3(s * 3.1, 5.2, 0), Vector3(0.55, 0.95, 0.36), Color("6a60ba"), Basis(Vector3(0, 0, 1), s * 0.2)))
		k.of(TownKit.GOLD, func() -> void:
			for y in [4.55, 5.75]:
				k.box(Vector3(0, y, 0), Vector3(5.8, 0.13, 0.54), TownKit.TRIM_GOLD))
		for i in 5:
			Art.rune(k, Vector3((i - 2) * 1.0, 5.15, -0.24), Basis(Vector3.UP, PI), 0.6, i, CYAN)
		for s: float in [-1.0, 0.0, 1.0]:
			k.shard(Vector3(s * 1.7, 6.55 if s == 0.0 else 6.35, 0), 0.26, 1.0, CYAN if s == 0.0 else PINK), {"view": 120.0, "open": true})
	slab.visibility_range_begin = 7.0
	var label := t.sign("ลานประตูมิติ", at + Vector3(0, 5.13, 0) + Vector3(0, 0, 0.26).rotated(Vector3.UP, yaw), yaw, 2.0, Color("d8fbff"))
	# Gone while the camera itself goes through under it.
	label.visibility_range_begin = 7.0
	for s: float in [-1.0, 1.0]:
		t.solid_round(at + Vector3(s * 5.0, 0, 0).rotated(Vector3.UP, yaw), 1.0)


## Small crystals and moon flowers at the edges of the square.
static func _growth(t: TownBuild) -> void:
	var tufts: Array[Transform3D] = []
	var buds: Array[Transform3D] = []
	for i in 46:
		var deg := fmod(i * 137.5, 360.0)
		if absf(wrapf(deg - 225.0, -180.0, 180.0)) < 13.0 or absf(wrapf(deg - 306.0, -180.0, 180.0)) < 13.0 or absf(wrapf(deg - 132.0, -180.0, 180.0)) < 10.0:
			continue
		var p := TownPlan.PORTALS + Art.compass(deg, 22.4 + 1.5 * sin(i * 1.7))
		(tufts if i % 3 else buds).append(TownBuild.put(p.x, p.z, 0.8 + 0.35 * sin(i * 2.3), i * 1.1))
	t.scatter("MoonFlowers", func(k: TownKit) -> void:
		k.foliage(Vector3(0, 0.2, 0), Vector3(1.5, 0.6, 1.5), Color("7fd6a8"), Color("3a8f86"), 3.0, 0.0, 8, 4)
		k.flowers(Vector3(0, 0.2, 0), 0.6, [Color("bfeaff"), Color("e3c8ff"), Color("ffd0f0")], 5, 0.5), tufts)
	t.scatter("SmallCrystals", func(k: TownKit) -> void: Art.geode(k, Vector3.ZERO, 1.0, [CYAN, VIOLET, PINK], 5), buds)


## Trees of the old magic outside the ring wall, their leaves violet and rose.
static func _trees(t: TownBuild) -> void:
	var places: Array[Transform3D] = []
	for p: Array in [[151.0, 27.6, 1.0], [171.0, 28.4, 1.2], [195.0, 27.8, 1.0], [254.0, 27.8, 1.0], [275.0, 28.6, 1.2], [324.0, 28.0, 1.05]]:
		var at := TownPlan.PORTALS + Art.compass(p[0], p[1])
		places.append(TownBuild.put(at.x, at.z, p[2], p[0]))
		t.solid_round(at, 0.6, 4.0)
	t.scatter("MagicTrees", func(k: TownKit) -> void:
		k.tree(Vector3.ZERO, 7.6, Color("b89cf4"), Color("ffd2f2"), 0.4, 4, Color("e2d8ee"))
		k.wisteria(Vector3(-1.9, 4.5, 0.9), Vector3(1.9, 4.6, 0.8), 1.5, Color("ffc4ee"), Color("b89cf4"), 5)
		k.wisteria(Vector3(1.5, 4.5, -1.0), Vector3(-1.6, 4.4, -0.9), 1.3, Color("ffc4ee"), Color("b89cf4"), 4)
		Art.geode(k, Vector3(1.0, 0, 0.7), 1.1, [CYAN, VIOLET, PINK], 4, 0.5), places, {"view": 95.0, "shadow": true})


## The crystals turn once in a minute and a half.
static func life(t: TownBuild) -> void:
	var mi := t.piece("Crystals", TownPlan.PORTALS, 0.0, _crystals, {"view": TownBuild.SKYLINE, "open": true})
	# Out of sight while the camera is among them or they stand before the hero.
	mi.add_to_group(ThirdPersonCamera.FADE_GROUP)
	var turn := mi.create_tween().set_loops()
	turn.tween_property(mi, "rotation:y", TAU, 90.0).from(0.0)
