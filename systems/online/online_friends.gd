class_name OnlineFriends
extends Node
## The hero's friends among the real players (Online.friends; docs/ONLINE_PROTOCOL.md
## "Friends"). The server keeps the lists by account and sends the whole of them (`friends`)
## after the welcome and after every change; whether a friend is online follows the room's own
## join / leave (Online.players), its zone too. Nothing is saved in the game.
##
## A new request asks with a card (OnlineAsk) that can be left for later: it waits on the
## friends page. `ready` is false until the server has sent the lists on this connection:
## the names known from before are still shown, their status is not (nobody knows it then).

signal changed

const LIST_MAX := 200
## A friend coming back this soon after the last notice (a phone changing networks) is not
## told again.
const NOTICE_GAP_MS := 5 * 60_000
const ASK_SECONDS := 30.0

## True while the lists are the server's of this connection.
var ready_now := false
## id -> card {id, name, cls, level, stars, online, ago, at (msec it was received)}.
var list := {}
## Who asked the hero, and whom the hero asked, unanswered: id -> card.
var asks := {}
var asked := {}
var _cards := {}
var _told := {}
var _account := ""


func _ready() -> void:
	Online.message.connect(_on_message)
	Online.disconnected.connect(_on_disconnected)
	Online.player_joined.connect(_on_joined)
	Online.player_left.connect(_on_left)


func has(id: String) -> bool:
	return list.has(id)


func is_asked(id: String) -> bool:
	return asked.has(id)


## Whether friend `id` is in the game now (false when that is not known: see ready_now).
func is_here(id: String) -> bool:
	return ready_now and Online.players().has(id)


func online_count() -> int:
	var n := 0
	for id in list:
		n += 1 if is_here(id) else 0
	return n


## Asks real player `id` to be friends (they must be online). "" when it was sent.
func ask(id: String) -> String:
	var who := Online.display_name(Online.player(id))
	if not Online.is_online():
		return "ยังไม่ได้เชื่อมต่อออนไลน์"
	if not ready_now:
		return "เซิร์ฟเวอร์ยังส่งรายชื่อเพื่อนมาไม่ถึง ลองใหม่อีกครั้ง"
	if has(id):
		return "เป็นเพื่อนกับ %s อยู่แล้ว" % who
	if is_asked(id):
		return "ส่งคำขอถึง %s ไปแล้ว รอตอบรับอยู่" % who
	if not Online.players().has(id):
		return "%s ออฟไลน์อยู่ ขอเป็นเพื่อนได้ตอนที่เขาออนไลน์" % who
	Online.send("friend_req", {"to": id})
	return ""


func answer(id: String, ok: bool) -> void:
	if asks.has(id):
		Online.send("friend_answer", {"from": id, "ok": ok})


## Ends the friendship, or takes the request back.
func remove(id: String) -> void:
	Online.send("friend_del", {"id": id})


## Seconds since friend `card` was last in the game.
func ago(card: Dictionary) -> float:
	return float(card.ago) + float(Time.get_ticks_msec() - int(card.at)) / 1000.0


## What is known of friend `id` now: the room's own record while it is online, else its card.
func card(id: String) -> Dictionary:
	var known: Dictionary = list.get(id, asks.get(id, asked.get(id, {})))
	var here: Dictionary = Online.players().get(id, {})
	if here.is_empty():
		return known
	var out := known.duplicate()
	for key in ["name", "cls", "level", "stars", "zone"]:
		out[key] = here[key]
	return out


func _on_disconnected() -> void:
	ready_now = false
	for id in _cards.keys():
		OnlineAsk.withdraw(_cards[id])
	_cards.clear()
	changed.emit()


## A friend leaving is only told by the room's own `leave`: last seen now, as it was then.
func _on_left(id: String) -> void:
	if not ready_now:
		return
	if list.has(id):
		list[id]["ago"] = 0.0
		list[id]["at"] = Time.get_ticks_msec()
	changed.emit()


func _on_joined(id: String) -> void:
	if not ready_now:
		return
	changed.emit()
	if not has(id):
		return
	var now := Time.get_ticks_msec()
	# (A party member coming back is told by Online itself.)
	if now - int(_told.get(id, -NOTICE_GAP_MS)) >= NOTICE_GAP_MS and not (Online.party().get("members", []) as Array).has(id):
		Game.say("เพื่อนเข้าเกมแล้ว: %s" % Online.display_name(Online.player(id)), &"info")
	_told[id] = now


func _on_message(type: String, msg: Dictionary) -> void:
	# What a friend is now is what its card says once it has left.
	if type == "look" or type == "join":
		var from: Variant = msg.get("player") if type == "join" else msg
		var id := Online.id_of(from.get("id")) if from is Dictionary else ""
		if list.has(id) and Online.players().has(id):
			for key in ["name", "cls", "level", "stars"]:
				list[id][key] = Online.players()[id][key]
	if type != "friends":
		return
	if _account != Online.my_id():
		_account = Online.my_id()
		_told.clear()
	var was_ready := ready_now
	var old := list
	var waited := asked
	var old_asks := asks
	list = _cards_of(msg.get("friends"))
	asks = _cards_of(msg.get("asks"))
	asked = _cards_of(msg.get("asked"))
	ready_now = true
	if was_ready:
		for id in list:
			if old.has(id):
				continue
			_told[id] = Time.get_ticks_msec()
			Game.say(("%s ตอบรับเป็นเพื่อนแล้ว" if waited.has(id) else "เป็นเพื่อนกับ %s แล้ว") % list[id].name, &"success")
		for id in asks:
			if not old_asks.has(id):
				_show(asks[id])
	else:
		# Friends already here when the hero came are not news.
		for id in list:
			_told[id] = Time.get_ticks_msec() if Online.players().has(id) else int(_told.get(id, -NOTICE_GAP_MS))
		if not asks.is_empty():
			Game.say("มีคำขอเป็นเพื่อนรอคุณ %d คำขอ (ปุ่ม เพื่อน)" % asks.size(), &"info")
	for id in _cards.keys():
		if not asks.has(id):
			OnlineAsk.withdraw(_cards[id])
			_cards.erase(id)
	changed.emit()


## The card of a new request. Left alone it goes away and the request waits on the page.
func _show(from: Dictionary) -> void:
	var id := String(from.id)
	var cls := ClassData.get_class_data(StringName(from.cls)) if String(from.cls) != "" else {}
	var text := "%s ขอเป็นเพื่อน\n(ผู้เล่นจริง · Lv.%d%s%s)" % [from.name, int(from.level), " ★%d" % int(from.stars) if int(from.stars) > 0 else "", " · %s" % cls.name if not cls.is_empty() else ""]
	_cards[id] = OnlineAsk.find_or_make(self).ask(text, "รับเป็นเพื่อน", "ไม่ล่ะ", ASK_SECONDS, func(ok: bool):
		_cards.erase(id)
		answer(id, ok), true)


## Every card of a list that is well-formed, by id.
func _cards_of(raw: Variant) -> Dictionary:
	var out := {}
	if not raw is Array:
		return out
	for c in (raw as Array).slice(0, LIST_MAX):
		if not c is Dictionary:
			continue
		var id := Online.id_of(c.get("id"))
		if id == "" or id == Online.my_id():
			continue
		var who := str(c.get("name", "")).strip_edges().left(Online.NAME_MAX)
		var cls := str(c.get("cls", ""))
		out[id] = {"id": id, "name": who if who != "" else "ผู้เล่น", "cls": cls if ClassData.CLASSES.has(StringName(cls)) else "",
			"level": clampi(Online.num(c.get("level"), 1), 1, Game.MAX_LEVEL), "stars": clampi(Online.num(c.get("stars"), 0), 0, Game.PARAGON_MAX),
			"online": c.get("online") == true, "ago": maxf(0.0, Online.num_f(c.get("ago"), 0.0)), "at": Time.get_ticks_msec()}
	return out
