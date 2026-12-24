extends Node
## What the once-a-week reads cost on a cold world, in one go (milliseconds).
func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	var a := OS.get_cmdline_user_args()
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + float(a[0]) * 86400.0 - WorldPlayers.now()
	WorldPresence.enabled = true
	Game.new_profile(&"mage", "Cold")
	var t := WorldPresence.clock()
	var w := MazeWar.week_of(t)
	for what in a[1].split(","):
		var t0 := Time.get_ticks_usec()
		var out: Variant = null
		match what:
			"champion": out = MazeWar.champion(w - 1)
			"champion2": out = MazeWar.champion(w - 2)
			"settle": MazeCrown.settle()
			"league": out = GuildLeague.tick()
			"wings": out = LegendWings.tick()
			"paced": out = _paced(w - 1)
			"say": out = [MazeWar.champion(w - 1), GuildLeague.announce_lines(GuildLeague.week_of(t) - 1, []), GuildLeague.table(GuildLeague.week_of(t) - 1, []).map(func(r): return [r.g, r.points, r.kills, r.captures]), MazeWar.standings(w - 1, MazeWar.week_end(w - 1)).size()]
			"table": out = GuildLeague.table(GuildLeague.week_of(t), []).size()
		print("COLD day %s %s %.0f ms %s" % [a[0], what, (Time.get_ticks_usec() - t0) / 1000.0, str(out).left(4000 if what == "say" else 400)])
	get_tree().quit()


## The game's own warm-ups a frame at a time until the week can be told: how many frames,
## and the longest one's work.
func _paced(week: int) -> String:
	var worst := 0
	var n := 0
	var total := 0
	MazeWar.pace_mode = 1
	MazeCrown.settle()
	if not (GuildLeague as Script).has_method("warm_power"):
		return "-"
	while not (MazeWar.champion_ready(week) and GuildLeague.ready()):
		var t0 := Time.get_ticks_usec()
		MazeWar.warm(1500)
		GuildLeague.warm_power(1000)
		var us := Time.get_ticks_usec() - t0
		worst = maxi(worst, us)
		total += us
		n += 1
	var t1 := Time.get_ticks_usec()
	MazeCrown.settle()
	var a := Time.get_ticks_usec() - t1
	t1 = Time.get_ticks_usec()
	GuildLeague.tick()
	return "%d frames, %.1f ms the longest, %.0f ms in all; then settle %.1f ms, league tick %.1f ms" % [n, worst / 1000.0, total / 1000.0, a / 1000.0, (Time.get_ticks_usec() - t1) / 1000.0]
