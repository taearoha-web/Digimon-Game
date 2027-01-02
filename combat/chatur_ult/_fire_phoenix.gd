extends Node3D
## The fire phoenix of หงส์เพลิงหมื่นดาบ (chatur_infernal_sovereign.gd). A kit, never a skill's
## own script (its name starts with "_").
##
## One creature, sculpted here in code once and kept: a slim trunk with a proud breast, a long
## S of a neck, a small fine head with a hooked beak, slanted lit eyes and a crest of five
## curled plumes; wings each nearly three times the trunk's length, in three layers (scales,
## coverts, flight feathers), whose ten primaries each are swords; golden legs tucked for the
## flight; a tail of seven barbed plumes, three times the trunk, each with a flame eye at its
## end. Red-gold glass with a drawn gold edge on every feather.
##
## The mesh is in the bird's own metres (it looks along -Z, x to its right). Each frame costs a
## few uniforms: the trunk's place, the wings' three bones (a beat that runs from the shoulder
## to the tip), the neck. The tail lies on the flight's path behind the rump, so it goes where
## the bird went (shaders/fire_phoenix.gdshaderinc). At most three draws: the bird, its flames
## and embers (dropped for an AI's cast, at low quality and under memory pressure), its shadow.
##
##   var bird := FirePhoenix.call_up(self, FLIGHT, view_yaw, 1.0, true)   # at the hero's feet
##   bird.fly(clock)                                                     # seconds after the release
##
## A flight is {"points", "backs", "keys"}: the way, seen by the camera (x to its right, y up, z
## towards it, metres from the parent), where the bird's back turns at each point, and what it
## does when (KEY). Cosmetic only. It frees itself with its parent.

const SPIRIT := preload("res://shaders/fire_phoenix.gdshader")
const FLAMES := preload("res://shaders/fire_phoenix_flames.gdshader")
const SHADOW := preload("res://shaders/fire_phoenix_shadow.gdshader")

const MAX_PTS := 64
## A key of a flight, in this order: the clock, the point of the way the bird is at, how wide
## its wings are open (0 folded for a dive, 1 open, 1.5 thrown up and wide), how hard they beat
## (radians), beats a second, how far the tail fans (0..1.5), how far it rears up from the way
## it flies, the neck's turn and lift, the head's own turn and lift on top of it (radians), how
## much has burnt away.
enum KEY {AT, POINT, SPREAD, BEAT, RATE, FAN, REAR, NECK_TURN, NECK_LIFT, HEAD_TURN, HEAD_LIFT, BURNT}

## The trunk's own measures, in its metres: where the plumes root, the wing's joints.
const RUMP := Vector3(0.0, 0.1, 1.15)
const SHOULDER := Vector3(0.24, 0.24, -0.52)
const ELBOW := Vector3(1.4, 0.24, -0.2)
const WRIST := Vector3(2.65, 0.24, -0.86)
const KNUCKLE := Vector3(3.5, 0.24, -0.68)
const SWORDS := 10
const PLUMES := 7
const EMBERS := 90
const ASHES := 110

## The parts, as the shader paints them (COLOR.g, in sixteenths) and as it carries them
## (COLOR.b, in eighths).
enum {PLUMAGE, GOLD, FEATHER, SWORD, PLUME, LIGHT}
enum {ON_TRUNK, ON_WING, ON_PLUME, ON_CREST}

static var _meshes := {}

## The trunk's place on the field now, the metres of the way it has flown, and the right wing's
## bones (wing()); how much of it has burnt away beside what its flight says (a cast cut short).
var trunk := Transform3D.IDENTITY
var flown := 0.0
var bones: Array[Transform3D] = []
var burnt := 0.0
var _size := 1.0
var _mats: Array[ShaderMaterial] = []
var _pts := PackedVector3Array()
var _ups := PackedVector3Array()
var _step := 1.0
var _keys: Array = []
var _metres := PackedFloat32Array()
var _slope := PackedFloat32Array()


# ---------------------------------------------------------------------------
# The flight
# ---------------------------------------------------------------------------

## The bird under [param parent] (a node not turned nor scaled), on [param flight] seen from
## [param yaw] (the camera's, about Y), [param size] times its own metres (its wings
## span 14). [param rich]: with its flames and embers, and the fine sculpture.
static func call_up(parent: Node3D, flight: Dictionary, yaw := 0.0, size := 1.0, rich := true) -> Node3D:
	var bird: Node3D = new()
	bird.name = "FirePhoenix"
	parent.add_child(bird)
	bird._build(flight, yaw, size, rich and VfxBudget.quality() > 0 and MemoryGuard.pressure < 2)
	bird.fly(0.0)
	return bird


## Its meshes, sculpted ahead of the first cast (AscendUlt.warm_class, by the skill's warm()).
static func warm(slicer: SceneTree = null) -> void:
	bird_mesh(VfxBudget.quality() > 0)
	await FrameSlicer.pace(slicer)
	if VfxBudget.quality() > 0:
		flames_mesh()
		await FrameSlicer.pace(slicer)
	shadow_mesh()
	await FrameSlicer.pace(slicer)


func _build(flight: Dictionary, yaw: float, size: float, rich: bool) -> void:
	_size = size
	var turn := Basis(Vector3.UP, yaw)
	var backs: Array = flight.backs
	var line := _smooth(flight.points, 12)
	var arc := PackedFloat32Array([0.0])
	for i in range(1, line.size()):
		arc.append(arc[i - 1] + line[i].distance_to(line[i - 1]))
	var whole := arc[arc.size() - 1]
	_step = whole / float(MAX_PTS - 1)
	var at := 0
	for i in MAX_PTS:
		var want := _step * float(i)
		while at < line.size() - 2 and arc[at + 1] < want:
			at += 1
		var between := clampf((want - arc[at]) / maxf(arc[at + 1] - arc[at], 0.0001), 0.0, 1.0)
		_pts.append(turn * line[at].lerp(line[at + 1], between))
		var leg := (float(at) + between) / 12.0
		var from := mini(int(leg), backs.size() - 2)
		_ups.append(turn * (backs[from] as Vector3).normalized().lerp((backs[from + 1] as Vector3).normalized(), smoothstep(0.0, 1.0, leg - float(from))).normalized())
	_keys = flight.keys
	for key: Array in _keys:
		var p := clampf(float(key[KEY.POINT]) * 12.0, 0.0, float(line.size() - 1))
		var i := mini(int(p), line.size() - 2)
		_metres.append(lerpf(arc[i], arc[i + 1], p - float(i)))
	var last := _keys.size() - 1
	for i in _keys.size():
		var a: float = (_metres[i] - _metres[i - 1]) / (_keys[i][0] - _keys[i - 1][0]) if i > 0 else 0.0
		var b: float = (_metres[i + 1] - _metres[i]) / (_keys[i + 1][0] - _keys[i][0]) if i < last else 0.0
		_slope.append(b if i == 0 else a if i == last else 2.0 * a * b / (a + b) if a * b > 0.0 else 0.0)
	var path := {"pts": _pts, "ups": _ups, "count": MAX_PTS, "spacing": _step}
	# All of it under the damage numbers (their priority is 1 and up).
	_put(shadow_mesh(), SHADOW, path, -6, "FirePhoenixShadow")
	if rich:
		_put(flames_mesh(), FLAMES, path, -3, "FirePhoenixFlames")
	_put(bird_mesh(rich), SPIRIT, path, -2, "FirePhoenixBody")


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
	var box := AABB(_pts[0], Vector3.ZERO)
	for p in _pts:
		box = box.expand(p)
	node.custom_aabb = box.grow(8.0 * _size)
	add_child(node)
	VfxBudget.track_decoration(node)
	_mats.append(mat)
	return node


## Puts the bird where it is at [param clock] (seconds after the release), doing what its
## flight's keys say.
func fly(clock: float) -> void:
	var now := _key(clock)
	now[KEY.BURNT] = maxf(now[KEY.BURNT], burnt)
	visible = float(now[KEY.BURNT]) < 1.0 and clock <= float(_keys.back()[0]) + 0.001
	if not visible:
		return
	flown = _run(clock)
	var phase := TAU * _beats(clock)
	var beat: float = now[KEY.BEAT]
	var spread: float = now[KEY.SPREAD]
	var frame := _frame(flown)
	frame = frame * Basis(Vector3.RIGHT, float(now[KEY.REAR]))
	var spot := _way(flown) + frame.y * sin(phase - 1.9) * beat * 0.16 * _size
	trunk = Transform3D(frame.scaled(Vector3.ONE * _size), spot)
	bones = wing(spread, beat, phase)
	# In a hard turn the tail closes, straight behind the bird it opens.
	var across := _across_tail()
	var fan: float = now[KEY.FAN] * lerpf(0.4, 1.0, smoothstep(0.45, 0.85, across.w))
	var values := {
		"now": Vector4(flown - RUMP.z * _size, clock, fan, now[KEY.BURNT]), "body": trunk,
		"arm": bones[0], "fore": bones[1], "hand": bones[2],
		"pose": Vector4(spread, -cos(phase - 1.5) * beat * 0.55 - 0.1, now[KEY.NECK_TURN], now[KEY.NECK_LIFT] + sin(phase - 0.6) * beat * 0.08),
		"fan": Vector4(across.x, across.y, across.z, 0.85 * smoothstep(0.1, 0.4, across.w)),
		"nod": Vector4(now[KEY.HEAD_TURN], float(now[KEY.HEAD_LIFT]) - sin(phase - 0.6) * beat * 0.1, 0.0, 0.0),
	}
	for mat in _mats:
		for key in values:
			mat.set_shader_parameter(key, values[key])


## Across the tail as a whole (xyz), and how straight the tail lies (w, 0..1).
func _across_tail() -> Vector4:
	var from := _way(flown - 1.5 * _size)
	var to := _way(flown - 8.0 * _size)
	var side := (from - to).cross(_frame(flown - 4.5 * _size).y).normalized()
	return Vector4(side.x, side.y, side.z, from.distance_to(to) / (6.5 * _size))


## The right wing's bones (arm, forearm, hand) in the trunk's metres, [param spread] open (KEY), at
## [param phase] of a beat of [param beat] radians that runs from the shoulder to the tip.
static func wing(spread: float, beat: float, phase: float) -> Array[Transform3D]:
	# On the way up it draws the hand in a little; thrown wide it lifts the arm most, so the
	# front edge is an arch and not a straight V.
	var draw := maxf(cos(phase - 0.5), 0.0) * minf(beat, 1.0)
	var fold := maxf(1.0 - spread, 0.0)
	var wide := maxf(spread - 1.0, 0.0)
	var arm := _joint(SHOULDER, 0.3 + sin(phase) * beat * 0.62 - fold * 0.1, -0.16 + fold * 1.34 + draw * 0.12 - wide * 1.25, sin(phase + 1.2) * beat * 0.22)
	var fore := arm * _joint(ELBOW, -0.06 + sin(phase - 0.7) * beat * 0.4, -fold * 0.24 - draw * 0.16 + wide * 1.0, sin(phase + 0.6) * beat * 0.12)
	var hand := fore * _joint(WRIST, -0.2 + sin(phase - 1.35) * beat * 0.5, fold * 0.4 + draw * 0.26 - wide * 0.35, 0.0)
	return [arm, fore, hand]


## A turn about [param pivot]: up, back towards the tail, the front edge down (radians).
static func _joint(pivot: Vector3, up: float, back: float, roll: float) -> Transform3D:
	var turn := Basis(Vector3.UP, -back) * Basis(Vector3.BACK, up) * Basis(Vector3.RIGHT, roll)
	return Transform3D(turn, pivot - turn * pivot)


## What the keys say at [param clock], each value eased from one key to the next.
func _key(clock: float) -> Array:
	var i := 0
	while i < _keys.size() - 2 and clock >= float(_keys[i + 1][0]):
		i += 1
	var a: Array = _keys[i]
	var b: Array = _keys[i + 1]
	var f := smoothstep(0.0, 1.0, clampf((clock - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0))
	var out := []
	for k in KEY.size():
		out.append(lerpf(float(a[k]) if k < a.size() else 0.0, float(b[k]) if k < b.size() else 0.0, f))
	return out


## Wing beats up to [param clock].
func _beats(clock: float) -> float:
	var done := 0.0
	for i in _keys.size() - 1:
		var from := float(_keys[i][0])
		var span := float(_keys[i + 1][0]) - from
		var f := clampf((clock - from) / span, 0.0, 1.0)
		var a := float(_keys[i][KEY.RATE])
		done += span * (a * f + (float(_keys[i + 1][KEY.RATE]) - a) * f * f * 0.5)
	return done


## Metres flown at [param clock]: a curve through the keys with no stop between.
func _run(clock: float) -> float:
	var i := 0
	while i < _keys.size() - 2 and clock >= float(_keys[i + 1][0]):
		i += 1
	var span := float(_keys[i + 1][0]) - float(_keys[i][0])
	var x := clampf((clock - float(_keys[i][0])) / span, 0.0, 1.0)
	var x2 := x * x
	var x3 := x2 * x
	return _metres[i] * (2.0 * x3 - 3.0 * x2 + 1.0) + _slope[i] * span * (x3 - 2.0 * x2 + x) \
			+ _metres[i + 1] * (3.0 * x2 - 2.0 * x3) + _slope[i + 1] * span * (x3 - x2)


func _way(metres: float) -> Vector3:
	var p := metres / _step
	var q := clampf(p, 0.0, float(MAX_PTS - 1) - 0.001)
	var i := int(q)
	var c := _pts[i].cubic_interpolate(_pts[i + 1], _pts[maxi(i - 1, 0)], _pts[mini(i + 2, MAX_PTS - 1)], q - float(i))
	return c + (_pts[i + 1] - _pts[i]) * (p - q)


## The trunk's turn on the way (it looks along -Z, its back up).
func _frame(metres: float) -> Basis:
	var dir := (_way(metres + 0.35) - _way(metres - 0.35)).normalized()
	var q := clampf(metres / _step, 0.0, float(MAX_PTS - 1) - 0.001)
	var up := _ups[int(q)].lerp(_ups[int(q) + 1], q - floorf(q))
	var side := dir.cross(up).normalized()
	return Basis(side, side.cross(dir), -dir)


# ---------------------------------------------------------------------------
# The sculpture
# ---------------------------------------------------------------------------

## The bird. [param fine] false: fewer feathers and corners (an AI's cast, low quality).
static func bird_mesh(fine := true) -> ArrayMesh:
	var key := "bird_%s" % fine
	if not _meshes.has(key):
		var k := Smith.new()
		k.dice.seed = 9
		_tail(k, fine)
		_legs(k, fine)
		_trunk(k, fine)
		for side: float in [1.0, -1.0]:
			_wing(k, side, fine)
		_head(k, fine)
		_meshes[key] = k.mesh()
	return _meshes[key]


## Trunk and neck in one skin, from the rump to the nape; the hackles over the neck's foot, the
## scapulars over the wings' roots, the coverts over the plumes'.
static func _trunk(k: Smith, fine: bool) -> void:
	k.part = PLUMAGE
	k.kind = ON_TRUNK
	var sides := 14 if fine else 10
	# [y, z, half width, half height]
	var line := [[1.79, -1.40, 0.108, 0.108], [1.66, -1.24, 0.106, 0.112], [1.46, -1.08, 0.112, 0.12], [1.2, -0.99, 0.136, 0.146], [0.92, -1.0, 0.185, 0.198],
			[0.64, -1.07, 0.25, 0.272], [0.38, -1.09, 0.325, 0.35], [0.15, -0.98, 0.385, 0.425], [0.02, -0.7, 0.415, 0.47], [0.0, -0.32, 0.375, 0.43], [0.0, 0.1, 0.29, 0.32],
			[0.02, 0.52, 0.205, 0.215], [0.06, 0.9, 0.14, 0.145], [0.1, 1.2, 0.07, 0.07]]
	var way := []
	for p: Array in line:
		way.append(Vector3(0, p[0], p[1]))
	var steps := 34 if fine else 20
	var rings := []
	var turns := PackedFloat32Array()
	var tones := []
	var run := 0.0
	var before := Vector3.ZERO
	for i in steps + 1:
		var f := float(i) / steps
		var p := f * float(line.size() - 1)
		var j := mini(int(p), line.size() - 2)
		var here := _bend(way, f)
		var dir := (_bend(way, minf(f + 0.01, 1.0)) - _bend(way, maxf(f - 0.01, 0.0))).normalized()
		var wide := lerpf(line[j][2], line[j + 1][2], smoothstep(0.0, 1.0, p - j))
		var tall := lerpf(line[j][3], line[j + 1][3], smoothstep(0.0, 1.0, p - j))
		if i > 0:
			run += here.distance_to(before) / (wide * 0.54)
		before = here
		var over := Vector3.RIGHT.cross(dir)
		var ring := PackedVector3Array()
		for s in sides + 1:
			var a := TAU * s / sides
			ring.append(here + Vector3.RIGHT * cos(a) * wide - over * sin(a) * tall)
		rings.append(ring)
		turns.append(run)
		# Gold at the throat, crimson down the breast, brighter again to the tail.
		tones.append(lerpf(1.0, 0.5, smoothstep(0.05, 0.42, f)) + 0.2 * smoothstep(0.7, 1.0, f))
	k.loft(rings, tones, turns, 12.0, _up_neck)
	k.part = FEATHER
	# The hackles: four rows of long pointed feathers lying down the neck's foot, over the breast.
	for row in 4:
		var count: int = ([12, 12, 13, 12] if fine else [8, 8, 9, 8])[row]
		for i in count:
			var a := TAU * (float(i) + 0.5 * (row % 2)) / count
			var out := Vector3(cos(a), 0.0, sin(a))
			var root: Vector3 = [Vector3(0, 0.44, -1.06), Vector3(0, 0.62, -1.06), Vector3(0, 0.8, -1.02), Vector3(0, 0.98, -0.99)][row] + Vector3(out.x, 0.0, out.z * 1.08) * [0.295, 0.235, 0.182, 0.142][row]
			var down := (Vector3(out.x * 0.36, -1.0, out.z * 0.36 + 0.12)).normalized()
			k.neck = _up_neck(root)
			k.leaf(root, down, (out + Vector3.UP * 0.3).normalized(), [0.95, 0.76, 0.58, 0.42][row] * k.dice.randf_range(0.9, 1.12), [0.15, 0.13, 0.105, 0.078][row], out * -0.18, [0.4, 0.52, 0.68, 0.86][row], 3)
	k.neck = 0.0
	for side: float in [-1.0, 1.0]:
		# Scapulars: over the wing's root, back along the trunk.
		for i in 6:
			var u := float(i) / 5.0
			k.leaf(Vector3(side * lerpf(0.2, 0.12, u), lerpf(0.36, 0.3, u), lerpf(-0.62, 0.32, u)), Vector3(side * lerpf(0.42, 0.14, u), 0.05, 1.0).normalized(), Vector3(side * 0.5, 1.0, 0.0).normalized(),
					lerpf(0.72, 0.95, u), 0.13, Vector3(0, -0.12, 0), 0.5 + 0.1 * (i % 2), 4)
		# Flank feathers, over the thigh.
		for i in 4:
			var u := float(i) / 3.0
			k.leaf(Vector3(side * 0.31, lerpf(0.02, -0.2, u), lerpf(-0.1, 0.2, u)), Vector3(side * 0.12, -0.16, 1.0).normalized(), Vector3(side, -0.2, 0.0).normalized(), 0.6, 0.11, Vector3(-side * 0.1, 0.05, 0), 0.4 + 0.08 * i, 3)
	# Tail coverts: a spray of flame feathers from which the plumes run out.
	var sprays := 14 if fine else 9
	for i in sprays:
		var a := TAU * float(i) / sprays
		var out := Vector3(cos(a), sin(a) * 0.8, 0.0)
		var long := 1.25 if i % 2 == 0 else 0.9
		k.leaf(Vector3(0, 0.08, 0.82) + out * 0.12, (out * 0.3 + Vector3.BACK).normalized(), (out + Vector3.FORWARD * -0.2).normalized(), long * k.dice.randf_range(0.9, 1.1), 0.105, out * 0.1, 0.66 + 0.14 * (i % 2), 4, true)


## How far up the neck a point lies (0 its foot, 1 the head): how much of the neck's turn it gets.
static func _up_neck(v: Vector3) -> float:
	return smoothstep(0.0, 1.4, v.y) if v.z < -0.72 else 0.0


## Head, beak, eyes, cheeks and the crest.
static func _head(k: Smith, fine: bool) -> void:
	k.kind = ON_TRUNK
	k.neck = 1.0
	k.head = 1.0
	var from := k.v.size()
	var o := Vector3(0, 1.86, -1.52)
	var sides := 12 if fine else 8
	k.part = PLUMAGE
	var rings := []
	var turns := PackedFloat32Array()
	var tones := []
	# [ahead, half width, top, bottom]
	for r: Array in [[-0.2, 0.05, 0.03, -0.1], [-0.13, 0.098, 0.09, -0.12], [-0.02, 0.12, 0.13, -0.125], [0.1, 0.116, 0.13, -0.115], [0.2, 0.092, 0.105, -0.095], [0.3, 0.062, 0.07, -0.07]]:
		rings.append(_oval(o + Vector3.FORWARD * float(r[0]), r[1], r[2], r[3], sides))
		turns.append(float(r[0]) * -7.0)
		tones.append(0.95)
	k.loft(rings, tones, turns, 8.0)
	k.part = GOLD
	k.tone = 0.8
	rings = []
	for r: Array in [[0.25, 0.068, 0.085, -0.03], [0.31, 0.058, 0.09, -0.03], [0.375, 0.043, 0.066, -0.036], [0.43, 0.027, 0.018, -0.056], [0.465, 0.012, -0.05, -0.098], [0.468, 0.0, -0.125, -0.125]]:
		rings.append(_oval(o + Vector3.FORWARD * float(r[0]), r[1], r[2], r[3], sides))
	k.loft(rings, [0.8], PackedFloat32Array([0, 0, 0, 0, 0, 0]), 1.0)
	k.tone = 0.3
	rings = []
	for r: Array in [[0.24, 0.056, -0.03, -0.085], [0.32, 0.038, -0.036, -0.084], [0.385, 0.018, -0.052, -0.078], [0.415, 0.0, -0.066, -0.066]]:
		rings.append(_oval(o + Vector3.FORWARD * float(r[0]), r[1], r[2], r[3], sides))
	k.loft(rings, [0.2], PackedFloat32Array([0, 0, 0, 0]), 1.0)
	for side: float in [-1.0, 1.0]:
		# The eye: a long slanted almond of light in a dark line that runs on past the cheek.
		k.part = LIGHT
		k.tone = 0.0
		k.patch([Vector3(0.079, -0.01, -0.232), Vector3(0.108, 0.052, -0.165), Vector3(0.122, 0.082, -0.06), Vector3(0.122, 0.105, 0.06), Vector3(0.105, 0.135, 0.2), Vector3(0.124, 0.062, 0.05), Vector3(0.127, 0.018, -0.05), Vector3(0.115, -0.012, -0.15)], o, side)
		k.tone = 1.0
		k.patch([Vector3(0.093, 0.006, -0.212), Vector3(0.119, 0.042, -0.15), Vector3(0.131, 0.062, -0.07), Vector3(0.129, 0.072, 0.03), Vector3(0.132, 0.035, -0.05), Vector3(0.123, 0.008, -0.14)], o, side)
		k.tone = 0.0
		k.patch([Vector3(0.127, 0.012, -0.135), Vector3(0.128, 0.05, -0.135), Vector3(0.134, 0.054, -0.105), Vector3(0.134, 0.016, -0.105)], o, side)
		# A brow of light, and the cheek's swept feathers.
		k.part = FEATHER
		for i in 3:
			var u := float(i)
			k.leaf(o + Vector3(side * 0.1, -0.02 - 0.05 * u, 0.02 + 0.03 * u), Vector3(side * 0.22, 0.12 - 0.34 * u, 1.0).normalized(), Vector3(side, 0.1, 0.0), 0.34 - 0.04 * u, 0.042, Vector3(-side * 0.05, 0.02, 0), 0.85 - 0.12 * u, 3)
		k.leaf(o + Vector3(side * 0.09, 0.09, -0.18), Vector3(side * 0.2, 0.3, 1.0).normalized(), Vector3(side * 0.8, 0.6, 0.0).normalized(), 0.46, 0.04, Vector3(0, 0.08, 0), 1.0, 3)
	# The crest: five plumes thrown back off the crown, each curled round a drop of light.
	k.part = PLUME
	k.kind = ON_CREST
	# [how far it leans to a side, its length, the angle it leaves the crown at]
	for p: Array in [[0.0, 1.75, 1.0], [0.42, 1.48, 0.86], [-0.42, 1.48, 0.86], [0.85, 1.12, 0.66], [-0.85, 1.12, 0.66]]:
		var lean: float = p[0]
		var long: float = p[1]
		var steps := 20 if fine else 12
		var at := o + Vector3(sin(lean) * 0.06, 0.1, 0.0)
		var angle: float = p[2]
		var spots: Array[Vector3] = []
		var ways: Array[Vector3] = []
		var left := PackedFloat32Array()
		for i in steps + 1:
			var f := float(i) / steps
			var dir := Vector3(0, sin(angle), cos(angle)).rotated(Vector3.BACK, -lean)
			spots.append(at)
			ways.append(dir)
			left.append((1.0 - f) * long)
			at += dir * long / steps
			# It sinks back in a long bow, curls up and round, and runs out straight in its eye.
			angle += -1.35 / steps if f < 0.62 else 8.6 / steps * sin(clampf((f - 0.62) / 0.24, 0.0, 1.0) * PI)
		k.phase = lean * 2.0
		k.ribbon(spots, ways, left, func(d: float) -> float: return 0.03 + 0.018 * minf(d - 0.3, 0.5) if d > 0.36 else 0.11 * minf(minf((0.36 - d) / 0.1 + 0.3, 1.0), d / 0.15 + 0.04), 0.1, 0.24)
	# Sculpted at the neck's measure, worn a third larger: the face has to read from afar.
	for i in range(from, k.v.size()):
		k.v[i] = o + Vector3(0, -0.02, 0.1) + (k.v[i] - o - Vector3(0, -0.02, 0.1)) * 1.36
		k.b[i * 4] *= 1.36
		k.b[i * 4 + 1] *= 1.36
		if k.b[i * 4] != 0.0:
			k.c[i].a *= 1.36
	k.phase = 0.0
	k.neck = 0.0
	k.head = 0.0


## One wing, spread flat in the plane its feathers fan in: the arm, then on each face lesser,
## middle and great coverts, and behind them all the tertials, secondaries and ten swords.
static func _wing(k: Smith, side: float, fine: bool) -> void:
	k.kind = ON_WING
	k.side = side
	k.part = SWORD
	for i in SWORDS:
		var s := sword(i)
		k.bone = 2.0
		k.pivot = s.root
		k.fold = s.fold
		k.phase = float(i) * 0.5
		k.sword(s.root, s.dir, s.long, s.bow, float(i) / SWORDS, 7 if fine else 4)
	k.part = FEATHER
	# Secondaries along the forearm, tertials along the arm: [count, bone, from, to, angle from, to, length from, to].
	for row: Array in [[8, 1.0, WRIST, ELBOW, 1.48, 1.7, 2.3, 2.1], [5, 0.0, ELBOW, SHOULDER + Vector3(0.12, 0, 0.1), 1.74, 1.95, 2.05, 1.3]]:
		var count: int = row[0] if fine else int(row[0]) * 2 / 3
		for i in count:
			var u := (float(i) + 0.35) / count
			var root := (row[2] as Vector3).lerp(row[3], u) + Vector3(0, -0.01 * (i % 2), 0.05)
			var a := lerpf(row[4], row[5], u)
			k.bone = float(row[1])
			k.pivot = root
			k.fold = lerpf(-0.75, -0.85, u) if k.bone > 0.5 else -0.95
			k.phase = 5.0 + float(i) * 0.5
			k.leaf(root, _fan(a), Vector3.UP, lerpf(row[6], row[7], u) * (1.0 - 0.07 * (i % 2)), 0.17 if fine else 0.21, _fan(a + PI * 0.5) * 0.12, 0.44 + 0.06 * (i % 2), 5 if fine else 3, true)
	# Coverts, a row over another, above and below: [count, length, width, tone, lift, behind the arm, from, to]
	for face: float in [1.0, -1.0]:
		for row: Array in [[17, 1.06, 0.15, 0.6, 0.03, 0.04, 0.04, 1.0], [16, 0.74, 0.15, 0.34, 0.055, -0.04, 0.02, 0.98], [18, 0.46, 0.14, 0.72, 0.08, -0.07, 0.0, 0.96]]:
			var count: int = row[0] if fine else int(row[0]) * 3 / 5
			for i in count:
				var u := lerpf(row[6], row[7], float(i) / (count - 1))
				var root := _along(u) + Vector3(0, face * minf(float(row[4]), _thick(u) * 0.55), float(row[5]))
				var a := lerpf(1.9, 1.42, smoothstep(0.0, 0.7, u)) if u < 0.7 else lerpf(1.42, 0.0, (u - 0.7) / 0.3)
				k.bone = _bone(u)
				k.pivot = root
				k.fold = lerpf(-0.7, -1.05, smoothstep(0.62, 0.72, u)) + 0.9 * smoothstep(0.72, 1.0, u) if u > 0.33 else -0.75
				k.phase = 2.0 + u * 4.0
				k.leaf(root, _fan(a) + Vector3(0, face * 0.03, 0), Vector3.UP * face, float(row[1]) * (1.0 + 0.05 * (i % 2)), float(row[2]) * (1.0 if fine else 1.55), Vector3(0, face * -0.06, 0), float(row[3]) + 0.12 * u, 3 if fine else 2)
	# The arm's front edge, scaled, from the trunk to the knuckle.
	k.part = PLUMAGE
	k.fold = 0.0
	k.phase = 0.0
	var rings := []
	var turns := PackedFloat32Array()
	var bones := []
	var steps := 14 if fine else 8
	for i in steps + 1:
		var u := float(i) / steps
		var here := _along(u) + Vector3(0, 0, -0.02)
		var thick := _thick(u)
		var ring := PackedVector3Array()
		for s in 9:
			var b := TAU * s / 8.0
			ring.append(here + Vector3(0, sin(b) * thick * 0.8, cos(b) * thick * 1.2))
		rings.append(ring)
		turns.append(u * 24.0)
		bones.append(_bone(u))
	k.loft(rings, [0.95], turns, 5.0, Callable(), bones)
	# The thumb: three small blades at the wrist, where the front edge breaks.
	k.part = FEATHER
	k.bone = 2.0
	for i in 3:
		var root := WRIST + Vector3(-0.05 + 0.14 * i, 0.03, -0.06)
		k.pivot = root
		k.fold = -0.5
		k.leaf(root, _fan(-0.5 + 0.16 * i), Vector3.UP, 0.66 - 0.1 * i, 0.07, Vector3(0.0, 0.0, 0.1), 0.85, 3, true)
	k.side = 1.0
	k.kind = ON_TRUNK


## Sword [param i] of the right wing (0 the outermost), in the spread wing's metres: where it
## roots, the way it points, its length from the root and its guard, its bow, how it folds.
static func sword(i: int) -> Dictionary:
	var u := float(i) / float(SWORDS - 1)
	var a := lerpf(-0.1, 1.42, pow(u, 0.88))
	return {"root": KNUCKLE.lerp(WRIST, pow(u, 1.1)) + Vector3(0, -0.012 * (i % 2), 0.0), "dir": _fan(a), "long": [3.5, 3.85, 3.92, 3.84, 3.66, 3.44, 3.2, 2.98, 2.78, 2.6][i],
			"bow": _fan(a + PI * 0.5) * lerpf(0.4, 0.12, u) + Vector3(0, lerpf(0.3, 0.05, u), 0), "fold": lerpf(0.12, -1.12, u)}


## A direction in the spread wing: 0 straight out, a quarter turn straight back.
static func _fan(a: float) -> Vector3:
	return Vector3(cos(a), 0.0, sin(a))


## The wing's front edge: 0 the shoulder, 1 the knuckle, a third to each bone.
static func _along(u: float) -> Vector3:
	return _bend([SHOULDER, ELBOW + Vector3(0, 0, -0.18), WRIST, KNUCKLE], u)


## How thick the arm is there.
static func _thick(u: float) -> float:
	return lerpf(0.18, 0.055, pow(u, 0.7))


## The bone that carries the front edge there: 0 arm, 1 forearm, 2 hand, eased at the joints.
static func _bone(u: float) -> float:
	return smoothstep(0.27, 0.4, u) + smoothstep(0.62, 0.7, u)


## Golden legs, tucked back under the tail: a feathered thigh, a slender shank, four talons.
static func _legs(k: Smith, fine: bool) -> void:
	k.kind = ON_TRUNK
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.17, -0.2, 0.16)
		var knee := Vector3(side * 0.24, -0.4, 0.62)
		var heel := Vector3(side * 0.21, -0.32, 1.12)
		var foot := Vector3(side * 0.24, -0.42, 1.42)
		k.part = PLUMAGE
		k.tone = 0.5
		k.tube([hip, hip.lerp(knee, 0.5), knee], [0.17, 0.125, 0.05], 8 if fine else 6, 6.0)
		k.part = FEATHER
		for i in 5:
			var a := TAU * i / 5.0
			var out := Vector3(cos(a), sin(a), 0.0)
			k.leaf(hip.lerp(knee, 0.35) + out * 0.1, (knee - hip).normalized() + out * 0.12, out, 0.42, 0.075, -out * 0.06, 0.66, 3)
		k.part = GOLD
		k.tone = 0.7
		k.tube([knee.lerp(hip, 0.1), knee, knee.lerp(heel, 0.5), heel, foot], [0.03, 0.044, 0.032, 0.036, 0.04], 6 if fine else 4, 1.0)
		for i in 4:
			var spread: float = [-0.5, 0.0, 0.5, PI][i]
			var ahead := Vector3(sin(spread) * 0.9, -0.35 if i < 3 else 0.35, cos(spread)).normalized()
			var mid := foot + ahead * (0.17 if i < 3 else 0.12)
			var tip := foot + ahead * (0.3 if i < 3 else 0.2) + Vector3(0, -0.07, 0)
			k.tube([foot, mid, tip, tip + Vector3(0, -0.11, -0.05)], [0.03, 0.03, 0.026, 0.0], 5 if fine else 4, 1.0)


## The seven plumes: ribbons on the flight's path (x half the width, z metres behind the rump).
static func _tail(k: Smith, fine: bool) -> void:
	k.part = PLUME
	k.kind = ON_PLUME
	# The outer ones first: the long middle plume lies over them.
	for i in PLUMES:
		var p := plume(i)
		k.plume(p.fan, p.phase, p.long, [0.6, 0.6, 0.36, 0.36, 0.72, 0.72, 0.95][i], 34 if fine else 20)
	k.kind = ON_TRUNK


## Plume [param i]: how far across and up it fans, its phase, its length.
static func plume(i: int) -> Dictionary:
	var row: Array = [[-1.0, 0.1, 4.7], [1.0, 0.0, 4.4], [-0.68, -0.35, 5.6], [0.66, -0.25, 5.9], [-0.34, 0.45, 6.8], [0.32, 0.6, 6.4], [0.02, 0.1, 7.6]][i]
	return {"fan": Vector2(row[0], row[1]), "phase": float(i) * 1.7, "long": float(row[2])}


# ---------------------------------------------------------------------------
# Its fire and its shadow
# ---------------------------------------------------------------------------

## Tongues of flame at the swords', the plumes' and the crest's ends; the embers shed on the
## way (UV2.x > 0), and those the bird goes up in (UV2.x < 0).
static func flames_mesh() -> ArrayMesh:
	if _meshes.has("flames"):
		return _meshes.flames
	var k := Smith.new()
	k.dice.seed = 31
	k.lit = true
	for side: float in [1.0, -1.0]:
		k.kind = ON_WING
		k.side = side
		k.bone = 2.0
		for i in SWORDS:
			var s := sword(i)
			k.pivot = s.root
			k.fold = s.fold
			k.phase = float(i) * 0.5
			k.tongue(s.root, s.dir, s.long, s.bow, 0.55, 1.24, 0.27)
		k.bone = 1.0
		for i in 4:
			var u := (float(i) + 0.4) / 4.0
			var root := WRIST.lerp(ELBOW, u) + Vector3(0, 0, 0.05)
			k.pivot = root
			k.fold = -0.8
			k.phase = 5.0 + float(i)
			k.tongue(root, _fan(lerpf(1.5, 1.72, u)), 2.1, Vector3.ZERO, 0.7, 1.2, 0.24)
	k.side = 1.0
	k.kind = ON_PLUME
	for i in PLUMES:
		var p := plume(i)
		k.trail(p.fan, p.phase, p.long, 0.66, 1.16, 0.5)
	for i in EMBERS:
		var wide := k.dice.randf_range(-1.0, 1.0)
		k.ember(Vector3(signf(wide) * pow(absf(wide), 0.7) * 4.6, k.dice.randf_range(-0.5, 0.7), lerpf(1.0, 66.0, float(i) / EMBERS) + k.dice.randf()), k.dice.randf_range(0.4, 1.0), k.dice.randf_range(0.06, 0.16), ON_TRUNK)
	for i in ASHES:
		k.side = 1.0 if i % 2 == 0 else -1.0
		var when := -k.dice.randf_range(0.02, 1.0)
		if i % 5 < 3:
			var s := sword(k.dice.randi() % SWORDS)
			k.bone = 2.0
			k.pivot = s.root
			k.fold = s.fold
			var f := k.dice.randf_range(0.2, 1.0)
			k.ember(s.root + s.dir * float(s.long) * f + s.bow * f * f, when, k.dice.randf_range(0.08, 0.2), ON_WING)
		elif i % 5 == 3:
			k.pivot = Vector3.ZERO
			k.fold = 0.0
			k.bone = 1.0
			k.ember(ELBOW.lerp(WRIST, k.dice.randf()) + Vector3(0, 0, k.dice.randf() * 1.8), when, k.dice.randf_range(0.08, 0.18), ON_WING)
		else:
			k.ember(Vector3(k.dice.randf_range(-0.25, 0.25), k.dice.randf_range(-0.2, 0.3), k.dice.randf_range(-1.0, 1.0)), when, k.dice.randf_range(0.08, 0.18), ON_TRUNK)
	_meshes["flames"] = k.mesh()
	return _meshes.flames


## The wings, the trunk and the plumes as flat strips (UV.x across: soft at the edges).
static func shadow_mesh() -> ArrayMesh:
	if _meshes.has("shadow"):
		return _meshes.shadow
	var k := Smith.new()
	k.kind = ON_WING
	for side: float in [1.0, -1.0]:
		k.side = side
		# [where along the front edge, x beyond it, the back edge's z, bone]
		for span: Array in [[0.05, 0.0, 1.1, 0.0], [0.34, 0.0, 1.75, 0.5], [0.52, 0.0, 1.8, 1.0], [0.68, 0.0, 1.75, 1.6], [0.86, 0.5, 1.9, 2.0], [1.0, 1.1, 1.7, 2.0], [1.0, 1.9, 1.1, 2.0], [1.0, 2.9, 0.4, 2.0]]:
			k.bone = float(span[3])
			var front := _along(span[0]) + Vector3(span[1], 0, 0.02 * float(span[1]))
			var base := k.v.size()
			k.pt(front, Vector3.UP, 0.0, Vector2(-1, 0))
			k.pt(Vector3(front.x, front.y, (front.z + float(span[2])) * 0.5), Vector3.UP, 0.0, Vector2(0, 0))
			k.pt(Vector3(front.x, front.y, span[2]), Vector3.UP, 0.0, Vector2(1, 0))
			if float(span[0]) > 0.05:
				k.ix.append_array([base - 3, base - 2, base + 1, base - 3, base + 1, base, base - 2, base - 1, base + 2, base - 2, base + 2, base + 1])
	k.side = 1.0
	k.kind = ON_TRUNK
	for i in 9:
		var f := float(i) / 8.0
		var base := k.v.size()
		var half := 0.34 * sin(clampf(f * 1.05 + 0.08, 0.0, 1.0) * PI) + 0.08
		for x: float in [-1.0, 0.0, 1.0]:
			k.pt(Vector3(x * half, 0.1, lerpf(-2.1, 1.3, f)), Vector3.UP, 0.0, Vector2(x, 0))
		if i > 0:
			k.ix.append_array([base - 3, base - 2, base + 1, base - 3, base + 1, base, base - 2, base - 1, base + 2, base - 2, base + 2, base + 1])
	k.kind = ON_PLUME
	for i in 10:
		var f := float(i) / 9.0
		k._tail_row(Vector2.ZERO, 0.0, 7.0, f, lerpf(0.12, 1.3, smoothstep(0.0, 0.8, f)) * (1.0 - smoothstep(0.85, 1.0, f)), Vector2(1.0, f))
		if i > 0:
			k._strip()
	_meshes["shadow"] = k.mesh()
	return _meshes.shadow


static func _oval(at: Vector3, wide: float, top: float, bottom: float, sides: int) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for j in sides + 1:
		var a := TAU * j / sides
		ring.append(at + Vector3(cos(a) * wide, (top + bottom) * 0.5 + sin(a) * (top - bottom) * 0.5, 0.0))
	return ring


## The point [param f] (0..1) along a smooth line through [param points].
static func _bend(points: Array, f: float) -> Vector3:
	var last := points.size() - 1
	var p := clampf(f, 0.0, 1.0) * last
	var i := mini(int(p), last - 1)
	return (points[i] as Vector3).cubic_interpolate(points[i + 1], points[maxi(i - 1, 0)], points[mini(i + 2, last)], p - i)


static func _smooth(points: Array, steps: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var whole := (points.size() - 1) * steps
	for i in whole + 1:
		out.append(_bend(points, float(i) / whole))
	return out


## The smith: gathers vertices, each with the way the shader carries it.
class Smith:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	## CUSTOM0 and CUSTOM1 (see lay() in the shader).
	var a := PackedFloat32Array()
	var b := PackedFloat32Array()
	var ix := PackedInt32Array()
	var part := 0
	var kind := 0
	var tone := 0.5
	## Which flat of a blade: 1 the lit one, 0 the shaded.
	var flat := 1.0
	## The flames' mesh: with UV2.
	var lit := false
	# What the next points are carried by.
	var neck := 0.0
	var head := 0.0
	var phase := 0.0
	var bone := 0.0
	var side := 1.0
	var pivot := Vector3.ZERO
	var fold := 0.0
	var dice := RandomNumberGenerator.new()

	func pt(at: Vector3, nor: Vector3, shade: float, tex: Vector2, bend := 0.0) -> int:
		var mirror := Vector3(side, 1, 1) if kind == ON_WING else Vector3.ONE
		v.append(at * mirror)
		n.append(nor * mirror)
		c.append(Color(clampf(shade, 0.0, 1.0), float(part) / 16.0, float(kind) / 8.0, flat))
		uv.append(tex)
		if lit:
			uv2.append(Vector2.ZERO)
		match kind:
			ON_WING:
				a.append_array([bone, bend, phase, side])
				b.append_array([pivot.x, pivot.y, pivot.z, fold])
			ON_TRUNK:
				a.append_array([neck, head, bend * 0.03, phase])
				b.append_array([0.0, 0.0, 0.0, 0.0])
			ON_CREST:
				a.append_array([neck, head, phase, bend])
				b.append_array([0.0, 0.0, 0.0, 0.0])
			ON_PLUME:
				a.append_array([0.0, 0.0, phase, 0.0])
				b.append_array([0.0, 0.0, 0.0, 0.0])
		return v.size() - 1

	## A triangle, wound to face the way its corners' normals do.
	func tri(i: int, j: int, k: int) -> void:
		var face := (v[j] - v[i]).cross(v[k] - v[i])
		if face.length_squared() < 0.000000000001:
			return
		# Godot's front faces are wound clockwise.
		ix.append_array([i, k, j] if face.dot(n[i] + n[j] + n[k]) > 0.0 else [i, j, k])

	## A skin over closed rings of points. turns[i]: UV.x of the ring; UV.y counts
	## [param cells] round it; [param carry]: how much of the neck's turn a point gets; bones[i]: the wing's bone.
	func loft(rings: Array, tones: Array, turns: PackedFloat32Array, cells: float, carry := Callable(), bones := []) -> void:
		var base := v.size()
		var sides: int = (rings[0] as PackedVector3Array).size() - 1
		for i in rings.size():
			var ring: PackedVector3Array = rings[i]
			var before: PackedVector3Array = rings[maxi(i - 1, 0)]
			var after: PackedVector3Array = rings[mini(i + 1, rings.size() - 1)]
			var mid := Vector3.ZERO
			for j in sides:
				mid += ring[j] / sides
			if not bones.is_empty():
				bone = bones[i]
			for j in sides + 1:
				var round := ring[(j + 1) % sides] - ring[(j - 1 + sides) % sides]
				if round.length_squared() < 0.00000001:
					var near: PackedVector3Array = after if i == 0 else before
					round = near[(j + 1) % sides] - near[(j - 1 + sides) % sides]
				var nor := (after[j] - before[j]).cross(round).normalized()
				var out := ring[j] - mid
				if out.length_squared() < 0.00000001:
					out = (after[j] if i == 0 else before[j]) - mid
				if nor.dot(out) < 0.0:
					nor = -nor
				var id := pt(ring[j], nor, float(tones[mini(i, tones.size() - 1)]), Vector2(turns[i], float(j) / sides * cells))
				if carry.is_valid():
					a[id * 4] = carry.call(ring[j])
		for i in rings.size() - 1:
			for j in sides:
				var p := base + i * (sides + 1) + j
				var q := p + sides + 1
				tri(p, p + 1, q + 1)
				tri(p, q + 1, q)

	## A round limb along [param path].
	func tube(path: Array, radii: Array, sides: int, cells: float) -> void:
		var rings := []
		var turns := PackedFloat32Array()
		for i in path.size():
			var dir := ((path[mini(i + 1, path.size() - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
			var x := (Vector3.UP if absf(dir.y) < 0.9 else Vector3.BACK).cross(dir).normalized()
			var y := dir.cross(x)
			var ring := PackedVector3Array()
			for j in sides + 1:
				var t := TAU * j / sides
				ring.append((path[i] as Vector3) + (x * cos(t) + y * sin(t)) * float(radii[i]))
			rings.append(ring)
			turns.append(float(i) * 2.0)
		loft(rings, [tone], turns, cells)

	## A flat patch on one side of the head.
	func patch(points: Array, at: Vector3, on: float) -> void:
		var base := v.size()
		for p: Vector3 in points:
			pt(at + p * Vector3(on, 1, 1), Vector3(on, 0.1, -0.35).normalized(), tone, Vector2(0.5, 0.5))
		for i in range(1, points.size() - 1):
			tri(base, base + i, base + i + 1)

	## A feather from [param root] along [param dir], its upper face to [param up], bowed by
	## [param bow] at its tip: a flame-shaped leaf folded along its shaft. UV.x 0 on the edges and
	## 1 on the shaft, UV.y root to tip. [param both]: a lower face too.
	func leaf(root: Vector3, dir: Vector3, up: Vector3, long: float, wide: float, bow: Vector3, shade: float, steps: int, both := false) -> void:
		_blade(root, dir, up, long, wide, bow, shade, steps, both, 0.0, func(t: float) -> float: return (0.5 + 0.5 * smoothstep(0.0, 0.42, t)) if t < 0.5 else pow(1.0 - (t - 0.5) / 0.5, 0.62))

	## A sword for a primary: a hidden grip, a small golden guard with a boss, a long straight-edged
	## blade drawn to a point; ground to a ridge on both faces.
	func sword(root: Vector3, dir: Vector3, long: float, bow: Vector3, shade: float, steps: int) -> void:
		var hilt := 0.86
		_blade(root, dir, Vector3.UP, long, 0.15, bow, shade, steps, true, hilt / long, func(t: float) -> float: return lerpf(0.9, 1.0, smoothstep(0.0, 0.7, t)) if t < 0.8 else pow(1.0 - (t - 0.8) / 0.2, 0.9))
		var was := part
		part = GOLD
		var f := hilt / long
		var at := root + dir * hilt + bow * f * f * long * 0.33
		var across := dir.cross(Vector3.UP).normalized()
		tone = 0.9
		tube([at - across * 0.3 + dir * 0.17, at - across * 0.2 + dir * 0.03, at - across * 0.07, at, at + across * 0.07, at + across * 0.2 + dir * 0.03, at + across * 0.3 + dir * 0.17], [0.01, 0.045, 0.045, 0.085, 0.045, 0.045, 0.01], 6, 1.0)
		part = was

	func _blade(root: Vector3, dir: Vector3, up: Vector3, long: float, wide: float, bow: Vector3, shade: float, steps: int, both: bool, from: float, shape: Callable) -> void:
		var faces := [1.0, -1.0] if both else [1.0]
		for turned: float in faces:
			var prev := []
			for i in steps + 1:
				var t := float(i) / steps
				# Closer together towards the tip, where the shape turns.
				t = 1.0 - pow(1.0 - t, 1.25)
				var f := lerpf(from, 1.0, t)
				var here := root + dir * long * f + bow * f * f * long * 0.33
				var on := (dir * long + bow * 2.0 * f * long * 0.33).normalized()
				var across := on.cross(up).normalized()
				var top := across.cross(on).normalized() * turned
				var bend := f * f * long * 0.3
				var now := []
				if i == steps:
					flat = 0.5
					now = [pt(here, top, shade, Vector2(0.0, 1.0), bend)]
				else:
					var half: float = wide * shape.call(t)
					var rise := half * 0.24
					flat = 1.0
					now = [pt(here + across * half, (top + across * 0.55).normalized(), shade, Vector2(0.0, t), bend), pt(here + top * rise, (top + across * 0.55).normalized(), shade, Vector2(1.0, t), bend)]
					flat = 0.0
					now.append_array([pt(here + top * rise, (top - across * 0.55).normalized(), shade, Vector2(1.0, t), bend), pt(here - across * half, (top - across * 0.55).normalized(), shade, Vector2(0.0, t), bend)])
					flat = 1.0
				if i > 0:
					if i == steps:
						tri(prev[0], prev[1], now[0])
						tri(prev[2], prev[3], now[0])
					else:
						for h: int in [0, 2]:
							tri(prev[h], prev[h + 1], now[h + 1])
							tri(prev[h], now[h + 1], now[h])
				prev = now

	## A ribbon the shader turns to the camera, for the crest: [param ways] its direction at each
	## spot, [param left] metres from there to its tip; its eye [param big] times a tail plume's.
	func ribbon(spots: Array[Vector3], ways: Array[Vector3], left: PackedFloat32Array, shape: Callable, sway: float, big: float) -> void:
		var last := spots.size() - 1
		flat = big
		for i in spots.size():
			var f := float(i) / last
			for x: float in [-1.0, 1.0]:
				var id := pt(spots[i], ways[i], 0.95, Vector2(x, f), sway * f * f)
				b[id * 4] = x * float(shape.call(left[i]))
				b[id * 4 + 1] = left[i]
			if i > 0:
				_strip()
		flat = 1.0

	## A tail plume: barbed vane, then the eye (drawn by the shader inside this outline).
	func plume(fan: Vector2, turn: float, long: float, shade: float, steps: int) -> void:
		var vane := steps * 3 / 5
		for i in steps + 1:
			var left := lerpf(long, 1.5, float(i) / vane) if i <= vane else lerpf(1.5, 0.0, float(i - vane) / (steps - vane))
			var f := 1.0 - left / long
			var u := (long - left) / (long - 1.5)
			var half := lerpf(0.08, 0.27, smoothstep(0.05, 0.45, u)) * (1.0 - 0.62 * smoothstep(0.62, 1.0, u)) if left >= 1.5 else 0.45 * minf(minf((1.5 - left) / 0.4 + 0.24, 1.0), left / 0.6 + 0.04)
			_tail_row(fan, turn, long, f, half, Vector2(1.0, f), shade)
			if i > 0:
				_strip()

	func _tail_row(fan: Vector2, turn: float, long: float, f: float, half: float, tex: Vector2, shade := 0.6) -> void:
		for x: float in [-1.0, 1.0]:
			var id := pt(Vector3(x * maxf(half, 0.001), 0.0, f * long), Vector3.UP, shade, Vector2(x * tex.x, tex.y))
			a[id * 4] = fan.x
			a[id * 4 + 1] = fan.y
			a[id * 4 + 2] = turn
			a[id * 4 + 3] = long

	## The last two rows of a ribbon joined, wound for a surface that faces the camera.
	func _strip() -> void:
		var i := v.size() - 4
		ix.append_array([i, i + 3, i + 1, i, i + 2, i + 3])

	## A tongue of flame behind a feather, from [param from] to [param to] of its length.
	func tongue(root: Vector3, dir: Vector3, long: float, bow: Vector3, from: float, to: float, wide: float) -> void:
		var across := dir.cross(Vector3.UP).normalized()
		var seed := dice.randf()
		for i in 7:
			var t := float(i) / 6.0
			var f := lerpf(from, to, t)
			var here := root + dir * long * f + bow * f * f * long * 0.33 + Vector3(0, -0.02, 0)
			for x: float in [-1.0, 1.0]:
				pt(here + across * x * wide * (0.7 + 0.3 * sin(t * PI)), Vector3.UP, seed, Vector2(x, t), f * f * long * 0.3)
			if i > 0:
				_strip()

	## The same behind the end of a plume.
	func trail(fan: Vector2, turn: float, long: float, from: float, to: float, wide: float) -> void:
		for i in 9:
			var t := float(i) / 8.0
			_tail_row(fan, turn, long, lerpf(from, to, t), wide * (0.5 + 0.5 * smoothstep(0.1, 0.6, t)), Vector2(1.0, t))
			if i > 0:
				_strip()

	func ember(at: Vector3, life: float, size: float, on: int) -> void:
		kind = on
		var seed := dice.randf()
		var base := v.size()
		for k: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			pt(at, Vector3.UP, seed, k)
			uv2[uv2.size() - 1] = Vector2(life, size)
		ix.append_array([base, base + 1, base + 2, base, base + 2, base + 3])

	func mesh() -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		arrays[Mesh.ARRAY_NORMAL] = n
		arrays[Mesh.ARRAY_COLOR] = c
		arrays[Mesh.ARRAY_TEX_UV] = uv
		if lit:
			arrays[Mesh.ARRAY_TEX_UV2] = uv2
		arrays[Mesh.ARRAY_CUSTOM0] = a
		arrays[Mesh.ARRAY_CUSTOM1] = b
		arrays[Mesh.ARRAY_INDEX] = ix
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
		return out
