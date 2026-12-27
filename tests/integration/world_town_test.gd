extends Node
## The world is never empty: at any moment of the day (every 10 real minutes over two real
## weeks after the opening, and again a month on) at least MIN_TOWN stall keepers are in
## the village and enough are online; the players with a play schedule are never in the
## village while online (they level in a field, or play the endgame), only stall keepers
## stand there (doing "stall") but for the scheduled players' short errands (a quest, the
## forge, new skills: doing "errand"); the world's clock runs WorldPlayers.SPEED times
## faster than real time; everyone starts at Lv.1 at the opening, newcomers
## arrive on their day; the guild war fields each guild's strongest GUILD_SIDE at Lv.100.
##   godot --headless --path . res://tests/integration/world_town_test.tscn
## Stall keepers in the village at every moment (the village has TownPlan.STALLS stalls).
const MIN_TOWN := 8
const MIN_ONLINE := 11

var failures := 0
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	WorldPlayers.clear_bonus()
	var started := Time.get_ticks_msec()
	_clock()
	for from_day in [0.0, 30.0]:
		_busy(from_day, 14.0)
	# (The levels are checked at the plain designed pace: the New Year festival's EXP x3 runs
	# from the opening's first minute, WorldEvents.FESTIVAL3_START, and is left out.)
	WorldEvents.festival_enabled = false
	_veterans()
	WorldEvents.festival_enabled = true
	_errands()
	_newcomers()
	_guild_war()
	print("WORLD TOWN: %s | %d checks, %d failures (%d ms)" % ["PASS" if failures == 0 else "FAIL", checks, failures, Time.get_ticks_msec() - started])
	get_tree().quit(0 if failures == 0 else 1)


func _clock() -> void:
	var start := float(WorldPlayers.START_UNIX)
	check(is_equal_approx(WorldPlayers.world_time(start + 3600.0), start + 3600.0 * WorldPlayers.SPEED), "an hour of real time is SPEED hours on the world's clock")
	check(is_equal_approx(WorldPlayers.real_time(WorldPlayers.world_time(start + 12345.0)), start + 12345.0), "world and real time convert both ways")
	# The pace of levelling is a real player's: hours played a real week stay sensible. Every
	# scheduled player is hardcore (about 13 hours a day, resting the rest), a stall keeper
	# keeps its stall round the clock.
	for i in WorldPlayers.size():
		var week := WorldPlayers.played_minutes(i, start + 28.0 * 86400.0) / 60.0 / 4.0
		var e := WorldPlayers.entry(i)
		var top := 170.0 if WorldPlayers.in_town_style(i) else 110.0
		var least := 0.0 if e.has("join") else (4.0 if WorldPlayers.in_town_style(i) else 60.0)
		check(week >= least and week < top, "%s (%s): plays %.0f real hours a week" % [e.name, e.style, week])


func _busy(from_day: float, days: float) -> void:
	var start := float(WorldPlayers.START_UNIX) + from_day * 86400.0
	var low_town := 999
	var low_online := 999
	var low_at := 0.0
	var sum_town := 0.0
	var samples := 0
	var scheduled_in_town := 0
	var t := start
	while t < start + days * 86400.0:
		var town := 0
		var online := 0
		for i in WorldPlayers.size():
			var sess := WorldPlayers.session_at(i, t)
			if sess.is_empty():
				continue
			online += 1
			var in_town := WorldPlayers.town_time(i, float(sess[0]), float(sess[1]), t)
			if in_town:
				town += 1
			if in_town != WorldPlayers.in_town_style(i):
				scheduled_in_town += 1
		if town < low_town:
			low_town = town
			low_at = t
		low_online = mini(low_online, online)
		sum_town += town
		samples += 1
		t += 600.0
	var hour := fposmod((WorldPlayers.world_time(low_at) + WorldPlayers.TZ) / 3600.0, 24.0)
	print("day %d+: village at least %d (world %.1f h), on average %.1f; online at least %d" % [int(from_day), low_town, hour, sum_town / samples, low_online])
	check(low_town >= MIN_TOWN, "day %d+: at least %d stall keepers in the village at every moment (%d)" % [int(from_day), MIN_TOWN, low_town])
	check(low_online >= MIN_ONLINE, "day %d+: at least %d players online at every moment (%d)" % [int(from_day), MIN_ONLINE, low_online])
	check(scheduled_in_town == 0, "day %d+: no player with a play schedule spends its session in the village (%d moments)" % [int(from_day), scheduled_in_town])
	# Where everyone is, every two real hours: online scheduled players are out in a field
	# (or the endgame), and whoever is in the village keeps a stall (a scheduled player only
	# in the endgame: ★300 JobData.GOD_STARS with the divine set, endgame_plan's "stall").
	var wrong: Array[String] = []
	var stalls_full := 0
	t = start
	while t < start + days * 86400.0:
		var keepers := 0
		for i in WorldPlayers.size():
			var s := WorldPlayers.state(i, t)
			if not bool(s.online):
				continue
			var in_town := String(s.place) == "town"
			if in_town != (String(s.doing) in ["stall", "errand"]):
				wrong.append("%s %s/%s" % [s.name, s.place, s.doing])
			if not WorldPlayers.in_town_style(i) and String(s.doing) == "stall" and not (bool(s.divine) and int(s.stars) >= JobData.GOD_STARS):
				wrong.append("%s (%s) keeps a stall" % [s.name, s.style])
			# (A stall keeper leaves its stall only for its forge trips to the blacksmith,
			# WorldGear.forge_window: its enhancing is done there.)
			# (Nor for its guild's war: called to the commander 10 minutes before a league
			# round it is in the line-up of, then in the war, WorldPlayers.war_duty.)
			var on_duty := WorldPlayers.war_duty(i, t) != ""
			if WorldPlayers.in_town_style(i) and String(s.doing) != "stall" and not on_duty and not (String(s.doing) == "errand" and String(s.errand) == "enhance"):
				wrong.append("%s (stall keeper) away from its stall" % s.name)
			keepers += 1 if String(s.doing) == "stall" else 0
		stalls_full += 1 if keepers >= TownPlan.STALLS.size() else 0
		t += 7200.0
	check(wrong.is_empty(), "day %d+: only stall keepers and errand runners are in the village, scheduled players level (%s)" % [int(from_day), wrong.slice(0, 6)])
	print("day %d+: the village's %d stalls full at %d of %d checks" % [int(from_day), TownPlan.STALLS.size(), stalls_full, int(days * 12.0)])


func _veterans() -> void:
	var start := float(WorldPlayers.START_UNIX)
	# A fresh opening: nobody brings a head start, everyone begins at Lv.1.
	var ahead: Array[String] = []
	for i in WorldPlayers.size():
		if WorldPlayers.head_work(i) != 0.0 or int(WorldPlayers.state(i, start + 60.0).level) > 5:
			ahead.append("%s Lv.%d" % [WorldPlayers.entry(i).name, int(WorldPlayers.state(i, start + 60.0).level)])
	check(ahead.is_empty(), "when the world opens everyone starts at Lv.1 (%s)" % [ahead])
	# The endgame: a player gathers the divine set from ★200 and enhances it as it plays
	# on to ★300; from ★300 it spends sessions on boss hunts, helping in the star fields
	# and keeping a stall. The first hardcore player to complete the divine set, from the
	# day it does.
	var who := -1
	var t0 := start
	for d in range(3, 120):
		t0 = start + float(d) * 86400.0
		for i in WorldPlayers.size():
			if String(WorldPlayers.entry(i).style) == "hardcore" and bool(WorldPlayers.state(i, t0).divine):
				who = i
				break
		if who >= 0:
			break
	check(who >= 0, "a hardcore player completes the divine set")
	if who < 0:
		return
	# Its forging goes on (WorldGear): the pieces' + and the tiers made from them (the divine
	# set, the 250★ one, ชุดมังกรฟ้า, ชุดเทวาลัย, จตุรเทพ; a new piece starts at +0) only ever add up.
	var worth := func(g: Dictionary) -> int:
		var total := 0
		for slot in DivineGearData.SLOTS:
			total += int({"set": 1, "sky": 2, "dragon": 2, "heaven": 3, "chatur": 4}.get(String(g[slot].kind), 0)) * (ItemData.MAX_PLUS + 1) + int(g[slot].plus)
		return total
	var plus_then: int = worth.call(WorldGear.gear(who, t0))
	var plus_later: int = worth.call(WorldGear.gear(who, t0 + 10.0 * 86400.0))
	check(plus_later > plus_then and WorldPlayers.divine_plus(WorldPlayers.member(who, t0)) <= ItemData.MAX_PLUS, "the divine set is enhanced and forged on with play (%d -> %d)" % [plus_then, plus_later])
	check(int(WorldPlayers.state(who, t0).stars) < Game.PARAGON_MAX, "the divine set is complete on the way to ★300 (★%d)" % int(WorldPlayers.state(who, t0).stars))
	# Only at ★300 (Game.PARAGON_MAX) does it turn to the endgame's sessions.
	var top_day := -1.0
	for d in range(int((t0 - start) / 86400.0), 160):
		if int(WorldPlayers.state(who, start + float(d) * 86400.0).stars) >= Game.PARAGON_MAX:
			top_day = float(d)
			break
	check(top_day > 0.0, "the hardcore player reaches ★300")
	if top_day < 0.0:
		return
	t0 = start + top_day * 86400.0
	var kinds := {}
	var t := t0
	while t < t0 + 14.0 * 86400.0:
		var s := WorldPlayers.state(who, t)
		if bool(s.online):
			kinds[String(s.doing)] = true
			check(String(s.place) != "" and (String(s.place) == "town" or ZoneData.access_reason(StringName(s.place), int(s.level), int(s.stars)) == ""), "a divine player goes where it may (%s)" % s.place)
		t += 900.0
	check(kinds.has("boss") and kinds.has("help") and kinds.has("stall"), "a divine player hunts bosses, helps and keeps a stall (%s)" % [kinds.keys()])


## Errands: scheduled players come to the village now and then for a few minutes, at most
## once a stretch of WorldPlayers.ERRAND_EVERY minutes, for a quest, the forge or skills
## (always skills when one unlocked), and hunt the rest of the session.
func _errands() -> void:
	var start := float(WorldPlayers.START_UNIX) + 86400.0
	# The three days' newcomers in the world (size() only reaches the real clock's day: before
	# the 5 Dec 2026 reopening the roster alone): they are the ones levelling through new
	# skills then (the roster's hardcore players are at Lv.100 by the second day).
	WorldPlayers.ensure_until(start + 3.0 * 86400.0)
	var kinds := {}
	var count := 0
	var town_minutes := 0.0
	var online_minutes := 0.0
	var bad: Array[String] = []
	var skill_unlock := 0
	for i in WorldPlayers.size():
		if WorldPlayers.in_town_style(i) or i % 3 != 0:
			continue
		var name := String(WorldPlayers.entry(i).name)
		var last_from := -INF
		var last_until := -INF
		var last_session := -1.0
		var t := start
		while t < start + 3.0 * 86400.0:
			var sess := WorldPlayers.session_at(i, t)
			if sess.is_empty():
				t += 60.0
				continue
			online_minutes += 0.5
			var e := WorldPlayers.errand_at(i, float(sess[0]), float(sess[1]), t)
			if not e.is_empty():
				town_minutes += 0.5
				if float(e.from) != last_from:
					count += 1
					var length := (float(e.until) - float(e.from)) / 60.0
					var kind := String(e.kind)
					kinds[kind] = int(kinds.get(kind, 0)) + 1
					if not kind in WorldPlayers.ERRAND_KINDS:
						bad.append("%s: kind %s" % [name, kind])
					# (A forge trip, WorldGear.forge_window, follows the player's work: one cut by
					# logging out goes on as the next session starts, so it may be cut short.)
					var cut := kind == "enhance" and (float(e.from) == float(sess[0]) or float(e.until) > float(sess[1]) - 60.0)
					if (length < WorldPlayers.ERRAND_MIN - 0.01 and not cut) or length > WorldPlayers.ERRAND_MAX + 0.01:
						bad.append("%s: %.1f minutes" % [name, length])
					if float(sess[0]) == last_session and float(e.from) - last_until < 8.0 * 60.0 - 1.0:
						bad.append("%s: two errands %.0f s apart" % [name, float(e.from) - last_until])
					if float(e.until) > float(sess[1]) - 60.0 and not cut:
						bad.append("%s: an errand runs into the session's end" % name)
					var s := WorldPlayers.state(i, t)
					# (The guild's war call goes first: a side errand gives way to it; so it does to a
					# strong player's stall, the maze and the fox. A forge trip never does.)
					var busy := kind != "enhance" and String(s.doing) in ["stall", "maze", "fox"]
					if WorldPlayers.war_duty(i, t) == "" and not busy and (String(s.place) != "town" or String(s.doing) != "errand" or String(s.errand) != kind or not is_equal_approx(float(s.errand_until), float(e.until))):
						bad.append("%s: state %s/%s/%s on its errand" % [name, s.place, s.doing, s.errand])
					var after := WorldPlayers.state(i, float(e.until) + 30.0)
					if bool(after.online) and String(after.place) == "town" and String(after.doing) != "stall" and not bool(after.divine) and WorldPlayers.war_duty(i, float(e.until) + 30.0) == "":
						bad.append("%s: still in the village after its errand" % name)
					if kind == "skill" and WorldPlayers._unlocks_between(i, float(sess[0]) + floor((float(e.from) - float(sess[0])) / 60.0 / WorldPlayers.ERRAND_EVERY) * WorldPlayers.ERRAND_EVERY * 60.0, float(e.from)):
						skill_unlock += 1
					last_from = float(e.from)
					last_until = float(e.until)
					last_session = float(sess[0])
			t += 30.0
	print("errands: %d in three days for a third of the scheduled players %s, %.1f%% of their online time in the village, %d skill errands at an unlock" % [count, kinds, 100.0 * town_minutes / maxf(1.0, online_minutes), skill_unlock])
	check(bad.is_empty(), "errands are short, of a real kind, spaced out and inside the session (%s)" % [bad.slice(0, 6)])
	check(count >= 50 and kinds.size() == WorldPlayers.ERRAND_KINDS.size(), "scheduled players run errands of every kind (%d, %s)" % [count, kinds])
	check(town_minutes / maxf(1.0, online_minutes) < 0.06, "the errands are a small part of the session (%.1f%%)" % (100.0 * town_minutes / maxf(1.0, online_minutes)))
	check(skill_unlock > 0, "a new skill brings a skill errand (%d)" % skill_unlock)


func _newcomers() -> void:
	for i in WorldPlayers.size():
		var e := WorldPlayers.entry(i)
		if not e.has("join"):
			continue
		var at := WorldPlayers.joined_at(i)
		var before := WorldPlayers.state(i, at - 60.0)
		check(not bool(before.online) and int(before.level) == 1 and WorldPlayers.played_minutes(i, at - 60.0) == 0.0, "%s: not in the world before its day" % e.name)
		check(WorldPlayers.where_text(before, at - 60.0) != "", "%s: the registry says it has not come yet" % e.name)
		var later := WorldPlayers.state(i, at + 7.0 * 86400.0)
		check(int(later.level) > 1, "%s: levels up after joining (Lv.%d)" % [e.name, int(later.level)])


func _guild_war() -> void:
	Game.new_profile(&"warrior", "Town")
	Game.profile["level"] = 100
	Game.join_guild(WorldPlayers.ALPHA)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var t := float(WorldPlayers.START_UNIX) + 3600.0
	# (At the plain designed pace: the candies' x2 and the Santa boxes' EXP hours from the
	# reopening's first minute, Candy.ai_on and SantaBox.ai_on, and the New Year festival's
	# x3 left out.)
	Candy.ai_on = false
	SantaBox.ai_on = false
	WorldEvents.festival_enabled = false
	check(GuildWarData.roll_guild_match(rng, WorldPlayers.ALPHA, WorldPlayers.NEVERDIE, t, -1.0, false).is_empty(), "a fresh world has no guild war in its first hour")
	Candy.ai_on = true
	SantaBox.ai_on = true
	WorldEvents.festival_enabled = true
	# Day 60's world, its newcomers in it (the roster alone is 23-27 a guild).
	WorldPlayers.ensure_until(float(WorldPlayers.START_UNIX) + 60.0 * 86400.0)
	t = float(WorldPlayers.START_UNIX) + 20.0 * 86400.0
	var match := GuildWarData.roll_guild_match(rng, WorldPlayers.ALPHA, WorldPlayers.NEVERDIE, t, -1.0, false)
	check(not match.is_empty(), "a guild war three weeks on")
	if match.is_empty():
		return
	var ours_100 := WorldPlayers.members_at(WorldPlayers.ALPHA, t).size()
	var theirs_100 := WorldPlayers.members_at(WorldPlayers.NEVERDIE, t).size()
	check(match.ally.size() == mini(GuildWarData.GUILD_SIDE, ours_100) and match.enemy.size() == mini(GuildWarData.GUILD_SIDE, theirs_100), "each guild's strongest at Lv.100, up to GUILD_SIDE a side (%d, %d)" % [match.ally.size(), match.enemy.size()])
	# A full guild later on sends GUILD_SIDE; a weak hero (Lv.100, no stars) is not among them.
	var later := GuildWarData.roll_guild_match(rng, WorldPlayers.ALPHA, WorldPlayers.NEVERDIE, float(WorldPlayers.START_UNIX) + 60.0 * 86400.0)
	check(later.ally.size() == GuildWarData.GUILD_SIDE and later.enemy.size() == GuildWarData.GUILD_SIDE and not bool(later.hero_in), "a full guild: %d (the weak hero not in) against %d" % [later.ally.size(), later.enemy.size()])
	# The hero's picks never bypass the line-up: a pick outside the strongest stays out.
	var last := WorldPlayers.members_at(WorldPlayers.ALPHA, t)
	var weakest := ""
	var low := INF
	for i in last:
		var f := WorldPlayers.fighter(i, t)
		if float(f.power) < low:
			low = float(f.power)
			weakest = String(f.member.name)
	Game.guildwar_party_picks = PackedStringArray([weakest])
	var again := GuildWarData.roll_guild_match(rng, WorldPlayers.ALPHA, WorldPlayers.NEVERDIE, t, -1.0, false)
	if last.size() > GuildWarData.GUILD_SIDE:
		check(not again.ally.any(func(f): return String(f.member.name) == weakest), "a picked teammate outside the strongest %d stays out (%s)" % [GuildWarData.GUILD_SIDE, weakest])
	Game.guildwar_party_picks = PackedStringArray()
