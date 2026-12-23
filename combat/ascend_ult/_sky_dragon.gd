extends Node3D
## The golden spirit dragon of ดาบเหินฟ้า (emperor_heavensword.gd). A kit, never a skill's own
## script (its name starts with "_").
##
## One creature, sculpted here in code once and kept: a broad head with a jaw that opens,
## lit eyes, antlers, a layered mane and long whiskers; a long tapering body under a net of
## bright scale lines; a saw of fins down the back; four clawed legs; a plume of a tail. It
## is a spirit: amber glass with bright edges, so the hero and the foes stay visible behind it.
##
## The mesh lies along +Z (0 = the nose); its vertex shader lays it on the flight's path
## behind the nose (shaders/ascend_sky_dragon.gdshaderinc), so the whole flight costs one
## uniform a frame ("now": the metres flown, the clock, the jaw, how much has turned to
## light). At most three draws: the dragon, its halo with the sparks it sheds (dropped for
## an AI's cast, at low quality and under memory pressure), its shadow on the ground.
##
##   var dragon := SkyDragon.call_up(self, view_yaw, true)   # under a node at the hero's feet
##   dragon.fly(clock)                                       # seconds after the release
##   SkyDragon.stir(art, at, view_yaw, seconds)              # the wind-up: it stirs under the soil
##
## Cosmetic only. It frees itself with its parent, and fly() hides it once it has gone.

const SPIRIT := preload("res://shaders/ascend_sky_dragon.gdshader")
const AURA := preload("res://shaders/ascend_sky_dragon_aura.gdshader")
const SHADOW := preload("res://shaders/ascend_sky_dragon_shadow.gdshader")

const MAX_PTS := 64
## The mesh, in metres behind the nose: the stiff skull, the body's end, the plume's tip.
const SKULL := 3.2
const BODY_END := 20.6
const LENGTH := 26.4
## The parts, as the shader knows them (COLOR.g, in eighths).
enum {BODY, FACE, BLADE, BONE, LIGHT}

## The flight, seen by the camera: x to its right, y up, z towards it, metres from the
## hero's feet. Out of the ground beside the hero, up behind him, down on the left, low
## across the front, round the right and up out of the picture; over, and down just behind
## the hero, so he stays in front of the head that falls with him.
const FLIGHT := [
	Vector3(2.7, -4.0, -2.4), Vector3(2.7, 0.0, -2.5), Vector3(3.1, 3.3, -2.8), Vector3(1.2, 4.7, -4.6),
	Vector3(-2.8, 4.3, -5.3), Vector3(-6.4, 3.3, -2.7), Vector3(-6.9, 2.3, 1.4), Vector3(-3.6, 1.9, 4.9),
	Vector3(1.4, 1.9, 5.5), Vector3(5.7, 2.4, 3.2), Vector3(7.1, 4.1, -1.0), Vector3(5.4, 7.4, -3.8),
	Vector3(2.8, 12.0, -4.4), Vector3(0.6, 15.6, -3.0), Vector3(0.0, 14.6, -1.4), Vector3(0.0, 10.0, -1.2),
	Vector3(0.0, 5.0, -1.1), Vector3(0.0, 0.0, -1.0), Vector3(0.0, -5.0, -1.0),
]
## Where its back turns at each: up, leaning into the bend; on the climb and the dive (no
## up left) towards the camera, so the crown, the eyes and the fins show and not the jaw.
## It rolls over at the top, out of the picture.
const BACKS := [
	Vector3(0.8, 0.0, 0.6), Vector3(0.8, 0.0, 0.6), Vector3(0.75, 0.5, 0.45), Vector3(0.1, 1.0, 0.5),
	Vector3(0.2, 1.0, 0.55), Vector3(0.5, 1.0, 0.2), Vector3(0.55, 1.0, -0.1), Vector3(0.3, 1.0, -0.45),
	Vector3(-0.1, 1.0, -0.55), Vector3(-0.45, 1.0, -0.3), Vector3(-0.1, 1.0, 0.35), Vector3(0.35, 0.45, 0.85),
	Vector3(0.3, 0.0, 1.0), Vector3(1.0, 0.3, 0.3), Vector3(0.4, 0.0, 1.0), Vector3(0.25, 0.0, 1.0),
	Vector3(0.25, 0.0, 1.0), Vector3(0.25, 0.0, 1.0), Vector3(0.25, 0.0, 1.0),
]
## [the clock, the point of FLIGHT the nose is at].
const BEATS := [[0.0, 0.9], [0.14, 2.0], [0.32, 3.4], [0.56, 5.3], [0.82, 7.8], [1.04, 9.9], [1.2, 11.4], [1.34, 13.4], [1.5, 17.0], [1.86, 21.6]]
## When it roars (the jaw wide): out of the ground, and on the dive.
const ROARS := [Vector2(0.02, 0.34), Vector2(1.3, 1.6)]
## The dive's end: from here it turns to light.
const STRIKE := 1.5
const GONE := 1.92
const SPARKS := 90

static var _meshes := {}

var nose := 0.0
var _spirit: MeshInstance3D
var _mats: Array[ShaderMaterial] = []
## The flight's keys: clock and metres, and the slope at each (a curve with no stop between).
var _t := PackedFloat32Array()
var _m := PackedFloat32Array()
var _slope := PackedFloat32Array()
## The wind-up's vein: how long it runs, its metres, its own clock.
var _stir_for := 0.0
var _stir_run := 0.0
var _stirred := 0.0


# ---------------------------------------------------------------------------
# The flight
# ---------------------------------------------------------------------------

## The dragon under [param parent] (a node at the hero's feet, not turned), its flight seen
## from [param view_yaw] (the camera's, about Y). [param rich]: with its halo and sparks.
static func call_up(parent: Node3D, view_yaw: float, rich := true) -> Node3D:
	var dragon: Node3D = new()
	dragon.name = "SkyDragon"
	parent.add_child(dragon)
	dragon._build(view_yaw, rich and VfxBudget.quality() > 0 and MemoryGuard.pressure < 2)
	dragon.fly(0.0)
	return dragon


## The wind-up: the dragon stirs under the earth, a vein of molten light that runs round
## [param at] in a closing spiral, to the spot it will burst from in [param seconds].
## Under [param parent] (freed with it), one draw.
static func stir(parent: Node3D, at: Vector3, yaw: float, seconds: float) -> Node3D:
	var vein: Node3D = new()
	vein.name = "SkyDragonStir"
	parent.add_child(vein)
	vein.top_level = true
	vein.global_transform = Transform3D(Basis.IDENTITY, at)
	vein._wake(yaw, maxf(seconds, 0.1))
	return vein


## The camera's yaw as the flight needs it (0 with no camera: tests).
static func view_yaw(from: Node3D) -> float:
	var cam := from.get_viewport().get_camera_3d() if from.is_inside_tree() else null
	if cam == null:
		return 0.0
	var back := cam.global_basis.z
	return atan2(back.x, back.z) if Vector2(back.x, back.z).length() > 0.05 else 0.0


## Its meshes, sculpted ahead of the first cast (AscendUlt.warm_class).
static func warm() -> void:
	spirit_mesh(VfxBudget.quality() > 0)
	aura_mesh()
	shadow_mesh()


func _build(yaw: float, rich: bool) -> void:
	var line := _smooth(FLIGHT, 12)
	var arc := PackedFloat32Array([0.0])
	for i in range(1, line.size()):
		arc.append(arc[i - 1] + line[i].distance_to(line[i - 1]))
	var whole := arc[arc.size() - 1]
	var step := whole / float(MAX_PTS - 1)
	var turn := Basis(Vector3.UP, yaw)
	var pts := PackedVector3Array()
	var ups := PackedVector3Array()
	var at := 0
	for i in MAX_PTS:
		var want := step * float(i)
		while at < line.size() - 2 and arc[at + 1] < want:
			at += 1
		var between := clampf((want - arc[at]) / maxf(arc[at + 1] - arc[at], 0.0001), 0.0, 1.0)
		pts.append(turn * line[at].lerp(line[at + 1], between))
		var leg := (float(at) + between) / 12.0
		var from := mini(int(leg), BACKS.size() - 2)
		ups.append(turn * (BACKS[from] as Vector3).normalized().lerp((BACKS[from + 1] as Vector3).normalized(), smoothstep(0.0, 1.0, leg - float(from))).normalized())
	var beats := BEATS.size()
	for beat in BEATS:
		var p := float(beat[1]) * 12.0
		var last := float(line.size() - 1)
		var i := mini(int(p), line.size() - 2)
		var metres := lerpf(arc[i], arc[i + 1], p - float(i)) if p <= last else whole + (p - last) / 12.0 * 5.0
		_t.append(float(beat[0]))
		_m.append(metres)
	for i in beats:
		if i == 0 or i == beats - 1:
			var j := mini(i, beats - 2)
			_slope.append((_m[j + 1] - _m[j]) / (_t[j + 1] - _t[j]))
		else:
			var a := (_m[i] - _m[i - 1]) / (_t[i] - _t[i - 1])
			var b := (_m[i + 1] - _m[i]) / (_t[i + 1] - _t[i])
			_slope.append(2.0 * a * b / (a + b))
	var path := {"pts": pts, "ups": ups, "count": MAX_PTS, "spacing": step}
	_put(shadow_mesh(), SHADOW, path, -2, "SkyDragonShadow")
	_spirit = _put(spirit_mesh(VfxBudget.quality() > 0), SPIRIT, path, 2, "SkyDragonBody")
	if rich:
		_put(aura_mesh(), AURA, path, 3, "SkyDragonAura")


func _wake(yaw: float, seconds: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	var line := PackedVector3Array()
	var goal: Vector3 = FLIGHT[1]
	var last := atan2(goal.z, goal.x)
	for i in 241:
		var f := float(i) / 240.0
		var a := last - TAU * 1.35 * (1.0 - f)
		line.append(turn * (Vector3(cos(a), 0.0, sin(a)) * lerpf(9.4, Vector2(goal.x, goal.z).length(), smoothstep(0.35, 1.0, f))))
	var whole := 0.0
	for i in 240:
		whole += line[i].distance_to(line[i + 1])
	var step := whole / float(MAX_PTS - 1)
	var pts := PackedVector3Array([line[0]])
	var ups := PackedVector3Array([Vector3.UP])
	var run := 0.0
	for i in 240:
		run += line[i].distance_to(line[i + 1])
		if run >= step * float(pts.size()) and pts.size() < MAX_PTS:
			pts.append(line[i + 1])
			ups.append(Vector3.UP)
	while pts.size() < MAX_PTS:
		pts.append(line[240])
		ups.append(Vector3.UP)
	_put(shadow_mesh(), SHADOW, {"pts": pts, "ups": ups, "count": MAX_PTS, "spacing": step, "molten": 1.0}, -1, "SkyDragonVein")
	_stir_for = seconds
	_stir_run = whole
	set_process(true)


func _ready() -> void:
	set_process(_stir_for > 0.0)


## Only the vein keeps a clock of its own.
func _process(delta: float) -> void:
	_stirred += delta
	var f := _stirred / _stir_for
	if f >= 1.08:
		queue_free()
		return
	nose = _stir_run * (0.35 * f + 0.65 * f * f)
	for mat in _mats:
		mat.set_shader_parameter("now", Vector4(nose, _stirred, 0.0, maxf(0.0, 0.6 - f * 6.0) + smoothstep(0.94, 1.08, f) * 0.6))


func _put(mesh: Mesh, shader: Shader, path: Dictionary, order: int, label: String) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = order
	for key in path:
		mat.set_shader_parameter(key, path[key])
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Its shape is only known to the shader: a box round the whole flight.
	node.custom_aabb = AABB(Vector3(-13, -6, -13), Vector3(26, 28, 26))
	add_child(node)
	VfxBudget.track_decoration(node)
	_mats.append(mat)
	return node


## Puts the dragon where it is at [param clock] (seconds after the release).
func fly(clock: float) -> void:
	visible = clock < GONE
	if not visible:
		return
	nose = _flown(clock)
	var jaw := 0.12
	for r: Vector2 in ROARS:
		jaw = maxf(jaw, smoothstep(r.x, r.x + 0.1, clock) * (1.0 - smoothstep(r.y - 0.12, r.y, clock)))
	var beat := Vector4(nose, clock, jaw, clampf((clock - STRIKE) / (GONE - STRIKE), 0.0, 1.0))
	for mat in _mats:
		mat.set_shader_parameter("now", beat)


func _flown(clock: float) -> float:
	var i := 0
	while i < _t.size() - 2 and clock >= _t[i + 1]:
		i += 1
	var span := _t[i + 1] - _t[i]
	var x := clampf((clock - _t[i]) / span, 0.0, 1.0)
	var x2 := x * x
	var x3 := x2 * x
	return _m[i] * (2.0 * x3 - 3.0 * x2 + 1.0) + _slope[i] * span * (x3 - 2.0 * x2 + x) \
			+ _m[i + 1] * (3.0 * x2 - 2.0 * x3) + _slope[i + 1] * span * (x3 - x2)


# ---------------------------------------------------------------------------
# The sculpture
# ---------------------------------------------------------------------------

## The body's half width [param s] metres behind the nose.
static func girth(s: float) -> float:
	var f := clampf((s - SKULL) / (BODY_END - SKULL), 0.0, 1.0)
	return lerpf(0.62, 0.86, smoothstep(0.0, 0.22, f)) * (1.0 - 0.74 * smoothstep(0.42, 1.0, f))


## The dragon. [param fine] false: fewer locks and rounder corners cut (low quality).
static func spirit_mesh(fine := true) -> ArrayMesh:
	var key := "spirit_%s" % fine
	if not _meshes.has(key):
		var k := Clay.new()
		k.dice.seed = 77
		_trunk(k, fine)
		_head(k, fine)
		_mane(k, fine)
		_fins(k, fine)
		for side: float in [-1.0, 1.0]:
			_leg(k, 6.4, side, true, fine)
			_leg(k, 14.0, side, false, fine)
		_plume(k, fine)
		_meshes[key] = k.mesh()
	return _meshes[key]


static func _trunk(k: Clay, fine: bool) -> void:
	k.part = BODY
	k.opacity = 0.6
	var rings := []
	var tones := []
	var turns := PackedFloat32Array()
	var sides := 14 if fine else 10
	var steps := 46 if fine else 30
	var run := 0.0
	for i in steps + 1:
		var s := lerpf(2.5, BODY_END, float(i) / steps)
		var g := girth(s)
		if i > 0:
			run += (BODY_END - 2.5) / steps / g
		var ring := PackedVector3Array()
		for j in sides + 1:
			var a := TAU * j / sides
			# A little taller than wide, flat under the belly.
			ring.append(Vector3(cos(a) * g, sin(a) * g * (1.08 if sin(a) > 0.0 else 0.92), s))
		rings.append(ring)
		tones.append(Vector2(0.45, 0.9))
		turns.append(run * 2.6)
	k.loft(rings, tones, turns)


## The skull and the open jaw, the lit eyes, the antlers, the fangs, the whiskers.
static func _head(k: Clay, fine: bool) -> void:
	k.part = FACE
	k.opacity = 0.95
	var sides := 16 if fine else 10
	# [z, half width, top, bottom]: a broad blunt muzzle, a dip, the heavy brow, the skull.
	var skull := [[0.0, 0.2, 0.2, 0.0], [0.05, 0.42, 0.42, -0.1], [0.3, 0.6, 0.54, -0.14], [0.62, 0.55, 0.42, -0.14], [1.0, 0.56, 0.4, -0.16],
			[1.35, 0.68, 0.6, -0.18], [1.75, 0.86, 0.86, -0.24], [2.2, 0.9, 0.96, -0.42], [2.75, 0.78, 0.84, -0.62], [3.2, 0.64, 0.7, -0.62]]
	var rings := []
	var tones := []
	var turns := PackedFloat32Array()
	for r: Array in skull:
		rings.append(_oval(float(r[0]), float(r[1]), float(r[2]), float(r[3]), sides))
		tones.append(Vector2(0.25, 1.0) if float(r[0]) < 1.6 else Vector2(0.2, 0.8))
		turns.append(float(r[0]))
	k.loft(rings, tones, turns, true)
	# The lower jaw hangs on its hinge.
	k.jaw = 1.0
	rings = []
	tones = []
	turns = PackedFloat32Array()
	for r: Array in [[0.24, 0.2, -0.24, -0.34], [0.36, 0.4, -0.2, -0.44], [0.8, 0.5, -0.2, -0.5], [1.4, 0.6, -0.2, -0.56], [2.0, 0.72, -0.2, -0.62], [2.4, 0.7, -0.24, -0.6]]:
		var mid := (float(r[2]) + float(r[3])) * 0.5
		var ring := PackedVector3Array()
		for j in 11:
			var a := TAU * j / 10.0
			ring.append(Vector3(cos(a) * float(r[1]), mid + sin(a) * (float(r[2]) - mid), float(r[0])))
		rings.append(ring)
		tones.append(Vector2(0.55, 0.3))
		turns.append(float(r[0]))
	k.loft(rings, tones, turns, true)
	# The mouth burns with its own light.
	k.part = LIGHT
	k.opacity = 1.0
	k.face([Vector3(-0.3, -0.18, 0.4), Vector3(0.3, -0.18, 0.4), Vector3(0.5, -0.17, 1.9), Vector3(-0.5, -0.17, 1.9)], Vector3.UP, 0.1)
	k.blade([Vector3(0, -0.12, 1.8), Vector3(0, -0.02, 1.2), Vector3(0, -0.06, 0.6), Vector3(0, 0.1, 0.1)], Vector3.UP, 0.17, 0.05, 0.3, 0.05)
	k.jaw = 0.0
	k.face([Vector3(-0.42, -0.16, 0.35), Vector3(0.42, -0.16, 0.35), Vector3(0.62, -0.26, 1.9), Vector3(-0.62, -0.26, 1.9)], Vector3.DOWN, 0.14)
	# The chin's beard.
	k.part = BLADE
	k.jaw = 1.0
	for i in 5:
		var x := (float(i) - 2.0) * 0.16
		k.phase = float(i) * 0.8
		k.blade([Vector3(x, -0.4, 0.42 + absf(x) * 0.5), Vector3(x * 1.7, -0.78, 0.4 + absf(x)), Vector3(x * 2.8, -1.2, 0.75 + absf(x)), Vector3(x * 2.6, -1.75 + absf(x) * 1.6, 0.6 + absf(x))], Vector3(0, 0.1, 1), 0.125, 0.05, 0.8, 0.2, 4)
	k.phase = 0.0
	k.jaw = 0.0
	for side: float in [-1.0, 1.0]:
		# Flared nostrils, a slit of dark in each.
		k.part = FACE
		k.ball(Vector3(side * 0.34, 0.38, 0.3), Vector3(0.24, 0.2, 0.36), 1.0, 8, 5)
		k.part = LIGHT
		k.ball(Vector3(side * 0.44, 0.38, 0.08), Vector3(0.09, 0.07, 0.14), 0.0, 6, 4, 0.0, side * 0.5)
		# The eye under its slanted brow: a dark socket, a lit almond, a slit.
		k.ball(Vector3(side * 0.64, 0.545, 1.34), Vector3(0.18, 0.19, 0.385), 0.03, 9, 6, 0.45, side * -0.25)
		k.ball(Vector3(side * 0.69, 0.57, 1.33), Vector3(0.175, 0.165, 0.34), 1.0, 9, 6, 0.45, side * -0.25)
		k.ball(Vector3(side * 0.81, 0.58, 1.24), Vector3(0.07, 0.14, 0.06), 0.0, 5, 4)
		k.part = FACE
		k.tube([Vector3(side * 0.12, 0.5, 0.74), Vector3(side * 0.46, 0.7, 1.0), Vector3(side * 0.8, 0.9, 1.44), Vector3(side * 1.08, 1.22, 2.05)], [0.04, 0.14, 0.16, 0.0], 6, 1.0)
		# Lines of light: the brow's edge, the ridge of the nose, the lip, the cheek.
		k.part = LIGHT
		k.tube([Vector3(side * 0.18, 0.62, 0.76), Vector3(side * 0.5, 0.83, 1.0), Vector3(side * 0.84, 1.05, 1.46), Vector3(side * 1.1, 1.32, 2.0)], [0.0, 0.035, 0.035, 0.0], 4, 0.6)
		k.tube([Vector3(side * 0.12, 0.57, 0.12), Vector3(side * 0.13, 0.54, 0.5), Vector3(side * 0.1, 0.44, 0.85), Vector3(side * 0.22, 0.72, 1.4), Vector3(side * 0.3, 0.93, 1.9)], [0.0, 0.03, 0.03, 0.03, 0.0], 4, 0.35)
		k.tube([Vector3(side * 0.34, 0.08, 0.04), Vector3(side * 0.61, 0.02, 0.36), Vector3(side * 0.6, -0.04, 0.9), Vector3(side * 0.76, 0.04, 1.5), Vector3(side * 0.95, 0.3, 2.1)], [0.02, 0.04, 0.04, 0.045, 0.0], 4, 0.45)
		k.tube([Vector3(side * 0.5, 0.36, 0.5), Vector3(side * 0.62, 0.22, 0.8), Vector3(side * 0.8, 0.26, 1.3), Vector3(side * 0.93, 0.5, 1.8)], [0.0, 0.035, 0.035, 0.0], 4, 0.3)
		# Fangs and teeth.
		k.part = BONE
		k.spike(Vector3(side * 0.42, 0.0, 0.34), Vector3(side * 0.44, -0.5, 0.26), 0.1, 5, 0.9)
		for i in 4:
			k.spike(Vector3(side * (0.5 + 0.03 * i), -0.06, 0.66 + 0.27 * i), Vector3(side * (0.51 + 0.03 * i), -0.27, 0.64 + 0.27 * i), 0.07, 4, 0.9)
		k.jaw = 1.0
		k.spike(Vector3(side * 0.3, -0.28, 0.5), Vector3(side * 0.33, 0.1, 0.4), 0.085, 5, 0.9)
		for i in 3:
			k.spike(Vector3(side * (0.42 + 0.04 * i), -0.26, 0.86 + 0.28 * i), Vector3(side * (0.43 + 0.04 * i), -0.06, 0.84 + 0.28 * i), 0.06, 4, 0.9)
		k.jaw = 0.0
		# Antlers: a beam swept back and up, three tines.
		k.tube([Vector3(side * 0.42, 0.8, 1.9), Vector3(side * 0.72, 1.3, 2.35), Vector3(side * 1.0, 1.7, 3.05), Vector3(side * 1.08, 2.1, 3.9), Vector3(side * 0.9, 2.62, 4.6)], [0.17, 0.15, 0.12, 0.08, 0.0], 6, 0.75)
		k.tube([Vector3(side * 0.74, 1.32, 2.4), Vector3(side * 0.92, 1.76, 2.3), Vector3(side * 1.0, 2.18, 2.5)], [0.11, 0.08, 0.0], 5, 0.8)
		k.tube([Vector3(side * 1.0, 1.7, 3.05), Vector3(side * 1.36, 2.02, 3.3), Vector3(side * 1.5, 2.42, 3.75)], [0.1, 0.07, 0.0], 5, 0.8)
		if fine:
			k.tube([Vector3(side * 1.07, 2.0, 3.7), Vector3(side * 1.3, 2.36, 4.1)], [0.07, 0.0], 5, 0.8)
		# Ears, and three spines on the cheek.
		k.part = BLADE
		k.blade([Vector3(side * 0.78, 0.6, 2.0), Vector3(side * 1.3, 0.92, 2.2), Vector3(side * 1.85, 1.0, 2.75)], Vector3(0, 0.8, -0.6), 0.27, 0.06, 1.0, 0.05)
		for i in 3:
			var u := float(i)
			k.blade([Vector3(side * 0.78, 0.18 - 0.28 * u, 1.95), Vector3(side * (1.2 - 0.1 * u), 0.14 - 0.42 * u, 2.3), Vector3(side * (1.62 - 0.18 * u), 0.2 - 0.62 * u, 2.95)], Vector3(side * 0.5, 0.2, -0.8), 0.2, 0.05, 0.95, 0.05)
		# Whiskers: long, thrown out sideways, trailing back past the neck.
		k.part = LIGHT
		k.phase = side
		var way := []
		var thin := []
		var n := 13 if fine else 8
		for i in n + 1:
			var u := float(i) / n
			way.append(Vector3(side * (0.5 + 2.5 * sin(u * 2.3) + 0.3 * u), 0.2 + 0.75 * sin(u * 3.6) - 0.5 * u, 0.16 - 1.1 * sin(u * PI) * (1.0 - u) + 6.4 * pow(u, 1.5)))
			thin.append(lerpf(0.062, 0.018, u))
		k.tube(way, thin, 4, 0.62, 0.5)
		k.phase = 0.0


## The mane: three layers of flame-shaped locks swept back off the skull, a crest between
## the antlers, and brows of fire.
static func _mane(k: Clay, fine: bool) -> void:
	k.part = BLADE
	k.opacity = 1.0
	# [locks, where they root, how far out, their length, their width, tone]
	var layers := [[16, 3.0, 1.5, 4.1, 0.28, 0.12], [14, 2.65, 1.5, 3.2, 0.26, 0.42], [11, 2.2, 1.25, 2.1, 0.23, 0.8]]
	for l in layers.size():
		var row: Array = layers[l]
		var count := int(row[0]) if fine else int(row[0]) * 3 / 5
		for i in count:
			# All the way round but for the throat.
			var a := lerpf(-0.95, PI + 0.95, (float(i) + 0.5 * float(l % 2)) / float(count - 1 + (l % 2)))
			var out := Vector3(cos(a), sin(a), 0.0)
			var long := float(row[3]) * k.dice.randf_range(0.78, 1.2)
			var far := float(row[2]) * k.dice.randf_range(0.82, 1.2)
			var z := float(row[1])
			var swirl := Vector3(-out.y, out.x, 0.0) * k.dice.randf_range(0.15, 0.5) * (1.0 if i % 2 == 0 else -1.0)
			k.phase = k.dice.randf() * TAU
			k.blade([out * 0.5 + Vector3(0, 0.12, z - 0.2), out * far * 0.8 + Vector3(0, 0.12, z + long * 0.14),
					out * far * 1.08 + swirl * 0.7 + Vector3(0, 0.12, z + long * 0.44), out * far * 0.98 + swirl * 0.7 + Vector3(0, 0.2, z + long * 0.72),
					out * far * 1.34 - swirl * 0.5 + Vector3(0, 0.36, z + long)],
					(out + Vector3(0, 0, -0.45)).normalized(), float(row[4]), 0.07, float(row[5]), 0.36, 6 if fine else 4)
	for i in 5:
		var x := (float(i) - 2.0) * 0.2
		k.phase = float(i)
		k.blade([Vector3(x, 0.78, 1.75), Vector3(x * 1.4, 1.35, 1.95), Vector3(x * 1.7, 1.85, 2.5), Vector3(x * 1.9, 2.35 - absf(x), 2.75)], Vector3(0, 0.45, -0.9), 0.2, 0.06, 1.0, 0.16, 5 if fine else 3)
	for side: float in [-1.0, 1.0]:
		for i in 2:
			k.phase = float(i) + side
			k.blade([Vector3(side * 0.82, 0.88, 1.5 + 0.2 * i), Vector3(side * (1.2 + 0.1 * i), 1.22 - 0.2 * i, 1.7 + 0.2 * i), Vector3(side * 1.5, 1.5 - 0.35 * i, 2.35 + 0.2 * i)], Vector3(-side * 0.4, 0.8, -0.4), 0.17, 0.05, 1.0, 0.12)
	k.phase = 0.0


## A saw of swept-back fins from the neck to the plume.
static func _fins(k: Clay, fine: bool) -> void:
	k.part = BLADE
	k.opacity = 1.0
	var count := 32 if fine else 20
	for i in count:
		var f := float(i) / float(count - 1)
		var s := lerpf(4.2, BODY_END - 0.5, f)
		var g := girth(s)
		var tall := g * lerpf(1.15, 0.95, f) * (1.0 + 0.16 * float(i % 2))
		k.phase = s * 0.6
		k.blade([Vector3(0, g * 0.9, s - 0.2), Vector3(0, g * 1.05 + tall * 0.55, s + g * 0.42), Vector3(0, g * 1.05 + tall, s + g * 1.35)], Vector3.RIGHT, g * 0.36, g * 0.09, 0.45 + 0.35 * float(i % 2), 0.05, 2)
	k.phase = 0.0


## One leg: hip, knee, wrist, a paw with four claws, flames at the elbow. It swims with the body.
static func _leg(k: Clay, s: float, side: float, fore: bool, fine: bool) -> void:
	var from := k.v.size()
	var g := girth(s)
	k.phase = (0.0 if fore else 2.2) + (0.0 if side > 0.0 else 2.6)
	var hip := Vector3(side * g * 0.62, -g * 0.25, s)
	var knee := hip + (Vector3(side * 0.72, -0.34, 0.72) if fore else Vector3(side * 0.7, -0.3, -0.62))
	var wrist := knee + (Vector3(side * 0.42, -0.72, -0.66) if fore else Vector3(side * 0.3, -0.62, 0.86))
	var paw := wrist + (Vector3(side * 0.1, -0.22, -0.3) if fore else Vector3(side * 0.1, -0.3, -0.05))
	k.part = FACE
	k.opacity = 0.8
	var big := 1.0 if fore else 1.08
	k.tube([hip - Vector3(side * 0.3, 0, 0), hip.lerp(knee, 0.12), hip.lerp(knee, 0.55) + Vector3(0, 0.07, 0), knee, knee.lerp(wrist, 0.45), wrist, paw], [0.1, 0.42 * big, 0.4 * big, 0.27 * big, 0.26, 0.18, 0.21], 9 if fine else 6, 0.75)
	k.opacity = 0.95
	k.ball(paw, Vector3(0.27, 0.17, 0.27), 0.9, 7, 4)
	for i in 4:
		var turn := [-0.62, 0.0, 0.62, PI][i] as float
		var ahead := Vector3(sin(turn) + side * 0.12, -0.12, -cos(turn)).normalized()
		var tip := paw + ahead * (0.52 if i < 3 else 0.36)
		k.part = FACE
		k.tube([paw, paw.lerp(tip, 0.6) + Vector3(0, 0.09, 0), tip], [0.13, 0.12, 0.09], 5, 0.9)
		k.part = BONE
		k.spike(tip, tip + ahead * 0.3 + Vector3(0, -0.24, 0), 0.1, 5, 1.0)
	k.part = BLADE
	k.opacity = 1.0
	for i in 3:
		var u := float(i)
		k.blade([knee + Vector3(0, 0.04 - 0.16 * u, 0.02), knee + Vector3(side * (0.3 + 0.08 * u), 0.16 - 0.24 * u, 0.5), knee + Vector3(side * (0.34 + 0.12 * u), 0.42 - 0.34 * u, 1.15 - 0.12 * u)], Vector3(side, 0.35, 0), 0.17, 0.05, 0.8 - 0.2 * u, 0.12, 3)
	for i in range(from, k.v.size()):
		k.move[i * 4 + 2] = 0.34 * clampf((k.v[i] - hip).length() / 1.6, 0.0, 1.0) * (1.0 if fore else -1.0)
	k.phase = 0.0


## The tail: long locks that open like a brush and close to flame tips.
static func _plume(k: Clay, fine: bool) -> void:
	k.part = BLADE
	k.opacity = 1.0
	var count := 24 if fine else 15
	for i in count:
		var ring := i % 3
		var a := TAU * float(i) / float(count) * 3.0 + float(ring) * 0.7
		var out := Vector3(cos(a) * 0.7, sin(a), 0.0)
		var long: float = [5.6, 4.3, 3.0][ring] * k.dice.randf_range(0.86, 1.06)
		var wide: float = [0.55, 0.85, 1.0][ring] * k.dice.randf_range(0.85, 1.15)
		var z := BODY_END - [0.0, 0.6, 1.3][ring] as float
		var curl := Vector3(k.dice.randf_range(-0.3, 0.3), k.dice.randf_range(-0.3, 0.5), 0.0)
		k.phase = k.dice.randf() * 2.0
		k.blade([out * 0.12 + Vector3(0, 0, z - 0.4), out * wide * 0.6 + Vector3(0, 0, z + long * 0.18), out * wide + curl * 0.3 + Vector3(0, 0, z + long * 0.45),
				out * wide * 0.72 + curl * 0.9 + Vector3(0, 0, z + long * 0.75), out * wide * 1.05 + curl * 2.0 + Vector3(0, 0, z + long)],
				(out + Vector3(0, 0, -0.2)).normalized(), 0.26, 0.06, [0.15, 0.45, 0.8][ring], 0.55, 6 if fine else 4)
	k.phase = 0.0


## The halo: a sleeve round the whole silhouette (the mane and the plume swell it), and the
## sparks shed along the flight.
static func aura_mesh() -> ArrayMesh:
	if _meshes.has("aura"):
		return _meshes.aura
	var k := Clay.new()
	k.dice.seed = 12
	k.opacity = 1.0
	var rings := []
	var tones := []
	var turns := PackedFloat32Array()
	# [s, half width, up from the spine, half height]
	var hull := [[-0.75, 0.0, 0.1, 0.0], [-0.62, 0.45, 0.1, 0.4], [-0.2, 0.85, 0.08, 0.75], [0.5, 1.1, 0.1, 0.95], [1.4, 1.4, 0.15, 1.2], [2.4, 1.95, 0.35, 1.6], [3.4, 2.2, 0.45, 1.8], [4.6, 2.1, 0.45, 1.75], [5.8, 1.7, 0.3, 1.55]]
	for i in 12:
		var s := lerpf(7.2, BODY_END - 0.8, float(i) / 11.0)
		hull.append([s, girth(s) + 0.42, girth(s) * 0.25, girth(s) * 1.25 + 0.45])
	hull.append_array([[BODY_END + 0.8, 1.0, 0.0, 1.15], [BODY_END + 2.0, 1.15, 0.05, 1.4], [BODY_END + 3.4, 0.95, 0.1, 1.15], [BODY_END + 4.5, 0.5, 0.15, 0.6], [BODY_END + 5.2, 0.0, 0.2, 0.0]])
	for h: Array in hull:
		var ring := PackedVector3Array()
		for j in 15:
			var a := TAU * j / 14.0
			ring.append(Vector3(cos(a) * float(h[1]), float(h[2]) + sin(a) * float(h[3]), float(h[0])))
		rings.append(ring)
		tones.append(Vector2.ONE)
		turns.append(float(h[0]))
	k.loft(rings, tones, turns)
	for i in k.v.size():
		k.uv2.append(Vector2.ZERO)
	for i in SPARKS:
		var a := k.dice.randf() * TAU
		var r := k.dice.randf_range(0.4, 1.7)
		var spot := Vector3(cos(a) * r, sin(a) * r, lerpf(5.0, 78.0, float(i) / SPARKS) + k.dice.randf())
		var life := k.dice.randf_range(0.5, 1.0)
		var big := k.dice.randf_range(0.06, 0.17)
		var base := k.v.size()
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			k.pt(spot, Vector3.UP, 1.0, c)
			k.uv2.append(Vector2(life, big))
		# Wound as the halo's far side (the shader draws back faces only).
		k.solid.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	_meshes["aura"] = k.mesh()
	return _meshes.aura


static func shadow_mesh() -> ArrayMesh:
	if _meshes.has("shadow"):
		return _meshes.shadow
	var k := Clay.new()
	var steps := 34
	for i in steps + 1:
		var f := float(i) / steps
		var s := lerpf(0.0, LENGTH, f)
		var w := (1.7 if s < 5.5 and s > 1.0 else 1.1) if s < 6.0 else girth(minf(s, BODY_END)) * 1.5 + (0.5 if s > BODY_END else 0.0)
		for x: float in [-1.0, 1.0]:
			k.pt(Vector3(x * w, 0, s), Vector3.UP, 1.0, Vector2(x * 0.5 + 0.5, f))
		if i > 0:
			var b := i * 2
			k.solid.append_array([b - 2, b - 1, b + 1, b - 2, b + 1, b])
	_meshes["shadow"] = k.mesh()
	return _meshes.shadow


static func _oval(z: float, w: float, top: float, bottom: float, sides: int) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for j in sides + 1:
		var a := TAU * j / sides
		var c := cos(a)
		var s := sin(a)
		ring.append(Vector3(signf(c) * pow(absf(c), 0.8) * w, pow(absf(s), 0.85) * (top if s >= 0.0 else bottom), z))
	return ring


## A dense Catmull-Rom line through [param points].
static func _smooth(points: Array, steps: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var last := points.size() - 1
	for i in last:
		var p0: Vector3 = points[maxi(i - 1, 0)]
		var p1: Vector3 = points[i]
		var p2: Vector3 = points[i + 1]
		var p3: Vector3 = points[mini(i + 2, last)]
		for j in steps:
			var f := float(j) / steps
			out.append(0.5 * ((2.0 * p1) + (p2 - p0) * f + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * f * f + (3.0 * p1 - p0 - 3.0 * p2 + p3) * f * f * f))
	out.append(points[last])
	return out


## The sculptor: gathers vertices; glassy triangles are drawn after the solid ones.
class Clay:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	## CUSTOM0: sway, phase, swim, jaw (see lay() in the shader).
	var move := PackedFloat32Array()
	var solid := PackedInt32Array()
	var glass := PackedInt32Array()
	var part := 0
	var opacity := 1.0
	var phase := 0.0
	var jaw := 0.0
	var dice := RandomNumberGenerator.new()

	func pt(pos: Vector3, nor: Vector3, tone: float, tex: Vector2, sway := 0.0) -> int:
		v.append(pos)
		n.append(nor)
		c.append(Color(tone, float(part) / 8.0, 0.0, opacity))
		uv.append(tex)
		move.append(sway)
		move.append(phase)
		move.append(0.0)
		move.append(jaw)
		return v.size() - 1

	## A triangle, wound to face the way its corners' normals do.
	func tri(a: int, b: int, d: int) -> void:
		var face_dir := (v[b] - v[a]).cross(v[d] - v[a])
		if face_dir.length_squared() < 0.0000001:
			return
		# Godot's front faces are wound clockwise.
		if face_dir.dot(n[a] + n[b] + n[d]) > 0.0:
			var swap := b
			b = d
			d = swap
		if opacity > 0.9:
			solid.append(a); solid.append(b); solid.append(d)
		else:
			glass.append(a); glass.append(b); glass.append(d)

	## A skin over rings of points (each closed: its last point repeats the first).
	## tones[i]: (underside, top); turns[i]: UV.x of the ring; UV.y goes round it.
	func loft(rings: Array, tones: Array, turns: PackedFloat32Array, cap := false, sways := []) -> void:
		var base := v.size()
		var sides: int = (rings[0] as PackedVector3Array).size() - 1
		for i in rings.size():
			var ring: PackedVector3Array = rings[i]
			var before: PackedVector3Array = rings[maxi(i - 1, 0)]
			var after: PackedVector3Array = rings[mini(i + 1, rings.size() - 1)]
			var mid := Vector3.ZERO
			for j in sides:
				mid += ring[j]
			mid /= float(sides)
			var tone: Vector2 = tones[mini(i, tones.size() - 1)]
			for j in sides + 1:
				var round := ring[(j + 1) % sides] - ring[(j - 1 + sides) % sides]
				if round.length_squared() < 0.000001:
					# A pointed end: it borrows its neighbour's roundness.
					var near: PackedVector3Array = after if i == 0 else before
					round = near[(j + 1) % sides] - near[(j - 1 + sides) % sides]
				var nor := (after[j] - before[j]).cross(round).normalized()
				var ref := ring[j] - mid
				if ref.length_squared() < 0.000001:
					ref = (after[j] if i == 0 else before[j]) - mid
				if nor.dot(ref) < 0.0:
					nor = -nor
				var low := clampf(nor.y * 0.75 + 0.5, 0.0, 1.0)
				pt(ring[j], nor, lerpf(tone.x, tone.y, low), Vector2(turns[i], float(j) / sides), float(sways[i]) if i < sways.size() else 0.0)
		for i in rings.size() - 1:
			for j in sides:
				var a := base + i * (sides + 1) + j
				var b := a + sides + 1
				tri(a, a + 1, b + 1)
				tri(a, b + 1, b)
		if cap:
			var ring: PackedVector3Array = rings[0]
			var ahead := (ring[0] - (rings[1] as PackedVector3Array)[0]).normalized()
			ahead = Vector3(0, 0, signf(ahead.z))
			var mid := Vector3.ZERO
			for j in sides:
				mid += ring[j]
			var hub := pt(mid / float(sides), ahead, (tones[0] as Vector2).y, Vector2(turns[0], 0.5))
			var prev := pt(ring[0], ahead, (tones[0] as Vector2).y, Vector2(turns[0], 0.5))
			for j in range(1, sides + 1):
				var next := pt(ring[j], ahead, (tones[0] as Vector2).y, Vector2(turns[0], 0.5))
				tri(hub, prev, next)
				prev = next

	## A round limb along [param path]; radii[i] at each point; [param sway] metres at its end.
	func tube(path: Array, radii: Array, sides: int, tone: float, sway := 0.0) -> void:
		var rings := []
		var turns := PackedFloat32Array()
		var sways := []
		var last := path.size() - 1
		for i in path.size():
			var here: Vector3 = path[i]
			var dir := ((path[mini(i + 1, last)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
			var ref := Vector3.UP if absf(dir.y) < 0.9 else Vector3.BACK
			var x := ref.cross(dir).normalized()
			var y := dir.cross(x)
			var ring := PackedVector3Array()
			for j in sides + 1:
				var a := TAU * j / sides
				ring.append(here + (x * cos(a) + y * sin(a)) * float(radii[i]))
			rings.append(ring)
			turns.append(float(i))
			sways.append(sway * pow(float(i) / last, 1.4))
		loft(rings, [Vector2(tone * 0.6, tone)], turns, false, sways)

	func spike(from: Vector3, to: Vector3, radius: float, sides: int, tone: float) -> void:
		tube([from, to], [radius, 0.0], sides, tone)

	## [param pitch] lowers its front end, [param turn] swings it outwards.
	func ball(at: Vector3, r: Vector3, tone: float, lon: int, lat: int, pitch := 0.0, turn := 0.0) -> void:
		var base := v.size()
		var tilt := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -pitch)
		for i in lat + 1:
			var th := PI * i / lat
			for j in lon + 1:
				var ph := TAU * j / lon
				var d := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
				pt(at + tilt * (d * r), tilt * (d / r).normalized(), tone, Vector2(float(j) / lon, float(i) / lat))
		for i in lat:
			for j in lon:
				var a := base + i * (lon + 1) + j
				var b := a + lon + 1
				tri(a, a + 1, b + 1)
				tri(a, b + 1, b)

	## A flat patch.
	func face(points: Array, nor: Vector3, tone: float) -> void:
		var base := v.size()
		for p: Vector3 in points:
			pt(p, nor, tone, Vector2(0.5, 0.5))
		for i in range(1, points.size() - 1):
			tri(base, base + i, base + i + 1)

	## A lock of hair, a fin: a flame-shaped leaf along a curve through [param way], a low
	## ridge down each face. UV.x: 0 on its edges, 1 on the ridge; UV.y: root to tip.
	func blade(way: Array, facing: Vector3, width: float, thick: float, tone: float, sway := 0.0, steps := 3) -> void:
		var last := way.size() - 1
		var line := []
		for i in steps + 1:
			var p := float(i) / steps * last
			var k := mini(int(p), last - 1)
			var f := p - k
			var p0: Vector3 = way[maxi(k - 1, 0)]
			var p1: Vector3 = way[k]
			var p2: Vector3 = way[k + 1]
			var p3: Vector3 = way[mini(k + 2, last)]
			line.append(0.5 * ((2.0 * p1) + (p2 - p0) * f + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * f * f + (3.0 * p1 - p0 - 3.0 * p2 + p3) * f * f * f))
		var prev := []
		for i in steps + 1:
			var t := float(i) / steps
			var here: Vector3 = line[i]
			var dir := ((line[mini(i + 1, steps)] as Vector3) - (line[maxi(i - 1, 0)] as Vector3)).normalized()
			var side := dir.cross(facing).normalized()
			var up := side.cross(dir).normalized()
			var bend := sway * pow(t, 1.5)
			var now := []
			if i == steps:
				now = [pt(here, up, tone, Vector2(0.0, 1.0), bend), pt(here, -up, tone, Vector2(0.0, 1.0), bend)]
			else:
				var half := width * (lerpf(0.62, 1.0, t / 0.34) if t < 0.34 else pow(1.0 - (t - 0.34) / 0.66, 0.75))
				now = [pt(here + side * half, (side + up).normalized(), tone, Vector2(0.0, t), bend), pt(here + up * thick, up, tone, Vector2(1.0, t), bend),
						pt(here - side * half, (up - side).normalized(), tone, Vector2(0.0, t), bend),
						pt(here - side * half, (-up - side).normalized(), tone, Vector2(0.0, t), bend), pt(here - up * thick, -up, tone, Vector2(1.0, t), bend),
						pt(here + side * half, (side - up).normalized(), tone, Vector2(0.0, t), bend)]
			if i > 0:
				for h: Array in [[0, 1, 2, 0], [3, 4, 5, 1]]:
					var a: int = prev[h[0]]
					var b: int = prev[h[1]]
					var d: int = prev[h[2]]
					if i == steps:
						var tip: int = now[h[3]]
						tri(a, b, tip)
						tri(b, d, tip)
					else:
						tri(a, b, now[h[1]])
						tri(a, now[h[1]], now[h[0]])
						tri(b, d, now[h[2]])
						tri(b, now[h[2]], now[h[1]])
			prev = now

	func mesh() -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		arrays[Mesh.ARRAY_NORMAL] = n
		arrays[Mesh.ARRAY_COLOR] = c
		arrays[Mesh.ARRAY_TEX_UV] = uv
		if not uv2.is_empty():
			arrays[Mesh.ARRAY_TEX_UV2] = uv2
		arrays[Mesh.ARRAY_CUSTOM0] = move
		var ix := solid.duplicate()
		ix.append_array(glass)
		arrays[Mesh.ARRAY_INDEX] = ix
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		return out
