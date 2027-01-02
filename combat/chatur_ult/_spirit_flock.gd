extends Node3D
## The flock of ฝูงนกล่าเหยื่อ (chatur_emerald_garuda.gd): the arrow that flies up, the birds it
## opens into, their hunt, and the one great hawk they become. A kit: cosmetic only, it never
## strikes anybody; the skill tells it whom, and when the blow lands.
##
## The flight is made here on the CPU (forty birds, a few dozen sums each), so every bird
## follows a foe that walks and its path never breaks: it is always on one of two curves, its
## place in the wheel (_seat: the whole flock as one body that turns, folds and stretches) or a
## leg of flight from where it is, at the speed it has, to where it must be, at the speed it
## must have there (a Hermite curve: into a foe, back to its seat, onto the hawk's wings).
##
## At most six draws: the birds, the streaks behind them, the marks of their claws, the loose
## feathers, their shadows on the ground (one MultiMesh each) and the arrow / the hawk.

const Bird := preload("res://combat/chatur_ult/_spirit_bird.gd")
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const BIRD := preload("res://shaders/spirit_bird.gdshader")
const FX := preload("res://shaders/spirit_bird_fx.gdshader")

const COUNT := 40
const LEAN := 18
## A bird, against the mesh's 2.5 m from wing tip to wing tip; the great hawk; the arrow's.
const SIZE := 0.8
const HAWK := 5.0
const ARROW := 1.15
## The great bow over the archer (metres up), and the arrow's origin over it at full draw.
const BOW := 3.3
const NOCKED := 0.82
## Seconds from the call to the strike, and from the strike back to the bird's seat.
const STOOP := 0.66
const CLIMB := 0.92
## A streak is this many seconds of flight long.
const STREAK := 0.4
## The great hawk's own stoop.
const DIVE := 0.36
## It stands over its prey for this long, wings wide, before it is all feathers.
const STAND := 0.34
## The flower the arrow opens into.
const BLOOM := 0.42
const MARKS := 24
## Floats per instance in a MultiMesh's buffer.
const STRIDE := 20
const FEATHERS := 84

enum {HIDDEN, FLOWER, WHEEL, HUNT, HOME, JOIN}

var clock := 0.0
## Where the flock belongs (the ground under it; the skill moves it with the hunt).
var home := Vector3.ZERO
## Asked for a new foe when a bird's own has fallen: func(near: Vector3) -> Node3D.
var next_prey := Callable()

var _n := COUNT
var _rich := true
var _side := Vector3.RIGHT
var _near := Vector3.BACK
var _roof := 7.0
var _perch := Vector3.UP * 5.0
var _opens := 0.5
var _apex := Vector3.ZERO
var _from := Vector3.ZERO
var _turn := 0
var _leaving := -1.0

var _mode := PackedInt32Array()
var _pos := PackedVector3Array()
var _vel := PackedVector3Array()
var _up := PackedVector3Array()
var _p0 := PackedVector3Array()
var _v0 := PackedVector3Array()
var _p1 := PackedVector3Array()
var _v1 := PackedVector3Array()
var _home0 := PackedVector3Array()
var _t0 := PackedFloat32Array()
var _t1 := PackedFloat32Array()
var _beat := PackedFloat32Array()
var _amp := PackedFloat32Array()
var _fold := PackedFloat32Array()
var _claw := PackedFloat32Array()
var _light := PackedFloat32Array()
var _along := PackedFloat32Array()
var _off := PackedVector2Array()
var _prey: Array = []
## The last places of all the birds: [the clock, places, speeds], oldest first.
var _past: Array = []

var _birds: MultiMeshInstance3D
var _streaks: MultiMeshInstance3D
var _marks: MultiMeshInstance3D
var _feathers: MultiMeshInstance3D
var _shadows: MultiMeshInstance3D
var _lone: MeshInstance3D
var _shaft: MeshInstance3D
var _mats: Array[ShaderMaterial] = []
var _next_mark := 0
var _next_feather := 0

var _hawk_from := Transform3D.IDENTITY
var _hawk_at := INF
var _hawk_down := INF
var _hawk_to := Vector3.ZERO
var _burst := false
var _opened := false


## Its meshes, sculpted ahead of the first cast.
static func warm(slicer: SceneTree = null) -> void:
	Bird.mesh(false)
	await FrameSlicer.pace(slicer)
	Bird.mesh(true)
	await FrameSlicer.pace(slicer)
	Bird.arrow()
	await FrameSlicer.pace(slicer)
	Bird.feather()
	await FrameSlicer.pace(slicer)
	_strip()
	await FrameSlicer.pace(slicer)
	_quad()
	await FrameSlicer.pace(slicer)


## The flock over [param at], seen from [param toward] (flat, unit): the arrow leaves
## [param from] now and opens [param opens] seconds later. [param rich]: all forty birds,
## their shadows, more feathers.
static func loose(field: Node3D, at: Vector3, from: Vector3, toward: Vector3, opens: float, rich: bool) -> Node3D:
	var flock: Node3D = new()
	flock.name = "SpiritFlock"
	field.add_child(flock)
	flock.global_transform = Transform3D.IDENTITY
	flock._build(at, from, toward, opens, rich)
	flock.advance(0.0, 0.0)
	return flock


func _ready() -> void:
	set_process(_leaving >= 0.0)


## Only a flock that was called off keeps its own clock: it fades where it flies.
func _process(delta: float) -> void:
	_leaving += delta
	if _leaving >= 0.4:
		queue_free()
		return
	for mat in _mats:
		mat.set_shader_parameter("fade", 1.0 - _leaving / 0.4)
	advance(clock + delta, delta)


## Called off (the archer fell, left, the field changed): gone within half a second.
func leave() -> void:
	if _leaving < 0.0:
		_leaving = 0.0
		next_prey = Callable()
		set_process(true)


func _build(at: Vector3, from: Vector3, toward: Vector3, opens: float, rich: bool) -> void:
	home = at
	_from = from
	_near = toward
	_side = Vector3.UP.cross(toward).normalized()
	_opens = opens
	_rich = rich
	_n = COUNT if rich else LEAN
	_roof = _headroom()
	_set_perch(1.0)
	# Straight up from the bow, as high as the camera shows.
	var show := GodSkillArt.headroom(self, Kit.flat(from), 0.04)
	_apex = from + Vector3.UP * clampf(show - 1.6 - from.y, 1.8, 5.5)
	for i in _n:
		_mode.append(HIDDEN)
		_pos.append(_apex)
		_vel.append(Vector3.UP)
		_up.append(Vector3.UP)
		_along.append(float(i) / float(_n - 1))
		var a := float(i) * GodRangedKit.GOLDEN
		_off.append(Vector2(cos(a), sin(a)) * sqrt(fposmod(float(i) * 0.7549, 1.0) * 0.9 + 0.1))
		_beat.append(-float(i) / float(_n) * 9.0)
		_prey.append(null)
	_p0 = _pos.duplicate()
	_v0 = _pos.duplicate()
	_p1 = _pos.duplicate()
	_v1 = _pos.duplicate()
	_home0 = _pos.duplicate()
	_t0.resize(_n)
	_t1.resize(_n)
	_amp.resize(_n)
	_fold.resize(_n)
	_claw.resize(_n)
	_light.resize(_n)
	if rich:
		_shadows = _swarm(_quad(), FX, 3, _n, -2, "Shadows")
	_streaks = _swarm(_strip(), FX, 0, _n, 1, "Streaks")
	_birds = _swarm(Bird.mesh(false), BIRD, -1, _n, 2, "Birds")
	_feathers = _swarm(Bird.feather(), FX, 2, FEATHERS if rich else FEATHERS / 3, 3, "Feathers")
	_marks = _swarm(_quad(true), FX, 1, MARKS, 4, "Marks")
	_shaft = _single(Bird.arrow(), "Arrow")
	_lone = _single(Bird.mesh(rich), "Hawk")
	if _lone:
		(_lone.material_override as ShaderMaterial).set_shader_parameter("fine", 1.0 if rich else 0.0)


func _swarm(mesh: Mesh, shader: Shader, mode: int, count: int, order: int, label: String) -> MultiMeshInstance3D:
	if not VfxBudget.can_decorate():
		return null
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	# (White, but there: a buffer with custom data and no colours leaves the colours unset.)
	multi.use_colors = true
	multi.use_custom_data = true
	multi.mesh = mesh
	multi.instance_count = count
	var none := PackedFloat32Array()
	none.resize(count * STRIDE)
	for i in count:
		for k in 4:
			none[i * STRIDE + 12 + k] = 1.0
		none[i * STRIDE + 16] = -100.0 if mode == 1 or mode == 2 else 0.0
	multi.buffer = none
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	return _hang(node, shader, mode, order, label) as MultiMeshInstance3D


func _single(mesh: Mesh, label: String) -> MeshInstance3D:
	if not VfxBudget.can_decorate():
		return null
	var node := MeshInstance3D.new()
	node.mesh = mesh
	return _hang(node, BIRD, -1, 2, label) as MeshInstance3D


func _hang(node: GeometryInstance3D, shader: Shader, mode: int, order: int, label: String) -> GeometryInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = order
	if mode >= 0:
		mat.set_shader_parameter("mode", mode)
	node.name = label
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# (Where the birds are is only known from frame to frame.)
	node.custom_aabb = AABB(home - Vector3(60, 10, 60), Vector3(120, 60, 120)) if node is MultiMeshInstance3D else AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	add_child(node)
	VfxBudget.track_decoration(node)
	_mats.append(mat)
	return node


## A streak's strip: x its side, z along it.
static var _shapes := {}
static func _strip() -> ArrayMesh:
	if not _shapes.has("strip"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var steps := 9
		for i in steps + 1:
			for x: float in [-1.0, 1.0]:
				st.set_uv(Vector2(x, float(i) / steps))
				st.add_vertex(Vector3(x, 0, float(i) / steps))
		for i in steps:
			var a := i * 2
			for k in [0, 1, 3, 0, 3, 2]:
				st.add_index(a + k)
		_shapes["strip"] = st.commit()
	return _shapes["strip"]


static func _quad(standing := false) -> ArrayMesh:
	if not _shapes.has(standing):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			st.set_uv(c)
			st.add_vertex(Vector3(c.x, c.y, 0) if standing else Vector3(c.x, 0, c.y))
		for k in [0, 1, 2, 0, 2, 3]:
			st.add_index(k)
		_shapes[standing] = st.commit()
	return _shapes[standing]


## How high the camera still shows over the flock's ground.
func _headroom() -> float:
	return clampf(GodSkillArt.headroom(self, home, 0.04), 2.0, 9.0)


## The middle of the wheel over the ground: high, but whole on the screen. Where the hunt is
## near the screen's upper edge the wheel comes lower and towards the camera.
func _set_perch(share: float) -> void:
	_roof = lerpf(_roof, _headroom(), share)
	var high := clampf(_roof - 4.4, 3.9, 5.8)
	var to := Vector3.UP * high + _near * _step_in(high + 4.4, _roof)
	_perch = _perch.lerp(to + _side * clampf(_inside(home + to, 6.0), -4.0, 4.0), share)


## How far towards the camera something [param tall] metres high must stand to be seen whole,
## where the screen shows [param roof] metres (a step in shows about as much more).
static func _step_in(tall: float, roof: float) -> float:
	return clampf((tall - roof) * 0.95, 0.0, 8.0)


## How far to the right something [param wide] metres to each side must move to be on the screen.
func _inside(at: Vector3, wide: float) -> float:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null or cam.projection != Camera3D.PROJECTION_PERSPECTIVE:
		return 0.0
	var rel := cam.global_transform.affine_inverse() * at
	var size := get_viewport().get_visible_rect().size
	var half := -rel.z * tan(deg_to_rad(cam.fov) * 0.5) * size.x / maxf(size.y, 1.0)
	var free := maxf(half - wide, 0.0)
	return (clampf(rel.x, -free, free) - rel.x) * signf(_side.dot(cam.global_basis.x))


# ---------------------------------------------------------------------------
# What the skill asks of it
# ---------------------------------------------------------------------------

## [param count] birds stoop on [param foe] (or on [param spot], with nobody there), one
## behind the other; the middle one strikes [param at] (on this flock's clock).
func strike(foe: Node3D, spot: Vector3, at: float, count: int) -> void:
	var sent := 0
	var gap := 0.075
	var first := at - gap * float(count - 1) * 0.5
	for k in _n:
		if sent >= count:
			break
		# From a new part of the flock each time, neighbours after one another.
		var i := (_turn + k) % _n
		if _mode[i] != WHEEL and _mode[i] != FLOWER and not (_mode[i] == HOME and clock > lerpf(_t0[i], _t1[i], 0.75)):
			continue
		if _mode[i] == FLOWER and clock < _opens + BLOOM * 0.5:
			continue
		_prey[i] = foe
		_leg(i, HUNT, maxf(first + gap * float(sent), clock + 0.3))
		_p1[i] = _mark_of(foe) if is_instance_valid(foe) else spot
		var way := Kit.flat(_p1[i] - _pos[i])
		var toward := way.normalized() if way.length() > 0.5 else Kit.flat(_vel[i]).normalized()
		# (A stream does not strike in one line: each a little across the one before it.)
		toward = toward.rotated(Vector3.UP, 0.35 * (float(sent % 3) - 1.0))
		_v1[i] = (toward + Vector3.DOWN * 0.34) * 15.0
		sent += 1
	_turn = (_turn + sent + 5) % _n


## Every bird leaves the hunt for its place on the great hawk, whole at [param at]; it stoops
## on [param to] and lands at [param down].
func gather(at: float, down: float, to: Vector3) -> void:
	_hawk_at = at
	_hawk_down = down
	_hawk_to = to
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var over := to + Vector3.UP * 4.9 + _near * (0.6 + _step_in(10.0, _headroom()))
	over += _side * _inside(over, HAWK * 1.3)
	var eye := (cam.global_position - over).normalized() if cam else (_near + Vector3.UP).normalized()
	# Reared up before the camera, breast to it, wings wide.
	var nose := (Vector3.UP - eye * eye.y).normalized()
	_hawk_from = Transform3D(_facing(nose, -eye), over)
	for i in _n:
		_leg(i, JOIN, at - 0.08 + 0.12 * float(i % 5) / 4.0)
		var s := -1.0 if i % 2 == 0 else 1.0
		var u := float(i / 2) / float(_n / 2)
		var spot := Vector3(s * lerpf(0.12, 1.15, u), 0.06 + 0.35 * u, lerpf(0.1, -0.2, u) + 0.24 * fposmod(float(i) * 0.618, 1.0)) if i % 5 != 4 else Vector3(s * 0.12, 0, lerpf(-0.4, 0.9, u))
		_p1[i] = over + _hawk_from.basis * spot * HAWK
		_v1[i] = (nose * 4.0 + (over - _p1[i]) * 0.5)


## Where the great hawk strikes (its prey may walk on until it stoops).
func aim(to: Vector3) -> void:
	if clock < _hawk_down - DIVE:
		_hawk_to = _hawk_to.lerp(to, 0.15)


## [param n] feathers thrown from [param at], most of them towards [param toward].
func shed(at: Vector3, toward: Vector3, n: int, life: float, big := 0.5) -> void:
	if _feathers == null:
		return
	for k in n:
		var seed_ := fposmod(float(_next_feather) * 0.618, 1.0)
		var out := (toward + Vector3(randf() - 0.5, randf() * 0.7, randf() - 0.5) * 1.6).normalized()
		_put(_feathers, _next_feather, Transform3D(_facing(out.cross(Vector3.UP + _near * 0.3).normalized(), out).scaled(Vector3.ONE * big * randf_range(0.7, 1.25)), at + out * 0.2),
				Color(clock, life * randf_range(0.75, 1.0), seed_, 0.0))
		_next_feather = (_next_feather + 1) % _feathers.multimesh.instance_count


## The mark three claws leave.
func mark(at: Vector3, size: float, life := 0.32) -> void:
	if _marks == null:
		return
	_put(_marks, _next_mark, Transform3D(Basis.from_scale(Vector3.ONE * size), at + _near * 0.4), Color(clock, life, randf_range(-0.12, 0.12) + (0.5 if _next_mark % 2 == 0 else 0.0), 0.0))
	_next_mark = (_next_mark + 1) % MARKS


static func _put(node: MultiMeshInstance3D, i: int, xf: Transform3D, custom: Color) -> void:
	node.multimesh.set_instance_transform(i, xf)
	node.multimesh.set_instance_custom_data(i, custom)


## How many birds are in the air, and how many of them on their way to a foe (tests).
func flying() -> Vector2i:
	var out := Vector2i.ZERO
	for i in _n:
		out.x += int(_mode[i] != HIDDEN)
		out.y += int(_mode[i] == HUNT)
	return out


# ---------------------------------------------------------------------------
# The flight
# ---------------------------------------------------------------------------

## Everything as it is at [param now] (seconds after the release).
func advance(now: float, delta: float) -> void:
	clock = now
	_arrow_and_hawk()
	for mat in _mats:
		mat.set_shader_parameter("age", clock)
	if clock < _opens:
		return
	if not _opened:
		_opened = true
		for i in _n:
			_mode[i] = FLOWER
		shed(_apex, Vector3.UP, 10 if _rich else 4, 1.6)
	if clock > _hawk_at + 0.1:
		_birds_gone()
		return
	var dt := maxf(delta, 0.0001)
	_set_perch(1.0 - exp(-2.0 * dt))
	for i in _n:
		_fly(i, dt)
	_remember()
	_show(dt)


func _birds_gone() -> void:
	for node: MultiMeshInstance3D in [_birds, _streaks, _shadows]:
		if node:
			node.visible = false
	for i in _n:
		_mode[i] = HIDDEN


func _leg(i: int, mode: int, until: float) -> void:
	_mode[i] = mode
	_t0[i] = clock
	_t1[i] = maxf(until, clock + 0.05)
	_p0[i] = _pos[i]
	_v0[i] = _vel[i]
	_home0[i] = home


## The bird's place in the flock at [param t]: one body, thick behind its head and thin at its
## tail, that wheels over the hunt, twists as it goes, rises on one side and dips on the other.
func _seat(i: int, t: float) -> Vector3:
	var s := _along[i]
	var a := (t - _opens) * 2.55 - s * lerpf(3.8, 6.0, smoothstep(1.2, 3.5, t - _opens)) + 1.2
	var w := 1.55 * sin(PI * pow(0.05 + 0.9 * s, 0.7))
	var tw := s * 4.2 - t * 1.3
	var o := _off[i]
	var flat := o.y * 0.42
	var out := (o.x * cos(tw) - flat * sin(tw)) * w
	var lift := (o.x * sin(tw) + flat * cos(tw)) * w
	var r := 4.2 + 0.5 * sin(a * 2.0 + t * 0.6) + out
	return home + _perch + Vector3.UP * (lift + 0.4 * sin(a + t * 0.8)) + _side * (cos(a) * r * 1.4) + _near * (sin(a) * r * 0.85)


## Where the bird is in the flower, [param t] seconds after it began to open.
func _petal(i: int, t: float) -> Vector3:
	var k := 1.0 - pow(1.0 - clampf(t / BLOOM, 0.0, 1.0), 2.4)
	var a := float(i) * GodRangedKit.GOLDEN + k * 0.9
	var r := sqrt((float(i) + 0.6) / float(_n)) * 3.3 * k
	var mid := (_apex + Vector3.DOWN * 2.6 * k).lerp(home + _perch, 0.25 * k)
	# (Turned to the camera, which looks down; the petals bent back a little.)
	return mid + (_side * cos(a) + (Vector3.UP * 0.7 - _near * 0.71) * sin(a)) * r + (_near * 0.71 + Vector3.UP * 0.7) * (0.8 - r * r * 0.12) * k


func _mark_of(foe: Node3D) -> Vector3:
	return Kit.hit_point(foe)


func _fly(i: int, dt: float) -> void:
	var before := _vel[i]
	var fold := 0.0
	var claw := 0.0
	var amp := 0.0
	var pace := 13.0
	match _mode[i]:
		FLOWER:
			var t := clock - _opens
			_pos[i] = _petal(i, t)
			_vel[i] = (_petal(i, t + 0.02) - _pos[i]) / 0.02
			fold = 1.0 - smoothstep(0.0, BLOOM * 0.7, t)
			_fold[i] = maxf(_fold[i], fold) if t < 0.05 else _fold[i]
			_light[i] = 1.0 - smoothstep(0.1, BLOOM, t)
			amp = 0.4
			if t >= BLOOM:
				_vel[i] = _vel[i].limit_length(9.0) + (_pos[i] - _apex).normalized() * 4.0
				_leg(i, HOME, clock + 0.6 + 0.3 * _along[i])
				_seat_goal(i)
		WHEEL:
			_pos[i] = _seat(i, clock)
			_vel[i] = (_seat(i, clock + 0.03) - _pos[i]) / 0.03
			# A wave of wing beats runs down the flock; between them they glide.
			amp = 0.75 * smoothstep(0.0, 0.7, sin(_along[i] * 7.0 - clock * 2.4))
		HUNT:
			var foe: Variant = _prey[i]
			if foe != null and not (is_instance_valid(foe) and _alive(foe)):
				# Its prey has fallen: it bends its stoop to another, or goes home.
				var other: Node3D = next_prey.call(_pos[i]) if next_prey.is_valid() else null
				if other != null:
					_prey[i] = other
					_leg(i, HUNT, maxf(_t1[i], clock + 0.35))
				elif clock < _t1[i] - 0.15:
					_prey[i] = null
					_leg(i, HOME, clock + 0.8)
					_seat_goal(i)
			elif foe != null:
				_p1[i] = _mark_of(foe)
			var left := _t1[i] - clock
			if _mode[i] == HUNT and left <= 0.0:
				_pos[i] = _p1[i]
				_vel[i] = _v1[i]
				_hit(i)
			else:
				_curve(i)
			var gone := clampf((clock - _t0[i]) / maxf(_t1[i] - _t0[i], 0.01), 0.0, 1.0)
			fold = smoothstep(0.12, 0.5, gone) * (1.0 - smoothstep(0.0, 0.09, 0.13 - left) * 0.9)
			claw = 1.0 - smoothstep(0.06, 0.2, left)
			amp = 0.5 * (1.0 - fold)
		HOME:
			_curve(i)
			_claw[i] = maxf(0.0, _claw[i] - dt * 5.0)
			claw = _claw[i]
			amp = 0.95 * smoothstep(-1.0, 3.0, _vel[i].y)
			pace = 21.0
			if clock >= _t1[i]:
				_mode[i] = WHEEL
		JOIN:
			_curve(i)
			var left := _t1[i] - clock
			amp = 0.8
			pace = 21.0
			# (Lit, but whole until it is part of the hawk: no gap between the two.)
			_light[i] = 0.55 * (1.0 - smoothstep(0.0, 0.3, left))
			if left <= 0.0:
				_mode[i] = HIDDEN
				return
		HIDDEN:
			return
	if _mode[i] != FLOWER and _mode[i] != JOIN:
		_light[i] = maxf(0.0, _light[i] - dt * 4.0)
	var ease_ := 1.0 - exp(-14.0 * dt)
	_fold[i] = lerpf(_fold[i], fold, ease_)
	_claw[i] = maxf(claw, _claw[i] - dt * 6.0)
	_amp[i] = lerpf(_amp[i], amp, 1.0 - exp(-7.0 * dt))
	_beat[i] += dt * pace
	# It leans into its turns.
	var lean := (Vector3.UP * 11.0 + (_vel[i] - before).limit_length(60.0 * dt) / dt * 0.55).normalized()
	_up[i] = _up[i].lerp(lean, 1.0 - exp(-9.0 * dt)).normalized()


static func _alive(foe: Node3D) -> bool:
	return not (foe.has_method("is_dead") and foe.is_dead()) and not foe.is_queued_for_deletion()


## The leg's end is the bird's seat in the wheel, when it gets there.
func _seat_goal(i: int) -> void:
	_p1[i] = _seat(i, _t1[i])
	_v1[i] = (_seat(i, _t1[i] + 0.03) - _p1[i]) / 0.03


func _curve(i: int) -> void:
	var span := _t1[i] - _t0[i]
	var u := clampf((clock - _t0[i]) / span, 0.0, 1.0)
	var u2 := u * u
	var u3 := u2 * u
	var to := _p1[i] + (home - _home0[i] if _mode[i] == HOME else Vector3.ZERO)
	_pos[i] = _p0[i] * (2.0 * u3 - 3.0 * u2 + 1.0) + _v0[i] * (span * (u3 - 2.0 * u2 + u)) + to * (3.0 * u2 - 2.0 * u3) + _v1[i] * (span * (u3 - u2))
	_vel[i] = (_p0[i] * (6.0 * u2 - 6.0 * u) + to * (6.0 * u - 6.0 * u2)) / span + _v0[i] * (3.0 * u2 - 4.0 * u + 1.0) + _v1[i] * (3.0 * u2 - 2.0 * u)


## Beak and claw: its mark, a feather or two, and up again in a wide arc.
func _hit(i: int) -> void:
	mark(_p1[i], 1.0)
	shed(_p1[i], _v1[i].normalized() + Vector3.UP * 0.6, 1 if not _rich else 1 + i % 2, 1.0, 0.42)
	_claw[i] = 1.0
	_leg(i, HOME, clock + CLIMB)
	_seat_goal(i)
	_prey[i] = null


func _remember() -> void:
	_past.append([clock, _pos.duplicate(), _vel.duplicate()])
	while _past.size() > 2 and float(_past[1][0]) < clock - STREAK:
		_past.pop_front()


static func _facing(nose: Vector3, up: Vector3) -> Basis:
	var z := -nose.normalized()
	var x := up.cross(z)
	x = x.normalized() if x.length_squared() > 0.0001 else Vector3.RIGHT.slide(z).normalized()
	return Basis(x, z.cross(x), z)


func _show(_dt: float) -> void:
	var bodies := PackedFloat32Array()
	bodies.resize(_n * STRIDE)
	var tails := bodies.duplicate()
	var shades := bodies.duplicate()
	var old: Array = _past[0]
	var span := clock - float(old[0])
	var old_pos: PackedVector3Array = old[1]
	var old_vel: PackedVector3Array = old[2]
	for i in _n:
		if _mode[i] == HIDDEN:
			continue
		var at := _pos[i]
		var speed := _vel[i].length()
		var nose := _vel[i] / maxf(speed, 0.01)
		# It rears for the strike: breast up, claws first.
		var grab := _claw[i]
		if grab > 0.01:
			nose = (nose + Vector3.UP * grab * 0.8).normalized()
		var size := SIZE * (0.35 + 0.65 * smoothstep(0.0, 0.3, clock - _opens))
		var basis_ := _facing(nose, _up[i]).scaled(Vector3.ONE * size)
		_lay(bodies, i, basis_, at, 0.16 + sin(_beat[i]) * _amp[i] + grab * 0.5, _fold[i], grab, _light[i])
		if span > 0.04:
			var a := old_pos[i]
			var third := span / 3.0
			var hunting := _mode[i] == HUNT or (_mode[i] == HOME and clock - _t0[i] < 0.45)
			var strong := (1.0 if hunting else 0.6) * smoothstep(3.0, 9.0, speed)
			_lay(tails, i, Basis(a, a + old_vel[i] * third, at - _vel[i] * third), at - nose * size * 0.2, strong, 0.2 if hunting else 0.13, 0.0, 0.0)
		if _rich:
			var low := clampf(1.0 - at.y / 11.0, 0.15, 1.0)
			var flat := Vector3(nose.x, 0, nose.z)
			_lay(shades, i, _facing(flat if flat.length() > 0.2 else _side, Vector3.UP).scaled(Vector3.ONE * SIZE * 1.3), Vector3(at.x, 0.06, at.z), 0.3 * low, 1.0 - _fold[i] * 0.7, 0.0, 0.0)
	if _birds:
		_birds.multimesh.buffer = bodies
	if _streaks:
		_streaks.multimesh.buffer = tails
	if _shadows:
		_shadows.multimesh.buffer = shades


## One instance in a MultiMesh's buffer: the matrix by rows, white, the four numbers.
static func _lay(into: PackedFloat32Array, i: int, b: Basis, o: Vector3, c0: float, c1: float, c2: float, c3: float) -> void:
	var k := i * STRIDE
	into[k] = b.x.x
	into[k + 1] = b.y.x
	into[k + 2] = b.z.x
	into[k + 3] = o.x
	into[k + 4] = b.x.y
	into[k + 5] = b.y.y
	into[k + 6] = b.z.y
	into[k + 7] = o.y
	into[k + 8] = b.x.z
	into[k + 9] = b.y.z
	into[k + 10] = b.z.z
	into[k + 11] = o.z
	into[k + 12] = 1.0
	into[k + 13] = 1.0
	into[k + 14] = 1.0
	into[k + 15] = 1.0
	into[k + 16] = c0
	into[k + 17] = c1
	into[k + 18] = c2
	into[k + 19] = c3


# ---------------------------------------------------------------------------
# The arrow, the great hawk
# ---------------------------------------------------------------------------

func _pose(beat: float, fold: float, claw: float, light: float, nod := 0.0) -> void:
	var mat := _lone.material_override as ShaderMaterial
	mat.set_shader_parameter("beat", beat)
	mat.set_shader_parameter("fold", fold)
	mat.set_shader_parameter("claw", claw)
	mat.set_shader_parameter("light", light)
	mat.set_shader_parameter("nod", nod)


func _arrow_and_hawk() -> void:
	if _lone == null:
		return
	if clock < _opens + 0.12:
		# Straight up, fast off the string and slowing to its height, the bird folded round its head.
		var u := clampf(clock / _opens, 0.0, 1.0)
		var k := 1.0 - pow(1.0 - u, 2.2)
		var b := _facing((_apex - _from).normalized(), _near).scaled(Vector3.ONE * ARROW)
		_lone.transform = Transform3D(b, _from.lerp(_apex, k))
		var gone := smoothstep(_opens - 0.05, _opens + 0.08, clock)
		_pose(0.0, 1.0, 0.0, 0.35 + 1.65 * gone)
		if _shaft:
			_shaft.transform = _lone.transform
			(_shaft.material_override as ShaderMaterial).set_shader_parameter("light", 0.3 + 1.7 * gone)
		return
	if _shaft:
		_shaft.visible = false
	_lone.visible = clock >= _hawk_at - 0.22 and clock < _hawk_down + STAND + 0.2
	if not _lone.visible:
		return
	var rear := clock - _hawk_at
	var dive := _hawk_down - DIVE
	var place := _hawk_from
	var rise := smoothstep(-0.22, dive - _hawk_at, rear)
	place.origin += _hawk_from.basis * Vector3(0, 0, -0.35 * rise)
	if clock < dive:
		# Whole, wings thrown wide, looking down at its prey: a held breath.
		_lone.transform = Transform3D(place.basis.scaled(Vector3.ONE * HAWK * lerpf(0.9, 1.0, rise)), place.origin)
		_pose(lerpf(-0.35, 0.85, smoothstep(-0.2, dive - _hawk_at, rear)), 0.0, 1.0, 2.0 - 2.0 * smoothstep(-0.22, 0.04, rear), -1.2)
		return
	# Down like a dart, open again at the last moment: claws first, the wings beaten down.
	var u := clampf((clock - dive) / DIVE, 0.0, 1.0)
	var foot := _hawk_to + Vector3.UP * 2.1 + _near * 0.3
	var way := foot - place.origin
	var tip := smoothstep(0.0, 0.35, u) * (1.0 - smoothstep(0.72, 1.0, u))
	var b := place.basis.slerp(_facing(way.normalized(), _near + Vector3.UP * 0.5), tip)
	var stand := clampf((clock - _hawk_down) / STAND, 0.0, 1.0)
	_lone.transform = Transform3D(b.scaled(Vector3.ONE * HAWK), place.origin + way * pow(u, 2.1) + Vector3.UP * 0.5 * stand)
	var shut := smoothstep(0.05, 0.4, u) * (1.0 - smoothstep(0.66, 0.96, u))
	var gone := smoothstep(STAND * 0.55, STAND + 0.18, clock - _hawk_down)
	_pose(lerpf(0.95, -0.45, 1.0 - pow(1.0 - stand, 3.0)) * (1.0 - tip), shut * 0.96, 1.0 - tip * 0.8, 0.0, -1.2 * (1.0 - tip))
	(_lone.material_override as ShaderMaterial).set_shader_parameter("torn", gone)
	if stand >= 0.6 and not _burst:
		_burst = true
		# It comes apart where it stands: a feather from every part of its wings.
		var n := 54 if _rich else 16
		for k in n:
			var s := -1.0 if k % 2 == 0 else 1.0
			var x := s * lerpf(0.05, 1.25, float(k) / float(n))
			var at := _lone.transform * Vector3(x, 0.0, randf_range(-0.35, 0.35) if absf(x) > 0.2 else randf_range(-0.4, 0.9))
			shed(at, (at - _lone.position).normalized() * 0.7 + Vector3.UP * 0.4, 1, 2.0, 1.7)
