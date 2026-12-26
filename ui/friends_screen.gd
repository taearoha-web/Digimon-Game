class_name FriendsScreen
extends CanvasLayer
## "เพื่อน": the hero's friends, world players (Friends) and real players (OnlineFriends), with
## what each is doing now: online and where, or how long ago it was last in the game. Three
## pages: the friends (online first), the requests waiting (to answer, or to take back) and
## finding new friends (who is online near the hero's level, or anyone by name). Opened from
## the HUD's friends chip, the menu, the registry and the online list. It also runs the
## friends' clock while the game is played: answers coming in, a friend entering the game
## (Friends.tick), and tells the HUD how many are online (counted).

signal closed()
## The hero wants to talk to world player i / whisper to real player id.
signal talk_requested(i: int)
signal whisper_requested(id: String)
## Everything else there is to do with real player id (OnlineScreen).
signal player_requested(id: String)
## Friends online now, and requests waiting for the hero's answer.
signal counted(online: int, waiting: int)
## World player i said yes.
signal accepted(i: int)

const PAGES := [["friends", "เพื่อนของฉัน"], ["asks", "คำขอ"], ["find", "หาเพื่อนใหม่"]]
const REFRESH := 10.0
const TICK := 2.0
const BUTTON := Vector2(150, 52)
## Rows of the finding page at most.
const FOUND_MAX := 30
const ON := Color("6dff9a")
const OFF := Color("a3b0c4")
const REAL := Color("6dffd0")

var is_open := false
var page := "friends"
var search := ""
var _root: Control
var _body: Control
var _title: Label
var _note: Label
var _chips := {}
var _search_box: LineEdit
var _scroll: TouchScroll
var _list: VBoxContainer
var _timer := 0.0
var _tick_in := 0.0
var _dirty := false
## The friend whose "ลบเพื่อน" was pressed once ("ai:<name>" / "real:<id>"): again removes.
var _sure := ""


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.04, 0.1, 0.9)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var safe := SafeAreaContainer.new()
	_root.add_child(safe)
	var frame := Control.new()
	safe.add_child(frame)
	var panel := UIUtil.panel(&"GlassPanel")
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 16
	panel.offset_top = 12
	panel.offset_right = -16
	panel.offset_bottom = -12
	frame.add_child(panel)
	_body = Control.new()
	panel.add_child(_body)
	Online.friends.changed.connect(_mark)
	Online.party_changed.connect(_mark)
	Game.party_roster_changed.connect(_mark)


func _mark() -> void:
	_dirty = true
	_tick_in = 0.0


func open_screen(start_page := "friends") -> void:
	page = start_page
	search = ""
	_sure = ""
	is_open = true
	_root.visible = true
	AudioManager.play_ui(&"ui_open")
	_chrome()
	_fill()


func close_screen() -> void:
	is_open = false
	_root.visible = false
	UIUtil.clear(_body)
	_chips.clear()
	_title = null
	closed.emit()


func _process(delta: float) -> void:
	_tick_in -= delta
	if _tick_in <= 0.0:
		_tick_in = TICK
		_tick()
	if not is_open:
		return
	_timer -= delta
	if _dirty or _timer <= 0.0:
		_fill(true)


## The friends' clock: who answered, who came; the counts for the HUD.
func _tick() -> void:
	if not Game.has_profile:
		return
	var news := Friends.tick()
	for i in news.accepted:
		Game.say("%s ตอบรับเป็นเพื่อนแล้ว" % WorldPlayers.entry(i).name, &"success")
		accepted.emit(i)
		_dirty = true
	if not (news.came as Array).is_empty():
		var names: PackedStringArray = []
		for i in news.came:
			names.append(String(WorldPlayers.entry(i).name))
		Game.say("เพื่อนเข้าเกมแล้ว: %s" % ", ".join(names), &"info")
		_dirty = true
	counted.emit(Friends.online_count() + Online.friends.online_count(), Online.friends.asks.size())


# --- The page ---------------------------------------------------------------------------

func _chrome() -> void:
	UIUtil.clear(_body)
	_chips.clear()
	var column := UIUtil.vbox(8)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 14
	column.offset_right = -14
	column.offset_top = 10
	column.offset_bottom = -10
	_body.add_child(column)
	var head := UIUtil.hbox(12)
	column.add_child(head)
	_title = UIUtil.label("", &"HeaderLabel")
	_title.name = "FriendsTitle"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	var close := UIUtil.button("ปิด", &"PrimaryButton", Vector2(140, 60))
	close.name = "Close"
	close.pressed.connect(close_screen)
	head.add_child(close)
	var tabs := UIUtil.hbox(8)
	column.add_child(tabs)
	for p in PAGES:
		var chip := UIUtil.button(String(p[1]), &"", Vector2(190, 52))
		chip.name = "Page_%s" % p[0]
		chip.pressed.connect(_turn_to.bind(String(p[0])))
		tabs.add_child(chip)
		_chips[p[0]] = chip
	_search_box = LineEdit.new()
	_search_box.name = "Search"
	_search_box.custom_minimum_size = Vector2(0, 52)
	_search_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_box.clear_button_enabled = true
	_search_box.max_length = Friends.NAME_MAX
	_search_box.text_changed.connect(func(text: String):
		search = text.strip_edges()
		_fill())
	_search_box.text_submitted.connect(func(_text: String): _search_box.release_focus())
	tabs.add_child(_search_box)
	_note = UIUtil.label("", &"SmallLabel")
	_note.name = "Note"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_note)
	_scroll = TouchScroll.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_list = UIUtil.vbox(5)
	_list.name = "Rows"
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)


func _turn_to(to: String) -> void:
	page = to
	_sure = ""
	search = ""
	_search_box.text = ""
	_fill()


## Reads everyone the page shows and builds its rows; `keep` keeps the scroll where it was.
func _fill(keep := false) -> void:
	_dirty = false
	_timer = REFRESH
	var t := WorldPresence.clock()
	var kept := _scroll.retained_vertical_position() if keep else 0
	var total := Friends.list().size() + Online.friends.list.size()
	_title.text = "เพื่อน — ออนไลน์ %d จาก %d คน" % [Friends.online_count(t) + Online.friends.online_count(), total]
	var asks := Online.friends.asks.size()
	for p in PAGES:
		var chip: Button = _chips[p[0]]
		chip.theme_type_variation = &"PrimaryButton" if p[0] == page else &""
		if p[0] == "asks":
			chip.text = "คำขอ%s" % (" ● %d" % asks if asks > 0 else "")
	_search_box.placeholder_text = "พิมพ์ชื่อผู้เล่นที่อยากเพิ่มเป็นเพื่อน" if page == "find" else "ค้นหาชื่อ"
	UIUtil.clear(_list)
	match page:
		"asks":
			_fill_asks(t)
		"find":
			_fill_found(t)
		_:
			_fill_friends(t)
	_scroll.restore_vertical_position(kept)


func _matches(who: String) -> bool:
	return search == "" or who.findn(search) >= 0


func _fill_friends(t: float) -> void:
	var rows: Array[Dictionary] = []
	for i in Friends.list():
		var s := WorldPlayers.state(i, t)
		rows.append({"ai": i, "name": String(s.name), "on": bool(s.online), "power": int(s.level) * 1000 + int(s.stars), "state": s})
	for id in Online.friends.list:
		var c := Online.friends.card(id)
		rows.append({"id": String(id), "name": String(c.name), "on": Online.friends.is_here(id), "power": int(c.level) * 1000 + int(c.stars), "card": c})
	var total := rows.size()
	rows = rows.filter(func(r): return _matches(String(r.name)))
	rows.sort_custom(func(a, b) -> bool:
		if bool(a.on) != bool(b.on):
			return bool(a.on)
		if int(a.power) != int(b.power):
			return int(a.power) > int(b.power)
		return String(a.name) < String(b.name))
	_note.text = "ชวนเพื่อนเข้าปาร์ตี้ได้จากทุกที่ ไม่ต้องเดินไปหา · เลเวลห่างกันไม่เกิน %d หรือ Lv.%d ด้วยกัน" % [Game.PARTY_LEVEL_GAP, Game.MAX_LEVEL]
	if total == 0:
		_empty("ยังไม่มีเพื่อน กด \"หาเพื่อนใหม่\" ด้านบน หรือแตะที่ตัวผู้เล่นในแมพแล้วกด \"เพิ่มเพื่อน\"")
	elif rows.is_empty():
		_empty("ไม่มีเพื่อนชื่อ \"%s\"" % search)
	for r in rows:
		_list.add_child(_friend_row(r, t))


func _fill_asks(t: float) -> void:
	_note.text = "คำขอที่รอคุณตอบ และคำขอที่คุณส่งไปแล้วรอเขาตอบ"
	for id in Online.friends.asks:
		var c := Online.friends.card(id)
		if not _matches(String(c.name)):
			continue
		var line := _row(c, "ขอเป็นเพื่อนกับคุณ · %s" % _real_where(id, c), REAL)
		_button(line, "Accept", "รับเป็นเพื่อน", func(): Online.friends.answer(id, true), &"PrimaryButton")
		_button(line, "Refuse", "ไม่รับ", func(): Online.friends.answer(id, false))
	for id in Online.friends.asked:
		var c := Online.friends.card(id)
		if not _matches(String(c.name)):
			continue
		var line := _row(c, "รอเขาตอบรับ · %s" % _real_where(id, c), REAL)
		_button(line, "Withdraw", "ยกเลิกคำขอ", func(): Online.friends.remove(id))
	for i in Friends.asked():
		var s := WorldPlayers.state(i, t)
		if not _matches(String(s.name)):
			continue
		var line := _row(_ai_card(s), "รอเขาตอบรับ · %s" % (WorldPlayers.where_text(s, t) if bool(s.online) else "ตอนนี้ออฟไลน์ จะตอบเมื่อเขาเข้าเกม"), ON if bool(s.online) else OFF)
		_button(line, "Withdraw", "ยกเลิกคำขอ", func():
			Friends.remove(i)
			_fill(true))
	if _list.get_child_count() == 0:
		_empty("ไม่มีคำขอที่รออยู่" if search == "" else "ไม่มีคำขอของชื่อ \"%s\"" % search)


## Whom to ask: the real players online first, then the world players: by name everyone,
## otherwise who is online now, nearest the hero's level first.
func _fill_found(t: float) -> void:
	var shown := 0
	for id in OnlineScreen.order(Online.players(), "", String(Game.current_zone)):
		var p := Online.player(id)
		if shown >= FOUND_MAX or not _matches(Online.display_name(p)) or Online.friends.has(id):
			continue
		var line := _row({"name": Online.display_name(p), "cls": p.cls, "level": p.level, "stars": p.stars}, _real_where(id, p), REAL)
		line.add_child(add_button_real(id, func(): _fill(true)))
		shown += 1
	var level := int(Game.profile.get("level", 1)) * 1000 + int(Game.paragon().get("level", 0))
	var near: Array = []
	for i in WorldPlayers.size():
		if t < WorldPlayers.joined_at(i) or Friends.has(i) or not _matches(String(WorldPlayers.entry(i).name)):
			continue
		var on := not WorldPlayers.session_at(i, t).is_empty()
		if not on and search == "":
			continue
		var p := WorldPlayers.progress_at(i, t)
		near.append([0 if on else 1, absi(int(p.level) * 1000 + int(p.stars) - level), i])
	near.sort()
	for n in near.slice(0, maxi(0, FOUND_MAX - shown)):
		var s := WorldPlayers.state(int(n[2]), t)
		var line := _row(_ai_card(s), WorldPlayers.where_text(s, t), ON if bool(s.online) else OFF)
		line.add_child(add_button(int(n[2]), func(): _fill(true)))
		shown += 1
	_note.text = "ผู้เล่นที่ออนไลน์อยู่ตอนนี้ ใกล้เลเวลของคุณก่อน · พิมพ์ชื่อเพื่อหาใครก็ได้ แม้เขาออฟไลน์" if search == "" else "ผลค้นหา \"%s\"" % search
	if shown == 0:
		_empty("ไม่พบผู้เล่นชื่อ \"%s\" (ผู้เล่นจริงหาเจอเฉพาะตอนที่เขาออนไลน์)" % search if search != "" else "ตอนนี้ไม่มีใครออนไลน์ พิมพ์ชื่อเพื่อหาได้")


func _empty(text: String) -> void:
	var label := UIUtil.label(text, &"BoldLabel", HORIZONTAL_ALIGNMENT_CENTER)
	label.name = "Empty"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(0, 120)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_list.add_child(label)


# --- Rows -------------------------------------------------------------------------------

func _friend_row(r: Dictionary, t: float) -> Control:
	var line: HBoxContainer
	if r.has("ai"):
		var i := int(r.ai)
		var s: Dictionary = r.state
		var member := Game.in_party(i)
		line = _row(_ai_card(s), "ออนไลน์ · อยู่ในปาร์ตี้ของคุณ" if member else WorldPlayers.where_text(s, t), ON if bool(s.online) or member else OFF)
		if bool(s.online) or member:
			_button(line, "Talk", "คุย", func():
				close_screen()
				talk_requested.emit(i))
			_button(line, "Invite", "ในปาร์ตี้แล้ว" if member else "ชวนเข้าปาร์ตี้", func():
				var why := Game.party_invite(i)
				if why != "":
					Game.say(why, &"warning"), &"" if member else &"PrimaryButton").disabled = member
		_remove_button(line, "ai:%s" % s.name, func(): Friends.remove(i))
	else:
		var id := String(r.id)
		var member := (Online.party().get("members", []) as Array).has(id)
		line = _row(r.card, "%s%s" % [_real_where(id, r.card), " · ปาร์ตี้ของคุณ" if member else ""], REAL if bool(r.on) else OFF)
		if bool(r.on):
			_button(line, "Whisper", "กระซิบ", func():
				close_screen()
				whisper_requested.emit(id))
			_button(line, "Invite", "ในปาร์ตี้แล้ว" if member else "ชวนเข้าปาร์ตี้", func():
				Online.invite(id)
				Game.say("ส่งคำชวนเข้าปาร์ตี้ถึง %s แล้ว" % r.name, &"info"), &"" if member else &"PrimaryButton").disabled = member
			_button(line, "More", "แลกของ/ดวล", func():
				close_screen()
				player_requested.emit(id))
		if Online.friends.ready_now:
			_remove_button(line, "real:%s" % id, func(): Online.friends.remove(id))
	return line.get_parent()


## Where real player `id` is and whether they are here, as far as it is known.
static func _real_where(id: String, c: Dictionary) -> String:
	var here: Dictionary = Online.players().get(id, {})
	if not here.is_empty():
		return "ผู้เล่นจริง · ออนไลน์ · %s" % OnlineScreen.zone_name(String(here.zone))
	if not Online.friends.ready_now:
		return "ผู้เล่นจริง · ยังไม่ทราบสถานะ (ยังไม่ได้เชื่อมต่อออนไลน์)"
	return "ผู้เล่นจริง · %s" % WorldPlayers.away_text(Online.friends.ago(c))


static func _ai_card(s: Dictionary) -> Dictionary:
	return {"name": s.name, "cls": s["class"], "level": s.level, "stars": s.stars, "guild": s.guild}


## A card's row (in the list): the class badge, the name with level and class, the line under
## it. Returns the line the buttons go to.
func _row(c: Dictionary, under: String, color: Color) -> HBoxContainer:
	var panel := UIUtil.panel(&"CardPanel")
	panel.name = "Row_%s" % String(c.name).validate_node_name()
	_list.add_child(panel, true)
	var line := UIUtil.hbox(8)
	panel.add_child(line)
	var cls := StringName(String(c.cls)) if String(c.cls) != "" else ClassData.DEFAULT
	line.add_child(OnlineScreen.class_badge(cls, color))
	var info := UIUtil.vbox(0)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(info)
	var guild := WorldPlayers.guild_name(int(c.get("guild", 0))) if int(c.get("guild", 0)) > 0 else ""
	var who := UIUtil.label("%s  %s  ·  %s%s" % [c.name, WorldPlayers.level_text(c), ClassData.get_class_data(cls).name, "  ·  %s" % guild if guild != "" else ""], &"BoldLabel")
	who.name = "Who"
	who.clip_text = true
	who.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	info.add_child(who)
	var status := UIUtil.label("● %s" % under, &"SmallLabel")
	status.name = "Status"
	status.clip_text = true
	status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	status.add_theme_color_override("font_color", color)
	status.add_theme_font_size_override("font_size", 18)
	info.add_child(status)
	return line


func _button(line: Control, id: String, text: String, does: Callable, variation: StringName = &"") -> Button:
	var b := UIUtil.button(text, variation, BUTTON)
	b.name = id
	b.pressed.connect(does)
	line.add_child(b)
	return b


## "ลบเพื่อน": asks once more on the button itself.
func _remove_button(line: Control, key: String, does: Callable) -> void:
	var b := _button(line, "Remove", "ลบแน่นะ?" if _sure == key else "ลบเพื่อน", func():
		if _sure != key:
			_sure = key
		else:
			_sure = ""
			does.call()
		_fill(true), &"GhostButton")
	if _sure == key:
		b.add_theme_color_override("font_color", UIPalette.DANGER)


# --- "เพิ่มเพื่อน" (also on the player card, the registry and the online list) ----------------

## The button that asks world player i to be friends, or says how things stand.
static func add_button(i: int, then: Callable, size := BUTTON) -> Button:
	var b := UIUtil.button("เพื่อนกันแล้ว" if Friends.has(i) else ("รอตอบรับ" if Friends.is_asked(i) else "เพิ่มเพื่อน"), &"", size)
	b.name = "AddFriend"
	b.disabled = Friends.has(i) or Friends.is_asked(i)
	b.pressed.connect(func():
		var why := Friends.ask(i)
		var who := String(WorldPlayers.entry(i).name)
		var on := not WorldPlayers.session_at(i, WorldPresence.clock()).is_empty()
		Game.say(why if why != "" else ("ส่งคำขอเป็นเพื่อนถึง %s แล้ว" % who if on else "ส่งคำขอถึง %s แล้ว ตอนนี้เขาออฟไลน์ จะตอบเมื่อเข้าเกม" % who), &"warning" if why != "" else &"info")
		then.call())
	return b


## The same for real player `id`.
static func add_button_real(id: String, then: Callable, size := BUTTON) -> Button:
	var f := Online.friends
	var b := UIUtil.button("เพื่อนกันแล้ว" if f.has(id) else ("รับเป็นเพื่อน" if f.asks.has(id) else ("รอตอบรับ" if f.is_asked(id) else "เพิ่มเพื่อน")), &"", size)
	b.name = "AddFriend"
	b.disabled = f.has(id) or f.is_asked(id)
	b.pressed.connect(func():
		var why := f.ask(id)
		# (Asked back, the server makes them friends at once and OnlineFriends says so.)
		if why != "":
			Game.say(why, &"warning")
		elif not f.asks.has(id):
			Game.say("ส่งคำขอเป็นเพื่อนถึง %s แล้ว" % Online.display_name(Online.player(id)), &"info")
		then.call())
	return b
