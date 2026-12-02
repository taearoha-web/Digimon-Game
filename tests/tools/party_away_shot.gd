extends Node
var main: Node
const DAY := 86400.0
static func _t(days: float) -> float:
	return float(WorldPlayers.START_UNIX) + days * DAY

## Two members whose trips come due soon, one that will come back and one that will not
## (Game.FORGE_BACK's roll), each online for a while yet: [[i, t], [i, t]] or [].
func _members_due() -> Array:
	var t := WorldPlayers.now()
	while t < WorldPlayers.now() + 3.0 * DAY:
		var found := {}
		# (The fixed roster: the newcomers come and go with the roster read.)
		for i in WorldPlayers.ROSTER.size():
			if WorldPlayers.in_town_style(i) or not WorldParties.party_of(i, t).is_empty() or WorldPlayers.level_at(i, t) < 100:
				continue
			var s := WorldPlayers.session_at(i, t)
			if s.is_empty() or float(s[1]) - t < 3600.0 or WorldPlayers.on_forge_trip(i, t):
				continue
			var w := WorldPlayers.work_at(i, t)
			var start := WorldGear.forge_hold(i, w)
			if start - w > 2.0 or start - w < 0.01:
				continue
			var trip := int(WorldGear.forge_trip_at(i, start)[0])
			var back := hash("forge_back|%s|%d" % [WorldPlayers.entry(i).name, trip]) % 100 < Game.FORGE_BACK
			if not found.has(back):
				found[back] = [i, t]
			if found.size() == 2:
				return [found[true], found[false]]
		t += 1800.0
	return []



func _ready() -> void:
	var out := "user://party_away.png"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		out = args[0]
	WorldPlayers.clear_bonus()
	var due := _members_due()
	var away_i: int = due[0][0]
	var stay_i: int = due[1][0]
	var t0: float = due[0][1]
	WorldPresence.enabled = true
	GameSettings.show_world_players = true
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	Game.new_profile(&"warrior", "ForgeQA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.profile.party = []
	Game.playing = true
	WorldPresence.clock_offset = t0 - WorldPlayers.now()
	await main.go(WorldPlayers.hunting_zone(100, 0), true)
	await get_tree().create_timer(0.5).timeout
	Game.party_invite(away_i, true)
	Game.party_invite(stay_i, true)
	await get_tree().create_timer(0.5).timeout
	var t := WorldPresence.clock()
	var s := WorldPlayers.state(away_i, t)
	for k in 60:
		WorldPlayers.add_exp(away_i, 50000.0, int(s.level), int(s.stars))
	Game.party_refresh(t)
	print("away %s dim %s / stay away %s" % [Game.party_away(away_i), Game.party_dimmed(away_i), Game.party_away(stay_i)])
	await get_tree().create_timer(2.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out)
	print("saved ", out)
	get_tree().quit()
