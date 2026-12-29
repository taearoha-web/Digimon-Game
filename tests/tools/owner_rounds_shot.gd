extends Node
## Pictures of the special guild war rounds on a phone in landscape: the owner's page
## (OwnerRoundsView) and the guild war desk with an opened round in its schedule. The server is
## a stand-in that only answers.
##   xvfb-run -a -s "-screen 0 1600x737x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/owner_rounds_shot.tscn -- <out.png> [<desk.png>]
class Desk:
	extends RefCounted
	var opened: Array = []
	func send(_method: String, path: String, body: String) -> int:
		if path == LeagueRounds.API_OPEN:
			opened.append(int(JSON.parse_string(body).at))
		return 1
	func poll(_id: int) -> String:
		return JSON.stringify({"status": 200, "body": JSON.stringify({"ok": true, "owner": true, "rounds": opened, "now": int(LeagueRounds.now())})})


func _shot(path: String) -> void:
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("SHOT ", path)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	get_window().size = Vector2i(1600, 737)
	LeagueRounds.persist = false
	LeagueRounds.reset()
	var day := WorldEvents.day_of(float(GuildLeague.LEAGUE_START)) + 16
	WorldPresence.clock_offset = float(GuildLeague.own_slot(day, 1) - 95 * 60) + 7.0 - WorldPlayers.now()
	Game.new_profile(&"lancer", "เจ้าของเกม", FaceKit.default_look())
	Game.profile.level = 100
	Game.join_guild(WorldPlayers.ALPHA)
	var server := Desk.new()
	var six := GuildLeague.own_slot(day, 1)
	server.opened = [six - 45 * 60, GuildLeague.own_slot(day + 1, 0) + 3 * 3600]
	LeagueRounds.transport = server
	LeagueRounds.owner = true
	LeagueRounds.set_opened(server.opened, 0.0, float(six) + 8.0 * 86400.0)
	var screen := GuildWarScreen.new()
	add_child(screen)
	screen.open_lobby()
	if args.size() > 1:
		await _shot(args[1])
	screen.open_owner()
	await get_tree().process_frame
	var page := screen.find_child("OwnerRounds", true, false)
	page._own_time(six + 75 * 60)
	if args.size() > 0:
		await _shot(args[0])
		page.open()
		LeagueRounds.poll()
		await _shot(args[0].get_basename() + "_opened.png")
		page._own_time(six + 86400 + 20 * 60)
		page.say(page.refusal({"code": "offline"}, LeagueRounds.server_now()))
		await _shot(args[0].get_basename() + "_refused.png")
	get_tree().quit()
