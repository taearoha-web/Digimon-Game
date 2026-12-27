extends RefCounted
## Shapes the academy and the star temple share: rings, stars, runes, books, columns, night
## banners, star domes, moon lamps. Every function draws into the TownKit `k` it is given.
## `turn` is the way a flat shape faces: its +z looks at the viewer, its +y is up; FLOOR
## lays it on the ground.

const FLOOR := Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0))
const GOLD := Color("ffcf5c")
const NIGHT := Color("232a72")
const NIGHT_TOP := Color("5a4ac0")
const STARLIGHT := Color("fff0b8")
const MOONLIGHT := Color("bcd8ff")

## Runes as strokes on a 2 x 3 grid of points (x -1..1, y -1.5..1.5).
const RUNES := [
	[[-0.6, -1.4, -0.6, 1.4], [-0.6, 1.4, 0.7, 0.6], [0.7, 0.6, -0.6, -0.1]],
	[[0.0, -1.4, 0.0, 1.4], [0.0, 1.4, -0.8, 0.5], [0.0, 1.4, 0.8, 0.5]],
	[[-0.7, 1.4, 0.7, 0.3], [0.7, 0.3, -0.7, -0.3], [-0.7, -0.3, 0.7, -1.4]],
	[[-0.7, -1.4, -0.7, 1.4], [0.7, -1.4, 0.7, 1.4], [-0.7, 0.7, 0.7, -0.7]],
	[[0.0, 1.4, 0.8, 0.0], [0.8, 0.0, 0.0, -1.4], [0.0, -1.4, -0.8, 0.0], [-0.8, 0.0, 0.0, 1.4]],
	[[-0.8, -1.4, 0.0, 1.4], [0.0, 1.4, 0.8, -1.4], [-0.4, -0.2, 0.4, -0.2]],
]


## A ring of pipe lying in the plane of `turn`, or a part of one (`from`..`to`, radians);
## `taper` 1 makes it end in points (a crescent).
static func ring(k: TownKit, centre: Vector3, turn: Basis, r: float, thick: float, col: Color, seg := 24, sides := 5, from := 0.0, to := TAU, taper := 0.0) -> void:
	var base := k.v.size()
	for i in seg + 1:
		var f := float(i) / seg
		var a := lerpf(from, to, f)
		var out := turn * Vector3(cos(a), sin(a), 0)
		var t := thick * (1.0 - taper * absf(f * 2.0 - 1.0))
		for j in sides + 1:
			var b := TAU * j / sides
			var normal := out * cos(b) + turn.z * sin(b)
			k._p(centre + out * r + normal * t, normal, col)
	for i in seg:
		for j in sides:
			var q := base + i * (sides + 1) + j
			k._face(q, q + 1, q + sides + 2, q + sides + 1)


## A flat band between two radii (`r0` 0: a disc), coloured from the inside out.
static func band(k: TownKit, centre: Vector3, turn: Basis, r0: float, r1: float, inner: Color, outer: Color, seg := 24, from := 0.0, to := TAU) -> void:
	var base := k.v.size()
	for i in seg + 1:
		var a := lerpf(from, to, float(i) / seg)
		var out := turn * Vector3(cos(a), sin(a), 0)
		k._p(centre + out * r1, turn.z, outer)
		k._p(centre + out * r0, turn.z, inner)
	for i in seg:
		var q := base + i * 2
		k._face(q, q + 1, q + 3, q + 2)


## A faceted star, light and dark by turns.
static func star(k: TownKit, centre: Vector3, turn: Basis, r: float, inner: float, points: int, col: Color, dark: Color, lift := 0.05, spin := 0.0) -> void:
	var hub := centre + turn.z * lift
	for i in points * 2:
		var a := PI * 0.5 + spin + PI * i / points
		var b := a + PI / points
		var ra := r if i % 2 == 0 else inner
		var rb := inner if i % 2 == 0 else r
		var tone := col if i % 2 == 0 else dark
		k.tri(hub, centre + turn * Vector3(cos(b), sin(b), 0) * rb, centre + turn * Vector3(cos(a), sin(a), 0) * ra, tone, tone, tone)


## A flat stroke from a to b in the plane of `turn`.
static func stroke(k: TownKit, centre: Vector3, turn: Basis, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	var dir := (b - a).normalized()
	var side := Vector2(-dir.y, dir.x) * w * 0.5
	var p := a + side
	var q := b + side
	var s := b - side
	var t := a - side
	k.quad(centre + turn * Vector3(p.x, p.y, 0), centre + turn * Vector3(q.x, q.y, 0), centre + turn * Vector3(s.x, s.y, 0), centre + turn * Vector3(t.x, t.y, 0), col)


## A rune of light, `size` metres high.
static func rune(k: TownKit, centre: Vector3, turn: Basis, size: float, which: int, col: Color) -> void:
	k.of(TownKit.MAGIC, func() -> void:
		for s: Array in RUNES[which % RUNES.size()]:
			stroke(k, centre, turn, Vector2(s[0], s[1]) * size / 3.0, Vector2(s[2], s[3]) * size / 3.0, size * 0.13, col))


## A fluted column with a gold capital.
static func column(k: TownKit, foot: Vector3, r: float, h: float, col := TownKit.MARBLE, sides := 9, trim := GOLD) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(foot, [[r * 1.5, 0.0], [r * 1.5, r * 0.4], [r * 1.12, r * 0.85]], col.darkened(0.12), sides, col)
		var base := k.v.size()
		for y in 2:
			for i in sides + 1:
				var a := TAU * i / sides
				var out := Vector3(sin(a), 0, cos(a))
				k._p(foot + out * r * (1.06 if y == 0 else 0.88) + Vector3(0, r * 0.7 if y == 0 else h - r * 1.2, 0), out, col.darkened(0.10 if y == 0 else 0.0), Vector2(i + 0.5, 0.22))
		for i in sides:
			var q := base + i
			k._face(q, q + sides + 1, q + sides + 2, q + 1))
	k.of(TownKit.GOLD, func() -> void: k.lathe(foot + Vector3(0, h - r * 1.3, 0), [[r * 0.9, 0.0], [r * 1.08, r * 0.2], [r * 0.95, r * 0.45], [r * 1.5, r * 1.0], [r * 1.5, r * 1.3]], trim, sides))


## A deep-blue dome strewn with gold stars, with a gold hoop at its foot.
static func star_dome(k: TownKit, centre: Vector3, r: float, h: float, stars: int, sides := 18, rows := 6, low := NIGHT, top := Color("4656c8"), tip := 0.12) -> void:
	var spot := func(b: float, a: float) -> Vector3:
		return centre + Vector3(sin(a) * cos(b) * r, h * (sin(b) + tip * pow(b / (PI * 0.5), 6.0)), cos(a) * cos(b) * r)
	k.of(TownKit.PAINT, func() -> void:
		var base := k.v.size()
		for j in rows + 1:
			var b := PI * 0.5 * j / rows
			for i in sides + 1:
				var a := TAU * i / sides
				k._p(spot.call(b, a), Vector3(sin(a) * cos(b) / r, sin(b) / h, cos(a) * cos(b) / r).normalized(), low.lerp(top, sin(b)))
		for j in rows:
			for i in sides:
				var q := base + j * (sides + 1) + i
				k._face(q, q + sides + 1, q + sides + 2, q + 1))
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(centre, [[r * 1.0, -0.22], [r * 1.05, -0.16], [r * 1.05, 0.02], [r * 0.99, 0.08]], GOLD, sides)
		k.ball(centre + Vector3(0, h * (1.0 + tip) + r * 0.05, 0), Vector3.ONE * r * 0.2, GOLD, Color(0, 0, 0, 0), 8, 5))
	k.of(TownKit.MAGIC, func() -> void:
		for i in stars:
			var a := i * 2.39996 + 0.3
			var b := asin(clampf(0.10 + 0.82 * (i + 0.5) / stars, 0.0, 1.0))
			var normal := Vector3(sin(a) * cos(b) / r, sin(b) / h, cos(a) * cos(b) / r).normalized()
			var side := Vector3.UP.cross(normal).normalized()
			var s := r * (0.085 if i % 3 else 0.14)
			star(k, (spot.call(b, a) as Vector3) + normal * 0.03, Basis(side, normal.cross(side), normal), s, s * 0.36, 4, STARLIGHT, GOLD, 0.03))


## A long banner of the night sky: indigo to violet, gold-edged, strewn with stars, a moon
## or star at its heart.
static func night_banner(k: TownKit, top: Vector3, turn: Basis, w: float, h: float, moon := false, low := NIGHT, high := NIGHT_TOP) -> void:
	var rows := 5
	var base := k.v.size()
	var was := k.kind
	k.kind = TownKit.PAINT
	for j in rows + 1:
		var t := float(j) / rows
		for i in 5:
			var s := i * 0.5 - 1.0
			var tail := 0.16 * h * (1.0 - absf(s)) * t * t
			k._p(top + turn * Vector3(s * w * 0.5, -h * t * 0.86 - tail, 0.02), turn.z, GOLD if absf(s) > 0.9 else low.lerp(high, t), Vector2.ZERO, t * 1.4)
	for j in rows:
		for i in 4:
			var q := base + j * 5 + i
			k._face(q, q + 1, q + 6, q + 5)
	var free := k.sway
	k.kind = TownKit.MAGIC
	for i in 7:
		var t := 0.12 + i * 0.12
		k.sway = t * 1.4
		if i == 2:
			continue
		star(k, top + turn * Vector3(sin(i * 2.4 + top.x) * w * 0.28, -h * 0.86 * t, 0.05), turn, w * 0.11, w * 0.04, 4, STARLIGHT, GOLD, 0.01)
	k.sway = 0.45
	k.kind = TownKit.GOLD
	var heart := top + turn * Vector3(0, -h * 0.30, 0.07)
	if moon:
		ring(k, heart, turn, w * 0.2, w * 0.075, GOLD, 10, 4, PI * 0.25, PI * 1.75, 1.0)
	else:
		star(k, heart, turn, w * 0.28, w * 0.12, 8, GOLD, GOLD.darkened(0.2), 0.03)
	k.sway = free
	k.post(top + turn * Vector3(-w * 0.5 - 0.14, 0, 0), top + turn * Vector3(w * 0.5 + 0.14, 0, 0), 0.04, 0.04, GOLD, 5)
	for s: float in [-1.0, 1.0]:
		k.ball(top + turn * Vector3(s * (w * 0.5 + 0.16), 0, 0), Vector3.ONE * 0.14, GOLD, Color(0, 0, 0, 0), 5, 4)
	k.kind = was


## An open book `w` metres wide, its pages facing `turn`'s +y, its foot toward +z.
static func open_book(k: TownKit, centre: Vector3, turn: Basis, w: float, cover: Color, glow := Color("fff3cf")) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.box(centre + turn * Vector3(0, -0.02 * w, 0), Vector3(w * 1.04, 0.035 * w, w * 0.72), cover, turn, 0.1)
		for s: float in [-1.0, 1.0]:
			var pts: Array[Vector2] = [Vector2(0, 0.03), Vector2(0.14, 0.12), Vector2(0.32, 0.10), Vector2(0.49, 0.03)]
			for i in 3:
				var a := pts[i] * w
				var b := pts[i + 1] * w
				var d := w * 0.33
				if s > 0.0:
					k.quad(centre + turn * Vector3(a.x, a.y, -d), centre + turn * Vector3(b.x, b.y, -d), centre + turn * Vector3(b.x, b.y, d), centre + turn * Vector3(a.x, a.y, d), glow, glow.darkened(0.05))
				else:
					k.quad(centre + turn * Vector3(-b.x, b.y, -d), centre + turn * Vector3(-a.x, a.y, -d), centre + turn * Vector3(-a.x, a.y, d), centre + turn * Vector3(-b.x, b.y, d), glow, glow.darkened(0.05))
			for j in 4:
				k.box(centre + turn * Vector3(s * 0.25 * w, 0.125 * w, (j - 1.5) * 0.12 * w), Vector3(0.26, 0.004, 0.025) * w, Color("8a7cc0"), turn, 0.0))


## A pile of closed books.
static func book_pile(k: TownKit, foot: Vector3, count: int, w: float, turn: float, cols: Array) -> void:
	k.of(TownKit.PAINT, func() -> void:
		var y := 0.0
		for i in count:
			var size := w * (1.0 - 0.10 * (i % 3))
			var h := w * (0.16 + 0.05 * (i % 2))
			var b := Basis(Vector3.UP, turn + sin(i * 2.1 + foot.x) * 0.4)
			k.box(foot + Vector3(0, y + h * 0.5, 0), Vector3(size, h, size * 0.72), cols[i % cols.size()], b, 0.15)
			k.box(foot + Vector3(0, y + h * 0.5, 0) + b * Vector3(size * 0.04, 0, size * 0.03), Vector3(size * 0.98, h * 0.7, size * 0.72), Color("fff3d8"), b, 0.1)
			y += h)


## A slender moon lamp: a crescent on a twisted post holding a globe of moonlight.
static func moon_lamp(k: TownKit, foot: Vector3, h := 3.4, col := MOONLIGHT, metal := Color("7f86c4"), turn := 0.0) -> void:
	var b := Basis(Vector3.UP, turn)
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(foot, [[0.34, 0.0], [0.34, 0.12], [0.15, 0.32], [0.075, 0.6], [0.055, h - 0.55]], metal, 7, metal.lightened(0.3)))
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(foot + Vector3(0, h * 0.5, 0), [[0.06, -0.08], [0.13, 0.0], [0.06, 0.08]], GOLD, 6)
		ring(k, foot + Vector3(0, h, 0), b, 0.44, 0.095, GOLD, 12, 5, -PI * 1.22, PI * 0.36, 0.92))
	k.of(TownKit.MAGIC, func() -> void: k.ball(foot + Vector3(0, h, 0) + b * Vector3(0.06, 0, 0), Vector3.ONE * 0.46, col.lightened(0.45), col, 8, 6))
	k.light(foot + Vector3(0, h, 0), col, 0.85)


## A flame-shaped tree, `h` high, strung with small lights.
static func cypress(k: TownKit, foot: Vector3, h: float, r: float, col: Color, top: Color, phase := 0.0) -> void:
	k.of(TownKit.PAINT, func() -> void: k.post(foot, foot + Vector3(0, h * 0.2, 0), r * 0.22, r * 0.18, TownKit.BARK, 6))
	var was := k.kind
	k.kind = TownKit.LEAF
	var rows := 7
	var sides := 9
	var shape := [0.35, 0.86, 1.0, 0.92, 0.70, 0.44, 0.20, 0.0]
	var base := k.v.size()
	for j in rows + 1:
		var t := float(j) / rows
		for i in sides + 1:
			var a := TAU * (i % sides) / sides + phase
			var out := Vector3(cos(a), 0, sin(a))
			var rad: float = float(shape[j]) * r * (1.0 + 0.09 * sin(a * 3.0 + j * 1.9))
			k._p(foot + out * rad + Vector3(sin(t * 3.0 + phase) * r * 0.16 * t, h * (0.08 + 0.92 * t), 0), (out + Vector3(0, t * 0.8 - 0.25, 0)).normalized(), col.lerp(top, t), Vector2(roundf(r * TAU * 1.5) * i / sides, (1.0 - t) * h * 1.5), t * 1.3)
	for j in rows:
		for i in sides:
			var q := base + j * (sides + 1) + i
			k._face(q, q + 1, q + sides + 2, q + sides + 1)
	k.kind = TownKit.MAGIC
	for i in 9:
		var t := 0.16 + 0.088 * i
		var a := i * 2.4 + phase
		var rad := r * 1.04 * lerpf(float(shape[int(t * rows)]), float(shape[int(t * rows) + 1]), fposmod(t * rows, 1.0))
		k.ball(foot + Vector3(cos(a) * rad + sin(t * 3.0 + phase) * r * 0.16 * t, h * (0.08 + 0.92 * t), sin(a) * rad), Vector3.ONE * 0.2, Color("fffbe0"), Color("ffe08a"), 5, 3)
	k.kind = was


## An armillary sphere: gold hoops round a shining core.
static func armillary(k: TownKit, centre: Vector3, r: float, core: Color, seg := 22) -> void:
	k.of(TownKit.GOLD, func() -> void:
		ring(k, centre, Basis.IDENTITY, r, r * 0.055, GOLD, seg, 5)
		ring(k, centre, Basis(Vector3.UP, PI * 0.5), r * 0.94, r * 0.045, GOLD, seg, 4)
		ring(k, centre, FLOOR.rotated(Vector3(0, 0, 1), 0.42), r * 1.06, r * 0.07, GOLD, seg, 5)
		ring(k, centre, FLOOR.rotated(Vector3(0, 0, 1), -0.42), r * 0.80, r * 0.035, GOLD, seg, 4))
	k.shard(centre, r * 0.34, r * 1.15, core)


## The stone a statue stands on: eight-sided, gold-ringed, with a star before it.
static func plinth(k: TownKit, h: float, r: float, col := TownKit.MARBLE_LOW) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.on(Vector3.ZERO, PI / 8.0, func() -> void:
			k.lathe(Vector3.ZERO, [[r * 1.2, 0.0], [r * 1.2, h * 0.2], [r, h * 0.3], [r * 0.94, h * 0.84], [r * 1.1, h * 0.92], [r * 1.1, h], [0.0, h]], col.darkened(0.1), 8, col.lightened(0.12), true)))
	k.of(TownKit.GOLD, func() -> void:
		ring(k, Vector3(0, h * 0.3, 0), FLOOR, r * 1.03, 0.05, GOLD, 16, 4)
		ring(k, Vector3(0, h * 0.9, 0), FLOOR, r * 1.06, 0.045, GOLD, 16, 4)
		star(k, Vector3(0, h * 0.58, r * 0.92), Basis.IDENTITY, h * 0.22, h * 0.09, 4, GOLD, GOLD.darkened(0.25), 0.06))


## A chibi head in stone with its eyes closed, `r` its half width.
static func stone_head(k: TownKit, centre: Vector3, r: float, col: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.ball(centre, Vector3(2.0, 1.86, 1.9) * r, col.lightened(0.08), col.darkened(0.08), 12, 8)
		for s: float in [-1.0, 1.0]:
			ring(k, centre + Vector3(s * r * 0.38, -r * 0.12, r * 0.86), Basis(Vector3.UP, s * 0.42), r * 0.17, r * 0.035, col.darkened(0.55), 5, 3, PI * 1.08, PI * 1.92))


## A mage in pale stone, 2.7 m high: pointed hat, robe, a crystal staff held up.
static func mage_statue(k: TownKit, col := Color("e4def6"), gem := Color("9a7cff")) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[0.80, 0.0], [0.74, 0.16], [0.52, 0.72], [0.38, 1.12], [0.20, 1.36]], col.darkened(0.16), 12, col)
		# Cape, sleeves, hands.
		k.lathe(Vector3(0, 0.98, -0.02), [[0.56, 0.0], [0.42, 0.22], [0.20, 0.42]], col.darkened(0.05), 12, col.lightened(0.1))
		k.tube([Vector3(0.30, 1.22, 0.04), Vector3(0.56, 1.12, 0.22), Vector3(0.70, 1.26, 0.42)], [0.12, 0.15, 0.20], col, 7)
		k.tube([Vector3(-0.30, 1.22, 0.04), Vector3(-0.54, 1.02, 0.26), Vector3(-0.52, 1.10, 0.52)], [0.12, 0.15, 0.20], col, 7)
		k.ball(Vector3(0.71, 1.30, 0.46), Vector3.ONE * 0.2, col.lightened(0.1), Color(0, 0, 0, 0), 6, 4)
		k.ball(Vector3(-0.51, 1.12, 0.60), Vector3.ONE * 0.2, col.lightened(0.1), Color(0, 0, 0, 0), 6, 4)
		k.post(Vector3(0.74, 0.0, 0.52), Vector3(0.70, 2.30, 0.44), 0.05, 0.045, Color("8a7ab8"), 6)
		# Hair, then the hat: a wide brim and a bent point.
		k.ball(Vector3(0, 1.62, -0.10), Vector3(1.12, 1.16, 0.98), col.darkened(0.10), col.darkened(0.24), 10, 6)
		k.lathe(Vector3(0, 1.98, 0), [[0.0, 0.0], [0.86, -0.06], [0.84, 0.02], [0.44, 0.10]], col.darkened(0.04), 14, col)
		k.tube([Vector3(0, 2.02, 0), Vector3(0, 2.36, -0.03), Vector3(0.05, 2.68, -0.12), Vector3(0.20, 2.92, -0.18)], [0.46, 0.32, 0.17, 0.02], col, 10, col.lightened(0.1)))
	stone_head(k, Vector3(0, 1.70, 0.08), 0.45, col)
	k.of(TownKit.GOLD, func() -> void:
		ring(k, Vector3(0, 0.10, 0), FLOOR, 0.78, 0.05, GOLD, 14, 4)
		ring(k, Vector3(0, 2.09, 0), FLOOR, 0.455, 0.05, GOLD, 14, 4)
		ring(k, Vector3(0.69, 2.52, 0.43), Basis.IDENTITY, 0.24, 0.045, GOLD, 12, 4, -PI * 0.42, PI * 1.32, 0.6)
		star(k, Vector3(0, 1.16, 0.44), Basis.IDENTITY, 0.13, 0.05, 5, GOLD, GOLD.darkened(0.2), 0.04))
	k.shard(Vector3(0.69, 2.54, 0.43), 0.13, 0.44, gem)
	k.of(TownKit.MAGIC, func() -> void: k.ball(Vector3(-0.50, 1.46, 0.62), Vector3.ONE * 0.34, gem.lightened(0.5), gem, 8, 5))
	k.light(Vector3(-0.50, 1.46, 0.62), gem.lightened(0.2), 0.9)


## A swordsman in pale stone, 2.7 m high, both hands on the pommel of a great sword.
static func sword_statue(k: TownKit, col := Color("e4def6"), gem := Color("5f9cff")) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(s * 0.26, 0.0, 0.04), Vector3(s * 0.24, 0.34, 0.0), Vector3(s * 0.18, 0.70, 0.0)], [0.21, 0.15, 0.18], col.darkened(0.10), 7)
			k.ball(Vector3(s * 0.27, 0.08, 0.14), Vector3(0.36, 0.24, 0.54), col.darkened(0.05), Color(0, 0, 0, 0), 7, 4)
			k.tube([Vector3(s * 0.40, 1.24, 0.0), Vector3(s * 0.52, 1.04, 0.24), Vector3(s * 0.12, 1.02, 0.56)], [0.13, 0.12, 0.11], col, 7)
		k.lathe(Vector3(0, 0.50, 0), [[0.50, 0.0], [0.34, 0.36], [0.42, 0.62], [0.36, 0.80], [0.16, 0.90]], col.darkened(0.08), 10, col)
		k.ball(Vector3(0, 1.02, 0.56), Vector3(0.30, 0.22, 0.26), col.lightened(0.1), Color(0, 0, 0, 0), 7, 4)
		# The cloak, blown to one side.
		for i in 4:
			var a := Vector3(-0.44 + i * 0.22, 1.32, -0.20)
			var b := a + Vector3(0.22, 0, 0)
			var foot := Vector3(-0.72 + i * 0.36, 0.12, -0.52 - 0.12 * (i % 2))
			k.quad(b, a, foot, Vector3(-0.72 + (i + 1) * 0.36, 0.12, -0.52 - 0.12 * ((i + 1) % 2)), col.darkened(0.04), col.darkened(0.2))
		# Hair in swept tufts.
		k.ball(Vector3(0, 1.78, -0.08), Vector3(1.08, 0.98, 1.02), col.darkened(0.12), col.darkened(0.26), 10, 6)
		for i in 6:
			var a := -1.9 + i * 0.62
			k.tube([Vector3(sin(a) * 0.36, 1.98, cos(a) * 0.32), Vector3(sin(a) * 0.52, 2.22, cos(a) * 0.40 - 0.08), Vector3(sin(a + 0.3) * 0.70, 2.30, cos(a) * 0.42 - 0.22)], [0.2, 0.13, 0.01], col.darkened(0.14), 5))
	stone_head(k, Vector3(0, 1.72, 0.08), 0.45, col)
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.ball(Vector3(s * 0.46, 1.32, 0.0), Vector3(0.40, 0.34, 0.42), GOLD, Color(0, 0, 0, 0), 8, 5)
		ring(k, Vector3(0, 0.84, 0), FLOOR, 0.36, 0.055, GOLD, 12, 4)
		ring(k, Vector3(0, 1.93, 0.06), FLOOR.rotated(Vector3.RIGHT, 0.1), 0.47, 0.04, GOLD, 14, 4)
		k.box(Vector3(0, 0.86, 0.60), Vector3(0.62, 0.10, 0.12), GOLD)
		k.ball(Vector3(0, 1.16, 0.60), Vector3.ONE * 0.17, GOLD, Color(0, 0, 0, 0), 6, 4))
	k.of(TownKit.CRYSTAL, func() -> void: k.box(Vector3(0, 0.42, 0.60), Vector3(0.24, 0.84, 0.05), gem.lightened(0.35), Basis(Vector3.FORWARD, PI), 0.1, 0.55))
	k.shard(Vector3(0, 1.94, 0.55), 0.07, 0.18, gem)


# --- Gardens ----------------------------------------------------------------------------------

## A raised bed along an arc round (0, 0, 0) from radius `r0` to `r1`, angles `a0`..`a1` (0 is
## +x, a quarter turn is +z): a pale kerb with a gold line, clipped green inside.
static func bed_arc(k: TownKit, r0: float, r1: float, a0: float, a1: float, col := TownKit.MARBLE, green := Color("a4e082"), low := Color("5fae6c")) -> void:
	var seg := maxi(2, int((a1 - a0) * r1 / 1.6))
	var h := 0.34
	k.of(TownKit.PAINT, func() -> void:
		for i in seg:
			var p := Vector3(cos(lerpf(a0, a1, float(i) / seg)), 0, sin(lerpf(a0, a1, float(i) / seg)))
			var q := Vector3(cos(lerpf(a0, a1, float(i + 1) / seg)), 0, sin(lerpf(a0, a1, float(i + 1) / seg)))
			var up := Vector3(0, h, 0)
			k.quad(q * r1 + up, p * r1 + up, p * r1, q * r1, col, col.darkened(0.2))
			k.quad(p * r0 + up, q * r0 + up, q * r0, p * r0, col, col.darkened(0.2))
			k.quad(p * r0 + up, p * (r0 + 0.2) + up, q * (r0 + 0.2) + up, q * r0 + up, col.lightened(0.2))
			k.quad(p * (r1 - 0.2) + up, p * r1 + up, q * r1 + up, q * (r1 - 0.2) + up, col.lightened(0.2))
			k.quad(p * (r0 + 0.2) + up * 0.7, p * (r1 - 0.2) + up * 0.7, q * (r1 - 0.2) + up * 0.7, q * (r0 + 0.2) + up * 0.7, low)
		for a: float in [a0, a1]:
			var p := Vector3(cos(a), 0, sin(a))
			k.box(p * (r0 + r1) * 0.5 + Vector3(0, h * 0.62, 0), Vector3(r1 - r0 + 0.14, h * 1.24, 0.34), col, Basis(Vector3.UP, -a), 0.18)
			k.ball(p * (r0 + r1) * 0.5 + Vector3(0, h * 1.24 + 0.16, 0), Vector3.ONE * 0.42, GOLD, Color(0, 0, 0, 0), 7, 4))
	var n := maxi(2, int((a1 - a0) * r1 / 1.15))
	for i in n:
		var a := lerpf(a0 + 0.02, a1 - 0.02, (i + 0.5) / n)
		var w := (a1 - a0) * r1 / n
		k.foliage(Vector3(cos(a), 0, sin(a)) * (r0 + r1) * 0.5 + Vector3(0, h * 0.72, 0), Vector3((r1 - r0) * 0.92, 0.62 + 0.12 * (i % 2), w * 1.15), green, low, 5.0, -a, 7, 4)


## The same bed laid straight along x, `w` long and `d` deep.
static func bed(k: TownKit, centre: Vector3, w: float, d: float, col := TownKit.MARBLE, green := Color("a4e082"), low := Color("5fae6c")) -> void:
	var h := 0.34
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.box(centre + Vector3(0, h * 0.5, s * (d * 0.5 - 0.1)), Vector3(w, h, 0.2), col, Basis.IDENTITY, 0.18)
			k.box(centre + Vector3(s * w * 0.5, h * 0.62, 0), Vector3(0.34, h * 1.24, d + 0.14), col, Basis.IDENTITY, 0.18)
			k.ball(centre + Vector3(s * w * 0.5, h * 1.24 + 0.16, 0), Vector3.ONE * 0.42, GOLD, Color(0, 0, 0, 0), 7, 4))
	var n := maxi(2, int(w / 1.15))
	for i in n:
		k.foliage(centre + Vector3(((i + 0.5) / n - 0.5) * (w - 0.5), h * 0.72, 0), Vector3(w / n * 1.15, 0.62 + 0.12 * (i % 2), d * 0.92), green, low, 5.0, 0.0, 7, 4)


## A tuft of flowers for a bed (scattered): `cols` by turns, `tall` spires of bells between.
static func tuft(k: TownKit, cols: Array, spire: Color, h := 0.46) -> void:
	for i in 6:
		var a := i * 2.4
		var top := Vector3(cos(a), 0, sin(a)) * 0.42 * sqrt((i + 0.5) / 6.0) + Vector3(0, h * (0.8 + 0.3 * sin(a * 5.0)), 0)
		k.flower(top, 0.19, cols[i % cols.size()], Color("fff0a0"), Basis(Vector3(sin(a), 0, -cos(a)), 0.4))
	k.of(TownKit.PAINT, func() -> void:
		for i in 2:
			var p := Vector3(0.22 - 0.44 * i, 0, 0.12 * i - 0.05)
			k.lathe(p + Vector3(0, h * 0.4, 0), [[0.05, 0.0], [0.13, h * 0.3], [0.11, h * 0.8], [0.0, h * 1.35]], spire, 5, spire.lightened(0.4)))


## A tree in blossom (jacaranda, moon cherry), light on triangles for scattering.
static func blossom_tree(k: TownKit, h: float, col: Color, top: Color, bark := Color("8a7298")) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.tube([Vector3.ZERO, Vector3(h * 0.05, h * 0.24, 0), Vector3(-h * 0.02, h * 0.55, 0)], [h * 0.075, h * 0.05, h * 0.03], bark, 6, bark.lightened(0.15))
		k.tube([Vector3(h * 0.04, h * 0.28, 0), Vector3(h * 0.2, h * 0.5, h * 0.08)], [h * 0.035, h * 0.018], bark, 5)
		k.tube([Vector3(h * 0.03, h * 0.32, 0), Vector3(-h * 0.2, h * 0.52, -h * 0.05)], [h * 0.035, h * 0.018], bark, 5))
	var puffs := [[0.0, 0.80, 0.0, 0.52, 0.40], [0.25, 0.60, 0.10, 0.42, 0.32], [-0.24, 0.62, -0.08, 0.44, 0.34], [0.04, 0.58, -0.24, 0.40, 0.30], [-0.06, 0.60, 0.25, 0.42, 0.32]]
	for i in puffs.size():
		var p: Array = puffs[i]
		k.foliage(Vector3(p[0], p[1], p[2]) * h, Vector3(p[3], p[4], p[3]) * h, top if i == 0 else col.lerp(top, 0.45), col, 3.6, i * 1.3, 8, 5)


## A small steep roof for a porch or a dormer: two shingled slopes, gold along its front.
static func little_roof(k: TownKit, centre: Vector3, w: float, d: float, h: float, cols: Array) -> void:
	var hw := w * 0.5
	var hd := d * 0.5
	var was := k.kind
	k.kind = TownKit.SHINGLE
	for s: float in [-1.0, 1.0]:
		var base := k.v.size()
		var rows := [[0.0, 1.0, 0.0], [0.45, 0.42, 0.55], [1.0, 0.0, 1.0]]
		for j in 3:
			for u: float in [-1.0, 1.0]:
				k._p(centre + Vector3(s * hw * float(rows[j][0]), h * float(rows[j][1]), u * hd), Vector3(s * h, hw, 0).normalized(), (cols[1] as Color).lerp(cols[0], rows[j][2]), Vector2(u * hd / 0.5, float(rows[j][2]) * Vector2(hw, h).length() / 0.42))
		for j in 2:
			var q := base + j * 2
			if s > 0.0:
				k._face(q, q + 2, q + 3, q + 1)
			else:
				k._face(q, q + 1, q + 3, q + 2)
	k.kind = TownKit.GOLD
	for s: float in [-1.0, 1.0]:
		k.tube([centre + Vector3(0, h, hd), centre + Vector3(s * hw * 0.45, h * 0.42, hd), centre + Vector3(s * hw, 0, hd)], [0.055, 0.055, 0.055], GOLD, 4)
	k.ball(centre + Vector3(0, h + 0.1, hd), Vector3.ONE * 0.2, GOLD, Color(0, 0, 0, 0), 5, 4)
	k.kind = was
