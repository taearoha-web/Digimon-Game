extends RefCounted
## The things of the Christmas dressing (ChristmasDress puts them up), each drawn into a
## TownKit: bulbs and strings of them, bows, garlands of fir, wreaths, presents, candy canes,
## firs, snowmen, the sleigh with its reindeer, ice, the arch of mistletoe. Measures in
## metres, fronts face +z. `k.light` marks what twinkles.

const RED := Color("e0202f")
const RED_LOW := Color("a3121f")
const CREAM := Color("fffaf2")
const FIR := Color("2f9a58")
const FIR_LOW := Color("14603a")
const SNOW := Color("f6faff")
const SNOW_LOW := Color("bcd0ee")
const GOLD := TownKit.TRIM_GOLD
const COAL := Color("2a2430")
const ICE := Color("8fdcff")
## The bulbs' colours: ruby, gold, emerald, sapphire, rose, warm white.
const BULBS: Array = [Color("ff4050"), Color("ffd24a"), Color("4dff86"), Color("55b4ff"), Color("ff8ad8"), Color("fff0c8")]
const WARM: Array = [Color("ffdc8a"), Color("fff0c8")]
## Wrapping paper and its ribbon.
const PAPERS: Array = [[Color("e0202f"), Color("ffd45a")], [Color("23a05a"), Color("fff6e6")], [Color("3f78ea"), Color("ffd45a")], [Color("fff6e6"), Color("e0202f")],
	[Color("9a55e0"), Color("ffe08a")], [Color("ffb52e"), Color("d2203c")], [Color("ff7fae"), Color("fffaf2")], [Color("36c4c0"), Color("fff0b0")]]


# --- Small lights -----------------------------------------------------------------------------

## A bulb of eight faces.
static func bulb(k: TownKit, p: Vector3, r: float, col: Color, of := TownKit.MAGIC) -> void:
	var was := k.kind
	k.kind = of
	var light := col.lightened(0.35)
	var top := k._p(p + Vector3(0, r * 1.25, 0), Vector3.UP, light)
	var low := k._p(p - Vector3(0, r * 1.25, 0), Vector3.DOWN, col)
	for i in 4:
		var out := Vector3(cos(PI * 0.5 * i), 0, sin(PI * 0.5 * i))
		k._p(p + out * r, out, col.lightened(0.15))
	for i in 4:
		var a := low + 1 + i
		var b := low + 1 + (i + 1) % 4
		k.ix.append_array(PackedInt32Array([top, a, b, low, b, a]))
	k.kind = was


## A wire from `a` to `b` sagging by `sag`, `n` bulbs on it.
static func string(k: TownKit, a: Vector3, b: Vector3, sag: float, n: int, r := 0.13, cols: Array = BULBS, shift := 0, shine := 0.8) -> void:
	var pts := Kit.sagging(a, b, sag, n + 1)
	var was := k.kind
	k.kind = TownKit.PAINT
	var base := k.v.size()
	var bits := 0
	for i in range(0, n + 3, 2):
		var p: Vector3 = pts[mini(i, n + 1)]
		k._p(p + Vector3(0, 0.011, 0), Vector3.UP, Color("5f8f6c"))
		k._p(p - Vector3(0, 0.011, 0), Vector3.UP, Color("5f8f6c"))
		if i > 0:
			k._face(base + bits * 2 - 2, base + bits * 2, base + bits * 2 + 1, base + bits * 2 - 1)
		bits += 1
	k.kind = was
	for i in range(1, n + 1):
		var col: Color = cols[(i + shift) % cols.size()]
		var on := int(i / 2) * 2
		var p := (pts[on] as Vector3).lerp(pts[mini(on + 2, n + 1)], 0.5 * (i % 2)) - Vector3(0, r * 1.2, 0)
		bulb(k, p, r, col)
		k.light(p, col, shine)


# --- Ribbon and fir -----------------------------------------------------------------------------

## A bow facing `turn`'s +z, `s` wide to either side, its two tails hanging.
static func bow(k: TownKit, c: Vector3, turn: Basis, s: float, col := RED, tails := 1.0) -> void:
	var was := k.kind
	k.kind = TownKit.PAINT
	var front := turn * Vector3(0, 0, 1)
	var dark := col.darkened(0.28)
	for side: float in [-1.0, 1.0]:
		var line := [Vector2(0.0, 0.06), Vector2(0.38, 0.42), Vector2(0.82, 0.46), Vector2(1.0, 0.12), Vector2(0.84, -0.24), Vector2(0.36, -0.2), Vector2(0.0, -0.06)]
		var hub := k._p(c + turn * (Vector3(side * 0.6, 0.12, 0.2) * s), front, col.lightened(0.16))
		for p: Vector2 in line:
			k._p(c + turn * (Vector3(side * p.x, p.y, 0.02) * s), (front + turn * Vector3(side * (p.x - 0.55), p.y, 0) * 1.4).normalized(), col if p.y > 0.0 else dark)
		for i in line.size() - 1:
			k.ix.append_array(PackedInt32Array([hub, hub + 2 + i, hub + 1 + i] if side > 0.0 else [hub, hub + 1 + i, hub + 2 + i]))
		# The hollow of the loop, and the tail under it.
		k.tri(c + turn * (Vector3(side * 0.34, 0.1, 0.21) * s), c + turn * (Vector3(side * 0.74, 0.24, 0.24) * s), c + turn * (Vector3(side * 0.76, 0.0, 0.24) * s), dark, dark.darkened(0.2), dark)
		if tails > 0.0:
			var a := c + turn * (Vector3(side * 0.02, 0.0, 0.05) * s)
			var b := c + turn * (Vector3(side * 0.24, -0.02, 0.05) * s)
			var long := tails * s
			var d := c + turn * (Vector3(side * 0.62, 0, 0.1) * s) - turn * Vector3(0, long * 0.98, 0)
			var e := c + turn * (Vector3(side * 0.26, 0, 0.1) * s) - turn * Vector3(0, long * 1.1, 0)
			k.quad(a, b, d, e, col, dark)
	k.kind = was
	bulb(k, c + turn * Vector3(0, 0, 0.12 * s), 0.17 * s, col.lightened(0.1), TownKit.PAINT)


## A rope of fir twigs along `pts`, `r` thick, thinner at its ends when `taper`.
static func pine(k: TownKit, pts: Array, r: float, sides := 4, taper := false) -> void:
	var rad := []
	for i in pts.size():
		var t := float(i) / (pts.size() - 1)
		rad.append(r * (0.6 + 0.55 * sin(PI * t) if taper else 1.0 + 0.14 * sin(i * 2.6)))
	var was := k.kind
	k.kind = TownKit.LEAF
	var base := k.v.size()
	k.tube(pts, rad, FIR_LOW.lerp(FIR, 0.55), sides, FIR)
	for i in range(base, k.v.size()):
		var q := i - base
		k.uv2[i] = Vector2(float(q % (sides + 1)) * 1.0, floorf(float(q) / (sides + 1)) * 1.8)
		k.c[i] = FIR_LOW.lerp(FIR.lightened(0.12), clampf(0.5 + 0.6 * k.n[i].y, 0.0, 1.0))
	k.kind = was


## A garland of fir sagging from `a` to `b` with bulbs in it, a red bow where it starts
## (`bows` 1) or at both ends (2), all facing `turn`'s +z.
static func swag(k: TownKit, a: Vector3, b: Vector3, sag: float, turn: Basis, bows := 1, r := 0.13, bulbs := 0, shift := 0) -> void:
	var n := maxi(4, int(a.distance_to(b) / 0.75))
	var pts := Kit.sagging(a, b, sag, n)
	pine(k, pts, r, 4, true)
	var front := turn * Vector3(0, 0, 1)
	var many := bulbs if bulbs > 0 else maxi(3, int(a.distance_to(b) / 0.55))
	for i in many:
		var t := (i + 0.5) / many * n
		var p: Vector3 = (pts[int(t)] as Vector3).lerp(pts[mini(int(t) + 1, n)], fmod(t, 1.0)) + front * r * 0.95 - Vector3(0, r * 0.35, 0)
		var col: Color = BULBS[(i + shift) % BULBS.size()]
		bulb(k, p, 0.08, col)
		if i % 2 == 0:
			k.light(p, col, 0.85)
	if bows > 0:
		bow(k, a + front * r * 1.2, turn, r * 2.6)
	if bows > 1:
		bow(k, b + front * r * 1.2, turn, r * 2.6)


## A wreath of fir on a wall or a door facing `turn`'s +z: berries, a bow at its foot, a
## golden bell in its middle.
static func wreath(k: TownKit, c: Vector3, turn: Basis, r: float, bell := true) -> void:
	var pts := []
	for i in 11:
		var a := TAU * i / 10.0
		pts.append(c + turn * Vector3(sin(a) * r, cos(a) * r, 0.05))
	pine(k, pts, r * 0.3, 4)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var col: Color = [RED, GOLD][i % 2]
		bulb(k, c + turn * Vector3(sin(a) * r, cos(a) * r, r * 0.34), r * 0.11, col)
	k.light(c + turn * Vector3(0, r * 0.4, r * 0.5), BULBS[1], 1.1)
	bow(k, c + turn * Vector3(0, -r * 0.98, r * 0.34), turn, r * 0.62)
	if bell:
		k.of(TownKit.GOLD, func() -> void: k.lathe(c + turn * Vector3(0, -r * 0.42, 0.08), [[r * 0.34, 0.0], [r * 0.24, r * 0.14], [r * 0.2, r * 0.4], [0.0, r * 0.52]], GOLD, 7))


## Stripes of two colours winding round a pipe through `pts`, true slanting ones.
static func striped(k: TownKit, pts: Array, r: float, a := RED, b := CREAM, twist := 0.62, stripes := 4) -> void:
	var was := k.kind
	k.kind = TownKit.PAINT
	var frames: Array[Basis] = []
	var side := Vector3.ZERO
	for i in pts.size():
		var ahead: Vector3 = ((pts[mini(i + 1, pts.size() - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
		if side == Vector3.ZERO:
			side = ahead.cross(Vector3.RIGHT if absf(ahead.x) < 0.8 else Vector3.UP).normalized()
		side = (side - ahead * side.dot(ahead)).normalized()
		frames.append(Basis(side, ahead, ahead.cross(side)))
	for s in stripes:
		var col := a if s % 2 == 0 else b
		var base := k.v.size()
		for i in pts.size():
			for j in 3:
				var g := TAU * (s + j * 0.5) / stripes + i * twist
				var out: Vector3 = frames[i].x * cos(g) + frames[i].z * sin(g)
				k._p((pts[i] as Vector3) + out * r, out, col.lerp(col.darkened(0.2), clampf(-out.y, 0.0, 1.0)))
		for i in pts.size() - 1:
			for j in 2:
				var q := base + i * 3 + j
				k._face(q, q + 3, q + 4, q + 1)
	k.kind = was


# --- Things that stand about --------------------------------------------------------------------

## A wrapped present `size` big, a bow on it; without `back` it leans on something.
static func gift(k: TownKit, foot: Vector3, size: Vector3, paper: int, yaw := 0.0, back := true) -> void:
	var pair: Array = PAPERS[paper % PAPERS.size()]
	var col: Color = pair[0]
	var band: Color = pair[1]
	k.on(foot, yaw, func() -> void:
		var was := k.kind
		k.kind = TownKit.PAINT
		var h := size * 0.5
		for f in 4:
			if f == 2 and not back:
				continue
			var turn := Basis(Vector3.UP, f * PI * 0.5)
			var x := h.x if f % 2 == 0 else h.z
			var z := h.z if f % 2 == 0 else h.x
			var w := size.x * 0.11
			var top := size.y * 0.78
			k.quad(turn * Vector3(-x, top, z), turn * Vector3(x, top, z), turn * Vector3(x, 0, z), turn * Vector3(-x, 0, z), col, col.darkened(0.22))
			# The lid stands out a little; the ribbon runs over both.
			k.quad(turn * Vector3(-x, size.y, z) * Vector3(1.06, 1, 1.06), turn * Vector3(x, size.y, z) * Vector3(1.06, 1, 1.06), turn * Vector3(x, top, z) * Vector3(1.06, 1, 1.06), turn * Vector3(-x, top, z) * Vector3(1.06, 1, 1.06), col.lightened(0.14), col)
			k.quad(turn * Vector3(-w, size.y, z * 1.08), turn * Vector3(w, size.y, z * 1.08), turn * Vector3(w, 0, z * 1.08), turn * Vector3(-w, 0, z * 1.08), band, band.darkened(0.14))
		var y := Vector3(0, size.y, 0)
		k.quad(y + Vector3(-h.x, 0, -h.z) * 1.06, y + Vector3(h.x, 0, -h.z) * 1.06, y + Vector3(h.x, 0, h.z) * 1.06, y + Vector3(-h.x, 0, h.z) * 1.06, col.lightened(0.2))
		var up := y + Vector3(0, 0.012, 0)
		var w := size.x * 0.11
		k.quad(up + Vector3(-w, 0, -h.z), up + Vector3(w, 0, -h.z), up + Vector3(w, 0, h.z), up + Vector3(-w, 0, h.z), band.lightened(0.1))
		k.quad(up + Vector3(-h.x, 0.004, -w), up + Vector3(h.x, 0.004, -w), up + Vector3(h.x, 0.004, w), up + Vector3(-h.x, 0.004, w), band.lightened(0.1))
		# Four loops of ribbon and their knot.
		for f in 4:
			var a := PI * 0.25 + f * PI * 0.5
			Kit.leaf(k, y, Vector3(cos(a), 1.0, sin(a)).normalized(), Vector3(cos(a), 0.62, sin(a)).normalized(), size.x * 0.44, size.x * 0.34, band, band.lightened(0.25))
		k.kind = was
		bulb(k, y + Vector3(0, size.x * 0.1, 0), size.x * 0.11, band.lightened(0.15), TownKit.PAINT))


## A great candy cane, a lantern at its crook, a bow, snow at its foot. It bends to +x.
static func cane(k: TownKit) -> void:
	var pts := []
	for i in 6:
		pts.append(Vector3(0, 0.02 + 0.464 * i, 0))
	for i in 7:
		var a := PI * (i + 1) / 6.5
		pts.append(Vector3(0.46 * (1.0 - cos(a)), 2.34 + 0.5 * sin(a), 0))
	striped(k, pts, 0.125, RED, CREAM, 0.7)
	var tip: Vector3 = pts[-1]
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[0.44, 0.0], [0.34, 0.14], [0.12, 0.24]], SNOW_LOW, 9, SNOW)
		k.ball(tip, Vector3.ONE * 0.25, CREAM, CREAM, 6, 3))
	k.of(TownKit.GOLD, func() -> void: k.lathe(tip - Vector3(0, 0.34, 0), [[0.17, 0.0], [0.05, 0.14], [0.02, 0.3]], GOLD, 6))
	k.of(TownKit.MAGIC, func() -> void: k.ball(tip - Vector3(0, 0.48, 0), Vector3(0.28, 0.34, 0.28), Color("fff0c0"), Color("ffd98a"), 7, 4))
	k.light(tip - Vector3(0, 0.48, 0), Color("ffc258"), 2.0)
	for f in 2:
		bow(k, Vector3(0, 1.72, 0.13 if f == 0 else -0.13), Basis(Vector3.UP, f * PI), 0.4, Color("23a05a"), 1.1)


## A tier of fir branches: a cone whose rim runs in drooping points, frosted at the tips.
static func skirt(k: TownKit, c: Vector3, r: float, h: float, points: int, turn := 0.0, frost := 0.6) -> void:
	var was := k.kind
	k.kind = TownKit.PAINT
	var hub := k._p(c + Vector3(0, h, 0), Vector3.UP, FIR_LOW)
	var n := points * 2
	for ring in 2:
		for i in n:
			var a := turn + TAU * i / n
			var tip := i % 2 == 0
			var far: float = r * ([0.52, 1.0][ring] if tip else [0.46, 0.74][ring])
			var y: float = h * ([0.42, 0.0][ring] if tip else [0.38, 0.2][ring])
			var out := Vector3(cos(a), 0.8, sin(a)).normalized()
			var tone := FIR_LOW.lerp(FIR, 0.75 if ring == 0 else 0.9) if tip else FIR_LOW
			k._p(c + Vector3(cos(a) * far, y, sin(a) * far), out, tone.lerp(SNOW, frost) if tip and ring == 1 else tone)
	for i in n:
		var j := (i + 1) % n
		k.ix.append_array(PackedInt32Array([hub, hub + 1 + i, hub + 1 + j, hub + 1 + i, hub + 1 + n + i, hub + 1 + n + j, hub + 1 + i, hub + 1 + n + j, hub + 1 + j]))
	k.kind = was


## A small fir in a gift-wrapped tub, 3 m high: baubles, bulbs, a star, two presents.
static func fir(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[0.42, 0.0], [0.56, 0.48], [0.4, 0.46]], RED_LOW, 9, RED)
		k.post(Vector3(0, 0.4, 0), Vector3(0, 0.8, 0), 0.12, 0.1, Color("6a4428"), 5))
	k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3.ZERO, [[0.49, 0.19], [0.54, 0.33]], GOLD, 9))
	var tiers := 4
	for i in tiers:
		var u := float(i) / (tiers - 1)
		var r := lerpf(1.18, 0.42, u)
		var y := lerpf(0.62, 2.05, u)
		skirt(k, Vector3(0, y, 0), r, lerpf(0.98, 0.78, u), 8 if i < 2 else 6, 0.4 * i)
		var many := 6 if i < 2 else 4
		for j in many:
			var a := TAU * (j + 0.5 * (i % 2)) / many + 0.3
			var p := Vector3(cos(a) * r * 0.86, y + 0.06, sin(a) * r * 0.86)
			var col: Color = BULBS[(j * 2 + i) % BULBS.size()]
			if j % 2 == 0 and (i > 0 or j == 2):
				bulb(k, p - Vector3(0, 0.06, 0), 0.14, col, TownKit.CRYSTAL)
			elif j % 2 == 0:
				k.of(TownKit.CRYSTAL, func() -> void: k.ball(p - Vector3(0, 0.05, 0), Vector3.ONE * 0.27, col, col.darkened(0.3), 5, 4))
			else:
				bulb(k, p, 0.09, col)
				if j % 4 == 1:
					k.light(p, col, 1.1)
	Kit.star(k, Vector3(0, 3.02, 0), Basis.IDENTITY, 0.34, Color("ffe06a"), TownKit.MAGIC)
	k.light(Vector3(0, 3.02, 0), Color("ffe06a"), 1.8)
	gift(k, Vector3(0.72, 0, 0.5), Vector3(0.52, 0.44, 0.52), 0, 0.4)
	gift(k, Vector3(-0.6, 0, 0.72), Vector3(0.42, 0.56, 0.42), 2, -0.3)


## A snowman `s` times 1.9 m high facing +z: top hat or knitted cap, scarf, mittens.
static func snowman(k: TownKit, foot: Vector3, yaw: float, s: float, scarf: Color, hat := 0) -> void:
	k.on(foot, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.ball(Vector3(0, 0.5, 0), Vector3(1.24, 1.08, 1.2), SNOW, SNOW_LOW, 9, 6)
			k.ball(Vector3(0, 1.36, 0), Vector3(0.98, 0.92, 0.94), SNOW, SNOW_LOW, 10, 7)
			# Eyes with a light in them, rosy cheeks, a smile, buttons.
			for x: float in [-1.0, 1.0]:
				k.ball(Vector3(x * 0.17, 1.44, 0.42), Vector3(0.13, 0.17, 0.09), COAL, COAL, 6, 4)
				k.ball(Vector3(x * 0.15, 1.485, 0.462), Vector3.ONE * 0.045, Color.WHITE, Color.WHITE, 3, 2)
				k.ball(Vector3(x * 0.3, 1.27, 0.365), Vector3(0.17, 0.11, 0.06), Color("ffb0b8"), Color("ffb0b8"), 6, 3, Basis(Vector3.UP, x * 0.7))
				bulb(k, Vector3(x * 0.09, 1.175, 0.43), 0.03, COAL, TownKit.PAINT)
			bulb(k, Vector3(0, 1.145, 0.435), 0.03, COAL, TownKit.PAINT)
			for i in 2:
				k.ball(Vector3(0, 0.76 - 0.24 * i, 0.55 + 0.03 * i), Vector3.ONE * 0.11, COAL, COAL, 6, 3)
			k.tube([Vector3(0, 1.32, 0.42), Vector3(0, 1.3, 0.74)], [0.075, 0.0], Color("ff8a2a"), 6)
			# The scarf, one end down in front.
			var ring := []
			for i in 9:
				var a := TAU * i / 8.0
				ring.append(Vector3(cos(a) * 0.42, 0.95 + 0.03 * sin(a * 2.0), sin(a) * 0.41))
			k.tube(ring, [0.115, 0.115, 0.115, 0.115, 0.115, 0.115, 0.115, 0.115, 0.115], scarf, 5)
			k.box(Vector3(0.22, 0.7, 0.55), Vector3(0.2, 0.5, 0.07), scarf, Basis(Vector3.RIGHT, -0.12), 0.1)
			k.box(Vector3(0.22, 0.47, 0.585), Vector3(0.21, 0.08, 0.075), CREAM, Basis(Vector3.RIGHT, -0.12), 0.0)
			# Arms of twigs, mittens on them.
			for x: float in [-1.0, 1.0]:
				k.tube([Vector3(x * 0.5, 0.78, 0.05), Vector3(x * 0.84, 0.98, 0.12), Vector3(x * 1.0, 1.24, 0.16)], [0.045, 0.04, 0.03], Color("6a4630"), 4)
				k.ball(Vector3(x * 1.03, 1.33, 0.17), Vector3(0.2, 0.24, 0.16), scarf, scarf.darkened(0.2), 5, 3)
			if hat == 0:
				k.lathe(Vector3(0, 1.72, -0.02), [[0.46, 0.0], [0.47, 0.05], [0.3, 0.07], [0.33, 0.46], [0.0, 0.5]], COAL, 11, Color("4a4058"))
				k.lathe(Vector3(0, 1.72, -0.02), [[0.315, 0.09], [0.33, 0.19]], RED, 11)
			else:
				k.lathe(Vector3(0, 1.62, -0.02), [[0.44, 0.0], [0.47, 0.08], [0.43, 0.16], [0.38, 0.32], [0.22, 0.48], [0.0, 0.54]], scarf, 11, scarf.lightened(0.15))
				k.lathe(Vector3(0, 1.62, -0.02), [[0.46, -0.02], [0.5, 0.06], [0.46, 0.14]], CREAM, 11)
				k.ball(Vector3(0, 2.2, -0.02), Vector3.ONE * 0.24, CREAM, Color("e8dccc"), 7, 4))
		if hat == 0:
			# Holly on the hat.
			for x: float in [-1.0, 1.0]:
				k.of(TownKit.PAINT, func() -> void: k.tri(Vector3(0.12, 1.87, 0.31), Vector3(0.12 + x * 0.16, 1.98, 0.3), Vector3(0.12 + x * 0.06, 1.8, 0.33), FIR, FIR, FIR_LOW))
			bulb(k, Vector3(0.12, 1.88, 0.34), 0.05, RED), s)


# --- The sleigh ----------------------------------------------------------------------------------

## A reindeer in harness, walking on air or snow, about 1.9 m to its antlers' tips; its nose
## glows when it leads. It looks to +z; `step` shifts its legs.
static func reindeer(k: TownKit, at: Vector3, leader: bool, step: float) -> void:
	var coat := Color("b47a48")
	var pale := Color("f0dcbc")
	k.on(at, 0.0, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.ball(Vector3(0, 0.86, 0), Vector3(0.6, 0.62, 1.12), coat.lightened(0.08), coat.darkened(0.25), 8, 5)
			k.tube([Vector3(0, 0.98, 0.36), Vector3(0, 1.24, 0.56)], [0.21, 0.17], coat, 7)
			k.ball(Vector3(0, 1.4, 0.64), Vector3(0.46, 0.46, 0.5), coat.lightened(0.1), coat, 8, 5)
			k.ball(Vector3(0, 1.3, 0.88), Vector3(0.28, 0.24, 0.34), pale, pale.darkened(0.1), 6, 4)
			k.ball(Vector3(0, 1.0, -0.6), Vector3(0.2, 0.24, 0.2), pale, pale, 5, 3)
			for x: float in [-1.0, 1.0]:
				k.ball(Vector3(x * 0.17, 1.45, 0.82), Vector3(0.09, 0.13, 0.07), COAL, COAL, 5, 2)
				k.ball(Vector3(x * 0.3, 1.5, 0.56), Vector3(0.24, 0.1, 0.12), coat, coat.darkened(0.15), 4, 2, Basis(Vector3.BACK, x * 0.35))
				# Antlers.
				k.tube([Vector3(x * 0.1, 1.58, 0.6), Vector3(x * 0.26, 1.82, 0.5), Vector3(x * 0.3, 2.08, 0.6)], [0.04, 0.035, 0.012], Color("8a6240"), 4)
				k.tube([Vector3(x * 0.24, 1.78, 0.52), Vector3(x * 0.44, 1.94, 0.6)], [0.03, 0.01], Color("8a6240"), 3)
				# Legs: two forward, two back.
				var swing := 0.34 * sin(step + (0.0 if x > 0.0 else PI))
				k.tube([Vector3(x * 0.17, 0.7, 0.36), Vector3(x * 0.18, 0.42, 0.42 + swing), Vector3(x * 0.18, 0.1, 0.34 + swing * 1.5)], [0.1, 0.07, 0.06], coat.darkened(0.12), 5)
				k.tube([Vector3(x * 0.17, 0.74, -0.36), Vector3(x * 0.18, 0.42, -0.36 - swing), Vector3(x * 0.18, 0.1, -0.52 - swing * 1.5)], [0.12, 0.075, 0.06], coat.darkened(0.12), 5)
				bulb(k, Vector3(x * 0.18, 0.1, 0.35 + swing * 1.5), 0.1, COAL, TownKit.PAINT)
				bulb(k, Vector3(x * 0.18, 0.1, -0.53 - swing * 1.5), 0.1, COAL, TownKit.PAINT)
			# A red blanket.
			k.ball(Vector3(0, 0.93, -0.06), Vector3(0.66, 0.6, 0.52), RED, RED_LOW, 8, 4))
		k.of(TownKit.GOLD, func() -> void:
			var collar := []
			for i in 7:
				var a := TAU * i / 6.0
				collar.append(Vector3(cos(a) * 0.24, 1.08 + sin(a) * 0.2, 0.46 - sin(a) * 0.12))
			k.tube(collar, [0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05], GOLD, 3))
		bulb(k, Vector3(0, 0.86, 0.68), 0.075, GOLD, TownKit.GOLD)
		if leader:
			bulb(k, Vector3(0, 1.36, 1.06), 0.085, Color("ff3040"))
			k.light(Vector3(0, 1.36, 1.1), Color("ff4050"), 1.6)
		else:
			bulb(k, Vector3(0, 1.36, 1.05), 0.055, COAL, TownKit.PAINT))


## The red sleigh on golden runners, a sack and presents in it, Father Christmas at the
## reins, two pairs of reindeer before it: 8 m long, looking to +z, its middle at the origin.
static func sleigh(k: TownKit) -> void:
	k.on(Vector3(0, 0, -2.5), 0.0, func() -> void:
		# The body: its rim rises behind, dips at the door and curls up in front.
		var rim := [Vector2(-1.35, 1.92), Vector2(-1.2, 1.7), Vector2(-0.7, 1.24), Vector2(0.0, 1.02), Vector2(0.65, 1.06), Vector2(1.1, 1.36), Vector2(1.3, 1.72), Vector2(1.18, 1.92)]
		var keel := [Vector2(-1.2, 0.95), Vector2(-1.05, 0.62), Vector2(-0.7, 0.46), Vector2(0.0, 0.42), Vector2(0.6, 0.44), Vector2(1.0, 0.62), Vector2(1.18, 1.1), Vector2(1.16, 1.7)]
		k.of(TownKit.PAINT, func() -> void:
			for x: float in [-1.0, 1.0]:
				for i in rim.size() - 1:
					var a := Vector3(x * 0.8, rim[i].y, rim[i].x)
					var b := Vector3(x * 0.8, rim[i + 1].y, rim[i + 1].x)
					var c := Vector3(x * 0.62, keel[i + 1].y, keel[i + 1].x)
					var d := Vector3(x * 0.62, keel[i].y, keel[i].x)
					if x > 0.0:
						k.quad(b, a, d, c, RED, RED_LOW)
					else:
						k.quad(a, b, c, d, RED, RED_LOW)
			for i in keel.size() - 1:
				k.quad(Vector3(-0.62, keel[i].y, keel[i].x), Vector3(0.62, keel[i].y, keel[i].x), Vector3(0.62, keel[i + 1].y, keel[i + 1].x), Vector3(-0.62, keel[i + 1].y, keel[i + 1].x), RED_LOW)
			k.quad(Vector3(-0.8, 1.92, -1.35), Vector3(0.8, 1.92, -1.35), Vector3(0.62, 0.95, -1.2), Vector3(-0.62, 0.95, -1.2), RED, RED_LOW)
			k.quad(Vector3(-0.8, 1.92, 1.18), Vector3(0.8, 1.92, 1.18), Vector3(0.8, 1.36, 1.1), Vector3(-0.8, 1.36, 1.1), RED, RED_LOW)
			k.box(Vector3(0, 0.86, 0.1), Vector3(1.3, 0.14, 0.6), CREAM)
			k.box(Vector3(0, 1.2, -0.24), Vector3(1.3, 0.66, 0.14), CREAM, Basis(Vector3.RIGHT, -0.15)))
		k.of(TownKit.GOLD, func() -> void:
			for x: float in [-1.0, 1.0]:
				k.tube(rim.map(func(p: Vector2) -> Vector3: return Vector3(x * 0.82, p.y + 0.02, p.x)), [0.07, 0.07, 0.07, 0.07, 0.07, 0.07, 0.07, 0.08], GOLD, 5)
				k.tube([Vector3(x * 0.7, 0.3, -1.5), Vector3(x * 0.7, 0.07, -1.15), Vector3(x * 0.7, 0.05, 0.9), Vector3(x * 0.7, 0.2, 1.45), Vector3(x * 0.7, 0.62, 1.75), Vector3(x * 0.7, 0.98, 1.6), Vector3(x * 0.7, 0.86, 1.36)], [0.055, 0.055, 0.055, 0.055, 0.055, 0.05, 0.04], GOLD, 5)
				for z: float in [-0.8, 0.6]:
					k.tube([Vector3(x * 0.7, 0.07, z), Vector3(x * 0.62, 0.5, z)], [0.045, 0.045], GOLD, 4)
				Kit.medal(k, Vector3(x * 0.735, 0.78, -0.2), Basis(Vector3.UP, x * PI * 0.5) * Basis(Vector3.RIGHT, -0.28), Kit.star_line(0.24), Vector2.ZERO, 0.07, GOLD, Color("fff0b0")))
		for x: float in [-1.0, 1.0]:
			for i in 5:
				var p: Vector2 = (rim[i + 1] as Vector2).lerp(rim[i + 2], 0.5)
				var col: Color = BULBS[(i * 2 + (1 if x > 0.0 else 0)) % BULBS.size()]
				bulb(k, Vector3(x * 0.9, p.y - 0.12, p.x), 0.07, col)
				k.light(Vector3(x * 0.92, p.y - 0.12, p.x), col, 0.9)
		# The sack and what looks out of it.
		k.of(TownKit.PAINT, func() -> void:
			k.ball(Vector3(0, 1.45, -0.78), Vector3(1.2, 1.36, 0.95), Color("c8894a"), Color("8a5a30"), 9, 6, Basis.IDENTITY, 0.08, 1.0)
			k.tube([Vector3(-0.3, 2.08, -0.78), Vector3(0, 2.16, -0.6), Vector3(0.3, 2.08, -0.78), Vector3(0, 2.06, -0.96), Vector3(-0.3, 2.08, -0.78)], [0.08, 0.08, 0.08, 0.08, 0.08], Color("e0a868"), 5))
		gift(k, Vector3(-0.18, 2.0, -0.86), Vector3(0.44, 0.44, 0.44), 2, 0.4)
		gift(k, Vector3(0.42, 0.62, 0.72), Vector3(0.4, 0.44, 0.4), 4, 0.2)
		gift(k, Vector3(-0.38, 0.62, 0.74), Vector3(0.44, 0.36, 0.4), 5, -0.2)
		_santa(k)
		# The reins.
		k.of(TownKit.PAINT, func() -> void:
			for x: float in [-1.0, 1.0]:
				k.tube([Vector3(x * 0.3, 1.36, 0.6), Vector3(x * 0.5, 1.34, 2.4), Vector3(x * 0.5, 1.2, 4.9)], [0.025, 0.025, 0.02], Color("8a3a20"), 3)))
	reindeer(k, Vector3(-0.52, 0, 0.6), false, 0.4)
	reindeer(k, Vector3(0.52, 0, 0.6), false, 2.6)
	reindeer(k, Vector3(-0.52, 0, 2.5), false, 3.4)
	reindeer(k, Vector3(0.52, 0, 2.5), true, 1.2)


## Father Christmas on the sleigh's bench.
static func _santa(k: TownKit) -> void:
	var skin := Color("ffd6b8")
	k.of(TownKit.PAINT, func() -> void:
		k.ball(Vector3(0, 1.3, 0.12), Vector3(0.8, 0.86, 0.7), RED, RED_LOW, 9, 6)
		k.ball(Vector3(0, 1.94, 0.16), Vector3(0.62, 0.58, 0.56), skin, skin.darkened(0.08), 9, 6)
		k.ball(Vector3(0, 1.76, 0.34), Vector3(0.62, 0.52, 0.4), CREAM, Color("e4dcd8"), 8, 5, Basis.IDENTITY, 0.07, 2.0)
		k.ball(Vector3(0, 1.93, 0.46), Vector3.ONE * 0.13, Color("ff9a8a"), Color("ff9a8a"), 5, 3)
		k.lathe(Vector3(0, 2.1, 0.14), [[0.34, -0.06], [0.38, 0.02], [0.34, 0.1]], CREAM, 9)
		k.tube([Vector3(0, 2.14, 0.14), Vector3(0, 2.38, 0.08), Vector3(0.12, 2.56, -0.06), Vector3(0.3, 2.5, -0.22)], [0.31, 0.22, 0.12, 0.05], RED, 8)
		k.ball(Vector3(0.33, 2.44, -0.25), Vector3.ONE * 0.18, CREAM, CREAM, 6, 4)
		for x: float in [-1.0, 1.0]:
			k.ball(Vector3(x * 0.13, 2.0, 0.42), Vector3(0.07, 0.1, 0.05), COAL, COAL, 5, 3)
			k.tube([Vector3(x * 0.34, 1.52, 0.14), Vector3(x * 0.46, 1.34, 0.34), Vector3(x * 0.3, 1.36, 0.6)], [0.14, 0.12, 0.1], RED, 6)
			k.ball(Vector3(x * 0.3, 1.36, 0.64), Vector3.ONE * 0.2, FIR_LOW, FIR_LOW, 6, 4))


# --- Ice ------------------------------------------------------------------------------------------

## A snowflake of ice standing on a block of it, 3.4 m high.
static func ice_flake(k: TownKit) -> void:
	_ice_plinth(k, 0.95)
	var c := Vector3(0, 2.15, 0)
	k.of(TownKit.CRYSTAL, func() -> void:
		Kit.medal(k, c, Basis.IDENTITY, Kit.star_line(0.5, 6, 0.6), Vector2.ZERO, 0.2, ICE, Color("ffffff"), 0.05)
		for i in 6:
			var turn := Basis(Vector3.BACK, TAU * i / 6.0)
			_blade(k, c, turn, Vector2(0, 0.3), Vector2(0, 1.32), 0.13)
			for s: float in [-1.0, 1.0]:
				_blade(k, c, turn, Vector2(0, 0.62), Vector2(s * 0.34, 0.92), 0.09)
				_blade(k, c, turn, Vector2(0, 0.92), Vector2(s * 0.24, 1.16), 0.07))
	k.light(c, Color("a8e4ff"), 3.2)
	for i in 6:
		k.light(c + Vector3(sin(TAU * i / 6.0), cos(TAU * i / 6.0), 0) * 1.3, Color("dff6ff"), 0.8)


## A long lozenge of ice in the flake's plane from `a` to `b`.
static func _blade(k: TownKit, c: Vector3, turn: Basis, a: Vector2, b: Vector2, w: float) -> void:
	var side := Vector2(a.y - b.y, b.x - a.x).normalized() * w
	var mid := a.lerp(b, 0.45)
	var hubs: Array[int] = []
	for z: float in [1.0, -1.0]:
		hubs.append(k._p(c + turn * Vector3(mid.x, mid.y, z * w * 0.8), turn * Vector3(0, 0, z), Color("f0fbff")))
	var rim: Array[int] = []
	for p: Vector2 in [a, mid + side, b, mid - side]:
		rim.append(k._p(c + turn * Vector3(p.x, p.y, 0), turn * Vector3(p.x - mid.x, p.y - mid.y, 0).normalized(), ICE))
	for i in 4:
		var j := (i + 1) % 4
		k.ix.append_array(PackedInt32Array([hubs[0], rim[i], rim[j], hubs[1], rim[j], rim[i]]))


static func _ice_plinth(k: TownKit, r: float) -> void:
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[r * 1.35, 0.0], [r * 1.15, 0.12], [r * 0.7, 0.2]], SNOW_LOW, 11, SNOW))
	k.of(TownKit.CRYSTAL, func() -> void:
		k.lathe(Vector3(0, 0.1, 0), [[r * 0.86, 0.0], [r * 0.8, 0.5], [r * 0.62, 0.62], [r * 0.4, 0.74], [0.0, 0.76]], Color("5fb8ea"), 6, Color("d8f4ff"), true))


## A small palace of ice with lights in its heart, 3.6 m high.
static func ice_palace(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[2.1, 0.0], [1.85, 0.16], [1.3, 0.26]], SNOW_LOW, 14, SNOW))
	k.of(TownKit.CRYSTAL, func() -> void:
		for s: Array in [[0.0, -0.2, 0.62, 2.0, 1.5], [-0.95, 0.35, 0.4, 1.15, 1.05], [0.95, 0.35, 0.4, 1.3, 1.1], [-0.6, -0.85, 0.34, 1.6, 0.95], [0.62, -0.85, 0.34, 1.45, 0.95]]:
			var foot := Vector3(s[0], 0.2, s[1])
			var r: float = s[2]
			var h: float = s[3]
			k.lathe(foot, [[r, 0.0], [r * 0.9, h * 0.9], [r * 1.12, h]], Color("6fc0ee"), 7, Color("c8efff"), true)
			k.lathe(foot + Vector3(0, h, 0), [[r * 1.3, 0.0], [r * 0.6, float(s[4]) * 0.45], [0.0, s[4]]], Color("8f9cff"), 7, Color("f2f0ff"), true)
		k.lathe(Vector3(0, 0.2, 0.42), [[0.9, 0.0], [0.86, 0.62]], Color("7accf2"), 9, Color("d8f6ff"), true))
	k.of(TownKit.MAGIC, func() -> void:
		k.panel(Vector3(0, 0.24, 1.29), Basis.IDENTITY, 0.52, 0.78, Color("fff2c4"), Color("ffd070"))
		k.panel(Vector3(0, 1.45, 0.41), Basis.IDENTITY, 0.3, 0.5, Color("fff2c4"), Color("ffd070"))
		for x: float in [-1.0, 1.0]:
			k.panel(Vector3(x * 0.95, 0.8, 0.75), Basis.IDENTITY, 0.22, 0.38, Color("fff2c4"), Color("ffd070")))
	k.light(Vector3(0, 0.7, 1.5), Color("ffd98a"), 2.2)
	k.light(Vector3(0, 2.6, 0), Color("9fdcff"), 3.4)
	for p: Array in [[0.0, 3.75, -0.2], [-0.95, 2.45, 0.35], [0.95, 2.65, 0.35], [-0.6, 2.8, -0.85], [0.62, 2.65, -0.85]]:
		bulb(k, Vector3(p[0], p[1], p[2]), 0.09, Color("e8f8ff"))
		k.light(Vector3(p[0], p[1], p[2]), Color("e0f6ff"), 1.3)


# --- Over the way ---------------------------------------------------------------------------------

## The mistletoe arch: a bow of fir over a street, `half` its half width, `spring` where the
## curve begins; red ribbon winds round it, bulbs and baubles in it, the mistletoe in its
## middle.
static func arch(k: TownKit, half: float, spring: float) -> void:
	var line := []
	for i in 6:
		line.append(Vector3(half, spring * i / 5.0, 0))
	for i in 9:
		var a := PI * (i + 1) / 10.0
		line.append(Vector3(cos(a) * half, spring + sin(a) * half * 0.62, 0))
	for i in 6:
		line.append(Vector3(-half, spring * (5 - i) / 5.0, 0))
	pine(k, line, 0.4, 8)
	# Loose tufts, so its edge is not a pipe's.
	for i in line.size():
		var p: Vector3 = line[i]
		k.foliage(p + Vector3(0.12 * sin(i * 2.0), 0, 0.16 * (1.0 if i % 2 else -1.0)), Vector3(0.96, 0.9, 0.86), FIR, FIR_LOW, 4.0, i * 1.3, 6, 4)
	# The ribbon round it.
	var steps := (line.size() - 1) * 3
	var was := k.kind
	k.kind = TownKit.PAINT
	var base := k.v.size()
	for i in steps + 1:
		var t := float(i) / 3.0
		var p: Vector3 = (line[int(t)] as Vector3).lerp(line[mini(int(t) + 1, line.size() - 1)], fmod(t, 1.0))
		var ahead: Vector3 = ((line[mini(int(t) + 1, line.size() - 1)] as Vector3) - (line[maxi(int(t) - 1, 0)] as Vector3)).normalized()
		var other := ahead.cross(Vector3.BACK).normalized()
		var g := i * 0.62
		var out := Vector3.BACK * cos(g) + other * sin(g)
		for e: float in [-0.14, 0.14]:
			k._p(p + out * 0.6 + ahead * e, out, RED if e > 0.0 else RED.lightened(0.18))
	for i in steps:
		k._face(base + i * 2, base + i * 2 + 1, base + i * 2 + 3, base + i * 2 + 2)
	k.kind = was
	for i in line.size() * 2 - 1:
		var p: Vector3 = (line[i / 2] as Vector3).lerp(line[mini(i / 2 + 1, line.size() - 1)], 0.5 * (i % 2))
		var z := 0.58 if i % 2 else -0.58
		var col: Color = BULBS[i % BULBS.size()]
		var at := p + Vector3(0.22 * sin(i * 1.7), 0.1 * cos(i * 2.1), z)
		bulb(k, at, 0.1, col)
		if i % 2 == 0:
			k.light(at, col, 1.3)
	var top := Vector3(0, spring + half * 0.62, 0)
	for f in 2:
		var turn := Basis(Vector3.UP, f * PI)
		bow(k, top + turn * Vector3(0, 0.1, 0.6), turn, 1.25, RED, 0.9)
		k.of(TownKit.GOLD, func() -> void:
			for x: float in [-1.0, 1.0]:
				k.lathe(top + turn * Vector3(x * 0.34, -0.92, 0.66), [[0.3, 0.0], [0.21, 0.14], [0.17, 0.38], [0.0, 0.5]], GOLD, 8, Color("fff0b0"), false, Basis(Vector3.BACK, x * 0.3)))
	# The mistletoe on its thread: pairs of pale leaves, white berries.
	k.of(TownKit.PAINT, func() -> void:
		var hang := top - Vector3(0, 1.15, 0)
		for i in 10:
			var a := i * 2.4
			var out := Vector3(cos(a), -0.35 - 0.05 * i, sin(a)).normalized()
			Kit.leaf(k, hang, Vector3(-sin(a), 0.4, cos(a)).normalized(), out, 0.62, 0.24, Color("7fbf6a"), Color("c4ec9a")))
	for i in 6:
		var a := i * 2.4 + 1.0
		bulb(k, top - Vector3(cos(a) * 0.2, 1.38 + 0.05 * i, sin(a) * 0.2), 0.075, Color("fffdf4"))
	k.light(top - Vector3(0, 1.5, 0), Color("f4ffe0"), 1.6)
	# Presents at its feet.
	for s: float in [-1.0, 1.0]:
		k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3(s * half, 0, 0), [[0.72, 0.0], [0.6, 0.42], [0.66, 0.5], [0.4, 0.5]], RED_LOW, 10, RED))
		gift(k, Vector3(s * (half + 0.95), 0, 0.25), Vector3(0.7, 0.6, 0.7), 1 if s > 0.0 else 4, s * 0.4)
		gift(k, Vector3(s * (half + 0.85), 0, -0.6), Vector3(0.5, 0.74, 0.5), 5 if s > 0.0 else 2, -s * 0.3)


# --- On the Tree of Light -------------------------------------------------------------------------

## A great glass bauble hanging `thread` metres under `top`, `r` in radius: a golden cap and
## belt, the light of the sky in it.
static func bauble(k: TownKit, top: Vector3, thread: float, r: float, col: Color, sides := 9, belt := true) -> void:
	var c := top - Vector3(0, thread + r, 0)
	if thread > 0.0:
		k.of(TownKit.GOLD, func() -> void: k.post(top, c + Vector3(0, r, 0), 0.03, 0.03, GOLD, 3))
	k.of(TownKit.CRYSTAL, func() -> void: k.ball(c, Vector3.ONE * r * 2.0, col.lightened(0.16), col.darkened(0.34), sides, maxi(4, sides * 2 / 3)))
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(c + Vector3(0, r * 0.9, 0), [[r * 0.34, 0.0], [r * 0.34, r * 0.2], [r * 0.12, r * 0.3]], GOLD, 7)
		if belt:
			k.lathe(c, [[r * 0.98, r * -0.12], [r * 1.02, 0.0], [r * 0.98, r * 0.12]], GOLD, sides))
	if belt:
		for i in 8:
			var a := TAU * i / 8.0
			var y := 0.3 if i % 2 else -0.3
			bulb(k, c + Vector3(cos(a), 0, sin(a)) * r * 0.95 + Vector3(0, y * r, 0), r * 0.09, Color("fffaf0"), TownKit.PAINT)
	k.light(c + Vector3(0, r * 0.3, 0), col.lightened(0.3), r * 2.6)


const Kit := preload("res://world/town/quarters/heart_kit.gd")
