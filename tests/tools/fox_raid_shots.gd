extends Node
## Photographs of the nine-tailed fox's fight as the player sees it: the HUD (FoxRaidPanel),
## the warnings and the crowd.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/fox_raid_shots.tscn -- OUT [WIDTH HEIGHT [QUALITY]] [state state …]
## "cam=PITCH,DISTANCE,FOV,HEIGHT" (more than one allowed): every picture again through that view, to
## compare with the map's own; "crowd=N": exactly N world players.
## States: calm, gather, wake, stand, fight, claw, tails, rain, beam, spirits, moon, fallen, rage, down.
const Dps := preload("res://tests/tools/class_dps_probe.gd")
const Probe := preload("res://tests/tools/fox_probe.gd")
const ALL := ["calm", "gather", "wake", "stand", "fight", "claw", "tails", "rain", "beam", "spirits", "moon", "fallen", "rage", "down"]

var main: Node
var out := "user://fox_raid"
var hour := 0.0
## The other views asked for: [pitch, distance, fov, height_offset].
var cams: Array = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var wide := int(args[1]) if args.size() > 2 else 1280
	var high := int(args[2]) if args.size() > 2 else 720
	get_window().size = Vector2i(wide, high)
	var quality := int(args[3]) if args.size() > 3 and args[3].is_valid_int() else 2
	for a in args:
		if a.begins_with("cam="):
			cams.append(Array(a.substr(4).split(",")).map(func(v): return float(v)))
		if a.begins_with("crowd="):
			WorldPresence.fox_crowd = int(a.substr(6))
	var states: Array = Array(args.slice(3)).filter(func(a): return ALL.has(a))
	if states.is_empty():
		states = ALL
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.show_world_players = true
	GameSettings.quality = quality
	WorldPresence.enabled = true
	var w := FoxShrineData.window_at(WorldPlayers.now())
	hour = float(FoxShrineData.window_at(float(w.until) + 1.0).from)
	at(-1800.0 if String(states[0]) == "calm" else -50.0)
	Announcer.ticking = false
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	Game.playing = true
	Dps.build(&"warrior", 100, 500)
	Game.profile.name = "ราชาวานร"
	Game.profile.loadout = Dps.ascended_bar(&"warrior", "single") if Game.is_ascended() else Dps.best_bar(&"warrior", "single")
	Game.profile.hp = 1 << 30
	await main.go(FoxShrineData.ID, true)
	await Probe.floor_under(main.zone)
	# The news a jump of the clock brings (seasons, crowns) must not cover the fight.
	for node in main.find_children("*", "", true, false):
		if node is ToastLayer:
			node.set("visible", false)
	await get_tree().create_timer(1.0).timeout
	for s in states:
		await shoot(String(s))
	get_tree().quit()


func view(rig: ThirdPersonCamera, row: Array) -> void:
	rig.pitch_degrees = row[0]
	rig._target_distance = row[1]
	rig._arm.spring_length = row[1]
	rig.camera.fov = row[2]
	rig.global_position.y += float(row[3]) - rig.height_offset
	rig.height_offset = row[3]
	rig._apply_rotation()


func at(from_hour: float) -> void:
	WorldPresence.clock_offset = hour + from_hour - WorldPlayers.now()


func raid() -> FoxRaid:
	return FoxRaid.of(main.zone)


func shoot(state: String) -> void:
	var zone: Zone = main.zone
	var hero := zone.hero
	var r := raid()
	match state:
		"calm":
			at(-1800.0)
			hero.global_position = Vector3(0, 0.2, 14)
			await get_tree().create_timer(1.5).timeout
		"gather":
			at(-60.0)
			hero.global_position = Vector3(3, 0.2, 14)
			await get_tree().create_timer(3.0).timeout
		"wake":
			at(-1.0)
			hero.global_position = Vector3(2, 0.2, 10)
			await get_tree().create_timer(3.2).timeout
		_:
			if not r.alive() and state != "down":
				at(60.0)
			while not r.alive() and state != "down":
				await get_tree().create_timer(0.3).timeout
			if hero.is_dead():
				await get_tree().create_timer(6.0).timeout
			Game.profile.hp = hero.stats.max_hp
			hero.global_position = FoxShrineArt.BOSS_POS + Vector3(2.0, 0.2, 9.0)
			var fox := r.mob
			match state:
				"fight":
					hero.target = fox
					hero.set_auto(true)
					await get_tree().create_timer(9.0).timeout
				"stand":
					r._drop_casts()
					r._rest = 5.0
					hero.target = fox
					await get_tree().create_timer(2.5).timeout
				"fallen":
					hero.target = fox
					hero.set_auto(true)
					await get_tree().create_timer(3.0).timeout
					hero._invulnerable_until = 0
					hero.stats["dodge"] = 0.0
					hero.take_damage(1.0e12)
					await get_tree().create_timer(1.6).timeout
					await snap("fallen")
					await get_tree().create_timer(4.4).timeout
					await snap("risen")
					return
				"rage":
					fox.hp = int(fox.max_hp * 0.149)
					await get_tree().create_timer(4.0).timeout
				"down":
					if r.alive():
						fox.hp = 1
						await get_tree().create_timer(2.5).timeout
					await get_tree().create_timer(6.0).timeout
				_:
					hero.set_auto(false)
					r._drop_casts()
					var c := r.start(state)
					var lead := float(c.get("lead", 1.5))
					await get_tree().create_timer(lead * 0.75).timeout
					await snap(state + "_warn")
					if state == "moon":
						# A hero who read it: in the nearest circle of light in time.
						var safe: Array = (c.shapes as Array)[0].safe
						safe.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Vector3).distance_to(hero.global_position) < (b[0] as Vector3).distance_to(hero.global_position))
						hero.global_position = Vector3((safe[0][0] as Vector3).x, hero.global_position.y, (safe[0][0] as Vector3).z)
					await get_tree().create_timer(lead * 0.25 + 0.25).timeout
	await snap(state)


func snap(id: String) -> void:
	# The world all but stands still while its pictures are taken.
	Engine.time_scale = 0.002
	var rig: ThirdPersonCamera = main.zone.camera_rig
	var own := [rig.pitch_degrees, rig._target_distance, rig.camera.fov, rig.height_offset]
	for k in cams.size() + 1:
		view(rig, own if k == 0 else cams[k - 1])
		for i in 2:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [out, id, "" if k == 0 else "_cam%d" % k])
	view(rig, own)
	Engine.time_scale = 1.0
	print("SHOT %s hero %s %d hp, draws %d prims %d" % [id, "down" if main.zone.hero.is_dead() else String(main.zone.hero.visual.anim.current_animation), Game.profile.hp, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
