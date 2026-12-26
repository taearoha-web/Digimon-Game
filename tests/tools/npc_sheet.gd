extends Node3D
## The villagers as they stand in the town (characters/npc/<role>.gd), a row each: front,
## three quarters, side, back, and the head from near.
##   xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --path . res://tests/tools/npc_sheet.tscn -- OUT.png role[,role]|all [front]
## "front": only the front, eight a row (a line-up beside a player's hero).
const CELL := Vector2i(400, 460)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = CELL
	get_window().content_scale_size = CELL
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("bfdcee")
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
	var ids: Array = []
	if args[1] == "all":
		for f in DirAccess.get_files_at("res://characters/npc"):
			if f.ends_with(".gd"):
				ids.append(f.get_basename())
	else:
		ids = Array(args[1].split(","))
	var line_up := args.size() > 2 and args[2] == "front"
	if line_up:
		ids.push_front("")
	var shots: Array[Image] = []
	for id: String in ids:
		var body := HeroVisual.new()
		add_child(body)
		if id == "":
			body.setup(&"warrior", "", true, {}, {"gender": 0, "body": 0, "style": 0})
		else:
			Npc.dress(body, id)
		await get_tree().create_timer(0.4).timeout
		var draws := body.find_children("*", "MeshInstance3D", true, false).size()
		var top := body.head_top()
		print("NPC %s: %d meshes, %.2f m tall" % [id, draws, top])
		for view in ([[10.0, false]] if line_up else [[0.0, false], [35.0, false], [90.0, false], [180.0, false], [18.0, true]]):
			var yaw := deg_to_rad(float(view[0]))
			var mid := Vector3(0, (top - 0.55) if view[1] else 1.25, 0)
			cam.position = mid + Vector3(sin(yaw), 0.12, cos(yaw)) * (2.9 if view[1] else 6.4)
			cam.look_at(mid)
			sun.rotation_degrees = Vector3(-35, rad_to_deg(yaw) + 25, 0)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
		body.queue_free()
		await get_tree().process_frame
	var cols := 8 if line_up else 5
	var sheet := Image.create(CELL.x * mini(cols, shots.size()), CELL.y * int(ceil(shots.size() / float(cols))), false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, shots[i].get_size()), Vector2i((i % cols) * CELL.x, (i / cols) * CELL.y))
	sheet.save_png(args[0])
	print("SHEET ", args[0])
	get_tree().quit()
