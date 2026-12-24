class_name MeshLean
extends RefCounted
## Meshes built by code, in the least video memory with the same picture.
##
## A SurfaceTool mesh stores every triangle's three corners whole, 32 bytes each (position
## and tangent as full floats; a mesh with normals gets tangents whether a shader reads
## them or not): a tube's ring of six points is kept 36 times. Two things change that and
## nothing on the screen:
## - an index: corners that are the same in everything are kept once, the triangles name them
##   (the same triangles in the same order, so see-through ink still covers in the same order);
## - Godot's compressed vertices, the ones imported models use: positions as 16 bits across
##   the mesh's own box (a metre-high shield moves by at most 0.015 mm), normal and tangent as
##   one turn, texture coordinates as 16 bits. 20 bytes instead of 32.
## Not for a mesh whose NORMAL / TANGENT carry something else than a unit frame, nor for one
## whose shader compares a UV with an exact value other than its 0 or 1 ends.
const PACKED := Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
const MARK := &"lean"


## SurfaceTool.commit(), lean. [param uv] false: the shaders that draw this mesh never read
## its texture coordinates, which are the only thing keeping many corners apart.
## [param exact]: a mesh that is built into others keeps its positions to the last bit (an
## index and no compression). SurfaceTool.generate_normals smooths where corners meet, and
## rounded corners meet where the true ones miss each other by a hair.
static func commit(st: SurfaceTool, uv := true, exact := false) -> ArrayMesh:
	if not uv:
		return from_arrays(st.commit_to_arrays(), false, exact)
	st.index()
	return pack(st.commit_to_arrays(), exact)


## A lean mesh from the arrays of one with an index or without (triangles).
static func from_arrays(arrays: Array, uv := true, exact := false) -> ArrayMesh:
	if not uv:
		arrays = arrays.duplicate()
		arrays[Mesh.ARRAY_TEX_UV] = null
	if (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
		return ArrayMesh.new()
	var st := SurfaceTool.new()
	st.create_from_arrays(arrays)
	st.index()
	return pack(st.commit_to_arrays(), exact)


## The mesh of arrays that have their index already.
static func pack(arrays: Array, exact := false) -> ArrayMesh:
	if not arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array or (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
		return ArrayMesh.new()
	if not exact:
		arrays[Mesh.ARRAY_TANGENT] = _tangents(arrays[Mesh.ARRAY_NORMAL])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, 0 if exact else PACKED)
	return mark(mesh)


## A compressed normal is kept as one turn together with its tangent. The engine makes up the
## tangents of a mesh that has none, and for normals along (1, 1, -1), a crystal's facet, that
## one is no direction at all: the normal would come back as something else. Such a mesh gets
## tangents of its own; null when the engine's will do.
static func _tangents(normals: Variant) -> Variant:
	if not normals is PackedVector3Array:
		return null
	var bad := false
	for n: Vector3 in normals:
		var near := n.length_squared() * 0.33
		if n.x * n.y > near and n.x * n.z < -near:
			bad = true
			break
	if not bad:
		return null
	var out := PackedFloat32Array()
	out.resize(normals.size() * 4)
	var at := 0
	for n: Vector3 in normals:
		var near := n.length_squared() * 0.3
		var t := (Vector3(n.z, n.x, n.y) if n.x * n.y > near and n.x * n.z < -near else Vector3(n.z, -n.x, n.y)).cross(n).normalized()
		out[at] = t.x
		out[at + 1] = t.y
		out[at + 2] = t.z
		out[at + 3] = 1.0
		at += 4
	return out


## A SurfaceTool that gets pieces with an index and pieces without draws only the first: a
## lean mesh says so, and MeshArrays.append copies it corner by corner, as it was built.
static func mark(mesh: ArrayMesh) -> ArrayMesh:
	mesh.set_meta(MARK, true)
	return mesh


## The arrays without their index: three corners for every triangle.
static func whole(arrays: Array) -> Array:
	var st := SurfaceTool.new()
	st.create_from_arrays(arrays.duplicate())
	st.deindex()
	return st.commit_to_arrays()
