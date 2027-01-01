extends Node
## Opening and closing a screen must not leave anything behind: every menu tab, the forge,
## the shop, storage, skill trainer, warp map, town map, the duel / guild-war / tower lobbies and the
## elder's dialogue are opened and closed many times in town, and the town must keep the
## same number of nodes and objects as after the first (warm-up) pass.
##   godot --headless --path . res://tests/integration/ui_reopen_leak_test.tscn
const PASSES := 6
const NODE_TOLERANCE := 4
const OBJECT_TOLERANCE := 12

var main: Node
var failures: Array[String] = []
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("FAIL: ", message)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Effects a screen plays (the healer's glow) end within a couple of seconds.
func _settle() -> void:
	# Longer than a toast lives (ToastLayer: fade in, LIFETIME, fade out), so a toast that a
	# timed check (achievements, the daily pass, the league) raised mid-pass is gone before
	# the count and is never mistaken for a leak.
	await get_tree().create_timer(maxf(2.5, 0.12 + ToastLayer.LIFETIME + 0.3 + 0.4)).timeout
	await _frames(4)
	# A toast a timer raised during that wait (a quest or event notice) would still be on
	# screen at the count: wait for every toast to fade before counting.
	for n in 60:
		if _toasts() == 0:
			break
		await get_tree().create_timer(0.25).timeout
	await _frames(2)


func _toasts() -> int:
	var count := 0
	for node in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if node is ToastLayer and (node as ToastLayer)._stack != null:
			count += (node as ToastLayer)._stack.get_child_count()
	return count


func _counts() -> Vector2i:
	return Vector2i(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_COUNT)))


func _ready() -> void:
	GameSettings.load_settings()
	# The clock-driven server announcements (the rare dragon's window, the world players'
	# isle jackpots) would add a banner and chat lines mid-count whenever one falls due.
	Announcer.ticking = false
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await _frames(3)
	Game.delete_save()
	Game.new_profile(&"warrior", "UI", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.profile.gold = 1000000
	Game.add_item(ItemData.potion("hp_xxl", 20))
	for slot in ItemData.SLOTS:
		Game.profile.equip[slot] = StarProgression.item(&"warrior", 100, slot, Game.rng)
	Game.fill_loadout()
	# The guild league's once-a-season toast (Game._process, after 30 s) would otherwise
	# land inside whichever screen is being measured then: announce it now.
	GuildLeague.tick()
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	await main.go(&"town", true)
	await _frames(10)
	# (The villagers far from the start are dressed a step at a time once the hero is in, and
	# the townsfolk after them: all of it before the counting.)
	for i in 6000:
		if main.zone._wardrobe.is_empty():
			break
		await _frames(1)
	check(main.zone._wardrobe.is_empty(), "every villager is dressed")
	# Effect materials are held in a bounded ring (MaterialKeeper) so their shaders stay
	# compiled; fill it first, or the healer's glow would read as growth.
	for i in MaterialKeeper.RING_SIZE + 8:
		VfxKit._glow(Color.WHITE, 1.0)
	# Game._process works out the next guild war's line-ups (GuildWarData.warm_sides, ~200
	# cached world-player objects) and the maze's week (MazeWar.warm) a little a frame for
	# the first seconds in town: finish both now, or that bounded warm-up would read as
	# growth of whichever screen is measured first.
	for i in 10000:
		if GuildWarData.warm_sides(1000000) and MazeWar.warm(1000000):
			break
	var screens := _screens()
	for name in screens.keys():
		var action: Callable = screens[name]
		await action.call()
		await _settle()
		var before := _counts()
		var stray := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
		var t0 := Time.get_ticks_usec()
		for i in PASSES:
			await action.call()
		var ms := float(Time.get_ticks_usec() - t0) / 1000.0 / PASSES
		await _settle()
		var after := _counts()
		print("%-22s nodes %+d objects %+d over %d passes, %.0f ms per open+close" % [name, after.x - before.x, after.y - before.y, PASSES, ms])
		check(after.x - before.x <= NODE_TOLERANCE, "%s: %d nodes left behind after %d open/close passes" % [name, after.x - before.x, PASSES])
		check(after.y - before.y <= OBJECT_TOLERANCE, "%s: %d objects left behind after %d open/close passes" % [name, after.y - before.y, PASSES])
		stray = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) - stray
		check(stray <= 0, "%s: %d nodes outside the tree after %d passes" % [name, stray, PASSES])
	# Every map has its mark on the picture, and every challenge its tile.
	main.warp.open_warp()
	check(main.warp.map.boxes.size() == WarpScreen.destinations().size(), "every place of the warp map has its mark (%d)" % main.warp.map.boxes.size())
	main.warp.show_view("trial")
	check(main.warp._tile_of.size() == WarpChallenges.ORDER.size(), "every challenge has its tile (%d)" % main.warp._tile_of.size())
	main.warp.close_warp()
	await _esc_closes()
	print("UI REOPEN LEAK: %d checks, %d failures" % [checks, failures.size()])
	if failures.is_empty():
		print("PASS")
	get_tree().quit(1 if failures.size() > 0 else 0)


func _esc() -> void:
	var press := InputEventAction.new()
	press.action = &"ui_cancel"
	press.pressed = true
	get_viewport().push_input(press)
	await _frames(2)


## Esc closes what is on top: a question first (as "ยกเลิก"), then the screen under it.
func _esc_closes() -> void:
	main.menu.open_menu(&"inventory")
	var answers: Array[bool] = []
	var ask := func(): answers.append(await ModalDialog.confirm(main.menu, "?", "?"))
	ask.call()
	await _frames(2)
	await _esc()
	check(answers == [false] and main.menu.is_open, "Esc answers the question with no, the menu stays (%s)" % [answers])
	await _esc()
	check(not main.menu.is_open, "Esc closes the menu")
	main.warp.open_warp()
	await _frames(2)
	await _esc()
	check(not main._screen_open(), "Esc closes the warp map")
	main.town_map.open_map(main.zone)
	await _frames(2)
	await _esc()
	check(not main._screen_open(), "Esc closes the town map")
	await _esc()
	check(not main._screen_open(), "with nothing open it does nothing")


func _screens() -> Dictionary:
	var out := {}
	for tab in GameMenu.TABS + GameMenu.EVENT_PAGES:
		var id := StringName(tab[0])
		out["menu:%s" % id] = func():
			main.menu.open_menu(id)
			await _frames(2)
			main.menu.close_menu()
			await _frames(2)
	out["menu:all tabs"] = func():
		for tab in GameMenu.TABS + GameMenu.EVENT_PAGES:
			main.menu.open_menu(StringName(tab[0]))
			await _frames(2)
		main.menu.close_menu()
		await _frames(2)
	out["forge"] = func():
		main.menu.forge_mode = true
		main.menu.open_menu(&"inventory")
		await _frames(2)
		main.menu.close_menu()
		main.menu.forge_mode = false
		await _frames(2)
	for pair in [["shop", main.shop, "open_shop", "close_shop"], ["storage", main.storage, "open_storage", "close_storage"],
			["trainer", main.trainer, "open_trainer", "close_trainer"], ["warp", main.warp, "open_warp", "close_warp"],
			["pvp lobby", main.pvp_screen, "open_lobby", "close_screen"], ["guild war lobby", main.guildwar_screen, "open_lobby", "close_screen"], ["guild war party", main.guildwar_screen, "open_party", "close_screen"],
			["tower lobby", main.tower_screen, "open_lobby", "close_screen"], ["game registry", main.registry, "open_screen", "close_screen"],
			["guild registrar", main.guild_screen, "open_screen", "close_screen"]] :
		var screen: Object = pair[1]
		var open_name: String = pair[2]
		var close_name: String = pair[3]
		out[pair[0]] = func():
			screen.call(open_name)
			await _frames(2)
			screen.call(close_name)
			await _frames(2)
	out["town map"] = func():
		main.town_map.open_map(main.zone)
		await _frames(2)
		main.town_map.choose("at_lake")
		await _frames(2)
		main.town_map.close_screen()
		await _frames(2)
	for role in ["elder", "job", "party", "daily", "storage", "skill", "arena", "forge", "healer"]:
		out["npc:%s" % role] = func():
			main._on_npc(role)
			await _frames(2)
			if main.dialog.is_open:
				main.dialog.close()
			await _frames(2)
	return out
