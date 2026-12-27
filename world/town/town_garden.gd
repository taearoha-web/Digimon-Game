class_name TownGarden
extends RefCounted
## What grows in the town between and around the quarters: storybook trees, hedges and bushes
## in blossom, grass and wild flowers in drifts. Everything is one of three meshes
## (TownLeaves) drawn as MultiMeshes with shaders/town_meadow.gdshader, coloured by the
## district it stands in; it keeps off the paving (TownGround.off), off what the quarters
## built and off the places asked to stay clear.

## Crowns by district (TownPlan.DISTRICTS): most trees there wear one of these.
const CROWNS := {
	"plaza": [Color("ffb3cf"), Color("a9d680")], "market": [Color("f6cf74"), Color("ffb879"), Color("a9d680")], "academy": [Color("86c8c4"), Color("a7b9f2"), Color("8cc97c")],
	"temple": [Color("e6d3ff"), Color("ffd3e4"), Color("b5dcae")], "portals": [Color("74d6cf"), Color("bda6f2"), Color("8fd0a0")], "arena": [Color("ff9d92"), Color("ffb879"), Color("a9d680")],
	"lake": [Color("8fd39a"), Color("ffc0d8"), Color("78c8b4")], "forest": [Color("5cc0b0"), Color("6fb7d6"), Color("7ed0a0")], "avenue": [Color("ffa9cb"), Color("ffc6dc"), Color("a9d680")],
	"harbour": [Color("8fd6d8"), Color("a9d680"), Color("f6dd90")], "lavender": [Color("c9b0f5"), Color("a9d680"), Color("e3c6ff")], "orchard": [Color("f4cb5e"), Color("ffb35c"), Color("bcd66c")],
	"flowers": [Color("ffb3cf"), Color("ffd98a"), Color("a9d680")],
}
const GREENS: Array[Color] = [Color("8ecb78"), Color("a9d680"), Color("76bd88"), Color("bcdb84")]
## Wild flowers beside a district's own colour.
const WILD: Array[Color] = [Color("ffffff"), Color("ffe27a"), Color("ff9ac2"), Color("b9a4ff"), Color("8fc8ff")]
## How far away the grass and the bushes have shrunk into the ground (metres, times
## GameSettings.view_scale).
const GRASS_REACH := 42.0
const BUSH_REACH := 52.0
## The squares one MultiMesh covers, the middle one round the World Tree: small for what is
## drawn only from near (21 squares each for grass and bushes, 9 of trees, 4 of the belt).
const CELL := 57.6
const TREE_CELL := 96.0
const SIDE := 288

static var _views: Array = []

var root: Node3D
var rng := RandomNumberGenerator.new()
## Square metres something stands on already.
var taken := PackedByteArray()
var drift := FastNoiseLite.new()
var hue := FastNoiseLite.new()
## Where trees stand (x, z), and the bushes laid out so far.
var trunks: Array[Vector2] = []
var _bushes: Array = []
var _body: StaticBody3D


func _init() -> void:
	taken.resize(SIDE * SIDE)
	drift.seed = 31
	drift.frequency = 0.045
	drift.fractal_octaves = 2
	hue.seed = 32
	hue.frequency = 0.021


## Plants the town: `clear` are circles (x, z, radius) to stay off.
func lay(parent: Node3D, p_rng: RandomNumberGenerator, clear: Array[Vector3], tree: SceneTree) -> void:
	rng.seed = p_rng.randi()
	root = Node3D.new()
	root.name = "Garden"
	parent.add_child(root)
	mark(clear)
	await FrameSlicer.pace(tree)
	trees()
	belt()
	await FrameSlicer.pace(tree)
	hedges()
	bushes()
	await FrameSlicer.pace(tree)
	await meadow(tree)


## Marks what the quarters have put on the ground, the circles that are to stay clear, and what
## is solid in the town.
func mark(clear: Array[Vector3]) -> void:
	var built := TownGround.built()
	if built.size() == taken.size():
		taken = built.duplicate()
	for c in clear:
		_stamp(Vector2(c.x, c.y), c.z)
	for s: Array in TownPlan.solids:
		_stamp(s[0], (float(s[1]) if s.size() == 2 else (s[1] as Vector2).length()) + 0.4)


func _stamp(p: Vector2, r: float) -> void:
	var x := p.x + SIDE * 0.5
	var z := p.y + SIDE * 0.5
	for j in range(maxi(0, floori(z - r)), mini(SIDE, ceili(z + r))):
		var half := r * r - (j + 0.5 - z) * (j + 0.5 - z)
		if half <= 0.0:
			continue
		half = sqrt(half)
		for i in range(maxi(0, floori(x - half)), mini(SIDE, ceili(x + half))):
			taken[j * SIDE + i] = 1


func open_at(p: Vector2, room := 0.0) -> bool:
	for q: Vector2 in ([p] if room <= 0.0 else [p, p + Vector2(room, 0), p - Vector2(room, 0), p + Vector2(0, room), p - Vector2(0, room)]):
		var x := int(q.x + SIDE * 0.5)
		var z := int(q.y + SIDE * 0.5)
		if x < 0 or z < 0 or x >= SIDE or z >= SIDE or taken[z * SIDE + x] != 0:
			return false
	return true


## The nearest district's name (its edge within 14 m), or "".
static func district(p: Vector2) -> String:
	var best := 14.0
	var id := ""
	for d: Dictionary in TownPlan.DISTRICTS:
		var out: float
		if d.has("radius"):
			out = p.distance_to(d.center) - float(d.radius)
		else:
			var r: Rect2 = d.rect
			var q := (p - r.get_center()).abs() - r.size * 0.5
			out = maxf(q.x, q.y)
		if out < best:
			best = out
			id = d.id
	return id


## A wood: storybook trees in loose groups in the meadows between the quarters, none within
## 6 m of a street, so the ways stay open to the landmarks.
func trees() -> void:
	var places: Array = []
	_body = StaticBody3D.new()
	_body.name = "Trunks"
	_body.collision_layer = 1
	root.add_child(_body)
	var most := int(108 * (0.5 + 0.5 * GameSettings.density_scale()))
	for i in 1500:
		if places.size() >= most:
			break
		var p := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * 127.0
		var off := TownGround.off(p)
		if off < 6.0 or drift.get_noise_2dv(p * 0.8) < -0.10 or not open_at(p, 2.0) or _crowded(p, 4.6) or _in_sight(p):
			continue
		var id := district(p)
		# The quarters lay out their own ground: a guest here and there, none where giant
		# trees and mushrooms stand already.
		if id == "lake" or id == "forest" or (id != "" and rng.randf() < 0.45):
			continue
		var h := rng.randf_range(5.6, 8.6)
		var wide := h * rng.randf_range(0.92, 1.18)
		_tree(places, p, id, h, wide, off)
	_lay("Trees", _tree_mesh(), places, TREE_CELL, TownBuild.FAR, _material(true, 0.0), GameSettings.world_shadows())


## The belt: round trees in two rows about the walkable ground, with gaps to see the hills
## and the castles through.
func belt() -> void:
	var places: Array = []
	var many := int(312 * (0.6 + 0.4 * GameSettings.density_scale()))
	for i in many:
		var a := TAU * (i + rng.randf_range(-0.3, 0.3)) / many
		var p := Vector2.from_angle(a) * (rng.randf_range(129.0, 135.0) if i % 2 else rng.randf_range(138.0, 145.0))
		if TownGround.off(p) < 6.5 or drift.get_noise_2dv(p * 0.55 + Vector2(0, 90)) < -0.13 or not open_at(p, 1.6) or _crowded(p, 3.6):
			continue
		var h := rng.randf_range(5.4, 8.8) * (1.0 if i % 2 else 1.15)
		_tree(places, p, district(p), h, h * rng.randf_range(0.80, 1.02), TownGround.off(p))
	_lay("Belt", _round_tree_mesh(), places, TREE_CELL * 2.0, TownBuild.FAR * 1.5, _material(true, 0.0), false)


func _tree(places: Array, p: Vector2, id: String, h: float, wide: float, off: float) -> void:
	trunks.append(p)
	var own: Array = CROWNS.get(id, GREENS)
	var tint: Color = own[rng.randi() % own.size()] if rng.randf() < 0.75 else GREENS[rng.randi() % 4]
	if id == "" and rng.randf() < 0.24:
		tint = [Color("ffb3cf"), Color("f6d277"), Color("8fd0d0")][rng.randi() % 3]
	tint = tint.lightened(rng.randf() * 0.10).darkened(rng.randf() * 0.06)
	var bloom := _bloom(p, 0.0)
	# One green tree in five is in flower.
	if tint.g > tint.r and rng.randf() < 0.2:
		bloom = Color(Color("ffd3e4") if rng.randf() < 0.6 else Color("fff3c4"), 0.42)
	places.append([p, rng.randf() * TAU, Vector3(wide, h, wide), tint, bloom])
	if off < 11.0:
		var shape := CollisionShape3D.new()
		var pillar := CylinderShape3D.new()
		pillar.radius = 0.06 * wide
		pillar.height = 4.0
		shape.shape = pillar
		shape.position = Vector3(p.x, 2.0, p.y)
		_body.add_child(shape)
		TownPlan.solids.append([p, pillar.radius])
	_stamp(p, 1.0)


func _crowded(p: Vector2, room: float) -> bool:
	for q in trunks:
		if q.distance_squared_to(p) < room * room:
			return true
	return false


## Whether a tree at `p` would stand in a view the town is laid out for: from the plaza, and
## from the way into each district, to what stands there.
static func _in_sight(p: Vector2) -> bool:
	if _views.is_empty():
		for d: Dictionary in TownPlan.DISTRICTS:
			var way_in: Vector3 = d.spot
			_views.append([Vector2.ZERO, d.center])
			_views.append([Vector2(way_in.x, way_in.z), d.center])
		for mark: Vector3 in [TownPlan.ACADEMY, TownPlan.TEMPLE, TownPlan.GUILD_HALL, TownPlan.GATE]:
			_views.append([Vector2.ZERO, Vector2(mark.x, mark.z)])
	for view: Array in _views:
		if Geometry2D.get_closest_point_to_segment(p, view[0], view[1]).distance_to(p) < 9.5:
			return true
	return false


## Whether `p` is in the lake or on its beach.
static func _wet(p: Vector2) -> bool:
	return p.distance_to(Vector2(TownPlan.LAKE.x, TownPlan.LAKE.z)) < TownPlan.LAKE_R + 2.5


## Low flowering hedges along the streets, in long runs with gaps between them.
func hedges() -> void:
	var rows: Array[Vector2] = []
	for path in TownPlan.paths():
		var run := 0.0
		for i in path.size() - 1:
			var a := path[i]
			var long := a.distance_to(path[i + 1])
			var way := (path[i + 1] - a) / long
			while run < long:
				var on := a + way * run
				run += 1.95
				for s: float in [-1.0, 1.0]:
					var out := way.orthogonal() * s
					var p := on + out * (TownPlan.STREET_HALF + 1.2)
					var off := TownGround.off(p)
					# Not before a house: its door and its garden are its own.
					if off < 0.8 or off > 2.3 or not open_at(p, 0.9) or not open_at(p + out * 3.0, 1.0) or _wet(p) or hue.get_noise_2d(on.x * 2.6 + s * 40.0, on.y * 2.6) < -0.03:
						continue
					var bloom := _bloom(p, 0.55)
					_bushes.append([p, -way.angle() + (PI if rng.randf() < 0.5 else 0.0), Vector3(1.32, 0.82, 0.86) * rng.randf_range(0.95, 1.06), _green(p), bloom])
					rows.append(p)
			run -= long
	for p in rows:
		_stamp(p, 0.8)


## Bushes in blossom: at the trees' feet, in clusters along the streets and out in the
## meadow, some as tall as a man.
func bushes() -> void:
	var share := GameSettings.density_scale()
	for p in trunks:
		for i in 2:
			var q := p + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(1.6, 3.2)
			if rng.randf() < 0.5 * share and q.length() < 143.0:
				_bush(q, rng.randf_range(0.8, 1.5))
	for i in int(1050 * share):
		var p := Vector2(rng.randf_range(-138.0, 138.0), rng.randf_range(-138.0, 138.0))
		var off := TownGround.off(p)
		if drift.get_noise_2dv(p * 1.4 + Vector2(60, 0)) > (0.10 if off < 6.0 else 0.17) and p.length() < 141.0:
			_bush(p, rng.randf_range(0.7, 1.05) if off < 4.0 else rng.randf_range(0.8, 1.7))
	_lay("Bushes", _bush_mesh(), _bushes, CELL, BUSH_REACH, _material(true, BUSH_REACH * GameSettings.view_scale()), false)


func _bush(p: Vector2, size: float) -> void:
	if TownGround.off(p) < 1.0 + size * 0.7 or _wet(p) or not open_at(p, size * 0.8):
		return
	var flowers := rng.randf()
	_bushes.append([p, rng.randf() * TAU, Vector3(size * rng.randf_range(0.95, 1.25), size * rng.randf_range(0.85, 1.05), size * rng.randf_range(0.95, 1.2)),
		_green(p), _bloom(p, 0.0 if flowers < 0.22 else rng.randf_range(0.35, 0.8))])
	_stamp(p, size * 0.8)


## Grass in clumps everywhere, thick here and thin there; ferns and wild flowers through it in
## drifts, one kind and one colour each.
func meadow(tree: SceneTree) -> void:
	var places: Array = []
	var share := GameSettings.density_scale()
	var step := 2.5
	var n := int(284.0 / step)
	for j in n:
		for i in n:
			var p := Vector2(i + rng.randf(), j + rng.randf()) * step - Vector2(142.0, 142.0)
			var off := TownGround.off(p)
			if off < 0.9 or p.length_squared() > 143.0 * 143.0 or not open_at(p):
				continue
			var thick := drift.get_noise_2dv(p)
			var many := smoothstep(-0.02, 0.16, drift.get_noise_2d(p.x * 1.1 + 200.0, p.y * 1.1))
			# More where it is seen from near, but only a little right beside a street.
			var chance := 0.47 + thick * 0.9 + many * 0.25 + (0.38 if off < 8.0 else 0.0)
			if rng.randf() > (minf(chance, 0.34) if off < 2.3 else chance) * share:
				continue
			var kind := 1 if rng.randf() < (0.5 if thick > 0.10 else 0.12) else 0
			if rng.randf() < many * 0.72:
				kind = _flowers(p)
			elif thick < -0.12 and rng.randf() < 0.5:
				kind = 5
			var bloom := _bloom(p, kind / 8.0)
			var size := rng.randf_range(0.85, 1.25) * (0.72 if off < 2.3 else 1.0)
			places.append([p, rng.randf() * TAU, Vector3(size, size * rng.randf_range(0.85, 1.2), size), TownGround.tints(p)[0], bloom])
		if j % 24 == 23:
			await FrameSlicer.pace(tree)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/town_meadow.gdshader")
	mat.set_shader_parameter("plants", load("res://assets/textures/town/plants.png"))
	mat.set_shader_parameter("fade_at", GRASS_REACH * GameSettings.view_scale())
	_lay("Meadow", _clump_mesh(), places, CELL, GRASS_REACH, mat, false)


## Which flowers grow at `p` (a picture in plants.png): the district's, or one kind to a drift.
func _flowers(p: Vector2) -> int:
	match district(p):
		"lavender": return 4
		"forest": return 6 if hue.get_noise_2dv(p * 3.0) > -0.1 else 5
		"temple": return 6 if hue.get_noise_2dv(p * 3.0) > 0.0 else 2
		"avenue": return 3 if hue.get_noise_2dv(p * 3.0) > 0.0 else 7
		"orchard": return 7 if hue.get_noise_2dv(p * 3.0) > 0.0 else 2
	return [2, 3, 4, 7, 2, 6][int(fposmod(hue.get_noise_2d(p.x * 1.7 + 70.0, p.y * 1.7) * 9.0, 1.0) * 5.99)]


## A bush's green: the meadow's, a shade deeper.
func _green(p: Vector2) -> Color:
	return TownGround.tints(p)[0].darkened(0.06 + rng.randf() * 0.12)


## The colour of the flowers at `p`: one over a whole drift, the district's own or a wild one
## (`a` goes along: what it says is up to the shader).
func _bloom(p: Vector2, a: float) -> Color:
	var h := hue.get_noise_2dv(p) + 0.5
	var c: Color = TownGround.tints(p)[1] if fposmod(h * 7.0, 1.0) < 0.5 else WILD[int(fposmod(h * 11.0, 1.0) * 4.99)]
	return Color(c.r, c.g, c.b, a)


## Lays `places` ([place, turn, size, colour, flowers]) out as one MultiMesh a square of
## `cell` metres (over 100: one for each quarter of the town), drawn to `view` metres past
## its near side.
func _lay(node_name: String, mesh: ArrayMesh, places: Array, cell: float, view: float, mat: ShaderMaterial, shadow: bool) -> void:
	var cells := {}
	for p: Array in places:
		var key := Vector2i((p[0] as Vector2 / cell).round()) if cell < 100.0 else Vector2i((p[0] as Vector2).sign())
		# The corners hold next to nothing: their neighbours take it.
		if absi(key.x) == 2 and absi(key.y) == 2:
			key.y /= 2
		if not cells.has(key):
			cells[key] = []
		cells[key].append(p)
	for key: Vector2i in cells:
		var list: Array = cells[key]
		var middle := Vector2(key) * cell
		var data := PackedFloat32Array()
		data.resize(list.size() * 20)
		var w := 0
		for p: Array in list:
			var size: Vector3 = p[2]
			var c := cos(float(p[1]))
			var s := sin(float(p[1]))
			var tint: Color = p[3]
			var bloom: Color = p[4]
			var row := [c * size.x, 0.0, s * size.z, p[0].x - middle.x, 0.0, size.y, 0.0, 0.0, -s * size.x, 0.0, c * size.z, p[0].y - middle.y, tint.r, tint.g, tint.b, 1.0, bloom.r, bloom.g, bloom.b, bloom.a]
			for v: float in row:
				data[w] = v
				w += 1
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = list.size()
		mm.buffer = data
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "%s_%d_%d" % [node_name, key.x, key.y]
		mmi.multimesh = mm
		mmi.material_override = mat
		mmi.position = Vector3(middle.x, 0, middle.y)
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = view * GameSettings.view_scale() + cell * 0.7
		root.add_child(mmi)


static func _material(open: bool, fade: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/town_leaves.gdshader")
	if open:
		var shader := Shader.new()
		shader.code = "#define SEE_HERO\n" + mat.shader.code
		mat.shader = shader
	mat.set_shader_parameter("fade_at", fade)
	return mat


## Two metres of meadow: small cards strewn over a round patch, each its own way and leaning
## a little outward, so no line of them shows from above.
static func _clump_mesh() -> ArrayMesh:
	var m := TownLeaves.new()
	for i in 6:
		var out := Vector2.from_angle(i * 2.4 + 0.5) * 0.98 * sqrt((i + 0.15) / 6.0)
		m.card(Vector3(out.x, -0.03, out.y), i * 2.05 + 0.4, 0.86 + 0.08 * sin(i * 2.7), 0.86 + 0.10 * cos(i * 1.9), out * 0.24, i % 2, i % 3 == 1)
	return m.mesh()


## A bush: three leafy heads.
static func _bush_mesh() -> ArrayMesh:
	var m := TownLeaves.new()
	m.crown(Vector3(0, 0.46, 0), Vector3(1.32, 1.14, 1.24), 8, 3, 0.0, 10.5, 0.70)
	m.crown(Vector3(0.60, 0.33, 0.12), Vector3(1.06, 0.88, 1.04), 6, 2, 1.3, 10.5, 0.62)
	m.crown(Vector3(-0.58, 0.37, -0.06), Vector3(1.10, 0.94, 1.08), 6, 2, 2.6, 10.5, 0.62)
	return m.mesh()


## A storybook tree one metre tall (its places give its size): a bent trunk, one great cloud
## of leaves over four, a mossy stone among its roots.
static func _tree_mesh() -> ArrayMesh:
	var m := TownLeaves.new()
	m.trunk([Vector3(0, -0.01, 0), Vector3(0.03, 0.13, 0.01), Vector3(0.0, 0.55, 0)], [0.080, 0.045, 0.026], 6)
	m.stone(Vector3(0.10, 0.012, 0.07), Vector3(0.13, 0.10, 0.11), 0.6)
	m.crown(Vector3(0.01, 0.78, 0.0), Vector3(0.50, 0.44, 0.50), 9, 4, 0.0, 34.0, 0.80)
	for i in 4:
		var a := 0.5 + TAU * i / 4.0
		var out := 0.215 + 0.03 * sin(i * 2.3)
		m.crown(Vector3(cos(a) * out, 0.60 + 0.045 * sin(i * 2.9), sin(a) * out), Vector3(0.41, 0.36, 0.41) * (1.0 + 0.11 * cos(i * 1.7)), 7, 3, a, 33.0, 0.92)
	return m.mesh()


## A plainer, rounder one for the belt.
static func _round_tree_mesh() -> ArrayMesh:
	var m := TownLeaves.new()
	m.trunk([Vector3(0, -0.01, 0), Vector3(0.01, 0.40, 0)], [0.070, 0.038], 5)
	m.crown(Vector3(0, 0.63, 0), Vector3(0.70, 0.76, 0.70), 7, 4, 0.0, 26.0, 0.90)
	m.crown(Vector3(0.25, 0.42, 0.10), Vector3(0.46, 0.40, 0.44), 6, 2, 1.0, 26.0, 0.80)
	return m.mesh()
