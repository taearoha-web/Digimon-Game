class_name ToastLayer
extends CanvasLayer
## The answers to what the player pressed in a menu, a shop or another screen (Game.toast):
## one short line at the top of that screen, gone by itself. Nothing ever pops up over the
## play field: drops, levels, points, the server's news and the like are silent there (the
## bag, the menu and the world chat have them).

const LIFETIME := 2.2
## A line answers a press this recent (seconds); anything later came by itself. An answer the
## server gives (Game.answer) may take longer.
const ANSWER_FOR := 0.5
const SERVER_ANSWER_FOR := 6.0
## News, wherever the player is: never on the screen (the world chat and the quest log have it).
const NEWS: Array[StringName] = [&"quest", &"item"]
## Where the line starts (logical px from the top).
const TOP := 10.0
const WIDTH := 460.0
const KIND_COLORS := {
	&"info": Color("34e0ff"),
	&"success": Color("5ad17a"),
	&"warning": Color("ffd166"),
	&"quest": Color("ffc93c"),
	&"item": Color("ff8fb1"),
}

## Whether a screen is open (Main); the play field answers false.
var in_screen := Callable()
var _stack: VBoxContainer
var _pressed_at := -1.0e9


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
	_stack.offset_left = -WIDTH * 0.5
	_stack.offset_right = WIDTH * 0.5
	_stack.offset_top = TOP
	_stack.alignment = BoxContainer.ALIGNMENT_BEGIN
	_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_stack)
	Game.toast.connect(show_toast)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey:
		_pressed_at = _now()


static func _now() -> float:
	return Time.get_ticks_msec() * 0.001


## The player pressed something in an open screen a moment ago and waits for its answer.
func answering() -> bool:
	return _now() - _pressed_at <= (SERVER_ANSWER_FOR if Game.answering else ANSWER_FOR) and in_screen.is_valid() and bool(in_screen.call())


## Back in the field: a line still up goes with its screen.
func _process(_delta: float) -> void:
	if _stack.get_child_count() > 0 and not (in_screen.is_valid() and bool(in_screen.call())):
		_clear()


func _clear() -> void:
	for child in _stack.get_children():
		_stack.remove_child(child)
		child.queue_free()


## The line's rect on screen (tests).
func stack_rect() -> Rect2:
	return _stack.get_global_rect()


func show_toast(text: String, kind: StringName = &"info") -> void:
	if text.strip_edges() == "" or NEWS.has(kind) or not answering():
		return
	_clear()
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ToastPanel"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	var color: Color = KIND_COLORS.get(kind, KIND_COLORS[&"info"])
	if sb:
		sb.border_color = color
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		panel.add_theme_stylebox_override("panel", sb)
	# (Nothing of it takes a tap: the button under it works while it shows.)
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"BoldLabel"
	label.add_theme_font_size_override("font_size", 16)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)
	_stack.add_child(panel)
	panel.modulate.a = 0.0
	var tween := panel.create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.12)
	tween.tween_interval(LIFETIME)
	tween.tween_property(panel, "modulate:a", 0.0, 0.3)
	tween.tween_callback(panel.queue_free)
