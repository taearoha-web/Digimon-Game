extends Node3D
## The harp of สายพิณตัดฟ้า (chatur_gandharva.gd): two colossal swan harps of gold rise at the
## two sides of the field and nine strings are strung from one to the other, so that the field
## itself is the instrument. A kit, never a skill's own script (its name starts with "_").
##
## A plucked string is pulled through a body, flares, swings as a spindle of light and lets fly
## a crescent of sound as long as the field; at the end all nine are drawn back into the bard's
## hand and let go together, two walls of nine lines that sweep the field both ways, and the
## strings break one by one into ribbons and petals.
##
## The sculpture is built here in code once and kept (warm); the shaders lay the strings, the
## blades and the walls between the pegs from one clock ("now"), so a frame of it costs a few
## uniforms. Five draws: the frames, the strings, the blades with the walls, the small light
## (one MultiMesh), the dusk on the ground (not for an AI's cast).
##
##   var harp := SkyHarp.stand(field, at, yaw, true)     # under the ground
##   harp.rouse(caster, id, seconds)                     # the wind-up: it keeps its own clock
##   SkyHarp.claim(caster, at)                           # the release takes the roused one over
##   harp.string_up(spots)                               # ... strung through where the foes stand
##   harp.play(clock)                                    # seconds after the release
##   harp.pull(k, point); harp.cut(points, k, girths)    # a pluck's aim; the struck bodies
##   harp.let_go()                                       # the cast ended early
##
## Cosmetic only. All it adds is under this node, a child of the field.

const Dragon := preload("res://combat/ascend_ult/_sky_dragon.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const FRAME := preload("res://shaders/chatur_harp_frame.gdshader")
const STRING := preload("res://shaders/chatur_harp_strings.gdshader")
const BLADE := preload("res://shaders/chatur_harp_blades.gdshader")
const BITS := preload("res://shaders/chatur_harp_bits.gdshader")

## The nine strings, low to high, and the tuning string of the wind-up (TUNER).
const COUNT := 9
const TUNER := 9
const HUES := [Color("ff5c86"), Color("ff8a5c"), Color("ffc23c"), Color("a6e04a"), Color("45dc9c"), Color("45c8ff"), Color("7a98ff"), Color("b57cff"), Color("ff78dc"), Color("ffd766")]
## The melody: which string is plucked, when, and whether it lies low, through a body
## (the others hang high, neck to neck or slantwise; their crescents dive).
const MELODY := [[3, 0.80], [2, 1.15], [0, 1.47], [1, 1.64], [4, 1.80], [5, 1.98], [6, 2.09], [7, 2.19], [8, 2.28]]
const LOW := [3, 2, 0, 4, 8]
## They are drawn back from here, held, and let go; the walls pass the middle of the field.
const DRAW_AT := 2.44
const LOOSE_AT := 2.96
## The first string breaks; one every BREAK_EVERY; the frames go; all is over.
const BREAK_AT := 3.42
const BREAK_EVERY := 0.055
const FADE_AT := 3.75
const OVER := 4.7
## The wind-up: how far the frames stand out of the ground when it ends.
const HALF_UP := 0.70
const LET_GO := 0.25
## A roused harp waits for its caster's release under this name, no longer than PATIENCE.
const WAITS := &"sky_harp"
const PATIENCE := 0.3
const GROUP := &"sky_harps"

## The frames stand this far to each side (stand fits it to the screen), a little behind the
## middle, where the camera looks.
const OUT := 10.7
const BACK := -0.4
const SHIFT := 3.2
## The body and the neck, tail to head, a bow open towards the field: how far in from the side,
## up, towards the camera, half its width, half its height.
const SPINE := [
	[3.45, 2.35, 5.55, 0.04, 0.04], [2.95, 1.6, 5.2, 0.20, 0.18], [2.05, 1.18, 4.6, 0.48, 0.42], [1.0, 1.02, 3.6, 0.80, 0.70],
	[0.28, 1.0, 2.1, 1.0, 0.88], [0.0, 1.02, 0.5, 1.04, 0.94], [0.05, 1.22, -0.9, 0.90, 0.86], [0.18, 1.85, -1.95, 0.68, 0.68],
	[0.36, 2.8, -2.5, 0.52, 0.52], [0.62, 3.8, -2.7, 0.42, 0.42], [1.05, 4.7, -2.65, 0.35, 0.35], [1.75, 5.35, -2.45, 0.31, 0.31],
	[2.6, 5.5, -2.15, 0.30, 0.30], [3.3, 5.2, -1.85, 0.31, 0.31],
]
const HULL_END := 7
const FINE := 3
## The part of the spine that carries the soundboard, and the pegs' rail from it up the neck.
const DECK := Vector2(4.0, 21.0)
const RAIL := Vector2(5.0, 33.0)

enum {HULL, GILT, PLUME, IVORY, ROSE, POOL, BOARD}

static var _meshes := {}

var clock := 0.0
var rich := true
## How far out the frames stand for this camera (_fit), and how flat it looks at the field
## (metres along the ground for each metre up).
var _out := OUT
var _slope := 0.93
## The caster's own spot, the harps' may be off it (_middle).
var _spot := Vector3.ZERO
var strung := false
var over := false
## string -> the index in string_up's spots of the body it was laid through (the low ones).
var aims := {}
## The struck bodies' marks go round in this many cards; then the petals, then the knots.
const MARKS := 192
const PETALS := 72

var _frame: ShaderMaterial
var _lines: ShaderMaterial
var _mats: Array[ShaderMaterial] = []
var _dusk: MeshInstance3D
var _bits: MultiMesh
var _next := 0
var _a := PackedVector3Array()
var _b := PackedVector3Array()
var _beats: Array[Vector4] = []
var _pulls: Array[Vector4] = []
var _flights: Array[Vector4] = []
var _heights := PackedVector2Array()
var _hand := Vector3(0.0, 1.4, 0.0)
var _wind := 0.0
var _leaving := -1.0
## The cast it was roused for, and how long it has waited for the release.
var _caster: WeakRef
var _cast: WeakRef
var _waited := 0.0


# ---------------------------------------------------------------------------
# The instrument on the field
# ---------------------------------------------------------------------------

## The harps at [param at], seen from [param yaw] (the camera's side is their front), still
## under the ground. [param p_rich]: with the dusk and the petals.
static func stand(field: Node3D, at: Vector3, yaw: float, p_rich := true) -> Node3D:
	if not is_instance_valid(field) or not field.is_inside_tree():
		return null
	var harp: Node3D = new()
	harp.name = "SkyHarp"
	harp.rich = p_rich
	field.add_child(harp)
	harp.add_to_group(GROUP)
	harp._spot = at
	at = _middle(field, at, Basis(Vector3.UP, yaw))
	harp.global_transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, 0.0, at.z))
	harp._out = _fit(field, at)
	var camera := field.get_viewport().get_camera_3d()
	if camera:
		var ahead := -camera.global_basis.z
		harp._slope = clampf(Vector2(ahead.x, ahead.z).length() / maxf(-ahead.y, 0.05), 0.6, 1.2)
	harp._build()
	return harp


## The camera may look past the caster, at its target: the harps stand round the middle of the
## picture, no more than SHIFT from the caster.
static func _middle(field: Node3D, at: Vector3, turn: Basis) -> Vector3:
	var camera := field.get_viewport().get_camera_3d()
	if camera == null:
		return at
	var ahead := -camera.global_basis.z
	if ahead.y > -0.45:
		return at
	var seen := camera.global_position + ahead * ((camera.global_position.y - at.y - 0.9) / -ahead.y)
	var off := turn.inverse() * (seen - at)
	return at + turn * Vector3(clampf(off.x, -SHIFT, SHIFT), 0.0, clampf(off.z, -SHIFT, SHIFT) * 0.6)


## The frames stand at the two sides of the screen, whatever its shape and zoom, inside the
## skill's own reach.
static func _fit(field: Node3D, at: Vector3) -> float:
	var camera := field.get_viewport().get_camera_3d()
	if camera == null or camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
		return OUT
	var view := field.get_viewport().get_visible_rect().size
	var deep := (at - camera.global_position).dot(-camera.global_basis.z)
	if deep < 2.0 or view.y < 1.0:
		return OUT
	return clampf(deep * tan(deg_to_rad(camera.fov) * 0.5) * view.x / view.y * 0.80, 7.6, 12.0)


## Its meshes, sculpted ahead of the first cast (AscendUlt.warm_class).
static func warm(slicer: SceneTree = null) -> void:
	frame_mesh()
	await FrameSlicer.pace(slicer)
	string_mesh()
	await FrameSlicer.pace(slicer)
	blade_mesh()
	await FrameSlicer.pace(slicer)


func _build() -> void:
	_a.resize(COUNT + 1)
	_b.resize(COUNT + 1)
	_heights.resize(COUNT + 1)
	for i in COUNT + 1:
		_beats.append(Vector4(99.0, 99.0, 0.5, 99.0))
		_pulls.append(Vector4(0.0, 0.0, 0.0, 0.0))
		_flights.append(Vector4(0.0, 0.0, -1.0, 99.0))
		_heights[i] = Vector2(0.5, 1.1)
	if rich and VfxBudget.can_decorate():
		_dusk = MeshInstance3D.new()
		_dusk.mesh = K.mesh("quad")
		_dusk.material_override = K.material(K.VEIL, {"mode": 0, "p1": 0.55, "gain": 1.0, "fade": 0.0, "life": 9.0, "c_core": Color("3a1650"), "c_mid": Color("331448"), "c_edge": Color("2a1040")})
		_dusk.material_override.render_priority = -3
		_dusk.position = Vector3(0.0, 0.045, -1.0)
		_dusk.rotation = K.FLAT
		_dusk.scale = Vector3(17.0, 15.5, 1.0)
		_put(_dusk, "Dusk")
	_frame = _part(frame_mesh(), FRAME, -1, "Frames")
	_lines = _part(string_mesh(), STRING, 1, "Strings")
	_part(blade_mesh(), BLADE, 2, "Blades")
	_scatter()
	# The tuning string: from the bard's hand out to both sides.
	_frame.set_shader_parameter("apart", _out - OUT)
	_a[TUNER] = _deck(-1.0, 0.3)
	_b[TUNER] = _deck(1.0, 0.3)
	_beats[TUNER] = Vector4(-99.0, -99.0, 0.5, 99.0)
	_pulls[TUNER] = Vector4(0.0, 0.0, 0.0, 2.0)
	_send()


func _put(node: GeometryInstance3D, label: String) -> void:
	node.name = label
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Its shape is only known to the shader: a box round the whole field.
	if label != "Dusk":
		node.custom_aabb = AABB(Vector3(-16, -9, -16), Vector3(32, 20, 32))
	add_child(node)
	VfxBudget.track_decoration(node)


func _part(mesh: Mesh, shader: Shader, order: int, label: String) -> ShaderMaterial:
	var mat := _material(shader, order)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	_put(node, label)
	return mat


func _material(shader: Shader, order: int) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = order
	if shader != FRAME:
		mat.set_shader_parameter("hues", _hues())
		_mats.append(mat)
	return mat


static func _hues() -> PackedVector3Array:
	var out := PackedVector3Array()
	for c: Color in HUES:
		out.append(Vector3(c.r, c.g, c.b))
	return out


## The small light: every card of the skill in one MultiMesh, unborn.
func _scatter() -> void:
	_bits = MultiMesh.new()
	_bits.transform_format = MultiMesh.TRANSFORM_3D
	_bits.use_custom_data = true
	_bits.mesh = K.mesh("quad")
	_bits.instance_count = MARKS + (PETALS if rich else 0) + COUNT * 2
	for i in _bits.instance_count:
		_bits.set_instance_transform(i, Transform3D.IDENTITY)
		_bits.set_instance_custom_data(i, Color(99.0, 0.1, 0.0, 0.0))
	var node := MultiMeshInstance3D.new()
	node.multimesh = _bits
	node.material_override = _material(BITS, 3)
	_put(node, "Bits")


func _bit(index: int, at: Vector3, size: Vector3, fly: Vector3, born: float, life: float, string: int, kind: int) -> void:
	_bits.set_instance_transform(index, Transform3D(Basis(size, fly, Vector3.BACK), at))
	_bits.set_instance_custom_data(index, Color(born, life, float(string) + 0.05 + 0.9 * K.rand(float(index) * 1.7 + at.x), float(kind)))


func _send() -> void:
	for mat in _mats:
		mat.set_shader_parameter("pegs_a", _a)
		mat.set_shader_parameter("pegs_b", _b)
		mat.set_shader_parameter("beats", _beats)
		mat.set_shader_parameter("pulls", _pulls)
		mat.set_shader_parameter("flights", _flights)
		mat.set_shader_parameter("marks", _heights)
		mat.set_shader_parameter("hand", _hand)


## The nine strings between the frames: the low ones through [param spots] (the middles of the
## bodies to cut, the field's own space), the others neck to neck and slantwise above them.
func string_up(spots: Array[Vector3]) -> void:
	strung = true
	set_process(false)
	var here: Array[Vector3] = []
	for spot in spots:
		here.append(to_local(spot))
	if here.is_empty():
		here = [Vector3(0.0, 1.1, -2.5), Vector3(-3.0, 1.1, 0.5), Vector3(3.0, 1.1, -4.0)]
	# The aimed one first, then evenly from near to far.
	var rest := range(1, here.size())
	rest.sort_custom(func(p: int, q: int) -> bool: return here[p].z > here[q].z)
	const SLANT := [0.07, -0.20, 0.24, -0.12, 0.16]
	for j in LOW.size():
		var k := 0
		if j > 0 and not rest.is_empty():
			k = rest[int(round(float(j - 1) / float(LOW.size() - 2) * float(rest.size() - 1)))]
		aims[LOW[j]] = k
		_through(LOW[j], here[k], SLANT[j])
	_hang(1, 0.20, 0.86, here)
	_hang(5, 0.90, 0.14, here)
	_hang(6, 0.80, 0.97, here)
	_hang(7, 0.97, 0.74, here)
	for i in COUNT:
		_beats[i].x = 0.24 + 0.05 * float(i)
		_beats[i].w = BREAK_AT + BREAK_EVERY * float((i * 5) % COUNT)
		_pulls[i].w = float(i % 2)
	for note: Array in MELODY:
		_beats[note[0]].y = float(note[1])
		_flights[note[0]].w = float(note[1])
	# The tuning string goes where it came from.
	_beats[TUNER].w = 0.10
	var knot := _bits.instance_count - COUNT * 2
	for i in COUNT:
		_bit(knot + i * 2, _a[i], Vector3.RIGHT * 0.52, Vector3.ZERO, _beats[i].x + (0.0 if i % 2 == 0 else 0.15), FADE_AT + 0.35, i, 3)
		_bit(knot + i * 2 + 1, _b[i], Vector3.RIGHT * 0.52, Vector3.ZERO, _beats[i].x + (0.15 if i % 2 == 0 else 0.0), FADE_AT + 0.35, i, 3)
	if rich:
		for i in PETALS:
			var s := i % COUNT
			var u := (float(i / COUNT) + K.rand(float(i))) / float(PETALS / COUNT)
			var at := _a[s].lerp(_b[s], u)
			var fly := Vector3(K.rand(float(i) + 5.0) - 0.5, 0.35 + 0.6 * K.rand(float(i) + 9.0), K.rand(float(i) + 3.0) - 0.5) * 3.4
			_bit(MARKS + i, at, Vector3.RIGHT * (0.16 + 0.12 * K.rand(float(i) + 1.0)), fly, _beats[s].w + 0.02 + 0.12 * absf(u - 0.5), 1.05, s, 2)
	_send()


## String [param i] low across the field through [param aim], slanting by [param slant]. A body
## beyond the frames is passed as near as they allow, on the same slant (its pluck reaches it).
func _through(i: int, aim: Vector3, slant: float) -> void:
	var near := _seen(_deck(1.0, 99.0))
	var far := _seen(_deck(1.0, -99.0))
	var left := _seen(aim) + slant * (-_out - aim.x)
	var right := _seen(aim) + slant * (_out - aim.x)
	var slip := maxf(far - minf(left, right), 0.0) - maxf(maxf(left, right) - near, 0.0)
	_a[i] = _deck(-1.0, left + slip)
	_b[i] = _deck(1.0, right + slip)
	_mark(i, aim)


## String [param i] from [param u] on the left frame's rail to [param w] on the right one's.
func _hang(i: int, u: float, w: float, spots: Array[Vector3]) -> void:
	_a[i] = _peg(-1.0, u)
	_b[i] = _peg(1.0, w)
	_mark(i, spots[(i * 3) % spots.size()])


## Where string [param i] is plucked and the way its crescent flies: a low one along the
## ground, to and from the camera by turns; a high one down upon [param aim].
func _mark(i: int, aim: Vector3) -> void:
	var line := _b[i] - _a[i]
	var s := clampf((aim.x - _a[i].x) / line.x, 0.12, 0.88)
	var from := _a[i] + line * s
	var ahead := Vector3(-line.z, 0.0, line.x).normalized()
	var way := ahead * 8.0
	if i in LOW:
		if LOW.find(i) % 2 == 1:
			way = -way
	else:
		var gap := aim - from
		var to := ahead * gap.dot(ahead)
		way = to + (to.normalized() if to.length() > 0.5 else ahead) * 4.5
	_beats[i].z = s
	_flights[i] = Vector4(way.x, way.y, way.z, _flights[i].w)
	_heights[i] = Vector2(s, clampf(aim.y, 0.7, 2.4))


## String [param i] is pulled through [param point] just before it is plucked: a body moves.
func pull(i: int, point: Vector3) -> void:
	var here := to_local(point)
	_mark(i, here)
	var at := _a[i].lerp(_b[i], _beats[i].z)
	var by := here - at
	if not i in LOW:
		by = Vector3(0.0, -1.0, 0.4)
	elif by.length() < 0.5:
		# It lies through the body already: drawn up and back, and let go into it.
		by = Vector3(0.0, 0.75, 0.55)
	by = by.limit_length(4.0)
	_pulls[i] = Vector4(by.x, by.y, by.z, _pulls[i].w)
	_send()


## Which strings are plucked within the next [param soon] seconds (each reported once).
func due(at: float, before: float) -> Array[int]:
	var out: Array[int] = []
	for note: Array in MELODY:
		var t := float(note[1]) - 0.17
		if t > before and t <= at:
			out.append(int(note[0]))
	return out


## The struck bodies [param points] (the field's own space), cut along string [param i]
## ([param i] < 0: by the last chord, a cross of two strings each).
func cut(points: Array, i: int, girths: Array) -> void:
	for k in points.size():
		var at := to_local(points[k])
		var wide := 1.7 + float(girths[k]) if k < girths.size() else 2.1
		if i >= 0:
			var along := (_b[i] - _a[i]).normalized()
			along = (along + Vector3(0.0, 0.32 * (K.rand(float(k) + float(i)) - 0.5) + 0.12, 0.0)).normalized()
			_mark_bit(at, along * wide, Vector3.ZERO, clock, 0.36, i, 0)
			_mark_bit(at, Vector3.RIGHT * wide * 0.8, Vector3.ZERO, clock, 0.26, i, 4)
			_mark_bit(at + Vector3(0, 0.3, 0), Vector3.RIGHT * 0.34, Vector3((K.rand(float(k) * 3.1 + clock) - 0.5) * 8.0, 6.0, 1.5), clock + 0.05, 0.55, i, 1)
		else:
			# A great cross, thrown up with the body.
			for j in 2:
				var tilt := 0.62 if j == 0 else -0.48
				_mark_bit(at, Vector3(cos(tilt), sin(tilt), 0.0) * wide * 1.55, Vector3(0, 1.6, 0), clock + 0.07 * float(j), 0.40, (k + j * 4) % COUNT, 0)
			_mark_bit(at, Vector3.RIGHT * wide * 0.85, Vector3.ZERO, clock, 0.30, (k * 2) % COUNT, 4)
			for j in 2:
				_mark_bit(at + Vector3(0, 0.4, 0), Vector3.RIGHT * 0.38, Vector3((float(j) - 0.5) * 9.0, 8.0, 0.5), clock + 0.08, 0.7, (k * 2 + j * 5) % COUNT, 1)


func _mark_bit(at: Vector3, size: Vector3, fly: Vector3, born: float, life: float, string: int, kind: int) -> void:
	_bit(_next, at, size, fly, born, life, string, kind)
	_next = (_next + 1) % MARKS


# ---------------------------------------------------------------------------
# The performance
# ---------------------------------------------------------------------------

## The wind-up of [param seconds] for [param caster]'s cast of skill [param id]: from here the
## node keeps its own clock, until claim takes it over or the cast is broken off.
func rouse(caster: Node3D, id: String, seconds: float) -> void:
	_wind = maxf(seconds, 0.1)
	_beats[TUNER] = Vector4(-_wind + 0.04, -_wind + 0.04, 0.5, 99.0)
	_send()
	if is_instance_valid(caster):
		_caster = weakref(caster)
		caster.set_meta(WAITS, weakref(self))
		var cast := caster.get_node_or_null("StarCast_" + id)
		_cast = weakref(cast) if cast else null
	_mark_bit(_hand, Vector3.RIGHT * 2.4, Vector3.ZERO, -_wind + 0.02, 0.45, TUNER, 4)
	play(-_wind)


## The harp roused for [param caster], when it stands at [param at]; null: there is none.
static func claim(caster: Node3D, at: Vector3) -> Node3D:
	if not is_instance_valid(caster) or not caster.has_meta(WAITS):
		return null
	var ref := caster.get_meta(WAITS) as WeakRef
	caster.remove_meta(WAITS)
	var harp := ref.get_ref() as Node3D if ref else null
	if harp == null or harp.is_queued_for_deletion() or harp.strung or harp._leaving >= 0.0:
		return null
	if Vector2(harp._spot.x - at.x, harp._spot.z - at.z).length() > 3.0:
		return null
	return harp


## The whole instrument at [param p_clock], seconds after the release (below 0: the wind-up).
func play(p_clock: float) -> void:
	clock = p_clock
	if clock >= OVER:
		over = true
		visible = false
		return
	var left := 1.0 if _leaving < 0.0 else clampf(1.0 - _leaving / LET_GO, 0.0, 1.0)
	# The frames: they stir, they stand half out of the ground, at the release they surge up.
	var up := 0.0
	var stirred := smoothstep(0.30, 1.0, (clock + _wind) / _wind) * HALF_UP if _wind > 0.0 else 0.0
	if clock < 0.0:
		up = stirred
	else:
		var f := clampf(clock / 0.36, 0.0, 1.0)
		up = lerpf(HALF_UP if _wind > 0.0 else 0.0, 1.0, 1.0 - pow(1.0 - f, 3.0)) + 0.035 * sin(f * PI) * f
	var loose := clock - LOOSE_AT
	var ring := exp(-maxf(clock, 0.0) * 5.0) * 0.5 if clock >= 0.0 else 0.25 * smoothstep(-_wind, 0.0, clock)
	for note: Array in MELODY:
		var t := clock - float(note[1])
		if t >= 0.0:
			ring = maxf(ring, 0.55 * exp(-t * 7.0))
	if loose >= 0.0:
		ring = maxf(ring, 1.6 * exp(-loose * 2.6))
	var drawn := smoothstep(DRAW_AT, LOOSE_AT - 0.12, clock)
	var lamp := 0.35 + 0.25 * up + 0.35 * minf(ring, 1.0) + (0.3 * drawn if loose < 0.0 else 0.0)
	var gone := smoothstep(FADE_AT, OVER - 0.1, clock)
	_frame.set_shader_parameter("now", Vector4(up, clock + 10.0, ring, maxf(gone, 1.0 - left)))
	_frame.set_shader_parameter("lamp", lamp)
	# All nine drawn into the hand, a breath held; then they whip past their rest and swing out.
	var pulled := drawn + 0.02 * sin(clock * 40.0) * drawn
	if loose >= 0.0:
		pulled = -0.34 * sin(minf(loose * 16.0, PI)) * exp(-loose * 3.0)
	var beat := Vector4(clock, pulled, loose if loose >= 0.0 else -1.0, left)
	for mat in _mats:
		mat.set_shader_parameter("now", beat)
	if is_instance_valid(_dusk):
		var dim := smoothstep(-_wind, 0.2, clock) * 0.42 + 0.2 * drawn * (1.0 - smoothstep(0.0, 0.35, loose))
		_dusk.material_override.set_shader_parameter("fade", dim * (1.0 - smoothstep(FADE_AT - 0.2, OVER - 0.2, clock)) * left)


## The hand the strings are drawn to (the bard's, the field's own space), kept between the
## frames wherever the bard has walked.
func draw_to(point: Vector3) -> void:
	_hand = to_local(point)
	_hand = Vector3(clampf(_hand.x, -_out * 0.55, _out * 0.55), clampf(_hand.y, 0.6, 3.0), clampf(_hand.z, -4.0, 5.0))
	for mat in _mats:
		mat.set_shader_parameter("hand", _hand)


## The bard's hand shows it: a burst of splinters in the colour of string [param i]
## ([param i] < 0: the last chord's).
func strum(i: int) -> void:
	if i >= 0:
		_mark_bit(_hand, Vector3.RIGHT * 0.95, Vector3.ZERO, clock, 0.24, i, 4)
	else:
		for j in 2:
			_mark_bit(_hand, Vector3.RIGHT * (2.0 + 1.6 * float(j)), Vector3.ZERO, clock + 0.03 * float(j), 0.34, 2 + j * 6, 4)




## The cast ended early: it fades at once and frees itself.
func let_go() -> void:
	if _leaving < 0.0:
		_leaving = 0.0
		set_process(true)


## Its own clock runs in the wind-up, and while it fades with nobody left to play it.
func _process(delta: float) -> void:
	if _leaving >= 0.0:
		_leaving += delta
		if _leaving >= LET_GO:
			queue_free()
			return
		play(clock + delta)
	elif _wind > 0.0 and not strung:
		play(minf(clock + delta, 0.0))
		if clock >= 0.0:
			_waited += delta
		if _waited > PATIENCE or not is_instance_valid(_caster.get_ref() if _caster else null) or (_cast and clock < 0.0 and not is_instance_valid(_cast.get_ref())):
			let_go()


# ---------------------------------------------------------------------------
# The sculpture
# ---------------------------------------------------------------------------

## A point of the instrument on [param side]: how far in, up, towards the camera.
static func _at(side: float, inward: float, up: float, near: float) -> Vector3:
	return Vector3(side * (OUT - inward), up, near + BACK)


## The spine of the right harp: {at, way, across (inward), up, size} at FINE steps a leg. Its
## frame is carried along without a twist, from the middle of the body both ways.
static func _spine() -> Dictionary:
	if not _meshes.has("spine"):
		var at := PackedVector3Array()
		var size := PackedVector2Array()
		var n := SPINE.size()
		for i in n - 1:
			var p0: Array = SPINE[maxi(i - 1, 0)]
			var p1: Array = SPINE[i]
			var p2: Array = SPINE[i + 1]
			var p3: Array = SPINE[mini(i + 2, n - 1)]
			for s in FINE:
				var f := float(s) / FINE
				var v := []
				for c in 5:
					v.append(0.5 * (2.0 * p1[c] + (p2[c] - p0[c]) * f + (2.0 * p0[c] - 5.0 * p1[c] + 4.0 * p2[c] - p3[c]) * f * f + (3.0 * p1[c] - p0[c] - 3.0 * p2[c] + p3[c]) * f * f * f))
				at.append(_at(1.0, v[0], v[1], v[2]))
				size.append(Vector2(maxf(v[3], 0.03), maxf(v[4], 0.03)))
		var last: Array = SPINE.back()
		at.append(_at(1.0, last[0], last[1], last[2]))
		size.append(Vector2(last[3], last[4]))
		var way := PackedVector3Array()
		var across := PackedVector3Array()
		var up := PackedVector3Array()
		var count := at.size()
		for i in count:
			way.append((at[mini(i + 1, count - 1)] - at[maxi(i - 1, 0)]).normalized())
		across.resize(count)
		up.resize(count)
		var mid := 5 * FINE
		var x := (Vector3.LEFT - way[mid] * way[mid].dot(Vector3.LEFT)).normalized()
		for side: int in [1, -1]:
			var here := x
			var i := mid
			while i >= 0 and i < count:
				here = (here - way[i] * here.dot(way[i])).normalized()
				across[i] = here
				up[i] = here.cross(way[i]) if here.cross(way[mid]).y > 0.0 else way[i].cross(here)
				i += side
		for i in count:
			if up[i].dot(across[i].cross(way[i])) * up[mid].dot(across[mid].cross(way[mid])) < 0.0:
				up[i] = -up[i]
		_meshes["spine"] = {"at": at, "way": way, "across": across, "up": up, "size": size}
	return _meshes["spine"]


## The point of the spine's skin at [param p] (in fine steps), [param x] half widths inwards and
## [param y] half heights up from its middle, on [param side].
static func _skin(side: float, p: float, x: float, y: float) -> Vector3:
	var bone := _spine()
	var i := clampi(int(p), 0, (bone.at as PackedVector3Array).size() - 2)
	var f := clampf(p - float(i), 0.0, 1.0)
	var c: Vector3 = (bone.at as PackedVector3Array)[i].lerp(bone.at[i + 1], f)
	var a: Vector3 = (bone.across as PackedVector3Array)[i].lerp(bone.across[i + 1], f)
	var u: Vector3 = (bone.up as PackedVector3Array)[i].lerp(bone.up[i + 1], f)
	var s: Vector2 = (bone.size as PackedVector2Array)[i].lerp(bone.size[i + 1], f)
	var out := c + a * s.x * x + u * s.y * y
	return Vector3(side * out.x, out.y, out.z)


static func _turn(side: float, v: Vector3) -> Vector3:
	return Vector3(side * v.x, v.y, v.z)


## The rail the strings are pegged to: along the soundboard's inner edge, from the tail (0) on
## to the neck (0.55) and up it to the throat (1).
static func rail(side: float, u: float) -> Vector3:
	return _skin(side, lerpf(RAIL.x, RAIL.y, clampf(u, 0.0, 1.0)), 0.86, 0.66)


## The same on this instrument, as far out as it stands.
func _peg(side: float, u: float) -> Vector3:
	return rail(side, u) + Vector3(side * (_out - OUT), 0.0, 0.0)


## The peg a string from which passes over the ground at [param z] as the camera sees it: on
## the soundboard for what stands near, up the neck for what stands far.
func _deck(side: float, z: float) -> Vector3:
	var best := _peg(side, 0.0)
	for i in 41:
		var p := _peg(side, float(i) / 40.0 * 0.93)
		if absf(_seen(p) - z) < absf(_seen(best) - z):
			best = p
	return best


## Where on the field, at the height of a body, [param p] is seen by the camera.
func _seen(p: Vector3) -> float:
	return p.z - (p.y - 1.1) * _slope


static func frame_mesh() -> ArrayMesh:
	if not _meshes.has("frame"):
		var k := Dragon.Clay.new()
		k.dice.seed = 41
		for side: float in [-1.0, 1.0]:
			_harp(k, side)
		_meshes["frame"] = k.mesh()
	return _meshes["frame"]


static func _harp(k: Object, side: float) -> void:
	var bone := _spine()
	var count: int = (bone.at as PackedVector3Array).size()
	var hull := HULL_END * FINE
	# The body (feathered), then the neck (polished).
	for piece: Array in [[0, hull, HULL, 18], [hull, count - 1, GILT, 12]]:
		var rings := []
		var turns := PackedFloat32Array()
		var run := 0.0
		for i in range(piece[0], piece[1] + 1):
			rings.append(_ring(side, float(i), piece[3], 1.0, piece[2] == HULL))
			if i > piece[0]:
				run += (bone.at[i] as Vector3).distance_to(bone.at[i - 1])
			turns.append(run)
		k.part = piece[2]
		k.opacity = 1.0
		k.loft(rings, [Vector2(0.25, 0.95)], turns)
	# Gold bands round the neck, a bead of rose light on each.
	for i: int in [hull, hull + 5, hull + 9, hull + 13]:
		k.part = GILT
		var rings := []
		for e: Array in [[-0.35, 1.0], [-0.24, 1.3], [0.24, 1.3], [0.35, 1.0]]:
			rings.append(_ring(side, float(i) + float(e[0]), 12, float(e[1]), false))
		k.loft(rings, [Vector2(0.7, 1.3)], PackedFloat32Array([0, 1, 2, 3]))
		k.part = ROSE
		k.phase = float(i) * 0.13
		k.ball(_skin(side, float(i), 0.95, 0.95), Vector3.ONE * (0.10 + 0.12 * (bone.size[i] as Vector2).x), 1.0, 8, 5)
		k.phase = 0.0
	_soundboard(k, side)
	_plumage(k, side, count)
	_head(k, side)
	# The harp's own strings: from the neck across the bow's mouth down to the tail.
	k.part = ROSE
	for i in 8:
		var u := float(i) / 7.0
		k.tube([_skin(side, lerpf(29.0, 38.0, u), 0.9, 0.0), _skin(side, lerpf(15.0, 5.0, u), 0.15, 0.72)], [0.030, 0.030], 4, 1.0)
	# The pool it rises from.
	k.part = POOL
	k.opacity = 0.89
	var c := _at(side, 1.0, 0.055, 1.3)
	var base: int = k.v.size()
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		k.pt(c + Vector3(q.x * 3.6, 0.0, q.y * 6.6), Vector3.UP, 1.0, q * 0.5 + Vector2(0.5, 0.5))
	k.tri(base, base + 1, base + 2)
	k.tri(base, base + 2, base + 3)
	k.opacity = 1.0


## A closed ring round the spine at [param p]; [param flat]: cut flat on top (the soundboard).
static func _ring(side: float, p: float, sides: int, swell: float, flat: bool) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for j in sides + 1:
		var a := TAU * float(j) / float(sides)
		var y := sin(a)
		if flat and y > 0.0:
			y = minf(y, 0.66)
		ring.append(_skin(side, p, cos(a) * swell, y * swell))
	return ring


## The soundboard: a leaf of rose light let into the gold, a lotus on it, the pegs' rail.
static func _soundboard(k: Object, side: float) -> void:
	var n := 20
	var leaf := func(t: float) -> float: return 0.60 * pow(sin(PI * clampf(t, 0.0, 1.0)), 0.55)
	k.part = BOARD
	var last := []
	for j in n + 1:
		var t := float(j) / n
		var p := lerpf(DECK.x, DECK.y, t)
		var w: float = leaf.call(t)
		var now := []
		for x: float in [-w, 0.0, w]:
			now.append(k.pt(_skin(side, p, x, 0.685), Vector3.UP, 1.0, Vector2(0.5 + x, t)))
		if j > 0:
			for h in 2:
				k.tri(last[h], last[h + 1], now[h + 1])
				k.tri(last[h], now[h + 1], now[h])
		last = now
	k.part = GILT
	for x: float in [-1.0, 1.0]:
		var rim := []
		for j in n + 1:
			var t := float(j) / n
			var w: float = leaf.call(t)
			rim.append(_skin(side, lerpf(DECK.x, DECK.y, t), x * (w + 0.03), 0.70))
		k.tube(rim, _same(0.075, n + 1), 6, 1.3)
	var heart := _skin(side, 13.5, 0.0, 0.74)
	k.part = PLUME
	for j in 10:
		var a := TAU * (float(j) + 0.5) / 10.0
		var out := Vector3(cos(a), 0.0, sin(a)) * 0.62
		k.blade([heart + out * 0.12, heart + out * 0.6 + Vector3.UP * 0.12, heart + out + Vector3.UP * 0.06], Vector3.UP, 0.17, 0.03, 0.95)
	k.part = ROSE
	k.ball(heart + Vector3.UP * 0.08, Vector3(0.22, 0.16, 0.22), 1.0, 10, 6)
	var bar := []
	for j in 25:
		bar.append(rail(side, float(j) / 24.0) + Vector3(0.0, -0.05, 0.0))
	k.part = GILT
	k.tube(bar, _same(0.085, 25), 6, 1.2)


static func _same(r: float, n: int) -> Array:
	var out := []
	for i in n:
		out.append(r)
	return out


## Flames of กนก all along its outer edge, as on the gable of a temple: small at the tail, tall
## at the shoulder, small again at the nape, leaning towards the head; a low row before them.
static func _plumage(k: Object, side: float, count: int) -> void:
	k.part = PLUME
	var bone := _spine()
	for row: Array in [[19, 2.0, 1.0, 0.42, 0.10, 0.0], [18, 1.05, 0.72, 0.26, 0.75, 0.6]]:
		var n: int = row[0]
		for i in n:
			var u := (float(i) + float(row[5])) / float(n)
			var p := lerpf(2.5, float(count) - 4.0, u)
			var j := int(p)
			var way := _turn(side, bone.way[j])
			var out := (_turn(side, -bone.across[j]) + _turn(side, bone.up[j]) * lerpf(0.75, 0.25, u)).normalized()
			var long := float(row[1]) * lerpf(0.42, 1.0, pow(sin(PI * clampf(u * 1.05 + 0.02, 0.0, 1.0)), 0.8)) * (1.0 + 0.16 * float(i % 2))
			var root := _skin(side, p, -0.62 * float(row[2]), 0.42)
			k.phase = 0.055 * float(i) + float(row[5])
			k.blade([root, root + (out + way * 0.10) * long * 0.45, root + (out * 0.86 + way * 0.62) * long * 0.82, root + (out * 0.72 + way * 1.28) * long], (_turn(side, bone.across[j]) * 0.3 + Vector3(0.0, 0.8, 0.6)).normalized(), float(row[3]) * lerpf(0.62, 1.0, sin(PI * u)), 0.07, float(row[4]) + 0.22 * float(i % 2), 0.0, 6)
	# The stern's fan.
	for i in 5:
		var u := float(i) - 2.0
		k.phase = 0.1 * float(i)
		var root := _skin(side, 2.0, 0.0, 0.0)
		var way := _turn(side, -bone.way[1])
		var up := (Vector3.UP + _turn(side, -bone.across[1]) * 0.15).normalized()
		var fan := (way * cos(u * 0.42) + up * sin(u * 0.42 + 0.55)).normalized()
		k.blade([root, root + fan * 0.7, root + fan * 1.25 + up * 0.25, root + fan * 1.45 + up * 0.85], _turn(side, bone.across[1]), 0.21, 0.06, 0.9 - 0.12 * absf(u), 0.0, 5)
	k.phase = 0.0


## The swan's head: a crest of flames, a long bill, and the tassel of light it holds.
static func _head(k: Object, side: float) -> void:
	var c := _at(side, 3.55, 5.08, -1.72)
	var ahead := (_at(side, 1.0, 0.0, 0.55) - _at(side, 0.0, 0.0, 0.0)).normalized()
	var yaw := atan2(ahead.x, ahead.z)
	k.part = GILT
	k.ball(c, Vector3(0.40, 0.40, 0.56), 1.0, 12, 8, 0.25, yaw)
	k.part = IVORY
	k.tube([c + ahead * 0.35 + Vector3(0, 0.02, 0), c + ahead * 0.8 + Vector3(0, -0.06, 0), c + ahead * 1.2 + Vector3(0, -0.32, 0), c + ahead * 1.36 + Vector3(0, -0.62, 0)], [0.27, 0.19, 0.11, 0.0], 8, 1.0)
	k.part = GILT
	k.tube([c + ahead * 0.36 + Vector3(0, -0.20, 0), c + ahead * 0.72 + Vector3(0, -0.27, 0), c + ahead * 1.0 + Vector3(0, -0.46, 0)], [0.16, 0.12, 0.0], 6, 0.6)
	var across := ahead.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		k.part = ROSE
		k.ball(c + across * s * 0.31 + ahead * 0.24 + Vector3(0, 0.12, 0), Vector3(0.10, 0.10, 0.10), 1.0, 8, 5)
	k.part = PLUME
	for i in 5:
		var u := float(i) / 4.0
		k.phase = u * 0.5
		var root := c - ahead * (0.05 + 0.35 * u) + Vector3(0, 0.30 - 0.05 * u, 0)
		var long := lerpf(1.25, 0.75, absf(u - 0.35))
		k.blade([root, root - ahead * 0.28 * long + Vector3(0, 0.55 * long, 0), root - ahead * 0.85 * long + Vector3(0, 0.80 * long, 0), root - ahead * 1.15 * long + Vector3(0, 1.25 * long, 0)], across, 0.21, 0.06, 0.95 - 0.1 * float(i), 0.0, 5)
	k.phase = 0.0
	# The tassel.
	var hang := c + ahead * 1.18 + Vector3(0, -0.45, 0)
	k.part = GILT
	k.tube([hang, hang + Vector3(0, -0.7, 0)], [0.03, 0.03], 4, 1.2)
	k.ball(hang + Vector3(0, -0.78, 0), Vector3(0.17, 0.12, 0.17), 1.2, 8, 5)
	k.part = ROSE
	k.phase = 0.6
	k.ball(hang + Vector3(0, -1.08, 0), Vector3(0.19, 0.27, 0.19), 1.0, 8, 6)
	k.phase = 0.0
	k.part = PLUME
	for i in 6:
		var a := TAU * float(i) / 6.0
		var o := Vector3(cos(a), 0.0, sin(a))
		k.blade([hang + Vector3(0, -1.25, 0) + o * 0.06, hang + Vector3(0, -1.6, 0) + o * 0.16, hang + Vector3(0, -2.15, 0) + o * 0.10], o, 0.07, 0.02, 0.9, 0.0, 3)


## Nine strings and the tuning string, each in two halves (they break in the middle), and
## their light on the ground.
static func string_mesh() -> ArrayMesh:
	if not _meshes.has("string"):
		const HALF := 26
		var v := PackedVector3Array()
		var uv := PackedVector2Array()
		var uv2 := PackedVector2Array()
		var ix := PackedInt32Array()
		for low: float in [1.0, 0.0]:
			for i in COUNT + 1:
				for h in 2:
					var base := v.size()
					for j in HALF + 1:
						var s := (float(j) / HALF + float(h)) * 0.5
						for y: float in [-1.0, 1.0]:
							v.append(Vector3(s, y, 0.0))
							uv.append(Vector2(s, y))
							uv2.append(Vector2(float(i) + 0.5 * float(h), low))
					_strip(ix, base, HALF, 2)
		_meshes["string"] = _flat_mesh(v, uv, uv2, ix)
	return _meshes["string"]


## A crescent for each string, then the two walls.
static func blade_mesh() -> ArrayMesh:
	if not _meshes.has("blade"):
		var v := PackedVector3Array()
		var uv := PackedVector2Array()
		var uv2 := PackedVector2Array()
		var ix := PackedInt32Array()
		for i: int in [20, 21, 0, 1, 2, 3, 4, 5, 6, 7, 8]:
			var long := 36
			var rows := 5 if i >= 20 else 2
			var base := v.size()
			for j in long + 1:
				for r in rows:
					var at := Vector2(float(j) / long, float(r) / float(rows - 1))
					v.append(Vector3(at.x, at.y, 0.0))
					uv.append(at)
					uv2.append(Vector2(float(i), 0.0))
			_strip(ix, base, long, rows)
		_meshes["blade"] = _flat_mesh(v, uv, uv2, ix)
	return _meshes["blade"]


static func _strip(ix: PackedInt32Array, base: int, long: int, rows: int) -> void:
	for j in long:
		for r in rows - 1:
			var a := base + j * rows + r
			var b := a + rows
			ix.append_array(PackedInt32Array([a, b, a + 1, a + 1, b, b + 1]))


static func _flat_mesh(v: PackedVector3Array, uv: PackedVector2Array, uv2: PackedVector2Array, ix: PackedInt32Array) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = ix
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out
