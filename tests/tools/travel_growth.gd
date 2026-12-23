extends Node
## What stays behind when the hero walks between two maps again and again: the heap after each
## trip and every static cache (a script's `static var` Dictionary, Array or packed array) that
## grew, then what each of those holds.
##   godot --rendering-driver opengl3 --path . res://tests/tools/travel_growth.tscn -- meadow town 6
var _caches: Array = []


func _mb() -> float:
	return Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0


func _scan(dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with(".gd"):
			continue
		var path := dir.path_join(f)
		var text := FileAccess.get_file_as_string(path)
		if not text.contains("static var "):
			continue
		var script: Script = load(path)
		for line in text.split("\n"):
			if line.begins_with("static var "):
				var key := line.substr(11).split(":")[0].split("=")[0].strip_edges()
				if typeof(script.get(key)) >= TYPE_DICTIONARY:
					_caches.append([path.trim_prefix("res://"), key, script])
	for d in DirAccess.get_directories_at(dir):
		if not (d in ["tests", "tools", "docs", "build", "assets", "addons", "hosting", "handoff"]) and not d.begins_with("."):
			_scan(dir.path_join(d))


func _sizes() -> PackedInt32Array:
	var out := PackedInt32Array()
	for c in _caches:
		out.append((c[2] as Script).get(c[1]).size())
	return out


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var zones := [StringName(args[0] if args.size() > 0 else "meadow"), StringName(args[1] if args.size() > 1 else "town")]
	var trips := int(args[2]) if args.size() > 2 else 6
	WorldPlayers.persist = false
	GameSettings.load_settings()
	GameSettings.quality = 1
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	Game.new_profile(&"mage", "Travel QA", FaceKit.default_look())
	Game.profile.level = 60
	main.title_screen.queue_free()
	main.title_screen = null
	_scan("res://")
	var first := PackedInt32Array()
	var last := PackedInt32Array()
	for k in trips * 2 + 1:
		await main.go(zones[k % 2], true)
		await get_tree().create_timer(5.0).timeout
		last = _sizes()
		if k == 1:
			first = last
		print("TRAVEL GROWTH: %d %s heap %.1f video %.1f objects %d resources %d nodes %d orphans %d mesh reads %d" % [k, zones[k % 2], _mb(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0,
			Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), MeshArrays.reads])
	main._clear_zone()
	for i in 5:
		await get_tree().process_frame
	main.process_mode = Node.PROCESS_MODE_DISABLED  # nothing may read the emptied caches
	print("left the map: heap %.1f" % _mb())
	for i in _caches.size():
		var c: Array = _caches[i]
		var was := _mb()
		var held: Variant = (c[2] as Script).get(c[1])
		if held.is_read_only() if held is Dictionary or held is Array else false:
			continue
		held.clear()
		held = null
		for f in 2:
			await get_tree().process_frame
		if was - _mb() > 0.3 or last[i] > first[i] + 5:
			print("  %-60s %5.1f MB  %d -> %d" % [c[0] + " " + c[1], was - _mb(), first[i], last[i]])
	print("all caches empty: heap %.1f" % _mb())
	get_tree().quit()
