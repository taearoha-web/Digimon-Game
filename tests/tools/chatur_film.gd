extends Node
## The four-guardian skill (ChaturSkillData) cast for real in the game scene by a 500-star hero
## in the whole seven-piece set, as frames for a moving picture: OUT/<class>/NNN.jpg.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --fixed-fps 15 --path . res://tests/tools/chatur_film.tscn -- OUT CLASS [SECONDS] [MAP]
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const SIZE := Vector2i(960, 540)
const POOL := 1000000000000000

var foes: Array[Mob] = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var cls := StringName(args[1])
	var seconds := float(args[2]) if args.size() > 2 else 5.6
	var map := StringName(args[3]) if args.size() > 3 else &"meadow"
	get_window().size = SIZE
	GameSettings.load_settings()
	GameSettings.quality = 2
	DayNight.fixed_hour = 15.0
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Probe.build(cls, 100, 500)
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
		var item := ChaturGear.item(String(cls), slot)
		if slot not in ["ring", "amulet"]:
			item["plus"] = 10
		Game.profile.equip[slot] = item
	for s in SkillBook.stages(String(cls)):
		Game.books()[String(s.id)] = 1
	for key in ["str", "int", "dex", "vit"]:
		Game.profile.attrs[key] = maxi(int(Game.profile.attrs.get(key, 0)), 600)
	Game.profile.flags["wing_mode"] = 1
	Game.profile.loadout = []
	Game.profile.bar_off = []
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	await main.go(map, true)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var zone: Zone = main.zone
	var hero: Hero = zone.hero
	zone._boss_timer = 1.0e9
	for camp in zone._camps:
		camp.count = 0
		camp.mobs = []
	for node in get_tree().get_nodes_in_group("mobs"):
		node.remove_from_group("mobs")
		node.queue_free()
	var base := zone._boss_spot
	base.y = 0.0
	print("SAY base %s" % base)
	hero.global_position = base + Vector3(0, hero.global_position.y, 3.2)
	hero.velocity = Vector3.ZERO
	for i in 7:
		var a := TAU * i / 6.0
		var r := 0.0 if i == 6 else 2.6
		var mob := Mob.new()
		var spot := base + Vector3(cos(a) * r * 1.2, 0.3, -1.6 + sin(a) * r)
		mob.setup(&"forest_orc", 100, spot, hero)
		mob.position = spot
		mob.set_meta("post", spot)
		zone.add_child(mob)
		mob.max_hp = POOL
		mob.hp = POOL
		foes.append(mob)
	process_physics_priority = 1000
	process_priority = 1000
	await get_tree().create_timer(1.6).timeout
	var skill: Dictionary = ChaturSkillData.pool(cls)[0]
	var id := String(skill.id)
	print("SAY %s full set %s unlocked %s" % [cls, ChaturSkillData.wears_full(Game.profile), Game.skill_unlocked(skill)])
	Game.equip_skill(id, 0)
	var at := -1
	var all: Array = Game.class_data().skills
	for i in all.size():
		if String(all[i].get("id", "")) == id:
			at = i
	hero.set_target(foes[6])
	var cam := Camera3D.new()
	cam.fov = 56
	cam.far = 200.0
	zone.add_child(cam)
	cam.global_position = base + Vector3(5.6, 5.0, 11.0)
	cam.look_at(base + Vector3(-0.4, 3.1, -2.0))
	cam.make_current()
	await get_tree().create_timer(0.5).timeout
	Game.profile.mp = hero.stats.max_mp
	var why := hero.use_skill(at)
	print("SAY cast %s '%s' index %d" % [id, why, at])
	var out := String(args[0]).path_join(String(cls))
	DirAccess.make_dir_recursive_absolute(out)
	for n in int(seconds * 15.0):
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg(out.path_join("%03d.jpg" % n), 0.92)
	print("SAY done, foes hit %d" % foes.filter(func(m): return m.has_meta("hurt")).size())
	get_tree().quit()


## The damage numbers would cover the art: left out of the picture only.
func _process(_delta: float) -> void:
	for node in get_tree().root.find_children("*", "Label3D", true, false):
		(node as Label3D).modulate.a = 0.0
		(node as Label3D).outline_modulate.a = 0.0
		(node as Label3D).visible = false


func _physics_process(_delta: float) -> void:
	for mob in foes:
		if is_instance_valid(mob):
			if mob.hp < POOL:
				mob.set_meta("hurt", true)
			mob.hp = POOL
			mob.stats.atk = 0.0
			mob._attack_timer = 9.0
			mob._slam_timer = 9.0
			mob.home = mob.get_meta("post")
			mob.global_position = Vector3(mob.home.x, mob.global_position.y, mob.home.z)
