extends RefCounted
## The academy's buildings (academy.gd puts them up): the great hall behind its rose window,
## the wings, the main tower and its two smaller sisters, and the houses students live in.
## Every function draws into the TownKit `k`, the front facing +z.

const Arcane := preload("res://world/town/quarters/arcane_shapes.gd")
const GOLD := Color("ffcf5c")
const WALL := Color("fdf6fa")
const FOOT := Color("b6aede")
const TRIM := Color("fff8ea")
const AZURE := [Color("4f7cf4"), Color("a4c8ff")]
const VIOLET := [Color("7a62ea"), Color("c6b0ff")]
const DEEP := [Color("5c5ae4"), Color("a9a8ff")]
const GLASS := [Color("5f92ff"), Color("b184ff"), Color("ffd98a"), Color("6fe0ff"), Color("ff9ad8")]
const DOOR := Color("9478e4")


## A tall pointed window of coloured light in a pale frame, its foot at `centre`.
static func lancet(k: TownKit, centre: Vector3, turn: Basis, w: float, h: float, low: Color, high: Color) -> void:
	k.of(TownKit.WINDOW, func() -> void: k.panel(centre + turn * Vector3(0, 0, 0.03), turn, w, h, high, low, 0.55))
	k.of(TownKit.PAINT, func() -> void:
		k.rim(centre, turn, w, h, 0.10, 0.14, TRIM, 0.55)
		k.box(centre + turn * Vector3(0, -0.10, 0.12), Vector3(w + 0.44, 0.18, 0.34), TRIM, turn))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.stroke(k, centre + turn * Vector3(0, 0, 0.06), turn, Vector2(0, 0), Vector2(0, h * 1.02), 0.06, GOLD)
		for y: float in [0.28, 0.54]:
			Arcane.stroke(k, centre + turn * Vector3(0, 0, 0.06), turn, Vector2(-w * 0.5, h * y), Vector2(w * 0.5, h * y), 0.05, GOLD)
		Arcane.ring(k, centre + turn * Vector3(0, h * 0.78, 0.07), turn, w * 0.22, 0.035, GOLD, 10, 3))


## A stepped buttress with a gold-tipped blue cap, standing out toward +z.
static func buttress(k: TownKit, foot: Vector3, h: float, w := 0.8, deep := 1.0) -> void:
	k.block(foot + Vector3(0, h * 0.3, 0), Vector3(w * 1.2, h * 0.6, deep * 1.3), FOOT.lightened(0.25), TownKit.STONE)
	k.block(foot + Vector3(0, h * 0.7, 0), Vector3(w, h * 0.6, deep), WALL, TownKit.STONE)
	k.of(TownKit.SHINGLE, func() -> void: k.lathe(foot + Vector3(0, h, 0), [[w * 0.86, 0.0], [w * 0.36, w * 0.8], [0.0, w * 2.1]], AZURE[0], 4, AZURE[1], true, Basis(Vector3.UP, PI * 0.25)))
	k.of(TownKit.GOLD, func() -> void: k.ball(foot + Vector3(0, h + w * 2.15, 0), Vector3.ONE * w * 0.36, GOLD, Color(0, 0, 0, 0), 6, 4))


## The rose window: a great round of stained glass, `r` metres in radius, that the hall's
## door opens in the middle of; the ground is at y 0, its hub at `centre`.
static func rose(k: TownKit, centre: Vector3, r: float) -> void:
	k.of(TownKit.PAINT, func() -> void:
		Arcane.band(k, centre, Basis.IDENTITY, 0.0, r, Color("4a3fb0"), Color("2a2f86"), 32))
	var petals := 15
	k.of(TownKit.WINDOW, func() -> void:
		for i in petals:
			var a := lerpf(-0.72, PI + 0.72, (i + 0.5) / petals)
			var half := (PI + 1.44) / petals * 0.5 * 0.86
			var col: Color = GLASS[[0, 1, 0, 3, 1][i % 5]]
			var hub := k._p(centre + Vector3(cos(a), sin(a), 0) * r * 0.62 + Vector3(0, 0, 0.05), Vector3.BACK, col.lightened(0.25))
			var line := [[0.36, 0.55], [0.36, -0.55], [0.72, -0.9], [0.84, -0.62], [0.90, 0.0], [0.84, 0.62], [0.72, 0.9]]
			for p: Array in line:
				var b: float = a + half * float(p[1])
				k._p(centre + Vector3(cos(b), sin(b), 0) * r * float(p[0]) + Vector3(0, 0, 0.05), Vector3.BACK, col.darkened(0.12 if p[0] > 0.5 else 0.3))
			for j in line.size():
				k.ix.append_array(PackedInt32Array([hub, hub + 1 + j, hub + 1 + (j + 1) % line.size()]))
			# A small round light between two petals.
			var g := a + (PI + 1.44) / petals * 0.5
			if i < petals - 1:
				Arcane.band(k, centre + Vector3(cos(g), sin(g), 0) * r * 0.90 + Vector3(0, 0, 0.06), Basis.IDENTITY, 0.0, r * 0.045, Color("fff2c0"), GLASS[2], 6))
	k.of(TownKit.PAINT, func() -> void:
		Arcane.ring(k, centre, Basis.IDENTITY, r * 1.07, r * 0.095, TRIM, 36, 6)
		k.lathe(centre, [[r * 1.17, -0.1], [r * 1.24, 0.12], [r * 1.17, 0.2]], WALL.darkened(0.1), 36, WALL, false, Basis(Vector3.RIGHT, PI * 0.5)))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, centre + Vector3(0, 0, 0.08), Basis.IDENTITY, r * 0.965, 0.06, GOLD, 36, 4)
		Arcane.ring(k, centre + Vector3(0, 0, 0.08), Basis.IDENTITY, r * 0.34, 0.055, GOLD, 18, 4)
		for i in petals + 1:
			var a := lerpf(-0.72, PI + 0.72, float(i) / petals)
			Arcane.stroke(k, centre + Vector3(0, 0, 0.08), Basis.IDENTITY, Vector2(cos(a), sin(a)) * r * 0.34, Vector2(cos(a), sin(a)) * r * 0.95, 0.055, GOLD)
		# A gold star on the ring at every hour of the upper half.
		for i in 7:
			var a := PI * i / 6.0
			Arcane.star(k, centre + Vector3(cos(a), sin(a), 0) * r * 1.07 + Vector3(0, 0, r * 0.1), Basis.IDENTITY, 0.24, 0.1, 4, GOLD, GOLD.darkened(0.25), 0.05))


## The great hall: 12.6 m wide, its front at z 7, the rose window round its door, a gable
## with a star clock, buttresses, banners, half-round steps.
static func hall(k: TownKit) -> void:
	k.block(Vector3(0, 0.45, 0), Vector3(13.3, 0.9, 14.6), FOOT)
	k.block(Vector3(0, 4.4, 0), Vector3(12.6, 7.4, 14.0), WALL, TownKit.PAINT)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 8.1, 0), Vector3(13.1, 0.34, 14.5), TRIM)
		for i in 3:
			k.lathe(Vector3(0, 0, 7.0), [[4.6 - i * 0.6, i * 0.17], [4.6 - i * 0.6, i * 0.17 + 0.17], [0.0, i * 0.17 + 0.17]], Color("d6cfee"), 28, Color("f4f0ff"), true))
	k.gable(Vector3(0, 8.2, 0), 12.6, 14.0, 7.4, AZURE, GOLD, 0.34, 0.6)
	k.gable_wall(Vector3(0, 8.2, 0), 12.6, 7.4, 7.0, WALL)
	rose(k, Vector3(0, 3.75, 7.06), 3.05)
	# Gold lines and scattered stars on the plaster between the rose and the buttresses.
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			for x: float in [4.2, 5.62]:
				Arcane.stroke(k, Vector3(0, 0, 7.03), Basis.IDENTITY, Vector2(s * x, 1.1), Vector2(s * x, 7.7), 0.05, GOLD)
			for p: Array in [[3.5, 7.1, 0.2], [2.7, 7.55, 0.13], [3.75, 1.3, 0.16], [3.85, 6.2, 0.11], [1.2, 7.7, 0.12]]:
				Arcane.star(k, Vector3(s * float(p[0]), p[1], 7.04), Basis.IDENTITY, p[2], float(p[2]) * 0.36, 4, GOLD, GOLD.darkened(0.2), 0.02)
		Arcane.stroke(k, Vector3(0, 0, 7.03), Basis.IDENTITY, Vector2(-5.62, 7.72), Vector2(5.62, 7.72), 0.05, GOLD))
	k.on(Vector3(0, 0.5, 7.16), 0.0, func() -> void:
		k.door(Vector3.ZERO, Basis.IDENTITY, 2.0, 2.75, DOOR, GOLD, TRIM)
		k.of(TownKit.GOLD, func() -> void: Arcane.star(k, Vector3(0, 3.05, 0.2), Basis.IDENTITY, 0.42, 0.17, 8, GOLD, GOLD.darkened(0.2), 0.1)))
	# The star clock in the gable.
	k.of(TownKit.PAINT, func() -> void: Arcane.band(k, Vector3(0, 10.6, 7.06), Basis.IDENTITY, 0.0, 1.35, Color("4c55c8"), Color("2a2f86"), 20))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, Vector3(0, 10.6, 7.08), Basis.IDENTITY, 1.38, 0.12, GOLD, 22, 5)
		Arcane.star(k, Vector3(0, 10.6, 7.1), Basis.IDENTITY, 1.1, 0.34, 8, GOLD, GOLD.darkened(0.22), 0.12))
	for s: float in [-1.0, 1.0]:
		k.block(Vector3(s * 6.4, 4.4, 7.05), Vector3(1.25, 8.8, 1.3), WALL.darkened(0.04))
		k.block(Vector3(s * 6.4, 0.7, 7.05), Vector3(1.6, 1.4, 1.7), FOOT.lightened(0.15))
		k.hat(Vector3(s * 6.4, 8.8, 7.05), 0.95, 3.0, DEEP, 0.0, 0.0, 8)
		lancet(k, Vector3(s * 6.4, 2.0, 7.72), Basis.IDENTITY, 0.42, 1.9, GLASS[0], GLASS[3])
		k.banner(Vector3(s * 4.98, 6.9, 7.2), Basis.IDENTITY, 1.0, 4.4, Color("6a45d2"))
		k.of(TownKit.GOLD, func() -> void: Arcane.star(k, Vector3(s * 4.98, 5.7, 7.32), Basis.IDENTITY, 0.34, 0.13, 4, GOLD, GOLD.darkened(0.2), 0.05))
		# Bowls of blue fire at the steps' ends.
		k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(s * 5.3, 0, 8.3), [[0.52, 0.0], [0.5, 0.24], [0.24, 0.5], [0.2, 1.15], [0.62, 1.5], [0.62, 1.62], [0.0, 1.55]], Color("bfb6e6"), 10, TRIM))
		k.of(TownKit.GOLD, func() -> void: Arcane.ring(k, Vector3(s * 5.3, 1.6, 8.3), Arcane.FLOOR, 0.62, 0.06, GOLD, 12, 4))
		k.of(TownKit.MAGIC, func() -> void: k.lathe(Vector3(s * 5.3, 1.5, 8.3), [[0.42, 0.0], [0.46, 0.25], [0.2, 0.75], [0.0, 1.15]], Color("4f7cff"), 7, Color("c8f2ff"), false, Basis.IDENTITY))
		k.light(Vector3(s * 5.3, 2.0, 8.3), Color("8fb4ff"), 1.0)


## A wing of classrooms `w` metres wide, its front at z 0: tall windows between buttresses
## under a low sweeping roof.
static func wing(k: TownKit, w: float, windows: int, roof: Array) -> void:
	k.block(Vector3(0, 0.4, -3.5), Vector3(w + 0.3, 0.8, 7.5), FOOT)
	k.block(Vector3(0, 2.7, -3.5), Vector3(w, 3.8, 7.0), WALL, TownKit.PAINT)
	k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 4.55, 0.05), Vector3(w + 0.2, 0.26, 0.3), TRIM))
	k.on(Vector3(0, 4.6, -3.5), PI * 0.5, func() -> void: k.gable(Vector3.ZERO, 7.0, w, 4.0, roof, GOLD, 0.3, 0.5))
	var step := w / windows
	for i in windows:
		var x := -w * 0.5 + step * (i + 0.5)
		lancet(k, Vector3(x, 1.05, 0.02), Basis.IDENTITY, 1.25, 3.0, GLASS[2] if i % 2 else GLASS[0], Color("fff0c0") if i % 2 else GLASS[3])
	# Wisteria spilling from the eaves over every second window.
	for i in windows:
		if i % 2 == 0:
			k.wisteria(Vector3(-w * 0.5 + step * i + 0.35, 4.75, 0.5), Vector3(-w * 0.5 + step * (i + 1) - 0.35, 4.75, 0.5), 1.25, Color("e0c4ff"), Color("a88cf0"), 5)
	for i in windows + 1:
		buttress(k, Vector3(-w * 0.5 + step * i, 0, 0.35), 3.7, 0.55, 0.8)


## A round tower: walls to `h`, gold bands, windows climbing round it, its cone `cone` high.
static func round_tower(k: TownKit, r: float, h: float, cone: float, roof: Array, windows := 4) -> void:
	k.tower(Vector3.ZERO, [[r * 1.14, 0.0], [r * 1.08, 0.9], [r * 1.0, 1.0], [r * 0.95, h * 0.72], [r * 1.08, h * 0.80], [r * 1.10, h]], WALL, TownKit.PAINT, 16)
	k.tower(Vector3.ZERO, [[r * 1.17, 0.0], [r * 1.11, 0.92]], FOOT, TownKit.STONE, 16)
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[r * 1.12, 0.92], [r * 1.16, 1.0], [r * 1.02, 1.12]], TRIM, 16))
	k.of(TownKit.GOLD, func() -> void:
		Arcane.ring(k, Vector3(0, h * 0.71, 0), Arcane.FLOOR, r * 0.97, 0.09, GOLD, 18, 4)
		Arcane.ring(k, Vector3(0, h * 0.81, 0), Arcane.FLOOR, r * 1.09, 0.07, GOLD, 18, 4))
	for i in windows:
		var a := -0.9 + i * 1.8 / maxi(1, windows - 1)
		var out := Vector3(sin(a), 0, cos(a))
		lancet(k, out * r * 1.09 + Vector3(0, h * 0.845, 0), Basis(Vector3.UP, a), r * 0.24, h * 0.115 + 0.35, GLASS[2], Color("fff0c0"))
	# Lancets lower down on the sides the street does not see.
	for a: float in [-1.9, 1.9, PI]:
		lancet(k, Vector3(sin(a), 0, cos(a)) * r * 0.99 + Vector3(0, h * 0.36, 0), Basis(Vector3.UP, a), r * 0.36, h * 0.2, GLASS[0], GLASS[3])
	k.hat(Vector3(0, h, 0), r * 1.36, cone, roof, r * 0.10, 2.4, 16)


## The main tower, 26 m to the tip of its cone; the armillary sphere turns over it (life).
static func main_tower(k: TownKit) -> void:
	k.tower(Vector3.ZERO, [[3.75, 0.0], [3.55, 1.2], [3.25, 1.35], [3.0, 7.0], [2.85, 13.0], [3.7, 14.4], [3.75, 15.4]], WALL, TownKit.STONE, 20)
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[3.6, 1.2], [3.72, 1.32], [3.3, 1.5]], TRIM, 20)
		k.lathe(Vector3.ZERO, [[3.75, 15.4], [3.95, 15.5], [3.95, 15.75], [0.0, 15.75]], TRIM, 20))
	k.tower(Vector3(0, 15.6, 0), [[2.5, 0.0], [2.45, 3.4]], WALL, TownKit.STONE, 16)
	k.of(TownKit.GOLD, func() -> void:
		for y: float in [5.6, 6.0, 12.6]:
			Arcane.ring(k, Vector3(0, y, 0), Arcane.FLOOR, 3.02 if y < 10.0 else 2.9, 0.09, GOLD, 22, 4)
		Arcane.ring(k, Vector3(0, 16.7, 0), Arcane.FLOOR, 3.75, 0.07, GOLD, 22, 4)
		for i in 14:
			var a := TAU * i / 14.0
			k.post(Vector3(sin(a) * 3.75, 15.7, cos(a) * 3.75), Vector3(sin(a) * 3.75, 16.75, cos(a) * 3.75), 0.06, 0.05, GOLD, 4))
	# Runes between the gold bands, windows climbing round, the lit gallery on top.
	for i in 9:
		var a := -1.5 + i * 0.375
		var out := Vector3(sin(a), 0, cos(a))
		Arcane.rune(k, out * 3.10 + Vector3(0, 6.55, 0), Basis(Vector3.UP, a), 0.62, i, Color("8fd0ff"))
	for i in 5:
		var a := -0.95 + i * 0.5
		lancet(k, Vector3(sin(a), 0, cos(a)) * 2.97 + Vector3(0, 7.6 + i * 0.95, 0), Basis(Vector3.UP, a), 0.55, 1.5, GLASS[2], Color("fff0c0"))
	for i in 6:
		var a := TAU * i / 6.0
		lancet(k, Vector3(sin(a), 0, cos(a)) * 2.48 + Vector3(0, 16.2, 0), Basis(Vector3.UP, a), 0.95, 2.2, GLASS[1], GLASS[3])
	lancet(k, Vector3(0, 1.75, 3.25), Basis.IDENTITY.rotated(Vector3.RIGHT, -0.04), 1.5, 3.2, GLASS[1], GLASS[3])
	for s: float in [-1.0, 1.0]:
		var a := s * 0.72
		k.banner(Vector3(sin(a), 0, cos(a)) * 3.30 + Vector3(0, 5.3, 0), Basis(Vector3.UP, a), 0.95, 3.3, Color("3f63dc"))
	k.hat(Vector3(0, 18.9, 0), 3.5, 7.6, DEEP, 0.0, 0.0, 20)
	# A turret growing out of its side.
	k.on(Vector3(-2.9, 8.2, 1.6), -0.7, func() -> void:
		k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[0.0, -1.7], [0.5, -0.9], [1.15, 0.0]], FOOT, 10, TRIM))
		k.tower(Vector3.ZERO, [[1.1, 0.0], [1.05, 2.6]], WALL, TownKit.STONE, 10)
		lancet(k, Vector3(0, 0.6, 1.06), Basis.IDENTITY, 0.6, 1.4, GLASS[2], Color("fff0c0"))
		k.hat(Vector3(0, 2.6, 0), 1.5, 3.3, VIOLET, 0.15, 2.0, 10))
	# Violet crystals breaking out of the ground at its foot.
	for i in 6:
		var a := 0.62 + i * 0.20
		k.crystal(Vector3(sin(a) * 3.9, -0.1, cos(a) * 3.9), 0.2 + 0.07 * (i % 3), 0.9 + 0.55 * ((i * 2) % 3), [Color("9a6cff"), Color("5f92ff"), Color("c48aff")][i % 3], Basis(Vector3(cos(a), 0, -sin(a)), 0.32))


## The two lower towers and the covered bridge flying between them, 6.7 m apart.
static func twin_towers(k: TownKit) -> void:
	k.on(Vector3(-3.35, 0, 0), 0.0, func() -> void: round_tower(k, 2.3, 10.4, 5.6, AZURE))
	k.on(Vector3(3.35, 0, -0.6), 0.0, func() -> void: round_tower(k, 1.85, 6.6, 4.4, VIOLET, 3))
	k.on(Vector3(3.35, 0, -0.6) + Vector3(sin(1.15), 0, cos(1.15)) * 1.98, 1.15, func() -> void: ivy(k, Vector3.ZERO, 5.0))
	k.on(Vector3(-3.35, 0, 0) + Vector3(sin(-1.0), 0, cos(-1.0)) * 2.45, -1.0, func() -> void: ivy(k, Vector3.ZERO, 5.6))
	lancet(k, Vector3(-3.35, 1.5, 2.36), Basis.IDENTITY, 1.1, 2.7, GLASS[0], GLASS[3])
	k.door(Vector3(3.35, 0, 1.44), Basis.IDENTITY, 1.1, 2.2, DOOR, GOLD, TRIM)
	# The bridge: an arch, a walk with a rail, a little roof on posts.
	k.on(Vector3(0.25, 0, -0.3), 0.0, func() -> void:
		k.arch(Vector3(0, 0, 0.45), Basis.IDENTITY, 2.4, 3.9, 0.34, TRIM, TownKit.PAINT, 0.2)
		k.block(Vector3(0, 4.3, 0), Vector3(3.6, 0.5, 1.5), WALL)
		k.of(TownKit.GOLD, func() -> void: k.box(Vector3(0, 4.62, 0.72), Vector3(3.4, 0.12, 0.12), GOLD))
		k.rail(Vector3(-1.5, 4.55, 0.68), Vector3(1.5, 4.55, 0.68), 0.7, TRIM, GOLD)
		for s: float in [-1.0, 1.0]:
			k.of(TownKit.PAINT, func() -> void: k.post(Vector3(s * 0.8, 4.5, 0.65), Vector3(s * 0.8, 6.1, 0.65), 0.07, 0.07, TRIM, 6))
		k.on(Vector3(0, 6.0, 0), PI * 0.5, func() -> void: Arcane.little_roof(k, Vector3.ZERO, 2.2, 3.2, 1.3, VIOLET))
		k.lantern(Vector3(0, 4.05, 0.45), Color("a8c8ff"), 1.3))


# --- Houses -----------------------------------------------------------------------------------

## Ivy climbing a corner, in bloom.
static func ivy(k: TownKit, foot: Vector3, h: float, col := Color("86cc7c"), bloom := Color("d8b8ff")) -> void:
	for i in 4:
		var t := i / 3.0
		k.foliage(foot + Vector3(sin(i * 2.0) * 0.22, h * (0.12 + 0.76 * t), 0.08), Vector3(1.05 - 0.4 * t, h * 0.36, 0.55), col.lightened(0.12 * t), col.darkened(0.25), 5.0, i, 6, 4)
	k.of(TownKit.PAINT, func() -> void:
		for i in 6:
			k.ball(foot + Vector3(sin(i * 2.6) * 0.42, h * (0.12 + 0.14 * i), 0.36), Vector3.ONE * 0.2, bloom, bloom.darkened(0.12), 5, 3))


## The timber of a plain wall `w` wide and `h` high: a sill, two posts `from` the middle and
## a brace leaning on each.
static func braces(k: TownKit, foot: Vector3, turn: Basis, w: float, h: float, from: float, beam: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			Arcane.stroke(k, foot + turn.z * 0.05, turn, Vector2(s * from, 0), Vector2(s * from, h), 0.2, beam)
			Arcane.stroke(k, foot + turn.z * 0.045, turn, Vector2(s * (w * 0.5 - 0.2), 0.1), Vector2(s * (from + 0.1), h * 0.62), 0.17, beam)
		Arcane.stroke(k, foot + turn.z * 0.055, turn, Vector2(-w * 0.5, h - 0.08), Vector2(w * 0.5, h - 0.08), 0.22, beam))


## A window box in flower under a window at `centre`.
static func window_box(k: TownKit, centre: Vector3, turn: Basis, w: float, cols: Array) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.box(centre + turn * Vector3(0, -0.22, 0.2), Vector3(w, 0.26, 0.32), TownKit.TIMBER, turn)
		k.ball(centre + turn * Vector3(0, -0.04, 0.22), Vector3(w * 1.02, 0.34, 0.42), Color("a4e082"), Color("5fae6c"), 6, 3, turn)
		for i in 4:
			k.ball(centre + turn * Vector3((i - 1.5) * w * 0.25, 0.10 + 0.05 * (i % 2), 0.28), Vector3.ONE * 0.24, cols[i % cols.size()], Color(0, 0, 0, 0), 5, 3))


## A small round-topped lit window with a cross of bars and a sill, lighter than TownKit's.
static func pane(k: TownKit, centre: Vector3, turn: Basis, w: float, h: float, frame: Color, glass: Color) -> void:
	k.of(TownKit.WINDOW, func() -> void: k.panel(centre + turn.z * 0.02, turn, w, h, glass.lightened(0.12), glass.darkened(0.12)))
	k.of(TownKit.PAINT, func() -> void:
		var pts := []
		var rad := []
		for p in TownKit.arch_line(w + 0.07, h + 0.035, 6):
			pts.append(centre + turn * Vector3(p.x, p.y, 0.04))
			rad.append(0.085)
		k.tube(pts, rad, frame, 4)
		Arcane.stroke(k, centre + turn.z * 0.05, turn, Vector2(0, 0), Vector2(0, h), 0.07, frame)
		Arcane.stroke(k, centre + turn.z * 0.05, turn, Vector2(-w * 0.5, h * 0.42), Vector2(w * 0.5, h * 0.42), 0.07, frame)
		k.box(centre + turn * Vector3(0, -0.06, 0.10), Vector3(w + 0.3, 0.11, 0.28), frame.lightened(0.1), turn))


## A storybook house `w` wide and `d` deep, front at z d/2. Options: "wall", "roof", "beam",
## "wall_h", "roof_h", "upper" (a row of windows upstairs), "turret" (-1, 1: the corner it
## stands on), "dormer", "chimney" (-1, 1), "flowers".
static func house(k: TownKit, w: float, d: float, o := {}) -> void:
	var wall: Color = o.get("wall", Color("fff3dd"))
	var roof: Array = o.get("roof", AZURE)
	var beam: Color = o.get("beam", Color("6b5aa8"))
	var h: float = o.get("wall_h", 2.9)
	var rise: float = o.get("roof_h", 3.6)
	var cols: Array = o.get("flowers", [Color("ff9ac8"), Color("b79aff"), Color("fff3b0")])
	var f := d * 0.5
	k.block(Vector3(0, 0.3, 0), Vector3(w + 0.3, 0.6, d + 0.3), FOOT.lightened(0.1))
	k.block(Vector3(0, 0.6 + (h - 0.6) * 0.5, 0), Vector3(w, h - 0.6, d), wall, TownKit.PAINT)
	k.gable(Vector3(0, h, 0), w, d, rise, roof, GOLD, 0.36, 0.55)
	for z: float in [-f, f]:
		k.gable_wall(Vector3(0, h, 0), w, rise, z, wall)
	# Beams: posts, a girt, a collar and two curved braces in the gable.
	k.of(TownKit.PAINT, func() -> void:
		for z: float in [-f, f]:
			for x: float in [-0.5, 0.5]:
				k.box(Vector3(x * (w - 0.24), h * 0.5 + 0.3, z), Vector3(0.26, h - 0.6, 0.16), beam)
			k.box(Vector3(0, h, z), Vector3(w + 0.1, 0.26, 0.2), beam)
		k.box(Vector3(0, h + rise * 0.5, f + 0.03), Vector3(w * 0.44, 0.16, 0.12), beam)
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(s * w * 0.40, h + 0.1, f + 0.04), Vector3(s * w * 0.26, h + rise * 0.24, f + 0.04), Vector3(s * w * 0.20, h + rise * 0.5, f + 0.04)], [0.08, 0.08, 0.08], beam, 4))
	pane(k, Vector3(0, h + rise * 0.14, f), Basis.IDENTITY, 1.0, rise * 0.30, beam, GLASS[2])
	k.of(TownKit.GOLD, func() -> void: Arcane.star(k, Vector3(0, h + rise * 0.64, f + 0.05), Basis.IDENTITY, 0.30, 0.12, 5, GOLD, GOLD.darkened(0.2), 0.05))
	# The door under its own small roof, a lantern beside it.
	var door_x: float = o.get("door", 0.0)
	k.on(Vector3(door_x, 0, f), 0.0, func() -> void:
		k.door(Vector3.ZERO, Basis.IDENTITY, 1.25, 2.25, o.get("door_col", DOOR), GOLD, TRIM)
		Arcane.little_roof(k, Vector3(0, 2.55, 0.45), 2.3, 1.1, 1.0, roof)
		k.lantern(Vector3(1.05, 2.55, 0.35), TownKit.WARM_LIGHT, 0.9))
	for s: float in [-1.0, 1.0]:
		var x := door_x + s * w * 0.31
		if absf(x) > w * 0.42:
			continue
		pane(k, Vector3(x, 1.05, f), Basis.IDENTITY, 1.05, 1.4, beam, GLASS[2])
		window_box(k, Vector3(x, 1.0, f), Basis.IDENTITY, 1.35, cols)
	for s: float in [-1.0, 1.0]:
		var side := Basis(Vector3.UP, s * PI * 0.5)
		pane(k, Vector3(s * w * 0.5, 1.1, 0), side, 1.15, 1.45, beam, GLASS[2])
		window_box(k, Vector3(s * w * 0.5, 1.05, 0), side, 1.4, cols)
		braces(k, Vector3(s * w * 0.5, 0.6, 0), side, d, h - 0.6, 1.0, beam)
	var back := Basis(Vector3.UP, PI)
	for s: float in [-1.0, 1.0]:
		pane(k, Vector3(s * w * 0.2, 1.1, -f), back, 0.95, 1.35, beam, GLASS[2])
	pane(k, Vector3(0, h + rise * 0.16, -f), back, 0.9, rise * 0.28, beam, GLASS[2])
	braces(k, Vector3(0, 0.6, -f), back, w, h - 0.6, w * 0.2 + 0.8, beam)
	ivy(k, Vector3(w * 0.40, 0, -f - 0.14), h * 0.9)
	if o.has("turret"):
		var s: float = o.turret
		k.on(Vector3(s * w * 0.5, 0, f - 0.3), 0.0, func() -> void:
			k.tower(Vector3.ZERO, [[1.35, 0.0], [1.25, 0.6], [1.15, 0.7], [1.12, h + 1.3]], wall, TownKit.STONE, 12)
			for i in 3:
				var a := (i - 1) * 0.85 + s * 0.45
				pane(k, Vector3(sin(a), 0, cos(a)) * 1.12 + Vector3(0, h - 0.35, 0), Basis(Vector3.UP, a), 0.62, 1.15, beam, GLASS[3] if i == 1 else GLASS[2])
			pane(k, Vector3(sin(s * 0.3), 0, cos(s * 0.3)) * 1.13 + Vector3(0, 1.0, 0), Basis(Vector3.UP, s * 0.3), 0.7, 1.2, beam, GLASS[2])
			k.hat(Vector3(0, h + 1.3, 0), 1.75, 3.4, o.get("cone", VIOLET), 0.35, 1.0 + s, 12))
	if o.has("dormer"):
		for s: float in [-1.0, 1.0]:
			k.on(Vector3(s * w * 0.30, h + rise * 0.20, 0.0), s * PI * 0.5, func() -> void:
				k.block(Vector3(0, 0.5, 0.0), Vector3(1.3, 1.5, 1.3), wall, TownKit.PAINT)
				pane(k, Vector3(0, 0.15, 0.66), Basis.IDENTITY, 0.8, 1.0, beam, GLASS[2])
				k.gable_wall(Vector3(0, 1.25, 0), 1.3, 0.9, 0.65, wall)
				Arcane.little_roof(k, Vector3(0, 1.2, -0.1), 1.8, 1.8, 1.1, roof))
	if o.has("chimney"):
		var s: float = o.chimney
		k.block(Vector3(s * w * 0.24, h + rise * 0.72, -d * 0.2), Vector3(0.75, rise * 0.95, 0.75), FOOT.lightened(0.2), TownKit.STONE, 0.86)
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(s * w * 0.24, h + rise * 1.2, -d * 0.2), Vector3(0.86, 0.18, 0.86), TRIM))
	if o.has("ivy"):
		ivy(k, Vector3(float(o.ivy) * w * 0.44, 0, f), h + 0.8)


## Flat stepping stones along z from a house's door to the street.
static func stepping(k: TownKit, x: float, from: float, to: float) -> void:
	k.of(TownKit.PAINT, func() -> void:
		var n := maxi(2, int((to - from) / 0.95))
		for i in n:
			var p := Vector3(x + 0.22 * sin(i * 2.3), 0, lerpf(from, to, (i + 0.5) / n))
			k.lathe(p, [[0.56 - 0.06 * (i % 2), 0.0], [0.52 - 0.06 * (i % 2), 0.06], [0.0, 0.065]], Color("cfc6ea"), 7, Color("f2edff"), true, Basis(Vector3.UP, i * 1.1)))
