extends "res://tests/tools/gear_ladder.gd"
## A hero in full gear on a mount in the real game scene.
## (HOUR=0..24 the time of day; PICK=x,y names what is drawn there)
##   godot --path . res://tests/tools/ride_scene.tscn -- OUT_PREFIX class tier plus mount map [wing mode] [gender] [hair colour] [frames: a turn round it, running]
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	while args.size() < 10:
		args.append("")
	get_window().size = Vector2i(1280, 720)
	GameSettings.quality = 2
	if OS.get_environment("HOUR") != "":
		DayNight.fixed_hour = float(OS.get_environment("HOUR"))
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Game.new_profile(StringName(args[1]), "Lnw")
	Game.profile["level"] = 100
	Game.profile["adv"] = 4
	Game.profile["gender"] = int(args[7])
	if args[8] != "" and Game.profile.get("look") is Dictionary:
		Game.profile.look["hair_color"] = args[8]
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	Game.profile["mounts"] = {args[4]: 5}
	Game.profile["mount"] = args[4]
	Game.profile.flags["wing_mode"] = int(args[6])
	await main.go(StringName(args[5]), true)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var hero: Hero = main.zone.hero
	var worn := gear(args[1], args[2])
	for slot in worn:
		if not slot in ["ring", "amulet"]:
			worn[slot]["plus"] = int(args[3])
		Game.profile.equip[slot] = worn[slot]
	Game.inventory_changed.emit()
	hero.visual.set_equipment(Game.profile.equip)
	hero.visual.set_wing_mode(int(args[6]), true)
	hero.ride(true)
	await get_tree().create_timer(5.0).timeout
	hero.set_physics_process(false)
	var frames := maxi(int(args[9]), 1)
	var cam := Camera3D.new()
	cam.fov = 40
	main.zone.add_child(cam)
	cam.make_current()
	var mid := hero.global_position + Vector3(0, 1.55, 0)
	for f in (frames if frames > 1 else 4):
		var yaw: float = TAU * f / frames if frames > 1 else [-1.2, 1.1, PI, 0.5][f]
		for k in 2:
			hero._ride_step(6.0 if frames > 1 else 0.0)
			cam.global_position = mid + Vector3(sin(yaw + hero._facing), 0.2, cos(yaw + hero._facing)).normalized() * 6.4
			cam.look_at(mid)
			await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg("%s_%02d.jpg" % [args[0], f], 0.9)
	if OS.get_environment("PICK") != "":  # which thing is drawn at a pixel of the first view: PICK=x,y
		var at := Vector2i(int(OS.get_environment("PICK").get_slice(",", 0)), int(OS.get_environment("PICK").get_slice(",", 1)))
		cam.global_position = mid + Vector3(sin(-1.2 + hero._facing), 0.2, cos(-1.2 + hero._facing)).normalized() * 6.4
		cam.look_at(mid)
		get_tree().paused = true
		var shown := {}
		for gi: GeometryInstance3D in main.find_children("*", "GeometryInstance3D", true, false):
			if gi.is_visible_in_tree() and (gi.global_transform * gi.get_aabb()).get_center().distance_to(mid) < 3.0:
				shown[gi] = 0.0
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var was := get_viewport().get_texture().get_image().get_pixelv(at)
		for gi: GeometryInstance3D in shown:
			gi.visible = false
			await RenderingServer.frame_post_draw
			var now := get_viewport().get_texture().get_image().get_pixelv(at)
			gi.visible = true
			if absf(now.r - was.r) + absf(now.g - was.g) + absf(now.b - was.b) > 0.12:
				print("SAY pixel %s of %s: %s" % [was, main.get_path_to(gi), now])
	print("SAY riding %s, clip %s" % [hero.is_riding(), hero.visual.current])
	get_tree().quit()
