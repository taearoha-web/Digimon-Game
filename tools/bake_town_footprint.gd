extends Node3D
## Looks where the town's quarters have put something on the ground (houses, benches, carts,
## beds, ponds, stepping stones) and writes it into the ground's mesh for the planting, which
## keeps off it (TownGarden). Run it again when a quarter has moved things:
##   xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --path . res://tools/bake_town_footprint.tscn
## In assets/textures/town/ground_land.res: meta "built", a byte for every square metre
## (288 x 288 round the middle), 1 where something stands or lies.

const SIDE := 288

var _built := PackedByteArray()


func _ready() -> void:
	Game.set_process(false)
	GameSettings.quality = 2
	_built.resize(SIDE * SIDE)
	var t := TownBuild.new()
	t.zone = self
	t.root = Node3D.new()
	add_child(t.root)
	t._body = StaticBody3D.new()
	t.root.add_child(t._body)
	for id in TownBuild.QUARTERS:
		await (load(TownBuild.PATH % id) as Script).build(t)
	for node in t.root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			_look(mi.mesh, [mi.global_transform])
	for node in t.root.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := node as MultiMeshInstance3D
		var places: Array[Transform3D] = []
		for i in mmi.multimesh.instance_count:
			places.append(mmi.global_transform * mmi.multimesh.get_instance_transform(i))
		if mmi.multimesh.mesh != null:
			_look(mmi.multimesh.mesh, places)
	var land := load(TownGround.LAND) as ArrayMesh
	land.set_meta("built", _built)
	ResourceSaver.save(land, TownGround.LAND, ResourceSaver.FLAG_COMPRESS)
	print("FOOTPRINT %d of %d square metres are taken" % [_built.count(1), SIDE * SIDE])
	get_tree().quit()


func _look(mesh: Mesh, places: Array[Transform3D]) -> void:
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
		for place in places:
			var w := place * v
			for i in range(0, ix.size() - 2, 3):
				var a := w[ix[i]]
				var b := w[ix[i + 1]]
				var d := w[ix[i + 2]]
				var low := minf(a.y, minf(b.y, d.y))
				var high := maxf(a.y, maxf(b.y, d.y))
				# Only what is down where grass grows; lawns and moss laid flat may be grown over.
				if low > 0.8 or high < 0.012:
					continue
				if high < 0.09 and not c.is_empty() and c[ix[i]].g > c[ix[i]].r * 1.04 and c[ix[i]].g > c[ix[i]].b * 1.04:
					continue
				var n := maxi(1, ceili(maxf(a.distance_to(b), maxf(b.distance_to(d), d.distance_to(a))) / 0.45))
				for j in n + 1:
					for k in n + 1 - j:
						var p := a + (b - a) * (float(j) / n) + (d - a) * (float(k) / n)
						if p.y < 0.8 and p.y > -0.5:
							var x := int(p.x + SIDE * 0.5)
							var z := int(p.z + SIDE * 0.5)
							if x >= 0 and z >= 0 and x < SIDE and z < SIDE:
								_built[z * SIDE + x] = 1
