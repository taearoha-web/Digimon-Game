extends Node
## ดาบเหินฟ้า (emperor_heavensword) from its wind-up to the last of its dust, frame by
## frame at the field's own camera: a real cast by a Hero in full ★500 gear, with foes.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --fixed-fps 30 --path . res://tests/tools/heavensword_sheet.tscn -- OUT_DIR WHERE TIMES [QUALITY] [YAW] [FAR]
##   WHERE  "green" / "dark" (a bare stage, quick) or a zone id (the real map)
##   TIMES  seconds after the release, comma separated (negative: the wind-up)
##   YAW    degrees the camera is turned round the hero; FAR its distance (22 as in the field)
## Writes OUT_DIR/<WHERE>_<n>_<time>.png and prints what each frame costs to draw beyond the
## empty scene, and the lead's frame of the skill's own nodes.
const ID := "emperor_heavensword"
var out := ""
var where := ""
var times: Array[float] = []
var yaw := 0.0
var far := 22.0
var field: Node3D
var hero: Hero


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	where = args[1]
	for t in args[2].split(","):
		times.append(float(t))
	DirAccess.make_dir_recursive_absolute(out)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = int(args[3]) if args.size() > 3 else 2
	GameSettings.ult_cutin = false
	GameSettings.combat_hitstop = false
	yaw = deg_to_rad(float(args[4])) if args.size() > 4 else 0.0
	far = float(args[5]) if args.size() > 5 else 22.0
	WorldPresence.enabled = false
	get_window().size = Vector2i(1280, 720)
	get_window().content_scale_size = Vector2i(1280, 720)
	ZoneData.ensure()
	if ZoneData.ZONES.has(StringName(where)):
		await _zone()
	else:
		await _stage()
	await _cast()
	Game.has_profile = false
	get_tree().quit()


func _profile() -> void:
	Game.new_profile(&"warrior", "ดาบ", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": 500, "points": 0, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.equip = {}
	for slot in Star500Gear.SLOTS:
		Game.profile.equip[slot] = Star500Gear.item("warrior", slot)
	Game.profile.party = []
	Game.fill_loadout()
	Game.profile.hp = 10000000
	Game.profile.mp = 1000000


func _stage() -> void:
	Game.set_process(false)
	_profile()
	field = Node3D.new()
	add_child(field)
	var night := where == "dark"
	Scenery.environment(field, Color("20283c") if night else Color("6db4ec"), Color("2c3450") if night else Color("bfe6ff"), Color("7a86b0") if night else Color("ffffff"), Color("9aa6d0") if night else Color("fff2d8"))
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("2a3350") if night else Color("5f9a48"))
	field.add_child(ground)
	hero = Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	var pivot := Node3D.new()
	field.add_child(pivot)
	pivot.position = Vector3(0, 0.9, 0)
	pivot.rotation.y = yaw
	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.rotation_degrees.x = -47.0
	cam.position = Vector3(0, sin(deg_to_rad(47.0)), cos(deg_to_rad(47.0))) * far
	pivot.add_child(cam)
	cam.make_current()
	_foes()
	await get_tree().create_timer(0.3).timeout


func _zone() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	_profile()
	main.title_screen.queue_free()
	main.title_screen = null
	await main.go(StringName(where), true, true)
	field = main.zone
	hero = field.hero
	hero._invulnerable_until = Time.get_ticks_msec() + 6000000
	hero.set_physics_process(false)
	for node in get_tree().get_nodes_in_group("mobs"):
		node.queue_free()
	field.set_process(false)
	hero.global_position = Vector3(0, hero.global_position.y, 0) + Vector3(field.data.get("heavensword_at", Vector3.ZERO))
	var rig = field.camera_rig
	rig.yaw = yaw
	rig.distance = far
	rig._apply_rotation()
	rig.snap_to_target()
	for layer in get_tree().root.find_children("*", "CanvasLayer", true, false):
		layer.visible = false
	_foes()
	await get_tree().create_timer(0.8).timeout


func _foes() -> void:
	var at := hero.global_position
	for p in [Vector3(3.4, 0, 1.6), Vector3(-3.0, 0, 2.6), Vector3(-2.2, 0, -3.4), Vector3(4.2, 0, -2.4)]:
		var mob := Mob.new()
		mob.setup(&"eclipse_warrior", 100, at + p, hero)
		mob.position = at + p
		field.add_child(mob)
		mob.set_physics_process(false)
		mob.hp = 100000000
		mob.max_hp = mob.hp
		if hero.target == null:
			hero.target = mob


func _cost() -> Array:
	return [int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))]


func _cast() -> void:
	var skill := ClassData.find_skill(&"warrior", ID)
	await RenderingServer.frame_post_draw
	var base := _cost()
	hero._cast(skill)
	var t := -float(skill.hit_delay)
	var i := 0
	while i < times.size():
		await get_tree().process_frame
		var node := field.get_node_or_null("AscendUlt_" + ID)
		t = float(node.clock) if node != null and not node.is_queued_for_deletion() else t + get_process_delta_time()
		if t + 0.001 < times[i]:
			continue
		await RenderingServer.frame_post_draw
		var cost := _cost()
		var name_ := "%s/%s_%02d_%.2f.png" % [out, where, i, times[i]]
		get_viewport().get_texture().get_image().save_png(name_)
		print("SHEET %s t=%.2f draws +%d tris +%d" % [name_.get_file(), t, cost[0] - base[0], cost[1] - base[1]])
		i += 1
		t += 0.0
