extends Node3D
## Screenshots of the mounts with a rider (MountVisual), for art review.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/mount_shot.tscn -- <out_dir> [ids,comma]
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir := args[0] if args.size() > 0 else "user://shots"
	var ids := (args[1] if args.size() > 1 else "sky_dragon,fire_drake").split(",")
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1200, 800)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("bfe3ff")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.5, 0.52, 0.58)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.shadow_enabled = true
	sun.light_energy = 0.8
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 40)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("9ed26a"), {})
	add_child(ground)
	var cam := Camera3D.new()
	add_child(cam)
	Game.new_profile(&"warrior", "ทดสอบ")
	for id in ids:
		for n in get_children():
			if n is MountVisual or n is HeroVisual:
				n.queue_free()
		await get_tree().process_frame
		var mount := MountVisual.new()
		add_child(mount)
		mount.build(String(id))
		mount.rotation.y = deg_to_rad(30)
		if args.size() > 2:
			var rider := HeroVisual.new()
			add_child(rider)
			rider.setup(StringName(args[2]), "", true, {}, FaceKit.default_look())
			rider.rotation.y = mount.rotation.y
			MountVisual.carry(mount, rider, 0.0, 5.0, 6.0, Hero.RIDE_UPPER)
		print("SHOT built ", id)
		await get_tree().create_timer(0.6).timeout
		for view in [["side", Vector3(3.9, 2.2, 0.2), Vector3(-0.3, 1.5, -0.6)], ["front", Vector3(1.9, 2.3, 4.2), Vector3(0.2, 1.6, 0.3)], ["face", Vector3(1.75, 2.3, 2.9), Vector3(0.75, 1.95, 1.3)], ["back", Vector3(-1.5, 3.0, -5.2), Vector3(0, 1.5, -0.5)]]:
			cam.position = view[1]
			cam.look_at(view[2])
			await get_tree().create_timer(0.2).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/mount_%s_%s.png" % [out_dir, id, view[0]])
	get_tree().quit()
