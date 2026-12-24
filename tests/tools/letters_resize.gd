extends Node3D
## The window changes its size (a phone turned, the browser's bar gone): every text on the
## screen, flat and in the world, is drawn as without GlyphRoom.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/letters_resize.tscn -- [out=FOLDER]
const SIZES := [Vector2i(844, 390), Vector2i(844, 340), Vector2i(390, 844), Vector2i(844, 390)]


func _ready() -> void:
	var folder := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			folder = a.trim_prefix("out=")
	var cam := Camera3D.new()
	add_child(cam)
	var in_world := Label3D.new()
	in_world.text = "แม่ค้าในหมู่บ้าน Lv.100"
	in_world.font = load("res://ui/theme/fonts/bold_font.tres")
	in_world.font_size = 44
	in_world.outline_size = 12
	in_world.position = Vector3(0, 0.6, -3)
	add_child(in_world)
	var box := VBoxContainer.new()
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(box)
	for kind in [&"TitleLabel", &"BoldLabel", &"SmallLabel"]:
		var label := Label.new()
		label.theme_type_variation = kind
		label.text = "ร้านค้า Shop 1234567890 ก้าวสู่ความเป็นเทพ"
		box.add_child(label)
	var rich := RichTextLabel.new()
	rich.bbcode_enabled = true
	rich.fit_content = true
	rich.custom_minimum_size = Vector2(700, 60)
	rich.text = "[b]ประกาศ[/b] ผู้เล่นใหม่เข้าเกมแล้ว ยินดีต้อนรับ!"
	box.add_child(rich)
	var plain := await _tour()
	GlyphRoom.setup(get_window())
	GlyphRoom.open_field()
	# Setup alone drops no letter that is already there; the first resize opens the atlases.
	get_window().size = Vector2i(700, 340)
	await get_tree().process_frame
	var ours := await _tour()
	var bad := 0
	for i in SIZES.size():
		var most := 0
		var n := 0
		var inked := 0
		var x: PackedByteArray = plain[i].get_data()
		var y: PackedByteArray = ours[i].get_data()
		for k in x.size():
			var d := absi(x[k] - y[k])
			most = maxi(most, d)
			n += 1 if d > 2 else 0
			inked += 1 if x[k] > 120 else 0
		bad += 1 if most > 2 or inked < 500 else 0
		print("RESIZE %s: %d bytes differ by more than 2, most %d, bright bytes %d" % [SIZES[i], n, most, inked])
		if folder != "":
			plain[i].save_png("%s/%d_engine.png" % [folder, i])
			ours[i].save_png("%s/%d_room.png" % [folder, i])
	print("LETTERS RESIZE: %d sizes, %d failures" % [SIZES.size(), bad])
	get_tree().quit(1 if bad else 0)


func _tour() -> Array[Image]:
	var out: Array[Image] = []
	for size: Vector2i in SIZES:
		get_window().size = size
		for i in 5:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		out.append(get_viewport().get_texture().get_image())
	return out
