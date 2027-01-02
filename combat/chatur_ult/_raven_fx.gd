extends MeshInstance3D
## What the giant raven and its lord leave behind them: the furrows its claws tear, the curtain
## of black fire off its wings, forks of violet lightning, comets' tails, tongues of black fire
## and loose feathers (chatur_lord_yama and the form that follows it, RavenForm). Each is one
## mesh, one draw, one clock; it stands on the field and frees itself. Cosmetic only.
const FX := preload("res://shaders/chatur_raven_fx.gdshader")
const FEATHER := preload("res://shaders/chatur_raven_feather.gdshader")
const FLAME := preload("res://shaders/chatur_raven_flame.gdshader")
const Giant := preload("res://combat/chatur_ult/_giant_raven.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
enum { RAKE, CURTAIN, FORK, BLACK_TAIL, LIGHT_TAIL }

const BLACK := Color("0d0518")
const FIRE := Color("8c3aff")
const PALE := Color("ecd8ff")
const DARK_FIRE := {"c_core": Color("8c3aff"), "c_mid": Color("2a0f4e"), "c_edge": Color("0a0412")}
const VIOLET := {"c_core": Color("ffffff"), "c_mid": Color("c08cff"), "c_edge": Color("6a1ee0")}

static var _feather_mesh: Mesh
static var _flame_card: Mesh

var age := 0.0
var life := 1.0
var _mat: ShaderMaterial


static func _open(parent: Node3D, label: String, geometry: Mesh, kind: int, seconds: float, extra := {}, priority := 0) -> Node3D:
	if not is_instance_valid(parent) or not parent.is_inside_tree() or geometry == null or not VfxBudget.can_decorate():
		return null
	var node: MeshInstance3D = load("res://combat/chatur_ult/_raven_fx.gd").new()
	node.name = label
	node.mesh = geometry
	node.life = seconds
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 6.0
	var mat := ShaderMaterial.new()
	mat.shader = FX
	mat.render_priority = priority
	for pair in [["mode", kind], ["c_black", BLACK], ["c_fire", FIRE], ["c_pale", PALE], ["life", seconds], ["seed", randf() * 30.0]]:
		mat.set_shader_parameter(pair[0], pair[1])
	for key in extra:
		mat.set_shader_parameter(key, extra[key])
	node.material_override = mat
	node._mat = mat
	parent.add_child(node)
	VfxBudget.track_decoration(node)
	return node


func _process(delta: float) -> void:
	age += delta
	_mat.set_shader_parameter("age", age)
	if age >= life:
		queue_free()


## The flight broke off: what it has not reached yet is never drawn, the rest leaves soon.
func cut() -> void:
	_mat.set_shader_parameter("stop", age)
	life = minf(life, age + 0.3)
	_mat.set_shader_parameter("life", life)


# ---------------------------------------------------------------------------
# Strips along a flight
# ---------------------------------------------------------------------------
## Strips joined row by row: [param rows] of [[point, uv.x], ...] each, [param along] the UV.y
## of a row, [param times] when the flight is there. [param flip]: UV.x runs along instead.
## [param full]: UV2.x of each row (how tall a curtain hangs there).
static func _strip(rows: Array, along: Array, times: Array, flip := false, full := []) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wide := (rows[0] as Array).size()
	for i in rows.size():
		for pair: Array in rows[i]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(along[i], pair[1]) if flip else Vector2(pair[1], along[i]))
			st.set_uv2(Vector2(1.0 if full.is_empty() else float(full[i]), times[i]))
			st.add_vertex(pair[0])
	for i in rows.size() - 1:
		for j in wide - 1:
			if (rows[i][j + 1][1] as float) < (rows[i][j][1] as float):
				continue
			var a := i * wide + j
			for k in [a, a + wide, a + wide + 1, a, a + wide + 1, a + 1]:
				st.add_index(k)
	return st.commit()


static func _metres(points: Array) -> Array:
	var out := [0.0]
	for i in range(1, points.size()):
		out.append(float(out[i - 1]) + (points[i] as Vector3).distance_to(points[i - 1]))
	return out


## Furrows on the ground under [param points], [param sides] the way to their right.
static func rake(parent: Node3D, points: Array, sides: Array, times: Array, width: float, seconds: float) -> Node3D:
	var rows := []
	for i in points.size():
		var p: Vector3 = points[i]
		var s: Vector3 = (sides[i] as Vector3) * width * 0.5
		rows.append([[p - s, 0.0], [p, 0.5], [p + s, 1.0]])
	return _open(parent, "RavenRake", _strip(rows, _metres(points), times), RAKE, seconds, {"hold": seconds * 0.55}, -1)


## Two curtains of black fire, from the wings' height ([param tops], left then right of the
## flight) straight down to the ground.
static func curtain(parent: Node3D, lefts: Array, rights: Array, times: Array, ground: float, seconds: float) -> Node3D:
	var rows := []
	var full := []
	var steps := 4
	for i in lefts.size():
		var row := []
		full.append(pow(sin(PI * clampf(float(i) / float(lefts.size() - 1), 0.0, 1.0)), 0.55))
		for tops: Array in [lefts, rights]:
			for j in steps + 1:
				var f := float(j) / float(steps)
				var top: Vector3 = tops[i]
				row.append([Vector3(top.x, lerpf(ground, top.y, f), top.z), f])
		rows.append(row)
	return _open(parent, "RavenCurtain", _strip(rows, _metres(lefts), times, true, full), CURTAIN, seconds)


## A comet's tail along [param points]: two strips crossed, so it has a body from every side.
static func tail(parent: Node3D, points: Array, times: Array, width: float, kind: int, seconds: float, hold := 0.5) -> Node3D:
	var rows := []
	var full := []
	for i in points.size():
		# (Drawn out to a point at both ends.)
		full.append(minf(minf(float(points.size() - 1 - i) / 3.0, (float(i) + 0.25) / 1.6), 1.0))
		var dir: Vector3 = ((points[mini(i + 1, points.size() - 1)] as Vector3) - (points[maxi(i - 1, 0)] as Vector3))
		dir = dir.normalized() if dir.length() > 0.001 else Vector3.DOWN
		var x := dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized() * width * 0.5
		var y := dir.cross(x).normalized() * width * 0.5
		var p: Vector3 = points[i]
		rows.append([[p - x, 0.0], [p, 0.5], [p + x, 1.0], [p - y, 0.0], [p, 0.5], [p + y, 1.0]])
	return _open(parent, "RavenTail", _strip(rows, _metres(points), times, false, full), kind, seconds, {"hold": hold}, 1 if kind == LIGHT_TAIL else 0)


# ---------------------------------------------------------------------------
# Lightning
# ---------------------------------------------------------------------------
## A fork of lightning from one point to each foe, drawn anew every frame it lives (strike):
## one mesh however many it reaches.
static func forks(parent: Node3D, seconds := 0.34) -> Node3D:
	return _open(parent, "RavenForks", ImmediateMesh.new(), FORK, seconds, {}, 2)


func strike(from: Vector3, ends: Array, width := 0.34) -> void:
	var im := mesh as ImmediateMesh
	if im == null:
		return
	im.clear_surfaces()
	if ends.is_empty() or age >= life:
		return
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	var eye := camera.global_position if camera else from + Vector3(0, 14, 14)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for end: Vector3 in ends:
		var path := _jagged(from, end, 9, from.distance_to(end) * 0.075)
		_bolt(im, path, width, eye, 1.0)
		for k in 2:
			var at: Vector3 = path[3 + k * 3]
			var way := (end - from).normalized().rotated(Vector3.UP, randf_range(0.5, 1.0) * (1.0 if k == 0 else -1.0)) + Vector3(0, randf_range(-0.5, 0.2), 0)
			_bolt(im, _jagged(at, at + way * randf_range(0.9, 1.8), 4, 0.3), width * 0.6, eye, 0.85)
	im.surface_end()


static func _jagged(a: Vector3, b: Vector3, steps: int, off: float) -> Array:
	var out := [a]
	for i in range(1, steps):
		var f := float(i) / float(steps)
		out.append(a.lerp(b, f) + Vector3(randf_range(-1, 1), randf_range(-0.7, 0.7), randf_range(-1, 1)) * off * sin(PI * f) * 1.3)
	out.append(b)
	return out


static func _bolt(im: ImmediateMesh, path: Array, width: float, eye: Vector3, bright: float) -> void:
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var side := (b - a).cross(eye - a).normalized() * width * 0.5
		var taper := 1.0 - 0.4 * float(i) / float(path.size())
		var ends := [[a - side * taper, 0.0], [b - side * taper, 0.0], [b + side * taper, 1.0], [a - side * taper, 0.0], [b + side * taper, 1.0], [a + side * taper, 1.0]]
		for pair: Array in ends:
			im.surface_set_uv(Vector2(pair[1], 0.5))
			im.surface_set_uv2(Vector2(bright, 0.0))
			im.surface_add_vertex(pair[0])


# ---------------------------------------------------------------------------
# Feathers, smoke, sparks
# ---------------------------------------------------------------------------
static func feather_mesh() -> Mesh:
	if _feather_mesh == null:
		var clay := Giant.Clay.new()
		clay.feather(Vector3(0, 0, 0.5), Vector3(0, 0, -1.0), 0.13, Vector3.UP, 0.18, 4)
		_feather_mesh = clay.commit()
	return _feather_mesh


## [param count] feathers thrown from round [param at]; [param up] how far their ways lean up
## (-1 straight down .. 1 straight up), [param throw] metres a second at the start.
static func feathers(parent: Node3D, at: Vector3, count: int, radius: float, throw: float, up: float, seconds: float, sink := 1.5, spread := 0.0) -> Node3D:
	if not is_instance_valid(parent) or not parent.is_inside_tree() or not VfxBudget.can_decorate():
		return null
	if K.lean():
		count = maxi(4, count / 2)
	var xforms := []
	var customs := []
	for k in count:
		var g := float(k) * 2.39996 + randf()
		var out := Vector3(cos(g), 0, sin(g))
		var way := (out * (1.0 - absf(up)) + Vector3.UP * up + Vector3(0, randf_range(-0.2, 0.3), 0)).normalized()
		var x := way.cross(Vector3.UP if absf(way.y) < 0.95 else Vector3.RIGHT).normalized()
		var spot := out * radius * sqrt(randf()) + Vector3(0, randf_range(-0.3, 0.6) * minf(radius, 1.5), 0)
		xforms.append(Transform3D(Basis(x, way, x.cross(way)), spot))
		customs.append(Color(randf() * spread, randf(), randf_range(0.45, 1.0), throw * randf_range(0.5, 1.2)))
	var g := K.open(parent, at, seconds + spread, "RavenFeathers", at)
	if g == null:
		return null
	g.rotation = Vector3.ZERO
	g.swarm(feather_mesh(), FEATHER, {"life": seconds, "sink": sink, "ground": 0.05, "c_edge": Color("b98cff"), "c_fire": FIRE}, xforms, customs, 0.0, seconds + spread, {"fin": 0.0, "fout": 0.0})
	return g


## Tongues of black fire thrown out round [param at], [param size] metres tall.
static func flames(parent: Node3D, at: Vector3, count: int, radius: float, seconds: float, size := 1.6, rise := 0.5) -> Node3D:
	var g := K.open(parent, at, seconds + 0.3, "RavenFlames", at)
	if g == null:
		return null
	g.rotation = Vector3.ZERO
	var n := maxi(4, count / 2) if K.lean() else count
	var xforms := []
	var customs := []
	for k in n:
		var a := float(k) * 2.39996 + 0.4
		var out := Vector3(cos(a), 0, sin(a))
		xforms.append(Transform3D(Basis(out, Vector3.UP, out.cross(Vector3.UP)), out * radius * 0.25))
		customs.append(Color(0.12 * K.rand(float(k)), K.rand(float(k) + 4.0), size * (0.55 + 0.6 * K.rand(float(k) + 9.0)), radius * (0.35 + 0.65 * sqrt(K.rand(float(k) + 13.0)))))
	g.swarm(_card(), FLAME, {"life": seconds, "rise": rise, "c_black": BLACK, "c_fire": FIRE, "c_pale": PALE}, xforms, customs, 0.0, seconds + 0.2, {"fin": 0.0, "fout": 0.0})
	return g


static func _card() -> Mesh:
	if _flame_card == null:
		var quad := QuadMesh.new()
		quad.size = Vector2(1.45, 1.45)
		_flame_card = quad
	return _flame_card


## A star of violet light on each point, one draw for all of them.
static func hits(parent: Node3D, points: Array, size := 2.0) -> Node3D:
	if points.is_empty() or not is_instance_valid(parent):
		return null
	var g := K.open(parent, points[0], 0.5, "RavenHits", points[0])
	if g == null:
		return null
	g.rotation = Vector3.ZERO
	var xforms := []
	var customs := []
	for k in points.size():
		xforms.append(K.card((points[k] as Vector3) - (points[0] as Vector3), size))
		customs.append(Color(0.012 * float(k), K.rand(float(k)), 0.8 + 0.4 * K.rand(float(k) + 2.0), 0))
	g.swarm(K.mesh("quad"), K.GLOW, VIOLET.merged({"mode": 10, "billboard": true, "life": 0.4, "gain": 1.3, "grow": Vector2(0.7, 1.2)}), xforms, customs, 0.0, 0.5, {"fin": 0.0, "fout": 0.1, "priority": 2})
	return g


static func warm(slicer: SceneTree = null) -> void:
	feather_mesh()
	await FrameSlicer.pace(slicer)
