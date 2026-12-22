extends "res://tests/integration/skill_art_sky_test.gd"
## The Lancer's and the Defender's class skills (combat/skill_art, _toon_kit.gd): they stand
## on the sky team's roots, so they keep every promise skill_art_sky_test checks.


func _init() -> void:
	classes = [&"lancer", &"defender"]
	cuts = [[&"lancer", "ragnarok_lance", 0.45], [&"defender", "world_bastion", 0.6]]
	least = 37
