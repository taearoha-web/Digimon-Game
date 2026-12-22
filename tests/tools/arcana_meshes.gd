extends Node3D
## The regular-skill set pieces of one class kit side by side, on grass in daylight (in
## the dark when OUT.png has "night" in its name).
##   godot --path . res://tests/tools/arcana_meshes.tscn -- OUT.png KIT name[:scale] ...
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	get_window().size = Vector2i(1600, 900)
	var night := args[0].contains("night")
	if night: Scenery.environment(self, Color("101a3c"), Color("26305c"), Color("38447a"), Color("8090d0"))
	else: Scenery.environment(self, Color("6fb4e8"), Color("cfe6f0"), Color("d3e5f0"), Color("ffedda"))
	var ground := MeshInstance3D.new(); var plane := PlaneMesh.new(); plane.size = Vector2(160, 160)
	ground.mesh = plane; ground.material_override = MeshKit.toon(Color("24402f") if night else Color("7fae62")); add_child(ground)
	var kit: GDScript = load("res://combat/skill_art/%s.gd" % args[1])
	var names := args.slice(2)
	var cols := ceili(sqrt(names.size() * 1.6))
	var rows := ceili(float(names.size()) / cols)
	for i in names.size():
		var part: PackedStringArray = names[i].split(":")
		var t0 := Time.get_ticks_usec()
		var fn := part[0].split("/")
		var m: Mesh = kit.callv(fn[0], Array(fn.slice(1)).map(func(a): return float(a) if String(a).is_valid_float() else a))
		print(part[0], " ", m.get_faces().size() / 3, " tris ", (Time.get_ticks_usec() - t0) / 1000.0, " ms")
		var node := MeshInstance3D.new(); node.mesh = m
		var mat := ShaderMaterial.new()
		var flat := part.size() > 2 and part[2] == "f"
		mat.shader = load("res://shaders/god_arcane_veil.gdshader") if flat else load("res://shaders/arcana_toon.gdshader")
		mat.set_shader_parameter("age", 5.0); mat.set_shader_parameter("rim", 0.3)
		mat.set_shader_parameter("rim_color", Color("fff6dc")); mat.set_shader_parameter("shadow_tint", Color(0.6, 0.55, 0.78))
		node.material_override = mat; node.scale = Vector3.ONE * (float(part[1]) if part.size() > 1 else 1.0)
		node.position = Vector3((i % cols - (cols - 1) * 0.5) * 3.4, 0.05 if flat else 1.2, (i / cols - (rows - 1) * 0.5) * 3.6)
		node.rotation.y = 0.0 if flat else 0.45
		add_child(node)
	var cam := Camera3D.new(); cam.fov = 40; add_child(cam)
	var far := maxf(cols * 3.4 / 1.25, rows * 3.6 / 0.8)
	cam.position = Vector3(0, far * 0.55, far * 0.95); cam.look_at(Vector3(0, 0.8, 0)); cam.make_current()
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args[0])
	get_tree().quit()
