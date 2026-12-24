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
			for i in n:
				var w := WorldPlayers.work_at(i, t)
				var st := WorldGear.state_at_work(i, w).duplicate(true)
				st.erase("prev")  # what it wore before, which nothing ever read
				var equip := WorldGear.equip_at_work(i, w)
				for slot in equip:
					equip[slot].erase("uid")  # drawn anew each time a piece is made
				for answer: Variant in [WorldGear.gear(i, t), equip, WorldGear.signature_at_work(i, w),
						WorldGear.mount_at_work(i, w), st, WorldGear.gear(i, t - 5.0 * 86400.0), WorldGear.events(i, t - 86400.0, t)]:
					part.update(var_to_str(answer).to_utf8_buffer())
					answers += 1
			var sum := part.finish()
			all.update(sum)
			print("DAY %.1f %s" % [day, sum.hex_encode().substr(0, 16)])
	print("GEAR DIGEST %s (%d answers, %d players)" % [all.finish().hex_encode(), answers, n])
	get_tree().quit()


func _turned(list: Array) -> Array:
	var out := list.duplicate()
	out.reverse()
	return out
