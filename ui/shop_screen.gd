class_name ShopScreen
extends CanvasLayer
## The merchant: potions and gear to buy, anything in the bag to sell. The same screen
## opens a world player's stall (open_stall): its finds (StallStock) on the buy side at
## the stall's prices, the bag on the sell side at what the stall pays. What was sold to
## the merchant can be bought back here (BuybackView); what a world player bought is theirs.

signal closed()

## Bottle counts the − and + buttons step through for potions and scrolls.
const QTY_STEPS := [1, 5, 10, 20, 50, 99]

var is_open := false
## Chosen count per stackable item id (merchant buys) or "consign|<id>" (stall
## consignments); kept between visits.
var _qty := {}
var _root: Control
var _buy_box: VBoxContainer
var _sell_box: VBoxContainer
var _gold: Label
var _title: Label
var _buy_title: Label
var _sell_title: Label
## The merchant's "ขายอุปกรณ์ ≤ grade" quick buttons over the sell list.
var _bulk_bar: HBoxContainer
## The merchant's "ซื้อคืน": its button, and the page that stands in for the two lists.
var _back_button: Button
var _lists: HBoxContainer
var _buyback: BuybackView
## The world player whose stall is open (WorldPlayers index), -1 for the merchant.
var stall := -1


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.1, 0.8)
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
	var column := UIUtil.vbox(10)
	panel.add_child(column)
	var head := UIUtil.hbox(14)
	column.add_child(head)
	_title = UIUtil.label("ร้านค้า", &"HeaderLabel")
	_title.name = "Title"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	_gold = UIUtil.label("", &"SubHeaderLabel")
	_gold.add_theme_color_override("font_color", UIPalette.GOLD)
	head.add_child(_gold)
	_back_button = UIUtil.button("ซื้อคืน", &"AccentButton", Vector2(180, 60))
	_back_button.name = "Buyback"
	_back_button.pressed.connect(open_buyback)
	head.add_child(_back_button)
	var close := UIUtil.button("ปิด", &"PrimaryButton", Vector2(140, 60))
	close.pressed.connect(close_shop)
	head.add_child(close)
	var row := UIUtil.hbox(14)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(row)
	_lists = row
	_buy_box = _make_list(row, "ซื้อ")
	_sell_box = _make_list(row, "ขาย (กระเป๋าของคุณ)")
	_buy_title = _buy_box.get_parent().get_parent().get_child(0) as Label
	_sell_title = _sell_box.get_parent().get_parent().get_child(0) as Label
	# Gear sold many at once at the merchant: every unlocked piece up to a grade
	# (Game.bulk_sell_pick: never enhanced, socketed or special), behind a confirm.
	_bulk_bar = UIUtil.hbox(6)
	_bulk_bar.name = "BulkSell"
	var sell_col := _sell_box.get_parent().get_parent()
	sell_col.add_child(_bulk_bar)
	sell_col.move_child(_bulk_bar, 1)
	for r in 3:
		var quick := UIUtil.button("", &"", Vector2(0, 52))
		quick.name = "BulkSell%d" % r
		quick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		quick.add_theme_font_size_override("font_size", 17)
		quick.add_theme_color_override("font_color", ItemData.RARITY_COLORS[r].lightened(0.25))
		quick.pressed.connect(_bulk_sell.bind(r))
		_bulk_bar.add_child(quick)
	Game.inventory_changed.connect(_queue_rebuild)
	Game.gold_changed.connect(func(_g): _queue_rebuild())


func _make_list(row: Control, title: String) -> VBoxContainer:
	var col := UIUtil.vbox(6)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	col.add_child(UIUtil.label(title, &"SubHeaderLabel"))
	var scroll := TouchScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var box := UIUtil.vbox(6)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	return box


func open_shop() -> void:
	stall = -1
	_title.text = "ร้านค้า"
	_buy_title.text = "ซื้อ"
	_sell_title.text = "ขาย (กระเป๋าของคุณ)"
	_open()


## World player `world_index`'s stall: the good things it found to buy, the bag to sell
## at the stall's better price, or left with the keeper to sell later (StallStock.consign).
## Every lot can be haggled over once a restock window; the consignments due are paid as
## the stall opens (StallStock.open).
func open_stall(world_index: int) -> void:
	if world_index < 0 or world_index >= WorldPlayers.size():
		return
	stall = world_index
	StallStock.open(world_index)
	# The week's หนึ่งในใต้หล้า (MazeCrown) keeps its crown on its stall's sign too.
	_title.text = ("ร้านของ %s %s %s" % [MazeCrown.CROWN, MazeCrown.TITLE_NAME, WorldPlayers.entry(world_index).name]) if MazeCrown.ai_holds(world_index) else "ร้านของ %s" % WorldPlayers.entry(world_index).name
	_buy_title.text = "ของดีที่เก็บมาขาย (%s)" % StallStock.KIND_NAMES[StallStock.specialty(world_index)]
	_sell_title.text = "ขายให้ร้านนี้ (ราคาดีกว่าพ่อค้า แต่ซื้อคืนไม่ได้)"
	_open()


func _open() -> void:
	is_open = true
	_drop_buyback()
	# The game keeps running under it (auto-hunt goes on; Main._screen_open holds back world taps).
	_root.visible = true
	AudioManager.play_ui(&"ui_open")
	_rebuild()


func close_shop() -> void:
	is_open = false
	stall = -1
	_root.visible = false
	_drop_buyback()
	# A closed screen keeps nothing: its lists are built again when it opens.
	UIUtil.clear(_buy_box)
	UIUtil.clear(_sell_box)
	closed.emit()


## The merchant's page of what was sold to it, in place of the two lists until "กลับ".
func open_buyback() -> void:
	if not is_open or stall >= 0 or _buyback != null:
		return
	_buyback = BuybackView.new(false)
	_buyback.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_buyback.closed.connect(func():
		_drop_buyback()
		_rebuild())
	_lists.visible = false
	_back_button.visible = false
	_lists.get_parent().add_child(_buyback)


func _drop_buyback() -> void:
	_lists.visible = true
	_back_button.visible = stall < 0
	if _buyback != null:
		var holder := _buyback
		_buyback = null
		holder.hide()
		holder.queue_free()


## Stock for the player's level: the same every visit until the next tier.
func _stock() -> Array[Dictionary]:
	var level: int = Game.profile.level
	var stock: Array[Dictionary] = [ItemData.potion("hp_s"), ItemData.potion("mp_s")]
	if level >= 7:
		stock.append(ItemData.potion("hp_m"))
		stock.append(ItemData.potion("mp_m"))
	if level >= 16:
		stock.append(ItemData.potion("hp_l"))
		stock.append(ItemData.potion("mp_l"))
	if level >= 40:
		stock.append(ItemData.potion("hp_xl"))
		stock.append(ItemData.potion("mp_xl"))
	if level >= 70:
		stock.append(ItemData.potion("hp_war"))
		stock.append(ItemData.potion("hp_xxl"))
		stock.append(ItemData.potion("mp_xxl"))
	if level >= 100:
		stock.append(ItemData.potion("hp_god"))
	stock.append(ItemData.potion("town_scroll"))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d|%s" % [ItemData.tier_for(level), Game.profile.class])
	for slot in ItemData.SLOTS:
		stock.append(ItemData.generate(maxi(1, level), Game.class_id(), rng, 0 if rng.randf() < 0.65 else 1, slot))
	return stock



## Several signals usually fire for one action (an upgrade changes the skill points and
## the gold, a sale the bag and the gold); rebuild once, at the end of the frame.
var _rebuild_queued := false


func _queue_rebuild() -> void:
	if not is_open or _rebuild_queued:
		return
	_rebuild_queued = true
	(func():
		_rebuild_queued = false
		if is_open:
			_rebuild()).call_deferred()

func _rebuild() -> void:
	var buy_scroll := _buy_box.get_parent() as TouchScroll
	var sell_scroll := _sell_box.get_parent() as TouchScroll
	var buy_y := buy_scroll.retained_vertical_position()
	var sell_y := sell_scroll.retained_vertical_position()
	_gold.text = "เหรียญ: %s" % PlayerStall.thousands(int(Game.profile.gold))
	# The page of what was sold follows the bag and the coins itself.
	if _buyback != null:
		return
	var sold := Buyback.entries().size()
	_back_button.text = "ซื้อคืน (%d)" % sold if sold > 0 else "ซื้อคืน"
	UIUtil.clear(_buy_box)
	UIUtil.clear(_sell_box)
	_bulk_bar.visible = stall < 0
	for r in 3:
		var quick := _bulk_bar.get_child(r) as Button
		var n := Game.bulk_sell_pick(r).size()
		quick.text = "ขายอุปกรณ์ ≤%s (%d)" % [ItemData.RARITY_NAMES[r], n]
		quick.disabled = n <= 0
	if stall >= 0:
		_stall_rows()
	else:
		for item in _stock():
			if ItemData.is_stackable(item):
				_buy_box.add_child(_bulk_row(item))
			else:
				_buy_box.add_child(_row(item, ItemData.buy_price(item), "ซื้อ", func(): Game.buy_item(item.duplicate(true))))
	var empty := true
	for i in Game.profile.inv.size():
		var item: Dictionary = Game.profile.inv[i]
		empty = false
		# A reward-shop costume is never sold (it moves through the storage only).
		if ItemData.is_costume(item):
			continue
		if stall >= 0:
			_sell_box.add_child(_locked_row(_consign_row(item, i), item))
			continue
		var price := ItemData.unit_sell_price(item)
		_sell_box.add_child(_locked_row(_row(item, price, "ขาย", func(): _sell_pick(i, item, price, func(n: int): Game.sell_item(i, n))), item))
	if empty:
		_sell_box.add_child(UIUtil.label("กระเป๋าว่างเปล่า", &"DimLabel"))
	if stall >= 0:
		var out := StallStock.consignments()
		if not out.is_empty():
			var wait := maxi(1, int(ceil((float(out[0].due) - WorldPresence.clock()) / 60.0)))
			var note := UIUtil.label("ฝากขายอยู่ %d/%d ชิ้น ได้เงินชิ้นแรกในอีก %d นาที" % [out.size(), StallStock.CONSIGN_MAX, wait], &"DimLabel")
			note.name = "ConsignNote"
			_sell_box.add_child(note)
	buy_scroll.restore_vertical_position(buy_y)
	sell_scroll.restore_vertical_position(sell_y)


## The open stall's lots: each bought whole, gone from the stall until it restocks.
func _stall_rows() -> void:
	var who := stall
	var lots := StallStock.stock(who)
	for e in lots:
		var k := int(e.k)
		var row := _row(e.item, int(e.price), "ซื้อ", func(): StallStock.buy(who, k))
		row.name = "Lot_%d" % k
		var info := row.find_child("Info", true, false) as Control
		_lot_badges(row, info, e)
		var code := StallStock.haggled(who, k)
		if code == 0:
			var haggle := UIUtil.button("ต่อราคา", &"", Vector2(150, 48))
			haggle.name = "Haggle"
			haggle.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			haggle.pressed.connect(func():
				StallStock.haggle(who, k)
				_queue_rebuild())
			info.add_child(haggle)
		else:
			var off := StallStock.discount(who, k)
			var said := "ต่อราคาไม่ได้แล้ว" if off <= 0 else "ลดให้แล้ว %d%% (จาก %s)" % [off, PlayerStall.thousands(int(e.get("base", e.price)))]
			var tag := UIUtil.label(said, &"SmallLabel")
			tag.name = "Haggled"
			info.add_child(tag)
		_buy_box.add_child(row)
	var minutes := maxi(1, int((StallStock.restock_at(who, WorldPresence.clock()) - WorldPresence.clock()) / 60.0))
	var note := "ของชุดใหม่มาในอีก %d ชม. %d นาที" % [minutes / 60, minutes % 60] if minutes >= 60 else "ของชุดใหม่มาในอีก %d นาที" % minutes
	if lots.is_empty():
		note = "ของหมดแล้ว " + note
	_buy_box.add_child(UIUtil.label(note, &"DimLabel"))


## What makes a stall lot stand out, at a glance: its + on the icon's corner in the forge
## glow's colour (EnhanceFx.color_of), a "ของเด่น" chip over the name and a gold frame on
## a showpiece (StallStock.is_hot).
func _lot_badges(row: PanelContainer, info: Control, lot: Dictionary) -> void:
	var item: Dictionary = lot.item
	var plus := int(item.get("plus", 0))
	var icon := (row.get_child(0) as Control).get_child(0) as Control
	if plus > 0 and icon != null:
		var color: Color = EnhanceFx.color_of(plus) if plus >= EnhanceFx.GLOW_FROM else UIPalette.CYAN
		var tag := PanelContainer.new()
		tag.name = "PlusBadge"
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.05, 0.07, 0.13, 0.96)
		box.border_color = color
		box.set_border_width_all(2)
		box.set_corner_radius_all(9)
		box.content_margin_left = 7
		box.content_margin_right = 7
		box.content_margin_top = 0
		box.content_margin_bottom = 0
		tag.add_theme_stylebox_override("panel", box)
		var text := Label.new()
		text.text = "+%d" % plus
		text.add_theme_font_size_override("font_size", 19)
		text.add_theme_color_override("font_color", color.lightened(0.45))
		text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
		text.add_theme_constant_override("outline_size", 3)
		tag.add_child(text)
		icon.add_child(tag)
		tag.position = Vector2(-10, 40)
	var chips := UIUtil.hbox(6)
	chips.name = "Badges"
	if bool(lot.get("hot", false)):
		var hot := UIUtil.chip("★ ของเด่น", UIPalette.DANGER.lerp(UIPalette.GOLD, 0.35), 16)
		hot.name = "HotBadge"
		chips.add_child(hot)
		var frame := StyleBoxFlat.new()
		frame.bg_color = Color("3d2f1f")
		frame.border_color = UIPalette.GOLD
		frame.set_border_width_all(3)
		frame.set_corner_radius_all(14)
		frame.set_content_margin_all(10)
		row.add_theme_stylebox_override("panel", frame)
	if chips.get_child_count() > 0:
		info.add_child(chips)
		info.move_child(chips, 0)
	else:
		chips.free()


## A bag slot at a stall: sold now at the stall's price, or left with the keeper to sell
## for more, paid later: a stack with − and + picking how many (capped at the stack),
## a piece of gear whole.
func _consign_row(item: Dictionary, index: int) -> Control:
	var panel := _row(item, StallStock.sell_price(item), "ขาย", func(): _sell_pick(index, item, StallStock.sell_price(item), func(n: int): StallStock.sell(index, n)))
	panel.name = "Bag_%d" % index
	var unit := StallStock.consign_price(item)
	var stack := int(item.get("count", 1)) if ItemData.is_stackable(item) else 1
	var key := "consign|%s" % String(item.get("id", ""))
	var consign := UIUtil.button("ฝากขาย %s" % PlayerStall.thousands(unit), &"", Vector2(150, 56))
	consign.name = "Consign"
	var full := StallStock.consignments().size() >= StallStock.CONSIGN_MAX or unit <= 0
	var refresh := func():
		var n := clampi(int(_qty.get(key, 1)), 1, stack)
		_qty[key] = n
		consign.text = "ฝากขาย ×%d %s" % [n, PlayerStall.thousands(unit * n)] if stack > 1 else "ฝากขาย %s" % PlayerStall.thousands(unit)
		consign.disabled = full
	consign.pressed.connect(func():
		AudioManager.play_sfx(&"coin")
		StallStock.consign(index, clampi(int(_qty.get(key, 1)), 1, stack)))
	var line := panel.get_child(0) as Control
	if get_viewport().get_visible_rect().size.x < 1400.0:
		# A 1280 wide screen (667x375, an iPad): the two buttons one over the other. Side by
		# side they made both lists wider than the screen and "ปิด" stood half outside.
		var pair := UIUtil.vbox(6)
		pair.alignment = BoxContainer.ALIGNMENT_CENTER
		line.add_child(pair)
		(line.get_node("Sell") as Control).reparent(pair)
		pair.add_child(consign)
	else:
		line.add_child(consign)
	if stack > 1:
		var steps := QTY_STEPS.filter(func(n): return int(n) < stack)
		steps.append(stack)
		# A count kept from an earlier visit may not fit this stack: back to one bottle.
		if not steps.has(int(_qty.get(key, 1))):
			_qty[key] = 1
		_stepper(panel.find_child("Info", true, false) as Control, key, steps, refresh)
	refresh.call()
	return panel


## A sell row of a locked bag item (ItemData.is_locked): its sell and consign buttons
## read "ล็อกอยู่" and do nothing, and a padlock sits on the icon.
func _locked_row(panel: Control, item: Dictionary) -> Control:
	if not ItemData.is_locked(item):
		return panel
	for button_name in ["Sell", "Consign"]:
		var button := panel.find_child(button_name, true, false) as Button
		if button != null:
			button.text = "ล็อกอยู่"
			button.disabled = true
	# The row's first child is its line; the line's first child the item icon.
	var line := panel.get_child(0) as Control
	if line != null and line.get_child_count() > 0:
		var padlock := ItemData.lock_badge(20.0)
		padlock.position = Vector2(42, 0)
		line.get_child(0).add_child(padlock)
	return panel


## "ขายอุปกรณ์ ≤ grade": every bag piece Game.bulk_sell_pick takes, after a confirm.
func _bulk_sell(max_rarity: int) -> void:
	var picked := Game.bulk_sell_pick(max_rarity)
	if picked.is_empty():
		return
	var gold := 0
	for i in picked:
		gold += ItemData.sell_price(Game.profile.inv[i])
	var ok: bool = await ModalDialog.confirm(_root, "ขาย %d ชิ้น?" % picked.size(), "อุปกรณ์เกรด%sลงไปทั้งหมดในกระเป๋า ได้ %s เหรียญ\nไม่ขาย: ของที่สวมอยู่ ตีบวกแล้ว ล็อกไว้ ปีก ชุดเซต/ดาว/เทพ/มังกร\n%s" % [ItemData.RARITY_NAMES[max_rarity], PlayerStall.thousands(gold), Buyback.promise()], "ขายเลย", "ยกเลิก", true)
	if not ok or not is_open:
		return
	var result := Game.sell_many(Game.bulk_sell_pick(max_rarity))
	if int(result.count) > 0:
		AudioManager.play_sfx(&"coin")
		Game.say("ขาย %d ชิ้น ได้ %s เหรียญ" % [int(result.count), PlayerStall.thousands(int(result.gold))], &"success")


## "ขาย" on a bag row: one piece (or a stack of one) sells at once; a bigger stack opens
## the count chooser (QtyPicker: +1 +10 +100 ทั้งหมด with the total live) and [param sell]
## gets the count, all in one sale.
func _sell_pick(index: int, item: Dictionary, unit: int, sell: Callable) -> void:
	var stack := int(item.get("count", 1)) if ItemData.is_stackable(item) else 1
	if stack <= 1:
		sell.call(1)
		return
	var n: int = await QtyPicker.pick(_root, "ขาย%s" % ItemData.name_of(item), stack,
		func(c: int): return "ขาย %d ชิ้น ได้ %s เหรียญ (เหลือ %d)" % [c, PlayerStall.thousands(unit * c), stack - c], "ขาย", 1, ItemLook.icon(item))
	# The bag may have changed under the chooser: sell only the same stack.
	if n <= 0 or not is_open or index >= Game.profile.inv.size() or Game.profile.inv[index] != item:
		return
	sell.call(n)
	Game.say("ขาย%s ×%d ได้ %s เหรียญ" % [ItemData.name_of(item), n, PlayerStall.thousands(unit * n)], &"success")


## − and + under a row's name, stepping the count kept in _qty[key] through `steps`;
## `refresh` redraws the row for the count.
func _stepper(info: Control, key: String, steps: Array, refresh: Callable) -> void:
	var stepper := UIUtil.hbox(6)
	stepper.name = "Qty"
	info.add_child(stepper)
	var minus := UIUtil.button("−", &"", Vector2(64, 52))
	minus.name = "QtyMinus"
	var count := UIUtil.label("", &"BoldLabel", HORIZONTAL_ALIGNMENT_CENTER)
	count.name = "QtyCount"
	count.custom_minimum_size = Vector2(72, 0)
	var plus := UIUtil.button("+", &"", Vector2(64, 52))
	plus.name = "QtyPlus"
	stepper.add_child(minus)
	stepper.add_child(count)
	stepper.add_child(plus)
	var show := func():
		var n := int(_qty.get(key, 1))
		count.text = "×%d" % n
		minus.disabled = n <= int(steps[0])
		plus.disabled = n >= int(steps[-1])
		refresh.call()
	var step := func(dir: int):
		var at := steps.find(int(_qty.get(key, 1)))
		_qty[key] = int(steps[clampi((at if at >= 0 else 0) + dir, 0, steps.size() - 1)])
		show.call()
	minus.pressed.connect(step.bind(-1))
	plus.pressed.connect(step.bind(1))
	show.call()


## A potion or scroll: − and + pick how many bottles, the button buys them all at once.
func _bulk_row(item: Dictionary) -> Control:
	var id := String(item.id)
	var panel := _row(item, ItemData.buy_price(item), "ซื้อ", func():
		var lot := item.duplicate(true)
		lot["count"] = int(_qty.get(id, 1))
		Game.buy_item(lot))
	var buy := panel.find_child("Buy", true, false) as Button
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var refresh := func():
		var n := int(_qty.get(id, 1))
		var total := ItemData.buy_price(item) * n
		buy.text = "ซื้อ %s" % PlayerStall.thousands(total)
		buy.disabled = int(Game.profile.gold) < total
	_stepper(panel.find_child("Info", true, false) as Control, id, QTY_STEPS, refresh)
	return panel


func _row(item: Dictionary, price: int, action_label: String, action: Callable) -> Control:
	var panel := UIUtil.panel(&"CardPanel")
	var line := UIUtil.hbox(10)
	panel.add_child(line)
	var icon := TextureRect.new()
	icon.texture = ItemLook.icon(item)
	icon.custom_minimum_size = Vector2(64, 64)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line.add_child(icon)
	var info := UIUtil.vbox(1)
	info.name = "Info"
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(info)
	var qty := " ×%d" % int(item.count) if ItemData.is_stackable(item) and int(item.get("count", 1)) > 1 else ""
	var name_label := UIUtil.label(ItemData.name_of(item) + qty, &"BoldLabel")
	name_label.add_theme_color_override("font_color", ItemData.color_of(item))
	info.add_child(name_label)
	var summary := ", ".join(ItemData.stat_lines(item))
	if item.get("kind", "") == "equip":
		summary = "%s  %s" % [ItemData.level_text(int(item.level)), summary]
	var detail := UIUtil.label(summary, &"SmallLabel")
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(detail)
	# Gear of another class (drops come for every class): whose it is, muted.
	var tag := ItemData.class_tag(item, String(Game.profile.get("class", "")))
	if tag != "":
		var owner := UIUtil.label(tag, &"SmallLabel")
		owner.name = "ClassTag"
		owner.add_theme_color_override("font_color", ItemData.CLASS_TAG_COLOR)
		info.add_child(owner)
	var button := UIUtil.button("%s %s" % [action_label, PlayerStall.thousands(price)], &"PrimaryButton" if action_label == "ซื้อ" else &"", Vector2(150, 56))
	button.name = "Buy" if action_label == "ซื้อ" else "Sell"
	if action_label == "ซื้อ" and int(Game.profile.gold) < price:
		button.disabled = true
	button.pressed.connect(func():
		AudioManager.play_sfx(&"coin")
		action.call())
	line.add_child(button)
	return panel
