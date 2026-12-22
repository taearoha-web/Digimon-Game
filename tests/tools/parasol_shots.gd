extends Node3D
## จอมเวทย์ร่ม's skills cast for real by a Hero and seen from the game's own camera
## distance, in daylight: one row of frames per skill (wind-up, release, after).
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/parasol_shots.tscn -- OUT_DIR [id,id|basic|mesh|all] [t,t,...] [q0|q1|q2] [cN camera distance] [pN pitch] [yN camera turn, radians] [jN which blow of the basic combo] [kCLASS another class, to compare draws]
## Times are seconds from the button press; negative ones count back from the release.
const TestHero := preload("res://tests/integration/test_hero.gd")
const TILE := Vector2i(640, 360)
var cam: Camera3D
var title: Label
var dist := 8.0
var pitch := -25.0
var turn := 0.42
var combo := 0
var cls := &"parasol"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings(); GameSettings.quality = 2
	var times: Array = []
	for i in range(2, args.size()):
		var a := String(args[i])
		if a.begins_with("q"): GameSettings.quality = int(a.substr(1))
		elif a.begins_with("c"): dist = float(a.substr(1))
		elif a.begins_with("y"): turn = float(a.substr(1))
		elif a.begins_with("k"): cls = StringName(a.substr(1))
		elif a.begins_with("j"): combo = int(a.substr(1))
		elif a.begins_with("p"): pitch = -float(a.substr(1))
		else:
			for t in a.split(","): times.append(float(t))
	get_window().size = Vector2i(1280, 720); get_window().content_scale_size = Vector2i(1280, 720)
	Scenery.environment(self, Color("6fb4e8"), Color("cfe6f0"), Color("d3e5f0"), Color("ffedda"))
	var ground := MeshInstance3D.new(); var plane := PlaneMesh.new(); plane.size = Vector2(160, 160)
	ground.mesh = plane; ground.material_override = MeshKit.toon(Color("7fae62")); add_child(ground)
	cam = Camera3D.new(); cam.fov = 58.0; add_child(cam); cam.make_current()
	var layer := CanvasLayer.new(); add_child(layer)
	title = Label.new(); title.position = Vector2(20, 10)
	title.add_theme_font_override("font", load("res://assets/fonts/Mitr-Medium.ttf"))
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_outline_color", Color("1b1b24"))
	title.add_theme_constant_override("outline_size", 12)
	layer.add_child(title)
	var pick := String(args[1]) if args.size() > 1 else "all"
	if pick == "mesh":
		await _meshes(out_dir)
	else:
		for skill in ClassData.pool(cls):
			if String(skill.shape) != "beam" and (pick == "all" and not skill.has("star") or String(skill.id) in pick.split(",")):
				await _strip(out_dir, skill, times)
		if pick == "all" or "basic" in pick.split(","):
			await _strip(out_dir, {}, times)
	Game.has_profile = false
	get_tree().quit()


func _meshes(out_dir: String) -> void:
	var stage := Node3D.new(); add_child(stage)
	var kit := ParasolMeshes.K.open(stage, Vector3.ZERO, 30.0, "Stage", Vector3.ZERO)
	var P := ParasolMeshes
	cam.fov = 35; cam.position = Vector3(0, 5.2, 11.5); cam.look_at(Vector3(0, 1.3, 0))
	for k in 5:
		kit.add(P.get_mesh("parasol"), P.PAPER, {"open": [0.0, 0.3, 0.65, 1.0, 1.0][k]}, Vector3(-4.2 + 1.9 * k, 2.6, -1), Vector3.ONE * 0.85, Vector3(0.35 if k < 4 else -1.9, 0.2, 0), 0.0, 30.0)
	kit.add(P.get_mesh("chatr"), P.PAPER, {"open": 1.0, "canopy_a": Color("ffb0c8"), "canopy_b": Color("a8d8ff")}, Vector3(4.7, 0.4, -0.5), Vector3.ONE, Vector3.ZERO, 0.0, 30.0)
	for k in 3:
		kit.add(P.get_mesh("peony"), P.PETAL, {"bloom": [0.15, 0.55, 1.0][k]}, Vector3(-4 + 1.8 * k, 0.4, 1.6), Vector3.ONE * 0.8, Vector3(0.5, 0, 0), 0.0, 30.0)
	kit.add(P.get_mesh("blossom"), P.PETAL, {}, Vector3(1.0, 0.4, 2), Vector3.ONE * 0.5, Vector3(0.6, 0, 0), 0.0, 30.0)
	kit.add(P.get_mesh("sakura"), P.PETAL, {}, Vector3(2.2, 0.4, 2), Vector3.ONE * 0.5, Vector3(0.6, 0, 0), 0.0, 30.0)
	kit.add(P.get_mesh("petal"), P.PETAL, {}, Vector3(3.2, 0.4, 2), Vector3.ONE * 0.7, Vector3(0.6, 0.6, 0), 0.0, 30.0)
	kit.add(ParasolMeshes.K.mesh("quad"), P.SILK, {"mode": 2, "p1": 1.0, "prism": 0.0}, Vector3(-2.4, 0.03, -3.5), Vector3.ONE * 2.2, Vector3(-PI / 2, 0, 0), 0.0, 30.0)
	kit.add(ParasolMeshes.K.mesh("quad"), P.SILK, {"mode": 2, "p1": 1.0}, Vector3(2.4, 0.03, -3.5), Vector3.ONE * 2.2, Vector3(-PI / 2, 0, 0), 0.0, 30.0)
	kit.add(P.get_mesh("curtain"), P.SILK, {"mode": 1, "p1": 1.1, "prism": 0.0}, Vector3(6.4, 0.0, -4), Vector3(1.2, 2.4, 1.2), Vector3.ZERO, 0.0, 30.0)
	kit.add(P.get_mesh("spiral"), P.SILK, {"mode": 0, "life": 3.0}, Vector3(-6.4, 0.0, -4), Vector3(1.2, 2.4, 1.2), Vector3.ZERO, 0.0, 30.0)
	kit.add(P.K.mesh("quad"), P.SILK, {"mode": 4, "life": 2.0}, Vector3(0, 1.5, -7), Vector3.ONE * 4, Vector3.ZERO, 0.0, 30.0)
	kit.add(P.K.mesh("quad"), P.SILK, {"mode": 3, "life": 4.0}, Vector3(5, 0.03, 1.5), Vector3.ONE * 2.0, Vector3(-PI / 2, 0, 0), 0.0, 30.0)
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir + "/mesh.png")
	stage.queue_free()


func _profile() -> void:
	Game.new_profile(cls, "Star QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.look = {"gender": 1}
	Game.profile.hp = 1000000; Game.profile.mp = 1000000
	Game.profile.party = []
	TestHero.ready_skills()


func _strip(out_dir: String, skill: Dictionary, times: Array) -> void:
	_profile()
	var field := Node3D.new(); add_child(field)
	var hero := Hero.new(); hero.field = field; field.add_child(hero)
	hero.set_physics_process(false); hero.position = Vector3(0, 0, 3.5)
	var spots := [Vector3(0.4, 0, -2.6), Vector3(-2.4, 0, -3.8), Vector3(2.6, 0, -4.6), Vector3(-0.8, 0, -6.2), Vector3(3.6, 0, -1.4), Vector3(-3.8, 0, -1.2), Vector3(1.6, 0, -7.6), Vector3(-3.4, 0, -7.0), Vector3(4.6, 0, -6.6)]
	if not skill.is_empty() and String(skill.shape) == "burst":
		spots = [Vector3(2.4, 0, 1.0), Vector3(-2.8, 0, 1.6), Vector3(0.6, 0, -0.6), Vector3(3.8, 0, 4.4), Vector3(-3.8, 0, 4.8)]
	elif skill.is_empty() or String(skill.shape) in ["single", "self"]:
		spots = [spots[0]]
		if skill.is_empty() and not bool(Game.class_data().attack.projectile): spots = [Vector3(0.5, 0, 1.4)]
	for p in spots:
		var mob := Mob.new(); mob.setup(&"eclipse_warrior", 100, p, hero); mob.position = p
		field.add_child(mob); mob.set_physics_process(false)
		mob.hp = 100000000; mob.max_hp = mob.hp
		if hero.target == null: hero.target = mob
	hero._facing = atan2(hero.target.position.x, hero.target.position.z - 3.5)
	if "rotation" in hero.visual: hero.visual.rotation.y = hero._facing
	await get_tree().create_timer(0.3).timeout
	var p := deg_to_rad(pitch)
	var pivot := hero.position + Vector3.UP * 1.15
	cam.fov = 58.0
	cam.position = pivot + Vector3(0.0, -sin(p), cos(p)).rotated(Vector3.UP, turn) * dist
	cam.rotation = Vector3(p, turn, 0)
	var release := 0.22 if skill.is_empty() else float(skill.hit_delay)
	title.text = "โจมตีธรรมดา" if skill.is_empty() else "%s  Lv.%d" % [String(skill.name), int(skill.get("level", 1))]
	var marks: Array = times if not times.is_empty() else [-0.08, release + 0.06, release + 0.25, release + 0.6]
	marks = marks.map(func(t): return release + t if t < 0.0 else t)
	marks.sort()
	SkillShow._recent_shows.clear()
	var frames: Array[Image] = []
	hero._combo = combo
	if skill.is_empty(): hero._basic_attack()
	else: hero._cast(skill)
	var clock := 0.0
	var step := 1.0 / 30.0
	Engine.max_fps = 0
	var draws := []
	for t in marks:
		while clock < float(t):
			await get_tree().process_frame
			clock += get_process_delta_time()
		await RenderingServer.frame_post_draw
		draws.append(int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)))
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(TILE.x, TILE.y, Image.INTERPOLATE_LANCZOS)
		frames.append(img)
	var sheet := Image.create(TILE.x * frames.size(), TILE.y, false, Image.FORMAT_RGBA8)
	for i in frames.size():
		sheet.blit_rect(frames[i], Rect2i(Vector2i.ZERO, TILE), Vector2i(i * TILE.x, 0))
	sheet.save_png("%s/%s.png" % [out_dir, ("basic%d" % combo if combo > 0 else "basic") if skill.is_empty() else String(skill.id)])
	print("STRIP ", title.text, " draws ", draws)
	field.queue_free(); await field.tree_exited
	await get_tree().create_timer(0.1).timeout
