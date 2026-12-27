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
const GRASS_REACH := 46.0
const BUSH_REACH := 82.0
## The squares one MultiMesh covers: small for what is drawn only from near.
const GRASS_CELL := 48.0
const TREE_CELL := 72.0
const SIDE := 288

var root: Node3D
var rng := RandomNumberGenerator.new()
## Square metres something stands on already.
var taken := PackedByteArray()
var drift := FastNoiseLite.new()
var hue := FastNoiseLite.new()
## Where trees stand (x, z), and the hedges' bushes.
var trunks: Array[Vector2] = []
var _hedge: Array = []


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
	await FrameSlicer.pace(tree)
	hedges()
	bushes()
	await FrameSlicer.pace(tree)
	await meadow(tree)


## Marks the circles that are to stay clear, and what is solid in the town.
func mark(clear: Array[Vector3]) -> void:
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


## Storybook trees: loose groups between the quarters and a belt round the edge of the
## walkable ground with gaps to see the hills through. None within 6 m of a street.
func trees() -> void:
	var places: Array = []
	var body := StaticBody3D.new()
	body.name = "Trunks"
	body.collision_layer = 1
	var many := int(230 * (0.55 + 0.45 * GameSettings.density_scale()))
	for i in many:
		var belt := i % 5 < 2
		var a := rng.randf() * TAU
		var r := rng.randf_range(125.0, 143.0) if belt else sqrt(rng.randf()) * 126.0
		var p := Vector2(cos(a), sin(a)) * r
		if TownGround.off(p) < 6.0 or not open_at(p, 1.6):
			continue
		# Groups: thick where the drift is high, none where it is low.
		if drift.get_noise_2dv(p * 0.8) < (-0.12 if belt else -0.02):
			continue
		var id := district(p)
		# The quarters lay out their own ground: only a guest or two.
		if id != "" and not belt and rng.randf() < 0.55:
			continue
		var crowded := false
		for q in trunks:
			if q.distance_squared_to(p) < (20.0 if belt else 30.0):
				crowded = true
				break
		if crowded:
			continue
		trunks.append(p)
		var own: Array = CROWNS.get(id, GREENS)
		var tint: Color = own[rng.randi() % own.size()] if rng.randf() < 0.75 else GREENS[rng.randi() % 4]
		if id == "" and rng.randf() < 0.2:
			tint = [Color("ffb3cf"), Color("f6d277"), Color("8fd0d0")][rng.randi() % 3]
		tint = tint.lightened(rng.randf() * 0.10).darkened(rng.randf() * 0.06)
		var h := rng.randf_range(6.2, 9.4) * (1.12 if belt else 1.0)
		var wide := h * rng.randf_range(0.88, 1.12)
		places.append([p, rng.randf() * TAU, Vector3(wide, h, wide), tint, Color(1, 1, 1, 0)])
		if TownGround.off(p) < 11.0:
			var shape := CollisionShape3D.new()
			var pillar := CylinderShape3D.new()
			pillar.radius = 0.06 * wide
			pillar.height = 4.0
			shape.shape = pillar
			shape.position = Vector3(p.x, 2.0, p.y)
			body.add_child(shape)
			TownPlan.solids.append([p, pillar.radius])
		_stamp(p, 1.0)
	root.add_child(body)
	_lay("Trees", _tree_mesh(), places, TREE_CELL, TownBuild.FAR, _material(true, 0.0), GameSettings.world_shadows())


## Low flowering hedges along the streets, in runs with gaps between them.
func hedges() -> void:
	var paths := TownPlan.paths()
	for n in paths.size():
		var path := paths[n]
		var run := 0.0
		for i in path.size() - 1:
			var a := path[i]
			var long := a.distance_to(path[i + 1])
			var way := (path[i + 1] - a) / long
			while run < long:
				var on := a + way * run
				run += 1.75
				for s: float in [-1.0, 1.0]:
					var p := on + way.orthogonal() * s * (TownPlan.STREET_HALF + 1.15)
					# 18 m of hedge, then a gap, the two sides out of step.
					if drift.get_noise_2d(on.x * 0.9 + s * 37.0 + n * 11.0, on.y * 0.9) < 0.10 or TownGround.off(p) < 0.85 or TownGround.off(p) > 2.2 or not open_at(p, 0.9):
						continue
					_hedge.append([p, -way.angle() + (PI if rng.randf() < 0.5 else 0.0) + rng.randf_range(-0.12, 0.12), Vector3(1.12, 0.74, 0.86) * rng.randf_range(0.94, 1.08), _green(p), _bloom(p, 1.0)])
					_stamp(p, 0.9)
			run -= long


## Round bushes in blossom: at the trees' feet and in clusters along the streets.
func bushes() -> void:
	var places := _hedge
	var share := GameSettings.density_scale()
	for p in trunks:
		for i in 2:
			var q := p + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(1.3, 2.6)
			if rng.randf() < 0.55 * share and open_at(q, 0.5) and TownGround.off(q) > 1.4:
				places.append([q, rng.randf() * TAU, Vector3.ONE * rng.randf_range(0.7, 1.15), _green(q), _bloom(q, 1.0)])
				_stamp(q, 0.8)
	for i in int(420 * share):
		var p := Vector2(rng.randf_range(-138.0, 138.0), rng.randf_range(-138.0, 138.0))
		var off := TownGround.off(p)
		if off < 1.5 or p.length() > 141.0 or not open_at(p, 0.9) or drift.get_noise_2dv(p * 1.4 + Vector2(60, 0)) < (0.05 if off < 6.0 else 0.18):
			continue
		var size := rng.randf_range(0.75, 1.3) * (0.85 if off < 3.0 else 1.0)
		places.append([p, rng.randf() * TAU, Vector3(size * rng.randf_range(0.9, 1.2), size, size), _green(p), _bloom(p, 1.0 if rng.randf() < 0.75 else 0.0)])
		_stamp(p, 0.9)
	var reach := BUSH_REACH * GameSettings.view_scale()
	_lay("Bushes", _bush_mesh(), places, TREE_CELL, BUSH_REACH, _material(false, reach), false)


## Grass in tufts everywhere, thick here and thin there; flowers through it in drifts, one
## colour each.
func meadow(tree: SceneTree) -> void:
	var places: Array = []
	var share := GameSettings.density_scale()
	var step := 2.7
	var n := int(284.0 / step)
	for j in n:
		for i in n:
			var p := Vector2(i + rng.randf(), j + rng.randf()) * step - Vector2(142.0, 142.0)
			var off := TownGround.off(p)
			if off < 1.0 or p.length_squared() > 143.0 * 143.0 or not open_at(p):
				continue
			var thick := drift.get_noise_2dv(p)
			# More beside the ways, where it is seen from near.
			if rng.randf() > (0.72 + thick * 1.2 + (0.25 if off < 5.0 else 0.0)) * share:
				continue
			var tints := TownGround.tints(p)
			var many := smoothstep(0.02, 0.22, drift.get_noise_2d(p.x * 1.1 + 200.0, p.y * 1.1)) * tints[1].a
			var bloom := _bloom(p, clampf(many * 1.25, 0.0, 1.0))
			var size := rng.randf_range(0.85, 1.25)
			places.append([p, rng.randf() * TAU, Vector3(size, size * rng.randf_range(0.8, 1.25), size), tints[0], bloom])
		if j % 24 == 23:
			await FrameSlicer.pace(tree)
	var reach := GRASS_REACH * GameSettings.view_scale()
	_lay("Meadow", _tuft_mesh(), places, GRASS_CELL, GRASS_REACH, _material(false, reach), false)


## A bush's green: the meadow's, a shade deeper.
func _green(p: Vector2) -> Color:
	return TownGround.tints(p)[0].darkened(0.06 + rng.randf() * 0.12)


## The colour of the flowers at `p`: one over a whole drift, the district's own or a wild one.
func _bloom(p: Vector2, size: float) -> Color:
	var h := hue.get_noise_2dv(p) + 0.5
	var c: Color = TownGround.tints(p)[1] if fposmod(h * 7.0, 1.0) < 0.5 else WILD[int(fposmod(h * 11.0, 1.0) * 4.99)]
	return Color(c.r, c.g, c.b, size)


## Lays `places` ([place, turn, size, colour, flowers]) out as one MultiMesh a square of
## `cell` metres, drawn to `view` metres past its near side.
func _lay(node_name: String, mesh: ArrayMesh, places: Array, cell: float, view: float, mat: ShaderMaterial, shadow: bool) -> void:
	var cells := {}
	for p: Array in places:
		var key := Vector2i(floori(p[0].x / cell), floori(p[0].y / cell))
		if not cells.has(key):
			cells[key] = []
		cells[key].append(p)
	for key: Vector2i in cells:
		var list: Array = cells[key]
		var middle := (Vector2(key) + Vector2(0.5, 0.5)) * cell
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


static func _material(open: bool, reach: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/town_meadow.gdshader")
	if open:
		var shader := Shader.new()
		shader.code = "#define SEE_HERO\n" + mat.shader.code
		mat.shader = shader
	mat.set_shader_parameter("fade_at", reach)
	return mat


## Two and a half metres of meadow: blades in tufts, a few broad leaves, flowers on stems.
static func _tuft_mesh() -> ArrayMesh:
	var m := TownLeaves.new()
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for tuft in 6:
		var a := tuft * 2.4 + 0.4
		var foot := Vector3(cos(a), 0, sin(a)) * 1.15 * sqrt((tuft + 0.4) / 6.0)
		var tall := r.randf_range(0.30, 0.52)
		for b in 4:
			var lean := a * 1.7 + TAU * (b + r.randf() * 0.5) / 4.0
			m.blade(foot + Vector3(cos(lean), 0, sin(lean)) * 0.05, lean, tall * r.randf_range(0.75, 1.15), 0.105, 0.14 + r.randf() * 0.12, r.randf_range(0.92, 1.08))
		if tuft % 2 == 0:
			m.blade(foot, a, 0.22, 0.20, 0.30, 0.90)
	for f in 8:
		var a := f * 2.4
		var foot := Vector3(cos(a), 0, sin(a)) * 1.2 * sqrt((f + 0.5) / 8.0)
		m.bloom(foot, r.randf_range(0.26, 0.48), r.randf_range(0.115, 0.165), a * 1.9, r.randf_range(0.95, 1.12), f / 8.0)
	return m.mesh()


## A bush: three leafy heads with blossom on them, a mossy stone and two ferns at its foot.
static func _bush_mesh() -> ArrayMesh:
	var m := TownLeaves.new()
	m.crown(Vector3(0, 0.50, 0), Vector3(1.30, 1.18, 1.22), 9, 6, 0.0, 9.0)
	m.crown(Vector3(0.60, 0.34, 0.12), Vector3(1.02, 0.86, 1.0), 8, 5, 1.3, 9.0)
	m.crown(Vector3(-0.58, 0.38, -0.06), Vector3(1.06, 0.92, 1.04), 8, 5, 2.6, 9.0)
	for i in 13:
		var a := i * 2.4
		var b := 0.30 + 0.95 * float(i) / 13.0
		var way := Vector3(cos(a) * sin(b), cos(b), sin(a) * sin(b))
		var at := Vector3(way.x * 1.10, 0.46 + way.y * 0.64, way.z * 0.66)
		if absf(at.x) > 0.45:
			at.y -= 0.12
		m.blossom(at, way, 0.125 + 0.03 * sin(i * 1.7), i / 13.0)
	m.stone(Vector3(0.72, 0.09, 0.62), Vector3(0.52, 0.36, 0.42), 0.6)
	for i in 6:
		m.blade(Vector3(-0.55, 0, 0.55), 0.6 + i * 0.75, 0.30, 0.15, 0.30, 0.86)
	return m.mesh()


## A storybook tree one metre tall (its places give its size): a bent trunk with roots, six
## clouds of leaves.
static func _tree_mesh() -> ArrayMesh:
	var m := TownLeaves.new()
	m.trunk([Vector3(0, -0.01, 0), Vector3(0.035, 0.12, 0.01), Vector3(0.01, 0.30, -0.015), Vector3(-0.02, 0.50, 0.0), Vector3(0.0, 0.68, 0)], [0.085, 0.050, 0.042, 0.034, 0.012])
	m.trunk([Vector3(0.0, 0.34, 0.0), Vector3(0.10, 0.46, 0.05), Vector3(0.17, 0.56, 0.08)], [0.026, 0.020, 0.010])
	m.trunk([Vector3(0.0, 0.38, 0.0), Vector3(-0.09, 0.50, -0.05), Vector3(-0.15, 0.57, -0.08)], [0.024, 0.018, 0.010])
	m.crown(Vector3(0.01, 0.80, 0.0), Vector3(0.46, 0.40, 0.46), 9, 6, 0.0, 13.0)
	for i in 5:
		var a := 0.5 + TAU * i / 5.0
		var out := 0.205 + 0.03 * sin(i * 2.3)
		m.crown(Vector3(cos(a) * out, 0.605 + 0.05 * sin(i * 2.9), sin(a) * out), Vector3.ONE * (0.335 + 0.045 * cos(i * 1.7)), 8, 5, a, 10.0)
	return m.mesh()
