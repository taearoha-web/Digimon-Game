extends Node
## วิหารศักดิ์สิทธิ์ (sacred_sanctuary) cast for real in the meadow by day, from the game's own
## camera: three friends in the ring, a bull that charges the Priest twice to throw it off its
## spot. Frames for a moving picture: OUT/NNN.jpg.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --fixed-fps 15 --path . res://tests/tools/sanctum_film.tscn -- OUT [near] [q0|q1]
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const POOL := 1000000000000000
## When the bull sets off (seconds after the button).
const CHARGES := [3.4, 7.0]

## A bare stretch of grass.
const BASE := Vector3(-7, 0, 20)

var zone: Zone
var near_cam: Camera3D
var hero: Hero
var foe: Mob
var friends: Array = []
var posts: Array[Vector3] = []
var base := Vector3.ZERO
var clock := -1.0
var _charged := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	await stage(args)
	await shoot(args[0], args, 12.4)
	get_tree().quit()


## The game's own meadow by day, emptied of its monsters: the Priest, his party, the bull.
func stage(args: PackedStringArray) -> void:
	get_window().size = Vector2i(960, 540)
	GameSettings.load_settings()
	GameSettings.quality = 0 if args.has("q0") else 1 if args.has("q1") else 2
	DayNight.fixed_hour = 13.0
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Probe.build(&"priest", 100, 200)
	for key in ["str", "int", "dex", "vit"]:
		Game.profile.attrs[key] = maxi(int(Game.profile.attrs.get(key, 0)), 600)
	# (Gear that glows no brighter than a player's on the way up, so the art is what one sees.)
	for slot in Game.profile.equip:
		if Game.profile.equip[slot] is Dictionary and Game.profile.equip[slot].has("plus"):
			Game.profile.equip[slot].plus = mini(int(Game.profile.equip[slot].plus), 6)
	Game.profile.loadout = []
	Game.profile.bar_off = []
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	Game.profile.pet = ""
	await main.go(&"meadow", true)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	zone = main.zone
	hero = zone.hero
	zone._boss_timer = 1.0e9
	for camp in zone._camps:
		camp.count = 0
		camp.mobs = []
	for node in get_tree().get_nodes_in_group("mobs"):
		node.remove_from_group("mobs")
		node.queue_free()
	base = BASE
	hero.global_position = base + Vector3(0, hero.global_position.y, 0)
	hero.velocity = Vector3.ZERO
	# One friend of each class, the least decked out there is.
	var picks := {}
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, WorldPresence.clock())
		var cls := String(WorldPlayers.entry(i)["class"])
		var worth := int(s.level) + int(s.stars)
		if cls in ["warrior", "archer", "mage"] and int(s.level) >= 30 and (not picks.has(cls) or worth < int(picks[cls][1])):
			picks[cls] = [i, worth]
	for cls in picks:
		print("SAY friend %s of worth %d: '%s'" % [cls, picks[cls][1], Game.party_invite(int(picks[cls][0]), true, true)])
	friends = zone.companions.duplicate()
	for who in friends:
		(who as Node).set_physics_process(false)
	for node in get_tree().get_nodes_in_group("world_players"):
		(node as Node3D).visible = false
		(node as Node3D).global_position = base + Vector3(200, 0, 200)
	var post := base + Vector3(6.2, 0.3, -2.4)
	foe = Mob.new()
	foe.setup(&"crystal_bull", 100, post, hero)
	foe.position = post
	zone.add_child(foe)
	foe.max_hp = POOL
	foe.hp = POOL
	foe.home = post
	process_physics_priority = -5
	process_priority = 2000
	near_cam = Camera3D.new()
	near_cam.fov = 50
	near_cam.far = 200.0
	zone.add_child(near_cam)
	near_cam.global_position = base + Vector3(2.2, 3.6, 10.2)
	near_cam.look_at(base + Vector3(0, 2.5, 0))
	await get_tree().create_timer(1.6).timeout
	hero.global_position = base + Vector3(0, hero.global_position.y, 0)
	Game.equip_skill(SacredSanctuary.ID, 0)
	print("SAY friends %d of %d" % [friends.size(), Game.PARTY_MAX])


func shoot(out: String, args: PackedStringArray, seconds: float, only := []) -> void:
	var id := SacredSanctuary.ID
	var at := -1
	var all: Array = Game.class_data().skills
	for i in all.size():
		if String(all[i].get("id", "")) == id:
			at = i
	if args.has("near"):
		near_cam.make_current()
	else:
		(zone.camera_rig.camera as Camera3D).make_current()
	# The friends stand clear of the line between the camera and the Priest.
	var cam := get_viewport().get_camera_3d().global_basis
	var right := (cam.x * Vector3(1, 0, 1)).normalized()
	var front := (cam.z * Vector3(1, 0, 1)).normalized()
	posts = [base - right * 4.8 + front * 1.2, base + right * 4.4 + front * 2.6, base - right * 3.4 - front * 3.6]
	Game.profile.mp = hero.stats.max_mp
	Game.profile.hp = int(hero.stats.max_hp * 0.5)
	hero.set_facing(0.25)
	clock = -1.0
	_charged = 0
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(out)
	var spot := Vector3.ZERO
	var worst := 0.0
	var ended := -1
	for n in int(seconds * 15.0):
		if n == 4:
			hero.cooldowns.clear()
			var why := hero.use_skill(at)
			spot = hero.global_position
			clock = 0.0
			print("SAY cast '%s' index %d" % [why, at])
		elif n > 4:
			if clock >= 0.0 and not SacredSanctuary.channeling(hero) and ended < 0:
				ended = n
				print("SAY the channel ended at frame %d (%.2f s), dead %s, buff %s, hp %d" % [n, clock, hero._dead, BuffBook.contains(hero._buffs, id, false), Game.profile.hp])
			worst = maxf(worst, SacredSanctuary._flat(hero.global_position, spot))
		await RenderingServer.frame_post_draw
		if only.is_empty() or only.has(n):
			var img := get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.save_jpg(out.path_join("%03d.jpg" % n), 0.93)
		if n in [3, 30, 78, 176]:
			print("SAY frame %d draws %d tris %d roots %d" % [n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), get_tree().root.find_children("*" + id + "*", "Node3D", true, false).size()])
	print("SAY done, the Priest was moved %.3f m at most" % worst)


func _process(_delta: float) -> void:
	for node in get_tree().root.find_children("*", "Label3D", true, false):
		(node as Label3D).visible = false
	if not is_instance_valid(hero):
		return
	for node in zone.get_children():
		if node is Pet:
			(node as Node3D).visible = false
	# (Buffs count real time, and a film is drawn slower than that.)
	for buff in hero._buffs:
		buff.until = maxi(int(buff.until), Time.get_ticks_msec() + 20000)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(foe) or posts.is_empty():
		return
	foe.hp = POOL
	foe.stats.atk = 0.0
	foe._slam_timer = 9.0
	foe._stun = 0.0
	foe._slow = 0.0
	foe._root_until = 0
	if clock < 0.0:
		foe._attack_timer = 9.0
		foe.global_position = Vector3(foe.home.x, foe.global_position.y, foe.home.z)
	for i in mini(friends.size(), posts.size()):
		var who := friends[i] as Node3D
		if is_instance_valid(who):
			who.global_position = Vector3(posts[i].x, who.global_position.y, posts[i].z)
			who.visible = true
			who.set_physics_process(false)
	if clock < 0.0:
		return
	clock += delta
	if _charged < CHARGES.size() and clock >= float(CHARGES[_charged]):
		_charged += 1
		foe._victim = hero
		print("SAY charge %d %s" % [_charged, MonsterMove.start(foe, 60.0)])
	elif not foe._winding:
		foe._attack_timer = 9.0
