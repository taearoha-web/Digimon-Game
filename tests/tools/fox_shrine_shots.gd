extends Node
## The fox's shrine (FoxShrineArt) asleep and awake, from the game camera and from free ones,
## and what each view costs. The HUD, the hero's marks and the monsters are hidden.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --audio-driver Dummy --path . \
##     res://tests/tools/fox_shrine_shots.tscn -- OUT_DIR QUALITY [view,view...]
##   A view: NAME=STATE:x:z:yaw[:pitch[:distance]] (the hero stands there, the game camera
##   looks that way) or NAME=STATE:x:y:z:tx:ty:tz (free camera). STATE: a number 0 (asleep)
##   .. 1 (awake), or "wake" / "sleep": photographed every 0.25 s through the change.
const VIEWS := ["arrive=0:0:46:0:-8", "arrive_red=1:0:46:0:-8", "court=0:0:12:0", "court_red=1:0:12:0", "tilt=0:0:20:0:0", "tilt_red=1:0:20:0:0"]
var main: Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(args[0])
	InputSetup.ensure_defaults()
	ZoneData.ensure()
	GameSettings.quality = int(args[1])
	WorldPresence.enabled = false
	get_window().size = Vector2i(1280, 720)
	get_window().content_scale_size = Vector2i(1280, 720)
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	Game.new_profile(&"warrior", "แมพ", FaceKit.default_look())
	main.title_screen.queue_free()
	main.title_screen = null
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.paragon()["level"] = 600
	await main.go(FoxShrineData.ID, true, true)
	await get_tree().create_timer(1.0).timeout
	var zone: Zone = main.zone
	zone.hero._invulnerable_until = Time.get_ticks_msec() + 6000000
	if FoxRaid.of(zone) != null:
		FoxRaid.of(zone).process_mode = Node.PROCESS_MODE_DISABLED
	var free := Camera3D.new()
	free.fov = 55.0
	free.far = 600.0
	zone.add_child(free)
	for view in (args[2].split(",") if args.size() > 2 else PackedStringArray(VIEWS)):
		var name := view.get_slice("=", 0)
		var bits := view.get_slice("=", 1).split(":")
		for node in get_tree().get_nodes_in_group("mobs"):
			node.visible = false
		for layer in get_tree().root.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		if bits.size() == 7:
			free.global_position = Vector3(float(bits[1]), float(bits[2]), float(bits[3]))
			free.look_at(Vector3(float(bits[4]), float(bits[5]), float(bits[6])), Vector3.UP)
			free.make_current()
		else:
			zone.hero.global_position = Vector3(float(bits[1]), 0.3, float(bits[2]))
			var rig := zone.camera_rig
			rig.yaw = deg_to_rad(float(bits[3]))
			rig.pitch_degrees = float(bits[4]) if bits.size() > 4 else float((FoxShrineData.zone().camera as Dictionary).pitch_degrees)
			if bits.size() > 5:
				rig._target_distance = float(bits[5])
				rig._arm.spring_length = float(bits[5])
			rig._apply_rotation()
			rig.snap_to_target()
			rig.camera.make_current()
		if bits[0] in ["wake", "sleep"]:
			FoxShrineArt.set_awake(zone, bits[0] == "sleep", true)
			await get_tree().create_timer(0.3).timeout
			FoxShrineArt.set_awake(zone, bits[0] == "wake")
			for i in 8:
				await _shot("%s/%s_%d.jpg" % [args[0], name, i])
				await get_tree().create_timer(0.2).timeout
			continue
		FoxShrineArt._wake_step(float(bits[0]), zone.get_node("FoxShrineArt"))
		await get_tree().create_timer(0.4).timeout
		await _shot("%s/%s_q%d.jpg" % [args[0], name, GameSettings.quality])
		print("SHRINE %s draws=%d tris=%dk" % [name, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)) / 1000])
	get_tree().quit()


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(path, 0.9)
