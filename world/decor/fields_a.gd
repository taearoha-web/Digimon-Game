extends RefCounted
## The first four hunting fields, dressed (see [MapDecor], [DecorKit]):
##   meadow       a storybook spring: striped flower hills, windmills, a rainbow, the
##                mushroom king's castle; picket fences and flower arches along the trail;
##   dark_forest  an enchanted violet night: the ancient tree with its lit hollows, spirit
##                lanterns, toadstools that glow, orc palisades, shrine gates;
##   desert       a lost sun kingdom: half-buried sun kings, stepped pyramids, an avenue of
##                broken obelisks, oases, caravan tents, dragon ribs;
##   snow         eternal ice: the ice palace and frozen falls under an aurora, amber lamps
##                along the way, igloos, cracked lakes, the yeti's caves.
## Everything goes through DecorKit: visual only. Pieces are drawn about their own foot;
## [method _at] says where.

const NORTH := -PI * 0.5


static func build(k: DecorKit) -> void:
	_stamps.clear()
	match k.zone_id:
		&"meadow":
			await _meadow(k)
		&"dark_forest":
			await _forest(k)
		&"desert":
			await _desert(k)
		&"snow":
			await _snow(k)
	_stamps.clear()


# --- Where things go ---------------------------------------------------------

## Turns the brush to a piece's own place: what follows is drawn about `pos`.
static func _at(b: DecorKit.Brush, pos := Vector3.ZERO, yaw := 0.0, s := 1.0) -> void:
	b.xform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), pos)


static func _on(b: DecorKit.Brush, t: Transform3D) -> void:
	b.xform = t


## The trail and its side ways, as Zone lays them.
static func _ways(k: DecorKit) -> Array[PackedVector2Array]:
	var r := k.radius
	var out: Array[PackedVector2Array] = [PackedVector2Array([Vector2(-r, 0), Vector2(-20, 4), Vector2(0, -2), Vector2(26, 6), Vector2(r, 0)])]
	for camp in k.data.camps:
		if camp.get("outer", false):
			var to: Vector2 = camp.pos
			var from: Vector2 = out[0][0]
			for p in out[0]:
				if p.distance_to(to) < from.distance_to(to):
					from = p
			out.append(PackedVector2Array([from, from.lerp(to, 0.5) + Vector2(3, -3), to]))
	return out


## Places along both sides of the main trail between x `from` and `to`, every `step` metres,
## `off` from its middle, their +z towards it. `side`: 0 both, 1 the south only, -1 the north,
## 2 one after the other. Only clear ones; each is claimed.
static func _edge(k: DecorKit, from: float, to: float, step: float, off: float, r: float, side := 0) -> Array[Transform3D]:
	var way := _ways(k)[0]
	var out: Array[Transform3D] = []
	var x := from
	var i := 0
	while x <= to:
		for s in [-1.0, 1.0]:
			if (side == 1 and s < 0.0) or (side == -1 and s > 0.0) or (side == 2 and (i % 2 == 0) != (s < 0.0)):
				continue
			var t := _trail(way, x)
			var p: Vector3 = t.origin + t.basis.z * s * off
			if k.clear_at(p.x, p.z, r):
				out.append(Transform3D(t.basis.rotated(Vector3.UP, PI if s > 0.0 else 0.0), p))
		x += step
		i += 1
	for t in out:
		k.claim(t.origin.x, t.origin.z, r)
	return out


## Places beside the side trails to the outer camps, one side then the other, facing them.
static func _side_edge(k: DecorKit, step: float, off: float, r: float) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	var ways := _ways(k)
	for w in range(1, ways.size()):
		var s := 1.0
		for i in ways[w].size() - 1:
			var d := ways[w][i + 1] - ways[w][i]
			var turn := Basis(Vector3.UP, -d.angle())
			var t := step * 0.5
			while t < d.length():
				var q := ways[w][i] + d.normalized() * t
				var p := Vector3(q.x, 0, q.y) + turn.z * s * off
				if k.clear_at(p.x, p.z, r):
					out.append(Transform3D(turn.rotated(Vector3.UP, PI if s > 0.0 else 0.0), p))
					k.claim(p.x, p.z, r)
				s = -s
				t += step
	return out


## Where the northern side trail crosses the brook: its place, -z along the trail.
const FORD := Vector3(2.3, 0, -8.0)
const FORD_YAW := -0.367


## A plank bridge over the brook: low boards a hero walks across, rails either side.
static func _bridge(k: DecorKit, wood: Color, post: Color, cap: Color, lamp := Color(0, 0, 0, 0)) -> void:
	k.site("Bridge", FORD, FORD_YAW, func(b):
		for i in 9:
			b.box(Vector3(0, 0.05, -2.0 + 0.5 * i), Vector3(3.7, 0.08, 0.44), wood.darkened(0.07 * (i % 3)))
		for x in [-1.95, 1.95]:
			b.box(Vector3(x, 0.09, 0), Vector3(0.2, 0.18, 4.6), post)
			for z in [-2.2, 0.0, 2.2]:
				b.cyl(Vector3(x, 0.5, z), 0.13, 1.0, post, Vector3.ZERO, 6)
				b.cyl(Vector3(x, 1.02, z), 0.19, 0.12, cap, Vector3.ZERO, 6)
				if lamp.a > 0.0 and z != 0.0:
					b.crystal(Vector3(x, 1.06, z), 0.13, 0.4, lamp, Vector3.ZERO, true)
			b.limb([Vector3(x, 0.8, -2.2), Vector3(x, 0.98, -1.1), Vector3(x, 0.86, 0), Vector3(x, 0.98, 1.1), Vector3(x, 0.8, 2.2)], 0.07, 0.07, post.lightened(0.1), false, 5), 58.0)


## The trail's middle at `x`: +x runs along it.
static func _trail(way: PackedVector2Array, x: float) -> Transform3D:
	for i in way.size() - 1:
		if x <= way[i + 1].x or i == way.size() - 2:
			var d := way[i + 1] - way[i]
			var z := way[i].y + d.y * (x - way[i].x) / d.x
			return Transform3D(Basis(Vector3.UP, -d.angle()), Vector3(x, 0, z))
	return Transform3D.IDENTITY


## The same arch standing over the trail at each `xs` (its +x along the way).
static func _arches(k: DecorKit, label: String, xs: Array, draw: Callable) -> void:
	var at: Array[Transform3D] = []
	for x in xs:
		var t := _trail(_ways(k)[0], x)
		at.append(t)
		for s in [-1.0, 1.0]:
			var p: Vector3 = t.origin + t.basis.z * s * 4.6
			k.claim(p.x, p.z, 2.6)
	k.scatter(label, draw, at, [], 62.0, 30.0, true)


## True when a circle at world (x, z) is off the ways, the brook, the boss's court, the
## portals and every camp but `own`.
static func _open(k: DecorKit, p: Vector2, r: float, own := -1) -> bool:
	if p.length() > 73.0:
		return true
	for way in _ways(k):
		if PropDressing.path_distance(p, [way]) < 2.0 + r:
			return false
	for w in k.water:
		if p.distance_to(Vector2(w.x, w.y)) < 1.1 + r:
			return false
	for c in [Vector3(-66, 0, 6), Vector3(66, 0, 6), Vector3(30, 26, 10)]:
		if p.distance_to(Vector2(c.x, c.y)) < c.z + r:
			return false
	for i in k.data.camps.size():
		if i != own and p.distance_to(k.data.camps[i].pos) < float(k.data.camps[i].radius) + r - 0.5:
			return false
	return true


## Up to `count` places on a camp's edge, `out` metres past its circle, from angle `a0` to
## `a1` (0 east, NORTH, PI west), local to the camp and facing it (+z inwards).
static func _round(k: DecorKit, own: int, count: int, out: float, a0 := 0.0, a1 := TAU, r := 0.5) -> Array[Transform3D]:
	var camp: Dictionary = k.data.camps[own]
	var full := absf(a1 - a0) > TAU - 0.01
	var list: Array[Transform3D] = []
	for i in count:
		var a := lerpf(a0, a1, float(i) / float(count if full else maxi(count - 1, 1)))
		var d := float(camp.radius) + out
		var p := Vector3(cos(a) * d, 0, sin(a) * d)
		if _open(k, camp.pos + Vector2(p.x, p.z), r, own):
			list.append(Transform3D(Basis(Vector3.UP, -a - PI * 0.5), p))
	return list


## Dresses camp `i` as one piece: `draw` gets the brush, about the camp's middle.
static func _camp(k: DecorKit, i: int, label: String, draw: Callable) -> void:
	var p: Vector2 = k.data.camps[i].pos
	k.site("Camp_" + label, Vector3(p.x, 0, p.y), 0.0, draw, 58.0)
	k.claim(p.x, p.y, float(k.data.camps[i].radius) + 3.4)


## A place past the playable edge on compass angle `a`, `out` metres beyond it, facing the middle.
static func _far(k: DecorKit, a: float, out: float) -> Transform3D:
	var d := k.radius + out
	return Transform3D(Basis(Vector3.UP, -a - PI * 0.5), Vector3(cos(a) * d, 0, sin(a) * d))


## Still or running water: [position, half size (x, z), yaw] each, one draw for them all.
static func _waters(k: DecorKit, list: Array, deep: Color, shallow: Color, flow := 0.28) -> void:
	var st := SurfaceTool.new()
	for w in list:
		st.append_from(RegionArt._oval_mesh(w[1], 0.4), 0, Transform3D(Basis(Vector3.UP, w[2]), (w[0] as Vector3) + Vector3(0, 0.035, 0)))
	var mat := ShaderMaterial.new()
	mat.shader = RegionArt.WATER_SHADER
	mat.set_shader_parameter("deep_color", deep)
	mat.set_shader_parameter("shallow_color", shallow)
	mat.set_shader_parameter("flow_speed", flow)
	var node := MeshInstance3D.new()
	node.name = "Ponds"
	node.mesh = st.commit()
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k.root.add_child(node)


## A camp's middle in the world, plus a local offset.
static func _camp_at(k: DecorKit, i: int, x := 0.0, z := 0.0) -> Vector3:
	var p: Vector2 = k.data.camps[i].pos
	return Vector3(p.x + x, 0, p.y + z)


static var _stamps: Dictionary = {}


## Prints a small solid piece that a map repeats inside its scenes: drawn once by `draw`,
## then copied to wherever the brush stands (its cloth and light are not
## copied, its glow only when `glow`).
static func _stamp(b: DecorKit.Brush, key: String, draw: Callable, glow := false) -> void:
	if not _stamps.has(key):
		var fresh := DecorKit.Brush.new()
		draw.call(fresh)
		_stamps[key] = fresh
	var piece: DecorKit.Brush = _stamps[key]
	var base := b._verts.size()
	b._verts.append_array(b.xform * piece._verts)
	b._normals.append_array(Transform3D(b.xform.basis.orthonormalized(), Vector3.ZERO) * piece._normals)
	b._colors.append_array(piece._colors)
	b._uvs.append_array(piece._uvs)
	var idx := piece._indices.duplicate()
	for i in idx.size():
		idx[i] += base
	b._indices.append_array(idx)
	if not glow or piece._glow_verts.is_empty():
		return
	base = b._glow_verts.size()
	b._glow_verts.append_array(b.xform * piece._glow_verts)
	b._glow_normals.append_array(Transform3D(b.xform.basis.orthonormalized(), Vector3.ZERO) * piece._glow_normals)
	b._glow_colors.append_array(piece._glow_colors)
	idx = piece._glow_indices.duplicate()
	for i in idx.size():
		idx[i] += base
	b._glow_indices.append_array(idx)


## Small pieces along the trail, one mesh per `step` metres of it: a scatter would cut them
## apart again where the trail crosses z = 0. `draws` take turns.
static func _strip(k: DecorKit, label: String, draws: Array, at: Array[Transform3D], view: float, step := 40.0) -> void:
	var cells: Dictionary = {}
	for i in at.size():
		var cell := floori(at[i].origin.x / step)
		if not cells.has(cell):
			cells[cell] = []
		cells[cell].append(i)
	for cell in cells:
		var mid := Vector3((float(cell) + 0.5) * step, 0, 0)
		k.site("%s_%d" % [label, cell], mid, 0.0, func(b):
			for i in cells[cell]:
				b.xform = Transform3D(at[i].basis, at[i].origin - mid)
				var turn: int = i % draws.size()
				_stamp(b, "%s%d" % [label, turn], draws[turn], true), view)


# --- Pieces every map shares --------------------------------------------------

static func _pick(k: DecorKit, colors: Array) -> Color:
	return colors[k.rng.randi() % colors.size()]


static var _stars: Dictionary = {}


## `count` leaves round a point in one go, tilted `tilt` degrees (down positive), `w` wide
## and `l` long.
static func _petals(b: DecorKit.Brush, p: Vector3, w: float, l: float, color: Color, count: int, tilt: float, turn := 0.0) -> void:
	var key := Vector3i(count, int(tilt), int(w / l * 100.0))
	if not _stars.has(key):
		var leaf := DecorKit.shape_arrays("leaf")
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var idx := PackedInt32Array()
		for i in count:
			var t := Transform3D(Basis.from_euler(Vector3(deg_to_rad(tilt), TAU * i / count, 0)) * Basis.from_scale(Vector3(w / l, 1, 1)), Vector3.ZERO)
			var base := v.size()
			v.append_array(t * (leaf[Mesh.ARRAY_VERTEX] as PackedVector3Array))
			nn.append_array(Transform3D(t.basis.inverse().transposed(), Vector3.ZERO) * (leaf[Mesh.ARRAY_NORMAL] as PackedVector3Array))
			for j in leaf[Mesh.ARRAY_INDEX]:
				idx.append(base + j)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nn
		arr[Mesh.ARRAY_INDEX] = idx
		_stars[key] = arr
	b.add(_stars[key], JapanKit.place(p, Vector3.ONE * l, Vector3(0, turn, 0)), color, false, Callable(), SurfaceKit.KIND_NONE)


## A flower seen from above: five petals and a heart on a stem.
static func _flower(b: DecorKit.Brush, p: Vector3, h: float, size: float, color: Color, heart := Color("f2b632"), petals := 5) -> void:
	b.leaf(p, 0.09, h * 1.1, Color("4f8a3c"), Vector3(-84, p.z * 50.0, 0))
	_petals(b, p + Vector3(0, h, 0), size * 0.62, size * 0.62, color, petals, -12.0, p.x * 90.0)
	b.box(p + Vector3(0, h + 0.03, 0), Vector3(size * 0.26, 0.07, size * 0.26), heart, Vector3(0, 45, 0))


## A tuft of blades.
static func _tuft(b: DecorKit.Brush, p: Vector3, h: float, color: Color, blades := 5) -> void:
	_petals(b, p, h * 0.28, h, color, ceili(blades * 0.5), -54.0, p.z * 70.0)
	_petals(b, p, h * 0.26, h * 1.08, color.darkened(0.12), maxi(2, floori(blades * 0.5)), -67.0, p.z * 70.0 + 180.0 / blades)


## A toadstool: skirted stem, domed cap, pale gills and raised spots (`glow` lights the spots).
static func _shroom(b: DecorKit.Brush, p: Vector3, h: float, cap_r: float, cap: Color, stem := Color("ecdfc4"), spots := Color("fff4e0"), glow := false) -> void:
	b.shape("taper", p + Vector3(0, h * 0.45, 0), Vector3(cap_r * 0.72, h * 0.9, cap_r * 0.72), stem)
	if cap_r > 0.5:
		b.cyl(p + Vector3(0, h * 0.62, 0), cap_r * 0.36, h * 0.05, stem.darkened(0.12))
		b.cyl(p + Vector3(0, h * 0.86, 0), cap_r * 0.92, cap_r * 0.1, stem.lightened(0.1))
	b.shape("dome", p + Vector3(0, h * 0.86, 0), Vector3(cap_r * 2.0, cap_r * 1.05, cap_r * 2.0), cap, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	if spots.a <= 0.0:
		return
	_spots(b, p + Vector3(0, h * 0.86, 0), Vector3(cap_r, cap_r * 1.05, cap_r), 6 if cap_r > 0.5 else 4, p.x, spots, glow)


static var _spotted: Dictionary = {}


## The spots of a cap of half size `s` standing at `foot`, all in one go.
static func _spots(b: DecorKit.Brush, foot: Vector3, s: Vector3, count: int, turn: float, color: Color, glow: bool) -> void:
	if not _spotted.has(count):
		var all := DecorKit.Brush.new()
		for i in count:
			var e := 0.0 if i == count - 1 else (0.62 if i % 2 == 0 else 1.02)
			_dot(all, Vector3.ZERO, Vector3(1, 1.05, 1), TAU * i / (count - 1.0), e, 0.23, Color.WHITE)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = all._verts
		arr[Mesh.ARRAY_NORMAL] = all._normals
		arr[Mesh.ARRAY_INDEX] = all._indices
		_spotted[count] = arr
	b.add(_spotted[count], JapanKit.place(foot, Vector3(s.x, s.y / 1.05, s.z), Vector3(0, rad_to_deg(turn), 0)), color, glow, Callable(), SurfaceKit.KIND_NONE)


## A flat six-sided spot lying on a dome of half size `s` at (turn `a`, `e` from its top).
static func _dot(b: DecorKit.Brush, foot: Vector3, s: Vector3, a: float, e: float, r: float, color: Color, glow := false) -> void:
	var n := Vector3(cos(a) * sin(e), cos(e), sin(a) * sin(e))
	var up := (n / s).normalized()
	var side := up.cross(Vector3(0.13, 0, 1)).normalized()
	var turn := Basis(side, up, side.cross(up))
	b.add(_hexagon(), Transform3D(turn * Basis.from_scale(Vector3.ONE * r), foot + n * s * 1.012), color, glow, Callable(), SurfaceKit.KIND_NONE)


static var _hex: Array = []


static func _hexagon() -> Array:
	if _hex.is_empty():
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		for i in 7:
			var a := TAU * i / 7.0
			v.append(Vector3(cos(a), 0, sin(a)))
			nn.append(Vector3.UP)
		_hex.resize(Mesh.ARRAY_MAX)
		_hex[Mesh.ARRAY_VERTEX] = v
		_hex[Mesh.ARRAY_NORMAL] = nn
		_hex[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 5, 0, 5, 6])
	return _hex


## A line sagging between two points with pennants hanging from it.
static func _bunting(b: DecorKit.Brush, from: Vector3, to: Vector3, sag: float, colors: Array, flags := 8, size := 0.42) -> void:
	var pts: Array = []
	for i in 7:
		var t := i / 6.0
		pts.append(from.lerp(to, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
	b.limb(pts, 0.025, 0.025, Color("6b4a33"), false, 3)
	var yaw := rad_to_deg(atan2(-(to.z - from.z), to.x - from.x))
	for i in flags:
		var t := (i + 0.5) / flags
		var p := from.lerp(to, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		b.leaf(p, size * 1.5, size, colors[i % colors.size()], Vector3(82, yaw, 0))


## A round floor of `colors`: outer band, inner band, disc. Flat enough to run over.
static func _floor(b: DecorKit.Brush, p: Vector3, r: float, colors: Array, sides := 28) -> void:
	for i in colors.size():
		b.cyl(p + Vector3(0, 0.012 + 0.012 * i, 0), r * (1.0 - 0.13 * i), 0.024, colors[i], Vector3.ZERO, sides)


## A flat patch of ground with a wandering edge.
static func _patch(b: DecorKit.Brush, p: Vector3, s: Vector2, color: Color, wobble := 0.12) -> void:
	var v := PackedVector3Array([Vector3.ZERO])
	var nn := PackedVector3Array([Vector3.UP])
	var idx := PackedInt32Array()
	for i in 28:
		var a := TAU * i / 28.0
		var e := 1.0 + (sin(a * 3.0 + p.x) * 0.6 + sin(a * 7.0 + p.z) * 0.4) * wobble
		v.append(Vector3(cos(a) * s.x * e, 0, sin(a) * s.y * e))
		nn.append(Vector3.UP)
		idx.append_array([0, i + 1, (i + 1) % 28 + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nn
	arr[Mesh.ARRAY_INDEX] = idx
	b.add(arr, Transform3D(Basis.IDENTITY, p), color, false, Callable(), SurfaceKit.KIND_NONE)


## A puff of leaves: faceted lumps, lighter on top.
static func _puff(b: DecorKit.Brush, p: Vector3, s: float, color: Color) -> void:
	b.shape("rock", p, Vector3(1.5, 1.0, 1.4) * s, color, Vector3(0, p.x * 90.0, 0), false, SurfaceKit.KIND_NONE)
	b.shape("rock", p + Vector3(0.45, 0.3, 0.3) * s, Vector3(0.95, 0.7, 0.9) * s, color.lightened(0.13), Vector3(0, 40, 0), false, SurfaceKit.KIND_NONE)
	b.shape("rock", p + Vector3(-0.5, 0.16, -0.2) * s, Vector3(0.9, 0.66, 0.85) * s, color.lightened(0.05), Vector3(0, 100, 0), false, SurfaceKit.KIND_NONE)


## Slabs laid in a ring.
static func _slabs(b: DecorKit.Brush, r: float, count: int, size: Vector3, a: Color, c: Color, turn := 0.0) -> void:
	for i in count:
		var an := TAU * i / count + turn
		b.box(Vector3(cos(an) * r, size.y * 0.5, sin(an) * r), size, a if i % 2 == 0 else c, Vector3(0, -rad_to_deg(an) + 90.0, 0))


## River stones round a pond of half size `s`.
static func _bank(b: DecorKit.Brush, k: DecorKit, p: Vector3, s: Vector2, count: int, colors: Array, size := 0.55, skip := 0.2) -> void:
	for i in count:
		if k.rng.randf() < skip:
			continue
		var a := TAU * i / count
		var e := 1.0 + (sin(a * 3.0 + 0.4) * 0.18 + sin(a * 7.0) * 0.12) * 0.4
		var w := size * k.rng.randf_range(0.7, 1.35)
		b.rock(p + Vector3(cos(a) * s.x * e, w * 0.12, sin(a) * s.y * e), Vector3(w * 1.25, w * 0.62, w), _pick(k, colors), Vector3(0, k.rng.randf() * 360.0, 0))


## An open campfire: stones, crossed logs, a flame.
static func _fire(b: DecorKit.Brush, p: Vector3, s: float, flame: Color, core: Color, stone := Color("7d7884")) -> void:
	for i in 7:
		var a := TAU * i / 7.0
		b.rock(p + Vector3(cos(a), 0.12, sin(a)) * Vector3(s * 0.62, s, s * 0.62), Vector3(0.42, 0.34, 0.34) * s, stone, Vector3(0, a * 57.0, 0))
	for i in 3:
		b.cyl(p + Vector3(0, 0.16 * s, 0), 0.08 * s, 0.95 * s, Color("5a3b2a"), Vector3(80, i * 60.0, 0), 6)
	b.crystal(p + Vector3(0, 0.12, 0) * s, 0.26 * s, 0.95 * s, Color(flame, 0.5), Vector3(4, 0, 5), true)
	b.crystal(p + Vector3(0.13, 0.12, 0.08) * s, 0.16 * s, 0.6 * s, Color(core, 0.5), Vector3(-8, 0, -10), true)
	b.crystal(p + Vector3(-0.14, 0.12, 0.05) * s, 0.15 * s, 0.5 * s, Color(core, 0.5), Vector3(-6, 0, 12), true)


## Bones and a horned skull.
static func _bone(b: DecorKit.Brush, p: Vector3, l: float, yaw: float, color := Color("e9dfc8")) -> void:
	b.cyl(p + Vector3(0, 0.08, 0), 0.055, l, color, Vector3(90, yaw, 0), 6)
	var d := Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 0, l * 0.5)
	for s in [-1.0, 1.0]:
		b.box(p + d * s + Vector3(0, 0.08, 0), Vector3(0.24, 0.13, 0.13), color, Vector3(0, yaw, 0))


static func _skull(b: DecorKit.Brush, p: Vector3, s: float, yaw := 0.0, bone := Color("e9dfc8"), horn := Color("8a6a4c"), eyes := Color(0, 0, 0, 0)) -> void:
	var old := b.xform
	b.xform = old * Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p)
	b.shape("rock", Vector3(0, 0.38, 0), Vector3(0.9, 0.8, 0.86), bone, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.box(Vector3(0, 0.1, 0.24), Vector3(0.46, 0.26, 0.36), bone.darkened(0.06))
	for x in [-1.0, 1.0]:
		b.box(Vector3(x * 0.2, 0.36, 0.38), Vector3(0.2, 0.18, 0.14), Color("2a2230") if eyes.a <= 0.0 else eyes, Vector3(0, x * 14.0, x * 14.0), eyes.a > 0.0)
		b.limb([Vector3(x * 0.34, 0.55, 0), Vector3(x * 0.68, 0.72, 0.04), Vector3(x * 0.86, 1.08, 0.14)], 0.13, 0.02, horn)
	b.box(Vector3(0, 0.12, 0.43), Vector3(0.34, 0.03, 0.02), Color("2a2230"))
	b.xform = old


## A cloth hanging from a rod between two poles (a banner across +z), `h` the pole's height.
static func _banner(b: DecorKit.Brush, p: Vector3, h: float, w: float, cloth: Color, trim: Color, wood := Color("5b4032"), yaw := 0.0) -> void:
	var old := b.xform
	b.xform = old * Transform3D(Basis(Vector3.UP, yaw), p)
	b.cyl(Vector3(0, h * 0.5, 0), 0.07, h, wood, Vector3.ZERO, 6)
	b.crystal(Vector3(0, h, 0), 0.12, 0.34, trim)
	b.box(Vector3(0, h - 0.22, 0.09), Vector3(w + 0.24, 0.08, 0.08), wood)
	var l := h * 0.62
	b.cloth(Vector3(0, h - 0.25 - l * 0.5, 0.12), Vector3(w, l, 0.03), cloth, JapanKit.hanging_weight(h - 0.25, l))
	b.cloth(Vector3(0, h - 0.25 - l * 0.92, 0.135), Vector3(w, l * 0.12, 0.03), trim, JapanKit.hanging_weight(h - 0.25, l))
	b.cloth(Vector3(0, h - 0.25 - l * 0.45, 0.135), Vector3(w * 0.44, w * 0.44, 0.03), trim, JapanKit.hanging_weight(h - 0.25, l), Vector3(0, 0, 45))
	b.xform = old


# --- ทุ่งหญ้ามิสต์วูด: a storybook spring -------------------------------------

const PETALS := [Color("e8567a"), Color("f2a03a"), Color("f6d34a"), Color("ffffff"), Color("6f8ff0"), Color("a56be0")]
const PICKET := Color("f3ead8")
const CAP_RED := Color("d8402f")
const LEAF := Color("5c9a3e")


static func _meadow(k: DecorKit) -> void:
	var rng := k.rng
	# The trail: flower arches over it, lamps, runs of picket fence with beds before them.
	_arches(k, "FlowerArch", [-55.0, -7.0, 13.0, 54.0], _flower_arch)
	var lamps := _edge(k, -58.0, 60.0, 14.5, 3.5, 0.7, 2)
	k.scatter("TrailLamp", _story_lamp, lamps + _side_edge(k, 11.0, 3.3, 0.7), [], 58.0)
	_bridge(k, Color("b98a58"), PICKET, Color("e8b23c"))
	var fence: Array[Transform3D] = []
	for run in [-49.0, -36.0, -17.5, 5.0, 22.0, 36.5, 48.5]:
		fence.append_array(_edge(k, run - 3.0, run + 3.1, 3.0, 4.5, 1.0, 0))
	k.scatter("FlowerFence", func(b):
		_picket(b)
		_at(b, Vector3(0, 0, 0.85))
		_flower_bed(b, k), fence, [], 50.0, 30.0)
	await k.pace()
	# Drifts of wild flowers, two bunches of colours.
	for bunch in 2:
		var at: Array[Transform3D] = []
		for p in k.spots(k.n(17), 1.9, 8.0, 71.0):
			at.append(k.put(p, rng.randf_range(0.85, 1.15)))
			if k.q > 0:
				at.append(k.put(p + Vector3(rng.randf_range(-2.2, 2.2), 0, rng.randf_range(-2.2, 2.2)), rng.randf_range(0.55, 0.85)))
		k.scatter("Drift%d" % bunch, func(b): _drift(b, k, bunch), at, [], 46.0, 32.0)
	await k.pace()
	_meadow_start(k)
	await k.pace()
	_meadow_camps(k)
	await k.pace()
	_mushroom_court(k)
	await k.pace()
	_meadow_far(k)


static func _flower_arch(b: DecorKit.Brush) -> void:
	var w := 3.5
	for z in [-1.0, 1.0]:
		for x in [-0.55, 0.55]:
			b.box(Vector3(x, 1.35, z * w), Vector3(0.16, 2.7, 0.16), PICKET)
			b.box(Vector3(x, 0.14, z * w), Vector3(0.34, 0.28, 0.34), Color("b9a98c"))
		for y in [0.75, 1.45, 2.15]:
			b.box(Vector3(0, y, z * w), Vector3(1.1, 0.08, 0.08), PICKET.darkened(0.05))
		b.shape("dome", Vector3(0, 0, z * (w + 0.1)), Vector3(1.8, 0.7, 1.3), LEAF.darkened(0.1))
	for x in [-0.55, 0.55]:
		var pts: Array = []
		for i in 9:
			var a := PI * i / 8.0
			pts.append(Vector3(x, 2.65 + sin(a) * 1.9, -cos(a) * w))
		b.limb(pts, 0.17, 0.17, LEAF.darkened(0.18), false, 5)
	for i in 23:
		var a := PI * (i + 0.5) / 23.0
		var p := Vector3((0.62 if i % 2 == 0 else -0.62) * (1.0 if i % 3 > 0 else 0.1), 2.72 + sin(a) * 2.0, -cos(a) * (w + 0.12))
		var c: Color = PETALS[i % 3] if i % 4 > 0 else Color("fff6ea")
		_petals(b, p, 0.42, 0.46, c, 5, -10.0, i * 31.0)
		b.box(p + Vector3(0, 0.07, 0), Vector3(0.15, 0.1, 0.15), Color("f7d24c"))
		for j in 2:
			b.leaf(p + Vector3(-p.x * 0.3, -0.05, 0), 0.5, 0.85, LEAF.lightened(0.06 * j), Vector3(20 - 34 * j, i * 77.0 + 150.0 * j, 0))


static func _story_lamp(b: DecorKit.Brush) -> void:
	var iron := Color("3d5a57")
	b.cyl(Vector3(0, 0.12, 0), 0.3, 0.24, Color("a99b84"), Vector3.ZERO, 8)
	b.shape("taper", Vector3(0, 1.25, 0), Vector3(0.22, 2.2, 0.22), iron)
	b.cyl(Vector3(0, 0.5, 0), 0.14, 0.1, Color("d9a441"))
	b.limb([Vector3(0, 2.2, 0), Vector3(0, 2.65, 0.1), Vector3(0, 2.82, 0.5), Vector3(0, 2.62, 0.82)], 0.07, 0.04, iron)
	b.roof(Vector3(0, 2.5, 0.82), 0.5, 0.5, 0.22, Color("d8604a"), 0.1)
	b.box(Vector3(0, 2.2, 0.82), Vector3(0.3, 0.38, 0.3), Color(1.0, 0.82, 0.42, 0.8), Vector3.ZERO, true)
	b.box(Vector3(0, 1.98, 0.82), Vector3(0.38, 0.07, 0.38), iron)
	# A basket of flowers on the other side.
	b.box(Vector3(0, 1.75, -0.28), Vector3(0.44, 0.24, 0.34), Color("9a6a40"))
	for i in 5:
		_flower(b, Vector3(-0.2 + 0.1 * i, 1.8, -0.28 + 0.1 * (i % 2)), 0.16, 0.26, PETALS[i % 3])


static func _picket(b: DecorKit.Brush) -> void:
	for y in [0.32, 0.72]:
		b.box(Vector3(0, y, -0.06), Vector3(3.0, 0.1, 0.06), PICKET.darkened(0.08))
	for i in 7:
		var x := -1.29 + 0.43 * i
		b.box(Vector3(x, 0.48, 0), Vector3(0.24, 0.96, 0.07), PICKET)
		b.box(Vector3(x, 0.96, 0), Vector3(0.17, 0.17, 0.068), PICKET, Vector3(0, 0, 45))


static func _flower_bed(b: DecorKit.Brush, k: DecorKit) -> void:
	b.shape("dome", Vector3(0, -0.02, 0), Vector3(3.1, 0.2, 1.15), Color("7b5a3c"), Vector3.ZERO, false, SurfaceKit.KIND_EARTH)
	for i in 18:
		var x := -1.3 + 0.153 * i
		var z: float = [-0.3, 0.02, 0.32][i % 3] + k.rng.randf_range(-0.06, 0.06)
		_flower(b, Vector3(x, 0.08, z), 0.2 + 0.16 * (2 - i % 3), 0.44, [PETALS[0], PETALS[2], PETALS[3]][i % 3] if i % 6 < 3 else [PETALS[4], PETALS[1], PETALS[0]][i % 3])
	for i in 6:
		b.leaf(Vector3(-1.25 + 0.5 * i, 0.08, 0.42), 0.24, 0.5, LEAF, Vector3(-28, 20.0 - 14.0 * (i % 3), 0))


static func _drift(b: DecorKit.Brush, k: DecorKit, bunch: int) -> void:
	var colors: Array = [PETALS[0], PETALS[3], Color("f49ab4")] if bunch == 0 else [PETALS[4], PETALS[2], PETALS[5]]
	for i in 21:
		var a := i * 2.4
		var d := 0.4 * sqrt(float(i))
		var p := Vector3(cos(a) * d, 0, sin(a) * d)
		_flower(b, p, k.rng.randf_range(0.22, 0.42), k.rng.randf_range(0.34, 0.52), colors[0] if i < 10 else colors[1 + i % 2])
		if i % 3 == 0:
			_tuft(b, p * 1.12, 0.42, LEAF, 4)


static func _meadow_start(k: DecorKit) -> void:
	k.claim(-66, 0, 8.6)
	k.claim(66, 0, 7.6)
	k.site("SpawnRose", Vector3(-66, 0, 0), 0.0, func(b):
		_slabs(b, 5.3, 34, Vector3(0.82, 0.05, 0.5), Color("d9cbb0"), Color("bfae93"))
		_slabs(b, 4.72, 30, Vector3(0.62, 0.04, 0.34), Color("e79a8c"), Color("efd08a"), 0.05)
		for i in 14:
			var a := TAU * (i + 0.5) / 14.0
			if absf(sin(a)) < 0.42 or (sin(a) < 0.0 and cos(a) > 0.0 and i % 14 in [11, 12]):
				continue
			_at(b, Vector3(cos(a) * 6.7, 0, sin(a) * 6.7), -a - PI * 0.5, 0.9)
			_stamp(b, "bed", func(p): _flower_bed(p, k))
		_at(b, Vector3(-3.0, 0, 0))
		for s in [-1.0, 1.0]:
			b.box(Vector3(-0.4, 0.55, s * 2.5), Vector3(0.7, 1.1, 0.7), Color("cbbb9d"))
			b.box(Vector3(-0.4, 1.15, s * 2.5), Vector3(0.9, 0.14, 0.9), Color("e6d9bd"))
			b.shape("dome", Vector3(-0.4, 1.2, s * 2.5), Vector3(1.0, 0.75, 1.0), LEAF)
			for i in 7:
				var a := TAU * i / 7.0
				_flower(b, Vector3(-0.4 + cos(a) * 0.36, 1.45, s * 2.5 + sin(a) * 0.36), 0.25, 0.4, PETALS[i % 4])
	, 62.0)
	k.site("ExitRose", Vector3(66, 0, 0), 0.0, func(b):
		_slabs(b, 5.3, 34, Vector3(0.82, 0.05, 0.5), Color("d9cbb0"), Color("bfae93"))
		for s in [-1.0, 1.0]:
			for x in [-1.6, 5.0]:
				b.box(Vector3(x, 0.5, s * 3.0), Vector3(0.7, 1.0, 0.7), Color("cbbb9d"))
				b.box(Vector3(x, 1.05, s * 3.0), Vector3(0.9, 0.14, 0.9), Color("e6d9bd"))
				_shroom(b, Vector3(x, 1.1, s * 3.0), 0.7, 0.55, CAP_RED)
	, 62.0)


static func _meadow_camps(k: DecorKit) -> void:
	var rng := k.rng
	var stones := [Color("b7b3a6"), Color("a39f92"), Color("c9c2b0")]
	# Ponds first: slime pools, frog ponds.
	_waters(k, [[_camp_at(k, 2, -1.2, -3.0), Vector2(5.2, 3.6), 0.3], [_camp_at(k, 2, 4.6, 3.8), Vector2(2.3, 1.7), 1.0],
		[_camp_at(k, 6, 0.5, 2.0), Vector2(5.4, 3.8), -0.5], [_camp_at(k, 5, 4.0, 3.2), Vector2(2.4, 1.7), 0.2]], Color("2f8fa6"), Color("8fd8c8"))
	# ลานสไลม์: jelly pools with stepping stones, a big crowned jelly on its stump.
	_camp(k, 0, "Slime", func(b):
		for pool in [[Vector3(-3.6, 0, -3.8), 2.7, Color("f07aa8")], [Vector3(4.2, 0, 3.4), 2.3, Color("6fd06a")], [Vector3(4.6, 0, -4.8), 1.5, Color("6cc4f0")]]:
			var p: Vector3 = pool[0]
			var c: Color = pool[2]
			var w: float = pool[1]
			_patch(b, p + Vector3(0, 0.03, 0), Vector2(w, w), c.darkened(0.22), 0.09)
			_patch(b, p + Vector3(0.05, 0.045, 0.08), Vector2(w, w) * 0.86, c, 0.09)
			_patch(b, p + Vector3(0.12, 0.055, 0.16), Vector2(w, w) * 0.6, c.lightened(0.14), 0.12)
			_patch(b, p + Vector3(-w * 0.36, 0.065, -w * 0.4), Vector2(w * 0.26, w * 0.15), c.lightened(0.6), 0.08)
			_patch(b, p + Vector3(w * 0.05, 0.065, -w * 0.52), Vector2(w * 0.08, w * 0.06), c.lightened(0.6), 0.0)
			for i in 9:
				var a: float = i * 0.7 + p.x
				b.shape("dome", p + Vector3(cos(a), 0, sin(a)) * pool[1] * (1.02 + 0.1 * (i % 2)), Vector3.ONE * rng.randf_range(0.35, 0.95) * Vector3(1, 0.62, 1), c.lightened(0.12 * (i % 3)), Vector3.ZERO, false, SurfaceKit.KIND_NONE)
		for i in 5:
			b.cyl(Vector3(-5.6 + i * 1.0, 0.07, -3.4 - 0.5 * (i % 2)), 0.42, 0.12, stones[i % 3])
		for t in _round(k, 0, 1, 2.6, NORTH - 0.35, NORTH - 0.35, 1.4):
			_on(b, t)
			b.cyl(Vector3(0, 0.3, 0), 1.35, 0.6, Color("8a6242"), Vector3.ZERO, 12)
			b.cyl(Vector3(0, 0.62, 0), 1.2, 0.06, Color("dcb983"), Vector3.ZERO, 12)
			b.cyl(Vector3(0, 0.66, 0), 0.8, 0.03, Color("c39a63"), Vector3.ZERO, 12)
			_jelly(b, Vector3(0, 0.64, 0), 1.0, Color("f07aa8"), true)
		for t in _round(k, 0, 11, 1.3, 0.2, TAU + 0.2, 0.6):
			_on(b, t)
			var i := int(t.origin.x * 3.0 + 99)
			if i % 3 == 0:
				_jelly(b, Vector3.ZERO, 0.42, [Color("7ad66e"), Color("f48fb6"), Color("74c8f2")][i % 9 / 3], false)
			else:
				_shroom(b, Vector3.ZERO, 0.62, 0.5, [Color("6fc98e"), Color("ef8fb4")][i % 2])
				_shroom(b, Vector3(0.55, 0, 0.2), 0.36, 0.3, [Color("ef8fb4"), Color("6fc98e")][i % 2])
			_tuft(b, Vector3(-0.6, 0, 0.1), 0.5, LEAF))
	# คอกไก่ป่า: the coop on its stilts, fence, hay, nests, the trough.
	_camp(k, 1, "Coop", func(b):
		for t in _round(k, 1, 1, 2.4, 2.5, 2.5, 1.4) + _round(k, 1, 1, 2.4, 0.9, 0.9, 1.4):
			_on(b, t)
			_stamp(b, "coop", func(p): _coop(p))
		for t in _round(k, 1, 20, 1.2, 0.0, TAU, 1.0):
			_on(b, t)
			if absf(t.origin.x) < 7.5 or t.origin.z < 0.0:
				_stamp(b, "picket", func(p): _picket(p))
		for spot in [Vector3(-5.6, 0, 4.4), Vector3(6.2, 0, -2.6), Vector3(1.0, 0, 6.8)]:
			_at(b, spot, spot.x)
			_stamp(b, "nest", func(p): _nest(p))
		for spot in [Vector3(-6.4, 0, -4.4), Vector3(5.2, 0, 5.6)]:
			_at(b, spot, spot.z * 0.3)
			_stamp(b, "hay", func(p): _hay(p))
		_at(b, Vector3(0, 0, -6.6))
		b.box(Vector3(0, 0.2, 0), Vector3(2.2, 0.22, 0.6), Color("8a6242"))
		b.box(Vector3(0, 0.3, 0), Vector3(2.0, 0.06, 0.42), Color("eec65a"))
		for i in 26:
			b.box(Vector3(rng.randf_range(-6, 6), 0.02, rng.randf_range(0.5, 12)), Vector3(0.34, 0.03, 0.05), Color("e6c25e"), Vector3(0, rng.randf() * 180.0, 0)))
	# บึงกบเหลือง: the lily pond, its little jetty, cat-tails.
	_camp(k, 2, "Frogs", func(b):
		_lily_pond(b, k, Vector3(-1.2, 0, -3.0), Vector2(5.2, 3.6), 9)
		_lily_pond(b, k, Vector3(4.6, 0, 3.8), Vector2(2.3, 1.7), 3)
		_at(b, Vector3(-1.4, 0, 0.6), 0.2)
		for i in 6:
			b.box(Vector3(0, 0.1, -0.44 * i), Vector3(1.3, 0.08, 0.38), Color("a87848") if i % 2 == 0 else Color("94683c"))
		for x in [-0.6, 0.6]:
			for z in [0.1, -2.3]:
				b.cyl(Vector3(x, 0.25, z), 0.08, 0.6, Color("6e4c32"), Vector3.ZERO, 6)
		for t in _round(k, 2, 13, 1.0, 0.0, TAU, 0.6):
			_on(b, t)
			_reed(b, 1.0 + 0.4 * sin(t.origin.x))
		for t in _round(k, 2, 1, 2.4, NORTH, NORTH, 1.0):
			_on(b, t)
			_frog(b, 1.25))
	# สวนเห็ดน้อย: fairy rings, two toadstool cottages, bunting.
	_camp(k, 3, "Mushrooms", func(b):
		for ring in [[Vector3(-3.4, 0, -2.6), 2.3, 9], [Vector3(4.2, 0, 3.0), 1.7, 7]]:
			_patch(b, ring[0] + Vector3(0, 0.02, 0), Vector2.ONE * (ring[1] + 0.4), Color("5d8a3c"))
			for i in 14:
				var d: float = 0.24 * sqrt(float(i)) * ring[1]
				_flower(b, ring[0] + Vector3(cos(i * 2.4) * d, 0, sin(i * 2.4) * d), 0.12, 0.34, PETALS[3] if i % 3 else PETALS[2])
			for i in ring[2]:
				var a: float = TAU * i / float(ring[2])
				_shroom(b, ring[0] + Vector3(cos(a), 0, sin(a)) * ring[1], 0.32 + 0.14 * (i % 3), 0.26 + 0.09 * (i % 3), [CAP_RED, Color("ef8f9f"), Color("e6a03c")][i % 3])
		var homes := _round(k, 3, 7, 2.3, -2.6, 0.4, 1.4)
		for i in homes.size():
			_on(b, homes[i])
			if i % 3 == 0:
				_shroom_house(b, 0.95, CAP_RED if i == 0 else Color("e08a3c"))
			else:
				_shroom(b, Vector3.ZERO, 1.7, 1.15, [CAP_RED, Color("e7788e")][i % 2])
				_shroom(b, Vector3(1.3, 0, 0.5), 0.8, 0.6, Color("e6a03c"))
				_shroom(b, Vector3(-1.1, 0, 0.7), 0.5, 0.42, Color("ef8f9f"))
		for t in _round(k, 3, 9, 1.1, 0.5, 3.4, 0.5):
			_on(b, t)
			_shroom(b, Vector3.ZERO, 0.75, 0.55, _pick(k, [CAP_RED, Color("e7788e"), Color("e6a03c")]))
			_shroom(b, Vector3(0.6, 0, 0.1), 0.4, 0.32, Color("ef8f9f"))
			_tuft(b, Vector3(-0.5, 0, 0), 0.5, LEAF))
	# ทุ่งกระบองเพชร: sunny sand, blooming cacti, painted pots, bunting.
	_camp(k, 4, "Cactus", func(b): _cactus_camp(b, k, 4, 1.0))
	# The outer four: a stream yard, a frog marsh, a toadstool wood, the tall cactus hill.
	_camp(k, 5, "BrookYard", func(b):
		_lily_pond(b, k, Vector3(4.0, 0, 3.2), Vector2(2.4, 1.7), 3)
		for t in _round(k, 5, 1, 2.6, 0.7, 0.7, 1.4):
			_on(b, t)
			_stamp(b, "coop", func(p): _coop(p))
		for t in _round(k, 5, 16, 1.3, PI * 0.75, TAU + 0.2, 1.0):
			_on(b, t)
			_stamp(b, "picket", func(p): _picket(p))
		for spot in [Vector3(-4.6, 0, 3.4), Vector3(2.0, 0, -6.4), Vector3(-5.4, 0, -3.6)]:
			_at(b, spot, spot.x)
			_stamp(b, "nest", func(p): _nest(p))
		_at(b, Vector3(-1.0, 0, 6.2), 0.4)
		_stamp(b, "hay", func(p): _hay(p)))
	_camp(k, 6, "Marsh", func(b):
		_lily_pond(b, k, Vector3(0.5, 0, 2.0), Vector2(5.4, 3.8), 10)
		for t in _round(k, 6, 15, 1.0, 0.0, TAU, 0.6):
			_on(b, t)
			_reed(b, 1.1)
		for t in _round(k, 6, 1, 2.2, 2.0, 2.0, 1.0):
			_on(b, t)
			_frog(b, 1.1))
	_camp(k, 7, "ToadstoolWood", func(b):
		var caps := [CAP_RED, Color("e08a3c"), Color("e7788e"), Color("8f6fd0")]
		var t := _round(k, 7, 15, 2.0, 0.0, TAU, 1.1)
		for i in t.size():
			_on(b, t[i])
			var north := t[i].origin.z < 0.0
			_shroom(b, Vector3.ZERO, 2.3 if north and i % 2 == 0 else 1.1, 1.3 if north and i % 2 == 0 else 0.8, caps[i % 4])
			_shroom(b, Vector3(1.1, 0, 0.4), 0.55, 0.45, caps[(i + 1) % 4])
			if i % 2 == 0:
				_shroom(b, Vector3(-1.0, 0, 0.7), 0.36, 0.3, caps[(i + 2) % 4]))
	_camp(k, 8, "CactusHill", func(b): _cactus_camp(b, k, 8, 1.35))


## A jelly: a wobbly dome with two eyes, a highlight and, for the big one, a crown.
static func _jelly(b: DecorKit.Brush, p: Vector3, s: float, c: Color, crown: bool) -> void:
	b.shape("dome", p, Vector3(2.0, 0.5, 2.0) * s, c.darkened(0.1), Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.shape("dome", p + Vector3(0, 0.12, 0) * s, Vector3(1.72, 1.35, 1.72) * s, c, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.shape("dome", p + Vector3(-0.3, 0.86, 0.38) * s, Vector3(0.44, 0.4, 0.3) * s, c.lightened(0.55), Vector3(40, -30, 0), false, SurfaceKit.KIND_NONE)
	for x in [-1.0, 1.0]:
		b.ball(p + Vector3(x * 0.32, 0.62, 0.72) * s, Vector3(0.24, 0.34, 0.16) * s, Color("33263a"))
		b.box(p + Vector3(x * 0.32 + 0.04, 0.7, 0.81) * s, Vector3(0.08, 0.1, 0.04) * s, Color.WHITE)
	if crown:
		b.cyl(p + Vector3(0, 1.45, 0) * s, 0.42 * s, 0.16 * s, Color("f0bc3c"), Vector3(6, 0, 6), 10)
		for i in 6:
			var a := TAU * i / 6.0
			b.crystal(p + Vector3(cos(a) * 0.38, 1.48, sin(a) * 0.38) * s, 0.09 * s, 0.4 * s, Color("f7cf58"))


static func _nest(b: DecorKit.Brush) -> void:
	b.ring(Vector3(0, 0.12, 0), 0.62, 0.3, Color("c79a4c"))
	b.ring(Vector3(0, 0.24, 0), 0.66, 0.16, Color("e0b862"), Vector3(4, 0, 3))
	b.cyl(Vector3(0, 0.08, 0), 0.55, 0.1, Color("a87f3c"))
	for i in 3:
		b.ball(Vector3(0.22 * cos(i * 2.1), 0.27, 0.22 * sin(i * 2.1)), Vector3(0.28, 0.38, 0.28), Color("fff1dc") if i != 1 else Color("f4cfa8"))


static func _hay(b: DecorKit.Brush) -> void:
	for spec in [[Vector3(0, 0.36, 0), 0.0], [Vector3(1.25, 0.36, 0.2), 14.0], [Vector3(0.6, 1.02, 0.1), 5.0]]:
		b.box(spec[0], Vector3(1.15, 0.7, 0.78), Color("e2b94f"), Vector3(0, spec[1], 0))
		for x in [-0.3, 0.3]:
			b.box(spec[0] + Vector3(x, 0, 0), Vector3(0.07, 0.73, 0.81), Color("b0572f"), Vector3(0, spec[1], 0))


## A little red coop on stilts with its ramp.
static func _coop(b: DecorKit.Brush) -> void:
	var red := Color("c1492f")
	for x in [-0.75, 0.75]:
		for z in [-0.5, 0.5]:
			b.box(Vector3(x, 0.35, z), Vector3(0.14, 0.7, 0.14), Color("7a5536"))
	b.box(Vector3(0, 1.1, 0), Vector3(1.8, 0.9, 1.3), red)
	for x in [-0.9, 0.9]:
		b.box(Vector3(x, 1.1, 0.64), Vector3(0.14, 0.94, 0.1), PICKET)
	b.box(Vector3(0, 0.68, 0.66), Vector3(1.9, 0.12, 0.1), PICKET)
	b.box(Vector3(-0.3, 1.05, 0.67), Vector3(0.52, 0.64, 0.05), Color("4b2c23"))
	b.box(Vector3(0.45, 1.18, 0.67), Vector3(0.4, 0.34, 0.05), Color("ffd98a"))
	b.box(Vector3(0.45, 1.18, 0.69), Vector3(0.05, 0.36, 0.05), PICKET)
	b.roof(Vector3(0, 1.88, 0), 2.4, 1.9, 0.75, Color("6b7f8f"), 0.7)
	b.box(Vector3(0, 2.26, 0), Vector3(1.75, 0.1, 0.14), PICKET)
	b.box(Vector3(-0.3, 0.38, 1.15), Vector3(0.5, 0.07, 1.25), Color("a87848"), Vector3(32, 0, 0))
	for i in 4:
		b.box(Vector3(-0.3, 0.64 - i * 0.17, 0.8 + i * 0.26), Vector3(0.52, 0.06, 0.06), PICKET)
	# A golden rooster on the ridge.
	b.box(Vector3(0.6, 2.5, 0), Vector3(0.05, 0.5, 0.05), Color("d9a441"))
	b.ball(Vector3(0.6, 2.82, 0), Vector3(0.4, 0.28, 0.14), Color("e8b23c"))
	b.leaf(Vector3(0.45, 2.84, 0), 0.2, 0.4, Color("d8402f"), Vector3(-60, -90, 0))
	b.crystal(Vector3(0.78, 2.9, 0), 0.08, 0.2, Color("d8402f"))


static func _lily_pond(b: DecorKit.Brush, k: DecorKit, p: Vector3, s: Vector2, pads: int) -> void:
	_at(b)
	_bank(b, k, p, s + Vector2(0.15, 0.15), 22 if s.x > 3.0 else 13, [Color("b7b3a6"), Color("9f9a8c"), Color("cfc7b4")])
	for i in pads:
		var a := i * 2.4
		var d := 0.78 * sqrt((i + 0.4) / pads)
		var q := p + Vector3(cos(a) * s.x * d, 0.06, sin(a) * s.y * d)
		var r := k.rng.randf_range(0.36, 0.7)
		b.cyl(q, r, 0.03, Color("4d9a48") if i % 2 == 0 else Color("6cb552"), Vector3.ZERO, 9)
		b.leaf(q + Vector3(0, 0.02, 0), r * 0.5, r, Color("2f8fa6"), Vector3(0, a * 57.0, 0))
		if i % 3 == 0:
			_lotus(b, q + Vector3(0.1, 0.03, 0), r * 0.95, Color("f58fb4") if i % 2 == 0 else Color("fff3f0"))


static func _lotus(b: DecorKit.Brush, p: Vector3, s: float, c: Color) -> void:
	for ring in 2:
		_petals(b, p, s * 0.5, s * (0.75 - 0.2 * ring), c.lightened(0.16 * ring), 6, -22.0 - 32.0 * ring, 30.0 * ring)
	b.box(p + Vector3(0, 0.14 * s, 0), Vector3(0.2, 0.2, 0.2) * s, Color("f7d24c"))


static func _reed(b: DecorKit.Brush, s: float) -> void:
	for i in 4:
		var x := -0.45 + 0.3 * i
		var h := (1.1 + 0.35 * ((i * 7) % 3)) * s
		b.cyl(Vector3(x, h * 0.5, 0.1 * (i % 2)), 0.03, h, Color("5f8f3e"), Vector3(3.0 * (i - 1.5), 0, -4.0 * (i - 1.5)), 4)
		b.cyl(Vector3(x + 0.035 * (i - 1.5) * s, h, 0.1 * (i % 2)), 0.085, 0.34 * s, Color("8a5430"), Vector3(0, 0, -4.0 * (i - 1.5)), 6)
	_tuft(b, Vector3(0, 0, 0.1), 1.0 * s, Color("6aa544"), 6)
	b.rock(Vector3(0.7, 0.1, 0.1), Vector3(0.6, 0.34, 0.5), Color("a8a496"))


## A stone frog on a round base, a fountain spirit of the pond.
static func _frog(b: DecorKit.Brush, s: float) -> void:
	var c := Color("d8b43c")
	b.cyl(Vector3(0, 0.2, 0) * s, 0.95 * s, 0.4 * s, Color("a8a496"), Vector3.ZERO, 10)
	b.cyl(Vector3(0, 0.42, 0) * s, 0.8 * s, 0.08 * s, Color("cfc7b4"), Vector3.ZERO, 10)
	b.ball(Vector3(0, 0.88, 0) * s, Vector3(1.25, 0.95, 1.1) * s, c)
	b.ball(Vector3(0, 0.8, 0.22) * s, Vector3(0.95, 0.7, 0.8) * s, Color("f4e2a4"))
	for x in [-1.0, 1.0]:
		b.ball(Vector3(x * 0.34, 1.36, 0.16) * s, Vector3(0.4, 0.4, 0.4) * s, c.lightened(0.08))
		b.ball(Vector3(x * 0.36, 1.38, 0.32) * s, Vector3(0.22, 0.26, 0.14) * s, Color("33263a"))
		b.ball(Vector3(x * 0.6, 0.6, 0.2) * s, Vector3(0.5, 0.4, 0.8) * s, c.darkened(0.08))
	b.box(Vector3(0, 1.0, 0.56) * s, Vector3(0.6, 0.04, 0.04) * s, Color("7a5a1c"))
	b.leaf(Vector3(0, 1.45, -0.3) * s, 0.9 * s, 1.3 * s, LEAF, Vector3(-14, 0, 0))


## A toadstool cottage: round door, lit window, chimney.
static func _shroom_house(b: DecorKit.Brush, s: float, cap: Color) -> void:
	var wall := Color("f0e2c6")
	b.cyl(Vector3(0, 0.1, 0) * s, 1.15 * s, 0.2 * s, Color("a8a08e"), Vector3.ZERO, 12)
	b.shape("taper", Vector3(0, 1.0, 0) * s, Vector3(2.3, 2.6, 2.3) * s, wall)
	b.cyl(Vector3(0, 1.32, 0) * s, 1.5 * s, 0.14 * s, Color("ead2a8"), Vector3.ZERO, 14)
	b.shape("dome", Vector3(0, 1.34, 0) * s, Vector3(3.4, 1.7, 3.4) * s, cap, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	for i in 9:
		var a := i * 2.4
		var e := 0.28 + 0.115 * i
		_dot(b, Vector3(0, 1.34, 0) * s, Vector3(1.7, 1.7, 1.7) * s, a, e, 0.27 * s, Color("fff4e0"))
	b.box(Vector3(-0.1, 0.62, 0.86) * s, Vector3(0.62, 0.9, 0.2) * s, Color("8a5430"), Vector3(-9, 0, 0))
	b.cyl(Vector3(-0.1, 1.04, 0.8) * s, 0.31 * s, 0.2 * s, Color("8a5430"), Vector3(81, 0, 0), 12)
	b.box(Vector3(0.1, 0.62, 0.98) * s, Vector3(0.08, 0.08, 0.08) * s, Color("f0bc3c"))
	b.box(Vector3(0.52, 0.86, 0.72) * s, Vector3(0.3, 0.3, 0.1) * s, Color("ffd98a"), Vector3(0, 32, 0))
	b.box(Vector3(-0.1, 0.1, 1.25) * s, Vector3(0.8, 0.12, 0.5) * s, Color("b7ad98"))
	b.cyl(Vector3(0.75, 2.75, -0.3) * s, 0.16 * s, 0.8 * s, Color("b0a690"), Vector3.ZERO, 6)
	b.cone(Vector3(0.75, 3.22, -0.3) * s, 0.28 * s, 0.24 * s, Color("8a5430"))


static func _cactus(b: DecorKit.Brush, s: float, bloom: Color) -> void:
	var c := Color("3f9a4c")
	b.cyl(Vector3(0, 0.75, 0) * s, 0.3 * s, 1.5 * s, c, Vector3.ZERO, 8)
	b.shape("dome", Vector3(0, 1.5, 0) * s, Vector3(0.6, 0.34, 0.6) * s, c.lightened(0.08))
	b.limb([Vector3(0.2, 0.7, 0) * s, Vector3(0.68, 0.76, 0) * s, Vector3(0.74, 1.3, 0) * s], 0.17 * s, 0.17 * s, c.darkened(0.06))
	b.limb([Vector3(-0.2, 0.95, 0) * s, Vector3(-0.6, 1.0, 0.05) * s, Vector3(-0.64, 1.42, 0.05) * s], 0.15 * s, 0.15 * s, c.lightened(0.05))
	for p in [Vector3(0, 1.84, 0), Vector3(0.74, 1.32, 0), Vector3(-0.64, 1.44, 0.05)]:
		_petals(b, p * s, 0.26 * s, 0.3 * s, bloom, 5, -28.0)
	for i in 4:
		b.box(Vector3(0.29 * cos(i * 1.57 + 0.7), 0.7, 0.29 * sin(i * 1.57 + 0.7)) * s, Vector3(0.04, 1.3, 0.04) * s, Color("e3efb4"))


static func _pot(b: DecorKit.Brush, p: Vector3, s: float, clay: Color, band: Color) -> void:
	b.shape("taper", p + Vector3(0, 0.36, 0) * s, Vector3(0.9, -0.72, 0.9) * s, clay, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.shape("dome", p + Vector3(0, 0.66, 0) * s, Vector3(0.98, 0.16, 0.98) * s, clay.lightened(0.1), Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.shape("dome", p + Vector3(0, 0.73, 0) * s, Vector3(0.7, 0.12, 0.7) * s, clay.darkened(0.45), Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.cyl(p + Vector3(0, 0.46, 0) * s, 0.42 * s, 0.12 * s, band, Vector3.ZERO, 10)


static func _cactus_camp(b: DecorKit.Brush, k: DecorKit, i: int, s: float) -> void:
	var r := float(k.data.camps[i].radius)
	_floor(b, Vector3(0.6, 0, 0.4), r * 0.72, [Color("c98a52"), Color("dcb273"), Color("e4c188")])
	for j in 30:
		var a := TAU * j / 30.0
		b.box(Vector3(0.6 + cos(a) * r * 0.67, 0.03, 0.4 + sin(a) * r * 0.67), Vector3(0.9, 0.05, 0.55), Color("e8c184") if j % 2 == 0 else Color("b9693c"), Vector3(0, 90.0 - rad_to_deg(a), 0))
	for j in 12:
		var a := TAU * j / 12.0
		b.leaf(Vector3(0.6 + cos(a) * 2.0, 0.07, 0.4 + sin(a) * 2.0), 0.7, 2.2, Color("e58a4c") if j % 2 == 0 else Color("4fb0a4"), Vector3(0, -rad_to_deg(a) + 90.0, 0))
	b.cyl(Vector3(0.6, 0.06, 0.4), 1.5, 0.05, Color("f0bc3c"), Vector3.ZERO, 18)
	var spots := _round(k, i, 13, 1.9, 0.1, TAU + 0.1, 0.9)
	for j in spots.size():
		_on(b, spots[j])
		if j % 3 == 1:
			_pot(b, Vector3.ZERO, 1.0, Color("c8643c"), Color("4fb0a4"))
			_cactus_ball(b, Vector3(0, 0.74, 0), 0.62, Color("f2c23c"))
			_pot(b, Vector3(0.95, 0, 0.3), 0.7, Color("e0a04c"), Color("c8643c"))
			_cactus_ball(b, Vector3(0.95, 0.52, 0.3), 0.42, Color("ef5f86"))
		else:
			_cactus(b, s * (1.25 if spots[j].origin.z < 0.0 else 0.85), [Color("ef5f86"), Color("f2c23c")][j % 2])
			b.rock(Vector3(0.9, 0.15, 0.4), Vector3(0.9, 0.55, 0.7), Color("c99a68"))
			_cactus_ball(b, Vector3(-0.9, 0.06, 0.4), 0.5, Color("ef5f86"))


static func _cactus_ball(b: DecorKit.Brush, p: Vector3, s: float, bloom: Color) -> void:
	b.ball(p + Vector3(0, 0.4, 0) * s, Vector3(1.1, 0.95, 1.1) * s, Color("4ca65a"))
	_petals(b, p + Vector3(0, 0.85, 0) * s, 0.5 * s, 0.55 * s, bloom, 5, -25.0)
	for i in 6:
		var a := TAU * i / 6.0
		b.box(p + Vector3(cos(a) * 0.53, 0.42, sin(a) * 0.53) * s, Vector3(0.07, 0.6, 0.07) * s, Color("e3efb4"))


## The mushroom king's court: a red-and-cream round, a guard of toadstools, his throne.
static func _mushroom_court(k: DecorKit) -> void:
	_court(k, "KingCourt", func(b):
		_floor(b, Vector3.ZERO, 9.2, [Color("b8a98c"), Color("cfc0a2")], 36)
		_slabs(b, 8.55, 40, Vector3(1.0, 0.075, 0.62), Color("d9584a"), Color("f0e4cb"))
		for i in 16:
			var a := TAU * i / 16.0
			b.leaf(Vector3(cos(a) * 3.1, 0.07, sin(a) * 3.1), 1.35, 3.9, Color("d9584a") if i % 2 == 0 else Color("f3e6cc"), Vector3(0, 90.0 - rad_to_deg(a), 0))
		b.cyl(Vector3(0, 0.05, 0), 3.2, 0.06, Color("f0e4cb"), Vector3.ZERO, 24)
		b.cyl(Vector3(0, 0.065, 0), 2.8, 0.06, Color("d9584a"), Vector3.ZERO, 24)
		for i in 7:
			var a := i * 2.4
			b.cyl(Vector3(cos(a) * 0.72 * sqrt(float(i)), 0.085, sin(a) * 0.72 * sqrt(float(i))), 0.5 - 0.03 * i, 0.05, Color("fff6e6"), Vector3.ZERO, 12)
		# The guard: tall toadstools round the back, small ones before the camera.
		var last := Vector3.ZERO
		for i in 9:
			var a := NORTH + (i - 4) * 0.42
			var p := Vector3(cos(a) * 10.9, 0, sin(a) * 10.9)
			if i != 4:
				_shroom(b, p, 2.6 + 0.5 * (i % 2), 1.35, CAP_RED if i % 2 == 0 else Color("e08a3c"))
				b.cyl(p + Vector3(0, 0.1, 0), 0.9, 0.2, Color("a8a08e"), Vector3.ZERO, 10)
			if last != Vector3.ZERO:
				_bunting(b, last, p + Vector3(0, 2.2, 0), 0.5, [PETALS[0], PETALS[2], Color.WHITE, PETALS[4]], 8, 0.5)
			last = p + Vector3(0, 2.2, 0)
		for i in 11:
			var a := 0.35 + (PI - 0.7) * i / 10.0
			_shroom(b, Vector3(cos(a) * 10.7, 0, sin(a) * 10.7), 0.95 if i % 2 == 0 else 0.6, 0.72 if i % 2 == 0 else 0.46, [Color("e7788e"), CAP_RED, Color("e08a3c")][i % 3])
		# The throne: a stump, a cushion, a cap for a canopy, a crown of gold.
		_at(b, Vector3(0, 0, -11.2), 0.0, 0.8)
		b.cyl(Vector3(0, 0.2, 0.3), 2.4, 0.4, Color("a8a08e"), Vector3.ZERO, 14)
		b.cyl(Vector3(0, 0.5, 0), 1.7, 0.3, Color("cfc0a2"), Vector3.ZERO, 14)
		b.cyl(Vector3(0, 1.0, 0), 0.95, 0.8, Color("8a6242"), Vector3.ZERO, 12)
		b.cyl(Vector3(0, 1.42, 0), 1.0, 0.18, Color("b8304a"), Vector3.ZERO, 12)
		for x in [-1.0, 1.0]:
			b.limb([Vector3(x * 0.9, 0.6, -0.4), Vector3(x * 1.35, 2.2, -0.7), Vector3(x * 0.8, 3.7, -0.8)], 0.3, 0.16, Color("ecdfc4"))
			_shroom(b, Vector3(x * 1.75, 0.4, 0.6), 0.9, 0.55, Color("e08a3c"))
		b.box(Vector3(0, 2.4, -0.75), Vector3(1.5, 2.2, 0.24), Color("ecdfc4"))
		b.box(Vector3(0, 2.4, -0.6), Vector3(1.1, 1.8, 0.1), Color("b8304a"))
		b.cyl(Vector3(0, 3.7, -0.7), 2.1, 0.2, Color("f3e6cc"), Vector3.ZERO, 14)
		b.shape("dome", Vector3(0, 3.75, -0.7), Vector3(4.8, 2.0, 4.6), CAP_RED, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
		_crown(b, Vector3(0, 5.6, -0.7), 0.9))


## The boss's court at its spot (30, 26): -z, where the grand things stand, looks north by
## east, so the camera sees them from the front; +z stays low.
static func _court(k: DecorKit, label: String, draw: Callable) -> void:
	k.site(label, Vector3(30, 0, 26), deg_to_rad(-25.0), draw, 72.0)
	k.claim(30, 26, 12.5)


static func _crown(b: DecorKit.Brush, p: Vector3, r: float) -> void:
	b.cyl(p + Vector3(0, 0.2 * r, 0), r, 0.5 * r, Color("e8b23c"), Vector3.ZERO, 12)
	b.ring(p, r, 0.16 * r, Color("f7cf58"))
	for i in 8:
		var a := TAU * i / 8.0
		b.crystal(p + Vector3(cos(a) * 0.92, 0.3, sin(a) * 0.92) * r, 0.2 * r, (1.1 if i % 2 == 0 else 0.75) * r, Color("f2c348"))
		if i % 2 == 0:
			b.box(p + Vector3(cos(a) * 1.0, 0.2, sin(a) * 1.0) * r, Vector3(0.22, 0.22, 0.22) * r, Color("d9304a"), Vector3(45, -rad_to_deg(a), 0))


## A long hill striped with rows of flowers running up it, faces the field with +z.
static func _striped_hill(b: DecorKit.Brush, p: Vector3, w: float, h: float, d: float, colors: Array, green: Color, rows := 9, slant := 0.0) -> void:
	var lanes := rows * 2 + 1
	for i in lanes:
		var x0 := -1.0 + 2.0 * i / lanes
		var x1 := -1.0 + 2.0 * (i + 1) / lanes
		var row := i % 2 == 1
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var idx := PackedInt32Array()
		for j in 9:
			for c in 3:
				var x := lerpf(x0, x1, c * 0.5)
				var half := sqrt(maxf(0.0, 1.0 - x * x))
				var z := lerpf(-half, half, j / 8.0)
				var y := pow(maxf(0.0, 1.0 - x * x - z * z), 0.75)
				v.append(p + Vector3(x * w + z * slant, y * h + (0.55 if row and c == 1 else 0.0) - 0.4, z * d))
				nn.append((Vector3(x * h / w * 1.6 + (c - 1) * (0.5 if row else 0.0), 1.0, z * h / d * 1.6)).normalized())
				if j > 0 and c > 0:
					var q := j * 3 + c
					idx.append_array([q - 4, q - 3, q - 1, q - 3, q, q - 1])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nn
		arr[Mesh.ARRAY_INDEX] = idx
		b.add(arr, Transform3D.IDENTITY, colors[(i / 2) % colors.size()] if row else green, false, Callable(), SurfaceKit.KIND_NONE)


## A smock mill about 1 unit high per `s`: stone foot, plank tower, gallery, red cap, sails.
static func _mill(b: DecorKit.Brush, s: float, turn: float, cap := CAP_RED, wall := Color("f0e4cc")) -> void:
	var wood := Color("7a5536")
	b.cyl(Vector3(0, 1.2, 0) * s, 3.5 * s, 2.4 * s, Color("a89c86"), Vector3.ZERO, 10)
	b.shape("taper", Vector3(0, 7.6, 0) * s, Vector3(6.6, 10.8, 6.6) * s, wall)
	for y in [2.5, 5.0, 8.6, 12.6]:
		b.cyl(Vector3(0, y, 0) * s, (3.35 - (y - 2.2) * 0.153) * s, 0.26 * s, wood, Vector3.ZERO, 6)
	b.cyl(Vector3(0, 5.0, 0) * s, 4.1 * s, 0.3 * s, Color("b98a58"), Vector3.ZERO, 12)
	for i in 12:
		var a := TAU * i / 12.0
		b.box(Vector3(cos(a) * 3.9, 5.6, sin(a) * 3.9) * s, Vector3(0.14, 1.1, 0.14) * s, PICKET)
	b.ring(Vector3(0, 6.1, 0) * s, 3.9 * s, 0.18 * s, PICKET)
	b.shape("dome", Vector3(0, 12.8, 0) * s, Vector3(4.6, 3.2, 4.8) * s, cap)
	b.cyl(Vector3(0, 12.9, 0) * s, 2.4 * s, 0.3 * s, wood, Vector3.ZERO, 12)
	b.crystal(Vector3(0, 15.8, 0) * s, 0.2 * s, 1.5 * s, Color("e8b23c"))
	b.box(Vector3(0, 1.4, 3.3) * s, Vector3(1.5, 2.6, 0.5) * s, wood)
	for p in [Vector3(0, 7.3, 2.3), Vector3(0, 10.2, 1.85)]:
		b.box(p * s, Vector3(0.9, 1.1, 0.5) * s, Color(1.0, 0.83, 0.45, 0.9), Vector3(-8, 0, 0), true)
		b.box((p + Vector3(0, 0, 0.24)) * s, Vector3(0.12, 1.2, 0.12) * s, wood, Vector3(-8, 0, 0))
	b.cyl(Vector3(0, 13.4, 2.6) * s, 0.42 * s, 1.6 * s, wood, Vector3(90, 0, 0), 8)
	for i in 4:
		var a := turn + PI * 0.5 * i
		var dir := Vector3(sin(a), cos(a), 0)
		var side := Vector3(cos(a), -sin(a), 0)
		var hub := Vector3(0, 13.4, 3.2)
		var rot := Vector3(0, 0, -rad_to_deg(a))
		b.box((hub + dir * 4.6) * s, Vector3(0.24, 9.2, 0.2) * s, wood, rot)
		b.box((hub + dir * 5.3 + side * 0.85) * s, Vector3(1.45, 7.2, 0.08) * s, Color("fff3dc") if i % 2 == 0 else Color("f3b0a0"), rot)
		b.box((hub + dir * 5.3 + side * 1.6) * s, Vector3(0.14, 7.4, 0.16) * s, wood, rot)
		for j in 5:
			b.box((hub + dir * (1.7 + j * 1.8) + side * 0.8) * s, Vector3(1.7, 0.12, 0.16) * s, wood, rot)


static func _rainbow(b: DecorKit.Brush, p: Vector3, r: float, w: float, alpha: float) -> void:
	var colors := [Color("ff5a5a"), Color("ffa03c"), Color("ffe04a"), Color("5fe07a"), Color("4aa8ff"), Color("a070ff")]
	for c in colors.size():
		var base: int = b._veil[0].size()
		var r0 := r - w * c
		for i in 25:
			var a := PI * i / 24.0
			var fade := smoothstep(0.0, 0.25, sin(a)) * alpha
			for e in 2:
				b._vert(b._veil, p + Vector3(cos(a) * (r0 - w * 1.15 * e), sin(a) * (r0 - w * 1.15 * e), 0), Color(colors[c], fade), Vector2(e, i / 24.0))
		for i in 24:
			var q := base + i * 2
			b._veil[2].append_array(PackedInt32Array([q, q + 1, q + 2, q + 2, q + 1, q + 3]))


static func _meadow_far(k: DecorKit) -> void:
	var rows := 9 if k.q > 0 else 5
	var warm := [Color("e8456c"), Color("f59a34"), Color("f7d23e"), Color("fff4ec"), Color("f07fb0")]
	var cool := [Color("6c7ff0"), Color("a865e0"), Color("f7f2ff"), Color("ef6fa6"), Color("5fb4f4")]
	var green := Color("5f9c44")
	k.site("NorthHills", Vector3.ZERO, 0.0, func(b):
		_on(b, _far(k, -1.05, 24.0))
		_striped_hill(b, Vector3.ZERO, 27, 9.0, 13, warm, green, rows, 4.0)
		_on(b, _far(k, -2.25, 27.0))
		_striped_hill(b, Vector3.ZERO, 24, 7.0, 12, cool, green.darkened(0.06), rows, -4.0)
		_on(b, _far(k, -1.62, 34.0))
		_striped_hill(b, Vector3.ZERO, 22, 11.0, 10, [warm[1], warm[2], warm[3]], green.lightened(0.05), rows, 0.0), 0.0)
	k.site("EastHills", Vector3.ZERO, 0.0, func(b):
		_on(b, _far(k, -0.18, 27.0))
		_striped_hill(b, Vector3.ZERO, 30, 8.5, 13, cool, green, rows, -5.0)
		_on(b, _far(k, 1.75, 24.0))
		_striped_hill(b, Vector3.ZERO, 26, 6.5, 12, warm, green, rows, 5.0)
		_on(b, _far(k, 2.75, 25.0))
		_striped_hill(b, Vector3.ZERO, 24, 7.5, 12, cool, green.darkened(0.05), rows, 3.0), 0.0)
	await k.pace()
	k.site("GreatMills", Vector3.ZERO, 0.0, func(b):
		var t := _far(k, -1.02, 22.0)
		t.origin.y = 7.6
		_on(b, t)
		_mill(b, 1.75, 0.5)
		t = _far(k, -0.2, 25.0)
		t.origin.y = 6.6
		t.basis = t.basis.rotated(Vector3.UP, 0.3)
		_on(b, t)
		_mill(b, 1.45, 0.2, Color("3f7fb8"))
		if k.q > 0:
			t = _far(k, 2.75, 24.0)
			t.origin.y = 5.6
			_on(b, t)
			_mill(b, 1.2, 0.9, Color("e08a3c")), 0.0)
	k.site("Rainbow", _far(k, -0.62, 38.0).origin, _far(k, -0.62, 38.0).basis.get_euler().y, func(b): _rainbow(b, Vector3(0, -8, 0), 58.0, 2.3, 0.3), 0.0)
	await k.pace()
	# The mushroom king's castle beyond his court.
	var c := _far(k, atan2(26.0, 30.0), 24.0)
	k.site("MushroomCastle", c.origin, c.basis.get_euler().y, func(b): _shroom_castle(b), 0.0)


static func _shroom_castle(b: DecorKit.Brush) -> void:
	var wall := Color("efe0c2")
	var stone := Color("b3a78f")
	b.shape("dome", Vector3(0, -1, -2), Vector3(44, 7, 26), Color("6aa24a"))
	for spec in [[Vector3(0, 4, -3), 24.0, 9.5, CAP_RED], [Vector3(-10.5, 3.5, -1), 15.0, 6.2, Color("e08a3c")], [Vector3(10.5, 3.5, -1), 17.0, 6.6, Color("e7788e")],
			[Vector3(-17, 1.5, 2), 9.5, 4.4, CAP_RED], [Vector3(17, 1.5, 2), 8.5, 4.2, Color("e08a3c")], [Vector3(4.5, 4, 3), 11.0, 3.6, Color("c65a9a")]]:
		var p: Vector3 = spec[0]
		var h: float = spec[1]
		var r: float = spec[2]
		b.shape("taper", p + Vector3(0, h * 0.5, 0), Vector3(r * 1.25, h * 1.15, r * 1.25), wall)
		b.cyl(p + Vector3(0, h * 0.86, 0), r * 0.94, r * 0.09, Color("f7ecd2"), Vector3.ZERO, 16)
		b.shape("dome", p + Vector3(0, h * 0.88, 0), Vector3(r * 2.0, r * 1.15, r * 2.0), spec[3], Vector3.ZERO, false, SurfaceKit.KIND_NONE)
		b.ring(p + Vector3(0, h * 0.5, 0), r * 0.5, r * 0.09, stone)
		for i in 9:
			var a := i * 2.4
			var e := 0.2 + 0.13 * i
			_dot(b, p + Vector3(0, h * 0.88, 0), Vector3(r, r * 1.15, r), a, e, r * 0.18, Color("fff4e0"))
		for y in [0.3, 0.62]:
			b.box(p + Vector3(0, h * y, r * (0.6 - 0.22 * y)), Vector3(r * 0.2, r * 0.32, r * 0.2), Color(1.0, 0.8, 0.4, 0.9), Vector3.ZERO, true)
			b.box(p + Vector3(0, h * y - r * 0.2, r * (0.6 - 0.22 * y)), Vector3(r * 0.3, r * 0.06, r * 0.3), stone)
	for x in [-1.0, 1.0]:
		b.box(Vector3(x * 9.0, 4.6, 5), Vector3(11.0, 5.0, 1.6), stone)
		for i in 5:
			b.box(Vector3(x * (4.4 + i * 2.3), 7.7, 5), Vector3(1.2, 1.2, 1.8), stone.lightened(0.1))
	b.box(Vector3(0, 5.4, 5), Vector3(6.6, 7.0, 2.2), wall)
	b.cyl(Vector3(0, 5.4, 6.0), 1.9, 0.5, Color(0.42, 0.26, 0.2), Vector3(90, 0, 0), 14)
	b.box(Vector3(0, 3.8, 6.0), Vector3(3.8, 3.4, 0.5), Color("6b4433"))
	b.roof(Vector3(0, 9.9, 5), 8.0, 3.6, 2.2, CAP_RED, 0.6)
	_crown(b, Vector3(0, 35.2, -3), 2.6)



# --- ป่าเงาม่วง: the enchanted violet night -------------------------------------

const BARK := Color("80606e")
const BARK_DARK := Color("604858")
const VIOLET := [Color("7d4fb8"), Color("9a5fcf"), Color("6840a0"), Color("b877dc")]
const SPIRIT := Color("62ecd8")
const EMBER := Color("ffb052")
const SLATE := Color("7f7a99")


static func _forest(k: DecorKit) -> void:
	var rng := k.rng
	_arches(k, "RootArch", [-55.0, -8.0, 14.0, 53.0], _root_arch)
	k.scatter("SpiritLamp", _spirit_lamp, _edge(k, -58.0, 60.0, 14.0, 3.5, 0.7, 2) + _side_edge(k, 11.0, 3.3, 0.7), [], 58.0)
	_bridge(k, Color("7a5a78"), BARK, Color("a99fca"), Color(SPIRIT, 0.7))
	var kerb: Array[Transform3D] = []
	for run in [-48.0, -35.0, -17.0, 4.5, 22.0, 36.0, 47.0]:
		kerb.append_array(_edge(k, run - 3.4, run + 3.5, 3.4, 4.0, 1.0, 0))
	_strip(k, "GlowBank", [func(b): _glow_bank(b, k)], kerb, 50.0)
	await k.pace()
	for bunch in 2:
		var at: Array[Transform3D] = []
		for p in k.spots(k.n(15), 1.9, 8.0, 71.0):
			at.append(k.put(p, rng.randf_range(0.9, 1.4)))
		k.scatter("Undergrowth%d" % bunch, func(b): _undergrowth(b, k, bunch), at, [], 46.0, 26.0)
	await k.pace()
	_forest_start(k)
	await k.pace()
	_forest_camps(k)
	await k.pace()
	_dragon_court(k)
	await k.pace()
	await _forest_far(k)


## Two old roots meeting over the trail, spirit lanterns swinging under them.
static func _root_arch(b: DecorKit.Brush) -> void:
	var lean := 0.5
	for s in [-1.0, 1.0]:
		b.limb([Vector3(s * 0.7, -0.2, s * 5.0), Vector3(0.1 * s, 1.0, s * 4.1), Vector3(lean * 0.3, 2.9, s * 3.7), Vector3(lean * 0.7, 4.3, s * 2.1), Vector3(lean, 4.8, s * -0.5), Vector3(lean * 0.6, 5.3, s * -1.9)], 0.5, 0.09, BARK)
		b.limb([Vector3(-s * 1.1, -0.1, s * 3.6), Vector3(-s * 0.3, 0.9, s * 4.0), Vector3(s * 0.25, 2.5, s * 3.9), Vector3(s * 0.4, 3.9, s * 2.7), Vector3(s * 0.7, 4.4, s * 1.0)], 0.3, 0.07, BARK_DARK)
		b.limb([Vector3(0, 3.0, s * 3.7), Vector3(0.5, 3.8, s * 4.5), Vector3(0.9, 4.9, s * 4.8)], 0.16, 0.03, BARK)
		_puff(b, Vector3(0.9, 5.1, s * 4.8), 0.95, VIOLET[0])
		_puff(b, Vector3(lean * 0.6 - 0.2, 5.2, s * 2.7), 0.7, VIOLET[1])
		_puff(b, Vector3(lean * 0.7, 5.5, s * -1.9), 0.55, VIOLET[3])
		_shroom(b, Vector3(0.7, 0, s * 4.3), 0.6, 0.42, Color(SPIRIT, 0.75), Color("d9cdf0"), Color("e8fffa"), true)
		_shroom(b, Vector3(-0.8, 0, s * 4.6), 0.4, 0.3, Color(SPIRIT, 0.75), Color("d9cdf0"), Color("e8fffa"), true)
	for i in 3:
		var z := -1.7 + 1.7 * i
		var y := 3.5 + 0.35 * (i % 2)
		b.box(Vector3(lean * 0.8, (y + 4.7) * 0.5, z), Vector3(0.03, 4.7 - y, 0.03), BARK_DARK)
		_hang_lamp(b, Vector3(lean * 0.8, y - 0.25, z), 1.0, EMBER if i == 1 else SPIRIT)


static func _hang_lamp(b: DecorKit.Brush, p: Vector3, s: float, light: Color) -> void:
	b.roof(p + Vector3(0, 0.3, 0) * s, 0.5 * s, 0.5 * s, 0.2 * s, BARK_DARK, 0.1)
	b.ball(p, Vector3(0.38, 0.46, 0.38) * s, Color(light, 0.7), true)
	b.cyl(p - Vector3(0, 0.24, 0) * s, 0.13 * s, 0.07 * s, BARK_DARK, Vector3.ZERO, 6)
	b.box(p - Vector3(0, 0.42, 0) * s, Vector3(0.04, 0.3, 0.04) * s, light.darkened(0.3))


static func _spirit_lamp(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.12, 0), 0.4, 0.24, SLATE.darkened(0.15), Vector3.ZERO, 6)
	b.shape("taper", Vector3(0, 0.75, 0), Vector3(0.5, 1.1, 0.5), SLATE)
	b.cyl(Vector3(0, 1.24, 0), 0.42, 0.14, SLATE.lightened(0.12), Vector3.ZERO, 6)
	b.crystal(Vector3(0, 1.28, 0), 0.2, 0.55, Color(SPIRIT, 0.7), Vector3.ZERO, true)
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		b.box(Vector3(cos(a) * 0.3, 1.52, sin(a) * 0.3), Vector3(0.09, 0.46, 0.09), SLATE)
	b.cone(Vector3(0, 1.96, 0), 0.56, 0.44, Color("6c5a94"))
	b.crystal(Vector3(0, 2.1, 0), 0.09, 0.34, Color("c9b8f0"))
	b.pool(Vector3(0, 0.06, 0), 2.2, SPIRIT, 0.2, 12)


## A mossy bank with toadstools that glow, for the trail's edges.
static func _glow_bank(b: DecorKit.Brush, k: DecorKit) -> void:
	b.shape("dome", Vector3(0, -0.04, 0), Vector3(2.9, 0.34, 1.2), Color("43586a"), Vector3.ZERO, false, SurfaceKit.KIND_EARTH)
	b.limb([Vector3(-1.7, 0.02, 0.3), Vector3(-0.7, 0.3, 0.16), Vector3(0.3, 0.16, 0.36), Vector3(1.6, 0.02, 0.1)], 0.16, 0.07, BARK, false, 5)
	for spec in [[-0.9, -0.12, 0.62, 0.4, SPIRIT], [-0.35, 0.05, 0.42, 0.28, SPIRIT], [0.55, -0.2, 0.75, 0.46, Color("f08ad8")], [1.05, 0.05, 0.38, 0.26, Color("f08ad8")]]:
		_shroom(b, Vector3(spec[0], 0.14, spec[1]), spec[2], spec[3], Color(spec[4], 0.8), Color("cfc3ea"), Color("f4fffd"), true)
	for x in [-1.25, 1.35]:
		_tuft(b, Vector3(x, 0.08, 0.2), 0.55, VIOLET[k.rng.randi() % 4], 5)


static func _undergrowth(b: DecorKit.Brush, k: DecorKit, bunch: int) -> void:
	var leaf: Color = [Color("4fa3a0"), Color("a35fd0")][bunch]
	# Curling ferns round a crystal or a stump.
	for i in 5:
		var a := TAU * i / 5.0
		var p := Vector3(cos(a) * 0.95, 0, sin(a) * 0.95)
		_petals(b, p, 0.34, 1.15, leaf, 3, -34.0, i * 20.0)
		_petals(b, p, 0.34, 1.05, leaf.darkened(0.16), 3, -46.0, i * 20.0 + 60.0)
	if bunch == 0:
		b.crystal(Vector3(0, -0.05, 0), 0.28, 1.25, Color("8f7be8"), Vector3(6, 0, 5))
		b.crystal(Vector3(0.35, -0.05, 0.1), 0.18, 0.75, Color(SPIRIT, 0.8), Vector3(4, 0, -22), true)
		b.crystal(Vector3(-0.3, -0.05, 0.15), 0.2, 0.85, Color("6f5fd0"), Vector3(12, 0, 20))
	else:
		b.cyl(Vector3(0, 0.26, 0), 0.5, 0.52, BARK, Vector3.ZERO, 9)
		b.cyl(Vector3(0, 0.53, 0), 0.42, 0.04, Color("b79ac0"), Vector3.ZERO, 9)
		_shroom(b, Vector3(0.45, 0, 0.35), 0.55, 0.36, Color("f08ad8"), Color("cfc3ea"), Color("f4fffd"), true)
		_shroom(b, Vector3(-0.1, 0.5, 0), 0.4, 0.3, Color("f08ad8"), Color("cfc3ea"), Color("f4fffd"), true)
	for i in 7:
		var a := i * 2.4
		_flower(b, Vector3(cos(a) * (1.3 + 0.1 * i), 0, sin(a) * (1.3 + 0.1 * i)), k.rng.randf_range(0.2, 0.4), 0.36, Color("cdb6ff") if i % 2 == 0 else Color("7fe0ea"), Color("fff0a8"), 5)


static func _rune_ring(b: DecorKit.Brush, p: Vector3, r: float, light: Color, marks := 12) -> void:
	b.ring(p + Vector3(0, 0.03, 0), r, 0.09, light, Vector3.ZERO, true)
	b.ring(p + Vector3(0, 0.03, 0), r * 0.8, 0.05, light, Vector3.ZERO, true)
	for i in marks:
		var a := TAU * i / marks
		var q := p + Vector3(cos(a) * r * 0.9, 0.03, sin(a) * r * 0.9)
		b.box(q, Vector3(0.1, 0.04, r * 0.11), light, Vector3(0, 90.0 - rad_to_deg(a) + (30.0 if i % 2 == 0 else -30.0), 0), true)
		if i % 3 == 0:
			b.box(q, Vector3(r * 0.1, 0.04, 0.09), light, Vector3(0, 90.0 - rad_to_deg(a), 0), true)


static func _forest_start(k: DecorKit) -> void:
	k.claim(-66, 0, 8.6)
	k.claim(66, 0, 8.6)
	for x in [-66.0, 66.0]:
		k.site("MoonRing%d" % int(x), Vector3(x, 0, 0), 0.0, func(b):
			_slabs(b, 5.4, 26, Vector3(1.15, 0.05, 0.62), Color("8d86ab"), Color("6f6890"))
			_rune_ring(b, Vector3.ZERO, 4.7, Color(0.38, 0.75, 0.74, 0.8))
			for i in 10:
				var a := TAU * (i + 0.5) / 10.0
				if absf(sin(a)) < 0.45 or (sin(a) < 0.0 and x * cos(a) < 0.0):
					continue
				_at(b, Vector3(cos(a) * 6.8, 0, sin(a) * 6.8), -a - PI * 0.5, 0.95)
				_glow_bank(b, k)
			var out := signf(x)
			for s in [-1.0, 1.0]:
				_at(b, Vector3(out * 3.4, 0, s * 2.7))
				b.limb([Vector3(out * 0.4, -0.1, s * 0.6), Vector3(0, 1.0, s * 0.1), Vector3(-out * 0.2, 2.2, s * 0.2), Vector3(-out * 0.6, 3.0, -s * 0.5)], 0.3, 0.06, BARK)
				b.limb([Vector3(-out * 0.1, 1.7, s * 0.2), Vector3(out * 0.3, 2.5, s * 0.6)], 0.12, 0.03, BARK)
				_hang_lamp(b, Vector3(-out * 0.6, 2.55, -s * 0.5), 0.85, SPIRIT)
				_puff(b, Vector3(out * 0.1, 3.1, s * 0.3), 0.8, VIOLET[1]), 62.0)


## Sharpened stakes lashed side by side, leaning out.
static func _palisade(b: DecorKit.Brush) -> void:
	var wood := Color("7d5a4a")
	for i in 6:
		var x := -1.2 + 0.48 * i
		var h := 1.7 + 0.28 * ((i * 5) % 3)
		b.cyl(Vector3(x, h * 0.5, -0.1), 0.2, h, wood.darkened(0.09 * (i % 3)), Vector3(-7, 0, 0), 6)
		b.cone(Vector3(x, h + 0.2, -0.1 - h * 0.06), 0.2, 0.46, Color("d9b48a"), Vector3(-7, 0, 0))
	for y in [0.55, 1.25]:
		b.box(Vector3(0, y, 0.08 - y * 0.12), Vector3(2.9, 0.14, 0.12), Color("4c3432"), Vector3(-7, 0, 2))


## A hide tent, open in front.
static func _hide_tent(b: DecorKit.Brush, hide: Color, patch: Color) -> void:
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * 0.82, 1.05, 0), Vector3(0.1, 2.7, 2.3), hide.darkened(0.08 if s > 0 else 0.0), Vector3(0, 0, s * 37.0))
		b.box(Vector3(s * 0.95, 0.95, 0.4), Vector3(0.1, 0.8, 0.7), patch, Vector3(0, 0, s * 37.0))
		for z in [-1.15, 1.18]:
			b.cyl(Vector3(s * 0.76, 1.2, z), 0.07, 3.1, Color("5a3b2a"), Vector3(0, 0, s * 37.0), 6)
	b.box(Vector3(0, 0.85, -1.0), Vector3(1.6, 1.7, 0.08), hide.darkened(0.3))
	b.cyl(Vector3(0, 2.1, 0), 0.06, 2.8, Color("5a3b2a"), Vector3(90, 0, 0), 6)
	b.box(Vector3(0, 0.05, 0.6), Vector3(1.3, 0.05, 2.0), Color("a8604c"))


## Bones and skulls stacked on a post.
static func _totem(b: DecorKit.Brush, h: float, wood: Color, bone: Color, eyes: Color, band: Color) -> void:
	b.cyl(Vector3(0, 0.12, 0), 0.5, 0.24, wood.darkened(0.2), Vector3.ZERO, 8)
	b.cyl(Vector3(0, h * 0.5, 0), 0.2, h, wood, Vector3.ZERO, 8)
	for i in 3:
		b.cyl(Vector3(0, h * (0.2 + 0.24 * i), 0), 0.26, 0.12, band if i % 2 == 0 else bone, Vector3.ZERO, 8)
	b.limb([Vector3(-0.75, h * 0.62, 0), Vector3(0, h * 0.55, 0.1), Vector3(0.75, h * 0.62, 0)], 0.09, 0.05, bone, false, 5)
	_skull(b, Vector3(0, h - 0.15, 0.05), 0.85, 0.0, bone, Color("8a6a5c"), eyes)
	for x in [-0.6, 0.6]:
		b.leaf(Vector3(x, h * 0.6, 0.02), 0.22, 0.6, band, Vector3(80, 0, 0))


## Wax cells side by side in a standing comb; some hold glowing honey.
static func _comb(b: DecorKit.Brush, wax: Color, honey: Color, s := 1.0) -> void:
	for row in 4:
		for col in 4 - row % 2:
			if row == 3 and col != 1:
				continue
			var p := Vector3((col - 1.5 + 0.5 * (row % 2)) * 0.78, 0.45 + row * 0.67, 0) * s
			b.cyl(p, 0.44 * s, 0.42 * s, wax.darkened(0.08 * ((row + col) % 3)), Vector3(90, 0, 0), 6)
			if (row * 3 + col) % 3 == 1:
				b.cyl(p + Vector3(0, 0, 0.12) * s, 0.3 * s, 0.24 * s, wax.darkened(0.55), Vector3(90, 0, 0), 6)
			else:
				b.crystal(p + Vector3(0, 0, 0.05) * s, 0.31 * s, 0.26 * s, honey, Vector3(90, 0, 0), true)


static func _torii(b: DecorKit.Brush, w: float, h: float, red: Color, dark: Color) -> void:
	for x in [-1.0, 1.0]:
		b.cyl(Vector3(x * w * 0.5, 0.15, 0), 0.32, 0.3, dark, Vector3.ZERO, 8)
		b.cyl(Vector3(x * w * 0.5, h * 0.5, 0), 0.17, h, red, Vector3(0, 0, x * 2.0), 8)
	b.box(Vector3(0, h * 0.78, 0), Vector3(w * 1.12, 0.2, 0.18), red)
	b.box(Vector3(0, h * 0.98, 0), Vector3(w * 1.24, 0.22, 0.32), red.darkened(0.08))
	b.box(Vector3(0, h * 0.98 + 0.17, 0), Vector3(w * 1.38, 0.14, 0.46), dark)
	for x in [-1.0, 1.0]:
		b.box(Vector3(x * w * 0.7, h * 0.98 + 0.24, 0), Vector3(0.5, 0.14, 0.46), dark, Vector3(0, 0, x * 16.0))
	b.box(Vector3(0, h * 0.88, 0), Vector3(0.36, h * 0.18, 0.2), Color("d9b04c"))
	b.limb([Vector3(-w * 0.46, h * 0.74, 0.14), Vector3(0, h * 0.64, 0.18), Vector3(w * 0.46, h * 0.74, 0.14)], 0.09, 0.09, Color("e6dcc0"), false, 5)
	for i in 3:
		b.leaf(Vector3((i - 1) * w * 0.24, h * 0.67, 0.2), 0.3, 0.5, Color("fff6e0"), Vector3(86, 0, 0))


static func _bamboo(b: DecorKit.Brush, s: float, color: Color) -> void:
	for i in 4:
		var x := (i - 1.5) * 0.36
		var h := (2.0 + 0.5 * ((i * 3) % 4)) * s
		b.limb([Vector3(x, 0, 0.16 * (i % 2)), Vector3(x * 1.2, h * 0.5, 0.16 * (i % 2)), Vector3(x * 1.7, h, 0.2)], 0.085, 0.05, color.darkened(0.08 * (i % 2)), false, 5)
		for y in [0.3, 0.6]:
			b.cyl(Vector3(x * (1.0 + 0.5 * y), h * y, 0.16 * (i % 2)), 0.1, 0.05, color.lightened(0.25), Vector3.ZERO, 6)
		for j in 4:
			b.leaf(Vector3(x * 1.6, h * (0.72 + 0.09 * j), 0.18), 0.22, 0.75, color.lightened(0.1 * (j % 2)), Vector3(18, i * 50.0 + 95.0 * j, 0))


## A straw practice dummy with a painted ring.
static func _dummy(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.8, 0), 0.08, 1.6, BARK, Vector3.ZERO, 6)
	b.cyl(Vector3(0, 1.15, 0), 0.3, 0.85, Color("d0b070"), Vector3.ZERO, 8)
	b.cyl(Vector3(0, 1.2, 0), 0.07, 1.4, Color("b8935a"), Vector3(0, 0, 90), 6)
	b.ball(Vector3(0, 1.75, 0), Vector3(0.44, 0.46, 0.44), Color("d9bd80"))
	b.box(Vector3(0, 1.78, 0.02), Vector3(0.47, 0.12, 0.46), Color("a8324a"))
	b.cyl(Vector3(0, 1.15, 0.28), 0.2, 0.06, Color("f4ecd8"), Vector3(90, 0, 0), 12)
	b.cyl(Vector3(0, 1.15, 0.31), 0.1, 0.06, Color("a8324a"), Vector3(90, 0, 0), 10)


static func _tomb(b: DecorKit.Brush, s: float, lean: float, stone: Color, light: Color) -> void:
	b.box(Vector3(0, 0.1, 0) * s, Vector3(1.15, 0.2, 0.62) * s, stone.darkened(0.2))
	b.box(Vector3(0, 0.62, 0) * s, Vector3(0.82, 0.9, 0.26) * s, stone, Vector3(lean, 0, lean * 0.6))
	b.cyl(Vector3(-0.0, 1.06, 0.0) * s, 0.41 * s, 0.255 * s, stone, Vector3(90 + lean, 0, 0), 14)
	b.box(Vector3(0, 0.82, 0.15) * s, Vector3(0.09, 0.5, 0.05) * s, light, Vector3(lean, 0, 0), true)
	b.box(Vector3(0, 0.92, 0.15) * s, Vector3(0.32, 0.09, 0.05) * s, light, Vector3(lean, 0, 0), true)
	_tuft(b, Vector3(0.55, 0, 0.3) * s, 0.45 * s, VIOLET[1], 4)


## A flame that floats: a spirit.
static func _wisp(b: DecorKit.Brush, p: Vector3, s: float, c: Color) -> void:
	b.crystal(p, 0.17 * s, 0.75 * s, Color(c, 0.45), Vector3(0, 0, 6), true)
	b.crystal(p + Vector3(0.02, 0.02, 0.1) * s, 0.09 * s, 0.4 * s, Color(0.94, 1.0, 1.0, 0.6), Vector3.ZERO, true)
	b.pool(Vector3(p.x, 0.07, p.z), 1.5 * s, c, 0.24, 10)


## A bare, clawing tree with a few leaves and a lamp.
static func _claw_tree(b: DecorKit.Brush, s: float, leaves: Color, lamp: Color) -> void:
	b.limb([Vector3(0, -0.1, 0) * s, Vector3(0.15, 1.0, 0) * s, Vector3(-0.15, 2.1, 0.1) * s, Vector3(0.35, 3.2, 0.2) * s, Vector3(1.1, 3.9, 0.3) * s], 0.36 * s, 0.05 * s, BARK_DARK)
	b.limb([Vector3(0, 1.7, 0) * s, Vector3(-0.8, 2.5, 0.2) * s, Vector3(-1.5, 2.7, 0.5) * s], 0.17 * s, 0.03 * s, BARK_DARK, false, 5)
	b.limb([Vector3(-0.05, 2.4, 0.1) * s, Vector3(-0.4, 3.3, -0.2) * s, Vector3(-0.2, 4.1, -0.3) * s], 0.13 * s, 0.03 * s, BARK_DARK, false, 5)
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		b.limb([Vector3(cos(a) * 0.95, -0.05, sin(a) * 0.95) * s, Vector3(0, 0.45, 0) * s], 0.05 * s, 0.24 * s, BARK_DARK, false, 5)
	for i in 3:
		_puff(b, ([Vector3(1.1, 4.0, 0.3), Vector3(-1.5, 2.95, 0.4), Vector3(-0.2, 4.2, -0.3)][i] as Vector3) * s, (0.75 - 0.1 * i) * s, leaves.lightened(0.05 * i))
	b.box(Vector3(-1.45, 2.45, 0.48) * s, Vector3(0.03, 0.5, 0.03) * s, BARK)
	_hang_lamp(b, Vector3(-1.45, 2.0, 0.48) * s, 0.9 * s, lamp)


static func _forest_camps(k: DecorKit) -> void:
	var bone := Color("ded3e0")
	# ค่ายออร์คป่า and ค่ายออร์คชายป่า: stakes, hide tents, a cooking fire, totems.
	for i in [0, 5]:
		_camp(k, i, "Orcs%d" % i, func(b):
			for t in _round(k, i, 15, 1.7, 0.15, TAU + 0.15, 1.2):
				_on(b, t)
				if int(absf(t.origin.x * 7.0)) % 4 > 0:
					_stamp(b, "palisade", func(p): _palisade(p))
				else:
					_totem(b, 2.1, Color("7d5a4a"), bone, Color(1.0, 0.5, 0.25, 0.7), Color("b8433c"))
			for t in _round(k, i, 3, -1.3, NORTH - 0.75, NORTH + 0.75, 0.2):
				_on(b, t)
				_hide_tent(b, Color("a8785a") if i == 0 else Color("8a6a72"), Color("c99a70"))
			_at(b, Vector3(2.4, 0, 1.4))
			b.cyl(Vector3(0, 0.02, 0), 1.7, 0.04, Color("4a4058"), Vector3.ZERO, 14)
			_fire(b, Vector3.ZERO, 1.0, Color("ff8a3c"), Color("ffd86a"))
			b.pool(Vector3(0, 0.08, 0), 3.4, Color("ff9a4a"), 0.3)
			for s in [-1.0, 1.0]:
				b.cyl(Vector3(s * 1.7, 0.2, s * 0.7), 0.2, 1.4, Color("7d5a4a"), Vector3(90, 60, 0), 8)
			_at(b, Vector3(-5.8, 0, 4.4))
			_banner(b, Vector3.ZERO, 2.6, 0.9, Color("a8323c"), Color("e8c060")))
	# รังผึ้งพิษ and โพรงผึ้งเงา: standing combs, honey pools, a hive on a crooked branch.
	for i in [1, 6]:
		var honey := Color(0.98, 0.72, 0.2, 0.75) if i == 1 else Color(0.72, 0.9, 0.3, 0.75)
		_camp(k, i, "Hive%d" % i, func(b):
			for p in [Vector3(-3.4, 0, -2.4), Vector3(3.6, 0, 3.0)]:
				for c in 7:
					var a := TAU * c / 6.0
					var q: Vector3 = p + (Vector3(cos(a), 0, sin(a)) * 1.62 if c < 6 else Vector3.ZERO)
					b.cyl(q + Vector3(0, 0.03, 0), 0.92, 0.06, Color("c48a3c"), Vector3(0, 30, 0), 6)
					b.cyl(q + Vector3(0, 0.045, 0), 0.76, 0.06, Color("f0b83c") if c % 3 else Color("d8842a"), Vector3(0, 30, 0), 6)
			var t := _round(k, i, 13, 1.7, -0.2, TAU - 0.2, 1.1)
			for j in t.size():
				_on(b, t[j])
				var north := t[j].origin.z < 0.0
				if j % 3 == 0:
					_comb(b, Color("d9a04c"), honey, 0.95 if north else 0.6)
				elif j % 3 == 1:
					_pot(b, Vector3.ZERO, 1.0, Color("a8643c"), Color("f0b83c"))
					b.cyl(Vector3(0, 0.76, 0), 0.4, 0.06, Color("f7c84a"), Vector3.ZERO, 10)
					_pot(b, Vector3(0.9, 0, 0.3), 0.65, Color("8a5470"), Color("f0b83c"))
				else:
					_undergrowth_tuft(b, 1.0)
			for t2 in _round(k, i, 1, 2.6, NORTH, NORTH, 1.2):
				_on(b, t2)
				b.limb([Vector3(-1.6, -0.1, 0), Vector3(-1.3, 1.5, 0), Vector3(-0.5, 2.9, 0.1), Vector3(0.7, 3.2, 0.5), Vector3(1.5, 2.9, 0.7)], 0.38, 0.08, BARK)
				for j in 4:
					b.ball(Vector3(0.75, 2.45 - 0.42 * j, 0.5), Vector3(1.0 + 0.4 * sin(j * 1.1 + 0.4), 0.52, 1.0 + 0.4 * sin(j * 1.1 + 0.4)), Color("e0a544").darkened(0.08 * (j % 2)))
				b.ball(Vector3(0.75, 1.7, 1.12), Vector3(0.36, 0.36, 0.2), Color("4a2c30"))
				_puff(b, Vector3(-0.6, 3.4, 0), 1.0, VIOLET[0])
				_puff(b, Vector3(1.2, 3.3, 0.5), 0.7, VIOLET[1]))
	# ลานกะโหลก: skull totems round a bone sigil, braziers of cold fire.
	_camp(k, 2, "Skulls", func(b):
		b.cyl(Vector3(0, 0.015, 0), 4.3, 0.03, Color("574a70"), Vector3.ZERO, 26)
		for j in 12:
			_bone(b, Vector3(cos(TAU * j / 12.0) * 3.9, 0, sin(TAU * j / 12.0) * 3.9), 1.35, 90.0 - 30.0 * j + 90.0, bone)
		_rune_ring(b, Vector3.ZERO, 2.7, Color(0.78, 0.42, 0.95, 0.7), 9)
		var t := _round(k, 2, 12, 1.7, -0.25, TAU - 0.25, 1.0)
		for j in t.size():
			_on(b, t[j])
			if j % 3 == 0:
				_totem(b, 2.3 if t[j].origin.z < 0.0 else 1.5, BARK, bone, Color(0.8, 0.45, 1.0, 0.7), Color("8f4fc0"))
			elif j % 3 == 1:
				_skull(b, Vector3(0, -0.1, 0), 1.9, 0.0, bone, Color("8a6a7c"))
				_bone(b, Vector3(1.4, 0, 0.6), 1.2, 40.0, bone)
			else:
				_brazier(b, SLATE, Color("b45cf0"), Color("ecc8ff")))
	# ซอกเงานินจา and ลานฝึกนินจาร้าง: shrine gates, bamboo, dummies, a throwing-star floor.
	for i in [3, 7]:
		var red := Color("b83a48") if i == 3 else Color("80506a")
		_camp(k, i, "Ninja%d" % i, func(b):
			_slabs(b, 3.4, 22, Vector3(0.9, 0.05, 0.5), Color("8d86ab"), Color("5c5478"))
			for j in 4:
				b.leaf(Vector3(0, 0.05, 0), 1.7, 2.7, Color("4a4068"), Vector3(0, 90.0 * j + 20.0, 0))
				b.leaf(Vector3(0, 0.07, 0), 0.8, 1.9, Color("b9b0d8"), Vector3(0, 90.0 * j + 20.0, 0))
			b.cyl(Vector3(0, 0.1, 0), 0.5, 0.08, red, Vector3.ZERO, 14)
			for t in _round(k, i, 3, 2.0, NORTH - 0.62, NORTH + 0.62, 1.6):
				_on(b, t)
				_torii(b, 3.0, 2.9, red, Color("3c3050"))
			var t2 := _round(k, i, 11, 1.4, -0.2, PI + 0.6, 0.9)
			for j in t2.size():
				_on(b, t2[j])
				if j % 3 == 0:
					_stamp(b, "dummy", func(p): _dummy(p))
				elif j % 3 == 1:
					_bamboo(b, 0.75 if t2[j].origin.z > 3.0 else 1.1, Color("5fae86"))
				else:
					_spirit_lamp(b)
			for x in [-1.0, 1.0]:
				_at(b, Vector3(x * 4.6, 0, -5.2))
				_banner(b, Vector3.ZERO, 2.7, 0.7, Color("54467a"), red))
	# ทุ่งวิญญาณ and สุสานวิญญาณลึก: crooked graves, wisps, clawing trees.
	for i in [4, 8]:
		_camp(k, i, "Ghosts%d" % i, func(b):
			_rune_ring(b, Vector3(0.4, 0, 0.6), 3.4, Color(0.42, 0.72, 0.86, 0.6))
			for j in 5:
				var a := j * 1.26 + 0.5
				_wisp(b, Vector3(cos(a) * 5.6, 0.7 + 0.25 * (j % 2), sin(a) * 5.6), 1.8, Color("6fd8f4") if j % 2 == 0 else Color("b08cf8"))
			var t := _round(k, i, 17, 1.5, 0.0, TAU, 0.8)
			for j in t.size():
				_on(b, t[j])
				if j % 4 == 2 and t[j].origin.z < 0.0:
					_claw_tree(b, 0.95, VIOLET[j % 4], SPIRIT)
				elif j % 4 == 3:
					_stamp(b, "iron", func(p): _iron_fence(p))
				else:
					_tomb(b, 1.1 + 0.25 * (j % 2), -8.0 + 5.0 * (j % 4), SLATE.lightened(0.05 * (j % 3)), Color(0.5, 0.86, 0.9, 0.7)))


static func _undergrowth_tuft(b: DecorKit.Brush, s: float) -> void:
	for j in 8:
		b.leaf(Vector3.ZERO, 0.4 * s, (1.35 - 0.2 * (j % 2)) * s, (VIOLET[1] if j % 3 else Color("4fa3a0")).darkened(0.07 * (j % 3)), Vector3(-36 - 12 * (j % 2), 45.0 * j, 0))
	_shroom(b, Vector3(0.7, 0, 0.3) * s, 0.55 * s, 0.38 * s, Color(SPIRIT, 0.8), Color("cfc3ea"), Color("f4fffd"), true)


static func _iron_fence(b: DecorKit.Brush) -> void:
	var iron := Color("4a4468")
	for y in [0.3, 0.95]:
		b.box(Vector3(0, y, 0), Vector3(2.4, 0.07, 0.07), iron)
	for i in 6:
		var x := -1.1 + 0.44 * i
		b.box(Vector3(x, 0.62, 0), Vector3(0.07, 1.2, 0.07), iron)
		b.crystal(Vector3(x, 1.2, 0), 0.08, 0.24, Color("a99fca"))


static func _brazier(b: DecorKit.Brush, stone: Color, flame: Color, core: Color) -> void:
	b.cyl(Vector3(0, 0.1, 0), 0.5, 0.2, stone.darkened(0.15), Vector3.ZERO, 8)
	b.shape("taper", Vector3(0, 0.6, 0), Vector3(0.5, 0.9, 0.5), stone)
	b.shape("dome", Vector3(0, 1.36, 0), Vector3(1.2, -0.45, 1.2), stone.lightened(0.1))
	b.ring(Vector3(0, 1.36, 0), 0.58, 0.1, stone.lightened(0.22))
	b.crystal(Vector3(0, 1.3, 0), 0.32, 0.95, Color(flame, 0.5), Vector3(0, 0, 4), true)
	b.crystal(Vector3(0.1, 1.3, 0.12), 0.17, 0.6, Color(core, 0.5), Vector3(0, 0, -8), true)
	b.pool(Vector3(0, 0.07, 0), 2.3, flame, 0.22, 12)


## The fire dragon's court: a charred round with ember veins, his nest and a skull of stone.
static func _dragon_court(k: DecorKit) -> void:
	var char_stone := Color("51466a")
	_court(k, "DragonCourt", func(b):
		_floor(b, Vector3.ZERO, 9.2, [Color("3e3846"), Color("56505f"), Color("37313d")], 32)
		_slabs(b, 8.5, 32, Vector3(1.3, 0.08, 0.7), Color("a39bb4"), Color("5d5568"))
		for i in 8:
			var a := TAU * i / 8.0 + 0.2
			var d := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-d.z, 0, d.x)
			var pts: Array = [d * 1.6, d * 3.2 + side * 0.5, d * 4.6 - side * 0.35, d * 6.4 + side * 0.3]
			for j in 3:
				var from: Vector3 = pts[j]
				var to: Vector3 = pts[j + 1]
				b.box((from + to) * 0.5 + Vector3(0, 0.075, 0), Vector3(0.22 - 0.05 * j, 0.03, from.distance_to(to) + 0.1), Color(1.0, 0.5, 0.2, 0.55), Vector3(0, rad_to_deg(atan2(to.x - from.x, to.z - from.z)), 0), true)
		b.ring(Vector3(0, 0.08, 0), 1.6, 0.2, Color(1.0, 0.62, 0.26, 0.55), Vector3.ZERO, true)
		for i in 6:
			var a := TAU * i / 6.0
			b.leaf(Vector3(cos(a) * 0.3, 0.08, sin(a) * 0.3), 0.62, 1.15, Color(1.0, 0.72, 0.34, 0.6), Vector3(0, 90.0 - rad_to_deg(a), 0), true)
		b.pool(Vector3(0, 0.12, 0), 5.5, Color("ff8a4a"), 0.16)
		# Claw stones, tall behind, stumps before the camera.
		for i in 16:
			var a := TAU * i / 16.0
			var z := sin(a)
			if absf(a + PI * 0.5 - TAU) < 0.45 or absf(a - PI * 0.5) < 0.3:
				continue
			var h := 3.6 if z < -0.3 else (1.0 if z > 0.2 else 1.8)
			_at(b, Vector3(cos(a) * 11.0, 0, sin(a) * 11.0), -a - PI * 0.5)
			b.limb([Vector3(0, -0.2, -0.2), Vector3(0, h * 0.4, -0.5), Vector3(0, h * 0.8, -0.2), Vector3(0, h * 1.1, 0.55)], 0.62, 0.08, char_stone, false, 6, SurfaceKit.KIND_STONE)
			b.rock(Vector3(0.7, 0.2, 0.1), Vector3(1.1, 0.7, 0.9), char_stone.lightened(0.08))
			if i % 2 == 0:
				b.crystal(Vector3(-0.6, 0, 0.3), 0.24, 0.9, Color(1.0, 0.56, 0.24, 0.55), Vector3(0, 0, 14), true)
		# The nest: horned skull, eggs, embers.
		_at(b, Vector3(0, 0, -11.4))
		b.shape("dome", Vector3(0, -0.1, 0), Vector3(7.4, 1.0, 5.0), char_stone, Vector3.ZERO, false, SurfaceKit.KIND_STONE)
		_dragon_skull(b, Vector3(0, 0.55, -0.6), 1.35, Color("d8c8d2"), Color("7a5470"), Color(1.0, 0.55, 0.22, 0.6))
		for i in 5:
			var x := -2.6 + 1.3 * i
			b.ball(Vector3(x, 0.95 - 0.16 * absf(i - 2), 1.6 - 0.12 * absf(i - 2)), Vector3(0.62, 0.82, 0.62), Color("d9603c") if i % 2 == 0 else Color("e89a4c"))
		for x in [-3.6, 3.6]:
			_at(b, Vector3(x * 1.2, 0, -10.2))
			_brazier(b, char_stone.lightened(0.12), Color("ff7a34"), Color("ffd86a")))


## A great horned beast's skull resting on its jaw, about 2 units across.
static func _dragon_skull(b: DecorKit.Brush, p: Vector3, s: float, bone: Color, horn: Color, eyes: Color) -> void:
	var old := b.xform
	b.xform = old * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), p)
	b.shape("rock", Vector3(0, 0.95, -0.3), Vector3(2.0, 1.4, 1.8), bone, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.shape("taper", Vector3(0, 0.7, 1.0), Vector3(1.5, 1.9, 0.95), bone.lightened(0.05), Vector3(82, 0, 0), false, SurfaceKit.KIND_NONE)
	b.box(Vector3(0, 0.22, 0.85), Vector3(1.0, 0.2, 1.9), bone.darkened(0.14), Vector3(6, 0, 0))
	for x in [-1.0, 1.0]:
		b.box(Vector3(x * 0.55, 1.12, 0.5), Vector3(0.5, 0.3, 0.3), eyes, Vector3(0, x * 28.0, x * 22.0), true)
		b.box(Vector3(x * 0.58, 1.38, 0.46), Vector3(0.7, 0.16, 0.46), bone.darkened(0.08), Vector3(0, x * 28.0, x * 24.0))
		b.box(Vector3(x * 0.2, 0.92, 1.86), Vector3(0.14, 0.12, 0.12), Color("2a2230"))
		b.limb([Vector3(x * 0.6, 1.4, -0.4), Vector3(x * 1.3, 2.0, -0.8), Vector3(x * 1.8, 2.9, -0.7), Vector3(x * 1.6, 3.7, -0.1)], 0.32, 0.03, horn)
		b.limb([Vector3(x * 0.85, 0.8, -0.5), Vector3(x * 1.5, 0.9, -0.9), Vector3(x * 1.9, 1.3, -0.9)], 0.2, 0.03, horn)
		for i in 4:
			b.cone(Vector3(x * (0.42 - 0.05 * i), 0.4, 0.75 + 0.33 * i), 0.09, 0.34, Color("fff4e8"), Vector3(180, 0, 0))
	b.xform = old


static func _forest_far(k: DecorKit) -> void:
	var a := _far(k, -0.95, 31.0)
	k.site("AncientTree", a.origin, a.basis.get_euler().y, func(b): _ancient_tree(b, k), 0.0)
	await k.pace()
	# Glowing toadstools as big as towers, in clumps round the rim.
	k.site("GiantToadstools", Vector3.ZERO, 0.0, func(b):
		var i := 0
		for spec in [[-0.12, 13.0], [0.62, 12.0], [1.45, 12.0], [2.35, 14.0], [3.5, 13.0], [-2.05, 15.0]]:
			_on(b, _far(k, spec[0], spec[1]))
			var c := [Color("4fd8c8"), Color("d678e0"), Color("8f8cf4")][i % 3] as Color
			var s := 1.0 + 0.18 * (i % 3)
			_shroom(b, Vector3.ZERO, 13.0 * s, 6.0 * s, c.darkened(0.18), Color("c8bce4"), Color(c.lightened(0.55), 0.8))
			_shroom(b, Vector3(6.6, 0, 2.6) * s, 7.5 * s, 3.4 * s, c.darkened(0.1), Color("c8bce4"), Color(c.lightened(0.55), 0.8))
			_shroom(b, Vector3(-5.6, 0, 3.2) * s, 4.6 * s, 2.2 * s, c, Color("c8bce4"), Color(c.lightened(0.55), 0.8))
			for r in 3:
				b.ring(Vector3(0, 13.0 * s * 0.8, 0), (4.8 - 1.3 * r) * s, 0.18 * s, Color(c.lightened(0.25), 0.8), Vector3.ZERO, true)
			b.pool(Vector3(0, 0.2, 3), 13.0 * s, c, 0.2)
			i += 1, 0.0)
	# The moon gate past the way out: a shrine gate a giant could walk under, a moon in it.
	var gate := _far(k, 0.06, 17.0)
	k.site("MoonGate", gate.origin, gate.basis.get_euler().y, func(b):
		_at(b, Vector3.ZERO, 0.0, 6.2)
		_torii(b, 3.6, 3.5, Color("b04a68"), Color("4c3c6c"))
		_at(b)
		for x in [-1.0, 1.0]:
			b.limb([Vector3(x * 12.0, 0, 1), Vector3(x * 12.4, 7, 1.6), Vector3(x * 10.6, 13, 1.2), Vector3(x * 11.6, 19, 0.4)], 0.9, 0.25, BARK)
			b.box(Vector3(x * 7.5, 13.0, 1.2), Vector3(0.12, 3.0, 0.12), BARK_DARK)
			_hang_lamp(b, Vector3(x * 7.5, 10.6, 1.2), 4.2, EMBER), 0.0)


static func _ancient_tree(b: DecorKit.Brush, k: DecorKit) -> void:
	var bark := Color("6a4a72")
	# Twisted trunks bound into one, then roots.
	for i in 6:
		var a := TAU * i / 6.0
		var pts: Array = []
		for j in 7:
			var t := j / 6.0
			var turn := a + t * 1.5
			var r := lerpf(6.0, 2.4, pow(t, 0.7)) + (3.4 if j == 0 else 0.0)
			pts.append(Vector3(cos(turn) * r, t * 34.0 - 1.0, sin(turn) * r * 0.9))
		b.limb(pts, 4.2, 2.1, bark.darkened(0.09 * (i % 3)), false, 8, SurfaceKit.KIND_WOOD)
	for i in 9:
		var a := TAU * i / 9.0 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		var bend := Vector3(-d.z, 0, d.x) * (3.0 if i % 2 == 0 else -3.0)
		b.limb([d * 6.0 + Vector3(0, 6.5, 0), d * 11.0 + Vector3(0, 2.8, 0), d * 16.0 + bend + Vector3(0, 1.2, 0), d * 21.0 + bend * 0.4 + Vector3(0, -0.8, 0)], 2.3, 0.5, bark.darkened(0.12))
	# Lit hollows: a door between the roots, windows up the trunk.
	for h in [[Vector3(0, 4.2, 8.4), 5.0, 8.0], [Vector3(-3.4, 15.5, 6.4), 2.4, 3.6], [Vector3(3.2, 20.0, 5.6), 2.8, 4.0], [Vector3(-1.4, 26.5, 5.0), 2.0, 3.0]]:
		var p: Vector3 = h[0]
		b.ball(p - Vector3(0, 0, 0.5), Vector3(h[1] * 1.35, h[2] * 1.25, 2.6), Color("3a2646"))
		b.ball(p, Vector3(h[1], h[2], 2.4), Color(1.0, 0.72, 0.34, 0.75), true)
		b.ball(p + Vector3(0, -h[2] * 0.12, 0.7), Vector3(h[1] * 0.6, h[2] * 0.6, 1.4), Color(1.0, 0.9, 0.6, 0.75), true)
	# Steps winding up to the door and round.
	for i in 18:
		var a := PI * 0.5 - i * 0.17
		b.box(Vector3(cos(a) * 9.6, 2.0 + i * 0.95, sin(a) * 9.0), Vector3(3.0, 0.4, 1.3), Color("a8809c"), Vector3(0, -rad_to_deg(a), 0))
		if i % 4 == 2:
			_hang_lamp(b, Vector3(cos(a) * 11.0, 4.6 + i * 0.95, sin(a) * 10.4), 2.4, SPIRIT)
	# Boughs and their clouds of leaves.
	var tips: Array[Vector3] = []
	for i in 8:
		var a := TAU * i / 8.0 + 0.3
		var d := Vector3(cos(a), 0, sin(a))
		var reach := 17.0 + 4.0 * (i % 3)
		var top := 35.0 + 4.5 * (i % 2)
		b.limb([d * 1.5 + Vector3(0, 29, 0), d * 7.0 + Vector3(0, top - 2.5, 0), d * reach * 0.7 + Vector3(0, top + 1.0, 0), d * reach + Vector3(0, top, 0)], 2.2, 0.6, bark)
		tips.append(d * reach + Vector3(0, top + 1.5, 0))
	tips.append(Vector3(0, 45, 0))
	tips.append(Vector3(6, 42, 5))
	tips.append(Vector3(-7, 43, 2))
	for i in tips.size():
		var s := 1.35 if i >= 8 else 1.0
		b.shape("dome", tips[i] - Vector3(0, 2.0, 0), Vector3(19, 9.5, 17) * s, VIOLET[i % 4], Vector3(0, i * 40.0, 0), false, SurfaceKit.KIND_NONE)
		b.shape("dome", tips[i] - Vector3(0, 1.9, 0), Vector3(18.6, -3.4, 16.6) * s, VIOLET[2].darkened(0.25), Vector3(0, i * 40.0, 0), false, SurfaceKit.KIND_NONE)
		b.shape("dome", tips[i] + Vector3(3.4, 2.2, 2.8) * s, Vector3(11, 6.5, 10) * s, VIOLET[(i + 1) % 4].lightened(0.1), Vector3.ZERO, false, SurfaceKit.KIND_NONE)
		if k.q > 0:
			for j in 3:
				var q: Vector3 = tips[i] + Vector3(cos(j * 2.1 + i) * 6.5, -3.6 - 1.7 * j, sin(j * 2.1 + i) * 5.5)
				b.box(q + Vector3(0, 1.6 + 0.8 * j, 0), Vector3(0.14, 3.2 + 1.6 * j, 0.14), BARK_DARK)
				b.ball(q, Vector3(1.3, 1.6, 1.3), Color(SPIRIT if j % 2 == 0 else EMBER, 0.6), true)
	b.shaft(Vector3(0, 0, 9), 9.0, 15.0, 32.0, Color("ffcf7a"), 0.12)
	b.pool(Vector3(0, 0.3, 13), 17.0, Color("ffc46a"), 0.3)



# --- ทะเลทรายตะวันเดือด: the lost sun kingdom -----------------------------------

const SANDSTONE := Color("c08a50")
const SANDSTONE_DARK := Color("96643a")
const SANDSTONE_PALE := Color("e2b97c")
const GOLD := Color("eeb33a")
const TURQUOISE := Color("1f9c98")
const LAPIS := Color("2c5fae")
const PALM := [Color("4f9a3c"), Color("6cb548"), Color("3f8238")]


## The dressed stone of the sun kingdom takes the stone courses, not the planks its brown
## would be given.
static func _sand_kind(color: Color) -> int:
	if color.h > 0.07 and color.h < 0.12 and color.s > 0.42 and color.s < 0.72 and color.v > 0.55:
		return SurfaceKit.KIND_PLASTER
	return SurfaceKit.kind_for(color)


static func _sandy(draw: Callable) -> void:
	JapanKit.kind_picker = _sand_kind
	draw.call()
	JapanKit.kind_picker = Callable()


static func _desert(k: DecorKit) -> void:
	var rng := k.rng
	_sandy(func(): _royal_road(k))
	await k.pace()
	var ripples: Array[Transform3D] = []
	for p in k.spots(k.n(15), 2.2, 8.0, 71.0):
		ripples.append(k.put(p, rng.randf_range(0.9, 1.5), rng.randf_range(-0.35, 0.35)))
	k.scatter("DuneRipples", _ripples, ripples, [], 48.0)
	var scrub: Array[Transform3D] = []
	for p in k.spots(k.n(16), 1.5, 8.0, 71.0):
		scrub.append(k.put(p, rng.randf_range(0.8, 1.25)))
	k.scatter("DesertBloom", func(b): _desert_bloom(b, k), scrub, [], 48.0)
	await k.pace()
	_sandy(func(): _desert_start(k))
	await k.pace()
	_sandy(func(): _desert_camps(k))
	await k.pace()
	_sandy(func(): _sun_court(k))
	await k.pace()
	await _desert_far(k)


static func _royal_road(k: DecorKit) -> void:
	# The royal road: worn slabs the whole way, an avenue of broken obelisks, fire bowls, lions.
	var way := _ways(k)[0]
	var pave: Array[Transform3D] = []
	for i in 38:
		pave.append(_trail(way, -58.0 + 3.1 * i))
	var slabs := func(b): _road(b, k)
	_strip(k, "Road", [slabs, slabs], pave, 52.0)
	var posts := _edge(k, -56.0, 60.0, 7.2, 4.2, 0.9, 0)
	var sets: Array = [[], [], []]
	for i in posts.size():
		sets[(i / 2) % 3].append(posts[i])
	k.scatter("Obelisk", func(b): _obelisk(b, 2.5, false), _places(sets[0]), [], 60.0, 60.0)
	k.scatter("SunLion", _lion, _places(sets[1]), [], 56.0, 60.0)
	k.scatter("BrokenObelisk", func(b): _obelisk(b, 1.5, true), _places(sets[2]), [], 56.0, 60.0)
	k.scatter("FireBowl", func(b): _brazier(b, SANDSTONE, Color("ff9a34"), Color("ffe07a")), _side_edge(k, 13.0, 3.3, 0.7), [], 54.0, 60.0)
	_arches(k, "SunGate", [-53.0, -10.0, 53.0], _sun_gate)


static func _places(list: Array) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	out.assign(list)
	return out


static func _road(b: DecorKit.Brush, k: DecorKit) -> void:
	for row in 2:
		var x := -0.78 + 1.56 * row
		for i in 3:
			var z := -1.45 + 1.45 * i
			if k.rng.randf() < 0.14:
				continue
			b.box(Vector3(x + k.rng.randf_range(-0.07, 0.07), 0.015, z), Vector3(1.38, 0.05, 1.3), [SANDSTONE, Color("cf9c62"), Color("ae7a46")][k.rng.randi() % 3], Vector3(0, k.rng.randf_range(-5, 5), 0))
		for z in [-2.5, 2.5]:
			b.box(Vector3(x, 0.03, z), Vector3(1.4, 0.09, 0.42), SANDSTONE_DARK, Vector3(0, k.rng.randf_range(-3, 3), 0))
			b.box(Vector3(x, 0.075, z), Vector3(0.42, 0.05, 0.2), TURQUOISE, Vector3(0, 45 if row == 0 else 0, 0))


## A square needle with painted bands and a gold cap; broken: snapped, its top in the sand.
static func _obelisk(b: DecorKit.Brush, h: float, broken: bool) -> void:
	b.box(Vector3(0, 0.12, 0), Vector3(1.15, 0.24, 1.15), SANDSTONE_DARK)
	b.box(Vector3(0, 0.34, 0), Vector3(0.88, 0.22, 0.88), SANDSTONE_PALE)
	b.box(Vector3(0, 0.45 + h * 0.5, 0), Vector3(0.6, h, 0.6), SANDSTONE)
	for y in [0.24, 0.6]:
		b.box(Vector3(0, 0.45 + h * y, 0), Vector3(0.65, 0.17, 0.65), TURQUOISE if y < 0.5 else GOLD)
	b.box(Vector3(0, 0.45 + h * 0.42, 0.31), Vector3(0.2, 0.2, 0.04), GOLD, Vector3(0, 0, 45))
	if broken:
		b.box(Vector3(0.05, 0.45 + h, 0), Vector3(0.5, 0.3, 0.5), SANDSTONE_PALE, Vector3(18, 10, 14))
		b.box(Vector3(1.35, 0.24, 0.35), Vector3(0.56, 1.3, 0.56), SANDSTONE, Vector3(84, 40, 0))
		b.box(Vector3(1.6, 0.25, 0.66), Vector3(0.6, 0.18, 0.6), TURQUOISE, Vector3(84, 40, 0))
		b.rock(Vector3(-0.9, 0.12, 0.3), Vector3(0.6, 0.4, 0.5), SANDSTONE_DARK)
	else:
		b.roof(Vector3(0, 0.45 + h + 0.3, 0), 0.68, 0.68, 0.6, GOLD, 0.0)


## A lion of the sun, seated on its plinth, facing the road (+z).
static func _lion(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.2, 0), Vector3(1.2, 0.4, 1.8), SANDSTONE_DARK)
	b.box(Vector3(0, 0.43, 0), Vector3(1.05, 0.08, 1.65), TURQUOISE)
	b.box(Vector3(0, 0.8, -0.35), Vector3(0.72, 0.66, 0.9), SANDSTONE, Vector3(-12, 0, 0))
	b.box(Vector3(0, 1.1, 0.12), Vector3(0.64, 1.0, 0.5), SANDSTONE, Vector3(-14, 0, 0))
	for x in [-0.24, 0.24]:
		b.box(Vector3(x, 0.78, 0.46), Vector3(0.2, 0.66, 0.22), SANDSTONE_PALE)
		b.box(Vector3(x, 0.54, 0.62), Vector3(0.24, 0.15, 0.42), SANDSTONE_PALE)
		b.box(Vector3(x * 1.7, 0.66, -0.5), Vector3(0.24, 0.4, 0.66), SANDSTONE_DARK)
	b.cyl(Vector3(0, 1.72, 0.18), 0.56, 0.3, GOLD.darkened(0.18), Vector3(82, 0, 0), 10)
	for i in 10:
		var a := TAU * i / 10.0
		b.leaf(Vector3(cos(a) * 0.4, 1.72 + sin(a) * 0.4, 0.22), 0.3, 0.42, GOLD, Vector3(-rad_to_deg(asin(sin(a))), 90.0 if cos(a) > 0.0 else -90.0, 0))
	b.box(Vector3(0, 1.72, 0.4), Vector3(0.52, 0.5, 0.4), SANDSTONE_PALE)
	b.box(Vector3(0, 1.62, 0.66), Vector3(0.28, 0.24, 0.22), SANDSTONE)
	for x in [-0.13, 0.13]:
		b.box(Vector3(x, 1.8, 0.61), Vector3(0.1, 0.08, 0.04), LAPIS)


## Two painted pylons and a lintel with the winged sun, over the road.
static func _sun_gate(b: DecorKit.Brush) -> void:
	for z in [-3.9, 3.9]:
		b.box(Vector3(0, 0.25, z), Vector3(1.7, 0.5, 1.6), SANDSTONE_DARK)
		b.box(Vector3(0, 1.4, z), Vector3(1.2, 2.0, 1.1), SANDSTONE)
		b.box(Vector3(0, 3.0, z), Vector3(1.0, 1.4, 0.95), SANDSTONE_PALE)
		for y in [0.95, 2.35, 3.5]:
			b.box(Vector3(0, y, z), Vector3(1.28, 0.16, 1.18), TURQUOISE if y != 2.35 else GOLD)
		for s in [-1.0, 1.0]:
			b.box(Vector3(s * 0.61, 1.62, z), Vector3(0.04, 0.8, 0.5), LAPIS)
			b.box(Vector3(s * 0.64, 1.62, z), Vector3(0.04, 0.32, 0.32), GOLD, Vector3(45, 0, 0))
		b.shape("dome", Vector3(0, -0.05, z * 1.12), Vector3(3.0, 0.7, 2.2), Color("dcb679"), Vector3.ZERO, false, SurfaceKit.KIND_EARTH)
	b.box(Vector3(0, 3.95, 0), Vector3(0.9, 0.5, 9.4), SANDSTONE)
	b.box(Vector3(0, 4.27, 0), Vector3(1.15, 0.16, 9.8), GOLD)
	b.box(Vector3(0, 3.72, 0), Vector3(0.96, 0.1, 9.0), TURQUOISE)
	b.cyl(Vector3(0, 4.35, 0), 0.72, 0.4, GOLD, Vector3(0, 0, 90), 16)
	b.cyl(Vector3(0, 4.35, 0), 0.5, 0.48, Color("f8dc84"), Vector3(0, 0, 90), 16)
	for s in [-1.0, 1.0]:
		for i in 4:
			b.leaf(Vector3(0, 4.4 + 0.1 * i, s * 0.6), 0.55, 2.3 - 0.4 * i, [TURQUOISE, LAPIS, GOLD, TURQUOISE][i], Vector3(-6.0 - 13.0 * i, 0 if s > 0.0 else 180, 0))


## Wind ripples in the sand: soft low ridges a hero runs over.
static func _ripples(b: DecorKit.Brush) -> void:
	for spec in [[Vector3(0, 0, -1.5), 2.6], [Vector3(0.5, 0, -0.2), 3.0], [Vector3(-0.3, 0, 1.2), 2.4]]:
		_at(b, spec[0])
		_dune(b, spec[1] * 0.8, 0.36, 1.1, 0.07, Color("b3834f"), Color("dcb67c"))
	_at(b)


static func _desert_bloom(b: DecorKit.Brush, k: DecorKit) -> void:
	_cactus_ball(b, Vector3(0.1, 0, 0), 0.75, Color("ea4f7c"))
	_cactus_ball(b, Vector3(0.75, 0, 0.35), 0.45, Color("f2a93a"))
	b.rock(Vector3(-0.75, 0.16, 0.1), Vector3(1.0, 0.62, 0.8), SANDSTONE)
	b.rock(Vector3(-0.35, 0.08, 0.7), Vector3(0.5, 0.32, 0.42), SANDSTONE_DARK)
	for i in 8:
		var a := i * 2.4
		_flower(b, Vector3(cos(a) * (0.8 + 0.08 * i), 0, sin(a) * (0.8 + 0.08 * i)), k.rng.randf_range(0.18, 0.34), 0.36, [Color("ef6f3c"), Color("f6cf4a"), Color("ea4f7c")][i % 3])
	_tuft(b, Vector3(-0.9, 0, -0.5), 0.7, Color("8f9a3c"), 6)


static func _palm(b: DecorKit.Brush, s: float, lean := 1.0) -> void:
	var top := Vector3(1.0 * lean, 3.6, 0.1) * s
	b.limb([Vector3(0, -0.1, 0), Vector3(0.1 * lean, 1.2, 0) * s, Vector3(0.45 * lean, 2.5, 0) * s, top], 0.24 * s, 0.13 * s, Color("9a6b40"))
	for i in 4:
		b.cyl(Vector3((0.02 + 0.14 * i * i * 0.35) * lean, 0.6 + 0.7 * i, 0) * s, (0.24 - 0.02 * i) * s, 0.1 * s, Color("7d5231"), Vector3(0, 0, -8 * lean), 7)
	for i in 8:
		var a := 45.0 * i + 10.0
		var d := Basis(Vector3.UP, deg_to_rad(a)) * Vector3(0, 0, 1)
		var c: Color = PALM[i % 3]
		b.leaf(top, 0.62 * s, 1.15 * s, c, Vector3(-24, a, 0))
		b.leaf(top + (d * 1.0 + Vector3(0, 0.5, 0)) * s * 0.92, 0.66 * s, 1.35 * s, c.darkened(0.06), Vector3(38, a, 0))
	for i in 3:
		b.ball(top + Vector3(cos(i * 2.1) * 0.2, -0.16, sin(i * 2.1) * 0.2) * s, Vector3.ONE * 0.28 * s, Color("7a4a2a"))


## An open caravan pavilion: four poles, a striped roof with a cloth fringe, rug and cushions.
static func _pavilion(b: DecorKit.Brush, a: Color, c: Color) -> void:
	for x in [-1.3, 1.3]:
		for z in [-0.95, 0.95]:
			b.cyl(Vector3(x, 1.05, z), 0.06, 2.1, Color("7a5232"), Vector3.ZERO, 6)
			b.crystal(Vector3(x, 2.05, z), 0.1, 0.28, GOLD)
	b.roof(Vector3(0, 2.5, 0), 3.1, 2.4, 0.85, a, 0.3)
	b.roof(Vector3(0, 2.52, 0), 0.7, 2.46, 0.87, c, 1.0)
	for s in [-1.0, 1.0]:
		for i in 7:
			var x := -1.32 + 0.44 * i
			b.cloth(Vector3(x, 1.9, s * 1.2), Vector3(0.42, 0.42, 0.03), a if i % 2 == 0 else c, JapanKit.hanging_weight(2.1, 0.5))
		for i in 5:
			b.cloth(Vector3(s * 1.55, 1.9, -0.92 + 0.46 * i), Vector3(0.03, 0.42, 0.44), a if i % 2 == 0 else c, JapanKit.hanging_weight(2.1, 0.5))
	b.crystal(Vector3(0, 2.85, 0), 0.13, 0.55, GOLD)
	_rug(b, Vector3(0, 0, 0.4), 2.3, 1.9, a, c)
	for i in 3:
		b.ball(Vector3(-0.8 + 0.8 * i, 0.2, -0.4), Vector3(0.7, 0.32, 0.5), [c, TURQUOISE, GOLD][i])
	_pot(b, Vector3(1.7, 0, 1.2), 0.8, Color("b5552f"), TURQUOISE)


static func _rug(b: DecorKit.Brush, p: Vector3, w: float, d: float, a: Color, c: Color) -> void:
	b.box(p + Vector3(0, 0.02, 0), Vector3(w, 0.04, d), a.darkened(0.12))
	b.box(p + Vector3(0, 0.035, 0), Vector3(w * 0.86, 0.04, d * 0.82), c)
	b.box(p + Vector3(0, 0.05, 0), Vector3(w * 0.74, 0.04, d * 0.66), a)
	for i in 3:
		b.box(p + Vector3((i - 1) * w * 0.22, 0.065, 0), Vector3(d * 0.26, 0.04, d * 0.26), GOLD if i == 1 else c, Vector3(0, 45, 0))


## A column with a flared head; broken ones end in a jagged drum.
static func _column(b: DecorKit.Brush, h: float, broken: bool) -> void:
	b.box(Vector3(0, 0.14, 0), Vector3(1.05, 0.28, 1.05), SANDSTONE_DARK)
	b.cyl(Vector3(0, 0.28 + h * 0.5, 0), 0.34, h, SANDSTONE, Vector3.ZERO, 10)
	b.cyl(Vector3(0, 0.45, 0), 0.42, 0.18, TURQUOISE, Vector3.ZERO, 10)
	if broken:
		b.rock(Vector3(0.04, 0.3 + h, 0), Vector3(0.68, 0.34, 0.66), SANDSTONE_PALE)
		b.cyl(Vector3(1.1, 0.3, 0.3), 0.33, 0.9, SANDSTONE_PALE, Vector3(90, 50, 0), 10)
	else:
		b.cyl(Vector3(0, 0.12 + h, 0), 0.41, 0.16, GOLD, Vector3.ZERO, 10)
		b.shape("taper", Vector3(0, 0.42 + h, 0), Vector3(1.15, -0.45, 1.15), TURQUOISE)
		b.box(Vector3(0, 0.72 + h, 0), Vector3(1.05, 0.18, 1.05), SANDSTONE_PALE)


## Great ribs standing out of the sand along x, a spine between them.
static func _ribs(b: DecorKit.Brush, count: int, w: float, h: float, bone := Color("efe2c4")) -> void:
	for i in count:
		var x := (i - (count - 1) * 0.5) * 1.25
		var s := 1.0 - 0.13 * absf(i - (count - 1) * 0.4)
		for z in [-1.0, 1.0]:
			b.limb([Vector3(x + 0.35, -0.2, z * w * 0.42 * s), Vector3(x + 0.12, h * 0.42 * s, z * w * 0.56 * s), Vector3(x, h * 0.85 * s, z * w * 0.4 * s), Vector3(x - 0.08, h * s, z * w * 0.12 * s)], 0.17, 0.09, bone)
		b.shape("rock", Vector3(x, h * s, 0), Vector3(0.7, 0.42, 0.62), bone.darkened(0.06), Vector3.ZERO, false, SurfaceKit.KIND_NONE)


static func _twig_nest(b: DecorKit.Brush, s: float) -> void:
	b.cyl(Vector3(0, 0.12, 0) * s, 0.95 * s, 0.24 * s, Color("8a5f38"), Vector3.ZERO, 12)
	b.ring(Vector3(0, 0.26, 0) * s, 0.95 * s, 0.34 * s, Color("a87848"))
	for i in 9:
		b.box(Vector3(cos(i * 0.7) * 0.95, 0.32, sin(i * 0.7) * 0.95) * s, Vector3(0.08, 0.08, 1.0) * s, Color("c79a5c") if i % 2 == 0 else Color("7a5232"), Vector3(12, -i * 40.0 + 25.0 * (i % 3), 0))
	for i in 3:
		b.ball(Vector3(cos(i * 2.1) * 0.36, 0.42, sin(i * 2.1) * 0.36) * s, Vector3(0.46, 0.62, 0.46) * s, Color("5fc0b8") if i % 2 == 0 else Color("f6ead0"))


static func _desert_start(k: DecorKit) -> void:
	for x in [-66.0, 66.0]:
		k.claim(x, 0, 8.6)
		k.site("SunDial%d" % int(x), Vector3(x, 0, 0), 0.0, func(b):
			_slabs(b, 5.3, 24, Vector3(1.24, 0.06, 0.8), SANDSTONE, Color("d6a468"))
			_slabs(b, 4.6, 24, Vector3(0.5, 0.07, 0.3), TURQUOISE, GOLD)
			for i in 12:
				var a := TAU * (i + 0.5) / 12.0
				b.leaf(Vector3(cos(a) * 2.5, 0.05, sin(a) * 2.5), 0.62, 1.6, SANDSTONE_DARK if i % 2 == 0 else TURQUOISE, Vector3(0, 90.0 - rad_to_deg(a), 0))
			for i in 8:
				var a := TAU * (i + 0.5) / 8.0
				if absf(sin(a)) < 0.5 or (sin(a) < 0.0 and x * cos(a) < 0.0):
					continue
				_at(b, Vector3(cos(a) * 6.9, 0, sin(a) * 6.9), -a - PI * 0.5)
				_stamp(b, "bloom", func(p): _desert_bloom(p, k))
				_at(b, Vector3(cos(a + 0.36) * 6.9, 0, sin(a + 0.36) * 6.9), -a - PI * 0.5)
				_pot(b, Vector3.ZERO, 0.95, Color("b5552f"), TURQUOISE)
			var out := signf(x)
			for s in [-1.0, 1.0]:
				_at(b, Vector3(out * 3.6, 0, s * 3.0), -out * PI * 0.5)
				_stamp(b, "lion", func(p): _lion(p)), 62.0)


static func _desert_camps(k: DecorKit) -> void:
	_waters(k, [[_camp_at(k, 5, 1.6, 1.2), Vector2(4.8, 3.3), 0.4], [_camp_at(k, 0, 5.0, -5.0), Vector2(2.6, 1.9), 0.0]], Color("148a9c"), Color("7fdcc8"))
	# ลานนกทราย: twig nests, painted perches with feathers, a drinking pool.
	_camp(k, 0, "Birds", func(b):
		_bank(b, k, Vector3(5.0, 0, -5.0), Vector2(2.75, 2.05), 14, [SANDSTONE, SANDSTONE_DARK, SANDSTONE_PALE])
		for p in [Vector3(-5.4, 0, -4.6), Vector3(5.6, 0, 4.8), Vector3(-4.4, 0, 6.0)]:
			_at(b, p, p.x)
			_stamp(b, "twig1.0", func(p): _twig_nest(p, 1.0))
		var t := _round(k, 0, 13, 1.7, 0.1, TAU + 0.1, 0.9)
		for j in t.size():
			_on(b, t[j])
			if j % 3 == 0:
				_perch(b, 2.6 if t[j].origin.z < 0.0 else 1.7)
			elif j % 3 == 1:
				_stamp(b, "bloom", func(p): _desert_bloom(p, k))
			else:
				b.rock(Vector3(0, 0.4, 0), Vector3(1.7, 1.1, 1.3), SANDSTONE)
				b.rock(Vector3(0.1, 0.95, 0), Vector3(1.1, 0.5, 0.9), SANDSTONE_PALE)
				b.rock(Vector3(1.1, 0.2, 0.3), Vector3(0.9, 0.6, 0.7), SANDSTONE_DARK))
	# รังหมาป่าทราย, เนินทรายหมาป่า: rock dens, bones, scratched posts.
	for i in [1, 6]:
		_camp(k, i, "Wolves%d" % i, func(b):
			var t := _round(k, i, 14, 1.9, -0.1, TAU - 0.1, 1.1)
			for j in t.size():
				_on(b, t[j])
				var north := t[j].origin.z < 0.0
				if j % 4 == 0:
					_den(b, 1.0 if north else 0.7)
				elif j % 4 == 2:
					b.cyl(Vector3(0, 0.75, 0), 0.24, 1.5, Color("8a5f38"), Vector3(3, 0, 5), 8)
					for m in 3:
						b.box(Vector3(-0.1 + 0.1 * m, 0.95, 0.23), Vector3(0.05, 0.6, 0.05), Color("e2b97c"), Vector3(0, 0, -16))
					b.ring(Vector3(0, 1.3, 0), 0.27, 0.08, Color("b5552f"))
					_skull(b, Vector3(0.04, 1.4, 0), 0.62)
					_bone(b, Vector3(0.9, 0, 0.4), 0.9, 35.0)
				else:
					b.rock(Vector3(0, 0.35, 0), Vector3(1.5, 1.0, 1.2), SANDSTONE_DARK.lightened(0.06 * (j % 3)))
					b.rock(Vector3(0.9, 0.16, 0.4), Vector3(0.9, 0.55, 0.7), SANDSTONE)
			_at(b)
			for j in 6:
				_bone(b, Vector3(cos(j * 2.4) * (3.0 + j * 0.7), 0, sin(j * 2.4) * (3.0 + j * 0.7)), 0.95, j * 57.0)
			for j in 9:
				var q := Vector3(-5.0 + j * 1.1, 0, 4.6 - j * 0.55 + 0.35 * (j % 2))
				b.cyl(q + Vector3(0, 0.012, 0), 0.2, 0.025, Color("a8764a"), Vector3.ZERO, 8)
				for m in 3:
					b.cyl(q + Vector3(0.2, 0.012, -0.17 + 0.17 * m), 0.075, 0.025, Color("a8764a"), Vector3.ZERO, 6))
	# ดงกระบองเพชร: a thicket of tall cacti in bloom.
	_camp(k, 2, "Cacti", func(b):
		var t := _round(k, 2, 17, 1.6, 0.0, TAU, 0.8)
		for j in t.size():
			_on(b, t[j])
			var north := t[j].origin.z < 0.0
			_cactus(b, (1.75 if j % 2 == 0 else 1.3) if north else 0.85, [Color("ea4f7c"), Color("f2a93a"), Color("fff0d8")][j % 3])
			_cactus_ball(b, Vector3(1.0, 0, 0.5), 0.6, Color("f2a93a"))
			b.rock(Vector3(-0.9, 0.12, 0.4), Vector3(0.8, 0.45, 0.6), SANDSTONE_DARK)
		_at(b)
		for j in 7:
			var a := j * 2.4
			_cactus_ball(b, Vector3(cos(a) * 6.4, 0, sin(a) * 6.4), 0.55 + 0.1 * (j % 3), [Color("ea4f7c"), Color("f2a93a")][j % 2]))
	# หุบไดโนทราย: the ribs of something enormous, its skull, warm eggs.
	_camp(k, 3, "Dinos", func(b):
		for t in _round(k, 3, 1, 2.6, NORTH - 0.1, NORTH - 0.1, 1.0):
			_on(b, t.rotated_local(Vector3.UP, PI * 0.5))
			_ribs(b, 4, 5.4, 3.0)
		for t in _round(k, 3, 1, 1.6, NORTH + 0.62, NORTH + 0.62, 1.0):
			_on(b, t)
			_dragon_skull(b, Vector3(0, -0.15, 0), 1.0, Color("efe2c4"), Color("a8845c"), Color("4a2c22"))
		for p in [Vector3(-5.6, 0, 3.8), Vector3(5.4, 0, 4.2)]:
			_at(b, p, p.x)
			_stamp(b, "twig1.15", func(p): _twig_nest(p, 1.15))
		var t2 := _round(k, 3, 9, 1.6, -0.1, PI + 0.4, 0.9)
		for j in t2.size():
			_on(b, t2[j])
			if j % 2 == 0:
				b.limb([Vector3(-0.5, -0.1, 0), Vector3(-0.3, 0.8, 0.1), Vector3(0.3, 1.35, 0.2), Vector3(1.0, 1.4, 0.3)], 0.17, 0.05, Color("efe2c4"))
				_bone(b, Vector3(0.7, 0, 0.6), 1.2, 60.0)
			else:
				b.rock(Vector3(0, 0.3, 0), Vector3(1.4, 0.9, 1.1), SANDSTONE)
				_tuft(b, Vector3(0.9, 0, 0.2), 0.9, PALM[0], 7)
		_at(b)
		for j in 5:
			var q := Vector3(-3.4 + 1.7 * j, 0, 1.0 + 1.1 * sin(j * 1.9))
			b.cyl(q + Vector3(0, 0.012, 0), 0.42, 0.025, Color("a8764a"), Vector3.ZERO, 9)
			for m in 3:
				b.leaf(q + Vector3(0.25, 0.03, -0.24 + 0.24 * m), 0.22, 0.55, Color("a8764a"), Vector3(0, 90 - 24 * (m - 1), 0)))
	# ค่ายพ่อมดทราย, หอพ่อมดทรายเก่า: pavilions, rugs, a spell circle, orbs on stands.
	for i in [4, 8]:
		_camp(k, i, "Wizards%d" % i, func(b):
			b.cyl(Vector3(0, 0.012, 0), 4.2, 0.024, Color("a9743f"), Vector3.ZERO, 26)
			_rune_ring(b, Vector3.ZERO, 3.9, Color(0.16, 0.72, 0.7, 0.75), 12)
			for j in 6:
				b.box(Vector3(cos(TAU * j / 6.0) * 1.56, 0.035, sin(TAU * j / 6.0) * 1.56), Vector3(0.1, 0.04, 2.7), Color(0.16, 0.72, 0.7, 0.75), Vector3(0, -60.0 * j, 0), true)
			b.pool(Vector3(0, 0.07, 0), 4.6, Color("38d8c8"), 0.18)
			var t := _round(k, i, 13, 2.0, 0.0, TAU, 1.2)
			for j in t.size():
				_on(b, t[j])
				var north := t[j].origin.z < 0.0
				if j % 3 == 2 and north:
					if i == 4 or j % 2 == 0:
						_pavilion(b, [Color("c8452f"), Color("7a4fa8"), LAPIS][(j / 3) % 3], Color("f7e2b4"))
					else:
						_column(b, 2.4, true)
				elif j % 3 == 0:
					_orb_stand(b, Color("3fe0d0") if j % 2 == 0 else Color("c08cff"))
				else:
					_pot(b, Vector3.ZERO, 1.05, Color("b5552f"), TURQUOISE)
					_pot(b, Vector3(0.85, 0, 0.25), 0.7, Color("d08a3c"), LAPIS)
					b.box(Vector3(-0.9, 0.3, 0.1), Vector3(0.8, 0.6, 0.6), Color("8a5f38"), Vector3(0, 14, 0))
					b.box(Vector3(-0.9, 0.34, 0.1), Vector3(0.84, 0.1, 0.64), GOLD, Vector3(0, 14, 0))
			for x in [-6.2, 6.0]:
				_at(b, Vector3(x, 0, 3.0), x)
				_rug(b, Vector3.ZERO, 2.2, 1.5, Color("a8323c"), Color("f0d49a")))
	# โอเอซิสนกทราย: blue water under palms.
	_camp(k, 5, "Oasis", func(b):
		var pond := Vector3(1.6, 0, 1.2)
		_patch(b, pond + Vector3(0, 0.02, 0), Vector2(6.1, 4.8), Color("8aa04c"))
		_patch(b, pond + Vector3(0.1, 0.028, 0), Vector2(5.5, 4.2), Color("739a42"))
		_bank(b, k, pond, Vector2(4.95, 3.45), 24, [SANDSTONE, SANDSTONE_DARK, SANDSTONE_PALE])
		for j in 11:
			var a := j * 0.58
			_tuft(b, pond + Vector3(cos(a) * 5.3, 0, sin(a) * 4.1), 0.75, PALM[j % 3], 6)
		for j in 4:
			_lotus(b, pond + Vector3(cos(j * 2.4) * 2.4, 0.07, sin(j * 2.4) * 1.6), 0.55, Color("f58fb4") if j % 2 else Color("fff3f0"))
		var t := _round(k, 5, 11, 1.6, 0.0, TAU, 0.9)
		for j in t.size():
			_on(b, t[j])
			var north := t[j].origin.z < 0.0
			if north or j % 2 == 0:
				_palm(b, 1.15 if north else 0.8, 1.0 if j % 2 else -1.0)
				_tuft(b, Vector3(0.6, 0, 0.3), 0.7, PALM[1], 6)
			else:
				_pot(b, Vector3.ZERO, 1.1, Color("b5552f"), TURQUOISE)
				_pot(b, Vector3(0.8, 0, 0.3), 0.75, Color("d08a3c"), LAPIS)
		for p in [Vector3(-5.6, 0, -4.0), Vector3(-6.0, 0, 3.6)]:
			_at(b, p, p.z)
			_stamp(b, "twig0.95", func(p): _twig_nest(p, 0.95)))
	# ซากเมืองไดโนทราย: a fallen forum, columns, a tiled floor, half a wall.
	_camp(k, 7, "Ruins", func(b):
		for gx in 6:
			for gz in 6:
				if k.rng.randf() < 0.3 or Vector2(gx - 2.5, gz - 2.5).length() > 3.3:
					continue
				b.box(Vector3((gx - 2.5) * 1.6, 0.02, (gz - 2.5) * 1.6), Vector3(1.5, 0.05, 1.5), SANDSTONE if (gx + gz) % 2 == 0 else SANDSTONE_PALE, Vector3(0, k.rng.randf_range(-3, 3), 0))
				if (gx * 5 + gz * 3) % 7 == 0:
					b.box(Vector3((gx - 2.5) * 1.6, 0.05, (gz - 2.5) * 1.6), Vector3(0.7, 0.04, 0.7), TURQUOISE, Vector3(0, 45, 0))
		var t := _round(k, 7, 14, 1.4, 0.0, TAU, 0.9)
		for j in t.size():
			_on(b, t[j])
			var north := t[j].origin.z < 0.0
			if north:
				_column(b, 2.6 if j % 3 else 1.5, j % 3 == 0)
				if j % 3 == 1 and j + 1 < t.size() and t[j].origin.distance_to(t[j + 1].origin) < 5.4 and t[j + 1].origin.z < 0.0:
					b.box(Vector3(2.3, 3.6, 0.52), Vector3(5.5, 0.4, 0.85), SANDSTONE, Vector3(0, -12.9, 0))
					b.box(Vector3(2.3, 3.85, 0.52), Vector3(5.8, 0.14, 1.05), GOLD, Vector3(0, -12.9, 0))
			elif j % 2 == 0:
				_column(b, 0.8, true)
			else:
				for m in 5:
					b.box(Vector3(-1.0 + 0.55 * m, 0.24 + 0.42 * (m % 2) * (1 if m < 4 else 0), 0), Vector3(0.7, 0.5, 0.55), SANDSTONE if m % 2 else SANDSTONE_PALE, Vector3(0, 4.0 * (m - 2), 0))
		_at(b, Vector3(-5.8, 0, 3.6), 0.6)
		_ribs(b, 4, 2.0, 1.4)
		_at(b, Vector3(5.8, 0, 3.4), 0.4)
		_stamp(b, "twig1.0", func(p): _twig_nest(p, 1.0)))


static func _perch(b: DecorKit.Brush, h: float) -> void:
	var wood := Color("8a5f38")
	b.rock(Vector3(0, 0.12, 0), Vector3(0.9, 0.5, 0.8), SANDSTONE_DARK)
	b.cyl(Vector3(0, h * 0.5, 0), 0.09, h, wood, Vector3.ZERO, 6)
	b.cyl(Vector3(0, h * 0.86, 0), 0.06, 1.7, wood.lightened(0.1), Vector3(0, 0, 90), 6)
	for y in [0.35, 0.6]:
		b.cyl(Vector3(0, h * y, 0), 0.13, 0.14, TURQUOISE if y < 0.5 else Color("c8452f"), Vector3.ZERO, 6)
	for x in [-0.7, -0.35, 0.35, 0.7]:
		b.leaf(Vector3(x, h * 0.84, 0.05), 0.2, 0.6, TURQUOISE if absf(x) > 0.5 else Color("f2a93a"), Vector3(84, 0, 0))
	# A carved bird on top.
	b.ball(Vector3(0, h + 0.18, 0), Vector3(0.36, 0.4, 0.56), GOLD)
	b.cone(Vector3(0, h + 0.24, 0.36), 0.08, 0.24, Color("b5552f"), Vector3(90, 0, 0))
	for x in [-1.0, 1.0]:
		b.leaf(Vector3(x * 0.12, h + 0.2, 0.1), 0.34, 0.85, TURQUOISE, Vector3(-16, 180 - x * 46.0, 0))


static func _den(b: DecorKit.Brush, s: float) -> void:
	b.rock(Vector3(-0.95, 0.55, -0.2) * s, Vector3(1.2, 1.7, 1.5) * s, SANDSTONE_DARK)
	b.rock(Vector3(0.95, 0.5, -0.2) * s, Vector3(1.2, 1.5, 1.4) * s, SANDSTONE)
	b.rock(Vector3(0, 1.45, -0.2) * s, Vector3(2.7, 0.8, 1.7) * s, SANDSTONE_PALE)
	b.box(Vector3(0, 0.55, -0.45) * s, Vector3(1.2, 1.1, 0.5) * s, Color("4a3226"))
	for x in [-0.22, 0.22]:
		b.box(Vector3(x, 0.72, -0.18) * s, Vector3(0.13, 0.09, 0.05) * s, Color("ffd24a"))
	_bone(b, Vector3(0.5, 0, 0.7) * s, 0.8 * s, 70.0)


static func _orb_stand(b: DecorKit.Brush, light: Color) -> void:
	b.cyl(Vector3(0, 0.12, 0), 0.5, 0.24, SANDSTONE_DARK, Vector3.ZERO, 8)
	b.shape("taper", Vector3(0, 0.65, 0), Vector3(0.6, 0.9, 0.6), SANDSTONE)
	b.cyl(Vector3(0, 1.12, 0), 0.36, 0.12, GOLD, Vector3.ZERO, 8)
	for i in 3:
		var a := TAU * i / 3.0
		b.limb([Vector3(cos(a) * 0.3, 1.12, sin(a) * 0.3), Vector3(cos(a) * 0.48, 1.42, sin(a) * 0.48), Vector3(cos(a) * 0.3, 1.86, sin(a) * 0.3)], 0.06, 0.02, GOLD, false, 4)
	b.ball(Vector3(0, 1.52, 0), Vector3(0.58, 0.58, 0.58), Color(light, 0.7), true)
	b.pool(Vector3(0, 0.06, 0), 1.7, light, 0.18, 10)


## The sand dragon's court: a sun laid in stone, its coils rising out of the sand round it.
static func _sun_court(k: DecorKit) -> void:
	_court(k, "SunCourt", func(b):
		_floor(b, Vector3.ZERO, 9.2, [SANDSTONE_DARK, Color("c99658"), Color("d9ab6c")], 36)
		_slabs(b, 8.55, 36, Vector3(1.1, 0.08, 0.64), SANDSTONE_PALE, TURQUOISE)
		for i in 16:
			var a := TAU * i / 16.0
			b.leaf(Vector3(cos(a) * 2.7, 0.085, sin(a) * 2.7), 1.2 if i % 2 == 0 else 0.8, 4.6 if i % 2 == 0 else 3.2, Color("d98a2e") if i % 2 == 0 else TURQUOISE, Vector3(0, 90.0 - rad_to_deg(a), 0))
		b.cyl(Vector3(0, 0.07, 0), 2.9, 0.07, SANDSTONE_DARK, Vector3.ZERO, 24)
		b.cyl(Vector3(0, 0.085, 0), 2.5, 0.07, GOLD, Vector3.ZERO, 24)
		b.cyl(Vector3(0, 0.1, 0), 1.7, 0.07, Color("f6d678"), Vector3.ZERO, 20)
		b.cyl(Vector3(0, 0.115, 0), 0.7, 0.07, Color("c8452f"), Vector3.ZERO, 16)
		# The dragon's stone coils, higher behind, low before the camera.
		for i in 9:
			var a := 0.1 + TAU * i / 9.0
			if absf(wrapf(a - NORTH, -PI, PI)) < 0.4 or absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.3:
				continue
			var h := 2.7 if sin(a) < -0.2 else 0.95
			_at(b, Vector3(cos(a) * 11.0, 0, sin(a) * 11.0), -a - PI * 0.5)
			b.limb([Vector3(-2.4, -0.5, 0), Vector3(-1.7, h * 0.6, 0), Vector3(-0.6, h, 0), Vector3(0.6, h, 0), Vector3(1.7, h * 0.6, 0), Vector3(2.4, -0.5, 0)], 0.6, 0.6, Color("d9a45e"), false, 8, SurfaceKit.KIND_NONE)
			var coil: Array = [Vector3(-2.2, -0.1, 0), Vector3(-1.7, h * 0.6, 0), Vector3(-0.6, h, 0), Vector3(0.6, h, 0), Vector3(1.7, h * 0.6, 0), Vector3(2.2, -0.1, 0)]
			for j in 5:
				var from: Vector3 = coil[j]
				var to: Vector3 = coil[j + 1]
				b.limb([from.lerp(to, 0.22), from.lerp(to, 0.62)], 0.67, 0.67, Color("b0703c"), false, 8, SurfaceKit.KIND_NONE)
			for j in 5:
				var t := (j - 2) / 2.0
				b.leaf(Vector3(t * 1.7, h * (1.0 - 0.42 * t * t) + 0.42, 0), 0.55, 0.85, TURQUOISE if j % 2 == 0 else GOLD, Vector3(-72, 90, 0))
			b.shape("dome", Vector3(0, -0.05, 0), Vector3(6.2, 0.4, 2.2), Color("dcb679"), Vector3.ZERO, false, SurfaceKit.KIND_EARTH)
		# The sun altar: steps, a disc of gold in its horns, fire bowls.
		_at(b, Vector3(0, 0, -11.2))
		for i in 3:
			b.box(Vector3(0, 0.18 + 0.34 * i, -0.3 * i), Vector3(6.4 - 1.2 * i, 0.36, 3.6 - 0.7 * i), [SANDSTONE_DARK, SANDSTONE, SANDSTONE_PALE][i])
		b.box(Vector3(0, 1.5, -0.7), Vector3(2.2, 0.9, 1.1), SANDSTONE)
		b.box(Vector3(0, 1.5, -0.12), Vector3(1.5, 0.5, 0.08), LAPIS)
		b.cyl(Vector3(0, 3.5, -0.8), 1.5, 0.3, GOLD, Vector3(90, 0, 0), 22)
		b.cyl(Vector3(0, 3.5, -0.66), 1.15, 0.2, Color("fbe08c"), Vector3(90, 0, 0), 20)
		b.cyl(Vector3(0, 3.5, -0.58), 0.45, 0.2, Color("c8452f"), Vector3(90, 0, 0), 14)
		for i in 12:
			var a := TAU * i / 12.0
			b.shape("taper", Vector3(cos(a) * 1.85, 3.5 + sin(a) * 1.85, -0.8), Vector3(0.36, 0.8, 0.2), GOLD if i % 2 == 0 else TURQUOISE, Vector3(0, 0, rad_to_deg(a) - 90.0))
		for x in [-1.0, 1.0]:
			b.limb([Vector3(x * 0.7, 1.8, -0.8), Vector3(x * 1.9, 2.3, -0.9), Vector3(x * 2.5, 3.6, -0.9), Vector3(x * 2.1, 5.2, -0.8)], 0.28, 0.06, Color("efe2c4"))
			_at(b, Vector3(x * 4.2, 0, -10.4))
			_brazier(b, SANDSTONE, Color("ff9a34"), Color("ffe07a"))
			_at(b, Vector3(0, 0, -11.2)))


static func _desert_far(k: DecorKit) -> void:
	# Two sun kings sunk to the chest, either side of the way east.
	for s in [-1.0, 1.0]:
		var t := _far(k, 0.24 * s, 22.0)
		_sandy(func(): k.site("SunKing%d" % int(s), t.origin, t.basis.get_euler().y - s * 0.12, func(b): _sun_king(b, s), 0.0))
		await k.pace()
	_sandy(func(): k.site("Pyramids", Vector3.ZERO, 0.0, func(b):
		_on(b, _far(k, -0.92, 34.0))
		_step_pyramid(b, 40.0, 7, true)
		_on(b, _far(k, -1.42, 32.0))
		_step_pyramid(b, 24.0, 5, false)
		_on(b, _far(k, 2.62, 30.0))
		_step_pyramid(b, 26.0, 6, true)
		_on(b, _far(k, 1.12, 26.0))
		_step_pyramid(b, 22.0, 5, false), 0.0))
	await k.pace()
	k.site("Dunes", Vector3.ZERO, 0.0, func(b):
		for spec in [[-0.45, 15.0, 1.0], [-1.18, 13.0, 0.8], [-1.85, 14.0, 1.2], [-2.5, 15.0, 1.0], [3.14, 16.0, 1.1], [2.1, 13.0, 0.9], [1.55, 15.0, 1.2], [0.72, 14.0, 0.9]]:
			_on(b, _far(k, spec[0], spec[1]))
			_dune(b, 17.0 * spec[2], 4.4 * spec[2], 9.0 * spec[2]), 0.0)
	# Dead giants past the rim: ribs a caravan could camp in.
	k.site("GiantBones", Vector3.ZERO, 0.0, func(b):
		var t := _far(k, 1.32, 12.0)
		b.xform = Transform3D(t.basis.scaled(Vector3.ONE * 3.4), t.origin)
		_ribs(b, 7, 4.4, 3.6)
		t = _far(k, -2.2, 12.0)
		b.xform = Transform3D(t.basis.scaled(Vector3.ONE * 3.0), t.origin)
		_ribs(b, 6, 4.4, 3.4)
		_dragon_skull(b, Vector3(6.0, -0.2, 0.8), 1.6, Color("efe2c4"), Color("a8845c"), Color("4a2c22")), 0.0)
	var palms: Array[Transform3D] = []
	for t in k.rim(k.n(18), 5.5):
		palms.append(Transform3D(t.basis.rotated(Vector3.UP, k.rng.randf() * TAU).scaled(Vector3.ONE * k.rng.randf_range(1.5, 2.3)), t.origin))
	k.scatter("RimPalms", func(b): _palm(b, 1.0), palms, [], 110.0, 90.0)


## A crescent dune: gentle to the wind, steep behind its crest.
static func _dune(b: DecorKit.Brush, w: float, h: float, d: float, sunk := 0.5, lee := Color("b57a45"), windward := Color("dda962")) -> void:
	for side in 2:
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var idx := PackedInt32Array()
		for i in 13:
			var t := i / 12.0 * 2.0 - 1.0
			var crest := h * pow(cos(t * PI * 0.5), 0.8)
			var bow := -absf(t) * absf(t) * d * 0.7
			for j in 4:
				var u := j / 3.0
				var z := bow + (u * d * (1.0 - 0.6 * absf(t)) if side == 0 else -u * d * 0.45 * (1.0 - 0.6 * absf(t)))
				v.append(Vector3(t * w, crest * pow(1.0 - u, 1.6 if side == 0 else 1.0) - sunk, z))
				nn.append(Vector3(t * 0.3, 1.0, 0.55 if side == 0 else -1.0).normalized())
				if i > 0 and j > 0:
					var q := i * 4 + j
					idx.append_array([q - 5, q - 1, q - 4, q - 1, q, q - 4] if side == 0 else [q - 5, q - 4, q - 1, q - 1, q - 4, q])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nn
		arr[Mesh.ARRAY_INDEX] = idx
		b.add(arr, Transform3D.IDENTITY, windward if side == 0 else lee, false, Callable(), SurfaceKit.KIND_NONE)


static func _step_pyramid(b: DecorKit.Brush, w: float, tiers: int, crowned: bool) -> void:
	var th := w * 0.085
	for i in tiers:
		var s := w * (1.0 - float(i) / (tiers + 0.7))
		b.box(Vector3(0, th * (i + 0.5) - 0.5, 0), Vector3(s, th, s), SANDSTONE.lerp(SANDSTONE_PALE, float(i) / tiers))
		b.box(Vector3(0, th * (i + 1.0) - 0.5, 0), Vector3(s * 1.02, th * 0.14, s * 1.02), SANDSTONE_DARK if i % 2 == 0 else TURQUOISE)
	var top := th * tiers - 0.5
	for x in [-1.0, 1.0]:
		b.box(Vector3(x * w * 0.09, top * 0.5, w * 0.29), Vector3(w * 0.025, w * 0.03, w * 0.56), GOLD, Vector3(rad_to_deg(atan2(top, w * 0.42)), 0, 0))
	b.box(Vector3(0, top * 0.5 - w * 0.012, w * 0.285), Vector3(w * 0.15, w * 0.03, w * 0.56), SANDSTONE_PALE, Vector3(rad_to_deg(atan2(top, w * 0.42)), 0, 0))
	if crowned:
		b.box(Vector3(0, top + w * 0.05, 0), Vector3(w * 0.16, w * 0.1, w * 0.16), SANDSTONE_PALE)
		b.box(Vector3(0, top + w * 0.045, w * 0.075), Vector3(w * 0.06, w * 0.075, w * 0.03), Color(1.0, 0.72, 0.3, 0.85), Vector3.ZERO, true)
		b.roof(Vector3(0, top + w * 0.15, 0), w * 0.2, w * 0.2, w * 0.12, GOLD, 0.0)


## A king of the sun kingdom, sand up to his chest: striped headcloth, sun crown, one arm
## raised with the disc.
static func _sun_king(b: DecorKit.Brush, s: float) -> void:
	var skin := Color("cb965a")
	b.shape("dome", Vector3(0, -1.5, 0), Vector3(34, 6.5, 24), Color("d9a968"), Vector3.ZERO, false, SurfaceKit.KIND_EARTH)
	b.box(Vector3(0, 6.0, 0), Vector3(16, 9, 7.5), skin, Vector3(-4, 0, 3 * s))
	b.box(Vector3(0, 10.4, 0.4), Vector3(15.2, 1.6, 8.2), GOLD, Vector3(-4, 0, 3 * s))
	b.box(Vector3(0, 8.6, 0.6), Vector3(13.2, 1.4, 8.0), TURQUOISE, Vector3(-4, 0, 3 * s))
	b.box(Vector3(0, 7.0, 0.7), Vector3(10.6, 1.4, 7.8), LAPIS, Vector3(-4, 0, 3 * s))
	b.cyl(Vector3(0, 11.8, 0), 2.3, 3.0, skin)
	# The face.
	b.box(Vector3(0, 17.0, 0.6), Vector3(6.6, 8.6, 6.2), skin)
	b.box(Vector3(0, 13.7, 1.2), Vector3(4.6, 2.4, 5.6), skin.lightened(0.05))
	b.box(Vector3(0, 16.6, 4.1), Vector3(1.2, 3.0, 1.2), skin.lightened(0.1), Vector3(-8, 0, 0))
	b.box(Vector3(0, 14.2, 3.95), Vector3(2.5, 0.55, 0.5), SANDSTONE_DARK)
	b.box(Vector3(0, 11.3, 3.7), Vector3(1.2, 3.4, 1.2), LAPIS)
	for x in [-1.0, 1.0]:
		b.box(Vector3(x * 1.75, 17.7, 3.7), Vector3(1.9, 0.75, 0.4), Color("f5e6c4"))
		b.box(Vector3(x * 1.7, 17.7, 3.85), Vector3(0.8, 0.8, 0.4), Color("2a3a5c"))
		b.box(Vector3(x * 1.85, 18.9, 3.8), Vector3(2.5, 0.42, 0.6), LAPIS, Vector3(0, 0, x * -5.0))
		# Headcloth: stripes down either side.
		for i in 7:
			b.box(Vector3(x * (4.4 + 0.24 * i), 20.4 - 1.65 * i, -0.4 + 0.12 * i), Vector3(3.2 + 0.3 * i, 1.6, 6.6 - 0.35 * i), GOLD if i % 2 == 0 else LAPIS, Vector3(0, 0, x * 6.0))
	b.box(Vector3(0, 21.9, -0.2), Vector3(8.8, 2.2, 7.8), GOLD)
	b.box(Vector3(0, 21.0, 0.3), Vector3(8.2, 0.8, 8.0), TURQUOISE)
	b.box(Vector3(0, 23.6, -0.6), Vector3(7.0, 1.4, 6.4), LAPIS)
	# The sun crown.
	b.cyl(Vector3(0, 27.2, 0.2), 3.0, 0.9, GOLD, Vector3(90, 0, 0), 22)
	b.cyl(Vector3(0, 27.2, 0.5), 2.3, 0.7, Color("fbe08c"), Vector3(90, 0, 0), 22)
	for x in [-1.0, 1.0]:
		b.limb([Vector3(x * 1.8, 24.0, 0), Vector3(x * 4.4, 25.4, 0), Vector3(x * 4.9, 28.4, 0), Vector3(x * 3.6, 31.2, 0)], 0.7, 0.15, Color("efe2c4"))
	# The raised arm outside, the other hand resting on the sand.
	b.limb([Vector3(s * 7.6, 8.8, 0), Vector3(s * 11.6, 9.8, 1.6), Vector3(s * 13.0, 13.6, 2.6), Vector3(s * 12.6, 18.4, 3.0)], 2.0, 1.4, skin, false, 8, SurfaceKit.KIND_STONE)
	b.cyl(Vector3(s * 12.7, 15.6, 2.9), 1.85, 1.6, GOLD)
	b.box(Vector3(s * 12.6, 19.6, 3.0), Vector3(3.0, 2.0, 2.2), skin)
	b.cyl(Vector3(s * 12.6, 24.0, 3.0), 3.7, 0.8, GOLD, Vector3(90, 0, 0), 22)
	b.cyl(Vector3(s * 12.6, 24.0, 3.3), 2.9, 0.7, Color(1.0, 0.8, 0.4, 0.8), Vector3(90, 0, 0), 22)
	for i in 12:
		var a := TAU * i / 12.0
		b.shape("taper", Vector3(s * 12.6 + cos(a) * 4.5, 24.0 + sin(a) * 4.5, 3.0), Vector3(0.9, 1.7, 0.5), GOLD if i % 2 == 0 else TURQUOISE, Vector3(0, 0, rad_to_deg(a) - 90.0))
	b.box(Vector3(-s * 9.4, 3.8, 5.0), Vector3(3.4, 2.6, 6.0), skin, Vector3(8, 0, 0))
	for i in 4:
		b.box(Vector3(-s * (8.1 + 0.88 * i), 3.2, 8.8), Vector3(0.76, 1.2, 3.0), skin.lightened(0.06), Vector3(12, 0, 0))
	# Where the ages bit: chips and cracks.
	b.box(Vector3(-2.2 * s, 19.4, 3.75), Vector3(0.18, 2.6, 0.2), SANDSTONE_DARK, Vector3(0, 0, 24))
	b.box(Vector3(-3.2 * s, 8.0, 4.8), Vector3(0.22, 5.0, 0.2), SANDSTONE_DARK, Vector3(-4, 0, -28))
	for i in 5:
		b.rock(Vector3(-9.0 + i * 4.6, 1.4, 9.5 + sin(i * 2.0) * 1.6), Vector3(3.4, 2.4, 2.8) * (0.7 + 0.12 * i), SANDSTONE.darkened(0.06 * (i % 3)))



# --- ภูเขาน้ำแข็งนิรันดร์: eternal ice ---------------------------------------------

const ICE_DEEP := Color("2f78bd")
const ICE := Color("5fb2e4")
const ICE_PALE := Color("b9e4f6")
const SNOW := Color("f4f9ff")
const SNOW_SHADE := Color("b7cde6")
const PINE := [Color("1d5a54"), Color("26705f"), Color("18484c")]
const LAMP := Color("ffb547")
const LOG := Color("7a5240")
const FLAG := Color("cc3f4c")


static func _snow(k: DecorKit) -> void:
	var rng := k.rng
	_arches(k, "IceArch", [-54.0, -8.0, 14.0, 53.0], _ice_arch)
	k.scatter("IceLamp", _ice_lamp, _edge(k, -58.0, 60.0, 13.0, 3.5, 0.7, 2) + _side_edge(k, 11.0, 3.3, 0.7), [], 58.0, 60.0)
	_bridge(k, Color("8a6350"), LOG, SNOW, Color(LAMP, 0.8))
	var kerb: Array[Transform3D] = []
	for run in [-47.0, -34.0, -17.0, 4.5, 23.0, 36.0, 47.0]:
		kerb.append_array(_edge(k, run - 3.4, run + 3.5, 3.4, 4.2, 1.1, 0))
	_strip(k, "SnowBank", [_snow_bank], kerb, 52.0)
	await k.pace()
	var pines: Array[Transform3D] = []
	for p in k.spots(k.n(15), 1.9, 8.0, 71.0):
		for i in 3:
			var a := TAU * i / 3.0 + rng.randf()
			pines.append(k.put(p + Vector3(cos(a), 0, sin(a)) * 1.05, [1.0, 0.72, 0.5][i] * rng.randf_range(0.85, 1.15)))
	k.scatter("YoungPines", _snow_pine, pines, [], 56.0, 60.0)
	var shards: Array[Transform3D] = []
	for p in k.spots(k.n(12), 1.6, 8.0, 71.0):
		shards.append(k.put(p, rng.randf_range(0.8, 1.3)))
	k.scatter("IceShards", func(b): _ice_cluster(b, 1.0), shards, [], 50.0, 60.0)
	await k.pace()
	_snow_start(k)
	await k.pace()
	_snow_camps(k)
	await k.pace()
	_yeti_court(k)
	await k.pace()
	await _snow_far(k)


## A lamp cut from a block of ice, an amber flame inside, snow on its cap.
static func _ice_lamp(b: DecorKit.Brush) -> void:
	b.shape("dome", Vector3(0, -0.03, 0), Vector3(1.5, 0.32, 1.4), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.shape("taper", Vector3(0, 0.62, 0), Vector3(0.52, 1.1, 0.52), ICE_DEEP, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.cyl(Vector3(0, 1.16, 0), 0.4, 0.14, ICE_PALE, Vector3.ZERO, 6)
	b.box(Vector3(0, 1.48, 0), Vector3(0.32, 0.5, 0.32), Color(LAMP, 0.7), Vector3(0, 30, 0), true)
	for i in 4:
		var a := TAU * i / 4.0 + 0.52
		b.box(Vector3(cos(a) * 0.29, 1.48, sin(a) * 0.29), Vector3(0.09, 0.56, 0.09), ICE)
	b.cyl(Vector3(0, 1.8, 0), 0.46, 0.12, ICE_DEEP, Vector3.ZERO, 6)
	b.shape("dome", Vector3(0, 1.84, 0), Vector3(0.95, 0.4, 0.95), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	for i in 3:
		b.crystal(Vector3(cos(i * 2.1) * 0.38, 1.76, sin(i * 2.1) * 0.38), 0.05, 0.3, ICE_PALE, Vector3(180, 0, 0))
	b.pool(Vector3(0, 0.3, 0), 2.4, LAMP, 0.26, 12)


static func _ice_cluster(b: DecorKit.Brush, s: float) -> void:
	_patch(b, Vector3(0, 0.02, 0), Vector2(1.5, 1.3) * s, SNOW_SHADE)
	b.crystal(Vector3(0, -0.1, 0) * s, 0.32 * s, 1.7 * s, ICE, Vector3(4, 0, 6))
	b.crystal(Vector3(0.5, -0.1, 0.15) * s, 0.24 * s, 1.15 * s, ICE_DEEP, Vector3(8, 0, -20))
	b.crystal(Vector3(-0.42, -0.1, 0.25) * s, 0.22 * s, 0.95 * s, ICE_PALE, Vector3(14, 0, 22))
	b.crystal(Vector3(0.1, -0.1, 0.6) * s, 0.18 * s, 0.6 * s, ICE_DEEP, Vector3(26, 0, -4))
	for i in 4:
		var a := i * 1.7
		b.shape("dome", Vector3(cos(a) * 0.8, -0.03, sin(a) * 0.7) * s, Vector3(0.85, 0.3, 0.7) * s, SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)


## A pine in three skirts, each with its load of snow.
static func _snow_pine(b: DecorKit.Brush) -> void:
	b.shape("dome", Vector3(0, -0.03, 0), Vector3(1.6, 0.22, 1.6), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.cyl(Vector3(0, 0.3, 0), 0.13, 0.6, LOG, Vector3.ZERO, 6)
	for i in 3:
		var r := 0.92 - 0.22 * i
		var y := 0.85 + 0.62 * i
		b.cone(Vector3(0, y, 0), r, 1.0, PINE[i], Vector3(0, 22.0 * i, 0))
		b.cone(Vector3(0, y + 0.2, 0), r * 0.68, 0.72, SNOW, Vector3(0, 22.0 * i + 22.0, 0))


## A drift along the trail with a rope rail and small red flags.
static func _snow_bank(b: DecorKit.Brush) -> void:
	b.shape("dome", Vector3(-0.5, -0.05, 0), Vector3(2.9, 0.62, 1.3), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.shape("dome", Vector3(1.0, -0.05, 0.12), Vector3(1.7, 0.42, 1.15), SNOW.darkened(0.05), Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	_patch(b, Vector3(0, 0.02, 0.25), Vector2(2.0, 0.95), SNOW_SHADE)
	for x in [-1.65, 0.0, 1.65]:
		b.cyl(Vector3(x, 0.6, -0.1), 0.09, 1.2, LOG, Vector3(3, 0, 3.0 * x), 6)
		b.cyl(Vector3(x + 0.03, 1.22, -0.1), 0.15, 0.12, SNOW, Vector3.ZERO, 6)
	for s in [-1.0, 1.0]:
		b.limb([Vector3(s * 1.65, 1.0, -0.1), Vector3(s * 0.82, 0.78, -0.1), Vector3(0, 1.0, -0.1)], 0.045, 0.045, Color("b08a58"), false, 4)
		b.leaf(Vector3(s * 0.55, 0.86, -0.08), 0.34, 0.42, FLAG, Vector3(84, 0, 0))
		b.leaf(Vector3(s * 1.1, 0.86, -0.08), 0.34, 0.42, Color("f0b83c"), Vector3(84, 0, 0))


## Tusks of ice meeting over the trail, hung with icicles and one amber lamp.
static func _ice_arch(b: DecorKit.Brush) -> void:
	for s in [-1.0, 1.0]:
		b.limb([Vector3(0, -0.2, s * 4.4), Vector3(0.1, 1.4, s * 4.2), Vector3(0, 3.0, s * 3.5), Vector3(-0.1, 4.2, s * 2.0), Vector3(0, 4.7, s * 0.2)], 0.62, 0.24, ICE, false, 6, SurfaceKit.KIND_NONE)
		b.limb([Vector3(0.02, 1.9, s * 4.12), Vector3(0.05, 3.3, s * 3.4), Vector3(0, 4.52, s * 2.0), Vector3(0, 5.0, s * 0.1)], 0.5, 0.3, SNOW, false, 6, SurfaceKit.KIND_NONE)
		b.crystal(Vector3(0.6, -0.1, s * 4.7), 0.36, 2.0, ICE_DEEP, Vector3(s * 8.0, 0, -8))
		b.crystal(Vector3(-0.6, -0.1, s * 4.6), 0.3, 1.5, ICE_PALE, Vector3(s * 12.0, 0, 10))
		b.shape("dome", Vector3(0, -0.05, s * 4.7), Vector3(2.6, 0.55, 2.0), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
		for i in 4:
			b.crystal(Vector3(0, 4.45 - 0.28 * i, s * (0.9 + 0.62 * i)), 0.1, 0.85 - 0.14 * (i % 2), ICE_PALE, Vector3(180, 0, 0))
	b.box(Vector3(0, 4.1, 0), Vector3(0.03, 0.8, 0.03), LOG)
	b.box(Vector3(0, 3.5, 0), Vector3(0.36, 0.46, 0.36), Color(LAMP, 0.7), Vector3(0, 45, 0), true)
	b.roof(Vector3(0, 3.84, 0), 0.62, 0.62, 0.24, ICE_DEEP, 0.1)
	b.cyl(Vector3(0, 3.24, 0), 0.2, 0.08, ICE_DEEP, Vector3.ZERO, 6)


## A six-armed snowflake laid flat.
static func _snowflake(b: DecorKit.Brush, p: Vector3, r: float, color: Color, glow := false) -> void:
	for i in 6:
		var a := TAU * i / 6.0
		var d := Vector3(cos(a), 0, sin(a))
		var yaw := 90.0 - rad_to_deg(a)
		b.box(p + d * r * 0.5, Vector3(r * 0.07, 0.03, r), color, Vector3(0, yaw, 0), glow)
		for j in 2:
			for s in [-1.0, 1.0]:
				var e: float = a + s * 0.95
				var l := r * (0.32 - 0.1 * j)
				b.box(p + d * r * (0.5 + 0.27 * j) + Vector3(cos(e), 0, sin(e)) * l * 0.5, Vector3(r * 0.05, 0.03, l), color, Vector3(0, 90.0 - rad_to_deg(e), 0), glow)
	b.cyl(p, r * 0.13, 0.05, color, Vector3.ZERO, 6)


## Cracks running out over a frozen pond.
static func _cracks(b: DecorKit.Brush, k: DecorKit, p: Vector3, s: Vector2, count: int) -> void:
	for i in count:
		var a := TAU * i / count + k.rng.randf_range(-0.25, 0.25)
		var from := p
		for j in 4:
			a += k.rng.randf_range(-0.5, 0.5)
			var to := from + Vector3(cos(a) * s.x, 0, sin(a) * s.y) * 0.21
			b.box((from + to) * 0.5, Vector3(0.11 - 0.022 * j, 0.012, from.distance_to(to) + 0.05), Color("eaf8ff"), Vector3(0, rad_to_deg(atan2(to.x - from.x, to.z - from.z)), 0))
			from = to


static func _bunny(b: DecorKit.Brush, s: float, c: Color, belly: Color) -> void:
	b.shape("dome", Vector3(0, -0.03, 0) * s, Vector3(1.9, 0.3, 1.8) * s, SNOW_SHADE, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.ball(Vector3(0, 0.55, 0) * s, Vector3(1.15, 1.05, 1.1) * s, c)
	b.ball(Vector3(0, 0.5, 0.2) * s, Vector3(0.75, 0.7, 0.85) * s, belly)
	b.ball(Vector3(0, 1.28, 0.12) * s, Vector3(0.86, 0.78, 0.8) * s, c)
	for x in [-1.0, 1.0]:
		b.limb([Vector3(x * 0.2, 1.5, 0.05) * s, Vector3(x * 0.3, 2.0, 0) * s, Vector3(x * 0.26, 2.45, -0.08) * s], 0.17 * s, 0.09 * s, c)
		b.leaf(Vector3(x * 0.22, 1.66, 0.17) * s, 0.2 * s, 0.7 * s, Color("f2a0b4"), Vector3(-84, 0, 0))
		b.ball(Vector3(x * 0.2, 1.35, 0.48) * s, Vector3(0.11, 0.15, 0.08) * s, Color("2c3350"))
		b.ball(Vector3(x * 0.34, 0.2, 0.5) * s, Vector3(0.4, 0.28, 0.55) * s, c)
	b.box(Vector3(0, 1.22, 0.53) * s, Vector3(0.1, 0.08, 0.06) * s, Color("ef7f98"))
	b.ring(Vector3(0, 0.98, 0.06) * s, 0.4 * s, 0.17 * s, FLAG, Vector3(8, 0, 0))
	b.box(Vector3(0.26, 0.76, 0.46) * s, Vector3(0.17, 0.42, 0.07) * s, FLAG, Vector3(-10, 10, 10))


static func _carrot(b: DecorKit.Brush, p: Vector3, s: float) -> void:
	b.cone(p + Vector3(0, 0.1, 0) * s, 0.17 * s, 0.75 * s, Color("f0803a"), Vector3(180, 0, 0))
	b.cyl(p + Vector3(0, 0.46, 0) * s, 0.17 * s, 0.07 * s, Color("f59a52"), Vector3.ZERO, 8)
	_tuft(b, p + Vector3(0, 0.46, 0) * s, 0.5 * s, Color("4fae58"), 5)


static func _igloo(b: DecorKit.Brush, s: float) -> void:
	b.shape("dome", Vector3(0, -0.05, 0) * s, Vector3(4.4, 0.5, 4.2) * s, SNOW_SHADE.lightened(0.3), Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.shape("dome", Vector3(0, 0, -0.2) * s, Vector3(3.1, 1.9, 3.1) * s, ICE_PALE, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	# Courses of blocks over the dome.
	for row in 4:
		var e := 0.3 + row * 0.33
		var count := 14 - row * 3
		for i in count:
			var a := TAU * (i + 0.5 * (row % 2)) / count
			var n := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
			if row < 2 and absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.42:
				continue
			b.box(Vector3(n.x * 1.5, n.y * 1.86, n.z * 1.5 - 0.2) * s, Vector3(0.56, 0.44, 0.24) * s, SNOW if (i + row) % 3 else Color("d8ecfa"), Vector3(-rad_to_deg(e), 90.0 - rad_to_deg(a), 0))
	b.shape("dome", Vector3(0, 1.72, -0.2) * s, Vector3(1.1, 0.34, 1.1) * s, SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.cyl(Vector3(0, 0.42, 1.55) * s, 0.75 * s, 1.0 * s, SNOW, Vector3(90, 0, 0), 12)
	b.cyl(Vector3(0, 0.4, 2.0) * s, 0.54 * s, 0.14 * s, Color("2b4a78"), Vector3(90, 0, 0), 12)
	b.cyl(Vector3(0, 0.32, 2.05) * s, 0.36 * s, 0.1 * s, Color("ffc46a"), Vector3(90, 0, 0), 10)


## A leaping fish carved out of ice on a curl of frozen water.
static func _ice_fish(b: DecorKit.Brush, s: float) -> void:
	b.limb([Vector3(-0.9, -0.1, 0) * s, Vector3(-0.8, 0.8, 0) * s, Vector3(-0.35, 1.35, 0) * s], 0.36 * s, 0.14 * s, ICE_PALE, false, 6, SurfaceKit.KIND_NONE)
	b.crystal(Vector3(-1.2, -0.05, 0.2) * s, 0.2 * s, 0.8 * s, ICE_DEEP, Vector3(10, 0, 16))
	b.limb([Vector3(-0.75, 1.0, 0) * s, Vector3(-0.35, 1.55, 0) * s, Vector3(0.25, 1.75, 0) * s, Vector3(0.75, 1.5, 0) * s, Vector3(0.98, 1.22, 0) * s], 0.1 * s, 0.12 * s, ICE_DEEP, false, 6, SurfaceKit.KIND_NONE)
	b.ball(Vector3(0.22, 1.7, 0) * s, Vector3(1.25, 0.62, 0.42) * s, ICE)
	b.ball(Vector3(0.26, 1.58, 0) * s, Vector3(1.0, 0.44, 0.36) * s, ICE_PALE)
	b.ball(Vector3(0.6, 1.74, 0.19) * s, Vector3(0.14, 0.16, 0.08) * s, Color("20305a"))
	b.leaf(Vector3(0.1, 1.94, 0) * s, 0.5 * s, 0.6 * s, FLAG, Vector3(-60, -90, 0))
	for x in [-1.0, 1.0]:
		b.leaf(Vector3(-0.72, 1.05, 0) * s, 0.4 * s, 0.75 * s, ICE_DEEP, Vector3(20 + 30 * x, -90, 0))
	b.shape("dome", Vector3(-0.8, -0.04, 0) * s, Vector3(1.9, 0.3, 1.4) * s, SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)


## The mouth of a yeti's cave: boulders under snow, teeth of ice, two eyes in the dark.
static func _yeti_cave(b: DecorKit.Brush, s: float) -> void:
	var stone := Color("66809f")
	b.rock(Vector3(-1.7, 0.95, -0.3) * s, Vector3(1.9, 2.5, 2.0) * s, stone)
	b.rock(Vector3(1.7, 0.9, -0.3) * s, Vector3(1.9, 2.3, 1.9) * s, stone.darkened(0.1))
	b.rock(Vector3(0, 2.1, -0.5) * s, Vector3(4.0, 1.4, 2.4) * s, stone.lightened(0.08))
	b.box(Vector3(0, 0.9, -0.8) * s, Vector3(2.1, 1.9, 0.6) * s, Color("1f2c4c"))
	for x in [-0.32, 0.32]:
		b.box(Vector3(x, 1.15, -0.46) * s, Vector3(0.22, 0.15, 0.05) * s, Color("ffd24a"), Vector3(0, 0, x * -40.0))
	b.shape("dome", Vector3(0, 2.45, -0.5) * s, Vector3(3.9, 0.75, 2.5) * s, SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	for x in [-1.75, 1.75]:
		b.shape("dome", Vector3(x, 1.85, -0.3) * s, Vector3(1.6, 0.6, 1.6) * s, SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
		b.shape("dome", Vector3(x * 1.1, -0.05, 0.5) * s, Vector3(2.2, 0.5, 1.6) * s, SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	for i in 6:
		b.crystal(Vector3(-0.85 + 0.34 * i, 1.75, 0.25) * s, 0.1 * s, (0.8 if i % 2 == 0 else 0.5) * s, ICE_PALE, Vector3(180, 0, 0))


static func _club(b: DecorKit.Brush, p: Vector3, s: float) -> void:
	b.limb([p, p + Vector3(0.1, 0.8, 0) * s, p + Vector3(0.25, 1.6, 0.05) * s], 0.08 * s, 0.28 * s, LOG, false, 7, SurfaceKit.KIND_WOOD)
	for i in 5:
		var a := i * 2.4
		b.cone(p + Vector3(0.2 + cos(a) * 0.26, 1.1 + 0.12 * i, sin(a) * 0.26) * s, 0.07 * s, 0.26 * s, ICE_PALE, Vector3(rad_to_deg(sin(a)) * 1.4, 0, -rad_to_deg(cos(a)) * 1.4))
	b.ring(p + Vector3(0.04, 0.45, 0) * s, 0.13 * s, 0.07 * s, FLAG)


static func _paw(b: DecorKit.Brush, p: Vector3, yaw: float, s: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	_patch(b, p + Vector3(0, 0.02, 0), Vector2(0.4, 0.4) * s, Color("8fb2d6"), 0.05)
	for i in 4:
		_patch(b, p + turn * Vector3(-0.36 + 0.24 * i, 0.02, 0.5 + (0.08 if i in [1, 2] else 0.0)) * s, Vector2(0.13, 0.13) * s, Color("8fb2d6"), 0.0)


static func _snow_start(k: DecorKit) -> void:
	for x in [-66.0, 66.0]:
		k.claim(x, 0, 8.6)
		k.site("FrostRing%d" % int(x), Vector3(x, 0, 0), 0.0, func(b):
			_slabs(b, 5.4, 26, Vector3(1.15, 0.05, 0.62), Color("8fb4d8"), Color("6d9ac8"))
			_snowflake(b, Vector3(0, 0.03, 0), 4.6, Color("7fb4e0"))
			for i in 10:
				var a := TAU * (i + 0.5) / 10.0
				if absf(sin(a)) < 0.45 or (sin(a) < 0.0 and x * cos(a) < 0.0):
					continue
				_at(b, Vector3(cos(a) * 6.9, 0, sin(a) * 6.9), -a - PI * 0.5, 0.95)
				if i % 2 == 0:
					_stamp(b, "bank", func(p): _snow_bank(p))
				else:
					_ice_cluster(b, 0.8)
			var out := signf(x)
			for s in [-1.0, 1.0]:
				_at(b, Vector3(out * 3.6, 0, s * 2.8))
				b.cyl(Vector3(0, 0.25, 0), 0.62, 0.5, Color("6d9ac8"), Vector3.ZERO, 6)
				b.crystal(Vector3(0, 0.4, 0), 0.4, 2.5, ICE, Vector3(0, 0, 4 * out))
				b.crystal(Vector3(0.4, 0.4, 0.1), 0.24, 1.4, ICE_DEEP, Vector3(0, 0, -16))
				b.shape("dome", Vector3(0, 0.45, 0), Vector3(1.35, 0.3, 1.35), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE), 62.0)


static func _snow_camps(k: DecorKit) -> void:
	_waters(k, [[_camp_at(k, 2, -0.6, -1.2), Vector2(6.0, 4.6), 0.2], [_camp_at(k, 7, 0.4, 0.6), Vector2(6.6, 5.2), -0.3], [_camp_at(k, 4, 0.0, 0.0), Vector2(4.6, 4.6), 0.0]],
		Color("4f9ed2"), Color("a9dcf2"), 0.0)
	# ลานกระต่ายหิมะ, ลานหิมะกระต่าย: burrows, carrots in the snow, scarfed bunnies; igloos outside.
	for i in [0, 5]:
		_camp(k, i, "Bunnies%d" % i, func(b):
			for p in [Vector3(-4.6, 0, -4.4), Vector3(5.2, 0, 3.6), Vector3(4.6, 0, -5.4)]:
				_at(b, p, 0.2 * p.x)
				b.shape("dome", Vector3(0, -0.04, 0), Vector3(3.1, 0.75, 2.6), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
				b.shape("dome", Vector3(0, 0.05, 0.75), Vector3(1.05, 0.62, 0.85), Color("35507c"), Vector3.ZERO, false, SurfaceKit.KIND_NONE)
				b.ring(Vector3(0, 0.12, 1.02), 0.5, 0.2, SNOW_SHADE, Vector3(68, 0, 0))
			_at(b)
			for row in 3:
				for j in 5:
					_carrot(b, Vector3(-6.0 + j * 0.8, 0.08, 3.6 + row * 0.85), 0.8)
			_patch(b, Vector3(-4.4, 0.02, 4.4), Vector2(2.6, 1.6), Color("a78a78"))
			var t := _round(k, i, 13, 1.8, 0.0, TAU, 1.0)
			for j in t.size():
				_on(b, t[j])
				var north := t[j].origin.z < 0.0
				if i == 5 and north and j % 3 == 0:
					_stamp(b, "igloo", func(p): _igloo(p, 0.95))
				elif j % 3 == 0:
					_bunny(b, 0.95 if north else 0.7, SNOW if j % 2 else ICE_PALE, Color("dcecf9"))
				elif j % 3 == 1:
					_stamp(b, "pine", func(p): _snow_pine(p))
					b.ball(Vector3(1.0, 0.25, 0.4), Vector3(0.6, 0.6, 0.6), SNOW)
					b.ball(Vector3(1.45, 0.2, 0.2), Vector3(0.45, 0.45, 0.45), Color("dcecf9"))
				else:
					_ice_cluster(b, 0.75))
	# รังผึ้งน้ำแข็ง: combs of ice, frozen honey.
	_camp(k, 1, "IceHive", func(b):
		for p in [Vector3(-3.4, 0, -2.4), Vector3(3.6, 0, 3.0)]:
			for c in 7:
				var a := TAU * c / 6.0
				var q: Vector3 = p + (Vector3(cos(a), 0, sin(a)) * 1.62 if c < 6 else Vector3.ZERO)
				b.cyl(q + Vector3(0, 0.03, 0), 0.92, 0.06, ICE_DEEP, Vector3(0, 30, 0), 6)
				b.cyl(q + Vector3(0, 0.045, 0), 0.76, 0.06, ICE if c % 3 else Color("f2b950"), Vector3(0, 30, 0), 6)
		var t := _round(k, 1, 13, 1.7, -0.2, TAU - 0.2, 1.1)
		for j in t.size():
			_on(b, t[j])
			var north := t[j].origin.z < 0.0
			if j % 3 == 0:
				_comb(b, ICE, Color(1.0, 0.74, 0.3, 0.75), 0.95 if north else 0.6)
				b.shape("dome", Vector3(0, -0.04, 0), Vector3(3.2, 0.36, 1.5), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
			elif j % 3 == 1:
				_ice_cluster(b, 0.95)
			else:
				_stamp(b, "pine", func(p): _snow_pine(p)))
	# บึงปลาลอยฟ้า, ทะเลสาบน้ำแข็ง: a cracked mirror of ice, holes to fish through, leaping fish.
	for i in [2, 7]:
		_camp(k, i, "FrozenLake%d" % i, func(b):
			var pond: Vector3 = Vector3(-0.6, 0, -1.2) if i == 2 else Vector3(0.4, 0, 0.6)
			var half: Vector2 = Vector2(6.0, 4.6) if i == 2 else Vector2(6.6, 5.2)
			_cracks(b, k, pond + Vector3(-1.0, 0.05, -0.6), half, 7)
			_cracks(b, k, pond + Vector3(2.4, 0.05, 1.4), half * 0.6, 5)
			for j in 20:
				var a := TAU * j / 20.0
				b.shape("dome", pond + Vector3(cos(a) * half.x * 1.06, -0.05, sin(a) * half.y * 1.06), Vector3(k.rng.randf_range(2.3, 3.2), k.rng.randf_range(0.24, 0.5), 1.15), SNOW, Vector3(0, 90.0 - rad_to_deg(a), 0), false, SurfaceKit.KIND_NONE)
			for p in [pond + Vector3(-2.6, 0, 1.4), pond + Vector3(2.0, 0, -1.8)]:
				b.cyl(p + Vector3(0, 0.05, 0), 0.62, 0.04, Color("1f5a92"), Vector3.ZERO, 12)
				b.ring(p + Vector3(0, 0.06, 0), 0.66, 0.2, SNOW)
				b.cyl(p + Vector3(1.1, 0.2, 0.2), 0.24, 0.4, LOG, Vector3.ZERO, 8)
				b.limb([p + Vector3(1.0, 0.3, 0.1), p + Vector3(0.5, 1.0, 0.05), p + Vector3(0.05, 1.25, 0)], 0.04, 0.02, Color("b98a58"), false, 4)
				b.box(p + Vector3(0.05, 0.65, 0), Vector3(0.015, 1.2, 0.015), Color("eaf8ff"))
			var t := _round(k, i, 13, 1.7, -0.15, TAU - 0.15, 1.0)
			for j in t.size():
				_on(b, t[j])
				var north := t[j].origin.z < 0.0
				if j % 3 == 0:
					_ice_fish(b, 1.15 if north else 0.75)
				elif j % 3 == 1:
					_ice_cluster(b, 1.05 if north else 0.7)
				else:
					_stamp(b, "pine", func(p): _snow_pine(p)))
	# ถ้ำเยติ, ยอดเขาเยติ: cave mouths, a fire, clubs, prints as long as an arm.
	for i in [3, 8]:
		_camp(k, i, "Yetis%d" % i, func(b):
			for t in _round(k, i, 2 if i == 3 else 1, 2.2, NORTH - 0.6, NORTH + 0.6, 1.3):
				_on(b, t)
				_yeti_cave(b, 1.0)
			_at(b, Vector3(3.6, 0, 2.6))
			_patch(b, Vector3(0, 0.02, 0), Vector2(1.7, 1.6), Color("8b98b4"))
			_fire(b, Vector3.ZERO, 1.05, Color("ff9a3c"), Color("ffe07a"), Color("66809f"))
			b.pool(Vector3(0, 0.09, 0), 3.2, Color("ffa04a"), 0.28)
			for s in [-1.0, 1.0]:
				b.cyl(Vector3(s * 1.8, 0.22, -s * 0.6), 0.22, 1.5, LOG, Vector3(90, -50, 0), 8)
			_at(b)
			for j in 8:
				_paw(b, Vector3(-5.4 + 1.15 * j, 0, -3.6 + 0.85 * j + (0.5 if j % 2 else -0.5)), 0.95, 1.1)
			var t2 := _round(k, i, 11, 1.6, 0.3, PI + 0.5, 1.0)
			for j in t2.size():
				_on(b, t2[j])
				if j % 4 == 0:
					_totem(b, 1.7, LOG, Color("e9f1f8"), Color(0.4, 0.86, 1.0, 0.7), FLAG)
				elif j % 4 == 2:
					_club(b, Vector3(0, -0.1, 0), 0.95)
					_club(b, Vector3(0.7, -0.1, 0.1), 0.75)
					b.shape("dome", Vector3(0.3, -0.04, 0), Vector3(2.4, 0.4, 1.4), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
				else:
					b.rock(Vector3(0, 0.35, 0), Vector3(1.5, 1.0, 1.2), Color("66809f"))
					b.shape("dome", Vector3(0, 0.55, 0), Vector3(1.4, 0.45, 1.15), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
					_bone(b, Vector3(1.0, 0, 0.5), 1.1, 40.0, Color("e6dfd0")))
	# ลานน้ำแข็งนิรันดร์: a mirror with a snowflake of light, ringed by standing crystals.
	_camp(k, 4, "Eternal", func(b):
		_snowflake(b, Vector3(0, 0.055, 0), 4.0, Color(0.88, 0.97, 1.0, 0.85), true)
		b.ring(Vector3(0, 0.05, 0), 4.9, 0.4, ICE_DEEP)
		b.ring(Vector3(0, 0.06, 0), 5.3, 0.3, SNOW)
		b.pool(Vector3(0, 0.09, 0), 5.4, Color("7fd8ff"), 0.2)
		var t := _round(k, 4, 14, 1.8, 0.0, TAU, 1.0)
		for j in t.size():
			_on(b, t[j])
			var north := t[j].origin.z < 0.0
			if j % 2 == 0:
				_ice_cluster(b, 1.7 if north else 0.95)
			elif j % 4 == 1:
				_ice_lamp(b)
			else:
				_stamp(b, "pine", func(p): _snow_pine(p)))
	# หน้าผานกพิราบหิมะ: tall ledges of ice with nests and ribbons.
	_camp(k, 6, "PigeonLedges", func(b):
		var t := _round(k, 6, 13, 1.8, 0.0, TAU, 1.0)
		for j in t.size():
			_on(b, t[j])
			var north := t[j].origin.z < 0.0
			if j % 3 == 0:
				for m in 3:
					var h := (2.2 - 0.6 * m) * (1.0 if north else 0.55)
					b.cyl(Vector3(-0.75 + 0.75 * m, h * 0.5, 0.2 * (m % 2)), 0.46, h, [ICE_DEEP, ICE, ICE_PALE][m], Vector3(0, 20 * m, 0), 6)
					b.cyl(Vector3(-0.75 + 0.75 * m, h, 0.2 * (m % 2)), 0.54, 0.16, SNOW, Vector3(0, 20 * m, 0), 6)
				if north:
					b.ring(Vector3(-0.75, 2.36, 0), 0.36, 0.17, Color("a87848"))
					b.ball(Vector3(-0.75, 2.42, 0), Vector3(0.24, 0.32, 0.24), ICE_PALE)
			elif j % 3 == 1:
				_stamp(b, "pine", func(p): _snow_pine(p))
			else:
				_ice_cluster(b, 0.8)
		for p in [Vector3(-5.0, 0, 3.6), Vector3(5.2, 0, -3.4), Vector3(3.8, 0, 5.4)]:
			_at(b, p, p.x)
			_stamp(b, "twig0.9", func(p): _twig_nest(p, 0.9))
		_at(b)
		for j in 12:
			var a := j * 2.4
			b.leaf(Vector3(cos(a) * (1.6 + 0.5 * j), 0.05, sin(a) * (1.6 + 0.5 * j)), 0.22, 0.7, Color("7fa6d4") if j % 2 else Color("5c80b8"), Vector3(-4, j * 67.0, 0)))


## The yeti king's court: a plate of old ice, fangs round it, his throne under tusks.
static func _yeti_court(k: DecorKit) -> void:
	_court(k, "YetiCourt", func(b):
		_floor(b, Vector3.ZERO, 9.2, [Color("5c8fc4"), Color("8fc4e8"), Color("74b0de")], 32)
		_slabs(b, 8.55, 32, Vector3(1.25, 0.08, 0.66), SNOW, Color("3f78b4"))
		_snowflake(b, Vector3(0, 0.08, 0), 6.2, Color("e4f6ff"))
		_cracks(b, k, Vector3(2.4, 0.08, 1.6), Vector2(6, 6), 5)
		_cracks(b, k, Vector3(-3.0, 0.08, 2.2), Vector2(5, 5), 5)
		b.cyl(Vector3(0, 0.07, 0), 1.5, 0.06, ICE_DEEP, Vector3.ZERO, 6)
		_paw(b, Vector3(0, 0.09, -0.15), PI, 1.6)
		for i in 18:
			var a := TAU * i / 18.0
			if absf(wrapf(a - NORTH, -PI, PI)) < 0.4 or absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.25:
				continue
			_at(b, Vector3(cos(a) * 11.0, 0, sin(a) * 11.0), -a - PI * 0.5)
			if sin(a) > -0.25:
				_ice_cluster(b, 0.85 + 0.15 * (i % 2))
				continue
			var h := 3.4
			b.crystal(Vector3(0, -0.2, 0), 0.62, h, ICE if i % 2 == 0 else ICE_DEEP, Vector3(-9, 0, 5))
			b.crystal(Vector3(0.75, -0.2, 0.15), 0.4, h * 0.6, ICE_PALE, Vector3(-4, 0, -14))
			b.shape("dome", Vector3(0.2, -0.05, 0.1), Vector3(2.3, 0.45, 1.6), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
		# The throne.
		_at(b, Vector3(0, 0, -11.2))
		for i in 3:
			b.cyl(Vector3(0, 0.17 + 0.32 * i, -0.2 * i), 3.4 - 0.75 * i, 0.34, [Color("3f78b4"), ICE, SNOW][i], Vector3(0, 30, 0), 6)
		b.box(Vector3(0, 1.35, -0.6), Vector3(2.1, 0.8, 1.5), ICE_DEEP)
		b.box(Vector3(0, 1.8, -0.5), Vector3(1.8, 0.2, 1.4), Color("e9e2d2"))
		for x in [-1.0, 0.0, 1.0]:
			b.crystal(Vector3(x * 0.85, 1.2, -1.3), 0.6, 3.6 if x == 0.0 else 2.8, ICE if x == 0.0 else ICE_DEEP, Vector3(-5, 0, x * -10.0))
		for x in [-1.0, 1.0]:
			b.box(Vector3(x * 1.2, 1.9, -0.4), Vector3(0.36, 0.9, 1.3), ICE)
			b.limb([Vector3(x * 1.7, 0.6, -0.4), Vector3(x * 3.0, 1.8, -0.2), Vector3(x * 3.2, 3.4, 0.2), Vector3(x * 2.2, 4.7, 0.6)], 0.34, 0.05, Color("f0e6cf"))
			_skull(b, Vector3(x * 2.5, 0.6, 1.0), 0.85, 0.0, Color("e9f1f8"), Color("7f8fae"), Color(0.4, 0.86, 1.0, 0.7))
			_at(b, Vector3(x * 4.4, 0, -10.3))
			_brazier(b, Color("66809f"), Color("ff9a3c"), Color("ffe07a"))
			_at(b, Vector3(0, 0, -11.2))
		b.box(Vector3(0, 3.0, -0.75), Vector3(0.4, 0.4, 0.12), Color(LAMP, 0.7), Vector3(0, 0, 45), true))


static func _snow_far(k: DecorKit) -> void:
	var t := _far(k, -0.42, 32.0)
	k.site("IcePalace", t.origin, t.basis.get_euler().y, func(b): _ice_palace(b), 0.0)
	await k.pace()
	k.site("FrozenFalls", Vector3.ZERO, 0.0, func(b):
		_on(b, _far(k, -1.35, 22.0))
		_frozen_falls(b, 1.0)
		_on(b, _far(k, 2.2, 22.0))
		_frozen_falls(b, 0.75)
		_on(b, _far(k, 0.72, 20.0))
		_frozen_falls(b, 0.8), 0.0)
	await k.pace()
	k.site("Aurora", Vector3.ZERO, 0.0, func(b):
		for spec in [[-1.9, 1.35, 46.0, Color("2fe0a8"), Color("5a6cf0")], [-0.95, 1.1, 60.0, Color("38c8f0"), Color("b45cf0")], [0.35, 1.0, 50.0, Color("2fe0a8"), Color("8a5cf0")]]:
			var pts: Array = []
			for i in 13:
				var a: float = spec[0] + spec[1] * (i / 12.0 - 0.5)
				var d := 118.0 + 9.0 * sin(i * 1.15 + spec[0])
				pts.append(Vector3(cos(a) * d, 40.0 + 5.0 * sin(i * 0.8), sin(a) * d))
			b.curtain(pts, spec[2], spec[3], spec[4], 0.8 if k.q > 0 else 0.3), 0.0)
	# A belt of tall pines just past the edge.
	var belt: Array[Transform3D] = []
	for g in k.rim(k.n(15), 7.0):
		for i in 3:
			var p := g.origin + g.basis * Vector3((i - 1) * 3.4, 0, -1.5 * (i % 2) + k.rng.randf_range(-1.0, 1.0))
			belt.append(k.put(p, k.rng.randf_range(2.6, 4.3)))
	k.scatter("RimPines", _snow_pine, belt, [], 115.0, 90.0)


static func _ice_palace(b: DecorKit.Brush) -> void:
	b.shape("dome", Vector3(0, -2, 0), Vector3(62, 9, 38), SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	# Spires: a six-sided shaft, a gallery, a needle, a gold star.
	for spec in [[Vector3(0, 4, -4), 34.0, 5.0], [Vector3(-9, 4, -1), 23.0, 3.6], [Vector3(9, 4, -1), 25.0, 3.6], [Vector3(-17, 3, 2), 16.0, 3.0], [Vector3(17, 3, 2), 15.0, 3.0],
			[Vector3(-4.6, 4, 3), 15.0, 2.2], [Vector3(4.6, 4, 3), 15.0, 2.2]]:
		var p: Vector3 = spec[0]
		var h: float = spec[1]
		var r: float = spec[2]
		b.cyl(p + Vector3(0, h * 0.28, 0), r, h * 0.56, ICE, Vector3.ZERO, 6)
		for i in 6:
			var a := TAU * i / 6.0
			b.box(p + Vector3(sin(a) * r, h * 0.28, cos(a) * r), Vector3(r * 0.16, h * 0.58, r * 0.16), SNOW, Vector3(0, rad_to_deg(a), 0))
		b.cyl(p + Vector3(0, h * 0.57, 0), r * 1.25, h * 0.035, SNOW, Vector3.ZERO, 6)
		b.cyl(p + Vector3(0, h * 0.53, 0), r * 1.12, h * 0.04, ICE_DEEP, Vector3.ZERO, 6)
		b.crystal(p + Vector3(0, h * 0.5, 0), r * 1.02, h * 0.78, ICE_DEEP)
		b.crystal(p + Vector3(0, h * 0.6, 0), r * 0.8, h * 0.8, ICE_PALE)
		for i in 6:
			var a := TAU * (i + 0.5) / 6.0
			b.crystal(p + Vector3(cos(a) * r * 1.1, h * 0.56, sin(a) * r * 1.1), r * 0.2, h * 0.2, SNOW)
		for y in [0.2, 0.42]:
			b.box(p + Vector3(0, h * y, r * 0.88), Vector3(r * 0.36, h * 0.1, 0.3), Color(LAMP, 0.85), Vector3.ZERO, true)
			b.box(p + Vector3(0, h * y + h * 0.055, r * 0.9), Vector3(r * 0.52, h * 0.012, 0.5), SNOW)
		b.crystal(p + Vector3(0, h * 1.36, 0), r * 0.16, h * 0.08, Color("f4c04a"))
	# Walls with crenels, the gate and its stair.
	for x in [-1.0, 1.0]:
		b.box(Vector3(x * 12.0, 6.5, 6), Vector3(14.0, 6.0, 1.8), ICE)
		b.box(Vector3(x * 12.0, 9.4, 6), Vector3(14.4, 0.7, 2.4), SNOW)
		for i in 6:
			b.crystal(Vector3(x * (6.0 + i * 2.4), 9.5, 6), 0.7, 2.6, ICE_DEEP if i % 2 == 0 else ICE_PALE)
		b.crystal(Vector3(x * 23.0, 0, 6), 3.0, 15.0, ICE_DEEP, Vector3(0, 0, -x * 12.0))
		b.crystal(Vector3(x * 26.0, 0, 9), 2.2, 9.0, ICE, Vector3(6, 0, -x * 22.0))
	b.box(Vector3(0, 7.5, 6.4), Vector3(8.0, 9.0, 2.6), ICE_DEEP)
	b.box(Vector3(0, 6.2, 7.8), Vector3(4.0, 5.4, 0.4), Color(LAMP, 0.8), Vector3.ZERO, true)
	b.crystal(Vector3(0, 8.2, 7.6), 2.0, 3.4, Color(LAMP, 0.8), Vector3.ZERO, true)
	b.box(Vector3(0, 6.6, 8.1), Vector3(0.3, 7.6, 0.3), SNOW)
	b.roof(Vector3(0, 13.4, 6.4), 9.6, 4.0, 3.2, SNOW, 0.3)
	for i in 7:
		b.box(Vector3(0, 3.2 - 0.5 * i, 9.0 + 1.1 * i), Vector3(6.0 + 0.7 * i, 0.6, 1.4), SNOW if i % 2 == 0 else ICE_PALE)
	b.pool(Vector3(0, 0.6, 20), 16.0, LAMP, 0.22)


## A cliff with its waterfall stopped by the cold: ropes of ice in a stone frame.
static func _frozen_falls(b: DecorKit.Brush, s: float) -> void:
	var stone := Color("5f7ba0")
	for spec in [[-13.0, 13.0, 9.0], [-7.6, 19.0, 7.0], [7.6, 21.0, 7.0], [13.4, 14.0, 9.0], [0.0, 17.0, 10.0]]:
		var h: float = spec[1]
		b.rock(Vector3(spec[0], h * 0.42, -2.6 if spec[0] != 0.0 else -5.0) * s, Vector3(spec[2] * 1.3, h * 1.15, 9.0) * s, stone.lightened(0.04 * fmod(absf(spec[0]), 3.0)))
		b.shape("rock", Vector3(spec[0], h * 0.68, -2.8 if spec[0] != 0.0 else -5.2) * s, Vector3(spec[2] * 1.24, h * 0.74, 8.8) * s, SNOW, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	for i in 13:
		var x := -5.4 + 0.9 * i
		var top := 15.4 + 0.8 * sin(i * 1.7)
		var c: Color = [ICE, ICE_PALE, ICE_DEEP][i % 3]
		b.limb([Vector3(x, top, -1.6) * s, Vector3(x * 1.02, top * 0.7, 0.4) * s, Vector3(x * 1.08, top * 0.3, 1.0 + 0.4 * (i % 2)) * s, Vector3(x * 1.2, -0.4, 2.2) * s], 0.62 * s, 0.95 * s, c, false, 6, SurfaceKit.KIND_NONE)
		if i % 2 == 0:
			b.crystal(Vector3(x, top * 0.62, 1.3) * s, 0.36 * s, 5.0 * s, SNOW, Vector3(180, 0, 0))
	for i in 9:
		b.shape("dome", Vector3(-10.0 + 2.5 * i, -0.5, 4.0 + 1.2 * sin(i * 2.0)) * s, Vector3(5.0, 2.2, 4.0) * s, SNOW if i % 2 else ICE_PALE, Vector3.ZERO, false, SurfaceKit.KIND_NONE)
	b.curtain([Vector3(-9, 0, 5) * s, Vector3(-4, 0.4, 6) * s, Vector3(0, 0, 6.4) * s, Vector3(4, 0.4, 6) * s, Vector3(9, 0, 5) * s], 7.0 * s, Color("bfe8ff"), Color("ffffff"), 0.22)
