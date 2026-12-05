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

## Cached meshes; past this many the dead entries are dropped, then everything.
const LIMIT := 512
## id -> [WeakRef(mesh), {surface: arrays}]
static var _cache := {}
## GPU reads done (cache misses): probes and tests.
static var reads := 0


static func release_cache() -> void:
	_cache.clear()


## The arrays (Mesh.ARRAY_*) of [param source]'s [param surface]. [param source] is a Mesh,
## or already an arrays Array (returned as it is). Callers must not modify the result.
static func of(source: Variant, surface := 0) -> Array:
	if source is Array:
		return source
	var mesh := source as Mesh
	if mesh == null:
		return []
	var id := mesh.get_instance_id()
	var entry: Array = _cache.get(id, [])
	if entry.is_empty() or (entry[0] as WeakRef).get_ref() != mesh:
		if _cache.size() >= LIMIT:
			_prune()
		entry = [weakref(mesh), {}]
		_cache[id] = entry
	var surfaces: Dictionary = entry[1]
	if not surfaces.has(surface):
		reads += 1
		surfaces[surface] = mesh.surface_get_arrays(surface)
	return surfaces[surface]


## SurfaceTool.append_from without the GPU read: [param source] is a Mesh or an arrays Array.
static func append(st: SurfaceTool, source: Variant, xform: Transform3D, surface := 0) -> void:
	st.append_from(_Source.new(of(source, surface), _primitive(source, surface)), 0, xform)


## SurfaceTool.create_from without the GPU read.
static func create_from(st: SurfaceTool, source: Variant, surface := 0) -> void:
	st.create_from_arrays(of(source, surface).duplicate(), _primitive(source, surface))
	if source is Mesh and (source as Mesh).surface_get_material(surface) != null:
		st.set_material((source as Mesh).surface_get_material(surface))


## Remembers the arrays a mesh was just built from, so reading it later costs nothing.
static func remember(mesh: Mesh, arrays: Array, surface := 0) -> Mesh:
	if mesh == null:
		return mesh
	if _cache.size() >= LIMIT:
		_prune()
	var id := mesh.get_instance_id()
	var entry: Array = _cache.get(id, [])
	if entry.is_empty() or (entry[0] as WeakRef).get_ref() != mesh:
		entry = [weakref(mesh), {}]
		_cache[id] = entry
	(entry[1] as Dictionary)[surface] = arrays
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


static func _prune() -> void:
	for id in _cache.keys():
		if (_cache[id][0] as WeakRef).get_ref() == null:
			_cache.erase(id)
	if _cache.size() >= LIMIT:
		_cache.clear()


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
