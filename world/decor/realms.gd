extends RefCounted
## The extra decoration of the five endgame realms (see [MapDecor] and [DecorKit]): the lotus
## sanctum, the drowned abyss, the sky dragon isle, the heaven realm and the underworld. Each
## gets inlaid ways, a mosaic court, a scene round every camp and a colossal landmark or two
## past its rim, in the colours its own art file set.
##
## The inlays are flat meshes of one colour each ([Flat]), so a whole map's mosaics are one
## mesh; they lie between 0.05 and 0.1, under every telegraph and ring of a fight.

const NONE := SurfaceKit.KIND_NONE

static var _whorls: Dictionary = {}


static func build(k: DecorKit) -> void:
	_claim_art(k)
	match k.zone_id:
		&"lotus_sanctum": await _lotus_sanctum(k)
		&"drowned_abyss": await _drowned_abyss(k)
		&"sky_dragon_isle": await _dragon_isle(k)
		&"heaven_realm": await _heaven_realm(k)
		&"underworld": await _underworld(k)


## The realm's own solid props (trees, statues, columns): the decorations keep off them.
static func _claim_art(k: DecorKit) -> void:
	for node in k.zone.find_children("*", "CollisionShape3D", true, false):
		var round := (node as CollisionShape3D).shape as CylinderShape3D
		if round != null and round.radius < 5.0:
			var at: Vector3 = (node as CollisionShape3D).position + (node.get_parent() as Node3D).position
			k.claim(at.x, at.z, round.radius + 0.4)


# ---------------------------------------------------------------------------
# Shapes every realm uses
# ---------------------------------------------------------------------------

## Flat polygons lying on the ground, gathered into one piece of one colour.
class Flat:
	var v := PackedVector3Array()
	var idx := PackedInt32Array()

	func poly(points: Array, y: float) -> void:
		var base := v.size()
		for p in points:
			v.append(Vector3(p.x, y, p.y))
		for i in range(1, points.size() - 1):
			var u: Vector2 = points[i + 1] - points[0]
			var w: Vector2 = points[i] - points[0]
			if u.y * w.x - u.x * w.y > 0.0:
				idx.append_array([base, base + i, base + i + 1])
			else:
				idx.append_array([base, base + i + 1, base + i])

	## `count` tiles of a ring between two radii, each filling `fill` of its share.
	func tiles(c: Vector2, r0: float, r1: float, count: int, fill: float, y: float, phase := 0.0, every := 1) -> void:
		var parts := maxi(1, int(ceil(TAU / float(count) * fill / 0.16)))
		for i in range(0, count, every):
			var a0 := TAU * (float(i) + phase - fill * 0.5) / float(count)
			var step := TAU * fill / float(count) / float(parts)
			for s in parts:
				var d0 := Vector2.from_angle(a0 + step * float(s))
				var d1 := Vector2.from_angle(a0 + step * float(s + 1))
				poly([c + d0 * r0, c + d0 * r1, c + d1 * r1, c + d1 * r0], y)

	func band(c: Vector2, r: float, w: float, y: float) -> void:
		tiles(c, r - w * 0.5, r + w * 0.5, 1, 1.0, y)

	func disc(c: Vector2, r: float, y: float, sides := 24) -> void:
		var points: Array = []
		for i in sides:
			points.append(c + Vector2.from_angle(TAU * float(i) / float(sides)) * r)
		poly(points, y)

	## A pointed petal from `from` along `dir`, `l` long and `w` wide.
	func petal(from: Vector2, dir: Vector2, l: float, w: float, y: float) -> void:
		var side := Vector2(-dir.y, dir.x) * w * 0.5
		poly([from, from + dir * l * 0.22 + side * 0.62, from + dir * l * 0.5 + side, from + dir * l * 0.78 + side * 0.66, from + dir * l,
			from + dir * l * 0.78 - side * 0.66, from + dir * l * 0.5 - side, from + dir * l * 0.22 - side * 0.62], y)

	func petals(c: Vector2, r0: float, r1: float, count: int, w: float, y: float, phase := 0.0) -> void:
		for i in count:
			var d := Vector2.from_angle(TAU * (float(i) + phase) / float(count))
			petal(c + d * r0, d, r1 - r0, w, y)

	## A four-pointed star.
	func star(c: Vector2, r: float, y: float, turn := 0.0, points := 4) -> void:
		var out: Array = []
		for i in points * 2:
			out.append(c + Vector2.from_angle(turn + PI * float(i) / float(points)) * (r if i % 2 == 0 else r * 0.3))
		for i in points:
			poly([c, out[(i * 2 + points * 2 - 1) % (points * 2)], out[i * 2], out[i * 2 + 1]], y)

	## A line `w` wide through `points`, left out where `keep` says so.
	func line(points: Array, w: float, y: float, off := 0.0, keep := Callable()) -> void:
		for i in points.size() - 1:
			var a: Vector2 = points[i]
			var b: Vector2 = points[i + 1]
			var na := _side(points, i)
			var nb := _side(points, i + 1)
			if keep.is_valid() and not keep.call((a + b) * 0.5 + na * off):
				continue
			poly([a + na * (off - w * 0.5), b + nb * (off - w * 0.5), b + nb * (off + w * 0.5), a + na * (off + w * 0.5)], y)

	static func _side(points: Array, i: int) -> Vector2:
		var d: Vector2 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		return Vector2(-d.y, d.x)

	func lay(b: DecorKit.Brush, color: Color, glow := false) -> void:
		if v.is_empty():
			return
		var n := PackedVector3Array()
		n.resize(v.size())
		n.fill(Vector3.UP)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		arrays[Mesh.ARRAY_NORMAL] = n
		arrays[Mesh.ARRAY_INDEX] = idx
		b.add(arrays, Transform3D.IDENTITY, color, glow, Callable(), SurfaceKit.KIND_NONE)
		v = PackedVector3Array()
		idx = PackedInt32Array()


static func _arrays(v: PackedVector3Array, n: PackedVector3Array, idx: PackedInt32Array) -> Array:
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = v
	out[Mesh.ARRAY_NORMAL] = n
	out[Mesh.ARRAY_INDEX] = idx
	return out


## A turned body: `profile` is [radius, height] from the foot up, crisp at every step.
static func _lathe(b: DecorKit.Brush, at: Transform3D, profile: Array, color: Color, sides := 12, glow := false, kind := NONE) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in profile.size() - 1:
		var p: Array = profile[i]
		var q: Array = profile[i + 1]
		var slope := Vector2(float(q[1]) - float(p[1]), float(p[0]) - float(q[0])).normalized()
		var base := v.size()
		for s in sides + 1:
			var a := TAU * float(s) / float(sides)
			var d := Vector3(cos(a), 0, sin(a))
			var normal := (d * slope.x + Vector3.UP * slope.y).normalized()
			v.append(d * float(p[0]) + Vector3.UP * float(p[1]))
			v.append(d * float(q[0]) + Vector3.UP * float(q[1]))
			n.append(normal)
			n.append(normal)
		for s in sides:
			var o := base + s * 2
			idx.append_array([o, o + 2, o + 1, o + 1, o + 2, o + 3])
	b.add(_arrays(v, n, idx), at, color, glow, Callable(), kind)


static func _at(p: Vector3, yaw := 0.0, s := 1.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p)


## A round body through `points` with its own radius at each. `plates` 1 or 2 draws only
## every other joint, each a little flared, so two calls in two tones make a scaled hide.
static func _tube(b: DecorKit.Brush, points: Array, radii: Array, color: Color, sides := 8, plates := 0, glow := false, flare := 0.1) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in points.size() - 1:
		if plates > 0 and i % 2 != plates - 1:
			continue
		var base := v.size()
		for e in 2:
			var j: int = i + e
			var ahead: Vector3 = (points[mini(j + 1, points.size() - 1)] - points[maxi(j - 1, 0)]).normalized()
			var side := ahead.cross(Vector3.UP if absf(ahead.y) < 0.95 else Vector3.RIGHT).normalized()
			var up := side.cross(ahead)
			var r: float = float(radii[j]) * (1.0 + (flare * (1.0 - 2.0 * float(e)) if plates > 0 else 0.0))
			for s in sides:
				var a := TAU * float(s) / float(sides)
				var o := side * cos(a) + up * sin(a)
				v.append((points[j] as Vector3) + o * r)
				n.append(o)
		for s in sides:
			var a0 := base + s
			var a1 := base + (s + 1) % sides
			idx.append_array([a0, a0 + sides, a1, a1, a0 + sides, a1 + sides])
	b.add(_arrays(v, n, idx), Transform3D.IDENTITY, color, glow, Callable(), NONE)


## A smooth line through `points` (Catmull-Rom), `steps` to each stretch.
static func _smooth(points: Array, steps: int) -> Array:
	var out: Array = []
	for i in points.size() - 1:
		var p0: Vector3 = points[maxi(i - 1, 0)]
		var p1: Vector3 = points[i]
		var p2: Vector3 = points[i + 1]
		var p3: Vector3 = points[mini(i + 2, points.size() - 1)]
		for s in steps:
			var t := float(s) / float(steps)
			out.append(0.5 * ((2.0 * p1) + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t))
	out.append(points[points.size() - 1])
	return out


## A whorl of `count` cupped petals round the origin, each one metre long, that leaves the
## heart at `from` degrees above the ground and ends at `to`. `w` is a petal's width.
static func _whorl(count: int, from: float, to: float, w: float, heart := 0.12) -> Array:
	var key := "%d|%.0f|%.0f|%.2f|%.2f" % [count, from, to, w, heart]
	if _whorls.has(key):
		return _whorls[key]
	var rows := 4
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in count:
		var turn := Basis(Vector3.UP, TAU * float(i) / float(count))
		var base := v.size()
		var p := Vector3(0, 0, heart)
		for r in rows + 1:
			var t := float(r) / float(rows)
			var lift := deg_to_rad(lerpf(from, to, t))
			var ahead := Vector3(0, sin(lift), cos(lift))
			var up := Vector3(0, cos(lift), -sin(lift))
			if r > 0:
				p += ahead / float(rows)
			var half := w * 0.5 * (pow(sin(PI * pow(t, 0.8)), 0.75) if r > 0 and r < rows else (0.45 if r == 0 else 0.0))
			for s in 3:
				var x := float(s) - 1.0
				v.append(turn * (p + Vector3(half * x, 0, 0) + up * absf(x) * half * 0.35))
				n.append(turn * (up - Vector3(x * 0.35, 0, 0)).normalized())
		for r in rows:
			for s in 2:
				var o := base + r * 3 + s
				idx.append_array([o, o + 3, o + 1, o + 1, o + 3, o + 4])
	_whorls[key] = _arrays(v, n, idx)
	return _whorls[key]


## An open lotus on `pos`, `size` metres to a petal's length: three whorls in `tones` (the
## outermost first), a paler lining, and a seed heart that glows.
static func _lotus(b: DecorKit.Brush, pos: Vector3, size: float, tones: Array, heart := Color("ffd98a"), count := 9, fine := true) -> void:
	var opens := [[14.0, 58.0, 0.66], [34.0, 82.0, 0.6], [56.0, 104.0, 0.5]]
	for i in 3:
		if i == 1 and not fine:
			continue
		var o: Array = opens[i]
		var s := size * (1.0 - 0.14 * float(i))
		b.add(_whorl(count, o[0], o[1], o[2]), _at(pos, float(i) * 0.35, s), tones[mini(i, tones.size() - 1)], false, Callable(), NONE)
	b.cyl(pos + Vector3(0, size * 0.2, 0), size * 0.17, size * 0.3, Color("d9a441"))
	b.ball(pos + Vector3(0, size * 0.36, 0), Vector3(0.36, 0.2, 0.36) * size, heart, true)


## A chedi `h` tall: a stepped, redented foot, a bell, a throne and a ringed spire.
static func _chedi(b: DecorKit.Brush, pos: Vector3, h: float, gold: Color, foot: Color, light := Color("fff0b8")) -> void:
	for i in 4:
		var w := h * (0.56 - 0.085 * float(i))
		var y := h * 0.05 * float(i)
		b.box(pos + Vector3(0, y + h * 0.025, 0), Vector3(w, h * 0.05, w * 0.78), foot if i % 2 == 0 else gold)
		b.box(pos + Vector3(0, y + h * 0.025, 0), Vector3(w * 0.78, h * 0.05, w), foot if i % 2 == 0 else gold)
	var at := _at(pos + Vector3(0, h * 0.2, 0), 0.0, h)
	_lathe(b, at, [[0.15, 0.0], [0.17, 0.02], [0.15, 0.04], [0.16, 0.06], [0.135, 0.08], [0.128, 0.14], [0.115, 0.2], [0.085, 0.25], [0.06, 0.265]], gold, 14)
	_lathe(b, at, [[0.075, 0.265], [0.075, 0.295], [0.045, 0.3], [0.056, 0.32], [0.056, 0.335], [0.036, 0.35], [0.046, 0.37], [0.046, 0.385], [0.028, 0.4], [0.036, 0.42], [0.036, 0.43], [0.02, 0.45], [0.012, 0.6], [0.0, 0.72]], gold.lightened(0.12), 10)
	b.ring(pos + Vector3(0, h * 0.27, 0), h * 0.155, h * 0.016, foot)
	b.crystal(pos + Vector3(0, h * 0.9, 0), h * 0.014, h * 0.07, light)


## The ways of a layout, walked in steps of `step` metres.
static func _walks(paths: Array, step: float) -> Array:
	var out: Array = []
	for path in paths:
		var run: Array = []
		for i in path.size() - 1:
			var a: Vector2 = path[i]
			var b: Vector2 = path[i + 1]
			var parts := maxi(1, int(round(a.distance_to(b) / step)))
			for s in parts:
				run.append(a.lerp(b, float(s) / float(parts)))
		run.append(path[path.size() - 1])
		out.append(run)
	return out


## Whether an inlay beside way `own` may lie at `p`: off the other ways and the mosaics.
static func _open(p: Vector2, paths: Array, own: int, holes: Array, half: float) -> bool:
	for hole in holes:
		if p.distance_to(Vector2(hole.x, hole.y)) < hole.z:
			return false
	for i in paths.size():
		if i != own and StarRegionArt._path_distance(p, [paths[i]]) < half:
			return false
	return p.length() < 53.5


## Lines along both edges of every way, `off` metres from its middle.
static func _edges(b: DecorKit.Brush, paths: Array, holes: Array, off: float, w: float, y: float, color: Color, glow := false) -> void:
	var flat := Flat.new()
	var walks := _walks(paths, 1.6)
	for i in walks.size():
		var keep := func(p: Vector2) -> bool: return _open(p, paths, i, holes, off)
		flat.line(walks[i], w, y, off, keep)
		flat.line(walks[i], w, y, -off, keep)
	flat.lay(b, color, glow)


## Points beside the ways, `step` metres apart, both sides: [position, yaw towards the way].
static func _beside(k: DecorKit, paths: Array, step: float, off: float, r: float, both := true) -> Array:
	var out: Array = []
	for walk in _walks(paths, step if k.q > 0 else step * 1.5):
		for i in range(0, walk.size()):
			for s in [-1.0, 1.0]:
				if not both and (i % 2 == 0) != (s > 0.0):
					continue
				var p: Vector2 = walk[i] + Flat._side(walk, i) * off * s
				if p.length() < 52.5 and k.clear_at(p.x, p.y, r):
					k.claim(p.x, p.y, r)
					var back: Vector2 = walk[i] - p
					out.append([Vector3(p.x, 0, p.y), atan2(back.x, back.y)])
	return out


## Up to `count` places round a camp, `r` metres from its middle: [position, yaw inwards].
static func _round(k: DecorKit, camp: Vector2, count: int, r: float, size: float, phase := 0.0) -> Array:
	var out: Array = []
	count = k.n(count, 3)
	for i in count:
		var d := Vector2.from_angle(TAU * (float(i) + phase) / float(count))
		var p := camp + d * r
		if p.length() < 52.5 and k.clear_at(p.x, p.y, size):
			k.claim(p.x, p.y, size)
			out.append([Vector3(p.x, 0, p.y), atan2(-d.x, -d.y)])
	return out


static func _places(k: DecorKit, spots: Array, s0 := 1.0, s1 := 1.0, turn := 0.0) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for spot in spots:
		out.append(k.put(spot[0], k.rng.randf_range(s0, s1), float(spot[1]) + turn))
	return out


static func _facing(at: Vector3) -> float:
	return atan2(-at.x, -at.z)


# ---------------------------------------------------------------------------
# Lotus sanctum: a garden of a thousand petals
# ---------------------------------------------------------------------------

const L_ROSE := Color("e58aae")
const L_DEEP := Color("c4527f")
const L_BLUSH := Color("f7c6d2")
const L_IVORY := Color("fbeed6")
const L_GOLD := Color("e0ab45")
const L_JADE := Color("3f9384")
const L_LAKE := Color("5cb8c6")
const L_LAMP := Color("ffdf9a")
const L_WOOD := Color("8a4a4e")


static func _lotus_sanctum(k: DecorKit) -> void:
	var info := DivineRegionArt.layout()
	var camps: Array = info.camp_positions
	for pool in [Vector3(-34, 1, 7), Vector3(35, 3, 7), Vector3(-17, -37, 7), Vector3(18, -37, 7)]:
		k.claim(pool.x, pool.y, pool.z)
	k.site("LotusInlay", Vector3.ZERO, 0.0, _lotus_inlay.bind(info), 0.0)
	await k.pace()
	# The thousand-petal halo standing in the greatest lotus of all, behind the gate.
	k.site("ThousandPetals", Vector3(0, -3, -82), 0.0, _thousand_petals, 0.0)
	await k.pace()
	var great: Array[Transform3D] = []
	for spot in [[-74, -34, 13.0], [76, -30, 14.0], [-70, 34, 10.0], [72, 40, 11.0]]:
		great.append(k.put(Vector3(spot[0], -3, spot[1]), spot[2]))
	k.scatter("GreatLotus", func(b: DecorKit.Brush) -> void: _lotus(b, Vector3.ZERO, 1.0, [L_DEEP, L_ROSE, L_BLUSH], L_LAMP, 11), great, [], 0.0, 60.0)
	var stupas: Array[Transform3D] = []
	for spot in [[-46, -76, 1.5], [46, -76, 1.5], [-88, -8, 1.25], [90, 2, 1.25], [-66, 62, 1.0], [68, 66, 1.0], [-30, -92, 1.0], [30, -92, 1.0]]:
		stupas.append(k.put(Vector3(spot[0], -2.6, spot[1]), spot[2], 0.0))
	k.scatter("GoldenStupa", func(b: DecorKit.Brush) -> void: _chedi(b, Vector3.ZERO, 24.0, L_GOLD, L_IVORY), stupas, [], 0.0, 80.0)
	await k.pace()
	# Mirror canals beside the way in, with lotus and floating lamps.
	k.site("MirrorCanals", Vector3.ZERO, 0.0, _mirror_canals.bind(k), 90.0)
	await k.pace()
	k.scatter("PetalArch", _petal_arch, [_at(Vector3(0, 0, 33.4)), _at(Vector3(0, 0, -9.2))] as Array[Transform3D], [], 0.0, 400.0, true)
	for c in [Vector3(0, 2, 7.6), Vector3(0, 24, 4.6), Vector3(0, -26, 14.4), Vector3(0, 44, 6.2)]:
		k.claim(c.x, c.y, c.z)
	var beside := _beside(k, info.paths, 5.6, 4.1, 0.6)
	var lamps: Array = []
	var wheels: Array = []
	for i in beside.size():
		(wheels if i % 6 >= 4 else lamps).append(beside[i])
	k.scatter("LotusLamp", _lotus_lamp, _places(k, lamps), [], 0.0, 400.0)
	k.scatter("PrayerWheel", _prayer_wheel, _places(k, wheels), [], 70.0, 400.0)
	await k.pace()
	# The camps: a garden of glowing lotus, the jade dragons' pillars, the golden frogs' pond,
	# the monks' flags and bells, the garden of golden pollen.
	k.scatter("GlowingLotus", func(b: DecorKit.Brush) -> void:
		for i in 3:
			var p := Vector2.from_angle(TAU * i / 3.0) * 0.95
			b.cyl(Vector3(p.x, 0.05, p.y), 0.85, 0.06, L_JADE.lightened(0.08 * i), Vector3.ZERO, 12)
		_lotus(b, Vector3(0, 0.1, 0), 1.15, [L_DEEP, L_ROSE, L_BLUSH], L_LAMP, 8, false),
		_places(k, _round(k, camps[0], 12, 11.7, 1.2), 0.8, 1.25), [], 50.0, 400.0)
	k.scatter("JadeDragonPillar", _jade_pillar, _places(k, _round(k, camps[1], 8, 11.6, 0.9, 0.5)), [], 50.0, 400.0)
	k.scatter("GoldenFrog", _golden_frog, _places(k, _round(k, camps[2], 7, 11.6, 1.2, 0.3), 0.9, 1.2), [], 50.0, 400.0)
	k.site("MonkFlags", Vector3.ZERO, 0.0, _monk_flags.bind(k, camps[3]), 80.0)
	k.scatter("PollenBloom", _pollen_bloom, _places(k, _round(k, camps[4], 11, 11.4, 1.0), 0.9, 1.35), [], 50.0, 400.0)
	await k.pace()
	# Petals fallen in drifts, and clumps of low blossom between the ways.
	var drifts: Array[Transform3D] = []
	for p in k.spots(k.n(34, 10), 1.7, 6.0, 51.0):
		drifts.append(k.put(p, k.rng.randf_range(0.8, 1.4)))
	k.scatter("PetalDrift", func(b: DecorKit.Brush) -> void:
		var flat := Flat.new()
		for i in 24:
			var a := float(i) * 2.399
			var p := Vector2.from_angle(a) * sqrt(float(i) / 24.0) * 1.7
			var d := Vector2.from_angle(a * 1.7) * 0.18
			flat.poly([p - d, p + d.orthogonal() * 0.55, p + d, p - d.orthogonal() * 0.55], 0.05)
			if i == 13:
				flat.lay(b, L_ROSE)
		flat.lay(b, L_BLUSH)
		for i in 3:
			var p := Vector2.from_angle(float(i) * 2.1 + 0.4) * (0.6 + 0.3 * i)
			b.add(_whorl(6, 20.0, 80.0, 0.7), _at(Vector3(p.x, 0.06, p.y), i, 0.44 - 0.06 * i), L_ROSE if i % 2 == 0 else L_IVORY, false, Callable(), NONE)
			b.leaf(Vector3(p.x, 0.04, p.y), 0.4, 0.7, L_JADE.lightened(0.15), Vector3(-25, i * 80, 0)), drifts, [], 60.0, 400.0)


static func _lotus_inlay(b: DecorKit.Brush, info: Dictionary) -> void:
	var boss := Vector2(info.boss_pos.x, info.boss_pos.z)
	var heart := Vector2(0, 2)
	var spawn := Vector2(info.spawn.x, info.spawn.z)
	var fork := Vector2(0, 24)
	var holes: Array = [Vector3(boss.x, boss.y, 14.2), Vector3(heart.x, heart.y, 7.2), Vector3(spawn.x, spawn.y, 5.8), Vector3(fork.x, fork.y, 4.2)]
	for camp in info.camp_positions:
		holes.append(Vector3(camp.x, camp.y, 9.6))
	_edges(b, info.paths, holes, 2.9, 0.26, 0.055, L_GOLD)
	_edges(b, info.paths, holes, 3.25, 0.34, 0.05, L_JADE.darkened(0.12))
	# A petal every few steps down the middle of the ways.
	var f := Flat.new()
	var g := Flat.new()
	var walks := _walks(info.paths, 2.6)
	for w in walks.size():
		for i in range(1, walks[w].size() - 1):
			var p: Vector2 = walks[w][i]
			if _open(p, info.paths, w, holes, 3.4):
				var side := Flat._side(walks[w], i)
				var d := Vector2(side.y, -side.x)
				for s in [-1.0, 1.0]:
					f.petal(p, side * s, 1.5, 0.75, 0.05)
					g.petal(p, d * s, 0.95, 0.5, 0.055)
	f.lay(b, L_ROSE.lerp(L_IVORY, 0.35))
	g.lay(b, L_GOLD.lightened(0.1))
	# The heart of the garden, the arrival and the fork: open lotuses of coloured stone.
	for m in [[heart, 6.8], [spawn, 5.4], [fork, 3.9]]:
		var c: Vector2 = m[0]
		var r: float = m[1]
		f.disc(c, r, 0.05, 40)
		f.lay(b, L_JADE.lerp(L_IVORY, 0.18))
		f.petals(c, r * 0.3, r * 0.97, 12, r * 0.42, 0.06)
		f.lay(b, L_DEEP.lerp(L_ROSE, 0.4))
		f.petals(c, r * 0.24, r * 0.84, 12, r * 0.33, 0.07, 0.5)
		f.lay(b, L_ROSE.lightened(0.12))
		f.petals(c, r * 0.1, r * 0.6, 8, r * 0.26, 0.08)
		f.lay(b, L_IVORY)
		f.disc(c, r * 0.17, 0.09)
		f.band(c, r, 0.3, 0.075)
		f.lay(b, L_GOLD)
	# The seraph's court: a thousand petals in rings, each ring lighter towards the heart.
	f.disc(boss, 13.6, 0.05, 48)
	f.lay(b, L_JADE.lerp(L_IVORY, 0.3))
	var rings := [[9.4, 13.3, 28, 1.55, L_ROSE], [6.8, 10.8, 22, 1.55, L_BLUSH], [4.4, 8.2, 16, 1.5, L_IVORY], [2.2, 5.6, 12, 1.4, L_ROSE.lightened(0.15)]]
	for i in rings.size():
		var ring: Array = rings[i]
		f.petals(boss, ring[0], ring[1], ring[2], ring[3], 0.056 + 0.008 * i, 0.5 * (i % 2))
		f.lay(b, ring[4])
	f.band(boss, 13.7, 0.36, 0.09)
	f.petals(boss, 0.9, 3.0, 8, 0.75, 0.09)
	f.disc(boss, 1.0, 0.09)
	f.lay(b, L_GOLD)
	# Round every camp a wreath of petals in its own colour.
	var tones := [L_ROSE, L_JADE, L_GOLD, Color("8f7fc4"), Color("eebd52")]
	for i in info.camp_positions.size():
		var c: Vector2 = info.camp_positions[i]
		f.petals(c, 8.7, 10.3, 30, 0.95, 0.055)
		f.lay(b, tones[i])
		f.band(c, 8.5, 0.16, 0.06)
		f.band(c, 10.5, 0.16, 0.06)
		f.lay(b, L_GOLD)
		f.petals(c, 0.6, 2.9, 8, 0.95, 0.055)
		f.lay(b, (tones[i] as Color).lerp(L_IVORY, 0.45))


static func _thousand_petals(b: DecorKit.Brush) -> void:
	_lotus(b, Vector3(0, 0, 0), 27.0, [L_DEEP, L_ROSE, L_BLUSH], L_LAMP, 14)
	b.add(_whorl(18, 4.0, 40.0, 0.5), _at(Vector3.ZERO, 0.1, 34.0), L_DEEP.darkened(0.18), false, Callable(), NONE)
	# The halo: rings of petals standing upright, dark rose at the rim to gold at the heart.
	var up := Basis(Vector3.RIGHT, PI * 0.5)
	var centre := Vector3(0, 33.0, -4.0)
	var rings := [[40, 24.0, 10.0, L_DEEP], [34, 20.0, 9.5, L_ROSE], [28, 16.0, 9.0, L_BLUSH], [24, 12.0, 8.0, L_IVORY], [18, 8.5, 7.0, L_GOLD]]
	for i in rings.size():
		var ring: Array = rings[i]
		var l: float = ring[2]
		var heart := float(ring[1]) / l
		b.add(_whorl(ring[0], 6.0, 16.0, TAU * float(ring[1]) * 1.25 / float(ring[0]) / l, heart), Transform3D(up.scaled(Vector3.ONE * l), centre + Vector3(0, 0, 0.7 * i)), ring[3], false, Callable(), NONE)
	for i in 3:
		b.ring(centre + Vector3(0, 0, 2.6 + i * 0.5), 23.6 - i * 7.2, 0.7, L_GOLD, Vector3(90, 0, 0))
	b.ring(centre + Vector3(0, 0, 4.4), 7.2, 0.5, L_LAMP, Vector3(90, 0, 0), true)
	b.ball(centre + Vector3(0, 0, 3.4), Vector3(11, 11, 3.0), Color("fff2cf"), true)
	for i in 24:
		var a := TAU * i / 24.0
		b.ball(centre + Vector3(cos(a) * 34.8, sin(a) * 34.8, 0.4), Vector3.ONE * (1.5 if i % 2 == 0 else 0.9), Color(L_LAMP, 0.7), true)
	b.shaft(Vector3(0, 6, 6), 9.0, 20.0, 60.0, Color("ffd9b0"), 0.2)


static func _mirror_canals(b: DecorKit.Brush, k: DecorKit) -> void:
	for spot in [[9.8, 32.6, 8.0], [9.8, 12.0, 11.0]]:
		for s in [-1.0, 1.0]:
			var c := Vector3(s * float(spot[0]), 0, float(spot[1]))
			var l: float = spot[2]
			if not k.clear_at(c.x, c.z, 1.5):
				continue
			k.claim(c.x, c.z - l * 0.3, 2.2)
			k.claim(c.x, c.z + l * 0.3, 2.2)
			b.box(c + Vector3(0, 0.03, 0), Vector3(3.6, 0.1, l), L_IVORY)
			b.box(c + Vector3(0, 0.05, 0), Vector3(3.2, 0.09, l - 0.4), L_GOLD)
			b.box(c + Vector3(0, 0.06, 0), Vector3(3.0, 0.09, l - 0.6), L_LAKE.darkened(0.25))
			b.flow([c + Vector3(0, 0.115, -l * 0.5 + 0.4), c + Vector3(0, 0.115, l * 0.5 - 0.4)], 2.7, L_LAKE, 0.06)
			for e in [-1.0, 1.0]:
				_lotus(b, c + Vector3(0, 0.12, e * l * 0.5), 0.8, [L_ROSE, L_BLUSH, L_IVORY], L_LAMP, 8, false)
			for i in int(l * 0.5):
				var p := c + Vector3(k.rng.randf_range(-0.9, 0.9), 0.14, -l * 0.5 + 1.4 + i * 1.9)
				b.cyl(p, 0.42, 0.03, L_JADE.lightened(0.12), Vector3.ZERO, 10)
				if i % 2 == 0:
					b.add(_whorl(8, 24.0, 84.0, 0.6), _at(p, 0, 0.42), L_BLUSH, false, Callable(), NONE)
					b.ball(p + Vector3(0, 0.2, 0), Vector3(0.24, 0.3, 0.24), Color(L_LAMP, 0.6), true)


static func _petal_arch(b: DecorKit.Brush) -> void:
	for s in [-1.0, 1.0]:
		b.cyl(Vector3(s * 5.0, 0.25, 0), 0.75, 0.5, L_IVORY, Vector3.ZERO, 8)
		b.add(_whorl(8, 40.0, 100.0, 0.7), _at(Vector3(s * 5.0, 0.4, 0), 0, 1.0), L_ROSE, false, Callable(), NONE)
		var run := _smooth([Vector3(s * 5.0, 0.4, 0), Vector3(s * 5.3, 3.0, 0), Vector3(s * 4.4, 5.6, 0), Vector3(s * 2.2, 7.0, 0), Vector3(0, 7.9, 0)], 3)
		b.limb(run, 0.27, 0.13, L_JADE)
		b.limb(_smooth([Vector3(s * 4.6, 0.5, 0), Vector3(s * 4.7, 3.0, 0), Vector3(s * 3.8, 5.2, 0), Vector3(s * 1.8, 6.4, 0), Vector3(0, 7.0, 0)], 3), 0.12, 0.08, L_GOLD)
		for i in [3, 6]:
			b.add(_whorl(7, 10.0, 70.0, 0.7), _at(run[i], 0, 0.62), L_ROSE if i == 3 else L_BLUSH, false, Callable(), NONE)
		for i in 2:
			var x: float = s * (3.2 - i * 1.6)
			var y := 5.6 + i * 0.8
			b.limb([Vector3(x, y, 0), Vector3(x, y - 0.9, 0)], 0.03, 0.03, L_GOLD, false, 4)
			b.ball(Vector3(x, y - 1.25, 0), Vector3(0.62, 0.72, 0.62), L_LAMP, true)
			b.cyl(Vector3(x, y - 0.9, 0), 0.24, 0.12, L_DEEP)
			b.cyl(Vector3(x, y - 1.62, 0), 0.2, 0.12, L_DEEP)
	_lotus(b, Vector3(0, 7.6, 0), 1.1, [L_DEEP, L_ROSE, L_BLUSH], L_LAMP, 8, false)


static func _lotus_lamp(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[0.46, 0.0], [0.46, 0.14], [0.3, 0.22], [0.12, 0.42], [0.1, 1.2]], L_IVORY, 7)
	b.cyl(Vector3(0, 1.1, 0), 0.23, 0.08, L_GOLD, Vector3.ZERO, 6)
	b.cyl(Vector3(0, 0.36, 0), 0.3, 0.07, L_GOLD, Vector3.ZERO, 6)
	b.add(_whorl(6, 28.0, 92.0, 0.74), _at(Vector3(0, 1.2, 0), 0, 0.62), L_ROSE, false, Callable(), NONE)
	b.ball(Vector3(0, 1.55, 0), Vector3(0.4, 0.5, 0.4), Color(L_LAMP, 0.75), true)


static func _prayer_wheel(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.12, 0), Vector3(1.5, 0.24, 0.9), L_IVORY)
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * 0.62, 0.95, 0), Vector3(0.13, 1.5, 0.13), L_WOOD)
	b.cyl(Vector3(0, 0.95, 0), 0.4, 0.95, L_GOLD, Vector3.ZERO, 10)
	for y in [0.55, 0.95, 1.35]:
		b.cyl(Vector3(0, y, 0), 0.435, 0.11, L_DEEP, Vector3.ZERO, 10)
	b.roof(Vector3(0, 1.88, 0), 1.9, 1.3, 0.42, L_JADE)
	b.box(Vector3(0, 1.68, 0), Vector3(1.6, 0.08, 1.0), L_GOLD)
	b.crystal(Vector3(0, 2.05, 0), 0.09, 0.34, L_GOLD)


static func _jade_pillar(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[0.75, 0.0], [0.75, 0.2], [0.55, 0.26], [0.5, 0.42], [0.3, 0.5], [0.27, 2.0], [0.44, 2.12], [0.44, 2.24], [0.0, 2.26]], L_IVORY, 8)
	var run: Array = []
	var radii: Array = []
	for i in 23:
		var t := i / 22.0
		run.append(Vector3(cos(t * TAU * 1.9), 0, sin(t * TAU * 1.9)) * lerpf(0.6, 0.4, t) + Vector3(0, 0.45 + t * 1.6, 0))
		radii.append(0.06 + 0.13 * sin(PI * minf(t * 1.1 + 0.12, 1.0)))
	run.append(Vector3(0.62, 2.2, 0.35))
	radii.append(0.17)
	_tube(b, run, radii, Color("49b893"), 6, 1)
	_tube(b, run, radii, Color("2f8f78"), 6, 2)
	b.ball(Vector3(0.74, 2.3, 0.44), Vector3(0.42, 0.34, 0.5), Color("49b893"))
	b.cone(Vector3(0.6, 2.56, 0.3), 0.05, 0.36, L_GOLD, Vector3(-25, 0, 20))
	b.cone(Vector3(0.8, 2.56, 0.24), 0.05, 0.36, L_GOLD, Vector3(-25, 0, -10))
	b.ball(Vector3(0, 2.45, 0), Vector3.ONE * 0.4, Color("c8ffe6", 0.7), true)


static func _golden_frog(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.06, 0), 1.25, 0.08, L_JADE, Vector3.ZERO, 14)
	b.cyl(Vector3(0, 0.1, 0), 1.05, 0.06, L_JADE.lightened(0.14), Vector3.ZERO, 14)
	b.ball(Vector3(0, 0.62, -0.08), Vector3(1.25, 1.0, 1.15), L_GOLD)
	b.ball(Vector3(0, 0.52, 0.3), Vector3(0.95, 0.75, 0.62), Color("f7dc93"))
	b.ball(Vector3(0, 1.05, 0.2), Vector3(1.05, 0.55, 0.85), L_GOLD.lightened(0.06))
	for s in [-1.0, 1.0]:
		b.ball(Vector3(s * 0.32, 1.32, 0.3), Vector3.ONE * 0.36, L_GOLD.lightened(0.06))
		b.ball(Vector3(s * 0.33, 1.35, 0.42), Vector3(0.22, 0.24, 0.16), Color("1f3b3a"))
		b.ball(Vector3(s * 0.62, 0.32, 0.1), Vector3(0.45, 0.42, 0.95), L_GOLD.darkened(0.1))
		b.ball(Vector3(s * 0.42, 0.2, 0.62), Vector3(0.32, 0.18, 0.42), L_GOLD.darkened(0.1))
	b.add(_whorl(7, 30.0, 90.0, 0.7), _at(Vector3(0, 1.28, 0.05), 0, 0.5), L_ROSE, false, Callable(), NONE)


static func _monk_flags(b: DecorKit.Brush, k: DecorKit, camp: Vector2) -> void:
	var posts := _round(k, camp, 9, 11.8, 0.7, 0.2)
	var tones := [L_ROSE, L_IVORY, L_GOLD, L_JADE.lightened(0.15), Color("8f7fc4")]
	for i in posts.size():
		var p: Vector3 = posts[i][0]
		b.cyl(p + Vector3(0, 0.15, 0), 0.4, 0.3, L_IVORY)
		b.cyl(p + Vector3(0, 1.6, 0), 0.09, 3.2, L_WOOD, Vector3.ZERO, 6)
		b.cyl(p + Vector3(0, 0.6, 0), 0.13, 0.14, L_GOLD, Vector3.ZERO, 6)
		b.crystal(p + Vector3(0, 3.15, 0), 0.12, 0.45, L_GOLD)
		if i + 1 >= posts.size() or p.distance_to(posts[i + 1][0]) > 10.0:
			continue
		var q: Vector3 = posts[i + 1][0]
		var last := p + Vector3(0, 3.0, 0)
		var yaw := rad_to_deg(atan2(-(q - p).z, (q - p).x))
		for s in 7:
			var t := (s + 1) / 7.0
			var at := p.lerp(q, t) + Vector3(0, 3.0 - sin(t * PI) * 0.75, 0)
			b.limb([last, at], 0.025, 0.025, L_GOLD, false, 3)
			var mid := (last + at) * 0.5
			b.cloth(mid - Vector3(0, 0.33, 0), Vector3(0.52, 0.62, 0.02), tones[(i + s) % 5], JapanKit.hanging_weight(mid.y, 0.7), Vector3(0, yaw, 0))
			last = at


static func _pollen_bloom(b: DecorKit.Brush) -> void:
	for i in 3:
		var p := Vector2.from_angle(i * 2.1 + 0.3) * (0.55 if i > 0 else 0.1)
		var h := 1.35 - 0.42 * i
		b.limb([Vector3(p.x, 0, p.y), Vector3(p.x * 1.3, h * 0.6, p.y * 1.3), Vector3(p.x * 1.6, h, p.y * 1.6)], 0.07, 0.05, L_JADE, false, 5)
		var top := Vector3(p.x * 1.6, h - 0.02, p.y * 1.6)
		b.add(_whorl(8, 8.0, 46.0, 0.62), _at(top, i, 0.72 - 0.12 * i), Color("f3bf4a"), false, Callable(), NONE)
		b.ball(top + Vector3(0, 0.14, 0), Vector3(0.36, 0.26, 0.36), Color("ffe9a6", 0.8), true)
	for i in 5:
		b.leaf(Vector3.ZERO, 0.5, 1.15, L_JADE.lightened(0.1), Vector3(-22 - 8 * (i % 2), i * 72, 0))


# ---------------------------------------------------------------------------
# Drowned abyss: the sunken city of a forgotten sea king
# ---------------------------------------------------------------------------

const A_STONE := Color("86b0b4")
const A_DARK := Color("3f6a78")
const A_NAVY := Color("173a52")
const A_TIDE := Color("5feee6")
const A_TEAL := Color("2f9aa0")
const A_GOLD := Color("d9ab56")
const A_BRONZE := Color("7f7348")
const A_LAMP := Color("ffd584")
const A_CORAL := Color("ff6f7f")
const A_VIOLET := Color("a884ff")
const A_PEARL := Color("f7ecff")
const A_WOOD := Color("6d5648")
const A_CORALS := [Color("ff6f7f"), Color("ff9d62"), Color("a884ff"), Color("ffd06e"), Color("ff86c4")]


static func _drowned_abyss(k: DecorKit) -> void:
	var info := DrownedAbyssArt.layout()
	var camps: Array = info.camp_positions
	for pool in DrownedAbyssArt.POOLS:
		k.claim(pool.x, pool.y, 7.0)
	k.site("TideInlay", Vector3.ZERO, 0.0, _tide_inlay.bind(info, k.rng), 0.0)
	await k.pace()
	var king := Vector3(50, -3.0, -46)
	k.site("SeaKing", king, _facing(king), _sea_king, 0.0)
	await k.pace()
	var ship := Vector3(-34, -2.4, -66)
	k.site("Shipwreck", ship, 0.95, _shipwreck.bind(k.rng), 0.0)
	await k.pace()
	# The drowned city's towers, their windows still alight.
	var towers: Array[Transform3D] = []
	for spot in k.rim(16, 13.0, 0.3):
		var p: Vector3 = spot.origin
		if p.distance_to(king) < 26.0 or p.distance_to(ship) < 24.0 or p.distance_to(Vector3(16, 0, -60)) < 24.0 or p.distance_to(Vector3(-42, 0, 36)) < 22.0:
			continue
		var s := k.rng.randf_range(0.8, 1.7)
		towers.append(Transform3D(spot.basis.scaled(Vector3(s, s * k.rng.randf_range(0.9, 1.4), s)), p + Vector3(0, -2.2, 0)))
	k.scatter("DrownedTower", _drowned_tower, towers, [], 0.0, 160.0)
	await k.pace()
	for c in [Vector3(-6, 18, 5.0), Vector3(-14, -2, 5.0), Vector3(16, -28, 14.4), Vector3(-42, 28, 6.0)]:
		k.claim(c.x, c.y, c.z)
	k.scatter("SeaLamp", _sea_lamp, _places(k, _beside(k, info.paths, 6.4, 4.0, 0.6, false)), [], 0.0, 400.0)
	# The camps: lure lamps, blood coral, a broken temple with dark arms in it, hanging
	# jellyfish, the mermen's shells and spears, a dead leviathan's fangs.
	k.scatter("LureLamp", _lure_lamp, _places(k, _round(k, camps[0], 10, 11.6, 0.8), 0.85, 1.2), [], 50.0, 400.0)
	k.scatter("DarkTemple", func(b: DecorKit.Brush) -> void:
		_temple_stump(b)
		b.xform = _at(Vector3(-1.1, 0, 0.5), 0.5)
		_dark_arm(b), _places(k, _round(k, camps[2], 9, 11.8, 1.2, 0.1), 0.85, 1.2), [], 50.0, 400.0)
	k.scatter("MerCamp", _mer_camp, _places(k, _round(k, camps[4], 6, 12.0, 1.5, 0.25)), [], 50.0, 400.0)
	k.scatter("Fang", _fang, _places(k, _round(k, camps[5], 14, 11.4, 0.7, 0.3), 0.8, 1.3), [], 50.0, 400.0)
	await k.pace()
	var jelly: Array[Transform3D] = []
	for spot in _round(k, camps[3], 9, 11.8, 0.7):
		jelly.append(k.put((spot[0] as Vector3) + Vector3(0, k.rng.randf_range(2.0, 3.2), 0), k.rng.randf_range(0.7, 1.05)))
	var hues: Array[Color] = [Color("ffb0dc"), Color("9ff4ff"), Color("c9b0ff")]
	k.scatter("Jellyfish", _jellyfish, jelly, hues, 50.0, 400.0)
	jelly = []
	for spot in k.rim(k.n(15, 6), 9.0):
		if spot.origin.distance_to(Vector3(-42, 0, 32)) < 26.0:
			continue
		jelly.append(k.put(spot.origin + Vector3(0, k.rng.randf_range(7.0, 19.0), 0), k.rng.randf_range(2.6, 5.5)))
	k.scatter("RimJellyfish", _jellyfish, jelly, hues, 0.0, 400.0)
	await k.pace()
	# Coral gardens: a few thick beds of three kinds, each bed in its own colours.
	var kinds: Array = [[], [], []]
	var tones: Array = [[], [], []]
	for c in _round(k, camps[1], 8, 12.0, 1.6, 0.4) + _beds(k, k.n(15, 6), 2.6):
		var at: Vector3 = c[0]
		var first := k.rng.randi() % 5
		for i in 5:
			var kind := i % 3
			var off := Vector2.from_angle(k.rng.randf() * TAU) * (0.3 if i == 0 else k.rng.randf_range(1.0, 2.0))
			(kinds[kind] as Array).append(k.put(at + Vector3(off.x, 0, off.y), k.rng.randf_range(0.75, 1.3)))
			(tones[kind] as Array).append(A_CORAL if at.distance_to(Vector3(12, 0, 32)) < 14.0 and i % 2 == 0 else A_CORALS[(first + i / 2) % 5])
	var draws := [_fan_coral, _table_coral, _tube_coral]
	for i in 3:
		var where: Array[Transform3D] = []
		where.assign(kinds[i])
		var tint: Array[Color] = []
		tint.assign(tones[i])
		k.scatter("Coral%d" % i, draws[i], where, tint, 62.0, 400.0)
	await k.pace()
	var clams := _beside(k, info.paths, 13.0, 5.6, 1.1, false)
	k.scatter("PearlClam", _pearl_clam, _places(k, clams, 0.8, 1.15), [], 60.0, 400.0)
	# Meadows of sea grass, thick here and none there.
	var grass: Array[Transform3D] = []
	for bed in k.spots(k.n(12, 4), 2.4, 6.0, 51.0):
		for i in 5:
			var off := Vector2.from_angle(k.rng.randf() * TAU) * k.rng.randf_range(0.2, 2.6)
			grass.append(k.put(bed + Vector3(off.x, 0, off.y), k.rng.randf_range(0.7, 1.3)))
	k.scatter("SeaGrass", func(b: DecorKit.Brush) -> void:
		for i in 11:
			var d := Vector2.from_angle(i * 2.4) * (0.12 + 0.05 * i)
			b.leaf(Vector3(d.x, 0, d.y), 0.26, 1.0 + 0.45 * (i % 3), Color("3fae86").lerp(Color("8fe0a0"), 0.15 * (i % 4)), Vector3(-66 - 5 * (i % 3), i * 77, 0)),
		grass, [Color("ffffff"), Color("d8c8ff"), Color("ffffff")], 55.0, 400.0)


## Places for beds of coral, as [_round] gives them.
static func _beds(k: DecorKit, count: int, r: float) -> Array:
	var out: Array = []
	for p in k.spots(count, r, 8.0, 51.0):
		out.append([p, 0.0])
	return out


static func _tide_inlay(b: DecorKit.Brush, info: Dictionary, rng: RandomNumberGenerator) -> void:
	var boss := Vector2(info.boss_pos.x, info.boss_pos.z)
	var hearts := [Vector2(-6, 18), Vector2(-14, -2), Vector2(info.spawn.x, info.spawn.z)]
	var holes: Array = [Vector3(boss.x, boss.y, 13.6)]
	for h in hearts:
		holes.append(Vector3(h.x, h.y, 4.9))
	for camp in info.camp_positions:
		holes.append(Vector3(camp.x, camp.y, 9.4))
	# The old road: worn flagstones, some of them gone.
	var stones := [Flat.new(), Flat.new(), Flat.new()]
	var walks := _walks(info.paths, 1.55)
	for w in walks.size():
		for i in walks[w].size():
			var p: Vector2 = walks[w][i]
			var side := Flat._side(walks[w], i)
			var d := Vector2(side.y, -side.x)
			for c in 3:
				var q := p + side * ((float(c) - 1.0) * 1.62 + (0.25 if i % 2 == 0 else -0.25))
				if rng.randf() < 0.2 or not _open(q, info.paths, w, holes, 2.6):
					continue
				var hw := rng.randf_range(0.66, 0.77)
				var hd := rng.randf_range(0.6, 0.72)
				var turn := rng.randf_range(-0.07, 0.07)
				var s2 := side.rotated(turn) * hw
				var d2 := d.rotated(turn) * hd
				(stones[rng.randi() % 3] as Flat).poly([q - s2 - d2 * 0.8, q - s2 * 0.8 - d2, q + s2 - d2, q + s2 + d2 * 0.8, q + s2 * 0.8 + d2, q - s2 + d2], 0.05)
	(stones[0] as Flat).lay(b, A_STONE)
	(stones[1] as Flat).lay(b, A_STONE.darkened(0.14))
	(stones[2] as Flat).lay(b, A_STONE.lerp(A_TEAL, 0.35))
	var f := Flat.new()
	# Where the ways meet: a sea star in a ring of shells.
	for h in hearts:
		f.disc(h, 4.7, 0.055, 32)
		f.lay(b, A_NAVY)
		f.petals(h, 2.7, 4.5, 14, 1.0, 0.065)
		f.lay(b, A_TEAL)
		f.petals(h, 2.9, 3.9, 14, 0.5, 0.075)
		f.lay(b, A_PEARL.darkened(0.12))
		f.star(h, 2.6, 0.075, 0.3, 5)
		f.band(h, 4.75, 0.24, 0.08)
		f.lay(b, A_GOLD)
	# The tyrant's court: tides of scales round his trident.
	f.disc(boss, 13.0, 0.05, 48)
	f.lay(b, A_NAVY)
	var tones := [A_TEAL.darkened(0.42), A_TEAL.darkened(0.22), Color("4aa6a6"), Color("93c9bf")]
	for i in 4:
		var r := 12.6 - 2.1 * i
		var count := int(round(TAU * r / 1.9))
		for s in count:
			var d := Vector2.from_angle(TAU * (float(s) + 0.5 * (i % 2)) / count)
			var c := boss + d * (r - 1.5)
			var side := d.orthogonal()
			f.poly([c - side * 0.95 - d * 0.6, c - side * 0.92 + d * 0.5, c - side * 0.55 + d * 1.15, c + d * 1.4, c + side * 0.55 + d * 1.15, c + side * 0.92 + d * 0.5, c + side * 0.95 - d * 0.6], 0.055 + 0.006 * i)
		f.lay(b, tones[i])
	f.disc(boss, 4.5, 0.08, 32)
	f.lay(b, A_NAVY)
	f.band(boss, 4.5, 0.3, 0.085)
	f.band(boss, 13.0, 0.4, 0.085)
	f.poly([boss + Vector2(-0.2, 3.6), boss + Vector2(-0.2, -1.0), boss + Vector2(0.2, -1.0), boss + Vector2(0.2, 3.6)], 0.09)
	f.poly([boss + Vector2(-1.7, -0.6), boss + Vector2(-1.7, -1.0), boss + Vector2(1.7, -1.0), boss + Vector2(1.7, -0.6)], 0.092)
	for x in [-1.6, 0.0, 1.6]:
		f.petal(boss + Vector2(x, -0.8), Vector2(0, -1), 2.9 if x == 0.0 else 2.3, 0.8, 0.094)
	f.lay(b, A_GOLD)
	f.band(boss, 13.45, 0.14, 0.08)
	f.lay(b, A_TIDE, true)
	# Round the camps: a line of foam and shells in the camp's own colour.
	var own := [A_LAMP, A_CORAL, A_VIOLET, Color("ff9fd6"), A_TEAL.lightened(0.2), A_PEARL.darkened(0.15)]
	for i in info.camp_positions.size():
		var c: Vector2 = info.camp_positions[i]
		f.petals(c, 8.8, 10.0, 26, 0.7, 0.055)
		f.lay(b, own[i])
		f.band(c, 8.5, 0.14, 0.06)
		f.band(c, 10.3, 0.14, 0.06)
		f.lay(b, A_TEAL.lightened(0.1))


## The forgotten king, waist deep in the sand, his trident up and a pearl in his palm.
static func _sea_king(b: DecorKit.Brush) -> void:
	b.xform = Transform3D(Basis.from_euler(Vector3(0.05, 0, -0.07)).scaled(Vector3.ONE * 1.35), Vector3.ZERO)
	var flat := Transform3D(Basis.from_scale(Vector3(1, 1, 0.72)), Vector3.ZERO)
	var skin := Color("5f8f98")
	_lathe(b, flat, [[12.5, -2.0], [10.8, 1.2], [8.0, 4.2], [7.4, 5.0]], A_DARK.lightened(0.05), 14)
	_lathe(b, flat, [[7.6, 4.6], [7.7, 5.9]], A_GOLD, 14)
	_lathe(b, flat, [[7.2, 5.6], [6.5, 8.0], [7.8, 11.5], [8.9, 14.2], [8.2, 16.2], [5.4, 17.6], [2.3, 18.2], [2.1, 20.0]], skin, 14)
	for s in [-1.0, 1.0]:
		b.ball(Vector3(s * 3.3, 13.2, 4.0), Vector3(6.4, 4.8, 4.2), skin.lightened(0.05))
		for i in 3:
			b.ball(Vector3(s * 1.4, 10.6 - 1.7 * i, 4.6), Vector3(2.6, 1.7, 1.5), skin.lightened(0.02))
		_shell(b, Transform3D(Basis.from_euler(Vector3(-0.5, s * 1.2, 0)).scaled(Vector3.ONE * 4.4), Vector3(s * 7.4, 15.4, -1.0)), A_TEAL, A_TEAL.lightened(0.2))
	_lathe(b, flat, [[8.4, 16.0], [5.0, 18.3]], A_GOLD.darkened(0.08), 14)
	b.ball(Vector3(0, 15.4, 5.6), Vector3(1.7, 2.2, 1.0), A_TIDE, true)
	# Head: brow, nose, burning eyes, a beard of waves, a crown of coral and gold.
	b.ball(Vector3(0, 22.4, 0.2), Vector3(5.4, 6.8, 5.6), skin.lightened(0.04))
	b.box(Vector3(0, 23.5, 2.6), Vector3(3.9, 0.7, 0.9), skin.darkened(0.12))
	b.cone(Vector3(0, 22.5, 3.1), 0.65, 2.2, skin, Vector3(-14, 0, 0))
	for s in [-1.0, 1.0]:
		b.ball(Vector3(s * 1.15, 22.9, 2.62), Vector3(1.0, 0.5, 0.5), Color(A_TIDE, 0.8), true)
		b.limb([Vector3(s * 0.3, 21.4, 2.9), Vector3(s * 1.8, 20.8, 3.0), Vector3(s * 2.6, 19.2, 2.9)], 0.5, 0.12, A_PEARL.lerp(A_TEAL, 0.35))
	for i in 9:
		var x := (i - 4) * 0.62
		b.limb([Vector3(x, 20.8 + absf(x) * 0.35, 2.5 - absf(x) * 0.3), Vector3(x * 1.35, 18.2, 3.9), Vector3(x * 1.1 + 0.4 * sin(i * 2.0), 15.6 + absf(x) * 0.7, 4.6), Vector3(x * 1.3, 14.0 + absf(x) * 0.9, 5.4)], 0.68, 0.1, A_PEARL.lerp(A_TEAL, 0.3 + 0.12 * (i % 2)))
	for i in 9:
		var a := PI + PI * i / 8.0
		b.limb([Vector3(cos(a) * 2.5, 24.0, sin(a) * 2.5), Vector3(cos(a) * 3.8, 20.6, sin(a) * 3.4), Vector3(cos(a) * 4.8, 16.6, sin(a) * 4.0)], 0.8, 0.2, A_PEARL.lerp(A_TEAL, 0.38 + 0.12 * (i % 2)))
	_lathe(b, _at(Vector3(0, 24.4, 0)), [[2.75, 0.0], [3.0, 0.5], [2.9, 1.3], [3.2, 1.5]], A_GOLD, 12)
	for i in 9:
		var a := TAU * i / 9.0 + PI * 0.5
		var h := 3.6 if i == 0 else (2.3 if i % 2 == 0 else 1.6)
		b.crystal(Vector3(cos(a) * 2.95, 25.7, sin(a) * 2.95), 0.42, h, A_GOLD if i % 2 == 0 else A_CORAL, Vector3(sin(a) * 9, 0, -cos(a) * 9))
	# The trident arm and the arm that holds out the pearl.
	_tube(b, _smooth([Vector3(8.2, 14.4, 0), Vector3(12.4, 12.4, 1.6), Vector3(13.8, 15.8, 5.2), Vector3(13.8, 17.6, 6.4)], 3), [2.5, 2.4, 2.3, 2.1, 1.9, 1.8, 1.7, 1.6, 1.5, 1.5], skin, 8)
	_tube(b, _smooth([Vector3(-8.2, 14.4, 0), Vector3(-11.4, 9.8, 1.4), Vector3(-9.4, 8.6, 7.0), Vector3(-8.2, 9.4, 9.6)], 3), [2.5, 2.4, 2.3, 2.1, 1.9, 1.8, 1.7, 1.6, 1.5, 1.4], skin, 8)
	b.ball(Vector3(13.8, 18.4, 6.8), Vector3(3.6, 3.4, 3.4), skin)
	b.ball(Vector3(-8.0, 9.8, 10.8), Vector3(4.0, 1.5, 4.0), skin)
	for i in 4:
		var a := -0.5 + i * 0.85
		b.limb([Vector3(-8.0 + cos(a) * 1.6, 9.8, 10.8 + sin(a) * 1.6), Vector3(-8.0 + cos(a) * 2.6, 11.2, 10.8 + sin(a) * 2.6), Vector3(-8.0 + cos(a) * 2.3, 12.4, 10.8 + sin(a) * 2.3)], 0.5, 0.3, skin)
	b.ball(Vector3(-8.0, 12.2, 10.8), Vector3.ONE * 3.6, Color("fff2fb", 0.9), true)
	b.ring(Vector3(13.4, 14.9, 4.5), 2.1, 0.5, A_GOLD, Vector3(60, 0, 0))
	b.ring(Vector3(-9.6, 8.7, 6.4), 2.1, 0.5, A_GOLD, Vector3(90, -15, 0))
	b.limb([Vector3(13.9, -3, 7.0), Vector3(13.9, 32, 7.0)], 0.5, 0.42, A_GOLD, false, 8)
	b.limb([Vector3(10.6, 36.5, 7), Vector3(10.7, 32.6, 7), Vector3(12.2, 31.0, 7), Vector3(15.6, 31.0, 7), Vector3(17.1, 32.6, 7), Vector3(17.2, 36.5, 7)], 0.45, 0.45, A_GOLD, false, 6)
	b.crystal(Vector3(13.9, 32.0, 7), 0.9, 8.0, A_GOLD.lightened(0.15))
	for x in [10.6, 17.2]:
		b.crystal(Vector3(x, 35.6, 7), 0.85, 3.8, A_GOLD.lightened(0.15))
	# Reef that has grown over him.
	for spot in [[-8.6, 17.6, -0.5, 0], [8.4, 17.4, -0.8, 1], [5.4, 4.6, 5.2, 0], [-6.0, 3.6, 5.6, 2], [0.5, 1.2, 8.6, 1], [9.0, 1.0, 4.0, 2]]:
		for i in 4:
			var a := i * 1.6 + float(spot[0])
			b.limb([Vector3(spot[0], spot[1], spot[2]), Vector3(float(spot[0]) + cos(a) * 1.0, float(spot[1]) + 1.2, float(spot[2]) + sin(a)), Vector3(float(spot[0]) + cos(a) * 1.4, float(spot[1]) + 2.6 - 0.3 * i, float(spot[2]) + sin(a) * 1.3)], 0.36, 0.16, A_CORALS[int(spot[3])], false, 5)


## A scalloped shell opening along +z from its hinge, one metre long, ribbed in two tones.
static func _shell(b: DecorKit.Brush, at: Transform3D, a: Color, c: Color) -> void:
	for tone in 2:
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		var idx := PackedInt32Array()
		for i in 12:
			if i % 2 != tone:
				continue
			var rows: Array = []
			for e in 2:
				var t := deg_to_rad(-78.0 + 156.0 * float(i + e) / 12.0)
				var rib := 0.035 if (i + e) % 2 == 0 else -0.035
				var row: Array[Vector3] = []
				for r in 5:
					var m := float(r) / 4.0
					var reach := sin(m * PI * 0.5) * (0.8 + 0.2 * cos(t)) + (rib if r == 4 else 0.0)
					row.append(Vector3(sin(t) * reach, 0.42 * sin(m * PI * 0.72) * cos(t * 0.6) + rib * m, cos(t) * reach))
				rows.append(row)
			for r in 4:
				var p: Array[Vector3] = [rows[0][r], rows[1][r], rows[1][r + 1], rows[0][r + 1]]
				var normal := (p[2] - p[0]).cross(p[1] - p[0]).normalized()
				if normal == Vector3.ZERO:
					normal = Vector3.UP
				var base := v.size()
				for q in p:
					v.append(q)
					n.append(normal)
				idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
		b.add(_arrays(v, n, idx), at, a if tone == 0 else c, false, Callable(), NONE)


static func _pearl_clam(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.05, 0), Vector3(2.1, 0.5, 1.7), A_DARK)
	_shell(b, Transform3D(Basis.from_euler(Vector3(PI, 0, 0)).scaled(Vector3(1.25, 1.1, -1.25)), Vector3(0, 0.42, -0.55)), A_VIOLET.lerp(A_PEARL, 0.45), A_PEARL.darkened(0.06))
	_shell(b, Transform3D(Basis.from_euler(Vector3(-1.0, 0, 0)).scaled(Vector3(1.25, 1.1, 1.25)), Vector3(0, 0.45, -0.55)), A_VIOLET.lerp(A_PEARL, 0.35), A_PEARL.darkened(0.04))
	b.ball(Vector3(0, 0.62, 0.1), Vector3.ONE * 0.62, Color("fff4fd", 0.85), true)


static func _loft(b: DecorKit.Brush, rows: Array, color: Color, pick := 0) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in rows.size() - 1:
		for s in (rows[i] as Array).size() - 1:
			if pick > 0 and s % 2 != pick - 1:
				continue
			var p: Array[Vector3] = [rows[i][s], rows[i][s + 1], rows[i + 1][s + 1], rows[i + 1][s]]
			var normal := (p[2] - p[0]).cross(p[1] - p[0]).normalized()
			var base := v.size()
			for q in p:
				v.append(q)
				n.append(normal)
			idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	b.add(_arrays(v, n, idx), Transform3D.IDENTITY, color, false, Callable(), NONE)


## A galleon broken on the reef, bow up, its stern lamps burning still. Bow towards +z.
static func _shipwreck(b: DecorKit.Brush, rng: RandomNumberGenerator) -> void:
	b.xform = Transform3D(Basis.from_euler(Vector3(-0.13, 0, 0.34)).scaled(Vector3.ONE * 1.15), Vector3(0, 0.5, 0))
	var rows: Array = []
	for i in 12:
		var t := i / 11.0
		var w := 5.0 * pow(sin(PI * clampf(0.16 + t * 0.84, 0.0, 1.0)), 0.6)
		var top := 6.6 + 5.0 * pow(absf(t - 0.45) * 1.7, 2.0)
		var keel := 0.0 if t < 0.75 else (t - 0.75) * 16.0
		var z := -17.0 + 34.0 * t
		var row: Array = []
		for u in [[-1.0, 1.0], [-1.1, 0.78], [-1.08, 0.56], [-0.92, 0.34], [-0.58, 0.14], [0.0, 0.0], [0.58, 0.14], [0.92, 0.34], [1.08, 0.56], [1.1, 0.78], [1.0, 1.0]]:
			row.append(Vector3(w * float(u[0]), lerpf(keel, top, float(u[1])), z))
		rows.append(row)
	_loft(b, rows, A_WOOD, 1)
	_loft(b, rows, A_WOOD.darkened(0.2), 2)
	var rail_l: Array = []
	var rail_r: Array = []
	for row in rows:
		rail_l.append(row[0])
		rail_r.append(row[10])
	b.limb(rail_l, 0.32, 0.32, A_GOLD.darkened(0.15), false, 5)
	b.limb(rail_r, 0.32, 0.32, A_GOLD.darkened(0.15), false, 5)
	for i in 9:
		b.box(Vector3(0, 6.0 + 0.1 * absf(i - 4), -11 + i * 2.6), Vector3(8.4 - 0.25 * absf(i - 3), 0.25, 2.3), A_WOOD.lightened(0.12 if i % 2 == 0 else 0.02))
	# The breach in her side, ribs showing.
	for s in [1.0, -1.0]:
		b.ball(Vector3(s * 4.9, 3.6, 1.5), Vector3(1.6, 4.6, 7.0), Color("142a38"))
		for i in 4:
			var z := -0.8 + i * 1.6
			b.limb([Vector3(s * 3.2, 0.8, z), Vector3(s * 5.4, 2.4, z), Vector3(s * 5.8, 4.4, z), Vector3(s * 5.5, 6.3, z)], 0.24, 0.2, A_WOOD.lightened(0.15), false, 5)
	# Stern castle with lit windows.
	b.box(Vector3(0, 8.6, -14.6), Vector3(7.2, 5.4, 5.0), A_WOOD.darkened(0.08))
	b.box(Vector3(0, 11.5, -14.6), Vector3(8.0, 0.5, 5.8), A_GOLD.darkened(0.1))
	b.box(Vector3(0, 6.4, -14.6), Vector3(7.6, 0.4, 5.4), A_GOLD.darkened(0.1))
	for i in 3:
		b.box(Vector3(-2.2 + i * 2.2, 9.0, -17.15), Vector3(1.3, 2.0, 0.14), Color(A_LAMP, 0.7), Vector3.ZERO, true)
		b.box(Vector3(-2.2 + i * 2.2, 9.0, -12.05), Vector3(1.2, 1.8, 0.14), Color(A_LAMP, 0.7), Vector3.ZERO, true)
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * 3.65, 9.0, -14.6), Vector3(0.14, 1.8, 2.6), Color(A_LAMP, 0.7), Vector3.ZERO, true)
		b.ball(Vector3(s * 3.4, 13.2, -16.6), Vector3(1.0, 1.3, 1.0), Color(A_LAMP, 0.6), true)
		b.limb([Vector3(s * 3.4, 11.6, -16.6), Vector3(s * 3.4, 12.6, -16.6)], 0.14, 0.14, A_GOLD)
	# Masts: one snapped, two with rags of sail.
	for m in [[-6.0, 21.0, 0.0], [4.0, 25.0, 0.0], [11.5, 9.0, 1.0]]:
		var z: float = m[0]
		var h: float = m[1]
		b.limb([Vector3(0, 4, z), Vector3(0.3, 6 + h, z)], 0.55, 0.3, A_WOOD.lightened(0.08), false, 7)
		if float(m[2]) > 0.0:
			b.limb([Vector3(0.3, 6 + h, z), Vector3(5.0, 7 + h * 0.8, z + 3.0), Vector3(9.5, h * 0.6, z + 6.0)], 0.34, 0.2, A_WOOD, false, 6)
			continue
		for yard in 2:
			var y := 6 + h * (0.9 - 0.36 * yard)
			var half := 5.2 + 1.6 * yard
			b.limb([Vector3(-half, y, z + 0.4), Vector3(half, y, z + 0.4)], 0.22, 0.22, A_WOOD.lightened(0.1), false, 5)
			for i in 6:
				var w := half * 2.0 / 6.4
				var drop := h * 0.3 * rng.randf_range(0.35, 1.0)
				b.cloth(Vector3(-half + w * (i + 0.7), y - drop * 0.5, z + 0.5), Vector3(w * 0.94, drop, 0.06), Color("b9c7b6").lerp(A_TEAL, 0.15 * (i % 3)), JapanKit.hanging_weight(y, h * 0.4))
	b.limb([Vector3(0, 9.4, 15.0), Vector3(0, 12.5, 22.0), Vector3(0, 13.4, 25.0)], 0.5, 0.14, A_WOOD.lightened(0.08))
	b.limb([Vector3(0, 9.0, 16.4), Vector3(0, 9.8, 18.6), Vector3(0, 11.4, 19.6)], 0.7, 0.4, A_GOLD)
	b.ball(Vector3(0, 12.0, 19.9), Vector3(1.2, 1.4, 1.3), A_GOLD)
	b.xform = Transform3D.IDENTITY
	for i in 9:
		var a := i * 0.7
		var p := Vector3(cos(a) * 9.5, 0.4, sin(a) * 15.0)
		b.rock(p, Vector3(5.0, 3.0 + i % 3, 4.4), A_DARK.darkened(0.1 * (i % 2)), Vector3(0, i * 40, 0))
		for t in 3:
			var d := Vector2.from_angle(t * 2.1 + i)
			b.limb([p + Vector3(0, 1.2, 0), p + Vector3(d.x * 0.9, 3.0, d.y * 0.9), p + Vector3(d.x * 1.3, 4.4 - 0.4 * t, d.y * 1.3)], 0.42, 0.18, A_CORALS[i % 5], false, 5)


static func _drowned_tower(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[4.2, 0.0], [3.9, 1.2], [3.0, 1.6], [2.6, 9.6], [3.5, 10.3], [3.5, 11.0], [2.3, 11.1], [2.0, 16.6], [2.7, 17.2], [2.7, 17.8], [0.0, 17.9]], A_STONE.darkened(0.12), 8)
	_lathe(b, _at(Vector3(0, 17.8, 0)), [[2.3, 0.0], [2.5, 0.8], [2.1, 2.0], [1.1, 3.0], [0.4, 3.5], [0.3, 4.6], [0.0, 6.4]], A_TEAL, 8)
	_lathe(b, _at(Vector3(0, 10.35, 0)), [[3.62, 0.0], [3.62, 0.4]], A_GOLD, 8)
	_lathe(b, _at(Vector3(0, 17.25, 0)), [[2.82, 0.0], [2.82, 0.4]], A_GOLD, 8)
	for i in 4:
		var turn := i * 90.0 + 22.5
		var d := Vector3(sin(deg_to_rad(turn)), 0, cos(deg_to_rad(turn)))
		b.box(d * 2.62 + Vector3(0, 5.6, 0), Vector3(1.0, 2.4, 0.5), Color(A_LAMP, 0.85), Vector3(0, turn, 0), true)
		b.box(d * 1.98 + Vector3(0, 13.8, 0), Vector3(0.9, 2.2, 0.5), Color(A_LAMP, 0.85), Vector3(0, turn, 0), true)
		b.box(d * 2.72 + Vector3(0, 7.0, 0), Vector3(1.5, 0.4, 0.6), A_STONE, Vector3(0, turn, 0))
	b.rock(Vector3(2.6, 0.4, 1.4), Vector3(3.4, 2.2, 3.0), A_DARK)
	b.rock(Vector3(-2.4, 0.2, 2.2), Vector3(2.6, 1.6, 2.4), A_DARK.darkened(0.12))


static func _sea_lamp(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[0.42, 0.0], [0.38, 0.2], [0.16, 0.32], [0.1, 0.5]], A_STONE.darkened(0.2), 7)
	b.limb([Vector3(0, 0.3, 0), Vector3(0, 1.9, 0), Vector3(0, 2.4, 0.18), Vector3(0, 2.5, 0.5), Vector3(0, 2.3, 0.72)], 0.075, 0.05, A_BRONZE, false, 5)
	b.ball(Vector3(0, 1.95, 0.74), Vector3(0.44, 0.5, 0.44), Color(A_LAMP, 0.8), true)
	b.cone(Vector3(0, 2.26, 0.74), 0.3, 0.22, A_GOLD)
	b.cyl(Vector3(0, 1.68, 0.74), 0.13, 0.1, A_GOLD, Vector3.ZERO, 6)


static func _lure_lamp(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.1, 0), Vector3(1.5, 0.7, 1.3), A_DARK)
	b.limb(_smooth([Vector3(0, 0.2, 0), Vector3(0.1, 1.6, -0.3), Vector3(0, 2.7, 0.1), Vector3(0, 2.7, 0.9), Vector3(0, 2.1, 1.3)], 2), 0.17, 0.05, A_VIOLET.darkened(0.45), false, 6)
	b.ball(Vector3(0, 1.85, 1.35), Vector3(0.5, 0.6, 0.5), Color("e8ff8a", 0.5), true)
	for i in 4:
		b.leaf(Vector3(0, 0.3 + 0.35 * i, -0.1 - 0.06 * i), 0.55, 0.9 - 0.1 * i, A_VIOLET.darkened(0.25), Vector3(-30, 180 + (24 if i % 2 == 0 else -24), 0))


static func _temple_stump(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.18, 0), Vector3(1.7, 0.36, 1.7), A_STONE.darkened(0.15))
	_lathe(b, _at(Vector3(0, 0.36, 0)), [[0.68, 0.0], [0.72, 0.14], [0.55, 0.24], [0.5, 1.5]], A_STONE, 9)
	b.cone(Vector3(0.05, 2.08, 0), 0.5, 0.5, A_STONE.lightened(0.08), Vector3(0, 0, 12))
	b.cyl(Vector3(1.5, 0.42, 0.7), 0.44, 1.9, A_STONE.darkened(0.08), Vector3(90, 35, 0), 9)
	b.ring(Vector3(0, 1.45, 0), 0.54, 0.09, A_GOLD)


static func _dark_arm(b: DecorKit.Brush) -> void:
	var run := _smooth([Vector3(0, -0.2, 0), Vector3(0.1, 0.9, -0.35), Vector3(-0.1, 1.9, 0.0), Vector3(0.05, 2.35, 0.8), Vector3(0.3, 1.8, 1.25), Vector3(0.45, 1.5, 0.85)], 3)
	var radii: Array = []
	for i in run.size():
		radii.append(lerpf(0.4, 0.06, float(i) / (run.size() - 1)))
	_tube(b, run, radii, Color("5a3f8c"), 7, 1)
	_tube(b, run, radii, Color("6f52a6"), 7, 2)
	for i in 5:
		var p: Vector3 = run[2 + i * 2]
		b.ball(p + Vector3(0, 0, float(radii[2 + i * 2]) * 0.85), Vector3.ONE * (0.2 - 0.02 * i), Color("e58cff", 0.6), true)
	b.rock(Vector3(0, 0.02, 0), Vector3(1.4, 0.5, 1.3), A_DARK)


static func _mer_camp(b: DecorKit.Brush) -> void:
	_shell(b, Transform3D(Basis.from_euler(Vector3(-1.2, 0, 0)).scaled(Vector3(2.1, 1.6, 2.1)), Vector3(0, 0.05, -0.5)), A_TEAL.lightened(0.12), A_PEARL.lerp(A_TEAL, 0.35))
	b.cyl(Vector3(0, 0.12, 0.25), 0.75, 0.16, A_DARK, Vector3.ZERO, 9)
	b.ball(Vector3(0, 0.4, 0.25), Vector3(0.5, 0.5, 0.5), Color(A_TIDE, 0.6), true)
	for s in [-1.0, 1.0]:
		var top := Vector3(s * 0.5, 2.4, 0.1)
		b.limb([Vector3(s * 1.7, 0, 0.3), top], 0.05, 0.05, A_BRONZE, false, 5)
		for i in 3:
			b.crystal(top + Vector3((i - 1) * 0.2 - s * 0.05, -0.05, 0), 0.07, 0.62 if i == 1 else 0.48, A_GOLD, Vector3(0, 0, s * 27))
		b.box(top - Vector3(0, 0.08, 0), Vector3(0.5, 0.08, 0.08), A_GOLD, Vector3(0, 0, s * 27))


static func _fang(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.05, -0.1), Vector3(1.3, 0.55, 1.2), A_DARK)
	_tube(b, _smooth([Vector3(0, 0, -0.1), Vector3(0, 1.1, -0.35), Vector3(0, 2.0, -0.1), Vector3(0, 2.6, 0.5)], 2), [0.42, 0.39, 0.34, 0.28, 0.2, 0.12, 0.02], Color("e9dfc6"), 7)
	b.ring(Vector3(0, 0.42, -0.2), 0.42, 0.1, Color("c2b492"), Vector3(-14, 0, 0))


static func _jellyfish(b: DecorKit.Brush) -> void:
	b.shape("dome", Vector3(0, 0, 0), Vector3(1.5, 1.1, 1.5), Color("f4f4ff"))
	b.shape("dome", Vector3(0, -0.02, 0), Vector3(1.05, 0.62, 1.05), Color(1, 1, 1, 0.6), Vector3.ZERO, true)
	for i in 8:
		var a := TAU * i / 8.0
		b.ball(Vector3(cos(a) * 0.72, 0.02, sin(a) * 0.72), Vector3(0.28, 0.2, 0.28), Color(1, 1, 1, 0.7), true)
		var o := Vector3(cos(a), 0, sin(a))
		b.limb([o * 0.62, o * 0.72 + Vector3(0, -0.8, 0), o * 0.5 + Vector3(0, -1.5, 0), o * 0.62 + Vector3(0, -2.2 - 0.4 * (i % 2), 0)], 0.05, 0.015, Color("d8d8ee"), false, 3)
	for i in 3:
		var a := TAU * i / 3.0
		b.limb([Vector3(cos(a) * 0.15, 0, sin(a) * 0.15), Vector3(cos(a) * 0.34, -0.7, sin(a) * 0.34), Vector3(cos(a + 1.0) * 0.2, -1.5, sin(a + 1.0) * 0.2)], 0.15, 0.03, Color("ffffff"), false, 5)


static func _fan_coral(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.05, 0), Vector3(1.0, 0.45, 0.8), Color("8a94a0"))
	for i in 5:
		var t := deg_to_rad(-52.0 + 26.0 * i)
		var tip := Vector3(sin(t) * 1.25, 0.25 + cos(t) * 1.55, 0.05 * (i % 2))
		var mid := Vector3(sin(t) * 0.5, 0.2 + cos(t) * 0.8, 0)
		b.limb([Vector3(0, 0.1, 0), mid, tip], 0.12, 0.05, Color("f2f2f2"), false, 5)
		for s in [-1.0, 1.0]:
			var q := mid.lerp(tip, 0.35)
			b.limb([q, q + Vector3(sin(t + s * 0.6), cos(t + s * 0.6), 0) * 0.55], 0.06, 0.03, Color("ffffff"), false, 4)


static func _table_coral(b: DecorKit.Brush) -> void:
	for i in 3:
		var c := Vector3(0.35 * sin(i * 2.4), 0, 0.35 * cos(i * 2.4)) * float(i)
		var y := 0.95 - 0.3 * i
		_lathe(b, _at(c), [[0.24, 0.0], [0.13, y * 0.6], [0.75 - 0.1 * i, y], [0.8 - 0.1 * i, y + 0.08], [0.0, y + 0.03]], Color("ffffff").darkened(0.08 * i), 9)


static func _tube_coral(b: DecorKit.Brush) -> void:
	for i in 6:
		var d := Vector2.from_angle(i * 1.05) * (0.34 if i > 0 else 0.0)
		var h := 1.25 if i == 0 else 0.55 + 0.16 * ((i * 3) % 4)
		_lathe(b, _at(Vector3(d.x, 0, d.y)), [[0.15, 0.0], [0.17, h * 0.7], [0.23, h], [0.15, h + 0.02]], Color("ffffff").darkened(0.05 * (i % 3)), 7)
		b.cyl(Vector3(d.x, h, d.y), 0.15, 0.03, Color("5a3a5a"), Vector3.ZERO, 6)


# ---------------------------------------------------------------------------
# Sky dragon isle: the great stone dragon that holds the isle in its coils
# ---------------------------------------------------------------------------

const D_JADE := Color("46b894")
const D_DEEP := Color("2b8674")
const D_PALE := Color("b4e2d0")
const D_GOLD := Color("eeb848")
const D_IVORY := Color("f6ecd8")
const D_RED := Color("d4492f")
const D_LAMP := Color("ffe2a0")
const D_ROCK := Color("a89a88")
const D_PINE := Color("2f8a66")
const D_BARK := Color("7a5340")
const D_PEACH := Color("ffb3c4")
const D_VIOLET := Color("9d86e0")


static func _dragon_isle(k: DecorKit) -> void:
	var info := SkyIsleArt.layout()
	var camps: Array = info.camp_positions
	for pond in SkyIsleArt.PONDS:
		k.claim(pond.x, pond.y, 5.4)
	for path in SkyIsleArt.streams():
		for i in path.size() - 1:
			for t in 5:
				var p: Vector2 = path[i].lerp(path[i + 1], t / 4.0)
				k.claim(p.x, p.y, 2.0)
	for bay in SkyIsleArt.BAYS:
		k.claim(cos(bay[0]) * 54.0, sin(bay[0]) * 54.0, 9.5)
	k.site("DragonInlay", Vector3.ZERO, 0.0, _dragon_inlay.bind(info), 0.0)
	await k.pace()
	k.site("WorldDragon", Vector3.ZERO, 0.0, _world_dragon, 0.0)
	await k.pace()
	for c in [Vector3(-30, 13, 4.6), Vector3(-12, 10, 5.0), Vector3(8, 4, 4.6), Vector3(30, -14, 15.0), Vector3(-44, 22, 6.6)]:
		k.claim(c.x, c.y, c.z)
	k.scatter("JadeLantern", _jade_lantern, _places(k, _beside(k, info.paths, 6.6, 3.9, 0.6)), [], 0.0, 400.0)
	k.site("PrayerFlags", Vector3.ZERO, 0.0, _prayer_flags.bind(k, info.paths), 0.0)
	await k.pace()
	# The camps: the whelps' wind wheels, the drakes' scale stones, the wyrmlings' gold,
	# the kirin's peach blossoms, the storm wyverns' rods, incense for the dead dragon.
	k.scatter("WindWheel", _wind_wheel, _places(k, _round(k, camps[0], 9, 12.2, 0.8, 0.4)), [], 50.0, 400.0)
	k.scatter("ScaleStone", _scale_stone, _places(k, _round(k, camps[1], 9, 12.2, 0.9, 0.4), 0.85, 1.2), [], 50.0, 400.0)
	k.scatter("GoldHoard", _gold_hoard, _places(k, _round(k, camps[2], 8, 12.4, 1.1, 0.5), 0.9, 1.25), [], 50.0, 400.0)
	k.scatter("CloudBloom", _cloud_bloom, _places(k, _round(k, camps[3], 10, 12.0, 1.0, 0.3), 0.85, 1.25), [], 50.0, 400.0)
	k.scatter("StormRod", _storm_rod, _places(k, _round(k, camps[4], 8, 12.2, 0.8, 0.5)), [], 50.0, 400.0)
	k.scatter("BoneCenser", _bone_censer, _places(k, _round(k, camps[5], 9, 12.4, 0.8, 0.3)), [], 50.0, 400.0)
	await k.pace()
	# Dwarf pines on their rocks, in twos and threes.
	var pines: Array[Transform3D] = []
	for p in k.spots(k.n(13, 5), 2.2, 8.0, 50.0):
		for i in 2 + k.rng.randi() % 2:
			var off := Vector2.from_angle(TAU * i / 3.0 + p.x) * (1.5 if i > 0 else 0.2)
			pines.append(k.put(p + Vector3(off.x, 0, off.y), (1.25 if i == 0 else 0.75) * k.rng.randf_range(0.85, 1.1)))
	k.scatter("RockPine", _rock_pine, pines, [], 60.0, 400.0)
	if k.q > 0:
		k.site("CloudFalls", Vector3.ZERO, 0.0, _cloud_falls, 0.0)


## Dragon scales over the ground: rows of round-ended tiles, each row over the last.
static func _scale_rings(b: DecorKit.Brush, c: Vector2, r_out: float, rows: int, deep: float, w: float, tones: Array, y := 0.05) -> void:
	var f := Flat.new()
	for i in rows:
		var r := r_out - deep * 0.72 * i
		var count := int(round(TAU * r / w))
		for s in count:
			var d := Vector2.from_angle(TAU * (float(s) + 0.5 * (i % 2)) / count)
			var side := d.orthogonal() * w * 0.5
			var o := c + d * (r - deep)
			f.poly([o - side, o - side * 0.98 + d * deep * 0.5, o - side * 0.6 + d * deep * 0.86, o + d * deep, o + side * 0.6 + d * deep * 0.86, o + side * 0.98 + d * deep * 0.5, o + side], y + 0.005 * i)
		f.lay(b, tones[i % tones.size()])


static func _dragon_inlay(b: DecorKit.Brush, info: Dictionary) -> void:
	var boss := Vector2(info.boss_pos.x, info.boss_pos.z)
	var hearts := [Vector2(-30, 13), Vector2(-12, 10), Vector2(8, 4)]
	var holes: Array = [Vector3(boss.x, boss.y, 14.6), Vector3(info.spawn.x, info.spawn.z, 6.3)]
	for h in hearts:
		holes.append(Vector3(h.x, h.y, 4.2))
	for camp in info.camp_positions:
		holes.append(Vector3(camp.x, camp.y, 10.2))
	_edges(b, info.paths, holes, 2.75, 0.3, 0.07, D_GOLD)
	_edges(b, info.paths, holes, 3.1, 0.36, 0.065, D_DEEP)
	var f := Flat.new()
	for h in hearts:
		f.disc(h, 4.1, 0.07, 32)
		f.lay(b, D_DEEP)
		_scale_rings(b, h, 4.0, 4, 1.1, 1.0, [D_JADE.darkened(0.1), D_JADE, D_PALE.darkened(0.08), D_PALE], 0.075)
		f.disc(h, 1.05, 0.1, 20)
		f.band(h, 4.1, 0.24, 0.1)
		f.lay(b, D_GOLD)
	# Round the court two dragons chase each other's pearl between the rings of tiles.
	for s in 2:
		var hide := D_DEEP if s == 0 else D_RED.darkened(0.06)
		var run: Array = []
		var n := 44
		for i in n + 1:
			var t := float(i) / n
			run.append(boss + Vector2.from_angle(PI * s + 0.1 + t * 2.62) * (7.0 + 0.95 * sin(t * TAU * 2.0)))
		var wide := func(i: int) -> float: return 1.7 * sin(PI * minf(0.3 + 0.7 * i / float(n), 1.0)) + 0.06
		for i in range(2, n - 3, 2):
			var side := Flat._side(run, i)
			var w: float = wide.call(i)
			f.petal((run[i] as Vector2) + side * w * 0.3, (side + ((run[i + 1] - run[i]) as Vector2).normalized() * 0.8).normalized(), w * 0.75, w * 0.45, 0.094)
			f.petal((run[i] as Vector2) - side * w * 0.3, (-side + ((run[i + 1] - run[i]) as Vector2).normalized() * 0.8).normalized(), w * 0.6, w * 0.36, 0.094)
		f.lay(b, D_GOLD)
		for i in n:
			f.line([run[i], run[i + 1]], wide.call(i), 0.097)
		f.lay(b, hide)
		for i in range(0, n - 1):
			var d: Vector2 = ((run[i + 1] - run[i]) as Vector2).normalized()
			for e in [-0.27, 0.27]:
				f.petal((run[i] as Vector2) + d.orthogonal() * float(wide.call(i)) * e, d, 0.52, float(wide.call(i)) * 0.42, 0.1)
		f.lay(b, hide.lightened(0.28))
		var d: Vector2 = ((run[0] as Vector2) - (run[2] as Vector2)).normalized()
		var head: Vector2 = run[0]
		for turn in [-0.95, -0.55, 0.55, 0.95]:
			f.petal(head + d * 0.3, (-d).rotated(turn), 2.3, 0.6, 0.101)
		f.petal(head + d * 0.6, d.rotated(0.75), 1.7, 0.22, 0.101)
		f.petal(head + d * 0.6, d.rotated(-0.75), 1.7, 0.22, 0.101)
		f.disc(head + d * 3.3, 0.55, 0.101, 14)
		f.lay(b, D_GOLD.lightened(0.05))
		f.petal(head - d * 0.7, d, 2.7, 1.9, 0.104)
		f.lay(b, hide)
		f.petal(head + d * 0.5, d, 1.3, 0.8, 0.107)
		f.lay(b, hide.lightened(0.35))
		for e in [-0.38, 0.38]:
			f.disc(head + d * 0.45 + d.orthogonal() * e, 0.19, 0.108, 10)
		f.lay(b, Color("fff2b0"))
	# Round the camps a ring of scales in the camp's own colour.
	var tones := [Color("a8d4ea"), D_JADE, D_GOLD, D_PEACH, D_VIOLET, Color("e9dcc0")]
	for i in info.camp_positions.size():
		var c: Vector2 = info.camp_positions[i]
		_scale_rings(b, c, 10.1, 2, 0.9, 1.05, [(tones[i] as Color).darkened(0.14), tones[i]], 0.05)
		f.band(c, 10.2, 0.16, 0.068)
		f.lay(b, D_GOLD)


## A dragon's head at the brush's origin, looking along +z, `s` the size of its skull.
static func _dragon_head(b: DecorKit.Brush, at: Transform3D, hide: Color, pale: Color, gold: Color, eyes: Color) -> void:
	var before := b.xform
	b.xform = before * at
	b.ball(Vector3(0, 0.1, 0), Vector3(1.7, 1.5, 2.0), hide)
	b.box(Vector3(0, 0.12, 1.25), Vector3(1.05, 0.62, 1.5), hide, Vector3(6, 0, 0))
	b.ball(Vector3(0, 0.3, 1.95), Vector3(1.15, 0.66, 0.7), hide.lightened(0.08))
	b.box(Vector3(0, -0.46, 1.0), Vector3(0.9, 0.24, 1.7), pale, Vector3(16, 0, 0))
	b.box(Vector3(0, -0.2, 1.1), Vector3(0.8, 0.12, 1.5), Color("a83a34"), Vector3(10, 0, 0))
	for s in [-1.0, 1.0]:
		b.ball(Vector3(s * 0.55, 0.62, 0.62), Vector3(0.62, 0.4, 0.8), gold)
		b.ball(Vector3(s * 0.62, 0.42, 0.82), Vector3(0.36, 0.34, 0.4), eyes, true)
		b.ball(Vector3(s * 0.32, 0.52, 2.16), Vector3(0.28, 0.24, 0.26), gold)
		for i in 3:
			b.cone(Vector3(s * 0.42, -0.24, 1.75 - 0.42 * i), 0.1, 0.42, Color("fff7e4"), Vector3(180, 0, 0))
			b.cone(Vector3(s * 0.38, -0.2, 1.55 - 0.42 * i), 0.08, 0.32, Color("fff7e4"))
		b.limb([Vector3(s * 0.45, 0.7, -0.1), Vector3(s * 0.75, 1.5, -0.8), Vector3(s * 0.7, 2.0, -1.7), Vector3(s * 0.95, 2.7, -2.2)], 0.2, 0.05, gold)
		b.limb([Vector3(s * 0.68, 1.5, -0.9), Vector3(s * 1.15, 2.0, -0.9), Vector3(s * 1.3, 2.5, -1.2)], 0.12, 0.04, gold)
		b.limb([Vector3(s * 0.5, 0.2, 2.1), Vector3(s * 1.3, 0.6, 2.7), Vector3(s * 2.0, -0.1, 2.5), Vector3(s * 2.7, 0.5, 1.8)], 0.1, 0.03, gold)
		for i in 5:
			b.leaf(Vector3(s * (0.55 + 0.05 * i), 0.55 - 0.32 * i, -0.4), 0.75, 2.1 - 0.16 * i, gold.lerp(D_IVORY, 0.12 * i), Vector3(-18 + 12 * i, 180 - s * (34 + 7 * i), 0))
		b.leaf(Vector3(s * 0.7, 0.35, 0.0), 0.6, 1.2, hide.lightened(0.15), Vector3(-10, s * 115, 0))
	for i in 3:
		b.limb([Vector3((i - 1) * 0.25, -0.55, 1.6), Vector3((i - 1) * 0.35, -1.3, 1.5), Vector3((i - 1) * 0.5, -2.0, 1.0)], 0.15, 0.03, D_IVORY)
	b.xform = before


## The world dragon: it winds once round the isle, under the rim and over it, and rears its
## head beside the shrine with the sun pearl before its jaws.
static func _world_dragon(b: DecorKit.Brush) -> void:
	var knots: Array = []
	var way := [[-1.28, 71, 33], [-1.22, 77, 36], [-1.33, 84, 30], [-1.5, 86, 17], [-1.72, 80, 5], [-1.98, 75, -5], [-2.25, 78, 1], [-2.5, 82, 12], [-2.75, 80, 14],
		[-3.0, 76, 4], [-3.25, 75, -8], [-3.55, 80, -7], [-3.85, 84, 5], [-4.1, 82, 10], [-4.35, 77, 2], [-4.6, 76, -9], [-4.9, 80, -8], [-5.2, 84, 3], [-5.42, 83, 9], [-5.65, 78, 4], [-5.85, 80, -5], [-6.05, 88, -6]]
	for w in way:
		knots.append(Vector3(cos(w[0]) * float(w[1]), w[2], sin(w[0]) * float(w[1])))
	var run := _smooth(knots, 6)
	var radii: Array = []
	var n := run.size()
	for i in n:
		var t := float(i) / (n - 1)
		radii.append(3.5 * (0.62 + 0.38 * smoothstep(0.0, 0.14, t)) * (1.0 - 0.92 * smoothstep(0.55, 1.0, t)))
	var stone := Color("349a7e")
	_tube(b, run, radii, stone, 9, 1, false, 0.08)
	_tube(b, run, radii, stone.darkened(0.22), 9, 2, false, 0.08)
	# The belly plates, the gold crest along the back, and gold rings on the thick of him.
	var belly: Array = []
	var small: Array = []
	for i in n:
		belly.append((run[i] as Vector3) - Vector3(0, float(radii[i]) * 0.3, 0))
		small.append(float(radii[i]) * 0.86)
	_tube(b, belly, small, D_IVORY.darkened(0.04), 8, 1, false, 0.05)
	for i in range(5, n - 4, 2):
		var ahead: Vector3 = (run[i + 1] - run[i - 1]).normalized()
		var r: float = radii[i]
		var side := ahead.cross(Vector3.UP).normalized()
		var up := side.cross(ahead)
		b.add(DecorKit.shape_arrays("crystal"), Transform3D(Basis(side * r * 0.4, (up * 0.9 - ahead * -0.55).normalized() * r * 1.25, ahead * r * 0.85), run[i] + up * r * 1.25), D_GOLD, false, Callable(), NONE)
	for i in range(14, n - 30, 15):
		var ahead: Vector3 = (run[i + 1] - run[i - 1]).normalized()
		var r: float = float(radii[i]) * 1.09
		b.add(DecorKit.shape_arrays("ring14"), Transform3D(Basis(Quaternion(Vector3.UP, ahead)).scaled(Vector3.ONE * r * 2.0), run[i]), D_GOLD, false, Callable(), NONE)
	# Claws that grip the rim where the coils come up.
	for i in [50, 78]:
		var p: Vector3 = run[i]
		var inward := Vector3(-p.x, 0, -p.z).normalized()
		var hand := Vector3(p.x, 0, p.z) + inward * 16.0 + Vector3(0, 0.6, 0)
		_tube(b, _smooth([p, p.lerp(hand, 0.45) + Vector3(0, 5.0, 0), hand], 3), [1.9, 1.8, 1.6, 1.5, 1.3, 1.2, 1.1], stone.darkened(0.1), 7)
		for f in 4:
			var d := inward.rotated(Vector3.UP, (f - 1.5) * 0.5)
			b.limb([hand, hand + d * 1.8 + Vector3(0, 0.7, 0), hand + d * 3.0 + Vector3(0, -0.7, 0)], 0.6, 0.12, D_GOLD if f % 2 == 0 else D_GOLD.darkened(0.12))
	var look := (Vector3(-6, -4, 4) - (run[0] as Vector3)).normalized()
	_dragon_head(b, Transform3D(Basis.looking_at(-look).scaled(Vector3.ONE * 5.2), (run[0] as Vector3) + look * 0.8), stone, D_IVORY, D_GOLD, Color("ffe98a", 0.8))
	var pearl: Vector3 = (run[0] as Vector3) + look * 19.0 + Vector3(0, 1.5, 0)
	b.ball(pearl, Vector3.ONE * 5.6, Color("fff0c0", 0.8), true)
	for i in 6:
		var a := TAU * i / 6.0
		b.crystal(pearl + Vector3(cos(a), sin(a), 0) * 3.2, 0.45, 2.8, D_GOLD, Vector3(0, 0, rad_to_deg(a) - 90))


static func _jade_lantern(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[0.5, 0.0], [0.5, 0.16], [0.24, 0.26], [0.17, 0.4], [0.17, 0.95], [0.46, 1.1], [0.46, 1.2], [0.0, 1.21]], D_IVORY.darkened(0.08), 6)
	b.crystal(Vector3(0, 1.18, 0), 0.24, 0.62, Color(D_LAMP, 0.75), Vector3.ZERO, true)
	for i in 3:
		var a := TAU * i / 3.0
		b.box(Vector3(cos(a) * 0.34, 1.44, sin(a) * 0.34), Vector3(0.08, 0.5, 0.08), D_JADE)
	_lathe(b, _at(Vector3(0, 1.68, 0)), [[0.72, 0.0], [0.4, 0.2], [0.14, 0.4], [0.0, 0.62]], D_JADE, 6)
	b.cyl(Vector3(0, 1.67, 0), 0.6, 0.05, D_GOLD, Vector3.ZERO, 6)


## Lines of little flags over the ways, high enough to walk under.
static func _prayer_flags(b: DecorKit.Brush, k: DecorKit, paths: Array) -> void:
	var tones := [D_RED, D_GOLD, D_IVORY, D_JADE, Color("6fb4e4")]
	var spans := []
	for s in [[Vector2(-21, 11.5), 0], [Vector2(-1, 7.3), 0], [Vector2(15, 13), 4], [Vector2(-6, -21), 5], [Vector2(-33, 2.5), 3]]:
		var run: PackedVector2Array = paths[s[1]]
		var c: Vector2 = s[0]
		var best := Vector2.RIGHT
		var d0 := INF
		for i in run.size() - 1:
			var d := StarRegionArt._path_distance(c, [PackedVector2Array([run[i], run[i + 1]])])
			if d < d0:
				d0 = d
				best = (run[i + 1] - run[i]).normalized()
		spans.append([c, best.orthogonal()])
	for m in spans.size():
		var c: Vector2 = spans[m][0]
		var side: Vector2 = spans[m][1]
		var ends: Array[Vector3] = []
		for s in [-1.0, 1.0]:
			var p: Vector2 = c + side * 5.0 * s
			ends.append(Vector3(p.x, 5.0, p.y))
			b.cyl(Vector3(p.x, 0.2, p.y), 0.42, 0.4, D_IVORY.darkened(0.1), Vector3.ZERO, 6)
			b.cyl(Vector3(p.x, 2.6, p.y), 0.11, 5.2, D_RED, Vector3.ZERO, 6)
			b.cyl(Vector3(p.x, 0.75, p.y), 0.16, 0.2, D_GOLD, Vector3.ZERO, 6)
			b.cyl(Vector3(p.x, 4.5, p.y), 0.16, 0.2, D_GOLD, Vector3.ZERO, 6)
			b.crystal(Vector3(p.x, 5.15, p.y), 0.16, 0.55, D_GOLD)
			k.claim(p.x, p.y, 0.8)
		var yaw := rad_to_deg(atan2(-(ends[1] - ends[0]).z, (ends[1] - ends[0]).x))
		var last := ends[0]
		for i in 11:
			var t := (i + 1) / 11.0
			var at := ends[0].lerp(ends[1], t) - Vector3(0, sin(t * PI) * 0.8, 0)
			b.limb([last, at], 0.03, 0.03, D_GOLD, false, 3)
			var mid := (last + at) * 0.5
			b.cloth(mid - Vector3(0, 0.4, 0), Vector3(0.66, 0.74, 0.02), tones[(i + m) % 5], JapanKit.hanging_weight(mid.y, 0.8), Vector3(0, yaw, 0))
			last = at


static func _wind_wheel(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.1, 0), 0.35, 0.2, D_IVORY.darkened(0.1), Vector3.ZERO, 6)
	b.cyl(Vector3(0, 1.05, 0), 0.06, 2.0, D_RED, Vector3.ZERO, 5)
	for i in 6:
		b.leaf(Vector3(0, 2.05, 0.1), 0.42, 0.85, [Color("cdeaf6"), D_GOLD, D_PEACH][i % 3], Vector3(-90, 0, 0) if i == 0 else Vector3(-90 + i * 60, 90, 90))
	b.ball(Vector3(0, 2.05, 0.14), Vector3(0.24, 0.24, 0.2), D_GOLD)
	for i in 2:
		b.ball(Vector3(0.7 - i * 1.3, 0.2, 0.35 - 0.6 * i), Vector3(1.1, 0.45, 0.8), Color("fff8ec"))


static func _scale_stone(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.35, 0), Vector3(1.9, 1.1, 1.5), D_ROCK)
	for i in 3:
		for j in 3 - i:
			b.shape("dome", Vector3((j - (2 - i) * 0.5) * 0.52, 0.55 + 0.42 * i, 0.42 - 0.2 * i), Vector3(0.62, 0.3, 0.8), D_JADE.lerp(D_PALE, 0.3 * i), Vector3(72, 0, 0))
	b.crystal(Vector3(-0.6, 0.6, -0.2), 0.24, 1.5, D_JADE, Vector3(8, 0, 14))
	b.crystal(Vector3(0.65, 0.5, -0.25), 0.18, 1.1, D_PALE, Vector3(-6, 0, -18))


static func _gold_hoard(b: DecorKit.Brush) -> void:
	b.shape("dome", Vector3(0, 0, 0), Vector3(2.0, 0.8, 1.7), D_GOLD.darkened(0.1))
	for i in 7:
		var a := i * 0.9
		b.cyl(Vector3(cos(a) * 0.85, 0.12 + 0.12 * (i % 3), sin(a) * 0.75), 0.22, 0.07, D_GOLD.lightened(0.15), Vector3(14 * (i % 3), i * 40, 10), 7)
	_lathe(b, Transform3D(Basis.from_euler(Vector3(0.3, 0, 0.5)), Vector3(0.45, 0.35, 0.2)), [[0.1, 0.0], [0.34, 0.2], [0.36, 0.46], [0.16, 0.66], [0.24, 0.78]], D_JADE, 8)
	b.crystal(Vector3(-0.35, 0.42, 0.2), 0.17, 0.44, Color("ff7a86", 0.8), Vector3(12, 0, 16), true)
	b.crystal(Vector3(-0.1, 0.42, -0.4), 0.15, 0.4, Color("8ae0ff", 0.8), Vector3(-12, 0, 6), true)


static func _cloud_bloom(b: DecorKit.Brush) -> void:
	for i in 3:
		var a := i * 2.2
		b.ball(Vector3(cos(a) * 0.55, 0.16, sin(a) * 0.4), Vector3(1.3 - 0.2 * i, 0.5, 0.95), Color("fffaf0"))
	for i in 4:
		var d := Vector2.from_angle(i * 1.7) * 0.5
		b.limb([Vector3(d.x * 0.6, 0.1, d.y * 0.6), Vector3(d.x, 0.75 + 0.12 * i, d.y)], 0.04, 0.03, D_PINE, false, 4)
		b.add(_whorl(6, 14.0, 58.0, 0.72), _at(Vector3(d.x, 0.75 + 0.12 * i, d.y), i, 0.36), D_PEACH if i % 2 == 0 else Color("fff1b8"), false, Callable(), NONE)
		b.ball(Vector3(d.x, 0.82 + 0.12 * i, d.y), Vector3.ONE * 0.14, D_GOLD)


static func _storm_rod(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.15, 0), Vector3(1.3, 0.7, 1.2), Color("7c7488"))
	b.limb([Vector3(0, 0.2, 0), Vector3(0.05, 2.1, 0)], 0.1, 0.05, D_GOLD.darkened(0.2), false, 5)
	for i in 3:
		b.ring(Vector3(0.03, 1.0 + 0.36 * i, 0), 0.3 - 0.06 * i, 0.06, D_GOLD)
	b.crystal(Vector3(0.05, 2.0, 0), 0.18, 0.62, Color("c9b0ff", 0.4), Vector3.ZERO, true)
	b.crystal(Vector3(0.4, 0.3, 0.25), 0.2, 0.85, D_VIOLET, Vector3(12, 0, -20))
	b.crystal(Vector3(-0.4, 0.3, 0.1), 0.16, 0.6, D_VIOLET.lightened(0.15), Vector3(0, 0, 24))


static func _bone_censer(b: DecorKit.Brush) -> void:
	for i in 3:
		var a := TAU * i / 3.0
		b.limb([Vector3(cos(a) * 0.5, 0, sin(a) * 0.5), Vector3(cos(a) * 0.42, 0.5, sin(a) * 0.42)], 0.08, 0.1, D_GOLD.darkened(0.2), false, 5)
	_lathe(b, _at(Vector3(0, 0.42, 0)), [[0.2, 0.0], [0.5, 0.16], [0.54, 0.4], [0.44, 0.5], [0.52, 0.56]], D_GOLD, 9)
	b.cyl(Vector3(0, 0.92, 0), 0.42, 0.05, Color("ff9a5a", 0.4), Vector3.ZERO, 8)
	for i in 3:
		b.limb([Vector3((i - 1) * 0.14, 0.9, 0), Vector3((i - 1) * 0.2, 1.7, 0.02)], 0.03, 0.02, D_RED, false, 4)
		b.ball(Vector3((i - 1) * 0.2, 1.72, 0.02), Vector3.ONE * 0.1, Color("ffb060", 0.4), true)
	b.limb([Vector3(-0.75, 0, -0.2), Vector3(-1.0, 0.8, -0.2), Vector3(-0.7, 1.5, -0.2)], 0.14, 0.03, Color("f3e9d0"), false, 5)
	b.limb([Vector3(0.75, 0, -0.2), Vector3(1.0, 0.8, -0.2), Vector3(0.7, 1.5, -0.2)], 0.14, 0.03, Color("f3e9d0"), false, 5)


static func _rock_pine(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.3, 0), Vector3(1.8, 1.0, 1.4), D_ROCK)
	b.rock(Vector3(0.7, 0.12, 0.45), Vector3(0.9, 0.5, 0.8), D_ROCK.lightened(0.08))
	b.limb(_smooth([Vector3(-0.1, 0.5, 0), Vector3(-0.35, 1.0, 0.05), Vector3(0.1, 1.45, 0), Vector3(0.55, 1.75, 0.05)], 2), 0.17, 0.06, D_BARK, false, 6)
	b.limb([Vector3(-0.3, 0.95, 0), Vector3(-0.75, 1.3, 0.1)], 0.08, 0.05, D_BARK, false, 5)
	for pad in [[Vector3(-0.85, 1.35, 0.1), 0.95], [Vector3(0.05, 1.62, -0.25), 0.9], [Vector3(0.7, 1.85, 0.05), 1.15], [Vector3(0.45, 1.3, 0.35), 0.75]]:
		var w: float = pad[1]
		b.shape("dome", pad[0], Vector3(w, w * 0.42, w * 0.86), D_PINE.lightened(0.06 * w), Vector3(0, w * 90, 0))
		b.shape("dome", (pad[0] as Vector3) + Vector3(0, 0.12, 0), Vector3(w * 0.62, w * 0.4, w * 0.56), D_PINE.lightened(0.2), Vector3(0, w * 140, 0))


## Cloud pouring over the rim in long white falls, between the bays.
static func _cloud_falls(b: DecorKit.Brush) -> void:
	for a in [0.72, 1.42, 2.35, 4.35, 5.0]:
		if SkyIsleArt._in_bay(a, 0.06):
			continue
		var out := Vector3(cos(a), 0, sin(a))
		var across := Vector3(-out.z, 0, out.x)
		var r := SkyIsleArt.edge(a)
		for i in 3:
			var w := 5.5 - 1.3 * i
			var p := out * (r - 1.5 + 0.7 * i) + across * ((i - 1) * 2.6)
			b.flow([p + Vector3(0, 0.35, 0), p + out * 2.6 + Vector3(0, 0.1, 0), p + out * 4.2 + Vector3(0, -4, 0), p + out * 5.0 + Vector3(0, -14 - 6 * i, 0), p + out * 5.4 + Vector3(0, -26, 0)], w, Color("f4f7fb").darkened(0.04 * i), 0.28, across)
			b.ball(p + Vector3(0, 0.25, 0), Vector3(w * 1.05, 1.3, 3.0), Color("fffaf0"))


# ---------------------------------------------------------------------------
# Heaven realm: gates of the sky, a golden barge on the clouds, stars underfoot
# ---------------------------------------------------------------------------

const H_LAPIS := Color("3d6cc0")
const H_NIGHT := Color("284a90")
const H_GOLD := Color("e6ad3e")
const H_DEEP := Color("c08a2c")
const H_IVORY := Color("faf0dc")
const H_JADE := Color("35a481")
const H_ROSE := Color("f29ab4")
const H_LAMP := Color("ffe7a6")
const H_SKY := Color("a9d4f0")
const H_LILAC := Color("a493d6")


static func _heaven_realm(k: DecorKit) -> void:
	var info := HeavenRealmArt.layout()
	var camps: Array = info.camp_positions
	k.claim(-43, -10.5, 5.6)
	k.claim(6.4, 43.4, 2.0)
	k.site("StarInlay", Vector3.ZERO, 0.0, _star_inlay.bind(info), 0.0)
	await k.pace()
	# Past the rim: a gate of the sky to the east and to the west, the barge of the gods
	# sailing the clouds, chedis beside the hall, bridges of light to the floating isles.
	k.scatter("SkyGate", _sky_gate, [_at(Vector3(94, -5, 2), -PI * 0.5), _at(Vector3(-94, -5, 2), PI * 0.5)] as Array[Transform3D], [], 0.0, 90.0)
	await k.pace()
	k.site("GoldenBarge", Vector3(-66, 1.0, -62), 0.95, _golden_barge, 0.0)
	await k.pace()
	var towers: Array[Transform3D] = []
	for spot in [[-40, -5, -84, 1.0], [40, -5, -84, 1.0], [70, -6, 74, 0.8], [-74, -6, 70, 0.8]]:
		towers.append(k.put(Vector3(spot[0], spot[1], spot[2]), spot[3], 0.0))
	k.scatter("SkyChedi", func(b: DecorKit.Brush) -> void: _chedi(b, Vector3.ZERO, 40.0, H_GOLD, H_IVORY), towers, [], 0.0, 90.0)
	if k.q > 0:
		k.site("LightBridges", Vector3.ZERO, 0.0, _light_bridges, 0.0)
	await k.pace()
	var banks: Array[Transform3D] = []
	for spot in [[94, -8, 2, 1.5], [-94, -8, 2, 1.5], [-66, -5.5, -62, 1.7], [-40, -8, -84, 1.1], [40, -8, -84, 1.1], [70, -9, 74, 1.1], [-74, -9, 70, 1.1]]:
		for i in 3:
			var a := TAU * i / 3.0 + float(spot[0])
			banks.append(k.put(Vector3(float(spot[0]) + cos(a) * 9.0, spot[1], float(spot[2]) + sin(a) * 9.0), float(spot[3]) * k.rng.randf_range(0.85, 1.25)))
	for spot in k.rim(k.n(16, 7), 23.0):
		if spot.origin.z > -60.0:
			banks.append(k.put(spot.origin + Vector3(0, -5.5, 0), k.rng.randf_range(0.6, 1.0)))
	k.scatter("CloudBank", func(b: DecorKit.Brush) -> void:
		for c in [[0, 0, 0, 13, 6], [6.5, -0.6, 1.5, 9, 4.4], [-6.5, -0.4, -1, 10, 4.6], [1.5, 1.6, -2.5, 8, 5], [-3, -0.8, 4, 9, 3.6]]:
			b.ball(Vector3(c[0], c[1], c[2]), Vector3(c[3], c[4], float(c[3]) * 0.72), Color("fffaf2")), banks, [Color("ffffff"), Color("fff1e2"), Color("f3f1ff")], 0.0, 90.0)
	await k.pace()
	for c in [Vector3(0, -28, 15.0), Vector3(0, 8, 10.8), Vector3(0, 46, 7.0)]:
		k.claim(c.x, c.y, c.z)
	var founts: Array[Transform3D] = []
	for p in HeavenRealmArt.FOUNTAINS:
		if k.clear_at(p.x, p.y, 1.2):
			founts.append(_at(Vector3(p.x, 0, p.y)))
			k.claim(p.x, p.y, 3.0)
	k.scatter("Fountain", _fountain, founts, [], 70.0, 400.0)
	k.scatter("StarLamp", _star_lamp, _places(k, _beside(k, info.paths, 6.2, 4.2, 0.6)), [], 0.0, 400.0)
	await k.pace()
	# The camps: sky lanterns, moon stones, golden swans, the yaksha's clubs, the hermits'
	# scrolls and incense, the naga of the golden stair.
	var lit: Array[Transform3D] = []
	for spot in _round(k, camps[0], 11, 12.4, 0.5, 0.2):
		lit.append(k.put((spot[0] as Vector3) + Vector3(0, k.rng.randf_range(1.6, 3.6), 0), k.rng.randf_range(0.8, 1.2)))
	k.scatter("SkyLantern", _sky_lantern, lit, [], 50.0, 400.0)
	k.scatter("MoonStone", _moon_stone, _places(k, _round(k, camps[1], 8, 12.4, 0.9, 0.3), 0.9, 1.2), [], 50.0, 400.0)
	k.scatter("GoldenSwan", func(b: DecorKit.Brush) -> void:
		_lathe(b, _at(Vector3.ZERO), [[0.8, 0.0], [0.8, 0.16], [0.6, 0.24], [0.55, 0.4], [0.0, 0.41]], H_IVORY, 9)
		_swan(b, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.15), Vector3(0, 0.4, 0))),
		_places(k, _round(k, camps[2], 8, 12.4, 1.0, 0.3)), [], 50.0, 400.0)
	k.scatter("YakshaClub", _yaksha_club, _places(k, _round(k, camps[3], 9, 12.4, 0.8, 0.3)), [], 50.0, 400.0)
	k.scatter("HermitStand", _hermit_stand, _places(k, _round(k, camps[4], 8, 12.4, 0.9, 0.3)), [], 50.0, 400.0)
	k.scatter("NagaPost", _naga_post, _places(k, _round(k, camps[6], 9, 12.4, 0.9, 0.3)), [], 50.0, 400.0)


static func _star_inlay(b: DecorKit.Brush, info: Dictionary) -> void:
	var boss := Vector2(info.boss_pos.x, info.boss_pos.z)
	var spawn := Vector2(info.spawn.x, info.spawn.z)
	var heart := Vector2(0, 8)
	var holes: Array = [Vector3(boss.x, boss.y, 14.6), Vector3(spawn.x, spawn.y, 6.6)]
	for camp in info.camp_positions:
		holes.append(Vector3(camp.x, camp.y, 10.8))
	_edges(b, info.paths, holes, 3.0, 0.22, 0.075, H_GOLD)
	_edges(b, info.paths, holes, 3.36, 0.4, 0.07, H_LAPIS)
	var f := Flat.new()
	# The way of stars: a runner of lapis from the arrival to the court.
	var runs := [[Vector2(0, 39.2), Vector2(0, 19.2)], [Vector2(0, -3.0), Vector2(0, -13.2)]]
	for run in runs:
		f.line(run, 2.7, 0.075)
		f.lay(b, H_NIGHT)
		f.line(run, 0.16, 0.08, 1.24)
		f.line(run, 0.16, 0.08, -1.24)
		var steps := int((run[0] as Vector2).distance_to(run[1]) / 1.7)
		for i in steps:
			var p: Vector2 = (run[0] as Vector2).lerp(run[1], (i + 0.5) / steps)
			f.star(p + Vector2(0.62 * sin(i * 1.9), 0), 0.62 if i % 3 == 0 else 0.36, 0.085, PI * 0.5)
		f.lay(b, H_GOLD.lightened(0.1))
	# The heavens round the middle court, and round the lord's: constellations on lapis.
	for ring in [[heart, 6.3, 9.0, 9], [boss, 9.9, 13.6, 12]]:
		var c: Vector2 = ring[0]
		var r0: float = ring[1]
		var r1: float = ring[2]
		f.tiles(c, r0, r1, 1, 1.0, 0.08)
		f.lay(b, H_NIGHT)
		f.tiles(c, r0 + 0.3, r1 - 0.3, int(ring[3]), 0.9, 0.083)
		f.lay(b, H_LAPIS.darkened(0.12))
		f.band(c, r0, 0.2, 0.09)
		f.band(c, r1, 0.24, 0.09)
		var signs: int = ring[3]
		for s in signs:
			var last := Vector2.INF
			for i in 4:
				var a := TAU * (s + 0.16 + 0.22 * i) / signs
				var p := c + Vector2.from_angle(a) * lerpf(r0 + 0.8, r1 - 0.8, 0.5 + 0.5 * sin(s * 2.3 + i * 1.9))
				f.star(p, 0.5 if i % 2 == s % 2 else 0.32, 0.098, a)
				if last != Vector2.INF:
					f.line([last, p], 0.06, 0.09)
				last = p
		f.lay(b, Color("ffe08a"))
	f.star(boss, 9.0, 0.066, PI * 0.5, 8)
	f.lay(b, H_GOLD.lerp(H_IVORY, 0.35))
	# Each camp's own ring.
	for i in info.camp_positions.size():
		if i == 5:
			continue
		var c: Vector2 = info.camp_positions[i]
		var tone: Color = [H_GOLD, H_SKY, H_ROSE, H_JADE, H_LILAC, H_GOLD, H_DEEP.lightened(0.15)][i]
		match i:
			0, 2:
				f.petals(c, 7.4, 9.4, 24, 1.1, 0.06)
				f.lay(b, tone)
				f.petals(c, 7.6, 8.8, 24, 0.55, 0.066)
				f.lay(b, H_IVORY)
			1:
				for s in 16:
					var d := Vector2.from_angle(TAU * s / 16.0)
					f.disc(c + d * 8.3, 1.1, 0.06, 14)
				f.lay(b, tone)
				for s in 16:
					var d := Vector2.from_angle(TAU * s / 16.0)
					f.disc(c + d * 8.5, 0.62, 0.066, 12)
				f.lay(b, H_IVORY)
			3, 4:
				f.tiles(c, 7.6, 9.2, 28, 0.62, 0.06)
				f.lay(b, tone)
				f.tiles(c, 8.1, 8.7, 28, 0.3, 0.066)
				f.lay(b, H_GOLD)
			6: _scale_rings(b, c, 9.4, 3, 1.0, 1.1, [H_DEEP, H_GOLD, H_GOLD.lightened(0.25)], 0.055)
		f.star(c, 5.6, 0.056, PI * 0.5, 8)
		f.lay(b, tone.lerp(H_IVORY, 0.55))
		f.star(c, 3.2, 0.061, PI * 0.625, 8)
		f.lay(b, tone.lerp(H_IVORY, 0.2))
		f.disc(c, 0.9, 0.066, 16)
		f.lay(b, H_NIGHT)


## A gate of the sky, 40 metres tall, its two faces along z: four pillars wound with gold,
## three roofs, and the sun held in the middle of it.
static func _sky_gate(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 1.0, 0), Vector3(44, 2.0, 15), H_IVORY.darkened(0.08))
	b.box(Vector3(0, 2.2, 0), Vector3(41, 0.6, 13), H_GOLD)
	for x in [-16.5, -8.0, 8.0, 16.5]:
		var tall := 25.0 if absf(x) < 10.0 else 17.0
		_lathe(b, _at(Vector3(x, 2.4, 0)), [[2.4, 0.0], [2.4, 1.0], [1.7, 1.8], [1.45, 3.0], [1.35, tall - 2.0], [1.7, tall - 1.4], [2.1, tall - 0.4], [2.1, tall]], H_IVORY, 10)
		var run: Array = []
		for i in 25:
			var t := i / 24.0
			run.append(Vector3(x + cos(t * TAU * 2.5) * 1.6, 4.6 + t * (tall - 5.5), sin(t * TAU * 2.5) * 1.6))
		b.limb(run, 0.42, 0.24, H_GOLD, false, 5)
		_lathe(b, _at(Vector3(x, 3.6, 0)), [[1.95, 0.0], [1.95, 0.8]], H_JADE, 10)
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * 12.2, 18.0, 0), Vector3(11.0, 1.8, 2.6), H_LAPIS)
		b.box(Vector3(s * 12.2, 19.2, 0), Vector3(13.4, 0.7, 5.6), H_GOLD)
		b.roof(Vector3(s * 12.4, 21.4, 0), 16.0, 9.0, 3.8, H_JADE, 0.5)
		for e in [-1.0, 1.0]:
			b.limb([Vector3(s * 19.0, 19.7, e * 3.6), Vector3(s * 21.0, 20.4, e * 4.8), Vector3(s * 22.0, 22.6, e * 5.6)], 0.5, 0.08, H_GOLD, false, 5)
		b.crystal(Vector3(s * 12.4, 23.0, 0), 0.6, 3.4, H_GOLD)
	b.box(Vector3(0, 25.4, 0), Vector3(19.0, 2.0, 2.8), H_LAPIS)
	b.box(Vector3(0, 22.8, 0), Vector3(16.0, 0.9, 1.6), H_GOLD)
	b.box(Vector3(0, 27.0, 0), Vector3(22.0, 0.8, 7.0), H_GOLD)
	b.roof(Vector3(0, 29.8, 0), 26.0, 11.5, 5.0, H_JADE, 0.5)
	b.box(Vector3(0, 32.6, 0), Vector3(12.0, 1.4, 4.6), H_IVORY)
	b.roof(Vector3(0, 35.0, 0), 16.0, 8.0, 3.8, H_JADE.lightened(0.08), 0.45)
	for s in [-1.0, 1.0]:
		for e in [-1.0, 1.0]:
			b.limb([Vector3(s * 11.2, 27.6, e * 4.6), Vector3(s * 14.0, 28.4, e * 6.0), Vector3(s * 15.4, 31.4, e * 7.0)], 0.6, 0.1, H_GOLD, false, 5)
	b.crystal(Vector3(0, 36.6, 0), 0.9, 6.0, H_GOLD)
	# The sun in the gateway.
	b.ring(Vector3(0, 14.0, 0), 5.6, 0.6, H_GOLD, Vector3(90, 0, 0))
	b.ball(Vector3(0, 14.0, 0), Vector3(6.0, 6.0, 1.6), Color(H_LAMP, 0.85), true)
	for i in 12:
		var a := TAU * i / 12.0
		b.crystal(Vector3(cos(a) * 5.9, 14.0 + sin(a) * 5.9, 0), 0.5, 2.2 if i % 2 == 0 else 1.4, H_GOLD.lightened(0.15), Vector3(0, 0, rad_to_deg(a) - 90))
	b.add(_whorl(12, 10.0, 60.0, 0.6), _at(Vector3(0, 2.4, 0), 0, 6.0), H_ROSE, false, Callable(), NONE)


## A royal swan: breast, folded wings, a long bent neck, a crested head with a pearl drop.
static func _swan(b: DecorKit.Brush, at: Transform3D) -> void:
	var before := b.xform
	b.xform = before * at
	b.ball(Vector3(0, 2.6, 0), Vector3(5.2, 4.8, 8.4), H_GOLD)
	b.ball(Vector3(0, 3.4, 2.6), Vector3(4.4, 4.6, 4.4), H_GOLD.lightened(0.08))
	for s in [-1.0, 1.0]:
		for i in 5:
			b.leaf(Vector3(s * 2.0, 3.0 + i * 0.35, 2.2 - i * 0.5), 2.0, 7.0 - i * 0.7, H_GOLD.lightened(0.06 * i), Vector3(-10 - 11 * i, 180 - s * (10 + 5 * i), s * 50))
	for i in 5:
		b.leaf(Vector3(0, 3.4, -3.2), 1.7, 6.4 - 0.5 * absf(i - 2), H_GOLD.lightened(0.1), Vector3(-42 - 4 * (i % 2), 180 + (i - 2) * 19, 0))
	var neck := _smooth([Vector3(0, 4.0, 3.2), Vector3(0, 6.8, 5.2), Vector3(0, 9.6, 4.6), Vector3(0, 12.2, 3.8), Vector3(0, 13.6, 4.8)], 3)
	var radii: Array = []
	for i in neck.size():
		radii.append(lerpf(1.7, 0.72, float(i) / (neck.size() - 1)))
	_tube(b, neck, radii, H_GOLD.lightened(0.04), 9)
	b.ring(Vector3(0, 6.6, 5.0), 1.5, 0.4, H_ROSE, Vector3(28, 0, 0))
	b.ring(Vector3(0, 7.4, 5.1), 1.36, 0.26, H_IVORY, Vector3(14, 0, 0))
	b.ball(Vector3(0, 13.8, 5.3), Vector3(1.8, 1.8, 2.3), H_GOLD.lightened(0.08))
	b.cone(Vector3(0, 13.5, 7.2), 0.5, 2.2, Color("d8593a"), Vector3(100, 0, 0))
	for s in [-1.0, 1.0]:
		b.ball(Vector3(s * 0.74, 14.0, 5.8), Vector3(0.4, 0.5, 0.5), Color("27324f"))
	for i in 4:
		b.leaf(Vector3(0, 14.4, 5.2 - 0.4 * i), 0.9, 3.0 - 0.3 * i, H_ROSE if i % 2 == 0 else H_GOLD, Vector3(-70 - 14 * i, 180, 0))
	b.limb([Vector3(0, 13.0, 7.4), Vector3(0, 11.0, 7.5)], 0.1, 0.1, H_GOLD, false, 4)
	b.ball(Vector3(0, 10.4, 7.5), Vector3.ONE * 1.1, H_IVORY)
	b.xform = before


## The barge of the gods: a long gilded hull with a swan for its prow and a canopied throne.
static func _golden_barge(b: DecorKit.Brush) -> void:
	var rows: Array = []
	for i in 13:
		var t := i / 12.0
		var w := 4.6 * pow(sin(PI * clampf(0.06 + t * 0.88, 0.0, 1.0)), 0.7)
		var lift := 9.0 * pow(absf(t - 0.5) * 2.0, 3.2)
		var z := lerpf(-24.0, 20.0, t)
		var row: Array = []
		for u in [[-1.0, 4.2], [-1.06, 3.2], [-0.96, 2.0], [-0.6, 0.7], [0.0, 0.2], [0.6, 0.7], [0.96, 2.0], [1.06, 3.2], [1.0, 4.2]]:
			row.append(Vector3(w * float(u[0]), float(u[1]) + lift, z))
		rows.append(row)
	_loft(b, rows, H_GOLD, 1)
	_loft(b, rows, Color("b8433c"), 2)
	var left: Array = []
	var right: Array = []
	for row in rows:
		left.append(row[0])
		right.append(row[8])
	b.limb(left, 0.36, 0.36, H_GOLD.lightened(0.15), false, 5)
	b.limb(right, 0.36, 0.36, H_GOLD.lightened(0.15), false, 5)
	b.box(Vector3(0, 4.0, -2), Vector3(7.6, 0.4, 24), H_IVORY)
	_swan(b, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.12), Vector3(0, 7.4, 17.0)))
	for i in 7:
		b.leaf(Vector3(0, 11.0, -21.0), 2.6, 11.0 - 1.1 * absf(i - 3), H_GOLD.lightened(0.05 * (i % 3)), Vector3(-58, 180 + (i - 3) * 17, 0))
	# The canopy.
	for s in [-1.0, 1.0]:
		for z in [-7.0, 0.0]:
			b.limb([Vector3(s * 2.8, 4.2, z), Vector3(s * 2.8, 11.0, z)], 0.28, 0.28, H_GOLD, false, 7)
		b.cloth(Vector3(s * 2.9, 9.0, -3.5), Vector3(0.1, 3.6, 5.4), H_ROSE, JapanKit.hanging_weight(10.8, 5.0))
		for i in 6:
			b.limb([Vector3(s * 4.2, 4.6, -12 + i * 4.4), Vector3(s * 9.0, 0.6, -14 + i * 4.4)], 0.16, 0.12, H_DEEP, false, 4)
			b.leaf(Vector3(s * 8.4, 1.1, -13.8 + i * 4.4), 1.1, 2.6, H_GOLD, Vector3(38, s * 100, 0))
	b.box(Vector3(0, 11.2, -3.5), Vector3(8.6, 0.6, 10.4), H_GOLD)
	b.roof(Vector3(0, 13.0, -3.5), 9.6, 11.4, 3.2, H_JADE, 0.2, 0.0)
	b.box(Vector3(0, 14.8, -3.5), Vector3(4.4, 0.9, 5.2), H_IVORY)
	b.roof(Vector3(0, 16.4, -3.5), 5.8, 6.8, 2.6, H_JADE.lightened(0.08), 0.15)
	b.crystal(Vector3(0, 17.4, -3.5), 0.6, 5.0, H_GOLD)
	b.box(Vector3(0, 5.2, -4.5), Vector3(3.4, 2.0, 3.0), H_LAPIS)
	b.ball(Vector3(0, 7.6, -4.4), Vector3.ONE * 2.2, Color(H_LAMP, 0.8), true)


## Bridges of light from the lowest terrace out to four of the floating isles.
static func _light_bridges(b: DecorKit.Brush) -> void:
	for isle in [[0.55, 96.0, 6.0, 9.0], [2.0, 92.0, -4.0, 11.0], [3.45, 88.0, 2.0, 6.5], [5.55, 100.0, 9.0, 10.0]]:
		var a: float = isle[0]
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x)
		var from := out * 73.0 + Vector3(0, -3.4, 0)
		var to := out * (float(isle[1]) - float(isle[3]) * 0.8) + Vector3(0, float(isle[2]) + 0.2, 0)
		var mid := (from + to) * 0.5 + Vector3(0, 3.6, 0)
		var run := _smooth([from, mid, to], 6)
		b.flow(run, 3.4, Color("ffdf94"), 0.1, side)
		for s in [-1.0, 1.0]:
			var rail: Array = []
			for p in run:
				rail.append((p as Vector3) + side * 1.8 * s + Vector3(0, 0.1, 0))
			b.limb(rail, 0.24, 0.24, H_GOLD, false, 5)
			for i in range(0, rail.size(), 3):
				b.cyl((rail[i] as Vector3) + Vector3(0, 0.7, 0), 0.2, 1.4, H_IVORY, Vector3.ZERO, 6)
				b.crystal((rail[i] as Vector3) + Vector3(0, 1.4, 0), 0.26, 0.8, Color(H_LAMP, 0.8), Vector3.ZERO, true)


## Three marble bowls, a lotus over them, and water spilling from each to the next.
static func _fountain(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[2.5, 0.0], [2.5, 0.42], [2.2, 0.42], [2.15, 0.3]], H_IVORY, 16)
	_lathe(b, _at(Vector3.ZERO), [[2.56, 0.26], [2.56, 0.44]], H_GOLD, 16)
	_lathe(b, _at(Vector3.ZERO), [[0.6, 0.2], [0.34, 0.5], [0.28, 0.9], [1.35, 1.2], [1.38, 1.3], [0.4, 1.26], [0.22, 1.5], [0.2, 1.8], [0.74, 2.0], [0.76, 2.08], [0.0, 2.06]], H_IVORY, 12)
	b.ring(Vector3(0, 1.28, 0), 1.36, 0.09, H_GOLD)
	b.ring(Vector3(0, 2.06, 0), 0.75, 0.07, H_GOLD)
	b.add(_whorl(8, 24.0, 84.0, 0.64), _at(Vector3(0, 2.04, 0), 0, 0.5), H_ROSE, false, Callable(), NONE)
	b.ball(Vector3(0, 2.34, 0), Vector3.ONE * 0.26, Color(H_LAMP, 0.8), true)
	for i in 2:
		b.flow([Vector3(-2.1 + 0.62, 0.34, -1.5 + 3.0 * i), Vector3(1.48, 0.34, -1.5 + 3.0 * i)], 0.01, H_SKY, 0.05, Vector3.BACK)
	var rim: Array = []
	for i in 17:
		rim.append(Vector3(cos(TAU * i / 16.0), 0, sin(TAU * i / 16.0)))
	for i in 16:
		var p: Vector3 = rim[i]
		var q: Vector3 = rim[i + 1]
		var across := (q - p).normalized()
		b.flow([(p + q) * 0.06 + Vector3(0, 0.35, 0), (p + q) * 1.08 + Vector3(0, 0.35, 0)], TAU * 2.15 / 16.0, Color("7cc4e4"), 0.08, across)
		if i % 2 == 0:
			b.flow([p * 1.34 + Vector3(0, 1.3, 0), p * 1.62 + Vector3(0, 1.05, 0), p * 1.75 + Vector3(0, 0.36, 0)], 0.42, Color("a8dcf2"), 0.4, across)
			b.flow([p * 0.74 + Vector3(0, 2.07, 0), p * 0.95 + Vector3(0, 1.85, 0), p * 1.04 + Vector3(0, 1.3, 0)], 0.24, Color("a8dcf2"), 0.4, across)


static func _star_lamp(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[0.48, 0.0], [0.48, 0.14], [0.28, 0.24], [0.13, 0.42], [0.1, 1.15], [0.26, 1.3], [0.0, 1.31]], H_IVORY, 7)
	b.cyl(Vector3(0, 0.34, 0), 0.26, 0.08, H_GOLD, Vector3.ZERO, 7)
	b.ball(Vector3(0, 1.72, 0), Vector3.ONE * 0.42, Color(H_LAMP, 0.8), true)
	for t in [Vector3(90, 0, 0), Vector3(20, 0, 25)]:
		var turn := Basis.from_euler(t * PI / 180.0)
		var run: Array = []
		for i in 13:
			run.append(Vector3(0, 1.72, 0) + turn * Vector3(cos(TAU * i / 12.0), 0, sin(TAU * i / 12.0)) * 0.42)
		b.limb(run, 0.035, 0.035, H_GOLD, false, 4)
	b.crystal(Vector3(0, 2.12, 0), 0.07, 0.3, H_GOLD)


static func _sky_lantern(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[0.26, 0.0], [0.42, 0.3], [0.44, 0.6], [0.26, 0.86], [0.0, 0.9]], Color("ffcf7a", 0.55), 8, true)
	b.cyl(Vector3(0, 0.0, 0), 0.28, 0.07, H_DEEP, Vector3.ZERO, 8)
	b.cyl(Vector3(0, 0.9, 0), 0.14, 0.08, Color("d8593a"), Vector3.ZERO, 6)
	b.limb([Vector3(0, 0, 0), Vector3(0.03, -0.55, 0)], 0.05, 0.02, Color("d8593a"), false, 4)


static func _moon_stone(b: DecorKit.Brush) -> void:
	b.ball(Vector3(0.3, 0.18, 0.2), Vector3(1.9, 0.55, 1.2), Color("fffaf2"))
	b.ball(Vector3(-0.5, 0.16, 0), Vector3(1.3, 0.5, 1.1), Color("eef4fb"))
	b.cyl(Vector3(0, 0.3, 0), 0.34, 0.5, H_IVORY, Vector3.ZERO, 7)
	var run: Array = []
	for i in 11:
		var a := deg_to_rad(-60.0 + 30.0 * i)
		run.append(Vector3(cos(a) * 0.78, 1.35 + sin(a) * 0.78, 0))
	b.limb(run, 0.07, 0.07, H_GOLD, false, 6)
	b.ball(Vector3(0, 1.35, 0), Vector3(0.62, 0.62, 0.3), Color("d8f0ff", 0.75), true)
	b.crystal(Vector3(0, 2.1, 0), 0.09, 0.34, H_GOLD)


static func _yaksha_club(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[0.7, 0.0], [0.7, 0.18], [0.5, 0.28], [0.42, 0.44], [0.0, 0.45]], H_IVORY.darkened(0.05), 8)
	_lathe(b, _at(Vector3(0, 0.4, 0)), [[0.12, 0.0], [0.17, 0.3], [0.13, 0.34], [0.24, 1.2], [0.33, 1.5], [0.3, 1.75], [0.1, 1.9], [0.0, 2.2]], H_JADE, 8)
	for y in [0.72, 1.62, 1.9]:
		b.cyl(Vector3(0, y, 0), 0.2 if y < 1.0 else 0.35, 0.12, H_GOLD, Vector3.ZERO, 8)
	for i in 4:
		b.crystal(Vector3(cos(i * PI * 0.5) * 0.28, 1.78, sin(i * PI * 0.5) * 0.28), 0.08, 0.34, H_GOLD, Vector3(sin(i * PI * 0.5) * 60, 0, -cos(i * PI * 0.5) * 60))


static func _hermit_stand(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.12, 0), 0.8, 0.2, H_LILAC, Vector3.ZERO, 10)
	b.cyl(Vector3(0, 0.24, 0), 0.62, 0.08, H_IVORY, Vector3.ZERO, 10)
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * 0.4, 0.9, -0.3), Vector3(0.09, 1.7, 0.09), Color("8a5a3c"))
	b.box(Vector3(0, 1.72, -0.3), Vector3(1.15, 0.1, 0.14), Color("8a5a3c"))
	b.cloth(Vector3(0, 1.15, -0.3), Vector3(0.62, 1.05, 0.03), Color("f7e8c6"), JapanKit.hanging_weight(1.7, 2.0))
	b.box(Vector3(0, 0.6, -0.3), Vector3(0.72, 0.09, 0.09), H_GOLD)
	_lathe(b, _at(Vector3(0.3, 0.28, 0.3)), [[0.1, 0.0], [0.2, 0.12], [0.16, 0.26], [0.2, 0.3]], H_GOLD, 7)
	b.ball(Vector3(0.3, 0.6, 0.3), Vector3.ONE * 0.14, Color("ffb668", 0.4), true)


static func _naga_post(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[0.8, 0.0], [0.8, 0.18], [0.55, 0.28], [0.5, 0.42], [0.0, 0.43]], H_IVORY, 8)
	# A coil, a spread hood, and three heads along the top of it.
	for i in 2:
		b.ring(Vector3(0, 0.55 + 0.24 * i, 0), 0.46 - 0.1 * i, 0.3, H_GOLD if i == 0 else H_DEEP.lightened(0.12))
	_tube(b, [Vector3(0, 0.8, 0), Vector3(0, 1.25, -0.12), Vector3(0, 1.8, -0.1)], [0.26, 0.24, 0.2], H_GOLD, 7)
	b.ball(Vector3(0, 1.62, -0.16), Vector3(1.25, 1.35, 0.26), H_GOLD)
	b.ball(Vector3(0, 1.6, -0.06), Vector3(0.9, 1.0, 0.2), H_JADE)
	for i in 3:
		var a := (i - 1) * 0.62
		var top := Vector3(sin(a) * 0.82, 1.55 + cos(a) * 0.72, 0.04)
		b.ball(top + Vector3(0, 0, 0.12), Vector3(0.28, 0.26, 0.46), H_GOLD.lightened(0.08))
		b.crystal(top + Vector3(sin(a), cos(a), -0.4) * 0.12, 0.09, 0.5, H_JADE, Vector3(-14, 0, -rad_to_deg(a)))
	b.ball(Vector3(0, 1.62, 0.1), Vector3.ONE * 0.24, Color(H_LAMP, 0.7), true)


# ---------------------------------------------------------------------------
# Underworld: the court of the judge, the river of souls, the crimson lilies
# ---------------------------------------------------------------------------

const U_STONE := Color("6a5a72")
const U_DARK := Color("40354c")
const U_NIGHT := Color("261d33")
const U_GOLD := Color("e2a03c")
const U_COPPER := Color("b8662f")
const U_SOUL := Color("86f5e0")
const U_TEAL := Color("2f8f8a")
const U_LILY := Color("f0304c")
const U_WINE := Color("7c2138")
const U_BONE := Color("eadfc8")
const U_FIRE := Color("ff9a3c")


static func _underworld(k: DecorKit) -> void:
	var info := UnderworldArt.layout()
	var camps: Array = info.camp_positions
	k.site("JudgeInlay", Vector3.ZERO, 0.0, _judge_inlay.bind(info), 0.0)
	await k.pace()
	# Past the rim: the two wardens beside the gate, the scales of judgment and the tower
	# of souls to the east and the west.
	var ox := Vector3(-39, -4, -63)
	var horse := Vector3(39, -4, -63)
	k.site("OxWarden", ox, _facing(ox + Vector3(0, 0, 25)), _warden.bind(true), 0.0)
	await k.pace()
	k.site("HorseWarden", horse, _facing(horse + Vector3(0, 0, 25)), _warden.bind(false), 0.0)
	await k.pace()
	var scales := Vector3(80, -3.5, -6)
	k.site("GreatScales", scales, _facing(scales), _great_scales, 0.0)
	await k.pace()
	var tower := Vector3(-80, -3.5, -6)
	k.site("SoulTower", tower, _facing(tower), _soul_tower, 0.0)
	await k.pace()
	# Crimson lilies in drifts along the river of souls and out by the rim.
	var fields: Array[Vector3] = []
	var river := UnderworldArt._smooth(UnderworldArt.SOUL_RIVER, 4)
	for i in river.size():
		for s in [-1.0, 1.0]:
			if sin(i * 0.9 + s) > -0.35:
				fields.append(Vector3(river[i].x, 0, river[i].y + s * k.rng.randf_range(3.5, 5.6)))
	for p in k.spots(k.n(12, 5), 2.0, 14.0, 51.0):
		fields.append(p)
	var lilies: Array[Transform3D] = []
	for c in fields:
		for i in k.n(3.2, 1):
			var p := c + Vector3(k.rng.randf_range(-1.6, 1.6), 0, k.rng.randf_range(-1.2, 1.2))
			if p.length() < 53.0 and k.clear_at(p.x, p.z, 0.15) and UnderworldArt._lava_distance(Vector2(p.x, p.z)) > 0.6 and UnderworldArt._soul_distance(Vector2(p.x, p.z)) > 0.4:
				lilies.append(k.put(p, k.rng.randf_range(0.8, 1.3)))
	k.scatter("SpiderLily", _spider_lily, lilies, [], 60.0, 60.0)
	await k.pace()
	var afloat: Array[Transform3D] = []
	for i in range(1, river.size() - 1, 2):
		if absf(river[i].x) > 5.0 and k.rng.randf() < 0.75:
			afloat.append(k.put(Vector3(river[i].x, 0.08, river[i].y + k.rng.randf_range(-1.1, 1.1)), k.rng.randf_range(0.8, 1.2)))
	k.scatter("RiverLamp", _river_lamp, afloat, [], 60.0, 400.0)
	k.site("Ferry", Vector3(-9.6, 0.05, 19.8), 1.45, _ferry, 70.0)
	k.site("SoulGarlands", Vector3.ZERO, 0.0, _soul_garlands, 0.0)
	await k.pace()
	# The camps: soul lamps, bone heaps, lilies under the thorn trees, coals, candles on the
	# graves, the wardens' halberds, the scrolls of the ones who wait.
	k.scatter("SoulUrn", _soul_urn, _places(k, _round(k, camps[0], 10, 11.6, 0.6, 0.0) + _round(k, camps[2], 10, 11.6, 0.6)), [], 55.0, 400.0)
	k.scatter("BoneHeap", _bone_heap, _places(k, _round(k, camps[1], 9, 11.8, 0.9, 0.3), 0.85, 1.25), [], 50.0, 400.0)
	k.scatter("CoalHeap", _coal_heap, _places(k, _round(k, camps[3], 9, 11.6, 0.9, 0.2), 0.85, 1.2), [], 50.0, 400.0)
	k.scatter("GraveCandles", _grave_candles, _places(k, _round(k, camps[4], 9, 11.4, 0.6, 0.5)), [], 50.0, 400.0)
	k.scatter("Halberds", _halberds, _places(k, _round(k, camps[5], 9, 11.8, 0.8, 0.3) + _round(k, camps[6], 9, 11.8, 0.8, 0.3)), [], 60.0, 400.0)
	k.scatter("ScrollPost", _scroll_post, _places(k, _round(k, camps[7], 9, 11.4, 0.7, 0.4)), [], 50.0, 400.0)


static func _judge_inlay(b: DecorKit.Brush, info: Dictionary) -> void:
	var boss := Vector2(info.boss_pos.x, info.boss_pos.z)
	var spawn := Vector2(info.spawn.x, info.spawn.z)
	var holes: Array = [Vector3(boss.x, boss.y, 21.0), Vector3(spawn.x, spawn.y, 7.4), Vector3(0, 20, 5.0)]
	for camp in info.camp_positions:
		holes.append(Vector3(camp.x, camp.y, 9.4))
	_edges(b, info.paths, holes, 2.85, 0.2, 0.06, U_GOLD)
	_edges(b, info.paths, holes, 3.2, 0.36, 0.055, U_NIGHT)
	var f := Flat.new()
	var g := Flat.new()
	var walks := _walks(info.paths, 3.2)
	for w in walks.size():
		for i in range(1, walks[w].size() - 1):
			var p: Vector2 = walks[w][i]
			if _open(p, info.paths, w, holes, 3.4):
				var side := Flat._side(walks[w], i)
				f.poly([p - side * 1.7, p + Vector2(side.y, -side.x) * 0.95, p + side * 1.7, p - Vector2(side.y, -side.x) * 0.95], 0.055)
				g.poly([p - side * 0.5, p + Vector2(side.y, -side.x) * 0.28, p + side * 0.5, p - Vector2(side.y, -side.x) * 0.28], 0.062)
	f.lay(b, U_DARK)
	g.lay(b, U_SOUL.darkened(0.2), true)
	# The wheel of judgment: eight gold spokes in a rim of flames, an eye of soul light.
	f.disc(boss, 13.9, 0.06, 48)
	f.lay(b, U_NIGHT)
	f.petals(boss, 10.2, 13.6, 32, 1.35, 0.066)
	f.lay(b, U_WINE)
	f.petals(boss, 10.3, 12.4, 32, 0.62, 0.072)
	f.lay(b, U_COPPER)
	f.tiles(boss, 4.2, 8.8, 8, 0.72, 0.066, 0.5)
	f.lay(b, U_DARK.lightened(0.1))
	f.tiles(boss, 5.0, 8.0, 8, 0.44, 0.072, 0.5)
	f.lay(b, U_WINE.darkened(0.15))
	for r in [[13.9, 0.34], [9.9, 0.5], [9.1, 0.16], [3.9, 0.36]]:
		f.band(boss, r[0], r[1], 0.08)
	for i in 8:
		var d := Vector2.from_angle(TAU * i / 8.0)
		var s := d.orthogonal()
		f.poly([boss + d * 3.6 - s * 0.5, boss + d * 9.6 - s * 0.22, boss + d * 9.6 + s * 0.22, boss + d * 3.6 + s * 0.5], 0.082)
		f.disc(boss + d * 9.9, 0.72, 0.086, 12)
	f.petals(boss, 1.2, 3.6, 8, 0.8, 0.084)
	f.lay(b, U_GOLD)
	f.petal(boss - Vector2(1.6, 0), Vector2.RIGHT, 3.2, 1.5, 0.09)
	for i in 8:
		f.star(boss + Vector2.from_angle(TAU * (i + 0.5) / 8.0) * 6.5, 0.8, 0.088, TAU * (i + 0.5) / 8.0)
	f.lay(b, U_SOUL.darkened(0.1), true)
	f.disc(boss, 0.5, 0.095, 14)
	f.lay(b, U_NIGHT)
	# Round the camps an iron ring set with studs, in the camp's colour.
	var tones := [U_SOUL.darkened(0.25), U_BONE.darkened(0.1), U_LILY.darkened(0.15), U_COPPER, U_SOUL.darkened(0.35), U_WINE.lightened(0.15), Color("7a4aa0"), U_GOLD]
	for i in info.camp_positions.size():
		var c: Vector2 = info.camp_positions[i]
		f.band(c, 8.4, 1.5, 0.055)
		f.lay(b, U_NIGHT.lightened(0.06))
		f.petals(c, 7.75, 9.05, 24, 0.62, 0.062)
		f.lay(b, tones[i])
		f.band(c, 7.65, 0.14, 0.064)
		f.band(c, 9.15, 0.14, 0.064)
		f.lay(b, U_GOLD.darkened(0.15))
	for m in [spawn]:
		f.band(m, 6.6, 0.3, 0.09)
		f.petals(m, 4.4, 6.3, 16, 0.6, 0.09)
		f.lay(b, U_GOLD)


## A warden of the gate, waist deep in the lava sea: ox-headed with an axe, or horse-headed
## with a trident. Its foot is the origin; it looks along +z.
static func _warden(b: DecorKit.Brush, ox: bool) -> void:
	b.xform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.5), Vector3.ZERO)
	var flat := Transform3D(Basis.from_scale(Vector3(1, 1, 0.74)), Vector3.ZERO)
	var hide := Color("7d4a55") if ox else Color("55529a")
	var plate := U_STONE.lightened(0.05)
	_lathe(b, flat, [[9.0, -1.0], [7.8, 1.6], [7.2, 1.6], [6.6, 4.0], [6.0, 4.0], [5.4, 6.0]], U_WINE if ox else U_TEAL.darkened(0.25), 12)
	for i in 8:
		var a := TAU * i / 8.0
		b.box(Vector3(cos(a) * 6.6, 3.0, sin(a) * 4.9), Vector3(1.9, 5.4, 0.5), plate if i % 2 == 0 else U_GOLD, Vector3(-14, 90 - rad_to_deg(a), 0))
	_lathe(b, flat, [[5.7, 5.8], [5.8, 7.2]], U_GOLD, 12)
	_lathe(b, flat, [[5.2, 7.0], [5.6, 9.2], [6.8, 12.2], [6.6, 14.4], [4.4, 15.8], [2.4, 16.4], [2.2, 17.6]], plate, 12)
	b.ball(Vector3(0, 6.6, 4.4), Vector3(2.8, 2.4, 1.2), U_GOLD)
	# Rows of iron scales down the breastplate, a beast's face of gold in the middle.
	for row in 4:
		for i in 7 - row % 2:
			var a := (i - (6 - row % 2) * 0.5) * 0.3
			var wide := 6.9 - 0.34 * row
			b.leaf(Vector3(sin(a) * wide, 14.6 - 1.7 * row, cos(a) * wide * 0.76), 2.3, 2.7, U_DARK.lightened(0.1 if (i + row) % 2 == 0 else 0.02), Vector3(82, rad_to_deg(a), 0))
	b.cyl(Vector3(0, 11.0, 5.2), 1.9, 0.8, U_GOLD, Vector3(84, 0, 0), 12)
	b.cyl(Vector3(0, 11.0, 5.5), 1.35, 0.8, U_WINE, Vector3(84, 0, 0), 12)
	b.ball(Vector3(0, 11.0, 5.8), Vector3(1.4, 1.4, 0.8), Color(U_FIRE if ox else U_SOUL, 0.7), true)
	b.ball(Vector3(0, 6.6, 4.9), Vector3(1.4, 1.2, 0.8), U_SOUL, true)
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * 5.0, 10.6, 3.0), Vector3(1.0, 7.4, 0.7), U_GOLD, Vector3(-8, s * 38, -s * 10))
		b.shape("dome", Vector3(s * 6.6, 13.2, 0), Vector3(6.0, 3.6, 6.0), U_GOLD, Vector3(0, 0, -s * 22))
		b.shape("dome", Vector3(s * 7.1, 12.0, 0), Vector3(5.6, 3.2, 5.6), U_DARK, Vector3(0, 0, -s * 30))
		b.crystal(Vector3(s * 7.4, 14.8, 0), 0.6, 2.6, U_BONE, Vector3(0, 0, -s * 24))
	_tube(b, _smooth([Vector3(6.6, 12.8, 0), Vector3(9.4, 9.8, 1.0), Vector3(9.8, 10.0, 5.0)], 3), [2.0, 1.9, 1.8, 1.7, 1.6, 1.5, 1.4], hide, 8)
	_tube(b, _smooth([Vector3(-6.6, 12.8, 0), Vector3(-9.4, 9.0, 1.4), Vector3(-7.0, 7.4, 5.4)], 3), [2.0, 1.9, 1.8, 1.7, 1.6, 1.5, 1.4], hide, 8)
	b.ball(Vector3(9.8, 10.2, 5.8), Vector3(3.0, 2.8, 2.8), hide)
	b.ball(Vector3(-6.4, 7.4, 6.0), Vector3(3.0, 2.6, 2.8), hide)
	b.ring(Vector3(9.7, 9.9, 3.6), 1.75, 0.5, U_GOLD, Vector3(90, 0, 0))
	b.ring(Vector3(-7.6, 7.8, 4.4), 1.75, 0.5, U_GOLD, Vector3(80, 30, 0))
	b.limb([Vector3(9.8, -4, 6.2), Vector3(9.8, 24, 6.2)], 0.42, 0.42, U_COPPER, false, 7)
	if ox:
		b.ball(Vector3(0, 19.2, 0.4), Vector3(5.0, 4.8, 5.2), hide)
		b.ball(Vector3(0, 18.0, 3.0), Vector3(3.6, 2.8, 3.0), hide.lightened(0.18))
		b.ring(Vector3(0, 17.0, 4.3), 0.75, 0.24, U_GOLD, Vector3(80, 0, 0))
		for s in [-1.0, 1.0]:
			b.limb(_smooth([Vector3(s * 1.9, 20.6, 0), Vector3(s * 4.4, 21.2, 0.3), Vector3(s * 6.0, 23.2, 0.8), Vector3(s * 5.4, 25.6, 1.4)], 2), 0.95, 0.12, U_BONE, false, 7)
			b.limb([Vector3(s * 2.9, 20.7, 0.1), Vector3(s * 3.6, 21.0, 0.2)], 1.05, 1.05, U_GOLD, false, 7)
			b.leaf(Vector3(s * 2.2, 19.4, 0), 1.7, 3.0, hide.darkened(0.1), Vector3(12, s * 100, 0))
			b.ball(Vector3(s * 1.2, 19.8, 2.62), Vector3(1.1, 0.6, 0.6), Color(U_FIRE, 0.6), true)
			b.ball(Vector3(s * 0.7, 18.1, 4.4), Vector3(0.6, 0.6, 0.4), U_NIGHT)
			b.box(Vector3(s * 1.25, 20.4, 2.5), Vector3(1.9, 0.5, 0.8), hide.darkened(0.25), Vector3(0, 0, s * 16))
		# The axe.
		for s in [-1.0, 1.0]:
			_loft(b, [[Vector3(9.8, 23.2, 6.0), Vector3(9.8 + s * 4.0, 25.4, 6.2)], [Vector3(9.8, 21.6, 6.5), Vector3(9.8 + s * 4.9, 22.0, 6.2)], [Vector3(9.8, 20.0, 6.0), Vector3(9.8 + s * 4.0, 18.4, 6.2)]], Color("9a94aa"))
			b.limb([Vector3(9.8 + s * 4.0, 25.4, 6.2), Vector3(9.8 + s * 5.0, 22.0, 6.2), Vector3(9.8 + s * 4.0, 18.4, 6.2)], 0.24, 0.24, U_GOLD, false, 5)
		b.crystal(Vector3(9.8, 23.8, 6.2), 0.6, 3.0, U_GOLD)
	else:
		b.ball(Vector3(0, 19.6, 0), Vector3(3.6, 4.4, 4.6), hide)
		_tube(b, [Vector3(0, 20.0, 1.0), Vector3(0, 18.9, 3.2), Vector3(0, 17.7, 5.0)], [1.9, 1.5, 1.35], hide, 8)
		b.ball(Vector3(0, 17.5, 5.3), Vector3(2.7, 2.3, 1.9), Color("7470b4"))
		for s in [-1.0, 1.0]:
			b.leaf(Vector3(s * 1.0, 21.2, 0.2), 1.1, 2.9, hide, Vector3(-78, s * 30, 0))
			b.ball(Vector3(s * 1.45, 19.9, 2.1), Vector3(0.7, 0.8, 1.0), Color(U_SOUL, 0.6), true)
			b.ball(Vector3(s * 0.65, 17.7, 6.15), Vector3(0.5, 0.6, 0.4), U_NIGHT)
			b.limb([Vector3(s * 1.7, 21.2, 0.8), Vector3(s * 1.75, 19.0, 3.4), Vector3(s * 1.4, 17.4, 5.0)], 0.2, 0.2, U_GOLD, false, 5)
		b.limb([Vector3(-1.45, 18.2, 4.1), Vector3(0, 19.4, 4.1), Vector3(1.45, 18.2, 4.1)], 0.22, 0.22, U_GOLD, false, 5)
		for i in 8:
			b.leaf(Vector3(0, 21.8 - 0.75 * i, -0.4 - 0.32 * i), 1.7, 3.6, U_SOUL.darkened(0.2 + 0.06 * (i % 2)), Vector3(-42 + 5 * i, 180 + (16 if i % 2 == 0 else -16), 0))
		b.limb([Vector3(7.4, 27.4, 6.2), Vector3(7.5, 24.6, 6.2), Vector3(9.8, 23.4, 6.2), Vector3(12.1, 24.6, 6.2), Vector3(12.2, 27.4, 6.2)], 0.36, 0.36, U_GOLD, false, 6)
		for x in [7.4, 9.8, 12.2]:
			b.crystal(Vector3(x, 24.2 if x == 9.8 else 27.0, 6.2), 0.62, 5.6 if x == 9.8 else 2.8, U_GOLD.lightened(0.12))
	# Chains across the breast, and the rock the lava has cooled round it.
	for s in [-1.0, 1.0]:
		var run := _smooth([Vector3(s * 5.4, 14.0, 2.6), Vector3(s * 1.0, 10.4, 5.0), Vector3(-s * 4.6, 7.4, 3.8)], 4)
		for i in run.size() - 1:
			b.limb([run[i], run[i + 1]], 0.34 if i % 2 == 0 else 0.2, 0.34 if i % 2 == 0 else 0.2, U_COPPER, false, 5)
	for i in 7:
		var a := i * 0.95
		b.rock(Vector3(cos(a) * 8.6, 0.2, sin(a) * 6.8), Vector3(5.0, 3.0 + i % 3, 4.6), U_DARK.darkened(0.1 * (i % 2)), Vector3(0, i * 50, 0))


## The scales of judgment, 40 metres tall: a soul in one pan, fire in the other.
static func _great_scales(b: DecorKit.Brush) -> void:
	for i in 4:
		b.box(Vector3(0, 0.8 + 1.5 * i, 0), Vector3(18.0 - 3.2 * i, 1.6, 14.0 - 2.6 * i), U_STONE if i % 2 == 0 else U_DARK)
	b.box(Vector3(0, 6.4, 0), Vector3(8.0, 0.5, 6.0), U_GOLD)
	_lathe(b, _at(Vector3(0, 6.4, 0)), [[2.6, 0.0], [2.2, 1.6], [1.2, 2.6], [1.0, 14.0], [1.7, 15.0], [1.0, 16.0], [0.9, 25.0], [1.8, 26.4], [0.0, 27.6]], U_COPPER, 10)
	for y in [9.6, 21.4, 31.6]:
		b.cyl(Vector3(0, y, 0), 1.75, 0.8, U_GOLD, Vector3.ZERO, 10)
	b.crystal(Vector3(0, 33.4, 0), 1.3, 7.0, U_GOLD)
	b.ball(Vector3(0, 32.0, 1.2), Vector3(2.4, 1.5, 1.0), Color(U_SOUL, 0.7), true)
	var beam := Basis(Vector3.BACK, deg_to_rad(-9.0))
	var c := Vector3(0, 32.0, 0)
	var arm: Array = []
	for x in [-14.0, -10.0, -4.0, 0.0, 4.0, 10.0, 14.0]:
		arm.append(c + beam * Vector3(x, 1.4 * sin(absf(x) * 0.32), 0))
	b.limb(arm, 0.75, 0.75, U_GOLD, false, 7)
	for s in [-1.0, 1.0]:
		var tip := c + beam * Vector3(s * 14.0, -1.3, 0)
		var pan := tip - Vector3(0, 14.0, 0)
		for i in 3:
			var a := TAU * i / 3.0 + 0.5
			b.limb([tip, pan + Vector3(cos(a) * 4.6, 0.6, sin(a) * 4.6)], 0.16, 0.16, U_COPPER, false, 4)
		_lathe(b, _at(pan), [[0.6, -2.0], [3.4, -1.2], [5.0, 0.4], [5.2, 0.9], [4.4, 0.5], [0.0, -0.3]], U_COPPER, 12)
		_lathe(b, _at(pan), [[5.25, 0.5], [5.25, 1.0]], U_GOLD, 12)
		for i in 5:
			var d := Vector2.from_angle(i * 1.3) * (1.6 if i > 0 else 0.0)
			b.crystal(pan + Vector3(d.x, -0.2, d.y), 1.3, 7.0 if i == 0 else 3.6 + (i % 2), Color(U_FIRE if s > 0.0 else U_SOUL, 0.35), Vector3(d.y * 5, 0, -d.x * 5), true)


## Nine storeys of the tower where the souls wait, a lamp in every window.
static func _soul_tower(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.9, 0), Vector3(20, 2.2, 20), U_DARK)
	b.box(Vector3(0, 2.3, 0), Vector3(17, 0.8, 17), U_STONE)
	var y := 2.7
	for t in 8:
		var w := 11.0 - 1.05 * t
		var h := 4.0 - 0.2 * t
		b.box(Vector3(0, y + h * 0.5, 0), Vector3(w, h, w), U_WINE.darkened(0.25) if t % 2 == 0 else U_DARK)
		for s in [-1.0, 1.0]:
			for e in [-1.0, 1.0]:
				b.box(Vector3(s * w * 0.5, y + h * 0.5, e * w * 0.5), Vector3(0.6, h, 0.6), U_COPPER)
		for i in 3:
			var x := (i - 1) * w * 0.3
			b.box(Vector3(x, y + h * 0.5, w * 0.5 + 0.06), Vector3(w * 0.15, h * 0.52, 0.16), Color(U_SOUL, 0.75), Vector3.ZERO, true)
			b.box(Vector3(w * 0.5 + 0.06, y + h * 0.5, x), Vector3(0.16, h * 0.52, w * 0.15), Color(U_SOUL, 0.75), Vector3.ZERO, true)
		y += h
		b.box(Vector3(0, y + 0.1, 0), Vector3(w + 1.6, 0.35, w + 1.6), U_GOLD.darkened(0.1))
		b.roof(Vector3(0, y + 1.0, 0), w + 4.0, w + 4.0, 1.7, Color("3d5560"), 0.45)
		for s in [-1.0, 1.0]:
			b.limb([Vector3(s * (w * 0.5 + 1.8), y + 0.25, w * 0.5 + 1.8), Vector3(s * (w * 0.5 + 2.8), y + 1.5, w * 0.5 + 2.8)], 0.26, 0.06, U_GOLD, false, 4)
			b.ball(Vector3(s * (w * 0.5 + 1.9), y - 0.7, w * 0.5 + 1.9), Vector3(0.9, 1.2, 0.9), Color(U_FIRE, 0.55), true)
		y += 1.3
	b.crystal(Vector3(0, y, 0), 1.0, 8.0, U_GOLD)
	b.ball(Vector3(0, y + 1.4, 0), Vector3.ONE * 2.6, Color(U_SOUL, 0.6), true)


static func _spider_lily(b: DecorKit.Brush) -> void:
	for i in 2:
		var d := Vector2(0.28, 0.1) * (1.0 if i == 0 else -1.2)
		var h := 0.78 - 0.2 * i
		b.limb([Vector3(d.x * 0.6, 0, d.y), Vector3(d.x, h, d.y)], 0.035, 0.025, Color("4a8a5a"), false, 3)
		b.add(_whorl(6, 62.0, -70.0, 0.2, 0.05), _at(Vector3(d.x, h, d.y), i, 0.46), Color(U_LILY if i == 0 else Color("ff5a5e")), true)
		b.add(_whorl(5, 40.0, 100.0, 0.05, 0.05), _at(Vector3(d.x, h, d.y), i + 0.5, 0.56), Color("ffb0a0"), true)


static func _river_lamp(b: DecorKit.Brush) -> void:
	b.add(_whorl(8, 16.0, 62.0, 0.66), _at(Vector3(0, 0.02, 0), 0, 0.55), Color("d8a0b8"), false, Callable(), NONE)
	b.cyl(Vector3(0, 0.12, 0), 0.28, 0.16, U_COPPER, Vector3.ZERO, 6)
	b.crystal(Vector3(0, 0.18, 0), 0.15, 0.6, Color(U_FIRE.lightened(0.2), 0.35), Vector3.ZERO, true)


## The ferry of the dead, moored at the bone bridge with its lamp lit.
static func _ferry(b: DecorKit.Brush) -> void:
	var rows: Array = []
	for i in 9:
		var t := i / 8.0
		var w := 0.95 * pow(sin(PI * clampf(0.05 + 0.9 * t, 0.0, 1.0)), 0.6)
		var lift := 1.1 * pow(absf(t - 0.5) * 2.0, 3.0)
		var row: Array = []
		for u in [[-1.0, 0.62], [-0.85, 0.24], [0.0, 0.05], [0.85, 0.24], [1.0, 0.62]]:
			row.append(Vector3(w * float(u[0]), float(u[1]) + lift, -3.1 + 6.2 * t))
		rows.append(row)
	_loft(b, rows, U_DARK.lightened(0.12), 1)
	_loft(b, rows, U_DARK, 2)
	for e in [0, 4]:
		var rail: Array = []
		for row in rows:
			rail.append(row[e])
		b.limb(rail, 0.08, 0.08, U_GOLD, false, 4)
	for z in [-1.4, 0.0, 1.4]:
		b.box(Vector3(0, 0.5, z), Vector3(1.6, 0.08, 0.4), U_COPPER)
	b.limb([Vector3(0, 1.5, 2.9), Vector3(0, 2.5, 3.0), Vector3(0, 2.7, 3.6)], 0.07, 0.05, U_COPPER, false, 5)
	b.ball(Vector3(0, 2.2, 3.7), Vector3(0.5, 0.64, 0.5), Color(U_SOUL, 0.55), true)
	b.cone(Vector3(0, 2.6, 3.7), 0.3, 0.22, U_GOLD)
	b.limb([Vector3(0.7, 0.4, -2.0), Vector3(1.5, 3.4, -2.6)], 0.05, 0.05, U_BONE, false, 4)


## Chains hung with soul lamps over the ways.
static func _soul_garlands(b: DecorKit.Brush) -> void:
	for g in [[Vector3(0, 0, 25.0), 0.0], [Vector3(0, 0, 13.5), 0.0], [Vector3(-28.5, 0, 8), PI * 0.5], [Vector3(28.5, 0, 8), PI * 0.5], [Vector3(-12, 0, 32), PI * 0.5], [Vector3(12, 0, 32), PI * 0.5]]:
		var turn := Basis(Vector3.UP, g[1])
		var last := Vector3.INF
		for s in [-1.0, 1.0]:
			var foot: Vector3 = (g[0] as Vector3) + turn * Vector3(s * 5.0, 0, 0)
			b.box(foot + Vector3(0, 0.2, 0), Vector3(0.8, 0.4, 0.8), U_STONE)
			b.limb([foot, foot + Vector3(0, 4.9, 0)], 0.17, 0.11, U_DARK.lightened(0.1), false, 6)
			b.cyl(foot + Vector3(0, 0.6, 0), 0.24, 0.18, U_GOLD, Vector3.ZERO, 6)
			b.crystal(foot + Vector3(0, 4.8, 0), 0.2, 0.7, U_GOLD)
		for i in 10:
			var t := i / 9.0
			var p: Vector3 = (g[0] as Vector3) + turn * Vector3(lerpf(-5.0, 5.0, t), 4.7 - sin(t * PI) * 0.9, 0)
			if last != Vector3.INF:
				b.limb([last, p], 0.07 if i % 2 == 0 else 0.045, 0.07 if i % 2 == 0 else 0.045, U_COPPER, false, 4)
			if i > 0 and i < 9 and i % 2 == 0:
				b.ball(p - Vector3(0, 0.5, 0), Vector3(0.42, 0.56, 0.42), Color(U_SOUL if i % 4 == 0 else U_FIRE.lightened(0.2), 0.6), true)
				b.cone(p - Vector3(0, 0.16, 0), 0.24, 0.2, U_GOLD)
			last = p


static func _soul_urn(b: DecorKit.Brush) -> void:
	_lathe(b, _at(Vector3.ZERO), [[0.3, 0.0], [0.48, 0.3], [0.4, 0.62], [0.24, 0.74], [0.34, 0.84], [0.0, 0.85]], U_STONE, 8)
	b.cyl(Vector3(0, 0.44, 0), 0.47, 0.08, U_GOLD, Vector3.ZERO, 8)
	b.crystal(Vector3(0, 0.8, 0), 0.17, 0.8, Color(U_SOUL, 0.35), Vector3(0, 0, 4), true)


static func _bone_heap(b: DecorKit.Brush) -> void:
	b.shape("dome", Vector3.ZERO, Vector3(1.6, 0.6, 1.4), U_BONE.darkened(0.22))
	b.ball(Vector3(0.1, 0.55, 0.25), Vector3(0.6, 0.56, 0.62), U_BONE)
	b.box(Vector3(0.1, 0.36, 0.48), Vector3(0.34, 0.2, 0.24), U_BONE.darkened(0.06))
	for s in [-1.0, 1.0]:
		b.ball(Vector3(0.1 + s * 0.14, 0.58, 0.52), Vector3(0.17, 0.19, 0.12), Color(U_FIRE, 0.5), true)
	for i in 5:
		var a := i * 1.3 + 0.6
		b.limb([Vector3(cos(a) * 0.4, 0.15, sin(a) * 0.4), Vector3(cos(a) * 0.95, 0.4 + 0.3 * (i % 3), sin(a) * 0.85)], 0.07, 0.09, U_BONE, false, 5)


static func _coal_heap(b: DecorKit.Brush) -> void:
	b.shape("dome", Vector3.ZERO, Vector3(1.9, 0.55, 1.6), U_NIGHT.lightened(0.05))
	for i in 7:
		var a := i * 0.95
		b.rock(Vector3(cos(a) * 0.62, 0.22 + 0.1 * (i % 2), sin(a) * 0.52), Vector3.ONE * (0.42 + 0.07 * (i % 3)), U_NIGHT.lightened(0.08), Vector3(i * 30, i * 50, 0))
	for i in 3:
		b.crystal(Vector3(0.3 * cos(i * 2.1), 0.3, 0.3 * sin(i * 2.1)), 0.17, 0.75 - 0.15 * i, Color(U_FIRE, 0.25), Vector3(6 * i, 0, 8 - 8 * i), true)
	b.limb([Vector3(0.5, 0.2, -0.3), Vector3(1.0, 1.7, -0.6)], 0.06, 0.05, U_COPPER, false, 5)
	b.ball(Vector3(1.02, 1.76, -0.62), Vector3(0.5, 0.24, 0.4), U_COPPER)


static func _grave_candles(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.06, 0), 0.62, 0.12, U_STONE, Vector3.ZERO, 7)
	for i in 5:
		var d := Vector2.from_angle(i * 1.257) * (0.36 if i > 0 else 0.0)
		var h := 0.7 if i == 0 else 0.26 + 0.11 * (i % 3)
		b.cyl(Vector3(d.x, 0.1 + h * 0.5, d.y), 0.1, h, U_BONE, Vector3.ZERO, 6)
		b.crystal(Vector3(d.x, 0.1 + h, d.y), 0.07, 0.3, Color(U_SOUL if i % 2 == 0 else U_FIRE.lightened(0.2), 0.35), Vector3.ZERO, true)


static func _halberds(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.16, 0), Vector3(1.6, 0.32, 0.6), U_STONE)
	b.box(Vector3(0, 1.1, 0), Vector3(1.7, 0.12, 0.16), U_COPPER)
	for i in 3:
		var x := (i - 1) * 0.55
		b.limb([Vector3(x, 0.2, 0), Vector3(x * 1.25, 2.3, 0.05)], 0.05, 0.05, U_WINE.lightened(0.1), false, 5)
		b.crystal(Vector3(x * 1.25, 2.25, 0.05), 0.11, 0.62, Color("b8b2c6"))
		b.box(Vector3(x * 1.25 + 0.17, 2.18, 0.05), Vector3(0.32, 0.36, 0.05), Color("9a94aa"), Vector3(0, 0, 20))
		b.box(Vector3(x * 1.24, 2.02, 0.05), Vector3(0.14, 0.1, 0.14), U_GOLD)


static func _scroll_post(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.14, 0), Vector3(1.0, 0.28, 0.7), U_STONE)
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * 0.42, 1.0, 0), Vector3(0.12, 1.8, 0.12), U_DARK.lightened(0.1))
	b.box(Vector3(0, 1.95, 0), Vector3(1.35, 0.14, 0.2), U_GOLD)
	b.cloth(Vector3(0, 1.25, 0.02), Vector3(0.6, 1.25, 0.03), Color("e8d6ac"), JapanKit.hanging_weight(1.9, 2.4))
	b.box(Vector3(0, 1.72, 0.05), Vector3(0.72, 0.1, 0.1), U_WINE.lightened(0.1))
	b.box(Vector3(0, 0.62, 0.05), Vector3(0.72, 0.1, 0.1), U_WINE.lightened(0.1))
	b.ball(Vector3(0, 0.95, 0.06), Vector3(0.24, 0.24, 0.06), U_LILY)
