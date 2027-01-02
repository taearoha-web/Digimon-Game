extends Node3D
## The storm of พายุกลีบโลหิต (chatur_shadow_reaper.gd): the art alone, one root on the field
## with one clock. A kit, never a skill's own script (its name starts with "_").
##
## The assassin's figure comes apart from the feet up into hundreds of petals, black with a
## glowing blood-red edge. They run in three streams: a circle that closes the foes in, then
## across them and across again, then up into one great whirling flower, which stops, turns its
## edges down and falls on the spot where the figure stands again. One long cut, and a lily of
## blood-red light opens on every foe; one petal in five drifts to the ground instead.
##
## Everything moves in the vertex shaders by the clock (shaders/chatur_petals*): the petals are
## one MultiMesh that is made once and kept, the silk of the streams with their shadow one
## mesh, all cuts one, all lilies one. The figure is drawn by copies of its own meshes in a
## black material (the shade), at most as many as the hidden figure had.
##
##   var storm := Petals.open(field, caster, middle, spread, detail)
##   storm.slash(foes, beat)       # thin cuts open on them
##   storm.land(spot, yaw)         # where the figure will stand again
##   storm.finale(foes, across)    # the last cut
##   storm.stop()                  # the cast ended early: gone in CLOSE seconds
##
## It frees itself. Cosmetic only.

const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const PETAL := preload("res://shaders/chatur_petals.gdshader")
const SILK := preload("res://shaders/chatur_petals_silk.gdshader")
const SHADE := preload("res://shaders/chatur_petals_shade.gdshader")
const CUT := preload("res://shaders/chatur_petals_cut.gdshader")
const LILY := preload("res://shaders/chatur_petals_lily.gdshader")

## The clock, in seconds after the release.
const TORN := 0.5
const BLOOM := 2.55
const SLOW := 3.0
const TURN := 3.2
const FALL := 3.42
## The figure stands again: from the feet up between these two.
const FORM := 3.62
const WHOLE := 3.84
const END := 5.6
const CLOSE := 0.25

const STREAMS := 3
const LEGS := 15
## How many points long a stream is, by the clock: long round the foes, short and close as it
## cuts through them; and how wide, of its own width.
const TAILS := [0.0, 2.2, 0.9, 2.7, 1.2, 2.7, 1.5, 1.8, 2.3, 1.7, 2.7, 2.4]
const WIDTHS := [0.0, 0.8, 0.9, 1.05, 1.25, 1.05, 1.55, 0.52, 2.3, 0.52, 2.7, 0.9]
const PETALS := 640
const PETALS_LEAN := 220
## So many of them make the flower's crown, the others whirl round it.
const CROWN := 0.13
## One petal in so many drifts to the ground instead of coming home.
const SETTLE := 5
## How far along its path (in points) a stream has come, by the clock; each stream a little
## behind the one before it.
const HEADS := [0.0, 0.9, 0.3, 2.1, 0.55, 3.0, 1.15, 5.9, 1.5, 7.0, 1.8, 8.2, 2.1, 9.3, 2.38, 10.3, 2.65, 11.5, 2.95, 13.1, 3.2, 14.0, 9.0, 14.0]
const LATE := 0.11
const CUTS := 120
const GLIMPSE := 0.32
const GLIMPSES := [[1.42, 0], [1.86, 1], [2.24, 2]]

## How much is drawn: the petals alone; fewer petals and one cut a foe; everything.
const BARE := 0
const LEAN := 1
const RICH := 2

static var _meshes := {}
static var _swarms := {}
static var _solid := {}

var age := 0.0
var rich := true
var bare := false
var spread := 5.0

var _pts := PackedVector3Array()
var _hub := Vector3(0, 4.4, 0)
var _broad := 2.0
var _petals: MultiMeshInstance3D
var _silk: MeshInstance3D
var _cuts: MultiMeshInstance3D
var _lilies: MultiMeshInstance3D
var _cut_n := 0
var _mats: Array[ShaderMaterial] = []
var _drift := Vector3.ZERO
var _goal := Vector3.ZERO
var _goal_yaw := 0.0
var _landed := false
var _closing := -1.0
var _shade: Node3D
var _shade_mat: ShaderMaterial
## The shade's pieces: [the figure's own mesh (weak), its copy].
var _pieces: Array = []
var _figure: WeakRef
var _eyes: MeshInstance3D
var _stand := Transform3D.IDENTITY


# ---------------------------------------------------------------------------
# The storm
# ---------------------------------------------------------------------------

## Under [param field]; [param middle] the foes' middle on the ground, [param reach] how far
## the farthest stands from it.
static func open(field: Node3D, caster: Node3D, middle: Vector3, reach: float, detail: int) -> Node3D:
	if not is_instance_valid(field) or not field.is_inside_tree() or not is_instance_valid(caster):
		return null
	var storm: Node3D = new()
	storm.name = "ChaturPetals"
	field.add_child(storm)
	storm.top_level = true
	storm.global_transform = Transform3D(Basis.IDENTITY, middle)
	storm.rich = detail == RICH
	storm.bare = detail == BARE
	storm.spread = clampf(reach + 2.2, 5.0, 8.8)
	storm._build(caster)
	return storm


static func warm(slicer: SceneTree = null) -> void:
	swarm_of(PETALS_LEAN if MemoryGuard.pressure > 0 or VfxBudget.quality() == 0 else PETALS)
	await FrameSlicer.pace(slicer)
	silk_mesh()
	await FrameSlicer.pace(slicer)
	lily_mesh()
	await FrameSlicer.pace(slicer)
	cut_mesh()
	await FrameSlicer.pace(slicer)
	eyes_mesh()
	await FrameSlicer.pace(slicer)


func _build(caster: Node3D) -> void:
	var start := caster.global_position - global_position
	var tall := clampf(GodSkillArt.headroom(self, global_position) - 1.6, 3.4, 5.2)
	var bloom := clampf(spread * 0.55, 2.8, 3.8)
	_hub = _hang(Vector3(0, tall, 0), bloom * 1.7)
	_broad = clampf(spread * 0.34, 1.6, 2.6)
	_goal = start
	_pts = _paths(start)
	var from := Transform3D.IDENTITY
	_petals = MultiMeshInstance3D.new()
	_petals.multimesh = swarm_of(PETALS if rich else PETALS_LEAN)
	_put(_petals, "Petals", PETAL, {"start": start + global_position, "goal": start + global_position, "hub": _hub + global_position,
		"axis": _look(),
		"bloom": bloom, "size": 1.0 if rich else 1.3,
		"t_bloom": BLOOM, "t_slow": SLOW, "t_turn": TURN, "t_fall": FALL}, from)
	if not bare:
		_silk = MeshInstance3D.new()
		_silk.mesh = silk_mesh()
		_put(_silk, "Silk", SILK, {}, from)
		if _silk:
			(_silk.material_override as ShaderMaterial).render_priority = -1
	for mat in _mats:
		mat.set_shader_parameter("pts", _world(_pts))
	_flow()
	if not bare:
		_undress(caster)


## A piece drawn at the world's own coordinates (its shader places it), or freed when there
## is no room for it.
func _put(node: GeometryInstance3D, label: String, shader: Shader, params: Dictionary, at: Transform3D) -> void:
	node.name = label
	if not VfxBudget.can_decorate():
		node.free()
		match label:
			"Petals": _petals = null
			"Silk": _silk = null
			"Cuts": _cuts = null
			"Lilies": _lilies = null
		return
	var mat := ShaderMaterial.new()
	mat.shader = shader
	for key in params:
		mat.set_shader_parameter(key, params[key])
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	node.top_level = true
	node.global_transform = at
	var wide := spread * 2.0 + 14.0
	node.custom_aabb = AABB(global_position - Vector3(wide, 2, wide), Vector3(wide * 2.0, 16, wide * 2.0))
	VfxBudget.track_decoration(node)
	_mats.append(mat)


## The way the flower looks: up, and well over to the camera.
func _look() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	var eye := Kit.flat(camera.global_position - global_position) if camera else Vector3.BACK
	return (Vector3.UP * 0.75 + (eye.normalized() if eye.length() > 0.1 else Vector3.BACK) * 0.66).normalized()


## The flower hangs over the foes; when its rim would leave the picture at the top, it comes
## down and nearer to the camera.
func _hang(at: Vector3, rim: float) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null or camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
		return at
	var eye := Kit.flat(camera.global_position - global_position).normalized()
	var up := (Vector3.UP - _look() * Vector3.UP.dot(_look())).normalized()
	var top := get_viewport().get_visible_rect().size.y * 0.05
	for i in 9:
		if camera.unproject_position(global_position + at + up * rim).y > top:
			break
		at += eye * 0.55 + Vector3.DOWN * 0.08
	return at


func _world(points: PackedVector3Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for p in points:
		out.append(p + global_position)
	return out


## The three paths, from the storm's middle: off the caster's body, round the foes, through
## their middle, round behind them, through again, up into the flower.
func _paths(start: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	var way := Vector3(start.x, 0, start.z)
	var face := atan2(way.x, way.z) if way.length() > 0.4 else 0.0
	var r := spread
	var over := Kit.flat(_hub)
	for k in STREAMS:
		var a := face + TAU * float(k) / 3.0 + 0.7
		var spin := face + TAU * float(k) / 3.0
		out.append(start + Vector3(sin(spin) * 0.35, 0.3, cos(spin) * 0.35))
		out.append(start + Vector3(sin(spin + 1.6) * 0.8, 1.5, cos(spin + 1.6) * 0.8))
		out.append(start.lerp(_ring(a, r, 0.0), 0.45) + Vector3.UP * (2.7 + 0.3 * k))
		# The circle: a third of a turn and more for each, together the whole ring.
		for j in 4:
			out.append(_ring(a + 1.3 * float(j), r * (1.0 - 0.02 * j), 1.5 + 1.0 * sin(a + 1.3 * float(j) + float(k) * 2.1)))
		var b := a + 1.3 * 3.0
		# Across, over the far side, back across.
		out.append(_ring(b + 1.9, r * 0.24, 1.1))
		out.append(_ring(b + PI + 0.25, r * 0.98, 1.6 + 0.4 * k))
		out.append(_ring(b + PI + 1.25, r * 1.05, 3.2))
		out.append(_ring(b + PI + 2.9, r * 0.2, 1.2))
		out.append(_ring(b + TAU + 1.4, r * 0.98, 2.0))
		# Up.
		out.append(_ring(b + TAU + 2.6, r * 0.85, 3.0) + over * 0.4)
		out.append(_ring(b + TAU + 3.9, r * 0.6, _hub.y * 0.9) + over)
		out.append(_ring(b + TAU + 5.2, r * 0.4, _hub.y) + over)
	return out


static func _ring(a: float, r: float, up: float) -> Vector3:
	return Vector3(sin(a) * r, up, cos(a) * r)


static func _along(points: Array, t: float) -> float:
	var n := points.size() / 2
	for i in range(1, n):
		if t <= float(points[i * 2]):
			return lerpf(float(points[i * 2 - 1]), float(points[i * 2 + 1]), clampf((t - float(points[i * 2 - 2])) / maxf(float(points[i * 2]) - float(points[i * 2 - 2]), 0.001), 0.0, 1.0))
	return float(points[points.size() - 1])


static func head(k: int, t: float) -> float:
	var late := LATE * float(k) * smoothstep(1.0, 1.5, t) * (1.0 - smoothstep(2.6, 3.1, t))
	return _along(HEADS, t - late)


## Where stream [param k] is at [param p] points along its path (as the shaders have it).
func stream(k: int, p: float) -> Vector3:
	p = clampf(p, 0.0, float(LEGS - 1) - 0.001)
	var i := int(p)
	var o := k * LEGS
	return _pts[o + i].cubic_interpolate(_pts[o + i + 1], _pts[o + maxi(i - 1, 0)], _pts[o + mini(i + 2, LEGS - 1)], p - float(i)) + _drift * smoothstep(1.0, 3.0, p)


## The storm's middle now, on the ground.
func middle() -> Vector3:
	return global_position + _drift


func heart() -> Vector3:
	return global_position + _hub


## The foes' middle moved: the storm goes with them, unhurried.
func follow(middle: Vector3, delta: float) -> void:
	var want := Vector3(middle.x - global_position.x, 0, middle.z - global_position.z).limit_length(6.0)
	_drift = _drift.lerp(want, 1.0 - exp(-3.0 * delta))


## Where the figure will stand again, and which way it will look.
func land(spot: Vector3, yaw: float) -> void:
	_goal = spot - global_position
	_goal_yaw = yaw
	_landed = true
	if _petals:
		(_petals.material_override as ShaderMaterial).set_shader_parameter("goal", spot)


func stop() -> void:
	if _closing < 0.0:
		_closing = age


func _process(delta: float) -> void:
	age += delta
	if age >= END or (_closing >= 0.0 and age >= _closing + CLOSE):
		queue_free()
		return
	_flow()
	_dress()


func _flow() -> void:
	var heads := Vector3(head(0, age), head(1, age), head(2, age))
	var back := Vector3(head(0, age - 0.03), head(1, age - 0.03), head(2, age - 0.03))
	var tail := _along(TAILS, age)
	var wide := _broad * _along(WIDTHS, age)
	var left := 1.0 if _closing < 0.0 else clampf(1.0 - (age - _closing) / CLOSE, 0.0, 1.0)
	for mat in _mats:
		mat.set_shader_parameter("age", age)
	if _petals:
		var mat := _petals.material_override as ShaderMaterial
		mat.set_shader_parameter("heads", heads)
		mat.set_shader_parameter("rates", (heads - back) / 0.03)
		mat.set_shader_parameter("drift", _drift)
		mat.set_shader_parameter("tail", tail)
		mat.set_shader_parameter("broad", wide)
		mat.set_shader_parameter("left", left)
	if _silk:
		var mat := _silk.material_override as ShaderMaterial
		mat.set_shader_parameter("heads", heads)
		mat.set_shader_parameter("drift", _drift)
		mat.set_shader_parameter("tail", tail)
		mat.set_shader_parameter("broad", wide)
		var strength := smoothstep(0.25, 0.7, age) * (1.0 - smoothstep(BLOOM + 0.1, BLOOM + 0.6, age)) * left
		mat.set_shader_parameter("strength", strength)
		_silk.visible = strength > 0.01
	for node: Node3D in [_cuts, _lilies]:
		if is_instance_valid(node):
			node.visible = _closing < 0.0


# ---------------------------------------------------------------------------
# The cuts
# ---------------------------------------------------------------------------

## Thin cuts open on [param foes] where the streams just passed, each a moment after the last.
func slash(foes: Array[Node3D], beat: int) -> void:
	var lines := 2 if rich else 1
	for i in foes.size():
		var at := Kit.hit_point(foes[i])
		var body := Kit.body(foes[i])
		for j in lines:
			var salt := float(i * 7 + j * 3 + beat * 13)
			var lean := (0.5 + 0.5 * GodRangedKit.rand(salt)) * (1.0 if (j + beat) % 2 == 0 else -1.0)
			_cut(at + Vector3(0, 0.25 * (GodRangedKit.rand(salt + 1.0) - 0.5), 0), _screen(lean) * (1.35 + body * 1.0 + 0.4 * GodRangedKit.rand(salt + 2.0)),
				0.03 * float(i % 5) + 0.09 * float(j), 0.45, 0.075, 0.0, 0.5 + body, salt)


## The last cut: one long slit across the field through all of [param foes] along
## [param across], its hair on each of them, and a lily of light where it passed.
func finale(foes: Array[Node3D], across: Vector3) -> void:
	var mid := _drift + global_position
	if not foes.is_empty():
		mid = Vector3.ZERO
		for foe in foes:
			mid += Kit.flat(foe.global_position) / float(foes.size())
		mid.y = global_position.y
	var axis := (across + Vector3.UP * 0.13).normalized()
	_cut(mid + Vector3.UP * 1.3, axis * (spread + 5.5), 0.0, 0.95, 1.9, 1.0, 1.2, 0.0)
	# Under it the ground is cut too.
	_cut(mid + Vector3.UP * 0.06, across * (spread + 4.0), 0.03, 1.3, 0.11, 0.0, 0.0, 0.0)
	for i in foes.size():
		var off := (foes[i].global_position - mid).dot(across)
		_cut(Kit.hit_point(foes[i]), (axis + Vector3.UP * 0.12 * (GodRangedKit.rand(float(i)) - 0.5)) * (2.0 + Kit.body(foes[i])), 0.05 + 0.006 * (off + spread), 0.5, 0.1, 0.0, 0.7 + Kit.body(foes[i]), float(i))
	if foes.is_empty():
		return
	_lilies = MultiMeshInstance3D.new()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.mesh = lily_mesh()
	multi.instance_count = foes.size()
	var camera := get_viewport().get_camera_3d()
	for i in foes.size():
		var at := Kit.hit_point(foes[i])
		var eye := (camera.global_position - at).normalized() if camera else Vector3(0, 0.7, 0.7)
		# It opens towards the viewer, a little upwards.
		var y := (eye * 0.8 + Vector3.UP * 0.6).normalized()
		var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
		var s := 1.05 + Kit.body(foes[i]) * 0.6
		var off := (foes[i].global_position - mid).dot(across)
		multi.set_instance_transform(i, Transform3D(Basis(x, y, x.cross(y)) * Basis.from_scale(Vector3.ONE * s), at + eye * (0.5 + Kit.body(foes[i])) - y * 0.3 * s))
		multi.set_instance_custom_data(i, Color(age + 0.2 + 0.012 * (off + spread), GodRangedKit.rand(float(i) + 5.0), 0, 0))
	_lilies.multimesh = multi
	_put(_lilies, "Lilies", LILY, {"age": age}, Transform3D.IDENTITY)


## A direction on the screen, [param lean] radians up from its right.
func _screen(lean: float) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	var basis := camera.global_basis if camera else Basis.IDENTITY
	return basis.x * cos(lean) + basis.y * sin(lean)


func _cut(mid: Vector3, half: Vector3, wait: float, seconds: float, wide: float, kind: float, near: float, salt: float) -> void:
	if not is_instance_valid(_cuts):
		_cuts = MultiMeshInstance3D.new()
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = cut_mesh()
		multi.instance_count = CUTS
		multi.visible_instance_count = 0
		_cuts.multimesh = multi
		_cut_n = 0
		_put(_cuts, "Cuts", CUT, {"age": age}, Transform3D.IDENTITY)
		if not is_instance_valid(_cuts):
			return
		(_cuts.material_override as ShaderMaterial).render_priority = 1
	var list := _cuts.multimesh
	list.set_instance_transform(_cut_n % CUTS, Transform3D(Basis(half, Vector3(age + wait, seconds, wide), Vector3(kind, near, salt)), mid))
	_cut_n += 1
	list.visible_instance_count = mini(_cut_n, CUTS)


# ---------------------------------------------------------------------------
# The shade
# ---------------------------------------------------------------------------

## The figure of [param caster], and what it rides.
static func figures(caster: Node3D) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var visual := visual_of(caster)
	if visual:
		out.append(visual)
	var mount: Variant = caster.get("mount")
	if mount is Node3D and is_instance_valid(mount):
		out.append(mount)
	return out


static func visual_of(caster: Node3D) -> HeroVisual:
	if caster is Hero:
		return (caster as Hero).visual
	if caster is Companion:
		return (caster as Companion).visual
	if caster is Rival and is_instance_valid((caster as Rival)._rv):
		return (caster as Rival)._rv.hero_visual
	return (caster as RemotePlayer).visual if caster is RemotePlayer else null


## Copies of the figure's solid meshes (posed by its own skeleton) in the shade's black.
func _undress(caster: Node3D) -> void:
	var visual := visual_of(caster)
	if not is_instance_valid(visual):
		return
	_figure = weakref(visual)
	_stand = visual.global_transform
	_shade = Node3D.new()
	_shade.name = "Shade"
	add_child(_shade)
	_shade_mat = ShaderMaterial.new()
	_shade_mat.shader = SHADE
	for figure in figures(caster):
		for node in figure.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.mesh == null or not mi.is_visible_in_tree() or not solid(mi):
				continue
			var copy := MeshInstance3D.new()
			copy.mesh = mi.mesh
			copy.material_override = _shade_mat
			copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_shade.add_child(copy)
			copy.top_level = true
			copy.global_transform = mi.global_transform
			var bones := mi.get_node_or_null(mi.skeleton) as Skeleton3D if mi.skin else null
			if bones:
				copy.skin = mi.skin
				copy.skeleton = copy.get_path_to(bones)
			for s in mi.get_blend_shape_count():
				copy.set_blend_shape_value(s, mi.get_blend_shape_value(s))
			_pieces.append([weakref(mi), copy])
	_eyes = MeshInstance3D.new()
	_eyes.mesh = eyes_mesh()
	# Two red slits, seen through the petals and through its own hood.
	var red := StandardMaterial3D.new()
	red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red.albedo_color = Color("ff4a40")
	red.cull_mode = BaseMaterial3D.CULL_DISABLED
	red.no_depth_test = true
	red.disable_fog = true
	red.render_priority = 2
	_eyes.material_override = red
	_eyes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_eyes.visible = false
	_shade.add_child(_eyes)
	_eyes.top_level = true


## Whether [param mi] is a body to be blackened: not a glow, a card of light or a see-through
## piece, which would come out as a black slab.
static func solid(mi: MeshInstance3D) -> bool:
	var mat: Material = mi.material_override
	if mat == null and mi.mesh.get_surface_count() > 0:
		mat = mi.get_active_material(0)
	if mat is BaseMaterial3D:
		var m := mat as BaseMaterial3D
		return m.transparency in [BaseMaterial3D.TRANSPARENCY_DISABLED, BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR, BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS] and m.blend_mode == BaseMaterial3D.BLEND_MODE_MIX and m.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED
	if mat is ShaderMaterial and (mat as ShaderMaterial).shader:
		var shader := (mat as ShaderMaterial).shader
		var key := shader.get_instance_id()
		if not _solid.has(key):
			var code := shader.code
			_solid[key] = not code.contains("blend_add") and not code.contains("depth_draw_never") and (not code.contains("ALPHA =") or code.contains("ALPHA_SCISSOR"))
		return _solid[key]
	return true


## The shade by the clock: torn from the feet up, a glimpse in each crossing stream, put
## together again where it lands.
func _dress() -> void:
	if not is_instance_valid(_shade):
		return
	var visual := _figure.get_ref() as HeroVisual if _figure else null
	if not is_instance_valid(visual) or _closing >= 0.0:
		_shade.visible = false
		_eyes.visible = false
		return
	var tall := 2.6
	var shown := false
	var at := _stand
	var look := 0.0
	if age < TORN:
		shown = true
		look = 1.0
		_set_shade(global_position.y + lerpf(-0.3, tall, smoothstep(0.03, TORN, age)), 1.0, 0.0)
	elif age >= FORM and age < WHOLE and _landed:
		shown = true
		at = visual.global_transform
		_set_shade(global_position.y + lerpf(-0.1, tall + 0.4, (age - FORM) / (WHOLE - FORM)), -1.0, 0.0)
	elif rich:
		for pair: Array in GLIMPSES:
			var t := (age - float(pair[0])) / GLIMPSE
			if t < 0.0 or t >= 1.0:
				continue
			shown = true
			look = 1.0
			var k := int(pair[1])
			var p := head(k, age) - 0.35
			var here := stream(k, p)
			var dir := Kit.flat(stream(k, p + 0.1) - here)
			# Running with the stream, the face half turned to the viewer.
			var yaw := atan2(dir.x, dir.z)
			var camera := get_viewport().get_camera_3d()
			if camera:
				var eye := camera.global_position - global_position - here
				yaw = lerp_angle(yaw, atan2(eye.x, eye.z), 0.75)
			at = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.25), global_position + Vector3(here.x, here.y + 0.15, here.z))
			_set_shade(-100.0, 1.0, 0.8 * pow(absf(2.0 * t - 1.0), 3.0))
	_shade.visible = shown
	for pair: Array in _pieces:
		var copy: MeshInstance3D = pair[1]
		copy.visible = shown
	_eyes.visible = shown and look > 0.0
	if not shown:
		return
	var back := visual.global_transform.affine_inverse()
	for pair: Array in _pieces:
		var mi := (pair[0] as WeakRef).get_ref() as MeshInstance3D
		var copy: MeshInstance3D = pair[1]
		if is_instance_valid(mi):
			copy.global_transform = at * back * mi.global_transform
		else:
			copy.visible = false
	if _eyes.visible:
		# Flat to the viewer, as a gleam is; none from behind.
		var camera := get_viewport().get_camera_3d()
		var face := at * _face(visual)
		if camera and Kit.flat(camera.global_position - face.origin).dot(face.basis.z) <= 0.0:
			_eyes.visible = false
		_eyes.global_transform = Transform3D(camera.global_basis if camera else face.basis, face.origin)


func _set_shade(line: float, way: float, thin: float) -> void:
	_shade_mat.set_shader_parameter("line", line)
	_shade_mat.set_shader_parameter("way", way)
	_shade_mat.set_shader_parameter("thin", thin)


## The middle of the face, from the figure's own root.
static func _face(visual: HeroVisual) -> Transform3D:
	var bones := visual._skeleton
	if is_instance_valid(bones):
		var i := bones.find_bone("Head")
		if i < 0:
			i = bones.find_bone("head")
		if i >= 0:
			var bone := visual.global_transform.affine_inverse() * bones.global_transform * bones.get_bone_global_pose(i)
			return Transform3D(bone.basis.orthonormalized(), bone.origin) * Transform3D(Basis.IDENTITY, Vector3(0, 0.22, 0.34))
	return Transform3D(Basis.IDENTITY, Vector3(0, 1.35, 0.34))


# ---------------------------------------------------------------------------
# Meshes, made once
# ---------------------------------------------------------------------------

static func swarm_of(count: int) -> MultiMesh:
	if _swarms.has(count):
		return _swarms[count]
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = petal_mesh()
	multi.instance_count = count
	var each := ceili(float(count) / float(STREAMS))
	for i in count:
		var k := i % STREAMS
		var j := i / STREAMS
		# The flower's seat: every fourth petal or so in the crown, the others in its whirl.
		var crown := int(float(i) * CROWN) != int(float(i + 1) * CROWN)
		var seat := (float(int(float(i) * CROWN)) + 0.5) / (float(count) * CROWN) if crown else -1.0 - pow(GodRangedKit.rand(float(i) * 2.3 + 9.0), 0.8)
		var r := func(salt: float) -> float: return GodRangedKit.rand(float(i) * 1.37 + salt)
		# Denser towards the head; across the stream evenly, not in a lump.
		var lag := pow((float(j) + float(r.call(1.0))) / float(each), 1.15)
		var a := float(j) * GodRangedKit.GOLDEN
		var off := Vector2(cos(a), sin(a)) * sqrt(float(r.call(2.0)))
		multi.set_instance_transform(i, Transform3D(
			Vector3(minf(lag, 1.0), r.call(3.0), float(k)),
			Vector3(minf(seat, 1.0), floorf(float(i) * CROWN), r.call(4.0)),
			Vector3(1.0 if i % SETTLE == 2 else 0.0, off.x, off.y),
			Vector3.ZERO))
	_swarms[count] = multi
	return multi


static func _keep(kind: String, arrays: Array) -> Mesh:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_meshes[kind] = mesh
	return mesh


## Joins [param rows] rows of [param cols] points into triangles, after the points before.
static func _weave(index: PackedInt32Array, base: int, rows: int, cols: int) -> void:
	for r in rows - 1:
		for c in cols - 1:
			var i := base + r * cols + c
			index.append_array([i, i + cols, i + 1, i + 1, i + cols, i + cols + 1])


## A petal: 1 long, a third as wide, bent like a sickle and folded along its spine.
static func petal_mesh() -> Mesh:
	if _meshes.has("petal"):
		return _meshes.petal
	var pos := PackedVector3Array()
	var normal := PackedVector3Array()
	var uv := PackedVector2Array()
	var index := PackedInt32Array()
	var rows := [0.0, 0.16, 0.4, 0.68, 0.88, 1.0]
	for v: float in rows:
		var wide := 0.215 * pow(sin(PI * clampf(v * 0.97 + 0.015, 0.0, 1.0)), 0.8) * (1.15 - 0.35 * v)
		var spine := Vector3(0.17 * sin(PI * v) - 0.06, v - 0.5, 0.2 * sin(PI * v) - 0.08)
		for c in 3:
			var x := float(c) - 1.0
			pos.append(spine + Vector3(x * wide, 0, -absf(x) * wide * 0.45))
			normal.append(Vector3(x * 0.55, -0.45 * cos(PI * v), 0.8).normalized())
			uv.append(Vector2(float(c) * 0.5, v))
	_weave(index, 0, rows.size(), 3)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_NORMAL] = normal
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = index
	return _keep("petal", arrays)


## The streams' silk: for each stream its shadow and two bands.
static func silk_mesh() -> Mesh:
	if _meshes.has("silk"):
		return _meshes.silk
	var pos := PackedVector3Array()
	var uv := PackedVector2Array()
	var index := PackedInt32Array()
	var rows := 44
	for layer in [2, 0, 1]:
		for k in STREAMS:
			var base := pos.size()
			for r in rows:
				for x in 2:
					pos.append(Vector3(float(x) * 2.0 - 1.0, float(layer), float(k)))
					uv.append(Vector2(float(x), float(r) / float(rows - 1)))
			_weave(index, base, rows, 2)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = index
	return _keep("silk", arrays)


static func cut_mesh() -> Mesh:
	if _meshes.has("cut"):
		return _meshes.cut
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	return _keep("cut", arrays)


## The lily, as flat strips its shader bends: the glow first, the threads, the petals.
static func lily_mesh() -> Mesh:
	if _meshes.has("lily"):
		return _meshes.lily
	var pos := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var index := PackedInt32Array()
	for r in 2:
		for x in 2:
			pos.append(Vector3(x, r, 0) * 0.01)
			uv.append(Vector2(x, r))
			uv2.append(Vector2(0, 2))
	_weave(index, 0, 2, 2)
	for i in 17:
		var part := 0 if i >= 10 else 1
		var n := 7 if part == 0 else 10
		var phi := TAU * (float(i - 10) / 7.0 if part == 0 else (float(i) + 0.5) / 10.0)
		var rows := 10 if part == 0 else 7
		var cols := 3 if part == 0 else 2
		var base := pos.size()
		for r in rows:
			for c in cols:
				pos.append(Vector3(float(c) - 0.5, float(r) / float(rows), float(n)) * 0.01)
				uv.append(Vector2(float(c) / float(cols - 1), float(r) / float(rows - 1)))
				uv2.append(Vector2(phi, part))
		_weave(index, base, rows, cols)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = index
	return _keep("lily", arrays)


## Two slanted slits, the gleam of the shade's red eyes, facing +Z.
static func eyes_mesh() -> Mesh:
	if _meshes.has("eyes"):
		return _meshes.eyes
	var pos := PackedVector3Array()
	var index := PackedInt32Array()
	for side: float in [-1.0, 1.0]:
		var base := pos.size()
		pos.append_array([Vector3(side * 0.07, -0.08, 0.0), Vector3(side * 0.26, -0.07, 0.0), Vector3(side * 0.66, 0.22, 0.0), Vector3(side * 0.23, 0.1, 0.0)])
		index.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_INDEX] = index
	return _keep("eyes", arrays)
