extends Node
## Where a phone's frame goes, in any map of the real game (Main, HUD, zone, save): the CPU
## work of every single frame, and every long one with what it did.
##   godot --headless --audio-driver Dummy --fixed-fps 60 --path . res://tests/tools/smooth_probe.tscn -- SITUATION [q=1] [sec=30] [warm=8] [cls=mage] [day=20.7] [seed=5] [people=10] [solo] [log=file]
## Each frame is one 1/60 s step and the probe sleeps out the rest of it (the locks and cool-
## downs that read the wall clock run as in a game), so "work" is everything the engine did for
## that frame but the wait: physics step, scripts, tweens, tree, and the draw when there is one.
##   xvfb-run godot --rendering-driver opengl3 --resolution 1266x585 ... -- SITUATION draw
## counts what is drawn: draws, triangles, objects, skinned meshes, transparent layers, shadows.
## SITUATION: town, any field's id (meadow, abyss, sky_dragon_isle, heaven_realm, underworld,
## lotus_sanctum, ...; the hero hunts on auto), ID+boss (its field boss called), fox (the nine-
## tailed fox with `people` world players), guildwar, watch (a 20 v 20 war watched), maze,
## tower, pvp, raid, arena, ui (the village with every screen opened and closed).
## `ios`: the iPhone's own memory lines, the guard left to itself (or held at pressure=0/1/2).
## Printed: work median / p95 / p99 / worst, frames over 8 and 12 ms, the share of the nodes'
## _physics_process and _process, and "LONG t ms physics process other nodes objects note" for
## each of the longest frames.
const LONG_MS := 6.0

class Mark extends Node:
	## First and last of all in both callbacks: the time the nodes' scripts take.
	var owner_probe: Node
	var first := false

	func _physics_process(_d: float) -> void:
		if first:
			owner_probe.p0 = Time.get_ticks_usec()
		else:
			owner_probe.phys += Time.get_ticks_usec() - owner_probe.p0

	func _process(_d: float) -> void:
		if first:
			owner_probe.s0 = Time.get_ticks_usec()
		else:
			owner_probe.proc += Time.get_ticks_usec() - owner_probe.s0

var main: Node
var p0 := 0
var s0 := 0
var phys := 0
var proc := 0
var _woke := 0
var _next := 0
var _on := false
var _pace := true
var _t := 0.0
var work: PackedInt32Array = []
var physics_us: PackedInt32Array = []
var process_us: PackedInt32Array = []
var longs: Array = []
var _counts := [0, 0, 0]
var note := ""
var opt := {"q": "1", "sec": "30", "warm": "8", "cls": "mage", "day": "20.7", "seed": "5", "people": "10", "star": "300"}
var flags: Array = []
var draws: PackedInt32Array = []
var prims: PackedInt32Array = []
var objs: PackedInt32Array = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var what := args[0] if args.size() > 0 else "town"
	for a in args.slice(1):
		var kv := String(a).split("=")
		if kv.size() == 2:
			opt[kv[0]] = kv[1]
		else:
			flags.append(String(a))
	seed(int(opt.seed))
	OS.low_processor_usage_mode_sleep_usec = 0
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pace = not "free" in flags
	for f in [true, false]:
		var m := Mark.new()
		m.owner_probe = self
		m.first = f
		m.process_mode = Node.PROCESS_MODE_ALWAYS
		m.process_priority = -1000000 if f else 1000000
		m.process_physics_priority = -1000000 if f else 1000000
		add_child(m)
	get_tree().process_frame.connect(_frame)
	GameSettings.load_settings()
	GameSettings.quality = int(opt.q)
	GameSettings.high_smooth = false
	GameSettings.combat_hitstop = false
	GameSettings.show_world_players = not "bare" in flags
	GameSettings.online_play = false
	MemoryGuard.phone_override = 1
	if "ios" in flags:
		MemoryGuard.ios_override = 1
	if not "ios" in flags or opt.has("pressure"):
		MemoryGuard.force(int(opt.get("pressure", "0")), get_tree())
	WorldPresence.enabled = true
	WorldPlayers.persist = false
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + float(opt.day) * 86400.0 - WorldPlayers.now()
	if what == "fox":
		WorldPresence.fox_crowd = int(opt.people)
		_to_fox_window(int(opt.people))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await _wait(0.5)
	_hero(StringName(opt.cls), int(opt.star))
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	Game.playing = true
	GameSettings.apply_live(get_tree())
	var zone_id := what.trim_suffix("+boss")
	match what:
		"town", "ui":
			await main.go(&"town", true)
			await _wait(1.0)
			_among_players()
		"fox":
			await main.go(FoxShrineData.ID, true)
			await _wait(0.5)
			main.zone.hero.global_position = FoxShrineArt.BOSS_POS + Vector3(0, 0.2, 7.5)
			var guard := 0
			while not FoxRaid.of(main.zone).alive() and guard < 3000:
				await get_tree().process_frame
				guard += 1
			var fox: Mob = FoxRaid.of(main.zone).mob
			if fox != null:
				fox.max_hp *= 1000
				fox.hp = fox.max_hp
			_auto()
		"raid":
			_party()
			RaidData.enter()
			await main.go(RaidData.ID, false, true)
			await _wait(1.0)
			_auto()
		"guildwar", "maze":
			await main.go(&"guildwar" if what == "guildwar" else MazeWar.ID, false, true)
			await _wait(1.0)
			_auto()
		"watch":
			var rng := RandomNumberGenerator.new()
			rng.seed = 2024
			var info := GuildWarSpectate.demo_match(rng, 20)
			info["elapsed"] = 400.0
			info["league_match"] = ["Alpha", "Neverdie"]
			info["slot_start"] = 1700000000
			GuildWarSpectate._pending = info
			await main.go(&"guildwar", false, true)
		"pvp", "tower", "arena":
			if what == "tower":
				main._tower_floor = 30
			await main.go(StringName(what), false, true)
			await _wait(1.0)
			_auto()
		_:
			if not "solo" in flags:
				_party()
			await main.go(StringName(zone_id), true)
			await _wait(1.0)
			var zone: Zone = main.zone
			if not zone._camps.is_empty():
				var camp: Dictionary = zone._camps[mini(int(opt.get("camp", "0")), zone._camps.size() - 1)]
				zone.hero.global_position = Vector3(camp.pos.x, 0.2, camp.pos.y)
				zone.camera_rig.snap_to_target()
			if what.ends_with("+boss"):
				zone._spawn_field_boss(false)
				await _wait(0.3)
				for m in get_tree().get_nodes_in_group("mobs"):
					if (m as Mob).is_boss:
						m.max_hp *= 1000
						m.hp = m.max_hp
						zone.hero.global_position = m.global_position + Vector3(0, 0.3, 5.0)
				zone.camera_rig.snap_to_target()
			_auto()
	_keep_alive()
	await _wait(float(opt.warm))
	if EngineDebugger.is_active() and "prof" in flags:
		EngineDebugger.profiler_enable(&"servers", true, [400, false])
	_t = 0.0
	_on = true
	if what == "ui":
		await _screens()
	else:
		await _wait(float(opt.sec))
	_on = false
	if EngineDebugger.is_active() and "prof" in flags:
		EngineDebugger.profiler_enable(&"servers", false)
	await _report(what)
	if "census" in flags or "draw" in flags:
		_census()
	if opt.has("shot"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(opt.shot)
	get_tree().quit()


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true).timeout


## One frame's work ends where the next one's first signal comes (process_frame, once a frame).
func _frame() -> void:
	var now := Time.get_ticks_usec()
	if _on and _woke > 0:
		var us := now - _woke
		work.append(us)
		physics_us.append(phys)
		process_us.append(proc)
		_t += 1.0 / 60.0
		var c := [int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))]
		if us > LONG_MS * 1000.0:
			longs.append([us, "%7.2f s  %5.1f ms  physics %4.1f process %4.1f other %4.1f  nodes %+d objects %+d resources %+d %s" % [_t, us / 1000.0, phys / 1000.0, proc / 1000.0, (us - phys - proc) / 1000.0, c[0] - _counts[0], c[1] - _counts[1], c[2] - _counts[2], note], Engine.get_process_frames()])
		_counts = c
		if DisplayServer.get_name() != "headless":
			draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			prims.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			objs.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))
	phys = 0
	proc = 0
	note = ""
	if _pace:
		_next = maxi(_next + 16667, now - 200000)
		if _next > now:
			OS.delay_usec(_next - now)
	_woke = Time.get_ticks_usec()


func _to_fox_window(people: int) -> void:
	var t := WorldPresence.clock()
	for k in 60:
		var w := FoxShrineData.window_at(t)
		var n := 0
		for i in WorldPlayers.size():
			var s := WorldPlayers.state(i, float(w.from) + 60.0)
			n += 1 if bool(s.online) and String(s.place) == String(FoxShrineData.ID) else 0
		if n >= people:
			WorldPresence.clock_offset = float(w.from) - 6.0 - WorldPlayers.now()
			return
		t = float(w.until) + 1.0


func _hero(cls: StringName, stars: int) -> void:
	Game.new_profile(cls, "Perf")
	Game.rng.seed = int(opt.seed)
	Game.profile["level"] = 100
	Game.profile["adv"] = 4
	Game.paragon().level = stars
	Game.profile["paragon"]["tree"] = StarTree.auto(stars, "บุก")
	Game.profile.flags[Tutorial.FLAG] = Tutorial.DONE
	Game.choose_pet("fire")
	var gear_rng := RandomNumberGenerator.new()
	gear_rng.seed = 11
	for slot in ItemData.SLOTS:
		Game.profile.equip[slot] = StarProgression.item(cls, 200, slot, gear_rng)
	Game.profile.equip["wings"] = StarWingData.item(String(cls), gear_rng)
	# A bag as full as a player's of twenty days.
	for i in 90:
		Game.profile.inv.append(ItemData.generate(100, cls, gear_rng, i % 5))
	Game.profile["storage"] = []
	for i in 60:
		Game.profile.storage.append(ItemData.generate(100, cls, gear_rng, i % 5))
	Game.add_item(ItemData.potion("hp_xxl", 99))
	Game.add_item(ItemData.potion("mp_xxl", 99))
	for s in ClassData.pool(cls):
		Game.profile.skills[String(s.id)] = 5
		Game.books()[String(s.id)] = 1
	Game.fill_loadout()
	Game.profile.hp = Game.stats_now().max_hp
	Game.profile.mp = Game.stats_now().max_mp


func _party() -> void:
	Game.party_invite(WorldPlayers.first_of(&"priest"), true)
	Game.party_invite(WorldPlayers.first_of(&"defender"), true)


func _auto() -> void:
	if main.zone.hero != null and not "still" in flags:
		main.zone.hero.set_auto(true)


func _keep_alive() -> void:
	while is_inside_tree():
		var hero: Hero = main.zone.hero if main.zone != null else null
		if is_instance_valid(hero) and Game.has_profile and not main.zone.watching():
			Game.profile.hp = int(hero.stats.max_hp)
			Game.profile.mp = int(hero.stats.max_mp)
			hero._invulnerable_until = Time.get_ticks_msec() + 5000
		await _wait(0.5)


func _among_players() -> void:
	var bots := get_tree().get_nodes_in_group("world_players")
	var best: Node3D = null
	var best_n := -1
	for b in bots:
		var n := 0
		for o in bots:
			if (o as Node3D).global_position.distance_to((b as Node3D).global_position) < 14.0:
				n += 1
		if n > best_n:
			best_n = n
			best = b
	if best != null:
		main.zone.hero.global_position = best.global_position + Vector3(0, 0.2, 5.0)
		main.zone.camera_rig.snap_to_target()


## Every screen opened, left open for half a second, and closed, twice (the second time is a
## player's every time but the first).
func _screens() -> void:
	for round_no in 2:
		for tab in GameMenu.TABS:
			note = "open menu %s #%d" % [tab[0], round_no]
			main.menu.open_menu(StringName(tab[0]))
			await _wait(0.5)
			note = "close menu %s #%d" % [tab[0], round_no]
			main.menu.close_menu()
			await _wait(0.2)
		note = "open forge #%d" % round_no
		main.menu.forge_mode = true
		main.menu.open_menu(&"inventory")
		await _wait(0.5)
		note = "close forge #%d" % round_no
		main.menu.close_menu()
		main.menu.forge_mode = false
		await _wait(0.2)
		for pair in [[main.shop, "open_shop", "close_shop"], [main.storage, "open_storage", "close_storage"],
				[main.trainer, "open_trainer", "close_trainer"], [main.warp, "open_warp", "close_warp"],
				[main.pvp_screen, "open_lobby", "close_screen"], [main.guildwar_screen, "open_lobby", "close_screen"],
				[main.tower_screen, "open_lobby", "close_screen"], [main.raid_screen, "open_lobby", "close_screen"],
				[main.registry, "open_screen", "close_screen"], [main.guild_screen, "open_screen", "close_screen"]]:
			if not pair[0].has_method(pair[1]):
				continue
			note = "%s %s #%d" % [pair[1], (pair[0] as Object).get_script().get_global_name(), round_no]
			pair[0].call(pair[1])
			await _wait(0.5)
			note = "%s %s #%d" % [pair[2], (pair[0] as Object).get_script().get_global_name(), round_no]
			pair[0].call(pair[2])
			await _wait(0.2)
		note = "save #%d" % round_no
		Game.save()
		await _wait(0.5)


static func _pick(a: PackedInt32Array, q: float) -> float:
	var s := a.duplicate()
	s.sort()
	return s[clampi(int(q * s.size()), 0, s.size() - 1)] if s.size() > 0 else 0


static func _mean(a: PackedInt32Array) -> float:
	var t := 0.0
	for v in a:
		t += v
	return t / maxf(1.0, a.size())


func _report(what: String) -> void:
	var over8 := 0
	var over12 := 0
	for v in work:
		over8 += 1 if v > 8000 else 0
		over12 += 1 if v > 12000 else 0
	print("SMOOTH %s q%s %s frames %d | work med %.2f mean %.2f p95 %.2f p99 %.2f max %.2f ms, over 8 ms %d, over 12 ms %d | physics nodes med %.2f p99 %.2f | process nodes med %.2f p99 %.2f | nodes %d objects %d tweens %d mobs %d players %d%s" % [
		what, opt.q, opt.cls, work.size(), _pick(work, 0.5) / 1000.0, _mean(work) / 1000.0, _pick(work, 0.95) / 1000.0, _pick(work, 0.99) / 1000.0, _pick(work, 1.0) / 1000.0, over8, over12,
		_pick(physics_us, 0.5) / 1000.0, _pick(physics_us, 0.99) / 1000.0, _pick(process_us, 0.5) / 1000.0, _pick(process_us, 0.99) / 1000.0,
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_COUNT)), get_tree().get_processed_tweens().size(),
		get_tree().get_nodes_in_group("mobs").size(), get_tree().get_nodes_in_group("world_players").size(),
		"" if draws.is_empty() else " | draws med %d max %d, triangles med %d max %d, objects %d" % [_pick(draws, 0.5), _pick(draws, 1.0), _pick(prims, 0.5), _pick(prims, 1.0), _pick(objs, 0.5)]])
	longs.sort_custom(func(a, b): return a[0] > b[0])
	for l in longs.slice(0, int(opt.get("longs", "14"))):
		print("  LONG ", l[1], " frame ", l[2])


## What is on the screen, by owner: mesh surfaces drawn, triangles, skinned, see-through,
## casting shadows.
func _census() -> void:
	var camera := get_viewport().get_camera_3d()
	var rows := {}
	for n in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not g.is_visible_in_tree() or camera == null:
			continue
		var box: AABB = g.global_transform * g.get_aabb()
		var out := false
		for plane in camera.get_frustum():
			if plane.is_point_over(box.get_support(-plane.normal)):
				out = true
				break
		if out:
			continue
		var who := "zone"
		var p: Node = g
		while p != null and p != main:
			var cls_name := String(p.get_script().get_global_name()) if p.get_script() != null else ""
			if cls_name != "" and cls_name != "Zone":
				who = cls_name
			p = p.get_parent()
		var r: Array = rows.get(who, [0, 0, 0, 0, 0, 0])
		r[0] += 1
		if g is MeshInstance3D and g.mesh != null:
			r[1] += g.mesh.get_surface_count()
			for i in g.mesh.get_surface_count():
				var m := (g as MeshInstance3D).get_active_material(i)
				if m is BaseMaterial3D and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					r[3] += 1
				if m != null and m.next_pass != null:
					r[1] += 1
			if g.skin != null or not g.skeleton.is_empty() and g.get_node_or_null(g.skeleton) is Skeleton3D:
				r[2] += 1
		else:
			r[1] += 1
		if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			r[4] += 1
		rows[who] = r
	var keys := rows.keys()
	keys.sort_custom(func(a, b): return rows[a][1] > rows[b][1])
	print("  ON SCREEN (owner: nodes, surfaces with outlines, skinned, see-through, casting)")
	for k in keys.slice(0, 24):
		print("    %-22s %4d %4d %4d %4d %4d" % [k, rows[k][0], rows[k][1], rows[k][2], rows[k][3], rows[k][4]])
