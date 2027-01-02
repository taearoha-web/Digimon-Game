extends Node
## Pictures of "ซื้อคืน" (BuybackView) as a phone held sideways shows it: in the shop, on the
## bag's page, and with a full bag and few coins; with the pages that lead to it.
##   xvfb-run -a -s "-screen 0 1600x737x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/buyback_shots.tscn -- <out_dir> [width height]
## Writes buyback_shop.png, buyback_bag.png and the rest beside them.

var out_dir := "user://"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	WorldPlayers.persist = false
	Game.set_process(false)
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: out_dir = args[0]
	if args.size() > 2: get_window().size = Vector2i(int(args[1]), int(args[2]))
	_hero()
	var back := UIUtil.sky_background()
	add_child(back)
	var shop := ShopScreen.new()
	add_child(shop)
	shop.open_shop()
	await _shoot("buyback_shop_lists")
	shop.open_buyback()
	var view := shop.find_child("BuybackView", true, false) as BuybackView
	(view.find_child("Best", true, false) as Button).pressed.emit()
	view._pick(1)
	await _shoot("buyback_shop")
	shop.close_shop()
	shop.open_stall(3)
	await _shoot("buyback_stall")
	shop.close_shop()
	shop.open_shop()
	shop._bulk_sell(2)
	await _shoot("buyback_shop_ask")
	shop.queue_free()
	BuybackView.best_first = false
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"inventory")
	await _shoot("buyback_bag_button")
	menu._open_buyback()
	view = menu.find_child("BuybackView", true, false) as BuybackView
	view._pick(0)
	(view.find_child("Sale2", true, false).find_child("Buy", true, false) as Button).pressed.emit()
	Game.sell_item(0)
	await _shoot("buyback_bag")
	Game.profile.gold = 900
	while Game.inventory_free() > 0:
		Game.profile.inv.append(ItemData.generate(20, &"mage", Game.rng, 0, "ring"))
	view.refresh()
	(view.find_child("Sales", true, false) as TouchScroll).scroll_vertical = 260
	await _shoot("buyback_full")
	Game.profile[Buyback.KEY] = []
	view.refresh()
	await _shoot("buyback_empty")
	menu._open_loot_rules()
	await _shoot("buyback_rules")
	var rules := menu.find_child("LootRulesView", true, false) as LootRulesView
	rules.open_tab("star")
	await _shoot("rules_star")
	(rules.find_child("Grade4", true, false) as Button).pressed.emit()
	await _shoot("rules_red_ask")
	for dialog in menu.find_children("*", "ModalDialog", true, false):
		dialog.queue_free()
	LootRules.keep_from(4)
	rules.open_tab("star")
	await _shoot("rules_star_red")
	rules.open_tab("wings")
	await _shoot("rules_wings_red")
	LootRules.set_spares_better(false)
	LootRules.set_value("g0", LootRules.SELL)
	(menu.find_child("LootRulesView", true, false) as LootRulesView)._sell_bag()
	await _shoot("buyback_rules_ask")
	get_tree().quit()


## A hero who has sold a little of everything over two days.
func _hero() -> void:
	Game.rng.seed = 5
	Game.new_profile(&"warrior", "ผู้กล้า", FaceKit.default_look())
	Game.profile.level = 100
	Game.paragon().level = 500
	Game.profile.gold = 1254300
	var sold: Array = [ItemData.generate(38, &"warrior", Game.rng, 0, "boots"), ItemData.potion("hp_l", 47), ItemData.generate(92, &"mage", Game.rng, 3, "weapon"),
		ItemData.jewel("purple", 128), Star500Gear.item("warrior", "weapon"), SkillBook.item(String(SkillBook.stages("mage")[1].id)), ItemData.wings(Game.rng, "warrior", 4),
		ItemData.generate(60, &"archer", Game.rng, 1, "ring"), ChaturGear.item("warrior", "helm"), ItemData.jewel("wk1_4", 2), ItemData.generate(70, &"warrior", Game.rng, 2, "armor"), ItemData.potion("mp_xl", 9)]
	sold[4]["plus"] = 12
	sold[2]["plus"] = 9
	var now := WorldPresence.clock()
	for k in sold.size():
		Game.profile[Buyback.KEY].append({"item": sold[k], "gold": ItemData.sell_price(sold[k]), "at": int(now) - [20, 190, 1500, 4000, 9000, 20000, 60000, 90000, 100000, 120000, 150000, 170000][k]})
	Game.profile.inv = [ItemData.potion("hp_god", 20)]
	for k in 18:
		Game.profile.inv.append(ItemData.generate(30 + k * 3, &"warrior" if k % 2 == 0 else &"priest", Game.rng, k % 4, String(ItemData.SLOTS[k % ItemData.SLOTS.size()])))


func _shoot(shot_name: String) -> void:
	for i in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir.path_join(shot_name + ".png"))
	print("shot ", shot_name)
