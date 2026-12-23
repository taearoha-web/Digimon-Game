extends Node
## What the world players' simulated gear (WorldGear) holds in memory once everyone's is
## worked out, part by part, now or days=N later (it is worked out from the world's first day):
## godot --headless --path . res://tests/tools/gear_memory.tscn -- days=30


func _mb() -> float:
	return Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	await get_tree().process_frame
	var t := WorldPlayers.now()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("days="):
			t += float(a.substr(5)) * 86400.0
	var n := WorldPlayers.size()
	var before := _mb()
	var started := Time.get_ticks_msec()
	for k in 100000:
		if WorldGear.warm(t, 2000000) and k > n:
			break
	for i in n:
		WorldGear.gear(i, t)
	var events := 0
	for i in WorldGear._sims:
		events += (WorldGear._sims[i] as WorldGear.Sim).told.size()
	print("GEAR MEMORY: %.1f MB for %d players, %d events (%d different), %d ms" % [_mb() - before, n, events, WorldGear._tales.size(), Time.get_ticks_msec() - started])
	for part in ["works", "told", "snaps", "finds", "find_info", "items", "sb"]:
		var was := _mb()
		for i in WorldGear._sims:
			var held: Variant = WorldGear._sims[i].get(part)
			held.clear()
			WorldGear._sims[i].set(part, held)
			held = null
		print("  Sim.%s %.1f" % [part, was - _mb()])
	for cache in ["_tale_at", "_tales", "_items", "_read", "_fest", "_sims"]:
		var was := _mb()
		match cache:
			"_tale_at": WorldGear._tale_at.clear()
			"_tales": WorldGear._tales.clear()
			"_items": WorldGear._items.clear()
			"_read": WorldGear._read.clear()
			"_fest": WorldGear._fest.clear()
			"_sims": WorldGear._sims.clear()
		print("  %s %.1f" % [cache, was - _mb()])
	get_tree().quit()
