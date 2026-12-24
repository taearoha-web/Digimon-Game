extends "res://tests/tools/mode_soak.gd"
## What the game's memory consists of after some rounds of travelling: each `static var` a
## script keeps, emptied in turn, then the map. Two runs with a different number of rounds
## tell what travelling adds.
##   TOON_WORLD_PLAYERS=1 godot --headless --path . res://tests/tools/heap_census.tscn -- class seconds rounds scale map,map,...


func _mb() -> float:
	return Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0


func _ready() -> void:
	WorldPlayers.persist = false
	# Before the opening nobody is in the world: two hours after it, unless it is later than that.
	WorldPresence.clock_offset = maxf(0.0, float(WorldPlayers.START_UNIX) + 7200.0 - WorldPlayers.now())
	super()


var _was := 0.0


func _process(delta: float) -> void:
	# A frame that took 3 MB or more, wherever it came from.
	var now := _mb()
	if _was > 0.0 and now - _was > 3.0:
		print("STEP +%.1f MB to %.1f, frame %d, %s, world %s" % [now - _was, now, Engine.get_process_frames(), String(main.zone.zone_id) if main and is_instance_valid(main.zone) else "-", Time.get_datetime_string_from_unix_time(int(WorldPresence.clock()))])
		_loaded()
	_was = now
	if Engine.time_scale > 1.0:
		WorldPresence.clock_offset += delta * (1.0 - 1.0 / Engine.time_scale)


## Which files have come into memory since the last time this was asked.
var _files: Array = []
var _here := {}
func _loaded() -> void:
	if _files.is_empty():
		_walk("res://", _files, ["import", "tscn", "tres", "res", "gdshader"])
	var new: Array = []
	for path: String in _files:
		var file := path.trim_suffix(".import")
		if ResourceLoader.has_cached(file) != _here.has(file):
			if _here.erase(file):
				continue
			_here[file] = true
			new.append(file.trim_prefix("res://"))
	print("  with %d files: %s" % [new.size(), new.slice(-12)])


func _play(mode: String, _round_no: int) -> void:
	await _enter(StringName(mode))
	await _fight(mode, true)
	_close_screens()


func _judge() -> void:
	get_tree().paused = true
	var rows := [[_mb(), "in use"]]
	print("MESHES read %d times, %.1f MB of copies of %d kept" % [MeshArrays.reads, MeshArrays._bytes / 1048576.0, MeshArrays._cache.size()])
	for path in DirAccess.get_files_at("res://assets/fonts"):
		if path.ends_with(".import"):
			_letters(load("res://assets/fonts/" + path.trim_suffix(".import")) as FontFile, path)
	var a := _mb()
	main.zone.free()
	main.zone = null
	rows.append([a - _mb(), "the map and what only it held"])
	# What lives on from map to map: the screens under main, then the autoloads' own variables.
	for child in main.get_children():
		_free(child, "main/" + child.name, rows)
	for child in get_tree().root.get_children():
		if child == self or child == main:
			continue
		for info in child.get_property_list():
			if int(info.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE:
				_empty(child, String(info.name), "%s.%s" % [child.name, info.name], rows)
		for sub in child.get_children():
			_free(sub, "%s/%s" % [child.name, sub.name], rows)
	var found := []
	_walk("res://", found)
	for path: String in found:
		if not ResourceLoader.has_cached(path):
			continue
		var script := load(path) as GDScript
		if script == null:
			continue
		for info in script.get_property_list():
			var name := String(info.name)
			if name.begins_with("script/") or name.begins_with("resource_") or int(info.usage) & (PROPERTY_USAGE_CATEGORY | PROPERTY_USAGE_GROUP):
				continue
			_empty(script, name, "%s:%s" % [path.trim_prefix("res://"), name], rows)
	var letters := _mb()
	for path in DirAccess.get_files_at("res://assets/fonts"):
		if path.ends_with(".import"):
			(load("res://assets/fonts/" + path.trim_suffix(".import")) as FontFile).clear_cache()
	rows.append([letters - _mb(), "the letters drawn so far"])
	rows.append([_mb(), "left"])
	for row in rows:
		print("HOLDS %8.2f %s" % row)
	OS.kill(OS.get_process_id())  # nothing of the game stands any more


## Empties the list or dictionary [param name] of [param holder] and notes what that gave back.
func _empty(holder: Object, name: String, label: String, rows: Array) -> void:
	var held: Variant = holder.get(name)
	if not (held is Array or held is Dictionary) or held.is_read_only():
		return
	var n: int = held.size()
	var b := _mb()
	held.clear()
	if b - _mb() > 0.1:
		rows.append([b - _mb(), "%s (%d)" % [label, n]])


func _free(node: Node, label: String, rows: Array) -> void:
	var b := _mb()
	node.free()
	if b - _mb() > 0.1:
		rows.append([b - _mb(), label])


## The pages of drawn letters a font keeps, by size.
func _letters(font: FontFile, name: String) -> void:
	if font == null:
		return
	var sizes := {}
	var bytes := 0
	for cache in font.get_cache_count():
		for size: Vector2i in font.get_size_cache_list(cache):
			for page in font.get_texture_count(cache, size):
				var image := font.get_texture_image(cache, size, page)
				bytes += image.get_data_size() if image else 0
				sizes[size] = int(sizes.get(size, 0)) + (image.get_data_size() / 1024 if image else 0)
	print("LETTERS %s: %.1f MB in %d sizes %s" % [name.trim_suffix(".import"), bytes / 1048576.0, sizes.size(), sizes])


static func _walk(dir: String, out: Array, kinds: Array = ["gd"]) -> void:
	for name in DirAccess.get_files_at(dir):
		if name.get_extension() in kinds:
			out.append(dir.path_join(name))
	for sub in DirAccess.get_directories_at(dir):
		if not sub.begins_with(".") and not (dir == "res://" and sub in ["tests", "tools", "hosting", "docs", "build"]):
			_walk(dir.path_join(sub), out, kinds)
