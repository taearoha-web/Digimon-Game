extends Node
## Bulk actions: selling a stack of 1000 potions in one sale, the gear multi-select
## (Game.bulk_sell_lock / bulk_sell_pick / sell_many) never taking enhanced, locked or
## special pieces, the storage's
## "ฝากทั้งหมด" / "เบิกทั้งหมด" in one write, the mount's "ทำหลายครั้ง", and the count
## chooser (QtyPicker) itself.
##   godot --headless --path . res://tests/integration/bulk_actions_test.tscn

var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _gear(rarity: int, seed_text: String) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(seed_text)
	var item := ItemData.generate(40, &"warrior", rng, rarity, "armor")
	item["set"] = ""
	item["plus"] = 0
	return item


func _same(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if int(a[i]) != int(b[i]):
			return false
	return true


func _count(kind: String, id: String) -> int:
	var n := 0
	for it in Game.profile.inv:
		if it.get("kind", "") == kind and String(it.get("id", "")) == id:
			n += int(it.get("count", 1))
	return n


func _ready() -> void:
	Game.set_process(false)
	Game.new_profile(&"warrior", "ขายส่งQA", FaceKit.default_look())
	Game.profile.level = 60
	Game.profile.bag_slots = Game.MAX_BAG
	_sell_potions()
	_gear_multi_select()
	_storage_moves()
	_mount_many()
	await _picker()
	_sell_next()
	check(Game._valid_profile(Game.profile), "the profile still validates for the save / cloud path after every bulk action")
	print("BULK ACTIONS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _sell_potions() -> void:
	Game.profile.inv.clear()
	Game.profile.gold = 0
	Game.add_item(ItemData.potion("hp_s", 1200))
	var unit := ItemData.unit_sell_price(Game.profile.inv[0])
	var signals := [0]
	var on_bag := func(): signals[0] += 1
	Game.inventory_changed.connect(on_bag)
	Game.sell_item(0, 1000)
	Game.inventory_changed.disconnect(on_bag)
	check(_count("potion", "hp_s") == 200, "1000 of 1200 potions sold in one sale (%d left)" % _count("potion", "hp_s"))
	check(int(Game.profile.gold) == unit * 1000, "gold is 1000 × the bottle's price (%d)" % int(Game.profile.gold))
	check(signals[0] == 1, "one bag refresh for the whole sale (%d)" % signals[0])
	Game.sell_item(0, 200)
	check(Game.profile.inv.is_empty() and int(Game.profile.gold) == unit * 1200, "selling the rest empties the slot")
	# Many stacks and pieces in one call: whole stacks.
	Game.add_item(ItemData.potion("mp_s", 50))
	Game.add_item(ItemData.jewel("purple", 30))
	var want := ItemData.sell_price(Game.profile.inv[0]) + ItemData.sell_price(Game.profile.inv[1])
	var before := int(Game.profile.gold)
	var r := Game.sell_many([0, 1, 1, 7])
	check(int(r.count) == 2 and int(r.gold) == want and int(Game.profile.gold) == before + want and Game.profile.inv.is_empty(), "sell_many sells whole stacks once each and ignores bad indices")


func _gear_multi_select() -> void:
	Game.profile.inv.clear()
	var plain0 := _gear(0, "a")
	var plain1 := _gear(1, "b")
	var plain2 := _gear(2, "c")
	var legend := _gear(3, "d")
	var enhanced := _gear(0, "e")
	enhanced["plus"] = 3
	var locked_piece := _gear(1, "f")
	ItemData.set_locked(locked_piece, true)
	var set_piece := _gear(1, "g")
	set_piece["set"] = "wolf"
	var star := _gear(0, "h")
	star["star_tier"] = StarGearData.TIERS[0]
	var dragon := DragonGearData.wings("warrior", RandomNumberGenerator.new())
	var wings := _gear(0, "i")
	wings["slot"] = "wings"
	var worn := _gear(0, "worn")
	Game.profile.equip["armor"] = worn
	for it in [plain0, plain1, plain2, legend, enhanced, locked_piece, set_piece, star, dragon, wings, ItemData.potion("hp_s", 5)]:
		Game.profile.inv.append(it)
	check(Game.bulk_sell_lock(plain0) == "" and Game.bulk_sell_lock(legend) == "", "plain gear can be picked")
	for it in [enhanced, locked_piece, set_piece, star, dragon, wings]:
		check(Game.bulk_sell_lock(it) != "", "never picked: %s (%s)" % [ItemData.name_of(it), Game.bulk_sell_lock(it)])
	check(_same(Game.bulk_sell_pick(0), [0]), "≤ ธรรมดา picks the plain common piece only")
	check(_same(Game.bulk_sell_pick(1), [0, 1]), "≤ ดี picks common and good")
	check(_same(Game.bulk_sell_pick(4), [0, 1, 2]), "quick picks stop at หายาก (no legendary)")
	var want := ItemData.sell_price(plain0) + ItemData.sell_price(plain1) + ItemData.sell_price(plain2)
	var before := int(Game.profile.gold)
	# Every index offered: the locked pieces stay, so does the worn piece (never in the bag).
	var r := Game.sell_many(range(Game.profile.inv.size()).filter(func(i): return Game.profile.inv[i].get("kind", "") == "equip"))
	check(int(r.count) == 4 and int(Game.profile.gold) == before + want + ItemData.sell_price(legend), "multi-select sells the four plain pieces (%d)" % int(r.count))
	for it in [enhanced, locked_piece, set_piece, star, dragon, wings]:
		check(Game.profile.inv.has(it), "kept: %s" % ItemData.name_of(it))
	check(Game.profile.equip.get("armor") == worn, "the worn piece is untouched")
	check(_count("potion", "hp_s") == 5, "the potions were not part of the gear sale")
	Game.profile.equip.erase("armor")


func _storage_moves() -> void:
	Game.profile.inv.clear()
	SharedStorage.items().clear()
	Game.add_item(ItemData.jewel("purple", 10))
	Game.add_item(ItemData.jewel("pink", 4))
	Game.add_item(ItemData.potion("hp_s", 9))
	Game.add_item(_gear(1, "store"))
	check(_same(Game.material_indices(), [0, 1]), "materials: the two jewel stacks")
	var r := Game.deposit_many(Game.material_indices())
	check(int(r.moved) == 2 and Game.profile.inv.size() == 2 and SharedStorage.size() == 2, "ฝากวัตถุดิบ moves both stacks")
	r = Game.deposit_many(range(Game.profile.inv.size()))
	check(int(r.moved) == 2 and Game.profile.inv.is_empty() and SharedStorage.size() == 4, "ฝากทั้งหมด empties the bag")
	var other := _gear(1, "mage")
	other["class"] = "mage"
	SharedStorage.items().append(other)
	Game.add_item(ItemData.jewel("purple", 5))
	r = Game.withdraw_all()
	var locked := Game.storage_lock(other) != ""
	check(int(r.moved) == (4 if locked else 5) and SharedStorage.size() == (1 if locked else 0) and locked, "เบิกทั้งหมด takes all but another class's gear (moved %d, left %d)" % [int(r.moved), SharedStorage.size()])
	check(_count("jewel", "purple") == 15, "a stack joins the bag's pile (15 purple)")
	SharedStorage.items().clear()


func _mount_many() -> void:
	var id := String(MountData.MOUNTS.keys()[0])
	Game.profile.inv.clear()
	Game.add_item(ItemData.jewel(MountData.mat_of(id), 40))
	Game.add_item(ItemData.jewel("chaos", 400))
	var mats0 := Game.mount_mats(id)
	var chaos0 := Game.jewel_count("chaos")
	var lv0 := Game.mount_level(id)
	check(Game.mount_max_tries(id) >= 2, "a mount with materials can take several tries")
	var r := Game.craft_mount_many(id, 50)
	check(int(r.to) - lv0 == int(r.ok) and int(r.tries) == int(r.ok) + int(r.fail), "levels gained = hits (%d tries, %d ok)" % [int(r.tries), int(r.ok)])
	# Each try cost exactly one tap: level L+1 costs L+1 materials.
	var spent := mats0 - Game.mount_mats(id)
	check(spent >= int(r.tries) and spent <= int(r.tries) * MountData.MAX_LEVEL, "materials spent fit the tries (%d)" % spent)
	check(chaos0 >= Game.jewel_count("chaos"), "chaos spent")
	check(int(r.to) == MountData.MAX_LEVEL or String(r.stopped) != "", "stops at the top or when it cannot pay")


func _picker() -> void:
	var host := Control.new()
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(host)
	QtyPicker.pick(host, "ขายยาเลือดเล็ก", 1000, func(n: int): return "ได้ %d" % (n * 5), "ขาย")
	await get_tree().process_frame
	var picker := host.get_node_or_null("QtyPicker") as QtyPicker
	check(picker != null, "the chooser opens")
	if picker == null:
		return
	var got := [-1]
	picker.closed.connect(func(c: int): got[0] = c)
	(picker.find_child("StepPlus100", true, false) as Button).pressed.emit()
	(picker.find_child("StepPlus10", true, false) as Button).pressed.emit()
	check(picker.count == 111, "+100 +10 from 1 is 111 (%d)" % picker.count)
	(picker.find_child("StepMinus1", true, false) as Button).pressed.emit()
	check(picker.count == 110, "−1 steps back (%d)" % picker.count)
	(picker.find_child("QtyAll", true, false) as Button).pressed.emit()
	check(picker.count == 1000 and (picker.find_child("StepPlus1", true, false) as Button).disabled, "ทั้งหมด picks the whole stack; + greys out")
	check((picker.find_child("QtyLine", true, false) as Label).text == "ได้ 5000", "the live line follows the count")
	(picker.find_child("QtyConfirm", true, false) as Button).pressed.emit()
	check(got[0] == 1000, "confirm returns the count (%d)" % got[0])
	await get_tree().process_frame
	host.queue_free()


## Selling a piece in the bag picks the tile shown right after it (the bag is shown sorted,
## GameMenu.bag_order), so "ขาย" can be tapped again for the next one.
func _sell_next() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	Game.profile.inv = []
	# Mixed pickup order: gear, a jewel, gear, a potion, gear.
	Game.profile.inv.append(ItemData.generate(30, &"warrior", rng, 0, "helm"))
	Game.add_item(ItemData.jewel("pink", 1))
	Game.profile.inv.append(ItemData.generate(31, &"warrior", rng, 0, "boots"))
	Game.add_item(ItemData.potion("hp_s", 3))
	Game.profile.inv.append(ItemData.generate(32, &"warrior", rng, 0, "armor"))
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"inventory")
	var order := GameMenu.bag_order(Game.profile.inv)
	# Pick the first gear tile shown, then sell it: the next shown tile is picked.
	var at := -1
	for k in order.size():
		if String(Game.profile.inv[order[k]].get("kind", "")) not in ["potion", "jewel"]:
			at = k
			break
	check(at >= 0 and at + 1 < order.size(), "a gear tile with another after it (%s)" % [order])
	if at < 0 or at + 1 >= order.size():
		menu.queue_free()
		return
	var next_item: Dictionary = Game.profile.inv[order[at + 1]]
	menu._selected_index = order[at]
	menu._sell_selected(1)
	check(menu._selected_index >= 0 and Game.profile.inv[menu._selected_index] == next_item, "after a sale the next tile shown is picked (%d)" % menu._selected_index)
	# The last tile: the one before it is picked.
	order = GameMenu.bag_order(Game.profile.inv)
	var before_last: Dictionary = Game.profile.inv[order[order.size() - 2]]
	menu._selected_index = order[order.size() - 1]
	menu._sell_selected(int(Game.profile.inv[order[order.size() - 1]].get("count", 1)))
	check(menu._selected_index >= 0 and Game.profile.inv[menu._selected_index] == before_last, "selling the last tile picks the one before it")
	menu.close_menu()
	menu.queue_free()
