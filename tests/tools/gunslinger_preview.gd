extends Node3D
## The gunslinger (นักแม่นปืน) in its gear and stances: twin pistols of four tiers at
## idle, then its basic-shot clips (the right pistol, the left one), the spin and the
## double aim, each caught at the shot.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/gunslinger_preview.tscn -- OUT_DIR [GENDER] [BODY] [close|wings]
## "wings": each wing tier worn (Lv.100, ★100, the Dragon God's, ★500), from behind and
## from a three-quarter view behind, and from the side, above and the front (to look for
## holes): OUT_DIR/gunslinger_wings_<tier>_<view>.png.
## Writes OUT_DIR/gunslinger_idle_<tier>.png and OUT_DIR/gunslinger_<clip>.png.
const CLIPS := ["Spellcast_Shoot", "1H_Melee_Attack_Stab", "2H_Melee_Attack_Spin", "Spellcast_Long"]


func _ready() -> void:
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("cfeaff")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.95, 0.97, 1.0); e.ambient_light_energy = 0.75
	var we := WorldEnvironment.new(); we.environment = e; add_child(we)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35, 20, 0); l.light_energy = 0.95; add_child(l)
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(30, 30); g.mesh = pm
	g.material_override = MeshKit.toon(Color("9fdc8c")); add_child(g)
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0] if args.size() > 0 else "user://"
	DirAccess.make_dir_recursive_absolute(out_dir)
	var gender := int(args[1]) if args.size() > 1 else 0
	var body := int(args[2]) if args.size() > 2 else 0
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	var cls := &"gunslinger"
	var cam := Camera3D.new(); add_child(cam)
	cam.fov = 34
	cam.position = Vector3(0, 1.4, 4.6); cam.rotation_degrees = Vector3(-6, 0, 0)
	# CLOSE (a fourth argument "close"): the hands and pistols up close.
	if args.size() > 3 and args[3] == "close":
		cam.position = Vector3(0, 1.1, 2.2)
	var look := FaceKit.default_look(); look["gender"] = gender; look["body"] = body
	if args.size() > 3 and args[3] == "wings":
		var tiers := {"lv100": ItemData.wings(rng, "gunslinger", 3), "star100": StarWingData.item("gunslinger", rng, 4),
			"dragon": DragonGearData.wings(cls, rng), "heaven": Star500Gear.item("gunslinger", "wings")}
		for t in tiers:
			# back and three-quarter for the sheet; side, top and front to look for holes.
			var views := {"back": 180.0, "threequarter": 145.0, "side": 90.0, "top": 180.0, "front": 0.0}
			for view in views:
				var h := HeroVisual.new(); add_child(h)
				h.setup(cls, "", true, {"weapon": ItemData.generate(75, cls, rng, 2, "weapon"), "wings": tiers[t]}, look)
				h.rotation_degrees.y = views[view]
				cam.position = Vector3(0, 1.85, 7.0); cam.rotation_degrees = Vector3(-6, 0, 0)
				if view == "top":
					cam.position = Vector3(0, 6.2, 1.6); cam.rotation_degrees = Vector3(-74, 0, 0)
				await get_tree().create_timer(0.9).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/gunslinger_wings_%s_%s.png" % [out_dir, t, view])
				h.queue_free()
				await get_tree().process_frame
		get_tree().quit()
		return
	for tier in [0, 3, 6, 9]:
		var h := HeroVisual.new(); add_child(h); h.setup(cls, "", true, {"weapon": ItemData.generate(tier * 10 + 5, cls, rng, 2, "weapon")}, look)
		h.rotation_degrees.y = 25
		await get_tree().create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/gunslinger_idle_%d.png" % [out_dir, tier])
		h.queue_free()
		await get_tree().process_frame
	for clip in CLIPS:
		var h := HeroVisual.new(); add_child(h); h.setup(cls, "", true, {"weapon": ItemData.generate(75, cls, rng, 2, "weapon")}, look)
		h.rotation_degrees.y = 35
		await get_tree().create_timer(0.4).timeout
		var length := h.action(clip, 1.0)
		await get_tree().create_timer(maxf(0.05, length * 0.42)).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/gunslinger_%s.png" % [out_dir, clip])
		h.queue_free()
		await get_tree().process_frame
	get_tree().quit()
