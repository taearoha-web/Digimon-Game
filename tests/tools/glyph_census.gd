extends "res://tests/tools/smooth_probe.gd"
## The glyph atlases a play needs: which sizes and outlines of each font, how many glyphs and
## how large, for GlyphRoom's table (scripts/util/glyph_room.gd). Needs no screen: glyphs are
## drawn into their atlases without one.
##   godot --headless --audio-driver Dummy --path . res://tests/tools/glyph_census.tscn -- ui free warm=5
## "ROOM font size outline glyphs width height MB": mean glyph box in pixels at the window's
## oversampling (1 at 1280x720), what its atlases take now.

func _ready() -> void:
	# Without a screen the window is 64 pixels wide whatever --resolution says.
	get_window().size = Vector2i(1280, 720)
	super()


func _report(_what: String) -> void:
	var fonts := GlyphRoom.fonts()
	var ts := TextServerManager.get_primary_interface()
	var bytes := 0
	var need := 0
	var seen := {}
	print("ROOM oversampling %.3f" % ts.font_get_global_oversampling())
	for name in fonts:
		var rids: Array[RID] = (fonts[name] as Font).get_rids()
		for i in rids.size():
			if seen.has(rids[i]):
				continue
			seen[rids[i]] = true
			for size: Vector2i in ts.font_get_size_cache_list(rids[i]):
				var all := 0
				var sides := []
				for k in ts.font_get_texture_count(rids[i], size):
					var im := ts.font_get_texture_image(rids[i], size, k)
					all += im.get_data_size()
					sides.append("%dx%d" % [im.get_width(), im.get_height()])
				var n := 0
				var box := Vector2.ZERO
				for g in ts.font_get_glyph_list(rids[i], size):
					if ts.font_get_glyph_texture_idx(rids[i], size, g) >= 0:
						n += 1
						box += ts.font_get_glyph_uv_rect(rids[i], size, g).size
				bytes += all
				need += int(box.x / maxf(n, 1.0) * box.y)
				print("ROOM %s:%d %d %d %d %.1f %.1f %.3f %s" % [name, i, size.x, size.y, n, box.x / maxf(n, 1.0), box.y / maxf(n, 1.0), all / 1048576.0, sides])
	print("ROOM all %.2f MB" % (bytes / 1048576.0))
