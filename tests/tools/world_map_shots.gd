extends Node
## Pictures of the warp crystal's world map for a Lv.20 hero and a ★260 one, at the phone's
## canvas and at 1280x720: the page as it opens, other ends of the map, the town's card and
## "ท้าทายพิเศษ".
##   xvfb-run -s "-screen 0 1600x1000x24" godot --rendering-driver opengl3 --path . res://tests/tools/world_map_shots.tscn -- <out_dir> [star]
var out_dir := "user://shots"
var main: Node


func _shot(name: String) -> void:
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, name])
	print("SHOT ", name)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	WorldPresence.enabled = false
	get_window().size = Vector2i(1558, 720)
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	main.title_screen.queue_free()
	main.title_screen = null
	Game.new_profile(ClassData.DEFAULT, "นักเดินทาง", FaceKit.default_look())
	Game.profile.flags[Tutorial.FLAG] = Tutorial.DONE
	Game.playing = true
	main.hud.visible = true
	Game.profile.level = 20
	Game.profile.hp = Game.stats_now().max_hp
	await main.go(&"town", true)
	await get_tree().create_timer(1.0).timeout
	if args.size() > 1 and args[1] == "star":
		await _star()
		get_tree().quit()
		return
	main.warp.open_warp()
	await _shot("lv20_open")
	main.warp.choose(&"volcano")
	main.warp.map.look_at_map(&"volcano")
	await _shot("lv20_locked")
	main.warp.choose(&"town")
	main.warp.map.look_at_map(&"town")
	await _shot("lv20_town")
	main.warp.show_view("trial")
	await _shot("lv20_trial")
	main.warp.close_warp()
	await _star()
	get_tree().quit()


func _star() -> void:
	Game.profile.level = 100
	Game.paragon()["level"] = 260
	Game.profile.hp = Game.stats_now().max_hp
	await main.go(&"lotus_sanctum", true)
	await get_tree().create_timer(1.0).timeout
	for canvas: Vector2i in [Vector2i(1558, 720), Vector2i(1280, 720), Vector2i(1280, 960)]:
		get_window().content_scale_size = canvas
		get_window().size = canvas
		await get_tree().process_frame
		main.warp.open_warp()
		await _shot("star260_open_%dx%d" % [canvas.x, canvas.y])
		main.warp.show_view("trial")
		main.warp._choose_challenge(&"raid")
		await _shot("star260_trial_%dx%d" % [canvas.x, canvas.y])
		main.warp.close_warp()
	get_window().content_scale_size = Vector2i(1558, 720)
	get_window().size = Vector2i(1558, 720)
	main.warp.open_warp()
	main.warp.choose(&"underworld")
	main.warp.map.look_at_map(&"underworld")
	await _shot("star260_end")
	main.warp.choose(&"storm")
	main.warp.map.look_at_map(&"storm")
	await _shot("star260_storm")
	for id: StringName in [&"lotus_sanctum", &"drowned_abyss", &"heaven_realm"]:
		main.warp.choose(id)
		main.warp.map.look_at_map(id)
		await _shot("star260_card_%s" % id)
	main.warp.hunt_shop_requested.emit(&"drowned_abyss")
	await _shot("star260_hunt")
	get_viewport().push_input(_cancel())
	await _shot("star260_hunt_closed")


func _cancel() -> InputEventAction:
	var e := InputEventAction.new()
	e.action = &"ui_cancel"
	e.pressed = true
	return e
