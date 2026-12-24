extends Node3D
## The longest step of putting a world player's figure up the first time its class and gear
## are seen: at once, or dressed ahead step by step (milliseconds).
func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	Game.new_profile(&"mage", "Bench")
	var t := float(WorldPlayers.START_UNIX) + 20.7 * 86400.0
	WorldPresence.clock_offset = t - WorldPlayers.now()
	var ahead := "ahead" in OS.get_cmdline_user_args()
	var seen := {}
	await get_tree().create_timer(0.5).timeout
	for i in WorldPlayers.size():
		var m := WorldPlayers.member(i, t)
		if int(m.get("level", 1)) < 100 or seen.has(m["class"]) or seen.size() >= 14:
			continue
		seen[m["class"]] = true
		var equip := WorldPlayers.equip(m)
		var look := WorldPlayers.look(i)
		var steps := []
		var hold := []
		if ahead:
			for s in HeroVisual.dress_ahead(StringName(m["class"]), look, equip):
				var t0 := Time.get_ticks_usec()
				hold.append(s.call())
				steps.append((Time.get_ticks_usec() - t0) / 1000.0)
		var t1 := Time.get_ticks_usec()
		var v := HeroVisual.new()
		add_child(v)
		v.setup(StringName(m["class"]), "", true, equip, look)
		var up := (Time.get_ticks_usec() - t1) / 1000.0
		await get_tree().process_frame
		t1 = Time.get_ticks_usec()
		var w := HeroVisual.new()
		add_child(w)
		w.setup(StringName(m["class"]), "", true, equip, look)
		var again := (Time.get_ticks_usec() - t1) / 1000.0
		print("DRESS %s %s: put up %.1f ms (again %.1f), steps %s" % [m["class"], (equip.get("armor", {}) as Dictionary).get("name", ""), up, again, steps.map(func(x): return snappedf(x, 0.1))])
		v.queue_free()
		w.queue_free()
		for h in hold:
			if h is Node:
				h.free()
		await get_tree().process_frame
	get_tree().quit()
