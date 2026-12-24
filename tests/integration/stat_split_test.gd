extends Node
## Physical and magic attack apart (the owner's rule, HeroStats.magic_class): a magic class
## (main stat INT: mage, priest, summoner, bard) fights with magic attack only, every
## other class with physical attack only. Gear: a physical class takes an item's atk line
## (never matk), a magic class its matk line, an atk-only item's atk as magic attack, and
## on an item with both lines (the Legendary Guild Wings) the atk line does nothing for it.
## Tooltips say who a line works for.
##   godot --headless --path . res://tests/integration/stat_split_test.tscn

var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _hero(cls: StringName) -> Dictionary:
	Game.new_profile(cls, "แยกQA", FaceKit.default_look())
	Game.profile.level = 90
	Game.profile.equip = {}
	# Enough points in the stat a test weapon asks for (StatBuild.need), so it counts.
	var need := StatBuild.need(_item("weapon", {}), cls, Game.adv())
	Game.profile.attrs = {"str": 0, "int": 0, "dex": 0, "vit": 0}
	if not need.is_empty():
		Game.profile.attrs[String(need.stat)] = int(need.points)
	return Game.profile


func _atk(profile: Dictionary) -> float:
	return float(HeroStats.compute(profile).atk)


## A real Lv.90 piece of [param slot] with these stats (no + and no set).
func _item(slot: String, stats: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(slot)
	var item := ItemData.generate(90, &"warrior", rng, 3, "ring")
	item["slot"] = slot
	item["plus"] = 0
	item["set"] = ""
	item["stats"] = stats
	return item


func _ready() -> void:
	Game.set_process(false)
	# Which classes are magic.
	var magic := []
	for cls in ClassData.IDS:
		if HeroStats.magic_class(cls):
			magic.append(String(cls))
	magic.sort()
	check(magic == ["bard", "gunslinger", "lunar", "mage", "parasol", "priest", "summoner"], "the magic classes are the INT classes (%s)" % [magic])

	# Gear lines.
	for cls in [&"warrior", &"mage"]:
		var p := _hero(cls)
		var bare := _atk(p)
		var mag := HeroStats.magic_class(cls)
		p.equip["weapon"] = _item("weapon", {"atk": 500})
		var with_atk := _atk(p)
		p.equip["weapon"] = _item("weapon", {"matk": 500})
		var with_matk := _atk(p)
		p.equip["weapon"] = _item("weapon", {"atk": 500, "matk": 500})
		var with_both := _atk(p)
		check(with_atk > bare + 1.0, "%s: an atk-only item adds attack (generic gear: magic attack for a caster)" % cls)
		if mag:
			check(with_matk > bare + 1.0, "mage: a matk line adds attack")
			check(is_equal_approx(with_both, with_matk), "mage: on an item with both lines the atk line does nothing (%.0f vs %.0f)" % [with_both, with_matk])
			check(is_equal_approx(with_atk, with_matk), "mage: an atk-only item counts its atk as magic attack, the same amount")
		else:
			check(is_equal_approx(with_matk, bare), "warrior: a matk line does nothing")
			check(is_equal_approx(with_both, with_atk), "warrior: on an item with both lines only atk counts")
		var gb := HeroStats.gear_bonus(p)
		check(int(gb.matk if mag else gb.atk) == 500 and int(gb.atk if mag else gb.matk) == 0, "%s: gear_bonus counts 500 once, in its own attack (%s)" % [cls, gb])
	# The Legendary Guild Wings (both lines): a caster no longer adds both.
	var lw := _hero(&"priest")
	lw.equip["wings"] = _item("wings", LegendWings.STATS.duplicate())
	check(int(HeroStats.gear_bonus(lw).matk) == int(LegendWings.STATS.matk) and int(HeroStats.gear_bonus(lw).atk) == 0, "priest: the guild wings give their matk only")

	# Tooltips.
	_hero(&"mage")
	var both := ItemData.stat_lines(_item("wings", {"atk": 10, "matk": 10}))
	check(" ".join(both).contains("ไม่มีผลกับสายเวทย์") and " ".join(both).contains("ใช้กับสายเวทย์เท่านั้น"), "an item with both lines says which works for whom (%s)" % [both])
	check(" ".join(ItemData.stat_lines(_item("weapon", {"atk": 10}))).contains("สายเวทย์ได้เป็นพลังโจมตีเวทย์"), "a caster sees an atk-only item's attack as magic attack")
	_hero(&"warrior")
	check(not " ".join(ItemData.stat_lines(_item("weapon", {"atk": 10}))).contains("สายเวทย์"), "a fighter sees a plain atk line")
	print("STAT SPLIT: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)
