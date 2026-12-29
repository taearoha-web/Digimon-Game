extends Node
## The special guild war rounds the game's owner opens from inside the game (LeagueRounds,
## GuildLeague, OwnerRoundsView, OwnerCode; hosting/worker/desk.mjs): the owner's code typed in
## the chat box goes to the account server alone; the button is the owner's only; a round
## opened while the game runs is in the schedule, called, signed up for, fought and scored
## like any other; one withdrawn is gone everywhere.
##   godot --headless --path . res://tests/integration/owner_round_test.tscn
const OwnerRoundsView := preload("res://ui/owner_rounds_view.gd")
const DAY := 86400.0
const HOUR := 3600.0
## Made up for this test (the fake server's; the real one is nowhere in the code).
const CODE := "TOON-ABCD-EFGH-2345-WXYZ"

var failures := 0
var checks := 0
var server: FakeServer
## Everything shown in the chats: [channel, speaker, text].
var said: Array = []


## A stand-in for /api/league/* (hosting/worker/league.mjs and desk.mjs).
class FakeServer:
	extends RefCounted
	var rounds := {}
	var opened: Array = []
	## The signed-in account ("" nobody) and the game's owner ("" not claimed yet).
	var user := "me"
	var owner := ""
	var down := false
	## An older server: its GET /rounds says nothing of opened rounds.
	var old := false
	var asks: Array = []
	var held := false
	var _replies := {}
	var _seq := 0

	func send(method: String, path: String, body: String) -> int:
		_seq += 1
		asks.append([method, path.get_slice("?", 0), body])
		var got: Array = [0, null] if down else _reply(method, path, JSON.parse_string(body) if body != "" else {})
		_replies[_seq] = JSON.stringify({"status": got[0], "body": "" if down else JSON.stringify(got[1])})
		return _seq

	func poll(id: int) -> String:
		if held:
			return ""
		var v: String = _replies.get(id, "")
		_replies.erase(id)
		return v

	func _no(status: int, code: String, more := {}) -> Array:
		var error := {"code": code, "message": code}
		error.merge(more)
		return [status, {"error": error}]

	func _desk(more: Dictionary, status := 200) -> Array:
		var out := {"rounds": opened.duplicate(), "now": int(LeagueRounds.now())}
		out.merge(more)
		return [status, out]

	func _reply(method: String, path: String, body: Dictionary) -> Array:
		var now := int(LeagueRounds.now())
		if method == "GET" and path.begins_with(LeagueRounds.API_ROUNDS):
			var from := int(path.get_slice("from=", 1).get_slice("&", 0))
			var list: Array = []
			for at in rounds:
				if int(at) >= from:
					list.append({"at": at, "result": rounds[at]})
			var out := {"rounds": list, "now": now}
			if not old:
				out["extra"] = opened.filter(func(at): return at >= from)
			return [200, out]
		if path == LeagueRounds.API_ROUND:
			var at := int(body.at)
			if not GuildLeague.EXTRA_ROUNDS.has(at) and not opened.has(at) and not GuildLeague.SLOTS.has((at + WorldPlayers.TZ) % 86400):
				return _no(400, "invalid_round")
			if not rounds.has(at):
				rounds[at] = body.result
			return [201, {"stored": true, "round": {"at": at, "result": rounds[at]}}]
		if path == LeagueRounds.API_DESK:
			return _desk({"owner": owner != "" and owner == user})
		if user == "":
			return _no(401, "not_authenticated")
		if path == LeagueRounds.API_CLAIM:
			if owner == user:
				return [200, {"owner": true}]
			if owner != "":
				return _no(409, "already_claimed")
			if String(body.code) != CODE:
				return _no(403, "wrong_code")
			owner = user
			return [200, {"owner": true}]
		if owner != user:
			return _no(403, "not_owner")
		var at := int(body.at)
		if path == LeagueRounds.API_CLOSE:
			if opened.has(at) and at < now + 600:
				return _no(409, "too_late")
			opened.erase(at)
			return _desk({"ok": true, "closed": true, "at": at})
		if opened.has(at):
			return _desk({"ok": true, "at": at})
		if at < now + 600:
			return _no(409, "too_soon")
		var near := GuildLeague.next_slot(float(at - 2400))
		if near < at + 2400:
			return _no(409, "too_close", {"other": near})
		opened.append(at)
		opened.sort()
		return _desk({"ok": true, "at": at}, 201)


class FakeSocket:
	extends RefCounted
	var sent: Array = []
	func send_text(text: String) -> void:
		sent.append(text)
	func poll() -> Array:
		return []
	func close() -> void:
		pass


## The world players' answers (AiChat.transport).
class FakeTalk:
	extends RefCounted
	var sent: Array = []
	func send(body: String) -> int:
		sent.append(body)
		return sent.size()
	func poll(_id: int) -> String:
		return ""


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func pin(t: float) -> void:
	WorldPresence.clock_offset = t - WorldPlayers.now()


## The answers on their way arrive.
func answers(times := 2) -> void:
	for i in times:
		LeagueRounds.poll()


func fetch() -> void:
	LeagueRounds._fetch_at = 0.0
	answers()


func frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	WorldPlayers.persist = false
	WorldPlayers.clear_bonus()
	WorldEvents.festival_enabled = false
	LeagueRounds.persist = false
	LeagueRounds.reset()
	server = FakeServer.new()
	LeagueRounds.transport = server
	Game.world_chat.connect(func(speaker: String, text: String, _c: Color): said.append(["world", speaker, text]))
	Game.channel_chat.connect(func(channel: String, speaker: String, text: String, _c: Color): said.append([channel, speaker, text]))
	# Wednesday of the league's third week.
	var day := WorldEvents.day_of(GuildLeague.week_start(GuildLeague.week_of(float(WorldPlayers.START_UNIX) + 21.0 * DAY))) + 2
	pin(float(GuildLeague.own_slot(day, 1)) - 3.0 * HOUR)
	Game.new_profile(&"warrior", "Owner QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.join_guild(WorldPlayers.ALPHA)
	_codes()
	await _claiming()
	await _desk(day)
	_appears(day)
	_withdrawn(day)
	_signed_up_twice(day)
	_restart(day)
	_deciding_round(day)
	_fought(day)
	LeagueRounds.transport = null
	LeagueRounds.reset()
	WorldPresence.clock_offset = 0.0
	print("OWNER ROUND: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


# --- The code in the chat box --------------------------------------------------------------

func _codes() -> void:
	for line in [CODE, CODE.to_lower(), "  %s " % CODE, "โค้ดคือ %s ครับ" % CODE, "toon - abcd - efgh - 2345 - wxyz", "T O O N-AB CD-EFGH-2345-WX YZ",
			"TOON–ABCD–EFGH–2345–WXYZ", "TOON ABCD EFGH 2345 WXYZ", "toonabcdefgh2345wxyz", "/w Mali " + CODE, "ก".repeat(190) + CODE,
			CODE.insert(7, "\u200b"), CODE.replace("-", "\u00a0-\u00a0")]:
		check(OwnerCode.find(line) == CODE, "the code is found in every way of typing it (%s)" % ("line of %d letters" % line.length()))
	for line in ["TOON-ABCD-EFGH-2345-WXY", "TOON-ABCD-EFGH-2345-WXYZA", "TOON-ABC0-EFGH-2345-WXYZ"]:
		check(OwnerCode.find(line) != "", "a slip of the finger in it is kept from the chat too")
	for line in ["สวัสดีครับ", "Toon Tale very good game", "toon tale is a good game to play", "TOON-1", "toon-tale-", "ขาย ดาบ+15 1,000,000", "วอรอบ 20:30 เจอกัน", ""]:
		check(OwnerCode.find(line) == "", "an ordinary line is one (%s)" % line)


func _claiming() -> void:
	var chat := AiChat.new()
	add_child(chat)
	var talk := FakeTalk.new()
	chat.transport = talk
	var socket := FakeSocket.new()
	Online.use_transport(socket)
	Online._dispatch({"t": "welcome", "you": {"id": "me", "user": "qa"}, "party": null, "players": [{"id": "p2", "user": "mali_acc", "name": "Mali", "zone": "meadow", "level": 41}]})
	check(Online.is_online(), "in a room with a real player")
	var frames_before := socket.sent.size()
	said.clear()
	# (Nobody signed in, no connection, a wrong code, the code, again, somebody else's game.)
	server.user = ""
	var target := {"index": -1, "channel": "world"}
	var tell := func(line: String, to: Dictionary, wanted: String, channel: String, why: String) -> void:
		var before := said.size()
		check(chat.submit(line, to) == "", "%s: the box is done" % why)
		answers()
		check(said.size() == before + 1 and said[-1][0] == channel and String(said[-1][2]).contains(wanted), "%s: %s" % [why, said[-1] if said.size() > before else "nothing"])
	tell.call(CODE, target, "ยังไม่ได้เข้าสู่ระบบ", "world", "not signed in")
	server.user = "me"
	server.down = true
	tell.call(CODE, target, "เชื่อมต่อเซิร์ฟเวอร์ไม่ได้", "world", "no connection")
	server.down = false
	tell.call("TOON-ABCD-EFGH-2345-WXYY", {"index": -1, "channel": "guild"}, "รหัสไม่ถูกต้อง", "guild", "a wrong code, in the guild chat")
	server.owner = "someone"
	tell.call(CODE, {"index": -1, "channel": "party"}, "เกมนี้มีเจ้าของแล้ว", "party", "claimed by another, in the party chat")
	check(not LeagueRounds.owner, "not the owner yet")
	server.owner = ""
	tell.call("ก".repeat(190) + " " + CODE.to_lower(), {"index": -1, "channel": "whisper", "to": "p2", "name": "Mali"}, "ตั้งบัญชีนี้เป็นเจ้าของเกมแล้ว เปิดรอบพิเศษได้ที่หน้าสงครามกิลด์", "world", "the code, in a whisper, past the line's 200 letters")
	check(LeagueRounds.owner and server.owner == "me", "this account is the owner now")
	tell.call(CODE, {"index": 3, "channel": "direct"}, "ตั้งบัญชีนี้เป็นเจ้าของเกมแล้ว", "world", "again by the owner, to a world player")
	LeagueRounds.transport = null
	tell.call("/w Mali " + CODE, target, "เชื่อมต่อเซิร์ฟเวอร์ไม่ได้", "world", "offline (no page around the game)")
	LeagueRounds.transport = server
	check(socket.sent.size() == frames_before, "nothing of it went to the room (%s)" % [socket.sent.slice(frames_before)])
	check(talk.sent.is_empty() and chat.history.is_empty(), "nor to a world player")
	check(said.all(func(s): return String(s[1]) == AiChat.NOTE_NAME and not String(s[2]).to_upper().contains("ABCD") and not String(s[2]).contains("2345")), "and no chat shows the code")
	var claims := server.asks.filter(func(a): return a[1] == LeagueRounds.API_CLAIM)
	check(claims.size() == 6 and claims.all(func(a): return (JSON.parse_string(a[2]) as Dictionary).keys() == ["code"]), "it went to the claim alone (%d)" % claims.size())
	# An ordinary line still goes out.
	chat.submit("สวัสดีทุกคน", target)
	check(socket.sent.size() == frames_before + 1 and said.any(func(s): return s[2] == "สวัสดีทุกคน"), "an ordinary line is sent as ever")
	Online.use_transport(null)
	chat.queue_free()
	await frames()


# --- The desk ---------------------------------------------------------------------------------

func _labels(node: Node) -> String:
	var out: PackedStringArray = []
	for l in node.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	return "\n".join(out)


func _desk(day: int) -> void:
	# 15:00; the next round is 18:00.
	var six := GuildLeague.own_slot(day, 1)
	pin(float(six) - 3.0 * HOUR)
	LeagueRounds.reset()
	server.owner = "someone"
	fetch()
	var desk := GuildWarScreen.new()
	add_child(desk)
	await frames(1)
	desk.open_lobby()
	answers()
	await frames()
	check(desk.find_child("OwnerRound", true, false) == null, "anybody else sees no button")
	check(server.asks.any(func(a): return a[1] == LeagueRounds.API_DESK), "though the server was asked")
	desk.close_screen()
	server.owner = "me"
	LeagueRounds._desk_at = -INF
	desk.open_lobby()
	check(desk.find_child("OwnerRound", true, false) == null, "nor the owner before the server's word")
	answers()
	await frames()
	var button := desk.find_child("OwnerRound", true, false) as Button
	check(button != null and button.text == "เปิดรอบพิเศษ", "the owner's button comes with it")
	button.pressed.emit()
	await frames()
	var page := desk.find_child("OwnerRounds", true, false)
	check(page != null and page.get_script() == OwnerRoundsView, "it opens the owner's page")
	var line := page.find_child("StartLine", true, false) as Label
	var note := page.find_child("OwnerNote", true, false) as Label
	var open := page.find_child("OpenRound", true, false) as Button
	# The quick choices: on the whole minute, late enough for the server's ten minutes.
	for q in OwnerRoundsView.QUICK:
		(page.find_child("Quick_%d" % q[0], true, false) as Button).pressed.emit()
		var at: int = page.at()
		var ahead := float(at) - LeagueRounds.server_now()
		check(at % 60 == 0 and ahead >= q[0] * 60.0 and ahead <= q[0] * 60.0 + 80.0, "%s: in %.0f s" % [q[1], ahead])
		check(line.text.contains("จะเริ่มวันนี้ %s น." % GuildLeague.clock_text(at)), "and the line says when (%s)" % line.text)
	# A time of one's own: tomorrow 18:20 is too close to 18:00, 16:30 today is fine.
	(page.find_child("Day_1", true, false) as Button).pressed.emit()
	page._own_time(six + int(DAY) + 20 * 60)
	check(line.text.contains("พรุ่งนี้ 18:20") and line.text.contains("ใกล้รอบ พรุ่งนี้ 18:00 เกินไป"), "too close to a round: which one is told (%s)" % line.text)
	open.pressed.emit()
	answers()
	check(note.text.contains("ใกล้รอบ พรุ่งนี้ 18:00 เกินไป") and server.opened.is_empty(), "and the server's refusal is told (%s)" % note.text)
	(page.find_child("Day_0", true, false) as Button).pressed.emit()
	(page.find_child("HourLess", true, false) as Button).pressed.emit()
	(page.find_child("HourLess", true, false) as Button).pressed.emit()
	(page.find_child("MinuteMore", true, false) as Button).pressed.emit()
	(page.find_child("MinuteMore", true, false) as Button).pressed.emit()
	var mine: int = page.at()
	check(mine == six - 90 * 60, "the steppers: today 16:30 (%s)" % GuildLeague.when_text(mine, LeagueRounds.now()))
	check(note.text == "", "a new choice clears the old answer")
	page._own_time(six - int(2.9 * HOUR))
	check(line.text.contains("ล่วงหน้าอย่างน้อย 10 นาที"), "too soon is told before the tap (%s)" % line.text)
	page._own_time(mine)
	server.down = true
	open.pressed.emit()
	check(open.disabled, "a call on its way: no second tap")
	answers()
	check(not open.disabled and note.text.contains("เชื่อมต่อเซิร์ฟเวอร์ไม่ได้"), "no connection is told (%s)" % note.text)
	server.down = false
	open.pressed.emit()
	answers()
	await frames()
	check(server.opened == [mine] and LeagueRounds.is_opened(mine), "the round is opened")
	check(note.text.contains("เปิดรอบพิเศษ วันนี้ 16:30 น. แล้ว"), "and the page says so (%s)" % note.text)
	check(open.disabled and open.text == "เปิดไว้แล้ว", "the same one is not opened twice (%s)" % open.text)
	var close := page.find_child("Close_%d" % mine, true, false) as Button
	check(close != null and not close.disabled and close.text == "ยกเลิกรอบ", "it is in the list with ยกเลิกรอบ")
	(page.find_child("OwnerBack", true, false) as Button).pressed.emit()
	await frames()
	var row := desk.find_child("Round_%d" % mine, true, false)
	check(row != null and _labels(row).contains("รอบพิเศษ 16:30"), "the schedule has it as รอบพิเศษ (%s)" % (_labels(row) if row != null else "no row"))
	check((desk.find_child("LeagueCountdown", true, false) as Label).text.contains("รอบพิเศษถัดไป 16:30"), "the countdown goes to it")
	check(GuildWarScreen._slot_list().contains("รอบพิเศษวันนี้ 16:30"), "and so do the rules (%s)" % GuildWarScreen._slot_list())
	# Withdrawn: two taps.
	(desk.find_child("OwnerRound", true, false) as Button).pressed.emit()
	await frames()
	page = desk.find_child("OwnerRounds", true, false)
	(page.find_child("Close_%d" % mine, true, false) as Button).pressed.emit()
	check(server.opened == [mine], "one tap asks first")
	close = page.find_child("Close_%d" % mine, true, false) as Button
	check(close.text == "ยืนยันยกเลิก", "(%s)" % close.text)
	close.pressed.emit()
	answers()
	check(server.opened.is_empty() and not LeagueRounds.is_opened(mine) and page.find_child("Close_%d" % mine, true, false) == null, "the second takes it off")
	(page.find_child("OwnerBack", true, false) as Button).pressed.emit()
	await frames()
	check(desk.find_child("Round_%d" % mine, true, false) == null, "and the schedule")
	# Somebody's desk is open when a round comes: it shows without being opened again.
	server.opened = [mine]
	fetch()
	await frames()
	check(desk.find_child("Round_%d" % mine, true, false) != null, "an open desk shows a round that comes meanwhile")
	server.opened = []
	fetch()
	await frames()
	check(desk.find_child("Round_%d" % mine, true, false) == null, "and drops one that goes")
	# Not the owner any more (signed out elsewhere): the button goes with the refusal.
	server.user = "someone"
	LeagueRounds.open_round(mine, func(_r): pass)
	answers()
	await frames()
	check(not LeagueRounds.owner and desk.find_child("OwnerRound", true, false) == null, "a refusal takes the button away")
	server.user = "me"
	desk.close_screen()
	desk.queue_free()
	get_tree().paused = false
	await frames()


# --- On every device --------------------------------------------------------------------------

func _appears(day: int) -> void:
	# Another device, 15:00: 16:30 is opened while its game runs.
	var six := GuildLeague.own_slot(day, 1)
	var at := six - 90 * 60
	var w := GuildLeague.week_of(float(at))
	LeagueRounds.reset()
	GuildLeague._told_special.clear()
	server.opened = []
	server.user = "guest"
	pin(float(six) - 3.0 * HOUR)
	fetch()
	var t := GuildLeague.now()
	var before := GuildLeague.schedule(w).size()
	check(GuildLeague.next_slot(t) == six and not GuildLeague.is_round(at), "no special round yet")
	check(WorldPlayers._duty_round(float(at) - 60.0)[0] == -1, "nobody gathers for 16:30")
	check(not ChatTruth.times(t).has("16:30"), "nor may anybody name it")
	GuildLeague.tick()
	said.clear()
	server.opened = [at]
	pin(t + LeagueRounds.FETCH_EVERY + 1.0)
	answers(1)
	answers(1)
	t = GuildLeague.now()
	check(LeagueRounds.is_opened(at), "the next fetch, %d minutes later, brings it" % int(LeagueRounds.FETCH_EVERY / 60.0))
	check(GuildLeague.next_slot(t) == at and GuildLeague.next_slot(float(at)) == six and GuildLeague.prev_slot(six) == at, "it is the next round, before 18:00")
	check(GuildLeague.schedule(w).size() == before + 1 and GuildLeague.rounds_on(day).any(func(r): return int(r.at) == at), "it is in the schedule")
	check(GuildLeague.is_special(at) and GuildLeague.round_name(at) == "รอบพิเศษ 16:30" and not GuildLeague.is_special(six), "marked as special")
	check(not GuildLeague.is_final(at), "no deciding round")
	check(WorldPlayers._duty_round(float(at) - 60.0)[0] == at, "the world players gather for it")
	GuildLeague.tick()
	check(said.filter(func(s): return String(s[2]).contains("รอบพิเศษ: วันนี้ 16:30")).size() == 1, "the world chat tells it (%s)" % [said])
	GuildLeague.tick()
	check(said.filter(func(s): return String(s[2]).contains("รอบพิเศษ")).size() == 1, "once")
	# What the chat may say of it.
	check(ChatTruth.times(t).has("16:30") and ChatTruth.times(t).has("20:30"), "the chat's true times have it")
	var help := ChatBrain.help_text("guild")
	check(help.contains("วอวันนี้ 4 รอบ 12:00 16:30 18:00 20:30") and help.length() <= 160, "the guild help tells today's four (%d: %s)" % [help.length(), help])
	check(ChatFacts.guild_war(t, WorldPlayers.ALPHA).contains("16:30 (รอบพิเศษ)"), "so does the war talk (%s)" % ChatFacts.guild_war(t, WorldPlayers.ALPHA))
	# Called ten minutes before, once the server had the last word on it.
	pin(float(at) - LeagueRounds.OPEN_AHEAD + 1.0)
	server.held = true
	check(GuildLeague.call_slot(GuildLeague.now()) == -1, "not called before the server's last word")
	server.held = false
	LeagueRounds._fetch_at = GuildLeague.now()
	answers()
	check(GuildLeague.call_slot(GuildLeague.now()) == at, "called with it")
	LeagueRounds._heard_at = -INF
	check(GuildLeague.call_slot(float(at) - LeagueRounds.OPEN_AHEAD + LeagueRounds.SURE_WAIT) == at, "or a little later without it")
	check(GuildLeague.register() == "ok" and GuildLeague.registered(at), "signed up for")
	pin(float(at) - 299.0)
	check(GuildLeague.lobby_slot() == at and GuildLeague.enter_problem() == "", "its waiting room opens (%s)" % GuildLeague.enter_problem())
	var m := GuildLeague.enter_match()
	check(int(m.get("at", 0)) == at and (m.guilds as Array).size() == 4, "every guild in it")
	# The fetch that asks for the last word is planned by the server's clock.
	LeagueRounds.reset()
	pin(float(at) - LeagueRounds.OPEN_AHEAD - 60.0)
	fetch()
	check(absf(LeagueRounds._fetch_at - (float(at) - LeagueRounds.OPEN_AHEAD + 2.0)) < 2.0, "the fetch right after it can not be withdrawn any more (%.0f)" % (LeagueRounds._fetch_at - float(at)))


func _withdrawn(day: int) -> void:
	var six := GuildLeague.own_slot(day, 1)
	var at := six - 90 * 60
	var w := GuildLeague.week_of(float(at))
	LeagueRounds.reset()
	GuildLeague._told_special.clear()
	pin(float(six) - 3.0 * HOUR)
	server.opened = []
	fetch()
	var schedule := GuildLeague.schedule(w)
	var holder := GuildLeague.start_holder(six)
	server.opened = [at]
	fetch()
	check(GuildLeague.register() == "ok" and GuildLeague.registered(at), "signed up for the special round")
	GuildLeague.tick()
	said.clear()
	var rev := LeagueRounds.revision
	fetch()
	check(LeagueRounds.revision == rev, "the same answer changes nothing")
	# A server without the desk yet: what is known stays.
	server.old = true
	fetch()
	check(LeagueRounds.is_opened(at) and LeagueRounds.revision == rev, "an answer that says nothing of opened rounds takes none away")
	server.old = false
	server.opened = []
	fetch()
	check(LeagueRounds.revision > rev and not LeagueRounds.is_opened(at) and not GuildLeague.is_round(at), "withdrawn: no round any more")
	check(GuildLeague.schedule(w) == schedule and GuildLeague.next_slot(GuildLeague.now()) == six, "the schedule is as it was")
	check(not GuildLeague.registered(at) and int(Game.profile.league.get("reg", -1)) == -1, "nor is the hero signed up")
	check(WorldPlayers._duty_round(float(at) - 60.0)[0] == -1, "nobody gathers")
	GuildLeague.tick()
	check(said.any(func(s): return String(s[2]).contains("รอบพิเศษ วันนี้ 16:30 ยกเลิกแล้ว")), "the world chat takes it back (%s)" % [said])
	check(ChatBrain.help_text("guild").contains("วอวันละ 3 รอบ 12:00 18:00 20:30"), "and the help is the everyday one")
	pin(float(at) + 30.0)
	check(GuildLeague.live_slot(GuildLeague.now()) == -1 and GuildLeague.lobby_slot() == -1, "nothing is fought at its time")
	pin(float(at) + GuildWarData.DURATION + 200.0)
	check(GuildLeague.events(w, []).all(func(e): return int(e.at) != at) and not LeagueRounds.due(GuildLeague.now()).has(at), "nothing is scored or sent")
	check(GuildLeague.start_holder(six) == holder, "the castle passes to 18:00 as without it")
	# Learned of only after this device had worked it out (offline, it had stood here).
	LeagueRounds.set_opened([at], float(at), float(at))
	GuildLeague.holder_after(at)
	check(not LeagueRounds.seen_of(at).is_empty(), "(offline: the round it knew of was worked out)")
	fetch()
	check(LeagueRounds.seen_of(at).is_empty() and GuildLeague.start_holder(six) == holder and GuildLeague.events(w, []).all(func(e): return int(e.at) != at), "what it had made of it is gone too")


func _signed_up_twice(day: int) -> void:
	# 17:00, signed up for 20:30 after 18:00 began; then 19:15 is opened.
	var last := GuildLeague.own_slot(day, 2)
	var six := GuildLeague.own_slot(day, 1)
	var at := six + 75 * 60
	server.opened = []
	pin(float(six) + 600.0)
	LeagueRounds.reset()
	fetch()
	check(GuildLeague.register() == "ok" and GuildLeague.registered(last), "signed up for 20:30")
	server.opened = [at]
	fetch()
	check(GuildLeague.next_slot(GuildLeague.now()) == at and not GuildLeague.registered(at) and GuildLeague.registered(last), "a special round before it: that sign-up stands")
	check(GuildLeague.register() == "ok" and GuildLeague.registered(at) and GuildLeague.registered(last), "and signing up for the special one keeps it")
	check(GuildLeague.valid(Game.profile.league), "the league record is one the server takes")
	check(GuildLeague.unregister() == "ok" and not GuildLeague.registered(at) and GuildLeague.registered(last), "taking the one back keeps the other")
	server.opened = []
	fetch()
	check(GuildLeague.registered(last) and GuildLeague.unregister() == "ok" and not GuildLeague.registered(last), "and it can be taken back itself")


func _restart(day: int) -> void:
	var at := GuildLeague.own_slot(day, 1) - 90 * 60
	pin(float(at) - HOUR)
	var path := "user://owner_round_test.json"
	server.opened = [at, at + 4 * int(DAY)]
	LeagueRounds.reset()
	LeagueRounds.path = path
	LeagueRounds.persist = true
	LeagueRounds.persist_moved_clock = true
	fetch()
	LeagueRounds.flush()
	LeagueRounds.reset()
	check(LeagueRounds.opened.is_empty() and not GuildLeague.is_round(at), "(a fresh start)")
	LeagueRounds.load_file()
	check(LeagueRounds.opened.keys() == [at, at + 4 * int(DAY)] and GuildLeague.next_slot(GuildLeague.now()) == at, "the opened rounds are read back at the next start (offline too)")
	var bad := FileAccess.open(path, FileAccess.WRITE)
	bad.store_string(JSON.stringify({"v": 1, "official": {}, "seen": {}, "opened": [at, at + 30, "x", -5, 1.5, null, GuildLeague.LEAGUE_START - 600]}))
	bad.close()
	LeagueRounds.load_file()
	check(LeagueRounds.opened.keys() == [at], "a broken entry is none (%s)" % [LeagueRounds.opened.keys()])
	LeagueRounds.persist = false
	LeagueRounds.persist_moved_clock = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	LeagueRounds.path = LeagueRounds.PATH


func _deciding_round(day: int) -> void:
	var sunday := day + 4
	var decides := GuildLeague.own_slot(sunday, 2)
	var w := GuildLeague.week_of(float(decides))
	pin(float(decides) - HOUR)
	server.opened = [decides + 60 * 60]
	LeagueRounds.reset()
	fetch()
	check(GuildLeague.rounds_on(sunday).size() == 4 and GuildLeague.final_slot(w) == decides, "a special round after Sunday 20:30 leaves that one the deciding round")
	check(OwnerRoundsView.problem(decides + 3 * 3600 + 60, GuildLeague.now()).contains("23:30") and OwnerRoundsView.problem(decides + 3 * 3600, GuildLeague.now()) == "", "Sunday's last may start at 23:30: the week closes at midnight")
	check(GuildLeague.is_final(decides) and not GuildLeague.is_final(decides + 3600), "with its double points")


func _fought(day: int) -> void:
	# A device that sleeps through it: the round is worked out, scored, sent and credited.
	var at := GuildLeague.own_slot(day, 1) - 90 * 60
	var w := GuildLeague.week_of(float(at))
	server.opened = [at]
	server.rounds = {}
	LeagueRounds.reset()
	pin(float(at) - HOUR)
	fetch()
	Game.profile.flags[GuildLeague.IDLE_FLAG] = GuildLeague.prev_slot(at)
	pin(float(at) + 60.0)
	check(GuildLeague.live_slot(GuildLeague.now()) == at and not GuildLeague.live_round_info().is_empty(), "it is fought and can be watched")
	check(GuildLeague.round_state(at).state == "live", "live in the schedule")
	var before := GuildLeague.events(w, []).size()
	pin(float(at) + GuildWarData.DURATION + LeagueRounds.POST_DELAY + 5.0)
	check(GuildLeague.events(w, []).size() == before + 1, "it counts in the season's table")
	var state := GuildLeague.round_state(at)
	check(state.state == "done" and not (state.war as Dictionary).is_empty(), "with its placement in the schedule")
	check(GuildLeague.start_holder(GuildLeague.own_slot(day, 1)) == GuildLeague.holder_after(at), "18:00 begins with its castle holder")
	for i in 40:
		LeagueRounds.poll()
	check(server.rounds.has(at) and LeagueRounds.is_official(at), "its result is on the server")
	var points := int(Game.profile.get("guild_points", 0))
	check(GuildLeague.credit_idle_rounds() > 0, "and the hero's guild is credited for it (%d)" % points)
