extends Node3D
## The art of the nine-tailed fox's moves (FoxFx):
##   - every warning is on the ground exactly where the blow lands (FoxMoves.hits, within
##     0.3 m), at every quality, in the safe picture and under memory pressure, with the
##     effects' budget used up too; the blood moon's safe circles are always shown
##   - a warning is one draw (the moon two), a wind-up one, a blow at most six draws and six
##     thousand triangles, less at low quality
##   - everything frees itself and gives its budget back; `stop` takes back a cut-off move
##   - the map's loading draws every shader and builds every mesh the fight uses
##   godot --headless --path . res://tests/integration/fox_fx_test.tscn
## The pixels themselves are compared by tests/tools/fox_fx_shots.tscn (move "check").
const K := preload("res://combat/fox_fx/_kit.gd")
const FOX_AT := Vector3(0, 0, -12)
const KINDS := ["claw", "tails", "rain", "beam", "spirits", "moon"]
const STRIKE_DRAWS := 6
const STRIKE_TRIANGLES := 6000
## Either answer is right this near to an edge.
const NEAR := 0.3
var checks := 0
var failures := 0
var field: Node3D
var fox: Stand


class Body:
	extends Node3D

	func part_at(part: String) -> Vector3:
		return global_transform * ({"mouth": Vector3(0, 9, 5), "head": Vector3(0, 11, 3), "chest": Vector3(0, 6, 1.5), "paw_r": Vector3(-2, 4, 5)}.get(part, Vector3(0, 14, -5)) as Vector3)


class Stand:
	extends Node3D
	var visual: Body
	var dead := false

	func is_dead() -> bool:
		return dead


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	GameSettings.load_settings()
	var quality := GameSettings.quality
	var safe := GameSettings.safe_picture
	GameSettings.safe_picture = false
	MemoryGuard.force(0, get_tree())
	field = Node3D.new()
	add_child(field)
	fox = Stand.new()
	fox.visual = Body.new()
	fox.add_child(fox.visual)
	field.add_child(fox)
	fox.global_position = FOX_AT
	_warm_lists()
	for q in [2, 1, 0]:
		GameSettings.quality = q
		_shapes("quality %d" % q)
	await _full_budget()
	GameSettings.quality = 2
	GameSettings.safe_picture = true
	_shapes("safe picture")
	GameSettings.safe_picture = false
	MemoryGuard.force(2, get_tree())
	_shapes("strict memory")
	MemoryGuard.force(0, get_tree())
	var full := {}
	for q in [2, 1, 0]:
		GameSettings.quality = q
		await _costs(q, full)
	GameSettings.quality = 1
	await _leaves_nothing()
	await _stops()
	await _no_fox()
	await _zone_warm()
	GameSettings.quality = quality
	GameSettings.safe_picture = safe
	MemoryGuard.force(-1, get_tree())
	print("FOX FX: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _plan(kind: String, dir := Vector3(0.4, 0, 1), sd := 11) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	return FoxMoves.plan(kind, FOX_AT, dir, [Vector3(3, 0, 5), Vector3(-6, 0, 0)], rng)


func _clocks() -> Array:
	return get_tree().get_nodes_in_group(K.GROUP).filter(func(n: Node): return not n.is_queued_for_deletion())


func _clear() -> void:
	for n in get_tree().get_nodes_in_group(K.GROUP):
		n.free()
	for n in find_children("FoxFlash*", "CanvasLayer", true, false):
		n.free()


# ---------------------------------------------------------------------------
# Is the warning where the blow lands?
# ---------------------------------------------------------------------------

func _shapes(label: String) -> void:
	for kind: String in KINDS:
		for turn in 3:
			var shapes := _plan(kind, Vector3(0.4, 0, 1).rotated(Vector3.UP, turn * 2.1), 11 + turn)
			var node := FoxFx.telegraph(field, kind, shapes, FoxMoves.lead(kind))
			check(node != null, "%s warns (%s)" % [kind, label])
			if node == null:
				continue
			var wrong := 0
			var seen := 0
			var last := ""
			var faces := _faces(node)
			var reach := 64.0 if kind in ["moon", "beam"] else 38.0
			var step := reach / 24.0
			for ix in range(-24, 25):
				for iz in range(-24, 25):
					# Every ninth point looks closely at the fox's feet, where the shapes meet.
					var by := 0.06 if (ix + iz * 49) % 9 == 0 else step
					var p := FOX_AT + Vector3((ix + 0.13) * by, 0, (iz + 0.29) * by)
					var hit := _any(shapes, p)
					var edge := false
					for k in 8:
						if _any(shapes, p + Vector3(cos(k * PI / 4.0), 0, sin(k * PI / 4.0)) * NEAR) != hit:
							edge = true
							break
					if edge:
						continue
					seen += 1
					if _painted(node, faces, p) != hit:
						wrong += 1
						last = "%s (hit: %s)" % [p, hit]
			check(wrong == 0 and seen > 1000, "%s's warning shows where it hits, %s: %d of %d points wrong, %s" % [kind, label, wrong, seen, last])
			if kind == "moon":
				var wards := node.get_node_or_null("Wards") as MeshInstance3D
				check(wards != null and wards.visible, "the safe circles stand in light (%s)" % label)
			_clear()


func _any(shapes: Array, p: Vector3) -> bool:
	for s in shapes:
		if FoxMoves.hits(s, p):
			return true
	return false


## The flat faces of the ink: [corner, edge, edge, uv x 3, custom0, custom1].
func _faces(node: Node3D) -> Array:
	var out: Array = []
	var ink := node.get_node_or_null("Ink") as MeshInstance3D
	if ink == null:
		return out
	var arr := ink.mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var uv2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2]
	var a: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM0]
	var b: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM1]
	for i in range(0, v.size(), 3):
		if uv2[i].x > 0.5:
			continue
		var at := node.global_position
		out.append([v[i] + at, v[i + 1] + at, v[i + 2] + at, uv[i], uv[i + 1], uv[i + 2],
			Vector4(a[i * 4], a[i * 4 + 1], a[i * 4 + 2], a[i * 4 + 3]), Vector4(b[i * 4], b[i * 4 + 1], b[i * 4 + 2], b[i * 4 + 3])])
	return out


## Whether the ground at [param p] is painted: the same sums as shaders/fox_fx_warn.gdshader
## and shaders/fox_fx_moon.gdshader.
func _painted(node: Node3D, faces: Array, p: Vector3) -> bool:
	var flood := node.get_node_or_null("Flood") as MeshInstance3D
	if flood != null:
		var mat := flood.material_override as ShaderMaterial
		var d := Vector2(p.x - node.global_position.x, p.z - node.global_position.z)
		if d.length() > float(mat.get_shader_parameter("reach")):
			return false
		for s: Vector4 in mat.get_shader_parameter("safe"):
			if s.z > 0.0 and d.distance_to(Vector2(s.x, s.y)) < s.z:
				return false
		return true
	for f: Array in faces:
		var a2 := Vector2(f[0].x, f[0].z)
		var ab := Vector2(f[1].x, f[1].z) - a2
		var ac := Vector2(f[2].x, f[2].z) - a2
		var ap := Vector2(p.x, p.z) - a2
		var area := ab.cross(ac)
		if absf(area) < 0.000001:
			continue
		var s := ap.cross(ac) / area
		var t := ab.cross(ap) / area
		if s < 0.0 or t < 0.0 or s + t > 1.0:
			continue
		var uv: Vector2 = f[3] + ((f[4] as Vector2) - f[3]) * s + ((f[5] as Vector2) - f[3]) * t
		if _inside(uv, f[6], f[7]) >= 0.0:
			return true
	return false


## Metres in from the edge of the shape written in the mesh, less than 0 outside.
func _inside(p: Vector2, a: Vector4, b: Vector4) -> float:
	var l := p.length()
	if a.x < 0.5:
		return a.y - l
	var ang := atan2(p.x, p.y)
	if a.x < 1.5:
		var side := a.z - absf(ang)
		return maxf(minf(a.y - l, l * sin(side) if side < 1.57 else l), 0.5 - l)
	if (b.x > 0.0 and ang < -b.x * 0.5) or (b.y > 0.0 and ang > b.y * 0.5):
		return -1.0
	return minf(a.z * 0.5 - absf(p.x), minf(p.y, a.y - p.y))


## Nothing left of the effects' budget: the rules of the fight are still drawn.
func _full_budget() -> void:
	GameSettings.quality = 0
	var fill := Node3D.new()
	add_child(fill)
	for i in 400:
		if not VfxBudget.can_decorate():
			break
		var n := Node3D.new()
		fill.add_child(n)
		VfxBudget.track_decoration(n)
	check(not VfxBudget.can_decorate(), "the budget is used up")
	_shapes("budget used up")
	for s in _plan("claw"):
		FoxFx.strike(field, fox, "claw", s)
	check(_cost(_clocks())[0] == 1, "a blow without budget draws its painted pieces alone")
	_clear()
	fill.free()
	await get_tree().process_frame


# ---------------------------------------------------------------------------
# What does it cost?
# ---------------------------------------------------------------------------

## [draws, triangles] of what stands under [param nodes].
func _cost(nodes: Array) -> Array:
	var draws := 0
	var tris := 0
	for root: Node in nodes:
		for m in root.find_children("*", "GeometryInstance3D", true, false):
			var mesh: Mesh = null
			var times := 1
			if m is MeshInstance3D:
				mesh = m.mesh
			elif m is MultiMeshInstance3D:
				mesh = m.multimesh.mesh
				times = m.multimesh.instance_count
			for s in mesh.get_surface_count():
				draws += 1
				tris += mesh.surface_get_array_len(s) / 3 * times
			check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s casts no shadow" % m.name)
	return [draws, tris]


func _costs(q: int, full: Dictionary) -> void:
	_clear()
	await FoxFx.warm(null)
	var built: int = K._meshes.size()
	for kind: String in KINDS:
		var shapes := _plan(kind)
		var node := FoxFx.telegraph(field, kind, shapes, FoxMoves.lead(kind))
		var c := _cost([node])
		check(c[0] <= 3 and c[1] <= 6000, "%s's warning at quality %d: %d draws, %d triangles" % [kind, q, c[0], c[1]])
		_clear()
		FoxFx.windup(fox, kind, shapes, FoxMoves.lead(kind))
		var w := _cost(_clocks())
		check(w[0] == 1 and w[1] <= 3000, "%s's wind-up at quality %d: %d draws, %d triangles" % [kind, q, w[0], w[1]])
		_clear()
		FoxFx.strike(field, fox, kind, shapes[0])
		var s := _cost(_clocks())
		check(s[0] >= 1 and s[0] <= STRIKE_DRAWS and s[1] <= STRIKE_TRIANGLES, "%s's blow at quality %d: %d draws, %d triangles" % [kind, q, s[0], s[1]])
		print("COST q%d %s: warning %d/%d, wind-up %d/%d, blow %d/%d (draws/triangles)" % [q, kind, c[0], c[1], w[0], w[1], s[0], s[1]])
		_lighter(kind, q, s, full)
		_clear()
	var others := {
		"emerge": func(): FoxFx.emerge(field, FOX_AT), "roar": func(): FoxFx.roar(fox, 3),
		"fall": func(): FoxFx.fall(field, fox), "seal": func(): FoxFx.seal(field, FOX_AT)}
	for kind: String in others:
		others[kind].call()
		var s := _cost(_clocks())
		check(s[0] >= 1 and s[0] <= STRIKE_DRAWS and s[1] <= STRIKE_TRIANGLES, "%s at quality %d: %d draws, %d triangles" % [kind, q, s[0], s[1]])
		print("COST q%d %s: %d/%d" % [q, kind, s[0], s[1]])
		_lighter(kind, q, s, full)
		_clear()
	check(K._meshes.size() == built, "no mesh is built in the fight (%d warmed, %d now)" % [built, K._meshes.size()])
	await get_tree().process_frame


func _lighter(kind: String, q: int, cost: Array, full: Dictionary) -> void:
	# (A gate and a roar are a few hundred triangles to begin with.)
	if q == 2:
		full[kind] = cost[1]
	elif q == 0 and int(full[kind]) > 1000:
		check(cost[1] < int(full[kind]) * 0.8, "%s is lighter at low quality (%d of %d triangles)" % [kind, cost[1], full[kind]])


# ---------------------------------------------------------------------------
# Does it go away?
# ---------------------------------------------------------------------------

## Runs every clock to its end by hand.
func _run_out(limit: float) -> float:
	var t := 0.0
	while t < limit and not _clocks().is_empty():
		for n in _clocks():
			n.step(0.05)
		t += 0.05
	return t


func _leaves_nothing() -> void:
	_clear()
	await get_tree().process_frame
	var before := VfxBudget.counters()
	var children := field.get_child_count()
	for kind: String in KINDS:
		var shapes := _plan(kind)
		var lead := FoxMoves.lead(kind)
		var last := float(shapes[-1].at)
		FoxFx.telegraph(field, kind, shapes, lead)
		FoxFx.windup(fox, kind, shapes, lead)
		var t := _run_out(12.0)
		check(t >= lead + last and t <= lead + last + 0.6, "%s's warning ends with its last blow (%.2f s of %.2f)" % [kind, t, lead + last])
		for s in shapes:
			FoxFx.strike(field, fox, kind, s)
		t = _run_out(12.0)
		check(t < 2.6, "%s's blow is over after %.2f s" % [kind, t])
	FoxFx.emerge(field, FOX_AT)
	FoxFx.roar(fox, 1)
	FoxFx.roar(fox, 3)
	FoxFx.seal(field, FOX_AT)
	FoxFx.fall(field, fox)
	var t := _run_out(12.0)
	check(t < 7.0, "its coming, roar, fall and sleep are over after %.2f s" % t)
	await get_tree().create_timer(0.9).timeout
	await get_tree().process_frame
	check(field.get_child_count() == children, "nothing is left behind (%d nodes, %d before)" % [field.get_child_count(), children])
	check(str(VfxBudget.counters()) == str(before), "the budget is given back (%s, %s before)" % [VfxBudget.counters(), before])
	# And by itself, on the game's own clock.
	FoxFx.strike(field, fox, "rain", _plan("rain")[0])
	check(field.get_child_count() == children + 1, "a comet lands")
	await get_tree().create_timer(1.5).timeout
	check(field.get_child_count() == children, "a blow frees itself on the game's clock")


func _stops() -> void:
	var shapes := _plan("beam")
	FoxFx.telegraph(field, "beam", shapes, 2.4)
	FoxFx.windup(fox, "beam", shapes, 2.4)
	check(_clocks().size() == 2, "a warning and a wind-up stand")
	FoxFx.stop(field)
	check(_clocks().is_empty(), "stop takes both back")
	await get_tree().process_frame
	FoxFx.windup(fox, "beam", shapes, 2.4)
	fox.dead = true
	for n in _clocks():
		n.step(0.05)
	check(_clocks().is_empty(), "a wind-up ends with the fox")
	fox.dead = false
	await get_tree().process_frame


## Another player's client may hear of a blow before its fox stands, or after it is gone.
func _no_fox() -> void:
	for kind: String in KINDS:
		FoxFx.windup(null, kind, _plan(kind), 1.0)
		for s in _plan(kind):
			FoxFx.strike(field, null, kind, s)
	FoxFx.roar(null, 1)
	FoxFx.fall(field, null)
	check(FoxFx.telegraph(field, "claw", [], 1.0) == null, "no shapes, no warning")
	check(FoxFx.telegraph(null, "claw", _plan("claw"), 1.0) == null, "no ground, no warning")
	_run_out(6.0)
	check(_clocks().is_empty(), "blows without a fox end too")
	await get_tree().process_frame


# ---------------------------------------------------------------------------
# Is it ready before the fight?
# ---------------------------------------------------------------------------

## Every shader the fox's effects name is drawn while its map loads, the petals as instances.
func _warm_lists() -> void:
	var drawn := {}
	for p in ShaderWarm.MESH_SHADERS + ShaderWarm.ZONE_SHADERS[&"fox_shrine"]:
		drawn[p] = true
	var instanced := {}
	for p in ShaderWarm.INSTANCED_SHADERS + ShaderWarm.ZONE_INSTANCED[&"fox_shrine"]:
		instanced[p] = true
	var re := RegEx.create_from_string("preload\\(\"(res://shaders/[^\"]+\\.gdshader)\"\\)")
	var found := 0
	for path in ["res://combat/fox_fx.gd", "res://combat/fox_fx/_kit.gd"]:
		for m in re.search_all(FileAccess.get_file_as_string(path)):
			var p := m.get_string(1)
			found += 1
			check((instanced if p.contains("petal") else drawn).has(p), "%s is drawn while the shrine loads" % p.get_file())
	for s: Shader in [K.Q.ROCK, K.Q.CLOUD]:
		check(drawn.has(s.resource_path), "%s is drawn while the shrine loads" % s.resource_path.get_file())
	check(found == 7, "the fox's own shaders were found (%d)" % found)


class Shrine:
	extends Node3D
	var zone_id := &"fox_shrine"


func _zone_warm() -> void:
	var zone := Shrine.new()
	add_child(zone)
	K._meshes.clear()
	await ShaderWarm.warm(zone, Vector3.ZERO)
	var want: int = ShaderWarm.MESH_SHADERS.size() + ShaderWarm.INSTANCED_SHADERS.size() + ShaderWarm.ZONE_SHADERS[&"fox_shrine"].size() + ShaderWarm.ZONE_INSTANCED[&"fox_shrine"].size()
	check(ShaderWarm.last_count == want, "every shader sample is drawn (%d of %d)" % [ShaderWarm.last_count, want])
	check(K._meshes.size() == K.KINDS.size(), "every mesh of the fight is built while the shrine loads (%d of %d)" % [K._meshes.size(), K.KINDS.size()])
	var slowest := 0
	var which := ""
	K._meshes.clear()
	for kind in K.KINDS:
		var t := Time.get_ticks_usec()
		K.mesh(kind)
		t = Time.get_ticks_usec() - t
		if t > slowest:
			slowest = t
			which = kind
	# The quality changes in the middle of the fight.
	GameSettings.quality = 0
	FoxFx.telegraph(field, "claw", _plan("claw"), 1.5)
	for i in K.KINDS.size() + 2:
		await get_tree().process_frame
	check(K.ready_for_level() and K._meshes.size() == K.KINDS.size(), "another quality builds its meshes during the warning (%d of %d)" % [K._meshes.size(), K.KINDS.size()])
	_clear()
	print("MESHES: the slowest is %s, %.1f ms" % [which, slowest / 1000.0])
	await get_tree().create_timer(ShaderWarm.HOLD + 0.3).timeout
	await get_tree().process_frame
	check(zone.get_child_count() == 0, "the samples are freed again (%d)" % zone.get_child_count())
	zone.queue_free()
