extends "res://tests/tools/gear_ladder.gd"
## Riders in full gear on their mounts, one row a look, one column a view.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/ride_shot.tscn -- OUT.jpg class[,class] tier[,tier] mount[,mount] [plus] [wing mode[,mode]: 0 stand, 1 fly, 2 fold] [view,...] [gender] [run]
const RIDE_VIEWS := {"side": [90.0, 7.4, 0.12], "front": [35.0, 7.4, 0.16], "back": [180.0, 8.4, 0.42], "far": [-90.0, 7.4, 0.12], "top": [150.0, 8.4, 0.8]}
const RIDE_TILE := Vector2i(520, 500)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	while args.size() < 9:
		args.append("")
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = RIDE_TILE
	get_window().content_scale_size = RIDE_TILE
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("6f86a8")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.86, 0.90, 0.98)
	env.environment.ambient_light_energy = 0.42
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.68
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("7f9f8c"))
	add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	Game.new_profile(&"warrior", "Ride")
	var views: PackedStringArray = (args[6] if args[6] != "" else "side,front,back").split(",")
	var modes: PackedStringArray = (args[5] if args[5] != "" else "0").split(",")
	var rows: Array = []
	for cls in args[1].split(","):
		for tier in args[2].split(","):
			for id in args[3].split(","):
				for mode in modes:
					var mount := MountVisual.new()
					add_child(mount)
					mount.build(id)
					var hero := HeroVisual.new()
					add_child(hero)
					var worn := gear(cls, tier)
					for slot in worn:
						if not slot in ["ring", "amulet"]:
							worn[slot]["plus"] = int(args[4])
					var look: Dictionary = FaceKit.default_look().duplicate()
					look["gender"] = int(args[7])
					hero.setup(StringName(cls), "", true, worn, look)
					hero.set_wing_mode(int(mode))
					var speed := 5.0 if args[8] == "run" else 0.0
					var until := Time.get_ticks_msec() + 900
					while Time.get_ticks_msec() < until:
						MountVisual.carry(mount, hero, 0.0, speed, 6.0, Hero.RIDE_UPPER)
						await get_tree().process_frame
					var row: Array[Image] = []
					for view in views:
						var v: Array = RIDE_VIEWS[view]
						var mid := Vector3(0, 1.75, 0)
						var a := deg_to_rad(v[0])
						cam.position = mid + Vector3(sin(a), v[2], cos(a)).normalized() * v[1]
						cam.look_at(mid)
						sun.rotation_degrees = Vector3(-35, v[0] + 25, 0)
						for f in 2:
							MountVisual.carry(mount, hero, 0.0, speed, 6.0, Hero.RIDE_UPPER)
							await RenderingServer.frame_post_draw
						var img := get_viewport().get_texture().get_image()
						img.convert(Image.FORMAT_RGB8)
						row.append(img)
					rows.append(row)
					print("SAY row %d: %s %s %s wings %s, clip %s" % [rows.size(), cls, tier, id, mode, hero.current])
					hero.queue_free()
					mount.queue_free()
					await get_tree().process_frame
	var sheet := Image.create(RIDE_TILE.x * views.size(), RIDE_TILE.y * rows.size(), false, Image.FORMAT_RGB8)
	for r in rows.size():
		for c in views.size():
			sheet.blit_rect(rows[r][c], Rect2i(Vector2i.ZERO, RIDE_TILE), Vector2i(c * RIDE_TILE.x, r * RIDE_TILE.y))
	sheet.save_jpg(args[0], 0.9)
	get_tree().quit()
