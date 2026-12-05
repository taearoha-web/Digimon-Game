extends Node
## Screenshots of the set bonus in an item's detail (SetBonus.detail_lines, ItemData.name_of):
## a ★200 Eclipse ring from the bag while four pieces of its set are worn, a worn ★500 piece
## with its wings, and a ★250 set piece. Into the directory in the BOOK_SHOTS env var.
##   xvfb-run -a godot --rendering-driver opengl3 --resolution 1280x720 --path . res://tools/set_bonus_shots.tscn

func _shot(out: String, file: String) -> void:
	for _i in 5:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join(file))


## Scrolls the detail column down to the set bonus header (when it scrolls).
func _to_bonus(menu: Node) -> void:
	for label in menu.find_children("*", "Label", true, false):
		if (label as Label).text.begins_with("โบนัสเซต"):
			var scroll := (label as Control).get_parent()
			while scroll != null and not scroll is ScrollContainer:
				scroll = scroll.get_parent()
			if scroll != null:
				(scroll as ScrollContainer).scroll_vertical = maxi(0, int((label as Control).global_position.y - (scroll as Control).global_position.y) - 40)
			return


func _ready() -> void:
	var out := OS.get_environment("BOOK_SHOTS")
	if out == "":
		out = "user://"
	Game.set_process(false)
	Game.new_profile(&"warrior", "เซตครบ", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.paragon()["level"] = 500
	Game.profile.inv = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for slot in ["weapon", "armor", "helm", "boots"]:
		var piece := StarProgression.item(&"warrior", 200, slot, rng, StarProgression.GEAR_RARITY)
		piece["plus"] = 10
		Game.profile.equip[slot] = piece
	var ring := StarProgression.item(&"warrior", 200, "ring", rng, StarProgression.MYTHIC_RARITY)
	Game.add_item(ring)
	var set_armor := SetGearData.item("warrior", "armor")
	set_armor["plus"] = 5
	Game.add_item(set_armor)
	Game.profile.attrs = StatBuild.ai_attrs(StatBuild.points_for(Game.MAX_LEVEL, 500), &"warrior", 0, Game.profile.equip, "บุก")
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"inventory")
	for _i in 3:
		await get_tree().process_frame
	menu._selected_index = Game.profile.inv.find(ring)
	menu._rebuild()
	await _shot(out, "set_bonus_ring_200.png")
	_to_bonus(menu)
	await _shot(out, "set_bonus_ring_200_scrolled.png")
	menu._selected_index = Game.profile.inv.find(set_armor)
	menu._rebuild()
	await _shot(out, "set_bonus_armor_250.png")
	_to_bonus(menu)
	await _shot(out, "set_bonus_armor_250_scrolled.png")
	# The ★500 set: five pieces and the wings worn, the helm selected.
	for slot in ["weapon", "armor", "helm", "boots", "ring", "wings"]:
		Game.profile.equip[slot] = Star500Gear.item("warrior", slot)
	Game.profile.attrs = StatBuild.ai_attrs(StatBuild.points_for(Game.MAX_LEVEL, 500), &"warrior", 0, Game.profile.equip, "บุก")
	menu._selected_index = -1
	menu._selected_slot = "helm"
	menu._rebuild()
	await _shot(out, "set_bonus_helm_500.png")
	_to_bonus(menu)
	await _shot(out, "set_bonus_helm_500_scrolled.png")
	get_tree().quit()
