class_name GoldPicker
extends Control
## A blocking chooser for a sum of gold (the storage's ฝากเหรียญ / ถอนเหรียญ): QtyPicker's
## sister for sums of any size. It opens on the whole sum; 25% / 50% / 75% / ทั้งหมด, a slider,
## − / + in steps that fit the sum, or typed (commas are ignored).
##
##   var n: int = await GoldPicker.pick(self, "ฝากเหรียญ", Game.profile.gold, func(n): return "เหลือในมือ %d" % (gold - n), "ฝาก")
##   if n > 0: ...   # 0 = cancelled

signal closed(amount: int)

const PARTS := [25, 50, 75, 100]
const COIN := "res://assets/icons/ui/coin.svg"

var amount := 1
var max_amount := 1
var _describe: Callable
var _confirm_text := ""
var _panel: PanelContainer
var _field: LineEdit
var _slider: HSlider
var _line: Label
var _confirm: Button
var _steps := {}
var _typed := ""


## Opens the chooser over [param parent] and waits: the sum picked, 0 when cancelled.
## [param describe] (amount -> String) is the live line under it.
static func pick(parent: Node, title: String, max_value: int, describe: Callable, confirm_text: String) -> int:
	if max_value <= 0:
		return 0
	var dialog := GoldPicker.new()
	parent.add_child(dialog)
	dialog._build(title, max_value, describe, confirm_text)
	var result: int = await dialog.closed
	return result


## The two steps of − / + for a sum: round numbers, the larger within reach of the sum.
static func steps_for(value: int) -> Array[int]:
	var small := 1
	while small <= value / 100:
		small *= 10
	var out: Array[int] = [small, small * 10]
	return out


## A round step in words that fit a button: 100, 1 พัน, 10 ล้าน.
static func short_text(value: int) -> String:
	for unit in [[1000000, "ล้าน"], [100000, "แสน"], [10000, "หมื่น"], [1000, "พัน"]]:
		if value >= int(unit[0]):
			return "%s %s" % [PlayerStall.thousands(value / int(unit[0])), unit[1]]
	return str(value)


func _build(title: String, max_value: int, describe: Callable, confirm_text: String) -> void:
	name = "GoldPicker"
	max_amount = max_value
	amount = max_value
	_describe = describe
	_confirm_text = confirm_text
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 50
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.06, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(660, 0)
	center.add_child(_panel)
	var box := UIUtil.vbox(12)
	_panel.add_child(box)
	var head := UIUtil.hbox(12)
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(head)
	head.add_child(UIUtil.texture_rect(load(COIN), Vector2(44, 44)))
	head.add_child(UIUtil.label(title, &"HeaderLabel"))
	_field = LineEdit.new()
	_field.name = "GoldField"
	_field.custom_minimum_size = Vector2(0, 64)
	_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	_field.max_length = 20
	_field.select_all_on_focus = true
	_field.add_theme_font_size_override("font_size", 30)
	_field.add_theme_color_override("font_color", UIPalette.GOLD)
	box.add_child(_field)
	var steps := UIUtil.hbox(8)
	box.add_child(steps)
	var sizes := steps_for(max_value)
	for d: int in [-sizes[1], -sizes[0], sizes[0], sizes[1]]:
		steps.add_child(_step(d))
	_field.text_changed.connect(_read_field)
	_field.text_submitted.connect(func(_t: String): _field.release_focus())
	_field.focus_exited.connect(func(): _set_amount(amount))
	# (Godot 4.3's phone keyboard on the web sets the text without telling: read it while
	# it is being typed.)
	var typing := Timer.new()
	typing.wait_time = 0.1
	_field.add_child(typing)
	typing.timeout.connect(func():
		if _field.text != _typed:
			_read_field(_field.text))
	_field.focus_entered.connect(typing.start)
	_field.focus_exited.connect(typing.stop)
	_slider = HSlider.new()
	_slider.name = "GoldSlider"
	_slider.min_value = 0.0
	_slider.max_value = 100.0
	_slider.step = 1.0
	_slider.custom_minimum_size = Vector2(0, 44)
	_slider.value_changed.connect(func(v: float): _set_amount(part_of(int(v))))
	box.add_child(_slider)
	var quick := UIUtil.hbox(8)
	box.add_child(quick)
	for part: int in PARTS:
		var b := UIUtil.button("ทั้งหมด" if part == 100 else "%d%%" % part, &"AccentButton" if part == 100 else &"", Vector2(0, 58))
		b.name = "GoldPart%d" % part
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): _set_amount(part_of(part)))
		quick.add_child(b)
	_line = UIUtil.label("", &"BoldLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_line.name = "GoldLine"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.custom_minimum_size = Vector2(600, 0)
	box.add_child(_line)
	var buttons := UIUtil.hbox(16)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(buttons)
	var cancel := UIUtil.button("ยกเลิก", &"GhostButton", Vector2(180, 64))
	cancel.name = "GoldCancel"
	cancel.pressed.connect(_close.bind(false))
	buttons.add_child(cancel)
	_confirm = UIUtil.button("", &"PrimaryButton", Vector2(340, 64))
	_confirm.name = "GoldConfirm"
	_confirm.pressed.connect(_close.bind(true))
	buttons.add_child(_confirm)
	_set_amount(amount)
	AudioManager.play_ui(&"ui_open")
	await get_tree().process_frame
	if is_instance_valid(_panel):
		UIUtil.pop_in(_panel)


func _step(d: int) -> Button:
	var b := UIUtil.button(("+" if d > 0 else "−") + short_text(absi(d)), &"", Vector2(0, 56))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.name = "GoldStep%s%d" % ["Plus" if d > 0 else "Minus", absi(d)]
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(func(): _set_amount(amount + d))
	_steps[b] = d
	return b


## [param percent] of the whole sum, at least one coin.
func part_of(percent: int) -> int:
	return maxi(1, max_amount if percent >= 100 else int(floor(float(max_amount) * percent / 100.0)))


## What is being typed: the sum follows it, the text is left to the player's fingers.
func _read_field(text: String) -> void:
	_typed = text
	var digits := ""
	for c in text:
		if c >= "0" and c <= "9":
			digits += c
	amount = clampi(int(digits.left(15)), 0, max_amount)
	_show()


func _set_amount(value: int) -> void:
	amount = clampi(value, 1, max_amount)
	_typed = PlayerStall.thousands(amount)
	_field.text = _typed
	_show()


func _show() -> void:
	_slider.set_value_no_signal(round(100.0 * float(amount) / float(max_amount)))
	_line.text = String(_describe.call(amount)) if _describe.is_valid() else ""
	_confirm.text = "%s %s เหรียญ" % [_confirm_text, PlayerStall.thousands(amount)] if amount > 0 else _confirm_text
	_confirm.disabled = amount <= 0
	for b: Button in _steps:
		b.disabled = (int(_steps[b]) < 0 and amount <= 1) or (int(_steps[b]) > 0 and amount >= max_amount)


func _close(confirmed: bool) -> void:
	closed.emit(amount if confirmed else 0)
	queue_free()


## Esc on a keyboard is "ยกเลิก".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close(false)
