extends Node
## The Dark Lord's Chatur skill (chatur_lord_yama) cast for real in the game scene, as frames
## for a moving picture: OUT/NNN.jpg, seen by the game's own camera. The merged form's quiet
## middle is skipped (its clock is set on), so the ride, some of its strikes and the crossing
## fit one film.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --fixed-fps 15 --path . res://tests/tools/raven_ride_film.tscn -- OUT [FROM] [TO] [VIEW] [QUALITY]
## FROM..TO: seconds of film to keep; VIEW: game, side or close.
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const SIZE := Vector2i(960, 540)
const POOL := 1000000000000000
const FPS := 15.0
## The form's clock jumps from here to there.
const CUT := [6.6, 17.4]

var foes: Array[Mob] = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var from := float(args[1]) if args.size() > 1 else 0.0
	var to := float(args[2]) if args.size() > 2 else 17.5
	var view := String(args[3]) if args.size() > 3 else "game"
	get_window().size = SIZE
	GameSettings.load_settings()
	GameSettings.quality = int(args[4]) if args.size() > 4 else 2
	# (Its name banner would hide the wind-up.)
	GameSettings.ult_cutin = false
	DayNight.fixed_hour = 15.0
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Probe.build(&"darklord", 100, 500)
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
		var item := ChaturGear.item("darklord", slot)
		if slot not in ["ring", "amulet"]:
			item["plus"] = 10
		Game.profile.equip[slot] = item
	for s in SkillBook.stages("darklord"):
		Game.books()[String(s.id)] = 1
	for key in ["str", "int", "dex", "vit"]:
		Game.profile.attrs[key] = maxi(int(Game.profile.attrs.get(key, 0)), 600)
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
	hero.global_position = base + Vector3(0, hero.global_position.y, 2.6)
	hero.velocity = Vector3.ZERO
	for i in 7:
		var a := TAU * i / 6.0
		var r := 0.0 if i == 6 else 2.6
		var mob := Mob.new()
		var spot := base + Vector3(cos(a) * r * 1.3, 0.3, -2.4 + sin(a) * r)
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
	var skill: Dictionary = ChaturSkillData.pool(&"darklord")[0]
	var id := String(skill.id)
	Game.equip_skill(id, 0)
	var at := -1
	var all: Array = Game.class_data().skills
	for i in all.size():
		if String(all[i].get("id", "")) == id:
			at = i
	hero.set_target(foes[6])
	hero.camera_rig.yaw = 0.0
	if view != "game":
		var cam := Camera3D.new()
		cam.fov = 52 if view == "side" else 34
		cam.far = 200.0
		zone.add_child(cam)
		cam.global_position = base + (Vector3(7.5, 6.0, 13.0) if view == "side" else Vector3(3.2, 4.2, 9.0))
		cam.look_at(base + (Vector3(-0.4, 2.6, -1.0) if view == "side" else Vector3(0, 1.5, 2.6)))
		cam.make_current()
	await get_tree().create_timer(0.5).timeout
	Game.profile.mp = hero.stats.max_mp
	var why := hero.use_skill(at)
	print("SAY cast %s '%s' index %d" % [id, why, at])
	var out := String(args[0])
	DirAccess.make_dir_recursive_absolute(out)
	var cut := false
	for n in int(to * FPS):
		var form := RavenForm.of(hero)
		if form != null:
			hero.engaged = true
			if not cut and form.clock >= float(CUT[0]):
				cut = true
				form.clock = float(CUT[1])
				form._next = 0.0
				form._due.clear()
			if form.clock > 0.4 and n % 20 == 0:
				print("SAY t %.2f form %.2f strikes %d of %d" % [float(n) / FPS, form.clock, form.strikes, form.planned])
		await RenderingServer.frame_post_draw
		if float(n) / FPS < from:
			continue
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg(out.path_join("%03d.jpg" % n), 0.92)
		if n % 15 == 0:
			print("SAY frame %d draws %d" % [n, int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))])
	print("SAY done %s" % RavenForm.last)
	get_tree().quit()


## The damage numbers would cover the art: left out of the picture only.
func _process(_delta: float) -> void:
	for node in get_tree().root.find_children("*", "Label3D", true, false):
		(node as Label3D).modulate.a = 0.0
		(node as Label3D).outline_modulate.a = 0.0


func _physics_process(_delta: float) -> void:
	for mob in foes:
		if is_instance_valid(mob):
			mob.hp = POOL
			mob.stats.atk = 0.0
			mob._attack_timer = 9.0
			mob._slam_timer = 9.0
			mob.home = mob.get_meta("post")
			mob.global_position = Vector3(mob.home.x, mob.global_position.y, mob.home.z)
