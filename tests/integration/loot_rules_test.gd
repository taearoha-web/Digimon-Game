extends Node3D
## "เก็บ/ขายอัตโนมัติ" (LootRules, LootRulesView): every kind of item falls under a rule of
## its own; KEEP / SELL / LEAVE do what they say to a real drop in a real zone; the limits
## (level, better than worn, slot) hold; the bag's sale sells exactly what it shows; and the
## screen's buttons set the rules, asking first about precious things.
## godot --headless --path . res://tests/integration/loot_rules_test.tscn
var checks := 0
var failures := 0
var rng := RandomNumberGenerator.new()


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	await get_tree().process_frame
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	rng.seed = 11
	for cls in ClassData.IDS:
		Game.new_profile(StringName(cls), "Rules QA", FaceKit.default_look())
		_keys(String(cls))
	Game.new_profile(&"warrior", "Rules QA", FaceKit.default_look())
	Game.profile.level = 40
	Game.profile.party = []
	_colours()
	_limits()
	_bag()
	await _drops()
	await _screen()
	print("LOOT RULES: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures else 0)


## Every item of the game has a rule the screen shows, and each rule sells or leaves it.
func _keys(cls: String) -> void:
	var shown := {}
	for tab in LootRules.TABS:
		for key in LootRules.keys(String(tab[0])):
			check(not shown.has(key), "%s: %s has one row" % [cls, key])
			shown[key] = true
	var all: Array[Dictionary] = []
	for id in ItemData.POTIONS:
		all.append(ItemData.potion(String(id), 1))
	for id in ItemData.JEWELS:
		all.append(ItemData.jewel(String(id)))
	for id in ClassData.IDS:
		for slot in ItemData.SLOTS:
			for r in 5:
				all.append(ItemData.generate(50, StringName(id), rng, r, slot))
			for tier in LootRules.STAR_TIERS:
				for grade in [3, 4]:
					all.append(StarProgression.item(StringName(id), tier, slot, rng, grade))
			all.append(DivineGearData.item(StringName(id), slot, rng))
			all.append(SetGearData.item(String(id), slot))
			all.append(Star350Gear.item(String(id), slot))
			all.append(Star500Gear.item(String(id), slot))
			all.append(ChaturGear.item(String(id), slot))
		for grade in 5:
			all.append(ItemData.wings(rng, String(id), grade))
		for grade in [3, 4]:
			all.append(StarWingData.item(String(id), rng, grade))
		all.append(DragonGearData.weapon(StringName(id), rng))
		all.append(DragonGearData.wings(StringName(id), rng))
		all.append(Star500Gear.item(String(id), "wings"))
		all.append(ChaturGear.item(String(id), "wings"))
		for stage in SkillBook.stages(String(id)):
			all.append(SkillBook.item(String(stage.id)))
	var lost := {}
	for item in all:
		if item.is_empty():
			continue
		var key := LootRules.key_of(item)
		if not shown.has(key):
			lost[key] = ItemData.name_of(item)
	check(lost.is_empty(), "%s: every item has its row on the screen (%s)" % [cls, lost])
	# The samples of the rows fall under the rows they stand for.
	for tab in LootRules.TABS:
		for row in LootRules.rows(String(tab[0])):
			if row.has("key") and not bool(row.get("slot", false)) and String(row.key) != "book_read":
				check(LootRules.key_of(row.item) == String(row.key), "%s: the row %s shows an item of its own kind (%s)" % [cls, row.key, LootRules.key_of(row.item)])
	if cls != "warrior":
		return
	for item in all:
		if item.is_empty():
			continue
		check(LootRules.rule(item) == LootRules.KEEP, "a new hero keeps everything (%s)" % ItemData.name_of(item))
	LootRules.set_spares_better(false)
	for key in shown:
		LootRules.set_value(key, LootRules.LEAVE)
	var kept := all.filter(func(i): return not i.is_empty() and LootRules.takes(i))
	check(kept.is_empty(), "every row set to ไม่เก็บ: nothing drops (%d left)" % kept.size())
	for key in shown:
		if not String(key).begins_with("s_"):
			LootRules.set_value(key, LootRules.SELL)
		else:
			LootRules.set_value(key, LootRules.KEEP)
	for item in all:
		if not item.is_empty():
			check(LootRules.pickup_sale(item) == ItemData.sell_price(item), "every row set to ขาย: %s sells for its price" % ItemData.name_of(item))
	LootRules.recommend()
	check(LootRules.value("g0") == LootRules.SELL and LootRules.value("g2_x") == LootRules.SELL and LootRules.value("g2") == LootRules.KEEP and LootRules.value("w100") == LootRules.KEEP and LootRules.value("p_hp_s") == LootRules.SELL, "แนะนำ sells plain gear and small potions only")
	LootRules.reset()
	check(not Game.profile.flags.keys().any(func(k): return String(k).begins_with(LootRules.FLAG)), "เก็บทุกอย่าง clears every rule")
	check(ItemLook.icon(ItemData.potion("hp_s", 1)) != null, "icons load")


## Star gear and wings have a rule for each grade; a choice from before the grades counts
## for both; keep_from(4) leaves only เทพนิยาย.
func _colours() -> void:
	LootRules.set_spares_better(false)
	for tier in LootRules.STAR_TIERS:
		var purple := StarProgression.item(&"warrior", tier, "ring", rng, 3)
		var red := StarProgression.item(&"warrior", tier, "ring", rng, 4)
		LootRules.set_value("st%d" % tier, LootRules.SELL)
		check(LootRules.rule(purple) == LootRules.SELL and LootRules.rule(red) == LootRules.KEEP, "★%d: purple is sold, red is kept" % tier)
		LootRules.set_value("st%dr" % tier, LootRules.LEAVE)
		LootRules.set_value("st%d" % tier, LootRules.KEEP)
		check(LootRules.rule(purple) == LootRules.KEEP and LootRules.rule(red) == LootRules.LEAVE, "★%d: and the other way round" % tier)
	LootRules.reset()
	LootRules.set_spares_better(false)
	# A save from before the colours: its one choice for the tier.
	Game.profile.flags["lr_st100_x"] = LootRules.SELL
	Game.profile.flags["lr_w100"] = LootRules.LEAVE
	check(LootRules.value("st100_x") == LootRules.SELL and LootRules.value("st100r_x") == LootRules.SELL and LootRules.value("st100r") == LootRules.KEEP, "an old choice counts for both grades, in its own column")
	check(["w100b", "w100g", "w100p"].all(func(k): return LootRules.value(k) == LootRules.LEAVE) and LootRules.value("w100r") == LootRules.LEAVE, "for wings too")
	LootRules.set_value("st100_x", LootRules.KEEP)
	check(LootRules.value("st100r_x") == LootRules.SELL, "changing one grade leaves the other as it was")
	LootRules.reset()
	LootRules.set_value("p_hp_s", LootRules.SELL)
	LootRules.set_level_limit(30)
	LootRules.set_spares_better(false)
	var pieces: Array[Dictionary] = []
	for cls in ["warrior", "mage"]:
		for slot in ItemData.SLOTS:
			for grade in 5:
				pieces.append(ItemData.generate(60, StringName(cls), rng, grade, slot))
			for tier in LootRules.STAR_TIERS:
				for grade in [3, 4]:
					pieces.append(StarProgression.item(StringName(cls), tier, slot, rng, grade))
			pieces.append_array([DivineGearData.item(StringName(cls), slot, rng), SetGearData.item(cls, slot), Star350Gear.item(cls, slot), Star500Gear.item(cls, slot), ChaturGear.item(cls, slot)])
		for grade in 5:
			pieces.append(ItemData.wings(rng, cls, grade))
		pieces.append_array([StarWingData.item(cls, rng, 3), StarWingData.item(cls, rng, 4), DragonGearData.weapon(StringName(cls), rng), DragonGearData.wings(StringName(cls), rng), Star500Gear.item(cls, "wings"), ChaturGear.item(cls, "wings")])
	check(int(LootRules.kept_from().from) == 0, "a new hero keeps from the lowest grade")
	for below in [LootRules.LEAVE, LootRules.SELL]:
		for from in 5:
			LootRules.keep_from(from, below)
			var wrong: Array[String] = []
			for piece in pieces:
				if LootRules.rule(piece) != (LootRules.KEEP if int(piece.rarity) >= from else below):
					wrong.append("%s (%d)" % [ItemData.name_of(piece), int(piece.rarity)])
			check(wrong.is_empty(), "เก็บตั้งแต่ระดับ%s: that grade up is kept, the rest not (%s)" % [ItemData.RARITY_NAMES[from], wrong])
			var now := LootRules.kept_from()
			check(int(now.from) == from and (from == 0 or int(now.below) == below), "and the bar reads it back (%s)" % now)
	LootRules.set_value("st100", LootRules.KEEP)
	check(int(LootRules.kept_from().from) == -1, "a row set by hand: no grade is lit")
	LootRules.keep_from(4)
	check(LootRules.value("p_hp_s") == LootRules.SELL and LootRules.value("p_hp_m") == LootRules.KEEP and LootRules.value("j_purple") == LootRules.KEEP, "and leaves potions and jewels as chosen")
	var purple_locked := StarProgression.item(&"warrior", 150, "ring", rng, 3)
	ItemData.set_locked(purple_locked, true)
	check(LootRules.rule(purple_locked) == LootRules.KEEP, "a locked purple piece stays")
	LootRules.reset()


func _limits() -> void:
	var weak := ItemData.generate(5, &"warrior", rng, 0, "weapon")
	var strong := ItemData.generate(40, &"warrior", rng, 0, "weapon")
	LootRules.set_value("g0", LootRules.SELL)
	Game.profile.equip.erase("weapon")
	check(LootRules.rule(weak) == LootRules.KEEP, "an empty slot: the first piece is kept")
	Game.profile.equip["weapon"] = ItemData.generate(20, &"warrior", rng, 1, "weapon")
	check(LootRules.is_better(strong) and not LootRules.is_better(weak), "a piece is weighed against the one worn")
	check(LootRules.rule(weak) == LootRules.SELL and LootRules.rule(strong) == LootRules.KEEP, "only what is no better is sold")
	LootRules.set_spares_better(false)
	check(LootRules.rule(strong) == LootRules.SELL, "with that switched off it is sold too")
	LootRules.set_level_limit(30)
	check(LootRules.rule(strong) == LootRules.KEEP and LootRules.rule(weak) == LootRules.SELL, "ต่ำกว่า Lv.30 keeps a Lv.40 piece")
	LootRules.set_level_limit(0)
	LootRules.set_value("s_weapon", LootRules.LEAVE)
	check(LootRules.rule(strong) == LootRules.LEAVE and LootRules.rule(ItemData.generate(5, &"warrior", rng, 0, "ring")) == LootRules.SELL, "the slot's rule comes before the grade's")
	LootRules.set_value("s_weapon", LootRules.KEEP)
	var locked := strong.duplicate(true)
	ItemData.set_locked(locked, true)
	var forged := strong.duplicate(true)
	forged["plus"] = 3
	var bag := []
	for i in 200:
		bag.append(ItemData.generate(1 + i % 60, &"warrior", rng, 0))
	Game.profile.inv = bag
	LootRules.set_spares_better(true)
	var began := Time.get_ticks_usec()
	LootRules.bag_sale()
	var took := Time.get_ticks_usec() - began
	print("a bag of 200 pieces weighed in %d us" % took)
	check(took < 250000, "weighing a bag of 200 stays quick (%d us)" % took)
	check(LootRules.rule(locked) == LootRules.KEEP and LootRules.rule(forged) == LootRules.KEEP, "a locked or enhanced piece is never sold")
	LootRules.reset()


func _bag() -> void:
	Game.profile.inv = [ItemData.potion("hp_s", 7), ItemData.jewel("purple"), ItemData.wings(rng, "archer", 3), ItemData.generate(5, &"warrior", rng, 0, "ring")]
	(Game.profile.inv[1] as Dictionary)["count"] = 12
	LootRules.set_value("p_hp_s", LootRules.SELL)
	LootRules.set_value("j_purple", LootRules.SELL)
	LootRules.set_value("w100p_x", LootRules.SELL)
	var expect := 0
	for i in 3:
		expect += ItemData.sell_price(Game.profile.inv[i])
	var gold := int(Game.profile.gold)
	check(LootRules.bag_sale() == [0, 1, 2], "potions, jewels and wings can be sold from the bag by their rules (%s)" % [LootRules.bag_sale()])
	var result := LootRules.sell_bag()
	check(int(result.count) == 3 and int(result.gold) == expect and int(Game.profile.gold) == gold + expect, "for the full price of the stacks")
	check(Game.profile.inv.size() == 1 and String(Game.profile.inv[0].kind) == "equip", "the rest stays")
	LootRules.reset()


## Real drops in a real zone.
func _drops() -> void:
	var zone := Zone.new()
	zone.zone_id = &"meadow"
	add_child(zone)
	await get_tree().process_frame
	zone.hero.set_physics_process(false)
	for node in get_tree().get_nodes_in_group("mobs"):
		(node as Node).queue_free()
	await get_tree().process_frame
	var said: Array = []
	var hear := func(text: String, _kind: StringName): said.append(text)
	Game.toast.connect(hear)
	Game.profile.inv = []
	var at := zone.hero.global_position + Vector3(1, 0, 0)
	var pair := ItemData.wings(rng, "warrior", 3)
	LootRules.set_value("w100p", LootRules.LEAVE)
	zone._spawn_loot(pair, 0, at)
	zone._tell_drop(pair, "ปีกเทพตก")
	check(_lying(zone) == 0 and said.is_empty(), "wings set to ไม่เก็บ never fall, and nothing says they did")
	LootRules.set_value("w100p", LootRules.KEEP)
	zone._spawn_loot(pair, 0, at)
	zone._tell_drop(pair, "ปีกเทพตก")
	check(_lying(zone) == 1 and said.has("ปีกเทพตก"), "set to เก็บ they do")
	await _settle(zone)
	check(Game.profile.inv.size() == 1, "and end up in the bag")
	LootRules.set_value("w100p", LootRules.SELL)
	LootRules.set_spares_better(false)
	var gold := int(Game.profile.gold)
	zone._spawn_loot(pair.duplicate(true), 0, at)
	await _settle(zone)
	check(Game.profile.inv.size() == 1 and int(Game.profile.gold) == gold + ItemData.sell_price(pair), "set to ขาย they turn into coins at once")
	# A full bag does not stop what is sold on the spot.
	while Game.inventory_free() > 0:
		Game.profile.inv.append(ItemData.generate(5, &"warrior", rng, 0, "ring"))
	gold = int(Game.profile.gold)
	zone._spawn_loot(pair.duplicate(true), 0, at)
	await _settle(zone)
	check(int(Game.profile.gold) == gold + ItemData.sell_price(pair), "with a full bag too")
	gold = int(Game.profile.gold)
	zone._spawn_loot({}, 25, at)
	await _settle(zone)
	check(int(Game.profile.gold) == gold + 25, "coins are always taken")
	Game.toast.disconnect(hear)
	zone.queue_free()
	Game.profile.inv = []
	LootRules.reset()
	await get_tree().process_frame


func _lying(zone: Zone) -> int:
	var n := 0
	for node in get_tree().get_nodes_in_group("loot"):
		if zone.is_ancestor_of(node) and not node.is_queued_for_deletion():
			n += 1
	return n


func _settle(zone: Zone) -> void:
	var until := Time.get_ticks_msec() + 6000
	while _lying(zone) > 0 and Time.get_ticks_msec() < until:
		await get_tree().process_frame


func _screen() -> void:
	var view := LootRulesView.new()
	add_child(view)
	await get_tree().process_frame
	for tab in LootRules.TABS:
		view.open_tab(String(tab[0]))
		await get_tree().process_frame
		for key in LootRules.keys(String(tab[0])):
			var seg := view.find_child("Seg_" + key, true, false)
			check(seg != null and seg.get_child_count() == 3, "%s has its three buttons" % key)
	view.open_tab("wings")
	await get_tree().process_frame
	(view.find_child("Seg_w100_x", true, false).get_node("Leave") as Button).pressed.emit()
	await _answer(true)
	check(LootRules.value("w100_x") == LootRules.LEAVE and LootRules.value("w100") == LootRules.KEEP, "a press on ไม่เก็บ sets that row alone")
	(view.find_child("Seg_w_chatur", true, false).get_node("Sell") as Button).pressed.emit()
	await _answer(false)
	check(LootRules.value("w_chatur") == LootRules.KEEP, "a precious pair asks first, and ยกเลิก keeps it")
	(view.find_child("Seg_w_chatur", true, false).get_node("Sell") as Button).pressed.emit()
	await _answer(true)
	check(LootRules.value("w_chatur") == LootRules.SELL, "and a yes sets it")
	(view.find_child("WholeOwn", true, false).get_child(0) as Button).pressed.emit()
	await get_tree().process_frame
	check(LootRules.keys("wings").all(func(k): return LootRules.value(k) == (LootRules.LEAVE if k == "w100_x" else LootRules.KEEP)), "ทั้งหน้านี้ sets the hero's own column at once")
	var bar := view.find_child("Grades", true, false) as Control
	check(bar.visible, "the grade bar stands over the wings")
	(bar.find_child("Grade4", true, false) as Button).pressed.emit()
	await _answer(false)
	check(LootRules.value("g3") == LootRules.KEEP, "เทพนิยายเท่านั้น asks first")
	(bar.find_child("Grade4", true, false) as Button).pressed.emit()
	await _answer(true)
	check(LootRules.value("g3") == LootRules.SELL and LootRules.value("g4_x") == LootRules.KEEP and LootRules.value("st200_x") == LootRules.SELL and LootRules.value("st200r") == LootRules.KEEP and LootRules.value("s500") == LootRules.KEEP, "and a yes sets gear, star gear and wings")
	(bar.find_child("Below%d" % LootRules.LEAVE, true, false) as Button).pressed.emit()
	await _answer(true)
	check(LootRules.kept_from() == {"from": 4, "below": LootRules.LEAVE}, "ต่ำกว่านั้น ไม่เก็บ changes what becomes of the rest")
	(bar.find_child("Grade0", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	check(int(LootRules.kept_from().from) == 0, "ธรรมดา keeps every grade")
	view.open_tab("potion")
	check(not bar.visible, "no grade bar over potions")
	view.open_tab("wings")
	LootRules.set_value("w100_x", LootRules.LEAVE)
	(view.find_child("KeepAll", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	check(LootRules.value("w100_x") == LootRules.KEEP, "เก็บทุกอย่าง puts it all back")
	var up := view.find_child("LevelUp", true, false) as Button
	up.pressed.emit()
	up.pressed.emit()
	check(LootRules.level_limit() == 20 and (view.find_child("LevelLimit", true, false) as Label).text == "ต่ำกว่า Lv.20", "the level limit steps")
	Game.profile.inv = [ItemData.potion("hp_s", 3)]
	LootRules.set_value("p_hp_s", LootRules.SELL)
	view.open_tab("potion")
	var sell := view.find_child("SellBag", true, false) as Button
	check(not sell.disabled and sell.text.contains("1 ชิ้น"), "the foot counts what the rules pick in the bag")
	sell.pressed.emit()
	await _answer(true)
	check(Game.profile.inv.is_empty() and sell.disabled, "and sells it after a yes")
	view.queue_free()


## Answers the dialog that is open (none open: nothing to do).
func _answer(yes: bool) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	for node in get_tree().root.find_children("*", "Control", true, false):
		if node is ModalDialog:
			var screen := get_viewport().get_visible_rect()
			check((node as Control).get_global_rect().is_equal_approx(screen), "the question covers the screen, not a row of the list (%s)" % (node as Control).get_global_rect())
			var buttons := (node as Node).find_children("*", "Button", true, false)
			for b in buttons:
				check(screen.encloses((b as Control).get_global_rect()), "its %s button is on the screen" % (b as Button).text)
			for b in buttons:
				var cancel := (b as Button).text == "ยกเลิก"
				if cancel != yes and (b as Button).text != "":
					(b as Button).pressed.emit()
					break
			break
	for i in 4:
		await get_tree().process_frame
