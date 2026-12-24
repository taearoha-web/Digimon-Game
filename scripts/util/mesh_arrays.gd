class_name MeshArrays
extends RefCounted
## A mesh's vertex arrays without asking the GPU for them every time.
##
## The Compatibility renderer keeps no CPU copy of a mesh: `surface_get_arrays`,
## `SurfaceTool.append_from` / `create_from` (and `PrimitiveMesh.get_mesh_arrays`) read
## every buffer back from the GPU. In a browser each read is a synchronous round trip to
## the GPU process that first waits for all queued GPU work (shader compiles included):
## the skill-art geometry built on every zone change read ~1700 surfaces (~5000 buffer
## reads), most of the "เตรียมแสงและสกิล" wait on a phone. Here a mesh is read at most
## once while it lives (the cache is keyed by the mesh, held weakly), and geometry built
## only to be copied into another mesh skips the GPU altogether (pass its arrays).
## The data is the same; only where it comes from changes.

## Bytes the kept arrays may take. Past it the entries of dead meshes go, then those not
## asked for the longest, down to KEEP_BYTES. (A count of 512 meshes let the vertices of
## every map the hero had been to pile up to some 80 MB before they were dropped.)
const LIMIT_BYTES := 16 << 20
const KEEP_BYTES := 12 << 20
const ITEM_BYTES := {TYPE_PACKED_BYTE_ARRAY: 1, TYPE_PACKED_INT32_ARRAY: 4, TYPE_PACKED_FLOAT32_ARRAY: 4, TYPE_PACKED_FLOAT64_ARRAY: 8, TYPE_PACKED_VECTOR2_ARRAY: 8, TYPE_PACKED_VECTOR3_ARRAY: 12, TYPE_PACKED_COLOR_ARRAY: 16}
## id -> [WeakRef(mesh), {surface: arrays}, bytes, _asked when last asked for]
static var _cache := {}
static var _bytes := 0
static var _asked := 0
## GPU reads done (cache misses): probes and tests.
static var reads := 0


static func release_cache() -> void:
	_cache.clear()
	_bytes = 0


## The arrays (Mesh.ARRAY_*) of [param source]'s [param surface]. [param source] is a Mesh,
## or already an arrays Array (returned as it is). Callers must not modify the result.
static func of(source: Variant, surface := 0) -> Array:
	if source is Array:
		return source
	var mesh := source as Mesh
	if mesh == null:
		return []
	var surfaces: Dictionary = _entry(mesh)[1]
	var hit: Variant = surfaces.get(surface)
	if hit != null:
		return hit
	reads += 1
	var arrays := mesh.surface_get_arrays(surface)
	_keep(mesh, arrays, surface)
	return arrays


## of() for whoever reads a mesh once and keeps what it makes of it (OutfitDye: a hero's body,
## some 2 MB of vertices nobody asked for again): nothing is kept here.
static func once(source: Variant, surface := 0) -> Array:
	if source is Mesh and not _cache.has((source as Mesh).get_instance_id()):
		reads += 1
		return (source as Mesh).surface_get_arrays(surface)
	return of(source, surface)


## SurfaceTool.append_from without the GPU read: [param source] is a Mesh or an arrays Array.
static func append(st: SurfaceTool, source: Variant, xform: Transform3D, surface := 0) -> void:
	var arrays := of(source, surface)
	if source is Mesh and (source as Mesh).has_meta(MeshLean.MARK):
		arrays = MeshLean.whole(arrays)
	st.append_from(_Source.new(arrays, _primitive(source, surface)), 0, xform)


## SurfaceTool.create_from without the GPU read.
static func create_from(st: SurfaceTool, source: Variant, surface := 0) -> void:
	st.create_from_arrays(of(source, surface).duplicate(), _primitive(source, surface))
	if source is Mesh and (source as Mesh).surface_get_material(surface) != null:
		st.set_material((source as Mesh).surface_get_material(surface))


## Remembers the arrays a mesh was just built from, so reading it later costs nothing.
static func remember(mesh: Mesh, arrays: Array, surface := 0) -> Mesh:
	if mesh != null:
		_keep(mesh, arrays, surface)
	return mesh


## SurfaceTool.commit() that remembers the arrays (for a mesh that is read again later).
static func commit(st: SurfaceTool) -> ArrayMesh:
	var arrays := st.commit_to_arrays()
	var mesh := ArrayMesh.new()
	if (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
		return mesh
	mesh.add_surface_from_arrays(st.get_primitive_type(), arrays)
	remember(mesh, arrays)
	return mesh


## Triangles in a mesh, from its index (or vertex) count: no GPU read.
static func triangles(mesh: Mesh) -> int:
	var n := 0
	var array_mesh := mesh as ArrayMesh
	for s in mesh.get_surface_count():
		if array_mesh:
			var count := array_mesh.surface_get_array_index_len(s)
			n += (count if count > 0 else array_mesh.surface_get_array_len(s)) / 3
		else:
			var arrays := of(mesh, s)
			var idx: Variant = arrays[Mesh.ARRAY_INDEX]
			n += (idx as PackedInt32Array).size() / 3 if idx != null else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return n


## Only ArrayMesh tells its primitive; the stock primitives draw triangles (PointMesh points).
static func _primitive(source: Variant, surface: int) -> Mesh.PrimitiveType:
	if source is ArrayMesh:
		return (source as ArrayMesh).surface_get_primitive_type(surface)
	if source is PointMesh:
		return Mesh.PRIMITIVE_POINTS
	return Mesh.PRIMITIVE_TRIANGLES


## The mesh's entry (a new one when it has none, or when its id was a dead mesh's).
static func _entry(mesh: Mesh) -> Array:
	var id := mesh.get_instance_id()
	var entry: Array = _cache.get(id, [])
	if entry.is_empty() or (entry[0] as WeakRef).get_ref() != mesh:
		_drop(id)
		entry = [weakref(mesh), {}, 0, 0]
		_cache[id] = entry
	_asked += 1
	entry[3] = _asked
	return entry


static func _keep(mesh: Mesh, arrays: Array, surface: int) -> void:
	var entry := _entry(mesh)
	var surfaces: Dictionary = entry[1]
	var more := _size(arrays) - (_size(surfaces[surface]) if surfaces.has(surface) else 0)
	surfaces[surface] = arrays
	entry[2] += more
	_bytes += more
	if _bytes > LIMIT_BYTES:
		_prune()


static func _drop(id: int) -> void:
	if _cache.has(id):
		_bytes -= int(_cache[id][2])
		_cache.erase(id)


## Every mesh something is kept for (Housekeeping looks through them).
static func keys() -> Array:
	return _cache.keys()


## Drops what is kept for a mesh that no longer exists; returns whether it did.
static func expire(id: int) -> bool:
	if not _cache.has(id) or (_cache[id][0] as WeakRef).get_ref() != null:
		return false
	_drop(id)
	return true


## What they take: the engine gives an array the next power of two of the bytes it has (16 MB
## of vertices counted by their own bytes were 21 MB of a phone's page).
static func _size(arrays: Array) -> int:
	var n := 0
	for a in arrays:
		if a != null and not a.is_empty():
			n += nearest_po2(a.size() * int(ITEM_BYTES.get(typeof(a), 0)))
	return n


static func _prune() -> void:
	for id in _cache.keys():
		if (_cache[id][0] as WeakRef).get_ref() == null:
			_drop(id)
	if _bytes <= KEEP_BYTES:
		return
	var ids := _cache.keys()
	ids.sort_custom(func(a: int, b: int) -> bool: return int(_cache[a][3]) < int(_cache[b][3]))
	for id in ids:
		if _bytes <= KEEP_BYTES:
			return
		_drop(id)


## A mesh that only hands its arrays to a SurfaceTool (never drawn, no GPU buffers).
class _Source extends Mesh:
	var _arrays: Array
	var _primitive: int

	func _init(arrays: Array, primitive: int) -> void:
		_arrays = arrays
		_primitive = primitive

	func _get_surface_count() -> int:
		return 1

	func _surface_get_array_len(_index: int) -> int:
		return (_arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()

	func _surface_get_array_index_len(_index: int) -> int:
		return (_arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if _arrays[Mesh.ARRAY_INDEX] != null else 0

	func _surface_get_arrays(_index: int) -> Array:
		return _arrays

	func _surface_get_blend_shape_arrays(_index: int) -> Array[Array]:
		return []

	func _surface_get_lods(_index: int) -> Dictionary:
		return {}

	func _surface_get_format(_index: int) -> int:
		return 0

	func _surface_get_primitive_type(_index: int) -> int:
		return _primitive

	func _surface_set_material(_index: int, _material: Material) -> void:
		pass

	func _surface_get_material(_index: int) -> Material:
		return null

	func _get_blend_shape_count() -> int:
		return 0

	func _get_blend_shape_name(_index: int) -> StringName:
		return &""

	func _set_blend_shape_name(_index: int, _name: StringName) -> void:
		pass

	func _get_aabb() -> AABB:
		return AABB()
