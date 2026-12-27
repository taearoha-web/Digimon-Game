extends Node
## What the screen shows while the game has a lot to tell: the field, the field with the
## events open, and an answer in the menu.
##   godot --path . res://tests/tools/quiet_shot.tscn -- OUT_PREFIX map
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_jpg(path, 0.9)


func _tap(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		Input.parse_input_event(e)
		await get_tree().process_frame


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	get_window().size = Vector2i(1600, 737)
	GameSettings.quality = 2
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Game.new_profile(&"mechanic", "Lnw")
	Game.profile["level"] = 36
	Game.profile["adv"] = 1
	Game.profile.flags[Tutorial.FLAG] = Tutorial.DONE
	Game.profile["pet"] = {"id": "fire"}
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	await main.go(StringName(args[1]), true)
	await get_tree().create_timer(2.0).timeout
	Game.say("เขากวางเรืองแสงตกแล้ว! เอาไปสร้าง/อัปเลเวลกวางเรืองแสงที่เมนู สัตว์ขี่", &"item")
	Game.leveled_up.emit(37)
	Announcer.broadcast("ลูน่า ได้รับ ดาบเทพมังกร จากเกาะลอยฟ้าเทพมังกร!")
	WeeklyCollect.picked(WeeklyCollect.piece(WeeklyCollect.theme_index(WeeklyCollect.week_of(WorldPresence.clock())), 3))
	# A pile of loot flying in, a rare one among it, and a full stack of news.
	var spot: Vector3 = main.zone.hero.global_position + Vector3(2.5, 0, 1.5)
	for i in 6:
		main.zone._spawn_loot(ItemData.jewel(["purple", "pink", "wolf_fang"][i % 3]), 0, spot + Vector3(i * 0.3, 0, 0))
		main.zone._spawn_loot({}, 120, spot)
	await get_tree().create_timer(0.8).timeout
	await _shot(args[0] + "_field.jpg")
	main.hud._event_head.pressed.emit()
	await get_tree().create_timer(1.2).timeout
	await _shot(args[0] + "_events.jpg")
	main.hud._event_head.pressed.emit()
	main.menu.open_menu(&"skills")
	await get_tree().create_timer(1.0).timeout
	await _tap(Vector2(800, 730))
	Game.say("แต้มสกิลไม่พอ", &"warning")
	await get_tree().create_timer(0.5).timeout
	await _shot(args[0] + "_menu.jpg")
	get_tree().quit()
