class_name LootRulesView
extends VBoxContainer
## "เก็บ/ขายอัตโนมัติ": what the hero does with each kind of drop (LootRules), on the bag's
## page. A tab per family of items; a row per kind with เก็บ / ขาย / ไม่เก็บ, for the hero's
## own class and for the others side by side; a row that sets the whole tab; over the
## gear, star gear and wings, "เก็บตั้งแต่ระดับ" sets all three by grade; the limits for selling; and, at the foot, the sale of what the same rules pick in the bag now.

signal closed()
## "ซื้อคืน": the page of what was sold (BuybackView), these drops among it.
signal buyback_requested()

const COLORS := {LootRules.KEEP: Color("4fc978"), LootRules.SELL: Color("f0b840"), LootRules.LEAVE: Color("8a93a6")}
const ORDER: Array[int] = [LootRules.KEEP, LootRules.SELL, LootRules.LEAVE]
const SEGMENT := Vector2(82, 46)

var tab := "gear"
var _tabs: HBoxContainer
var _list: VBoxContainer
var _scroll: TouchScroll
var _foot: Label
var _sell: Button
## key -> its segment ({choice: Button}).
var _segments := {}
## What is done with the grades under the chosen one (SELL / LEAVE).
var _below := LootRules.SELL
## The rows on show.
var _rows: Array[Dictionary] = []


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var head := UIUtil.hbox(8)
	add_child(head)
	var title := UIUtil.label("เก็บ/ขายอัตโนมัติ", &"HeaderLabel")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	for spec in [["แนะนำ", &"AccentButton", _recommend, "Recommend"], ["เก็บทุกอย่าง", &"", _keep_all, "KeepAll"]]:
		var b := UIUtil.button(String(spec[0]), spec[1], Vector2(130, 50))
		b.name = String(spec[3])
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(spec[2])
		head.add_child(b)
	var bought := UIUtil.button("ซื้อคืน", &"", Vector2(120, 54))
	bought.name = "Buyback"
	bought.add_theme_font_size_override("font_size", 18)
	bought.pressed.connect(func(): buyback_requested.emit())
	head.add_child(bought)
	var back := UIUtil.button("กลับ", &"PrimaryButton", Vector2(110, 50))
	back.name = "Back"
	back.pressed.connect(func(): closed.emit())
	head.add_child(back)
	_tabs = UIUtil.hbox(6)
	add_child(_tabs)
	for t in LootRules.TABS:
		var b := UIUtil.button(String(t[1]), &"", Vector2(0, 48))
		b.name = "Tab_" + String(t[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 18)
		b.clip_text = true
		b.pressed.connect(func(): open_tab(String(t[0])))
		_tabs.add_child(b)
	add_child(_grade_bar())
	_scroll = TouchScroll.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_list = UIUtil.vbox(5)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)
	add_child(_limits())
	var bar := UIUtil.hbox(12)
	add_child(bar)
	_foot = UIUtil.label("", &"SmallLabel")
	_foot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_foot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(_foot)
	_sell = UIUtil.button("", &"PrimaryButton", Vector2(300, 56))
	_sell.name = "SellBag"
	_sell.pressed.connect(_sell_bag)
	bar.add_child(_sell)
	Game.inventory_changed.connect(_count_soon)
	open_tab(tab)


func open_tab(id: String) -> void:
	tab = id
	for i in LootRules.TABS.size():
		UIUtil.mark_tab(_tabs.get_child(i) as Button, String(LootRules.TABS[i][0]) == id)
	UIUtil.clear(_list)
	_segments.clear()
	_rows = LootRules.rows(id)
	var pairs := _rows.any(func(r): return bool(r.get("pair", false)))
	if pairs:
		_list.add_child(_titles())
	_list.add_child(_whole_row(pairs))
	for row in _rows:
		_list.add_child(_heading(String(row.head)) if row.has("head") else _line(row))
	_scroll.scroll_vertical = 0
	(get_node("Grades") as Control).visible = id in LootRules.GRADED_TABS
	_show_limits()
	_count()


## The limits stand under the tabs they apply to.
func _show_limits() -> void:
	var line := get_node_or_null("Limits") as Control
	if line == null:
		return
	line.visible = tab in ["gear", "star", "wings"]
	for part in ["LevelTitle", "LevelDown", "LevelLimit", "LevelUp"]:
		(line.get_node(part) as Control).visible = tab == "gear"


func _heading(text: String) -> Control:
	var l := UIUtil.label(text, &"BoldLabel")
	l.add_theme_color_override("font_color", UIPalette.GOLD)
	return l


## "เก็บตั้งแต่ระดับ": the lowest grade of gear, star gear and wings that is kept, and what is
## done with the grades under it (LootRules.keep_from).
func _grade_bar() -> Control:
	var panel := _card(Color("182c44"))
	panel.name = "Grades"
	var line := UIUtil.hbox(6)
	panel.add_child(line)
	var l := UIUtil.label("เก็บตั้งแต่ระดับ", &"BoldLabel")
	l.add_theme_color_override("font_color", UIPalette.CYAN)
	line.add_child(_wide(l))
	for rarity in ItemData.RARITY_NAMES.size():
		var b := UIUtil.button("เทพนิยายเท่านั้น" if rarity == 4 else String(ItemData.RARITY_NAMES[rarity]), &"", Vector2(158 if rarity == 4 else 104, 46))
		b.name = "Grade%d" % rarity
		b.add_theme_font_size_override("font_size", 17)
		b.pressed.connect(func(): _set_grade(rarity, _below))
		line.add_child(b)
	var under := UIUtil.label("  ต่ำกว่านั้น", &"BoldLabel")
	line.add_child(under)
	for choice in [LootRules.SELL, LootRules.LEAVE]:
		var b := UIUtil.button(String(LootRules.NAMES[choice]), &"", SEGMENT)
		b.name = "Below%d" % choice
		b.add_theme_font_size_override("font_size", 17)
		b.pressed.connect(func(): _set_below(choice))
		line.add_child(b)
	return panel


func _paint_grades() -> void:
	var now := LootRules.kept_from()
	if int(now.from) > 0:
		_below = int(now.below)
	for rarity in ItemData.RARITY_NAMES.size():
		_light(find_child("Grade%d" % rarity, true, false) as Button, _readable(ItemData.RARITY_COLORS[rarity]), rarity == int(now.from))
	for choice in [LootRules.SELL, LootRules.LEAVE]:
		_light(find_child("Below%d" % choice, true, false) as Button, COLORS[choice], choice == _below)


func _set_grade(rarity: int, below: int) -> void:
	var now := LootRules.kept_from()
	if int(now.from) == rarity and (rarity == 0 or int(now.below) == below):
		return
	if rarity > 0:
		var sell := below == LootRules.SELL
		var grade := String(ItemData.RARITY_NAMES[rarity])
		var spared := "ยกเว้นชิ้นที่ดีกว่าที่ใส่อยู่ (ปิดได้ด้านล่าง)\n" if sell and LootRules.spares_better() else ""
		var ok: bool = await ModalDialog.confirm(self, "เก็บเฉพาะระดับ%s?" % grade if rarity == 4 else "เก็บตั้งแต่ระดับ%sขึ้นไป?" % grade,
				"อุปกรณ์ อุปกรณ์ดาว และปีกที่ต่ำกว่านี้\n%s\n%s%s" % ["จะถูกขายทันทีที่เก็บได้ ทุกอาชีพ" if sell else "จะไม่ดรอปให้เก็บ ทุกอาชีพ", spared, Buyback.promise() if sell else "เปลี่ยนกลับได้ทุกเมื่อ"],
				"ใช้เลย", "ยกเลิก", true)
		if not ok or not is_inside_tree():
			return
	LootRules.keep_from(rarity, below)
	_again()


func _set_below(choice: int) -> void:
	var now := LootRules.kept_from()
	if int(now.from) > 0:
		_set_grade(int(now.from), choice)
		return
	_below = choice
	_paint_grades()


## The names over the two columns.
func _titles() -> Control:
	var line := UIUtil.hbox(14)
	line.add_child(_wide(UIUtil.label("", &"SmallLabel")))
	for text in ["อาชีพฉัน", "อาชีพอื่น"]:
		var l := UIUtil.label(text, &"BoldLabel", HORIZONTAL_ALIGNMENT_CENTER)
		l.custom_minimum_size = Vector2(SEGMENT.x * 3.0 + 6.0, 0)
		line.add_child(l)
	line.add_child(_margin_right())
	return line


## "ทั้งหน้านี้": sets every row of the tab at once.
func _whole_row(pairs: bool) -> Control:
	var panel := _card(Color("182c44"))
	panel.name = "WholeTab"
	var line := UIUtil.hbox(14)
	panel.add_child(line)
	var l := UIUtil.label("ตั้งทั้งหน้านี้พร้อมกัน", &"BoldLabel")
	l.add_theme_color_override("font_color", UIPalette.CYAN)
	line.add_child(_wide(l))
	for other in ([false, true] if pairs else [false]):
		var seg := UIUtil.hbox(3)
		seg.name = "WholeOther" if other else "WholeOwn"
		for choice in ORDER:
			var b := UIUtil.button(String(LootRules.NAMES[choice]), &"GhostButton", SEGMENT)
			b.add_theme_font_size_override("font_size", 17)
			b.add_theme_color_override("font_color", COLORS[choice])
			b.pressed.connect(func(): _set_whole(choice, other))
			seg.add_child(b)
		line.add_child(seg)
	return panel


func _line(row: Dictionary) -> Control:
	var panel := _card()
	panel.name = "Row_" + String(row.key)
	var line := UIUtil.hbox(14)
	panel.add_child(line)
	var icon := UIUtil.texture_rect(ItemLook.icon(row.item), Vector2(42, 42))
	line.add_child(icon)
	var name_label := UIUtil.label(String(row.name), &"BoldLabel")
	name_label.add_theme_color_override("font_color", UIPalette.TEXT if bool(row.get("slot", false)) else _readable(row.color))
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_child(_wide(name_label))
	line.add_child(_segment(row, String(row.key)))
	if bool(row.pair):
		line.add_child(_segment(row, String(row.key) + LootRules.OTHER))
	return panel


## A row's plate, close-fitting so a phone shows many.
func _card(color := Color("24405a")) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(12)
	style.set_border_width_all(1)
	style.border_color = color.lightened(0.18)
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	style.content_margin_left = 12
	style.content_margin_right = 6
	panel.add_theme_stylebox_override("panel", style)
	return panel


## An item's colour, light enough to read on a row.
func _readable(color: Color) -> Color:
	var lack := 0.62 - color.get_luminance()
	return color.lerp(Color.WHITE, clampf(lack, 0.0, 0.6))


func _wide(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return c


## (As wide as a card's own right margin, so the column names stand over their buttons.)
func _margin_right() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(6, 0)
	return c


## เก็บ / ขาย / ไม่เก็บ for one key, the choice lit.
func _segment(row: Dictionary, key: String) -> Control:
	var seg := UIUtil.hbox(3)
	seg.name = "Seg_" + key
	seg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var buttons := {}
	for choice in ORDER:
		var text := "ตามเกรด" if bool(row.get("slot", false)) and choice == LootRules.KEEP else String(LootRules.NAMES[choice])
		var b := UIUtil.button(text, &"", SEGMENT)
		b.name = ["Leave", "Keep", "Sell"][choice]
		b.add_theme_font_size_override("font_size", 17)
		b.pressed.connect(func(): _choose(row, key, choice))
		seg.add_child(b)
		buttons[choice] = b
	_segments[key] = buttons
	_paint(key)
	return seg


func _paint(key: String) -> void:
	var now := LootRules.value(key)
	for choice: int in _segments[key]:
		_light(_segments[key][choice], COLORS[choice], choice == now)


func _light(b: Button, color: Color, lit: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color if lit else Color(0.1, 0.13, 0.2, 0.85)
	style.set_corner_radius_all(10)
	style.set_border_width_all(2)
	style.border_color = color.lightened(0.25) if lit else Color(color, 0.35)
	for state in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(state, style)
	var ink := Color("16202c") if lit else UIPalette.TEXT_DIM
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(state, ink)


func _choose(row: Dictionary, key: String, choice: int) -> void:
	if LootRules.value(key) == choice:
		return
	if choice != LootRules.KEEP and LootRules.is_dear(row) and LootRules.value(key) == LootRules.KEEP:
		var whose := " (อาชีพอื่น)" if key.ends_with(LootRules.OTHER) else ""
		if not await _sure("%s%s เป็นของมีค่า" % [String(row.name), whose], choice) or not _segments.has(key):
			return
	LootRules.set_value(key, choice)
	_paint(key)
	_count()


func _set_whole(choice: int, other: bool) -> void:
	var targets: Array[String] = []
	var dear := false
	for row in _rows:
		if not row.has("key") or (other and not bool(row.pair)):
			continue
		var key := String(row.key) + (LootRules.OTHER if other else "")
		if LootRules.value(key) == choice:
			continue
		targets.append(key)
		dear = dear or (LootRules.is_dear(row) and LootRules.value(key) == LootRules.KEEP)
	if targets.is_empty():
		return
	var at := tab
	if choice != LootRules.KEEP and dear:
		if not await _sure("หน้านี้มีของมีค่าอยู่ด้วย", choice) or tab != at:
			return
	for key in targets:
		LootRules.set_value(key, choice)
		_paint(key)
	_count()


func _sure(what: String, choice: int) -> bool:
	var sell := choice == LootRules.SELL
	var ok: bool = await ModalDialog.confirm(self, "ขายอัตโนมัติ?" if sell else "ไม่เก็บ?",
			"%s\n%s" % [what, "ของที่ดรอปจะถูกขายทันทีที่เก็บได้\n" + Buyback.promise() if sell else "ของแบบนี้จะไม่ดรอปให้เก็บจนกว่าจะเปลี่ยนกลับ"],
			"ขายเลย" if sell else "ไม่เก็บ", "ยกเลิก", true)
	return ok and is_inside_tree()


## The two limits of the sales: the level of plain gear, and pieces better than the worn one.
func _limits() -> Control:
	var line := UIUtil.hbox(8)
	line.name = "Limits"
	var l := UIUtil.label("ขายเฉพาะอุปกรณ์", &"BoldLabel")
	l.name = "LevelTitle"
	line.add_child(l)
	var shown := UIUtil.label("", &"BoldLabel", HORIZONTAL_ALIGNMENT_CENTER)
	shown.name = "LevelLimit"
	shown.custom_minimum_size = Vector2(130, 0)
	var step := func(by: int):
		var at := maxi(0, LootRules.LEVEL_STEPS.find(LootRules.level_limit()))
		LootRules.set_level_limit(LootRules.LEVEL_STEPS[clampi(at + by, 0, LootRules.LEVEL_STEPS.size() - 1)])
	var write := func():
		shown.text = "ทุกเลเวล" if LootRules.level_limit() == 0 else "ต่ำกว่า Lv.%d" % LootRules.level_limit()
	for by in [-1, 1]:
		var b := UIUtil.button("−" if by < 0 else "+", &"", Vector2(52, 46))
		b.name = "LevelDown" if by < 0 else "LevelUp"
		b.pressed.connect(func():
			step.call(by)
			write.call()
			_count())
		if by > 0:
			line.add_child(shown)
		line.add_child(b)
	write.call()
	line.add_child(UIUtil.spacer())
	var better := UIUtil.button("", &"", Vector2(330, 46))
	better.name = "KeepBetter"
	better.add_theme_font_size_override("font_size", 17)
	var mark := func():
		better.text = "%s ไม่ขายของที่ดีกว่าที่ใส่อยู่" % ("✔" if LootRules.spares_better() else "✖")
		better.add_theme_color_override("font_color", COLORS[LootRules.KEEP] if LootRules.spares_better() else UIPalette.TEXT_MUTED)
	better.pressed.connect(func():
		LootRules.set_spares_better(not LootRules.spares_better())
		mark.call()
		_count())
	mark.call()
	line.add_child(better)
	return line


## Loot comes in while the page is open: the foot counts again, once a frame.
var _count_queued := false


func _count_soon() -> void:
	if _count_queued:
		return
	_count_queued = true
	(func():
		_count_queued = false
		if is_inside_tree():
			_count(false)).call_deferred()


## The foot: what the rules would sell in the bag now.
func _count(rules_changed := true) -> void:
	if rules_changed:
		_paint_grades()
	var picked := LootRules.bag_sale()
	var gold := 0
	for i in picked:
		gold += ItemData.sell_price(Game.profile.inv[i])
	_sell.text = "ขายของในกระเป๋า %d ชิ้น" % picked.size() if not picked.is_empty() else "ในกระเป๋าไม่มีของที่ตั้งขาย"
	_sell.disabled = picked.is_empty()
	_foot.text = "ใช้กับของที่ดรอปทันที · เหรียญเก็บเสมอ · ของที่ล็อก ตีบวก หรือใส่อยู่ไม่ถูกขาย · ขายไปแล้วกดซื้อคืนได้"
	if not picked.is_empty():
		_foot.text = "ของในกระเป๋าที่ตรงกับกฎ %d ชิ้น ได้ %s เหรียญ · ของที่ล็อก ตีบวก หรือใส่อยู่ไม่ถูกขาย" % [picked.size(), PlayerStall.thousands(gold)]


func _sell_bag() -> void:
	var picked := LootRules.bag_sale()
	if picked.is_empty():
		return
	var gold := 0
	var items: Array = []
	for i in picked:
		gold += ItemData.sell_price(Game.profile.inv[i])
		items.append(Game.profile.inv[i])
	# The dearest first, so nothing precious goes unseen.
	items.sort_custom(func(a, b): return ItemData.sell_price(a) > ItemData.sell_price(b))
	var names: Array[String] = []
	for item in items.slice(0, 5):
		names.append(ItemData.name_of(item) + (" ×%d" % int(item.count) if ItemData.is_stackable(item) and int(item.get("count", 1)) > 1 else ""))
	var more := " และอีก %d ชิ้น" % (items.size() - names.size()) if items.size() > names.size() else ""
	var ok: bool = await ModalDialog.confirm(self, "ขาย %d ชิ้น?" % picked.size(), "%s%s\nได้ %s เหรียญ\n%s" % [", ".join(names), more, PlayerStall.thousands(gold), Buyback.promise()], "ขายเลย", "ยกเลิก", true)
	if not ok or not is_inside_tree():
		return
	var result := LootRules.sell_bag()
	if int(result.count) > 0:
		AudioManager.play_sfx(&"coin")
		Game.say("ขาย %d ชิ้น ได้ %s เหรียญ" % [int(result.count), PlayerStall.thousands(int(result.gold))], &"success")
	_count()


func _recommend() -> void:
	var ok: bool = await ModalDialog.confirm(self, "ใช้แบบแนะนำ?", "ขายอุปกรณ์เกรดธรรมดาและดี ของอาชีพอื่นถึงเกรดหายาก และยาขวดเล็ก\nที่เหลือเก็บทั้งหมด", "ใช้เลย", "ยกเลิก")
	if ok and is_inside_tree():
		LootRules.recommend()
		_again()


func _keep_all() -> void:
	LootRules.reset()
	Game.say("ตั้งเป็นเก็บทุกอย่างแล้ว", &"info")
	_again()


func _again() -> void:
	var old := get_node_or_null("Limits") as Control
	var at := old.get_index()
	remove_child(old)
	old.queue_free()
	var fresh := _limits()
	add_child(fresh)
	move_child(fresh, at)
	open_tab(tab)
