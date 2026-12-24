extends "res://tests/tools/mode_soak.gd"
## Does the picture stay as it is when the game tidies itself up? The scene is held still
## (time scale 0), drawn, swept three times over, drawn again: the two pictures are compared
## pixel by pixel. Then the game runs on, and the frame times before and after a sweep stand
## side by side (a look built again or a shader compiled again would show as a long frame).
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/tidy_look.tscn -- [zone] [out dir]
## TOON_WORLD_PLAYERS=1 for the crowd.

func _sweep() -> void:
	Housekeeping._play += Housekeeping.EVERY
	Housekeeping._jobs = Housekeeping._list()
	while Housekeeping.sweeping():
		var job: Housekeeping.Job = Housekeeping._jobs[0]
		if job.step():
			if job.gone > 0:
				Housekeeping.last[job.what] = job.gone
			Housekeeping._jobs.pop_front()
	Housekeeping._finish()


func _shot() -> Image:
	for i in 3:
		await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _times(frames: int) -> Array[float]:
	var out: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in frames:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		out.append(float(now - last) / 1000.0)
		last = now
	return out


func _line(times: Array[float]) -> String:
	var s := times.duplicate()
	s.sort()
	return "median %.1f ms, 95%% %.1f ms, longest %.1f ms" % [s[s.size() / 2], s[int(s.size() * 0.95)], s.back()]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	WorldPlayers.persist = false
	var args := OS.get_cmdline_user_args()
	var zone_id := StringName(args[0]) if args.size() > 0 else &"village"
	var out := args[1] if args.size() > 1 else "user://"
	GameSettings.load_settings()
	GameSettings.quality = 2
	Housekeeping.enabled = false
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	Game.delete_save()
	Game.new_profile(&"warrior", "Tidy", FaceKit.default_look())
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	_make_endgame_hero()
	await main.go(zone_id, true)
	await _wait(4.0)
	Engine.time_scale = 0.0
	var a := await _shot()
	# What moves on the wall clock (the town's turning sign) moves without a sweep too: every
	# pixel four plain pictures do not agree on is left out of the judgement.
	var moving := {}
	for i in 4:
		_unlike(a, await _shot(), moving)
	for i in 3:
		_sweep()
	var b := await _shot()
	var changed := {}
	_unlike(a, b, changed)
	var box := _box(moving, a.get_width()).grow(6)
	var outside := changed.keys().filter(func(at: int) -> bool: return not box.has_point(Vector2i(at % a.get_width(), at / a.get_width()))).size()
	print("LOOK %s: %d x %d, moving on their own: %d pixels in %s; changed by three sweeps outside it: %d (%s)" % [Game.current_zone, a.get_width(), a.get_height(), moving.size(), box, outside, Housekeeping.last_line])
	a.save_png(out.path_join("tidy_%s_before.png" % zone_id))
	b.save_png(out.path_join("tidy_%s_after.png" % zone_id))
	Engine.time_scale = 1.0
	await _times(10)
	for turn in 3:
		var before := await _times(25)
		_sweep()
		var after := await _times(25)
		print("FRAMES %d before: %s | after a sweep: %s" % [turn, _line(before), _line(after)])
	get_tree().quit()


## Marks in [param out] the pixels in which the two pictures differ.
func _unlike(a: Image, b: Image, out: Dictionary) -> void:
	var x := a.get_data()
	var y := b.get_data()
	var step := x.size() / (a.get_width() * a.get_height())
	for i in range(0, x.size(), step):
		for k in step:
			if x[i + k] != y[i + k]:
				out[i / step] = true
				break


func _box(pixels: Dictionary, width: int) -> Rect2i:
	var box := Rect2i()
	for at: int in pixels:
		var one := Rect2i(at % width, at / width, 1, 1)
		box = one if box.size == Vector2i.ZERO else box.merge(one)
	return box
