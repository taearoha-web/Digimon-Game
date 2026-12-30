extends Node
## เบ่งเลือด (the Defender's "brace"): its party max HP grows with the skill's stars
## (+30% at ★1 .. +50% at ★5) and with the INT the player spent (+0.1% a point, up to
## +30%), and the real cast (Hero._apply_self_fx) puts that number on the hero.
##   godot --headless --path . res://tests/integration/brace_int_test.tscn
var failures: Array[String] = []
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("FAIL: ", message)


## The Priest and the Summoner cast every own buff they can carry (three buff slots and the
## heals among the attacks): all run together, in whichever order, and a recast adds none.
func _all_together() -> void:
	for cls: StringName in [&"priest", &"summoner"]:
		var last := {}
		for s: Dictionary in ClassData.pool(cls):
			if ClassData.is_buff_skill(s) and String(s.get("shape", "")) != "summon":
				last[ClassData.rank_id(s)] = s
		var skills: Array = last.values()
		var slots := skills.filter(func(s): return ClassData.in_buff_slot(s)).size()
		var free := skills.size() - slots
		check(BuffBook.own_limit(cls) == mini(slots, ClassData.BUFF_SLOTS) + free, "%s: room for %d buffs in the slots and %d among the attacks" % [cls, slots, free])
		Game.new_profile(cls, "Buff QA", {"gender": 0})
		Game.profile.level = 100
		var field := Node3D.new()
		add_child(field)
		var hero := Hero.new()
		field.add_child(hero)
		hero.field = field
		hero.set_physics_process(false)
		for order in 2:
			hero._buffs.clear()
			for s: Dictionary in skills + [skills[0]]:
				hero._apply_self_fx(hero._ranked(s))
			for s: Dictionary in skills:
				check(BuffBook.contains(hero._buffs, String(s.id), false), "%s: %s still runs with all cast" % [cls, s.id])
			check(BuffBook.group_count(hero._buffs, false) == skills.size(), "%s: %d own buffs together" % [cls, skills.size()])
			skills.reverse()
		field.free()


func _ready() -> void:
	Game.set_process(false)
	var skill := ClassData.find_skill(&"defender", "brace")
	check(not skill.is_empty(), "brace exists")
	var stars := {1: 0.30, 2: 0.35, 3: 0.40, 4: 0.45, 5: 0.50}
	var ints := {0: 0.0, 50: 0.05, 100: 0.10, 200: 0.20, 300: 0.30, 600: 0.30}
	for r in stars:
		var base := SkillRank.buff_value(skill.fx.buff, "hp", r)
		check(is_equal_approx(base, stars[r]), "★%d hp %.3f" % [r, base])
		for n in ints:
			var buff := SkillRank.with_int_hp(skill, {"hp": base, "guard": 0.1}, n)
			check(is_equal_approx(float(buff.hp), stars[r] + ints[n]), "★%d INT %d -> hp %.3f" % [r, n, float(buff.hp)])
			check(is_equal_approx(float(buff.guard), 0.1), "guard untouched")
	# Other skills get nothing.
	check(SkillRank.int_hp_bonus(ClassData.find_skill(&"defender", "iron_wall"), 300) == 0.0, "iron_wall has no INT bonus")
	# The Defender keeps four of its own buffs, the Priest five, the Summoner four, everyone
	# else three (BuffBook.own_limit).
	_all_together()
	check(BuffBook.own_limit(&"defender") == 4 and BuffBook.own_limit(&"warrior") == 3 and BuffBook.own_limit("defender") == 4, "own buff slots: Defender 4, others 3")
	var list: Array[Dictionary] = []
	for id in ["a", "b", "c", "d", "e"]:
		list = BuffBook.insert(list, {"def": 0.1, "secs": 60.0}, Color.WHITE, id, false, id, 1000, BuffBook.own_limit(&"defender"))
	check(BuffBook.group_count(list, false, 1000) == 4 and not BuffBook.contains(list, "a", false, 1000) and BuffBook.contains(list, "e", false, 1000), "a Defender keeps its newest four own buffs")
	var two: Array[Dictionary] = []
	for id in ["a", "b", "c", "d"]:
		two = BuffBook.insert(two, {"def": 0.1, "secs": 60.0}, Color.WHITE, id, false, id, 1000)
	check(BuffBook.group_count(two, false, 1000) == 3, "any other class keeps three")
	# The real cast.
	Game.new_profile(&"defender", "Brace QA", {"gender": 0})
	Game.profile.level = 100
	Game.profile.attrs["int"] = 200
	Game.profile.skills["brace"] = 5
	var hero := Hero.new()
	add_child(hero)
	hero.set_physics_process(false)
	var before := int(hero.stats.max_hp)
	hero._apply_self_fx(hero._ranked(skill))
	var hp_buff := 0.0
	for b in hero._buffs:
		if String((b as Dictionary).get("skill_id", "")) == "brace":
			hp_buff = float((b as Dictionary).get("hp", 0.0))
	check(is_equal_approx(hp_buff, 0.70), "cast at ★5 with 200 INT spent puts +70%% max HP (got %.3f)" % hp_buff)
	print("BRACE INT TEST: %d checks, %d failures (max hp %d before)" % [checks, failures.size(), before])
	get_tree().quit(1 if failures.size() > 0 else 0)
