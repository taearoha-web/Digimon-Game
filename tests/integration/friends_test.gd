extends Node
## The friends (Friends, OnlineFriends, FriendsScreen): asking a world player online (it
## answers some seconds later) and one offline (it answers once it is next in the game, by
## its own schedule), who came online, the limits, the save (kept, repaired, a broken one
## refused, the server's same rule), the talk ("แอดเพื่อนหน่อย" really makes a friend), the
## party invitation of a friend, the page's rows saying what WorldPlayers.state says, and the
## real players' lists as the server sends them (asks, answers, notices, a dropped line).
##   godot --headless --path . res://tests/integration/friends_test.tscn

var checks := 0
var failures := 0
var toasts: Array = []


class FakeTransport:
	extends RefCounted
	var sent: Array[String] = []

	func send_text(text: String) -> void:
		sent.append(text)

	func poll() -> Array:
		return []

	func last(t: String) -> Dictionary:
		for k in range(sent.size() - 1, -1, -1):
			var d: Variant = JSON.parse_string(sent[k])
			if d is Dictionary and String(d.get("t", "")) == t:
				return d
		return {}


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)
	else:
		print("  ok   ", message)


func _ready() -> void:
	Game.set_process(false)
	GameSettings.online_play = true
	WorldPlayers.persist = false
	Online.set_process(false)
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + 6.4 * 86400.0 - WorldPlayers.now()
	Game.new_profile(&"mage", "ลูน่าหาเพื่อน", FaceKit.default_look())
	Game.playing = true
	Game.toast.connect(func(text: String, _k: StringName): toasts.append(text))
	_asking()
	_limits()
	_saves()
	await _talk()
	await _screen()
	await _real()
	print("FRIENDS: %d checks, %d failures" % [checks, failures])
	if failures == 0:
		print("PASS")
	get_tree().quit(1 if failures > 0 else 0)


## A world player online (or not) at t, the k-th of them.
func _who(on: bool, t: float, k := 0) -> int:
	for i in WorldPlayers.size():
		if t >= WorldPlayers.joined_at(i) + 86400.0 and WorldPlayers.session_at(i, t).is_empty() != on and not Friends.has(i) and not Friends.is_asked(i):
			# (one whose session goes on for a while, so the answer comes within it)
			if on and WorldPlayers.session_at(i, t + 60.0).is_empty():
				continue
			if k == 0:
				return i
			k -= 1
	return -1


func _asking() -> void:
	var t := WorldPresence.clock()
	var a := _who(true, t)
	check(a >= 0 and Friends.list().is_empty(), "a new hero has no friends")
	check(Friends.ask(a, t) == "" and Friends.is_asked(a) and not Friends.has(a), "asking is a request, not yet a friend")
	check(Friends.ask(a, t) != "", "asked twice: said so")
	check((Friends.tick(t + 1.0).accepted as Array).is_empty(), "nobody answers within a second")
	var news := Friends.tick(t + Friends.ANSWER_MIN + Friends.ANSWER_SPREAD + 1.0)
	check(news.accepted == ([a] as Array[int]) and Friends.has(a) and not Friends.is_asked(a), "online: it said yes some seconds later")
	check((news.came as Array).is_empty(), "a friend who was here is not told as coming")
	check(Friends.ask(a, t) != "", "a friend is not asked again")
	# Offline: only once it is in the game again.
	var b := _who(false, t)
	check(b >= 0 and Friends.ask(b, t) == "", "someone offline can be asked")
	var from := t
	while WorldPlayers.session_at(b, from).is_empty() and from < t + 8.0 * 86400.0:
		from += 60.0
	var starts := float(WorldPlayers.session_at(b, from)[0])
	check(starts > t, "it comes back later (in %.1f h)" % ((starts - t) / 3600.0))
	check((Friends.tick(starts - 30.0).accepted as Array).is_empty() and Friends.is_asked(b), "it does not answer while offline")
	Friends.tick(starts + 10.0)
	check(Friends.has(b), "it answers once it is in the game")
	# Asked, and the hero comes back after its session: it answered while the hero was away.
	var c := _who(false, t, 1)
	Friends.ask(c, t)
	var at := t
	while WorldPlayers.session_at(c, at).is_empty():
		at += 60.0
	at = float(WorldPlayers.session_at(c, at)[1]) + 60.0
	check(WorldPlayers.session_at(c, at).is_empty() and Friends.answered(c, t, at), "answered in a session the hero missed")
	Friends.remove(c)
	check(not Friends.is_asked(c), "a request can be taken back")
	# Who comes online.
	var d := b
	var off := float(WorldPlayers.session_at(d, starts + 10.0)[1]) + 30.0
	if WorldPlayers.session_at(d, off).is_empty():
		Friends.tick(off)
		var back := off
		while WorldPlayers.session_at(d, back).is_empty():
			back += 60.0
		check((Friends.tick(back).came as Array).has(d), "a friend entering the game is told")
		check((Friends.tick(back + 1.0).came as Array).is_empty(), "once")
	Friends.remove(a)
	Friends.remove(b)
	check(Friends.list().is_empty(), "removed")
	check(Friends.ask(-1, t) != "" and Friends.ask(WorldPlayers.size() + 5, t) != "", "nobody there: refused")


func _limits() -> void:
	var t := WorldPresence.clock()
	var names := {}
	for k in Friends.MAX:
		names["คนที่ %d" % k] = 1
	Game.profile[Friends.KEY] = {"list": names}
	check(Friends.is_full() and Friends.ask(_who(true, t), t).contains("เต็ม"), "a full list takes nobody")
	check(Friends.list().is_empty(), "names the world does not know are not shown")
	Game.profile.erase(Friends.KEY)


func _saves() -> void:
	var t := WorldPresence.clock()
	var a := _who(true, t)
	Friends.befriend(a, t)
	Friends.ask(_who(false, t), t)
	var text := JSON.stringify(Game.profile)
	var back: Dictionary = JSON.parse_string(text)
	check(Game._valid_profile(back), "the save with friends is a valid one")
	Game._repair(back)
	check(back.friends == Game.profile.friends and back.friends.list[WorldPlayers.entry(a).name] is int, "kept whole, whole seconds again")
	for bad in [[], {"list": []}, {"list": {"x": "y"}}, {"list": {"x": -1}}, {"other": {}}, {"list": {"": 1}}, {"asked": {"x".repeat(25): 1}}, {"list": {"x": 1.5}}]:
		check(not Friends.valid(bad), "refused: %s" % str(bad).left(40))
	var old := Game.profile.duplicate(true)
	old.erase("friends")
	check(Game._valid_profile(old), "a save from before friends loads")
	var long := 0
	for i in WorldPlayers.size():
		long = maxi(long, String(WorldPlayers.entry(i).name).length())
	check(long <= Friends.NAME_MAX, "every name fits (%d)" % long)
	var src := FileAccess.get_file_as_string("res://hosting/accounts/server/accounts.js")
	check(src.contains("'friends' in profile") and src.contains("=== 'list' ? %d : %d" % [Friends.MAX, Friends.ASKED_MAX]) and src.contains("name.length > %d" % Friends.NAME_MAX), "the server checks the same shape")
	Game.profile.erase(Friends.KEY)


func _talk() -> void:
	var t := WorldPresence.clock()
	var chat := AiChat.new()
	add_child(chat)
	var a := _who(true, t)
	for text in ["แอดเพื่อนหน่อย", "ขอแอดได้ไหม", "เป็นเพื่อนกันนะ", "add friend"]:
		Game.profile.erase(Friends.KEY)
		chat.history.clear()
		var out := ChatBrain.reply(chat.request_body(a, text, "direct"))
		check(String(out.action) == "befriend", "\"%s\": %s" % [text, out.reply])
		chat.receive(a, out)
		check(Friends.has(a), "and it is a friend, as it said")
	var again := ChatBrain.reply(chat.request_body(a, "แอดเพื่อนหน่อย", "direct"))
	check(String(again.action) == "none" and not String(again.reply).contains("รับแอด"), "a friend already: %s" % again.reply)
	Friends.remove(a)
	for text in ["เพิ่มเพื่อนยังไง", "แอดเพื่อนตรงไหน", "ระบบเพื่อนคืออะไร"]:
		chat.history.clear()
		var how := ChatBrain.reply(chat.request_body(a, text, "world"))
		check(String(how.action) == "none" and String(how.reply).contains("เพิ่มเพื่อน"), "\"%s\": %s" % [text, how.reply])
	check(not Friends.has(a), "asking how makes no friend")
	# Answering another member never claims a friendship.
	var body := chat.request_body(a, "แอดเพื่อนหน่อย", "party")
	body["from"] = "คนอื่น"
	check(String(ChatBrain.reply(body).action) == "none", "a mate's line does nothing")
	chat.queue_free()
	await get_tree().process_frame


func _rows(screen: FriendsScreen) -> Array:
	return screen._list.get_children().filter(func(n): return not n.is_queued_for_deletion())


func _text(row: Node, id: String) -> String:
	return (row.find_child(id, true, false) as Label).text


func _screen() -> void:
	Game.profile.erase(Friends.KEY)
	var screen := FriendsScreen.new()
	add_child(screen)
	screen.set_process(false)
	screen.open_screen()
	check(_rows(screen).size() == 1 and _rows(screen)[0].name == "Empty", "no friends: told how to find some")
	screen._turn_to("find")
	var found := _rows(screen)
	check(found.size() > 0 and found.size() <= FriendsScreen.FOUND_MAX, "%d players online to ask" % found.size())
	var t := WorldPresence.clock()
	var ok := true
	for row in found:
		ok = ok and _text(row, "Status").contains("ออนไลน์")
	check(ok, "all of them online")
	# By name, someone offline too.
	var off := _who(false, t)
	var who := String(WorldPlayers.entry(off).name)
	screen.search = who
	screen._fill()
	var hit := _rows(screen).filter(func(r): return _text(r, "Who").begins_with(who + " "))
	check(hit.size() == 1 and _text(hit[0], "Status").contains("ออฟไลน์"), "%s is found by name" % who)
	(hit[0].find_child("AddFriend", true, false) as Button).pressed.emit()
	check(Friends.is_asked(off) and String(toasts[-1]).contains(who), "the button asks: %s" % toasts[-1])
	screen._turn_to("asks")
	check(_rows(screen).size() == 1 and _text(_rows(screen)[0], "Status").contains("รอเขาตอบรับ"), "it waits on the requests page")
	(_rows(screen)[0].find_child("Withdraw", true, false) as Button).pressed.emit()
	check(not Friends.is_asked(off), "and can be taken back there")
	# The friends page says what the world says.
	var ids: Array[int] = []
	for k in 6:
		var i := _who(k % 2 == 0, t)
		Friends.befriend(i, t)
		ids.append(i)
	screen._turn_to("friends")
	var rows := _rows(screen)
	check(rows.size() == 6, "six friends, six rows")
	var seen_off := false
	for row in rows:
		var name_text := _text(row, "Who")
		var i := -1
		for k in ids:
			if name_text.begins_with(String(WorldPlayers.entry(k).name) + " "):
				i = k
		var s := WorldPlayers.state(i, WorldPresence.clock())
		check(_text(row, "Status") == "● " + WorldPlayers.where_text(s, WorldPresence.clock()) and name_text.contains(WorldPlayers.level_text(s)), "%s: %s" % [name_text, _text(row, "Status")])
		check(bool(s.online) == (row.find_child("Invite", true, false) != null), "asked into the party only while online")
		check(not (bool(s.online) and seen_off), "the ones online first")
		seen_off = seen_off or not bool(s.online)
	check(screen._title.text.contains("3 จาก 6"), "the title counts: %s" % screen._title.text)
	# Removing asks once more.
	var first := rows[0] as Node
	(first.find_child("Remove", true, false) as Button).pressed.emit()
	check(Friends.list().size() == 6, "one press of ลบเพื่อน removes nobody")
	(_rows(screen)[0].find_child("Remove", true, false) as Button).pressed.emit()
	check(Friends.list().size() == 5 and _rows(screen).size() == 5, "the second one does")
	# A friend comes to the party from anywhere and does not stay with its own.
	var refuser := -1
	for i in WorldPlayers.size():
		if not WorldPlayers.session_at(i, WorldPresence.clock()).is_empty() and WorldParties.refuses(i, WorldPresence.clock()):
			refuser = i
			break
	if refuser >= 0:
		Game.profile["level"] = WorldPlayers.state(refuser, WorldPresence.clock()).level
		var before := Game.party_invite(refuser)
		check(before.contains("ตี้กับ"), "a stranger stays with its party: %s" % before)
		Friends.befriend(refuser)
		check(Game.party_invite(refuser) == "", "a friend comes")
		Game.party_clear() if Game.has_method("party_clear") else Game.party_kick(refuser)
	# The clock tells the HUD.
	var counts: Array = []
	screen.counted.connect(func(a: int, b: int): counts.append([a, b]))
	screen._tick()
	check(counts.size() == 1 and int(counts[0][0]) == Friends.online_count(), "the HUD hears how many are online")
	# How long a full page takes to build.
	for i in WorldPlayers.size():
		if Friends.is_full():
			break
		if WorldPresence.clock() >= WorldPlayers.joined_at(i):
			Friends.befriend(i)
	var began := Time.get_ticks_usec()
	screen._fill()
	print("  info %d friends built in %.0f ms" % [Friends.list().size(), float(Time.get_ticks_usec() - began) / 1000.0])
	screen.close_screen()
	screen.queue_free()
	Game.profile.erase(Friends.KEY)
	await get_tree().process_frame


func _card(id: String, who: String, on: bool, ago := 0) -> Dictionary:
	return {"id": id, "name": who, "cls": "warrior", "level": 40, "stars": 0, "online": on, "ago": ago}


func _player(id: String, who: String, zone: String) -> Dictionary:
	return {"id": id, "user": who, "name": who, "cls": "warrior", "level": 41, "stars": 0, "look": {}, "zone": zone, "pos": [0, 0, 0], "yaw": 0, "hp": 10, "max_hp": 10}


func _real() -> void:
	var line := FakeTransport.new()
	Online.use_transport(line)
	var f := Online.friends
	Online._dispatch({"t": "welcome", "you": {"id": "me", "user": "me"}, "players": [_player("p2", "ทอร์", "town")]})
	check(f.ask("p2") != "" and line.last("friend_req").is_empty(), "before the server's lists nothing is asked")
	toasts.clear()
	Online._dispatch({"t": "friends", "friends": [], "asks": [], "asked": []})
	check(f.ready_now and toasts.is_empty(), "empty lists: ready, nothing to say")
	check(f.ask("p2") == "" and line.last("friend_req").get("to") == "p2", "asked: friend_req")
	Online._dispatch({"t": "friends", "friends": [], "asks": [], "asked": [_card("p2", "ทอร์", true)]})
	check(f.is_asked("p2") and f.ask("p2") != "", "waiting for the answer")
	Online._dispatch({"t": "friends", "friends": [_card("p2", "ทอร์", true)], "asks": [], "asked": []})
	check(f.has("p2") and toasts.any(func(x): return String(x).contains("ทอร์ ตอบรับ")), "said yes: %s" % toasts)
	check(f.online_count() == 1 and f.is_here("p2"), "online as the room says")
	var screen := FriendsScreen.new()
	add_child(screen)
	screen.set_process(false)
	screen.open_screen()
	var row: Node = _rows(screen)[0]
	check(_text(row, "Status").contains("ผู้เล่นจริง · ออนไลน์") and _text(row, "Who").contains("Lv.41"), "its row: %s" % _text(row, "Status"))
	# It leaves: offline, how long ago; back after a while: told once.
	f.list.p2.at -= 3 * 3600 * 1000
	Online._dispatch({"t": "look", "id": "p2", "look": {}, "level": 43, "stars": 0})
	Online._dispatch({"t": "leave", "id": "p2"})
	check(f.ago(f.list.p2) < 5.0 and int(f.card("p2").level) == 43, "last seen as it left, not as its card came")
	screen._fill()
	check(f.online_count() == 0 and _text(_rows(screen)[0], "Status").contains("ออฟไลน์"), "gone: %s" % _text(_rows(screen)[0], "Status"))
	toasts.clear()
	Online._dispatch({"t": "join", "player": _player("p2", "ทอร์", "town")})
	check(not toasts.any(func(x): return String(x).contains("เพื่อนเข้าเกม")), "back within minutes (a phone changing networks): not told")
	Online._dispatch({"t": "leave", "id": "p2"})
	f._told["p2"] = Time.get_ticks_msec() - OnlineFriends.NOTICE_GAP_MS - 1
	Online._dispatch({"t": "join", "player": _player("p2", "ทอร์", "town")})
	check(toasts.any(func(x): return String(x).contains("เพื่อนเข้าเกมแล้ว: ทอร์")), "back later: told")
	# Someone asks the hero.
	Online._dispatch({"t": "friends", "friends": [_card("p2", "ทอร์", true)], "asks": [_card("p3", "มิ้นท์", false, 7200)], "asked": []})
	await get_tree().process_frame
	check(f._cards.has("p3"), "a request shows its card")
	screen._turn_to("asks")
	row = _rows(screen)[0]
	check(_text(row, "Status").contains("ขอเป็นเพื่อน") and _text(row, "Status").contains("2 ชม.ก่อน"), "and waits on the page: %s" % _text(row, "Status"))
	(row.find_child("Accept", true, false) as Button).pressed.emit()
	check(line.last("friend_answer") == {"t": "friend_answer", "from": "p3", "ok": true}, "yes: friend_answer")
	toasts.clear()
	Online._dispatch({"t": "friends", "friends": [_card("p2", "ทอร์", true), _card("p3", "มิ้นท์", false, 7200)], "asks": [], "asked": []})
	check(f.list.size() == 2 and not f._cards.has("p3") and toasts.any(func(x): return String(x).contains("เป็นเพื่อนกับ มิ้นท์")), "friends, the card is gone")
	f.remove("p3")
	check(line.last("friend_del").get("id") == "p3", "removed: friend_del")
	# Nonsense from the wire changes nothing it should not.
	Online._dispatch({"t": "friends", "friends": [7, {"id": ""}, {"id": "me", "name": "me"}, {"id": "p4", "name": 5, "cls": "none", "level": "x", "ago": -4}], "asks": "x"})
	check(f.list.keys() == ["p4"] and f.list.p4.level == 1 and f.list.p4.cls == "" and f.asks.is_empty(), "malformed cards are read safely")
	Online._dispatch({"t": "friends", "friends": [_card("p2", "ทอร์", true)], "asks": [], "asked": []})
	# The line drops: the name stays, the status is not known.
	Online.use_transport(null)
	screen._turn_to("friends")
	check(not f.ready_now and _text(_rows(screen)[0], "Status").contains("ยังไม่ทราบสถานะ") and f.online_count() == 0, "dropped: %s" % _text(_rows(screen)[0], "Status"))
	screen.queue_free()
	await get_tree().process_frame
