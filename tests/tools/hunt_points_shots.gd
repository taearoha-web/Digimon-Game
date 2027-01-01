extends Node
## Pictures of the hunt points' exchange (HuntPointsView) as a phone held sideways shows it:
## its own screen on maps of every kind, and the game menu's tab.
##   xvfb-run -a -s "-screen 0 1600x737x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/hunt_points_shots.tscn -- <out_dir> [width height]

var out_dir := "user://"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	WorldPlayers.persist = false
	Game.set_process(false)
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: out_dir = args[0]
	if args.size() > 2: get_window().size = Vector2i(int(args[1]), int(args[2]))
	Game.rng.seed = 5
	Game.new_profile(&"mage", "ผู้กล้า", FaceKit.default_look())
	Game.profile.level = 100
	Game.paragon().level = 500
	Game.profile.hunt = {"meadow": 31, "dark_forest": 64, "swamp": 420, "sky_citadel": 1240, "lotus_sanctum": 1480, "drowned_abyss": 760,
		"sky_dragon_isle": 14250, "heaven_realm": 9120, "underworld": 2475}
	add_child(UIUtil.sky_background())
	var view := HuntPointsView.new()
	add_child(view)
	for zone in [&"meadow", &"swamp", &"sky_citadel", &"lotus_sanctum", &"sky_dragon_isle", &"heaven_realm", &"underworld"]:
		view.open(zone)
		await _shoot("hunt_%s" % zone)
	HuntPointsView._picks["underworld/star500"] = "wings"
	view._refresh()
	await get_tree().process_frame
	await get_tree().process_frame
	view._scroll.scroll_vertical = 300
	await _shoot("hunt_underworld_low")
	view._scroll.scroll_vertical = 0
	(view.find_child("HuntBuy_jewelry", true, false) as Button).pressed.emit()
	await _shoot("hunt_ask")
	view.close_screen()
	view.queue_free()
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"points")
	HuntPointsView.shown = &"sky_dragon_isle"
	menu._rebuild()
	await _shoot("hunt_menu")
	get_tree().quit()


func _shoot(shot_name: String) -> void:
	for i in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir.path_join(shot_name + ".png"))
	print("shot ", shot_name)
