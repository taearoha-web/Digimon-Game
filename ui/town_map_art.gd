class_name TownMapArt
extends RefCounted
## Mistwood drawn from above like a page of a picture book, from TownPlan: the meadow and the
## wood round it, the coloured quarters, the streets, the lake, the great tree and a little
## picture of every landmark. Everything goes into one mesh with colours in its corners (one
## draw call however rich the picture is), with soft edges of its own, in metres of the town
## (x east, y south); the map scales it to its size. The pins' badges and signs (emblem) are
## drawn with the same pen, in pixels.

## The width of the soft edge round every shape (units of the drawing).
var soft := 0.35
var _v := PackedVector2Array()
var _c := PackedColorArray()
var _i := PackedInt32Array()

const INK := Color("5b4636")
const GRASS := Color("a5d684")
const GRASS_DEEP := Color("7dbb6b")
const PAVING := Color("f8e9c8")
const PAVING_EDGE := Color("c9a877")
const LEAF := Color("4f9d57")
const LEAF_LIGHT := Color("86cf72")
const WATER := Color("6fd0e8")
const WATER_LIGHT := Color("c9f3fb")
const WALL := Color("fff6e4")
const GOLD := Color("ffcf4f")


func mesh() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _v
	arrays[Mesh.ARRAY_COLOR] = _c
	arrays[Mesh.ARRAY_INDEX] = _i
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


# --- The pen --------------------------------------------------------------------------------

## A filled shape, its edge fading out over `soft`.
func fill(points: PackedVector2Array, color: Color) -> void:
	if points.size() < 3:
		return
	var at := _v.size()
	var n := points.size()
	var turn := 1.0 if Geometry2D.is_polygon_clockwise(points) else -1.0
	var clear := Color(color, 0.0)
	for k in n:
		var a := points[posmod(k - 1, n)]
		var b := points[k]
		var c := points[(k + 1) % n]
		var out := ((b - a).normalized() + (c - b).normalized()).orthogonal() * turn
		out = out.normalized() * soft
		_v.append(b)
		_c.append(color)
		_v.append(b + out)
		_c.append(clear)
	for t in Geometry2D.triangulate_polygon(points):
		_i.append(at + t * 2)
	for k in n:
		var a := at + k * 2
		var b := at + ((k + 1) % n) * 2
		_i.append_array(PackedInt32Array([a, a + 1, b, b, a + 1, b + 1]))


func disc(c: Vector2, r: float, color: Color, squash := 1.0) -> void:
	var points := PackedVector2Array()
	var sides := clampi(int(r / maxf(soft, 0.2) * 1.5), 10, 72)
	for k in sides:
		points.append(c + Vector2.from_angle(TAU * k / sides) * Vector2(r, r * squash))
	fill(points, color)


## A line `width` wide through `points`, round at its joints and ends.
func line(points: PackedVector2Array, width: float, color: Color) -> void:
	for k in points.size() - 1:
		var a := points[k]
		var b := points[k + 1]
		var side := (b - a).normalized().orthogonal() * width * 0.5
		fill(PackedVector2Array([a + side, b + side, b - side, a - side]), color)
	if width > soft * 3.0:
		for p in points:
			disc(p, width * 0.5, color)


func box(c: Vector2, size: Vector2, color: Color) -> void:
	var h := size * 0.5
	fill(PackedVector2Array([c - h, c + Vector2(h.x, -h.y), c + h, c + Vector2(-h.x, h.y)]), color)


## A rectangle with round corners.
func plate(r: Rect2, corner: float, color: Color) -> void:
	var points := PackedVector2Array()
	for k in 4:
		var c: Vector2 = [Vector2(r.end.x - corner, r.end.y - corner), Vector2(r.position.x + corner, r.end.y - corner), Vector2(r.position.x + corner, r.position.y + corner), Vector2(r.end.x - corner, r.position.y + corner)][k]
		for j in 7:
			points.append(c + Vector2.from_angle(PI * 0.5 * (k + j / 6.0)) * corner)
	fill(points, color)


func star(c: Vector2, r: float, color: Color, tips := 5, inner := 0.45) -> void:
	var points := PackedVector2Array()
	for k in tips * 2:
		points.append(c + Vector2.from_angle(-PI * 0.5 + PI * k / tips) * (r if k % 2 == 0 else r * inner))
	fill(points, color)


# --- The little pictures (they stand up: their foot is at `p`) ----------------------------------

func tree(p: Vector2, s: float, leaf := LEAF, light := LEAF_LIGHT) -> void:
	disc(p + Vector2(0, s * 0.1), s * 0.9, Color(0.1, 0.25, 0.15, 0.22), 0.45)
	box(p + Vector2(0, -s * 0.25), Vector2(s * 0.3, s * 0.7), Color("8a6240"))
	disc(p + Vector2(0, -s * 1.1), s * 0.85, leaf)
	disc(p + Vector2(-s * 0.22, -s * 1.32), s * 0.45, light)


func house(p: Vector2, w: float, roof: Color) -> void:
	disc(p, w * 0.62, Color(0.1, 0.2, 0.15, 0.2), 0.4)
	box(p + Vector2(0, -w * 0.26), Vector2(w * 0.8, w * 0.56), WALL)
	fill(PackedVector2Array([p + Vector2(-w * 0.58, -w * 0.48), p + Vector2(0, -w * 1.08), p + Vector2(w * 0.58, -w * 0.48)]), roof)
	fill(PackedVector2Array([p + Vector2(-w * 0.58, -w * 0.48), p + Vector2(0, -w * 1.08), p + Vector2(-w * 0.12, -w * 0.48)]), roof.lightened(0.22))
	box(p + Vector2(0, -w * 0.17), Vector2(w * 0.2, w * 0.36), Color("9a6b42"))
	disc(p + Vector2(0, -w * 1.08), w * 0.07, GOLD)


func tower(p: Vector2, w: float, h: float, roof: Color, wall := WALL) -> void:
	box(p + Vector2(0, -h * 0.5), Vector2(w, h), wall)
	box(p + Vector2(w * 0.3, -h * 0.5), Vector2(w * 0.4, h), wall.darkened(0.08))
	fill(PackedVector2Array([p + Vector2(-w * 0.75, -h), p + Vector2(0, -h - w * 1.7), p + Vector2(w * 0.75, -h)]), roof)
	fill(PackedVector2Array([p + Vector2(-w * 0.75, -h), p + Vector2(0, -h - w * 1.7), p + Vector2(-w * 0.15, -h)]), roof.lightened(0.22))
	box(p + Vector2(0, -h * 0.72), Vector2(w * 0.24, w * 0.36), Color("ffd98a"))
	disc(p + Vector2(0, -h - w * 1.7), w * 0.13, GOLD)


func mushroom(p: Vector2, s: float, cap: Color) -> void:
	disc(p, s * 0.7, Color(0.1, 0.2, 0.15, 0.2), 0.4)
	box(p + Vector2(0, -s * 0.35), Vector2(s * 0.62, s * 0.7), WALL)
	box(p + Vector2(0, -s * 0.2), Vector2(s * 0.22, s * 0.4), Color("9a6b42"))
	var dome := PackedVector2Array()
	for k in 13:
		dome.append(p + Vector2(0, -s * 0.62) + Vector2.from_angle(PI + PI * k / 12.0) * Vector2(s * 0.95, s * 0.85))
	fill(dome, cap)
	for d: Vector2 in [Vector2(-0.42, -0.95), Vector2(0.1, -1.18), Vector2(0.48, -0.88)]:
		disc(p + d * s, s * 0.12, Color("fff6e4"))


func gate(p: Vector2, s: float, glow: Color) -> void:
	disc(p, s * 0.8, Color(0.1, 0.2, 0.3, 0.25), 0.4)
	var arch := PackedVector2Array([p + Vector2(-s * 0.7, 0)])
	var hole := PackedVector2Array([p + Vector2(-s * 0.44, 0)])
	for k in 11:
		var way := Vector2.from_angle(PI + PI * k / 10.0)
		arch.append(p + Vector2(0, -s * 1.0) + way * s * 0.7)
		hole.append(p + Vector2(0, -s * 1.0) + way * s * 0.44)
	arch.append(p + Vector2(s * 0.7, 0))
	hole.append(p + Vector2(s * 0.44, 0))
	fill(arch, Color("f3ead8"))
	fill(hole, glow)
	disc(p + Vector2(0, -s * 0.85), s * 0.24, glow.lightened(0.55))


func crystal(p: Vector2, s: float, color: Color) -> void:
	fill(PackedVector2Array([p + Vector2(-s * 0.32, -s * 0.3), p + Vector2(0, 0), p + Vector2(s * 0.32, -s * 0.3), p + Vector2(0, -s * 1.3)]), color)
	fill(PackedVector2Array([p + Vector2(-s * 0.32, -s * 0.3), p + Vector2(0, 0), p + Vector2(0, -s * 1.3)]), color.lightened(0.4))


func flag(p: Vector2, s: float, color: Color) -> void:
	box(p + Vector2(0, -s * 0.5), Vector2(s * 0.09, s), INK)
	fill(PackedVector2Array([p + Vector2(0, -s), p + Vector2(s * 0.62, -s * 0.8), p + Vector2(0, -s * 0.58)]), color)


# --- The town ---------------------------------------------------------------------------------

static func town() -> ArrayMesh:
	var a := TownMapArt.new()
	a._land()
	a._quarters()
	a._streets()
	a._landmarks()
	return a.mesh()


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _land() -> void:
	var r := TownPlan.RADIUS
	disc(Vector2.ZERO, r + 8.0, Color("3f7d57"))
	disc(Vector2.ZERO, r + 3.0, GRASS_DEEP)
	disc(Vector2.ZERO, r - 3.0, GRASS)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	# Lighter strokes in the grass.
	for k in 90:
		var p := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * (r - 12.0)
		disc(p, rng.randf_range(2.5, 6.0), Color(1.0, 1.0, 0.75, 0.13), 0.5)


func _quarters() -> void:
	for d in TownPlan.DISTRICTS:
		var tint: Color = (d.color as Color).lerp(GRASS, 0.42)
		if d.has("radius"):
			var c: Vector2 = d.center
			var r: float = d.radius
			# (Nothing hangs over the town's edge.)
			disc(c, r, (d.color as Color).lerp(GRASS, 0.15))
			disc(c, r - 1.2, tint)
			disc(c, r * 0.72, tint.lightened(0.16))
		else:
			var rect: Rect2 = d.rect
			plate(rect, 9.0, (d.color as Color).lerp(GRASS, 0.15))
			plate(rect.grow(-1.2), 8.0, tint)
			plate(rect.grow(-7.0), 6.0, tint.lightened(0.14))


func _streets() -> void:
	var wide := TownPlan.STREET_HALF * 2.0
	for pass_no in 2:
		var color := PAVING_EDGE if pass_no == 0 else PAVING
		var more := 1.6 if pass_no == 0 else 0.0
		for path in TownPlan.paths():
			line(path, wide + more, color)
		line(PackedVector2Array([Vector2(44, 0), Vector2(110, 0)]), 12.0 + more, color)
		for s in TownPlan.squares():
			disc(Vector2(s.x, s.y), s.z + more * 0.5, color)
	# The plaza's rings.
	for r: float in [22.0, 14.0]:
		disc(Vector2.ZERO, r, Color("f2d9a6"))
		disc(Vector2.ZERO, r - 0.9, PAVING)


func _landmarks() -> void:
	var P := TownPlan
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	# The wood along the rim and lone trees on the grass between the quarters.
	for k in 96:
		var p := Vector2.from_angle(TAU * k / 96.0 + rng.randf_range(-0.02, 0.02)) * (P.RADIUS + rng.randf_range(-1.0, 5.0))
		if absf(p.x) < 9.0 and p.y > 0.0:
			continue
		tree(p, rng.randf_range(4.0, 5.6), Color("3f8a55").lerp(LEAF, rng.randf()), Color("6dbb68"))
	var spots: Array[Vector2] = []
	for k in 900:
		var p := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * 130.0
		if spots.size() >= 60:
			break
		if P.off_street(p) < 4.0 or not P.district_at(Vector3(p.x, 0, p.y)).is_empty():
			continue
		if spots.any(func(q: Vector2) -> bool: return q.distance_to(p) < 9.0):
			continue
		spots.append(p)
	spots.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	for p in spots:
		tree(p, rng.randf_range(3.2, 4.4))
	_rim(rng)
	# N: the star temple: a starry dome under its golden ring, the stair of crystal rising
	# from beside it, the star pools along the way.
	var t := _flat(P.TEMPLE)
	for x: float in [-6.9, 6.9]:
		plate(Rect2(x - 2.6, -69.0, 5.2, 20.0), 1.0, WALL)
		plate(Rect2(x - 1.9, -68.3, 3.8, 18.6), 0.7, Color("3550c8"))
		for k in 4:
			star(Vector2(x + (0.7 if k % 2 else -0.6), -65.5 + k * 4.4), 0.9, Color("fff3a8"))
	for k in 8:
		box(t + Vector2(17.5 - k * 1.7, 1.0 - k * 2.3), Vector2(4.6, 1.5), Color("a8ecff").lerp(Color("e2c8ff"), k / 7.0))
	box(t + Vector2(0, 5), Vector2(30, 7), WALL.darkened(0.05))
	box(t + Vector2(0, 0.8), Vector2(31, 3), Color("4a5fd8"))
	for x: float in [-9.0, 9.0]:
		tower(t + Vector2(x, 8), 3.4, 13.0, Color("3a48c0"))
	box(t + Vector2(0, 2.5), Vector2(14, 12), WALL)
	for x: float in [-5.0, -1.8, 1.8, 5.0]:
		box(t + Vector2(x, 4.5), Vector2(1.1, 8), WALL.darkened(0.1))
	var dome := PackedVector2Array()
	for k in 15:
		dome.append(t + Vector2(0, -3.0) + Vector2.from_angle(PI + PI * k / 14.0) * Vector2(7.2, 8.0))
	fill(dome, Color("3a48c0"))
	for spot: Vector2 in [Vector2(-3.6, -5.2), Vector2(0.2, -7.6), Vector2(3.4, -5.0)]:
		star(t + spot, 1.3, GOLD)
	for ring_part: Array in [[4.6, GOLD], [3.5, Color("4b7f63")]]:
		disc(t + Vector2(0, -15.6), ring_part[0], ring_part[1])
	star(t + Vector2(0, -15.6), 3.0, Color("fff3a8"), 8)
	# W: the academy.
	var a := _flat(P.ACADEMY)
	for x: float in [-8.0, 8.0]:
		tower(a + Vector2(x, 9), 5.0, 17.0, Color("4a74e8"))
	tower(a + Vector2(0, 11), 8.0, 20.0, Color("3a5fd0"))
	# E: the market's houses and its lanterns.
	for h in [[P.SHOP, Color("ff8a5c")], [P.FORGE, Color("d8503c")], [P.ALCHEMY, Color("58b86a")], [P.REGISTRY, Color("4a9fe0")], [P.INN, Color("e08a3c")], [P.SWEETS, Color("ff8ab8")]]:
		house(_flat(h[0]) + Vector2(0, 3), 11.0, h[1])
	var colors := [Color("ff6a6a"), Color("ffb04a"), Color("ffe066"), Color("7fe07a"), Color("6fc8ff"), Color("b58cff")]
	for k in 14:
		for z: float in [-7.2, 7.2]:
			disc(Vector2(45.0 + k * 4.0, z), 1.25, colors[k % colors.size()])
	# NE: the four gates.
	for role: String in P.PORTAL_GATES:
		gate(_flat(P.PORTAL_GATES[role]), 6.4, {"tower": Color("8d7bff"), "raid": Color("ff5a6e"), "dungeon": Color("ffa03c"), "maze": Color("3fd9c8")}[role])
	# SE: the ring and the castle.
	var ring := _flat(P.RING)
	disc(ring, P.RING_R + 1.0, Color("c95560"))
	disc(ring, P.RING_R - 0.6, Color("ffe2c4"))
	disc(ring, 4.0, Color("f0a58c"))
	disc(ring, 2.8, Color("ffe2c4"))
	var g := _flat(P.GUILD_HALL)
	box(g + Vector2(0, -4), Vector2(20, 11), WALL.darkened(0.06))
	for x: float in [-10.0, 10.0]:
		tower(g + Vector2(x, 3), 5.4, 15.0, Color("d8404e"), WALL.darkened(0.03))
	tower(g + Vector2(0, 1), 8.0, 19.0, Color("c0303f"))
	var flown := 0
	for guild in WorldPlayers.GUILDS:
		flag(g + Vector2(-7.5 + flown * 5.0, -8.5), 7.0, WorldPlayers.GUILD_COLORS[guild])
		flown += 1
	# SW: the lake and its mushroom houses.
	var lake := _flat(P.LAKE)
	disc(lake, P.LAKE_R + 1.4, Color("f3e2b0"))
	disc(lake, P.LAKE_R, WATER)
	disc(lake + Vector2(-2, -2), P.LAKE_R * 0.62, WATER.lightened(0.2))
	for w: Vector2 in [Vector2(-5, 3), Vector2(4, -4), Vector2(3, 6)]:
		disc(lake + w, 2.2, WATER_LIGHT, 0.3)
	var caps := [Color("ff6f61"), Color("ffb347"), Color("b48cff"), Color("6cc7ff"), Color("ff8ab8"), Color("8ad26a")]
	for n in 6:
		var at := lake + Vector2.from_angle(TAU * (n + 0.75) / 6.0) * Vector2(20.5, 19.0)
		mushroom(at + Vector2(0, 3), 5.6, caps[n])
	mushroom(lake + Vector2(-9.5, 5.0), 8.5, Color("e8423c"))
	# NW: the glowing wood, its spring, the pet pen.
	var wood := Vector2(-64, -58)
	for p: Vector2 in [Vector2(-18, -14), Vector2(-8, -21), Vector2(8, -19), Vector2(17, -11), Vector2(-22, -2), Vector2(-13, 2), Vector2(14, 3)]:
		tree(wood + p, 5.4, Color("2f9d84"), Color("8ff0c0"))
	# (The moon stands in the spring's water.)
	var spring := _flat(P.SPRING)
	disc(spring, 6.0, Color("d9d0ee"), 0.8)
	disc(spring, 4.9, Color("6c9cfa"), 0.8)
	disc(spring + Vector2(0, -3.4), 4.3, Color("fff8d8"))
	disc(spring + Vector2(1.6, -4.3), 3.3, Color("4f9d8a"))
	var pen := _flat(P.PET_PEN)
	plate(Rect2(pen - PetPen.HALF, PetPen.HALF * 2.0), 1.5, Color("8a6a40"))
	plate(Rect2(pen - PetPen.HALF, PetPen.HALF * 2.0).grow(-1.0), 1.0, Color("b5e08a"))
	# The plaza: the four pavilions and the Tree of Light over its stream.
	for h in [[P.ELDER_HOUSE, Color("e8763c")], [P.HEAL_SPRING, Color("7fd8f0")], [P.VAULT, Color("5a48c0")], [P.REWARD_HOUSE, Color("e8405c")]]:
		house(_flat(h[0]) + Vector2(0, 3), 9.0, h[1])
	disc(Vector2.ZERO, 11.0, WALL)
	disc(Vector2.ZERO, 10.0, Color("8fce7c"))
	disc(Vector2(0, 1.5), 7.6, WATER)
	fill(PackedVector2Array([Vector2(-4.6, 5.5), Vector2(-1.9, -4), Vector2(1.9, -4), Vector2(4.6, 5.5), Vector2(0, 3.6)]), Color("9a6b42"))
	disc(Vector2(0, -0.4), 1.2, Color("ff9ad0"))
	# Its crown: jade below, gold over it, blossom at the top, and wisteria hanging from it.
	for k in 11:
		var x := -11.0 + k * 2.2
		line(PackedVector2Array([Vector2(x, -7.0), Vector2(x, -1.2 - 2.4 * absf(sin(k * 1.7)))]), 1.3, Color("b06ae8") if k % 2 else Color("ff9ad8"))
	for leaf in [[Vector2(-8, -9), 6.6], [Vector2(8, -9), 6.6], [Vector2(0, -8), 7.2], [Vector2(-5, -15), 6.8], [Vector2(5, -15), 6.8], [Vector2(0, -20), 6.0]]:
		disc(leaf[0], leaf[1], Color("4fae5e"))
	for leaf in [[Vector2(-8, -11), 5.0, Color("8bdc74")], [Vector2(8, -11), 5.0, Color("8bdc74")], [Vector2(-1, -10), 5.4, Color("8bdc74")], [Vector2(-5, -17), 5.0, Color("d8e060")], [Vector2(4, -17), 5.0, Color("d8e060")], [Vector2(0, -22), 4.6, Color("ffb09a")]]:
		disc(leaf[0], leaf[1], leaf[2])
	for spark: Vector2 in [Vector2(-10, -9), Vector2(-4, -13), Vector2(3, -9), Vector2(9, -13), Vector2(6, -18), Vector2(-7, -18)]:
		disc(spark, 1.3, Color("fff3a8"))
	# S: the great gate.
	var gate_at := _flat(P.GATE)
	for x: float in [-6.5, 6.5]:
		tower(gate_at + Vector2(x, 4), 4.4, 12.0, Color("ff8ab8"))
	box(gate_at + Vector2(0, -8), Vector2(10, 3.4), WALL.darkened(0.05))


## The rim: the harbour's airship, the lavender, the orchard, the rainbow of flowers, and the
## flowers along the avenue.
func _rim(rng: RandomNumberGenerator) -> void:
	var P := TownPlan
	var h := _flat(P.HARBOUR)
	line(PackedVector2Array([h + Vector2(-9, 7), h + Vector2(9, 7)]), 3.4, Color("b98a5a"))
	disc(h + Vector2(0, -7), 9.5, Color("5fa8f0"), 0.5)
	disc(h + Vector2(-2, -8.6), 6.6, Color("a9d8ff"), 0.38)
	line(PackedVector2Array([h + Vector2(-5, -3), h + Vector2(-4, 1)]), 0.5, INK)
	line(PackedVector2Array([h + Vector2(5, -3), h + Vector2(4, 1)]), 0.5, INK)
	fill(PackedVector2Array([h + Vector2(-6, 0.5), h + Vector2(6, 0.5), h + Vector2(4, 4), h + Vector2(-4, 4)]), Color("a8703c"))
	var l := _flat(P.LAVENDER)
	for row in 6:
		var z := -10.0 + row * 4.0
		var half := sqrt(maxf(0.0, 13.5 * 13.5 - z * z))
		line(PackedVector2Array([l + Vector2(-half, z), l + Vector2(half, z)]), 2.2, Color("8f6fe0"))
		line(PackedVector2Array([l + Vector2(-half, z - 0.6), l + Vector2(half, z - 0.6)]), 1.1, Color("c3a8ff"))
	var o := _flat(P.ORCHARD)
	for p: Vector2 in [Vector2(-8, -5), Vector2(1, -8), Vector2(9, -4), Vector2(-5, 4), Vector2(5, 5), Vector2(-1, 12)]:
		tree(o + p, 4.6, Color("5aa84e"), Color("9fda66"))
		for dot: Vector2 in [Vector2(-2, -5), Vector2(1.5, -6), Vector2(0, -3.6)]:
			disc(o + p + dot, 0.95, GOLD)
	var f := _flat(P.FLOWERS)
	var bands := [Color("ff6a7a"), Color("ff9f4a"), Color("ffe066"), Color("7fdc7a"), Color("6fc0ff"), Color("b58cff")]
	for k in bands.size():
		var arc := PackedVector2Array()
		for j in 17:
			arc.append(f + Vector2(0, 8) + Vector2.from_angle(PI + PI * j / 16.0) * (15.0 - k * 2.1))
		line(arc, 2.0, bands[k])
	for k in 22:
		for x: float in [-6.0, 6.0]:
			var p := Vector2(x + rng.randf_range(-0.8, 0.8), 46.0 + k * 3.4)
			if P.off_street(p) > 1.0:
				disc(p, 1.15, bands[k % bands.size()])


# --- The pins ----------------------------------------------------------------------------------

## A round badge with the sign of place `id`, at `c`, `r` pixels wide each way.
func badge(c: Vector2, r: float, color: Color, id: String, chosen := false) -> void:
	disc(c + Vector2(0, r * 0.16), r * 1.08, Color(0.05, 0.08, 0.16, 0.35))
	disc(c, r * (1.16 if chosen else 1.0), Color("ffffff") if not chosen else GOLD)
	disc(c, r * 0.86, color)
	disc(c + Vector2(0, -r * 0.2), r * 0.6, color.lightened(0.14))
	emblem(c, r * 0.56, id)


## The white sign of a place, `s` from its middle to its edge.
func emblem(c: Vector2, s: float, id: String, ink := Color("ffffff")) -> void:
	var dark := Color(0.12, 0.14, 0.25, 0.85)
	match id:
		"elder":
			fill(PackedVector2Array([c + Vector2(-0.28, -1) * s, c + Vector2(0.28, -1) * s, c + Vector2(0.14, 0.3) * s, c + Vector2(-0.14, 0.3) * s]), ink)
			disc(c + Vector2(0, 0.76) * s, s * 0.24, ink)
		"healer":
			box(c, Vector2(s * 1.8, s * 0.6), ink)
			box(c, Vector2(s * 0.6, s * 1.8), ink)
		"storage":
			plate(Rect2(c + Vector2(-0.95, -0.7) * s, Vector2(1.9, 1.5) * s), s * 0.25, ink)
			box(c + Vector2(0, -0.1) * s, Vector2(s * 1.9, s * 0.16), dark)
			box(c + Vector2(0, 0.05) * s, Vector2(s * 0.36, s * 0.5), dark)
		"reward":
			star(c, s * 1.1, ink)
		"guide":
			fill(PackedVector2Array([c + Vector2(-1, -0.6) * s, c + Vector2(-0.08, -0.35) * s, c + Vector2(-0.08, 0.8) * s, c + Vector2(-1, 0.55) * s]), ink)
			fill(PackedVector2Array([c + Vector2(1, -0.6) * s, c + Vector2(0.08, -0.35) * s, c + Vector2(0.08, 0.8) * s, c + Vector2(1, 0.55) * s]), ink)
		"daily":
			plate(Rect2(c + Vector2(-0.8, -0.9) * s, Vector2(1.6, 1.8) * s), s * 0.18, ink)
			for y: float in [-0.45, 0.0, 0.45]:
				box(c + Vector2(0, y) * s, Vector2(s * 1.05, s * 0.18), dark)
		"warp":
			fill(PackedVector2Array([c + Vector2(0, -1.1) * s, c + Vector2(0.62, -0.1) * s, c + Vector2(0, 1.1) * s, c + Vector2(-0.62, -0.1) * s]), ink)
			fill(PackedVector2Array([c + Vector2(0, -0.6) * s, c + Vector2(0.3, -0.08) * s, c + Vector2(0, 0.6) * s]), Color("6fd6ea"))
		"shop":
			fill(PackedVector2Array([c + Vector2(-0.8, -0.3) * s, c + Vector2(0.8, -0.3) * s, c + Vector2(0.95, 0.95) * s, c + Vector2(-0.95, 0.95) * s]), ink)
			line(PackedVector2Array([c + Vector2(-0.4, -0.2) * s, c + Vector2(-0.3, -0.85) * s, c + Vector2(0.3, -0.85) * s, c + Vector2(0.4, -0.2) * s]), s * 0.2, ink)
		"forge":
			line(PackedVector2Array([c + Vector2(-0.7, 0.9) * s, c + Vector2(0.25, -0.25) * s]), s * 0.3, ink)
			fill(PackedVector2Array([c + Vector2(-0.35, -0.6) * s, c + Vector2(0.15, -1.05) * s, c + Vector2(1.0, -0.1) * s, c + Vector2(0.5, 0.35) * s]), ink)
		"registry":
			for y: float in [-0.6, 0.0, 0.6]:
				disc(c + Vector2(-0.75, y) * s, s * 0.19, ink)
				box(c + Vector2(0.25, y) * s, Vector2(s * 1.35, s * 0.26), ink)
		"job":
			for y: float in [-0.35, 0.45]:
				fill(PackedVector2Array([c + Vector2(0, y - 0.6) * s, c + Vector2(0.9, y + 0.25) * s, c + Vector2(0.9, y + 0.6) * s, c + Vector2(0, y - 0.15) * s, c + Vector2(-0.9, y + 0.6) * s, c + Vector2(-0.9, y + 0.25) * s]), ink)
		"skill":
			line(PackedVector2Array([c + Vector2(-0.8, 0.9) * s, c + Vector2(0.2, -0.1) * s]), s * 0.26, ink)
			star(c + Vector2(0.4, -0.4) * s, s * 0.72, ink, 4, 0.38)
		"sage":
			disc(c, s * 0.5, ink)
			for k in 8:
				var way := Vector2.from_angle(TAU * k / 8.0)
				line(PackedVector2Array([c + way * s * 0.7, c + way * s * 1.05]), s * 0.2, ink)
		"scholar":
			var moon := PackedVector2Array()
			for k in 13:
				moon.append(c + Vector2.from_angle(PI * 0.35 + TAU * 0.72 * k / 12.0) * s)
			for k in 13:
				moon.append(c + Vector2(0.42, -0.12) * s + Vector2.from_angle(PI * 0.28 + TAU * 0.74 * (12 - k) / 12.0) * s * 0.72)
			fill(moon, ink)
			star(c + Vector2(0.55, -0.35) * s, s * 0.34, ink)
		"tower":
			box(c + Vector2(0, 0.2) * s, Vector2(s * 0.95, s * 1.5), ink)
			fill(PackedVector2Array([c + Vector2(-0.75, -0.5) * s, c + Vector2(0, -1.2) * s, c + Vector2(0.75, -0.5) * s]), ink)
			box(c + Vector2(0, 0.55) * s, Vector2(s * 0.34, s * 0.7), dark)
		"raid":
			disc(c + Vector2(0, -0.2) * s, s * 0.82, ink)
			box(c + Vector2(0, 0.65) * s, Vector2(s * 0.85, s * 0.6), ink)
			for x: float in [-0.34, 0.34]:
				disc(c + Vector2(x, -0.15) * s, s * 0.23, dark)
			box(c + Vector2(0, 0.7) * s, Vector2(s * 0.12, s * 0.5), dark)
		"dungeon":
			for x: float in [-0.62, 0.0, 0.62]:
				fill(PackedVector2Array([c + Vector2(x + 0.32, -1.0) * s, c + Vector2(x + 0.12, 0.2) * s, c + Vector2(x - 0.4, 1.0) * s, c + Vector2(x - 0.12, -0.1) * s]), ink)
		"maze":
			line(PackedVector2Array([c + Vector2(-0.9, 0.9) * s, c + Vector2(-0.9, -0.9) * s, c + Vector2(0.9, -0.9) * s, c + Vector2(0.9, 0.9) * s, c + Vector2(-0.3, 0.9) * s, c + Vector2(-0.3, -0.3) * s, c + Vector2(0.3, -0.3) * s, c + Vector2(0.3, 0.3) * s]), s * 0.24, ink)
		"arena":
			for x: float in [-1.0, 1.0]:
				line(PackedVector2Array([c + Vector2(-0.85 * x, -0.9) * s, c + Vector2(0.55 * x, 0.5) * s]), s * 0.26, ink)
				line(PackedVector2Array([c + Vector2(0.15 * x, 0.75) * s, c + Vector2(0.8 * x, 0.1) * s]), s * 0.2, ink)
				line(PackedVector2Array([c + Vector2(0.55 * x, 0.5) * s, c + Vector2(0.9 * x, 0.85) * s]), s * 0.26, ink)
		"pvp":
			for bar in [[-0.68, 0.7], [0.0, 1.7], [0.68, 1.15]]:
				box(c + Vector2(bar[0], 0.9 - bar[1] * 0.5) * s, Vector2(0.56, bar[1]) * s, ink)
		"guild":
			box(c + Vector2(-0.6, 0) * s, Vector2(s * 0.2, s * 2.0), ink)
			fill(PackedVector2Array([c + Vector2(-0.5, -0.95) * s, c + Vector2(0.95, -0.95) * s, c + Vector2(0.55, -0.4) * s, c + Vector2(0.95, 0.15) * s, c + Vector2(-0.5, 0.15) * s]), ink)
		"guildwar":
			box(c + Vector2(0, 0.35) * s, Vector2(s * 1.7, s * 1.1), ink)
			for x: float in [-0.68, 0.0, 0.68]:
				box(c + Vector2(x, -0.45) * s, Vector2(s * 0.42, s * 0.7), ink)
			box(c + Vector2(0, 0.6) * s, Vector2(s * 0.42, s * 0.62), dark)
		"hall_door", "gate":
			var arch := PackedVector2Array([c + Vector2(-0.8, 0.95) * s])
			for k in 9:
				arch.append(c + Vector2(0, -0.2) * s + Vector2.from_angle(PI + PI * k / 8.0) * s * 0.8)
			arch.append(c + Vector2(0.8, 0.95) * s)
			fill(arch, ink)
			if id == "gate":
				fill(PackedVector2Array([c + Vector2(-0.4, 0.15) * s, c + Vector2(0.4, 0.15) * s, c + Vector2(0, 0.75) * s]), dark)
				box(c + Vector2(0, -0.2) * s, Vector2(s * 0.24, s * 0.8), dark)
			else:
				box(c + Vector2(0, 0.2) * s, Vector2(s * 0.12, s * 1.5), dark)
				disc(c + Vector2(0.3, 0.3) * s, s * 0.13, dark)
		"pet":
			disc(c + Vector2(0, 0.4) * s, s * 0.55, ink, 0.85)
			for p: Vector2 in [Vector2(-0.78, -0.1), Vector2(-0.3, -0.62), Vector2(0.3, -0.62), Vector2(0.78, -0.1)]:
				disc(c + p * s, s * 0.25, ink)
		_:
			star(c, s * 0.95, ink, 4, 0.4)
