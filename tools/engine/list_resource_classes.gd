extends SceneTree
## Lists every engine class stored in the project's scenes and resources, the binary ones
## the export packs included (.godot/imported, .godot/exported). class_use.py adds what the
## scripts name. Run: Godot --headless --path . -s res://tools/engine/list_resource_classes.gd -- OUT.json

const SKIPPED_FOLDERS: Array[String] = ["res://tests", "res://tools", "res://docs", "res://build", "res://hosting"]
const LOADED: Array[String] = ["tscn", "scn", "tres", "res", "ctex", "ctexarray", "ctex3d", "ccube", "ccubearray", "image", "mesh",
	"sample", "wav", "oggvorbisstr", "mp3str", "fontdata", "gdshader", "png", "jpg", "webp", "svg", "glb", "gltf", "fbx", "ogg", "ttf", "otf"]

var used: Dictionary = {}
var formats: Dictionary = {}
var seen: Dictionary = {}
var failed: Array[String] = []


func _init() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	_walk("res://")
	var names: Array = used.keys()
	names.sort()
	FileAccess.open(out, FileAccess.WRITE).store_string(JSON.stringify(
		{"classes": used, "extensions": formats, "failed": failed}, "\t"))
	print("list_resource_classes: %d classes, %d files, %d failed" % [names.size(), seen.size(), failed.size()])
	quit()


func _walk(folder: String) -> void:
	if folder.trim_suffix("/") in SKIPPED_FOLDERS or folder.begins_with("res://.git"):
		return
	var dir: DirAccess = DirAccess.open(folder)
	if dir == null:
		return
	dir.include_hidden = true
	for sub: String in dir.get_directories():
		_walk(folder.path_join(sub))
	for file: String in dir.get_files():
		var ext: String = file.get_extension().to_lower()
		if ext in LOADED:
			_file(folder.path_join(file), ext)


func _file(path: String, ext: String) -> void:
	formats[ext] = int(formats.get(ext, 0)) + 1
	if not ResourceLoader.exists(path):
		return
	var res: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if res == null:
		failed.append(path)
		return
	_value(res, path)


func _value(value: Variant, path: String) -> void:
	match typeof(value):
		TYPE_OBJECT:
			_object(value, path)
		TYPE_ARRAY:
			for item: Variant in (value as Array):
				_value(item, path)
		TYPE_DICTIONARY:
			for key: Variant in (value as Dictionary):
				_value(key, path)
				_value(value[key], path)


func _object(object: Object, path: String) -> void:
	if object == null or not is_instance_valid(object) or seen.has(object.get_instance_id()):
		return
	seen[object.get_instance_id()] = true
	_count(object.get_class(), path)
	if object is Script:
		return
	if object is PackedScene:
		var state: SceneState = (object as PackedScene).get_state()
		for node: int in state.get_node_count():
			_count(state.get_node_type(node), path)
			for i: int in state.get_node_property_count(node):
				_value(state.get_node_property_value(node, i), path)
		return
	for property: Dictionary in object.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_STORAGE:
			_value(object.get(property["name"]), path)


func _count(name: StringName, path: String) -> void:
	if name == &"":
		return
	if not used.has(name):
		used[name] = {"count": 0, "first": path}
	used[name]["count"] += 1
