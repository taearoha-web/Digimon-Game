extends Node
## Look and cost of any map, for decorating it: the same views of every zone, at a chosen
## quality, with the HUD and the monsters hidden, and what each view costs to draw.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --audio-driver Dummy --path . \
##     res://tests/tools/map_shots.tscn -- OUT_DIR QUALITY zone[,zone...] [view,view...]
##   zone "list" prints every zone id. Views: over (high overview), start, camp, camp2, boss,
##   mid, edge (the game's own camera), far (eye height, looking across). A view may also be
##   written x:z:yaw (degrees; the hero stands there and the game camera looks that way), or
##   x:y:z:tx:ty:tz for a free camera at the first point looking at the second.
##   Stages: arena tower pvp raid dragon_tomb shadow_throne celestial_trial maze_war.
const VIEWS := ["over", "far", "start", "camp", "camp2", "boss", "mid", "edge"]
var main: Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	ZoneData.ensure()
	if args.size() < 3 or args[2] == "list":
		print("ZONES ", ZoneData.ZONES.keys())
		get_tree().quit()
		return
	DirAccess.make_dir_recursive_absolute(args[0])
	InputSetup.ensure_defaults()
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
	var views: PackedStringArray = args[3].split(",") if args.size() > 3 else PackedStringArray(VIEWS)
	for id in args[2].split(","):
		# A guild's hall opens to its own members only.
		if GuildHallData.is_hall(StringName(id)):
			Game.profile.flags[Game.GUILD_FLAG] = GuildHallData.guild_of(StringName(id))
		var t := Time.get_ticks_msec()
		await main.go(StringName(id), true, true)
		if main.zone == null or String(main.zone.zone_id) != id:
			print("SKIP ", id, " (the game did not open it)")
			continue
		var built := Time.get_ticks_msec() - t
		await get_tree().create_timer(1.0).timeout
		await _shoot(args[0], id, views, built)
	get_tree().quit()


func _shoot(out: String, id: String, views: PackedStringArray, built: int) -> void:
	var zone = main.zone
	var hero = zone.hero
	hero._invulnerable_until = Time.get_ticks_msec() + 6000000
	var radius: float = zone.field_radius
	var camps: Array = zone.data.get("camps", [])
	var spawn: Vector3 = hero.global_position
	var free := Camera3D.new()
	free.fov = 60.0
	free.far = 900.0
	zone.add_child(free)
	var line := "MAP %s q%d build=%dms nodes=%d" % [id, GameSettings.quality, built, zone.find_children("*", "", true, false).size()]
	for view in views:
		for node in get_tree().get_nodes_in_group("mobs"):
			node.visible = false
		for layer in get_tree().root.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		var at := spawn
		var yaw := 0.0
		var rig_view := true
		match view:
			"over":
				rig_view = false
				free.global_position = Vector3(0, radius * 0.95, radius * 1.45)
				free.look_at(Vector3(0, 0, -radius * 0.08), Vector3.UP)
			"far":
				rig_view = false
				free.global_position = spawn + Vector3(-2, 4.5, 0)
				free.look_at(Vector3(0, 5.0, 0) if spawn.length() > 5.0 else Vector3(0, 5, -40), Vector3.UP)
			"start": pass
			"camp", "camp2":
				var i := 0 if view == "camp" else 3
				if camps.size() <= i: continue
				at = Vector3(camps[i].pos.x, 0.3, camps[i].pos.y)
			"boss":
				if not zone.data.has("boss"): continue
				at = zone._boss_spot + Vector3(0, 0.3, 5)
			"mid": at = Vector3(0, 0.3, 0)
			"edge":
				at = Vector3(radius * 0.72, 0.3, -radius * 0.3)
				yaw = 60.0
			_:
				var bits := view.split(":")
				if bits.size() == 6:
					rig_view = false
					free.global_position = Vector3(float(bits[0]), float(bits[1]), float(bits[2]))
					free.look_at(Vector3(float(bits[3]), float(bits[4]), float(bits[5])), Vector3.UP)
				else:
					at = Vector3(float(bits[0]), 0.3, float(bits[1]))
					yaw = float(bits[2]) if bits.size() > 2 else 0.0
		if rig_view:
			hero.global_position = at
			var rig = zone.camera_rig
			rig.yaw = deg_to_rad(yaw)
			rig._apply_rotation()
			rig.snap_to_target()
			for cam in rig.find_children("*", "Camera3D", true, false):
				cam.make_current()
		else:
			free.make_current()
		await get_tree().create_timer(0.45).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%s_q%d_%s.jpg" % [out, id, GameSettings.quality, view.replace(":", "_")], 0.9)
		line += " | %s draws=%d tris=%dk" % [view, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)) / 1000]
	print(line)
