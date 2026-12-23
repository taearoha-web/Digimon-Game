extends "res://tests/tools/gear_ladder.gd"
## What a crowd in worn gear costs: every class in each tier at once (as other players are
## dressed), memory and triangles of one frame that shows them all.
##   xvfb-run -a godot --rendering-driver opengl3 --path . res://tests/tools/gear_crowd.tscn -- tier[,tier]
func _ready() -> void:
	var tiers := OS.get_cmdline_user_args()[0].split(",")
	Game.set_process(false)
	GameSettings.quality = 1
	get_window().size = Vector2i(960, 540)
	var cam := Camera3D.new()
	cam.fov = 60
	add_child(cam)
	cam.position = Vector3(0, 9, 17)
	cam.look_at(Vector3(0, 0, -2))
	for i in 6:
		await get_tree().process_frame
	var mem0 := OS.get_static_memory_usage()
	var buf0 := Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)
	var tex0 := Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	var t0 := Time.get_ticks_msec()
	var n := 0
	for cls in ClassData.CLASSES.keys().filter(func(c): return String(c) != "vagabond"):
		for tier in tiers:
			var hero := HeroVisual.new()
			hero.decor_light = true
			add_child(hero)
			hero.position = Vector3((n % 12) * 2.0 - 11.0, 0, -(n / 12) * 2.4)
			hero.setup(StringName(cls), "", true, gear(String(cls), tier), FaceKit.default_look())
			n += 1
	var built := Time.get_ticks_msec() - t0
	for i in 20:
		await get_tree().process_frame
	var mb := 1.0 / 1048576.0
	print("crowd %d heroes | build %d ms | memory %.1f MB | mesh buffers %.1f MB | textures %.1f MB | triangles %d | draws %d" % [n, built,
		(OS.get_static_memory_usage() - mem0) * mb, (Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) - buf0) * mb,
		(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) - tex0) * mb,
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	get_tree().quit()
