extends Node3D
## The golden spirit dragon alone (combat/ascend_ult/_sky_dragon.gd), close up, at chosen
## moments of its flight, and what it and the ground's bursts (_quake_kit.gd) are made of.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path . \
##     res://tests/tools/sky_dragon_look.tscn -- OUT_DIR WHERE SHOTS
##   WHERE "green" / "dark"; SHOTS "clock:x:y:z:tx:ty:tz:fov" separated by commas: the camera
##   at the first point looking at the second; "head" for the second: the dragon's own head.
const SkyDragon := preload("res://combat/ascend_ult/_sky_dragon.gd")
const Quake := preload("res://combat/ascend_ult/_quake_kit.gd")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(args[0])
	GameSettings.load_settings()
	GameSettings.quality = 2
	get_window().size = Vector2i(1280, 720)
	get_window().content_scale_size = Vector2i(1280, 720)
	var night := args[1] == "dark"
	Scenery.environment(self, Color("20283c") if night else Color("6db4ec"), Color("2c3450") if night else Color("bfe6ff"), Color("7a86b0") if night else Color("ffffff"), Color("9aa6d0") if night else Color("fff2d8"))
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("2a3350") if night else Color("5f9a48"))
	add_child(ground)
	var began := Time.get_ticks_usec()
	SkyDragon.warm()
	print("SCULPTED in %.0f ms" % ((Time.get_ticks_usec() - began) / 1000.0))
	for part in [["body", SkyDragon.spirit_mesh(true)], ["body, low quality", SkyDragon.spirit_mesh(false)], ["halo", SkyDragon.aura_mesh()], ["shadow", SkyDragon.shadow_mesh()]]:
		var arrays: Array = (part[1] as ArrayMesh).surface_get_arrays(0)
		print("MESH %s: %d triangles, %d vertices" % [part[0], arrays[Mesh.ARRAY_INDEX].size() / 3, arrays[Mesh.ARRAY_VERTEX].size()])
	Quake.warm()
	for key: String in Quake._meshes:
		print("MESH ground %s: %d triangles" % [key, ((Quake._meshes[key] as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3])
	var cam := Camera3D.new()
	add_child(cam)
	cam.make_current()
	var dragon := SkyDragon.call_up(self, 0.0, true)
	var i := 0
	for shot in args[2].split(","):
		var b := shot.split(":")
		dragon.fly(float(b[0]))
		cam.position = Vector3(float(b[1]), float(b[2]), float(b[3]))
		cam.look_at(Vector3(float(b[4]), float(b[5]), float(b[6])))
		cam.fov = float(b[7])
		for k in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/look_%s_%02d_%s.png" % [args[0], args[1], i, b[0]])
		i += 1
	get_tree().quit()
