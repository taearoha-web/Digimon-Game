extends RefCounted
## Where the Christmas dressing stands in the town (ChristmasTown builds it): the Tree of
## Light as the Christmas tree, the plaza, the avenue, the market, the academy, the temple
## and the gardens between. The things themselves are drawn by ChristmasArt; the places are
## read from TownPlan and the quarters. Pieces are merged by neighbourhood, so all of it is
## some thirty draws, and every one of them is drawn from near only, but the tree's crown.

const Art := preload("res://world/christmas_art.gd")
const Kit := preload("res://world/town/quarters/heart_kit.gd")
const Heart := preload("res://world/town/quarters/heart.gd")
const Avenue := preload("res://world/town/quarters/avenue.gd")
const Homes := preload("res://world/town/quarters/avenue_houses.gd")

const RED := Art.RED
## The families of snowmen: [x, z, yaw, size, scarf, hat]. The first stands on the plaza, by
## the south steps of the Tree of Light; the second on the lawn by the avenue's end.
const SNOWMEN: Array = [
	[-3.75, 9.35, 0.32, 1.0, Color("e0202f"), 0], [3.75, 9.3, -0.32, 0.92, Color("3f78ea"), 1], [4.95, 9.95, -0.5, 0.58, Color("ffb52e"), 1],
	[7.2, 30.9, -0.45, 1.0, Color("23a05a"), 0], [8.0, 29.7, -0.6, 0.62, Color("ff7fae"), 1],
]
## Candy canes with a lantern: [x, z, the way they bend (yaw)].
const CANE_RING := 21.0
const CANE_WIDE := 0.21
const CANE_X := 3.45
const CANE_ROWS: Array[float] = [48.2, 60.5, 72.3, 84.1, 96.2]
## Little firs (x, z, size).
const FIRS: Array[Vector3] = [
	Vector3(8.75, 3.6, 0.95), Vector3(8.75, -3.6, 0.95), Vector3(-8.75, 3.6, 0.95), Vector3(-8.75, -3.6, 0.95),
	Vector3(49.6, 9.8, 1.15), Vector3(49.6, -9.8, 1.15),
	Vector3(32.8, 5.4, 1.15), Vector3(32.8, -5.4, 1.15), Vector3(-32.8, 5.4, 1.15), Vector3(-32.8, -5.4, 1.15),
	Vector3(5.2, -32.8, 1.15), Vector3(-5.2, -32.8, 1.15),
]
## Snowflakes of ice between the moon lamps of the temple's way.
const FLAKE_X := 4.05
const FLAKE_ROWS: Array[float] = [-53.0, -59.0, -65.0]
const PALACES: Array[Vector3] = [Vector3(10.2, 0, -29.2), Vector3(-10.2, 0, -29.2)]
## The sleigh waits on the lawn south-west of the plaza, a few steps from the start, and
## leaves the short way over the lawn to the vault free (as the snowmen do to the other side).
const SLEIGH := Vector3(-15.2, 0, 28.0)
const SLEIGH_YAW := 1.2
## Its twin flies round the Tree of Light: how far out, how high, and one round in seconds.
const FLIGHT_R := 20.6
const FLIGHT_UP := 9.3
const FLIGHT_ROUND := 38.0
## The mistletoe arch over the way from the avenue to the plaza.
const ARCH := Vector3(0, 0, 30.8)
const ARCH_HALF := 4.35
const ARCH_SPRING := 4.6
## The heaps of presents round the terrace: the middles of their angles.
const HEAPS: Array[float] = [0.785, 2.356, 3.927, 5.498]
## The baubles under the crown hang this far round it.
const BAUBLES := 15


static func build(t: TownBuild) -> void:
	_tree(t)
	_plaza(t)
	_pavilions(t)
	_south(t)
	_streets(t)
	_many(t)


## Circles (x, z, radius) that what grows keeps off.
static func clear_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for s in SNOWMEN:
		out.append(Vector3(s[0], s[1], 1.7))
	for f in FIRS:
		out.append(Vector3(f.x, f.y, 1.9))
	for c in _canes():
		out.append(Vector3(c.origin.x, c.origin.z, 0.9))
	for p in PALACES:
		out.append(Vector3(p.x, p.z, 3.0))
	for z in FLAKE_ROWS:
		for s: float in [-1.0, 1.0]:
			out.append(Vector3(s * FLAKE_X, z, 1.0))
	var along := Vector3(sin(SLEIGH_YAW), 0, cos(SLEIGH_YAW))
	for d: float in [-3.0, 0.0, 3.0]:
		var p := SLEIGH + along * d
		out.append(Vector3(p.x, p.z, 2.4))
	for s: float in [-1.0, 1.0]:
		out.append(Vector3(ARCH.x + s * (ARCH_HALF + 0.5), ARCH.z, 1.9))
	return out


# --- The Tree of Light ------------------------------------------------------------------------

## The crown's clouds and, about where they grow (Heart._crown), the smaller ones that bud out
## of each: (middle, how far out its leaves reach).
static func _leaves() -> Array[Vector4]:
	var out: Array[Vector4] = []
	for c in Heart.CROWN:
		out.append(Vector4(c.x, c.y, c.z, c.w * 1.1))
		var full := smoothstep(17.0, 23.0, c.y)
		for turn: float in [-0.8, 0.95]:
			var b := atan2(c.z, c.x) + turn
			var far := c.w * (0.84 + 0.18 * full)
			out.append(Vector4(c.x + cos(b) * far, c.y + 0.6 - 0.6 * full, c.z + sin(b) * far, c.w * (0.51 + 0.2 * full) * 1.1))
	return out


## How far out the crown's leaves reach at height `y` in direction `a`: the clouds of
## Heart.CROWN and what buds out of them (`leaves`, see _leaves), measured from the trunk.
static func _reach(leaves: Array[Vector4], y: float, a: float) -> float:
	var dir := Vector2(cos(a), sin(a))
	var best := 0.0
	for c in leaves:
		var h := (y - c.y) / (c.w * 0.75)
		if absf(h) >= 1.0:
			continue
		var r := c.w * sqrt(1.0 - h * h)
		var middle := Vector2(c.x, c.z)
		var on := middle.dot(dir)
		var off := middle - dir * on
		if off.length() < r:
			best = maxf(best, on + sqrt(r * r - off.length_squared()))
	return best


## `count` places on a spiral up the crown from `low` to `high`, `turns` round it, lying on
## the leaves.
static func _spiral(leaves: Array[Vector4], low: float, high: float, turns: float, count: int, start: float, out: float) -> Array:
	var reach := PackedFloat32Array()
	for i in count:
		var u := float(i) / (count - 1)
		reach.append(_reach(leaves, lerpf(low, high, u), start + u * turns * TAU))
	var pts := []
	# The widest of its neighbours a sixteenth of a turn either way, then their mean: the
	# thread spans the gaps between the clouds.
	var near := maxi(1, roundi(float(count) / turns / 20.0))
	for i in count:
		var sum := 0.0
		for j in range(-near, near + 1):
			var most := 0.0
			for m in range(-near, near + 1):
				most = maxf(most, reach[clampi(i + j + m, 0, count - 1)])
			sum += most / float(near * 2 + 1)
		var u := float(i) / (count - 1)
		var a := start + u * turns * TAU
		pts.append(Vector3(cos(a) * (sum + out), lerpf(low, high, u), sin(a) * (sum + out)))
	return pts


static func _tree(t: TownBuild) -> void:
	t.piece("ChristmasCrown", Vector3.ZERO, 0.0, func(k: TownKit) -> void:
		# Two threads wind up it half a turn apart: coloured bulbs, and golden tinsel.
		var leaves := _leaves()
		var bulbs := _spiral(leaves, 11.9, 30.2, 4.0, 164, 0.4, 0.3)
		for i in bulbs.size():
			var col: Color = Art.BULBS[i % Art.BULBS.size()]
			Art.bulb(k, bulbs[i], lerpf(0.38, 0.27, float(i) / bulbs.size()), col)
			if i % 2 == 0:
				k.light(bulbs[i], col, 2.9)
		var tinsel := _spiral(leaves, 12.6, 30.6, 4.0, 96, 0.4 + PI, 0.1)
		var rad := []
		for i in tinsel.size():
			rad.append(0.2 if i % 2 else 0.13)
		k.of(TownKit.GOLD, func() -> void: k.tube(tinsel, rad, Color("ffd76a"), 4))
		# Glass baubles on its flanks.
		for i in 19:
			var u := (i + 0.5) / 19.0
			var a := i * 2.39996 + 0.5
			var y := lerpf(13.2, 27.5, u)
			var r := _reach(leaves, y, a) + 0.1
			if r > 1.0:
				Art.bauble(k, Vector3(cos(a) * r, y + 0.9, sin(a) * r), 0.0, lerpf(0.86, 0.6, u), Art.BULBS[(i * 2 + i / 3) % 5], 7, false)
		# The great star, two crossed, so it is a star from everywhere.
		var top := Vector3(0.1, 33.0, 0)
		k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0.1, 29.6, 0), [[0.5, 0.0], [0.16, 0.5], [0.12, 2.0]], Art.GOLD, 7))
		for f in 2:
			Kit.star(k, top, Basis(Vector3.UP, f * PI * 0.5), 2.7, Color("ffdf5e"), TownKit.MAGIC)
		k.light(top, Color("ffd24a"), 8.5)
		k.light(top, Color("fff4c8"), 4.0), {"view": TownBuild.SKYLINE, "shadow": false})
	t.piece("ChristmasBaubles", Vector3.ZERO, 0.0, _hanging, {"open": true, "shadow": false, "view": 90.0})
	t.piece("ChristmasTrunk", Vector3.ZERO, 0.0, _trunk, {"shadow": false, "view": 90.0})


## What hangs from the crown's underside, over the heads: great baubles, golden stars.
static func _hanging(k: TownKit) -> void:
	for i in BAUBLES:
		var a := TAU * (i + 0.75) / BAUBLES
		var r := 10.9 + 1.2 * sin(i * 2.7)
		var big := 0.52 + 0.24 * absf(sin(i * 1.9 + 0.6))
		var bottom := 6.5 + 1.5 * absf(sin(i * 2.3 + 1.0))
		var top := Vector3(cos(a) * r, 11.8, sin(a) * r)
		Art.bauble(k, top, 11.8 - bottom - big * 2.0, big, Art.BULBS[(i * 2 + i / 5) % 5])
		if i % 3 == 0:
			var b := a - TAU * 0.5 / BAUBLES
			var p := Vector3(cos(b) * 12.6, 7.6 + 0.5 * sin(i * 1.4), sin(b) * 12.6)
			k.of(TownKit.GOLD, func() -> void: k.post(Vector3(p.x, 11.8, p.z), p, 0.02, 0.02, Art.GOLD, 3))
			Kit.star(k, p, Basis(Vector3.UP, PI * 0.5 - b), 0.62, Color("ffdf5e"), TownKit.MAGIC)
			k.light(p, Color("ffd24a"), 2.2)


## The trunk's girth at height `y` (its boughs and roots within).
static func _girth(y: float) -> float:
	var line := [Vector2(0.7, 5.4), Vector2(1.7, 3.95), Vector2(3.0, 3.3), Vector2(4.6, 2.75), Vector2(6.4, 2.35), Vector2(8.2, 2.35), Vector2(9.9, 3.05), Vector2(11.5, 4.2)]
	for i in line.size() - 1:
		if y <= line[i + 1].x:
			return lerpf(line[i].y, line[i + 1].y, clampf((y - line[i].x) / (line[i + 1].x - line[i].x), 0.0, 1.0))
	return 4.2


## Ribbon and lights round the trunk, a bow with golden bells over its heart, and the
## presents heaped round the terrace.
static func _trunk(k: TownKit) -> void:
	# Two broad ribbons start under the bow and wind up it, one either way round, crossing in
	# front and behind; the heart in its hollow stays free below them.
	for lane in 2:
		var steps := 44
		var was := k.kind
		k.kind = TownKit.PAINT
		var base := k.v.size()
		for i in steps + 1:
			var u := float(i) / steps
			var a := PI * 0.5 + u * TAU * 1.25 * (1.0 if lane == 0 else -1.0)
			var y := lerpf(7.0, 10.6, u)
			var r := _girth(y) + (0.15 if lane == 0 else 0.10)
			var out := Vector3(cos(a), 0, sin(a))
			var col := RED if lane == 0 else Art.CREAM
			for e: float in [-0.24, 0.24]:
				k._p(out * r + Vector3(0, y + e, 0), out + Vector3(0, 0.25, 0), col if e > 0.0 else col.darkened(0.16))
		for i in steps:
			k._face(base + i * 2, base + i * 2 + 1, base + i * 2 + 3, base + i * 2 + 2)
		k.kind = was
	for i in 54:
		var u := i / 53.0
		var a := PI * 0.5 + 0.4 + u * TAU * 3.6
		var y := lerpf(1.5, 10.6, u)
		# Round the heart they leave its light alone.
		if y > 2.0 and y < 6.3 and absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.55:
			continue
		var r := _girth(y) + 0.2
		var col: Color = Art.WARM[i % 2] if i % 3 else Art.BULBS[(i / 3) % Art.BULBS.size()]
		Art.bulb(k, Vector3(cos(a) * r, y, sin(a) * r), 0.12, col)
		k.light(Vector3(cos(a) * r, y, sin(a) * r), col, 0.95)
	var front := Vector3(0, 7.0, 2.62)
	Art.bow(k, front, Basis.IDENTITY, 1.45, RED, 0.62)
	k.of(TownKit.GOLD, func() -> void:
		for x: float in [-1.0, 1.0]:
			k.lathe(front + Vector3(x * 0.42, -1.15, 0.28), [[0.42, 0.0], [0.3, 0.18], [0.25, 0.52], [0.0, 0.7]], Art.GOLD, 9, Color("fff0b0"), false, Basis(Vector3.BACK, x * 0.3)))
	# Fir and lights round the terrace's rim, between the steps.
	for q in 4:
		var middle := PI * 0.25 + q * PI * 0.5
		for j in 3:
			var a := middle + (j - 1.5) * 0.36
			var b := middle + (j - 0.5) * 0.36
			var m := (a + b) * 0.5
			var ra := Vector3(cos(a) * 7.3, Heart.TERRACE_TOP - 0.02, sin(a) * 7.3)
			var rb := Vector3(cos(b) * 7.3, Heart.TERRACE_TOP - 0.02, sin(b) * 7.3)
			Art.swag(k, rb, ra, 0.16, Basis(Vector3.UP, PI * 0.5 - m), 1, 0.11, 4, j + q)
	for q in 4:
		_heap(k, HEAPS[q], q)


## A heap of presents leaning on the terrace, low toward its sides.
static func _heap(k: TownKit, middle: float, seed_value: int) -> void:
	var rows := [[8.05, -0.27, 0.0, 0.92, 0.8], [8.0, -0.12, 0.0, 1.1, 1.0], [8.05, 0.05, 0.0, 0.95, 0.78], [8.0, 0.2, 0.0, 1.05, 1.12], [7.95, 0.34, 0.0, 0.7, 0.62],
		[7.95, -0.04, 1.0, 0.72, 0.6], [7.9, 0.19, 1.13, 0.6, 0.5]]
	for i in rows.size():
		var g: Array = rows[i]
		var a := middle + float(g[1]) * (1.0 if seed_value % 2 == 0 else -1.0)
		var w: float = g[3]
		Art.gift(k, Vector3(cos(a) * float(g[0]), g[2], sin(a) * float(g[0])), Vector3(w, g[4], w * 0.92), (i * 3 + seed_value * 2) % 8, PI * 0.5 - a + 0.22 * sin(i * 2.9 + seed_value), false)


# --- The plaza ----------------------------------------------------------------------------------

## Strings of bulbs from the crown to the ring of lamps and over the four ways; the
## snowmen by the steps.
static func _plaza(t: TownBuild) -> void:
	t.piece("PlazaStrings", Vector3.ZERO, 0.0, func(k: TownKit) -> void:
		for i in 8:
			var a := TAU * (i + 0.5) / 8.0
			var out := Vector3(cos(a), 0, sin(a))
			Art.string(k, out * 10.2 + Vector3(0, 10.9, 0), out * (Heart.LAMP_RING - 0.1) + Vector3(0, 6.75, 0), 0.75, 13, 0.14, Art.BULBS, i)
		for q in 4:
			var a := q * PI * 0.5
			var r := Heart.LAMP_RING
			var from := Vector3(cos(a - PI / 8.0) * r, 6.75, sin(a - PI / 8.0) * r)
			var to := Vector3(cos(a + PI / 8.0) * r, 6.75, sin(a + PI / 8.0) * r)
			Art.string(k, from, to, 0.75, 19, 0.15, Art.BULBS, q * 2), {"open": true, "shadow": false, "view": 80.0})
	t.piece("PlazaSnowmen", Vector3.ZERO, 0.0, func(k: TownKit) -> void:
		for i in 3:
			_snowman(k, i), {"view": 70.0})
	for s in SNOWMEN:
		t.solid_round(Vector3(s[0], 0, s[1]), 0.62 * float(s[3]), 1.8)


static func _snowman(k: TownKit, i: int) -> void:
	var s: Array = SNOWMEN[i]
	Art.snowman(k, Vector3(s[0], 0, s[1]), s[2], s[3], s[4], s[5])


## Runs `draw` on a pavilion of the plaza, its front (toward the tree) at +z.
static func _at(k: TownKit, spot: Vector3, draw: Callable) -> void:
	k.on(spot, atan2(-spot.x, -spot.z), draw)


## Fir, bows and lights on the four pavilions.
static func _pavilions(t: TownBuild) -> void:
	t.piece("PavilionGarlands", Vector3.ZERO, 0.0, func(k: TownKit) -> void:
		var flat := Basis.IDENTITY
		_at(k, TownPlan.ELDER_HOUSE, func() -> void:
			# Along the long house's eaves, and up the front wing's gable.
			Art.swag(k, Vector3(2.3, 3.5, 2.75), Vector3(0.3, 3.5, 2.75), 0.32, flat, 0, 0.13, 5)
			Art.swag(k, Vector3(-4.45, 5.0, 4.28), Vector3(-3.05, 6.95, 4.28), 0.12, flat, 1, 0.13, 5)
			Art.swag(k, Vector3(0.65, 5.0, 4.28), Vector3(-0.75, 6.95, 4.28), 0.12, flat, 1, 0.13, 5, 3)
			Art.bow(k, Vector3(-1.9, 8.1, 4.3), flat, 0.62)
			var out := Basis(Vector3.UP, 0.0)
			for i in 6:
				var a := -1.9 + i * 0.62
				var b := a + 0.62
				Art.swag(k, Vector3(3.5 + sin(a) * 1.86, 5.55, 1.7 + cos(a) * 1.86), Vector3(3.5 + sin(b) * 1.86, 5.55, 1.7 + cos(b) * 1.86), 0.24, out * Basis(Vector3.UP, a), 1, 0.1, 3, i))
		_at(k, TownPlan.VAULT, func() -> void: _ring(k, 5.22, 4.5, 10, 1.1, 1))
		_at(k, TownPlan.HEAL_SPRING, func() -> void: _ring(k, 4.78, 4.62, 9, 1.0, 1))
		_at(k, TownPlan.REWARD_HOUSE, func() -> void:
			for f in 4:
				var turn := Basis(Vector3.UP, f * PI * 0.5)
				for s: float in [-1.0, 1.0]:
					Art.swag(k, turn * Vector3(s * 4.05, 5.5, 4.14), turn * Vector3(s * (1.95 if f == 0 else 0.05), 5.5, 4.14), 0.42, turn, 1, 0.13, 6, f)
			Art.wreath(k, Vector3(0, 1.72, 3.78), flat, 0.44)), {"shadow": false, "view": 80.0})


## Garlands round a dome, `n` of them, but over the name at its front.
static func _ring(k: TownKit, r: float, y: float, n: int, bow: float, shift: int) -> void:
	for i in n:
		var a := TAU * (i + 0.5) / n
		var b := TAU * (i + 1.5) / n
		var m := (a + b) * 0.5
		if absf(wrapf(m, -PI, PI)) < 0.2:
			continue
		Art.swag(k, Vector3(sin(a) * r, y, cos(a) * r), Vector3(sin(b) * r, y, cos(b) * r), 0.42 * bow, Basis(Vector3.UP, m), 1, 0.13, 4, i + shift)


# --- The avenue -----------------------------------------------------------------------------------

## The way in from the south: the arch, the sleigh, the second family of snowmen, the homes.
static func _south(t: TownBuild) -> void:
	t.piece("MistletoeArch", ARCH, 0.0, func(k: TownKit) -> void: Art.arch(k, ARCH_HALF, ARCH_SPRING), {"open": true, "view": TownBuild.FAR})
	for s: float in [-1.0, 1.0]:
		t.solid_round(ARCH + Vector3(s * ARCH_HALF, 0, 0), 0.6)
		t.solid_round(ARCH + Vector3(s * (ARCH_HALF + 0.92), 0, -0.1), 0.55, 0.8)
	t.piece("Sleigh", SLEIGH, SLEIGH_YAW, Art.sleigh, {"view": 80.0})
	t.solid(SLEIGH, Vector3(2.0, 1.6, 7.8), SLEIGH_YAW)
	t.piece("LawnSnowmen", Vector3(SNOWMEN[3][0], 0, SNOWMEN[3][1]), 0.0, func(k: TownKit) -> void:
		k.on(-Vector3(SNOWMEN[3][0], 0, SNOWMEN[3][1]), 0.0, func() -> void:
			for i in range(3, SNOWMEN.size()):
				_snowman(k, i)), {"view": 60.0})
	for half in 2:
		var middle := Vector3(0, 0, 84.0 if half == 0 else 60.0)
		t.piece("AvenueGarlands%d" % half, middle, 0.0, func(k: TownKit) -> void:
			for i in Homes.HOUSES.size():
				if (i / 2 < 2) == (half == 0):
					_home(k, i, middle), {"shadow": false, "view": 62.0})


## Fir over a home's ground floor, a wreath on its door.
static func _home(k: TownKit, i: int, middle: Vector3) -> void:
	var side := -1.0 if i % 2 == 0 else 1.0
	var spec: Dictionary = Homes.HOUSES[i]
	var pos := Vector3(side * Avenue.HOME_X, 0, Avenue.HOME_ROWS[i / 2] + (0.0 if side < 0.0 else -0.8)) - middle
	k.on(pos, -side * PI * 0.5, func() -> void:
		var flat := Basis.IDENTITY
		if spec.get("round", false):
			var squat: bool = spec.get("squat", false)
			var r := 4.35 if squat else 3.95
			var y := 2.95 if squat else 3.2
			for j in 4:
				var a := -1.12 + j * 0.56
				Art.swag(k, Vector3(sin(a) * r, y, cos(a) * r), Vector3(sin(a + 0.56) * r, y, cos(a + 0.56) * r), 0.34, Basis(Vector3.UP, a + 0.28), 1, 0.13, 4, j)
			Art.wreath(k, Vector3(0, 1.75, (3.7 if squat else 3.2) + 0.22), flat, 0.38)
			return
		k.on(Vector3(float(spec.get("shift", 0.0)), 0, 0), 0.0, func() -> void:
			var w: float = spec.w
			var front := float(spec.d) * 0.5
			var y := float(spec.low) + 0.22
			var z := front + float(spec.out) + (0.22 if float(spec.high) > 0.0 else 0.6)
			var n := 3 if w > 6.0 else 2
			for j in n:
				var x := w * (float(j) / n - 0.5)
				Art.swag(k, Vector3(x, y, z), Vector3(x + w / n, y, z), 0.34, flat, 2 if j == n - 1 else 1, 0.13, 4, i + j)
			Art.wreath(k, Vector3(spec.door[0], 1.75, front + 0.22), flat, 0.36)))


## The second sleigh, on its way round the Tree of Light over the lamps: the parked one's
## mesh on a turning arm, so nothing is worked out a frame. Its lights and the trail of gold
## behind it are left in `lights` ([place on the arm, colour, size]).
static func fly(parent: Node3D, mesh: Mesh, lights: Array) -> Node3D:
	var arm := Node3D.new()
	arm.name = "SleighFlight"
	parent.add_child(arm)
	var body := MeshInstance3D.new()
	body.name = "FlyingSleigh"
	body.mesh = mesh
	body.transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.10), Vector3(FLIGHT_R, FLIGHT_UP, 0))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.visibility_range_end = 110.0 * GameSettings.view_scale()
	arm.add_child(body)
	for i in 40:
		var a := (4.2 + i * 0.32) / FLIGHT_R
		var off := Vector3(0.7 * sin(i * 2.4), 0.45 * sin(i * 1.7) - 0.02 * i + 0.5, 0)
		lights.append([Vector3(cos(a) * FLIGHT_R, FLIGHT_UP, sin(a) * FLIGHT_R) + off, Color("ffd76a") if i % 4 else Color("fff6d8"), lerpf(1.25, 0.35, i / 39.0)])
	lights.append([Vector3(FLIGHT_R, FLIGHT_UP + 1.35, 1.6), Color("ffc85a"), 4.6])
	lights.append([Vector3(FLIGHT_R, FLIGHT_UP + 1.7, -3.5), Color("ff4a4a"), 1.7])
	if arm.is_inside_tree():
		arm.create_tween().set_loops().tween_property(arm, "rotation:y", TAU, FLIGHT_ROUND).from(0.0)
		var bob := body.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		bob.tween_property(body, "position:y", FLIGHT_UP + 0.45, 2.3)
		bob.tween_property(body, "position:y", FLIGHT_UP, 2.3)
	return arm


# --- The other streets ------------------------------------------------------------------------------

static func _streets(t: TownBuild) -> void:
	# The market: strings of bulbs from house to house, wreaths at the doors.
	t.piece("MarketStrings", Vector3(70, 0, 0), 0.0, func(k: TownKit) -> void:
		var rows := [48.6, 59.2, 69.2, 79.2, 89.4]
		for i in rows.size():
			var x: float = rows[i] - 70.0
			Art.string(k, Vector3(x - 1.2, 6.9, -11.0), Vector3(x + 1.2, 6.9, 11.0), 0.8, 24, 0.13, Art.BULBS, i * 2), {"open": true, "shadow": false, "view": 85.0})
	t.piece("MarketWreaths", Vector3(74, 0, 0), 0.0, func(k: TownKit) -> void:
		for d: Array in [[TownPlan.SHOP, 0.0, 0.5, 3.75], [TownPlan.FORGE, -1.5, 0.35, 3.75], [TownPlan.ALCHEMY, -0.9, 0.1, 3.8],
				[TownPlan.REGISTRY, 0.0, 0.4, 3.75], [TownPlan.INN, 0.0, 0.45, 3.75], [TownPlan.SWEETS, 0.0, 0.35, 4.05]]:
			var at: Vector3 = d[0]
			k.on(at - Vector3(74, 0, 0), 0.0 if at.z < 0.0 else PI, func() -> void: Art.wreath(k, Vector3(d[1], float(d[2]) + 1.5, float(d[3]) + 0.24), Basis.IDENTITY, 0.44)), {"shadow": false, "view": 45.0})
	# The academy's gate: fir along its great arch, bows on its piers.
	t.piece("AcademyGarlands", Vector3(-61.5, 0, 0), PI * 0.5, func(k: TownKit) -> void:
		var line := []
		for i in 13:
			var a := PI * (0.06 + 0.88 * i / 12.0)
			line.append(Vector3(cos(a) * 3.86, 2.24 + sin(a) * 3.95 * (1.0 + 0.12 * sin(a)), 0.52))
		for i in 6:
			var turn := Basis.IDENTITY
			Art.swag(k, line[i * 2], line[i * 2 + 2], -0.12, turn, 0, 0.15, 4, i)
		for s: float in [-1.0, 1.0]:
			Art.wreath(k, Vector3(s * 4.35, 4.35, 0.98), Basis.IDENTITY, 0.5, false), {"open": true, "shadow": false, "view": 70.0})


# --- What repeats -----------------------------------------------------------------------------------

## Where the canes stand, each bent toward what it lights.
static func _canes() -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for q in 4:
		for f: float in [-CANE_WIDE, CANE_WIDE]:
			var a := PI * 0.25 + q * PI * 0.5 + f
			out.append(TownBuild.put(cos(a) * CANE_RING, sin(a) * CANE_RING, 1.25, PI - a))
	for z in CANE_ROWS:
		for s: float in [-1.0, 1.0]:
			out.append(TownBuild.put(s * CANE_X, z, 1.1, PI if s > 0.0 else 0.0))
	return out


static func _many(t: TownBuild) -> void:
	var canes := _canes()
	_group(t, "CandyCanes", Art.cane, canes, 26.0, 60.0)
	for c in canes:
		t.solid_round(c.origin, 0.28, 2.6)
	var firs: Array[Transform3D] = []
	for i in FIRS.size():
		firs.append(TownBuild.put(FIRS[i].x, FIRS[i].y, FIRS[i].z, i * 1.7))
		t.solid_round(Vector3(FIRS[i].x, 0, FIRS[i].y), 0.62 * FIRS[i].z, 2.6)
	_group(t, "LittleFirs", Art.fir, firs, 24.0, 62.0)
	var flakes: Array[Transform3D] = []
	for z in FLAKE_ROWS:
		for s: float in [-1.0, 1.0]:
			flakes.append(TownBuild.put(s * FLAKE_X, z, 0.62, s * -0.35))
			t.solid_round(Vector3(s * FLAKE_X, 0, z), 0.5, 1.8)
	_group(t, "IceFlakes", Art.ice_flake, flakes, 40.0, 60.0)
	var palaces: Array[Transform3D] = []
	for p in PALACES:
		palaces.append(TownBuild.put(p.x, p.z, 1.0, 0.45 * -signf(p.x)))
		t.solid_round(p, 1.7, 3.0)
	_group(t, "IcePalaces", Art.ice_palace, palaces, 40.0, 60.0)


## One mesh drawn at `places`, a MultiMesh for every neighbourhood `reach` metres round the
## first place in it, drawn from `view` metres off its rim.
static func _group(t: TownBuild, node_name: String, draw: Callable, places: Array[Transform3D], reach: float, view: float) -> void:
	var kit := TownKit.new()
	draw.call(kit)
	var mesh := kit.mesh()
	var groups: Array = []
	for p in places:
		var home: Array = []
		for g: Array in groups:
			if (g[0] as Transform3D).origin.distance_to(p.origin) <= reach:
				home = g
				break
		if home.is_empty():
			groups.append(home)
		home.append(p)
		for l in kit.lights:
			t._halos.append([p * (l[0] as Vector3), l[1], float(l[2]) * p.basis.get_scale().x])
	for n in groups.size():
		var list: Array = groups[n]
		var middle := Vector3.ZERO
		for p: Transform3D in list:
			middle += p.origin / list.size()
		var far := 0.0
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			var p: Transform3D = list[i]
			far = maxf(far, p.origin.distance_to(middle))
			mm.set_instance_transform(i, Transform3D(p.basis, p.origin - middle))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "%s%d" % [node_name, n]
		mmi.multimesh = mm
		mmi.position = middle
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = (view + far) * GameSettings.view_scale()
		t.root.add_child(mmi)
