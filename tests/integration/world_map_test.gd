extends Node
## The warp crystal's world map: every map of the plan once, in the plan's order, with its own
## spot on the picture, and portals that walk the same order; the page opens centred on the
## map that suits the hero; each map shows how it stands to the hero; the card tells the band,
## the use and the boss and warps there; "ท้าทายพิเศษ" holds the seven places outside the order
## and leads to their keepers, from another map too; nothing is left in memory once closed.
## godot --headless --path . res://tests/integration/world_map_test.tscn
const SCREENS := [Vector2i(1558, 720), Vector2i(1280, 720), Vector2i(1280, 960)]
const TAP := 44.0
var failures := 0
var checks := 0
var main: Node


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _hero(level: int, stars: int) -> void:
	Game.profile.level = level
	Game.paragon()["level"] = stars
	Game.profile.hp = Game.stats_now().max_hp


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
	Game.profile.flags[Tutorial.FLAG] = Tutorial.DONE
	Game.playing = true
	main.hud.visible = true
	_hero(20, 0)
	await main.go(&"town", true)
	await _wait(0.6)
	_order()
	await _opens()
	await _states()
	await _fits()
	await _hand()
	await _card()
	await _trial()
	_closed()
	print("WORLD MAP: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _order() -> void:
	var places := WarpScreen.destinations()
	check(places[0] == &"town", "the town comes first")
	check(places.slice(1) == Array(MapPlan.order()).map(func(id: Variant) -> StringName: return StringName(id)), "then the plan's order (%s)" % [places])
	var seen := {}
	for i in places.size():
		var id := places[i]
		check(not seen.has(id), "%s is on the map once" % id)
		seen[id] = true
		check(WorldMapView.SPOTS.has(id), "%s has its spot on the picture" % id)
		if i > 1:
			check(StringName(ZoneData.get_zone(id).prev) == places[i - 1], "%s leads back to %s" % [id, places[i - 1]])
	check(WorldMapView.SPOTS.size() == places.size(), "and the picture has no other spot")
	check(ResourceLoader.exists(WorldMapView.ART) and ResourceLoader.exists(WarpChallenges.SHEET), "the pictures are in the build")


func _opens() -> void:
	main.warp.open_warp()
	await _frames(3)
	var best := MapPlan.best_for(20, 0)
	check(main.warp.is_open and main._screen_open(), "the page opens, a screen like any other")
	check(main.warp.chosen == best, "on the card of the map that suits a Lv.20 hero (%s)" % main.warp.chosen)
	_centred(best)
	check(main.warp.map._art.texture != null, "with its picture")
	main.warp.close_warp()
	_hero(100, 260)
	main.warp.open_warp()
	await _frames(3)
	best = MapPlan.best_for(100, 260)
	check(main.warp.chosen == best, "and on the one for a ★260 hero (%s)" % main.warp.chosen)
	_centred(best)
	main.warp.close_warp()


## The map is in the middle of the view, or as near as the picture's edge allows.
func _centred(id: StringName) -> void:
	var view: WorldMapView = main.warp.map
	var at := view.on_screen(id)
	var box := Rect2(Vector2(40, 90), view.size - Vector2(80, 180))
	check(box.has_point(at), "%s is well inside the view (%s of %s)" % [id, at, view.size])
	var edge: bool = view._paper.position.x >= -0.5 or view._paper.position.x <= view.size.x - WorldMapView.PAPER.x * view._paper.scale.x + 0.5
	check(edge or absf(at.x - view.size.x * 0.5) < 2.0, "%s is in its middle" % id)


func _states() -> void:
	_hero(20, 0)
	check(WarpScreen.state_of(MapPlan.best_for(20, 0)) == WorldMapView.BEST, "one map suits the hero")
	check(WarpScreen.state_of(&"volcano") == WorldMapView.LOCKED and WarpScreen.state_of(&"meadow") == WorldMapView.BELOW, "locked ahead, outgrown behind")
	_hero(100, 260)
	var n := {}
	for id in WarpScreen.destinations():
		var s := WarpScreen.state_of(id)
		n[s] = int(n.get(s, 0)) + 1
		check((s == WorldMapView.LOCKED) == (ZoneData.access_reason(id, 100, 260) != ""), "%s is locked exactly when the game locks it" % id)
	check(int(n.get(WorldMapView.BEST, 0)) == 1, "one map only is marked to suit the hero")
	check(WarpScreen.state_of(SkyIsleData.ID) == WorldMapView.LOCKED and WarpScreen.state_of(&"meadow") == WorldMapView.BELOW, "a ★260 hero: the isle waits, the meadow is long past")
	# A level won while the page is open opens the next map on it.
	main.warp.open_warp()
	await _frames(2)
	_hero(100, 300)
	await _wait(1.3)
	check(int(main.warp.map.states[SkyIsleData.ID].state) != WorldMapView.LOCKED, "★300 reached with the page open: the isle opens on it")
	main.warp.close_warp()
	_hero(100, 260)


func _fits() -> void:
	for canvas: Vector2i in SCREENS:
		get_window().content_scale_size = canvas
		get_window().size = canvas
		await _frames(3)
		main.warp.open_warp()
		await _frames(4)
		var screen: Vector2 = get_viewport().get_visible_rect().size
		var card: Rect2 = main.warp._side.get_global_rect()
		check(Rect2(Vector2.ZERO, screen).encloses(card), "%s: the card is on the screen (%s)" % [canvas, card])
		for id in WarpScreen.destinations():
			main.warp.choose(id)
			await _frames(2)
			card = main.warp._side.get_global_rect()
			check(Rect2(Vector2.ZERO, screen).encloses(card), "%s: %s's card is on the screen (%s)" % [canvas, id, card])
			check(main.warp.map.get_global_rect().end.x <= card.position.x + 0.5, "%s: and beside the map" % canvas)
			main.warp.map.look_at_map(id)
			var at: Vector2 = main.warp.map.on_screen(id)
			check(Rect2(Vector2.ZERO, main.warp.map.size).grow(-20).has_point(at), "%s: %s can be brought into view" % [canvas, id])
		for a: StringName in main.warp.map.boxes:
			var box: Rect2 = main.warp.map.boxes[a]
			check(box.size.x >= TAP and box.size.y >= TAP, "%s is a finger wide" % a)
			check(Rect2(Vector2.ZERO, WorldMapView.PAPER).encloses(box), "%s's mark is on the paper (%s)" % [a, box])
			for b: StringName in main.warp.map.boxes:
				check(a == b or not box.intersects(main.warp.map.boxes[b]), "%s and %s do not cover each other" % [a, b])
		for b: Button in main.warp.find_children("*", "Button", true, false):
			if b.is_visible_in_tree():
				check(b.size.y >= TAP, "%s: \"%s\" is a finger high (%.0f)" % [canvas, b.text, b.size.y])
		main.warp.show_view("trial")
		for id: StringName in WarpChallenges.ORDER:
			main.warp._choose_challenge(id)
			await _frames(2)
			card = main.warp._side.get_global_rect()
			check(Rect2(Vector2.ZERO, screen).encloses(card), "%s: %s's card is on the screen (%s)" % [canvas, id, card])
			check((main.warp._tile_of[id] as Control).get_global_rect().end.x <= card.position.x, "%s: %s's tile is beside it" % [canvas, id])
		main.warp.close_warp()
	get_window().content_scale_size = SCREENS[0]
	get_window().size = SCREENS[0]
	await _frames(3)


func _press(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	main.warp.map._gui_input(e)


func _hand() -> void:
	main.warp.open_warp()
	await _frames(3)
	var view: WorldMapView = main.warp.map
	view.look_at_map(&"snow")
	_press(view.on_screen(&"desert"), true)
	_press(view.on_screen(&"desert"), false)
	check(main.warp.chosen == &"desert", "a tap takes the map under it (%s)" % main.warp.chosen)
	var before := view._paper.position
	_press(Vector2(500, 300), true)
	var move := InputEventMouseMotion.new()
	move.position = Vector2(380, 300)
	move.relative = Vector2(-120, 0)
	view._gui_input(move)
	check(is_equal_approx(view._paper.position.x, before.x - 120.0), "a finger drags the map (%.0f)" % (view._paper.position.x - before.x))
	_press(Vector2(380, 300), false)
	check(main.warp.chosen == &"desert", "a drag picks nothing")
	for i in 40:
		move.relative = Vector2(900, 900)
		_press(Vector2(100, 100), true)
		view._gui_input(move)
		_press(move.position, false)
	check(view._paper.position.x <= 0.0 and view._paper.position.y <= 0.0, "and stops at the picture's edge")
	main.warp.close_warp()


func _texts() -> String:
	var out := ""
	for l: Label in main.warp._card.find_children("*", "Label", true, false):
		out += l.text + "\n"
	return out


func _go_button() -> Button:
	return main.warp._card.find_children("WarpButton", "Button", true, false)[0]


func _card() -> void:
	_hero(100, 260)
	main.warp.open_warp()
	await _frames(2)
	for id in WarpScreen.destinations():
		main.warp.choose(id)
		var text := _texts()
		check(text.contains(String(ZoneData.get_zone(id).name)), "%s: its name" % id)
		if id != &"town":
			check(text.contains(MapPlan.band(id)) and text.contains(MapPlan.say(id).replace(" · ", " และ")), "%s: its band and its use" % id)
			check(not BossWorld.has_boss(id) or text.contains(BossWorld.boss_name(id)) or text.contains(BossWorld.chip_text(id)), "%s: its boss" % id)
		var go := _go_button()
		check(go.disabled == (id == Game.current_zone or ZoneData.access_reason(id, 100, 260) != ""), "%s: the button works when the map is open" % id)
	var went: Array = []
	var note := func(id: StringName) -> void: went.append(id)
	main.warp.warp_chosen.connect(note)
	main.warp.choose(&"meadow")
	_go_button().pressed.emit()
	check(went == [&"meadow"] and not main.warp.is_open, "\"วาร์ป\" goes to the map of the card")
	main.warp.warp_chosen.disconnect(note)
	await _until(func() -> bool: return Game.current_zone == &"meadow" and not main._traveling)
	check(Game.current_zone == &"meadow", "and the hero is there")


func _until(ok: Callable) -> void:
	for i in 400:
		if ok.call():
			return
		await _wait(0.05)


func _trial() -> void:
	main.warp.open_warp()
	main.warp.show_view("trial")
	await _frames(2)
	check(main.warp._tile_of.size() == 7 and not main.warp.map.visible, "seven challenges, in the map's place")
	for c in WarpChallenges.all(WorldPresence.clock()):
		check(not String(c.name).contains("สนามประลองกล้าหาญ"), "the closed arena is not among them")
		check(String(c.place) == "" or not TownGuide.place(String(c.place)).is_empty(), "%s's keeper is in the town" % c.id)
		check(String(c.place) != "" or ZoneData.get_zone(c.id).size() > 0, "%s can be warped to" % c.id)
		main.warp._choose_challenge(c.id)
		var text := _texts()
		for line: String in [c.name, c.need, c.runs, c.gives[0], c.gives[1]]:
			check(line != "" and text.contains(line), "%s tells \"%s\"" % [c.id, line])
	check(String(WarpChallenges.one(&"fox_shrine", 0.0).problem) != "" and String(WarpChallenges.one(&"raid", 0.0).problem) == "", "a ★260 hero: the shrine waits, the party dungeon is open")
	_hero(1, 0)
	for c in WarpChallenges.all(WorldPresence.clock()):
		check(String(c.problem) != "", "a Lv.1 hero may not enter %s yet" % c.id)
	_hero(100, 260)
	main.warp._choose_challenge(&"tower")
	_go_button().pressed.emit()
	check(not main.warp.is_open, "\"ไปหาผู้เฝ้า\" closes the page")
	var stand: Vector3 = TownGuide.place("tower").stand
	await _until(func() -> bool: return Game.current_zone == &"town" and not main._traveling and main.zone.hero.global_position.distance_to(stand) < 6.0)
	check(Game.current_zone == &"town" and main.zone.hero.global_position.distance_to(stand) < 6.0, "from another map the hero goes home and to the keeper's side")


func _closed() -> void:
	check(main.warp.map._art.texture == null and main.warp._card.get_children().all(func(n: Node) -> bool: return n.is_queued_for_deletion()), "closed, the pictures are let go")
	check(not main.warp.is_processing() and not main.warp.map.is_processing(), "and nothing of it runs")
