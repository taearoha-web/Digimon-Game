extends Node3D
## The eight hero bodies without gear: front, side, back. -- OUT.png [dye hex|""]
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Game.set_process(false)
	GameSettings.quality = 2
	var t := 300
	get_window().size = Vector2i(t, t) * 2
	get_window().content_scale_size = Vector2i(t, t) * 2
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
	add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	var shots: Array[Image] = []
	for g in 2:
		for body in 4:
			var hero := HeroVisual.new()
			add_child(hero)
			var look: Dictionary = FaceKit.default_look().duplicate()
			look["gender"] = g
			look["body"] = body
			hero.setup(&"warrior", "", false, {}, look)
			await get_tree().create_timer(0.3).timeout
			hero.play("Idle", 0.0)
			hero.anim.seek(0.3, true)
			hero.anim.pause()
			for yaw in [25.0, 90.0, 180.0]:
				var y := deg_to_rad(yaw)
				var mid := Vector3(0, 0.95, 0)
				cam.position = mid + Vector3(sin(y), 0.1, cos(y)) * 4.0
				cam.look_at(mid)
				sun.rotation_degrees = Vector3(-35, yaw + 25, 0)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				img.resize(t, t, Image.INTERPOLATE_LANCZOS)
				shots.append(img)
			hero.queue_free()
			await get_tree().process_frame
	var sheet := Image.create(t * 6, t * 4, false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(0, 0, t, t), Vector2i((i % 6) * t, (i / 6) * t))
	sheet.save_png(args[0])
	get_tree().quit()
