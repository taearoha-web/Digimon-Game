extends Node
## Dropping out of a guild war and coming back (headless), as a phone does it: the page is
## gone, the save is read again, nothing of the session is left. After our guild took the
## castle the hero comes back where it stood, with its guild, in the very same party (every
## guild's parties are the ones they were), whichever button takes it back; a checkpoint
## without the places brings the hero back beside its guild in the keep; a malformed one is
## not used; a practice war comes back the same way.
## godot --headless --path . res://tests/integration/guild_war_resume_test.tscn
var failures: Array[String] = []
var checks := 0
var screen: GuildWarScreen
var entered := 0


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
	GameSettings.load_settings()
	Game.slot = 1
	Game.new_profile(&"warrior", "GW")
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.profile["paragon"] = {"level": 200, "exp": 0, "points": 0, "spent": 0, "tree": StarTree.auto(200, "บุก")}
	Game.profile.hp = Game.stats_now().max_hp
	screen = GuildWarScreen.new()
	add_child(screen)
	screen.enter_requested.connect(func(): entered += 1)
	await _frames(2)
	await _league()
	await _practice()
	Game.delete_save(1)
	print("GUILD WAR RESUME: %d checks, %d failures" % [checks, failures.size()])
	if failures.is_empty():
		print("PASS")
	get_tree().quit(1 if failures.size() > 0 else 0)


func _make_war() -> Zone:
	Game.current_zone = &"guildwar"
	var zone := Zone.new()
	zone.zone_id = &"guildwar"
	add_child(zone)
	return zone


func _drop(zone: Zone) -> void:
	zone.queue_free()
	await _frames(3)


## The page is thrown away and opened again: only the save is left.
func _reload(saved := true) -> void:
	if saved:
		check(Game.save(), "the war is saved with the hero")
	Game.guildwar_party_picks = PackedStringArray()
	Game.guildwar_party_chosen = false
	Game.guildwar_resuming = false
	Game.guildwar_league = {}
	GuildLeague.current_match = {}
	Game.profile = {}
	check(Game.load_game(1), "and read again")


func _fight(m: GuildWarMatch) -> void:
	m._timer = 0.05
	await _frames(6)
	for f in m.all_fighters():
		f.set_physics_process(false)
	m.set_process(false)


## Who stands beside whom: every fighter's party, ours by the hero's.
func _parties(m: GuildWarMatch) -> Dictionary:
	var out := {}
	for f in m.all_fighters():
		out["%d %s" % [f.team, f.rival_name]] = f.party
	return out


func _places(m: GuildWarMatch) -> Dictionary:
	var out := {}
	for f in m.all_fighters():
		out["%d %s" % [f.team, f.rival_name]] = f.global_position
	return out


func _press(name: String) -> void:
	screen.open_lobby()
	await _frames(2)
	var button := screen.find_child(name, true, false) as Button
	check(button != null and not button.disabled, "the desk has the button %s" % name)
	if button != null:
		button.pressed.emit()
	await _frames(1)


func _farthest(a: Dictionary, b: Dictionary) -> float:
	var far := 0.0
	for k in a:
		var p: Vector3 = a[k]
		var q: Vector3 = b.get(k, Vector3.INF)
		far = maxf(far, Vector2(p.x - q.x, p.z - q.z).length())
	return far


func _league() -> void:
	Game.join_guild(WorldPlayers.ALPHA)
	var at := GuildLeague.slot_start(WorldEvents.day_of(float(WorldPlayers.START_UNIX) + 20.0 * 86400.0), 0)
	WorldPresence.clock_offset = float(at) - 3600.0 - WorldPlayers.now()
	GuildLeague.register()
	WorldPresence.clock_offset = float(at) + 60.0 - WorldPlayers.now()
	# The party: four from the middle of the list, so their order is not the line-up's own.
	await _press("EnterWar")
	check(screen.is_open and entered == 0 and screen.candidates.size() >= 12, "a new round asks for the party (%d mates)" % screen.candidates.size())
	var want: Array = []
	for i in [5, 8, 10, 11]:
		want.append(String(screen.candidates[i].name))
		screen.toggle_pick(want[want.size() - 1])
	screen.confirm_party()
	want.sort()
	var zone := _make_war()
	var m: GuildWarMatch = zone.gw_match
	var mine := func(w: GuildWarMatch) -> Array:
		var out := w.hero_party_members().map(func(f): return String(f.member.name))
		out.sort()
		return out
	check(m.team_count() >= 3 and mine.call(m) == want, "the war begins with the picked party (%s)" % [mine.call(m)])
	await _fight(m)
	# Every gate is broken and our guild takes the castle.
	for g in m.gates:
		g.set_broken_quietly()
	m._update_breakable()
	zone.hero.global_position = SiegeArena.on_floor(SiegeArena.altar_top(), 0.3)
	m.capture = {"team": GuildFighter.TEAM_ALLY, "who": zone.hero, "progress": GuildWarMatch.CAPTURE_TIME, "paused": false}
	m._complete_capture()
	check(m.castle_owner == GuildFighter.TEAM_ALLY and not Game.guildwar_checkpoint().is_empty(), "our guild holds the castle")
	# The guild stands before the castle's gate, the hero with it; one has fallen.
	for i in m.allies.size():
		m.allies[i].global_position = SiegeArena.on_floor(SiegeArena.gate_front(0, i % 2) + Vector3(float(i % 5) - 2.0, 0, 1.0 + float(i / 5)), 0.3)
	m.allies[2].kills = 6
	m.allies[2].deaths = 1
	m.allies[2].assists = 4
	m.hero_kills = 20
	m.hero_deaths = 2
	var stood := SiegeArena.on_floor(SiegeArena.gate_front(0, 0) + Vector3(3.0, 0, 2.0), 0.3)
	zone.hero.global_position = stood
	m.save_checkpoint()
	var parties := _parties(m)
	var places := _places(m)
	var captures := m.captures.duplicate()
	var third := m.allies[2].rival_name
	check(Game.save(), "the war is saved with the hero")
	var t0 := Time.get_ticks_usec()
	for i in 20:
		m.save_checkpoint()
	print("a checkpoint takes %.2f ms" % ((Time.get_ticks_usec() - t0) / 20000.0))
	# Three more fall to the hero and the hero falls once, and the page is gone before the
	# save is written again: the count goes on from there all the same.
	m.set_process(true)
	for i in 3:
		m._on_fell(m.side(1)[i], zone.hero)
	m._on_hero_died()
	await get_tree().create_timer(0.6).timeout
	m.set_process(false)
	var falls := m.score.duplicate()
	var clock_at := m.time_left
	check(m.hero_kills == 23 and m.hero_deaths == 3, "three more (%d, %d)" % [m.hero_kills, m.hero_deaths])
	await _drop(zone)

	for button in ["ResumeWar", "EnterWar"]:
		_reload(button != "ResumeWar")
		var before := entered
		await _press(button)
		check(entered == before + 1 and not screen.is_open and Game.guildwar_resuming, "%s goes straight back to the war, no new party asked" % button)
		if not Game.guildwar_resuming:
			# (An older desk asks for the party again.)
			screen.confirm_party()
		var back := _make_war()
		var bm: GuildWarMatch = back.gw_match
		check(bm.resumed and bm.castle_owner == GuildFighter.TEAM_ALLY and bm.captures == captures, "%s: the castle is still ours (owner %d, %s)" % [button, bm.castle_owner, bm.captures])
		check(mine.call(bm) == want, "%s: the hero's party is the one it had: %s, now %s" % [button, want, mine.call(bm)])
		check(_parties(bm) == parties, "%s: and so is everybody else's" % button)
		check(bm.team_count() == m_count(places) and _farthest(places, _places(bm)) < 0.3, "%s: everybody stands where they stood (%.1f m)" % [button, _farthest(places, _places(bm))])
		var off := Vector2(back.hero.global_position.x - stood.x, back.hero.global_position.z - stood.z).length()
		check(off < 0.3, "%s: and the hero with them (%.1f m from where it stood, %.1f m from its camp)" % [button, off, back.hero.global_position.distance_to(GuildWarMatch.hero_camp())])
		var again: Array = bm.allies.filter(func(f): return f.rival_name == third)
		check(again.size() == 1 and again[0].kills == 6 and again[0].deaths == 1 and again[0].assists == 4, "%s: the falls on the board too" % button)
		check(bm.hero_kills == 23 and bm.hero_deaths == 3, "%s: the hero's count goes on, up to the last fall (%d, %d)" % [button, bm.hero_kills, bm.hero_deaths])
		check(bm.score == falls and absf(bm.time_left - clock_at) < 2.0, "%s: every guild's too, and the clock (%s, %s, %.0f, %.0f)" % [button, bm.score, falls, bm.time_left, clock_at])
		await _fight(bm)
		check(bm.state == "fight" and back.hero._invulnerable_until > Time.get_ticks_msec(), "%s: the fight goes on, the hero guarded for a moment like the fighters" % button)
		await _drop(back)

	# The fallen come back where they would have: here the throne gate is down, at the camp.
	_reload()
	var line: Dictionary = Game.profile[GuildWarResume.KEY]
	(line.sides[0][0][0] as Array).resize(4)
	line["hero"] = []
	Game.guildwar_resuming = true
	var fallen := _make_war()
	var fm: GuildWarMatch = fallen.gw_match
	var who := String(line.sides[0][0][0][0])
	var down: Array = fm.allies.filter(func(f): return String(f.member.name) == who)
	check(down.size() == 1 and down[0].global_position.distance_to(SiegeArena.camp(0)) < 25.0 and fallen.hero.global_position.distance_to(GuildWarMatch.hero_camp()) < 1.0, "the fallen come back at the camp")
	await _drop(fallen)

	# A checkpoint from before this: the hero beside its guild in the keep.
	Game.profile.erase(GuildWarResume.KEY)
	Game.guildwar_resuming = true
	var old := _make_war()
	var om: GuildWarMatch = old.gw_match
	check(om.resumed and om.allies.all(func(f): return f.global_position.distance_to(SiegeArena.KEEP_CAMP) < 20.0) and old.hero.global_position.distance_to(SiegeArena.KEEP_CAMP) < 5.0, "an older checkpoint: the hero stands with its guild in the castle (%s)" % old.hero.global_position)
	await _drop(old)

	_malformed()
	_gaps()
	# Another round is another war.
	check(not Game.guildwar_resumes({"guilds": [Game.guild(), 2], "at": at + 7200}) and not Game.guildwar_resumes({}), "another round is not this war")
	Game.guildwar_clear_checkpoint()
	check(not FileAccess.file_exists(GuildWarResume.NOTE_PATH % Game.slot) and not Game.profile.has(GuildWarResume.KEY) and Game.guildwar_checkpoint().is_empty(), "a finished war leaves nothing behind")
	# The picks are offered again by the party screen after a reload.
	_reload()
	Game.guildwar_league = {"guilds": [Game.guild(), 2, 3, 4], "at": at}
	screen.open_party()
	var offered := Array(screen.picks)
	offered.sort()
	check(offered == want, "the next war offers the same party again (%s)" % [offered])
	screen.close_screen()
	Game.guildwar_league = {}
	WorldPresence.clock_offset = 0.0


func m_count(places: Dictionary) -> int:
	var teams := {}
	for k in places:
		teams[String(k).get_slice(" ", 0)] = true
	return teams.size()


func _malformed() -> void:
	# A note of another war, or a broken one, changes nothing.
	var kept := FileAccess.get_file_as_string(GuildWarResume.NOTE_PATH % Game.slot)
	var before: Dictionary = Game.guildwar_checkpoint()
	for text in ["", "{", "[]", "{\"war\": 3}", "{\"war\": \"other\", \"k\": 99, \"d\": 0, \"s\": [9], \"tl\": 1, \"t\": %d}" % int(Time.get_unix_time_from_system()),
			kept.replace("\"k\":", "\"k\":\"x\",\"kk\":")]:
		var file := FileAccess.open(GuildWarResume.NOTE_PATH % Game.slot, FileAccess.WRITE)
		file.store_string(text)
		file.close()
		check(int(Game.guildwar_checkpoint().kills) <= int(before.kills), "a note that is not this war's changes nothing: %s" % text.left(40))
	var good := {"hero": [10, -20], "picks": ["a", "b"], "caps": [1, 0], "sides": [[[["a", 0, 1, 2, 30, 40]]], [[["b", 0, 0, 0]]]]}
	check(GuildWarResume.clean(good) == good, "a good line-up reads back (%s)" % [GuildWarResume.clean(good)])
	check(GuildWarResume.clean(JSON.parse_string(JSON.stringify(good))) == good, "and through a save's JSON")
	for bad in [null, 3, "x", [], {}, {"sides": []}, {"sides": [[], 4]}, {"sides": [[[["a"]]], []]}, {"sides": [[[[1, 0, 0, 0]]], []]},
			{"sides": [[[["a", "0", 0, 0]]], []]}, {"sides": [[[["a", 0, 0, 0, NAN, 0]]], []]}, {"sides": [[], [], [], [], []]}]:
		check(GuildWarResume.clean(bad).is_empty(), "a malformed line-up is not used: %s" % [bad])


## Somebody left and somebody came: the rest keep their places beside each other.
func _gaps() -> void:
	var lineup := func(names: Array) -> Array:
		return names.map(func(n): return {"member": {"name": n}, "alt": 0})
	var row := func(n: String) -> Array: return [n, 0, 0, 0]
	var line := {"sides": [[["a", "b"].map(row), ["c", "d", "e"].map(row)], [["x", "y"].map(row)]]}
	var got := GuildWarResume.plan(line, [lineup.call(["e", "a", "n", "c", "b"]), lineup.call(["y", "x"])], true)
	check(got == [[[-1, 1, 4], [3, 0, 2]], [[1, 0]]], "a newcomer takes a gap, not a place in the picked party (%s)" % [got])
	check(GuildWarResume.plan(line, [lineup.call(["q"]), lineup.call(["x"])], true).is_empty(), "another war's line-up is not used")
	check(GuildWarResume.plan(line, [lineup.call(["a"])], true).is_empty(), "nor one of another number of guilds")


func _practice() -> void:
	Game.guildwar_league = {}
	Game.guildwar_party_picks = PackedStringArray()
	var zone := _make_war()
	var m: GuildWarMatch = zone.gw_match
	await _fight(m)
	var stood := SiegeArena.on_floor(Vector3(2.0, 0, SiegeArena.MOAT_SOUTH + 6.0), 0.3)
	zone.hero.global_position = stood
	m.allies[0].global_position = stood + Vector3(2, 0, 0)
	m.save_checkpoint()
	var parties := _parties(m)
	var places := _places(m)
	await _drop(zone)
	_reload()
	await _press("ResumeWar")
	var back := _make_war()
	var bm: GuildWarMatch = back.gw_match
	check(bm.resumed and _parties(bm) == parties, "practice: the same parties")
	check(_farthest(places, _places(bm)) < 0.3 and back.hero.global_position.distance_to(stood) < 0.5, "practice: in the same places")
	await _drop(back)
	Game.guildwar_clear_checkpoint()
