extends Node3D
## The spirit bird of ฝูงนกล่าเหยื่อ alone, posed and seen from every side: OUT/<view>.png.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --path . res://tests/tools/spirit_bird_sheet.tscn -- OUT
const Bird := preload("res://combat/chatur_ult/_spirit_bird.gd")
const SHADER := preload("res://shaders/spirit_bird.gdshader")
## name: [fine, pose, nod, the camera's place, the bird's turn (degrees)]
const VIEWS := {
	"top": [false, Vector4(0.1, 0, 0, 0), 0.0, Vector3(0, 3.0, 0.01), Vector3.ZERO],
	"side": [false, Vector4(0.45, 0.1, 0, 0), 0.0, Vector3(2.7, 0.5, 0), Vector3.ZERO],
	"glide": [false, Vector4(0.15, 0, 0, 0), 0.0, Vector3(-1.6, 1.7, -2.1), Vector3.ZERO],
	"dive_top": [false, Vector4(0, 1, 0, 0), 0.0, Vector3(0, 3.0, 0.01), Vector3.ZERO],
	"dive": [false, Vector4(0, 1, 0, 0), 0.0, Vector3(2.0, 1.4, -0.4), Vector3(-50, 0, 0)],
	"strike": [false, Vector4(0.7, 0.12, 1, 0), 0.0, Vector3(1.9, 0.5, -1.9), Vector3(35, 0, 0)],
	"hawk_top": [true, Vector4(0.1, 0, 0, 0), 0.0, Vector3(0, 3.0, 0.01), Vector3.ZERO],
	"hawk_side": [true, Vector4(0.4, 0.1, 0, 0), 0.0, Vector3(1.5, 0.25, -0.5), Vector3.ZERO],
	"hawk_face": [true, Vector4(0.25, 0, 0, 0), 0.0, Vector3(0.9, 0.35, -1.35), Vector3.ZERO],
	"hawk_glide": [true, Vector4(0.15, 0, 0, 0), 0.0, Vector3(-1.6, 1.7, -2.1), Vector3.ZERO],
	"hawk_dive": [true, Vector4(0, 1, 0, 0), 0.0, Vector3(2.0, 1.4, -0.4), Vector3(-50, 0, 0)],
	"hawk_rear": [true, Vector4(0.55, 0, 1, 0), -1.25, Vector3(0.5, 1.2, -2.7), Vector3(78, 0, 0)],
}


func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(640, 480)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("8fc26a")
	add_child(world)
	var cam := Camera3D.new()
	cam.fov = 46
	add_child(cam)
	var node := MeshInstance3D.new()
	add_child(node)
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	node.material_override = mat
	for fine in [false, true]:
		var mesh := Bird.mesh(fine)
		print("SAY fine %s: %d triangles, box %s" % [fine, mesh.surface_get_array_index_len(0) / 3, mesh.get_aabb()])
	for view: String in VIEWS:
		var spec: Array = VIEWS[view]
		node.mesh = Bird.mesh(spec[0])
		var pose: Vector4 = spec[1]
		for i in 4:
			mat.set_shader_parameter(["beat", "fold", "claw", "light"][i], pose[i])
		mat.set_shader_parameter("nod", spec[2])
		mat.set_shader_parameter("fine", 1.0 if spec[0] else 0.0)
		node.rotation_degrees = spec[4]
		cam.position = spec[3]
		cam.look_at(Vector3(0, 0, 0.04), Vector3.UP if absf((spec[3] as Vector3).x) + absf((spec[3] as Vector3).z) > 0.1 else Vector3(0, 0, -1))
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join(view + ".png"))
	print("SAY done")
	get_tree().quit()
