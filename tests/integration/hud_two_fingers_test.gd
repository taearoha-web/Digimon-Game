extends Node
## Two thumbs on the HUD: while one finger holds the stick (or turns the camera), the other
## can still press everything: the menu button, the event box's buttons, a party card's
## cross. Godot turns only the first finger into the mouse, and an ordinary Button hears
## nothing but the mouse (UIUtil.any_finger). A tap with one finger, or a click, still counts once.

var failures: Array[String] = []
var checks := 0
var hud: HUD
var asked: Array[StringName] = []


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("FAIL: ", message)


func finger(index: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = at
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func tap(index: int, at: Vector2) -> void:
	finger(index, at, true)
	await get_tree().process_frame
	finger(index, at, false)
	await get_tree().process_frame


func click(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = at
		e.global_position = at
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await get_tree().process_frame


func middle(c: Control) -> Vector2:
	return get_viewport().get_screen_transform() * c.get_global_rect().get_center()


func _ready() -> void:
	Game.set_process(false)
	Game.new_profile(&"warrior", "Two Fingers", FaceKit.default_look())
	hud = HUD.new()
	add_child(hud)
	for i in 3:
		await get_tree().process_frame
	hud.menu_requested.connect(func(tab: StringName): asked.append(tab))
	var menu: Button = null
	for c in hud._top_row.get_children():
		if c is Button:
			menu = c
	check(menu != null, "the menu button is there")
	var to_screen := get_viewport().get_screen_transform() * hud.joystick.get_global_transform_with_canvas()
	var stick := to_screen * hud.joystick._center
	# One finger, then the mouse.
	await tap(0, middle(menu))
	check(asked == [&"inventory"], "one finger opens the menu once (%s)" % [asked])
	asked.clear()
	await click(middle(menu))
	check(asked == [&"inventory"], "a click opens it once (%s)" % [asked])
	asked.clear()
	# The left thumb steers, the right one taps.
	finger(0, to_screen * (hud.joystick._center + Vector2(30, 0)), true)
	await get_tree().process_frame
	check(hud.joystick.is_active, "the left thumb holds the stick")
	await tap(1, middle(menu))
	check(asked == [&"inventory"], "the right thumb opens the menu while the left one walks (%s)" % [asked])
	check(hud.joystick.is_active, "the stick is still held")
	asked.clear()
	# Pressed on the button but lifted elsewhere: no press.
	finger(1, middle(menu), true)
	finger(1, get_viewport().get_visible_rect().size * 0.5 * get_viewport().get_screen_transform().get_scale(), false)
	await get_tree().process_frame
	check(asked.is_empty(), "a finger that slid off the button does not press it (%s)" % [asked])
	# An event button of the box under the minimap.
	hud._open_events(true)
	hud._update_event_box(float(Time.get_unix_time_from_datetime_dict({"year": 2026, "month": 11, "day": 27, "hour": 12, "minute": 0, "second": 0}) - WorldPlayers.TZ))
	for i in 2:
		await get_tree().process_frame
	var hunt: Button = hud._event_buttons[&"hunt"]
	check(hunt.is_visible_in_tree(), "the Dragon Hunt's button shows")
	await tap(1, middle(hunt))
	check(asked == [&"hunt"], "the event's page opens with the other thumb (%s)" % [asked])
	asked.clear()
	finger(0, stick, false)
	await get_tree().process_frame
	check(not hud.joystick.is_active, "the stick lets go")
	await tap(0, middle(menu))
	check(asked == [&"inventory"], "one finger again: once (%s)" % [asked])
	# What only speaks (an answer in a screen, a fight's word) takes no tap from what it covers.
	var toasts := ToastLayer.new()
	var screen := [false]
	toasts.in_screen = func() -> bool: return screen[0]
	add_child(toasts)
	var under := CanvasLayer.new()
	under.layer = 60
	add_child(under)
	var button := UIUtil.button("ใต้ข้อความ", &"", Vector2(600, 60))
	under.add_child(button)
	var pressed := [0]
	button.pressed.connect(func(): pressed[0] += 1)
	Game.toast.emit("เขากวางเรืองแสงตกแล้ว!", &"item")
	check(toasts._stack.get_child_count() == 0, "nothing pops up over the field")
	screen[0] = true
	toasts._pressed_at = -INF
	Game.toast.emit("ประกาศ: ข่าว", &"info")
	check(toasts._stack.get_child_count() == 0, "nor over a screen by itself")
	await tap(1, Vector2(700, 40))
	Game.toast.emit("เหรียญไม่พอ", &"warning")
	Game.toast.emit("กระเป๋าเต็ม! ขายหรือฝากของก่อนนะ", &"warning")
	check(toasts._stack.get_child_count() == 1, "what was pressed in a screen is answered there, one line")
	# The server's news just after a press is no answer to it.
	toasts._clear()
	Game.toast.emit("ปีกตำนานฤดูกาลที่ 1: กิลด์ A", &"quest")
	check(toasts._stack.get_child_count() == 0, "news never shows, even right after a press")
	toasts._pressed_at = ToastLayer._now() - 1.5
	Game.say("เพื่อนเข้าเกมแล้ว", &"info")
	check(toasts._stack.get_child_count() == 0, "nor what comes by itself a moment later")
	Game.answer("ซื้อแล้ว", &"success")
	check(toasts._stack.get_child_count() == 1 and not Game.answering, "the server's answer to the press does")
	hud.show_banner("เลเวลอัป! Lv.%d" % 12)
	for i in 3:
		await get_tree().process_frame
	button.global_position = toasts.stack_rect().position
	await get_tree().process_frame
	await click(middle(button))
	check(pressed[0] == 1, "a click goes through a toast to the button under it (%d)" % pressed[0])
	await tap(0, middle(button))
	check(pressed[0] == 2, "and a tap (%d)" % pressed[0])
	var takers: Array[String] = []
	for root in [toasts, hud._banner]:
		for c in ([root] if root is Control else []) + (root as Node).find_children("*", "Control", true, false):
			if (c as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
				takers.append("%s (%s)" % [(c as Node).get_path().get_concatenated_names().right(60), (c as Node).get_class()])
	check(takers.is_empty(), "nothing of them listens to the mouse: %s" % [takers])
	screen[0] = false
	await get_tree().process_frame
	await get_tree().process_frame
	check(toasts._stack.get_child_count() == 0, "back in the field it is gone at once")
	print("HUD TWO FINGERS: %s | %d checks, %d failures" % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	get_tree().quit(1 if not failures.is_empty() else 0)
