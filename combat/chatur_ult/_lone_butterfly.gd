extends Node3D
## One glass butterfly that comes to the umbrella's tip, sits there opening and closing its
## wings, and flies off (ผีเสื้อแก้วพันตัว: at the wind-up, and after everything has fallen
## quiet). One draw; frees itself, at once if the one it visits is gone.
const Glass := preload("res://combat/chatur_ult/_glass_butterfly.gd")
const WINGS := preload("res://shaders/chatur_glass_wings.gdshader")
const GONE := 0.6

var _host: WeakRef
var _comes := 1.0
var _sits := 1.0
var _age := 0.0
var _side := 1.0
var _size := 0.4
var _at := Vector3.ZERO
var _off := Vector3.ZERO
var _body: MeshInstance3D
var _paint: ShaderMaterial


## [param visual]: whose umbrella; it arrives after [param comes] seconds, stays
## [param sits] more, and is gone GONE s later.
static func open(parent: Node3D, visual: Node3D, comes: float, sits: float, size := 0.4, side := 1.0) -> Node3D:
	if not is_instance_valid(parent) or not parent.is_inside_tree() or not is_instance_valid(visual) or not VfxBudget.can_decorate():
		return null
	var one: Node3D = new()
	one.name = "LoneButterfly"
	one._host = weakref(visual)
	one._comes = maxf(comes, 0.1)
	one._sits = sits
	one._size = size
	one._side = side
	one.top_level = true
	parent.add_child(one)
	one._build()
	return one


func _build() -> void:
	_paint = ShaderMaterial.new()
	_paint.shader = WINGS
	_paint.render_priority = 5
	_paint.set_shader_parameter("lead", 0.022)
	_paint.set_shader_parameter("glow", 0.55)
	_paint.set_shader_parameter("gilt", 0.5)
	_body = MeshInstance3D.new()
	_body.mesh = Glass.butterfly()
	_body.material_override = _paint
	_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.extra_cull_margin = 4.0
	add_child(_body)
	VfxBudget.track_decoration(_body)
	_step(0.0)


func _process(delta: float) -> void:
	_age += delta
	_step(delta)


func _step(delta: float) -> void:
	var visual: Node3D = _host.get_ref()
	if visual == null or not visual.is_inside_tree() or _age > _comes + _sits + GONE:
		queue_free()
		return
	var tip := UmbrellaPose.tip_of(visual) + Vector3.UP * 0.05
	var camera := get_viewport().get_camera_3d()
	var to_eye := (camera.global_position - tip).normalized() if camera else Vector3(0, 0.7, 0.7)
	var right := Vector3.UP.cross(to_eye).normalized()
	var way := Vector3.ZERO
	var spot := tip
	var flying := 1.0
	if _age < _comes:
		# In on a falling, swaying spiral.
		var left := 1.0 - smoothstep(0.0, 1.0, _age / _comes)
		var turn := left * 4.6 * _side
		spot += (right * sin(turn) + to_eye * (cos(turn) * 0.5 + 0.4)) * 2.3 * left + Vector3.UP * (1.5 * left + 0.14 * sin(_age * 9.0) * left)
		flying = smoothstep(0.02, 0.2, left)
	elif _age > _comes + _sits:
		if _off == Vector3.ZERO:
			_off = _at
		var t := (_age - _comes - _sits) / GONE
		spot = _off + (right * _side * 1.6 + Vector3.UP * 2.6 + to_eye * 0.8) * t * (0.4 + 0.6 * t) + right * sin(t * 9.0) * 0.18
	if delta > 0.0:
		way = (spot - _at) / delta
	_at = spot
	var still := Vector3.UP * 0.8 + right * 0.5 * _side
	var nose := still.lerp(way.normalized(), flying * clampf(way.length(), 0.0, 1.0)).normalized()
	var back := (to_eye + Vector3.UP * 0.35).normalized()
	var x := nose.cross(back).normalized()
	if x.length_squared() < 0.5:
		x = right
	_body.global_transform = Transform3D(Basis(x, nose, x.cross(nose)).scaled(Vector3.ONE * _size), spot)
	var up := lerpf(0.55 + 0.5 * sin(_age * 3.4), 0.25 + 0.9 * sin(_age * 21.0), flying)
	_paint.set_shader_parameter("raised", Vector2(up, up - 0.15))
	_paint.set_shader_parameter("fade", smoothstep(0.0, 0.2, _age) * (1.0 - smoothstep(GONE * 0.5, GONE, _age - _comes - _sits)))
