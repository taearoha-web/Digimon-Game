extends Node
## Prints what a hero would read in the chat of a busy evening, for a person to read through:
## the world, guild and party chats of the world players (WorldPresence.chat_tick) on a stopped
## world clock that moves with the chat's. Environment: EVENING_AT (unix time, default Christmas
## Eve 2026 19:20 Thai), EVENING_LINES (default 300), EVENING_SEED.
##   godot --headless --path . res://tests/tools/chat_evening.tscn

var said: Array = []


func _ready() -> void:
	WorldPlayers.persist = false
	BossWorld.ai_mode = 1
	seed(int(OS.get_environment("EVENING_SEED")) if OS.get_environment("EVENING_SEED") != "" else 5)
	var t0 := float(OS.get_environment("EVENING_AT")) if OS.get_environment("EVENING_AT") != "" else 1798114800.0
	var want := int(OS.get_environment("EVENING_LINES")) if OS.get_environment("EVENING_LINES") != "" else 300
	Game.new_profile(&"mage", "คนอ่าน", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.flags[Game.GUILD_FLAG] = WorldPlayers.NEVERDIE
	WorldPresence.clock_offset = t0 - WorldPlayers.now()
	WorldPresence.chat_clock_override = 1000.0
	if OS.get_environment("EVENING_DUMP") != "":
		_dump(t0)
	Game.world_chat.connect(func(who: String, text: String, _c: Color): said.append([WorldPresence.chat_clock_override, "โลก", who, text]))
	Game.channel_chat.connect(func(ch: String, who: String, text: String, _c: Color): said.append([WorldPresence.chat_clock_override, ch, who, text]))
	var presence := WorldPresence.new()
	var read_at := -INF
	var secs := 0.0
	var took: Array[int] = []
	var slow: Array[String] = []
	while said.size() < want and secs < 7200.0:
		if secs - read_at >= 60.0:
			read_at = secs
			WorldPresence.clock_offset = t0 + secs - WorldPlayers.now()
			presence._online.clear()
			for i in WorldPlayers.size():
				var s := WorldPlayers.state(i, t0 + secs)
				if bool(s.online):
					presence._online.append(s)
			if Game.world_party.is_empty():
				var team: Array[int] = []
				for s in presence._online:
					if String(s.doing) == "hunt" and team.size() < 3:
						team.append(int(s.index))
				Game.world_party.assign(team)
		secs += 0.25
		WorldPresence.chat_clock_override += 0.25
		# (what the game's frames do between two of these ticks)
		for n in 15:
			WorldGear.warm(WorldPresence.clock(), WorldPresence.WARM_USEC)
		var began := Time.get_ticks_usec()
		presence.chat_tick(0.25)
		took.append(Time.get_ticks_usec() - began)
		if took[-1] > 30000:
			slow.append("%.1f:%dms" % [secs, took[-1] / 1000])
	print("CHAT EVENING: %d lines in %.1f minutes (%.1f a minute)" % [said.size(), secs / 60.0, said.size() / maxf(0.1, secs / 60.0)])
	var sum: int = took.reduce(func(a, b): return a + b, 0)
	took.sort()
	print("  a chat tick: %d usec on average, 99%% under %d, the longest %d (%d ticks)" % [
		sum / took.size(), took[took.size() * 99 / 100], took[-1], took.size()])
	print("  ticks over 30 ms (second:ms): ", ", ".join(slow))
	for ch in ["โลก", "guild", "party"]:
		print("  %s: %.1f a minute" % [ch, said.filter(func(x): return x[1] == ch).size() / maxf(0.1, secs / 60.0)])
	for x in said:
		print("%6.1f %s| %s: %s" % [float(x[0]) - 1000.0, {"โลก": "", "guild": "[กิลด์] ", "party": "[ตี้] "}[x[1]], x[2], x[3]])
	presence.free()
	get_tree().quit(0)


func _dump(t: float) -> void:
	for z in ZoneData.ZONES:
		var d: Dictionary = ZoneData.ZONES[z]
		print(z, " | ", d.get("name"), " | lv ", d.get("level"), " star ", d.get("star", 0), " gear ", d.get("gear_star", 0), " boss ", d.get("boss", {}).get("monster", ""), " ", d.get("boss", {}).get("respawn", ""), " w ", d.get("weather", ""), " prev ", d.get("prev", ""), " chat ", ChatLexicon.zones.has(z))
	var by := {}
	var n := 0
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if not s.online:
			continue
		n += 1
		for key in [s.doing, ("s%d" % (int(s.stars) / 50 * 50)) if int(s.level) >= 100 else "l%d" % (int(s.level) / 10 * 10), "P:" + String(s.place), "V:" + String(s.get("voice", ""))]:
			by[key] = int(by.get(key, 0)) + 1
		if n in [1, 20, 50]:
			print(s)
			print(WorldGear.gear(i, t))
			print(WorldGear.events(i, t - ChatThreads.window(), t))
	print(n, " online of ", WorldPlayers.size(), " ", by)
	for cls in [&"parasol", &"mage"]:
		for sk in ClassData.get_class_data(cls).get("skills", []):
			print(sk.id, " ", sk.name, " lv", sk.get("level", 0), " tier ", sk.get("tier", 0), " star ", sk.get("star", 0), " ", sk.get("shape", ""), " ", sk.get("beam", ""))
	print(ClassRoles.line(&"parasol"), " / ", ClassRoles.summary([&"parasol"]))
	print(StatBuild.main_stat(&"mage"), StatBuild.main_stat(&"archer"))
	print(BossWorld.state(&"meadow", t))
