extends Node3D
## What ล็อกเป้าจากฟ้า draws from its release on (chatur_thunderbolt.gd): a gunsight on every
## foe, two streams of rockets into a storm, the rockets that fall on every mark and what they
## leave. A kit (its name starts with "_"), cosmetic only: the skill's script deals the blows.
##
## The whole field is a handful of draws, whatever the number of foes: the sights, the small
## rockets, the great ones, the blasts of the ripples, those of the last blow, the storm. Each
## is one MultiMesh (or mesh) placed by its shader (shaders/sky_lock*.gdshader) from the marks'
## places, the only thing sent each frame, so a foe that walks keeps its sight and its rockets.
## The meshes are sculpted here once and kept.
##
##   var sky := SkyLock.open(field, caster, foes, own, alive)   # at the release; frees itself
##   sky.close()                                                # the cast was cut short
##
## It follows the marks by itself: a foe that dies breaks its sight, the last blow breaks all.

const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const SIGHT := preload("res://shaders/sky_lock_sight.gdshader")
const ROCKET := preload("res://shaders/sky_lock_rocket.gdshader")
const BLAST := preload("res://shaders/sky_lock_blast.gdshader")
const STORM := preload("res://shaders/sky_lock_storm.gdshader")
const DUSK := preload("res://shaders/sky_lock_dusk.gdshader")

const MARKS := 12
## The sights: the first one's moment, the time between two (less in a crowd), how long one
## takes to lock.
const LOCK_FROM := 0.05
const LOCK_STEP := 0.09
const LOCK_SPAN := 0.62
const SNAP := 0.26
## The guns: when they start, the time between two pairs of rockets, how long a rocket climbs.
const FIRE_FROM := 0.28
const FIRE_STEP := 0.085
const FIRE_PAIRS := 8
const CLIMB := 0.42
## How high over the gunslinger's feet the great guns hang.
const GUNS_UP := 2.5
## How long a rocket falls: a small one, a great one.
const FALL := 0.5
const GREAT_FALL := 0.75
## How high the threads reach.
const SKY := 11.0
## The storm's light over the hero's view, and how thick it lies while the cloud hangs there,
## and for the blink of the great blow.
const DUSK_LIGHT := Color(0.05, 0.1, 0.16)
const DIM := 0.34
const DROP := 0.72
## The storm's half width as it is built, in metres.
const BANK := 7.0
## Smoke and scorched ground after the last blow.
const AFTER := 1.5
const NEVER := 1.0e4

## The parts of a rocket or a gun, as their shader knows them.
enum {HULL, TRIM, LIT, NOSE, FLAME, TAIL, FORK, HOOP}

static var _meshes := {}

var clock := 0.0
var last := 3.0
var closing := -1.0
## Tests: how many draws it holds.
var draws := 0

var _own := false
var _alive := Callable()
var _foes: Array[Node3D] = []
var _marks := PackedVector4Array()
var _feet := PackedVector4Array()
var _mats: Array[ShaderMaterial] = []
var _storm: ShaderMaterial
var _dusk: ShaderMaterial
var _bank := Transform3D.IDENTITY
var _ticks := 0
var _shots := 0
var _loosed := false
var _caster: WeakRef


# ---------------------------------------------------------------------------
# The show
# ---------------------------------------------------------------------------

## The show of a cast by [param who] on [param foes], under [param field]. [param own]: the
## hero's (its sounds; an AI's is leaner). [param alive]: is this foe still standing?
static func open(field: Node3D, who: Node3D, foes: Array[Node3D], own: bool, alive: Callable) -> Node3D:
	if not is_instance_valid(field) or not field.is_inside_tree() or not is_instance_valid(who):
		return null
	var sky: Node3D = new()
	sky.name = "SkyLock"
	field.add_child(sky)
	sky.top_level = true
	sky.global_transform = Transform3D.IDENTITY
	sky._begin(who, foes, own, alive)
	return sky


func _begin(who: Node3D, foes: Array[Node3D], own: bool, alive: Callable) -> void:
	_own = own
	_alive = alive
	_caster = weakref(who)
	last = ChaturSkillData.ends_at(&"gunslinger")
	var rich := own and not K.lean()
	_foes = foes.slice(0, MARKS)
	_bank = bank_frame(who, own)
	_marks.resize(MARKS)
	_feet.resize(MARKS)
	var n := _foes.size()
	for i in MARKS:
		_feet[i] = Vector4(0, 0.4, NEVER, NEVER)
	for i in n:
		_feet[i].z = lock_at(i, n)
	_follow()
	if n > 0:
		_sights(n)
	_climb(who, 4 if not rich else FIRE_PAIRS)
	_fall(n, rich)
	if rich:
		_gather()
	if own:
		_darken()
	_send()


## When the sight of mark [param i] of [param n] comes up.
static func lock_at(i: int, n: int) -> float:
	return LOCK_FROM + minf(LOCK_STEP, LOCK_SPAN / float(maxi(n - 1, 1))) * float(i)


## The guns' line of fire from [param who]: how they point, in the plane the camera sees.
static func aim_frame(who: Node3D) -> Basis:
	var camera := who.get_viewport().get_camera_3d() if who.is_inside_tree() else null
	var back := Kit.flat(camera.global_position - who.global_position) if camera else Vector3(0, 0, 1)
	back = back.normalized() if back.length() > 0.1 else Vector3(0, 0, 1)
	var up := (Vector3.UP * 0.8 - back * 0.6).normalized()
	var right := Vector3.UP.cross(back).normalized()
	return Basis(right, up, right.cross(up).normalized())


## Where the storm hangs: along the top edge of the hero's own view, wherever the camera
## looks from, its face to it, and never lower than over the heads; over an AI caster,
## behind it. Its width is the picture's, its height its own.
static func bank_frame(who: Node3D, own: bool) -> Transform3D:
	var frame := aim_frame(who)
	var back := frame.x.cross(Vector3.UP).normalized()
	var at := Kit.flat(who.global_position)
	var camera := who.get_viewport().get_camera_3d() if who.is_inside_tree() else null
	if camera == null or not own or camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
		return Transform3D(Basis(frame.x, Vector3.UP, back), at + back * -4.0 + Vector3.UP * 8.5)
	var cb := camera.global_basis.orthonormalized()
	var half := tan(deg_to_rad(camera.fov) * 0.5)
	var ray := -cb.z + cb.y * half * 0.97
	var far := maxf((at - camera.global_position).dot(-cb.z) + 3.0, 6.0)
	var eye := camera.global_position.y - who.global_position.y
	if ray.y < -0.01:
		far = minf(far, maxf((eye - 4.4) / -ray.y, 4.0))
	elif ray.y > 0.01:
		far = clampf(far, (4.4 - eye) / ray.y, maxf((11.0 - eye) / ray.y, 6.0))
	var view := camera.get_viewport().get_visible_rect().size
	var tall := clampf(far * half * 0.14, 0.65, 1.6)
	var wide := clampf(far * half * view.x / maxf(view.y, 1.0) * 0.98 / BANK, 0.7, 2.6)
	return Transform3D(Basis(cb.x * wide, cb.y * tall, cb.z * tall), camera.global_position + ray * far)


func close() -> void:
	if closing < 0.0:
		closing = clock


func _process(delta: float) -> void:
	clock += delta
	_follow()
	_send()
	if _own:
		_sounds()
	if clock > last + AFTER or (closing >= 0.0 and clock > closing + 0.2):
		queue_free()


## Every mark where its foe stands now; one that fell keeps its last place, its sight breaks.
func _follow() -> void:
	for i in _foes.size():
		var foe: Variant = _foes[i]
		if _feet[i].w < clock:
			continue
		if not is_instance_valid(foe) or (_alive.is_valid() and not bool(_alive.call(foe))):
			_feet[i].w = clock
			continue
		var at := Kit.hit_point(foe)
		var body := Kit.body(foe)
		_marks[i] = Vector4(at.x, at.y, at.z, clampf(0.66 + 0.8 * body, 0.95, 2.6))
		_feet[i] = Vector4(foe.global_position.y, body, _feet[i].z, last)


func _send() -> void:
	var shut := 1.0 if closing < 0.0 else clampf(1.0 - (clock - closing) / 0.2, 0.0, 1.0)
	for mat in _mats:
		mat.set_shader_parameter("now", clock)
		mat.set_shader_parameter("shut", shut)
		mat.set_shader_parameter("marks", _marks)
		mat.set_shader_parameter("feet", _feet)
	var flash := thunder(clock, last)
	if _storm:
		_storm.set_shader_parameter("flash", flash)
	if _dusk:
		_dusk.set_shader_parameter("shade", Color(DUSK_LIGHT, dusk(clock, last, flash) * shut))


## How dark the day is under the storm: more as the cloud gathers, less as the lightning
## flickers, most for a blink as the great rockets strike (the bolts blaze, nothing goes
## white), and it clears.
static func dusk(t: float, blow: float, flash: float) -> float:
	var out := DIM * smoothstep(0.15, 0.9, t) * (1.0 - 0.6 * flash * (1.0 - smoothstep(blow - 0.3, blow - 0.1, t)))
	out = lerpf(out, DROP, smoothstep(blow - 0.16, blow - 0.03, t))
	return out * (1.0 - smoothstep(blow + 0.14, blow + 0.6, t))


## How hard the lightning runs in the storm: as it swallows the rockets, a growl in the
## silence, as they break out, and all of it before the great blow.
static func thunder(t: float, blow: float) -> float:
	var out := 0.0
	for hit: Array in [[0.75, 0.5], [1.0, 0.55], [1.22, 0.7], [1.42, 0.45], [1.6, 1.0], [1.8, 0.8], [2.0, 0.7], [blow - GREAT_FALL, 1.0], [blow, 1.0]]:
		var since := t - float(hit[0])
		if since >= 0.0:
			out = maxf(out, float(hit[1]) * exp(-since * 6.5))
	return out


func _sounds() -> void:
	var n := _foes.size()
	while _ticks < n and clock >= lock_at(_ticks, n) + SNAP * 0.7:
		AudioManager.play_sfx(&"switch", -9.0, 0.0, 1.25 + 0.05 * float(_ticks))
		_ticks += 1
	var who: Variant = _caster.get_ref()
	while _shots < FIRE_PAIRS and clock >= FIRE_FROM + FIRE_STEP * float(_shots):
		if is_instance_valid(who):
			SkillSound.gun_shot(who, 1.0 if _shots % 2 == 0 else -1.0, true)
		_shots += 1
	if not _loosed and clock >= last - GREAT_FALL + 0.15:
		_loosed = true
		AudioManager.play_sfx(&"gun_volley", -7.0, 0.0, 0.8)


# ---------------------------------------------------------------------------
# The pieces
# ---------------------------------------------------------------------------

static func paint(shader: Shader) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	return mat


## One draw: [param places] (numbers its shader reads) and [param whom], one a copy.
func _swarm(kind: String, shader: Shader, places: Array[Transform3D], whom: Array[Color], priority: int) -> ShaderMaterial:
	if places.is_empty() or not VfxBudget.can_decorate():
		return null
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = mesh(kind)
	many.instance_count = places.size()
	for i in places.size():
		many.set_instance_transform(i, places[i])
		many.set_instance_custom_data(i, whom[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	return _put(node, shader, priority)


func _put(node: GeometryInstance3D, shader: Shader, priority: int) -> ShaderMaterial:
	var mat := paint(shader)
	mat.render_priority = priority
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	VfxBudget.track_decoration(node)
	var at := Kit.flat((_caster.get_ref() as Node3D).global_position)
	node.custom_aabb = node.global_transform.affine_inverse() * AABB(at - Vector3(30, 8, 30), Vector3(60, 40, 60))
	_mats.append(mat)
	draws += 1
	return mat


func _sights(n: int) -> void:
	var places: Array[Transform3D] = []
	var whom: Array[Color] = []
	for i in n:
		places.append(Transform3D.IDENTITY)
		whom.append(Color(i, 0, 0, 0))
	var mat := _swarm("sight", SIGHT, places, whom, 2)
	if mat:
		mat.set_shader_parameter("snap", SNAP)
		mat.set_shader_parameter("last", last)
		mat.set_shader_parameter("sky", SKY)


## A flight as the rocket's shader reads it.
static func flight(from: Vector3, by: Vector3, to: Vector3, start: float, seconds: float, size: float) -> Transform3D:
	return Transform3D(Basis(from, by, to), Vector3(start, seconds, size))


var _small: Array[Transform3D] = []
var _small_whom: Array[Color] = []


## Two streams corkscrew round each other out of the guns and into the storm.
func _climb(who: Node3D, pairs: int) -> void:
	var frame := aim_frame(who)
	var step := FIRE_STEP * float(FIRE_PAIRS) / float(pairs)
	for k in pairs:
		for side: float in [-1.0, 1.0]:
			var seed := K.rand(float(k) * 2.3 + side)
			var from := muzzle(who, frame, side)
			var to := _bank * Vector3(side * (1.0 + 2.6 * seed) - side * 0.8, -0.2, 0.2)
			var by := from + frame.y * from.distance_to(to) * 0.45 + frame.x * side * 1.1
			var start := FIRE_FROM + step * (float(k) + (0.0 if side < 0.0 else 0.5))
			_small.append(flight(from, by, to, start, CLIMB, 0.95))
			_small_whom.append(Color(-1, 0.25 * side + 0.06 * float(k), 0.42, 2.0 * side))


## Where a gun's muzzle is ([param side] -1 left, 1 right), as the camera sees them.
static func muzzle(who: Node3D, frame: Basis, side: float) -> Vector3:
	return who.global_position + Vector3.UP * GUNS_UP + frame.x * side * 1.85 + frame.y * 2.4


## The ripples' rockets and the great ones, with what they do where they land.
func _fall(n: int, rich: bool) -> void:
	var beats := ChaturSkillData.beats(&"gunslinger")
	var spots := n
	var ghosts: Array[Vector3] = []
	if n == 0:
		# Nobody in reach: they come down all the same, round the caster.
		spots = 5
		for i in spots:
			ghosts.append((_caster.get_ref() as Node3D).global_position + K.scatter(i + 1, spots + 1, 7.0))
	# Few foes: the more rockets for each, and the greater the great ones.
	var each := clampi(roundi(14.0 / float(spots)), 1, 5) if rich else 1
	var grand := lerpf(1.75, 1.0, clampf(float(spots - 1) / 6.0, 0.0, 1.0))
	var floor_y := (_caster.get_ref() as Node3D).global_position.y
	var hits: Array[Transform3D] = []
	var hits_whom: Array[Color] = []
	var great: Array[Transform3D] = []
	var great_whom: Array[Color] = []
	var blows: Array[Transform3D] = []
	var blows_whom: Array[Color] = []
	for i in spots:
		var spot := ghosts[i] if n == 0 else Vector3(_marks[i].x, _marks[i].y, _marks[i].z)
		var mark := -1.0 if n == 0 else float(i)
		var body := _feet[i].y
		var here := _bank.affine_inverse() * spot
		for r in beats.size() - 1:
			var when := float(beats[r][0])
			for j in each:
				var salt := K.rand(float(i) * 5.1 + float(r) * 1.7 + float(j) * 9.3)
				var swing := 1.0 if (i + r + j) % 2 == 0 else -1.0
				var from := _bank * Vector3(clampf(here.x * 0.55 + swing * (0.6 + 1.6 * salt), -BANK * 0.85, BANK * 0.85), -0.35, 0.3)
				var to := Vector3(swing * 0.35 * salt, 0.25 * (salt - 0.5), 0.3 * (0.5 - salt)) * (0.5 + body)
				var by := from.lerp(spot, 0.42) + _bank.basis.x.normalized() * swing * (2.0 + 2.4 * salt) + Vector3.UP * (1.6 + 1.4 * salt)
				# A volley of its own, not a heap: they land within a blink of each other.
				var start := when - FALL - 0.09 * salt
				_small.append(flight(from, by, to if n > 0 else spot + to, start, when - start, 0.9))
				_small_whom.append(Color(mark, salt, 0.16, 1.5 * swing))
			hits.append(Transform3D(Basis(Vector3.ZERO if n > 0 else spot, Vector3(when, (0.62 + 0.45 * body) * lerpf(1.0, grand, 0.4), K.rand(float(i) + 3.7 * float(r))), Vector3.UP), Vector3.ZERO))
			hits_whom.append(Color(mark, 0, 0, 0))
		var tilt := 1.0 if here.x > 0.0 else -1.0
		var top := _bank * Vector3(clampf(here.x * 0.7, -BANK * 0.8, BANK * 0.8), 1.2, -0.4)
		var over := Vector3(spot.x, maxf(top.y, spot.y) + 4.5, spot.z) + _bank.basis.x.normalized() * tilt * 1.6
		great.append(flight(top, over, Vector3.ZERO if n > 0 else spot, last - GREAT_FALL, GREAT_FALL, clampf(1.7 + 0.8 * body, 2.0, 3.2) * grand))
		great_whom.append(Color(mark, K.rand(float(i) + 0.4), 0.0, 0.0))
		blows.append(Transform3D(Basis(Vector3.ZERO if n > 0 else spot, Vector3(last, clampf(0.95 + 0.5 * body, 1.15, 2.2) * grand, K.rand(float(i) * 1.9 + 0.2)), top - Vector3(spot.x, _feet[i].x if n > 0 else floor_y, spot.z)), Vector3.ZERO))
		blows_whom.append(Color(mark, 0, 0, 0))
	_swarm("rocket", ROCKET, _small, _small_whom, 1)
	var mat := _swarm("great_rocket", ROCKET, great, great_whom, 1)
	if mat:
		mat.set_shader_parameter("great", 1.0)
		mat.set_shader_parameter("tail", 0.2)
	_swarm("hit", BLAST, hits, hits_whom, 0)
	mat = _swarm("blow" if rich else "blow_lean", BLAST, blows, blows_whom, 0)
	if mat:
		mat.set_shader_parameter("great", 1.0)


func _gather() -> void:
	if not VfxBudget.can_decorate():
		return
	var node := MeshInstance3D.new()
	node.mesh = mesh("storm")
	node.transform = _bank
	_storm = _put(node, STORM, 0)
	_storm.set_shader_parameter("rise", 0.12)
	_storm.set_shader_parameter("leave", last + 0.1)


func _darken() -> void:
	if not VfxBudget.can_decorate():
		return
	var node := MeshInstance3D.new()
	var sheet := QuadMesh.new()
	node.mesh = sheet
	_dusk = _put(node, DUSK, -100)
	_mats.erase(_dusk)


# ---------------------------------------------------------------------------
# The sculptures
# ---------------------------------------------------------------------------

static func mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"sight": _meshes[kind] = _sight()
			"rocket": _meshes[kind] = _rocket(false)
			"great_rocket": _meshes[kind] = _rocket(true)
			"hit": _meshes[kind] = _blast(false, true)
			"blow": _meshes[kind] = _blast(true, true)
			"blow_lean": _meshes[kind] = _blast(true, false)
			"storm": _meshes[kind] = _cloud()
			"gun": _meshes[kind] = _gun()
	return _meshes[kind]


## All of them ahead of the first cast (AscendUlt.warm_class), and its shaders drawn once.
static func warm(slicer: SceneTree = null) -> void:
	for kind in ["sight", "rocket", "great_rocket", "hit", "blow", "storm", "gun"]:
		mesh(kind)
		await FrameSlicer.pace(slicer)
	await warm_shaders(slicer)


static var _drawn := false


## A speck of each shader before the camera for a moment, so that the browser compiles them
## while nothing happens and not at the first release (ShaderWarm does it for everybody's
## effects; these only for who has the skill).
static func warm_shaders(slicer: SceneTree = null) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var camera := tree.root.get_camera_3d() if tree and tree.root else null
	if _drawn or camera == null:
		return
	_drawn = true
	var speck := QuadMesh.new()
	speck.size = Vector2.ONE * 0.002
	for shader: Shader in [SIGHT, ROCKET, BLAST, STORM, DUSK]:
		# One a frame while somebody plays.
		if slicer != null:
			await slicer.process_frame
			if not is_instance_valid(camera):
				return
		var node: GeometryInstance3D
		if shader == STORM or shader == DUSK:
			node = MeshInstance3D.new()
			(node as MeshInstance3D).mesh = speck
		else:
			var many := MultiMesh.new()
			many.transform_format = MultiMesh.TRANSFORM_3D
			many.use_custom_data = true
			many.mesh = speck
			many.instance_count = 1
			node = MultiMeshInstance3D.new()
			(node as MultiMeshInstance3D).multimesh = many
		node.material_override = paint(shader)
		node.custom_aabb = AABB(-Vector3.ONE, Vector3.ONE * 2.0)
		node.position = Vector3(0, 0, -1)
		camera.add_child(node)
		tree.create_timer(0.3).timeout.connect(node.queue_free)


## The clay the pieces are made of: triangles with a part, two flat numbers and four more.
class Clay:
	var st := SurfaceTool.new()
	var part := 0
	var tag := 0.0
	var extra := Color(0, 0, 0, 0)
	var tint := Color.WHITE

	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)

	func dot(p: Vector3, n: Vector3, uv: Vector2) -> void:
		st.set_color(tint)
		st.set_normal(n)
		st.set_uv(uv)
		st.set_uv2(Vector2(part, tag))
		st.set_custom(0, extra)
		st.add_vertex(p)

	func tri(a: Vector3, b: Vector3, c: Vector3, ua := Vector2.ZERO, ub := Vector2.ZERO, uc := Vector2.ZERO) -> void:
		var n := (b - a).cross(c - a).normalized()
		dot(a, n, ua)
		dot(b, n, ub)
		dot(c, n, uc)

	## A flat plate through [param points] (a fan from the first), [param thick] through.
	func plate(points: Array, normal: Vector3, thick: float) -> void:
		var off := normal.normalized() * thick * 0.5
		for i in range(1, points.size() - 1):
			tri(points[0] + off, points[i] + off, points[i + 1] + off)
			tri(points[0] - off, points[i + 1] - off, points[i] - off)
		for i in points.size():
			var a: Vector3 = points[i]
			var b: Vector3 = points[(i + 1) % points.size()]
			tri(a - off, b - off, b + off)
			tri(a - off, b + off, a + off)

	## A body turned on a lathe: rings of [how far along the axis, radius], from [param origin].
	## UV: round it, along it.
	func lathe(rings: Array, axis: Vector3, origin := Vector3.ZERO, sides := 8, hard := false) -> void:
		var z := axis.normalized()
		var x := z.cross(Vector3.UP if absf(z.y) < 0.9 else Vector3.RIGHT).normalized()
		var y := z.cross(x)
		for i in rings.size() - 1:
			var a: Array = rings[i]
			var b: Array = rings[i + 1]
			var rise := Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1]))
			var slope := Vector2(rise.x, -rise.y).normalized()
			for j in sides:
				var u0 := float(j) / float(sides)
				var u1 := float(j + 1) / float(sides)
				var o0 := x * cos(u0 * TAU) + y * sin(u0 * TAU)
				var o1 := x * cos(u1 * TAU) + y * sin(u1 * TAU)
				var flat_out := (o0 + o1).normalized()
				var n0 := ((flat_out if hard else o0) * slope.x + z * slope.y).normalized()
				var n1 := ((flat_out if hard else o1) * slope.x + z * slope.y).normalized()
				var p := origin + z * float(a[0]) + o0 * float(a[1])
				var q := origin + z * float(a[0]) + o1 * float(a[1])
				var r := origin + z * float(b[0]) + o1 * float(b[1])
				var s := origin + z * float(b[0]) + o0 * float(b[1])
				for v: Array in [[p, n0, u0, a[0]], [s, n0, u0, b[0]], [r, n1, u1, b[0]], [p, n0, u0, a[0]], [r, n1, u1, b[0]], [q, n1, u1, a[0]]]:
					dot(v[0], v[1], Vector2(float(v[2]), float(v[3])))

	func ring(at: Vector3, axis: Vector3, radius: float, thick: float, n := 16, sides := 4) -> void:
		var z := axis.normalized()
		var x := z.cross(Vector3.UP if absf(z.y) < 0.9 else Vector3.RIGHT).normalized()
		var y := z.cross(x)
		for i in n:
			for j in sides:
				var quad := []
				for c: Array in [[0, 0], [1, 0], [1, 1], [0, 1]]:
					var a := TAU * float(i + int(c[0])) / float(n)
					var b := TAU * float(j + int(c[1])) / float(sides)
					var o := x * cos(a) + y * sin(a)
					var nn := o * cos(b) + z * sin(b)
					quad.append([at + o * radius + nn * thick, nn, Vector2(float(i + int(c[0])) / float(n), b / TAU)])
				for k in [0, 1, 2, 0, 2, 3]:
					dot(quad[k][0], quad[k][1], quad[k][2])

	func commit() -> ArrayMesh:
		return st.commit()


## The sight's card, cut into splinters round its middle; its thread; its ring on the ground.
static func _sight() -> Mesh:
	var c := Clay.new()
	c.part = 2
	var flat := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for q: Vector2 in flat:
		c.dot(Vector3(q.x, q.y, 0), Vector3.BACK, q)
	c.part = 1
	for q: Vector2 in flat:
		var up := q.y * 0.5 + 0.5
		c.dot(Vector3(q.x, up, 0), Vector3.BACK, Vector2(q.x, up))
	c.part = 0
	var dice := RandomNumberGenerator.new()
	dice.seed = 41
	var hoops := []
	for row: Array in [[4, 0.4], [7, 0.95], [7, 1.9]]:
		var hoop := []
		for k in int(row[0]):
			var a := TAU * (float(k) + 0.5 * dice.randf_range(-0.6, 0.6)) / float(row[0]) + float(row[1])
			hoop.append(Vector2(cos(a), sin(a)) * float(row[1]) * (dice.randf_range(0.86, 1.14) if float(row[1]) < 1.5 else 1.0))
		hoops.append(hoop)
	var cuts := []
	var first: Array = hoops[0]
	for k in first.size():
		cuts.append([Vector2.ZERO, first[k], first[(k + 1) % first.size()]])
	for h in hoops.size() - 1:
		var inner: Array = hoops[h]
		var outer: Array = hoops[h + 1]
		# Walk both hoops round, always taking the step that lags behind.
		var i := 0
		var j := 0
		while i < inner.size() or j < outer.size():
			var a: Vector2 = inner[i % inner.size()]
			var b: Vector2 = outer[j % outer.size()]
			if j >= outer.size() or (i < inner.size() and float(i) / inner.size() < float(j) / outer.size()):
				cuts.append([a, b, inner[(i + 1) % inner.size()]])
				i += 1
			else:
				cuts.append([a, b, outer[(j + 1) % outer.size()]])
				j += 1
	for cut: Array in cuts:
		var mid: Vector2 = (cut[0] + cut[1] + cut[2]) / 3.0
		c.extra = Color(mid.x, mid.y, dice.randf(), 0)
		for k in 3:
			var q: Vector2 = cut[k]
			c.tint = [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)][k]
			c.dot(Vector3(q.x, q.y, 0), Vector3.BACK, q)
	return c.commit()


## A thunder rocket one metre long, its nose at the origin, its tail along +Z: a glowing
## spearhead, a hull wound with lightning, gold collars, four crooked fins, a flame, the tail.
## [param great]: broader fins, a hoop round its waist, two boosters.
static func _rocket(great: bool) -> Mesh:
	var c := Clay.new()
	var n := 14 if great else 10
	for part: int in [TAIL, FORK]:
		c.part = part
		for i in n:
			var v0 := float(i) / float(n)
			var v1 := float(i + 1) / float(n)
			for q: Array in [[-1.0, v0], [1.0, v0], [1.0, v1], [-1.0, v0], [1.0, v1], [-1.0, v1]]:
				c.dot(Vector3(float(q[0]), 0, 0), Vector3.BACK, Vector2(float(q[0]), float(q[1])))
	var z := Vector3(0, 0, 1)
	var sides := 10 if great else 7
	c.part = NOSE
	c.lathe([[-0.16, 0.0], [0.0, 0.075], [0.14, 0.115], [0.2, 0.1]], z, Vector3.ZERO, 4 if great else 5, true)
	c.part = TRIM
	c.lathe([[0.17, 0.1], [0.19, 0.155], [0.25, 0.155], [0.27, 0.12]], z, Vector3.ZERO, sides)
	c.part = HULL
	c.lathe([[0.25, 0.115], [0.42, 0.158], [0.62, 0.158], [0.8, 0.12]], z, Vector3.ZERO, sides)
	c.part = TRIM
	c.lathe([[0.78, 0.12], [0.8, 0.165], [0.87, 0.165], [0.9, 0.11], [1.0, 0.135], [0.98, 0.09]], z, Vector3.ZERO, sides)
	c.part = FLAME
	c.lathe([[0.97, 0.1], [1.12, 0.12], [1.62, 0.0]], z, Vector3.ZERO, 6)
	for k in 4:
		var a := TAU * (float(k) + 0.5) / 4.0
		var o := Vector3(cos(a), sin(a), 0)
		var side := o.cross(z)
		var w := 1.25 if great else 1.0
		# A fin is a bolt of lightning: out, back in, out again to its barb.
		c.part = TRIM
		c.plate([o * 0.12 + z * 0.5, o * 0.36 * w + z * 0.86, o * 0.27 * w + z * 0.86, o * 0.12 + z * 0.8], side, 0.035)
		c.part = LIT
		c.plate([o * 0.2 * w + z * 0.82, o * 0.31 * w + z * 0.84, o * 0.5 * w + z * 1.24, o * 0.13 + z * 0.94], side, 0.03)
		if great:
			c.part = TRIM
			c.plate([o * 0.1 + z * 0.24, o * 0.25 + z * 0.44, o * 0.13 + z * 0.42], side, 0.03)
	if great:
		c.part = LIT
		c.ring(z * 0.52, z, 0.235, 0.022, 18, 4)
		for side: float in [-1.0, 1.0]:
			var at := Vector3(side * 0.235, 0, 0)
			c.part = NOSE
			c.lathe([[0.36, 0.0], [0.5, 0.05]], z, at, 5)
			c.part = HULL
			c.lathe([[0.5, 0.055], [0.86, 0.06]], z, at, 6)
			c.part = FLAME
			c.lathe([[0.97, 0.055], [1.4, 0.0]], z, at, 5)
	return c.commit()


## A forked bolt as a flat figure: [param line] its nodes from the sky (y 1) to the ground (0).
static func _bolt_ribbon(c: Clay, line: Array, width: float, taper: float) -> void:
	for i in line.size() - 1:
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		var wa := width * lerpf(1.0, taper, float(i) / float(line.size() - 1))
		var wb := width * lerpf(1.0, taper, float(i + 1) / float(line.size() - 1))
		for q: Array in [[a, -wa], [a, wa], [b, wb], [a, -wa], [b, wb], [b, -wb]]:
			var at: Vector2 = q[0]
			c.extra = Color(at.x, at.y, 0, 0)
			c.dot(Vector3(float(q[1]), 0, 0), Vector3.BACK, Vector2(signf(float(q[1])), at.y))


## What one blow leaves (roles: sky_lock_blast.gdshader). [param great]: the last one, with its
## star, bolt, smoke and chips; [param full]: all of the smoke and sparks.
static func _blast(great: bool, full: bool) -> Mesh:
	var c := Clay.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	var flat := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for part in ([0, 1] if great else [1]):
		c.part = part
		for q: Vector2 in flat:
			c.dot(Vector3(q.x, q.y, 0), Vector3.UP, q)
	if great:
		c.part = 6
		for i in (5 if full else 3):
			var a := TAU * float(i) / 5.0 + dice.randf()
			c.extra = Color(cos(a), dice.randf_range(0.7, 1.5), sin(a), dice.randf())
			_pebble(c, dice)
		c.part = 3
		# Heads of smoke, each a big puff low down and a small one that rolls off its top.
		for i in (5 if full else 4):
			var a := TAU * (float(i) + dice.randf_range(-0.25, 0.25)) / (5.0 if full else 4.0)
			var out := dice.randf_range(0.6, 1.1)
			c.extra = Color(cos(a) * out, dice.randf_range(0.1, 0.4), sin(a) * out, dice.randf_range(0.6, 1.0))
			_ball(c, 9, 6)
			if full:
				a += dice.randf_range(-0.45, 0.45)
				c.extra = Color(cos(a) * out * 0.75, dice.randf_range(0.8, 1.25), sin(a) * out * 0.75, dice.randf_range(0.0, 0.4))
				_ball(c, 8, 5)
		c.part = 2
		_bolt_ribbon(c, [Vector2(0, 1.0), Vector2(0.42, 0.86), Vector2(0.05, 0.8), Vector2(-0.5, 0.62), Vector2(-0.08, 0.57), Vector2(0.4, 0.37), Vector2(0.0, 0.33), Vector2(0.22, 0.14), Vector2(0, 0)], 0.32, 0.62)
		_bolt_ribbon(c, [Vector2(-0.5, 0.62), Vector2(-1.0, 0.52), Vector2(-0.8, 0.47), Vector2(-1.4, 0.32)], 0.16, 0.1)
		_bolt_ribbon(c, [Vector2(0.4, 0.37), Vector2(0.95, 0.27), Vector2(0.8, 0.22), Vector2(1.3, 0.08)], 0.16, 0.1)
	c.part = 4
	for i in ((16 if full else 8) if great else 6):
		var a := dice.randf() * TAU
		var rise := dice.randf_range(0.15, 0.95)
		var d := Vector3(cos(a), rise * 1.4, sin(a)).normalized()
		c.extra = Color(d.x, d.y, d.z, dice.randf())
		for q: Vector2 in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0)]:
			c.dot(Vector3(q.x, q.y, 0), Vector3.BACK, q)
	# The burst: a ragged star, white at its heart.
	c.part = 5
	c.extra = Color(0, 0, 0, 0)
	var spikes := 11 if great else 8
	var line := []
	for i in spikes * 2:
		var a := TAU * float(i) / float(spikes * 2)
		var r := dice.randf_range(0.8, 1.25) if i % 2 == 0 else dice.randf_range(0.4, 0.5)
		line.append(Vector3(cos(a), sin(a), 0) * r)
	for i in line.size():
		c.dot(Vector3.ZERO, Vector3.BACK, Vector2.ZERO)
		c.dot(line[i], Vector3.BACK, Vector2(1, 0))
		c.dot(line[(i + 1) % line.size()], Vector3.BACK, Vector2(1, 0))
	return c.commit()


static func _pebble(c: Clay, dice: RandomNumberGenerator) -> void:
	var tops := []
	for k in 4:
		var a := TAU * float(k) / 4.0 + dice.randf_range(-0.3, 0.3)
		tops.append(Vector3(cos(a), dice.randf_range(-0.2, 0.2), sin(a)) * dice.randf_range(0.7, 1.1))
	for k in 4:
		var a: Vector3 = tops[k]
		var b: Vector3 = tops[(k + 1) % 4]
		c.tri(a, Vector3(0.1, 0.8, 0), b)
		c.tri(b, Vector3(0, -0.7, 0.1), a)


## A unit ball; its points are the directions the shader blows it up along.
static func _ball(c: Clay, sides: int, rows: int, squash := 1.0) -> void:
	var at := func(i: int, j: int) -> Vector3:
		var v := PI * float(i) / float(rows)
		var u := TAU * float(j) / float(sides)
		return Vector3(sin(v) * cos(u), cos(v) * squash, sin(v) * sin(u))
	for i in rows:
		for j in sides:
			var a: Vector3 = at.call(i, j)
			var b: Vector3 = at.call(i, j + 1)
			var d: Vector3 = at.call(i + 1, j)
			var e: Vector3 = at.call(i + 1, j + 1)
			for v in ([a, e, d] if i == 0 else [a, b, e] if i == rows - 1 else [a, b, e, a, e, d]):
				c.dot(v, (v as Vector3).normalized(), Vector2.ZERO)


## The storm: a long bank of puffs, great ones behind, a ragged belly before them, and the
## bolts that crawl over its face (+Z).
static func _cloud() -> Mesh:
	var c := Clay.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 23
	c.part = 0
	# An arch: its ends hang lower than its middle, so it frames the field and hides little.
	for i in 13:
		var u := lerpf(-1.0, 1.0, float(i) / 12.0)
		c.tint = Color(dice.randf(), 0, 0)
		c.extra = Color(u * BANK + dice.randf_range(-0.2, 0.2), 0.75 - 0.9 * u * u + dice.randf_range(-0.1, 0.2), -0.6, dice.randf_range(1.15, 1.45))
		_ball(c, 14, 8, 0.86)
	for i in 17:
		var u := lerpf(-1.0, 1.0, float(i) / 16.0)
		c.tint = Color(dice.randf(), 0, 0)
		c.extra = Color(u * BANK + dice.randf_range(-0.2, 0.2), 0.05 - 0.95 * u * u + dice.randf_range(-0.15, 0.2), 0.5 + dice.randf_range(-0.2, 0.35), dice.randf_range(0.62, 0.95))
		_ball(c, 14, 8, 0.88)
	c.part = 1
	for i in 6:
		var x := lerpf(-BANK * 0.75, BANK * 0.75, (float(i) + 0.5) / 6.0)
		c.tint = Color(dice.randf(), 0, 0)
		var way := signf(dice.randf() - 0.5)
		var line := [Vector2(0, 0.5), Vector2(0.45, 0.12), Vector2(0.15, -0.05), Vector2(0.75, -0.6), Vector2(0.5, -0.75), Vector2(0.95, -1.7)]
		for k in line.size() - 1:
			var a: Vector2 = line[k]
			var b: Vector2 = line[k + 1]
			var wa := lerpf(0.16, 0.015, float(k) / float(line.size() - 1))
			var wb := lerpf(0.16, 0.015, float(k + 1) / float(line.size() - 1))
			c.extra = Color(x, -0.1 - 0.9 * pow(x / BANK, 2.0), 1.65, 1.0)
			for q: Array in [[a, -wa], [a, wa], [b, wb], [a, -wa], [b, wb], [b, -wb]]:
				var at: Vector2 = q[0]
				c.dot(Vector3((at.x + float(q[1])) * way, at.y, 0), Vector3.BACK, Vector2(signf(float(q[1])), 0))
	return c.commit()


## One of the two great guns, 2.3 m long, its barrel along +X, its back towards +Y: a broad
## barrel, a drum with lit chambers, a grip that sweeps down and back, so that it reads as a
## pistol from across the field.
static func _gun() -> Mesh:
	var c := Clay.new()
	var x := Vector3.RIGHT
	var bore := Vector3(0, 0.08, 0)
	# The barrel: eight-sided, one gold collar at either end, a lit rail along both its flanks.
	c.part = HULL
	c.lathe([[0.2, 0.2], [1.1, 0.165], [1.32, 0.165]], x, bore, 8, true)
	c.lathe([[0.2, 0.095], [1.02, 0.085], [1.08, 0.0]], x, Vector3(0, -0.17, 0), 6)
	c.part = TRIM
	c.lathe([[0.2, 0.18], [0.22, 0.24], [0.32, 0.24], [0.34, 0.18]], x, bore, 8, true)
	c.lathe([[0.94, 0.15], [0.96, 0.21], [1.03, 0.21], [1.05, 0.15]], x, bore, 8, true)
	c.lathe([[1.28, 0.16], [1.34, 0.24], [1.46, 0.29], [1.49, 0.24], [1.36, 0.13]], x, bore, 10)
	c.part = NOSE
	c.lathe([[1.36, 0.15], [1.4, 0.0]], x, bore, 8)
	c.part = LIT
	for side: float in [-1.0, 1.0]:
		c.plate([Vector3(0.36, 0.11, side * 0.18), Vector3(0.92, 0.11, side * 0.16), Vector3(0.92, 0.04, side * 0.16), Vector3(0.36, 0.04, side * 0.18)], Vector3.BACK, 0.03)
	# The drum with its lit chambers, the frame.
	c.part = HULL
	c.lathe([[-0.3, 0.0], [-0.3, 0.28], [-0.22, 0.34], [0.12, 0.34], [0.2, 0.26]], x, Vector3.ZERO, 12)
	c.part = LIT
	for k in 6:
		var a := TAU * float(k) / 6.0
		c.lathe([[-0.18, 0.0], [-0.16, 0.06], [0.07, 0.06], [0.09, 0.0]], x, Vector3(0, cos(a) * 0.32, sin(a) * 0.32), 6)
	c.part = TRIM
	c.ring(Vector3(-0.26, 0, 0), x, 0.32, 0.04, 14, 4)
	c.ring(Vector3(0.16, 0, 0), x, 0.31, 0.04, 14, 4)
	c.plate([Vector3(-0.62, 0.3, 0), Vector3(-0.25, 0.42, 0), Vector3(0.34, 0.38, 0), Vector3(0.34, 0.26, 0), Vector3(-0.55, 0.1, 0)], Vector3.BACK, 0.18)
	c.plate([Vector3(-0.56, 0.18, 0), Vector3(-0.24, 0.22, 0), Vector3(-0.24, -0.28, 0), Vector3(-0.5, -0.28, 0)], Vector3.BACK, 0.34)
	# A crest of lightning over the barrel, the hammer.
	c.plate([Vector3(0.7, 0.36, 0), Vector3(0.02, 0.8, 0), Vector3(0.16, 0.38, 0)], Vector3.BACK, 0.08)
	c.plate([Vector3(-0.48, 0.24, 0), Vector3(-0.92, 0.6, 0), Vector3(-0.76, 0.28, 0), Vector3(-0.58, 0.1, 0)], Vector3.BACK, 0.12)
	c.part = LIT
	c.plate([Vector3(1.24, 0.24, 0), Vector3(0.62, 0.62, 0), Vector3(0.7, 0.4, 0), Vector3(0.36, 0.28, 0)], Vector3.BACK, 0.07)
	# The grip, its gold butt, a lit stone, the guard.
	var down := Vector3(-0.42, -0.91, 0)
	var hand := Vector3(-0.38, -0.12, 0)
	c.part = HULL
	c.lathe([[0.0, 0.17], [0.3, 0.15], [0.62, 0.19], [0.74, 0.2]], down, hand, 8)
	c.part = TRIM
	c.lathe([[0.7, 0.21], [0.75, 0.26], [0.86, 0.24], [0.94, 0.0]], down, hand, 8)
	c.ring(Vector3(-0.08, -0.42, 0), Vector3.BACK, 0.15, 0.035, 12, 4)
	c.part = LIT
	for side: float in [-1.0, 1.0]:
		c.lathe([[0.0, 0.1], [0.05, 0.07], [0.08, 0.0]], Vector3(0, 0, side), Vector3(-0.38, -0.04, side * 0.17), 6)
	# The rings of electricity (the shader runs them up the barrel).
	c.part = HOOP
	for k in 2:
		c.tag = float(k) / 2.0
		c.ring(Vector3.ZERO, x, 0.33, 0.03, 16, 4)
	return c.commit()
