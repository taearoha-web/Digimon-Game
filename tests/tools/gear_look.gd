extends "res://tests/tools/gear_ladder.gd"
## Worn gear close up and in motion, one row a tier and clip, one column a side.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/gear_look.tscn -- OUT.jpg class tier[,tier] [clip:second,...] [yaw,yaw] [gender] [body] [tile] [nowings] [seat] [close] [far] [wide: whole wings] [fold|fly]
## Prints the triangles of the outfit (regalia) and of the weapon.
const TIER_LIST := ["lv1", "lv20", "lv30", "lv40", "lv60", "lv70", "lv80", "lv90"]


func gear(cls: String, tier: String) -> Dictionary:
	if tier in TIER_LIST:
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		var e := {}
		for s in SLOTS:
			e[s] = ItemData.generate(int(tier.substr(2)), StringName(cls), rng, 3, s)
		return e
	return super(cls, tier)


func _tris(node: Node) -> int:
	var n := 0
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh != null and mi.visible:
			for s in mi.mesh.get_surface_count():
				var a: Array = mi.mesh.surface_get_arrays(s)
				n += (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] != null else a[Mesh.ARRAY_VERTEX].size()) / 3
	return n


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	while args.size() < 10:
		args.append("")
	var clips := (args[3] if args[3] != "" else "Idle:0.3").split(",")
	var yaws := (args[4] if args[4] != "" else "30,180").split(",")
	var tile := int(args[7]) if args[7] != "" else 440
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = Vector2i(tile, tile)
	get_window().content_scale_size = Vector2i(tile, tile)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("8fb0cf")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.90, 0.98)
	env.ambient_light_energy = 0.42  # (the meadow's light at noon, a touch brighter)
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.68
	sun.light_color = Color("fff2dc")
	add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	var shots: Array[Image] = []
	for tier in args[2].split(","):
		var hero := HeroVisual.new()
		add_child(hero)
		var look: Dictionary = FaceKit.default_look().duplicate()
		look["gender"] = int(args[5])
		look["body"] = int(args[6])
		var worn := gear(args[1], tier)
		if args[8].contains("nowings"):
			worn.erase("wings")
		hero.setup(StringName(args[1]), "", true, worn, look)
		if args[8].contains("seat"):
			hero.set_seated(true)
		if args[8].contains("fold"):
			hero.set_wing_mode(HeroVisual.WING_FOLD, true)
		elif args[8].contains("fly"):
			hero.set_wing_mode(HeroVisual.WING_FLY, true)
		await get_tree().create_timer(0.4).timeout
		var outfit := 0
		var arms := 0
		for child in hero._skeleton.get_children():
			if child.has_meta(&"held"):
				arms = maxi(arms, _tris(child))
			elif child is BoneAttachment3D and not child.find_children("Wings*", "", true, false).size() > 0:
				outfit += _tris(child)
		print("tris %s %s outfit %d weapon %d" % [args[1], tier, outfit, arms])
		for spec in clips:
			var clip := spec.get_slice(":", 0)
			hero.busy_until = 0
			hero.play(clip, 0.0)
			hero.anim.play(clip, 0.0)
			hero.anim.seek(float(spec.get_slice(":", 1)), true)
			hero.anim.pause()
			await get_tree().process_frame
			await get_tree().process_frame
			for yaw in yaws:
				var close := args[8].contains("close")
				var mid := Vector3(0, 1.62 if close else (1.75 if args[8].contains("wide") else 1.25), 0)
				var a := deg_to_rad(float(yaw))
				var dir := Vector3(sin(a), 0.16, cos(a))
				cam.position = mid + dir * (3.6 if close else (12.6 if args[8].contains("wide") else (9.5 if args[8].contains("far") else 5.6)))
				cam.look_at(mid)
				sun.rotation_degrees = Vector3(-35, float(yaw) + 25, 0)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				shots.append(img)
		hero.queue_free()
		await get_tree().process_frame
	var cols := yaws.size() * clips.size()
	if cols == 2 and shots.size() > 2:
		cols = 4
	var sheet := Image.create(tile * cols, tile * ceili(shots.size() / float(cols)), false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, shots[i].get_size()), Vector2i((i % cols) * tile, (i / cols) * tile))
	sheet.save_jpg(args[0], 0.88)
	get_tree().quit()
