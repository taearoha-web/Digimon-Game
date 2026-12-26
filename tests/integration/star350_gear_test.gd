extends Node3D
## The 350-star class sets of เกาะลอยฟ้าเทพมังกร (Star350Gear, ชุดมังกรฟ้า) and the set rungs
## of the blacksmith's upgrade (GearUpgrade.SET_STEPS): every class and slot, the stats
## between the 250★ set and ชุดเทวาลัย, the set bonus between theirs, the isle drops
## (normal < elite < boss, slower than the 250★ forge), the ★250 → ★350 and ★350 → ★500
## upgrades (cost, chance, a fail keeps the piece, a success keeps uid / lock / where it
## is, the new piece at +0), the wings the only ★500 piece still forged, the forge page, the save, the icons, the
## world players doing the same (tier_up / tier_fail with the isle / heaven keys) and the
## guild-war roster's full-set mark read off the gear they really wear.
##   godot --headless --path . res://tests/integration/star350_gear_test.tscn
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
	WorldEvents.festival_enabled = false
	_rng.seed = 350
	_items()
	_stats()
	_set_bonus()
	_drops()
	_steps()
	_upgrade_250()
	_upgrade_350()
	_wings_only()
	_save()
	_icons()
	await _forge_ui()
	_world()
	_full_set_mark()
	_stall()
	print("STAR350 GEAR: %d checks, %d failures" % [checks, failures])
	if failures == 0:
		print("PASS")
	get_tree().quit(1 if failures > 0 else 0)


func _hero(cls: StringName, stars: int) -> void:
	Game.new_profile(cls, "Sky QA", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.paragon()["level"] = stars
	Game.profile["inv"] = []
	Game.profile["storage"] = []
	Game.storage().clear()


func _clear_jewels() -> void:
	Game.profile["inv"] = Game.profile.inv.filter(func(it): return String(it.get("kind", "")) != "jewel")


## Enough of everything for [param tries] tries of [param step].
func _give(step: Dictionary, tries := 1) -> void:
	for id in step.cost:
		Game.add_item(ItemData.jewel(id, int(step.cost[id]) * tries))


func _counts(cost: Dictionary) -> Array:
	var out := []
	for id in cost:
		out.append(Game.jewel_count(id))
	return out


func _items() -> void:
	check(Star350Gear.SLOTS == GearUpgrade.SLOTS and Star350Gear.catalogue().size() == 90, "six pieces (the ladder's slots) for each of the fifteen classes")
	var names := {}
	for cls in StarGearData.CLASSES:
		check(Star350Gear.set_label(cls).begins_with("ชุดมังกรฟ้า"), "%s: the set is ชุดมังกรฟ้า... (%s)" % [cls, Star350Gear.set_label(cls)])
		for slot in Star350Gear.SLOTS:
			var it := Star350Gear.item(cls, slot)
			check(not it.is_empty() and it.slot == slot and it["class"] == cls and int(it.star350) == 1 and int(it.level) == 450 and int(it.rarity) == 4 and int(it.plus) == 0, "%s %s: Lv.450 mythic piece of its class and slot" % [cls, slot])
			check(String(it.name).contains("มังกรฟ้า") and not names.has(it.name), "%s %s: its own Thai name (%s)" % [cls, slot, it.name])
			names[it.name] = true
			check(ItemData.name_of(it).begins_with("★350 "), "%s %s: the name carries ★350 (%s)" % [cls, slot, ItemData.name_of(it)])
			check(ItemData.color_of(it) == Star350Gear.COLOR, "%s %s: the sky colour" % [cls, slot])
			check(SetBonus.set_of(it) == Star350Gear.set_id(cls) and SetBonus.tier_of(Star350Gear.set_id(cls)) == "s350", "%s %s: in the class's s350 set" % [cls, slot])
			var lines := ItemData.detail_lines(it)
			check(lines.any(func(l): return String(l).contains("สวมใส่ได้ที่ ดาว 350")) and lines.any(func(l): return String(l).contains("โบนัสเซต")), "%s %s: the tooltip names ★350 and the set bonus" % [cls, slot])
			check(lines.any(func(l): return String(l).contains("อัปเกรดเป็น") and String(l).contains("500")), "%s %s: the tooltip names the ★500 upgrade" % [cls, slot])
	check(Star350Gear.item("nobody", "weapon").is_empty() and Star350Gear.item("warrior", "wings").is_empty(), "no piece for an unknown class or the wings")


## Between the 250★ set and ชุดเทวาลัย in every stat (the weapon over the Dragon God's top).
func _stats() -> void:
	for cls in StarGearData.CLASSES:
		for slot in Star350Gear.SLOTS:
			var low := SetGearData.stats_for(cls, slot)
			var mid := Star350Gear.stats_for(cls, slot)
			var high := Star500Gear.stats_for(cls, slot)
			var ok := mid.size() >= low.size()
			for key in low:
				ok = ok and float(mid.get(key, 0.0)) > float(low[key]) and float(mid.get(key, 0.0)) < float(high.get(key, 0.0))
			check(ok, "%s %s: ★250 < ★350 < ★500 in every stat" % [cls, slot])
			if slot == "weapon":
				var ranges := DragonGearData.weapon_ranges(cls)
				var over := true
				for key in ranges:
					over = over and float(mid.get(key, 0.0)) > float(ranges[key][1])
				check(over, "%s: the ★350 weapon beats the Dragon God weapon's top roll" % cls)


func _set_bonus() -> void:
	check(SetBonus.STARS.get("s350") == 350 and SetBonus.TABLE.has("s350"), "the s350 tier is in the table")
	var order := ["s250", "s350", "s500"]
	var rising := true
	for n in [2, 4, 6]:
		for i in 2:
			var a := SetBonus.shares(order[i], n)
			var b := SetBonus.shares(order[i + 1], n)
			for key in b:
				rising = rising and float(b[key]) >= float(a.get(key, 0.0))
			for key in a:
				rising = rising and float(b.get(key, 0.0)) >= float(a[key])
	check(rising, "the set bonus is monotone: ★250 ≤ ★350 ≤ ★500 at 2 / 4 / 6 pieces")
	var equip := {}
	for slot in Star350Gear.SLOTS:
		equip[slot] = Star350Gear.item("mage", slot)
	check(int(SetBonus.counts(equip).get(Star350Gear.set_id("mage"), 0)) == 6, "the full set counts six")


func _drops() -> void:
	check(Star350Gear.drop_chance(false) < Star350Gear.drop_chance(true) and Star350Gear.drop_chance(true) < Star350Gear.drop_chance(false, true), "normal < elite < boss")
	check(Star350Gear.drop_chance(false) < DivineGearData.DROP_NORMAL and Star350Gear.drop_chance(true) < DivineGearData.DROP_ELITE and Star350Gear.drop_chance(false, true) < DivineGearData.DROP_BOSS, "rarer than the divine set at every rank")
	# An own-class piece of a given slot off normal kills alone: 1 / (0.1% x own share / 6).
	var per_piece := 1.0 / (Star350Gear.DROP_NORMAL * ItemData.OWN_CLASS_DROP / 6.0)
	check(per_piece > 10000.0, "an own-class piece of a given slot takes over 10000 normal kills (%.0f)" % per_piece)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var got := {"n": 0, "e": 0, "b": 0}
	for i in 20000:
		got.n += Star350Gear.drop(rng, &"lancer", false, false).size()
		got.e += Star350Gear.drop(rng, &"lancer", false, true).size()
		got.b += Star350Gear.drop(rng, &"lancer", true, false).size()
	check(got.n < got.e and got.e < got.b and abs(float(got.b) / 20000.0 - Star350Gear.DROP_BOSS) < 0.01, "drops follow the rates (%s)" % str(got))
	var piece: Array = Star350Gear.drop(rng, &"lancer", true, false)
	for i in 200:
		if not piece.is_empty():
			break
		piece = Star350Gear.drop(rng, &"lancer", true, false)
	check(not piece.is_empty() and Star350Gear.is_item(piece[0]) and SkyIsleLoot.is_jackpot(piece[0]), "a dropped piece is a ★350 piece and a jackpot")
	if not piece.is_empty():
		check(LootRules.takes(piece[0]) and LootRules.pickup_sale(piece[0]) == 0 and LootRules.key_of(piece[0]).trim_suffix("_x") == "s350", "it is picked up and kept, under a rule of its own")
	# The isle's kills roll it.
	var any := false
	rng.seed = 99
	for i in 4000:
		for it in SkyIsleLoot.kill_drops(&"mage", true, false, 0.0, rng):
			any = any or Star350Gear.is_item(it)
	check(any, "an isle boss kill can drop a ★350 piece")


func _steps() -> void:
	check(GearUpgrade.SET_STEPS.size() == 2, "two set rungs")
	for slot in GearUpgrade.SLOTS:
		var a := GearUpgrade.set_step_from(250, slot)
		var b := GearUpgrade.set_step_from(350, slot)
		check(int(a.to) == 350 and int(a.cost.purple) == 12 and int(a.cost.pink) == 12 and int(a.cost.chaos) == 12 and int(a.cost[SkyIsleLoot.EGG]) == GearUpgrade.EGGS, "%s ★250 → ★350: 12 of each jewel + %d eggs" % [slot, GearUpgrade.EGGS])
		check(int(b.to) == 500 and int(b.cost.purple) == 15 and int(b.cost.pink) == 15 and int(b.cost.chaos) == 15 and int(b.cost[Star500Gear.CORE]) > 0, "%s ★350 → ★500: 15 of each jewel + แก่นเทวาลัย" % slot)
		# The cores a success costs at +0 (20%) are the old craft's at its 25%.
		var old := float(Star500Gear.CRAFT_CORES[slot]) / Star500Gear.CRAFT_CHANCE
		var now := float(b.cost[Star500Gear.CORE]) / GearUpgrade.BASE
		check(absf(old - now) < 0.01, "%s: the cores a ★500 piece costs at +0 match the old craft (%.0f vs %.0f)" % [slot, now, old])
	check(GearUpgrade.set_step_from(500, "weapon").is_empty(), "no rung above ★500")
	var help := ChatBrain.help_text(ChatBrain.help_topic("ชุดมังกรฟ้าหาได้ยังไง"))
	check(ChatBrain.help_topic("อัปเกรดชุดเทวาลัยยังไง") == "sky" and help.length() <= 160 and help.contains("★350") and help.contains("อย่างละ 12") and help.contains("อย่างละ 15") and help.contains("แก่นเทวาลัย") and help.contains("20%"), "the chat's help tells the set rungs as the game has them (%s)" % help)
	check(GearUpgrade.ladder_text().contains("350") and GearUpgrade.ladder_text().contains("500"), "the ladder text names the set rungs (%s)" % GearUpgrade.ladder_text())


func _upgrade_250() -> void:
	_hero(&"archer", 350)
	var piece := SetGearData.item("archer", "helm")
	piece["plus"] = 7
	piece[ItemData.LOCK_KEY] = true
	var uid := String(piece.uid)
	Game.profile.inv.append(piece)
	var step := GearUpgrade.set_step_from(250, "helm")
	check(GearUpgrade.can_upgrade(piece, "archer") and GearUpgrade.preview(piece).name == Star350Gear.item_name("archer", "helm"), "the archer's 250★ helm shows the ★350 helm")
	check(Game.gear_upgrade_problem(piece).contains("ไม่พอ"), "nothing to pay with: refused (%s)" % Game.gear_upgrade_problem(piece))
	_give(step, 2)
	var c0 := _counts(step.cost)
	var chance := GearUpgrade.chance(7)
	var r := Game.upgrade_gear(piece, chance + 0.001)
	check(r == "fail" and SetGearData.is_item(piece) and String(piece.uid) == uid and int(piece.plus) == 7, "a failed try keeps the 250★ piece as it was (%s)" % r)
	var c1 := _counts(step.cost)
	var spent := true
	for k in c0.size():
		spent = spent and int(c0[k]) - int(c1[k]) == int(step.cost.values()[k])
	check(spent, "the failed try spent the jewels and the eggs (%s -> %s)" % [str(c0), str(c1)])
	r = Game.upgrade_gear(piece, chance - 0.001)
	check(r == "ok" and Star350Gear.is_item(piece) and Star350Gear.item_class(piece) == "archer" and piece.slot == "helm", "a success makes the ★350 helm (%s)" % r)
	check(String(piece.uid) == uid and int(piece.plus) == 0 and ItemData.is_locked(piece) and Game.profile.inv.has(piece), "uid and the lock kept, still in the bag, the +7 back to +0 (+%d)" % int(piece.plus))
	check(is_equal_approx(GearUpgrade.chance(int(piece.plus)), GearUpgrade.BASE), "so its ★500 step starts again at 20%")
	check(int(piece.rarity) == 4 and Game._valid_item(piece), "a mythic, valid ★350 piece")
	# Worn: stays worn; the ring always at 20%; the gate at ★350.
	var worn := SetGearData.item("archer", "ring")
	Game.profile.equip["ring"] = worn
	_give(step, 1)
	check(is_equal_approx(GearUpgrade.chance(int(worn.get("plus", 0))), 0.2), "a ring tries at 20%")
	check(Game.upgrade_gear(worn, 0.0) != "ok", "the worn piece needs the confirmation")
	check(Game.upgrade_gear(worn, 0.0, true) == "ok" and Star350Gear.is_item(Game.profile.equip.ring), "confirmed, the worn ring goes up and stays worn")
	# The ladder's rule: a worn piece goes up once the hero may wear the result (a bag piece
	# any time).
	Game.paragon()["level"] = 349
	var low := SetGearData.item("archer", "boots")
	Game.profile.equip["boots"] = low
	_give(step, 1)
	check(Game.gear_upgrade_problem(low, true).contains("350") and Game.upgrade_gear(low, 0.0, true) not in ["ok", "fail"], "at ★349 the worn piece's ★350 step is refused (%s)" % Game.gear_upgrade_problem(low, true))
	Game.paragon()["level"] = 350
	check(not GearUpgrade.can_upgrade(SetGearData.item("mage", "boots"), "archer"), "another class's piece cannot")
	# Short only of eggs: the egg named, not the jewels.
	_clear_jewels()
	for id in ["purple", "pink", "chaos"]:
		Game.add_item(ItemData.jewel(id, 12))
	var why := Game.gear_upgrade_problem(low, true)
	check(why.contains(String(ItemData.JEWELS[SkyIsleLoot.EGG].name)) and why.contains("ไม่พอ"), "too few eggs names the egg (%s)" % why)


func _upgrade_350() -> void:
	_hero(&"bard", 500)
	var piece := Star350Gear.item("bard", "weapon")
	piece["plus"] = 12
	Game.profile.equip["weapon"] = piece
	var uid := String(piece.uid)
	var step := GearUpgrade.set_step_from(350, "weapon")
	check(GearUpgrade.preview(piece).name == Star500Gear.item_name("bard", "weapon"), "the ★350 weapon shows the ★500 weapon")
	_give(step, 1)
	var chance := GearUpgrade.chance(12)
	check(Game.upgrade_gear(piece, chance + 0.001, true) == "fail" and Star350Gear.is_item(Game.profile.equip.weapon) and Game.jewel_count(Star500Gear.CORE) == 0, "a fail keeps the worn ★350 weapon, the cores spent")
	_give(step, 1)
	check(Game.upgrade_gear(piece, chance - 0.001, true) == "ok", "a success")
	var now: Dictionary = Game.profile.equip.weapon
	check(Star500Gear.is_item(now) and String(now.uid) == uid and int(now.plus) == 0 and Game._valid_item(now), "the worn ★500 weapon, uid kept, the +12 back to +0 (+%d)" % int(now.plus))
	check(Game.jewel_count("purple") == 0 and Game.jewel_count(Star500Gear.CORE) == 0, "each try paid 15 of each jewel and its cores")
	check(not GearUpgrade.can_upgrade(now, "bard"), "★500 is the top")
	Game.paragon()["level"] = 499
	var low := Star350Gear.item("bard", "amulet")
	Game.profile.equip["amulet"] = low
	_give(GearUpgrade.set_step_from(350, "amulet"), 1)
	check(Game.upgrade_gear(low, 0.0, true) not in ["ok", "fail"] and Star350Gear.is_item(low), "at ★499 the worn piece's ★500 step is refused")


func _wings_only() -> void:
	_hero(&"priest", 500)
	Game.add_item(ItemData.jewel(Star500Gear.CORE, 200))
	Game.profile.gold = Star500Gear.CRAFT_GOLD * 3
	check(Star500Gear.craft_problem("wings") == "", "the ★500 wings are still forged")
	for slot in GearUpgrade.SLOTS:
		check(Star500Gear.craft_problem(slot).contains("อัปเกรดจาก"), "the %s is not forged: it comes up from ★350" % slot)
	var help := Star500Gear.core_help(Star500Gear.CORE)
	check(help.contains("อัปเกรด") and help.contains("350") and help.contains("ปีก"), "the core's help names the upgrade and the wings")


func _save() -> void:
	_hero(&"gunslinger", 350)
	for slot in Star350Gear.SLOTS:
		Game.profile.equip[slot] = Star350Gear.item("gunslinger", slot)
	Game.profile.equip.weapon["plus"] = 11
	Game.add_item(Star350Gear.item("mage", "ring"))
	Game.profile.storage.append(Star350Gear.item("warrior", "boots"))
	var saved: Dictionary = Game.profile.duplicate(true)
	check(Game._valid_profile(saved.duplicate(true)), "a profile wearing and carrying ★350 pieces is a valid save")
	var parsed: Variant = JSON.parse_string(JSON.stringify(saved))
	check(parsed is Dictionary and Game._valid_profile((parsed as Dictionary).duplicate(true)), "the JSON round trip is a valid save")
	if parsed is Dictionary:
		var back := Game._repair(parsed)
		check(back.equip.weapon.level is int and int(back.equip.weapon.level) == 450 and back.equip.weapon.star350 is int and int(back.equip.weapon.plus) == 11, "the repair keeps Lv.450, the mark and +11 as ints")
		check(Star350Gear.worn_count(back.equip, "gunslinger") == 6, "all six still count")
	var wire := PlayerLook.wire_equip(saved.equip)
	check(Game._valid_item(wire.weapon) and Game._valid_item(wire.helm), "a wire look's pieces pass the item check")
	var piece := Star350Gear.item("gunslinger", "weapon")
	var strong: Dictionary = piece.stats.duplicate()
	strong[strong.keys()[0]] = float(strong.values()[0]) * 2.0
	for change in [{"level": 600}, {"rarity": 3}, {"class": "nobody"}, {"slot": "wings"}, {"base": "sword"}, {"set_gear": "gunslinger"}, {"star500": 1}, {"dragon": 1}, {"star350": 2}, {"stats": strong}, {"plus": 16}]:
		var bad: Dictionary = piece.duplicate(true)
		bad.merge(change, true)
		check(not Game._valid_item(bad), "a forged piece is refused: %s" % str(change).left(50))


func _icons() -> void:
	var ids := ItemLook.all_icon_ids()
	for piece in Star350Gear.catalogue():
		var look := ItemLook.look_of(piece)
		check(look.begins_with("sky_") and ids.has(look) and ItemLook.icon(piece) != null, "%s has its own icon (%s)" % [piece.name, look])
		check(ResourceLoader.exists("res://assets/icons/items/%s.png" % look), "%s: the icon file is there" % look)


func _forge_ui() -> void:
	_hero(&"mage", 500)
	var set_piece := SetGearData.item("mage", "boots")
	Game.profile.inv.append(set_piece)
	var sky := Star350Gear.item("mage", "helm")
	sky["plus"] = 5
	Game.profile.equip["helm"] = sky
	var menu := GameMenu.new()
	add_child(menu)
	menu.forge_mode = true
	menu.open_menu(&"inventory")
	await settle()
	menu.set_craft_open = true
	menu._rebuild()
	await settle()
	var intro := menu.find_child("GearUpgradeIntro", true, false) as Label
	check(intro != null and intro.text.contains("350") and intro.text.contains("500"), "the upgrade list explains the set rungs (%s)" % (intro.text.left(120) if intro else "none"))
	var titles: Array[String] = []
	for k in 6:
		var card := menu.find_child("GearUp_%d" % k, true, false)
		if card == null:
			break
		for l in card.find_children("*", "Label", true, false):
			titles.append((l as Label).text)
	check(titles.any(func(t): return t.contains(Star350Gear.item_name("mage", "boots"))), "the 250★ boots are listed going to the ★350 boots")
	check(titles.any(func(t): return t.contains(Star500Gear.item_name("mage", "helm"))), "the worn ★350 helm is listed going to the ★500 helm")
	var s500 := menu.find_child("Star500Intro", true, false) as Label
	check(s500 != null and s500.text.contains("อัปเกรดจาก") and s500.text.contains("ปีก"), "the ★500 section says the six come by upgrade, the wings by the forge")
	for slot in Star500Gear.SLOTS:
		var card := menu.find_child("Star500Piece_" + slot, true, false)
		var craft := card.find_child("Craft", true, false) if card else null
		var up := card.find_child("Upgrade", true, false) if card else null
		if slot == "wings":
			check(craft != null and up == null, "the wings keep the craft button")
		else:
			check(craft == null and up != null, "the %s card shows the upgrade, not the craft" % slot)
			var from := card.find_child("Upgrade350From", true, false) as Label if card else null
			var how := card.find_child("Upgrade350", true, false) as RichTextLabel if card else null
			check(from != null and from.text.contains("อัปเกรดจาก") and from.text.contains(Star350Gear.item_name("mage", slot)) and how != null and how.get_parsed_text().contains(String(ItemData.JEWELS[Star500Gear.CORE].name)), "the %s card names the ★350 piece and the cores" % slot)
	var helm_up := menu.find_child("Star500Piece_helm", true, false).find_child("Upgrade", true, false) as Button
	var boots_up := menu.find_child("Star500Piece_boots", true, false).find_child("Upgrade", true, false) as Button
	check(helm_up.disabled and helm_up.text.contains("ชิ้นที่สวม"), "the helm's button is for the worn ★350 helm, off without the cost")
	check(boots_up.disabled and boots_up.tooltip_text.contains("ยังไม่มี"), "no ★350 boots: off, and says why")
	_give(GearUpgrade.set_step_from(350, "helm"), 1)
	menu._rebuild()
	await settle()
	helm_up = menu.find_child("Star500Piece_helm", true, false).find_child("Upgrade", true, false) as Button
	check(not helm_up.disabled, "with the cost the helm's button is on")
	menu.queue_free()
	await settle()


## The world players: ★350 pieces off the isle and both set rungs at the forge, at day 40.
func _world() -> void:
	WorldPlayers.clear_bonus()
	WorldPlayers.reset_roster()
	WorldGear.clear()
	var t := float(WorldPlayers.START_UNIX) + 40.0 * 86400.0
	WorldPlayers.ensure_until(t)
	var sky_worn := 0
	var heaven_worn := 0
	var ups := {WorldGear.SKY: 0, WorldGear.HEAVEN: 0}
	var fails := 0
	var gated := true
	var kept := true
	var items_ok := true
	for i in WorldPlayers.size():
		var w := WorldPlayers.work_at(i, t)
		var sim: WorldGear.Sim = WorldGear._sim(i, w)
		var st := {"worn": {}, "prev": {}, "dv": {}, "wtier": 0, "set": 0, "divine": 0, "mounts": {}, "mount": ""}
		for ev in sim.events():
			var slot := String(ev.slot)
			var had: Array = ((st.worn as Dictionary).get(slot, ["", 0]) as Array).duplicate()
			WorldGear._apply(st, ev)
			var stars := WorldGear._step_of(float(ev.w)).y
			var key := String(ev.get("key", ""))
			if String(ev.kind) == "tier_up" and key in [WorldGear.SKY, WorldGear.HEAVEN]:
				ups[key] += 1
				var ok := stars >= (350 if key == WorldGear.SKY else 500) and String(had[0]) == ("set" if key == WorldGear.SKY else WorldGear.SKY)
				if not ok and gated:
					printerr("gate: %s %s at ★%d from %s" % [key, slot, stars, str(had)])
				gated = gated and ok
				kept = kept and st.worn[slot] == [key, 0] and int(ev.get("plus", -1)) == 0
			elif String(ev.kind) == "tier_fail" and String(had[0]) in ["set", WorldGear.SKY]:
				fails += 1
				kept = kept and st.worn[slot] == had
			elif String(ev.kind) == "drop" and key == WorldGear.SKY:
				if stars < 350 and gated:
					printerr("gate: a ★350 %s put on at ★%d" % [slot, stars])
				gated = gated and stars >= 350
		for slot in GearUpgrade.SLOTS:
			var k := String(((st.worn as Dictionary).get(slot, [""]) as Array)[0])
			if k == WorldGear.SKY:
				sky_worn += 1
				var item := WorldGear._item(i, slot, WorldGear.SKY)
				items_ok = items_ok and Star350Gear.is_item(item) and Game._valid_item(item)
			elif k == WorldGear.HEAVEN:
				heaven_worn += 1
	print("star350_gear_test world at day 40: ★350 pieces worn %d, ★500 pieces worn %d, set rungs up %s, failed %d" % [sky_worn, heaven_worn, str(ups), fails])
	check(sky_worn > 0 and int(ups[WorldGear.SKY]) > 0, "world players wear ★350 pieces and take 250★ pieces up to them")
	check(fails > 0, "and fail some tries")
	check(gated, "only at ★350 (drops and the 250★ → ★350 rung) and ★500 (the ★350 → ★500 rung)")
	check(kept, "a success puts the new piece on at +0, a fail keeps the piece")
	check(items_ok, "the ★350 piece a world player wears is a valid item of the set")
	WorldGear.clear()


## The guild-war roster's full-set mark: off the gear really worn (WorldPlayers.full_set_text).
func _full_set_mark() -> void:
	var t := float(WorldPlayers.START_UNIX) + 40.0 * 86400.0
	var marked := {}
	var wrong := 0
	var progress_only := 0
	var looked := 0
	for i in range(0, WorldPlayers.size(), 2):
		var s := WorldPlayers.state(i, t)
		var cls := String(s["class"])
		var equip := WorldPlayers.equip(s)
		var want := 0
		var divine := 0
		for slot in equip:
			if DivineGearData.is_item(equip[slot]) and String(equip[slot].get("star_class", equip[slot].get("class", ""))) == cls:
				divine += 1
		if divine >= 6:
			want = DivineGearData.STARS
		if SetGearData.worn_count(equip, cls) >= 6:
			want = SetGearData.STARS
		if Star350Gear.worn_count(equip, cls) >= 6:
			want = Star350Gear.STARS
		if Star500Gear.worn_count(equip, cls) >= 6:
			want = Star500Gear.STARS
		var gods := ChaturGear.worn_count(equip, cls) >= SetBonus.PIECES
		var text := WorldPlayers.full_set_text(s)
		var expect := "ชุด%sครบ" % ChaturGear.TAG if gods else "" if want == 0 else ("ชุดเทพครบ" if want == DivineGearData.STARS else "ชุด★%d ครบ" % want)
		looked += 1
		if text != expect:
			wrong += 1
			if wrong <= 3:
				printerr("full set mark of %s: %s, worn says %s" % [s.name, text, expect])
		marked[text] = int(marked.get(text, 0)) + 1
		if bool(s.get("divine", false)) and want == 0:
			progress_only += 1
	print("star350_gear_test full-set marks at day 40 (%d looked at): %s; %d with the divine progress flag but no full set worn" % [looked, str(marked), progress_only])
	check(wrong == 0, "the mark matches the gear worn for every player (%d wrong)" % wrong)
	check(marked.size() >= 2, "both marked and unmarked players (%s)" % str(marked))


## A ★350+ keeper now and then lays a ชุดมังกรฟ้า piece on its stall; a ★349 keeper never.
func _stall() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 3501
	var found := 0
	var below := 0
	for n in 20000:
		var slot: String = Star350Gear.SLOTS[n % Star350Gear.SLOTS.size()]
		if Star350Gear.is_item(StallStock.find(r, Game.MAX_LEVEL, 400, slot, 4, &"warrior", "weapon")):
			found += 1
		if Star350Gear.is_item(StallStock.find(r, Game.MAX_LEVEL, 349, slot, 4, &"warrior", "weapon")):
			below += 1
	print("star350_gear_test stall: %d ★350 pieces in 20000 finds at ★400, %d at ★349" % [found, below])
	check(found > 40 and found < 250, "a ★400 keeper stocks ★350 pieces now and then (%d / 20000)" % found)
	check(below == 0, "a ★349 keeper never does (%d)" % below)
	var piece := Star350Gear.item("mage", "helm")
	check(piece.has("name") and ItemData.name_of(piece).begins_with("★350"), "a stall piece shows its ★350 name")
	check(String(SkyIsleData.drop_text()).contains("ชุด 350 ดาว"), "the isle stele names the ★350 set")
