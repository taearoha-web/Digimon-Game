extends Node3D
## What ผีเสื้อแก้วพันตัว (chatur_mekhala.gd) looks like, moment by moment: the great glass wings
## unfold behind the caster, their panes come off as a thousand butterflies, a river of them
## runs round the field and parts to every foe, they pulse three times, freeze at the click,
## break, and the pieces fly together over the foes into one colossal butterfly that bursts.
## Cosmetic only: the cast owns the clock and the blows, and tells this where things stand.
##
##   var stage := Stage.open(field, plan)        # see open()
##   stage.foe(i, feet, height, half_width)      # every frame, for each foe marked
##   stage.fell(i)                               # its butterflies go back to the river
##   stage.play(clock, wings_at)                 # seconds after the release
##   stage.leave()                               # fades within LEAVE s and frees itself
##
## Every moving thing is one draw, moved by its shader: the wings, their colours on the
## ground, the butterflies (two draws: the fine ones near, the many small), the river's
## band, the blades, the rings, the dust. The lean one (an AI's cast, low quality, memory
## pressure) keeps the wings, one draw of fewer butterflies, the blades and the rings.
const Glass := preload("res://combat/chatur_ult/_glass_butterfly.gd")
const WINGS := preload("res://shaders/chatur_glass_wings.gdshader")
const SWARM := preload("res://shaders/chatur_glass_swarm.gdshader")
const LIGHT := preload("res://shaders/chatur_glass_light.gdshader")
const BLADES := preload("res://shaders/chatur_glass_blades.gdshader")

## The beats, in seconds after the release.
const UNFOLD := 0.05
const RIVER := 0.8
const PART := 1.55
const PULSES := [2.55, 2.95, 3.35]
const CLICK := 3.7
const SHATTER := 3.98
const AGAIN := 0.48
const OVER := SHATTER + AGAIN + 1.9

const LEAVE := 0.28
## Half the span of the great wings, in metres.
const SPAN := 3.9
const FOES := 12
## How many butterflies: [the fine ones, the small ones] at low, medium and high quality.
const COUNT := [[0, 150], [120, 360], [190, 690]]
## How many of them sit on one foe.
const SITTERS := [9, 13, 17]
const DUST := [0, 50, 110]

var plan := {}
var lean := false
var clock := 0.0
var _wings: ShaderMaterial
var _ground: ShaderMaterial
var _wing_nodes: Array[MeshInstance3D] = []
var _swarms: Array[ShaderMaterial] = []
var _swarm_nodes: Array[MultiMeshInstance3D] = []
var _band: MeshInstance3D
var _late: Array[GeometryInstance3D] = []
var _feet := PackedVector4Array()
var _stand := PackedVector4Array()
var _leaving := -1.0
var _here := Transform3D.IDENTITY
var _start := Transform3D.IDENTITY
var _there := Transform3D.IDENTITY


## [param plan]: wings (Transform3D: where the great wings open, its scale half their span),
## there (Transform3D: the colossal butterfly over the foes), heart and round (the river's
## middle and radius), entry and way (the angle it comes in at, which way it turns), eye
## (the camera), foes (how many are marked), lean, grade (quality 0..2).
static func open(field: Node3D, p_plan: Dictionary) -> Node3D:
	if not is_instance_valid(field) or not field.is_inside_tree():
		return null
	var stage: Node3D = new()
	stage.name = "GlassButterflies"
	stage.plan = p_plan
	field.add_child(stage)
	stage.top_level = true
	stage.global_transform = Transform3D.IDENTITY
	stage._build()
	stage.play(0.0, p_plan.wings)
	return stage


static func warm(slicer: SceneTree = null) -> void:
	await Glass.warm(slicer)
	_quad()
	await FrameSlicer.pace(slicer)
	_sliver()
	await FrameSlicer.pace(slicer)


## The plan of a cast: [param me] the caster's feet, [param spots] its foes (Vector4: the feet
## and half the width), [param camera] who watches (null: from the south).
static func plan_for(me: Vector3, camera: Camera3D, spots: Array, p_lean: bool, grade: int) -> Dictionary:
	var middle := me
	for spot: Vector4 in spots:
		middle += (Vector3(spot.x, me.y, spot.z) - me) / float(spots.size())
	var heart := me.lerp(middle, 0.8)
	heart.y = me.y
	var reach := 0.0
	for spot: Vector4 in spots:
		reach = maxf(reach, Vector2(spot.x - heart.x, spot.z - heart.z).length() + spot.w * 0.6)
	var round := clampf(maxf(reach + 1.0, Vector2(me.x - heart.x, me.z - heart.z).length() * 0.95), 4.0, 8.0)
	var eye := camera.global_position if camera else me + Vector3(0, 16, 16)
	var back := eye - me
	var flat := Vector3(back.x, 0, back.z)
	flat = flat.normalized() if flat.length() > 0.1 else Vector3(0, 0, 1)
	var pitch := atan2(back.y, maxf(Vector2(back.x, back.z).length(), 0.1))
	var yaw := atan2(flat.x, flat.z)
	var from := me - heart
	return {"wings": wings_place(me, yaw, pitch), "yaw": yaw, "pitch": pitch,
		"there": colossus(heart, round, yaw, pitch, 1.0),
		"heart": heart, "round": round, "entry": atan2(from.x, from.z) if Vector2(from.x, from.z).length() > 0.3 else yaw, "way": 1.0,
		"eye": eye, "slope": flat * 0.62 + flat.cross(Vector3.UP) * 0.12, "foes": spots.size(), "lean": p_lean, "grade": grade}


## Where the colossal butterfly gathers; [param fit] makes it smaller, to stay on the screen.
static func colossus(heart: Vector3, wide: float, yaw: float, pitch: float, fit: float) -> Transform3D:
	return _place(heart + Vector3.UP * 3.4 * fit, yaw, pitch * 0.6, clampf(wide * 0.98, 4.3, 5.8) * fit)


## Where the great wings hang for a caster standing at [param feet].
static func wings_place(feet: Vector3, yaw: float, pitch: float) -> Transform3D:
	return _place(feet + Vector3(0, 3.0, 0) - Vector3(sin(yaw), 0, cos(yaw)) * 0.55, yaw, pitch * 0.5, SPAN)


## Wings standing at [param at] with their face to the camera, leaning back to meet it.
static func _place(at: Vector3, yaw: float, tilt: float, half: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -tilt) * Basis.from_scale(Vector3(half, half * 0.88, half)), at)


func _build() -> void:
	lean = bool(plan.get("lean", false))
	var grade := 0 if lean else clampi(int(plan.get("grade", 2)), 0, 2)
	_start = plan.wings
	_here = _start
	_there = plan.there
	_feet.resize(FOES)
	_stand.resize(FOES)
	for i in FOES:
		_stand[i] = Vector4(2.0, -1.0, 0.0, 0.0)
	var river := {"heart": plan.heart, "round_": plan.round, "entry": plan.entry, "way": plan.way}
	if not lean:
		_ground = _put(Glass.wings(), WINGS, {"cast": 0.62, "slope": plan.get("slope", Vector3(0.1, 0.0, 0.6)), "floor_y": float(plan.heart.y) + 0.05}, -2)
		_wing_nodes.append(get_child(-1))
	_wings = _put(Glass.wings(), WINGS, {"lead": 0.0085, "again": AGAIN, "there": _there}, 3)
	if _wings:
		_wing_nodes.append(get_child(-1))
	if not lean:
		if _put(Glass.band(), LIGHT, river.merged({"mode": 0, "width": 1.0}), 0):
			_band = get_child(-1)
	_fill(grade, river)
	_burst(grade)


## One mesh, one draw.
func _put(mesh: Mesh, shader: Shader, params: Dictionary, order: int) -> ShaderMaterial:
	if not VfxBudget.can_decorate():
		return null
	var node := MeshInstance3D.new()
	node.mesh = mesh
	return _dress(node, shader, params, order)


## Many of one mesh, one draw. [param rows]: [place, custom].
func _many(mesh: Mesh, shader: Shader, params: Dictionary, order: int, rows: Array) -> ShaderMaterial:
	if rows.is_empty() or not VfxBudget.can_decorate():
		return null
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	# (Without colours of its own a multimesh with custom data has its mesh's painted black.)
	multi.use_colors = true
	multi.use_custom_data = true
	multi.mesh = mesh
	multi.instance_count = rows.size()
	for i in rows.size():
		var row: Array = rows[i]
		multi.set_instance_transform(i, row[0])
		multi.set_instance_custom_data(i, row[1])
		multi.set_instance_color(i, Color.WHITE)
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	return _dress(node, shader, params, order)


func _dress(node: GeometryInstance3D, shader: Shader, params: Dictionary, order: int) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = order
	for key in params:
		mat.set_shader_parameter(key, params[key])
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Only the shader knows where it is: a box round the whole field (the wings are placed and
	# scaled as a node; the rest lies in world space).
	var at: Vector3 = Vector3.ZERO if shader == WINGS else plan.heart
	var half := 7.0 if shader == WINGS else 20.0
	node.custom_aabb = AABB(at - Vector3.ONE * half, Vector3.ONE * half * 2.0)
	add_child(node)
	VfxBudget.track_decoration(node)
	return mat


## The thousand: each from its pane of the wings, some sent to each foe, the rest the river's.
func _fill(grade: int, river: Dictionary) -> void:
	var count: Array = COUNT[grade]
	var dice := RandomNumberGenerator.new()
	dice.seed = 20
	var foes := mini(int(plan.get("foes", 0)), FOES)
	var sit := int(SITTERS[grade] * (1.6 if foes <= 3 else 1.0))
	# The mesh, how many, its lead, its size (half its span), how wide they ride.
	var kinds := [[Glass.butterfly(), int(count[0]), 0.02, Vector2(0.3, 0.46), 1.0],
		[Glass.mote(), int(count[1]), 0.03, Vector2(0.24, 0.4) if grade == 0 else Vector2(0.11, 0.2), 1.1 if grade == 0 else 1.7]]
	var sent := 0
	for kind: Array in kinds:
		var n: int = kind[1]
		var rows := []
		var spots := Glass.perches(n, dice)
		for i in n:
			var lag := (float(i) + dice.randf()) / n
			var foe := -1.0
			# Those that ride in the front three quarters of the river are sent out.
			if lag < 0.75 and sent < sit * foes and dice.randf() < 0.75:
				foe = float(sent % foes)
				sent += 1
			var span: Vector2 = kind[3]
			var size := lerpf(span.x, span.y, dice.randf()) * (1.12 if foe >= 0.0 else 1.0)
			rows.append([Transform3D(Basis.from_scale(Vector3.ONE * size), _start * spots[i]), Color(lag, dice.randf(), foe, dice.randf())])
		var mat := _many(kind[0], SWARM, river.merged({"lead": kind[2], "stray": kind[4], "small": 1.0 if kind[0] == Glass.mote() and grade > 0 else 0.0, "part_at": PART, "again": AGAIN, "eye": plan.eye, "carry": _there * _start.affine_inverse()}), 2, rows)
		if mat:
			_swarms.append(mat)
			_swarm_nodes.append(get_child(-1))


## What the shatter leaves: a flower of blades and a ring at every foe, the great ones in the
## middle, the dust. Placed when it comes (the foes move).
func _burst(grade: int) -> void:
	var n := maxi(1, mini(int(plan.get("foes", 0)), FOES))
	var rows := []
	for i in n + 2:
		rows.append([Transform3D.IDENTITY, Color(0, float(i) * 0.37, 0, 0)])
	if _many(Glass.razors(), BLADES, {"life": 0.62}, 4, rows):
		_late.append(get_child(-1))
	if _many(_quad(), LIGHT, {"mode": 1, "life": 0.75}, -1, rows):
		_late.append(get_child(-1))
	var dust: int = DUST[grade]
	if dust > 0:
		var dice := RandomNumberGenerator.new()
		dice.seed = 5
		rows = []
		for i in dust:
			var a := dice.randf() * TAU
			var r := float(plan.round) * 1.15 * sqrt(dice.randf())
			rows.append([Transform3D(Basis.from_scale(Vector3(0.05, 0.13, 0.05) * dice.randf_range(0.7, 1.5)), (plan.heart as Vector3) + Vector3(sin(a) * r, dice.randf_range(1.0, 5.4), cos(a) * r)),
					Color(AGAIN + 0.35 * dice.randf(), dice.randf(), 0, 0)])
		if _many(_sliver(), LIGHT, {"mode": 2, "life": 1.5}, 5, rows):
			_late.append(get_child(-1))
	for node in _late:
		node.visible = false


static var _small := {}


static func _quad() -> Mesh:
	if not _small.has("quad"):
		var q := PlaneMesh.new()
		q.size = Vector2(2, 2)
		_small["quad"] = q
	return _small["quad"]


## A splinter of glass: a flat diamond.
static func _sliver() -> Mesh:
	if not _small.has("sliver"):
		var g := Glass.Glazier.new()
		for p: Vector3 in [Vector3(0, 1, 0), Vector3(0.7, 0.1, 0), Vector3(0, -1, 0), Vector3(-0.6, -0.2, 0)]:
			g._pt(p, Vector3.BACK, Color.WHITE, Vector2.ZERO, 0.0, Vector3.ZERO, 1.0)
		g.idx.append_array([0, 1, 2, 0, 2, 3])
		_small["sliver"] = g.mesh()
	return _small["sliver"]


func foe(i: int, feet: Vector3, height: float, half: float) -> void:
	if i < FOES:
		_feet[i] = Vector4(feet.x, feet.y, feet.z, half)
		_stand[i] = Vector4(height, _stand[i].y, 0.0, 0.0)


func fell(i: int) -> void:
	if i < FOES and _stand[i].y < 0.0:
		_stand[i] = Vector4(_stand[i].x, clock, 0.0, 0.0)


# ---------------------------------------------------------------------------
# The clock
# ---------------------------------------------------------------------------

static func _ease(t: float) -> float:
	return smoothstep(0.0, 1.0, t)


## Radians the river's head has come round.
static func head_at(t: float) -> float:
	return -1.1 + 6.4 * _ease((t - RIVER) / 1.5) + 0.75 * maxf(t - RIVER - 1.1, 0.0)


## Once it has parted, what is left of the river closes into a ring round them all, and draws in.
static func lag_at(t: float) -> float:
	return lerpf(4.4, 6.1, _ease((t - PART) / 0.9))


static func drawn_at(t: float) -> float:
	return 0.2 * _ease((t - PART) / 1.0)


## How brightly everything glows: a common pulse, three times, each stronger; then the click.
static func glow_at(t: float) -> float:
	var g := 0.22 + 0.7 * smoothstep(0.35, 0.6, t) * (1.0 - smoothstep(0.7, 1.3, t))
	g = maxf(g, 0.45 * smoothstep(0.9, 1.3, t))
	for i in PULSES.size():
		var d: float = t - float(PULSES[i])
		if d > -0.12:
			var up := smoothstep(-0.12, 0.03, d)
			g = maxf(g, (0.6 + 0.28 * i) * up * (1.0 - 0.7 * smoothstep(0.05, 0.36, d)) + 0.1 * i)
	return maxf(g, lerpf(0.5, 1.25, smoothstep(CLICK, SHATTER, t))) if t > CLICK else g


## Every wing wide and still: for a moment on each pulse, for good from the click.
static func hush_at(t: float) -> float:
	var h := smoothstep(CLICK - 0.02, CLICK + 0.06, t)
	for at: float in PULSES:
		h = maxf(h, smoothstep(at - 0.14, at, t) * (1.0 - smoothstep(at + 0.06, at + 0.3, t)))
	return h


## The great wings: folded shut, thrown open, one slow beat that lets the panes go.
static func wings_at(t: float) -> float:
	var a := lerpf(1.42, -0.06, _ease((t - UNFOLD) / 0.45))
	a += 0.2 * _ease((t - 0.42) / 0.2)
	a += 0.42 * _ease((t - 0.6) / 0.3) - 0.62 * _ease((t - 0.92) / 0.32) + 0.24 * _ease((t - 1.3) / 0.6)
	a += 0.07 * sin(t * 2.1) * smoothstep(1.4, 2.2, t)
	return lerpf(a, 0.04, smoothstep(CLICK, CLICK + 0.1, t))


func play(t: float, wings: Transform3D) -> void:
	clock = t
	_here = wings
	var glow := glow_at(t)
	var head := head_at(t)
	var broken := t - SHATTER if t >= SHATTER else -1.0
	var shed := 1.32 * clampf((head + 0.9) / 4.4, 0.0, 1.0)
	# At the click the light runs back into the empty panes.
	shed *= 1.0 - smoothstep(CLICK, CLICK + 0.14, t)
	var gleam := -1.0
	for at: float in [0.5, CLICK - 0.02]:
		if t > at and t < at + 0.5:
			gleam = (t - at) / 0.4 * 1.4
	var up := wings_at(t)
	for node in _wing_nodes:
		node.visible = t < SHATTER + AGAIN + 0.95 and (node.material_override != _ground or t < SHATTER + 0.02)
		node.transform = wings if t < SHATTER else node.transform
	for mat: ShaderMaterial in [_wings, _ground]:
		if mat == null:
			continue
		mat.set_shader_parameter("raised", Vector2(up, up * 0.8 - 0.05))
		mat.set_shader_parameter("grown", 1.5 * _ease((t - UNFOLD) / 0.42))
		mat.set_shader_parameter("poured", 1.5 * _ease((t - 0.16) / 0.45))
		mat.set_shader_parameter("shed", shed)
		mat.set_shader_parameter("glow", glow)
		mat.set_shader_parameter("gleam", gleam)
	if _wings:
		_wings.set_shader_parameter("broken", broken)
		# Emptied, they stand back so that the foes are seen through them.
		_wings.set_shader_parameter("fade", 1.0 - 0.55 * smoothstep(1.7, 2.3, t) * (1.0 - smoothstep(CLICK, CLICK + 0.12, t)))
	var flying := t > RIVER and t < SHATTER + AGAIN
	for node in _swarm_nodes:
		node.visible = flying
	if flying:
		var hush := hush_at(t)
		for mat in _swarms:
			mat.set_shader_parameter("age", t)
			mat.set_shader_parameter("head", head)
			mat.set_shader_parameter("lag", lag_at(t))
			mat.set_shader_parameter("drawn", drawn_at(t))
			mat.set_shader_parameter("feet", _feet)
			mat.set_shader_parameter("stand", _stand)
			mat.set_shader_parameter("glow", glow)
			mat.set_shader_parameter("hush", hush)
			mat.set_shader_parameter("broken", broken)
	if _band:
		_band.visible = t > RIVER and t < SHATTER + 0.1
		var mat := _band.material_override as ShaderMaterial
		mat.set_shader_parameter("age", t)
		mat.set_shader_parameter("head", head)
		mat.set_shader_parameter("lag", lag_at(t))
		mat.set_shader_parameter("drawn", drawn_at(t))
		mat.set_shader_parameter("gain", (1.0 - 0.55 * smoothstep(PART + 0.5, PART + 1.2, t)) * (1.0 - smoothstep(SHATTER - 0.05, SHATTER + 0.1, t)))
	if broken >= 0.0:
		if _late.size() > 0 and not _late[0].visible:
			_set_burst()
		for node in _late:
			node.visible = true
			(node.material_override as ShaderMaterial).set_shader_parameter("since", broken)


## The flowers and rings, where the foes stand at the shatter; the last two are the great ones.
func _set_burst() -> void:
	var n := mini(int(plan.get("foes", 0)), FOES)
	var heart: Vector3 = plan.heart
	var wide := float(plan.round)
	for k in mini(2, _late.size()):
		var multi := (_late[k] as MultiMeshInstance3D).multimesh
		var great := multi.instance_count - 2
		for i in great:
			var f := _feet[i] if n > 0 else Vector4(heart.x, heart.y, heart.z, 0.8)
			# None for the fallen: their butterflies flew back to the river.
			var alive := 1.0 if _stand[i].y < 0.0 else 0.001
			var tall := _stand[i].x
			var at := Vector3(f.x, f.y, f.z)
			if k == 0:
				multi.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3.ONE * (1.25 + 0.34 * tall + 0.5 * f.w) * alive), at + Vector3.UP * tall * 0.42))
			else:
				multi.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (1.5 + f.w) * alive), at + Vector3.UP * (0.07 + 0.004 * i)))
		for i in 2:
			var size := (wide * 0.5 + 2.4 - 1.1 * i) if k == 0 else (wide + 4.2 - 2.4 * i)
			multi.set_instance_transform(great + i, Transform3D(Basis(Vector3.UP, 0.5 + 1.1 * i).scaled(Vector3.ONE * size), heart + Vector3.UP * (0.5 + 1.0 * i if k == 0 else 0.13 + 0.02 * i)))
			multi.set_instance_custom_data(great + i, Color(AGAIN + 0.07 * i, 0.6 + 0.2 * i, 0, 0))


## The cast is over or cut short: what is left fades and frees itself.
func leave() -> void:
	if _leaving < 0.0:
		_leaving = 0.0
		set_process(true)


func _ready() -> void:
	set_process(false)


func _process(delta: float) -> void:
	_leaving += delta
	var left := 1.0 - _leaving / LEAVE
	if left <= 0.0:
		queue_free()
		return
	for node in get_children():
		if node is GeometryInstance3D:
			((node as GeometryInstance3D).material_override as ShaderMaterial).set_shader_parameter("fade", left)
