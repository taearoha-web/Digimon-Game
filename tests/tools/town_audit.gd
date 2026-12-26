extends Node
## What the village costs: how long it takes to build, the memory of its meshes, and the
## draws and triangles seen from the plaza, along every street and from every district, the
## follow camera turned four ways at each, at a phone's quality with nobody else about.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/town_audit.tscn -- [quality] [day]
## `day`: days after the world's opening (40: no festival, 1: the Christmas snow).


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	GameSettings.load_settings()
	GameSettings.quality = int(args[0]) if args.size() > 0 else 1
	var day := float(args[1]) if args.size() > 1 else 40.0
	WorldPlayers.persist = false
	WorldPresence.enabled = false
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + day * 86400.0 - WorldPlayers.now()
	get_window().size = Vector2i(1280, 590)
	Game.new_profile(&"warrior", "Audit", FaceKit.default_look())
	Game.current_zone = &"town"
	await get_tree().create_timer(0.3).timeout
	var before := _info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)
	var tex := _info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)
	var t0 := Time.get_ticks_msec()
	var zone := Zone.new()
	zone.zone_id = &"town"
	add_child(zone)
	await get_tree().process_frame
	var build := Time.get_ticks_msec() - t0
	for i in 60:
		await get_tree().process_frame
	print("AUDIT build %d ms, buffers %.1f MB, textures %.1f MB, nodes %d, static memory %.0f MB" % [build,
		(_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) - before) / 1048576.0, (_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) - tex) / 1048576.0,
		zone.find_children("*", "", true, false).size(), OS.get_static_memory_usage() / 1048576.0])
	var spots := {"start": Vector3(0, 0.3, 19)}
	for d in TownPlan.DISTRICTS:
		spots[String(d.id)] = Vector3(d.center.x, 0.3, d.center.y)
	var worst := [0, 0]
	var sums := [0.0, 0.0, 0]
	for id in spots:
		var most := [0, 0]
		for k in 4:
			zone.hero.global_position = spots[id]
			zone.camera_rig.set_yaw_behind(k * PI * 0.5)
			zone.camera_rig.snap_to_target()
			for i in 5:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var draws := _info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			var tris := _info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			most = [maxi(most[0], draws), maxi(most[1], tris)]
			sums = [sums[0] + draws, sums[1] + tris, sums[2] + 1]
		worst = [maxi(worst[0], most[0]), maxi(worst[1], most[1])]
		print("AUDIT %-10s most draws %4d  most triangles %6d k" % [id, most[0], most[1] / 1000])
	print("AUDIT worst draws %d, worst triangles %d k; mean draws %d, mean triangles %d k" % [worst[0], worst[1] / 1000, int(sums[0] / sums[2]), int(sums[1] / sums[2] / 1000.0)])
	get_tree().quit()


func _info(what: int) -> int:
	return int(RenderingServer.get_rendering_info(what))
