extends RefCounted
## ลานประลองและปราสาทกิลด์: from the plaza a trophy arch between the league's keeper and the
## winners' podium, the open ring with its stands, then the way past the champion and the guilds' tents to the
## moat and the guild castle, its gate behind the door to the guild halls.
##
## Places are given along the way (`u`, metres from the town's middle to the south-east) and
## across it (`v`, to the north-east): see spot().

const Art := preload("res://world/town/quarters/realm_art.gd")
const Castle := preload("res://world/town/quarters/castle_art.gd")

const GOLD := TownKit.TRIM_GOLD
const RED := Castle.RED
const ROYAL := Castle.ROYAL
const CREAM := Castle.CREAM
## Everything here looks to the plaza.
const FACING := -PI * 0.75
## Along the way: the ring's middle, the champion, the castle's middle.
const RING_U := 79.2
const HALL_U := 127.28
## The winners' podium (u, v), across the arch from the league's keeper (Zone._villagers).
const PODIUM := Vector2(66.2, 6.6)


static func spot(u: float, v: float) -> Vector3:
	return Vector3(u + v, 0, u - v) * sqrt(0.5)


static func build(t: TownBuild) -> void:
	_keep(t)
	await t.pace()
	_front(t)
	await t.pace()
	_ring(t)
	await t.pace()
	_podium(t)
	_way(t)
	await t.pace()
	_camp(t)


static func _guild_color(i: int) -> Color:
	return WorldPlayers.GUILD_COLORS[WorldPlayers.GUILDS[i % WorldPlayers.GUILDS.size()]]


# --- The castle -------------------------------------------------------------------------------

## The keep: a hall with a rose window under a steep blue roof, wings under red ones, and
## the towers round them, the great one highest.
static func _keep(t: TownBuild) -> void:
	t.piece("Keep", TownPlan.GUILD_HALL, FACING, func(k: TownKit) -> void:
		# The hall.
		Castle.plaster(k, Vector3(0, 8.0, -1.2), Vector3(9.4, 16.0, 9.0), 0.0, 7)
		k.gable_wall(Vector3(0, 16.0, 0), 9.4, 7.4, 3.3, Castle.WALL, Castle.LIME)
		k.gable(Vector3(0, 16.0, -1.2), 9.4, 9.0, 7.6, Castle.BLUE)
		Castle.rose_window(k, Vector3(0, 13.4, 3.32), Basis.IDENTITY, 2.25)
		k.of(TownKit.GOLD, func() -> void:
			k.box(Vector3(0, 10.4, 3.36), Vector3(9.5, 0.22, 0.24), GOLD)
			k.box(Vector3(0, 15.95, 3.36), Vector3(9.5, 0.22, 0.24), GOLD))
		for x: float in [-3.1, 0.0, 3.1]:
			Castle.glass(k, Vector3(x, 6.4, 3.32), Basis.IDENTITY, 1.3, 3.2, [[Color("ff8fa0"), Color("d8405a"), Color("ffe27a")], [Color("8fd0ff"), Color("4a6ee0"), Color("fff0b0")], [Color("ffd98a"), Color("f0903a"), Color("8fe0ff")]][int(x / 3.0) + 1])
		# The wings, lower, a step back.
		for s: float in [-1.0, 1.0]:
			Castle.plaster(k, Vector3(s * 7.9, 5.6, -2.0), Vector3(6.6, 11.2, 7.0), 0.0, 5)
			k.gable_wall(Vector3(s * 7.9, 11.2, 0), 6.6, 5.2, 1.5, Castle.WALL, Castle.LIME)
			k.gable(Vector3(s * 7.9, 11.2, -2.0), 6.6, 7.0, 5.4, Castle.CRIMSON)
			for x: float in [-1.6, 1.6]:
				Castle.slit(k, Vector3(s * 7.9 + x, 7.8, 1.5), Basis.IDENTITY, 0.7, 1.9)
			Castle.slit(k, Vector3(s * 7.9, 12.2, 1.52), Basis.IDENTITY, 0.8, 1.7, Color("9fd4ff"))
			# A balcony under them.
			k.of(TownKit.PAINT, func() -> void: k.box(Vector3(s * 7.9, 7.1, 1.95), Vector3(5.0, 0.24, 1.1), Castle.WALL_LOW))
			k.rail(Vector3(s * 7.9 - 2.4, 7.2, 2.4), Vector3(s * 7.9 + 2.4, 7.2, 2.4), 0.8)
		# Two slender towers at the hall's corners, unlike.
		Castle.spire(k, Vector3(-4.9, 0, 3.0), 1.35, 18.5, 6.6, Castle.CRIMSON, 12, 3, 0.0, _guild_color(0))
		Castle.spire(k, Vector3(4.9, 0, 3.0), 1.35, 16.6, 6.2, Castle.BLUE, 12, 3, 0.0, _guild_color(1))
		# The great tower behind, its own little ones hung on its shoulders.
		Castle.spire(k, Vector3(0.6, 0, -5.2), 3.0, 23.5, 9.6, Castle.BLUE, 16, 4, 0.0, RED)
		for i in 3:
			var a := -0.9 + i * 0.95
			var at := Vector3(0.6 + sin(a) * 3.3, 18.6, -5.2 + cos(a) * 3.3)
			k.of(TownKit.PAINT, func() -> void: k.lathe(at, [[0.0, -1.5], [0.62, 0.0]], Castle.WALL_LOW, 8, Castle.WALL))
			k.tower(at, [[0.62, 0.0], [0.6, 2.4]], Castle.WALL, TownKit.STONE, 8)
			k.hat(at + Vector3(0, 2.4, 0), 0.92, 2.6, Castle.CRIMSON, 0.0, 0.0, 8)
			Castle.slit(k, at + Vector3(sin(a), 0, cos(a)) * 0.62 + Vector3(0, 0.8, 0), Basis(Vector3.UP, a), 0.3, 0.9)
		# The far towers, and the bridges to them.
		Castle.spire(k, Vector3(-13.0, 0, -3.4), 2.0, 13.6, 7.2, Castle.BLUE, 12, 2, 0.35, _guild_color(2))
		Castle.spire(k, Vector3(13.4, 0, -4.2), 2.3, 18.2, 8.2, Castle.CRIMSON, 12, 3, -0.35, _guild_color(3))
		k.arch(Vector3(11.6, 7.2, -2.4), Basis.IDENTITY, 2.2, 2.4, 0.8, Castle.WALL_LOW)
		k.block(Vector3(11.4, 10.4, -2.4), Vector3(3.6, 1.1, 1.4), Castle.WALL, TownKit.STONE)
		k.light(Vector3(0, 13.2, 4.9), Color("ffc0d0"), 2.4), {"view": TownBuild.SKYLINE})
	t.solid(TownPlan.GUILD_HALL + Vector3(0, 0, -0.2).rotated(Vector3.UP, FACING), Vector3(38.0, 9.0, 17.6), FACING)


## `line` (an arch of width `w` springing at `spring`) carried out to a block of wall
## `half` wide to each side and as high over the springing.
static func _boxed(line: Array[Vector2], spring: float, half: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p in line:
		if p.y <= spring + 0.001:
			out.append(Vector2(signf(p.x) * half, p.y))
			continue
		var d := p - Vector2(0, spring)
		out.append(Vector2(0, spring) + d * half / maxf(absf(d.x), absf(d.y)))
	return out


## The castle's front: the gatehouse behind the guild halls' door, ramparts to the corner
## towers, the bridge over the moat.
static func _front(t: TownBuild) -> void:
	t.piece("Gatehouse", TownPlan.GUILD_HALL, FACING, func(k: TownKit) -> void:
		var inner := TownKit.arch_line(6.0, 5.4, 16)
		Art.frame(k, inner, _boxed(inner, 2.4, 4.4), 10.0, 6.6, Castle.WALL, Castle.LIME)
		Art.piping(k, inner, 10.05, 0.17, GOLD)
		# Dressed stones round the opening.
		k.of(TownKit.PAINT, func() -> void:
			for i in 13:
				var a := PI * i / 12.0
				k.box(Vector3(cos(a) * 3.52, 2.4 + sin(a) * 3.52, 10.02), Vector3(0.74 if i % 2 else 0.95, 0.66, 0.16), Castle.WALL_LOW.lightened(0.12 * (i % 2)), Basis(Vector3(0, 0, 1), a), 0.05)
			for s: float in [-1.0, 1.0]:
				for i in 3:
					k.box(Vector3(s * 3.52, 0.4 + i * 0.7, 10.02), Vector3(0.74 if i % 2 else 0.95, 0.6, 0.16), Castle.WALL_LOW.lightened(0.12 * (i % 2)), Basis.IDENTITY, 0.05))
		k.block(Vector3(0, 7.9, 8.3), Vector3(8.8, 2.2, 3.4), Castle.WALL, Castle.LIME, 1.0, 0.0)
		# The board for the castle's name.
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 6.35, 10.12), Vector3(6.3, 1.15, 0.26), Color("3f58bc"), Basis.IDENTITY, 0.12))
		k.of(TownKit.GOLD, func() -> void:
			for y in [5.76, 6.94]:
				k.box(Vector3(0, y, 10.14), Vector3(6.6, 0.15, 0.4), GOLD)
			k.box(Vector3(0, 9.0, 8.3), Vector3(9.0, 0.2, 3.7), GOLD))
		k.of(TownKit.PAINT, func() -> void:
			for i in 6:
				k.box(Vector3((i - 2.5) * 1.42, 9.55, 9.75), Vector3(0.85, 0.95, 0.5), Castle.WALL, Basis.IDENTITY, 0.1))
		Castle.shield(k, Vector3(0, 8.0, 10.1), Basis.IDENTITY, 1.7, 1.75, RED, ROYAL)
		# The raised portcullis, and the light of the hall at the end of the stairs.
		k.of(TownKit.PAINT, func() -> void:
			for i in 9:
				var x := (i - 4) * 0.64
				k.post(Vector3(x, 4.15, 9.2), Vector3(x, 5.5, 9.2), 0.07, 0.07, Castle.IRON, 5)
				k.lathe(Vector3(x, 4.17, 9.2), [[0.0, -0.36], [0.12, 0.0]], Castle.IRON, 5)
			for y in [4.3, 4.85]:
				k.box(Vector3(0, y, 9.2), Vector3(5.6, 0.12, 0.12), Castle.IRON)
			for i in 5:
				k.box(Vector3(0, 0.1 + 0.2 * i, 9.2 - 0.42 * i), Vector3(5.9, 0.2, 0.46), Castle.WALL_LOW.lightened(0.05 * i), Basis.IDENTITY, 0.1))
		k.of(TownKit.WINDOW, func() -> void: k.panel(Vector3(0, 0.9, 6.9), Basis.IDENTITY, 5.9, 4.5, Color("ffe9b8"), Color("ffb45c")))
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.post(Vector3(s * 2.3, 0.9, 7.1), Vector3(s * 2.3, 4.6, 7.1), 0.22, 0.2, Castle.WALL, 8)
				k.tube([Vector3(s * 3.05, 5.0, 10.2), Vector3(s * 3.1, 2.6, 11.0), Vector3(s * 3.1, 0.2, 12.2)], [0.07, 0.07, 0.07], Castle.IRON, 5))
		k.light(Vector3(0, 3.6, 9.3), Castle.GLOW, 2.4)
		# The gate's own two towers.
		for s: float in [-1.0, 1.0]:
			var foot := Vector3(s * 5.9, 0, 8.8)
			Castle.spire(k, foot, 1.95, 12.4 if s < 0.0 else 11.2, 6.4, Castle.BLUE if s < 0.0 else Castle.CRIMSON, 12, 0, 0.0, RED if s < 0.0 else ROYAL)
			k.banner(foot + Vector3(0, 6.9, 2.05), Basis.IDENTITY, 1.7, 4.4, RED if s < 0.0 else ROYAL)
			k.of(TownKit.GOLD, func() -> void: k.ball(foot + Vector3(0, 5.4, 2.12), Vector3(0.85, 0.85, 0.12), GOLD, Color(0, 0, 0, 0), 8, 5))
			for x: float in [-0.95, 0.95]:
				k.lantern(foot + Vector3(x, 3.3, 2.2), Castle.GLOW, 1.0)
		# The bridge.
		k.block(Vector3(0, 0.05, 11.3), Vector3(6.2, 0.14, 2.6), Color("c08a5c"), TownKit.WOOD)
		k.of(TownKit.GOLD, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.box(Vector3(s * 3.12, 0.1, 11.3), Vector3(0.14, 0.2, 2.7), GOLD)), {"view": 150.0})
	t.piece("Ramparts", TownPlan.GUILD_HALL, FACING, func(k: TownKit) -> void:
		for s: float in [-1.0, 1.0]:
			if s < 0.0:
				Castle.rampart(k, Vector3(-7.4, 0, 7.6), Vector3(-16.2, 0, 7.6), 5.6)
			else:
				Castle.rampart(k, Vector3(16.2, 0, 7.6), Vector3(7.4, 0, 7.6), 5.6)
			Castle.spire(k, Vector3(s * 17.6, 0, 7.0), 1.9, 9.0 if s < 0.0 else 10.2, 5.6, Castle.CRIMSON if s < 0.0 else Castle.BLUE, 12, 2, s * 0.3, _guild_color(1 if s < 0.0 else 0))
			if s < 0.0:
				Castle.rampart(k, Vector3(-17.8, 0, 6.0), Vector3(-15.2, 0, -5.0), 5.0)
			else:
				Castle.rampart(k, Vector3(15.4, 0, -5.0), Vector3(17.8, 0, 6.0), 5.0)
			# The guilds' banners on the wall, roses at its foot.
			for i in 2:
				k.banner(Vector3(s * (10.2 + 4.2 * i), 5.05, 8.55), Basis.IDENTITY, 1.35, 3.3, _guild_color(i * 2 + (0 if s < 0.0 else 1)).darkened(0.08))
			for x: float in [8.6, 12.3]:
				Castle.slit(k, Vector3(s * x, 3.0, 8.31), Basis.IDENTITY, 0.42, 1.25)
			# Roses climbing up beside the towers, over the battlements.
			for v: Array in [[8.9, 5.9, 2.2], [15.0, 5.9, 2.7]]:
				k.wisteria(Vector3(s * float(v[0]) - 0.7, v[1], 8.62), Vector3(s * float(v[0]) + 0.7, v[1], 8.62), v[2], Color("9be07a"), Color("ff9ac0"), 4)
			Art.hedge(k, Vector3(s * 12.0, 0, 9.45), Vector3(8.0, 0.75, 0.8), Color("8ade7e"), Color("48a468"))
			for i in 13:
				var tint: Color = [Color("ff8fb0"), Color("fff0f4"), Color("ff6a7e")][i % 3]
				k.of(TownKit.PAINT, func() -> void: k.ball(Vector3(s * (8.3 + i * 0.6), 0.72 + 0.12 * sin(i * 2.0), 9.72 - 0.25 * (i % 2)), Vector3.ONE * 0.34, tint, tint.darkened(0.15), 6, 4))
			# The moat, its kerbs of stone, lilies on it.
			k.of(TownKit.CRYSTAL, func() -> void:
				k.quad(Vector3(s * 3.3, 0.06, 10.4), Vector3(s * 8.0, 0.06, 10.4), Vector3(s * 8.0, 0.06, 12.1), Vector3(s * 3.3, 0.06, 12.1), Color("4fc0ea"), Color("6fd8f4"))
				k.quad(Vector3(s * 8.0, 0.06, 10.4), Vector3(s * 21.6, 0.06, 10.4), Vector3(s * 21.6, 0.06, 13.9), Vector3(s * 8.0, 0.06, 13.9), Color("4fc0ea"), Color("7fe0f6"))
				k.quad(Vector3(s * 19.9, 0.06, 10.5), Vector3(s * 21.6, 0.06, 10.5), Vector3(s * 21.2, 0.06, -5.0), Vector3(s * 19.5, 0.06, -5.0), Color("4fc0ea"), Color("6fd8f4")))
			for kerb: Array in [[5.5, 12.28, 4.6, 0.42], [8.0, 13.1, 0.42, 2.06], [14.9, 14.0, 14.2, 0.42], [11.6, 10.3, 16.6, 0.42], [21.8, 4.5, 0.42, 19.4]]:
				k.block(Vector3(s * float(kerb[0]), 0.12, kerb[1]), Vector3(kerb[2], 0.24, kerb[3]), Castle.WALL_LOW.lightened(0.15), TownKit.STONE)
			for i in 6:
				var at := Vector3(s * (4.9 + i * 2.8), 0.09, 11.0 + (0.45 if i == 0 else 1.7) * (i % 3) * 0.6)
				k.of(TownKit.PAINT, func() -> void: k.lathe(at, [[0.42, 0.0], [0.0, 0.03]], Color("6cc46a"), 8))
				if i % 2 == 0:
					k.flower(at + Vector3(0.1, 0.1, 0), 0.26, Color("ffd6ea"), Color("ffe27a"), Basis.IDENTITY, 6)
			for i in 4:
				k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(s * [3.4, 8.0, 15.0, 21.8][i], 0.42, [12.28, 14.0, 14.0, 14.0][i]), Vector3.ONE * 0.42, GOLD, Color(0, 0, 0, 0), 7, 5)),
		{"view": 150.0})
	for s: float in [-1.0, 1.0]:
		t.solid(TownPlan.GUILD_HALL + Vector3(s * 5.6, 0, 11.4).rotated(Vector3.UP, FACING), Vector3(4.8, 0.8, 2.0), FACING)
		t.solid(TownPlan.GUILD_HALL + Vector3(s * 14.9, 0, 12.2).rotated(Vector3.UP, FACING), Vector3(14.2, 0.8, 4.0), FACING)
		t.solid(TownPlan.GUILD_HALL + Vector3(s * 20.8, 0, 2.6).rotated(Vector3.UP, FACING), Vector3(2.6, 0.8, 15.4), FACING)
		t.solid(TownPlan.GUILD_HALL + Vector3(s * 5.9, 0, 9.0).rotated(Vector3.UP, FACING), Vector3(4.4, 8.0, 4.0), FACING)
	t.solid(TownPlan.GUILD_HALL + Vector3(0, 0, 9.0).rotated(Vector3.UP, FACING), Vector3(8.0, 8.0, 2.0), FACING)
	var label := t.sign("ปราสาทกิลด์", TownPlan.GUILD_HALL + Vector3(0, 6.33, 10.3).rotated(Vector3.UP, FACING), FACING, 2.1, Color("fff2c4"))
	label.visibility_range_end = 75.0


# --- The arena --------------------------------------------------------------------------------

## A flat piece of ring on the ground (compass degrees).
static func _patch(k: TownKit, r0: float, r1: float, d0: float, d1: float, y: float, col: Color, steps := 4) -> void:
	for i in steps:
		var a := lerpf(d0, d1, float(i) / steps)
		var b := lerpf(d0, d1, float(i + 1) / steps)
		k.quad(Art.compass(a, r1, y), Art.compass(b, r1, y), Art.compass(b, r0, y), Art.compass(a, r0, y), col)


## The two arcs the barrier runs along, open to the plaza (315) and the castle (135).
const ARCS := [[-21.0, 111.0], [159.0, 291.0]]


static func _ring(t: TownBuild) -> void:
	t.piece("ArenaFloor", TownPlan.RING, 0.0, func(k: TownKit) -> void:
		var sand := Color("f6e2b8")
		k.of(TownKit.PAINT, func() -> void:
			for i in 16:
				var d := i * 22.5
				_patch(k, 7.6, 9.0, d, d + 22.5, 0.045, [Color("ec8088"), Color("fbf0dc")][i % 2], 2)
				_patch(k, 5.0, 7.3, d, d + 22.5, 0.045, sand if i % 2 else sand.lightened(0.18), 2)
				_patch(k, 0.0, 5.0, d, d + 22.5, 0.045, Color("8ea9f4") if i % 2 else Color("9fb8f8"), 1)
			# A star of eight points in the middle, half of each point in shade.
			for i in 8:
				var long := 4.7 if i % 2 == 0 else 3.4
				var tip := Art.compass(i * 45.0, long, 0.062)
				var hub := Vector3(0, 0.062, 0)
				k.tri(hub, Art.compass(i * 45.0 - 22.5, 1.5, 0.062), tip, Color("fff6dc"), Color("fff6dc"), Color("fff6dc"))
				k.tri(hub, tip, Art.compass(i * 45.0 + 22.5, 1.5, 0.062), Color("ffd98a"), Color("ffd98a"), Color("ffd98a")))
		k.of(TownKit.GOLD, func() -> void:
			for r: Array in [[7.3, 7.6], [4.9, 5.1], [9.0, 9.25]]:
				for i in 6:
					_patch(k, r[0], r[1], i * 60.0, i * 60.0 + 60.0, 0.055, GOLD, 6)), {"shadow": false, "view": 90.0})
	t.piece("ArenaBarrier", TownPlan.RING, 0.0, func(k: TownKit) -> void:
		for arc: Array in ARCS:
			for i in 8:
				var a := deg_to_rad(lerpf(arc[0], arc[1], i / 8.0) - 90.0)
				var b := deg_to_rad(lerpf(arc[0], arc[1], (i + 1) / 8.0) - 90.0)
				Art.hoop(k, Vector3(0, 0.46, 0), Basis.IDENTITY, 9.6, a, b, 0.92, 0.28, [Color("ff8a92"), CREAM, Color("86a8ff"), CREAM][i % 4], Castle.LIME, 2)
				Art.hoop(k, Vector3(0, 0.96, 0), Basis.IDENTITY, 9.6, a, b, 0.12, 0.44, GOLD, TownKit.GOLD, 2)
				k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(cos((a + b) * 0.5), 0, sin((a + b) * 0.5)) * 9.44 + Vector3(0, 0.5, 0), Vector3.ONE * 0.36, GOLD, Color(0, 0, 0, 0), 6, 4))
			for i in 9:
				var at := Art.compass(lerpf(arc[0], arc[1], i / 8.0), 9.6)
				if i == 0 or i == 8:
					continue
				k.of(TownKit.PAINT, func() -> void: k.lathe(at, [[0.24, 0.0], [0.2, 0.2], [0.17, 1.15]], Castle.WALL_LOW, 7, Castle.WALL))
				k.of(TownKit.GOLD, func() -> void: k.ball(at + Vector3(0, 1.3, 0), Vector3.ONE * 0.36, GOLD, Color(0, 0, 0, 0), 7, 5))
			# Fires at the end toward the castle; the arch has its own at the other.
			Castle.torch(k, Art.compass(arc[1] if arc == ARCS[0] else arc[0], 9.7), 1.9)
			var last := Art.compass(arc[0] if arc == ARCS[0] else arc[1], 9.6)
			k.of(TownKit.PAINT, func() -> void: k.lathe(last, [[0.3, 0.0], [0.26, 0.2], [0.22, 1.3]], Castle.WALL_LOW, 8, Castle.WALL))
			k.of(TownKit.GOLD, func() -> void: k.ball(last + Vector3(0, 1.5, 0), Vector3.ONE * 0.5, GOLD, Color(0, 0, 0, 0), 8, 5)))
	for arc: Array in ARCS:
		for i in 8:
			var at := Art.compass(lerpf(arc[0], arc[1], (i + 0.5) / 8.0), 9.6)
			t.solid(TownPlan.RING + at, Vector3(2.9, 1.1, 0.5), Art.face_to(at, Vector3.ZERO))
	_stands(t)
	_arch(t)


## The two stands: four tiers of benches each, a striped awning over them, tall banners at
## their ends.
static func _stands(t: TownBuild) -> void:
	for side in 2:
		var mid := 45.0 if side == 0 else 225.0
		var main := RED if side == 0 else ROYAL
		var d0 := mid - 33.0
		var d1 := mid + 33.0
		t.piece("Stand", TownPlan.RING, 0.0, func(k: TownKit) -> void:
			var a0 := deg_to_rad(d0 - 90.0)
			var a1 := deg_to_rad(d1 - 90.0)
			for i in 4:
				var h := 0.55 * (i + 1)
				Art.hoop(k, Vector3(0, h * 0.5, 0), Basis.IDENTITY, 11.5 + i * 1.05, a0, a1, h, 1.06, Castle.WALL_LOW.lightened(0.06 * i), TownKit.STONE, 9)
				Art.hoop(k, Vector3(0, h + 0.07, 0), Basis.IDENTITY, 11.42 + i * 1.05, a0 + 0.02, a1 - 0.02, 0.14, 0.62, main.lightened(0.25) if i % 2 == 0 else CREAM, Castle.LIME, 9)
			Art.hoop(k, Vector3(0, 1.55, 0), Basis.IDENTITY, 15.35, a0, a1, 3.1, 0.4, Castle.WALL, Castle.LIME, 9)
			Art.hoop(k, Vector3(0, 3.18, 0), Basis.IDENTITY, 15.35, a0, a1, 0.18, 0.6, GOLD, TownKit.GOLD, 9)
			# A few who came early: round little folk in bright coats.
			for i in 15:
				var tier := (i * 7) % 4
				var at := Art.compass(d0 + 4.0 + 58.0 * fmod(i * 0.382, 1.0), 11.5 + tier * 1.05, 0.55 * (tier + 1) + 0.12)
				var coat: Color = [Color("ffd24a"), Color("8dd8ff"), Color("ff9ac8"), Color("9be08a"), Color("c8a6ff"), Color("ffb27a")][i % 6]
				k.on(at, Art.face_to(at, Vector3.ZERO), func() -> void: k.of(TownKit.PAINT, func() -> void:
					k.lathe(Vector3.ZERO, [[0.34, 0.0], [0.36, 0.2], [0.18, 0.62]], coat.darkened(0.12), 7, coat)
					k.ball(Vector3(0, 0.88, 0), Vector3.ONE * 0.62, Color("ffe3cc"), Color("f2c4a8"), 7, 5)
					k.ball(Vector3(0, 1.0, -0.06), Vector3(0.70, 0.56, 0.68), [Color("7a4a34"), Color("3f3650"), Color("e8b04a"), Color("b8506a")][i % 4], Color(0, 0, 0, 0), 7, 5)
					for s: float in [-1.0, 1.0]:
						k.ball(Vector3(s * 0.12, 0.84, 0.29), Vector3(0.07, 0.11, 0.05), Color("3a2430"), Color("3a2430"), 4, 3)))
			for d: float in [d0 - 1.5, d1 + 1.5]:
				_tall_banner(k, Art.compass(d, 13.6), Art.face_to(Art.compass(d, 13.6), Vector3.ZERO), main))
		var roof := t.piece("Awning", TownPlan.RING, 0.0, func(k: TownKit) -> void:
			for i in 11:
				var a := lerpf(d0, d1, i / 11.0)
				var b := lerpf(d0, d1, (i + 1) / 11.0)
				var col := main if i % 2 == 0 else CREAM
				var normal := (Art.compass((a + b) * 0.5, -0.35, 1.0)).normalized()
				k.of(TownKit.PAINT, func() -> void:
					for r: Array in [[15.6, 6.3, 13.2, 5.75], [13.2, 5.75, 10.9, 4.7]]:
						Art.face(k, Art.compass(a, r[0], r[1]), Art.compass(b, r[0], r[1]), Art.compass(b, r[2], r[3]), Art.compass(a, r[2], r[3]), normal, col, col.lightened(0.06), [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
					k.tri(Art.compass(a, 10.9, 4.7), Art.compass(b, 10.9, 4.7), Art.compass((a + b) * 0.5, 10.95, 4.05), col, col, col.lightened(0.1)))
			for i in 5:
				var d := lerpf(d0 + 0.5, d1 - 0.5, i / 4.0)
				k.of(TownKit.GOLD, func() -> void:
					k.post(Art.compass(d, 15.5, 3.2), Art.compass(d, 15.5, 6.3), 0.09, 0.08, GOLD, 5)
					k.ball(Art.compass(d, 15.6, 6.45), Vector3.ONE * 0.4, GOLD, Color(0, 0, 0, 0), 6, 4)
					if i % 2 == 0:
						k.post(Art.compass(d, 11.0, 0.5), Art.compass(d, 10.95, 4.75), 0.08, 0.07, GOLD, 5))
				Castle.pennon(k, Art.compass(d, 15.6, 6.4), 1.5, 1.7, _guild_color(i), 0.4), {"view": 120.0})
		# Off while the camera looks down through it.
		roof.add_to_group(ThirdPersonCamera.FADE_GROUP)
		for i in 3:
			var at := Art.compass(lerpf(d0, d1, (i + 0.5) / 3.0), 13.3)
			t.solid(TownPlan.RING + at, Vector3(5.8, 2.4, 4.6), Art.face_to(at, Vector3.ZERO))


## A mast with a long banner, its foot in a stone.
static func _tall_banner(k: TownKit, foot: Vector3, yaw: float, col: Color, h := 7.4) -> void:
	k.on(foot, yaw, func() -> void:
		k.block(Vector3(0, 0.3, 0), Vector3(0.9, 0.6, 0.9), Castle.WALL_LOW, TownKit.STONE, 0.85)
		k.of(TownKit.PAINT, func() -> void: k.post(Vector3(0, 0.5, 0), Vector3(0, h, 0), 0.11, 0.08, Color("fff4e0"), 6))
		k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0, h, 0), [[0.16, 0.0], [0.2, 0.1], [0.05, 0.22], [0.13, 0.4], [0.0, 0.75]], GOLD, 6))
		k.banner(Vector3(0, h - 0.35, 0.16), Basis.IDENTITY, 1.5, 4.9, col)
		k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(0, h - 1.9, 0.24), Vector3(0.7, 0.7, 0.1), GOLD, Color(0, 0, 0, 0), 8, 4)))


## The arch of trophies between the league's keeper and the winners' podium.
static func _arch(t: TownBuild) -> void:
	var at := spot(RING_U - 10.4, 0.0)
	t.piece("TrophyArch", at, FACING, func(k: TownKit) -> void:
		for s: float in [-1.0, 1.0]:
			var foot := Vector3(s * 4.0, 0, 0)
			k.block(foot + Vector3(0, 0.35, 0), Vector3(1.9, 0.7, 1.9), Castle.WALL_LOW, TownKit.STONE)
			k.block(foot + Vector3(0, 2.5, 0), Vector3(1.35, 3.7, 1.35), Castle.WALL, Castle.LIME, 0.94)
			for i in 6:
				for x: float in [-0.62, 0.62]:
					k.of(TownKit.PAINT, func() -> void: k.box(foot + Vector3(x, 1.15 + i * 0.56, 0.0), Vector3(0.34 if i % 2 else 0.22, 0.44, 1.44), Castle.WALL_LOW.lightened(0.1 * (i % 2)), Basis.IDENTITY, 0.05))
			k.of(TownKit.GOLD, func() -> void:
				k.box(foot + Vector3(0, 0.8, 0), Vector3(1.5, 0.16, 1.5), GOLD)
				k.box(foot + Vector3(0, 4.35, 0), Vector3(1.6, 0.2, 1.6), GOLD))
			Castle.shield(k, foot + Vector3(0, 2.75, 1.0), Basis.IDENTITY, 1.15, 1.35, RED if s < 0.0 else ROYAL, CREAM)
			for lean: float in [-1.0, 1.0]:
				Castle.sword(k, foot + Vector3(lean * 0.72, 1.3, 0.82), 3.0, Basis(Vector3(0, 0, 1), lean * 0.52), RED if s < 0.0 else ROYAL)
			k.of(TownKit.PAINT, func() -> void: k.box(foot + Vector3(0, 5.0, 0), Vector3(1.3, 1.1, 1.3), Color("8fa6f0"), Basis.IDENTITY, 0.05))
			Castle.cup(k, foot + Vector3(0, 5.55, 0), 1.7, RED if s < 0.0 else ROYAL)
			Castle.torch(k, foot + Vector3(s * 2.4, 0, -0.5), 1.9), {"view": 120.0})
	var beam := t.piece("TrophyBeam", at, FACING, func(k: TownKit) -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.box(Vector3(0, 5.05, 0), Vector3(6.9, 1.15, 0.6), Color("d8506a"), Basis.IDENTITY, 0.1))
		k.of(TownKit.GOLD, func() -> void:
			for y in [4.46, 5.64]:
				k.box(Vector3(0, y, 0), Vector3(7.0, 0.16, 0.76), GOLD)
			for i in 9:
				k.lathe(Vector3((i - 4) * 0.72, 5.7, 0), [[0.14, 0.0], [0.1, 0.14], [0.0, 0.55 if i % 2 else 0.85]], GOLD, 5))
		# Cloth in swags under it.
		k.of(TownKit.PAINT, func() -> void:
			for i in 4:
				var x := (i - 1.5) * 1.6
				var col := RED if i % 2 else ROYAL
				for j in 6:
					var a := j / 6.0 * 2.0 - 1.0
					var b := (j + 1) / 6.0 * 2.0 - 1.0
					k.quad(Vector3(x + a * 0.8, 4.42, 0.3), Vector3(x + b * 0.8, 4.42, 0.3), Vector3(x + b * 0.8, 4.36 - 0.5 * (1.0 - b * b), 0.34), Vector3(x + a * 0.8, 4.36 - 0.5 * (1.0 - a * a), 0.34), col.lightened(0.1), col.lightened(0.25))), {"view": 120.0, "open": true})
	beam.visibility_range_begin = 7.0
	var label := t.sign("โคลีเซียม", at + Vector3(0, 5.03, 0.34).rotated(Vector3.UP, FACING), FACING, 1.9, Color("fff2c4"))
	label.visibility_range_begin = 7.0
	for s: float in [-1.0, 1.0]:
		t.solid(at + Vector3(s * 4.0, 0, 0).rotated(Vector3.UP, FACING), Vector3(1.7, 4.0, 1.7), FACING)


## The winners' podium across the arch from the ranked league's keeper: three steps of the
## castle's stone for the first, the second and the third, a cup on the highest.
static func _podium(t: TownBuild) -> void:
	var at := spot(PODIUM.x, PODIUM.y)
	t.piece("WinnersPodium", at, FACING, func(k: TownKit) -> void:
		k.block(Vector3(0, 0.1, 0.15), Vector3(5.2, 0.2, 2.5), Castle.WALL_LOW, TownKit.STONE)
		# x, height, cloth: the second's step, the first's, the third's.
		for step: Array in [[-1.55, 0.95, ROYAL], [0.0, 1.45, RED], [1.55, 0.7, Color("f0a040")]]:
			var x: float = step[0]
			var h: float = step[1]
			k.block(Vector3(x, 0.2 + h * 0.5, 0), Vector3(1.5, h, 1.6), Castle.WALL, Castle.LIME, 0.96)
			k.of(TownKit.GOLD, func() -> void: k.box(Vector3(x, 0.2 + h, 0), Vector3(1.6, 0.12, 1.7), GOLD))
			# A runner of the step's colour over its top and down its front.
			k.of(TownKit.PAINT, func() -> void:
				k.box(Vector3(x, 0.28 + h, 0), Vector3(0.9, 0.05, 1.66), step[2])
				k.box(Vector3(x, 0.24 + h * 0.56, 0.84), Vector3(0.9, h * 0.84, 0.05), step[2]))
			k.of(TownKit.GOLD, func() -> void: k.ball(Vector3(x, 0.2 + h * 0.6, 0.88), Vector3(0.36, 0.36, 0.08), GOLD, Color(0, 0, 0, 0), 8, 4))
		Castle.cup(k, Vector3(0, 1.77, 0), 1.5, ROYAL)
		for s: float in [-1.0, 1.0]:
			Castle.pennon(k, Vector3(s * 2.45, 0.2, -0.75), 3.3, 1.3, _guild_color(0 if s < 0.0 else 2), 0.3), {"view": 90.0})
	t.solid(at, Vector3(5.0, 1.6, 2.2), FACING)


# --- The way and the camp ---------------------------------------------------------------------

## Beside the way from the ring to the castle: the champion and the golden cup, lamps, and
## little flags over it.
static func _way(t: TownBuild) -> void:
	t.piece("Champion", spot(96.0, 8.0), FACING - 0.35, func(k: TownKit) -> void: Castle.champion(k), {"view": 120.0})
	t.solid_round(spot(96.0, 8.0), 1.9)
	t.piece("GoldenCup", spot(96.0, -8.0), FACING + 0.35, func(k: TownKit) -> void:
		k.block(Vector3(0, 0.25, 0), Vector3(3.6, 0.5, 3.6), Castle.WALL_LOW, TownKit.STONE)
		k.block(Vector3(0, 1.35, 0), Vector3(2.4, 1.8, 2.4), Castle.WALL, Castle.LIME, 0.9)
		k.of(TownKit.GOLD, func() -> void:
			k.box(Vector3(0, 0.6, 0), Vector3(2.6, 0.18, 2.6), GOLD)
			k.box(Vector3(0, 2.3, 0), Vector3(2.35, 0.18, 2.35), GOLD))
		Castle.shield(k, Vector3(0, 1.45, 1.2), Basis.IDENTITY, 1.0, 1.15, ROYAL, RED)
		Castle.cup(k, Vector3(0, 2.38, 0), 4.3, Color("ff5f86")), {"view": 120.0})
	t.solid_round(spot(96.0, -8.0), 1.9)
	var lamps: Array[Transform3D] = []
	for u: float in [55.0, 61.5, 91.5, 98.0, 105.6]:
		for v: float in [-4.4, 4.4]:
			var p := spot(u, v)
			lamps.append(TownBuild.put(p.x, p.z, 1.0, u + v))
			t.solid_round(p, 0.3, 3.0)
	t.scatter("CastleLamps", func(k: TownKit) -> void: k.lamp(Vector3.ZERO, 3.4, TownKit.WARM_LIGHT, Color("7a72b8")), lamps, {"view": 80.0})
	t.piece("Bunting", Vector3.ZERO, 0.0, func(k: TownKit) -> void:
		var cols := [_guild_color(0), _guild_color(1), CREAM, _guild_color(2), _guild_color(3)]
		k.bunting(spot(91.5, -4.4) + Vector3(0, 6.2, 0), spot(98.0, 4.4) + Vector3(0, 6.2, 0), cols, 0.9)
		k.bunting(spot(91.5, 4.4) + Vector3(0, 6.2, 0), spot(98.0, -4.4) + Vector3(0, 6.2, 0), cols, 0.9)
		k.of(TownKit.PAINT, func() -> void:
			for u: float in [91.5, 98.0]:
				for v: float in [-4.4, 4.4]:
					k.post(spot(u, v) + Vector3(0, 3.0, 0), spot(u, v) + Vector3(0, 6.3, 0), 0.05, 0.04, Color("7a72b8"), 4)), {"view": 70.0, "open": true, "shadow": false})


## The guilds' camps either side of the way, a practice yard and a stable at the ends.
static func _camp(t: TownBuild) -> void:
	# u, v, size, guild, turn to the way.
	var tents := [[94.6, 14.4, 2.35, 0], [108.6, 12.4, 2.5, 1], [109.2, 19.0, 2.1, 0], [94.6, -14.4, 2.35, 2], [108.6, -12.4, 2.5, 3], [109.2, -19.0, 2.1, 2]]
	for half in 2:
		t.piece("Tents", spot(102.0, 14.0 if half == 0 else -14.0), 0.0, func(k: TownKit) -> void:
			var here := spot(102.0, 14.0 if half == 0 else -14.0)
			for i in 3:
				var tent: Array = tents[half * 3 + i]
				var col := _guild_color(tent[3]).lightened(0.12)
				var at := spot(tent[0], tent[1]) - here
				k.on(at, FACING - signf(tent[1]) * 0.55, func() -> void:
					Castle.tent(k, tent[2], 4.6 if i < 2 else 3.9, [col, CREAM]))
			var s := 1.0 if half == 0 else -1.0
			k.on(spot(98.0, 12.0 * s) - here, FACING - s * 1.2, func() -> void: Castle.rack(k, 2.6))
			k.on(spot(108.0, 15.8 * s) - here, 0.4, func() -> void:
				k.barrel(Vector3(0, 0, 0))
				k.barrel(Vector3(0.8, 0, 0.3), 0.36, 0.8)
				k.crate(Vector3(-0.8, 0, 0.5), 0.8, 0.4))
			# A camp fire with a pot over it.
			k.on(spot(97.6, 17.6 * s) - here, 0.0, func() -> void:
				k.of(TownKit.PAINT, func() -> void:
					for i in 7:
						k.ball(Vector3(cos(i * 0.9), 0.08, sin(i * 0.9)) * Vector3(0.7, 1, 0.7), Vector3(0.36, 0.3, 0.36), Castle.WALL_LOW, Color(0, 0, 0, 0), 5, 4)
					for i in 3:
						var out := Vector3(cos(i * 2.1), 0, sin(i * 2.1))
						k.post(out * 0.85, Vector3(0, 1.75, 0) - out * 0.1, 0.05, 0.04, TownKit.TIMBER, 4)
					k.ball(Vector3(0, 1.0, 0), Vector3(0.72, 0.6, 0.72), Castle.IRON, Color(0, 0, 0, 0), 8, 5))
				k.of(TownKit.MAGIC, func() -> void:
					for i in 3:
						k.lathe(Vector3(cos(i * 2.0) * 0.14, 0.08, sin(i * 2.0) * 0.14), [[0.2, 0.0], [0.22, 0.15], [0.0, 0.66]], Color("ff7a22"), 5, Color("ffe98a"), true))
				k.light(Vector3(0, 0.5, 0), Color("ffa84a"), 1.1)), {"view": 90.0})
	for tent: Array in tents:
		t.solid_round(spot(tent[0], tent[1]), float(tent[2]) + 0.1, 3.0)
	t.piece("Stable", spot(107.5, 27.0), FACING - 0.2, func(k: TownKit) -> void: Castle.stable(k, TownKit.ROOFS["amber"]), {"view": 90.0})
	t.solid(spot(107.5, 27.0), Vector3(7.0, 4.0, 4.6), FACING - 0.2)
	var yard := spot(107.0, -27.0)
	t.piece("PracticeYard", yard, FACING + 0.2, func(k: TownKit) -> void:
		k.rail(Vector3(-4.0, 0, -2.6), Vector3(4.0, 0, -2.6), 1.0, Color("e8c49a"))
		for s: float in [-1.0, 1.0]:
			k.rail(Vector3(s * 4.0, 0, -2.6), Vector3(s * 4.0, 0, 1.6), 1.0, Color("e8c49a"))
		for i in 3:
			# Straw rounds on easels for the archers.
			var x := (i - 1) * 2.4
			k.of(TownKit.PAINT, func() -> void:
				for s: float in [-1.0, 1.0]:
					k.post(Vector3(x + s * 0.7, 0, -1.3), Vector3(x, 2.1, -1.75), 0.06, 0.05, TownKit.TIMBER, 4)
				for j in 4:
					k.lathe(Vector3(x, 1.3, -1.5 + 0.02 * j), [[0.92 - 0.23 * j, 0.0], [0.0, 0.03]], [Color("f2cf7c"), CREAM, ROYAL, RED][j], 12, Color(0, 0, 0, 0), true, Basis(Vector3(1, 0, 0), PI * 0.5 - 0.15)))
		k.on(Vector3(-3.0, 0, 0.6), 0.9, func() -> void: Castle.rack(k, 2.0)), {"view": 90.0})
	t.solid(yard + Vector3(0, 0, -1.4).rotated(Vector3.UP, FACING + 0.2), Vector3(8.2, 2.0, 2.6), FACING + 0.2)
	var posts: Array[Transform3D] = []
	for p: Array in [[106.4, 8.4], [106.4, -8.4], [104.8, -23.0], [105.6, -30.5], [105.4, 22.4], [92.6, 18.8], [92.6, -18.8]]:
		var at := spot(p[0], p[1])
		posts.append(TownBuild.put(at.x, at.z, 1.0, FACING + 0.3 * signf(p[1])))
		t.solid_round(at, 0.55, 2.2)
	t.scatter("Dummies", func(k: TownKit) -> void: Castle.dummy(k), posts, {"view": 70.0, "shadow": true})
	# Flowers at the edges: beds beside the way, bushes behind the stands and tents.
	var beds: Array[Transform3D] = []
	for p: Array in [[91.0, 6.9], [91.0, -6.9], [57.0, 7.4], [57.0, -7.4], [63.6, 10.6], [63.6, -10.6]]:
		var at := spot(p[0], p[1])
		beds.append(TownBuild.put(at.x, at.z, 1.0, p[1]))
		t.keep(at.x, at.z, 1.8)
	t.scatter("RoseBeds", func(k: TownKit) -> void: k.flower_bed(Vector3.ZERO, 1.05, [Color("ff6a80"), Color("fff4f0"), Color("6f9cff"), Color("ffd45c")], 3), beds, {"view": 60.0})
	var bushes: Array[Transform3D] = []
	for i in 26:
		var side := 1.0 if i % 2 else -1.0
		var p := TownPlan.RING + Art.compass((45.0 if side > 0.0 else 225.0) + (i - 13.0) * 2.6, 16.8 + 0.7 * sin(i * 2.1))
		if i > 17:
			p = spot(112.0 + (i % 3), side * (23.5 + (i - 17) * 0.9))
		bushes.append(TownBuild.put(p.x, p.z, 0.85 + 0.3 * sin(i * 1.9), i * 1.3))
	t.scatter("CastleBushes", func(k: TownKit) -> void:
		k.foliage(Vector3(0, 0.55, 0), Vector3(1.9, 1.35, 1.8), Color("9be07a"), Color("4fa866"), 2.4, 0.0, 9, 5)
		k.foliage(Vector3(0.75, 0.4, 0.45), Vector3(1.2, 0.95, 1.1), Color("aee888"), Color("4fa866"), 2.4, 1.0, 8, 4)
		k.of(TownKit.PAINT, func() -> void:
			for i in 7:
				var a := i * 0.95
				k.ball(Vector3(cos(a) * 0.8, 0.75 + 0.35 * sin(a * 2.3), sin(a) * 0.75), Vector3.ONE * 0.26, Color("ff9ab4") if i % 2 else Color("fff2f2"), Color(0, 0, 0, 0), 5, 4)), bushes, {"view": 70.0})
