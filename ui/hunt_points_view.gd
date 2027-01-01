class_name HuntPointsView
extends CanvasLayer
## The exchange of hunt points (แต้มล่า, HuntPoints): the maps by chapter with their purses
## on the left, on the right what the chosen map sells: a card an offer with its picture,
## its price, how far the purse is and a big "แลก", with the slots (or books) to choose from
## under it. The same page lives in the game menu (GameMenu "points": build) and as a screen
## of its own over the world map (open). It only ever opens by the player's hand. The hunt
## goes on under it, so the points shown follow the purse once a second.

const TAB_ID := &"points"
const TAB_NAME := "แต้มล่าแมพ"
const TITLE := "แลกแต้มล่าประจำแมพ"
const COLOR := Color("ffd76a")
const ICON := 76.0
## An exchange this dear is asked about first.
const ASK_FROM := 1000

## The map shown and the slot (or book) picked of each offer ("zone/offer" -> choice id):
## they stay while the game runs.
static var shown: StringName = &""
static var _picks := {}

var is_open := false
var _root: Control
var _holder: Control
var _scroll: TouchScroll
var _queued := false


func _ready() -> void:
	layer = 61
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.1, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var safe := SafeAreaContainer.new()
	_root.add_child(safe)
	var panel := UIUtil.panel(&"GlassPanel")
	safe.add_child(panel)
	var col := UIUtil.vbox(8)
	panel.add_child(col)
	var head := UIUtil.hbox(12)
	col.add_child(head)
	var title := UIUtil.label(TITLE, &"HeaderLabel")
	title.add_theme_color_override("font_color", COLOR)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var close := UIUtil.button("ปิด", &"PrimaryButton", Vector2(130, 56))
	close.name = "CloseHuntPoints"
	close.pressed.connect(close_screen)
	head.add_child(close)
	_holder = UIUtil.vbox(0)
	_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_holder)
	Game.inventory_changed.connect(_refresh_soon)


## Opens on the exchange of map `zone` (the one the hero hunts on for any other).
func open(zone: StringName = &"") -> void:
	show_map(zone)
	is_open = true
	_root.visible = true
	AudioManager.play_ui(&"ui_open")
	_refresh()


func close_screen() -> void:
	is_open = false
	_root.visible = false
	UIUtil.clear(_holder)
	AudioManager.play_ui(&"ui_cancel")


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_screen()


func _refresh_soon() -> void:
	if is_open and not _queued:
		_queued = true
		_refresh.call_deferred()


func _refresh() -> void:
	_queued = false
	if not is_open:
		return
	var at := _scroll.retained_vertical_position() if is_instance_valid(_scroll) else 0
	UIUtil.clear(_holder)
	_scroll = build(_holder, _refresh_soon) as TouchScroll
	_scroll.restore_vertical_position(at)


# --- The page -------------------------------------------------------------------------

## The map the page shows: `zone`, or for one without a purse where the hero is, or else the
## map that suits it best.
static func show_map(zone: StringName) -> void:
	if MapPlan.has(zone):
		shown = zone
	elif MapPlan.has(Game.current_zone):
		shown = Game.current_zone
	elif Game.has_profile:
		shown = MapPlan.best_for(int(Game.profile.level), int(Game.paragon().level))
	else:
		shown = MapPlan.order()[0]


## Builds the page into `parent`; `refresh` builds it again (another map, an exchange).
## Returns the offers' scroll.
static func build(parent: Control, refresh: Callable) -> Control:
	if not MapPlan.has(shown):
		show_map(&"")
	var page := UIUtil.vbox(8)
	page.name = "HuntPointsPage"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(page)
	var chapter := MapPlan.chapter_of(shown)
	# What is redrawn once a second: [the node, what sets it].
	var live: Array[Callable] = []
	page.add_child(_chapters(chapter, refresh))
	var row := UIUtil.hbox(12)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(row)
	row.add_child(_maps(chapter, refresh, live))
	var right := UIUtil.vbox(8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(right)
	right.add_child(_header(live))
	var scroll := TouchScroll.new()
	scroll.name = "HuntOffers"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	var box := UIUtil.vbox(8)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	for offer in HuntPoints.offers(shown):
		box.add_child(_card(shown, offer, refresh, live))
	box.add_child(_rules())
	var tick := func() -> void:
		for each in live:
			each.call()
	tick.call()
	var timer := Timer.new()
	timer.wait_time = 1.0
	timer.autostart = true
	timer.process_mode = Node.PROCESS_MODE_ALWAYS
	timer.timeout.connect(tick)
	page.add_child(timer)
	return scroll


static func _chapters(chapter: int, refresh: Callable) -> Control:
	var tabs := UIUtil.hbox(6)
	tabs.name = "HuntChapters"
	for i in MapPlan.CHAPTERS.size():
		var ch: Dictionary = MapPlan.CHAPTERS[i]
		var b := UIUtil.button(String(ch.name), &"", Vector2(0, 52))
		b.name = "HuntChapter_%s" % ch.id
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 18)
		UIUtil.mark_tab(b, i == chapter)
		if i != chapter:
			b.add_theme_color_override("font_color", (ch.color as Color).lightened(0.3))
		b.pressed.connect(func():
			# The chapter's map the hero hunts on, else its first one.
			shown = Game.current_zone if (ch.zones as Array).has(Game.current_zone) else ch.zones[0]
			refresh.call())
		tabs.add_child(b)
	return tabs


## The chapter's maps, each with its purse.
static func _maps(chapter: int, refresh: Callable, live: Array[Callable]) -> Control:
	var scroll := TouchScroll.new()
	scroll.name = "HuntMaps"
	scroll.custom_minimum_size = Vector2(262, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var col := UIUtil.vbox(6)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(col)
	for zone: StringName in MapPlan.CHAPTERS[chapter].zones:
		var b := UIUtil.button("", &"", Vector2(0, 74))
		b.name = "HuntMap_%s" % zone
		UIUtil.mark_tab(b, zone == shown)
		b.pressed.connect(func():
			shown = zone
			refresh.call())
		var text := UIUtil.vbox(0)
		text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
		text.alignment = BoxContainer.ALIGNMENT_CENTER
		text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(text)
		var name := UIUtil.label(String(ZoneData.get_zone(zone).name), &"BoldLabel")
		name.clip_text = true
		name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		text.add_child(name)
		var line := UIUtil.hbox(6)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text.add_child(line)
		var band := UIUtil.label(MapPlan.band(zone), &"SmallLabel")
		band.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(band)
		var have := UIUtil.label("", &"SmallLabel")
		have.name = "HuntPurse_%s" % zone
		line.add_child(have)
		live.append(func():
			var n := HuntPoints.points(zone)
			have.text = "%s แต้ม" % PlayerStall.thousands(n)
			have.add_theme_color_override("font_color", COLOR if n > 0 else UIPalette.TEXT_DIM))
		col.add_child(b)
	return scroll


## The chosen map: its name, what it is hunted for and the purse.
static func _header(live: Array[Callable]) -> Control:
	var head := UIUtil.hbox(12)
	var text := UIUtil.vbox(0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(text)
	var name := UIUtil.label("%s  %s" % [ZoneData.get_zone(shown).name, MapPlan.band(shown)], &"SubHeaderLabel")
	name.name = "HuntMapName"
	name.clip_text = true
	name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.add_child(name)
	var say := UIUtil.label("ล่าเพื่อ%s" % MapPlan.say(shown), &"SmallLabel")
	say.clip_text = true
	say.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.add_child(say)
	var purse := UIUtil.chip("", COLOR, 24)
	purse.name = "HuntPurse"
	purse.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(purse)
	var label: Label = purse.get_child(0)
	live.append(func(): label.text = "%s แต้ม" % PlayerStall.thousands(HuntPoints.points(shown)))
	return head


static func _rules() -> Control:
	var p := MapPlan.POINTS
	var text := "ล่าในแมพไหนได้แต้มของแมพนั้น: มอนสเตอร์ +%d · อีลีท +%d · บอสประจำแมพ +%d · อีเวนต์ในแมพ +%d ถึง +%d — แต้มไม่หมดอายุ แลกได้ไม่จำกัดครั้ง" % [p.normal, p.elite, p.boss, p.chest, p.leader]
	if not MapPlan.open(WorldPresence.clock()):
		text = "เริ่มนับแต้ม %s (เวลาไทย) · %s" % [WeeklyCollect.date_text(float(MapPlan.OPEN_UNIX)), text]
	var l := UIUtil.label(text, &"SmallLabel")
	l.name = "HuntRules"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func _card(zone: StringName, offer: Dictionary, refresh: Callable, live: Array[Callable]) -> Control:
	var id := String(offer.id)
	var choices: Array = offer.choices
	var key := "%s/%s" % [zone, id]
	var pick := {}
	for c in choices:
		if String(c.id) == String(_picks.get(key, "")):
			pick = c
	if pick.is_empty() and not choices.is_empty():
		pick = choices[0]
	var choice := String(pick.get("id", ""))
	var item: Dictionary = pick.get("item", offer.item)
	var cost := int(pick.get("cost", offer.cost))
	var panel := UIUtil.panel(&"CardPanel")
	panel.name = "HuntOffer_%s" % id
	var col := UIUtil.vbox(8)
	panel.add_child(col)
	var line := UIUtil.hbox(12)
	col.add_child(line)
	line.add_child(_tile(item, ICON))
	var text := UIUtil.vbox(3)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(text)
	var name := UIUtil.label(_full_name(offer, item, choice), &"BoldLabel")
	name.name = "HuntName_%s" % id
	name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not item.is_empty():
		name.add_theme_color_override("font_color", ItemData.color_of(item).lerp(Color.WHITE, 0.45))
	text.add_child(name)
	var note := UIUtil.label(String(offer.note), &"SmallLabel")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(note)
	var gauge := UIUtil.hbox(10)
	text.add_child(gauge)
	var bar := ProgressBar.new()
	bar.name = "HuntBar_%s" % id
	bar.custom_minimum_size = Vector2(60, 16)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.max_value = float(cost)
	gauge.add_child(bar)
	var price := UIUtil.label("", &"BoldLabel")
	price.name = "HuntPrice_%s" % id
	price.add_theme_font_size_override("font_size", 18)
	price.custom_minimum_size = Vector2(168, 0)
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gauge.add_child(price)
	var buy := UIUtil.button("แลก", &"AccentButton", Vector2(138, 72))
	buy.name = "HuntBuy_%s" % id
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.pressed.connect(func(): _buy(buy, zone, offer, choice, cost, item, refresh))
	line.add_child(buy)
	live.append(func():
		var have := HuntPoints.points(zone)
		bar.value = float(mini(have, cost))
		price.text = "%s / %s แต้ม" % [PlayerStall.thousands(have), PlayerStall.thousands(cost)]
		price.add_theme_color_override("font_color", UIPalette.SUCCESS if have >= cost else UIPalette.TEXT_DIM)
		var why := HuntPoints.problem(zone, id, choice)
		buy.disabled = why != ""
		buy.text = "กระเป๋าเต็ม" if why == "กระเป๋าเต็ม" else ("ครบแล้ว" if choices.is_empty() and item.is_empty() else "แลก")
		buy.add_theme_font_size_override("font_size", 26 if buy.text == "แลก" else 18))
	if choices.size() > 1:
		col.add_child(_chooser(key, choices, choice, refresh))
	return panel


## "อุปกรณ์ดาว 150 · หมวก" for a picked slot; a book says its own name.
static func _full_name(offer: Dictionary, item: Dictionary, choice: String) -> String:
	if choice == "":
		return String(offer.name)
	return ItemData.name_of(item) if SkillBook.is_item(item) else "%s · %s" % [offer.name, ItemData.SLOT_NAMES.get(choice, "")]


## The slots (or books) of an offer, one chosen.
static func _chooser(key: String, choices: Array, picked: String, refresh: Callable) -> Control:
	var flow := HFlowContainer.new()
	flow.name = "HuntChoices"
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	for c in choices:
		var id := String(c.id)
		var book := SkillBook.is_item(c.item)
		var b := UIUtil.button("", &"", Vector2(196, 58) if book else Vector2(94, 78))
		b.name = "HuntChoice_%s" % id
		b.tooltip_text = String(c.name)
		UIUtil.mark_tab(b, id == picked)
		b.pressed.connect(func():
			_picks[key] = id
			refresh.call())
		var inner: BoxContainer = UIUtil.hbox(8) if book else UIUtil.vbox(0)
		inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(inner)
		var icon := UIUtil.texture_rect(ItemLook.icon(c.item), Vector2(42, 42))
		inner.add_child(icon)
		var text := "%s\nLv.%d" % [String(SkillBook.stage(id).name), int(SkillBook.stage(id).level)] if book else String(ItemData.SLOT_NAMES[id])
		var label := UIUtil.label(text, &"SmallLabel", HORIZONTAL_ALIGNMENT_LEFT if book else HORIZONTAL_ALIGNMENT_CENTER)
		label.add_theme_font_size_override("font_size", 15)
		if book:
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.clip_text = true
		inner.add_child(label)
		flow.add_child(b)
	return flow


## The item's picture on a dark tile with its colour around it.
static func _tile(item: Dictionary, px: float) -> Control:
	var tile := PanelContainer.new()
	var color := ItemData.color_of(item) if not item.is_empty() else UIPalette.TEXT_MUTED
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(color.r, color.g, color.b, 0.14)
	sb.border_color = Color(color.r, color.g, color.b, 0.75)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(5)
	tile.add_theme_stylebox_override("panel", sb)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var icon := UIUtil.texture_rect(ItemLook.icon(item) if not item.is_empty() else ItemLook.icon(ItemData.potion("town_scroll")), Vector2(px, px))
	tile.add_child(icon)
	return tile


static func _buy(button: Button, zone: StringName, offer: Dictionary, choice: String, cost: int, item: Dictionary, refresh: Callable) -> void:
	if cost >= ASK_FROM:
		var ok: bool = await ModalDialog.confirm(button, "แลก%s?" % (ItemData.name_of(item) if choice != "" else String(offer.name)),
			"ใช้ %s แต้มของ%s (มี %s)" % [PlayerStall.thousands(cost), ZoneData.get_zone(zone).name, PlayerStall.thousands(HuntPoints.points(zone))], "แลกเลย", "ยกเลิก")
		if not ok or not is_instance_valid(button) or not button.is_inside_tree():
			return
	var result := HuntPoints.exchange(zone, String(offer.id), choice)
	if bool(result.ok):
		AudioManager.play_sfx(&"confirm_big" if cost >= ASK_FROM else &"coin")
		Game.say(String(result.text), &"success")
	else:
		Game.say(String(result.text), &"warning")
	refresh.call()
