extends Node3D
## The web pack leaves out files nothing in the game loads (tools/web/pack_skip.txt, read by
## tools/package_web.py): the older bodies of monsters that were sculpted anew. Every monster
## template is given its real body here and every summon, pet and hand-written path is looked
## up: none of their files may be on that list, and every file on it must exist.
## With `-- write` it writes the list from what it found.
## godot --headless --path . res://tests/integration/pack_skip_test.tscn
const LIST := "res://tools/web/pack_skip.txt"
const MONSTER_DIR := "res://assets/models/monsters"
var checks := 0
var failures := 0
var used := {}


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	Game.set_process(false)
	ZoneData.ensure()
	var templates := _templates()
	check(templates.size() > 120, "only %d monster templates found" % templates.size())
	for id: String in templates:
		var body := CelestialDragonVisual.make(self, templates[id])
		# A body of its own (sculpted, or drawn by code) loads no rig.
		if body.get_script() == MonsterVisual:
			check(body.model != null, "%s has no body" % id)
			_use(MonsterVisual.file_of(String(templates[id].model)), id)
		body.free()
	for id: String in Summon.KINDS:
		var model := String(Summon.KINDS[id].get("model", ""))
		# Any summon without a rig of its own may stand in as SummonMob's wolf.
		_use(MonsterVisual.file_of(model if model != "" else "blob/Dog"), id)
	for clips: Dictionary in MonsterVisual.EXTRA_CLIPS.values():
		for path: String in clips.values():
			if path != "":
				_use(path, "extra clip")
	_written_paths("res://")
	var files := _files(MONSTER_DIR)
	check(files.size() > 300, "only %d files under %s" % [files.size(), MONSTER_DIR])
	if OS.get_cmdline_user_args().has("write"):
		var idle := files.filter(func(f: String) -> bool: return not used.has(f) and not f.begins_with(ToonMonsterVisual.LOOK_DIR))
		var out := FileAccess.open(LIST, FileAccess.WRITE)
		out.store_string("# Files of the project that nothing in the game loads: left out of the web pack.\n# Written by tests/integration/pack_skip_test.tscn -- write\n")
		for f: String in idle:
			out.store_line(f.trim_prefix("res://"))
		print("written: %d files" % idle.size())
	var skipped := 0
	for line in FileAccess.get_file_as_string(LIST).split("\n", false):
		if line.begins_with("#"):
			continue
		skipped += 1
		check(files.has("res://" + line), "%s is not a file any more" % line)
		check(not used.has("res://" + line), "%s is left out of the pack but %s uses it" % [line, used.get("res://" + line, "")])
	check(skipped > 100, "only %d files on the list" % skipped)
	print("PACK SKIP: %s (%d checks, %d failures; %d templates, %d files left out)" % ["PASS" if failures == 0 else "FAIL", checks, failures, templates.size(), skipped])
	get_tree().quit(1 if failures > 0 else 0)


## Every monster the data files know: each MONSTERS table through its own accessor, and the
## bosses dressed for the raid and the dungeon.
func _templates() -> Dictionary:
	var out := {}
	for info in ProjectSettings.get_global_class_list():
		if not String(info.path).begins_with("res://data/"):
			continue
		var script := load(info.path) as GDScript
		var constants := script.get_script_constant_map()
		for name: String in constants:
			if not constants[name] is Dictionary:
				continue
			for id: Variant in constants[name]:
				var entry: Variant = constants[name][id]
				if entry is Dictionary and entry.has("model") and entry.has("height") and entry.has("atk"):
					# As it is written, and as the game hands it out.
					out["%s.%s.%s" % [info.class, name, id]] = entry
					out[String(id)] = MonsterData.get_monster(StringName(id))
	out["raid boss"] = RaidData.boss_template(MonsterData.get_monster(&"abyss_dragon"))
	out["dungeon boss"] = DungeonData.boss_template(MonsterData.get_monster(&"abyss_dragon"))
	return out


func _use(path: String, who: String) -> void:
	if used.has(path):
		return
	used[path] = who
	for d in ResourceLoader.get_dependencies(path):
		_use(d.get_slice("::", 2) if d.contains("::") else d, who)


## Paths of monster files written out in scripts, scenes and resources of the game.
func _written_paths(dir: String) -> void:
	for sub in DirAccess.get_directories_at(dir):
		if dir != "res://" or not sub in ["tests", "tools", "docs", "build", "hosting", "handoff", "assets", ".godot"]:
			_written_paths(dir.path_join(sub))
	for file in DirAccess.get_files_at(dir):
		if not file.get_extension() in ["gd", "tscn", "tres"]:
			continue
		var text := FileAccess.get_file_as_string(dir.path_join(file))
		var at := text.find(MONSTER_DIR + "/")
		while at >= 0:
			var path := text.substr(at, text.find("\"", at) - at)
			if FileAccess.file_exists(path):
				_use(path, dir.path_join(file))
			at = text.find(MONSTER_DIR + "/", at + 1)


func _files(dir: String) -> Array[String]:
	var out: Array[String] = []
	for sub in DirAccess.get_directories_at(dir):
		out.append_array(_files(dir.path_join(sub)))
	for file in DirAccess.get_files_at(dir):
		if ResourceLoader.exists(dir.path_join(file)):
			out.append(dir.path_join(file))
	return out
