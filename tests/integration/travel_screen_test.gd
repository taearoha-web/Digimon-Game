extends Node
## The travel screen (TravelScreen): every map has its own picture, its name, level and boss
## read off the game's data, the bar only goes forward, and the picture is let go with the screen.
##   godot --headless --path . res://tests/integration/travel_screen_test.tscn
var failures: Array[String] = []
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("FAIL: ", message)


func _ready() -> void:
	ZoneData.ensure()
	var maps: Array = ZoneData.ZONES.keys() + [RaidData.ID, StoryChapter2.STAGE_ID, AscensionData.STAGE_ID, DungeonData.ID, MazeWar.ID, GuildHallData.id_of(WorldPlayers.ALPHA)]
	var seen := {}
	for id: StringName in maps:
		var path := TravelScreen.picture_of(id)
		check(path != "", "%s has a picture" % id)
		check(path == "" or path.ends_with("/%s.webp" % id) or GuildHallData.is_hall(id), "%s has its own" % id)
		seen[path] = true
		check(TravelScreen.headline(id) != "", "%s says who it is for" % id)
	var screen := TravelScreen.new()
	add_child(screen)
	await get_tree().process_frame
	await get_tree().process_frame
	check(not screen.visible and not screen.is_processing(), "it rests until a trip")
	screen.open(&"meadow")
	check(screen.visible and screen._name.text == String(ZoneData.get_zone(&"meadow").name), "it names the map")
	check("เลเวล 1-6" in screen._over.text and String(MonsterData.get_monster(&"mush_king").name) in screen._over.text, "its level and its boss: " + screen._over.text)
	check("★300" in TravelScreen.headline(&"heaven_realm"), "a star map its stars")
	check("หมวก" in TravelScreen.headline(&"desert") or not MapPlan.open(WorldPresence.clock()), "what it is hunted for: " + TravelScreen.headline(&"desert"))
	check(TravelScreen.hunted_for(&"desert", MapPlan.OPEN_UNIX - 1.0) == "" and TravelScreen.hunted_for(&"desert", MapPlan.OPEN_UNIX) == "หมวก", "told from the day it is true")
	# A line wider than the poster would run off it (the phone's canvas and the square one).
	var wide := ""
	for id: StringName in maps:
		if screen._over.get_theme_font("font").get_string_size(TravelScreen.headline(id), HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x > 1192.0:
			wide += " " + String(id)
	check(wide == "", "every headline fits on a 1280 screen:" + wide)
	# A browser lends no font: a letter the poster's own do not have is an empty box there.
	var font := screen._over.get_theme_font("font")
	for id: StringName in maps:
		var line := TravelScreen.headline(id) + String(ZoneData.get_zone(id).get("name", ""))
		var boxes := ""
		for i in line.length():
			boxes += line[i] if not font.has_char(line.unicode_at(i)) else ""
		check(boxes == "", "%s: the poster has every letter of it (%s)" % [id, boxes])
	check(is_equal_approx(font.get_height(64), TravelScreen.HEAD.get_height(64)), "and its lines are as tall as before")
	var held: WeakRef = weakref(screen._art.texture)
	check(held.get_ref() != null, "the picture is there")
	screen.progress(0.5, "ก")
	screen.progress(0.3, "ข")
	check(is_equal_approx(screen.share, 0.5) and screen._stage.text == "ข", "the bar never goes back")
	for i in 40:
		screen._process(0.05)
	check(screen._shown > 0.45 and screen._percent.text == "50%", "it follows the building (%s)" % screen._percent.text)
	check(screen._advice.text != "", "it gives advice")
	screen.open(&"void", "หมายเหตุ")
	check(held.get_ref() == null, "one picture at a time")
	check(screen._stage.text == "หมายเหตุ" and screen.share == 0.0, "a new trip starts over, with its note")
	held = weakref(screen._art.texture)
	screen.clear()
	await get_tree().process_frame
	check(held.get_ref() == null and not screen.visible and not screen.is_processing(), "nothing is kept after the trip")
	check(TravelScreen.tips_for(UnderworldData.ID)[0].contains("1%"), "the underworld tells of its steed: " + TravelScreen.tips_for(UnderworldData.ID)[0])
	screen.queue_free()
	await get_tree().process_frame
	print("travel_screen_test: %d checks, %d failures" % [checks, failures.size()])
	get_tree().quit(1 if not failures.is_empty() else 0)
