extends Node
## Screenshot of the bag's "compared with what you wear" for a better amulet still short of
## its stat need. Into the directory in the BOOK_SHOTS env var.
##   xvfb-run -a godot --rendering-driver opengl3 --path . res://tools/compare_shots.tscn

func _ready() -> void:
	var out := OS.get_environment("BOOK_SHOTS")
	if out == "":
		out = "user://"
	Game.set_process(false)
	Game.new_profile(&"priest", "เทียบของ", FaceKit.default_look())
	Game.profile.level = 60
	Game.profile.adv = 3
	Game.profile.points = StatBuild.points_for(60, 0)
	var old := ItemData.generate(17, "priest", Game.rng, 1, "amulet")
	Game.profile.equip["amulet"] = old
	var new := ItemData.generate(58, "priest", Game.rng, 2, "amulet")
	Game.add_item(new)
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"inventory")
	for _i in 3:
		await get_tree().process_frame
	for k in Game.profile.inv.size():
		if String((Game.profile.inv[k] as Dictionary).get("slot", "")) == "amulet":
			menu._selected_index = k
	menu._rebuild()
	for _i in 5:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("compare.png"))
	get_tree().quit()
