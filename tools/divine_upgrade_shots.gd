extends Node
## Screenshots of the blacksmith's divine upgrade (Game.upgrade_divine): a selected Eclipse
## ★200 piece with the cost and the chance, and the section on the ผสมชุดเซต page. Into
## the directory in the BOOK_SHOTS env var.
##   xvfb-run -a godot --rendering-driver opengl3 --path . res://tools/divine_upgrade_shots.tscn

func _ready() -> void:
	var out := OS.get_environment("BOOK_SHOTS")
	if out == "":
		out = "user://"
	Game.set_process(false)
	Game.new_profile(&"mage", "เตาตีเทพ", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.profile.adv = 3
	Game.paragon()["level"] = DivineGearData.UPGRADE_FROM
	Game.profile.inv = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var boots := StarProgression.item(&"mage", 200, "boots", rng)
	boots["plus"] = 7
	Game.add_item(boots)
	var weapon := StarProgression.item(&"mage", 200, "weapon", rng)
	weapon["plus"] = 12
	Game.profile.equip["weapon"] = weapon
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
	for _i in 5:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("divine_upgrade.png"))
	Game.add_item(ItemData.jewel("chaos", 10))
	menu._selected_index = -1
	menu.set_craft_open = true
	menu._rebuild()
	for _i in 5:
		await get_tree().process_frame
	var head := menu.find_child("DivineUpgradeIntro", true, false) as Control
	var scroll := menu.find_child("SetCraftScroll", true, false) as ScrollContainer
	if head != null and scroll != null:
		scroll.scroll_vertical = int(head.position.y) - 60
	for _i in 5:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("divine_upgrade_page.png"))
	get_tree().quit()
