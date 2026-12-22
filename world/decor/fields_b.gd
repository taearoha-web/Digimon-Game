extends RefCounted
## Decorations of four hunting fields (see [MapDecor], [DecorKit]): the volcano, the blood
## moon graveyard, the poison swamp and the thunder peaks. The four share one plan, so they
## read as one country: a painted ground (soft dark and pale tones that break the single
## colour of the field), a lit trail with two gates, one scene per camp on its far side from
## the camera, a court for the boss, two colossal landmarks past the rim and a rim of
## middle-sized pieces that closes the field.

## The trail through the field and the point where each outer camp's side trail leaves it
## (as Zone lays them).
const TRAIL := [Vector2(-74, 0), Vector2(-20, 4), Vector2(0, -2), Vector2(26, 6), Vector2(74, 0)]
const BOSS := Vector3(30, 0, 26)
## Where each camp's own scene stands from the middle of the camp, and the room it takes:
## always clear of the trails, the brook and the neighbours; north of it when there is room.
const SCENES := [Vector3(0, -16, 5.5), Vector3(13, -7.5, 4.5), Vector3(-3.9, -14.5, 5.5), Vector3(13, -7.5, 4.5), Vector3(0, -16, 5.5),
	Vector3(3.9, -14.5, 5.0), Vector3(0, -15, 5.5), Vector3(0, -15, 5.5), Vector3(-7.5, -13, 5.5)]
## Heights of what lies flat on the floor: the tones, then the stones and marks; all under
## the skills' range marks (0.045), which must never be covered.
const TONE_Y := 0.018
const FLAT_Y := 0.027
const MARK_Y := 0.034

static var _tone_mat: StandardMaterial3D


static func build(k: DecorKit) -> void:
	match k.zone_id:
		&"volcano": await _volcano(k)
		&"graveyard": await _graveyard(k)
		&"swamp": await _swamp(k)
		&"storm": await _storm(k)


# ---------------------------------------------------------------- the shared plan

## Soft tones painted on the ground: one see-through mesh for the whole map, under every
## other mark on the floor.
class Tone:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var idx := PackedInt32Array()

	## A soft-edged blot, uneven like a stain.
	func blot(x: float, z: float, rx: float, rz: float, color: Color, alpha: float, rng: RandomNumberGenerator, core := 0.5) -> void:
		var base := v.size()
		var sides := 14
		var turn := rng.randf() * TAU
		v.append(Vector3(x, TONE_Y, z))
		c.append(Color(color, alpha))
		for i in sides:
			var a := TAU * float(i) / float(sides)
			var w := rng.randf_range(0.8, 1.15)
			var o := Vector2(cos(a) * rx * w, sin(a) * rz * w).rotated(turn)
			v.append(Vector3(x + o.x * core, TONE_Y, z + o.y * core))
			c.append(Color(color, alpha))
			v.append(Vector3(x + o.x, TONE_Y, z + o.y))
			c.append(Color(color, 0.0))
		for i in sides:
			var a := base + 1 + i * 2
			var b := base + 1 + ((i + 1) % sides) * 2
			idx.append_array(PackedInt32Array([base, a, b, a, a + 1, b, b, a + 1, b + 1]))

	## A soft-edged ring.
	func ring(x: float, z: float, r: float, w: float, color: Color, alpha: float, sides := 32) -> void:
		var base := v.size()
		for i in sides:
			var a := TAU * float(i) / float(sides)
			var o := Vector3(cos(a), 0, sin(a))
			for t in [[-1.0, 0.0], [0.0, 1.0], [1.0, 0.0]]:
				v.append(Vector3(x, TONE_Y, z) + o * (r + w * float(t[0])))
				c.append(Color(color, alpha * float(t[1])))
		for i in sides:
			var a := base + i * 3
			var b := base + ((i + 1) % sides) * 3
			for t in 2:
				idx.append_array(PackedInt32Array([a + t, a + t + 1, b + t, b + t, a + t + 1, b + t + 1]))

	## A soft-edged band along `points` (x, z), `w` wide.
	func band(points: Array, w: float, color: Color, alpha: float) -> void:
		var base := v.size()
		for i in points.size():
			var p: Vector2 = points[i]
			var along: Vector2 = ((points[mini(i + 1, points.size() - 1)] as Vector2) - (points[maxi(i - 1, 0)] as Vector2)).normalized()
			var side := Vector2(-along.y, along.x) * w * 0.5
			var ends := 0.0 if i == 0 or i == points.size() - 1 else 1.0
			for t in [[-1.0, 0.0], [0.0, 1.0], [1.0, 0.0]]:
				var q := p + side * float(t[0])
				v.append(Vector3(q.x, TONE_Y, q.y))
				c.append(Color(color, alpha * float(t[1]) * ends))
		for i in points.size() - 1:
			var a := base + i * 3
			for t in 2:
				idx.append_array(PackedInt32Array([a + t, a + t + 1, a + t + 3, a + t + 3, a + t + 1, a + t + 4]))


static func _lay(k: DecorKit, tone: Tone) -> void:
	if _tone_mat == null:
		_tone_mat = StandardMaterial3D.new()
		_tone_mat.vertex_color_use_as_albedo = true
		_tone_mat.vertex_color_is_srgb = true
		_tone_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_tone_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_tone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_tone_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_tone_mat.render_priority = -40
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = tone.v
	a[Mesh.ARRAY_COLOR] = tone.c
	a[Mesh.ARRAY_INDEX] = tone.idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	mesh.surface_set_material(0, _tone_mat)
	var node := MeshInstance3D.new()
	node.name = "GroundTones"
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k.root.add_child(node)


static func _trail_z(x: float) -> float:
	for i in TRAIL.size() - 1:
		var a: Vector2 = TRAIL[i]
		var b: Vector2 = TRAIL[i + 1]
		if x <= b.x:
			return lerpf(a.y, b.y, clampf((x - a.x) / (b.x - a.x), 0.0, 1.0))
	return 0.0


## Every way of this field as a list of [from, to] legs: the trail and the side trails.
static func _legs(k: DecorKit) -> Array:
	var out := []
	for i in TRAIL.size() - 1:
		out.append([TRAIL[i], TRAIL[i + 1]])
	for camp in k.data.camps:
		if not camp.get("outer", false):
			continue
		var to: Vector2 = camp.pos
		var from: Vector2 = TRAIL[0]
		for p in TRAIL:
			if (p as Vector2).distance_to(to) < from.distance_to(to):
				from = p
		var mid := from.lerp(to, 0.5) + Vector2(3, -3)
		out.append([from, mid])
		out.append([mid, to])
	return out


## True when a circle of `r` at (x, z) keeps off the ways, the spawn, the portals and the
## brook (the camps themselves are not looked at: for the pieces of their rings).
static func _off_ways(k: DecorKit, legs: Array, x: float, z: float, r: float) -> bool:
	var p := Vector2(x, z)
	for leg in legs:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, leg[0], leg[1])) < r + 2.0:
			return false
	for c in [Vector3(-66, 0, 6), Vector3(66, 0, 6), Vector3(-62.5, -5, 3), Vector3(64, -6, 3), Vector3(41.4, 35.9, 6)]:
		if p.distance_to(Vector2(c.x, c.y)) < r + c.z:
			return false
	return p.length() < k.radius - 1.0 and PropDressing.is_free(p, r, k.water)


## Lamps or posts along both sides of the trail, facing it, every `step` metres.
static func _along_trail(k: DecorKit, legs: Array, step: float, off: float, both := false) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	var x := -57.0
	var side := 1.0
	while x < 58.0:
		for s in ([side, -side] if both else [side]):
			var z := _trail_z(x) + off * float(s)
			if _off_ways(k, legs, x, z, 0.8):
				out.append(Transform3D(Basis(Vector3.UP, PI if float(s) > 0.0 else 0.0), Vector3(x, 0, z)))
		side = -side
		x += step
	return out


## The places of a camp's ring: `count` round it, `out` metres past its edge, local to the
## camp's middle and facing it; those on a way or on the camp's own scene are left out.
static func _ring(k: DecorKit, legs: Array, i: int, count: int, out := 1.2, r := 0.9, from := 0.2) -> Array[Transform3D]:
	var list: Array[Transform3D] = []
	var camp: Dictionary = k.data.camps[i]
	var scene: Vector3 = SCENES[i]
	for j in count:
		var a := from + TAU * float(j) / float(count)
		var p := Vector2(cos(a), sin(a)) * (float(camp.radius) + out)
		if p.distance_to(Vector2(scene.x, scene.y)) < scene.z + r - 1.0 or p.distance_to(Vector2(-float(camp.radius) + 1.0, 0)) < 2.4:
			continue
		if _off_ways(k, legs, p.x + camp.pos.x, p.y + camp.pos.y, r):
			list.append(Transform3D(Basis(Vector3.UP, -a - PI * 0.5), Vector3(p.x, 0, p.y)))
	return list


## Keeps the zone's trees and the kit's own spots off the camps' scenes.
static func _claim_scenes(k: DecorKit) -> void:
	for i in mini(SCENES.size(), k.data.camps.size()):
		var s: Vector3 = SCENES[i]
		k.claim(k.data.camps[i].pos.x + s.x, k.data.camps[i].pos.y + s.y, s.z)
	k.claim(BOSS.x, BOSS.z, 13.5)
	k.claim(41.4, 35.9, 7.0)
	k.claim(-62.5, -5.0, 3.0)
	k.claim(64.0, -6.0, 3.0)


## A camp as one mesh about its middle: `scene` draws at the camp's scene place, `piece`
## at every place of its ring; flat marks of the map's own lie inside it.
static func _camp(k: DecorKit, legs: Array, i: int, scene: Callable, piece := Callable(), count := 0, out := 1.2, r := 0.9) -> void:
	var camp: Dictionary = k.data.camps[i]
	var s: Vector3 = SCENES[i]
	var scene_node := k.site("Camp%d" % i, Vector3(camp.pos.x, 0, camp.pos.y), 0.0, func(b: DecorKit.Brush):
		if k.q > 0:
			_camp_floor(k, b, i)
		# Two scenes stand south of the trail, before the camera: kept low.
		_at(b, Vector3(s.x, 0, s.y), atan2(-s.x, -s.y), 0.76 if i in [1, 3] else 1.0, scene)
		if piece.is_valid():
			var places := _ring(k, legs, i, count if k.q > 0 else int(count * 0.6), out, r)
			for j in places.size():
				var keep := b.xform
				b.xform = keep * places[j]
				piece.call(b, j)
				b.xform = keep, 64.0)
	DecorKit.see_through(scene_node.mesh)


## What lies flat inside a camp, off its trail: islands of basalt tiles, a broken ring of
## flagstones, lily pads and petals, or a ring of copper and slate.
static func _camp_floor(k: DecorKit, b: DecorKit.Brush, i: int) -> void:
	var r: float = k.data.camps[i].radius
	var turn := float(i) * 0.9
	# The mages keep a circle of runes in their yards.
	if i in [4, 8] and k.zone_id != &"swamp":
		_rune_circle(b, Vector3(0, MARK_Y, 0), r * 0.52, {&"volcano": Color(LAVA, 0.5), &"graveyard": Color(Color("8cf05a") if i == 4 else BLOOD, 0.5)}.get(k.zone_id, Color(VOLT, 0.5)), 5 + i / 4)
	match k.zone_id:
		&"volcano":
			for j in 4:
				var a := turn + TAU * (float(j) + 0.3 * sin(float(j) * 2.0 + i)) / 4.0
				var d := r * (0.62 + 0.1 * (j % 2))
				_tiles(b, Vector3(cos(a) * d, FLAT_Y, sin(a) * d), 2.5 + 0.5 * (j % 3), 0.72, 0.06, 0.72, [Color("262028"), Color("37303a"), Color("6a6470")])
		&"graveyard":
			for j in 20:
				if (j * 7 + i * 3) % 5 > 0:
					var a := turn + TAU * float(j) / 20.0
					_flag(b, Vector3(0, FLAT_Y, 0), r * 0.66, r * 0.66 + 0.85, a, a + 0.27, [TOMB_STONE.darkened(0.3), NIGHT_STONE.lightened(0.05), TOMB_STONE.darkened(0.42)][j % 3], false, SurfaceKit.KIND_STONE)
				if (j * 3 + i) % 4 == 0:
					var a := turn + TAU * (float(j) + 0.4) / 20.0
					_flag(b, Vector3(0, FLAT_Y, 0), r * 0.34, r * 0.34 + 0.7, a, a + 0.4, NIGHT_STONE.lightened(0.08), false, SurfaceKit.KIND_STONE)
		&"swamp":
			for j in 9:
				var a := turn + float(j) * 2.4
				var d := r * (0.3 + 0.065 * j)
				var at := Vector3(cos(a) * d, FLAT_Y - 0.045 + 0.002 * j, sin(a) * d)
				_flag(b, at + Vector3(0, 0.045, 0), 0.0, 0.45 + 0.22 * (j % 3), a, a + 5.6, [Color("3f7a3c"), Color("2f6238"), Color("5a8f3c")][j % 3])
				if j % 3 == 0:
					for t in 4:
						_petal(b, Vector3(at.x + cos(t * 1.9) * 0.9, MARK_Y, at.z + sin(t * 1.9) * 0.8), a + t * 1.3, 0.0, 0.42, 0.2, LOTUS)
		&"storm":
			for j in 6:
				var a := turn + TAU * float(j) / 6.0
				_flag(b, Vector3(0, FLAT_Y, 0), r * 0.68, r * 0.68 + 0.2, a, a + 0.8, COPPER.darkened(0.38))
				_flag(b, Vector3(0, FLAT_Y, 0), r * 0.68 + 0.4, r * 0.68 + 1.0, a + 0.1, a + 0.7, SLATE_PALE.darkened(0.3) if j % 2 == 0 else SLATE, false, SurfaceKit.KIND_STONE)


## One MultiMesh over the whole map (its ends are far apart: always drawn while any part is
## in view), one for each half of it with `halves`, or, for what stands
## round the rim, one for each of its four `sides` (so that the middle of the field draws none).
static func _many(k: DecorKit, label: String, draw: Callable, at: Array[Transform3D], tints: Array[Color] = [], halves := false, sides := false) -> void:
	var parts := [at]
	if halves:
		parts = [at.filter(func(t: Transform3D): return t.origin.x < 0.0), at.filter(func(t: Transform3D): return t.origin.x >= 0.0)]
	elif sides:
		parts = []
		for i in 4:
			parts.append(at.filter(func(t: Transform3D): return posmod(roundi(Vector2(t.origin.x, t.origin.z).angle() / (PI * 0.5)), 4) == i))
	var b := DecorKit.Brush.new()
	draw.call(b)
	var mesh := b.mesh()
	if label.ends_with("Gates"):
		DecorKit.see_through(mesh)
	for part in parts:
		if (part as Array).is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = not tints.is_empty()
		mm.mesh = mesh
		mm.instance_count = part.size()
		for j in part.size():
			mm.set_instance_transform(j, part[j])
			if mm.use_colors:
				mm.set_instance_color(j, tints[j % tints.size()])
		var node := MultiMeshInstance3D.new()
		node.name = label
		node.multimesh = mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		k.root.add_child(node)


## The place of a landmark `out` metres past the playable edge at `a` radians, and its turn
## towards the middle of the field.
static func _landmark(k: DecorKit, label: String, a: float, out: float, draw: Callable) -> void:
	k.site(label, Vector3(cos(a), 0, sin(a)) * (k.radius + out), -a - PI * 0.5, draw, 0.0)


## A gate twice over the trail and once behind each portal, as one mesh.
static func _gates(k: DecorKit, draw: Callable, halves := false) -> void:
	var at: Array[Transform3D] = [Transform3D(Basis(Vector3.UP, -0.07), Vector3(-48, 0, _trail_z(-48))), Transform3D(Basis(Vector3.UP, PI + 0.04), Vector3(45, 0, _trail_z(45))),
		Transform3D(Basis.from_scale(Vector3.ONE * 1.25), Vector3(-77.5, 0, 0)), Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 1.25), Vector3(77.5, 0, 0))]
	_many(k, "Gates", draw, at, [], halves)


## Rim places without those before the portals' gates.
static func _rim(k: DecorKit, count: int, out: float, jitter: float, lo: float, hi: float) -> Array[Transform3D]:
	var list: Array[Transform3D] = []
	for t in k.rim(count, out, jitter):
		if absf(t.origin.z) > 11.0:
			list.append(t.scaled_local(Vector3.ONE * k.rng.randf_range(lo, hi)))
	return list


static func _at(b: DecorKit.Brush, pos: Vector3, yaw: float, s: float, draw: Callable) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), pos)
	draw.call(b)
	b.xform = keep


# ---------------------------------------------------------------- shapes of its own

## Triangles [a, b, c, outward hint] as one flat-shaded piece.
static func _facets(b: DecorKit.Brush, tris: Array, color: Color, glow := false, kind := SurfaceKit.KIND_STONE) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	for t in tris:
		var p0: Vector3 = t[0]
		var p1: Vector3 = t[1]
		var p2: Vector3 = t[2]
		var nn := (p2 - p0).cross(p1 - p0).normalized()
		if nn.dot(t[3]) < 0.0:
			nn = -nn
			var swap := p1
			p1 = p2
			p2 = swap
		for p in [p0, p1, p2]:
			idx.append(v.size())
			v.append(p)
			n.append(nn)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_INDEX] = idx
	b.add(arr, Transform3D.IDENTITY, color, glow, Callable(), kind)


## A faceted body turned about y through `rows` of (radius, height); `wob` deepens its
## gullies, `sides` 4 makes a square tower (turned to face z).
static func _lathe(b: DecorKit.Brush, at: Vector3, rows: Array, color: Color, sides := 10, wob := 0.0, kind := SurfaceKit.KIND_STONE, glow := false) -> void:
	var tris := []
	var pts := []
	var half := PI / float(sides)
	for r in rows.size():
		var row := []
		for i in sides:
			var a := TAU * float(i) / float(sides) + half
			var w := 1.0 + wob * (sin(float(i) * 2.4) * 0.6 + sin(float(i) * 4.1 + float(r) * 0.5) * 0.4)
			row.append(at + Vector3(cos(a) * rows[r].x * w, rows[r].y + wob * rows[r].x * 0.25 * sin(float(i) * 3.3 + float(r)), sin(a) * rows[r].x * w))
		pts.append(row)
	for r in rows.size() - 1:
		for i in sides:
			var j := (i + 1) % sides
			var a := TAU * (float(i) + 0.5) / float(sides) + half
			var hint := Vector3(cos(a), 0.0, sin(a))
			if absf(rows[r].x - rows[r + 1].x) > absf(rows[r].y - rows[r + 1].y) * 3.0:
				hint = Vector3(0, signf(rows[r].x - rows[r + 1].x), 0)
			tris.append([pts[r][i], pts[r][j], pts[r + 1][i], hint])
			if rows[r + 1].x > 0.001:
				tris.append([pts[r][j], pts[r + 1][j], pts[r + 1][i], hint])
	_facets(b, tris, color, glow, kind)


## An uneven flat slab lying on the ground, `h` thick: crust, ice, a pool, a paved court.
static func _slab(b: DecorKit.Brush, at: Vector3, rx: float, rz: float, h: float, color: Color, turn := 0.0, glow := false, kind := SurfaceKit.KIND_NONE, sides := 11) -> void:
	var tris := []
	var top := []
	var foot := []
	for i in sides:
		var a := TAU * float(i) / float(sides)
		var w := 0.9 + 0.13 * sin(float(i) * 2.7 + turn * 5.0) + 0.05 * sin(float(i) * 5.3)
		var o := Vector2(cos(a) * rx * w, sin(a) * rz * w).rotated(turn)
		top.append(at + Vector3(o.x, h, o.y))
		foot.append(at + Vector3(o.x * 1.05, 0, o.y * 1.05))
	for i in sides:
		var j := (i + 1) % sides
		tris.append([at + Vector3(0, h, 0), top[i], top[j], Vector3.UP])
		if h > 0.08 and not glow:
			var out: Vector3 = top[i] - at
			tris.append([top[i], foot[i], foot[j], out])
			tris.append([top[i], foot[j], top[j], out])
	_facets(b, tris, color, glow, kind)


## A flat band on the ground through `points`, thin at both ends: a glowing crack, a root's
## shadow, a painted line.
static func _strip(b: DecorKit.Brush, points: Array, w: float, color: Color, glow := true, y := MARK_Y) -> void:
	var tris := []
	var last := points.size() - 1
	var sides := []
	for i in points.size():
		var p: Vector2 = points[i]
		var along: Vector2 = ((points[mini(i + 1, last)] as Vector2) - (points[maxi(i - 1, 0)] as Vector2)).normalized()
		var ends := 0.12 if i == 0 or i == last else (0.75 + 0.25 * sin(float(i) * 2.1))
		var o := Vector2(-along.y, along.x) * w * 0.5 * ends
		sides.append([Vector3(p.x + o.x, y, p.y + o.y), Vector3(p.x - o.x, y, p.y - o.y)])
	for i in last:
		tris.append([sides[i][0], sides[i][1], sides[i + 1][0], Vector3.UP])
		tris.append([sides[i][1], sides[i + 1][1], sides[i + 1][0], Vector3.UP])
	_facets(b, tris, color, glow, SurfaceKit.KIND_NONE)


## A jagged line from `a` to `b2` in `steps` legs, swinging `swing` metres to its sides.
static func _jag(rng: RandomNumberGenerator, a: Vector2, b2: Vector2, steps: int, swing: float) -> Array:
	var out := []
	var side := (b2 - a).normalized().orthogonal()
	for i in steps + 1:
		var s := 0.0 if i == 0 or i == steps else rng.randf_range(-1.0, 1.0) * swing
		var t := (float(i) + (0.0 if i == 0 or i == steps else rng.randf_range(-0.35, 0.35))) / float(steps)
		out.append(a.lerp(b2, t) + side * s)
	return out


## A crack with fire in it from `a` to `z`: wide where it comes from, thin where it ends,
## with a side branch.
static func _crack(b: DecorKit.Brush, rng: RandomNumberGenerator, a: Vector2, z: Vector2, w: float, color: Color, core: Color) -> void:
	var line := _jag(rng, a, z, 8, w * 1.5)
	for part in [[line, w], [_jag(rng, line[3], (line[3] as Vector2).lerp(z, 0.5) + (z - a).orthogonal() * (0.3 if rng.randf() < 0.5 else -0.3), 4, w), w * 0.6]]:
		var points: Array = part[0]
		for lit in [false, true]:
			var tris := []
			var before := []
			for i in points.size():
				var t := float(i) / float(points.size() - 1)
				var o := (z - a).normalized().orthogonal() * float(part[1]) * (1.0 - t) * (0.75 + 0.25 * sin(float(i) * 2.3)) * (0.2 if lit else 0.5)
				var y := MARK_Y if lit else FLAT_Y
				var now := [Vector3(points[i].x + o.x, y, points[i].y + o.y), Vector3(points[i].x - o.x, y, points[i].y - o.y)]
				if i > 0:
					tris.append([before[0], before[1], now[0], Vector3.UP])
					tris.append([before[1], now[1], now[0], Vector3.UP])
				before = now
			_facets(b, tris, core if lit else color, true, SurfaceKit.KIND_NONE)


static func _flame(b: DecorKit.Brush, at: Vector3, s: float, outer := Color("ff7a22"), inner := Color("ffd873")) -> void:
	b.crystal(at, 0.2 * s, 0.85 * s, Color(outer, 0.3), Vector3.ZERO, true)
	b.crystal(at + Vector3(0.1, 0, 0.06) * s, 0.13 * s, 0.55 * s, Color(outer, 0.2), Vector3(14, 40, -16), true)
	b.crystal(at + Vector3(0, 0.02, 0.11) * s, 0.12 * s, 0.5 * s, Color(inner, 0.4), Vector3.ZERO, true)


## A lit crystal in two tones, so that it keeps its facets though it glows.
static func _gem(b: DecorKit.Brush, at: Vector3, r: float, h: float, color: Color, rot := Vector3.ZERO) -> void:
	b.crystal(at, r, h, Color(color.darkened(0.22), color.a), rot, true)
	b.crystal(at + Vector3(-0.16, 0.0, 0.42) * r, r * 0.68, h * 0.94, Color(color.lightened(0.3), color.a), rot, true)


## A flat ring (or an arc of it from `a0` to `a1`) on the ground.
static func _flag(b: DecorKit.Brush, at: Vector3, r0: float, r1: float, a0: float, a1: float, color: Color, glow := false, kind := SurfaceKit.KIND_NONE) -> void:
	var steps := maxi(1, int(ceil((a1 - a0) / 0.22)))
	var tris := []
	for i in steps:
		var a := lerpf(a0, a1, float(i) / float(steps))
		var c := lerpf(a0, a1, float(i + 1) / float(steps))
		var p := at + Vector3(cos(a), 0, sin(a)) * r0
		var q := at + Vector3(cos(c), 0, sin(c)) * r0
		var u := at + Vector3(cos(a), 0, sin(a)) * r1
		var v := at + Vector3(cos(c), 0, sin(c)) * r1
		tris.append([p, u, q, Vector3.UP])
		tris.append([q, u, v, Vector3.UP])
	_facets(b, tris, color, glow, kind)


## A flat pointed petal from `r0` to `r1` along `a`, `w` wide.
static func _petal(b: DecorKit.Brush, at: Vector3, a: float, r0: float, r1: float, w: float, color: Color, glow := false) -> void:
	var o := Vector3(cos(a), 0, sin(a))
	var n := Vector3(-o.z, 0, o.x) * w * 0.5
	var foot := at + o * r0
	var tip := at + o * r1
	var tris := []
	for s in [-1.0, 1.0]:
		var m1: Vector3 = at + o * lerpf(r0, r1, 0.35) + n * s * 0.9
		var m2: Vector3 = at + o * lerpf(r0, r1, 0.65) + n * s
		tris.append([foot, m1, m2, Vector3.UP])
		tris.append([foot, m2, tip, Vector3.UP])
	_facets(b, tris, color, glow, SurfaceKit.KIND_NONE)


## Six-sided flat tiles over a disc of radius `r`, `size` from middle to corner, `keep`
## chooses them (a hash of the tile, 0..1) and `colors` shades them.
static func _tiles(b: DecorKit.Brush, at: Vector3, r: float, size: float, gap: float, keep: float, colors: Array) -> void:
	var by_color := []
	for c in colors:
		by_color.append([])
	var n := int(r / (size * 1.5)) + 1
	for i in range(-n, n + 1):
		for j in range(-n * 2, n * 2 + 1):
			var p := Vector3(size * 1.5 * i, 0, size * 1.732 * (float(j) + 0.5 * float(absi(i) % 2)))
			var dice := fposmod(sin(float(i) * 12.9 + float(j) * 78.2 + at.x) * 437.5, 1.0)
			if p.length() > r - size * 0.4 or dice > keep:
				continue
			var tris: Array = by_color[int(dice * 97.0) % colors.size()]
			for s in 6:
				var a := TAU * float(s) / 6.0
				var c := TAU * float(s + 1) / 6.0
				tris.append([at + p, at + p + Vector3(cos(a), 0, sin(a)) * (size - gap), at + p + Vector3(cos(c), 0, sin(c)) * (size - gap), Vector3.UP])
	for i in colors.size():
		if not by_color[i].is_empty():
			_facets(b, by_color[i], colors[i], false, SurfaceKit.KIND_STONE)


## The paved edge of a boss's court: flat stones round it.
static func _kerb(b: DecorKit.Brush, r: float, w: float, count: int, colors: Array, kind := SurfaceKit.KIND_STONE) -> void:
	for i in count:
		var a := TAU * float(i) / float(count)
		_flag(b, Vector3(0, FLAT_Y, 0), r - w * 0.5, r + w * 0.5, a, a + TAU / float(count) * 0.88, colors[i % colors.size()], false, kind)


## A hanging chain of square links from `a` to `b2`.
static func _chain(b: DecorKit.Brush, a: Vector3, b2: Vector3, sag: float, links: int, size: float, color: Color) -> void:
	for i in links:
		var t0 := float(i) / float(links)
		var t1 := float(i + 1) / float(links)
		var p := a.lerp(b2, t0) - Vector3(0, sag * 4.0 * t0 * (1.0 - t0), 0)
		var q := a.lerp(b2, t1) - Vector3(0, sag * 4.0 * t1 * (1.0 - t1), 0)
		var d := q - p
		var yaw := rad_to_deg(atan2(d.x, d.z))
		var pitch := -rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))
		var flat := Vector3(size, size * 0.35, d.length() * 1.15) if i % 2 == 0 else Vector3(size * 0.35, size, d.length() * 1.15)
		b.box((p + q) * 0.5, flat, color, Vector3(pitch, yaw, 0))


static func _skull(b: DecorKit.Brush, color: Color, eye: Color, horns := false) -> void:
	b.ball(Vector3(0, 0.62, -0.05), Vector3(1.0, 0.95, 1.1), color)
	b.box(Vector3(0, 0.24, 0.3), Vector3(0.62, 0.34, 0.55), color.darkened(0.08))
	b.box(Vector3(0, 0.1, 0.34), Vector3(0.5, 0.12, 0.5), color.darkened(0.25))
	for s in [-1.0, 1.0]:
		b.rock(Vector3(0.24 * s, 0.6, 0.42), Vector3(0.34, 0.36, 0.26), Color("1a1216"))
		b.shape("crystal", Vector3(0.24 * s, 0.6, 0.55), Vector3(0.14, 0.16, 0.12), eye, Vector3.ZERO, true)
		if horns:
			b.limb([Vector3(0.4 * s, 0.85, -0.1), Vector3(0.85 * s, 1.1, -0.1), Vector3(1.05 * s, 1.55, 0.1)], 0.16, 0.03, color.darkened(0.3), false, 5)


## A curved rib, tusk or claw standing at `at`, leaning to `to` (local), `h` tall.
static func _rib(b: DecorKit.Brush, at: Vector3, to: Vector3, h: float, r: float, color: Color) -> void:
	b.limb([at, at + Vector3(-to.x * 0.12, h * 0.4, -to.z * 0.12), at + Vector3(to.x * 0.25, h * 0.8, to.z * 0.25), at + to + Vector3(0, h, 0)], r, r * 0.25, color, false, 6, SurfaceKit.KIND_STONE)


## A leafless crooked tree, `h` tall.
static func _bare_tree(b: DecorKit.Brush, rng: RandomNumberGenerator, h: float, color: Color, boughs := 5) -> Array:
	var tips := []
	var lean := Vector3(rng.randf_range(-0.12, 0.12), 0, rng.randf_range(-0.12, 0.12)) * h
	var top := Vector3(lean.x * 1.4, h * 0.62, lean.z * 1.4)
	b.limb([Vector3.ZERO, Vector3(-lean.x * 0.4, h * 0.28, lean.z * 0.5), top], h * 0.065, h * 0.035, color, false, 6, SurfaceKit.KIND_WOOD)
	for i in 3:
		var a := TAU * float(i) / 3.0 + 0.4
		b.limb([Vector3(0, h * 0.06, 0), Vector3(cos(a) * h * 0.09, 0.02, sin(a) * h * 0.09)], h * 0.04, h * 0.008, color, false, 4)
	for i in boughs:
		var a := TAU * float(i) / float(boughs) + rng.randf_range(-0.4, 0.4)
		var out := Vector3(cos(a), 0, sin(a)) * h * rng.randf_range(0.2, 0.34)
		var from := top * rng.randf_range(0.72, 1.0)
		var tip := from + out + Vector3(0, h * rng.randf_range(0.18, 0.4), 0)
		b.limb([from, from + out * 0.65 + Vector3(0, h * 0.06, 0), tip], h * 0.03, h * 0.006, color, false, 4)
		b.limb([from + out * 0.65 + Vector3(0, h * 0.06, 0), from + out * 1.35 + Vector3(0, h * 0.1, 0)], h * 0.016, h * 0.004, color, false, 4)
		tips.append(from + out * 0.65 + Vector3(0, h * 0.06, 0))
	return tips


## A cave mouth `w` wide of boulders round a dark hollow that glows from within.
static func _cave(b: DecorKit.Brush, w: float, h: float, rock: Color, light: Color) -> void:
	b.rock(Vector3(0, h * 0.42, -w * 0.42), Vector3(w * 1.5, h * 1.35, w * 0.8), rock.darkened(0.25), Vector3(0, 20, 0))
	b.box(Vector3(0, h * 0.35, 0.05), Vector3(w * 0.72, h * 0.8, 0.3), Color("0e0a0d"))
	_slab(b, Vector3(0, 0.05, 0.75), w * 0.34, 0.95, 0.02, light, 0.4, true)
	var stones := 9
	for i in stones:
		var a := PI * float(i) / float(stones - 1)
		var big := 1.0 + 0.3 * sin(float(i) * 2.3)
		b.rock(Vector3(cos(a) * w * 0.48, sin(a) * h * 0.86 + 0.2, 0.35 - 0.3 * sin(a)), Vector3(w * 0.3, h * 0.36, w * 0.34) * big, rock.lightened(0.05 * (i % 3)), Vector3(i * 31.0, i * 47.0, i * 13.0))
	for i in 5:
		b.cone(Vector3((float(i) - 2.0) * w * 0.13, h * 0.68 - 0.1 * absf(float(i) - 2.0), 0.4), 0.14 + 0.04 * (i % 2), 0.7 + 0.3 * (i % 2), rock.lightened(0.1), Vector3(180, 0, 0))


static func _bat(b: DecorKit.Brush, at: Vector3, s: float, yaw: float, color: Color, eye: Color) -> void:
	_at(b, at, yaw, s, func(c: DecorKit.Brush):
		c.ball(Vector3.ZERO, Vector3(0.36, 0.42, 0.36), color)
		for m in [-1.0, 1.0]:
			c.leaf(Vector3(0.1 * m, 0.05, 0), 0.5, 1.05, color.lightened(0.08), Vector3(-18, 78 * m, 0))
			c.leaf(Vector3(0.1 * m, 0, 0), 0.42, 0.75, color, Vector3(8, 112 * m, 0))
			c.cone(Vector3(0.11 * m, 0.24, 0), 0.07, 0.2, color)
			c.ball(Vector3(0.08 * m, 0.06, 0.16), Vector3.ONE * 0.08, eye, true))


## A war banner: a pole, a crossbar with caps, a swaying cloth with a trim and a round crest.
static func _banner(b: DecorKit.Brush, h: float, color: Color, trim: Color, pole: Color) -> void:
	b.cyl(Vector3(0, h * 0.5, 0), 0.07, h, pole, Vector3.ZERO, 6)
	b.cone(Vector3(0, h + 0.2, 0), 0.13, 0.45, trim)
	b.box(Vector3(0, h * 0.93, 0.06), Vector3(1.25, 0.09, 0.09), pole)
	var free := JapanKit.hanging_weight(h * 0.93, h * 0.6)
	b.cloth(Vector3(0, h * 0.66, 0.1), Vector3(1.05, h * 0.52, 0.03), color, free)
	b.cloth(Vector3(0, h * 0.42, 0.12), Vector3(1.05, 0.12, 0.03), trim, free)
	b.cloth(Vector3(0, h * 0.72, 0.13), Vector3(0.46, 0.46, 0.03), trim, free, Vector3(0, 0, 45))


## A hide tent: a cone of skins on crossed poles, its door dark, stitched bands round it.
static func _tent(b: DecorKit.Brush, r: float, h: float, hide: Color, pole: Color) -> void:
	_lathe(b, Vector3.ZERO, [Vector2(r, 0), Vector2(r * 0.62, h * 0.4), Vector2(r * 0.16, h * 0.92)], hide, 8, 0.02, SurfaceKit.KIND_NONE)
	_lathe(b, Vector3.ZERO, [Vector2(r * 0.9, h * 0.14), Vector2(r * 0.8, h * 0.27)], hide.darkened(0.35), 8, 0.02, SurfaceKit.KIND_NONE)
	for i in 4:
		var a := TAU * float(i) / 4.0 + 0.5
		b.limb([Vector3(cos(a) * r * 0.2, h * 0.85, sin(a) * r * 0.2), Vector3(-cos(a) * r * 0.22, h * 1.22, -sin(a) * r * 0.22)], 0.06, 0.04, pole, false, 4)
	_facets(b, [[Vector3(-r * 0.36, 0, r * 0.95), Vector3(r * 0.36, 0, r * 0.95), Vector3(0, h * 0.56, r * 0.5), Vector3(0, 0, 1)]], Color("120c0e"), false, SurfaceKit.KIND_NONE)


## The stump of a round stone tower on steps, broken at the top, with lit windows.
static func _tower(b: DecorKit.Brush, r: float, h: float, stone: Color, light: Color, broken := true) -> void:
	_lathe(b, Vector3.ZERO, [Vector2(r * 1.45, 0), Vector2(r * 1.4, 0.35), Vector2(r * 1.2, 0.36), Vector2(r * 1.16, 0.75), Vector2(r, 0.76)], stone.lightened(0.12), 12)
	_lathe(b, Vector3.ZERO, [Vector2(r, 0.7), Vector2(r * 0.84, h * 0.82)], stone, 12)
	_lathe(b, Vector3.ZERO, [Vector2(r * 0.93, h * 0.4), Vector2(r * 1.02, h * 0.42), Vector2(r * 1.0, h * 0.49), Vector2(r * 0.9, h * 0.5)], stone.lightened(0.2), 12)
	b.cyl(Vector3(0, h * 0.8, 0), r * 0.8, 0.1, Color("120e14"), Vector3.ZERO, 12)
	for i in 9:
		var a := TAU * float(i) / 9.0
		var tall := h * (0.14 + 0.13 * absf(sin(float(i) * 1.7))) if broken else h * 0.14
		b.box(Vector3(cos(a) * r * 0.86, h * 0.8 + tall * 0.5, sin(a) * r * 0.86), Vector3(r * 0.42, tall, r * 0.26), stone.lightened(0.06 * (i % 3)), Vector3(0, -rad_to_deg(a) + 90.0, 0))
	for i in 3:
		var a := PI * 0.5 + (float(i) - 1.0) * 0.8
		var p := Vector3(cos(a) * r * 0.93, h * (0.58 + 0.06 * i), sin(a) * r * 0.93)
		b.box(p, Vector3(0.42, 0.95, 0.12), light, Vector3(0, -rad_to_deg(a) + 90.0, 0), true)
	b.box(Vector3(0, 1.45, r * 0.98), Vector3(1.0, 1.5, 0.2), Color("150f14"))
	b.box(Vector3(0, 2.3, r * 0.99), Vector3(1.35, 0.25, 0.3), stone.lightened(0.25))


## A circle of runes on the ground: two thin rings, spokes and marks between them.
static func _rune_circle(b: DecorKit.Brush, at: Vector3, r: float, color: Color, points := 5) -> void:
	_flag(b, at, r - 0.1, r, 0.0, TAU, color, true)
	_flag(b, at, r * 0.72 - 0.07, r * 0.72, 0.0, TAU, color, true)
	for i in points:
		var a := TAU * float(i) / float(points)
		var c := TAU * float(i + 2) / float(points)
		_strip(b, [Vector2(at.x + cos(a) * r * 0.72, at.z + sin(a) * r * 0.72), Vector2(at.x + (cos(a) + cos(c)) * r * 0.36, at.z + (sin(a) + sin(c)) * r * 0.36), Vector2(at.x + cos(c) * r * 0.72, at.z + sin(c) * r * 0.72)], 0.12, color)


# ---------------------------------------------------------------- the volcano

const BASALT := Color("2c2830")
const BASALT_MID := Color("46424e")
const BASALT_PALE := Color("7d7f90")
const ASH := Color("a9b2c4")
const BONE := Color("e2dccf")
const IRON := Color("23222c")
const BRONZE := Color("a87a48")
const LAVA := Color("ff6f1c")
const HOT := Color("ffc24a")
const CRIMSON := Color("8c1c26")


static func _volcano(k: DecorKit) -> void:
	var legs := _legs(k)
	_claim_scenes(k)
	var rng := k.rng
	# The ground: charred crust between the ways, pale ash where the ghosts live.
	var tone := Tone.new()
	_wash(k, tone, Color("17121a"), 0.88, Color("878a98"), 0.5)
	var cracks: Array = []
	for f in [[Vector2(-14, 63), Vector2(22, 47)], [Vector2(-60, 26), Vector2(-43, 8)], [Vector2(-36, -58), Vector2(-20, -40)], [Vector2(40, -8), Vector2(62, 16)], [Vector2(24, 62), Vector2(48, 46)], [Vector2(-52, -14), Vector2(-40, -4)]]:
		cracks.append(_jag(rng, f[0], f[1], 11, 1.7))
	for c in cracks:
		tone.band(c, 7.0, Color("120b0f"), 0.82)
	for i in [1, 6]:
		tone.blot(k.data.camps[i].pos.x, k.data.camps[i].pos.y, 9.5, 8.5, Color("a39c9e"), 0.5, rng, 0.6)
	tone.blot(BOSS.x, BOSS.z, 13, 13, Color("0e090d"), 0.85, rng, 0.72)
	_shade_scenes(k, tone, Color("0c0709"))
	_lay(k, tone)
	await k.pace()
	# Everything that burns on the ground, and its light: one mesh for the map.
	var pools := k.spots(k.n(7, 3), 3.2, 16.0)
	k.site("LavaGround", Vector3.ZERO, 0.0, func(b: DecorKit.Brush):
		# Fine cracks inside the camps of fire.
		for i in ([0, 2, 5, 8] if k.q > 0 else []):
			var c := Vector2(k.data.camps[i].pos)
			for j in 5:
				var a := TAU * (float(j) + rng.randf_range(0.0, 0.7)) / 5.0
				_crack(b, rng, c + Vector2(cos(a), sin(a)) * rng.randf_range(8.6, 10.0), c + Vector2(cos(a + 0.35), sin(a + 0.35)) * rng.randf_range(2.6, 5.2), rng.randf_range(0.5, 0.85), Color(LAVA, 0.6), Color(HOT, 0.7))
		for c in cracks:
			_strip(b, c, 1.0, Color(LAVA, 0.6), true, FLAT_Y)
			_strip(b, c, 0.4, Color(HOT, 0.7))
		for i in pools.size():
			var p := pools[i]
			_slab(b, p + Vector3(0, 0.06, 0), 2.3, 1.7, 0.02, Color(LAVA, 0.6), i * 1.3, true)
			_slab(b, p + Vector3(0.2, 0.09, 0.1), 1.3, 0.9, 0.02, Color(HOT, 0.6), i * 1.9, true)
			b.pool(p + Vector3(0, 0.12, 0), 5.0, LAVA, 0.3)
		for t in _along_trail(k, legs, 14.0, 4.0):
			b.pool(t.origin + Vector3(0, 0.1, 0), 3.4, Color("ff8a3a"), 0.32)
		b.pool(BOSS + Vector3(0, 0.1, 0), 11.0, LAVA, 0.22, 24), 0.0)
	_many(k, "Braziers", func(b: DecorKit.Brush):
		b.cyl(Vector3(0, 0.12, 0), 0.62, 0.24, BASALT_MID, Vector3.ZERO, 6)
		for i in 3:
			var a := TAU * float(i) / 3.0
			b.limb([Vector3(cos(a) * 0.5, 0.2, sin(a) * 0.5), Vector3(cos(a) * 0.16, 1.0, sin(a) * 0.16), Vector3(cos(a) * 0.42, 1.65, sin(a) * 0.42)], 0.07, 0.05, IRON, false, 5)
		b.shape("dome", Vector3(0, 1.72, 0), Vector3(1.15, 1.1, 1.15), IRON, Vector3(180, 0, 0))
		b.ring(Vector3(0, 1.72, 0), 0.56, 0.12, BRONZE)
		_flame(b, Vector3(0, 1.62, 0), 1.35), _along_trail(k, legs, 14.0, 4.0))
	await k.pace()
	# Cooled crust, columns and black glass between the camps.
	var rims: Array[Transform3D] = []
	for i in pools.size():
		rims.append(Transform3D(Basis(Vector3.UP, i * 1.3), pools[i]))
	_many(k, "LavaRims", func(b: DecorKit.Brush):
		for i in 11:
			var a := TAU * float(i) / 11.0
			b.rock(Vector3(cos(a) * 2.35, 0.1, sin(a) * 1.8), Vector3(1.1, 0.45 + 0.35 * (i % 3), 0.8), BASALT.lightened(0.05 * (i % 2)), Vector3(0, i * 40.0, 8)), rims)
	var columns: Array[Transform3D] = []
	for p in k.spots(k.n(12, 5), 2.2, 14.0):
		columns.append(k.put(p, rng.randf_range(0.8, 1.15)))
	_many(k, "Columns", func(b: DecorKit.Brush):
		_columns(b, [1.9, 1.2, 1.55, 0.7, 0.9, 0.4, 1.35], 0.52), columns)
	var glass: Array[Transform3D] = []
	for p in k.spots(k.n(12, 5), 1.7, 12.0):
		glass.append(k.put(p, rng.randf_range(0.8, 1.3)))
	_many(k, "Obsidian", func(b: DecorKit.Brush):
		for s in [[0.0, 0.0, 0.42, 2.1, 6, 0], [0.6, 0.2, 0.3, 1.4, 24, 60], [-0.55, 0.25, 0.28, 1.2, 26, -70], [0.1, -0.6, 0.26, 1.1, 24, 170], [-0.3, 0.7, 0.2, 0.7, 34, -20]]:
			b.crystal(Vector3(s[0], -0.05, s[1]), s[2], s[3], Color("1b1524"), Vector3(s[4], s[5], 0))
			b.crystal(Vector3(s[0], -0.05, s[1]) * 1.02 + Vector3(0.05, 0, 0.09), float(s[2]) * 0.62, float(s[3]) * 0.9, Color("6d5f8e"), Vector3(s[4], s[5], 0)), glass)
	await k.pace()
	_volcano_camps(k, legs)
	await k.pace()
	# The boss's court: black fangs chained together round a ring of fire.
	k.site("BossCourt", BOSS, 0.0, func(b: DecorKit.Brush):
		# Its floor: basalt tiles with the fire showing between them.
		_slab(b, Vector3(0, TONE_Y + 0.004, 0), 9.2, 9.2, 0.004, Color(LAVA, 0.5), 0.0, true, 0, 26)
		_tiles(b, Vector3(0, MARK_Y, 0), 9.4, 1.25, 0.075, 0.93, [Color("1d191f"), Color("29232a"), Color("332c33")])
		_kerb(b, 10.0, 0.9, 26, [BASALT_PALE, BASALT_MID, BASALT_MID])
		for i in 10:
			var a := TAU * (float(i) + 0.5) / 10.0
			var p := Vector3(cos(a), 0, sin(a)) * 11.4
			var tall := 3.6 if sin(a) < 0.2 else 1.6
			b.rock(p + Vector3(0, 0.2, 0), Vector3(1.9, 1.0, 1.7), BASALT_MID, Vector3(0, i * 50.0, 0))
			_rib(b, p, -p.normalized() * tall * 0.4, tall, 0.5, BASALT)
			b.crystal(p - p.normalized() * tall * 0.36 + Vector3(0, tall * 0.86, 0), 0.16, 0.7, Color(LAVA, 0.4), Vector3(sin(a) * -20.0, 0, cos(a) * 20.0), true)
			if i % 2 == 0 and k.q > 0:
				var c := TAU * (float(i) + 1.5) / 10.0
				_chain(b, p + Vector3(0, tall * 0.45, 0), Vector3(cos(c) * 11.4, tall * 0.45, sin(c) * 11.4), 0.6, 9, 0.24, Color("5b5666")), 70.0)
	# The dragon's ribs over the west trail; the forge's gates over the east one and behind
	# the portals.
	var ribs := k.site("RibGate", Vector3(-46, 0, _trail_z(-46)), 0.07, func(b: DecorKit.Brush):
		for i in 4:
			for s in [-1.0, 1.0]:
				var h := 6.2 - 0.6 * absf(float(i) - 1.5)
				b.limb([Vector3(i * 2.1 - 3.1, -0.2, 4.4 * s), Vector3(i * 2.1 - 3.1, h * 0.5, 4.9 * s), Vector3(i * 2.1 - 3.3, h * 0.9, 3.0 * s), Vector3(i * 2.1 - 3.4, h, 0.3 * s)], 0.32, 0.12, BONE, false, 6, SurfaceKit.KIND_STONE)
				b.rock(Vector3(i * 2.1 - 3.1, 0.1, 4.4 * s), Vector3(1.3, 0.7, 1.1), BASALT)
			b.rock(Vector3(i * 2.1 - 3.4, 6.2 - 0.6 * absf(float(i) - 1.5), 0), Vector3(0.95, 0.7, 0.8), BONE.darkened(0.08)), 75.0)
	DecorKit.see_through(ribs.mesh)
	var forge: Array[Transform3D] = [Transform3D(Basis(Vector3.UP, -0.12), Vector3(45, 0, _trail_z(45))), Transform3D(Basis.from_scale(Vector3.ONE * 1.25), Vector3(-77.5, 0, 0)),
		Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 1.25), Vector3(77.5, 0, 0))]
	_many(k, "ForgeGates", func(b: DecorKit.Brush):
		for s in [-1.0, 1.0]:
			_lathe(b, Vector3(0, 0, 4.6 * s), [Vector2(1.25, 0), Vector2(1.15, 0.6), Vector2(0.85, 0.7), Vector2(0.62, 4.6), Vector2(0.95, 4.8), Vector2(0.9, 5.4), Vector2(0.2, 6.3)], BASALT, 4)
			b.box(Vector3(0, 2.6, 4.6 * s), Vector3(1.35, 0.3, 1.35), BRONZE, Vector3(0, 0, 0))
			b.box(Vector3(-0.72, 3.5, 4.6 * s), Vector3(0.06, 1.1, 0.3), Color(LAVA, 0.5), Vector3.ZERO, true)
			_flame(b, Vector3(0, 6.0, 4.6 * s), 1.6)
		_chain(b, Vector3(0, 5.1, -4.2), Vector3(0, 5.1, 4.2), 0.9, 13, 0.4, Color("5b5666"))
		_chain(b, Vector3(0, 4.7, -4.2), Vector3(0, 4.7, 4.2), 1.7, 13, 0.3, Color("5b5666")), forge)
	await k.pace()
	# Past the edge: cliffs of columns, the erupting mountain, the giants' forge.
	var cliffs := _rim(k, k.n(26, 12), 9.0, 0.4, 1.0, 1.7)
	_many(k, "ColumnCliffs", func(b: DecorKit.Brush):
		_columns(b, [6.2, 4.4, 5.2, 2.8, 3.6, 1.7, 4.0], 1.3), cliffs, [], false, true)
	_landmark(k, "GreatVolcano", -0.5, 50.0, _great_volcano)
	await k.pace()
	_landmark(k, "GiantForge", -2.05, 27.0, _giant_forge)


## A bundle of six-sided basalt columns, one per height, each with a pale worn top.
static func _columns(b: DecorKit.Brush, heights: Array, r: float) -> void:
	for i in heights.size():
		var h: float = heights[i]
		var a := TAU * float(i) / 6.0 + deg_to_rad(42.0)
		var p := Vector3.ZERO if i == 0 else Vector3(cos(a), 0, sin(a)) * r * 1.74
		var cut := h * (0.42 + 0.07 * (i % 3))
		b.cyl(p + Vector3(0, cut * 0.5, 0), r, cut, BASALT.lightened(0.05 * (i % 3)), Vector3(0, 18, 0), 6)
		b.cyl(p + Vector3(0, (h + cut) * 0.5, 0), r * 0.94, h - cut, BASALT_MID.darkened(0.1 * (i % 2)), Vector3(0, 18, 0), 6)
		b.cyl(p + Vector3(0, h + r * 0.06, 0), r * 0.86, r * 0.16, BASALT_PALE, Vector3(0, 18, 0), 6)


static func _volcano_camps(k: DecorKit, legs: Array) -> void:
	var rng := k.rng
	var ember_rock := func(b: DecorKit.Brush, j: int):
		b.rock(Vector3(0, 0.45, 0), Vector3(2.1, 1.4 + 0.5 * (j % 3), 1.7), BASALT.lightened(0.04 * (j % 3)), Vector3(0, j * 57.0, 6))
		b.rock(Vector3(-0.95, 0.3, -0.1), Vector3(1.2, 1.0, 1.0), BASALT_PALE, Vector3(0, j * 21.0, 9))
		b.rock(Vector3(0.75, 0.15, 0.3), Vector3(0.7, 0.5, 0.6), BASALT_MID, Vector3(0, j * 31.0, 0))
		if j % 2 == 0:
			_gem(b, Vector3(-0.6, 0, 0.75), 0.24, 1.15, Color(LAVA, 0.4), Vector3(10, j * 40.0, 0))
			b.crystal(Vector3(-0.9, 0, 0.6), 0.13, 0.6, Color(HOT, 0.4), Vector3(26, j * 40.0 + 60.0, 0), true)
	# The fire bats' cave.
	_camp(k, legs, 0, func(b: DecorKit.Brush):
		_cave(b, 7.5, 4.2, BASALT_MID, Color(LAVA, 0.5))
		for s in [[-3.6, 4.6, 1.0, 0.5], [3.4, 5.2, 0.8, -0.4], [0.6, 6.0, 1.2, 0.1]]:
			_bat(b, Vector3(s[0], s[1], 1.0), float(s[2]) * 1.3, s[3], Color("5a1f22"), HOT), ember_rock, 11)
	# The cinder ghosts' yard: burnt stumps and heaps of coals.
	_camp(k, legs, 1, func(b: DecorKit.Brush):
		_bare_tree(b, rng, 5.2, Color("221c20"), 6)
		for i in 6:
			var a := TAU * float(i) / 6.0
			b.rock(Vector3(cos(a) * 1.5, 0.18, sin(a) * 1.3), Vector3(1.0, 0.6, 0.9), BASALT, Vector3(0, i * 60.0, 0))
			b.rock(Vector3(cos(a + 0.5) * 1.0, 0.24, sin(a + 0.5) * 0.9), Vector3(0.5, 0.4, 0.5), Color("d8401c") if i % 2 == 0 else BASALT)
		_flame(b, Vector3(0.5, 0.4, 1.0), 1.5), func(b: DecorKit.Brush, j: int):
		b.shape("taper", Vector3(0, 0.55, 0), Vector3(0.9, 1.1, 0.9), Color("2a2226"), Vector3(4, j * 50.0, 5))
		b.cyl(Vector3(0.05, 1.08, 0), 0.2, 0.06, Color("c8421e") if j % 2 == 0 else ASH, Vector3(5, 0, 5), 6)
		b.rock(Vector3(0.7, 0.1, 0.4), Vector3(0.8, 0.35, 0.7), ASH, Vector3(0, j * 40.0, 0)), 9)
	# The lava orcs' war camp.
	_camp(k, legs, 2, func(b: DecorKit.Brush):
		_at(b, Vector3(-1.9, 0, -0.8), 0.35, 1.0, func(c): _tent(c, 2.2, 3.4, Color("9a5a38"), BONE.darkened(0.3)))
		_at(b, Vector3(2.5, 0, -1.0), -0.4, 1.0, func(c): _tent(c, 1.7, 2.7, Color("6d3a2c"), BONE.darkened(0.3)))
		_at(b, Vector3(0.6, 0, -2.4), 0.0, 1.0, func(c): _banner(c, 5.0, CRIMSON, HOT, IRON))
		_at(b, Vector3(-4.4, 0, 0.8), 0.6, 1.0, func(c): _banner(c, 3.8, CRIMSON, HOT, IRON))
		b.cyl(Vector3(0.5, 0.12, 2.0), 0.8, 0.2, BASALT, Vector3.ZERO, 8)
		_flame(b, Vector3(0.5, 0.2, 2.0), 1.4)
		_at(b, Vector3(3.9, 0, 1.4), -0.5, 0.95, func(c): _skull(c, BONE, HOT, true)), func(b: DecorKit.Brush, j: int):
		for i in 3:
			var tall := 1.9 - 0.3 * absf(float(i) - 1.0)
			b.limb([Vector3(i * 0.6 - 0.6, -0.1, 0), Vector3(i * 0.6 - 0.6, tall, 0.55)], 0.17, 0.02, Color("4a3430").lightened(0.06 * (i % 2)), false, 5, SurfaceKit.KIND_WOOD)
		b.box(Vector3(0, 0.75, 0.2), Vector3(1.9, 0.14, 0.12), BRONZE if j % 2 == 0 else IRON, Vector3(-16, 0, 0)), 14, 1.4, 1.0)
	# The lava dinos' nest among the bones of their forebears.
	_camp(k, legs, 3, func(b: DecorKit.Brush):
		for i in 11:
			var a := TAU * float(i) / 11.0
			b.limb([Vector3(cos(a) * 1.9, 0.15, sin(a) * 1.9), Vector3(cos(a + 0.5) * 2.0, 0.55, sin(a + 0.5) * 2.0), Vector3(cos(a + 1.0) * 1.8, 0.35, sin(a + 1.0) * 1.8)], 0.2, 0.08, Color("3a2c2c").lightened(0.07 * (i % 3)), false, 5)
		for i in 3:
			var a := TAU * float(i) / 3.0 + 0.5
			b.ball(Vector3(cos(a) * 0.75, 0.7, sin(a) * 0.75), Vector3(0.95, 1.3, 0.95), [Color("d8c3a0"), Color("c9603a"), Color("d8c3a0")][i])
			b.ball(Vector3(cos(a) * 0.75 + 0.1, 0.98, sin(a) * 0.75 + 0.22), Vector3(0.42, 0.42, 0.42), CRIMSON)
		_at(b, Vector3(3.0, 0, -0.6), -0.8, 1.5, func(c): _skull(c, BONE, LAVA, true)), func(b: DecorKit.Brush, j: int):
		_rib(b, Vector3.ZERO, Vector3(0, 0, 0.9), 2.3 - 0.4 * (j % 2), 0.2, BONE)
		b.rock(Vector3(0.1, 0.1, -0.1), Vector3(0.9, 0.5, 0.8), BASALT), 13)
	# The magma mage's tower.
	_camp(k, legs, 4, func(b: DecorKit.Brush):
		_tower(b, 2.6, 6.6, BASALT_MID, Color(HOT, 0.6))
		b.ball(Vector3(0, 7.6, 0), Vector3.ONE * 1.5, Color(LAVA, 0.5), true)
		b.ring(Vector3(0, 7.6, 0), 1.5, 0.1, BRONZE, Vector3(20, 0, 14))
		b.ring(Vector3(0, 7.6, 0), 1.9, 0.09, BRONZE, Vector3(-28, 0, 22))
		b.shaft(Vector3(0, 6.0, 0), 1.6, 3.0, 7.0, LAVA, 0.22), func(b: DecorKit.Brush, j: int):
		b.box(Vector3(0, 0.2, 0), Vector3(1.0, 0.4, 1.0), BASALT_MID)
		_lathe(b, Vector3.ZERO, [Vector2(0.42, 0.4), Vector2(0.26, 1.9), Vector2(0.0, 2.35)], BASALT, 4)
		b.box(Vector3(0, 1.15, 0.24), Vector3(0.1, 0.8, 0.06), Color(LAVA, 0.4), Vector3(-6, 0, 0), true), 9)
	# The fire bees' field: honeycombs on spires of rock.
	_camp(k, legs, 5, func(b: DecorKit.Brush):
		for s in [[-1.8, 0.2, 4.4, 1.0], [1.7, -0.6, 5.6, 1.25], [0.2, 1.6, 3.0, 0.75]]:
			var h: float = s[2]
			var m: float = s[3]
			b.limb([Vector3(s[0], 0, s[1]), Vector3(float(s[0]) * 1.2, h * 0.6, s[1]), Vector3(float(s[0]) * 0.8, h, s[1])], 0.6 * m, 0.35 * m, BASALT, false, 6, SurfaceKit.KIND_STONE)
			for r in 4:
				b.cyl(Vector3(float(s[0]) * 0.8, h - 0.2 - r * 0.48 * m, s[1]), (1.05 - 0.2 * absf(float(r) - 1.0)) * m, 0.44 * m, [Color("e08a2c"), Color("b8581f")][r % 2], Vector3(0, 15 * r, 0), 6)
			b.box(Vector3(float(s[0]) * 0.8, h - 0.7 * m, float(s[1]) + 1.02 * m), Vector3(0.34, 0.34, 0.1) * m, Color(HOT, 0.4), Vector3(0, 0, 45), true), ember_rock, 10)
	# The valley of ash: burnt trees over drifts.
	_camp(k, legs, 6, func(b: DecorKit.Brush):
		_at(b, Vector3(-2.2, 0, -0.4), 0.0, 1.0, func(c): _bare_tree(c, rng, 6.0, Color("241d22"), 6))
		_at(b, Vector3(2.4, 0, 0.4), 1.4, 1.0, func(c): _bare_tree(c, rng, 4.4, Color("2c2428"), 5))
		for i in 7:
			_slab(b, Vector3((i - 3) * 1.4, 0, 1.4 * sin(i * 1.9)), 1.5, 1.0, 0.28 + 0.12 * (i % 2), ASH.darkened(0.06 * (i % 3)), i * 0.8), func(b: DecorKit.Brush, j: int):
		_slab(b, Vector3.ZERO, 1.2, 0.8, 0.3, ASH.darkened(0.05 * (j % 3)), j * 0.7)
		b.crystal(Vector3(0.2, 0.2, 0), 0.2, 1.0 + 0.3 * (j % 2), Color("2a2226"), Vector3(12, j * 60.0, 8)), 9)
	# The lava pit where the dinos bathe, with stepping stones into it.
	_camp(k, legs, 7, func(b: DecorKit.Brush):
		_slab(b, Vector3(0, 0.06, 0), 5.0, 3.4, 0.02, Color(LAVA, 0.6), 0.3, true)
		_slab(b, Vector3(-0.4, 0.1, 0.1), 3.4, 2.0, 0.02, Color(HOT, 0.6), 0.9, true)
		b.pool(Vector3(0, 0.14, 0), 8.0, LAVA, 0.35)
		for i in 15:
			var a := TAU * float(i) / 15.0
			b.rock(Vector3(cos(a) * 5.1, 0.15, sin(a) * 3.6), Vector3(1.6, 0.8 + 0.5 * (i % 3), 1.2), BASALT.lightened(0.05 * (i % 2)), Vector3(0, i * 37.0, 0))
		for i in 3:
			b.cyl(Vector3(-1.6 + i * 1.6, 0.18, 0.7 - i * 0.6), 0.6, 0.3, BASALT_PALE, Vector3(0, i * 20.0, 0), 6)
		for i in 5:
			_rib(b, Vector3(-3.0 + i * 1.5, 0, -2.4), Vector3(0, 0, 1.8), 3.4 - 0.4 * absf(float(i) - 2.0), 0.24, BONE), ember_rock, 10)
	# The mage's crater: a broken ring wall round an obelisk of fire.
	_camp(k, legs, 8, func(b: DecorKit.Brush):
		b.cyl(Vector3(0, 0.25, 0), 3.4, 0.5, BASALT_MID, Vector3.ZERO, 12)
		b.cyl(Vector3(0, 0.55, 0), 2.4, 0.3, BASALT_PALE, Vector3.ZERO, 12)
		_lathe(b, Vector3.ZERO, [Vector2(0.95, 0.6), Vector2(0.62, 4.6), Vector2(0.0, 5.8)], BASALT, 4)
		for i in 3:
			b.box(Vector3(0, 1.7 + i * 1.1, 0.62 - i * 0.08), Vector3(0.3, 0.55, 0.08), Color(LAVA, 0.4), Vector3(-5, 0, 45), true)
		b.ring(Vector3(0, 3.6, 0), 1.7, 0.14, BRONZE, Vector3(12, 0, 8))
		for i in 7:
			var a := TAU * float(i) / 7.0 + 0.2
			_rib(b, Vector3(cos(a) * 3.6, 0, sin(a) * 3.6), Vector3(-cos(a), 0, -sin(a)) * 0.9, 1.5 + 0.8 * (i % 2), 0.42, BASALT), ember_rock, 9)


static func _great_volcano(b: DecorKit.Brush) -> void:
	var rows := [Vector2(47, -2), Vector2(36, 9), Vector2(26, 23), Vector2(18, 39), Vector2(12.5, 54), Vector2(10.5, 60)]
	var bands := [Color("18131a"), Color("211a21"), Color("2b2026"), Color("38272a"), Color("4c2e2c")]
	for i in 5:
		_lathe(b, Vector3.ZERO, [rows[i], rows[i + 1]], bands[i], 22, 0.09)
	_lathe(b, Vector3.ZERO, [Vector2(10.4, 60), Vector2(7.5, 55), Vector2(0, 54.5)], LAVA, 22, 0.05, 0, true)
	# Lava over the lip and down the gullies to the lake at its foot.
	for f in [[-0.1, 5.0, 1.0], [0.42, 3.4, 0.86], [-0.62, 3.0, 0.7], [1.2, 3.2, 1.0], [-1.35, 3.0, 0.9]]:
		var a: float = PI * 0.5 + float(f[0])
		var pts := []
		for r in range(5, -1, -1):
			if float(5 - r) / 5.0 > float(f[2]) + 0.01:
				break
			var swing := a + 0.05 * sin(float(r) * 2.2)
			pts.append(Vector3(cos(swing) * (rows[r].x * 1.03 + 0.9), rows[r].y + 0.8, sin(swing) * (rows[r].x * 1.03 + 0.9)))
		b.flow(pts, f[1], LAVA, 0.35, Vector3(-sin(a), 0, cos(a)))
	_slab(b, Vector3(-3, 0.15, 43), 15, 5, 0.05, Color(LAVA, 0.6), 0.1, true, 0, 15)
	_slab(b, Vector3(-3, 0.35, 43), 10, 2.8, 0.05, Color(HOT, 0.6), 0.3, true, 0, 15)
	# The eruption: a fountain, burning bombs and a lit column of smoke.
	for i in 9:
		var a := TAU * float(i) / 9.0
		var o := Vector3(cos(a), 0, sin(a))
		b.limb([Vector3(0, 56, 0), o * 4.0 + Vector3(0, 72 + 3 * (i % 3), 0), o * 9.0 + Vector3(0, 76 + 3 * (i % 2), 0), o * 14.0 + Vector3(0, 66, 0)], 1.5, 0.2, HOT if i % 2 == 0 else LAVA, true, 5)
		b.rock(o * (14.5 + i % 3) + Vector3(0, 64 - 3 * (i % 4), 0), Vector3.ONE * (1.6 + 0.5 * (i % 3)), BASALT, Vector3(i * 30.0, i * 50.0, 0))
	var smoke := [Color("8a3c2c"), Color("4a2a2c"), Color("33242a"), Color("2a2028")]
	for i in 13:
		var t := float(i) / 12.0
		var a := float(i) * 2.4
		var w := 11.0 + 13.0 * t
		b.rock(Vector3(cos(a) * w * 0.34 + t * 16.0, 68.0 + t * 38.0, sin(a) * w * 0.3), Vector3(w, w * 0.72, w), smoke[mini(int(t * 4.0), 3)], Vector3(0, i * 40.0, 0))
	b.shaft(Vector3(0, 57, 0), 8.0, 20.0, 30.0, LAVA, 0.4, 12)


static func _giant_forge(b: DecorKit.Brush) -> void:
	for s in [-1.0, 1.0]:
		_lathe(b, Vector3(12 * s, 0, 0), [Vector2(8.0, -1), Vector2(7.4, 3), Vector2(5.8, 3.5), Vector2(4.4, 20), Vector2(5.8, 21), Vector2(5.8, 24), Vector2(4.6, 24.5)], BASALT, 4)
		_lathe(b, Vector3(12 * s, 0, 0), [Vector2(5.4, 9), Vector2(5.6, 10.6)], BRONZE, 4)
		for i in 4:
			b.box(Vector3(12 * s + (-3 if i % 2 == 0 else 3), 25.5, -3 if i < 2 else 3), Vector3(2.0, 3.0, 2.0), BASALT_MID)
		for i in 3:
			b.box(Vector3(12 * s, 6.5 + i * 5.0, 5.1 - i * 0.7), Vector3(1.1, 2.8, 0.3), Color(LAVA, 0.6), Vector3(-6, 0, 0), true)
		_flame(b, Vector3(12 * s, 24, 0), 7.0)
	# The furnace between the towers: its mouth pours into the pool below.
	b.box(Vector3(0, 7, -2), Vector3(17, 16, 8), BASALT_MID)
	b.roof(Vector3(0, 17.5, -2), 19, 10, 5, BASALT, 0.5)
	_lathe(b, Vector3(3.5, 16, -2), [Vector2(1.8, 0), Vector2(1.5, 13), Vector2(2.1, 13.4), Vector2(2.0, 14.6)], BASALT, 8)
	_lathe(b, Vector3(-3.5, 16, -2), [Vector2(1.6, 0), Vector2(1.3, 9), Vector2(1.8, 9.4), Vector2(1.7, 10.4)], BASALT, 8)
	b.shape("dome", Vector3(0, 5.5, 2.0), Vector3(9.5, 14, 1.6), Color(HOT, 0.6), Vector3.ZERO, true)
	for i in 9:
		var a := PI * float(i) / 8.0
		b.box(Vector3(cos(a) * 5.4, 5.6 + sin(a) * 7.6, 2.5), Vector3(2.0, 2.4, 1.4), BRONZE if i % 4 == 0 else BASALT_PALE, Vector3(0, 0, rad_to_deg(a) - 90.0))
	b.box(Vector3(0, 5.0, 3.2), Vector3(11.5, 1.2, 3.0), BASALT_PALE)
	b.flow([Vector3(0, 5.7, 3.2), Vector3(0, 5.6, 4.8), Vector3(0, 0.2, 5.6), Vector3(0, 0.2, 13)], 6.0, LAVA, 0.3)
	_slab(b, Vector3(0, 0.1, 14), 9, 4.5, 0.05, Color(LAVA, 0.6), 0.2, true, 0, 13)
	b.shaft(Vector3(0, 0.3, 12), 8, 10, 14, LAVA, 0.25)
	for s in [-1.0, 1.0]:
		_chain(b, Vector3(8.5 * s, 20, 3), Vector3(20 * s, 1.0, 13), 3.0, 15, 1.1, Color("6a6474"))
	_chain(b, Vector3(-8, 21.5, 3.5), Vector3(8, 21.5, 3.5), 4.0, 13, 1.2, Color("6a6474"))
	# The anvil and the giants' hammer leaning on it.
	b.box(Vector3(-15, 1.6, 14), Vector3(3.6, 3.2, 2.6), BASALT_MID)
	b.box(Vector3(-15, 4.0, 14), Vector3(8.0, 1.8, 3.4), Color("5e6074"))
	b.cone(Vector3(-20.2, 4.1, 14), 0.9, 3.4, Color("5e6074"), Vector3(0, 0, 90))
	b.limb([Vector3(-8.5, 0, 16), Vector3(-12.0, 7.5, 14.5)], 0.45, 0.4, Color("5a4036"), false, 6)
	b.box(Vector3(-12.4, 8.4, 14.3), Vector3(5.0, 2.6, 2.6), Color("4a4c5e"), Vector3(0, 0, -25))
	b.box(Vector3(-12.4, 8.4, 14.3), Vector3(5.2, 0.5, 2.8), BRONZE, Vector3(0, 0, -25))


# ---------------------------------------------------------------- shared painting

## A wash over the whole field: `dark` in the wild between the ways, thin on the camps and
## none on the trails, with `pale` drifts where the noise runs high; so the ways and the
## camps read as the clearings of the land.
static func _wash(k: DecorKit, tone: Tone, dark: Color, alpha: float, pale: Color, pale_alpha: float) -> void:
	var legs := _legs(k)
	var noise := FastNoiseLite.new()
	noise.seed = int(k.rng.randi() % 9999)
	noise.frequency = 0.045
	var step := 4.0 if k.q > 0 else 8.0
	var span := k.radius + 34.0
	var side := int(span * 2.0 / step) + 1
	var base := tone.v.size()
	for i in side:
		for j in side:
			var p := Vector2(-span + i * step, -span + j * step)
			var d := p.length()
			var n := noise.get_noise_2dv(p)
			var way := 99.0
			for leg in legs:
				way = minf(way, p.distance_to(Geometry2D.get_closest_point_to_segment(p, leg[0], leg[1])))
			var a := smoothstep(2.6, 8.0, way) * (0.72 + 0.55 * n)
			for camp in k.data.camps:
				a *= lerpf(0.22, 1.0, smoothstep(float(camp.radius) - 3.0, float(camp.radius) + 2.5, p.distance_to(camp.pos)))
			var light := smoothstep(0.12, 0.42, noise.get_noise_2d(p.x * 1.4 + 300.0, p.y * 1.4)) * smoothstep(5.0, 10.0, way)
			tone.v.append(Vector3(p.x, TONE_Y - 0.005, p.y))
			tone.c.append(Color(dark.lerp(pale, light), lerpf(alpha, pale_alpha, light) * clampf(a, 0.0, 1.0) * (1.0 - smoothstep(k.radius + 14.0, span - 3.0, d))))
	for i in side - 1:
		for j in side - 1:
			var a := base + i * side + j
			if tone.c[a].a + tone.c[a + 1].a + tone.c[a + side].a + tone.c[a + side + 1].a > 0.01:
				tone.idx.append_array(PackedInt32Array([a, a + side, a + 1, a + 1, a + side, a + side + 1]))


## The foot of every camp's scene, darkened so that it stands on the ground.
static func _shade_scenes(k: DecorKit, tone: Tone, color: Color) -> void:
	for i in mini(SCENES.size(), k.data.camps.size()):
		var s: Vector3 = SCENES[i]
		tone.blot(k.data.camps[i].pos.x + s.x, k.data.camps[i].pos.y + s.y, s.z * 1.25, s.z, color, 0.6, k.rng)


# ---------------------------------------------------------------- the graveyard of the blood moon

const NIGHT_STONE := Color("4a4654")
const TOMB_STONE := Color("a39c98")
const PALE_STONE := Color("e6dccb")
const WROUGHT := Color("17151d")
const CANDLE := Color("ffb74a")
const BLOOD := Color("d41f38")
const GHOST := Color("8fd8d0")


static func _graveyard(k: DecorKit) -> void:
	var legs := _legs(k)
	_claim_scenes(k)
	var rng := k.rng
	var tone := Tone.new()
	_wash(k, tone, Color("0d0c17"), 0.72, Color("8d93a6"), 0.34)
	for i in [2, 7]:
		tone.blot(k.data.camps[i].pos.x, k.data.camps[i].pos.y, 9.5, 8.5, Color("9aa2b0"), 0.32, rng, 0.6)
	tone.blot(BOSS.x, BOSS.z, 13, 13, Color("170810"), 0.85, rng, 0.75)
	_shade_scenes(k, tone, Color("06050c"))
	# Beds of red spider lilies in drifts by the trail and in the wild.
	var beds: Array[Transform3D] = []
	for x in [-53.0, -37.0, -31.0, -9.0, 13.0, 35.0, 52.0]:
		var z := _trail_z(x) + (6.2 if int(x) % 2 == 0 else -5.6)
		if _off_ways(k, legs, x, z, 1.5):
			beds.append(k.put(Vector3(x, 0, z), rng.randf_range(0.95, 1.25)))
			k.claim(x, z, 2.0)
	for p in k.spots(k.n(11, 4), 2.2, 14.0):
		beds.append(k.put(p, rng.randf_range(0.9, 1.3)))
	for t in beds:
		tone.blot(t.origin.x, t.origin.z, 3.4, 2.6, Color("4c0c1c"), 0.6, rng)
	_lay(k, tone)
	await k.pace()
	_many(k, "SpiderLilies", _lily_bed, beds, [], true)
	var lamps := _along_trail(k, legs, 12.0, 3.9)
	k.site("CandleLight", Vector3.ZERO, 0.0, func(b: DecorKit.Brush):
		for t in lamps:
			b.pool(t * Vector3(0, 0.1, 0.8), 4.2, Color("ff9a3a"), 0.42)
		for i in 9:
			var c: Dictionary = k.data.camps[i]
			var s: Vector3 = SCENES[i]
			b.pool(Vector3(c.pos.x + s.x, 0.1, c.pos.y + s.y), 7.0, [Color("ff9a3a"), Color("d02a3a"), GHOST, Color("ff9a3a"), Color("7fe06a"), Color("ff9a3a"), Color("ff9a3a"), GHOST, Color("ff9a3a")][i], 0.26)
		b.pool(BOSS + Vector3(0, 0.1, 0), 11.0, BLOOD, 0.3, 24), 0.0)
	_many(k, "TrailLamps", _grave_lamp, lamps)
	var rails: Array[Transform3D] = []
	for x in [-55.0, -51.0, -41.0, -37.0, -33.0, 12.0, 16.0, 33.0, 37.0, 41.0, 53.0]:
		var s := -1.0 if int(x) % 4 == 1 else 1.0
		var z := _trail_z(x) + 5.3 * s
		if _off_ways(k, legs, x, z, 1.9):
			rails.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.1, 0.1)) * Basis(Vector3.RIGHT, rng.randf_range(-0.14, 0.14)), Vector3(x, 0, z)))
	_many(k, "TrailFence", func(b: DecorKit.Brush): _iron_fence(b, 3.8, 8, 1.35), rails)
	await k.pace()
	# Family plots with candles, and trees that carry lanterns.
	var plots: Array[Transform3D] = []
	for p in k.spots(k.n(12, 5), 2.7, 12.0):
		plots.append(k.put(p, rng.randf_range(0.9, 1.15), rng.randf_range(-0.5, 0.5)))
	_many(k, "GravePlots", func(b: DecorKit.Brush):
		var i := 0
		for s in [[-1.35, 0.3, 0, -7], [0.05, -0.35, 1, 4], [1.4, 0.25, 2, 9], [-0.5, 1.7, 3, -12]]:
			_at(b, Vector3(s[0], 0, s[1]), 0.12 * (i - 1), 1.0, func(c): _tomb(c, s[2], TOMB_STONE.darkened(0.12 * (i % 2)), s[3]))
			b.box(Vector3(s[0], 0.06, float(s[1]) + 0.85), Vector3(0.85, 0.16, 1.2), Color("2c2730"))
			i += 1
		for c in [[-1.0, 1.1, 0.3], [-1.15, 1.35, 0.2], [0.5, 0.7, 0.34], [1.7, 1.1, 0.24]]:
			_candle(b, Vector3(c[0], 0.1, c[1]), c[2]), plots)
	var trees: Array[Transform3D] = []
	for p in k.spots(k.n(8, 3), 2.0, 22.0):
		trees.append(k.put(p, rng.randf_range(0.85, 1.2)))
	_many(k, "LanternTrees", func(b: DecorKit.Brush):
		var tips := _bare_tree(b, rng, 5.6, Color("2a2128"), 6)
		for i in range(0, tips.size(), 2):
			_lantern(b, tips[i], 0.8, 0.7), trees)
	await k.pace()
	_graveyard_camps(k, legs)
	await k.pace()
	# The bone lord's court: great ribs rising round a seal of blood.
	k.site("BossCourt", BOSS, 0.0, func(b: DecorKit.Brush):
		# The cathedral's rose laid out in stone and blood.
		_kerb(b, 9.6, 1.0, 24, [TOMB_STONE, NIGHT_STONE, NIGHT_STONE])
		_flag(b, Vector3(0, MARK_Y, 0), 8.72, 8.84, 0.0, TAU, Color(BLOOD, 0.6), true)
		for i in 12:
			var a := TAU * float(i) / 12.0
			_petal(b, Vector3(0, FLAT_Y, 0), a, 4.3, 8.5, 2.3, Color("7d1a30") if i % 2 == 0 else Color("4c1426"))
			_petal(b, Vector3(0, MARK_Y, 0), a, 5.6, 7.6, 0.7, Color(BLOOD, 0.6), true)
			_petal(b, Vector3(0, FLAT_Y, 0), a + TAU / 24.0, 1.5, 4.7, 1.15, TOMB_STONE.darkened(0.25) if i % 2 == 0 else NIGHT_STONE)
		_flag(b, Vector3(0, MARK_Y, 0), 1.2, 1.4, 0.0, TAU, Color(BLOOD, 0.6), true)
		for i in 12:
			var a := TAU * (float(i) + 0.5) / 12.0
			var o := Vector3(cos(a), 0, sin(a))
			var tall := 4.4 if sin(a) < 0.1 else 1.9
			if i % 3 == 0:
				_at(b, o * 11.6, -a - PI * 0.5, 1.0, func(c): _candelabra(c, 1.7))
			else:
				_rib(b, o * 11.4, -o * tall * 0.45, tall, 0.34, PALE_STONE)
				b.rock(o * 11.5 + Vector3(0, 0.15, 0), Vector3(1.4, 0.8, 1.2), NIGHT_STONE, Vector3(0, i * 40.0, 0))
		for i in 5:
			_at(b, Vector3(-6.0 + i * 3.0, 0, -12.6 + absf(i - 2) * 0.5), 0.2 * (2 - i), 0.8, func(c): _skull(c, PALE_STONE, BLOOD)), 70.0)
	_gates(k, _gothic_gate)
	await k.pace()
	# Past the edge: an iron fence between pillars all round, tomb houses, the cathedral
	# under the moon and the reaper.
	_many(k, "RimFence", func(b: DecorKit.Brush):
		b.box(Vector3(-6.4, 1.6, 0), Vector3(1.1, 3.2, 1.1), NIGHT_STONE)
		b.box(Vector3(-6.4, 3.3, 0), Vector3(1.4, 0.3, 1.4), TOMB_STONE)
		b.ball(Vector3(-6.4, 3.8, 0), Vector3.ONE * 0.85, TOMB_STONE)
		_iron_fence(b, 11.6, 10, 2.5, false), k.rim(36, 2.6, 0.0), [], false, true)
	var houses := _rim(k, k.n(11, 6), 11.0, 0.3, 1.0, 1.5)
	_many(k, "TombHouses", _mausoleum, houses)
	_landmark(k, "Cathedral", 0.4, 42.0, func(b: DecorKit.Brush): _at(b, Vector3.ZERO, 0.0, 1.35, _cathedral))
	await k.pace()
	_landmark(k, "Reaper", -2.0, 27.0, _reaper)
	# The blood moon stands where the sky has its pale one, and hides it.
	k.site("BloodMoon", Vector3(38.9, 74.7, 62.4) * 0.92, 0.0, func(b: DecorKit.Brush):
		var down := -Vector3(38.9, 74.7, 62.4).normalized()
		var side := down.cross(Vector3.FORWARD).normalized()
		b.xform = Transform3D(Basis(side, down, side.cross(down)), Vector3.ZERO)
		_lathe(b, Vector3.ZERO, [Vector2(13.5, 0), Vector2(12.6, 0.8), Vector2(0, 1.0)], Color("ff5a4a"), 28, 0.0, 0, true)
		for c in [[-4.5, 3.0, 3.4], [3.8, -4.4, 2.6], [5.0, 4.6, 1.8], [-3.0, -6.5, 2.0], [0.5, 0.4, 1.5], [-8.6, -1.6, 1.5]]:
			_slab(b, Vector3(c[0], 1.0, c[1]), c[2], float(c[2]) * 0.85, 0.12, Color("d63a38"), float(c[0]), true)
		b.pool(Vector3(0, -0.6, 0), 34.0, BLOOD, 0.55, 28), 0.0)


static func _candle(b: DecorKit.Brush, at: Vector3, h: float) -> void:
	b.cyl(at + Vector3(0, h * 0.5, 0), 0.075, h, PALE_STONE, Vector3.ZERO, 6)
	b.crystal(at + Vector3(0, h, 0), 0.065, 0.26, Color(CANDLE, 0.3), Vector3.ZERO, true)


static func _candelabra(b: DecorKit.Brush, h: float) -> void:
	b.cyl(Vector3(0, 0.1, 0), 0.45, 0.2, WROUGHT, Vector3.ZERO, 8)
	b.cyl(Vector3(0, h * 0.5, 0), 0.07, h, WROUGHT, Vector3.ZERO, 6)
	for s in [-1.0, 1.0]:
		b.limb([Vector3(0, h * 0.6, 0), Vector3(0.45 * s, h * 0.62, 0), Vector3(0.6 * s, h * 0.9, 0)], 0.05, 0.05, WROUGHT, false, 4)
		_candle(b, Vector3(0.6 * s, h * 0.9, 0), 0.34)
	_candle(b, Vector3(0, h, 0), 0.4)


## A headstone: 0 round-topped, 1 cross, 2 obelisk, 3 broken slab; `tilt` degrees askew.
static func _tomb(b: DecorKit.Brush, kind: int, color: Color, tilt: float) -> void:
	var keep := b.xform
	b.box(Vector3(0, 0.12, 0), Vector3(1.15, 0.26, 0.6), color.darkened(0.25))
	b.xform = keep * Transform3D(Basis(Vector3.BACK, deg_to_rad(tilt)) * Basis(Vector3.RIGHT, deg_to_rad(-tilt * 0.6)), Vector3(0, 0.2, 0))
	match kind:
		0:
			b.box(Vector3(0, 0.5, 0), Vector3(0.9, 1.0, 0.24), color)
			b.cyl(Vector3(0, 1.0, 0), 0.45, 0.24, color, Vector3(90, 0, 0), 10)
			b.cyl(Vector3(0, 0.98, 0.05), 0.27, 0.2, color.lightened(0.25), Vector3(90, 0, 0), 8)
			b.box(Vector3(0, 0.45, 0.13), Vector3(0.6, 0.06, 0.03), color.darkened(0.4))
			b.box(Vector3(0, 0.3, 0.13), Vector3(0.45, 0.06, 0.03), color.darkened(0.4))
		1:
			b.box(Vector3(0, 0.85, 0), Vector3(0.26, 1.7, 0.22), color)
			b.box(Vector3(0, 1.15, 0), Vector3(1.0, 0.26, 0.22), color)
			b.cyl(Vector3(0, 1.15, 0), 0.36, 0.13, color.lightened(0.2), Vector3(90, 0, 0), 8)
		2:
			b.box(Vector3(0, 0.2, 0), Vector3(0.75, 0.4, 0.55), color)
			_lathe(b, Vector3.ZERO, [Vector2(0.36, 0.4), Vector2(0.24, 1.7), Vector2(0.0, 2.05)], color.lightened(0.08), 4)
		_:
			b.box(Vector3(0, 0.32, 0), Vector3(0.95, 0.66, 0.22), color)
			b.box(Vector3(-0.2, 0.72, 0), Vector3(0.5, 0.3, 0.22), color, Vector3(0, 0, 28))
			b.box(Vector3(0.75, 0.0, 0.5), Vector3(0.6, 0.2, 0.5), color, Vector3(6, 30, 12))
	b.xform = keep


static func _lily_bed(b: DecorKit.Brush) -> void:
	for i in 13:
		var a := float(i) * 2.4
		var d := 0.55 * sqrt(float(i)) * 0.95
		var at := Vector3(cos(a) * d, 0, sin(a) * d * 0.8)
		var h := 0.62 + 0.26 * sin(float(i) * 1.9)
		b.box(at + Vector3(0, h * 0.5, 0), Vector3(0.05, h, 0.05), Color("3f5a3e"))
		for j in 6:
			b.leaf(at + Vector3(0, h, 0), 0.16, 0.42, Color(BLOOD if (i + j) % 3 > 0 else Color("ff5560"), 0.95), Vector3(-34 + 30 * (j % 2), j * 60.0 + i * 20.0, 0), true)


static func _lantern(b: DecorKit.Brush, at: Vector3, drop: float, s: float) -> void:
	b.box(at - Vector3(0, drop * 0.5, 0), Vector3(0.03, drop, 0.03), WROUGHT)
	var p := at - Vector3(0, drop + 0.3 * s, 0)
	b.box(p, Vector3(0.36, 0.5, 0.36) * s, Color(CANDLE, 0.7), Vector3.ZERO, true)
	b.box(p - Vector3(0, 0.28 * s, 0), Vector3(0.5, 0.08, 0.5) * s, WROUGHT)
	b.roof(p + Vector3(0, 0.38 * s, 0), 0.6 * s, 0.6 * s, 0.28 * s, WROUGHT, 0.0)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			b.box(p + Vector3(0.19 * x, 0, 0.19 * z) * s, Vector3(0.05, 0.52, 0.05) * s, WROUGHT)


static func _grave_lamp(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.18, 0), Vector3(0.75, 0.36, 0.75), NIGHT_STONE)
	b.box(Vector3(0, 0.42, 0), Vector3(0.55, 0.14, 0.55), TOMB_STONE)
	b.limb([Vector3(0, 0.4, 0), Vector3(0, 3.0, 0), Vector3(0, 3.65, 0.3), Vector3(0, 3.6, 0.95), Vector3(0, 3.3, 1.05)], 0.09, 0.05, WROUGHT, false, 6)
	b.limb([Vector3(0, 2.5, 0), Vector3(0, 2.85, 0.45), Vector3(0, 3.55, 0.6)], 0.04, 0.03, WROUGHT, false, 4)
	b.cone(Vector3(0, 3.7, 0), 0.1, 0.5, WROUGHT)
	_lantern(b, Vector3(0, 3.35, 1.05), 0.12, 1.05)


## A run of iron railings `w` long with `bars` spikes, `h` tall.
static func _iron_fence(b: DecorKit.Brush, w: float, bars: int, h: float, ends := true) -> void:
	for i in bars:
		var x := (float(i) / float(bars - 1) - 0.5) * w
		var tall := h * (1.0 + 0.12 * (i % 2))
		b.box(Vector3(x, tall * 0.5, 0), Vector3(0.07, tall, 0.07) * (1.0 if h < 2.0 else 1.8), WROUGHT)
		b.shape("crystal", Vector3(x, tall + 0.08, 0), Vector3(0.19, 0.36, 0.19) * (1.0 if h < 2.0 else 1.8), WROUGHT.lightened(0.15))
	for y in [0.22, 0.82]:
		b.box(Vector3(0, h * y, 0), Vector3(w, 0.08, 0.08) * Vector3(1, h * 0.75, h * 0.75), WROUGHT)
	if ends:
		for s in [-1.0, 1.0]:
			b.box(Vector3(w * 0.5 * s, h * 0.55, 0), Vector3(0.16, h * 1.15, 0.16), WROUGHT)
			b.shape("crystal", Vector3(w * 0.5 * s, h * 1.2, 0), Vector3.ONE * 0.36, WROUGHT.lightened(0.15))


## A pointed arch in the x-y plane, `w` wide and `h` tall, its legs down to the ground.
static func _pointed_arch(b: DecorKit.Brush, at: Vector3, w: float, h: float, t: float, color: Color, glow := false) -> void:
	for s in [-1.0, 1.0]:
		b.limb([at + Vector3(w * 0.5 * s, 0, 0), at + Vector3(w * 0.5 * s, h * 0.55, 0), at + Vector3(w * 0.36 * s, h * 0.82, 0), at + Vector3(0, h, 0)], t, t * 0.9, color, glow, 4, SurfaceKit.KIND_STONE)


## A gate over the trail (which runs along x): two buttressed piers, a pointed arch of
## iron, a lantern in its middle.
static func _gothic_gate(b: DecorKit.Brush) -> void:
	for s in [-1.0, 1.0]:
		var z := 4.7 * float(s)
		b.box(Vector3(0, 0.3, z), Vector3(2.0, 0.6, 2.0), TOMB_STONE)
		b.box(Vector3(0, 2.3, z), Vector3(1.35, 3.8, 1.35), NIGHT_STONE)
		b.box(Vector3(0, 1.5, z + 0.75 * s), Vector3(0.8, 2.4, 0.8), NIGHT_STONE.lightened(0.08))
		b.box(Vector3(0, 4.3, z), Vector3(1.7, 0.3, 1.7), TOMB_STONE)
		b.roof(Vector3(0, 5.2, z), 1.4, 1.4, 1.6, WROUGHT.lightened(0.1), 0.0)
		b.box(Vector3(-0.7, 2.6, z), Vector3(0.06, 1.3, 0.5), Color(CANDLE, 0.7), Vector3.ZERO, true)
		b.limb([Vector3(0, 3.8, z), Vector3(0, 5.2, z * 0.72), Vector3(0, 6.1, z * 0.32), Vector3(0, 6.9, 0)], 0.17, 0.13, WROUGHT, false, 5)
		b.limb([Vector3(0, 3.2, z), Vector3(0, 4.5, z * 0.68), Vector3(0, 5.4, z * 0.3), Vector3(0, 6.1, 0)], 0.1, 0.08, WROUGHT, false, 5)
		b.ring(Vector3(0, 5.3, z * 0.5), 0.34, 0.07, WROUGHT, Vector3(0, 0, 90))
	b.box(Vector3(0, 7.4, 0), Vector3(0.14, 1.3, 0.14), WROUGHT)
	b.box(Vector3(0, 7.5, 0), Vector3(0.14, 0.14, 0.8), WROUGHT)
	_lantern(b, Vector3(0, 6.1, 0), 0.4, 1.4)


static func _mausoleum(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.3, 0.4), Vector3(6.4, 0.6, 6.4), TOMB_STONE)
	b.box(Vector3(0, 2.6, 0), Vector3(5.0, 4.2, 4.6), NIGHT_STONE)
	for x in [-2.2, -0.95, 0.95, 2.2]:
		b.cyl(Vector3(x, 2.5, 2.7), 0.27, 3.8, TOMB_STONE, Vector3.ZERO, 8)
	b.box(Vector3(0, 4.7, 0.5), Vector3(5.9, 0.6, 5.7), TOMB_STONE)
	b.roof(Vector3(0, 5.8, 0.5), 6.0, 5.8, 1.7, NIGHT_STONE.darkened(0.25), 0.0)
	b.box(Vector3(0, 1.9, 2.36), Vector3(1.4, 2.7, 0.12), Color("0c0a10"))
	b.box(Vector3(0, 3.7, 2.36), Vector3(0.9, 0.5, 0.14), Color(CANDLE, 0.7), Vector3.ZERO, true)
	b.box(Vector3(0, 7.3, 0.5), Vector3(0.2, 1.5, 0.2), WROUGHT)
	b.box(Vector3(0, 7.5, 0.5), Vector3(0.8, 0.2, 0.2), WROUGHT)
	b.rock(Vector3(-3.6, 0.4, 2.0), Vector3(1.8, 1.4, 1.6), NIGHT_STONE)


static func _graveyard_camps(k: DecorKit, legs: Array) -> void:
	var rng := k.rng
	var tomb_ring := func(b: DecorKit.Brush, j: int):
		_tomb(b, j % 4, TOMB_STONE.darkened(0.1 * (j % 3)), -10.0 + 7.0 * (j % 4))
		_candle(b, Vector3(0.75, 0, 0.35), 0.28)
		if j % 2 == 0:
			_candle(b, Vector3(0.95, 0, 0.15), 0.2)
	# The bone knights' court: a great sword in a cairn, a broken knight on each side.
	_camp(k, legs, 0, func(b: DecorKit.Brush):
		_slab(b, Vector3.ZERO, 4.6, 3.0, 0.35, NIGHT_STONE, 0.2)
		b.rock(Vector3(0, 0.8, -0.2), Vector3(2.6, 1.8, 2.2), TOMB_STONE, Vector3(0, 30, 0))
		b.box(Vector3(0, 3.6, -0.2), Vector3(0.75, 4.4, 0.18), Color("c3cbd8"))
		b.box(Vector3(0, 3.6, -0.2), Vector3(0.2, 4.4, 0.26), Color("7b8494"))
		b.box(Vector3(0, 5.9, -0.2), Vector3(2.5, 0.34, 0.4), Color("8a6a3c"))
		b.cyl(Vector3(0, 6.6, -0.2), 0.14, 1.3, Color("4a2026"), Vector3.ZERO, 6)
		b.ball(Vector3(0, 7.4, -0.2), Vector3.ONE * 0.55, BLOOD, true)
		for s in [-1.0, 1.0]:
			_at(b, Vector3(3.3 * s, 0.2, 0.3), -0.3 * s, 1.0, func(c): _stone_knight(c, s > 0.0))
		_candelabra(b, 0.0)
		for i in 5:
			_candle(b, Vector3(i * 0.7 - 1.4, 0.35, 1.7), 0.3 + 0.1 * (i % 2)), func(b: DecorKit.Brush, j: int):
		if j % 2 == 0:
			b.box(Vector3(0, 0.85, 0), Vector3(0.2, 1.7, 0.07), Color("b8c0ce"), Vector3(8, 0, 9))
			b.box(Vector3(-0.26, 1.7, 0.2), Vector3(0.75, 0.12, 0.14), Color("8a6a3c"), Vector3(8, 0, 9))
			b.cyl(Vector3(-0.32, 1.98, 0.24), 0.06, 0.5, Color("4a2026"), Vector3(8, 0, 9), 5)
			b.cyl(Vector3(0.55, 0.42, 0.2), 0.45, 0.12, Color("5a6070"), Vector3(66, 20, 0), 10)
			b.cyl(Vector3(0.55, 0.46, 0.25), 0.18, 0.14, Color("8a6a3c"), Vector3(66, 20, 0), 8)
		else:
			_tomb(b, 2, TOMB_STONE, 5.0), 13)
	# The blood bats' cave.
	_camp(k, legs, 1, func(b: DecorKit.Brush):
		_cave(b, 6.4, 3.8, NIGHT_STONE.lightened(0.1), Color(BLOOD, 0.5))
		for s in [[-3.0, 4.6, 1.3, 0.5], [3.0, 5.0, 1.1, -0.4], [0.3, 5.9, 1.6, 0.1]]:
			_bat(b, Vector3(s[0], s[1], 1.2), s[2], s[3], Color("4c1626"), Color("ff6a5a")), func(b: DecorKit.Brush, j: int):
		b.rock(Vector3(0, 0.4, 0), Vector3(1.7, 1.3, 1.4), NIGHT_STONE.lightened(0.06 * (j % 3)), Vector3(0, j * 50.0, 5))
		_gem(b, Vector3(0.6, 0, 0.6), 0.24, 1.25, Color(BLOOD, 0.8), Vector3(12, j * 30.0, 0))
		b.crystal(Vector3(0.85, 0, 0.2), 0.13, 0.6, Color("ff6a6a"), Vector3(28, j * 30.0 + 70.0, 0), true), 9)
	# The spirits' cemetery: rows of tombs before a stone angel's plinth.
	_camp(k, legs, 2, func(b: DecorKit.Brush):
		for row in 2:
			for i in 5:
				_at(b, Vector3((i - 2) * 1.9 + row * 0.6, 0, 0.6 + row * 2.1), 0.1 * (i - 2), 1.0, func(c): _tomb(c, (i + row) % 4, TOMB_STONE.darkened(0.08 * (i % 3)), (i * 37 % 19) - 9.0))
				_candle(b, Vector3((i - 2) * 1.9 + row * 0.6 + 0.4, 0, 1.1 + row * 2.1), 0.3)
		b.box(Vector3(0, 0.9, -2.0), Vector3(2.2, 1.8, 2.0), NIGHT_STONE)
		b.box(Vector3(0, 1.9, -2.0), Vector3(2.6, 0.25, 2.4), TOMB_STONE)
		_at(b, Vector3(0, 2.0, -2.0), 0.0, 0.13, _angel), tomb_ring, 14)
	# The ghoul cats' field: a heap of bones under a cat idol.
	_camp(k, legs, 3, func(b: DecorKit.Brush):
		b.box(Vector3(0, 0.4, -0.6), Vector3(3.6, 0.8, 2.6), NIGHT_STONE)
		b.box(Vector3(0, 0.95, -0.6), Vector3(2.8, 0.35, 2.0), TOMB_STONE)
		_lathe(b, Vector3(0, 1.1, -0.7), [Vector2(0.95, 0), Vector2(0.8, 0.9), Vector2(0.45, 1.8), Vector2(0.3, 2.0)], Color("2b2733"), 10)
		b.ball(Vector3(0, 3.3, -0.55), Vector3(1.25, 1.05, 1.1), Color("2b2733"))
		for s in [-1.0, 1.0]:
			b.cone(Vector3(0.38 * s, 3.95, -0.6), 0.27, 0.65, Color("2b2733"), Vector3(0, 0, -10 * s))
			b.ball(Vector3(0.26 * s, 3.35, -0.04), Vector3(0.24, 0.3, 0.12), Color("ffe04a"), true)
			b.limb([Vector3(0.35 * s, 2.2, -0.2), Vector3(0.4 * s, 1.2, 0.2)], 0.2, 0.17, Color("2b2733"), false, 6)
		b.ring(Vector3(0, 2.85, -0.6), 0.45, 0.1, Color("c09a48"))
		b.limb([Vector3(0.8, 1.3, -0.9), Vector3(1.6, 1.5, -0.9), Vector3(1.8, 2.5, -0.9), Vector3(1.4, 3.0, -0.9)], 0.16, 0.1, Color("2b2733"), false, 6)
		_bones(b, Vector3(-1.9, 0, 1.4), 1.0)
		_bones(b, Vector3(1.8, 0, 1.6), 0.8)
		_at(b, Vector3(2.9, 0, 0.4), -0.5, 0.9, func(c): _skull(c, PALE_STONE, BLOOD)), func(b: DecorKit.Brush, j: int):
		_bones(b, Vector3.ZERO, 0.75)
		if j % 3 == 0:
			_at(b, Vector3(0.8, 0, 0), 0.4, 0.6, func(c): _skull(c, PALE_STONE, Color("ffe04a"))), 10)
	# The grave witch's crooked tower and her cauldron.
	_camp(k, legs, 4, func(b: DecorKit.Brush):
		_at(b, Vector3(-1.6, 0, -1.2), 0.0, 1.0, _witch_tower)
		_at(b, Vector3(2.8, 0, 1.0), 0.0, 1.0, func(c): _cauldron(c, Color("8cf05a")))
		_at(b, Vector3(4.3, 0, -0.6), 0.6, 1.0, func(c): _pumpkin(c, 1.0))
		_at(b, Vector3(4.0, 0, 2.1), -0.3, 1.0, func(c): _pumpkin(c, 0.65)), func(b: DecorKit.Brush, j: int):
		if j % 2 == 0:
			_pumpkin(b, 0.75)
		else:
			_candelabra(b, 1.4), 11)
	# The bone knights' outpost: a broken wall with banners.
	_camp(k, legs, 5, func(b: DecorKit.Brush):
		for i in 5:
			var h: float = [2.6, 4.2, 3.2, 4.6, 2.0][i]
			b.box(Vector3((i - 2) * 1.75, h * 0.5, -0.4), Vector3(1.75, h, 1.3), NIGHT_STONE.lightened(0.05 * (i % 2)))
			b.box(Vector3((i - 2) * 1.75, h + 0.3, -0.4), Vector3(0.85, 0.6, 1.4), TOMB_STONE)
		b.box(Vector3(0, 1.1, 0.3), Vector3(1.3, 2.2, 0.12), Color("0c0a10"))
		_at(b, Vector3(-3.2, 0, 1.0), 0.2, 1.0, func(c): _banner(c, 4.8, Color("8a1830"), PALE_STONE, WROUGHT))
		_at(b, Vector3(3.2, 0, 1.0), -0.2, 1.0, func(c): _banner(c, 4.8, Color("8a1830"), PALE_STONE, WROUGHT))
		_at(b, Vector3(0, 2.4, 0.4), 0.0, 1.0, func(c): _skull(c, PALE_STONE, BLOOD, true)), func(b: DecorKit.Brush, j: int):
		for i in 3:
			_rib(b, Vector3(i * 0.6 - 0.6, 0, 0), Vector3(0, 0, -0.5), 1.7 - 0.3 * absf(i - 1.0), 0.14, PALE_STONE)
		b.box(Vector3(0, 0.6, -0.05), Vector3(1.9, 0.12, 0.12), Color("5a4030"), Vector3(0, 0, 4 * (j % 2))), 13)
	# The bats' belfry.
	_camp(k, legs, 6, func(b: DecorKit.Brush):
		b.box(Vector3(0, 0.35, 0), Vector3(5.2, 0.7, 4.4), TOMB_STONE.darkened(0.2))
		for x in [-1.0, 1.0]:
			for z in [-1.0, 1.0]:
				b.limb([Vector3(1.9 * x, 0.5, 1.5 * z), Vector3(1.3 * x, 5.6, 1.0 * z)], 0.3, 0.24, Color("4a3a36"), false, 4, SurfaceKit.KIND_WOOD)
			b.limb([Vector3(1.8 * x, 1.4, 1.45), Vector3(-1.5 * x, 4.2, 1.15)], 0.12, 0.12, Color("4a3a36"), false, 4, SurfaceKit.KIND_WOOD)
		b.box(Vector3(0, 5.6, 0), Vector3(3.6, 0.4, 3.0), Color("4a3a36"))
		b.roof(Vector3(0, 7.0, 0), 4.4, 3.8, 2.6, Color("2b2536"), 0.0)
		_lathe(b, Vector3(0, 3.5, 0), [Vector2(1.15, 0), Vector2(0.95, 0.3), Vector2(0.7, 1.2), Vector2(0.35, 1.7), Vector2(0.0, 1.75)], Color("b98a42"), 12, 0.0, 0)
		b.ring(Vector3(0, 3.55, 0), 1.12, 0.13, Color("e0b060"))
		b.ball(Vector3(0, 3.35, 0), Vector3.ONE * 0.45, Color("5a4426"))
		for s in [[-2.6, 6.2, 1.2, 0.5], [2.7, 7.0, 1.4, -0.5], [0.8, 9.2, 1.1, 0.2]]:
			_bat(b, Vector3(s[0], s[1], 0.8), s[2], s[3], Color("4c1626"), Color("ff6a5a")), tomb_ring, 10)
	# The wandering ghosts' yard: a lit tomb house, wisps before it.
	_camp(k, legs, 7, func(b: DecorKit.Brush):
		_at(b, Vector3(0, 0, -1.6), 0.0, 0.85, _mausoleum)
		for i in 5:
			var p := Vector3((i - 2) * 1.8, 1.4 + 0.7 * sin(i * 2.1), 2.6 + 0.5 * cos(i * 1.7))
			b.ball(p, Vector3.ONE * 0.42, Color(GHOST, 0.4), true)
			b.crystal(p + Vector3(0, 0.05, 0), 0.17, 0.75, Color(GHOST, 0.3), Vector3(0, 0, 14), true), tomb_ring, 11)
	# The forsaken church: an altar in a broken nave.
	_camp(k, legs, 8, func(b: DecorKit.Brush):
		b.box(Vector3(0, 0.2, 0), Vector3(8.5, 0.4, 5.0), TOMB_STONE.darkened(0.2))
		for i in 3:
			var h: float = [5.6, 7.2, 4.4][i]
			_pointed_arch(b, Vector3((i - 1) * 2.8, 0.3, -1.6), 2.3, h, 0.3, NIGHT_STONE.lightened(0.12))
			b.box(Vector3((i - 1) * 2.8, h * 0.45, -1.75), Vector3(1.7, h * 0.62, 0.1), Color([BLOOD, Color("ff8a3a"), BLOOD][i], 0.7), Vector3.ZERO, true)
			b.box(Vector3((i - 1) * 2.8, h * 0.45, -1.65), Vector3(0.12, h * 0.7, 0.14), WROUGHT)
			b.box(Vector3((i - 1) * 2.8, h * 0.45, -1.65), Vector3(1.9, 0.12, 0.14), WROUGHT)
		b.box(Vector3(0, 0.95, 0.3), Vector3(2.6, 1.1, 1.1), NIGHT_STONE)
		b.box(Vector3(0, 1.55, 0.3), Vector3(3.0, 0.18, 1.4), PALE_STONE)
		b.box(Vector3(0, 1.67, 0.3), Vector3(0.9, 0.06, 1.44), Color("8a1830"))
		for x in [-1.1, -0.7, 0.7, 1.1]:
			_candle(b, Vector3(x, 1.65, 0.3), 0.36), tomb_ring, 11)


static func _bones(b: DecorKit.Brush, at: Vector3, s: float) -> void:
	for i in 7:
		var a := float(i) * 1.7
		b.limb([at + Vector3(cos(a) * 0.75, 0.08 + 0.09 * (i % 4), sin(a) * 0.6) * s, at + Vector3(-cos(a) * 0.6, 0.14 + 0.13 * (i % 3), -sin(a) * 0.7) * s], 0.075 * s, 0.075 * s, PALE_STONE.darkened(0.06 * (i % 3)), false, 5)
	for i in 3:
		b.rock(at + Vector3(cos(i * 2.1) * 0.35, 0.34, sin(i * 2.1) * 0.3) * s, Vector3(0.42, 0.4, 0.46) * s, PALE_STONE)


static func _stone_knight(b: DecorKit.Brush, whole: bool) -> void:
	var stone := TOMB_STONE.darkened(0.06)
	b.box(Vector3(0, 0.35, 0), Vector3(1.6, 0.7, 1.3), NIGHT_STONE)
	for s in [-1.0, 1.0]:
		b.box(Vector3(0.27 * s, 1.25, 0), Vector3(0.4, 1.2, 0.5), stone)
	_lathe(b, Vector3(0, 1.8, 0), [Vector2(0.6, 0), Vector2(0.75, 0.9), Vector2(0.5, 1.2)], stone, 8)
	b.cyl(Vector3(0, 2.0, 0.6), 0.55, 0.12, stone.darkened(0.2), Vector3(90, 0, 0), 8)
	if whole:
		b.ball(Vector3(0, 3.35, 0), Vector3(0.7, 0.8, 0.75), stone)
		b.box(Vector3(0, 3.35, 0.36), Vector3(0.5, 0.1, 0.1), Color("100c12"))
		b.cone(Vector3(0, 3.95, 0), 0.12, 0.6, Color("8a1830"))
	else:
		b.ball(Vector3(1.2, 0.35, 0.8), Vector3(0.7, 0.75, 0.75), stone)
	for s in [-1.0, 1.0]:
		b.ball(Vector3(0.75 * s, 2.85, 0), Vector3(0.6, 0.5, 0.6), stone.lightened(0.1))
	b.limb([Vector3(0.8, 2.7, 0), Vector3(1.0, 2.0, 0.3)], 0.17, 0.14, stone, false, 6)
	b.cyl(Vector3(1.0, 2.3, 0.35), 0.05, 4.0, WROUGHT, Vector3.ZERO, 5)
	b.cone(Vector3(1.0, 4.55, 0.35), 0.16, 0.7, Color("b8c0ce"))


static func _cauldron(b: DecorKit.Brush, brew: Color) -> void:
	for i in 3:
		var a := TAU * float(i) / 3.0
		b.limb([Vector3(cos(a) * 0.7, 0.7, sin(a) * 0.7), Vector3(cos(a) * 0.95, 0, sin(a) * 0.95)], 0.12, 0.07, WROUGHT, false, 5)
		b.rock(Vector3(cos(a + 1.0) * 1.2, 0.12, sin(a + 1.0) * 1.2), Vector3(0.7, 0.4, 0.6), NIGHT_STONE, Vector3(0, i * 50.0, 0))
	_lathe(b, Vector3(0, 0.35, 0), [Vector2(0.35, 0), Vector2(0.95, 0.35), Vector2(1.05, 0.8), Vector2(0.85, 1.2), Vector2(1.0, 1.32)], WROUGHT.lightened(0.08), 12, 0.0, 0)
	b.cyl(Vector3(0, 0.0, 0), 0.9, 0.12, Color("ff7a2a"), Vector3.ZERO, 8)
	_slab(b, Vector3(0, 1.5, 0), 0.9, 0.9, 0.04, Color(brew, 0.5), 0.2, true)
	for i in 5:
		b.shape("dome", Vector3(cos(i * 2.4) * 0.5, 1.6, sin(i * 2.4) * 0.45), Vector3.ONE * (0.24 + 0.09 * (i % 3)), Color(brew.lightened(0.35), 0.3), Vector3.ZERO, true)
	b.limb([Vector3(0.2, 1.4, 0), Vector3(0.9, 2.7, -0.3)], 0.06, 0.05, Color("7a5a3a"), false, 5)
	b.shaft(Vector3(0, 1.6, 0), 0.9, 1.6, 3.2, brew, 0.3)


static func _pumpkin(b: DecorKit.Brush, s: float) -> void:
	for i in 2:
		var tris := []
		var rows := [Vector2(0.25, 0.02), Vector2(0.55, 0.2), Vector2(0.62, 0.46), Vector2(0.46, 0.74), Vector2(0.14, 0.76)]
		for j in range(i, 14, 2):
			var a := TAU * float(j) / 14.0
			var c := TAU * float(j + 1) / 14.0
			for t in 4:
				var k0: float = rows[t].x * (0.88 if j % 2 == 0 else 1.0) * s
				var k1: float = rows[t].x * (1.0 if j % 2 == 0 else 0.88) * s
				var u0: float = rows[t + 1].x * (0.88 if j % 2 == 0 else 1.0) * s
				var u1: float = rows[t + 1].x * (1.0 if j % 2 == 0 else 0.88) * s
				var p := Vector3(cos(a) * k0, rows[t].y * s, sin(a) * k0)
				var q := Vector3(cos(c) * k1, rows[t].y * s, sin(c) * k1)
				var u := Vector3(cos(a) * u0, rows[t + 1].y * s, sin(a) * u0)
				var v := Vector3(cos(c) * u1, rows[t + 1].y * s, sin(c) * u1)
				var hint := Vector3(cos(a), float(t) - 1.2, sin(a))
				tris.append([p, q, u, hint])
				tris.append([q, v, u, hint])
		_facets(b, tris, Color("e8762c") if i == 0 else Color("c85a20"), false, SurfaceKit.KIND_NONE)
	b.limb([Vector3(0, 0.78, 0) * s, Vector3(0.06, 1.0, 0) * s, Vector3(0.2, 1.1, 0) * s], 0.09 * s, 0.05 * s, Color("5a6a34"), false, 5)
	for x in [-1.0, 1.0]:
		b.shape("crystal", Vector3(0.17 * x, 0.52, 0.6) * s, Vector3(0.17, 0.2, 0.1) * s, Color(CANDLE, 0.4), Vector3.ZERO, true)
	b.box(Vector3(0, 0.29, 0.61) * s, Vector3(0.42, 0.09, 0.08) * s, Color(CANDLE, 0.4), Vector3.ZERO, true)


static func _witch_tower(b: DecorKit.Brush) -> void:
	var stone := NIGHT_STONE.lightened(0.06)
	b.limb([Vector3(0, -0.2, 0), Vector3(0.25, 2.6, 0), Vector3(-0.1, 5.4, 0)], 2.0, 1.45, stone, false, 9, SurfaceKit.KIND_MASONRY)
	_lathe(b, Vector3(-0.1, 5.2, 0), [Vector2(1.4, -0.2), Vector2(2.1, 0.5), Vector2(2.1, 2.2)], Color("4a3a3a"), 9, 0.0, SurfaceKit.KIND_WOOD)
	for i in 9:
		var a := TAU * float(i) / 9.0
		b.box(Vector3(-0.1 + cos(a) * 2.12, 6.6, sin(a) * 2.12), Vector3(0.16, 1.8, 0.16), Color("2b2226"))
	b.limb([Vector3(-0.1, 7.2, 0), Vector3(0.1, 8.8, 0), Vector3(0.7, 10.2, 0), Vector3(1.7, 10.9, 0)], 2.75, 0.05, Color("4c2a5c"), false, 9, SurfaceKit.KIND_ROOF)
	b.ring(Vector3(-0.08, 7.45, 0), 2.55, 0.2, Color("6c3f80"))
	b.box(Vector3(-0.1, 6.5, 2.1), Vector3(0.8, 0.95, 0.12), Color("8cf05a"), Vector3.ZERO, true)
	b.box(Vector3(-0.1, 6.5, 2.17), Vector3(0.08, 1.0, 0.08), WROUGHT)
	b.box(Vector3(0.6, 3.4, 1.62), Vector3(0.5, 0.8, 0.12), Color(CANDLE, 0.7), Vector3(0, 12, 0), true)
	b.box(Vector3(0, 1.0, 1.92), Vector3(1.1, 2.0, 0.16), Color("5a3a30"))
	b.box(Vector3(0, 2.1, 1.92), Vector3(1.4, 0.22, 0.24), TOMB_STONE)
	_lantern(b, Vector3(1.75, 5.5, 1.2), 0.5, 0.9)


## A winged angel, 14 tall, bowed over folded hands.
static func _angel(b: DecorKit.Brush) -> void:
	_lathe(b, Vector3.ZERO, [Vector2(3.6, 0), Vector2(2.8, 3.0), Vector2(1.9, 7.0), Vector2(2.1, 9.4), Vector2(1.0, 10.6)], PALE_STONE.darkened(0.1), 10, 0.05)
	b.ball(Vector3(0, 11.8, 0.7), Vector3(2.0, 2.4, 2.1), PALE_STONE)
	for s in [-1.0, 1.0]:
		b.limb([Vector3(1.9 * s, 9.4, 0), Vector3(2.3 * s, 7.4, 1.4), Vector3(0.2 * s, 7.8, 2.5)], 0.8, 0.45, PALE_STONE.darkened(0.05), false, 6)
		b.limb([Vector3(0.8 * s, 9.4, -1.4), Vector3(4.0 * s, 13.0, -2.4), Vector3(6.6 * s, 13.6, -2.4)], 0.7, 0.3, PALE_STONE, false, 5)
		for i in 7:
			b.leaf(Vector3((1.4 + i * 0.85) * s, 10.8 + minf(i * 0.6, 2.6), -2.2), 1.9, 8.4 - i * 0.5, PALE_STONE.darkened(0.04 * (i % 3)), Vector3(74, (14 + i * 9) * s, 0))


## The reaper: hooded, twelve storeys tall, its scythe over the field, a red lamp in hand.
static func _reaper(b: DecorKit.Brush) -> void:
	var robe := Color("262331")
	_lathe(b, Vector3.ZERO, [Vector2(13, -1), Vector2(9.5, 5), Vector2(7.0, 14), Vector2(6.6, 21), Vector2(7.2, 25), Vector2(3.0, 29)], robe, 14, 0.09)
	_lathe(b, Vector3(0, 0, 0.5), [Vector2(7.4, 13.0), Vector2(7.6, 14.2)], Color("5a1826"), 14, 0.06, 0)
	b.limb([Vector3(0, 27, -1.5), Vector3(0, 32, -1.0), Vector3(0, 35.5, 1.5), Vector3(0, 37, -1.5)], 4.6, 0.6, robe.lightened(0.05), false, 10, SurfaceKit.KIND_STONE)
	b.ball(Vector3(0, 31.4, 2.4), Vector3(5.6, 6.6, 4.4), Color("08070c"))
	for s in [-1.0, 1.0]:
		b.ball(Vector3(1.15 * s, 31.6, 4.5), Vector3(0.95, 0.75, 0.5), BLOOD, true)
	b.limb([Vector3(6.0, 25, 0), Vector3(10.5, 19, 4), Vector3(9.5, 17.5, 10)], 2.4, 2.9, robe.lightened(0.08), false, 8, SurfaceKit.KIND_STONE)
	b.limb([Vector3(-6.0, 25, 0), Vector3(-10.5, 20, 4), Vector3(-10, 21.0, 9)], 2.4, 2.9, robe.lightened(0.08), false, 8, SurfaceKit.KIND_STONE)
	for i in 4:
		b.limb([Vector3(8.8 + i * 0.6, 17.5, 11), Vector3(8.9 + i * 0.6, 16.2, 12.6), Vector3(9.0 + i * 0.55, 15.0, 11.8)], 0.36, 0.2, PALE_STONE, false, 5)
		b.limb([Vector3(-10.6 + i * 0.5, 21.6, 10), Vector3(-10.8 + i * 0.5, 21.4, 11.6), Vector3(-10.3 + i * 0.4, 20.2, 11.2)], 0.36, 0.2, PALE_STONE, false, 5)
	# Scythe.
	b.limb([Vector3(-9.0, 0, 13), Vector3(-10.4, 20, 11), Vector3(-9.6, 41, 9)], 0.6, 0.45, Color("4c3a34"), false, 6, SurfaceKit.KIND_WOOD)
	_facets(b, _blade(Vector3(-9.6, 40.5, 9), 24.0, 6.2), Color("c4ccda"), false, 0)
	b.ball(Vector3(-9.6, 40.5, 9), Vector3.ONE * 2.2, Color("8a6a3c"))
	# Lamp.
	b.box(Vector3(9.5, 12.4, 11.8), Vector3(0.2, 5.0, 0.2), WROUGHT)
	_at(b, Vector3(9.5, 10.6, 11.8), 0.0, 6.0, func(c):
		c.box(Vector3.ZERO, Vector3(0.36, 0.5, 0.36), Color("ff4a4a"), Vector3.ZERO, true)
		c.box(Vector3(0, -0.28, 0), Vector3(0.5, 0.08, 0.5), WROUGHT)
		c.roof(Vector3(0, 0.38, 0), 0.62, 0.62, 0.28, WROUGHT, 0.0)
		for x in [-1.0, 1.0]:
			for z in [-1.0, 1.0]:
				c.box(Vector3(0.19 * x, 0, 0.19 * z), Vector3(0.05, 0.52, 0.05), WROUGHT))
	b.shaft(Vector3(9.5, 0, 12), 7.0, 1.5, 11.0, BLOOD, 0.35)
	b.pool(Vector3(9.5, 0.2, 12), 12.0, BLOOD, 0.4)
	for i in 9:
		b.rock(Vector3(-14 + i * 3.4, 0.5, 9 + 3 * sin(i * 1.8)), Vector3(4.5, 3.0 + 1.5 * (i % 3), 4.0), NIGHT_STONE, Vector3(0, i * 40.0, 0))


## A crescent blade from `at` out along +x, drooping.
static func _blade(at: Vector3, l: float, w: float) -> Array:
	var tris := []
	var last_up := at + Vector3(0, w * 0.35, 0)
	var last_low := at - Vector3(0, w * 0.4, 0)
	for i in range(1, 9):
		var t := float(i) / 8.0
		var mid := at + Vector3(l * t, 2.5 * sin(t * PI) - l * 0.36 * t * t, 0)
		var half := w * 0.4 * (1.0 - t * t)
		var up := mid + Vector3(0, half, 0)
		var low := mid - Vector3(0, half * 1.1, 0)
		for z in [-0.3, 0.3]:
			var o := Vector3(0, 0, z)
			tris.append([last_up + o, last_low + o * 0.1, up + o, Vector3(0, 0, z)])
			tris.append([last_low + o * 0.1, low + o * 0.1, up + o, Vector3(0, 0, z)])
		last_up = up
		last_low = low
	return tris


## The cathedral: two spired towers, a gable with a burning rose window, a ruined nave.
static func _cathedral(b: DecorKit.Brush) -> void:
	var wall := Color("3a3644")
	var trim := Color("7d7680")
	var slate := Color("221f2e")
	b.box(Vector3(0, 0.8, 4), Vector3(48, 1.8, 20), trim.darkened(0.3))
	b.box(Vector3(0, 0.6, 15), Vector3(22, 1.2, 5), trim.darkened(0.2))
	b.box(Vector3(0, 13, 0), Vector3(17, 26, 8), wall)
	_facets(b, [[Vector3(-8.5, 26, 3), Vector3(8.5, 26, 3), Vector3(0, 37, 3), Vector3(0, 0, 1)], [Vector3(-8.5, 26, -3), Vector3(8.5, 26, -3), Vector3(0, 37, -3), Vector3(0, 0, -1)],
		[Vector3(-9.2, 25.6, 4), Vector3(0, 37.6, 4), Vector3(-9.2, 25.6, -4), Vector3(-1, 1, 0)], [Vector3(0, 37.6, 4), Vector3(0, 37.6, -4), Vector3(-9.2, 25.6, -4), Vector3(-1, 1, 0)],
		[Vector3(9.2, 25.6, 4), Vector3(0, 37.6, 4), Vector3(9.2, 25.6, -4), Vector3(1, 1, 0)], [Vector3(0, 37.6, 4), Vector3(0, 37.6, -4), Vector3(9.2, 25.6, -4), Vector3(1, 1, 0)]], slate)
	for s in [-1.0, 1.0]:
		var tall := 31.0 if s < 0.0 else 37.0
		var x := 14.0 * float(s)
		b.box(Vector3(x, tall * 0.5, 0.5), Vector3(10, tall, 10), wall.lightened(0.04))
		for y in [0.34, 0.67, 1.0]:
			b.box(Vector3(x, tall * y, 0.5), Vector3(11.2, 0.9, 11.2), trim)
		for cx in [-1.0, 1.0]:
			for cz in [-1.0, 1.0]:
				b.box(Vector3(x + 5.0 * cx, tall * 0.42, 0.5 + 5.0 * cz), Vector3(1.8, tall * 0.84, 1.8), trim.darkened(0.18))
				b.roof(Vector3(x + 4.7 * cx, tall + 2.6, 0.5 + 4.7 * cz), 2.0, 2.0, 5.0, slate, 0.0)
		b.roof(Vector3(x, tall + 9.5, 0.5), 9.6, 9.6, 19.0, slate.lightened(0.05), 0.0)
		b.box(Vector3(x, tall + 20.4, 0.5), Vector3(0.4, 4.4, 0.4), WROUGHT)
		b.box(Vector3(x, tall + 21.0, 0.5), Vector3(2.4, 0.4, 0.4), WROUGHT)
		for i in 2:
			for y in [0.16, 0.49, 0.8]:
				var p := Vector3(x - 1.9 + i * 3.8, tall * y - 1.6, 5.7)
				b.box(p + Vector3(0, 1.8, 0), Vector3(1.6, 5.0, 0.2), Color(CANDLE if y > 0.3 else BLOOD, 0.8), Vector3.ZERO, true)
				_pointed_arch(b, p - Vector3(0, 0.9, -0.15), 2.2, 6.6, 0.32, trim)
	# Rose window.
	var c := Vector3(0, 20.5, 4.2)
	b.cyl(c, 5.6, 0.3, Color("120a10"), Vector3(90, 0, 0), 16)
	for i in 12:
		var a := TAU * float(i) / 12.0
		var o := Vector3(cos(a), sin(a), 0)
		b.shape("crystal", c + o * 3.5 + Vector3(0, 0, 0.25), Vector3(1.75, 3.3, 0.3), Color([BLOOD, Color("ff8a3a")][i % 2], 0.8), Vector3(0, 0, rad_to_deg(a) + 90.0), true)
		b.box(c + o * 2.9 + Vector3(0, 0, 0.42).rotated(Vector3.BACK, a), Vector3(5.6, 0.24, 0.3), trim, Vector3(0, 0, rad_to_deg(a)))
	b.ball(c + Vector3(0, 0, 0.3), Vector3(2.1, 2.1, 0.7), Color("ffd070"), true)
	b.ring(c + Vector3(0, 0, 0.3), 5.6, 0.75, trim.lightened(0.1), Vector3(90, 0, 0))
	b.ring(c + Vector3(0, 0, 0.4), 2.0, 0.3, trim.lightened(0.1), Vector3(90, 0, 0))
	# Doors and the gallery above them.
	for i in 3:
		var w: float = [4.0, 5.6, 4.0][i]
		var h: float = [8.0, 11.0, 8.0][i]
		var p := Vector3([-14.0, 0.0, 14.0][i], 1.5, 5.6 if i != 1 else 4.4)
		b.box(p + Vector3(0, h * 0.36, 0.1), Vector3(w * 0.86, h * 0.75, 0.3), Color("0a070b"))
		for j in 2:
			_pointed_arch(b, p + Vector3(0, 0, 0.3 + j * 0.5), w + j * 1.4, h + j * 1.4, 0.5, trim.darkened(0.12 * j))
	b.box(Vector3(0, 13.6, 4.4), Vector3(17, 0.8, 1.4), trim)
	for i in 9:
		b.cyl(Vector3((i - 4) * 1.9, 12.2, 4.6), 0.26, 2.4, trim, Vector3.ZERO, 6)
	# The nave behind, its roof gone: ribs against the sky.
	for i in 4:
		var z := -7.0 - i * 6.0
		_pointed_arch(b, Vector3(0, 0, z), 15.0, 27.0 - i * 2.5, 0.8, trim.darkened(0.1))
		for s in [-1.0, 1.0]:
			b.limb([Vector3(16 * s, 0, z), Vector3(15 * s, 12, z), Vector3(8 * s, 18, z)], 0.9, 0.6, wall, false, 4, SurfaceKit.KIND_STONE)
	b.pool(Vector3(0, 1.9, 13), 18.0, BLOOD, 0.35, 18)
	b.shaft(c + Vector3(0, -6, 1), 6.0, 9.0, 16.0, BLOOD, 0.16)


# ---------------------------------------------------------------- the poison swamp

const BARK := Color("5a4636")
const BARK_DARK := Color("33281f")
const MOSS := Color("6c9234")
const MOSS_DARK := Color("23453a")
const TOXIC := Color("b4f23a")
const LOTUS := Color("f27ab2")
const VENOM := Color("7c3f9a")
const REED := Color("c9b27c")
const JAR := Color("ffdc6e")


static func _swamp(k: DecorKit) -> void:
	var legs := _legs(k)
	_claim_scenes(k)
	var rng := k.rng
	var tone := Tone.new()
	_wash(k, tone, Color("08140f"), 0.8, Color("4a3c24"), 0.5)
	tone.blot(BOSS.x, BOSS.z, 13, 13, Color("0c1a12"), 0.8, rng, 0.75)
	_shade_scenes(k, tone, Color("08110b"))
	var pools := k.spots(k.n(10, 4), 3.4, 14.0)
	for p in pools:
		tone.blot(p.x, p.z, 5.0, 4.2, Color("1a1410"), 0.8, rng)
	_lay(k, tone)
	await k.pace()
	# The poison pools, one mesh with every glow on the ground.
	var lamps := _along_trail(k, legs, 12.0, 3.9)
	k.site("ToxicGround", Vector3.ZERO, 0.0, func(b: DecorKit.Brush):
		for i in pools.size():
			var p := pools[i]
			_slab(b, p + Vector3(0, 0.06, 0), 2.5, 1.9, 0.02, Color("5f9c26"), i * 1.3, true)
			_slab(b, p + Vector3(0.15, 0.09, 0.1), 1.8, 1.25, 0.02, Color("93d432", 0.8), i * 1.3 + 0.3, true)
			for j in 6:
				b.shape("crystal", p + Vector3(cos(j * 2.4 + i) * 1.3, 0.12, sin(j * 2.4 + i) * 0.95), Vector3.ONE * (0.25 + 0.16 * (j % 3)), Color(Color("d6ff7a"), 0.4), Vector3.ZERO, true)
			b.pool(p + Vector3(0, 0.12, 0), 4.4, TOXIC, 0.2)
		for t in lamps:
			b.pool(t * Vector3(0, 0.1, 0.4), 3.4, JAR, 0.3)
		b.pool(BOSS + Vector3(0, 0.1, 0), 11.0, TOXIC, 0.16, 24), 0.0)
	var shores: Array[Transform3D] = []
	for i in pools.size():
		shores.append(Transform3D(Basis(Vector3.UP, i * 1.3), pools[i]))
	_many(k, "PoolShores", func(b: DecorKit.Brush):
		for i in 8:
			var a := TAU * float(i) / 8.0
			b.rock(Vector3(cos(a) * 2.65, 0.08, sin(a) * 2.05), Vector3(1.4, 0.4 + 0.25 * (i % 3), 0.9), [BARK_DARK, MOSS_DARK, Color("4a4c44")][i % 3], Vector3(0, i * 40.0, 6))
		_at(b, Vector3(1.9, 0, -1.8), 0.4, 1.0, _pitcher)
		_lotus(b, Vector3(-1.1, 0.12, 0.5), 0.85)
		_pad(b, Vector3(0.7, 0.13, 0.9), 0.6, 1.0)
		for i in 6:
			b.limb([Vector3(-2.3 + 0.2 * i, 0, -1.6 + 0.15 * (i % 3)), Vector3(-2.5 + 0.25 * i, 1.3 + 0.25 * (i % 3), -1.7)], 0.045, 0.02, MOSS, false, 4)
			if i % 2 == 0:
				b.cyl(Vector3(-2.48 + 0.25 * i, 1.35 + 0.25 * (i % 3), -1.7), 0.09, 0.45, Color("6a4228"), Vector3.ZERO, 6), shores, [], true)
	# The boardwalk beside the trail, with jars of fireflies.
	var walks: Array[Transform3D] = []
	for x in [-56.0, -52.0, -40.0, -36.0, -32.0, 11.0, 15.0, 33.0, 37.0, 50.0, 54.0]:
		var z := _trail_z(x) + (4.9 if int(x) % 3 != 0 else -4.9)
		if _off_ways(k, legs, x, z, 1.0):
			walks.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.08, 0.08)), Vector3(x, 0, z)))
	_many(k, "Boardwalk", func(b: DecorKit.Brush):
		for i in 7:
			b.box(Vector3((i - 3) * 0.58, 0.2, 0.05 * sin(i * 2.0)), Vector3(0.5, 0.09, 1.7), BARK.lightened(0.09 * (i % 3)), Vector3(0, 3.0 * sin(i * 1.7), 0))
		for s in [-1.0, 1.0]:
			b.box(Vector3(0, 0.1, 0.6 * s), Vector3(4.1, 0.14, 0.16), BARK_DARK)
		for x in [-1.9, 1.9]:
			b.cyl(Vector3(x, 0.45, -0.85), 0.1, 1.1, BARK_DARK, Vector3.ZERO, 6)
			b.rock(Vector3(x, 1.02, -0.85), Vector3(0.28, 0.16, 0.28), MOSS)
		b.limb([Vector3(-1.9, 0.9, -0.85), Vector3(0, 0.62, -0.85), Vector3(1.9, 0.9, -0.85)], 0.04, 0.04, REED, false, 4), walks)
	_many(k, "FireflyJars", func(b: DecorKit.Brush):
		b.limb([Vector3(0, 0, 0), Vector3(0.12, 1.4, 0), Vector3(-0.05, 2.7, 0), Vector3(0, 3.0, 0.5), Vector3(0, 2.8, 0.9)], 0.13, 0.05, BARK, false, 6, SurfaceKit.KIND_WOOD)
		b.limb([Vector3(0, 1.9, 0), Vector3(0.35, 2.5, -0.1)], 0.06, 0.02, BARK, false, 4)
		b.rock(Vector3(0, 0.1, 0), Vector3(0.9, 0.4, 0.9), MOSS_DARK)
		b.box(Vector3(0, 2.66, 0.9), Vector3(0.03, 0.3, 0.03), REED)
		b.cyl(Vector3(0, 2.52, 0.9), 0.15, 0.1, BARK_DARK, Vector3.ZERO, 8)
		b.ball(Vector3(0, 2.25, 0.9), Vector3(0.46, 0.56, 0.46), Color(JAR, 0.4), true)
		b.cyl(Vector3(0, 2.3, 0.9), 0.245, 0.05, REED, Vector3.ZERO, 8)
		b.leaf(Vector3(0, 2.75, 0.1), 0.3, 0.7, MOSS, Vector3(30, 60, 0)), lamps)
	await k.pace()
	var shrooms: Array[Transform3D] = []
	for p in k.spots(k.n(8, 4), 1.9, 12.0):
		shrooms.append(k.put(p, rng.randf_range(0.8, 1.25)))
	_many(k, "VenomShrooms", func(b: DecorKit.Brush):
		_shroom(b, Vector3.ZERO, 1.9, 1.05, VENOM, TOXIC)
		_shroom(b, Vector3(0.95, 0, 0.45), 1.15, 0.7, VENOM.lightened(0.15), TOXIC)
		_shroom(b, Vector3(-0.8, 0, 0.6), 0.8, 0.5, Color("b8569c"), JAR)
		b.rock(Vector3(0, 0.05, 0.1), Vector3(2.8, 0.5, 2.2), MOSS_DARK), shrooms, [], true)
	await k.pace()
	_swamp_camps(k, legs)
	await k.pace()
	# The toad king's court: pads and lotus thrones round a ring of slime, idols watching.
	k.site("BossCourt", BOSS, 0.0, func(b: DecorKit.Brush):
		# A lily pad fit for a king, notched towards the trail.
		_flag(b, Vector3(0, TONE_Y + 0.004, 0), 0.0, 9.6, -PI * 0.5 + 0.16, PI * 1.5 - 0.16, Color("1f4a2c"))
		_flag(b, Vector3(0, FLAT_Y, 0), 9.1, 9.7, -PI * 0.5 + 0.16, PI * 1.5 - 0.16, Color("8fb23c"))
		_flag(b, Vector3(0, FLAT_Y, 0), 8.6, 8.72, -PI * 0.5 + 0.2, PI * 1.5 - 0.2, Color(TOXIC, 0.6), true)
		for i in 13:
			var a := -PI * 0.5 + 0.35 + (TAU - 0.7) * float(i) / 12.0
			_petal(b, Vector3(0, FLAT_Y, 0), a, 0.6, 9.0, 0.42, Color("5f9440"))
			for t in [-1.0, 1.0]:
				_petal(b, Vector3(cos(a), 0, sin(a)) * 4.6 + Vector3(0, FLAT_Y, 0), a + 0.5 * t, 0.0, 3.4, 0.24, Color("3f7438"))
		for i in 9:
			var a := float(i) * 2.4
			_slab(b, Vector3(cos(a), 0, sin(a)) * (2.6 + 0.6 * i) + Vector3(0, FLAT_Y, 0), 0.32 + 0.1 * (i % 3), 0.3, 0.005, Color(TOXIC, 0.6), a, true)
		for i in 10:
			var a := TAU * (float(i) + 0.5) / 10.0
			var o := Vector3(cos(a), 0, sin(a)) * 11.6
			if i % 2 == 0:
				_at(b, o, -a - PI * 0.5, 0.62 if sin(a) < 0.2 else 0.42, _frog_guard)
			else:
				_pad(b, o + Vector3(0, 0.08, 0), 1.6, a)
				_lotus(b, o + Vector3(0, 0.14, 0), 1.7), 70.0)
	_gates(k, _root_gate, true)
	await k.pace()
	# Past the edge: a wall of mangroves, stilt huts, the mother tree and the toad god.
	var grove := _rim(k, k.n(13, 8), 11.0, 0.35, 0.85, 1.35)
	_many(k, "Mangroves", func(b: DecorKit.Brush): _mangrove(b, 12.0, 6, false), grove, [], false, true)
	var huts: Array[Transform3D] = []
	for a in [0.3, 1.75, 3.45, 4.2, 5.75]:
		huts.append(Transform3D(Basis(Vector3.UP, -float(a) - PI * 0.5).scaled(Vector3.ONE * 1.5), Vector3(cos(a), 0, sin(a)) * (k.radius + 6.0)))
	_many(k, "StiltHuts", _stilt_hut, huts)
	_landmark(k, "MotherTree", -0.42, 38.0, func(b: DecorKit.Brush): _mangrove(b, 46.0, 11, true))
	await k.pace()
	_landmark(k, "ToadGod", -2.0, 26.0, func(b: DecorKit.Brush):
		_at(b, Vector3(0, -3.0, 0), 0.0, 6.2, _frog_idol)
		_slab(b, Vector3(0, 0.1, 6), 24, 13, 0.05, Color("5f9c26"), 0.3, true, 0, 17)
		_slab(b, Vector3(0, 0.25, 8), 17, 8, 0.05, Color("93d432", 0.8), 0.7, true, 0, 17)
		b.pool(Vector3(0, 0.5, 8), 26, TOXIC, 0.3)
		for i in 7:
			_pad(b, Vector3(-17 + i * 5.6, 0.4, 13 + 3 * sin(i * 2.0)), 3.0 + (i % 3), i * 1.1)
			if i % 2 == 0:
				_lotus(b, Vector3(-17 + i * 5.6, 0.7, 13 + 3 * sin(i * 2.0)), 4.6))


static func _pad(b: DecorKit.Brush, at: Vector3, r: float, turn: float) -> void:
	var tris := []
	for i in 11:
		var a := turn + TAU * 0.94 * float(i) / 11.0
		var c := turn + TAU * 0.94 * float(i + 1) / 11.0
		tris.append([at, at + Vector3(cos(a), 0.05, sin(a)) * r, at + Vector3(cos(c), 0.05, sin(c)) * r, Vector3.UP])
	_facets(b, tris, Color("4f8a3c"), false, 0)


static func _lotus(b: DecorKit.Brush, at: Vector3, s: float) -> void:
	for i in 8:
		b.leaf(at, 0.36 * s, 0.78 * s, LOTUS, Vector3(-26, i * 45.0, 0))
	for i in 6:
		b.leaf(at + Vector3(0, 0.04 * s, 0), 0.3 * s, 0.66 * s, LOTUS.lightened(0.4), Vector3(-54, i * 60.0 + 20.0, 0))
	b.crystal(at + Vector3(0, 0.05 * s, 0), 0.14 * s, 0.34 * s, Color("ffe07a"), Vector3.ZERO, true)


## A pitcher plant: a tall trap with a crimson lip, its lid, and two young ones.
static func _pitcher(b: DecorKit.Brush) -> void:
	for p in [[0.0, 0.0, 1.0], [0.6, 0.35, 0.62], [-0.5, 0.45, 0.5]]:
		var s: float = p[2]
		var at := Vector3(p[0], 0, p[1])
		_lathe(b, at, [Vector2(0.1, 0) * s, Vector2(0.34, 0.5) * s, Vector2(0.4, 1.0) * s, Vector2(0.26, 1.7) * s, Vector2(0.36, 2.0) * s], Color("8fb83c"), 9, 0.0, 0)
		_lathe(b, at, [Vector2(0.405, 0.75) * s, Vector2(0.41, 1.05) * s, Vector2(0.33, 1.4) * s], Color("a83a5a"), 9, 0.0, 0)
		b.cyl(at + Vector3(0, 2.0 * s, 0), 0.43 * s, 0.13 * s, Color("c42a52"), Vector3.ZERO, 9)
		b.cyl(at + Vector3(0, 2.05 * s, 0), 0.3 * s, 0.06 * s, Color("1a120c"), Vector3.ZERO, 8)
		b.leaf(at + Vector3(0, 2.0 * s, -0.34 * s), 0.8 * s, 0.95 * s, Color("8fb83c"), Vector3(-42, 0, 0))
	for i in 5:
		b.leaf(Vector3.ZERO, 0.4, 1.3, MOSS, Vector3(-18, i * 72.0, 0))


static func _shroom(b: DecorKit.Brush, at: Vector3, h: float, r: float, cap: Color, spot: Color) -> void:
	b.limb([at, at + Vector3(0.08 * h, h * 0.5, 0), at + Vector3(0, h, 0)], r * 0.3, r * 0.18, Color("e4d6bc"), false, 7)
	b.cyl(at + Vector3(0.03 * h, h * 0.68, 0), r * 0.33, r * 0.08, Color("cbb898"), Vector3.ZERO, 8)
	_lathe(b, at + Vector3(0, h * 0.94, 0), [Vector2(1.02, -0.05) * r, Vector2(0.96, 0.3) * r, Vector2(0.7, 0.65) * r, Vector2(0.34, 0.84) * r, Vector2(0.0, 0.88) * r], cap, 11, 0.0, SurfaceKit.KIND_NONE)
	b.cyl(at + Vector3(0, h * 0.945, 0), r * 0.93, r * 0.06, Color("d8b8c8"), Vector3.ZERO, 9)
	for i in (6 if r > 0.9 else 4):
		var a := float(i) * 2.4
		var t := 0.35 + 0.11 * float(i)
		b.shape("crystal", at + Vector3(cos(a) * r * sin(t), h * 0.94 + r * 0.83 * cos(t), sin(a) * r * sin(t)), Vector3(0.32, 0.2, 0.32) * r, Color(spot, 0.7), Vector3.ZERO, true)


## A mangrove `h` tall on arching roots; the `grand` one carries huts of light and moss.
static func _mangrove(b: DecorKit.Brush, h: float, roots: int, grand: bool) -> void:
	var bark := BARK if not grand else Color("4d3c30")
	b.limb([Vector3(0, h * 0.2, 0), Vector3(h * 0.03, h * 0.45, 0), Vector3(-h * 0.02, h * 0.74, 0)], h * 0.1, h * 0.06, bark, false, 9, SurfaceKit.KIND_WOOD)
	for i in roots:
		var a := TAU * (float(i) + 0.3 * sin(i * 2.7)) / float(roots)
		var o := Vector3(cos(a), 0, sin(a))
		var far := h * (0.34 + 0.08 * sin(i * 1.9))
		b.limb([Vector3(0, h * 0.27, 0) + o * h * 0.05, o * far * 0.55 + Vector3(0, h * 0.23, 0), o * far * 0.9 + Vector3(0, h * 0.09, 0), o * far - Vector3(0, h * 0.02, 0)], h * 0.036, h * 0.02, bark.lightened(0.05 * (i % 3)), false, 6, SurfaceKit.KIND_WOOD)
		if grand:
			b.limb([o * far * 0.6 + Vector3(0, h * 0.22, 0), o.rotated(Vector3.UP, 0.3) * far * 0.85 + Vector3(0, h * 0.1, 0), o.rotated(Vector3.UP, 0.4) * far * 0.95], h * 0.02, h * 0.012, bark, false, 5, SurfaceKit.KIND_WOOD)
	var crowns := 9 if grand else 5
	for i in crowns:
		var a := TAU * float(i) / float(crowns) + 0.4
		var d := h * (0.24 if i % 2 == 0 else 0.33)
		var p := Vector3(cos(a) * d, h * (0.78 + 0.06 * sin(i * 2.3)), sin(a) * d)
		b.limb([Vector3(0, h * 0.6, 0), Vector3(p.x * 0.6, h * 0.68, p.z * 0.6), p], h * 0.04, h * 0.02, bark, false, 5, SurfaceKit.KIND_WOOD)
		b.rock(p, Vector3(h * 0.38, h * 0.2, h * 0.36), MOSS_DARK.lightened(0.04 * (i % 3)), Vector3(0, i * 51.0, 4))
		b.rock(p + Vector3(0, h * 0.055, 0), Vector3(h * 0.29, h * 0.14, h * 0.27), MOSS.darkened(0.12 * (i % 2)), Vector3(0, i * 77.0, 0))
		for j in (5 if grand else 2):
			var q := p + Vector3(cos(j * 2.2 + i) * h * 0.13, -h * 0.05, sin(j * 2.2 + i) * h * 0.13)
			var l := h * (0.13 + 0.05 * (j % 3))
			if grand:
				b.cloth(q - Vector3(0, l * 0.5, 0), Vector3(h * 0.035, l, 0.1), MOSS.lerp(MOSS_DARK, 0.3 * (j % 3)), JapanKit.hanging_weight(q.y, l), Vector3(0, j * 40.0, 0))
				if j == 0:
					b.ball(q - Vector3(0, l + h * 0.012, 0), Vector3.ONE * h * 0.034, Color(JAR, 0.5), true)
			else:
				b.shape("crystal", q - Vector3(0, l * 0.45, 0), Vector3(h * 0.05, l * 1.2, h * 0.025), MOSS_DARK.lightened(0.1), Vector3(180, j * 60.0, 0))
	b.rock(Vector3(0, h * 0.88, 0), Vector3(h * 0.5, h * 0.24, h * 0.48), MOSS_DARK.lightened(0.06), Vector3(0, 20, 0))
	b.rock(Vector3(0, h * 0.95, 0), Vector3(h * 0.36, h * 0.15, h * 0.34), MOSS, Vector3(0, 70, 0))
	if grand:
		for i in 3:
			var a := PI * 0.5 + (i - 1) * 0.75
			_shroom(b, Vector3(cos(a) * h * 0.095, h * (0.36 + 0.09 * i), sin(a) * h * 0.095), 2.0, 4.2, VENOM, TOXIC)
		_slab(b, Vector3(0, 0.1, h * 0.12), h * 0.33, h * 0.2, 0.05, Color("93d432", 0.8), 0.3, true, 0, 15)
		b.pool(Vector3(0, 0.4, h * 0.12), h * 0.45, TOXIC, 0.35)
		b.shaft(Vector3(0, 0.3, h * 0.08), h * 0.12, h * 0.05, h * 0.3, TOXIC, 0.3)


static func _root_gate(b: DecorKit.Brush) -> void:
	for s in [-1.0, 1.0]:
		b.limb([Vector3(0.5, -0.2, 5.6 * s), Vector3(0.2, 2.6, 5.0 * s), Vector3(-0.1, 5.2, 3.0 * s), Vector3(0, 6.3, 0)], 0.75, 0.4, BARK, false, 7, SurfaceKit.KIND_WOOD)
		b.limb([Vector3(-0.8, -0.2, 4.9 * s), Vector3(-0.5, 2.8, 4.6 * s), Vector3(0.3, 5.6, 2.2 * s), Vector3(0.2, 6.6, -1.0 * s)], 0.4, 0.2, BARK_DARK, false, 6, SurfaceKit.KIND_WOOD)
		b.limb([Vector3(1.8, -0.1, 4.8 * s), Vector3(1.0, 0.9, 5.2 * s), Vector3(0.3, 2.2, 5.0 * s)], 0.22, 0.3, BARK, false, 5, SurfaceKit.KIND_WOOD)
		b.rock(Vector3(0, 0.1, 5.2 * s), Vector3(2.8, 0.8, 2.0), MOSS_DARK)
		_shroom(b, Vector3(-0.9, 0, 5.6 * s), 0.9, 0.55, VENOM, TOXIC)
		b.rock(Vector3(0, 5.4, 2.6 * s), Vector3(1.7, 0.8, 2.2), MOSS, Vector3(24 * s, 0, 0))
	b.rock(Vector3(0, 6.6, 0), Vector3(1.6, 0.8, 2.6), MOSS)
	for i in 7:
		var z := (i - 3) * 1.1
		var y := 6.1 - 0.13 * z * z
		var l := 0.8 + 0.4 * (i % 3)
		b.cloth(Vector3(0.1, y - l * 0.5, z), Vector3(0.06, l, 0.3), MOSS.darkened(0.12 * (i % 2)), JapanKit.hanging_weight(y, l))
	for z in [-1.7, 1.7]:
		b.box(Vector3(0, 5.2, z), Vector3(0.03, 0.9, 0.03), REED)
		b.ball(Vector3(0, 4.6, z), Vector3(0.5, 0.6, 0.5), Color(JAR, 0.4), true)
		b.cyl(Vector3(0, 4.93, z), 0.16, 0.1, BARK_DARK, Vector3.ZERO, 8)


static func _stilt_hut(b: DecorKit.Brush) -> void:
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			b.limb([Vector3(1.7 * x, -0.2, 1.4 * z), Vector3(1.5 * x, 1.7, 1.2 * z)], 0.14, 0.12, BARK_DARK, false, 5, SurfaceKit.KIND_WOOD)
	for i in 7:
		b.box(Vector3((i - 3) * 0.62, 1.75, 0.35), Vector3(0.56, 0.14, 4.0), BARK.lightened(0.07 * (i % 3)))
	b.box(Vector3(0, 2.8, -0.3), Vector3(3.2, 2.0, 2.4), REED.darkened(0.2))
	for x in [-1.6, -0.55, 0.55, 1.6]:
		b.box(Vector3(x, 2.8, 0.93), Vector3(0.14, 2.0, 0.1), BARK_DARK)
	b.box(Vector3(0, 2.6, 0.92), Vector3(0.85, 1.6, 0.06), Color("15100c"))
	for x in [-1.08, 1.08]:
		b.box(Vector3(x, 3.0, 0.92), Vector3(0.6, 0.55, 0.06), Color(JAR, 0.8), Vector3.ZERO, true)
	b.roof(Vector3(0, 4.6, -0.1), 4.6, 4.0, 1.9, Color("6f6a34"), 0.4)
	b.roof(Vector3(0, 5.2, -0.1), 3.0, 2.6, 1.2, MOSS, 0.4)
	for i in 4:
		b.box(Vector3(0, 0.35 + i * 0.42, 2.75 - i * 0.12), Vector3(0.8, 0.07, 0.1), BARK)
	for x in [-0.42, 0.42]:
		b.limb([Vector3(x, 0, 2.9), Vector3(x, 2.0, 2.35)], 0.05, 0.05, BARK, false, 4)
	b.ball(Vector3(1.9, 3.3, 1.9), Vector3(0.36, 0.42, 0.36), Color(JAR, 0.4), true)
	b.limb([Vector3(1.9, 1.8, 2.1), Vector3(1.9, 3.7, 2.1), Vector3(1.9, 3.75, 1.9)], 0.05, 0.04, BARK_DARK, false, 4)


## A mossy stone toad on its plinth, 5.5 tall, with eyes that glow.
static func _frog_idol(b: DecorKit.Brush) -> void:
	var stone := Color("7d8a72")
	b.box(Vector3(0, 0.3, 0), Vector3(4.6, 0.6, 3.8), stone.darkened(0.35))
	b.box(Vector3(0, 0.75, 0), Vector3(3.9, 0.35, 3.1), stone.darkened(0.15))
	b.ball(Vector3(0, 2.3, -0.2), Vector3(3.4, 3.2, 2.8), stone.darkened(0.08))
	b.ball(Vector3(0, 2.05, 0.35), Vector3(2.5, 2.4, 2.1), stone.lightened(0.18))
	b.ball(Vector3(0, 3.85, 0.25), Vector3(3.0, 1.75, 2.3), stone)
	b.box(Vector3(0, 3.55, 1.32), Vector3(1.9, 0.09, 0.2), Color("20281c"))
	for s in [-1.0, 1.0]:
		b.ball(Vector3(0.95 * s, 4.75, 0.45), Vector3(1.05, 1.05, 1.0), stone.lightened(0.05))
		b.ball(Vector3(0.98 * s, 4.8, 0.82), Vector3(0.62, 0.66, 0.4), Color(TOXIC, 0.6), true)
		b.box(Vector3(0.98 * s, 4.8, 1.03), Vector3(0.12, 0.5, 0.06), Color("14200e"))
		b.rock(Vector3(1.55 * s, 1.5, 0.5), Vector3(1.5, 1.3, 2.0), stone.darkened(0.05))
		b.limb([Vector3(1.3 * s, 2.9, 0.6), Vector3(1.7 * s, 1.9, 1.3), Vector3(1.0 * s, 1.1, 1.6)], 0.38, 0.3, stone, false, 6)
	b.rock(Vector3(-0.3, 4.55, -0.35), Vector3(1.7, 0.55, 1.5), MOSS, Vector3(0, 30, 6))
	b.rock(Vector3(1.2, 3.4, -0.5), Vector3(1.3, 0.8, 1.3), MOSS_DARK, Vector3(0, 0, -30))
	b.cyl(Vector3(0, 3.12, 0.15), 1.4, 0.2, Color("b08a3c"), Vector3(8, 0, 0), 12)
	b.ball(Vector3(0, 2.75, 1.45), Vector3.ONE * 0.5, Color(TOXIC, 0.5), true)


## A small one of them, for the king's court: the same toad in few faces.
static func _frog_guard(b: DecorKit.Brush) -> void:
	var stone := Color("7d8a72")
	b.box(Vector3(0, 0.3, 0), Vector3(4.6, 0.6, 3.8), stone.darkened(0.35))
	b.box(Vector3(0, 0.75, 0), Vector3(3.9, 0.35, 3.1), stone.darkened(0.15))
	_lathe(b, Vector3(0, 0, -0.1), [Vector2(1.5, 0.9), Vector2(1.85, 1.6), Vector2(1.6, 2.6), Vector2(1.1, 3.2)], stone.darkened(0.08), 9)
	_lathe(b, Vector3(0, 0, 0.25), [Vector2(1.1, 3.0), Vector2(1.6, 3.6), Vector2(1.45, 4.1), Vector2(0.8, 4.6), Vector2(0.0, 4.65)], stone, 9)
	b.box(Vector3(0, 3.5, 1.72), Vector3(1.9, 0.1, 0.2), Color("20281c"))
	for s in [-1.0, 1.0]:
		b.rock(Vector3(0.95 * s, 4.75, 0.45), Vector3(1.15, 1.15, 1.0), stone.lightened(0.05))
		b.shape("crystal", Vector3(0.98 * s, 4.8, 0.95), Vector3(0.7, 0.75, 0.4), Color(TOXIC, 0.6), Vector3.ZERO, true)
		b.rock(Vector3(1.6 * s, 1.45, 0.6), Vector3(1.4, 1.2, 1.9), stone.darkened(0.05))
		b.limb([Vector3(1.3 * s, 2.9, 0.6), Vector3(1.7 * s, 1.9, 1.3), Vector3(1.0 * s, 1.1, 1.6)], 0.38, 0.3, stone, false, 5)
	b.rock(Vector3(-0.3, 4.55, -0.35), Vector3(1.7, 0.55, 1.5), MOSS, Vector3(0, 30, 6))
	b.shape("crystal", Vector3(0, 2.5, 1.65), Vector3.ONE * 0.6, Color(TOXIC, 0.5), Vector3.ZERO, true)


static func _swamp_camps(k: DecorKit, legs: Array) -> void:
	var reeds := func(b: DecorKit.Brush, j: int):
		b.rock(Vector3(0, 0.1, 0), Vector3(1.8, 0.6, 1.3), MOSS_DARK, Vector3(0, j * 44.0, 0))
		for i in 6:
			var h := 1.3 + 0.3 * ((i + j) % 3)
			b.limb([Vector3((i - 2.5) * 0.2, 0.1, 0.15 * (i % 3)), Vector3((i - 2.5) * 0.3, h, 0.1)], 0.045, 0.02, MOSS, false, 4)
			if i % 2 == 0:
				b.cyl(Vector3((i - 2.5) * 0.3, h, 0.1), 0.09, 0.44, Color("6a4228"), Vector3.ZERO, 6)
		if j % 2 == 0:
			_lotus(b, Vector3(0.9, 0.12, 0.6), 0.8)
	# The toxic frogs' pond.
	_camp(k, legs, 0, func(b: DecorKit.Brush):
		_slab(b, Vector3(0, 0.05, 0.6), 5.0, 3.0, 0.02, Color("5f9c26"), 0.2, true)
		_slab(b, Vector3(0.2, 0.08, 0.7), 3.8, 2.1, 0.02, Color("93d432", 0.8), 0.5, true)
		_at(b, Vector3(0, 0, -2.0), 0.0, 0.95, _frog_idol)
		for p in [[-3.0, 1.2, 1.2], [2.9, 1.7, 1.0], [0.4, 2.4, 0.9]]:
			_pad(b, Vector3(p[0], 0.13, p[1]), p[2], p[0])
			_lotus(b, Vector3(p[0], 0.2, p[1]), float(p[2]) * 1.2), reeds, 10)
	# The plague bugs' nest: cocoons hung in a web between two dead trees.
	var cocoon := func(b: DecorKit.Brush, at: Vector3, s: float):
		b.box(at + Vector3(0, 0.8 * s, 0), Vector3(0.04, 0.7 * s, 0.04), REED)
		_lathe(b, at, [Vector2(0.0, -0.75) * s, Vector2(0.3, -0.55) * s, Vector2(0.27, -0.42) * s, Vector2(0.46, -0.22) * s, Vector2(0.4, -0.08) * s], Color("a08a58"), 8, 0.0, 0)
		_lathe(b, at, [Vector2(0.4, -0.08) * s, Vector2(0.5, 0.14) * s, Vector2(0.4, 0.3) * s, Vector2(0.36, 0.42) * s, Vector2(0.0, 0.62) * s], Color("d0ba82"), 8, 0.0, 0)
		b.shape("crystal", at + Vector3(0, -0.02 * s, 0.44 * s), Vector3(0.36, 0.44, 0.16) * s, Color(TOXIC, 0.4), Vector3.ZERO, true)
	_camp(k, legs, 1, func(b: DecorKit.Brush):
		for s in [-1.0, 1.0]:
			b.limb([Vector3(2.6 * s, 0, 0), Vector3(3.2 * s, 2.6, 0), Vector3(2.2 * s, 4.8, 0), Vector3(0.0, 5.6, 0)], 0.42, 0.12, BARK_DARK, false, 6, SurfaceKit.KIND_WOOD)
		cocoon.call(b, Vector3(0, 3.6, 0), 1.7)
		cocoon.call(b, Vector3(-1.7, 3.3, 0.2), 1.1)
		cocoon.call(b, Vector3(1.6, 3.0, 0.1), 1.25)
		for i in 6:
			b.limb([Vector3(-2.8, 1.0 + i * 0.6, 0), Vector3(0, 0.6 + i * 0.75, 0.1), Vector3(2.8, 1.2 + i * 0.55, 0)], 0.025, 0.025, Color("d8dcc8"), false, 3), func(b: DecorKit.Brush, j: int):
		b.limb([Vector3.ZERO, Vector3(0.1, 1.5, 0), Vector3(0.5, 2.3, 0)], 0.13, 0.05, BARK_DARK, false, 5)
		cocoon.call(b, Vector3(0.5, 1.45, 0), 0.62 + 0.12 * (j % 2))
		b.rock(Vector3(0, 0.1, 0), Vector3(1.3, 0.5, 1.0), MOSS_DARK), 9)
	var shroom_ring := func(b: DecorKit.Brush, j: int):
		_shroom(b, Vector3.ZERO, 1.2 + 0.35 * (j % 3), 0.75, [VENOM, Color("b8569c"), Color("4f7a8c")][j % 3], [TOXIC, JAR, TOXIC][j % 3])
		_shroom(b, Vector3(0.7, 0, 0.3), 0.7, 0.42, [VENOM, Color("b8569c"), Color("4f7a8c")][j % 3].lightened(0.12), TOXIC)
	# The venom mushroom wood.
	_camp(k, legs, 2, func(b: DecorKit.Brush):
		_shroom(b, Vector3(-1.2, 0, -1.2), 5.2, 3.0, VENOM, TOXIC)
		_shroom(b, Vector3(2.4, 0, -0.4), 3.6, 2.0, Color("b8569c"), JAR)
		_shroom(b, Vector3(-3.6, 0, 0.8), 2.5, 1.4, Color("4f7a8c"), TOXIC)
		_shroom(b, Vector3(0.8, 0, 1.5), 1.5, 0.9, VENOM.lightened(0.15), TOXIC)
		b.rock(Vector3(0, 0, 0), Vector3(8.5, 0.9, 5.0), MOSS_DARK), shroom_ring, 11)
	# The horror's bog: a rib cage sinking, feelers rising round it.
	_camp(k, legs, 3, func(b: DecorKit.Brush):
		_slab(b, Vector3(0, 0.04, 0), 4.6, 2.8, 0.03, Color("241a12"), 0.4)
		for i in 5:
			for s in [-1.0, 1.0]:
				_rib(b, Vector3(-2.2 + i * 1.1, 0, 1.1 * s), Vector3(0, 0, -1.0 * s), 2.5 - 0.3 * absf(i - 2.0), 0.17, Color("d8ceac"))
		b.limb([Vector3(-2.8, 2.2, 0), Vector3(0, 2.6, 0), Vector3(2.8, 2.1, 0)], 0.2, 0.16, Color("d8ceac"), false, 6)
		_at(b, Vector3(3.6, 0.0, 0.5), 0.5, 1.2, func(c): _skull(c, Color("d8ceac"), TOXIC, true))
		_feeler(b, Vector3(-3.7, 0, 0.8), 3.4)
		_feeler(b, Vector3(1.6, 0, -2.4), 4.2), func(b: DecorKit.Brush, j: int):
		if j % 2 == 0:
			_feeler(b, Vector3.ZERO, 1.7)
		else:
			_at(b, Vector3.ZERO, 0.0, 0.8, _pitcher), 10)
	# The mud fishers' lake: a stilt hut, a jetty, a drying rack.
	_camp(k, legs, 4, func(b: DecorKit.Brush):
		_slab(b, Vector3(0, 0.04, 0.8), 5.4, 3.4, 0.02, Color("2c2a1c"), 0.1)
		_slab(b, Vector3(0.3, 0.07, 1.0), 4.4, 2.5, 0.02, Color("4a5a38"), 0.5)
		_at(b, Vector3(-1.4, 0, -1.6), 0.15, 1.0, _stilt_hut)
		_at(b, Vector3(3.0, 0, 0.6), -0.7, 1.0, func(c):
			c.limb([Vector3(-1.7, 0.45, 0), Vector3(-0.9, 0.12, 0), Vector3(0.9, 0.12, 0), Vector3(1.7, 0.45, 0)], 0.3, 0.3, BARK, false, 6, SurfaceKit.KIND_WOOD)
			c.box(Vector3(0, 0.36, 0), Vector3(2.3, 0.1, 0.6), BARK_DARK)
			c.limb([Vector3(-0.8, 0.4, 0.1), Vector3(0.7, 1.0, 1.0)], 0.05, 0.05, REED, false, 4))
		for x in [2.4, 4.6]:
			b.cyl(Vector3(x, 1.2, -1.6), 0.08, 2.4, BARK_DARK, Vector3.ZERO, 5)
		b.box(Vector3(3.5, 2.3, -1.6), Vector3(2.7, 0.08, 0.08), BARK)
		for i in 5:
			b.shape("crystal", Vector3(2.6 + i * 0.45, 1.85, -1.6), Vector3(0.26, 0.8, 0.12), Color("a8b0a0"), Vector3(180, 0, 0))
		_lotus(b, Vector3(0.6, 0.12, 2.2), 1.2), reeds, 11)
	_camp(k, legs, 5, func(b: DecorKit.Brush):
		_at(b, Vector3(-1.8, 0, -0.6), 0.2, 2.1, _pitcher)
		_at(b, Vector3(2.2, 0, -0.2), -0.4, 1.6, _pitcher)
		_slab(b, Vector3(0.2, 0.05, 1.8), 2.6, 1.3, 0.02, Color("93d432", 0.8), 0.5, true)
		_lotus(b, Vector3(0.4, 0.1, 1.9), 1.3), reeds, 10)
	# The nest under the root.
	_camp(k, legs, 6, func(b: DecorKit.Brush):
		_at(b, Vector3(0, 0, -1.0), 0.0, 1.0, func(c): _mangrove(c, 9.0, 7, false))
		for i in 6:
			var a := float(i) * 1.1
			_lathe(b, Vector3(cos(a) * 1.5, 0, sin(a) * 0.9 - 0.4), [Vector2(0.24, 0), Vector2(0.4, 0.35), Vector2(0.28, 0.8), Vector2(0.0, 0.98)], Color("d6e0a0").darkened(0.1 * (i % 2)), 8, 0.0, 0)
			b.shape("crystal", Vector3(cos(a) * 1.5, 0.45, sin(a) * 0.9 - 0.02), Vector3(0.34, 0.5, 0.16), Color(TOXIC, 0.4), Vector3.ZERO, true), shroom_ring, 8)
	# The marsh of the giant mushroom.
	_camp(k, legs, 7, func(b: DecorKit.Brush):
		_shroom(b, Vector3(0, 0, -1.0), 7.0, 4.4, Color("b8569c"), JAR)
		_shroom(b, Vector3(-3.6, 0, 1.0), 2.6, 1.5, VENOM, TOXIC)
		_shroom(b, Vector3(3.4, 0, 1.2), 2.0, 1.2, VENOM.lightened(0.12), TOXIC)
		b.rock(Vector3(0, 0, -0.6), Vector3(7.5, 1.0, 5.0), MOSS_DARK), shroom_ring, 10)
	# The deep mud: a stone toad half swallowed.
	_camp(k, legs, 8, func(b: DecorKit.Brush):
		_slab(b, Vector3(0, 0.04, 0), 5.2, 3.8, 0.03, Color("241a12"), 0.4)
		var keep := b.xform
		b.xform = keep * Transform3D(Basis(Vector3.BACK, 0.26) * Basis(Vector3.RIGHT, 0.18), Vector3(0, -1.7, -0.4))
		_at(b, Vector3.ZERO, 0.0, 1.45, _frog_idol)
		b.xform = keep
		_feeler(b, Vector3(-3.8, 0, 1.4), 2.4)
		_feeler(b, Vector3(3.8, 0, 0.6), 3.0), reeds, 10)


## A feeler of the bog, curling at its tip, pale suckers up its inside.
static func _feeler(b: DecorKit.Brush, at: Vector3, h: float) -> void:
	var pts := [at, at + Vector3(0.1, 0.4, 0) * h, at + Vector3(-0.12, 0.75, 0.05) * h, at + Vector3(0.08, 1.0, 0.1) * h, at + Vector3(0.28, 0.92, 0.12) * h, at + Vector3(0.24, 0.78, 0.12) * h]
	b.limb(pts, 0.13 * h, 0.03 * h, Color("6a3a70"), false, 7)
	for i in 4:
		b.rock((pts[i] as Vector3).lerp(pts[i + 1], 0.6) + Vector3(0.02, 0, 0.085 - 0.014 * i) * h, Vector3.ONE * (0.09 - 0.012 * i) * h, Color("e0b0c8"))


# ---------------------------------------------------------------- the thunder peaks

const SLATE := Color("2d3646")
const SLATE_MID := Color("56637a")
const SLATE_PALE := Color("b3bfce")
const COPPER := Color("b8763c")
const VOLT := Color("ffe14a")
const ARC := Color("8fe2ff")
const INDIGO := Color("2f3790")
const LACQUER := Color("a83a2c")


static func _storm(k: DecorKit) -> void:
	var legs := _legs(k)
	_claim_scenes(k)
	var rng := k.rng
	var tone := Tone.new()
	_wash(k, tone, Color("0c1220"), 0.72, Color("a4b2c4"), 0.4)
	tone.blot(BOSS.x, BOSS.z, 13, 13, Color("080c18"), 0.88, rng, 0.75)
	_shade_scenes(k, tone, Color("060a14"))
	# Where lightning struck: scorched stars with a live crack in them.
	var strikes := k.spots(k.n(9, 4), 2.6, 12.0)
	for p in strikes:
		tone.blot(p.x, p.z, 4.4, 3.8, Color("060812"), 0.85, rng)
	_lay(k, tone)
	await k.pace()
	var rods := _along_trail(k, legs, 16.0, 4.2, true)
	k.site("StormGround", Vector3.ZERO, 0.0, func(b: DecorKit.Brush):
		for p in strikes:
			var turn := rng.randf() * TAU
			for i in 5:
				var a := turn + TAU * float(i) / 5.0
				var from := Vector2(p.x, p.z)
				_strip(b, _jag(rng, from, from + Vector2(cos(a), sin(a)) * rng.randf_range(1.8, 3.4), 4, 0.4), 0.24, Color(VOLT, 0.3))
			b.pool(p + Vector3(0, 0.1, 0), 3.6, VOLT, 0.22)
		for t in rods:
			b.pool(t.origin + Vector3(0, 0.1, 0), 2.8, ARC, 0.26)
		# Sparks leap over the trail between every second pair of rods.
		for i in range(0, rods.size() - 1, 4):
			if absf(rods[i].origin.x - rods[i + 1].origin.x) < 0.5:
				_bolt(b, rng, rods[i].origin + Vector3(0, 4.85, 0), rods[i + 1].origin + Vector3(0, 4.85, 0), 9, 0.07, 0.5, Color(ARC, 0.1))
		b.pool(BOSS + Vector3(0, 0.1, 0), 11.0, Color("5a8aff"), 0.26, 24), 0.0)
	_many(k, "LightningRods", func(b: DecorKit.Brush):
		_lathe(b, Vector3.ZERO, [Vector2(0.75, 0), Vector2(0.62, 0.35), Vector2(0.5, 0.4), Vector2(0.34, 1.3), Vector2(0.44, 1.42), Vector2(0.4, 1.6), Vector2(0.1, 1.65)], SLATE_MID, 4)
		b.cyl(Vector3(0, 2.9, 0), 0.08, 2.9, COPPER, Vector3.ZERO, 6)
		for i in 3:
			b.cyl(Vector3(0, 2.4 + i * 0.62, 0), 0.42 - i * 0.07, 0.09, COPPER.lightened(0.15), Vector3.ZERO, 8)
			b.cyl(Vector3(0, 2.5 + i * 0.62, 0), 0.26 - i * 0.05, 0.12, SLATE_PALE, Vector3.ZERO, 8)
			b.shape("crystal", Vector3(0, 2.72 + i * 0.62, 0), Vector3(0.4, 0.2, 0.4) * (1.0 - 0.15 * i), Color(VOLT, 0.3), Vector3.ZERO, true)
		_gem(b, Vector3(0, 4.3, 0), 0.19, 1.0, Color(VOLT, 0.2))
		for s in [-1.0, 1.0]:
			b.limb([Vector3(0, 4.1, 0), Vector3(0.34 * s, 4.2, 0), Vector3(0.38 * s, 4.7, 0)], 0.05, 0.03, COPPER, false, 4), rods)
	await k.pace()
	# Slate slabs, wind banners and thunder drums between the camps.
	var slabs: Array[Transform3D] = []
	for p in k.spots(k.n(13, 5), 2.2, 12.0):
		slabs.append(k.put(p, rng.randf_range(0.8, 1.2)))
	_many(k, "SlateFins", func(b: DecorKit.Brush):
		for s in [[0.0, 0.0, 2.3, 10, 0], [0.8, 0.3, 1.6, 16, 24], [-0.75, 0.35, 1.3, 20, -20], [0.2, 1.0, 0.7, 26, 10], [-0.3, -0.8, 1.5, 14, 40]]:
			b.shape("taper", Vector3(s[0], float(s[2]) * 0.45, s[1]), Vector3(1.25, s[2], 0.5), SLATE.lightened(0.05 * (int(s[3]) % 3)), Vector3(s[3], s[4], 8))
			b.shape("taper", Vector3(float(s[0]) + 0.05, float(s[2]) * 0.47, float(s[1]) + 0.1), Vector3(0.8, float(s[2]) * 0.92, 0.42), SLATE_PALE, Vector3(s[3], s[4], 8)), slabs)
	var flags: Array[Transform3D] = []
	for p in k.spots(k.n(8, 3), 1.8, 16.0):
		flags.append(k.put(p, rng.randf_range(0.9, 1.15), rng.randf_range(-0.5, 0.5)))
	_many(k, "WindBanners", func(b: DecorKit.Brush):
		_at(b, Vector3(-0.9, 0, 0), 0.15, 1.0, func(c): _banner(c, 4.6, INDIGO, VOLT, COPPER))
		_at(b, Vector3(0.8, 0, 0.3), -0.2, 1.0, func(c): _banner(c, 3.7, LACQUER, VOLT, COPPER))
		b.rock(Vector3(0, 0.15, 0.1), Vector3(2.6, 0.8, 1.4), SLATE_MID), flags)
	await k.pace()
	_storm_camps(k, legs)
	await k.pace()
	# The storm dragon's court: standing conductors charged round a great seal.
	k.site("BossCourt", BOSS, 0.0, func(b: DecorKit.Brush):
		# The skin of the greatest drum: three drops chasing each other, bolts round them.
		_flag(b, Vector3(0, TONE_Y + 0.004, 0), 0.0, 9.0, 0.0, TAU, Color("1c2350"))
		_kerb(b, 9.6, 1.0, 24, [SLATE_PALE.darkened(0.2), SLATE_MID.darkened(0.2), SLATE_MID.darkened(0.2)])
		_flag(b, Vector3(0, FLAT_Y, 0), 8.3, 8.75, 0.0, TAU, COPPER)
		_flag(b, Vector3(0, FLAT_Y, 0), 5.3, 5.5, 0.0, TAU, COPPER)
		for i in 3:
			var a := TAU * float(i) / 3.0
			var c := Vector3(cos(a), 0, sin(a)) * 2.5
			_flag(b, c + Vector3(0, FLAT_Y, 0), 0.0, 1.5, 0.0, TAU, Color(VOLT, 0.7), true)
			var tris := []
			for j in 14:
				var ends := []
				for t in [float(j) / 14.0, float(j + 1) / 14.0]:
					var turn := a + 0.1 + float(t) * 1.75
					var mid := lerpf(2.75, 4.35, sqrt(t))
					var half := 1.25 * pow(1.0 - float(t), 0.8)
					for side in [-0.75, 1.0]:
						ends.append(Vector3(cos(turn), 0, sin(turn)) * minf(mid + half * float(side), 4.6) + Vector3(0, FLAT_Y, 0))
				tris.append([ends[0], ends[1], ends[2], Vector3.UP])
				tris.append([ends[1], ends[3], ends[2], Vector3.UP])
			_facets(b, tris, Color(VOLT, 0.7), true, SurfaceKit.KIND_NONE)
		for i in 12:
			var a := TAU * float(i) / 12.0
			var o := Vector2(cos(a), sin(a))
			var n := o.orthogonal() * 0.35
			_strip(b, [o * 5.8, o * 6.7 + n, o * 6.6 - n, o * 8.1], 0.3, Color(VOLT, 0.4))
		for i in 8:
			var a := TAU * (float(i) + 0.5) / 8.0
			var o := Vector3(cos(a), 0, sin(a)) * 11.6
			var tall := 5.0 if sin(a) < 0.2 else 2.0
			_lathe(b, o, [Vector2(0.95, 0), Vector2(0.75, 0.5), Vector2(0.5, 0.55), Vector2(0.3, tall)], SLATE.lightened(0.1), 4)
			b.ring(o + Vector3(0, tall * 0.62, 0), 0.62, 0.12, COPPER)
			b.ring(o + Vector3(0, tall * 0.8, 0), 0.5, 0.1, COPPER.lightened(0.15))
			b.ball(o + Vector3(0, tall + 0.3, 0), Vector3.ONE * 0.75, Color(VOLT, 0.3), true)
			if k.q > 0 and sin(a) < 0.2:
				var c := a + TAU / 8.0
				if sin(c) < 0.2:
					_bolt(b, rng, o + Vector3(0, tall + 0.3, 0), Vector3(cos(c) * 11.6, 5.3, sin(c) * 11.6), 8, 0.08, 0.6, Color(ARC, 0.1)), 70.0)
	_gates(k, _storm_gate)
	await k.pace()
	# Past the edge: crags, rocks that hang in the charged air, the split peak, the drummer.
	var crags := _rim(k, k.n(20, 10), 9.0, 0.4, 0.9, 1.6)
	_many(k, "Crags", func(b: DecorKit.Brush):
		for s in [[0.0, 0.0, 8.5, 2.6, 4, 0], [2.6, 0.6, 5.4, 2.0, -9, 30], [-2.4, 0.4, 6.2, 2.1, 10, -20], [0.8, 2.2, 3.2, 1.8, -5, 60]]:
			b.limb([Vector3(s[0], -0.5, s[1]), Vector3(float(s[0]) * 1.1, float(s[2]) * 0.55, s[1]), Vector3(float(s[0]) * 1.3 + float(s[4]) * 0.08, s[2], s[1])], s[3], 0.15, SLATE.lightened(0.05 * (int(s[5]) % 4)), false, 5, SurfaceKit.KIND_STONE)
			b.rock(Vector3(float(s[0]) * 1.1, float(s[2]) * 0.3, float(s[1]) + float(s[3]) * 0.5), Vector3(s[3], float(s[2]) * 0.45, s[3]), SLATE_MID, Vector3(0, s[5], 0)), crags, [], false, true)
	var isles: Array[Transform3D] = []
	for i in k.n(11, 5):
		var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / float(k.n(11, 5))
		isles.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.6)), Vector3(cos(a), 0, sin(a)) * (k.radius + rng.randf_range(12, 26)) + Vector3(0, rng.randf_range(11, 27), 0)))
	_many(k, "HangingRocks", func(b: DecorKit.Brush):
		b.rock(Vector3(0, 0.6, 0), Vector3(7.0, 2.0, 6.2), SLATE_PALE.darkened(0.1))
		b.shape("rock", Vector3(0, -2.2, 0), Vector3(5.8, 6.0, 5.2), SLATE_MID, Vector3(180, 30, 0), false, SurfaceKit.KIND_STONE)
		b.shape("rock", Vector3(0.6, -4.6, 0.3), Vector3(2.8, 5.0, 2.6), SLATE, Vector3(180, 80, 0), false, SurfaceKit.KIND_STONE)
		_gem(b, Vector3(1.0, 1.2, 0.4), 0.55, 2.8, Color(VOLT, 0.5), Vector3(12, 40, 0))
		b.crystal(Vector3(0.2, 1.2, -0.6), 0.36, 1.7, Color(VOLT, 0.5), Vector3(20, 200, 0), true), isles, [], false, true)
	_landmark(k, "SplitPeak", -0.45, 40.0, func(b: DecorKit.Brush): _split_peak(b, rng))
	await k.pace()
	_landmark(k, "ThunderDrummer", -2.0, 27.0, _drummer)


## A lightning bolt from `a` to `z0` as a thin glowing crooked line.
static func _bolt(b: DecorKit.Brush, rng: RandomNumberGenerator, a: Vector3, z0: Vector3, steps: int, r: float, swing: float, color: Color) -> void:
	var pts := []
	var along := (z0 - a).normalized()
	var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
	var up := side.cross(along)
	for i in steps + 1:
		var s := 0.0 if i == 0 or i == steps else swing
		pts.append(a.lerp(z0, float(i) / float(steps)) + side * rng.randf_range(-s, s) + up * rng.randf_range(-s, s))
	b.limb(pts, r, r, color, true, 4)


## A thunder drum on its trestle, its skin with three gold drops.
static func _drum(b: DecorKit.Brush, r: float) -> void:
	for s in [-1.0, 1.0]:
		for t in [-1.0, 1.0]:
			b.limb([Vector3(0.85 * s, 0, 0.55 * t) * r, Vector3(-0.35 * s, 0.75, 0.5 * t) * r], 0.1 * r, 0.09 * r, SLATE, false, 4)
	var c := Vector3(0, 1.35 * r, 0)
	b.cyl(c, 0.95 * r, 1.0 * r, LACQUER, Vector3(90, 0, 0), 14)
	b.cyl(c, 1.04 * r, 0.42 * r, LACQUER.darkened(0.15), Vector3(90, 0, 0), 14)
	b.cyl(c, 0.86 * r, 1.12 * r, Color("efe2c4"), Vector3(90, 0, 0), 14)
	for s in [-1.0, 1.0]:
		b.cyl(c + Vector3(0, 0, 0.5 * r * s), 1.0 * r, 0.07 * r, COPPER.lightened(0.15), Vector3(90, 0, 0), 14)
	for i in 3:
		var a := TAU * float(i) / 3.0 + 0.5
		b.shape("crystal", c + Vector3(cos(a) * 0.36, sin(a) * 0.36, 0.56) * r, Vector3(0.36, 0.05, 0.36) * r, VOLT, Vector3(90, 0, 0), true)


static func _storm_gate(b: DecorKit.Brush) -> void:
	for s in [-1.0, 1.0]:
		var z := 4.8 * float(s)
		_lathe(b, Vector3(0, 0, z), [Vector2(1.3, 0), Vector2(1.2, 0.6), Vector2(0.9, 0.65), Vector2(0.66, 4.6), Vector2(1.0, 4.8), Vector2(0.95, 5.3), Vector2(0.5, 5.4)], SLATE.lightened(0.08), 4)
		for y in [1.6, 3.4]:
			b.box(Vector3(0, y, z), Vector3(1.5 - y * 0.08, 0.24, 1.5 - y * 0.08), COPPER)
		b.box(Vector3(-0.72, 2.5, z), Vector3(0.06, 1.1, 0.3), Color(VOLT, 0.4), Vector3.ZERO, true)
		b.limb([Vector3(0, 5.2, z), Vector3(0, 6.6, z * 1.12), Vector3(0, 7.8, z * 0.8)], 0.42, 0.06, COPPER, false, 6)
		b.cloth(Vector3(-0.85, 3.2, z * 0.72), Vector3(0.04, 2.4, 0.7), INDIGO, JapanKit.hanging_weight(4.4, 2.4))
	b.limb([Vector3(0, 5.0, -4.8), Vector3(0, 6.0, -2.2), Vector3(0, 6.0, 2.2), Vector3(0, 5.0, 4.8)], 0.2, 0.2, COPPER.darkened(0.15), false, 5)
	b.ring(Vector3(0, 6.2, 0), 1.0, 0.16, COPPER, Vector3(0, 0, 90))
	b.crystal(Vector3(0, 5.5, 0), 0.32, 1.5, Color(VOLT, 0.3), Vector3.ZERO, true)


## A stone hand thrust out of the ground, fingers half closed, 5 tall.
static func _hand(b: DecorKit.Brush, stone: Color) -> void:
	b.limb([Vector3(0, -0.5, -0.3), Vector3(0, 1.4, 0)], 1.05, 0.95, stone.darkened(0.12), false, 7, SurfaceKit.KIND_STONE)
	b.ring(Vector3(0, 1.0, -0.05), 1.05, 0.26, COPPER)
	b.rock(Vector3(0, 2.4, 0), Vector3(3.0, 2.6, 1.7), stone, Vector3(-6, 10, 0))
	for i in 4:
		var x := (i - 1.5) * 0.72
		var h := 1.5 - 0.2 * absf(i - 1.4)
		b.box(Vector3(x, 3.4 + h * 0.4, 0.05), Vector3(0.6, h, 0.65), stone.lightened(0.06), Vector3(12, 0, -x * 6.0))
		b.box(Vector3(x * 1.1, 3.75 + h * 0.88, 0.62), Vector3(0.52, h * 0.75, 0.55), stone.lightened(0.14), Vector3(62, 0, -x * 6.0))
	b.box(Vector3(1.6, 2.5, 0.4), Vector3(0.65, 1.4, 0.65), stone.lightened(0.06), Vector3(20, 0, -48))
	b.box(Vector3(2.1, 3.3, 0.8), Vector3(0.55, 1.0, 0.55), stone.lightened(0.14), Vector3(38, 0, -8))
	b.box(Vector3(0, 2.4, 0.84), Vector3(0.9, 0.9, 0.12), Color(VOLT, 0.4), Vector3(-6, 0, 45), true)


static func _golem_head(b: DecorKit.Brush, stone: Color) -> void:
	b.box(Vector3(0, 1.1, 0), Vector3(2.6, 2.2, 2.2), stone, Vector3(-14, 0, 8))
	b.box(Vector3(0.05, 2.15, 0.15), Vector3(2.9, 0.6, 2.5), stone.lightened(0.12), Vector3(-14, 0, 8))
	b.box(Vector3(0, 0.5, 0.95), Vector3(1.9, 0.7, 0.8), stone.lightened(0.05), Vector3(-14, 0, 8))
	for s in [-1.0, 1.0]:
		b.box(Vector3(0.58 * s + 0.1, 1.45 + 0.08 * s, 1.2), Vector3(0.62, 0.3, 0.12), Color(VOLT, 0.3), Vector3(-14, 0, 8 - 14 * s), true)
		b.box(Vector3(1.5 * s, 1.2, 0), Vector3(0.5, 0.9, 0.9), COPPER, Vector3(-14, 0, 8))
	b.rock(Vector3(0, 0, 0), Vector3(4.2, 0.9, 3.4), SLATE)


static func _storm_camps(k: DecorKit, legs: Array) -> void:
	var rng := k.rng
	var stone := SLATE_MID.lightened(0.12)
	var fins := func(b: DecorKit.Brush, j: int):
		b.shape("taper", Vector3(0, 0.75, 0), Vector3(1.4, 1.7 + 0.4 * (j % 3), 0.6), SLATE.lightened(0.06), Vector3(10, 20 * (j % 3), 8))
		b.shape("taper", Vector3(0.08, 0.78, 0.12), Vector3(0.9, 1.55 + 0.4 * (j % 3), 0.5), SLATE_PALE, Vector3(10, 20 * (j % 3), 8))
		_gem(b, Vector3(0.75, 0, 0.35), 0.24, 1.25, Color(VOLT, 0.4), Vector3(10, j * 30.0, 0))
		b.crystal(Vector3(0.95, 0, 0.1), 0.12, 0.55, Color(VOLT, 0.4), Vector3(28, j * 30.0 + 80.0, 0), true)
	# The thunder monkeys' drum court.
	_camp(k, legs, 0, func(b: DecorKit.Brush):
		_slab(b, Vector3.ZERO, 5.0, 3.2, 0.3, SLATE_MID, 0.2)
		_at(b, Vector3(0, 0.3, -0.6), 0.0, 1.0, func(c): _drum(c, 2.0))
		_at(b, Vector3(-3.4, 0.2, 0.6), 0.35, 1.0, func(c): _drum(c, 1.1))
		_at(b, Vector3(3.4, 0.2, 0.6), -0.35, 1.0, func(c): _drum(c, 1.1))
		b.limb([Vector3(-3.4, 0, -1.8), Vector3(-2.6, 5.0, -1.8), Vector3(0, 6.6, -1.8), Vector3(2.6, 5.0, -1.8), Vector3(3.4, 0, -1.8)], 0.3, 0.3, COPPER, false, 6)
		for i in 5:
			var a := PI * (float(i) + 0.5) / 5.0
			b.ball(Vector3(cos(a) * 3.1, 1.2 + sin(a) * 5.0, -1.8), Vector3.ONE * 0.6, Color(VOLT, 0.3), true), func(b: DecorKit.Brush, j: int):
		if j % 3 == 0:
			_drum(b, 0.75)
		else:
			fins.call(b, j), 12)
	# The bird cliff: ledges with nests, perches with streamers.
	_camp(k, legs, 1, func(b: DecorKit.Brush):
		for s in [[-1.6, -0.8, 5.4, 1.7], [1.4, -0.4, 3.8, 1.5], [0.1, 1.3, 2.2, 1.2]]:
			b.limb([Vector3(s[0], -0.3, s[1]), Vector3(float(s[0]) + 0.2, float(s[2]) * 0.6, s[1]), Vector3(s[0], s[2], s[1])], s[3], float(s[3]) * 0.75, SLATE.lightened(0.07), false, 7, SurfaceKit.KIND_STONE)
			b.cyl(Vector3(s[0], float(s[2]) + 0.08, s[1]), float(s[3]) * 0.95, 0.2, SLATE_PALE, Vector3.ZERO, 7)
			_at(b, Vector3(s[0], float(s[2]) + 0.15, s[1]), 0.0, float(s[3]) * 0.55, _nest), fins, 9)
	# The storm ninjas' ravine: training posts, stars in the wood, banners.
	_camp(k, legs, 2, func(b: DecorKit.Brush):
		_at(b, Vector3(-3.2, 0, -0.6), 0.2, 1.0, func(c): _banner(c, 5.4, INDIGO, VOLT, COPPER))
		_at(b, Vector3(3.2, 0, -0.6), -0.2, 1.0, func(c): _banner(c, 5.4, INDIGO, VOLT, COPPER))
		b.box(Vector3(0, 1.9, -1.4), Vector3(4.2, 3.0, 0.3), Color("4a4038"))
		b.roof(Vector3(0, 3.9, -1.4), 5.2, 1.8, 1.0, SLATE, 0.6)
		for i in 5:
			b.cyl(Vector3((i - 2) * 0.75, 1.5 + 0.8 * (i % 2), -1.2), 0.3, 0.08, Color("cdd6e2"), Vector3(90, 0, 0), 4)
		b.cyl(Vector3(0, 2.0, -1.2), 1.1, 0.06, LACQUER, Vector3(90, 0, 0), 14)
		for x in [-1.5, 1.5]:
			b.cyl(Vector3(x, 1.0, 1.2), 0.22, 2.0, Color("7a5a40"), Vector3.ZERO, 7)
			b.box(Vector3(x, 1.5, 1.2), Vector3(1.4, 0.16, 0.16), Color("7a5a40"))
			b.cyl(Vector3(x, 1.55, 1.2), 0.27, 0.3, Color("d8c8a0"), Vector3.ZERO, 7), func(b: DecorKit.Brush, j: int):
		if j % 2 == 0:
			b.box(Vector3(0, 0.75, 0), Vector3(0.32, 1.5, 0.1), Color("cdd6e2"), Vector3(12, 0, 8))
			b.cyl(Vector3(-0.1, 1.7, -0.15), 0.08, 0.6, INDIGO, Vector3(12, 0, 8), 6)
			b.ring(Vector3(-0.15, 2.1, -0.22), 0.16, 0.06, COPPER, Vector3(90, 0, 0))
			b.rock(Vector3(0, 0.1, 0), Vector3(1.2, 0.5, 1.0), SLATE_MID)
		else:
			fins.call(b, j), 13)
	# The giants' graveyard: a hand, a head, a chest of stone.
	_camp(k, legs, 3, func(b: DecorKit.Brush):
		_at(b, Vector3(-1.9, 0, -0.6), 0.25, 1.05, func(c): _hand(c, stone))
		_at(b, Vector3(2.2, 0, 0.6), -0.4, 1.05, func(c): _golem_head(c, stone)), func(b: DecorKit.Brush, j: int):
		if j % 4 == 0:
			_at(b, Vector3.ZERO, 0.0, 0.48, func(c): _hand(c, stone))
		else:
			b.box(Vector3(0, 0.4, 0), Vector3(1.3, 0.9, 1.0), stone.darkened(0.06 * (j % 3)), Vector3(8, j * 40.0, 12))
			b.box(Vector3(0.8, 0.2, 0.4), Vector3(0.7, 0.5, 0.7), stone.lightened(0.1), Vector3(0, j * 60.0, 9))
			b.box(Vector3(0.05, 0.86, 0.1), Vector3(0.5, 0.05, 0.12), Color(VOLT, 0.3), Vector3(8, j * 40.0, 12), true), 11)
	# The storm mage's tower under turning rings.
	_camp(k, legs, 4, func(b: DecorKit.Brush):
		_tower(b, 2.4, 6.8, SLATE_MID, Color(VOLT, 0.7), false)
		b.cyl(Vector3(0, 6.6, 0), 0.12, 3.2, COPPER, Vector3.ZERO, 6)
		b.ball(Vector3(0, 8.8, 0), Vector3.ONE * 1.35, Color(ARC, 0.3), true)
		b.ring(Vector3(0, 8.8, 0), 1.5, 0.1, COPPER.lightened(0.2), Vector3(18, 0, 12))
		b.ring(Vector3(0, 8.8, 0), 2.0, 0.1, COPPER, Vector3(-32, 0, 24))
		b.ring(Vector3(0, 8.8, 0), 2.5, 0.09, COPPER.lightened(0.1), Vector3(64, 0, -10))
		for i in 3:
			_bolt(b, rng, Vector3(0, 8.8, 0), Vector3(cos(i * 2.1) * 2.6, 6.2, sin(i * 2.1) * 2.6), 5, 0.05, 0.3, Color(ARC, 0.1)), fins, 11)
	# The struck meadow: a tree split by lightning, still alight.
	_camp(k, legs, 5, func(b: DecorKit.Brush):
		_at(b, Vector3(-0.4, 0, 0), 0.0, 1.0, func(c): _bare_tree(c, rng, 6.6, Color("2b2a34"), 7))
		_bolt(b, rng, Vector3(0.3, 9.5, 0.4), Vector3(-0.2, 0.2, 0.7), 9, 0.12, 0.5, Color(VOLT, 0.1))
		for i in 5:
			var a := TAU * float(i) / 5.0
			_strip(b, _jag(rng, Vector2.ZERO, Vector2(cos(a), sin(a)) * 3.6, 5, 0.5), 0.26, Color(VOLT, 0.3))
		b.shaft(Vector3(-0.2, 0.1, 0.6), 1.6, 0.5, 8.0, VOLT, 0.25), fins, 10)
	# The storm birds' eyrie.
	_camp(k, legs, 6, func(b: DecorKit.Brush):
		_slab(b, Vector3.ZERO, 4.4, 3.4, 0.9, SLATE.lightened(0.07), 0.2, false, SurfaceKit.KIND_STONE)
		_slab(b, Vector3(0.2, 0.9, -0.2), 3.3, 2.6, 0.6, SLATE_MID, 0.8, false, SurfaceKit.KIND_STONE)
		_at(b, Vector3(0.2, 1.4, -0.2), 0.0, 1.75, _nest)
		for s in [-1.0, 1.0]:
			_at(b, Vector3(3.4 * s, 0, 0.9), -0.2 * s, 1.0, func(c): _banner(c, 5.0, LACQUER, VOLT, COPPER)), fins, 9)
	# The giants' mine: a timbered adit, rails and a cart of storm ore.
	_camp(k, legs, 7, func(b: DecorKit.Brush):
		_cave(b, 6.6, 4.0, SLATE_MID, Color(VOLT, 0.4))
		var beam := Color("6a4c38")
		for s in [-1.0, 1.0]:
			b.box(Vector3(2.1 * s, 1.7, 1.3), Vector3(0.42, 3.4, 0.42), beam)
			b.box(Vector3(0.45 * s, 0.14, 3.2), Vector3(0.12, 0.12, 4.4), COPPER)
		b.box(Vector3(0, 3.5, 1.3), Vector3(5.2, 0.45, 0.5), beam)
		for i in 5:
			b.box(Vector3(0, 0.07, 1.6 + i * 0.85), Vector3(1.5, 0.1, 0.26), beam.darkened(0.15))
		b.box(Vector3(0, 0.95, 3.6), Vector3(1.5, 0.9, 1.9), Color("4a5262"))
		b.box(Vector3(0, 1.4, 3.6), Vector3(1.65, 0.14, 2.05), COPPER)
		for i in 4:
			b.cyl(Vector3(0.62 if i % 2 == 0 else -0.62, 0.4, 3.0 if i < 2 else 4.2), 0.3, 0.14, SLATE, Vector3(0, 0, 90), 8)
			b.crystal(Vector3(0.35 * (i % 2) - 0.2, 1.3, 3.0 + i * 0.35), 0.28, 0.95, Color(VOLT, 0.4), Vector3(16 * (i % 3 - 1), i * 70.0, 14), true), func(b: DecorKit.Brush, j: int):
		b.rock(Vector3(0, 0.4, 0), Vector3(1.8, 1.4, 1.5), SLATE_MID.darkened(0.08 * (j % 2)), Vector3(0, j * 50.0, 4))
		_gem(b, Vector3(0.5, 0.2, 0.5), 0.27, 1.3, Color(VOLT, 0.4), Vector3(14, j * 25.0, 0))
		b.crystal(Vector3(-0.4, 0.4, 0.3), 0.17, 0.8, Color(ARC, 0.4), Vector3(22, j * 25.0 + 90.0, 0), true), 11)
	# The altar of lightning.
	_camp(k, legs, 8, func(b: DecorKit.Brush):
		for i in 4:
			b.box(Vector3(0, 0.25 + i * 0.5, -0.2), Vector3(7.0 - i * 1.5, 0.5, 5.2 - i * 1.1), [SLATE_MID, SLATE_PALE.darkened(0.15)][i % 2])
		for x in [-1.0, 1.0]:
			_lathe(b, Vector3(2.7 * x, 0.4, -1.6), [Vector2(0.55, 0), Vector2(0.35, 4.6), Vector2(0.0, 5.4)], SLATE, 4)
			b.ring(Vector3(2.7 * x, 3.6, -1.6), 0.6, 0.12, COPPER)
			_bolt(b, rng, Vector3(2.7 * x, 5.6, -1.6), Vector3(0, 4.2, -0.2), 6, 0.06, 0.4, Color(ARC, 0.1))
		_gem(b, Vector3(0, 2.7, -0.2), 0.62, 2.8, Color(VOLT, 0.3))
		b.ring(Vector3(0, 4.0, -0.2), 1.3, 0.11, COPPER.lightened(0.15), Vector3(14, 0, 10))
		b.shaft(Vector3(0, 2.2, -0.2), 1.0, 2.0, 9.0, VOLT, 0.28), fins, 11)


static func _nest(b: DecorKit.Brush) -> void:
	for i in 12:
		var a := TAU * float(i) / 12.0
		b.limb([Vector3(cos(a) * 1.25, 0.1 + 0.12 * (i % 3), sin(a) * 1.25), Vector3(cos(a + 0.5) * 1.4, 0.45, sin(a + 0.5) * 1.4), Vector3(cos(a + 1.0) * 1.2, 0.5 + 0.14 * (i % 2), sin(a + 1.0) * 1.2)], 0.13, 0.05, Color("8a6c4a").darkened(0.13 * (i % 3)), false, 4)
	for i in 3:
		var a := TAU * float(i) / 3.0
		b.ball(Vector3(cos(a) * 0.48, 0.5, sin(a) * 0.48), Vector3(0.62, 0.85, 0.62), [Color("f0e6c8"), Color("9fc4dc"), Color("f0e6c8")][i])
	b.leaf(Vector3(1.0, 0.55, 0.6), 0.3, 1.0, INDIGO.lightened(0.3), Vector3(-30, 60, 0))


## The peak a thunderbolt split in two: the bolt still stands in the cleft.
static func _split_peak(b: DecorKit.Brush, rng: RandomNumberGenerator) -> void:
	for s in [-1.0, 1.0]:
		var tall := 62.0 if s > 0.0 else 50.0
		for i in 3:
			var x := (11.0 + i * 10.0) * float(s)
			var h: float = tall * [1.0, 0.72, 0.4][i]
			var w: float = [11.0, 10.0, 9.0][i]
			b.limb([Vector3(x, -3, 2.0 * i), Vector3(x + 1.5 * s, h * 0.35, 1.0 * i), Vector3(x - 1.0 * s, h * 0.7, 0), Vector3(x + 1.0 * s, h, 0)], w, 0.4, [Color("222a3a"), Color("2c3548"), SLATE][i], false, 7, SurfaceKit.KIND_STONE)
			b.limb([Vector3(x - 1.0 * s, h * 0.7, 0.2), Vector3(x + 1.05 * s, h * 1.015, 0)], w * 0.34, 0.5, Color("dfe7f0"), false, 7)
		for i in 5:
			b.rock(Vector3((6 + i * 6.5) * s, 2.0, 11 + 3 * sin(i * 2.0)), Vector3(9, 8 + 3 * (i % 3), 8), SLATE_MID.darkened(0.12 * (i % 2)), Vector3(0, i * 47.0, 0))
	for p in [[0.0, 96.0, 0.0, 0.0, 1.5], [1.0, 60.0, 12.0, 30.0, 0.7], [-0.5, 48.0, -13.0, 22.0, 0.6]]:
		_bolt(b, rng, Vector3(p[0], p[1], 3.5), Vector3(p[2], p[3], 5.0), 11, p[4], 3.0, Color(Color("fffbd0") if float(p[4]) > 1.0 else ARC, 1.0))
	b.shaft(Vector3(0, 0, 4), 7.0, 3.0, 78.0, Color("9fc4ff"), 0.45, 12)
	b.pool(Vector3(0, 1.0, 12), 22.0, VOLT, 0.35)
	for i in 9:
		var a := TAU * float(i) / 9.0
		var p := Vector3(cos(a) * 24.0, 38.0 + 5.0 * sin(i * 2.2), sin(a) * 14.0 + 2.0)
		b.rock(p, Vector3(4.6, 3.4, 4.2) * (0.8 + 0.3 * (i % 3)), SLATE_PALE.darkened(0.14 * (i % 3)), Vector3(i * 30.0, i * 50.0, 0))


## The thunder god of stone past the rim, his ring of eight drums behind him.
static func _drummer(b: DecorKit.Brush) -> void:
	var stone := Color("4d586c")
	_lathe(b, Vector3.ZERO, [Vector2(15, -2), Vector2(12, 3), Vector2(10.5, 3.2), Vector2(9.0, 7)], SLATE, 10, 0.08)
	# Crossed legs, body, arms with mallets.
	for s in [-1.0, 1.0]:
		b.limb([Vector3(2.5 * s, 9.5, 0), Vector3(9.0 * s, 9.0, 4), Vector3(1.0 * s, 8.2, 8.0)], 2.9, 1.8, stone.darkened(0.1), false, 8, SurfaceKit.KIND_STONE)
		b.limb([Vector3(5.2 * s, 21.5, 0), Vector3(11.5 * s, 18.5, 3), Vector3(11.0 * s, 26.5, 6)], 2.2, 1.5, stone, false, 8, SurfaceKit.KIND_STONE)
		b.ball(Vector3(11.0 * s, 27.6, 6), Vector3.ONE * 3.6, stone.lightened(0.1))
		b.limb([Vector3(9.0 * s, 24.5, 7.0), Vector3(14.0 * s, 32.0, 6.0)], 0.5, 0.5, COPPER, false, 6)
		b.ball(Vector3(14.4 * s, 32.8, 6), Vector3.ONE * 3.0, Color(VOLT, 0.5), true)
		b.ring(Vector3(11.4 * s, 21.6, 4.2), 1.9, 0.7, COPPER, Vector3(20, 0, 0))
		b.ball(Vector3(5.6 * s, 22.0, 0), Vector3(5.0, 4.4, 4.8), stone.lightened(0.08))
	_lathe(b, Vector3.ZERO, [Vector2(5.4, 8), Vector2(4.8, 13), Vector2(6.4, 20), Vector2(4.6, 24), Vector2(2.0, 25)], stone, 10, 0.03)
	_lathe(b, Vector3.ZERO, [Vector2(5.7, 11.4), Vector2(5.5, 13.4)], COPPER, 10, 0.0, 0)
	b.cloth(Vector3(0, 8.6, 6.3), Vector3(5.0, 7.0, 0.3), INDIGO, JapanKit.hanging_weight(12.0, 9.0))
	# Head: brows, tusks, horns, a crest of flame.
	b.ball(Vector3(0, 28.6, 1.0), Vector3(7.4, 7.6, 7.0), stone.lightened(0.06))
	b.box(Vector3(0, 26.2, 3.6), Vector3(4.6, 1.8, 2.6), stone.darkened(0.08))
	for s in [-1.0, 1.0]:
		b.box(Vector3(1.6 * s, 29.0, 4.3), Vector3(1.6, 0.75, 0.5), Color(VOLT, 0.4), Vector3(0, 0, 16 * s), true)
		b.box(Vector3(1.6 * s, 30.0, 4.4), Vector3(2.6, 0.8, 1.2), stone.darkened(0.2), Vector3(0, 0, 18 * s))
		b.cone(Vector3(1.6 * s, 27.4, 4.9), 0.4, 1.8, Color("efe2c4"))
		b.limb([Vector3(2.2 * s, 31.4, 1), Vector3(4.4 * s, 34.0, 1), Vector3(4.0 * s, 37.4, 2)], 1.1, 0.15, COPPER, false, 6)
	for i in 7:
		b.leaf(Vector3((i - 3) * 0.9, 31.0, -0.6), 2.2, 6.6 - absf(i - 3) * 0.7, SLATE.lightened(0.05), Vector3(-80, (i - 3) * -10.0, (i - 3) * 14.0))
	# The wheel of drums.
	b.ring(Vector3(0, 25, -5), 17.0, 1.0, COPPER, Vector3(90, 0, 0))
	b.ring(Vector3(0, 25, -5), 14.6, 0.35, Color(ARC, 0.4), Vector3(90, 0, 0), true)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var c := Vector3(cos(a) * 17.0, 25.0 + sin(a) * 17.0, -4.6)
		b.cyl(c, 3.6, 2.8, LACQUER, Vector3(90, 0, 0), 14)
		b.cyl(c, 3.2, 3.3, Color("efe2c4"), Vector3(90, 0, 0), 14)
		b.ring(c + Vector3(0, 0, 1.5), 3.45, 0.5, COPPER.lightened(0.15), Vector3(90, 0, 0))
		for j in 3:
			var t := TAU * float(j) / 3.0 + a
			b.shape("crystal", c + Vector3(cos(t) * 1.3, sin(t) * 1.3, 1.7), Vector3(1.4, 0.2, 1.4), VOLT, Vector3(90, 0, 0), true)
	for i in 8:
		b.rock(Vector3(-15 + i * 4.3, 0.5, 9 + 3 * sin(i * 1.8)), Vector3(5.0, 3.0 + 1.6 * (i % 3), 4.4), SLATE_MID, Vector3(0, i * 40.0, 0))
