class_name DialogBox
extends CanvasLayer
## A speech panel at the bottom of the screen with optional answer buttons.

signal closed()

## The text may take this much height before it scrolls.
const TEXT_MOST := 190.0

var is_open := false
var _panel: PanelContainer
var _speaker: Label
var _text: Label
var _text_scroll: TouchScroll
## The answers wrap onto more rows (the Job Master offers a dozen), right-aligned.
var _buttons: HFlowContainer


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var safe := SafeAreaContainer.new()
	root.add_child(safe)
	var frame := Control.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.add_child(frame)
	_panel = UIUtil.panel(&"DialoguePanel")
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = -480
	_panel.offset_right = 480
	_panel.offset_top = -270
	_panel.offset_bottom = -12
	# More rows of answers make the panel taller upwards, never off the bottom edge.
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.visible = false
	frame.add_child(_panel)
	var column := UIUtil.vbox(10)
	_panel.add_child(column)
	_speaker = UIUtil.label("", &"SubHeaderLabel")
	_speaker.add_theme_color_override("font_color", UIPalette.GOLD)
	column.add_child(_speaker)
	var text_scroll := TouchScroll.new()
	text_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_scroll.custom_minimum_size = Vector2(0, 90)
	column.add_child(text_scroll)
	_text_scroll = text_scroll
	_text = UIUtil.label("", &"BoldLabel")
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_scroll.add_child(_text)
	_buttons = HFlowContainer.new()
	_buttons.add_theme_constant_override("h_separation", 14)
	_buttons.add_theme_constant_override("v_separation", 10)
	_buttons.alignment = FlowContainer.ALIGNMENT_END
	column.add_child(_buttons)


## options: [{ "label": String, "action": Callable }]. No options = a single "ตกลง".
func say(speaker: String, text: String, options: Array = []) -> void:
	is_open = true
	_speaker.text = speaker
	_text.text = text
	UIUtil.clear(_buttons)
	if options.is_empty():
		options = [{"label": "ตกลง", "action": Callable()}]
	# A long list (the Job Master's dozen lines) gets slimmer buttons in two rows, and
	# the panel grows upwards to keep the text readable above them.
	var many := options.size() > 6
	var button_size := Vector2(126, 48) if many else Vector2(140, 52)
	_text_scroll.custom_minimum_size.y = 130.0 if many else 90.0
	for option in options:
		var b := UIUtil.button(String(option.label), &"PrimaryButton" if option == options[0] else &"", button_size)
		var action: Callable = option.get("action", Callable())
		b.pressed.connect(func():
			close()
			if action.is_valid():
				action.call())
		_buttons.add_child(b)
	_panel.visible = true
	_fit_text.call_deferred(_text_scroll.custom_minimum_size.y)
	UIUtil.pop_in(_panel)


## A few more lines than the box holds open it upwards instead of hiding the last one under
## the edge (a quest's place and reward); a long text still scrolls.
func _fit_text(least: float) -> void:
	_text_scroll.custom_minimum_size.y = clampf(_text.get_combined_minimum_size().y + 4.0, least, TEXT_MOST)


func close() -> void:
	is_open = false
	_panel.visible = false
	closed.emit()
