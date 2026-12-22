class_name MeteorArt
extends RefCounted
## Armageddon's two essential bodies: the falling meteor and the mark of its landing, which stay
## visible when decorations are saturated. Painted like the rest of the show
## (combat/skill_art/_mage_finale.gd: its sky, landings and fragments). Cosmetic only:
## ArmageddonSequence owns every hit and its clock; dropping any visual never suppresses damage.
## The toon flame plume other skills borrow (FLAME_SHADER, _flame_mesh) lives here too.

const FLAME_SHADER := preload("res://shaders/meteor_flame.gdshader")
const FINALE := preload("res://combat/skill_art/_mage_finale.gd")
const G := FINALE.G
const P := FINALE.P
const K := FINALE.K
static var _plume_mesh: ArrayMesh


## Geometry only: zone loading may call this before the first ultimate.
static func warm_geometry() -> void:
	_flame_mesh()


## Preloading a shader file does not draw its browser pipeline. A tiny sample inside the
## active camera view warms it before the first cast (the painted shaders: ShaderWarm).
## This is a temporary loading sample, not a budget-bypassing combat effect.
static func warm_shaders(parent: Node3D, at: Vector3) -> void:
	warm_geometry()
	var root := _root(parent, at + Vector3(0.4, 0.1, 0), "MeteorShaderWarmup")
	var flame_mat := ShaderMaterial.new()
	flame_mat.shader = FLAME_SHADER
	flame_mat.set_shader_parameter("fade", 0.001)
	var flame := VfxKit._instance(root, _flame_mesh(), flame_mat, root.global_position)
	flame.scale = Vector3.ONE * 0.01
	_lifetime(root, 0.4)


## The giant falls onto [param center] in [param duration]: a burning rock with a skull of fire
## on its face, out of the gate in the sky behind the field, over the mark of its true radius.
static func descent(parent: Node3D, center: Vector3, radius: float, duration := 1.25) -> Node3D:
	var root := _root(parent, center, "ArmageddonDescent")
	var size := clampf(radius * 0.28, 1.8, 3.1)
	var from := FINALE.gate(root)
	var to := Vector3(0, size * 0.72, 0)
	var body := Node3D.new()
	root.add_child(body)
	body.position = from
	# Exactly two essential meshes per cast remain visible when decorations are
	# saturated: the incoming projectile and its complete landing telegraph.
	# Like VfxKit's projectile carriers, these do not consume cosmetic slots.
	var stone := _essential_mesh(body, G.meteor(), K.material(K.SOLID, P.SOLID_PAINT.merged({"glow": Color("ffd060"), "shadow": Color("8a4a40")}, true)), "EssentialMeteorBody")
	stone.scale = Vector3.ONE * size
	body.create_tween().tween_property(stone, "rotation", Vector3(1.9, 2.6, 0.9), duration)
	FINALE.doom_body(body, to - from, size, duration)
	_light(body, Color(1.0, 0.42, 0.12), size * 4.0, 2.0, duration)
	var warning := K.material(P.PAINT, {"life": duration + 1.0})
	warning.render_priority = -2
	var ground := _essential_mesh(root, P.zone(G.FIRE, 40), warning, "EssentialLandingWarning")
	ground.position.y = 0.07
	ground.scale = Vector3.ONE * radius
	root.create_tween().tween_method(func(t: float): warning.set_shader_parameter("age", t), 0.0, duration, duration)
	var fall := body.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(body, "position", to, duration)
	_lifetime(root, duration + 0.025)
	return root


## The glare of the giant's landing: the show's one light.
static func glare(parent: Node3D, center: Vector3, radius: float) -> void:
	var root := _root(parent, center, "ArmageddonGlare")
	_light(root, Color(1.0, 0.5, 0.16), radius * 1.4, 2.5, 0.9)
	_lifetime(root, 0.95)


static func _root(parent: Node3D, center: Vector3, title: String) -> Node3D:
	var root := Node3D.new()
	root.name = title
	parent.add_child(root)
	root.global_position = center
	return root


## Used only for descent's solid projectile and its landing warning. Keeping
## this separate prevents anything else bypassing the budget.
static func _essential_mesh(parent: Node3D, mesh: Mesh, material: Material, title: String) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = title
	instance.mesh = mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance


static func _light(parent: Node3D, color: Color, radius: float, energy: float, seconds: float) -> void:
	if not VfxBudget.can_light():
		return
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.omni_range = radius
	light.position.y = 1.8
	VfxBudget.track_light(light)
	parent.add_child(light)
	parent.create_tween().tween_property(light, "light_energy", 0.0, seconds)


static func _lifetime(node: Node3D, seconds: float) -> void:
	node.create_tween().tween_interval(seconds).finished.connect(node.queue_free)


static func _flame_mesh() -> ArrayMesh:
	if _plume_mesh != null:
		return _plume_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in 10:
		for x in 18:
			for corner in [[x,y],[x+1,y],[x,y+1],[x+1,y],[x+1,y+1],[x,y+1]]:
				var u := float(corner[0]) / 18.0
				var v := float(corner[1]) / 10.0
				var a := u * TAU
				var width := pow(1.0 - v, 0.76) * (0.81 + sin(v * PI) * 0.26)
				width *= 1.0 + sin(a * 5.0 + v * 8.0) * 0.11
				st.set_uv(Vector2(u,v))
				st.set_normal(Vector3(cos(a), 0.3, sin(a)).normalized())
				st.add_vertex(Vector3(cos(a) * width, v, sin(a) * width))
	_plume_mesh = st.commit()
	return _plume_mesh
