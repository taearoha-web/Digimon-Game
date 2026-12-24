extends Node
## The game refreshing its own page on an iPhone (SelfRefresh): when it does (memory nearly
## full and grown, or open for long; never early, never twice in a row), where it never
## does, what it saves and hands over at a map change and on the spot, and that the page
## after it comes straight back into the map the hero was going to, at the entrance it came
## out of, with everything it had. The page itself (tools/web/session.js) is played by
## FakePage; the real one is tested in tools/test_web_session.mjs and in browsers.
##   godot --headless --path . res://tests/integration/self_refresh_test.tscn
var failures := 0
var checks := 0
## Heap reading when the page began to build its map (-1: no map).
var heap_at_build := -1.0
var main: Node
var page := FakePage.new()


## window.toonRefresh, as the game asks it.
class FakePage:
	extends RefCounted
	var trouble := ""
	var force := false
	var answer := "gone"
	var id := ""
	var job := {}
	var begun := 0
	var stored := true
	var arrivals := 0

	func problem(asked: String) -> String:
		return trouble if trouble != "files" or asked != "true" else ""

	func forced() -> String:
		var was := force
		force = false
		return "1" if was else ""

	func begin(raw: String) -> String:
		begun += 1
		job = JSON.parse_string(raw)
		# What the page reads back is what is on disk at this moment.
		stored = not (job.files as Array).is_empty()
		for file in job.files:
			stored = stored and FileAccess.get_sha256(String(file.path)) == String(file.sha256)
		return ""

	func state() -> String:
		return answer

	func cancel() -> String:
		return ""

	func back() -> String:
		return id

	func arrived() -> String:
		arrivals += 1
		return ""

	## Where the hero is, for the page after one that was closed under it.
	var note := ""

	func keep(raw := "") -> String:
		note = raw
		return ""

	func kept() -> String:
		return note


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	WorldEvents.festival_enabled = false
	WorldPlayers.persist = false
	WorldPlayers.clear_bonus()
	# 10:00 Thai time, days after the world opened: no guild war is near, players are about.
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + 3.0 * 86400.0 - WorldPlayers.now()
	WorldPresence.clock_offset += float(posmod(10 * 3600 - WorldEvents.time_of_day(WorldPresence.clock()), 86400))
	SelfRefresh.page = page
	MemoryGuard.ios_override = 1
	MemoryGuard._accum = -1.0e9  # the readings are this test's own
	_when()
	_where()
	# (The scene root still sets this test up: the game is added beside it a frame later.)
	await get_tree().process_frame
	await _open_game()
	await _map_change()
	await _not_again()
	await _refused()
	await _on_the_spot()
	await _prompt()
	await _other_starts()
	await _fell()
	_finish()


func _finish() -> void:
	WorldPresence.clock_offset = 0.0
	MemoryGuard.ios_override = -1
	SelfRefresh.up_override = -1.0
	SelfRefresh.page = null
	Game.has_profile = false
	print("SELF REFRESH: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


# --- The decision ------------------------------------------------------------------------

func _due(up: float, heap: float, base: float, returned := false) -> String:
	return SelfRefresh.due({"up": up, "heap": heap, "base_heap": base, "returned": returned})


func _when() -> void:
	var early := float(SelfRefresh.MIN_SECONDS)
	check(_due(early, 384, 320) == "heap" and _due(early, 461, 320) == "heap", "the first step over the heap a page starts with is nearly full")
	check(_due(120, 461, 320) == "" and _due(early - 1.0, 384, 320) == "", "never in the first minutes of a page")
	check(_due(early, 320, 320) == "" and _due(SelfRefresh.GROWN_SECONDS, 320, 320) == "", "the heap a page starts with, village and all, asks for nothing")
	check(_due(early, 384, 384) == "" and _due(early, 590, 590) == "", "a heap that was as big in the first map has nothing to give back")
	check(_due(early, 240, 200) == "", "a heap that has grown but is far from full waits")
	check(_due(SelfRefresh.GROWN_SECONDS, 240, 200) == "grown", "open a while: a grown step is enough")
	check(_due(SelfRefresh.LONG_SECONDS, 320, 320) == "long", "open as long as the pages iOS closed with steady memory")
	check(_due(early, 461, 320, true) == "" and _due(SelfRefresh.AGAIN_SECONDS - 1, 461, 320, true) == "", "after a refresh, high memory at once does not refresh again")
	check(_due(SelfRefresh.AGAIN_SECONDS, 461, 320, true) == "heap", "only a good while later")
	check(_due(early, 461, 0) == "", "no first reading: nothing is known to have grown")
	check(SelfRefresh.HEAP_NEAR > float(MemoryGuard.HEAP_IOS[0]), "the effects are trimmed before the page is refreshed")
	check(SelfRefresh.LONG_SECONDS == Game.IOS_REST_SECONDS and SelfRefresh.MIN_SECONDS >= 300, "the long limit is the prompt's, the shortest stay over five minutes")


func _where() -> void:
	ZoneData.ensure()
	for id in [&"guildwar", &"pvp", &"arena", &"tower", RaidData.ID, DungeonData.ID, MazeWar.ID, AscensionData.STAGE_ID, StoryChapter2.STAGE_ID, StringName(GuildLeague.ROOM_PREFIX + "1")]:
		check(not SelfRefresh.map_ok(id), "never in or into %s" % id)
	var fields := 0
	for id in ZoneData.ZONES:
		if SelfRefresh.map_ok(id):
			fields += 1
	check(SelfRefresh.map_ok(&"town") and SelfRefresh.map_ok(&"meadow") and fields == ZoneData.ZONES.size() - 4, "the village and every field are fine (%d of %d)" % [fields, ZoneData.ZONES.size()])


# --- The game around it ------------------------------------------------------------------

func _new_main() -> Node:
	var m: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(m)
	get_tree().current_scene = m
	return m


## The page is gone: nothing of the game's memory is left, only its files.
func _close_page() -> void:
	main.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	Game.playing = false
	Game.has_profile = false
	Game.profile = {}
	Game.world_party.clear()
	Game._party_members.clear()
	Game.party_forge.clear()
	Game.current_zone = &"town"
	Game.slot = 1
	Hero.keep_riding = false
	WorldPlayers.resume_all(WorldPresence.clock())
	SelfRefresh.returned = false
	SelfRefresh.awaiting_touch = false
	SelfRefresh.base_heap = 0.0
	SelfRefresh._not_before = 0.0
	SelfRefresh.up_override = 5.0
	MemoryGuard.heap_mb = 320.0
	MemoryGuard.video_mb = 60.0


## The page that opens next; `mark` is the refresh it is told it comes from.
func _open_page(mark: String) -> void:
	page.id = mark
	heap_at_build = -1.0
	MemoryGuard.heap_mb = 0.0  # a new page has read nothing yet
	main = _new_main()
	main.child_entered_tree.connect(func(node: Node):
		if node is Zone:
			heap_at_build = MemoryGuard.heap_mb)
	for i in 1200:
		await get_tree().process_frame
		if main.title_screen != null or (main.zone != null and not main._traveling):
			break
	page.id = ""
	# (That reading was this machine's; the phone's are the test's own again.)
	MemoryGuard.heap_mb = 320.0
	MemoryGuard._accum = -1.0e9
	MemoryGuard.set_level(0, get_tree())


func _travel_done() -> void:
	for i in 1200:
		await get_tree().process_frame
		if not main._traveling or page.answer == "gone" and page.begun > 0:
			return


func _open_game() -> void:
	Game.slot = 3
	Game.new_profile(&"archer", "นักทดสอบ", FaceKit.default_look())
	Game.profile["level"] = 60
	Game.profile["gold"] = 123456
	(Game.profile["flags"] as Dictionary)[Tutorial.FLAG] = Tutorial.DONE
	Game.add_item(ItemData.generate(60, &"archer", Game.rng, 3, "weapon"))
	Game.save()
	main = _new_main()
	await get_tree().process_frame
	check(main.title_screen != null, "a normal start shows the title")
	main._continue(3)
	await _travel_done()
	check(main.zone != null and main.zone.zone_id == &"town", "the hero is in the village")
	MemoryGuard.heap_mb = 320.0
	MemoryGuard.video_mb = 60.0
	SelfRefresh.note_base()
	check(SelfRefresh.base_heap == 320.0, "the first map's memory is what growth is measured from")


# --- A map change ------------------------------------------------------------------------

func _map_change() -> void:
	# From the dark forest back to the meadow: its door there is far from the meadow's own start.
	main.go(&"dark_forest")
	await _travel_done()
	check(page.begun == 0 and main.zone.zone_id == &"dark_forest", "an ordinary trip does not refresh")
	# Two world players in the party, one of them away at the blacksmith.
	var t := WorldPresence.clock()
	var picked: Array[int] = []
	for i in WorldPlayers.size():
		if picked.size() < 2 and not WorldPlayers.session_at(i, t).is_empty() and String(WorldPlayers.state(i, t).doing) != "errand" and Game.party_invite(i, true) == "":
			picked.append(i)
	check(picked.size() == 2, "two world players join")
	Game.party()[0]["stance"] = "guard"
	Game.party()[1]["potions"] = 7
	Game.party_forge[picked[1]] = {"trip": 4, "back": true, "left": t + 3600.0, "place": "town"}
	Game.profile["hp"] = 321
	MemoryGuard.heap_mb = 384.0
	SelfRefresh.up_override = 600.0
	check(SelfRefresh.wanted(main, &"meadow") == "heap", "leaving a map with the heap nearly full")
	MemoryGuard.ios_override = 0
	check(SelfRefresh.wanted(main, &"meadow") == "", "never on another device")
	MemoryGuard.ios_override = 1
	for bad in ["hidden", "account", "files", "storage"]:
		page.trouble = bad
		check(SelfRefresh.wanted(main, &"meadow") == "", "not when the page says %s" % bad)
	page.trouble = ""
	var gold := int(Game.profile.gold)
	var bag := JSON.stringify(Game.profile.inv)
	main.go(&"meadow")
	await _travel_done()
	check(page.begun == 1 and page.stored, "every file handed over is on disk as the page is told")
	check(page.job.reason == "heap" and page.job.heapMB == 384.0 and page.job.seconds == 600.0 and page.job.zone == "meadow", "the page is told why and with what readings")
	check((page.job.files as Array).size() >= 4, "the save, the slot in play, the shared storage and the note are waited for")
	check(main.zone == null, "the new map is left to the next page")
	var slots := (page.job.files as Array).map(func(f): return String(f.path).get_file())
	check(slots.has("toon_tale_slot_3.json"), "the hero's own slot is among them (%s)" % str(slots))
	var id := String(page.job.id)
	await _close_page()
	await _open_page(id)
	check(main.title_screen == null and main.zone != null, "the next page shows no title and no character select")
	if main.zone == null:
		return
	check(main.zone.zone_id == &"meadow" and Game.current_zone == &"meadow" and Game.slot == 3, "it is in the map the hero was going to")
	var portal: Vector3 = main.zone._spawn_for("dark_forest")
	check(_flat(main.zone._start, portal) > 6.0, "that entrance is not where a fresh start would put it")
	check(_flat(main.zone.hero.global_position, portal) < 3.0, "at the entrance it would have come out of (%.1f m off)" % _flat(main.zone.hero.global_position, portal))
	check(int(Game.profile.gold) == gold and int(Game.profile.level) == 60 and JSON.stringify(Game.profile.inv) == bag, "gold, level and bag are the same")
	check(absi(int(Game.profile.hp) - 321) < 80, "its health too (%d)" % int(Game.profile.hp))
	check(Game.world_party == picked, "the party is the same, in order")
	if Game.world_party.size() == 2:
		check(Game.party()[0].stance == "guard" and int(Game.party()[1].potions) == 7, "with their stance and potions")
		check(Game.party_with_hero(picked[0]) and Game.party_away(picked[1]), "the one at the blacksmith is still away")
		check(WorldPlayers.paused.has(String(WorldPlayers.entry(picked[0]).name)) and not WorldPlayers.paused.has(String(WorldPlayers.entry(picked[1]).name)), "a member's own schedule stands still as before")
	check(main.hud.visible and Game.playing and not main._traveling and main._fade.modulate.a < 0.05, "the game is in play")
	check(page.arrivals == 1 and SelfRefresh.returned and SelfRefresh.awaiting_touch, "the page is told; silence is expected until a touch")
	check(heap_at_build > 0.0, "memory was read before the map was built, as the title gives time for (%.0f MB)" % heap_at_build)
	check(not FileAccess.file_exists(SelfRefresh.PATH), "the note is used once")


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _not_again() -> void:
	page.begun = 0
	SelfRefresh.note_base()
	MemoryGuard.heap_mb = 461.0
	SelfRefresh.up_override = 40.0
	main.go(&"town")
	await _travel_done()
	check(page.begun == 0 and main.zone != null and main.zone.zone_id == &"town", "the next map change does not refresh again")
	SelfRefresh.up_override = 600.0
	check(SelfRefresh.wanted(main, &"meadow") == "", "ten minutes later still not, though memory is high")
	SelfRefresh.up_override = 1000.0
	check(SelfRefresh.wanted(main, &"meadow") == "heap", "after a quarter of an hour it may")


# --- When something speaks against it ----------------------------------------------------

func _refused() -> void:
	SelfRefresh.up_override = 1000.0
	check(SelfRefresh.wanted(main, &"tower") == "" and SelfRefresh.wanted(main, &"guildwar") == "" and SelfRefresh.wanted(main, RaidData.ID) == "", "not on the way into a run or a war")
	main.zone.zone_id = &"tower"
	check(SelfRefresh.wanted(main, &"town") == "", "nor out of one")
	main.zone.zone_id = &"town"
	main._open_menu(&"character")
	check(SelfRefresh.blocked(main, &"meadow") == "screen", "not over an open screen")
	main.menu.close_menu()
	main.zone.hero._dead = true
	check(SelfRefresh.blocked(main, &"meadow") == "dead", "not for a fallen hero")
	main.zone.hero._dead = false
	main.tutorial.step = 3
	check(SelfRefresh.blocked(main, &"meadow") == "tutorial", "not in the tutorial")
	main.tutorial.step = 0
	main.trade.partner = "p2"
	check(SelfRefresh.blocked(main, &"meadow") == "trade", "not in a trade")
	main.trade.partner = ""
	main.duel.state = "fight"
	check(SelfRefresh.blocked(main, &"meadow") == "trade", "nor in a duel")
	main.duel.state = ""
	main.story.escort = {"elapsed": 0.0}
	check(SelfRefresh.blocked(main, &"meadow") == "story", "not in an escort")
	main.story.escort = {}
	# The guild gathers for its round.
	var offset := WorldPresence.clock_offset
	var at := float(GuildLeague.next_slot(GuildLeague.now()))
	Game.profile["guild"] = 1
	Game.profile["flags"]["guild"] = 1
	if Game.guild() > 0:
		WorldPresence.clock_offset += at - 120.0 - GuildLeague.now()
		check(SelfRefresh.blocked(main, &"meadow") == "league", "not while the guild gathers for its round")
		WorldPresence.clock_offset = offset
		check(SelfRefresh.blocked(main, &"meadow") == "", "hours before it is fine")
	Game.profile.erase("guild")
	Game.profile["flags"].erase("guild")
	check(SelfRefresh.blocked(main, &"meadow") == "", "nothing is left in the way (%s)" % SelfRefresh.blocked(main, &"meadow"))
	# A page that cannot store the files: the trip goes on as if nothing had been asked.
	page.answer = "failed"
	page.begun = 0
	main.go(&"meadow")
	for i in 1200:
		await get_tree().process_frame
		if not main._traveling:
			break
	check(page.begun == 1 and main.zone != null and main.zone.zone_id == &"meadow", "a refresh that fails: the hero arrives anyway")
	check(_flat(main.zone.hero.global_position, main.zone._spawn_for("town")) < 3.0 and not main._loading.visible, "at the same entrance")
	check(not FileAccess.file_exists(SelfRefresh.PATH) and Game.is_processing(), "no note is left behind, the game runs on")
	check(SelfRefresh.wanted(main, &"town") == "", "it is not tried again at once")
	page.answer = "gone"
	SelfRefresh._not_before = 0.0
	# A save that cannot be written: the page is not even asked.
	page.begun = 0
	var slot: int = Game.slot
	Game.slot = 0
	var left: bool = await SelfRefresh.leave(get_tree(), {"reason": "heap", "spawn": ""})
	Game.slot = slot
	check(not left and page.begun == 0, "no refresh when the save fails")
	SelfRefresh._not_before = 0.0


# --- On the spot -------------------------------------------------------------------------

func _on_the_spot() -> void:
	var hero: Hero = main.zone.hero
	var spot: Vector3 = main.zone._start + Vector3(9, 0.2, -7)
	hero.global_position = spot
	hero.set_facing(1.25)
	hero.set_auto(true)
	check(hero.auto, "auto hunting in the field")
	hero._auto_anchor_at(spot + Vector3(2, 0, 1))
	await get_tree().process_frame
	# A boss in the middle of its fight.
	var boss: Mob = null
	for node in get_tree().get_nodes_in_group("mobs"):
		if node is Mob and not (node as Mob).is_dead():
			boss = node
			break
	check(boss != null, "monsters are about")
	if boss != null:
		var was := boss.is_boss
		boss.is_boss = true
		boss.hp = boss.max_hp - 1
		check(SelfRefresh.problem_here(main) == "boss", "not on the spot while a boss is being fought")
		boss.hp = boss.max_hp
		boss.is_boss = was
	page.begun = 0
	var stood := hero.global_position
	var ring := hero._auto_center
	await main.refresh_here()
	check(page.begun == 1 and page.stored and page.job.reason == "asked", "the page is asked to refresh on the spot")
	var id := String(page.job.id)
	await _close_page()
	await _open_page(id)
	check(main.zone != null and main.zone.zone_id == &"meadow", "back in the same map")
	if main.zone == null:
		return
	var again: Hero = main.zone.hero
	check(_flat(again.global_position, stood) < 6.0, "where it stood (%.1f m off)" % _flat(again.global_position, stood))
	check(again.auto and _flat(again._auto_center, ring) < 0.1, "auto hunting goes on round the same spot")
	check(again._invulnerable_until - Time.get_ticks_msec() < 4000, "unhurt only for the first moments")


func _prompt() -> void:
	page.begun = 0
	SelfRefresh.up_override = float(Game.IOS_REST_SECONDS) + 5.0
	Game._rest_next = 0.0
	var hero: Hero = main.zone.hero
	if not hero.auto:
		hero.set_auto(true)
	page.trouble = "hidden"
	Game._watch_ios_rest()
	check(not main.has_node("RestPromptLayer"), "no prompt where the page could not come back")
	page.trouble = ""
	Game._rest_next = 0.0
	Game._watch_ios_rest()
	await get_tree().process_frame
	check(main.has_node("RestPromptLayer"), "a hero that stays in one map is asked")
	if not main.has_node("RestPromptLayer"):
		return
	var buttons := _buttons(main.get_node("RestPromptLayer"))
	check(buttons.keys() == ["ไว้ทีหลัง", "รีเฟรชเลย"], "with both answers (%s)" % str(buttons.keys()))
	check(hero.auto and not get_tree().paused, "auto hunting goes on under it")
	(buttons["ไว้ทีหลัง"] as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	check(not main.has_node("RestPromptLayer") and page.begun == 0, "later: nothing happens")
	Game._watch_ios_rest()
	check(not main.has_node("RestPromptLayer"), "and it is not asked again at once")
	Game._rest_next = 0.0
	Game._watch_ios_rest()
	await get_tree().process_frame
	buttons = _buttons(main.get_node("RestPromptLayer"))
	(buttons["รีเฟรชเลย"] as Button).pressed.emit()
	for i in 900:
		await get_tree().process_frame
		if page.begun > 0:
			break
	check(page.begun == 1 and page.job.reason == "asked", "now: the page is refreshed")
	for i in 5:
		await get_tree().process_frame


func _buttons(from: Node) -> Dictionary:
	var out := {}
	for node in from.find_children("*", "Button", true, false):
		out[(node as Button).text] = node
	return out


# --- Any other start ---------------------------------------------------------------------

func _other_starts() -> void:
	# Closed by iOS while it loaded: the mark is gone with the first try.
	check(FileAccess.file_exists(SelfRefresh.PATH), "the note waits for the next page")
	await _close_page()
	await _open_page("")
	check(main.title_screen != null and main.zone == null, "without the page's mark the game starts at its title")
	check(not FileAccess.file_exists(SelfRefresh.PATH), "and the note is thrown away")
	# Another hero took the slot (another account signed in meanwhile).
	page.begun = 0
	main._continue(3)
	await _travel_done()
	SelfRefresh.up_override = 1300.0
	main.go(&"town" if Game.current_zone != &"town" else &"meadow")
	await _travel_done()
	check(page.begun == 1 and page.job.reason == "long", "a page open for long refreshes at the next map change")
	var id := String(page.job.id)
	Game.profile["name"] = "คนอื่น"
	Game.save()
	await _close_page()
	await _open_page(id)
	check(main.title_screen != null and main.zone == null, "a slot that holds another hero is never entered")


# --- Closed by the phone -------------------------------------------------------------------

## The page is closed under the hero (memory, a lost picture, a locked phone): the next one
## goes on from where it was, without the title.
func _fell() -> void:
	await _close_page()
	SelfRefresh.keep(get_tree())
	check(page.note == "", "nothing is kept for the next page while no hero plays")
	await _open_page("")
	Game.new_profile(&"archer", "นักทดสอบ", FaceKit.default_look())
	Game.profile["level"] = 60
	Game.profile["gold"] = 777
	Game.current_zone = &"meadow"
	(Game.profile["flags"] as Dictionary)[Tutorial.FLAG] = Tutorial.DONE
	Game.slot = 3
	Game.save()
	page.begun = 0
	main._continue(3)
	await _travel_done()
	check(main.zone != null and main.zone.zone_id == &"meadow", "the hero plays in the meadow")
	if main.zone == null:
		return
	var hero: Hero = main.zone.hero
	hero.set_physics_process(false)
	var spot: Vector3 = main.zone._start + Vector3(5, 0, -4)
	spot.y = main.zone.ground_y(spot) if main.zone.has_method("ground_y") else hero.global_position.y
	hero.global_position = spot
	hero.auto = true
	hero._auto_center = spot
	SelfRefresh.keep(get_tree())
	check(page.note != "", "the page is told where the hero is")
	check(page.note.length() < 1200 and not page.note.contains("gold"), "nothing of the save is in it (%d characters)" % page.note.length())
	# Hidden: the browser calls the game itself (Game.page_leaving), which saves at once.
	Game.profile["gold"] = 888
	Game.page_leaving()
	check(int(Game._read_slot(3).get("gold", 0)) == 888, "leaving the page saves what the last seconds brought")
	var told: Dictionary = JSON.parse_string(page.note)
	check(int(told.saved_at) == int(Game.profile.saved_at) and told.zone == "meadow" and told.has("pos"), "and its place with it")
	var begun := page.begun
	await _close_page()
	await _open_page(SelfRefresh.FELL)
	check(main.title_screen == null and main.zone != null, "the next page shows no title and no character select")
	if main.zone == null:
		return
	check(main.zone.zone_id == &"meadow" and int(Game.profile.gold) == 888 and Game.slot == 3, "the same map, the same hero, nothing lost")
	check(_flat(main.zone.hero.global_position, spot) < 3.0, "where it stood (%.1f m off)" % _flat(main.zone.hero.global_position, spot))
	check(main.zone.hero.auto and _flat(main.zone.hero._auto_center, spot) < 1.0, "hunting on by itself round the same spot")
	check(page.begun == begun and SelfRefresh.awaiting_touch, "no refresh of its own; silence is expected until a touch")
	# The online save is another device's, further on and elsewhere.
	SelfRefresh.keep(get_tree())
	Game.profile["zone"] = "town"
	Game.current_zone = &"town"
	Game.save()
	await _close_page()
	await _open_page(SelfRefresh.FELL)
	check(main.zone != null and main.zone.zone_id == &"town" and not main.zone.hero.auto, "a save from another map is what counts: its entrance, no hunting")
	# Closed in the middle of a guild war: back into it, without the question a normal start asks.
	Game.profile["level"] = 100
	Game.guildwar_save_checkpoint(7, 600.0, false, [0, 0], 1, 0, int(Time.get_unix_time_from_system()) - 60)
	SelfRefresh.restore({"fell": true, "zone": "guildwar"})
	check(Game.guildwar_rejoin_left() > 0 and SelfRefresh.into_war, "the war it fell out of is still open")
	check(await main._first_map(&"town") == &"guildwar" and Game.guildwar_resuming and not SelfRefresh.into_war, "it goes straight back into the war")
	Game.guildwar_resuming = false
	Game.guildwar_clear_checkpoint()
	Game.profile["level"] = 60
	# Another hero in the slot, a note that cannot be read, none at all: the normal start.
	var note := page.note
	Game.profile["name"] = "คนอื่น"
	Game.save()
	for bad in [note, "{", ""]:
		await _close_page()
		page.note = bad
		await _open_page(SelfRefresh.FELL)
		check(main.title_screen != null and main.zone == null, "the title for %s" % ("another hero" if bad == note else "a note like '%s'" % bad))
	# Back at the title by the player's own wish: nothing to come back to.
	SelfRefresh._kept = "x"
	SelfRefresh.keep(get_tree())
	check(page.note == "", "the title keeps no place")
	main.queue_free()
	await get_tree().process_frame
