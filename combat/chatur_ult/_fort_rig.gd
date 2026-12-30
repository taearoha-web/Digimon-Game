extends Node3D
## The walking fortress as a moving body: builds itself out of flying parts round its caster,
## stands on four legs whose feet stay where they were set down, turns and fires its guns,
## rears up and stamps, and falls apart into gears. It only draws: WalkingFort and the ult
## (chatur_vishvakarman.gd) tell it where it stands and what it does.
## One draw for the body (and one for its shadow), one for the blueprint while it lasts.

const F := preload("res://combat/chatur_ult/_fort_sculpt.gd")
const BODY := preload("res://shaders/walking_fort.gdshader")
const INK := preload("res://shaders/walking_fort_ink.gdshader")

## When each part locks on, seconds after the release (F's order).
const LOCK := [0.42, 0.56, 0.62, 0.68, 0.74, 0.8, 0.88, 0.0, 1.14, 1.08,
	0.94, 0.98, 1.02, 1.06, 0.36, 0.4, 0.44, 0.48, 0.26, 0.3, 0.34, 0.38,
	0.12, 0.17, 0.22, 0.27, 0.8, 0.86, 0.83, 0.89, 0.92, 1.0, 0.96]
## A part's flight (s): it hangs in the air, then is pulled home.
const FLIGHT := 0.55
const BUILT := 1.2
## The sculpture's metres to the field's.
const SIZE := 1.12
const PAIRS := [[0, 3], [1, 2]]
const TOE_OUT := [0.32, -0.32, 0.5, -0.5]
const FOLD := 1.05

var own := false
## 0 .. 1 how much of the blueprint is drawn, and wiped off again.
var drawn := 0.0
## Seconds since the release (below 0: the wind-up).
var clock := -1.0
var yaw := 0.0
var speed := 0.0
## Every foot is put under its hip at once, in quick steps (before it rears up).
var bracing := false
## Rearing on the hind legs, 0 .. 1.
var rear := 0.0
var fire := 0.0
## Seconds since it began to fall apart (below 0: whole).
var fold := -1.0
## What the feet stand on: Callable(point) -> y; without one the caster's own height.
var ground := Callable()
## Called with the world point where a foot (or the stamp) came down, and its weight.
var on_step := Callable()

var _mats: Array[Transform3D] = []
var _heat := PackedFloat32Array()
var _data := PackedFloat32Array()
var _plan := PackedFloat32Array()
var _far: Array[Transform3D] = []
var _throw: Array[Vector3] = []
var _spin: Array[Vector3] = []
var _fall: Array[Transform3D] = []
var _body: MeshInstance3D
var _ink: MeshInstance3D
var _paint: ShaderMaterial
var _line: ShaderMaterial

var _foot := PackedVector3Array()
var _from := PackedVector3Array()
var _to := PackedVector3Array()
var _turned := PackedFloat32Array([0, 0, 0, 0])
var _swing := PackedFloat32Array([1, 1, 1, 1])
var _dur := 0.3
var _pair := 0
var _rest_time := 0.0
var _at := Vector3.INF
var _vel := Vector3.ZERO
## A spring the body hangs on: height, pitch, roll, and their speeds.
var _sag := Vector3.ZERO
var _sag_v := Vector3.ZERO
var _cog := 0.0
var _aim := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
var _want := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
var _recoil := PackedFloat32Array([0, 0, 0, 0, 0])
var _hull := Transform3D.IDENTITY
var _lift := 0.0
var loose := false
var _planner: WeakRef
var _plan_time := 1.0


func setup(p_own: bool, blueprint: bool) -> void:
	own = p_own
	top_level = true
	set_process(false)
	_mats.resize(F.PARTS)
	_mats.fill(Transform3D.IDENTITY)
	_heat.resize(F.PARTS)
	_data.resize(36 * 16)
	_plan.resize(36 * 16)
	_foot.resize(4)
	_from.resize(4)
	_to.resize(4)
	_paint = ShaderMaterial.new()
	_paint.shader = BODY
	_body = MeshInstance3D.new()
	_body.mesh = F.body()
	_body.material_override = _paint
	_body.scale = Vector3.ONE * SIZE
	_body.custom_aabb = AABB(Vector3(-6, -1, -6), Vector3(12, 10, 12))
	_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if own else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_body)
	if blueprint:
		_line = ShaderMaterial.new()
		_line.shader = INK
		_ink = MeshInstance3D.new()
		_ink.mesh = F.blueprint()
		_ink.material_override = _line
		_ink.scale = _body.scale
		_ink.custom_aabb = _body.custom_aabb
		_ink.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_ink)
	for p in F.PARTS:
		# Where the part hangs before it flies home: a ring round the building ground.
		var a := TAU * _rand(p * 7.0 + 1.0)
		var r := 3.6 + 2.6 * _rand(p * 3.0 + 2.0)
		var spot := Vector3(sin(a) * r, 1.2 + 3.6 * _rand(p * 5.0 + 3.0), cos(a) * r)
		_far.append(Transform3D(Basis(Vector3(_rand(p) - 0.5, _rand(p + 40.0) - 0.5, _rand(p + 80.0) - 0.5).normalized(), 2.4 * PI * (_rand(p + 9.0) - 0.5)), spot))


static func _rand(k: float) -> float:
	return fposmod(sin(k * 12.9898 + 4.1) * 43758.5453, 1.0)


## Stands it at `at`, looking along `p_yaw`, its feet set down round it.
func stand(at: Vector3, p_yaw: float) -> void:
	_at = at
	yaw = p_yaw
	_vel = Vector3.ZERO
	global_position = at
	for i in 4:
		_foot[i] = _home(i)
		_turned[i] = yaw + float(TOE_OUT[i])
		_swing[i] = 1.0


func _home(i: int) -> Vector3:
	var p := _spot(i)
	p.y = _floor(p)
	return p


func _spot(i: int) -> Vector3:
	return _at + Basis(Vector3.UP, yaw) * (F.HOMES[i] as Vector3) * SIZE


func _floor(p: Vector3) -> float:
	return float(ground.call(p)) if ground.is_valid() else _at.y


## Lets go of it: it falls apart by itself, then is gone.
func let_go() -> void:
	if fold < 0.0:
		fold = 0.0
	loose = true
	set_process(true)


## Raises the blueprint by itself during a wind-up of `seconds` (the ult takes it over at the
## release; a cast that never comes takes it away).
func plan(caster: Node3D, seconds: float) -> void:
	_planner = weakref(caster)
	_plan_time = seconds
	clock = -seconds
	set_process(true)


## The ult takes it over: it moves only by step() from now on.
func adopt() -> void:
	_planner = null
	clock = 0.0
	drawn = 1.0
	set_process(false)


func _process(delta: float) -> void:
	if loose:
		step(delta, _at, yaw)
		if fold > FOLD + 0.1:
			queue_free()
		return
	if _planner == null:
		return
	var who := _planner.get_ref() as Node3D
	if who == null or not is_instance_valid(who) or not who.is_inside_tree() or clock > 0.35 or (who.has_method("is_dead") and who.is_dead()):
		queue_free()
		return
	drawn = smoothstep(0.18, 0.95, 1.0 + clock / maxf(_plan_time, 0.01))
	step(delta, who.global_position, yaw)


## One frame: the caster stands at `at`, the hull turns to `want_yaw`.
func step(delta: float, at: Vector3, want_yaw: float) -> void:
	clock += delta
	if not _at.is_finite() or at.distance_to(_at) > 4.0:
		stand(at, want_yaw)
	var v := (at - _at) / maxf(delta, 0.001)
	v.y = 0.0
	_vel = _vel.lerp(v, 1.0 - exp(-12.0 * delta))
	speed = _vel.length()
	_at = at
	global_position = at
	yaw = lerp_angle(yaw, want_yaw, 1.0 - exp(-7.0 * delta))
	if fold >= 0.0:
		fold += delta
	else:
		_walk(delta)
	_cog += delta * (1.1 + speed * 0.45) * fire
	for i in 5:
		_aim[i] = Vector2(lerp_angle(_aim[i].x, _want[i].x, 1.0 - exp(-10.0 * delta)), lerpf(_aim[i].y, _want[i].y, 1.0 - exp(-10.0 * delta)))
		_recoil[i] = maxf(0.0, _recoil[i] - delta * 3.2)
	# The body's spring: 9 rad/s, well damped.
	_sag_v += (-_sag * 95.0 - _sag_v * 13.0) * delta
	_sag += _sag_v * delta
	_pose()
	_upload()


## A shove on the spring: down (m/s), pitch and roll (rad/s).
func shove(down: float, pitch := 0.0, roll := 0.0) -> void:
	_sag_v += Vector3(-down, pitch, roll)


# ---------------------------------------------------------------------------
# Walking
# ---------------------------------------------------------------------------

## A trot: the diagonal pairs take turns, a foot on the ground never slides. The faster it
## goes the shorter a step lasts, so a leg is never drawn out of its reach.
func _walk(delta: float) -> void:
	var moving := speed > 0.6
	_dur = 0.17 if bracing else clampf(1.7 * SIZE / maxf(speed, 0.1) - 0.02, 0.17, 0.4)
	var busy := false
	for i in 4:
		if _swing[i] >= 1.0:
			continue
		busy = true
		_swing[i] = minf(_swing[i] + delta / _dur, 1.0)
		# The landing point runs ahead of the hip by half a stance.
		var aim := _spot(i) + _vel * _dur * 0.5
		_to[i] = Vector3(aim.x, _to[i].y, aim.z)
		if _swing[i] >= 1.0:
			_to[i].y = _floor(_to[i])
			_foot[i] = _to[i]
			_rest_time = 0.0
			shove(0.55, 0.0, 0.35 * signf((F.HOMES[i] as Vector3).x))
			if on_step.is_valid():
				on_step.call(_foot[i], 1.0)
		else:
			var t := _swing[i]
			var k := smoothstep(0.0, 1.0, t)
			_foot[i] = _from[i].lerp(_to[i], k) + Vector3.UP * sin(PI * pow(t, 0.8)) * 0.52 * SIZE
	_rest_time += delta
	if rear > 0.5:
		# The fore feet are in the air: they come down under their hips.
		for i in 2:
			_foot[i] = _home(i)
			_turned[i] = yaw + float(TOE_OUT[i])
			_swing[i] = 1.0
	if busy or (rear > 0.02 and not bracing) or clock < BUILT - 0.1 or _rest_time < 0.02:
		return
	var err := [0.0, 0.0]
	for q in 2:
		for i: int in PAIRS[q]:
			var h := _spot(i)
			err[q] = maxf(err[q], Vector2(h.x - _foot[i].x, h.z - _foot[i].z).length())
	var next := 1 - _pair
	if not moving:
		next = 0 if err[0] >= err[1] else 1
		if err[next] < (0.08 if bracing else 0.2):
			return
	elif err[next] < 0.12:
		return
	_pair = next
	for i: int in PAIRS[next]:
		_from[i] = _foot[i]
		var h := _spot(i) + _vel * _dur
		_to[i] = Vector3(h.x, _floor(h), h.z)
		_swing[i] = 0.0
		_turned[i] = yaw + float(TOE_OUT[i])


# ---------------------------------------------------------------------------
# Guns
# ---------------------------------------------------------------------------

## Lays gun `i` (0 .. 3 the sides, 4 the front) on a world point.
func lay(i: int, point: Vector3) -> void:
	var at := pivot(i)
	var d := point - at
	var flat := Vector2(d.x, d.z).length()
	var turn := atan2(d.x, d.z) - yaw
	if i == 4:
		turn = clampf(wrapf(turn, -PI, PI), -0.6, 0.6)
	_want[i] = Vector2(turn, clampf(-atan2(d.y, maxf(flat, 0.5)), -0.5, 0.42))


## Levels gun `i` out again.
func level(i: int) -> void:
	var g: Vector3 = Vector3(0, 0, 1) if i == 4 else F.GUNS[i]
	_want[i] = Vector2(0.0 if i == 4 else atan2(g.x, g.z * 0.55), 0.0)


func pivot(i: int) -> Vector3:
	return _at + _hull * ((F.CANNON_AT if i == 4 else F.GUNS[i]) as Vector3) * SIZE


## The world point of a gun's muzzle, and the way it looks.
func muzzle(i: int) -> Vector3:
	return pivot(i) + looks(i) * (F.MUZZLE if i == 4 else F.GUN_MUZZLE + 0.15) * SIZE


func looks(i: int) -> Vector3:
	return (_hull.basis * _lay_basis(i) * Vector3(0, 0, 1)).normalized()


func shoot(i: int) -> void:
	_recoil[i] = 1.0
	var way := looks(i)
	var local := Basis(Vector3.UP, -yaw) * way
	shove(0.25, -0.5 * local.z * (2.0 if i == 4 else 1.0), 0.55 * local.x)


func _lay_basis(i: int) -> Basis:
	return Basis(Vector3.UP, _aim[i].x) * Basis(Vector3.RIGHT, _aim[i].y)


func stack(side: float) -> Vector3:
	return _at + _hull * Vector3(1.13 * side, 4.55, -1.42) * SIZE


## Where the commander stands, over the caster's own spot.
func seat() -> Vector3:
	return _at + _mats[F.DECK] * Vector3(0, F.FLOOR + 0.01, 0) * SIZE


# ---------------------------------------------------------------------------
# The pose
# ---------------------------------------------------------------------------

func _pose() -> void:
	var turn := Basis(Vector3.UP, yaw)
	var t := clock
	var walk := clampf(speed / 4.0, 0.0, 1.0)
	var beat := 0.0
	for i: int in PAIRS[_pair]:
		beat = maxf(beat, sin(PI * _swing[i]) if _swing[i] < 1.0 else 0.0)
	var lean := 0.05 * walk
	var roll := 0.035 * beat * (1.0 if _pair == 0 else -1.0)
	var bob := 0.07 * beat - 0.03 * walk + (0.012 * sin(t * 2.1) if t > 0.0 else 0.0)
	# The average height the feet stand on carries the hull over steps.
	var under := 0.0
	for i in 4:
		under += (_foot[i].y if _swing[i] >= 1.0 else _to[i].y) - _at.y
	under = clampf(under * 0.25 / SIZE, -0.8, 0.8)
	_lift = lerpf(_lift, under, 0.2)
	var hips := Vector3(0, 2.12, 0)
	var tilt := Basis(Vector3.RIGHT, lean + _sag.y) * Basis(Vector3.BACK, roll + _sag.z)
	_hull = Transform3D(turn * tilt, Vector3(0, _lift + bob + _sag.x, 0)) * Transform3D(Basis.IDENTITY, hips)
	_hull = _hull * Transform3D(Basis.IDENTITY, -hips)
	if rear > 0.0:
		# Up round the hind hips, the weight thrown back over them.
		var hinge := Vector3(0, 1.75, -1.0)
		var up := Transform3D(Basis(Vector3.RIGHT, -0.5 * rear), Vector3(0, 0.25 * rear, 0.12 * rear))
		_hull = _hull * Transform3D(Basis.IDENTITY, hinge) * up * Transform3D(Basis.IDENTITY, -hinge)
	for p in F.PARTS:
		if p >= F.THIGH_0 and p <= F.FOOT_3:
			continue
		_mats[p] = _hull * F.rest(p) * _turning(p)
	_legs(turn)
	if _ink != null and _ink.visible:
		_plan = _pack(_plan)
	if t < BUILT + 0.4:
		_assemble(t, turn)
	else:
		for p in F.PARTS:
			_heat[p] = maxf(0.0, _heat[p] - 0.05)
	if fold >= 0.0:
		_apart()


## What moves on the hull by itself: the gears mesh, the wheel turns, the guns lie and kick.
func _turning(p: int) -> Transform3D:
	match p:
		F.GEAR_R:
			return Transform3D(Basis(Vector3.UP, _cog), Vector3.ZERO)
		F.PINION_R:
			return Transform3D(Basis(Vector3.UP, -_cog * 14.0 / 8.0 + 0.2), Vector3.ZERO)
		F.GEAR_L:
			return Transform3D(Basis(Vector3.UP, -_cog), Vector3.ZERO)
		F.PINION_L:
			return Transform3D(Basis(Vector3.UP, _cog * 14.0 / 8.0 + 0.2), Vector3.ZERO)
		F.GEAR_B:
			return Transform3D(Basis(Vector3.UP, _cog * 0.7), Vector3.ZERO)
		F.WHEEL:
			return Transform3D(Basis(Vector3.UP, sin(clock * 1.3) * 0.5 + _sag.z * 6.0), Vector3.ZERO)
		F.CANNON:
			return Transform3D(_lay_basis(4), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.42 * _kick(4)))
		F.GUN_0, F.GUN_1, F.GUN_2, F.GUN_3:
			var i := p - F.GUN_0
			# (The rest pose already looks outward: the aim is the whole turn.)
			return Transform3D(F.rest(p).basis.inverse() * _lay_basis(i), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.26 * _kick(i)))
	return Transform3D.IDENTITY


## A gun's recoil: back at once, home slowly.
func _kick(i: int) -> float:
	return _recoil[i] * _recoil[i]


## Two bones and a foot for each leg, the knee thrown outward.
func _legs(turn: Basis) -> void:
	for i in 4:
		var hip := _hull * (F.HIPS[i] as Vector3)
		var foot := (_foot[i] - _at) / SIZE
		var pitch := 0.0
		if _swing[i] < 1.0:
			pitch = 0.45 * sin(PI * minf(_swing[i] * 1.6, 1.0)) - 0.22 * smoothstep(0.6, 0.95, _swing[i])
		if rear > 0.0 and i < 2:
			# The fore legs come up with the body and paw the air.
			var held := _hull * ((F.HOMES[i] as Vector3) * Vector3(0.9, 1, 1.0) + Vector3(0, 0.75, 0.35))
			foot = foot.lerp(held, smoothstep(0.0, 0.5, rear))
			pitch = 0.5 * rear
		var toe := Basis(Vector3.UP, _turned[i]) * Basis(Vector3.RIGHT, pitch)
		var ankle := foot + toe * Vector3(0, F.ANKLE, 0)
		var d := ankle - hip
		var far := d.length()
		var whole := F.THIGH + F.SHIN
		var stretch := maxf(1.0, far / (whole * 0.995))
		var a := minf(far, whole * 0.995)
		var way := d / maxf(far, 0.001)
		var side := turn * Vector3(signf((F.HIPS[i] as Vector3).x), 0.1, 0.85 * signf((F.HIPS[i] as Vector3).z))
		side = (side - way * side.dot(way)).normalized()
		var along := (F.THIGH * F.THIGH - F.SHIN * F.SHIN + a * a) / (2.0 * a)
		var off := sqrt(maxf(F.THIGH * F.THIGH - along * along, 0.0))
		var knee := hip + way * along * stretch + side * off
		_mats[F.THIGH_0 + i] = Transform3D(_hang(knee - hip, side, stretch), hip)
		_mats[F.SHIN_0 + i] = Transform3D(_hang(ankle - knee, side, stretch), knee)
		_mats[F.FOOT_0 + i] = Transform3D(toe, ankle)


## A basis whose -Y runs along `down`, +Z to `outer`; stretched along Y at need.
static func _hang(down: Vector3, outer: Vector3, stretch: float) -> Basis:
	var y := -down.normalized()
	var z := (outer - y * outer.dot(y)).normalized()
	return Basis(y.cross(z), y * stretch, z)


## The parts fly home: they hang in a ring, then each is pulled to its place, spinning out,
## and locks on with a knock.
func _assemble(t: float, turn: Basis) -> void:
	for p in F.PARTS:
		var lock: float = LOCK[p]
		if p == F.DECK:
			# The commander's floor comes first: a disc at his feet that lifts him up.
			var k := smoothstep(0.22, 1.05, t)
			k = k + 0.05 * sin(PI * clampf((t - 0.95) / 0.3, 0.0, 1.0))
			var ground_deck := Transform3D(turn, Vector3(0, -F.FLOOR + 0.03, 0))
			var size := smoothstep(-0.12, 0.06, t)
			_mats[p] = ground_deck.interpolate_with(_mats[p], clampf(k, 0.0, 1.0)) if t < 1.05 else _mats[p]
			_mats[p] = _mats[p] * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * maxf(size, 0.0001)), Vector3(0, F.FLOOR * (1.0 - size), 0))
			_heat[p] = 0.8 * (1.0 - smoothstep(0.0, 0.35, t))
			continue
		var u := clampf((t - lock + FLIGHT) / FLIGHT, 0.0, 1.0)
		var show := smoothstep(lock - FLIGHT - 0.5, lock - FLIGHT - 0.2, t)
		if u < 1.0:
			var from: Transform3D = _far[p]
			var hang := from
			hang.origin += Vector3(0, 0.18 * sin(t * 4.0 + p), 0)
			hang.basis = hang.basis * Basis(Vector3.UP, t * 1.4)
			# Slow to leave, fast to land, on a curve round the building.
			var k := u * u * (1.8 * u - 0.8) if u > 0.45 else 0.0
			k = clampf(k, 0.0, 1.0)
			var home := _mats[p]
			var swirl := Basis(Vector3.UP, (1.0 - k) * 0.9)
			var m := Transform3D(Basis(Quaternion(hang.basis.orthonormalized()).slerp(Quaternion(home.basis.orthonormalized()), k)), swirl * hang.origin.lerp(home.origin, k))
			_mats[p] = m * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * maxf(show * (0.75 + 0.25 * k), 0.0001)), Vector3.ZERO)
			_heat[p] = 0.05 + 0.2 * k * k
		else:
			var since := t - lock
			_heat[p] = 0.42 * (1.0 - smoothstep(0.0, 0.28, since))
			var knock := 0.09 * sin(minf(since * 26.0, PI)) * (1.0 - smoothstep(0.0, 0.15, since))
			_mats[p] = _mats[p] * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (1.0 + knock)), Vector3.ZERO)


## Falls apart: every part thrown out and up on its own way, spinning, small before it lands.
func _apart() -> void:
	if _fall.is_empty():
		for p in F.PARTS:
			_fall.append(_mats[p])
			var out := _mats[p].origin
			if p == F.CORE or p == F.LEDGE or p == F.KEEP or p == F.TOWERS or p == F.STACKS or (p >= F.HULL_F and p <= F.HULL_L):
				out = Basis(Vector3.UP, yaw + (PI / 2 * float(p - 1) if p <= 4 else TAU * _rand(p))) * Vector3(0, 0, 1.0)
			out.y = 0.0
			out = out.normalized() if out.length() > 0.05 else Vector3(0, 0, 1)
			_throw.append(out * (3.4 + 3.2 * _rand(p + 3.0)) + Vector3.UP * (4.0 + 4.5 * _rand(p + 6.0)))
			_spin.append(Vector3(_rand(p + 1.0) - 0.5, _rand(p + 2.0) - 0.5, _rand(p + 4.0) - 0.5).normalized() * (6.0 + 7.0 * _rand(p + 8.0)))
	var t := fold
	for p in F.PARTS:
		var m := _fall[p]
		if p == F.DECK:
			# The floor sinks under his feet and is gone when he stands on the ground.
			var k := pow(clampf(t / 0.5, 0.0, 1.0), 1.7)
			m = m.interpolate_with(Transform3D(m.basis, Vector3(0, -F.FLOOR + 0.03, 0)), k)
			var size := 1.0 - smoothstep(0.5, 0.75, t)
			_mats[p] = m * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * maxf(size, 0.0001)), Vector3(0, F.FLOOR * (1.0 - size), 0))
			continue
		var spin := _spin[p]
		var pivot_up := Vector3(0, 2.2, 0) if F.rest(p).origin == Vector3.ZERO and not (p >= F.THIGH_0 and p <= F.FOOT_3) else Vector3.ZERO
		var size := 1.0 - smoothstep(0.35, FOLD, t)
		var centre := m * pivot_up + _throw[p] * t + Vector3.DOWN * 8.0 * t * t
		centre.y = maxf(centre.y, 0.25)
		_mats[p] = Transform3D(Basis(spin.normalized(), spin.length() * t) * m.basis, centre) * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * maxf(size, 0.0001)), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -pivot_up)
		_heat[p] = 0.25 * (1.0 - smoothstep(0.0, 0.3, t))


func _upload() -> void:
	_data = _pack(_data)
	_paint.set_shader_parameter("parts", _data)
	_paint.set_shader_parameter("age", clock)
	_paint.set_shader_parameter("fire", fire)
	_body.visible = clock > -0.4
	if _ink != null:
		var gone := clampf((clock - 0.35) / 0.8, 0.0, 1.0)
		_ink.visible = drawn > 0.0 and gone < 1.0
		if _ink.visible:
			_line.set_shader_parameter("parts", _plan)
			_line.set_shader_parameter("drawn", drawn)
			_line.set_shader_parameter("gone", gone)


## The parts' places as the shader's array, each part's heat in its first column's w.
func _pack(out: PackedFloat32Array) -> PackedFloat32Array:
	var k := 0
	for p in F.PARTS:
		var m := _mats[p]
		var b := m.basis
		var o := m.origin
		out[k] = b.x.x
		out[k + 1] = b.x.y
		out[k + 2] = b.x.z
		out[k + 3] = _heat[p]
		out[k + 4] = b.y.x
		out[k + 5] = b.y.y
		out[k + 6] = b.y.z
		out[k + 8] = b.z.x
		out[k + 9] = b.z.y
		out[k + 10] = b.z.z
		out[k + 12] = o.x
		out[k + 13] = o.y
		out[k + 14] = o.z
		out[k + 15] = 1.0
		k += 16
	return out
