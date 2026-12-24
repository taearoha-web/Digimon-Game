extends Node
## How long the first load of each skill's art script takes (milliseconds).
func _ready() -> void:
	Game.set_process(false)
	await get_tree().create_timer(0.5).timeout
	for dir in ["skill_art", "star_art", "god_art"]:
		var all := []
		for f in DirAccess.get_files_at("res://combat/%s" % dir):
			if not f.ends_with(".gd") or f.begins_with("_"):
				continue
			var t0 := Time.get_ticks_usec()
			load("res://combat/%s/%s" % [dir, f])
			all.append([(Time.get_ticks_usec() - t0) / 1000.0, f])
		var first := all.slice(0, 5)
		all.sort_custom(func(a, b): return a[0] > b[0])
		print("ART %s %d scripts, median %.1f ms, first five %s, slowest %s" % [dir, all.size(), all[all.size() / 2][0], first, all.slice(0, 5)])
	get_tree().quit()
