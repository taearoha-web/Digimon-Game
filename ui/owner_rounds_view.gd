extends VBoxContainer
## The game owner's page on the guild war desk (GuildWarScreen.open_owner; its button is
## there only once the server said this account is the owner, LeagueRounds.owner): a special
## guild war round (รอบพิเศษ) in a few minutes or at a chosen time today or tomorrow, and the
## opened rounds to come, each with "ยกเลิกรอบ". The server has the say
## (hosting/worker/desk.mjs); what it refuses is told on the page.

signal back_requested()

## Minutes from now -> its button.
const QUICK := [[10, "อีก 10 นาที"], [15, "อีก 15 นาที"], [30, "อีก 30 นาที"], [60, "อีก 1 ชั่วโมง"]]
## A quick choice counts from this many seconds on, so the server's ten minutes still hold
## when the tap gets there.
const SLACK := 15.0
const MINUTE_STEP := 5 * 60
const GOLD := Color("ffd84a")

## The quick choice's minutes, 0 with a time of the owner's own (`own`, unix).
var quick := 30
var own := 0
## A call is on its way (its buttons wait).
var busy := false
## The opened round whose "ยกเลิกรอบ" was tapped once (the second tap takes it off).
var asked := 0
var _quick_buttons := {}
var _day_buttons: Array[Button] = []
var _hour: Label
var _minute: Label
var _line: Label
var _note: Label
var _open: Button
var _list: VBoxContainer
var _shown_rev := -1
var _tick := 0.0


func _init() -> void:
	name = "OwnerRounds"
	add_theme_constant_override("separation", 10)


func _ready() -> void:
	var head := UIUtil.hbox(14)
	add_child(head)
	var title := UIUtil.label("เปิดสงครามกิลด์รอบพิเศษ", &"HeaderLabel")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var back := UIUtil.button("กลับ", &"", Vector2(120, 54))
	back.name = "OwnerBack"
	back.pressed.connect(func(): back_requested.emit())
	head.add_child(back)
	var row := UIUtil.hbox(18)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(row)
	row.add_child(_build_when())
	row.add_child(_build_list())
	refresh()


## Left: when the round starts, and "เปิดรอบ".
func _build_when() -> Control:
	var scroll := TouchScroll.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.35
	var box := UIUtil.vbox(10)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	var soon := _card(box, "เริ่มเร็ว ๆ นี้")
	var choices := UIUtil.hbox(10)
	soon.add_child(choices)
	for q in QUICK:
		var b := UIUtil.button(q[1], &"", Vector2(0, 66))
		b.name = "Quick_%d" % q[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			quick = q[0]
			_chosen())
		choices.add_child(b)
		_quick_buttons[q[0]] = b
	var exact := _card(box, "หรือเลือกเวลาเอง (เวลาไทย)")
	var line := UIUtil.hbox(10)
	exact.add_child(line)
	for k in 2:
		var b := UIUtil.button(["วันนี้", "พรุ่งนี้"][k], &"", Vector2(0, 66))
		b.name = "Day_%d" % k
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): _own_time(at() + (k - _day_of(at())) * GuildLeague.DAY))
		line.add_child(b)
		_day_buttons.append(b)
	_hour = _stepper(line, "Hour", func(way: int): _own_time(at() + way * 3600))
	line.add_child(UIUtil.label(":", &"HeaderLabel"))
	_minute = _stepper(line, "Minute", func(way: int):
		_own_time((floori(float(at()) / MINUTE_STEP) + 1 if way > 0 else ceili(float(at()) / MINUTE_STEP) - 1) * MINUTE_STEP))
	_line = UIUtil.label("", &"SubHeaderLabel")
	_line.name = "StartLine"
	_line.add_theme_color_override("font_color", GOLD)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_line)
	_open = UIUtil.button("เปิดรอบ", &"PrimaryButton", Vector2(0, 76))
	_open.name = "OpenRound"
	_open.pressed.connect(open)
	box.add_child(_open)
	_note = UIUtil.label("", &"BoldLabel")
	_note.name = "OwnerNote"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_note)
	return scroll


## Right: the opened rounds to come.
func _build_list() -> Control:
	var panel := UIUtil.panel(&"CardPanel")
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := UIUtil.vbox(8)
	panel.add_child(box)
	box.add_child(UIUtil.label("รอบพิเศษที่เปิดไว้", &"SubHeaderLabel"))
	var scroll := TouchScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	_list = UIUtil.vbox(8)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	return panel


func _card(box: VBoxContainer, title: String) -> VBoxContainer:
	var panel := UIUtil.panel(&"CardPanel")
	box.add_child(panel)
	var col := UIUtil.vbox(8)
	panel.add_child(col)
	col.add_child(UIUtil.label(title, &"SubHeaderLabel"))
	return col


## "−  21  +": `step` is called with -1 or 1. Returns the number's label.
func _stepper(line: HBoxContainer, id: String, step: Callable) -> Label:
	var number: Label
	for way in [-1, 0, 1]:
		if way == 0:
			number = UIUtil.label("00", &"HeaderLabel", HORIZONTAL_ALIGNMENT_CENTER)
			number.custom_minimum_size = Vector2(52, 0)
			line.add_child(number)
			continue
		var b := UIUtil.button("−" if way < 0 else "+", &"AccentButton", Vector2(66, 66))
		b.name = id + ("Less" if way < 0 else "More")
		b.add_theme_font_size_override("font_size", 34)
		b.pressed.connect(func(): step.call(way))
		line.add_child(b)
	return number


## The start of the round as it is chosen now: on the whole minute, by the server's clock.
func at() -> int:
	if quick > 0:
		return int(ceil((LeagueRounds.server_now() + quick * 60.0 + SLACK) / 60.0)) * 60
	return own


## 0 today, 1 tomorrow (Thai).
func _day_of(start: int) -> int:
	return clampi(WorldEvents.day_of(float(start)) - WorldEvents.day_of(LeagueRounds.server_now()), 0, 1)


## A time of the owner's own, today or tomorrow.
func _own_time(start: int) -> void:
	var today := WorldEvents.day_of(LeagueRounds.server_now()) * GuildLeague.DAY - WorldPlayers.TZ
	own = clampi(start, today, today + 2 * GuildLeague.DAY - 60)
	quick = 0
	_chosen()


func _chosen() -> void:
	asked = 0
	say("")
	refresh()


func _process(delta: float) -> void:
	_tick += delta
	if _tick >= 0.5:
		refresh()


## The page as things stand: the choice, its start line and the list.
func refresh() -> void:
	_tick = 0.0
	var start := at()
	for q in _quick_buttons:
		UIUtil.mark_tab(_quick_buttons[q], q == quick)
	for k in 2:
		UIUtil.mark_tab(_day_buttons[k], quick == 0 and k == _day_of(start))
	var clock := GuildLeague.clock_text(start).split(":")
	_hour.text = clock[0]
	_minute.text = clock[1]
	var now := LeagueRounds.server_now()
	var there := LeagueRounds.is_opened(start)
	var trouble := "รอบนี้เปิดไว้แล้ว" if there else problem(start, now)
	_line.text = "จะเริ่ม%s น. (อีก %s)" % [GuildLeague.when_text(start, now), left_text(float(start) - now)] if float(start) > now else "จะเริ่ม%s น." % GuildLeague.when_text(start, now)
	_line.text += "\n" + (trouble if trouble != "" else "ปิดรับสมัคร %s น." % GuildLeague.clock_text(start - GuildLeague.REGISTER_CLOSE))
	_line.add_theme_color_override("font_color", GOLD if trouble == "" else (UIPalette.SUCCESS if there else UIPalette.DANGER))
	_open.disabled = busy or there
	_open.text = "กำลังส่ง..." if busy else ("เปิดไว้แล้ว" if there else "เปิดรอบ %s" % GuildLeague.when_text(start, now))
	if _shown_rev != LeagueRounds.opened_rev or _list.get_child_count() == 0 or _list.has_meta("until") and now >= float(_list.get_meta("until")):
		_fill_list(now)
	for child in _list.get_children():
		if child.has_meta("at"):
			(child.get_meta("text") as Label).text = _row_text(int(child.get_meta("at")), now)


func _fill_list(now: float) -> void:
	_shown_rev = LeagueRounds.opened_rev
	UIUtil.clear(_list)
	var coming := LeagueRounds.coming(now)
	# The list is made again when a round starts, or can not be taken off any more.
	var until := INF
	for start in coming:
		for moment: float in [float(start) - LeagueRounds.OPEN_AHEAD, float(start)]:
			if moment > now:
				until = minf(until, moment)
	_list.set_meta("until", until)
	if coming.is_empty():
		var none := UIUtil.label("ยังไม่มีรอบพิเศษที่กำลังจะมาถึง", &"SmallLabel")
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_list.add_child(none)
	for start in coming:
		var row := UIUtil.hbox(10)
		row.name = "Opened_%d" % start
		var text := UIUtil.label(_row_text(start, now), &"BoldLabel")
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(text)
		row.set_meta("at", start)
		row.set_meta("text", text)
		var late := now > float(start) - LeagueRounds.OPEN_AHEAD
		var b := UIUtil.button("ใกล้เริ่มแล้ว" if late else ("ยืนยันยกเลิก" if asked == start else "ยกเลิกรอบ"), &"DangerButton", Vector2(170, 64))
		b.name = "Close_%d" % start
		b.disabled = late or busy
		b.pressed.connect(func(): close(start))
		row.add_child(b)
		_list.add_child(row)


func _row_text(start: int, now: float) -> String:
	return "%s น.\nอีก %s" % [GuildLeague.when_text(start, now), left_text(float(start) - now)]


## "12 นาที", "3 ชม. 05 นาที".
static func left_text(seconds: float) -> String:
	var minutes := maxi(1, int(ceil(seconds / 60.0)))
	return "%d นาที" % minutes if minutes < 60 else "%d ชม. %02d นาที" % [minutes / 60, minutes % 60]


## What is wrong with a round starting `start`, as this device knows it ("" nothing): told
## before the owner taps. The server decides.
static func problem(start: int, now: float) -> String:
	if float(start) < now + LeagueRounds.OPEN_AHEAD:
		return refusal({"code": "too_soon"}, now)
	if float(start) > GuildLeague.week_end(GuildLeague.week_of(float(start))) - LeagueRounds.WEEK_MARGIN:
		return refusal({"code": "week_end"}, now)
	var other := GuildLeague.next_slot(float(start - LeagueRounds.MIN_GAP))
	if other < start + LeagueRounds.MIN_GAP:
		return refusal({"code": "too_close", "other": other}, now)
	return ""


## Why the server did not open or take off a round (LeagueRounds.open_round, close_round).
static func refusal(result: Dictionary, now: float) -> String:
	match String(result.get("code", "")):
		"too_soon", "invalid_at":
			return "เร็วเกินไป ต้องเปิดล่วงหน้าอย่างน้อย %d นาที" % int(LeagueRounds.OPEN_AHEAD / 60.0)
		"too_far":
			return "ไกลเกินไป เปิดล่วงหน้าได้ไม่เกิน 7 วัน"
		"too_close":
			var other := int(result.get("other", 0))
			if other <= 0:
				return "ใกล้รอบอื่นเกินไป ต้องห่างกันอย่างน้อย %d นาที" % (LeagueRounds.MIN_GAP / 60)
			return "ใกล้%s เกินไป ต้องห่างกันอย่างน้อย %d นาที" % [
				("รอบพิเศษ " if GuildLeague.is_special(other) else "รอบ ") + GuildLeague.when_text(other, now), LeagueRounds.MIN_GAP / 60]
		"day_full":
			return "วันนั้นเปิดรอบพิเศษครบ %d รอบแล้ว" % LeagueRounds.MAX_A_DAY
		"week_end":
			return "คืนวันอาทิตย์เปิดได้ถึง 23:30 น. เพราะลีกตัดสินผลประจำสัปดาห์ตอนเที่ยงคืน"
		"too_late":
			return "ยกเลิกไม่ได้แล้ว เหลือไม่ถึง %d นาทีก่อนเริ่ม" % int(LeagueRounds.OPEN_AHEAD / 60.0)
		"not_authenticated":
			return "ยังไม่ได้เข้าสู่ระบบบัญชีออนไลน์ เข้าสู่ระบบก่อนแล้วลองใหม่"
		"not_owner":
			return "บัญชีนี้ไม่ใช่เจ้าของเกม"
		"too_many_requests":
			return "กดถี่เกินไป รอสักครู่แล้วลองใหม่"
		"offline":
			return "เชื่อมต่อเซิร์ฟเวอร์ไม่ได้ ตรวจอินเทอร์เน็ตแล้วลองใหม่"
	return "เซิร์ฟเวอร์ยังไม่พร้อม ลองใหม่อีกครั้งภายหลัง"


## The page's own line for an answer.
func say(text: String, good := false) -> void:
	_note.text = text
	_note.add_theme_color_override("font_color", UIPalette.SUCCESS if good else UIPalette.DANGER)


## "เปิดรอบ".
func open() -> void:
	if busy:
		return
	# (The time as told on the button stays the choice: a quick one would run on.)
	var start := at()
	own = start
	quick = 0
	_send(func(done: Callable): LeagueRounds.open_round(start, done),
		"เปิดรอบพิเศษ %s น. แล้ว ทุกคนจะเห็นในตารางภายใน 4 นาที" % GuildLeague.when_text(start, LeagueRounds.server_now()))


## "ยกเลิกรอบ", then "ยืนยันยกเลิก".
func close(start: int) -> void:
	if busy:
		return
	if asked != start:
		asked = start
		_shown_rev = -1
		refresh()
		return
	_send(func(done: Callable): LeagueRounds.close_round(start, done),
		"ยกเลิกรอบพิเศษ %s น. แล้ว" % GuildLeague.when_text(start, LeagueRounds.server_now()))


func _send(call: Callable, good: String) -> void:
	busy = true
	asked = 0
	say("")
	_shown_rev = -1
	refresh()
	call.call(func(result: Dictionary):
		if not is_instance_valid(self) or not is_inside_tree():
			return
		busy = false
		_shown_rev = -1
		say(good if bool(result.ok) else refusal(result, LeagueRounds.server_now()), bool(result.ok))
		refresh())
