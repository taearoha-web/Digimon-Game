extends "res://tests/tools/smooth_probe.gd"
## LayerRest changes no pixel: every screen of the game opened in the village, time stopped,
## drawn with the closed layers resting, then with every layer drawn as before.
##   xvfb-run godot --rendering-driver opengl3 --resolution 1266x585 --path . res://tests/tools/rest_picture.tscn -- ui free warm=5 out=FOLDER
## "SAME screen": pixels that differ and the largest difference (0-255) between the two, and,
## for the noise of the picture itself, between two pictures without a change in between.
## `buffers`: no pictures, but what a second of play adds to the video memory's buffers when
## everything is drawn as before (never given back; reading a picture back would hide it).
## `world`: the village drawn behind every screen, not only behind the first picture.
var _bad := 0
var _shots := 0
var _asleep: Array[CanvasLayer] = []


func _screens() -> void:
	if "buffers" in flags:
		var held := []
		for old in [false, true]:
			if old:
				print("BUFFERS ", _as_before())
			for i in 60:
				await get_tree().process_frame
			held.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0)
		print("BUFFERS %.2f MB now, %.2f MB as before" % held)
		return
	await _shot("hud")
	# The village behind the screens is the same in both and takes most of the time.
	if not "world" in flags:
		get_tree().root.disable_3d = true
	for tab in GameMenu.TABS:
		main.menu.open_menu(StringName(tab[0]))
		await _wait(0.6)
		await _shot("menu_" + String(tab[0]))
		main.menu.close_menu()
		await _wait(0.3)
	for pair in [[main.shop, "open_shop", "close_shop"], [main.storage, "open_storage", "close_storage"],
			[main.trainer, "open_trainer", "close_trainer"], [main.warp, "open_warp", "close_warp"],
			[main.pvp_screen, "open_lobby", "close_screen"], [main.guildwar_screen, "open_lobby", "close_screen"],
			[main.tower_screen, "open_lobby", "close_screen"], [main.raid_screen, "open_lobby", "close_screen"],
			[main.dungeon_screen, "open_lobby", "close_screen"],
			[main.registry, "open_screen", "close_screen"], [main.guild_screen, "open_screen", "close_screen"]]:
		pair[0].call(pair[1])
		await _wait(0.6)
		await _shot(String((pair[0] as Object).get_script().get_global_name()))
		pair[0].call(pair[2])
		await _wait(0.3)
	await _shot("hud_again")
	print("SAME all: %d pictures, %d differ" % [_shots, _bad])


func _picture(frames: int) -> Image:
	for i in frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _shot(what: String) -> void:
	var speed := Engine.time_scale
	var was := get_tree().paused
	Engine.time_scale = 0.0
	get_tree().paused = true
	await _picture(4)
	var a: Image = await _picture(1)
	var a2: Image = await _picture(3)
	var changed := _as_before()
	var b: Image = await _picture(3)
	_as_now()
	var c: Image = await _picture(3)
	get_tree().paused = was
	Engine.time_scale = speed
	var d := _differ(a2, b)
	var e := _differ(b, c)
	var noise := _differ(a, a2)
	_shots += 1
	_bad += 1 if d[0] > noise[0] or e[0] > noise[0] else 0
	print("SAME %-24s %s: %d pixels differ (max %d), back %d (max %d); noise %d (max %d)" % [what, changed, d[0], d[1], e[0], e[1], noise[0], noise[1]])
	if opt.has("out"):
		a2.save_png("%s/%s_now.png" % [opt.out, what])
		b.save_png("%s/%s_before.png" % [opt.out, what])


## The frozen picture drawn the old way; what that changed.
func _as_before() -> String:
	var rest: LayerRest = main.get_node("LayerRest")
	_asleep.clear()
	for n in main.get_children():
		if n is CanvasLayer and rest.resting(n):
			_asleep.append(n)
			(n as CanvasLayer).custom_viewport = get_tree().root
	return "%2d layers rest" % _asleep.size()


func _as_now() -> void:
	for layer in _asleep:
		layer.custom_viewport = main.get_node("LayerRest")


func _differ(a: Image, b: Image) -> Array:
	var x := a.get_data()
	var y := b.get_data()
	if x == y:
		return [0, 0]
	var step := x.size() / (a.get_width() * a.get_height())
	var n := 0
	var most := 0
	for i in range(0, x.size(), step):
		var m := maxi(absi(x[i] - y[i]), maxi(absi(x[i + 1] - y[i + 1]), absi(x[i + 2] - y[i + 2])))
		if m > 0:
			n += 1
			most = maxi(most, m)
	return [n, most]
