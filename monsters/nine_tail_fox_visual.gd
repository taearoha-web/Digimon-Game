class_name NineTailFoxVisual
extends MonsterVisual
## The nine-tailed fox's body: NineTailFox's mesh, posed here. A pose is a row of channels
## (Ch: how the body leans, where each paw stands, how the tails are carried); a move is a
## few poses played one after the other. Each frame the channels, with the life laid over
## them (breath, blinks, ears, the wave running up the tails, a flinch), become the bones'
## transforms and the nine tails' curves, which the shader draws and part_at reads.

enum Ch { BX, BY, BZ, PITCH, YAW, ROLL, CHEST, CHEST_YAW, NECK, NECK_YAW, HEAD, HEAD_YAW, HEAD_ROLL, JAW, EARS,
	LX, LY, LZ, LP, RX, RY, RZ, RP, HLX, HLY, HLZ, HRX, HRY, HRZ,
	SPREAD, REACH, BACK, WAVE, FWD, LIMP, BLAZE, LID, CHARGE, GROW, SHAKE, COUNT }
const REST := {Ch.HEAD: -10.0, Ch.SPREAD: 1.0, Ch.REACH: 1.0, Ch.BACK: 1.0, Ch.WAVE: 1.0, Ch.GROW: 1.0}
## Angles in degrees (+ is up / to its left), the rest in mesh metres. What a pose leaves out rests.
const POSES := {
	"rest": {},
	# The claw: reared on the hind legs, the right paw high; swept down and across; followed through.
	"claw_up": {Ch.PITCH: 30.0, Ch.BY: -0.5, Ch.BZ: -0.6, Ch.CHEST: 9.0, Ch.CHEST_YAW: -16.0, Ch.NECK: -12.0, Ch.HEAD: -26.0, Ch.HEAD_YAW: 10.0, Ch.JAW: 0.5, Ch.EARS: 0.6,
		Ch.RX: -3.9, Ch.RY: 10.6, Ch.RZ: 1.6, Ch.RP: 58.0, Ch.LX: -0.2, Ch.LY: 4.9, Ch.LZ: 2.0, Ch.LP: -35.0, Ch.SPREAD: 1.06, Ch.REACH: 1.06, Ch.WAVE: 1.3, Ch.BLAZE: 0.7},
	"claw_cut": {Ch.PITCH: 12.0, Ch.BY: -0.7, Ch.BZ: 0.7, Ch.CHEST: 2.0, Ch.CHEST_YAW: 2.0, Ch.NECK: -4.0, Ch.HEAD: -14.0, Ch.JAW: 0.7, Ch.EARS: 0.9,
		Ch.RX: 0.6, Ch.RY: 4.4, Ch.RZ: 5.2, Ch.RP: 25.0, Ch.LX: 0.3, Ch.LY: 1.0, Ch.LZ: 1.6, Ch.SPREAD: 1.1, Ch.REACH: 1.08, Ch.BLAZE: 1.0},
	"claw_end": {Ch.PITCH: -7.0, Ch.BY: -1.0, Ch.BZ: 1.1, Ch.CHEST: -5.0, Ch.CHEST_YAW: 17.0, Ch.NECK: 6.0, Ch.HEAD: -6.0, Ch.HEAD_YAW: -8.0, Ch.JAW: 0.6, Ch.EARS: 0.9,
		Ch.RX: 3.6, Ch.RY: 0.25, Ch.RZ: 3.7, Ch.RP: -8.0, Ch.LX: 0.6, Ch.LZ: 0.4, Ch.SPREAD: 1.12, Ch.REACH: 1.04, Ch.BLAZE: 1.0},
	# The tails: low and braced, all nine standing over it; then they fall one by one.
	"tails_up": {Ch.PITCH: -7.0, Ch.BY: -1.0, Ch.BZ: -0.3, Ch.NECK: 5.0, Ch.HEAD: -4.0, Ch.JAW: 0.25, Ch.EARS: 0.6, Ch.LX: 0.5, Ch.LZ: 0.7, Ch.RX: -0.5, Ch.RZ: 0.7,
		Ch.SPREAD: 0.66, Ch.REACH: 1.32, Ch.BACK: 0.75, Ch.WAVE: 0.55, Ch.BLAZE: 0.8, Ch.CHARGE: 0.6},
	"tails_down": {Ch.PITCH: 2.0, Ch.BY: -1.5, Ch.BZ: -0.2, Ch.NECK: 0.0, Ch.HEAD: -10.0, Ch.JAW: 0.7, Ch.EARS: 1.0, Ch.LX: 0.6, Ch.LZ: 0.8, Ch.RX: -0.6, Ch.RZ: 0.8,
		Ch.SPREAD: 0.7, Ch.REACH: 1.3, Ch.BACK: 0.75, Ch.WAVE: 0.4, Ch.BLAZE: 1.0, Ch.CHARGE: 0.4},
	# The rain: the head thrown back, howling at the sky.
	"rain": {Ch.PITCH: 13.0, Ch.BY: -0.6, Ch.CHEST: 7.0, Ch.CHEST_YAW: 8.0, Ch.NECK: 14.0, Ch.NECK_YAW: 24.0, Ch.HEAD: 24.0, Ch.HEAD_YAW: 20.0, Ch.JAW: 0.9, Ch.EARS: 1.0, Ch.LZ: 0.2, Ch.RZ: 0.2,
		Ch.SPREAD: 0.92, Ch.REACH: 1.12, Ch.WAVE: 1.7, Ch.BLAZE: 0.6, Ch.LID: 0.35, Ch.CHARGE: 0.5},
	"rain_cry": {Ch.PITCH: 16.0, Ch.BY: -0.6, Ch.CHEST: 9.0, Ch.CHEST_YAW: 8.0, Ch.NECK: 16.0, Ch.NECK_YAW: 26.0, Ch.HEAD: 28.0, Ch.HEAD_YAW: 20.0, Ch.JAW: 1.0, Ch.EARS: 1.0, Ch.LZ: 0.2, Ch.RZ: 0.2,
		Ch.SPREAD: 1.0, Ch.REACH: 1.18, Ch.WAVE: 2.0, Ch.BLAZE: 1.0, Ch.LID: 0.35, Ch.CHARGE: 0.7, Ch.SHAKE: 1.0},
	# The beam: crouched, the nine tips round the head, all pointing where it looks.
	"beam": {Ch.PITCH: -6.0, Ch.BY: -1.5, Ch.BZ: -0.9, Ch.NECK: -2.0, Ch.HEAD: 0.0, Ch.JAW: 0.5, Ch.EARS: 0.8, Ch.LX: 0.6, Ch.LZ: 0.9, Ch.RX: -0.6, Ch.RZ: 0.9, Ch.HLX: 0.4, Ch.HRX: -0.4,
		Ch.FWD: 1.0, Ch.WAVE: 0.3, Ch.BLAZE: 1.0, Ch.CHARGE: 0.75},
	"beam_fire": {Ch.PITCH: -3.0, Ch.BY: -1.7, Ch.BZ: -1.7, Ch.NECK: 0.0, Ch.HEAD: 3.0, Ch.JAW: 1.0, Ch.EARS: 1.0, Ch.LX: 0.7, Ch.LZ: 0.9, Ch.RX: -0.7, Ch.RZ: 0.9, Ch.HLX: 0.5, Ch.HRX: -0.5,
		Ch.FWD: 1.0, Ch.WAVE: 0.5, Ch.BLAZE: 1.0, Ch.CHARGE: 1.0, Ch.SHAKE: 0.7},
	# The spirits: tall and wide, the eyes ablaze.
	"spirits": {Ch.PITCH: 7.0, Ch.BY: 0.15, Ch.CHEST: 5.0, Ch.NECK: 8.0, Ch.HEAD: -22.0, Ch.JAW: 0.12, Ch.EARS: -0.3,
		Ch.SPREAD: 1.14, Ch.REACH: 1.2, Ch.BACK: 0.6, Ch.WAVE: 1.9, Ch.BLAZE: 1.0, Ch.CHARGE: 0.7, Ch.GROW: 1.03},
	"spirits_call": {Ch.PITCH: 10.0, Ch.BY: 0.1, Ch.CHEST: 7.0, Ch.NECK: 10.0, Ch.HEAD: -12.0, Ch.JAW: 0.6, Ch.EARS: 0.2,
		Ch.SPREAD: 1.2, Ch.REACH: 1.28, Ch.BACK: 0.55, Ch.WAVE: 2.2, Ch.BLAZE: 1.0, Ch.CHARGE: 0.8, Ch.GROW: 1.05},
	# The moon: sitting up tall, grown with its power, every tail to the sky.
	"moon": {Ch.PITCH: 40.0, Ch.BY: -2.2, Ch.BZ: -0.4, Ch.CHEST: -22.0, Ch.NECK: 9.0, Ch.HEAD: -33.0, Ch.JAW: 0.12, Ch.EARS: -0.4,
		Ch.LX: -0.3, Ch.LZ: -1.3, Ch.RX: 0.3, Ch.RZ: -1.3, Ch.HLX: 0.9, Ch.HLZ: 1.9, Ch.HRX: -0.9, Ch.HRZ: 1.9,
		Ch.SPREAD: 0.6, Ch.REACH: 1.42, Ch.BACK: 0.55, Ch.WAVE: 1.2, Ch.BLAZE: 1.0, Ch.CHARGE: 0.8, Ch.GROW: 1.16},
	"moon_cry": {Ch.PITCH: 44.0, Ch.BY: -2.1, Ch.BZ: -0.4, Ch.CHEST: -33.0, Ch.NECK: -2.0, Ch.HEAD: -11.0, Ch.JAW: 1.1, Ch.EARS: 0.6,
		Ch.LX: -0.3, Ch.LZ: -1.4, Ch.RX: 0.3, Ch.RZ: -1.4, Ch.HLX: 0.9, Ch.HLZ: 1.9, Ch.HRX: -0.9, Ch.HRZ: 1.9,
		Ch.SPREAD: 0.76, Ch.REACH: 1.5, Ch.BACK: 0.45, Ch.WAVE: 2.0, Ch.BLAZE: 1.0, Ch.CHARGE: 1.0, Ch.GROW: 1.2, Ch.SHAKE: 1.0},
	"roar": {Ch.PITCH: 9.0, Ch.BY: -0.5, Ch.BZ: 0.3, Ch.CHEST: 4.0, Ch.NECK: 2.0, Ch.HEAD: -15.0, Ch.JAW: 1.25, Ch.EARS: 1.0, Ch.LX: 0.5, Ch.LZ: 0.5, Ch.RX: -0.5, Ch.RZ: 0.5,
		Ch.SPREAD: 1.12, Ch.REACH: 1.16, Ch.WAVE: 2.2, Ch.BLAZE: 1.0, Ch.CHARGE: 0.5, Ch.GROW: 1.04, Ch.SHAKE: 1.0},
	"roar_in": {Ch.PITCH: -6.0, Ch.BY: -0.9, Ch.BZ: -0.7, Ch.NECK: -10.0, Ch.HEAD: -16.0, Ch.EARS: 0.5, Ch.LID: 0.5, Ch.SPREAD: 0.85, Ch.REACH: 0.95},
	# A quick snap of the jaws at whoever is close.
	"snap_in": {Ch.PITCH: 7.0, Ch.BZ: -0.7, Ch.NECK: 9.0, Ch.HEAD: -8.0, Ch.JAW: 0.8, Ch.EARS: 0.7, Ch.BLAZE: 0.4},
	"snap": {Ch.PITCH: -9.0, Ch.BY: -0.7, Ch.BZ: 1.1, Ch.CHEST: -5.0, Ch.NECK: -12.0, Ch.HEAD: 4.0, Ch.JAW: 0.1, Ch.EARS: 0.9, Ch.BLAZE: 0.6},
	# Asleep in the stone, and the fall: down on its belly, the chin on its paws, the tails spilled.
	"curled": {Ch.BY: -2.9, Ch.PITCH: -4.0, Ch.NECK: -26.0, Ch.HEAD: -8.0, Ch.LID: 1.0, Ch.LZ: 1.6, Ch.RZ: 1.6, Ch.HLX: 0.8, Ch.HRX: -0.8, Ch.HLZ: 0.8, Ch.HRZ: 0.8, Ch.SPREAD: 0.2, Ch.REACH: 0.3, Ch.WAVE: 0.3},
	"sag": {Ch.PITCH: -10.0, Ch.BY: -1.4, Ch.ROLL: 5.0, Ch.NECK: 12.0, Ch.HEAD: 14.0, Ch.HEAD_ROLL: 10.0, Ch.JAW: 0.5, Ch.EARS: 0.8, Ch.LID: 0.5, Ch.LZ: 1.2, Ch.RZ: 0.9, Ch.LIMP: 0.25, Ch.WAVE: 0.6},
	"fallen": {Ch.BY: -3.45, Ch.PITCH: -3.0, Ch.ROLL: 7.0, Ch.CHEST: -8.0, Ch.NECK: -36.0, Ch.HEAD: 38.0, Ch.HEAD_ROLL: 7.0, Ch.HEAD_YAW: 9.0, Ch.EARS: 0.9, Ch.LID: 1.0,
		Ch.LX: 0.9, Ch.LZ: 3.0, Ch.RX: -0.9, Ch.RZ: 2.7, Ch.HLX: 1.5, Ch.HRX: -1.2, Ch.HLZ: 1.4, Ch.HRZ: 1.2, Ch.LIMP: 1.0, Ch.WAVE: 0.12},
}
## How a tail leaves the body and rises: outward, back and the bow of its end, point by point.
const TAIL_OUT := [0.0, 0.09, 0.26, 0.47, 0.68, 0.86, 1.0]
const TAIL_BACK := [0.0, 0.14, 0.215, 0.225, 0.19, 0.14, 0.1]
const TAIL_BOW := [0.0, -0.05, -0.12, -0.13, -0.02, 0.17, 0.38]
const FAN := 103.0
enum Ease { SOFT, IN, OUT, BACK }
## The fall: down in MELT_AFTER seconds, gone MELT_SECS later.
const MELT_AFTER := 1.2
const MELT_SECS := 2.6

var mat: ShaderMaterial
var body_mesh: MeshInstance3D
## Mesh metres to world metres.
var fit := 1.0
var enraged := false
## The move being played ("" at rest).
var move := ""

var _now := PackedFloat32Array()
var _from := PackedFloat32Array()
## Poses still to come: [channels, seconds, Ease].
var _steps: Array = []
var _t := 0.0
var _xf: Array[Transform3D] = []
var _rows := PackedVector4Array()
var _pts := PackedVector4Array()
var _side := PackedVector4Array()
var _size := 1.0
var _breeze := 0.0
var _life := RandomNumberGenerator.new()
var _blink_at := 2.0
var _blink := 0.0
var _ear_at := [1.5, 2.6]
var _ear := [0.0, 0.0]
var _jolt := 0.0
var _jolt_side := 1.0
var _last_yaw := 0.0
var _turn := 0.0
var _step_phase := 0.0
## The strike of each tail: seconds until it falls (INF: none), and how far it is down.
var _fall_in := PackedFloat32Array()
var _down := PackedFloat32Array()
## Each tail's share of its length (they unfurl one by one when it emerges).
var _open := PackedFloat32Array()
## Seconds since it fell (-1: it stands).
var _fallen := -1.0
var _glow_tween: Tween
var _fire_tween: Tween
static var _table := {}


static func make(parent: Node, template: Dictionary) -> NineTailFoxVisual:
	var v := NineTailFoxVisual.new()
	parent.add_child(v)
	v.build(float(template.height))
	return v


func build(target_height: float) -> void:
	if is_instance_valid(model):
		model.free()
	fit = target_height / NineTailFox.HEIGHT
	model = Node3D.new()
	model.name = "NineTailFox"
	add_child(model)
	body_mesh = _body()
	model.add_child(body_mesh)
	mat = body_mesh.material_override as ShaderMaterial
	if GameSettings.world_shadows():
		body_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_ground_offset = 0.0
	_hover = 0.0
	_rest_scale = Vector3.ONE
	height = target_height
	_life.seed = get_instance_id()
	_xf.resize(NineTailFox.BONES)
	_rows.resize(NineTailFox.BONES * 3)
	_pts.resize(NineTailFox.TAILS * NineTailFox.TAIL_PTS)
	_side.resize(NineTailFox.TAILS)
	_fall_in.resize(NineTailFox.TAILS)
	_fall_in.fill(INF)
	_down.resize(NineTailFox.TAILS)
	_open.resize(NineTailFox.TAILS)
	_open.fill(1.0)
	_now = _pose("rest").duplicate()
	_from = _now.duplicate()
	current = "idle"
	_draw(0.0)
	set_process(true)


## The mesh it wears.
func _body() -> MeshInstance3D:
	return NineTailFox.body()


## A pose's channels (made once).
static func _pose(key: String) -> PackedFloat32Array:
	if not _table.has(key):
		var out := PackedFloat32Array()
		out.resize(Ch.COUNT)
		for ch in REST:
			out[ch] = REST[ch]
		for ch in POSES[key]:
			out[ch] = POSES[key][ch]
		_table[key] = out
	return _table[key]


# ---------------------------------------------------------------------------
# What the game asks for
# ---------------------------------------------------------------------------

## Where a part is now, in the world: "mouth", "head", "chest", "paw_l", "paw_r",
## "tail0".."tail8" (the tails' tips; tail i strikes FoxMoves' strip i).
func part_at(part: String) -> Vector3:
	var p := Vector3(0, 7.0, 0)
	if part.begins_with("tail"):
		var i := clampi(int(part.substr(4)), 0, NineTailFox.TAILS - 1) * NineTailFox.TAIL_PTS + NineTailFox.TAIL_PTS - 1
		p = Vector3(_pts[i].x, _pts[i].y, _pts[i].z)
	else:
		match part:
			"mouth": p = _xf[NineTailFox.HEAD] * NineTailFox.MOUTH
			"head": p = _xf[NineTailFox.HEAD] * NineTailFox.HEAD_AT
			"chest": p = _xf[NineTailFox.CHEST] * NineTailFox.CHEST_AT
			"paw_l": p = _xf[NineTailFox.FL_PAW] * (NineTailFox.PIVOT[NineTailFox.FL_PAW] + Vector3(0, -0.4, 1.4))
			"paw_r": p = _xf[NineTailFox.FR_PAW] * (NineTailFox.PIVOT[NineTailFox.FR_PAW] + Vector3(0, -0.4, 1.4))
	if body_mesh == null:
		return p
	return body_mesh.global_transform * p if is_inside_tree() else body_mesh.transform * p


## `n` places scattered over its whole skin as it stands now, in the world (for fire,
## petals or sparks that rise from the body itself).
func skin_points(n: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var marks := NineTailFox.marks()
	var places: PackedVector3Array = marks[0]
	var bones: PackedVector4Array = marks[1]
	var to := body_mesh.global_transform if is_inside_tree() else body_mesh.transform
	for i in n:
		var k := (i * 89) % places.size()
		out.append(to * _place(places[k], bones[k]))
	return out


## Where the shader puts a vertex (the sway aside), in the mesh's space.
func _place(p: Vector3, on: Vector4) -> Vector3:
	if on.w < 0.5:
		return (_xf[int(on.x)] * p).lerp(_xf[int(on.y)] * p, on.z)
	var o := (int(on.w) - 1) * NineTailFox.TAIL_PTS
	var last := NineTailFox.TAIL_PTS - 1
	var x := clampf(p.z / NineTailFox.TAIL_LEN, 0.0, 1.0) * last
	var k := mini(int(x), last - 1)
	var f := x - k
	var a := _pts[o + maxi(k - 1, 0)]
	var b := _pts[o + k]
	var c := _pts[o + k + 1]
	var d := _pts[o + mini(k + 2, last)]
	var at := (b * 2.0 + (c - a) * f + (a * 2.0 - b * 5.0 + c * 4.0 - d) * f * f + (b * 3.0 - a - c * 3.0 + d) * f * f * f) * 0.5
	var way := (c - a) + (a * 2.0 - b * 5.0 + c * 4.0 - d) * 2.0 * f + (b * 3.0 - a - c * 3.0 + d) * 3.0 * f * f
	var dir := Vector3(way.x, way.y + 0.0001, way.z).normalized()
	var side := Vector3(_side[o / NineTailFox.TAIL_PTS].x, _side[o / NineTailFox.TAIL_PTS].y, _side[o / NineTailFox.TAIL_PTS].z)
	side = (side - dir * dir.dot(side)).normalized()
	return Vector3(at.x, at.y, at.z) + (side * p.x + dir.cross(side) * p.y) * at.w + dir * maxf(p.z - NineTailFox.TAIL_LEN, 0.0)


## The body's part of a move (FoxMoves.MOVES): the wind-up over `lead` seconds, held at its
## top until move_release.
func move_windup(kind: String, lead: float) -> void:
	if current == "die" or not POSES.has(_windup_of(kind)):
		return
	move = kind
	_fall_in.fill(INF)
	var top := _windup_of(kind)
	lead = maxf(lead, 0.2)
	match kind:
		"tails", "beam":
			# Nine tails need their time to rise.
			_play([[top, lead * 0.75, Ease.SOFT]])
		"moon":
			_play([["roar_in", minf(lead * 0.18, 0.8), Ease.SOFT], [top, minf(lead * 0.35, 1.6), Ease.SOFT]])
		_:
			_play([[top, minf(lead * 0.6, 1.1), Ease.BACK if kind == "claw" else Ease.SOFT]])


static func _windup_of(kind: String) -> String:
	match kind:
		"claw": return "claw_up"
		"tails": return "tails_up"
	return kind


## The strike of the move wound up (`secs`: how long its blows go on).
func move_release(kind: String, secs := 0.6) -> void:
	if current == "die":
		return
	secs = maxf(secs, 0.1)
	match kind:
		"claw":
			_play([["claw_cut", 0.09, Ease.IN], ["claw_end", 0.09, Ease.OUT], ["claw_end", maxf(0.3, secs - 0.18), Ease.SOFT], ["rest", 0.6, Ease.SOFT]])
		"tails":
			for i in NineTailFox.TAILS:
				_fall_in[i] = maxf(0.0, float(i) * FoxMoves.TAIL_STEP - 0.03)
			_play([["tails_down", 0.12, Ease.OUT], ["tails_down", FoxMoves.TAIL_STEP * 8.0 + 0.55, Ease.SOFT], ["rest", 0.8, Ease.SOFT]])
		"rain":
			_play([["rain_cry", 0.14, Ease.OUT], ["rain_cry", maxf(secs, 0.5), Ease.SOFT], ["rest", 0.8, Ease.SOFT]])
		"beam":
			_play([["beam_fire", 0.1, Ease.OUT], ["beam_fire", maxf(secs, 0.7), Ease.SOFT], ["rest", 0.9, Ease.SOFT]])
		"spirits":
			_play([["spirits_call", 0.2, Ease.OUT], ["spirits_call", maxf(secs, 0.5), Ease.SOFT], ["rest", 0.8, Ease.SOFT]])
		"moon":
			_play([["moon_cry", 0.18, Ease.OUT], ["moon_cry", maxf(secs, 1.0), Ease.SOFT], ["rest", 1.0, Ease.SOFT]])
		_:
			_play([["rest", 0.4, Ease.SOFT]])
	move = kind


func roar() -> void:
	if current == "die":
		return
	move = "roar"
	_fall_in.fill(INF)
	_play([["roar_in", 0.3, Ease.SOFT], ["roar", 0.16, Ease.BACK], ["roar", 1.1, Ease.SOFT], ["rest", 0.6, Ease.SOFT]])


## The last rage: burning eyes, crimson fire along the tails.
func set_enraged(on: bool) -> void:
	if on == enraged:
		return
	enraged = on
	if _fire_tween:
		_fire_tween.kill()
	var from: Variant = mat.get_shader_parameter("rage")
	_fire_tween = create_tween()
	_fire_tween.tween_method(func(k: float) -> void: mat.set_shader_parameter("rage", k), float(from) if from != null else 0.0, 1.0 if on else 0.0, 0.9)


## Coming out of the seal over `secs`, from nothing to its full size: it swells up curled
## and asleep, then stands, opens its eyes and unfurls its tails one by one.
func emerge(secs: float) -> void:
	secs = maxf(secs, 0.3)
	current = "idle"
	busy_until = 0
	_now = _pose("curled").duplicate()
	_now[Ch.GROW] = 0.02
	_open.fill(0.05)
	move = "emerge"
	_play([["curled", secs * 0.35, Ease.BACK], ["roar_in", secs * 0.25, Ease.SOFT], ["spirits", secs * 0.25, Ease.BACK], ["rest", secs * 0.15 + 0.4, Ease.SOFT]])
	var t := create_tween().set_parallel(true)
	for i in NineTailFox.TAILS:
		# From the two ends to the middle one.
		var late := (1.0 - absf(float(i) - 4.0) / 4.0) * 0.3 + 0.35
		t.tween_method(func(k: float) -> void: _open[i] = k, 0.05, 1.0, secs * 0.35).set_delay(secs * late).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ---------------------------------------------------------------------------
# What Mob asks for (MonsterVisual)
# ---------------------------------------------------------------------------

func play(key: String, _speed := 1.0) -> void:
	if Time.get_ticks_msec() >= busy_until:
		current = key


func action(key: String, lock_ms := 450, _speed := 1.0) -> void:
	if mat == null or current == "die":
		return
	match key:
		"hurt":
			# A whole crowd hits it: a flinch never breaks a move, nor piles up.
			if _jolt < 0.25:
				_jolt = 1.0 if move == "" else 0.4
				_jolt_side = -_jolt_side
		"die":
			hold(key)
		_:
			if move == "":
				busy_until = Time.get_ticks_msec() + lock_ms
				move = "attack"
				var secs := clampf(float(lock_ms) / 1000.0, 0.35, 1.0)
				_play([["snap_in", secs * 0.4, Ease.SOFT], ["snap", secs * 0.18, Ease.IN], ["snap", secs * 0.15, Ease.SOFT], ["rest", secs * 0.5, Ease.SOFT]])


func hold(key: String) -> void:
	busy_until = Time.get_ticks_msec() + 3_600_000
	current = key
	if key == "die" and mat != null:
		set_enraged(false)
		_fall_in.fill(INF)
		_open.fill(1.0)
		move = "die"
		_play([["sag", 0.3, Ease.SOFT], ["fallen", 0.6, Ease.IN]])
		# It lies a moment, then burns away into foxfire (FoxFx.fall draws the fire).
		_fallen = 0.0


func flash(color := Color(1, 1, 1), duration := 0.16) -> void:
	# A crowd's blows never stop: one flash at a time, or the fox would only be white.
	if mat == null or (_glow_tween != null and _glow_tween.is_running()):
		return
	mat.set_shader_parameter("glow_color", color)
	_glow_tween = create_tween()
	_glow_tween.tween_method(func(k: float) -> void: mat.set_shader_parameter("glow", k), 0.28, 0.0, maxf(duration, 0.05))


## A cast of the common bosses (BossCast) wears the nearest move of the fox's own.
func cast_body(_pose: String) -> Dictionary:
	return {"lean": 0.0, "lift": 0.0, "sx": 1.0, "sy": 1.0}


func _cast_clip_windup(secs: float, _hold: float, clip: String) -> void:
	_cast_clip = clip
	move_windup(_cast_move(), secs)


func _cast_clip_release(secs: float) -> void:
	if _cast_clip != "":
		_cast_clip = ""
		move_release(_cast_move(), secs)


func _cast_move() -> String:
	return "beam" if _cast_pose == "crouch" else ("rain" if _cast_pose == "raise" else "claw")


func cast_release(secs := 0.45) -> void:
	if casting:
		casting = false
		_cast_clip_release(secs)


func cast_cancel() -> void:
	var was := _cast_clip != ""
	super.cast_cancel()
	if was and current != "die":
		stop_move()


## Lets go of the move at once and goes back to rest (the fight stopped it).
func stop_move() -> void:
	if current == "die":
		return
	_fall_in.fill(INF)
	_play([["rest", 0.35, Ease.SOFT]])


func cast_glow(color: Color, amount: float) -> void:
	if mat == null or (_glow_tween != null and _glow_tween.is_running()):
		return
	mat.set_shader_parameter("glow_color", color)
	mat.set_shader_parameter("glow", clampf(amount, 0.0, 1.0) * 0.3)


func cast_point(part: String) -> Vector3:
	var p := part_at("mouth" if part == "mouth" else "chest")
	return global_transform.affine_inverse() * p if is_inside_tree() else p


# ---------------------------------------------------------------------------
# The clock
# ---------------------------------------------------------------------------

func _play(steps: Array) -> void:
	_steps = steps
	_from = _now.duplicate()
	_t = 0.0


func _process(delta: float) -> void:
	if model == null or mat == null or has_meta("freeze_expression"):
		return
	_draw(minf(delta, 0.1))
	if _fallen >= 0.0:
		_burn_away(delta)


## The fall's last part. The burning shader is only worn while it burns.
func _burn_away(delta: float) -> void:
	_fallen += delta
	var k := clampf((_fallen - MELT_AFTER) / MELT_SECS, 0.0, 1.0)
	if k > 0.0 and mat.shader != NineTailFox.MELT:
		mat.shader = NineTailFox.MELT
	mat.set_shader_parameter("melt", k)
	body_mesh.visible = k < 1.0


func _advance(delta: float) -> void:
	if _steps.is_empty():
		return
	_t += delta
	while not _steps.is_empty():
		var step: Array = _steps[0]
		var goal := _pose(step[0])
		var secs := maxf(float(step[1]), 0.001)
		if _t < secs:
			var k := _t / secs
			match int(step[2]):
				Ease.IN: k = k * k * k
				Ease.OUT: k = 1.0 - pow(1.0 - k, 3.0)
				Ease.BACK: k = 1.0 + 2.2 * pow(k - 1.0, 3.0) + 1.2 * pow(k - 1.0, 2.0)
				_: k = k * k * (3.0 - 2.0 * k)
			for i in Ch.COUNT:
				_now[i] = lerpf(_from[i], goal[i], k)
			return
		_t -= secs
		_now = goal.duplicate()
		_from = goal.duplicate()
		_steps.pop_front()
	if move != "" and _at_rest():
		move = ""


func _at_rest() -> bool:
	return _now == _pose("rest")


# ---------------------------------------------------------------------------
# The pose
# ---------------------------------------------------------------------------

static func _bend(parent: Transform3D, pivot: Vector3, turn: Basis) -> Transform3D:
	var b := parent.basis * turn
	return Transform3D(b, parent * pivot - b * pivot)


static func _turn_by(up: float, left: float, over := 0.0) -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(-up), deg_to_rad(left), deg_to_rad(over)))


static func _frame(dir: Vector3, side: Vector3) -> Basis:
	var x := (side - dir * side.dot(dir)).normalized()
	return Basis(x, dir, x.cross(dir))


## A leg from its hip (on `parent`) to the ankle at `foot`: the knee bends the way it does at
## rest; a paw out of reach stretches the leg a little.
func _limb(bone: int, parent: Transform3D, foot: Vector3, paw_up: float) -> void:
	var hip := NineTailFox.PIVOT[bone]
	var knee := NineTailFox.PIVOT[bone + 1]
	var ankle := NineTailFox.PIVOT[bone + 2]
	var l1 := hip.distance_to(knee)
	var l2 := knee.distance_to(ankle)
	var from := parent * hip
	var way := foot - from
	var far := maxf(way.length(), 0.01)
	var reach := (l1 + l2) * 0.998
	var pull := maxf(1.0, far / reach)
	way /= far
	l1 *= pull
	l2 *= pull
	var along := (l1 * l1 - l2 * l2 + far * far) / (2.0 * far)
	along = clampf(along, -l1, l1)
	var hint := parent.basis * Vector3(0, 0, -1.0 if bone < NineTailFox.HL else 1.0)
	hint = (hint - way * hint.dot(way)).normalized()
	var bent := from + way * along + hint * sqrt(maxf(l1 * l1 - along * along, 0.0))
	var side := parent.basis.x
	var upper := _frame((bent - from).normalized(), side) * Basis.from_scale(Vector3(1, pull, 1)) * _frame((knee - hip).normalized(), Vector3.RIGHT).transposed()
	var lower := _frame((foot - bent).normalized(), side) * Basis.from_scale(Vector3(1, pull, 1)) * _frame((ankle - knee).normalized(), Vector3.RIGHT).transposed()
	_xf[bone] = Transform3D(upper, from - upper * hip)
	_xf[bone + 1] = Transform3D(lower, bent - lower * knee)
	var paw := _turn_by(paw_up, 0.0)
	_xf[bone + 2] = Transform3D(paw, foot - paw * ankle)


func _draw(delta: float) -> void:
	_advance(delta)
	_breeze += delta
	_liven(delta)
	var c := _carried()
	var breath := sin(_breeze * 1.7)
	var calm := 1.0 - c[Ch.LIMP] * 0.7
	var shake := c[Ch.SHAKE]
	var s1 := sin(_breeze * 47.0) * shake
	var s2 := sin(_breeze * 39.0 + 1.0) * shake
	var hit := _jolt * _jolt
	# The spine.
	var hip := NineTailFox.PIVOT[NineTailFox.HIP] + Vector3(c[Ch.BX] + s1 * 0.05, c[Ch.BY] + breath * 0.07 * calm, c[Ch.BZ] - hit * 0.35)
	var turn := _turn_by(c[Ch.PITCH] + hit * 2.0, c[Ch.YAW], c[Ch.ROLL])
	var root := Transform3D(turn, hip - turn * NineTailFox.PIVOT[NineTailFox.HIP])
	_xf[NineTailFox.HIP] = root
	var chest := _bend(root, NineTailFox.PIVOT[NineTailFox.CHEST], _turn_by(c[Ch.CHEST] + breath * 0.9 * calm, c[Ch.CHEST_YAW]))
	_xf[NineTailFox.CHEST] = chest
	var look := sin(_breeze * 0.43) * 4.0 * calm * (1.0 if move == "" else 0.25)
	var neck := _bend(chest, NineTailFox.PIVOT[NineTailFox.NECK], _turn_by(c[Ch.NECK] + sin(_breeze * 1.7 - 0.6) * 1.1 * calm + hit * 5.0, c[Ch.NECK_YAW] + look - _turn * 5.0))
	_xf[NineTailFox.NECK] = neck
	var head := _bend(neck, NineTailFox.PIVOT[NineTailFox.HEAD], _turn_by(c[Ch.HEAD] + sin(_breeze * 1.7 - 1.1) * 1.4 * calm + hit * 7.0 + s1 * 1.4, c[Ch.HEAD_YAW] + look * 0.6 - _turn * 6.0 + s2 * 1.6,
		c[Ch.HEAD_ROLL] + sin(_breeze * 0.61) * 2.2 * calm + hit * 6.0 * _jolt_side))
	_xf[NineTailFox.HEAD] = head
	_xf[NineTailFox.JAW] = _bend(head, NineTailFox.PIVOT[NineTailFox.JAW], _turn_by(-34.0 * c[Ch.JAW] - s1 * 1.5, 0.0))
	for k in 2:
		var side := 1.0 if k == 0 else -1.0
		var twitch := sin(float(_ear[k]) * TAU * 2.0) * float(_ear[k]) * 13.0
		var ear := _turn_by(34.0 * c[Ch.EARS] + hit * 12.0 + sin(_breeze * 0.9 + side) * 1.5, side * (twitch - 10.0 * c[Ch.EARS]), side * (-9.0 * c[Ch.EARS] - twitch * 0.5))
		_xf[NineTailFox.EAR_L + k] = _bend(head, NineTailFox.PIVOT[NineTailFox.EAR_L + k], ear)
	# The legs, from where the paws stand. Turning on the spot, it steps.
	var walk := clampf(absf(_turn) * 1.6, 0.0, 1.0)
	_step_phase += delta * 9.0 * walk
	for leg: Array in [[NineTailFox.FL, chest, Ch.LX, 0.0], [NineTailFox.FR, chest, Ch.RX, PI], [NineTailFox.HL, root, Ch.HLX, PI], [NineTailFox.HR, root, Ch.HRX, 0.0]]:
		var bone: int = leg[0]
		var ch: int = leg[2]
		var foot := NineTailFox.PIVOT[bone + 2] + Vector3(c[ch], c[ch + 1], c[ch + 2]) + _tread(bone, float(leg[3]), walk)
		_limb(bone, leg[1], foot, c[ch + 3] if bone < NineTailFox.HL else 0.0)
	for b in NineTailFox.BONES:
		var t := _xf[b]
		_rows[b * 3] = Vector4(t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x)
		_rows[b * 3 + 1] = Vector4(t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y)
		_rows[b * 3 + 2] = Vector4(t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z)
	_draw_tails(delta, root)
	_size = maxf(c[Ch.GROW], 0.01)
	body_mesh.scale = Vector3.ONE * fit * _size
	mat.set_shader_parameter("breeze", _breeze)
	mat.set_shader_parameter("bones", _rows)
	mat.set_shader_parameter("tail_pts", _pts)
	mat.set_shader_parameter("tail_side", _side)
	mat.set_shader_parameter("blink", clampf(maxf(_blink, c[Ch.LID]), 0.0, 1.0))
	mat.set_shader_parameter("blaze", maxf(c[Ch.BLAZE], 0.75 if enraged else 0.0))
	mat.set_shader_parameter("charge", c[Ch.CHARGE])


## The channels as they are drawn now (a body that runs lays its gait over the pose).
func _carried() -> PackedFloat32Array:
	return _now


## How far a paw is off its place: lifted in turn as it steps round on the spot.
func _tread(_bone: int, beat: float, walk: float) -> Vector3:
	return Vector3(0, maxf(0.0, sin(_step_phase + beat)) * 0.75 * walk, 0)


## Blinks, twitching ears, the flinch dying away, the drag of a turn.
func _liven(delta: float) -> void:
	_jolt = maxf(0.0, _jolt - delta * 4.5)
	if current != "die":
		_blink_at -= delta
		if _blink_at < 0.0:
			_blink_at = _life.randf_range(2.2, 5.5) if _life.randf() > 0.2 else 0.3
		_blink = clampf(1.0 - absf(_blink_at - 0.09) / 0.09, 0.0, 1.0)
	for k in 2:
		_ear[k] = maxf(0.0, float(_ear[k]) - delta * 2.4)
		_ear_at[k] = float(_ear_at[k]) - delta
		if float(_ear_at[k]) < 0.0:
			_ear_at[k] = _life.randf_range(1.8, 6.0)
			_ear[k] = 1.0
	if is_inside_tree() and delta > 0.0:
		var yaw := global_rotation.y
		var rate := clampf(angle_difference(_last_yaw, yaw) / delta, -2.5, 2.5)
		_last_yaw = yaw
		_turn = lerpf(_turn, rate, 1.0 - exp(-6.0 * delta))


## The nine curves: the crown they are carried in, bent toward the beam's ring, a strike or
## the ground, with the wave running up each one in its own time.
func _draw_tails(delta: float, root: Transform3D) -> void:
	var c := _carried()
	var lean := Basis.IDENTITY.slerp(root.basis.orthonormalized(), 0.35)
	var from := root * NineTailFox.TAIL_ROOT
	var wave := c[Ch.WAVE]
	var fwd := smoothstep(0.0, 1.0, clampf(c[Ch.FWD], 0.0, 1.0))
	var limp := clampf(c[Ch.LIMP], 0.0, 1.0)
	var last := NineTailFox.TAIL_PTS - 1
	for i in NineTailFox.TAILS:
		_strike(i, delta)
		var f := (float(i) - 4.0) / 4.0
		var a := deg_to_rad(FAN * f * c[Ch.SPREAD])
		var out := lean * Vector3(sin(a), cos(a), 0)
		var side := lean * Vector3(cos(a), -sin(a), 0)
		var back := lean * Vector3.FORWARD
		var base := from + out * 0.6
		var long := NineTailFox.TAIL_LEN * c[Ch.REACH] * (1.2 - 0.18 * absf(f) - (0.06 if i % 2 == 1 else 0.0)) * _open[i]
		var bow := -f * 0.8 + (0.2 if i % 2 == 0 else -0.2)
		var ph := float(i) * 0.95
		var slam := _down[i]
		var across := side
		# The beam's ring and the strip this tail strikes.
		var ra := deg_to_rad(116.0 * f)
		var ring := Vector3(sin(ra), cos(ra), 0)
		var sa := (float(i) - 4.0) * TAU / 13.0
		var to := Vector3(sin(sa), 0, cos(sa))
		var land := to * 17.5 + Vector3(0, 0.9, 0)
		var arch := lerpf(10.5, 5.0, absf(f))
		var flat := deg_to_rad(108.0 * f)
		if fwd > 0.0:
			across = across.lerp(Vector3(cos(ra), -sin(ra), 0), fwd)
		if slam > 0.0:
			across = across.lerp(Vector3(cos(sa), 0, -sin(sa)), slam)
		if limp > 0.0:
			across = across.lerp(Vector3(-cos(flat), 0, -sin(flat)), limp)
		for k in NineTailFox.TAIL_PTS:
			var u := float(k) / float(last)
			var w := pow(u, 1.5) * wave
			var p := base + (out * float(TAIL_OUT[k]) + back * float(TAIL_BACK[k]) * c[Ch.BACK] + side * float(TAIL_BOW[k]) * bow) * long
			p += side * sin(_breeze * 1.55 - u * 3.4 + ph) * 0.95 * w + back * sin(_breeze * 1.2 - u * 2.8 + ph * 1.3) * 0.9 * w
			p.x += _turn * 1.6 * u * u
			if fwd > 0.0:
				p = _swing(base, p, _ring_pt(k, base, ring) + ring * sin(_breeze * 2.6 + ph - u * 3.0) * 0.5 * u * wave, fwd)
			if slam > 0.0:
				var g := base.lerp(land, pow(u, 1.15))
				g.y += arch * 4.0 * u * (1.0 - u) * lerpf(1.0, 0.75, u)
				p = _swing(base, p, g, slam)
			if limp > 0.0:
				var g := Vector3(sin(flat), 0, -cos(flat)) * (3.5 + 11.0 * u) + Vector3(-cos(flat), 0, -sin(flat)) * sin(u * 4.0 + ph) * 1.3 * u
				g.y = lerpf(base.y, 1.0 - 0.35 * u, smoothstep(0.0, 0.4, u))
				p = p.lerp(g if k > 0 else base, limp)
			# Never under the court, thick as it is there.
			p.y = maxf(p.y, 0.5 + 1.2 * sin(PI * u))
			_pts[i * NineTailFox.TAIL_PTS + k] = Vector4(p.x, p.y, p.z, clampf(_open[i], 0.05, 1.0) * lerpf(1.0, 0.92, slam))
		_side[i] = Vector4(across.x, across.y, across.z, maxf(slam, c[Ch.CHARGE] * 0.6))


## Point `k` of a tail curled round the head, its tip pointing forward.
static func _ring_pt(k: int, base: Vector3, ring: Vector3) -> Vector3:
	const R := [0.0, 4.0, 8.0, 10.2, 10.2, 8.8, 7.0]
	const Z := [0.0, -8.0, -7.4, -4.4, -0.4, 3.4, 6.8]
	return base if k == 0 else Vector3(0, 8.4, Z[k]) + ring * float(R[k])


## From `a` to `b` round `base` (a tail swings, it does not cut through the body).
static func _swing(base: Vector3, a: Vector3, b: Vector3, k: float) -> Vector3:
	var from := a - base
	var to := b - base
	if from.length_squared() < 0.01 or to.length_squared() < 0.01:
		return a.lerp(b, k)
	return base + from.slerp(to, clampf(k, 0.0, 1.0))


## Tail `i`'s strike: down in a tenth of a second, still for a moment, back up.
func _strike(i: int, delta: float) -> void:
	if _fall_in[i] == INF:
		_down[i] = maxf(0.0, _down[i] - delta * 3.0)
		return
	_fall_in[i] -= delta
	var t := -_fall_in[i]
	if t < 0.0:
		_down[i] = 0.0
	elif t < 0.11:
		_down[i] = pow(t / 0.11, 1.6)
	elif t < 0.5:
		_down[i] = 1.0
	elif t < 1.25:
		var k := (t - 0.5) / 0.75
		_down[i] = 1.0 - k * k * (3.0 - 2.0 * k)
	else:
		_fall_in[i] = INF
		_down[i] = 0.0
