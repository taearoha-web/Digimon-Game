extends "res://combat/skill_art/_arcana.gd"
## The Summoner's language: the living grove. Pine and jade leaves with a dark ink edge,
## rose blossoms, gold thorns and fruit, and the forest's spirits (wolf, stag, dragon) as
## solid storybook heads. Everything grows out of the ground and sinks back into it.
const LINE := Color("08302e")
const PINE := Color("0e6a55")
const JADE := Color("18b07a")
const LIME := Color("c9f26a")
const GOLD := Color("ffc93c")
const AMBER := Color("f08a1e")
const ROSE := Color("f2417c")
const BLUSH := Color("ffa9c8")
const CREAM := Color("fff4d6")
const PLUM := Color("6a1240")
const BARK := Color("5a3040")
const BARK_HI := Color("a8654e")
const FROST := Color("dff2ff")
const STEEL := Color("7aa4e8")
const NAVY := Color("1c2c62")
const LEAVES := [[PINE, JADE, LINE], [JADE, LIME, LINE], [Color("0b7a68"), Color("3fd0a0"), LINE]]
const PETALS := [[ROSE, BLUSH, PLUM], [BLUSH, CREAM, ROSE], [Color("ff7a4a"), GOLD, PLUM]]
const MIXED := [[PINE, JADE, LINE], [ROSE, BLUSH, PLUM], [JADE, LIME, LINE]]
const VINE_INK := {"c_core": LIME, "c_body": JADE, "c_edge": LINE, "beam": 1.0, "core": 0.28, "ink": 0.2}
const ROSE_INK := {"c_core": CREAM, "c_body": ROSE, "c_edge": PLUM, "beam": 1.0, "core": 0.34, "ink": 0.18}
const GOLD_INK := {"c_core": Color("fffbe6"), "c_body": GOLD, "c_edge": Color("9a4a10"), "beam": 1.0, "core": 0.4, "ink": 0.16}
const FROST_INK := {"c_core": Color.WHITE, "c_body": Color("8fbcff"), "c_edge": NAVY, "beam": 1.0, "core": 0.36, "ink": 0.18}


## The class's seal: a wreath of leaves printed on the ground at its true radius.
static func seal(kind := "leaf") -> ArrayMesh:
	return flat_mesh("grove_seal_" + kind, func(b: K.Builder):
		if kind == "rose":
			rim(b, PLUM, BLUSH, Color(0.45, 0.05, 0.22, 0.3), 16)
			lying_ring(b, 8, 0.24, 0.9, 0.24, ROSE, BLUSH, PLUM, "petal")
			lying_ring(b, 8, 0.1, 0.5, 0.13, GOLD, CREAM, AMBER, "petal", 0.5, 0.022)
		elif kind == "gold":
			rim(b, Color("7a3a08"), GOLD, Color(0.35, 0.2, 0.0, 0.3), 24)
			lying_ring(b, 12, 0.3, 0.92, 0.13, AMBER, GOLD, Color("7a3a08"), "leaf")
			lying_ring(b, 6, 0.08, 0.5, 0.13, JADE, LIME, LINE, "leaf", 0.5, 0.022)
		elif kind == "moon":
			rim(b, NAVY, FROST, Color(0.06, 0.1, 0.35, 0.36), 20)
			paw(b, Vector3(0, 0.016, 0), 0.62)
		elif kind == "root":
			rim(b, LINE, GOLD, Color(0.02, 0.2, 0.16, 0.42), 28)
			lying_ring(b, 14, 0.42, 0.95, 0.1, PINE, JADE, LINE, "leaf", 0.0, 0.015, 0.5)
			lying_ring(b, 7, 0.05, 0.46, 0.12, JADE, LIME, LINE, "leaf", 0.0, 0.02, -0.4)
		else:
			rim(b, LINE, LIME, Color(0.02, 0.24, 0.18, 0.34), 20)
			lying_ring(b, 10, 0.3, 0.92, 0.15, PINE, JADE, LINE, "leaf", 0.0, 0.015, 0.35)
			lying_ring(b, 5, 0.06, 0.42, 0.13, JADE, LIME, LINE, "leaf", 0.5, 0.022, 0.35))


## The same seal for a wide area: its true rim, a garland just inside it and a small wreath
## round the middle, the ground between left clear so nothing on it is hidden.
static func field(kind := "leaf") -> ArrayMesh:
	return flat_mesh("grove_field_" + kind, func(b: K.Builder):
		if kind == "rose":
			rim(b, PLUM, BLUSH, Color(0.45, 0.05, 0.22, 0.2), 0, 0.024)
			lying_ring(b, 26, 0.76, 0.945, 0.085, ROSE, BLUSH, PLUM, "petal")
			lying_ring(b, 13, 0.62, 0.75, 0.05, GOLD, CREAM, AMBER, "petal", 0.5, 0.02)
			lying_ring(b, 10, 0.2, 0.38, 0.055, ROSE, BLUSH, PLUM, "petal")
		else:
			var line := LINE
			rim(b, line, GOLD if kind == "root" else LIME, Color(0.02, 0.22, 0.16, 0.26), 0, 0.024)
			lying_ring(b, 30, 0.74, 0.95, 0.05, PINE, JADE, line, "leaf", 0.0, 0.015, 0.6)
			lying_ring(b, 30, 0.6, 0.74, 0.032, JADE, LIME, line, "leaf", 0.5, 0.02, -0.6)
			lying_ring(b, 12, 0.2, 0.42, 0.05, PINE, JADE, line, "leaf", 0.0, 0.015, 0.5))


## A wolf's paw print, its toes towards +Z.
static func paw(b: K.Builder, at: Vector3, size: float, tone := FROST, line := NAVY) -> void:
	for pass_ in 2:
		var grow := 1.0 if pass_ else 1.22
		var col := Color(tone if pass_ else line, 0.95)
		var up := at + Vector3.UP * 0.006 * pass_
		for toe in [[0.0, -0.18, 0.4, 0.32], [-0.52, 0.26, 0.17, 0.24], [-0.19, 0.55, 0.17, 0.26], [0.19, 0.55, 0.17, 0.26], [0.52, 0.26, 0.17, 0.24]]:
			var pts := [up + Vector3(toe[0], 0, toe[1]) * size]
			for j in 15:
				var a := TAU * j / 14.0
				pts.append(up + Vector3(float(toe[0]) + sin(a) * float(toe[2]) * grow, 0, float(toe[1]) + cos(a) * float(toe[3]) * grow) * size)
			b.fan(pts, col)


## A rose-thorn spear along +Z (its point at the origin, 2 m long): a crimson thorn on a
## twisted green stem, leaves for fletching.
static func spear() -> ArrayMesh:
	return mesh("grove_spear", func(b: K.Builder):
		spike(b, Vector3(0, 0, -0.95), Vector3.ZERO, 0.2, ROSE, CREAM, PLUM, 0.03, 7)
		vine(b, [Vector3(0, 0, -0.9), Vector3(0.05, 0.03, -1.3), Vector3(-0.05, -0.02, -1.7), Vector3(0, 0, -2.1)], 0.085, 0.04, JADE, PINE, LINE, 0.025, 4, 6)
		b.phase = 0.0
		for i in 4:
			var out := ring_dir(i, 4)
			b.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO)
			frond(b, rooted(out, Vector3(0, 0.95, 0) + out * 0.08, 1.0), 0.6, 0.17, PINE, JADE, LINE)
			frond(b, rooted(out.rotated(Vector3.UP, 0.8), Vector3(0, 1.6, 0) + out * 0.04, 1.05), 0.75, 0.19, JADE, LIME, LINE)
		b.xf = Transform3D.IDENTITY)


## Thorns and leaves bursting from a point in every direction (radius 1).
static func bramble(key := "rose", low := ROSE, high := CREAM, line := PLUM) -> ArrayMesh:
	return mesh("grove_bramble_" + key, func(b: K.Builder):
		var r := rng(5)
		for i in 11:
			var d := (ring_dir(i, 11) + Vector3.UP * r.randf_range(-0.35, 1.2)).normalized()
			spike(b, d * 0.12, d * r.randf_range(0.75, 1.05), 0.1, low, high, line, 0.025, 5)
		for i in 7:
			frond(b, rooted(ring_dir(i + 0.4, 7), Vector3.ZERO, r.randf_range(0.0, 0.7)), 0.85, 0.2, PINE, JADE, LINE, "leaf", 0.5))


## A flower standing on the origin, open to the sky (radius 1).
static func bloom(key: String, rows: Array, heart := GOLD) -> ArrayMesh:
	return mesh("grove_bloom_" + key, func(b: K.Builder):
		for ring in rows.size():
			var row: Array = rows[ring] # [count, length, width, lift, curl, low, high, edge]
			for i in int(row[0]):
				frond(b, rooted(ring_dir(i + 0.5 * (ring % 2), row[0]), Vector3.UP * 0.02, row[3]), row[1], row[2], row[5], row[6], row[7], "petal", row[4], 0.28)
		b.emit = 0.5
		orb(b, Vector3.UP * 0.08, Vector3(0.17, 0.13, 0.17), heart.lerp(Color.WHITE, 0.4), heart, AMBER, 0.02, 10, 5)
		b.emit = 0.0)


static func rose() -> ArrayMesh:
	return bloom("rose", [[7, 1.0, 0.36, 0.12, 0.7, ROSE, BLUSH, PLUM], [6, 0.72, 0.27, 0.65, 0.6, ROSE, BLUSH, PLUM], [5, 0.45, 0.2, 1.05, 0.5, BLUSH, CREAM, ROSE]])


static func lotus() -> ArrayMesh:
	return bloom("lotus", [[10, 1.0, 0.23, 0.05, 0.9, BLUSH, CREAM, ROSE], [10, 0.86, 0.22, 0.4, 0.75, ROSE, BLUSH, PLUM]])


static func sunflower() -> ArrayMesh:
	return bloom("sun", [[14, 1.0, 0.17, 0.02, 0.4, AMBER, GOLD, Color("7a3a08")], [14, 0.74, 0.14, 0.3, 0.3, GOLD, CREAM, AMBER]], Color("a85a1a"))


## A wreath of leaves standing round the caster (radius 1, tips [param lift] up).
static func leaf_cup(key: String, count := 8, lift := 0.9, curl := 0.6, length := 1.0, width := 0.3, tones := LEAVES, base := 0.6) -> ArrayMesh:
	return mesh("grove_cup_" + key, func(b: K.Builder):
		for i in count:
			var out := ring_dir(i, count)
			var tone: Array = tones[i % tones.size()]
			foot(b, out * base, 0.012 * i)
			frond(b, rooted(out, out * base, lift), length, width, tone[0], tone[1], tone[2], "leaf", curl))


## Vines curling in over an area like closing fingers (radius 1, about [param tall] high),
## each with thorns and a leaf at its tip. In metres of a disc of [param radius].
static func claws(key: String, radius: float, count: int, tall: float, thick := 0.2, inner := 0.0) -> ArrayMesh:
	return mesh("grove_claws_%s_%d" % [key, int(radius * 10)], func(b: K.Builder):
		var r := rng(17)
		for i in count:
			var out := ring_dir(i + r.randf_range(-0.15, 0.15), count)
			var side := Vector3(out.z, 0, -out.x) * r.randf_range(-0.5, 0.5)
			var h := tall * r.randf_range(0.75, 1.05)
			var root := out * (radius - thick)
			b.wait = 0.05 * fposmod(i * 0.38, 1.0)
			var path := vine(b, [root - Vector3.UP * 0.15, root + out * 0.15 + Vector3.UP * h * 0.5 + side * 0.3, root - out * radius * 0.12 + Vector3.UP * h * 0.95 + side, root - out * radius * 0.34 + Vector3.UP * h * 0.86 + side, root - out * radius * 0.42 + Vector3.UP * h * 0.55 + side * 0.6], thick, 0.03, JADE, PINE, LINE, 0.035, 4, 6)
			for k in range(3, path.size() - 2, 3):
				var p: Vector3 = path[k]
				var f := float(k) / path.size()
				b.phase = f
				foot(b, p, b.wait)
				spike(b, p, p + (out + Vector3.UP * 0.4).normalized() * thick * lerpf(2.4, 1.4, f), thick * 0.45, GOLD, CREAM, Color("7a3a08"), 0.025, 5)
			var tip: Vector3 = path[path.size() - 1]
			b.phase = 0.95
			foot(b, tip, b.wait)
			frond(b, Transform3D(Basis(Vector3(out.z, 0, -out.x), -out * 0.5 - Vector3.UP * 0.8, out), tip), thick * 4.0, thick * 1.2, JADE, LIME, LINE)
			b.phase = 0.0
		b.wait = 0.0)


## A storybook mushroom, [param size] tall, with a spotted cap.
static func mushroom(b: K.Builder, at: Vector3, size: float, cap: Color, dark: Color, line: Color) -> void:
	var v0 := b.v.size()
	var ix0 := b.ix.size()
	b.xf = Transform3D(Basis.from_scale(Vector3.ONE * size), at)
	b.lathe([[0.17, 0.0, Color("e8c8b0")], [0.12, 0.25, CREAM], [0.14, 0.55, CREAM]], 9)
	b.lathe([[0.14, 0.52, Color("d8a8a0")], [0.5, 0.48, Color("f0c8b8")], [0.54, 0.56, dark], [0.47, 0.76, cap], [0.3, 0.92, cap.lerp(Color.WHITE, 0.15)], [0.0, 0.99, cap.lerp(Color.WHITE, 0.25)]], 12)
	b.xf = Transform3D.IDENTITY
	shell(b, v0, ix0, 0.035, line)
	b.xf = Transform3D(Basis.from_scale(Vector3.ONE * size), at)
	b.emit = 0.4
	for i in 5:
		var out := ring_dir(i, 5)
		b.ball(out * 0.38 + Vector3.UP * 0.8, Vector3(0.1, 0.06, 0.1), Color.WHITE, CREAM, 7, 4)
	b.ball(Vector3.UP * 0.97, Vector3(0.12, 0.05, 0.12), Color.WHITE, CREAM, 7, 4)
	b.emit = 0.0
	b.xf = Transform3D.IDENTITY


## The spirit wolf's head, facing +Z (about 1.5 m with its mane).
static func wolf() -> ArrayMesh:
	return mesh("grove_wolf", func(b: K.Builder):
		var fur := STEEL
		var pale := FROST
		# The mane behind, two rows of swept locks.
		for row in 2:
			for i in 11:
				var a := lerpf(-2.5, 2.5, i / 10.0)
				var out := Vector3(sin(a), cos(a), 0)
				var y := (out * 0.75 + Vector3(0, 0, -0.62 - 0.25 * row)).normalized()
				var z := Vector3(0, 0, 1).slide(y).normalized()
				frond(b, Transform3D(Basis(y.cross(z), y, z), out * (0.34 - 0.06 * row) + Vector3(0, 0, -0.12 - 0.12 * row)), 0.8 - 0.1 * (i % 2) + 0.15 * row, 0.19, Color("4a72c8") if row else fur, pale, NAVY, "fang", -0.3, 0.35, 4)
		orb(b, Vector3.ZERO, Vector3(0.4, 0.37, 0.44), pale, fur, NAVY, 0.03)
		var v0 := b.v.size()
		var ix0 := b.ix.size()
		b.tube([Vector3(0, -0.03, 0.2), Vector3(0, -0.07, 0.55), Vector3(0, -0.1, 0.86), Vector3(0, -0.1, 0.93)], [Vector2(0.27, 0.22), Vector2(0.18, 0.15), Vector2(0.12, 0.1), 0.02], 9, [[pale, fur]], Vector3.UP, false)
		b.tube([Vector3(0, -0.2, 0.2), Vector3(0, -0.34, 0.5), Vector3(0, -0.4, 0.72), Vector3(0, -0.4, 0.76)], [Vector2(0.2, 0.09), Vector2(0.12, 0.07), Vector2(0.07, 0.05), 0.01], 8, [[Color("b04a78"), fur]], Vector3.UP, false)
		shell(b, v0, ix0, 0.03, NAVY)
		orb(b, Vector3(0, -0.02, 0.9), Vector3(0.075, 0.06, 0.06), Color("3a4a8a"), NAVY, NAVY, 0.01, 7, 5)
		for side in [-1.0, 1.0]:
			spike(b, Vector3(side * 0.23, 0.24, -0.02), Vector3(side * 0.36, 0.82, -0.12), 0.17, fur, pale, NAVY, 0.03, 5)
			spike(b, Vector3(side * 0.08, -0.17, 0.78), Vector3(side * 0.08, -0.32, 0.8), 0.032, Color.WHITE, Color.WHITE, NAVY, 0.01, 4)
			b.emit = 1.0
			b.xf = Transform3D(Basis(Vector3.BACK, side * 0.5).scaled(Vector3(0.11, 0.05, 0.05)), Vector3(side * 0.2, 0.1, 0.38))
			b.ball(Vector3.ZERO, Vector3.ONE, CREAM, GOLD, 8, 5)
			b.xf = Transform3D.IDENTITY
			b.emit = 0.0)


## The forest spirit: a stag's head facing +Z with golden antlers in leaf (about 2.4 m).
static func stag() -> ArrayMesh:
	return mesh("grove_stag", func(b: K.Builder):
		var fur := Color("22a884")
		var pale := Color("d8ffe0")
		for i in 9:
			var a := lerpf(-2.3, 2.3, i / 8.0)
			var out := Vector3(sin(a), -cos(a) * 0.9 - 0.2, 0).normalized()
			var y := (out + Vector3(0, 0, -0.35)).normalized()
			var z := Vector3(0, 0, 1).slide(y).normalized()
			frond(b, Transform3D(Basis(y.cross(z), y, z), out * 0.2 + Vector3(0, -0.12, -0.12)), 0.75, 0.2, PINE, JADE, LINE, "leaf", -0.2, 0.3, 5)
		orb(b, Vector3.ZERO, Vector3(0.3, 0.34, 0.36), pale, fur, LINE, 0.028)
		var v0 := b.v.size()
		var ix0 := b.ix.size()
		b.tube([Vector3(0, -0.04, 0.14), Vector3(0, -0.2, 0.46), Vector3(0, -0.34, 0.74), Vector3(0, -0.36, 0.82)], [Vector2(0.23, 0.22), Vector2(0.15, 0.15), Vector2(0.13, 0.11), 0.03], 9, [[pale, fur]], Vector3.UP, false)
		shell(b, v0, ix0, 0.028, LINE)
		orb(b, Vector3(0, -0.3, 0.8), Vector3(0.08, 0.06, 0.05), PINE, LINE, LINE, 0.01, 7, 5)
		b.emit = 1.0
		solid_gem(b, Vector3(0, 0.26, 0.26), Vector3(0.09, 0.14, 0.06), GOLD, CREAM, AMBER, 0.015)
		b.emit = 0.0
		for side in [-1.0, 1.0]:
			var s: float = side
			frond(b, Transform3D(Basis(Vector3(0, 0, -s), Vector3(s * 0.95, 0.25, -0.15).normalized(), Vector3(-s * 0.2, 0.9, 0.3).normalized()), Vector3(s * 0.24, 0.12, -0.02)), 0.5, 0.14, fur, pale, LINE, "leaf")
			b.emit = 1.0
			b.ball(Vector3(s * 0.2, 0.05, 0.27), Vector3(0.055, 0.075, 0.05), CREAM, GOLD, 7, 5)
			b.emit = 0.25
			b.xf = Transform3D(Basis.from_scale(Vector3.ONE * 0.74), Vector3(0, 0.08, 0))
			var beam := vine(b, [Vector3(s * 0.12, 0.26, 0.0), Vector3(s * 0.42, 0.62, -0.2), Vector3(s * 0.86, 0.92, -0.22), Vector3(s * 1.02, 1.38, 0.0), Vector3(s * 0.86, 1.78, 0.14)], 0.075, 0.015, GOLD, AMBER, Color("7a3a08"), 0.024, 4, 6)
			for tine in [[5, Vector3(-0.1, 0.52, 0.3)], [9, Vector3(s * 0.34, 0.36, 0.12)], [11, Vector3(-s * 0.3, 0.46, 0.05)], [13, Vector3(s * 0.3, 0.3, 0.0)]]:
				var p: Vector3 = beam[tine[0]]
				spike(b, p, p + tine[1], 0.05, AMBER, CREAM, Color("7a3a08"), 0.022, 5)
			b.emit = 0.0
			for k in [6, 10, 14]:
				var p: Vector3 = beam[k]
				frond(b, rooted(Vector3(s, 0, 0.3).normalized(), p, 0.3), 0.26, 0.09, JADE, LIME, LINE)
			b.xf = Transform3D.IDENTITY)


## The elder dragon's head facing +Z: gold scales, ivory horns, a mane of flame leaves.
static func dragon() -> ArrayMesh:
	return mesh("grove_dragon", func(b: K.Builder):
		var gold := GOLD
		var deep := Color("d8641a")
		var line := Color("5a1808")
		for row in 2:
			for i in 11:
				var a := lerpf(-2.4, 2.4, i / 10.0)
				var out := Vector3(sin(a), cos(a), 0)
				var y := (out * 0.8 + Vector3(0, 0, -0.55 - 0.3 * row)).normalized()
				var z := Vector3(0, 0, 1).slide(y).normalized()
				frond(b, Transform3D(Basis(y.cross(z), y, z), out * 0.3 + Vector3(0, 0, -0.15 - 0.15 * row)), 0.95 + 0.25 * (i % 2), 0.2, Color("e0361c") if row else Color("ff7a1e"), GOLD, line, "leaf", 0.5 if i % 2 else -0.4, 0.3, 6)
		orb(b, Vector3(0, 0.02, 0), Vector3(0.42, 0.36, 0.46), gold.lerp(Color.WHITE, 0.25), deep, line, 0.032)
		var v0 := b.v.size()
		var ix0 := b.ix.size()
		b.tube([Vector3(0, 0.02, 0.2), Vector3(0, -0.02, 0.6), Vector3(0, 0.02, 0.95), Vector3(0, 0.0, 1.12)], [Vector2(0.32, 0.2), Vector2(0.24, 0.13), Vector2(0.24, 0.14), 0.04], 10, [[gold, deep]], Vector3.UP, false)
		b.tube([Vector3(0, -0.24, 0.1), Vector3(0, -0.42, 0.55), Vector3(0, -0.46, 0.9), Vector3(0, -0.45, 0.98)], [Vector2(0.28, 0.1), Vector2(0.2, 0.08), Vector2(0.16, 0.07), 0.02], 9, [[Color("c02a3a"), deep]], Vector3.UP, false)
		shell(b, v0, ix0, 0.032, line)
		for side in [-1.0, 1.0]:
			var s: float = side
			vine(b, [Vector3(s * 0.2, 0.28, 0.0), Vector3(s * 0.42, 0.7, -0.3), Vector3(s * 0.52, 1.0, -0.8), Vector3(s * 0.4, 1.4, -1.0)], 0.1, 0.01, CREAM, Color("e0a860"), line, 0.025, 4, 6)
			vine(b, [Vector3(s * 0.2, 0.0, 1.0), Vector3(s * 0.7, -0.15, 1.1), Vector3(s * 1.0, 0.25, 0.7), Vector3(s * 1.5, 0.2, 0.5)], 0.035, 0.008, GOLD, AMBER, line, 0.02, 4, 5)
			orb(b, Vector3(s * 0.12, 0.12, 1.0), Vector3(0.08, 0.07, 0.08), gold, deep, line, 0.015, 7, 5)
			for k in 3:
				spike(b, Vector3(s * 0.19, -0.05, 0.5 + 0.2 * k), Vector3(s * 0.19, -0.24, 0.52 + 0.2 * k), 0.04, Color.WHITE, Color.WHITE, line, 0.012, 4)
			b.emit = 1.0
			b.xf = Transform3D(Basis(Vector3.BACK, s * 0.5).scaled(Vector3(0.12, 0.065, 0.06)), Vector3(s * 0.25, 0.16, 0.4))
			b.ball(Vector3.ZERO, Vector3.ONE, Color("d8ffe8"), JADE, 8, 5)
			b.xf = Transform3D.IDENTITY
			b.emit = 0.0)


## Butterfly wings of petals, spread in XY facing +Z (about 3 m across): each beats on
## its weight.
static func wings() -> ArrayMesh:
	return mesh("grove_wings", func(b: K.Builder):
		for side in [-1.0, 1.0]:
			var s: float = side
			for w in [[0.55, 1.7, 0.62, ROSE, BLUSH], [1.12, 1.05, 0.36, Color("ff8a5a"), GOLD], [-0.45, 1.25, 0.46, Color("b04ae0"), BLUSH]]:
				var a: float = w[0]
				var y := Vector3(s * cos(a), sin(a), -0.18).normalized()
				var z := Vector3.BACK.slide(y).normalized()
				frond(b, Transform3D(Basis(y.cross(z), y, z), Vector3(s * 0.08, 0, 0)), w[1], w[2], w[3], w[4], PLUM, "petal", 0.0, 0.05, 9, 0.16)
				b.emit = 0.8
				b.ball(y * float(w[1]) * 0.66 + z * 0.06, Vector3(0.13, 0.13, 0.03) * float(w[1]), CREAM, GOLD, 8, 4)
				b.emit = 0.0)


## The world tree (5 m tall at scale 1): a buttressed trunk, a crown of heaped leaves, gold fruit.
static func tree() -> ArrayMesh:
	return mesh("grove_tree", func(b: K.Builder):
		var r := rng(9)
		vine(b, [Vector3(0, -0.2, 0), Vector3(0.12, 0.9, 0.05), Vector3(-0.1, 1.9, 0), Vector3(0.05, 2.9, 0)], 0.5, 0.3, BARK_HI, BARK, Color("2a1020"), 0.05, 5, 9)
		for i in 7:
			var out := ring_dir(i, 7)
			vine(b, [Vector3.UP * 0.7 + out * 0.2, out * 0.75 + Vector3.UP * 0.35, out * 1.5 + Vector3.UP * 0.12, out * 2.3 - Vector3.UP * 0.15], 0.24, 0.05, BARK_HI, BARK, Color("2a1020"), 0.045, 3, 6)
		for i in 4:
			var out := ring_dir(i + 0.3, 4)
			vine(b, [Vector3.UP * 2.0, out * 0.6 + Vector3.UP * 2.6, out * 1.3 + Vector3.UP * 3.0], 0.18, 0.08, BARK_HI, BARK, Color("2a1020"), 0.04, 3, 6)
		b.phase = 0.0
		for i in 15:
			var out := ring_dir(i * 1.0 + r.randf_range(-0.2, 0.2), 8)
			var d := 0.0 if i == 14 else (1.75 if i < 8 else 0.9)
			var p := out * d + Vector3.UP * (3.1 if i < 8 else 3.85) + Vector3.UP * r.randf_range(-0.15, 0.2)
			var s := r.randf_range(0.72, 0.92) if i < 14 else 0.8
			if i == 14: p = Vector3.UP * 4.35
			foot(b, p, 0.1 + 0.012 * i)
			orb(b, p, Vector3(s, s * 0.82, s), JADE.lerp(LIME, 0.35 + 0.3 * r.randf()), PINE, LINE, 0.055, 10, 7)
		b.emit = 0.6
		for i in 12:
			var out := ring_dir(i + r.randf_range(-0.3, 0.3), 12)
			var p := out * r.randf_range(1.6, 2.45) + Vector3.UP * r.randf_range(2.35, 3.3)
			foot(b, p, 0.2 + 0.01 * i)
			orb(b, p, Vector3(0.17, 0.2, 0.17), CREAM, GOLD, Color("7a3a08"), 0.03, 8, 5)
		b.emit = 0.0
		foot(b, Vector3.ZERO))


## A small lick of leaves and a star where any of the grove's spells lands.
static func hit(parent: Node3D, skill: Dictionary, at: Vector3, size := 1.0, gap := 60, most := 4, tones := MIXED, key := "mixed") -> void:
	if not M.contact_ok(String(skill.id), gap, most if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.55, "Hit")
	if art == null:
		return
	var face := Vector3(-0.35, yaw_to_eye(art), fposmod(at.x * 7.0 + at.z * 3.0, 1.0))
	toon(art, pow_star("grove", CREAM, GOLD, Color("9a3a10")), eye(art) * 0.5, 0.85 * size, face, 0.2, {"pop": 0.07, "decay": 0.55})
	throw(art, flurry("grove_hit_" + key, tones, 9, 4.5, 3.4, 0.36), Vector3.ZERO, size, 0.55, {"gravity": 7.0})
	M.show(art)


# ---------------------------------------------------------------------------
# Whips, links, rains and wreaths
# ---------------------------------------------------------------------------
## A whip of vine along +Z (0..1 of the way, metres across), snapping sideways by
## [param bend], leaves along it and a blade of leaf at its tip.
static func whip(bend: float) -> ArrayMesh:
	return mesh("grove_whip_%d" % int(bend * 10), func(b: K.Builder):
		var path := vine(b, [Vector3(0, 0, 0), Vector3(bend * 0.8, 0.5, 0.25), Vector3(bend, 0.35, 0.5), Vector3(-bend * 0.35, 0.25, 0.78), Vector3(0, 0, 1.0)], 0.055, 0.04, LIME, JADE, LINE, 0.028, 5, 6, 0.0, 1.0, 0.02)
		for k in range(3, path.size() - 2, 2):
			var p: Vector3 = path[k]
			b.phase = float(k) / path.size()
			foot(b, p)
			var s := 1.0 if k % 4 == 1 else -1.0
			frond(b, Transform3D(Basis(Vector3(0, 0, 0.14), Vector3(s, 0.45, 0.03).normalized(), Vector3(0, 1, 0)), p), 0.42, 0.15 if k % 3 else 0.12, PINE, JADE, LINE)
		b.phase = 0.96
		foot(b, Vector3(0, 0, 0.97))
		for s in [-1.0, 1.0]:
			frond(b, Transform3D(Basis(Vector3(1, s, 0).normalized(), Vector3(0, 0, 0.15), Vector3(-s, 1, 0).normalized()), Vector3(0, 0, 0.9)), 1.0, 0.26, ROSE, CREAM, PLUM, "blade")
		b.phase = 0.0
		foot(b, Vector3.ZERO))


## A thick bramble bridge along +Z (0..1), arching, thorned, roses in bloom on it.
static func bramble_link() -> ArrayMesh:
	return mesh("grove_link", func(b: K.Builder):
		for strand in 2:
			var s := 1.0 if strand == 0 else -1.0
			var path := vine(b, [Vector3.ZERO, Vector3(s * 0.32, 0.5, 0.22), Vector3(-s * 0.3, 0.85, 0.5), Vector3(s * 0.3, 0.5, 0.78), Vector3(0, 0, 1.0)], 0.1, 0.08, JADE, PINE, LINE, 0.032, 5, 6)
			for k in range(2, path.size() - 1, 2):
				var p: Vector3 = path[k]
				b.phase = float(k) / path.size()
				foot(b, p)
				var d := Vector3(sin(k * 2.3), cos(k * 1.7) + 0.3, 0).normalized()
				spike(b, p, p + d * 0.34, 0.07, GOLD, CREAM, Color("7a3a08"), 0.022, 4)
		b.phase = 0.5
		var hub := Vector3(0, 0.86, 0.5)
		foot(b, hub)
		for ring in 2:
			for i in 6 - ring:
				var out := ring_dir(i + 0.5 * ring, 6 - ring)
				var x := rooted(out, hub, 0.25 + 0.6 * ring)
				x.basis = Basis.from_scale(Vector3(1, 1, 0.16)) * x.basis
				frond(b, x, 0.5 - 0.14 * ring, 0.22 - 0.05 * ring, ROSE, BLUSH, PLUM, "petal", 0.6, 0.2, 5)
		b.phase = 0.0
		foot(b, Vector3.ZERO))


## Rose-thorn spears planted over a disc of [param radius] (metres), leaning a little:
## with a fall they come down one after another within [param over] seconds.
static func spear_rain(radius: float, count: int, over: float) -> ArrayMesh:
	return mesh("grove_rain_%d_%d" % [int(radius * 10), count], func(b: K.Builder):
		var r := rng(31)
		for i in count:
			var a := i * 2.39996
			var d := (radius - 0.5) * sqrt((i + 0.7) / count)
			var at := Vector3(sin(a) * d, 0, cos(a) * d)
			var lean := Basis(Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)).normalized(), r.randf_range(0.05, 0.3))
			var s := r.randf_range(0.85, 1.15)
			foot(b, at, over * fposmod(i * 0.618, 1.0))
			var tip := lean * Vector3(0, -0.25, 0) * s
			var neck := lean * Vector3(0, 0.75, 0) * s
			var top := lean * Vector3(0, 1.7, 0) * s
			spike(b, at + neck, at + tip, 0.19 * s, ROSE, CREAM, PLUM, 0.03, 6)
			var v0 := b.v.size()
			var ix0 := b.ix.size()
			b.tube([at + neck, at + top], [0.075 * s, 0.045 * s], 5, [PINE, JADE], Vector3.UP, false)
			shell(b, v0, ix0, 0.025, LINE)
			for k in 3:
				frond(b, rooted(lean * ring_dir(k + 0.3 * i, 3), at + neck.lerp(top, 0.35 + 0.3 * k), 0.8), 0.55, 0.17, PINE, LIME, LINE, "leaf", 0.3, 0.25, 4)
		foot(b, Vector3.ZERO))


## Golden fruit over a disc of [param radius] (metres), landing within [param over] s.
static func fruit_rain(radius: float, count: int, over: float) -> ArrayMesh:
	return mesh("grove_fruit_%d_%d" % [int(radius * 10), count], func(b: K.Builder):
		for i in count:
			var a := i * 2.39996 + 0.5
			var d := (radius - 0.8) * sqrt((i + 0.8) / count)
			var at := Vector3(sin(a) * d, 0.35, cos(a) * d)
			foot(b, at, over * fposmod(i * 0.618, 1.0))
			b.emit = 0.35
			orb(b, at, Vector3(0.36, 0.4, 0.36), CREAM, GOLD, Color("8a3a08"), 0.045, 10, 7)
			b.emit = 0.0
			for k in 2:
				frond(b, rooted(ring_dir(k + 0.2 * i, 2), at + Vector3.UP * 0.36, 0.5), 0.45, 0.14, JADE, LIME, LINE, "leaf", -0.5, 0.25, 4)
		foot(b, Vector3.ZERO))


## Flowers open flat over a disc of [param radius] (metres).
static func meadow(radius: float, count: int, spread := 0.5) -> ArrayMesh:
	return mesh("grove_meadow_%d_%d" % [int(radius * 10), count], func(b: K.Builder):
		var r := rng(3)
		for i in count:
			var a := i * 2.39996 + 0.5
			var d := (radius - 0.6) * sqrt((i + 0.8) / count)
			var at := Vector3(sin(a) * d, 0.06, cos(a) * d)
			var tone: Array = PETALS[i % 3]
			foot(b, at, 0.1 * fposmod(i * 0.618, 1.0))
			var s := spread * r.randf_range(1.0, 1.5)
			for k in 6:
				frond(b, rooted(ring_dir(k + 0.2 * i, 6), at, 0.25), s, s * 0.34, tone[0], tone[1], tone[2], "petal", 0.5, 0.25, 4)
			b.emit = 0.6
			b.ball(at + Vector3.UP * 0.1, Vector3(0.16, 0.12, 0.16) * s * 1.6, CREAM, GOLD, 7, 4)
			b.emit = 0.0
		foot(b, Vector3.ZERO))


## A ring of mushrooms over a disc of [param radius] (metres).
static func mushrooms(radius: float) -> ArrayMesh:
	return mesh("grove_mushrooms_%d" % int(radius * 10), func(b: K.Builder):
		var caps := [[Color("ff4a5e"), Color("b81848")], [Color("b45cff"), Color("6a24b8")], [Color("ff9a3a"), Color("c84a18")]]
		for i in 15:
			var inner := i >= 10
			var out := ring_dir(i + (0.5 if inner else 0.0), 5 if inner else 10)
			var at := out * radius * (0.5 if inner else 0.86)
			foot(b, at, 0.0 if inner else 0.05 + 0.006 * i)
			var cap: Array = caps[i % 3]
			mushroom(b, at, 0.62 if inner else (1.35 if i % 2 == 0 else 0.95), cap[0], cap[1], Color("3a1038"))
		foot(b, Vector3.ZERO))


## Slabs of mossy rock heaved up round a disc of [param radius] (metres), gold crystals
## in the cracks between them.
static func slabs(radius: float) -> ArrayMesh:
	return mesh("grove_slabs_%d" % int(radius * 10), func(b: K.Builder):
		var r := rng(12)
		for i in 21:
			var inner := i >= 13
			var out := ring_dir(i + r.randf_range(-0.15, 0.15), 8 if inner else 13)
			var at := out * radius * (0.52 if inner else 0.88)
			var tall := (1.0 if inner else 1.9) * r.randf_range(0.75, 1.1)
			foot(b, at - Vector3.UP * 0.1, 0.0 if inner else 0.05)
			var up := (Vector3.UP + out * r.randf_range(0.08, 0.3)).normalized()
			var side := Vector3(out.z, 0, -out.x)
			var face := side.cross(up).normalized()
			b.xf = Transform3D(Basis(side, up, face), at - up * 0.25)
			var w := tall * r.randf_range(0.42, 0.6)
			var v0 := b.v.size()
			var ix0 := b.ix.size()
			b.tube([Vector3.ZERO, Vector3(0.04, tall * 0.72, 0), Vector3(-0.05, tall, 0)], [Vector2(w * 0.52, w * 0.44), Vector2(w * 0.44, w * 0.36), Vector2(w * 0.18, w * 0.16)], 6, [Color("4a6a88"), Color("9cc4cc"), Color("d4f0dc")], Vector3.BACK, true, true)
			shell(b, v0, ix0, 0.045, Color("122038"), true)
			b.xf = Transform3D.IDENTITY
			for k in 2:
				frond(b, rooted(out.rotated(Vector3.UP, k * 2.0 - 1.0), at + up * tall * 0.62, 0.5), 0.45, 0.16, JADE, LIME, LINE, "leaf", -0.6, 0.25, 4)
			if i % 2 == 0:
				b.emit = 0.45
				var c := at + side * w * 0.8
				solid_gem(b, c + up * 0.35, Vector3(0.14, 0.6, 0.14) * (0.7 if inner else 1.0), GOLD, CREAM, Color("8a3a08"), 0.03, 5)
				b.emit = 0.0
		foot(b, Vector3.ZERO))


## Splinters of rock and leaf thrown up.
static func rubble() -> ArrayMesh:
	return mesh("grove_rubble", func(b: K.Builder):
		var r := rng(44)
		for i in 18:
			var out := ring_dir(i + r.randf_range(-0.4, 0.4), 18)
			b.piece(out * r.randf_range(0.6, 2.6), out * r.randf_range(1.5, 4.5) + Vector3.UP * r.randf_range(5.0, 10.0), r.randf_range(0.0, 0.08), r.randf_range(4.0, 9.0), Basis(Vector3(1, 0.3, 0.2).normalized(), r.randf() * TAU))
			var s := r.randf_range(0.14, 0.3)
			solid_gem(b, Vector3.ZERO, Vector3(s, s * 1.2, s * 0.8), Color("4a7088"), Color("a8d8c8"), Color("122038"), 0.03, 4)
		b.xf = Transform3D.IDENTITY)


## A laurel crown (radius 1), its leaves sweeping round and up.
static func laurel(tones := LEAVES, key := "leaf") -> ArrayMesh:
	return mesh("grove_laurel_" + key, func(b: K.Builder):
		for i in 16:
			var out := ring_dir(i, 16)
			var along := (Vector3(out.z, 0, -out.x) + out * 0.25 + Vector3.UP * (0.6 if i % 2 else 0.2)).normalized()
			var z := (out + Vector3.UP * 0.3).slide(along).normalized()
			var tone: Array = tones[i % tones.size()]
			foot(b, out, 0.01 * i)
			frond(b, Transform3D(Basis(along.cross(z), along, z), out * 0.92), 0.62, 0.17, tone[0], tone[1], tone[2], "leaf", 0.4)
		foot(b, Vector3.ZERO)
		b.emit = 0.6
		for i in 4:
			orb(b, ring_dir(i, 4) * 1.02 + Vector3.UP * 0.06, Vector3.ONE * 0.1, CREAM, GOLD, Color("8a3a08"), 0.022, 7, 5)
		b.emit = 0.0)


## A glory of golden leaves standing behind the blessed (XY, radius 1 to 1.6, facing +Z).
static func mandorla() -> ArrayMesh:
	return mesh("grove_mandorla", func(b: K.Builder):
		for ring in 2:
			var n := 17
			for i in n:
				var a := lerpf(-2.25, 2.25, float(i) / (n - 1)) + 0.13 * ring
				if ring == 1 and i == n - 1: break
				var y := Vector3(sin(a), cos(a), 0)
				foot(b, y * 0.9, 0.012 * absf(i - 8.0))
				var tone := [AMBER, GOLD] if ring == 0 else [JADE, LIME]
				frond(b, Transform3D(Basis(y.cross(Vector3.BACK), y, Vector3.BACK), y * 0.98 + Vector3(0, 0, -0.06 * ring)), 0.62 if ring == 0 else 0.85, 0.15, tone[0], tone[1], Color("7a3a08") if ring == 0 else LINE)
		foot(b, Vector3.ZERO)
		b.emit = 0.4
		var pts := []
		for i in 13:
			var a := lerpf(-2.3, 2.3, i / 12.0)
			pts.append(Vector3(sin(a), cos(a), 0) * 0.95)
		vine(b, pts, 0.05, 0.05, CREAM, GOLD, Color("7a3a08"), 0.022, 3, 6)
		b.emit = 0.0
		b.phase = 0.0)


## Plump hearts and little butterflies floating up round the caster (burst, no gravity).
static func hearts() -> ArrayMesh:
	return mesh("grove_hearts", func(b: K.Builder):
		var r := rng(8)
		for i in 9:
			var out := ring_dir(i + r.randf_range(-0.2, 0.2), 9)
			var s := r.randf_range(0.17, 0.27)
			b.piece(out * r.randf_range(0.7, 1.3) + Vector3.UP * r.randf_range(0.1, 0.7), out * 0.4 + Vector3.UP * r.randf_range(1.8, 3.4), r.randf_range(0.0, 0.25), 0.0, Basis(Vector3.UP, 0.42 + r.randf_range(-0.5, 0.5)).scaled(Vector3.ONE * s))
			for pass_ in 2:
				var g := 1.2 if pass_ == 0 else 0.95
				var pts := [Vector3(0, 0.1, 0.05 * pass_)]
				for j in 21:
					var a := TAU * j / 20.0
					pts.append(Vector3(0.0625 * 16.0 * pow(sin(a), 3), 0.0625 * (13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a)), 0) * g + Vector3(0, 0, 0.05 * pass_))
				b.emit = 1.0
				var low := PLUM if pass_ == 0 else ROSE
				b.fan(pts, low.lerp(BLUSH, 0.3 * pass_), low)
				b.fan(pts.map(func(p: Vector3): return Vector3(p.x, p.y, -p.z)), low.lerp(BLUSH, 0.3 * pass_), low)
			b.emit = 0.0
		b.xf = Transform3D.IDENTITY)


static func butterflies() -> ArrayMesh:
	return mesh("grove_butterflies", func(b: K.Builder):
		var r := rng(18)
		for i in 10:
			var out := ring_dir(i + r.randf_range(-0.2, 0.2), 10)
			var s := r.randf_range(0.3, 0.45)
			b.piece(out * r.randf_range(0.9, 1.7) + Vector3.UP * r.randf_range(0.2, 0.8), out * r.randf_range(0.4, 1.2) + Vector3.UP * r.randf_range(1.6, 3.2), r.randf_range(0.0, 0.2), r.randf_range(-1.2, 1.2), Basis.from_euler(Vector3(-0.5, 0.42 + r.randf_range(-0.8, 0.8), 0)).scaled(Vector3.ONE * s))
			var tone: Array = [[Color("ff8a5a"), GOLD], [ROSE, BLUSH], [Color("8a5aff"), Color("d8c4ff")]][i % 3]
			for side in [-1.0, 1.0]:
				for w in [[0.5, 1.0, 0.36], [-0.5, 0.75, 0.28]]:
					var y := Vector3(side * cos(w[0]), sin(w[0]), 0.35).normalized()
					var z := Vector3.BACK.slide(y).normalized()
					frond(b, Transform3D(Basis(y.cross(z), y, z), Vector3.ZERO), w[1], w[2], tone[0], tone[1], PLUM, "petal", 0.0, 0.05, 4)
		b.xf = Transform3D.IDENTITY)


## Three claw rakes torn into the ground along +Z (radius 1), a beast's seal.
static func rake(tone := GOLD, line := LINE, key := "gold") -> ArrayMesh:
	return flat_mesh("grove_rake_" + key, func(b: K.Builder):
		for i in 4:
			var x := (i - 1.5) * 0.42
			var top := 0.95 - 0.2 * absf(i - 1.5)
			frond(b, Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.UP).rotated(Vector3.UP, -x * 0.25), Vector3(x, 0.02, -top)), top * 2.0, 0.15, tone, CREAM, line, "round", 0.0, 0.0, 8, 0.45))


# ---------------------------------------------------------------------------
# The great summons' gates (XY, facing +Z)
# ---------------------------------------------------------------------------
## The hunters' moon (radius 1): a fat crescent of frost silver round a night disc.
static func moon() -> ArrayMesh:
	return mesh("grove_moon", func(b: K.Builder):
		b.emit = 0.55
		var disc := [Vector3(0, 0, -0.05)]
		for i in 33:
			var a := TAU * i / 32.0
			disc.append(Vector3(sin(a), cos(a), 0) * 1.05 + Vector3(0, 0, -0.05))
		b.fan(disc, Color("4a68c8"), NAVY)
		b.emit = 0.9
		var base := b.v.size()
		for i in 33:
			var a := lerpf(PI * 0.06, PI * 1.62, i / 32.0) + 0.6
			var f := sin(PI * i / 32.0)
			for r in [1.0, 0.98 - 0.42 * f]:
				b.pt(Vector3(sin(a), cos(a), 0) * float(r), Vector3.BACK, Color.WHITE if r < 1.0 else FROST, Vector2(i / 32.0, r))
		for i in 32:
			var a := base + i * 2
			b.tri(a, a + 1, a + 3); b.tri(a, a + 3, a + 2)
		b.emit = 0.0)


## A dragon wing's pair spread wide (XY, about 6 m across): gold bones, ember webs.
static func dragon_wings() -> ArrayMesh:
	return mesh("grove_dragon_wings", func(b: K.Builder):
		var line := Color("5a1808")
		for side in [-1.0, 1.0]:
			var s: float = side
			var wrist := Vector3(s * 1.35, 1.25, 0)
			var tips := [Vector3(s * 3.1, 1.75, -0.2), Vector3(s * 3.0, 0.55, -0.1), Vector3(s * 2.3, -0.45, 0), Vector3(s * 1.2, -0.75, 0.05), Vector3(s * 0.15, -0.4, 0.1)]
			for i in 4:
				var a: Vector3 = tips[i]
				var z: Vector3 = tips[i + 1]
				var sag := (a + z) * 0.5
				sag = sag.lerp(wrist, 0.26)
				var root := wrist if i < 3 else Vector3(s * 0.2, 0.1, 0)
				var hot := Color("f0541e")
				var deep := Color("b8203a")
				for q in [[wrist, a, sag], [wrist, sag, z], [wrist, z, root]]:
					var base := b.v.size()
					b.pt(q[0], Vector3(0, 0.4, 0.9), GOLD); b.pt(q[1], Vector3(0, 0.4, 0.9), hot); b.pt(q[2], Vector3(0, 0.4, 0.9), deep)
					b.tri(base, base + 1, base + 2)
				vine(b, [a + Vector3(0, 0, 0.02), sag + Vector3(0, 0, 0.02), z + Vector3(0, 0, 0.02)], 0.03, 0.03, line, line, line, 0.008, 3, 4)
			for i in 4:
				vine(b, [wrist, wrist.lerp(tips[i], 0.5) + Vector3(0, 0.12, 0.05), tips[i]], 0.075, 0.02, GOLD, AMBER, line, 0.03, 3, 5)
			vine(b, [Vector3(s * 0.15, -0.1, 0.05), Vector3(s * 0.75, 0.45, 0.1), wrist], 0.13, 0.09, GOLD, AMBER, line, 0.035, 3, 6)
			spike(b, wrist, wrist + Vector3(s * 0.05, 0.5, 0.1), 0.08, CREAM, Color.WHITE, line, 0.025, 5)
		b.phase = 0.0)


## The beast's golden mask, horned and tusked, facing +Z (about 2 m).
static func beast() -> ArrayMesh:
	return mesh("grove_beast", func(b: K.Builder):
		var line := Color("2a1020")
		for i in 13:
			var a := lerpf(-2.6, 2.6, i / 12.0)
			var y := (Vector3(sin(a), cos(a), 0) + Vector3(0, 0, -0.4)).normalized()
			var z := Vector3(0, 0, 1).slide(y).normalized()
			frond(b, Transform3D(Basis(y.cross(z), y, z), Vector3(sin(a), cos(a), 0) * 0.4 + Vector3(0, 0, -0.15)), 0.75 + 0.2 * (i % 2), 0.2, PINE if i % 2 else BARK, LIME if i % 2 else BARK_HI, line, "leaf", -0.3)
		orb(b, Vector3.ZERO, Vector3(0.52, 0.56, 0.4), BARK_HI, BARK, line, 0.035)
		orb(b, Vector3(0, -0.22, 0.32), Vector3(0.33, 0.25, 0.28), Color("d89a70"), BARK_HI, line, 0.03)
		orb(b, Vector3(0, -0.1, 0.56), Vector3(0.13, 0.08, 0.08), line, line, line, 0.01, 7, 5)
		for side in [-1.0, 1.0]:
			var s: float = side
			vine(b, [Vector3(s * 0.38, 0.3, 0.05), Vector3(s * 0.85, 0.45, 0.1), Vector3(s * 1.1, 0.85, 0.2), Vector3(s * 0.85, 1.2, 0.35)], 0.15, 0.015, CREAM, AMBER, line, 0.035, 4, 7)
			spike(b, Vector3(s * 0.2, -0.34, 0.5), Vector3(s * 0.28, 0.02, 0.68), 0.065, CREAM, Color.WHITE, line, 0.025, 5)
			frond(b, Transform3D(Basis(Vector3(0, 0, -s), Vector3(s * 0.8, 0.55, 0).normalized(), Vector3(-s * 0.55, 0.8, 0)), Vector3(s * 0.05, 0.12, 0.4)), 0.42, 0.09, GOLD, GOLD, line, "blade")
			b.emit = 1.0
			b.xf = Transform3D(Basis(Vector3.BACK, s * 0.4).scaled(Vector3(0.12, 0.06, 0.05)), Vector3(s * 0.22, 0.1, 0.38))
			b.ball(Vector3.ZERO, Vector3.ONE, Color("fff0a0"), LIME, 8, 5)
			b.xf = Transform3D.IDENTITY
			b.emit = 0.0
		b.emit = 0.4
		solid_gem(b, Vector3(0, 0.36, 0.36), Vector3(0.1, 0.18, 0.07), JADE, LIME, line, 0.022)
		b.emit = 0.0)


## The Summoner's basic attack, three throws in turn: a thorn spear, a rose, a sunflower, each
## on its own painted stroke and scattering its petals where it lands.
static func basic(parent: Node3D, from: Vector3, to: Vector3, seconds: float, combo: int) -> void:
	var look := posmod(combo, 3)
	var art := beat(parent, {"id": "summoner_basic"}, from, seconds + 0.46, "Flight")
	if art == null:
		return
	var way := lay(from, to)
	var go := {"travel": to - from, "decay": 0.97, "pop": 0.0}
	if look == 0:
		toon(art, spear(), Vector3.ZERO, 0.95, way[0], seconds, go)
	else:
		var face := Vector3(0.95, yaw_to_eye(art), 0)
		toon(art, rose() if look == 1 else sunflower(), Vector3.ZERO, 0.62, face, seconds, go)
	ink(art, dash("shot"), [VINE_INK, ROSE_INK, GOLD_INK][look], Vector3.ZERO, Vector3(0.42, 0.42, way[1]), way[0], seconds + 0.2, {"draw": seconds, "hold": 0.03, "wipe": seconds + 0.1})
	throw(art, flurry("basic%d" % look, [LEAVES, PETALS, [[AMBER, GOLD, BARK], [GOLD, CREAM, BARK], [PINE, JADE, LINE]]][look], 10, 6.0, 4.0, 0.6), to - from + eye(art) * 0.6, 1.0, 0.45, {"delay": seconds, "gravity": 8.0})
	M.show(art)
