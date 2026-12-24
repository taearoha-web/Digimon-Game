extends "res://tests/tools/rest_picture.gd"
## GlyphRoom keeps every letter as it was: every screen opened in the village, time stopped,
## its letters in the atlases of their own size, then in those the engine opens by itself. A
## letter lies elsewhere in the other atlas, which moves its edge by 3 of 255 at the most.
##   xvfb-run godot --rendering-driver opengl3 --resolution 1266x585 --path . res://tests/tools/letters_picture.tscn -- ui free warm=5 out=FOLDER
## `village`: only the village with its names and the screen's edge, no menus.


func _screens() -> void:
	if not "village" in flags:
		await super()
		return
	for i in 2:
		await _shot("village_%d" % i)
		await _wait(1.0)


func _as_before() -> String:
	_drop()
	return "own atlases"


func _as_now() -> void:
	_drop()
	GlyphRoom.setup(get_window())


## Every letter forgotten, and every text drawn anew.
func _drop() -> void:
	var ts := TextServerManager.get_primary_interface()
	for font: Font in GlyphRoom.fonts().values():
		for rid in font.get_rids():
			ts.font_clear_size_cache(rid)
	for n in get_tree().root.find_children("*", "CanvasItem", true, false):
		(n as CanvasItem).queue_redraw()
	# The names in the world draw themselves anew when their font says it changed.
	for font: Font in GlyphRoom.fonts().values():
		font.emit_changed()
