extends RefCounted
## More storybook pieces for the plaza and the avenue, drawn into a TownKit (`k`): gnarled
## bark, crowns of single leaves, blossoms, garlands, hearts, stars, coins, water and stone
## heroes. All static; measures in metres, fronts face +z.

const WATER := Color("63e0ea")
const WATER_DEEP := Color("2fa9d6")
const BARK_LOW := Color("6b4836")
const BARK_HIGH := Color("c0906a")
const MOSS := Color("86c25c")
const LILAC := Color("b98cff")
const LILAC_TIP := Color("ffc8ec")
const BLOOMS: Array = [Color("ff8fb8"), Color("fff2f6"), Color("ffd35c"), Color("c39bff"), Color("ff9f6e")]


# --- Lines ------------------------------------------------------------------------------------

## A smooth line through `knots` (Catmull-Rom), `n` steps between two of them. Works for
## places (Vector3) and for thicknesses (float).
static func smooth(knots: Array, n := 4) -> Array:
	var out := []
	var last := knots.size() - 1
	for i in last:
		var a: Variant = knots[maxi(i - 1, 0)]
		var b: Variant = knots[i]
		var c: Variant = knots[i + 1]
		var d: Variant = knots[mini(i + 2, last)]
		for j in n:
			var t := float(j) / n
			var t2 := t * t
			var t3 := t2 * t
			out.append((b * 2.0 + (c - a) * t + (a * 2.0 - b * 5.0 + c * 4.0 - d) * t2 + (b * 3.0 - a - c * 3.0 + d) * t3) * 0.5)
	out.append(knots[last])
	return out


## A limb of old wood along `pts`: ridged bark that winds round it, dark in its furrows and
## under it, moss (`moss` 0..1) on what looks up. Closed at its end.
static func limb(k: TownKit, pts: Array, radii: Array, sides := 9, moss := 0.0, low := BARK_LOW, high := BARK_HIGH, ridges := 3, wind := 0.35) -> void:
	var count := pts.size()
	var side := Vector3.ZERO
	var base := k.v.size()
	var run := 0.0
	for i in count:
		var p: Vector3 = pts[i]
		var ahead: Vector3 = ((pts[mini(i + 1, count - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
		if side == Vector3.ZERO:
			side = ahead.cross(Vector3.RIGHT if absf(ahead.x) < 0.8 else Vector3.UP).normalized()
		else:
			side = (side - ahead * side.dot(ahead)).normalized()
			run += p.distance_to(pts[i - 1])
		var other := ahead.cross(side)
		var r: float = radii[i]
		for j in sides + 1:
			var a := TAU * float(j % sides) / float(sides)
			var furrow := 0.5 + 0.5 * sin(a * ridges + run * wind * 3.0)
			var out := side * cos(a) + other * sin(a)
			var tone := low.lerp(high, clampf(0.12 + 0.55 * furrow + 0.28 * out.y, 0.0, 1.0))
			if moss > 0.0:
				tone = tone.lerp(MOSS, clampf((out.y - 0.45) * 2.2, 0.0, 1.0) * moss * (0.6 + 0.4 * sin(run * 1.7 + a)))
			k._p(p + out * r * (0.86 + 0.2 * furrow), out, tone)
	for i in count - 1:
		for j in sides:
			var q := base + i * (sides + 1) + j
			k._face(q, q + sides + 1, q + sides + 2, q + 1)


## A glowing vein: a thin tube through `pts`.
static func vein(k: TownKit, pts: Array, r: float, col: Color, tip: Color) -> void:
	var rad := []
	for i in pts.size():
		rad.append(r * (1.0 - 0.6 * float(i) / pts.size()))
	k.of(TownKit.MAGIC, func() -> void: k.tube(pts, rad, col, 4, tip))


## TownKit.lathe with its rings shared between the rows (half the vertices): `profile`
## [radius, height] from the foot up, smooth along and round.
static func lathe(k: TownKit, centre: Vector3, profile: Array, col: Color, sides := 10, top := Color(0, 0, 0, 0), hard := false, turn := Basis.IDENTITY) -> void:
	if hard or profile.size() < 3:
		k.lathe(centre, profile, col, sides, top, hard, turn)
		return
	var rows := profile.size()
	var first: float = profile[0][1]
	var span := float(profile[rows - 1][1]) - first
	if absf(span) < 0.001:
		span = 0.001
	var base := k.v.size()
	var slopes: Array[Vector2] = []
	for r in rows - 1:
		slopes.append(Vector2(float(profile[r + 1][1]) - float(profile[r][1]), float(profile[r][0]) - float(profile[r + 1][0])).normalized())
	for r in rows:
		var rad: float = profile[r][0]
		var y: float = profile[r][1]
		var slope: Vector2 = (slopes[maxi(r - 1, 0)] + slopes[mini(r, rows - 2)]).normalized()
		var tone := col if top.a == 0.0 else col.lerp(top, clampf((y - first) / span, 0.0, 1.0))
		for i in sides + 1:
			var a := TAU * float(i) / float(sides)
			var out := Vector3(cos(a), 0, sin(a))
			k._p(centre + turn * (out * rad + Vector3(0, y, 0)), turn * (out * slope.x + Vector3(0, slope.y, 0)), tone)
	for r in rows - 1:
		for i in sides:
			var q := base + r * (sides + 1) + i
			k.ix.append_array(PackedInt32Array([q, q + 1, q + sides + 2, q, q + sides + 2, q + sides + 1]))


# --- Leaves -----------------------------------------------------------------------------------

## A cloud of leaves with a flat, dark underside, its skin in lumps; colours by height:
## `tones` (3: under, side, top).
static func cloud(k: TownKit, centre: Vector3, size: Vector3, tones: Array, sides := 11, rows := 7, phase := 0.0, dense := 1.3) -> void:
	var kind := k.kind
	k.kind = TownKit.LEAF
	var base := k.v.size()
	var h := size * 0.5
	var across := roundf(size.x * PI * 0.5 * dense)
	var down := size.y * dense
	var under: Color = tones[0]
	var mid: Color = tones[1]
	var top: Color = tones[2]
	for r in rows + 1:
		var b := PI * float(r) / float(rows)
		var sb := sin(b)
		var cb := cos(b)
		for j in sides + 1:
			var a := TAU * float(j % sides) / float(sides)
			var d := Vector3(sb * cos(a), cb, sb * sin(a))
			var swell := 1.0 + sb * (0.13 * sin(a * 3.0 + phase) * sin(b * 3.0 + phase * 1.7) + 0.09 * sin(a * 5.0 - phase * 2.3 + b * 4.0))
			var p := d * h * swell
			if p.y < 0.0:
				p.y *= 0.62
			var up := clampf(d.y * 0.62 + 0.42 + 0.12 * sin(a * 3.0 + phase * 1.3), 0.0, 1.0)
			var tone := under.lerp(mid, up * 2.0) if up < 0.5 else mid.lerp(top, up * 2.0 - 1.0)
			k._p(centre + p, d / h, tone, Vector2(across * float(j) / float(sides) + 0.45 * sin((j % sides) * 1.7 + r * 2.9 + phase), down * float(r) / float(rows) + 0.6 * sin((j % sides) * 2.3 + r * 1.3 + phase)), 0.8)
	for r in rows:
		for j in sides:
			var q := base + r * (sides + 1) + j
			if r < rows - 1:
				k.ix.append_array(PackedInt32Array([q, q + sides + 1, q + sides + 2]))
			if r > 0:
				k.ix.append_array(PackedInt32Array([q, q + sides + 2, q + 1]))
	k.kind = kind


## One leaf (or petal) at `p`: `out` the way it faces, `along` the way it points.
static func leaf(k: TownKit, p: Vector3, out: Vector3, along: Vector3, long: float, wide: float, col: Color, tip: Color, pattern := Vector2.ZERO, sway := 1.0) -> void:
	var right := along.cross(out).normalized() * wide * 0.5
	var waist := p + along * long * 0.45 + out * wide * 0.14
	var i := k._p(p, out, col, pattern, sway)
	k._p(waist - right, (out - right).normalized(), col.lerp(tip, 0.45), pattern, sway)
	k._p(p + along * long, out, tip, pattern, sway * 1.2)
	k._p(waist + right, (out + right).normalized(), col.lerp(tip, 0.45), pattern, sway)
	k.ix.append_array(PackedInt32Array([i, i + 1, i + 2, i, i + 2, i + 3]))


## `count` single leaves standing out of the cloud (`centre`, `size`) like feathers, so its
## edge is leaves and not a ball. `cols`: [colour, colour, ...]; `sparks` of a hundred glow.
static func fringe(k: TownKit, centre: Vector3, size: Vector3, count: int, long: float, cols: Array, rng: RandomNumberGenerator, lowest := -0.35, sparks := 0) -> void:
	var kind := k.kind
	var h := size * 0.5
	for i in count:
		var y := rng.randf_range(lowest, 1.0)
		var a := rng.randf() * TAU
		var flat := sqrt(maxf(0.0, 1.0 - y * y))
		var d := Vector3(cos(a) * flat, y, sin(a) * flat)
		var p := centre + Vector3(d.x * h.x, d.y * h.y * (1.0 if y > 0.0 else 0.62), d.z * h.z) * 0.97
		var out := (d / h).normalized()
		var down := (Vector3.DOWN + out * out.y)
		if down.length_squared() < 0.02:
			down = Vector3(cos(a * 3.0), 0, sin(a * 3.0))
		var side := out.cross(down.normalized())
		var along := (down.normalized() * 0.75 + out * rng.randf_range(0.15, 0.6) + side * rng.randf_range(-0.8, 0.8)).normalized()
		var face := (out - along * out.dot(along)).normalized()
		var col: Color = cols[rng.randi() % cols.size()]
		var bright := clampf(0.86 + 0.2 * y, 0.7, 1.05)
		k.kind = TownKit.MAGIC if rng.randi() % 100 < sparks else TownKit.LEAF
		var s := long * rng.randf_range(0.7, 1.25)
		leaf(k, p, face, along, s, s * 0.55, Color(col.r * bright, col.g * bright, col.b * bright), col.lightened(0.12), Vector2(float(rng.randi() % 60) + 0.5, rng.randf() * 0.4 + 0.45))
	k.kind = kind


## A simple open flower of five petals facing `out`: ten triangles.
static func bloom(k: TownKit, centre: Vector3, r: float, col: Color, out := Vector3.UP, heart := Color("ffdf6a"), petals := 5) -> void:
	var a0 := out.cross(Vector3.RIGHT if absf(out.x) < 0.8 else Vector3.FORWARD).normalized()
	var b0 := out.cross(a0)
	var hub := k._p(centre, out, heart)
	var n := petals * 2
	for i in n:
		var a := TAU * i / n
		var far := r if i % 2 == 0 else r * 0.64
		k._p(centre + (a0 * cos(a) + b0 * sin(a)) * far + out * r * (0.30 if i % 2 == 0 else 0.16), out, col.lightened(0.16) if i % 2 == 0 else col.darkened(0.06))
	for i in n:
		k.ix.append_array(PackedInt32Array([hub, hub + 1 + (i + 1) % n, hub + 1 + i]))


## A cushion of leaves with blooms on it (a tuft, a box of flowers, a border).
static func cushion(k: TownKit, centre: Vector3, size: Vector3, cols: Array, blooms: int, r := 0.13, seed_value := 0, green := Color("b2ea8e")) -> void:
	k.foliage(centre, size, green, green.darkened(0.22), 6.5, seed_value * 0.7, 7, 3)
	for i in blooms:
		var a := i * 2.4 + seed_value
		var far := sqrt((i + 0.5) / blooms) * 0.92
		var d := Vector3(cos(a) * far, sqrt(maxf(0.05, 1.0 - far * far)), sin(a) * far)
		bloom(k, centre + d * size * 0.52, r * (0.85 + 0.3 * absf(sin(a * 5.0))), cols[i % cols.size()], (d + Vector3(0, 0.5, 0)).normalized())


## A curtain of blossom hanging from `foot` points: `strands` of [from, long].
static func strand(k: TownKit, from: Vector3, long: float, col := LILAC, tip := LILAC_TIP, wide := 0.42) -> void:
	var was := k.kind
	k.kind = TownKit.LEAF
	var base := k.v.size()
	var rows := 5
	for r in rows + 1:
		var t := float(r) / rows
		var w: float = wide * 0.5 * [0.25, 0.9, 1.0, 0.78, 0.5, 0.05][r]
		for j in 6:
			var a := TAU * (j % 5) / 5.0 + from.x
			var out := Vector3(cos(a), 0, sin(a))
			k._p(from + out * w - Vector3(0, long * t, 0), (out + Vector3(0, 0.25, 0)).normalized(), col.lerp(tip, t), Vector2(9.0 * j / 5.0, long * t * 5.0), 0.4 + t * 2.0)
	for r in rows:
		for j in 5:
			var q := base + r * 6 + j
			k._face(q, q + 6, q + 7, q + 1)
	k.kind = was


## A garland of leaves and blooms sagging from `a` to `b`.
static func garland(k: TownKit, a: Vector3, b: Vector3, sag: float, cols: Array, thick := 0.16, blooms := 0) -> void:
	var n := maxi(5, int(a.distance_to(b) / 0.8))
	var pts := []
	var rad := []
	for i in n + 1:
		var t := float(i) / n
		pts.append(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
		rad.append(thick * (0.55 + 0.75 * sin(PI * t)))
	var was := k.kind
	k.kind = TownKit.LEAF
	var base := k.v.size()
	k.tube(pts, rad, Color("8ccf6c"), 5, Color("8ccf6c"))
	for i in range(base, k.v.size()):
		k.uv2[i] = Vector2((i - base) % 6, floorf((i - base) / 6.0) * 1.6)
	k.kind = TownKit.PAINT
	var many := blooms if blooms > 0 else n * 2
	for i in many:
		var t := (i + 0.5) / many
		var at := t * n
		var p: Vector3 = (pts[int(at)] as Vector3).lerp(pts[mini(int(at) + 1, n)], fmod(at, 1.0))
		var turn := i * 2.3
		var out := Vector3(sin(turn) * 0.5, 0.35 + 0.3 * cos(turn * 1.7), cos(turn)).normalized()
		bloom(k, p + out * thick * 1.05, 0.17 + 0.05 * sin(i * 3.1), cols[i % cols.size()], out)
	k.kind = was


## The points of a line sagging from `a` to `b`.
static func sagging(a: Vector3, b: Vector3, sag: float, n: int) -> Array:
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		pts.append(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
	return pts


## A thread of small flags from `a` to `b`, swallow-tailed, every other one longer.
static func flags(k: TownKit, a: Vector3, b: Vector3, cols: Array, sag := 0.5, size := 0.5) -> void:
	var n := maxi(4, int(a.distance_to(b) / 0.72))
	var pts := sagging(a, b, sag, n)
	var side := (b - a).normalized() * size * 0.42
	var was := k.sway
	k.of(TownKit.PAINT, func() -> void:
		for i in n:
			k.quad((pts[i] as Vector3) + Vector3(0, 0.02, 0), (pts[i + 1] as Vector3) + Vector3(0, 0.02, 0), (pts[i + 1] as Vector3) - Vector3(0, 0.02, 0), (pts[i] as Vector3) - Vector3(0, 0.02, 0), Color("b98a5a"))
			var p: Vector3 = (pts[i] as Vector3).lerp(pts[i + 1], 0.5)
			var col: Color = cols[i % cols.size()]
			k.sway = 1.2
			k.tri(p - side, p + side, p - Vector3(0, size * (1.15 if i % 2 else 0.85), 0), col, col, col.lightened(0.25))
			k.sway = was)


## A thread of little lights from `a` to `b`.
static func bulbs(k: TownKit, a: Vector3, b: Vector3, cols: Array, sag := 0.5, size := 0.2) -> void:
	var n := maxi(4, int(a.distance_to(b) / 1.1))
	var pts := sagging(a, b, sag, n)
	k.of(TownKit.PAINT, func() -> void:
		for i in n:
			k.quad((pts[i] as Vector3) + Vector3(0, 0.02, 0), (pts[i + 1] as Vector3) + Vector3(0, 0.02, 0), (pts[i + 1] as Vector3) - Vector3(0, 0.02, 0), (pts[i] as Vector3) - Vector3(0, 0.02, 0), Color("b98a5a")))
	k.of(TownKit.MAGIC, func() -> void:
		for i in range(1, n):
			var col: Color = cols[i % cols.size()]
			k.ball((pts[i] as Vector3) - Vector3(0, size * 0.6, 0), Vector3(1, 1.25, 1) * size, col.lightened(0.15), col, 5, 3))


## A climbing plant over a wall: a stem through `pts` (flat against a wall facing `out`),
## leaves and blooms on it.
static func climber(k: TownKit, pts: Array, out: Vector3, cols: Array, spread := 0.5, seed_value := 0, green := Color("a8e688")) -> void:
	var line := smooth(pts, 2)
	var rad := []
	for i in line.size():
		rad.append(lerpf(0.07, 0.025, float(i) / line.size()))
	k.of(TownKit.PAINT, func() -> void: k.tube(line, rad, TownKit.TIMBER_LOW, 4))
	var across := out.cross(Vector3.UP).normalized()
	var was := k.kind
	for i in line.size():
		var p: Vector3 = line[i]
		var a := i * 2.1 + seed_value
		# Leaves laid over the wall like tiles, each a little out of line.
		k.kind = TownKit.LEAF
		for j in 9:
			var b := j * 2.4 + a
			var far := spread * (0.25 + 0.95 * sqrt((j + 0.5) / 9.0))
			var spot := p + across * cos(b) * far + Vector3(0, sin(b) * far * 0.8 + spread * 0.3, 0) + out * (0.16 - 0.10 * far / spread)
			var face := (out + across * 0.45 * cos(b) + Vector3(0, 0.35 * sin(b * 1.7), 0)).normalized()
			var along := (Vector3.DOWN + across * 0.9 * cos(b * 1.3)).normalized()
			along = (along - face * along.dot(face)).normalized()
			var tone := green.darkened(0.16 * absf(sin(b * 2.1))).lerp(Color("d6f59a"), 0.35 * absf(cos(b)))
			leaf(k, spot, face, along, spread * 1.05, spread * 0.8, tone.darkened(0.12), tone.lightened(0.1), Vector2(j * 7.0 + i + 0.5, 0.5 + 0.3 * sin(b)), 0.5)
		k.kind = TownKit.PAINT
		for j in 2:
			var b := a + j * 2.7
			bloom(k, p + out * 0.26 + across * cos(b) * spread * 0.6 + Vector3(0, sin(b) * spread * 0.5, 0), 0.18, cols[(i + j) % cols.size()], (out + Vector3(0, 0.3, 0)).normalized())
	k.kind = was


## The strips of wall that close the slit between straight walls and the sagging eaves of a
## TownKit.gable of the same measures (`w` across, `d` along the ridge, `rise`, `swoop`, `over`).
static func eaves(k: TownKit, centre: Vector3, w: float, d: float, rise: float, tone: Color, swoop := 0.34, over := 0.5) -> void:
	var t := over / (w * 0.5 + over)
	var low := rise * (t - swoop * sin(t * PI) * 0.5) + swoop * 0.5 * pow(1.0 - t, 4.0)
	for s: float in [-1.0, 1.0]:
		var base := k.v.size()
		for i in 5:
			var u := float(i) * 0.5 - 1.0
			var foot := centre + Vector3(s * w * 0.5, 0, u * d * 0.5)
			var lift := u * d * 0.5 / (d * 0.5 + over)
			k._p(foot, Vector3(s, 0, 0), tone)
			k._p(foot + Vector3(0, low + 0.1 * rise * lift * lift - 0.05, 0), Vector3(s, 0, 0), tone.darkened(0.3))
		for i in 4:
			var q := base + i * 2
			k.ix.append_array(PackedInt32Array([q + 2, q + 3, q + 1, q + 2, q + 1, q]) if s > 0.0 else PackedInt32Array([q, q + 1, q + 3, q, q + 3, q + 2]))


# --- Water ------------------------------------------------------------------------------------

## A flat ring of water (or anything) at `centre`, between two radii.
static func ring(k: TownKit, centre: Vector3, r0: float, r1: float, inner: Color, outer: Color, sides := 24) -> void:
	var base := k.v.size()
	for i in sides + 1:
		var a := TAU * i / sides
		var out := Vector3(cos(a), 0, sin(a))
		k._p(centre + out * r0, Vector3.UP, inner)
		k._p(centre + out * r1, Vector3.UP, outer)
	for i in sides:
		var q := base + i * 2
		k.ix.append_array(PackedInt32Array([q, q + 1, q + 3, q, q + 3, q + 2]))


## Water falling in `n` thin arcs from a bowl's rim (`r0`, `y0`) out to `r1`, `y1`.
static func arcs(k: TownKit, centre: Vector3, r0: float, y0: float, r1: float, y1: float, n: int, thick := 0.05) -> void:
	k.of(TownKit.MAGIC, func() -> void:
		for i in n:
			var a := TAU * (i + 0.5) / n
			var out := Vector3(cos(a), 0, sin(a))
			var mid := lerpf(r0, r1, 0.62)
			k.tube([centre + out * r0 + Vector3(0, y0, 0), centre + out * mid + Vector3(0, y0 + 0.02, 0), centre + out * lerpf(mid, r1, 0.75) + Vector3(0, lerpf(y0, y1, 0.42), 0), centre + out * r1 + Vector3(0, y1, 0)], [thick, thick * 1.3, thick * 1.2, thick * 0.8], Color("f0fffd"), 4, Color("a8f0f4")))


# --- Small windows and roofs ------------------------------------------------------------------

## A round-topped lit window for upper floors: a flat frame and cross bars (35 triangles;
## TownKit.window has 140).
static func pane(k: TownKit, centre: Vector3, turn: Basis, w: float, h: float, frame: Color, glass := TownKit.WARM_LIGHT) -> void:
	k.of(TownKit.WINDOW, func() -> void: k.panel(centre + turn * Vector3(0, 0, 0.03), turn, w, h, glass.lightened(0.12), glass.darkened(0.12)))
	k.of(TownKit.PAINT, func() -> void:
		var inner := TownKit.arch_line(w, h, 8)
		var outer := TownKit.arch_line(w + 0.2, h + 0.1, 8)
		var front := turn * Vector3(0, 0, 1)
		var base := k.v.size()
		for i in inner.size():
			k._p(centre + turn * Vector3(inner[i].x, inner[i].y, 0.1), front, frame)
			k._p(centre + turn * Vector3(outer[i].x, outer[i].y, 0.05), front, frame.lightened(0.12))
		for i in inner.size() - 1:
			var q := base + i * 2
			k.ix.append_array(PackedInt32Array([q, q + 2, q + 3, q, q + 3, q + 1]))
		for bar: Array in [[0.0, h * 0.48, 0.03, h * 0.48], [0.0, h * 0.44, w * 0.5, 0.03], [0.0, -0.05, w * 0.5 + 0.12, 0.06]]:
			var c := centre + turn * Vector3(bar[0], bar[1], 0.09)
			var x: Vector3 = turn * Vector3(bar[2], 0, 0)
			var y: Vector3 = turn * Vector3(0, bar[3], 0)
			k.quad(c - x + y, c + x + y, c + x - y, c - x - y, frame))


## A small gabled roof (a dormer, a porch) like TownKit.gable, its front at +z: 50 triangles.
static func cap(k: TownKit, centre: Vector3, w: float, d: float, h: float, cols: Array, over := 0.3) -> void:
	var hw := w * 0.5 + over
	var front := d * 0.5 + over
	var line := [Vector2(hw, 0.0), Vector2(hw * 0.5, h * 0.40), Vector2(0.0, h)]
	var long := Vector2(hw, h).length() / 0.5
	for s: float in [-1.0, 1.0]:
		var was := k.kind
		k.kind = TownKit.SHINGLE
		var base := k.v.size()
		for i in 3:
			var p: Vector2 = line[i]
			var f := i / 2.0
			for z: float in [-d * 0.5, front]:
				k._p(centre + Vector3(p.x * s, p.y, z), Vector3(s * h, hw, 0).normalized(), (cols[0] as Color).lerp(cols[1], f), Vector2(z / 0.6, (1.0 - f) * long))
		for i in 2:
			var q := base + i * 2
			if s > 0.0:
				k._face(q, q + 1, q + 3, q + 2)
			else:
				k._face(q + 1, q, q + 2, q + 3)
		k.kind = TownKit.GOLD
		k.tube(line.map(func(p: Vector2) -> Vector3: return centre + Vector3(p.x * s, p.y, front)), [0.07, 0.07, 0.07], TownKit.TRIM_GOLD, 4)
		k.kind = was


# --- Ornaments --------------------------------------------------------------------------------

## A thick outline cut out of gold or crystal: `line` (x, y) round it, `hub` its middle, the
## faces swelling by `deep` toward the middle on both sides.
static func medal(k: TownKit, centre: Vector3, turn: Basis, line: Array, hub: Vector2, deep: float, col: Color, light: Color, flat_edge := 0.0) -> void:
	var n := line.size()
	for s: float in [1.0, -1.0]:
		var mid := centre + turn * Vector3(hub.x, hub.y, s * deep)
		for i in n:
			var p: Vector2 = line[i]
			var q: Vector2 = line[(i + 1) % n]
			var a := centre + turn * Vector3(p.x, p.y, s * flat_edge)
			var b := centre + turn * Vector3(q.x, q.y, s * flat_edge)
			var up := clampf(0.5 + 0.5 * (p.y - hub.y) / maxf(0.1, absf((line[0] as Vector2).y - hub.y)), 0.0, 1.0)
			var edge := col.lerp(light, up)
			if s > 0.0:
				k.tri(mid, b, a, light, edge, edge)
			else:
				k.tri(mid, a, b, light, edge, edge)
	if flat_edge > 0.0:
		for i in n:
			var p: Vector2 = line[i]
			var q: Vector2 = line[(i + 1) % n]
			k.quad(centre + turn * Vector3(q.x, q.y, flat_edge), centre + turn * Vector3(p.x, p.y, flat_edge), centre + turn * Vector3(p.x, p.y, -flat_edge), centre + turn * Vector3(q.x, q.y, -flat_edge), col)


## The outline of a heart `w` wide, its middle at the origin.
static func heart_line(w: float, n := 18) -> Array:
	var out := []
	for i in n:
		var a := TAU * i / n
		out.append(Vector2(16.0 * pow(sin(a), 3.0), 13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a) + 2.0) * w / 32.0)
	return out


## The outline of a star with `points` tips.
static func star_line(r: float, points := 5, inner := 0.46) -> Array:
	var out := []
	for i in points * 2:
		var a := PI * i / points
		out.append(Vector2(sin(a), cos(a)) * (r if i % 2 == 0 else r * inner))
	return out


static func round_line(r: float, n := 14) -> Array:
	var out := []
	for i in n:
		out.append(Vector2(sin(TAU * i / n), cos(TAU * i / n)) * r)
	return out


static func star(k: TownKit, centre: Vector3, turn: Basis, r: float, col := TownKit.TRIM_GOLD, of := TownKit.GOLD, points := 5) -> void:
	k.of(of, func() -> void: medal(k, centre, turn, star_line(r, points), Vector2.ZERO, r * 0.32, col.darkened(0.12), col.lightened(0.25), r * 0.05))


## A coin standing on its edge, a star on it.
static func coin(k: TownKit, centre: Vector3, turn: Basis, r: float, thick := 0.1) -> void:
	k.of(TownKit.GOLD, func() -> void:
		medal(k, centre, turn, round_line(r), Vector2.ZERO, thick * 0.55, TownKit.TRIM_GOLD.darkened(0.14), TownKit.TRIM_GOLD, thick)
		medal(k, centre + turn * Vector3(0, 0, 0.0), turn, star_line(r * 0.62), Vector2.ZERO, thick * 1.9, Color("e8a63a"), Color("fff0b0")))


## A wreath of leaves and blooms facing `turn`'s +z.
static func wreath(k: TownKit, centre: Vector3, turn: Basis, r: float, cols: Array) -> void:
	for i in 9:
		var a := TAU * i / 9.0
		var p := centre + turn * Vector3(sin(a) * r, cos(a) * r, 0.04)
		k.foliage(p, Vector3.ONE * r * 0.62, Color("6fbf5a"), Color("3f8a4a"), 5.0, a, 6, 4)
		if i % 2 == 0:
			bloom(k, p + turn * Vector3(0, 0, r * 0.3), r * 0.3, cols[(i / 2) % cols.size()], turn * Vector3(0, 0, 1))


## A box of flowers under a window.
static func window_box(k: TownKit, centre: Vector3, turn: Basis, w: float, cols: Array, seed_value := 0) -> void:
	k.of(TownKit.PAINT, func() -> void: k.box(centre + turn * Vector3(0, 0, 0.17), Vector3(w, 0.2, 0.3), Color("a06a44"), turn))
	var n := maxi(2, int(w / 0.55))
	for i in n:
		var x := (float(i) + 0.5) / n * w - w * 0.5
		cushion(k, centre + turn * Vector3(x, 0.17, 0.19), Vector3(w / n * 1.25, 0.34, 0.4), cols, 4, 0.12, seed_value + i * 3)


## A clay pot (or marble urn) with a cushion of flowers.
static func pot(k: TownKit, foot: Vector3, r: float, cols: Array, seed_value := 0, col := Color("d98a5e")) -> void:
	k.of(TownKit.PAINT, func() -> void: lathe(k, foot, [[r * 0.6, 0.0], [r * 0.95, r * 0.9], [r * 1.08, r * 1.15], [r * 0.9, r * 1.2]], col.darkened(0.12), 7, col.lightened(0.1)))
	cushion(k, foot + Vector3(0, r * 1.35, 0), Vector3(r * 2.3, r * 1.5, r * 2.3), cols, 6, r * 0.45, seed_value)


## Dark beams on a wall of half timber: the frame `w` x `h` standing at `foot` (its middle),
## facing `turn`'s +z, `bays` of it, crossed where `braces` says ("x", "/", "\\", "k").
static func timbers(k: TownKit, foot: Vector3, turn: Basis, w: float, h: float, bays: int, braces: String, col := Color("7a4c36"), thick := 0.16) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for y: float in [thick * 0.5, h - thick * 0.5]:
			k.box(foot + turn * Vector3(0, y, 0.04), Vector3(w, thick, 0.1), col.lightened(0.08), turn, 0.0)
		for i in bays + 1:
			k.box(foot + turn * Vector3(w * (float(i) / bays - 0.5) * (1.0 - thick / w), h * 0.5, 0.05), Vector3(thick, h, 0.1), col, turn, 0.0)
		for i in bays:
			var mark := braces[i % braces.length()] if not braces.is_empty() else " "
			var x0 := w * (float(i) / bays - 0.5) + thick * 0.5
			var x1 := w * (float(i + 1) / bays - 0.5) - thick * 0.5
			if mark == "/" or mark == "x":
				_beam(k, foot + turn * Vector3(x0, thick, 0.035), foot + turn * Vector3(x1, h - thick, 0.035), turn, thick * 0.8, col.lightened(0.05))
			if mark == "\\" or mark == "x":
				_beam(k, foot + turn * Vector3(x1, thick, 0.035), foot + turn * Vector3(x0, h - thick, 0.035), turn, thick * 0.8, col.lightened(0.05)))


static func _beam(k: TownKit, a: Vector3, b: Vector3, turn: Basis, thick: float, col: Color) -> void:
	var up := (b - a).normalized()
	var front := turn * Vector3(0, 0, 1)
	k.box((a + b) * 0.5, Vector3(thick, a.distance_to(b), 0.08), col, Basis(up.cross(front), up, front), 0.0)
