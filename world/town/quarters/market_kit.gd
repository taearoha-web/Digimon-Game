extends RefCounted
## The market street's own building parts, drawn into a TownKit `k`: cheap windows, awnings,
## half timber, balconies, hipped roofs, paper lanterns, and the goods before the shops.
## Fronts face +z like the kit's; `yaw` turns a part round y.

## The street's colours, red at the plaza to violet at the lantern tree.
const RAINBOW: Array[Color] = [Color("ff5560"), Color("ff8a3c"), Color("ffcb3d"), Color("86dc58"), Color("38cfc0"), Color("4f9cff"), Color("a56dff")]
const IRON := Color("6d659c")
const IRON_LIGHT := Color("a9a5d2")
const LEAF := Color("b4ec7c")
const LEAF_LOW := Color("5cb862")
## Timber in a story: warm, never black.
const WOOD := Color("cb9060")
const WOOD_LOW := Color("9c6644")
const PETALS: Array[Color] = [Color("ff7fa6"), Color("fff0f6"), Color("ffcf4f"), Color("ff9a5a"), Color("c69bff")]


## The rainbow at `t`: 0 red, 1 violet.
static func rainbow(t: float) -> Color:
	var x := clampf(t, 0.0, 1.0) * float(RAINBOW.size() - 1)
	var i := mini(int(x), RAINBOW.size() - 2)
	return RAINBOW[i].lerp(RAINBOW[i + 1], x - i)


# --- Surfaces ---------------------------------------------------------------------------------

## A bent sheet: `spot` gives the place at u (0..1, to the right) and w (0..1, up) as seen
## from its front. `grid` is what UV2 counts across and down it.
static func patch(k: TownKit, nu: int, nw: int, spot: Callable, low: Color, top: Color, grid := Vector2.ZERO, free := 0.0) -> void:
	var pts := PackedVector3Array()
	for j in nw + 1:
		for i in nu + 1:
			pts.append(spot.call(float(i) / nu, float(j) / nw))
	var base := k.v.size()
	var row := nu + 1
	for j in nw + 1:
		for i in nu + 1:
			var a := pts[j * row + mini(i + 1, nu)] - pts[j * row + maxi(i - 1, 0)]
			var b := pts[mini(j + 1, nw) * row + i] - pts[maxi(j - 1, 0) * row + i]
			var normal := a.cross(b)
			if normal.length_squared() < 1e-9:
				normal = Vector3.UP
			var h := float(j) / nw
			k._p(pts[j * row + i], normal, low.lerp(top, h), Vector2(float(i) / nu * grid.x, (1.0 - h) * grid.y), free)
	for j in nw:
		for i in nu:
			var q := base + j * row + i
			k._face(q, q + row, q + row + 1, q + 1)


## A flat round plate facing `turn`'s +z.
static func disc(k: TownKit, centre: Vector3, turn: Basis, r: float, col: Color, edge: Color, sides := 12) -> void:
	var out := turn * Vector3(0, 0, 1)
	var hub := k._p(centre, out, col)
	for i in sides + 1:
		var a := TAU * i / sides
		k._p(centre + turn * Vector3(cos(a) * r, sin(a) * r, 0), out, edge)
	for i in sides:
		k.ix.append_array(PackedInt32Array([hub, hub + 2 + i, hub + 1 + i]))


## A hoop round `turn`'s z axis.
static func ring(k: TownKit, centre: Vector3, turn: Basis, r: float, thick: float, col: Color, sides := 12, round_sides := 4) -> void:
	var pts := []
	var rad := []
	for i in sides + 1:
		var a := TAU * i / sides
		pts.append(centre + turn * Vector3(cos(a) * r, sin(a) * r, 0))
		rad.append(thick)
	k.tube(pts, rad, col, round_sides)


## A plank on a wall facing +z, from `a` to `b`: its face and its two long edges.
static func beam(k: TownKit, a: Vector3, b: Vector3, width: float, col: Color, out := 0.07) -> void:
	var side := (b - a).cross(Vector3(0, 0, 1)).normalized() * width * 0.5
	var f := Vector3(0, 0, out)
	k.quad(b - side + f, b + side + f, a + side + f, a - side + f, col)
	k.quad(b + side + f, b + side, a + side, a + side + f, col.darkened(0.2))
	k.quad(b - side, b - side + f, a - side + f, a - side, col.lightened(0.08))


## Half timber over a wall `w` x `h` facing +z, its foot's middle at `c`; `studs` uprights
## between the corners, braces leaning in the outer fields.
static func timber(k: TownKit, c: Vector3, w: float, h: float, studs := 2, col := WOOD, braces := true) -> void:
	var t := 0.2
	k.of(TownKit.PAINT, func() -> void:
		beam(k, c + Vector3(-w * 0.5, t * 0.5, 0), c + Vector3(w * 0.5, t * 0.5, 0), t, col, 0.1)
		beam(k, c + Vector3(-w * 0.5, h - t * 0.5, 0), c + Vector3(w * 0.5, h - t * 0.5, 0), t, col, 0.1)
		for i in studs + 2:
			var x := lerpf(-w * 0.5 + t * 0.5, w * 0.5 - t * 0.5, float(i) / (studs + 1))
			beam(k, c + Vector3(x, 0, 0), c + Vector3(x, h, 0), t, col)
		if braces:
			var f := w / (studs + 1)
			for s: float in [-1.0, 1.0]:
				beam(k, c + Vector3(s * (w * 0.5 - 0.1), h * 0.08, 0), c + Vector3(s * (w * 0.5 - f), h * 0.42, 0), t * 0.8, col, 0.05))


# --- Openings ---------------------------------------------------------------------------------


## A lit arched window with its frame, a cross and a sill: a third of the kit's corners.
static func pane(k: TownKit, pos: Vector3, yaw: float, w: float, h: float, frame := WOOD, glass := TownKit.WARM_LIGHT, sill := true) -> void:
	k.on(pos, yaw, func() -> void:
		k.of(TownKit.WINDOW, func() -> void:
			var line := TownKit.arch_line(w, h, 5)
			var hub := k._p(Vector3(0, h * 0.5, 0.03), Vector3(0, 0, 1), glass.lightened(0.25))
			for p in line:
				k._p(Vector3(p.x, p.y, 0.03), Vector3(0, 0, 1), glass.darkened(0.16).lerp(glass, p.y / h))
			for i in line.size():
				k.ix.append_array(PackedInt32Array([hub, hub + 1 + (i + 1) % line.size(), hub + 1 + i])))
		k.of(TownKit.PAINT, func() -> void:
			var pts := []
			var rad := []
			for p in TownKit.arch_line(w + 0.08, h + 0.04, 5):
				pts.append(Vector3(p.x, p.y, 0.05))
				rad.append(0.09)
			k.tube(pts, rad, frame, 3)
			plate(k, Vector3(0, h * 0.5, 0.06), 0.06, h, frame)
			plate(k, Vector3(0, h * 0.5, 0.06), w, 0.06, frame)
			if sill:
				k.quad(Vector3(-w * 0.5 - 0.16, 0.0, 0.0), Vector3(w * 0.5 + 0.16, 0.0, 0.0), Vector3(w * 0.5 + 0.16, 0.0, 0.26), Vector3(-w * 0.5 - 0.16, 0.0, 0.26), frame.lightened(0.18))
				plate(k, Vector3(0, -0.07, 0.26), w + 0.32, 0.14, frame.lightened(0.08))))


## A flat upright plate facing +z.
static func plate(k: TownKit, c: Vector3, w: float, h: float, col: Color, low := Color(0, 0, 0, 0)) -> void:
	k.quad(c + Vector3(-w * 0.5, h * 0.5, 0), c + Vector3(w * 0.5, h * 0.5, 0), c + Vector3(w * 0.5, -h * 0.5, 0), c + Vector3(-w * 0.5, -h * 0.5, 0), col, low)


## An arched door of planks with gold bands and a knob, a step before it.
static func door(k: TownKit, pos: Vector3, yaw: float, w: float, h: float, col := WOOD, frame := TownKit.ROCK, bands := true) -> void:
	k.on(pos, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			var line := TownKit.arch_line(w, h, 6)
			var hub := k._p(Vector3(0, h * 0.5, 0.03), Vector3(0, 0, 1), col.lightened(0.1))
			for p in line:
				k._p(Vector3(p.x, p.y, 0.03), Vector3(0, 0, 1), col.darkened(0.16).lerp(col.lightened(0.14), p.y / h))
			for i in line.size():
				k.ix.append_array(PackedInt32Array([hub, hub + 1 + (i + 1) % line.size(), hub + 1 + i]))
			for x: float in [-0.25, 0.0, 0.25]:
				plate(k, Vector3(x * w, h * 0.46, 0.045), 0.035, h * (0.9 - absf(x) * 0.35), col.darkened(0.32))
			var pts := []
			var rad := []
			for p in TownKit.arch_line(w + 0.12, h + 0.06, 6):
				pts.append(Vector3(p.x, p.y, 0.06))
				rad.append(0.14)
			k.tube(pts, rad, frame, 4)
			k.box(Vector3(0, 0.05, 0.38), Vector3(w + 0.7, 0.14, 0.75), frame.lightened(0.12), Basis.IDENTITY, 0.12))
		k.of(TownKit.GOLD, func() -> void:
			if bands:
				for y: float in [0.24, 0.62]:
					plate(k, Vector3(0, h * y, 0.06), w * 0.94, 0.08, TownKit.TRIM_GOLD)
			k.ball(Vector3(w * 0.3, h * 0.42, 0.1), Vector3.ONE * 0.13, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 5, 3)))


## A round window with a hoop and a cross.
static func porthole(k: TownKit, pos: Vector3, yaw: float, r: float, frame: Color, glass: Color, metal := true, sides := 12) -> void:
	k.on(pos, yaw, func() -> void:
		k.of(TownKit.WINDOW, func() -> void: disc(k, Vector3(0, 0, 0.03), Basis.IDENTITY, r, glass.lightened(0.3), glass, sides))
		k.of(TownKit.GOLD if metal else TownKit.PAINT, func() -> void:
			ring(k, Vector3(0, 0, 0.05), Basis.IDENTITY, r, 0.09, frame, sides)
			k.quad(Vector3(-0.03, r, 0.06), Vector3(0.03, r, 0.06), Vector3(0.03, -r, 0.06), Vector3(-0.03, -r, 0.06), frame)
			k.quad(Vector3(-r, 0.03, 0.06), Vector3(r, 0.03, 0.06), Vector3(r, -0.03, 0.06), Vector3(-r, -0.03, 0.06), frame)))


## A pair of open shutters beside a window `w` x `h`.
static func shutters(k: TownKit, pos: Vector3, yaw: float, w: float, h: float, col: Color) -> void:
	k.on(pos, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				var x := s * (w * 0.5 + 0.38)
				k.box(Vector3(x, h * 0.45, 0.06), Vector3(0.44, h * 0.9, 0.07), col, Basis.IDENTITY, 0.14)
				k.quad(Vector3(x - 0.13, h * 0.8, 0.1), Vector3(x + 0.13, h * 0.8, 0.1), Vector3(x + 0.13, h * 0.12, 0.1), Vector3(x - 0.13, h * 0.12, 0.1), col.lightened(0.22))))


# --- Plants -----------------------------------------------------------------------------------

## One flat flower head looking `out`.
static func posy(k: TownKit, p: Vector3, out: Vector3, r: float, col: Color) -> void:
	var side := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
	var up := side.cross(out).normalized()
	var hub := k._p(p + out * r * 0.3, out, Color("ffe88a"))
	for i in 5:
		var a := TAU * i / 5.0
		k._p(p + (side * cos(a) + up * sin(a)) * r, out, col)
	for i in 5:
		k.ix.append_array(PackedInt32Array([hub, hub + 1 + i, hub + 1 + (i + 1) % 5]))


## A bush with `blooms` flower heads on it.
static func bush(k: TownKit, c: Vector3, size: Vector3, cols: Array, blooms := 6, seed_value := 0.0, leaf := LEAF, low := LEAF_LOW, sides := 7, rows := 4) -> void:
	k.foliage(c, size, leaf, low, 5.0, seed_value, sides, rows)
	k.of(TownKit.PAINT, func() -> void:
		for i in blooms:
			var a := seed_value + float(i) * 2.4
			var up := 0.15 + 0.75 * absf(sin(a * 1.7 + 0.5))
			var out := Vector3(cos(a) * sqrt(1.0 - up * up), up, sin(a) * sqrt(1.0 - up * up))
			posy(k, c + out * size * 0.52, out, 0.15 + 0.04 * sin(a * 3.0), cols[i % cols.size()]))


## A planter under a window: a painted box, leaves and flowers falling over its edge.
static func flower_box(k: TownKit, pos: Vector3, yaw: float, w: float, cols: Array, box_col := WOOD, seed_value := 0.0) -> void:
	k.on(pos, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			plate(k, Vector3(0, -0.14, 0.38), w, 0.28, box_col.lightened(0.1), box_col.darkened(0.12))
			for s: float in [-1.0, 1.0]:
				k.quad(Vector3(s * w * 0.5, 0, 0), Vector3(s * w * 0.5, 0, 0.38), Vector3(s * w * 0.5, -0.28, 0.38), Vector3(s * w * 0.5, -0.28, 0), box_col.darkened(0.1))
			var n := int(w / 0.13)
			for i in n:
				var x := ((float(i) + 0.5) / n - 0.5) * w * 1.04
				var up := 1.0 if i % 2 else -0.75
				leaf(k, Vector3(x, 0.02, 0.32 if i % 2 else 0.4), Vector3(sin(i * 5.3 + seed_value) * 0.5, up, 0.25).normalized(), Vector3(0, 0.4, 1).normalized(), 0.36 + 0.08 * sin(i * 3.1), LEAF.lerp(LEAF_LOW, 0.5 + 0.5 * sin(i * 4.1 + seed_value)))
			n = maxi(3, int(w / 0.27))
			for i in n:
				var x := (float(i) + 0.5) / n - 0.5
				posy(k, Vector3(x * w, 0.13 + 0.14 * sin(i * 2.3 + seed_value), 0.46 + 0.05 * cos(i * 1.7)), Vector3(0.15 * sin(i * 1.3), 0.45, 1.0).normalized(), 0.16, cols[i % cols.size()])))


## One leaf: a bent diamond from `p` along `way`, looking `out`.
static func leaf(k: TownKit, p: Vector3, way: Vector3, out: Vector3, long: float, col: Color) -> void:
	var side := way.cross(out).normalized() * long * 0.36
	var mid := p + way * long * 0.45 + out * long * 0.16
	k.quad(p + way * long, mid + side, p, mid - side, col.lightened(0.18), col.darkened(0.12))


## A climbing plant up a wall facing +z, from `a` to `b`: leaves over leaves, flowers on them.
static func vine(k: TownKit, a: Vector3, b: Vector3, yaw: float, width: float, cols: Array, n := 46, seed_value := 0.0) -> void:
	var free := k.sway
	k.sway = 0.5
	k.of(TownKit.PAINT, func() -> void:
		for i in n:
			var t := (float(i) + 0.5) / n
			var wide := width * (0.62 + 0.38 * sin(t * 9.0 + seed_value)) * (1.0 - 0.35 * t)
			var x := sin(i * 12.99 + seed_value) * wide * 0.5 + sin(t * 5.0 + seed_value) * width * 0.16
			k.on(a.lerp(b, t), yaw, func() -> void:
				var p := Vector3(x, 0.0, 0.07 + 0.09 * absf(sin(i * 3.7)))
				var a2 := sin(i * 7.3) * 1.1
				leaf(k, p + Vector3(0, 0.12, 0), Vector3(sin(a2), -cos(a2), 0.25).normalized(), Vector3(0, 0.3, 1).normalized(), 0.36 + 0.1 * sin(i * 5.1), LEAF.lerp(LEAF_LOW, 0.5 + 0.5 * sin(i * 4.1)))
				if i % 4 == 1:
					posy(k, p + Vector3(0.1, 0, 0.12), Vector3(0, 0.25, 1).normalized(), 0.15, cols[(i / 4) % cols.size()])))
	k.sway = free


## A terracotta pot with a plant.
static func pot(k: TownKit, foot: Vector3, r: float, cols: Array, clay := Color("e0805a"), seed_value := 0.0) -> void:
	k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[r * 0.62, 0.0], [r * 0.92, r * 1.2], [r * 1.05, r * 1.22], [r * 1.05, r * 1.45], [r * 0.8, r * 1.4]], clay, 8, clay.lightened(0.15)))
	bush(k, foot + Vector3(0, r * 1.95, 0), Vector3(r * 2.3, r * 1.9, r * 2.3), cols, 5, seed_value)


## A clipped tree in a pot, `h` high.
static func topiary(k: TownKit, foot: Vector3, h: float, cols: Array, tub := TownKit.IVORY) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(foot, [[0.3, 0.0], [0.4, 0.5], [0.44, 0.52], [0.44, 0.62], [0.3, 0.6]], tub.darkened(0.12), 8, tub)
		k.post(foot + Vector3(0, 0.5, 0), foot + Vector3(0, h * 0.62, 0), 0.06, 0.05, TownKit.BARK, 5))
	bush(k, foot + Vector3(0, h * 0.5, 0), Vector3(0.95, 0.75, 0.95), cols, 4, 1.0)
	bush(k, foot + Vector3(0, h * 0.82, 0), Vector3(0.7, 0.62, 0.7), cols, 4, 2.0)


## A small tree of `n` round clouds, for a roof garden.
static func sapling(k: TownKit, foot: Vector3, h: float, col: Color, top: Color, n := 3) -> void:
	k.of(TownKit.PAINT, func() -> void: k.tube([foot, foot + Vector3(0.05 * h, h * 0.35, 0), foot + Vector3(0, h * 0.7, 0)], [0.06 * h, 0.04 * h, 0.03 * h], TownKit.BARK, 5))
	for i in n:
		var a := i * 2.3
		k.foliage(foot + Vector3(cos(a) * h * 0.2, h * (0.62 + 0.16 * i), sin(a) * h * 0.14), Vector3.ONE * h * (0.52 - 0.05 * i), top.lerp(col, 0.25 * (n - 1 - i)), col, 3.6, a, 8, 5)


## A spotted mushroom: the kit's in a third of the corners.
static func toadstool(k: TownKit, foot: Vector3, r: float, h: float, cap: Color, turn := 0.0) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.post(foot, foot + Vector3(0, h * 0.75, 0), r * 0.32, r * 0.2, TownKit.IVORY, 6)
		k.ball(foot + Vector3(0, h * 0.78, 0), Vector3(r * 2.0, r * 1.25, r * 2.0), cap.lightened(0.16), cap.darkened(0.18), 9, 5)
		for i in 5:
			var a := turn + TAU * i / 5.0
			var out := Vector3(cos(a) * 0.72, 0.68, sin(a) * 0.72)
			disc(k, foot + Vector3(0, h * 0.78, 0) + out * Vector3(r, r * 0.66, r), Basis.looking_at(-out, Vector3.UP), r * 0.17, Color("fffaf0"), Color("fffaf0"), 5))


# --- Roofs and additions ----------------------------------------------------------------------

## A hipped roof: from `w` x `d` at the eave (y 0 of `c`) swooping up to `tw` x `td` at `h`.
static func hip(k: TownKit, c: Vector3, w: float, d: float, h: float, tw: float, td: float, cols: Array, swoop := 0.35, trim := TownKit.TRIM_GOLD) -> void:
	var rows := 4
	var place := func(sx: float, sz: float, t: float) -> Vector3:
		var e := 1.0 - pow(1.0 - t, 1.0 + swoop)
		return c + Vector3(sx * lerpf(w, tw, e) * 0.5, h * pow(t, 1.0 + swoop * 0.7), sz * lerpf(d, td, e) * 0.5)
	k.of(TownKit.SHINGLE, func() -> void:
		var ends := [[Vector2(-1, 1), Vector2(1, 1)], [Vector2(1, 1), Vector2(1, -1)], [Vector2(1, -1), Vector2(-1, -1)], [Vector2(-1, -1), Vector2(-1, 1)]]
		for f in 4:
			var a: Vector2 = ends[f][0]
			var b: Vector2 = ends[f][1]
			var long := w if f % 2 == 0 else d
			patch(k, 2, rows, func(u: float, t: float) -> Vector3:
				var s := a.lerp(b, u)
				return place.call(s.x, s.y, t), cols[0], cols[1], Vector2(roundf(long / 0.62), h * 1.25 / 0.5)))
	k.of(TownKit.PAINT, func() -> void:
		k.quad(c + Vector3(-tw * 0.5, h, -td * 0.5), c + Vector3(tw * 0.5, h, -td * 0.5), c + Vector3(tw * 0.5, h, td * 0.5), c + Vector3(-tw * 0.5, h, td * 0.5), (cols[1] as Color).lightened(0.1))
		k.quad(c + Vector3(-w * 0.5, -0.02, d * 0.5), c + Vector3(w * 0.5, -0.02, d * 0.5), c + Vector3(w * 0.5, -0.02, -d * 0.5), c + Vector3(-w * 0.5, -0.02, -d * 0.5), (cols[0] as Color).darkened(0.45))
		for s: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			var pts := []
			for j in rows + 1:
				pts.append(place.call(s.x, s.y, float(j) / rows))
			k.tube(pts, [0.1, 0.09, 0.09, 0.08, 0.08], (cols[0] as Color).darkened(0.15), 4))
	k.of(TownKit.GOLD, func() -> void:
		var line := []
		for s: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1)]:
			line.append(place.call(s.x, s.y, 0.0))
		for i in 4:
			k.post(line[i], line[i + 1], 0.08, 0.08, trim, 4))


## A big gabled roof, its gable to the front (+z): the kit's in two fifths of the corners.
static func gable(k: TownKit, c: Vector3, w: float, d: float, h: float, cols: Array, trim := TownKit.TRIM_GOLD, swoop := 0.32, over := 0.4) -> void:
	var hw := w * 0.5 + over
	var hd := d * 0.5 + over
	var spot := func(s: float, t: float, z: float) -> Vector3:
		return c + Vector3(s * hw * (1.0 - t), h * (t - swoop * sin(t * PI) * 0.5) + 0.10 * h * z * z + swoop * 0.5 * pow(1.0 - t, 4.0), z * hd)
	for s: float in [-1.0, 1.0]:
		k.of(TownKit.SHINGLE, func() -> void:
			patch(k, 2, 5, func(u: float, t: float) -> Vector3: return spot.call(s, t, (1.0 - 2.0 * u) * s), cols[0], cols[1], Vector2(roundf(2.0 * hd / 0.6), Vector2(hw, h).length() / 0.5)))
		k.of(TownKit.GOLD, func() -> void:
			for z: float in [-1.0, 1.0]:
				var pts := []
				for j in 6:
					pts.append(spot.call(s, j / 5.0, z))
				k.tube(pts, [0.09, 0.09, 0.09, 0.09, 0.09, 0.09], trim, 4 if z > 0.0 else 3)
			k.tube([spot.call(s, 0.0, -1.0), spot.call(s, 0.0, 0.0), spot.call(s, 0.0, 1.0)], [0.07, 0.07, 0.07], trim, 3))
	k.of(TownKit.PAINT, func() -> void: k.tube([spot.call(1.0, 1.0, -1.0), spot.call(1.0, 1.0, 0.0), spot.call(1.0, 1.0, 1.0)], [0.14, 0.14, 0.14], (cols[0] as Color).darkened(0.15), 4))
	k.of(TownKit.GOLD, func() -> void: k.ball((spot.call(1.0, 1.0, 1.0) as Vector3) + Vector3(0, 0.16, 0), Vector3.ONE * 0.34, trim, Color(0, 0, 0, 0), 6, 4))


## A small gabled roof (a dormer's, a porch's): the kit's in a fifth of the corners.
static func little_gable(k: TownKit, c: Vector3, w: float, d: float, h: float, cols: Array, trim := TownKit.TRIM_GOLD) -> void:
	k.of(TownKit.SHINGLE, func() -> void:
		for s: float in [-1.0, 1.0]:
			patch(k, 1, 3, func(u: float, t: float) -> Vector3:
				return c + Vector3(s * w * 0.5 * (1.0 - t), h * (t - 0.14 * sin(t * PI)), (0.5 - u) * d * s), cols[0], cols[1], Vector2(maxf(2.0, roundf(d / 0.55)), Vector2(w * 0.5, h).length() / 0.45)))
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			var pts := []
			for j in 4:
				var t := j / 3.0
				pts.append(c + Vector3(s * w * 0.5 * (1.0 - t), h * (t - 0.14 * sin(t * PI)), d * 0.5))
			k.tube(pts, [0.06, 0.06, 0.06, 0.06], trim, 4)
		k.ball(c + Vector3(0, h + 0.08, d * 0.5), Vector3.ONE * 0.22, trim, Color(0, 0, 0, 0), 5, 3))


## A dormer on a roof: its window's foot at `pos`, reaching `deep` back into the roof.
static func dormer(k: TownKit, pos: Vector3, yaw: float, w: float, h: float, deep: float, wall: Color, cols: Array, frame := WOOD) -> void:
	k.on(pos, yaw, func() -> void:
		k.block(Vector3(0, h * 0.5, -deep * 0.5), Vector3(w, h, deep), wall, TownKit.PAINT)
		k.gable_wall(Vector3(0, h, 0), w, w * 0.62, 0.0, wall)
		little_gable(k, Vector3(0, h - 0.06, -deep * 0.5 + 0.14), w + 0.5, deep + 0.3, w * 0.72, cols)
		pane(k, Vector3(0, 0.2, 0), 0.0, w * 0.55, h * 0.88, frame))


## A striped cloth awning: its back edge's middle at `pos`, `w` wide, reaching `d` out and
## `drop` down, a scalloped edge.
static func awning(k: TownKit, pos: Vector3, yaw: float, w: float, d: float, drop: float, a: Color, b: Color, n := 9) -> void:
	k.on(pos, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			for i in n:
				var x0 := (float(i) / n - 0.5) * w
				var x1 := (float(i + 1) / n - 0.5) * w
				var col := a if i % 2 == 0 else b
				var my := -drop * 0.36
				var mz := d * 0.52
				k.quad(Vector3(x0, 0, 0), Vector3(x1, 0, 0), Vector3(x1, my, mz), Vector3(x0, my, mz), col.lightened(0.08), col)
				k.quad(Vector3(x0, my, mz), Vector3(x1, my, mz), Vector3(x1, -drop, d), Vector3(x0, -drop, d), col, col)
				var e := (x1 - x0) * 0.2
				k.quad(Vector3(x0, -drop, d), Vector3(x1, -drop, d), Vector3(x1 - e, -drop - 0.32, d + 0.03), Vector3(x0 + e, -drop - 0.32, d + 0.03), col.darkened(0.04), col.darkened(0.12))
			for s: float in [-1.0, 1.0]:
				k.post(Vector3(s * w * 0.49, -drop - 0.3, 0.05), Vector3(s * w * 0.49, -drop, d - 0.06), 0.035, 0.03, IRON, 4)))


## A wooden balcony: its floor's back edge at `pos`, slats, a rail, brackets under it.
static func balcony(k: TownKit, pos: Vector3, yaw: float, w: float, d: float, col := WOOD, rail := TownKit.IVORY, h := 0.85) -> void:
	k.on(pos, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.box(Vector3(0, -0.08, d * 0.5), Vector3(w, 0.16, d), col, Basis.IDENTITY, 0.25)
			for s: float in [-1.0, 1.0]:
				k.tube([Vector3(s * w * 0.4, -0.9, 0.02), Vector3(s * w * 0.4, -0.5, d * 0.35), Vector3(s * w * 0.4, -0.14, d * 0.85)], [0.09, 0.08, 0.07], col.darkened(0.15), 3)
				k.post(Vector3(s * w * 0.5, -0.1, d - 0.06), Vector3(s * w * 0.5, h + 0.1, d - 0.06), 0.09, 0.08, rail, 4)
				k.post(Vector3(s * w * 0.5, h, 0), Vector3(s * w * 0.5, h, d), 0.055, 0.055, rail, 4)
				k.quad(Vector3(s * w * 0.5, h * 0.5, 0), Vector3(s * w * 0.5, h * 0.5, d), Vector3(s * w * 0.5, h * 0.4, d), Vector3(s * w * 0.5, h * 0.4, 0), rail.darkened(0.08))
			k.box(Vector3(0, h, d - 0.06), Vector3(w, 0.1, 0.12), rail)
			var n := int(w / 0.36)
			for i in n:
				var x := (float(i + 0.5) / n - 0.5) * w
				# Turned slats: narrow at the ends, round in the middle.
				k.quad(Vector3(x - 0.04, h, d - 0.05), Vector3(x + 0.04, h, d - 0.05), Vector3(x + 0.1, h * 0.42, d - 0.05), Vector3(x - 0.1, h * 0.42, d - 0.05), rail.darkened(0.04))
				k.tri(Vector3(x - 0.1, h * 0.42, d - 0.05), Vector3(x + 0.1, h * 0.42, d - 0.05), Vector3(x, 0, d - 0.05), rail.darkened(0.04), rail.darkened(0.04), rail.darkened(0.12))))


## A chimney with a pot and three puffs of smoke.
static func chimney(k: TownKit, foot: Vector3, w: float, h: float, col: Color, smoke := true) -> void:
	k.block(foot + Vector3(0, h * 0.5, 0), Vector3(w, h, w), col, TownKit.STONE, 0.86)
	k.of(TownKit.PAINT, func() -> void:
		k.box(foot + Vector3(0, h, 0), Vector3(w * 1.2, 0.18, w * 1.2), col.darkened(0.2))
		k.lathe(foot + Vector3(0, h, 0), [[w * 0.26, 0.0], [w * 0.2, 0.5], [w * 0.26, 0.55]], Color("e0805a"), 7))
	if smoke:
		puffs(k, foot + Vector3(0, h + 0.8, 0), 0.55, 3, Color("fbf4ff"))


## Smoke as a rising line of round clouds.
static func puffs(k: TownKit, from: Vector3, size: float, n: int, col: Color) -> void:
	var free := k.sway
	k.sway = 2.0
	k.of(TownKit.PAINT, func() -> void:
		for i in n:
			var s := size * (1.0 + i * 0.42)
			k.ball(from + Vector3(sin(i * 1.4) * 0.2 + i * i * 0.12, i * size * 1.15, 0.1 * i), Vector3(s * 1.15, s, s), col, col.darkened(0.14), 7, 4))
	k.sway = free


## The moulding between two floors of a `w` x `d` house: a painted band with a gold line.
static func band(k: TownKit, c: Vector3, w: float, d: float, col: Color, high := 0.26, gold := true) -> void:
	k.of(TownKit.PAINT, func() -> void: k.box(c, Vector3(w, high, d), col, Basis.IDENTITY, 0.2))
	if gold:
		k.of(TownKit.GOLD, func() -> void:
			var z := d * 0.5 + 0.02
			k.quad(c + Vector3(-w * 0.5, 0.05, z), c + Vector3(w * 0.5, 0.05, z), c + Vector3(w * 0.5, -0.03, z), c + Vector3(-w * 0.5, -0.03, z), TownKit.TRIM_GOLD))


# --- Signs and lanterns -----------------------------------------------------------------------


## A paper lantern hanging from `hook`: `shape` 0 round, 1 long, 2 wide. One skin from cap to
## cap, gold at both ends, a tassel under it.
static func paper(k: TownKit, hook: Vector3, size: float, col: Color, shape := 0, glow := false, cord := 0.2, sides := 7) -> void:
	var s: Vector3 = [Vector3(0.68, 0.64, 0.68), Vector3(0.50, 0.86, 0.50), Vector3(0.88, 0.54, 0.88)][shape] * size
	var c := hook - Vector3(0, cord + s.y * 0.5, 0)
	var free := k.sway
	k.sway = 0.7
	var gold := Color("ffc84a")
	k.of(TownKit.WINDOW, func() -> void:
		var base := k.v.size()
		var rows := [[0.12, 0.5, gold.darkened(0.15)], [0.2, 0.42, gold], [0.4, 0.33, col.lightened(0.28)], [0.5, 0.02, col.lightened(0.14)], [0.4, -0.32, col.darkened(0.06)], [0.2, -0.42, gold], [0.12, -0.5, gold.darkened(0.15)]]
		for r: Array in rows:
			for i in sides + 1:
				var a := TAU * i / sides
				var out := Vector3(cos(a), 0, sin(a))
				k._p(c + Vector3(out.x * s.x * float(r[0]), s.y * float(r[1]), out.z * s.z * float(r[0])), (out * 0.5 + Vector3(0, float(r[1]), 0)).normalized(), r[2])
		for j in rows.size() - 1:
			for i in sides:
				var q := base + j * (sides + 1) + i
				k._face(q, q + sides + 1, q + sides + 2, q + 1))
	k.of(TownKit.PAINT, func() -> void:
		if cord > 0.0:
			k.tri(hook, c + Vector3(0.02, s.y * 0.45, 0), c + Vector3(-0.02, s.y * 0.45, 0), WOOD_LOW, WOOD_LOW, WOOD_LOW)
		var foot := c - Vector3(0, s.y * 0.46, 0)
		k.tri(foot, foot + Vector3(0.09, -0.42, 0) * size, foot + Vector3(-0.09, -0.42, 0) * size, col.darkened(0.1), col.lightened(0.3), col.lightened(0.3)))
	k.sway = free
	if glow:
		k.light(c, col.lerp(TownKit.WARM_LIGHT, 0.35), 0.8 * size)


## A sign's iron arm out of a wall facing +z at `pos`, `out` long; `draw` hangs under it,
## turned so that its front (+z) looks west along the street from the north side.
static func arm(k: TownKit, pos: Vector3, out: float, draw: Callable, turn := -PI * 0.5) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.post(pos, pos + Vector3(0, 0, out), 0.06, 0.05, IRON, 5)
		k.tube([pos + Vector3(0, -0.75, 0.03), pos + Vector3(0, -0.55, out * 0.35), pos + Vector3(0, -0.06, out * 0.62)], [0.045, 0.045, 0.035], IRON, 4))
	k.of(TownKit.GOLD, func() -> void: k.ball(pos + Vector3(0, 0, out + 0.05), Vector3.ONE * 0.2, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 6, 4))
	k.on(pos + Vector3(0, 0, out * 0.62), turn, draw)


## A name board on a wall facing +z, `w` wide: painted wood in a gold frame.
static func board(k: TownKit, c: Vector3, w: float, h: float, col: Color, frame := TownKit.TRIM_GOLD, depth := 0.14) -> void:
	k.of(TownKit.PAINT, func() -> void: k.box(c, Vector3(w, h, depth), col, Basis.IDENTITY, 0.18))
	k.of(TownKit.GOLD, func() -> void:
		var z := depth * 0.5
		var q := [Vector3(-w * 0.5, h * 0.5, z), Vector3(w * 0.5, h * 0.5, z), Vector3(w * 0.5, -h * 0.5, z), Vector3(-w * 0.5, -h * 0.5, z)]
		for i in 4:
			k.post(c + (q[i] as Vector3), c + (q[(i + 1) % 4] as Vector3), 0.06, 0.06, frame, 4)
			k.ball(c + (q[i] as Vector3), Vector3.ONE * 0.2, frame, Color(0, 0, 0, 0), 5, 3))


## The skin of a paper lantern 1 m high and wide, white: MultiMesh instances give it its
## colour and shape. Ribs show as rows of light and shade.
static func lantern_skin(k: TownKit) -> void:
	k.sway = 0.7
	k.of(TownKit.WINDOW, func() -> void:
		var sides := 7
		var rows := [[0.24, 0.45, 1.0], [0.45, 0.27, 0.94], [0.505, 0.02, 1.0], [0.43, -0.28, 0.9], [0.24, -0.45, 0.82]]
		var base := k.v.size()
		for r: Array in rows:
			for i in sides + 1:
				var a := TAU * i / sides
				var out := Vector3(cos(a), 0, sin(a))
				k._p(out * float(r[0]) + Vector3(0, r[1], 0), (out + Vector3(0, float(r[1]), 0)).normalized(), Color(r[2], r[2], r[2]))
		for j in rows.size() - 1:
			for i in sides:
				var q := base + j * (sides + 1) + i
				k._face(q, q + sides + 1, q + sides + 2, q + 1))


## What is gold on that lantern: its caps, its cord and the tassel.
static func lantern_gold(k: TownKit) -> void:
	k.sway = 0.7
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(Vector3.ZERO, [[0.37, 0.39], [0.10, 0.57]], Color("ffc84a"), 7)
		k.lathe(Vector3.ZERO, [[0.09, -0.57], [0.37, -0.39]], Color("ffb63c"), 7)
		for a: float in [0.0, PI * 0.5]:
			var out := Vector3(cos(a), 0, sin(a))
			k.tri(Vector3(0, -0.5, 0), Vector3(0, -0.95, 0) + out * 0.1, Vector3(0, -0.95, 0) - out * 0.1, Color("ffd766"), Color("ff8a5a"), Color("ff8a5a"))
			k.tri(Vector3(0, 0.85, 0), Vector3(0, 0.5, 0) + out * 0.03, Vector3(0, 0.5, 0) - out * 0.03, WOOD_LOW, WOOD_LOW, WOOD_LOW))


# --- Goods --------------------------------------------------------------------------------------

static func sack(k: TownKit, foot: Vector3, s: float, col := Color("e6cf9f"), fill := Color(0, 0, 0, 0)) -> void:
	k.of(TownKit.PAINT, func() -> void:
		if fill.a > 0.0:
			k.lathe(foot, [[0.30 * s, 0.0], [0.38 * s, 0.18 * s], [0.31 * s, 0.52 * s], [0.36 * s, 0.6 * s], [0.28 * s, 0.58 * s]], col.darkened(0.12), 8, col)
			k.ball(foot + Vector3(0, 0.56 * s, 0), Vector3(0.58, 0.28, 0.58) * s, fill.lightened(0.15), fill, 8, 3)
		else:
			k.lathe(foot, [[0.30 * s, 0.0], [0.39 * s, 0.2 * s], [0.28 * s, 0.56 * s], [0.08 * s, 0.68 * s], [0.18 * s, 0.84 * s]], col.darkened(0.12), 8, col))


## An open crate `w` wide heaped with fruit, tipped toward the street.
static func fruit_crate(k: TownKit, foot: Vector3, yaw: float, w: float, col: Color, tilt := 0.35, seed_value := 0) -> void:
	k.on(foot, Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt), func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			var wood := TownKit.TIMBER.lightened(0.22)
			k.box(Vector3(0, 0.15, 0), Vector3(w, 0.3, w * 0.7), wood, Basis.IDENTITY, 0.2)
			for i in 9:
				var x := (float(i % 3) - 1.0) * w * 0.29
				var z := (float(i / 3) - 1.0) * w * 0.2
				k.ball(Vector3(x, 0.33 + 0.05 * sin(i * 2.3 + seed_value), z), Vector3.ONE * w * 0.31, col.lightened(0.12 + 0.08 * sin(i * 1.9)), col.darkened(0.1), 6, 3)))


## A display of three fruit crates on a trestle, 1 m high at the back.
static func fruit_stand(k: TownKit, foot: Vector3, yaw: float, cols: Array) -> void:
	k.on(foot, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-1.0, 1.0]:
				k.box(Vector3(s * 1.05, 0.27, -0.1), Vector3(0.1, 0.55, 0.6), TownKit.TIMBER, Basis.IDENTITY, 0.25))
		for i in cols.size():
			fruit_crate(k, Vector3((float(i) - (cols.size() - 1) * 0.5) * 0.8, 0.45, 0), 0.0, 0.74, cols[i], 0.42, i))


## A hand cart full of flowers.
static func flower_cart(k: TownKit, foot: Vector3, yaw: float, col: Color, cols: Array) -> void:
	k.on(foot, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.box(Vector3(0, 0.62, 0), Vector3(1.7, 0.36, 0.85), col, Basis.IDENTITY, 0.18, 1.08)
			for s: float in [-1.0, 1.0]:
				k.post(Vector3(-0.8, 0.55, s * 0.36), Vector3(-1.5, 0.82, s * 0.32), 0.04, 0.035, TownKit.TIMBER, 4)
				ring(k, Vector3(0.35, 0.42, s * 0.5), Basis.IDENTITY, 0.36, 0.05, TownKit.TIMBER_LOW, 10)
				for i in 3:
					var a := PI * i / 3.0
					k.post(Vector3(0.35 + cos(a) * 0.36, 0.42 + sin(a) * 0.36, s * 0.5), Vector3(0.35 - cos(a) * 0.36, 0.42 - sin(a) * 0.36, s * 0.5), 0.025, 0.025, TownKit.TRIM_GOLD, 3)
			k.post(Vector3(-0.7, 0.45, 0.3), Vector3(-0.72, 0.0, 0.3), 0.05, 0.04, TownKit.TIMBER, 4))
		for i in 3:
			bush(k, Vector3(-0.5 + i * 0.5, 0.95, 0), Vector3(0.75, 0.55, 0.8), [cols[i % cols.size()], cols[(i + 1) % cols.size()]], 7, i * 1.9))


## A cat asleep on whatever is under `foot`.
static func cat(k: TownKit, foot: Vector3, yaw: float, fur: Color, sitting := true) -> void:
	k.on(foot, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			var belly := fur.lightened(0.45)
			if sitting:
				k.ball(Vector3(0, 0.2, 0), Vector3(0.32, 0.42, 0.38), fur, fur.darkened(0.1), 7, 4)
				k.ball(Vector3(0, 0.2, 0.09), Vector3(0.2, 0.3, 0.24), belly, belly, 6, 3)
				k.tube([Vector3(0.1, 0.06, -0.16), Vector3(0.3, 0.05, 0.0), Vector3(0.22, 0.05, 0.22)], [0.05, 0.05, 0.03], fur.darkened(0.12), 5)
			else:
				k.ball(Vector3(0, 0.13, 0), Vector3(0.52, 0.28, 0.36), fur, fur.darkened(0.1), 7, 4)
			var head := Vector3(0, 0.48, 0.08) if sitting else Vector3(0.24, 0.2, 0.1)
			k.ball(head, Vector3(0.32, 0.27, 0.27), fur, fur.darkened(0.05), 7, 4)
			for s: float in [-1.0, 1.0]:
				k.tri(head + Vector3(s * 0.13, 0.23, 0.0), head + Vector3(s * 0.02, 0.1, 0.03), head + Vector3(s * 0.15, 0.06, 0.03), fur.darkened(0.1), fur, fur)
				k.ball(head + Vector3(s * 0.065, 0.02, 0.125), Vector3(0.04, 0.055, 0.03), Color("2c2440"), Color("2c2440"), 5, 3)
			k.ball(head + Vector3(0, -0.04, 0.13), Vector3(0.1, 0.07, 0.06), belly, belly, 5, 3)))


## For walls that lie in shade: their paint becomes the shader's kind 4 at the lightest spot
## of a leaf, a fifth lighter and with a soft light of its own. The south side's fronts look
## north, so all of it but its sunny backs; of the north side only the `backs`.
static func lift(k: TownKit, backs := false) -> void:
	var paint := PackedByteArray()
	for u in k.uv:
		paint.append(1 if u.x == TownKit.PAINT else 0)
	for t in range(0, k.ix.size(), 3):
		var a := k.ix[t]
		var b := k.ix[t + 1]
		var c := k.ix[t + 2]
		if paint[a] == 0:
			continue
		var flat := k.n[a].is_equal_approx(k.n[b]) and k.n[a].is_equal_approx(k.n[c])
		if (not flat or k.n[a].z > -0.35) if backs else (flat and k.n[a].z > 0.35):
			continue
		for i: int in [a, b, c]:
			k.uv[i].x = TownKit.LEAF
			k.uv2[i] = Vector2(12.5, 0.02)
