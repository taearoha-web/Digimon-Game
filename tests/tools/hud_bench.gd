extends Node
## What one HUD refresh and its parts cost (microseconds, median of 300), an endgame hero.
## `save`: only the autosave.
func _ready() -> void:
	GameSettings.load_settings()
	Game.set_process(false)
	Game.new_profile(&"mage", "Bench")
	var p := Game.profile
	p.level = 100
	p.adv = 4
	Game.paragon().level = 300
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for slot in ItemData.SLOTS:
		p.equip[slot] = StarProgression.item(&"mage", 200, slot, rng)
	p.attrs = {"str": 0, "int": 250, "dex": 40, "vit": 60}
	for s in ClassData.pool(&"mage"):
		p.skills[String(s.id)] = 5
		if SkillBook.is_book(s):
			Game.books()[String(s.id)] = 1
	# A long-played save: a full bag.
	for k in 97:
		for bag in ["inv"]:
			var piece := StarProgression.item(ClassData.IDS[k % ClassData.IDS.size()], StarProgression.TIERS[k % 4], ["weapon", "armor", "helm", "boots", "ring", "amulet"][k % 6], rng)
			if not piece.is_empty() and p.get(bag) is Array:
				(p[bag] as Array).append(piece)
	p["bag_slots"] = Game.MAX_BAG
	Game.fill_loadout()
	Game.current_zone = &"meadow"
	var zone := Zone.new()
	zone.zone_id = &"meadow"
	add_child(zone)
	var hud := HUD.new()
	add_child(hud)
	hud.bind(zone) if hud.has_method("bind") else hud.set("zone", zone)
	hud.hero = zone.hero
	hud.zone = zone
	await get_tree().create_timer(1.0).timeout
	var skill: Dictionary = Game.loadout_skills()[0]
	for t in [["class_data", func(): Game.class_data()], ["loadout_skills", func(): Game.loadout_skills()], ["mp_cost", func(): zone.hero.mp_cost(skill)],
			["cooldown_ratio", func(): zone.hero.cooldown_ratio(skill)], ["_update_skills", func(): hud._update_skills()], ["_refresh", func(): hud._refresh()], ["_update_timers", func(): hud._update_timers(0.05)],
			["_place_left", func(): hud._place_left_column()], ["_fit_chat", func(): hud._fit_chat()], ["mobs near", func(): zone.hero.nearest_mob(12.0)], ["paragon", func(): Game.paragon()], ["save", func(): Game.save()], ["event_box", func(): hud._update_event_box(WorldPresence.clock())]]:
		if "save" in OS.get_cmdline_user_args():
			break
		var a: PackedInt32Array = []
		for i in 300 if t[0] != "save" else 20:
			var t0 := Time.get_ticks_usec()
			t[1].call()
			a.append(Time.get_ticks_usec() - t0)
		a.sort()
		print("BENCH %-16s med %d us  p95 %d" % [t[0], a[a.size() / 2], a[int(a.size() * 0.95)]])
	if not "save" in OS.get_cmdline_user_args():
		_rivals()
	# (A profile the save check refuses costs the error's own work: not what is measured.)
	Game.save()
	var written: Variant = JSON.parse_string(FileAccess.get_file_as_string(Game.save_path(Game.slot)))
	print("BENCH the save is valid: %s %s, %d in the bag" % [Game._valid_profile(written), Game.profile_problems(written).slice(0, 5), (p.inv as Array).size()])
	# The autosave as Game._process makes it, and the frames after it (base: one frame).
	var steps := [[], [], []]
	for i in 20:
		Game.mark_dirty()
		var t0 := Time.get_ticks_usec()
		if Game.has_method("_check_written"):
			Game.callv("save", [true])
			steps[0].append(Time.get_ticks_usec() - t0)
			for k in [1, 2]:
				t0 = Time.get_ticks_usec()
				if String(Game.get("_check_text")) != "":
					Game.call("_check_written")
				steps[k].append(Time.get_ticks_usec() - t0)
		else:
			Game.save()
			steps[0].append(Time.get_ticks_usec() - t0)
	for k in 3:
		(steps[k] as Array).sort()
	print("BENCH autosave frames med %s us  worst %s, file %d bytes" % [steps.map(func(a): return a[a.size() / 2] if not a.is_empty() else 0), steps.map(func(a): return a[-1] if not a.is_empty() else 0), FileAccess.get_file_as_bytes(Game.save_path(Game.slot)).size()])
	get_tree().quit()


func _rivals() -> void:
	# Who a guild may meet next (GuildLeague.rivals_of, asked by the chat): all guilds, a day new to it.
	var asks := []
	for d in 9:
		var at := int(WorldPlayers.START_UNIX) + 20 * 86400 + d * 3600
		var t0 := Time.get_ticks_usec()
		for g in GuildLeague.ids():
			GuildLeague.rivals_of(g, at)
		asks.append((Time.get_ticks_usec() - t0) / GuildLeague.ids().size())
	print("BENCH rivals_of one guild: first %d us, then mean %d us" % [asks[0], asks.slice(1).reduce(func(x, y): return x + y) / (asks.size() - 1)])
