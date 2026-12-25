extends Node
## Timed world events (WorldEvents): the schedule is fixed by the real clock in Thai
## time (EXP x2 19:00-21:00, the world boss 19:30 for 20 minutes in the field of the
## day, +20% gold on the weekend), add_exp doubles in the window, and the world boss
## spawns in its field during the window, once a window.
##   godot --headless --path . res://tests/integration/world_events_test.tscn
var failures := 0
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


## Unix time of a Thai-time moment.
func thai(year: int, month: int, day: int, hour: int, minute := 0) -> float:
	return float(Time.get_unix_time_from_datetime_dict({"year": year, "month": month, "day": day, "hour": hour, "minute": minute, "second": 0}) - WorldPlayers.TZ)


func _ready() -> void:
	Game.set_process(false)
	Game.new_profile(&"warrior", "Events QA")
	ZoneData.ensure()
	_schedule()
	_festival3()
	_gates()
	_exp()
	await _boss()
	WorldPresence.clock_offset = 0.0
	print("WORLD EVENTS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _schedule() -> void:
	# Wednesday 28 Oct 2026 and the Saturday after.
	check(WorldEvents.weekday(thai(2026, 10, 28, 12)) == 3 and WorldEvents.weekday(thai(2026, 10, 31, 12)) == 6, "weekdays in Thai time")
	check(WorldEvents.time_of_day(thai(2026, 10, 28, 19, 30)) == 19 * 3600 + 1800, "time of the Thai day")
	check(WorldEvents.exp_multiplier(thai(2026, 10, 28, 19, 30)) == 2.0, "19:30 Thai: EXP x2")
	check(WorldEvents.exp_multiplier(thai(2026, 10, 28, 19, 0)) == 2.0, "19:00 starts it")
	check(WorldEvents.exp_multiplier(thai(2026, 10, 28, 10, 0)) == 1.0, "10:00 Thai: no EXP bonus")
	check(WorldEvents.exp_multiplier(thai(2026, 10, 28, 21, 0)) == 1.0, "21:00 ends it")
	# The week's festival (3 Nov 2026 21:35 Thai time, seven days): EXP x3 and jewels x3,
	# on top of the evening EXP x2 and the weekend jewel rush.
	var fest := float(WorldEvents.FESTIVAL_START)
	check(not WorldEvents.festival_on(fest - 1.0) and WorldEvents.festival_on(fest) and WorldEvents.festival_on(fest + 6.9 * 86400.0) and not WorldEvents.festival_on(float(WorldEvents.FESTIVAL_END)), "the festival runs seven days from its start")
	check(WorldEvents.exp_multiplier(thai(2026, 11, 4, 10)) == 3.0, "festival 10:00: EXP x3")
	check(WorldEvents.exp_multiplier(thai(2026, 11, 4, 19, 30)) == 6.0, "festival evening: x2 on top of x3")
	check(WorldEvents.jewel_multiplier(thai(2026, 11, 4, 10)) == 3.0 and WorldEvents.jewel_multiplier(thai(2026, 11, 7, 10)) == 6.0, "festival jewels x3, the weekend rush on top")
	check(WorldEvents.exp_multiplier(thai(2026, 11, 11, 10)) == 1.0 and WorldEvents.jewel_multiplier(thai(2026, 11, 11, 10)) == 1.0, "after the festival: back to normal")
	check(WorldEvents.festival_text(thai(2026, 11, 4, 10)).begins_with(WorldEvents.NAME_FESTIVAL) and WorldEvents.chip_lines(thai(2026, 11, 4, 10))[0] == WorldEvents.festival_text(thai(2026, 11, 4, 10)), "the HUD chip shows the festival first")
	check(WorldEvents.current(thai(2026, 11, 4, 10)).any(func(e): return String(e.id) == "festival") and not WorldEvents.current(thai(2026, 11, 4, 10)).any(func(e): return String(e.id) == "exp2"), "festival listed, the evening EXP only in the evening")
	# The second festival: 13 Nov 2026 07:40 Thai for seven days, EXP / jewels / set material x5.
	var fest5 := float(WorldEvents.FESTIVAL5_START)
	check(not WorldEvents.festival5_on(fest5 - 1.0) and WorldEvents.festival5_on(fest5) and WorldEvents.festival5_on(fest5 + 6.9 * 86400.0) and not WorldEvents.festival5_on(float(WorldEvents.FESTIVAL5_END)), "the x5 festival runs seven days from its start")
	check(WorldEvents.exp_multiplier(thai(2026, 11, 13, 10)) == 5.0 and WorldEvents.exp_multiplier(thai(2026, 11, 13, 19, 30)) == 10.0, "x5 festival: EXP x5, x10 in the evening")
	check(WorldEvents.jewel_multiplier(thai(2026, 11, 13, 10)) == 5.0 and WorldEvents.jewel_multiplier(thai(2026, 11, 14, 10)) == 10.0, "x5 festival jewels, the weekend rush on top")
	check(WorldEvents.core_multiplier(thai(2026, 11, 13, 10)) == 5.0 and WorldEvents.core_multiplier(thai(2026, 11, 12, 10)) == 1.0, "set material x5 only during it")
	check(WorldEvents.festival_text(thai(2026, 11, 13, 10)).begins_with(WorldEvents.NAME_FESTIVAL5) and WorldEvents.current(thai(2026, 11, 13, 10)).any(func(e): return String(e.id) == "festival5"), "the x5 festival on the HUD chip and the event list")
	check(WorldEvents.exp_multiplier(thai(2026, 11, 20, 10)) == 1.0 and WorldEvents.core_multiplier(thai(2026, 11, 20, 10)) == 1.0, "after the x5 festival: back to normal")
	check(WorldEvents.gold_multiplier(thai(2026, 10, 31, 10)) == 1.2 and WorldEvents.gold_multiplier(thai(2026, 11, 1, 23)) == 1.2, "Saturday and Sunday: gold x1.2")
	check(WorldEvents.gold_multiplier(thai(2026, 10, 28, 10)) == 1.0 and WorldEvents.gold_multiplier(thai(2026, 11, 2, 1)) == 1.0, "weekdays: no gold bonus")
	# The world boss window and its field.
	var boss := WorldEvents.boss_now(thai(2026, 10, 28, 19, 35))
	check(not boss.is_empty() and String(boss.id) == "wboss", "19:35: the world boss is on")
	check(WorldEvents.boss_now(thai(2026, 10, 28, 19, 29)).is_empty() and WorldEvents.boss_now(thai(2026, 10, 28, 19, 50)).is_empty(), "19:29 and 19:50: no world boss")
	check(is_equal_approx(float(boss.get("until", 0.0)), thai(2026, 10, 28, 19, 50)), "the window ends at 19:50")
	check(_hunting_field(StringName(boss.get("zone", &""))), "the boss field is a real hunting field (%s)" % boss.get("zone", ""))
	check(String(boss.name_th).begins_with("บอสโลกที่ "), "named in Thai")
	var fields := {}
	var star_weekend := 0
	for d in 56:
		var t := thai(2026, 10, 28, 19, 35) + float(d * 86400)
		var zone := WorldEvents.boss_zone(t)
		check(_hunting_field(zone), "day %d boss field is a hunting field (%s)" % [d, zone])
		var star := StarProgression.is_region(zone) or zone == DivineRegionData.ID
		check(WorldEvents.is_weekend(t) or not star, "a ★ region only on the weekend (day %d: %s)" % [d, zone])
		if star:
			star_weekend += 1
		fields[zone] = true
	check(fields.size() >= 8, "the boss rotates through the fields (%d in 8 weeks)" % fields.size())
	check(star_weekend > 0, "a ★ region hosts the boss on some weekends (%d)" % star_weekend)
	check(WorldEvents.boss_zone(thai(2026, 10, 28, 19, 35)) == WorldEvents.boss_zone(thai(2026, 10, 28, 19, 45)), "one field for the whole window")
	# What is on and what comes next.
	# (The nine-tailed fox has hours of its own: fox_raid_test.)
	var plain := func(t: float) -> Array: return WorldEvents.current(t).filter(func(e): return String(e.id) != "fox")
	var ids: Array = plain.call(thai(2026, 10, 31, 19, 15)).map(func(e): return String(e.id))
	check(ids == ["exp2", "gold"], "Saturday 19:15: EXP x2 and the gold bonus (%s)" % str(ids))
	ids = WorldEvents.current(thai(2026, 10, 28, 19, 35)).map(func(e): return String(e.id))
	check(ids == ["exp2", "wboss"], "Wednesday 19:35: EXP x2 and the world boss (%s)" % str(ids))
	check(plain.call(thai(2026, 10, 28, 10)).is_empty(), "Wednesday 10:00: nothing on")
	var next := WorldEvents.next_event(thai(2026, 10, 28, 10))
	check(String(next.get("id", "")) == "exp2" and is_equal_approx(float(next.get("in", 0.0)), 9.0 * 3600.0), "10:00: EXP x2 in 9 hours")
	next = WorldEvents.next_event(thai(2026, 10, 28, 19, 0))
	check(String(next.get("id", "")) == "wboss" and is_equal_approx(float(next.get("in", 0.0)), 1800.0) and _hunting_field(StringName(next.get("zone", &""))), "19:00: the world boss in half an hour")
	next = WorldEvents.next_event(thai(2026, 10, 28, 20, 35))
	check(String(next.get("id", "")) == "exp2" and is_equal_approx(float(next.get("in", 0.0)), (22.0 * 60.0 + 25.0) * 60.0), "20:35: EXP x2 tomorrow")
	var a := float(WorldEvents.next_event(thai(2026, 10, 28, 10))["in"])
	var b := float(WorldEvents.next_event(thai(2026, 10, 28, 10) + 60.0)["in"])
	check(is_equal_approx(a - b, 60.0), "next_event counts down")
	# The HUD line.
	var line := WorldEvents.describe(thai(2026, 10, 28, 19, 18))
	check(line.begins_with("EXP x2 เหลือ ") and line.ends_with("นาที"), "19:18 chip: EXP x2 with minutes left (%s)" % line)
	line = WorldEvents.describe(thai(2026, 10, 28, 19, 38))
	check(line.begins_with("บอสโลกที่ ") and line.ends_with("12 นาที"), "19:38 chip: the world boss and its field (%s)" % line)
	line = WorldEvents.describe(thai(2026, 10, 28, 17, 0))
	check(line == "EXP x2 ใน 2 ชม.", "17:00 chip: the next event (%s)" % line)
	line = WorldEvents.describe(thai(2026, 10, 31, 10, 0))
	check(line.begins_with("โบนัสทอง +20% · ") and line.ends_with("ใน 9 ชม."), "Saturday chip: the gold bonus and the next event (%s)" % line)


## The HUD's lines never call a hero to a place that is closed to it: below its level or
## stars the line says what it asks for; a hero who may go in reads where it is.
func _gates() -> void:
	var rare := float(WorldEvents.rare_windows(WorldEvents.day_of(thai(2026, 12, 26, 12)))[0]) + 5.0
	var fox := FoxShrineData.window_at(thai(2026, 12, 26, 12))
	var call_t := float(GuildLeague.LEAGUE_START) - 300.0
	Game.profile.level = 10
	check(WorldEvents.rare_text(rare).contains("(ดาว %d+)" % SkyIsleData.ENTRY_STAR) and not WorldEvents.rare_text(rare).contains(SkyIsleData.TITLE), "Lv.10: the rare dragon asks for its stars (%s)" % WorldEvents.rare_text(rare))
	for t in [float(fox.from) - 60.0, float(fox.from) + 60.0]:
		check(WorldEvents.fox_text(t).contains("(ดาว %d+)" % FoxShrineData.ENTRY_STAR) and not WorldEvents.fox_text(t).contains(FoxShrineData.TITLE), "Lv.10: so does the fox (%s)" % WorldEvents.fox_text(t))
	check(GuildLeague.call_text(call_t).contains("ชมได้") and GuildLeague.call_text(call_t).contains("Lv.%d" % Game.GUILD_LEVEL) and not GuildLeague.call_text(call_t).contains("รวมพล"), "outside a guild the war's call says it can be watched (%s)" % GuildLeague.call_text(call_t))
	for d in 7:
		var t := thai(2026, 12, 25 + d, 19, 35)
		var z := ZoneData.get_zone(WorldEvents.boss_zone(t))
		var line := WorldEvents.describe(t)
		if int(z.get("star", 0)) > 0:
			check(line.contains("(ดาว %d+)" % int(z.star)), "the world boss of a star field asks for its stars (%s)" % line)
		else:
			check(line.contains("(Lv.%d+)" % int(z.level[0])) == (int(z.level[0]) > 10), "the world boss names its field's level to a hero below it (%s)" % line)
	Game.profile.level = Game.MAX_LEVEL
	var stars := int(Game.paragon().level)
	Game.paragon()["level"] = 400
	check(WorldEvents.rare_text(rare).contains(SkyIsleData.TITLE) and WorldEvents.fox_text(float(fox.from) + 60.0).contains(FoxShrineData.TITLE), "★400: both say where")
	Game.profile["flags"] = {Game.GUILD_FLAG: 1}
	check(Game.guild() == 1 and GuildLeague.call_text(call_t).contains("รวมพลที่ผู้บัญชาการสงครามกิลด์"), "a guild's member is called to the commander")
	Game.profile["flags"] = {}
	Game.paragon()["level"] = stars
	Game.profile.level = 1


## The New Year festival (25 Dec 2026 00:00 Thai to 1 Jan 23:59): EXP x3 and every drop x3,
## for the world players too.
func _festival3() -> void:
	var start := thai(2026, 12, 25, 0)
	check(float(WorldEvents.FESTIVAL3_START) == start and float(WorldEvents.FESTIVAL3_END) == thai(2027, 1, 2, 0), "the New Year festival: 25 Dec 00:00 Thai to the end of 1 Jan")
	check(start <= float(WorldPlayers.START_UNIX) and float(Christmas.NEW_YEAR) < float(WorldEvents.FESTIVAL3_END), "it runs from the opening past midnight of the new year")
	check(not WorldEvents.festival3_on(start - 1.0) and WorldEvents.festival3_on(start) and WorldEvents.festival3_on(thai(2027, 1, 1, 23, 59)) and not WorldEvents.festival3_on(float(WorldEvents.FESTIVAL3_END)), "on to the minute")
	check(WorldEvents.NAME_FESTIVAL3 == "ฉลองปีใหม่ EXP x3 + ดรอป x3", "its name")
	check(WorldEvents.exp_multiplier(thai(2026, 12, 24, 20, 30)) == 2.0 and WorldEvents.drop_multiplier(thai(2026, 12, 24, 20, 30)) == 1.0, "before it: the evening's x2 only, drops x1")
	check(WorldEvents.exp_multiplier(start) == 3.0 and WorldEvents.drop_multiplier(start) == 3.0, "from its start: EXP x3, drops x3")
	check(WorldEvents.exp_multiplier(thai(2026, 12, 28, 10)) == 3.0 and WorldEvents.exp_multiplier(thai(2026, 12, 28, 19, 30)) == 6.0, "EXP x3, x6 in the 19:00-21:00 evening")
	check(WorldEvents.jewel_multiplier(thai(2026, 12, 28, 10)) == 1.0 and WorldEvents.jewel_multiplier(thai(2026, 12, 26, 10)) == 2.0, "the weekend jewel rush stays x2, the festival's x3 multiplies on top (SantaBox.jewel)")
	var after := float(WorldEvents.FESTIVAL3_END)
	check(WorldEvents.exp_multiplier(after) == 1.0 and WorldEvents.drop_multiplier(after) == 1.0 and WorldEvents.exp_multiplier(thai(2027, 1, 4, 10)) == 1.0, "after it: back to normal")
	# Every kind of drop chance, at the game's clock.
	var had := WorldPresence.clock_offset
	for at in [[thai(2026, 12, 28, 10), 3.0], [after + 3600.0, 1.0]]:
		WorldPresence.clock_offset = float(at[0]) - WorldPlayers.now()
		var x := float(at[1])
		check(is_equal_approx(SantaBox.gear(0.01), 0.01 * x) and is_equal_approx(SantaBox.jewel(0.004), 0.004 * x), "items and jewels x%d" % int(x))
		check(is_equal_approx(SantaBox.gear(0.9), minf(0.9 * x, 0.95) if x > 1.0 else 0.9) and SantaBox.gear_n(3) == 3 and SantaBox.jewel_n(2) == 2, "never past the cap, a sure count as it is")
		var roll := RandomNumberGenerator.new()
		roll.seed = 77
		var found := {"core": 0, "ring": 0, "horn": 0}
		var kills := 60000
		for k in kills:
			for it in UnderworldData.kill_drops(&"warrior", false, 0.0, 1.0, roll):
				if String(it.get("id", "")) == ChaturGear.CORE:
					found.core += int(it.get("count", 1))
				elif String(it.get("id", "")) == MountData.mat_of("dark_steed"):
					found.horn += 1
				elif UnderworldData.is_chatur(it) and String(it.get("slot", "")) == "ring":
					found.ring += 1
		for what in [["core", ChaturGear.CORE_CHANCE], ["ring", ChaturGear.RING_CHANCE], ["horn", MountData.DROP]]:
			var want := float(kills) * float(what[1]) * x
			check(absf(float(found[what[0]]) - want) < 5.0 * sqrt(want) + 1.0, "ยมโลก: %s x%d (%d of %.0f)" % [what[0], int(x), int(found[what[0]]), want])
	WorldPresence.clock_offset = had
	var mid := thai(2026, 12, 28, 10)
	check(WorldEvents.festival_text(mid) == "%s เหลือ 5 วัน" % WorldEvents.NAME_FESTIVAL3 and WorldEvents.chip_lines(mid)[0] == WorldEvents.festival_text(mid), "the HUD chip: '%s'" % WorldEvents.festival_text(mid))
	check(WorldEvents.festival_text(start) == "%s เหลือ 8 วัน" % WorldEvents.NAME_FESTIVAL3 and WorldEvents.festival_text(start - 1.0) == "" and WorldEvents.festival_text(after) == "", "8 days left at its start, no chip outside it")
	check(WorldEvents.festival_text(after - 3600.0).ends_with("ชม.") or WorldEvents.festival_text(after - 3600.0).find("นาที") >= 0, "its last hours in hours / minutes ('%s')" % WorldEvents.festival_text(after - 3600.0))
	var ev: Array = WorldEvents.current(mid).filter(func(e): return String(e.id) == "festival3")
	check(ev.size() == 1 and float(ev[0].until) == after and String(ev[0].name_th) == WorldEvents.NAME_FESTIVAL3, "in the event list until its end")
	check(ChatFacts.festival(mid).begins_with(WorldEvents.NAME_FESTIVAL3 + " อยู่ตอนนี้") and ChatFacts.festival(mid).find("1 ม.ค. 23:59") >= 0, "the chat tells it is on until 1 Jan 23:59 ('%s')" % ChatFacts.festival(mid))
	check(ChatFacts.festival(thai(2026, 12, 24, 12)).find("25 ธ.ค. 00:00") >= 0, "and that it starts 25 Dec ('%s')" % ChatFacts.festival(thai(2026, 12, 24, 12)))
	check(RewardShop.event_hours(mid) and not RewardShop.event_hours(thai(2027, 1, 4, 10)), "the event hours of the reward shop")
	WorldEvents.festival_enabled = false
	check(not WorldEvents.festival3_on(mid) and WorldEvents.exp_multiplier(mid) == 1.0 and WorldEvents.drop_multiplier(mid) == 1.0 and WorldEvents.festival_text(mid) == "" and not WorldEvents.current(mid).any(func(e): return String(e.id) == "festival3"), "festival_enabled = false switches it off")
	WorldEvents.festival_enabled = true
	# The world players: x3 for the festival minutes they play, nothing before it. (Their
	# Santa boxes, which also run in the festival's last days, are left out here: the
	# festival on its own; santa_box_test has the boxes, festival included.)
	SantaBox.ai_on = false
	SantaBox.ai_reset()
	WorldPlayers.clear_bonus()
	var end := after + 86400.0
	var tried := 0
	var gains: Array = []
	for i in WorldPlayers.size():
		if WorldPlayers.entry(i).has("vet") or WorldPlayers.festival3_minutes(i, end) < 600.0:
			continue
		tried += 1
		if tried > 6:
			break
		check(WorldPlayers.festival3_work(i, start) == 0.0 and WorldPlayers.festival3_work(i, start - 86400.0) == 0.0, "%s: nothing added before the festival" % WorldPlayers.entry(i).name)
		var on0 := WorldPlayers.work_at(i, start)
		var on1 := WorldPlayers.work_at(i, after)
		var lv_on := WorldPlayers.progress_at(i, after)
		var on_end := WorldPlayers.work_at(i, end)
		WorldEvents.festival_enabled = false
		var off0 := WorldPlayers.work_at(i, start)
		var off1 := WorldPlayers.work_at(i, after)
		var lv_off := WorldPlayers.progress_at(i, after)
		var off_end := WorldPlayers.work_at(i, end)
		var lv_start := WorldPlayers.progress_at(i, start)
		WorldEvents.festival_enabled = true
		check(on0 == off0, "%s: the same at the festival's start" % WorldPlayers.entry(i).name)
		var ratio := (on1 - on0) / maxf(0.001, off1 - off0)
		check(ratio > 2.9 and ratio < 3.1, "%s: x%.2f progress over the festival week" % [WorldPlayers.entry(i).name, ratio])
		check(is_equal_approx(on_end - on1, off_end - off1), "%s: back to its normal pace after it" % WorldPlayers.entry(i).name)
		var pts_on := int(lv_on.level) + int(lv_on.stars)
		var pts_off := int(lv_off.level) + int(lv_off.stars)
		check(pts_on >= pts_off, "%s: further along (Lv.%d ★%d vs Lv.%d ★%d)" % [WorldPlayers.entry(i).name, int(lv_on.level), int(lv_on.stars), int(lv_off.level), int(lv_off.stars)])
		gains.append("%s Lv.%d★%d -> Lv.%d★%d (Lv.%d★%d without)" % [WorldPlayers.entry(i).name, int(lv_start.level), int(lv_start.stars), int(lv_on.level), int(lv_on.stars), int(lv_off.level), int(lv_off.stars)])
		# Its forge: a third of the kills in the festival's work, the jewels as they were a work.
		var share: Array = WorldGear.festival_kill_share(i, on0, on1)
		check(is_equal_approx(float(share[0]), 1.0 / 3.0) and is_equal_approx(float(share[1]), 1.0), "%s: its forge's festival work: a third of the kills, the jewels x3 a kill" % WorldPlayers.entry(i).name)
		var plain: Array = WorldGear.festival_kill_share(i, on0 * 0.5, on0)
		check(float(plain[0]) == 1.0 and float(plain[1]) == 1.0, "%s: its forge as it was before the festival" % WorldPlayers.entry(i).name)
	if float(WorldEvents.FESTIVAL3_END) <= float(WorldPlayers.START_UNIX):
		# The festival (23-30 Nov 2026) closed before the world (re)opened
		# (WorldPlayers.START_UNIX, 5 Dec 08:00 Thai): no world player was in the game for
		# it, so none plays it, none gains from it and none goes on faster or slower after.
		var untouched := true
		for i in WorldPlayers.size():
			untouched = untouched and WorldPlayers.festival3_minutes(i, end) == 0.0 and WorldPlayers.festival3_work(i, end) == 0.0
		var later := float(WorldPlayers.START_UNIX) + 7.0 * 86400.0
		var w_on: Array = []
		var w_off: Array = []
		for i in mini(20, WorldPlayers.size()):
			w_on.append(WorldPlayers.work_at(i, later))
		WorldEvents.festival_enabled = false
		for i in mini(20, WorldPlayers.size()):
			w_off.append(WorldPlayers.work_at(i, later))
		WorldEvents.festival_enabled = true
		check(tried == 0 and untouched and w_on == w_off and w_on.any(func(w): return float(w) > 0.0), "no world player plays the festival: it closed before the world opened, their first week the same with it or without")
	else:
		check(tried > 0, "world players who play the festival")
	print("  festival week: ", "; ".join(gains))
	# Everyone: Lv + ★ gained over the festival week, with it and without (the median).
	var with_it: Array = []
	var without: Array = []
	for i in WorldPlayers.size():
		var p0 := WorldPlayers.progress_at(i, start)
		var p1 := WorldPlayers.progress_at(i, after)
		WorldEvents.festival_enabled = false
		var q1 := WorldPlayers.progress_at(i, after)
		WorldEvents.festival_enabled = true
		var base := int(p0.level) + int(p0.stars)
		with_it.append(int(p1.level) + int(p1.stars) - base)
		without.append(int(q1.level) + int(q1.stars) - base)
		check(int(p1.level) + int(p1.stars) >= int(q1.level) + int(q1.stars), "%s: never behind for the festival" % WorldPlayers.entry(i).name)
	with_it.sort()
	without.sort()
	print("  festival week, everyone's Lv+★ gained (median / 90th pct): with x3 %d / %d, without %d / %d" % [with_it[with_it.size() / 2], with_it[with_it.size() * 9 / 10], without[without.size() / 2], without[without.size() * 9 / 10]])
	SantaBox.ai_on = true
	SantaBox.ai_reset()
	# Pausing in the hero's party: its festival minutes there do not count twice.
	for i in WorldPlayers.size():
		if WorldPlayers.entry(i).has("vet") or WorldPlayers.festival3_minutes(i, end) < 600.0:
			continue
		var mid_t := thai(2026, 12, 29, 12)
		var full := WorldPlayers.festival3_minutes(i, end)
		WorldPlayers.pause_schedule(i, start + 86400.0)
		var frozen := WorldPlayers.festival3_minutes(i, mid_t)
		check(is_equal_approx(frozen, WorldPlayers.festival3_minutes(i, start + 86400.0)), "%s: its festival minutes freeze in the hero's party" % WorldPlayers.entry(i).name)
		WorldPlayers.resume_schedule(i, mid_t)
		var skipped := WorldPlayers.played_minutes(i, mid_t) - WorldPlayers.played_minutes(i, start + 86400.0)
		check(is_equal_approx(WorldPlayers.festival3_minutes(i, end), full - skipped), "%s: and the minutes it spent there are skipped (%.0f of %.0f)" % [WorldPlayers.entry(i).name, skipped, full])
		break
	WorldPlayers.clear_bonus()
	WorldGear.clear()


func _hunting_field(id: StringName) -> bool:
	if not ZoneData.ZONES.has(id):
		return false
	var z: Dictionary = ZoneData.ZONES[id]
	return String(z.scene) == "field" and z.has("boss") and not z.get("camps", []).is_empty() \
		and not bool(z.get("pvp", false)) and not bool(z.get("arena", false)) and not bool(z.get("tower", false))


func _exp() -> void:
	Game.profile.level = 5
	Game.profile.exp = 0
	WorldPresence.clock_offset = thai(2026, 10, 28, 19, 30) - WorldPlayers.now()
	check(is_equal_approx(WorldEvents.exp_multiplier(WorldPresence.clock()), 2.0), "the world clock is in the window")
	Game.add_exp(10)
	check(int(Game.profile.exp) == 20, "add_exp doubles in the window (%d)" % int(Game.profile.exp))
	WorldPresence.clock_offset = thai(2026, 10, 28, 10, 0) - WorldPlayers.now()
	Game.add_exp(10)
	check(int(Game.profile.exp) == 30, "add_exp is plain outside it (%d)" % int(Game.profile.exp))


func _boss() -> void:
	# Five minutes into the evening's window, wherever the schedule puts it.
	var t0 := thai(2026, 10, 28, 0) + WorldEvents.BOSS_START + 5 * 60
	WorldPresence.clock_offset = t0 - WorldPlayers.now()
	var event := WorldEvents.boss_now(WorldPresence.clock())
	check(not event.is_empty(), "the world boss window is on at %s" % Time.get_datetime_string_from_unix_time(int(t0) + 7 * 3600))
	if event.is_empty():
		return
	var id := StringName(event.zone)
	var source: Dictionary = ZoneData.get_zone(id)
	Game.profile.level = int(source.level[0])
	Game.current_zone = id
	Game.profile["spawn_override"] = ""
	var zone := Zone.new()
	zone.zone_id = id
	zone.layout_seed = 7
	add_child(zone)
	zone.process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().process_frame
	check(zone.hero != null and zone._wboss == null, "the field is built without a world boss yet")
	zone._tick_world_boss()
	var boss: Mob = zone._wboss
	check(boss != null and is_instance_valid(boss) and boss.is_inside_tree(), "the world boss spawns in the field of the day during the window")
	if boss == null:
		return
	var plain := int(MonsterData.stats_for(source.boss.monster, int(source.boss.level)).hp)
	check(boss.max_hp == int(plain * WorldEvents.BOSS_HP_SCALE) and boss.hp == boss.max_hp, "three times the field boss's HP (%d vs %d)" % [boss.max_hp, plain])
	check(String(boss.template.name).begins_with("บอสโลก ") and boss.is_boss, "named บอสโลก and a boss")
	check(String(MonsterData.get_monster(source.boss.monster).name) == String(MonsterData.MONSTERS[source.boss.monster].name) and not String(MonsterData.get_monster(source.boss.monster).name).begins_with("บอสโลก"), "the monster template itself is untouched")
	zone._tick_world_boss()
	check(zone._wboss == boss and _world_bosses(zone) == 1, "not a second one while it lives")
	# Its special moves (WorldBoss) and the world players that join in.
	var special := WorldBoss.of(boss)
	check(special != null and special.get_parent() == boss, "the world boss carries a WorldBoss node")
	if special != null:
		_specials(zone, boss, special)
		await _joiners(zone, boss, special)
	# Defeated by the hero: the day's flag, the gold, the rarity-3 piece, no respawn this
	# window. The kill also completes daily quests and achievements that pay gold of
	# their own: every payment is recorded and the bounty must be one of them.
	var paid: Array[int] = []
	var last := [int(Game.profile.gold)]
	var tally := func(total: int):
		paid.append(total - int(last[0]))
		last[0] = total
	Game.gold_changed.connect(tally)
	var gained: Array[Dictionary] = []
	var keep := func(item: Dictionary): gained.append(item)
	Game.item_gained.connect(keep)
	var banners: Array[String] = []
	var note := func(text: String): banners.append(text)
	zone.banner_requested.connect(note)
	var defeated: Array[StringName] = []
	if Game.has_signal("world_boss_defeated"):
		Game.connect("world_boss_defeated", func(z: StringName): defeated.append(z))
	var day := WorldEvents.day_of(WorldPresence.clock())
	var expected := WorldEvents.boss_gold(int(Game.profile.level))
	var bounty := WorldEvents.boss_jewels(int(Game.profile.level), int(Game.paragon().level))
	var had := {}
	for j in bounty:
		had[j] = Game.jewel_count(String(j))
	boss.take_hit(boss.hp, false, Color.WHITE, zone.hero)
	Game.gold_changed.disconnect(tally)
	Game.item_gained.disconnect(keep)
	zone.banner_requested.disconnect(note)
	check(boss.is_dead(), "the hero kills it")
	check(int(Game.profile.flags.get(WorldEvents.flag_key(day), 0)) == 1, "the day's window is spent (flag %s)" % WorldEvents.flag_key(day))
	check(paid.has(expected), "the bounty is paid (%s, expected %d)" % [str(paid), expected])
	var legend := gained.filter(func(i): return String(i.get("kind", "")) == "equip" and int(i.get("rarity", 0)) == WorldEvents.BOSS_DROP_RARITY)
	check(bounty.size() >= 3 and bounty.keys().all(func(j): return Game.jewel_count(String(j)) >= int(had[j]) + int(bounty[j])), "its jewels are in the bag (%s)" % str(bounty))
	check(legend.size() >= 1, "a rarity-%d piece lands in the bag (%d gained)" % [WorldEvents.BOSS_DROP_RARITY, gained.size()])
	check(not legend.is_empty() and Game.profile.inv.has(legend[0]), "the piece is in the bag")
	check(banners.any(func(b: String): return b.contains(String(source.name)) and b.begins_with("ปราบบอสโลก")), "the banner names the field (%s)" % str(banners))
	if Game.has_signal("world_boss_defeated"):
		check(defeated == [id], "Game.world_boss_defeated names the field (%s)" % str(defeated))
	else:
		print("  (Game.world_boss_defeated not there yet: skipped)")
	zone._tick_world_boss()
	check(_world_bosses(zone) == 0, "no second world boss in the same window")
	# The flag is a plain integer the save accepts.
	var raw := JSON.parse_string(Marshalls.base64_to_utf8(Game.export_code())) as Dictionary
	check(Game._valid_profile(raw), "a profile with the flag is valid")
	# Outside the window (and in another field) nothing spawns even with the flag gone.
	Game.profile.flags.erase(WorldEvents.flag_key(day))
	WorldPresence.clock_offset = thai(2026, 10, 28, 10, 0) - WorldPlayers.now()
	zone._tick_world_boss()
	check(_world_bosses(zone) == 0, "no world boss outside the window")
	WorldPresence.clock_offset = t0 - WorldPlayers.now()
	zone.zone_id = &"town"
	zone._tick_world_boss()
	check(_world_bosses(zone) == 0, "no world boss in another field")
	zone.zone_id = id
	zone._tick_world_boss()
	check(_world_bosses(zone) == 1, "a new window spawns it again")
	zone.queue_free()


## The special moves: a telegraph first, the hit inside it and not outside, the roar at
## 60% and the summons. The zone does not process, so the node is driven by hand.
func _specials(zone: Zone, boss: Mob, special: WorldBoss) -> void:
	var hero := zone.hero
	var max_hp := int(hero.stats.max_hp)
	hero.stats.dodge = 0.0
	hero.global_position = boss.global_position + Vector3(2.0, 0.3, 0.0)
	Game.profile.hp = max_hp
	check(special.telegraph.is_empty() and special._shapes.is_empty(), "no telegraph before the first move")
	special.tick(30.0)
	check(not special.telegraph.is_empty() and String(special.telegraph.kind) == "stomp", "the first move is telegraphed (%s)" % str(special.telegraph.get("kind", "")))
	check(special._shapes.size() >= 1 and special._shapes.all(func(s): return is_instance_valid(s) and s.is_inside_tree()), "the telegraph is drawn on the ground (%d shapes)" % special._shapes.size())
	check(special.inside(hero.global_position) and not special.inside(boss.global_position + Vector3(9.0, 0, 0)), "the stomp covers %.0f m round the boss" % WorldBoss.STOMP_RADIUS)
	check(boss._winding, "the boss stands still while it winds up")
	check(int(Game.profile.hp) == max_hp, "nothing lands during the telegraph")
	special.tick(1.0)
	check(not special.telegraph.is_empty() and int(Game.profile.hp) == max_hp, "1.0 s in: still winding up")
	special.tick(1.0)
	check(special.telegraph.is_empty() and special._shapes.is_empty() and special.specials == 1, "the stomp lands after %.1f s and the telegraph is gone" % WorldBoss.TELEGRAPH)
	var lost := max_hp - int(Game.profile.hp)
	check(lost >= int(max_hp * 0.25) and lost <= int(max_hp * 0.45), "the hero inside loses about 35%% of max HP (%d of %d)" % [lost, max_hp])
	check(not boss._winding, "the boss moves again")
	# Out of the circle: nothing.
	hero.global_position = boss.global_position + Vector3(12.0, 0.3, 0.0)
	Game.profile.hp = max_hp
	special.force_special("stomp")
	check(not special.inside(hero.global_position), "12 m away is outside the stomp")
	special.tick(2.0)
	check(special.specials == 2 and int(Game.profile.hp) == max_hp, "the hero outside takes nothing")
	# The beam points at the hero: a 3 m wide line, 18 m long.
	hero.global_position = boss.global_position + Vector3(10.0, 0.3, 0.0)
	special.force_special("beam")
	check(String(special.telegraph.kind) == "beam" and special.inside(hero.global_position), "the beam is aimed at the hero")
	check(not special.inside(hero.global_position + Vector3(0, 0, 2.0)) and special.inside(hero.global_position + Vector3(0, 0, 1.2)), "the beam is %.0f m wide" % WorldBoss.BEAM_WIDTH)
	check(special.inside(boss.global_position + Vector3(17.5, 0, 0)) and not special.inside(boss.global_position + Vector3(19.0, 0, 0)), "the beam is %.0f m long" % WorldBoss.BEAM_LENGTH)
	check(not special.inside(boss.global_position - Vector3(3.0, 0, 0)), "nothing behind the boss")
	var escape := special.escape_point(hero.global_position)
	check(not special.inside(escape) and is_equal_approx(Vector2(escape.x - hero.global_position.x, escape.z - hero.global_position.z).length(), 7.0), "the escape point is 7 m to the side, out of the beam")
	special.tick(2.0)
	check(special.specials == 3 and int(Game.profile.hp) < max_hp, "the beam hits the hero in the line")
	# One telegraph at a time.
	special.force_special("stomp")
	special.force_special("beam")
	check(String(special.telegraph.kind) == "stomp", "a second move waits for the first")
	special.tick(2.0)
	# The roar at 60% HP: the banner and a cycle 25% shorter.
	var banners: Array[String] = []
	var note := func(text: String): banners.append(text)
	zone.banner_requested.connect(note)
	check(special.phase == 0 and is_equal_approx(special._haste, 1.0), "no roar above 60%")
	boss.hp = int(float(boss.max_hp) * 0.59)
	special.tick(0.1)
	check(special.phase == 1 and is_equal_approx(special._haste, WorldBoss.ROAR_HASTE), "it roars at 60%% HP and the cycle shortens by 25%% (phase %d)" % special.phase)
	check(banners.has(WorldBoss.ROAR_TEXT), "the roar banner (%s)" % str(banners))
	special.tick(0.1)
	check(special.phase == 1, "one roar per threshold")
	boss.hp = int(float(boss.max_hp) * 0.29)
	special.tick(0.1)
	check(special.phase == 2 and is_equal_approx(special._haste, WorldBoss.ROAR_HASTE * WorldBoss.ROAR_HASTE), "the second roar at 30%")
	zone.banner_requested.disconnect(note)
	# The summons: three of the field's monsters at 60% HP.
	hero.global_position = boss.global_position + Vector3(12.0, 0.3, 0.0)
	special.force_special("summon")
	check(String(special.telegraph.kind) == "summon" and not special._shapes.is_empty(), "the summon is telegraphed too")
	special.tick(2.0)
	var adds: Array[Mob] = []
	for child in zone.get_children():
		var m := child as Mob
		if m and m.has_meta("world_boss_add"):
			adds.append(m)
	check(adds.size() == WorldBoss.SUMMON_COUNT, "%d monsters of the field join (%d)" % [WorldBoss.SUMMON_COUNT, adds.size()])
	var camp_ids: Array = []
	for camp in zone.data.camps:
		camp_ids.append_array(camp.monsters)
	check(adds.all(func(m: Mob): return camp_ids.has(m.monster_id) and m.hostile and not m.is_boss), "they are the field's regular monsters, hostile")
	check(adds.all(func(m: Mob): return m.hp == maxi(1, int(float(m.max_hp) * WorldBoss.SUMMON_HP))), "at 60% HP")
	for m in adds:
		m.queue_free()
	Game.profile.hp = max_hp


## World players hunting in the field: within 40 m the boss is their target, they shout
## about it (rate-limited), step out of a telegraph and take a flat hit when they stay.
func _joiners(zone: Zone, boss: Mob, special: WorldBoss) -> void:
	var i := WorldPlayers.first_of(&"warrior")
	var m := WorldPlayers.member(i)
	var p := FieldPlayer.new()
	p.setup_world(i, m, zone.hero, zone)
	zone.add_child(p)
	p.global_position = boss.global_position + Vector3(8.0, 0.3, 0.0)
	await get_tree().process_frame
	check(p.is_in_group("world_players") and not p.party_mode and not p._camp.is_empty(), "a world player hunts in the field")
	var chat: Array = []
	var hear := func(speaker: String, text: String, _color: Color): chat.append([speaker, text])
	Game.world_chat.connect(hear)
	p._shout_at = 0.0
	check(p._pick_target() == boss, "within 40 m it goes for the world boss")
	check(chat.size() == 1 and String(chat[0][0]) == String(m.name) and WorldEvents.BOSS_SHOUTS.has(String(chat[0][1])), "it shouts about it in the world chat (%s)" % str(chat))
	check(is_instance_valid(p._bubble) and WorldEvents.BOSS_SHOUTS.has(String(p._bubble.get_meta("said"))), "and over its head")
	p._pick_target()
	p._pick_target()
	check(chat.size() == 1 and p._shout_at >= Time.get_ticks_msec() * 0.001 + WorldEvents.BOSS_SHOUT_GAP - 1.0, "one shout per 30 s")
	Game.world_chat.disconnect(hear)
	p.global_position = boss.global_position + Vector3(WorldEvents.BOSS_JOIN_RANGE + 6.0, 0.3, 0.0)
	check(p._pick_target() != boss, "too far away it keeps to its camp")
	# Inside a telegraph it steps out, 7 m perpendicular; staying in, it takes a flat hit.
	p.global_position = boss.global_position + Vector3(2.0, 0.3, 0.0)
	check(not p._dodge_world_boss(0.016).is_finite(), "nothing to dodge without a telegraph")
	special.force_special("stomp")
	var step := p._dodge_world_boss(0.016)
	check(step.is_finite() and step.length() > 1.0 and p._dodge_to.is_finite(), "inside the stomp it steps out")
	check(not special.inside(p._dodge_to) and is_equal_approx(Vector2(p._dodge_to.x - p.global_position.x, p._dodge_to.z - p.global_position.z).length(), 7.0), "to a spot 7 m out of the circle")
	check(step.normalized().dot((p._dodge_to - p.global_position).normalized()) > 0.95, "walking that way")
	p.stats.dodge = 0.0
	var hp_before := p.hp
	special.tick(2.0)
	check(p.hp < hp_before, "a world player still inside takes a hit (%d -> %d)" % [hp_before, p.hp])
	check(not p._dodge_world_boss(0.016).is_finite() and not p._dodge_to.is_finite(), "the dodge is over with the telegraph")
	p.queue_free()
	await get_tree().process_frame


func _world_bosses(zone: Zone) -> int:
	var n := 0
	for child in zone.get_children():
		var mob := child as Mob
		if mob and mob.has_meta("world_boss") and not mob.is_dead():
			n += 1
	return n
