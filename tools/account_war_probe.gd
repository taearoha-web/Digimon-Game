extends Node
## Owner tool used by .github/workflows/inspect-account.yml (its optional war_slot input, read-only): every character of
## a fetched account bundle is written to its own save slot, as the account really is, and a
## real league round of the four guilds is fought (GuildWarData.roll_guild_war: each guild's
## real strongest members, the account's own characters among its guild as "your character ·
## AI", the same faithful rules as the hero's: Rival.faithful_on). The one played is an extra
## character outside the account that leaves the field once the war starts, so every one of
## the account's characters fights. Prints the watched character's sheet (power and stats),
## then per war: its damage, healing, falls dealt and taken, casts by skill, and how it
## ranks among every fighter. Nothing is written anywhere but this run's own user://.
##   godot --headless --audio-driver Dummy --fixed-fps 15 --path . res://tools/account_war_probe.tscn -- --in bundle.json --watch 4 [--seeds 1,2,3] [--seconds 1200]

const PLAYED_SLOT := Game.SLOT_COUNT


func _arg(name: String, fallback: String) -> String:
	var args := OS.get_cmdline_user_args()
	var at := args.find("--" + name)
	return args[at + 1] if at >= 0 and at + 1 < args.size() else fallback


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	WorldPlayers.clear_bonus()
	WorldEvents.festival_enabled = false
	Rival.faithful_on = true
	var bundle: Variant = JSON.parse_string(FileAccess.get_file_as_string(_arg("in", "")))
	if not bundle is Dictionary or not bundle.get("slots") is Dictionary:
		printerr("WAR: no slots in the bundle")
		get_tree().quit(1)
		return
	var watch := int(_arg("watch", "1"))
	var watched_guild := -1
	for key in bundle.slots:
		var raw: Variant = bundle.slots[key]
		if not raw is Dictionary or int(key) < 1 or int(key) >= PLAYED_SLOT:
			continue
		Game._write_profile(Game._repair((raw as Dictionary).duplicate(true)), int(key))
		if int(key) == watch:
			watched_guild = int(((raw as Dictionary).get("flags", {}) as Dictionary).get(Game.GUILD_FLAG, -1))
	if watched_guild <= 0:
		printerr("WAR: slot %d is in no guild" % watch)
		get_tree().quit(1)
		return
	# The one played: outside the account's characters, in the watched one's guild.
	Game.slot = PLAYED_SLOT
	Game.new_profile(&"warrior", "Watcher")
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.join_guild(watched_guild)
	Game.save()
	Game.set_guild_leader(watched_guild, WorldPlayers.guild_leader(watched_guild, WorldPresence.clock()))
	var seeds := _arg("seeds", "1,2,3").split(",")
	for s in seeds:
		seed(int(s))
		await _war(watch, watched_guild, int(s), float(_arg("seconds", "1500")))
	get_tree().quit(0)


func _war(watch: int, g: int, war_seed: int, seconds: float) -> void:
	var others: Array = []
	for other in [WorldPlayers.ALPHA, WorldPlayers.NEVERDIE, WorldPlayers.TITAN, WorldPlayers.LNW]:
		if int(other) != g:
			others.append(int(other))
	Game.current_zone = &"guildwar"
	Game.guildwar_resuming = false
	# Today's first round, the world clock set to its start: the war runs its whole length
	# (time_left counts from the round's start, as a player who came on time).
	WorldPresence.clock_offset = 0.0
	var at := GuildLeague.slot_start(WorldEvents.day_of(WorldPresence.clock()), 0)
	WorldPresence.clock_offset = float(at) + 2.0 - WorldPresence.clock()
	Game.guildwar_league = {"guilds": [g] + others, "at": at}
	Game.profile.hp = Game.stats_now().max_hp
	var zone := Zone.new()
	zone.zone_id = &"guildwar"
	zone.layout_seed = 70 + war_seed
	add_child(zone)
	var m: GuildWarMatch = zone.gw_match
	if m == null:
		print("WAR no match")
		return
	var me: GuildFighter = null
	for f in m.all_fighters():
		if f.alt_slot == watch:
			me = f
	if me == null:
		print("WAR seed %d: slot %d is not on the field (not among its guild's strongest)" % [war_seed, watch])
		zone.queue_free()
		return
	if war_seed == 1:
		_sheet(me)
	m._timer = 0.05
	while m.state != "fight":
		await get_tree().physics_frame
	GuildWarMatch._leave_war(zone.hero)
	Engine.time_scale = 4.0
	var kills := {}
	var falls := {}
	for f in m.all_fighters():
		f.fell.connect(func(victim: GuildFighter, killer: Node) -> void:
			falls[victim] = int(falls.get(victim, 0)) + 1
			if killer is GuildFighter:
				kills[killer] = int(kills.get(killer, 0)) + 1)
	var clock := 0.0
	var down := 0.0
	while clock < seconds and m.state == "fight":
		await get_tree().physics_frame
		var dt := get_physics_process_delta_time()
		clock += dt
		if me.is_dead():
			down += dt
	Engine.time_scale = 1.0
	var all: Array = m.all_fighters().duplicate()
	var rank := func(key: String) -> int:
		var sorted := all.duplicate()
		sorted.sort_custom(func(a, b): return float(a.get(key)) > float(b.get(key)))
		return sorted.find(me) + 1
	var order: Array = m.placement()
	var places := PackedStringArray()
	for t in order:
		places.append(m.team_name(int(t)))
	print("WAR seed %d | %.0f s of war | places %s | castle %s" % [war_seed, clock, " > ".join(places), m.team_name(m.castle_owner) if m.castle_owner >= 0 else "-"])
	print("WAR %s | power %.0f (rank %d of %d) | damage %d (%.0f/s, rank %d) | healed %d (%.0f/s, rank %d) | kills %d deaths %d | down %d%% of the war" % [
		me.shown_name(), me.power, rank.call("power"), all.size(), me.dealt, float(me.dealt) / maxf(clock, 1.0), rank.call("dealt"),
		me.healed, float(me.healed) / maxf(clock, 1.0), rank.call("healed"), int(kills.get(me, 0)), int(falls.get(me, 0)), int(round(100.0 * down / maxf(clock, 1.0)))])
	print("WAR casts %s" % JSON.stringify(me.casts))
	var by_heal := all.duplicate()
	by_heal.sort_custom(func(a, b): return a.healed > b.healed)
	for i in mini(5, by_heal.size()):
		var f: GuildFighter = by_heal[i]
		print("WAR  heal#%d %-24s %-9s %s power %7.0f healed %8d dealt %8d kills %d deaths %d" % [i + 1, f.shown_name().left(24), String(f.member["class"]), m.team_name(f.team), f.power, f.healed, f.dealt, int(kills.get(f, 0)), int(falls.get(f, 0))])
	var by_dealt := all.duplicate()
	by_dealt.sort_custom(func(a, b): return a.dealt > b.dealt)
	for i in mini(5, by_dealt.size()):
		var f: GuildFighter = by_dealt[i]
		print("WAR  dmg#%d %-24s %-9s %s power %7.0f dealt %8d kills %d deaths %d" % [i + 1, f.shown_name().left(24), String(f.member["class"]), m.team_name(f.team), f.power, f.dealt, int(kills.get(f, 0)), int(falls.get(f, 0))])
	zone.queue_free()
	for i in 3:
		await get_tree().process_frame
	Game.guildwar_clear_checkpoint()


## The watched character's sheet: its save's (HeroStats.compute, the game's own numbers) and
## the war fighter built from it.
func _sheet(me: GuildFighter) -> void:
	var st := HeroStats.compute(me._profile)
	print("SHEET %s | %s Lv.%d ★%d | power %.0f | atk %.0f matk %.0f | hp %d mp %d | def %.0f | crit %.1f%% crit dmg x%.2f | haste %.1f%% | cdr %.1f%% | dodge %.1f%%" % [
		me.shown_name(), String(me.member["class"]), int(me._profile.level), int((me._profile.get("paragon", {}) as Dictionary).get("level", 0)),
		GuildWarData.power_of(st), float(st.atk), float(st.get("matk", 0)), int(st.max_hp), int(st.max_mp), float(st.def),
		100.0 * float(st.crit), HeroStats.CRIT_DAMAGE + float(st.crit_dmg), 100.0 * float(st.haste), 100.0 * float(st.cdr), 100.0 * float(st.dodge)])
	print("SHEET in the war: hp %d atk %.0f def %.0f faithful %s wings %s" % [me.max_hp, float(me.rstats.atk), float(me.stats.def), me.faithful, me.has_wings()])
	var tier := 1 + int(me._profile.adv)
	for skill in me.class_data.skills:
		if not ClassData.knows(skill, me.level, tier, me._stars()):
			continue
		var ok := ClassData.ai_allows(skill, me._buff_kit) and (me.has_wings() or not bool(skill.get("requires_wings", false)))
		print("SHEET  skill %-24s %-7s x%.2f cd %.1f%s" % [skill.id, skill.shape, SkillRank.power(me.skill_rank(skill)), me.skill_cd(skill), "" if ok else "  (not cast in the war)"])
