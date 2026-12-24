class_name FoxShrineArt
extends RefCounted
## The map of ศาลเจ้าจิ้งจอกเก้าหาง (FoxShrineData): a moonlit shrine on a mountain top over a
## sea of cloud. The hero arrives in the south under a colossal torii, walks a way of lanterns
## and stone foxes and comes out on the great round court (BOSS_POS, flat, nothing in it), the
## nine-tailed mandala inlaid in its floor and a gigantic moon standing behind the fox.
##
## Everything still is merged by FoxShrineKit into a few meshes, everything repeated is one
## MultiMesh, and all of it shares seven small materials: about twenty draws. No lights, no
## particles. `set_awake` runs one number through those materials (0 the fox sleeps .. 1 it is
## awake): the moon and the inlay turn red, the foxfire blazes and the killing stone flies apart
## into a ring of shards, or comes together again.

const RADIUS := 55.5
const BOSS_POS := Vector3(0, 0, -12)
## The inlaid court's radius round BOSS_POS (its rings: 10, 17, 25 and 34 m).
const COURT := 34.0
## Nothing stands within this of BOSS_POS.
const CLEAR := 30.0
## The moon's middle and radius (fox_shrine_sky.gdshader).
const MOON_AT := Vector3(0, 34, -175)
const MOON_R := 74.0
## Seconds the shrine takes to wake or fall asleep.
const WAKE := 1.5

const Kit := preload("res://world/fox_shrine_kit.gd")
const SOLID := "res://shaders/fox_shrine.gdshader"
const TALL := "res://shaders/fox_shrine_tall.gdshader"
const GROUND := "res://shaders/fox_shrine_ground.gdshader"
const SKY := "res://shaders/fox_shrine_sky.gdshader"
const FAR := "res://shaders/fox_shrine_far.gdshader"
const FIRE := "res://shaders/fox_shrine_fire.gdshader"
const STONE := "res://shaders/fox_shrine_stone.gdshader"

const VERMILION := Color("f47448")
const VERMILION_DARK := Color("c44a3c")
const LACQUER := Color("2c2036")
const GOLD := Color("f0bf55")
const TILE := Color("3d3f6e")
const TILE_PALE := Color("56598c")
const WALL := Color("efe4d6")
const LAMP := Color("ffc06a")
const LAMP_DEEP := Color("ff8a3c")
const GRANITE := Color("9994bc")
const GRANITE_DARK := Color("716c9a")
const CLIFF := Color("7a6fae")
const CLIFF_DEEP := Color("51479a")
const STRAW := Color("ecd9a0")
const PAPER_WHITE := Color("f7f4ff")
const BARK := Color("80586a")
const MAPLE := Color("ec5a3c")
const MAPLE_HOT := Color("ffae54")
const MAPLE_DEEP := Color("a02c54")
const LILY := Color("ff4a44")
const STEM := Color("5aa27a")
const FOXFIRE := Color("7fd8ff")

## The torii over the arrival and the smaller ones on the way: [z, half width, height].
const GREAT_TORII := [37.0, 9.0, 15.0]
const WAY_TORII := [[31.0, 4.7, 7.4], [26.0, 4.7, 7.4]]
## Moss beds (x, z, r): the trees, lilies and stones stand on them.
const BEDS := [Vector3(-16, 35, 7.0), Vector3(-29, 30, 8.0), Vector3(-39, 20, 7.0), Vector3(-45, 6, 6.5), Vector3(-48, -10, 5.0),
	Vector3(-43.5, -26, 6.0), Vector3(-33, -40, 4.5), Vector3(-18, -49.5, 3.6),
	Vector3(16, 35, 7.0), Vector3(29, 30, 8.0), Vector3(39, 20, 7.0), Vector3(45, 6, 6.5), Vector3(48, -10, 5.0),
	Vector3(43.5, -26, 6.0), Vector3(33, -40, 4.5), Vector3(18, -49.5, 3.6), Vector3(-17, 47, 4.6), Vector3(17, 47, 4.6)]
## Giant maples (x, z, height, turn).
const MAPLES := [[-31.0, 32.0, 15.0, 0.4], [31.5, 31.0, 16.0, 2.1], [-46.5, 7.0, 16.0, 3.3], [46.5, 5.0, 15.0, 5.0], [-44.5, -27.0, 14.0, 1.2],
	[45.0, -26.0, 14.5, 4.1], [-18.0, 47.5, 10.0, 0.9], [18.0, 47.5, 10.5, 3.9]]

static var _materials: Dictionary = {}


static func layout(_zone_id: StringName = &"fox_shrine") -> Dictionary:
	return {"spawn": Vector3(0, 0, 46), "back": Vector3(-4.7, 0, 44.4), "boss_pos": BOSS_POS, "exit": Vector3(0, 0, -52), "camp_positions": [],
		"paths": [PackedVector2Array([Vector2(0, 50), Vector2(0, 34), Vector2(0, 18)])]}


static func sign_spot() -> Vector3:
	return (layout().spawn as Vector3) + Vector3(6.4, 0, -2.6)


static func build(parent: Node3D, _zone_id: StringName = &"fox_shrine", tree: SceneTree = null) -> void:
	var root := Node3D.new()
	root.name = "FoxShrineArt"
	parent.add_child(root)
	var rng := RandomNumberGenerator.new()
	rng.seed = 90909
	var q := clampi(GameSettings.quality, 0, 2)
	var c := {"root": root, "rng": rng, "q": q, "colliders": [], "lights": []}
	_set_all(0.0)
	_ground(c)
	await FrameSlicer.pace(tree)
	_backdrop(c)
	await FrameSlicer.pace(tree)
	_halls(c)
	await FrameSlicer.pace(tree)
	_gates(c)
	await FrameSlicer.pace(tree)
	_way(c)
	await FrameSlicer.pace(tree)
	_pillars(c)
	_maples(c)
	await FrameSlicer.pace(tree)
	_lilies(c)
	await FrameSlicer.pace(tree)
	_killing_stone(c)
	_lights(c)
	_colliders(c)
	root.set_meta("zone_id", &"fox_shrine")
	root.set_meta("flat_walkable_radius", RADIUS)
	root.set_meta("no_dynamic_lights", true)
	root.set_meta("awake", 0.0)
	var surfaces := 0
	for child in root.get_children():
		if child is GeometryInstance3D:
			surfaces += 1
	root.set_meta("surface_count", surfaces)
	root.set_meta("collision_count", c.colliders.size())


# --- Asleep and awake -------------------------------------------------------------------

## The killing stone in the middle of the court and the moon over it: whole and still while
## the fox sleeps, broken open (or gone) under a blood-red moon while it is awake.
static func set_awake(zone: Node3D, awake: bool, instant := false) -> void:
	if zone == null or not is_instance_valid(zone):
		return
	var root := zone.get_node_or_null("FoxShrineArt") as Node3D
	if root == null:
		return
	var goal := 1.0 if awake else 0.0
	if root.has_meta("tween"):
		var old: Variant = root.get_meta("tween")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
		root.remove_meta("tween")
	var from := float(root.get_meta("awake", 0.0))
	if instant or not root.is_inside_tree() or is_equal_approx(from, goal):
		_wake_step(goal, root)
		return
	var tween := root.create_tween()
	root.set_meta("tween", tween)
	tween.tween_method(_wake_step.bind(root), from, goal, maxf(0.05, WAKE * absf(goal - from)))


static func _wake_step(k: float, root: Node3D) -> void:
	_set_all(k)
	if not is_instance_valid(root):
		return
	root.set_meta("awake", k)
	_air(root, k)


static func _set_all(k: float) -> void:
	for path in [SOLID, TALL, SKY, FAR, FIRE, STONE]:
		_mat(path).set_shader_parameter("awake", k)
	for court in 2:
		_ground_mat(court).set_shader_parameter("awake", k)
	_mat(STONE).set_shader_parameter("burst", k)


## The zone's own light and fog lean to the moon's colour.
static func _air(root: Node3D, k: float) -> void:
	var zone := root.get_parent()
	if zone == null:
		return
	if not root.has_meta("air"):
		var air := {}
		for child in zone.get_children():
			if child is WorldEnvironment and (child as WorldEnvironment).environment != null and not air.has("env"):
				var env := (child as WorldEnvironment).environment
				air["env"] = env
				air["fog"] = env.fog_light_color
				air["ambient"] = env.ambient_light_color
			elif child is DirectionalLight3D and child.is_in_group("sun") and not air.has("sun"):
				air["sun"] = child
				air["light"] = (child as DirectionalLight3D).light_color
		root.set_meta("air", air)
	var was: Dictionary = root.get_meta("air")
	if was.has("env"):
		var env: Environment = was.env
		env.fog_light_color = (was.fog as Color).lerp(Color("7a2436"), k * 0.8)
		env.ambient_light_color = (was.ambient as Color).lerp(Color("ffb7a4"), k * 0.45)
	if was.has("sun") and is_instance_valid(was.sun):
		(was.sun as DirectionalLight3D).light_color = (was.light as Color).lerp(Color("ffb294"), k * 0.55)


# --- Materials and nodes ------------------------------------------------------------------

static func _mat(path: String) -> ShaderMaterial:
	if not _materials.has(path):
		var material := ShaderMaterial.new()
		material.shader = load(path) as Shader
		if path == SKY:
			material.set_shader_parameter("moon_at", MOON_AT)
			material.set_shader_parameter("moon_r", MOON_R)
		# What lies behind is drawn after what stands before it, so its pixels are not painted twice.
		material.render_priority = 20 if path == SKY else (10 if path == FAR else 0)
		_materials[path] = material
	return _materials[path]


static func _ground_mat(court: int) -> ShaderMaterial:
	var key := "ground%d" % court
	if not _materials.has(key):
		var material := ShaderMaterial.new()
		material.shader = load(GROUND) as Shader
		material.set_shader_parameter("court", court)
		material.set_shader_parameter("heart", Vector2(BOSS_POS.x, BOSS_POS.z))
		material.set_shader_parameter("moon_at", MOON_AT)
		material.render_priority = 5
		_materials[key] = material
	return _materials[key]


static func _add(c: Dictionary, label: String, mesh: Mesh, material: Material, box := AABB()) -> GeometryInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if box.has_volume():
		node.custom_aabb = box
	(c.root as Node3D).add_child(node)
	return node


static func _many(c: Dictionary, label: String, mesh: Mesh, material: Material, places: Array[Transform3D], tints: Array[Color] = []) -> void:
	if places.is_empty() or mesh == null:
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = not tints.is_empty()
	multi.mesh = mesh
	multi.instance_count = places.size()
	for i in places.size():
		multi.set_instance_transform(i, places[i])
		if not tints.is_empty():
			multi.set_instance_color(i, tints[i])
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = multi
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(c.root as Node3D).add_child(node)


static func _spot(p: Vector3, yaw := 0.0, size := 1.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), p)


static func _solid(c: Dictionary, x: float, z: float, r: float) -> void:
	c.colliders.append(Vector3(x, z, r))


static func _colliders(c: Dictionary) -> void:
	var body := StaticBody3D.new()
	body.name = "ShrineSceneryCollision"
	body.collision_layer = 1
	for spot in c.colliders:
		var shape := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.radius = spot.z
		cylinder.height = 2.0
		shape.shape = cylinder
		shape.position = Vector3(spot.x, 1, spot.y)
		body.add_child(shape)
	(c.root as Node3D).add_child(body)


# --- The ground ---------------------------------------------------------------------------

static func _ground(c: Dictionary) -> void:
	var root: Node3D = c.root
	# The court: a fan of long triangles, its inlay is the shader's.
	var court := Kit.new()
	var sides := 72
	var heart := court._p(BOSS_POS, Vector3.UP, Color.WHITE)
	for i in sides + 1:
		var a := TAU * float(i) / float(sides)
		court._p(BOSS_POS + Vector3(cos(a), 0, sin(a)) * COURT, Vector3.UP, Color.WHITE)
	for i in sides:
		court.ix.append_array(PackedInt32Array([heart, heart + 1 + i, heart + 2 + i]))
	_add(c, "ShrineCourt", court.mesh(), _ground_mat(1))
	# The garden round it, from the court's edge to the rim, its beds and way as distances.
	var garden := Kit.new()
	var sectors := 132
	var rings := 14
	var paths: Array = layout().paths
	for r in rings + 1:
		for s in sectors + 1:
			var a := TAU * float(s % sectors) / float(sectors)
			var d := Vector2(cos(a), sin(a))
			var b := Vector2(BOSS_POS.x, BOSS_POS.z)
			# The rim as seen from the court's heart.
			var along := b.dot(d)
			var reach := -along + sqrt(maxf(0.0, along * along - b.length_squared() + RADIUS * RADIUS))
			var p := b + d * lerpf(COURT - 0.02, reach, float(r) / float(rings))
			garden.kind = clampf(_bed_distance(p), -9.0, 9.0)
			garden._p(Vector3(p.x, 0, p.y), Vector3.UP, Color.WHITE, Vector2.ZERO, 0.0)
			garden.uv[garden.uv.size() - 1].y = clampf(_way_distance(p, paths), -9.0, 9.0)
	for r in rings:
		for s in sectors:
			var k := r * (sectors + 1) + s
			garden._face(k, k + sectors + 1, k + sectors + 2, k + 1)
	_add(c, "ShrineGarden", garden.mesh(), _ground_mat(0))
	var body := StaticBody3D.new()
	body.name = "ShrineGroundCollision"
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = RADIUS + 1.0
	cylinder.height = 1.0
	shape.shape = cylinder
	shape.position.y = -0.5
	body.add_child(shape)
	root.add_child(body)


static func _bed_distance(p: Vector2) -> float:
	var out := 99.0
	for bed in BEDS:
		# Beds that touch run together softly.
		var d := p.distance_to(Vector2(bed.x, bed.y)) - float(bed.z)
		var h := clampf(0.5 + 0.5 * (out - d) / 2.4, 0.0, 1.0)
		out = lerpf(out, d, h) - 2.4 * h * (1.0 - h)
	return out


static func _way_distance(p: Vector2, paths: Array) -> float:
	var spawn: Vector3 = layout().spawn
	return minf(StarRegionArt._path_distance(p, paths) - 3.7, p.distance_to(Vector2(spawn.x, spawn.z)) - 7.4)


# --- Beyond the edge ----------------------------------------------------------------------

const CLOUD := 4.0
const FALL := 5.0


static func _backdrop(c: Dictionary) -> void:
	var rng: RandomNumberGenerator = c.rng
	var rich: bool = int(c.q) >= 1
	var dome := SphereMesh.new()
	dome.radius = 1.0
	dome.height = 2.0
	dome.radial_segments = 24
	dome.rings = 12
	_add(c, "ShrineSky", dome, _mat(SKY), AABB(Vector3(-300, -300, -300), Vector3(600, 600, 600)))
	var k := Kit.new()
	_cliff(k, rng)
	_clouds(k, rng, rich)
	_ridges(k, rng)
	for spot in [[Vector3(-74, -16, -92), 15.0, 58.0, true], [Vector3(80, -16, -86), 14.0, 50.0, true], [Vector3(-112, -16, -30), 16.0, 44.0, false], [Vector3(116, -16, 6), 18.0, 60.0, true],
			[Vector3(-104, -16, 62), 17.0, 52.0, true], [Vector3(88, -16, 88), 15.0, 40.0, false]]:
		_crag(k, spot[0], spot[1], spot[2], spot[3], rng)
	for spot in [[Vector3(-46, 21, -128), 11.0, 0.5], [Vector3(58, 32, -140), 9.0, 2.0], [Vector3(-96, 30, -66), 8.0, 1.1], [Vector3(104, 24, -52), 10.0, 4.0], [Vector3(-86, 14, 18), 9.0, 5.2], [Vector3(70, 10, 74), 8.0, 0.2]]:
		_isle(k, spot[0], spot[1], spot[2], rng)
	_add(c, "ShrineBeyond", k.mesh(), _mat(FAR), AABB(Vector3(-240, -40, -240), Vector3(480, 160, 480)))


## The mountain under the shrine falls away into the clouds.
static func _cliff(k: Kit, rng: RandomNumberGenerator) -> void:
	k.kind = Kit.MATT
	var n := 72
	var rows := [[RADIUS, 0.0, CLIFF.lightened(0.1)], [RADIUS + 1.2, -1.2, CLIFF], [RADIUS + 0.4, -5.0, CLIFF.darkened(0.15)], [RADIUS + 3.6, -9.0, CLIFF_DEEP], [RADIUS + 2.0, -22.0, CLIFF_DEEP.darkened(0.2)]]
	var points: Array = []
	for row in rows.size():
		var line: Array[Vector3] = []
		for i in n:
			var a := TAU * float(i) / float(n)
			var r: float = rows[row][0]
			var y: float = rows[row][1]
			if row > 0:
				r += rng.randf_range(-1.1, 1.1)
				y += rng.randf_range(-0.7, 0.7)
				# It steps back under the stair.
				if absf(cos(a)) < 0.13 and sin(a) > 0.0:
					r = RADIUS - 0.4
					y = float(rows[row][1]) - 3.0
			line.append(Vector3(cos(a) * r, y, sin(a) * r))
		points.append(line)
	for row in rows.size() - 1:
		for i in n:
			var j := (i + 1) % n
			var tone: Color = rows[row][2]
			var foot: Color = rows[row + 1][2]
			var shade := 0.10 * float((i * 7 + row * 3) % 4)
			k.tri(points[row][j], points[row][i], points[row + 1][i], tone.darkened(shade), tone.darkened(shade), foot.darkened(shade))
			k.tri(points[row][j], points[row + 1][i], points[row + 1][j], tone.darkened(shade * 0.6), foot.darkened(shade * 0.6), foot.darkened(shade * 0.6))


## The sea of cloud: rings of scalloped banks one behind the other, like cut paper, each with
## a moonlit crest and its own slow drift.
static func _clouds(k: Kit, rng: RandomNumberGenerator, rich: bool) -> void:
	var banks := [
		[67.0, -15.5, 5.0, 34, Color("5a4a94"), 1.0], [80.0, -14.0, 6.5, 30, Color("6c55a4"), -0.8], [98.0, -12.5, 8.5, 28, Color("8264b4"), 0.7],
		[122.0, -11.0, 11.0, 26, Color("9c74bf"), -0.55], [152.0, -10.0, 13.0, 24, Color("b987c6"), 0.4], [188.0, -9.0, 15.0, 22, Color("d79ccb"), -0.3]]
	k.kind = Kit.MATT
	for bank in banks:
		var radius: float = bank[0]
		var foot: float = bank[1]
		var tall: float = bank[2]
		var count: int = bank[3]
		var tone: Color = bank[4]
		var puffs: Array[Vector3] = []
		for i in count:
			puffs.append(Vector3((float(i) + rng.randf_range(-0.3, 0.3)) / float(count) * TAU, TAU / float(count) * rng.randf_range(0.55, 1.05), tall * rng.randf_range(0.35, 1.0)))
		var steps := 208 if rich else 144
		k.kind = CLOUD
		var base := k.v.size()
		for i in steps + 1:
			var a := TAU * float(i % steps) / float(steps)
			var y := 0.0
			for puff in puffs:
				var t := angle_difference(a, puff.x) / puff.y
				if absf(t) < 1.0:
					y = maxf(y, puff.z * sqrt(1.0 - t * t))
			var out := Vector3(cos(a), 0, sin(a))
			var crest := tone.lerp(Color("fff0fa"), 0.55)
			k._p(out * radius + Vector3(0, foot + y, 0), out, crest, Vector2.ZERO, float(bank[5]))
			k._p(out * (radius - 0.3) + Vector3(0, foot + y - 1.0 - tall * 0.05, 0), out, tone.lerp(crest, 0.35), Vector2.ZERO, float(bank[5]))
			k._p(out * (radius - 0.6) + Vector3(0, foot + y - 2.0 - tall * 0.28, 0), out, tone, Vector2.ZERO, float(bank[5]))
			k._p(out * (radius - 3.0) + Vector3(0, foot - 12.0, 0), out, tone.darkened(0.42), Vector2.ZERO, float(bank[5]))
		for i in steps:
			for r in 3:
				var q := base + i * 4 + r
				k._face(q, q + 4, q + 5, q + 1)
	# The deep under them.
	k.kind = CLOUD
	var deep := Color("3a3070")
	for i in 48:
		var a := TAU * float(i) / 48.0
		var b := TAU * float(i + 1) / 48.0
		var da := Vector3(cos(a), 0, sin(a))
		var db := Vector3(cos(b), 0, sin(b))
		var y := Vector3(0, -17, 0)
		k.quad(da * 50.0 + y, db * 50.0 + y, db * 215.0 + y, da * 215.0 + y, deep, Color("c08ac4"))
	# Puffs that lie against the mountain.
	for i in (34 if rich else 18):
		var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / (34.0 if rich else 18.0)
		var r := rng.randf_range(60.5, 65.0)
		var size := rng.randf_range(7.0, 13.0)
		k.sway = 0.0
		k.ball(Vector3(cos(a) * r, rng.randf_range(-14.0, -11.5), sin(a) * r), Vector3(size * 1.5, size * 0.75, size * 1.2), Color("a894d6"), Color("4c4088"), 9, 5, Basis(Vector3.UP, -a), 0.08, a)


## Ranges of mountains behind the clouds, one paler than the other, their crests moonlit.
static func _ridges(k: Kit, rng: RandomNumberGenerator) -> void:
	k.kind = Kit.MATT
	k.sway = 0.0
	var steps := 144
	for layer in 2:
		var radius := 176.0 + 32.0 * float(layer)
		var turn := rng.randf() * TAU
		var heights: Array[float] = []
		for i in steps:
			var a := TAU * float(i) / float(steps)
			var y := 0.0
			for wave in [[3.0, 1.0], [7.0, 0.55], [17.0, 0.30], [37.0, 0.16]]:
				y += float(wave[1]) * (1.0 - absf(sin(a * float(wave[0]) * 0.5 * 2.0 + turn * float(wave[0]))))
			# Low in the north, where the moon stands.
			var north := smoothstep(0.80, 0.97, -sin(a))
			heights.append(-6.0 + 9.0 * float(layer) + y * (21.0 + 5.0 * float(layer)) * (1.0 - 0.60 * north))
		var stone := Color("4d4790") if layer == 0 else Color("7565ac")
		for i in steps:
			var j := (i + 1) % steps
			var da := Vector3(cos(TAU * float(i) / float(steps)), 0, sin(TAU * float(i) / float(steps)))
			var db := Vector3(cos(TAU * float(j) / float(steps)), 0, sin(TAU * float(j) / float(steps)))
			var ta := da * radius + Vector3(0, heights[i], 0)
			var tb := db * radius + Vector3(0, heights[j], 0)
			# The slope that looks at the moon is the light one.
			var lit := clampf(0.5 + (heights[j] - heights[i]) * 0.11 * (1.0 if da.x > 0.0 else -1.0), 0.0, 1.0)
			var crest := stone.lerp(Color("dcd2f6"), 0.18 + 0.6 * lit)
			var body := stone.darkened(0.25 * (1.0 - lit))
			var ma := da * (radius - 5.0) + Vector3(0, heights[i] * 0.55 - 9.0, 0)
			var mb := db * (radius - 5.0) + Vector3(0, heights[j] * 0.55 - 9.0, 0)
			k.quad(tb, ta, ma, mb, crest, body)
			k.quad(mb, ma, da * (radius - 9.0) + Vector3(0, -14, 0), db * (radius - 9.0) + Vector3(0, -14, 0), body, stone.lerp(Color("b48acb"), 0.55))


## A tall crag standing in the clouds: buttressed rock, pines and maples on its ledges, and a
## fall down its face.
static func _crag(k: Kit, foot: Vector3, wide: float, tall: float, falls: bool, rng: RandomNumberGenerator) -> void:
	k.at = Transform3D(Basis(Vector3.UP, rng.randf() * TAU), foot)
	k.kind = Kit.MATT
	var n := 11
	var waist := [1.0, 0.80, 0.66, 0.60, 0.50, 0.52, 0.36]
	var rows := waist.size()
	var ribs: Array[float] = []
	for i in n:
		ribs.append(rng.randf_range(0.72, 1.18))
	var ring: Array = []
	for r in rows:
		var t := float(r) / float(rows - 1)
		var line: Array[Vector3] = []
		for i in n:
			var a := TAU * (float(i) + 0.35 * float(r % 2)) / float(n)
			var w := wide * float(waist[r]) * ribs[(i + r / 3) % n] * rng.randf_range(0.90, 1.10)
			line.append(Vector3(cos(a) * w, tall * (t + rng.randf_range(-0.045, 0.045)), sin(a) * w * 0.85))
		ring.append(line)
	for r in rows - 1:
		for i in n:
			var j := (i + 1) % n
			var t := float(r) / float(rows - 1)
			var tone := CLIFF.lerp(Color("a497d8"), t * 0.8).darkened(0.10 * float((i * 5 + r * 3) % 4))
			var foot_tone := CLIFF_DEEP.lerp(tone, clampf(t * 1.6, 0.2, 1.0))
			k.tri(ring[r + 1][j], ring[r + 1][i], ring[r][i], tone, tone, foot_tone)
			k.tri(ring[r + 1][j], ring[r][i], ring[r][j], tone.darkened(0.12), foot_tone, foot_tone)
	var top := Vector3(0, tall * 1.07, 0)
	for i in n:
		k.tri(ring[rows - 1][i], top, ring[rows - 1][(i + 1) % n], Color("6f8a86"), Color("9fc0ac"), Color("6f8a86"))
	for i in 9:
		var row := rng.randi_range(2, rows - 1)
		var p: Vector3 = ring[row][rng.randi_range(0, n - 1)]
		var red := i % 3 == 0
		k.ball(p * Vector3(0.94, 1.0, 0.94) + Vector3(0, 0.8, 0), Vector3(6.4, 3.2, 5.6) * rng.randf_range(0.55, 1.1) * (wide / 15.0), MAPLE.lerp(MAPLE_HOT, 0.4) if red else Color("5c9a88"), MAPLE_DEEP if red else Color("274a58"), 7, 4)
	k.at = Transform3D.IDENTITY
	if falls:
		# The fall faces the shrine.
		var face := -Vector3(foot.x, 0, foot.z).normalized()
		_fall(k, foot + face * wide * 0.46 + Vector3(0, tall * 0.95, 0), face, wide * 0.32, tall * 0.94, wide * 0.52)


## Falling water; a `thread` of it blows away into nothing, a true fall ends in spray.
static func _fall(k: Kit, top: Vector3, face: Vector3, wide: float, drop: float, lean: float, thread := false) -> void:
	var side := Vector3.UP.cross(face).normalized() * wide * 0.5
	var was := k.kind
	k.kind = FALL
	var base := k.v.size()
	var rows := 7
	for r in rows:
		var t := float(r) / float(rows - 1)
		var p := top + face * lean * sqrt(t) - Vector3(0, drop * t, 0)
		var tone := Color("d8ecff").lerp(Color("9fb4ea"), t)
		var spread := 1.0 - t * t if thread else 0.8 + 0.6 * t
		for s in 3:
			var x := float(s) - 1.0
			k._p(p + side * x * spread + face * (0.5 * (1.0 - x * x)), face, tone, Vector2((x + 1.0) * 0.5, drop * t))
	for r in rows - 1:
		for s in 2:
			var q := base + r * 3 + s
			k._face(q, q + 1, q + 4, q + 3)
	k.kind = Kit.MATT
	if not thread:
		for i in 4:
			var x := float(i) / 3.0 * 2.0 - 1.0
			k.ball(top + face * (lean + 1.0) - Vector3(0, drop, 0) + side * x * 1.5, Vector3(1, 0.7, 1) * wide * 0.9, Color("e8f0ff"), Color("8f88d0"), 7, 4)
	k.kind = was


## A floating isle: a hanging root of rock, a maple or a little shrine on its grass, a thread
## of water over its edge.
static func _isle(k: Kit, p: Vector3, r: float, yaw: float, rng: RandomNumberGenerator) -> void:
	k.at = _spot(p, yaw)
	k.kind = Kit.MATT
	k.lathe(Vector3.ZERO, [[0.0, -r * 1.5], [r * 0.22, -r * 1.05], [r * 0.5, -r * 0.62], [r * 0.82, -r * 0.26], [r, -r * 0.04]], CLIFF_DEEP, 9, Color("8478b4"), true)
	k.lathe(Vector3.ZERO, [[r, -r * 0.04], [r * 0.97, r * 0.05], [r * 0.55, r * 0.1], [0.0, r * 0.13]], Color("4f8a7c"), 11, Color("7cae92"))
	k.post(Vector3(r * 0.3, 0, r * 0.1), Vector3(r * 0.36, r * 0.7, 0), r * 0.07, r * 0.04, BARK, 5)
	for i in 4:
		var a := TAU * float(i) / 4.0 + 0.4
		k.ball(Vector3(r * 0.36 + cos(a) * r * 0.26, r * (0.78 + 0.12 * float(i % 2)), sin(a) * r * 0.24), Vector3(0.62, 0.44, 0.58) * r, MAPLE.lerp(MAPLE_HOT, 0.45), MAPLE_DEEP, 7, 4)
	_torii(k, Vector3(-r * 0.34, r * 0.08, r * 0.3), 0.0, r * 0.2, r * 0.5, false)
	k.kind = Kit.PAPER
	k.box(Vector3(-r * 0.35, r * 0.3, -r * 0.25), Vector3(r * 0.42, r * 0.3, r * 0.34), LAMP)
	k.kind = Kit.MATT
	k.roof(Vector3(-r * 0.35, r * 0.46, -r * 0.25), r * 0.8, r * 0.66, r * 0.28, TILE, GOLD, 0.4, 0.16, 4, 2)
	k.at = Transform3D.IDENTITY
	var face := -Vector3(p.x, 0, p.z).normalized()
	_fall(k, p + face * r * 0.9 + Vector3(0, r * 0.02, 0), face, r * 0.26, r * 2.3, r * 0.10, true)


# --- Gates --------------------------------------------------------------------------------

## A torii `half` metres from its middle to each post and `h` tall, looking along z.
static func _torii(k: Kit, p: Vector3, yaw: float, half: float, h: float, fine := true) -> void:
	var was := k.at
	k.at = k.at * _spot(p, yaw)
	k.kind = Kit.MATT
	var r := h * 0.062
	var sides := 14 if fine else 5
	for s in [-1.0, 1.0]:
		var foot := Vector3(s * half * 1.06, 0, 0)
		var head := Vector3(s * half * 0.94, h * 0.9, 0)
		if fine:
			k.tube([foot, foot.lerp(head, 0.1), foot.lerp(head, 0.55), head], [r * 1.12, r * 1.06, r, r * 0.92], VERMILION_DARK, sides, VERMILION)
		else:
			k.post(foot, head, r * 1.12, r * 0.92, VERMILION_DARK, sides, VERMILION)
		k.tube([foot + Vector3(0, -0.1, 0), foot.lerp(head, 0.13)], [r * 1.34, r * 1.26], LACQUER, sides)
		if fine:
			k.lathe(foot, [[r * 1.9, 0.0], [r * 1.8, r * 0.5], [r * 1.4, r * 0.62]], GRANITE, 12)
			k.kind = Kit.GOLD
			for t in [0.14, 0.72]:
				var b := foot.lerp(head, float(t))
				k.lathe(b, [[r * 1.2, -r * 0.16], [r * 1.24, 0.0], [r * 1.2, r * 0.16]], GOLD, 14)
			k.kind = Kit.MATT
	# The tie beam with its wedges.
	k.box(Vector3(0, h * 0.72, 0), Vector3(half * 2.5, h * 0.062, h * 0.05), VERMILION)
	# The two upper beams, bent up at their ends, the topmost roofed in black.
	for row in [[0.90, 1.24, 0.066, 0.075, VERMILION], [0.955, 1.42, 0.045, 0.105, LACQUER]]:
		var reach: float = half * float(row[1])
		var steps := 10 if fine else 4
		var base := float(row[0]) * h
		var tone: Color = row[4]
		for i in steps:
			var x0 := lerpf(-reach, reach, float(i) / float(steps))
			var x1 := lerpf(-reach, reach, float(i + 1) / float(steps))
			var y0 := base + h * 0.055 * pow(absf(x0) / reach, 2.4)
			var y1 := base + h * 0.055 * pow(absf(x1) / reach, 2.4)
			_beam(k, Vector3(x0, y0, 0), Vector3(x1, y1, 0), h * float(row[2]), h * float(row[3]), tone, i == 0, i == steps - 1)
	k.kind = Kit.GOLD
	for s in [-1.0, 1.0]:
		k.box(Vector3(s * half * 1.42, h * 1.01, 0), Vector3(h * 0.012, h * 0.06, h * 0.115), GOLD)
	if fine:
		for s in [-1.0, 1.0]:
			k.box(Vector3(s * half * 1.25, h * 0.72, 0), Vector3(h * 0.012, h * 0.075, h * 0.062), GOLD)
	k.kind = Kit.MATT
	k.at = was


static func _beam(k: Kit, a: Vector3, b: Vector3, tall: float, deep: float, col: Color, first: bool, last: bool) -> void:
	var u := Vector3(0, tall * 0.5, 0)
	var f := Vector3(0, 0, deep * 0.5)
	k.quad(a + u + f, b + u + f, b - u + f, a - u + f, col, col.darkened(0.25))
	k.quad(b + u - f, a + u - f, a - u - f, b - u - f, col, col.darkened(0.25))
	k.quad(a + u - f, b + u - f, b + u + f, a + u + f, col.lightened(0.12))
	k.quad(a - u + f, b - u + f, b - u - f, a - u - f, col.darkened(0.35))
	if first:
		k.quad(a + u - f, a + u + f, a - u + f, a - u - f, col)
	if last:
		k.quad(b + u + f, b + u - f, b - u - f, b - u + f, col)


## A braided shimenawa from `a` to `b`, thick in its middle, with straw tassels and paper
## streamers hanging from it.
static func _shimenawa(k: Kit, a: Vector3, b: Vector3, thick: float, sag: float, tassels: int) -> void:
	k.kind = Kit.MATT
	var points: Array = []
	var radii: Array = []
	var steps := 18
	for i in steps + 1:
		var t := float(i) / float(steps)
		points.append(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
		radii.append(thick * (0.36 + 0.64 * sin(t * PI)))
	k.tube(points, radii, STRAW, 12, Color(0, 0, 0, 0), 0.85 / thick, 0.5)
	for i in tassels:
		var t := (float(i) + 0.5) / float(tassels)
		var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t) + thick * (0.36 + 0.64 * sin(t * PI)) * 0.8, 0)
		k.sway = 0.5
		k.lathe(p, [[thick * 0.62, -thick * 3.0], [thick * 0.42, -thick * 1.4], [thick * 0.2, -thick * 0.5], [thick * 0.3, 0.0]], STRAW.darkened(0.18), 9, STRAW, false, Basis.IDENTITY, Vector2(0.0, 0.0))
		k.kind = Kit.GOLD
		k.lathe(p + Vector3(0, -thick * 0.55, 0), [[thick * 0.26, -thick * 0.12], [thick * 0.29, 0.0], [thick * 0.26, thick * 0.12]], GOLD, 9)
		k.kind = Kit.MATT
		k.sway = 0.0
	for i in tassels + 1:
		var t := clampf(float(i) / float(tassels), 0.07, 0.93)
		var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t) + thick * (0.36 + 0.64 * sin(t * PI)) * 0.7, 0)
		_streamer(k, p + Vector3(0, 0, thick * 0.3), thick * 0.62)


## A folded paper streamer (shide) hanging from `p`.
static func _streamer(k: Kit, p: Vector3, size: float, facing := Basis.IDENTITY) -> void:
	k.kind = Kit.MATT
	var x := 0.0
	var y := 0.0
	for i in 4:
		k.sway = 0.4 + 0.45 * float(i)
		var w := size * 0.95
		var h := size * 1.15
		var a := p + facing * Vector3(x - w * 0.5, y, 0)
		var b := p + facing * Vector3(x + w * 0.5, y, 0)
		var d := p + facing * Vector3(x + w * 0.5 + size * 0.2, y - h, size * 0.12)
		var e := p + facing * Vector3(x - w * 0.5 + size * 0.2, y - h, size * 0.12)
		k.quad(a, b, d, e, PAPER_WHITE, PAPER_WHITE.darkened(0.12))
		x += size * (0.55 if i % 2 == 0 else -0.35)
		y -= h * 0.86
	k.sway = 0.0


static func _gates(c: Dictionary) -> void:
	var k := Kit.new()
	var z: float = GREAT_TORII[0]
	var half: float = GREAT_TORII[1]
	var h: float = GREAT_TORII[2]
	_torii(k, Vector3(0, 0, z), 0.0, half, h)
	k.at = _spot(Vector3(0, 0, z))
	# The name board under the top beam: a gold frame round a fox's face.
	k.kind = Kit.GOLD
	k.box(Vector3(0, h * 0.812, 0.1), Vector3(2.0, 1.9, 0.5), GOLD)
	k.kind = Kit.MATT
	k.box(Vector3(0, h * 0.812, 0.16), Vector3(1.65, 1.55, 0.5), Color("3a1a3c"))
	_fox_crest(k, Transform3D(Basis.IDENTITY, Vector3(0, h * 0.812, 0.43)), 1.2)
	_shimenawa(k, Vector3(-half * 0.92, h * 0.70, 0), Vector3(half * 0.92, h * 0.70, 0), 0.72, 1.5, 4)
	k.at = Transform3D.IDENTITY
	for s in [-1.0, 1.0]:
		_solid(c, s * half * 1.06, z, 1.35)
		c.lights.append([3, Vector3(s * half * 1.06, 0.05, z), 3.2, 3.2, Color("0a0820"), 0.75])
	for gate in WAY_TORII:
		_torii(k, Vector3(0, 0, gate[0]), 0.0, gate[1], gate[2])
		k.at = _spot(Vector3(0, 0, gate[0]))
		_shimenawa(k, Vector3(-gate[1] * 0.9, gate[2] * 0.70, 0), Vector3(gate[1] * 0.9, gate[2] * 0.70, 0), 0.2, 0.42, 3)
		for s in [-1.0, 1.0]:
			_solid(c, s * float(gate[1]) * 1.06, gate[0], 0.62)
			c.lights.append([3, Vector3(s * float(gate[1]) * 1.06, 0.05, gate[0]), 1.7, 1.7, Color("0a0820"), 0.7])
			_chochin(k, Vector3(s * float(gate[1]) * 0.62, float(gate[2]) * 0.69, 0), 0.62)
		k.at = Transform3D.IDENTITY
	_add(c, "ShrineGates", k.mesh(), _mat(TALL))
	# A thousand smaller gates climb the ridges east and west.
	var small := Kit.new()
	_torii(small, Vector3.ZERO, 0.0, 1.9, 4.4, false)
	var rows: Array[Transform3D] = []
	for s in [-1.0, 1.0]:
		var n := 22 if int(c.q) >= 1 else 13
		for i in n:
			var t := float(i) / float(n - 1)
			var a := lerpf(0.10, -0.58, t)
			var r := 58.5 + 15.0 * t
			var p := Vector3(cos(a) * r * s, lerpf(-0.6, 8.0, t * t), sin(a) * r)
			var b := lerpf(0.10, -0.58, t + 0.02)
			var ahead := Vector3(cos(b) * (58.5 + 15.0 * (t + 0.02)) * s, 0, sin(b) * (58.5 + 15.0 * (t + 0.02))) - Vector3(p.x, 0, p.z)
			rows.append(_spot(p, atan2(ahead.x, ahead.z)))
	_many(c, "ShrineGateRows", small.mesh(), _mat(TALL), rows)


## A fox's face in white, vermilion and gold on a board (its middle at `place`, facing +z).
static func _fox_crest(k: Kit, place: Transform3D, size: float) -> void:
	var was := k.at
	k.at = k.at * place
	k.kind = Kit.MATT
	var s := size * 0.5
	var white := Color("fbf6ff")
	k.tri(Vector3(-0.78, 0.25, 0) * s, Vector3(0.78, 0.25, 0) * s, Vector3(0, -0.95, 0.02) * s, white, white, white.darkened(0.08))
	k.tri(Vector3(-0.82, 0.95, 0) * s, Vector3(-0.12, 0.27, 0) * s, Vector3(-0.8, 0.1, 0) * s, VERMILION, white, white)
	k.tri(Vector3(0.12, 0.27, 0) * s, Vector3(0.82, 0.95, 0) * s, Vector3(0.8, 0.1, 0) * s, white, VERMILION, white)
	for x in [-1.0, 1.0]:
		k.tri(Vector3(x * 0.55 - 0.2, 0.08, 0.02) * s, Vector3(x * 0.55 + 0.2, 0.08, 0.02) * s, Vector3(x * 0.26, -0.22, 0.02) * s, VERMILION, VERMILION, VERMILION)
	k.tri(Vector3(-0.12, -0.72, 0.03) * s, Vector3(0.12, -0.72, 0.03) * s, Vector3(0, -0.95, 0.03) * s, LACQUER, LACQUER, LACQUER)
	k.kind = Kit.GOLD
	k.tri(Vector3(-0.1, 0.2, 0.02) * s, Vector3(0, 0.42, 0.02) * s, Vector3(0.1, 0.2, 0.02) * s, GOLD, GOLD, GOLD)
	k.kind = Kit.MATT
	k.at = was


## A red paper lantern hanging from `p`.
static func _chochin(k: Kit, p: Vector3, size: float, tone := LAMP_DEEP) -> void:
	k.kind = Kit.MATT
	k.box(p + Vector3(0, -size * 0.12, 0), Vector3(size * 0.42, size * 0.16, size * 0.42), LACQUER)
	k.box(p + Vector3(0, -size * 1.62, 0), Vector3(size * 0.38, size * 0.14, size * 0.38), LACQUER)
	k.kind = Kit.PAPER
	k.lathe(p + Vector3(0, -size * 1.56, 0), [[size * 0.24, 0.0], [size * 0.52, size * 0.32], [size * 0.58, size * 0.7], [size * 0.5, size * 1.08], [size * 0.22, size * 1.4]], tone, 8, tone.lightened(0.25), false, Basis.IDENTITY, Vector2(4.6 / size, 0.35))
	k.kind = Kit.MATT


# --- Halls --------------------------------------------------------------------------------

static func _halls(c: Dictionary) -> void:
	var fine: bool = int(c.q) >= 1
	var k := Kit.new()
	# Two great halls frame the moon, a pagoda stands east and west.
	for s in [-1.0, 1.0]:
		var p := Vector3(s * 47.0, 0.0, -61.0)
		var yaw := atan2(-p.x, -12.0 - p.z) * 0.72
		_mound(k, p, 19.0, 0.0)
		_hall(k, p, yaw, 19.0, 14.0, 3, fine)
		_bridge(k, Vector3(s * 35.5, 0.0, -43.5), Vector3(s * 41.0, 1.4, -51.0))
		var q := Vector3(s * 76.0, 6.5, -8.0)
		_mound(k, q, 12.0, 6.5)
		_pagoda(k, q, atan2(-q.x, -q.z), 9.0, 5, fine)
	_garland(k)
	# Maples and pines cling to the cliff, most of them in the south under the arriving eye.
	for i in 22:
		var a := PI * 0.5 + (float(i) + 0.5 - 11.0) * 0.105 + signf(float(i) - 10.5) * 0.07
		_shrub(k, Vector3(cos(a), 0, sin(a)) * (RADIUS + 1.4) + Vector3(0, -1.8 - 1.9 * float((i * 5) % 4), 0), Vector3(4.6, 2.5, 3.8) * (0.75 + 0.14 * float((i * 3) % 5)), i % 3 != 1, a)
	_add(c, "ShrineHalls", k.mesh(), _mat(TALL))
	# The balustrade round the rim: nobody walks past it.
	var rail := Kit.new()
	var step := TAU * 55.0 / 66.0
	rail.box(Vector3(0, 0.62, 0), Vector3(0.34, 1.24, 0.34), VERMILION, Basis.IDENTITY, 0.3)
	rail.box(Vector3(0, 0.05, 0), Vector3(0.62, 0.3, 0.62), GRANITE)
	rail.kind = Kit.GOLD
	rail.lathe(Vector3(0, 1.24, 0), [[0.24, 0.04], [0.14, 0.18], [0.22, 0.34], [0.0, 0.62]], GOLD, 7)
	rail.kind = Kit.MATT
	for y in [1.02, 0.55]:
		rail.box(Vector3(step * 0.5, y, 0), Vector3(step, 0.13, 0.15), VERMILION, Basis.IDENTITY, 0.25)
	rail.box(Vector3(step * 0.5, 0.78, 0), Vector3(0.12, 0.4, 0.1), VERMILION)
	var places: Array[Transform3D] = []
	for i in 66:
		if i == 15 or i == 16:
			continue  # The stair's head: a rope hangs there (_stair).
		var a := TAU * (float(i) + 0.5) / 66.0
		places.append(_spot(Vector3(cos(a) * 55.0, 0, sin(a) * 55.0), -a - PI * 0.5 - PI / 66.0))
	_many(c, "ShrineBalustrade", rail.mesh(), _mat(SOLID), places)


## A cushion of leaves, maple red or pine green.
static func _shrub(k: Kit, p: Vector3, size: Vector3, red: bool, turn: float) -> void:
	k.kind = Kit.LEAF
	k.leaf = Vector2(round(size.x * 3.4), size.y * 2.6)
	k.ball(p, size, MAPLE.lerp(MAPLE_HOT, 0.35) if red else Color("5c9a88"), MAPLE_DEEP if red else Color("274a58"), 8, 5, Basis(Vector3.UP, -turn), 0.10, turn * 9.0)
	k.leaf = Vector2.ZERO
	k.kind = Kit.MATT


## Paper lanterns on a rope from pole to pole along the northern rim, under the moon.
static func _garland(k: Kit) -> void:
	var tops: Array[Vector3] = []
	for i in 9:
		var a := -PI * 0.5 + (float(i) - 4.0) * 0.17
		var foot := Vector3(cos(a), 0, sin(a)) * 55.9
		k.kind = Kit.MATT
		k.post(foot - Vector3(0, 0.5, 0), foot + Vector3(0, 5.6, 0), 0.17, 0.12, VERMILION_DARK, 6, VERMILION)
		k.kind = Kit.GOLD
		k.lathe(foot + Vector3(0, 5.6, 0), [[0.2, 0.0], [0.26, 0.16], [0.0, 0.5]], GOLD, 6)
		tops.append(foot + Vector3(0, 5.4, 0))
	k.kind = Kit.MATT
	for i in 8:
		var points: Array = []
		var radii: Array = []
		for j in 9:
			var t := float(j) / 8.0
			points.append(tops[i].lerp(tops[i + 1], t) - Vector3(0, 4.4 * t * (1.0 - t), 0))
			radii.append(0.045)
		k.tube(points, radii, STRAW, 3)
		for j in [2, 4, 6]:
			_chochin(k, points[j], 0.8, LAMP_DEEP if j == 4 else Color("ff6a3c"))


## The stair the hero has climbed: out of the clouds up to the arrival, a sacred rope across
## its head. Nobody walks on it (the rim's wall runs before it).
static func _stair(k: Kit, c: Dictionary) -> void:
	var half := 5.2
	var steps := 34
	var deep := 0.86
	var fall := 0.41
	var stone := Color("aaa4d2")
	k.kind = Kit.MATT
	for i in steps:
		var y := -fall * float(i) - 0.02
		var z := 55.1 + deep * float(i)
		var tone := stone.darkened(0.06 * float(i % 2) + 0.008 * float(i))
		var left := -half
		for band in [[-3.55, VERMILION_DARK.darkened(0.12)], [-3.35, GOLD], [3.35, tone], [3.55, GOLD], [half, VERMILION_DARK.darkened(0.12)]]:
			var right: float = band[0]
			k.quad(Vector3(left, y, z), Vector3(right, y, z), Vector3(right, y, z + deep), Vector3(left, y, z + deep), band[1])
			left = right
		k.quad(Vector3(-half, y, z + deep), Vector3(half, y, z + deep), Vector3(half, y - fall, z + deep), Vector3(-half, y - fall, z + deep), Color("bcb4e2"), tone.darkened(0.1))
	var run := deep * float(steps)
	var foot := -fall * float(steps)
	for s in [-1.0, 1.0]:
		# Its walls, with a lacquered rail on posts.
		var x: float = s * half
		var a := Vector3(x, 0.45, 55.4)
		var b := Vector3(x, foot + 0.45, 55.4 + run)
		var w := Vector3(0.75, 0, 0)
		k.quad(a - w, a + w, b + w, b - w, GRANITE.lightened(0.12), GRANITE_DARK)
		k.quad(a + w * s, b + w * s, b + w * s - Vector3(0, 7, 0), a + w * s - Vector3(0, 7, 0), GRANITE_DARK, CLIFF_DEEP)
		k.quad(b - w * s, a - w * s, a - w * s - Vector3(0, 1.2, 0), b - w * s - Vector3(0, 1.2, 0), GRANITE_DARK)
		k.post(a + Vector3(0, 1.1, 0), b + Vector3(0, 1.1, 0), 0.13, 0.13, VERMILION, 6)
		for i in 6:
			var p := a.lerp(b, (float(i) + 0.6) / 6.0)
			k.box(p + Vector3(0, 0.55, 0), Vector3(0.3, 1.3, 0.3), VERMILION, Basis.IDENTITY, 0.3)
			k.kind = Kit.GOLD
			k.box(p + Vector3(0, 1.28, 0), Vector3(0.36, 0.18, 0.36), GOLD)
			k.kind = Kit.MATT
		# The posts that hold the rope.
		k.box(Vector3(x, 0.2, 54.7), Vector3(1.0, 0.4, 1.0), GRANITE)
		k.box(Vector3(x, 1.25, 54.7), Vector3(0.52, 2.1, 0.52), VERMILION, Basis.IDENTITY, 0.3)
		k.kind = Kit.GOLD
		k.lathe(Vector3(x, 2.3, 54.7), [[0.32, 0.0], [0.38, 0.1], [0.2, 0.24], [0.33, 0.46], [0.2, 0.68], [0.0, 0.92]], GOLD, 9)
		k.kind = Kit.MATT
	_shimenawa(k, Vector3(-half, 1.75, 54.7), Vector3(half, 1.75, 54.7), 0.2, 0.32, 3)


## The rock a building stands on, down into the clouds.
static func _mound(k: Kit, p: Vector3, r: float, top: float) -> void:
	k.kind = Kit.MATT
	var rng := RandomNumberGenerator.new()
	rng.seed = int(p.x * 13.0 + p.z * 7.0) + 4000
	var foot := Vector3(p.x, 0, p.z)
	var n := 16
	var rows := [[1.04, top - 0.05], [1.06, top - 1.6], [1.0, top - 6.0], [1.14, top - 11.0], [1.05, minf(top - 16.0, -20.0)]]
	var ring: Array = []
	for row in rows.size():
		var line: Array[Vector3] = []
		for i in n:
			var a := TAU * float(i) / float(n)
			var w := r * float(rows[row][0]) * (1.0 if row == 0 else rng.randf_range(0.88, 1.10))
			line.append(foot + Vector3(cos(a) * w, float(rows[row][1]) + (0.0 if row == 0 else rng.randf_range(-1.0, 1.0)), sin(a) * w))
		ring.append(line)
	for row in rows.size() - 1:
		for i in n:
			var j := (i + 1) % n
			var tone := CLIFF.lightened(0.10).lerp(CLIFF_DEEP, float(row) / 3.0).darkened(0.09 * float((i * 7 + row * 3) % 4))
			k.tri(ring[row][j], ring[row][i], ring[row + 1][i], tone, tone, tone.darkened(0.14))
			k.tri(ring[row][j], ring[row + 1][i], ring[row + 1][j], tone.darkened(0.08), tone.darkened(0.2), tone.darkened(0.2))
	k.lathe(foot, [[r * 1.04, top - 0.05], [0.0, top + 0.02]], GRANITE_DARK, 16, GRANITE)
	# Shrubs cling to it.
	for i in 5:
		_shrub(k, ring[1 + i % 2][(i * 5 + 2) % n], Vector3(4.4, 2.6, 4.4) * rng.randf_range(0.7, 1.15), i % 2 == 0, float(i))


static func _bridge(k: Kit, a: Vector3, b: Vector3) -> void:
	var side := (b - a).cross(Vector3.UP).normalized() * 1.6
	var steps := 7
	for i in steps:
		var t0 := float(i) / float(steps)
		var t1 := float(i + 1) / float(steps)
		var p := a.lerp(b, t0) + Vector3(0, sin(t0 * PI) * 1.5, 0)
		var q := a.lerp(b, t1) + Vector3(0, sin(t1 * PI) * 1.5, 0)
		k.kind = Kit.MATT
		k.quad(p - side, q - side, q + side, p + side, Color("8a5a52"))
		k.quad(p + side, q + side, q + side - Vector3(0, 0.6, 0), p + side - Vector3(0, 0.6, 0), VERMILION_DARK)
		k.quad(q - side, p - side, p - side - Vector3(0, 0.6, 0), q - side - Vector3(0, 0.6, 0), VERMILION_DARK)
		for s in [-1.0, 1.0]:
			k.post(p + side * s + Vector3(0, 1.0, 0), q + side * s + Vector3(0, 1.0, 0), 0.1, 0.1, VERMILION, 4)
			k.post(p + side * s, p + side * s + Vector3(0, 1.25, 0), 0.12, 0.12, VERMILION, 5)


## A shrine hall of `tiers` roofs, `w` x `d` at its lowest floor, facing +z before `yaw`.
static func _hall(k: Kit, p: Vector3, yaw: float, w: float, d: float, tiers: int, fine: bool) -> void:
	var was := k.at
	k.at = _spot(p, yaw)
	k.kind = Kit.MATT
	k.box(Vector3(0, 0.9, 0), Vector3(w + 6.0, 1.8, d + 6.0), GRANITE, Basis.IDENTITY, 0.35, 0.97)
	for i in 5:
		k.box(Vector3(0, 0.18 + 0.34 * float(i), d * 0.5 + 5.6 - 0.55 * float(i)), Vector3(6.0, 0.36, 0.7), GRANITE.lightened(0.06))
	var y := 1.8
	var tw := w
	var td := d
	for tier in tiers:
		var wall := 4.4 - 0.7 * float(tier)
		_storey(k, Vector3(0, y, 0), tw * 0.74, td * 0.72, wall, tw * 0.94, td * 0.94, 6 - tier, fine)
		var rise := 2.6 + 0.5 * float(tiers - tier) if tier < tiers - 1 else 6.2
		k.roof(Vector3(0, y + wall, 0), tw * 1.32, td * 1.36, rise, TILE if tier % 2 == 0 else TILE_PALE, GOLD, 0.62 if tier < tiers - 1 else 0.5, 0.14, 8 if fine else 4, 4 if fine else 2)
		for s in [-1.0, 1.0]:
			for e in [-1.0, 1.0]:
				_chochin(k, Vector3(s * tw * 0.58, y + wall + 0.6, e * td * 0.58), 0.95)
		y += wall + rise * 0.52
		tw *= 0.70
		td *= 0.70
	k.at = was
	k.kind = Kit.MATT


## One storey: posts round it, a rail, and walls of lit paper between lacquer frames.
static func _storey(k: Kit, p: Vector3, w: float, d: float, h: float, pw: float, pd: float, bays: int, fine: bool) -> void:
	k.kind = Kit.MATT
	k.box(p + Vector3(0, 0.14, 0), Vector3(pw + 0.7, 0.28, pd + 0.7), Color("7a4048"))
	for face in 4:
		var turn := Basis(Vector3.UP, PI * 0.5 * float(face))
		var wide := w if face % 2 == 0 else d
		var deep := d if face % 2 == 0 else w
		var pwide := pw if face % 2 == 0 else pd
		var pdeep := pd if face % 2 == 0 else pw
		var n := bays if face % 2 == 0 else maxi(2, bays - 2)
		var z := deep * 0.5
		k.kind = Kit.PAPER
		k.quad(p + turn * Vector3(-wide * 0.5, h * 0.80, z), p + turn * Vector3(wide * 0.5, h * 0.80, z), p + turn * Vector3(wide * 0.5, 0.25, z), p + turn * Vector3(-wide * 0.5, 0.25, z), LAMP.lerp(LAMP_DEEP, 0.35), LAMP)
		k.kind = Kit.MATT
		k.box(p + turn * Vector3(0, h * 0.9, z), _span(turn, Vector3(wide + 0.3, h * 0.22, 0.3)), WALL)
		for y in [0.46, 0.78]:
			k.box(p + turn * Vector3(0, h * float(y), z + 0.08), _span(turn, Vector3(wide, 0.14, 0.12)), LACQUER)
		var bars := n * (4 if fine else 2)
		for i in bars + 1:
			var x := lerpf(-wide * 0.5, wide * 0.5, float(i) / float(bars))
			k.quad(p + turn * Vector3(x - 0.06, h * 0.8, z + 0.05), p + turn * Vector3(x + 0.06, h * 0.8, z + 0.05), p + turn * Vector3(x + 0.06, 0.25, z + 0.05), p + turn * Vector3(x - 0.06, 0.25, z + 0.05), LACQUER)
		for i in n:
			var x := lerpf(-pwide * 0.5, pwide * 0.5, float(i) / float(n))
			k.post(p + turn * Vector3(x, 0.2, pdeep * 0.5), p + turn * Vector3(x, h, pdeep * 0.5), 0.27, 0.25, VERMILION, 7)
		k.box(p + turn * Vector3(0, h * 0.95, pdeep * 0.5), _span(turn, Vector3(pwide, 0.34, 0.3)), VERMILION)
		k.box(p + turn * Vector3(0, 0.95, pdeep * 0.5), _span(turn, Vector3(pwide, 0.12, 0.14)), VERMILION_DARK)


static func _span(turn: Basis, size: Vector3) -> Vector3:
	var out := turn * size
	return Vector3(absf(out.x), absf(out.y), absf(out.z))


static func _pagoda(k: Kit, p: Vector3, yaw: float, w: float, tiers: int, fine: bool) -> void:
	var was := k.at
	k.at = _spot(p, yaw)
	k.kind = Kit.MATT
	k.box(Vector3(0, 0.6, 0), Vector3(w + 4.0, 1.2, w + 4.0), GRANITE, Basis.IDENTITY, 0.35, 0.96)
	var y := 1.2
	var tw := w
	for tier in tiers:
		var wall := 3.0 - 0.16 * float(tier)
		_storey(k, Vector3(0, y, 0), tw * 0.66, tw * 0.66, wall, tw * 0.86, tw * 0.86, 3, fine and tier < 3)
		var rise := 1.9 if tier < tiers - 1 else 3.4
		k.roof(Vector3(0, y + wall, 0), tw * 1.5, tw * 1.5, rise, TILE if tier % 2 == 0 else TILE_PALE, GOLD, 0.42 if tier < tiers - 1 else 0.05, 0.13, 6 if fine else 4, 3 if fine else 2)
		y += wall + rise * 0.55
		tw *= 0.88
	k.kind = Kit.GOLD
	k.post(Vector3(0, y + 1.0, 0), Vector3(0, y + 7.0, 0), 0.2, 0.08, GOLD, 6)
	for i in 5:
		k.lathe(Vector3(0, y + 2.4 + 0.75 * float(i), 0), [[0.2, -0.08], [0.95 - 0.12 * float(i), 0.0], [0.2, 0.08]], GOLD, 9)
	k.ball(Vector3(0, y + 7.2, 0), Vector3.ONE * 0.8, GOLD, GOLD, 7, 4)
	k.at = was
	k.kind = Kit.MATT


# --- The way: lanterns, stone foxes, the board ------------------------------------------------

static func _way(c: Dictionary) -> void:
	# Stone lanterns.
	var toro := Kit.new()
	_toro(toro)
	var lamps: Array[Transform3D] = []
	var spots: Array[Vector3] = []
	for z in [41.6, 33.8, 28.6, 23.4]:
		for s in [-1.0, 1.0]:
			spots.append(Vector3(s * (5.6 if z < 40.0 else 8.6), 0, z))
	for s in [-1.0, 1.0]:
		for p in [Vector3(22, 0, 27.5), Vector3(33.5, 0, 22), Vector3(39, 0, 11.5), Vector3(41.5, 0, -3), Vector3(41, 0, -18.5), Vector3(37, 0, -33.5), Vector3(26, 0, -45.5), Vector3(11.5, 0, 39.5), Vector3(9.5, 0, 50.5)]:
			spots.append(Vector3(p.x * s, 0, p.z))
	for s in [-1.0, 1.0]:
		for z in [59.0, 66.0]:
			var p := Vector3(s * 7.0, -0.62 * (z - 55.0) / 1.3 - 0.2, z)
			lamps.append(_spot(p, 0.0, 1.15))
			c.lights.append([4, p + Vector3(0, 2.0, 0), 1.8, 1.8, LAMP, 0.5])
	for p in spots:
		lamps.append(_spot(p, atan2(-p.x, -12.0 - p.z), 1.0))
		_solid(c, p.x, p.z, 0.5)
		c.lights.append([3, p + Vector3(0, 0.04, 0), 1.3, 1.3, Color("0a0820"), 0.7])
		c.lights.append([2, p + Vector3(0, 0.06, 0), 3.8, 3.8, Color("ffb45a"), 0.36])
		c.lights.append([4, p + Vector3(0, 1.72, 0), 1.3, 1.3, LAMP, 0.42])
	_many(c, "ShrineLanterns", toro.mesh(), _mat(SOLID), lamps)
	# Stone foxes: two great ones keep the court's door, smaller ones the way.
	var fox := Kit.new()
	_stone_fox(fox)
	var foxes: Array[Transform3D] = []
	for s in [-1.0, 1.0]:
		for spot in [[Vector3(9.6, 0, 24.8), 1.55, 0.0], [Vector3(13.4, 0, 39.8), 1.15, 0.12], [Vector3(6.9, 0, 30.8), 0.72, 0.5]]:
			var p := Vector3(spot[0].x * s, 0, spot[0].z)
			var size: float = spot[1]
			foxes.append(Transform3D(Basis(Vector3.UP, -s * float(spot[2])) * Basis.from_scale(Vector3(s, 1, 1) * size), p))
			_solid(c, p.x, p.z, 1.15 * size)
			c.lights.append([3, p + Vector3(0, 0.05, 0), 2.6 * size, 2.6 * size, Color("0a0820"), 0.75])
	_many(c, "ShrineFoxes", fox.mesh(), _mat(SOLID), foxes)
	# The board at the arrival, and garden stones.
	var k := Kit.new()
	_board(k, sign_spot())
	_stair(k, c)
	c.colliders.append(Vector3(sign_spot().x, sign_spot().z, 1.0))
	var rng: RandomNumberGenerator = c.rng
	for bed in BEDS:
		for i in 2:
			var a := rng.randf() * TAU
			var r := float(bed.z) * rng.randf_range(0.55, 0.85)
			var p := Vector3(bed.x + cos(a) * r, 0, bed.y + sin(a) * r)
			var size := rng.randf_range(0.8, 1.7)
			if p.length() > 53.5 or p.distance_to(BOSS_POS) < COURT + 1.6:
				continue
			_rock(k, p, size, rng)
			if size > 1.1:
				_solid(c, p.x, p.z, size * 0.5)
	_add(c, "ShrineStones", k.mesh(), _mat(SOLID))


static func _rock(k: Kit, p: Vector3, size: float, rng: RandomNumberGenerator) -> void:
	k.ball(p + Vector3(0, size * 0.22, 0), Vector3(size * 1.25, size * 0.95, size), GRANITE, GRANITE_DARK.darkened(0.2), 7, 4, Basis(Vector3.UP, rng.randf() * TAU), 0.09, rng.randf() * TAU)


## A stone lantern 2.4 m tall, its light on every side.
static func _toro(k: Kit) -> void:
	k.lathe(Vector3.ZERO, [[0.62, 0.0], [0.6, 0.16], [0.4, 0.3]], GRANITE_DARK, 6, GRANITE, true)
	k.lathe(Vector3(0, 0.3, 0), [[0.25, 0.0], [0.19, 0.28], [0.22, 0.56], [0.19, 0.84], [0.26, 1.0]], GRANITE, 8)
	k.lathe(Vector3(0, 1.3, 0), [[0.28, 0.0], [0.56, 0.16], [0.54, 0.26]], GRANITE, 6, GRANITE.lightened(0.1), true)
	k.kind = Kit.PAPER
	k.lathe(Vector3(0, 1.56, 0), [[0.33, 0.0], [0.33, 0.44]], LAMP, 6, LAMP.lightened(0.2), true)
	k.kind = Kit.MATT
	for i in 6:
		var a := TAU * float(i) / 6.0
		k.post(Vector3(cos(a) * 0.35, 1.54, sin(a) * 0.35), Vector3(cos(a) * 0.35, 2.02, sin(a) * 0.35), 0.062, 0.062, GRANITE_DARK, 3)
	k.lathe(Vector3(0, 2.0, 0), [[0.40, 0.0], [0.80, 0.02], [0.74, 0.12], [0.42, 0.3], [0.14, 0.44], [0.1, 0.5]], GRANITE_DARK, 6, GRANITE.lightened(0.12), true)
	k.lathe(Vector3(0, 2.48, 0), [[0.08, 0.0], [0.13, 0.12], [0.0, 0.32]], GRANITE_DARK, 6, GRANITE.lightened(0.12))


## A seated stone fox about 3 m tall on its plinth, a red bib round its neck and a foxfire
## pearl under its paw, looking along +z.
static func _stone_fox(k: Kit) -> void:
	var pale := Color("cfcae6")
	var low := Color("8780ac")
	k.box(Vector3(0, 0.35, 0), Vector3(1.9, 0.7, 2.2), GRANITE_DARK, Basis.IDENTITY, 0.3)
	k.box(Vector3(0, 0.82, 0), Vector3(1.55, 0.3, 1.85), GRANITE)
	var y := Vector3(0, 0.95, 0)
	# Haunches, body, chest.
	k.ball(y + Vector3(0, 0.52, -0.34), Vector3(1.24, 1.12, 1.16), pale, low, 10, 7)
	k.ball(y + Vector3(0, 1.02, 0.02), Vector3(0.94, 1.5, 0.92), pale, low, 10, 7, Basis(Vector3.RIGHT, -0.24))
	k.ball(y + Vector3(0, 1.3, 0.24), Vector3(0.80, 0.94, 0.70), pale.lightened(0.15), pale, 9, 5)
	for s in [-1.0, 1.0]:
		k.ball(y + Vector3(s * 0.46, 0.38, -0.12), Vector3(0.52, 0.82, 0.98), pale, low, 8, 5)
		k.ball(y + Vector3(s * 0.46, 0.1, 0.42), Vector3(0.34, 0.22, 0.5), pale, low, 6, 4)
		k.tube([y + Vector3(s * 0.24, 1.0, 0.36), y + Vector3(s * 0.25, 0.5, 0.56), y + Vector3(s * 0.25, 0.1, 0.60)], [0.2, 0.15, 0.13], pale, 8, pale)
		k.ball(y + Vector3(s * 0.25, 0.09, 0.70), Vector3(0.3, 0.2, 0.40), pale, low, 7, 4)
	# Head: cheeks, muzzle, ears, painted eyes.
	var head := y + Vector3(0, 2.02, 0.26)
	k.ball(head, Vector3(0.98, 0.84, 0.86), pale.lightened(0.1), pale, 12, 8)
	k.tube([head + Vector3(0, -0.08, 0.2), head + Vector3(0, -0.14, 0.52), head + Vector3(0, -0.17, 0.74)], [0.30, 0.19, 0.075], pale.lightened(0.15), 9, Color.WHITE)
	k.ball(head + Vector3(0, -0.13, 0.76), Vector3(0.14, 0.11, 0.11), LACQUER, LACQUER, 6, 4)
	for s in [-1.0, 1.0]:
		k.ball(head + Vector3(s * 0.36, -0.12, 0.08), Vector3(0.42, 0.36, 0.44), pale.lightened(0.12), pale, 7, 4)
		var ear := head + Vector3(s * 0.31, 0.30, -0.02)
		k.lathe(ear, [[0.21, -0.08], [0.17, 0.18], [0.08, 0.44], [0.0, 0.60]], pale, 7, VERMILION, false, Basis(Vector3.BACK, -s * 0.24))
		k.lathe(ear + Vector3(0, 0.02, 0.09), [[0.11, 0.0], [0.08, 0.18], [0.0, 0.38]], VERMILION, 5, VERMILION, false, Basis(Vector3.BACK, -s * 0.24))
		k.kind = Kit.GOLD
		k.tube([head + Vector3(s * 0.30, 0.13, 0.36), head + Vector3(s * 0.21, 0.05, 0.42), head + Vector3(s * 0.13, 0.01, 0.41)], [0.022, 0.05, 0.02], GOLD, 5)
		k.kind = Kit.MATT
		k.tube([head + Vector3(s * 0.42, 0.06, 0.28), head + Vector3(s * 0.33, -0.10, 0.36)], [0.035, 0.02], VERMILION, 4)
	k.ball(head + Vector3(0, 0.2, 0.40), Vector3(0.12, 0.22, 0.06), VERMILION, VERMILION, 6, 4)
	# Bib with a gold bell, tail swept up behind.
	k.lathe(y + Vector3(0, 1.42, 0.16), [[0.60, -0.14], [0.52, 0.06], [0.42, 0.20]], VERMILION_DARK, 12, VERMILION)
	k.ball(y + Vector3(0, 1.22, 0.50), Vector3(0.72, 0.62, 0.34), VERMILION, VERMILION_DARK, 9, 5)
	k.kind = Kit.GOLD
	k.ball(y + Vector3(0, 1.36, 0.70), Vector3.ONE * 0.2, GOLD, GOLD, 7, 5)
	k.kind = Kit.MATT
	k.tube([y + Vector3(0, 0.3, -0.74), y + Vector3(0.12, 0.62, -1.06), y + Vector3(0.2, 1.24, -1.10), y + Vector3(0.12, 1.86, -0.92), y + Vector3(0.02, 2.3, -0.96), y + Vector3(0.05, 2.62, -1.1)], [0.16, 0.30, 0.42, 0.38, 0.22, 0.02], pale, 9, pale)
	k.tube([y + Vector3(0.12, 1.92, -0.92), y + Vector3(0.02, 2.31, -0.96), y + Vector3(0.05, 2.66, -1.1)], [0.385, 0.235, 0.02], VERMILION, 9, MAPLE_HOT)
	k.kind = Kit.FIRE
	k.ball(y + Vector3(0.25, 0.26, 0.92), Vector3.ONE * 0.36, FOXFIRE, FOXFIRE, 8, 6)
	k.kind = Kit.MATT


static func _board(k: Kit, p: Vector3) -> void:
	k.at = _spot(p, 0.0)
	k.box(Vector3(0, 0.2, 0), Vector3(2.7, 0.4, 1.1), GRANITE)
	for s in [-1.0, 1.0]:
		k.post(Vector3(s * 1.05, 0.3, 0), Vector3(s * 1.05, 3.0, 0), 0.13, 0.12, VERMILION, 7)
	k.box(Vector3(0, 1.75, 0), Vector3(2.0, 1.7, 0.16), Color("7a4a48"))
	k.box(Vector3(0, 1.75, 0.07), Vector3(1.76, 1.46, 0.12), WALL)
	_fox_crest(k, Transform3D(Basis.IDENTITY, Vector3(0, 1.75, 0.15)), 1.15)
	k.roof(Vector3(0, 2.95, 0), 3.2, 1.5, 0.75, TILE, GOLD, 0.7, 0.12, 4, 2)
	k.at = Transform3D.IDENTITY


# --- The nine foxfire pillars round the court ------------------------------------------------

static func pillar_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i in 9:
		var a := TAU * (float(i) + 0.5) / 9.0
		out.append(BOSS_POS + Vector3(sin(a), 0, cos(a)) * 36.2)
	return out


static func _pillars(c: Dictionary) -> void:
	var k := Kit.new()
	k.lathe(Vector3.ZERO, [[1.05, 0.0], [1.0, 0.3], [0.72, 0.5]], GRANITE_DARK, 9, GRANITE, true)
	k.lathe(Vector3(0, 0.5, 0), [[0.5, 0.0], [0.42, 0.3], [0.40, 2.6], [0.52, 2.9]], VERMILION_DARK, 12, VERMILION)
	k.kind = Kit.GOLD
	for y in [0.78, 2.5]:
		k.lathe(Vector3(0, y, 0), [[0.44, -0.09], [0.49, 0.0], [0.44, 0.09]], GOLD, 12)
	k.lathe(Vector3(0, 3.35, 0), [[0.3, 0.0], [0.86, 0.34], [1.02, 0.66], [0.92, 0.72], [0.7, 0.5], [0.0, 0.42]], GOLD, 9)
	for i in 3:
		var a := TAU * float(i) / 3.0
		var out := Vector3(cos(a), 0, sin(a))
		k.tube([Vector3(0, 3.95, 0) + out * 0.94, Vector3(0, 4.6, 0) + out * 1.22, Vector3(0, 5.3, 0) + out * 0.92], [0.09, 0.08, 0.015], GOLD, 5)
	k.kind = Kit.MATT
	var places: Array[Transform3D] = []
	for p in pillar_spots():
		places.append(_spot(p, atan2(BOSS_POS.x - p.x, BOSS_POS.z - p.z)))
		_solid(c, p.x, p.z, 0.95)
		c.lights.append([3, p + Vector3(0, 0.05, 0), 2.6, 2.6, Color("0a0820"), 0.7])
		c.lights.append([2, p + Vector3(0, 0.07, 0), 6.5, 6.5, FOXFIRE, 0.30])
		c.lights.append([1, p + Vector3(0, 3.75, 0), 1.15, 2.3, FOXFIRE, 1.0])
	_many(c, "ShrineFirePillars", k.mesh(), _mat(SOLID), places)


# --- Maples and lilies ------------------------------------------------------------------------

static func _maples(c: Dictionary) -> void:
	var k := Kit.new()
	_maple(k, int(c.q))
	var places: Array[Transform3D] = []
	for spot in MAPLES:
		var h: float = spot[2]
		places.append(Transform3D(Basis(Vector3.UP, spot[3]).scaled(Vector3.ONE * h), Vector3(spot[0], 0, spot[1])))
		_solid(c, spot[0], spot[1], h * 0.075)
		c.lights.append([3, Vector3(spot[0], 0.05, spot[1]), h * 0.42, h * 0.42, Color("0a0820"), 0.62])
	# More of them past the rim, beside the halls and the pagodas.
	for spot in [[-27.0, -62.0, 11.0, 2.0], [27.5, -62.5, 11.5, 0.3], [-66.0, -46.0, 13.0, 1.0], [66.5, -45.0, 13.0, 4.0], [-64.0, 6.0, 11.0, 3.0], [64.5, 5.0, 11.0, 2.0]]:
		places.append(Transform3D(Basis(Vector3.UP, spot[3]).scaled(Vector3.ONE * float(spot[2])), Vector3(spot[0], -1.5, spot[1])))
	_many(c, "ShrineMaples", k.mesh(), _mat(TALL), places)


## A maple one metre tall: a leaning trunk, spread boughs, clouds of leaves with ragged edges.
static func _maple(k: Kit, q: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5150
	k.tube([Vector3(0, -0.02, 0), Vector3(-0.02, 0.10, 0.01), Vector3(0.03, 0.24, 0.0), Vector3(0.0, 0.40, 0.02)], [0.070, 0.048, 0.040, 0.030], BARK.darkened(0.2), 8, BARK)
	for i in 5:
		var a := TAU * float(i) / 5.0 + 0.3
		var out := Vector3(cos(a), 0, sin(a))
		k.tube([Vector3(0, 0.07, 0), out * 0.07 + Vector3(0, 0.02, 0), out * 0.12 + Vector3(0, -0.02, 0)], [0.04, 0.026, 0.006], BARK.darkened(0.25), 5)
	var lobes: Array = []
	for i in 6:
		var a := TAU * float(i) / 6.0 + 0.5
		var out := Vector3(cos(a), 0, sin(a))
		var tip := out * (0.30 + 0.07 * float(i % 2)) + Vector3(0, 0.52 + 0.09 * float((i * 2) % 3), 0)
		k.tube([Vector3(0.01, 0.30 + 0.02 * float(i), 0.01), out * 0.14 + Vector3(0, 0.44, 0), tip], [0.026, 0.017, 0.006], BARK, 5)
		lobes.append([tip + Vector3(0, 0.03, 0), Vector3(0.42, 0.22, 0.40) * rng.randf_range(0.88, 1.12)])
	lobes.append([Vector3(0.02, 0.76, 0.02), Vector3(0.50, 0.30, 0.48)])
	lobes.append([Vector3(-0.10, 0.88, -0.05), Vector3(0.32, 0.20, 0.30)])
	lobes.append([Vector3(0.13, 0.66, 0.16), Vector3(0.36, 0.22, 0.34)])
	k.sway = 0.35
	var cards: int = [14, 28, 36][q]
	for i in lobes.size():
		var p: Vector3 = lobes[i][0]
		var size: Vector3 = lobes[i][1]
		var tone := MAPLE.lerp(MAPLE_HOT, 0.12 + 0.5 * clampf((p.y - 0.5) / 0.4, 0.0, 1.0))
		k.kind = Kit.LEAF
		k.leaf = Vector2(round(size.x * 42.0), size.y * 34.0)
		k.ball(p, size, tone, MAPLE_DEEP, 9, 5, Basis(Vector3.UP, float(i)), 0.10, float(i) * 1.3)
		k.leaf = Vector2.ZERO
		k.kind = Kit.MATT
		for j in cards:
			# Leaves that stand out of the cloud's skin.
			var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.7, 1.0), rng.randf_range(-1, 1)).normalized()
			var at := p + d * size * 0.5 * rng.randf_range(0.92, 1.06)
			var side := d.cross(Vector3(rng.randf_range(-1, 1), 1.0, rng.randf_range(-1, 1))).normalized()
			var up := (side.cross(d) * 0.8 + d * 0.7).normalized()
			var s := rng.randf_range(0.024, 0.043)
			var hue := MAPLE_DEEP.lerp(tone, clampf(d.y * 0.6 + 0.62, 0.0, 1.0)).lerp(MAPLE_HOT, rng.randf_range(0.05, 0.6))
			var a0 := k._p(at - up * s * 0.6, d, hue)
			var a1 := k._p(at - side * s, d, hue)
			var a2 := k._p(at + up * s * 1.3, d, hue.lightened(0.12))
			var a3 := k._p(at + side * s, d, hue)
			k._face(a0, a1, a2, a3)
	k.sway = 0.0


static func _lilies(c: Dictionary) -> void:
	var rng: RandomNumberGenerator = c.rng
	var clump := Kit.new()
	for i in 3:
		var a := TAU * float(i) / 3.0 + 0.4
		_lily(clump, Vector3(cos(a) * 0.30, 0, sin(a) * 0.26), 0.78 + 0.2 * float(i), a, rng, int(c.q) >= 1)
	var north: Array[Transform3D] = []
	var south: Array[Transform3D] = []
	var want: int = [110, 220, 290][int(c.q)]
	var paths: Array = layout().paths
	var tries := 0
	while north.size() + south.size() < want and tries < want * 14:
		tries += 1
		var p := Vector2.ZERO
		if tries % 5 == 0:
			# A garland along the court's edge.
			var a := rng.randf() * TAU
			var r := COURT + rng.randf_range(1.0, 2.6)
			if absf(sin(a * 4.5)) < 0.35:
				continue
			p = Vector2(sin(a) * r, BOSS_POS.z + cos(a) * r)
		else:
			var bed: Vector3 = BEDS[rng.randi_range(0, BEDS.size() - 1)]
			var a := rng.randf() * TAU
			var r := bed.z * sqrt(rng.randf_range(0.12, 0.95))
			p = Vector2(bed.x + cos(a) * r, bed.y + sin(a) * r)
			# They grow in drifts.
			if sin(p.x * 0.55 + 1.0) * sin(p.y * 0.5) + 0.35 * sin(p.x * 1.3 + p.y) < 0.06:
				continue
		if p.length() > 53.6 or _way_distance(p, paths) < 0.7 or p.distance_to(Vector2(BOSS_POS.x, BOSS_POS.z)) < COURT + 0.8:
			continue
		var blocked := false
		for spot in c.colliders:
			if p.distance_to(Vector2(spot.x, spot.y)) < float(spot.z) + 0.35:
				blocked = true
				break
		if blocked:
			continue
		var place := _spot(Vector3(p.x, 0, p.y), rng.randf() * TAU, rng.randf_range(0.85, 1.35))
		if p.y < 5.0:
			north.append(place)
		else:
			south.append(place)
	var mesh := clump.mesh()
	_many(c, "ShrineLiliesNorth", mesh, _mat(SOLID), north)
	_many(c, "ShrineLiliesSouth", mesh, _mat(SOLID), south)


## A red spider lily: a bare stem, six curled petals and long curved threads.
static func _lily(k: Kit, p: Vector3, h: float, turn: float, rng: RandomNumberGenerator, fine: bool) -> void:
	k.kind = Kit.MATT
	var top := p + Vector3(rng.randf_range(-0.06, 0.06), h, rng.randf_range(-0.06, 0.06))
	k.sway = 0.0
	var s0 := k._p(p + Vector3(-0.026, 0, 0), Vector3.BACK, STEM.darkened(0.1), Vector2.ZERO, 0.0)
	var s1 := k._p(p + Vector3(0.026, 0, 0), Vector3.BACK, STEM.darkened(0.1), Vector2.ZERO, 0.0)
	var s2 := k._p(top + Vector3(0.016, 0, 0), Vector3.BACK, STEM, Vector2.ZERO, 0.8)
	var s3 := k._p(top + Vector3(-0.016, 0, 0), Vector3.BACK, STEM, Vector2.ZERO, 0.8)
	k._face(s3, s2, s1, s0)
	k.sway = 0.8
	var petals := 6
	for i in petals:
		var a := turn + TAU * float(i) / float(petals)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a)) * 0.062
		var b := top + out * 0.16 + Vector3(0, 0.12, 0)
		var tip := top + out * 0.31 + Vector3(0, 0.02, 0)
		var r0 := k._p(top - side * 0.4, Vector3.UP, LILY.darkened(0.25))
		var r1 := k._p(top + side * 0.4, Vector3.UP, LILY.darkened(0.25))
		var r2 := k._p(b + side, Vector3.UP, LILY)
		var r3 := k._p(b - side, Vector3.UP, LILY)
		var r4 := k._p(tip, out, LILY.lightened(0.22))
		k._face(r0, r3, r2, r1)
		k.ix.append_array(PackedInt32Array([r3, r4, r2]))
		if fine:
			var w := a + PI / float(petals)
			var far := Vector3(cos(w), 0, sin(w))
			var thin := Vector3(-sin(w), 0, cos(w)) * 0.010
			var m0 := k._p(top, Vector3.UP, LILY)
			var m1 := k._p(top + far * 0.24 + Vector3(0, 0.12, 0) + thin, Vector3.UP, LILY)
			var m2 := k._p(top + far * 0.24 + Vector3(0, 0.12, 0) - thin, Vector3.UP, LILY)
			var m3 := k._p(top + far * 0.33 + Vector3(0, 0.27, 0), Vector3.UP, GOLD)
			k.ix.append_array(PackedInt32Array([m0, m2, m1, m2, m3, m1]))
	k.sway = 0.0


# --- Foxfire and light on the ground ------------------------------------------------------------

## Everything soft: the wandering foxfire, the pillars' flames, the lanterns' light and every
## shadow on the ground, in one MultiMesh of quads.
static func _lights(c: Dictionary) -> void:
	var rng: RandomNumberGenerator = c.rng
	var list: Array = []
	# Shade first, then light, then fire.
	for want in [3, 2, 4, 1]:
		for spot in c.lights:
			if int(spot[0]) == want:
				list.append(spot)
	c.lights = list
	list.push_front([3, BOSS_POS + Vector3(0, 0.05, 0), 4.6, 4.6, Color("0a0820"), 0.6])
	var wisps: int = [12, 26, 38][int(c.q)]
	for i in wisps:
		var a := TAU * (float(i) + rng.randf()) / float(wisps)
		var r := rng.randf_range(37.5, 47.0)
		var p := BOSS_POS + Vector3(sin(a), 0, cos(a)) * r
		if Vector2(p.x, p.z).length() > 52.0:
			p *= 52.0 / Vector2(p.x, p.z).length()
		var size := rng.randf_range(0.34, 0.62)
		list.append([0, Vector3(p.x, rng.randf_range(1.6, 5.4), p.z), size, size * 1.9, FOXFIRE, 1.0])
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.use_custom_data = true
	var quad := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, 0, 0), Vector3(-1, 1, 0), Vector3(1, 1, 0), Vector3(1, 0, 0)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(1, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	quad.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	multi.mesh = quad
	multi.instance_count = list.size()
	for i in list.size():
		var spot: Array = list[i]
		var tall: float = spot[3]
		var size := Vector3(spot[2], tall, tall * 2.0) if int(spot[0]) in [2, 3] else Vector3(spot[2], tall, 1.0)
		if int(spot[0]) == 4:
			size.y *= 2.0
		multi.set_instance_transform(i, Transform3D(Basis.from_scale(size), spot[1]))
		multi.set_instance_color(i, Color(spot[4], spot[5]))
		multi.set_instance_custom_data(i, Color(float(spot[0]), rng.randf(), 0, 0))
	var node := MultiMeshInstance3D.new()
	node.name = "ShrineFoxfire"
	node.multimesh = multi
	node.material_override = _mat(FIRE)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-60, -2, -60), Vector3(120, 16, 120))
	(c.root as Node3D).add_child(node)


# --- The killing stone --------------------------------------------------------------------------

## A jagged monolith about 7 m tall cut into pieces that fit together, a core of light in it,
## a rope and paper talismans round it. The shader throws the pieces out into a ring of low
## shards and brings them back (burst). No collider: the court stays free.
static func _killing_stone(c: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 774
	var hull := _block(Vector3(2.5, 4.0, 2.2))
	for cut in 15:
		# Slanted cuts make the block a leaning crag.
		var a := TAU * float(cut) / 15.0 * 2.0 + rng.randf_range(-0.3, 0.3)
		var steep := rng.randf_range(0.10, 0.34) if cut % 3 != 0 else rng.randf_range(0.5, 1.1)
		var normal := Vector3(cos(a), steep, sin(a)).normalized()
		var far := rng.randf_range(1.75, 2.1) + (1.5 * steep if cut % 3 == 0 else 0.5 * steep)
		hull = _cut(hull, normal, normal.dot(Vector3(0.25, 0.4, 0)) + far, false)[0]
	var pieces: Array = [hull]
	for cut in 26:
		if pieces.size() >= 20:
			break
		# The largest piece breaks next.
		var worst := 0
		var size := 0.0
		for i in pieces.size():
			var s := _bulk(pieces[i])
			if s > size:
				size = s
				worst = i
		var middle := _middle(pieces[worst])
		var normal := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1.3, 1.3), rng.randf_range(-1, 1)).normalized()
		var halves := _cut(pieces[worst], normal, normal.dot(middle) + rng.randf_range(-0.2, 0.2), true)
		if (halves[0] as Array).is_empty() or (halves[1] as Array).is_empty():
			continue
		pieces[worst] = halves[0]
		pieces.append(halves[1])
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var col := PackedColorArray()
	var custom := PackedFloat32Array()
	var ix := PackedInt32Array()
	var lift := Vector3(0, 3.55, 0)
	var rock := Color("6e6596")
	for i in pieces.size():
		var middle := _middle(pieces[i])
		for face in pieces[i]:
			var points: Array = face[0]
			var normal: Vector3 = face[1]
			var inner: bool = face[2]
			var base := v.size()
			for p in points:
				v.append(middle + ((p as Vector3) - middle) * 0.972 + lift)
				n.append(normal)
				var tone := rock.lerp(Color("8d86b8"), clampf(((p as Vector3).y + 3.0) / 7.5, 0.0, 1.0) * 0.7).darkened(0.16 * float((base * 3 + i) % 3))
				col.append(Color(tone, 0.0) if inner else Color(tone, 1.0))
				custom.append_array(PackedFloat32Array([middle.x + lift.x, middle.y + lift.y, middle.z + lift.z, float(i)]))
			for j in range(1, points.size() - 1):
				ix.append_array(PackedInt32Array([base, base + j, base + j + 1]))
	# The core of light, seen through the cracks.
	for face in hull:
		var base := v.size()
		var middle := _middle(hull)
		for p in face[0]:
			v.append(middle + ((p as Vector3) - middle) * 0.94 + lift)
			n.append(face[1])
			col.append(Color.WHITE)
			custom.append_array(PackedFloat32Array([0, 0, 0, -1.0]))
		for j in range(1, (face[0] as Array).size() - 1):
			ix.append_array(PackedInt32Array([base, base + j, base + j + 1]))
	# The rope and the papers.
	var k := Kit.new()
	var around: Array = []
	var radii: Array = []
	var ring := 40
	for i in ring + 1:
		var a := TAU * float(i) / float(ring)
		var reach := _reach(hull, Vector3(cos(a), 0, sin(a)), 0.55) + 0.12
		around.append(Vector3(cos(a) * reach, 0.55 + 0.10 * sin(a * 2.0), sin(a) * reach) + lift)
		radii.append(0.24)
	# Twisted strands drawn as bands of light and shade along it.
	k.tube(around, radii, STRAW, 8)
	for i in k.v.size():
		var band := (i / 9 + (i % 9) / 3) % 3
		k.c[i] = STRAW.darkened(0.34 if band == 0 else (0.10 if band == 1 else 0.0))
	for i in 9:
		var a := TAU * (float(i) + 0.25) / 9.0
		var out := Vector3(cos(a), 0, sin(a))
		var reach := _reach(hull, out, 0.3) + 0.34
		var turn := Basis(Vector3.UP, PI * 0.5 - a)
		var p := out * reach + Vector3(0, 0.36, 0) + lift
		if i % 3 == 0:
			_streamer(k, p, 0.42, turn)
		else:
			_talisman(k, p + Vector3(0, -0.1, 0), turn, 0.5)
	for spot in [[0.4, 1.7], [2.3, 2.2], [1.2, -0.6], [2.75, -0.9], [4.4, 1.5], [5.4, -0.5]]:
		var out := Vector3(cos(spot[0]), 0, sin(spot[0]))
		var reach := _reach(hull, out, float(spot[1])) + 0.10
		_talisman(k, out * reach + Vector3(0, float(spot[1]), 0) + lift, Basis(Vector3.UP, PI * 0.5 - float(spot[0])), 0.62)
	var from := v.size()
	v.append_array(k.v)
	n.append_array(k.n)
	col.append_array(k.c)
	for i in k.v.size():
		custom.append_array(PackedFloat32Array([0, 3.6, 0, -2.0]))
	for i in k.ix:
		ix.append(i + from)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_CUSTOM0] = custom
	arrays[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var node := _add(c, "KillingStone", mesh, _mat(STONE), AABB(Vector3(-11, -1, -11), Vector3(22, 14, 22)))
	node.position = BOSS_POS


## A strip of paper with a red charm drawn on it.
static func _talisman(k: Kit, p: Vector3, turn: Basis, size: float) -> void:
	var w := size * 0.42
	k.quad(p + turn * Vector3(-w, 0, 0), p + turn * Vector3(w, 0, 0), p + turn * Vector3(w, -size * 1.9, 0.10), p + turn * Vector3(-w, -size * 1.9, 0.10), Color("fff6dc"), Color("e8d8b4"))
	for mark in [[-0.26, -0.18, 0.52, 0.16], [-0.06, -0.42, 0.12, 1.1], [-0.28, -0.78, 0.56, 0.14], [-0.22, -1.2, 0.44, 0.14]]:
		var x: float = mark[0] * size
		var y: float = mark[1] * size
		var z := 0.02 - y / (size * 1.9) * 0.10
		k.quad(p + turn * Vector3(x, y, z), p + turn * Vector3(x + mark[2] * size, y, z), p + turn * Vector3(x + mark[2] * size, y - mark[3] * size, z + 0.02), p + turn * Vector3(x, y - mark[3] * size, z + 0.02), VERMILION)


## A solid as a list of faces [corners clockwise from outside, normal, broken inside].
static func _block(h: Vector3) -> Array:
	var out: Array = []
	for axis in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]:
		var up := Vector3.UP if absf(axis.y) < 0.5 else Vector3.BACK
		var right: Vector3 = up.cross(axis)
		var corners: Array = []
		for q in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			corners.append((axis + right * q.x + up * q.y) * h)
		out.append([corners, axis, false])
	return out


## Cuts a solid by the plane normal . p = far: [the part behind it, the part before it ([]
## unless `both`)].
static func _cut(solid: Array, normal: Vector3, far: float, both: bool) -> Array:
	var out: Array = []
	for s in ([1.0, -1.0] if both else [1.0]):
		var side: float = s
		var part: Array = []
		var rim: Array = []
		for face in solid:
			var corners: Array = face[0]
			var kept: Array = []
			for i in corners.size():
				var a: Vector3 = corners[i]
				var b: Vector3 = corners[(i + 1) % corners.size()]
				var da := (normal.dot(a) - far) * side
				var db := (normal.dot(b) - far) * side
				if da <= 0.0:
					kept.append(a)
				if (da < 0.0 and db > 0.0) or (da > 0.0 and db < 0.0):
					var p := a.lerp(b, da / (da - db))
					kept.append(p)
					rim.append(p)
			if kept.size() >= 3:
				part.append([kept, face[1], face[2]])
		if rim.size() >= 3 and not part.is_empty():
			# The cut's own face: its corners in turn round their middle.
			var middle := Vector3.ZERO
			for p in rim:
				middle += p
			middle /= float(rim.size())
			var facing := normal * side
			var u: Vector3 = ((rim[0] as Vector3) - middle).normalized()
			var w := facing.cross(u)
			rim.sort_custom(func(a: Vector3, b: Vector3) -> bool: return atan2((a - middle).dot(w), (a - middle).dot(u)) > atan2((b - middle).dot(w), (b - middle).dot(u)))
			var corners: Array = []
			for p in rim:
				if corners.is_empty() or (corners[-1] as Vector3).distance_to(p) > 0.001:
					corners.append(p)
			if corners.size() >= 3:
				part.append([corners, facing, both])
		out.append(part)
	if not both:
		out.append([])
	return out


static func _middle(solid: Array) -> Vector3:
	var sum := Vector3.ZERO
	var count := 0
	for face in solid:
		for p in face[0]:
			sum += p
			count += 1
	return sum / float(maxi(1, count))


static func _bulk(solid: Array) -> float:
	var box := AABB(_middle(solid), Vector3.ZERO)
	for face in solid:
		for p in face[0]:
			box = box.expand(p)
	return box.size.x * box.size.y * box.size.z


## How far the solid's skin lies from its axis along `out` at height `y`.
static func _reach(solid: Array, out: Vector3, y: float) -> float:
	var best := 9.0
	for face in solid:
		var normal: Vector3 = face[1]
		var slope := normal.dot(out)
		if slope > 0.001:
			best = minf(best, (normal.dot((face[0] as Array)[0]) - normal.y * y) / slope)
	return best
