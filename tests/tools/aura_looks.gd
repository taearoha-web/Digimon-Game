extends "res://tests/tools/gear_ladder.gd"
## The aura looks (EnhanceFx.LOOK) worn in the real game: one map, its light, one hero.
##   godot --path . res://tests/tools/aura_looks.tscn -- OUT_PREFIX class tier plus[,plus] look[,look] view[,view] [map] [frames] [gender] [clip:second]
## Views: back front near game side weapon top. Writes OUT_<look>_<plus>_<view>[_NN].jpg (640 x 640).
const VIEWS := {"back": [180.0, 6.0, 1.35, 0.3, 40.0], "front": [20.0, 6.0, 1.35, 0.14, 40.0], "near": [-22.0, 3.6, 1.4, 0.08, 40.0],
	"game": [180.0, 9.0, 1.2, 0.62, 45.0], "side": [90.0, 6.0, 1.3, 0.2, 40.0], "weapon": [-40.0, 3.0, 0.95, 0.15, 40.0], "arm": [20.0, 3.3, 0.95, 0.1, 40.0, -0.8], "orbit": [180.0, 6.2, 1.35, 0.22, 40.0], "top": [30.0, 6.0, 0.9, 0.95, 40.0]}
var main: Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	while args.size() < 10:
		args.append("")
	var cls := StringName(args[1])
	get_window().size = Vector2i(640, 640)
	GameSettings.quality = 2
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Game.new_profile(cls, "ออร่า")
	Game.profile["level"] = 100
	Game.profile["adv"] = 4
	if args[8] != "":
		Game.profile["gender"] = int(args[8])
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	await main.go(StringName(args[6]) if args[6] != "" else &"meadow", true)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var hero: Node3D = main.zone.hero
	hero.set_physics_process(false)
	var visual: HeroVisual = hero.find_children("*", "HeroVisual", true, false)[0]
	var cam := Camera3D.new()
	main.zone.add_child(cam)
	cam.make_current()
	var frames := maxi(int(args[7]), 1)
	for look in args[4].split(","):
		EnhanceFx.LOOK = int(look)
		await get_tree().process_frame
		for plus in args[3].split(","):
			var worn := gear(args[1], args[2])
			for slot in worn:
				if not slot in ["ring", "amulet"]:
					worn[slot]["plus"] = int(plus)
				Game.profile.equip[slot] = worn[slot]
			Game.inventory_changed.emit()
			visual.set_equipment({})
			visual.set_equipment(Game.profile.equip)
			await get_tree().create_timer(1.6).timeout
			if args[9] != "":
				visual.play(args[9].get_slice(":", 0), 0.0)
				visual.anim.seek(float(args[9].get_slice(":", 1)), true)
				visual.anim.pause()
			for own in [hero._ring, hero._self_ring]:
				if own != null:
					own.visible = int(look) == 0
			for view in args[5].split(","):
				var v: Array = VIEWS[view]
				var at := hero.global_position
				var a := visual.global_rotation.y + deg_to_rad(v[0])
				var mid := at + Vector3(0, v[2], 0)
				if v.size() > 5:
					mid += Vector3(cos(a), 0, -sin(a)) * v[5] + Vector3(0, float(OS.get_environment("ARM_Y")), 0)
				cam.fov = v[4]
				cam.global_position = mid + Vector3(sin(a), v[3], cos(a)).normalized() * v[1]
				cam.look_at(mid)
				for f in frames:
					await get_tree().process_frame
					if view == "orbit":
						var b := a + TAU * f / frames
						cam.global_position = mid + Vector3(sin(b), v[3], cos(b)).normalized() * v[1]
						cam.look_at(mid)
					await RenderingServer.frame_post_draw
					if f == 0:
						print("SAY look %s +%s %s draws %d primitives %d" % [look, plus, view, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
					var img := get_viewport().get_texture().get_image()
					img.convert(Image.FORMAT_RGB8)
					img.save_jpg("%s_%s_%s_%s%s.jpg" % [args[0], look, plus, view, ("_%02d" % f) if frames > 1 else ""], 0.92)
	get_tree().quit()
