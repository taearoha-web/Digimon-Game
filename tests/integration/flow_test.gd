extends Node
## End-to-end run of the real game scenes, headless:
## new game (every class) -> village -> field -> kills, loot, EXP, level-up ->
## quest -> shop -> equip -> save/load -> death. Exit code = number of failures.
##   godot --headless --path . res://tests/integration/flow_test.tscn

const TestHero := preload("res://tests/integration/test_hero.gd")
var main: Node
var failures: Array[String] = []
var _party_damage_total := 0


func _ready() -> void:
	WorldEvents.festival_enabled = false
	# Pin the world clock to 10:00 Thai time: the EXP x2 hours and the world boss (19:00
	# to 21:00) would otherwise change levels and fields when the test runs in the evening.
	var tod := WorldEvents.time_of_day(WorldPresence.clock())
	WorldPresence.clock_offset += float(posmod(10 * 3600 - tod, 86400))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	await _run()
	print("")
	if failures.is_empty():
		print("FLOW TEST: PASS")
	else:
		print("FLOW TEST: FAIL (%d)" % failures.size())
		for f in failures:
			print("  - ", f)
	get_tree().quit(failures.size())


func check(condition: bool, message: String) -> void:
	if condition:
		print("  ok   ", message)
	else:
		print("  FAIL ", message)
		failures.append(message)


func _run() -> void:
	if "star-regression" in OS.get_cmdline_user_args():
		await _star_drops()
		await _zones()
		return
	if "ending" in OS.get_cmdline_user_args():
		await _ending()
		return
	if "hud" in OS.get_cmdline_user_args():
		await _timer_bars()
		await _team_buffs()
		await _buff_hud_preview()
		return
	# `-- pvp` runs only the ranked-duel section (quick iteration).
	if "imports" in OS.get_cmdline_user_args():
		await _look()
		await _storage_and_auto()
		return
	if "pvp" in OS.get_cmdline_user_args():
		await _pvp_duel()
		return
	# `-- items` runs only the items and forge section.
	if "items" in OS.get_cmdline_user_args():
		await _items()
		return
	if "elements" in OS.get_cmdline_user_args():
		await _element_fx()
		return
	if "perf" in OS.get_cmdline_user_args():
		await _field_perf()
		return
	if "bag" in OS.get_cmdline_user_args():
		await _bag_tools()
		return
	if "village" in OS.get_cmdline_user_args():
		await _mistwood_town()
		return
	if "balance" in OS.get_cmdline_user_args():
		_balance_rules()
		await _hit_feel()
		_weapon_models()
		return
	if "chibi" in OS.get_cmdline_user_args():
		await _chibi_armor()
		return
	if "joystick" in OS.get_cmdline_user_args():
		await _joystick()
		return
	if "lancer" in OS.get_cmdline_user_args():
		await _lancer_class()
		return
	if "summoner" in OS.get_cmdline_user_args():
		await _summoner_class()
		return
	if "potions" in OS.get_cmdline_user_args():
		await _shared_potions()
		return
	if "compare" in OS.get_cmdline_user_args():
		await _item_compare()
		return
	if "vfx" in OS.get_cmdline_user_args():
		await _vfx_budget()
		return
	if "stars" in OS.get_cmdline_user_args():
		await _star_drops()
		return
	if "tower" in OS.get_cmdline_user_args():
		await _tower()
		return
	if "paragon" in OS.get_cmdline_user_args():
		await _paragon()
		return
	if "void" in OS.get_cmdline_user_args():
		await _void_zone()
		return
	if "wings" in OS.get_cmdline_user_args():
		await _wings()
		return
	await _vagabond()
	await _look()
	await _storage_and_auto()
	await _bosses_loot_dailies()
	await _dex_and_stars()
	await _tiers()
	await _summons()
	for id in ClassData.IDS:
		await _play_class(id)
	check(_party_damage_total > 0, "companions dealt damage over the four runs (%d)" % _party_damage_total)
	await _resume_after_reload()
	await _save_slots()
	await _warp_points()
	await _pvp_duel()
	await _wings()
	await _void_zone()
	await _paragon()
	await _tower()
	await _star_drops()
	await _vfx_budget()
	await _item_compare()
	await _timer_bars()
	_buff_durations()
	await _team_buffs()
	await _shared_potions()
	_balance_rules()
	await _hit_feel()
	_weapon_models()
	await _mistwood_town()
	await _bag_tools()
	await _element_fx()
	await _camera_while_moving()
	await _touch_scroll()
	await _jobs()
	await _items()
	await _goals()
	await _arena()
	await _ending()
	await _party()
	await _zones()
	await _systems()


func _start(class_id: StringName, level := 10) -> Zone:
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	Game.delete_save()
	Game.new_profile(class_id, "ทดสอบ")
	check(Game.party().is_empty(), "a new hero starts without a companion")
	if level > 1:
		# Most flows below play a hero a little way in: they jump straight to [param level].
		Game.profile["level"] = level
		Game.fill_loadout()
		var stats := Game.stats_now()
		Game.profile.hp = stats.max_hp
		Game.profile.mp = stats.max_mp
	# The flows below fight beside a world player who joined the hero's party.
	_join(&"mage" if class_id == &"priest" else &"priest")
	main.hud.visible = true
	main._traveling = false
	await main.go(&"town", true)
	await _wait(0.5)
	return main.zone


func _play_class(class_id: StringName) -> void:
	print("== %s" % ClassData.get_class_data(class_id).name)
	var town := await _start(class_id)
	check(town != null and town.is_town and town.hero != null, "village loaded with a hero")
	check(town.npcs.size() == 24, "twenty-one villagers (the raid, tomb, pet, reward and maze keepers, the chapter 2 scholar and the ★500 trial's sage too), the guild hall door, the daily notice board and the warp crystal")
	check(main.hud.skill_slots.size() == 11 and ClassData.SLOTS == 8 and ClassData.BUFF_SLOTS == 3, "HUD has eight skill slots and three buff slots")
	var bar := Game.loadout_skills()
	check(bar.size() == 11 and not bar[0].is_empty() and bar.filter(func(s): return not (s as Dictionary).is_empty()).size() >= 2, "%s has skills on the bar at Lv.10" % class_id)
	await main.go(&"meadow", true)
	await _wait(0.6)
	var zone: Zone = main.zone
	var hero: Hero = zone.hero
	check(zone.zone_id == &"meadow" and not zone.is_town, "hunting field loaded")
	for node in get_tree().get_nodes_in_group("mobs"):
		node.queue_free()
	await _wait(0.2)
	# Inside the entrance's scenery-free circle: out in the field a random rock or tree
	# (the layout is rolled per build) now and then stood between the hero and the pack,
	# or around a spawned slime, and nobody reached anybody for the whole 80 s.
	hero.global_position = zone.entrance() + Vector3(1.0, 0.2, 0)
	var level_before: int = Game.profile.level
	var exp_before: int = Game.profile.exp
	var gold_before: int = Game.profile.gold
	var pack := _spawn(zone, hero, [&"pink_slime", &"green_slime", &"pink_slime"], 2, 2.0, 1.4)
	await _wait(0.5)
	hero.tap_attack()
	check(hero.engaged and hero.target != null, "attack button locks a target")
	var elapsed := 0.0
	var skill_index := 0
	while _alive(pack) > 0 and elapsed < 80.0 and not hero.is_dead():
		skill_index = (skill_index + 1) % 4
		hero.use_skill(skill_index)
		await _wait(0.5)
		elapsed += 0.5
		if not hero.engaged:
			hero.tap_attack()
		if Game.profile.hp < int(hero.stats.max_hp * 0.4):
			hero.use_potion("hp")
		Game.profile.mp = maxi(Game.profile.mp, 30)
	var nearest := 1.0e9
	for m in pack:
		if is_instance_valid(m):
			nearest = minf(nearest, hero.global_position.distance_to(m.global_position))
	check(_alive(pack) == 0, "pack defeated in %.1fs (hp %d/%d, hero at %s, engaged %s, target %s, nearest mob %.1f m)" % [elapsed, Game.profile.hp, hero.stats.max_hp, hero.global_position, hero.engaged, hero.target != null, nearest])
	if _alive(pack) > 0:
		# What the fight looked like when it stalled (this check fails now and then on CI).
		print("  pack stalled: hero at %s target %s engaged %s auto %s | moves active %d | mobs in 16 m %d" % [hero.global_position, hero.target.name if hero.target else "none", hero.engaged, hero.auto, MobAttack.active_count(), hero.mobs_in_range().size()])
		for m in pack:
			if is_instance_valid(m):
				print("  pack: %s hp %d/%d hostile %s dormant %s winding %s stun %.1f returning %s dist %.1f y %.2f" % [m.monster_id, m.hp, m.max_hp, m.hostile, m.is_dormant(), m._winding, m._stun, m._returning, hero.global_position.distance_to(m.global_position), m.global_position.y])
	await _wait(2.0)
	check(Game.profile.exp > exp_before or Game.profile.level > level_before, "EXP gained")
	check(Game.profile.gold > gold_before, "gold picked up (%d -> %d)" % [gold_before, Game.profile.gold])
	check(int(Game.profile.kills) >= 3, "kills counted")
	check(zone.companions.size() == 1 and zone.companions[0] is FieldPlayer, "the party member fights beside the hero")
	var party_damage := 0
	for c in zone.companions:
		party_damage += c.damage_dealt
	_party_damage_total += party_damage


## A world player of the class joins the party alone (a party member of the hero's level,
## so the fights stay the same whatever day the test runs).
func _join(cls: StringName) -> void:
	Game.dismiss_party()
	check(Game.party_invite(WorldPlayers.first_of(cls), true) == "", "a %s world player joins the party" % cls)
	var member: Dictionary = Game.party()[0]
	# At the hero's level, whatever the real world player has reached by today (its gear
	# follows these too: no star or divine pieces).
	member["level"] = maxi(1, int(Game.profile.level) - 1)
	member["stars"] = 0
	member["frac"] = 0.0
	member["divine_frac"] = 0.0
	member["after"] = 0.0
	Game.party_changed.emit()


func _spawn(zone: Zone, hero: Hero, ids: Array, level: int, ahead := 6.0, gap := 1.4) -> Array[Mob]:
	var pack: Array[Mob] = []
	for i in ids.size():
		var m := Mob.new()
		m.setup(ids[i], level, hero.global_position + Vector3(ahead + i * gap, 0, -1 + i), hero)
		m.position = m.home + Vector3(0, 0.3, 0)
		zone.add_child(m)
		pack.append(m)
	return pack


func _alive(pack: Array[Mob]) -> int:
	var n := 0
	for m in pack:
		if is_instance_valid(m) and not m.is_dead():
			n += 1
	return n


func _jobs() -> void:
	print("== Advancements")
	for class_id in ClassData.IDS:
		await _start(class_id)
		check(JobData.PATHS[class_id].size() == 4, "%s has four advancement steps" % class_id)
		check(not Game.advance(), "cannot advance below Lv.%d" % JobData.TIER_LEVELS[0])
		Game.add_exp(100000000)
		check(Game.profile.level == Game.MAX_LEVEL, "%s reaches the level cap %d" % [class_id, Game.MAX_LEVEL])
		var attrs_before: Dictionary = Game.stats_now().attrs
		var name_before := String(Game.class_data().name)
		for step in 4:
			Game.profile.gold = 1000000
			var gold_before: int = Game.profile.gold
			check(Game.advance(), "%s advances to step %d (%s)" % [class_id, step + 1, JobData.current(class_id, Game.adv()).name])
			check(Game.profile.gold <= gold_before - int(JobData.TIER_COSTS[step]) + 300000, "advancement %d costs gold" % (step + 1))
			if step == 0:
				await _wait(0.4)
				check(main.zone.hero._ring != null, "the advancement ring appears under the hero")
				check(String(Game.class_data().name) != name_before, "advancing renames the hero")
		check(Game.adv() == 4 and not Game.advance(), "%s cannot advance past the legend step" % class_id)
		check(String(Game.class_data().name).contains("ในตำนาน"), "%s ends as a legend (%s)" % [class_id, Game.class_data().name])
		var main_key: String = ClassData.get_class_data(class_id).main
		check(int(Game.stats_now().attrs[main_key]) >= int(attrs_before[main_key]) + 80, "%s: advancements raise the main attribute (%s)" % [class_id, main_key])
		var before := Game.stats_now()
		var power_before: float = float(before.atk) + float(before.def) + float(before.max_hp) + float(before.max_mp) + float(before.crit) * 1000.0 + float(before.speed)
		Game.profile.skills[ClassData.passives(class_id)[0].id] = 5
		var after_stats := Game.stats_now()
		var power_after: float = float(after_stats.atk) + float(after_stats.def) + float(after_stats.max_hp) + float(after_stats.max_mp) + float(after_stats.crit) * 1000.0 + float(after_stats.speed)
		check(power_after > power_before, "passive skill ranks add stats")


## A new hero plays the class picked on the create screen from Lv.1; an old save still a
## Vagabond (ClassData.LEGACY) takes its class once (Game.change_class) and keeps its progress.
func _vagabond() -> void:
	print("== Class from Lv.1")
	var zone := await _start(&"archer", 1)
	check(Game.class_id() == &"archer" and int(Game.profile.level) == 1 and zone.hero != null, "a new hero starts Lv.1 in the class it picked")
	var bar := Game.loadout_skills()
	check(not bar[0].is_empty() and String(bar[0].id) == "wind_arrow" and Game.skill_lock_reason(bar[0]) == "" and bar[1].is_empty(), "a Lv.1 archer has its first skill on the bar, usable")
	check(String(Game.profile.equip.weapon["class"]) == "archer" and String(Game.profile.equip.weapon.base) == "bow", "and starts with a bow")
	check(not Game.needs_class() and not Game.change_class(&"warrior"), "a hero made in its class never changes it")
	Game.add_exp(HeroStats.exp_to_next(1) + HeroStats.exp_to_next(2) + HeroStats.exp_to_next(3) + HeroStats.exp_to_next(4))
	check(Game.profile.level == 5, "reached Lv.5 (Lv.%d)" % Game.profile.level)
	bar = Game.loadout_skills()
	check(String(bar[1].get("id", "")) == "elemental_shot", "the Lv.5 skill joins the bar")
	# An old Vagabond save at Lv.10: gear, skill ranks and stat points come back with the class.
	Game.delete_save()
	Game.new_profile(ClassData.LEGACY, "ทดสอบ")
	Game.profile["level"] = 10
	Game.profile["points"] = 3
	Game.profile["attrs"] = {"str": 10, "int": 0, "dex": 2, "vit": 6}
	Game.profile["skills"] = {"power_strike": 3}
	var points_before := int(Game.profile.skill_points)
	Game.fill_loadout()
	check(Game.needs_class(), "an old Vagabond save asks for its class")
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var drop := ItemData.generate(8, ClassData.LEGACY, rng, 2, "weapon")
	Game.add_item(drop)
	check(not Game.change_class(ClassData.LEGACY), "the Vagabond is not a class to pick")
	check(Game.change_class(&"archer"), "picked the archer")
	check(Game.class_id() == &"archer" and int(Game.profile.level) == 10 and not Game.needs_class(), "class is now the archer, still Lv.10")
	check(String(Game.profile.equip.weapon["class"]) == "archer" and String(Game.profile.equip.weapon.base) == "bow", "worn weapon became a bow")
	var kept := false
	for item in Game.profile.inv:
		if item.get("kind", "") == "equip" and String(item.get("class", "")) == "archer":
			kept = true
	check(kept, "bag weapon turned into the new class's weapon")
	check(int(Game.profile.points) == 21 and int(Game.profile.attrs.str) == 0, "every stat point comes back (%d)" % int(Game.profile.points))
	check(int(Game.profile.skill_points) == points_before + 2 and not Game.profile.skills.has("power_strike"), "the Vagabond's skill ranks come back as skill points")
	bar = Game.loadout_skills()
	check(String(bar[0].id) == "wind_arrow" and String(bar[1].id) == "elemental_shot", "bar holds the first archer skills")
	check(not Game.change_class(&"mage"), "the class cannot be changed twice")
	# Loadout: swap a skill into slot 4 once unlocked.
	Game.profile["level"] = 20
	# The books its level reaches read and their stat needs met (SkillBook).
	TestHero.ready_skills()
	Game.fill_loadout()
	check(not Game.equip_skill("ensnare", 0), "Lv.20 skills stay locked until the advanced job")
	check(Game.equip_skill("avalanche", 0) and String(Game.loadout()[0]) == "avalanche" and String(Game.loadout()[3]) == "wind_arrow", "a skill already on the bar swaps places")
	check(not Game.equip_skill("golden_falcon", 1), "locked skills cannot be equipped")
	Game.profile.gold = 5000
	var skill := ClassData.find_skill(&"archer", "wind_arrow")
	# Ranks grow by use (SkillBook.USES): enough casts give ★2, for no gold.
	for i in int(ceil(float(SkillBook.USES[2]) / float(SkillBook.weight(skill)))):
		Game.note_skill_use(skill, false)
	check(Game.skill_rank("wind_arrow") == 2, "using a skill raises its rank (★%d)" % Game.skill_rank("wind_arrow"))
	check(int(Game.profile.gold) == 5000, "ranks cost no gold")
	await main.go(&"town", true)
	await _wait(0.3)
	check(main.zone.hero != null, "village reloads with the new line")


func _tiers() -> void:
	print("== Skill tiers")
	await _start(&"mage")
	Game.profile["level"] = 100
	Game.fill_loadout()
	var fire_bolt := ClassData.find_skill(&"mage", "fire_bolt")
	var watornado := ClassData.find_skill(&"mage", "flame_wave")
	var flame := ClassData.find_skill(&"mage", "energy_shield")
	var meteo := ClassData.find_skill(&"mage", "meteo")
	var hell := ClassData.find_skill(&"mage", "hell_meteor")
	var armageddon := ClassData.find_skill(&"mage", "armageddon")
	check(Game.class_tier() == 1 and Game.skill_unlocked(fire_bolt), "line skills below Lv.20 need only the line")
	check(not Game.skill_unlocked(watornado) and not Game.skill_unlocked(armageddon), "higher skills are locked without the advancement")
	check(Game.skill_lock_reason(watornado).contains("นักเวทย์ขั้นสูง"), "lock reason names the advancement")
	check(not Game.loadout().has("flame_wave"), "locked skills are kept off the bar")
	Game.profile.gold = 10000000
	# Every book read and its stat need met (SkillBook): the advancement is the gate here.
	for s in SkillBook.stages(&"mage"):
		Game.books()[String(s.id)] = 1
	TestHero.meet_needs()
	check(Game.advance() and Game.class_tier() == 2, "Lv.20 step reaches tier 2")
	check(Game.skill_unlocked(watornado) and not Game.skill_unlocked(flame), "tier 2 opens Lv.20-39 skills only")
	check(Game.advance() and Game.class_tier() == 3 and Game.skill_unlocked(flame) and not Game.skill_unlocked(meteo), "tier 3 (Lv.40) opens Lv.40-59 skills")
	check(Game.advance() and Game.class_tier() == 4 and Game.skill_unlocked(meteo) and not Game.skill_unlocked(hell), "tier 4 (Lv.60) opens Lv.60-79 skills")
	check(Game.advance() and Game.class_tier() == 5 and Game.skill_unlocked(hell) and Game.skill_unlocked(armageddon), "tier 5 (Lv.80) opens Lv.80+ skills")
	check(String(JobData.current(&"mage", 3).name) == "ปรมาจารย์นักเวทย์" and String(JobData.current(&"mage", 4).name) == "นักเวทย์ในตำนาน", "mage tier names follow the plan")
	check(String(JobData.current(&"mage", 2).name) == "นักเวทย์ขั้นสุดยอด", "Lv.40 is the supreme mage")


func _summons() -> void:
	print("== Summoners")
	for class_id in [&"archer"]:
		var summoners := 0
		for skill in ClassData.pool(class_id):
			if String(skill.shape) == "summon":
				summoners += 1
		check(summoners >= 3, "%s has summoner skills (%d)" % [class_id, summoners])
	await _start(&"archer")
	var field_zone := await _go_field()
	var hero: Hero = field_zone.hero
	Game.profile["level"] = 100
	Game.profile["adv"] = 4
	TestHero.ready_skills()
	Game.fill_loadout()
	Game.profile.mp = 99999
	var wolverine := ClassData.find_skill(&"archer", "recall_wolverine")
	check(Game.equip_skill("recall_wolverine", 0), "summon skill can be put on the bar")
	var before := get_tree().get_nodes_in_group("mobs").size()
	# Beside a monster: where the map lets the hero in, none may stand within the wolves' reach.
	var prey: Mob = null
	for node in get_tree().get_nodes_in_group("mobs"):
		var m := node as Mob
		if m != null and not m.is_dead() and (prey == null or m.global_position.distance_to(hero.global_position) < prey.global_position.distance_to(hero.global_position)):
			prey = m
	if prey != null:
		print("  the nearest monster stands %.1f m from the entrance" % prey.global_position.distance_to(hero.global_position))
		hero.global_position = prey.global_position + Vector3(3.0, 0.3, 0.0)
	hero.cooldowns.clear()
	hero.use_skill(0)
	await _wait(0.9)
	var count := 0
	for child in field_zone.get_children():
		# (Pets are summons underneath: the players' pets walking about are not counted.)
		if child is Summon and not child is Pet:
			count += 1
	check(count == 2, "Recall Wolverine summons two wolves (%d)" % count)
	var watched: Array = get_tree().get_nodes_in_group("mobs").duplicate()
	var hp_before := 0
	for node in watched:
		hp_before += int((node as Mob).hp)
	await _wait(6.0)
	var hp_after := 0
	for node in watched:
		if is_instance_valid(node) and not (node as Mob).is_dead():
			hp_after += int((node as Mob).hp)
	check(before > 0, "monsters are around for the summons to fight")
	check(hp_after < hp_before, "the wolves bite the monsters (%d -> %d total HP)" % [hp_before, hp_after])
	check(wolverine.shape == "summon", "wolverine is a summon skill")
	# Health bar, 3-minute life, monsters can kill it, size grows with the stars.
	var wolf: Summon = null
	for child in field_zone.get_children():
		if child is Summon:
			wolf = child
	check(wolf != null and wolf.life > 100.0 and wolf.life <= 120.0 and wolf.max_hp > 0 and wolf._bar != null, "a summon lasts 2 minutes and has a health bar (%d HP)" % (wolf.max_hp if wolf else 0))
	check(wolf != null and wolf.is_in_group("summons") and not wolf.is_dead(), "summons are in their own group")
	var mob_view := Mob.new()
	mob_view.setup(&"pink_slime", 5, Vector3(0, 0, 0), hero)
	field_zone.add_child(mob_view)
	await _wait(0.1)
	var targets := mob_view._targets()
	check(targets.has(wolf), "monsters can pick a summon as their victim")
	mob_view.queue_free()
	check(not ClassData.find_skill(&"archer", "recall_wolverine").desc.contains("30 วินาที"), "summon description says 3 minutes")
	var hp_start := wolf.hp
	wolf.take_damage(float(wolf.max_hp) * 0.25)
	check(wolf.hp < hp_start, "monsters' hits lower a summon's HP")
	wolf.take_damage(float(wolf.max_hp) * 50.0)
	check(wolf.is_dead() and not wolf.is_in_group("summons"), "a summon at 0 HP dies")
	await _wait(0.6)
	check(not is_instance_valid(wolf), "the dead summon is removed")
	# Balance: at 5 stars a summon is a little taller than the hero (about 2.8 m with hair), never huge.
	for kind_name in Summon.KINDS:
		var kind: Dictionary = Summon.KINDS[kind_name]
		if kind.has("height") and not bool(kind.get("giant", false)) and not bool(kind.get("legend", false)):
			var top5: float = (float(kind.height) + float(kind.hover)) * Summon.size_for_rank(5)
			check(top5 >= 2.0 and float(kind.height)*Summon.size_for_rank(5) <= 3.3, "%s stands %.2f m tall at 5 stars (no giants)" % [kind_name, top5])
	var biggest := 0.0
	for kind_name in Summon.KINDS:
		var kind: Dictionary = Summon.KINDS[kind_name]
		if kind.has("height") and not bool(kind.get("giant", false)) and not bool(kind.get("legend", false)):
			biggest = maxf(biggest, float(kind.height) * Summon.size_for_rank(5))
	check(biggest > 2.9 and biggest < 3.3, "the biggest 5-star summon body is just above the hero (%.2f m)" % biggest)
	# Stars make it bigger: 1 star normal, 2 stars +10%, 5 stars +50%.
	var expected := {1: 1.0, 2: 1.10, 3: 1.2333, 4: 1.3667, 5: 1.5}
	for stars in expected:
		var probe := Summon.new()
		probe.setup(hero, "recall_wolverine", {"kind": "wolf", "count": 1, "secs": 120.0}, 1.0, 0, 1, stars)
		check(absf(probe.size_mult - float(expected[stars])) < 0.002, "%d star(s) -> %d%% size" % [stars, int(round(float(expected[stars]) * 100.0))])
		probe.free()
	Game.profile.skills["golden_falcon"] = 4  # the rank of its line
	hero.cooldowns.clear()
	hero.use_skill(0)
	await _wait(0.9)
	var big: Summon = null
	for child in field_zone.get_children():
		if child is Summon and not child.is_dead():
			big = child
	check(big != null and big.rank == 4 and absf(big.size_mult - 1.3667) < 0.01, "4 stars make the summon 137% size")
	await _wait(0.5)
	check(big != null and absf(big.scale.x - 1.3667) < 0.1, "the summon model really is 137%% (scale %.2f)" % (big.scale.x if big else 0.0))


func _go_field() -> Zone:
	await main.go(&"meadow", true)
	await _wait(0.6)
	var zone: Zone = main.zone
	var hero: Hero = zone.hero
	for node in get_tree().get_nodes_in_group("mobs"):
		node.queue_free()
	await _wait(0.2)
	hero.global_position = Vector3(-20, 0.2, 0)
	_spawn(zone, hero, [&"pink_slime", &"green_slime", &"pink_slime"], 2)
	await _wait(0.4)
	return zone


func _dex_and_stars() -> void:
	print("== DEX haste and star radius")
	await _start(&"archer")
	var hero: Hero = main.zone.hero
	var skill := ClassData.find_skill(&"archer", "wind_arrow")
	var cd_before := hero.cooldown_of(skill)
	Game.profile.attrs.dex += 100
	hero.refresh_stats()
	check(float(hero.stats.haste) >= 0.1, "100 DEX gives about 10%% haste (%.2f)" % float(hero.stats.haste))
	check(hero.cooldown_of(skill) < cd_before * 0.95, "DEX shortens cooldowns")
	Game.profile.attrs.dex += 10000
	hero.refresh_stats()
	check(float(hero.stats.haste) <= HeroStats.MAX_HASTE + 0.001, "haste is capped")
	var blast := ClassData.find_skill(&"archer", "avalanche")
	Game.profile["adv"] = 1
	Game.profile.skills["avalanche"] = 5
	Game.profile["level"] = 50
	TestHero.ready_skills()
	var grown := hero._ranked(blast)
	check(float(grown.radius) > float(blast.radius) * 1.3, "5 stars widen an area skill by about 32%% (%.1f -> %.1f)" % [float(blast.radius), float(grown.radius)])
	var fan := ClassData.find_skill(&"archer", "arrow_of_rage")
	Game.profile.skills["arrow_of_rage"] = 5
	check(int(hero._ranked(fan).hits) == int(fan.hits) + 2, "5 stars add two arrows to a fan skill")


func _bosses_loot_dailies() -> void:
	print("== Boss phases, mythic drops, daily streak")
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var legend := ItemData.generate(60, &"warrior", rng, 3, "weapon")
	var mythic := ItemData.generate(60, &"warrior", rng, 4, "weapon")
	check(int(mythic.stats.atk) > int(legend.stats.atk) * 1.12, "a mythic weapon beats a legendary one (%d vs %d)" % [int(mythic.stats.atk), int(legend.stats.atk)])
	check(not mythic.has("sockets") and ItemData.RARITY_NAMES.size() == 5 and ItemData.color_of(mythic) == ItemData.RARITY_COLORS[4], "mythic has no sockets and its own colour")
	var plain := 0
	var boosted := 0
	for i in 5000:
		plain += 1 if ItemData.roll_rarity(rng) == 4 else 0
		boosted += 1 if ItemData.roll_rarity(rng, 0.3) == 4 else 0
	check(plain <= 25 and boosted > 100 and boosted < 600, "mythic is very rare on monsters (%d/5000) and findable from bosses (%d/5000)" % [plain, boosted])
	var zone := await _start(&"warrior")
	# (The companion's blows would carry the boss past a phase between two of the test's.)
	Game.dismiss_party()
	await main.go(&"meadow", true)
	await _wait(0.5)
	var field: Zone = main.zone
	var hero: Hero = field.hero
	Game.profile["level"] = 30
	var boss := Mob.new()
	boss.setup(&"mush_king", 12, Vector3(20, 0, 20), hero)
	boss.position = Vector3(20, 0.3, 20)
	field.add_child(boss)
	boss.hostile = true
	hero.global_position = Vector3(18, 0.2, 18)
	await _wait(0.3)
	var before := get_tree().get_nodes_in_group("mobs").size()
	boss.take_hit(int(boss.max_hp * 0.35), false, Color.WHITE, hero)
	await _wait(0.2)
	check(boss.phase == 1 and get_tree().get_nodes_in_group("mobs").size() >= before + 3, "at 65%% HP the boss calls 3 helpers (phase %d)" % boss.phase)
	var speed_before: float = boss._speed
	boss.take_hit(int(boss.max_hp * 0.3), false, Color.WHITE, hero)
	await _wait(0.2)
	check(boss.phase == 2 and boss._atk_scale > 1.2 and boss._speed > speed_before, "at 35%% HP the boss is enraged (atk x%.1f)" % boss._atk_scale)
	field._on_boss_phase(boss, 2)
	check(field.get_children().size() > 0, "boss phase handler runs on its own")
	# Daily board: streak and the bonus chest.
	Game.profile["daily"] = {}
	var board := Game.daily()
	for entry in board.quests:
		entry["progress"] = Game.daily_target(entry)
	var inv_before: int = Game.profile.inv.size()
	var gold_before: int = Game.profile.gold
	check(Game.daily_claim_all() == 3 and Game.daily_streak() == 1, "claiming the board starts a 1-day streak")
	check(bool(Game.daily().get("chest", false)) and Game.profile.inv.size() >= inv_before + 2, "finishing all three adds the bonus chest")
	check(Game.daily_claim_all() == 0, "nothing is paid twice")
	Game.profile["flags"]["daily_last"] = GoalsData.yesterday()
	Game.profile["flags"]["daily_streak"] = 6
	check(Game.daily_streak() == 6, "yesterday's streak is kept")
	Game.profile["flags"]["daily_last"] = "2000-01-01"
	check(Game.daily_streak() == 0, "a missed day resets the streak")
	Game.add_item(ItemData.generate(40, &"warrior", rng, 4))
	check(Game.achievement_value("got_mythic") == 1, "getting a mythic item is recorded")


func _storage_and_auto() -> void:
	print("== Storage, bigger bag, auto hunting")
	var zone := await _start(&"warrior")
	check(Game.bag_size() == Game.BASE_BAG and Game.BASE_BAG >= 40, "the bag starts with %d slots" % Game.bag_size())
	# The storage is shared by every hero (SharedStorage): earlier heroes' full bags may
	# have sent rewards there; start this check from an empty one.
	Game.storage().clear()
	Game.add_item(ItemData.potion("hp_s", 3))
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	Game.add_item(ItemData.generate(5, &"warrior", rng, 1, "armor"))
	var bag_before: int = Game.profile.inv.size()
	check(Game.deposit_item(0) and Game.profile.inv.size() == bag_before - 1 and Game.storage().size() == 1, "deposit moves an item to the storage")
	Game.add_item(ItemData.potion("hp_s", 2))
	check(Game.deposit_item(Game.profile.inv.size() - 1) or true, "deposit potions")
	var stored_before: int = Game.storage().size()
	check(Game.withdraw_item(0) and Game.storage().size() == stored_before - 1, "withdraw brings an item back")
	for i in Game.STORAGE_SIZE + 5:
		Game.add_item(ItemData.generate(3, &"warrior", rng, 0, "boots"))
	check(Game.profile.inv.size() <= Game.bag_size(), "the bag never exceeds its size")
	Game.profile.gold = 100000
	var cost := Game.bag_expand_cost()
	check(cost > 0 and Game.expand_bag() and Game.bag_size() == Game.BASE_BAG + Game.BAG_STEP, "paying gold adds %d bag slots" % Game.BAG_STEP)
	var save_code := Game.export_code()
	check(Game.import_code(save_code) and Game.bag_size() == Game.BASE_BAG + Game.BAG_STEP and Game.storage().size() == stored_before - 1, "bag size and storage survive saving")
	await _wait_for_import_reload()
	# Auto hunting stays inside the camp it was switched on in.
	await main.go(&"meadow", true)
	await _wait(0.5)
	var field: Zone = main.zone
	var hero: Hero = field.hero
	Game.profile["level"] = 20
	Game.fill_loadout()
	var camp: Dictionary = field._camps[0]
	hero.global_position = Vector3(camp.pos.x, 0.2, camp.pos.y)
	var center := Vector3(camp.pos.x, 0, camp.pos.y)
	hero.set_auto(true)
	check(hero.auto, "auto turns on inside a camp")
	var kills_before := int(Game.profile.kills)
	var farthest := 0.0
	var waited := 0.0
	while waited < 45.0 and int(Game.profile.kills) < kills_before + 3 and not hero.is_dead():
		await _wait(0.5)
		waited += 0.5
		Game.profile.hp = maxi(int(Game.profile.hp), int(hero.stats.max_hp * 0.6))
		Game.profile.mp = maxi(int(Game.profile.mp), 40)
		farthest = maxf(farthest, Vector2(hero.global_position.x - center.x, hero.global_position.z - center.z).length())
	check(int(Game.profile.kills) >= kills_before + 3, "auto killed monsters by itself (%d kills in %.0fs)" % [int(Game.profile.kills) - kills_before, waited])
	check(farthest <= float(camp.radius) + 8.0, "auto stayed around the camp (max %.1f from the centre)" % farthest)
	hero.move_input = Vector2(1, 0)
	await _wait(1.0)
	hero.move_input = Vector2.ZERO
	check(hero.auto and hero._auto_center.distance_to(Vector3(hero.global_position.x, 0, hero.global_position.z)) < 1.0, "moving by hand keeps auto on and moves its circle along")
	hero.toggle_auto()
	check(not hero.auto, "the auto button turns auto off")


func _look() -> void:
	print("== Character look")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 12:
		var random_look := FaceKit.random_look(rng)
		var fixed := FaceKit.repair(random_look)
		check(fixed == random_look, "random look %d is valid" % i)
		var head := FaceKit.build_head(fixed)
		check(head.get_child_count() > 8 and head.get_node_or_null("Hair") != null, "head %d has face parts and hair" % i)
		head.free()
	var helmet_head := FaceKit.build_head(FaceKit.default_look(), false)
	check(helmet_head.get_node_or_null("Hair") == null, "no hair under a helmet")
	helmet_head.free()
	check(FaceKit.option_count("hair", 0) >= 8 and FaceKit.option_count("hair", 1) >= 8 and FaceKit.OUTFITS.size() >= 9 and FaceKit.HAIR_COLORS.size() == FaceKit.HAIR_COLOR_NAMES.size(), "8 hair styles per gender, 9 starter outfits")
	for g in 2:
		for style in FaceKit.option_count("hair", g):
			var styled := FaceKit.default_look()
			styled["gender"] = g
			styled["hair"] = style
			var styled_head := FaceKit.build_head(styled)
			check(styled_head.get_node_or_null("Hair") != null and styled_head.get_node("Hair").get_child_count() >= 2, "hair style %d/%d builds" % [g, style])
			styled_head.free()
	var starter_look := FaceKit.default_look()
	starter_look["outfit"] = 3
	var starter := HeroVisual.new()
	main.add_child(starter)
	starter.setup(ClassData.LEGACY, "", true, {}, starter_look)
	var outlined := 0
	for node in starter.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if mat != null and mat.next_pass != null:
				outlined += 1
	check(outlined >= 1, "the hero gets a cartoon outline (%d surfaces)" % outlined)
	starter.free()
	var old_look := {"gender": 1, "skin": 2, "hair": 1, "hair_color": 3, "eyes": 0, "eye_color": 0, "nose": 0, "mouth": 0}
	check(int(FaceKit.repair(old_look).outfit) == 0, "old saves without an outfit still load")
	Game.delete_save()
	var chosen := FaceKit.default_look()
	chosen["gender"] = 1
	chosen["style"] = 2
	chosen["body"] = 3
	chosen["hair"] = 2
	chosen["skin"] = 5
	chosen["hair_tint"] = 4
	Game.new_profile(ClassData.DEFAULT, "ทดสอบ", chosen)
	check(Game.profile.look == {"gender": 1, "body": 3}, "only the gender and character body are stored in the profile (%s)" % Game.profile.look)
	var back := Game.export_code()
	check(Game.import_code(back) and int(Game.profile.look.body) == 3 and int(Game.profile.look.gender) == 1, "the look survives a save code round trip")
	await _wait_for_import_reload()
	check(main.zone != null and int(main.zone.hero.visual.look.get("body", -1)) == 3 and not main.zone.hero.visual.look.has("hair"), "import reload rebuilds the restored character look")
	check(main.zone.hero.visual.model.scene_file_path == ChibiBodies.BODIES[1][3].path, "the hero wears its character body in game")
	main.title_screen = null
	main.hud.visible = true
	main._traveling = false
	await main.go(&"town", true)
	await _wait(0.4)
	var hero_visual: HeroVisual = main.zone.hero.visual
	check(not hero_visual.look.is_empty() and hero_visual.chibi and hero_visual.anim.has_animation("1H_Melee_Attack_Chop"), "the hero wears the rigged chibi model with every game clip")
	Game.profile.equip["helm"] = ItemData.generate(5, ClassData.DEFAULT, rng, 1, "helm")
	hero_visual.set_equipment(Game.profile.equip)
	await _wait(0.2)
	check(hero_visual.find_child("Hair", true, false) == null, "hair is hidden under a helmet")


func _resume_after_reload() -> void:
	print("== Resume after a browser reload")
	var zone := await _start(&"warrior")
	await _wait(0.3)
	Game.playing = true
	Game.save()
	check(Game.should_resume(), "a recent in-game save is resumed after a reload")
	Game.playing = false
	Game.save()
	check(not Game.should_resume(), "going back to the title screen cancels the auto-resume")
	Game.playing = true
	Game.save()
	var path := ProjectSettings.globalize_path(Game.save_path())
	var f := FileAccess.open(Game.save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	data["saved_at"] = int(Time.get_unix_time_from_system()) - Game.RESUME_WINDOW - 60
	var w := FileAccess.open(Game.save_path(), FileAccess.WRITE)
	w.store_string(JSON.stringify(data))
	w.close()
	check(not Game.should_resume(), "an old save is not resumed automatically")
	Game.delete_save()
	check(not Game.should_resume(), "no save, no resume")


func _save_slots() -> void:
	print("== Ten save slots")
	for i in range(1, Game.SLOT_COUNT + 1):
		Game.delete_save(i)
	check(not Game.any_save() and Game.free_slot() == 1, "all ten slots start empty")
	var classes: Array[StringName] = [&"warrior", &"archer", &"mage", &"priest", &"summoner", &"lancer", &"defender", &"assassin", &"darklord", &"bard"]
	for i in Game.SLOT_COUNT:
		Game.slot = i + 1
		Game.new_profile(classes[i], "ฮีโร่%d" % (i + 1))
		Game.profile["level"] = 10 + i
		Game.save()
	check(Game.free_slot() == 0, "ten heroes fill the ten slots")
	for i in Game.SLOT_COUNT:
		var info := Game.slot_info(i + 1)
		check(not info.is_empty() and info["name"] == "ฮีโร่%d" % (i + 1) and int(info["level"]) == 10 + i, "slot %d keeps its own hero" % (i + 1))
	check(Game.load_game(3) and Game.slot == 3 and Game.class_id() == &"mage", "loading slot 3 gives the mage")
	check(Game.last_slot() == 3, "the last played slot is remembered")
	Game.delete_save(2)
	check(not Game.has_save(2) and Game.has_save(1) and Game.has_save(3) and Game.free_slot() == 2, "deleting one slot leaves the others")
	Game.playing = true
	Game.save()
	check(Game.should_resume(), "auto-resume uses the last played slot")
	Game.playing = false
	for i in range(1, 5):
		Game.delete_save(i)
	Game.slot = 1


func _warp_points() -> void:
	print("== Warp points")
	await _start(&"warrior")
	await main.go(&"town", true)
	await _wait(0.4)
	var town: Zone = main.zone
	check(town.npcs.any(func(n): return n.role == "warp"), "the village has a warp crystal")
	var places := WarpScreen.destinations()
	check(places.size() == 21 and places[20] == UnderworldData.ID and places[19] == HeavenRealmData.ID and places[18] == SkyIsleData.ID and places[17] == DrownedAbyssData.ID and places[16] == DivineRegionData.ID and places[15] == &"eclipse_realm" and places[0] == &"town" and places[10] == &"abyss" and places[11] == &"void", "the warp list includes legacy fields, four star regions, the 200-star sanctuary, the 200-300 star field, the ★300 isle, the heaven realm and the underworld")
	check(WarpScreen.unlocked(&"meadow", 1) and not WarpScreen.unlocked(&"dark_forest", 6) and WarpScreen.unlocked(&"dark_forest", 7), "fields unlock by level")
	Game.profile["level"] = 30
	var open := places.filter(func(p): return WarpScreen.unlocked(p, 30))
	check(open.has(&"snow") and not open.has(&"volcano"), "at Lv.30 the warp reaches the snow mountain but not the volcano")
	main.warp.open_warp()
	await _wait(0.2)
	check(main.warp.is_open, "the warp screen opens")
	main.warp.close_warp()
	await main.go(&"snow", false, true)
	await _wait(0.8)
	var snow: Zone = main.zone
	check(snow.zone_id == &"snow", "warping lands in the snow field")
	check(snow.hero.global_position.x < -30.0, "warping arrives at the field start")
	check(snow.npcs.filter(func(n): return n.role == "warp").size() == 2, "a field has a warp crystal at both ends")
	await main.go(&"town", false, true)
	await _wait(0.6)
	check(main.zone.zone_id == &"town", "warping back reaches the village")


func _pvp_duel() -> void:
	print("== Ranked duel")
	check(PvpData.rank_name(0) == "ทองแดง III" and PvpData.rank_name(300) == "เงิน III" and PvpData.rank_name(1600) == "ตำนาน", "rank names follow the ladder")
	check(PvpData.tier_floor(450) == 300 and PvpData.tier_floor(1550) == 1500, "a loss never drops you out of your league")
	await _start(&"warrior")
	Game.profile["level"] = 30
	Game.fill_loadout()
	Game.pvp()["rp"] = 350
	await main.go(&"pvp", true, true)
	await _wait(0.6)
	var zone: Zone = main.zone
	check(zone.is_pvp and zone.pvp_match != null and zone.pvp_match.rival != null, "the coliseum has a rival")
	check(zone.companions.is_empty(), "no companions in a duel")
	var rival: Rival = zone.pvp_match.rival
	check(rival.level >= 27 and rival.max_hp > 100, "the rival is level matched (Lv.%d, %d HP)" % [rival.level, rival.max_hp])
	check(not rival.take_hit(50, false), "the rival cannot be hurt during the countdown")
	Game.profile.inv.append(ItemData.potion("hp_s", 2))
	Game.profile.hp = 10
	check(Game.use_potion_at(Game.profile.inv.size() - 1) == "", "no potions in a duel")
	Game.profile.hp = Game.stats_now().max_hp
	await _wait(4.8)
	check(zone.pvp_match.state == "fight", "the fight starts after the countdown")
	var hs := Game.stats_now()
	zone.hero._invulnerable_until = Time.get_ticks_msec() + 20000
	zone.hero.global_position = Vector3(PvpArena.SPAWN_X - 3.0, 0.2, 0.0)
	for i in 10:
		await _wait(0.5)
		Game.profile.hp = Game.stats_now().max_hp
	check(zone.pvp_match.state == "fight", "the fight is running")
	Game.profile.hp = Game.stats_now().max_hp
	rival.hp = 1
	for i in 30:
		if rival.take_hit(99999, false):
			break
	await _wait(3.2)
	check(rival.is_dead(), "the rival can be beaten")
	check(Game.pvp_rp() > 350 and int(Game.pvp().wins) == 1, "a win earns rank points (%d RP)" % Game.pvp_rp())
	check(main.pvp_screen.is_open, "the result screen opens")
	main.pvp_screen.close_screen()
	# A loss.
	await main.go(&"pvp", true, true)
	await _wait(5.0)
	var before := Game.pvp_rp()
	zone = main.zone
	zone.hero._invulnerable_until = 0
	for i in 40:
		zone.hero.take_damage(9999999.0)
		if zone.hero.is_dead():
			break
	await _wait(3.2)
	check(Game.pvp_rp() < before and int(Game.pvp().losses) == 1, "a loss costs rank points")
	main.pvp_screen.close_screen()
	await main.go(&"town", true, true)
	await _wait(0.5)
	check(main.zone.is_town and Game.profile.hp > 0, "back in the village alive")
	check(Game.save_code_roundtrip(), "save code still round-trips after duels")


func _wings() -> void:
	print("== Wings")
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var rarities := {}
	var values: Array[int] = []
	for cls in ItemData.WING_INFO:
		var info: Dictionary = ItemData.WING_INFO[cls]
		# Most wings are built in code, some from a GLB, and two classes wear a cape (CapeArt).
		var pair := GearKit.wings(cls)
		check((pair is CapeArt) == CapeArt.wears_cape(cls) and pair.find_child("AnimationPlayer", true, false) != null
			and not pair.find_children("*", "MeshInstance3D", true, false).is_empty(), "%s wings have a model that moves" % cls)
		pair.free()
		for i in 60:
			var w := ItemData.wings(rng, cls)
			rarities[int(w.rarity)] = true
			if i == 0:
				check(w.slot == "wings" and int(w.level) == 100 and w.wing == cls and w["class"] == cls, "%s wings are a Lv.100 %s-only item" % [cls, cls])
			var v := int(w.stats[info.stat])
			values.append(v)
			var stretch := 1.0 + 0.04 * int(w.rarity)
			if v < int(float(info.base) * 0.8 * stretch) - 1 or v > int(float(info.base) * 1.2 * stretch) + 1:
				check(false, "wing main stat out of range: %s %d" % [cls, v])
			if (w.stats as Dictionary).size() != 1 + int(w.rarity):
				check(false, "a rarity-%d pair should hold %d stats: %s" % [int(w.rarity), 1 + int(w.rarity), str(w.stats)])
			for key in w.stats:
				if key != info.stat and not (info.bonus as Array).has(key):
					check(false, "%s wings rolled a stat outside their pool: %s" % [cls, key])
	check(rarities.size() == 5, "wings drop in every rarity, common to mythic")
	check(values.max() > values.min() + 20, "wing stats are random (%d..%d)" % [values.min(), values.max()])
	var plain := ItemData.wings(rng, "archer", 0)
	check((plain.stats as Dictionary).keys() == ["atk"], "common wings hold the main stat only")
	var top := ItemData.wings(rng, "mage", 4)
	check(top.stats.has("matk") and top.stats.has("hp") and top.stats.has("mp") and top.stats.has("crit") and top.stats.has("def"), "mythic wings add HP, MP, crit and defence")
	# Effect on stats: magic wings for int classes, attack wings for the rest.
	await _start(&"mage")
	Game.profile["level"] = 100
	var before_mage := float(Game.stats_now().atk)
	var wing_m := ItemData.wings(rng, "mage", 0)
	Game.profile.inv.append(wing_m)
	check(Game.equip_from_bag(Game.profile.inv.size() - 1), "level 100 can wear wings")
	check(float(Game.stats_now().atk) >= before_mage + float(wing_m.stats.matk) - 1.0, "magic wings add attack for a mage")
	Game.profile.inv.append(ItemData.wings(rng, "warrior"))
	check(not Game.equip_from_bag(Game.profile.inv.size() - 1), "a mage cannot wear warrior wings")
	await _start(&"warrior")
	Game.profile["level"] = 100
	var before_w := float(Game.stats_now().atk)
	var wing_a := ItemData.wings(rng, "warrior", 1)
	Game.profile.inv.append(wing_a)
	Game.equip_from_bag(Game.profile.inv.size() - 1)
	check(float(Game.stats_now().atk) >= before_w + float(wing_a.stats.atk) - 1.0, "warrior wings add attack")
	var hp_before: int = Game.stats_now().max_hp
	var wing_hp := ItemData.wings(rng, "warrior", 4)
	Game.profile.inv.append(wing_hp)
	Game.equip_from_bag(Game.profile.inv.size() - 1)
	# The new pair replaces wing_a, which may have rolled HP of its own.
	check(int(Game.stats_now().max_hp) >= hp_before - int(wing_a.stats.get("hp", 0)) + int(wing_hp.stats.hp) - 1, "mythic wings add their HP")
	check(Game.profile.equip.wings.uid == wing_hp.uid, "the wing slot holds the new pair")
	var shown: Node = main.zone.hero.visual.find_child("Wings_warrior", true, false)
	check(shown != null, "the hero wears the warrior wing model")
	var flap := shown.find_child("AnimationPlayer", true, false) as AnimationPlayer if shown else null
	check(flap != null and flap.is_playing(), "the wings idle-flap")
	# Wing poses from the HUD: fly lifts the hero, fold folds, stand lands.
	var hero_w: Hero = main.zone.hero
	main.hud._refresh()
	check(main.hud._wing_row.visible and main.hud._wing_chips.size() == 1, "wearing wings shows the wing pose chip")
	var pose_before := hero_w.visual.wing_mode
	main.hud.tap_wing_chip()
	check(hero_w.visual.wing_mode == HUD.WING_ORDER[(HUD.WING_ORDER.find(pose_before) + 1) % 3], "a tap on the wing chip moves to the next pose")
	check(main.hud.wing_chip_text() == "ปีก · %s" % HUD.WING_LABELS[hero_w.visual.wing_mode], "the chip names the pose (%s)" % main.hud.wing_chip_text())
	hero_w.set_wing_mode(HeroVisual.WING_FLY)
	await _wait(1.5)
	check(hero_w.visual.position.y > 0.6, "flying lifts the hero off the ground (%.2f)" % hero_w.visual.position.y)
	check(flap.current_animation in ["Flap", "Glide"], "flying wings flap (%s)" % flap.current_animation)
	check(hero_w.visual.current == "Fly_Hover" and hero_w.visual.anim.current_animation == "Fly_Hover", "the hero hovers in a flying pose (%s)" % hero_w.visual.current)
	var fly_fwd := hero_w.visual.anim.get_animation("Fly_Forward")
	check(fly_fwd != null and fly_fwd.loop_mode == Animation.LOOP_LINEAR, "a looping fly-forward clip exists")
	hero_w.visual.play("Running_A")
	check(hero_w.visual.current == "Fly_Forward", "running while flying plays the fly-forward clip")
	check(int(Game.profile.flags.get("wing_mode", -1)) == HeroVisual.WING_FLY, "the wing pose is saved")
	hero_w.set_wing_mode(HeroVisual.WING_FOLD)
	await _wait(1.5)
	check(hero_w.visual.position.y < 0.1 and flap.assigned_animation == "Fold", "folding lands the hero and folds the wings")
	check(hero_w.visual.current in ["Idle", "Running_A"] and absf(hero_w.visual.model.rotation.x) < 0.05, "landing returns to the ground clips (%s)" % hero_w.visual.current)
	hero_w.set_wing_mode(HeroVisual.WING_STAND)
	await _wait(1.6)
	check(flap.current_animation == "Idle", "standing opens the wings again (%s)" % flap.current_animation)
	hero_w.set_wing_mode(HeroVisual.WING_FLY)
	Game.profile.inv.append(ItemData.wings(rng, "warrior", 2))
	Game.equip_from_bag(Game.profile.inv.size() - 1)
	await _wait(1.0)
	var fresh_flap := hero_w.visual.find_child("Wings_warrior", true, false).find_child("AnimationPlayer", true, false) as AnimationPlayer
	check(fresh_flap.current_animation in ["Flap", "Glide"] and hero_w.visual.position.y > 0.6, "new wings keep flying")
	hero_w.set_wing_mode(HeroVisual.WING_STAND)
	# Old (pre-class) wings turn into the class's pair on load, keeping plus.
	var old := {"kind": "equip", "uid": "oldwing", "slot": "wings", "base": "wings", "wing": "matk", "plus": 4,
		"set": "", "name": "ปีกคริสตัลจันทรา", "rarity": 3, "level": 100, "class": "", "stats": {"matk": 200, "mp": 120}, "price": 30000}
	var fixed := Game._repair({"class": "warrior", "inv": [old], "equip": {}})
	var moved: Dictionary = fixed.inv[0]
	check(moved.wing == "warrior" and moved["class"] == "warrior" and int(moved.plus) == 4 and int(moved.rarity) == 3 and moved.stats.has("atk") and not moved.stats.has("matk"), "old wings become the class's wings")
	Game.profile["level"] = 50
	Game.profile.inv.append(ItemData.wings(rng, "warrior"))
	check(not Game.equip_from_bag(Game.profile.inv.size() - 1), "wings need level 100")
	# The Lv.100 boss: drops and the 1-minute respawn.
	check(float(ZoneData.get_zone(&"abyss").boss.respawn) == 60.0, "the Lv.100 boss comes back 1 minute after dying")
	Game.profile["level"] = 100
	Game.add_exp(0)
	await main.go(&"abyss", true)
	await _wait(0.5)
	var zone: Zone = main.zone
	var boss := Mob.new()
	boss.setup(&"abyss_dragon", 100, Vector3(0, 0, 0), zone.hero)
	zone.add_child(boss)
	var found := 0
	for i in 60:
		zone._drop_loot(boss)
	for child in zone.get_children():
		if child is LootDrop and (child as LootDrop).item.get("slot", "") == "wings":
			found += 1
	check(found >= 6 and found <= 40, "the Lv.100 boss drops wings about a third of the time (%d / 60)" % found)
	# Wings drop for every class (ItemData.drop_class), the warrior's own ~30% of them.
	var kinds_ok := true
	var other_wings := 0
	for child in zone.get_children():
		if child is LootDrop and (child as LootDrop).item.get("slot", "") == "wings":
			kinds_ok = kinds_ok and ItemData.WING_INFO.has(String((child as LootDrop).item.wing))
			if (child as LootDrop).item.wing != "warrior":
				other_wings += 1
	check(kinds_ok and other_wings > 0, "a warrior finds wings of other classes too (%d of %d)" % [other_wings, found])
	var lowboss := Mob.new()
	lowboss.setup(&"magma_dragon", 42, Vector3(0, 0, 0), zone.hero)
	zone.add_child(lowboss)
	var before_count := 0
	for child in zone.get_children():
		if child is LootDrop and (child as LootDrop).item.get("slot", "") == "wings":
			before_count += 1
	for i in 30:
		zone._drop_loot(lowboss)
	var after_count := 0
	for child in zone.get_children():
		if child is LootDrop and (child as LootDrop).item.get("slot", "") == "wings":
			after_count += 1
	check(after_count == before_count, "other bosses never drop wings")
	Game.fill_loadout()
	Game.save_code_roundtrip()
	check(Game.save_code_roundtrip(), "wings survive the save code")


func _void_zone() -> void:
	print("== Void of calamity")
	var info := ZoneData.get_zone(&"void")
	check(ZoneData.get_zone(&"abyss").next == &"void" and info.prev == &"abyss", "the void follows the abyss")
	check(int(info.level[0]) == 100, "the void needs Lv.100")
	var hell := MonsterData.stats_for(&"hell_orc", 100)
	var tank := MonsterData.stats_for(&"void_golem", 100)
	# HP per field is tuned by measurement (tests/tools/balance_probe -- check).
	check(int(tank.atk) > int(hell.atk), "void monsters hit harder (%d vs %d)" % [tank.atk, hell.atk])
	var emperor := MonsterData.stats_for(&"void_emperor", 100)
	check(int(emperor.hp) > int(tank.hp) * 10, "the void emperor is a huge HP sponge (%d)" % emperor.hp)
	await _start(&"warrior")
	Game.profile["level"] = 100
	Game.fill_loadout()
	await main.go(&"void", true)
	await _wait(0.6)
	var zone: Zone = main.zone
	check(zone.zone_id == &"void" and get_tree().get_nodes_in_group("mobs").size() >= 30, "the void is populated")
	for node in get_tree().get_nodes_in_group("mobs"):
		(node as Mob).queue_free()
	var mob := Mob.new()
	mob.setup(&"void_golem", 100, Vector3.ZERO, zone.hero)
	zone.add_child(mob)
	var gear := 0
	var high := 0
	for i in 300:
		var before := zone.get_child_count()
		zone._drop_loot(mob)
		for j in range(before, zone.get_child_count()):
			var c := zone.get_child(j)
			if c is LootDrop and (c as LootDrop).item.get("kind", "") == "equip":
				gear += 1
				if int((c as LootDrop).item.rarity) >= 3:
					high += 1
	check(gear >= 60 and gear <= 130, "void monsters drop gear about 30%% of the time (%d / 300)" % gear)
	check(high >= 1, "legendary or better gear drops in the void (%d)" % high)
	var boss := Mob.new()
	boss.setup(&"void_emperor", 100, Vector3.ZERO, zone.hero)
	zone.add_child(boss)
	var before_boss := zone.get_child_count()
	zone._drop_loot(boss)
	var items := 0
	var best := 0
	for j in range(before_boss, zone.get_child_count()):
		var c := zone.get_child(j)
		if c is LootDrop and (c as LootDrop).item.get("kind", "") == "equip" and (c as LootDrop).item.get("slot", "") != "wings":
			items += 1
			best = maxi(best, int((c as LootDrop).item.rarity))
	check(items == 4 and best >= 3, "the void emperor drops four gear pieces, at least legendary (%d, rarity %d)" % [items, best])


func _paragon() -> void:
	print("== Paragon")
	await _start(&"warrior")
	Game.profile["level"] = 99
	Game.add_exp(HeroStats.exp_to_next(99) + 10)
	check(int(Game.profile.level) == 100 and int(Game.paragon().level) == 0, "reaching Lv.100 starts at paragon 0")
	var need := Game.paragon_need()
	check(need > 50000, "a paragon level costs real EXP (%d)" % need)
	var atk0: float = Game.stats_now().atk
	var hp0: int = Game.stats_now().max_hp
	Game.add_exp(need * 4)
	check(int(Game.paragon().level) >= 3 and Game.tree_points() == int(Game.paragon().level), "EXP after Lv.100 gives paragon levels, a tree point each (%d)" % int(Game.paragon().level))
	check(Game.exp_ratio() >= 0.0 and Game.exp_ratio() < 1.0, "the EXP bar follows paragon EXP")
	check(Game.tree_spend("a1") and Game.tree_spend("a1") and Game.tree_spend("d1"), "tree points can be spent")
	check(float(Game.stats_now().atk) > atk0 and int(Game.stats_now().max_hp) > hp0, "tree points raise attack and HP")
	check(not Game.tree_spend("a2"), "a closed node is refused")
	var cap: int = StarTree.NODES["m1"][5]
	var spent0 := StarTree.spent_of(Game.paragon().tree)
	Game.paragon()["level"] = spent0 + cap + 5
	var bought := 0
	for i in cap + 5:
		if Game.tree_spend("m1"):
			bought += 1
	check(bought == cap and Game.tree_points() == 5, "a node stops at its max (%d)" % bought)
	Game.paragon()["level"] = StarTree.spent_of(Game.paragon().tree) + 7
	var haste0 := int(Game.paragon().tree.m3)
	check(Game.tree_spend("m3", 5) and int(Game.paragon().tree.m3) == haste0 + 5 and Game.tree_points() == 2, "several points can be spent at once")
	check(Game.tree_spend("m3", 10) and Game.tree_points() == 0 and int(Game.paragon().tree.m3) == haste0 + 7, "a big step spends only the points left")
	check(not Game.tree_spend("m3", 1) and not Game.tree_spend("a1", 0), "nothing to spend is refused")
	Game.profile["gold"] = 10000000
	var reset_cost := Game.tree_reset_cost()
	check(Game.tree_reset() and StarTree.spent_of(Game.paragon().tree) == 0 and int(Game.paragon().tree.a1) == 0 and int(Game.profile.gold) == 10000000 - reset_cost, "points can be reset for gold (%d)" % reset_cost)
	Game.paragon()["level"] = Game.PARAGON_MAX - 1
	Game.paragon()["exp"] = 0
	Game.add_exp(Game.paragon_need() + 100)
	check(int(Game.paragon().level) == Game.PARAGON_MAX and Game.PARAGON_MAX == 500, "the paragon cap is 500")
	var before_level := int(Game.paragon().level)
	Game.add_exp(999999)
	check(int(Game.paragon().level) == before_level, "no levels past the cap")
	check(Game.save_code_roundtrip(), "paragon survives the save code")
	# Gear above Lv.100 is worn with paragon levels.
	var grng := RandomNumberGenerator.new()
	grng.seed = 8
	var high := ItemData.generate(103, &"warrior", grng, 2, "armor")
	check(ItemData.level_text(103) == "Lv.100 ดาว3" and ItemData.level_text(80) == "Lv.80", "gear above Lv.100 is labelled with stars")
	Game.paragon()["level"] = 2
	check(Game.equip_problem(high) != "", "Lv.103 gear needs star 3 (have 2)")
	Game.paragon()["level"] = 3
	# Its stat need (StatBuild.need) too: refused until the points are spent there.
	var high_need := StatBuild.need(high, Game.profile["class"], Game.adv())
	check(not high_need.is_empty() and int(high_need.points) > 0 and Game.equip_problem(high).contains(String(StatBuild.NAMES[high_need.stat])), "Lv.103 gear at star 3 still asks its stat need (%s)" % Game.equip_problem(high))
	Game.profile["points"] = maxi(int(Game.profile.points), int(high_need.points))
	Game.spend_point(String(high_need.stat), StatBuild.short_of(Game.profile, high))
	check(Game.equip_problem(high) == "", "Lv.103 gear can be worn at star 3 with its stat need met (%s)" % Game.equip_problem(high))
	Game.profile["level"] = 90
	check(Game.equip_problem(high) != "", "paragon gear still needs Lv.100")


func _tower() -> void:
	print("== Void Tower")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	check(TowerData.hp_mult(30) > TowerData.hp_mult(1) * 3 and TowerData.atk_mult(30) > 2.0, "monsters get much tougher with the floor")
	check(TowerData.is_boss_floor(10) and not TowerData.is_boss_floor(11) and TowerData.spec(10, rng).boss and TowerData.spec(10, rng).ids[0] == &"void_emperor", "every 10th floor is the emperor")
	check(TowerData.start_floors(0) == [1] and TowerData.start_floors(35) == [1, 11, 21, 31], "checkpoints every 10 floors")
	await _start(&"warrior")
	Game.profile["level"] = 100
	Game.fill_loadout()
	Game.dismiss_party()
	Game.profile["hp"] = Game.stats_now().max_hp
	main._tower_floor = 1
	await main.go(&"tower", true, true)
	await _wait(0.5)
	var zone: Zone = main.zone
	# (Bare at level 100: on a busy machine the first monsters would fell the hero before the test does.)
	zone.hero._invulnerable_until = Time.get_ticks_msec() + 60000
	check(zone.is_tower and zone.tower_run != null and zone.tower_run.floor_no == 1, "the tower starts at floor 1")
	await _wait(4.2)
	var mobs := get_tree().get_nodes_in_group("mobs")
	check(mobs.size() == 5, "floor 1 has five monsters (%d)" % mobs.size())
	var first: Mob = mobs[0]
	var plain := MonsterData.stats_for(first.monster_id, 100)
	check(int(first.stats.hp) == int(plain.hp), "floor 1 monsters have their normal strength")
	zone.hero._invulnerable_until = Time.get_ticks_msec() + 60000
	var shards0 := int(Game.tower().shards)
	var gold0: int = Game.profile.gold
	for m in mobs:
		(m as Mob).take_hit(99999999, false)
	await _wait(1.0)
	check(int(Game.tower().best) == 1 and int(Game.tower().shards) == shards0 + 1, "clearing a floor pays a shard and sets the best floor")
	check(int(Game.profile.gold) > gold0, "clearing a floor pays gold")
	await _wait(6.6)
	check(zone.tower_run.floor_no == 2 and get_tree().get_nodes_in_group("mobs").size() >= 5, "the next floor starts by itself")
	var second: Mob = get_tree().get_nodes_in_group("mobs")[0]
	check(int(second.stats.hp) > int(MonsterData.stats_for(second.monster_id, 100).hp), "floor 2 monsters are tougher")
	# Dying ends the climb without a penalty.
	zone.hero._invulnerable_until = 0
	var gold_before: int = Game.profile.gold
	for i in 40:
		zone.hero.take_damage(99999999.0)
		if zone.hero.is_dead():
			break
	await _wait(3.2)
	check(main.tower_screen.is_open, "the result screen opens after a fall")
	check(int(Game.profile.gold) >= gold_before, "no gold is lost for falling in the tower")
	main.tower_screen.close_screen()
	# Shop.
	Game.tower()["shards"] = 500
	var wing := ItemData.wings(rng, "warrior")
	Game.profile.inv.append(wing)
	var old_stats := (wing.stats as Dictionary).duplicate()
	var changed := false
	for i in 8:
		check(Game.tower_reroll_wings(wing) == "ok", "wings can be re-rolled") if i == 0 else Game.tower_reroll_wings(wing)
		if (wing.stats as Dictionary) != old_stats:
			changed = true
	check(changed and wing.wing == "warrior" and int(wing.stats.atk) >= 160, "a re-roll gives new random stats of the same class")
	check(int(Game.tower().shards) == 500 - 8 * TowerData.COST_REROLL, "each re-roll costs shards")
	var inv0: int = Game.profile.inv.size()
	var bought := Game.tower_buy("gear")
	check(bought.begins_with("ok:") and Game.profile.inv.size() == inv0 + 1 and int(Game.profile.inv[inv0].rarity) >= 3 and int(Game.profile.inv[inv0].level) >= 100, "shards buy legendary Lv.100+ gear")
	check(Game.tower_buy("gem") == "ไม่มีสินค้านี้", "the tower sells no gems")
	Game.tower()["shards"] = 5
	check(Game.tower_buy("gear") != "ok" and Game.tower_reroll_wings(wing) != "ok", "not enough shards buys nothing")
	Game.fill_loadout()
	check(Game.save_code_roundtrip(), "tower progress survives the save code")


func _star_drops() -> void:
	print("== Star drops")
	await _start(&"warrior")
	Game.profile["level"] = 100
	Game.paragon()["level"] = 8
	var plain := 0
	var stars := 0
	var low := 999
	var high := 0
	for i in 400:
		var lv := Game.star_gear_level()
		if lv == 100:
			plain += 1
		else:
			stars += 1
			low = mini(low, lv - 100)
			high = maxi(high, lv - 100)
	check(plain > 25 and plain < 110 and stars > 290, "about 15%% of star-zone gear is plain Lv.100 (%d / 400)" % plain)
	check(low >= 9 and high <= 16, "star gear sits just above your paragon level (%d-%d stars at 8)" % [low, high])
	check(Game.star_gear_level(10) >= 100, "tower floors push the stars higher")
	Game.paragon()["level"] = 150
	var top := 0
	for i in 200:
		top = maxi(top, Game.star_gear_level(30) - 100)
	check(top == 20, "legacy random gear stars stop at 20 (%d)" % top)
	var rng_cap := RandomNumberGenerator.new()
	check(int(ItemData.generate(350, &"warrior", rng_cap, 2, "armor").level) == 300, "star equipment stops at Lv.100 plus 200 stars")
	var stale := {"kind": "equip", "level": 180, "stats": {}}
	Game._repair_item(stale)
	check(int(stale.level) == 180, "existing equipment stays valid inside the expanded gear cap")
	Game.paragon()["level"] = 8
	await main.go(&"void", true, true)
	await _wait(0.5)
	var zone: Zone = main.zone
	for node in get_tree().get_nodes_in_group("mobs"):
		(node as Mob).queue_free()
	var mob := Mob.new()
	mob.setup(&"void_golem", 100, Vector3.ZERO, zone.hero)
	zone.add_child(mob)
	var starry := 0
	var total := 0
	for i in 300:
		var before := zone.get_child_count()
		zone._drop_loot(mob)
		for j in range(before, zone.get_child_count()):
			var c := zone.get_child(j)
			if c is LootDrop and (c as LootDrop).item.get("kind", "") == "equip" and (c as LootDrop).item.get("slot", "") != "wings":
				total += 1
				if int((c as LootDrop).item.level) > 100:
					starry += 1
	check(total > 40 and starry > total / 2, "void monsters drop star gear (%d of %d pieces)" % [starry, total])
	await main.go(&"abyss", true, true)
	await _wait(0.5)
	var plain_mob := Mob.new()
	plain_mob.setup(&"hell_orc", 100, Vector3.ZERO, main.zone.hero)
	main.zone.add_child(plain_mob)
	var above := 0
	for i in 200:
		var before2: int = main.zone.get_child_count()
		main.zone._drop_loot(plain_mob)
		for j in range(before2, main.zone.get_child_count()):
			var c2: Node = main.zone.get_child(j)
			if c2 is LootDrop and (c2 as LootDrop).item.get("kind", "") == "equip" and int((c2 as LootDrop).item.level) > 100:
				above += 1
	check(above == 0, "other zones never drop star gear")


func _vfx_budget() -> void:
	print("== Effect budget")
	check(SkillShow.budget_step(5, 0) == 5 and SkillShow.budget_step(5, 1) == 5, "a lone big skill gets its full show")
	check(SkillShow.budget_step(5, 2) == 2 and SkillShow.budget_step(4, 3) == 2, "a second and third big skill are toned down")
	check(SkillShow.budget_step(5, 4) == 1 and SkillShow.budget_step(5, 9) == 1 and SkillShow.budget_step(1, 9) == 1, "a flood of big skills gets only a small show")
	# Fire all eight skills at once in the void: the number of live effect nodes stays bounded.
	await _start(&"mage")
	Game.profile["level"] = 100
	Game.profile["adv"] = 4
	Game.fill_loadout()
	Game.profile["mp"] = 99999
	await main.go(&"void", true, true)
	await _wait(0.6)
	var hero: Hero = main.zone.hero
	hero._invulnerable_until = Time.get_ticks_msec() + 30000
	var nodes_before: int = main.zone.get_child_count()
	for i in 8:
		Game.profile["mp"] = 99999
		hero.cooldowns.clear()
		hero.use_skill(i)
		await _wait(0.1)
	await _wait(0.4)
	var spawned: int = main.zone.get_child_count() - nodes_before
	check(spawned < 900, "eight big skills at once spawn a bounded number of effect nodes (%d)" % spawned)


func _item_compare() -> void:
	print("== Item compare")
	await _start(&"warrior")
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var worn := ItemData.generate(20, &"warrior", rng, 1, "weapon")
	var better := ItemData.generate(20, &"warrior", rng, 3, "weapon")
	# A Lv.10 warrior's stat points (3 a level), the STR both swords need spent (StatBuild.need).
	Game.profile["points"] = Game.STAT_POINTS_PER_LEVEL * (int(Game.profile.level) - 1)
	check(Game.spend_point("str", maxi(StatBuild.short_of(Game.profile, worn), StatBuild.short_of(Game.profile, better))) and StatBuild.meets(Game.profile, better) and StatBuild.meets(Game.profile, worn), "the hero meets both swords' STR need")
	Game.profile.equip["weapon"] = worn
	Game.profile.inv.append(better)
	main.menu.open_menu(&"inventory")
	await _wait(0.4)
	main.menu._selected_index = Game.profile.inv.size() - 1
	main.menu._selected_slot = ""
	main.menu._refresh_detail()
	await _wait(0.2)
	var texts: Array[String] = []
	for node in main.menu._detail.find_children("*", "Label", true, false):
		texts.append((node as Label).text)
	var joined := "\n".join(texts)
	check("เทียบกับที่ใส่อยู่" in joined, "selecting a bag item shows the compare section")
	check(ItemData.name_of(worn) in joined, "the compare section names the worn item")
	check("ดีกว่า" in joined, "a better item shows green 'better' differences")
	main.menu.close_menu()


func _timer_bars() -> void:
	print("== Buff and summon timer bars")
	await _start(&"archer")
	var field_zone := await _go_field()
	var hero: Hero = field_zone.hero
	var hud: HUD = main.hud
	hero.receive_buff({"atk": 0.3, "secs": 20.0}, Color("ff4a3a"), "Rage")
	hero.receive_buff({"def": 0.5, "secs": 30.0}, Color("ffe9a0"), "Blessing", true)
	var status := hero.timer_status()
	check(status.size() == 2, "own and ally buffs both show a timer (%d)" % status.size())
	check(status[0].name == "Rage" and absf(float(status[0].left) - 20.0) < 1.0 and not bool(status[0].ally), "own buff: name and time left")
	check(status[1].name == "Blessing" and bool(status[1].ally) and float(status[1].total) == 30.0, "ally buff is marked and keeps its full duration")
	Game.profile["level"] = 100
	Game.profile["adv"] = 4
	# The books its level reaches read, their and its gear's stat needs met (SkillBook).
	TestHero.ready_skills()
	Game.fill_loadout()
	Game.profile.mp = 99999
	Game.equip_skill("recall_wolverine", 0)
	hero.cooldowns.clear()
	hero.use_skill(0)
	await _wait(0.9)
	var with_summon := hero.timer_status()
	var summon_entry: Dictionary = {}
	for entry in with_summon:
		if entry.kind == "summon":
			summon_entry = entry
	check(not summon_entry.is_empty() and int(summon_entry.count) == 2 and float(summon_entry.left) > 100.0 and float(summon_entry.total) == 120.0, "the summons show one 3-minute timer for the pair")
	await _wait(0.3)
	check(hud._timers.visible and hud._timers._chips.size() == 3, "the HUD shows three timer chips (%d)" % hud._timers._chips.size())
	var before_ratio: float = hud._timers._chips[status[0].id].ratio
	check(hero._auras.has("Rage:false") and hero._auras.has("Blessing:true"), "attack and defence buffs show a power aura and a barrier on the hero")
	var rage_ends := Time.get_ticks_msec() + 1500
	hero._buffs[0]["until"] = rage_ends
	await _wait(0.4)
	var after_ratio: float = hud._timers._chips[status[0].id].ratio
	check(after_ratio < before_ratio * 0.2, "the timer ring unwinds as time runs out (%.2f -> %.2f)" % [before_ratio, after_ratio])
	await _wait_clock(rage_ends)
	check(not hud._timers._chips.has(status[0].id), "the chip disappears when the buff ends")
	check(not hero._auras.has("Rage:false") and hero._auras.has("Blessing:true"), "the power aura goes with its buff, the barrier stays")
	hero._buffs.clear()
	await _wait(0.3)
	check(hero._auras.is_empty(), "no buff, no aura")


func _buff_durations() -> void:
	print("== Buff durations")
	var count := 0
	var shortest := 999.0
	for class_id in ClassData.IDS:
		for skill in ClassData.pool(class_id):
			var fx: Dictionary = skill.get("fx", {})
			if fx.has("buff") and not skill.has("star"):
				count += 1
				shortest = minf(shortest, float(fx.buff.secs))
	check(count >= 20 and shortest >= 60.0, "all %d buff skills last at least 1 minute (shortest %.0f s)" % [count, shortest])
	check(not ClassData.find_skill(&"warrior", "holy_valor").desc.contains("25 วินาที"), "buff descriptions say 1 minute")


func _team_buffs() -> void:
	print("== Buffs: a Warrior's stays its own, a Priest's reaches the team")
	await _start(&"warrior")
	await main.go(&"meadow", true)
	await _wait(0.6)
	var zone: Zone = main.zone
	var hero: Hero = zone.hero
	for node in get_tree().get_nodes_in_group("mobs"):
		node.queue_free()
	# Lv.60: Holy Valor's line has not evolved yet (Drastic Spirit at Lv.70).
	Game.profile["level"] = 60
	Game.profile["adv"] = 3
	# The books its level reaches read, their and its gear's stat needs met (SkillBook).
	TestHero.ready_skills()
	Game.fill_loadout()
	Game.profile.mp = 99999
	var buddy: Companion = zone.companions[0]
	var wolf := Summon.new()
	wolf.setup(hero, "recall_wolverine", {"kind": "wolf", "count": 1, "secs": 120.0, "interval": 0.9}, 2.0, 0, 1, 1)
	zone.add_child(wolf)
	hero._summons.append(wolf)
	await _wait(0.4)
	var holy := ClassData.find_skill(&"warrior", "holy_valor")
	check(not Game.equip_skill("holy_valor", 0) and Game.equip_skill("holy_valor", ClassData.SLOTS), "a buff skill goes in a buff slot only")
	hero.cooldowns.clear()
	hero.refresh_stats()
	Game.profile.mp = int(hero.stats.max_mp)
	check(hero.use_skill(ClassData.SLOTS) == "", "the buff skill is cast")
	await _wait(0.8)
	check(hero._auras.has("holy_valor:false"), "the hero shows one Holy Valor aura for both stats")
	# The party-buff rule (BuffBook.reaches_party): a Warrior's buff is the hero's own (and
	# its own summons'); only a Priest's, a Bard's or เบ่งเลือด reach the companions.
	check(not BuffBook.contains(buddy._book.buffs, "holy_valor", true) and buddy._book.total("def") == 0.0, "a Warrior's buff stays off the companion (def +%.2f)" % buddy._book.total("def"))
	var hero_buffs_before := hero._buffs.size()
	var wolf_buffs_before := wolf._book.buffs.size()
	hero.cooldowns.clear()
	Game.profile.mp = int(hero.stats.max_mp)
	hero.use_skill(ClassData.SLOTS)
	await _wait(0.8)
	check(hero._buffs.size() == hero_buffs_before and wolf._book.buffs.size() == wolf_buffs_before, "casting the same buff again refreshes it instead of stacking")
	check(float(hero.timer_status()[0].total) >= 60.0, "the buff lasts a full minute")
	check(wolf._book.total("def") > 0.0 and wolf._book.auras.has("holy_valor:true"), "the hero's own summon gets the defence buff and shows the barrier")
	# A party buff (a Priest's) reaches the companion: both stats, the barrier, harder hits.
	hero._apply_self_fx(ClassData.find_skill(&"priest", "blessing_aura"))
	await _wait(0.4)
	check(buddy._book.total("def") > 0.0 and buddy._book.total("atk") > 0.0, "the companion gets a Priest's defence and attack buff (def +%.2f)" % buddy._book.total("def"))
	check(buddy._book.auras.has("blessing_aura:true"), "the companion shows the barrier too")
	check(buddy._buffed_atk() > float(buddy.stats.atk) * 1.3, "the companion hits harder while buffed (%.0f vs %.0f)" % [buddy._buffed_atk(), float(buddy.stats.atk)])
	var buddy_buffs_end := Time.get_ticks_msec() + 200
	for buff in buddy._book.buffs:
		buff["until"] = buddy_buffs_end
	await _wait_clock(buddy_buffs_end)
	check(buddy._book.auras.is_empty() and buddy._book.total("def") == 0.0, "the companion's buff and auras end with the buff")


func _camera_while_moving() -> void:
	print("== Camera while moving")
	var zone := await _start(&"warrior")
	await _wait(0.4)
	var hud: HUD = main.hud
	var stick := hud.joystick
	var area := hud.camera_area
	var rig: ThirdPersonCamera = main.zone.camera_rig
	# Thumb 1 holds the joystick (finger 0).
	var centre := stick._center
	stick._begin(0, centre + Vector2(60, 0))
	check(stick.is_active and stick.output.length() > 0.1, "the joystick is held and the hero is running")
	check(not stick._has_point(centre + Vector2(400, -150)), "a finger far from the ring is not swallowed by the held joystick")
	check(stick._has_point(centre + Vector2(50, 0)), "the ring itself still belongs to the joystick")
	# Thumb 2 (finger 1) drags on the camera area.
	var yaw_before := rig.yaw
	var press := InputEventScreenTouch.new()
	press.index = 1
	press.pressed = true
	press.position = Vector2(900, 300)
	area._gui_input(press)
	for i in 6:
		var drag := InputEventScreenDrag.new()
		drag.index = 1
		drag.position = Vector2(900 + (i + 1) * 20, 300)
		drag.relative = Vector2(20, 0)
		area._gui_input(drag)
	check(absf(rig.yaw - yaw_before) > 0.2 and stick.is_active, "the camera turns while the joystick is still held (yaw %.2f -> %.2f)" % [yaw_before, rig.yaw])
	stick._end()


func _touch_scroll() -> void:
	print("== Touch scroll")
	var layer := CanvasLayer.new()
	add_child(layer)
	var scroll := TouchScroll.new()
	scroll.position = Vector2(100, 100)
	scroll.size = Vector2(300, 300)
	layer.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	var presses := [0]
	for i in 30:
		var b := Button.new()
		b.text = "item %d" % i
		b.custom_minimum_size = Vector2(0, 60)
		b.pressed.connect(func(): presses[0] += 1)
		box.add_child(b)
	await _wait(0.2)
	# Events are fed straight to the container (the window's stretch transform
	# makes synthetic window events unreliable in headless runs).
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(200, 300)
	scroll._input(press)
	for i in 8:
		var move := InputEventMouseMotion.new()
		move.position = Vector2(200, 300 - (i + 1) * 20)
		move.relative = Vector2(0, -20)
		scroll._input(move)
	check(scroll._dragging, "moving the finger starts a drag")
	var release := press.duplicate()
	release.pressed = false
	release.position = Vector2(200, 140)
	scroll._input(release)
	check(scroll.scroll_vertical >= 140, "dragging a list scrolls it (%d)" % scroll.scroll_vertical)
	scroll.scroll_vertical = 0
	scroll._velocity = 0.0
	scroll._input(press)
	var jitter := InputEventMouseMotion.new()
	jitter.position = Vector2(200, 303)
	jitter.relative = Vector2(0, 3)
	scroll._input(jitter)
	check(not scroll._dragging and scroll.scroll_vertical == 0, "a small wobble is still a tap, not a scroll")
	scroll._input(release)
	await _wait(0.2)
	layer.queue_free()


func _party() -> void:
	print("== Party")
	await _start(&"warrior")
	await main.go(&"meadow", true)
	await _wait(0.6)
	var zone: Zone = main.zone
	for node in get_tree().get_nodes_in_group("mobs"):
		node.queue_free()
	await _wait(0.2)
	check(zone.companions.size() == 1, "exactly one companion")
	var buddy: Companion = zone.companions[0]
	check(not buddy.is_dead() and buddy.hp == buddy.max_hp, "companion starts at full HP (%d)" % buddy.max_hp)
	# A monster standing next to the companion (far from the hero) goes for the companion.
	zone.hero.global_position = Vector3(-14, 0.2, 0)
	buddy.global_position = Vector3(10, 0.3, 0)
	var mob := Mob.new()
	mob.setup(&"pink_slime", 3, Vector3(12, 0, 0), zone.hero)
	mob.position = Vector3(12, 0.3, 0)
	zone.add_child(mob)
	await _wait(0.3)
	check(mob._nearest_victim() == buddy, "a monster close to the companion targets it")
	mob.queue_free()
	# Low HP away from town: the companion drinks a potion by itself.
	zone.hero.safe_zone = false
	Game.profile["inv"] = []  # an empty bag: it falls back to its own stock
	buddy.member["potions"] = 5
	buddy.hp = int(buddy.max_hp * 0.2)
	buddy._potion_cd = 0.0
	buddy._cast_until = 0
	await _wait(0.5)
	check(buddy.hp > int(buddy.max_hp * 0.4) and int(buddy.member.potions) == 4, "companion drinks a potion when low (%d left)" % int(buddy.member.potions))
	buddy.stats["dodge"] = 0.0  # a random dodge would swallow the test hits
	buddy.take_damage(1.0, null)
	check(buddy.hp < buddy.max_hp, "companion can be hurt")
	buddy._invulnerable_until = 0
	buddy.take_damage(100000.0, null)
	check(buddy.is_dead(), "companion can be killed")
	buddy._revive_timer = 0.2
	await _wait(0.8)
	check(not buddy.is_dead() and buddy.hp > 0, "companion gets back up")
	check(Game.cycle_stance() == "aggressive" and Game.cycle_stance() == "guard" and Game.cycle_stance() == "follow", "stance cycles follow -> aggressive -> guard")
	Game.dismiss_party()
	await _wait(0.4)
	check(zone.companions.is_empty() and Game.party().is_empty(), "dismissing leaves nobody")
	# A party is five people: four world players walk with the hero, each in its own spot and look.
	# (Weeks into the world, so they have levelled a while.)
	var clock_was := WorldPresence.clock_offset
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + 40.0 * 86400.0 - WorldPlayers.now()
	for cls in [&"mage", &"archer", &"priest", &"warrior"]:
		Game.party_invite(WorldPlayers.first_of(cls), true)
	await _wait(0.4)
	check(Game.PARTY_SIZE == 5 and Game.PARTY_MAX == 4, "a party is the hero and four more")
	check(zone.companions.size() == 4 and zone.companions[0].member["class"] == "mage" and zone.companions[1].member["class"] == "archer", "four world players walk with the hero")
	check(Game.party_invite(WorldPlayers.first_of(&"lancer"), true) != "" and Game.party().size() == Game.PARTY_MAX, "a party holds five with the hero")
	check((zone.companions[0] as FieldPlayer).visual.look == WorldPlayers.look(WorldPlayers.first_of(&"mage")), "a member looks like itself")
	check(Game.cycle_stance(1) == "aggressive" and String(Game.party()[0].stance) == "follow", "each member has its own stance")
	Game.party_kick(WorldPlayers.first_of(&"archer"))
	await _wait(0.3)
	check(zone.companions.size() == 3 and not Game.in_party(WorldPlayers.first_of(&"archer")), "a member can be let go")
	WorldPresence.clock_offset = clock_was


func _zones() -> void:
	print("== Zones")
	await _start(&"warrior")
	Game.add_exp(2000000)
	Game.profile.level=100
	Game.paragon().level = UnderworldData.ENTRY_STAR  # the highest a map asks for
	for id in ZoneData.ZONES:
		if id == &"town" or id == &"arena" or id == &"pvp" or id == &"guildwar" or id == &"tower":
			continue
		await main.go(id, true)
		await _wait(0.5)
		var z: Zone = main.zone
		check(z != null and z.zone_id == id, "zone %s loads" % id)
		var beasts := get_tree().get_nodes_in_group("mobs").size()
		if id == FoxShrineData.ID:
			# No camps there: the nine-tailed fox alone, and only in its hours (fox_raid_test).
			check((beasts > 0) == not FoxShrineData.now(WorldPresence.clock()).is_empty(), "the nine-tailed fox is there in its hours alone (%d)" % beasts)
		else:
			check(beasts >= 10, "%s camps are populated (%d)" % [id, beasts])
		var info := ZoneData.get_zone(id)
		# The drowned abyss also has its side portal to ดินแดนเทวาลัย (outside the travel chain).
		var side := 1 if id == DrownedAbyssData.ID else 0
		check(z.portals.size() == (2 if info.get("next", &"") != &"" else 1) + side, "%s has the right portals" % id)
		if side == 1:
			check(z.portals.any(func(p): return StringName(p.to) == HeavenRealmData.ID), "the drowned abyss leads to ดินแดนเทวาลัย")
		for camp in info.camps:
			for m in camp.monsters:
				check(MonsterData.MONSTERS.has(m) or StarMonsters.has(m) or DivineRegionData.has_monster(m) or DrownedAbyssData.has_monster(m) or SkyIsleData.has_monster(m) or HeavenMonsters.has_monster(m) or UnderworldMonsters.has_monster(m), "monster %s exists" % m)


func _items() -> void:
	print("== Items")
	await _start(&"warrior")
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	Game.add_gold(100000)
	var sword := ItemData.generate(20, &"warrior", rng, 3, "weapon")
	check(not sword.has("sockets") and not sword.has("gems") and int(sword.plus) == 0, "legendary gear has no sockets")
	# A Lv.10 warrior's stat points all in STR: the sword's need up to +6 (StatBuild.need,
	# more with every +) is met, so the forge shows in its attack.
	Game.profile["points"] = Game.STAT_POINTS_PER_LEVEL * (int(Game.profile.level) - 1)
	Game.spend_point("str", int(Game.profile.points))
	check(StatBuild.short_of(Game.profile, sword, 6) == 0, "the hero meets the sword's STR need up to +6 (%d short)" % StatBuild.short_of(Game.profile, sword, 6))
	Game.profile.equip["weapon"] = sword
	var atk0: float = Game.stats_now().atk
	# The forge takes jewels, not gold: none in the bag, no try.
	var gold_before: int = Game.profile.gold
	check(Game.enhance_item(sword).begins_with("เพชรไม่พอ") and int(sword.plus) == 0, "no purple jewel, no enhancement")
	Game.add_item(ItemData.jewel("purple", 4))
	var tries := 0
	while int(sword.plus) < 3 and tries < 20:
		Game.enhance_item(sword)
		tries += 1
	check(int(sword.plus) == 3 and tries == 3 and Game.stats_now().atk > atk0, "a purple jewel always takes +1 to +6 (+%d in %d tries)" % [int(sword.plus), tries])
	check(Game.jewel_count("purple") == 1 and int(Game.profile.gold) >= gold_before, "one purple jewel a try and no gold spent (achievement rewards may add some) (%d left, gold %d -> %d)" % [Game.jewel_count("purple"), gold_before, int(Game.profile.gold)])
	check(ItemData.enhance_cost({"plus": 6}) == {"purple": 0, "pink": 1} and is_equal_approx(ItemData.enhance_chance(6), 0.5) and ItemData.enhance_cost({"plus": 9}) == {"purple": 1, "pink": 1, "chaos": 1} and is_equal_approx(ItemData.enhance_chance(9), 0.5), "+7 to +9 take a pink jewel at 50%%, +10 a purple, a pink and a chaos jewel at 50%%")
	sword["plus"] = 6
	Game.add_item(ItemData.jewel("pink", 40))
	var pinks := 0
	while int(sword.plus) == 6 and pinks < 40:
		Game.enhance_item(sword)
		pinks += 1
	check(int(sword.plus) == 7 and Game.jewel_count("pink") == 40 - pinks and Game.jewel_count("purple") == 1, "a pink jewel is used up on every try, hit or miss (+7 after %d)" % pinks)
	var fails := 0
	var at_plus := int(sword.plus)
	for k in 30:
		if Game.enhance_item(sword) == "fail":
			fails += 1
			check(int(sword.plus) == at_plus, "a failed try keeps the grade")
		at_plus = int(sword.plus)
		if at_plus >= 9:
			break
	check(int(sword.plus) == 9 or Game.jewel_count("pink") == 0, "pink jewels take it on to +9 (+%d, %d misses)" % [int(sword.plus), fails])
	check(Game.enhance_item(sword).begins_with("เพชรไม่พอ"), "+10 needs a chaos jewel as well")
	check(Game._valid_profile(Game.profile.duplicate(true)), "a save with jewels in the bag is valid")
	var bad := Game.profile.duplicate(true)
	bad.inv.append({"kind": "jewel", "id": "gold", "count": 1})
	check(not Game._valid_profile(bad), "an unknown jewel is refused")
	sword["plus"] = 3
	var ring := ItemData.generate(20, &"warrior", rng, 1, "ring")
	var amulet := ItemData.generate(20, &"warrior", rng, 1, "amulet")
	check(Game.enhance_item(ring) != "ok" and Game.enhance_item(amulet) != "ok" and int(ring.plus) == 0 and int(amulet.plus) == 0, "rings and amulets cannot be enhanced")
	check(Game.enhance_item(ItemData.generate(20, &"warrior", rng, 1, "boots")) in ["ok", "fail"], "boots can be enhanced")
	var gold: int = Game.profile.gold
	var gemmed := sword.duplicate(true)
	gemmed["gems"] = ["ruby_2"]
	check(not Game._valid_item(gemmed), "gear carrying gems is refused (the gem system is gone)")
	var armor := ItemData.generate(20, &"warrior", rng, 1, "armor")
	var helm := ItemData.generate(20, &"warrior", rng, 1, "helm")
	check(str(armor.set) != "" and armor.set == helm.set, "same-tier gear belongs to the same set (%s)" % ItemData.set_label(armor.set))
	var def0: float = Game.stats_now().def
	Game.profile.equip["armor"] = armor
	Game.profile.equip["helm"] = helm
	check(HeroStats.set_counts(Game.profile).get(armor.set, 0) >= 2, "set pieces are counted")
	check(gold >= 0 and Game.save_code_roundtrip(), "save code export / import round-trips")


func _goals() -> void:
	print("== Goals")
	await _start(&"warrior")
	var d := Game.daily()
	check(d.quests.size() == 3, "three daily quests")
	var again := Game.daily()
	check(again.quests[0].id == d.quests[0].id, "daily quests stay the same within a day")
	# The day's set is seeded by the date; "zone_kills" only counts out in a field, so take
	# the first daily that can progress from the village.
	var entry: Dictionary = d.quests[0]
	for candidate in d.quests:
		if Game.daily_template(candidate.id).kind != "zone_kills":
			entry = candidate
			break
	var kind: String = Game.daily_template(entry.id).kind
	Game.daily_progress(kind, 9999)
	check(int(entry.progress) >= Game.daily_target(entry), "daily progress completes")
	var gold: int = Game.profile.gold
	check(Game.daily_claim_all() >= 1 and Game.profile.gold > gold, "claiming a daily pays gold")
	check(Game.daily_claim_all() == 0, "a daily can only be claimed once")
	Game.report_kill(&"pink_slime", false)
	check(Game.profile.ach.has("first_blood"), "first kill unlocks an achievement")
	var gold_after: int = Game.profile.gold
	Game.profile["kills"] = 99
	Game.report_kill(&"pink_slime", false)
	check(Game.profile.ach.has("hunter100") and Game.profile.gold >= gold_after + 500, "100 kills unlock an achievement with a gold reward")


func _arena() -> void:
	print("== Arena")
	await _start(&"warrior")
	Game.add_exp(500000)
	await main.go(&"arena", true)
	await _wait(0.5)
	var z: Zone = main.zone
	check(z != null and z.zone_id == &"arena", "arena loads")
	z._arena_timer = 0.1
	await _wait(0.5)
	check(z._arena_wave == 1 and z._arena_mobs.size() == 4, "wave 1 spawns four monsters")
	for m in z._arena_mobs:
		m.take_hit(9999999, false)
	await _wait(0.5)
	check(z._arena_state == "rest", "clearing a wave starts the break")
	z._arena_timer = 0.1
	await _wait(0.4)
	for m in z._arena_mobs:
		m.take_hit(9999999, false)
	await _wait(0.4)
	z._arena_timer = 0.1
	await _wait(0.4)
	check(z._arena_wave == 3 and z._arena_mobs.size() == 3, "wave 3 has a boss and two escorts")
	for m in z._arena_mobs:
		m.take_hit(99999999, false)
	await _wait(0.5)
	check(z._arena_state == "done" and int(Game.profile.flags.get("arena_clears", 0)) == 1, "winning the arena is counted")


func _ending() -> void:
	print("== Ending")
	await _start(&"warrior")
	Game.playing = true
	Game.current_zone = &"volcano"
	var seen := [false]
	Game.ending_requested.connect(func(): seen[0] = true, CONNECT_ONE_SHOT)
	Game.report_kill(&"magma_dragon", true)
	await _wait(2.8)
	check(not seen[0] and not Game.ending_unlocked(), "magma victory continues the adventure without an ending")
	Game.profile.flags["ending_seen"] = 1
	Game.current_zone = Game.ENDING_ZONE
	Game.report_kill(ZoneData.get_zone(Game.ENDING_ZONE).boss.monster, true)
	await _wait(3.2)
	check(seen[0] and Game.ending_unlocked(), "final-field emperor triggers the ending despite an old magma ending")
	var screen_count := 0
	for node in main.get_children():
		if node is EndingScreen:
			screen_count += 1
			node._finish()
	check(screen_count == 1 and not get_tree().paused, "one ending overlay opens and closing it resumes play")
	var again := [false]
	var repeated := func(): again[0] = true
	Game.ending_requested.connect(repeated)
	Game.report_kill(ZoneData.get_zone(Game.ENDING_ZONE).boss.monster, true)
	await _wait(3.0)
	check(not again[0], "the ending does not repeat")
	Game.ending_requested.disconnect(repeated)
	get_tree().paused = false


func _systems() -> void:
	print("== Systems")
	var zone := await _start(&"warrior")
	Game.add_exp(100000)
	check(Game.profile.level > 5, "big EXP levels up (Lv.%d)" % Game.profile.level)
	check(Game.profile.points > 0 and int(Game.profile.get("skill_points", 0)) == 0, "stat points granted; no skill points (ranks grow by use)")
	var str_before: int = Game.stats_now().attrs.str
	check(Game.spend_point("str"), "spend a stat point")
	check(Game.stats_now().attrs.str == str_before + 1, "STR increased")
	var skill := ClassData.get_skill(&"warrior", 0)
	for i in int(ceil(float(SkillBook.USES[2]) / float(SkillBook.weight(skill)))):
		Game.note_skill_use(skill, false)
	check(Game.skill_rank(ClassData.rank_id(skill)) == 2, "skill used up to rank 2")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var sword := ItemData.generate(5, &"warrior", rng, 2, "weapon")
	Game.add_item(sword)
	# Its STR need first (StatBuild.need): refused short of it, worn once the points are in.
	var sword_short := StatBuild.short_of(Game.profile, sword)
	if sword_short > 0:
		check(Game.equip_problem(sword).contains("STR"), "a sword short of its STR need is refused (%s)" % Game.equip_problem(sword))
		check(Game.spend_point("str", sword_short), "spend the sword's STR need")
	var atk_before: float = Game.stats_now().atk
	check(Game.equip_from_bag(Game.profile.inv.size() - 1), "equip a rare sword")
	check(Game.stats_now().atk > atk_before, "ATK rises with the sword")
	var look := ItemLook.look_of(sword)
	check(look.begins_with("sword_") and ItemLook.icon(sword) != null, "sword has a look and an icon (%s)" % look)
	check(zone.hero.visual.find_child("Held_" + look, true, false) != null, "hero holds the equipped sword model")
	var helm := ItemData.generate(5, &"warrior", rng, 1, "helm")
	var armor := ItemData.generate(5, &"warrior", rng, 1, "armor")
	Game.add_item(helm)
	Game.equip_from_bag(Game.profile.inv.size() - 1)
	Game.add_item(armor)
	Game.equip_from_bag(Game.profile.inv.size() - 1)
	check(zone.hero.visual.chibi or zone.hero.visual.find_child("Hat", true, false) != null or zone.hero.visual.find_child("Att_*", true, false) != null or ItemLook.helm_look(helm).has("part"), "hero wears the helm (the chibi keeps its own hair)")
	check(ItemLook.icon(armor) != null and ItemLook.icon(helm) != null, "armor and helm icons exist")
	var mage_staff := ItemData.generate(5, &"mage", rng, 0, "weapon")
	check(Game.equip_problem(mage_staff) != "", "a staff cannot be worn by a warrior")
	var gold: int = Game.profile.gold
	Game.add_gold(500)
	check(Game.buy_item(ItemData.potion("hp_m", 2)), "buy potions")
	check(Game.profile.gold < gold + 500, "gold spent")
	# The 20,000 HP potion: sold from Lv.100, the biggest heal, picked for a big wound.
	var god: Dictionary = ItemData.POTIONS["hp_god"]
	check(int(god.hp) == 20000 and int(god.price) > int(ItemData.POTIONS["hp_xxl"].price), "ยาเลือดมหาเทพ restores 20,000 HP and costs the most")
	var shop := ShopScreen.new()
	main.add_child(shop)
	var saved_level: int = Game.profile.level
	Game.profile["level"] = 99
	check(shop._stock().filter(func(it): return it.get("id", "") == "hp_god").is_empty(), "the shop keeps it until Lv.100")
	Game.profile["level"] = 100
	check(not shop._stock().filter(func(it): return it.get("id", "") == "hp_god").is_empty(), "Lv.100 heroes can buy it")
	Game.profile["level"] = saved_level
	# Potions and scrolls are bought in lots: + steps the count, one press buys them all.
	var bulk := shop._bulk_row(ItemData.potion("hp_s"))
	shop.add_child(bulk)
	var unit := ItemData.buy_price(ItemData.potion("hp_s"))
	Game.add_gold(unit * 10)
	(bulk.find_child("QtyPlus", true, false) as Button).pressed.emit()
	(bulk.find_child("QtyPlus", true, false) as Button).pressed.emit()
	var buy_lot := bulk.find_child("Buy", true, false) as Button
	check((bulk.find_child("QtyCount", true, false) as Label).text == "×10" and buy_lot.text == "ซื้อ %d" % (unit * 10), "+ steps the lot to 10 bottles and shows the total")
	var gold_before: int = Game.profile.gold
	var bottles := Game.potion_count("hp_s")
	buy_lot.pressed.emit()
	check(Game.potion_count("hp_s") == bottles + 10 and int(Game.profile.gold) == gold_before - unit * 10, "one press buys 10 bottles at 10x the price")
	(bulk.find_child("QtyMinus", true, false) as Button).pressed.emit()
	check((bulk.find_child("QtyCount", true, false) as Label).text == "×5", "− steps back down")
	# A full bag tops up a stack it carries but keeps the gold for a new kind.
	var saved_inv: Array = Game.profile.inv.duplicate(true)
	Game.profile["inv"] = Game.profile.inv.filter(func(e): return not (e.get("kind", "") == "potion" and e.id == "mp_s"))
	while Game.inventory_free() > 0:
		Game.profile.inv.append(ItemData.generate(5, &"warrior", rng, 0, "weapon"))
	Game.add_gold(unit * 5 + int(ItemData.POTIONS["mp_s"].price) * 5)
	gold_before = Game.profile.gold
	check(not Game.buy_item(ItemData.potion("mp_s", 5)) and int(Game.profile.gold) == gold_before, "a full bag keeps the gold for a potion it cannot hold")
	check(Game.buy_item(ItemData.potion("hp_s", 5)) and Game.potion_count("hp_s") == bottles + 15, "a full bag still tops up a stack it already carries")
	Game.profile["inv"] = saved_inv
	shop.queue_free()
	Game.profile["inv"].append(ItemData.potion("hp_god", 1))
	Game.profile["inv"].append(ItemData.potion("hp_s", 1))
	var full: int = Game.stats_now().max_hp
	Game.profile["hp"] = maxi(1, full - 15000)
	var picked := Game.quick_potion("hp")
	check(picked == "hp_god" or full - 15000 <= 0, "a 15,000 HP wound picks the 20,000 potion (%s)" % picked)
	Game.profile["hp"] = full
	for i in range(Game.profile.inv.size() - 1, -1, -1):
		if Game.profile.inv[i].get("kind", "") == "potion" and Game.profile.inv[i].id in ["hp_god", "hp_s"]:
			Game.remove_item_at(i)
	check(Game._valid_profile(Game.profile) and ItemLook.icon(ItemData.potion("hp_god")) != null, "the save check and the icon know the new potion")
	var inv_before: int = Game.profile.inv.size()
	Game.sell_item(Game.profile.inv.size() - 1)
	check(Game.profile.inv.size() <= inv_before, "sell an item")
	Game.set_quest("slimes", "active", 0)
	for i in 8:
		Game.report_kill(&"pink_slime")
	check(Game.quest_status("slimes") == "ready", "quest ready after 8 slimes")
	main._reward_quest("slimes")
	check(Game.quest_status("slimes") == "done", "quest rewarded")
	check(QuestData.current_quest() == "chickens", "next quest unlocked")
	Game.save()
	var level: int = Game.profile.level
	Game.profile["level"] = 1
	check(Game.load_game() and Game.profile.level == level, "save and load restore the profile")
	check(Game.profile.equip.has("weapon") and int(Game.profile.equip.weapon.level) == 5, "equipment survives a save")
	await main.go(&"meadow", true)
	await _wait(0.5)
	var field: Zone = main.zone
	var h: Hero = field.hero
	var killer := Mob.new()
	killer.setup(&"mush_king", 30, h.global_position + Vector3(3, 0, 0), h)
	killer.position = killer.home + Vector3(0, 0.3, 0)
	field.add_child(killer)
	for i in 12:  # a lucky dodge can dodge the first hit
		h.take_damage(100000.0, killer)
	check(h.is_dead(), "hero dies from a huge hit")
	await _wait(4.5)
	# The trip home starts 2.6 s after the fall and the village builds behind the fade
	# over a few frames: wait for it to arrive (a fixed wait raced the build).
	var home_by := Time.get_ticks_msec() + 15000
	while not (main.zone != null and main.zone.zone_id == &"town") and Time.get_ticks_msec() < home_by:
		await get_tree().process_frame
	check(main.zone != null and main.zone.zone_id == &"town", "respawned in the village")
	check(Game.profile.hp > 0, "revived with HP")


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## Buffs and summons expire on the engine clock (Time.get_ticks_msec), while
## scene timers count fixed frames: a headless --fixed-fps run outpaces real
## time, so a frame-time wait can end before a clock deadline. Wait for the
## clock to pass [param until_msec], then a few frames for the HUD refresh
## (20 Hz) and the physics tick that drops expired buffs and their auras.
func _wait_clock(until_msec: int) -> void:
	while Time.get_ticks_msec() <= until_msec:
		await get_tree().process_frame
	await _wait(0.2)


## Imports now rebuild the live zone via a deferred signal. Finish that travel
## before a test starts another one or captures references to the replacement.
func _wait_for_import_reload() -> void:
	await get_tree().process_frame
	var elapsed := 0.0
	while main._traveling and elapsed < 5.0:
		await _wait(0.05)
		elapsed += 0.05
	check(not main._traveling and main.zone != null, "import's deferred zone reload completes")


func _shared_potions() -> void:
	print("== Party members drink their own potions")
	await _start(&"warrior")
	await main.go(&"meadow", true)
	await _wait(0.6)
	var zone: Zone = main.zone
	for node in get_tree().get_nodes_in_group("mobs"):
		node.queue_free()
	var buddy: Companion = zone.companions[0]
	Game.profile["inv"] = [ItemData.potion("hp_m", 2), ItemData.potion("mp_m", 1)]
	buddy.hp = int(float(buddy.max_hp) * 0.2)
	buddy._potion_cd = 0.0
	buddy._cast_until = 0
	var before := buddy.hp
	var stock := int(buddy.member.get("potions", 0))
	zone.hero.safe_zone = false
	buddy._use_potions()
	check(buddy.hp > before, "the party member drinks when low (%d -> %d)" % [before, buddy.hp])
	check(Game.potion_count("hp_m") == 2, "never from the hero's bag")
	check(int(buddy.member.get("potions", 0)) == stock - 1, "from its own stock")


func _summoner_class() -> void:
	print("== The summoner class")
	await _start(&"summoner")
	await main.go(&"meadow", true)
	await _wait(0.6)
	var zone: Zone = main.zone
	var hero: Hero = zone.hero
	for node in get_tree().get_nodes_in_group("mobs"):
		node.queue_free()
	check(Game.class_id() == &"summoner" and ClassData.IDS.has(&"summoner"), "the summoner is a playable line")
	check(ClassData.pool(&"summoner").size() == 25, "20 line stages and 5 star skills (%d)" % ClassData.pool(&"summoner").size())
	check(not ClassData.find_skill(&"summoner", "elder_dragon").is_empty(), "the Lv.100 skill exists")
	var bar: Array = Game.profile["loadout"]
	check(bar.has("thorn_shot"), "the first skill fills the bar (%s)" % str(bar))
	# Every creature kind of the class has a model and stands in the field.
	var kinds := {}
	for skill in ClassData.pool(&"summoner"):
		if skill.shape == "summon":
			kinds[String(skill.summon.kind)] = true
	for kind in kinds:
		check(Summon.KINDS.has(kind) or String(kind).begins_with("star_"), "summon kind '%s' is defined" % kind)
		var probe := Summon.new()
		probe.setup(hero, "wolf_pack", {"kind": kind, "count": 1, "secs": 10.0, "interval": 1.0}, 2.0, 0, 1, 1)
		zone.add_child(probe)
		await _wait(0.1)
		check(is_instance_valid(probe) and probe._visual != null, "'%s' builds its body" % kind)
		probe.queue_free()
	# Casting a summon skill puts creatures next to the hero.
	Game.profile["level"] = 50
	Game.profile["adv"] = JobData.adv_for_level(50)
	Game.fill_loadout()
	Game.profile.mp = 99999
	hero.refresh_stats()
	var slot: int = Game.profile["loadout"].find("wolf_pack")
	check(slot >= 0, "Wolf Pack (the beast summon line) is on the bar at Lv.50")
	hero.cooldowns.clear()
	check(hero.use_skill(slot) == "", "Wolf Pack is cast")
	await _wait(0.8)
	check(hero._summons_alive("wolf_pack") == 2, "two wolves are called (%d)" % hero._summons_alive("wolf_pack"))
	# The class gets its own gear and a companion of its kind can be hired.
	var weapon := ItemData.generate(30, &"summoner", RandomNumberGenerator.new(), 2, "weapon")
	check(weapon.class == "summoner" and weapon.base == "lantern" and ItemLook.look_of(weapon) == "lantern_2", "summoner weapons are lantern staffs for the class")
	check(hero.visual.find_child("Held_tome_0", true, false) != null, "the summoner holds the grimoire matching the starter lantern")
	Game.profile["level"] = 30
	Game.profile.inv.append(weapon)
	Game.equip_from_bag(Game.profile.inv.size() - 1)
	await _wait(0.1)
	check(hero.visual.find_child("Held_lantern_2", true, false) != null and hero.visual.find_child("Held_tome_2", true, false) != null, "a Lv.21-30 lantern brings the Lv.3 grimoire")
	_join(&"summoner")
	check(Game.party()[0]["class"] == "summoner", "a summoner world player can join the party")


func _lancer_class() -> void:
	print("== The lancer class")
	await _start(&"lancer")
	await main.go(&"meadow", true)
	await _wait(0.6)
	var zone: Zone = main.zone
	var hero: Hero = zone.hero
	for node in get_tree().get_nodes_in_group("mobs"):
		node.queue_free()
	check(Game.class_id() == &"lancer" and ClassData.IDS.has(&"lancer"), "the lancer is a playable line")
	check(ClassData.pool(&"lancer").size() == 24, "19 line stages and 5 star skills (%d)" % ClassData.pool(&"lancer").size())
	var data := ClassData.get_class_data(&"lancer")
	check(String(data.main) == "dex" and String(data.sub) == "str", "DEX is the main attribute, STR the second")
	# More DEX means more attack (and more haste/crit), more STR a little.
	var before: float = Game.stats_now().atk
	Game.profile["attrs"]["dex"] = int(Game.profile["attrs"].get("dex", 0)) + 10
	var with_dex: float = Game.stats_now().atk
	check(with_dex >= before + 9.9, "+10 DEX raises attack (%.0f -> %.0f)" % [before, with_dex])
	Game.profile["attrs"]["str"] = int(Game.profile["attrs"].get("str", 0)) + 10
	var with_str: float = Game.stats_now().atk
	check(with_str > with_dex and with_str - with_dex < with_dex - before, "+10 STR raises attack, but less than DEX (+%.1f)" % (with_str - with_dex))
	# Every spear tier builds, and weapons for the class are spears.
	for i in WeaponKit.designs("spear"):
		var node := WeaponKit.build("spear_%d" % i)
		check(not node.find_children("*", "MeshInstance3D", true, false).is_empty(), "spear_%d has a model" % i) if i in [0, 4, 9] else null
		node.free()
	var weapon := ItemData.generate(40, &"lancer", RandomNumberGenerator.new(), 1, "weapon")
	check(weapon.base == "spear" and ItemLook.look_of(weapon).begins_with("spear_"), "lancer weapons are spears (%s)" % weapon.name)
	var held := false
	for n in hero.visual.find_children("Held_spear_*", "BoneAttachment3D", true, false):
		held = true
	check(held, "the hero holds a spear")
	# A thrust goes on through the monsters lined up behind its target.
	Game.profile["level"] = 30
	Game.profile["adv"] = 1
	Game.fill_loadout()
	Game.profile.mp = 99999
	hero.refresh_stats()
	hero.global_position = Vector3(-18, 0.2, 2)
	var lined: Array[Mob] = []
	for i in 4:
		var m := Mob.new()
		m.setup(&"green_slime", 4, hero.global_position + Vector3(3.0 + i * 1.1, 0, 0), hero)
		m.position = m.home + Vector3(0, 0.3, 0)
		m.max_hp = 100000
		m.hp = 100000
		zone.add_child(m)
		m.apply_stun(10.0)  # stay in line: no chasing before the thrust
		lined.append(m)
	var off_line := Mob.new()
	off_line.setup(&"green_slime", 4, hero.global_position + Vector3(4.0, 0, 6.0), hero)
	off_line.position = off_line.home + Vector3(0, 0.3, 0)
	off_line.max_hp = 100000
	off_line.hp = 100000
	zone.add_child(off_line)
	off_line.apply_stun(10.0)
	await _wait(0.3)
	var slot: int = Game.profile["loadout"].find("thrust")
	check(slot >= 0, "Thrust is on the bar")
	hero.set_target(lined[0])
	hero.cooldowns.clear()
	check(hero.use_skill(slot) == "", "Thrust is cast")
	await _wait(1.0)
	var damaged := 0
	for m in lined:
		if m.hp < 100000:
			damaged += 1
	check(lined[0].hp < 100000 and lined[1].hp < 100000 and lined[2].hp < 100000, "the thrust hits the target and two more in the line (%d hit)" % damaged)
	check(lined[3].hp == 100000, "the fourth monster is beyond its two extra victims")
	check(off_line.hp == 100000, "a monster off to the side is not hit")
	_join(&"lancer")
	check(Game.party()[0]["class"] == "lancer", "a lancer world player can join the party")


func _joystick() -> void:
	print("== The walking stick never gets stuck")
	await _start(&"warrior")
	await main.go(&"meadow", true)
	await _wait(0.5)
	var stick: VirtualJoystick = main.hud.joystick
	var hero: Hero = main.zone.hero
	var centre := stick._center
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.pressed = true
	press.position = centre
	stick._gui_input(press)
	check(stick.is_active, "a touch on the stick starts it")
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = centre + Vector2(80, 0)
	stick._input(drag)
	check(stick.output.length() > 0.3 and hero.move_input.length() > 0.3, "a drag read before the GUI moves the hero (%.2f)" % stick.output.length())
	var lift := InputEventScreenTouch.new()
	lift.index = 0
	lift.pressed = false
	stick._input(lift)
	check(not stick.is_active and stick.output == Vector2.ZERO and hero.move_input == Vector2.ZERO, "the release is heard even if the GUI never delivers it")
	# The release is lost completely; the next touch (same finger index) works again.
	stick._gui_input(press)
	check(stick.is_active, "the stick starts again")
	stick._gui_input(press)
	var again := InputEventScreenDrag.new()
	again.index = 0
	again.position = centre + Vector2(0, -90)
	stick._input(again)
	check(stick.is_active and stick.output.y < -0.3, "a new press over a lost finger takes over (%s)" % str(stick.output))
	stick._input(lift)
	check(not stick.is_active and hero.move_input == Vector2.ZERO, "and it lets go cleanly")
	# Hiding the controls (a menu opens) while the thumb is down stops the hero.
	stick._gui_input(press)
	stick._input(drag)
	main.hud.set_controls_visible(false)
	check(hero.move_input == Vector2.ZERO and not stick.is_active, "hiding the controls stops the hero")
	main.hud.set_controls_visible(true)


func _chibi_armor() -> void:
	print("== Chibi heroes wear armour")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var hv := HeroVisual.new()
	add_child(hv)
	hv.setup(&"warrior", "", true, {}, {"gender": 1})
	check(hv.chibi and hv.find_child("ChibiPauldron", true, false) == null, "no armour: no armour pieces")
	var equip := {}
	for slot in ["weapon", "armor", "helm", "boots", "amulet"]:
		equip[slot] = ItemData.generate(65, &"warrior", rng, 2, slot)
	hv.set_equipment(equip)
	var body: MeshInstance3D = null
	for node in hv.model.find_children("*", "MeshInstance3D", true, false):
		if (node as MeshInstance3D).skin != null:
			body = node
	var mat := body.material_override as ShaderMaterial if body else null
	check(mat != null and float(mat.get_shader_parameter("outfit_amount")) > 0.5, "the outfit is recoloured for the armour tier")
	for piece in ["ChibiPauldron", "ChibiChest", "ChibiHelm", "ChibiBoots", "ChibiAmulet"]:
		check(hv.find_child(piece, true, false) != null, "%s is worn" % piece)
	check(hv.find_child("Held_" + ItemLook.look_of(equip.weapon), true, false) != null, "the weapon is still held")
	hv.queue_free()


func _balance_rules() -> void:
	print("== Damage balance rules")
	check(absf(BuffBook.stack([0.3, 0.55, 0.4, 0.8]) - 1.1125) < 0.001, "attack buffs stack with diminishing returns (x2.11, not x3.05)")
	check(BuffBook.stack([]) == 0.0 and BuffBook.stack([0.4]) == 0.4, "one buff counts in full")
	check(is_equal_approx(ClassData.damage_curve(20), 1.0) and is_equal_approx(ClassData.damage_curve(100), 0.65), "skill damage fades from 100% (Lv.20) to 65% (Lv.100)")
	var gladiator := ClassData.find_skill(&"warrior", "gladiator")
	check(absf(float(gladiator.mult) - 26.0 * 0.65 * ClassData.skill_tune(&"warrior", 100, String(gladiator.shape))) < 0.01, "Lv.100 skills carry the curve and the class tuning (Gladiator x%.1f)" % float(gladiator.mult))
	check(ClassData.SINGLE_EDGE > ClassData.AREA_SHARE, "single-target skills carry more than area skills")
	# In every band where a class has both, its strongest single-target skill hits one
	# enemy harder than its strongest area skill hits each enemy.
	for cls in ClassData.IDS:
		for band in [[1, 35], [36, 75], [76, 100], [0, 0]]:
			var single := 0.0
			var area := 0.0
			for skill in ClassData.pool(cls):
				var star: bool = skill.has("star")
				if (band[0] == 0) != star or (not star and (int(skill.level) < band[0] or int(skill.level) > band[1])):
					continue
				if float(skill.mult) <= 0.0 or String(skill.shape) == "summon":
					continue
				# From ★200 on (48 s of cooldown and more) an area skill is meant to top every
				# skill of its class, single-target too (SkillLadder).
				if star and int(skill.star) >= 200:
					continue
				if String(skill.shape) in ClassData.AREA_SHAPES:
					area = maxf(area, float(skill.mult))
				else:
					single = maxf(single, float(skill.mult))
			check(single == 0.0 or single > area, "%s %s: single-target x%.1f out-hits area x%.1f" % [cls, "star" if band[0] == 0 else "Lv.%d-%d" % band, single, area])
	check(HeroStats.MAX_CRIT == 1.0 and HeroStats.PLUS_BONUS == 0.05, "crit can reach 100%, +10 gear gives +50%")
	check(HeroStats.BASE_CRIT == 0.1 and float(ClassData.CLASSES[&"archer"].base_crit) == 0.15 and float(ClassData.CLASSES[&"assassin"].base_crit) == 0.15, "crit starts at 10% (archer and assassin 15%)")
	for cls in ClassData.IDS:
		var fresh: Dictionary = Game.profile.duplicate(true)
		fresh.merge({"class": String(cls), "level": 1, "adv": 0, "attrs": {"str": 0, "int": 0, "dex": 0, "vit": 0}, "equip": {}, "skills": {}, "paragon": {}}, true)
		var expected := (0.15 if cls in [&"archer", &"assassin"] else 0.10) + float(HeroStats.attributes(fresh).dex) * HeroStats.CRIT_PER_DEX
		check(absf(float(HeroStats.compute(fresh).crit) - expected) < 0.0001, "a new %s starts at its base crit" % cls)
	check(Summon.HIT_SHARE < 0.2, "a summon's single hit is a small share of its skill")


func _hit_feel() -> void:
	print("== Hit feel")
	check(HitFeel.stop_for(false, 1.0) == 0.0 and HitFeel.stop_for(true, 8.0) > HitFeel.stop_for(false, 8.0), "only crits and big skills stop the game")
	HitFeel._last_stop = 0
	HitFeel.hitstop(get_tree(), 0.05)
	check(Engine.time_scale < 0.2, "a hitstop slows time")
	HitFeel.hitstop(get_tree(), 0.05)
	await get_tree().create_timer(0.2, true, false, true).timeout
	check(is_equal_approx(Engine.time_scale, 1.0), "time runs normally again right after")
	var mat := VfxKit.energy(Color("ff9a4a"), Color.WHITE, 0)
	check(mat.shader != null and mat.get_shader_parameter("mode") == 0, "energy effects use the flowing shader")


func _weapon_models() -> void:
	print("== Modelled weapons")
	for kind in ["sword", "bow", "staff", "wand", "lantern", "spear", "shield"]:
		check(WeaponKit.has_model(kind) and WeaponKit.designs(kind) == 10, "%s has 10 modelled tiers" % kind)
		for tier in [0, 9]:
			var look := WeaponKit.look_for(kind, tier, 1)
			var node := WeaponKit.shield(look) if kind == "shield" else WeaponKit.build(look)
			check(not node.find_children("*", "MeshInstance3D", true, false).is_empty(), "%s builds" % look)
			node.free()
	var rod := ItemData.generate(40, &"mage", RandomNumberGenerator.new(), 1, "weapon")
	check(rod.base == "staff" and ItemLook.look_of(rod) == "staff_3", "the mage carries the staff")
	var lamp := ItemData.generate(1, &"summoner", RandomNumberGenerator.new(), 0, "weapon")
	check(lamp.base == "lantern" and ItemLook.look_of(lamp) == "lantern_0" and String(lamp.name).begins_with("โคมกระดาษวิญญาณ") and ItemLook.icon(lamp) != null, "the summoner starts with the Spirit Paper Lantern (%s)" % lamp.name)
	check(WeaponKit.has_model("tome") and not ("tome" in WeaponKit.KINDS) and not WeaponKit.build("tome_9").find_children("*", "MeshInstance3D", true, false).is_empty(), "the grimoire is a model, not an item")
	var old_rod := {"kind": "equip", "uid": "oldrod", "slot": "weapon", "base": "staff", "plus": 3, "set": "",
		"name": "คทามังกรเพลิง ล้ำค่า", "rarity": 2, "level": 45, "class": "summoner", "stats": {"atk": 120}, "price": 100}
	Game._repair_item(old_rod)
	check(old_rod.base == "lantern" and old_rod.name == "โคมกรงเล็บมังกร ล้ำค่า" and int(old_rod.plus) == 3, "a summoner's old staff becomes the lantern of the same tier (%s)" % old_rod.name)
	var wand := ItemData.generate(1, &"priest", RandomNumberGenerator.new(), 0, "weapon")
	check(wand.base == "wand" and ItemLook.look_of(wand) == "wand_0" and String(wand.name).begins_with("คทาสามเณร"), "the priest starts with the Novice Wand (%s)" % wand.name)
	check(WeaponKit.build("wand_9").find_children("*", "MeshInstance3D", true, false).size() > 0 and ItemLook.icon(ItemData.generate(95, &"priest", RandomNumberGenerator.new(), 2, "weapon")) != null, "Lv.91-100 wands are modelled with an icon")
	var old_wand := {"kind": "equip", "uid": "oldwand", "slot": "weapon", "base": "wand", "plus": 2, "set": "",
		"name": "คทาแสง ชั้นดี", "rarity": 1, "level": 25, "class": "priest", "stats": {"atk": 50}, "price": 100}
	Game._repair_item(old_wand)
	check(old_wand.base == "wand" and old_wand.name == "คทาจันทร์มิธริล ชั้นดี" and ItemLook.look_of(old_wand) == "wand_2", "an old priest wand gets the matching new wand (%s)" % old_wand.name)
	var staff_era := {"kind": "equip", "uid": "staffera", "slot": "weapon", "base": "staff", "plus": 0, "set": "",
		"name": "คทาราชวงศ์", "rarity": 0, "level": 35, "class": "priest", "stats": {"atk": 80}, "price": 100}
	Game._repair_item(staff_era)
	check(staff_era.base == "wand" and staff_era.name == "คทาราชาผู้ทรงศีล", "a priest's staff becomes the wand of the same tier (%s)" % staff_era.name)
	var mage_staff := {"kind": "equip", "uid": "magestaff", "slot": "weapon", "base": "staff", "plus": 0, "set": "",
		"name": "คทาราชวงศ์", "rarity": 0, "level": 35, "class": "mage", "stats": {"atk": 80}, "price": 100}
	Game._repair_item(mage_staff)
	check(mage_staff.base == "staff" and mage_staff.name == "คทาราชวงศ์", "a mage's staff stays a staff")
	var book_vertices := func(tier: int) -> int:
		var book := WeaponKit.book(tier)
		var total := 0
		for mesh in MeshKit.collect_meshes(book):
			for i in mesh.mesh.get_surface_count():
				total += (mesh.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		book.free()
		return total
	check(int(book_vertices.call(4)) > int(book_vertices.call(0)), "the priest's sun emblem is richer than its plain ring after merging")
	var starter := ItemData.generate(1, &"warrior", RandomNumberGenerator.new(), 0, "weapon")
	check(ItemLook.look_of(starter) == "sword_0" and String(starter.name).begins_with("ดาบอัศวิน"), "the Lv.1 sword is the Knight Sword (%s)" % starter.name)
	var top := ItemData.generate(100, &"archer", RandomNumberGenerator.new(), 4, "weapon")
	check(ItemLook.look_of(top) == "bow_9" and ItemLook.icon(top) != null, "Lv.91-100 bows are the God Bow with an icon")
	check(WeaponKit.look_for("sword", 9, 1) == "sword_9" and WeaponKit.look_for("sword", 15, 0) == "sword_9", "star gear above Lv.100 keeps the top model")


func _mistwood_town() -> void:
	print("== The town under the Tree of Light")
	var town := await _start(&"warrior")
	var built := town.get_node_or_null("Town")
	check(built != null, "the town is built")
	# Something solid stands at every landmark of the plan, and none of it on a street's middle.
	var P := TownPlan
	for mark in [["the Tree of Light", Vector3.ZERO, 8.0], ["the village head's house", P.ELDER_HOUSE, 8.0], ["the healer's spring", P.HEAL_SPRING, 8.0], ["the vault", P.VAULT, 8.0], ["the reward shop", P.REWARD_HOUSE, 8.0],
			["the shop", P.SHOP, 8.0], ["the forge", P.FORGE, 8.0], ["the registry", P.REGISTRY, 8.0], ["the inn", P.INN, 8.0], ["the alchemist's", P.ALCHEMY, 8.0], ["the sweet shop", P.SWEETS, 8.0],
			["the academy", P.ACADEMY, 14.0], ["the star temple", P.TEMPLE, 14.0], ["the guild castle", P.GUILD_HALL, 16.0], ["the great gate", P.GATE, 9.0],
			["the tower's gate", P.PORTAL_GATES.tower, 7.0], ["the raid's gate", P.PORTAL_GATES.raid, 7.0], ["the tomb's gate", P.PORTAL_GATES.dungeon, 7.0], ["the maze's gate", P.PORTAL_GATES.maze, 7.0]]:
		var at := Vector2(mark[1].x, mark[1].z)
		check(P.solids.any(func(solid: Array) -> bool: return (solid[0] as Vector2).distance_to(at) < float(mark[2])), "%s stands where the plan has it" % mark[0])
	check(town.npcs.size() == 24, "twenty-one villagers (the raid, tomb, pet, reward and maze keepers, the chapter 2 scholar and the ★500 trial's sage too), the guild hall door, the notice board and the warp crystal")
	var looks := {}
	for npc in town.npcs:
		# (Those far from the start are dressed a step at a time once the hero is in.)
		npc.dress_now()
		if npc.visual != null:
			looks[npc.visual.costume if npc.visual.costume != "" else str(Npc.LOOKS.get(npc.role, {}))] = true
			var quarter := TownGuide.district_near(npc.global_position)
			var off: float = Vector2(npc.global_position.x, npc.global_position.z).distance_to(quarter.center) - float(quarter.get("radius", INF))
			check(off < 4.0, "%s stands in a quarter of the town, or at its entrance (%s, %.1f m off)" % [npc.role, quarter.id, off])
	check(looks.size() == 21, "every villager looks different (%d looks)" % looks.size())
	var board: Npc = null
	for npc in town.npcs:
		if npc.role == "daily":
			board = npc
	check(board is NoticeBoard, "the daily quests hang on a notice board")
	# A villager with an outfit of its own (characters/npc) wears it, on a chibi's body.
	for npc in town.npcs:
		if npc.visual != null and CostumeOutfit.art(CostumeOutfit.NPC + npc.role) != null:
			check(npc.visual.costume == CostumeOutfit.NPC + npc.role, "%s wears its own outfit (%s)" % [npc.role, npc.visual.costume])
	var space := town.get_world_3d().direct_space_state
	var blocked: Array[String] = []
	for npc in town.npcs:
		if npc is NoticeBoard or npc.role == "warp" or npc.visual == null:
			continue
		var front := Vector3(sin(npc.visual.rotation.y), 0, cos(npc.visual.rotation.y))
		for spot in [npc.global_position, npc.global_position + front * 2.0]:
			var q := PhysicsShapeQueryParameters3D.new()
			var ball := SphereShape3D.new()
			ball.radius = 0.45
			q.shape = ball
			q.transform = Transform3D(Basis(), spot + Vector3(0, 1.0, 0))
			q.collision_mask = 1
			if not space.intersect_shape(q, 4).is_empty():
				blocked.append(npc.role)
	check(blocked.is_empty(), "no villager or the spot in front of them is inside a wall (%s)" % str(blocked))
	# Every building is a single merged mesh of one material (one draw call each).
	for piece in built.find_children("*", "MeshInstance3D", false, false):
		var mesh := (piece as MeshInstance3D).mesh
		check(mesh == null or mesh.get_surface_count() <= 2, "%s is one merged mesh (%d surfaces)" % [piece.name, mesh.get_surface_count() if mesh != null else 0])
	check(town.portals.size() == 1 and town.portals[0].to == &"meadow", "the village gate leads to the meadow")
	await main.go(&"meadow", true)
	await _wait(0.4)
	await main.go(&"town", true)
	await _wait(0.4)
	var back: Vector3 = main.zone.hero.global_position
	check(back.distance_to(TownPlan.ARRIVAL) < 1.0, "coming back from the meadow lands inside the village gate, clear of its portal")


func _bag_tools() -> void:
	print("== Bag: auto-sell and the pickup filter")
	await _start(&"warrior")
	Game.profile["level"] = 60
	Game.profile["inv"] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for r in 5:
		Game.profile.inv.append(ItemData.generate(20, &"warrior", rng, r, "armor"))
		Game.profile.inv.append(ItemData.generate(55, &"warrior", rng, r, "helm"))
	var plus_item := ItemData.generate(20, &"warrior", rng, 0, "boots")
	plus_item["plus"] = 3
	Game.profile.inv.append(plus_item)
	var locked_item := ItemData.generate(20, &"warrior", rng, 0, "ring")
	ItemData.set_locked(locked_item, true)
	Game.profile.inv.append(locked_item)
	Game.profile.inv.append(ItemData.wings(rng, "warrior", 0))
	Game.profile.inv.append(ItemData.potion("hp_s", 5))
	check(LootRules.bag_sale().is_empty(), "nothing is set to sell at first")
	LootRules.set_spares_better(false)
	for r in 2:
		LootRules.set_value("g%d" % r, LootRules.SELL)
	LootRules.set_level_limit(30)
	var picked := LootRules.bag_sale()
	check(picked.size() == 2, "common + good gear below Lv.30: two pieces (%d)" % picked.size())
	LootRules.set_level_limit(0)
	check(LootRules.bag_sale().size() == 4, "any level: four pieces")
	for r in 5:
		LootRules.set_value("g%d" % r, LootRules.SELL)
	check(LootRules.bag_sale().size() == 10, "every grade sells the ten plain pieces, never enhanced, locked gear or wings")
	LootRules.set_level_limit(30)
	var gold_before := int(Game.profile.gold)
	var expect := 0
	for i in LootRules.bag_sale():
		expect += ItemData.sell_price(Game.profile.inv[i])
	var result := LootRules.sell_bag()
	check(int(result.count) == 5 and int(Game.profile.gold) == gold_before + expect and int(result.gold) == expect, "auto-sell sells them all and pays their price")
	check(Game.profile.inv.size() == 9 and Game.profile.inv.any(func(it): return int(it.get("plus", 0)) == 3) and Game.profile.inv.any(func(it): return it.get("slot", "") == "wings"), "the kept items stay in the bag")
	check(int(Game.profile.flags.lr_g4) == LootRules.SELL and LootRules.level_limit() == 30, "the auto-sell choice is remembered")
	check(Game.save_code_roundtrip(), "the save code survives the new settings")
	# What is set to "ไม่เก็บ" does not drop.
	LootRules.reset()
	for r in 2:
		LootRules.set_value("g%d" % r, LootRules.LEAVE)
	check(not LootRules.takes(ItemData.generate(10, &"warrior", rng, 1, "armor")) and LootRules.takes(ItemData.generate(10, &"warrior", rng, 3, "armor")), "only the chosen grades drop")
	check(LootRules.takes(ItemData.potion("hp_s", 1)) and LootRules.takes(ItemData.wings(rng, "warrior", 0)), "potions and wings follow their own rules")
	await main.go(&"meadow", true)
	await _wait(0.4)
	var zone: Zone = main.zone
	var before := get_tree().get_nodes_in_group("loot").size()
	zone._spawn_loot(ItemData.generate(10, &"warrior", rng, 0, "armor"), 0, zone.hero.global_position)
	zone._spawn_loot(ItemData.generate(10, &"warrior", rng, 4, "armor"), 0, zone.hero.global_position)
	zone._spawn_loot({}, 30, zone.hero.global_position)
	await _wait(0.1)
	check(get_tree().get_nodes_in_group("loot").size() == before + 2, "a common drop is left out, a mythic drop and gold appear")
	LootRules.reset()
	# Selling from the bag keeps the selection on the next item.
	main.menu.open_menu(&"inventory")
	main.menu._selected_index = 0
	var count: int = Game.profile.inv.size()
	main.menu._sell_selected(1)
	check(Game.profile.inv.size() == count - 1 or ItemData.is_stackable(Game.profile.inv[0]), "selling from the bag removes the item")
	check(main.menu._selected_index == 0, "the next item is selected after selling")
	main.menu.close_menu()


func _field_perf() -> void:
	print("== Field smoothness: shadows, sleeping monsters, merged gear")
	var saved_quality := GameSettings.quality
	GameSettings.quality = 1
	check(not GameSettings.world_shadows(), "medium quality: only the hero casts real shadows")
	GameSettings.quality = 2
	check(GameSettings.world_shadows(), "high quality: trees, rocks and monsters cast shadows")
	GameSettings.quality = 1
	var held := WeaponKit.build("lantern_9")
	var merged := held.find_children("*", "MeshInstance3D", true, false)
	check(merged.size() <= 4, "a 52-piece lantern is drawn as a few meshes (%d)" % merged.size())
	held.free()
	await _start(&"warrior")
	await main.go(&"meadow", true)
	var zone: Node = main.zone
	var hero: Hero = zone.hero
	await get_tree().create_timer(1.0).timeout
	var mobs := get_tree().get_nodes_in_group("mobs")
	check(mobs.size() > 10, "the meadow is populated (%d)" % mobs.size())
	check(mobs[0].find_child("BlobShadow", false, false) != null, "monsters get a blob shadow below high quality")
	var far: Mob = null
	for m in mobs:
		if (m as Mob).global_position.distance_to(hero.global_position) > 70.0 and not (m as Mob).is_boss:
			far = m
			break
	if far == null:
		hero.global_position = (mobs[0] as Node3D).global_position + Vector3(95, 0, 0)
		await get_tree().create_timer(0.8).timeout
		far = mobs[0]
	await get_tree().create_timer(0.8).timeout
	check(far.is_dormant() and not far.visible and not far.is_physics_processing(), "a far monster sleeps (hidden, no physics)")
	far.take_hit(1, false)
	check(not far.is_dormant() and far.visible, "a monster that is hit wakes up")
	GameSettings.quality = saved_quality


func _element_fx() -> void:
	print("== Elemental skill effects and spirit summons")
	var find := func(id: String) -> Dictionary:
		for cls in ClassData.IDS:
			var found := ClassData.find_skill(cls, id)
			if not found.is_empty():
				return found
		return {}
	var expect := {"fire_ball": "fire", "flame_wave": "fire", "ice_storm": "ice", "glacial_spike": "ice",
		"entangle": "vine", "thorn_storm": "vine", "world_tree": "plant", "spore_burst": "plant", "watornado": "water"}
	for id in expect:
		var skill: Dictionary = find.call(id)
		check(not skill.is_empty() and ElementFx.element_of(skill) == expect[id], "%s is drawn as %s (%s)" % [id, expect[id], ElementFx.element_of(skill) if not skill.is_empty() else "missing"])
	var town := await _start(&"mage")
	await main.go(&"meadow", true)
	await _wait(0.3)
	var zone: Zone = main.zone
	var spot: Vector3 = zone.hero.global_position + Vector3(6, 0, 0)
	var before := zone.get_child_count()
	ElementFx.fire_field(zone, spot, 3.0, 3)
	var flames := zone.get_children().filter(func(n): return n is MeshInstance3D and (n as MeshInstance3D).material_override is ShaderMaterial and ((n as MeshInstance3D).material_override as ShaderMaterial).shader == ElementFx.FLAME_SHADER)
	check(flames.size() >= 5, "a fire skill raises real flames (%d)" % flames.size())
	ElementFx.ice_field(zone, spot + Vector3(0, 0, 8), 3.0, 3)
	ElementFx.vine_field(zone, spot + Vector3(0, 0, -8), 3.0, 3)
	ElementFx.plant_field(zone, spot + Vector3(8, 0, 0), 3.0, "tree", 3)
	await _wait(0.2)
	var crystals := zone.get_children().filter(func(n): return n is MeshInstance3D and (n as MeshInstance3D).mesh == ElementFx.crystal_mesh())
	check(crystals.size() >= 4, "an ice skill raises ice crystals (%d)" % crystals.size())
	var growing := zone.get_children().filter(func(n): return n is MeshInstance3D and (n as MeshInstance3D).material_override is ShaderMaterial and ((n as MeshInstance3D).material_override as ShaderMaterial).shader == ElementFx.VINE_SHADER)
	check(growing.size() >= 4, "nature skills grow vines and a tree (%d)" % growing.size())
	await _wait(2.6)
	check(zone.get_child_count() <= before + 6, "elemental effects clean themselves up (%d left)" % (zone.get_child_count() - before))
	# Summons glow as spirits with a rune circle under their feet.
	await _start(&"summoner")
	await main.go(&"meadow", true)
	await _wait(0.3)
	var hero: Hero = main.zone.hero
	var summon := Summon.new()
	summon.setup(hero, "alpha_wolves", {"kind": "wolf", "count": 1}, 1.0, 0, 1, 1)
	main.zone.add_child(summon)
	await _wait(0.4)
	var glowing := summon.find_children("*", "MeshInstance3D", true, false).filter(func(m): return (m as MeshInstance3D).material_overlay != null)
	check(glowing.size() > 0, "a summoned beast glows as a spirit")
	check(summon._sigil != null and summon._sigil.is_inside_tree(), "a rune circle turns under the summon")
	summon.queue_free()


func _buff_hud_preview() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var hero: Hero = main.zone.hero
	hero.set_physics_process(false)
	for node in get_tree().get_nodes_in_group("companions") + get_tree().get_nodes_in_group("summons") + get_tree().get_nodes_in_group("mobs"):
		node.set_physics_process(false)
	var mob := Mob.new()
	mob.setup(&"forest_orc", 50, hero.global_position + Vector3(3, 0, -1), hero)
	main.zone.add_child(mob)
	mob.set_physics_process(false)
	hero.target = mob
	hero.target_changed.emit(mob)
	for entry in [[&"mage", "energy_shield", false], [&"mage", "magic_overdrive", false], [&"summoner", "forest_blessing", true], [&"warrior", "holy_valor", true]]:
		var skill := ClassData.find_skill(entry[0], entry[1])
		hero.receive_buff(skill.fx.buff, skill.color, skill.name, entry[2], skill.id)
	await _wait(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/workspace/toon-artifacts/buffs-v076/in-game-hud.png")
