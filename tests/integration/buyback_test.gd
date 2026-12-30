extends Node3D
## "ซื้อคืน" (Buyback, BuybackView): every way of selling to the shop leaves its sale on the
## hero's list with the coins it brought; buying back gives the very same item for exactly
## those coins, once; nothing is gained by selling and buying back; the list keeps the last
## sales and the good ones; a full bag or too few coins change nothing; the list survives a
## save, and a damaged one loses only what is damaged; the shop, the bag and the loot rules
## all lead to it, and its rows stay put while more is sold.
## godot --headless --path . res://tests/integration/buyback_test.tscn
var checks := 0
var failures := 0
var rng := RandomNumberGenerator.new()


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	rng.seed = 21
	_hero()
	_paths()
	_never()
	_same_again()
	_no_gain()
	_kept()
	_room()
	await _drops()
	_saves()
	_damaged()
	await _view()
	await _shop()
	await _bag()
	_texts()
	print("BUYBACK: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures else 0)


func _hero(gold := 100000) -> void:
	Game.new_profile(&"warrior", "Buyback QA", FaceKit.default_look())
	Game.profile.level = 60
	# (The achievements of a first legendary and mythic pay coins: taken before anything is counted.)
	for rarity in [3, 4]:
		Game.add_item(_gear(rarity))
	Game.profile.gold = gold
	Game.profile.inv = []


## (No piece of an ordinary set: those are never sold many at once.)
func _gear(rarity := 2, plus := 0, cls: StringName = &"warrior", slot := "weapon") -> Dictionary:
	var item := ItemData.generate(40, cls, rng, rarity, slot)
	item["plus"] = plus
	item["set"] = ""
	return item


## An item written out with its types, so 5 and 5.0 differ.
func _exact(item: Variant) -> String:
	return var_to_str(item)


# --- Selling ------------------------------------------------------------------------------

## One item, a count, a whole stack, many at once, the bag by the rules: what is noted.
func _paths() -> void:
	check(Buyback.entries().is_empty() and Game.profile[Buyback.KEY] is Array, "a new hero has an empty list")
	var sword := _gear(3, 7)
	var was := _exact(sword)
	Game.profile.inv = [sword, ItemData.jewel("purple", 12), ItemData.potion("hp_s", 5), SkillBook.item(String(SkillBook.stages("mage")[1].id), 2), ItemData.wings(rng, "warrior", 3)]
	var price := ItemData.sell_price(sword)
	var gold := int(Game.profile.gold)
	Game.sell_item(0)
	var top: Dictionary = Buyback.entries()[0]
	check(Buyback.entries().size() == 1 and int(top.gold) == price and int(Game.profile.gold) == gold + price, "one item sold: on the list with its coins")
	check(_exact(top.item) == was, "exactly as it was (+7 and all its lines)")
	check(absi(int(top.at) - int(WorldPresence.clock())) <= 5, "and when")
	sword["plus"] = 0
	check(int(top.item.plus) == 7, "the note is a copy, not the item itself")
	# Part of a stack: the count sold, for its coins.
	gold = int(Game.profile.gold)
	Game.sell_item(0, 5)
	top = Buyback.entries()[0]
	check(int(top.item.count) == 5 and String(top.item.id) == "purple" and int(top.gold) == 5 * ItemData.unit_sell_price(top.item) and int(Game.profile.gold) == gold + int(top.gold), "a count of a stack: that count")
	check(int(Game.profile.inv[0].count) == 7, "the rest of the stack stays")
	# More than there is: the stack and no more coins than it is worth.
	gold = int(Game.profile.gold)
	Game.sell_item(1, 99)
	top = Buyback.entries()[0]
	check(int(top.item.count) == 5 and int(Game.profile.gold) == gold + 5 * ItemData.unit_sell_price(ItemData.potion("hp_s")), "never more than the stack holds is paid or noted")
	Game.sell_item(1, 2)
	check(SkillBook.is_item(Buyback.entries()[0].item) and int(Buyback.entries()[0].item.count) == 2, "skill books")
	Game.sell_item(1)
	check(String(Buyback.entries()[0].item.slot) == "wings", "wings")
	check(Buyback.entries().size() == 5, "one sale, one entry")
	# Many at once.
	_hero()
	var junk := _gear(0)
	var fine := _gear(2)
	var stack := ItemData.potion("mp_s", 40)
	Game.profile.inv = [junk, stack, _gear(4, 5), fine]
	gold = int(Game.profile.gold)
	var result := Game.sell_many([0, 1, 2, 3])
	check(int(result.count) == 3 and Buyback.entries().size() == 3, "ขายหลายชิ้น: one entry each, none for what stayed (%d)" % Buyback.entries().size())
	check(_sum() == int(result.gold) and int(Game.profile.gold) == gold + _sum(), "together exactly what was paid")
	check(_exact(Buyback.entries()[0].item) == _exact(fine), "the best of them on top")
	for item in [junk, stack, fine]:
		var found: Array = Buyback.entries().filter(func(e): return _exact(e.item) == _exact(item))
		check(found.size() == 1 and int(found[0].gold) == ItemData.sell_price(item), "%s for its own price" % ItemData.name_of(item))
	# The bag by the rules.
	_hero()
	Game.profile.inv = [ItemData.potion("hp_s", 7), _gear(1), ItemData.jewel("pink", 3)]
	LootRules.set_value("p_hp_s", LootRules.SELL)
	LootRules.set_value("j_pink", LootRules.SELL)
	gold = int(Game.profile.gold)
	result = LootRules.sell_bag()
	check(int(result.count) == 2 and Buyback.entries().size() == 2 and _sum() == int(result.gold) and int(Game.profile.gold) == gold + _sum(), "ขายของในกระเป๋าตามกฎ: each with its price")
	LootRules.reset()


func _sum() -> int:
	return Buyback.entries().reduce(func(n, e): return n + int(e.gold), 0)


## What no shop takes leaves nothing, and what another player bought is theirs.
func _never() -> void:
	_hero()
	var locked := _gear(1)
	ItemData.set_locked(locked, true)
	Game.profile.inv = [locked, RewardShop.costume_item("sakura"), LegendWings.item(2973, 1)]
	var gold := int(Game.profile.gold)
	for i in 3:
		Game.sell_item(i)
	Game.sell_many([0, 1, 2])
	check(Buyback.entries().is_empty() and int(Game.profile.gold) == gold and Game.profile.inv.size() == 3, "a locked item, a costume and the guild wings are not sold and not noted")
	Game.sell_item(-1)
	Game.sell_item(99)
	check(Buyback.entries().is_empty(), "nor is a slot that is not there")
	Game.profile.inv = [_gear(2), _gear(2)]
	check(StallStock.sell(0) and Buyback.entries().is_empty(), "a sale to a world player's stall is not the shop's")


# --- Buying back --------------------------------------------------------------------------

## Every kind of thing the shop takes comes back as it was, for what it brought.
func _same_again() -> void:
	_hero()
	var all: Array = [_gear(0), _gear(4, 15), _gear(3, 0, &"mage"), _gear(2, 0, &"warrior", "ring"), ItemData.wings(rng, "archer", 4), StarWingData.item("warrior", rng, 3),
		StarProgression.item(&"warrior", 100, "armor", rng, 3), DivineGearData.item(&"warrior", "weapon", rng), SetGearData.item("warrior", "helm"), Star350Gear.item("warrior", "boots"),
		Star500Gear.item("warrior", "weapon"), ChaturGear.item("warrior", "armor"), DragonGearData.weapon(&"warrior", rng), DragonGearData.wings(&"warrior", rng)]
	for id in ItemData.POTIONS:
		all.append(ItemData.potion(String(id), 3))
	for id in ItemData.JEWELS:
		all.append(ItemData.jewel(String(id), 4))
	for stage in SkillBook.stages("mage").slice(0, 2):
		all.append(SkillBook.item(String(stage.id), 2))
	var checked := 0
	for item in all:
		if item.is_empty() or ItemData.sell_price(item) <= 0:
			continue
		checked += 1
		Game.profile.inv = [item]
		Game.profile.gold = 0
		var was := _exact(item)
		var what := ItemData.name_of(item)
		Game.sell_item(0, int(item.get("count", 1)))
		var got := int(Game.profile.gold)
		var sale: Dictionary = Buyback.entries()[0]
		check(got == int(sale.gold) and got > 0 and Game.profile.inv.is_empty(), "%s: sold" % what)
		check(Buyback.valid_entry(sale) and Buyback.valid_entry(JSON.parse_string(JSON.stringify(sale))), "%s: its entry may be saved" % what)
		var size := Buyback.entries().size()
		check(Buyback.buy(sale) == "", "%s: bought back with the coins of the sale alone" % what)
		check(Game.profile.inv.size() == 1 and _exact(Game.profile.inv[0]) == was, "%s: the very same" % what)
		check(int(Game.profile.gold) == 0 and Buyback.entries().size() == size - 1, "%s: every coin given back, the entry gone" % what)
	check(checked >= 60, "all kinds were tried (%d)" % checked)


## Selling and buying back, however often and in whatever pieces, gains nothing.
func _no_gain() -> void:
	_hero(500)
	Game.profile.inv = [ItemData.jewel("purple", 10)]
	for n in [1, 3, 6]:
		Game.sell_item(0, n)
	check(Game.profile.inv.is_empty() and Buyback.entries().size() == 3, "a stack sold in three parts")
	for e in Buyback.entries().duplicate():
		Buyback.buy(e)
	check(int(Game.profile.gold) == 500 and Game.profile.inv.size() == 1 and int(Game.profile.inv[0].count) == 10, "is one stack of ten again, for the same coins")
	# The same sale twice: a double tap, or a row still on the screen.
	Game.profile.inv = [_gear(3)]
	Game.sell_item(0)
	var sale: Dictionary = Buyback.entries()[0]
	check(Buyback.buy(sale) == "", "bought back")
	var gold := int(Game.profile.gold)
	check(Buyback.buy(sale) == "gone" and Buyback.problem(sale) == "gone" and Game.profile.inv.size() == 1 and int(Game.profile.gold) == gold, "a second press does nothing")
	check(Buyback.buy(sale.duplicate(true)) == "gone", "nor does a copy of the entry")
	# Two alike are two sales.
	_hero()
	for i in 2:
		Game.profile.inv = [ItemData.potion("hp_s", 1)]
		Game.sell_item(0)
	Buyback.buy(Buyback.entries()[1])
	check(Buyback.entries().size() == 1 and int(Game.profile.inv[0].count) == 1, "two alike sales are two entries, each bought once")
	# Onto a locked stack: it joins it, and the lock still holds.
	_hero()
	Game.profile.inv = [ItemData.jewel("chaos", 5)]
	Game.sell_item(0, 2)
	ItemData.set_locked(Game.profile.inv[0], true)
	Buyback.buy(Buyback.entries()[0])
	gold = int(Game.profile.gold)
	Game.sell_item(0, 5)
	check(Game.profile.inv.size() == 1 and int(Game.profile.inv[0].count) == 5 and ItemData.is_locked(Game.profile.inv[0]) and int(Game.profile.gold) == gold, "a stack joins the locked one and is locked with it")
	# It counts for no quest: it was the hero's already.
	_hero()
	Game.profile.inv = [_gear(1)]
	Game.sell_item(0)
	var quests := JSON.stringify(Game.daily()) + JSON.stringify(Game.profile.get(DailyPass.KEY, {}))
	Buyback.buy(Buyback.entries()[0])
	check(JSON.stringify(Game.daily()) + JSON.stringify(Game.profile.get(DailyPass.KEY, {})) == quests, "buying back moves no daily quest")


## The list's size: the ten last sales always, then the good ones.
func _kept() -> void:
	_hero()
	var good := _gear(4, 9)
	var plain := _gear(3)
	Game.profile.inv = [good, plain]
	Game.sell_item(0)
	Game.sell_item(0)
	for i in 200:
		Game.profile.inv = [ItemData.potion("hp_s", 1 + i % 3)]
		Game.sell_item(0, 3)
	var list := Buyback.entries()
	check(list.size() == Buyback.MAX, "never more than %d (%d)" % [Buyback.MAX, list.size()])
	check(list.any(func(e): return _exact(e.item) == _exact(good)) and list.any(func(e): return _exact(e.item) == _exact(plain)), "two hundred junk sales do not push the good ones out")
	# The ten last, whatever they are worth: from the 190th on, in the order of the sales.
	for k in Buyback.KEEP_NEWEST:
		check(int(list[k].item.count) == 1 + (199 - k) % 3, "sale %d from the end is still there" % (k + 1))
	# Of the older ones the least worth goes first: grade, then coins, then age.
	_hero()
	var made := func(rarity: int, gold: int, at: int) -> Dictionary: return {"item": _gear(rarity), "gold": gold, "at": at}
	var newest: Array = range(10).map(func(k): return made.call(0, 1, 100 - k))
	var older: Array = []
	for k in 21:
		older.append(made.call(2, 50, 50 - k))
	older[4] = made.call(1, 90000, 46)
	Game.profile[Buyback.KEY] = newest + older
	Buyback._trim(Game.profile[Buyback.KEY])
	check(Buyback.entries().size() == 30 and not Buyback.entries().any(func(e): return int(e.gold) == 90000), "a lower grade goes before a higher one, whatever it cost")
	Game.profile[Buyback.KEY] = newest + older
	older[4] = made.call(2, 49, 46)
	Game.profile[Buyback.KEY] = newest + older
	Buyback._trim(Game.profile[Buyback.KEY])
	check(not Buyback.entries().any(func(e): return int(e.gold) == 49), "of one grade the cheapest")
	older[4] = made.call(2, 50, 46)
	Game.profile[Buyback.KEY] = newest + older
	Buyback._trim(Game.profile[Buyback.KEY])
	check(not Buyback.entries().any(func(e): return int(e.at) == 30) and Buyback.entries().any(func(e): return int(e.at) == 31), "of equals the oldest")
	# More at once than fit: the best of them stay.
	_hero()
	for i in 45:
		Game.profile.inv.append(_gear(0))
	Game.profile.inv.insert(20, _gear(2))
	Game.profile.bag_slots = 100
	Game.sell_many(range(46))
	check(Buyback.entries().size() == 30 and int(Buyback.entries()[0].item.rarity) == 2, "46 at once: the best of them is kept, on top")
	# The order of the view.
	var best := Buyback.shown(true)
	check(best.size() == 30 and range(29).all(func(k): return not Buyback.worth_more(best[k + 1], best[k])), "ของดีก่อน: the best first")
	check(Buyback.shown(false) == Buyback.entries() and not is_same(Buyback.shown(false), Buyback.entries()), "ล่าสุดก่อน: as noted, in a list of its own")
	check(Buyback.grade_of(ItemData.jewel("purple", 999)) == 0 and Buyback.grade_of(ItemData.jewel("chatur_core")) == 4 and Buyback.grade_of(ItemData.jewel("wk0_3")) == 3, "a stack's grade is that of one of it")


## No room, or not the coins: nothing changes.
func _room() -> void:
	_hero()
	Game.profile.inv = [_gear(3), ItemData.jewel("purple", 5)]
	Game.sell_item(0)
	Game.sell_item(0, 2)
	var gear_sale: Dictionary = Buyback.entries()[1]
	var stack_sale: Dictionary = Buyback.entries()[0]
	while Game.inventory_free() > 0:
		Game.profile.inv.append(_gear(0))
	var before := _state()
	check(Buyback.problem(gear_sale) == "bag" and Buyback.buy(gear_sale) == "bag" and _state() == before, "a full bag: nothing is paid and nothing is lost")
	check(Buyback.buy(stack_sale) == "" and int(Game.profile.inv[0].count) == 5 and Game.inventory_free() == 0, "a stack still joins its pile")
	Game.profile.inv.pop_back()
	Game.profile.gold = int(gear_sale.gold) - 1
	before = _state()
	check(Buyback.buy(gear_sale) == "gold" and _state() == before, "one coin short: nothing happens")
	Game.profile.gold = int(gear_sale.gold)
	check(Buyback.buy(gear_sale) == "" and int(Game.profile.gold) == 0, "with exactly the coins it is bought")


func _state() -> String:
	return var_to_str([Game.profile.inv, Game.profile.gold, Buyback.entries()])


## Drops sold as they are picked up, in a real zone.
func _drops() -> void:
	_hero()
	var zone := Zone.new()
	zone.zone_id = &"meadow"
	add_child(zone)
	await get_tree().process_frame
	zone.hero.set_physics_process(false)
	for node in get_tree().get_nodes_in_group("mobs"):
		(node as Node).queue_free()
	await get_tree().process_frame
	var at := zone.hero.global_position + Vector3(1, 0, 0)
	LootRules.set_spares_better(false)
	LootRules.set_value("g4", LootRules.SELL)
	LootRules.set_value("j_purple", LootRules.SELL)
	var gem := _gear(4)
	var was := _exact(gem)
	var gold := int(Game.profile.gold)
	zone._spawn_loot(gem, 0, at)
	await _settle(zone)
	check(Game.profile.inv.is_empty() and Buyback.entries().size() == 1 and _exact(Buyback.entries()[0].item) == was, "a drop sold on the spot is on the list")
	check(int(Game.profile.gold) == gold + int(Buyback.entries()[0].gold) and int(Buyback.entries()[0].gold) == ItemData.sell_price(gem), "with what it brought")
	check(Buyback.buy(Buyback.entries()[0]) == "" and int(Game.profile.gold) == gold, "and can be bought back")
	# The rule still says SELL: it sells what falls next, never what was bought back.
	zone._spawn_loot(ItemData.jewel("purple", 2), 0, at)
	zone._spawn_loot(_gear(4), 0, at)
	await _settle(zone)
	for i in 20:
		await get_tree().process_frame
	check(Game.profile.inv.size() == 1 and _exact(Game.profile.inv[0]) == was, "what was bought back is not sold again by itself")
	check(Buyback.entries().size() == 2, "what fell after it was (%d)" % Buyback.entries().size())
	# Coins, and what is kept, are no sale.
	zone._spawn_loot({}, 25, at)
	zone._spawn_loot(ItemData.potion("hp_s", 1), 0, at)
	await _settle(zone)
	check(Buyback.entries().size() == 2, "coins and kept drops are not sales")
	zone.queue_free()
	LootRules.reset()
	await get_tree().process_frame


func _settle(zone: Zone) -> void:
	var until := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < until:
		if not get_tree().get_nodes_in_group("loot").any(func(n): return zone.is_ancestor_of(n) and not n.is_queued_for_deletion()):
			return
		await get_tree().process_frame


# --- Saves --------------------------------------------------------------------------------

func _saves() -> void:
	Game.slot = 1
	_hero()
	Game.profile.inv = [_gear(4, 12), _gear(2, 0, &"mage", "ring"), ItemData.jewel("chaos", 9), SkillBook.item(String(SkillBook.stages("mage")[1].id)), StarWingData.item("warrior", rng, 4), Star500Gear.item("warrior", "weapon")]
	for i in 6:
		Game.sell_item(0, 4)
	Game.profile.inv = []
	var was := _exact(Buyback.entries())
	check(Buyback.entries().size() == 6 and Buyback.valid(Buyback.entries()) and Game._valid_profile(Game.profile), "the list passes the save check")
	check(Game.save() and Game.load_game(1), "saved and loaded")
	check(_exact(Buyback.entries()) == was, "the list comes back the same, types and all")
	var sale: Dictionary = Buyback.entries()[5]
	var item := _exact(sale.item)
	check(Buyback.buy(sale) == "" and _exact(Game.profile.inv[0]) == item, "and can be bought from")
	check(Game.save() and Game.load_game(1) and Buyback.entries().size() == 5 and Game.profile.inv.size() == 1, "what was bought back is not on the list after a reload")
	# Online: in the bundle the account server gets, and in a backup code.
	var sent: Variant = JSON.parse_string(Game.cloud_bundle_json())
	check(sent is Dictionary and (sent.slots["1"][Buyback.KEY] as Array).size() == 5, "the account's save carries it")
	check(Game.import_code(Game.export_code(), 2) and Game.load_game(2) and Buyback.entries().size() == 5, "so does a backup code")
	# Each hero its own; a new hero in a deleted one's slot starts with none.
	Game.slot = 1
	Game.delete_save(1)
	Game.new_profile(&"mage", "Next", FaceKit.default_look())
	check(Buyback.entries().is_empty() and Game.load_game(1) and Buyback.entries().is_empty(), "a deleted hero's sales are gone with it")
	# The size of a full list of the longest items.
	var full: Array = range(Buyback.MAX).map(func(_i): return {"item": Star500Gear.item("warrior", "weapon"), "gold": 99999999, "at": 1798500000})
	var bytes := JSON.stringify(full).to_utf8_buffer().size()
	check(Buyback.valid(full) and bytes < 40000, "a full list is small beside a save's megabyte (%d bytes)" % bytes)


## Files from before the list, and damaged ones: only what is damaged goes, never the hero.
func _damaged() -> void:
	Game.slot = 1
	_hero(777)
	Game.save()
	check(_loaded(null, true) and Buyback.entries() is Array and Buyback.entries().is_empty(), "a save from before the list loads with an empty one")
	var good := {"item": _gear(3, 2), "gold": 500, "at": 1798500000}
	var book := {"item": SkillBook.item(String(SkillBook.stages("mage")[1].id), 2), "gold": 80, "at": 1798500000.0}
	var locked := _gear(1)
	ItemData.set_locked(locked, true)
	var bad: Array = [null, 5, "x", [], {}, good.item, {"item": good.item, "gold": 5}, {"item": good.item, "gold": -1, "at": 1}, {"item": good.item, "gold": 1.5, "at": 1},
		{"item": good.item, "gold": "5", "at": 1}, {"item": good.item, "gold": 5, "at": "now"}, {"item": good.item, "gold": 5, "at": 1, "x": 1}, {"item": null, "gold": 5, "at": 1},
		{"item": {"kind": "jewel", "id": "no_such", "count": 1}, "gold": 5, "at": 1}, {"item": {"kind": "jewel", "id": "purple", "count": 0}, "gold": 5, "at": 1},
		{"item": {"kind": "sword"}, "gold": 5, "at": 1}, {"item": RewardShop.costume_item("sakura"), "gold": 5, "at": 1}, {"item": locked, "gold": 5, "at": 1},
		{"item": LegendWings.item(2973, 1), "gold": 5, "at": 1}, {"item": {"kind": "equip", "slot": "weapon", "rarity": 9, "level": 5, "base": "sword"}, "gold": 5, "at": 1}]
	for entry in bad:
		check(not Buyback.valid_entry(entry), "refused: %s" % str(entry).left(80))
	var mixed: Array = bad.duplicate(true)
	mixed.insert(3, good)
	mixed.append(book)
	check(_loaded(mixed) and int(Game.profile.gold) == 777, "a list with twenty broken entries: the hero loads")
	check(Buyback.entries().size() == 2 and _exact(Buyback.entries()[0].item) == _exact(good.item) and SkillBook.is_item(Buyback.entries()[1].item), "and only the broken ones are gone (%d left)" % Buyback.entries().size())
	check(Buyback.buy(Buyback.entries()[0]) == "", "the rest can be bought")
	for junk in [{}, "x", 7, false]:
		check(_loaded(junk) and int(Game.profile.gold) == 777 and Buyback.entries().is_empty(), "no list at all (%s): the hero loads with none" % str(junk))
	var many: Array = range(80).map(func(k): return {"item": ItemData.potion("hp_s", 1), "gold": 10, "at": 5000 - k})
	many[60] = good
	check(_loaded(many) and Buyback.entries().size() == 30 and Buyback.entries().any(func(e): return int(e.gold) == 500), "too long a list is cut as the game cuts it")
	# A backup code with a broken list is not refused for it.
	Game.profile[Buyback.KEY] = [5, good]
	var code := Marshalls.utf8_to_base64(JSON.stringify(Game.profile))
	Game.profile[Buyback.KEY] = []
	check(not Game._decode_import(code).is_empty() and (Game._decode_import(code)[Buyback.KEY] as Array).size() == 1, "a backup code neither")


## Slot 1's file with `list` as its sales ([param without]: no list at all), loaded.
func _loaded(list: Variant, without := false) -> bool:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Game.save_path(1)))
	data.erase(Buyback.KEY)
	if not without:
		data[Buyback.KEY] = list
	var file := FileAccess.open(Game.save_path(1), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	return Game.load_game(1)


# --- The screens --------------------------------------------------------------------------

func _wait(frames := 4) -> void:
	for i in frames:
		await get_tree().process_frame


func _press(root: Node, button_name: String) -> void:
	var b := root.find_child(button_name, true, false) as Button
	check(b != null and b.is_visible_in_tree() and not b.disabled, "%s can be pressed" % button_name)
	if b != null and not b.disabled:
		b.pressed.emit()
	await _wait()


func _buy_button(view: Node, k: int) -> Button:
	var row := view.find_child("Sale%d" % k, true, false)
	return row.find_child("Buy", true, false) as Button if row != null else null


func _view() -> void:
	_hero()
	BuybackView.best_first = false
	var view := BuybackView.new()
	add_child(view)
	await _wait()
	check(view.find_child("Empty", true, false) != null and not (view.find_child("More", true, false) as Button).visible, "nothing sold: it says so")
	view.queue_free()
	Game.profile.inv = [_gear(4, 3), ItemData.potion("hp_s", 20), _gear(1)]
	Game.sell_item(0)
	Game.sell_item(0, 20)
	Game.sell_item(0)
	view = BuybackView.new()
	add_child(view)
	await _wait()
	var names := func(): return range(3).map(func(k): return (view.find_child("Sale%d" % k, true, false).find_child("ItemName", true, false) as Label).text)
	var newest: Array = names.call()
	check(String(newest[1]).ends_with("×20") and String(newest[2]).contains("+3"), "newest first, with the count and the + (%s)" % [newest])
	for b in view.find_children("*", "Button", true, false):
		if b.is_visible_in_tree():
			check((b as Control).size.y >= 54.0, "%s is big enough to touch (%s)" % [b.name, (b as Control).size])
	await _press(view, "Best")
	check(String(names.call()[0]).contains("+3") and BuybackView.best_first, "ของดีก่อน puts the best on top")
	await _press(view, "Newest")
	check(names.call() == newest, "and ล่าสุดก่อน the last sale")
	# Its card.
	await _press(view.find_child("Sale2", true, false), "Open")
	var card := view.find_child("Card", true, false).find_children("*", "Label", true, false).map(func(l): return (l as Label).text)
	check(card.has(ItemData.name_of(Buyback.entries()[2].item)), "a tap on the row shows its card")
	# Bought twice in one go: once.
	var gold := int(Game.profile.gold)
	var buy := _buy_button(view, 1)
	buy.pressed.emit()
	buy.pressed.emit()
	await _wait()
	check(Game.profile.inv.size() == 1 and int(Game.profile.inv[0].count) == 20 and int(Game.profile.gold) == gold - 20 * ItemData.unit_sell_price(ItemData.potion("hp_s")), "a double tap buys once")
	check(buy.disabled and buy.text == "ซื้อคืนแล้ว" and names.call() == newest, "the row stays in its place and says so")
	# Sold by the rules meanwhile: the rows stay, a button offers the new ones.
	Game.profile.inv.append(_gear(0))
	Game.sell_item(1)
	await _wait()
	var more := view.find_child("More", true, false) as Button
	check(names.call() == newest and more.visible and more.text.contains("1 รายการ"), "a sale meanwhile moves no row (%s)" % more.text)
	await _press(view, "More")
	check(not more.visible and names.call()[0] != newest[0] and Buyback.entries().size() == 3, "and is there after a tap")
	# Not enough coins, then no room: said on the buttons, back when it changes.
	Game.spend_gold(int(Game.profile.gold))
	await _wait()
	check(_buy_button(view, 0).disabled and _buy_button(view, 0).text == "เหรียญไม่พอ", "no coins: the button says so")
	Game.add_gold(1000000)
	while Game.inventory_free() > 0:
		Game.profile.inv.append(_gear(0))
	Game.inventory_changed.emit()
	await _wait()
	check(_buy_button(view, 0).disabled and _buy_button(view, 0).text == "กระเป๋าเต็ม" and (view.find_child("Note", true, false) as Label).text.contains("กระเป๋าเต็ม"), "no room: so does it, and the line on top")
	Game.remove_item_at(1)
	await _wait()
	check(not _buy_button(view, 0).disabled and _buy_button(view, 0).text == "ซื้อคืน", "room again: it can be bought")
	view.queue_free()
	await _wait()


func _shop() -> void:
	_hero()
	Game.profile.inv = [_gear(2), _gear(1), ItemData.potion("mp_s", 4)]
	var shop := ShopScreen.new()
	add_child(shop)
	shop.open_shop()
	await _wait()
	var button := shop.find_child("Buyback", true, false) as Button
	check(button.visible and button.text == "ซื้อคืน", "the shop has the button")
	Game.sell_item(0)
	await _wait()
	check(button.text == "ซื้อคืน (1)", "with how many there are (%s)" % button.text)
	await _press(shop, "Buyback")
	var view := shop.find_child("BuybackView", true, false) as BuybackView
	check(view != null and not (shop._buy_box.get_parent() as Control).is_visible_in_tree(), "it opens in place of the two lists")
	_buy_button(view, 0).pressed.emit()
	await _wait()
	check(Game.profile.inv.size() == 3 and is_instance_valid(view) and view.is_visible_in_tree(), "bought there, and the page stays")
	await _press(view, "Back")
	check(shop.find_child("BuybackView", true, false) == null and (shop._sell_box.get_parent() as Control).is_visible_in_tree() and shop._sell_box.get_child_count() == 3, "กลับ shows the lists again, up to date")
	await _press(shop, "Buyback")
	shop.close_shop()
	await _wait()
	check(shop.find_child("BuybackView", true, false) == null, "a closed shop keeps nothing")
	shop.open_shop()
	await _wait()
	check((shop._sell_box.get_parent() as Control).is_visible_in_tree() and button.visible, "and opens on its lists")
	shop.close_shop()
	WorldPlayers.persist = false
	shop.open_stall(0)
	await _wait()
	check(not button.visible, "a world player's stall has no such button: what it bought is its own")
	shop.close_shop()
	shop.queue_free()
	await _wait()


func _bag() -> void:
	_hero()
	Game.profile.inv = [_gear(2), _gear(1), _gear(0)]
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"inventory")
	await _wait()
	Game.sell_item(0)
	await _wait()
	await _press(menu, "Buyback")
	var view := menu.find_child("BuybackView", true, false) as BuybackView
	check(view != null and view.is_visible_in_tree(), "the bag has the button too")
	Game.add_item(ItemData.potion("hp_s", 1))
	Game.profile_changed.emit()
	await _wait()
	check(is_instance_valid(view) and view.is_visible_in_tree(), "loot coming in does not close the page")
	_buy_button(view, 0).pressed.emit()
	await _wait()
	check(Game.profile.inv.size() == 4 and is_instance_valid(view) and view.is_visible_in_tree(), "nor does buying")
	await _press(view, "Back")
	check(menu.find_child("BuybackView", true, false) == null and menu.find_child("BagScroll", true, false) != null, "กลับ goes to the bag")
	# From the loot rules, and back to them on the tab they were on.
	await _press(menu, "LootRules")
	var rules := menu.find_child("LootRulesView", true, false) as LootRulesView
	rules.open_tab("potion")
	Game.add_item(ItemData.potion("hp_s", 1))
	await _wait()
	check(is_instance_valid(rules) and rules.is_visible_in_tree(), "the loot rules stay open too when loot comes in")
	await _press(rules, "Buyback")
	view = menu.find_child("BuybackView", true, false) as BuybackView
	check(view != null, "the loot rules lead to it")
	await _press(view, "Back")
	rules = menu.find_child("LootRulesView", true, false) as LootRulesView
	check(rules != null and rules.tab == "potion", "and กลับ to the rules")
	await _press(rules, "Back")
	check(menu.find_child("BagScroll", true, false) != null and menu.find_child("LootRulesView", true, false) == null, "and to the bag")
	# Another tab, or closing, lets go of the page.
	await _press(menu, "Buyback")
	menu.show_tab(&"character")
	await _wait()
	check(menu.find_child("BuybackView", true, false) == null, "another tab replaces it")
	menu.show_tab(&"inventory")
	await _wait()
	check(menu.find_child("BagScroll", true, false) != null, "and the bag is the bag again")
	await _press(menu, "Buyback")
	menu.close_menu()
	menu.open_menu(&"inventory")
	await _wait()
	check(menu.find_child("BagScroll", true, false) != null, "after closing too")
	menu.close_menu()
	menu.queue_free()
	await _wait()


## No screen says any more that a sale to the shop is for good.
func _texts() -> void:
	for path in ["res://ui/game_menu.gd", "res://ui/loot_rules_view.gd", "res://ui/shop_screen.gd", "res://data/loot_rules.gd", "res://systems/core/tutorial.gd", "res://systems/core/chat_brain.gd", "res://systems/core/chat_guide.gd", "res://scenes/main.gd"]:
		var text := FileAccess.get_file_as_string(path)
		check(text != "" and not text.contains("ขายแล้วซื้อคืนไม่ได้"), "%s says nothing untrue of a sale" % path)
	check(Buyback.promise().contains(str(Buyback.MAX)), "the promise names the size of the list")
