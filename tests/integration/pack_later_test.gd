extends Node3D
## The files the web build downloads only after the game has started (tools/web/pack_later.txt,
## MapFiles, PackWait): every file on the list exists and is asked for by the trip to some map,
## no map the village or the first field needs is among them, and every monster a field spawns
## is in what the trip there waits for. Then the wait itself (Main._fetch_map), with a stand-in
## for the page: the map is built only when its files are here; with the network gone the
## player can stay, or enter the village instead.
## With `-- write` it writes the list: files in the order the maps are travelled.
## godot --headless --path . res://tests/integration/pack_later_test.tscn
const LIST := "res://tools/web/pack_later.txt"
## What the first download holds: a new hero's first hours.
const START: Array[StringName] = [&"town", &"meadow"]
var checks := 0
var failures := 0


## Main without the game its _ready builds.
class Trip:
	extends "res://scenes/main.gd"
	func _ready() -> void: pass


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	Game.set_process(false)
	ZoneData.ensure()
	var at_start := {}
	for zone_id in START:
		for path in _own_files(zone_id):
			at_start[path] = true
	for id in ["title", "town", "victory", "defeat"]:
		at_start[MapFiles.MUSIC % id] = true
	# The village's picture is on its own way in, which waits for nothing.
	at_start[TravelScreen.picture_path(&"town")] = true
	var order: Array[String] = []
	for look in MapFiles.roamers():
		order.append(ToonMonsterVisual.LOOK_DIR + look + ".res")
	for zone_id in _maps():
		for path in _own_files(zone_id):
			if not order.has(path):
				order.append(path)
	order = order.filter(func(path: String) -> bool: return not at_start.has(path))
	if OS.get_cmdline_user_args().has("write"):
		var out := FileAccess.open(LIST, FileAccess.WRITE)
		out.store_string("# Files that only single maps need: downloaded after the web game has started.\n# Written by tests/integration/pack_later_test.tscn -- write\n")
		for path in order:
			out.store_line(path.trim_prefix("res://"))
		print("written: %d files" % order.size())
	var later: Array[String] = []
	for line in FileAccess.get_file_as_string(LIST).split("\n", false):
		if not line.begins_with("#"):
			later.append("res://" + line)
	check(later.size() > 150, "only %d files on the list" % later.size())
	var asked := {}
	for zone_id in _maps() + [RaidData.ID, DungeonData.ID, MazeWar.ID, StoryChapter2.STAGE_ID, AscensionData.STAGE_ID, &"hall_0"]:
		for path in MapFiles.of(zone_id):
			asked[path] = true
	for path in later:
		check(ResourceLoader.exists(path), "%s is not a file any more" % path)
		check(asked.has(path), "no map waits for %s" % path)
		check(not at_start.has(path), "%s is needed from the start" % path)
	check(MapFiles.of(&"town").is_empty(), "the village waits for nothing")
	check(Array(MapFiles.of(&"meadow")).filter(func(path: String) -> bool: return path in later).size() == MapFiles.roamers().size(), "the first field waits for the roamers alone")
	_monsters()
	await _wait()
	print("PACK LATER: %s (%d checks, %d failures; %d files after the start)" % ["PASS" if failures == 0 else "FAIL", checks, failures, later.size()])
	get_tree().quit(1 if failures > 0 else 0)


func _maps() -> Array:
	var out: Array = [&"meadow"]
	while String(ZoneData.get_zone(out[-1]).get("next", "")) != "" and not out.has(ZoneData.get_zone(out[-1]).next):
		out.append(ZoneData.get_zone(out[-1]).next)
	for id: StringName in ZoneData.ZONES:
		if not out.has(id):
			out.append(id)
	for id: StringName in [&"celestial_trial", &"shadow_throne", RaidData.ID, DungeonData.ID, MazeWar.ID]:
		if not out.has(id):
			out.append(id)
	return out


## What a map needs, without the roamers that every field shares.
func _own_files(zone_id: StringName) -> Array:
	return Array(MapFiles.of(zone_id)).filter(func(path: String) -> bool:
		return not path.begins_with(ToonMonsterVisual.LOOK_DIR) or not MapFiles.roamers().has(path.get_file().get_basename()))


func _monsters() -> void:
	for zone_id: StringName in ZoneData.ZONES:
		var looks := MapFiles.looks(zone_id)
		var zone: Dictionary = ZoneData.ZONES[zone_id]
		var ids: Array = [zone.get("boss", {}).get("monster", &"")]
		for camp in zone.get("camps", []):
			ids.append_array(camp.monsters)
		for id: StringName in ids:
			var look := ToonMonsterVisual.look_of(MonsterData.get_monster(id)) if id != &"" else ""
			check(look == "" or looks.has(look), "%s does not wait for %s" % [zone_id, look])
	# What walks into fields that are not its own.
	var guests: Array = [MonsterData.get_monster(&"prism_dragon"), RaidData.boss_template({}), DungeonData.boss_template({})]
	guests.append_array(StoryChapter2.MONSTERS.values())
	guests.append_array(AscensionData.MONSTERS.values())
	for template: Dictionary in guests:
		var look := ToonMonsterVisual.look_of(template)
		for zone_id in [&"dark_forest", &"void", &"underworld", &"tower", RaidData.ID, DungeonData.ID]:
			check(look == "" or MapFiles.looks(zone_id).has(look), "%s does not wait for the guest %s" % [zone_id, look])
	for zone_id in [&"tower", RaidData.ID, DungeonData.ID]:
		check(MapFiles.looks(zone_id).size() > 140, "%s waits for %d bodies only" % [zone_id, MapFiles.looks(zone_id).size()])


## Main's wait, without a game around it.
func _wait() -> void:
	var main := Trip.new()
	add_child(main)
	var screen := TravelScreen.new()
	main.add_child(screen)
	main._loading = screen
	var page := {"have": 0.0, "trouble": "0", "asked": []}
	PackWait.stand_in = func(what: String, files: PackedStringArray) -> String:
		page.asked.append([what, files.size()])
		return "%f,1000000,%s" % [page.have, page.trouble]
	check(not PackWait.here(["res://x"]) and not PackWait.want(["res://x"]).done, "files on their way are not here")
	check(TravelScreen.picture_of(&"storm") == "" and TravelScreen.picture_path(&"storm") != "", "no picture before it has come")
	page.have = 1000000.0
	check(PackWait.here(["res://x"]) and TravelScreen.picture_of(&"storm") != "", "and here they are")
	PackWait.stand_in = Callable()
	check(PackWait.here(["res://x"]) and PackWait.here([]), "outside the web everything is here")
	screen.open(&"storm")
	screen.fetching(0.4, "กำลังดาวน์โหลด")
	await get_tree().process_frame
	check(is_equal_approx(screen.share, 0.4), "the bar shows the download")
	screen.fetching(0.0, "")
	check(screen.share == 0.0, "and starts again for the building")
	var chosen: Array = []
	screen.chosen.connect(func(what: StringName) -> void: chosen.append(what))
	screen.offer([["leave", "อยู่แมพเดิมก่อน"]])
	var button := screen._ways.get_child(0) as Button
	check(screen._ways.visible and button.mouse_filter == Control.MOUSE_FILTER_STOP, "the way out can be tapped")
	button.pressed.emit()
	check(chosen == [&"leave"], "and answers")
	screen.offer([])
	check(not screen._ways.visible, "gone when the network is back")
	# The trip itself.
	check(await main._fetch_map(&"storm") == &"storm", "outside the web no trip waits")
	page.have = 0.0
	page.asked.clear()
	PackWait.stand_in = func(what: String, files: PackedStringArray) -> String:
		page.asked.append([what, files.size()])
		return "%f,1000000,%s" % [page.have, page.trouble]
	check(await main._fetch_map(&"town") == &"town" and page.asked.is_empty(), "the village waits for nothing")
	var trip := {"to": null}
	var go := func(id: StringName) -> void:
		trip.to = null
		trip.to = await main._fetch_map(id)
	go.call(&"storm")
	await get_tree().create_timer(0.6).timeout
	check(trip.to == null and page.asked[0] == ["want", MapFiles.of(&"storm").size()], "the trip waits for its files")
	check("กำลังดาวน์โหลด" in screen._stage.text and not screen._ways.visible, "and says so: " + screen._stage.text)
	page.trouble = "1"
	await get_tree().create_timer(0.6).timeout
	check(trip.to == null and "อินเทอร์เน็ตหลุด" in screen._stage.text and screen._ways.visible, "a lost network is told, with a way out: " + screen._stage.text)
	page.trouble = "2"
	await get_tree().create_timer(0.6).timeout
	check("เวอร์ชันใหม่" in screen._stage.text and screen._ways.get_child_count() >= 2, "files that are gone ask for the new build: " + screen._stage.text)
	page.trouble = "0"
	page.have = 400000.0
	await get_tree().create_timer(0.6).timeout
	check(trip.to == null and is_equal_approx(screen.share, 0.4) and not screen._ways.visible, "it goes on when the network is back")
	page.have = 1000000.0
	await get_tree().create_timer(0.6).timeout
	check(trip.to == &"storm" and screen.share == 0.0 and screen._art.texture != null, "then the map is built, with its picture")
	page.have = 0.0
	page.trouble = "1"
	go.call(&"storm")
	await get_tree().create_timer(0.6).timeout
	(screen._ways.get_child(0) as Button).pressed.emit()
	await get_tree().create_timer(0.6).timeout
	check(trip.to == &"town", "on the way into the game the way out is the village: %s" % trip.to)
	PackWait.stand_in = Callable()
	main.queue_free()
