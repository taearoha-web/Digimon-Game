extends "res://combat/skill_art/_arcana.gd"
## The Dark Lord's language: the black empire. Obsidian and royal violet, heavy gold and
## imperial crimson: crowns, banners, thrones and gates, ravens for messengers, a horned
## demon for a voice. Fire is drawn as solid tongues, thunder as thick gold bolts.
const Shade := preload("res://combat/skill_art/_shade.gd")
const INKED := Color("180a24")
const ONYX := Color("38225c")
const VIOLET := Color("8a3cf0")
const LILAC := Color("d8bcff")
const GOLD := Color("ffc530")
const PALE := Color("fff2b8")
const BRONZE := Color("d0701a")
const UMBER := Color("4a1a08")
const RED := Color("e41c3c")
const WINE := Color("8a0c30")
const BLOOD := Color("34061a")
const FLAME := Color("ff6a14")
const EMBER := Color("ffb01e")
const GOLDS := [[BRONZE, GOLD, UMBER], [GOLD, PALE, UMBER]]
const FIRES := [[RED, FLAME, BLOOD], [FLAME, GOLD, BLOOD], [GOLD, PALE, RED]]
const DARKS := [[ONYX, VIOLET, INKED], [VIOLET, LILAC, INKED]]
const ROYAL := [[ONYX, VIOLET, INKED], [BRONZE, GOLD, UMBER], [WINE, RED, BLOOD]]
const DARK_CUT := {"c_core": Color.WHITE, "c_body": Color("a050ff"), "c_edge": INKED, "core": 0.32, "ink": 0.14, "brush": 0.55}
const GOLD_CUT := {"c_core": Color("fffbe8"), "c_body": Color("ffb51e"), "c_edge": UMBER, "core": 0.32, "ink": 0.14, "brush": 0.55}
const FIRE_CUT := {"c_core": PALE, "c_body": FLAME, "c_edge": BLOOD, "core": 0.3, "ink": 0.14, "brush": 0.6}
const DARK_INK := {"c_core": LILAC, "c_body": VIOLET, "c_edge": INKED, "beam": 1.0, "core": 0.32, "ink": 0.2, "brush": 0.8}
const GOLD_INK := {"c_core": Color("fffbe8"), "c_body": GOLD, "c_edge": UMBER, "beam": 1.0, "core": 0.36, "ink": 0.18}
const FIRE_INK := {"c_core": PALE, "c_body": FLAME, "c_edge": BLOOD, "beam": 1.0, "core": 0.34, "ink": 0.2, "brush": 1.0}


# ---------------------------------------------------------------------------
# Solids
# ---------------------------------------------------------------------------
## A solid of rings along [param points] with its own radius and colour at each, inked.
static func turned(b: K.Builder, points: Array, radii: Array, colors: Array, line: Color, width := 0.03, sides := 7, up := Vector3.UP) -> void:
	var v0 := b.v.size()
	var ix0 := b.ix.size()
	b.tube(points, radii, sides, colors, up, false)
	shell(b, v0, ix0, width, line)


## One tongue of flame on [param at], [param tall] high, licking towards [param lean].
static func tongue(b: K.Builder, at: Vector3, tall: float, lean: Vector3, dark := false) -> void:
	var w := tall * 0.2
	var cols: Array = [LILAC, VIOLET, Color("5a22b8"), ONYX, INKED] if dark else [PALE, GOLD, FLAME, RED, WINE]
	b.emit = 0.55
	turned(b, [at - Vector3.UP * 0.05, at + Vector3.UP * tall * 0.22 - lean * 0.12, at + Vector3.UP * tall * 0.5 - lean * 0.06, at + Vector3.UP * tall * 0.78 + lean * 0.3, at + Vector3.UP * tall + lean * 0.95], [w * 0.75, w * 1.12, w * 0.85, w * 0.4, 0.01], cols, INKED if dark else BLOOD, 0.022 + tall * 0.012, 7, Vector3.BACK)
	b.emit = 0.0


## Flames standing on a ring of [param radius] metres, [param count] tall ones with small
## ones between and an inner ring; each licks round the ring.
static func fires(radius: float, count: int, tall: float, dark := false, inner := true) -> ArrayMesh:
	return mesh("lord_fires_%d_%d_%d_%d_%d" % [int(radius * 10), count, int(tall * 10), int(dark), int(inner)], func(b: K.Builder):
		var r := rng(count)
		for i in count * 2:
			var out := ring_dir(i + r.randf_range(-0.15, 0.15), count * 2)
			var side := Vector3(out.z, 0, -out.x)
			var h := tall * (r.randf_range(0.85, 1.1) if i % 2 == 0 else r.randf_range(0.45, 0.6))
			var at := out * (radius - 0.3)
			foot(b, at, 0.05 * fposmod(i * 0.38, 1.0))
			tongue(b, at, h, side * h * 0.28 - out * h * 0.1, dark)
		if inner:
			for i in 6:
				var out := ring_dir(i + 0.3, 6)
				var h := tall * r.randf_range(0.6, 0.85)
				var at := out * radius * 0.46
				foot(b, at, 0.03)
				tongue(b, at, h, Vector3(out.z, 0, -out.x) * h * 0.25, dark)
		foot(b, Vector3.ZERO))


## The horned demon of the scream, all flame, jaws wide (facing +Z, about 2.4 m).
static func demon() -> ArrayMesh:
	return mesh("lord_demon", func(b: K.Builder):
		for row in 2:
			for i in 11:
				var a := lerpf(-2.5, 2.5, i / 10.0)
				var out := Vector3(sin(a), cos(a), 0)
				var y := (out + Vector3(0, 0, -0.35 - 0.3 * row) + Vector3.UP * 0.35).normalized()
				var z := Vector3.BACK.slide(y).normalized()
				b.emit = 0.4
				frond(b, Transform3D(Basis(y.cross(z), y, z), out * 0.42 + Vector3(0, 0, -0.1 - 0.15 * row)), 1.0 + 0.3 * (i % 2) + 0.2 * row, 0.25, RED if row else FLAME, FLAME if row else GOLD, BLOOD, "leaf", 0.6 if i % 2 else -0.5, 0.25, 6, 0.16)
				b.emit = 0.0
		orb(b, Vector3(0, 0.12, 0), Vector3(0.58, 0.55, 0.45), RED, WINE, BLOOD, 0.04)
		turned(b, [Vector3(0, 0.05, 0.2), Vector3(0, 0.0, 0.52), Vector3(0, 0.02, 0.62)], [Vector2(0.42, 0.22), Vector2(0.27, 0.14), 0.03], [RED, FLAME, EMBER], BLOOD, 0.035, 9)
		turned(b, [Vector3(0, -0.42, 0.0), Vector3(0, -0.75, 0.32), Vector3(0, -0.78, 0.5), Vector3(0, -0.72, 0.56)], [Vector2(0.42, 0.14), Vector2(0.33, 0.12), Vector2(0.2, 0.1), 0.03], [WINE, RED, RED, FLAME], BLOOD, 0.035, 9)
		# The throat, alight.
		b.emit = 1.0
		orb(b, Vector3(0, -0.36, 0.2), Vector3(0.36, 0.3, 0.18), PALE, EMBER, BLOOD, 0.03, 10, 6)
		b.emit = 0.0
		for side in [-1.0, 1.0]:
			var s: float = side
			vine(b, [Vector3(s * 0.36, 0.45, 0.05), Vector3(s * 0.8, 0.7, 0.05), Vector3(s * 1.05, 1.15, 0.15), Vector3(s * 0.8, 1.6, 0.3)], 0.17, 0.015, GOLD, BRONZE, UMBER, 0.036, 4, 7)
			for k in 3:
				spike(b, Vector3(s * (0.09 + 0.12 * k), -0.12, 0.55 - 0.07 * k), Vector3(s * (0.09 + 0.12 * k), -0.38 + 0.06 * k, 0.6 - 0.07 * k), 0.055, Color.WHITE, PALE, BLOOD, 0.018, 5)
				spike(b, Vector3(s * (0.09 + 0.1 * k), -0.68, 0.48 - 0.07 * k), Vector3(s * (0.09 + 0.1 * k), -0.45, 0.54 - 0.07 * k), 0.05, Color.WHITE, PALE, BLOOD, 0.018, 5)
			b.emit = 1.0
			var base := b.v.size()
			for p in [Vector2(0.08, 0.2), Vector2(0.3, 0.26), Vector2(0.44, 0.44), Vector2(0.2, 0.36)]:
				b.pt(Vector3(p.x * s, p.y, 0.5 - p.x * 0.25), Vector3.BACK, PALE if p.x < 0.25 else GOLD)
			b.tri(base, base + 1, base + 2); b.tri(base, base + 2, base + 3)
			b.emit = 0.0
			frond(b, Transform3D(Basis(Vector3(0, 0, -s), Vector3(s * 0.85, 0.5, 0).normalized(), Vector3(-s * 0.5, 0.85, 0)), Vector3(s * 0.03, 0.26, 0.5)), 0.55, 0.11, BLOOD, BLOOD, BLOOD, "blade"))


## A raven on the wing along +Z (wings 2.4 m across), eyes alight.
static func raven(up := 0.45) -> ArrayMesh:
	return mesh("lord_raven_%d" % int(up * 100), func(b: K.Builder):
		turned(b, [Vector3(0, 0.02, -0.75), Vector3(0, 0, -0.35), Vector3(0, 0.02, 0.1), Vector3(0, 0.08, 0.38), Vector3(0, 0.08, 0.6)], [0.03, 0.17, 0.2, 0.17, 0.03], [ONYX, VIOLET, VIOLET, ONYX, ONYX], INKED, 0.03, 8)
		spike(b, Vector3(0, 0.08, 0.52), Vector3(0, 0.0, 0.86), 0.075, GOLD, PALE, UMBER, 0.02, 5)
		for i in 3:
			var x := (i - 1) * 0.14
			frond(b, Transform3D(Basis(Vector3.LEFT, Vector3(x, 0.0, -1).normalized(), Vector3.UP), Vector3(x * 0.3, 0.02, -0.55)), 0.62, 0.11, ONYX, VIOLET, INKED, "round", 0.0, 0.2, 5)
		for side in [-1.0, 1.0]:
			var s: float = side
			b.emit = 1.0
			b.ball(Vector3(s * 0.12, 0.15, 0.42), Vector3.ONE * 0.04, Color.WHITE, RED, 6, 4)
			b.emit = 0.0
			for i in 7:
				var f := i / 6.0
				var root := Vector3(s * lerpf(0.1, 0.72, f), up * lerpf(0.05, 0.62, f), lerpf(0.05, 0.16, f))
				var y := Vector3(s * lerpf(0.25, 1.0, f), up * lerpf(0.1, 0.7, f), lerpf(-1.0, -0.12, f)).normalized()
				var z := Vector3.UP.slide(y).normalized()
				frond(b, Transform3D(Basis(y.cross(z), y, z), root), lerpf(0.55, 0.98, f), 0.15, VIOLET if i % 2 else ONYX, LILAC if i % 2 else VIOLET, INKED, "round", -0.25, 0.15, 5, 0.2)
			turned(b, [Vector3(s * 0.08, 0.05, 0.12), Vector3(s * 0.42, up * 0.5, 0.26), Vector3(s * 0.8, up * 0.8, 0.14)], [0.1, 0.09, 0.03], [ONYX, VIOLET, ONYX], INKED, 0.025, 6))


## An emperor's crown (radius 1, about 1 tall): gold arches over crimson velvet.
static func crown() -> ArrayMesh:
	return mesh("lord_crown", func(b: K.Builder):
		orb(b, Vector3(0, 0.38, 0), Vector3(0.82, 0.42, 0.82), RED, WINE, BLOOD, 0.03, 12, 6)
		var v0 := b.v.size()
		var ix0 := b.ix.size()
		b.lathe([[0.98, 0.0, BRONZE], [1.06, 0.06, GOLD], [1.0, 0.14, GOLD], [1.0, 0.3, BRONZE], [1.07, 0.36, PALE], [0.98, 0.4, GOLD]], 20)
		shell(b, v0, ix0, 0.04, UMBER)
		for i in 8:
			var out := ring_dir(i, 8)
			var big := i % 2 == 0
			spike(b, out * 1.0 + Vector3.UP * 0.34, out * 1.2 + Vector3.UP * (1.1 if big else 0.75), 0.17, GOLD, PALE, UMBER, 0.035, 5)
			b.emit = 0.6
			orb(b, out * 1.21 + Vector3.UP * (1.14 if big else 0.79), Vector3.ONE * 0.085, PALE, GOLD, UMBER, 0.025, 7, 5)
			solid_gem(b, out * 1.05 + Vector3.UP * 0.22, Vector3(0.1, 0.12, 0.1), RED if big else VIOLET, Color("ffc0cc") if big else LILAC, BLOOD, 0.022)
			b.emit = 0.0)


## The empire's standard (XY, facing +Z): a gold spear, crimson cloth with a crown on it.
static func banner(b: K.Builder, xf: Transform3D, tall: float) -> void:
	var before := b.xf
	b.xf = before * xf * Transform3D(Basis.from_scale(Vector3.ONE * tall), Vector3.ZERO)
	var th := 1.0 / tall
	turned(b, [Vector3(0, -0.02, 0), Vector3(0, 0.98, 0)], [0.018, 0.016], [BRONZE, GOLD], UMBER, 0.022 * th, 6, Vector3.BACK)
	spike(b, Vector3(0, 0.96, 0), Vector3(0, 1.16, 0), 0.045, GOLD, PALE, UMBER, 0.022 * th, 4)
	turned(b, [Vector3(-0.25, 0.92, 0.02), Vector3(0.25, 0.92, 0.02)], [0.014, 0.014], [GOLD, GOLD], UMBER, 0.018 * th, 5)
	for pass_ in 3:
		var base := b.v.size()
		var g: float = [1.0, 0.9, 0.8][pass_]
		for i in 9:
			var f := i / 8.0
			var y := 0.91 - 0.56 * f
			var x := 0.215 * g
			var z := 0.03 + sin(f * 5.0) * 0.022 * f
			var col: Color = [BLOOD, GOLD, RED.lerp(WINE, f)][pass_]
			for t in [-1.0, 0.0, 1.0]:
				var drop := -0.0 if t != 0.0 else (0.09 * f * f)
				b.pt(Vector3(x * t, lerpf(0.91, y, g if i == 8 else 1.0) - (0.03 if i == 8 and pass_ == 0 else 0.0) + drop, z), Vector3.BACK, col)
				b.pt(Vector3(x * t, lerpf(0.91, y, g if i == 8 else 1.0) - (0.03 if i == 8 and pass_ == 0 else 0.0) + drop, z), Vector3.BACK, col)
		for i in 8:
			for j in 2:
				var a := base + i * 6 + j * 2
				b.tri(a, a + 2, a + 8); b.tri(a, a + 8, a + 6)
		for i in range(base, b.v.size()):
			b.v[i] += b.xf.basis * Vector3(0, 0, 0.006 * pass_)
	b.emit = 0.4
	for z in [0.075]:
		for p in [[Vector2(-0.1, 0.58), Vector2(0.1, 0.58), Vector2(0.1, 0.64), Vector2(-0.1, 0.64)], [Vector2(-0.1, 0.64), Vector2(-0.04, 0.64), Vector2(-0.12, 0.76), Vector2(-0.12, 0.76)], [Vector2(-0.05, 0.64), Vector2(0.05, 0.64), Vector2(0, 0.8), Vector2(0, 0.8)], [Vector2(0.04, 0.64), Vector2(0.1, 0.64), Vector2(0.12, 0.76), Vector2(0.12, 0.76)]]:
			var base := b.v.size()
			for q in p:
				b.pt(Vector3(q.x, q.y, z), Vector3.BACK, GOLD)
			b.tri(base, base + 1, base + 2); b.tri(base, base + 2, base + 3)
	b.emit = 0.0
	b.xf = before


## [param count] standards in an arc behind the origin (XY plane, facing +Z), the middle
## one the tallest.
static func banners(count: int, tall: float, wide: float) -> ArrayMesh:
	return mesh("lord_banners_%d_%d" % [count, int(tall * 10)], func(b: K.Builder):
		for i in count:
			var t := 0.0 if count == 1 else lerpf(-1.0, 1.0, float(i) / (count - 1))
			var at := Vector3(t * wide, 0, absf(t) * wide * 0.35)
			foot(b, at, 0.05 * absf(t))
			banner(b, Transform3D(Basis(Vector3.BACK, -t * 0.16), at), tall * (1.0 - 0.16 * absf(t)))
		foot(b, Vector3.ZERO))


## The black throne's back (XY, facing +Z, about 3.4 m): gold rays, obsidian horns, a great
## red stone.
static func throne() -> ArrayMesh:
	return mesh("lord_throne", func(b: K.Builder):
		for ring in 2:
			for i in 15:
				var a := lerpf(-1.75, 1.75, i / 14.0)
				var y := Vector3(sin(a), cos(a), 0)
				foot(b, Vector3(0, 0.9, 0), 0.012 * absf(i - 7.0))
				frond(b, Transform3D(Basis(y.cross(Vector3.BACK), y, Vector3.BACK), Vector3(0, 1.0, -0.06 * ring) + y * 0.75), (1.0 if i % 2 == 0 else 0.62) + 0.35 * ring, 0.15 if ring == 0 else 0.2, BRONZE if ring == 0 else ONYX, GOLD if ring == 0 else VIOLET, UMBER if ring == 0 else INKED, "blade", 0.0, 0.3, 4, 0.22)
		foot(b, Vector3(0, 0.9, 0))
		for pass_ in 3:
			var pts := [Vector3(0, 1.0, 0.02 + 0.03 * pass_)]
			for i in 33:
				var a := TAU * i / 32.0
				pts.append(Vector3(sin(a), cos(a), 0) * [0.95, 0.88, 0.72][pass_] + Vector3(0, 1.0, 0.02 + 0.03 * pass_))
			b.emit = 0.3
			b.fan(pts, [UMBER, PALE, VIOLET][pass_], [UMBER, GOLD, INKED][pass_])
		b.emit = 0.7
		solid_gem(b, Vector3(0, 1.0, 0.12), Vector3(0.3, 0.42, 0.14), RED, Color("ffc0cc"), BLOOD, 0.035, 6)
		b.emit = 0.0
		for side in [-1.0, 1.0]:
			var s: float = side
			vine(b, [Vector3(s * 0.75, 0.2, 0.1), Vector3(s * 1.5, 0.6, 0.15), Vector3(s * 1.85, 1.4, 0.1), Vector3(s * 1.55, 2.2, 0.15)], 0.2, 0.015, VIOLET, INKED, LILAC, 0.03, 5, 7)
		b.phase = 0.0)


## The recall gate (XY, facing +Z, about 3 m): a pointed arch of obsidian and gold, the
## night turning inside.
static func gate() -> ArrayMesh:
	return mesh("lord_gate", func(b: K.Builder):
		var rim_ := []
		for i in 21:
			var f := i / 20.0
			var x := cos(PI * f) * 0.95
			var y := 1.5 + 1.15 * sin(PI * f) * (1.0 + 0.32 * pow(1.0 - absf(cos(PI * f)), 2.0))
			rim_.append(Vector3(-x, y, 0))
		var inside := [Vector3(0, 1.4, -0.02), Vector3(-0.95, 0, -0.02)]
		for p in rim_: inside.append(p + Vector3(0, 0, -0.02))
		inside.append(Vector3(0.95, 0, -0.02))
		b.emit = 0.8
		b.fan(inside, Color("b070ff"), Color("3a1690"))
		for arm in 5:
			for i in 1:
				var a := TAU * arm / 5.0
				var pts := []
				for k in 5:
					var f := k / 4.0
					var q := a + f * 1.9
					pts.append(Vector3(sin(q) * 0.72 * f, 1.4 + cos(q) * 1.0 * f, 0.0))
				vine(b, pts, 0.05, 0.02, LILAC, LILAC, Color("6a30d0"), 0.015, 3, 4)
		b.phase = 0.0
		b.emit = 0.0
		var posts := [Vector3(-0.98, -0.05, 0.02)]
		posts.append_array(rim_)
		posts.append(Vector3(0.98, -0.05, 0.02))
		vine(b, posts, 0.15, 0.15, VIOLET, INKED, LILAC, 0.03, 1, 7)
		b.phase = 0.0
		for i in 5:
			var p: Vector3 = rim_[i * 5]
			var d := (p - Vector3(0, 1.4, 0)).normalized()
			spike(b, p + d * 0.1, p + d * (0.75 if i == 2 else 0.5), 0.1, GOLD, PALE, UMBER, 0.028, 5)
		b.emit = 0.6
		solid_gem(b, Vector3(0, 2.92, 0.16), Vector3(0.14, 0.2, 0.1), RED, Color("ffc0cc"), BLOOD, 0.025)
		b.emit = 0.0)


## A dark world in a gold ring (radius about 0.5): the Dark Lord's force made solid.
static func planet(ringed := true) -> ArrayMesh:
	return mesh("lord_planet%d" % int(ringed), func(b: K.Builder):
		orb(b, Vector3.ZERO, Vector3.ONE * 0.4, VIOLET, INKED, INKED, 0.035, 12, 8)
		b.emit = 0.8
		orb(b, Vector3(-0.1, 0.16, 0.24), Vector3(0.1, 0.07, 0.08), Color.WHITE, LILAC, VIOLET, 0.0, 6, 4)
		b.emit = 0.2
		if ringed:
			for pass_ in 2:
				var base := b.v.size()
				for i in 37:
					var a := TAU * i / 36.0
					var d := Vector3(sin(a), cos(a) * 0.28, cos(a))
					for r in ([0.5, 0.82] if pass_ == 0 else [0.54, 0.78]):
						b.pt(d * float(r) + Vector3(0, 0.012 * pass_, 0), Vector3.UP, UMBER if pass_ == 0 else (PALE if r < 0.6 else GOLD))
				for i in 36:
					var a := base + i * 2
					b.tri(a, a + 1, a + 3); b.tri(a, a + 3, a + 2)
		b.emit = 0.0)


## The comet: a black star crowned with horns, wrapped in violet flame streaming to +Y
## (its face to -Y, radius about 1).
static func comet() -> ArrayMesh:
	return mesh("lord_comet", func(b: K.Builder):
		var r := rng(5)
		b.emit = 0.5
		for i in 15:
			var out := ring_dir(i, 15)
			var side := Vector3(out.z, 0, -out.x)
			var h := r.randf_range(1.5, 3.3)
			var wild := out * r.randf_range(-0.1, 0.5) + side * r.randf_range(-0.5, 0.5)
			var hot := i % 3 == 0
			turned(b, [out * 0.75 - Vector3.UP * 0.45, out * 1.08 + Vector3.UP * 0.15, out * 0.8 + side * 0.18 + Vector3.UP * h * 0.55, out * 0.5 + wild + Vector3.UP * h], [0.16, 0.27, 0.17, 0.01], [PALE, FLAME, RED, WINE] if hot else [LILAC, VIOLET, Color("5a22b8"), ONYX], INKED, 0.045, 6, Vector3.BACK)
		b.emit = 0.0
		orb(b, -Vector3.UP * 0.3, Vector3.ONE * 1.02, Color("5a34a0"), INKED, LILAC, 0.05, 12, 8)
		b.emit = 0.8
		for i in 14:
			var out := ring_dir(i * 1.0 + (0.5 if i >= 7 else 0.0), 7)
			var d := (out - Vector3.UP * (0.15 if i < 7 else 1.1)).normalized()
			solid_gem(b, d * 0.98 - Vector3.UP * 0.3, Vector3.ONE * (0.2 if i % 2 else 0.28), FLAME, PALE, BLOOD, 0.035)
		b.emit = 0.0)


## Jagged shards of obsidian round a disc of [param radius] metres, heaved outwards, gold
## in their veins; [param inner] adds a second ring.
static func crags(radius: float, count: int, tall: float, inner := true) -> ArrayMesh:
	return mesh("lord_crags_%d_%d" % [int(radius * 10), count], func(b: K.Builder):
		var r := rng(count + 3)
		for i in count + (count / 2 if inner else 0):
			var inside := i >= count
			var out := ring_dir(i + r.randf_range(-0.2, 0.2), count / 2 if inside else count)
			var at := out * radius * (0.5 if inside else 0.88)
			var h := tall * (0.55 if inside else 1.0) * r.randf_range(0.7, 1.1)
			foot(b, at, 0.0 if inside else 0.05)
			var y := (Vector3.UP + out * r.randf_range(0.25, 0.5)).normalized()
			var side := Vector3(out.z, 0, -out.x)
			for k in 3:
				var tip := y.rotated(out, (k - 1) * 0.42)
				var s: float = [0.62, 1.0, 0.55][k]
				spike(b, at + side * (k - 1) * 0.16 * h - Vector3.UP * 0.1, at + tip * h * s, 0.17 * h * lerpf(0.75, 1.0, s), ONYX, VIOLET if k == 1 else Color("5a34a0"), INKED, 0.04, 5)
			b.emit = 0.6
			spike(b, at + out * 0.15, at + out * 0.3 + y * h * 0.45, 0.075 * h, GOLD, PALE, UMBER, 0.028, 4)
			b.emit = 0.0
		foot(b, Vector3.ZERO))


## Obelisks of the empire on a rim of [param radius] metres: obsidian, banded and capped in
## gold.
static func obelisks(radius: float, count: int, tall: float) -> ArrayMesh:
	return mesh("lord_obelisks_%d_%d" % [int(radius * 10), count], func(b: K.Builder):
		for i in count:
			var out := ring_dir(i, count)
			var at := out * (radius - 0.55)
			var h := tall * (1.0 if i % 2 == 0 else 0.68)
			var w := h * 0.13
			foot(b, at, 0.05 * (i % 2))
			var y := (Vector3.UP + out * 0.08).normalized()
			turned(b, [at - y * 0.2, at + y * h * 0.72], [w * 1.25, w * 0.85], [ONYX, VIOLET], INKED, 0.05, 4, out)
			b.emit = 0.3
			for k in 2:
				turned(b, [at + y * h * (0.2 + 0.36 * k), at + y * h * (0.26 + 0.36 * k)], [w * (1.3 - 0.13 * k), w * (1.28 - 0.13 * k)], [GOLD, PALE], UMBER, 0.03, 4, out)
			spike(b, at + y * h * 0.72, at + y * h * 0.98, w * 1.15, GOLD, PALE, UMBER, 0.045, 4)
			b.emit = 0.0
		foot(b, Vector3.ZERO))


## The arena inside a crown: the points of a colossal gold crown on a rim of
## [param radius] metres, red stones on them.
static func crown_wall(radius: float) -> ArrayMesh:
	return mesh("lord_wall_%d" % int(radius * 10), func(b: K.Builder):
		var n := 18
		for i in n:
			var out := ring_dir(i, n)
			var next := ring_dir(i + 1, n)
			var side := Vector3(out.z, 0, -out.x)
			var big := i % 2 == 0
			var h := 3.0 if big else 1.7
			var at := out * (radius - 0.35)
			foot(b, at, 0.012 * i * (1 if i < n / 2 else 0) + (0.012 * (n - i) if i >= n / 2 else 0.0))
			var v0 := b.v.size()
			var ix0 := b.ix.size()
			b.tube([at - Vector3.UP * 0.15, at + Vector3.UP * h * 0.4 + out * 0.1, at + Vector3.UP * h + out * 0.45], [Vector2(0.72, 0.22), Vector2(0.42, 0.17), 0.015], 6, [BRONZE, GOLD, PALE], out, false)
			shell(b, v0, ix0, 0.055, UMBER)
			b.emit = 0.7
			orb(b, at + Vector3.UP * (h + 0.08) + out * 0.46, Vector3.ONE * (0.17 if big else 0.12), PALE, GOLD, UMBER, 0.035, 7, 5)
			solid_gem(b, at + Vector3.UP * h * 0.36 - out * 0.16, Vector3(0.2, 0.3, 0.2), RED if big else VIOLET, Color("ffc0cc") if big else LILAC, BLOOD, 0.035)
			b.emit = 0.0
			turned(b, [at + Vector3.UP * 0.16, (at + next * (radius - 0.35)) * 0.5 + Vector3.UP * 0.16, next * (radius - 0.35) + Vector3.UP * 0.16], [0.17, 0.17, 0.17], [GOLD, BRONZE, GOLD], UMBER, 0.045, 5)
		foot(b, Vector3.ZERO))


# ---------------------------------------------------------------------------
# Thunder
# ---------------------------------------------------------------------------
## A cartoon lightning bolt along +Z 0..1 (metres across), two crossed planes so it reads
## from any side: ink, gold, a pale heart. It grows along itself.
static func bolt(key := "gold") -> ArrayMesh:
	return mesh("lord_bolt_" + key, func(b: K.Builder):
		var knots := [[0.0, 0.0, 0.12], [0.2, 0.42, 0.26], [0.3, -0.12, 0.3], [0.52, 0.4, 0.28], [0.6, -0.34, 0.3], [0.82, 0.22, 0.22], [0.88, -0.16, 0.16], [1.0, 0.0, 0.0]]
		b.emit = 1.0
		for plane in 2:
			for pass_ in 3:
				var base := b.v.size()
				var cols: Array = [[UMBER, GOLD, PALE], [INKED, VIOLET, LILAC]][0 if key == "gold" else 1]
				var g: float = [1.0, 0.68, 0.26][pass_]
				for k in knots:
					b.phase = k[0]
					var p := Vector3(float(k[1]) * 0.3, 0, k[0]) if plane == 0 else Vector3(0, k[1], k[0])
					var w := (Vector3.RIGHT if plane == 0 else Vector3.UP) * float(k[2]) * g * (0.55 if plane == 0 else 1.0)
					var lift := (Vector3.UP if plane == 0 else Vector3.RIGHT) * 0.012 * pass_
					b.pivot = p
					for sign_ in [1.0, -1.0]:
						b.pt(p - w + lift * sign_, Vector3.UP, cols[pass_])
						b.pt(p + w + lift * sign_, Vector3.UP, cols[pass_])
				for k in knots.size() - 1:
					for t in 2:
						var a := base + k * 4 + t * 2
						b.tri(a, a + 1, a + 5); b.tri(a, a + 5, a + 4)
		b.phase = 0.0
		b.emit = 0.0
		foot(b, Vector3.ZERO))


## The thunder god's drums (XY, facing +Z, radius about 1.5): eight in an arc on a gold
## hoop, a bolt on each skin.
static func drums() -> ArrayMesh:
	return mesh("lord_drums", func(b: K.Builder):
		var hoop := []
		for i in 13:
			var a := lerpf(-2.2, 2.2, i / 12.0)
			hoop.append(Vector3(sin(a), cos(a), 0) * 1.3)
		vine(b, hoop, 0.06, 0.06, GOLD, BRONZE, UMBER, 0.028, 2, 6)
		b.phase = 0.0
		for i in 7:
			var a := lerpf(-2.0, 2.0, i / 6.0)
			var c := Vector3(sin(a), cos(a), 0) * 1.3
			foot(b, c, 0.02 * absf(i - 3.0))
			b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), c)
			var v0 := b.v.size()
			var ix0 := b.ix.size()
			b.lathe([[0.3, -0.16, WINE], [0.34, 0.0, RED], [0.33, 0.12, GOLD], [0.29, 0.15, GOLD]], 12)
			shell(b, v0, ix0, 0.035, UMBER)
			b.xf = Transform3D.IDENTITY
			b.emit = 0.5
			var pts := [c + Vector3(0, 0, 0.15)]
			for k in 17:
				var q := TAU * k / 16.0
				pts.append(c + Vector3(sin(q) * 0.29, cos(q) * 0.29, 0.15))
			b.fan(pts, Color.WHITE, PALE)
			b.emit = 0.9
			var base := b.v.size()
			for p in [Vector2(0.03, 0.22), Vector2(-0.12, -0.02), Vector2(0.0, 0.0), Vector2(-0.05, -0.22), Vector2(0.12, 0.05), Vector2(0.01, 0.04)]:
				b.pt(c + Vector3(p.x, p.y, 0.17), Vector3.BACK, VIOLET)
			b.tri(base, base + 1, base + 2); b.tri(base, base + 2, base + 5)
			b.tri(base + 2, base + 3, base + 4); b.tri(base + 2, base + 4, base + 5)
			b.emit = 0.0
		foot(b, Vector3.ZERO))


# ---------------------------------------------------------------------------
# Prints
# ---------------------------------------------------------------------------
static func _tones(kind: String) -> Array:
	match kind:
		"fire": return [BLOOD, FLAME, PALE, Color(WINE, 0.3)]
		"gold": return [UMBER, GOLD, PALE, Color(UMBER, 0.26)]
	return [INKED, VIOLET, LILAC, Color(ONYX, 0.34)]


## The empire's seal: a sunburst of blades round a crown ("dark", "gold", "fire").
static func seal(kind := "dark") -> ArrayMesh:
	return flat_mesh("lord_seal_" + kind, func(b: K.Builder):
		var c := _tones(kind)
		rim(b, c[0], c[1], c[3], 0, 0.05)
		lying_ring(b, 16, 0.52, 0.92, 0.085, c[1], c[2], c[0], "fang")
		b.annulus(0.44, 0.5, 40, Color(c[0], 0.95), Color(c[0], 0.95), 0.014)
		b.annulus(0.455, 0.485, 40, Color(GOLD, 1.0), Color(GOLD, 1.0), 0.02)
		for pass_ in 2:
			var g := 1.0 if pass_ == 0 else 0.8
			var y := Vector3.UP * (0.018 + 0.006 * pass_)
			var col := Color(c[0], 0.95) if pass_ == 0 else Color(GOLD, 1.0)
			var pts := [y]
			for p in [Vector2(-0.26, -0.18), Vector2(0.26, -0.18), Vector2(0.34, 0.2), Vector2(0.15, 0.0), Vector2(0, 0.3), Vector2(-0.15, 0.0), Vector2(-0.34, 0.2), Vector2(-0.26, -0.18)]:
				pts.append(Vector3(p.x * g, 0, p.y * g) + y)
			b.fan(pts, col))


static func field(kind := "dark") -> ArrayMesh:
	return flat_mesh("lord_field_" + kind, func(b: K.Builder):
		var c := _tones(kind)
		rim(b, c[0], c[1], Color(c[3], 0.2), 0, 0.028)
		lying_ring(b, 32, 0.8, 0.95, 0.045, c[1], c[2], c[0], "fang")
		b.annulus(0.755, 0.79, 56, Color(c[0], 0.95), Color(c[0], 0.95), 0.012)
		b.annulus(0.764, 0.781, 56, Color(GOLD, 1.0), Color(GOLD, 1.0), 0.018)
		lying_ring(b, 12, 0.16, 0.38, 0.05, c[1], c[2], c[0], "fang"))


# ---------------------------------------------------------------------------
# Hits
# ---------------------------------------------------------------------------
static func slash(art: StarSkillArt, pal: Dictionary, at: Vector3, size: float, lean: float, seconds: float, options := {}, width := 0.34, half := 1.05) -> void:
	Shade.slash(art, pal, at, size, lean, seconds, options, width, half)


static func hit(parent: Node3D, skill: Dictionary, at: Vector3, size := 1.0, most := 4, kind := "dark") -> void:
	if not M.contact_ok(String(skill.id), 60, most if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.55, "Hit")
	if art == null:
		return
	var look: Array = {"dark": [Color.WHITE, VIOLET, INKED, DARKS], "fire": [PALE, FLAME, BLOOD, FIRES], "gold": [Color.WHITE, GOLD, UMBER, GOLDS]}[kind]
	toon(art, pow_star("lord_" + kind, look[0], look[1], look[2], 7), eye(art) * 0.6, 0.9 * size, Vector3(-0.35, yaw_to_eye(art), fposmod(at.x * 7.0 + at.z * 3.0, 1.0)), 0.22, {"pop": 0.07, "decay": 0.55})
	throw(art, flurry("lord_" + kind, look[3], 10, 5.0, 3.6, 0.36, "fang", 0.26, 0.3), Vector3.ZERO, 0.9 * size, 0.55, {"gravity": 8.0})
	M.show(art)


# ---------------------------------------------------------------------------
# Set pieces shared by a line of skills
# ---------------------------------------------------------------------------
## Gold blades opening round the feet like a sun (radius 1).
static func sunburst() -> ArrayMesh:
	return mesh("lord_sunburst", func(b: K.Builder):
		for i in 16:
			var out := ring_dir(i, 16)
			var tone: Array = GOLDS[i % 2]
			foot(b, out * 0.5, 0.01 * (i % 2))
			frond(b, rooted(out, out * 0.55, 0.35 if i % 2 else 0.75), 0.5 if i % 2 else 0.7, 0.12, tone[0], tone[1], tone[2], "blade", 0.0, 0.35, 4)
		foot(b, Vector3.ZERO))


## A bolt standing on [param at], [param tall] metres: a flat zigzag that shows its face to
## +Z. It strikes from the top down.
static func upright(b: K.Builder, at: Vector3, tall: float) -> void:
	var n := maxi(int(tall / 0.7), 3)
	b.emit = 1.0
	for pass_ in 3:
		var g: float = [1.0, 0.62, 0.26][pass_]
		var col: Color = [UMBER, GOLD, Color("fffbe0")][pass_]
		for lift in [1.0, -1.0]:
			var base := b.v.size()
			for k in n + 1:
				var f := float(k) / n
				var swing := 0.0 if k == n else (0.42 if k % 2 == 0 else -0.42) * (1.0 - f * 0.45)
				var w := lerpf(0.42, 0.26, f) * g if k < n else 0.0
				var p := at + Vector3(swing, tall * (1.0 - f), 0.012 * pass_ * float(lift))
				b.phase = f
				b.pivot = p
				b.pt(p - Vector3(w, 0, 0), Vector3.BACK, col)
				b.pt(p + Vector3(w, 0, 0), Vector3.BACK, col)
			for k in n:
				var a := base + k * 2
				b.tri(a, a + 1, a + 3); b.tri(a, a + 3, a + 2)
	b.phase = 0.0
	b.emit = 0.0
	foot(b, Vector3.ZERO)


static func spike_bolt(tall: float) -> ArrayMesh:
	return mesh("lord_spike_%d" % int(tall * 10), func(b: K.Builder): upright(b, Vector3.ZERO, tall))


## The Dark Lord's basic attack: a violet blow, a gold one back, then a downward stroke that
## drives a small ring of obsidian out of the ground round the foe ([param ground]: its feet).
static func basic(parent: Node3D, to: Vector3, ground: float, combo: int) -> void:
	var look := posmod(combo, 3)
	var art := beat(parent, {"id": "darklord_basic"}, to, 0.5, "Blow")
	if art == null:
		return
	var mid := eye(art) * 0.55
	slash(art, GOLD_CUT if look == 1 else DARK_CUT, mid, 1.0, [0.45, -0.45, 1.35][look], 0.4, {"draw": 0.06, "hold": 0.12, "wipe": 0.18}, 0.4)
	if look == 2:
		toon(art, crags(0.8, 6, 0.75, false), Vector3.UP * (ground - to.y), 1.0, Vector3.ZERO, 0.48, {"pop": 0.08, "decay": 0.7})
	toon(art, pow_star("lord_basic%d" % int(look == 1), Color.WHITE, GOLD if look != 1 else VIOLET, UMBER if look != 1 else INKED, 6, 0.4), mid + eye(art) * 0.12, 0.55, Vector3(-0.35, yaw_to_eye(art), 0.4 * look), 0.2, {"pop": 0.05, "decay": 0.5})
	M.show(art)
