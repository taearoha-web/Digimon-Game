extends Node
## GlyphRoom: the letters' atlases are as large as their letters need, the letters in them are
## the engine's own, dot by dot, and stay so when the window's scale changes.

var failures := 0
var checks := 0
var ts: TextServer


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", what)


func _rid(key: String) -> RID:
	return (GlyphRoom.fonts()[key.get_slice(":", 0)] as Font).get_rids()[int(key.get_slice(":", 1))]


## Every letter of an atlas: glyph -> its picture.
func _letters(rid: RID, size: Vector2i, glyphs: Array) -> Dictionary:
	var out := {}
	for g: int in glyphs:
		ts.font_render_glyph(rid, size, g)
		var page := ts.font_get_glyph_texture_idx(rid, size, g)
		if page >= 0:
			var box := ts.font_get_glyph_uv_rect(rid, size, g)
			out[g] = [ts.font_get_texture_image(rid, size, page).get_region(Rect2i(box)).get_data(), box.size, ts.font_get_glyph_offset(rid, size, g), ts.font_get_glyph_size(rid, size, g)]
	return out


func _atlas(rid: RID, size: Vector2i) -> int:
	var n := 0
	for i in ts.font_get_texture_count(rid, size):
		n += ts.font_get_texture_image(rid, size, i).get_data_size()
	return n


func _ready() -> void:
	ts = TextServerManager.get_primary_interface()
	var window := get_window()
	# Without a screen the window is 64 pixels wide until it is told otherwise: a phone's
	# canvas at the start of the game, at rest, and a desktop.
	for size: Vector2i in [Vector2i(844, 390), Vector2i(2048, 945), Vector2i(1280, 720)]:
		window.size = size
		await get_tree().process_frame
		_table(window, "%dx%d" % [size.x, size.y])
	await _turned(window)
	print("GLYPH ROOM: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures else 0)


## Every combination of the table: what the engine makes by itself first, then ours.
func _table(window: Window, at: String) -> void:
	var own := {}
	var own_bytes := 0
	var own_pages := {}
	var letters := {}
	for table: Dictionary in [GlyphRoom.ROOM, GlyphRoom.ROOM_FIELD]:
		for key: String in table:
			for size: Vector2i in table[key]:
				check(not letters.has([key, size]), "%s: %s %s is counted once" % [at, key, size])
				letters[[key, size]] = int(table[key][size])
	for pair: Array in letters:
		var key: String = pair[0]
		var size: Vector2i = pair[1]
		var rid := _rid(key)
		if rid.is_valid():
			ts.font_remove_size_cache(rid, size)
			var text := "0123456789+-ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz.,:/%" if key.ends_with(":0") else "กขคงจฉชซญดตถทธนบปผฝพฟภมยรลวศษสหอฮะาำเแโใไๆฯ" if key.ends_with(":1") else "★♥→✓"
			# Small letters are drawn at quarters and halves of a dot: as many pictures of each.
			var steps := 4 if size.x <= 16 else 2 if size.x <= 20 else 1
			var most := maxi(1, int(letters[pair]) / steps)
			var glyphs := []
			for c in text:
				var g := ts.font_get_glyph_index(rid, size.x, c.unicode_at(0), 0)
				if g != 0 and not g in glyphs and glyphs.size() < most:
					glyphs.append(g)
			own[pair] = _letters(rid, size, glyphs)
			own_bytes += _atlas(rid, size)
			own_pages[pair] = ts.font_get_texture_count(rid, size)
			ts.font_remove_size_cache(rid, size)
	check(own.size() == letters.size(), at + ": every font of the table is there")
	GlyphRoom.setup(window)
	GlyphRoom.open_field()
	var ours := 0
	var same := true
	var pages := 0
	for pair in own:
		var rid := _rid(pair[0])
		var now := _letters(rid, pair[1], own[pair].keys())
		if now != own[pair]:
			same = false
			printerr(at, " letters differ: ", pair)
		ours += _atlas(rid, pair[1])
		var n := ts.font_get_texture_count(rid, pair[1])
		# One; only where the engine's own size is the smallest there is (256), as many as it takes.
		pages = maxi(pages, n - int(own_pages[pair]) + 1)
		if n > int(own_pages[pair]):
			printerr("%s %s %s: %d letters outgrow their atlas %s" % [at, pair[0], pair[1], now.size(), ts.font_get_texture_image(rid, pair[1], 0).get_size()])
	check(own.size() > 40, at + ": the table is filled (%d combinations)" % own.size())
	check(same, at + ": every letter is the engine's own, in place and size too")
	check(pages == 1, "%s: each has room for its letters in one atlas (most: %d)" % [at, pages])
	check(ours < own_bytes / 2, "%s: in less than half the memory (%.2f of %.2f MB)" % [at, ours / 1048576.0, own_bytes / 1048576.0])


## The window in other sizes: the scale the engine itself would set, and the atlases again.
func _turned(window: Window) -> void:
	var label := Label.new()
	label.text = "ห้องตัวอักษร Letters 123"
	label.add_theme_font_override("font", GlyphRoom.fonts().bold)
	label.add_theme_font_size_override("font_size", 23)
	add_child(label)
	await get_tree().process_frame
	await get_tree().process_frame
	var rid := _rid("bold:0")
	for size in [Vector2i(844, 390), Vector2i(2048, 945), Vector2i(1170, 2532), Vector2i(1137, 640), Vector2i(1280, 720)]:
		window.size = size
		var ratio: float = ts.font_get_global_oversampling()
		# Window::_update_viewport_size: the canvas is at least 1280 x 720, one side grown.
		var canvas := window.get_visible_rect().size
		check(is_equal_approx(ratio, float(window.size.x) / canvas.x), "%s: the scale is the window's (%.6f)" % [size, ratio])
		check(ts.font_get_texture_count(rid, Vector2i(23, 0)) == 1, "%s: a size in use has its atlas at once" % size)
		var small := ts.font_get_texture_image(rid, Vector2i(23, 0), 0).get_width()
		await get_tree().process_frame
		await get_tree().process_frame
		check(ts.font_get_glyph_list(rid, Vector2i(23, 0)).size() > 0 and ts.font_get_texture_count(rid, Vector2i(23, 0)) == 1 and small <= 256, "%s: and the text is drawn into it (%d wide)" % [size, small])
	label.free()
