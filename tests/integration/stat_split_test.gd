extends Node
## Physical and magic attack apart (the owner's rule, HeroStats.magic_class): a magic class
## (main stat INT: mage, priest, summoner, bard) fights with magic attack only, every
## other class with physical attack only. Gear: a physical class takes an item's atk line
## (never matk), a magic class its matk line, an atk-only item's atk as magic attack, and
## on an item with both lines (the Legendary Guild Wings) the atk line does nothing for it.
## Gems: a ruby raises a physical class's attack only (its set too), a sapphire a magic
## class's attack, and everyone's MP. A save from before the split has the rubies socketed
## in a magic class's worn gear turned into sapphires of the same size, once (loose rubies
## stay), and the player is told. Tooltips say who a line or gem works for.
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
	return Game.profile


func _atk(profile: Dictionary) -> float:
	return float(HeroStats.compute(profile).atk)


## A real Lv.90 piece of [param slot] with these stats and gems (no + and no set).
func _item(slot: String, stats: Dictionary, gems := []) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(slot)
	var item := ItemData.generate(90, &"warrior", rng, 3, "ring")
	item["slot"] = slot
	item["plus"] = 0
	item["set"] = ""
	item["sockets"] = 3
	item["gems"] = gems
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
	check(magic == ["bard", "gunslinger", "mage", "priest", "summoner"], "the magic classes are the INT classes (%s)" % [magic])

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

	# Gems.
	for cls in [&"warrior", &"mage"]:
		var p := _hero(cls)
		var mag := HeroStats.magic_class(cls)
		p.equip["weapon"] = _item("weapon", {"atk": 500})
		var plain := HeroStats.compute(p)
		p.equip.weapon.gems = ["ruby_4", "ruby_4", "ruby_4"]
		var ruby := HeroStats.compute(p)
		p.equip.weapon.gems = ["sapphire_4", "sapphire_4", "sapphire_4"]
		var sapph := HeroStats.compute(p)
		var share := 3.0 * float(ItemData.GEMS.ruby.values[4]) * (1.0 + ItemData.GEM_RESONANCE)
		if mag:
			check(is_equal_approx(float(ruby.atk), float(plain.atk)), "mage: rubies add no attack")
			check(is_equal_approx(float(sapph.atk), float(plain.atk) * (1.0 + share)), "mage: sapphires add magic attack")
		else:
			check(is_equal_approx(float(ruby.atk), float(plain.atk) * (1.0 + share)), "warrior: rubies add attack")
			check(is_equal_approx(float(sapph.atk), float(plain.atk)), "warrior: sapphires add no attack")
		check(int(sapph.max_mp) > int(plain.max_mp), "%s: sapphires raise MP for everyone" % cls)
		# Twelve rubies: the ruby set for a physical class only.
		for slot in ["weapon", "armor", "helm", "boots"]:
			p.equip[slot] = _item(slot, {"def": 10}, ["ruby_0", "ruby_0", "ruby_0"])
		check((String(HeroStats.compute(p).gem_set) == "ruby") != mag, "%s: the ruby set is a physical class's only" % cls)

	# Old saves: socketed rubies of a magic class become sapphires once; loose ones stay.
	var old := _hero(&"bard").duplicate(true)
	old.flags.erase(Game.GEM_SPLIT_FLAG)
	old.equip["weapon"] = _item("weapon", {"matk": 100}, ["ruby_2", "topaz_1", "ruby_4"])
	old.equip["ring"] = _item("ring", {"atk": 10}, ["ruby_0"])
	old.inv = [ItemData.gem("ruby", 3, 2)]
	check(Game.migrate_gem_split(old) == 3, "three socketed rubies change")
	check(old.equip.weapon.gems == ["sapphire_2", "topaz_1", "sapphire_4"] and old.equip.ring.gems == ["sapphire_0"], "each to a sapphire of its size (%s)" % [old.equip.weapon.gems])
	check(String(old.inv[0].id) == "ruby_3", "loose rubies in the bag stay")
	check(int(old.flags[Game.GEM_SPLIT_NOTE]) == 3 and int(old.flags[Game.GEM_SPLIT_FLAG]) == 1, "the flag is set and the count kept for the message")
	old.equip.weapon.gems = ["ruby_1"]
	check(Game.migrate_gem_split(old) == 0 and old.equip.weapon.gems == ["ruby_1"], "it happens once")
	var fighter := _hero(&"warrior").duplicate(true)
	fighter.flags.erase(Game.GEM_SPLIT_FLAG)
	fighter.equip["weapon"] = _item("weapon", {"atk": 100}, ["ruby_2"])
	check(Game.migrate_gem_split(fighter) == 0 and fighter.equip.weapon.gems == ["ruby_2"], "a physical class keeps its rubies")
	# The whole load path (Game._repair) migrates and the player is told once.
	var saved := _hero(&"mage").duplicate(true)
	saved.flags.erase(Game.GEM_SPLIT_FLAG)
	saved.equip["weapon"] = _item("weapon", {"matk": 100}, ["ruby_3"])
	var repaired := Game._repair(saved.duplicate(true))
	check(repaired.equip.weapon.gems == ["sapphire_3"], "loading an old caster save swaps its socketed rubies")
	var told := []
	var hear := func(text: String, _kind: StringName) -> void:
		if text.contains("ไพลิน"):
			told.append(text)
	Game.toast.connect(hear)
	Game.profile = repaired
	Game.has_profile = true
	Game._announce_gem_split()
	await get_tree().create_timer(2.3).timeout
	Game._announce_gem_split()
	await get_tree().create_timer(2.3).timeout
	check(told.size() == 1 and String(told[0]).contains("ไพลิน") and String(told[0]).contains("1"), "the player is told once (%s)" % [told])
	check(not Game.profile.flags.has(Game.GEM_SPLIT_NOTE), "the note is cleared once told")
	Game.toast.disconnect(hear)
	# A sheet a rival fights with (an old caster save it reads) fights with sapphires.
	var info := {"member": {"class": "priest", "name": "QA", "level": 90}, "profile": saved.duplicate(true), "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0},
		"difficulty": 1.0, "look": FaceKit.default_look()}
	var rival := Rival.new()
	rival.setup_rival(info, Vector3.ZERO, null, "QA")
	check(rival._profile.equip.weapon.gems == ["sapphire_3"] and info.profile.equip.weapon.gems == ["ruby_3"], "a rival's caster sheet fights with sapphires (its source untouched)")
	rival.free()
	# World players plan sapphires for the casters.
	for cls in ClassData.IDS:
		var plan := WorldGear.gem_plan(String(cls))
		if HeroStats.magic_class(cls):
			check(String(plan.main) == "sapphire", "%s plans sapphires" % cls)
		else:
			check(String(plan.main) != "sapphire", "%s does not plan sapphires" % cls)

	# Tooltips.
	_hero(&"mage")
	var both := ItemData.stat_lines(_item("wings", {"atk": 10, "matk": 10}))
	check(" ".join(both).contains("ไม่มีผลกับสายเวทย์") and " ".join(both).contains("ใช้กับสายเวทย์เท่านั้น"), "an item with both lines says which works for whom (%s)" % [both])
	check(" ".join(ItemData.stat_lines(_item("weapon", {"atk": 10}))).contains("สายเวทย์ได้เป็นพลังโจมตีเวทย์"), "a caster sees an atk-only item's attack as magic attack")
	_hero(&"warrior")
	check(not " ".join(ItemData.stat_lines(_item("weapon", {"atk": 10}))).contains("สายเวทย์"), "a fighter sees a plain atk line")
	check(" ".join(ItemData.stat_lines(ItemData.gem("ruby", 1))).contains("ไม่มีผลกับสายเวทย์"), "the ruby says it does nothing for casters")
	check(" ".join(ItemData.stat_lines(ItemData.gem("sapphire", 1))).contains("สายเวทย์เท่านั้น"), "the sapphire says its attack is the casters'")
	check(ItemData.gem_tooltip(ItemData.gem_info({"id": "ruby_1"})).contains("สายกายภาพเท่านั้น"), "the gem tooltip says it too")
	print("STAT SPLIT: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)
