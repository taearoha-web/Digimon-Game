extends SceneTree
## Packs what tools/sculpt_heaven_palm.py sculpted into assets/vfx/heaven_palm/: the golden hand
## (hand_fine.res, hand_plain.res for low quality) and the flakes it crumbles into (flakes.res),
## which sit on its skin and carry the same corners' weights, so they bend with it.
##   godot --headless --path . -s res://tools/bake_heaven_palm.gd -- SCULPT_DIR
const OUT := "res://assets/vfx/heaven_palm/"
const FLAKES := 260


func _initialize() -> void:
	var from: String = OS.get_cmdline_user_args()[0]
	for label: String in ["fine", "plain"]:
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from.path_join("hand_%s.json" % label)))
		var arrays := _hand(d)
		_save(arrays, "hand_" + label)
		if label == "fine":
			_save(_flakes(arrays), "flakes")
	quit()


func _save(arrays: Array, label: String) -> void:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var err := ResourceSaver.save(mesh, OUT + label + ".res", ResourceSaver.FLAG_COMPRESS)
	print("%s: %d corners, %d triangles, error %d, %d bytes" % [label, (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3, err, FileAccess.get_file_as_bytes(OUT + label + ".res").size()])


## COLOR: the two fingers that move a corner (fifths) and how much; UV: its place in the ornament
## (skin) or round and along the wrist; UV2: 0 the skin, 1 the arm, 2 worked gold, 3 a jewel (in
## quarters), and its tone.
func _hand(d: Dictionary) -> Array:
	var count: int = d.v.size() / 3
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var kind := PackedVector2Array()
	for i in count:
		v.append(Vector3(d.v[i * 3], d.v[i * 3 + 1], d.v[i * 3 + 2]))
		n.append(Vector3(d.n[i * 3], d.n[i * 3 + 1], d.n[i * 3 + 2]).normalized())
		c.append(Color(float(d.who[i * 2]) / 5.0, float(d.who[i * 2 + 1]) / 5.0, d.share[i * 2], d.share[i * 2 + 1]))
		uv.append(Vector2(d.uv[i * 2], d.uv[i * 2 + 1]))
		kind.append(Vector2(float(d.kind[i * 2]) / 4.0, d.kind[i * 2 + 1]))
	var index := PackedInt32Array()
	for i in d.tri.size() / 3:
		# Godot's front faces are wound clockwise.
		index.append_array([int(d.tri[i * 3]), int(d.tri[i * 3 + 2]), int(d.tri[i * 3 + 1])])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = kind
	arrays[Mesh.ARRAY_INDEX] = index
	return arrays


## Little cards strewn over the skin and the bracelet, evenly by area. UV: the card's corner;
## UV2: two dice.
func _flakes(from: Array) -> Array:
	var v: PackedVector3Array = from[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = from[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = from[Mesh.ARRAY_COLOR]
	var index: PackedInt32Array = from[Mesh.ARRAY_INDEX]
	var dice := RandomNumberGenerator.new()
	dice.seed = 9
	var sums := PackedFloat32Array()
	var sum := 0.0
	for i in index.size() / 3:
		var a := v[index[i * 3]]
		if a.y > -0.7:
			sum += (v[index[i * 3 + 1]] - a).cross(v[index[i * 3 + 2]] - a).length()
		sums.append(sum)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	var ov := PackedVector3Array()
	var on := PackedVector3Array()
	var oc := PackedColorArray()
	var ou := PackedVector2Array()
	var od := PackedVector2Array()
	var oi := PackedInt32Array()
	for k in FLAKES:
		var at := sums.bsearch(sum * (float(k) + dice.randf()) / FLAKES)
		var a := index[mini(at, sums.size() - 1) * 3]
		var pick := Vector2(dice.randf(), dice.randf())
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			ov.append(v[a])
			on.append(n[a])
			oc.append(c[a])
			ou.append(corner)
			od.append(pick)
		oi.append_array([k * 4, k * 4 + 1, k * 4 + 2, k * 4, k * 4 + 2, k * 4 + 3])
	out[Mesh.ARRAY_VERTEX] = ov
	out[Mesh.ARRAY_NORMAL] = on
	out[Mesh.ARRAY_COLOR] = oc
	out[Mesh.ARRAY_TEX_UV] = ou
	out[Mesh.ARRAY_TEX_UV2] = od
	out[Mesh.ARRAY_INDEX] = oi
	return out
