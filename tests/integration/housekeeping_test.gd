extends "res://tests/tools/mode_soak.gd"
## The tidy-up every three minutes (Housekeeping): what it lets go of and what it keeps, the
## moments it leaves alone, its share of a frame, MemoryGuard waiting for it, and a long hunt
## in fast-forward in one map that stays flat.
##   -- [play seconds of the hunt]
const WARM := 420.0
const SCALE := 10.0
## A frame's share on this machine, shared with other work: the budget is read between two
## steps, so a step the machine pauses in counts whole. This many frames in a hundred may
## show it.
const SHARE_USEC := 1000
const PAUSED_SHARE := 0.03

var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("FAIL: ", message)


func _process(delta: float) -> void:
	if Engine.time_scale > 1.0:
		WorldPresence.clock_offset += delta * (1.0 - 1.0 / Engine.time_scale)


## A sweep three minutes on, from its first step to its last in this frame (nothing else
## can change).
func _sweep_now() -> void:
	Housekeeping._play += Housekeeping.EVERY
	Housekeeping._jobs = Housekeeping._list()
	while Housekeeping.sweeping():
		var job: Housekeeping.Job = Housekeeping._jobs[0]
		if job.step():
			if job.gone > 0:
				Housekeeping.last[job.what] = job.gone
			Housekeeping._jobs.pop_front()
	Housekeeping._finish()


func _what_goes() -> void:
	# A reservation whose node was freed before it ever entered the tree.
	var before := VfxBudget.counters()
	var lost := MeshInstance3D.new()
	VfxBudget.track_decoration(lost)
	var shown := MeshInstance3D.new()
	add_child(shown)
	VfxBudget.track_decoration(shown)
	lost.free()
	check(int(VfxBudget.counters().decorations) == int(before.decorations) + 2, "two reservations taken")
	_sweep_now()
	check(int(VfxBudget.counters().decorations) == int(before.decorations) + 1, "the lost effect's room comes back, the shown one's stays (%s)" % VfxBudget.counters())
	shown.free()
	check(VfxBudget.counters() == before, "and that one comes back as it leaves (%s)" % VfxBudget.counters())
	_sweep_now()
	check(VfxBudget.counters() == before, "nothing is handed back twice")
	# The damage windows of fighters.
	BurstGuard.clear()
	BurstGuard._windows[11] = [[GameClock.now() - 3.0, 5]]
	BurstGuard._windows[12] = [[GameClock.now() - 3.0, 5], [GameClock.now(), 5]]
	_sweep_now()
	check(BurstGuard.keys() == [12], "a window that is over goes, one that counts stays")
	BurstGuard.clear()
	# Copies of vertices.
	var kept := BoxMesh.new()
	var gone: Mesh = BoxMesh.new()
	MeshArrays.of(kept)
	MeshArrays.of(gone)
	var ids := [kept.get_instance_id(), gone.get_instance_id()]
	gone = null
	_sweep_now()
	check(MeshArrays.keys().has(ids[0]) and not MeshArrays.keys().has(ids[1]), "a dead mesh's vertices go, a living one's stay")
	# The colours worked out for a weapon.
	EnhanceWeaponFx._color_cache["%d:0," % ids[0]] = Color.RED
	EnhanceWeaponFx._color_cache["%d:0," % ids[1]] = Color.RED
	EnhanceFx._tex_cache[ids[1]] = Color.RED
	_sweep_now()
	check(EnhanceWeaponFx._color_cache.has("%d:0," % ids[0]) and not EnhanceWeaponFx._color_cache.has("%d:0," % ids[1]), "a dead weapon's colour goes, a living one's stays")
	check(not EnhanceFx._tex_cache.has(ids[1]), "a dead texture's colour goes")
	EnhanceWeaponFx._color_cache.erase("%d:0," % ids[0])
	# A look: worn it stays; nobody in it, it goes at the second sweep in a row.
	var worn := MeshInstance3D.new()
	worn.mesh = ArrayMesh.new()
	StarGearArt._cache["test_worn"] = worn.mesh
	StarGearArt._cache["test_idle"] = ArrayMesh.new()
	_sweep_now()
	check(StarGearArt._cache.has("test_worn") and StarGearArt._cache.has("test_idle"), "one sweep only notes an idle look")
	_sweep_now()
	check(StarGearArt._cache.has("test_worn") and not StarGearArt._cache.has("test_idle"), "the second lets it go, the worn one stays")
	StarGearArt._cache["test_idle"] = ArrayMesh.new()
	_sweep_now()
	worn.mesh = StarGearArt._cache["test_idle"]
	_sweep_now()
	worn.mesh = null
	_sweep_now()
	check(StarGearArt._cache.has("test_idle"), "worn again in between, it starts over")
	Housekeeping._play -= Housekeeping.EVERY - 5.0
	_sweep_now()
	check(StarGearArt._cache.has("test_idle"), "a sweep out of turn, seconds later, lets it be")
	StarGearArt._cache.erase("test_idle")
	StarGearArt._cache.erase("test_worn")
	worn.free()


## Everything drawn now: which mesh and which materials each visible piece shows.
func _picture() -> Dictionary:
	var out := {}
	for node in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var piece := node as GeometryInstance3D
		if not piece.is_visible_in_tree():
			continue
		var look := [piece.material_override, piece.material_overlay]
		if piece is MeshInstance3D:
			var mesh := (piece as MeshInstance3D).mesh
			look.append(mesh)
			for s in mesh.get_surface_count() if mesh != null else 0:
				look.append((piece as MeshInstance3D).get_active_material(s))
		out[piece] = look
	return out


func _moments() -> void:
	var tree := get_tree()
	var hero: Hero = main.zone.hero
	Housekeeping._jobs.clear()
	Housekeeping._usual = 0.0
	for i in 60:
		Housekeeping.held_by(tree, 0.02)
	hero._cast_until = 0
	check(Housekeeping.held_by(tree, 0.02) == "", "a quiet moment is fine (%s)" % Housekeeping.held_by(tree, 0.02))
	check(Housekeeping.held_by(tree, 0.2) == "hitch", "a frame that is long already gets nothing more")
	hero._cast_until = Time.get_ticks_msec() + 500
	check(Housekeeping.held_by(tree, 0.02) == "cast", "not while the hero casts")
	hero._swing_until = hero._cast_until
	check(Housekeeping.held_by(tree, 0.02) == "", "a plain swing is no skill")
	hero._cast_until = 0
	hero._swing_until = 0
	var storm := Node.new()
	storm.add_to_group(&"thunder_storm_sequences")
	main.zone.add_child(storm)
	check(Housekeeping.held_by(tree, 0.02) == "cast", "nor while a long skill goes on")
	storm.free()
	var cut_in := UltCutIn._layer(tree)
	cut_in.visible = true
	check(Housekeeping.held_by(tree, 0.02) == "cut_in", "nor while an ultimate's banner is up")
	cut_in.visible = false
	check(Housekeeping.held_by(tree, 0.02) == "", "its layer, kept for the next one, holds nothing up")
	main._traveling = true
	check(Housekeeping.held_by(tree, 0.02) == "travel", "not while a map is built")
	main._traveling = false
	main.dialog.is_open = true
	check(Housekeeping.held_by(tree, 0.02) == "travel" or Housekeeping.held_by(tree, 0.02) == "screen", "not while a page opens (%s)" % Housekeeping.held_by(tree, 0.02))
	for i in 40:
		Housekeeping.held_by(tree, 0.02)
	check(Housekeeping.held_by(tree, 0.02) == "", "a page that stands open is quiet")
	main.dialog.is_open = false
	check(Housekeeping.held_by(tree, 0.02) == "screen", "nor while it closes")
	for i in 40:
		Housekeeping.held_by(tree, 0.02)
	tree.paused = true
	check(Housekeeping.held_by(tree, 0.02) == "paused", "not while the game is held")
	tree.paused = false
	# A boss's warning, whatever its kind.
	var mob: Mob = null
	for node in tree.get_nodes_in_group("mobs"):
		if node is Mob and not (node as Mob).is_dead():
			mob = node
			break
	check(mob != null, "a monster to be the boss")
	mob.is_boss = true
	mob._winding = true
	for i in 10:
		Housekeeping.held_by(tree, 0.02)
	check(Housekeeping.held_by(tree, 0.02) == "warning", "not while a boss warns of its blow")
	var frames_before := Housekeeping.frames
	Housekeeping._jobs = Housekeeping._list()
	for i in 30:
		Housekeeping._work(tree, 0.02)
	check(Housekeeping.frames == frames_before, "a sweep under way waits too")
	mob._winding = false
	mob.is_boss = false
	# The nine-tailed fox: a move under way, from its first sign to its last blow.
	var raid := FoxRaid.new()
	var raid_before := FoxRaid.active
	FoxRaid.active = raid
	check(not Housekeeping._boss_warns(tree), "a fox that waits holds nothing up")
	raid.casts.append({"kind": "claw"})
	check(Housekeeping._boss_warns(tree), "not while the fox warns of its blow")
	FoxRaid.active = raid_before
	raid.free()
	for i in 2000:
		if Housekeeping.sweeping():
			Housekeeping._work(tree, 0.02)
	check(not Housekeeping.sweeping(), "and goes on after it")


## MemoryGuard: near a line it asks for a sweep; over it, it waits for that sweep, once.
func _guard() -> void:
	var tree := get_tree()
	Housekeeping._jobs.clear()
	Housekeeping._asked = false
	Housekeeping._ask_in = 0.0
	Housekeeping.enabled = true
	MemoryGuard.force(-1, tree)
	var video: Array = MemoryGuard.lines()[0]
	MemoryGuard.heap_mb = 0.0
	MemoryGuard.video_mb = float(video[0]) * 0.5
	check(MemoryGuard._tidied(0, 0.1) == 0 and not Housekeeping._asked, "far from a line nothing is asked for")
	MemoryGuard.video_mb = float(video[0]) * 0.95
	check(MemoryGuard._tidied(0, 0.1) == 0 and Housekeeping._asked, "near one a sweep is")
	Housekeeping._asked = false
	Housekeeping._ask_in = 0.0
	check(MemoryGuard._tidied(0, 0.1) == 0 and not Housekeeping._asked, "the same reading again asks for no other")
	MemoryGuard.video_mb = float(video[0]) + 1.0
	check(MemoryGuard._tidied(1, 0.1) == 0 and Housekeeping._asked, "over it the sweep comes before the trimming")
	check(MemoryGuard._tidied(1, 0.0) == 1, "a page that reads before its first map does not wait")
	check(MemoryGuard._tidied(2, 0.1) == 2, "far over it nothing waits")
	Housekeeping._asked_for = Housekeeping.FIRST_SECONDS
	check(MemoryGuard._tidied(1, 0.1) == 1, "nor longer than a few seconds")
	Housekeeping._asked_for = 0.0
	_sweep_now()
	check(MemoryGuard._tidied(1, 0.1) == 1, "nor after the sweep")
	MemoryGuard.force(0, tree)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	WorldPlayers.persist = false
	var args := OS.get_cmdline_user_args()
	var hunt := float(args[0]) if args.size() > 0 else 900.0
	GameSettings.load_settings()
	GameSettings.quality = 2
	Housekeeping.enabled = false
	MemoryGuard.force(0, get_tree())
	check(Housekeeping.EVERY == 180.0, "every three minutes")
	check(Housekeeping.BUDGET_USEC <= SHARE_USEC, "at most a millisecond of a frame")
	await get_tree().process_frame
	_what_goes()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	Game.delete_save()
	Game.new_profile(&"warrior", "Tidy", FaceKit.default_look())
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	_make_endgame_hero()
	await main.go(&"meadow", true)
	await _wait(1.0)
	_moments()
	_guard()
	# Nothing on screen changes: every visible piece shows the same mesh and materials after
	# three sweeps in a row, and none of them is freed.
	var was := _picture()
	for i in 3:
		_sweep_now()
	var now := _picture()
	var changed := 0
	for piece in was:
		if not now.has(piece) or now[piece] != was[piece]:
			changed += 1
	check(was.size() > 200 and changed == 0 and now.size() == was.size(), "%d pieces on screen, %d changed" % [was.size(), changed])
	await _hunt(hunt)
	Engine.time_scale = 1.0
	Housekeeping.enabled = true
	MemoryGuard.force(-1, get_tree())
	print("HOUSEKEEPING: %s | %d checks; %d failures" % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	get_tree().quit(1 if not failures.is_empty() else 0)


## Hunting on in the meadow, in fast-forward.
func _hunt(play: float) -> void:
	var hero: Hero = main.zone.hero
	var camp: Dictionary = main.zone._camps[0]
	hero.global_position = Vector3(camp.pos.x, 0.2, camp.pos.y)
	Engine.time_scale = SCALE
	Housekeeping.enabled = true
	Housekeeping._since = 0.0
	Housekeeping._jobs.clear()
	Housekeeping._asked = false
	Housekeeping.peak_usec = 0
	var started := GameClock.now()
	var first := Housekeeping.sweeps
	var seen := first
	var worked := Housekeeping.frames
	var shares: Array[int] = []
	var times: Array[float] = []
	var counts: Array = []
	while GameClock.now() - started < WARM + play:
		await get_tree().process_frame
		if Housekeeping.frames != worked:
			worked = Housekeeping.frames
			shares.append(Housekeeping.frame_usec)
		if Housekeeping.sweeps != seen:
			seen = Housekeeping.sweeps
			times.append(GameClock.now() - started)
			counts.append([int(Performance.get_monitor(Performance.OBJECT_COUNT)) - 0, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))])
			print("SWEEP at %.0f s: objects %d nodes %d resources %d orphans %d | %s" % ([times.back()] + counts.back() + [Housekeeping.last_line]))
		if not hero.auto and not hero.is_dead():
			hero.set_auto(true)
		Game.profile.hp = int(hero.stats.max_hp)
		Game.profile.mp = int(hero.stats.max_mp)
		if Game.inventory_free() < 5:
			Game.profile.inv = Game.profile.inv.slice(0, 4)
	var due := int((WARM + play) / Housekeeping.EVERY)
	check(absi(times.size() - due) <= 1, "%d sweeps in %.0f s of play" % [times.size(), WARM + play])
	for i in range(1, times.size()):
		check(absf(times[i] - times[i - 1] - Housekeeping.EVERY) < 45.0, "%.0f s between two sweeps" % (times[i] - times[i - 1]))
	var over := shares.filter(func(usec: int) -> bool: return usec > SHARE_USEC).size()
	shares.sort()
	print("PUT OFF %s, longest step %s" % [Housekeeping.waits, Housekeeping.longest])
	print("SHARE of %d frames: half under %d us, 95 in a hundred under %d us, most %d us, over 1 ms %d" % [shares.size(), shares[shares.size() / 2], shares[int(shares.size() * 0.95)], shares.back(), over])
	check(float(over) <= maxf(2.0, PAUSED_SHARE * shares.size()), "%d of %d frames gave more than a millisecond" % [over, shares.size()])
	# Flat: from the third sweep on (the first minutes fill the pools and the crowd).
	if counts.size() >= 4:
		var a: Array = counts[1]
		var b: Array = counts.back()
		check(b[0] <= a[0] + 400, "objects %d -> %d" % [a[0], b[0]])
		check(b[1] <= a[1] + 250, "nodes %d -> %d" % [a[1], b[1]])
		check(b[2] <= a[2] + 40, "resources %d -> %d" % [a[2], b[2]])
		check(b[3] <= a[3], "orphans %d -> %d" % [a[3], b[3]])
