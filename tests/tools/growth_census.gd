extends RefCounted
## What grows: the size of every container a script keeps between frames.
## statics(): each `static var` Array / Dictionary / packed array in the project, counted
## with everything inside it (nested containers too). members(): the same for the
## variables of every node in the tree, summed per script and variable. Two takes compared
## (grown()) name the cache nothing bounds.

const DEEP := 6

static var _scripts: Array = []


static func _all_scripts() -> Array:
	if _scripts.is_empty():
		_walk("res://")
	return _scripts


static func _walk(dir: String) -> void:
	for name in DirAccess.get_files_at(dir):
		if name.ends_with(".gd") or name.ends_with(".gdc"):
			_scripts.append(dir.path_join(name.trim_suffix("c") if name.ends_with(".gdc") else name))
	for sub in DirAccess.get_directories_at(dir):
		if sub.begins_with(".") or (dir == "res://" and sub in ["tests", "tools", "hosting", "docs"]):
			continue
		_walk(dir.path_join(sub))


## How many values a container holds, the nested ones too.
static func weigh(value: Variant, depth := 0) -> int:
	match typeof(value):
		TYPE_DICTIONARY:
			var n: int = value.size()
			if depth < DEEP:
				for key in value:
					n += weigh(value[key], depth + 1)
			return n
		TYPE_ARRAY:
			var n: int = value.size()
			if depth < DEEP:
				for item in value:
					n += weigh(item, depth + 1)
			return n
		TYPE_STRING:
			return (value as String).length() / 64
	if typeof(value) >= TYPE_PACKED_BYTE_ARRAY and typeof(value) <= TYPE_PACKED_VECTOR4_ARRAY:
		return value.size()
	return 0


static func statics() -> Dictionary:
	var out := {}
	for path in _all_scripts():
		if not ResourceLoader.has_cached(path):
			continue  # never loaded: it holds nothing
		var script := load(path) as GDScript
		if script == null:
			continue
		for info in script.get_property_list():
			var name := String(info.name)
			if name.begins_with("script/") or name.begins_with("resource_") or int(info.usage) & PROPERTY_USAGE_CATEGORY or int(info.usage) & PROPERTY_USAGE_GROUP:
				continue
			var value: Variant = script.get(name)
			if value is Array or value is Dictionary or (typeof(value) >= TYPE_PACKED_BYTE_ARRAY):
				out[path.trim_prefix("res://") + ":" + name] = weigh(value)
	return out


static func members(root: Node) -> Dictionary:
	var out := {}
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children(true))
		var script := node.get_script() as GDScript
		if script == null:
			continue
		var label := script.resource_path.trim_prefix("res://")
		for info in node.get_property_list():
			if not int(info.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE:
				continue
			var value: Variant = node.get(info.name)
			if value is Array or value is Dictionary or typeof(value) >= TYPE_PACKED_BYTE_ARRAY:
				var key := label + ":" + String(info.name)
				out[key] = int(out.get(key, 0)) + weigh(value)
	return out


## Nodes per script (or class) under `root`.
static func kinds(root: Node) -> Dictionary:
	var out := {}
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children(true))
		var script := node.get_script() as Script
		var key := script.resource_path.get_file() if script != null and script.resource_path != "" else node.get_class()
		out[key] = int(out.get(key, 0)) + 1
	return out


## Signal connections held by every node and by the autoloads (freed ones drop out).
static func connections(root: Node) -> int:
	var n := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children(true))
		n += node.get_incoming_connections().size()
	return n


## Who listens to the parts that live as long as the game (the autoloads, the tree, the root
## window): listeners per signal. One that a map or a screen leaves behind shows here.
static func listeners(tree: SceneTree) -> Dictionary:
	var out := {}
	var hosts: Array = [tree, tree.root]
	for child in tree.root.get_children():
		hosts.append(child)
	for host: Object in hosts:
		var label := String((host as Node).name) if host is Node else "tree"
		for info in host.get_signal_list():
			var n := host.get_signal_connection_list(info.name).size()
			if n > 0:
				out[label + "." + String(info.name)] = n
	return out


## "name before -> after" of everything that grew by at least `least`, the largest first.
static func grown(before: Dictionary, after: Dictionary, least := 1) -> Array[String]:
	var rows: Array = []
	for key in after:
		var was := int(before.get(key, 0))
		if int(after[key]) - was >= least:
			rows.append([int(after[key]) - was, "%s %d -> %d" % [key, was, int(after[key])]])
	rows.sort_custom(func(a, b): return a[0] > b[0])
	var out: Array[String] = []
	for row in rows:
		out.append(row[1])
	return out


## RefCounted things (not Resources) reachable from static variables, node variables and
## node metas, per "where:class": what makes the object count rise while nodes and resources stand.
static func refs(root: Node) -> Dictionary:
	var out := {}
	var met := {}
	for path in _all_scripts():
		if not ResourceLoader.has_cached(path):
			continue
		var script := load(path) as GDScript
		if script == null:
			continue
		for info in script.get_property_list():
			if String(info.name).begins_with("script/"):
				continue
			_refs(script.get(info.name), path.get_file() + ":" + String(info.name), out, met, 0)
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children(true))
		var script := node.get_script() as GDScript
		if script != null:
			for info in node.get_property_list():
				if int(info.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE:
					_refs(node.get(info.name), script.resource_path.get_file() + ":" + String(info.name), out, met, 0)
		for meta in node.get_meta_list():
			_refs(node.get_meta(meta), "meta:" + String(meta), out, met, 0)
	return out


static func _refs(value: Variant, where: String, out: Dictionary, met: Dictionary, depth: int) -> void:
	if depth > DEEP:
		return
	if value is Array:
		for item in value:
			_refs(item, where, out, met, depth + 1)
	elif value is Dictionary:
		for key in value:
			_refs(value[key], where, out, met, depth + 1)
	elif typeof(value) == TYPE_OBJECT and is_instance_valid(value) and value is RefCounted and not value is Resource:
		if met.has(value.get_instance_id()):
			return
		met[value.get_instance_id()] = true
		var script := value.get_script() as Script
		var key: String = where + ":" + (script.resource_path.get_file() if script != null and script.resource_path != "" else value.get_class())
		out[key] = int(out.get(key, 0)) + 1
		if script != null:
			for info in value.get_property_list():
				if int(info.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE:
					_refs(value.get(info.name), where, out, met, depth + 1)
