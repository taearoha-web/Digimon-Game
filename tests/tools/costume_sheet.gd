extends "res://tests/tools/gear_ladder.gd"
## Every reward-shop costume as worn, a row each: front, three quarters, back, and running.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/costume_sheet.tscn -- OUT.jpg id[,id]|all class tier [wings] [gender] [body]
## tier "none": over no gear at all. CLOSE=1 in the environment: twice as big, from nearer.
var SIZE := Vector2i(420, 440) * (2 if OS.has_environment("CLOSE") else 1)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = SIZE
	get_window().content_scale_size = SIZE
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("8fb0cf")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.90, 0.98)
	env.ambient_light_energy = 0.42
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.68
	sun.light_color = Color("fff2dc")
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("9fcf8c"))
	add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	var ids: Array = RewardShop.COSTUMES.keys() if args[1] == "all" else Array(args[1].split(","))
	var shots: Array[Image] = []
	for id in ids:
		var hero := HeroVisual.new()
		add_child(hero)
		var look: Dictionary = FaceKit.default_look().duplicate()
		look["gender"] = int(args[5]) if args.size() > 5 else 0
		look["body"] = int(args[6]) if args.size() > 6 else 0
		var worn: Dictionary = {} if args[3] == "none" else gear(args[2], args[3])
		if args.size() < 5 or args[4] != "wings":
			worn.erase("wings")
		hero.costume = String(id)
		hero.setup(StringName(args[2]), "", true, worn, look)
		await get_tree().create_timer(0.5).timeout
		for view in [[0.0, ""], [32.0, ""], [180.0, ""], [150.0, "Running_A"]]:
			if view[1] != "":
				hero.play(view[1], 0.0)
				hero.anim.seek(0.25, true)
				hero.anim.pause()
			var yaw := float(view[0])
			var mid := Vector3(0, 1.2, 0)
			cam.position = mid + Vector3(sin(deg_to_rad(yaw)), 0.2, cos(deg_to_rad(yaw))) * (5.2 if OS.has_environment("CLOSE") else 6.9)
			cam.look_at(mid)
			sun.rotation_degrees = Vector3(-35, yaw + 25, 0)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
		hero.queue_free()
		await get_tree().process_frame
	var sheet := Image.create(SIZE.x * 4, SIZE.y * (shots.size() / 4), false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, shots[i].get_size()), Vector2i((i % 4) * SIZE.x, (i / 4) * SIZE.y))
	sheet.save_jpg(args[0], 0.88)
	get_tree().quit()
