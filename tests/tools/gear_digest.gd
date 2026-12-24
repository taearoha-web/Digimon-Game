extends Node
## One number for everything the world players' simulated gear answers (WorldGear): every
## player's gear, full items, signature, mount and events at fixed moments, in the order the
## answers come in. The same number before and after a change of how it is kept means the same
## gear, power and looks for everybody.
##   godot --headless --path . res://tests/tools/gear_digest.tscn -- [days,after,opening]


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	await get_tree().process_frame
	var days: Array = [2.0, 9.3, 16.5, 22.0, 24.6, 40.0]
	for a in OS.get_cmdline_user_args():
		days = Array(a.split(",")).map(func(x): return float(x))
	# The clock stands past the last day asked for, as it does in the game: how far ahead the
	# simulation looks for the fox shrine's windows and the Santa boxes' weeks is counted from
	# it, so a question about the future is answered differently from one half hour to the next.
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + float(days.max()) * 86400.0 + 600.0 - WorldPlayers.now()
	var n := WorldPlayers.size()
	var all := HashingContext.new()
	all.start(HashingContext.HASH_SHA256)
	var answers := 0
	# The last moment first for half of them: what is kept must not depend on who asks when.
	for order in [days, _turned(days)]:
		WorldGear.clear()
		for day: float in order:
			var t := float(WorldPlayers.START_UNIX) + day * 86400.0
			var part := HashingContext.new()
			part.start(HashingContext.HASH_SHA256)
			var kinds := [0, 0, 0, 0, 0, 0, 0]
			for i in n:
				var w := WorldPlayers.work_at(i, t)
				var st := WorldGear.state_at_work(i, w).duplicate(true)
				st.erase("prev")  # what it wore before, which nothing ever read
				var equip := WorldGear.equip_at_work(i, w)
				for slot in equip:
					equip[slot].erase("uid")  # drawn anew each time a piece is made
				var asked: Array = [WorldGear.gear(i, t), equip, WorldGear.signature_at_work(i, w),
					WorldGear.mount_at_work(i, w), st, WorldGear.gear(i, t - 5.0 * 86400.0), WorldGear.events(i, t - 86400.0, t)]
				for k in asked.size():
					var said := var_to_str(asked[k])
					part.update(said.to_utf8_buffer())
					kinds[k] = hash([kinds[k], said])
					answers += 1
			var sum := part.finish()
			all.update(sum)
			print("DAY %.3f %s  gear %08x items %08x signature %08x mount %08x state %08x five days ago %08x events %08x" % ([day, sum.hex_encode().substr(0, 16)] + kinds))
	print("GEAR DIGEST %s (%d answers, %d players)" % [all.finish().hex_encode(), answers, n])
	get_tree().quit()


func _turned(list: Array) -> Array:
	var out := list.duplicate()
	out.reverse()
	return out
