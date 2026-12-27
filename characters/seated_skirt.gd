class_name SeatedSkirt
extends RefCounted
## A long skirt in the saddle. Worn standing it is a stiff cone on the hips, and the seated
## legs (SaddlePose) come out through its front: here its front is laid over the lap instead,
## out from the belt, round the knees and their boot cuffs and down past them, fading into
## the standing cut at the sides and behind, where it lies on the mount as it is.
## The vertices are moved once per mesh and body and the bent copy is kept: the same
## triangles, surfaces and materials, no shader, nothing per frame.

## The classes that wear skirts, coats and robes; plate keeps its own cut.
const ROBED: Array[StringName] = [&"mage", &"summoner", &"lunar", &"priest", &"bard", &"parasol", &"gunslinger", &"archer", &"assassin", &"darklord"]
## Where the cloth leaves the belt, over the hip joint.
const HINGE := 0.092
## How far round the knee's middle the cloth is held: the leg, its boot cuff and a hand of air.
const KNEE := 0.09
## Round the hero from straight ahead: laid over the lap up to the first, standing past the second.
const LAP := Vector2(80.0, 128.0)
## Over the lap the layers lie apart by up to this much more: a layer cut from few rows runs
## straight where the one under it bends, and would sink into it.
const LOFT := 0.036
## And by this share of its distance to the innermost cloth, up to the second number: the
## tabs and petals over the skirts too.
const OVER := Vector2(0.75, 0.042)
## And the linings, which face the legs, are tucked this much closer to them.
const TUCK := 0.014
const TURNS := 48   ## columns of the table round the hero
const STEPS := 24   ## its rows down the cloth, over REACH
const REACH := 0.48
## The innermost cloth is noted by the turn and by this many metres down, in so many rows.
const CELL := 0.05
const ROWS := 10
const CACHE_LIMIT := 32

## [mesh, body key] -> the bent copy; the key holds the mesh, so its id is never another's.
static var _cache := {}


static func release_cache() -> void:
	_cache.clear()


## Lays the skirt [param visual] wears over its lap, or lets it hang again.
static func wear(visual: HeroVisual, on: bool) -> void:
	if not visual.chibi or not visual.class_id in ROBED or not is_instance_valid(visual._saddle):
		return
	for node in visual._body_nodes:
		if not is_instance_valid(node) or not node is BoneAttachment3D or String((node as BoneAttachment3D).bone_name) != "Hips" or String(node.name).begins_with("ChibiCostume"):
			continue
		for child in node.find_children("*", "MeshInstance3D", true, false):
			var mi := child as MeshInstance3D
			if mi.has_meta(&"standing_mesh"):
				if not on:
					mi.mesh = mi.get_meta(&"standing_mesh")
					mi.remove_meta(&"standing_mesh")
			elif on and mi.mesh is ArrayMesh:
				var standing := mi.mesh
				mi.mesh = _bent(standing, mi, node as Node3D, visual)
				mi.set_meta(&"standing_mesh", standing)


static func _bent(mesh: Mesh, mi: MeshInstance3D, attach: Node3D, visual: HeroVisual) -> Mesh:
	var key := [mesh, "%d:%d:%d" % [int(visual.look.get("gender", 0)), ChibiBodies.index(visual.look), int(visual.seated)]]
	if _cache.has(key):
		return _cache[key]
	# The hip joint, the knees and the toes where this mesh was drawn.
	var local := mi.transform
	var up := mi.get_parent() as Node3D
	while up != attach:
		local = up.transform * local
		up = up.get_parent() as Node3D
	var sk := visual._skeleton
	var into := local.affine_inverse() * visual._saddle.seated_pose(sk, sk.find_bone("Hips")).affine_inverse()
	var legs := []
	for side in ["Left", "Right"]:
		for bone in ["LowerLeg", "Toes"]:
			legs.append(into * visual._saddle.seated_pose(sk, sk.find_bone(side + bone)).origin)
	var out := bend(mesh, local.affine_inverse().origin, legs)
	if _cache.size() >= CACHE_LIMIT:
		_cache.erase(_cache.keys()[0])
	_cache[key] = out
	return out


## A copy of [param mesh], a skirt round the hip joint [param hip], laid over [param legs]:
## the left knee and toes and the right ones, all in the mesh's own space.
static func bend(mesh: Mesh, hip: Vector3, legs: Array) -> ArrayMesh:
	var sheets := []
	for s in mesh.get_surface_count():
		sheets.append(mesh.surface_get_arrays(s))
	var top := hip.y + HINGE
	var inner := _inner(sheets, hip, top)
	var table := _table(hip, legs, inner)
	var under := _under(sheets, hip, top, inner)
	var out := ArrayMesh.new()
	for s in sheets.size():
		var arrays: Array = sheets[s]
		var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in at.size():
			var p := at[i]
			var down := top - p.y
			if down <= 0.0:
				continue
			var x := p.x - hip.x
			var z := p.z - hip.z
			var turn := atan2(x, z)
			if absf(turn) >= deg_to_rad(LAP.y):
				continue
			var r := maxf(sqrt(x * x + z * z), 0.0001)
			# The cloth line here: [out, up, and the way off the cloth turned with it].
			var u := (turn / TAU + 0.5) * TURNS
			var v := minf(down / REACH, 0.999) * STEPS
			var a := int(u) * (STEPS + 1) + int(v)
			var fu := u - int(u)
			var fv := v - int(v)
			var line: Vector4 = table[a].lerp(table[a + 1], fv).lerp(table[a + STEPS + 1].lerp(table[a + STEPS + 2], fv), fu)
			var off := r - inner.x - inner.y * down
			var c := x / r
			var d := z / r
			var n := normals[i]
			var ahead := n.x * c + n.z * d
			off += (clampf(off, 0.0, LOFT) + clampf((off - _at(under, u, down)) * OVER.x, 0.0, OVER.y) if ahead > -0.3 else -TUCK) * _lap(turn)
			var far := line.x + line.z * off
			at[i] = Vector3(hip.x + c * far, top + line.y + line.w * off, hip.z + d * far)
			var across := n.x * d - n.z * c
			var lean := ahead * line.z - n.y * line.w
			normals[i] = Vector3(lean * c + across * d, ahead * line.w + n.y * line.z, lean * d - across * c).normalized()
		arrays[Mesh.ARRAY_VERTEX] = at
		arrays[Mesh.ARRAY_NORMAL] = normals
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.surface_set_material(s, mesh.surface_get_material(s))
	return out


## How far off the inner line the innermost cloth lies, cell by cell: the layers over it are
## lofted by their own distance to it. INF where there is none.
static func _under(sheets: Array, hip: Vector3, top: float, inner: Vector2) -> PackedFloat32Array:
	var under := PackedFloat32Array()
	under.resize(ROWS * TURNS)
	under.fill(INF)
	for arrays: Array in sheets:
		var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in at.size():
			var down := top - at[i].y
			var x := at[i].x - hip.x
			var z := at[i].z - hip.z
			if down <= 0.0 or normals[i].x * x + normals[i].z * z <= 0.0:
				continue
			var cell := mini(int(down / CELL), ROWS - 1) * TURNS + int((atan2(x, z) / TAU + 0.5) * TURNS) % TURNS
			under[cell] = minf(under[cell], maxf(sqrt(x * x + z * z) - inner.x - inner.y * down, 0.0))
	# A layer of few rows and columns skips cells: each takes the least of those about it.
	var wide := under.duplicate()
	for row in ROWS:
		for turn in TURNS:
			var least := INF
			for a in range(maxi(row - 2, 0), mini(row + 2, ROWS - 1) + 1):
				for b in range(turn - 1, turn + 2):
					least = minf(least, under[a * TURNS + posmod(b, TURNS)])
			wide[row * TURNS + turn] = least
	return wide


## Between the middles of the four cells round a point, those with cloth in them.
static func _at(under: PackedFloat32Array, u: float, down: float) -> float:
	var x := u - 0.5
	var y := clampf(down / CELL - 0.5, 0.0, ROWS - 1.001)
	var sum := 0.0
	var weight := 0.0
	for a in 2:
		for b in 2:
			var off := under[(int(y) + a) * TURNS + posmod(floori(x) + b, TURNS)]
			if off < INF:
				var w := absf(1 - a - (y - int(y))) * absf(1 - b - (x - floorf(x)))
				sum += off * w
				weight += w
	return sum / weight if weight > 0.0 else 0.0


## 1 over the lap, 0 where the skirt hangs as it stands.
static func _lap(turn: float) -> float:
	return 1.0 - smoothstep(deg_to_rad(LAP.x), deg_to_rad(LAP.y), absf(turn))


## The innermost cloth of the skirt's front, [at the belt, wider a metre down].
static func _inner(sheets: Array, hip: Vector3, top: float) -> Vector2:
	var belt := 0.13
	var points := PackedVector2Array()
	for arrays in sheets:
		for p: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			var down := top - p.y
			if down < 0.0 or p.z < hip.z:
				continue
			var r := Vector2(p.x - hip.x, p.z - hip.z).length()
			if r < 0.09:
				continue
			if down < 0.03:
				belt = minf(belt, r)
			elif down > 0.07:
				points.append(Vector2(r, down))
	var wider := 0.5
	for q in points:
		wider = minf(wider, (q.x - belt) / q.y)
	return Vector2(belt, maxf(wider, 0.0))


## The cloth line for every turn round the hero and step down the cloth: how far out and
## how high over the belt it lies, and its outward direction (out, up).
static func _table(hip: Vector3, legs: Array, inner: Vector2) -> Array[Vector4]:
	var table: Array[Vector4] = []
	for i in TURNS + 1:
		var turn := (float(i) / TURNS - 0.5) * TAU
		var side := 0 if turn >= 0.0 else 2
		var knee: Vector3 = legs[side] - hip
		var toes: Vector3 = legs[side + 1] - hip
		var lap := _lap(turn)
		var across := absf(sin(turn))
		var ahead := maxf(cos(turn), 0.0)
		# Seen from above the lap is a rounded square round both knees.
		var reach := pow(pow(across / (absf(knee.x) + KNEE), 6.0) + pow(ahead / (knee.z + KNEE), 6.0), -1.0 / 6.0)
		var middle := Vector2(reach - KNEE, knee.y - HINGE)
		var start := Vector2(inner.x, 0.0)
		# From the belt straight to the knee's round, about it, and down.
		var way := middle - start
		var straight := sqrt(maxf(way.length_squared() - KNEE * KNEE, 0.0))
		var first := way.angle() + asin(clampf(KNEE / maxf(way.length(), KNEE), 0.0, 1.0))
		var foot := pow(pow(across / (absf(toes.x) + 0.04), 6.0) + pow(ahead / (toes.z + 0.04), 6.0), -1.0 / 6.0)
		var last := -PI * 0.5 + clampf((foot - reach) / 0.12, 0.1, 0.45)
		var round_it := maxf(first - last, 0.0) * KNEE
		for k in STEPS + 1:
			var down := REACH * k / STEPS
			var stand := Vector2(inner.x + inner.y * down, -down)
			var s := down * sqrt(1.0 + inner.y * inner.y)
			var at: Vector2
			var heading: float
			if s < straight:
				heading = first
				at = start + Vector2.from_angle(first) * s
			else:
				heading = maxf(first - (s - straight) / KNEE, last)
				at = middle + Vector2.from_angle(heading + PI * 0.5) * KNEE
				if s > straight + round_it:
					at += Vector2.from_angle(last) * (s - straight - round_it)
			at = stand.lerp(at, lap)
			var off := Vector2.from_angle((heading + PI * 0.5) * lap)
			table.append(Vector4(at.x, at.y, off.x, off.y))
	return table
