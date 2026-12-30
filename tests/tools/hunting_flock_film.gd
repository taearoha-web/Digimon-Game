extends Node
## ฝูงนกล่าเหยื่อ (chatur_emerald_garuda) cast for real in the game scene by a 500-star archer in
## the whole set, who then walks and shoots while the birds hunt: OUT/NNN.jpg. CAM "game" is
## the field's own camera, "low" one near the ground, "both" the game's with the low one's
## opening and end.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --fixed-fps 15 --path . res://tests/tools/hunting_flock_film.tscn -- OUT [CAM] [FOES] [FPS] [QUALITY]
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const POOL := 1000000000000000
const SECONDS := 12.8

var foes: Array[Mob] = []
var walks := true
var hero: Hero


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var view := args[1] if args.size() > 1 else "game"
	var count := int(args[2]) if args.size() > 2 else 7
	var fps := int(args[3]) if args.size() > 3 else 15
	get_window().size = Vector2i(960, 540)
	GameSettings.load_settings()
	GameSettings.quality = int(args[4]) if args.size() > 4 else 2
	if args.size() > 6 and args[6] == "plain":
		# Without the floating numbers and names, to judge the picture alone.
		get_tree().node_added.connect(func(n: Node) -> void:
			if n is Label3D:
				(n as Label3D).layers = 0)
	GameSettings.ult_cutin = false
	DayNight.fixed_hour = 15.0
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Probe.build(&"archer", 100, 500)
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
		Game.profile.equip[slot] = ChaturGear.item("archer", slot)
	for s in SkillBook.stages("archer"):
		Game.books()[String(s.id)] = 1
	Game.profile.flags["wing_mode"] = 1
	Game.profile.loadout = []
	Game.profile.bar_off = []
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	await main.go(&"meadow", true)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var zone: Zone = main.zone
	hero = zone.hero
	zone._boss_timer = 1.0e9
	for camp in zone._camps:
		camp.count = 0
		camp.mobs = []
	for node in get_tree().get_nodes_in_group("mobs"):
		node.remove_from_group("mobs")
		node.queue_free()
	var base := zone._boss_spot
	base.y = 0.0
	hero.global_position = base + Vector3(0, hero.global_position.y, 3.6)
	hero.velocity = Vector3.ZERO
	for i in count:
		var a := float(i) * 2.4
		var r := 1.1 * sqrt(float(i)) + (0.0 if i == 0 else 0.7)
		var mob := Mob.new()
		var spot := base + Vector3(cos(a) * r * 1.25, 0.3, -2.4 + sin(a) * r)
		mob.setup(&"forest_orc", 100, spot, hero)
		mob.position = spot
		mob.set_meta("post", spot)
		zone.add_child(mob)
		mob.max_hp = POOL
		mob.hp = POOL
		foes.append(mob)
	process_physics_priority = 1000
	await get_tree().create_timer(1.6).timeout
	var skill: Dictionary = ChaturSkillData.pool(&"archer")[0]
	Game.equip_skill(String(skill.id), 0)
	if not foes.is_empty():
		hero.set_target(foes[0])
	var cam := Camera3D.new()
	cam.fov = 56
	cam.far = 200.0
	zone.add_child(cam)
	cam.global_position = base + Vector3(5.6, 5.0, 11.0)
	cam.look_at(base + Vector3(-0.4, 3.1, -2.0))
	if view == "low":
		cam.make_current()
	await get_tree().create_timer(0.5).timeout
	Game.profile.mp = hero.stats.max_mp
	print("SAY cast '%s'" % hero.use_skill(_index(String(skill.id))))
	DirAccess.make_dir_recursive_absolute(args[0])
	var used := false
	for n in int((float(args[5]) if args.size() > 5 else SECONDS) * fps):
		var t := float(n) / fps - float(skill.hit_delay)
		# Free with the arrow: it walks round the pack, stands and shoots, casts another skill.
		hero.move_input = Vector2.ZERO
		if t > 0.3 and t < 1.2:
			hero.move_input = Vector2(0.7, 0.75)
		elif t > 3.6 and t < 5.2:
			hero.move_input = Vector2(0.15, -1.0)
		elif t > 1.2 and t < 7.9 and not foes.is_empty() and not hero.casting_skill():
			if hero.target != foes[1]:
				hero.set_target(foes[1])
			hero.engaged = true
			if t > 2.4 and not used:
				used = true
				Game.profile.mp = hero.stats.max_mp
				for s in Game.class_data().skills:
					if String(s.id) == "dragon_shot":
						print("SAY %.2f uses %s '%s'" % [t, s.id, hero.use_skill(_index(String(s.id)))])
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg(args[0].path_join("%03d.jpg" % n), 0.92)
	print("SAY done, foes hit %d" % foes.filter(func(m): return m.has_meta("hurt")).size())
	get_tree().quit()


func _index(id: String) -> int:
	var all: Array = Game.class_data().skills
	for i in all.size():
		if String(all[i].get("id", "")) == id:
			return i
	return -1


func _physics_process(_delta: float) -> void:
	for mob in foes:
		if is_instance_valid(mob):
			if mob.hp < POOL:
				mob.set_meta("hurt", true)
			mob.hp = POOL
			mob.stats.atk = 0.0
			mob._attack_timer = 9.0
			mob._slam_timer = 9.0
			# They mill about their posts.
			var post: Vector3 = mob.get_meta("post")
			var t := Time.get_ticks_msec() * 0.0
			mob.home = post
			mob.global_position = Vector3(post.x + sin(t), mob.global_position.y, post.z)
