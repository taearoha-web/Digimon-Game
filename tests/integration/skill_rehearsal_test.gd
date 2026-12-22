extends "res://tests/integration/skill_art_sky_test.gd"
## SkillSignature.rehearse (the zone load plays the bar's skills once, unseen, so that their
## first real cast does not stall): every class skill rehearses without leaving a node, a
## spent budget or a late callback's error behind, and warm_bar runs each skill once.


func _ready() -> void:
	Game.set_process(false)
	GameSettings.load_settings()
	for cls in [&"warrior", &"archer", &"mage", &"priest", &"lancer", &"defender", &"assassin", &"summoner", &"darklord", &"bard"]:
		profile(cls)
		var nodes := get_child_count()
		for skill in ClassData.pool(cls):
			if SkillSignature.owns(skill):
				SkillSignature.rehearse(self, skill, Vector3(0, -80, 0))
				check(get_child_count() == nodes, "%s leaves nothing behind" % skill.id)
		check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "%s: the shared budget is free" % cls)
		check(VfxBudget.hero_counters() == {"particles": 0, "decorations": 0}, "%s: the hero's room is free" % cls)
	SkillSignature._warmed.clear()
	await SkillSignature.warm_bar(self, Vector3.ZERO)
	var known := SkillSignature._warmed.size()
	check(known > 0, "the bar's skills are rehearsed (%d)" % known)
	await SkillSignature.warm_bar(self, Vector3.ZERO)
	check(SkillSignature._warmed.size() == known, "each once a session")
	await get_tree().create_timer(3.0).timeout
	print("SKILL REHEARSAL: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	Game.has_profile = false
	get_tree().quit(1 if failures else 0)
