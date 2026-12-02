extends Node
## Screenshot of a guild hall's roster board (GuildHall: GuildWarData.GUILD_SIDE names).
##   xvfb-run ... godot --rendering-driver opengl3 --path . res://tests/tools/hall_board_shot.tscn -- OUT.png
func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.clear_bonus()
	WorldPlayers.persist = false
	GameSettings.load_settings()
	Game.new_profile(&"warrior", "Hall QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.join_guild(WorldPlayers.TITAN)
	var id := GuildHallData.id_of(WorldPlayers.TITAN)
	Game.current_zone = id
	var zone := Zone.new()
	zone.zone_id = id
	add_child(zone)
	if not zone.is_built:
		await zone.built
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 60.0
	cam.position = Vector3(GuildHall.BOARD_X - 5.5, 3.5, -8.0)
	cam.fov = 95.0
	cam.look_at(Vector3(GuildHall.BOARD_X, 3.6, -8.0))
	cam.make_current()
	for i in 30:
		await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	get_viewport().get_texture().get_image().save_png(args[0] if args.size() > 0 else "user://hall.png")
	get_tree().quit()
