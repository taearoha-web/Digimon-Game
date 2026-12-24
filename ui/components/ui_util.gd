class_name UIUtil
extends RefCounted
## Small helpers for building UI from code consistently with the theme.

const SKY_BG_SHADER := preload("res://shaders/ui_sky_background.gdshader")


static var _star_texture: ImageTexture


## A drawn gold five-point star (the fonts have no star glyph).
static func star_texture() -> Texture2D:
	if _star_texture != null:
		return _star_texture
	var size := 64
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var points := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + TAU * float(i) / 10.0
		var r := 29.0 if i % 2 == 0 else 12.5
		points.append(Vector2(32.0 + cos(a) * r, 33.5 + sin(a) * r))
	for y in size:
		for x in size:
			# 3x3 supersampling for smooth edges.
			var inside := 0
			var core := 0
			for sy in 3:
				for sx in 3:
					var p := Vector2(float(x) + (sx + 0.5) / 3.0, float(y) + (sy + 0.5) / 3.0)
					if Geometry2D.is_point_in_polygon(p, points):
						inside += 1
						if Geometry2D.is_point_in_polygon(p, _shrink(points, 0.78)):
							core += 1
			if inside > 0:
				var color := Color("a86a00").lerp(Color("ffd84a"), float(core) / float(inside))
				img.set_pixel(x, y, Color(color.r, color.g, color.b, float(inside) / 9.0))
	_star_texture = ImageTexture.create_from_image(img)
	return _star_texture


static func _shrink(points: PackedVector2Array, factor: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var center := Vector2(32.0, 33.5)
	for p in points:
		out.append(center + (p - center) * factor)
	return out


## A star icon followed by a number (e.g. paragon level), as one row.
static func star_count(value: int, font_size := 22, variation: StringName = &"") -> HBoxContainer:
	var row := hbox(3)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var icon := TextureRect.new()
	icon.texture = star_texture()
	icon.custom_minimum_size = Vector2(font_size * 0.92, font_size * 0.92)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Text sits above the middle of its line box (room for descenders): lift the star to match.
	var lift := MarginContainer.new()
	lift.add_theme_constant_override("margin_bottom", int(float(font_size) * 0.16))
	lift.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lift.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lift.add_child(icon)
	row.add_child(lift)
	var label := Label.new()
	label.text = str(value)
	if variation != &"":
		label.theme_type_variation = variation
	else:
		label.add_theme_font_size_override("font_size", font_size)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.add_theme_color_override("font_color", Color("ffd84a"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.name = "StarValue"
	row.add_child(label)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return row


static func label(text: String, variation: StringName = &"", align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	if variation != &"":
		l.theme_type_variation = variation
	l.horizontal_alignment = align
	return l


static func button(text: String, variation: StringName = &"", min_size := Vector2(0, 64)) -> Button:
	var b := Button.new()
	b.text = text
	if variation != &"":
		b.theme_type_variation = variation
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): AudioManager.play_ui(&"ui_click"))
	any_finger(b)
	return b


## `text` with places to break its long Thai phrases: a hair space (a pixel wide) before the
## words that begin with เ แ โ ไ ใ and before the commonest others. The web engine has no Thai
## dictionary: a phrase longer than its line was cut inside a word ("ได้" as "ไ" and "ด้"), and
## now and then a whole line of it was left out. For narrow boxes (chat, speech bubbles);
## phrases of up to PHRASE letters, and BBCode tags, stay as they are.
const HAIR := "\u200a"
const PHRASE := 14
## (By their first letter.)
const THAI_WORDS := {0x0e17: ["ที่"], 0x0e02: ["ของ", "ขาย"], 0x0e01: ["กับ", "กว่า"], 0x0e08: ["จาก"], 0x0e16: ["ถึง"], 0x0e14: ["ด้วย"], 0x0e2b: ["หรือ"], 0x0e0b: ["ซึ่ง"], 0x0e2d: ["อยู่", "อย่า"], 0x0e15: ["ต้อง", "ตัวละ", "ตอนนี้"], 0x0e1e: ["พร้อม"], 0x0e1c: ["ผู้"], 0x0e04: ["ความ", "ครับ", "ค่ะ", "คนละ"], 0x0e23: ["ราคา"], 0x0e0a: ["ชุด", "ช่วย"], 0x0e27: ["วันนี้"], 0x0e2a: ["สไลม์"]}


static func breakable(text: String) -> String:
	var out := ""
	var at := 0
	while at < text.length():
		# One run without spaces and tags at a time.
		var code := text.unicode_at(at)
		if code == 0x5b:
			var close := text.find("]", at)
			close = text.length() - 1 if close < 0 else close
			out += text.substr(at, close + 1 - at)
			at = close + 1
			continue
		var end := at
		while end < text.length() and text.unicode_at(end) > 0x20 and text.unicode_at(end) != 0x5b:
			end += 1
		if end == at:
			out += text[at]
			at += 1
			continue
		out += _breakable_phrase(text.substr(at, end - at)) if end - at > PHRASE else text.substr(at, end - at)
		at = end
	return out


static func _breakable_phrase(phrase: String) -> String:
	var out := ""
	var from := 0
	for i in range(2, phrase.length() - 1):
		var before := phrase.unicode_at(i - 1)
		# Only after a Thai letter or sign that ends something (not after a leading vowel).
		if i - from < 2 or before < 0x0e01 or before > 0x0e4e or (before >= 0x0e40 and before <= 0x0e44):
			continue
		var code := phrase.unicode_at(i)
		var here := false
		if code >= 0x0e40 and code <= 0x0e44:
			# (ส before a leading vowel often belongs to it, สไลม์: only after a vowel, บอสเกิด.)
			var prior := phrase.unicode_at(i - 2)
			here = before != 0x0e2a or ((prior == 0x0e2d or prior >= 0x0e30) and not phrase.substr(i, 3) == "ไลม")
		else:
			for word in THAI_WORDS.get(code, []):
				if phrase.substr(i, word.length()) == word:
					here = true
					break
		if here:
			out += phrase.substr(from, i - from) + HAIR
			from = i
	return out + phrase.substr(from)


## Tab `b` of a row: the chosen one is lit and takes no second tap (switched off alone it
## read as a tab that is not open yet).
static func mark_tab(b: Button, chosen: bool, variation: StringName = &"") -> void:
	b.disabled = chosen
	b.theme_type_variation = &"ChosenTab" if chosen else variation


## Lets every finger press the button. Godot turns only the first finger on the screen into
## the mouse and an ordinary Button hears nothing but the mouse: with the left thumb on the
## stick, a tap of the right one on the menu, a party card or an invitation did nothing. The
## first finger keeps the way of the mouse (`mouse`), so a tap never counts twice; a finger
## that slid off, or dragged a list, does not press.
const FINGER_SLIDE := 30.0


static func any_finger(b: BaseButton) -> void:
	# {mouse: the first finger (or a mouse) holds the button, index: another finger does, at}
	var held := {"mouse": false, "index": -1, "at": Vector2.ZERO}
	b.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton:
			if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				held.mouse = event.is_pressed()
			return
		var touch := event as InputEventScreenTouch
		if touch == null:
			return
		var at := b.get_global_transform_with_canvas() * touch.position
		if touch.pressed:
			held.index = -1 if held.mouse else touch.index
			held.at = at
			return
		if touch.index != int(held.index):
			return
		held.index = -1
		if b.disabled or at.distance_to(held.at) > FINGER_SLIDE:
			return
		if b.toggle_mode:
			b.button_pressed = b.button_group != null or not b.button_pressed
		b.pressed.emit())


static func icon_button(icon_path: String, min_size := Vector2(72, 72), variation: StringName = &"IconButton") -> Button:
	var b := Button.new()
	b.icon = load(icon_path)
	b.theme_type_variation = variation
	b.custom_minimum_size = min_size
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): AudioManager.play_ui(&"ui_click"))
	any_finger(b)
	return b


static func panel(variation: StringName = &"") -> PanelContainer:
	var p := PanelContainer.new()
	if variation != &"":
		p.theme_type_variation = variation
	return p


static func vbox(separation := 10) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", separation)
	return b


static func hbox(separation := 10) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", separation)
	return b


static func margin(all: int) -> MarginContainer:
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, all)
	return m


static func spacer(horizontal := true) -> Control:
	var c := Control.new()
	if horizontal:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


## Empties [param node] at once (the next rebuild sees no old children).
## The old children wait, hidden, under an in-tree holder until they are freed
## at the end of the frame. A list is often rebuilt by one of its own buttons:
## on a phone the button fires on the emulated mouse release, and the touch
## release that follows still goes to that button. Godot 4.3 then checks
## can_process() on it, which fails ("!is_inside_tree()") for a node that is
## out of the tree but not yet freed.
static func clear(node: Node) -> void:
	var holder := _discard_holder(node)
	for child in node.get_children():
		node.remove_child(child)
		if holder:
			if child is CanvasItem:
				(child as CanvasItem).hide()
			holder.add_child(child)
		child.queue_free()


static var _discard: Node
static var _discard_pending := false


static func _discard_holder(node: Node) -> Node:
	if not node.is_inside_tree():
		return null
	if is_instance_valid(_discard) and _discard.is_inside_tree():
		return _discard
	var root := node.get_tree().root
	var found := root.get_node_or_null(^"UIDiscard")
	if found != null:
		_discard = found
		return found
	# A list built while the root is still adding the main scene's children cannot
	# add the holder (add_child fails and would leave it orphaned for good): it goes
	# in at the end of the frame, and until then the old children are simply freed.
	if not _discard_pending:
		_discard_pending = true
		(func(): install_discard_holder(root)).call_deferred()
	return null


## Puts the holder under the root. Game calls it once the first frame has started
## (the root is free then), so the holder is there before any button can be tapped.
static func install_discard_holder(root: Node) -> void:
	_discard_pending = false
	if is_instance_valid(_discard) and _discard.is_inside_tree():
		return
	var found := root.get_node_or_null(^"UIDiscard")
	if found != null:
		_discard = found
		return
	_discard = Node.new()
	_discard.name = "UIDiscard"
	root.add_child(_discard)


## Full-rect animated cartoon sky background.
static func sky_background() -> ColorRect:
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = SKY_BG_SHADER
	rect.material = mat
	return rect


## Coloured pill with text, e.g. attribute or element tags.
static func chip(text: String, color: Color, font_size := 16) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(color.r, color.g, color.b, 0.22)
	sb.border_color = color
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	p.add_theme_stylebox_override("panel", sb)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color.lightened(0.35))
	p.add_child(l)
	return p


static func set_bar(bar: ProgressBar, value: float, max_value: float, animate := false, duration := 0.35) -> void:
	bar.max_value = maxf(1.0, max_value)
	if animate and bar.is_inside_tree():
		var tween := bar.create_tween()
		tween.tween_property(bar, "value", value, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		bar.value = value


static func tint_hp_bar(bar: ProgressBar, ratio: float) -> void:
	var color := UIPalette.hp_color(ratio)
	if bar.has_meta("hp_tint") and bar.get_meta("hp_tint") == color:
		return
	bar.set_meta("hp_tint", color)
	bar.remove_theme_stylebox_override("fill")
	var fill := bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	if fill:
		fill.bg_color = color
		bar.add_theme_stylebox_override("fill", fill)


## Quick scale "pop" used when a panel appears.
static func pop_in(control: Control, duration := 0.22) -> void:
	control.pivot_offset = control.size * 0.5
	control.scale = Vector2(0.85, 0.85)
	control.modulate.a = 0.0
	var tween := control.create_tween().set_parallel(true)
	tween.tween_property(control, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "modulate:a", 1.0, duration * 0.8)


static func format_play_time(seconds: float) -> String:
	var s := int(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d:%02d" % [s / 3600, (s / 60) % 60, s % 60]


## Translated display name of an element id (&"fire" -> "Fire" / "ไฟ").
static func texture_rect(texture: Texture2D, min_size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = texture
	t.custom_minimum_size = min_size
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
