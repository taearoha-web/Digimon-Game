extends Node
## The first five minutes (headless): a fresh Lv.1 hero in the village starts the tutorial
## (Tutorial on Main) at step 1 with an online world player force-joined as the guide, who
## greets through the world chat; the steps finish from the game state alone (a quest taken,
## a potion added, the first field, three kills and the quest's count, a quest turned in),
## each with a hint toast repeated while pending and its villager marked; the finish gives five potions, marks flags["tut"] 99 and
## the guide says goodbye and leaves; a Lv.6 hero and a hero with tut 99 never start, and a
## hero reaching Lv.6 midway ends it silently.
##   godot --headless --path . res://tests/integration/tutorial_test.tscn
var failures := 0
var checks := 0
var main: Node
var chat: Array = []
var toasts: Array = []


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _ready() -> void:
	WorldPlayers.clear_bonus()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await _wait(0.3)
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	check(main.tutorial != null and main.tutorial is Tutorial, "Main carries the tutorial")
	Game.world_chat.connect(func(speaker: String, text: String, _c: Color): chat.append([speaker, text]))
	Game.toast.connect(func(text: String, _kind: StringName): toasts.append(text))
	# A busy moment of the world's third day: plenty of low-level players online.
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + 2.4 * 86400.0 - WorldPlayers.now()
	await _fresh_hero()
	await _the_arrow_leads()
	await _lv6_never_starts()
	await _done_never_starts()
	await _lv6_midway()
	await _rewards_with_a_full_bag()
	_closed_while_fallen()
	_several_levels_at_once()
	_quest_before_its_map()
	print("TUTORIAL: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _new_hero(level := 1) -> void:
	Game.new_profile(ClassData.DEFAULT, "มือใหม่", FaceKit.default_look())
	Game.profile.level = level
	Game.profile.hp = Game.stats_now().max_hp
	Game.playing = true
	main.hud.visible = true
	main._traveling = false
	await main.go(&"town", true)
	await _wait(1.0)


## The texts in the toast lane, top to bottom.
func _lane(layer: ToastLayer) -> Array:
	return layer._stack.get_children().map(func(p: Node) -> String: return (p.get_child(0).get_child(1) as Label).text)


func _count(text: String) -> int:
	return toasts.filter(func(t: String) -> bool: return t.begins_with(text)).size()


func _hp_potions() -> int:
	var n := 0
	for item in Game.profile.inv:
		if item.get("kind", "") == "potion" and String(item.id).begins_with("hp_"):
			n += int(item.count)
	return n


func _guide_here() -> bool:
	for c in main.zone.companions:
		if c is FieldPlayer and (c as FieldPlayer).party_mode and (c as FieldPlayer).world_index == main.tutorial.guide:
			return true
	return false


func _fresh_hero() -> void:
	var tut: Tutorial = main.tutorial
	var expected_guide := Tutorial.pick_guide(WorldPresence.clock())
	check(expected_guide >= 0, "someone is online to guide a newcomer")
	if expected_guide >= 0:
		var s := WorldPlayers.state(expected_guide, WorldPresence.clock())
		# Without a guild when anyone online has none (everyone joins one of the 4 guilds at Lv.100).
		var free_online := false
		for i in WorldPlayers.size():
			var o := WorldPlayers.state(i, WorldPresence.clock())
			free_online = free_online or (bool(o.online) and int(o.guild) == 0)
		check(bool(s.online) and (int(s.guild) == 0 or not free_online), "the guide is an online player, without a guild when one is online (%s Lv.%d)" % [s.name, int(s.level)])
	await _new_hero()
	check(int(Game.profile.flags.get("tut", 0)) == 1 and tut.step == 1, "a fresh Lv.1 hero in the village starts step 1 (flag %s)" % str(Game.profile.flags.get("tut")))
	check(toasts.has(Tutorial.HINTS[1]) and tut.shown.size() == 1, "step 1 shows its hint")
	var guide_name := ""
	if expected_guide >= 0:
		guide_name = String(WorldPlayers.entry(expected_guide).name)
		check(tut.guide == expected_guide and tut.guide_forced and Game.party().size() == 1 and Game.in_party(expected_guide), "the guide force-joins the party")
		check(_guide_here(), "the guide walks in the village with the hero")
		check(chat.has([guide_name, PartyTalk.GUIDE_LINES[1][0]]), "the guide says hello in the world chat")
	var lane: ToastLayer = null
	for child in main.get_children():
		if child is ToastLayer:
			lane = child
	# The first words stand alone: what comes by itself waits, what answers the hero does not.
	check(Tutorial.leading() and _lane(lane) == [Tutorial.HINTS[1]], "the welcome stands alone on arrival (%s)" % str(_lane(lane)))
	check(main.hud._banner.modulate.a == 0.0, "no map name over the hero's head on the first arrival")
	Game.say("ได้รับความสำเร็จ: ทดสอบ", &"success")
	Game.say("ประกาศ: ทดสอบ", &"info")
	Announcer.show("ทดสอบประกาศ", "rare")
	Game.say("กระเป๋าเต็ม", &"warning")
	await get_tree().process_frame
	check(_lane(lane) == [Tutorial.HINTS[1], "กระเป๋าเต็ม"], "news wait while a new hero is led, warnings do not (%s)" % str(_lane(lane)))
	check(main.hud.announce.current.is_empty() and chat.has([Announcer.SPEAKER, "ทดสอบประกาศ"]), "an announcement waits too and is in the chat at once")
	await _wait(Tutorial.GREET_TIME + 0.8)
	check(_lane(lane).count(Tutorial.HINTS[1]) == 0 and _lane(lane).has(Tutorial.HINTS[2]), "the next hint takes the welcome's place")
	check(tut.step == 2 and int(Game.profile.flags.tut) == 2 and _count(Tutorial.HINTS[2]) == 1, "the greeting leads to step 2: talk to the elder")
	# The hint is repeated while the step is pending, rate-limited.
	tut._hint_at = -INF
	await _wait(0.8)
	check(_count(Tutorial.HINTS[2]) == 2, "a pending step's hint is repeated (rate-limited)")
	# Nothing is said over an open screen; it is said once that is closed.
	main.dialog.say("ผู้ใหญ่บ้าน", "ทดสอบ")
	tut._hint_at = -INF
	await _wait(0.8)
	check(_count(Tutorial.HINTS[2]) == 2, "no hint over an open dialogue")
	Game.profile.quests["slimes"] = {"status": "active", "progress": 0}
	await _wait(0.8)
	check(tut.step == 3 and _count(Tutorial.HINTS[3]) == 0, "the next step waits for it to close too")
	main.dialog.close()
	await _wait(0.8)
	check(tut.step == 3 and _count(Tutorial.HINTS[3]) == 1, "an active quest completes step 2")
	for toast in lane._stack.get_children():
		lane._stack.remove_child(toast)
		toast.queue_free()
	await _wait(0.3)
	check(not Tutorial.leading() and _lane(lane) == ["ได้รับความสำเร็จ: ทดสอบ"] or _lane(lane).size() == 1 and lane._held.any(func(h): return h[0] == "ได้รับความสำเร็จ: ทดสอบ"), "what waited comes after it, one at a time (%s, %s)" % [str(_lane(lane)), str(lane._held)])
	await _wait(0.4)
	var shop: Npc = main.zone.npcs.filter(func(n: Npc) -> bool: return n.role == "shop")[0]
	check(Tutorial.target == "shop" and shop.marker.visible, "the shop the step sends to is marked in the village")
	var before := _hp_potions()
	await _wait(0.8)
	check(tut.step == 3, "the starter potions do not finish step 3 by themselves")
	Game.add_item(ItemData.potion("hp_s", 2))
	await _wait(0.8)
	check(tut.step == 4 and _hp_potions() == before + 2 and _count(Tutorial.HINTS[4]) == 1, "a potion added completes step 3")
	await main.go(&"meadow", true)
	await _wait(1.0)
	check(tut.step == 5 and Game.current_zone == &"meadow", "the first field completes step 4")
	check(_count(Tutorial.HINTS[4]) == 1 and tut.guide_forced == (expected_guide >= 0), "the trip between zones keeps the tutorial's state")
	check(_count(Tutorial.HINTS[5]) == 1 and toasts.has(Tutorial.HINTS[5] + " (0/3)"), "step 5 counts the kills in its hint")
	if expected_guide >= 0:
		check(_guide_here(), "the guide walks into the field with the hero")
	Game.profile.kills = int(Game.profile.kills) + 3
	Game.profile.quests["slimes"]["progress"] = 3
	await _wait(1.2)
	var left := toasts.filter(func(t: String) -> bool: return t.contains("สไลม์ชมพู") and t.contains("(3/8)"))
	check(tut.step == 5 and left.size() == 1, "three kills do not send the hero back with the quest at 3/8: what is left is said once (%s)" % [left])
	Game.profile.quests["slimes"]["progress"] = 8
	Game.profile.quests["slimes"]["status"] = "ready"
	await _wait(0.8)
	check(tut.step == 6 and _count(Tutorial.HINTS[6]) == 1, "the quest's count full completes step 5")
	check(Tutorial.target == "elder", "the elder is marked for the way back")
	before = _hp_potions()
	Game.profile.quests["slimes"]["status"] = "done"
	await _wait(0.8)
	check(tut.step == 0 and int(Game.profile.flags.tut) == 99, "a quest turned in finishes the tutorial (flag %s)" % str(Game.profile.flags.get("tut")))
	check(_hp_potions() == before + 5 and toasts.has(Tutorial.FINISH_BANNER), "the finish gives five potions and says so")
	check(not Game.profile.flags.has("tut_k") and not Game.profile.flags.has("tut_p"), "the step counters are cleared")
	if expected_guide >= 0:
		var goodbye := chat.filter(func(line: Array) -> bool: return line[0] == guide_name and PartyTalk.GUIDE_LINES[7].has(line[1]))
		check(not goodbye.is_empty(), "the guide says goodbye")
		await _wait(Tutorial.GOODBYE_TIME + 0.8)
		check(not Game.in_party(expected_guide) and Game.party().is_empty(), "the guide leaves the party after the tutorial")
	await _wait(1.0)
	check(tut.step == 0 and int(Game.profile.flags.tut) == 99, "a finished tutorial stays finished")


## A new hero who does nothing but walk where the gold arrow points comes to the elder, the
## shop, the warp stone, and in the meadow to the first quest's monsters.
func _the_arrow_leads() -> void:
	await _new_hero()
	var tut: Tutorial = main.tutorial
	check(not is_instance_valid(tut._arrow) or not tut._arrow.visible, "no arrow while the welcome is read")
	for s in [2, 3, 4]:
		Game.profile.flags[Tutorial.POTIONS_FLAG] = _hp_potions()
		tut.step = s
		await _wait(tut.TICK + 0.2)
		check(is_instance_valid(tut._arrow) and tut._arrow.visible, "the arrow of step %d lies before the hero" % s)
		var left := await _follow(tut, 25.0)
		check(left <= tut.GuideArrow.ARRIVED + 0.3, "the arrow of step %d leads to the %s (%.1f m left)" % [s, Tutorial.TARGETS[s], left])
		check(not tut._arrow.visible, "and goes away beside the %s" % Tutorial.TARGETS[s])
	Game.profile.quests["slimes"] = {"status": "active", "progress": 0}
	tut.step = 4
	await main.go(&"meadow", true)
	await _wait(1.0)
	Game.profile.flags[Tutorial.KILLS_FLAG] = int(Game.profile.kills)
	check(tut.step == 5 and is_instance_valid(tut._arrow) and tut._arrow.visible, "in the meadow the arrow shows the way to the monsters")
	await _follow(tut, 25.0)
	var near: Array = main.zone.hero.mobs_in_range(Tutorial.CAMP_NEAR).map(func(m: Mob) -> StringName: return m.monster_id)
	check(near.has(&"pink_slime"), "the arrow leads to the first quest's monsters (%s)" % str(near))
	Game.current_zone = &"town"
	check(tut._sends_to() == "warp" and tut.hint(5) == Tutorial.HINTS[4], "back in the village too early it sends to the warp stone again")
	Game.current_zone = &"meadow"
	tut.step = 6
	check(tut.goal_at().is_finite() and main.zone.portals.any(func(p): return p.pos == tut.goal_at() and String(p.to) == "town"), "with the quest done it points to the gate home")


## Walks where the arrow points until there is none: the metres left to the goal.
func _follow(tut: Tutorial, seconds: float) -> float:
	var hero: Hero = main.zone.hero
	var goal := Vector3.INF
	# Counted in steps of the game, so a busy machine walks as far.
	for step in int(seconds * Engine.physics_ticks_per_second):
		var now := tut.goal_at()
		goal = now if now.is_finite() else goal
		if not now.is_finite() or Vector2(goal.x - hero.global_position.x, goal.z - hero.global_position.z).length() <= tut.GuideArrow.ARRIVED - 0.2:
			break
		var way := (tut._goal if tut._goal.is_finite() else goal) - hero.global_position
		way.y = 0.0
		var local: Vector3 = hero.camera_rig.get_move_basis().inverse() * way.normalized()
		hero.move_input = Vector2(local.x, local.z)
		await get_tree().physics_frame
	hero.move_input = Vector2.ZERO
	await _wait(tut.TICK + 0.2)
	if Vector2(goal.x - hero.global_position.x, goal.z - hero.global_position.z).length() > tut.GuideArrow.ARRIVED:
		print("  stopped at %s, arrow to %s, goal %s" % [hero.global_position, tut._goal, goal])
	return Vector2(goal.x - hero.global_position.x, goal.z - hero.global_position.z).length()


func _lv6_never_starts() -> void:
	toasts.clear()
	await _new_hero(6)
	check(main.tutorial.step == 0 and int(Game.profile.flags.get("tut", 0)) == 99, "a Lv.6 hero never starts the tutorial")
	check(Game.party().is_empty() and not toasts.has(Tutorial.HINTS[1]), "no guide and no hint for a Lv.6 hero")


func _done_never_starts() -> void:
	toasts.clear()
	Game.new_profile(ClassData.DEFAULT, "มือเก่า", FaceKit.default_look())
	Game.profile.flags["tut"] = 99
	Game.profile.hp = Game.stats_now().max_hp
	main._traveling = false
	await main.go(&"town", true)
	await _wait(1.0)
	check(main.tutorial.step == 0 and Game.party().is_empty() and not toasts.has(Tutorial.HINTS[1]), "a hero with tut 99 never starts the tutorial")


## A quest's reward, its gear too, goes to the storage when the bag is full (it was lost).
func _rewards_with_a_full_bag() -> void:
	Game.profile.inv.clear()
	Game.storage().clear()
	var rng := RandomNumberGenerator.new()
	while Game.inventory_free() > 0:
		Game.profile.inv.append(ItemData.generate(1, Game.class_id(), rng, 0, "weapon"))
	main._reward_quest("mush_king")
	var kinds := Game.storage().map(func(it: Dictionary) -> String: return String(it.get("kind", "")))
	check(kinds.count("equip") == 1 and kinds.count("potion") == 2, "a full bag's quest reward waits in the storage (%s)" % [kinds])
	Game.storage().clear()
	Game._daily_chest()
	check(Game.storage().size() == 2, "so does the daily board's chest (%d)" % Game.storage().size())
	Game.storage().clear()


## The page closed on the defeat screen saves 0 HP: the hero comes back in the village, alive.
func _closed_while_fallen() -> void:
	Game.current_zone = &"meadow"
	Game.profile.hp = 0
	main._wake_fallen()
	check(int(Game.profile.hp) > 0 and Game.current_zone == &"town", "a hero saved at 0 HP wakes in the village (hp %d, %s)" % [Game.profile.hp, Game.current_zone])
	Game.current_zone = &"meadow"
	var hp := int(Game.profile.hp)
	main._wake_fallen()
	check(int(Game.profile.hp) == hp and Game.current_zone == &"meadow", "a living hero goes on where it was")


## One reward worth several levels: the points of all of them are told, and the skill that a
## level on the way opened.
func _several_levels_at_once() -> void:
	Game.profile.level = 1
	Game.profile.exp = 0
	var points := int(Game.profile.points)
	var need := 0
	for lv in range(1, 6):
		need += HeroStats.exp_to_next(lv)
	var skill: Dictionary = {}
	for s in Game.skill_pool():
		if int(s.level) == 5:
			skill = s
	var heard: Array = []
	var ear := func(text: String, _kind: StringName): heard.append(text)
	Game.toast.connect(ear)
	Game.add_exp(int(ceil(need / (WorldEvents.exp_multiplier(WorldPresence.clock())))) + 5)
	Game.toast.disconnect(ear)
	var gained := (int(Game.profile.level) - 1) * Game.STAT_POINTS_PER_LEVEL
	check(int(Game.profile.level) >= 6 and int(Game.profile.points) == points + gained, "several levels at once (Lv.%d, +%d points)" % [Game.profile.level, gained])
	check(heard.any(func(t): return t.contains("+%d " % gained)), "the points of every level are told (%s)" % [heard])
	check(not skill.is_empty() and heard.any(func(t): return t.contains(String(skill.name))), "the Lv.5 skill opened on the way is told (%s)" % skill.get("name", "-"))


## A quest given before its map lets the hero in says from which level on it does.
func _quest_before_its_map() -> void:
	var early := 0
	for id in QuestData.ORDER:
		var quest := QuestData.get_quest(id)
		var opens := int(ZoneData.get_zone(StringName(quest.zone)).level[0])
		if int(quest.get("star", 0)) > 0 or int(quest.level) - 1 >= opens or opens <= 1:
			continue
		early += 1
		Game.profile.level = opens - 1
		check(main._not_yet_open(quest).contains(str(opens)), "%s at Lv.%d says its map opens at Lv.%d" % [id, opens - 1, opens])
		Game.profile.level = opens
		check(main._not_yet_open(quest) == "", "%s at Lv.%d says nothing" % [id, opens])
	for id in QuestData.ORDER:
		var quest := QuestData.get_quest(id)
		var told: String = main._quest_things(quest)
		check(quest.items.all(func(e): return told.contains("%s ×%d" % [ItemData.name_of(ItemData.potion(String(e[0]), 1)), int(e[1])])) and told.contains("อาวุธ") == quest.has("gear") and told.contains("อุปกรณ์") == quest.has("star_gear"), "the offer of %s names all it gives (%s)" % [id, told])
	check(early > 0, "some quests are given a level before their map opens (%d)" % early)


## Lv.6 reached midway: the tutorial ends without a word and the forced guide goes too.
func _lv6_midway() -> void:
	toasts.clear()
	await _new_hero()
	var tut: Tutorial = main.tutorial
	check(tut.step == 1, "another fresh hero starts the tutorial again")
	var forced := tut.guide_forced
	Game.profile.level = 6
	await _wait(0.8)
	check(tut.step == 0 and int(Game.profile.flags.tut) == 99, "reaching Lv.6 ends the tutorial silently")
	check(not toasts.has(Tutorial.FINISH_BANNER) and (not forced or Game.party().is_empty()), "no finish banner, and the forced guide leaves")
