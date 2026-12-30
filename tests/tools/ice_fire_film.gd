extends Node
## เหมันต์ปะทะอัคคี cast for real in the game scene, as frames for a moving picture: OUT/NNN.jpg.
## The foes walk and swing as they always do, so it shows who stops, for how long, and when
## they go on.
##   VIEW film: the film's camera; field: the game's own; struck: an AI mage's cast on the
##   hero, with the game's buttons.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --fixed-fps 15 --path . res://tests/tools/ice_fire_film.tscn -- OUT VIEW SECONDS [lean]
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const SIZE := Vector2i(960, 540)
const POOL := 1000000000000000

var foes: Array[Mob] = []
var hero: Hero


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var view := args[1]
	var seconds := float(args[2])
	var cls := &"mage"
	var map := &"meadow"
	get_window().size = SIZE
	GameSettings.load_settings()
	GameSettings.quality = 0 if args.size() > 3 and args[3] == "lean" else 2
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
	if view != "struck":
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
	print("SAY base %s" % base)
	hero.global_position = base + (Vector3(-3.4, hero.global_position.y, 2.6) if view == "film" else Vector3(0, hero.global_position.y, 3.2))
	hero.velocity = Vector3.ZERO
	process_physics_priority = 1000
	process_priority = 1000
	var skill: Dictionary = ChaturSkillData.pool(cls)[0]
	var id := String(skill.id)
	var mage: GuildFighter
	if view == "struck":
		mage = GuildFighter.new()
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		mage.setup_fighter(GuildWarData.make_fighter(cls, 2, "QA", rng), GuildFighter.TEAM_ENEMY, hero, base + Vector3(-1.0, 0.0, -3.0), "[QA]")
		zone.add_child(mage)
		mage.set_physics_process(false)
		mage.global_position = base + Vector3(-1.0, 0.0, -3.0)
		mage._frozen = false
		mage._guard_until = 0
		mage.stats.atk = 1.0
	else:
		for i in 7:
			var a := TAU * i / 6.0
			var r := 0.0 if i == 6 else 2.4
			var mob := Mob.new()
			var spot := base + Vector3((1.0 if view == "film" else 0.0) + cos(a) * r * 1.3, 0.3, (-6.0 if view == "film" else 0.0) + sin(a) * r)
			mob.setup(&"forest_orc", 100, spot, hero)
			mob.position = spot
			zone.add_child(mob)
			mob.max_hp = POOL
			mob.hp = POOL
			mob.set_physics_process(false)
			foes.append(mob)
	await get_tree().create_timer(1.6).timeout
	Game.equip_skill(id, 0)
	var at := -1
	var all: Array = Game.class_data().skills
	for i in all.size():
		if String(all[i].get("id", "")) == id:
			at = i
	if view == "film":
		var cam := Camera3D.new()
		cam.fov = 56
		cam.far = 200.0
		zone.add_child(cam)
		cam.global_position = base + Vector3(5.6, 5.0, 11.0)
		cam.look_at(base + Vector3(-0.4, 3.1, -2.0))
		cam.make_current()
	await get_tree().create_timer(0.5).timeout
	Game.profile.mp = hero.stats.max_mp
	var out := String(args[0])
	DirAccess.make_dir_recursive_absolute(out)
	if mage:
		mage._cast(skill, hero)
	var charged := false
	for n in int(seconds * 15.0):
		# The pack comes on as the skill goes off: caught in the middle of its run.
		if not charged and not mage and (n == 0 and view != "film" or get_tree().root.find_child("AscendUlt_*", true, false)):
			charged = true
			for mob in foes:
				mob.set_physics_process(true)
				mob.provoke()
		if n == 10 and not mage:
			hero.set_target(foes[6])
			print("SAY cast %s '%s'" % [id, hero.use_skill(at)])
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg(out.path_join("%03d.jpg" % n), 0.92)
	print("SAY done")
	get_tree().quit()


## The damage numbers would cover the art: left out of the picture only.
func _process(_delta: float) -> void:
	for node in get_tree().root.find_children("*", "Label3D", true, false):
		(node as Label3D).visible = false


func _physics_process(_delta: float) -> void:
	if is_instance_valid(hero):
		Game.profile.hp = int(hero.stats.max_hp)
	for mob in foes:
		if is_instance_valid(mob):
			mob.hp = POOL
			mob.stats.atk = 0.0
			mob._slam_timer = 9.0
