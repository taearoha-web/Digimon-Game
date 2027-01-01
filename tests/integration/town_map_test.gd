extends Node
## The town map: a tap on the minimap opens it in the town (and nowhere else), every service
## and quarter has its pin or its place on the picture, no pin covers another or leaves the
## picture on any screen, a finger on a pin takes that place and one on a quarter that quarter,
## "ไปทันที" sets the hero down beside it as a warp does (the others see one, not a slide) and
## "เดินไป" walks it there; the warp crystal's page leads to it; nothing of it is left open or
## in memory once closed, and the hero's fall closes it.
## godot --headless --path . res://tests/integration/town_map_test.tscn
const SCREENS := [Vector2i(1334, 750), Vector2i(1558, 720), Vector2i(1280, 720), Vector2i(1280, 960)]
const TAP := 44.0
var failures := 0
var checks := 0
var main: Node


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	WorldPlayers.clear_bonus()
	WorldPresence.enabled = false
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await _wait(0.3)
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	Game.new_profile(ClassData.DEFAULT, "นักเดินทาง", FaceKit.default_look())
	Game.profile.level = 20
	Game.profile.flags[Tutorial.FLAG] = Tutorial.DONE
	Game.profile.hp = Game.stats_now().max_hp
	Game.playing = true
	main.hud.visible = true
	await main.go(&"town", true)
	await _wait(0.6)
	await _opens()
	await _fits()
	await _picks()
	await _jumps()
	await _walks()
	await _closes()
	print("TOWN MAP: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _opens() -> void:
	var button: Button = main.hud.minimap.get_node("TownMapButton")
	check(button.is_visible_in_tree() and button.size.x >= TAP and button.size.y >= TAP, "the minimap takes a tap in the town (%s)" % button.size)
	button.pressed.emit()
	check(main.town_map.is_open and main._screen_open(), "and opens the town map, a screen like any other")
	main.town_map.close_screen()
	check(not main._screen_open(), "closed, the hero moves again")
	main.warp.open_warp()
	var row: Button = null
	for b in main.warp.find_children("*", "Button", true, false):
		if (b as Button).text == "แผนที่เมือง":
			row = b
	check(row != null, "the warp crystal's page has the town map")
	if row != null:
		row.pressed.emit()
		check(main.town_map.is_open and not main.warp.is_open, "which opens in its place")
	main.town_map.close_screen()


## On every shape of screen: the panel inside it, pins apart from each other and on the
## picture, each big enough for a finger.
func _fits() -> void:
	for canvas: Vector2i in SCREENS:
		get_window().content_scale_size = canvas
		get_window().size = canvas
		await _frames(2)
		main.town_map.open_map(main.zone)
		await _frames(4)
		var map: TownMapScreen = main.town_map
		var panel: Control = map.find_child("TownMapPanel", true, false)
		var screen := Rect2(Vector2.ZERO, panel.get_viewport_rect().size)
		check(screen.encloses(panel.get_global_rect()), "%s: the map's page is on the screen (%s in %s)" % [canvas, panel.get_global_rect(), screen])
		var view := map.view
		check(view.size.x >= 520.0 and is_equal_approx(view.size.x, view.size.y), "%s: the picture is a big square (%s)" % [canvas, view.size])
		var npcs := TownGuide.places().filter(func(p): return p.kind == "npc")
		check(view.spots.size() == npcs.size(), "%s: a pin for every service (%d of %d)" % [canvas, view.spots.size(), npcs.size()])
		var boxes := {}
		for p in npcs:
			var at: Vector2 = view.spots[p.id]
			check(Rect2(Vector2.ZERO, view.size).grow(-TownMapView.PIN + 1.0).has_point(at), "%s: the pin of %s is on the picture (%s)" % [canvas, p.id, at])
			check(at.distance_to(view.to_map(p.at)) < view.size.x * 0.2, "%s: and near its place (%s: %.0f px off)" % [canvas, p.id, at.distance_to(view.to_map(p.at))])
			boxes[p.id] = view.pin_box(p.id)
		for d in TownPlan.DISTRICTS:
			boxes["name of " + String(d.id)] = view.name_box(d.id)
			check(Rect2(Vector2.ZERO, view.size).encloses(view.name_box(d.id)), "%s: the name of %s is on the picture" % [canvas, d.id])
			check(view.names[d.id].distance_to(view.size * 0.5 + (d.center as Vector2) * view._scale()) < view.size.x * 0.22, "%s: and by its quarter (%s)" % [canvas, d.id])
		for a in boxes:
			for b in boxes:
				if String(a) < String(b):
					var over: Rect2 = (boxes[a] as Rect2).intersection(boxes[b])
					check(over.size.x < 5.0 or over.size.y < 5.0, "%s: %s and %s do not cover each other (%s)" % [canvas, a, b, over.size])
		for b in map.find_children("*", "Button", true, false):
			if (b as Button).is_visible_in_tree():
				check((b as Button).size.y >= TAP and (b as Button).size.x >= TAP, "%s: '%s' takes a finger (%s)" % [canvas, b.text, b.size])
		check(map._jump.get_global_rect().end.y <= screen.end.y and map._scroll.size.y >= 120.0, "%s: the buttons show and the list has room (%.0f px)" % [canvas, map._scroll.size.y])
		main.town_map.close_screen()
	# A phone's notch and home bar: the page keeps clear of them and stays the size it is.
	var safe: SafeAreaContainer = main.town_map._root.get_child(1)
	var own := {}
	for side in {"margin_left": 95, "margin_right": 95, "margin_bottom": 47}:
		own[side] = safe.get_theme_constant(side)
		safe.add_theme_constant_override(side, {"margin_left": 95, "margin_right": 95, "margin_bottom": 47}[side])
	get_window().content_scale_size = Vector2i(1558, 720)
	get_window().size = Vector2i(1558, 720)
	await _frames(2)
	main.town_map.open_map(main.zone)
	await _frames(4)
	var page: Control = main.town_map.find_child("TownMapPanel", true, false)
	var first := page.get_global_rect()
	await _frames(12)
	check(page.get_global_rect().is_equal_approx(first), "the page keeps its size (%s, then %s)" % [first, page.get_global_rect()])
	check(Rect2(95, 0, 1558 - 190, 720 - 47).encloses(first), "and is clear of the notch and the home bar (%s)" % first)
	main.town_map.close_screen()
	for side in own:
		safe.add_theme_constant_override(side, own[side])


func _tap(at: Vector2) -> void:
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = at
	main.town_map.view._gui_input(tap)


func _picks() -> void:
	main.town_map.open_map(main.zone)
	await _frames(4)
	var map: TownMapScreen = main.town_map
	check(map.chosen != "" and map._title.text != "", "a place is chosen from the first (%s)" % map.chosen)
	for p in TownGuide.places():
		if p.kind == "npc":
			_tap(map.view.spots[p.id])
			check(map.chosen == p.id and map._title.text == p.title and map._where.text.contains("ม."), "a finger on the pin of %s takes it (%s)" % [p.id, map.chosen])
			check(map._title.get_theme_font("font").get_string_size(p.title, HORIZONTAL_ALIGNMENT_LEFT, -1, map._title.get_theme_font_size("font_size")).x <= map._title.size.x, "%s is written out whole" % p.title)
		else:
			check(map._buttons.has(p.id), "%s is in the list" % p.id)
			map._buttons[p.id].pressed.emit()
			check(map.chosen == p.id and map._title.text == p.name, "and taken from it (%s)" % map.chosen)
		# Lines break at their spaces alone: every stretch between them fits the card.
		for label: Label in [map._what, map._where]:
			for part in label.text.replace("\n", " ").split(" "):
				check(label.get_theme_font("font").get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x <= label.size.x, "%s: '%s' fits its line" % [p.id, part])
	for spot in [[Vector3(110, 0, -46), "at_harbour"], [Vector3(-66, 0, 62), "at_lake"], [Vector3(-46, 0, 110), "at_flowers"]]:
		_tap(map.view.to_map(spot[0]))
		check(map.chosen == spot[1], "a finger on the picture at %s takes that quarter (%s)" % [spot[0], map.chosen])
	main.town_map.close_screen()


func _go(id: String, walk := false) -> void:
	main.town_map.open_map(main.zone, id)
	await _frames(2)
	(main.town_map._walk if walk else main.town_map._jump).pressed.emit()


func _jumps() -> void:
	var gold := int(Game.profile.gold)
	for id in ["maze", "pet", "guildwar", "at_temple", "elder"]:
		var p := TownGuide.place(id)
		var before: Vector3 = main.zone.hero.global_position
		await _go(id)
		check(not main.town_map.is_open and main._traveling, "%s: the map closes and the trip begins" % id)
		var spent := 0.0
		while main._traveling and spent < 4.0:
			await _wait(0.1)
			spent += 0.1
		var at: Vector3 = main.zone.hero.global_position
		check(at.distance_to(p.stand) < 4.0, "%s: the hero is there at once (%.1f m)" % [id, at.distance_to(p.stand)])
		check(before.distance_to(at) > RemotePlayer.TELEPORT, "%s: the other players see a warp, not a slide (%.0f m)" % [id, before.distance_to(at)])
		check(spent < 2.0, "%s: in a moment (%.1f s)" % [id, spent])
	check(int(Game.profile.gold) == gold, "and free")
	# Not while a trip runs, nor out of the town (_closes).
	main._traveling = true
	var here: Vector3 = main.zone.hero.global_position
	main._town_jump(TownGuide.place("maze"))
	await _wait(0.5)
	check(main.zone.hero.global_position.distance_to(here) < 1.0, "no jump during another trip")
	main._traveling = false
	# A place next door is walked to: a jump that short would look like a slide.
	main.zone.jump_to(TownPlan.START)
	await _go("warp")
	await _wait(0.2)
	check(main.zone.hero.walking_to.is_finite() and not main._traveling, "a place next door is walked to")
	main.zone.hero.stop_walk()


func _walks() -> void:
	main.zone.jump_to(TownPlan.START)
	await _go("shop", true)
	check(main.zone.hero.walking_to.is_finite(), "the hero sets out for the shop")
	var from: Vector3 = main.zone.hero.global_position
	await _wait(2.0)
	check(main.zone.hero.global_position.distance_to(from) > 4.0, "and walks (%.1f m)" % main.zone.hero.global_position.distance_to(from))
	check(main.zone.walk_arrow != null and main.zone.walk_arrow.visible, "with the gold arrow before it")
	# The map open on the way draws it, the hand takes over at once.
	main.town_map.open_map(main.zone)
	await _frames(20)
	check(main.zone.hero.way_ahead().size() >= 1, "the map has the way to draw")
	main.town_map.close_screen()
	main.zone.hero.move_input = Vector2(0, 1)
	await _wait(0.2)
	main.zone.hero.move_input = Vector2.ZERO
	check(not main.zone.hero.walking_to.is_finite(), "a step by hand ends the walk")


func _closes() -> void:
	main.town_map.open_map(main.zone)
	await _frames(3)
	main._close_screens_on_death()
	check(not main.town_map.is_open, "the hero's fall closes it")
	await _frames(3)
	check(main.town_map._list.get_child_count() == 0 and main.town_map.view._land == null and main.town_map.view._pins == null, "closed, it keeps no picture and no list")
	await main.go(&"meadow", true)
	await _wait(0.5)
	check(not (main.hud.minimap.get_node("TownMapButton") as Button).visible, "in a field the minimap takes no tap")
	main.town_map.open_map(main.zone)
	check(not main.town_map.is_open, "nor does the town map open there")
	var at: Vector3 = main.zone.hero.global_position
	main._town_jump(TownGuide.place("maze"))
	await _wait(0.6)
	check(main.zone.hero.global_position.distance_to(at) < 3.0, "nobody is moved there out of the town")
