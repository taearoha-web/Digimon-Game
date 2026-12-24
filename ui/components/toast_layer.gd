class_name ToastLayer
extends CanvasLayer
## Stacked, auto-dismissing notifications driven by Game.toast.

const MAX_VISIBLE := 4
const LIFETIME := 2.6
## The tutorial's hints (Tutorial.speaking) are whole sentences for one who reads them the
## first time; a new one takes the place of the last.
const HINT_LIFETIME := 5.0
## Kept back while a new hero is led to its first quest (Tutorial.leading) and while a hint
## is up, then shown one after the other.
const HELD_MAX := 4
## Where the stack starts (logical px from the top) when nothing reserves the top centre.
const TOP := 124.0
## The gap under a reserved top band (GuildWarHud.top_band: the guild war's board).
const BAND_GAP := 8.0
const KIND_COLORS := {
	&"info": Color("34e0ff"),
	&"success": Color("5ad17a"),
	&"warning": Color("ffd166"),
	&"quest": Color("ffc93c"),
	&"item": Color("ff8fb1"),
}

var _stack: VBoxContainer
static var _hint: Control
var _held: Array = []
## The bottom of the toasts on screen while any is up, 0 without (labels that float over
## the field keep out of the lane).
static var lane_bottom := 0.0


func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_stack = VBoxContainer.new()
	_stack.anchor_left = 0.5
	_stack.anchor_right = 0.5
	_stack.offset_left = -300
	_stack.offset_right = 300
	_stack.offset_top = TOP
	_stack.alignment = BoxContainer.ALIGNMENT_BEGIN
	_stack.add_theme_constant_override("separation", 8)
	_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_stack)
	Game.toast.connect(show_toast)


## The toasts' own lane: under the guild war's board and its rows when one is up (never on
## top of them), at TOP otherwise.
func _process(_delta: float) -> void:
	if not _held.is_empty() and _stack.get_child_count() == 0 and not Tutorial.leading() and not hint_up():
		var next: Array = _held.pop_front()
		show_toast(next[0], next[1])
	_stack.offset_top = lane_top()
	lane_bottom = _stack.get_global_rect().end.y if _stack.get_child_count() > 0 else 0.0


func _exit_tree() -> void:
	lane_bottom = 0.0


static func lane_top() -> float:
	var top := maxf(TOP, GuildWarHud.top_band + BAND_GAP) if GuildWarHud.top_band > 0.0 else TOP
	# A server-wide announcement is up (AnnounceBanner): the toasts start under its strip.
	return maxf(top, AnnounceBanner.band_bottom + BAND_GAP) if AnnounceBanner.band_bottom > 0.0 else top


## A hint of the tutorial is on screen: the news let it be read (loot and warnings do not wait).
static func hint_up() -> bool:
	return is_instance_valid(_hint)


## The stack's rect on screen (tests).
func stack_rect() -> Rect2:
	return _stack.get_global_rect()


func show_toast(text: String, kind: StringName = &"info") -> void:
	if text.strip_edges() == "":
		return
	if Tutorial.speaking:
		if hint_up():
			if _hint.get_parent() != null:
				_hint.get_parent().remove_child(_hint)
			_hint.queue_free()
	elif kind != &"warning" and (Tutorial.leading() or (hint_up() and kind != &"item")):
		# The world's news ("ประกาศ: …") are in the chat already.
		if not text.begins_with("ประกาศ") and _held.size() < HELD_MAX:
			_held.append([text, kind])
		return
	# Under a guild war's board two at most, so the lane stays over the field's top half.
	var cap := MAX_VISIBLE if GuildWarHud.top_band <= 0.0 else 2
	while _stack.get_child_count() >= cap:
		var oldest := _stack.get_child(0)
		_stack.remove_child(oldest)
		oldest.queue_free()
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ToastPanel"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	var color: Color = KIND_COLORS.get(kind, KIND_COLORS[&"info"])
	if sb:
		sb.border_color = color
		panel.add_theme_stylebox_override("panel", sb)
	# (Nothing of a toast takes a tap: a container's own filter and a ColorRect's do, and
	# the button under the toast, or the camera drag, was dead while it showed.)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	var dot := ColorRect.new()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.color = color
	dot.custom_minimum_size = Vector2(10, 10)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(dot)
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"BoldLabel"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(420, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	panel.add_child(row)
	_stack.add_child(panel)
	if Tutorial.speaking:
		_hint = panel
	panel.modulate.a = 0.0
	var tween := panel.create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.18)
	tween.tween_interval(HINT_LIFETIME if Tutorial.speaking else LIFETIME)
	tween.tween_property(panel, "modulate:a", 0.0, 0.35)
	tween.tween_callback(panel.queue_free)
