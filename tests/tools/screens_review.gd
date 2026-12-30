extends Node
## Every screen of the game, one after another, for one hero and one canvas: a PNG of each
## (and of each long list scrolled to its end) and a layout audit in words. The audit prints
##   CUT      a label or button whose text does not fit it
##   OUT      something to tap or read that leaves the screen (or the phone's safe area)
##   COVER    a button under another button
##   SMALL    a button less than [constant TAP] canvas units high or wide
##   TINY     text below [constant TINY_FONT]
##   SPILL    a text or a button that stands outside the panel it belongs to
##   LOST     a line of a wrapped text that the engine leaves out, as a browser wraps it
##   SPLIT    a wrapped text cut inside a word (no space for a whole line)
##   GLYPH    a character no font of the game has (a white square on a phone)
## and every text seen goes into <out>/<tag>_texts.txt for reading.
##   xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/screens_review.tscn -- <out_dir> <poor|mid|top> <phone|small|plus|ipad|desk> [filter,filter] [nopic]
## The editor program wraps Thai with a dictionary that the web engine does not have, so LOST
## and SPLIT say what a phone shows only with a Godot whose break data is hidden (a copy of the
## program with "icudt75l/brkitr/" renamed inside); with the dictionary they are not asked.
## Headless it does the audit without pictures. With a fresh XDG_DATA_HOME: it writes saves.

## Canvas sizes (720 logical px on the short side): 844x390 and 932x430 with a notch and a
## home bar, 667x375, an iPad, a desktop window.
const CANVAS := {"phone": Vector2i(1558, 720), "small": Vector2i(1280, 720), "plus": Vector2i(1560, 720), "ipad": Vector2i(1280, 960), "desk": Vector2i(1280, 720)}
const INSETS := {"phone": Vector4(87, 0, 87, 39), "plus": Vector4(99, 0, 99, 35)}
const TAP := 44.0
const TINY_FONT := 14

var out_dir := "user://screens"
var tier := "mid"
var shape := "phone"
var filters: PackedStringArray = []
var pictures := true
var main: Node
var _n := 0
var _texts := {}
var _seen := {}
var _problems := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	WorldPlayers.persist = false
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: out_dir = args[0]
	if args.size() > 1: tier = args[1]
	if args.size() > 2: shape = args[2]
	if args.size() > 3 and args[3] != "": filters = args[3].split(",", false)
	pictures = DisplayServer.get_name() != "headless" and not args.has("nopic")
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = CANVAS[shape]
	if DisplayServer.get_name() == "headless":
		get_window().content_scale_size = Vector2i(1280, 720)
	GameSettings.load_settings()
	var days: float = {"poor": 0.4, "mid": 6.4, "top": 40.4}[tier]
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + days * 86400.0 - WorldPlayers.now()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await _wait(0.4)
	await _title_screens()
	_make_hero()
	if is_instance_valid(main.title_screen):
		main.title_screen.queue_free()
	main.title_screen = null
	if main.class_screen != null:
		main.class_screen.queue_free()
		main.class_screen = null
	main.hud.visible = true
	Game.playing = true
	await main.go(&"town", true)
	await _wait(0.6)
	get_viewport().disable_3d = true
	# Nobody walks in on the pictures (tutorial hints, invitations of world players).
	for step in _steps():
		if not _wanted(String(step[0])):
			continue
		(step[1] as Callable).call()
		await _frames(4)
		await _shoot(String(step[0]))
		if step.size() > 3:
			for more in step[3]:
				(more[1] as Callable).call()
				await _frames(4)
				await _shoot("%s_%s" % [step[0], more[0]])
		(step[2] as Callable).call()
		await _frames(2)
	_write_texts()
	print("screens_review %s %s: %d problems, %d pictures" % [tier, shape, _problems, _n])
	get_tree().quit()


func _wanted(name: String) -> bool:
	if filters.is_empty():
		return true
	for f in filters:
		if name.begins_with(f):
			return true
	return false


# --- The hero ---------------------------------------------------------------------------

func _make_hero() -> void:
	var cls := &"archer" if tier == "poor" else (&"priest" if tier == "mid" else &"darklord")
	var who := "จิ้ว" if tier == "poor" else ("ปิ่นแก้วเทวีน้อย" if tier == "mid" else "ผู้กล้าแห่งรัตน")
	Game.slot = 1
	Game.new_profile(cls, who.left(14), FaceKit.default_look())
	var p: Dictionary = Game.profile
	Game.rng.seed = 7
	if tier == "poor":
		p["level"] = 4
		p["gold"] = 37
		Game.set_quest(QuestData.current_quest(), "active", 3)
		return
	var top := tier == "top"
	p["level"] = 100 if top else 62
	p["adv"] = JobData.ASCEND_ADV if top else JobData.adv_for_level(62)
	p["gold"] = 2113177853 if top else 184230
	p["points"] = 1234 if top else 6
	if top:
		Game.paragon().level = 500
		Game.paragon().points = 37
	preload("res://tests/integration/test_hero.gd").ready_skills()
	for skill in ClassData.pool(cls):
		if int(skill.get("level", 1)) <= int(p.level):
			p.skills[String(skill.id)] = 5 if top else 2
	for slot in ItemData.SLOTS:
		p.equip[slot] = Star500Gear.item(String(cls), String(slot)) if top else ItemData.generate(60, cls, Game.rng, 2, slot)
		if top:
			p.equip[slot]["plus"] = 15
	var bag := Game.bag_size()
	for i in (bag - 6 if top else 26):
		var c: StringName = ClassData.IDS[i % ClassData.IDS.size()] if i % 3 == 0 else cls
		Game.add_item(ItemData.generate(60 if not top else 100, c, Game.rng, i % 5, ItemData.SLOTS[i % ItemData.SLOTS.size()]))
	for j in [["purple", 7], ["pink", 3], ["chaos", 9999 if top else 1]]:
		Game.add_item(ItemData.jewel(j[0], j[1]))
	Game.profile["mounts"] = {String(MountData.ORDER[0]): MountData.MAX_LEVEL if top else 1}
	Game.profile["mount"] = String(MountData.ORDER[0])
	Game.fill_loadout()
	var stats := Game.stats_now()
	p.hp = stats.max_hp
	p.mp = stats.max_mp
	Game.gold_changed.emit(int(p.gold))


# --- The title --------------------------------------------------------------------------

func _title_screens() -> void:
	if not (_wanted("title") or _wanted("create") or _wanted("backup")):
		return
	await _frames(6)
	if _wanted("title"):
		await _shoot("title_empty")
	# Ten heroes of every kind on the circles.
	var classes: Array = ClassData.IDS.duplicate()
	for i in range(1, Game.SLOT_COUNT + 1):
		Game.slot = i
		Game.new_profile(classes[(i - 1) % classes.size()], ("นักผจญภัยคนที่ %d" % i).left(14) if i % 2 == 0 else "OmenKing", FaceKit.default_look())
		Game.profile["level"] = [1, 23, 61, 100][i % 4]
		if i % 4 == 3:
			Game.profile["level"] = 100
			Game.paragon().level = 500 if i == 3 else 250
		Game.profile["adv"] = JobData.adv_for_level(int(Game.profile.level))
		Game.save()
	Game.has_profile = false
	main._show_title()
	await _wait(1.5)
	if _wanted("title"):
		await _shoot("title_full")
		main.title_screen._select(3)
		await _frames(6)
		await _shoot("title_star500")
		main.title_screen._on_delete()
		await _wait(0.4)
		await _shoot("title_delete")
		for d in main.title_screen.get_children():
			if d is ModalDialog:
				d._close(false)
		await _frames(2)
	if _wanted("backup"):
		SaveBackup.backup_now("daily")
		SaveBackup.backup_now("manual")
		main.title_screen._on_backup()
		await _wait(0.4)
		await _shoot("backup")
		main.title_screen._backup_screen.close_screen()
	if _wanted("create"):
		main._show_class_select(1)
		await _wait(0.8)
		var pick: ClassSelect = main.class_screen
		for i in ClassData.IDS.size():
			if pick.has_method("set_class"):
				pick.call("set_class", ClassData.IDS[i])
			await _wait(0.2)
			await _shoot("create_%s" % ClassData.IDS[i])
	for i in range(1, Game.SLOT_COUNT + 1):
		Game.delete_save(i)


## Things sold to the shop, long names and big prices among them (BuybackView).
func _sold() -> void:
	Game.profile[Buyback.KEY] = []
	var cls := String(Game.class_id())
	for item: Dictionary in [ItemData.potion("hp_l", 47), ItemData.generate(92, &"mage", Game.rng, 3, "weapon"), ItemData.jewel("dragon_fragment", 1280), Star500Gear.item(cls, "weapon"), ChaturGear.item(cls, "armor")]:
		if item.kind == "equip":
			item["plus"] = 15
		Buyback.note(item, ItemData.sell_price(item))


# --- The screens ------------------------------------------------------------------------

func _steps() -> Array:
	var out: Array = []
	var menu: GameMenu = main.menu
	var shut := func(): menu.close_menu()
	out.append(["hud_town", func(): pass, func(): pass])
	for tab in GameMenu.TABS + GameMenu.EVENT_PAGES:
		var id := StringName(tab[0])
		var more: Array = []
		if id == &"inventory":
			more = [["item", func(): _pick_item(func(it): return it.get("kind", "") == "equip")], ["jewel", func(): _pick_item(func(it): return String(it.get("kind", "")) == "jewel")],
				["worn", func():
					menu._selected_index = -1
					menu._selected_slot = "weapon"
					menu._refresh_detail()], ["multi", func(): menu._set_multi_sell(true)], ["loot_rules", func():
					menu._set_multi_sell(false)
					menu._open_loot_rules()]]
			more.append(["loot_rules_mix", func():
				LootRules.recommend()
				LootRules.set_value("w100_x", LootRules.LEAVE)
				(menu.find_child("LootRulesView", true, false) as LootRulesView).open_tab("gear")])
			more.append(["loot_rules_ask", func():
				var view := menu.find_child("LootRulesView", true, false) as LootRulesView
				view.open_tab("star")
				(view.find_child("Seg_s500", true, false).get_node("Sell") as Button).pressed.emit()])
			more.append(["loot_rules_asked", func():
				for dialog in menu.find_children("*", "ModalDialog", true, false):
					dialog.queue_free()])
			for page in ["star", "wings", "potion", "jewel", "more"]:
				more.append(["loot_rules_" + page, func(): (menu.find_child("LootRulesView", true, false) as LootRulesView).open_tab(page)])
			more.append(["buyback", func():
				_sold()
				menu._open_buyback()
				(menu.find_child("BuybackView", true, false) as BuybackView)._pick(0)])
			more.append(["buyback_empty", func():
				Game.profile[Buyback.KEY] = []
				(menu.find_child("BuybackView", true, false) as BuybackView).refresh()])
		if id == &"weekly":
			more = [["pieces", func():
				var th := WeeklyCollect.theme_index(WeeklyCollect.week_of(WorldPresence.clock()))
				for k in WeeklyCollect.PIECES:
					Game.add_item(WeeklyCollect.piece(th, k, [40, 22, 14, 6, 3][k]))
				menu._rebuild()], ["all", func(): (menu.find_child("WeeklyAll_santa", true, false) as Button).pressed.emit()]]
		out.append(["menu_" + String(id), func(): menu.open_menu(id), shut, more])
	out.append(["forge", func():
		menu.forge_mode = true
		menu.open_menu(&"inventory"), shut, [["item", func(): _pick_item(func(it): return it.get("kind", "") == "equip")], ["sets", func():
			menu.set_craft_open = true
			menu._rebuild()]]])
	out.append(["stall", func():
		menu.open_menu(&"inventory")
		menu.open_stall(), shut])
	out.append(["shop", func(): main.shop.open_shop(), func(): main.shop.close_shop(), [["buyback", func():
		_sold()
		main.shop.open_buyback()
		(main.shop.find_child("BuybackView", true, false) as BuybackView)._pick(2)]]])
	out.append(["shop_stall", func(): main.shop.open_stall(3), func(): main.shop.close_shop()])
	out.append(["trainer", func(): main.trainer.open_trainer(), func(): main.trainer.close_trainer()])
	out.append(["storage", func(): main.storage.open_storage(), func(): main.storage.close_storage(), [["gold", func():
		Game.add_gold(384512900)
		Game.deposit_gold(250000000)
		main.storage._move_gold(true)]]])
	out.append(["warp", func(): main.warp.open_warp(), func(): main.warp.close_warp()])
	out.append(["town_map", func(): main.town_map.open_map(main.zone), func(): main.town_map.close_screen()])
	out.append(["town_map_view", func(): main.town_map.open_map(main.zone, "at_lake"), func(): main.town_map.close_screen()])
	out.append(["registry", func(): main.registry.open_screen(), func(): main.registry.close_screen()])
	out.append(["pvp", func(): main.pvp_screen.open_lobby(), func(): main.pvp_screen.close_screen(), [["result", func(): main.pvp_screen.show_result(
		{"won": true, "timeout": false, "opponent": "MoonlightWarrior", "opponent_level": 100, "rp_before": 980, "rp_after": 1012, "delta": 32, "gold": 125000, "exp": 98000, "streak": 12, "promoted": true, "item": "มังกรฟ้าคมดาบแห่งรัตติกาล +7"})]]])
	out.append(["tower", func(): main.tower_screen.open_lobby(), func(): main.tower_screen.close_screen(), [["result", func(): main.tower_screen.show_result(
		{"floor": 57, "cleared": 12, "new_best": true, "best": 57, "gold": 1250000, "shards": 420})]]])
	out.append(["raid", func(): main.raid_screen.open_lobby(), func(): main.raid_screen.close_screen(), [["result", func(): main.raid_screen.show_result({"cleared": true, "floor": 5, "seconds": 734,
		"paid": {}})]]])
	out.append(["dungeon", func(): main.dungeon_screen.open_lobby(), func(): main.dungeon_screen.close_screen(), [["ranking", func(): main.dungeon_screen.open_lobby("ranking")], ["exchange", func(): main.dungeon_screen.open_lobby("shop")],
		["result", func(): main.dungeon_screen.show_result({"cleared": true, "stage": 4, "seconds": 612, "classes": ClassData.IDS.slice(0, 4), "ranked": true, "fast": true, "paid": {}})]]])
	out.append(["guildwar", func(): main.guildwar_screen.open_lobby(), func(): main.guildwar_screen.close_screen(), [["party", func(): main.guildwar_screen.open_party()]]])
	out.append(["guild", func():
		main.guild_screen.view = "join"
		main.guild_screen.open_screen(), func(): main.guild_screen.close_screen()])
	out.append(["guild_roster", func(): main.guild_screen.open_roster(), func(): main.guild_screen.close_screen()])
	out.append(["guild_quests", func(): main.guild_screen.open_quests(), func(): main.guild_screen.close_screen()])
	out.append(["guild_league", func(): main.guild_screen.open_league(), func(): main.guild_screen.close_screen()])
	if tier != "poor":
		out.append(["guild_member", func():
			Game.join_guild(WorldPlayers.ALPHA)
			main.guild_screen.view = "join"
			main.guild_screen.open_screen(), func(): main.guild_screen.close_screen()])
		out.append(["guild_member_roster", func(): main.guild_screen.open_roster(), func(): main.guild_screen.close_screen()])
		out.append(["guild_member_quests", func(): main.guild_screen.open_quests(), func(): main.guild_screen.close_screen()])
		out.append(["guildwar_member", func(): main.guildwar_screen.open_lobby(), func(): main.guildwar_screen.close_screen()])
	out.append(["pet_choose", func(): main.pet_screen.open_screen(), func(): main.pet_screen.close_screen(), [["confirm", func(): main.pet_screen.ask_confirm()]]])
	out.append(["pet_mine", func():
		Game.choose_pet(String(PetData.ORDER[0]))
		main.pet_screen.open_screen(), func(): main.pet_screen.close_screen()])
	out.append(["savecode", func():
		menu.open_menu(&"settings")
		menu._open_backup(), shut])
	out.append(["online", func(): main.online_screen.open_screen(), func(): main.online_screen.close_screen()])
	out.append(["online_players", _open_online, func():
		main.online_screen.close_screen()
		Online.use_transport(null)])
	out.append(["friends", _open_friends, func(): main.friends_screen.close_screen(), [["asks", func(): main.friends_screen._turn_to("asks")], ["find", func(): main.friends_screen._turn_to("find")]]])
	out.append(["qty", func(): QtyPicker.pick(main.hud, "ขายยาเลือดเล็ก", 9999, func(n: int) -> String: return "ได้ %s เหรียญ" % PlayerStall.thousands(n * 5), "ขาย"), func(): _free_class("QtyPicker")])
	out.append(["ending", func(): main.show_ending(), func(): _free_class("EndingScreen")])
	out.append(["death", func(): main.hud.show_death(true), func(): main.hud.show_death(false)])
	out.append(["player_card", _open_player_card, func(): main.player_card.close_card()])
	out.append(["war_card", _open_war_card, func():
		Game.profile.flags.erase("gw_r_seed")
		_free_class("WarReturnCard")])
	out.append(["trade", _open_trade, func():
		main.trade_screen.close_screen()
		main.trade_screen.trade.partner = ""
		Online._players.erase("x1")])
	out.append(["news", _news, func(): pass])
	for role in _roles():
		out.append(["npc_" + role, func(): main._on_npc(role), _close_all])
	return out


## The card of someone who stands beside the hero.
func _open_player_card() -> void:
	var beside := FieldPlayer.new()
	var i := 3
	for k in WorldPlayers.ROSTER.size():
		var s := WorldPlayers.state(k, WorldPresence.clock())
		if String(s.name).length() >= 14 and int(s.guild) > 0:
			i = k
			break
	beside.setup_world(i, WorldPlayers.member(i, WorldPresence.clock()), main.zone.hero, main.zone)
	main.zone.add_child(beside)
	beside.set_process(false)
	beside.set_physics_process(false)
	beside.global_position = main.zone.hero.global_position + Vector3(2, 0, 0)
	main.player_card.open_card(beside, main.zone.hero)


func _open_war_card() -> void:
	Game.guildwar_save_checkpoint(7, 1432.0, false, [128, 96, 141, 77], 34, 12, int(WorldPlayers.now()), {"owner": 2, "teams": 4, "league": [4, 1, 2, 3]})
	add_child(WarReturnCard.new())


class Line:
	extends RefCounted
	func send_text(_text: String) -> void:
		pass
	func poll() -> Array:
		return []


## The real players online, one of them a friend and one asked.
func _open_online() -> void:
	Online.use_transport(Line.new())
	var all: Array = []
	for p in [["x1", "MoonlightWarrior", "warrior", 100, 250, "town"], ["x4", "มะลิซ้อน", "bard", 57, 0, "celestial_temple"], ["x5", "ผู้กล้าแห่งดวงดาว", "darklord", 77, 0, "town"]]:
		all.append({"id": p[0], "user": p[1], "name": p[1], "cls": p[2], "level": p[3], "stars": p[4], "zone": p[5], "look": {}, "pos": [0, 0, 0]})
	Online._dispatch({"t": "welcome", "you": {"id": "me", "user": "me"}, "players": all})
	Online._dispatch({"t": "friends", "friends": [{"id": "x1", "name": "MoonlightWarrior", "online": true}], "asks": [], "asked": [{"id": "x4", "name": "มะลิซ้อน", "online": true}]})
	main.online_screen.open_screen()


## Friends of both kinds, online and not, and requests both ways.
func _open_friends() -> void:
	var t := WorldPresence.clock()
	Game.profile.erase(Friends.KEY)
	for i in WorldPlayers.size():
		if t >= WorldPlayers.joined_at(i) and i % 5 == 0 and Friends.list().size() < 9:
			Friends.befriend(i, t)
		elif t >= WorldPlayers.joined_at(i) and i % 5 == 1 and Friends.asked().size() < 2:
			Friends.ask(i, t)
	var f := Online.friends
	f.ready_now = true
	Online._players["x1"] = Online._norm_player({"id": "x1", "name": "MoonlightWarrior", "cls": "warrior", "level": 100, "stars": 250, "zone": "celestial_temple"})
	Online._players["x4"] = Online._norm_player({"id": "x4", "name": "มะลิซ้อน", "cls": "bard", "level": 57, "zone": "town"})
	f.list = f._cards_of([{"id": "x1", "name": "MoonlightWarrior", "cls": "warrior", "level": 100, "stars": 250, "online": true}, {"id": "x2", "name": "น้องพลอย", "cls": "priest", "level": 48, "ago": 7300}])
	f.asks = f._cards_of([{"id": "x3", "name": "กล้าหาญ99", "cls": "darklord", "level": 77, "ago": 400}])
	main.friends_screen.open_screen()


func _open_trade() -> void:
	Online._players["x1"] = {"name": "MoonlightWarrior", "user": "moon"}
	var t: OnlineTrade = main.trade_screen.trade
	t._open("x1")
	for i in mini(3, Game.profile.inv.size()):
		t.mine.append((Game.profile.inv[i] as Dictionary).duplicate(true))
		t.theirs.append((Game.profile.inv[Game.profile.inv.size() - 1 - i] as Dictionary).duplicate(true))
	t.my_gold = 12500000
	t.their_gold = 987654321
	main.trade_screen.open_screen()
	main.trade_screen._rebuild()


## Everything that speaks up by itself, at once: a banner, news, a rare find, toasts, chat.
func _news() -> void:
	main.hud.show_banner("ความสำเร็จ: นักล่าบอสแห่งวิหารบัวดารา")
	Game.say("เควสต์สำเร็จ! EXP +1,250,000 เหรียญ +350,000", &"success")
	Game.say("กระเป๋าเต็ม! ขายหรือฝากของก่อนนะ", &"warning")
	Game.say("ได้รับ มังกรฟ้าคมดาบแห่งรัตติกาล +7!", &"quest")
	Game.world_chat.emit("MoonlightWarrior", "ใครว่างไปลงดันขุมนรกฝันร้ายกันบ้าง ขาดนักบวชหนึ่งคน", Color("8ff0ff"))


## Whatever a villager opened: the dialog, or straight away a screen or the menu.
func _close_all() -> void:
	main.dialog.close()
	main.menu.close_menu()
	for screen in [main.warp, main.town_map, main.tower_screen, main.raid_screen, main.dungeon_screen, main.pvp_screen, main.pet_screen, main.shop, main.storage, main.trainer, main.registry, main.guild_screen, main.guildwar_screen]:
		for how in ["close_screen", "close_warp", "close_shop", "close_storage", "close_trainer"]:
			if screen != null and screen.has_method(how):
				screen.call(how)


func _free_class(kind: String) -> void:
	for node in get_tree().root.find_children("*", "", true, false):
		var script := node.get_script() as Script
		if script != null and String(script.get_global_name()) == kind:
			node.queue_free()
	get_tree().paused = false


func _roles() -> PackedStringArray:
	var out: PackedStringArray = []
	for npc in get_tree().get_nodes_in_group("npcs"):
		if "role" in npc and not out.has(String(npc.role)):
			out.append(String(npc.role))
	for role in ["elder", "shop", "job", "storage", "skill", "registry", "arena", "guild", "guildwar", "tower", "raid", "dungeon", "pet", "daily", "warp", "forge", "sage", "maze", "reward"]:
		if not out.has(role):
			out.append(role)
	return out


func _pick_item(test: Callable) -> void:
	var inv: Array = Game.profile.inv
	for i in inv.size():
		if test.call(inv[i]):
			main.menu._selected_slot = ""
			main.menu._selected_index = i
			main.menu._refresh_detail()
			return


# --- Pictures and the audit ---------------------------------------------------------------

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _insets() -> void:
	if not INSETS.has(shape):
		return
	var v: Vector4 = INSETS[shape]
	for node in get_tree().root.find_children("*", "SafeAreaContainer", true, false):
		var safe := node as SafeAreaContainer
		safe.add_theme_constant_override("margin_left", int(v.x) + safe.min_margin)
		safe.add_theme_constant_override("margin_top", int(v.y) + safe.min_margin + safe.extra_top)
		safe.add_theme_constant_override("margin_right", int(v.z) + safe.min_margin)
		safe.add_theme_constant_override("margin_bottom", int(v.w) + safe.min_margin + safe.extra_bottom)


func _shoot(name: String) -> void:
	_insets()
	await _frames(3)
	await _settle()
	await _save(name)
	_audit(name)
	# Each long list once more, at its end.
	var lists: Array = []
	for node in get_tree().root.find_children("*", "ScrollContainer", true, false):
		var s := node as ScrollContainer
		if s.is_visible_in_tree() and s.get_v_scroll_bar().max_value > s.size.y + 4.0 and s.size.y > 60.0 and String(s.name) != "TabScroll" and not main.hud.is_ancestor_of(s):
			lists.append(s)
	if lists.is_empty():
		return
	for s in lists:
		s.scroll_vertical = 1000000
	await _frames(3)
	for s in lists:
		if is_instance_valid(s):
			s.scroll_vertical = 1000000
	await _frames(2)
	await _save(name + "_end")
	_audit(name + "_end")


## The pop-in animations done.
func _settle() -> void:
	await _wait(0.28)


func _save(name: String) -> void:
	if not pictures:
		return
	await RenderingServer.frame_post_draw
	_n += 1
	get_viewport().get_texture().get_image().save_png("%s/%s_%s_%s.png" % [out_dir, tier, shape, name])


func _say(kind: String, name: String, what: String) -> void:
	var key := "%s %s" % [kind, what]
	if _seen.has(key):
		return
	_seen[key] = true
	_problems += 1
	print("%s [%s] %s" % [kind, name, what])


## The rect of [param c] that its scroll lists let through.
func _shown_rect(c: Control) -> Rect2:
	var r := c.get_global_rect()
	var p := c.get_parent()
	while p != null:
		if p is ScrollContainer or (p is Control and (p as Control).clip_contents):
			r = r.intersection((p as Control).get_global_rect())
		p = p.get_parent()
	return r


var _dictionary := -1


## The lines of [param text] in [param width], as the engine breaks them (start, end, ...).
func _lines(text: String, font: Font, size: int, width: float, adaptive := true) -> PackedInt32Array:
	var ts := TextServerManager.get_primary_interface()
	var rid := ts.create_shaped_text()
	ts.shaped_text_add_string(rid, text, font.get_rids(), size, font.get_opentype_features())
	var out := ts.shaped_text_get_line_breaks(rid, width, 0, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_TRIM_EDGE_SPACES | (TextServer.BREAK_ADAPTIVE if adaptive else 0))
	ts.free_rid(rid)
	return out


## What a wrapped text loses, and where it is cut inside a word.
func _wraps(name: String, c: Control, text: String, font: Font, size: int, width: float) -> void:
	if width < 8.0:
		return
	if _dictionary < 0:
		_dictionary = 1 if _lines("ทดสอบการตัดคำของข้อความภาษาไทย", font, 18, 60.0, false).size() > 2 else 0
		print("WRAP the program breaks Thai %s" % ("with a dictionary: not judged" if _dictionary == 1 else "at spaces, like the web engine"))
	if _dictionary == 1:
		return
	for part in text.split("\n"):
		var lines := _lines(part, font, size, width)
		var at := 0
		for k in range(0, lines.size(), 2):
			var gap := part.substr(at, lines[k] - at)
			if gap.replace(UIUtil.HAIR, "").strip_edges() != "":
				_say("LOST", name, "\"%s\" of \"%s\" (%s, %.0f wide, %d px)" % [gap, part.left(60), c.get_class(), width, size])
			elif k > 0 and gap == "":
				_say("SPLIT", name, "\"%s|%s\" (%s, %.0f wide, %d px)" % [part.substr(maxi(0, at - 14), mini(14, at)), part.substr(at, 14), c.get_class(), width, size])
			at = lines[k + 1]
		if part.substr(at).strip_edges() != "":
			_say("LOST", name, "\"%s\" at the end of \"%s\" (%s, %.0f wide, %d px)" % [part.substr(at), part.left(60), c.get_class(), width, size])


func _in_list(c: Control) -> bool:
	var p := c.get_parent()
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


## The nearest panel a control stands on, null without.
func _panel_of(c: Control) -> PanelContainer:
	var up := c.get_parent()
	while up is Control:
		if up is PanelContainer:
			return up
		up = up.get_parent()
	return null


func _audit(name: String) -> void:
	var canvas := get_viewport().get_visible_rect()
	var v: Vector4 = INSETS.get(shape, Vector4.ZERO)
	var safe := Rect2(canvas.position + Vector2(v.x * 0.35, v.y), canvas.size - Vector2(v.x * 0.35 + v.z * 0.35, v.y + v.w * 0.5))
	# The topmost layer with something full-screen hides what is under it: only it is judged.
	var top := _top_layer()
	var buttons: Array = []
	for node in get_tree().root.find_children("*", "Control", true, false):
		var c := node as Control
		if not c.is_visible_in_tree() or _layer_of(c) < top:
			continue
		var shown := _shown_rect(c)
		if shown.size.x < 1.0 or shown.size.y < 1.0:
			continue
		var a := 1.0
		var text := ""
		var font: Font
		var size := 0
		if c is Label:
			text = (c as Label).text
		elif c is Button:
			text = (c as Button).text
		elif c is RichTextLabel:
			text = (c as RichTextLabel).get_parsed_text()
		elif c is LineEdit:
			text = (c as LineEdit).placeholder_text
		if text != "":
			font = c.get_theme_font("normal_font" if c is RichTextLabel else "font")
			size = c.get_theme_font_size("normal_font_size" if c is RichTextLabel else "font_size")
			if font == null:
				font = ThemeDB.fallback_font
				_say("GLYPH", name, "no font for \"%s\" (%s)" % [text.left(50), c.get_path()])
			if not _texts.has(text):
				_texts[text] = name
			for ch in text:
				var code := ch.unicode_at(0)
				if code >= 32 and code != 0x200a and code != 0x200b and not font.has_char(code):
					_say("GLYPH", name, "U+%04X '%s' in \"%s\"" % [code, ch, text.left(60)])
			if size < TINY_FONT:
				_say("TINY", name, "%d px \"%s\"" % [size, text.left(50)])
		if text != "" and ((c is Label and (c as Label).autowrap_mode != TextServer.AUTOWRAP_OFF) or c is RichTextLabel):
			var style := c.get_theme_stylebox("normal")
			_wraps(name, c, text, font, size, c.size.x - (style.get_minimum_size().x if style != null else 0.0))
		if c is Label:
			var l := c as Label
			if text != "" and (l.clip_text or l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING):
				var w := 0.0
				for line in l.text.split("\n"):
					w = maxf(w, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
				if l.autowrap_mode == TextServer.AUTOWRAP_OFF and w > l.size.x + 1.0:
					_say("CUT", name, "label \"%s\" needs %.0f has %.0f" % [l.text.left(70), w, l.size.x])
			if l.get_line_count() > l.get_visible_line_count() and l.text.strip_edges() != "":
				_say("CUT", name, "label shows %d of %d lines \"%s\"" % [l.get_visible_line_count(), l.get_line_count(), l.text.left(70)])
		if c is Button:
			var b := c as Button
			if b.text != "" and b.autowrap_mode == TextServer.AUTOWRAP_OFF:
				var w := 0.0
				for line in b.text.split("\n"):
					w = maxf(w, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
				var inner := b.size.x - b.get_theme_stylebox("normal").get_minimum_size().x
				if w > inner + 1.0:
					_say("CUT", name, "button \"%s\" needs %.0f has %.0f" % [b.text.left(50), w, inner])
			if b.mouse_filter != Control.MOUSE_FILTER_IGNORE and not b.disabled:
				buttons.append([b, shown])
				if b.size.x < TAP or b.size.y < TAP:
					_say("SMALL", name, "%s \"%s\" %.0fx%.0f" % [b.name if b.text == "" else "", b.text.left(40), b.size.x, b.size.y])
		if (text != "" or c is BaseButton) and not _in_list(c) and not safe.grow(1.0).encloses(shown):
			_say("OUT", name, "%s \"%s\" %s outside %s" % [c.get_class(), text.left(50).replace("\n", " / "), shown, safe])
		if (text != "" or c is BaseButton) and not _in_list(c):
			var panel := _panel_of(c)
			if panel != null and not panel.get_global_rect().grow(2.0).encloses(shown):
				_say("SPILL", name, "%s \"%s\" %s out of its panel %s" % [c.get_class(), text.left(50).replace("\n", " / "), shown, panel.get_global_rect()])
	for i in buttons.size():
		for j in range(i + 1, buttons.size()):
			var x: Rect2 = buttons[i][1]
			var y: Rect2 = buttons[j][1]
			if _layer_of(buttons[i][0]) != _layer_of(buttons[j][0]):
				continue
			var both := x.intersection(y)
			if both.size.x > 3.0 and both.size.y > 3.0 and not (buttons[i][0] as Node).is_ancestor_of(buttons[j][0]) and not (buttons[j][0] as Node).is_ancestor_of(buttons[i][0]):
				_say("COVER", name, "\"%s\" %s and \"%s\" %s" % [buttons[i][0].text.left(30), x, buttons[j][0].text.left(30), y])


func _layer_of(c: Node) -> int:
	var p := c
	while p != null:
		if p is CanvasLayer:
			return (p as CanvasLayer).layer
		p = p.get_parent()
	return 0


## The layer of the topmost screen with a dimmed or solid full-screen back (0 without).
func _top_layer() -> int:
	var canvas := get_viewport().get_visible_rect()
	var best := -1000
	for node in get_tree().root.find_children("*", "ColorRect", true, false):
		var r := node as ColorRect
		if r.is_visible_in_tree() and r.color.a > 0.4 and r.modulate.a > 0.4 and r.get_global_rect().encloses(canvas.grow(-4.0)) and r.material == null and (r.get_parent() as Node) != null and _shows(r):
			best = maxi(best, _layer_of(r))
	return best


func _shows(c: CanvasItem) -> bool:
	var p: Node = c
	while p is CanvasItem:
		if (p as CanvasItem).modulate.a < 0.4:
			return false
		p = p.get_parent()
	return true


func _write_texts() -> void:
	var file := FileAccess.open("%s/%s_%s_texts.txt" % [out_dir, tier, shape], FileAccess.WRITE)
	for text in _texts:
		file.store_line("[%s] %s" % [_texts[text], String(text).replace("\n", " / ")])
	file.close()
