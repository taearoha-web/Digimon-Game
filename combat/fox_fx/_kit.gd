extends RefCounted
## The workshop of the nine-tailed fox's effects (combat/fox_fx.gd): the clock every effect runs
## on, and the meshes of its blows. A blow is at most three meshes, one draw each: its painted
## pieces (Paint, shaders/fox_fx_blow.gdshader), stones thrown out of the court and dust (both
## with the brushes and shaders of the breaking ground, combat/ascend_ult/_quake_kit.gd). Every
## piece moves in the vertex stage from the clock alone; the meshes are built once per level of
## detail, for the sizes in FoxMoves, and shared by every cast (a node is scaled when a shape
## has another size). +Z is the way the blow goes, the ground is y 0, metres.

const Q := preload("res://combat/ascend_ult/_quake_kit.gd")
const GRAIN := preload("res://assets/textures/quake/quake_noise.png")
const BLOW := preload("res://shaders/fox_fx_blow.gdshader")
const WIND := preload("res://shaders/fox_fx_wind.gdshader")
const WARD := preload("res://shaders/fox_fx_ward.gdshader")
const BEAM := preload("res://shaders/fox_fx_beam.gdshader")
const PETAL := preload("res://shaders/fox_fx_petal.gdshader")

const VERMILION := 0.0
const FOXFIRE := 1.0
const BLOOD := 2.0
const GROUP := &"fox_fx"

## The court's stone: slate violet, a little lighter than the floor so a slab stands out.
const STONE := [Color("6d6888"), Color("7f7a99"), Color("5a5576"), Color("8b84a2")]
const DUST := Color("b7a5cf")
const EMBER := Color("ffb84a")
const FIRE := Color("7fd8ff")

static var _meshes := {}
static var _built_for := -1


# ---------------------------------------------------------------------------
# The clock
# ---------------------------------------------------------------------------

## An effect's node: it tells its materials how old it is, does what is due and frees itself.
class Clock:
	extends Node3D
	var age := 0.0
	var seconds := 1.0
	var mats: Array[ShaderMaterial] = []
	## What happens on the way: [second, Callable], in order.
	var due: Array = []
	## Called every frame with the age (places that follow the fox).
	var tick := Callable()

	func _ready() -> void:
		add_to_group(GROUP)

	func _process(delta: float) -> void:
		step(delta)

	func step(delta: float) -> void:
		age += delta
		if age >= seconds:
			queue_free()
			return
		while not due.is_empty() and age >= float(due[0][0]):
			var fn: Callable = due.pop_front()[1]
			if fn.is_valid():
				fn.call()
		if tick.is_valid():
			tick.call(age)
		for m in mats:
			m.set_shader_parameter("age", age)


static func clock(parent: Node3D, label: String, at: Vector3, yaw: float, seconds: float) -> Clock:
	var node := Clock.new()
	node.name = label
	node.seconds = seconds
	parent.add_child(node)
	node.global_position = at
	node.global_rotation = Vector3(0, yaw, 0)
	return node


## One draw of an effect.
static func layer(root: Clock, label: String, mesh: Mesh, mat: ShaderMaterial, order := 0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	mat.render_priority = order
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	root.add_child(node)
	root.mats.append(mat)
	VfxBudget.track_decoration(node)
	return node


static func material(shader: Shader, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("grain", GRAIN)
	m.set_shader_parameter("age", 0.0)
	for key in params:
		m.set_shader_parameter(key, params[key])
	return m


static func rock_material(seconds: float, leave := 0.45, heat := 1.0) -> ShaderMaterial:
	return material(Q.ROCK, {"life": seconds, "leave": leave, "heat": heat, "cold_at": 0.8, "edge_color": EMBER})


## Dust and sparks; [param fire] the light inside it, [param reach] how far it shines.
static func dust_material(seconds: float, fire := Color("ff7a3c"), reach := 9.0, fire_at := Vector3(0, 0.4, 9)) -> ShaderMaterial:
	return material(Q.CLOUD, {"puffs": Q.PUFFS, "life": seconds, "leave": 0.35, "fire_at": fire_at, "fire_reach": reach, "fire_color": fire,
		"shade_color": Vector3(0.52, 0.42, 0.62)})


# ---------------------------------------------------------------------------
# Detail
# ---------------------------------------------------------------------------

## 2 everything, 1 medium quality or trimmed memory, 0 low quality, strict memory or the
## safe picture: the painted pieces alone.
static func level() -> int:
	if GameSettings.safe_picture:
		return 0
	return clampi(VfxBudget.quality() - MemoryGuard.pressure, 0, 2)


## Whether the meshes built so far are of the present level.
static func ready_for_level() -> bool:
	return _built_for == level()


## The shared mesh of [param kind] at the present level.
static func mesh(kind: String) -> ArrayMesh:
	var lv := level()
	if lv != _built_for:
		# Another level of detail: the old meshes go when the last effect with them ends.
		_built_for = lv
		_meshes.clear()
	var key := "%s%d" % [kind, lv]
	if _meshes.has(key):
		return _meshes[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	var out := make(kind, rng, [0.5, 0.75, 1.0][lv])
	_meshes[key] = out
	return out


const KINDS: Array[String] = ["claw", "claw_rock", "claw_dust", "tail", "tail_rock", "tail_dust", "rain", "rain_dust",
	"beam", "beam_ground", "beam_rock", "beam_dust", "gate", "moon", "ward", "wind_claw", "wind_tails", "wind_rain", "wind_beam",
	"wind_spirits", "wind_moon", "wind_roar", "wind_fall", "emerge", "emerge_rock", "emerge_dust", "roar", "fall", "seal", "petal"]


static func make(kind: String, rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	match kind:
		"claw": return _claw(rng, share)
		"claw_rock": return _claw_rock(rng, share)
		"claw_dust": return _claw_dust(rng, share)
		"tail": return _tail(rng, share)
		"tail_rock": return _tail_rock(rng, share)
		"tail_dust": return _tail_dust(rng, share)
		"rain": return _rain(rng, share)
		"rain_dust": return _rain_dust(rng, share)
		"beam": return _beam(rng, share)
		"beam_ground": return _beam_ground(rng, share)
		"beam_rock": return _beam_rock(rng, share)
		"beam_dust": return _beam_dust(rng, share)
		"gate": return _gate(rng, share)
		"moon": return _moon(rng, share)
		"ward": return _ward(rng, share)
		"emerge": return _emerge(rng, share)
		"emerge_rock": return _emerge_rock(rng, share)
		"emerge_dust": return _emerge_dust(rng, share)
		"roar": return _roar(rng, share)
		"fall": return _fall(rng, share)
		"seal": return _seal(rng, share)
		"petal": return _petal()
	return _wind(kind.trim_prefix("wind_"), rng, share)


# ---------------------------------------------------------------------------
# The brushes
# ---------------------------------------------------------------------------

const QUAD := [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(1, -1)]
const CELL := [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(1, 0)]


static func way(a: float) -> Vector3:
	return Vector3(sin(a), 0, cos(a))


## The mesh of a sheet whose pieces reach [param box] metres.
static func sealed(s: Q.Sheet, box: AABB) -> ArrayMesh:
	var m := s.done()
	m.custom_aabb = box
	return m


## Painted pieces (see shaders/fox_fx_blow.gdshader for what the numbers mean).
class Paint:
	extends Q.Sheet

	func _p(at: Vector3, uv_: Vector2, delay: float, life: float, a_: Vector4, b_: Vector4, kind: float, tone: float, seed_: float, fall := 0.0, power := 1.0) -> void:
		put(at, Color(1, 1, 1, power), uv_, Vector2(delay, life), a_, b_, Vector4(kind, tone, seed_, fall))

	func torn(at: Vector3, half_: Vector2, turn: float, delay: float, life: float, tone: float, seed_: float, y := 0.05, power := 0.96) -> void:
		var big := maxf(half_.x, half_.y)
		for q in QUAD:
			var o := Vector3(q.x * half_.x, 0, q.y * half_.y).rotated(Vector3.UP, turn)
			_p(at + o + Vector3.UP * y, q, delay, life, Vector4.ZERO, Vector4(big, 0, 0, 0), 0, tone, seed_, 0.0, power)

	## A crooked crack along [param pts].
	func crack(pts: Array, width: float, delay: float, life: float, tone: float, seed_: float, speed: float, start := 0.0, y := 0.08) -> void:
		var along := start
		var n := pts.size() - 1
		for i in n:
			var p0: Vector3 = pts[i]
			var p1: Vector3 = pts[i + 1]
			var l := p0.distance_to(p1)
			var wa := width * (1.0 - 0.85 * pow(float(i) / n, 1.6)) * 1.5
			var wb := width * (1.0 - 0.85 * pow(float(i + 1) / n, 1.6)) * 1.5
			var na: Vector3 = Q._miter(pts, i)
			var nb: Vector3 = Q._miter(pts, i + 1)
			var c := [[p0 - na * wa, -1.0, along], [p0 + na * wa, 1.0, along], [p1 + nb * wb, 1.0, along + l], [p1 - nb * wb, -1.0, along + l]]
			for j in [0, 1, 2, 0, 2, 3]:
				_p((c[j][0] as Vector3) + Vector3.UP * y, Vector2(c[j][1], c[j][2]), delay, life, Vector4.ZERO, Vector4(speed, 0, 0, 0), 1, tone, seed_)
			along += l

	func crooked(rng: RandomNumberGenerator, from: Vector3, to: Vector3, width: float, delay: float, life: float, tone: float, speed: float, bend := 0.45, step := 1.6, start := 0.0) -> void:
		var steps := maxi(2, int(from.distance_to(to) / step))
		var side := (to - from).normalized().cross(Vector3.UP)
		var pts: Array = []
		for i in steps + 1:
			pts.append(from.lerp(to, float(i) / steps) + side * (0.0 if i == 0 else rng.randf_range(0.3, 1.0) * bend * (1.0 if i % 2 == 0 else -1.0)))
		crack(pts, width, delay, life, tone, rng.randf(), speed, start)

	func ring(at: Vector3, r0: float, r1: float, band: float, delay: float, life: float, tone: float, sides := 48, power := 1.0) -> void:
		for i in sides:
			for q in CELL:
				var u: float = (float(i) + q.x) / sides
				_p(Vector3(sin(u * TAU), 0, cos(u * TAU)), Vector2(u, q.y), delay, life, Vector4(at.x, at.y, at.z, 0), Vector4(r0, r1, band, 0), 2, tone, 0.37, 0.0, power)

	## A crescent between two lines of points, foot and edge, drawn from the first point on.
	func crescent(foot: Array, edge: Array, delay: float, life: float, tone: float, seed_: float, sweep: float, stay: float, rows := 1) -> void:
		var n := foot.size() - 1
		for i in n:
			for r in rows:
				for q in CELL:
					var j := i + int(q.x)
					var v: float = (float(r) + q.y) / rows
					var f: Vector3 = foot[j]
					var e: Vector3 = edge[j]
					_p(f.lerp(e, v), Vector2(float(j) / n, v), delay, life, Vector4.ZERO, Vector4(sweep, stay, 0, 0), 3, tone, seed_)

	func flame(rng: RandomNumberGenerator, at: Vector3, wide: float, tall: float, delay: float, life: float, tone: float, speed := Vector3.ZERO, lean := Vector2.ZERO, drag := 3.0) -> void:
		var sd := rng.randf()
		for q in QUAD:
			_p(at, Vector2(q.x, q.y * 0.5 + 0.5), delay, life, Vector4(speed.x, speed.y, speed.z, drag), Vector4(wide, tall, lean.x, lean.y), 4, tone, sd)

	func petal(rng: RandomNumberGenerator, at: Vector3, size: float, delay: float, life: float, tone: float, speed: Vector3, drag := 1.6, fall := 3.0) -> void:
		var sd := rng.randf()
		var turn := rng.randf() * TAU
		var roll := rng.randf_range(-7, 7)
		for q in QUAD:
			_p(at, q, delay, life, Vector4(speed.x, speed.y, speed.z, drag), Vector4(size, 0, turn, roll), 5, tone, sd, fall)

	## A curtain of fire standing on [param pts]; it runs out [param run] metres along each
	## point's [param go].
	func curtain(pts: Array, go: Array, height: float, run: float, lean: float, delays: Array, life: float, tone: float, seed_: float, rows := 2, power := 1.0, round_ := 0.0) -> void:
		var along := 0.0
		for i in pts.size() - 1:
			# Closed round a middle, its flames meet again after a whole number of patterns.
			var l := (pts[i] as Vector3).distance_to(pts[i + 1]) if round_ <= 0.0 else round_ / (pts.size() - 1)
			for r in rows:
				for q in CELL:
					var j := i + int(q.x)
					var g: Vector3 = go[j]
					var v: float = (float(r) + q.y) / rows
					_p(pts[j], Vector2(along + l * q.x, v), delays[j], life, Vector4(g.x, 0, g.z, 0), Vector4(height, run, lean, 0), 6, tone, seed_, 0.0, power)
			along += l

	func round_curtain(at: Vector3, r: float, height: float, run: float, lean: float, delay: float, life: float, tone: float, seed_: float, sides := 24, rows := 2) -> void:
		var pts: Array = []
		var go: Array = []
		var delays: Array = []
		for i in sides + 1:
			var d := Vector3(sin(TAU * i / sides), 0, cos(TAU * i / sides))
			pts.append(at + d * r)
			go.append(d)
			delays.append(delay)
		curtain(pts, go, height, run, lean, delays, life, tone, seed_, rows, 1.0, maxf(10.0, roundf(TAU * (r + run * 0.45) / 10.0) * 10.0))

	func tail(length: float, width: float, delay: float, life: float, tone: float, seed_: float, steps := 26) -> void:
		for i in steps:
			for q in CELL:
				_p(Vector3.ZERO, Vector2(q.x * 2.0 - 1.0, (float(i) + q.y) / steps), delay, life, Vector4.ZERO, Vector4(length, width, 0, 0), 7, tone, seed_)

	func shaft(at: Vector3, wide: float, tall: float, delay: float, life: float, tone: float, seed_: float, power := 1.0) -> void:
		for q in QUAD:
			_p(at, Vector2(q.x, q.y * 0.5 + 0.5), delay, life, Vector4.ZERO, Vector4(wide, tall, 0, 0), 8, tone, seed_, 0.0, power)

	func flash(at: Vector3, r0: float, r1: float, delay: float, life: float, tone: float, seed_ := 0.3, power := 1.0) -> void:
		for q in QUAD:
			_p(at, q, delay, life, Vector4.ZERO, Vector4(r0, r1, 0, 0), 9, tone, seed_, 0.0, power)


## The stones written so far take the court's colours (the quake kit's are earth brown).
static func slate(s: Q.Solid) -> void:
	for i in s.d.size():
		if s.b[i].w > 0.0:
			# A flying stone shows its faces, not the lines between them.
			s.d[i] = Vector4(Q.FACE, Q.FACE, Q.FACE, s.d[i].w)
	for i in range(0, s.c.size(), 3):
		var lum := s.c[i].get_luminance() / 0.27
		var c: Color = STONE[(i / 48) % STONE.size()]
		c = Color(minf(c.r * lum, 1.0), minf(c.g * lum, 1.0), minf(c.b * lum, 1.0))
		for k in 3:
			s.c[i + k] = c


# ---------------------------------------------------------------------------
# กรงเล็บฉีกจันทร์: three crescents tear the floor from its right to its left
# ---------------------------------------------------------------------------

const CLAW_AT := [7.4, 11.6, 15.6]
const CLAW_SWEEP := 0.13


## A point of the i-th claw's arc: u 0..1 along it.
static func _claw_point(i: int, u: float) -> Vector3:
	var a := lerpf(FoxMoves.CLAW_HALF, -FoxMoves.CLAW_HALF, u) * 0.97
	return way(a) * (float(CLAW_AT[i]) + a * 1.5)


static func _claw(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	var n := int(round(lerpf(18.0, 30.0, (share - 0.5) * 2.0)))
	for i in 3:
		var d := 0.02 * float(i)
		# The gash: a furrow of torn stone and the slit in it.
		var pts: Array = []
		for k in 15:
			var u := float(k) / 14.0
			pts.append(_claw_point(i, u) + way(u * 9.0) * rng.randf_range(-0.25, 0.25))
		for k in 4:
			var u := (float(k) + 0.5) / 4.0
			var p := _claw_point(i, u)
			s.torn(p, Vector2(3.4 + 0.5 * i, 1.9), atan2(p.x, p.z), d + u * CLAW_SWEEP, 1.25, VERMILION, rng.randf())
		s.crack(pts, 0.62, d, 1.3, VERMILION, rng.randf(), float(CLAW_AT[i]) * 1.9 / CLAW_SWEEP)
	for i in 3:
		var d := 0.02 * float(i)
		var foot: Array = []
		var edge: Array = []
		for k in n + 1:
			var u := float(k) / n
			var p := _claw_point(i, u)
			var out := p.normalized()
			# Three slanting marks side by side: from high on the paw's side down into the floor.
			var high := (10.5 - 3.4 * i) * pow(1.0 - u, 1.25)
			var belly := (3.5 - 0.35 * i) * pow(sin(PI * clampf(u, 0.0, 1.0)), 0.8)
			foot.append(p + Vector3.UP * (0.05 + high))
			edge.append(p + Vector3.UP * (0.05 + high + belly * 0.92) + out * belly * 0.55)
		s.crescent(foot, edge, d, 0.62, VERMILION, rng.randf(), CLAW_SWEEP, 0.40, 2)
	# Foxfire torn loose behind the claws.
	for i in int(round(20 * share)):
		var c := i % 3
		var u := rng.randf()
		var p := _claw_point(c, u)
		s.flame(rng, p, rng.randf_range(0.55, 1.0), rng.randf_range(1.6, 3.0), 0.04 + u * CLAW_SWEEP, rng.randf_range(0.45, 0.8), FOXFIRE if i % 2 else VERMILION, p.normalized() * 3.0 + Vector3.LEFT * 4.0, Vector2(-0.4, 0.0))
	for i in int(round(52 * share)):
		var u := rng.randf()
		var p := _claw_point(i % 3, u)
		var v := p.normalized() * rng.randf_range(3.0, 11.0) + Vector3(rng.randf_range(-13, -3), rng.randf_range(3.0, 10.0), 0)
		s.petal(rng, p + Vector3.UP * rng.randf_range(0.4, 2.5), rng.randf_range(0.14, 0.34), 0.02 + u * CLAW_SWEEP, rng.randf_range(0.6, 1.2), FOXFIRE if i % 3 == 0 else VERMILION, v, 1.8, 7.0)
	return sealed(s, AABB(Vector3(-22, -1, -4), Vector3(44, 16, 28)))


static func _claw_rock(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Solid.new()
	for i in 3:
		var many := int(round((5 + i * 2) * share))
		for k in many:
			var u := (float(k) + rng.randf_range(0.2, 0.8)) / many
			var p := _claw_point(i, u)
			Q._plate(s, rng, p + p.normalized() * 0.5, rng.randf_range(1.5, 2.6), rng.randf_range(1.1, 1.8), rng.randf_range(0.45, 0.95), 0.01 + 0.02 * i + u * CLAW_SWEEP)
	var big := int(round(12 * share))
	for i in big + int(round(20 * share)):
		var u := rng.randf()
		var p := _claw_point(i % 3, u)
		var v := p.normalized() * rng.randf_range(2.0, 7.0) + Vector3(rng.randf_range(-7, 0), rng.randf_range(6.0, 12.0), 0)
		Q._chunk(s, rng, p + Vector3.UP * 0.4, rng.randf_range(0.35, 0.75) if i < big else rng.randf_range(0.12, 0.24), v, 0.02 + u * CLAW_SWEEP, i >= big)
	slate(s)
	return sealed(s, AABB(Vector3(-24, -2, -6), Vector3(48, 14, 34)))


static func _claw_dust(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Cards.new()
	for i in int(round(36 * share)):
		var c := i % 3
		var u := (float(i) + rng.randf()) / (36.0 * share)
		var p := _claw_point(c, u)
		var out := p.normalized()
		s.puff(rng, p + Vector3.UP * 0.5, Color(DUST.darkened(rng.randf() * 0.25), 0.62), 0.03 + u * CLAW_SWEEP, rng.randf_range(0.7, 1.15), out * rng.randf_range(5.0, 11.0) + Vector3(-2.5, rng.randf_range(0.6, 2.6), 0), 3.2, 0.7, rng.randf_range(1.7, 2.9), 1.7)
	for i in int(round(34 * share)):
		var u := rng.randf()
		var p := _claw_point(i % 3, u)
		s.needle(p + Vector3.UP * 0.6, EMBER if i % 3 else FIRE, u * CLAW_SWEEP, rng.randf_range(0.3, 0.55), p.normalized() * rng.randf_range(8, 20) + Vector3(rng.randf_range(-20, -6), rng.randf_range(3, 11), 0), rng.randf_range(0.05, 0.1), 0.10, 1.6, 10.0)
	return sealed(s, AABB(Vector3(-26, -1, -6), Vector3(52, 14, 36)))


# ---------------------------------------------------------------------------
# เก้าหางฟาดพสุธา: one strip
# ---------------------------------------------------------------------------

const TAIL_RUN := 0.10


static func _tail(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	var len_ := FoxMoves.TAIL_LEN
	for i in 5:
		var z := lerpf(5.5, len_ - 2.8, float(i) / 4.0)
		s.torn(Vector3(rng.randf_range(-0.3, 0.3), 0, z), Vector2(2.35, 4.3), rng.randf_range(-0.08, 0.08), z / len_ * TAIL_RUN, 1.15, VERMILION, rng.randf())
	s.crooked(rng, Vector3(0, 0, 2.0), Vector3(0, 0, len_ - 0.6), 0.75, 0.0, 1.15, VERMILION, len_ / TAIL_RUN, 0.55, 1.9)
	for i in int(round(8 * share)):
		var z := lerpf(6.0, len_ - 4.0, (float(i) + rng.randf()) / (8.0 * share))
		var side := 1.0 if i % 2 else -1.0
		s.crooked(rng, Vector3(0, 0, z), Vector3(side * rng.randf_range(1.6, 2.6), 0, z + rng.randf_range(1.0, 3.0)), 0.36, z / len_ * TAIL_RUN, 1.0, VERMILION, 40.0, 0.3, 1.1)
	# Fire leaps up behind the tail, from the fox outwards.
	var many := int(round(13 * share))
	for i in many:
		var u := (float(i) + rng.randf_range(0.2, 0.8)) / many
		var z := lerpf(4.5, len_ - 1.0, u)
		var x := rng.randf_range(-1.1, 1.1)
		s.flame(rng, Vector3(x, 0, z), rng.randf_range(0.9, 1.5), rng.randf_range(2.8, 5.2), 0.03 + u * TAIL_RUN, rng.randf_range(0.45, 0.75), FOXFIRE if i % 4 == 3 else VERMILION, Vector3(x * 1.6, 0, 3.0), Vector2(x * 0.18, 0.25))
	s.tail(len_, FoxMoves.TAIL_W * 1.12, 0.0, 0.62, VERMILION, rng.randf(), int(lerpf(16.0, 26.0, (share - 0.5) * 2.0)))
	s.flash(Vector3(0, 1.2, len_ * 0.72), 2.0, 5.5, 0.0, 0.22, VERMILION, 0.2, 0.9)
	for i in int(round(26 * share)):
		var z := rng.randf_range(5.0, len_)
		var x := rng.randf_range(-1.6, 1.6)
		s.petal(rng, Vector3(x, 0.6, z), rng.randf_range(0.14, 0.32), 0.02 + z / len_ * TAIL_RUN, rng.randf_range(0.6, 1.1), FOXFIRE if i % 3 == 0 else VERMILION, Vector3(x * 3.0, rng.randf_range(4, 11), rng.randf_range(0, 5)), 1.6, 8.0)
	return sealed(s, AABB(Vector3(-8, -1, -2), Vector3(16, 16, len_ + 6)))


static func _tail_rock(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Solid.new()
	var len_ := FoxMoves.TAIL_LEN
	var many := int(round(9 * share))
	for i in many:
		var u := (float(i) + rng.randf_range(0.2, 0.8)) / many
		var z := lerpf(6.0, len_ - 1.5, u)
		var side := 1.0 if i % 2 else -1.0
		var h := rng.randf_range(0.9, 1.7)
		# Slabs heaved up along both lips of the crack, leaning away from it.
		var up := Vector3(side * rng.randf_range(0.5, 1.0), 1.0, rng.randf_range(-0.1, 0.4)).normalized()
		Q._spire(s, rng, Vector3(side * rng.randf_range(0.9, 1.6), 0, z), h, h * rng.randf_range(0.42, 0.6), up, 0.01 + u * TAIL_RUN, 4)
	var big := int(round(7 * share))
	for i in big + int(round(12 * share)):
		var z := rng.randf_range(6.0, len_)
		var x := rng.randf_range(-1.2, 1.2)
		Q._chunk(s, rng, Vector3(x, 0.4, z), rng.randf_range(0.3, 0.6) if i < big else rng.randf_range(0.1, 0.22), Vector3(x * 2.5, rng.randf_range(5, 10), rng.randf_range(0, 4)), 0.02 + z / len_ * TAIL_RUN, i >= big)
	slate(s)
	return sealed(s, AABB(Vector3(-10, -2, -2), Vector3(20, 14, len_ + 10)))


static func _tail_dust(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Cards.new()
	var len_ := FoxMoves.TAIL_LEN
	var many := int(round(24 * share))
	for i in many:
		var u := (float(i) + rng.randf()) / many
		var side := 1.0 if i % 2 else -1.0
		s.puff(rng, Vector3(side * 0.8, 0.5, lerpf(4.0, len_ + 0.5, u)), Color(DUST.darkened(rng.randf() * 0.25), 0.55), 0.02 + u * TAIL_RUN, rng.randf_range(0.6, 1.0), Vector3(side * rng.randf_range(4.0, 9.0), rng.randf_range(0.6, 2.4), rng.randf_range(0, 3)), 3.4, 0.6, rng.randf_range(1.3, 2.3), 1.6)
	for i in int(round(16 * share)):
		var z := rng.randf_range(6.0, len_)
		s.needle(Vector3(0, 0.6, z), EMBER if i % 3 else FIRE, z / len_ * TAIL_RUN, rng.randf_range(0.3, 0.5), Vector3(rng.randf_range(-9, 9), rng.randf_range(6, 15), rng.randf_range(0, 9)), rng.randf_range(0.05, 0.09), 0.09, 1.5, 12.0)
	return sealed(s, AABB(Vector3(-10, -1, -2), Vector3(20, 14, len_ + 8)))


# ---------------------------------------------------------------------------
# ฝนเพลิงจิ้งจอก: where one comet lands
# ---------------------------------------------------------------------------

static func _rain(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	var r := FoxMoves.RAIN_R
	s.torn(Vector3.ZERO, Vector2(r, r), 0.0, 0.0, 1.0, FOXFIRE, 0.31)
	for i in int(round(6 * share)):
		var a := TAU * (float(i) + rng.randf_range(-0.2, 0.2)) / (6.0 * share)
		s.crooked(rng, way(a) * 0.4, way(a) * r * rng.randf_range(0.75, 0.98), 0.34, 0.0, 0.9, FOXFIRE, 40.0, 0.3, 1.2)
	s.ring(Vector3.UP * 0.1, 0.4, r * 1.02, 1.5, 0.0, 0.5, FOXFIRE, 32)
	# The splash: a crown of blue-white flame that opens outwards, one tongue in its middle.
	s.round_curtain(Vector3.ZERO, 0.8, 3.0, r * 0.66, 1.5, 0.0, 0.62, FOXFIRE, rng.randf(), int(lerpf(14.0, 22.0, (share - 0.5) * 2.0)))
	s.flame(rng, Vector3.ZERO, 1.7, 7.5, 0.0, 0.55, FOXFIRE)
	for i in int(round(7 * share)):
		var a := TAU * float(i) / (7.0 * share) + 0.3
		s.flame(rng, way(a) * 1.2, rng.randf_range(0.6, 0.95), rng.randf_range(1.8, 3.2), 0.02, rng.randf_range(0.5, 0.8), FOXFIRE, way(a) * rng.randf_range(4.0, 8.0), Vector2(sin(a), cos(a)) * 0.45)
	s.flash(Vector3(0, 1.0, 0), 1.2, 3.6, 0.0, 0.14, FOXFIRE, 0.6)
	for i in int(round(20 * share)):
		var a := rng.randf() * TAU
		s.petal(rng, way(a) * 0.6 + Vector3.UP * 0.5, rng.randf_range(0.12, 0.30), rng.randf() * 0.03, rng.randf_range(0.55, 1.0), FOXFIRE if i % 4 else VERMILION, way(a) * rng.randf_range(2.0, 8.0) + Vector3.UP * rng.randf_range(4, 11), 1.6, 9.0)
	return sealed(s, AABB(Vector3(-8, -1, -8), Vector3(16, 13, 16)))


static func _rain_dust(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Cards.new()
	for i in int(round(12 * share)):
		var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / (12.0 * share)
		s.puff(rng, way(a) * 0.8 + Vector3.UP * 0.4, Color(DUST.lightened(rng.randf() * 0.15), 0.5), 0.02, rng.randf_range(0.6, 0.95), way(a) * rng.randf_range(8.0, 12.0) + Vector3.UP * rng.randf_range(0.3, 1.5), 3.4, 0.5, rng.randf_range(1.1, 1.8), 1.3)
	for i in int(round(12 * share)):
		var a := rng.randf() * TAU
		s.needle(way(a) * 0.4 + Vector3.UP * 0.5, Color("d8f6ff"), 0.0, rng.randf_range(0.25, 0.45), way(a) * rng.randf_range(4, 12) + Vector3.UP * rng.randf_range(8, 18), rng.randf_range(0.04, 0.08), 0.09, 1.6, 12.0)
	return sealed(s, AABB(Vector3(-9, -1, -9), Vector3(18, 12, 18)))


# ---------------------------------------------------------------------------
# ลำแสงเก้าหางล้างผลาญ
# ---------------------------------------------------------------------------

static func _beam(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Sheet.new()
	var sides := int(round(lerpf(14.0, 22.0, (share - 0.5) * 2.0)))
	var rows := int(round(lerpf(12.0, 20.0, (share - 0.5) * 2.0)))
	var tube := func(piece: int) -> void:
		for r in rows:
			for i in sides:
				for q in CELL:
					s.put(Vector3.ZERO, Color.WHITE, Vector2((float(i) + q.x) / sides, pow((float(r) + q.y) / rows, 1.7)), Vector2(piece, 0), Vector4.ZERO, Vector4.ZERO)
	var ribbon := func(phase: float, near: float) -> void:
		var steps := int(round(56 * share))
		for i in steps:
			for q in CELL:
				s.put(Vector3.ZERO, Color(phase, near, 0), Vector2(q.x * 2.0 - 1.0, (float(i) + q.y) / steps), Vector2(2, phase), Vector4.ZERO, Vector4.ZERO)
	var ribbons := 3 if share < 0.6 else 4
	for i in ribbons:
		ribbon.call(float(i) / ribbons, 0.0)
	tube.call(0)
	tube.call(1)
	for i in ribbons:
		ribbon.call(float(i) / ribbons, 1.0)
	for i in (2 if share < 0.6 else 4):
		for k in 24:
			for q in CELL:
				s.put(Vector3.ZERO, Color.WHITE, Vector2(q.x * 2.0 - 1.0, (float(k) + q.y) / 24.0), Vector2(3, float(i) / 4.0), Vector4.ZERO, Vector4.ZERO)
	for i in int(round(70 * share)):
		var sd := rng.randf()
		for q in QUAD:
			s.put(Vector3.ZERO, Color(sd, 0, 0), q, Vector2(5, 0), Vector4.ZERO, Vector4.ZERO)
	for q in QUAD:
		s.put(Vector3.ZERO, Color.WHITE, q, Vector2(4, 0), Vector4.ZERO, Vector4.ZERO)
	return sealed(s, AABB(Vector3(-12, -1, -2), Vector3(24, 24, FoxMoves.BEAM_LEN + 6)))


static func _beam_ground(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	var len_ := FoxMoves.BEAM_LEN
	var half_ := FoxMoves.BEAM_W * 0.5
	var stay := 2.0
	for i in 7:
		var z := lerpf(8.0, len_ - 4.5, float(i) / 6.0)
		s.torn(Vector3(rng.randf_range(-0.4, 0.4), 0, z), Vector2(half_ + 0.5, 6.4), rng.randf_range(-0.06, 0.06), z / len_ * 0.12, stay, VERMILION, rng.randf())
	for k in 3:
		var x := (float(k) - 1.0) * 2.7
		s.crooked(rng, Vector3(x * 0.4, 0, 4.0), Vector3(x, 0, len_ - 1.0), 0.9, 0.0, stay, VERMILION, len_ / 0.12, 0.8, 3.4)
	# Fire stands along both edges and leans away from the light.
	for side in [-1.0, 1.0]:
		var pts: Array = []
		var go: Array = []
		var delays: Array = []
		var steps := int(round(26 * share))
		for i in steps + 1:
			var z := lerpf(4.0, len_, float(i) / steps)
			pts.append(Vector3(side * (half_ - 0.7), 0, z))
			go.append(Vector3(side, 0, 0))
			delays.append(z / len_ * 0.12)
		s.curtain(pts, go, 4.2, 0.9, 1.0, delays, 1.7, VERMILION, rng.randf())
	for i in int(round(16 * share)):
		var side := 1.0 if i % 2 else -1.0
		var z := lerpf(9.0, len_, (float(i) + rng.randf()) / (16.0 * share))
		s.flame(rng, Vector3(side * (half_ - 0.4), 0, z), rng.randf_range(0.8, 1.4), rng.randf_range(3.0, 5.5), 0.05 + rng.randf() * 0.7, rng.randf_range(0.6, 0.9), FOXFIRE if i % 3 == 0 else VERMILION, Vector3(side * 2.0, 0, 5.0), Vector2(side * 0.25, 0.3))
	return sealed(s, AABB(Vector3(-12, -1, -2), Vector3(24, 14, len_ + 8)))


static func _beam_rock(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Solid.new()
	var len_ := FoxMoves.BEAM_LEN
	var half_ := FoxMoves.BEAM_W * 0.5
	var many := int(round(16 * share))
	for i in many:
		var u := (float(i) + rng.randf_range(0.2, 0.8)) / many
		var side := 1.0 if i % 2 else -1.0
		var h := rng.randf_range(1.2, 2.3)
		var up := Vector3(side * rng.randf_range(0.5, 1.0), 1.0, rng.randf_range(0.0, 0.5)).normalized()
		Q._spire(s, rng, Vector3(side * (half_ - rng.randf_range(0.0, 0.8)), 0, lerpf(9.0, len_ - 2.0, u)), h, h * rng.randf_range(0.4, 0.6), up, 0.02 + u * 0.12, 4)
	var big := int(round(14 * share))
	for i in big + int(round(18 * share)):
		var side := 1.0 if i % 2 else -1.0
		var z := rng.randf_range(10.0, len_)
		Q._chunk(s, rng, Vector3(side * half_ * 0.8, 0.5, z), rng.randf_range(0.4, 0.8) if i < big else rng.randf_range(0.14, 0.26), Vector3(side * rng.randf_range(2, 7), rng.randf_range(6, 12), rng.randf_range(2, 8)), 0.04 + rng.randf() * 0.5, i >= big)
	slate(s)
	return sealed(s, AABB(Vector3(-16, -3, -2), Vector3(32, 16, len_ + 18)))


static func _beam_dust(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Cards.new()
	var len_ := FoxMoves.BEAM_LEN
	var half_ := FoxMoves.BEAM_W * 0.5
	var many := int(round(44 * share))
	for i in many:
		var side := 1.0 if i % 2 else -1.0
		var z := lerpf(8.0, len_, (float(i) + rng.randf()) / many)
		s.puff(rng, Vector3(side * half_ * 0.8, 0.6, z), Color(DUST.darkened(rng.randf() * 0.2), 0.62), 0.03 + z / len_ * 0.12 + rng.randf() * 0.6, rng.randf_range(0.8, 1.2), Vector3(side * rng.randf_range(6, 12), rng.randf_range(0.6, 2.6), rng.randf_range(2, 7)), 2.8, 1.0, rng.randf_range(2.2, 3.6), 1.7)
	for i in int(round(30 * share)):
		var side := 1.0 if i % 2 else -1.0
		var z := rng.randf_range(10.0, len_)
		s.needle(Vector3(side * half_ * 0.7, 1.0, z), EMBER if i % 3 else FIRE, rng.randf() * 0.9, rng.randf_range(0.3, 0.5), Vector3(side * rng.randf_range(4, 14), rng.randf_range(4, 13), rng.randf_range(8, 24)), rng.randf_range(0.05, 0.1), 0.09, 1.4, 10.0)
	return sealed(s, AABB(Vector3(-22, -1, -2), Vector3(44, 14, len_ + 16)))


# ---------------------------------------------------------------------------
# ปลุกวิญญาณจิ้งจอก: a gate of foxfire
# ---------------------------------------------------------------------------

static func _gate(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	s.torn(Vector3.ZERO, Vector2(2.3, 2.3), 0.0, 0.0, 1.5, FOXFIRE, 0.7)
	s.ring(Vector3.UP * 0.1, 2.9, 1.5, 0.9, 0.0, 0.9, FOXFIRE, 28)
	s.ring(Vector3.UP * 0.12, 0.3, 2.6, 0.8, 0.25, 0.7, FOXFIRE, 28)
	s.round_curtain(Vector3.ZERO, 1.7, 3.4, -0.9, -0.5, 0.0, 1.2, FOXFIRE, rng.randf(), 20)
	s.flame(rng, Vector3.ZERO, 1.2, 5.4, 0.12, 0.8, FOXFIRE)
	for i in int(round(16 * share)):
		var a := rng.randf() * TAU
		s.petal(rng, way(a) * rng.randf_range(0.6, 1.9) + Vector3.UP * 0.2, rng.randf_range(0.10, 0.24), rng.randf() * 0.5, rng.randf_range(0.6, 1.0), FOXFIRE if i % 5 else VERMILION, Vector3(-sin(a), 0, cos(a)) * 1.5 + Vector3.UP * rng.randf_range(3, 7), 1.0, 0.0)
	return sealed(s, AABB(Vector3(-4, -1, -4), Vector3(8, 9, 8)))


# ---------------------------------------------------------------------------
# จันทร์สีเลือดล้างภพ
# ---------------------------------------------------------------------------

## Places spread evenly over the disc of [param r] metres.
static func _spread(n: int, r: float, from := 0.0) -> Array:
	var out: Array = []
	for i in n:
		out.append(way(float(i) * 2.399963 + 0.7) * lerpf(from, r, sqrt((float(i) + 0.5) / n)))
	return out


static func _moon(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	var r := FoxMoves.MOON_R
	s.ring(Vector3.UP * 0.14, 2.0, r, 9.0, 0.0, 0.9, BLOOD, 72)
	for p: Vector3 in _spread(int(round(74 * share)), r - 3.0, 5.0):
		var d := p.length() / 260.0 + rng.randf() * 0.10
		s.shaft(p, rng.randf_range(1.0, 2.6), 44.0, d, rng.randf_range(0.5, 0.95), BLOOD, rng.randf(), 0.92)
	for p: Vector3 in _spread(int(round(120 * share)), r - 2.0, 6.0):
		var d := p.length() / 190.0 + rng.randf() * 0.25
		s.flame(rng, p.rotated(Vector3.UP, 0.9), rng.randf_range(1.0, 2.0), rng.randf_range(2.6, 6.0), d, rng.randf_range(0.6, 1.0), BLOOD, p.normalized() * 2.0)
	return sealed(s, AABB(Vector3(-r, -1, -r), Vector3(r * 2, 48, r * 2)))


static func _ward(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Sheet.new()
	var sides := int(round(lerpf(18.0, 28.0, (share - 0.5) * 2.0)))
	for c in FoxMoves.MOON_SAFE:
		for i in sides:
			for q in CELL:
				var u: float = (float(i) + q.x) / sides
				s.put(Vector3(sin(u * TAU), 0, cos(u * TAU)), Color.WHITE, Vector2(u, q.y), Vector2(0, c), Vector4.ZERO, Vector4.ZERO)
		for k in 4:
			for q in CELL:
				s.put(Vector3.ZERO, Color.WHITE, Vector2(q.x * 2.0 - 1.0, pow((float(k) + q.y) / 4.0, 1.8)), Vector2(1, c), Vector4.ZERO, Vector4.ZERO)
		for q in QUAD:
			s.put(Vector3.ZERO, Color.WHITE, q, Vector2(2, c), Vector4.ZERO, Vector4.ZERO)
		for i in int(round(14 * share)):
			var a := rng.randf() * TAU
			var p := way(a) * sqrt(rng.randf())
			var sd := rng.randf()
			for q in QUAD:
				s.put(p, Color(sd, 0, 0), q, Vector2(3, c), Vector4.ZERO, Vector4.ZERO)
		var rows := 5
		for k in rows:
			for i in sides:
				for q in CELL:
					var u: float = (float(i) + q.x) / sides
					var v: float = (float(k) + q.y) / rows
					var e := v * PI * 0.5
					s.put(Vector3(sin(u * TAU) * cos(e), sin(e), cos(u * TAU) * cos(e)), Color.WHITE, Vector2(u, v), Vector2(4, c), Vector4.ZERO, Vector4.ZERO)
	return sealed(s, AABB(Vector3(-32, -1, -32), Vector3(64, 56, 64)))


# ---------------------------------------------------------------------------
# The gathering
# ---------------------------------------------------------------------------

class Wind:
	extends Q.Sheet

	func _w(piece: int, place: int, uv_: Vector2, sizes: Vector2, tone: float, r: float, g := 0.5, power := 1.0, at := Vector3.ZERO) -> void:
		put(at, Color(r, g, 0, power), uv_, Vector2(piece, place), Vector4(sizes.x, sizes.y, 0, tone), Vector4.ZERO)

	func heart(place: int, size: float, ahead: float, tone: float, power := 1.0) -> void:
		for q in QUAD:
			_w(0, place, q, Vector2(size, ahead), tone, 0.0, 0.5, power)

	func streaks(rng: RandomNumberGenerator, place: int, n: int, reach: float, wide: float, tone: float, second := -1.0) -> void:
		for i in n:
			var r := rng.randf()
			var g := rng.randf()
			for q in QUAD:
				_w(1, place, q, Vector2(reach, wide), tone if second < 0.0 or i % 3 else second, r, g)

	func ring(place: int, reach: float, band: float, tone: float, phase: float, sides := 28, outwards := false) -> void:
		for i in sides:
			for q in CELL:
				var u: float = (float(i) + q.x) / sides
				put(Vector3(cos(u * TAU), sin(u * TAU), 0), Color(phase, 0.5, 0, 0.9), Vector2(u, q.y), Vector2(2, place), Vector4(reach, band, 1.0 if outwards else 0.0, tone), Vector4.ZERO)

	func wisp(place: int, wide: float, tall: float, tone: float, r: float) -> void:
		for q in QUAD:
			_w(3, place, Vector2(q.x, q.y * 0.5 + 0.5), Vector2(wide, tall), tone, r)

	func strip(piece: int, place: int, wide: float, tone: float, r: float, steps: int) -> void:
		for i in steps:
			for q in CELL:
				_w(piece, place, Vector2(q.x * 2.0 - 1.0, (float(i) + q.y) / steps), Vector2(wide, 0), tone, r)


static func _wind(kind: String, rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Wind.new()
	match kind:
		"claw":
			s.streaks(rng, 0, int(round(34 * share)), 6.5, 0.16, VERMILION, FOXFIRE)
			for i in 3:
				for k in 6:
					for q in CELL:
						s._w(7, 0, Vector2(q.x * 2.0 - 1.0, (float(k) + q.y) / 6.0), Vector2(1.05, 8.0), VERMILION, float(i) * 0.5)
			s.heart(0, 2.2, 2.5, VERMILION)
		"tails":
			for i in 9:
				s.streaks(rng, i, int(round(6 * share)), 4.0, 0.14, VERMILION, FOXFIRE)
				s.wisp(i, 1.7, 5.2, VERMILION, rng.randf())
				s.wisp(i, 0.95, 3.2, FOXFIRE, rng.randf())
			for i in 9:
				s.strip(6, i, 1.0, VERMILION, rng.randf(), 18)
		"rain":
			for i in 9:
				s.strip(4, i, 0.65, FOXFIRE, rng.randf(), 12)
				s.wisp(i, 1.3, 4.0, FOXFIRE, rng.randf())
			for i in 14:
				s.strip(5, i, 1.5, FOXFIRE, rng.randf(), 10)
		"beam":
			s.streaks(rng, 0, int(round(80 * share)), 13.0, 0.22, VERMILION, FOXFIRE)
			for i in 9:
				s.strip(4, i, 0.5, FOXFIRE if i % 2 else VERMILION, rng.randf(), 10)
			for i in 3:
				s.ring(0, 9.0, 1.1, VERMILION if i != 1 else FOXFIRE, float(i) / 3.0)
			s.heart(0, 4.4, 3.0, VERMILION)
		"spirits":
			for i in 9:
				s.wisp(i, 1.2, 3.8, FOXFIRE, rng.randf())
			for i in FoxMoves.SPIRITS:
				s.strip(5, i, 0.85, FOXFIRE, rng.randf(), 10)
		"fall":
			for i in 9:
				s.strip(4, i, 1.1, FOXFIRE, rng.randf(), 16)
				s.wisp(i, 1.8, 5.0, FOXFIRE, rng.randf())
		"roar":
			for i in 5:
				s.ring(0, 20.0 + 3.0 * i, 6.5, VERMILION if i % 2 == 0 else FOXFIRE, 0.15 * i, 40, true)
		_:
			for i in 9:
				s.strip(4, i, 0.95, BLOOD, rng.randf(), 14)
				s.wisp(i, 1.8, 5.4, BLOOD, rng.randf())
	return sealed(s, AABB(Vector3(-40, -2, -40), Vector3(80, 60, 80)))


# ---------------------------------------------------------------------------
# Out of the stone, the roar, back into the stone
# ---------------------------------------------------------------------------

static func _emerge(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	s.torn(Vector3.ZERO, Vector2(11, 11), 0.0, 0.0, 2.6, FOXFIRE, 0.4)
	for i in int(round(11 * share)):
		var a := TAU * (float(i) + rng.randf_range(-0.25, 0.25)) / (11.0 * share)
		s.crooked(rng, way(a) * 2.0, way(a) * rng.randf_range(13, 22), 0.85, 0.02, 2.6, FOXFIRE if i % 3 else VERMILION, 70.0, 0.8, 2.6)
	s.ring(Vector3.UP * 0.14, 3.0, 54.0, 7.0, 0.04, 1.3, FOXFIRE, 72)
	s.ring(Vector3.UP * 0.12, 3.0, 30.0, 4.0, 0.22, 1.1, VERMILION, 48)
	# A wall of foxfire runs out with the shock.
	s.round_curtain(Vector3.ZERO, 6.0, 5.4, 44.0, 2.4, 0.04, 1.25, FOXFIRE, rng.randf(), 56, 2)
	# The column: curtains one inside the other, the innermost the tallest.
	s.round_curtain(Vector3.ZERO, 5.4, 11.0, 3.4, 2.8, 0.0, 1.5, FOXFIRE, rng.randf(), 30)
	s.round_curtain(Vector3.ZERO, 3.8, 22.0, 1.2, 1.0, 0.05, 1.9, FOXFIRE, rng.randf(), 26, 3)
	s.round_curtain(Vector3.ZERO, 2.2, 32.0, 0.4, 0.3, 0.1, 2.1, VERMILION, rng.randf(), 20, 3)
	for i in int(round(26 * share)):
		var a := rng.randf() * TAU
		var p := way(a) * rng.randf_range(5.0, 12.0)
		s.flame(rng, p, rng.randf_range(1.2, 2.2), rng.randf_range(4.0, 8.5), 0.05 + rng.randf() * 0.3, rng.randf_range(0.9, 1.6), VERMILION if i % 3 == 0 else FOXFIRE, way(a) * rng.randf_range(4, 9), Vector2(sin(a), cos(a)) * 0.3)
	s.flash(Vector3(0, 6, 0), 5.0, 15.0, 0.0, 0.34, FOXFIRE, 0.4)
	for i in int(round(90 * share)):
		var a := rng.randf() * TAU
		s.petal(rng, way(a) * 3.0 + Vector3.UP * rng.randf_range(1, 9), rng.randf_range(0.22, 0.5), rng.randf() * 0.25, rng.randf_range(1.2, 2.4), VERMILION if i % 4 == 0 else FOXFIRE, way(a) * rng.randf_range(6, 26) + Vector3.UP * rng.randf_range(5, 20), 1.3, 4.0)
	return sealed(s, AABB(Vector3(-55, -1, -55), Vector3(110, 40, 110)))


static func _emerge_rock(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Solid.new()
	for i in int(round(9 * share)):
		var a := TAU * (float(i) + rng.randf_range(-0.2, 0.2)) / (9.0 * share)
		var h := rng.randf_range(2.2, 4.2)
		Q._spire(s, rng, way(a) * rng.randf_range(7.5, 10.5), h, h * 0.42, (Vector3.UP + way(a) * rng.randf_range(0.5, 1.0)).normalized(), 0.02 + rng.randf() * 0.06, 5)
	var big := int(round(30 * share))
	for i in big + int(round(34 * share)):
		var a := rng.randf() * TAU
		Q._chunk(s, rng, way(a) * rng.randf_range(1.0, 3.0) + Vector3.UP * rng.randf_range(1.0, 6.0), rng.randf_range(0.7, 1.7) if i < big else rng.randf_range(0.2, 0.42), way(a) * rng.randf_range(5, 17) + Vector3.UP * rng.randf_range(7, 17), rng.randf() * 0.06, i >= big)
	slate(s)
	return sealed(s, AABB(Vector3(-42, -5, -42), Vector3(84, 30, 84)))


static func _emerge_dust(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Q.Cards.new()
	var many := int(round(52 * share))
	for i in many:
		var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / many
		s.puff(rng, way(a) * 3.0 + Vector3.UP * 0.8, Color(DUST.lightened(rng.randf() * 0.15), 0.8), 0.03 + rng.randf() * 0.05, rng.randf_range(1.2, 1.9), way(a) * rng.randf_range(30, 42) + Vector3.UP * rng.randf_range(1, 4), 2.4, 1.6, rng.randf_range(3.2, 5.2), 1.6)
	for i in int(round(50 * share)):
		var a := rng.randf() * TAU
		var open := rng.randf() * 1.1
		var dir := way(a) * sin(open) + Vector3.UP * cos(open)
		s.needle(dir * 2.0 + Vector3.UP * 2.0, Color("d8f6ff") if i % 3 else EMBER, rng.randf() * 0.1, rng.randf_range(0.5, 0.9), dir * rng.randf_range(22, 44), rng.randf_range(0.07, 0.14), 0.13, 1.5, 10.0)
	return sealed(s, AABB(Vector3(-28, -1, -28), Vector3(56, 40, 56)))


## Rings on the ground and rings of shaken air round the head (its height is the node's own).
static func _roar(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	for i in 3:
		s.ring(Vector3.UP * (0.12 + 0.02 * i), 5.0, 26.0 + 10.0 * i, 5.0 - i, 0.02 + 0.22 * i, 0.95, VERMILION, 56, 0.9)
	for i in int(round(30 * share)):
		var a := TAU * float(i) / (30.0 * share)
		var p := way(a) * 6.5
		s.flame(rng, p, rng.randf_range(1.0, 1.7), rng.randf_range(3.5, 7.0), 0.04 + rng.randf() * 0.4, rng.randf_range(0.7, 1.1), FOXFIRE if i % 3 == 0 else VERMILION, p.normalized() * rng.randf_range(6, 14), Vector2(sin(a), cos(a)) * 0.5)
	for i in int(round(70 * share)):
		var a := rng.randf() * TAU
		s.petal(rng, way(a) * rng.randf_range(4, 9) + Vector3.UP * rng.randf_range(0.5, 9.0), rng.randf_range(0.18, 0.42), rng.randf() * 0.4, rng.randf_range(0.9, 1.7), FOXFIRE if i % 3 == 0 else VERMILION, way(a) * rng.randf_range(10, 28) + Vector3.UP * rng.randf_range(1, 8), 1.6, 2.0)
	return sealed(s, AABB(Vector3(-48, -1, -48), Vector3(96, 24, 96)))


## Where the fox stood: a last ring over the court, foxfire where its paws were, sparks.
static func _fall(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	s.torn(Vector3.ZERO, Vector2(8, 8), 0.0, 0.0, 3.4, FOXFIRE, 0.52)
	s.ring(Vector3.UP * 0.12, 5.0, 40.0, 5.0, 0.0, 1.6, FOXFIRE, 64)
	s.round_curtain(Vector3.ZERO, 5.5, 12.0, -1.5, -0.6, 0.0, 2.2, FOXFIRE, rng.randf(), 30, 2)
	for i in int(round(24 * share)):
		var a := rng.randf() * TAU
		var p := way(a) * rng.randf_range(1.0, 7.0)
		s.flame(rng, p, rng.randf_range(1.0, 1.8), rng.randf_range(3.5, 7.5), rng.randf() * 1.6, rng.randf_range(0.9, 1.5), FOXFIRE if i % 4 else VERMILION, Vector3(0, 0.8, 0))
	for i in int(round(70 * share)):
		var a := rng.randf() * TAU
		s.petal(rng, way(a) * rng.randf_range(1, 4) + Vector3.UP * rng.randf_range(1, 10), rng.randf_range(0.25, 0.6), rng.randf() * 0.4, rng.randf_range(1.6, 3.0), FOXFIRE if i % 4 else VERMILION, way(a) * rng.randf_range(4, 16) + Vector3.UP * rng.randf_range(2, 9), 1.2, 1.2)
	s.flash(Vector3(0, 6, 0), 4.0, 12.0, 0.0, 0.4, FOXFIRE, 0.45, 0.9)
	return sealed(s, AABB(Vector3(-42, -1, -42), Vector3(84, 24, 84)))


static func _seal(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Paint.new()
	for i in 3:
		s.ring(Vector3.UP * (0.12 + 0.02 * i), 24.0 - 5.0 * i, 3.5, 3.0, 0.25 * i, 1.4, FOXFIRE if i % 2 == 0 else VERMILION, 48, 0.95)
	s.round_curtain(Vector3.ZERO, 8.0, 13.0, -4.2, -2.5, 0.1, 2.0, FOXFIRE, rng.randf(), 28, 3)
	s.round_curtain(Vector3.ZERO, 5.0, 20.0, -2.6, -1.2, 0.5, 1.8, FOXFIRE, rng.randf(), 22, 3)
	s.flash(Vector3(0, 4, 0), 2.0, 9.0, 1.9, 0.4, FOXFIRE, 0.4, 0.9)
	s.ring(Vector3.UP * 0.12, 2.0, 16.0, 3.0, 1.95, 0.8, FOXFIRE, 48)
	return sealed(s, AABB(Vector3(-26, -1, -26), Vector3(52, 26, 52)))


static func _petal() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, -1, 0), Vector3(-1, 1, 0), Vector3(1, 1, 0), Vector3(1, -1, 0)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m
