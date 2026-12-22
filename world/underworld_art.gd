class_name UnderworldArt
extends RefCounted

const SHADER := preload("res://shaders/underworld.gdshader")
const RADIUS := 55.5

const GROUND := 0
const LAVA := 1
const SOULS := 2
const GLOW := 3
const FAR := 4
const FLAME := 5
const IRON := 6
const SEA := 7

const OBSIDIAN := Color("352b42")
const OBSIDIAN_DEEP := Color("241c30")
const ASH := Color("5f5662")
const ASH_PALE := Color("726670")
const COURT := Color("45324a")
const COURT_BAND := Color("6c4f5c")
const STONE := Color("584b5e")
const STONE_DARK := Color("3c3244")
const IRON_TONE := Color("4e4556")
const COPPER := Color("d27a3c")
const COPPER_DARK := Color("9a5028")
const BONE := Color("eadfc8")
const BONE_SHADE := Color("bfb098")
const EMBER := Color("ff7a2a")
const FIRE := Color("ff8a2e")
const BLOOD := Color("b3202a")
const SOUL := Color("86f5e0")
const SOUL_WATER := Color("3fb8ad")
const LAVA_TONE := Color("ff5a1c")
const THORN := Color("e8d8dc")

const SOUL_RIVER := [Vector2(-58, 22), Vector2(-46, 20.4), Vector2(-34, 19.4), Vector2(-22, 20.6), Vector2(-10, 19.6), Vector2(0, 20),
	Vector2(10, 20.6), Vector2(22, 19.4), Vector2(34, 20.6), Vector2(46, 19.6), Vector2(58, 21.5)]
const SOUL_WIDTH := 4.4

const LAVA_RIVERS := [
	[Vector2(-16.5, -38.5), Vector2(-25, -42), Vector2(-34, -41), Vector2(-42, -37), Vector2(-50, -29)],
	[Vector2(16.5, -38.5), Vector2(25, -42), Vector2(34, -41), Vector2(42, -37), Vector2(50, -29)],
	[Vector2(-9, 39), Vector2(-10.5, 45), Vector2(-9.5, 50), Vector2(-12.5, 57)],
	[Vector2(9, 39), Vector2(10.5, 45), Vector2(9.5, 50), Vector2(12.5, 57)],
]
const LAVA_WIDTH := 2.6

const MOAT_RADIUS := 18.2
const MOAT_WIDTH := 2.6

const GATE := Vector3(0, 0, -72)

static var _materials: Dictionary = {}


static func layout(_zone_id: StringName = &"underworld") -> Dictionary:
	return {"spawn": Vector3(0, 0, 46), "boss_pos": Vector3(0, 0, -30), "exit": Vector3(0, 0, -48),
		"camp_positions": [Vector2(-24, 32), Vector2(24, 32), Vector2(-42, 8), Vector2(42, 8), Vector2(-15, 8), Vector2(-31, -19), Vector2(31, -19), Vector2(15, 8)],
		"paths": [PackedVector2Array([Vector2(0, 50), Vector2(0, 32), Vector2(0, 8), Vector2(0, -6), Vector2(0, -30)]),
			PackedVector2Array([Vector2(-24, 32), Vector2(0, 32), Vector2(24, 32)]),
			PackedVector2Array([Vector2(-42, 8), Vector2(-15, 8), Vector2(0, 8), Vector2(15, 8), Vector2(42, 8)]),
			PackedVector2Array([Vector2(-31, -19), Vector2(-14, -11), Vector2(0, -6), Vector2(14, -11), Vector2(31, -19)])]}


static func sign_spot() -> Vector3:
	return (layout().spawn as Vector3) + Vector3(6.4, 0, -2.6)


static func build(parent: Node3D, _zone_id: StringName = &"underworld", tree: SceneTree = null) -> void:
	var root := Node3D.new()
	root.name = "UnderworldArt"
	parent.add_child(root)
	var rng := RandomNumberGenerator.new()
	rng.seed = 66013
	var c := {"root": root, "batches": {}, "special": {}, "colliders": [], "layout": layout(), "index": 7, "rng": rng}
	_register_shapes()
	await _ground(root, tree)
	await FrameSlicer.pace(tree)
	_rim(c)
	_rivers(c)
	await FrameSlicer.pace(tree)
	_entrance(c)
	_ways(c)
	_court(c)
	await FrameSlicer.pace(tree)
	_gate(c)
	_camps(c)
	await FrameSlicer.pace(tree)
	_scatter(c)
	_chains(c)
	await _flush(c, tree)
	StarRegionArt._add_colliders(c)
	root.set_meta("zone_id", &"underworld")
	root.set_meta("flat_walkable_radius", RADIUS)
	root.set_meta("no_dynamic_lights", true)
	root.set_meta("opaque_water_and_clouds", true)
	root.set_meta("art_layout_version", 1)


static func _mat(mode: int) -> ShaderMaterial:
	if not _materials.has(mode):
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter("mode", mode)
		_materials[mode] = material
	return _materials[mode]


static func _mesh(root: Node3D, st: SurfaceTool, mode: int, label: String) -> void:
	StarRegionArt._mesh_node(root, st, _mat(mode), label)


static func _put(c: Dictionary, kind: String, p: Vector3, size: Vector3, col: Color, rot := Vector3.ZERO, mode := IRON) -> void:
	_xf(c, kind, Transform3D(Basis.from_euler(rot) * Basis.from_scale(size), p), col, mode)


static func _xf(c: Dictionary, kind: String, transform: Transform3D, col: Color, mode: int) -> void:
	var key := "%s:%d" % [kind, mode]
	if not c.special.has(key):
		c.special[key] = {"kind": kind, "mode": mode, "transforms": [], "colors": []}
	c.special[key].transforms.append(transform)
	c.special[key].colors.append(col)


static func _flush(c: Dictionary, tree: SceneTree = null) -> void:
	var root: Node3D = c.root
	var instances := 0
	for key in c.special:
		await FrameSlicer.pace(tree)
		var batch: Dictionary = c.special[key]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = StarRegionArt._shape(batch.kind)
		multi.instance_count = batch.transforms.size()
		for i in multi.instance_count:
			multi.set_instance_transform(i, batch.transforms[i])
			multi.set_instance_color(i, batch.colors[i])
		var node := MultiMeshInstance3D.new()
		node.name = String(key).replace(":", "_")
		node.multimesh = multi
		node.material_override = _mat(int(batch.mode))
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(node)
		instances += multi.instance_count
	var surfaces := 0
	for child in root.get_children():
		if child is MultiMeshInstance3D or child is MeshInstance3D:
			surfaces += 1
	root.set_meta("batched_instances", instances)
	root.set_meta("surface_count", surfaces)
	root.set_meta("collision_count", c.colliders.size())


static func _seg(c: Dictionary, a: Vector3, b: Vector3, radius: float, col: Color, mode := IRON) -> void:
	_xf(c, "pillar", Transform3D(_along(a, b, radius * 2.0, (b - a).length()), (a + b) * 0.5), col, mode)


static func _along(a: Vector3, b: Vector3, width: float, length: float) -> Basis:
	var up := (b - a).normalized()
	var right := up.cross(Vector3.FORWARD)
	if right.length_squared() < 0.01:
		right = up.cross(Vector3.RIGHT)
	right = right.normalized()
	return Basis(right * width, up * length, right.cross(up) * width)


static func _chain(c: Dictionary, a: Vector3, b: Vector3, thick: float, sag: float, col: Color) -> void:
	var count := maxi(2, int(ceil((b - a).length() / (thick * 3.2))))
	var previous := a
	for i in range(1, count + 1):
		var t := float(i) / float(count)
		var point := a.lerp(b, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t)
		_xf(c, "uw_chain", Transform3D(_along(previous, point, thick * 2.0, (point - previous).length()), (previous + point) * 0.5), col, IRON)
		previous = point


static func _solid(c: Dictionary, p: Vector3, radius: float) -> void:
	if Vector2(p.x, p.z).length() < 54.0:
		c.colliders.append(Vector3(p.x, p.z, radius))


static func _lava_distance(xz: Vector2) -> float:
	var d := 1000.0
	for river in LAVA_RIVERS:
		for i in river.size() - 1:
			var a: Vector2 = river[i]
			var b: Vector2 = river[i + 1]
			var delta := b - a
			var t := clampf((xz - a).dot(delta) / delta.length_squared(), 0.0, 1.0)
			d = minf(d, xz.distance_to(a + delta * t))
	d -= LAVA_WIDTH * 0.5
	var boss: Vector3 = layout().boss_pos
	return minf(d, absf(xz.distance_to(Vector2(boss.x, boss.z)) - MOAT_RADIUS) - MOAT_WIDTH * 0.5)


static func _soul_distance(xz: Vector2) -> float:
	var d := 1000.0
	for i in SOUL_RIVER.size() - 1:
		var a: Vector2 = SOUL_RIVER[i]
		var b: Vector2 = SOUL_RIVER[i + 1]
		var delta := b - a
		var t := clampf((xz - a).dot(delta) / delta.length_squared(), 0.0, 1.0)
		d = minf(d, xz.distance_to(a + delta * t))
	return d - SOUL_WIDTH * 0.5


static func _clear(c: Dictionary, xz: Vector2, radius: float, tall := 0.0) -> bool:
	var info: Dictionary = c.layout
	if xz.length() > 53.0 - radius:
		return false
	if StarRegionArt._path_distance(xz, info.paths) < radius + 3.7:
		return false
	for camp in info.camp_positions:
		if xz.distance_to(camp) < radius + 9.6:
			return false
	var boss: Vector3 = info.boss_pos
	var spawn: Vector3 = info.spawn
	if xz.distance_to(Vector2(boss.x, boss.z)) < radius + 20.6 or xz.distance_to(Vector2(spawn.x, spawn.z)) < radius + 8.0:
		return false
	var stele := sign_spot()
	if xz.distance_to(Vector2(stele.x, stele.z)) < radius + 2.0:
		return false
	if _lava_distance(xz) < radius + 0.5 or _soul_distance(xz) < radius + 0.5:
		return false
	for collision in c.colliders:
		if xz.distance_to(Vector2(collision.x, collision.y)) < radius + collision.z + 1.2:
			return false
	if tall > 4.0:
		for t in [0.3, 0.6, 0.9]:
			var q := xz + Vector2(tall * float(t), 0)
			if StarRegionArt._path_distance(q, info.paths) < 2.4:
				return false
			for camp in info.camp_positions:
				if q.distance_to(camp) < 8.4:
					return false
			if q.distance_to(Vector2(boss.x, boss.z)) < 15.0:
				return false
	return true


static func _ground_color(xz: Vector2, info: Dictionary) -> Color:
	var r := xz.length()
	var grain := sin(xz.x * 0.31 + sin(xz.y * 0.19) * 2.1) * sin(xz.y * 0.27 - xz.x * 0.09)
	var col := OBSIDIAN.lerp(OBSIDIAN_DEEP, 0.5 + 0.5 * grain)
	col = col.lerp(Color("5a3040"), 0.22 * (0.5 + 0.5 * sin(xz.x * 0.06 - xz.y * 0.05)))
	var paved := 1.0 - smoothstep(2.6, 3.5, StarRegionArt._path_distance(xz, info.paths))
	var band := 0.0
	for camp in info.camp_positions:
		var d := xz.distance_to(camp)
		paved = maxf(paved, 1.0 - smoothstep(8.6, 9.6, d))
		band = maxf(band, 1.0 - smoothstep(0.0, 0.45, absf(d - 8.9)))
	var spawn: Vector3 = info.spawn
	var ds := xz.distance_to(Vector2(spawn.x, spawn.z))
	paved = maxf(paved, 1.0 - smoothstep(6.6, 7.6, ds))
	var boss: Vector3 = info.boss_pos
	var db := xz.distance_to(Vector2(boss.x, boss.z))
	var court := 1.0 - smoothstep(15.0, 15.8, db)
	var ash := ASH.lerp(ASH_PALE, 0.5 + 0.5 * sin(xz.x * 0.9 + xz.y * 0.4) * sin(xz.y * 0.8))
	col = col.lerp(ash, paved)
	col = col.lerp(ASH.darkened(0.3), band * 0.7)
	var tiles := COURT.lerp(COURT_BAND, maxf(1.0 - smoothstep(0.0, 0.5, absf(db - 14.2)), 1.0 - smoothstep(0.0, 0.35, absf(db - 7.0))))
	col = col.lerp(tiles, court)
	var heat := (1.0 - smoothstep(0.0, 5.5, _lava_distance(xz))) * 0.95
	heat = maxf(heat, smoothstep(47.0, 55.5, r) * 0.8)
	var patch := smoothstep(0.3, 0.85, sin(xz.x * 0.11 + 1.7) * sin(xz.y * 0.13 - 0.6) + 0.35 * sin(xz.x * 0.37 + xz.y * 0.29))
	heat = maxf(heat, 0.2 + patch * 0.5)
	heat *= (1.0 - paved * 0.92) * (1.0 - court)
	var cold := 1.0 - smoothstep(0.0, 5.0, _soul_distance(xz))
	col = col.lerp(Color("36606a"), cold * 0.55 * (1.0 - paved))
	heat *= 1.0 - cold
	col.a = 1.0 - clampf(heat, 0.0, 1.0)
	return col


static func _ground(root: Node3D, tree: SceneTree = null) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var info := layout()
	var rings := 44
	var sectors := 144
	var shade := {}
	for r in rings:
		await FrameSlicer.pace(tree)
		for s in sectors:
			var points: Array[Vector3] = []
			var keys: Array[Vector2i] = []
			for q in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var radius := float(r + q.x) / float(rings) * RADIUS
				var angle := TAU * float(s + q.y) / float(sectors)
				points.append(Vector3(cos(angle) * radius, 0.0, sin(angle) * radius))
				keys.append(Vector2i(r + q.x, (s + q.y) % sectors))
			for corner in [0, 2, 1, 0, 3, 2]:
				var p: Vector3 = points[corner]
				var key: Vector2i = keys[corner]
				if not shade.has(key):
					shade[key] = _ground_color(Vector2(p.x, p.z), info)
				st.set_color(shade[key])
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(p.x, p.z) * 0.12)
				st.add_vertex(p)
	_mesh(root, st, GROUND, "UnderworldGround")
	var body := StaticBody3D.new()
	body.name = "UnderworldGroundCollision"
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = RADIUS
	cylinder.height = 1.0
	shape.shape = cylinder
	shape.position.y = -0.5
	body.add_child(shape)
	root.add_child(body)


static func _rim(c: Dictionary) -> void:
	var root: Node3D = c.root
	var rng: RandomNumberGenerator = c.rng
	var cliff := SurfaceTool.new()
	cliff.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sea := SurfaceTool.new()
	sea.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 72
	for i in n:
		var a := TAU * float(i) / float(n)
		var b := TAU * float(i + 1) / float(n)
		var da := Vector3(cos(a), 0, sin(a))
		var db := Vector3(cos(b), 0, sin(b))
		var top := STONE_DARK.darkened(0.1 + 0.08 * float(i % 3))
		var foot := Color("7a2a1c")
		StarRegionArt._triangle(cliff, da * RADIUS, db * (RADIUS + 1.6) + Vector3(0, -3.0, 0), db * RADIUS, top, foot, top)
		StarRegionArt._triangle(cliff, da * RADIUS, da * (RADIUS + 1.6) + Vector3(0, -3.0, 0), db * (RADIUS + 1.6) + Vector3(0, -3.0, 0), top, foot, foot)
		var near := LAVA_TONE
		var far := Color("b8301a")
		var y := Vector3(0, -2.6, 0)
		StarRegionArt._triangle(sea, da * 52.0 + y, db * 170.0 + y, db * 52.0 + y, near, far, near)
		StarRegionArt._triangle(sea, da * 52.0 + y, da * 170.0 + y, db * 170.0 + y, near, far, far)
	_mesh(root, cliff, IRON, "UnderworldCliff")
	_mesh(root, sea, SEA, "UnderworldLavaSea")
	var ranges := SurfaceTool.new()
	ranges.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in 2:
		var distance := 118.0 + 34.0 * float(layer)
		var peaks := 34 + 10 * layer
		for i in peaks:
			var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / float(peaks)
			var half := TAU / float(peaks) * rng.randf_range(0.75, 1.25)
			var height := rng.randf_range(16.0, 34.0) + 12.0 * float(layer)
			height *= 1.0 + 0.5 * maxf(0.0, -sin(a))
			var crest := Color("1c070c") if layer == 0 else Color("2c0a10")
			var foot := Color("7a1c14") if layer == 0 else Color("56120f")
			var left := Vector3(cos(a - half), 0, sin(a - half)) * distance + Vector3(0, -3, 0)
			var right := Vector3(cos(a + half), 0, sin(a + half)) * distance + Vector3(0, -3, 0)
			var apex := Vector3(cos(a + half * rng.randf_range(-0.4, 0.4)), 0, sin(a)) * distance + Vector3(0, height, 0)
			StarRegionArt._triangle(ranges, left, apex, right, foot, crest, foot)
	_mesh(root, ranges, FAR, "UnderworldRanges")
	var count := 30 if GameSettings.quality >= 1 else 18
	for i in count:
		var a := TAU * (float(i) + rng.randf_range(-0.25, 0.25)) / float(count)
		if absf(angle_difference(a, -PI * 0.5)) < 0.42:
			continue
		var east := 0.5 + 0.5 * cos(a)
		var distance := rng.randf_range(58.5, 64.0)
		var height := lerpf(rng.randf_range(5.0, 8.0), rng.randf_range(11.0, 20.0), east)
		var p := Vector3(cos(a) * distance, -2.8, sin(a) * distance)
		_put(c, "uw_spire", p, Vector3(height * 0.42, height + 2.8, height * 0.42), OBSIDIAN.lerp(Color("6a3a48"), rng.randf() * 0.5), Vector3(0, rng.randf() * TAU, 0))
		if i % 2 == 0:
			_put(c, "uw_spire", p + Vector3(cos(a + 1.3) * 3.0, 0, sin(a + 1.3) * 3.0), Vector3(height * 0.22, height * 0.5 + 2.8, height * 0.22), OBSIDIAN_DEEP.lightened(0.08), Vector3(0, rng.randf() * TAU, 0))


static func _smooth(points: Array, steps := 5) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in points.size() - 1:
		var p0: Vector2 = points[maxi(i - 1, 0)]
		var p1: Vector2 = points[i]
		var p2: Vector2 = points[i + 1]
		var p3: Vector2 = points[mini(i + 2, points.size() - 1)]
		for k in steps:
			var t := float(k) / float(steps)
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t * t * t))
	out.append(points[points.size() - 1])
	return out


static func _flow(c: Dictionary, points: Array, width: float, col: Color, mode: int, label: String) -> void:
	var run := _smooth(points)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	var along: Array[float] = []
	var travelled := 0.0
	for i in run.size():
		var previous: Vector2 = run[maxi(0, i - 1)]
		var following: Vector2 = run[mini(run.size() - 1, i + 1)]
		var delta := (following - previous).normalized()
		if i > 0:
			travelled += run[i].distance_to(run[i - 1])
		var half := width * 0.5 * (1.0 + 0.14 * sin(travelled * 0.33))
		var side := Vector2(-delta.y, delta.x) * half
		left.append(Vector3(run[i].x - side.x, 0.06, run[i].y - side.y))
		right.append(Vector3(run[i].x + side.x, 0.06, run[i].y + side.y))
		along.append(travelled * 0.5)
	for i in run.size() - 1:
		for corner in [[left[i], along[i], 0.0], [right[i + 1], along[i + 1], 1.0], [left[i + 1], along[i + 1], 0.0],
				[left[i], along[i], 0.0], [right[i], along[i], 1.0], [right[i + 1], along[i + 1], 1.0]]:
			st.set_color(col)
			st.set_uv(Vector2(corner[1], corner[2]))
			st.add_vertex(corner[0])
	_mesh(c.root, st, mode, label)


static func _rivers(c: Dictionary) -> void:
	var info: Dictionary = c.layout
	var boss: Vector3 = info.boss_pos
	_flow(c, SOUL_RIVER, SOUL_WIDTH, SOUL_WATER, SOULS, "UnderworldSoulRiver")
	for i in LAVA_RIVERS.size():
		_flow(c, LAVA_RIVERS[i], LAVA_WIDTH, LAVA_TONE, LAVA, "UnderworldLava%d" % i)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 72
	var inner := MOAT_RADIUS - MOAT_WIDTH * 0.5
	var outer := MOAT_RADIUS + MOAT_WIDTH * 0.5
	for i in n:
		var a := -PI * 0.5 + TAU * float(i) / float(n)
		var b := -PI * 0.5 + TAU * float(i + 1) / float(n)
		var ua := float(i) / float(n) * TAU * MOAT_RADIUS * 0.5
		var ub := float(i + 1) / float(n) * TAU * MOAT_RADIUS * 0.5
		var da := Vector3(cos(a), 0, sin(a))
		var db := Vector3(cos(b), 0, sin(b))
		var y := Vector3(boss.x, 0.06, boss.z)
		for corner in [[da * inner, ua, 0.0], [db * outer, ub, 1.0], [db * inner, ub, 0.0], [da * inner, ua, 0.0], [da * outer, ua, 1.0], [db * outer, ub, 1.0]]:
			st.set_color(LAVA_TONE)
			st.set_uv(Vector2(corner[1], corner[2]))
			st.add_vertex((corner[0] as Vector3) + y)
	_mesh(c.root, st, LAVA, "UnderworldMoat")
	for s in [-1.0, 1.0]:
		var spring := Vector3(s * 9.0, 0.07, 38.4)
		_put(c, "disc", spring, Vector3(3.6, 1, 3.4), Color("d8561a"), Vector3.ZERO, GLOW)
		for k in 7:
			var a := TAU * float(k) / 7.0 + 0.3
			_put(c, "rock", spring + Vector3(cos(a) * 2.5, 0.15, sin(a) * 2.3), Vector3(1.5, 0.7, 1.1), STONE_DARK, Vector3(0, a, 0))
	var bridge := Vector3(0, 0, 20)
	_put(c, "box", bridge + Vector3(0, 0.06, 0), Vector3(5.6, 0.16, 7.6), BONE_SHADE)
	for k in 6:
		_put(c, "box", bridge + Vector3(0, 0.15, -3.1 + 1.24 * float(k)), Vector3(5.2, 0.05, 0.9), BONE if k % 2 == 0 else BONE_SHADE.lightened(0.06))
	for s in [-1.0, 1.0]:
		for k in 4:
			var z := -3.0 + 2.0 * float(k)
			_put(c, "uw_tusk", bridge + Vector3(s * 3.3, 0, z), Vector3(1.7, 2.6 + 0.5 * float(k % 2), 1.7), BONE, Vector3(0, PI if s > 0.0 else 0.0, 0))
		_put(c, "uw_skull", bridge + Vector3(s * 3.4, 0.0, 4.4), Vector3.ONE * 1.1, BONE, Vector3(0, 0, 0))
		_solid(c, bridge + Vector3(s * 3.4, 0, 4.4), 0.6)
		_solid(c, bridge + Vector3(s * 3.4, 0, -3.6), 0.5)
	var span := Vector3(boss.x, 0, boss.z + MOAT_RADIUS)
	_put(c, "box", span + Vector3(0, 0.08, 0), Vector3(6.0, 0.2, 4.6), IRON_TONE)
	for s in [-1.0, 1.0]:
		_put(c, "box", span + Vector3(s * 2.9, 0.22, 0), Vector3(0.3, 0.2, 4.6), COPPER_DARK)
		for z in [-2.1, 1.7]:
			var post := span + Vector3(s * 3.2, 0, z)
			_put(c, "pillar", post + Vector3(0, 0.8, 0), Vector3(0.36, 1.6, 0.36), STONE_DARK)
			_put(c, "crystal", post + Vector3(0, 1.85, 0), Vector3(0.34, 0.6, 0.34), EMBER, Vector3.ZERO, GLOW)
			_solid(c, post, 0.4)
		_chain(c, span + Vector3(s * 3.2, 1.5, -2.1), span + Vector3(s * 3.2, 1.5, 1.7), 0.16, 0.45, IRON_TONE.lightened(0.15))


static func _lantern(c: Dictionary, p: Vector3, h: float, yaw: float, light := SOUL) -> void:
	var basis := Basis(Vector3.UP, yaw)
	_put(c, "uw_lantern", p, Vector3.ONE * h, IRON_TONE, Vector3(0, yaw, 0))
	_put(c, "willow_frond", p + basis * Vector3(0.22 * h, 0.71 * h, 0), Vector3(0.15, 0.2, 0.15) * h, light, Vector3.ZERO, GLOW)
	_solid(c, p, 0.3)


static func _brazier(c: Dictionary, p: Vector3, h: float, bowl: float, fire := FIRE) -> void:
	_put(c, "pillar", p + Vector3(0, h * 0.5, 0), Vector3(bowl * 0.34, h, bowl * 0.34), STONE_DARK)
	_put(c, "pillar", p + Vector3(0, 0.12, 0), Vector3(bowl * 0.8, 0.24, bowl * 0.8), STONE)
	_put(c, "uw_cauldron", p + Vector3(0, h - bowl * 0.1, 0), Vector3.ONE * bowl, COPPER)
	_put(c, "disc", p + Vector3(0, h + bowl * 0.42, 0), Vector3.ONE * bowl * 0.8, fire.lightened(0.2), Vector3.ZERO, GLOW)
	_put(c, "uw_flame", p + Vector3(0, h + bowl * 0.4, 0), Vector3(bowl * 0.75, bowl * 1.5, bowl * 0.75), fire, Vector3.ZERO, FLAME)
	_solid(c, p, bowl * 0.45)


static func _cauldron(c: Dictionary, p: Vector3, d: float, yaw: float) -> void:
	_put(c, "uw_cauldron", p, Vector3(d, d * 0.9, d), COPPER, Vector3(0, yaw, 0))
	_put(c, "disc", p + Vector3(0, d * 0.47, 0), Vector3.ONE * d * 0.86, Color("ffa63c"), Vector3.ZERO, GLOW)
	for k in 3:
		var a := yaw + TAU * float(k) / 3.0
		_put(c, "willow_frond", p + Vector3(cos(a) * d * 0.2, d * 0.47, sin(a) * d * 0.2), Vector3.ONE * d * (0.12 + 0.03 * float(k)), Color("ffd070"), Vector3.ZERO, GLOW)
	for k in 6:
		var a := yaw + TAU * (float(k) + 0.5) / 6.0
		_put(c, "uw_flame", p + Vector3(cos(a) * d * 0.44, 0, sin(a) * d * 0.44), Vector3(d * 0.24, d * (0.34 + 0.08 * float(k % 2)), d * 0.24), FIRE, Vector3.ZERO, FLAME)
	_put(c, "disc", p + Vector3(0, 0.05, 0), Vector3.ONE * d * 1.3, Color("4a1408"), Vector3.ZERO, GLOW)
	_solid(c, p, d * 0.5 + 0.1)


static func _arch(c: Dictionary, p: Vector3, yaw: float, width: float, height: float, col: Color) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for s in [-1.0, 1.0]:
		var foot := p + basis * Vector3(s * width * 0.5, 0, 0)
		_put(c, "uw_tusk", foot, Vector3(width, height, width), col, Vector3(0, yaw + (PI if s > 0.0 else 0.0), 0))
		_put(c, "rock", foot + Vector3(0, 0.2, 0), Vector3(width * 0.2, 0.7, width * 0.2), STONE_DARK)
		_solid(c, foot, width * 0.07 + 0.25)


static func _skull(c: Dictionary, p: Vector3, s: float, yaw: float, eyes := EMBER) -> void:
	var basis := Basis(Vector3.UP, yaw)
	_put(c, "uw_skull", p, Vector3.ONE * s, BONE, Vector3(0, yaw, 0))
	for side in [-1.0, 1.0]:
		_put(c, "willow_frond", p + basis * Vector3(side * 0.17 * s, 0.6 * s, 0.36 * s), Vector3.ONE * s * 0.13, eyes, Vector3.ZERO, GLOW)


static func _thorn_tree(c: Dictionary, p: Vector3, h: float, yaw: float) -> void:
	_put(c, "uw_thorn", p, Vector3(h * 0.9, h, h * 0.9), THORN, Vector3(0, yaw, 0))
	_solid(c, p, 0.45)


static func _entrance(c: Dictionary) -> void:
	var info: Dictionary = c.layout
	var spawn: Vector3 = info.spawn
	for k in 2:
		var r := 2.8 + 2.3 * float(k)
		var n := 8 + 6 * k
		for i in n:
			var a := TAU * (float(i) + 0.5 * float(k)) / float(n)
			_put(c, "box", spawn + Vector3(cos(a) * r, 0.03, sin(a) * r), Vector3(1.9, 0.06, TAU * r / float(n) * 0.9), (STONE if (i + k) % 2 == 0 else STONE_DARK.lightened(0.1)), Vector3(0, -a, 0))
	_put(c, "disc", spawn + Vector3(0, 0.07, 0), Vector3(2.8, 1, 2.8), STONE_DARK)
	_put(c, "disc", spawn + Vector3(0, 0.085, 0), Vector3(1.5, 1, 1.5), Color("c8401c"), Vector3.ZERO, GLOW)
	var gate := spawn + Vector3(0, 0, -8.4)
	_arch(c, gate, 0.0, 8.6, 7.4, BONE)
	_arch(c, gate + Vector3(0, 0, 0.9), 0.0, 10.4, 5.6, BONE_SHADE)
	_skull(c, gate + Vector3(0, 6.6, 0.1), 1.9, 0.0)
	for s in [-1.0, 1.0]:
		_brazier(c, spawn + Vector3(s * 6.6, 0, -5.4), 1.7, 1.3)
		_lantern(c, spawn + Vector3(s * 5.4, 0, 4.2), 3.2, PI * 0.5 + s * PI * 0.5)
	var stele := sign_spot()
	_put(c, "box", stele + Vector3(0, 0.2, 0), Vector3(2.4, 0.4, 1.1), STONE_DARK)
	_put(c, "box", stele + Vector3(0, 1.6, 0), Vector3(1.7, 2.4, 0.4), OBSIDIAN.lightened(0.05))
	_put(c, "box", stele + Vector3(0, 1.6, 0.22), Vector3(1.3, 1.9, 0.05), Color("7a1c20"))
	_put(c, "crystal", stele + Vector3(0, 3.2, 0), Vector3(0.5, 0.9, 0.5), EMBER, Vector3.ZERO, GLOW)
	for s in [-1.0, 1.0]:
		_put(c, "uw_tusk", stele + Vector3(s * 1.15, 0, 0), Vector3(1.2, 3.3, 1.2), BONE, Vector3(0, PI if s > 0.0 else 0.0, 0))
	c.colliders.append(Vector3(stele.x, stele.z, 1.0))


static func _ways(c: Dictionary) -> void:
	var info: Dictionary = c.layout
	for z in [28.0, 13.5, 2.5]:
		for s in [-1.0, 1.0]:
			_lantern(c, Vector3(s * 4.3, 0, z), 3.3, PI * 0.5 + s * PI * 0.5)
	for x in [-34.0, -28.0, 28.0, 34.0]:
		_lantern(c, Vector3(x, 0, 3.8), 3.0, PI * 0.5)
	for x in [-12.0, 12.0]:
		_lantern(c, Vector3(x, 0, 27.8), 3.0, PI * 0.5)
	for s in [-1.0, 1.0]:
		_lantern(c, Vector3(s * 8.0, 0, -13.4), 3.0, PI * 0.5 - s * 0.4, EMBER.lightened(0.25))
		_lantern(c, Vector3(s * 21.0, 0, -19.6), 3.0, PI * 0.5 - s * 0.4, EMBER.lightened(0.25))
	var boss: Vector3 = info.boss_pos
	var arch := Vector3(boss.x, 0, boss.z + MOAT_RADIUS + 9.0)
	_arch(c, arch, 0.0, 9.0, 6.6, BONE)
	_skull(c, arch + Vector3(0, 5.9, 0.1), 1.6, 0.0)


static func _court(c: Dictionary) -> void:
	var info: Dictionary = c.layout
	var boss: Vector3 = info.boss_pos
	for i in 48:
		var a := TAU * float(i) / 48.0
		if i % 2 == 0:
			_put(c, "box", boss + Vector3(cos(a) * 11.0, 0.03, sin(a) * 11.0), Vector3(0.22, 0.05, 1.2), IRON_TONE.lightened(0.1), Vector3(0, -a, 0))
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		_put(c, "box", boss + Vector3(cos(a) * 4.6, 0.03, sin(a) * 4.6), Vector3(3.6, 0.05, 0.2), IRON_TONE.lightened(0.1), Vector3(0, -a, 0))
		_put(c, "disc", boss + Vector3(cos(a) * 12.6, 0.04, sin(a) * 12.6), Vector3(0.9, 1, 0.9), SOUL.darkened(0.25), Vector3.ZERO, GLOW)
	_put(c, "disc", boss + Vector3(0, 0.035, 0), Vector3(3.4, 1, 3.4), IRON_TONE.darkened(0.1))
	for i in 12:
		var a := PI * 0.5 + TAU * float(i) / 12.0
		if i == 0:
			continue
		_brazier(c, boss + Vector3(cos(a) * 16.2, 0, sin(a) * 16.2), 1.5 if i % 2 == 0 else 2.3, 1.2 if i % 2 == 0 else 1.5)


static func _gate(c: Dictionary) -> void:
	var info: Dictionary = c.layout
	var boss: Vector3 = info.boss_pos
	var g := GATE
	_put(c, "pillar", g + Vector3(0, -1.4, 0), Vector3(40, 5.2, 34), STONE_DARK)
	_put(c, "pillar", g + Vector3(0, 1.4, 0), Vector3(34, 0.5, 28), STONE)
	for k in 4:
		_put(c, "box", Vector3(0, 0.15 + 0.3 * float(k), -56.6 - 1.3 * float(k)), Vector3(15.0 - 1.0 * float(k), 0.3, 1.5), STONE if k % 2 == 0 else STONE_DARK.lightened(0.08))
	for x in [-6.0, -3.0, 0.0, 3.0, 6.0]:
		c.colliders.append(Vector3(x, -54.6, 1.6))
	for s in [-1.0, 1.0]:
		var foot := g + Vector3(s * 15.5, 1.6, 2.0)
		var tiers := [[6.4, 9.0], [5.4, 8.0], [4.4, 7.0], [3.4, 5.0]]
		var y := 0.0
		for k in tiers.size():
			var w: float = tiers[k][0]
			var h: float = tiers[k][1]
			_put(c, "box", foot + Vector3(0, y + h * 0.5, 0), Vector3(w, h, w), STONE.lerp(STONE_DARK, 0.25 * float(k % 2)))
			_put(c, "box", foot + Vector3(0, y + h, 0), Vector3(w + 0.7, 0.6, w + 0.7), COPPER_DARK)
			_put(c, "box", foot + Vector3(0, y + h * 0.5, w * 0.5 + 0.03), Vector3(w * 0.3, h * 0.62, 0.1), Color("c8401c"), Vector3.ZERO, GLOW)
			y += h
		for corner in [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(1, 0, 1), Vector3(-1, 0, 1)]:
			_put(c, "crystal", foot + corner * 1.9 + Vector3(0, y + 1.6, 0), Vector3(0.9, 3.6, 0.9), STONE_DARK.lightened(0.12))
		_put(c, "uw_cauldron", foot + Vector3(0, y, 0), Vector3(5.0, 3.6, 5.0), COPPER)
		_put(c, "uw_flame", foot + Vector3(0, y + 1.6, 0), Vector3(4.2, 9.0, 4.2), FIRE, Vector3.ZERO, FLAME)
		_put(c, "uw_flame", foot + Vector3(0.5, y + 1.6, 0.3), Vector3(2.6, 6.0, 2.6), Color("ffd060"), Vector3(0, 1.1, 0), FLAME)
		var anchor := Vector3(boss.x + s * 22.5, 0, boss.z + 4.0)
		_chain(c, foot + Vector3(-s * 1.0, y - 2.0, 3.0), anchor + Vector3(0, 1.5, 0), 0.62, 5.0, IRON_TONE.lightened(0.12))
		_put(c, "rock", anchor + Vector3(0, 0.6, 0), Vector3(2.6, 1.8, 2.6), STONE_DARK)
		_put(c, "pillar", anchor + Vector3(0, 1.5, 0), Vector3(1.3, 0.5, 1.3), COPPER_DARK)
		_solid(c, anchor, 1.4)
	var beam := g + Vector3(0, 31.4, 2.0)
	_put(c, "box", beam, Vector3(38.0, 3.2, 4.2), STONE)
	_put(c, "box", beam + Vector3(0, 1.9, 0), Vector3(40.0, 0.7, 5.0), COPPER_DARK)
	_put(c, "box", beam + Vector3(0, -1.9, 0), Vector3(30.0, 0.6, 4.6), COPPER_DARK)
	_skull(c, beam + Vector3(0, -3.2, 2.0), 8.5, 0.0, Color("ff5a20"))
	for s in [-1.0, 1.0]:
		_put(c, "uw_tusk", beam + Vector3(s * 3.4, 3.0, 1.6), Vector3(9.0, 9.5, 9.0), BONE_SHADE, Vector3(0, 0.0 if s > 0.0 else PI, 0))
		_chain(c, beam + Vector3(s * 9.5, -2.0, 1.0), beam + Vector3(s * 9.5, -11.5, 1.0), 0.5, 0.0, IRON_TONE.lightened(0.12))
		_put(c, "box", beam + Vector3(s * 9.5, -13.0, 1.0), Vector3(2.0, 3.0, 2.0), IRON_TONE.darkened(0.1))
		_put(c, "willow_frond", beam + Vector3(s * 9.5, -13.0, 1.0), Vector3(1.5, 2.2, 2.3), SOUL, Vector3.ZERO, GLOW)
	var seat := g + Vector3(0, 1.6, -2.0)
	_put(c, "box", seat + Vector3(0, 1.2, 4.0), Vector3(15.0, 2.4, 6.0), STONE_DARK.lightened(0.06))
	_put(c, "box", seat + Vector3(0, 3.4, 0), Vector3(11.0, 6.8, 8.0), OBSIDIAN.lightened(0.08))
	_put(c, "box", seat + Vector3(0, 6.9, 0.4), Vector3(9.0, 0.5, 7.0), BLOOD)
	for s in [-1.0, 1.0]:
		_put(c, "box", seat + Vector3(s * 6.2, 5.6, 0.6), Vector3(2.4, 11.2, 7.4), STONE)
		_skull(c, seat + Vector3(s * 6.2, 11.0, 2.4), 2.6, 0.0)
	_put(c, "box", seat + Vector3(0, 12.0, -4.2), Vector3(12.0, 24.0, 2.2), OBSIDIAN.lightened(0.05))
	_put(c, "box", seat + Vector3(0, 13.0, -3.0), Vector3(7.0, 18.0, 0.3), BLOOD.darkened(0.15))
	_put(c, "box", seat + Vector3(0, 15.5, -2.8), Vector3(2.2, 2.2, 0.2), Color("ffb040"), Vector3(0, 0, PI * 0.25), GLOW)
	for k in 5:
		var x := -5.0 + 2.5 * float(k)
		var h := 7.0 - 1.6 * absf(float(k) - 2.0)
		_put(c, "crystal", seat + Vector3(x, 24.0 + h * 0.5, -4.2), Vector3(1.7, h, 1.7), STONE_DARK.lightened(0.1))
	var hub := g + Vector3(0, 19.0, -11.0)
	var spokes := 8
	var radius := 15.0
	for i in 40:
		var a := TAU * float(i) / 40.0
		var b := TAU * float(i + 1) / 40.0
		_seg(c, hub + Vector3(cos(a), sin(a), 0) * radius, hub + Vector3(cos(b), sin(b), 0) * radius, 0.55, Color("d8421c"), GLOW)
	for i in spokes:
		var a := TAU * float(i) / float(spokes)
		var out := Vector3(cos(a), sin(a), 0)
		_seg(c, hub + out * 2.0, hub + out * radius, 0.3, Color("a02c16"), GLOW)
		_xf(c, "uw_flame", Transform3D(_along(Vector3.ZERO, out, 2.6, 4.6), hub + out * (radius + 0.3)), FIRE, FLAME)
	_put(c, "willow_frond", hub, Vector3(4.4, 4.4, 1.2), Color("ff7a2a"), Vector3.ZERO, GLOW)


static func _camps(c: Dictionary) -> void:
	var info: Dictionary = c.layout
	var rng: RandomNumberGenerator = c.rng
	var camps: Array = info.camp_positions
	var paths: Array = info.paths
	var p := Vector3(camps[0].x, 0, camps[0].y)
	for i in 10:
		var a := TAU * (float(i) + 0.5) / 10.0
		var q := p + Vector3(cos(a) * 10.2, 0, sin(a) * 10.2)
		if StarRegionArt._path_distance(Vector2(q.x, q.z), paths) > 3.4 and _soul_distance(Vector2(q.x, q.z)) > 0.8:
			_lantern(c, q, 2.6 + 0.8 * float(i % 2), a + PI)
	for i in (16 if GameSettings.quality >= 1 else 9):
		var a := rng.randf() * TAU
		var d := rng.randf_range(3.0, 13.5)
		var size := rng.randf_range(0.45, 0.8)
		var q := p + Vector3(cos(a) * d, rng.randf_range(3.4, 8.5), sin(a) * d)
		_put(c, "willow_frond", q, Vector3(size, size * 1.3, size), SOUL if i % 3 != 0 else Color("ffc878"), Vector3.ZERO, GLOW)
		_put(c, "box", q + Vector3(0, size * 0.72, 0), Vector3(size * 0.7, 0.07, size * 0.7), IRON_TONE)
	p = Vector3(camps[1].x, 0, camps[1].y)
	_skull(c, p + Vector3(9.6, 0, -5.4), 3.0, -2.2)
	_solid(c, p + Vector3(9.6, 0, -5.4), 1.5)
	_skull(c, p + Vector3(-3.5, 0, 10.6), 2.0, 2.8)
	_solid(c, p + Vector3(-3.5, 0, 10.6), 1.0)
	for k in 5:
		var q := p + Vector3(11.4, 0, 2.0 + 1.5 * float(k))
		_arch(c, q, 0.35, 4.6 - 0.35 * absf(float(k) - 2.0), 3.6 - 0.3 * absf(float(k) - 2.0), BONE if k % 2 == 0 else BONE_SHADE)
	_seg(c, p + Vector3(11.0, 3.3, 1.6), p + Vector3(11.9, 3.3, 8.4), 0.22, BONE_SHADE)
	for i in 9:
		var a := 0.7 + TAU * float(i) / 9.0
		var q := p + Vector3(cos(a) * rng.randf_range(9.7, 11.2), 0.12, sin(a) * rng.randf_range(9.7, 11.2))
		if _clear_ground(c, q, 0.9):
			_put(c, "rock", q, Vector3(1.5, 0.45, 1.1), BONE_SHADE, Vector3(0, a, 0))
			_put(c, "uw_tusk", q, Vector3(0.8, 1.3, 0.8), BONE, Vector3(0, a * 2.0, 0.3))
	var stake := p + Vector3(-7.5, 0, -7.6)
	_put(c, "pillar", stake + Vector3(0, 1.3, 0), Vector3(0.4, 2.6, 0.4), STONE_DARK)
	_chain(c, stake + Vector3(0, 2.4, 0), stake + Vector3(1.6, 0.1, 1.2), 0.16, 0.2, IRON_TONE.lightened(0.15))
	_solid(c, stake, 0.4)
	p = Vector3(camps[2].x, 0, camps[2].y)
	var planted := 0
	for i in 80:
		if planted >= (15 if GameSettings.quality >= 1 else 9):
			break
		var a := rng.randf() * TAU
		var d := rng.randf_range(10.4, 17.0)
		var q := p + Vector3(cos(a) * d, 0, sin(a) * d)
		var h := rng.randf_range(6.5, 10.0)
		if _clear(c, Vector2(q.x, q.z), 3.0, h * 0.8):
			_thorn_tree(c, q, h, rng.randf() * TAU)
			planted += 1
	p = Vector3(camps[3].x, 0, camps[3].y)
	for spot in [[0.25, 11.0, 3.6], [-0.55, 11.2, 4.4], [1.15, 10.8, 3.2], [-1.4, 10.8, 3.4], [2.0, 11.0, 3.0], [-2.2, 11.0, 2.8]]:
		var a: float = spot[0]
		var q := p + Vector3(cos(a) * float(spot[1]), 0, sin(a) * float(spot[1]))
		if q.length() < 52.0 and StarRegionArt._path_distance(Vector2(q.x, q.z), paths) > 4.6:
			_cauldron(c, q, float(spot[2]), a)
	p = Vector3(camps[4].x, 0, camps[4].y)
	for i in 16:
		var a := TAU * (float(i) + 0.3) / 16.0
		var d := 9.8 + 1.5 * float(i % 3)
		var q := p + Vector3(cos(a) * d, 0, sin(a) * d)
		if StarRegionArt._path_distance(Vector2(q.x, q.z), paths) < 4.2 or _soul_distance(Vector2(q.x, q.z)) < 1.0:
			continue
		var h := 1.5 + 0.5 * float(i % 2)
		_put(c, "box", q + Vector3(0, h * 0.5, 0), Vector3(1.1, h, 0.32), STONE.lerp(STONE_DARK, 0.4 * float(i % 3) / 2.0), Vector3(0.12 * sin(float(i) * 2.1), a + PI * 0.5, 0.14 * cos(float(i) * 1.7)))
		_put(c, "pillar", q + Vector3(0, h, 0), Vector3(1.1, 0.32, 1.1), STONE, Vector3(PI * 0.5, a + PI * 0.5, 0))
		_put(c, "disc", q + Vector3(0, 0.04, 0), Vector3(2.0, 1, 2.0), SOUL.darkened(0.6), Vector3.ZERO, GLOW)
		_solid(c, q, 0.6)
	for spot in [Vector3(-9.2, 0, -6.6), Vector3(8.2, 0, -7.4), Vector3(-7.0, 0, 8.6)]:
		var q := p + (spot as Vector3)
		_put(c, "pillar", q + Vector3(0, 1.7, 0), Vector3(0.44, 3.4, 0.44), STONE_DARK)
		_put(c, "crystal", q + Vector3(0, 3.7, 0), Vector3(0.5, 0.9, 0.5), SOUL, Vector3.ZERO, GLOW)
		_chain(c, q + Vector3(0, 3.0, 0), q + Vector3(1.7, 0.1, -1.0), 0.17, 0.3, IRON_TONE.lightened(0.15))
		_chain(c, q + Vector3(0, 3.0, 0), q + Vector3(-1.4, 0.1, 1.5), 0.17, 0.3, IRON_TONE.lightened(0.15))
		_solid(c, q, 0.4)
	for k in [5, 6]:
		p = Vector3(camps[k].x, 0, camps[k].y)
		var away := Vector3(signf(p.x) * 0.87, 0, -0.5)
		var base := atan2(away.z, away.x)
		for i in 15:
			var a := base + (float(i) - 7.0) * 0.14
			var q := p + Vector3(cos(a) * 10.4, 0, sin(a) * 10.4)
			var h := 2.6 + 0.7 * float(i % 2)
			_put(c, "crystal", q + Vector3(0, h * 0.5, 0), Vector3(0.62, h, 0.62), IRON_TONE.darkened(0.08), Vector3(0, a, 0))
			if i % 3 == 0:
				_solid(c, q, 0.6)
		_seg(c, p + Vector3(cos(base - 0.98) * 10.4, 1.5, sin(base - 0.98) * 10.4), p + Vector3(cos(base) * 10.6, 1.5, sin(base) * 10.6), 0.11, COPPER_DARK)
		_seg(c, p + Vector3(cos(base + 0.98) * 10.4, 1.5, sin(base + 0.98) * 10.4), p + Vector3(cos(base) * 10.6, 1.5, sin(base) * 10.6), 0.11, COPPER_DARK)
		for s in [-1.0, 1.0]:
			var a: float = base + PI + s * 0.62
			var q := p + Vector3(cos(a) * 10.3, 0, sin(a) * 10.3)
			if StarRegionArt._path_distance(Vector2(q.x, q.z), paths) < 3.6:
				a += s * 0.3
				q = p + Vector3(cos(a) * 10.3, 0, sin(a) * 10.3)
			_put(c, "box", q + Vector3(0, 1.5, 0), Vector3(1.3, 3.0, 1.3), STONE)
			_put(c, "box", q + Vector3(0, 3.1, 0), Vector3(1.7, 0.3, 1.7), COPPER_DARK)
			_put(c, "uw_cauldron", q + Vector3(0, 3.2, 0), Vector3.ONE * 1.5, COPPER)
			_put(c, "uw_flame", q + Vector3(0, 3.8, 0), Vector3(1.1, 2.2, 1.1), FIRE, Vector3.ZERO, FLAME)
			_solid(c, q, 0.9)
		var pole := p + Vector3(cos(base + 0.2) * 9.9, 0, sin(base + 0.2) * 9.9)
		_put(c, "pillar", pole + Vector3(0, 3.2, 0), Vector3(0.2, 6.4, 0.2), STONE_DARK)
		_put(c, "box", pole + Vector3(0, 6.1, 0), Vector3(2.2, 0.14, 0.14), COPPER_DARK, Vector3(0, -base + PI * 0.5, 0))
		_put(c, "box", pole + Vector3(0, 4.4, 0) - away * 0.12, Vector3(1.8, 3.2, 0.06), BLOOD if k == 5 else Color("6a2a8a"), Vector3(0, -base + PI * 0.5, 0))
		_put(c, "willow_frond", pole + Vector3(0, 4.9, 0) - away * 0.2, Vector3(0.8, 0.8, 0.16), Color("ffb040"), Vector3(0, -base + PI * 0.5, 0), GLOW)
		_put(c, "crystal", pole + Vector3(0, 6.8, 0), Vector3(0.3, 0.8, 0.3), COPPER)
		_solid(c, pole, 0.3)
	p = Vector3(camps[7].x, 0, camps[7].y)
	var posts: Array[Vector3] = []
	for i in 14:
		var a := TAU * float(i) / 14.0
		var q := p + Vector3(cos(a) * 9.9, 0, sin(a) * 9.9)
		if StarRegionArt._path_distance(Vector2(q.x, q.z), paths) < 4.0:
			posts.append(Vector3.INF)
			continue
		_put(c, "pillar", q + Vector3(0, 0.75, 0), Vector3(0.5, 1.5, 0.5), STONE)
		_put(c, "pillar", q + Vector3(0, 1.55, 0), Vector3(0.7, 0.16, 0.7), COPPER_DARK)
		_solid(c, q, 0.4)
		posts.append(q)
	for i in posts.size():
		var a: Vector3 = posts[i]
		var b: Vector3 = posts[(i + 1) % posts.size()]
		if a != Vector3.INF and b != Vector3.INF:
			_chain(c, a + Vector3(0, 1.4, 0), b + Vector3(0, 1.4, 0), 0.15, 0.5, IRON_TONE.lightened(0.15))
	var scales := p + Vector3(8.6, 0, -8.6)
	_put(c, "pillar", scales + Vector3(0, 0.3, 0), Vector3(2.4, 0.6, 2.4), STONE_DARK)
	_put(c, "pillar", scales + Vector3(0, 3.2, 0), Vector3(0.36, 5.8, 0.36), COPPER_DARK)
	_put(c, "box", scales + Vector3(0, 5.9, 0), Vector3(5.6, 0.22, 0.22), COPPER, Vector3(0, 0.6, 0.12))
	_put(c, "crystal", scales + Vector3(0, 6.6, 0), Vector3(0.5, 1.2, 0.5), COPPER)
	var arm := Basis(Vector3.UP, 0.6)
	for s in [-1.0, 1.0]:
		var tip := scales + arm * Vector3(s * 2.7, 0, 0) + Vector3(0, 5.9 + s * 0.33, 0)
		var pan := tip + Vector3(0, -2.3, 0)
		_chain(c, tip, pan, 0.13, 0.0, IRON_TONE.lightened(0.15))
		_put(c, "uw_cauldron", pan + Vector3(0, -0.5, 0), Vector3(1.7, 0.8, 1.7), COPPER)
		_put(c, "uw_flame", pan + Vector3(0, -0.2, 0), Vector3(0.8, 1.5, 0.8), SOUL if s < 0.0 else FIRE, Vector3.ZERO, FLAME)
	_solid(c, scales, 1.3)


static func _clear_ground(c: Dictionary, p: Vector3, radius: float) -> bool:
	var xz := Vector2(p.x, p.z)
	return xz.length() < 53.0 - radius and StarRegionArt._path_distance(xz, c.layout.paths) > radius + 3.4 and _lava_distance(xz) > radius and _soul_distance(xz) > radius


static func _scatter(c: Dictionary) -> void:
	var rng: RandomNumberGenerator = c.rng
	var rich := GameSettings.quality >= 1
	var placed := 0
	for i in 400:
		if placed >= (46 if rich else 26):
			break
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf()) * 52.0
		var p := Vector3(cos(a) * d, 0, sin(a) * d)
		var h := rng.randf_range(1.2, 3.4) if placed % 4 != 0 else rng.randf_range(4.0, 6.5)
		if not _clear(c, Vector2(p.x, p.z), h * 0.3, h):
			continue
		_put(c, "uw_spire", p + Vector3(0, -0.2, 0), Vector3(h * 0.5, h, h * 0.5), OBSIDIAN.lerp(Color("7a4658"), rng.randf() * 0.6), Vector3(0, rng.randf() * TAU, 0))
		if placed % 3 == 0:
			_put(c, "crystal", p + Vector3(h * 0.3, h * 0.16, h * 0.12), Vector3(h * 0.16, h * 0.4, h * 0.16), EMBER, Vector3(0.3, a, 0.2), GLOW)
		_solid(c, p, h * 0.22 + 0.2)
		placed += 1
	placed = 0
	for i in 200:
		if placed >= (22 if rich else 12):
			break
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf()) * 51.0
		var p := Vector3(cos(a) * d, 0, sin(a) * d)
		if not _clear(c, Vector2(p.x, p.z), 0.6):
			continue
		if placed % 4 == 0:
			_skull(c, p, rng.randf_range(0.8, 1.3), rng.randf() * TAU, SOUL)
			_solid(c, p, 0.5)
		else:
			_put(c, "uw_tusk", p, Vector3.ONE * rng.randf_range(1.0, 2.0), BONE_SHADE.lerp(BONE, rng.randf()), Vector3(rng.randf_range(-0.5, 0.5), rng.randf() * TAU, rng.randf_range(0.2, 0.9)))
			_put(c, "rock", p + Vector3(0.3, 0.1, 0.2), Vector3(0.9, 0.35, 0.7), BONE_SHADE, Vector3(0, a, 0))
		placed += 1
	placed = 0
	for i in 200:
		if placed >= (30 if rich else 16):
			break
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf()) * 52.0
		var p := Vector3(cos(a) * d, 0, sin(a) * d)
		var size := rng.randf_range(0.8, 1.9)
		if not _clear(c, Vector2(p.x, p.z), size * 0.5):
			continue
		_put(c, "rock", p + Vector3(0, size * 0.2, 0), Vector3(size, size * 0.6, size * 0.8), STONE_DARK.lerp(OBSIDIAN, rng.randf()), Vector3(0, rng.randf() * TAU, 0))
		if size > 1.3:
			_solid(c, p, size * 0.4)
		placed += 1
	placed = 0
	for i in 120:
		if placed >= (10 if rich else 5):
			break
		var a := rng.randf() * TAU
		var d := rng.randf_range(14.0, 50.0)
		var p := Vector3(cos(a) * d, 0, sin(a) * d)
		if _clear(c, Vector2(p.x, p.z), 2.5):
			_lantern(c, p, rng.randf_range(2.6, 3.4), rng.randf() * TAU)
			placed += 1


static func _chains(c: Dictionary) -> void:
	var rng: RandomNumberGenerator = c.rng
	var rich := GameSettings.quality >= 1
	var count := 9 if rich else 5
	for i in count:
		var a := 0.5 + TAU * float(i) / float(count)
		if absf(angle_difference(a, -PI * 0.5)) < 0.55:
			continue
		var out := Vector3(cos(a), 0, sin(a))
		var foot := out * 60.0 + Vector3(0, -2.0, 0)
		_put(c, "rock", foot + Vector3(0, 1.2, 0), Vector3(6.0, 5.0, 6.0), STONE_DARK, Vector3(0, a, 0))
		_put(c, "pillar", foot + Vector3(0, 3.9, 0), Vector3(2.0, 1.0, 2.0), COPPER_DARK)
		var top := out * rng.randf_range(84.0, 96.0) + Vector3(0, rng.randf_range(58.0, 72.0), 0)
		_chain(c, foot + Vector3(0, 4.0, 0), top, 0.95, 4.0, IRON_TONE.lightened(0.1))
	var hung := 7 if rich else 4
	for i in hung:
		var a := 1.1 + TAU * float(i) / float(hung)
		if absf(angle_difference(a, -PI * 0.5)) < 0.5:
			continue
		var out := Vector3(cos(a), 0, sin(a)) * rng.randf_range(58.0, 62.0)
		var low := rng.randf_range(9.0, 15.0) if cos(a) > -0.3 else rng.randf_range(17.0, 22.0)
		_chain(c, out + Vector3(0, 62.0, 0), out + Vector3(0, low + 2.4, 0), 0.6, 0.0, IRON_TONE.lightened(0.1))
		_put(c, "box", out + Vector3(0, low + 1.0, 0), Vector3(2.2, 3.0, 2.2), IRON_TONE.darkened(0.1), Vector3(0, a, 0))
		_put(c, "crystal", out + Vector3(0, low - 1.0, 0), Vector3(1.4, 1.6, 1.4), IRON_TONE.darkened(0.1), Vector3(PI, 0, 0))
		_put(c, "willow_frond", out + Vector3(0, low + 1.0, 0), Vector3(2.5, 2.0, 2.5), SOUL, Vector3.ZERO, GLOW)


static func _register_shapes() -> void:
	for kind in ["uw_chain", "uw_tusk", "uw_spire", "uw_thorn", "uw_cauldron", "uw_flame", "uw_lantern", "uw_skull"]:
		if StarRegionArt._meshes.has(kind):
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		match kind:
			"uw_chain": _chain_geometry(st)
			"uw_tusk": _tusk_geometry(st)
			"uw_spire": _spire_geometry(st)
			"uw_thorn": _thorn_geometry(st)
			"uw_cauldron": _cauldron_geometry(st)
			"uw_flame": _flame_geometry(st)
			"uw_lantern": _lantern_geometry(st)
			"uw_skull": _skull_geometry(st)
		st.generate_normals()
		st.index()
		StarRegionArt._meshes[kind] = st.commit()


static func _lathe(st: SurfaceTool, profile: Array, col: Color, sides := 10, centre := Vector3.ZERO) -> void:
	for k in profile.size() - 1:
		for i in sides:
			var a := TAU * float(i) / float(sides)
			var b := TAU * float(i + 1) / float(sides)
			var r0: float = profile[k][0]
			var y0: float = profile[k][1]
			var r1: float = profile[k + 1][0]
			var y1: float = profile[k + 1][1]
			var p0 := centre + Vector3(cos(a) * r0, y0, sin(a) * r0)
			var p1 := centre + Vector3(cos(b) * r0, y0, sin(b) * r0)
			var p2 := centre + Vector3(cos(b) * r1, y1, sin(b) * r1)
			var p3 := centre + Vector3(cos(a) * r1, y1, sin(a) * r1)
			var shade := col.darkened(0.05 * float(i % 3) + 0.04 * float(k % 2))
			StarRegionArt._triangle(st, p0, p2, p1, shade, shade, shade)
			StarRegionArt._triangle(st, p0, p3, p2, shade, shade, shade)


static func _link(st: SurfaceTool, centre: Vector3, yaw: float, rx: float, ry: float, tube: float, col: Color) -> void:
	var basis := Basis(Vector3.UP, yaw)
	var seg := 6
	var sides := 3
	for i in seg:
		for j in sides:
			var points: Array[Vector3] = []
			for q in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var u := TAU * float(i + q.x) / float(seg)
				var v := TAU * float(j + q.y) / float(sides)
				var out := Vector3(cos(u), sin(u), 0)
				points.append(centre + basis * (Vector3(cos(u) * rx, sin(u) * ry, 0) + out * cos(v) * tube + Vector3(0, 0, sin(v) * tube)))
			var shade := col.darkened(0.12 * float(j % 2))
			StarRegionArt._triangle(st, points[0], points[1], points[2], shade, shade, shade)
			StarRegionArt._triangle(st, points[0], points[2], points[3], shade, shade, shade)


static func _chain_geometry(st: SurfaceTool) -> void:
	for i in 3:
		_link(st, Vector3(0, -0.5 + (float(i) + 0.5) / 3.0, 0), PI * 0.5 * float(i % 2), 0.17, 0.215, 0.055, Color.WHITE)


static func _tusk_geometry(st: SurfaceTool) -> void:
	var points: Array[Vector3] = []
	var radii: Array[float] = []
	for i in 8:
		var t := float(i) / 7.0
		points.append(Vector3(0.5 * (1.0 - cos(t * PI * 0.5)), sin(t * PI * 0.5), 0))
		radii.append(lerpf(0.055, 0.008, pow(t, 1.3)))
	StarRegionArt._tube(st, points, radii, Color.WHITE, 6)


static func _spire_geometry(st: SurfaceTool) -> void:
	for shard in [[Vector3.ZERO, 0.5, 1.0, Vector3(0.1, 1.0, 0.04)], [Vector3(0.3, 0, 0.16), 0.26, 0.56, Vector3(0.52, 0.56, 0.3)]]:
		var origin: Vector3 = shard[0]
		var radius: float = shard[1]
		var height: float = shard[2]
		var apex: Vector3 = shard[3]
		var low: Array[Vector3] = []
		var mid: Array[Vector3] = []
		for i in 5:
			var a := TAU * float(i) / 5.0 + 0.3
			var wobble := 1.0 + 0.22 * sin(float(i) * 2.3)
			low.append(origin + Vector3(cos(a) * radius * wobble, 0, sin(a) * radius * wobble))
			mid.append(origin + Vector3(cos(a + 0.25) * radius * 0.62 * wobble + apex.x * 0.3, height * (0.42 + 0.08 * sin(float(i) * 1.9)), sin(a + 0.25) * radius * 0.62 * wobble))
		for i in 5:
			var j := (i + 1) % 5
			var dark := Color.WHITE.darkened(0.32 - 0.1 * float(i % 2))
			var bright := Color.WHITE.darkened(0.06 * float(i % 3))
			StarRegionArt._triangle(st, low[i], mid[j], low[j], dark, bright.darkened(0.12), dark)
			StarRegionArt._triangle(st, low[i], mid[i], mid[j], dark, bright.darkened(0.12), bright.darkened(0.12))
			StarRegionArt._triangle(st, mid[i], apex, mid[j], bright.darkened(0.12), Color.WHITE.lightened(0.25), bright.darkened(0.12))


static func _thorn_geometry(st: SurfaceTool) -> void:
	var bark := Color(0.5, 0.42, 0.46)
	var spike := Color(1.0, 0.45, 0.4)
	var bloom := Color(1.0, 0.2, 0.18)
	var trunk: Array[Vector3] = [Vector3(0, 0, 0), Vector3(0.02, 0.22, -0.01), Vector3(-0.015, 0.45, 0.012), Vector3(0.012, 0.66, 0)]
	var trunk_r: Array[float] = [0.075, 0.058, 0.047, 0.036]
	StarRegionArt._tube(st, trunk, trunk_r, bark, 6)
	for i in 18:
		var t := 0.05 + 0.58 * float(i) / 17.0
		var a := float(i) * 2.4
		var r := lerpf(0.07, 0.036, t / 0.66)
		var out := Vector3(cos(a), 0.25, sin(a)).normalized()
		var base := Vector3(cos(a) * r * 0.8, t, sin(a) * r * 0.8)
		_cone(st, base, base + out * 0.06, 0.016, spike)
	var boughs := [[0.5, 0.4, 0.3, 0.86], [0.56, 2.5, 0.34, 0.92], [0.62, 4.4, 0.28, 0.98], [0.66, 1.4, 0.12, 1.0], [0.44, 5.6, 0.26, 0.74]]
	for bough in boughs:
		var a: float = bough[1]
		var from := Vector3(0, float(bough[0]), 0)
		var reach: float = bough[2]
		var tip := Vector3(cos(a) * reach, float(bough[3]), sin(a) * reach)
		var elbow := from.lerp(tip, 0.5) + Vector3(cos(a) * reach * 0.22, -0.03, sin(a) * reach * 0.22)
		var points: Array[Vector3] = [from, elbow, tip]
		var radii: Array[float] = [0.032, 0.02, 0.007]
		StarRegionArt._tube(st, points, radii, bark.darkened(0.08), 5)
		var twig := elbow + Vector3(cos(a + 1.2) * reach * 0.45, 0.1, sin(a + 1.2) * reach * 0.45)
		var twig_points: Array[Vector3] = [elbow, twig]
		var twig_radii: Array[float] = [0.014, 0.005]
		StarRegionArt._tube(st, twig_points, twig_radii, bark.darkened(0.08), 4)
		for k in 3:
			var at := from.lerp(elbow, 0.3 + 0.3 * float(k))
			_cone(st, at, at + Vector3(sin(a + float(k)) * 0.03, 0.05, cos(a + float(k)) * 0.03), 0.011, spike)
		StarRegionArt._ellipsoid(st, tip, Vector3(0.07, 0.05, 0.07), bloom, 5, 3)
		StarRegionArt._ellipsoid(st, twig, Vector3(0.05, 0.04, 0.05), bloom, 5, 3)


static func _cone(st: SurfaceTool, base: Vector3, tip: Vector3, radius: float, col: Color) -> void:
	var axis := (tip - base).normalized()
	var right := axis.cross(Vector3.UP)
	if right.length_squared() < 0.01:
		right = Vector3.RIGHT
	right = right.normalized()
	var other := right.cross(axis)
	for i in 4:
		var a := TAU * float(i) / 4.0
		var b := TAU * float(i + 1) / 4.0
		StarRegionArt._triangle(st, base + (right * cos(a) + other * sin(a)) * radius, tip, base + (right * cos(b) + other * sin(b)) * radius, col.darkened(0.25), col, col.darkened(0.25))


static func _cauldron_geometry(st: SurfaceTool) -> void:
	_lathe(st, [[0.0, 0.1], [0.26, 0.12], [0.44, 0.24], [0.5, 0.4], [0.46, 0.55], [0.43, 0.6], [0.49, 0.63], [0.44, 0.63], [0.4, 0.56], [0.36, 0.46]], Color.WHITE, 12)
	_lathe(st, [[0.505, 0.37], [0.52, 0.4], [0.505, 0.43]], Color.WHITE.darkened(0.3), 12)
	for i in 3:
		var a := TAU * float(i) / 3.0 + 0.5
		var points: Array[Vector3] = [Vector3(cos(a) * 0.34, 0.2, sin(a) * 0.34), Vector3(cos(a) * 0.43, 0.0, sin(a) * 0.43)]
		var radii: Array[float] = [0.055, 0.035]
		StarRegionArt._tube(st, points, radii, Color.WHITE.darkened(0.35), 5)


static func _flame_geometry(st: SurfaceTool) -> void:
	var rows := [[0.3, 0.0], [0.5, 0.22], [0.34, 0.55], [0.14, 0.82], [0.0, 1.0]]
	var sides := 6
	for k in rows.size() - 1:
		for i in sides:
			var corners: Array = []
			for q in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var a := TAU * float(i + q.x) / float(sides) + 0.4 * float(k + q.y)
				var r: float = rows[k + q.y][0]
				var y: float = rows[k + q.y][1]
				corners.append(Vector3(cos(a) * r, y, sin(a) * r))
			for corner in corners:
				st.set_color(Color.WHITE)
				st.set_uv(Vector2(0.5, (corner as Vector3).y))
				st.add_vertex(corner)


static func _lantern_geometry(st: SurfaceTool) -> void:
	var iron := Color.WHITE
	var post: Array[Vector3] = [Vector3(0, 0, 0), Vector3(0, 0.5, 0), Vector3(0.0, 0.86, 0), Vector3(0.05, 0.96, 0), Vector3(0.15, 0.98, 0), Vector3(0.22, 0.92, 0)]
	var post_r: Array[float] = [0.034, 0.026, 0.022, 0.02, 0.017, 0.012]
	StarRegionArt._tube(st, post, post_r, iron, 5)
	_lathe(st, [[0.07, 0.0], [0.05, 0.03], [0.034, 0.05]], iron.darkened(0.15), 6)
	var cage := Vector3(0.22, 0.71, 0)
	var hang: Array[Vector3] = [Vector3(0.22, 0.92, 0), cage + Vector3(0, 0.14, 0)]
	var hang_r: Array[float] = [0.006, 0.006]
	StarRegionArt._tube(st, hang, hang_r, iron, 4)
	_lathe(st, [[0.0, 0.16], [0.085, 0.11], [0.095, 0.105]], iron.darkened(0.1), 6, cage)
	_lathe(st, [[0.085, -0.105], [0.07, -0.12], [0.0, -0.13]], iron.darkened(0.1), 6, cage)
	for i in 4:
		var a := TAU * float(i) / 4.0 + PI * 0.25
		var bar: Array[Vector3] = [cage + Vector3(cos(a) * 0.08, 0.105, sin(a) * 0.08), cage + Vector3(cos(a) * 0.08, -0.105, sin(a) * 0.08)]
		var bar_r: Array[float] = [0.009, 0.009]
		StarRegionArt._tube(st, bar, bar_r, iron, 4)


static func _skull_geometry(st: SurfaceTool) -> void:
	var bone := Color.WHITE
	var hollow := Color(0.14, 0.08, 0.1)
	StarRegionArt._ellipsoid(st, Vector3(0, 0.62, -0.04), Vector3(0.82, 0.74, 0.92), bone, 9, 6)
	StarRegionArt._ellipsoid(st, Vector3(0, 0.3, 0.16), Vector3(0.52, 0.5, 0.52), bone.darkened(0.08), 8, 5)
	StarRegionArt._ellipsoid(st, Vector3(0, 0.12, 0.2), Vector3(0.46, 0.22, 0.44), bone.darkened(0.16), 8, 4)
	for s in [-1.0, 1.0]:
		StarRegionArt._ellipsoid(st, Vector3(s * 0.17, 0.6, 0.33), Vector3(0.25, 0.25, 0.2), hollow, 7, 4)
		StarRegionArt._ellipsoid(st, Vector3(s * 0.3, 0.42, 0.14), Vector3(0.16, 0.2, 0.3), bone.darkened(0.1), 6, 4)
		var horn: Array[Vector3] = [Vector3(s * 0.3, 0.8, -0.05), Vector3(s * 0.5, 0.95, -0.08), Vector3(s * 0.56, 1.16, -0.04), Vector3(s * 0.48, 1.34, 0.02)]
		var horn_r: Array[float] = [0.09, 0.07, 0.045, 0.01]
		StarRegionArt._tube(st, horn, horn_r, bone.darkened(0.2), 5)
	StarRegionArt._ellipsoid(st, Vector3(0, 0.42, 0.4), Vector3(0.1, 0.16, 0.1), hollow, 5, 3)
	for i in 5:
		StarRegionArt._ellipsoid(st, Vector3(-0.16 + 0.08 * float(i), 0.2, 0.4), Vector3(0.06, 0.12, 0.06), bone.lightened(0.1), 4, 3)
