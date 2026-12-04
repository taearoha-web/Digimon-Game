extends Node
## Screenshots of the star page's star tree (ต้นไม้ดาว, StarTree): ★300 with nothing spent
## (rank 2+ locked), ★420 with points down two paths. Into the directory in the STAR500_SHOTS env var.
##   xvfb-run -a godot --rendering-driver opengl3 --path . res://tools/star500_shots.tscn

var out := ""


func _ready() -> void:
	out = OS.get_environment("STAR500_SHOTS")
	if out == "":
		out = "user://"
	Game.set_process(false)
	Game.new_profile(&"lancer", "ดาวห้าร้อย", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.profile.adv = JobData.GOD_ADV
	Game.profile.gold = 5000000
	Game.profile.paragon = {"level": 300, "exp": 0, "points": 0, "spent": 0, "tree": {}}
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"character")
	await _frames(4)
	_scroll_to_tree(menu)
	await _frames(3)
	_shot("0_star300_tree")
	Game.paragon().level = 420
	Game.paragon().exp = 12345
	for id in ["a1", "a2", "a3", "a4", "a5", "a6", "a7", "a8"]:
		Game.tree_spend(id, 40)
	for id in ["d1", "d2", "d4"]:
		Game.tree_spend(id, 25)
	menu._rebuild()
	await _frames(4)
	_scroll_to_tree(menu)
	await _frames(3)
	_shot("1_star420_tree")
	get_tree().quit()


## Scrolls the page so the star tree is in view.
func _scroll_to_tree(menu: Node) -> void:
	var box := menu.find_child("StarTree", true, false) as Control
	if box == null:
		return
	var node: Node = box.get_parent()
	while node != null and not node is ScrollContainer:
		node = node.get_parent()
	if node is ScrollContainer:
		(node as ScrollContainer).ensure_control_visible(box)
		(node as ScrollContainer).scroll_vertical = int(box.global_position.y - (node as ScrollContainer).global_position.y + (node as ScrollContainer).scroll_vertical - 260)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(shot_name + ".png"))
	print("shot ", shot_name)
