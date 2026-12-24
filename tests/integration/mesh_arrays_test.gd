extends Node
## MeshArrays keeps the vertices of the meshes read lately and never more than its limit: the
## maps a hero has left do not pile up in a phone's memory.

var failures := 0
var checks := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", what)


func _mesh(points: int, x: float) -> ArrayMesh:
	var v := PackedVector3Array()
	v.resize(points)
	v.fill(Vector3(x, 1, 2))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _held() -> int:
	var n := 0
	for id in MeshArrays._cache:
		for s in MeshArrays._cache[id][1]:
			n += MeshArrays._size(MeshArrays._cache[id][1][s])
	return n


func _ready() -> void:
	MeshArrays.release_cache()
	var points := 30000  # 360,000 bytes of vertices
	var used := _mesh(points, -1.0)
	MeshArrays.of(used)
	var kept: Array[ArrayMesh] = []
	var worst := 0
	var right := true
	for i in 120:
		var m := _mesh(points, i)
		kept.append(m)
		right = right and (MeshArrays.of(m)[Mesh.ARRAY_VERTEX] as PackedVector3Array)[points - 1].x == float(i)
		MeshArrays.of(used)
		worst = maxi(worst, MeshArrays._bytes)
	check(right, "every mesh reads back as its own vertices")
	check(worst <= MeshArrays.LIMIT_BYTES, "never more than the limit (%.1f MB)" % (worst / 1048576.0))
	check(MeshArrays._bytes == _held(), "the count of bytes is right (%d, %d held)" % [MeshArrays._bytes, _held()])
	var before := MeshArrays.reads
	MeshArrays.of(used)
	MeshArrays.of(kept[-1])
	check(MeshArrays.reads == before, "a mesh in use is not read again")
	MeshArrays.of(kept[0])
	check(MeshArrays.reads == before + 1, "one not asked for in a long while is")
	# Dead meshes go first: the live ones stay.
	MeshArrays.release_cache()
	MeshArrays.of(used)
	for i in 60:
		MeshArrays.of(_mesh(points, i))
	before = MeshArrays.reads
	MeshArrays.of(used)
	check(MeshArrays.reads == before, "a live mesh outlasts the dead ones")
	# One mesh remembered twice counts once; one bigger than the limit does not break it.
	MeshArrays.release_cache()
	var again := MeshArrays.of(kept[1])
	MeshArrays.remember(kept[1], again)
	check(MeshArrays._bytes == _held() and MeshArrays._cache.size() == 1, "remembered twice, counted once")
	var big := _mesh(MeshArrays.LIMIT_BYTES / 12 + 9, 5.0)
	check((MeshArrays.of(big)[Mesh.ARRAY_VERTEX] as PackedVector3Array)[0].x == 5.0, "a mesh bigger than the limit still reads")
	check(MeshArrays._bytes == _held() and MeshArrays._bytes <= MeshArrays.LIMIT_BYTES, "and is not kept")
	# A mesh read once for what is made of it leaves nothing behind.
	MeshArrays.release_cache()
	before = MeshArrays.reads
	check((MeshArrays.once(kept[2])[Mesh.ARRAY_VERTEX] as PackedVector3Array)[points - 1].x == 2.0 and MeshArrays.reads == before + 1, "a mesh asked for once reads as itself")
	check(MeshArrays._cache.is_empty() and MeshArrays._bytes == 0, "and nothing of it is kept")
	MeshArrays.of(kept[2])
	MeshArrays.once(kept[2])
	check(MeshArrays.reads == before + 2 and MeshArrays._cache.size() == 1, "one that is kept anyway is not read again")
	print("MESH ARRAYS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures else 0)
