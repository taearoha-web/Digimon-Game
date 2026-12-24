class_name Housekeeping
extends RefCounted
## Tidies the game up every three minutes of play, unnoticed, for as long as it is open.
##
## A map hands back what it used when it is left (Main._clear_zone); whoever hunts in one
## map for hours never leaves it. A sweep looks through what the game keeps between frames
## and lets go of what nothing uses any more: reservations of effects whose node is gone,
## vertex copies of meshes that no longer exist, glows and colours worked out for weapons
## nobody carries now, the damage windows of fighters long fallen, sound players a held
## beam left over. It never touches what somebody wears, shows or could ask for within
## seconds: an entry goes only when its own object is gone, or when nothing but the cache
## has held it for IDLE_SECONDS.
##
## The work is cut into steps of a few microseconds. A frame gives them BUDGET_USEC at most
## and then goes on in the next one, and a frame in a moment that matters gives nothing at
## all (held_by): a boss warning of its blow, the hero casting, the ultimate's cut-in, a map
## being built, a page opening or closing, a scene that holds the game. Between two sweeps
## a frame costs one addition and one comparison.
##
## MemoryGuard asks for a sweep out of turn when memory nears one of its lines, and waits
## for it before it trims anything (ask, first).

## Seconds of play between two sweeps.
const EVERY := 180.0
## A frame's share (microseconds). The clock is read after every step.
const BUDGET_USEC := 500
## A look goes when nobody has worn it at any sweep for this long (seconds of play): what was
## made ahead for somebody about to walk in, or was taken off a moment ago, stays.
const IDLE_SECONDS := 150.0
## A page that opened or closed animates this long (seconds).
const SCREEN_SETTLE := 0.6
## The monsters are looked at for warnings this often (seconds) while a sweep is on.
const WARNING_CHECK := 0.1
## A frame this many times longer than the usual one is a hitch already: nothing on top.
const HITCH := 1.8
## The long skills that go on after the hero's own cast: groups their sequences join.
const BIG_SKILLS: Array[StringName] = [&"armageddon_sequences", &"thunder_storm_sequences", &"judgment_ray_sequences"]
## MemoryGuard waits this long at most for a sweep it asked for (seconds) ...
const FIRST_SECONDS := 4.0
## ... and asks again no sooner than this.
const ASK_AGAIN := 60.0

static var enabled := true
## Sweeps finished, what the last one let go of ({what: count}) and its line in the log.
static var sweeps := 0
static var last := {}
static var last_line := ""
## Why the last look at the game found the moment wrong ("" it was fine): tests, probes.
static var waiting := ""
## Frames put off, by why, since the start.
static var waits := {}
## Microseconds this class took of the last frame that worked, the most a frame gave, and
## the frames the last sweep was spread over.
static var frame_usec := 0
static var peak_usec := 0
static var frames := 0
## The longest single step since the start: [microseconds, what it was looking through].
static var longest: Array = [0, ""]

## Seconds of play so far, and since the last sweep began.
static var _play := 0.0
static var _since := 0.0
static var _jobs: Array[Job] = []
static var _why := ""
static var _asked := false
static var _asked_for := 0.0
static var _ask_in := 0.0
static var _swept_usec := 0
static var _usual := 0.0
static var _screen := -1
static var _screen_for := 0.0
static var _warn_in := 0.0
static var _warned := false
## Looks found idle: "cache|key" -> since when (_play), of the last sweep and of this one.
static var _idle := {}
static var _idle_now := {}


## One thing to look through: `keys` one at a time through `look`, which returns how many
## things it let go of.
class Job:
	var what := ""
	var list: Callable
	var look: Callable
	var keys: Array = []
	var at := -1
	var gone := 0

	func _init(p_what: String, p_list: Callable, p_look: Callable) -> void:
		what = p_what
		list = p_list
		look = p_look

	## The next step; true when nothing is left.
	func step() -> bool:
		if at < 0:
			at = 0
			keys = list.call()
			return keys.is_empty()
		gone += int(look.call(keys[at]))
		at += 1
		return at >= keys.size()


## Called every frame by Game.
static func tick(tree: SceneTree, delta: float) -> void:
	_play += delta
	_since += delta
	if _jobs.is_empty() and _since < EVERY and not _asked:
		return
	if enabled:
		_work(tree, delta)


## A sweep now instead of at its time (MemoryGuard near a line). Asked again and again, one
## in ASK_AGAIN seconds is made.
static func ask() -> void:
	if not enabled or _asked or Time.get_ticks_msec() * 0.001 < _ask_in:
		return
	_ask_in = Time.get_ticks_msec() * 0.001 + ASK_AGAIN
	_asked = true
	_asked_for = 0.0


## Whether a sweep somebody asked for is still to be done, and not for longer than
## FIRST_SECONDS: until then memory is not trimmed.
static func first() -> bool:
	return _asked and _asked_for < FIRST_SECONDS


static func sweeping() -> bool:
	return not _jobs.is_empty()


static func _work(tree: SceneTree, delta: float) -> void:
	if _asked:
		_asked_for += delta
	var start := Time.get_ticks_usec()
	waiting = held_by(tree, delta)
	if waiting != "":
		waits[waiting] = int(waits.get(waiting, 0)) + 1
		return
	if _jobs.is_empty():
		_why = "memory" if _asked else "time"
		_since = 0.0
		_jobs = _list()
		_swept_usec = 0
		frames = 0
	var at := Time.get_ticks_usec()
	_note(at - start, "the look round")
	while not _jobs.is_empty() and at - start < BUDGET_USEC:
		var job := _jobs[0]
		var done := job.step()
		var now := Time.get_ticks_usec()
		_note(now - at, job.what)
		at = now
		if done:
			if job.gone > 0:
				last[job.what] = job.gone
			_jobs.pop_front()
	frame_usec = Time.get_ticks_usec() - start
	peak_usec = maxi(peak_usec, frame_usec)
	_swept_usec += frame_usec
	frames += 1
	if _jobs.is_empty():
		_finish()


static func _note(usec: int, what: String) -> void:
	if usec > int(longest[0]):
		longest = [usec, what]


static func _finish() -> void:
	sweeps += 1
	_asked = false
	_idle = _idle_now
	_idle_now = {}
	_screen = -1  # the next sweep looks at the pages for a while before it starts
	var parts: Array[String] = []
	for what in last:
		parts.append("%s %d" % [what, last[what]])
	last_line = "[tidy] %d (%s): %s | %d frames, %.1f ms in all" % [sweeps, _why, "nothing to do" if parts.is_empty() else ", ".join(parts), frames, _swept_usec / 1000.0]
	print(last_line)


# --- When not ---------------------------------------------------------------------------

## What makes this a moment to leave alone, "" when a frame may give its share.
static func held_by(tree: SceneTree, delta: float) -> String:
	var hitch := _usual > 0.0 and delta > _usual * HITCH
	_usual = delta if _usual <= 0.0 else lerpf(_usual, delta, 0.05)
	if hitch:
		return "hitch"
	if tree == null or tree.paused:
		return "paused"
	var main := tree.get_first_node_in_group(&"game_main")
	var open := 0
	if main != null:
		var zone: Variant = main.get("zone")
		if bool(main.get("_traveling")) or not is_instance_valid(zone) or not (zone as Zone).is_built:
			_screen = -1
			return "travel"
		open = 1 if bool(main.call("_screen_open")) else 0
	if open != _screen:
		_screen = open
		_screen_for = 0.0
	_screen_for += delta
	if _screen_for < SCREEN_SETTLE:
		return "screen"
	# (The cut-in's layer stays for the next one: it is on only while it can be seen.)
	var cut_in := UltCutIn.active()
	if UltCutIn.slowing() or (cut_in != null and cut_in.visible):
		return "cut_in"
	var hero := tree.get_first_node_in_group("hero") as Hero
	if hero != null and hero.casting_skill():
		return "cast"
	for big in BIG_SKILLS:
		if tree.get_first_node_in_group(big) != null:
			return "cast"
	_warn_in -= delta
	if _warn_in <= 0.0:
		_warn_in = WARNING_CHECK
		_warned = _boss_warns(tree)
	return "warning" if _warned else ""


## A boss somewhere in the map is winding up a blow, or its ground warnings lie there.
static func _boss_warns(tree: SceneTree) -> bool:
	if is_instance_valid(FoxRaid.active) and not FoxRaid.active.casts.is_empty():
		return true
	for node in tree.get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob == null or not mob.is_boss or mob.is_dead():
			continue
		if mob._winding or BossCast.of(mob) != null:
			return true
		var on_ground: Variant = mob.get("telegraphs")
		if on_ground is Array and not (on_ground as Array).is_empty():
			return true
	return false


# --- What -------------------------------------------------------------------------------

static func _list() -> Array[Job]:
	last = {}
	_idle_now = {}
	return [
		Job.new("effect reservations", VfxBudget.tickets, func(ticket: int) -> int: return int(VfxBudget.reclaim(ticket))),
		Job.new("damage windows", BurstGuard.keys, func(id: int) -> int: return int(BurstGuard.expire(id))),
		Job.new("weapon colours", func() -> Array: return EnhanceWeaponFx._color_cache.keys(), func(key: Variant) -> int: return int(EnhanceWeaponFx.forget_color(key))),
		Job.new("texture colours", func() -> Array: return EnhanceFx._tex_cache.keys(), func(id: int) -> int: return int(EnhanceFx.forget_texture(id))),
		_unworn("weapon glows", func() -> Dictionary: return EnhanceWeaponFx._glow_cache),
		_unworn("weapon arcs", func() -> Dictionary: return EnhanceWeaponFx._mesh_cache),
		_unworn("gear glows", func() -> Dictionary: return EnhanceFx._pool),
		_unworn("glow veins", func() -> Dictionary: return EnhanceFx._vein_meshes),
		_unworn("pet glows", func() -> Dictionary: return PetForm._mats),
		_unworn("star gear", func() -> Dictionary: return StarGearArt._cache),
		_unworn("costumes", func() -> Dictionary: return CostumeArt._meshes),
		_unworn("merged gear", func() -> Dictionary: return MeshMerge._cache),
		_unworn("seated skirts", func() -> Dictionary: return SeatedSkirt._cache),
		_unworn("ravens", func() -> Dictionary: return DarkRaven._baked),
		_unworn("weapon poses", func() -> Dictionary: return WeaponPoses._libraries),
		# Last: the copies of the meshes let go of above go with them.
		Job.new("mesh copies", MeshArrays.keys, func(id: int) -> int: return int(MeshArrays.expire(id))),
	]


## A look cache ({key: a mesh, a material or a list / table of them}): what a player who left
## wore. An entry nothing but the cache has held for IDLE_SECONDS goes; its look is built again
## as it was built the first time should somebody come along in it.
static func _unworn(what: String, cache: Callable) -> Job:
	return Job.new(what, func() -> Array: return (cache.call() as Dictionary).keys(), func(key: Variant) -> int: return _drop_idle(what, cache.call(), key))


static func _drop_idle(what: String, cache: Dictionary, key: Variant) -> int:
	if not cache.has(key) or _is_held(cache, key):
		return 0
	var id := "%s|%s" % [what, key]
	var from := float(_idle.get(id, _play))
	if _play - from < IDLE_SECONDS:
		_idle_now[id] = from
		return 0
	cache.erase(key)
	return 1


## Whether something besides [param cache] holds a resource of its entry [param key]. An
## entry with no resource in it is nobody's look: left alone.
static func _is_held(cache: Dictionary, key: Variant) -> bool:
	if _alone == 0:
		var found_alone: Array = []
		var probe := {0: Resource.new()}
		_resources(probe[0], found_alone)
		_alone = (found_alone[0] as Resource).get_reference_count()
	var found: Array = []
	_resources(cache[key], found)
	for i in found.size():
		if (found[i] as Resource).get_reference_count() > _alone:
			return true
	return found.is_empty()


## The count a resource shows in _is_held when only a cache holds it.
static var _alone := 0


static func _resources(value: Variant, out: Array) -> void:
	if value is Resource:
		out.append(value)
	elif value is Array:
		for part in value:
			_resources(part, out)
	elif value is Dictionary:
		for key in value:
			_resources(value[key], out)
