extends RefCounted
## What the guild castle and the arena before it are built of: round towers with their
## roofs and flags, ramparts, stained glass, guild tents, stands, trophies. Everything adds
## to the kit `k` it is given; fronts face +z.

const Art := preload("res://world/town/quarters/realm_art.gd")

const WALL := Color("fbf3ea")
const WALL_LOW := Color("ddd2ec")
const BLUE := [Color("4a6ee0"), Color("9dbcff")]
const CRIMSON := [Color("d84660"), Color("ffa0a4")]
const GOLD := TownKit.TRIM_GOLD
const RED := Color("e2485a")
const ROYAL := Color("4c74e6")
const CREAM := Color("fff6e4")
const IRON := Color("8f86a6")
const GLOW := Color("ffd98a")
## White lime wash and marble: the material of polished gold, which keeps some light of its
## own, so a white wall stays white on its shady side.
const LIME := TownKit.GOLD


# --- Castle -----------------------------------------------------------------------------------

## A white plastered wall like TownKit.block, on a course of stone `foot` high, with a few
## bare stones showing on its front and back.
static func plaster(k: TownKit, centre: Vector3, size: Vector3, foot := 1.2, bare := 5) -> void:
	k.block(centre, size, WALL, LIME, 1.0, 0.10)
	if foot > 0.0:
		k.block(Vector3(centre.x, centre.y - size.y * 0.5 + foot * 0.5, centre.z), Vector3(size.x + 0.24, foot, size.z + 0.24), WALL_LOW, TownKit.STONE)
	k.of(TownKit.PAINT, func() -> void:
		for i in bare:
			var at := Vector2(fmod(i * 0.618 + centre.x * 0.13 + 0.21, 1.0) - 0.5, fmod(i * 0.382 + size.x * 0.17 + 0.3, 0.8) - 0.32) * Vector2(size.x - 1.6, size.y)
			for z: float in [1.0, -1.0]:
				_stones(k, centre + Vector3(at.x, at.y, z * (size.z * 0.5 + 0.015)), Basis(Vector3.UP, 0.0 if z > 0.0 else PI), i))


## Three or four stones where the plaster has come off.
static func _stones(k: TownKit, centre: Vector3, turn: Basis, which: int) -> void:
	for q: Array in ([[-0.3, 0.0], [0.34, 0.04], [0.02, 0.34]] if which % 2 else [[0.0, 0.0], [0.6, 0.0], [0.3, -0.34], [-0.28, -0.33]]):
		var c := WALL_LOW.lightened(0.18 if (which + int(q[0] * 10.0)) % 2 else 0.0)
		k.quad(centre + turn * Vector3(q[0] - 0.27, q[1] + 0.13, 0), centre + turn * Vector3(q[0] + 0.27, q[1] + 0.13, 0), centre + turn * Vector3(q[0] + 0.27, q[1] - 0.13, 0), centre + turn * Vector3(q[0] - 0.27, q[1] - 0.13, 0), c)

## A lit slit of a window in a gold frame (two flat panels: there are many).
static func slit(k: TownKit, centre: Vector3, turn: Basis, w: float, h: float, glass := GLOW) -> void:
	k.of(TownKit.GOLD, func() -> void: k.panel(centre + turn * Vector3(0, -0.12, 0.02), turn, w + 0.26, h + 0.26, GOLD, Color(0, 0, 0, 0), 0.25))
	k.of(TownKit.WINDOW, func() -> void: k.panel(centre + turn * Vector3(0, 0, 0.05), turn, w, h, glass.lightened(0.15), glass.darkened(0.12), 0.25))


## A flag on a pole: a swallow-tailed pennon blowing in the wind.
static func pennon(k: TownKit, foot: Vector3, h: float, long: float, col: Color, turn := 0.0) -> void:
	k.of(TownKit.GOLD, func() -> void:
		k.post(foot, foot + Vector3(0, h, 0), 0.05, 0.035, GOLD, 4)
		k.ball(foot + Vector3(0, h + 0.08, 0), Vector3.ONE * 0.22, GOLD, Color(0, 0, 0, 0), 6, 4))
	var way := Vector3(cos(turn), 0, sin(turn))
	var tall := long * 0.42
	k.of(TownKit.PAINT, func() -> void:
		var base := k.v.size()
		var normal := way.cross(Vector3.UP)
		for i in 5:
			var t := float(i) / 4.0
			var p := foot + Vector3(0, h - 0.1 - 0.12 * long * sin(t * 4.0), 0) + way * t * long + normal * 0.16 * long * sin(t * 5.0)
			var half := tall * (0.5 - 0.22 * t)
			k._p(p - Vector3(0, tall * 0.5 - half, 0), normal, col.lightened(0.12), Vector2.ZERO, t * 2.4)
			k._p(p - Vector3(0, tall * 0.5 + half, 0), normal, col.darkened(0.1), Vector2.ZERO, t * 2.4)
		for i in 4:
			k._face(base + i * 2, base + i * 2 + 2, base + i * 2 + 3, base + i * 2 + 1))


## A round tower of the castle: its wall `h` high and `r` wide, a gallery of lit windows
## under a tall roof with a flag on it.
static func spire(k: TownKit, foot: Vector3, r: float, h: float, hat: float, roof: Array, sides := 12, slits := 3, front := 0.0, flag := Color(0, 0, 0, 0)) -> void:
	k.tower(foot, [[r * 1.22, 0.0], [r * 1.1, 1.3], [r * 1.1, 1.9]], WALL_LOW, TownKit.STONE, sides, WALL_LOW.lightened(0.2))
	k.tower(foot, [[r * 1.1, 1.9], [r, 2.1], [r * 0.95, h - 2.3], [r * 1.18, h - 1.7], [r * 1.2, h]], WALL.darkened(0.02), LIME, sides, WALL)
	k.of(TownKit.PAINT, func() -> void:
		for i in 6:
			var a := front + (i - 2.5) * 0.55
			var turn := Basis(Vector3.UP, a)
			_stones(k, foot + Vector3(0, lerpf(2.9, h - 2.9, fmod(i * 0.618 + 0.1, 1.0)), 0) + turn * Vector3(0, 0, r * 1.0), turn, i))
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(foot, [[r * 1.17, h - 1.78], [r * 1.25, h - 1.68], [r * 1.18, h - 1.58]], GOLD, sides)
		if h > 9.0:
			k.lathe(foot, [[r * 0.98, h * 0.5 - 0.1], [r * 1.05, h * 0.5], [r * 0.98, h * 0.5 + 0.1]], GOLD, sides))
	k.hat(foot + Vector3(0, h, 0), r * 1.5, hat, roof, 0.0, 0.0, sides)
	var n := 6 if r > 1.8 else 5
	for i in n:
		var a := front + TAU * i / n
		var turn := Basis(Vector3.UP, a)
		slit(k, foot + Vector3(0, h - 1.28, 0) + turn * Vector3(0, 0, r * 1.19 * cos(PI / sides)), turn, 0.42 * r / 1.8 + 0.1, 0.92)
	for i in slits:
		var a := front + (0.5 if i % 2 else -0.45)
		var y := lerpf(2.6, h - 4.0, float(i) / maxf(1.0, slits - 1.0))
		var turn := Basis(Vector3.UP, a)
		slit(k, foot + Vector3(0, y, 0) + turn * Vector3(0, 0, r * 1.0), turn, 0.42, 1.15)
	if flag.a > 0.0:
		pennon(k, foot + Vector3(0, h + hat, 0), 1.7, 2.3, flag, 0.6)


## A straight rampart from `a` to `b`, `h` high, with battlements, a gold line and
## buttresses; its outside is on the right of the way from a to b.
static func rampart(k: TownKit, a: Vector3, b: Vector3, h: float, thick := 1.4) -> void:
	var long := a.distance_to(b)
	k.on((a + b) * 0.5, Art.face_to(a, b) - PI * 0.5, func() -> void:
		plaster(k, Vector3(0, h * 0.5, 0), Vector3(long, h, thick), 1.1, 4)
		k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, h + 0.1, 0), Vector3(long, 0.22, thick + 0.5), WALL_LOW.lightened(0.2)))
		k.of(TownKit.GOLD, func() -> void: k.box(Vector3(0, h - 0.28, 0), Vector3(long, 0.12, thick + 0.16), GOLD))
		var n := maxi(2, int(round(long / 1.45)))
		k.of(TownKit.PAINT, func() -> void:
			for i in n:
				k.box(Vector3((float(i) + 0.5) / n * long - long * 0.5, h + 0.62, thick * 0.5), Vector3(0.82, 0.84, 0.42), WALL, Basis.IDENTITY, 0.1))
		var m := maxi(1, int(long / 5.0))
		for i in m:
			var x := (float(i) + 0.5) / m * long - long * 0.5
			for s: float in [-1.0, 1.0]:
				k.block(Vector3(x + s * long / m * 0.5 * 0.86, h * 0.42, thick * 0.5 + 0.2), Vector3(0.7, h * 0.84, 0.6), WALL_LOW, TownKit.STONE, 0.7))


## A round window of coloured glass in gold tracery.
static func rose_window(k: TownKit, centre: Vector3, turn: Basis, r: float) -> void:
	var cols: Array[Color] = [Color("ff5f7e"), Color("ffd45c"), Color("5cc8ff"), Color("b57cff"), Color("6fe39a"), Color("ff9a4a")]
	var spot := func(a: float, d: float, z: float) -> Vector3: return centre + turn * Vector3(cos(a) * d, sin(a) * d, z)
	k.of(TownKit.WINDOW, func() -> void:
		for i in 12:
			var a := TAU * i / 12.0
			var b := TAU * (i + 1) / 12.0
			var col := cols[i % 6]
			k.quad(spot.call(a, r * 0.52, 0.04), spot.call(b, r * 0.52, 0.04), spot.call(b, r, 0.04), spot.call(a, r, 0.04), col, col.lightened(0.25))
			col = cols[(i / 2 + 3) % 6].lightened(0.2)
			k.quad(spot.call(a, r * 0.16, 0.04), spot.call(b, r * 0.16, 0.04), spot.call(b, r * 0.5, 0.04), spot.call(a, r * 0.5, 0.04), col.lightened(0.3), col))
	k.of(TownKit.GOLD, func() -> void:
		for d: float in [0.18, 0.51, 1.03]:
			var pts := []
			var rad := []
			for i in 25:
				pts.append(spot.call(TAU * i / 24.0, r * d, 0.09))
				rad.append(0.05 + 0.11 * d)
			k.tube(pts, rad, GOLD, 5)
		for i in 12:
			var a := TAU * i / 12.0
			k.post(spot.call(a, r * 0.18, 0.08), spot.call(a, r * 1.0, 0.08), 0.05, 0.06, GOLD, 4))


## A tall window of coloured glass.
static func glass(k: TownKit, foot: Vector3, turn: Basis, w: float, h: float, cols: Array) -> void:
	k.of(TownKit.WINDOW, func() -> void:
		k.panel(foot + turn * Vector3(0, 0, 0.03), turn, w, h, cols[0], cols[1], 0.3)
		for i in 3:
			var y := h * (0.2 + 0.24 * i)
			k.quad(foot + turn * Vector3(0, y + h * 0.10, 0.06), foot + turn * Vector3(w * 0.3, y, 0.06), foot + turn * Vector3(0, y - h * 0.10, 0.06), foot + turn * Vector3(-w * 0.3, y, 0.06), cols[2]))
	k.of(TownKit.GOLD, func() -> void: k.rim(foot, turn, w, h, 0.09, 0.14, GOLD, 0.3))


# --- Camp and arena ---------------------------------------------------------------------------

## A turned shape whose sides alternate between the colours `cols`, each side flat-coloured.
static func striped(k: TownKit, centre: Vector3, profile: Array, cols: Array, sides := 12) -> void:
	k.of(LIME, func() -> void:
		for i in sides:
			var a := TAU * i / sides
			var b := TAU * (i + 1) / sides
			var col: Color = cols[i % cols.size()]
			for r in profile.size() - 1:
				var p: Array = profile[r]
				var q: Array = profile[r + 1]
				var slope := Vector2(float(q[1]) - float(p[1]), float(p[0]) - float(q[0])).normalized()
				var out0 := Vector3(sin(a), 0, cos(a))
				var out1 := Vector3(sin(b), 0, cos(b))
				var low := col.darkened(0.12 * (1.0 - float(r) / profile.size()))
				Art.face(k, centre + out0 * p[0] + Vector3(0, p[1], 0), centre + out1 * p[0] + Vector3(0, p[1], 0), centre + out1 * q[0] + Vector3(0, q[1], 0), centre + out0 * q[0] + Vector3(0, q[1], 0),
					((out0 + out1) * 0.5).normalized() * slope.x + Vector3(0, slope.y, 0), low, col.lightened(0.05), [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]))


## A guild's round tent: striped, a swooping roof with a scalloped edge, its flaps open to +z.
static func tent(k: TownKit, r: float, h: float, cols: Array) -> void:
	var eave := h * 0.46
	striped(k, Vector3.ZERO, [[r, 0.0], [r * 0.95, eave]], [cols[1], (cols[1] as Color).darkened(0.05)], 12)
	striped(k, Vector3.ZERO, [[r * 1.16, eave - 0.05], [r * 0.66, h * 0.66], [r * 0.28, h * 0.86], [0.04, h]], cols, 12)
	k.of(TownKit.PAINT, func() -> void:
		for i in 24:
			var a := TAU * i / 24.0
			var b := TAU * (i + 1) / 24.0
			var m := (a + b) * 0.5
			var col: Color = cols[(i / 2 + 1) % cols.size()]
			var e := r * 1.15
			k.tri(Vector3(sin(a) * e, eave - 0.04, cos(a) * e), Vector3(sin(b) * e, eave - 0.04, cos(b) * e), Vector3(sin(m) * e, eave - 0.48, cos(m) * e), col, col, col.lightened(0.15))
		# The way in: dark inside, a flap drawn back either side.
		var f := r * 0.985
		k.quad(Vector3(-0.1, eave * 0.98, f), Vector3(0.1, eave * 0.98, f), Vector3(0.72, 0.02, f), Vector3(-0.72, 0.02, f), Color("6a4a5e"), Color("4a3048"))
		for s: float in [-1.0, 1.0]:
			k.tri(Vector3(s * 0.1, eave * 0.98, f + 0.05), Vector3(s * 0.62, 0.0, f + 0.12), Vector3(s * 1.25, 0.0, f - 0.02), cols[0], cols[0], (cols[0] as Color).darkened(0.15)))
	k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3.ZERO, [[r * 1.15, eave - 0.09], [r * 1.2, eave], [r * 1.13, eave + 0.06]], GOLD, 12))
	pennon(k, Vector3(0, h - 0.1, 0), 1.3, 1.5, cols[0], 0.5)
	k.light(Vector3(0, eave * 0.6, r * 0.9), GLOW, 0.9)


## A sword standing on its point at `foot`, `h` high, leaning with `turn`.
static func sword(k: TownKit, foot: Vector3, h: float, turn := Basis.IDENTITY, grip := RED, blade := Color("eef4ff")) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(foot, [[0.0, 0.0], [h * 0.055, h * 0.12], [h * 0.06, h * 0.74]], blade.darkened(0.08), 4, blade, true, turn)
		k.post(foot + turn * Vector3(0, h * 0.76, 0), foot + turn * Vector3(0, h * 0.95, 0), h * 0.025, h * 0.025, grip, 5))
	k.of(TownKit.GOLD, func() -> void:
		k.box(foot + turn * Vector3(0, h * 0.75, 0), Vector3(h * 0.30, h * 0.05, h * 0.07), GOLD, turn)
		k.ball(foot + turn * Vector3(0, h * 0.97, 0), Vector3.ONE * h * 0.08, GOLD, Color(0, 0, 0, 0), 6, 4))


## A round-shouldered shield facing `turn`'s +z, quartered in two colours, a gold star on it.
static func shield(k: TownKit, centre: Vector3, turn: Basis, w: float, h: float, a: Color, b: Color) -> void:
	var line: Array[Vector2] = [Vector2(0.5, 0.42), Vector2(0.0, 0.5), Vector2(-0.5, 0.42), Vector2(-0.48, 0.0), Vector2(-0.3, -0.32), Vector2(0.0, -0.5), Vector2(0.3, -0.32), Vector2(0.48, 0.0)]
	var rim := []
	var rad := []
	k.of(TownKit.PAINT, func() -> void:
		for i in 8:
			var p := line[i]
			var q := line[(i + 1) % 8]
			var m := (p + q) * 0.5
			var col := a if (m.x > 0.0) == (m.y > 0.05) else b
			k.tri(centre + turn * Vector3(0, 0, 0.16 * w), centre + turn * Vector3(p.x * w, p.y * h, 0), centre + turn * Vector3(q.x * w, q.y * h, 0), col.lightened(0.15), col, col))
	for i in 9:
		rim.append(centre + turn * Vector3(line[i % 8].x * w, line[i % 8].y * h, 0.0))
		rad.append(w * 0.055)
	k.of(TownKit.GOLD, func() -> void:
		k.tube(rim, rad, GOLD, 5)
		k.ball(centre + turn * Vector3(0, 0, 0.16 * w), Vector3(0.3, 0.3, 0.14) * w, GOLD, Color(0, 0, 0, 0), 8, 4, turn))


## A great golden cup with two handles, `h` high, a gem on it.
static func cup(k: TownKit, foot: Vector3, h: float, gem := RED) -> void:
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(foot, [[h * 0.24, 0.0], [h * 0.22, h * 0.06], [h * 0.07, h * 0.16], [h * 0.05, h * 0.30], [h * 0.09, h * 0.36], [h * 0.24, h * 0.52], [h * 0.30, h * 0.78], [h * 0.32, h * 0.98], [h * 0.35, h], [h * 0.29, h * 0.98], [0.0, h * 0.9]], GOLD.darkened(0.06), 14, GOLD.lightened(0.1))
		for s: float in [-1.0, 1.0]:
			Art.limb(k, [foot + Vector3(s * h * 0.30, h * 0.90, 0), foot + Vector3(s * h * 0.48, h * 0.92, 0), foot + Vector3(s * h * 0.50, h * 0.72, 0), foot + Vector3(s * h * 0.36, h * 0.56, 0), foot + Vector3(s * h * 0.24, h * 0.53, 0)], [h * 0.03, h * 0.035, h * 0.035, h * 0.03, h * 0.02], GOLD, 6))
	k.of(TownKit.CRYSTAL, func() -> void: k.ball(foot + Vector3(0, h * 0.74, h * 0.29), Vector3(0.18, 0.2, 0.08) * h, gem.lightened(0.2), gem, 8, 5))


## A bowl of fire on a tall foot.
static func torch(k: TownKit, foot: Vector3, h := 2.0, metal := IRON) -> void:
	k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[0.36, 0.0], [0.32, 0.14], [0.12, 0.34], [0.09, h * 0.62], [0.16, h * 0.68], [0.42, h * 0.86], [0.5, h], [0.4, h * 0.97], [0.0, h * 0.9]], metal, 8, metal.lightened(0.15)))
	k.of(TownKit.GOLD, func() -> void: k.lathe(foot, [[0.48, h - 0.06], [0.56, h], [0.48, h + 0.05]], GOLD, 8))
	k.of(TownKit.MAGIC, func() -> void:
		for i in 4:
			var a := i * 1.7
			var off := Vector3(cos(a), 0, sin(a)) * (0.15 if i else 0.0)
			k.lathe(foot + Vector3(0, h - 0.06, 0) + off, [[0.17, 0.0], [0.21, 0.2], [0.0, 0.92 - 0.11 * i]], Color("ff7a22"), 5, Color("ffe98a"), true, Basis(Vector3(sin(a), 0, -cos(a)), -0.12)))
	k.light(foot + Vector3(0, h + 0.4, 0), Color("ffa84a"), 1.35)


## The champion: a marble hero on a pedestal, sword held to the sky, gold on cape and crest.
static func champion(k: TownKit) -> void:
	var m := Color("f6f0fa")
	var low := Color("cfc6e2")
	k.block(Vector3(0, 0.25, 0), Vector3(3.6, 0.5, 3.6), low, TownKit.STONE)
	k.block(Vector3(0, 0.62, 0), Vector3(2.9, 0.26, 2.9), WALL, LIME)
	k.block(Vector3(0, 1.55, 0), Vector3(2.2, 1.6, 2.2), WALL, LIME, 0.92)
	k.of(TownKit.GOLD, func() -> void:
		k.box(Vector3(0, 2.42, 0), Vector3(2.35, 0.16, 2.35), GOLD)
		k.box(Vector3(0, 0.84, 0), Vector3(2.34, 0.12, 2.34), GOLD))
	shield(k, Vector3(0, 1.62, 1.12), Basis.IDENTITY, 0.95, 1.1, RED, ROYAL)
	var y := 2.5
	k.of(LIME, func() -> void:
		# Legs in boots, a skirted coat, chest, shoulders.
		for s: float in [-1.0, 1.0]:
			k.lathe(Vector3(s * 0.38, y, 0.05 + s * 0.12), [[0.34, 0.0], [0.32, 0.22], [0.24, 0.4], [0.27, 1.0]], low, 8, m)
			k.ball(Vector3(s * 0.38, y + 0.14, 0.26 + s * 0.12), Vector3(0.5, 0.32, 0.72), m, low, 7, 4)
			k.ball(Vector3(s * 0.78, y + 2.12, 0.0), Vector3(0.78, 0.62, 0.74), m, low, 8, 5)
		k.lathe(Vector3(0, y + 0.8, 0), [[0.86, 0.0], [0.6, 0.55], [0.56, 0.7], [0.74, 1.2], [0.5, 1.55], [0.2, 1.7]], low, 10, m)
		# The head: a round helmet, its face open.
		k.ball(Vector3(0, y + 3.1, 0), Vector3(1.55, 1.5, 1.5), m, low, 12, 8)
		k.ball(Vector3(0, y + 2.98, 0.34), Vector3(1.12, 0.95, 0.95), Color("e6dcf0"), low, 9, 6)
		# The arm with the sword up, the other fist on the hip.
		k.tube([Vector3(0.85, y + 2.15, 0), Vector3(1.28, y + 2.7, 0.05), Vector3(1.3, y + 3.45, 0.1)], [0.27, 0.22, 0.2], m, 7)
		k.ball(Vector3(1.3, y + 3.6, 0.1), Vector3.ONE * 0.5, m, low, 7, 5)
		k.tube([Vector3(-0.85, y + 2.1, 0), Vector3(-1.32, y + 1.6, 0.05), Vector3(-0.78, y + 1.3, 0.3)], [0.26, 0.22, 0.2], m, 7))
	k.of(TownKit.PAINT, func() -> void:
		# The cape.
		var base := k.v.size()
		for j in 5:
			var t := j / 4.0
			for i in 7:
				var a := i / 6.0 * 2.0 - 1.0
				k._p(Vector3(a * lerpf(0.75, 1.35, t), y + 2.2 - t * 2.05, -0.42 - t * 0.75 + 0.14 * cos(a * 9.0) * t), Vector3(a * 0.3, 0.2, -1).normalized(), Color("e86a78").lerp(RED.darkened(0.1), t), Vector2.ZERO, 0.0)
		for j in 4:
			for i in 6:
				var q := base + j * 7 + i
				k._face(q, q + 1, q + 8, q + 7))
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(Vector3(0, y + 1.4, 0), [[0.6, -0.08], [0.68, 0.0], [0.6, 0.08]], GOLD, 10)
		Art.limb(k, [Vector3(0, y + 3.6, 0.55), Vector3(0, y + 4.1, 0.2), Vector3(0, y + 4.15, -0.4), Vector3(0, y + 3.7, -0.95), Vector3(0, y + 3.0, -1.15)], [0.1, 0.2, 0.24, 0.2, 0.05], GOLD, 6)
		k.lathe(Vector3(0, y + 3.18, 0), [[0.76, -0.07], [0.82, 0.0], [0.76, 0.07]], GOLD, 11))
	sword(k, Vector3(1.3, y + 6.35, 0.1), 3.0, Basis(Vector3(0, 0, 1), PI), RED, Color("fff6d8"))


## A rack of weapons: a rail on two posts, swords and spears against it, a shield at each end.
static func rack(k: TownKit, w := 3.0) -> void:
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.post(Vector3(s * w * 0.5, 0, 0), Vector3(s * w * 0.5, 1.5, 0), 0.09, 0.08, TownKit.TIMBER, 6)
			k.box(Vector3(s * w * 0.5, 0.06, 0), Vector3(0.2, 0.12, 0.9), TownKit.TIMBER_LOW)
		for y in [0.55, 1.3]:
			k.box(Vector3(0, y, 0), Vector3(w, 0.11, 0.12), TownKit.TIMBER))
	for i in 5:
		var x := (i - 2) * w * 0.17
		if i % 2 == 0:
			sword(k, Vector3(x, 0.05, 0.28), 1.7, Basis(Vector3(1, 0, 0), -0.14), [RED, ROYAL, GOLD][i / 2])
		else:
			k.of(TownKit.PAINT, func() -> void:
				k.post(Vector3(x, 0.02, 0.3), Vector3(x, 2.25, -0.02), 0.035, 0.035, TownKit.TIMBER, 4)
				k.lathe(Vector3(x, 2.2, -0.02), [[0.0, -0.04], [0.12, 0.12], [0.0, 0.52]], Color("eef4ff"), 4, Color(0, 0, 0, 0), true))
	for s: float in [-1.0, 1.0]:
		shield(k, Vector3(s * w * 0.5, 0.75, 0.2), Basis(Vector3(1, 0, 0), -0.12), 0.8, 0.95, RED if s < 0.0 else ROYAL, CREAM)


## A straw fighter on a post, a target on its chest.
static func dummy(k: TownKit, foot := Vector3.ZERO, turn := 0.0) -> void:
	k.on(foot, turn, func() -> void:
		var straw := Color("f2cf7c")
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3.ZERO, [[0.5, 0.0], [0.44, 0.12], [0.12, 0.16], [0.1, 1.0]], TownKit.TIMBER, 7)
			k.post(Vector3(-0.85, 1.55, 0), Vector3(0.85, 1.55, 0), 0.08, 0.08, TownKit.TIMBER, 5)
			k.lathe(Vector3(0, 0.8, 0), [[0.24, 0.0], [0.42, 0.25], [0.44, 0.7], [0.2, 0.98]], straw.darkened(0.12), 9, straw)
			k.ball(Vector3(0, 2.05, 0), Vector3(0.72, 0.68, 0.7), straw, straw.darkened(0.2), 8, 6)
			for i in 3:
				k.lathe(Vector3(0, 1.28, 0.36), [[0.34 - 0.11 * i, 0.0], [0.0, 0.07 + 0.03 * i]], [RED, CREAM, RED][i], 9, Color(0, 0, 0, 0), true, Basis(Vector3(1, 0, 0), PI * 0.5))
			for s: float in [-1.0, 1.0]:
				k.ball(Vector3(s * 0.85, 1.55, 0), Vector3.ONE * 0.36, straw, straw.darkened(0.2), 6, 4)
				k.ball(Vector3(s * 0.14, 2.1, 0.33), Vector3(0.09, 0.13, 0.05), Color("5b3a2c"), Color("5b3a2c"), 5, 3))
		k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0, 2.22, 0), [[0.44, 0.0], [0.3, 0.1], [0.26, 0.42], [0.0, 0.5]], IRON.lightened(0.3), 8)))


## A chibi horse's neck and head looking over its door, +z ahead.
static func horse(k: TownKit, at: Vector3, col: Color, mane: Color) -> void:
	k.of(TownKit.PAINT, func() -> void:
		Art.limb(k, [at + Vector3(0, 0.6, -0.7), at + Vector3(0, 1.25, -0.25), at + Vector3(0, 1.75, 0.05)], [0.42, 0.34, 0.28], col, 8)
		k.ball(at + Vector3(0, 1.9, 0.2), Vector3(0.62, 0.62, 0.7), col.lightened(0.05), col.darkened(0.08), 8, 6)
		k.ball(at + Vector3(0, 1.72, 0.58), Vector3(0.46, 0.42, 0.56), col.lightened(0.3), col.lightened(0.1), 8, 5)
		for s: float in [-1.0, 1.0]:
			k.ball(at + Vector3(s * 0.26, 1.98, 0.38), Vector3(0.1, 0.17, 0.12), Color("3a2430"), Color("3a2430"), 5, 4)
			k.lathe(at + Vector3(s * 0.17, 2.14, 0.08), [[0.09, 0.0], [0.1, 0.1], [0.0, 0.3]], col, 5, col, true)
			k.ball(at + Vector3(s * 0.1, 1.74, 0.84), Vector3(0.06, 0.07, 0.04), Color("8a5a5a"), Color("8a5a5a"), 4, 3)
		for i in 5:
			var t := i / 4.0
			k.ball(at + Vector3(0, lerpf(2.25, 1.2, t), lerpf(0.12, -0.55, t)), Vector3(0.24, 0.34, 0.32), mane, mane.darkened(0.15), 6, 4))


## A little stable, two horses at their doors, hay under its eaves.
static func stable(k: TownKit, roof: Array) -> void:
	var plank := Color("c08a5c")
	k.block(Vector3(0, 0.15, 0), Vector3(6.6, 0.3, 4.2), WALL_LOW, TownKit.STONE)
	k.block(Vector3(0, 1.6, -1.6), Vector3(6.2, 2.7, 0.3), plank, TownKit.WOOD)
	for x: float in [-3.0, 0.0, 3.0]:
		k.block(Vector3(x, 1.6, 0), Vector3(0.24, 2.7, 3.2), plank.lightened(0.06), TownKit.WOOD)
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3(x, 0.3, 1.75), [[0.2, 0.0], [0.14, 0.2], [0.13, 2.7]], TownKit.TIMBER, 7)
			k.tube([Vector3(x, 2.1, 1.75), Vector3(x + (0.5 if x < 2.0 else -0.5), 2.9, 1.75)], [0.08, 0.07], TownKit.TIMBER, 5))
	k.of(TownKit.PAINT, func() -> void: k.quad(Vector3(-3.0, 2.9, -1.4), Vector3(3.0, 2.9, -1.4), Vector3(3.0, 0.3, -1.4), Vector3(-3.0, 0.3, -1.4), Color("8a6048"), Color("5e4038")))
	for s: float in [-1.0, 1.0]:
		k.block(Vector3(s * 1.5, 0.85, 1.55), Vector3(2.6, 1.1, 0.14), plank.lightened(0.12), TownKit.WOOD)
		k.of(TownKit.GOLD, func() -> void: k.box(Vector3(s * 1.5, 1.44, 1.55), Vector3(2.7, 0.1, 0.24), GOLD))
		horse(k, Vector3(s * 1.5, 0.35, 1.05), Color("fff0dc") if s < 0.0 else Color("c98a5a"), Color("ffb4c8") if s < 0.0 else Color("5e3a34"))
	k.on(Vector3(0, 3.0, 0.1), PI * 0.5, func() -> void: k.gable(Vector3.ZERO, 4.4, 6.4, 1.9, roof))
	for i in 3:
		k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(4.2 + 0.1 * i, 0.0 if i < 2 else 0.7, 0.9 - 1.1 * i if i < 2 else 0.4), [[0.62, 0.0], [0.66, 0.35], [0.62, 0.7], [0.0, 0.72]], Color("e8bc5a"), 9, Color("ffe08a")))
	k.crate(Vector3(-4.0, 0, 1.0), 0.9, 0.3)
	k.barrel(Vector3(-4.1, 0, -0.2))
