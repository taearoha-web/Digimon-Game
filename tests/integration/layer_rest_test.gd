extends Node
## LayerRest: a closed screen's CanvasLayer is not drawn, and it is back in the very moment
## something on it shows. Every screen of the game: opened, it is drawn; closed, it is not.

var failures := 0
var checks := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", what)


## The layer's canvas is drawn by the window itself.
func _drawn(layer: CanvasLayer) -> bool:
	return layer.custom_viewport == null or layer.custom_viewport == get_tree().root


func _ready() -> void:
	var rest := LayerRest.new()
	add_child(rest)
	var layer := CanvasLayer.new()
	layer.layer = 7
	var page := Control.new()
	page.visible = false
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(page)
	add_child(layer)
	rest.watch(layer)
	await get_tree().process_frame
	check(rest.resting(layer), "nothing shown: not drawn")
	var where := page.get_global_transform_with_canvas()
	page.visible = true
	check(not rest.resting(layer) and _drawn(layer), "shown: drawn from this moment")
	check(page.size == get_viewport().get_visible_rect().size and page.get_global_transform_with_canvas() == where and page.get_viewport() == get_tree().root, "in the same place")
	page.visible = false
	page.visible = true
	await get_tree().process_frame
	check(not rest.resting(layer), "closed and opened in one frame: drawn")
	layer.visible = false
	await get_tree().process_frame
	check(rest.resting(layer), "the whole layer hidden: not drawn")
	layer.visible = true
	check(not rest.resting(layer), "the layer back: drawn")
	page.visible = false
	await get_tree().process_frame
	var late := ColorRect.new()
	layer.add_child(late)
	check(not rest.resting(layer), "something new on a resting layer: drawn")
	late.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	check(rest.resting(layer), "and gone again: not drawn")
	# A helper with something to draw under it cannot be followed: its layer is always drawn.
	var helper := Node.new()
	helper.add_child(Control.new())
	layer.add_child(helper)
	check(not rest.resting(layer), "a helper's picture counts")
	helper.queue_free()
	# Out of the tree and in again.
	page.visible = true
	remove_child(layer)
	add_child(layer)
	check(_drawn(layer), "back in the tree and shown: drawn")
	page.visible = false
	await get_tree().process_frame
	check(rest.resting(layer), "closed again: not drawn")
	var links := get_signal_connection_list(&"child_order_changed").size()
	remove_child(layer)
	check(get_signal_connection_list(&"child_order_changed").size() == links - 1, "a resting layer leaves the tree as any other: nothing of it stays tied")
	add_child(layer)
	page.visible = true
	check(_drawn(layer), "closed while out: drawn when it opens")
	layer.queue_free()
	await _game()
	print("LAYER REST: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures else 0)


## The real screens.
func _game() -> void:
	GameSettings.online_play = false
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	Game.new_profile(&"mage", "ลูน่า")
	Game.profile["level"] = 41
	Game.profile["adv"] = JobData.adv_for_level(41)
	if main.title_screen != null:
		main.title_screen.queue_free()
		main.title_screen = null
	main.hud.visible = true
	Game.playing = true
	await main.go(&"town", true)
	await get_tree().create_timer(0.5).timeout
	var rest: LayerRest = main.get_node("LayerRest")
	check(not rest.resting(main.hud), "the HUD is drawn")
	var resting := 0
	for n in main.get_children():
		if n is CanvasLayer:
			check(rest.resting(n) != LayerRest.draws(n), "%s: drawn when it shows something, and only then" % n.name)
			resting += 1 if rest.resting(n) else 0
	check(resting >= 15, "the closed screens rest (%d)" % resting)
	for pair in [[main.menu, "open_menu", "close_menu"], [main.shop, "open_shop", "close_shop"], [main.storage, "open_storage", "close_storage"],
			[main.trainer, "open_trainer", "close_trainer"], [main.warp, "open_warp", "close_warp"],
			[main.pvp_screen, "open_lobby", "close_screen"], [main.guildwar_screen, "open_lobby", "close_screen"],
			[main.tower_screen, "open_lobby", "close_screen"], [main.raid_screen, "open_lobby", "close_screen"], [main.dungeon_screen, "open_lobby", "close_screen"],
			[main.registry, "open_screen", "close_screen"], [main.guild_screen, "open_screen", "close_screen"]]:
		var screen := pair[0] as CanvasLayer
		if not screen.has_method(pair[1]):
			check(false, "%s has %s" % [screen.name, pair[1]])
			continue
		check(rest.resting(screen), "%s closed: not drawn" % screen.name)
		screen.call(pair[1])
		await get_tree().process_frame
		check(not rest.resting(screen) and _drawn(screen), "%s open: drawn" % screen.name)
		screen.call(pair[2])
		await get_tree().create_timer(0.4).timeout
		check(rest.resting(screen), "%s closed again: not drawn" % screen.name)
	main.queue_free()
	await get_tree().process_frame
