extends Node3D
## The gear ladder of a class on one sheet: every tier worn in full (weapon, armour, wings),
## front and back, from the first weapon to the Chatur set.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/gear_ladder.tscn -- OUT_DIR class[,class] [tier,tier] [nowings]
## Writes OUT_DIR/ladder_<class>.jpg.
const TIERS := ["lv10", "lv50", "lv100", "star50", "star100", "star150", "star200", "divine", "set", "dragon", "sky", "heaven", "chatur"]
const NAMES := {"lv10": "Lv.10", "lv50": "Lv.50", "lv100": "Lv.100", "star50": "★50", "star100": "★100", "star150": "★150", "star200": "★200", "divine": "เทพ", "set": "เซ็ต ★250", "dragon": "มังกร ★300", "sky": "นภา ★350", "heaven": "เทวาลัย ★500", "chatur": "จตุรเทพ"}
const TILE := Vector2i(330, 340)
const COLS := 6
const SLOTS := ["weapon", "armor", "helm", "boots", "ring", "amulet"]


func _star(cls: String, slot: String, stars: int) -> Dictionary:
	var it := {"kind": "equip", "slot": slot, "class": cls, "star_class": cls, "star_tier": stars, "base": String(StarGearData.WEAPON_KIND[cls]) if slot == "weapon" else slot, "rarity": 3, "level": 100 + stars, "name": ""}
	it["look"] = StarGearData.look_of(it)
	return it


func gear(cls: String, tier: String) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var e := {}
	match tier:
		"lv10", "lv50", "lv100":
			for s in SLOTS:
				e[s] = ItemData.generate(int(tier.substr(2)), StringName(cls), rng, 3, s)
			if tier == "lv100":
				e["wings"] = ItemData.wings(rng, cls, 3)
		"star50", "star100", "star150", "star200":
			for s in SLOTS:
				e[s] = _star(cls, s, int(tier.substr(4)))
			e["wings"] = ItemData.wings(rng, cls, 3) if tier == "star50" else StarWingData.item(cls, rng, 4)
		"divine":
			for s in DivineGearData.SLOTS:
				e[s] = DivineGearData.item(StringName(cls), s, rng)
		"set", "dragon":
			for s in SetGearData.SLOTS:
				e[s] = SetGearData.item(cls, s)
			if tier == "dragon":
				e["weapon"] = DragonGearData.weapon(StringName(cls), rng)
				e["wings"] = DragonGearData.wings(cls, rng)
			else:
				e["wings"] = StarWingData.item(cls, rng, 4)
		"sky":
			for s in Star350Gear.SLOTS:
				e[s] = Star350Gear.item(cls, s)
			e["wings"] = DragonGearData.wings(cls, rng)
		"heaven":
			for s in Star500Gear.SLOTS:
				e[s] = Star500Gear.item(cls, s)
		"chatur":
			for s in ChaturGear.SLOTS:
				e[s] = ChaturGear.item(cls, s)
	return e


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var tiers: PackedStringArray = args[2].split(",") if args.size() > 2 else PackedStringArray(TIERS)
	DirAccess.make_dir_recursive_absolute(args[0])
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = TILE
	get_window().content_scale_size = TILE
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("8fb0cf")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.90, 0.98)
	env.ambient_light_energy = 0.42  # (the meadow's light at noon, a touch brighter)
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.68
	sun.light_color = Color("fff2dc")
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("9fcf8c"))
	add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	var layer := CanvasLayer.new()
	add_child(layer)
	var label := Label.new()
	label.position = Vector2(8, 2)
	label.add_theme_font_override("font", load("res://assets/fonts/Mitr-Medium.ttf"))
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_outline_color", Color("2a2030"))
	label.add_theme_constant_override("outline_size", 7)
	layer.add_child(label)
	for cls in args[1].split(","):
		var shots: Array[Image] = []
		for i in tiers.size():
			var hero := HeroVisual.new()
			add_child(hero)
			var look: Dictionary = FaceKit.default_look().duplicate()
			look["gender"] = i % 2
			var worn := gear(cls, tiers[i])
			if args.size() > 3 and args[3] == "nowings":
				worn.erase("wings")
			hero.setup(StringName(cls), "", true, worn, look)
			await get_tree().create_timer(0.45).timeout
			for yaw in [30.0, 180.0]:
				var mid := Vector3(0, 1.3, 0)
				var dir := Vector3(sin(deg_to_rad(yaw)), 0.16, cos(deg_to_rad(yaw)))
				cam.position = mid + dir * 6.4
				cam.look_at(mid)
				sun.rotation_degrees = Vector3(-35, yaw + 25, 0)
				label.text = "%s  %s" % [NAMES[tiers[i]], String(ClassData.get_class_data(StringName(cls)).name) if i == 0 else ""]
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				shots.append(img)
			hero.queue_free()
			await get_tree().process_frame
		var sheet := Image.create(TILE.x * COLS, TILE.y * ceili(shots.size() / float(COLS)), false, Image.FORMAT_RGB8)
		sheet.fill(Color("8fb0cf"))
		for i in shots.size():
			sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, shots[i].get_size()), Vector2i((i % COLS) * TILE.x, (i / COLS) * TILE.y))
		sheet.save_jpg(args[0].path_join("ladder_%s.jpg" % cls), 0.86)
		print("ladder ", cls)
	get_tree().quit()
