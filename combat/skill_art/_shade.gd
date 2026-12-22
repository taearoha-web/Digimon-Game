extends "res://combat/skill_art/_arcana.gd"
## The Assassin's language: night steel. Daggers of cold violet steel with a dark ink edge,
## cuts painted in one stroke, crimson only where blood is meant, and the hooded Shade who
## stands behind it all. Black never lies as a cloud: it is always a shape with bright eyes.
const INKED := Color("150a2c")
const NIGHT := Color("2c1a5e")
const VIOLET := Color("7a3df0")
const LILAC := Color("cdb4ff")
const MOONLIT := Color("f4eeff")
const STEEL := Color("8a90d8")
const CRIMSON := Color("ff2350")
const WINE := Color("8a0a38")
const BLOOD := Color("33051c")
const BLUSH := Color("ffb0c4")
const GOLD := Color("ffcf4a")
const VENOM := Color("6fe01e")
const TOXIC := Color("d8ff6a")
const MOSS := Color("0f7a3c")
const BOG := Color("06301e")
const NIGHTS := [[NIGHT, VIOLET, INKED], [VIOLET, LILAC, INKED]]
const PETALS := [[WINE, CRIMSON, BLOOD], [CRIMSON, BLUSH, BLOOD], [NIGHT, VIOLET, INKED]]
const CUT := {"c_core": Color.WHITE, "c_body": Color("9a5cff"), "c_edge": INKED, "core": 0.34, "ink": 0.14, "brush": 0.55}
const RED_CUT := {"c_core": Color("fff0f2"), "c_body": CRIMSON, "c_edge": BLOOD, "core": 0.3, "ink": 0.14, "brush": 0.55}
const VENOM_CUT := {"c_core": Color("fbffe0"), "c_body": VENOM, "c_edge": BOG, "core": 0.32, "ink": 0.14, "brush": 0.6}
const STREAK := {"c_core": LILAC, "c_body": VIOLET, "c_edge": INKED, "beam": 1.0, "core": 0.3, "ink": 0.2, "brush": 1.0}
const RED_STREAK := {"c_core": BLUSH, "c_body": CRIMSON, "c_edge": BLOOD, "beam": 1.0, "core": 0.3, "ink": 0.2, "brush": 1.0}


## A dagger along +Y in [param xf]: the point at [param size], the guard at the origin.
static func dagger(b: K.Builder, xf: Transform3D, size := 1.0, red := false) -> void:
	var before := b.xf
	b.xf = before * xf * Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3.ZERO)
	var line := BLOOD if red else INKED
	var dark := WINE if red else Color("6a5cd0")
	var lit := Color("ffd0da") if red else MOONLIT
	var heart := CRIMSON if red else VIOLET
	# The blade: two broad faces, one lit, one dark, round a fuller of colour.
	var v0 := b.v.size()
	var ix0 := b.ix.size()
	var rows := [[0.02, 0.1], [0.12, 0.135], [0.45, 0.11], [0.8, 0.085], [1.0, 0.0]]
	for face in 2:
		var s := 1.0 if face == 0 else -1.0
		for side in 2:
			var t := 1.0 if side == 0 else -1.0
			var base := b.v.size()
			var col := lit if side == 0 else dark
			var n := Vector3(t * 0.6, 0, s * 0.8)
			for row in rows:
				b.pt(Vector3(0, row[0], s * 0.04 * (1.0 if row[1] > 0.0 else 0.0)), n, col.lerp(heart, 0.35))
				b.pt(Vector3(t * float(row[1]), row[0], 0), n, col)
			for k in rows.size() - 1:
				var a := base + k * 2
				if t * s > 0.0:
					b.tri(a, a + 1, a + 3); b.tri(a, a + 3, a + 2)
				else:
					b.tri(a, a + 3, a + 1); b.tri(a, a + 2, a + 3)
	shell(b, v0, ix0, 0.028, line, true)
	# Guard, grip and pommel.
	for t in [-1.0, 1.0]:
		spike(b, Vector3(0, 0, 0), Vector3(t * 0.24, 0.1, 0), 0.05, GOLD, Color("fff0b0"), line, 0.02, 5)
	v0 = b.v.size()
	ix0 = b.ix.size()
	b.tube([Vector3.ZERO, Vector3(0, -0.3, 0)], [0.042, 0.036], 6, [heart, NIGHT if not red else WINE], Vector3.BACK, false)
	shell(b, v0, ix0, 0.02, line)
	b.emit = 0.6
	solid_gem(b, Vector3(0, -0.34, 0), Vector3.ONE * 0.06, heart, lit, line, 0.016)
	solid_gem(b, Vector3(0, 0.0, 0), Vector3(0.05, 0.06, 0.07), heart, lit, line, 0.014)
	b.emit = 0.0
	b.xf = before


## One dagger flying along +Z, its point at the origin.
static func knife(red := false) -> ArrayMesh:
	return mesh("shade_knife%d" % int(red), func(b: K.Builder):
		dagger(b, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, -1.0)), 1.0, red))


## [param count] daggers in a hand fan (XY, spread [param wide] radians, points out, radius 1).
static func hand_fan(count := 7, wide := 2.2, red := false, inner := 0.42) -> ArrayMesh:
	return mesh("shade_fan_%d_%d_%d" % [count, int(wide * 10), int(red)], func(b: K.Builder):
		for i in count:
			var a := lerpf(wide * 0.5, -wide * 0.5, float(i) / maxf(count - 1, 1))
			var d := Vector3(-sin(a), cos(a), 0)
			foot(b, Vector3.ZERO, 0.02 * absf(i - (count - 1) * 0.5))
			dagger(b, Transform3D(Basis(Vector3.BACK, a), d * inner + Vector3(0, 0, 0.012 * i)), 1.0 - inner + 0.18, red)
		foot(b, Vector3.ZERO))


## Daggers standing in a ring of [param radius] metres. [param mode]: "out" flat, points
## outwards; "chase" flat, one after another; "up" standing on the ground; "in" leaning
## over the middle.
static func ring(count: int, radius: float, size: float, mode := "out", red := false, spread := 0.0) -> ArrayMesh:
	return mesh("shade_ring_%d_%d_%d_%s_%d_%d" % [count, int(radius * 10), int(size * 10), mode, int(red), int(spread * 10)], func(b: K.Builder):
		var r := rng(count)
		for i in count:
			var out := ring_dir(i, count)
			var side := Vector3(out.z, 0, -out.x)
			var at := out * (radius - spread * (i % 2))
			var s := size * (1.0 if spread == 0.0 else r.randf_range(0.8, 1.15))
			var y := out
			var z := Vector3.UP
			match mode:
				"chase": y = (side + out * 0.25).normalized()
				"up":
					y = (Vector3.UP + out * 0.18 + side * r.randf_range(-0.1, 0.1)).normalized()
					z = out.slide(y).normalized()
				"in":
					y = (-out * 0.55 - Vector3.UP).normalized()
					z = out.slide(y).normalized()
			foot(b, at, 0.05 * fposmod(i * 0.38, 1.0))
			dagger(b, Transform3D(Basis(y.cross(z), y, z), at + (y * s * 0.25 if mode == "up" else Vector3.ZERO)), s, red)
		foot(b, Vector3.ZERO))


## The Shade: a hooded head over a ragged cloak, eyes alight, two blades crossed before it
## (XY, facing +Z, about 2.6 m tall, its chest at the origin).
static func shade(crowned := false) -> ArrayMesh:
	return mesh("shade_lord%d" % int(crowned), func(b: K.Builder):
		var eye := CRIMSON if crowned else Color("ff5ad0")
		for row in 2:
			for i in 9:
				var a := lerpf(-1.75, 1.75, i / 8.0)
				var y := Vector3(sin(a) * 1.0, -cos(a) * 0.9 - 0.15, -0.12).normalized()
				var z := Vector3.BACK.slide(y).normalized()
				frond(b, Transform3D(Basis(y.cross(z), y, z), Vector3(sin(a) * 0.3, 0.35 - 0.1 * row, -0.2 + 0.12 * row)), 1.55 - 0.35 * row - 0.2 * (i % 2), 0.3, VIOLET if row else Color("5a2ac8"), NIGHT, INKED, "leaf", 0.25 * (1 if i % 2 else -1), 0.25, 6, 0.14)
		# The hood: a pointed cowl round a dark face.
		orb(b, Vector3(0, 0.72, -0.1), Vector3(0.52, 0.56, 0.42), VIOLET, NIGHT, INKED, 0.04)
		spike(b, Vector3(0, 1.0, -0.1), Vector3(0, 1.55, -0.4), 0.36, VIOLET, LILAC, INKED, 0.035, 7)
		orb(b, Vector3(0, 0.66, 0.12), Vector3(0.4, 0.42, 0.26), INKED, INKED, LILAC, 0.035)
		for side in [-1.0, 1.0]:
			var s: float = side
			b.emit = 1.0
			frond(b, Transform3D(Basis(Vector3(0, 0, -s), Vector3(s * 0.93, 0.36, 0.0), Vector3(-s * 0.36, 0.93, 0)).rotated(Vector3.RIGHT, 0.0), Vector3(s * 0.06, 0.62, 0.4)), 0.28, 0.0, eye, eye, eye, "leaf")
			var base := b.v.size()
			for p in [Vector3(0.05, 0.64, 0.4), Vector3(0.2, 0.68, 0.38), Vector3(0.33, 0.84, 0.32), Vector3(0.16, 0.79, 0.38)]:
				b.pt(Vector3(p.x * s, p.y, p.z), Vector3.BACK, eye.lerp(Color.WHITE, 0.6 if p.x < 0.1 else 0.1))
			b.tri(base, base + 1, base + 2); b.tri(base, base + 2, base + 3)
			b.emit = 0.0
			dagger(b, Transform3D(Basis(Vector3.BACK, s * 0.85), Vector3(s * 0.42, -0.35, 0.42 + 0.06 * s)), 1.35, crowned)
		if crowned:
			for i in 7:
				var a := lerpf(-1.25, 1.25, i / 6.0)
				var d := Vector3(sin(a), 0, cos(a))
				spike(b, d * 0.46 + Vector3(0, 0.98, -0.1), d * 0.6 + Vector3(0, 1.45 + 0.22 * (1.0 - absf(a)), -0.12), 0.09, GOLD, Color("fff0b0"), Color("6a2a08"), 0.025, 4))


## The shadow that lunges in the Assassin's place: hood, streaming cloak, two blades out
## along +Z (about 2 m long, its blades' points at the origin).
static func phantom(red := false) -> ArrayMesh:
	return mesh("shade_phantom%d" % int(red), func(b: K.Builder):
		var eye := CRIMSON
		for i in 7:
			var a := lerpf(-1.6, 1.6, i / 6.0)
			var y := Vector3(sin(a) * 0.35, cos(a) * 0.22 - 0.05, -1.0).normalized()
			var z := Vector3(sin(a), cos(a), 0).slide(y).normalized()
			frond(b, Transform3D(Basis(y.cross(z), y, z), Vector3(sin(a) * 0.14, cos(a) * 0.12, -1.0)), 1.45 - 0.3 * (i % 2), 0.24, VIOLET, NIGHT, INKED, "fang", 0.3 if i % 2 else -0.2, 0.2, 5, 0.16)
		orb(b, Vector3(0, 0.12, -0.9), Vector3(0.28, 0.28, 0.32), VIOLET, NIGHT, INKED, 0.032)
		spike(b, Vector3(0, 0.25, -1.0), Vector3(0, 0.45, -1.5), 0.2, VIOLET, LILAC, INKED, 0.03, 6)
		for side in [-1.0, 1.0]:
			b.emit = 1.0
			orb(b, Vector3(side * 0.12, 0.13, -0.62), Vector3(0.06, 0.035, 0.05), Color.WHITE, eye, eye, 0.01, 6, 4)
			b.emit = 0.0
			dagger(b, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * 0.3, -0.12, -0.85)), 0.85, red))


## A viper's head, jaws wide, facing +Z (about 1.6 m).
static func viper() -> ArrayMesh:
	return mesh("shade_viper", func(b: K.Builder):
		for i in 9:
			var a := lerpf(-1.9, 1.9, i / 8.0)
			var y := (Vector3(sin(a), cos(a), 0) + Vector3(0, 0, -0.35)).normalized()
			var z := Vector3.BACK.slide(y).normalized()
			frond(b, Transform3D(Basis(y.cross(z), y, z), Vector3(sin(a), cos(a), 0) * 0.15 + Vector3(0, 0, -0.1)), 0.95 - 0.08 * absf(i - 4.0), 0.22, VENOM, MOSS, BOG, "petal", 0.3, 0.3, 5)
		var v0 := b.v.size()
		var ix0 := b.ix.size()
		b.tube([Vector3(0, 0.1, -0.2), Vector3(0, 0.3, 0.2), Vector3(0, 0.34, 0.65), Vector3(0, 0.2, 0.95), Vector3(0, 0.14, 1.0)], [Vector2(0.4, 0.3), Vector2(0.46, 0.24), Vector2(0.32, 0.17), Vector2(0.17, 0.09), 0.02], 10, [[TOXIC, MOSS]], Vector3.UP, false)
		b.tube([Vector3(0, -0.12, -0.1), Vector3(0, -0.42, 0.25), Vector3(0, -0.62, 0.6), Vector3(0, -0.66, 0.68)], [Vector2(0.34, 0.12), Vector2(0.3, 0.1), Vector2(0.17, 0.07), 0.02], 9, [[Color("d02a68"), MOSS]], Vector3.UP, false)
		shell(b, v0, ix0, 0.034, BOG)
		orb(b, Vector3(0, -0.1, 0.12), Vector3(0.3, 0.26, 0.2), Color("e84a80"), Color("7a0a3a"), BOG, 0.02)
		vine(b, [Vector3(0, -0.3, 0.3), Vector3(0, -0.3, 0.7), Vector3(0.05, -0.42, 1.0), Vector3(0.16, -0.36, 1.2)], 0.045, 0.012, CRIMSON, WINE, BLOOD, 0.015, 3, 5)
		for side in [-1.0, 1.0]:
			var s: float = side
			spike(b, Vector3(s * 0.17, 0.22, 0.72), Vector3(s * 0.17, -0.36, 0.82), 0.075, Color.WHITE, Color("f4ffd8"), BOG, 0.022, 6)
			b.emit = 1.0
			b.xf = Transform3D(Basis(Vector3.BACK, s * 0.5).scaled(Vector3(0.13, 0.075, 0.08)), Vector3(s * 0.3, 0.46, 0.42))
			b.ball(Vector3.ZERO, Vector3.ONE, Color("fff6a0"), Color("ffb020"), 8, 5)
			b.xf = Transform3D.IDENTITY
			b.emit = 0.0)


## A black sun (XY, facing +Z, radius 1): an ink disc in a corona of flame.
static func eclipse(red := true) -> ArrayMesh:
	return mesh("shade_eclipse%d" % int(red), func(b: K.Builder):
		var tones: Array = [[CRIMSON, GOLD, BLOOD], [Color("ff7a2a"), Color("fff0a0"), BLOOD]] if red else [[VIOLET, LILAC, INKED], [LILAC, Color.WHITE, INKED]]
		b.emit = 0.5
		for i in 24:
			var a := TAU * i / 24.0
			var y := Vector3(sin(a), cos(a), 0)
			var tone: Array = tones[i % 2]
			frond(b, Transform3D(Basis(y.cross(Vector3.BACK), y, Vector3.BACK), y * 0.88 + Vector3(0, 0, -0.02 * (i % 2))), 0.62 if i % 2 == 0 else 0.4, 0.17, tone[0], tone[1], tone[2], "fang", 0.0, 0.1, 4, 0.2)
		b.emit = 1.0
		for pass_ in 3:
			var pts := [Vector3(0, 0, 0.02 + 0.02 * pass_)]
			for i in 41:
				var a := TAU * i / 40.0
				pts.append(Vector3(sin(a), cos(a), 0) * [1.0, 0.94, 0.86][pass_] + Vector3(0, 0, 0.02 + 0.02 * pass_))
			var col: Color = [tones[0][2], (Color("fff0c0") if red else Color.WHITE), INKED][pass_]
			b.fan(pts, NIGHT if pass_ == 2 else col, col)
		b.emit = 0.0)


## The hunter's eye (XY, facing +Z, radius 1): an almond of crimson with a slit pupil.
static func eye_mark() -> ArrayMesh:
	return mesh("shade_eye", func(b: K.Builder):
		b.emit = 1.0
		for pass_ in 4:
			var wide: float = [1.12, 1.0, 0.0, 0.0][pass_]
			var pts := [Vector3(0, 0, 0.02 * pass_)]
			for i in 41:
				var a := TAU * i / 40.0
				var p := Vector3(sin(a), cos(a), 0)
				if pass_ < 2:
					p = Vector3(p.x, p.y * 0.52 * pow(absf(p.y), 0.35), 0) * wide
				elif pass_ == 2: p *= 0.47
				else: p = Vector3(p.x * 0.1 * (1.0 - absf(p.y) * 0.4), p.y * 0.44, 0)
				pts.append(p + Vector3(0, 0, 0.02 * pass_))
			b.fan(pts, [BLOOD, Color("fff0f0"), Color("ffd050"), BLOOD][pass_], [BLOOD, BLUSH, CRIMSON, BLOOD][pass_])
		for i in 7:
			var a := lerpf(-1.0, 1.0, i / 6.0)
			var y := Vector3(sin(a), cos(a), 0)
			frond(b, Transform3D(Basis(y.cross(Vector3.BACK), y, Vector3.BACK), Vector3(sin(a) * 0.85, cos(a) * 0.5 - 0.02, -0.02)), 0.42 - 0.06 * absf(i - 3.0), 0.09, CRIMSON, BLUSH, BLOOD, "fang", 0.0, 0.1, 4)
		b.emit = 0.0)


## A spider lily (radius 1): thin petals curling back, long stamens.
static func lily() -> ArrayMesh:
	return mesh("shade_lily", func(b: K.Builder):
		for i in 12:
			var out := ring_dir(i, 12)
			frond(b, rooted(out, Vector3.ZERO, 0.95), 1.15, 0.13, WINE, CRIMSON, BLOOD, "leaf", -1.9, 0.3, 7, 0.26)
		for i in 10:
			var out := ring_dir(i + 0.5, 10)
			vine(b, [Vector3.ZERO, out * 0.45 + Vector3.UP * 0.55, out * 0.95 + Vector3.UP * 0.95], 0.018, 0.012, BLUSH, CRIMSON, BLOOD, 0.008, 3, 4)
			b.emit = 1.0
			b.ball(out * 0.97 + Vector3.UP * 0.96, Vector3.ONE * 0.045, Color.WHITE, GOLD, 6, 4)
			b.emit = 0.0
		b.phase = 0.0)


## Bats bursting out (burst).
static func bats() -> ArrayMesh:
	return mesh("shade_bats", func(b: K.Builder):
		var r := rng(6)
		for i in 11:
			var out := ring_dir(i + r.randf_range(-0.3, 0.3), 11)
			var s := r.randf_range(0.3, 0.5)
			b.piece(out * r.randf_range(0.4, 0.9) + Vector3.UP * r.randf_range(0.4, 1.4), out * r.randf_range(1.6, 3.6) + Vector3.UP * r.randf_range(1.6, 4.0), r.randf_range(0.0, 0.12), 0.0, Basis.from_euler(Vector3(-0.4, r.randf_range(-0.7, 0.7), r.randf_range(-0.4, 0.4))).scaled(Vector3.ONE * s))
			for pass_ in 2:
				var g := 1.18 if pass_ == 0 else 1.0
				var z := 0.03 * pass_
				for side in [-1.0, 1.0]:
					var pts := [Vector3(0, 0.02, z)]
					for p in [Vector2(0.0, 0.2), Vector2(0.35, 0.42), Vector2(1.0, 0.5), Vector2(0.82, 0.08), Vector2(0.55, 0.12), Vector2(0.42, -0.16), Vector2(0.2, -0.04), Vector2(0.0, -0.3)]:
						pts.append(Vector3(p.x * side, p.y, z) * Vector3(g, g, 1))
					b.fan(pts, INKED if pass_ == 0 else VIOLET, INKED if pass_ == 0 else NIGHT)
		b.xf = Transform3D.IDENTITY)


## Heaped rolls of smoke on a ring of [param radius] metres, [param eyes] pairs of eyes
## looking out of them.
static func smoke(radius: float, count: int, size: float, eyes := 5) -> ArrayMesh:
	return mesh("shade_smoke_%d_%d" % [int(radius * 10), count], func(b: K.Builder):
		var r := rng(33)
		for i in count:
			var out := ring_dir(i + r.randf_range(-0.2, 0.2), count)
			var s := size * r.randf_range(0.8, 1.15)
			var at := out * (radius - s) + Vector3.UP * s * 0.35
			foot(b, out * (radius - s) * 0.5, 0.05 * fposmod(i * 0.38, 1.0))
			var side := Vector3(out.z, 0, -out.x)
			orb(b, at, Vector3(s, s * 0.8, s), Color("a988ff"), Color("4a24a8"), INKED, 0.05, 10, 6)
			orb(b, at + side * s * 0.8 + Vector3.UP * s * 0.05, Vector3.ONE * s * 0.62, Color("a988ff"), Color("4a24a8"), INKED, 0.045, 8, 5)
			orb(b, at + Vector3.UP * s * 0.75 - side * s * 0.2, Vector3.ONE * s * 0.58, Color("c4acff"), Color("6a3ad8"), INKED, 0.045, 8, 5)
			if i % maxi(count / maxi(eyes, 1), 1) == 0:
				b.emit = 1.0
				for t in [-1.0, 1.0]:
					var base := b.v.size()
					var c := at - out * s * 1.08 + Vector3.UP * s * 0.12
					for p in [Vector2(0.06, -0.12), Vector2(0.42, -0.06), Vector2(0.54, 0.3), Vector2(0.2, 0.18)]:
						b.pt(c + side * p.x * t * s + Vector3.UP * p.y * s - out * 0.02, -out, Color("fff2a0"))
					b.tri(base, base + 1, base + 2); b.tri(base, base + 2, base + 3)
					base = b.v.size()
					c = at + out * s * 1.08 + Vector3.UP * s * 0.12
					for p in [Vector2(0.06, -0.12), Vector2(0.42, -0.06), Vector2(0.54, 0.3), Vector2(0.2, 0.18)]:
						b.pt(c + side * p.x * t * s + Vector3.UP * p.y * s + out * 0.02, out, Color("fff2a0"))
					b.tri(base, base + 1, base + 2); b.tri(base, base + 2, base + 3)
				b.emit = 0.0
		foot(b, Vector3.ZERO))


## The round bomb with its fuse alight (radius about 0.35).
static func bomb() -> ArrayMesh:
	return mesh("shade_bomb", func(b: K.Builder):
		orb(b, Vector3.ZERO, Vector3.ONE * 0.33, Color("8a6af0"), NIGHT, INKED, 0.035, 12, 8)
		b.lathe([[0.12, 0.28, GOLD], [0.12, 0.4, GOLD], [0.0, 0.42, GOLD]], 8)
		vine(b, [Vector3(0, 0.4, 0), Vector3(0.08, 0.55, 0), Vector3(0.2, 0.6, 0)], 0.03, 0.025, BLUSH, WINE, INKED, 0.015, 3, 5)
		b.phase = 0.0
		b.emit = 1.0
		for i in 6:
			var d := Vector3(sin(TAU * i / 6), cos(TAU * i / 6), 0.2).normalized()
			spike(b, Vector3(0.22, 0.61, 0), Vector3(0.22, 0.61, 0) + d * 0.2, 0.04, GOLD, Color.WHITE, CRIMSON, 0.012, 4)
		b.emit = 0.0)


## The executioner's sword, 1 tall, its point at the origin, a skull-less black blade with a
## crimson heart (it stands planted, its broad face to +Z).
static func greatblade() -> ArrayMesh:
	return mesh("shade_great", func(b: K.Builder):
		var v0 := b.v.size()
		var ix0 := b.ix.size()
		var rows := [[0.0, 0.0], [0.1, 0.085], [0.62, 0.1], [0.66, 0.135], [0.7, 0.05]]
		for face in 2:
			var s := 1.0 if face == 0 else -1.0
			for side in 2:
				var t := 1.0 if side == 0 else -1.0
				var base := b.v.size()
				var col := Color("e8dcff") if side == 0 else Color("6a48d8")
				for row in rows:
					b.pt(Vector3(0, row[0], s * 0.022 * (1.0 if row[1] > 0.0 else 0.0)), Vector3(t * 0.5, 0, s), col)
					b.pt(Vector3(t * float(row[1]), row[0], 0), Vector3(t * 0.5, 0, s), col)
				for k in rows.size() - 1:
					var a := base + k * 2
					if t * s < 0.0:
						b.tri(a, a + 1, a + 3); b.tri(a, a + 3, a + 2)
					else:
						b.tri(a, a + 3, a + 1); b.tri(a, a + 2, a + 3)
		shell(b, v0, ix0, 0.014, INKED, true)
		for t in [-1.0, 1.0]:
			vine(b, [Vector3(0, 0.71, 0), Vector3(t * 0.12, 0.7, 0), Vector3(t * 0.21, 0.74, 0), Vector3(t * 0.24, 0.82, 0)], 0.028, 0.008, GOLD, Color("c86a1a"), INKED, 0.012, 3, 6)
		b.phase = 0.0
		v0 = b.v.size()
		ix0 = b.ix.size()
		b.tube([Vector3(0, 0.7, 0), Vector3(0, 0.95, 0)], [0.022, 0.018], 7, [WINE, NIGHT], Vector3.BACK, false)
		shell(b, v0, ix0, 0.011, INKED)
		b.emit = 0.6
		solid_gem(b, Vector3(0, 0.71, 0), Vector3(0.045, 0.06, 0.05), CRIMSON, BLUSH, BLOOD, 0.012, 6)
		solid_gem(b, Vector3(0, 0.97, 0), Vector3.ONE * 0.032, CRIMSON, BLUSH, BLOOD, 0.01, 6)
		for face in [-1.0, 1.0]:
			var base := b.v.size()
			for p in [Vector2(0, 0.1), Vector2(0.02, 0.16), Vector2(0.014, 0.56), Vector2(0, 0.62), Vector2(-0.014, 0.56), Vector2(-0.02, 0.16)]:
				b.pt(Vector3(p.x, p.y, face * 0.03), Vector3(0, 0, face), CRIMSON)
			for k in [1, 2, 3, 4]:
				b.tri(base, base + k, base + k + 1)
		b.emit = 0.0)


# ---------------------------------------------------------------------------
# Prints
# ---------------------------------------------------------------------------
static func star(b: K.Builder, at: Vector3, points: int, r0: float, r1: float, col: Color, spin := 0.0) -> void:
	var pts := [at]
	for i in points * 2 + 1:
		var a := TAU * i / (points * 2.0) + spin
		pts.append(at + Vector3(sin(a), 0, cos(a)) * (r0 if i % 2 == 0 else r1))
	b.fan(pts, col)


## The Assassin's seal: a shuriken of four blades in a thin rim ("red" for blood).
static func seal(kind := "night") -> ArrayMesh:
	return flat_mesh("shade_seal_" + kind, func(b: K.Builder):
		var red := kind == "red"
		var line := BLOOD if red else INKED
		var tone := CRIMSON if red else VIOLET
		var pale := BLUSH if red else LILAC
		rim(b, line, tone, Color(WINE if red else NIGHT, 0.34), 0, 0.045)
		star(b, Vector3.UP * 0.014, 4, 0.92, 0.2, Color(line, 0.95))
		star(b, Vector3.UP * 0.018, 4, 0.82, 0.155, Color(tone, 1.0))
		star(b, Vector3.UP * 0.018, 4, 0.52, 0.17, Color(line, 0.95), PI / 4)
		star(b, Vector3.UP * 0.022, 4, 0.44, 0.13, Color(pale, 1.0), PI / 4)
		star(b, Vector3.UP * 0.026, 24, 0.1, 0.1, Color(line, 1.0)))


## The same for a wide area: the true rim edged with blades, a clear middle.
static func field(kind := "night") -> ArrayMesh:
	return flat_mesh("shade_field_" + kind, func(b: K.Builder):
		var red := kind == "red"
		var line := BLOOD if red else INKED
		var tone := CRIMSON if red else VIOLET
		var pale := BLUSH if red else LILAC
		rim(b, line, tone, Color(WINE if red else NIGHT, 0.2), 0, 0.026)
		lying_ring(b, 24, 0.8, 0.96, 0.05, tone, pale, line, "fang")
		lying_ring(b, 24, 0.78, 0.68, 0.035, tone, tone, line, "fang", 0.5)
		lying_ring(b, 8, 0.16, 0.4, 0.05, tone, pale, line, "blade"))


## Midnight on the ground: a clock's face, twelve blades for the hours, both hands at XII.
static func clock() -> ArrayMesh:
	return flat_mesh("shade_clock", func(b: K.Builder):
		rim(b, BLOOD, CRIMSON, Color(INKED, 0.42), 0, 0.026)
		b.annulus(0.6, 0.62, 48, Color(LILAC, 0.8), Color(LILAC, 0.8), 0.012)
		for i in 12:
			var big := i % 3 == 0
			lying(b, TAU * i / 12.0, 0.66 if big else 0.76, 0.95, 0.055 if big else 0.032, CRIMSON if big else VIOLET, BLUSH if big else LILAC, BLOOD if big else INKED, "fang")
		lying(b, 0.0, 0.0, 0.64, 0.045, LILAC, Color.WHITE, INKED, "blade", 0.03)
		lying(b, 0.06, 0.0, 0.42, 0.06, CRIMSON, BLUSH, BLOOD, "blade", 0.024)
		star(b, Vector3.UP * 0.036, 16, 0.06, 0.06, Color(INKED, 1.0)))


static func lying(b: K.Builder, a: float, r0: float, r1: float, width: float, low: Color, high: Color, edge: Color, shape := "leaf", y := 0.018) -> void:
	var d := Vector3(sin(a), 0, cos(a))
	frond(b, Transform3D(Basis(d.cross(Vector3.UP), d, Vector3.UP), d * r0 + Vector3.UP * y), r1 - r0, width, low, high, edge, shape, 0.0, 0.0, 6, 0.2)


## The abyss (radius 1): a pit of night with arms of violet turning into it.
static func pit() -> ArrayMesh:
	return flat_mesh("shade_pit", func(b: K.Builder):
		b.annulus(0.0, 0.5, 40, Color(0.03, 0.0, 0.08, 1.0), Color(0.07, 0.02, 0.18, 0.95))
		b.annulus(0.5, 0.97, 48, Color(0.07, 0.02, 0.18, 0.95), Color(0.16, 0.06, 0.4, 0.75))
		b.annulus(0.955, 1.0, 56, Color(INKED, 1.0), Color(INKED, 1.0), 0.01)
		for arm in 6:
			for pass_ in 2:
				var base := b.v.size()
				for i in 25:
					var f := i / 24.0
					var a := TAU * arm / 6.0 + f * 2.6
					var d := Vector3(sin(a), 0, cos(a)) * lerpf(0.96, 0.1, f)
					var side := Vector3(sin(a), 0, cos(a)) * 0.075 * pow(sin(PI * clampf(f * 0.9 + 0.08, 0.0, 1.0)), 0.7) * (1.0 if pass_ == 0 else 0.5)
					var col := (Color(VIOLET, 1.0) if arm % 2 else Color(CRIMSON, 1.0)) if pass_ == 0 else Color(LILAC if arm % 2 else BLUSH, 1.0)
					b.pt(d - side + Vector3.UP * (0.014 + 0.006 * pass_), Vector3.UP, col)
					b.pt(d + side + Vector3.UP * (0.014 + 0.006 * pass_), Vector3.UP, col)
				for i in 24:
					var a := base + i * 2
					b.tri(a, a + 1, a + 3); b.tri(a, a + 3, a + 2))


# ---------------------------------------------------------------------------
# Cuts
# ---------------------------------------------------------------------------
## Straight slashes thrown criss-cross through a dome of [param radius] metres (each its own
## delay, up to [param over] seconds): one mesh for the ink shader.
static func cuts(key: String, count: int, radius: float, tall: float, width: float, over: float) -> ArrayMesh:
	return flat_mesh("shade_cuts_" + key, func(b: K.Builder):
		var r := rng(count * 7)
		for i in count:
			var out := ring_dir(i * 0.618 * count + r.randf_range(-0.2, 0.2), count)
			var mid := out * radius * sqrt(r.randf_range(0.08, 0.75)) + Vector3.UP * r.randf_range(0.45, tall)
			var way := Vector3(r.randf_range(-1, 1), r.randf_range(-0.45, 0.45), r.randf_range(-1, 1)).normalized()
			var side := way.cross(Vector3.UP).normalized().rotated(way, r.randf_range(0.6, 1.5))
			var half := minf(radius * r.randf_range(0.45, 0.65), radius * 0.95 - mid.length() * 0.45)
			var base := b.v.size()
			for k in 13:
				var f := k / 12.0
				var w := width * pow(maxf(sin(PI * pow(f, 0.7)), 0.0), 0.8) * 0.5
				for j in 3:
					b.pt(mid + way * half * (f * 2.0 - 1.0) + side * w * (j - 1.0) + side * sin(PI * f) * half * 0.12, Vector3.UP, Color(1, 1, 1, over * i / count), Vector2(f, j * 0.5))
			for k in 12:
				for j in 2:
					var a := base + k * 3 + j
					b.tri(a, a + 1, a + 4); b.tri(a, a + 4, a + 3))


## A crescent cut standing across the view at [param at] (it faces the camera), leaning
## [param lean] radians; [param size] metres in radius.
static func slash(art: StarSkillArt, pal: Dictionary, at: Vector3, size: float, lean: float, seconds: float, options := {}, width := 0.34, half := 1.05) -> void:
	var key := "shade_%d_%d" % [int(width * 100), int(half * 100)]
	var basis := Basis(Vector3.UP, yaw_to_eye(art)) * Basis(Vector3.BACK, lean) * Basis(Vector3.RIGHT, PI / 2 - 0.25)
	# The stroke's belly, not its centre, goes through the mark.
	var reach := size * 1.45
	ink(art, arc(key, -half, half, width), pal, at - basis.z * reach * (1.0 - width * 0.75), reach, basis.get_euler(), seconds, {"draw": 0.07, "hold": 0.3, "wipe": 0.26}.merged(options, true))


## Splinters of steel and night.
static func shards(key := "night", tones := NIGHTS) -> ArrayMesh:
	return flurry("shade_" + key, tones, 14, 6.0, 4.0, 0.42, "fang", 0.26, 0.3)


static func hit(parent: Node3D, skill: Dictionary, at: Vector3, size := 1.0, most := 4, red := false) -> void:
	if not M.contact_ok(String(skill.id), 60, most if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.5, "Hit")
	if art == null:
		return
	var seed_ := fposmod(at.x * 7.0 + at.z * 3.0, 1.0)
	toon(art, pow_star("shade%d" % int(red), Color.WHITE, CRIMSON if red else LILAC, BLOOD if red else INKED, 4, 0.2), eye(art) * 0.6, 1.25 * size, Vector3(-0.35, yaw_to_eye(art), seed_ - 0.5), 0.24, {"pop": 0.07, "decay": 0.55})
	throw(art, shards("red" if red else "night", PETALS if red else NIGHTS), Vector3.ZERO, 0.75 * size, 0.5, {"gravity": 8.0})
	M.show(art)


## The Assassin's basic attack: a cut of night steel from the right, one from the left, then
## both at once in an X with a crimson stroke.
static func basic(parent: Node3D, to: Vector3, combo: int) -> void:
	var look := posmod(combo, 3)
	var art := beat(parent, {"id": "assassin_basic"}, to, 0.4, "Cut")
	if art == null:
		return
	var mid := eye(art) * 0.55
	var quick := {"draw": 0.05, "hold": 0.1, "wipe": 0.16}
	slash(art, CUT, mid, 0.95, -0.8 if look == 1 else 0.8, 0.36, quick, 0.3)
	if look == 2:
		slash(art, RED_CUT, mid + eye(art) * 0.05, 0.95, -0.8, 0.38, quick.merged({"delay": 0.03}), 0.3)
	toon(art, pow_star("shade%d" % int(look == 2), Color.WHITE, CRIMSON if look == 2 else LILAC, BLOOD if look == 2 else INKED, 4, 0.2), mid + eye(art) * 0.12, 0.8 if look == 2 else 0.55, Vector3(-0.35, yaw_to_eye(art), 0.3 * look), 0.18, {"pop": 0.05, "decay": 0.5})
	M.show(art)
