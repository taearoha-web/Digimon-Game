extends "res://tests/tools/mode_soak.gd"
## Hours in one map without leaving it (auto hunting with a crowd round the hero): nothing
## is released by a map change here, so whatever a map collects while it is played shows.
## The world players' clock runs along with the fast-forward; every `every` seconds of play
## the counts, and the containers and node kinds that grew since the last look.
##   godot --headless --path . res://tests/tools/long_stay.tscn -- [zone] [play seconds] [time scale] [class] [every]
## TOON_WORLD_PLAYERS=1 for the crowd.
const Census := preload("res://tests/tools/growth_census.gd")


func _process(delta: float) -> void:
	if Engine.time_scale > 1.0:
		WorldPresence.clock_offset += delta * (1.0 - 1.0 / Engine.time_scale)


func _ready() -> void:
	WorldPlayers.persist = false
	var args := OS.get_cmdline_user_args()
	var zone_id := StringName(args[0]) if args.size() > 0 else &"meadow"
	var total := float(args[1]) if args.size() > 1 else 3600.0
	var speed := float(args[2]) if args.size() > 2 else 8.0
	family = StringName(args[3]) if args.size() > 3 else &"warrior"
	var every := float(args[4]) if args.size() > 4 else 600.0
	GameSettings.load_settings()
	GameSettings.quality = 2
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	Game.delete_save()
	Game.new_profile(family, "Long stay", FaceKit.default_look())
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	_make_endgame_hero()
	await main.go(zone_id, true)
	await _wait(1.0)
	Housekeeping.enabled = OS.get_environment("TOON_NO_TIDY") == ""
	Engine.time_scale = speed
	var started := GameClock.now()
	var next := 60.0
	var was := {}
	var hero: Hero = main.zone.hero
	if not main.zone._camps.is_empty():
		var camp: Dictionary = main.zone._camps[0]
		hero.global_position = Vector3(camp.pos.x, 0.2, camp.pos.y)
	while GameClock.now() - started < total:
		await _wait(1.0)
		if not hero.auto and not hero.is_dead():
			hero.set_auto(true)
		if hero.mount == null and not hero.is_dead() and hero.can_ride_here():
			hero.ride(true)
		Game.profile.hp = int(hero.stats.max_hp)
		Game.profile.mp = int(hero.stats.max_mp)
		if Game.inventory_free() < 5:
			Game.profile.inv = Game.profile.inv.slice(0, 4)
		if GameClock.now() - started < next:
			continue
		next += every
		var now := {"static": Census.statics(), "members": Census.members(get_tree().root), "kinds": Census.kinds(get_tree().root), "listeners": Census.listeners(get_tree()), "refs": Census.refs(get_tree().root)}
		print("AT %.0f s, kills %d, budget %s" % [GameClock.now() - started, int(Game.profile.kills), VfxBudget.counters()])
		_sample("stay")
		print("TIDY %d sweeps, peak %d us, put off %s, last: %s" % [Housekeeping.sweeps, Housekeeping.peak_usec, Housekeeping.waits, Housekeeping.last_line])
		for part in now if not was.is_empty() else {}:
			for line in Census.grown(was[part], now[part], {"static": 8, "members": 16, "kinds": 6, "listeners": 1, "refs": 4}[part]):
				print("GREW %s: %s" % [part, line])
		was = now
	await _what_holds()
	print("LONG STAY done")
	get_tree().quit()


## What each static cache holds at the end (static memory given back as it is emptied; the
## map goes first, so only what the caches alone keep alive counts).
func _what_holds() -> void:
	Engine.time_scale = 1.0
	main._clear_zone()
	for i in 5:
		await get_tree().process_frame
	main.process_mode = Node.PROCESS_MODE_DISABLED
	print("HELD map left: %.1f MB" % (Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0))
	for path in Census._all_scripts():
		if not ResourceLoader.has_cached(path):
			continue
		var script := load(path) as GDScript
		if script == null:
			continue
		for info in script.get_property_list():
			var name := String(info.name)
			var value: Variant = script.get(name) if not name.begins_with("script/") else null
			if not (value is Dictionary or value is Array) or value.is_read_only() or value.is_empty():
				continue
			var n: int = value.size()
			var was := Performance.get_monitor(Performance.MEMORY_STATIC)
			value.clear()
			value = null
			await get_tree().process_frame
			var gave := (was - Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0
			if gave > 0.2:
				print("HELD %6.1f MB  %s:%s (%d)" % [gave, path.trim_prefix("res://"), name, n])
	print("HELD all caches empty: %.1f MB" % (Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0))
