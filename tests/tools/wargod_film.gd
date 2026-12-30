extends Node
## The Lancer's ร่างเทพสงครามสี่กร (combat/chatur_ult/chatur_indra_vajra.gd) cast for real in
## the game scene by a 500-star hero in the whole Chatur set: two packs of foes, the second a
## walk away. Frames OUT/NNN.jpg, 15 a second.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 15 \
##     --path . res://tests/tools/wargod_film.tscn -- OUT VIEW SECONDS [MAP] [YAW] [QUALITY] [FROM]
##   VIEW  game (the player's own camera, YAW degrees round) or low (a camera of its own beside the fight)
##   FROM  seconds after the release from which frames are kept
## Prints the most that was drawn beyond the empty field in one frame.
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const SIZE := Vector2i(960, 540)
const POOL := 1000000000000000
const ID := "chatur_indra_vajra"
var foes: Array[Mob] = []
var hero: Hero


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := String(args[0])
	var view := String(args[1])
	var seconds := float(args[2])
	var map := StringName(args[3]) if args.size() > 3 else &"meadow"
	var yaw := deg_to_rad(float(args[4])) if args.size() > 4 else 0.0
	var from := float(args[6]) if args.size() > 6 else -2.0
	get_window().size = SIZE
	GameSettings.load_settings()
	GameSettings.quality = int(args[5]) if args.size() > 5 else 2
	DayNight.fixed_hour = 15.0
	GameSettings.ult_cutin = false
	var main: Node = null
	if map != &"green":
		main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
		add_child(main)
	await get_tree().create_timer(0.4).timeout
	Probe.build(&"lancer", 100, 500)
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
		var item := ChaturGear.item("lancer", slot)
		if slot not in ["ring", "amulet"]:
			item["plus"] = 10
		Game.profile.equip[slot] = item
	for s in SkillBook.stages("lancer"):
		Game.books()[String(s.id)] = 1
	for key in ["str", "int", "dex", "vit"]:
		Game.profile.attrs[key] = maxi(int(Game.profile.attrs.get(key, 0)), 600)
	Game.profile.loadout = []
	Game.profile.bar_off = []
	Game.playing = true
	var zone: Node3D
	var base := Vector3.ZERO
	if main == null:
		zone = _stage()
	else:
		main.title_screen.queue_free()
		main.title_screen = null
		await main.go(map, true)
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
		base = zone._boss_spot
		base.y = 0.0
	hero.global_position = base + Vector3(0, hero.global_position.y, 4.0)
	hero.velocity = Vector3.ZERO
	for pack in 2:
		for i in 6:
			var a := TAU * i / 5.0
			var r := 0.0 if i == 5 else 2.6
			var mob := Mob.new()
			var spot := base + Vector3(cos(a) * r * 1.2 + pack * -11.0, 0.3, -2.4 + sin(a) * r + pack * 3.0)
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
	var skill := ClassData.find_skill(&"lancer", ID)
	Game.equip_skill(ID, 0)
	var at := -1
	var all: Array = Game.class_data().skills
	for i in all.size():
		if String(all[i].get("id", "")) == ID:
			at = i
	hero.set_target(foes[5])
	hero.engaged = false
	var rig = zone.camera_rig
	rig.yaw = yaw
	rig._apply_rotation()
	rig.snap_to_target()
	if view == "low":
		var cam := Camera3D.new()
		cam.fov = 52
		cam.far = 220.0
		zone.add_child(cam)
		cam.global_position = base + Vector3(9.0, 6.4, 15.5)
		cam.look_at(base + Vector3(-3.4, 2.7, -0.6))
		cam.make_current()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var tris := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var most := [0, 0]
	Game.profile.mp = hero.stats.max_mp
	print("SAY cast '%s' of %s index %d" % [hero.use_skill(at), skill.name, at])
	DirAccess.make_dir_recursive_absolute(out)
	var n := 0
	var kept := 0
	while n < int(seconds * 15.0):
		await RenderingServer.frame_post_draw
		n += 1
		var form := zone.get_node_or_null("AscendUlt_" + ID)
		var t := float(form.clock) if form != null else (-1.0 if n < 30 else 99.0)
		if form != null and t > 5.2 and hero.target == foes[5]:
			hero.set_target(foes[11])
			hero.engaged = true
		if form != null:
			most[0] = maxi(most[0], int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)) - draws)
			most[1] = maxi(most[1], int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)) - tris)
		if t < from:
			continue
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg(out.path_join("%03d.jpg" % kept), 0.92)
		kept += 1
		if kept % 15 == 1:
			print("SAY frame %d clock %.2f thrown %s windows %.0f draws +%d" % [kept - 1, t, form.thrown if form != null else "-", float(form.figure.windows.size()) if form != null and is_instance_valid(form.figure) else 0.0, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)) - draws])
	print("SAY done: most drawn beyond the empty field +%d draws +%d tris; foes hit %d; hero shown %s, camera back %.2f / %.2f" % [most[0], most[1], foes.filter(func(m): return m.has_meta("hurt")).size(), hero.visual.visible, rig._target_distance, rig.height_offset])
	get_tree().quit()


## A bare green field with the field's own camera: quick to draw.
func _stage() -> Node3D:
	InputSetup.ensure_defaults()
	var field := WarStage.new()
	add_child(field)
	Scenery.environment(field, Color("6db4ec"), Color("bfe6ff"), Color("ffffff"), Color("fff2d8"))
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("5f9a48"))
	field.add_child(ground)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(160, 1, 160)
	shape.shape = box
	shape.position.y = -0.5
	body.add_child(shape)
	field.add_child(body)
	hero = Hero.new()
	hero.field = field
	field.add_child(hero)
	var rig := ThirdPersonCamera.new()
	rig.target = hero
	rig.pitch_degrees = -47.0
	rig.min_pitch = -56.0
	rig.max_pitch = -38.0
	rig.distance = 22.0
	rig.min_distance = 14.0
	rig.max_distance = 32.0
	rig.height_offset = 0.9
	rig.base_fov = 40.0
	rig.far_plane = 150.0
	field.add_child(rig)
	field.camera_rig = rig
	hero.camera_rig = rig
	return field


class WarStage:
	extends Node3D
	var camera_rig: ThirdPersonCamera


## The damage numbers would cover the art: left out of the picture only.
func _process(_delta: float) -> void:
	for node in get_tree().root.find_children("*", "Label3D", true, false):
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
