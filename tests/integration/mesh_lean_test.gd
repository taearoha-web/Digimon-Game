extends Node
## MeshLean: a mesh built by code takes a fraction of the memory and is the same mesh, triangle
## by triangle; the taunt's chains too, and the last chain leaves nothing behind.

var failures := 0
var checks := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", what)


static func bytes(mesh: ArrayMesh) -> int:
	var n := 0
	for s in mesh.get_surface_count():
		var d := RenderingServer.mesh_get_surface(mesh.get_rid(), s)
		for key in ["vertex_data", "attribute_data", "index_data"]:
			n += (d.get(key, PackedByteArray()) as PackedByteArray).size()
	return n


## [positions, normals, colours] of every corner of every triangle.
static func corners(mesh: ArrayMesh) -> Array:
	var a := mesh.surface_get_arrays(0)
	var out := [a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_COLOR]]
	if a[Mesh.ARRAY_INDEX] == null:
		return out
	var flat := [PackedVector3Array(), PackedVector3Array(), PackedColorArray()]
	for i in a[Mesh.ARRAY_INDEX]:
		for k in 3:
			flat[k].append(out[k][i])
	return flat


func same(whole: ArrayMesh, lean: ArrayMesh, what: String) -> void:
	var a := corners(whole)
	var b := corners(lean)
	check(a[0].size() == b[0].size() and a[0].size() > 0, "%s: the same triangles (%d, %d corners)" % [what, a[0].size(), b[0].size()])
	if a[0].size() != b[0].size():
		return
	var size := whole.get_aabb().size
	var off := 0.0
	var turned := 0.0
	var tint := 0.0
	for i in a[0].size():
		off = maxf(off, (a[0][i] as Vector3).distance_to(b[0][i]))
		turned = maxf(turned, (a[1][i] as Vector3).normalized().distance_to((b[1][i] as Vector3).normalized()))
		var c: Color = a[2][i]
		var d: Color = b[2][i]
		tint = maxf(tint, maxf(absf(c.r - d.r), absf(c.g - d.g)))
	check(off <= size.length() / 32000.0, "%s: every corner in its place (%.6f of %.2f)" % [what, off, size.length()])
	check(turned < 0.02, "%s: every normal (%.4f)" % [what, turned])
	check(tint < 0.005, "%s: every colour (%.4f)" % [what, tint])


func _build() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	EliteSkillArt._ring(st, 1.0, 0.2, 0.03, 0.8)
	EliteSkillArt._append(st, SpellSpectacle._crystal_mesh(), Vector3(0, 0.5, 0), Vector3.ONE * 0.4, Vector3(0.3, 0.2, 0), 0.1)
	st.generate_normals()
	return st


## The chain as it was drawn before: every link stroke by stroke in one go.
static func _whole_chain(bucket: int) -> ArrayMesh:
	var metres := float(bucket) * TauntChain.STEP
	var count := maxi(3, int(round(metres / (TauntChain.LINK * 0.78))))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sag := 0.06 + 0.012 * metres
	var spine := PackedVector3Array()
	for i in 17:
		var t := float(i) / 16.0
		spine.append(Vector3(0, -sin(t * PI) * sag, -t))
	EliteSkillArt._line(st, spine, 0.016, 0.7)
	for k in count:
		var t := (float(k) + 0.5) / float(count)
		var c := Vector3(0, -sin(t * PI) * sag, -t)
		var across := Vector3.UP if k % 2 == 0 else Vector3.RIGHT
		var pts := PackedVector3Array()
		for j in 13:
			var a := TAU * float(j) / 12.0
			pts.append(c + Vector3.FORWARD * cos(a) * (TauntChain.LINK * 0.5 / metres) + across * sin(a) * 0.075)
		EliteSkillArt._line(st, pts, 0.026, 1.0 if k % 2 == 0 else 0.4)
	st.generate_normals()
	return st.commit()


func _ready() -> void:
	var whole := _build().commit()
	var lean := MeshLean.commit(_build())
	same(whole, lean, "a ring and a crystal")
	check(bytes(lean) < bytes(whole) * 0.5, "in less than half the memory (%d of %d bytes)" % [bytes(lean), bytes(whole)])
	var bare := MeshLean.commit(_build(), false)
	same(whole, bare, "without texture coordinates")
	check(bytes(bare) < bytes(whole) * 0.25, "in less than a quarter (%d bytes)" % bytes(bare))
	check(MeshLean.commit(SurfaceTool.new()).get_surface_count() == 0, "nothing built is an empty mesh")
	# A crystal's facets, one of which the engine's own tangents cannot carry.
	var facets := SurfaceTool.new()
	facets.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var n := Vector3(1 if i & 1 else -1, 1 if i & 2 else -1, 1 if i & 4 else -1)
		for tilt: Vector3 in [Vector3.ZERO, Vector3(0.0001, 0, 0), Vector3(0, 0.003, -0.002), Vector3(0.1, 0.05, 0)]:
			facets.set_color(Color.WHITE)
			facets.set_normal((n + tilt).normalized())
			facets.add_vertex(n + tilt)
			facets.add_vertex(n * 2.0 + Vector3(0.1 * i, 0, 0))
			facets.add_vertex(n * 1.5 + Vector3(0, 0.3, 0))
	var cut := facets.commit()
	same(cut, MeshLean.from_arrays(cut.surface_get_arrays(0)), "a crystal's facets")
	for bucket in [1, 8, 23, 40]:
		var chain := TauntChain.chain_mesh(bucket)
		var before := _whole_chain(bucket)
		same(before, chain, "a chain of %.1f m" % (bucket * TauntChain.STEP))
		check(bytes(chain) < bytes(before) * 0.4, "a chain of %.1f m is lean (%d of %d bytes)" % [bucket * TauntChain.STEP, bytes(chain), bytes(before)])
	# The skill art of every class, warmed as behind a journey's curtain.
	await SpellSpectacle.warm_geometry(null)
	var total := 0
	for cache: Dictionary in [BuffArt._meshes, EliteSkillArt._meshes, MartialGeometry.cache, StarGeometry.cache, MuayThaiArt._meshes, BardSkillArt._meshes, ShadowSkillArt._meshes, LordSkillArt._meshes, CasterArt._meshes, SpellSpectacle._tube_meshes]:
		for key in cache:
			total += bytes(cache[key] as ArrayMesh)
	check(total < 14 * 1048576, "every class's skill art in under 14 MB (%.1f)" % (total / 1048576.0))
	# Two chains: the lengths kept while one is out, none after the last.
	TauntChain._meshes.clear()
	var a := _held()
	var b := _held()
	TauntChain.chain_mesh(5)
	a.free()
	await get_tree().process_frame
	check(not TauntChain._meshes.is_empty(), "a chain is out: its lengths are kept")
	b.free()
	await get_tree().process_frame
	check(TauntChain._meshes.is_empty() and TauntChain._active == 0, "the last chain takes them along")
	print("MESH LEAN: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures else 0)


func _held() -> Node3D:
	var field := Node3D.new()
	var hero := Node3D.new()
	var mob := Node3D.new()
	add_child(field)
	field.add_child(hero)
	field.add_child(mob)
	mob.position = Vector3(3, 0, 0)
	var chain := TauntChain.link(mob, hero, 5.0)
	check(chain != null, "a chain is linked")
	return chain
