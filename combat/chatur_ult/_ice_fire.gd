extends Node3D
## เหมันต์ปะทะอัคคี's scene (chatur_infinite_arcana.gd): frost runs out of the mage's feet as a
## fern, one mountain of cut ice closes over the pack, a burning star falls on it, and the
## mountain flies apart. A kit, never a skill's own script (its name starts with "_").
##
## Everything stands under one node on the field and moves in the shaders (icefire_*) by one
## clock; a frame costs a few uniforms. The mountain, its pieces, the steam and the motes
## are one MultiMesh each; the meshes and the grain are made once and kept (warm).
##
##   var scene := IceFire.raise(field, at, cam_dir, spots, rich, self)   # at the release
##   scene.spring(0, spots); scene.spring(1, spots)   # at SPROUT, at SWELL: where they are by then
##   scene.close_over(spots)                          # CLOSING before SHUT
##
## Cosmetic only. It frees itself, and fades in CLOSE seconds when the cast's own node goes
## before its time (the mage fell).

const ICE := preload("res://shaders/icefire_ice.gdshader")
const SHARD := preload("res://shaders/icefire_shard.gdshader")
const STAR := preload("res://shaders/icefire_star.gdshader")
const FLAME := preload("res://shaders/icefire_flame.gdshader")
const FLOOR := preload("res://shaders/icefire_floor.gdshader")
const FERN := preload("res://shaders/icefire_fern.gdshader")
const DRIFT := preload("res://shaders/icefire_drift.gdshader")
const PILLAR := preload("res://shaders/icefire_pillar.gdshader")

## The clock, in seconds after the release (the blows of ChaturSkillData.BEATS).
const SPROUT := 0.3
const SWELL := 0.75
const SHUT := 1.25
const FALL := 1.95
const HIT := 3.4
const GONE := 6.0
const CLOSE := 0.35
## The mountain starts up this long before it is shut.
const CLOSING := 0.24
## What lies on the ground clears a map's low floors.
const LIFT := 0.12

## The fireball: its heart's radius, where it comes from (to the camera's right, up, towards it).
const STAR_SIZE := 2.5
const STAR_FROM := Vector3(-15.0, 13.0, -5.5)
## Room kept free round the mage, and the ice's widest foot.
const CLEAR := 1.5
const WIDEST := 4.4
const SPIRES := 78
const SPIRES_LEAN := 34
const SHARDS := 110
const SHARDS_LEAN := 40
const PUFFS := 30
const PUFFS_LEAN := 10
const MOTES := 80
const MOTES_LEAN := 24

## The mountain's peaks, in the ice's radius and height: x to the camera's right, z towards
## it, how wide, how tall, how much it leans out.
const PEAKS := [
	[0.03, -0.14, 0.66, 1.0, 0.03], [-0.48, -0.04, 0.52, 0.76, 0.10], [0.50, -0.05, 0.50, 0.62, 0.13],
	[0.17, 0.38, 0.46, 0.52, 0.08], [-0.28, 0.42, 0.42, 0.40, 0.14], [-0.84, 0.14, 0.36, 0.42, 0.24],
	[0.86, 0.18, 0.34, 0.34, 0.26], [0.26, -0.55, 0.46, 0.70, 0.10], [-0.34, -0.52, 0.46, 0.55, 0.14],
	[0.62, 0.54, 0.26, 0.25, 0.30], [-0.64, 0.56, 0.26, 0.26, 0.32],
]

static var _meshes := {}
static var _grain: ImageTexture

var clock := 0.0
## Where the ice stands and the fire strikes (this node's space), the ice's foot and height.
var summit := Vector3.ZERO
var wide := 3.0
var tall := 6.0
var counts := {}
## The crags that stand off the mountain: [their foot, their radius].
var crags: Array = []

var _watch: WeakRef
var _closing := -1.0
var _mats: Array[ShaderMaterial] = []
var _ice: MultiMeshInstance3D
var _spires: Array = []
## Stands at the summit: the pieces, the air and the pillar.
var _heart: Node3D
var _ground: Node3D
var _shards: MultiMeshInstance3D
var _star: Node3D
var _light: OmniLight3D
var _rich := true
var _right := Vector3.RIGHT
var _near := Vector3.BACK


# ---------------------------------------------------------------------------
# The scene
# ---------------------------------------------------------------------------

## The whole scene on [param field]: [param at] the mage's feet, [param cam_dir] flat towards
## the camera, [param spots] the struck foes ([their feet, their height, their radius], in the
## world). [param watch]: the cast; gone early, the scene fades with it.
static func raise(field: Node3D, at: Vector3, cam_dir: Vector3, spots: Array, rich := true, watch: Node = null) -> Node3D:
	var scene: Node3D = new()
	scene.name = "IceFire"
	field.add_child(scene)
	scene.global_position = at
	if watch:
		scene._watch = weakref(watch)
	scene._near = Vector3(cam_dir.x, 0, cam_dir.z).normalized()
	scene._right = Vector3.UP.cross(scene._near).normalized()
	scene._rich = rich
	scene._build(spots)
	scene.step(0.0)
	return scene


static func lean() -> bool:
	return MemoryGuard.pressure > 0 or VfxBudget.quality() == 0


## Made ahead of the first cast (AscendUlt.warm_class).
static func warm(slicer: SceneTree = null) -> void:
	grain()
	await FrameSlicer.pace(slicer)
	for kind in ["spire", "chunk", "star", "flame", "floor", "fern", "card", "pillar"]:
		mesh(kind)
		await FrameSlicer.pace(slicer)


func _build(spots: Array) -> void:
	_place(_feet(spots))
	_heart = Node3D.new()
	_heart.name = "Heart"
	_draw_floor()
	_draw_fern()
	_draw_ice()
	add_child(_heart)
	_heart.position = summit
	_draw_shards()
	_draw_star()
	_draw_air()
	_draw_pillar()


## The ice's foot covers the thick of the pack but never the mage: it is pushed out of his
## circle, away from the camera when the pack stands all round him.
func _place(feet: Array) -> void:
	var centre := Vector3.ZERO
	for f in feet:
		centre += f[0]
	centre = centre / float(feet.size()) if not feet.is_empty() else -_near * 4.6
	var spread := 0.0
	for f in feet:
		spread += (f[0] as Vector3).distance_to(centre)
	spread = spread / float(maxi(feet.size(), 1))
	wide = clampf(spread * 1.25 + 1.2, 3.5, WIDEST)
	var off := centre.length()
	var least := wide * 0.92 + CLEAR
	if off < least:
		# Not in front of him either: round to the far side.
		var way := centre / off if off > 0.8 else -_near
		if way.dot(_near) > 0.25:
			way = (way - _near * (way.dot(_near) + 0.35)).normalized()
		centre = way * least
	summit = centre
	tall = wide * 2.1 * GodSkillArt.fit(self, global_position + summit, wide * 2.1, 0.62)


## Does the ice close over [param at] (a foe's feet, in the world)?
func holds(at: Vector3) -> bool:
	var p := to_local(at) * Vector3(1, 0, 1)
	if p.distance_to(summit) < wide * 0.72:
		return true
	return crags.any(func(c): return p.distance_to(c[0]) < float(c[1]) * 0.7)


## A piece that stands at [param p] may be [param want] tall, or less: nothing rises over the
## line from the camera to the mage.
func _under_sight(p: Vector3, want: float) -> float:
	var ahead := p.dot(_near)
	if ahead <= 0.0 or absf(p.dot(_right)) > 2.4:
		return want
	return minf(want, maxf(0.5, ahead * 0.72))


func _add(m: Mesh, shader: Shader, params := {}, order := 0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = m
	_dress(node, shader, params, order)
	return node


func _swarm(m: Mesh, shader: Shader, rows: Array, params := {}, order := 0) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = m
	many.instance_count = rows.size()
	for i in rows.size():
		many.set_instance_transform(i, rows[i][0])
		many.set_instance_custom_data(i, rows[i][1])
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	_dress(node, shader, params, order)
	return node


func _dress(node: GeometryInstance3D, shader: Shader, params: Dictionary, order: int) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = order
	mat.set_shader_parameter("grain", grain())
	mat.set_shader_parameter("burst", HIT)
	for key in params:
		mat.set_shader_parameter(key, params[key])
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 16.0
	add_child(node)
	_mats.append(mat)


func _draw_floor() -> void:
	var node := _add(mesh("floor"), FLOOR, {"span": 15.0, "reach": wide * 1.15}, -4)
	node.position = summit + Vector3.UP * LIFT
	node.scale = Vector3(15.0, 1.0, 15.0)
	_ground = node


func _draw_fern() -> void:
	var far := clampf(summit.length() + wide * 0.8, 6.0, 11.0)
	var node := _add(mesh("fern"), FERN, {"grows": 1.05}, -3)
	node.position = Vector3.UP * (LIFT + 0.03)
	node.scale = Vector3(far, 1.0, far)
	node.rotation.y = atan2(summit.x, summit.z)


## The mountain and the ice at each foe's feet: one MultiMesh, filled as it grows (spring,
## close_over), always drawn from the far side to the near.
func _draw_ice() -> void:
	_ice = _swarm(mesh("spire"), ICE, [], {}, 0)
	_ice.multimesh.instance_count = SPIRES if _rich else SPIRES_LEAN
	_ice.multimesh.visible_instance_count = 0


func _spire(rng: RandomNumberGenerator, p: Vector3, r: float, h: float, lean_to: Vector3, born: float, narrow: float) -> bool:
	if _spires.size() >= _ice.multimesh.instance_count or p.length() < CLEAR + r * 0.6:
		return false
	h = _under_sight(p, h)
	var up := (Vector3.UP + lean_to).normalized()
	var x := up.cross(Vector3(sin(p.x * 3.0), 0.0, cos(p.z * 5.0 + 1.0))).normalized()
	var turned := Basis(x, up, x.cross(up)).orthonormalized().rotated(up, rng.randf() * TAU)
	_spires.append([Transform3D(turned * Basis.from_scale(Vector3(r, h, r * rng.randf_range(0.8, 1.0))), p), Color(born, narrow, rng.randf(), 0.0), p.dot(_near)])
	return true


func _show_ice() -> void:
	_spires.sort_custom(func(a, b): return float(a[2]) < float(b[2]))
	var many := _ice.multimesh
	for i in _spires.size():
		many.set_instance_transform(i, _spires[i][0])
		many.set_instance_custom_data(i, _spires[i][1])
	many.visible_instance_count = _spires.size()
	counts["spires"] = _spires.size()


func _feet(spots: Array) -> Array:
	return spots.map(func(s): return [to_local(s[0]) * Vector3(1, 0, 1), float(s[1]), float(s[2])])


## Crystals shoot up round the foes where they stand now: small ones (0), bigger ones (1).
func spring(size: int, spots: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + size
	var born := SPROUT if size == 0 else SWELL
	var most := _ice.multimesh.instance_count * (0.32 if size == 0 else 0.6)
	for f in _feet(spots):
		var girth := float(f[2])
		var turn_ := rng.randf() * TAU
		for j in 3 if _rich and size == 0 else 2:
			if _spires.size() >= most:
				break
			var a := turn_ + TAU * float(j) / (3.0 if _rich and size == 0 else 2.0) + rng.randf() * 0.4
			var way := Vector3(sin(a), 0, cos(a))
			if size == 0:
				_spire(rng, f[0] + way * (girth + 0.25), rng.randf_range(0.2, 0.3), rng.randf_range(0.7, 1.15), way * 0.5, born + rng.randf() * 0.14, 0.5)
			else:
				_spire(rng, f[0] + way * (girth + 0.2), rng.randf_range(0.42, 0.55), float(f[1]) * rng.randf_range(1.1, 1.5) * (1.0 if j == 0 else 0.7), way * 0.24, born + rng.randf() * 0.12, 0.6)
	_show_ice()


## The mountain itself, over the foes where they are now (call it CLOSING before SHUT).
func close_over(spots: Array) -> void:
	var feet := _feet(spots)
	_place(feet)
	var rng := RandomNumberGenerator.new()
	rng.seed = 79
	for i in PEAKS.size():
		var k: Array = PEAKS[i]
		if not _rich and i > 8:
			break
		var p: Vector3 = summit + (_right * float(k[0]) + _near * float(k[1])) * wide
		var away := (p - summit).normalized() if i > 0 else -_near
		_spire(rng, p, float(k[2]) * wide * rng.randf_range(0.94, 1.06), float(k[3]) * tall, away * float(k[4]), SHUT - 0.2 + 0.02 * float(i) if i > 0 else SHUT - 0.12, 0.85)
	# Away from the mountain a foe gets a crag of its own.
	for f in feet:
		if (f[0] as Vector3).distance_to(summit) >= wide * 0.72 and _spire(rng, f[0], float(f[2]) + 0.75, float(f[1]) * 1.9, Vector3.ZERO, SHUT - 0.1, 0.7):
			crags.append([f[0], float(f[2]) + 0.75])
	# A skirt of blades round the foot.
	var blades := mini(20 if _rich else 8, _ice.multimesh.instance_count - _spires.size())
	for i in blades:
		var a := TAU * (float(i) + rng.randf() * 0.7) / float(maxi(blades, 1))
		var way := Vector3(sin(a), 0, cos(a))
		_spire(rng, summit + way * wide * rng.randf_range(0.92, 1.12), rng.randf_range(0.2, 0.42), rng.randf_range(0.9, 2.1), way * rng.randf_range(0.5, 0.95), SHUT - 0.02 + rng.randf() * 0.12, 0.45)
	_show_ice()


## The pieces it breaks into: where they sat in the ice, how they are thrown.
func _draw_shards() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var rows: Array = []
	var n := SHARDS if _rich else SHARDS_LEAN
	for i in n:
		var big := i < n / 7
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 0.75
		var up := rng.randf() * (1.0 - r * 0.9)
		var p := Vector3(sin(a) * r * wide, 0.3 + up * tall * 0.85, cos(a) * r * wide)
		var way := (p - Vector3.UP * tall * 0.22).normalized()
		var speed := rng.randf_range(7.0, 13.0) * (0.85 if big else 1.15)
		var thrown := Vector3(way.x, 0, way.z) * speed + Vector3.UP * (way.y * speed * 0.65 + rng.randf_range(2.5, 6.0))
		var s := rng.randf_range(0.8, 1.5) if big else rng.randf_range(0.18, 0.5)
		var b := Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU) * Basis.from_scale(Vector3(s, s * rng.randf_range(1.2, 2.1), s * rng.randf_range(0.6, 1.0)))
		rows.append([Transform3D(b, p), Color(thrown.x, thrown.y, thrown.z, rng.randf())])
	counts["shards"] = rows.size()
	_shards = _swarm(mesh("chunk"), SHARD, rows, {"blast": global_position + summit}, 1)
	_shards.reparent(_heart, false)


func _draw_star() -> void:
	_star = Node3D.new()
	_star.name = "Star"
	add_child(_star)
	var heart := _add(mesh("star"), STAR)
	heart.reparent(_star, false)
	heart.scale = Vector3.ONE * STAR_SIZE
	var coat := _add(mesh("flame"), FLAME, {}, 2)
	coat.reparent(_star, false)
	coat.scale = Vector3.ONE * STAR_SIZE
	_star.visible = false
	if _rich and VfxBudget.can_light():
		_light = OmniLight3D.new()
		_light.light_color = Color("ff8a3a")
		_light.omni_range = 16.0
		_light.light_energy = 0.0
		_light.shadow_enabled = false
		_star.add_child(_light)


## Cold mist at the mountain's foot; embers behind the star; steam, snow and sparks after.
func _draw_air() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var rows: Array[Array] = []
	var card := func(p: Vector3, size: float, drift: Vector3, born: float, life: float, kind: float) -> void:
		rows.append([Transform3D(Basis(Vector3.RIGHT * size, Vector3.UP * size, drift if drift.length() > 0.01 else Vector3.BACK * 0.01), p), Color(born, life, rng.randf(), kind)])
	var puffs := PUFFS if _rich else PUFFS_LEAN
	for i in puffs:
		var a := TAU * (float(i) + rng.randf() * 0.6) / float(puffs)
		var way := Vector3(sin(a), 0, cos(a))
		if i % 3 == 0:
			var p := way * wide * rng.randf_range(0.8, 1.1) + Vector3.UP * 0.25
			if (p + summit).length() > CLEAR + 1.0:
				card.call(p, rng.randf_range(0.8, 1.2), way.cross(Vector3.UP) * 0.35 + way * 0.2, SHUT + 0.1 + rng.randf() * 0.3, HIT - SHUT - 0.1, 0.0)
		card.call(way * wide * 0.45 + Vector3.UP * rng.randf_range(0.6, 1.4), rng.randf_range(1.3, 2.3), way * rng.randf_range(11.0, 18.0) + Vector3.UP * rng.randf_range(0.4, 2.2), HIT + rng.randf() * 0.07, rng.randf_range(0.9, 1.6), 1.0)
	card.call(_strike() - summit + _near * 1.5, wide * 1.9, Vector3.ZERO, HIT, 0.26, 4.0)
	counts["puffs"] = rows.size()
	_swarm(mesh("card"), DRIFT, rows, {}, 2).reparent(_heart, false)
	rows.clear()
	var motes := MOTES if _rich else MOTES_LEAN
	for i in motes:
		var a := rng.randf() * TAU
		var way := Vector3(sin(a), 0, cos(a))
		if i % 4 == 0:
			# Snow over the closed mountain, in the stillness.
			card.call(way * wide * rng.randf_range(0.2, 1.3) + Vector3.UP * rng.randf_range(1.5, tall * 0.9), rng.randf_range(0.09, 0.17), Vector3.ZERO, SHUT + rng.randf() * 0.8, rng.randf_range(1.2, 2.0), 2.0)
		else:
			# After the blow the two hang in the air together.
			var ember := i % 4 != 1
			card.call(way * rng.randf_range(0.2, 1.0) + Vector3.UP * rng.randf_range(0.6, 4.0), rng.randf_range(0.07, 0.15) * (1.0 if ember else 1.3), way * rng.randf_range(3.0, 14.0) + Vector3.UP * rng.randf_range(1.0, 7.0), HIT + 0.02 + rng.randf() * 0.12, rng.randf_range(1.2, 2.5), 3.0 if ember else 2.0)
	# The star sheds embers along its fall.
	for i in motes / 3:
		var s := rng.randf()
		var side := Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5)
		card.call(_path(s) - summit + side * 2.2, rng.randf_range(0.10, 0.24), side * 2.0 + (_star_from() - _strike()).normalized() * 2.5, FALL + s * (HIT - FALL) + 0.06, rng.randf_range(0.4, 0.8), 3.0)
	counts["motes"] = rows.size()
	_swarm(mesh("card"), DRIFT, rows, {}, 3).reparent(_heart, false)


func _draw_pillar() -> void:
	var node := _add(mesh("pillar"), PILLAR, {"from": HIT + 0.01, "lasts": 1.6}, 1)
	node.reparent(_heart, false)
	node.rotation.y = atan2(_near.x, _near.z)
	node.scale = Vector3(wide * 0.5, tall * 1.3, wide * 0.5)


# ---------------------------------------------------------------------------
# Its clock
# ---------------------------------------------------------------------------

## Where the star strikes: into the mountain's upper half.
func _strike() -> Vector3:
	return summit + Vector3.UP * tall * 0.42


func _star_from() -> Vector3:
	return summit + _right * STAR_FROM.x + Vector3.UP * STAR_FROM.y + _near * STAR_FROM.z


## The star's way, 0 out of the picture .. 1 the blow: a straight slant, faster and faster.
func _path(s: float) -> Vector3:
	return _star_from().lerp(_strike(), 0.35 * s + 0.65 * s * s)


func _process(delta: float) -> void:
	step(clock + delta)
	if _closing < 0.0 and _watch and _watch.get_ref() == null and clock < GONE - CLOSE:
		_closing = 0.0
	if _closing >= 0.0:
		_closing += delta
		for mat in _mats:
			mat.set_shader_parameter("show", 1.0 - clampf(_closing / CLOSE, 0.0, 1.0))
	if clock >= GONE or _closing >= CLOSE:
		queue_free()


## The scene as it is [param t] seconds after the release.
func step(t: float) -> void:
	clock = t
	var s := clampf((t - FALL) / (HIT - FALL), 0.0, 1.0)
	var at := _path(s)
	var power := smoothstep(0.0, 0.95, s) * (1.15 + 0.1 * sin(t * 31.0)) if t < HIT else 1.6 * exp(-(t - HIT) * 5.0)
	var split := smoothstep(HIT - 0.24, HIT - 0.04, t)
	_star.visible = t > FALL and t < HIT + 0.02
	if _star.visible:
		_star.position = at
		var back := (_star_from() - _strike()).normalized()
		_star.basis = Basis.looking_at(-back, Vector3.UP) if absf(back.y) < 0.98 else Basis.IDENTITY
	if _light:
		_light.light_energy = 2.4 * smoothstep(0.25, 1.0, s)
	# The pack may have moved since the release: the frost slides over to where it stands.
	_ground.position = _ground.position.lerp(summit + Vector3.UP * LIFT, clampf((t - SHUT + CLOSING) / 0.3, 0.0, 1.0))
	if t < HIT and not _heart.position.is_equal_approx(summit):
		_heart.position = summit
		(_shards.material_override as ShaderMaterial).set_shader_parameter("blast", global_position + summit)
	var world := global_position + at
	for mat in _mats:
		mat.set_shader_parameter("now", t)
		mat.set_shader_parameter("fire", Vector4(world.x, world.y, world.z, power))
		mat.set_shader_parameter("split", split)


# ---------------------------------------------------------------------------
# What it is made of
# ---------------------------------------------------------------------------

## R: cracks (0 on them), G: soft clouds, B: sparse points. Seamless.
static func grain() -> ImageTexture:
	if _grain:
		return _grain
	var layers: Array[PackedByteArray] = []
	for k in 3:
		var noise := FastNoiseLite.new()
		noise.seed = 11 + k
		if k == 1:
			noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
			noise.frequency = 0.028
			noise.fractal_octaves = 3
		else:
			noise.noise_type = FastNoiseLite.TYPE_CELLULAR
			noise.fractal_type = FastNoiseLite.FRACTAL_NONE
			noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB if k == 0 else FastNoiseLite.RETURN_DISTANCE
			noise.cellular_jitter = 1.0
			noise.frequency = 0.045 if k == 0 else 0.12
		var img := noise.get_seamless_image(128, 128, k == 2)
		img.convert(Image.FORMAT_L8)
		layers.append(img.get_data())
	var data := PackedByteArray()
	data.resize(128 * 128 * 3)
	var a := layers[0]
	var b := layers[1]
	var c := layers[2]
	for i in 128 * 128:
		data[i * 3] = a[i]
		data[i * 3 + 1] = b[i]
		data[i * 3 + 2] = c[i]
	var whole := Image.create_from_data(128, 128, false, Image.FORMAT_RGB8, data)
	whole.generate_mipmaps()
	_grain = ImageTexture.create_from_image(whole)
	return _grain


static func mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		_meshes[kind] = _make(kind)
	return _meshes[kind]


static func _make(kind: String) -> Mesh:
	match kind:
		"spire":
			return _cut([[-0.06, 1.0, 0.0], [0.20, 1.02, 0.05], [0.46, 0.84, 0.08], [0.74, 0.52, 0.09]], Vector3(0.07, 1.0, -0.05), 6, 3)
		"chunk":
			return _cut([[-0.42, 0.42, 0.06], [0.02, 0.62, 0.10]], Vector3(0.10, 0.62, 0.04), 5, 9, Vector3(-0.08, -0.62, 0.06))
		"star":
			var ball := SphereMesh.new()
			ball.radius = 1.0
			ball.height = 2.0
			ball.radial_segments = 40
			ball.rings = 22
			return ball
		"flame": return _flame()
		"floor":
			var plane := PlaneMesh.new()
			plane.size = Vector2(2, 2)
			return plane
		"fern": return _fern()
		"card":
			var quad := QuadMesh.new()
			quad.size = Vector2(2, 2)
			return quad
		"pillar": return _pillar()
	return null


## Cut ice: rings of [height, radius, roughness] with their corners knocked about, a tip off
## the middle, and a floor or a lower tip. UV and UV2.x: how far each corner is from the
## facet's three sides (a side that is no real edge, where a facet is split in two, counts as far).
static func _cut(rings: Array, tip: Vector3, sides: int, salt: int, low := Vector3.INF) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = salt
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var loops: Array = []
	var lay := []
	for j in sides:
		lay.append(TAU * (float(j) + rng.randf_range(-0.22, 0.22)) / float(sides))
	for ring in rings:
		var loop := PackedVector3Array()
		for j in sides:
			var r := float(ring[1]) * rng.randf_range(0.84, 1.08)
			loop.append(Vector3(cos(lay[j]) * r, float(ring[0]) + rng.randf_range(-1.0, 1.0) * float(ring[2]), sin(lay[j]) * r))
		loops.append(loop)
	var tri := func(a: Vector3, b: Vector3, c: Vector3, open: int) -> void:
		# Turned outwards.
		var n := (b - a).cross(c - a)
		var mid := (a + b + c) / 3.0
		var centre := Vector3(0, mid.y * 0.5 + 0.15, 0) if low == Vector3.INF else Vector3.ZERO
		var corners := [[a, Vector3(1, 0, 0)], [b, Vector3(0, 1, 0)], [c, Vector3(0, 0, 1)]]
		if n.dot(mid - centre) > 0.0:
			corners = [corners[0], corners[2], corners[1]]
			n = -n
		for corner in corners:
			var e: Vector3 = corner[1]
			# The component of a corner measures its distance from the side across.
			if open >= 0:
				e[open] = 1.0
			st.set_uv(Vector2(e.x, e.y))
			st.set_uv2(Vector2(e.z, 0.0))
			st.set_normal(-n.normalized())
			st.add_vertex(corner[0])
	for i in loops.size() - 1:
		for j in sides:
			var a: Vector3 = loops[i][j]
			var b: Vector3 = loops[i][(j + 1) % sides]
			var c: Vector3 = loops[i + 1][(j + 1) % sides]
			var d: Vector3 = loops[i + 1][j]
			# a-c is the split: far from b in the first half, from d in the second.
			tri.call(a, b, c, 1)
			tri.call(a, c, d, 2)
	var top: PackedVector3Array = loops.back()
	for j in sides:
		tri.call(top[j], top[(j + 1) % sides], tip, -1)
	if low != Vector3.INF:
		for j in sides:
			tri.call(loops[0][j], loops[0][(j + 1) % sides], low, -1)
	return st.commit()


## The mantle of flame: two sheets round a ball of radius 1, drawn out along +Z.
static func _flame() -> ArrayMesh:
	var line := [[0.0, -1.32, 0.05], [0.07, -1.12, 0.72], [0.15, -0.6, 1.14], [0.24, 0.0, 1.32], [0.34, 0.8, 1.28], [0.46, 1.8, 1.08], [0.6, 3.0, 0.84], [0.75, 4.4, 0.58], [0.88, 5.7, 0.34], [1.0, 7.0, 0.06]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 20
	for sheet in 2:
		var k := 0.8 if sheet == 0 else 1.0
		var at := func(i: int, j: int) -> void:
			var a := TAU * float(j) / float(sides)
			st.set_color(Color(1.0 if sheet == 0 else 0.0, 0, 0))
			st.set_uv(Vector2(float(j) / float(sides), float(line[i][0])))
			st.set_normal(Vector3(cos(a), sin(a), 0.0 if i > 2 else -1.0).normalized())
			var z := float(line[i][1])
			if sheet == 0:
				z = z * (0.94 if z < 0.0 else 0.82)
			st.add_vertex(Vector3(cos(a) * float(line[i][2]) * k, sin(a) * float(line[i][2]) * k, z))
		for i in line.size() - 1:
			for j in sides:
				at.call(i, j)
				at.call(i + 1, j)
				at.call(i + 1, j + 1)
				at.call(i, j)
				at.call(i + 1, j + 1)
				at.call(i, j + 1)
	return st.commit()


static func _pillar() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Its far half first, then the half towards +Z (the camera): the near one covers it.
	var sides := 24
	var bands := 16
	var order := range(sides)
	order.sort_custom(func(a, b): return sin((a + 0.5) * TAU / sides) < sin((b + 0.5) * TAU / sides))
	for j: int in order:
		for i in bands:
			for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var v := float(i + c[0]) / float(bands)
				var u := float(j + c[1]) / float(sides)
				st.set_uv(Vector2(u, v))
				st.set_normal(Vector3(cos(u * TAU), 0, sin(u * TAU)))
				st.add_vertex(Vector3(cos(u * TAU), v, sin(u * TAU)))
	return st.commit()


## Fern frost: fronds from the middle out, thickest towards +Z (the pack), each with leaves
## to both sides and leaves on those. Reach 1. COLOR: see icefire_fern.gdshader.
static func _fern() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blade := func(a: Vector3, b: Vector3, w: float, at: float, seed_: float) -> void:
		# A long leaf with a bright rib.
		var along := b - a
		var side := Vector3(-along.z, 0, along.x).normalized() * w
		var mid := a + along * 0.35
		var to := at + along.length()
		var far := at + along.length() * 0.35
		var lines := [[a, at, 1.0], [mid + side, far, 0.8], [b, to, 0.8], [a, at, 1.0], [b, to, 0.8], [mid - side, far, 0.8]] if w < 0.005 else [[a, at, 1.0], [mid + side, far, 0.0], [mid, far, 1.0], [mid + side, far, 0.0], [b, to, 1.0], [mid, far, 1.0],
				[a, at, 1.0], [mid, far, 1.0], [mid - side, far, 0.0], [mid, far, 1.0], [b, to, 1.0], [mid - side, far, 0.0]]
		for v in lines:
			st.set_color(Color(float(v[1]), float(v[2]), seed_))
			st.set_normal(Vector3.UP)
			st.add_vertex(v[0])
	var fronds := 11
	for i in fronds:
		var a := TAU * float(i) / float(fronds)
		var ahead := 0.5 + 0.5 * cos(a)
		var reach := lerpf(0.36, 1.0, pow(ahead, 1.4)) * rng.randf_range(0.88, 1.0)
		var bend := rng.randf_range(-0.35, 0.35)
		var p := Vector3(sin(a), 0, cos(a)) * 0.05
		var steps := int(round(lerpf(9.0, 20.0, ahead)))
		var stride := reach / float(steps)
		var gone := 0.05
		for k in steps:
			var t := float(k) / float(steps)
			var way := Vector3(sin(a + bend * t * t), 0, cos(a + bend * t * t))
			var next := p + way * stride
			var seed_ := rng.randf()
			blade.call(p, next + way * stride * 0.5, lerpf(0.011, 0.003, t), gone, seed_)
			var leaf := reach * 0.27 * sin(PI * pow(1.0 - t, 0.75)) * rng.randf_range(0.8, 1.1) + 0.012
			for s in [-1.0, 1.0]:
				var out := way.rotated(Vector3.UP, s * 0.92)
				blade.call(p, p + out * leaf, 0.0075 * (1.0 - 0.5 * t), gone, seed_)
				var bits := int(leaf / 0.05)
				for q in bits:
					var from := p + out * leaf * (float(q) + 0.8) / (float(bits) + 1.0)
					var small := leaf * 0.34 * (1.0 - float(q) / (float(bits) + 0.5))
					for z in [-1.0, 1.0]:
						blade.call(from, from + out.rotated(Vector3.UP, z * 0.95) * small, 0.0042, gone + from.distance_to(p), seed_)
			p = next
			gone += stride
	return st.commit()
