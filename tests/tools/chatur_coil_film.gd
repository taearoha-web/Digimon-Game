extends Node
## มังกรขดพิทักษ์ (the Defender's Chatur skill) cast for real by a 500-star hero in the whole
## set, beside three companions, with orcs that strike them; after the wall the team walks.
## As frames for a moving picture: OUT/NNN.jpg.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --fixed-fps 15 --path . res://tests/tools/chatur_coil_film.tscn -- OUT [SECONDS] [VIEW] [MAP] [FROM]
##   VIEW "game" (its own camera) or "close"; FROM: the first second worth a picture, or the
##   seconds of single pictures with commas ("2.4,3,8.5": only those are drawn, much faster).
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const SIZE := Vector2i(960, 540)
const POOL := 1000000000000000

var foes: Array[Mob] = []
var friends: Array[Companion] = []
var hero: Hero
var base := Vector3.ZERO
var clock := -1.0
var walk := true


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var seconds := float(args[1]) if args.size() > 1 else 25.0
	var close := args.size() > 2 and args[2] == "close"
	var map := StringName(args[3]) if args.size() > 3 else &"meadow"
	var from := float(args[4]) if args.size() > 4 else 0.0
	var only: Array = Array(args[4].split(",")).map(func(s): return int(float(s) * 15.0)) if args.size() > 4 and args[4].contains(",") else []
	get_window().size = SIZE
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.ult_cutin = false
	DayNight.fixed_hour = 15.0
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Probe.build(&"defender", 100, 500)
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
		var item := ChaturGear.item("defender", slot)
		if slot not in ["ring", "amulet"]:
			item["plus"] = 10
		Game.profile.equip[slot] = item
	for s in SkillBook.stages("defender"):
		Game.books()[String(s.id)] = 1
	for key in ["str", "int", "dex", "vit"]:
		Game.profile.attrs[key] = maxi(int(Game.profile.attrs.get(key, 0)), 600)
	Game.profile.flags["wing_mode"] = 0
	Game.profile.loadout = []
	Game.profile.bar_off = []
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	await main.go(map, true)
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
	base = zone._boss_spot
	base.y = 0.0
	hero.global_position = base + Vector3(0, hero.global_position.y, 0)
	hero.velocity = Vector3.ZERO
	var i := 0
	for cls: StringName in [&"priest", &"archer", &"mage"]:
		var buddy := Companion.new()
		buddy.setup({"class": cls, "name": ["มีนา", "ภูผา", "น้ำค้าง"][i], "level": 90}, 90 + i, hero, zone)
		buddy.position = hero.global_position + [Vector3(-2.2, 0.2, 1.2), Vector3(2.2, 0.2, 1.0), Vector3(0.6, 0.2, 2.6)][i]
		zone.add_child(buddy)
		friends.append(buddy)
		_quiet()
		i += 1
	for k in 6:
		var a := TAU * k / 6.0 + 0.5
		var mob := Mob.new()
		var spot := base + Vector3(sin(a) * 4.4, 0.3, cos(a) * 3.8 - 0.6)
		mob.setup(&"forest_orc", 100, spot, hero)
		mob.position = spot
		zone.add_child(mob)
		mob.max_hp = POOL
		mob.hp = POOL
		foes.append(mob)
	process_physics_priority = 1000
	process_priority = 1000
	await get_tree().create_timer(1.2).timeout
	var skill: Dictionary = ChaturSkillData.pool(&"defender")[0]
	var id := String(skill.id)
	Game.equip_skill(id, 0)
	var at := -1
	var all: Array = Game.class_data().skills
	for k in all.size():
		if String(all[k].get("id", "")) == id:
			at = k
	hero.set_target(foes[0])
	if close:
		var cam := Camera3D.new()
		cam.fov = 52
		zone.add_child(cam)
		cam.global_position = base + Vector3(-5.0, 6.5, 14.0)
		cam.look_at(base + Vector3(-0.5, 1.6, 0.0))
		cam.make_current()
		walk = false
	await get_tree().create_timer(0.4).timeout
	Game.profile.mp = hero.stats.max_mp
	var hp := int(Game.profile.hp)
	print("SAY cast %s '%s'" % [id, hero.use_skill(at)])
	clock = 0.0
	var out := String(args[0])
	DirAccess.make_dir_recursive_absolute(out)
	var n := 0
	for k in int(seconds * 15.0):
		if not only.is_empty():
			await get_tree().process_frame
			RenderingServer.render_loop_enabled = k in only
			if not k in only:
				continue
		await RenderingServer.frame_post_draw
		if float(k) / 15.0 < from:
			continue
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg(out.path_join("%03d.jpg" % n), 0.92)
		n += 1
		if k % 45 == 0:
			print("SAY %.1f s: %d draws, %d primitives, HP %d of %d" % [float(k) / 15.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), int(Game.profile.hp), hp])
	print("SAY done")
	get_tree().quit()


## The damage numbers and names would cover the art: left out of the picture only.
func _process(delta: float) -> void:
	for node in get_tree().root.find_children("*", "Label3D", true, false):
		(node as Label3D).visible = false
	if clock >= 0.0:
		clock += delta


## Plain blows only: the friends' own skills would cover the dragon.
func _quiet() -> void:
	for buddy in friends:
		for s in buddy._bar_skills():
			buddy.cooldowns[s.id] = 9.0


func _physics_process(delta: float) -> void:
	for mob in foes:
		if is_instance_valid(mob):
			mob.hp = POOL
			mob.stats.atk = 60.0
			mob.hostile = true
			# They go along with the team, however far from home.
			mob.home = mob.global_position
			mob._returning = false
	_quiet()
	if not is_instance_valid(hero):
		return
	hero.target = null
	# After the wall the team walks round a little.
	if walk and clock > 9.0 and clock < 16.5:
		var way := Vector3(1, 0, -0.35) if clock < 12.8 else Vector3(-1, 0, 0.35)
		hero.global_position += way.normalized() * 2.8 * delta
		hero._face(way.normalized(), 1.0, 12.0)
		hero.visual.play("Running_A")
