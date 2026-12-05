extends Node3D
## The blacksmith's divine upgrade (Game.upgrade_divine, DivineGearData.UPGRADE_*): the
## hero's own ★200 Eclipse piece (weapon, armour, helm, boots; legendary or mythic) in the
## bag or worn becomes its class's divine piece of the same slot for 10 purple, 10 pink and
## 10 chaos jewels a try (spent on every try), at 20% from +0 rising evenly to a sure
## success at +15. A failed try keeps the piece as it was; a success keeps its uid, +, lock
## and where it is (a worn piece stays worn) and passes the save check. Wrong class, tier,
## slot, an already divine piece, the storage and too few jewels are refused; the worn
## piece needs the confirmation. Also the forge UI (the selected piece and the ผสมชุดเซต
## page) and the world players' forge doing the same (WorldGear).
##   godot --headless --path . res://tests/integration/divine_upgrade_test.tscn
var checks := 0
var failures := 0
var _rng := RandomNumberGenerator.new()


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func settle(frames := 3) -> void:
	for i in frames:
		await get_tree().process_frame


func _ready() -> void:
	await get_tree().process_frame
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	_rng.seed = 2026
	_chance()
	_rules()
	_fail_and_success()
	_worn_and_lock()
	_refused()
	_texts()
	await _forge_ui()
	_world_players()
	print("DIVINE UPGRADE: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _hero(cls: StringName) -> void:
	Game.new_profile(cls, "Divine QA", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.paragon()["level"] = DivineGearData.UPGRADE_FROM
	Game.profile["inv"] = []
	Game.profile["storage"] = []
	Game.storage().clear()
	_clear_jewels()


func _clear_jewels() -> void:
	for id in DivineGearData.UPGRADE_COST:
		var have := Game.jewel_count(id)
		if have > 0:
			Game._spend_jewels(id, have)


func _give(times: int) -> void:
	for id in DivineGearData.UPGRADE_COST:
		Game.add_item(ItemData.jewel(id, int(DivineGearData.UPGRADE_COST[id]) * times))


func _jewels() -> Array:
	return [Game.jewel_count("purple"), Game.jewel_count("pink"), Game.jewel_count("chaos")]


func _eclipse(cls: StringName, slot: String, plus := 0, stars := 200) -> Dictionary:
	var piece := StarProgression.item(cls, stars, slot, _rng)
	piece["plus"] = plus
	return piece


func _chance() -> void:
	check(DivineGearData.UPGRADE_COST == {"purple": 10, "pink": 10, "chaos": 10}, "a try costs 10 purple, 10 pink and 10 chaos jewels")
	check(is_equal_approx(DivineGearData.upgrade_chance(0), 0.2), "20%% at +0 (%f)" % DivineGearData.upgrade_chance(0))
	check(is_equal_approx(DivineGearData.upgrade_chance(7), 0.2 + 7.0 * 0.8 / 15.0), "%.4f at +7 (0.2 + 7 x 0.8/15)" % DivineGearData.upgrade_chance(7))
	check(DivineGearData.upgrade_chance(15) >= 1.0 and DivineGearData.upgrade_chance(15) <= 1.0, "100%% at +15 (%f)" % DivineGearData.upgrade_chance(15))
	check(is_equal_approx(DivineGearData.upgrade_chance(20), 1.0), "100%% above +15 (+20: %f)" % DivineGearData.upgrade_chance(20))
	var rising := true
	for p in range(1, 16):
		rising = rising and DivineGearData.upgrade_chance(p) > DivineGearData.upgrade_chance(p - 1)
	check(rising, "the chance rises with every + up to +15")
	check(DivineGearData.upgrade_hits(1.0, 1.0) and DivineGearData.upgrade_hits(0.2, 0.19) and not DivineGearData.upgrade_hits(0.2, 0.2), "a sure chance never misses, a roll under the chance hits")


## Which pieces may be upgraded (DivineGearData.upgrade_piece_problem).
func _rules() -> void:
	for slot in DivineGearData.SLOTS:
		check(DivineGearData.can_upgrade(_eclipse(&"mage", slot), "mage"), "a mage's Eclipse %s can be upgraded" % slot)
	for slot in ["ring", "amulet"]:
		var piece := _eclipse(&"mage", slot)
		check(not piece.is_empty() and not DivineGearData.can_upgrade(piece, "mage"), "an Eclipse %s cannot (no divine %s)" % [slot, slot])
	check(not DivineGearData.can_upgrade(_eclipse(&"mage", "weapon", 0, 150), "mage"), "a 150★ piece cannot")
	check(not DivineGearData.can_upgrade(_eclipse(&"archer", "weapon"), "mage"), "another class's Eclipse piece cannot")
	check(not DivineGearData.can_upgrade(DivineGearData.item(&"mage", "weapon", _rng), "mage"), "a divine piece cannot (it already is)")
	check(not DivineGearData.can_upgrade(ItemData.generate(300, &"mage", _rng, 4, "weapon"), "mage"), "a plain Lv.300 piece cannot")
	var mythic := _eclipse(&"mage", "helm")
	mythic["rarity"] = StarProgression.MYTHIC_RARITY
	check(DivineGearData.can_upgrade(mythic, "mage"), "a red (mythic) Eclipse piece can")


func _fail_and_success() -> void:
	_hero(&"warrior")
	var piece := _eclipse(&"warrior", "weapon", 7)
	Game.profile.inv.append(piece)
	_give(2)
	var before := piece.duplicate(true)
	check(Game.divine_upgrade_choices().size() == 1 and is_same(Game.divine_upgrade_choices()[0].item, piece) and Game.divine_upgrade_choices()[0].where == "bag", "the bag piece is a choice")
	check(Game.divine_upgrade_problem(piece) == "", "it can be tried (%s)" % Game.divine_upgrade_problem(piece))
	# A roll above the +7 chance fails.
	var result := Game.upgrade_divine(piece, 0.99)
	check(result == "fail", "a roll of 0.99 at +7 fails (%s)" % result)
	check(_jewels() == [10, 10, 10], "the failed try spent 10 of each jewel (%s)" % str(_jewels()))
	check(piece == before and is_same(Game.profile.inv[0], piece), "a failed try leaves the piece exactly as it was, in the bag")
	result = Game.upgrade_divine(piece, 0.0)
	check(result == "ok", "a roll of 0 succeeds (%s)" % result)
	check(_jewels() == [0, 0, 0], "the successful try spent 10 of each jewel too (%s)" % str(_jewels()))
	check(is_same(Game.profile.inv[0], piece) and Game.profile.inv.size() == 1, "the piece is upgraded where it is in the bag")
	check(DivineGearData.is_item(piece) and String(piece.slot) == "weapon" and String(piece.star_class) == "warrior" and String(piece["class"]) == "warrior", "it is the warrior's divine weapon now")
	check(String(piece.name) == DivineGearData.item_name("warrior", "weapon") and String(piece.set) == DivineGearData.set_id("warrior"), "with its divine name and set (%s)" % piece.name)
	check(int(piece.plus) == 7 and String(piece.uid) == String(before.uid), "it keeps its +7 and its uid")
	check(int(piece.level) == 300 and int(piece.rarity) == 4 and int(piece.star_tier) == 200, "Lv.300, mythic, 200★ like any divine piece")
	check(not piece.has(ItemData.LOCK_KEY), "an unlocked piece stays unlocked")
	var fresh := DivineGearData.item(&"warrior", "weapon", _rng)
	check(int(piece.price) > int(fresh.price), "its price counts its + (%d > %d)" % [int(piece.price), int(fresh.price)])
	check(Game._valid_item(piece) and Game._valid_item(JSON.parse_string(JSON.stringify(piece))), "the save check accepts it (and after JSON)")
	check(Game.profile_problems(Game.profile).is_empty(), "the whole profile still passes (%s)" % str(Game.profile_problems(Game.profile)))
	check(Game.divine_upgrade_choices().is_empty(), "it is no longer a choice")
	check(Game.upgrade_divine(piece, 0.0) == "ชิ้นนี้เป็นชุดประจำอาชีพอยู่แล้ว", "it cannot be upgraded again")
	# A red (mythic) piece at +15: a sure success whatever the roll.
	var red := _eclipse(&"warrior", "boots", 15)
	red["rarity"] = StarProgression.MYTHIC_RARITY
	Game.profile.inv.append(red)
	_give(1)
	check(Game.upgrade_divine(red, 0.9999) == "ok" and DivineGearData.is_item(red) and int(red.plus) == 15 and String(red.slot) == "boots", "a red piece at +15 always succeeds, keeping +15")
	check(Game._valid_item(red), "the +15 divine boots pass the save check")


func _worn_and_lock() -> void:
	_hero(&"priest")
	var armor := _eclipse(&"priest", "armor", 3)
	Game.profile.equip["armor"] = armor
	_give(3)
	var choices := Game.divine_upgrade_choices("armor")
	check(choices.size() == 1 and choices[0].where == "equip", "the worn armour is a choice (worn)")
	var result := Game.upgrade_divine(armor, 0.0)
	check(result == Game.DIVINE_UP_WORN_CONFIRM and _jewels() == [30, 30, 30], "the worn piece needs the confirmation first; nothing spent (%s)" % result)
	check(Game.upgrade_divine(armor, 0.99, true) == "fail" and is_same(Game.profile.equip["armor"], armor) and not DivineGearData.is_item(armor), "a failed try on the worn piece keeps it worn as it was")
	check(Game.upgrade_divine(armor, 0.0, true) == "ok", "the confirmed worn piece upgrades")
	check(is_same(Game.profile.equip["armor"], armor) and DivineGearData.is_item(armor) and int(armor.plus) == 3 and String(armor.slot) == "armor", "the worn armour stays worn, now divine at +3")
	check(_jewels() == [10, 10, 10], "two tries spent 20 of each (%s)" % str(_jewels()))
	check(Game.profile_problems(Game.profile).is_empty(), "the profile with the worn divine armour passes the save check")
	# A locked piece keeps its lock.
	var helm := _eclipse(&"priest", "helm", 12)
	ItemData.set_locked(helm, true)
	Game.profile.inv.append(helm)
	check(Game.upgrade_divine(helm, 0.0) == "ok" and DivineGearData.is_item(helm) and ItemData.is_locked(helm) and int(helm.plus) == 12, "a locked piece upgrades and stays locked at +12")
	check(Game._valid_item(helm), "the locked divine helm passes the save check")


func _refused() -> void:
	_hero(&"lancer")
	_give(5)
	var cases := {
		"another class": _eclipse(&"archer", "weapon"),
		"a 150★ piece": _eclipse(&"lancer", "weapon", 0, 150),
		"a ring": _eclipse(&"lancer", "ring"),
		"an amulet": _eclipse(&"lancer", "amulet"),
		"a divine piece": DivineGearData.item(&"lancer", "helm", _rng),
	}
	for what in cases:
		var piece: Dictionary = cases[what]
		Game.profile.inv.append(piece)
		var before := piece.duplicate(true)
		var result := Game.upgrade_divine(piece, 0.0)
		check(result not in ["ok", "fail", ""] and piece == before and _jewels() == [50, 50, 50], "%s is refused, nothing spent (%s)" % [what, result])
	# In the storage: take it out first.
	var stored := _eclipse(&"lancer", "boots")
	Game.storage().append(stored)
	check(Game.upgrade_divine(stored, 0.0) not in ["ok", "fail"] and not DivineGearData.is_item(stored), "a piece in the storage is refused")
	# Too few jewels.
	_clear_jewels()
	Game.add_item(ItemData.jewel("purple", 10))
	Game.add_item(ItemData.jewel("pink", 10))
	Game.add_item(ItemData.jewel("chaos", 9))
	var piece := _eclipse(&"lancer", "helm", 15)
	Game.profile.inv.append(piece)
	var result := Game.upgrade_divine(piece, 0.0)
	check(result.begins_with("เพชรไม่พอ") and _jewels() == [10, 10, 9] and not DivineGearData.is_item(piece), "9 chaos jewels are not enough, nothing spent (%s)" % result)


func _texts() -> void:
	var eclipse := _eclipse(&"mage", "weapon")
	check(ItemData.detail_lines(eclipse).any(func(l): return String(l).contains("อัปเกรดเป็น" + DivineGearData.item_name("mage", "weapon"))), "an Eclipse piece's detail tells of the upgrade")
	check(not ItemData.detail_lines(_eclipse(&"mage", "ring")).any(func(l): return String(l).contains("อัปเกรดเป็น")), "an Eclipse ring's does not")
	var divine := DivineGearData.item(&"mage", "weapon", _rng)
	check(ItemData.detail_lines(divine).any(func(l): return String(l).contains("อัปเกรดจากชุดดาวสุริยคราส")), "a divine piece's detail names both ways to get it")
	check(EndgameFields.drop_text().contains("อัปเกรด"), "the endgame fields' line names the upgrade")
	var main_text := FileAccess.get_file_as_string("res://scenes/main.gd")
	check(main_text.contains("อัปเกรดเป็นชุดประจำอาชีพ"), "the blacksmith tells of the upgrade")


func _forge_ui() -> void:
	_hero(&"mage")
	var toasts: Array[String] = []
	var on_toast := func(text: String, _kind: StringName): toasts.append(text)
	Game.toast.connect(on_toast)
	var piece := _eclipse(&"mage", "boots", 6)
	Game.profile.inv.append(piece)
	var worn := _eclipse(&"mage", "weapon", 0)
	Game.profile.equip["weapon"] = worn
	var menu := GameMenu.new()
	add_child(menu)
	menu.forge_mode = true
	menu.open_menu(&"inventory")
	await settle()
	menu._selected_index = Game.profile.inv.find(piece)
	menu._rebuild()
	await settle()
	var btn := menu.find_child("DivineUpgradeButton", true, false) as Button
	var chance := DivineGearData.upgrade_chance(6)
	check(btn != null and btn.disabled and btn.text.contains(GameMenu._percent(chance) + "%"), "the selected Eclipse boots show the upgrade (%s), off without jewels" % (btn.text if btn else "none"))
	var cost := menu.find_child("DivineUpgradeCost", true, false) as RichTextLabel
	check(cost != null and cost.get_parsed_text().contains("เพชรม่วง 0/10") and cost.get_parsed_text().contains("เพชรชาออส 0/10"), "the cost shows owned / needed (%s)" % (cost.get_parsed_text() if cost else ""))
	var odds := menu.find_child("DivineUpgradeOdds", true, false) as Label
	check(odds != null and odds.text.contains("โอกาสสำเร็จ 52%") and odds.text.contains("+6"), "the chance at +6 is shown before the try (%s)" % (odds.text if odds else ""))
	_give(1)
	menu._rebuild()
	await settle()
	btn = menu.find_child("DivineUpgradeButton", true, false) as Button
	check(btn != null and not btn.disabled, "with the jewels the button is on")
	if btn != null:
		toasts.clear()
		btn.pressed.emit()
		await settle()
		check(_jewels() == [0, 0, 0], "the press spent the jewels")
		# (A success can also unlock achievements: only the forge's own toast is read.)
		var said := toasts.filter(func(t): return String(t).begins_with("อัปเกรด"))
		check(said.size() == 1 and ((DivineGearData.is_item(piece) and said[0].begins_with("อัปเกรดสำเร็จ!")) or (not DivineGearData.is_item(piece) and said[0].begins_with("อัปเกรดพลาด..."))), "a Thai toast tells the result (%s)" % str(said))
	# The worn weapon: selected on the paper doll.
	menu._selected_slot = "weapon"
	menu._selected_index = -1
	menu._rebuild()
	await settle()
	check(menu.find_child("DivineUpgradeButton", true, false) != null, "the worn Eclipse weapon shows the upgrade too")
	# The ผสมชุดเซต page lists the pieces.
	menu._selected_slot = ""
	menu.set_craft_open = true
	menu._rebuild()
	await settle()
	var intro := menu.find_child("DivineUpgradeIntro", true, false) as Label
	check(intro != null and intro.text.contains("20%") and intro.text.contains("+15"), "the ผสมชุดเซต page explains the upgrade (%s)" % (intro.text if intro else ""))
	var cards := 0
	for k in 4:
		var card := menu.find_child("DivineUp_%d" % k, true, false)
		if card != null:
			cards += 1
			check(card.find_child("Upgrade", true, false) is Button, "card %d has its button" % k)
	check(cards == Game.divine_upgrade_choices().size() and cards >= 1, "one card per piece that can be upgraded (%d)" % cards)
	menu.close_menu()
	menu.queue_free()
	Game.toast.disconnect(on_toast)
	await settle()


## The world players' forge upgrades the ★200 Eclipse piece they wear the same way.
func _world_players() -> void:
	WorldEvents.festival_enabled = false
	WorldPlayers.clear_bonus()
	WorldPlayers.reset_roster()
	WorldGear.clear()
	var ups := 0
	var fails := 0
	var kept_plus := true
	var from_eclipse := true
	var fail_keeps := true
	var at_stars := true
	var looked := 0
	var t := float(WorldPlayers.START_UNIX) + 40.0 * 86400.0
	WorldPlayers.ensure_until(t)
	for i in range(0, WorldPlayers.size(), 3):
		if looked >= 60 or ups >= 20:
			break
		looked += 1
		var w := WorldPlayers.work_at(i, t)
		var sim = WorldGear._sim(i, w)
		var st := {"worn": {}, "prev": {}, "dv": {}, "wtier": 0, "set": 0, "divine": 0, "mounts": {}, "mount": ""}
		for ev in sim.events:
			var slot := String(ev.slot)
			var had: Array = ((st.worn as Dictionary).get(slot, ["", 0]) as Array).duplicate()
			var up := String(ev.kind) == "divine_piece" and bool(ev.get("up", false))
			WorldGear._apply(st, ev)
			if up:
				ups += 1
				from_eclipse = from_eclipse and String(had[0]) == "s200"
				kept_plus = kept_plus and String(st.worn[slot][0]) == "divine" and int(st.worn[slot][1]) == int(had[1]) and int(ev.plus) == int(had[1])
				at_stars = at_stars and WorldGear._step_of(float(ev.w)).y >= DivineGearData.UPGRADE_FROM
			elif String(ev.kind) == "divine_fail":
				fails += 1
				fail_keeps = fail_keeps and String(had[0]) == "s200" and st.worn[slot] == had
	print("divine_upgrade_test: %d world players looked at, %d upgrades, %d failed tries" % [looked, ups, fails])
	check(ups > 0, "world players upgrade their Eclipse pieces at the forge (%d)" % ups)
	check(from_eclipse and kept_plus, "each upgrade turns the worn ★200 piece into the divine one, + kept")
	check(fail_keeps, "a failed try keeps the worn piece as it was (%d fails)" % fails)
	check(at_stars, "only from ★%d" % DivineGearData.UPGRADE_FROM)
	check(WorldGear.KINDS.has("divine_fail"), "the failed try is a known event kind")
