extends Node
## What the SECOND player sees of another real player's จตุรเทพ skill (ChaturGhost): the game
## scene with the watcher's own hero and follow camera, the caster a RemotePlayer that a fake
## transport moves. Writes OUT/<class>_<seconds after the release>.png.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --fixed-fps 20 --path . res://tests/tools/chatur_seen_shots.tscn -- OUT CLASS[,CLASS] [T,T,...] [qN]
## Times are seconds after the release; a negative one is in the wind-up.
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const TIMES := {&"warrior": [2.6, 3.6], &"muaythai": [2.2, 3.2], &"priest": [1.5, 3.45], &"gunslinger": [2.1, 3.05], &"archer": [3.9, 9.05], &"summoner": [0.3, 5.0],
	&"lunar": [3.5, 7.65], &"lancer": [4.1, 10.35], &"mage": [1.8, 3.5], &"assassin": [1.7, 3.9], &"bard": [1.5, 3.2], &"defender": [3.0, 12.0, 21.9],
	&"darklord": [2.2, 9.0], &"mechanic": [4.1, 11.25], &"parasol": [2.6, 4.05]}
const POOL := 1000000000000

class Nobody:
	extends RefCounted
	func send_text(_text: String) -> void:
		pass
	func poll() -> Array:
		return []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := String(args[0])
	DirAccess.make_dir_recursive_absolute(out)
	var asked: Array = []
	GameSettings.load_settings()
	GameSettings.quality = 1
	for a in args.slice(2):
		if a.begins_with("q"):
			GameSettings.quality = int(a.substr(1))
		else:
			asked = Array(a.split_floats(","))
	get_window().size = Vector2i(960, 600)
	DayNight.fixed_hour = 14.0
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Probe.build(&"priest", 100, 500)
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	Online.use_transport(Nobody.new())
	await main.go(&"meadow", true)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var zone: Zone = main.zone
	var hero: Hero = zone.hero
	zone.set_process(false)
	for node in get_tree().get_nodes_in_group("mobs"):
		node.remove_from_group("mobs")
		node.queue_free()
	var base := zone._boss_spot
	base.y = 0.0
	hero.global_position = base + Vector3(-3.5, hero.global_position.y, 6.0)
	hero.set_physics_process(false)
	for at: Vector3 in [Vector3(0, 0, 0), Vector3(1.8, 0, 1.6), Vector3(1.6, 0, -1.8), Vector3(3.2, 0, 0.1)]:
		var mob := Mob.new()
		mob.setup(&"forest_orc", 100, base + at, hero)
		mob.position = base + at
		zone.add_child(mob)
		mob.set_physics_process(false)
		mob.max_hp = POOL
		mob.hp = POOL - 1
	await get_tree().create_timer(1.0).timeout
	for name_ in String(args[1]).split(","):
		await _one(zone, out, StringName(name_), base + Vector3(-4.5, 0, 0), asked if not asked.is_empty() else TIMES[StringName(name_)])
	print("SAY done")
	get_tree().quit()


func _one(zone: Zone, out: String, cls: StringName, at: Vector3, times: Array) -> void:
	var equip := {}
	for slot in ChaturGear.SLOTS:
		equip[slot] = ChaturGear.item(String(cls), slot)
	var look := {"class": String(cls), "adv": JobData.ASCEND_ADV, "face": FaceKit.default_look(), "equip": PlayerLook.wire_equip(equip), "wing_mode": 0, "level": 100, "stars": 500}
	Online._dispatch({"t": "join", "player": {"id": "p2", "user": "u_p2", "name": "มะลิ", "cls": String(cls), "level": 100, "stars": 500, "look": look,
		"zone": "meadow", "pos": [at.x, at.y, at.z], "yaw": PI / 2, "hp": 1000, "max_hp": 1000, "mount": "", "party": null}})
	var skill := ClassData.find_skill(cls, String(ChaturSkillData.IDS[cls]))
	await get_tree().create_timer(0.6).timeout
	Online._dispatch({"t": "state", "id": "p2", "anim": "skill:" + String(skill.id)})
	var clock := -float(skill.hit_delay) - RemotePlayer.INTERP_DELAY
	RenderingServer.render_loop_enabled = false
	var landed := false
	for t: float in times:
		while clock < t - 0.001:
			await get_tree().process_frame
			clock += get_process_delta_time()
			if clock > 0.0 and Online.remote_node("p2").anim != "idle":
				Online._dispatch({"t": "state", "id": "p2", "anim": "attack" if clock > 7.0 and cls == &"darklord" else "idle"})
			if cls == &"assassin" and clock >= 3.4 and not landed:
				landed = true
				Online._dispatch({"t": "state", "id": "p2", "pos": [at.x + 9.5, at.y, at.z + 0.6], "yaw": PI / 2})
		RenderingServer.render_loop_enabled = true
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("%s_%.1f.png" % [cls, t]))
		clock += get_process_delta_time()
		RenderingServer.render_loop_enabled = false
	RenderingServer.render_loop_enabled = true
	Online._dispatch({"t": "leave", "id": "p2"})
	await get_tree().create_timer(0.8).timeout
	print("SAY %s" % cls)
