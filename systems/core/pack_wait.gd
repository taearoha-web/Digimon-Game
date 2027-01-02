class_name PackWait
extends RefCounted
## On the web the big files that only certain maps need (MapFiles: the monsters' bodies, the
## map's music and picture) arrive after the game has started (tools/web/pack_store.js). Before
## a trip the game asks here whether the files of the map ahead are on the device, and waits
## for them behind the loading screen (Main._fetch_map). Anywhere else they always are.

## How the files of a trip stand: bytes there and bytes in all, and whether the network has
## stopped answering.
class State:
	var done := true
	var have := 0.0
	var total := 0.0
	var trouble := false
	## A newer build is out and these files are to be had no more: the page must open again.
	var gone := false


## Set by tests: answers in the page's place ({"have", "total", "trouble"}).
static var stand_in := Callable()


## Whether these files (res:// paths) can be read at once.
static func here(files: PackedStringArray) -> bool:
	return files.is_empty() or _ask("has", files).done


## Wants these files next, ahead of everything else, and says how far they are.
static func want(files: PackedStringArray) -> State:
	return State.new() if files.is_empty() else _ask("want", files)


## Opens the page again with the newest build (the game is saved by then).
static func renew() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.toonOffline ? window.toonOffline.applyUpdate() : location.reload()", true)


static func _ask(what: String, files: PackedStringArray) -> State:
	var state := State.new()
	var raw: Variant = ""
	if stand_in.is_valid():
		raw = stand_in.call(what, files)
	elif OS.has_feature("web"):
		raw = JavaScriptBridge.eval("window.toonPack && window.toonPack.%s ? window.toonPack.%s(%s) : ''" % [what, what, JSON.stringify(files)], true)
	var parts := String(raw).split(",") if raw is String else PackedStringArray()
	if parts.size() == 3:
		state.have = float(parts[0])
		state.total = float(parts[1])
		state.trouble = parts[2] != "0"
		state.gone = parts[2] == "2"
		state.done = state.have >= state.total
	return state
