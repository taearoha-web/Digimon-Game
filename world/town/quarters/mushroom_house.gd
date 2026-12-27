extends RefCounted
## Mushroom houses for the lake village: caps with spots and gills, stems to live in, round
## doors and windows, balconies, stairs, and what stands about a home. Everything is drawn
## with the TownKit `k` handed in; a `profile` is a stem's outline, [radius, height] from the
## foot up, and an angle 0 on it looks at the front (+z), PI/2 at +x.

const Wild := preload("res://world/town/quarters/wild_kit.gd")

## Caps, dark at the rim and light at the top.
const RED := [Color("ea4a5c"), Color("ffb59c")]
const VIOLET := [Color("a47cec"), Color("ead8ff")]
const TEAL := [Color("3fb8a6"), Color("c4f8e2")]
const HONEY := [Color("fbbc4c"), Color("fff3c4")]
const ROSE := [Color("f682ab"), Color("ffe0ea")]
const AZURE := [Color("62a4f2"), Color("cfefff")]
## The rings of spots on a cap: how far up 0..1, how many, how big for its radius.
const BANDS := [[0.13, 8, 0.125], [0.34, 6, 0.16], [0.58, 5, 0.12], [0.82, 3, 0.10]]
const FEW := [[0.22, 5, 0.17], [0.62, 3, 0.15]]
const DOTS := Color("fffaf0")
const PLASTER := Color("fff6e4")
const FRAME := Color("b57f55")
const PLANK := Color("c59566")
const GILLS := Color("ffd9b8")


## `c` a shade paler: the town's paint dries darker and stronger than the colour asked for.
static func pale(c: Color, much := 0.62) -> Color:
	return Color(pow(c.r, much), pow(c.g, much), pow(c.b, much), c.a)


static func turn_to(a: float) -> Basis:
	return Basis(Vector3.UP, a)


## The stem's radius at height `y`.
static func wide_at(profile: Array, y: float) -> float:
	for i in profile.size() - 1:
		if y <= float(profile[i + 1][1]):
			return lerpf(profile[i][0], profile[i + 1][0], clampf((y - float(profile[i][1])) / maxf(0.001, float(profile[i + 1][1]) - float(profile[i][1])), 0.0, 1.0))
	return float(profile[profile.size() - 1][0])


## A point on the stem at angle `a`, height `y`, `out` metres off the wall.
static func on_wall(profile: Array, a: float, y: float, out := 0.0) -> Vector3:
	var r := wide_at(profile, y) + out
	return Vector3(sin(a) * r, y, cos(a) * r)


# --- Caps and stems ---------------------------------------------------------------------------

static func _cap_at(r: float, h: float, o: Dictionary, a: float, t: float) -> Vector3:
	var e := t * PI * 0.5
	var rim := (1.0 - t) * (1.0 - t)
	var ripple := (sin(a * 3.0 + float(o.phase)) + 0.6 * sin(a * 5.0 + float(o.phase) * 2.0)) * float(o.wave) * rim
	var rad := r * pow(maxf(cos(e), 0.0), float(o.full)) * (1.0 + 0.5 * ripple)
	var y := h * pow(sin(e), float(o.rise)) + r * ripple - float(o.droop) * r * rim * rim
	return Vector3(sin(a) * rad, y, cos(a) * rad) + (o.lean as Vector3) * t * t


## A mushroom cap, its rim at the height of `centre`, `r` wide and `h` high. Options: "full"
## (below 1 round shoulders, above 1 a pointed hat), "rise", "wave", "droop" (how far the
## rim hangs), "lean" (where its top bends to), "neck" (the stem's radius under it),
## "phase", "sides", "rows", "dots" (their size, 0 none), "dot" (their colour), "gills",
## "bands" (BANDS, or FEW on small ones), "dormers": round windows in the cap under small hoods, each [angle, how far up 0..1, size].
static func cap(k: TownKit, centre: Vector3, r: float, h: float, cols: Array, options := {}) -> void:
	var o := {"full": 0.85, "rise": 1.0, "wave": 0.035, "droop": 0.10, "lean": Vector3.ZERO, "neck": r * 0.42, "phase": 0.0, "sides": 22, "rows": 8, "dots": 1.0, "dot": DOTS, "gills": GILLS, "dormers": [], "bands": BANDS}
	o.merge(options, true)
	var own := cols
	cols = [pale(cols[0]), pale(cols[1])]
	var sides: int = o.sides
	var rows: int = o.rows
	var was := k.kind
	k.kind = TownKit.PAINT
	var base := k.v.size()
	for j in rows + 1:
		var t := pow(float(j) / rows, 0.85)
		# Light at the rolled rim, full colour above it, paling to the crown.
		var tone := (cols[0] as Color).lerp(cols[1], 0.42 * (1.0 - smoothstep(0.0, 0.20, t)) + smoothstep(0.22, 1.0, t))
		for i in sides + 1:
			var a := TAU * i / sides
			var p := _cap_at(r, h, o, a, t)
			var normal := Vector3.UP
			if j < rows:
				normal = (_cap_at(r, h, o, a + 0.05, t) - p).cross(_cap_at(r, h, o, a, t + 0.03) - p).normalized()
				if normal.y < 0.0 and t > 0.3:
					normal = -normal
			k._p(centre + p, normal, tone)
	for j in rows:
		for i in sides:
			var q := base + j * (sides + 1) + i
			k._face(q, q + sides + 1, q + sides + 2, q + 1)
	# Under it: a rolled lip and the gills, warm from the lamps below.
	base = k.v.size()
	var count := float(sides) * 2.0
	var gills: Color = o.gills
	for i in sides + 1:
		var a := TAU * i / sides
		var p := _cap_at(r, h, o, a, 0.0)
		var out := Vector3(sin(a), 0, cos(a))
		k._p(centre + p, Vector3.DOWN, (cols[0] as Color).darkened(0.12))
		k._p(centre + Vector3(p.x * 0.93, p.y - 0.035 * r, p.z * 0.93), Vector3.DOWN, gills, Vector2(count * i / sides, 0.30))
		k._p(centre + out * float(o.neck) + Vector3(0, h * 0.16, 0), Vector3.DOWN, gills.darkened(0.22), Vector2(count * i / sides, 0.30))
	for i in sides:
		var q := base + i * 3
		k._face(q, q + 3, q + 4, q + 1)
		k._face(q + 1, q + 4, q + 5, q + 2)
	if float(o.dots) > 0.0:
		var seed_value := float(o.phase) + r
		for band: Array in o.bands:
			for i in int(band[1]):
				var a: float = TAU * (i + 0.45 * Wild.dice(i, seed_value + float(band[0]))) / int(band[1]) + float(band[0]) * 9.0
				var size: float = r * float(band[2]) * float(o.dots) * (0.65 + 0.6 * Wild.dice(i + 7, seed_value + float(band[0])))
				var up := float(band[0]) + 0.07 * (Wild.dice(i + 3, seed_value) - 0.5)
				var free := true
				for d: Array in o.dormers:
					free = free and _cap_at(r, h, o, a, up).distance_to(_cap_at(r, h, o, d[0], d[1])) > float(d[2]) * 1.5 + size
				if free:
					_dot(k, centre, r, h, o, a, up, size)
	for d: Array in o.dormers:
		var turn := turn_to(d[0])
		var size: float = d[2]
		var spot := centre + _cap_at(r, h, o, d[0], d[1]) + turn * Vector3(0, size * 0.55, size * 0.55)
		k.of(TownKit.PAINT, func() -> void: k.lathe(spot, [[size * 1.02, -size * 2.4], [size * 1.02, 0.0]], PLASTER, 12, Color(0, 0, 0, 0), false, _out(turn)))
		window(k, spot, turn, size)
		k.on(spot + turn * Vector3(0, size * 0.70, -size * 0.35), turn * Basis(Vector3.RIGHT, 0.12), func() -> void: cap(k, Vector3.ZERO, size * 1.75, size * 1.0, own, {"sides": 12, "rows": 4, "dots": 0.0, "neck": size * 0.6, "wave": 0.0}))
	k.kind = was


## One raised spot lying on a cap.
static func _dot(k: TownKit, centre: Vector3, r: float, h: float, o: Dictionary, a: float, t: float, size: float) -> void:
	var p := _cap_at(r, h, o, a, t)
	var up := _cap_at(r, h, o, a, t + 0.04) - p
	var along := _cap_at(r, h, o, a + 0.06, t) - p
	var normal := along.cross(up).normalized()
	along = along.normalized()
	up = normal.cross(along).normalized() * -1.0
	var col: Color = o.dot
	var hub := k._p(centre + p + normal * size * 0.26, normal, col)
	var n := 9 if size > 0.55 else 7
	for ring: Array in [[0.68, 0.18, 0.4], [1.0, -0.22, 1.2]]:
		for i in n:
			var b := TAU * i / n
			var out := along * cos(b) + up * sin(b)
			k._p(centre + p + out * size * float(ring[0]) + normal * size * float(ring[1]), (normal + out * float(ring[2])).normalized(), col.darkened(0.04 if ring[0] < 0.9 else 0.16))
	for i in n:
		var j := (i + 1) % n
		k.ix.append_array(PackedInt32Array([hub, hub + 1 + i, hub + 1 + j, hub + 1 + i, hub + 1 + n + i, hub + 1 + n + j, hub + 1 + i, hub + 1 + n + j, hub + 1 + j]))


## The stem as a wall, a belt of field stones round its foot.
static func stem(k: TownKit, profile: Array, col := PLASTER, sides := 16, foot := 0.55) -> void:
	k.tower(Vector3.ZERO, profile, col, TownKit.PAINT, sides, col.lightened(0.25))
	if foot > 0.0:
		var r := wide_at(profile, 0.0)
		k.tower(Vector3.ZERO, [[r + 0.20, 0.0], [r + 0.16, foot * 0.8], [r + 0.02, foot]], Wild.STONE_COL, TownKit.STONE, sides)


# --- Openings ---------------------------------------------------------------------------------

## The way from a flat round shape's axis (up) to a wall's (out).
static func _out(turn: Basis) -> Basis:
	return turn * Basis(Vector3.RIGHT, PI * 0.5)


## A round lit window `r` wide each way, with its frame, bars and a box of flowers.
static func window(k: TownKit, pos: Vector3, turn: Basis, r: float, frame := FRAME, box_of: Array = [], glass := TownKit.WARM_LIGHT) -> void:
	k.of(TownKit.WINDOW, func() -> void:
		var hub := k._p(pos + turn * Vector3(0, 0, 0.05), turn * Vector3(0, 0, 1), glass.lightened(0.35))
		for i in 11:
			var a := -TAU * i / 10.0
			k._p(pos + turn * Vector3(cos(a) * r, sin(a) * r, 0.05), turn * Vector3(0, 0, 1), glass.darkened(0.10))
		for i in 10:
			k.ix.append_array(PackedInt32Array([hub, hub + 1 + i, hub + 2 + i])))
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(pos, [[r * 0.94, 0.04], [r * 1.02, 0.15], [r * 1.20 + 0.03, 0.12], [r * 1.24 + 0.04, -0.22]], frame, 10, Color(0, 0, 0, 0), false, _out(turn))
		k.box(pos + turn * Vector3(0, 0, 0.08), Vector3(0.05, r * 1.9, 0.05), frame, turn, 0.0)
		k.box(pos + turn * Vector3(0, 0, 0.08), Vector3(r * 1.9, 0.05, 0.05), frame, turn, 0.0)
		if not box_of.is_empty():
			k.box(pos + turn * Vector3(0, -r - 0.16, 0.24), Vector3(r * 2.1, 0.22, 0.32), frame.lightened(0.08), turn)
			for i in 5:
				var x := (i - 2) * r * 0.42
				k.ball(pos + turn * Vector3(x, -r + 0.02 + 0.05 * (i % 2), 0.27), Vector3(0.24, 0.22, 0.26), TownKit.GRASS, TownKit.GRASS_LOW, 5, 3)
				k.ball(pos + turn * Vector3(x + 0.05, -r + 0.13 + 0.05 * (i % 2), 0.34), Vector3.ONE * 0.15, box_of[i % box_of.size()], Color(0, 0, 0, 0), 5, 3))


## A big round door of planks in a gold-edged frame, its own little window and a knob in the
## middle, half-round steps before it.
static func door(k: TownKit, pos: Vector3, turn: Basis, r: float, col: Color, frame := FRAME, steps := 2) -> void:
	var mid := pos + turn * Vector3(0, r + 0.12, 0)
	var facing := turn * Vector3(0, 0, 1)
	var thick := clampf(r * r, 0.45, 1.0)
	k.of(TownKit.WOOD, func() -> void:
		var hub := k._p(mid + facing * 0.08, facing, col.lightened(0.14), Vector2(20.0, r))
		for i in 17:
			var a := -TAU * i / 16.0
			k._p(mid + turn * Vector3(cos(a) * r, sin(a) * r, 0.08), facing, col.darkened(0.06 - 0.10 * sin(a)), Vector2(20.0 + cos(a) * r / 0.30, r + sin(a) * r))
		for i in 16:
			k.ix.append_array(PackedInt32Array([hub, hub + 1 + i, hub + 2 + i])))
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(mid, [[r * 0.97, 0.06], [r + 0.03, 0.10 + 0.16 * thick], [r + 0.20 * thick, 0.08 + 0.16 * thick], [r + 0.26 * thick, -0.45 * thick]], frame, 15, Color(0, 0, 0, 0), false, _out(turn))
		for i in steps:
			k.lathe(pos + facing * 0.12, [[r * 1.05 + 0.34 * (steps - i), 0.12 * i - 0.02], [r * 1.02 + 0.34 * (steps - i), 0.12 * (i + 1)], [0.0, 0.12 * (i + 1) + 0.01]], Wild.STONE_LOW, 14, Wild.STONE_COL.lightened(0.2), true))
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(mid, [[r * 0.90, 0.09], [r * 0.93, 0.13], [r * 0.985, 0.09]], TownKit.TRIM_GOLD, 13, Color(0, 0, 0, 0), false, _out(turn))
		k.ball(mid + turn * Vector3(r * 0.55, -r * 0.1, 0.16), Vector3.ONE * 0.17, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 7, 5)
		for s: float in [-0.42, 0.42]:
			k.box(mid + turn * Vector3(-r * 0.42, s * r, 0.10), Vector3(r * 0.75, 0.09, 0.03), TownKit.TRIM_GOLD, turn, 0.0))
	window(k, mid + turn * Vector3(0, r * 0.32, 0.06), turn, r * 0.24, frame.darkened(0.1))


## A little cap on two bent stems over a door, a lantern under it.
static func porch(k: TownKit, pos: Vector3, turn: Basis, w: float, h: float, cols: Array, dots := 1.0) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.tube([pos + turn * Vector3(s * w * 0.56, 0, 0.85), pos + turn * Vector3(s * w * 0.62, h * 0.5, 0.95), pos + turn * Vector3(s * w * 0.40, h * 1.02, 0.45)], [0.13, 0.09, 0.10], TownKit.IVORY.darkened(0.08), 6, TownKit.IVORY))
	k.on(pos + turn * Vector3(0, h, 0.25), turn, func() -> void: cap(k, Vector3.ZERO, w * 0.82, w * 0.42, cols, {"neck": 0.1, "sides": 14, "rows": 5, "dots": dots * 1.2, "bands": FEW, "wave": 0.02}))
	k.lantern(pos + turn * Vector3(w * 0.42, h - 0.05, 0.85), TownKit.WARM_LIGHT, 0.8)


## A crooked chimney of field stones with a little cap of its own and puffs of smoke.
static func chimney(k: TownKit, pos: Vector3, h: float, lean: Vector3, cols: Array, r := 0.34) -> void:
	k.on(pos, Basis(Quaternion(Vector3.UP, (Vector3.UP + lean).normalized())), func() -> void:
		k.tower(Vector3.ZERO, [[r * 1.15, -0.5], [r, h * 0.5], [r * 1.05, h]], Wild.STONE_COL, TownKit.STONE, 8)
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3(0, h, 0), [[r * 1.3, 0.0], [r * 1.35, 0.14], [r * 0.6, 0.16]], Wild.STONE_LOW, 8, Wild.STONE_COL)
			for i in 3:
				k.post(Vector3(cos(TAU * i / 3.0) * r, h + 0.1, sin(TAU * i / 3.0) * r), Vector3(cos(TAU * i / 3.0) * r, h + 0.42, sin(TAU * i / 3.0) * r), 0.04, 0.04, Color("7d553c"), 4)
			k.lathe(Vector3(0, h + 0.4, 0), [[r * 0.2, 0.05], [r * 1.7, -0.06], [r * 1.5, r * 0.5], [0.0, r * 1.05]], cols[0], 9, cols[1])))


# --- Balconies and stairs ---------------------------------------------------------------------

## A round balcony from angle `a0` to `a1` at height `y`, planks on ivory brackets, its rail
## with gold knobs.
static func balcony(k: TownKit, profile: Array, y: float, deep: float, a0: float, a1: float, col := PLANK, rail := TownKit.IVORY) -> void:
	var r0 := wide_at(profile, y) - 0.1
	var r1 := r0 + deep + 0.1
	var n := maxi(4, int(ceil((a1 - a0) * r1 / 0.9)))
	var spot := func(a: float, r: float, at_y: float) -> Vector3: return Vector3(sin(a) * r, at_y, cos(a) * r)
	for i in n:
		var a := lerpf(a0, a1, float(i) / n)
		var b := lerpf(a0, a1, float(i + 1) / n)
		k.of(TownKit.PAINT, func() -> void:
			var tone := col.lightened(0.18 + 0.12 * (i % 2))
			k.quad(spot.call(a, r0, y), spot.call(b, r0, y), spot.call(b, r1, y), spot.call(a, r1, y), tone)
			k.quad(spot.call(a, r1, y), spot.call(b, r1, y), spot.call(b, r1, y - 0.2), spot.call(a, r1, y - 0.2), col, col.darkened(0.2))
			k.quad(spot.call(a, r1, y - 0.2), spot.call(b, r1, y - 0.2), spot.call(b, r0, y - 0.45), spot.call(a, r0, y - 0.45), col.darkened(0.12), col.darkened(0.2)))
	k.of(TownKit.PAINT, func() -> void:
		var top := []
		var low := []
		var rad := []
		var thin := []
		for i in n + 1:
			var a := lerpf(a0, a1, float(i) / n)
			top.append(spot.call(a, r1 - 0.08, y + 0.86))
			low.append(spot.call(a, r1 - 0.08, y + 0.40))
			rad.append(0.06)
			thin.append(0.035)
			k.lathe(spot.call(a, r1 - 0.08, y), [[0.09, 0.0], [0.05, 0.15], [0.08, 0.45], [0.05, 0.86]], rail, 5)
		k.tube(top, rad, rail, 5)
		k.tube(low, thin, rail, 4))
	k.of(TownKit.GOLD, func() -> void:
		for i in range(0, n + 1, 2):
			k.ball((spot.call(lerpf(a0, a1, float(i) / n), r1 - 0.08, y + 0.98) as Vector3), Vector3.ONE * 0.17, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 5, 4))


## A stair winding round the stem from angle `a0` at `y0` to `a1` at `y1`, `wide` metres.
static func stair(k: TownKit, profile: Array, a0: float, y0: float, a1: float, y1: float, wide: float, col := PLANK, gap := 0.05) -> void:
	var n := int(round(absf(y1 - y0) / 0.24))
	var top := []
	var rad := []
	var way := signf(a1 - a0)
	for i in n:
		var t := (i + 0.5) / n
		var a := lerpf(a0, a1, t)
		var y := lerpf(y0, y1, float(i + 1) / n)
		var r := wide_at(profile, maxf(y, 0.0)) + gap
		var turn := turn_to(a)
		var step := absf(a1 - a0) * (r + wide) / n * 1.12
		k.of(TownKit.PAINT, func() -> void:
			k.box(turn * Vector3(0, y - 0.07, r + wide * 0.5 - 0.1), Vector3(step, 0.14, wide + 0.2), col.lightened(0.16 + 0.10 * (i % 2)), turn, 0.3)
			if i % 3 == 0:
				k.post(turn * Vector3(0, y, r + wide - 0.06), turn * Vector3(0, y + 0.86, r + wide - 0.06), 0.045, 0.04, TownKit.IVORY, 4)
				k.post(turn * Vector3(0, y - 0.1, r + wide * 0.8), turn * Vector3(0, y - 0.75, r - 0.1), 0.05, 0.09, col.darkened(0.1), 4))
		if i % 2 == 0 or i == n - 1:
			top.append(turn * Vector3(0, y + 0.88, r + wide - 0.06))
			rad.append(0.05)
	k.of(TownKit.PAINT, func() -> void: k.tube(top, rad, TownKit.IVORY, 5))
	k.of(TownKit.GOLD, func() -> void: k.ball(turn_to(a0 + way * 0.02) * Vector3(0, y0 + 1.15, wide_at(profile, 0.3) + gap + wide - 0.06), Vector3.ONE * 0.22, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 6, 4))


# --- About the home ---------------------------------------------------------------------------

## A flowering creeper up the wall from angle `a0`, `y0` to `a1`, `y1`.
static func creeper(k: TownKit, profile: Array, a0: float, y0: float, a1: float, y1: float, cols: Array, n := 9) -> void:
	var pts := []
	var rad := []
	for i in n + 1:
		var t := float(i) / n
		pts.append(on_wall(profile, lerpf(a0, a1, t) + 0.10 * sin(t * 9.0), lerpf(y0, y1, t), 0.05))
		rad.append(lerpf(0.07, 0.03, t))
	k.of(TownKit.PAINT, func() -> void: k.tube(pts, rad, Color("6f8a4a"), 4))
	for i in n:
		var p: Vector3 = pts[i + 1]
		k.foliage(p, Vector3.ONE * (0.55 + 0.25 * Wild.dice(i, a0)), TownKit.GRASS, TownKit.GRASS_LOW, 3.0, i, 6, 4)
		k.of(TownKit.PAINT, func() -> void:
			for j in 2:
				var out := Vector3(p.x, 0, p.z).normalized()
				k.ball(p + out * 0.26 + Vector3(0.2 * (j * 2 - 1) * out.z, 0.12 * (j * 2 - 1), 0.2 * (1 - j * 2) * out.x), Vector3.ONE * 0.17, cols[(i + j) % cols.size()], Color(0, 0, 0, 0), 5, 3))


## A mailbox like a small mushroom, its flag up.
static func mailbox(k: TownKit, foot: Vector3, yaw: float, cols: Array) -> void:
	k.on(foot, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.tube([Vector3.ZERO, Vector3(0.05, 0.45, 0), Vector3(0, 0.85, 0)], [0.07, 0.05, 0.05], FRAME, 5)
			k.lathe(Vector3(0, 0.85, 0), [[0.16, 0.0], [0.20, 0.12], [0.18, 0.34]], TownKit.IVORY, 8)
			k.box(Vector3(0, 1.05, 0.19), Vector3(0.2, 0.05, 0.03), Color("7d553c"))
			k.box(Vector3(0.24, 1.18, 0), Vector3(0.03, 0.3, 0.04), FRAME)
			k.box(Vector3(0.24, 1.30, 0.08), Vector3(0.03, 0.12, 0.18), Color("ff5a6a")))
		cap(k, Vector3(0, 1.16, 0), 0.38, 0.28, cols, {"sides": 10, "rows": 4, "dots": 0.0, "neck": 0.1}))


## A washing line from `a` to `b` on two forked poles, the washing moving in the wind.
static func washing(k: TownKit, a: Vector3, b: Vector3, cols: Array, h := 2.1) -> void:
	var across := (b - a).normalized()
	k.of(TownKit.PAINT, func() -> void:
		for foot: Vector3 in [a, b]:
			k.tube([foot, foot + Vector3(0.05, h * 0.6, 0), foot + Vector3(0, h + 0.1, 0)], [0.08, 0.06, 0.05], FRAME, 5)
		var pts := []
		for i in 7:
			var t := i / 6.0
			pts.append(a.lerp(b, t) + Vector3(0, h - 0.9 * t * (1.0 - t), 0))
		k.tube(pts, [0.02, 0.02, 0.02, 0.02, 0.02, 0.02, 0.02], TownKit.IVORY, 3)
		var n := maxi(3, int(a.distance_to(b) / 0.95))
		for i in n:
			var t := (i + 0.75) / (n + 0.5)
			var p := a.lerp(b, t) + Vector3(0, h - 0.9 * t * (1.0 - t), 0)
			var col: Color = cols[i % cols.size()]
			var w := across * 0.34
			var l := Vector3(0, -0.85 if i % 2 else -0.65, 0)
			var base := k.v.size()
			var normal := across.cross(Vector3.UP)
			for j in 3:
				for s: float in [-1.0, 1.0]:
					k._p(p + w * s * (1.0 + 0.10 * j) + l * j * 0.5, normal, col.lightened(0.06 * j), Vector2.ZERO, 1.6 * j)
			k._face(base, base + 1, base + 3, base + 2)
			k._face(base + 2, base + 3, base + 5, base + 4)
			if i % 2:
				for s: float in [-1.0, 1.0]:
					k.tri(p + w * s, p + w * s * 1.7 + l * 0.42, p + w * s + l * 0.36, col, col.darkened(0.08), col))


## A ladder from `foot` up to `top`.
static func ladder(k: TownKit, foot: Vector3, top: Vector3, side: Vector3, col := FRAME) -> void:
	var n := int(foot.distance_to(top) / 0.42)
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.post(foot + side * s * 0.27, top + side * s * 0.22, 0.05, 0.045, col.lightened(0.1), 4)
		for i in range(1, n):
			var p := foot.lerp(top, float(i) / n)
			k.post(p - side * 0.26, p + side * 0.26, 0.032, 0.032, col.lightened(0.25), 4))
