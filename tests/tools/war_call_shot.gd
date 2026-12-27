extends Node
## Screenshots of the guild war's 10-minute call in town: the HUD countdown and the AI
## players gathering by guild at the commander (ผู้บัญชาการสงครามกิลด์).
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/war_call_shot.tscn -- <out_dir>
var main: Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir := args[0] if args.size() > 0 else "user://shots"
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1280, 720)
	var at := GuildLeague.slot_start(WorldEvents.day_of(float(WorldPlayers.START_UNIX) + 20.0 * 86400.0), 1)
	WorldPresence.clock_offset = float(at) - 420.0 - WorldPlayers.now()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	Game.new_profile(&"warrior", "ทดสอบ")
	Game.profile["level"] = 100
	Game.profile.adv = 4
	Game.fill_loadout()
	Game.join_guild(WorldPlayers.ALPHA)
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	Game.playing = true
	await main.go(&"town", true)
	var hero: Hero = main.zone.hero
	var commander := TownGuide.place("guildwar")
	var npc: Vector3 = commander.at
	# Off to the side of the crowd, looking at it.
	main.zone.jump_to(npc.lerp(TownPlan.RING, 0.55) + Vector3(6, 0, -6), npc)
	hero.set_target(null)
	await get_tree().create_timer(6.0).timeout
	var gathered := 0
	for n in get_tree().get_nodes_in_group(&"world_players"):
		if n is Node3D and (n as Node3D).global_position.distance_to(npc) < 40.0:
			gathered += 1
	print("SHOT gathered near commander: ", gathered, " call: ", GuildLeague.call_text(WorldPresence.clock()))
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/war_call_town.png" % out_dir)
	get_tree().quit()
