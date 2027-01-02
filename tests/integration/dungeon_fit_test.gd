extends Node
## The dungeons fitted to the hero's stage (DungeonPay, RaidData, DungeonData, TowerData) and
## the wave arena taken away: what each stage gets, goods never fewer than before, worth the time
## against hunting (HuntWorth); the tomb's and the tower's exchanges (prices, gates, the
## week's plain price and the dearer ones after it, nothing spent on a refusal, no piece as good as its stage's best); a save
## from the arena's days; nothing in the game that speaks of the arena or leads there.
##   godot --headless --path . res://tests/integration/dungeon_fit_test.tscn

var checks := 0
var failures := 0
var open_at := float(MapPlan.OPEN_UNIX) + 3600.0
var before := float(MapPlan.OPEN_UNIX) - 3600.0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", message)


func _ready() -> void:
	Game.set_process(false)
	WorldEvents.festival_enabled = false
	Game.new_profile(&"warrior", "Fit QA", {"gender": 0})
	_rewards()
	_tomb_shop()
	_tower()
	_old_save()
	_achievements()
	_no_arena()
	await _screens()
	print("DUNGEON FIT: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _hero(level: int, stars: int) -> void:
	Game.profile.level = level
	Game.paragon()["level"] = stars


func _rng(n: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = n
	return rng


# --- What a clear pays --------------------------------------------------------------------

func _rewards() -> void:
	var stages := [[30, 0, 0], [99, 0, 0], [100, 1, 1], [100, 199, 1], [100, 200, 2], [100, 299, 2], [100, 300, 3], [100, 499, 3], [100, 500, 4]]
	for s in stages:
		check(DungeonPay.stage_of(s[0], s[1]) == s[2], "Lv.%d ★%d is stage %d" % [s[0], s[1], s[2]])
	var poor: PackedStringArray = []
	for s in [[30, 0], [45, 0], [70, 0], [99, 0], [100, 0], [100, 1], [100, 49], [100, 50], [100, 120], [100, 199], [100, 200], [100, 249], [100, 250], [100, 299], [100, 300], [100, 420], [100, 499], [100, 500]]:
		_hero(s[0], s[1])
		for first in [true, false]:
			var old := RaidData.old_goods(s[1], first)
			var now := RaidData.goods_for(s[0], s[1], first, open_at)
			for id in old:
				if float(now.get(id, 0.0)) < float(old[id]):
					poor.append("raid ★%d %s" % [s[1], id])
			check(RaidData.goods_for(s[0], s[1], first, before) == old, "before the opening the raid pays its old table (★%d)" % s[1])
			var a := RaidData.amounts(s[0], s[1], first, before)
			var b := RaidData.amounts(s[0], s[1], first, open_at)
			if int(b.gold) < mini(int(a.gold), int(minf(1e12, RaidData.COIN_TOP[DungeonPay.stage_of(s[0], s[1])][0 if first else 1]))) or int(b.exp) < int(a.exp):
				poor.append("raid ★%d coins/EXP" % s[1])
			# Every roll holds at least the sure part of the table.
			for k in 6:
				var paid := RaidData.rewards(s[0], s[1], first, _rng(k), open_at)
				for id in now:
					if ItemData.JEWELS.has(id) and HuntWorth.count_of(paid.items, id) < int(floor(float(now[id]))):
						poor.append("raid ★%d rolled %s" % [s[1], id])
				for item in paid.items:
					check(Game._valid_item(JSON.parse_string(JSON.stringify(item))), "the raid's %s is a well-formed item" % ItemData.name_of(item))
					var cls := String(item.get("class", "")) if item.get("kind", "") != "equip" else ItemData.gear_class(item)
					check(cls in ["", "warrior"], "gear and books are the hero's own class (%s)" % cls)
		if s[0] >= 100 and s[1] >= DungeonData.MIN_STARS:
			var now := DungeonData.goods_for(s[0], s[1], open_at)
			for id in DungeonData.OLD_GOODS:
				if float(now.get(id, 0.0)) < float(DungeonData.OLD_GOODS[id]):
					poor.append("tomb ★%d %s" % [s[1], id])
			var a := DungeonData.amounts(s[0], s[1], before)
			var b := DungeonData.amounts(s[0], s[1], open_at)
			if int(b.gold) < mini(int(a.gold), int(minf(1e12, DungeonData.COIN_TOP[DungeonPay.stage_of(s[0], s[1])]))) or int(b.exp) < int(a.exp):
				poor.append("tomb ★%d coins/EXP" % s[1])
			check(int(DungeonData.rewards(s[0], s[1], true, _rng(1), open_at).scales) == DungeonData.FIRST_WEEK_SCALES, "the week's first clear keeps its scales")
	check(poor.is_empty(), "nothing but the coins over the top is paid less than before (%s)" % ", ".join(poor))
	# What the stage is for.
	var has := func(level: int, stars: int, first: bool, id: String) -> bool: return RaidData.goods_for(level, stars, first, open_at).has(id)
	check(has.call(40, 0, true, "gear") and has.call(40, 0, true, "book"), "levelling: gear and a skill book")
	check(has.call(100, 80, true, "gear") and has.call(100, 80, true, "feather"), "★1-199: star gear and feathers")
	check(has.call(100, 210, true, "set_core") and has.call(100, 210, true, "lotus_scale") and not has.call(100, 210, true, "heaven_core"), "★200-299: the 250★ set's core and lotus scales")
	check(has.call(100, 350, true, "heaven_core") and not has.call(100, 350, true, "chatur_core"), "★300-499: แก่นเทวาลัย")
	check(has.call(100, 500, true, "chatur_core") and has.call(100, 500, false, "chatur_core"), "★500: แก่นจตุรเทพ")
	var star := DungeonPay.gear(100, 120, &"warrior", _rng(3))
	check(int(star.star_tier) == 150, "a ★120 hero's star gear is its map's tier (%s)" % star.get("name", ""))
	# Worth the time: a day's two raids, and a tomb, against the same minutes of hunting.
	for s in [[30, 0], [60, 0], [95, 0], [100, 20], [100, 100], [100, 180], [100, 220], [100, 270], [100, 299], [100, 320], [100, 450], [100, 499], [100, 500]]:
		_hero(s[0], s[1])
		var hunted := HuntWorth.hunt(s[0], s[1], RaidData.RUN_MINUTES, &"warrior", 1500)
		var worth := 0.0
		for k in 40:
			worth += (HuntWorth.pay(RaidData.rewards(s[0], s[1], true, _rng(k), open_at)) + HuntWorth.pay(RaidData.rewards(s[0], s[1], false, _rng(k + 50), open_at))) / 80.0
		var ratio := worth / float(hunted.gold)
		check(ratio >= 1.3 and ratio <= 2.3, "Lv.%d ★%d: a raid is worth x%.2f its minutes of hunting" % [s[0], s[1], ratio])
		if s[1] >= DungeonData.MIN_STARS:
			var tomb := 0.0
			for k in 40:
				tomb += HuntWorth.pay(DungeonData.rewards(s[0], s[1], false, _rng(k), open_at)) / 40.0
			tomb /= float(hunted.gold)
			check(tomb >= 1.3 and tomb <= 2.6, "★%d: a tomb is worth x%.2f its minutes of hunting" % [s[1], tomb])
		var xp := float(RaidData.amounts(s[0], s[1], true, open_at).exp) / float(hunted.exp)
		check(xp > 1.5 and xp < 2.5, "Lv.%d ★%d: and x%.2f its EXP" % [s[0], s[1], xp])
	# A claimed clear pays by the table of the moment it is claimed, once.
	_hero(100, 320)
	Game.profile.flags[RaidData.F_OPEN] = "x#1"
	WorldPresence.clock_offset = open_at - WorldPlayers.now()
	var cores := Game.jewel_count("heaven_core")
	var paid := RaidData.claim(_rng(5))
	check(int(paid.exp) > 0 and Game.jewel_count("heaven_core") == cores + 2 and RaidData.claim(_rng(6)).is_empty(), "a ★320 first clear puts two heaven cores in the bag, once")


# --- The dragon tomb's exchange ----------------------------------------------------------

func _tomb_shop() -> void:
	check(DungeonData.shop(before).size() == 4 and DungeonData.shop(open_at).size() == 14, "the later goods come on the shelf with the plan")
	var old := {"charm": 12, "fang": 10, "feather": 3, "chaos": 2}
	for id in old:
		check(int(DungeonData.shop_entry(id).cost) == old[id] and DungeonData.shop(open_at).has(DungeonData.shop_entry(id)), "%s is still sold at %d" % [id, old[id]])
	var last := {}
	for stars in [120, 250, 400]:
		for kind in ["charm_%d" % stars, "fang_%d" % stars]:
			var e := DungeonData.shop_entry(kind)
			var slot := String(e.slot)
			var best: Dictionary = {120: StarProgression.tier_stats(slot, 100, StarProgression.MYTHIC_ROLL_MIN), 250: SetGearData.stats_for("warrior", slot), 400: Star350Gear.stats_for("warrior", slot)}[stars]
			for k in 12:
				var piece := DungeonData.gear(kind, _rng(k))
				# (A small number may round to the same; the slot's own stat is always less.)
				for key in best:
					check(float(piece.stats.get(key, 0.0)) <= snappedf(float(best[key]), 0.001), "%s: its %s is not above the best of its stage (%s, %s)" % [kind, key, piece.stats.get(key, 0), best[key]])
				var own := "atk" if slot == "ring" else "hp"
				check(float(piece.stats[own]) < float(best[own]), "%s: its %s stays under it (%s < %s)" % [kind, own, piece.stats[own], best[own]])
				if last.has(slot):
					var main := "atk" if slot == "ring" else "hp"
					check(float(piece.stats[main]) > float(last[slot].stats[main]), "%s is better than the tier under it" % kind)
			var piece := DungeonData.gear(kind, _rng(1))
			last[slot] = piece
			check(DungeonData.is_gear(piece) and int(piece.level) == 100 + stars and piece["class"] == "", "%s is dungeon gear for any class at ★%d" % [kind, stars])
			# It stays what it is through a save.
			var back: Dictionary = JSON.parse_string(JSON.stringify(piece))
			check(Game._valid_item(back), "%s is a well-formed item" % kind)
			Game._repair_item(back)
			check(int(back.level) == 100 + stars and float(back.stats.hp) == float(piece.stats.hp), "%s keeps its level and stats through a save (%d)" % [kind, int(back.level)])
			_hero(100, stars)
			check(not Game.equip_problem(piece).contains("ดาว"), "a ★%d hero may wear %s" % [stars, kind])
			_hero(100, stars - 1)
			check(Game.equip_problem(piece).contains("ดาว"), "a ★%d hero may not" % (stars - 1))
	Game.profile.inv = [ItemData.jewel(DungeonData.SCALE, 20)]
	_hero(100, 199)
	check(DungeonData.buy("core", _rng(1)).is_empty() and DungeonData.scales() == 20, "a set core waits for ★200, and nothing is spent")
	_hero(100, 200)
	check(not DungeonData.buy("core", _rng(1)).is_empty() and DungeonData.scales() == 16 and Game.jewel_count("set_core") == 1, "at ★200 four scales buy one")
	check(DungeonData.buy("lotus", _rng(1), before).is_empty() and DungeonData.scales() == 16, "not before the plan opens")
	for e in DungeonData.SHOP_LATER:
		if String(e.kind) == "jewel":
			check(ItemData.sell_price(DungeonData.shop_item(String(e.id), _rng(1))) <= ItemData.sell_price(ItemData.jewel(DungeonData.SCALE, int(e.cost))), "%s is no way to sell scales dearer" % e.id)
	_hero(100, 260)
	var order := DungeonData.shop_for(260, open_at)
	check(String(order[0].id) == "charm_250" and DungeonData.need_stars(order[-1]) > 260 and order.size() == 14, "a ★260 hero sees its own ring and amulet first, what it can't buy yet last")


# --- The tower's exchange ----------------------------------------------------------------

func _tower() -> void:
	_hero(100, 260)
	Game.profile.inv = []
	Game.profile["tower"] = {"best": 25, "shards": 1000, "runs": 9}
	check(TowerData.COST_GEAR == 60 and TowerData.COST_REROLL == 40 and Game.tower_buy("gear").begins_with("ok:") and int(Game.tower().shards) == 940, "the old offers stand at their prices")
	check(TowerData.offers_for(260, before).is_empty() and TowerData.exchange("lotus", _rng(1), before) != "" and int(Game.tower().shards) == 940, "no new offer before the plan opens")
	check(Game.tower_buy("lotus").begins_with("ok:") and int(Game.tower().shards) == 860 and Game.jewel_count("lotus_scale") == 1, "a lotus scale for 80 shards")
	check(Game.tower_buy("core").contains("ชั้น 30") and int(Game.tower().shards) == 860, "a set core asks for floor 30 first")
	Game.tower()["best"] = 62
	check(Game.tower_buy("chatur").contains("ดาว 500"), "แก่นจตุรเทพ asks for ★500")
	check(Game.tower_buy("star_gear") == "ไม่มีสินค้านี้", "star gear is not sold to a hero past ★250")
	for k in 3:
		check(Game.tower_buy("core").begins_with("ok:"), "set core %d of the week" % (k + 1))
	check(TowerData.price("core") == 300 and Game.tower_buy("core").begins_with("ok:") and Game.jewel_count("set_core") == 4 and int(Game.tower().shards) == 110, "the fourth of the week costs twice: no limit to the exchange")
	check(TowerData.price("core") == 450 and Game.tower_buy("core").contains("450") and Game.jewel_count("set_core") == 4 and int(Game.tower().shards) == 110, "the fifth three times, and nothing is spent on a refusal")
	check(TowerData.price("core", WorldPresence.clock() + 7.0 * 86400.0) == 150, "next week it is at its plain price again")
	# The counters live through a save and broken ones are put right.
	var back := Game._repair(JSON.parse_string(JSON.stringify(Game.profile)))
	check(int(back.tower.wk_core) == 4 and int(back.tower.shards) == 110 and int(back.tower.best) == 62, "the week's counters are saved")
	Game.tower()["wk_core"] = -5
	check(TowerData.taken("core") == 0, "a broken counter gives no extra")
	Game.tower()["wk_core"] = 3
	Game.tower()["shards"] = 10
	check(Game.tower_buy("jewels").contains("ไม่พอ") and int(Game.tower().shards) == 10, "too few shards buy nothing")
	# A full bag: nothing is spent.
	Game.tower()["shards"] = 100
	while Game.inventory_free() > 0:
		Game.profile.inv.append(ItemData.generate(5, &"warrior", Game.rng))
	check(Game.tower_buy("jewels").contains("กระเป๋า") and int(Game.tower().shards) == 100, "a full bag spends nothing")
	Game.profile.inv = []
	_hero(100, 120)
	check(Game.tower_buy("star_gear").begins_with("ok:") and int(Game.profile.inv[0].star_tier) == 150 and String(Game.profile.inv[0]["class"]) == "warrior", "a ★120 hero's chest holds its tier's star gear of its class")


# --- A save from the arena's days --------------------------------------------------------

func _old_save() -> void:
	var old: Dictionary = Game.profile.duplicate(true)
	old["zone"] = "arena"
	old["level"] = 70
	old["paragon"] = {"level": 0, "exp": 0}
	old["flags"] = {"arena_day": "2026-12-30", "arena_clears": 7, "raid_clears": 4}
	old["ach"] = {"arena1": true}
	old["gold"] = 12345
	old = JSON.parse_string(JSON.stringify(old))
	check(Game._valid_profile(old), "a save from the arena is a good save")
	var now := Game._repair(old)
	check(String(now.zone) == "town", "and wakes in the village (%s)" % now.zone)
	check(int(now.flags.arena_clears) == 7 and String(now.flags.arena_day) == "2026-12-30" and bool(now.ach.arena1) and int(now.gold) == 12345, "with its wins, its achievement and its coins")


func _achievements() -> void:
	var rows := GoalsData.ACHIEVEMENTS.filter(func(a): return a.id in ["arena1", "arena10"])
	check(rows.size() == 2 and int(rows[0].reward.gold) == 1500 and int(rows[1].reward.gold) == 30000, "both achievements stand with their coins")
	Game.profile.flags = {"arena_clears": 7, "raid_clears": 2}
	Game.profile.ach = {"arena1": true}
	check(Game.achievement_value("party_clears") == 9, "arena wins and raids count together")
	Game.check_achievements()
	check(not Game.profile.ach.has("arena10"), "nine are not ten")
	Game.profile.flags[RaidData.F_OPEN] = "x#2"
	var gold := int(Game.profile.gold)
	var paid := RaidData.claim(_rng(9))
	check(Game.profile.ach.has("arena10") and int(Game.profile.gold) >= gold + int(paid.gold) + 30000, "the tenth, a raid, pays the second one")


# --- Nothing leads to the arena ------------------------------------------------------------

func _no_arena() -> void:
	check(not ZoneData.ZONES.has(&"arena"), "the arena is no zone")
	check(Zone._villagers().all(func(v): return String(v[0]) != "arena"), "no one in the village keeps it")
	check(not TownGuide.SERVICES.has("arena") and TownGuide.VIEWS.has("arena"), "the town guide knows the quarter, not the arena")
	for group in TownMapScreen.GROUPS:
		check(not (group[1] as Array).has("arena"), "the town map does not list it")
	check(not ResourceLoader.exists("res://audio/music/arena.ogg") and not ResourceLoader.exists("res://assets/ui/loading/arena.webp"), "its music and its loading picture are gone")
	check(TownPlan.district("arena").name == "ลานประลองและปราสาทกิลด์" and ZoneData.ZONES.has(&"pvp"), "the castle quarter and the ranked coliseum stay")
	# No word of it in any script of the game.
	var said: PackedStringArray = []
	_scan("res://", said)
	check(said.is_empty(), "nothing speaks of it: %s" % ", ".join(said))


func _scan(path: String, said: PackedStringArray) -> void:
	for dir in DirAccess.get_directories_at(path):
		if dir.begins_with(".") or (path == "res://" and dir in ["tests", "tools", "hosting", "docs", "node_modules"]):
			continue
		_scan(path.path_join(dir), said)
	for file in DirAccess.get_files_at(path):
		if not file.ends_with(".gd"):
			continue
		var text := FileAccess.get_file_as_string(path.path_join(file))
		for word in ["สนามประลอง", "go(&\"arena\"", "_arena_wave"]:
			if text.contains(word):
				said.append("%s (%s)" % [file, word])


# --- The keepers' screens --------------------------------------------------------------------

func _screens() -> void:
	_hero(100, 320)
	Game.tower()["best"] = 45
	Game.tower()["shards"] = 500
	var raid := RaidScreen.new()
	add_child(raid)
	raid.open_lobby()
	var text := _text(raid)
	check(text.contains("★300–499") and text.contains("แก่นเทวาลัย x2") and text.contains("★500"), "the raid's keeper shows this stage's pay and the next one's")
	raid.close_screen()
	var tomb := DungeonScreen.new()
	add_child(tomb)
	tomb.open_lobby()
	check(_text(tomb).contains("★300–499") and _text(tomb).contains("เครื่องรางมังกรทอง"), "the tomb's keeper shows the pay and what the scales buy")
	tomb.open_lobby("shop")
	check(_text(tomb).contains("เครื่องรางมังกรสวรรค์") and _text(tomb).contains("ต้อง ★400"), "its shop shows the next tier and what it asks")
	tomb.close_screen()
	var tower := TowerScreen.new()
	add_child(tower)
	tower.open_lobby()
	check(_text(tower).contains("แก่นเทวาลัย x1") and _text(tower).contains("180 ผลึก") and _text(tower).contains("ต้อง ★500"), "the tower's keeper sells this stage's goods")
	tower.close_screen()
	await get_tree().process_frame


func _text(root: Node) -> String:
	var out := ""
	for node in root.find_children("*", "", true, false):
		if node is Label or node is Button:
			out += String(node.text).replace("\u200a", "").replace("\u200b", "") + "\n"
	return out
