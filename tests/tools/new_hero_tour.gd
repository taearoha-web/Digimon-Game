extends Node
## The first minutes of a brand-new hero on a phone (1558x720 is the canvas of an 844x390
## phone), one PNG per step: the empty title, the creator, the village, the elder, the shop,
## the warp, the first field, the first skill, the menus and every villager at Lv.1.
##   xvfb-run -a -s "-screen 0 1600x740x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/new_hero_tour.tscn -- <out_dir> [sections,comma separated] [class]
## Sections: in, village, field, menus, npcs, stock. With a fresh XDG_DATA_HOME.

var main: Node
var out_dir := "user://shots"
var sections: PackedStringArray = ["in", "village", "field", "menus", "npcs"]
var class_id: StringName = &"warrior"
var _n := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: out_dir = args[0]
	if args.size() > 1: sections = args[1].split(",")
	if args.size() > 2: class_id = StringName(args[2])
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1558, 720)
	# Two hours into the reopened world.
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + 7200.0 - WorldPlayers.now()
	Game.toast.connect(func(text: String, kind: StringName): print("  toast[%s] %s" % [kind, text]))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await wait(1.5)
	if "in" in sections:
		await _way_in()
	else:
		main.title_screen.new_game_pressed.emit(1)
		await wait(0.3)
		main.class_screen.confirmed.emit(class_id, "มือใหม่", FaceKit.hero_look({}))
		await wait(0.8)
	main.title_screen._on_play()
	await arrive()
	for s in sections:
		if has_method("_sec_" + s):
			print("== ", s)
			await call("_sec_" + s)
	print("new_hero_tour: %d wrapped texts looked at" % _wrapped)
	print("new_hero_tour: done, %d shots" % _n)
	get_tree().quit()


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func arrive() -> void:
	await wait(0.3)
	while main._traveling or main.zone == null or not main.zone.is_built:
		await get_tree().process_frame


const SMART := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE | TextServer.BREAK_TRIM_EDGE_SPACES

## Lines of a wrapped text that the engine leaves out are printed as LOST. Only true with an
## editor program without its Thai dictionary: the web engine has none and wraps otherwise.
var _wrapped := 0


func _look_for_lost(what: String, node: Node) -> void:
	if (node is CanvasItem and not (node as CanvasItem).visible) or (node is CanvasLayer and not (node as CanvasLayer).visible):
		return
	var label := node as Label
	if label != null and label.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART:
		_wrap(what, label.text, label.size.x, label.get_theme_font("font"), label.get_theme_font_size("font_size"))
	var rich := node as RichTextLabel
	if rich != null and rich.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART:
		_wrap(what, rich.get_parsed_text(), rich.size.x, rich.get_theme_font("normal_font"), rich.get_theme_font_size("normal_font_size"))
	for child in node.get_children():
		_look_for_lost(what, child)


func _wrap(what: String, text: String, width: float, font: Font, font_size: int) -> void:
	var ts := TextServerManager.get_primary_interface()
	for line in text.split("\n"):
		if line.length() < 12 or width < 40.0:
			continue
		_wrapped += 1
		var rid := ts.create_shaped_text()
		ts.shaped_text_add_string(rid, line, font.get_rids(), font_size, font.get_opentype_features(), TranslationServer.get_locale())
		var breaks := ts.shaped_text_get_line_breaks(rid, width, 0, SMART)
		ts.free_rid(rid)
		var gone := ""
		var at := 0
		for i in range(0, breaks.size(), 2):
			gone += line.substr(at, maxi(0, breaks[i] - at)).strip_edges()
			at = breaks[i + 1]
		gone += line.substr(at).strip_edges()
		if gone != "":
			print("LOST %s (%.0f wide, %d px): \"%s\" of \"%s\"" % [what, width, font_size, gone, line.left(80)])


func shot(what: String) -> void:
	await get_tree().process_frame
	_look_for_lost(what, main)
	await RenderingServer.frame_post_draw
	_n += 1
	var img := get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join("%02d_%s.png" % [_n, what]))
	print("  shot %02d_%s" % [_n, what])


func _way_in() -> void:
	await shot("title_empty")
	main.title_screen._on_create()
	await wait(1.0)
	await shot("create_top")
	var scroll := main.class_screen._options.get_parent() as ScrollContainer
	main.class_screen.set_class(class_id)
	scroll.scroll_vertical = 330
	await wait(0.5)
	await shot("create_mid")
	scroll.scroll_vertical = 9999
	await wait(0.5)
	await shot("create_end")
	main.class_screen._name_input.text = "มือใหม่"
	main.class_screen._on_confirm()
	await wait(2.0)
	await shot("title_first_hero")


func npc_named(role: String) -> Npc:
	for n in main.zone.npcs:
		if String(n.role) == role:
			return n
	return null


func by(role: String) -> void:
	var n := npc_named(role)
	if n == null:
		print("  no npc ", role)
		return
	main.zone.hero.global_position = n.global_position + Vector3(0, 0.2, 2.0)
	await wait(0.4)


func _sec_village() -> void:
	await wait(0.6)
	await shot("village_arrival")
	await wait(5.0)
	await shot("village_step2")
	await by("elder")
	await shot("by_elder")
	main.zone.interact()
	await wait(0.6)
	await shot("elder_offer")
	(main.dialog._buttons.get_child(0) as Button).pressed.emit()
	await wait(1.4)
	await shot("quest_taken")
	await by("shop")
	main.zone.interact()
	await wait(0.6)
	await shot("shop_talk")
	(main.dialog._buttons.get_child(0) as Button).pressed.emit()
	await wait(0.8)
	await shot("shop")
	main.shop.close_shop() if main.shop.has_method("close_shop") else main.shop.call("close")
	await wait(0.4)
	Game.buy_item(ItemData.potion("hp_s", 1))
	await wait(1.5)
	await shot("step4")
	await by("warp")
	main.zone.interact()
	await wait(0.8)
	await shot("warp")
	main.warp.close_warp()


func _sec_field() -> void:
	await main.go(&"meadow", true)
	await wait(1.2)
	await shot("field_arrival")
	await wait(3.0)
	await shot("field_arrow")
	main.zone.hero.toggle_auto()
	for k in 5:
		await wait(5.0)
		await shot("field_auto_%d" % k)
		print("  Lv.%d exp %d hp %d kills %d gold %d inv %d potions %d" % [Game.profile.level, Game.profile.exp, Game.profile.hp, Game.profile.kills, Game.profile.gold, Game.profile.inv.size(), Game.total_potions("hp")])
	main.zone.hero.set_auto(false)


func _sec_menus() -> void:
	main.dialog.close()
	main._open_menu(&"inventory")
	await wait(0.5)
	var ids: Array = main.menu.TABS.map(func(t): return t[0]) if "TABS" in main.menu else []
	print("  tabs ", ids)
	for id in ids:
		main.menu.show_tab(id)
		await wait(0.7)
		await shot("menu_%s" % id)
	main.menu.close_menu()


## Every villager talked to, and the screen behind its first answer.
func _sec_npcs() -> void:
	if Game.current_zone != &"town":
		await main.go(&"town", true)
		await wait(0.8)
	var roles: Array = main.zone.npcs.map(func(n): return String(n.role))
	print("  villagers ", roles)
	for role in roles:
		main.dialog.close()
		main._on_npc(role)
		await wait(0.7)
		await shot("npc_%s" % role)
		if main.dialog.is_open and main.dialog._buttons.get_child_count() > 1 and role not in ["arena", "maze", "elder"]:
			(main.dialog._buttons.get_child(0) as Button).pressed.emit()
			await wait(0.9)
			await shot("npc_%s_open" % role)
		main._close_screens_on_death()
		if main.menu.is_open:
			main.menu.close_menu()
		for c in [main.shop, main.trainer, main.storage, main.warp, main.registry, main.guild_screen, main.guildwar_screen, main.pvp_screen, main.tower_screen, main.raid_screen, main.dungeon_screen, main.pet_screen]:
			for m in ["close_shop", "close_trainer", "close_storage", "close_warp", "close_screen", "close"]:
				if c.has_method(m):
					c.call(m)
					break
		await wait(0.3)
		while main._traveling:
			await get_tree().process_frame
