class_name BuybackView
extends VBoxContainer
## "ซื้อคืน" (Buyback): what the hero sold to the shop, with a button to have each sale
## back for the coins it brought. One view for the shop (ShopScreen) and the bag's page
## (GameMenu, also reached from the loot rules). Tapping a row shows the item's card beside
## the list.
##
## The game runs on under it and the rules may be selling drops meanwhile, so the rows
## stay where they are while it is open: a sale bought back stays as a row that says so,
## and what is sold after the list was made waits behind the "ขายเพิ่ม" button. Only the
## buttons follow the coins and the room in the bag (_follow).

signal closed()

const BUY_SIZE := Vector2(168, 60)

## The order chosen, kept between visits.
static var best_first := false

## In the shop its own header already shows the coins.
var shows_gold := true
## The sales on show (entries of the hero's own list), and which of them were bought here.
var _sales: Array = []
var _bought := {}
var _picked := -1
var _rows: VBoxContainer
var _scroll: TouchScroll
var _side: Control
var _card: VBoxContainer
var _wallet: Label
var _note: Label
var _more: Button
var _tabs := {}
var _queued := false


func _init(p_shows_gold := true) -> void:
	shows_gold = p_shows_gold
	name = "BuybackView"
	add_theme_constant_override("separation", 8)


func _ready() -> void:
	var narrow := get_viewport().get_visible_rect().size.x < 1400.0
	var head := UIUtil.hbox(8)
	add_child(head)
	head.add_child(UIUtil.label("ซื้อคืน", &"HeaderLabel"))
	_wallet = UIUtil.label("", &"BoldLabel")
	_wallet.name = "Wallet"
	_wallet.add_theme_color_override("font_color", UIPalette.GOLD)
	_wallet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wallet.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(_wallet)
	for spec in [[false, "ล่าสุดก่อน", "Newest"], [true, "ของดีก่อน", "Best"]]:
		var b := UIUtil.button(String(spec[1]), &"", Vector2(136, 56))
		b.name = String(spec[2])
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(_sort.bind(bool(spec[0])))
		head.add_child(b)
		_tabs[bool(spec[0])] = b
	var back := UIUtil.button("กลับ", &"PrimaryButton", Vector2(110, 56))
	back.name = "Back"
	back.pressed.connect(func(): closed.emit())
	head.add_child(back)
	_note = UIUtil.label("", &"SmallLabel")
	_note.name = "Note"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_note)
	var body := UIUtil.hbox(14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(body)
	var left := UIUtil.vbox(6)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(left)
	_more = UIUtil.button("", &"AccentButton", Vector2(0, 56))
	_more.name = "More"
	_more.pressed.connect(refresh)
	left.add_child(_more)
	_scroll = _list("Sales")
	left.add_child(_scroll)
	_rows = _scroll.get_child(0) as VBoxContainer
	_side = UIUtil.panel(&"CardPanel")
	_side.name = "Card"
	_side.custom_minimum_size = Vector2(290 if narrow else 380, 0)
	body.add_child(_side)
	var card_scroll := _list("CardScroll")
	_side.add_child(card_scroll)
	# The words keep off the scroll bar.
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 8)
	card_scroll.get_child(0).add_child(pad)
	_card = UIUtil.vbox(6)
	pad.add_child(_card)
	Game.gold_changed.connect(func(_g): _follow_soon())
	Game.inventory_changed.connect(_follow_soon)
	refresh()


func _list(list_name: String) -> TouchScroll:
	var scroll := TouchScroll.new()
	scroll.name = list_name
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var box := UIUtil.vbox(6)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	return scroll


func _sort(best: bool) -> void:
	best_first = best
	refresh()


## The list made again: what can be bought back now, in the chosen order.
func refresh() -> void:
	_sales = Buyback.shown(best_first)
	_bought.clear()
	_picked = -1
	for best: bool in _tabs:
		UIUtil.mark_tab(_tabs[best], best == best_first)
	UIUtil.clear(_rows)
	for k in _sales.size():
		_rows.add_child(_row(k))
	_side.visible = not _sales.is_empty()
	if _sales.is_empty():
		var none := UIUtil.label("ยังไม่มีของที่ขายไป", &"SubHeaderLabel", HORIZONTAL_ALIGNMENT_CENTER)
		none.name = "Empty"
		_rows.add_child(none)
		var why := UIUtil.label("ของที่ขายให้ร้าน ขายจากกระเป๋า หรือขายอัตโนมัติตอนเก็บ จะมาอยู่ที่นี่ให้ซื้อคืนได้", &"DimLabel", HORIZONTAL_ALIGNMENT_CENTER)
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_rows.add_child(why)
	_scroll.scroll_vertical = 0
	_show_card()
	_follow()


## Several signals fire for one sale: the buttons follow once, at the end of the frame.
func _follow_soon() -> void:
	if _queued:
		return
	_queued = true
	(func():
		_queued = false
		if is_inside_tree():
			_follow()).call_deferred()


## The coins, the room in the bag, and what each row's button can do now.
func _follow() -> void:
	var full := Game.inventory_free() <= 0 and not _sales.is_empty()
	var wallet := "กระเป๋า %d/%d" % [Game.profile.inv.size(), Game.bag_size()]
	if shows_gold:
		wallet = "เหรียญ %s · %s" % [PlayerStall.thousands(int(Game.profile.gold)), wallet]
	_wallet.text = wallet
	_note.text = "กระเป๋าเต็ม ขายหรือฝากของก่อนถึงจะซื้อคืนได้" if full else "ซื้อคืนได้ในราคาที่ขายไป · เก็บไว้ %d รายการ เกินแล้วของที่มีค่าน้อยหายไปก่อน" % Buyback.MAX
	if full:
		_note.add_theme_color_override("font_color", UIPalette.WARNING)
	else:
		_note.remove_theme_color_override("font_color")
	for k in _sales.size():
		var row := _rows.get_child(k) as Control
		var why := "bought" if _bought.has(k) else Buyback.problem(_sales[k])
		var b := row.find_child("Buy", true, false) as Button
		b.text = {"": "ซื้อคืน", "bought": "ซื้อคืนแล้ว", "gone": "ไม่อยู่แล้ว", "gold": "เหรียญไม่พอ", "bag": "กระเป๋าเต็ม"}[why]
		b.disabled = why != ""
		row.modulate.a = 0.55 if why in ["bought", "gone"] else 1.0
		(row.find_child("Ago", true, false) as Label).text = _ago_text(_sales[k])
	var fresh := 0
	for entry in Buyback.entries():
		if not _sales.any(func(s): return is_same(s, entry)):
			fresh += 1
	_more.text = "ขายเพิ่มอีก %d รายการ แตะเพื่อดู" % fresh
	_more.visible = fresh > 0


static func _ago_text(sale: Dictionary) -> String:
	var ago := PlayerStallView._ago(int(maxf(0.0, WorldPresence.clock() - float(sale.at)) / 60.0))
	return "ขาย" + (ago if ago.begins_with("เมื่อ") else "เมื่อ " + ago)


static func _name_text(item: Dictionary) -> String:
	var count := int(item.get("count", 1)) if ItemData.is_stackable(item) else 1
	return ItemData.name_of(item) + (" ×%s" % PlayerStall.thousands(count) if count > 1 else "")


## An item's colour, light enough to read on a row.
static func _readable(item: Dictionary) -> Color:
	var color := ItemData.color_of(item)
	return color.lerp(Color.WHITE, clampf(0.42 - color.get_luminance(), 0.0, 0.5))


func _row(k: int) -> Control:
	var item: Dictionary = _sales[k].item
	var panel := UIUtil.panel(&"CardPanel")
	panel.name = "Sale%d" % k
	# The whole row shows the item's card; its own button lies over that.
	var tap := UIUtil.button("", &"", Vector2.ZERO)
	tap.name = "Open"
	tap.flat = true
	tap.pressed.connect(_pick.bind(k))
	panel.add_child(tap)
	var line := UIUtil.hbox(10)
	panel.add_child(line)
	line.add_child(UIUtil.texture_rect(ItemLook.icon(item), Vector2(60, 60)))
	var info := UIUtil.vbox(1)
	info.name = "Info"
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(info)
	var title := UIUtil.label(_name_text(item), &"BoldLabel")
	title.name = "ItemName"
	title.add_theme_color_override("font_color", _readable(item))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(title)
	if item.get("kind", "") == "equip":
		info.add_child(_small("%s • %s • %s" % [ItemData.SLOT_NAMES[item.slot], ItemData.RARITY_NAMES[int(item.get("rarity", 0))], ItemData.level_text(int(item.level))]))
	var paid := UIUtil.hbox(10)
	info.add_child(paid)
	var price := UIUtil.label("%s เหรียญ" % PlayerStall.thousands(int(_sales[k].gold)), &"BoldLabel")
	price.name = "Price"
	price.add_theme_color_override("font_color", UIPalette.GOLD)
	paid.add_child(price)
	var ago := UIUtil.label("", &"SmallLabel")
	ago.name = "Ago"
	ago.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	paid.add_child(ago)
	_let_taps_through(line)
	var buy := UIUtil.button("ซื้อคืน", &"PrimaryButton", BUY_SIZE)
	buy.name = "Buy"
	buy.add_theme_font_size_override("font_size", 19)
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.pressed.connect(_buy.bind(k))
	line.add_child(buy)
	return panel


static func _small(text: String) -> Label:
	var l := UIUtil.label(text, &"SmallLabel")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func _let_taps_through(node: Control) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		if child is Control:
			_let_taps_through(child)


func _buy(k: int) -> void:
	if _bought.has(k):
		return
	var sale: Dictionary = _sales[k]
	if Buyback.buy(sale) != "":
		_follow()
		return
	_bought[k] = true
	AudioManager.play_sfx(&"coin")
	var item: Dictionary = sale.item
	# The rules sell drops only, never the bag by themselves; their own button would take it.
	var again := " (ตรงกับกฎขาย ล็อกไว้ได้ถ้าจะเก็บ)" if LootRules.rule(item) == LootRules.SELL else ""
	Game.say("ซื้อคืน%s แล้ว อยู่ในกระเป๋า%s" % [_name_text(item), again], &"success")
	_follow()


## Row [param k]'s item on the card beside the list; its frame is lit.
func _pick(k: int) -> void:
	_picked = k
	_show_card()


func _show_card() -> void:
	for n in _sales.size():
		var row := _rows.get_child(n) as PanelContainer
		row.remove_theme_stylebox_override("panel")
		if n == _picked:
			var lit := row.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
			if lit != null:
				lit.border_color = UIPalette.GOLD
				row.add_theme_stylebox_override("panel", lit)
	UIUtil.clear(_card)
	(_side.get_child(0) as TouchScroll).scroll_vertical = 0
	if _picked < 0:
		_card.add_child(UIUtil.label("แตะรายการเพื่อดูรายละเอียด" if not _sales.is_empty() else "", &"DimLabel"))
		return
	var item: Dictionary = _sales[_picked].item
	_card.add_child(UIUtil.texture_rect(ItemLook.icon(item), Vector2(0, 72)))
	var title := UIUtil.label(_name_text(item), &"SubHeaderLabel")
	title.add_theme_color_override("font_color", _readable(item))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card.add_child(title)
	if item.get("kind", "") == "equip":
		_card.add_child(_small("%s • %s • ต้องการ %s" % [ItemData.SLOT_NAMES[item.slot], ItemData.RARITY_NAMES[int(item.get("rarity", 0))], ItemData.level_text(int(item.level))]))
	var tag := ItemData.class_tag(item, String(Game.class_id()))
	if tag != "":
		var owner_tag := _small(tag)
		owner_tag.add_theme_color_override("font_color", ItemData.CLASS_TAG_COLOR)
		_card.add_child(owner_tag)
	for text in ItemData.detail_lines(item):
		var l := UIUtil.label(text, &"BoldLabel" if not text.begins_with("เซต") else &"SmallLabel")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_card.add_child(l)
