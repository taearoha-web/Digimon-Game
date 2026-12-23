extends "res://tests/tools/gear_ladder.gd"
## Worn gear in the real game: main.tscn, a real map, its light and the third-person camera,
## one row a tier: from behind as played, three quarters, and close.
##   xvfb-run -a godot --rendering-driver opengl3 --path . res://tests/tools/gear_field.tscn -- OUT.jpg class tier[,tier] [map] [clip:second] [nowings]
var main: Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	while args.size() < 6:
		args.append("")
	var cls := StringName(args[1])
	get_window().size = Vector2i(1280, 720)
	GameSettings.quality = 2
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Game.new_profile(cls, "ช่างชุด")
	Game.profile["level"] = 100
	Game.profile["adv"] = 4
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	await main.go(StringName(args[3]) if args[3] != "" else &"meadow", true)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var hero: Node3D = main.zone.hero
	hero.set_physics_process(false)
	var visual: HeroVisual = hero.find_children("*", "HeroVisual", true, false)[0]
	var cam := Camera3D.new()
	cam.fov = 40
	main.zone.add_child(cam)
	cam.make_current()
	var shots: Array[Image] = []
	for tier in args[2].split(","):
		var worn := gear(args[1], tier)
		if args[5] == "nowings":
			worn.erase("wings")
		for slot in worn:
			Game.profile.equip[slot] = worn[slot]
		Game.inventory_changed.emit()
		await get_tree().create_timer(0.8).timeout
		if args[4] != "":
			visual.play(args[4].get_slice(":", 0), 0.0)
			visual.anim.seek(float(args[4].get_slice(":", 1)), true)
			visual.anim.pause()
		var at := hero.global_position
		for view in [[180.0, 6.4, 1.2, 0.42], [28.0, 5.0, 1.15, 0.16], [-20.0, 3.4, 1.35, 0.1]]:
			var a := visual.global_rotation.y + deg_to_rad(view[0])
			var mid := at + Vector3(0, view[2], 0)
			cam.global_position = mid + Vector3(sin(a), view[3], cos(a)).normalized() * view[1]
			cam.look_at(mid)
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			shots.append(img.get_region(Rect2i(340, 60, 600, 600)))
	var sheet := Image.create(1800, 600 * (shots.size() / 3), false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(0, 0, 600, 600), Vector2i((i % 3) * 600, (i / 3) * 600))
	sheet.save_jpg(args[0], 0.88)
	get_tree().quit()
