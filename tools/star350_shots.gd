extends Node
## Screenshots of ชุดมังกรฟ้า (★350, Star350Gear) and the set rungs of the blacksmith's
## upgrade (GearUpgrade.SET_STEPS): a hero in the full ★350 set (the bag with a worn piece's
## tooltip and its set bonus, and the character page), the ★250 → ★350 upgrade (a selected
## 250★ piece and the อัปเกรดชุดขั้นถัดไป list) and the ★350 → ★500 upgrade (a selected ★350
## piece and the ชุดเทวาลัย cards). Into the directory in the BOOK_SHOTS env var.
##   xvfb-run -a godot --rendering-driver opengl3 --resolution 1280x720 --path . res://tools/star350_shots.tscn

func _shot(out: String, file: String) -> void:
	for _i in 6:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join(file))
	print("shot ", file)


## Scrolls [param node]'s scroll container so it shows near the top.
func _scroll_to(node: Control, above := 60) -> void:
	if node == null:
		return
	var scroll: Node = node.get_parent()
	while scroll != null and not scroll is ScrollContainer:
		scroll = scroll.get_parent()
	if scroll != null:
		var sc := scroll as ScrollContainer
		sc.scroll_vertical = maxi(0, int(node.global_position.y - sc.global_position.y) + sc.scroll_vertical - above)


func _bonus_label(menu: Node) -> Control:
	for label in menu.find_children("*", "Label", true, false):
		if (label as Label).text.begins_with("โบนัสเซต"):
			return label as Control
	return null


func _ready() -> void:
	var out := OS.get_environment("BOOK_SHOTS")
	if out == "":
		out = "user://"
	Game.set_process(false)
	WorldEvents.festival_enabled = false
	Game.new_profile(&"warrior", "มังกรฟ้า", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.profile.adv = 3
	Game.paragon()["level"] = 350
	Game.profile.inv = []
	for slot in Star350Gear.SLOTS:
		var piece := Star350Gear.item("warrior", slot)
		if EnhanceFx.can_enhance(piece):
			piece["plus"] = 10
		Game.profile.equip[slot] = piece
	Game.profile.attrs = StatBuild.ai_attrs(StatBuild.points_for(Game.MAX_LEVEL, 350), &"warrior", 3, Game.profile.equip, "บุก")
	var menu := GameMenu.new()
	add_child(menu)
	# The full set: the character page, then the bag with the worn helm's tooltip.
	menu.open_menu(&"character")
	await _shot(out, "s350_character.png")
	menu.open_menu(&"inventory")
	for _i in 3:
		await get_tree().process_frame
	menu._selected_index = -1
	menu._selected_slot = "helm"
	menu._rebuild()
	await _shot(out, "s350_helm_tooltip.png")
	_scroll_to(_bonus_label(menu), 120)
	await _shot(out, "s350_helm_tooltip_bonus.png")
	# ★250 → ★350 at the forge: a 250★ helm (+7) in the bag, the cost on hand.
	menu.queue_free()
	await get_tree().process_frame
	Game.profile.equip["helm"] = SetGearData.item("warrior", "helm")
	Game.profile.equip.helm["plus"] = 9
	var set_boots := SetGearData.item("warrior", "boots")
	set_boots["plus"] = 7
	Game.profile.equip.erase("boots")
	Game.add_item(set_boots)
	var set_ring := SetGearData.item("warrior", "ring")
	Game.add_item(set_ring)
	var sky_armor := Star350Gear.item("warrior", "armor")
	sky_armor["plus"] = 12
	Game.profile.equip["armor"] = sky_armor
	for id in ["purple", "pink", "chaos"]:
		Game.add_item(ItemData.jewel(id, 40))
	Game.add_item(ItemData.jewel(SkyIsleLoot.EGG, 3))
	Game.add_item(ItemData.jewel(Star500Gear.CORE, 20))
	menu = GameMenu.new()
	add_child(menu)
	menu.forge_mode = true
	menu.open_menu(&"inventory")
	for _i in 3:
		await get_tree().process_frame
	menu._selected_index = Game.profile.inv.find(set_boots)
	menu._rebuild()
	await _shot(out, "s350_upgrade_selected.png")
	_scroll_to(menu.find_child("GearUpgrade", true, false) as Control, 80)
	await _shot(out, "s350_upgrade_selected_scrolled.png")
	menu._selected_index = -1
	menu.set_craft_open = true
	menu._rebuild()
	for _i in 4:
		await get_tree().process_frame
	_scroll_to(menu.find_child("GearUpgradeIntro", true, false) as Control, 60)
	await _shot(out, "s350_upgrade_page.png")
	_scroll_to(menu.find_child("GearUp_0", true, false) as Control, 20)
	await _shot(out, "s350_upgrade_page2.png")
	# ★350 → ★500: the worn ★350 armour (+12) and the ชุดเทวาลัย cards.
	Game.paragon()["level"] = 500
	menu.set_craft_open = false
	menu._selected_slot = "armor"
	menu._rebuild()
	await _shot(out, "s500_upgrade_selected.png")
	_scroll_to(menu.find_child("GearUpgrade", true, false) as Control, 80)
	await _shot(out, "s500_upgrade_selected_scrolled.png")
	menu._selected_slot = ""
	menu.set_craft_open = true
	menu._rebuild()
	for _i in 4:
		await get_tree().process_frame
	_scroll_to(menu.find_child("Star500Intro", true, false) as Control, 80)
	await _shot(out, "s500_upgrade_cards.png")
	_scroll_to(menu.find_child("Star500Piece_boots", true, false) as Control, 40)
	await _shot(out, "s500_upgrade_cards2.png")
	get_tree().quit()
