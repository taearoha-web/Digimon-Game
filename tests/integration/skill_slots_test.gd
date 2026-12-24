extends Node
## The bar of 8 skill slots and 3 buff slots (ClassData.SLOTS / BUFF_SLOTS, Game.loadout):
## which skill goes where, an old bar of 8 moved over once, a skill taken off staying off
## over a save, the HUD's 11 buttons clear of each other and the Z X V keys, the skill
## page (SkillBarView), and AI players under the same limit.
## godot --headless --path . res://tests/integration/skill_slots_test.tscn
const TestHero := preload("res://tests/integration/test_hero.gd")
var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.set_process(false)
	GameSettings.load_settings()
	InputSetup.ensure_defaults()
	_kinds()
	_old_bars()
	_equip_rules()
	_layout()
	_ai()
	await _page()
	await _field()
	print("SKILL SLOTS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _hero(cls: StringName, level := 100, adv := 4, stars := 0) -> void:
	Game.new_profile(cls, "Slots QA", FaceKit.default_look())
	Game.profile.level = level
	Game.profile.adv = adv
	Game.profile["paragon"] = {"level": stars}
	TestHero.ready_skills()


func _count(bar: Array, from: int, to: int) -> int:
	return bar.slice(from, to).filter(func(id): return String(id) != "").size()


## The bar holds every skill in a slot of its kind.
func _sound(cls: StringName, bar: Array) -> bool:
	for i in bar.size():
		var id := String(bar[i])
		if id != "" and (ClassData.in_buff_slot(ClassData.find_skill(cls, id)) != ClassData.is_buff_index(i) or bar.find(id) != i):
			return false
	return bar.size() == ClassData.BAR


func _kinds() -> void:
	check(ClassData.SLOTS == 8 and ClassData.BUFF_SLOTS == 3 and ClassData.BAR == 11, "8 skill slots and 3 buff slots")
	for cls in ClassData.IDS:
		for skill in ClassData.pool(cls):
			var buff := ClassData.in_buff_slot(skill)
			if String(skill.shape) == "summon" or BuffBook.is_song_skill(skill) or skill.get("fx", {}).has("recall") or float(skill.get("mult", 0.0)) > 0.0:
				check(not buff, "%s: %s (attack, summon or song) takes a skill slot" % [cls, skill.id])
			if skill.has("skill_line"):
				var first := ClassData.find_skill(cls, String(skill.skill_line))
				check(buff == ClassData.in_buff_slot(first), "%s: every stage of %s goes in the same kind of slot" % [cls, skill.skill_line])
	for id in ["prayer", "miracle"]:
		check(not ClassData.in_buff_slot(ClassData.find_skill(&"priest", id)), "the Priest's heal %s takes a skill slot" % id)
	check(ClassData.in_buff_slot(ClassData.find_skill(&"defender", "brace")), "เบ่งเลือด takes a buff slot")


func _old_bars() -> void:
	# A Warrior ★500 whose 8 slots held four buffs.
	_hero(&"warrior", 100, JobData.ASCEND_ADV, 500)
	var data: Dictionary = Game.profile.duplicate(true)
	data.erase("bar_off")
	data["skills"] = {"raving": 5, "concentration": 4}
	data["skill_use"] = {"raving": [900, 100]}
	data["loadout"] = ["concentration", "raving", "holy_valor", "royal_vanguard", "sovereign_awakening", "celestial_swordfall", "impact", "divine_edict"]
	var moved := Game._repair(data.duplicate(true))
	check(moved.loadout.slice(8) == ["concentration", "holy_valor", "royal_vanguard"], "the old bar's first three buffs move to B1-B3 %s" % [moved.loadout])
	check(moved.loadout[1] == "raving" and moved.loadout[5] == "celestial_swordfall" and moved.loadout[6] == "impact" and moved.loadout[7] == "divine_edict", "the other skills keep their slots")
	check(not moved.loadout.has("sovereign_awakening") and moved.bar_off.has("sovereign_awakening"), "the fourth buff comes off")
	check(_count(moved.loadout, 0, 8) == 8, "the freed slots are filled %s" % [moved.loadout])
	check(int(moved.skills.raving) == 5 and int(moved.skills.concentration) == 4 and int(moved.skill_use.raving[0]) == 900, "stars and uses stay")
	check(Game._repair(moved.duplicate(true)).loadout == moved.loadout, "moved once: a second load changes nothing")
	check(Game._valid_profile(moved.duplicate(true)), "the moved save passes the save check")
	Game.profile = moved
	Game.fill_loadout()
	check(Game.loadout() == moved.loadout, "nothing changes when the bar is filled again")
	# A Defender: เบ่งเลือด first, wherever it was.
	_hero(&"defender", 100, 4, 200)
	data = Game.profile.duplicate(true)
	data.erase("bar_off")
	data["loadout"] = ["iron_wall", "thorn_guard", "eternal_aegis", "shield_bash", "shield_slam", "provoke", "ground_quake", "brace"]
	moved = Game._repair(data)
	check(moved.loadout.slice(8) == ["brace", "iron_wall", "thorn_guard"], "เบ่งเลือด keeps a buff slot %s" % [moved.loadout])
	# Damaged data never breaks the bar.
	data = Game.profile.duplicate(true)
	data["loadout"] = ["nonsense", "raving"]
	data["bar_off"] = ["nonsense", "brace", "brace"]
	moved = Game._repair(data)
	check(_sound(&"defender", moved.loadout) and moved.bar_off == ["brace"], "unknown ids leave the bar and the taken-off list")
	data["bar_off"] = [3]
	check(not Game._valid_profile(data), "a taken-off list of numbers is refused")
	for cls in ClassData.IDS:
		for step in [[1, 0, 0], [30, 1, 0], [70, 3, 0], [100, 4, 200], [100, JobData.ASCEND_ADV, 500]]:
			_hero(cls, step[0], step[1], step[2])
			Game.fill_loadout()
			check(_sound(cls, Game.loadout()), "%s Lv.%d ★%d: every skill in a slot of its kind %s" % [cls, step[0], step[2], Game.loadout()])
			var old := Game.loadout().slice(8) + Game.loadout().slice(0, 5)
			var was: Dictionary = Game.profile.duplicate(true)
			was["loadout"] = old
			was = Game._repair(was)
			check(_sound(cls, was.loadout) and old.all(func(id): return id == "" or was.loadout.has(id)), "%s Lv.%d ★%d: an old bar keeps all its skills %s" % [cls, step[0], step[2], was.loadout])
		check(_count(Game.loadout(), 0, 8) == 8 and _count(Game.loadout(), 8, 11) == mini(3, Game.skill_pool().filter(func(s): return ClassData.in_buff_slot(s)).size()), "%s ★500: the empty slots hold star skills %s" % [cls, Game.loadout()])


func _equip_rules() -> void:
	_hero(&"warrior", 100, 5, 300)
	Game.fill_loadout()
	var bar: Array = Game.loadout()
	check(not Game.equip_skill("raving", 8) and not Game.equip_skill("concentration", 0) and not Game.equip_skill("raving", 11), "a skill goes only in a slot of its kind")
	var b1 := String(bar[8])
	var b2 := String(bar[9])
	check(Game.equip_skill(b1, 9) and bar[8] == b2 and bar[9] == b1, "two buffs swap places")
	var slot := bar.find("raving")
	check(Game.unequip_skill(slot) and bar[slot] == "", "ถอด empties the slot")
	Game.fill_loadout()
	bar = Game.loadout()
	check(not bar.has("raving"), "a skill taken off is not put back by itself")
	Game.slot = 9
	Game.save()
	check(Game.load_game(9) and not Game.loadout().has("raving") and Game.off_bar().has("raving"), "nor by a load")
	var at := ClassData.empty_slot(Game.loadout(), ClassData.find_skill(&"warrior", "raving"))
	if at < 0:
		at = 0
	check(Game.equip_skill("raving", at) and not Game.off_bar().has("raving"), "until the player puts it on again")
	Game.delete_save(9)
	_hero(&"defender", 100, 4, 200)
	Game.fill_loadout()
	bar = Game.loadout()
	slot = bar.find("brace")
	check(ClassData.is_buff_index(slot) and not Game.unequip_skill(slot) and bar[slot] == "brace", "เบ่งเลือด cannot be taken off")
	# The Ascension's two skills find their place on a full bar.
	_hero(&"warrior", 100, JobData.ASCEND_ADV, 500)
	Game.profile["loadout"] = ["raving", "impact", "brutal_swing", "roar", "sword_blast", "rage_of_zecram", "lionfang_cleave", "crown_breaker", "concentration", "holy_valor", "royal_vanguard"]
	AscensionData._put_on_bar()
	bar = Game.loadout()
	check(bar[7] == "emperor_heavensword" and bar[10] == "sovereign_awakening" and _sound(&"warrior", bar), "the ultimate and the ★500 buff take the last slot of their kind %s" % [bar])


func _layout() -> void:
	for canvas in [Vector2(1558, 720), Vector2(1565, 720), Vector2(1280, 720), Vector2(1280, 960), Vector2(1280, 800)]:
		var lay := HUD.action_layout(canvas)
		var all: Array = [[lay.attack, HUD.ATTACK_RADIUS], [lay.raven, 28.0], [lay.raven_mode, 28.0], [lay.team_buff, HUD.TEAM_BUFF_RADIUS], [lay.rally, HUD.TEAM_BUFF_RADIUS]]
		for c in lay.skills:
			all.append([c, HUD.SKILL_RADIUS])
		for c in lay.buffs:
			all.append([c, HUD.BUFF_RADIUS + 3.0])
		for c in lay.utility:
			all.append([c, 28.0])
		var clear := true
		for i in all.size():
			for j in i:
				if (all[i][0] as Vector2).distance_to(all[j][0]) < float(all[i][1]) + float(all[j][1]) + 4.0:
					clear = false
		check(clear and lay.buffs.size() == 3, "every action button is clear of the others (%s)" % canvas)
		for i in 3:
			check(is_equal_approx(lay.buffs[i].x, lay.skills[i].x) and lay.buffs[i].y < lay.skills[i].y, "B%d sits over skill %d (%s)" % [i + 1, i + 1, canvas])


## Every AI fighter and companion: at most 3 buffs and 8 other skills.
func _ai() -> void:
	for cls in ClassData.IDS:
		for stars in [0, 300, 500]:
			var sheet := {"class": String(cls), "level": 100, "adv": JobData.ASCEND_ADV if stars >= 500 else 4, "attrs": {}, "equip": {}, "skills": {}, "paragon": {"level": stars}}
			var info := {"member": {"class": String(cls), "name": "Bot %s" % cls, "level": 100}, "profile": sheet, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}, "difficulty": 0.9, "look": {}}
			var rival := Rival.new()
			rival.setup_rival(info, Vector3.ZERO, null, "")
			var bar: Array = rival.usable()
			var buffs := bar.filter(func(s): return ClassData.in_buff_slot(s)).size()
			check(buffs <= 3 and bar.size() - buffs <= 8, "%s ★%d: an AI carries %d buffs and %d skills" % [cls, stars, buffs, bar.size() - buffs])
			check(bar == rival.usable() and bar.size() >= 8, "%s ★%d: a steady pick" % [cls, stars])
			if cls == &"darklord":
				check(bar.any(func(s): return s.fx.has("recall")), "the Dark Lord keeps Summon")
			if cls == &"priest":
				check(bar.any(func(s): return s.id == "prayer") and bar.any(func(s): return s.id == "miracle"), "the Priest keeps its heals")
			rival.free()
			# The player's own character fights with the bar its save holds.
			var own := ClassData.bar_of(cls, ClassData.line_ids(cls).slice(0, 3))
			info.profile = sheet.merged({"loadout": own})
			info["faithful"] = true
			rival = Rival.new()
			rival.setup_rival(info, Vector3.ZERO, null, "")
			check(rival.usable().map(func(s): return ClassData.rank_id(s)).all(func(id): return own.has(id)) and rival.usable().size() == 3, "%s ★%d: the player's own character uses its own bar" % [cls, stars])
			rival.free()
	# Uses are shared among the skills of each kind, as they are for the hero.
	var ranks := WorldPlayers.skill_ranks(&"warrior", 100, 500, true)
	check(ranks.size() > 11, "a world player ranks every skill it knows")


func _companion(zone: Zone) -> void:
	var m := WorldPlayers.member(0)
	for cls in [&"warrior", &"defender", &"bard", &"priest"]:
		m["class"] = String(cls)
		m["level"] = 100
		m["stars"] = 500
		var c := Companion.new()
		c.setup(m, 0, zone.hero, zone)
		zone.add_child(c)
		c._ascend_ok = true
		c._ascend_level = 100
		c._ascend_stars = Game.party_stars(m)
		c._ascend_at = Time.get_ticks_msec() * 0.001 + 60.0
		var bar: Array = c._bar_skills()
		var buffs := bar.filter(func(s): return ClassData.in_buff_slot(s))
		check(buffs.size() <= 3 and bar.size() - buffs.size() <= 8 and bar.size() >= 5, "a party member %s carries %d buffs and %d skills" % [cls, buffs.size(), bar.size() - buffs.size()])
		check(cls != &"defender" or bar.any(func(s): return s.id == "brace"), "a party Defender keeps เบ่งเลือด")
		c.free()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _press(root: Node, path: String) -> bool:
	var b := root.find_child(path, true, false) as Button
	if b == null or b.disabled:
		return false
	b.pressed.emit()
	await _frames(12)
	return true


func _page() -> void:
	_hero(&"warrior", 100, 5, 300)
	Game.fill_loadout()
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"skills")
	await _frames(12)
	for i in ClassData.BAR:
		check(menu.find_child("BarSlot_" + ClassData.slot_name(i), true, false) != null, "the page shows slot %s" % ClassData.slot_name(i))
	var fight := Game.skill_pool().filter(func(s): return not ClassData.in_buff_slot(s))
	check(menu.find_children("SkillCard_*", "", true, false).size() == fight.size(), "the first tab lists the %d fighting skills" % fight.size())
	# ถอด, then ใส่ into the empty slot.
	var at := Game.loadout().find("raving")
	check(await _press(menu.find_child("SkillCard_raving", true, false), "Equip") and Game.loadout()[at] == "", "ถอด on a card empties its slot")
	check(await _press(menu.find_child("SkillCard_raving", true, false), "Equip") and Game.loadout()[at] == "raving", "ใส่ with no slot picked takes the empty one")
	# A full bar asks for a slot; a picked slot takes the skill.
	var out := ""
	for skill in fight:
		if Game.skill_unlocked(skill) and not Game.loadout().has(ClassData.rank_id(skill)):
			out = ClassData.rank_id(skill)
	check(out != "", "a skill waits off the full bar")
	var before: Array = Game.loadout().duplicate()
	await _press(menu.find_child("SkillCard_" + out, true, false), "Equip")
	check(Game.loadout() == before, "a full bar changes nothing until a slot is picked")
	await _press(menu, "BarSlot_3")
	await _press(menu.find_child("SkillCard_" + out, true, false), "Equip")
	check(Game.loadout()[2] == out and not Game.loadout().has(String(before[2])), "the picked slot takes the skill")
	await _press(menu, "BarSlot_1")
	await _press(menu, "BarSlot_2")
	check(Game.loadout()[0] == before[1] and Game.loadout()[1] == before[0], "a second slot tapped swaps the two")
	# A buff slot opens the buff tab.
	await _press(menu, "BarSlot_B1")
	var buffs := Game.skill_pool().filter(func(s): return ClassData.in_buff_slot(s))
	check(menu.find_children("SkillCard_*", "", true, false).size() == buffs.size() and buffs.size() >= 3, "a buff slot shows the %d buffs" % buffs.size())
	# The card opens its details and closes them.
	var card := menu.find_child("SkillCard_concentration", true, false)
	(card.find_child("Open", true, false) as Button).pressed.emit()
	await _frames(3)
	var text := " ".join(menu.find_children("*", "Label", true, false).map(func(l): return String(l.text)))
	check(menu.find_child("SkillUse_concentration", true, false) != null and text.contains(String(Game.skill_pool().filter(func(s): return ClassData.rank_id(s) == "concentration")[0].desc)), "a card tapped shows its description and star progress")
	(card.find_child("Open", true, false) as Button).pressed.emit()
	await _frames(3)
	check(menu.find_child("SkillUse_concentration", true, false) == null, "and closes on a second tap")
	await _press(menu, "SkillTab_passive")
	check(menu.find_children("SkillCard_*", "", true, false).is_empty() and " ".join(menu.find_children("*", "Label", true, false).map(func(l): return String(l.text))).contains(String(Game.passive_pool()[0].name)), "the last tab lists the passives")
	menu.queue_free()
	await _frames(2)


func _field() -> void:
	_hero(&"defender", 100, 4, 200)
	Game.fill_loadout()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	await main.go(&"meadow", true)
	await get_tree().create_timer(0.5).timeout
	_companion(main.zone)
	var hero: Hero = main.zone.hero
	hero._invulnerable_until = Time.get_ticks_msec() + 600000
	hero.refresh_stats()
	Game.profile.mp = 99999
	main.hud.visible = true
	check(main.hud.skill_slots.size() == 11, "the HUD has 11 slots")
	main.hud._update_skills()
	for i in 11:
		var slot: SkillSlot = main.hud.skill_slots[i]
		check(slot.buff_slot == (i >= 8) and slot.slot_text() == ClassData.slot_name(i), "slot %d is %s" % [i, slot.slot_text()])
	var keys := [KEY_Z, KEY_X, KEY_V]
	for k in 3:
		var id := String(Game.loadout_skills()[8 + k].id)
		hero._cast_until = 0
		hero.cooldowns.clear()
		var ev := InputEventKey.new()
		ev.physical_keycode = keys[k]
		ev.pressed = true
		main.hud._unhandled_input(ev)
		check(float(hero.cooldowns.get(id, 0.0)) > 0.0, "key %s casts %s from B%d" % [OS.get_keycode_string(keys[k]), id, k + 1])
	# Auto hunting puts the missing buffs up before it attacks.
	hero._buffs.clear()
	hero.cooldowns.clear()
	hero._cast_until = 0
	hero.last_cast_id = ""
	hero._auto_cast(1.0)
	check(hero.last_cast_id == String(Game.loadout_skills()[8].id), "auto casts the buffs first (%s)" % hero.last_cast_id)
	# A skill that needs wings, with none on, never holds up the rest of the bar.
	hero.visual.equip.erase("wings")
	hero.cooldowns.clear()
	hero._cast_until = 0
	hero.last_cast_id = ""
	for k in [8, 9, 10]:
		Game.profile.loadout[k] = ""
	Game.profile.loadout[0] = "heavens_bulwark"
	Game.profile.loadout[1] = ClassData.rank_id(ClassData.pool(&"defender")[0])
	var asked: Array[String] = []
	hero.message.connect(func(text: String): asked.append(text))
	var foe := Mob.new()
	foe.setup(&"pink_slime", 1, hero.global_position + Vector3(2, 0, 0), hero)
	main.zone.add_child(foe)
	foe.global_position = hero.global_position + Vector3(2, 0, 0)
	foe.hp = 100000000
	foe.max_hp = foe.hp
	hero.set_target(foe)
	hero._pending = {}
	hero._auto_cast(1.0)
	check(not asked.has("ต้องสวมปีกก่อนใช้สกิลนี้"), "auto never asks for wings %s" % [asked])
	check(not hero._pending.is_empty() or hero.last_cast_id != "", "auto goes on to the next skill of the bar")
	# Every skill of a full bar gets its turn, the first slots more often (Hero.AUTO_TURN): a
	# minute of auto by hand, a cast a second, every cooldown at the 5 s cap.
	Game.profile.loadout = ["", "", "", "", "", "", "", "", "", "", ""]
	var picked := {}
	var put := 0
	for skill in Game.skill_pool():
		if put < 8 and String(skill.shape) in ["single", "burst", "blast", "fan"] and not bool(skill.get("requires_wings", false)) and Game.skill_unlocked(skill):
			Game.profile.loadout[put] = ClassData.rank_id(skill)
			put += 1
	foe._stun = 9999.0
	hero.cooldowns.clear()
	hero._auto_waits.clear()
	for second in 60:
		Game.profile.mp = 99999
		foe.hp = foe.max_hp
		hero._cast_until = 0
		hero._pending = {}
		hero.last_cast_id = ""
		hero._auto_cast(1.0)
		var id := String(hero._pending.get("id", ""))
		if id != "":
			picked[id] = int(picked.get(id, 0)) + 1
		for k in hero.cooldowns.keys():
			hero.cooldowns[k] = maxf(0.0, float(hero.cooldowns[k]) - 1.0)
		if id != "":
			hero.cooldowns[id] = 5.0
		for k in hero._auto_waits.keys():
			hero._auto_waits[k] = int(hero._auto_waits[k]) - 1000
	check(put >= 6 and picked.size() == put, "auto gives every one of %d skills its turn %s" % [put, picked])
	main.queue_free()
	await _frames(2)
