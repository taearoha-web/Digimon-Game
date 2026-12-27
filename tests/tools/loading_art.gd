extends "res://tests/tools/gear_ladder.gd"
## The pictures of the travel screen (assets/ui/loading/ZONE.webp, ui/travel_screen.gd), photographed
## in the real game: each map's own scenery, its boss and heroes of its level in front.
##   xvfb-run -a -s "-screen 0 2600x1400x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/loading_art.tscn -- PLAN.json OUT_DIR [zone,zone…] [wait]
## PLAN: {"size": [w, h], "shots": {ZONE: {"at": [x, z] (the boss's spot when left out),
##   "yaw": deg (which way the camera looks), "dist", "eye", "aim", "side", "pan", "fov", "hour",
##   "boss": {"id" or "none", "dx", "dz", "turn", "scale", "pose", "lift"},
##   "heroes": [{"cls", "tier", "plus", "look", "x" (right), "near" (metres before the camera), "turn", "clip", "sec", "lift", "scale"}…]}}}
## What is left out frames the boss whole with the heroes' feet clear of the words at the foot.
## x, z, turn of heroes and boss are seen from the camera, so a shot can be turned as a whole ("yaw").
## Writes ZONE.png; "yaws": [..] writes ZONE_YAW.png for each instead. With "wait" it stays and
## takes the shots that changed whenever the plan does.
const Dps := preload("res://tests/tools/class_dps_probe.gd")

var main: Node
var cam: Camera3D
var here := ""
var cast: Array = []
var done := {}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	GameSettings.quality = 2
	GameSettings.show_world_players = false
	WorldPresence.enabled = false
	Announcer.ticking = false
	Christmas.enabled = false
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Dps.build(&"warrior", 100, 500)
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	DirAccess.make_dir_recursive_absolute(args[1])
	var only: PackedStringArray = args[2].split(",", false) if args.size() > 2 else PackedStringArray()
	while true:
		var plan = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
		if plan is Dictionary:
			for id: String in plan.shots:
				if not only.is_empty() and not id in only:
					continue
				var key := JSON.stringify([plan.size, plan.shots[id]])
				if done.get(id, "") == key:
					continue
				done[id] = key
				await take(id, plan.shots[id], plan.size, args[1])
		if args.size() < 4:
			break
		await get_tree().create_timer(0.5).timeout
	get_tree().quit()


func _window(size: Vector2i) -> void:
	get_window().size = size
	get_window().content_scale_size = size


func enter(id: String) -> bool:
	if here == id:
		return true
	here = ""
	cast.clear()
	# (A small window while the map is built: its warm-up draws many frames.)
	_window(Vector2i(160, 80))
	cam = null
	if id == String(FoxShrineData.ID):
		var open := FoxShrineData.window_at(WorldPlayers.now())
		WorldPresence.clock_offset = float(FoxShrineData.window_at(float(open.until) + 1.0).from) - 900.0 - WorldPlayers.now()
	# One picture for every guild's hall, which opens to its own members only.
	var to := GuildHallData.id_of(WorldPlayers.ALPHA) if id == "guild_hall" else StringName(id)
	if id == "guild_hall":
		Game.profile.flags[Game.GUILD_FLAG] = WorldPlayers.ALPHA
	await main.go(to, true, true)
	if main.zone == null or main.zone.zone_id != to:
		print("SKIP ", id)
		return false
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var hero: Node3D = main.zone.hero
	if hero != null:
		hero._invulnerable_until = Time.get_ticks_msec() + 60000000
		hero.set_physics_process(false)
		hero.visible = false
	if id == String(FoxShrineData.ID):
		FoxShrineArt.set_awake(main.zone, true, true)
	# (No arrow to the pet keeper in the town's picture.)
	if main.zone.get("pet_quest_arrow") != null:
		main.zone.set_process(false)
		main.zone.pet_quest_arrow.visible = false
	cam = Camera3D.new()
	cam.far = 900.0
	main.zone.add_child(cam)
	here = id
	return true


func take(id: String, shot: Dictionary, size: Array, out: String) -> void:
	DayNight.fixed_hour = float(shot.get("hour", 9.5))
	if not await enter(id):
		return
	_window(Vector2i(256, 128))
	var zone: Node3D = main.zone
	var spot := Vector3.ZERO
	if shot.has("at"):
		spot = Vector3(shot.at[0], float(shot.get("ground", 0.0)), shot.at[1])
	elif zone.data.has("boss"):
		spot = zone._boss_spot
	for n in cast:
		if is_instance_valid(n):
			n.queue_free()
	cast.clear()
	for yaw in shot.get("yaws", [shot.get("yaw", 0.0)]):
		for n in cast:
			n.queue_free()
		cast.clear()
		var turn := Basis(Vector3.UP, deg_to_rad(float(yaw)))
		var b: Dictionary = shot.get("boss", {})
		var tall := 3.0
		var who := String(b.get("id", zone.data.get("boss", {}).get("monster", "none")))
		if who != "none":
			var t := _template(who)
			tall = float(t.get("height", 3.0))
			# A stand carries the place and size: the boss's own pose moves the body on it.
			var stand := Node3D.new()
			zone.add_child(stand)
			stand.global_position = spot + turn * Vector3(float(b.get("dx", 0.0)), float(b.get("lift", 0.0)), -float(b.get("dz", 0.0)))
			stand.rotation.y = deg_to_rad(float(yaw) + float(b.get("turn", 12.0)))
			stand.scale = Vector3.ONE * float(b.get("scale", 1.0))
			# (A flyer hangs in the air and rises higher in its pose: its head must be in the picture.)
			var hover := float(t.get("hover", 0.0))
			tall = (tall * (1.0 if hover <= 0.05 else 1.08) + hover) * float(b.get("scale", 1.0)) + float(b.get("lift", 0.0))
			cast.append(stand)
			var v := CelestialDragonVisual.make(stand, t)
			if v is NineTailFoxVisual:
				v.set_enraged(true)
			elif String(b.get("pose", "rear")) != "":
				v.cast_windup(0.3, 60.0, String(b.get("clip", "attack")), String(b.get("pose", "rear")))
		var dist := float(shot.get("dist", tall * 2.0 + 2.4))
		for h: Dictionary in shot.get("heroes", []):
			var worn := gear(h.cls, h.get("tier", "chatur"))
			for slot in worn:
				if not slot in ["ring", "amulet"]:
					worn[slot]["plus"] = int(h.get("plus", 0))
			var look: Dictionary = FaceKit.default_look().duplicate()
			look.merge(h.get("look", {}), true)
			var v := HeroVisual.new()
			zone.add_child(v)
			v.global_position = spot + turn * Vector3(h.x, float(h.get("lift", 0.0)), float(h.get("z", dist - float(h.get("near", 6.2)))))
			v.setup(StringName(h.cls), "", true, worn, look)
			v.rotation.y = deg_to_rad(float(yaw) + float(h.get("turn", 0.0)))
			v.scale = Vector3.ONE * float(h.get("scale", 1.0))
			v.set_meta("plan", h)
			cast.append(v)
		var eye := float(shot.get("eye", 1.1))
		cam.fov = float(shot.get("fov", 40.0))
		cam.global_position = spot + turn * Vector3(float(shot.get("side", 0.0)), eye, dist)
		cam.look_at(spot + turn * Vector3(float(shot.get("side", 0.0)) + float(shot.get("pan", 0.0)), float(shot.get("aim", eye + dist * 0.04)), 0.0))
		cam.make_current()
		await get_tree().create_timer(float(shot.get("settle", 1.3))).timeout
		_clear_view(zone)
		for v in cast:
			var h: Dictionary = v.get_meta("plan", {})
			if h.has("clip"):
				v.play(h.clip, 0.0)
				v.anim.seek(float(h.get("sec", 0.0)), true)
				v.anim.pause()
		_window(Vector2i(size[0], size[1]))
		for i in 3:
			await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_png("%s/%s%s.png" % [out, id, "_%d" % int(yaw) if shot.has("yaws") else ""])
		_window(Vector2i(256, 128))
	print("SHOT ", id, " spot ", spot, " t ", Time.get_ticks_msec() / 1000)


func _template(who: String) -> Dictionary:
	match who:
		"raid": return RaidData.boss_template(MonsterData.get_monster(RaidData.BOSS_MODEL))
		"dungeon": return DungeonData.boss_template(MonsterData.get_monster(&"abyss_dragon"))
		"fox": return FoxShrineData.monster(FoxShrineData.BOSS)
	if StoryChapter2.MONSTERS.has(StringName(who)):
		return StoryChapter2.MONSTERS[StringName(who)]
	return MonsterData.get_monster(StringName(who))


## Only scenery and the cast are in the picture: no field monsters, signs, name plates or rings.
func _clear_view(zone: Node3D) -> void:
	# Whoever walks between the camera and the cast.
	for n in zone.find_children("*", "Node3D", true, false):
		if (n is HeroVisual and not n in cast or n is CharacterBody3D) and (n as Node3D).global_position.distance_to(cam.global_position) < 15.0:
			(n as Node3D).visible = false
	for group in ["mobs"]:
		for n in get_tree().get_nodes_in_group(group):
			(n as Node3D).visible = false
	for kind in ["Label3D", "Sprite3D"]:
		for n in zone.find_children("*", kind, true, false):
			(n as Node3D).visible = false
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
