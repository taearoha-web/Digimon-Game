extends RefCounted
## ทุ่งลาเวนเดอร์: long rows of lavender sweeping round a hill's foot to an ivory windmill, a
## stone cottage under a violet roof with its beehives, an old wagon heaped with flowers and a
## swing under a blossom tree.

const Kit := preload("res://world/town/quarters/rim_kit.gd")
const IVORY := TownKit.IVORY
const GOLD_TRIM := TownKit.TRIM_GOLD
const WOOD := Color("b98052")
const LILAC := Color("cba4f6")
const LILAC_LOW := Color("9c70dc")
## The rows are arcs round this spot (x, z in the place's own measures).
const HUB := Vector2(-46.0, -9.0)
## Where no lavender grows: [x, z, radius].
const FREE := [[9.0, -17.5, 5.6], [-12.0, -7.0, 5.4], [14.5, -2.0, 4.6], [-7.0, 1.4, 2.9], [-5.6, -3.4, 2.3], [2.0, -1.0, 3.4], [5.6, 4.2, 2.2]]


static func build(t: TownBuild) -> void:
	var c := TownPlan.LAVENDER
	var yaw := Kit.inward(c)
	_field(t, c, yaw)
	await t.pace()
	t.piece("Windmill", Kit.spot(c, yaw, 9.0, -17.5), yaw, _windmill, {"view": TownBuild.SKYLINE})
	t.piece("LavenderCottage", Kit.spot(c, yaw, -12.0, -7.0), yaw + 0.55, _cottage)
	await t.pace()
	t.piece("LavenderThings", c, yaw, _things, {"view": 70.0})
	t.piece("SwingTree", Kit.spot(c, yaw, 14.5, -2.0), yaw, _swing_tree, {"open": true, "view": 100.0})
	t.sign("ทุ่งลาเวนเดอร์", Kit.spot(c, yaw, 5.6, 4.32, 1.5), yaw, 0.9)
	t.solid_round(Kit.spot(c, yaw, 9.0, -17.5), 3.3)
	t.solid(Kit.spot(c, yaw, -12.0, -7.0), Vector3(5.6, 4.0, 4.6), yaw + 0.55)
	t.solid_round(Kit.spot(c, yaw, 14.5, -2.0), 0.7)
	t.solid(Kit.spot(c, yaw, -7.0, 1.4), Vector3(3.2, 1.6, 1.9), yaw + 0.35)
	t.solid(Kit.spot(c, yaw, -5.6, -3.4), Vector3(2.8, 1.2, 0.8), yaw + 0.3)
	for r in [Vector3(0, -12, 17), Vector3(12, -6, 12), Vector3(-10, -6, 11)]:
		var p := Kit.spot(c, yaw, r.x, r.y)
		t.lawn(p.x, p.z, r.z)
		t.keep(p.x, p.z, r.z + 1.0)


static func life(t: TownBuild) -> void:
	var yaw := Kit.inward(TownPlan.LAVENDER)
	var sails := t.piece("WindmillSails", Kit.spot(TownPlan.LAVENDER, yaw, 9.0, -17.5) + Basis(Vector3.UP, yaw) * Vector3(0, 8.7, 3.55), 0.0, _sails, {"view": TownBuild.SKYLINE})
	var turn := Basis(Vector3.UP, yaw)
	sails.basis = turn
	var spin := sails.create_tween().set_loops()
	spin.tween_method(func(a: float) -> void: sails.basis = turn * Basis(Vector3(0, 0, 1), -a), 0.0, TAU, 22.0)


# --- The field --------------------------------------------------------------------------------

static func _field(t: TownBuild, c: Vector3, yaw: float) -> void:
	var rows: Array = []
	for i in 17:
		var r := 30.0 + i * 2.25
		# The seventh row is the way in: it leads round to the mill.
		if i == 8:
			continue
		var line := []
		for p: Vector3 in Kit.arc(HUB.x, HUB.y, r, 0.36, -0.52, 1.25):
			# The promenade's edge slants across the front.
			var edge := 4.3 + 0.17 * p.x
			var ok := p.z < edge and p.z > -27.0
			for f in FREE:
				if Vector2(p.x - float(f[0]), p.z - float(f[1])).length() < float(f[2]):
					ok = false
			if ok:
				line.append(p)
				continue
			if line.size() > 2:
				rows.append(line)
			line = []
		if line.size() > 2:
			rows.append(line)
	t.piece("LavenderRows", c, yaw, func(k: TownKit) -> void:
		for line in rows:
			Kit.row(k, line, 1.6, 0.62, Color("7fa868"), LILAC, 3.0), {"view": 125.0, "shadow": false})
	var places: Array[Transform3D] = []
	var tints: Array[Color] = []
	for line in rows:
		for i in line.size() - 1:
			for half: float in [0.25, 0.75]:
				var p: Vector3 = (line[i] as Vector3).lerp(line[i + 1], half)
				var a := t.rng.randf() * TAU
				places.append(TownBuild.put(p.x + t.rng.randf_range(-0.15, 0.15), p.z + t.rng.randf_range(-0.15, 0.15), t.rng.randf_range(0.85, 1.2), a, 0.3))
				tints.append(Color("ffffff").lerp([Color("ffd2f2"), Color("d8c8ff"), Color("c4d0ff")][t.rng.randi() % 3], 0.7))
	Kit.grow(t, "LavenderSpikes", c, yaw, _spikes, places, {"view": 62.0, "tints": tints})


## A tuft of lavender spikes.
static func _spikes(k: TownKit) -> void:
	k.sway = 1.4
	for i in 9:
		var a := i * 2.4
		var out := Vector3(cos(a), 0, sin(a))
		var root := out * (0.08 + 0.06 * i)
		var tip := out * (0.16 + 0.09 * i) + Vector3(0, 0.98 - 0.045 * i, 0)
		var side := Vector3(-sin(a), 0, cos(a)) * 0.075
		var mid := root.lerp(tip, 0.55)
		k.of(TownKit.PAINT, func() -> void:
			k.tri(root + Vector3(0, 0.1, 0), mid - side, mid + side, LILAC_LOW, LILAC, LILAC)
			k.tri(mid + side, mid - side, tip, LILAC, LILAC, Color("ecdcff")))


# --- The windmill -----------------------------------------------------------------------------

static func _windmill(k: TownKit) -> void:
	k.tower(Vector3.ZERO, [[3.45, 0.0], [3.35, 0.7], [3.05, 1.5]], TownKit.MARBLE_LOW, TownKit.STONE, 16)
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[3.05, 1.45], [2.75, 4.6], [2.35, 8.4], [2.5, 8.8]], Color("fbeedd"), 16, IVORY))
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [1.5, 7.4]:
			var r := 3.07 if y < 2.0 else 2.47
			k.lathe(Vector3.ZERO, [[r, y - 0.09], [r + 0.12, y], [r, y + 0.09]], GOLD_TRIM, 16))
	# Timbering: slanted beams between the gallery and the cap.
	k.of(TownKit.PAINT, func() -> void:
		for i in 8:
			var a := TAU * (i + 0.5) / 8.0
			var d := Vector3(sin(a), 0, cos(a))
			var e := Vector3(sin(a + PI * 0.25), 0, cos(a + PI * 0.25))
			k.post(d * 2.72 + Vector3(0, 4.7, 0), d * 2.42 + Vector3(0, 7.4, 0), 0.10, 0.09, WOOD, 4)
			if i % 2 == 0:
				k.post(d * 2.72 + Vector3(0, 4.9, 0), (d + e).normalized() * 2.62 + Vector3(0, 6.1, 0), 0.07, 0.07, WOOD, 4)
				k.post((d + e).normalized() * 2.62 + Vector3(0, 6.1, 0), e * 2.44 + Vector3(0, 7.3, 0), 0.07, 0.07, WOOD, 4)
		# The gallery.
		k.lathe(Vector3.ZERO, [[2.75, 4.45], [3.75, 4.6], [3.75, 4.78], [2.7, 4.8]], WOOD, 16, WOOD.lightened(0.2), true)
		for i in 12:
			var d := Vector3(sin(TAU * i / 12.0), 0, cos(TAU * i / 12.0))
			k.post(d * 2.9 + Vector3(0, 3.7, 0), d * 3.6 + Vector3(0, 4.55, 0), 0.07, 0.07, WOOD, 4)
			k.post(d * 3.62 + Vector3(0, 4.75, 0), d * 3.62 + Vector3(0, 5.6, 0), 0.05, 0.05, IVORY, 4)
		k.lathe(Vector3.ZERO, [[3.56, 5.58], [3.62, 5.66], [3.68, 5.58]], IVORY, 16))
	k.hat(Vector3(0, 8.7, 0), 3.0, 4.6, TownKit.ROOFS.plum, 0.7, 2.4, 16)
	# The axle's house and the axle.
	k.block(Vector3(0, 8.7, 2.2), Vector3(1.5, 1.5, 1.4), WOOD, TownKit.WOOD)
	k.on(Vector3(0, 9.4, 2.15), 0.0, func() -> void: k.gable(Vector3.ZERO, 1.5, 1.3, 0.9, TownKit.ROOFS.plum, GOLD_TRIM, 0.3, 0.22))
	k.of(TownKit.GOLD, func() -> void: k.post(Vector3(0, 8.7, 2.6), Vector3(0, 8.7, 3.6), 0.2, 0.18, Kit.BRASS, 8))
	k.door(Vector3(0, 0, 3.36), Basis.IDENTITY, 1.5, 2.5, Color("8a5ad0"), GOLD_TRIM, TownKit.MARBLE)
	for w in [[0.0, 5.3, 2.72, 1.0, 1.5], [0.95, 2.7, 2.93, 0.7, 1.1], [-0.95, 2.7, 2.93, 0.7, 1.1], [1.6, 5.7, 2.66, 0.7, 1.1], [-1.6, 5.7, 2.66, 0.7, 1.1]]:
		var turn := Basis(Vector3.UP, float(w[0]))
		k.window(turn * Vector3(0, w[1], float(w[2])), turn, w[3], w[4], Color("8a5a3c"))
	Kit.roses(k, [Vector3(-1.25, 0.5, 3.5), Vector3(-1.3, 1.4, 3.35), Vector3(-1.1, 2.3, 3.3), Vector3(-0.4, 2.95, 3.25), Vector3(0.5, 2.95, 3.25), Vector3(1.15, 2.2, 3.3)], 0.95, [Color("c79aff"), Color("fff0ff"), Kit.ROSE], Vector3(0, 0.1, 1), 2)
	# Sacks of flour and a barrel by the door.
	k.of(TownKit.PAINT, func() -> void:
		for s in [[2.1, 0.45, 3.0, 0.95], [2.9, 0.42, 2.5, 0.9], [2.45, 1.05, 2.75, 0.8]]:
			k.ball(Vector3(s[0], s[1], s[2]), Vector3(1.0, 1.05, 0.85) * float(s[3]), Color("fff2da"), Color("d8bf96"), 8, 5))
	k.barrel(Vector3(-2.7, 0, 2.7), 0.5, 1.1)
	k.lantern(Vector3(0.0, 4.4, 3.75), TownKit.WARM_LIGHT, 1.4)


## The four sails round their hub at the origin, looking to +z: gold lattices, cream cloth.
static func _sails(k: TownKit) -> void:
	k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3.ZERO, [[0.0, -0.2], [0.42, -0.1], [0.42, 0.12], [0.2, 0.35], [0.0, 0.5]], GOLD_TRIM, 10, Color(0, 0, 0, 0), false, Basis(Vector3.RIGHT, PI * 0.5)))
	for i in 4:
		k.on(Vector3.ZERO, Basis(Vector3(0, 0, 1), PI * 0.5 * i + 0.4), func() -> void:
			k.of(TownKit.PAINT, func() -> void:
				k.post(Vector3.ZERO, Vector3(0, 6.6, 0), 0.13, 0.07, WOOD, 5)
				for y in 6:
					k.post(Vector3(-0.12, 1.5 + y, 0.02), Vector3(1.5, 1.5 + y, 0.12), 0.04, 0.04, WOOD.lightened(0.15), 3)
				k.post(Vector3(1.48, 1.4, 0.1), Vector3(1.48, 6.6, 0.1), 0.05, 0.05, WOOD.lightened(0.15), 4))
			var rings := []
			for j in 6:
				var y := 1.5 + j * 1.0
				rings.append([Vector3(0.05, y, 0.07), Vector3(0.75, y, 0.30 if j % 2 else 0.22), Vector3(1.42, y, 0.16)])
			Kit.skin(k, rings, func(r: int, i2: int) -> Color: return Color("fff6e6") if (r % 2) == 0 else (Color("d9c2ff") if i2 != 1 else Color("ead9ff")), Callable(), Vector3(0, 0, 1))
			k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(0, 6.7, 0), Vector3.ONE * 0.28, GOLD_TRIM, Color(0, 0, 0, 0), 6, 4)))


# --- The cottage ------------------------------------------------------------------------------

static func _cottage(k: TownKit) -> void:
	k.block(Vector3(0, 0.25, 0), Vector3(6.0, 0.5, 4.9), TownKit.MARBLE_LOW, TownKit.STONE)
	k.block(Vector3(0, 1.9, 0), Vector3(5.5, 2.9, 4.4), Color("eee0cf"), TownKit.STONE)
	k.gable_wall(Vector3(0, 3.3, 0), 5.5, 3.3, 2.2, IVORY)
	k.gable_wall(Vector3(0, 3.3, 0), 5.5, 3.3, -2.2, IVORY)
	k.gable(Vector3(0, 3.25, 0), 5.5, 4.4, 3.4, TownKit.ROOFS.plum, GOLD_TRIM, 0.42, 0.65)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 3.36, 2.24), Vector3(5.7, 0.2, 0.16), WOOD)
		k.post(Vector3(0, 3.4, 2.25), Vector3(0, 6.0, 2.25), 0.09, 0.09, WOOD, 4)
		for s: float in [-1.0, 1.0]:
			k.post(Vector3(s * 2.5, 3.45, 2.25), Vector3(s * 0.2, 5.3, 2.25), 0.08, 0.08, WOOD, 4))
	k.of(TownKit.WINDOW, func() -> void: k.lathe(Vector3(0, 4.35, 2.33), [[0.52, 0.0], [0.0, 0.02]], TownKit.WARM_LIGHT, 12, Color(0, 0, 0, 0), true, Basis(Vector3.RIGHT, PI * 0.5)))
	k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0, 4.35, 2.3), [[0.62, 0.0], [0.62, 0.12], [0.5, 0.12]], GOLD_TRIM, 12, Color(0, 0, 0, 0), true, Basis(Vector3.RIGHT, PI * 0.5)))
	k.door(Vector3(-1.0, 0.1, 2.24), Basis.IDENTITY, 1.25, 2.3, Color("8a5ad0"), GOLD_TRIM, TownKit.MARBLE)
	k.window(Vector3(1.35, 1.25, 2.22), Basis.IDENTITY, 1.4, 1.5, WOOD)
	for s: float in [-1.0, 1.0]:
		k.window(Vector3(s * 2.77, 1.3, 0.2), Basis(Vector3.UP, s * PI * 0.5), 1.2, 1.4, WOOD)
	# Flower box, wisteria under the eaves, a round chimney.
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(1.35, 1.05, 2.5), Vector3(1.8, 0.3, 0.4), WOOD))
	k.foliage(Vector3(1.35, 1.28, 2.52), Vector3(1.8, 0.45, 0.5), Kit.LEAF, Kit.LEAF_LOW, 3.0, 0.3, 8, 4)
	for i in 6:
		Kit.bloom(k, Vector3(0.65 + i * 0.28, 1.45 + 0.06 * (i % 2), 2.68), 0.14, [Kit.ROSE, Color("fff0ff"), LILAC][i % 3], Vector3(0, 0.5, 0.85))
	k.wisteria(Vector3(-2.9, 3.2, 2.7), Vector3(0.6, 3.5, 2.75), 1.0, Color("c79aff"), Color("eed9ff"), 7)
	k.wisteria(Vector3(2.0, 3.4, 2.7), Vector3(3.1, 3.0, 2.6), 1.5, Color("c79aff"), Color("eed9ff"), 3)
	k.block(Vector3(1.7, 5.6, -0.8), Vector3(0.8, 2.6, 0.8), TownKit.MARBLE_LOW, TownKit.STONE, 0.9)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(1.7, 6.95, -0.8), Vector3(1.0, 0.18, 1.0), TownKit.MARBLE)
		k.lathe(Vector3(1.7, 7.0, -0.8), [[0.24, 0.0], [0.3, 0.5], [0.2, 0.5]], Color("e8845a"), 8)
		for i in 4:
			k.ball(Vector3(1.8 + i * 0.3, 7.9 + i * 0.62, -0.8 - i * 0.12), Vector3.ONE * (0.5 + i * 0.2), Color("ffffff"), Color("dfe4f4"), 7, 4))
	k.lantern(Vector3(-2.0, 2.9, 2.6), TownKit.WARM_LIGHT, 1.1)
	# Bushes and a stack of logs at its foot.
	for b in [[-2.7, 2.7, 1.2], [3.0, 2.3, 1.3], [2.3, 2.95, 0.9], [-3.1, 0.6, 1.4], [3.2, -0.6, 1.4]]:
		k.foliage(Vector3(b[0], float(b[2]) * 0.32, b[1]), Vector3(b[2], float(b[2]) * 0.8, b[2]), LILAC, Color("7fa868"), 3.2, b[0], 8, 4)


# --- What stands about ------------------------------------------------------------------------

static func _things(k: TownKit) -> void:
	# The name: a board under a little roof, lavender at its feet.
	k.on(Vector3(5.6, 0, 4.2), 0.0, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.lathe(Vector3(s * 1.75, 0, 0), [[0.16, 0.0], [0.11, 0.4], [0.1, 2.15]], WOOD, 6, WOOD.lightened(0.15)))
		Kit.board(k, Vector3(0, 1.5, 0), Basis.IDENTITY, 3.0, 0.8, Color("9a78e0"))
		k.on(Vector3(0, 2.1, 0), PI * 0.5, func() -> void: k.gable(Vector3.ZERO, 0.4, 3.4, 0.4, [Color("a582ea"), Color("d6bcff")], GOLD_TRIM, 0.2, 0.12))
		for x in 7:
			k.foliage(Vector3(-1.8 + x * 0.6, 0.25, 0.1 * sin(x * 2.0)), Vector3(0.75, 0.75, 0.7), LILAC, Color("7fa868"), 3.4, x, 6, 4))
	_wagon(k)
	_hives(k)
	# The clearing: a bench among the rows, looking at the mill, and stepping stones to it.
	k.bench(Vector3(3.9, 0, -1.4), Basis(Vector3.UP, -PI * 0.5 - 0.2), 2.4, WOOD.lightened(0.12))
	k.of(TownKit.PAINT, func() -> void:
		var i := 0
		for p: Vector3 in Kit.arc(HUB.x, HUB.y, 48.0, 0.27, -0.16, 1.15):
			if p.z < -13.5:
				break
			k.lathe(p + Vector3(0.25 * sin(i * 2.1), 0, 0), [[0.52, 0.0], [0.46, 0.06], [0.0, 0.07]], TownKit.MARBLE_LOW, 7, TownKit.MARBLE)
			i += 1)
	# Baskets of cut lavender.
	for b in [Vector3(2.9, 0, 1.4), Vector3(3.6, 0, 1.9)]:
		Kit.basket(k, b, 0.42, [LILAC, Color("d8b8ff")])
		for i in 6:
			k.of(TownKit.PAINT, func() -> void: k.post(b + Vector3(0.1 * cos(i * 2.0), 0.35, 0.1 * sin(i * 2.0)), b + Vector3(0.38 * cos(i * 2.0), 0.95, 0.38 * sin(i * 2.0)), 0.03, 0.06, LILAC_LOW, 3, Color("d8b8ff")))
	# Butterflies over the rows.
	for b in [[0.5, 1.7, -4.0], [6.0, 1.5, -3.0], [-1.5, 1.9, -8.0], [12.0, 1.8, 2.5]]:
		butterfly(k, Vector3(b[0], b[1], b[2]), 0.32, [Color("ffd76a"), Color("ffffff"), Color("ff9ac8"), Color("8fdcff")][int(b[1] * 10.0) % 4], b[0])


## Two pairs of bright wings that sway.
static func butterfly(k: TownKit, at: Vector3, r: float, col: Color, turn := 0.0) -> void:
	k.on(at, Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -0.5), func() -> void:
		k.sway = 5.0
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.tri(Vector3.ZERO, Vector3(s * r, r * 0.7, -r * 0.6), Vector3(s * r * 0.95, r * 0.45, r * 0.15), col.darkened(0.2), col, col.lightened(0.3))
				k.tri(Vector3.ZERO, Vector3(s * r * 0.95, r * 0.45, r * 0.15), Vector3(s * r * 0.55, r * 0.3, r * 0.7), col.darkened(0.2), col.lightened(0.3), col)
			k.post(Vector3(0, 0, -r * 0.4), Vector3(0, 0, r * 0.45), 0.025, 0.02, Color("4a3450"), 3))
		k.sway = 0.0)


static func _wagon(k: TownKit) -> void:
	k.on(Vector3(-7.0, 0, 1.4), 0.35, func() -> void:
		k.block(Vector3(0, 0.95, 0), Vector3(3.0, 0.14, 1.5), WOOD, TownKit.WOOD)
		k.of(TownKit.WOOD, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.quad(Vector3(-1.6, 1.65, s * 0.95), Vector3(1.6, 1.65, s * 0.95), Vector3(1.5, 1.0, s * 0.75), Vector3(-1.5, 1.0, s * 0.75), WOOD.lightened(0.18), WOOD))
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.box(Vector3(0, 1.68, s * 0.96), Vector3(3.3, 0.1, 0.1), WOOD.lightened(0.25))
				for x: float in [-1.5, -0.5, 0.5, 1.5]:
					k.post(Vector3(x, 0.9, s * 0.76), Vector3(x * 1.05, 1.75, s * 1.0), 0.05, 0.05, WOOD, 4)
				k.quad(Vector3(s * 1.6, 1.65, -0.95), Vector3(s * 1.6, 1.65, 0.95), Vector3(s * 1.5, 1.0, 0.75), Vector3(s * 1.5, 1.0, -0.75), WOOD.lightened(0.1), WOOD)
			k.post(Vector3(1.5, 0.85, 0.35), Vector3(3.2, 0.25, 0.3), 0.06, 0.05, WOOD, 5)
			k.post(Vector3(1.5, 0.85, -0.35), Vector3(3.2, 0.25, -0.3), 0.06, 0.05, WOOD, 5))
		for x: float in [-1.0, 1.0]:
			for s: float in [-1.0, 1.0]:
				wheel(k, Vector3(x, 0.62, s * 1.08), 0.62, WOOD.lightened(0.1))
		for i in 7:
			var p := Vector3(-1.2 + (i % 4) * 0.8, 1.75 + 0.22 * (i % 2), -0.35 if i < 4 else 0.35)
			k.foliage(p, Vector3(1.0, 0.85, 0.9), [LILAC, Kit.LEAF, Color("c79aff"), Kit.LEAF][i % 4], Kit.LEAF_LOW, 3.2, i, 7, 4)
		for i in 16:
			var a := i * 2.4
			var r := sqrt((i + 0.5) / 16.0)
			Kit.bloom(k, Vector3(cos(a) * r * 1.45, 2.32 - 0.4 * r * r + 0.06 * (i % 2), sin(a) * r * 0.8), 0.24, [Kit.ROSE, Color("fff3a8"), Color("ffffff"), Color("c79aff"), Color("ff9a6a")][i % 5], Vector3(cos(a) * r * 0.7, 1, sin(a) * r * 0.7 + 0.25).normalized()))


## A spoked wheel standing at `centre`, its axle along z.
static func wheel(k: TownKit, centre: Vector3, r: float, col: Color, rim := TownKit.TRIM_GOLD) -> void:
	var face := Basis(Vector3.RIGHT, PI * 0.5)
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(centre, [[r * 0.86, -0.05], [r, -0.05], [r, 0.05], [r * 0.86, 0.05], [r * 0.86, -0.05]], col, 14, Color(0, 0, 0, 0), true, face)
		for i in 4:
			var d := Vector3(cos(PI * i / 4.0), sin(PI * i / 4.0), 0) * r * 0.9
			k.post(centre - d, centre + d, 0.04, 0.04, col.darkened(0.1), 4))
	k.of(TownKit.GOLD, func() -> void: k.ball(centre, Vector3.ONE * r * 0.36, rim, Color(0, 0, 0, 0), 7, 4))


## Straw hives on a bench and a pot of honey.
static func _hives(k: TownKit) -> void:
	k.on(Vector3(-5.6, 0, -3.4), 0.3, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.box(Vector3(0, 0.5, 0), Vector3(3.0, 0.12, 0.85), WOOD.lightened(0.1))
			for x: float in [-1.2, 1.2]:
				k.box(Vector3(x, 0.24, 0), Vector3(0.16, 0.48, 0.7), WOOD)
			for i in 3:
				var foot := Vector3(-0.95 + i * 0.95, 0.56, 0)
				k.lathe(foot, [[0.42, 0.0], [0.45, 0.2], [0.38, 0.55], [0.22, 0.78], [0.0, 0.88]], Color("e8a93c"), 10, Color("ffdf8a"), false, Basis.IDENTITY, Vector2(8.0, 0.42))
				k.lathe(foot + Vector3(0, 0.2, 0.40), [[0.11, 0.0], [0.0, 0.05]], Color("5a3a24"), 7, Color(0, 0, 0, 0), true, Basis(Vector3.RIGHT, PI * 0.5)))
		k.sway = 5.0
		k.of(TownKit.MAGIC, func() -> void:
			for i in 8:
				k.ball(Vector3(-1.2 + i * 0.36, 1.35 + 0.35 * sin(i * 2.2), 0.55 + 0.3 * cos(i * 1.7)), Vector3(0.10, 0.08, 0.08), Color("ffd23a"), Color("b8780a"), 4, 3))
		k.sway = 0.0
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3(1.9, 0, 0.3), [[0.22, 0.0], [0.34, 0.2], [0.34, 0.5], [0.24, 0.62], [0.28, 0.7]], Color("fff0cf"), 9)
			k.lathe(Vector3(1.9, 0, 0.3), [[0.35, 0.36], [0.31, 0.56], [0.25, 0.64], [0.29, 0.72], [0.0, 0.78]], Color("ffb52e"), 9)))


## The blossom tree with the swing on its long bough.
static func _swing_tree(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.tube([Vector3(0, -0.1, 0), Vector3(0.15, 1.2, 0), Vector3(-0.1, 3.0, 0.1), Vector3(0.3, 5.2, 0)], [0.85, 0.52, 0.42, 0.26], TownKit.BARK, 8, TownKit.BARK.lightened(0.15))
		k.tube([Vector3(-0.1, 2.9, 0.1), Vector3(-1.4, 3.9, 0.5), Vector3(-4.2, 4.3, 0.9)], [0.32, 0.24, 0.12], TownKit.BARK, 6, TownKit.BARK.lightened(0.15))
		k.tube([Vector3(0, 3.4, 0), Vector3(1.4, 4.6, -0.4), Vector3(2.6, 5.2, -0.5)], [0.28, 0.2, 0.1], TownKit.BARK, 6)
		for i in 5:
			var a := i * 1.256
			k.tube([Vector3(cos(a) * 0.4, 0.4, sin(a) * 0.4), Vector3(cos(a) * 1.2, 0.02, sin(a) * 1.2)], [0.24, 0.05], TownKit.BARK, 5))
	var pink := Color("ffb8e4")
	var low := Color("c878d8")
	for p in [[0.3, 7.0, 0.0, 4.4, 3.4], [-1.9, 6.0, 0.7, 3.2, 2.4], [-4.0, 5.3, 0.9, 2.6, 1.9], [2.4, 6.0, -0.5, 3.2, 2.5], [0.4, 5.9, 1.9, 2.9, 2.1], [0.2, 6.0, -2.0, 3.0, 2.2], [-1.0, 8.0, 0.2, 2.6, 1.9]]:
		k.foliage(Vector3(p[0], p[1], p[2]), Vector3(p[3], p[4], p[3]), pink, low, 2.4, p[0], 10, 6)
	k.wisteria(Vector3(-5.0, 4.8, 1.0), Vector3(-1.6, 4.9, 1.6), 1.5, Color("ffc4ea"), Color("fff0ff"), 6)
	k.wisteria(Vector3(1.2, 5.2, 1.6), Vector3(3.4, 5.4, 0.4), 1.4, Color("ffc4ea"), Color("fff0ff"), 4)
	# The swing: ropes wound with blossom, a broad seat with a cushion.
	k.sway = 1.2
	for x: float in [-3.75, -2.35]:
		Kit.rope(k, Vector3(x, 4.15, 0.75), Vector3(x, 0.78, 0.75), 0.0, 0.04)
		for i in 4:
			k.foliage(Vector3(x, 1.6 + i * 0.62, 0.75), Vector3(0.3, 0.4, 0.3), Kit.LEAF, Kit.LEAF_LOW, 4.0, i, 5, 3)
			Kit.bloom(k, Vector3(x + 0.08, 1.7 + i * 0.62, 0.92), 0.13, [Kit.ROSE, Color("ffffff")][i % 2], Vector3(0, 0.2, 1))
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(-3.05, 0.76, 0.75), Vector3(1.75, 0.1, 0.6), WOOD.lightened(0.2))
		k.box(Vector3(-3.05, 0.87, 0.75), Vector3(1.3, 0.13, 0.52), Color("c79aff")))
	k.sway = 0.0
