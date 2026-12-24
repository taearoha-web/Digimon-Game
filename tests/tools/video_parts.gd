extends "res://tests/tools/smooth_probe.gd"
## What the video memory of a map is made of: every mesh (vertex, attribute, skin, index,
## blend shape bytes as the renderer keeps them, its shadow mesh), the skinned copy each
## character on screen has of its own, multimeshes, render targets, and who holds what
## (a node of the tree, or only a script's cache).
##   xvfb-run godot --rendering-driver opengl3 --resolution 2048x945 --fixed-fps 60 --path .
##     res://tests/tools/video_parts.tscn -- SITUATION ios q=1 warm=6 sec=4 [top=40] [tour=meadow,swamp]
## Every texture with its size and format comes from the engine's own list, which only a
## debugger can ask for: tools/video_parts.py runs this and asks.
const Census := preload("res://tests/tools/growth_census.gd")
const SKIP := ["owner", "script", "image", "multiplayer", "mesh_library"]

var _meshes := {}       # rid -> [bytes, label, live, dict of parts]
var _texs := {}         # rid -> [tex, label, live]
var _multi := {}
var _fonts := {}
var _seen := {}
var _live := true


func _mb(b: float) -> String:
	return "%7.2f" % (b / 1048576.0)


func _info(kind: int) -> float:
	return float(RenderingServer.get_rendering_info(kind))


func _ready() -> void:
	# A software renderer takes a second a frame: only the last frames are drawn.
	RenderingServer.render_loop_enabled = false
	super()


func _report(what: String) -> void:
	for z in String(opt.get("tour", "")).split(",", false):
		await main.go(StringName(z), true)
		_auto()
		await _wait(float(opt.get("stay", "6")))
	if opt.has("tour"):
		await main.go(StringName(what), true)
		await _wait(float(opt.warm))
	RenderingServer.render_loop_enabled = true
	for i in int(opt.get("drawn", "45")):
		await RenderingServer.frame_post_draw
	print("PARTS %s q%s pressure %d screen %s scale3d %.2f players %d mobs %d nodes %d" % [what, opt.q, MemoryGuard.pressure, get_window().size, get_viewport().scaling_3d_scale,
		get_tree().get_nodes_in_group("world_players").size(), get_tree().get_nodes_in_group("mobs").size(), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
	print("PARTS video %s textures %s buffers %s MB (other = render targets %s)" % [_mb(_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)), _mb(_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)), _mb(_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)),
		_mb(_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) - _info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) - _info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED))])
	_viewports()
	_collect()
	_tell()
	_glyphs()
	_layers()
	_read_back()
	# The debugger asks for the textures now.
	print("PARTS ready")
	await _wait(1.5)


func _viewports() -> void:
	var vps: Array = [get_tree().root]
	vps.append_array(get_tree().root.find_children("*", "SubViewport", true, false))
	for v: Viewport in vps:
		var size: Vector2i = (v as SubViewport).size if v is SubViewport else (v as Window).size
		print("VIEWPORT %s %s 3d scale %.2f msaa %d transparent %s update %s atlas %d disable3d %s" % [v.get_path(), size, v.scaling_3d_scale, v.msaa_3d, v.transparent_bg, (v as SubViewport).render_target_update_mode if v is SubViewport else -1, v.positional_shadow_atlas_size, v.disable_3d])
	for l in get_tree().root.find_children("*", "Light3D", true, false):
		if (l as Light3D).shadow_enabled:
			print("LIGHT with shadow %s" % l.get_path())


func _collect() -> void:
	var stack: Array[Node] = [get_tree().root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children(true))
		_props(n, _name_of(n), 0)
	_live = false
	for path in Census._all_scripts():
		if not ResourceLoader.has_cached(path):
			continue
		var script := load(path) as GDScript
		if script == null:
			continue
		for info in script.get_property_list():
			var name := String(info.name)
			if name.begins_with("script/") or name.begins_with("resource_") or int(info.usage) & (PROPERTY_USAGE_CATEGORY | PROPERTY_USAGE_GROUP) or name == "script":
				continue
			_value(script.get(name), String(path).get_file() + ":" + name, 0)


func _name_of(n: Node) -> String:
	var p := n
	var who := ""
	while p != null and p != get_tree().root:
		if p.get_script() != null:
			who = String(p.get_script().get_global_name())
			if who == "":
				who = String(p.get_script().resource_path.get_file())
			break
		p = p.get_parent()
	return "%s/%s" % [who, n.name]


func _props(o: Object, label: String, depth: int) -> void:
	for info in o.get_property_list():
		var t := int(info.type)
		if not (t in [TYPE_OBJECT, TYPE_ARRAY, TYPE_DICTIONARY]) and not (t == TYPE_NIL and int(info.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		if String(info.name) in SKIP:
			continue
		_value(o.get(info.name), label, depth + 1)


func _value(v: Variant, label: String, depth: int) -> void:
	if depth > 9:
		return
	if v is Array:
		if (v as Array).is_typed() and (v as Array).get_typed_builtin() != TYPE_OBJECT and (v as Array).get_typed_builtin() != TYPE_DICTIONARY and (v as Array).get_typed_builtin() != TYPE_ARRAY:
			return
		for e in v:
			if typeof(e) in [TYPE_OBJECT, TYPE_ARRAY, TYPE_DICTIONARY]:
				_value(e, label, depth + 1)
		return
	if v is Dictionary:
		for k in v:
			if typeof(v[k]) in [TYPE_OBJECT, TYPE_ARRAY, TYPE_DICTIONARY]:
				_value(v[k], label, depth + 1)
		return
	if not v is Resource or not is_instance_valid(v):
		return
	var r: Resource = v
	if _seen.has(r.get_instance_id()):
		return
	_seen[r.get_instance_id()] = true
	if r is Mesh:
		_mesh(r, label)
		for s in r.get_surface_count():
			_value(r.surface_get_material(s), label, depth + 1)
	elif r is Texture:
		if r is AtlasTexture:
			_value(r.atlas, label, depth + 1)
			return
		if r is ViewportTexture:
			return
		_texs[r.get_rid().get_id()] = [r, label, _live]
	elif r is MultiMesh:
		_multi[r.get_rid().get_id()] = [r.instance_count * (12 + (4 if r.use_colors else 0) + (4 if r.use_custom_data else 0)) * 4, label, _live, r.instance_count]
		_value(r.mesh, label, depth + 1)
	elif r is Font:
		for rid in (r as Font).get_rids():
			_fonts[rid.get_id()] = [rid, (r as Font).get_font_name()]
	elif r is PackedScene or r is Script or r is Animation or r is AnimationLibrary or r is AudioStream or r is Image or r is Shader or r is Skin:
		return
	else:
		_props(r, label, depth)


## [bytes, vertices, parts] of a mesh's own buffers.
static func mesh_bytes(rid: RID) -> Array:
	var sum := {"vertex": 0, "attribute": 0, "skin": 0, "index": 0, "blend": 0}
	var verts := 0
	for i in RenderingServer.mesh_get_surface_count(rid):
		var s := RenderingServer.mesh_get_surface(rid, i)
		verts += int(s.vertex_count)
		for pair in [["vertex", "vertex_data"], ["attribute", "attribute_data"], ["skin", "skin_data"], ["index", "index_data"], ["blend", "blend_shape_data"]]:
			if s.has(pair[1]):
				sum[pair[0]] += (s[pair[1]] as PackedByteArray).size()
		# The LOD index lists cannot be read: the engine puts the list into itself here.
	var all := 0
	for k in sum:
		all += int(sum[k])
	return [all, verts, sum]


func _mesh(m: Mesh, label: String) -> void:
	var b := mesh_bytes(m.get_rid())
	var fmt := 0
	if m is ArrayMesh:
		for i in m.get_surface_count():
			fmt |= int(m.surface_get_format(i))
	var shadow := 0
	if m is ArrayMesh and m.shadow_mesh != null and not _seen.has(m.shadow_mesh.get_instance_id()):
		_seen[m.shadow_mesh.get_instance_id()] = true
		shadow = mesh_bytes(m.shadow_mesh.get_rid())[0]
	_meshes[m.get_rid().get_id()] = [int(b[0]) + shadow, label, _live, b[2], shadow, m.resource_path if m.resource_path != "" else m.resource_name, b[1], fmt, m.get_class(), m.get_surface_count()]


func _tell() -> void:
	var parts := {}
	var live := 0
	var cached := 0
	var shadow := 0
	var by_label := {}
	for id in _meshes:
		var m: Array = _meshes[id]
		if m[2]:
			live += int(m[0])
		else:
			cached += int(m[0])
		shadow += int(m[4])
		for k in m[3]:
			parts[k] = int(parts.get(k, 0)) + int(m[3][k])
		var who := String(m[1]).get_slice("/", 0) if m[2] else "cache " + String(m[1])
		var row: Array = by_label.get(who, [0, 0, 0])
		row[0] += int(m[0])
		row[1] += 1
		row[2] += int(m[6])
		by_label[who] = row
	print("MESH %d meshes: held by nodes %s MB, by caches only %s MB; shadow meshes %s MB; parts %s" % [_meshes.size(), _mb(live), _mb(cached), _mb(shadow),
		", ".join(parts.keys().map(func(k): return "%s %s" % [k, _mb(parts[k])]))])
	# The copy of its vertices every skinned or morphed character has (the pose of this frame).
	var skinned := 0
	var morph := 0
	var count := 0
	var by_skin := {}
	var hidden := 0
	var by_hidden := {}
	for n in get_tree().root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var bytes := 0
		var blend := 0
		for i in mi.mesh.get_surface_count():
			if mi.mesh is ArrayMesh:
				var f := int((mi.mesh as ArrayMesh).surface_get_format(i))
				var shapes := (mi.mesh as ArrayMesh).get_blend_shape_count()
				if f & Mesh.ARRAY_FORMAT_BONES or shapes > 0:
					# MeshStorage::_mesh_instance_add_surface: position 12 bytes, normal 8, tangent 8.
					var each := 12 + (8 if f & Mesh.ARRAY_FORMAT_NORMAL else 0) + (8 if f & Mesh.ARRAY_FORMAT_TANGENT else 0)
					bytes += each * (mi.mesh as ArrayMesh).surface_get_array_len(i)
					if shapes > 0:
						blend += 2 * each * (mi.mesh as ArrayMesh).surface_get_array_len(i)
		if bytes == 0:
			continue
		count += 1
		skinned += bytes
		if not mi.is_visible_in_tree():
			hidden += bytes + blend
			var away := _name_of(mi).get_slice("/", 0) + " " + String(mi.name)
			var h: Array = by_hidden.get(away, [0, 0])
			h[0] += bytes + blend
			h[1] += 1
			by_hidden[away] = h
		morph += blend
		var who := _name_of(mi).get_slice("/", 0) + " " + (mi.mesh.resource_path.get_file() if mi.mesh.resource_path != "" else String(mi.mesh.resource_name)) + " " + String(mi.name)
		var row: Array = by_skin.get(who, [0, 0])
		row[0] += bytes + blend
		row[1] += 1
		by_skin[who] = row
	print("SKINNED %d instances with their own vertex copy %s MB, morph buffers %s MB; of nodes not shown %s MB" % [count, _mb(skinned), _mb(morph), _mb(hidden)])
	_rows("SKINNED", by_skin)
	_rows("HIDDENSKIN", by_hidden)
	var multi := 0
	for id in _multi:
		multi += int(_multi[id][0])
	print("MULTI %d multimeshes %s MB" % [_multi.size(), _mb(multi)])
	print("SUM buffers explained %s of %s MB" % [_mb(live + cached + skinned + morph + multi), _mb(_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED))])
	_rows("BYOWNER", by_label)
	var rows := _meshes.values()
	rows.sort_custom(func(a, b): return a[0] > b[0])
	for m in rows.slice(0, int(opt.get("top", "40"))):
		print("MESHTOP %s MB %7d verts %2d surfaces fmt %x shadow %s %s %s | %s | %s" % [_mb(m[0]), m[6], m[9], m[7], _mb(m[4]), "node " if m[2] else "cache", m[8], m[5], m[1]])
	for id in _texs:
		var t: Texture = _texs[id][0]
		var size := "%dx%d" % [t.get_width(), t.get_height()] if t is Texture2D else "%dx%dx%d" % [t.get_width(), t.get_height(), t.get_layers()] if t is TextureLayered else "?"
		print("TEXREF %d %s %s %s %s | %s" % [id, size, t.get_class(), "node" if _texs[id][2] else "cache", t.resource_path if t.resource_path != "" else "-", _texs[id][1]])


func _rows(tag: String, rows: Dictionary) -> void:
	var keys := rows.keys()
	keys.sort_custom(func(a, b): return rows[a][0] > rows[b][0])
	for k in keys.slice(0, int(opt.get("top", "40"))):
		print("%s %s MB %4d %s %s" % [tag, _mb(rows[k][0]), rows[k][1], str(rows[k][2]) if rows[k].size() > 2 else "", k])


## Every CanvasLayer is a pass of the 2D renderer and takes an instance buffer of
## item_buffer_size x 128 bytes for each frame in flight, also when nothing on it shows.
func _layers() -> void:
	var shown := []
	var empty := []
	var resting := 0
	for n in get_tree().root.find_children("*", "CanvasLayer", true, false):
		var layer := n as CanvasLayer
		if layer.custom_viewport != null and layer.custom_viewport != get_tree().root:
			resting += 1
			continue
		var any := false
		for c in layer.get_children():
			any = any or (c is CanvasItem and (c as CanvasItem).visible and (c as CanvasItem).modulate.a > 0.007 and layer.visible)
		(shown if any else empty).append(String(layer.name))
	print("LAYERS drawn with something on them %d %s, drawn empty %d %s, not drawn %d" % [shown.size(), shown, empty.size(), empty, resting])


## The textures whose picture the game reads for a colour: a block-compressed one would have
## to be unpacked, which the web build cannot do for ETC2.
func _read_back() -> void:
	for cache: Dictionary in [EnhanceFx._tex_cache, EnhanceWeaponFx._color_cache]:
		for id: int in cache:
			var tex := instance_from_id(id) as Texture2D
			if tex != null:
				print("READBACK %s %s" % [tex.resource_path, "COMPRESSED" if tex is CompressedTexture2D and tex.get_image().is_compressed() else ""])


## Every glyph atlas: a font keeps its own for each size and each outline width. How much of
## it glyphs fill, and how small a square would have held them (shelves of the same height).
func _glyphs() -> void:
	for theme: Theme in [ThemeDB.get_default_theme(), ThemeDB.get_project_theme()]:
		if theme != null:
			_props(theme, "theme", 0)
			_value(theme.default_font, "theme", 0)
			for type in theme.get_font_type_list():
				for name in theme.get_font_list(type):
					_value(theme.get_font(name, type), "theme", 0)
	_value(ThemeDB.fallback_font, "fallback", 0)
	var ts := TextServerManager.get_primary_interface()
	var atlases := 0
	var bytes := 0
	var filled := 0
	var small := {64: 0, 128: 0, 256: 0, 512: 0, 1024: 0}
	for id in _fonts:
		var rid: RID = _fonts[id][0]
		for size: Vector2i in ts.font_get_size_cache_list(rid):
			var n := ts.font_get_texture_count(rid, size)
			if n == 0:
				continue
			var used := 0
			var glyphs := ts.font_get_glyph_list(rid, size)
			var boxes: Array[Vector2] = []
			for g in glyphs:
				if ts.font_get_glyph_texture_idx(rid, size, g) >= 0:
					var box := ts.font_get_glyph_uv_rect(rid, size, g).size
					boxes.append(box)
					used += int((box.x + 2) * (box.y + 2))
			var all := 0
			var sizes := []
			for i in n:
				var im := ts.font_get_texture_image(rid, size, i)
				all += im.get_data_size()
				sizes.append(im.get_width())
			atlases += n
			bytes += all
			filled += used * 2
			var side := _square(boxes)
			small[side] += side * side * 2
			print("GLYPHS %-24s size %s glyphs %d atlases %s fill %.0f%% would fit %d" % [_fonts[id][1], size, boxes.size(), sizes, 100.0 * used * 2 / all, side])
	var fit := 0
	for k in small:
		fit += int(small[k])
	print("GLYPHS all: %d atlases %s MB, glyph pixels %s MB, smallest squares %s MB %s" % [atlases, _mb(bytes), _mb(filled), _mb(fit), small])


static func _square(boxes: Array[Vector2]) -> int:
	boxes = boxes.duplicate()
	boxes.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y > b.y)
	for side: int in [64, 128, 256, 512]:
		var x := 0.0
		var y := 0.0
		var h := 0.0
		for b in boxes:
			if x + b.x + 2 > side:
				x = 0
				y += h
				h = 0
			x += b.x + 2
			h = maxf(h, b.y + 2)
		if y + h <= side:
			return side
	return 1024
