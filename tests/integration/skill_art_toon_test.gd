extends "res://tests/integration/skill_art_sky_test.gd"
## The Lancer's, the Defender's (_toon_kit.gd) and the Warrior's class skills (combat/skill_art):
## they stand on the sky team's roots, so they keep every promise skill_art_sky_test checks.


func _init() -> void:
	classes = [&"lancer", &"defender", &"warrior"]
	cuts = [[&"warrior", "gladiator", 0.5], [&"lancer", "ragnarok_lance", 0.45], [&"defender", "world_bastion", 0.6]]
	least = 58
