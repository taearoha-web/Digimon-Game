class_name GlyphRoom
extends RefCounted
## Small atlases for the letters of the game.
##
## The engine keeps a texture of drawn letters for every size and every outline width of
## every font, and opens each one eight letters wide and high at least: 512 x 512 for a
## heading on a phone, where a village's worth of it fills four in a hundred. Some hundred
## combinations of size and outline are on the screen, 38 MB of video memory at a phone's
## 2048 pixels, and the same bytes once more in the game's own memory (the engine keeps the
## picture it adds letters to).
## Here each combination gets its first atlas before its first letter, as large as its
## letters need (ROOM, counted over every screen), and the engine fills that one. Letters
## are drawn, placed and filtered as ever; a combination not in the list, or one that
## outgrows its atlas, gets the engine's own size as before.
## What only fields and wars write waits for the first of them (ROOM_FIELD).
## Letters are drawn anew when the window's scale changes (a phone turned, the picture
## quality set): the atlases are opened again for what had been drawn so far.

## Font -> {Vector2i(size, outline): letters}, as counted by tests/tools/glyph_census.gd.
const ROOM := {
	"body:0": {
		Vector2i(12, 0): 10, Vector2i(13, 0): 37, Vector2i(13, 5): 7, Vector2i(14, 0): 295, Vector2i(14, 6): 4, Vector2i(15, 0): 78, Vector2i(15, 5): 5, Vector2i(16, 0): 37,
		Vector2i(16, 5): 32, Vector2i(18, 0): 152, Vector2i(18, 6): 5, Vector2i(21, 0): 52, Vector2i(21, 6): 48, Vector2i(22, 0): 18, Vector2i(22, 6): 18, Vector2i(26, 0): 12,
		Vector2i(30, 0): 7, Vector2i(30, 8): 6, Vector2i(30, 9): 1, Vector2i(34, 0): 4, Vector2i(34, 9): 4, Vector2i(40, 0): 41, Vector2i(40, 9): 14, Vector2i(40, 10): 29,
		Vector2i(40, 12): 27, Vector2i(44, 0): 58, Vector2i(44, 12): 58, Vector2i(64, 0): 2, Vector2i(64, 10): 1, Vector2i(64, 16): 1, Vector2i(75, 0): 1,
		Vector2i(25, 0): 10, Vector2i(25, 6): 10,
	},
	"body:1": {
		Vector2i(11, 0): 22, Vector2i(11, 5): 2, Vector2i(12, 0): 23, Vector2i(13, 0): 62, Vector2i(13, 5): 16, Vector2i(14, 0): 286, Vector2i(14, 6): 27, Vector2i(15, 0): 208,
		Vector2i(15, 5): 37, Vector2i(16, 0): 36, Vector2i(16, 5): 23, Vector2i(18, 0): 151, Vector2i(18, 6): 45, Vector2i(21, 0): 58, Vector2i(21, 6): 53, Vector2i(22, 0): 43,
		Vector2i(22, 6): 43, Vector2i(26, 0): 43, Vector2i(30, 0): 29, Vector2i(30, 8): 18, Vector2i(30, 9): 19, Vector2i(40, 0): 60, Vector2i(40, 9): 38, Vector2i(40, 10): 46,
		Vector2i(40, 12): 57, Vector2i(44, 0): 46, Vector2i(44, 12): 46, Vector2i(46, 0): 5, Vector2i(46, 9): 5, Vector2i(64, 0): 36, Vector2i(64, 10): 36,
		Vector2i(25, 0): 45, Vector2i(25, 6): 45,
	},
	"body:2": {
		Vector2i(13, 0): 3, Vector2i(14, 0): 7, Vector2i(16, 0): 1, Vector2i(16, 5): 1, Vector2i(18, 0): 6, Vector2i(19, 0): 3, Vector2i(21, 0): 1, Vector2i(21, 6): 1,
		Vector2i(22, 0): 1, Vector2i(30, 0): 1, Vector2i(44, 0): 1, Vector2i(44, 12): 1,
	},
	"heading:0": {
		Vector2i(12, 0): 21, Vector2i(12, 5): 13, Vector2i(14, 0): 38, Vector2i(14, 4): 20, Vector2i(17, 0): 21, Vector2i(18, 0): 9, Vector2i(19, 0): 75, Vector2i(21, 0): 31,
		Vector2i(22, 0): 12, Vector2i(22, 1): 6, Vector2i(22, 5): 6, Vector2i(22, 7): 6, Vector2i(26, 0): 2, Vector2i(27, 0): 22, Vector2i(27, 1): 21, Vector2i(28, 0): 17,
		Vector2i(28, 1): 17, Vector2i(28, 3): 17, Vector2i(40, 0): 1, Vector2i(40, 1): 1, Vector2i(48, 0): 1,
	},
	"heading:1": {
		Vector2i(13, 0): 3, Vector2i(14, 0): 100, Vector2i(14, 4): 81, Vector2i(17, 0): 44, Vector2i(17, 5): 4, Vector2i(18, 0): 47, Vector2i(18, 4): 12, Vector2i(19, 0): 116,
		Vector2i(19, 4): 54, Vector2i(21, 0): 46, Vector2i(22, 0): 3, Vector2i(22, 5): 3, Vector2i(26, 0): 17, Vector2i(27, 0): 46, Vector2i(27, 1): 42, Vector2i(28, 0): 31,
		Vector2i(28, 1): 31, Vector2i(28, 3): 31, Vector2i(40, 0): 5, Vector2i(40, 1): 5, Vector2i(48, 0): 9,
		# The loading screen: the map's name, its level and boss, the share.
		Vector2i(27, 6): 40, Vector2i(38, 0): 11, Vector2i(38, 6): 11, Vector2i(64, 0): 32, Vector2i(64, 12): 32,
	},
}
## What only a field or a war writes (damage, banners, the war board).
const ROOM_FIELD := {
	"body:0": {
		Vector2i(12, 4): 1, Vector2i(12, 5): 3, Vector2i(13, 6): 15, Vector2i(36, 0): 23, Vector2i(36, 12): 23, Vector2i(40, 14): 20, Vector2i(48, 0): 3, Vector2i(48, 10): 3,
	},
	"body:1": {
		Vector2i(12, 5): 6, Vector2i(36, 0): 39, Vector2i(36, 12): 39, Vector2i(40, 14): 30, Vector2i(44, 14): 11, Vector2i(48, 0): 15, Vector2i(48, 10): 15,
	},
	"body:2": {
		Vector2i(36, 0): 1, Vector2i(36, 12): 1,
	},
	"damage:0": {
		Vector2i(72, 0): 11, Vector2i(72, 25): 11,
	},
	"heading:0": {
		Vector2i(14, 5): 8, Vector2i(15, 0): 24, Vector2i(15, 5): 17, Vector2i(24, 0): 4, Vector2i(24, 5): 4, Vector2i(72, 0): 41, Vector2i(72, 16): 36, Vector2i(72, 19): 5,
	},
	"heading:1": {
		Vector2i(16, 0): 16, Vector2i(16, 5): 11, Vector2i(72, 0): 43, Vector2i(72, 16): 42, Vector2i(72, 19): 6,
	},
}
## Room for more letters than were counted.
const SPARE := 1.6

static var _watched := false
## [font, Vector2i(size, outline)] -> letters: every atlas opened here, for the next scale.
static var _known := {}


## The fonts the game writes with: name -> Font.
static func fonts() -> Dictionary:
	return {
		"body": load("res://ui/theme/fonts/body_font.tres"),
		"bold": load("res://ui/theme/fonts/bold_font.tres"),
		"heading": load("res://ui/theme/fonts/heading_font.tres"),
		"damage": BattleVfx.damage_font(),
	}


## Opens the atlases of ROOM and keeps them right when the window's scale changes. Before
## the first text is drawn.
static func setup(window: Window) -> void:
	_open_all(ROOM)
	if not _watched:
		_watched = true
		window.size_changed.connect(_on_size_changed.bind(window))


## Those of ROOM_FIELD too, before the first field is shown.
static func open_field() -> void:
	_open_all(ROOM_FIELD)


static func _open_all(table: Dictionary) -> void:
	var rows := {}
	var known := fonts()
	for key: String in table:
		var at := key.split(":")
		var rids := (known[at[0]] as Font).get_rids()
		if int(at[1]) < rids.size():
			for size: Vector2i in table[key]:
				rows[[rids[int(at[1])], size]] = int(table[key][size])
	_open(rows)


## The window tells of its new size just before it gives the text server the new scale, which
## drops every letter: the scale is given here (the same value, which the window then finds
## already set) and the atlases opened, before anything is drawn again.
static func _on_size_changed(window: Window) -> void:
	var scale := scale_of(window)
	var ts := TextServerManager.get_primary_interface()
	if scale <= 0.0 or is_equal_approx(ts.font_get_global_oversampling(), scale):
		return
	var rows := _known.duplicate()
	for font: Font in fonts().values():
		for rid in font.get_rids():
			for size: Vector2i in ts.font_get_size_cache_list(rid):
				var letters := ts.font_get_glyph_list(rid, size).size()
				if letters > int(rows.get([rid, size], 0)):
					rows[[rid, size]] = letters
	ts.font_set_global_oversampling(scale)
	_open(rows)


## Window::_update_viewport_size: the screen's pixels to one of the canvas.
static func scale_of(window: Window) -> float:
	var canvas := window.get_visible_rect().size
	return (Vector2(window.size) / canvas).x if canvas.x >= 1.0 else 0.0


## An empty atlas for every [font, Vector2i(size, outline)] -> letters that has none yet.
static func _open(rows: Dictionary) -> void:
	var ts := TextServerManager.get_primary_interface()
	var scale := ts.font_get_global_oversampling()
	for row: Array in rows:
		var size: Vector2i = row[1]
		_known[row] = rows[row]
		if ts.font_get_texture_count(row[0], size) > 0:
			continue
		var side := room(size, rows[row], scale)
		# A square the engine would open by itself.
		if side == Vector2i.ZERO:
			continue
		var image := Image.create_empty(side.x, side.y, false, Image.FORMAT_LA8)
		image.fill(Color(1, 1, 1, 0))
		ts.font_set_texture_image(row[0], size, 0, image)


## The atlas for [param letters] of a size and outline; zero when the engine's own is no larger.
static func room(size: Vector2i, letters: int, scale: float) -> Vector2i:
	# A letter's box: half as wide and two thirds as high as its size, its outline on both
	# sides, and the engine's edge of 4 pixels.
	var box := Vector2(size.x * 0.5 + size.y, size.x * 0.66 + size.y) * scale + Vector2(4, 4)
	var many := letters * SPARE + 4.0
	var own := mini(nearest_po2(maxi(int(size.x * scale * 8.0), 256)), 1024)
	var side := Vector2i(64, 0)
	while side.x < box.x * 2.2 or side.x * side.x < box.x * box.y * many:
		side.x *= 2
	# They stand on shelves, each as high as its first one: a shelf more for the taller.
	side.y = ceili((ceilf(many / floorf(side.x / box.x)) + 1.0) * box.y / 32.0) * 32
	return side if side.x * side.y < own * own else Vector2i.ZERO
