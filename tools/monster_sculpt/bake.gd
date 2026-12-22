extends SceneTree
## Bakes the cartoon monsters' sculpts into the meshes the game loads:
##   godot --headless --path . -s res://tools/monster_sculpt/bake.gd -- [id,id...]     (none: all)
## Every *_set.gd here has `const IDS := [...]` and one function per id: func <id>(s) -> void.
const DIR := "res://tools/monster_sculpt/"
const OUT := "res://assets/models/monsters/toon/"


func _initialize() -> void:
	var want := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		want.append_array(a.split(","))
	for file in DirAccess.get_files_at(DIR):
		if not file.ends_with("_set.gd"):
			continue
		var source := load(DIR + file) as GDScript
		if source == null or not source.can_instantiate():
			printerr("BAKE cannot read ", file)
			continue
		var set_script: Object = source.new()
		for id: String in set_script.IDS:
			if not want.is_empty() and not want.has(id):
				continue
			var s: Variant = load(DIR + "toon_sculpt.gd").new()
			set_script.call(id, s)
			var mesh: ArrayMesh = s.bake_mesh()
			var err := ResourceSaver.save(mesh, OUT + id + ".res", ResourceSaver.FLAG_COMPRESS)
			var m: Dictionary = mesh.get_meta("toon")
			print("BAKED %s tris %d verts %d bones %d rig %s size %.2f..%.2f box %s %s" % [id, s.tris(), s.verts.size(), m.bones.size(), m.rig, m.low, m.high, mesh.get_aabb().size, "" if err == OK else "ERROR %d" % err])
	quit()
