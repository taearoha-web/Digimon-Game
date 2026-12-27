extends RefCounted
## The four great gates of ลานประตูมิติ, each a world of its own, and the openings their
## light fills. They stand at the origin, their fronts to +z; the keeper is 5 m before them.

const Art := preload("res://world/town/quarters/realm_art.gd")

## role -> the light's colour.
const LIGHT := {"tower": Color("6f62ff"), "raid": Color("ff6a24"), "dungeon": Color("1fe08a"), "maze": Color("ff4fc4")}
const STYLE := {"tower": 0.0, "raid": 1.0, "dungeon": 2.0, "maze": 3.0}
## Where the light hangs: its middle and how far before the gate's own middle.
const HEART := {"tower": Vector3(0, 3.1, 0.55), "raid": Vector3(0, 2.75, 0.2), "dungeon": Vector3(0, 3.05, 0.1), "maze": Vector3(0, 3.15, 0.2)}


## The opening of a gate, from its right foot over the top to its left foot.
static func opening(role: String) -> Array[Vector2]:
	match role:
		"tower":
			return Art.lifted(TownKit.arch_line(4.1, 5.0, 18, 0.42), 0.5)
		"raid":
			return Art.oval(Vector2(0, 2.7), Vector2(2.45, 2.25), 0.55, 18)
		"dungeon":
			return Art.oval(Vector2(0, 3.0), Vector2(2.35, 2.35), 0.75, 22)
	return Art.oval(Vector2(0, 2.9), Vector2(2.35, 2.3), 0.9, 22, 0.75)


static func light(k: TownKit, role: String) -> void:
	var heart: Vector3 = HEART[role]
	Art.swirl(k, Art.finer(opening(role), 0.5), Vector2(heart.x, heart.y), heart.z, LIGHT[role], STYLE[role])


static func draw(k: TownKit, role: String) -> void:
	match role:
		"tower":
			_tower(k)
		"raid":
			_raid(k)
		"dungeon":
			_dungeon(k)
		"maze":
			_maze(k)
	# Small and well before the light: a wide glow would cut into it seen from the side.
	k.light(HEART[role] + Vector3(0, 0, 1.4), LIGHT[role], 2.1)


# --- หอคอยห้วงวิบัติ ----------------------------------------------------------------------------

## The foot of a tower without end: dark blue stone, its upper rings hang apart in the air
## on a shaft of light, a stair of loose steps winds up round it.
static func _tower(k: TownKit) -> void:
	var stone := Color("7c8ad6")
	var pale := Color("c3ccf8")
	var gold := TownKit.TRIM_GOLD
	var glow: Color = LIGHT["tower"]
	k.tower(Vector3(0, 0, -2.2), [[5.0, 0.0], [5.0, 0.25]], pale.darkened(0.25), TownKit.STONE, 20)
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3(0, 0, -2.2), [[5.05, 0.25], [4.6, 0.27], [4.6, 0.5], [0.0, 0.5]], pale.darkened(0.12), 20, pale, true))
	# The shaft, widening to its broken crown.
	k.tower(Vector3(0, 0, -3.3), [[3.25, 0.4], [2.95, 1.4], [2.75, 4.6], [2.85, 5.7], [3.3, 6.4], [3.35, 6.9]], stone.darkened(0.08), TownKit.STONE, 16)
	for y in [1.35, 5.75]:
		k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0, y, -3.3), [[2.98, -0.1], [3.08, 0.0], [2.98, 0.1]], gold, 16))
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3(0, 6.9, -3.3), [[3.35, 0.0], [2.6, 0.02], [2.5, -0.5]], pale, 16)
		for i in 9:
			if i == 3 or i == 6:
				continue
			var a := TAU * i / 9.0 + 0.2
			k.box(Vector3(cos(a) * 3.0, 7.25 + 0.12 * sin(i * 2.0), -3.3 + sin(a) * 3.0), Vector3(0.62, 0.75 + 0.24 * sin(i * 2.0), 1.05), stone, Basis(Vector3.UP, -a), 0.1, 0.9))
	# The rings above, each smaller, and the light that carries them.
	k.of(TownKit.MAGIC, func() -> void:
		k.lathe(Vector3(0, 6.4, -3.3), [[1.5, 0.0], [1.05, 1.0], [0.8, 2.4], [0.36, 4.4]], glow.lightened(0.05), 9, glow.lightened(0.45)))
	var y0 := 7.75
	for i in 3:
		var r := 2.35 - 0.5 * i
		var h := 1.15 - 0.14 * i
		var off := Vector3(0.22 * cos(i * 2.4), y0, -3.3 + 0.16 * sin(i * 2.4))
		k.tower(off, [[r * 0.90, 0.0], [r, 0.22], [r * 0.96, h - 0.2], [r * 1.05, h]], stone.lightened(0.05 * i), TownKit.STONE, 12)
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(off, [[0.0, -0.3], [r * 0.6, -0.16], [r * 0.90, 0.0]], stone.darkened(0.35), 10)
			k.lathe(off + Vector3(0, h, 0), [[r * 1.05, 0.0], [0.0, 0.05]], pale, 12))
		k.of(TownKit.GOLD, func() -> void: k.lathe(off + Vector3(0, h - 0.05, 0), [[r * 1.02, -0.09], [r * 1.1, 0.0], [r * 1.02, 0.09]], gold, 12))
		for j in 3:
			var a := TAU * (j + 0.5 * i) / 3.0 + 0.5
			k.of(TownKit.WINDOW, func() -> void: k.panel(off + Vector3(sin(a) * r * 1.0, 0.3, cos(a) * r * 1.0), Basis(Vector3.UP, a), 0.34, 0.6, Color("cfd2ff"), glow))
		y0 += h + 0.62
	k.shard(Vector3(0, y0 + 0.85, -3.3), 0.42, 2.0, Color("8f9cff"))
	# The porch: a pointed frame with a gold line, runes on it, a star at its point.
	var inner := opening("tower")
	var outer := Art.lifted(TownKit.arch_line(6.0, 6.05, 18, 0.48), 0.45)
	Art.frame(k, inner, outer, 1.25, -1.6, stone, TownKit.STONE)
	Art.piping(k, inner, 1.27, 0.11, gold)
	Art.piping(k, outer, 1.25, 0.14, pale, TownKit.PAINT)
	for i in 3:
		for s: float in [-1.0, 1.0]:
			Art.rune(k, Vector3(s * 2.53, 1.35 + i * 1.15, 1.29), Basis.IDENTITY, 0.62, i + (3 if s > 0.0 else 0), Color("b9c4ff"))
	k.shard(Vector3(0, 6.75, 1.45), 0.34, 1.15, Color("9fb0ff"))
	k.of(TownKit.GOLD, func() -> void:
		for i in 8:
			var a := TAU * i / 8.0
			var long := 0.95 if i % 2 == 0 else 0.6
			k.tri(Vector3(0, 6.75, 1.36) + Vector3(cos(a + 0.35), sin(a + 0.35), 0) * 0.3, Vector3(0, 6.75, 1.36) + Vector3(cos(a), sin(a), 0) * long, Vector3(0, 6.75, 1.36) + Vector3(cos(a - 0.35), sin(a - 0.35), 0) * 0.3, gold, gold.lightened(0.2), gold))
	# A slender turret either side.
	for s: float in [-1.0, 1.0]:
		var foot := Vector3(s * 3.55, 0, 0.7)
		k.tower(foot, [[0.95, 0.0], [0.8, 0.7], [0.66, 1.0], [0.62, 4.3], [0.86, 4.8], [0.86, 5.35]], stone.lightened(0.06), TownKit.STONE, 12)
		k.hat(foot + Vector3(0, 5.35, 0), 1.12, 2.7, [Color("5a5fd8"), Color("b0a8ff")], s * 0.25, 0.0, 12)
		for j in 3:
			k.of(TownKit.WINDOW, func() -> void: k.panel(foot + Vector3(0, 1.5 + j * 1.05, 0) + Vector3(0, 0, 0.66), Basis.IDENTITY, 0.22, 0.6, Color("dfe0ff"), glow.lightened(0.2)))
	# The stair in the air.
	for i in 24:
		var t := float(i) / 23.0
		var a := lerpf(-0.55, 5.4, t)
		var r := lerpf(4.75, 3.2, t)
		var at := Vector3(cos(a) * r, 0.75 + t * 9.6, -3.3 - sin(a) * r)
		k.of(TownKit.PAINT, func() -> void: k.box(at, Vector3(1.35, 0.24, 0.62), stone.lightened(0.16), Basis(Vector3.UP, a), 0.35))
		if i % 4 == 1:
			k.of(TownKit.MAGIC, func() -> void: k.lathe(at - Vector3(0, 0.12, 0), [[0.0, -0.32], [0.16, 0.0]], glow.lightened(0.3), 5))


# --- เขี้ยวมังกร ---------------------------------------------------------------------------------

## One slice of the dragon's head: half widths at its foot, middle and top, their heights.
static func _slice(z: float, wb: float, wm: float, wt: float, yb: float, ym: float, yt: float) -> Array:
	return [Vector3(-wb, yb, z), Vector3(-wm, ym, z), Vector3(-wt, yt, z), Vector3(0, yt + 0.22, z + 0.05), Vector3(wt, yt, z), Vector3(wm, ym, z), Vector3(wb, yb, z)]


## The maw of an iron dragon: its head over the opening, its jaw the threshold, two towers
## of a fortress behind its horns.
static func _raid(k: TownKit) -> void:
	var iron := Color("8a7284")
	var skin := Color("c84450")
	var skin_top := Color("f47c58")
	var bone := Color("fff0d4")
	var ember := Color("ffb23a")
	# The threshold: slabs of iron stone.
	k.block(Vector3(0, 0.22, -0.2), Vector3(8.6, 0.44, 4.6), iron.lightened(0.05), TownKit.STONE)
	k.block(Vector3(0, 0.5, -0.4), Vector3(5.4, 0.2, 3.0), iron.lightened(0.18), TownKit.STONE)
	# The opening's iron frame.
	var inner := opening("raid")
	var outer := Art.oval(Vector2(0, 2.7), Vector2(3.55, 3.2), 0.4, 18)
	Art.frame(k, inner, outer, 0.75, -1.3, iron, TownKit.STONE)
	Art.piping(k, inner, 0.76, 0.13, Color("ff9a3a"), TownKit.MAGIC)
	# The head: hide over slices from the nape to the nose.
	var head := [
		_slice(-3.0, 1.5, 2.0, 1.0, 4.4, 5.3, 6.4), _slice(-1.8, 2.9, 3.5, 1.7, 4.2, 5.6, 7.5), _slice(-0.4, 3.0, 3.6, 1.9, 4.5, 5.8, 7.6),
		_slice(0.7, 2.7, 2.9, 1.5, 4.7, 5.7, 6.9), _slice(1.5, 2.0, 2.1, 1.05, 4.75, 5.5, 6.2), _slice(2.4, 1.55, 1.65, 0.95, 4.65, 5.3, 5.95), _slice(3.1, 1.25, 1.4, 0.8, 4.65, 5.25, 5.8), _slice(3.4, 0.7, 0.85, 0.45, 4.8, 5.2, 5.55),
	]
	Art.hide(k, head, skin.darkened(0.12), skin_top, TownKit.SHINGLE, 2.0, 1.6)
	k.of(TownKit.PAINT, func() -> void:
		var end: Array = head[7]
		k.quad(end[1], end[2], end[4], end[5], skin_top, skin)
		k.quad(end[0], end[1], end[5], end[6], skin, skin.darkened(0.2)))
	# Brows, eyes, nostrils.
	for s: float in [-1.0, 1.0]:
		Art.hide(k, [
			[Vector3(s * 2.95, 6.1, 0.55), Vector3(s * 2.95, 6.7, 0.5), Vector3(s * 2.8, 6.5, 0.0)],
			[Vector3(s * 2.0, 5.95, 1.45), Vector3(s * 1.95, 6.75, 1.35), Vector3(s * 1.7, 6.7, 0.6)],
			[Vector3(s * 0.75, 5.95, 2.2), Vector3(s * 0.7, 6.4, 2.1), Vector3(s * 0.6, 6.35, 1.5)]], skin.darkened(0.3), skin_top.lightened(0.05))
		k.of(TownKit.MAGIC, func() -> void:
			k.quad(Vector3(s * 2.75, 6.12, 0.86), Vector3(s * 1.75, 6.08, 1.55), Vector3(s * 1.45, 5.72, 1.72), Vector3(s * 2.3, 5.52, 1.25), Color("ffe27a"), ember)
			k.ball(Vector3(s * 0.55, 5.55, 3.22), Vector3(0.34, 0.2, 0.3), ember, Color("ff6a24"), 6, 4))
		k.of(TownKit.PAINT, func() -> void: k.quad(Vector3(s * 2.12, 6.02, 1.36), Vector3(s * 1.98, 6.02, 1.45), Vector3(s * 1.98, 5.62, 1.52), Vector3(s * 2.12, 5.62, 1.43), Color("3a1420")))
		# Horns: two great ones, two by the cheek, a crest of thorns down the brow.
		Art.horn(k, [Vector3(s * 1.7, 7.0, -0.9), Vector3(s * 2.9, 8.3, -1.6), Vector3(s * 4.3, 8.8, -1.8), Vector3(s * 5.2, 8.5, -1.2), Vector3(s * 5.5, 7.8, -0.5)], 0.62, Color("8d7466"), bone, 8)
		Art.horn(k, [Vector3(s * 3.1, 5.9, -0.7), Vector3(s * 4.1, 6.3, -1.0), Vector3(s * 4.9, 6.1, -0.7), Vector3(s * 5.2, 5.6, -0.2)], 0.4, Color("8d7466"), bone, 7)
		Art.horn(k, [Vector3(s * 3.0, 4.9, -0.2), Vector3(s * 3.8, 5.0, -0.2), Vector3(s * 4.3, 4.7, 0.1)], 0.28, Color("8d7466"), bone, 6)
		Art.horn(k, [Vector3(s * 0.45, 5.75, 2.9), Vector3(s * 0.55, 6.25, 2.8), Vector3(s * 0.7, 6.5, 2.5)], 0.17, Color("8d7466"), bone, 5)
		# The jaw: muscle down the side, then forward along the ground.
		Art.hide(k, [
			[Vector3(s * 2.6, 4.9, 0.9), Vector3(s * 3.5, 5.0, 0.4), Vector3(s * 3.6, 5.0, -0.9), Vector3(s * 2.8, 4.9, -1.2)],
			[Vector3(s * 2.75, 3.0, 1.2), Vector3(s * 3.75, 3.0, 0.7), Vector3(s * 3.85, 3.0, -1.0), Vector3(s * 2.9, 3.0, -1.2)],
			[Vector3(s * 2.35, 1.1, 1.9), Vector3(s * 3.5, 1.3, 1.4), Vector3(s * 3.6, 1.3, -1.0), Vector3(s * 2.7, 1.1, -1.2)],
			[Vector3(s * 2.2, 0.1, 2.1), Vector3(s * 3.4, 0.1, 1.7), Vector3(s * 3.5, 0.1, -1.0), Vector3(s * 2.6, 0.1, -1.2)]], skin.darkened(0.25), skin.lightened(0.08), TownKit.SHINGLE, 2.0, 1.6)
		Art.hide(k, [
			[Vector3(s * 2.1, 0.1, 1.2), Vector3(s * 2.2, 1.05, 1.2), Vector3(s * 3.3, 1.2, 1.2), Vector3(s * 3.4, 0.1, 1.2)],
			[Vector3(s * 1.7, 0.1, 2.3), Vector3(s * 1.8, 0.75, 2.2), Vector3(s * 2.7, 0.85, 2.2), Vector3(s * 2.8, 0.1, 2.4)],
			[Vector3(s * 1.2, 0.05, 2.95), Vector3(s * 1.25, 0.4, 2.8), Vector3(s * 1.8, 0.4, 2.9), Vector3(s * 1.9, 0.05, 3.1)]], skin.darkened(0.3), skin.lightened(0.05), TownKit.SHINGLE, 2.0, 1.6)
		# Teeth.
		for i in 3:
			var t := float(i) / 2.0
			Art.tooth(k, Vector3(s * lerpf(2.35, 1.6, t), lerpf(0.95, 0.45, t), lerpf(1.6, 2.7, t)), Vector3(s * lerpf(2.1, 1.45, t), lerpf(2.2, 1.15, t), lerpf(1.75, 2.8, t)), 0.24 - 0.05 * i, bone)
		Art.tooth(k, Vector3(s * 1.15, 4.75, 2.7), Vector3(s * 1.1, 3.15, 2.75), 0.27, bone)
		for i in 4:
			var t := float(i) / 3.0
			Art.tooth(k, Vector3(s * lerpf(2.6, 1.45, t), 4.8, lerpf(0.8, 2.2, t)), Vector3(s * lerpf(2.4, 1.4, t), 3.95 - 0.1 * (i % 2), lerpf(0.9, 2.3, t)), 0.17, bone)
		Art.tooth(k, Vector3(s * 0.38, 4.8, 3.2), Vector3(s * 0.36, 4.2, 3.25), 0.13, bone)
		# The fortress behind: a tower of iron with a crown of spikes, a red banner on it.
		var foot := Vector3(s * 4.55, 0, -1.3)
		k.tower(foot, [[1.05, 0.0], [0.9, 0.6], [0.8, 4.6], [1.1, 5.1], [1.1, 5.7]], iron, TownKit.STONE, 8)
		k.of(TownKit.PAINT, func() -> void: k.lathe(foot + Vector3(0, 5.7, 0), [[1.1, 0.0], [0.85, 0.0], [0.7, 0.2], [0.5, 1.5], [0.0, 2.4]], Color("4d3a4a"), 8, Color("8a5560"), true))
		for i in 6:
			var a := TAU * (i + 0.5) / 6.0
			Art.tooth(k, foot + Vector3(cos(a) * 1.0, 5.6, sin(a) * 1.0), foot + Vector3(cos(a) * 1.4, 6.6, sin(a) * 1.4), 0.14, Color("c9a27a"))
		k.banner(foot + Vector3(0, 4.5, 0.98), Basis.IDENTITY, 0.95, 2.6, Color("d8313f"))
		# A bowl of fire.
		var bowl := Vector3(s * 4.15, 0, 1.75)
		k.of(TownKit.PAINT, func() -> void: k.lathe(bowl, [[0.42, 0.0], [0.22, 0.2], [0.16, 0.85], [0.5, 1.15], [0.62, 1.45], [0.5, 1.42], [0.0, 1.3]], Color("5a4654"), 8, Color("a07a6a")))
		k.of(TownKit.MAGIC, func() -> void:
			for i in 4:
				var a := i * 1.6
				k.lathe(bowl + Vector3(cos(a) * 0.17 * (1 if i else 0), 1.35, sin(a) * 0.17 * (1 if i else 0)), [[0.2, 0.0], [0.24, 0.22], [0.0, 0.95 - 0.12 * i]], Color("ff6a1c"), 5, Color("ffe27a"), true, Basis(Vector3(sin(a), 0, cos(a)), 0.16)))
		k.light(bowl + Vector3(0, 1.8, 0), Color("ff9a3a"), 1.5)
	for i in 4:
		Art.tooth(k, Vector3(0, 7.55 - i * 0.42 - 0.12 * i * i, -1.2 + i * 1.05), Vector3(0, 8.55 - i * 0.62 - 0.14 * i * i, -1.7 + i * 1.05), 0.26 - 0.03 * i, Color("ffcf8a"))


# --- ดันเจี้ยน -----------------------------------------------------------------------------------

## A ring of old stones with green runes; the tree that grew on it holds it in its roots.
static func _dungeon(k: TownKit) -> void:
	var stone := Color("c4d0bc")
	var moss := Color("8fd05e")
	var moss_low := Color("3f8a4c")
	var rune := Color("6dffb0")
	var bark := Color("9a7556")
	var c := Vector2(0, 3.0)
	k.block(Vector3(0, 0.2, -0.1), Vector3(7.6, 0.4, 4.0), stone.darkened(0.05), TownKit.STONE)
	k.block(Vector3(0.1, 0.55, -0.2), Vector3(5.6, 0.32, 2.7), stone.lightened(0.05), TownKit.STONE)
	# The ring, stone by stone.
	var n := 15
	for i in n:
		var a := lerpf(-0.72, PI + 0.72, (i + 0.5) / n)
		var wild := sin(i * 5.3)
		var long := 0.98 + 0.12 * sin(i * 3.1)
		var deep := 1.55 + 0.35 * wild
		k.on(Vector3(cos(a) * 2.92, c.y + sin(a) * 2.92, -0.35 + 0.12 * wild), Basis(Vector3(0, 0, 1), a - PI * 0.5), func() -> void:
			k.block(Vector3.ZERO, Vector3(long, 1.12 + 0.14 * wild, deep), stone.lightened(0.05 * wild), TownKit.PAINT, 0.96, 0.24)
			if i % 2 == 0:
				Art.rune(k, Vector3(0, 0, deep * 0.5 + 0.03), Basis.IDENTITY, 0.62, i / 2, rune))
	Art.piping(k, Art.oval(c, Vector2(2.42, 2.42), 0.75, 22), 0.42, 0.09, rune, TownKit.MAGIC, 5)
	# What stood beside it: two columns, one broken, and their fallen stones.
	for s: float in [-1.0, 1.0]:
		var h := 5.4 if s < 0.0 else 3.1
		var foot := Vector3(s * 4.25, 0, 0.1)
		k.tower(foot, [[0.95, 0.0], [0.95, 0.35], [0.7, 0.5], [0.62, h]], stone, TownKit.STONE, 8)
		if s < 0.0:
			k.block(foot + Vector3(0, h + 0.2, 0), Vector3(1.8, 0.42, 1.8), stone.lightened(0.05), TownKit.PAINT)
			k.foliage(foot + Vector3(0, h + 0.62, 0), Vector3(2.0, 0.8, 2.0), moss, moss_low, 2.2, 1.0, 8, 4)
			k.wisteria(foot + Vector3(-0.9, h + 0.3, 0.9), foot + Vector3(0.9, h + 0.3, 0.9), 1.9, moss, moss_low, 4)
		else:
			k.of(TownKit.PAINT, func() -> void: k.lathe(foot + Vector3(0, h, 0), [[0.62, 0.0], [0.5, 0.35], [0.0, 0.1]], stone.lightened(0.08), 7, Color(0, 0, 0, 0), true))
			k.on(foot + Vector3(0.5, 0.42, 1.5), Basis(Vector3(0, 1, 0), 0.6) * Basis(Vector3(0, 0, 1), PI * 0.5), func() -> void: k.tower(Vector3(0, -0.6, 0), [[0.0, 0.0], [0.55, 0.02], [0.55, 1.2], [0.0, 1.22]], stone, TownKit.STONE, 8))
		Art.rune(k, foot + Vector3(0, 1.7, 0.72), Basis.IDENTITY, 0.75, 1 if s < 0.0 else 4, rune)
	# The tree: a trunk behind the ring, over its shoulder, its crown above, roots down it.
	k.of(TownKit.PAINT, func() -> void:
		Art.limb(k, [Vector3(-2.2, 0, -2.4), Vector3(-1.9, 2.2, -2.2), Vector3(-1.0, 4.6, -1.7), Vector3(0.1, 6.2, -1.1), Vector3(0.5, 7.5, -0.9)], [1.15, 0.95, 0.85, 0.8, 0.5], bark, 9, bark.lightened(0.14))
		Art.limb(k, [Vector3(0.0, 6.0, -1.1), Vector3(1.4, 7.0, -0.9), Vector3(2.8, 7.4, -0.6)], [0.5, 0.36, 0.16], bark, 7, bark.lightened(0.14))
		Art.limb(k, [Vector3(-0.3, 5.7, -1.2), Vector3(-1.6, 6.8, -0.6), Vector3(-2.8, 7.3, -0.3)], [0.5, 0.32, 0.15], bark, 7, bark.lightened(0.14))
		# Roots over the stones.
		Art.limb(k, [Vector3(0.2, 6.4, -0.9), Vector3(-0.9, 6.15, 0.35), Vector3(-2.3, 5.3, 0.72), Vector3(-3.25, 3.7, 0.75), Vector3(-3.3, 1.9, 0.95), Vector3(-2.9, 0.55, 1.5), Vector3(-3.1, 0.1, 2.3)], [0.55, 0.42, 0.36, 0.31, 0.27, 0.24, 0.08], bark, 7, bark.darkened(0.1))
		Art.limb(k, [Vector3(0.4, 6.5, -0.8), Vector3(1.3, 6.0, 0.4), Vector3(2.6, 5.1, 0.7), Vector3(3.3, 3.6, 0.6), Vector3(3.15, 2.0, 0.9), Vector3(3.35, 0.5, 1.4), Vector3(3.0, 0.1, 2.2)], [0.5, 0.38, 0.32, 0.28, 0.24, 0.22, 0.07], bark, 7, bark.darkened(0.1))
		Art.limb(k, [Vector3(-1.2, 5.95, 0.3), Vector3(-1.9, 5.3, 0.8), Vector3(-1.75, 4.6, 0.72)], [0.2, 0.15, 0.04], bark, 5)
		Art.limb(k, [Vector3(1.5, 5.8, 0.4), Vector3(1.65, 5.2, 0.72), Vector3(1.2, 4.85, 0.66)], [0.18, 0.13, 0.03], bark, 5)
		Art.limb(k, [Vector3(-3.3, 2.6, 0.9), Vector3(-4.0, 1.2, 1.2), Vector3(-4.6, 0.1, 1.9)], [0.2, 0.18, 0.06], bark, 5)
		Art.limb(k, [Vector3(3.2, 2.4, 0.9), Vector3(2.6, 1.0, 1.4), Vector3(2.2, 0.35, 1.9)], [0.18, 0.16, 0.05], bark, 5))
	k.foliage(Vector3(0.4, 8.5, -1.0), Vector3(5.2, 2.6, 4.2), Color("a6e06a"), moss_low, 1.9, 0.0, 11, 7)
	k.foliage(Vector3(3.0, 7.7, -0.7), Vector3(3.2, 1.9, 3.0), Color("8fd05e"), moss_low, 2.0, 1.0, 9, 6)
	k.foliage(Vector3(-2.9, 7.6, -0.5), Vector3(3.4, 2.0, 3.0), Color("9bd862"), moss_low, 2.0, 2.0, 9, 6)
	k.foliage(Vector3(-0.8, 7.7, 0.7), Vector3(2.8, 1.5, 2.2), Color("b4ea78"), moss_low, 2.0, 3.0, 9, 5)
	# Moss on the shoulders, creepers before the light, glowing mushrooms at the foot.
	k.foliage(Vector3(-2.75, 5.35, 0.0), Vector3(1.7, 0.7, 1.9), moss, moss_low, 2.6, 0.4, 8, 4)
	k.foliage(Vector3(2.95, 5.0, 0.0), Vector3(1.5, 0.7, 1.8), moss, moss_low, 2.6, 1.4, 8, 4)
	k.wisteria(Vector3(-1.5, 5.6, 0.62), Vector3(1.4, 5.7, 0.62), 1.15, Color("a6e06a"), moss_low, 6)
	for p: Array in [[-3.7, 1.6, 0.42, 0.75], [-2.7, 1.95, 0.24, 0.42], [3.75, 1.75, 0.36, 0.6], [2.75, 2.0, 0.22, 0.36], [-4.7, 0.95, 0.3, 0.5]]:
		k.mushroom(Vector3(p[0], 0.0, p[1]), p[2], p[3], Color("5ff0b4"), Color("eafff2"), true, p[0])
	for x: float in [-3.4, -1.9, 2.2, 3.4, 4.9]:
		k.foliage(Vector3(x, 0.2, 2.1 - absf(x) * 0.16), Vector3(0.95, 0.65, 0.8), moss, moss_low, 3.0, x, 7, 4)


# --- เขาวงกตหนึ่งในใต้หล้า ----------------------------------------------------------------------

## A gate of clipped hedges in rose stone and gold: a golden spiral over the opening, spiral
## trees beside it, and the first turns of the labyrinth behind.
static func _maze(k: TownKit) -> void:
	var rose := Color("f2a8bc")
	var pale := Color("ffe4e4")
	var gold := TownKit.TRIM_GOLD
	var leaf := Color("8ade7e")
	var leaf_low := Color("48a468")
	k.block(Vector3(0, 0.22, -0.1), Vector3(7.4, 0.44, 4.2), pale.darkened(0.08), TownKit.STONE)
	k.block(Vector3(0, 0.6, -0.3), Vector3(5.4, 0.34, 2.8), pale, TownKit.STONE)
	var inner := opening("maze")
	var outer := Art.oval(Vector2(0, 2.9), Vector2(3.15, 3.05), 0.6, 22, 1.35)
	Art.frame(k, inner, outer, 0.75, -0.9, rose, TownKit.PAINT)
	Art.piping(k, inner, 0.78, 0.13, gold)
	Art.piping(k, outer, 0.72, 0.17, gold)
	# Pink gems on the frame.
	for i in 9:
		var a := lerpf(-0.35, PI + 0.35, i / 8.0)
		if i == 4:
			continue
		k.of(TownKit.CRYSTAL, func() -> void: k.ball(Vector3(cos(a) * 2.75, 2.92 + sin(a) * 2.7, 0.8), Vector3(0.36, 0.36, 0.22), Color("ffb0e4"), Color("ff5fc0"), 6, 4))
	# The spiral over it: gold, round a heart of rose light.
	var pts := []
	var rad := []
	for i in 34:
		var t := float(i) / 33.0
		var a := -PI * 0.5 + t * TAU * 2.35
		pts.append(Vector3(cos(a), sin(a), 0) * lerpf(1.35, 0.3, t) + Vector3(0, 7.75, 0.35))
		rad.append(lerpf(0.17, 0.09, t))
	k.of(TownKit.GOLD, func() -> void: k.tube(pts, rad, gold, 6))
	k.shard(Vector3(0, 7.75, 0.35), 0.26, 0.62, Color("ff7fd0"))
	k.light(Vector3(0, 7.75, 0.4), Color("ff8fd8"), 1.4)
	for s: float in [-1.0, 1.0]:
		# Volutes down from it, over the shoulders of the frame.
		var roll := []
		var thick := []
		for i in 20:
			var t := float(i) / 19.0
			var a := PI * 0.5 + t * TAU * 1.2
			roll.append(Vector3(s * (2.5 - cos(a) * lerpf(0.95, 0.2, t)), 6.0 + sin(a) * lerpf(0.75, 0.18, t), 0.4))
			thick.append(lerpf(0.15, 0.07, t))
		k.of(TownKit.GOLD, func() -> void: k.tube(roll, thick, gold, 5))
		# Hedges, a step lower outward, gold balls on their posts.
		Art.hedge(k, Vector3(s * 3.75, 0, -0.4), Vector3(1.7, 4.5, 1.7), leaf.lightened(0.05), leaf_low)
		Art.hedge(k, Vector3(s * 4.85, 0, -0.5), Vector3(1.2, 2.9, 1.5), leaf, leaf_low)
		k.of(TownKit.GOLD, func() -> void:
			k.lathe(Vector3(s * 3.75, 4.5, -0.4), [[0.4, 0.0], [0.16, 0.12], [0.12, 0.3]], gold, 7)
			k.ball(Vector3(s * 3.75, 5.1, -0.4), Vector3.ONE * 0.68, gold, Color(0, 0, 0, 0), 9, 6))
		# Roses climbing them.
		for i in 11:
			var up := 0.7 + 0.36 * i
			var x := s * (3.35 + 0.42 * sin(i * 2.1) + 0.25)
			k.of(TownKit.PAINT, func() -> void: k.ball(Vector3(x, up, 0.52), Vector3(0.36, 0.34, 0.26), Color("ff8fb8") if i % 3 else Color("fff0f4"), Color("d83a7a") if i % 3 else Color("ffc0d4"), 6, 4))
		for i in 4:
			k.of(TownKit.PAINT, func() -> void: k.ball(Vector3(s * (4.6 + 0.3 * sin(i * 2.6)), 0.6 + i * 0.6, 0.3), Vector3(0.34, 0.32, 0.24), Color("fff0f4") if i % 2 else Color("ff8fb8"), Color("ffc0d4") if i % 2 else Color("d83a7a"), 6, 4))
		# A spiral tree in a rose pot.
		var foot := Vector3(s * 4.3, 0, 1.55)
		k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[0.42, 0.0], [0.36, 0.12], [0.62, 0.7], [0.72, 0.78], [0.6, 0.8], [0.0, 0.76]], rose.darkened(0.06), 9, pale))
		k.foliage(foot + Vector3(0, 2.15, 0), Vector3(1.35, 3.3, 1.35), leaf.lightened(0.08), leaf_low, 2.8, 0.0, 9, 8)
		var wind := []
		var wide := []
		for i in 22:
			var t := float(i) / 21.0
			var b := lerpf(PI * 0.86, PI * 0.06, t)
			var a := s * t * TAU * 2.6
			wind.append(foot + Vector3(cos(a) * sin(b) * 0.72, 2.15 + cos(b) * 1.66, sin(a) * sin(b) * 0.72))
			wide.append(0.075)
		k.of(TownKit.GOLD, func() -> void:
			k.tube(wind, wide, gold, 5)
			k.ball(foot + Vector3(0, 3.95, 0), Vector3.ONE * 0.36, gold, Color(0, 0, 0, 0), 7, 5))
	# The labyrinth behind: low hedges, turn in turn.
	for w: Array in [[0.0, -8.2, 9.6, 0.8], [-4.4, -5.0, 0.8, 6.4], [4.4, -4.4, 0.8, 5.2], [-1.6, -6.4, 4.8, 0.7], [2.5, -5.2, 0.7, 3.4], [0.2, -4.6, 3.0, 0.7], [-2.6, -4.0, 0.7, 3.0], [-0.6, -2.9, 3.0, 0.7]]:
		Art.hedge(k, Vector3(w[0], 0, w[1]), Vector3(w[2], 1.5, w[3]), leaf, leaf_low)
