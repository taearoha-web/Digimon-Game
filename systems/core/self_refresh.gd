class_name SelfRefresh
extends RefCounted
## The game reopens itself before iOS closes it (web, iPhone / iPad only).
##
## The page's wasm memory only ever grows, and iOS Safari closes a page that holds too
## much without a word. Only a fresh page gives the memory back. So when the hero leaves a
## map for another one and memory is nearly full (or the page has been open as long as the
## ones iOS closed), Main.go saves, hands what a save does not hold (the party, riding, whom
## the hero follows) to the next page in PATH, and the page reloads by itself
## (window.toonRefresh, tools/web/session.js). The new page skips the start button, the
## account screen and the title and builds the map the hero was on the way to, at the
## entrance it would have come out of. The prompt after Game.IOS_REST_SECONDS in one map
## (Game._watch_ios_rest) does the same on the spot.
##
## Nothing is lost if any step fails: the page only reloads once every file is read back
## from the browser's storage as written, and otherwise the trip simply goes on. The page
## that comes back is marked once, for two minutes: closed again while loading, the game
## opens at its normal start screen.
##
## The phone closed the page all the same (or the graphics were lost, the engine stopped, a
## new version was taken, the player pressed reload): while a hero plays, the page keeps
## where it is (`keep`, every few seconds, in localStorage: nothing of a save), and the page
## that opens next goes straight on from there in the same way ("fell"). At most once in a
## row: a page that was closed again soon after opens at its normal start screen.

# --- When ---------------------------------------------------------------------------
# What is known:
# - the wasm heap starts at 320 MB (tools/engine/build_options.py), a walk from the meadow
#   to the crowded village and back stayed inside it, and it grows a fifth at a time (384,
#   461) and never shrinks: the first step already is more than those maps ask for;
# - an iPhone page of v0.9.4 was closed soon after such a step, at a 199 MB heap with the
#   163 MB game pack held beside it (now on disk);
# - five more were closed after 20-35 minutes with memory, video and frame rate steady;
# - video memory comes back by itself at every map change (measured: village 184 MB, the
#   field after it 99): a refresh gains nothing there, so it is not asked about.

## Never sooner than this after the page was opened (seconds): a refresh costs the player
## half a minute, and the first maps of a page make its memory grow anyway.
const MIN_SECONDS := 8 * 60
## The same for a page that is itself the result of a refresh: memory that is high again at
## once is what these maps need, and another refresh would not give any back.
const AGAIN_SECONDS := 15 * 60
## Nearly full (MB): the first step over the heap a page starts with.
const HEAP_NEAR := 380.0
## ... and grown this much since the page's first map (MB), so there is something to give
## back: less than any step, more than a reading's jitter.
const HEAP_GROWN := 24.0
## Open this long, a heap that has grown a step is reason enough, however small it is ...
const GROWN_SECONDS := 15 * 60
## ... and open this long the page is refreshed at the next map change whatever memory
## says: the five steady sessions were closed from here on.
const LONG_SECONDS := 20 * 60
## After a refresh that could not be done (the storage did not answer), not again for:
const RETRY_SECONDS := 3 * 60
## The page's answer is waited for this long; it gives up itself well before.
const ANSWER_SECONDS := 25.0

## Maps a refresh would cost something in, whether the hero comes from or goes to them: the
## run, the match or the war would be lost (zone data keys).
const RUN_KEYS: Array[String] = ["guildwar", "pvp", "arena", "tower", "raid", "dungeon", "maze", "ascend_trial", "story_stage"]
## A member's guild gathers for its league round this long before it starts and goes in
## during the first minute (seconds): not then. Whoever fights is in the war's own map.
const LEAGUE_NEAR := GuildLeague.LOBBY_OPEN
const LEAGUE_START := 60

const PATH := "user://toon_tale_refresh.json"
const VERSION := 1
## The line under the loading bar, before the page closes and while the map is built again.
const MESSAGE := "กำลังคืนหน่วยความจำ แล้วกลับไปเล่นต่อ"
## The same for a hero whose page was closed under it, and what it is told once it is back.
const FELL_MESSAGE := "กำลังพากลับไปเล่นต่อจากที่ค้างไว้"
const FELL_TOLD := "หน้าเกมถูกปิดไป พากลับมาเล่นต่อให้แล้ว"

## The heap in the page's first map (MB; 0 until read).
static var base_heap := 0.0
## This page is the result of a refresh.
static var returned := false
## A page that came back by itself has no sound until the first touch (the browser's rule):
## a silent mixer is no sign of trouble until it has run once (Game._watch_audio_stall).
static var awaiting_touch := false
## The hero was in a guild war when its page was closed: it goes straight back into it, without
## the question a normal start asks (Main._first_map; once).
static var into_war := false
## Tests: seconds since the page was opened (-1 reads the clock), and the page's side
## ({problem, forced, begin, state, cancel, back, arrived} as in window.toonRefresh).
static var up_override := -1.0
static var page: Object = null
static var _not_before := 0.0
## Where the hero stood, for the map it is put back into ({} otherwise; take_place).
static var _place := {}


## Why a page with these readings refreshes itself, "" when it need not: "heap" nearly
## full, "grown" open for a while and grown a step, "long" open too long.
## r: {up (seconds), heap, base_heap (MB), returned}.
static func due(r: Dictionary) -> String:
	var up := float(r.get("up", 0.0))
	if up < float(AGAIN_SECONDS if bool(r.get("returned", false)) else MIN_SECONDS):
		return ""
	var heap := float(r.get("heap", 0.0))
	var base := float(r.get("base_heap", 0.0))
	# Without a first reading nothing is known to have grown.
	var grown := base > 0.0 and heap - base >= HEAP_GROWN
	if grown and heap >= HEAP_NEAR:
		return "heap"
	if grown and up >= float(GROWN_SECONDS):
		return "grown"
	return "long" if up >= float(LONG_SECONDS) else ""


## Seconds since the page was opened.
static func up() -> float:
	return up_override if up_override >= 0.0 else Time.get_ticks_msec() / 1000.0


static func readings() -> Dictionary:
	return {"up": up(), "heap": MemoryGuard.heap_mb, "video": MemoryGuard.video_mb,
		"base_heap": base_heap, "returned": returned}


## The page's first map is up: what memory is measured against (Game, every few seconds).
static func note_base() -> void:
	if base_heap > 0.0 or MemoryGuard.heap_mb <= 0.0:
		return
	base_heap = MemoryGuard.heap_mb


## Whether a refresh loses nothing in this map: no war, match, tower, dungeon or trial.
static func map_ok(id: StringName) -> bool:
	if Online.is_instanced(id):
		return false
	var data := ZoneData.get_zone(id)
	for key in RUN_KEYS:
		if bool(data.get(key, false)):
			return false
	return true


## What speaks against a refresh now ("" nothing), for a hero on its way to map `to` or,
## when `to` is the map it stands in, on the spot.
static func blocked(main: Node, to: StringName) -> String:
	if main == null or not Game.has_profile or not Game.playing or Game.needs_class():
		return "not_playing"
	if main.get("title_screen") != null or main.get("class_screen") != null:
		return "title"
	var zone: Zone = main.get("zone")
	if zone == null or not is_instance_valid(zone) or not zone.is_built:
		return "loading"
	if bool(main.call("_screen_open")):
		return "screen"
	if not map_ok(zone.zone_id) or not map_ok(to):
		return "run"
	if Game.guildwar_resuming or Game.guildwar_rejoin_left() > 0 or GuildWarSpectate.is_pending() or Online.travel_room != &"":
		return "war"
	if Game.guild() > 0:
		var t := GuildLeague.now()
		var live := GuildLeague.live_slot(t)
		if float(GuildLeague.next_slot(t)) - t < float(LEAGUE_NEAR) or (live >= 0 and t - float(live) < float(LEAGUE_START)):
			return "league"
	if zone.hero == null or not is_instance_valid(zone.hero) or zone.hero.is_dead():
		return "dead"
	var tutorial: Tutorial = main.get("tutorial")
	if tutorial != null and tutorial.step != 0:
		return "tutorial"
	var story: StoryChapter = main.get("story")
	if story != null and (not story.escort.is_empty() or is_instance_valid(story._ending)):
		return "story"
	var trade: OnlineTrade = main.get("trade")
	var duel: OnlineDuel = main.get("duel")
	if (trade != null and trade.is_open()) or (duel != null and duel.is_active()):
		return "trade"
	# A save just restored from a backup: the start screen asks which one to keep.
	if FileAccess.file_exists(SaveBackup.RESTORED_MARKER):
		return "restored"
	# On the spot the monsters start afresh: not in the middle of a boss.
	if to == zone.zone_id:
		for node in zone.get_tree().get_nodes_in_group("mobs"):
			var mob := node as Mob
			if mob != null and mob.is_boss and not mob.is_dead() and mob.hp < mob.max_hp:
				return "boss"
	return ""


## Leading a party of real players with someone else connected: the server hands the lead
## to them the moment this page closes, and does not hand it back.
static func leads_party() -> bool:
	if not Online.in_party() or String(Online.party().get("leader", "")) != Online.my_id():
		return false
	return Array(Online.party().get("members", [])).size() - Online.party_away().size() > 1


## The hero is about to leave its map for map `to` (Main.go, before anything changes): why
## the page should be reopened on the way, "" when it should not.
static func wanted(main: Node, to: StringName) -> String:
	if up() < _not_before or not (OS.has_feature("web") or page != null):
		return ""
	var reason := due(readings()) if MemoryGuard.ios() else ""
	if reason == "" and _ask("forced") == "1":
		reason = "test"
	if reason == "" or blocked(main, to) != "":
		return ""
	# The lead of a party of friends is only given up for memory that is really running out.
	if reason in ["grown", "long"] and leads_party():
		return ""
	return reason if _ask("problem", "false") == "" else ""


## The same on the spot, for the player who asks for it: "" when it can be done now.
static func problem_here(main: Node) -> String:
	if not (OS.has_feature("web") or page != null):
		return "web"
	var why := blocked(main, Game.current_zone)
	return why if why != "" else _ask("problem", "true")


## Saves, hands over and reloads the page. Game.current_zone is already the map to come
## back into. extra: {reason, spawn (Main.go's spawn_override), and on the spot pos, yaw,
## cam, auto, auto_at}. Returns false when the page stays: nothing has changed then.
static func leave(tree: SceneTree, extra: Dictionary) -> bool:
	# The party's schedules resume from when their file was written: write it now.
	WorldPlayers.touch()
	if not Game.save():
		return _stay("save")
	var id := "%d-%d" % [int(Time.get_unix_time_from_system()), randi()]
	var note := {"version": VERSION, "id": id, "slot": Game.slot, "name": String(Game.profile.get("name", "")),
		"saved_at": int(Game.profile.get("saved_at", 0)), "zone": String(Game.current_zone),
		"party": Game.party_note(), "riding": Hero.keep_riding, "follow": Online.follow_id}
	note.merge(extra)
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		return _stay("note")
	file.store_string(JSON.stringify(note))
	file.close()
	var files := []
	for path in [Game.save_path(Game.slot), Game.META_PATH, SharedStorage.PATH, WorldPlayers.BONUS_PATH, PATH]:
		if FileAccess.file_exists(path):
			files.append({"path": ProjectSettings.globalize_path(path), "sha256": FileAccess.get_sha256(path)})
	var now := readings()
	# Nothing may write the save again while the page reads it back.
	Game.set_process(false)
	_ask("begin", JSON.stringify({"id": id, "files": files, "reason": String(extra.get("reason", "")), "seconds": int(now.up),
		"heapMB": snappedf(now.heap, 0.1), "videoMB": snappedf(now.video, 0.1), "zone": String(Game.current_zone)}))
	var until := Time.get_ticks_msec() + int(ANSWER_SECONDS * 1000.0)
	while Time.get_ticks_msec() < until:
		await tree.process_frame
		var state := _ask("state")
		if state == "gone":  # tests: the page would be reloading now
			Game.set_process(true)
			return true
		if state != "saving" and state != "leaving":
			break
	_ask("cancel")
	Game.set_process(true)
	return _stay("page")


static func _stay(why: String) -> bool:
	push_warning("SelfRefresh: the page stays (%s)" % why)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	_not_before = up() + float(RETRY_SECONDS)
	return false


## What the page before this one handed over, once, {} after any other start: the page says
## the reload was the game's own, and the slot still holds the very save it left.
static func take_return() -> Dictionary:
	var id := _ask("back")
	if id == FELL:
		return _fallen()
	if not FileAccess.file_exists(PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	if id == "" or not parsed is Dictionary or String(parsed.get("id", "")) != id or int(parsed.get("version", 0)) != VERSION:
		return {}
	var slot := int(parsed.get("slot", 0))
	if slot < 1 or slot > Game.SLOT_COUNT:
		return {}
	var hero := Game._read_slot(slot)
	if String(hero.get("name", "")) != String(parsed.get("name", "")) or int(hero.get("saved_at", -1)) != int(parsed.get("saved_at", 0)):
		return {}
	return parsed


## After Game.load_game: the party, the mount and the way into the map are as they were.
static func restore(note: Dictionary) -> void:
	returned = true
	awaiting_touch = true
	into_war = bool(note.get("fell", false)) and String(note.get("zone", "")) == "guildwar"
	Game.party_from_note(note.get("party", []))
	Hero.keep_riding = bool(note.get("riding", false))
	Online.follow_later(String(note.get("follow", "")))
	Game.profile["spawn_override"] = String(note.get("spawn", ""))
	_place = {}
	if note.get("pos") is Array and (note.pos as Array).size() == 3:
		_place = {"zone": String(note.get("zone", "")), "pos": _vec(note.pos), "yaw": float(note.get("yaw", 0.0)), "cam": float(note.get("cam", 0.0))}


## Where the hero stood in map `id` before a refresh on the spot (Zone._spawn_hero, once).
static func take_place(id: StringName) -> Dictionary:
	var out := _place
	_place = {}
	return out if String(out.get("zone", "")) == String(id) else {}


## The map is up again (on the spot, auto hunting goes on round where it was).
static func arrived(note: Dictionary, hero: Hero) -> void:
	_ask("arrived")
	if hero == null or not is_instance_valid(hero) or not note.has("pos"):
		return
	hero.grace(ARRIVE_GRACE)
	if String(note.get("zone", "")) != String(Game.current_zone):
		return
	if bool(note.get("auto", false)):
		hero.set_auto(true)
		if hero.auto and note.get("auto_at") is Array and (note.auto_at as Array).size() == 3:
			hero._auto_anchor_at(_vec(note.auto_at))


## Put back among monsters, the hero cannot be hurt while the map is built and for this
## long after it is shown (seconds; Hero.revive gives the same).
const ARRIVE_GRACE := 2.5


## What the hero on the spot hands over besides `leave`'s own.
static func place_note(zone: Zone) -> Dictionary:
	var hero := zone.hero
	return {"pos": _list(hero.global_position), "yaw": hero._facing, "cam": zone.camera_rig.yaw if zone.camera_rig != null else 0.0,
		"auto": hero.auto, "auto_at": _list(hero._auto_center)}


static func _list(v: Vector3) -> Array:
	return [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)]


static func _vec(list: Array) -> Vector3:
	return Vector3(float(list[0]), float(list[1]), float(list[2]))


# --- After the phone closed the page --------------------------------------------------------

## What `_ask("back")` says on such a page (tools/web/session.js), instead of a refresh's id.
const FELL := "fell"
## How often the page is told where the hero is.
const KEEP_SECONDS := 4.0
## The hero is back this close to its last save's own time (seconds), or its place is not used.
const KEEP_AGE := 120
static var _keep_in := 0.0
static var _kept := ""


## Every frame (Game): where the hero is, for the page that opens if this one is closed.
static func keep_tick(tree: SceneTree, delta: float) -> void:
	_keep_in -= delta
	if _keep_in <= 0.0:
		_keep_in = KEEP_SECONDS
		keep(tree)


## The same at once (the page is being left). "" on the title and the character select: the
## next page then opens at its start screen.
static func keep(tree: SceneTree) -> void:
	if not (OS.has_feature("web") or page != null):
		return
	var note := ""
	var main := tree.current_scene if tree != null else null
	if Game.has_profile and Game.playing and not Game.needs_class() and main != null:
		var zone: Variant = main.get("zone")
		var data := {"version": VERSION, "slot": Game.slot, "name": String(Game.profile.get("name", "")),
			"saved_at": int(Game.profile.get("saved_at", 0)), "zone": String(Game.current_zone),
			"party": Game.party_note(), "riding": Hero.keep_riding, "follow": Online.follow_id}
		# Between two maps there is no hero to place: the entrance of the map it goes to.
		if zone is Zone and is_instance_valid(zone) and zone.is_built and zone.zone_id == Game.current_zone \
				and zone.hero != null and is_instance_valid(zone.hero) and not zone.hero.is_dead() and map_ok(zone.zone_id):
			data.merge(place_note(zone))
		note = JSON.stringify(data)
	if note == _kept:
		return
	_kept = note
	_ask("keep", note)


## Where the hero was when the page before this one was closed, {} when that is not known or
## the slot holds something else by now.
static func _fallen() -> Dictionary:
	var json := JSON.new()
	if json.parse(_ask("kept")) != OK or not json.data is Dictionary:
		return {}
	var note: Dictionary = json.data
	var slot := int(note.get("slot", 0))
	if int(note.get("version", 0)) != VERSION or slot < 1 or slot > Game.SLOT_COUNT:
		return {}
	var hero := Game._read_slot(slot)
	# "resume": saved while playing (not on the way back to the title).
	if hero.is_empty() or String(hero.get("name", "")) != String(note.get("name", "")) or not bool(hero.get("resume", false)):
		return {}
	note["fell"] = true
	note["spawn"] = ""
	# The save is what counts: another map in it, or another time (the online save of another
	# device), and the hero starts at that map's entrance.
	if String(hero.get("zone", "")) != String(note.get("zone", "")) or absi(int(hero.get("saved_at", 0)) - int(note.get("saved_at", 0))) > KEEP_AGE:
		note.erase("pos")
	return note


## Asks window.toonRefresh (tools/web/session.js); "" where there is none.
static func _ask(what: String, argument := "") -> String:
	if page != null:
		return String(page.call(what) if argument == "" else page.call(what, argument))
	if not OS.has_feature("web"):
		return ""
	var given := JSON.stringify(argument) if what in ["begin", "keep"] else argument
	var answer: Variant = JavaScriptBridge.eval("window.toonRefresh ? String(window.toonRefresh.%s(%s)) : 'none'" % [what, given], true)
	return answer if answer is String else "none"
