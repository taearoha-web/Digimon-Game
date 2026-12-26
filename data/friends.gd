class_name Friends
extends RefCounted
## The hero's friends among the world players (the real players' friends live on the server:
## OnlineFriends). Asking is a request like between people: a player online answers it some
## seconds later, one who is offline once it is next in the game (its real schedule,
## WorldPlayers.session_at), and it is a friend only from then on. What is shown of a friend
## (online, where, what it is doing, when it was last seen) is WorldPlayers.state, the
## same the registry reads.
##
## A friend may be asked into the party from anywhere (FriendsScreen) and never answers that
## it would rather stay with its own party (Game.party_invite); the level rule is the same as
## for everyone.
##
## Saved as profile["friends"]: {list: {name: since}, asked: {name: when}} (unix times). By
## name, as an index would mean someone else after the roster grew.

const KEY := "friends"
const MAX := 100
const ASKED_MAX := 50
const NAME_MAX := 24
## Seconds an online player takes to answer (its name and the asking pick them).
const ANSWER_MIN := 2.0
const ANSWER_SPREAD := 5.0

## Who of the friends was online at the last tick, to tell who just came (for one hero).
static var _online := {}
static var _online_of := ""


static func _part(key: String) -> Dictionary:
	if not Game.has_profile or not Game.profile.get(KEY) is Dictionary:
		return {}
	var v: Variant = (Game.profile[KEY] as Dictionary).get(key)
	return v if v is Dictionary else {}


static func _write(key: String) -> Dictionary:
	if not Game.profile.get(KEY) is Dictionary:
		Game.profile[KEY] = {}
	var book: Dictionary = Game.profile[KEY]
	if not book.get(key) is Dictionary:
		book[key] = {}
	return book[key]


static func has(i: int) -> bool:
	return i >= 0 and _part("list").has(String(WorldPlayers.entry(i).name))


static func is_asked(i: int) -> bool:
	return i >= 0 and _part("asked").has(String(WorldPlayers.entry(i).name))


## The friends' indices (a name the world does not know is left out, not forgotten).
static func list() -> Array[int]:
	return _indices("list")


## Whom the hero asked and who has not answered yet.
static func asked() -> Array[int]:
	return _indices("asked")


static func _indices(key: String) -> Array[int]:
	var out: Array[int] = []
	for who in _part(key):
		var i := WorldPlayers.index_of(String(who))
		if i >= 0:
			out.append(i)
	return out


## Whether there is no room for another friend (a request holds its place).
static func is_full() -> bool:
	return _part("list").size() + _part("asked").size() >= MAX


## Asks world player i to be friends. "" when the request went out, otherwise why not.
static func ask(i: int, t := -1.0) -> String:
	t = WorldPresence.clock() if t < 0.0 else t
	if not Game.has_profile or i < 0 or i >= WorldPlayers.size() or t < WorldPlayers.joined_at(i):
		return "ไม่พบผู้เล่น"
	var who := String(WorldPlayers.entry(i).name)
	if has(i):
		return "เป็นเพื่อนกับ %s อยู่แล้ว" % who
	if is_asked(i):
		return "ส่งคำขอถึง %s ไปแล้ว รอตอบรับอยู่" % who
	if is_full():
		return "รายชื่อเพื่อนเต็มแล้ว (สูงสุด %d คน)" % MAX
	if _part("asked").size() >= ASKED_MAX:
		return "มีคำขอที่รอตอบรับเต็มแล้ว (%d คำขอ)" % ASKED_MAX
	_write("asked")[who] = int(t)
	Game.save_soon()
	return ""


## The player said yes at once (it was asked in a talk: ChatMind "friend"). "" when friends now.
static func befriend(i: int, t := -1.0) -> String:
	t = WorldPresence.clock() if t < 0.0 else t
	if has(i):
		return ""
	if not is_asked(i):
		var why := ask(i, t)
		if why != "":
			return why
	_accept(i, t)
	return ""


static func _accept(i: int, t: float) -> void:
	var who := String(WorldPlayers.entry(i).name)
	_write("asked").erase(who)
	_write("list")[who] = int(t)
	_online[who] = not WorldPlayers.session_at(i, t).is_empty()
	Game.save_soon()


## Ends the friendship, or takes the request back.
static func remove(i: int) -> void:
	var who := String(WorldPlayers.entry(i).name)
	for key in ["list", "asked"]:
		if _part(key).has(who):
			_write(key).erase(who)
			Game.save_soon()
	_online.erase(who)


## Whether player i, asked at `when`, has answered by t: it was in the game for its
## answering time since then.
static func answered(i: int, when: float, t: float) -> bool:
	var wait := ANSWER_MIN + float(absi(hash("friend|%s|%d" % [WorldPlayers.entry(i).name, int(when)])) % 1000) / 1000.0 * ANSWER_SPREAD
	var s := WorldPlayers.session_at(i, t)
	if not s.is_empty():
		return t >= maxf(when, float(s[0])) + wait
	return float(WorldPlayers.state(i, t).last_seen) >= when + wait


## What changed by t: {accepted: [who said yes], came: [friends who just came online]}. The
## first look at a hero's friends tells nobody came: they were there before the hero.
static func tick(t := -1.0) -> Dictionary:
	var out := {"accepted": [] as Array[int], "came": [] as Array[int]}
	if not Game.has_profile:
		return out
	t = WorldPresence.clock() if t < 0.0 else t
	var hero := "%d|%s" % [Game.slot, Game.profile.get("name", "")]
	if hero != _online_of:
		_online_of = hero
		_online.clear()
	for i in asked():
		if answered(i, float(_part("asked")[String(WorldPlayers.entry(i).name)]), t):
			_accept(i, t)
			out.accepted.append(i)
	for i in list():
		var who := String(WorldPlayers.entry(i).name)
		var on := not WorldPlayers.session_at(i, t).is_empty()
		if on and not bool(_online.get(who, true)):
			out.came.append(i)
		_online[who] = on
	return out


static func online_count(t := -1.0) -> int:
	t = WorldPresence.clock() if t < 0.0 else t
	var n := 0
	for i in list():
		if not WorldPlayers.session_at(i, t).is_empty():
			n += 1
	return n


# --- Saves --------------------------------------------------------------------------

static func _time_ok(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floor(float(v)) and float(v) >= 0.0 and float(v) <= 1.0e11


## Whether a saved profile["friends"] has the right shape (before _repair).
static func valid(v: Variant) -> bool:
	if not v is Dictionary:
		return false
	for key in v:
		if not key is String or key not in ["list", "asked"] or not v[key] is Dictionary:
			return false
		if (v[key] as Dictionary).size() > (MAX if key == "list" else ASKED_MAX):
			return false
		for who in v[key]:
			if not who is String or who == "" or String(who).length() > NAME_MAX or not _time_ok(v[key][who]):
				return false
	return true


## Ints back from JSON floats; a broken book is dropped.
static func repair(data: Dictionary) -> void:
	if not data.has(KEY):
		return
	if not valid(data[KEY]):
		data.erase(KEY)
		return
	for key in data[KEY]:
		for who in data[KEY][key]:
			data[KEY][key][who] = int(data[KEY][key][who])
