extends Node

func _ready() -> void:
	WorldPlayers.clear_bonus()
	var start := float(WorldPlayers.START_UNIX)
	var who := -1
	var t0 := start
	for d in range(3, 120):
		t0 = start + float(d) * 86400.0
		for i in WorldPlayers.size():
			if String(WorldPlayers.entry(i).style) == "hardcore" and bool(WorldPlayers.state(i, t0).divine):
				who = i
				break
		if who >= 0:
			break
	print("who %s day %.1f" % [WorldPlayers.entry(who).name, (t0 - start) / 86400.0])
	for dd in [0.0, 0.5, 1.0, 2.0, 3.0, 5.0, 10.0, 15.0, 20.0]:
		var t := t0 + dd * 86400.0
		var g := WorldGear.gear(who, t)
		var line := "d+%.1f ★%d set_pieces %d heaven %d:" % [dd, int(WorldPlayers.state(who, t).stars), int(g.set_pieces), int(g.get("heaven_pieces", 0))]
		for slot in DivineGearData.SLOTS:
			line += " %s=%s+%d" % [slot, g[slot].kind, int(g[slot].plus)]
		print(line)
	get_tree().quit()
