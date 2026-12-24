extends "res://tests/integration/ui_reopen_leak_test.gd"
## The world around its opening (WorldPlayers.START_UNIX), with the real functions and the
## real screens: an hour before it (a look ahead, Game.early_entry), a minute, an hour, a day and
## three days after. At each of them every clock-driven table is worked out (world players,
## league, castle, maze, bosses, fox, dragon, golden monsters, dungeon board, stalls, guild
## halls, dragon hunt, Christmas), the chat's answers are read and every menu page and screen
## is opened in town. Nothing may be left of an older world, nobody may be ahead of the time
## played, and no text may name a round, king or champion that has not been.
##   godot --headless --path . res://tests/integration/world_opening_test.tscn [-- texts.txt]
## With a file name every text shown is written to it, to read.
const MOMENTS := [["1 h before", -3600.0], ["1 min after", 60.0], ["1 h after", 3600.0], ["1 day after", 86400.0], ["3 days after", 3.0 * 86400.0]]
const ASKED := ["ใครเป็นราชาปราสาท", "ศึกกิลด์วันนี้กี่โมง", "กิลด์ไหนเก่งสุด", "ใครอันดับ 1 เขาวงกต", "บอสตัวไหนเกิดแล้ว", "จิ้งจอกเก้าหางมากี่โมง", "วันนี้มีกิจกรรมอะไร",
	"ล่ามังกรเมื่อไหร่", "คริสต์มาสมีอะไร", "เลเวลเท่าไหร่แล้ว", "ใส่อะไรอยู่", "เซิร์ฟเปิดเมื่อไหร่", "ปีใหม่มีอะไรบ้าง", "มอนทองคำอยู่ไหน"]

var texts: PackedStringArray = []
var open := float(WorldPlayers.START_UNIX)


func _ready() -> void:
	GameSettings.load_settings()
	Game.early_entry = true
	WorldPlayers.reset_roster()
	for i in range(1, Game.SLOT_COUNT + 1):
		Game.delete_save(i)
	WorldPresence.clock_offset = open - 7200.0 - WorldPlayers.now()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await _frames(3)
	Game.slot = 1
	Game.new_profile(&"warrior", "First", FaceKit.default_look())
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	await main.go(&"town", true)
	for m in MOMENTS:
		await _moment(String(m[0]), float(m[1]))
	Game.delete_save(1)
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		var file := FileAccess.open(args[0], FileAccess.WRITE)
		file.store_string("\n".join(texts))
	print("WORLD OPENING: %s | %d checks, %d failures" % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	get_tree().quit(1 if failures.size() > 0 else 0)


func _moment(label: String, after: float) -> void:
	var t := open + after
	WorldPresence.clock_offset = t - WorldPlayers.now()
	texts.append("\n######## %s" % label)
	var t0 := Time.get_ticks_msec()
	_players(label, t, after)
	_league(label, t)
	_maze(label, t)
	_world(label, t)
	_chat(label, t)
	await _screens_at(label)
	print("%s: %d ms" % [label, Time.get_ticks_msec() - t0])


func _players(label: String, t: float, after: float) -> void:
	WorldPlayers.ensure_until(t)
	var online := 0
	var top := 0
	var best := ""
	var guilds := {}
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		var stars := int(s.get("stars", 0))
		if bool(s.online):
			online += 1
			check(after >= 0.0, "%s: %s is online before the opening" % [label, s.name])
		if int(s.level) + stars > top:
			top = int(s.level) + stars
			best = "%s Lv.%d ★%d" % [s.name, int(s.level), stars]
		if int(s.guild) != 0:
			guilds[int(s.guild)] = int(guilds.get(int(s.guild), 0)) + 1
		for e in WorldGear.events(i, open - 30.0 * 86400.0, t):
			check(float(e.get("t", e.get("at", open))) >= open, "%s: news of %s from before the opening (%s)" % [label, s.name, e])
		if after < 0.0:
			check(int(s.level) == 1, "%s: %s is Lv.%d" % [label, s.name, int(s.level)])
		if after <= 60.0:
			check(int(s.level) <= 10 and stars == 0 and int(s.guild) == 0 and int(WorldGear.gear(i, t).get("set_pieces", 0)) == 0, "%s: %s is far ahead of the time played (Lv.%d ★%d, guild %d)" % [label, s.name, int(s.level), stars, int(s.guild)])
	texts.append("players %d | online %d | best %s | in guilds %s" % [WorldPlayers.size(), online, best, guilds])
	check(after < 3600.0 or online > 0, "%s: somebody is online (%d)" % [label, online])


func _league(label: String, t: float) -> void:
	var w := GuildLeague.week_of(t)
	var real := GuildLeague.real_wars(w)
	var last := GuildLeague.last_ended(t)
	var table: Array = GuildLeague.table(w, real)
	texts.append("league: next %s | last ended %d | holder %d | champion %d | emperor %d | chip \"%s\"" % [Time.get_datetime_string_from_unix_time(GuildLeague.next_slot(t) + WorldPlayers.TZ), last, GuildLeague.holder(w, real), GuildLeague.champion_now(t), GuildLeague.emperor_now(t), GuildLeague.chip_text(t)])
	texts.append("table: %s" % str(table))
	var fought := t >= float(GuildLeague.LEAGUE_START + 1200)
	if not fought:
		check(GuildLeague.holder(w, real) == 0 and GuildLeague.champion_now(t) == 0 and GuildLeague.emperor_now(t) == 0, "%s: no holder or champion before the first round" % label)
		check(table.all(func(row: Dictionary) -> bool: return int(row.get("points", 0)) == 0), "%s: no league points yet (%s)" % [label, table])
	for g in GuildLeague.ids():
		var hall: Dictionary = GuildHallData.trophies(g, t)
		texts.append("hall %d: %s | place %d | %s | %s" % [g, hall, GuildHallData.placement(g, t), GuildHallData.war_text(t), GuildHallData.buff_text(g, t)])
		check(fought or hall.values().all(func(v: Variant) -> bool: return not (v is int or v is float) or int(v) == 0), "%s: guild %d has a trophy already (%s)" % [label, g, hall])
		GuildHallData.roster(g, t)
		GuildHallData.trophy_lines(g, t)
		GuildHallData.mates(g, t)


func _maze(label: String, t: float) -> void:
	MazeWar.ai_mode = 1
	var w := MazeWar.week_of(t)
	var rows: Array = MazeWar.standings(w, t)
	texts.append("maze: week %d (%s) left %s | first %s | last champion %s | champions %d" % [w, MazeWar.week_text(w), MazeWar.left_text(t), str(rows[0]) if not rows.is_empty() else "-", MazeWar.champion(w - 1), MazeWar.champions().size()])
	check(MazeWar.week_end(w - 1) > open or MazeWar.champion(w - 1).is_empty() and MazeWar.champions().is_empty(), "%s: no maze champion of an older week" % label)
	check(t >= open + 60.0 or rows.is_empty() or int(rows[0].get("kills", 0)) == 0, "%s: a maze board already" % label)
	MazeWar.ai_mode = -1


func _world(label: String, t: float) -> void:
	for z in BossWorld.zones():
		var s := BossWorld.state(z, t)
		check(float(s.killed_at) <= 0.0 or float(s.killed_at) >= open, "%s: the boss of %s fell before the opening (%s)" % [label, z, s])
	texts.append("bosses fallen lately: %s" % str(BossWorld.recent(t).size()))
	texts.append("events: %s | next %s" % [WorldEvents.describe(t), str(WorldEvents.next_event(t))])
	for line in WorldEvents.chip_lines(t):
		texts.append("chip: %s" % str(line))
	texts.append("fox: %s | %s | dragon: %s | golden: %s" % [FoxShrineData.state_text(t), FoxShrineData.warp_text(t), WorldEvents.rare_text(t), str(WorldEvents.golden_now(t))])
	texts.append("dungeon board: %s" % str(DungeonRanking.board()).left(400))
	texts.append("hunt: %s | christmas %s %s" % [ChatFacts.dragon_hunt(t), Christmas.on(t), Christmas.chip_text(t)])
	for i in mini(WorldPlayers.size(), 40):
		StallStock.stock(i, t)
		StallStock.announcement(i, t)


func _chat(label: String, t: float) -> void:
	var asked := 0
	for i in WorldPlayers.size():
		if asked >= 3:
			break
		if t >= open + 3000.0 and not bool(WorldPlayers.state(i, t).online):
			continue
		asked += 1
		for q in ASKED:
			var said := ChatBrain.reply(main.ai_chat.request_body(i, q, "world"))
			texts.append("%s: %s -> %s" % [WorldPlayers.entry(i).name, q, said.get("reply", "")])
			check(String(said.get("reply", "")) != "", "%s: no answer to %s" % [label, q])


func _screens_at(label: String) -> void:
	var screens := _screens()
	for id in screens:
		if String(id) in ["menu:all tabs"]:
			continue
		await (screens[id] as Callable).call()
	for pair in [[main.guild_screen, "open_screen"], [main.guild_screen, "open_roster"], [main.guild_screen, "open_quests"], [main.guild_screen, "open_league"], [main.guildwar_screen, "open_lobby"], [main.registry, "open_screen"], [main.raid_screen, "open_lobby"],
			[main.dungeon_screen, "open_lobby"], [main.warp, "open_warp"]]:
		var screen: Node = pair[0]
		screen.call(pair[1])
		await _frames(2)
		texts.append("== %s %s: %s" % [label, pair[1], _read(screen)])
		if screen.has_method("close_screen"):
			screen.call("close_screen")
		else:
			main.warp.close_warp()
		await _frames(2)
	for tab in GameMenu.TABS + GameMenu.EVENT_PAGES:
		main.menu.open_menu(StringName(tab[0]))
		await _frames(2)
		texts.append("== %s menu %s: %s" % [label, tab[0], _read(main.menu)])
	main.menu.close_menu()
	await _frames(2)


## Every text a screen shows now, one after another.
func _read(root: Node) -> String:
	var out: PackedStringArray = []
	for node in root.find_children("*", "Control", true, false):
		if not (node as Control).is_visible_in_tree():
			continue
		var said := ""
		if node is RichTextLabel:
			said = (node as RichTextLabel).get_parsed_text()
		elif node is Label or node is Button:
			said = String(node.get("text"))
		if said.strip_edges() != "":
			out.append(said.replace("\n", " / "))
	return " · ".join(out)
