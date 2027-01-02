extends "res://tests/tools/gear_ladder.gd"
## The Chatur suits as worn, a row a hero: him, then her. Paint is read straight from
## assets/textures/suits/ (no import needed between tries).
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/suit_sheet.tscn -- OUT.png classes [views] [m|f|mf] [px] [opts]
## views: front face back side field headside, each "view" or "view@Clip:second" (Running_A:0.2);
## opts (joined by +): wings, aura, bare (no weapon), body1..3 (another body), tier=heaven (the ★500 set),
## no=armor (or boots ...: a slot left empty), costume=ID, imported (the paint as the game has it)
const VIEWS := {"front": [25.0, 7.0, 1.28, 6.2], "straight": [0.0, 4.0, 1.28, 6.2], "face": [20.0, 4.0, 1.85, 3.6], "back": [180.0, 10.0, 1.28, 6.2], "field": [180.0, 47.0, 1.2, 6.9],
	"side": [90.0, 6.0, 1.28, 6.2], "headside": [90.0, 6.0, 1.9, 3.6], "headback": [180.0, 12.0, 1.9, 3.6], "chest": [15.0, 5.0, 1.15, 3.4], "feet": [30.0, 14.0, 0.45, 3.0], "wide": [20.0, 8.0, 1.5, 9.0], "arm": [-35.0, 6.0, 1.4, 7.5]}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	while args.size() < 6:
		args.append("")
	var classes: PackedStringArray = PackedStringArray(ChaturGear.THEMES.keys()) if args[1] in ["", "all"] else args[1].split(",")
	var views := (args[2] if args[2] != "" else "front,side,back,face").split(",")
	var sexes: Array = {"m": [0], "f": [1]}.get(args[3], [0, 1])
	var px := int(args[4]) if args[4] != "" else 380
	var opts := args[5].split("+")
	var tier := "chatur"
	var body := 0
	for o in opts:
		if o.begins_with("tier="):
			tier = o.trim_prefix("tier=")
		if o.begins_with("body"):
			body = int(o.trim_prefix("body"))
	for cls in classes:
		for g in ["m", "f"]:
			var path := ProjectSettings.globalize_path(ClassSuit.PAINT % [cls, g])
			if FileAccess.file_exists(path) and not "imported" in opts:
				var img := Image.load_from_file(path)
				img.generate_mipmaps()
				ClassSuit.fitting["%s_%s" % [cls, g]] = ImageTexture.create_from_image(img)
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = Vector2i(px, px) * 2
	get_window().content_scale_size = Vector2i(px, px) * 2
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("b9cfe4")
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
	for cls in classes:
		for sex: int in sexes:
			var hero := HeroVisual.new()
			add_child(hero)
			var look: Dictionary = FaceKit.default_look().duplicate()
			look["gender"] = sex
			look["body"] = body
			var worn := gear(cls, tier)
			if not "wings" in opts:
				worn.erase("wings")
			for o in opts:
				if o.begins_with("no="):
					worn.erase(o.trim_prefix("no="))
				if o.begins_with("costume="):
					hero.costume = o.trim_prefix("costume=")
			hero.setup(StringName(cls), "", not "bare" in opts, worn, look)
			await get_tree().create_timer(0.3).timeout
			if not "aura" in opts:
				for node in hero.find_children("*", "CPUParticles3D", true, false):
					(node as Node3D).visible = false
				if is_instance_valid(hero._set_aura):
					hero._set_aura.visible = false
				for c in hero._circles:
					c.visible = false
				for c in ["ChaturAura", "RuneChamberPips"]:
					if hero.has_node(c):
						(hero.get_node(c) as Node3D).visible = false
			for view in views:
				var clip := view.get_slice("@", 1) if view.contains("@") else "Idle:0.3"
				var v: Array = VIEWS[view.get_slice("@", 0)]
				hero.busy_until = 0
				hero.play(clip.get_slice(":", 0), 0.0)
				hero.anim.play(clip.get_slice(":", 0), 0.0)
				hero.anim.seek(float(clip.get_slice(":", 1)), true)
				hero.anim.pause()
				var mid := Vector3(0, v[2], 0)
				var yaw := deg_to_rad(v[0])
				var tilt := deg_to_rad(v[1])
				cam.position = mid + Vector3(sin(yaw) * cos(tilt), sin(tilt), cos(yaw) * cos(tilt)) * float(v[3])
				cam.look_at(mid)
				sun.rotation_degrees = Vector3(-35, float(v[0]) + 25, 0)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				img.resize(px, px, Image.INTERPOLATE_LANCZOS)
				shots.append(img)
			var tris := 0
			var draws := 0
			for mi: MeshInstance3D in hero.find_children("*", "MeshInstance3D", true, false):
				if mi.mesh != null and mi.skin == null and mi.is_visible_in_tree() and mi.get_path().get_concatenated_names().contains("Suit"):
					for s in mi.mesh.get_surface_count():
						draws += 1
						var a: Array = mi.mesh.surface_get_arrays(s)
						tris += (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] != null else a[Mesh.ARRAY_VERTEX].size()) / 3
			print("SUIT %s %s pieces: draws %d tris %d" % [cls, "girl" if sex == 1 else "boy", draws, tris])
			hero.queue_free()
			await get_tree().process_frame
	var cols := views.size()
	var sheet := Image.create(px * cols, px * ceili(shots.size() / float(cols)), false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, shots[i].get_size()), Vector2i((i % cols) * px, (i / cols) * px))
	sheet.save_png(args[0])
	get_tree().quit()
