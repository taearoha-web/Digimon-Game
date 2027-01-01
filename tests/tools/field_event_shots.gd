extends Node
## The field events (FieldEvents) in the real game: Main, the HUD and its minimap, the zone.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --audio-driver Dummy --path . \
##     res://tests/tools/field_event_shots.tscn -- OUT_DIR ZONE KIND [HOUR]
## (Headless it only measures the frames.) KIND: chest, horde, leader. HOUR: the time of day (12 by default). Writes
## ZONE_KIND.jpg (the game's camera), _near.jpg (close, no HUD), _map.jpg (the minimap twice
## as large), prints what a frame costs at the place before and with the event, and, for a chest, _open1.jpg and _open2.jpg as it opens; prints the draw calls.
var main: Node
var out := ""


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


## The time, draw calls and nodes of a frame here, the middle of 300 of them (headless the
## time is the CPU's work alone).
func _cost(label: String) -> void:
	var cpu: Array[float] = []
	var draws: Array[float] = []
	OS.low_processor_usage_mode_sleep_usec = 0
	var last := Time.get_ticks_usec()
	for i in 300 if DisplayServer.get_name() == "headless" else 40:
		await get_tree().process_frame
		var at := Time.get_ticks_usec()
		cpu.append(float(at - last) / 1000.0)
		last = at
		draws.append(float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)))
	cpu.sort()
	draws.sort()
	var alive := get_tree().get_nodes_in_group("mobs").size()
	print("SHOT cost %s: %.1f ms (a slow one %.1f), %d draws, %d nodes, %d monsters" % [label, cpu[cpu.size() / 2], cpu[cpu.size() * 9 / 10], int(draws[draws.size() / 2]), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), alive])


func _shot(file: String, view := Rect2i()) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if view.size.x > 0:
		img = img.get_region(view)
		img.resize(view.size.x * 2, view.size.y * 2, Image.INTERPOLATE_LANCZOS)
	img.save_jpg(out.path_join(file + ".jpg"), 0.9)
	print("SHOT %s draws %d" % [file, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	var id := StringName(args[1])
	var kind := args[2]
	DirAccess.make_dir_recursive_absolute(out)
	GameSettings.quality = 1
	MemoryGuard.phone_override = 1
	WorldPresence.enabled = true
	WorldPlayers.persist = false
	var e := {}
	var t := float(MapPlan.OPEN_UNIX) + 86400.0
	for i in 12:
		e = FieldEvents.next(id, t)
		if String(e.kind) == kind:
			break
		t = float(e.start)
	WorldPresence.clock_offset = float(e.start) - 600.0 - WorldPlayers.now()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await _wait(0.5)
	Game.new_profile(&"warrior", "ทดสอบ")
	var star := int(ZoneData.get_zone(id).get("star", 0))
	Game.profile["level"] = 100
	Game.profile["adv"] = 4
	Game.paragon().level = maxi(star, 50)
	Game.profile.flags[Tutorial.FLAG] = Tutorial.DONE
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for slot in ItemData.SLOTS:
		Game.profile.equip[slot] = StarProgression.item(&"warrior", clampi(star, 50, 300), slot, rng)
	Game.profile.hp = Game.stats_now().max_hp
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	Game.playing = true
	GameSettings.apply_live(get_tree())
	await main.go(id, true)
	await _wait(1.0)
	var zone: Zone = main.zone
	var hero: Hero = zone.hero
	hero._invulnerable_until = Time.get_ticks_msec() + 3600000
	var target := Vector3(e.spot.x, 0, e.spot.y)
	hero.global_position = target + Vector3(0, 0.3, 9.0 if kind != "chest" else 7.0)
	zone.camera_rig.yaw = 0.0
	zone.camera_rig.snap_to_target()
	await _wait(3.0)
	await _cost("before")
	# (The event begins once the map stands: building it takes minutes on a slow machine.)
	WorldPresence.clock_offset = float(e.start) + 2.0 - WorldPlayers.now()
	await _wait(2.5)
	var node := FieldEvents.of(zone)
	if DisplayServer.get_name() != "headless":
		await _shot("%s_%s_far" % [id, kind])
	await _wait(3.0)
	await _cost("with %s" % kind)
	if DisplayServer.get_name() == "headless":
		get_tree().quit()
		return
	if kind == "leader" and not node.mobs.is_empty():
		target = node.mobs[0].global_position
	hero.global_position = target + Vector3(0, 0.3, 9.0 if kind != "chest" else 7.0)
	zone.camera_rig.yaw = 0.0
	zone.camera_rig.snap_to_target()
	await _wait(2.2)
	if kind == "leader" and not node.mobs.is_empty():
		node.mobs[0].provoke(false)
		await _wait(1.3)
	await _shot("%s_%s" % [id, kind])
	var mini: Array = main.hud.find_children("*", "Minimap", true, false)
	if not mini.is_empty():
		var r: Rect2 = (mini[0] as Control).get_global_rect()
		var k := float(get_viewport().get_texture().get_width()) / get_viewport().get_visible_rect().size.x
		await _shot("%s_%s_map" % [id, kind], Rect2i(Vector2i(r.position * k), Vector2i(r.size * k)))
	main.hud.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	if kind == "leader" and not node.mobs.is_empty():
		target = node.mobs[0].global_position
	var back := node.chest.basis.z if node.chest != null else Vector3(0.3, 0, 1).normalized()
	var far := {"chest": 4.2, "horde": 14.0, "leader": 7.5}[kind] as float
	var high := {"chest": 2.3, "horde": 6.0, "leader": 3.2}[kind] as float
	cam.global_position = target + back.rotated(Vector3.UP, 0.45) * far + Vector3(0, high, 0)
	cam.look_at(target + Vector3(0, {"chest": 0.7, "horde": 1.5, "leader": 1.9}[kind], 0))
	cam.fov = 45.0
	cam.make_current()
	await _wait(0.3)
	await _shot("%s_%s_near" % [id, kind])
	if kind == "chest":
		for m in node.mobs.duplicate():
			(m as Mob).take_hit((m as Mob).hp + 1, false, Color.WHITE, hero)
		await _wait(1.6)
		hero.global_position = node.chest.global_position + node.chest.basis.x * 1.9 + Vector3(0, 0.2, 0)
		for i in 60:
			await get_tree().process_frame
			if node.over:
				break
		await _wait(0.35)
		await _shot("%s_%s_open1" % [id, kind])
		await _wait(0.9)
		await _shot("%s_%s_open2" % [id, kind])
	get_tree().quit()
