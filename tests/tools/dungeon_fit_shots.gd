extends Node
## Pictures of the dungeons' keepers' screens at a stage (raid, dragon tomb and its shop,
## tower) and of the town's corner where the wave arena's keeper stood.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/dungeon_fit_shots.tscn -- <out_dir> [screens|town]
var out_dir := "user://shots"
var main: Node


func _shot(name: String) -> void:
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	var path := "%s/%s.png" % [out_dir, name]
	get_viewport().get_texture().get_image().save_png(path)
	print("SHOT ", path)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	var what := args[1] if args.size() > 1 else ""
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1280, 720)
	WorldPresence.clock_offset = float(MapPlan.OPEN_UNIX) + 86400.0 - WorldPlayers.now()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	Game.new_profile(&"warrior", "ทดสอบ")
	Game.profile.level = 100
	Game.profile.adv = JobData.adv_for_level(100)
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	Game.playing = true
	await main.go(&"town", true)
	await get_tree().create_timer(3.0).timeout
	if what != "screens":
		var rig: Node = main.zone.camera_rig
		for spot in [["corner", 47.0, 0.0, -PI * 0.75], ["podium", 57.0, 5.5, -PI * 0.75], ["keeper", 58.0, -4.0, -PI * 0.75]]:
			main.zone.hero.global_position = Vector3(spot[1] + spot[2], 0.5, spot[1] - spot[2]) * Vector3(sqrt(0.5), 1, sqrt(0.5))
			rig.set_yaw_behind(spot[3])
			rig.snap_to_target()
			await get_tree().create_timer(2.5).timeout
			await _shot("town_" + String(spot[0]))
	if what != "town":
		Game.profile.inv.append(ItemData.jewel(DungeonData.SCALE, 42))
		Game.tower()["best"] = 42
		Game.tower()["shards"] = 380
		for s in [[60, 0], [100, 120], [100, 260], [100, 500]]:
			Game.profile.level = s[0]
			Game.paragon()["level"] = s[1]
			main.raid_screen.open_lobby()
			await _shot("raid_%d" % s[1])
			main.raid_screen.close_screen()
			if s[0] < 100:
				continue
			for tab in ["lobby", "shop"]:
				main.dungeon_screen.open_lobby(tab)
				await _shot("tomb_%s_%d" % [tab, s[1]])
				main.dungeon_screen.close_screen()
			main.tower_screen.open_lobby()
			await _shot("tower_%d" % s[1])
			main.tower_screen.close_screen()
	get_tree().quit()
