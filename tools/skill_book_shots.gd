extends Node
## Screenshots of the skill books and stat needs: the character page's stats, the skills
## page, the Skill Master and a book in the bag. Into the directory in the BOOK_SHOTS env var.
##   xvfb-run -a godot --rendering-driver opengl3 --path . res://tools/skill_book_shots.tscn

const TestHero := preload("res://tests/integration/test_hero.gd")
var out := ""


func _ready() -> void:
	out = OS.get_environment("BOOK_SHOTS")
	if out == "":
		out = "user://"
	Game.set_process(false)
	Game.new_profile(&"mage", "ตำราเวท", FaceKit.default_look())
	Game.profile.level = 60
	Game.profile.adv = 3
	Game.profile.points = StatBuild.points_for(60, 0)
	Game.profile.gold = 2000000
	TestHero.read_books()
	TestHero.meet_needs()
	# Five INT short, to show what is still lacking.
	Game.profile.attrs["int"] = int(Game.profile.attrs.get("int", 0)) - 5
	Game.profile.points = int(Game.profile.points) + 5
	# A book above the hero's level in the bag, to read later.
	var next_book := ""
	for skill in ClassData.pool(&"mage"):
		if SkillBook.is_book(skill) and int(skill.level) > 60 and int(skill.level) <= 75:
			next_book = String(skill.id)
			break
	if next_book != "":
		Game.add_item(SkillBook.item(next_book))
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"character")
	await _frames(5)
	_shot("0_stats")
	menu.show_tab(&"skills")
	await _frames(5)
	_shot("1_skills")
	menu.show_tab(&"inventory")
	await _frames(3)
	var bag: Array = Game.profile.inv
	for k in bag.size():
		if SkillBook.is_item(bag[k]):
			menu._selected_index = k
	menu._rebuild()
	await _frames(5)
	_shot("2_bag_book")
	menu.close_menu()
	var trainer := SkillTrainer.new()
	add_child(trainer)
	trainer.open_trainer()
	await _frames(5)
	_shot("3_skill_master")
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(shot_name + ".png"))
