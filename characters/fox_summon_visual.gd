class_name FoxSummonVisual
extends NineTailFoxVisual
## The summoned nine-tailed fox's body (อัญเชิญจิ้งจอกเก้าหาง): the world boss's own mesh, paint
## and poses (NineTailFoxVisual) at the size of a person. The boss is rooted to its court;
## this one runs: a gait worked out from how fast it really moves (a trot, then a gallop, the
## nine tails streaming behind it), the leap it comes in with, and its own way of leaving.
## One draw. Far from the camera it is posed on every second or fourth frame.

## The paws' reach fore and aft (mesh metres) and the share of a stride they are down.
const STRIDE := 3.1
const STANCE := 0.42
## When each leg comes down in a stride: trotting (crosswise) and galloping (hind legs, then fore).
const TROT := {NineTailFox.FL: 0.0, NineTailFox.FR: 0.5, NineTailFox.HL: 0.5, NineTailFox.HR: 0.0}
const GALLOP := {NineTailFox.FL: 0.52, NineTailFox.FR: 0.64, NineTailFox.HL: 0.0, NineTailFox.HR: 0.12}
## Farther than this from the camera it is posed every second frame, then every fourth.
const FAR := 24.0
const FARTHER := 40.0
## Its own poses (NineTailFoxVisual.POSES holds the boss's).
const OWN := {
	"leap_up": {Ch.PITCH: 24.0, Ch.BY: 0.8, Ch.CHEST: 4.0, Ch.NECK: -8.0, Ch.HEAD: -20.0, Ch.JAW: 0.6, Ch.EARS: 0.9, Ch.LX: 0.2, Ch.LY: 3.4, Ch.LZ: 3.6, Ch.LP: 30.0, Ch.RX: -0.2, Ch.RY: 4.2, Ch.RZ: 2.8, Ch.RP: 30.0,
		Ch.HLY: 0.5, Ch.HLZ: -3.2, Ch.HRY: 0.8, Ch.HRZ: -2.5, Ch.SPREAD: 0.5, Ch.REACH: 1.1, Ch.BACK: 2.4, Ch.WAVE: 0.6, Ch.BLAZE: 0.8, Ch.CHARGE: 0.6},
	"leap_down": {Ch.PITCH: -20.0, Ch.BY: 0.9, Ch.CHEST: -4.0, Ch.NECK: 10.0, Ch.HEAD: 6.0, Ch.JAW: 0.7, Ch.EARS: 1.0, Ch.LX: 0.4, Ch.LY: 0.4, Ch.LZ: 2.4, Ch.RX: -0.4, Ch.RY: 0.9, Ch.RZ: 3.0,
		Ch.HLY: 3.4, Ch.HLZ: -1.0, Ch.HRY: 3.8, Ch.HRZ: -0.6, Ch.SPREAD: 0.6, Ch.REACH: 1.15, Ch.BACK: 2.0, Ch.WAVE: 0.5, Ch.BLAZE: 1.0, Ch.CHARGE: 0.8},
	"landed": {Ch.PITCH: -9.0, Ch.BY: -2.2, Ch.BZ: 0.5, Ch.CHEST: -5.0, Ch.NECK: 12.0, Ch.HEAD: -4.0, Ch.JAW: 0.4, Ch.EARS: 0.9, Ch.LX: 1.0, Ch.LZ: 1.5, Ch.RX: -1.0, Ch.RZ: 1.5, Ch.HLX: 0.8, Ch.HLZ: 1.2, Ch.HRX: -0.8, Ch.HRZ: 1.2,
		Ch.SPREAD: 0.45, Ch.REACH: 1.0, Ch.BACK: 1.8, Ch.WAVE: 0.5, Ch.BLAZE: 1.0, Ch.CHARGE: 0.8},
	"opened": {Ch.PITCH: 11.0, Ch.BY: 0.1, Ch.CHEST: 8.0, Ch.NECK: 9.0, Ch.HEAD: -16.0, Ch.JAW: 1.15, Ch.EARS: 0.6, Ch.LX: 0.4, Ch.LZ: 0.3, Ch.RX: -0.4, Ch.RZ: 0.3,
		Ch.SPREAD: 1.14, Ch.REACH: 1.36, Ch.BACK: 0.5, Ch.WAVE: 1.5, Ch.BLAZE: 1.0, Ch.CHARGE: 1.0, Ch.GROW: 1.06, Ch.SHAKE: 0.5},
	# Its farewell: head low, eyes shut.
	"bow": {Ch.PITCH: -8.0, Ch.BY: -0.8, Ch.BZ: -0.4, Ch.NECK: -22.0, Ch.HEAD: -22.0, Ch.EARS: 0.3, Ch.LID: 1.0, Ch.LZ: 1.0, Ch.RZ: 1.0, Ch.SPREAD: 0.8, Ch.REACH: 0.95, Ch.WAVE: 0.8, Ch.CHARGE: 0.4},
}
## Leaving: the bow (or the fall) and then the burning away, in seconds.
const BOW_AFTER := 0.35
const FALL_AFTER := 0.75
const BURN_SECS := 1.0

## 0 it stands, 1 it runs; 0 a trot, 1 a gallop.
var gait := 0.0
var gallop := 0.0
## Its speed over the ground, m/s.
var pace := 0.0

var _phase := 0.0
var _was := Vector3.INF
var _shown := PackedFloat32Array()
var _burn_after := BOW_AFTER
var _owed := 0.0
var _frame_n := 0


static func make_summon(parent: Node, p_height: float) -> FoxSummonVisual:
	for key in OWN:
		_own_pose(key)
	var v := FoxSummonVisual.new()
	parent.add_child(v)
	v.build(p_height)
	return v


static func _own_pose(key: String) -> void:
	if _table.has(key):
		return
	var out := _pose("rest").duplicate()
	for ch in OWN[key]:
		out[ch] = OWN[key][ch]
	_table[key] = out


## A person-sized fox never needs the giant's mesh: the lighter one always.
func _body() -> MeshInstance3D:
	return NineTailFox.body(true)


func skin_points(n: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var marks := NineTailFox.marks(true)
	var places: PackedVector3Array = marks[0]
	var bones: PackedVector4Array = marks[1]
	var to := body_mesh.global_transform if is_inside_tree() else body_mesh.transform
	for i in n:
		var k := (i * 89) % places.size()
		out.append(to * _place(places[k], bones[k]))
	return out


# --- What it does --------------------------------------------------------------------------

## The leap out of its gate: `secs` in the air, then the landing.
func leap(secs: float) -> void:
	current = "idle"
	busy_until = 0
	move = "leap"
	_fall_in.fill(INF)
	_now = _pose("leap_up").duplicate()
	_open.fill(0.55)
	_play([["leap_up", secs * 0.45, Ease.SOFT], ["leap_down", secs * 0.55, Ease.SOFT]])


## Down with all its weight; then it stands up and its nine tails open one by one.
func land(open_secs: float) -> void:
	move = "leap"
	_play([["landed", 0.07, Ease.OUT], ["landed", 0.2, Ease.SOFT], ["opened", 0.3, Ease.BACK], ["opened", maxf(open_secs - 0.55, 0.2), Ease.SOFT], ["rest", 0.4, Ease.SOFT]])
	var t := create_tween().set_parallel(true)
	for i in NineTailFox.TAILS:
		t.tween_method(func(k: float) -> void: _open[i] = k, 0.55, 1.0, 0.3).set_delay(0.18 + 0.035 * absf(float(i) - 4.0)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Its time is over ([param fell]: it was beaten): it bows, or falls, and burns away into
## foxfire. Returns the seconds this takes.
func depart(fell: bool) -> float:
	if current == "die":
		return maxf(_burn_after + BURN_SECS - _fallen, 0.0)
	_burn_after = FALL_AFTER if fell else BOW_AFTER
	busy_until = Time.get_ticks_msec() + 3_600_000
	current = "die"
	move = "die"
	_fall_in.fill(INF)
	_open.fill(1.0)
	if fell:
		_play([["sag", 0.2, Ease.SOFT], ["fallen", 0.4, Ease.IN]])
	else:
		_play([["bow", 0.35, Ease.SOFT]])
	_fallen = 0.0
	return _burn_after + BURN_SECS


func hold(key: String) -> void:
	if key == "die":
		depart(true)
		return
	super.hold(key)


func _burn_away(delta: float) -> void:
	_fallen += delta
	var k := clampf((_fallen - _burn_after) / BURN_SECS, 0.0, 1.0)
	if k > 0.0 and mat.shader != NineTailFox.MELT:
		mat.shader = NineTailFox.MELT
	mat.set_shader_parameter("melt", k)
	body_mesh.visible = k < 1.0


# --- The clock -----------------------------------------------------------------------------

func _process(delta: float) -> void:
	_owed += delta
	_frame_n += 1
	if _frame_n % _every() != 0:
		return
	super._process(_owed)
	_owed = 0.0


## Every how many frames it is posed: always near the camera and while it does a move.
func _every() -> int:
	if move != "" or not is_inside_tree():
		return 1
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return 1
	var d := camera.global_position.distance_to(global_position)
	return 1 if d < FAR else (2 if d < FARTHER else 4)


# --- The gait ------------------------------------------------------------------------------

func _liven(delta: float) -> void:
	super._liven(delta)
	_shown = _now
	if delta <= 0.0 or not is_inside_tree():
		return
	var at := global_position
	var gone := Vector2(at.x - _was.x, at.z - _was.z).length() / delta if _was.is_finite() else 0.0
	_was = at
	# (A jump over the map is no run.)
	pace = lerpf(pace, gone if gone < 30.0 else pace, 1.0 - exp(-14.0 * delta))
	var free := move == "" or move == "attack"
	gait = move_toward(gait, clampf(pace / 1.6, 0.0, 1.0) if free else 0.0, delta * 7.0)
	gallop = move_toward(gallop, smoothstep(2.6, 4.6, pace), delta * 5.0)
	if gait <= 0.001:
		_phase = 0.0
		return
	var reach := 2.0 * STRIDE / STANCE * fit * global_basis.get_scale().x
	_phase = fposmod(_phase + delta * clampf(pace / maxf(reach, 0.01), 0.4, 4.2), 1.0)
	_shown = _now.duplicate()
	var go := gait * gallop
	var up := sin(TAU * (_phase - 0.12))
	_shown[Ch.BY] += gait * (0.12 * absf(sin(TAU * _phase * 2.0)) * (1.0 - gallop) - 0.35) + go * 0.75 * cos(TAU * (_phase - 0.47))
	_shown[Ch.PITCH] += go * (8.0 * up - 2.0)
	_shown[Ch.CHEST] += go * -7.0 * sin(TAU * (_phase - 0.02))
	_shown[Ch.NECK] += -9.0 * go - go * 3.0 * up
	_shown[Ch.HEAD] += 7.0 * go - go * 4.0 * up
	_shown[Ch.EARS] += 0.65 * go
	_shown[Ch.SPREAD] *= 1.0 - 0.35 * go
	_shown[Ch.WAVE] *= 1.0 + 0.4 * go


func _carried() -> PackedFloat32Array:
	return _shown if not _shown.is_empty() else _now


func _tread(bone: int, beat: float, walk: float) -> Vector3:
	var turn := super._tread(bone, beat, walk) * (1.0 - gait)
	if gait <= 0.001:
		return turn
	var u := fposmod(_phase - lerpf(float(TROT[bone]), float(GALLOP[bone]), gallop), 1.0)
	var far := STRIDE * lerpf(0.72, 1.0, gallop)
	if u < STANCE:
		return turn + Vector3(0, 0, lerpf(far, -far, u / STANCE)) * gait
	var v := (u - STANCE) / (1.0 - STANCE)
	return turn + Vector3(0, sin(PI * v) * lerpf(1.3, 2.3, gallop), lerpf(-far, far, v * v * (3.0 - 2.0 * v))) * gait


## Running, the nine tails stream behind it, one over the other.
func _draw_tails(delta: float, root: Transform3D) -> void:
	super._draw_tails(delta, root)
	var k := gait * gallop * 0.82
	if k < 0.01:
		return
	var from := root * NineTailFox.TAIL_ROOT
	var last := NineTailFox.TAIL_PTS - 1
	for i in NineTailFox.TAILS:
		var f := (float(i) - 4.0) / 4.0
		var o := i * NineTailFox.TAIL_PTS
		var base := Vector3(_pts[o].x, _pts[o].y, _pts[o].z)
		var tall := (3.4 - 3.0 * f * f) + (0.9 if i % 2 == 0 else -0.4)
		for p in range(1, NineTailFox.TAIL_PTS):
			var u := float(p) / float(last)
			var at := Vector3(f * 7.4 * u * (1.0 - 0.18 * u), tall * sin(PI * 0.62 * u) + 0.9 * sin(_breeze * 8.0 - u * 4.2 + float(i) * 0.9) * u, -NineTailFox.TAIL_LEN * 1.02 * u)
			at.x += 0.7 * sin(_breeze * 6.4 - u * 3.6 + float(i) * 1.4) * u - _turn * 2.4 * u * u
			var was := Vector3(_pts[o + p].x, _pts[o + p].y, _pts[o + p].z)
			var to := _swing(base, was, from + at, k)
			_pts[o + p] = Vector4(to.x, maxf(to.y, 0.8), to.z, _pts[o + p].w)
