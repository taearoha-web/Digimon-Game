extends "res://tests/tools/gear_ladder.gd"
## Every class in one tier's full set on one sheet, each from the front and from behind at the
## town camera's tilt (12 down) and the field camera's (47 down).
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/chatur_sheet.tscn -- OUT.png [classes|all] [tier[,tier]] [view,...] [clip:second] [gender] [body] [tile px] [columns] [nowings] [probe]
## probe prints each class's helm: its height over the brow, and the outfit's draws and triangles.
const VIEWS := {"front": [30.0, 9.0, 1.4, 6.9], "face": [20.0, 4.0, 1.9, 4.3], "back": [180.0, 12.0, 1.45, 6.9], "field": [180.0, 47.0, 1.2, 6.9],
	"side": [90.0, 6.0, 1.45, 6.9], "headback": [180.0, 12.0, 1.9, 4.3], "headfield": [180.0, 47.0, 1.8, 4.3], "headside": [90.0, 6.0, 1.9, 4.3]}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	while args.size() < 11:
		args.append("")
	var classes: PackedStringArray = PackedStringArray(ChaturGear.THEMES.keys()) if args[1] in ["", "all"] else args[1].split(",")
	var tiers := (args[2] if args[2] != "" else "chatur").split(",")
	var views := (args[3] if args[3] != "" else "front,back,field").split(",")
	var clip := args[4] if args[4] != "" else "Idle:0.3"
	var px := int(args[7]) if args[7] != "" else 340
	var tile := Vector2i(px, roundi(px * 1.06))
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = tile * 2  # (drawn at twice the size and shrunk: smooth edges)
	get_window().content_scale_size = tile * 2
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
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("9fcf8c"))
	add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	var label := Label.new()
	label.position = Vector2(16, 4)
	label.add_theme_font_override("font", load("res://assets/fonts/Mitr-Medium.ttf"))
	label.add_theme_font_size_override("font_size", 44)
	label.add_theme_color_override("font_outline_color", Color("2a2030"))
	label.add_theme_constant_override("outline_size", 14)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(label)
	var shots: Array[Image] = []
	for cls in classes:
		for tier in tiers:
			var hero := HeroVisual.new()
			add_child(hero)
			var look: Dictionary = FaceKit.default_look().duplicate()
			look["gender"] = int(args[5]) if args[5] != "" else (1 if cls in ["priest", "summoner", "lunar", "parasol", "bard"] else 0)
			look["body"] = int(args[6])
			var worn := gear(cls, tier)
			if args[9] == "nowings":
				worn.erase("wings")
			hero.setup(StringName(cls), "", true, worn, look)
			await get_tree().create_timer(0.35).timeout
			hero.busy_until = 0
			hero.play(clip.get_slice(":", 0), 0.0)
			hero.anim.play(clip.get_slice(":", 0), 0.0)
			hero.anim.seek(float(clip.get_slice(":", 1)), true)
			hero.anim.pause()
			if args[10] == "probe":
				_probe(hero, cls, tier)
			for view in views:
				var v: Array = VIEWS[view]
				var mid := Vector3(0, v[2], 0)
				var yaw := deg_to_rad(v[0])
				var tilt := deg_to_rad(v[1])
				cam.position = mid + Vector3(sin(yaw) * cos(tilt), sin(tilt), cos(yaw) * cos(tilt)) * float(v[3])
				cam.look_at(mid)
				sun.rotation_degrees = Vector3(-35, float(v[0]) + 25, 0)
				label.text = "%s%s" % [String(ClassData.get_class_data(StringName(cls)).name), "  " + NAMES[tier] if tiers.size() > 1 else ""] if view == views[0] else ""
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				img.resize(tile.x, tile.y, Image.INTERPOLATE_LANCZOS)
				shots.append(img)
			hero.queue_free()
			await get_tree().process_frame
	var cols := int(args[8]) if args[8] != "" else views.size() * tiers.size() * (3 if classes.size() > 3 else 1)
	var sheet := Image.create(tile.x * cols, tile.y * ceili(shots.size() / float(cols)), false, Image.FORMAT_RGB8)
	sheet.fill(Color("8fb0cf"))
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, shots[i].get_size()), Vector2i((i % cols) * tile.x, (i / cols) * tile.y))
	if args[0].ends_with(".png"):
		sheet.save_png(args[0])
	else:
		sheet.save_jpg(args[0], 0.9)
	get_tree().quit()


func _probe(hero: HeroVisual, cls: String, tier: String) -> void:
	var count := [0, 0, 0, 0]
	for mi: MeshInstance3D in hero.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var wing := false
		var up: Node = mi
		while up != hero and up != null:
			wing = wing or String(up.name).begins_with("Wings")
			up = up.get_parent()
		for s in mi.mesh.get_surface_count():
			var a: Array = mi.mesh.surface_get_arrays(s)
			var n: int = (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] != null else a[Mesh.ARRAY_VERTEX].size()) / 3
			count[2 if wing else 0] += 1
			count[3 if wing else 1] += n
	# The helm alone, in the head bone's frame.
	var box := AABB()
	var first := true
	var b := StarGearArt._builder()
	var art := ChaturGearArt.armor_piece("helm", cls) if tier == "chatur" else Star500GearArt.armor_piece("helm", cls)
	for mi: MeshInstance3D in art.find_children("*", "MeshInstance3D", true, false):
		var at := Transform3D.IDENTITY
		var up: Node = mi
		while up != art:
			at = (up as Node3D).transform * at
			up = up.get_parent()
		var own := at * mi.mesh.get_aabb()
		box = own if first else box.merge(own)
		first = false
	art.free()
	print("PROBE %s %s helm top %.3f low %.3f wide %.3f deep %.3f  body draws %d tris %d  wings draws %d tris %d" % [cls, tier, box.end.y, box.position.y, box.size.x, box.size.z, count[0], count[1], count[2], count[3]])
