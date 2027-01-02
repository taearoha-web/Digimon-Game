extends Node3D
## The smoke and shot of one walking fortress: all its puffs (fire, muzzle flashes, dust, steam,
## glints) are one MultiMesh and all its shells another, so a whole broadside is two draws.
## It lives on the field and dies by itself once `close`d and quiet.

enum {FIRE, FLASH, DUST, STEAM, GLINT}

const PUFF := preload("res://shaders/walking_fort_puff.gdshader")
const Sculpt := preload("res://combat/chatur_ult/_fort_sculpt.gd")
const PUFFS := 72
const SHELLS := 20
const GEARS := 18

static var _quad: ArrayMesh
static var _shot: ArrayMesh
static var _shot_mat: StandardMaterial3D

var now := 0.0
var _puffs: MultiMesh
var _mat: ShaderMaterial
var _next := 0
var _shells: MultiMesh
var _flying: Array[Dictionary] = []
var _gears: MultiMesh
var _rolling: Array[Dictionary] = []
var _crater: MeshInstance3D
var _crater_age := 0.0
var _quiet := 0.0
var _closing := false


static func warm(slicer: SceneTree = null) -> void:
	if _quad != null:
		return
	_quad = ArrayMesh.new()
	var q := []
	q.resize(Mesh.ARRAY_MAX)
	q[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)])
	q[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])
	_quad.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q)
	_shot = _shell_mesh()
	Sculpt.cog()
	Sculpt.crater()
	_shot_mat = StandardMaterial3D.new()
	_shot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shot_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shot_mat.vertex_color_use_as_albedo = true
	_shot_mat.vertex_color_is_srgb = true
	_shot_mat.cull_mode = BaseMaterial3D.CULL_DISABLED


## A round shot flying along +Z with a short tail of fire.
static func _shell_mesh() -> ArrayMesh:
	var rows := [[0.0, 1.0, Color("fff6d0")], [0.62, 0.78, Color("ffd76a")], [1.0, 0.0, Color("5a4334")], [0.86, -0.55, Color("ff9a2a")],
		[0.62, -1.8, Color(1.0, 0.55, 0.12, 0.9)], [0.3, -4.4, Color(1.0, 0.4, 0.06, 0.5)], [0.0, -8.0, Color(1.0, 0.3, 0.05, 0.0)]]
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var idx := PackedInt32Array()
	for row in rows:
		for j in 8:
			var a := TAU * float(j) / 8.0
			v.append(Vector3(cos(a) * float(row[0]), sin(a) * float(row[0]), float(row[1])))
			c.append(row[2])
	for i in rows.size() - 1:
		for j in 8:
			var a := i * 8 + j
			var b := i * 8 + (j + 1) % 8
			idx.append_array([a, b, a + 8, b, b + 8, a + 8])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_INDEX] = idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


func _ready() -> void:
	warm()
	top_level = true
	global_transform = Transform3D.IDENTITY
	_puffs = MultiMesh.new()
	_puffs.transform_format = MultiMesh.TRANSFORM_3D
	_puffs.use_custom_data = true
	_puffs.mesh = _quad
	_puffs.instance_count = PUFFS
	for i in PUFFS:
		_puffs.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), Vector3.ZERO))
		_puffs.set_instance_custom_data(i, Color(-9.0, 0.0, 0.0, 0.1))
	_mat = ShaderMaterial.new()
	_mat.shader = PUFF
	_mat.render_priority = 1
	_draw(_puffs, _mat, "Puffs")
	_shells = MultiMesh.new()
	_shells.transform_format = MultiMesh.TRANSFORM_3D
	_shells.mesh = _shot
	_shells.instance_count = SHELLS
	_shells.visible_instance_count = 0
	_draw(_shells, _shot_mat, "Shells")


func _draw(multi: MultiMesh, mat: Material, label: String) -> void:
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = multi
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# It follows the fight about: never culled by where it was born.
	node.custom_aabb = AABB(Vector3(-400, -20, -400), Vector3(800, 60, 800))
	add_child(node)


func puff(kind: int, at: Vector3, size: float, life: float, delay := 0.0) -> void:
	if _puffs == null:
		return
	_puffs.set_instance_transform(_next, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), at))
	_puffs.set_instance_custom_data(_next, Color(now + delay, float(kind), randf(), life))
	_next = (_next + 1) % PUFFS
	_quiet = maxf(_quiet, delay + life)


## A shell from `from` to `to` in `seconds`, after `delay`; `land` is called where it falls.
func shell(from: Callable, to: Vector3, seconds: float, delay: float, size: float, land := Callable()) -> void:
	if _flying.size() >= SHELLS:
		_flying.pop_front()
	_flying.append({"from": from, "at": Vector3.INF, "to": to, "t": -delay, "secs": maxf(seconds, 0.05), "size": size, "land": land})
	_quiet = maxf(_quiet, delay + seconds + 0.4)


## A brass gear thrown from `at` with `speed`: it flies, bounces and rolls on, then shrinks.
func cog(at: Vector3, speed: Vector3, size: float, life: float) -> void:
	if _gears == null:
		_gears = MultiMesh.new()
		_gears.transform_format = MultiMesh.TRANSFORM_3D
		_gears.mesh = Sculpt.cog()
		_gears.instance_count = GEARS
		_gears.visible_instance_count = 0
		_draw(_gears, MountSculpt.lit(), "Gears")
	if _rolling.size() >= GEARS:
		_rolling.pop_front()
	_rolling.append({"at": at, "speed": speed, "size": size, "life": life, "t": 0.0, "turn": randf() * TAU, "floor": at.y})
	_quiet = maxf(_quiet, life)


## The ground breaks under the stamp: slabs thrown up round it, cracks running out.
func crater(at: Vector3) -> void:
	if _crater != null:
		_crater.queue_free()
	_crater = MeshInstance3D.new()
	_crater.name = "Crater"
	_crater.mesh = Sculpt.crater()
	_crater.material_override = MountSculpt.lit()
	_crater.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_crater.position = at
	_crater_age = 0.0
	add_child(_crater)
	_quiet = maxf(_quiet, 2.2)


func close() -> void:
	_closing = true


func _process(delta: float) -> void:
	now += delta
	_quiet -= delta
	_mat.set_shader_parameter("now", now)
	var n := 0
	var left: Array[Dictionary] = []
	for s in _flying:
		s.t += delta
		var t := float(s.t) / float(s.secs)
		if s.t < 0.0:
			left.append(s)
			continue
		if not (s.at as Vector3).is_finite():
			s.at = (s.from as Callable).call()
		if t >= 1.0:
			if (s.land as Callable).is_valid():
				(s.land as Callable).call()
			continue
		var at: Vector3 = s.at
		var to: Vector3 = s.to
		var high := 0.35 + at.distance_to(to) * 0.1
		var pos := at.lerp(to, t) + Vector3.UP * 4.0 * high * t * (1.0 - t)
		var way := (to - at) + Vector3.UP * 4.0 * high * (1.0 - 2.0 * t)
		if way.length() > 0.01:
			var z := way.normalized()
			var x := (Vector3.UP if absf(z.y) < 0.98 else Vector3.RIGHT).cross(z).normalized()
			var tail := minf(1.0, float(s.t) * 9.0)
			_shells.set_instance_transform(n, Transform3D(Basis(x, z.cross(x), z * lerpf(0.3, 1.0, tail)) * Basis.IDENTITY.scaled(Vector3.ONE * float(s.size)), pos))
			n += 1
		left.append(s)
	_flying = left
	_shells.visible_instance_count = n
	if _gears != null:
		_roll(delta)
	if _crater != null:
		_crater_age += delta
		var up := smoothstep(0.0, 0.07, _crater_age)
		var down := smoothstep(1.5, 2.1, _crater_age)
		_crater.scale = Vector3(0.55 + 0.45 * up, maxf(up * (1.0 - down), 0.01), 0.55 + 0.45 * up) * (1.0 - 0.15 * down)
		if _crater_age > 2.1:
			_crater.queue_free()
			_crater = null
	if _closing and _quiet <= 0.0 and _flying.is_empty():
		queue_free()


func _roll(delta: float) -> void:
	var left: Array[Dictionary] = []
	for g in _rolling:
		g.t += delta
		var k := float(g.t) / float(g.life)
		if k >= 1.0:
			continue
		var speed: Vector3 = g.speed
		speed.y -= 16.0 * delta
		var at: Vector3 = g.at + speed * delta
		var r := float(g.size) * 0.5
		if at.y < float(g.floor) + r:
			at.y = float(g.floor) + r
			speed.y = -speed.y * 0.35 if speed.y < -1.5 else 0.0
		g.at = at
		g.speed = speed
		var flat := Vector3(speed.x, 0, speed.z)
		g.turn += flat.length() / maxf(r, 0.05) * delta * 0.8
		var way := flat.normalized() if flat.length() > 0.01 else Vector3(0, 0, 1)
		# On its edge: the gear's axle lies across its way.
		var axle := Vector3.UP.cross(way).normalized()
		var basis := Basis(axle, float(g.turn)) * Basis(way, axle, way.cross(axle))
		var size := float(g.size) * smoothstep(0.0, 0.08, k) * (1.0 - smoothstep(0.7, 1.0, k))
		_gears.set_instance_transform(left.size(), Transform3D(basis.scaled(Vector3.ONE * maxf(size, 0.001)), at))
		left.append(g)
	_rolling = left
	_gears.visible_instance_count = left.size()
