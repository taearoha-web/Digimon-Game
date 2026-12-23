extends Node
## The way back into a cut-off guild war at the start of play (headless, the real main
## scene): the hero picked on the title screen gets the card before any map is built (the
## castle, the falls, the party, the time left); its button goes straight into the same war,
## "ไว้ทีหลัง" goes on to the village with the war still waiting at the desk; no card when
## there is no war or its time is out, and the card closes itself when the time runs out.
## godot --headless --path . res://tests/integration/war_return_test.tscn
## With a folder as argument (-- DIR, under a display) it saves pictures of the card.
var failures: Array[String] = []
var checks := 0
var main: Node
var said: Array[String] = []


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("FAIL: ", message)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	Game.toast.connect(func(text: String, _kind: StringName): said.append(text))
	Game.slot = 1
	Game.new_profile(&"warrior", "GW")
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.profile["paragon"] = {"level": 200, "exp": 0, "points": 0, "spent": 0, "tree": StarTree.auto(200, "บุก")}
	Game.profile.hp = Game.stats_now().max_hp
	Game.join_guild(WorldPlayers.ALPHA)
	var at := GuildLeague.slot_start(WorldEvents.day_of(float(WorldPlayers.START_UNIX) + 20.0 * 86400.0), 0)
	WorldPresence.clock_offset = float(at) + 60.0 - WorldPlayers.now()
	# A war of four guilds, the castle ours, dropped in the middle.
	var league := GuildLeague.enter_match()
	Game.guildwar_league = league
	for c in GuildWarScreen.war_mates(Game.guild(), float(at)).slice(4, 8):
		Game.guildwar_party_picks.append(String(c.name))
	Game.guildwar_party_chosen = true
	Game.current_zone = &"guildwar"
	var zone := Zone.new()
	zone.zone_id = &"guildwar"
	add_child(zone)
	var m: GuildWarMatch = zone.gw_match
	m._timer = 0.05
	await _frames(6)
	for f in m.all_fighters():
		f.set_physics_process(false)
	m.set_process(false)
	for g in m.gates:
		g.set_broken_quietly()
	m._update_breakable()
	m.score.assign([31, 24, 18, 9])
	m.capture = {"team": GuildFighter.TEAM_ALLY, "who": zone.hero, "progress": GuildWarMatch.CAPTURE_TIME, "paused": false}
	m._complete_capture()
	var stood := SiegeArena.on_floor(SiegeArena.gate_front(1, 0) + Vector3(2.0, 0, 3.0), 0.3)
	zone.hero.global_position = stood
	m.time_left = 754.0
	m.hero_kills = 12
	m.hero_deaths = 3
	m.save_checkpoint()
	var party := m.hero_party_members().map(func(f): return String(f.member.name))
	check(Game.save(), "the war is saved")
	zone.queue_free()
	await _frames(3)
	_forget()

	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await _frames(3)
	check(main.title_screen != null and _card() == null, "the title first")

	# Straight back.
	main._continue(1)
	await _frames(4)
	var card := _card()
	check(card != null and main.zone == null and Game.current_zone == &"town", "the hero picked: the card, before any map is built")
	if card == null:
		_finish()
		return
	var texts := _texts(card)
	for want in ["สงครามกิลด์ยังไม่จบ!", "กิลด์ของคุณครองปราสาทอยู่!", "ล้มได้ 31", "ล้มได้ 24", "ล้มได้ 18", "ล้มได้ 9", "เหลือเวลารบ 12:34 นาที", "คุณล้มศัตรู 12 คน · ถูกล้ม 3 ครั้ง (นับต่อจากเดิม)", "คุณ"] + party:
		check(texts.has(String(want)), "the card says %s" % want)
	check(texts.any(func(t: String): return t.begins_with("กลับเข้าได้อีก 9:5") or t.begins_with("กลับเข้าได้อีก 10:00")), "and how long the war waits (%s)" % [texts])
	await _frames(3)
	var view := (card.find_child("Card", true, false) as Control).get_viewport_rect()
	for name in ["Card", "Back", "Later"]:
		var box := (card.find_child(name, true, false) as Control).get_global_rect()
		check(view.encloses(box), "%s is on the screen (%s in %s)" % [name, box, view])
	check((card.find_child("Back", true, false) as Control).size.y >= 80.0, "the button is a thumb's size")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		await _pictures(String(args[0]))
		_finish()
		return
	# Nearly out of time: a yes in time stays in time while the map loads.
	Game.profile.flags["gw_r_at"] = int(Time.get_unix_time_from_system()) - Game.GW_CKPT_LIFETIME + 3
	(card.find_child("Back", true, false) as Button).pressed.emit()
	check(Game.guildwar_rejoin_left() > 590, "a yes holds the war open")
	await _arrive()
	check(_card() == null and main.zone != null and main.zone.zone_id == &"guildwar", "yes: straight into the war")
	var bm: GuildWarMatch = main.zone.gw_match
	check(bm != null and bm.resumed and bm.castle_owner == GuildFighter.TEAM_ALLY and bm.score == [31, 24, 18, 9] and bm.hero_kills == 12 and bm.hero_deaths == 3, "the very same war (%s)" % [bm.score if bm != null else []])
	var now := bm.hero_party_members().map(func(f): return String(f.member.name))
	party.sort()
	now.sort()
	check(now == party and party.size() == 4, "with the same party (%s)" % [now])
	check(Vector2(main.zone.hero.global_position.x - stood.x, main.zone.hero.global_position.z - stood.z).length() < 1.5, "where the hero stood (%s, %s)" % [main.zone.hero.global_position, stood])
	check(main.hud.visible and not get_tree().paused, "the HUD is up, the game runs")
	bm.save_checkpoint()
	check(Game.save(), "saved again")

	# Not now: the village, and the war still waits at the desk.
	main._show_title()
	await _frames(4)
	_forget()
	said.clear()
	main._continue(1)
	await _frames(4)
	card = _card()
	check(card != null, "dropped again: the card again")
	if card != null:
		(card.find_child("Later", true, false) as Button).pressed.emit()
	await _arrive()
	check(main.zone != null and main.zone.zone_id == &"town" and _card() == null, "not now: the village")
	check(Game.guildwar_rejoin_left() > 0 and not Game.guildwar_resuming, "the war still waits")
	check(said.any(func(t: String): return t.contains("ผู้บัญชาการสงครามกิลด์")), "and the hero is told where (%s)" % [said])
	main.guildwar_screen.open_lobby()
	await _frames(2)
	check(main.guildwar_screen.find_child("ResumeWar", true, false) != null, "the desk has it")
	main.guildwar_screen.close_screen()

	# The time runs out under the card.
	Game.save()
	main._show_title()
	await _frames(4)
	main._continue(1)
	await _frames(4)
	check(_card() != null, "the card once more")
	Game.profile.flags["gw_r_at"] = int(Time.get_unix_time_from_system()) - Game.GW_CKPT_LIFETIME - 1
	await _arrive()
	check(_card() == null and main.zone != null and main.zone.zone_id == &"town", "out of time: on to the village by itself")

	# No war: no card.
	Game.guildwar_clear_checkpoint()
	Game.save()
	main._show_title()
	await _frames(4)
	main._continue(1)
	await _frames(4)
	check(_card() == null, "no war waiting: no card")
	await _arrive()
	_finish()


## The session is over: only the save is left.
func _forget() -> void:
	Game.guildwar_party_picks = PackedStringArray()
	Game.guildwar_party_chosen = false
	Game.guildwar_resuming = false
	Game.guildwar_league = {}
	GuildLeague.current_match = {}


func _card() -> WarReturnCard:
	for c in main.get_children():
		if c is WarReturnCard and not c.is_queued_for_deletion():
			return c
	return null


func _arrive() -> void:
	var until := Time.get_ticks_msec() + 90000
	await _frames(20)
	while Time.get_ticks_msec() < until and (main._traveling or main.zone == null or not main.zone.is_built):
		await get_tree().process_frame
	await _frames(3)


func _texts(node: Node) -> Array:
	var out: Array = []
	for l in node.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	return out


func _pictures(dir: String) -> void:
	for size in [Vector2i(1280, 720), Vector2i(1560, 720), Vector2i(694, 320)]:
		get_window().size = size
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/card_%dx%d.png" % [dir, size.x, size.y])


func _finish() -> void:
	Game.delete_save(1)
	WorldPresence.clock_offset = 0.0
	print("WAR RETURN: %d checks, %d failures" % [checks, failures.size()])
	if failures.is_empty():
		print("PASS")
	get_tree().quit(1 if failures.size() > 0 else 0)
