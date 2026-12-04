extends Node
## Weekly guild league (GuildLeague): a season is Monday 00:00 to Sunday 23:59 Thai; the
## four guilds' scheduled wars the hero does not fight get seeded results from real power
## (the same table on every device) and move the table through the week; the hero's real
## war takes its round's place and adds its points to its guild; at the week's
## turn the castle holder becomes the champion: its members get the crown plate, EXP +10%
## (also on the HUD chip) and the secret shop (champions only, limits a week); the top
## three claim their reward once; the save stays valid through JSON and a disk round trip;
## the guild registrar and the game menu show the table.
##   godot --headless --path . res://tests/integration/guild_league_test.tscn
var failures := 0
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func pin(t: float) -> void:
	WorldPresence.clock_offset = t - WorldPlayers.now()


func _ready() -> void:
	WorldPlayers.clear_bonus()
	WorldEvents.festival_enabled = false
	# A Wednesday 13:00 Thai, three weeks after the world opened.
	var w := GuildLeague.week_of(float(WorldPlayers.START_UNIX) + 21.0 * 86400.0)
	var t := GuildLeague.week_start(w) + 2.0 * 86400.0 + 13.0 * 3600.0
	pin(t)
	_season(w, t)
	_real_war(w, t)
	_rollover(w)
	await _screens(w)
	_save(w)
	print("GUILD LEAGUE: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _hero(g := WorldPlayers.ALPHA) -> void:
	Game.new_profile(&"warrior", "League QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.join_guild(g)


func _season(w: int, t: float) -> void:
	var start := GuildLeague.week_start(w)
	check(WorldEvents.weekday(start) == 1 and WorldEvents.time_of_day(start) == 0, "a season starts on Monday 00:00 Thai")
	check(GuildLeague.week_of(start) == w and GuildLeague.week_of(start - 1.0) == w - 1 and GuildLeague.week_of(GuildLeague.week_end(w) - 1.0) == w, "Sunday 23:59 is still the same season")
	var wars := GuildLeague.sim_wars(w)
	check(wars.size() == GuildLeague.schedule(w).size() and wars.size() >= 7 * GuildLeague.SLOTS.size(), "three rounds a day (and any extra round), one war of every guild a round (%d)" % wars.size())
	var copy: Array = wars.duplicate(true)
	GuildLeague._sim_cache.clear()
	GuildLeague._power_cache.clear()
	check(GuildLeague.sim_wars(w) == copy, "the AI season comes from the week alone (same on every device)")
	check(GuildLeague.sim_wars(w + 1) != copy, "the next week plays out differently")
	var played := {}
	var inside := true
	for e in wars:
		inside = inside and float(e.at) >= start and float(e.at) < GuildLeague.week_end(w)
		for g in e.g:
			played[int(g)] = int(played.get(int(g), 0)) + 1
	check(inside, "every AI round is inside its season")
	check(played.size() == GuildLeague.ids().size() and played.values().all(func(n): return int(n) == wars.size()), "every league guild plays every round (%s)" % [played])
	var zero := GuildLeague.table(w, [], start)
	var mid := GuildLeague.table(w, [], t)
	check(GuildLeague.table(w, []) == mid, "on Wednesday the table has the rounds over by then only")
	# The week over: every round counts.
	pin(GuildLeague.week_end(w) + 60.0)
	var final := GuildLeague.table(w, [])
	check(int(zero[0].points) == 0, "the table starts the week at zero")
	check(int(mid[0].points) > 0 and int(final[0].points) > int(mid[0].points), "the table moves through the week without the player")
	var wins := 0
	for r in final:
		wins += int(r.wins)
	check(wins == wars.size() and final.size() == 4, "one first place a round, the four guilds only")
	check(int(final[0].rank) == 1 and int(final[0].points) >= int(final[1].points), "ranked best first")
	var champ := GuildLeague.champion_of(w, [])
	var last := GuildLeague.prev_slot(int(GuildLeague.week_end(w)))
	check(champ == GuildLeague.holder_after(last) and champ > 0, "the champion holds the castle when the season ends")
	check(GuildLeague.holder(w, [], start) == GuildLeague.holder_after(GuildLeague.prev_slot(int(start))), "before the week's first round the castle is with whoever held it at the end of last week")
	check(GuildLeague.start_holder(GuildLeague.next_slot(start)) == GuildLeague.champion_of(w - 1, []) or GuildLeague.holder_after(GuildLeague.prev_slot(int(start))) == 0, "last week's champion holds the castle as this week begins")
	pin(t)


func _real_war(w: int, t: float) -> void:
	_hero()
	# The hero fought today's 12:00 round (over by 13:00): its result takes that round's place.
	var at := GuildLeague.slot_start(WorldEvents.day_of(t), 0)
	var own := GuildLeague.start_holder(at)
	var sim := GuildLeague.sim_round(at, own)
	var before := GuildLeague.table(w, GuildLeague.real_wars(w), t)
	GuildLeague.current_match = {"guilds": [1, 2, 3, 4], "at": at, "owner": own}
	var result := Game.guildwar_finish(true, 30, 12, 4, 1, "Alpha", "Neverdie / Titan / 3DLnw")
	var pts := GuildLeague.war_finished(result, true, [2, 0, 0, 0], 0, [30, 12, 5, 8])
	var expected := 40 + 2 * GuildLeague.CAPTURE + GuildLeague.HOLD + 30 / GuildLeague.KILLS_PER_POINT
	check(pts == expected and int(result.league) == expected, "a real round won with two captures and the castle: %d points (%d)" % [expected, pts])
	check(GuildLeague.real_wars(w).size() == 1, "the round is kept in the season's record")
	# The winner holding the castle: 10,000,000 gold, 20 pink and 20 chaos jewels; a win on
	# points with no castle held: 10 pink and no chaos.
	var pk := Game.jewel_count("pink")
	var ch := Game.jewel_count("chaos")
	var paid := Game.guildwar_finish(true, 3, 1, 0, 0, "Alpha", "Neverdie", [], true)
	check(int(paid.gold) == 10000000 and Game.jewel_count("pink") == pk + 20 and Game.jewel_count("chaos") == ch + 20, "a castle-holding win pays 10,000,000 gold, 20 pink and 20 chaos jewels (%s)" % [paid.jewels])
	pk = Game.jewel_count("pink")
	ch = Game.jewel_count("chaos")
	paid = Game.guildwar_finish(true, 3, 1, 0, 0, "Alpha", "Neverdie")
	check(Game.jewel_count("pink") == pk + 10 and Game.jewel_count("chaos") == ch, "a win with no castle pays 10 pink and no chaos (%s)" % [paid.jewels])
	var after := GuildLeague.table(w, GuildLeague.real_wars(w), t)
	var gain := func(g: int) -> int:
		var a := 0
		var b := 0
		for r in before:
			if int(r.g) == g:
				b = int(r.points)
		for r in after:
			if int(r.g) == g:
				a = int(r.points)
		return a - b
	check(gain.call(WorldPlayers.ALPHA) == expected - GuildLeague.side_points(sim, WorldPlayers.ALPHA), "the hero's guild earns the points in place of the seeded result")
	# Neverdie: 12 falls -> 2 points, 2nd place.
	check(gain.call(WorldPlayers.NEVERDIE) == 25 + 12 / GuildLeague.KILLS_PER_POINT - GuildLeague.side_points(sim, WorldPlayers.NEVERDIE), "the others earn their placement points")
	check(GuildLeague.holder(w, GuildLeague.real_wars(w), float(at) + GuildWarData.DURATION + 1.0) == WorldPlayers.ALPHA, "holding the castle at the bell makes the guild the holder")
	check(GuildLeague.start_holder(GuildLeague.next_slot(float(at))) == WorldPlayers.ALPHA, "and it holds the castle as the next round begins")
	check(GuildLeague.current_match.is_empty(), "the league war is recorded once")
	check(GuildLeague.war_finished({"won": true}, true, [1, 0], 0, [9, 3]) == 0 and GuildLeague.real_wars(w).size() == 1, "a guild war that is no league war (none being fought) earns nothing")
	# A war with no guild (hired line-ups) is not a league war.
	var hired := {"won": true}
	check(GuildLeague.war_finished(hired, false, [1, 0], 0, [9, 3]) == 0 and GuildLeague.real_wars(w).size() == 1, "a hired war earns no league points")
	# A war outside any guild is not recorded either.
	_hero(0)
	check(GuildLeague.record_round([0, 1], [1, 0], [5, 1], 0) == 0, "no guild, no league points")


func _rollover(w: int) -> void:
	_hero()
	# Sunday 23:30, after the last AI war: Alpha takes and holds the castle; plus a strong
	# week so Alpha also tops the table.
	var late := GuildLeague.week_end(w) - 1800.0
	pin(late)
	# Alpha fights every round of the week and wins big (holding the castle in the last).
	for m in GuildLeague.schedule(w):
		GuildLeague.record_round([1, 2, 3, 4], [5, 0, 0, 0], [100, 10, 10, 10], 0, float(m.at), GuildLeague.start_holder(int(m.at)))
	# Before the season ends the crown is still last season's (its seeded Castle King, which
	# since the world's reset may well be Alpha itself): this season's results crown nobody yet.
	var prev_champ := GuildLeague.champion_of(w - 1, GuildLeague.real_wars(w - 1))
	check(prev_champ > 0 and GuildLeague.champion_now() == prev_champ and GuildLeague.hero_champion() == (prev_champ == WorldPlayers.ALPHA), "no crown before the season ends (still season %d's: %s)" % [w - 1, GuildLeague.name_of(prev_champ)])
	# Monday 10:00 of the next season.
	var t := GuildLeague.week_start(w + 1) + 10.0 * 3600.0
	pin(t)
	var d := GuildLeague.data()
	check(int(d.week) == w + 1 and (d.wars as Array).is_empty() and (d.prev_wars as Array).size() == GuildLeague.schedule(w).size() and int(d.prev_week) == w, "the week turns: last season's wars move aside")
	check(GuildLeague.champion_now() == WorldPlayers.ALPHA and GuildLeague.hero_champion(), "the guild holding the castle at the end is the champion")
	check(GuildLeague.crowned(WorldPlayers.ALPHA) and not GuildLeague.crowned(WorldPlayers.NEVERDIE), "the champion's members (world players too) wear the crown plate")
	check(absf(GuildLeague.exp_mult() - 1.1) < 0.0001, "the champion earns EXP +10%")
	check(GuildLeague.chip_text().contains("EXP +10%"), "the HUD event chip shows the bonus (%s)" % GuildLeague.chip_text())
	Game.profile.level = 50
	Game.profile.exp = 0
	WorldPresence.clock_offset += 0.0
	Game.add_exp(1000)
	check(int(Game.profile.exp) == 1100, "add_exp pays 1,100 for 1,000 (%d)" % int(Game.profile.exp))
	Game.profile.level = 100
	# Announced once.
	check(GuildLeague.tick(), "the week's end is announced")
	check(not GuildLeague.tick(), "only once")
	# The top-three reward, once.
	var reward := GuildLeague.claimable()
	check(int(reward.get("rank", 0)) == 1, "Alpha topped last season (%s)" % str(reward))
	var gold := int(Game.profile.gold)
	var pink := Game.jewel_count("pink")
	check(GuildLeague.claim() == "ok", "the reward is claimed")
	check(int(Game.profile.gold) == gold + int(GuildLeague.REWARDS[1].gold) and Game.jewel_count("pink") == pink + int(GuildLeague.REWARDS[1].jewels.pink), "it pays the gold and jewels")
	check(GuildLeague.claim() != "ok" and GuildLeague.claimable().is_empty(), "only once")
	# The secret shop.
	Game.profile.gold = 200000000
	var cores := Game.jewel_count("set_core")
	check(GuildLeague.shop_buy("set_core") == "ok" and GuildLeague.shop_buy("set_core") == "ok", "the champion buys set cores")
	check(Game.jewel_count("set_core") == cores + 2, "they arrive (%d)" % Game.jewel_count("set_core"))
	check(GuildLeague.shop_buy("set_core") != "ok", "up to the week's limit")
	check(GuildLeague.shop_buy("crown") == "ok" and bool(Game.profile.ach.get("t_castle_king", false)), "the crown is the title ราชันปราสาท")
	check(GuildLeague.shop_buy("crown") != "ok", "the crown is bought once")
	check(Game.set_title(Achievements.index_of("t_castle_king")) and Achievements.title_of(Game.profile) == "ราชันปราสาท", "the title can be worn")
	# Not for anyone else.
	Game.join_guild(WorldPlayers.NEVERDIE)
	check(not GuildLeague.hero_champion() and GuildLeague.exp_mult() == 1.0, "the rival's members get no bonus")
	check(GuildLeague.shop_buy("chaos10") != "ok" and GuildLeague.shop_problem(GuildLeague.shop_entry("chaos10")) != "", "the secret shop is for the champion only")
	check(GuildLeague.chip_text() == "", "no chip line for the rival")
	Game.join_guild(WorldPlayers.ALPHA)
	# The week after next: the shop counts start over, the crown passes on.
	pin(GuildLeague.week_start(w + 2) + 3600.0)
	check(GuildLeague.shop_bought("set_core") == 0, "the shop's limits reset with the season")
	check((GuildLeague.data().prev_wars as Array).is_empty(), "the old record is not carried two seasons")
	pin(t)


func _screens(w: int) -> void:
	# Back in the season Alpha won (the record of week w is lost; rebuild one).
	_hero()
	var late := GuildLeague.week_end(w) - 1800.0
	pin(late)
	var last := GuildLeague.slot_start(WorldEvents.day_of(late), 2)
	GuildLeague.record_war(WorldPlayers.ALPHA, GuildLeague.opponent(WorldPlayers.ALPHA, last), true, 5, 0, 0, 100, 5, last)
	pin(GuildLeague.week_start(w + 1) + 10.0 * 3600.0)
	check(GuildLeague.hero_champion(), "champion again for the screens")
	var screen := GuildScreen.new()
	add_child(screen)
	screen.open_league()
	await get_tree().process_frame
	var table := screen.find_child("LeagueTable", true, false) as GridContainer
	check(table != null and table.get_child_count() == 6 * 5, "the registrar shows the league table (4 guilds)")
	check(screen.find_child("LeagueBuy_set_core", true, false) != null, "the champion sees the secret shop")
	check(screen.find_child("LeagueClaim", true, false) != null, "and the reward to claim")
	var champ_label := screen.find_child("LeagueChampion", true, false) as Label
	check(champ_label != null and champ_label.text.contains("Alpha"), "last week's champion is named")
	screen.close_screen()
	Game.join_guild(WorldPlayers.NEVERDIE)
	screen.open_league()
	await get_tree().process_frame
	check(screen.find_child("LeagueTable", true, false) != null and screen.find_child("LeagueBuy_set_core", true, false) == null, "no secret shop for others")
	screen.close_screen()
	screen.queue_free()
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"league")
	await get_tree().process_frame
	check(menu.find_child("LeagueTable", true, false) != null, "the game menu has the league tab")
	menu.close_menu()
	menu.queue_free()
	get_tree().paused = false
	var font := ThemeDB.get_project_theme().default_font if ThemeDB.get_project_theme() != null else null
	check(font == null or font.has_char(GuildLeague.CROWN.unicode_at(0)), "the crown glyph is in the game font")
	await get_tree().process_frame


func _save(w: int) -> void:
	_hero()
	pin(GuildLeague.week_end(w) - 1800.0)
	var last := GuildLeague.slot_start(WorldEvents.day_of(GuildLeague.week_end(w) - 1800.0), 2)
	GuildLeague.record_war(WorldPlayers.ALPHA, GuildLeague.opponent(WorldPlayers.ALPHA, last), true, 5, 0, 0, 100, 5, last)
	pin(GuildLeague.week_start(w + 1) + 3600.0)
	Game.profile.gold = 100000000
	GuildLeague.claim()
	GuildLeague.shop_buy("pink20")
	GuildLeague.tick()
	check(Game._valid_profile(Game.profile.duplicate(true)), "a save with a league record is valid")
	var json: Variant = JSON.parse_string(JSON.stringify(Game.profile))
	check(json is Dictionary and Game._valid_profile(json), "the JSON form is valid")
	var repaired := Game._repair(json)
	check(Game._valid_profile(repaired) and repaired.league.week is int and (repaired.league.prev_wars[0] as Dictionary).at is int, "it survives the JSON round trip as ints")
	var bad: Dictionary = Game.profile.duplicate(true)
	bad.league.prev_wars.append({"at": "x"})
	check(not Game._valid_profile(bad), "a broken war record is refused")
	var bad2: Dictionary = Game.profile.duplicate(true)
	bad2.league["junk"] = 1
	check(not Game._valid_profile(bad2), "unknown league keys are refused")
	var old: Dictionary = Game.profile.duplicate(true)
	old.erase("league")
	check(Game._valid_profile(old), "an old save without a league is valid")
	check(Game.save(), "the game saves")
	var claimed := int(Game.profile.league.claimed)
	check(Game.load_game(), "and loads")
	check(Game.profile.has("league") and int(Game.profile.league.claimed) == claimed and GuildLeague.claim() != "ok", "the claim is remembered after loading")
	check(GuildLeague.shop_bought("pink20") == 1, "the shop count is remembered after loading")
