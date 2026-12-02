class_name StallSold
extends RefCounted
## The lots bought from the world players' market stalls (StallStock), for everyone: a lot
## any character bought is gone from that keeper's stall until it restocks, for every
## character of this device (one file beside the slots, PATH) and, online, for every
## player (the server's book: Online "ai_stall_buy" out, "ai_stall_state" / "ai_stall_sold"
## in; hosting/worker/online/room.mjs ai_stall_buy). A lot is "keeper|window|k"
## (StallStock.sold_key); each is kept until KEEP after it was bought (a window is
## StallStock.RESTOCK).
const PATH := "user://toon_tale_stall_sold.json"
const KEEP := 3.0 * 3600.0
const MAX_KEYS := 4000

static var _sold := {}
static var _loaded := false


## Whether lot `key` was bought by anyone (this device or, online, another player).
static func has(key: String) -> bool:
	_ensure()
	return _sold.has(key)


## A lot bought on this device: gone for its other characters, and told to the server.
static func mark(key: String) -> void:
	_ensure()
	if _sold.has(key):
		return
	_sold[key] = Time.get_unix_time_from_system()
	_save()
	Online.send("ai_stall_buy", {"key": key})


## The server's book of lots sold (on joining) or one more lot another player bought.
static func receive(msg: Dictionary) -> void:
	_ensure()
	var now := Time.get_unix_time_from_system()
	var keys: Array = []
	if String(msg.get("t", "")) == "ai_stall_state" and msg.get("keys") is Array:
		keys = msg.keys
	elif msg.get("key") is String:
		keys = [msg.key]
	var changed := false
	for k in keys.slice(0, MAX_KEYS):
		if k is String and _valid(k) and not _sold.has(k):
			_sold[k] = now
			changed = true
	if changed:
		_save()


static func _valid(key: String) -> bool:
	var parts := key.split("|")
	return parts.size() == 3 and parts[0] != "" and parts[0].length() <= 24 and parts[1].is_valid_int() and parts[2].is_valid_int()


static func _ensure() -> void:
	if _loaded:
		return
	_loaded = true
	_sold.clear()
	if not FileAccess.file_exists(PATH):
		return
	var text := FileAccess.get_file_as_string(PATH)
	var data: Variant = JSON.parse_string(text) if text != "" else null
	if not data is Dictionary:
		return
	var now := Time.get_unix_time_from_system()
	for k in data:
		var at: Variant = data[k]
		if k is String and _valid(k) and (at is float or at is int) and now - float(at) < KEEP:
			_sold[k] = float(at)


static func _save() -> void:
	var now := Time.get_unix_time_from_system()
	for k in _sold.keys():
		if now - float(_sold[k]) >= KEEP:
			_sold.erase(k)
	if _sold.size() > MAX_KEYS:
		var keys := _sold.keys()
		keys.sort_custom(func(a, b): return float(_sold[a]) < float(_sold[b]))
		for k in keys.slice(0, _sold.size() - MAX_KEYS):
			_sold.erase(k)
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_sold))
		f.close()


## Tests: forget everything (and the file).
static func reset() -> void:
	_sold.clear()
	_loaded = true
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
