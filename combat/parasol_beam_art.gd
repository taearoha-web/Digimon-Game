class_name ParasolBeamArt
extends MeshInstance3D
## The picture of a held beam (ParasolBeam): the open canopy gathering light, the white core
## in its turning rainbow ribbons, petals streaming along it, a muzzle flower, a ripple on
## the ground and a bloom on each struck foe. One mesh, one draw, no node made while it
## burns: everything moves in shaders/parasol_beam.gdshader. It stands in the field (not
## under the caster), so it fades out by itself when the beam ends; ParasolBeam places it.

const SHADER := preload("res://shaders/parasol_beam.gdshader")
const BLOOMS := 6
const BLOOM_SECONDS := 0.46
const SHOOT := 0.22
const FADE := 0.38
const PRISM := [Color("f0485a"), Color("ff9ab8"), Color("ffd878"), Color("7ad8ff"), Color("b48aff")]
const AURORA := [Color("ff5a98"), Color("ffcf5a"), Color("2fe0a8"), Color("38b0ff"), Color("9060ff")]
## Shown past this many metres from the camera: nothing.
const SEE := 60.0

static var _meshes := {}
## Beams on the field now: past CROWD the others' use the light mesh.
static var alive := 0
const CROWD := 3

var mat: ShaderMaterial
var age := 0.0
var _front := 0.0
var _fade := 1.0
var _ending := false
var _blooms: Array[Vector4] = []
var _bloom_at: Array[Vector3] = []
var _next := 0


static func is_big(skill: Dictionary) -> bool:
	return float((skill.get("beam", {}) as Dictionary).get("w", 1.0)) > 1.4


## [param own]: the hero's own beam, always in full.
static func make(field: Node3D, skill: Dictionary, own: bool) -> ParasolBeamArt:
	var spec: Dictionary = skill.get("beam", {})
	var big := is_big(skill)
	var art := ParasolBeamArt.new()
	art.name = "ParasolBeamArt"
	art.mesh = beam_mesh(big, not own and (alive >= CROWD or VfxBudget.quality() == 0))
	art.mat = ShaderMaterial.new()
	art.mat.shader = SHADER
	art.mat.render_priority = 1
	var colors := PackedColorArray()
	for c in (AURORA if big else PRISM):
		colors.append(c)
	art.mat.set_shader_parameter("tint", colors)
	art.mat.set_shader_parameter("width", float(spec.get("w", 1.1)))
	art.mat.set_shader_parameter("big", 1.0 if big else 0.0)
	art.material_override = art.mat
	art.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	art.top_level = true
	for i in BLOOMS:
		art._blooms.append(Vector4(0, 0, 0, 1))
		art._bloom_at.append(Vector3.ZERO)
	art.set_blooms()
	field.add_child(art)
	return art


func _enter_tree() -> void:
	alive += 1


func _exit_tree() -> void:
	alive -= 1


## The tip of the umbrella, the way it points, the caster's feet, the length left from the tip.
func place(tip: Vector3, yaw: float, feet: Vector3, length: float) -> void:
	var ahead := Vector3(sin(yaw), 0, cos(yaw))
	var from_feet := (tip - feet).dot(ahead)
	var reach := maxf(length - from_feet, 1.0)
	global_transform = Transform3D(Basis(Vector3.UP, yaw), tip)
	mat.set_shader_parameter("reach", reach)
	mat.set_shader_parameter("back", clampf(from_feet, 0.2, 2.5))
	mat.set_shader_parameter("floor_y", feet.y - tip.y)
	custom_aabb = AABB(Vector3(-2.6, minf(feet.y - tip.y, -1.0) - 0.5, -2.0), Vector3(5.2, 6.0, reach + 4.0))


## The wind-up: [param k] 0..1 of the canopy's gathering.
func gather(k: float) -> void:
	mat.set_shader_parameter("charge", clampf(k, 0.0, 1.0))


## The beam leaves the tip (1: it stands at its full length).
func shoot(k: float) -> void:
	_front = clampf(k, 0.0, 1.0)
	mat.set_shader_parameter("front", _front)


func hit(at: Vector3) -> void:
	_bloom_at[_next] = at
	_blooms[_next] = Vector4(0, 0, 0, 0)
	_next = (_next + 1) % BLOOMS


func set_blooms() -> void:
	mat.set_shader_parameter("bloom", _blooms)


## The beam is over: it thins out and is gone.
func end() -> void:
	_ending = true


func _process(delta: float) -> void:
	age += delta
	mat.set_shader_parameter("age", age)
	if _ending:
		_fade -= delta / FADE
		if _fade <= 0.0:
			queue_free()
			return
		mat.set_shader_parameter("fade", _fade)
	var live := false
	var to_local_ := global_transform.affine_inverse()
	for i in BLOOMS:
		if _blooms[i].w >= 1.0:
			continue
		live = true
		var p := to_local_ * _bloom_at[i]
		_blooms[i] = Vector4(p.x, p.y, p.z, minf(1.0, _blooms[i].w + delta / BLOOM_SECONDS))
	if live:
		set_blooms()


static func beam_mesh(big: bool, light := false) -> ArrayMesh:
	var key := "%s%s" % [big, light]
	if _meshes.has(key):
		return _meshes[key]
	var b := _Builder.new()
	var steps := 12 if light else 26
	b.strip(0, 0.0, 0.0, 2)
	if big:
		for i in (1 if light else 2):
			b.curtain(-1.0 + 2.0 * float(i), 0.13 + 0.41 * float(i), steps)
	b.strip(1, 0.0, 0.0, steps)
	var ribbons := (3 if light else 5) if big else (2 if light else 4)
	b.canopy(24 if light else 48)
	for near in 2:
		for i in ribbons:
			b.ribbon(float(i) / float(ribbons), (float([0, 3, 2, 4, 1][i]) + 0.5) / 5.0, 40 if light else 84, float(near))
		if near == 0:
			b.strip(3, 0.0, 0.0, steps)
	var petals := (12 if light else 34) if big else (8 if light else 24)
	for i in petals:
		b.quad(4, fposmod(float(i) * 0.6180339, 1.0), fposmod(float(i) * 0.4, 1.0))
	b.disc(6)
	b.quad(7, 0.0, 0.0)
	for i in BLOOMS:
		b.quad(8, float(i), 0.0)
	_meshes[key] = b.commit()
	return _meshes[key]


class _Builder:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var col := PackedColorArray()
	var idx := PackedInt32Array()

	func _point(p: Vector3, t: Vector2, piece: float, phase: float, dye: float, near := 0.0) -> void:
		v.append(p)
		uv.append(t)
		uv2.append(Vector2(piece, phase))
		col.append(Color(dye, near, 0))

	## Two columns of points down +Z.
	func _rows(first: int, steps: int) -> void:
		for i in steps:
			var a := first + i * 2
			idx.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])

	func strip(piece: int, phase: float, dye: float, steps: int) -> void:
		var first := v.size()
		for i in steps + 1:
			# Closer steps by the tip, where the light swells.
			var z := pow(float(i) / float(steps), 1.7)
			for x in [-1.0, 1.0]:
				_point(Vector3(x, 0, z), Vector2(x, z), piece, phase, dye)
		_rows(first, steps)

	func ribbon(phase: float, dye: float, steps: int, near: float) -> void:
		var first := v.size()
		for i in steps + 1:
			for y in [-1.0, 1.0]:
				_point(Vector3(0, y, float(i) / float(steps)), Vector2(0, y), 2, phase, dye, near)
		_rows(first, steps)

	func curtain(side: float, phase: float, steps: int) -> void:
		var first := v.size()
		for i in steps + 1:
			for y in [0.0, 1.0]:
				_point(Vector3(side, y, float(i) / float(steps)), Vector2(0, y), 9, phase, 0.0)
		_rows(first, steps)

	func quad(piece: int, phase: float, dye: float) -> void:
		var first := v.size()
		for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			_point(Vector3(c.x, c.y, 0), c * 0.5 + Vector2(0.5, 0.5), piece, phase, dye)
		idx.append_array([first, first + 1, first + 2, first, first + 2, first + 3])

	func disc(piece: int) -> void:
		var first := v.size()
		for y in 5:
			for x in 5:
				_point(Vector3(float(x) * 0.5 - 1.0, float(y) * 0.5 - 1.0, 0), Vector2.ZERO, piece, 0.0, 0.0)
		for y in 4:
			for x in 4:
				var a := first + y * 5 + x
				idx.append_array([a, a + 1, a + 6, a, a + 6, a + 5])

	func canopy(sides: int) -> void:
		var first := v.size()
		var rings := [0.0, 0.35, 0.7, 1.0]
		for r in rings:
			for i in sides + 1:
				_point(Vector3(r, TAU * float(i) / float(sides), 0), Vector2.ZERO, 5, 0.0, 0.0)
		for k in rings.size() - 1:
			for i in sides:
				var a := first + k * (sides + 1) + i
				var c := a + sides + 1
				idx.append_array([a, a + 1, c, a + 1, c + 1, c])

	func commit() -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_TEX_UV2] = uv2
		arrays[Mesh.ARRAY_COLOR] = col
		arrays[Mesh.ARRAY_INDEX] = idx
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return mesh
