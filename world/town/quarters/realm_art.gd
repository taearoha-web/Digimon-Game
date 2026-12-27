extends RefCounted
## Shapes the square of gates and the guild castle are made of, beyond TownKit's own: thick
## frames round an opening, broken rings, hides of scales, hedges, floating rocks, runes.
## Every one adds to the kit `k` it is given.

## The strokes of the runes, in a box from -0.5 to 0.5.
const RUNES := [
	[[-0.25, -0.5, -0.25, 0.5], [-0.25, 0.5, 0.3, 0.15], [0.3, 0.15, -0.25, -0.1]],
	[[0.0, -0.5, 0.0, 0.5], [-0.35, 0.2, 0.0, 0.5], [0.35, 0.2, 0.0, 0.5]],
	[[-0.3, -0.5, -0.3, 0.5], [0.3, -0.5, 0.3, 0.5], [-0.3, 0.25, 0.3, -0.1]],
	[[-0.3, 0.5, 0.3, 0.1], [0.3, 0.1, -0.3, -0.2], [-0.3, -0.2, 0.3, -0.5]],
	[[0.0, -0.5, 0.0, 0.1], [0.0, 0.1, -0.35, 0.5], [0.0, 0.1, 0.35, 0.5], [-0.3, -0.2, 0.3, -0.2]],
	[[0.0, 0.5, 0.35, 0.0], [0.35, 0.0, 0.0, -0.5], [0.0, -0.5, -0.35, 0.0], [-0.35, 0.0, 0.0, 0.5]],
]


## A place on a circle: `deg` as on a compass (0 north, 90 east), `r` out.
static func compass(deg: float, r: float, y := 0.0) -> Vector3:
	return Vector3(sin(deg_to_rad(deg)) * r, y, -cos(deg_to_rad(deg)) * r)


## The turn round y that makes +z look from `from` to `to`.
static func face_to(from: Vector3, to: Vector3) -> float:
	return atan2(to.x - from.x, to.z - from.z)


## A flat four-cornered face with a given normal and pattern coordinates (`uv` of a and of c,
## a..b along x, b..d along y).
static func face(k: TownKit, a: Vector3, b: Vector3, d: Vector3, e: Vector3, normal: Vector3, low: Color, top: Color, uv: Array) -> void:
	k._face(k._p(a, normal, low, uv[0]), k._p(b, normal, low, uv[1]), k._p(d, normal, top, uv[2]), k._p(e, normal, top, uv[3]))


# --- Openings ---------------------------------------------------------------------------------

## A thick frame round an opening: the `inner` and `outer` outline (as many points each, from
## the right foot over the top to the left foot), from z `front` back to z `back`.
static func frame(k: TownKit, inner: Array[Vector2], outer: Array[Vector2], front: float, back: float, col: Color, made := TownKit.STONE) -> void:
	var tall := 0.1
	for p in outer:
		tall = maxf(tall, p.y)
	var tone := func(y: float) -> Color: return col.darkened(0.2 * (1.0 - clampf(y / tall, 0.0, 1.0)))
	# Paint takes its pattern as stripes: none here.
	var lay := Vector2.ZERO if made == TownKit.PAINT else Vector2.ONE
	k.of(made, func() -> void:
		var run := 0.0
		var deep := front - back
		for i in inner.size() - 1:
			var a := inner[i]
			var b := inner[i + 1]
			var c := outer[i + 1]
			var d := outer[i]
			var n := Vector3(0, 0, 1)
			k._face(k._p(Vector3(a.x, a.y, front), n, tone.call(a.y), a * lay), k._p(Vector3(b.x, b.y, front), n, tone.call(b.y), b * lay), k._p(Vector3(c.x, c.y, front), n, tone.call(c.y), c * lay), k._p(Vector3(d.x, d.y, front), n, tone.call(d.y), d * lay))
			var side := (c - d).orthogonal().normalized()
			if side.dot((c + d) * 0.5 - (a + b) * 0.5) < 0.0:
				side = -side
			var long := c.distance_to(d)
			var out := Vector3(side.x, side.y, 0)
			k._face(k._p(Vector3(d.x, d.y, front), out, tone.call(d.y), Vector2(0, run) * lay), k._p(Vector3(c.x, c.y, front), out, tone.call(c.y), Vector2(0, run + long) * lay), k._p(Vector3(c.x, c.y, back), out, tone.call(c.y), Vector2(deep, run + long) * lay), k._p(Vector3(d.x, d.y, back), out, tone.call(d.y), Vector2(deep, run) * lay))
			var into := (b - a).orthogonal().normalized()
			if into.dot((a + b) * 0.5 - (c + d) * 0.5) < 0.0:
				into = -into
			out = Vector3(into.x, into.y, 0)
			k._face(k._p(Vector3(a.x, a.y, front), out, tone.call(a.y), Vector2(0, run) * lay), k._p(Vector3(b.x, b.y, front), out, tone.call(b.y), Vector2(0, run + long) * lay), k._p(Vector3(b.x, b.y, back), out, (tone.call(b.y) as Color).darkened(0.25), Vector2(deep, run + long) * lay), k._p(Vector3(a.x, a.y, back), out, (tone.call(a.y) as Color).darkened(0.25), Vector2(deep, run) * lay))
			run += long)


## A line (Vector2 points at z) as a bent pipe.
static func piping(k: TownKit, line: Array[Vector2], z: float, r: float, col: Color, made := TownKit.GOLD, sides := 6) -> void:
	var pts := []
	var rad := []
	for p in line:
		pts.append(Vector3(p.x, p.y, z))
		rad.append(r)
	k.of(made, func() -> void: k.tube(pts, rad, col, sides))


## `line` pushed `by` metres away from `centre`.
static func grown(line: Array[Vector2], by: float, centre: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p in line:
		out.append(p + (p - centre).normalized() * by)
	return out


## The outline of an oval, from its right foot over the top to its left foot, standing on
## y `foot`: middle `c`, half sizes `r`; `peak` pulls the top up into a point.
static func oval(c: Vector2, r: Vector2, foot: float, steps := 24, peak := 0.0) -> Array[Vector2]:
	var low := asin(clampf((foot - c.y) / r.y, -1.0, 1.0))
	var out: Array[Vector2] = []
	for i in steps + 1:
		var a := lerpf(low, PI - low, float(i) / steps)
		var up := maxf(0.0, sin(a))
		out.append(c + Vector2(cos(a) * r.x, sin(a) * r.y + peak * pow(up, 6.0)))
	return out


## The light in an opening (the portal shader's mesh): from `heart` to the closed `line`.
## The pattern gets the true distance (in 2.4 m) and the turns round; the colour's alpha says
## how near the rim is.
static func swirl(k: TownKit, line: Array[Vector2], heart: Vector2, z: float, col: Color, style: float, rows := 9) -> void:
	k.of(style, func() -> void:
		var base := k.v.size()
		var n := line.size()
		for i in n + 1:
			var p := line[i % n]
			var way := p - heart
			var a := atan2(way.x, way.y) / TAU
			# Counted on past the seam, so no face runs backwards round the disc.
			if i > 0:
				var last := k.uv2[k.uv2.size() - 1].y
				a += roundf(last - a)
			for j in rows + 1:
				var t := float(j) / rows
				k._p(Vector3(heart.x + way.x * t, heart.y + way.y * t, z - 0.5 * (1.0 - t) * (1.0 - t)), Vector3(0, 0, 1), Color(col, t), Vector2(way.length() * t / 2.4, a))
		for i in n:
			for j in rows:
				var q := base + i * (rows + 1) + j
				k._face(q, q + 1, q + rows + 2, q + rows + 1))


## A flat ribbon along `points` on the ground, `w` wide; the pattern runs in metres along it
## and from -1 to 1 across.
static func ribbon(k: TownKit, points: Array[Vector3], w: float, cols: Array, start := 0.0) -> void:
	var base := k.v.size()
	var run := start
	for i in points.size():
		var ahead := points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]
		var side := Vector3(ahead.z, 0, -ahead.x).normalized() * w * 0.5
		if i > 0:
			run += points[i].distance_to(points[i - 1])
		var col: Color = (cols[0] as Color).lerp(cols[cols.size() - 1], float(i) / (points.size() - 1))
		for s: float in [-1.0, 1.0]:
			k._p(points[i] + side * s, Vector3.UP, col, Vector2(run, s))
	for i in points.size() - 1:
		k._face(base + i * 2, base + i * 2 + 1, base + i * 2 + 3, base + i * 2 + 2)


## A bent line through `points` with `per` steps from one to the next.
static func smooth(points: Array, per := 3) -> Array:
	var out := []
	for i in points.size() - 1:
		var a: Vector3 = points[maxi(i - 1, 0)]
		var b: Vector3 = points[i]
		var c: Vector3 = points[i + 1]
		var d: Vector3 = points[mini(i + 2, points.size() - 1)]
		for j in per:
			out.append(b.cubic_interpolate(c, a, d, float(j) / per))
	out.append(points[points.size() - 1])
	return out


## A smooth pipe through `points`; `radii` one a point.
static func limb(k: TownKit, points: Array, radii: Array, col: Color, sides := 7, top := Color(0, 0, 0, 0), per := 3) -> void:
	var rad := []
	for i in radii.size() - 1:
		for j in per:
			rad.append(lerpf(radii[i], radii[i + 1], float(j) / per))
	rad.append(radii[radii.size() - 1])
	k.tube(smooth(points, per), rad, col, sides, top)


# --- Solid shapes -----------------------------------------------------------------------------

## A piece of a hoop: a band `h` high and `thick` deep bent round `centre` (its axis is
## `turn`'s y) from angle `a0` to `a1` (radians).
static func hoop(k: TownKit, centre: Vector3, turn: Basis, r: float, a0: float, a1: float, h: float, thick: float, col: Color, made := TownKit.GOLD, steps := 0) -> void:
	var n := steps if steps > 0 else maxi(2, int(ceil(absf(a1 - a0) * r / 1.1)))
	var lay := Vector2.ZERO if made == TownKit.PAINT else Vector2.ONE
	k.of(made, func() -> void:
		for part in 4:
			var base := k.v.size()
			for i in n + 1:
				var a := lerpf(a0, a1, float(i) / n)
				var out := Vector3(cos(a), 0, sin(a))
				var ro := out * (r + thick * 0.5)
				var ri := out * (r - thick * 0.5)
				var up := Vector3(0, h * 0.5, 0)
				var two: Array = [[ro - up, ro + up, out], [ri - up, ri + up, -out], [ro + up, ri + up, Vector3.UP], [ro - up, ri - up, Vector3.DOWN]][part]
				var run := (a - a0) * r
				k._p(centre + turn * (two[0] as Vector3), turn * (two[2] as Vector3), col.darkened(0.12), Vector2(run, 0) * lay)
				k._p(centre + turn * (two[1] as Vector3), turn * (two[2] as Vector3), col.lightened(0.08), Vector2(run, h) * lay)
			for i in n:
				var q := base + i * 2
				k._face(q, q + 1, q + 3, q + 2)
		for a in [a0, a1]:
			var out := Vector3(cos(a), 0, sin(a))
			var up := Vector3(0, h * 0.5, 0)
			var ro := out * (r + thick * 0.5)
			var ri := out * (r - thick * 0.5)
			k.quad(centre + turn * (ri + up), centre + turn * (ro + up), centre + turn * (ro - up), centre + turn * (ri - up), col.darkened(0.1)))


## A skin over cross sections (each as many Vector3), flat faces turned away from each
## section's middle; the pattern counts `tiles` round it and `rows` a metre along it.
static func hide(k: TownKit, sections: Array, low: Color, top: Color, made := TownKit.PAINT, tiles := 2.0, rows := 2.0, closed := true) -> void:
	var lay := Vector2.ZERO if made == TownKit.PAINT else Vector2.ONE
	k.of(made, func() -> void:
		var y0 := INF
		var y1 := -INF
		var mids: Array[Vector3] = []
		for s: Array in sections:
			var m := Vector3.ZERO
			for p: Vector3 in s:
				y0 = minf(y0, p.y)
				y1 = maxf(y1, p.y)
				m += p
			mids.append(m / s.size())
		var tone := func(p: Vector3) -> Color: return low.lerp(top, (p.y - y0) / maxf(0.01, y1 - y0))
		var run := 0.0
		for i in sections.size() - 1:
			var one: Array = sections[i]
			var two: Array = sections[i + 1]
			var long := mids[i].distance_to(mids[i + 1])
			for j in (one.size() if closed else one.size() - 1):
				var m := (j + 1) % one.size()
				var a: Vector3 = one[j]
				var b: Vector3 = one[m]
				var c: Vector3 = two[m]
				var d: Vector3 = two[j]
				var normal := (c - a).cross(d - b)
				if normal.length_squared() < 1e-8:
					continue
				normal = normal.normalized()
				if normal.dot((a + b + c + d) * 0.25 - (mids[i] + mids[i + 1]) * 0.5) < 0.0:
					normal = -normal
				var u0 := j * tiles
				k._face(k._p(a, normal, tone.call(a), Vector2(u0, run * rows) * lay), k._p(b, normal, tone.call(b), Vector2(u0 + tiles, run * rows) * lay), k._p(c, normal, tone.call(c), Vector2(u0 + tiles, (run + long) * rows) * lay), k._p(d, normal, tone.call(d), Vector2(u0, (run + long) * rows) * lay))
			run += long)


## A horn, tooth or thorn: thick at `foot`, bent over `way` to its tip.
static func horn(k: TownKit, spine: Array, r: float, col: Color, tip: Color, sides := 6, made := TownKit.PAINT) -> void:
	var points := smooth(spine, 3) if spine.size() > 3 else spine
	var rad := []
	for i in points.size():
		rad.append(r * (1.0 - pow(float(i) / (points.size() - 1), 1.4)) + 0.015)
	k.of(made, func() -> void: k.tube(points, rad, col, sides, tip))


static func tooth(k: TownKit, foot: Vector3, tip: Vector3, r: float, col := Color("fff2d8")) -> void:
	horn(k, [foot, foot.lerp(tip, 0.55), tip], r, col.darkened(0.08), col, 5)


## A clipped hedge: a box of leaves, its edges a little round.
static func hedge(k: TownKit, foot: Vector3, size: Vector3, col: Color, low: Color, turn := 0.0) -> void:
	k.on(foot, turn, func() -> void: k.of(TownKit.LEAF, func() -> void:
		var h := size * 0.5
		var dense := 2.3
		for f in 4:
			var b := Basis(Vector3.UP, f * PI * 0.5)
			var w := h.x if f % 2 == 0 else h.z
			var d := h.z if f % 2 == 0 else h.x
			var n := maxi(1, int(round(w / 0.9)))
			var base := k.v.size()
			for j in 3:
				var y: float = [0.0, size.y - 0.22, size.y][j]
				var into: float = [0.0, 0.0, 0.18][j]
				for i in n + 1:
					var s := (float(i) / n * 2.0 - 1.0) * (w - into)
					k._p(b * Vector3(s, y, d - into), b * (Vector3(s / w * 0.35, 0.25 if j < 2 else 1.0, 1)), low.lerp(col, clampf(y / size.y, 0.0, 1.0)), Vector2((s + w) * dense, y * dense * 0.8))
			for j in 2:
				for i in n:
					var q := base + j * (n + 1) + i
					k._face(q, q + 1, q + n + 2, q + n + 1)
		var t := Vector3(h.x - 0.18, size.y, h.z - 0.18)
		var top := col.lightened(0.08)
		face(k, Vector3(-t.x, t.y, t.z), Vector3(t.x, t.y, t.z), Vector3(t.x, t.y, -t.z), Vector3(-t.x, t.y, -t.z), Vector3.UP, top, top,
			[Vector2(0, 0), Vector2(size.x * dense, 0), Vector2(size.x * dense, size.z * dense), Vector2(0, size.z * dense)])))


## A rock in the air: pointed below, flat and green (or bare, `green` null) above.
static func isle(k: TownKit, centre: Vector3, r: float, depth: float, col: Color, green: Color, turn := 0.0, sides := 7) -> void:
	k.on(centre, turn, func() -> void: k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[0.0, -depth], [r * 0.30, -depth * 0.72], [r * 0.52, -depth * 0.44], [r * 0.92, -depth * 0.14], [r, 0.0]], col.darkened(0.32), sides, col.lightened(0.10), true)
		k.lathe(Vector3.ZERO, [[r * 1.06, -0.10 * r], [r * 1.04, 0.10 * r], [r * 0.7, 0.24 * r], [0.0, 0.28 * r]], green.darkened(0.16), sides + 2, green)))


## A rune of light on a face at `centre` turned by `turn` (+z out of the face).
static func rune(k: TownKit, centre: Vector3, turn: Basis, size: float, which: int, col: Color) -> void:
	k.of(TownKit.MAGIC, func() -> void:
		for s: Array in RUNES[which % RUNES.size()]:
			var a := Vector2(s[0], s[1]) * size
			var b := Vector2(s[2], s[3]) * size
			var side := (b - a).orthogonal().normalized() * size * 0.075
			var on := (b - a).normalized() * size * 0.05
			a -= on
			b += on
			k.quad(centre + turn * Vector3(a.x + side.x, a.y + side.y, 0), centre + turn * Vector3(b.x + side.x, b.y + side.y, 0), centre + turn * Vector3(b.x - side.x, b.y - side.y, 0), centre + turn * Vector3(a.x - side.x, a.y - side.y, 0), col))


## A cluster of crystals growing out of the ground: `n` of them leaning out of one middle.
static func geode(k: TownKit, foot: Vector3, h: float, cols: Array, n := 5, turn := 0.0) -> void:
	k.crystal(foot + Vector3(0, -0.1, 0), h * 0.17, h, cols[0], Basis(Vector3(sin(turn), 0, cos(turn)), 0.10), 6)
	for i in n - 1:
		var a := turn + TAU * i / (n - 1)
		var out := Vector3(cos(a), 0, sin(a))
		k.crystal(foot + out * h * 0.17 + Vector3(0, -0.12, 0), h * (0.10 + 0.03 * sin(i * 2.3)), h * (0.44 + 0.2 * absf(sin(i * 1.7 + turn))), cols[(i + 1) % cols.size()], Basis(Vector3(out.z, 0, -out.x), 0.42 + 0.12 * sin(i * 3.1)), 5)


## `line` with no stretch longer than `step`; `close`: with the stretch back to its start.
static func finer(line: Array[Vector2], step := 0.45, close := true) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in (line.size() if close else line.size() - 1):
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		var n := maxi(1, int(ceil(a.distance_to(b) / step)))
		for j in n:
			out.append(a.lerp(b, float(j) / n))
	if not close:
		out.append(line[line.size() - 1])
	return out


## `line` moved up by `y`.
static func lifted(line: Array[Vector2], y: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p in line:
		out.append(p + Vector2(0, y))
	return out
