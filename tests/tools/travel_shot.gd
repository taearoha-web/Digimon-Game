extends Node
## The travel screen (TravelScreen) as a player sees it, for a look at its layout:
##   xvfb-run -a -s "-screen 0 1700x1300x24" godot --rendering-driver opengl3 --audio-driver Dummy --path . \
##     res://tests/tools/travel_shot.tscn -- OUT_DIR WxH[,WxH…] zone[,zone…] [share] [PNG_DIR]
## With PNG_DIR the pictures are read from there (photographs not yet packed).
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(a[0])
	ZoneData.ensure()
	var screen := TravelScreen.new()
	add_child(screen)
	for size in a[1].split(","):
		var px := Vector2i(int(size.get_slice("x", 0)), int(size.get_slice("x", 1)))
		get_window().size = px
		await get_tree().process_frame
		for id in a[2].split(","):
			screen.open(StringName(id))
			if a.size() > 4:
				screen._art.texture = ImageTexture.create_from_image(Image.load_from_file("%s/%s.png" % [a[4], id]))
			screen.progress(float(a[3]) if a.size() > 3 else 0.62, "ปลูกต้นไม้")
			for i in 60:
				screen._process(0.05)
			for i in 3:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [a[0], id, size])
	get_tree().quit()
