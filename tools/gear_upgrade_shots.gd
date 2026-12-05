extends Node
## Screenshots of the blacksmith's tier upgrade (Game.upgrade_gear, GearUpgrade): a selected
## ★100 piece with the cost and the chance, a selected Eclipse ring, and the อัปเกรดชุดขั้นถัดไป
## section of the ผสมชุดเซต page listing every piece with its target and chance. Into the
## directory in the BOOK_SHOTS env var.
##   xvfb-run -a godot --rendering-driver opengl3 --resolution 1280x720 --path . res://tools/gear_upgrade_shots.tscn

func _shot(out: String, file: String) -> void:
	for _i in 5:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join(file))


func _ready() -> void:
	var out := OS.get_environment("BOOK_SHOTS")
	if out == "":
		out = "user://"
	Game.set_process(false)
	Game.new_profile(&"mage", "เตาตีเทพ", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.profile.adv = 3
	Game.paragon()["level"] = 200
	Game.profile.inv = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var boots := StarProgression.item(&"mage", 100, "boots", rng, StarProgression.MYTHIC_RARITY)
	boots["plus"] = 7
	Game.add_item(boots)
	var helm := StarProgression.item(&"mage", 50, "helm", rng, StarProgression.GEAR_RARITY)
	helm["plus"] = 3
	Game.add_item(helm)
	var armor := StarProgression.item(&"mage", 150, "armor", rng, StarProgression.GEAR_RARITY)
	armor["plus"] = 10
	Game.add_item(armor)
	var ring := StarProgression.item(&"mage", 200, "ring", rng, StarProgression.GEAR_RARITY)
	Game.add_item(ring)
	var weapon := StarProgression.item(&"mage", 200, "weapon", rng, StarProgression.GEAR_RARITY)
	weapon["plus"] = 12
	Game.profile.equip["weapon"] = weapon
	var amulet := StarProgression.item(&"mage", 200, "amulet", rng, StarProgression.MYTHIC_RARITY)
	Game.profile.equip["amulet"] = amulet
	Game.add_item(ItemData.jewel("purple", 24))
	Game.add_item(ItemData.jewel("pink", 15))
	Game.add_item(ItemData.jewel("chaos", 6))
	var menu := GameMenu.new()
	add_child(menu)
	menu.forge_mode = true
	menu.open_menu(&"inventory")
	for _i in 3:
		await get_tree().process_frame
	menu._selected_index = Game.profile.inv.find(boots)
	menu._rebuild()
	await _shot(out, "gear_upgrade_boots.png")
	menu._selected_index = Game.profile.inv.find(ring)
	menu._rebuild()
	await _shot(out, "gear_upgrade_ring.png")
	menu._selected_index = -1
	menu.set_craft_open = true
	menu._rebuild()
	for _i in 5:
		await get_tree().process_frame
	var head := menu.find_child("GearUpgradeIntro", true, false) as Control
	var scroll := menu.find_child("SetCraftScroll", true, false) as ScrollContainer
	if head != null and scroll != null:
		scroll.scroll_vertical = int(head.position.y) - 60
	await _shot(out, "gear_upgrade_page.png")
	if scroll != null:
		scroll.scroll_vertical += 420
	await _shot(out, "gear_upgrade_page2.png")
	# The 250★ set's ring line: the scales or the divine ring.
	Game.add_item(ItemData.jewel("lotus_scale", 6))
	Game.add_item(DivineGearData.item(&"mage", "ring", rng))
	menu._rebuild()
	for _i in 5:
		await get_tree().process_frame
	var ring_line := menu.find_child("SetPiece_ring", true, false) as Control
	scroll = menu.find_child("SetCraftScroll", true, false) as ScrollContainer
	if ring_line != null and scroll != null:
		scroll.scroll_vertical = int(ring_line.position.y) - 200
	await _shot(out, "set_ring_either.png")
	get_tree().quit()
