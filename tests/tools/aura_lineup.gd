extends "res://tests/tools/gear_ladder.gd"
## The enhancement auras of many classes and sets in a real map's light.
##   godot --path . res://tests/tools/aura_lineup.tscn -- OUT_PREFIX class,class tier,tier plus [yaw,yaw] [map]
## Writes OUT_<class>_<tier>_<yaw>.jpg (480 x 480).


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	get_window().size = Vector2i(480, 480)
	GameSettings.quality = 2
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Game.new_profile(&"warrior", "ออร่า")
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	await main.go(StringName(args[5]) if args.size() > 5 else &"meadow", true)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var hero: Node3D = main.zone.hero
	hero.set_physics_process(false)
	hero.visible = false
	var cam := Camera3D.new()
	cam.fov = 40
	main.zone.add_child(cam)
	cam.make_current()
	for cls in args[1].split(","):
		for tier in args[2].split(","):
			var worn := gear(cls, tier)
			for slot in worn:
				if not slot in ["ring", "amulet"]:
					worn[slot]["plus"] = int(args[3])
			var visual := HeroVisual.new()
			main.zone.add_child(visual)
			visual.global_position = hero.global_position
			visual.setup(StringName(cls), "", true, worn, FaceKit.default_look().duplicate())
			await get_tree().create_timer(0.5).timeout
			for yaw in (args[4] if args.size() > 4 else "20").split(","):
				var mid := hero.global_position + Vector3(0, 1.35, 0)
				var a := deg_to_rad(20.0)
				visual.rotation.y = a - deg_to_rad(float(yaw))
				cam.global_position = mid + Vector3(sin(a), 0.16, cos(a)).normalized() * 5.4
				cam.look_at(mid)
				await get_tree().create_timer(0.12).timeout
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				img.save_jpg("%s_%s_%s_%s.jpg" % [args[0], cls, tier, yaw], 0.92)
			visual.queue_free()
			await get_tree().process_frame
	get_tree().quit()
