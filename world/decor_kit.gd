class_name DecorKit
extends RefCounted
## The one kit every map's decorations (world/decor/*.gd, see [MapDecor]) are built with, so
## the maps look like one world and stay cheap on a phone:
##   - a set piece ([method site]) is ONE mesh whatever it is made of: a draw for its solid
##     part and one more for each of glow, cloth, flow (falls) and veil (soft light) it uses;
##   - a repeated piece ([method scatter]) is one MultiMesh per chunk;
##   - nothing has a collider, a light, a particle emitter or a script: visual only, so
##     nobody is ever stopped by it. Solid-looking pieces keep off the ways and the camps
##     ([method clear_at]); tall ones stand past the playable edge ([method rim]);
##   - counts follow the quality ([method n]).

const GROUP := "map_decor"
const GLOW := "res://shaders/decor_glow.gdshader"
const VEIL := "res://shaders/decor_veil.gdshader"
const FLOW := "res://shaders/decor_flow.gdshader"
## How much of a repeated piece each quality shows: minimal, phone default, lush.
const LUSH := [0.35, 1.0, 1.5]

static var _materials: Dictionary = {}
static var _shapes: Dictionary = {}
static var _see: Dictionary = {}

var zone: Node3D
var zone_id: StringName
var root: Node3D
var data: Dictionary
## The kit's own dice: the zone's own are never touched, so its layout stays what it was.
var rng := RandomNumberGenerator.new()
## Playable radius: the walkable disc ends about here.
var radius := 74.0
## Quality 0 minimal, 1 the phone default, 2 lush.
var q := 1
## Circles (x, z, r) kept clear: ways, camps, spawn, portals, the boss's court, and every
## piece already set. Shared with the zone's own trees, which then keep off them too.
var blocked: Array[Vector3] = []
## The hunting fields' brook: kept off too, but not told to the zone (its banks have their own).
var water: Array[Vector3] = []


func setup(p_zone: Node3D, id: StringName, p_radius: float, p_blocked: Array[Vector3]) -> void:
	zone = p_zone
	zone_id = id
	data = p_zone.data if "data" in p_zone else {}
	radius = p_radius
	blocked = p_blocked
	q = clampi(GameSettings.quality, 0, 2)
	rng.seed = hash("decor|" + String(id))
	root = Node3D.new()
	root.name = "MapDecor"
	root.set_meta("visual_only", true)
	root.add_to_group(GROUP)
	p_zone.add_child(root)
	if String(data.get("scene", "")) == "field" and data.has("next") and data.has("prev") and radius > 70.0:
		for i in RegionArt.STREAM.size() - 1:
			for t in 6:
				var p: Vector2 = (RegionArt.STREAM[i] as Vector2).lerp(RegionArt.STREAM[i + 1], t / 6.0)
				water.append(Vector3(p.x, p.y, 2.6))


## How many of a repeated piece at this quality.
func n(base: float, minimum := 0) -> int:
	return maxi(minimum, int(round(base * float(LUSH[q]))))


## True when a circle of `r` at (x, z) is clear of everything in [member blocked].
func clear_at(x: float, z: float, r: float) -> bool:
	return PropDressing.is_free(Vector2(x, z), r, blocked) and PropDressing.is_free(Vector2(x, z), r, water)


## Keeps later pieces, and the zone's trees, off this circle.
func claim(x: float, z: float, r: float) -> void:
	blocked.append(Vector3(x, z, r))


## Lets the frame through while the zone is built behind the travel fade: await it between
## set pieces.
func pace() -> void:
	if zone.has_method("_slice"):
		await zone._slice()


## A set piece at `at` turned by `yaw` (radians): `draw` gets a [Brush] whose origin is the
## piece's own foot. `view` metres is how far it shows (0: always, for the backdrop).
func site(label: String, at: Vector3, yaw: float, draw: Callable, view := 80.0, shadows := false) -> MeshInstance3D:
	var b := Brush.new()
	draw.call(b)
	if b.is_empty():
		return null
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = b.mesh()
	node.position = at
	node.rotation.y = yaw
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows and GameSettings.world_shadows() else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if view > 0.0:
		node.visibility_range_end = view * GameSettings.view_scale()
		node.visibility_range_end_margin = 4.0
	root.add_child(node)
	return node


## The same piece at many places: one mesh, a MultiMesh per 'chunk' metres square. `gate`:
## it stands over the way (see [method see_through]).
func scatter(label: String, draw: Callable, at: Array[Transform3D], tints: Array[Color] = [], view := 60.0, chunk := 40.0,
		gate := false) -> void:
	if at.is_empty():
		return
	var b := Brush.new()
	draw.call(b)
	var mesh := b.mesh()
	if gate:
		see_through(mesh)
	var cells: Dictionary = {}
	for i in at.size():
		var cell := Vector2i(floori(at[i].origin.x / chunk), floori(at[i].origin.z / chunk))
		if not cells.has(cell):
			cells[cell] = []
		cells[cell].append(i)
	for cell in cells:
		var ids: Array = cells[cell]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = not tints.is_empty()
		mm.mesh = mesh
		mm.instance_count = ids.size()
		var box := AABB()
		for j in ids.size():
			var t: Transform3D = at[ids[j]]
			mm.set_instance_transform(j, t)
			if mm.use_colors:
				mm.set_instance_color(j, tints[ids[j] % tints.size()])
			var one := t * mesh.get_aabb()
			box = one if j == 0 else box.merge(one)
		var node := MultiMeshInstance3D.new()
		node.name = "%s_%d_%d" % [label, cell.x, cell.y]
		node.multimesh = mm
		node.custom_aabb = box
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if view > 0.0:
			node.visibility_range_end = view * GameSettings.view_scale()
			node.visibility_range_end_margin = 4.0
		root.add_child(node)


## For a gate the way runs under: `mesh`'s solid, glowing and cloth parts open where they
## would hide the hero from the game camera (shaders/see_hero.gdshaderinc).
static func see_through(mesh: ArrayMesh) -> void:
	for i in mesh.get_surface_count():
		var from := mesh.surface_get_material(i) as ShaderMaterial
		if from == null or not from.shader.code.contains("see_hero"):
			if from == null or not from.shader.code.contains("toon_surface.gdshaderinc"):
				continue
		if not _see.has(from):
			var shader := Shader.new()
			shader.code = from.shader.code.replace("shader_type spatial;", "shader_type spatial;\n#define SEE_HERO")
			var open := from.duplicate() as ShaderMaterial
			open.shader = shader
			_see[from] = SurfaceKit.prepare(open) if from == JapanKit.solid_material() else open
		mesh.surface_set_material(i, _see[from])


## Up to `count` clear spots of radius `r` between `inner` and `outer` metres from the centre
## (outer 0: the playable edge); each is claimed. y is 0.
func spots(count: int, r: float, inner := 0.0, outer := 0.0) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var far := outer if outer > 0.0 else radius - 3.0
	var tries := 0
	while out.size() < count and tries < count * 14 + 20:
		tries += 1
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf_range(inner * inner, far * far))
		var p := Vector3(cos(a) * d, 0, sin(a) * d)
		if clear_at(p.x, p.z, r):
			claim(p.x, p.z, r)
			out.append(p)
	return out


## `count` places round the rim, `out` metres past the playable edge, each facing the centre
## (a piece's +z looks inwards), with a little jitter. For what is tall or solid.
func rim(count: int, out := 8.0, jitter := 0.35, turn := 0.0) -> Array[Transform3D]:
	var list: Array[Transform3D] = []
	for i in count:
		var a := turn + TAU * (float(i) + rng.randf_range(-jitter, jitter)) / float(count)
		var d := radius + out + rng.randf_range(-jitter, jitter) * 6.0
		list.append(Transform3D(Basis(Vector3.UP, -a - PI * 0.5), Vector3(cos(a) * d, 0, sin(a) * d)))
	return list


## A turned, scaled place for [method scatter].
func put(at: Vector3, s := 1.0, yaw := INF, tilt := 0.0) -> Transform3D:
	var turn := rng.randf() * TAU if yaw == INF else yaw
	var b := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, rng.randf_range(-tilt, tilt))
	return Transform3D(b.scaled(Vector3.ONE * s), at)


static func material(path: String) -> ShaderMaterial:
	if not _materials.has(path):
		var m := ShaderMaterial.new()
		m.shader = load(path)
		_materials[path] = m
	return _materials[path]


## A JapanKit.Batch (box, cyl, cone, ball, roof, cloth) with more shapes and three more
## surfaces. Colours are plain sRGB. Everything glowing breathes by its alpha (1 steady).
class Brush:
	extends JapanKit.Batch
	var _veil := [PackedVector3Array(), PackedColorArray(), PackedInt32Array(), PackedVector2Array()]
	var _run := [PackedVector3Array(), PackedColorArray(), PackedInt32Array(), PackedVector2Array()]

	func shape(key: String, pos: Vector3, size: Vector3, color: Color, rot := Vector3.ZERO, glow := false, kind := -1) -> void:
		add(DecorKit.shape_arrays(key), JapanKit.place(pos, size, rot), color, glow, Callable(), kind)

	## A six-sided crystal standing on `pos`, `r` thick and `h` tall.
	func crystal(pos: Vector3, r: float, h: float, color: Color, rot := Vector3.ZERO, glow := false) -> void:
		var turn := Basis.from_euler(rot * PI / 180.0)
		shape("crystal", pos + turn * Vector3(0, h * 0.5, 0), Vector3(r * 2.0, h, r * 2.0), color, rot, glow, SurfaceKit.KIND_NONE)

	## A faceted boulder about its middle.
	func rock(pos: Vector3, size: Vector3, color: Color, rot := Vector3.ZERO) -> void:
		shape("rock", pos, size, color, rot, false, SurfaceKit.KIND_STONE)

	## A ring lying flat (rot turns it), `r` to the middle of its tube, `w` thick.
	func ring(pos: Vector3, r: float, w: float, color: Color, rot := Vector3.ZERO, glow := false) -> void:
		var key := "ring%d" % clampi(int(round(w / maxf(r, 0.01) * 100.0)), 1, 60)
		shape(key, pos, Vector3.ONE * r * 2.0, color, rot, glow, SurfaceKit.KIND_NONE)

	## A pointed leaf or petal from `pos`, `l` long along +z before `rot`, `w` wide.
	func leaf(pos: Vector3, w: float, l: float, color: Color, rot := Vector3.ZERO, glow := false) -> void:
		shape("leaf", pos, Vector3(w, l, l), color, rot, glow, SurfaceKit.KIND_NONE)

	## A tapering limb through `points` (branches, roots, ribs, tentacles, arches).
	func limb(points: Array, r0: float, r1: float, color: Color, glow := false, sides := 6, kind := 0) -> void:
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var idx := PackedInt32Array()
		for i in points.size():
			var p: Vector3 = points[i]
			var ahead: Vector3 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
			var side := ahead.cross(Vector3.UP if absf(ahead.y) < 0.9 else Vector3.RIGHT).normalized()
			var up := side.cross(ahead)
			var r := lerpf(r0, r1, float(i) / maxf(1.0, points.size() - 1.0))
			for s in sides:
				var a := TAU * float(s) / float(sides)
				var o := side * cos(a) + up * sin(a)
				v.append(p + o * r)
				nn.append(o)
			if i > 0:
				for s in sides:
					var a0 := (i - 1) * sides + s
					var a1 := (i - 1) * sides + (s + 1) % sides
					idx.append_array([a0, a0 + sides, a1, a1, a0 + sides, a1 + sides])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nn
		arr[Mesh.ARRAY_INDEX] = idx
		add(arr, Transform3D.IDENTITY, color, glow, Callable(), kind)

	## A shaft of light on `pos`: `r0` wide at its foot, `r1` at its top, fading upwards.
	func shaft(pos: Vector3, r0: float, r1: float, h: float, color: Color, alpha := 0.22, sides := 10) -> void:
		var base: int = _veil[0].size()
		for i in sides + 1:
			var a := TAU * float(i) / float(sides)
			var o := Vector3(cos(a), 0, sin(a))
			_vert(_veil, pos + o * r0, Color(color, alpha), Vector2(float(i) / sides, 0))
			_vert(_veil, pos + o * r1 + Vector3(0, h, 0), Color(color, 0.0), Vector2(float(i) / sides, 1))
		for i in sides:
			var k := base + i * 2
			_veil[2].append_array(PackedInt32Array([k, k + 1, k + 2, k + 2, k + 1, k + 3]))

	## A soft pool of light lying at `pos` (keep y at 0.05 or more), brightest in the middle.
	func pool(pos: Vector3, r: float, color: Color, alpha := 0.3, sides := 16) -> void:
		var base: int = _veil[0].size()
		_vert(_veil, pos, Color(color, alpha), Vector2.ZERO)
		for i in sides:
			var a := TAU * float(i) / float(sides)
			_vert(_veil, pos + Vector3(cos(a), 0, sin(a)) * r, Color(color, 0.0), Vector2(1, 0))
		for i in sides:
			_veil[2].append_array(PackedInt32Array([base, base + 1 + i, base + 1 + (i + 1) % sides]))

	## A soft hanging curtain of light through `points` (its foot), `h` tall: an aurora, mist.
	func curtain(points: Array, h: float, color: Color, top: Color, alpha := 0.25) -> void:
		var base: int = _veil[0].size()
		for i in points.size():
			var p: Vector3 = points[i]
			var ends := 0.0 if i == 0 or i == points.size() - 1 else 1.0
			_vert(_veil, p, Color(color, 0.0), Vector2(0, 0))
			_vert(_veil, p + Vector3(0, h * 0.3, 0), Color(color, alpha * ends), Vector2(0, 0.3))
			_vert(_veil, p + Vector3(0, h, 0), Color(top, 0.0), Vector2(0, 1))
		for i in points.size() - 1:
			var k := base + i * 3
			_veil[2].append_array(PackedInt32Array([k, k + 1, k + 3, k + 3, k + 1, k + 4, k + 1, k + 2, k + 4, k + 4, k + 2, k + 5]))

	## A running ribbon through `points`, `w` wide: water, lava or light. `across` is the way
	## its width lies (x for a fall facing z). `speed` 1 is 4 m/s.
	func flow(points: Array, w: float, color: Color, speed := 0.5, across := Vector3.RIGHT) -> void:
		var base: int = _run[0].size()
		var along := 0.0
		for i in points.size():
			var p: Vector3 = points[i]
			if i > 0:
				along += p.distance_to(points[i - 1])
			var c := Color(color, clampf(speed, 0.02, 1.0))
			_vert(_run, p - across * w * 0.5, c, Vector2(0, along))
			_vert(_run, p + across * w * 0.5, c, Vector2(1, along))
		for i in points.size() - 1:
			var k := base + i * 2
			_run[2].append_array(PackedInt32Array([k, k + 1, k + 2, k + 2, k + 1, k + 3]))

	func _vert(to: Array, p: Vector3, c: Color, uv: Vector2) -> void:
		to[0].append(xform * p)
		to[1].append(c)
		to[3].append(uv)

	func is_empty() -> bool:
		return super() and _veil[0].is_empty() and _run[0].is_empty()

	func mesh() -> ArrayMesh:
		var out := super()
		for i in out.get_surface_count():
			if out.surface_get_material(i) == JapanKit.glow_material():
				out.surface_set_material(i, DecorKit.material(DecorKit.GLOW))
		for pair in [[_run, DecorKit.FLOW], [_veil, DecorKit.VEIL]]:
			var from: Array = pair[0]
			if from[0].is_empty():
				continue
			var a := []
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = from[0]
			a[Mesh.ARRAY_COLOR] = from[1]
			a[Mesh.ARRAY_INDEX] = from[2]
			a[Mesh.ARRAY_TEX_UV] = from[3]
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			out.surface_set_material(out.get_surface_count() - 1, DecorKit.material(pair[1]))
		return out


## Unit shapes (about the origin, 1 m across) of [method Brush.shape]: "crystal", "rock",
## "leaf", "dome", "taper" (a post half as wide at its top), "ringNN" (tube NN % of radius).
static func shape_arrays(key: String) -> Array:
	if _shapes.has(key):
		return _shapes[key]
	var out: Array
	if key.begins_with("ring"):
		var t := TorusMesh.new()
		var w := float(key.trim_prefix("ring")) / 100.0 * 0.5
		t.inner_radius = 0.5 - w * 0.5
		t.outer_radius = 0.5 + w * 0.5
		t.rings = 28
		t.ring_segments = 5
		out = t.get_mesh_arrays()
	elif key == "dome":
		var s := SphereMesh.new()
		s.is_hemisphere = true
		s.radius = 0.5
		s.height = 1.0
		s.radial_segments = 12
		s.rings = 5
		out = s.get_mesh_arrays()
	elif key == "taper":
		var c := CylinderMesh.new()
		c.top_radius = 0.25
		c.bottom_radius = 0.5
		c.height = 1.0
		c.radial_segments = 6
		c.rings = 1
		out = c.get_mesh_arrays()
	else:
		out = _faceted(key)
	_shapes[key] = out
	return out


static func _faceted(key: String) -> Array:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces: Array = []
	if key == "leaf":
		var tip := Vector3(0, 0.12, 1)
		for s in [-1.0, 1.0]:
			var side := Vector3(0.5 * s, 0.1, 0.45)
			faces.append([Vector3.ZERO, side, tip] if s < 0.0 else [Vector3.ZERO, tip, side])
	else:
		var rings: Array = [[-0.5, 0.62], [0.2, 1.0], [0.5, 0.0]] if key == "crystal" else [[-0.5, 0.55], [-0.12, 1.0], [0.28, 0.72], [0.5, 0.18]]
		var sides := 6 if key == "crystal" else 7
		var level: Array = []
		for r in rings.size():
			var row: Array = []
			for i in sides:
				var a := TAU * (float(i) + (0.0 if key == "crystal" else 0.5 * (r % 2))) / float(sides)
				var wob := 1.0 if key == "crystal" else 0.86 + 0.14 * sin(float(i * 5 + r * 3))
				row.append(Vector3(cos(a) * 0.5 * float(rings[r][1]) * wob, float(rings[r][0]), sin(a) * 0.5 * float(rings[r][1]) * wob))
			level.append(row)
		for r in rings.size() - 1:
			for i in sides:
				var j := (i + 1) % sides
				faces.append([level[r][i], level[r][j], level[r + 1][i]])
				if float(rings[r + 1][1]) > 0.0:
					faces.append([level[r][j], level[r + 1][j], level[r + 1][i]])
		if key == "rock":
			for i in range(1, sides - 1):
				faces.append([level[-1][0], level[-1][i], level[-1][i + 1]])
	for f in faces:
		var normal: Vector3 = (f[2] - f[0]).cross(f[1] - f[0]).normalized()
		if key != "leaf" and normal.dot(f[0] + f[1] + f[2]) < 0.0:
			f = [f[0], f[2], f[1]]
			normal = -normal
		for v in f:
			st.set_normal(normal)
			st.add_vertex(v)
	st.index()
	return st.commit_to_arrays()
