extends Node3D
## The Dark Lord's raven grown to nine metres (chatur_lord_yama): not the small model blown
## up, a bird of its own sculpted in code: some three hundred feathers in layers, each a
## bent blade; a raven's heavy beak, beard and wedge tail; the crown, collar and rings of
## gold it wears when small, in the colours of its look (DarkRaven.palette).
##
## Three draws: the bird (one opaque mesh), the black fire along its hem, its shadow on the
## ground. Fifteen bones worked out here each frame (three vec4 each) move the mesh in its
## vertex shader; the meshes are built once and kept. Cosmetic only; whoever makes one says
## where it is (its transform), how its wings beat (pose) and when it burns away (gone).
const BIRD := preload("res://shaders/chatur_raven.gdshader")
const FIRE := preload("res://shaders/chatur_raven_fire.gdshader")
const GROUND := preload("res://shaders/chatur_raven_ground.gdshader")

enum Bone { BODY, NECK, HEAD, JAW, TAIL, ARM_L, FORE_L, HAND_L, ARM_R, FORE_R, HAND_R, LEG_L, LEG_R, FOOT_L, FOOT_R }
const PARENT := [-1, 0, 1, 2, 0, 0, 5, 6, 0, 8, 9, 0, 0, 11, 12]
## Where each bone turns, in the rest pose (left is -X).
const PIVOT := [
	Vector3(0, 0, 0), Vector3(0, 0.14, 1.0), Vector3(0, 0.5, 1.72), Vector3(0, 0.52, 2.12), Vector3(0, 0.1, -1.15),
	Vector3(-0.42, 0.22, 0.62), Vector3(-1.45, 0.27, 0.16), Vector3(-2.5, 0.3, 0.72),
	Vector3(0.42, 0.22, 0.62), Vector3(1.45, 0.27, 0.16), Vector3(2.5, 0.3, 0.72),
	Vector3(-0.28, -0.3, -0.3), Vector3(0.28, -0.3, -0.3), Vector3(-0.32, -1.18, -0.42), Vector3(0.32, -1.18, -0.42)]
## The parts the shader paints (COLOR.a of 255).
enum Part { SKIN, FEATHER, HORN, EYE, GOLD, GEM, LEATHER }
## The rider's seat on its back, in its own space.
const SEAT := Vector3(0, 0.56, 0.42)
## Wing tip to wing tip and beak to tail at size 1, for whoever places it.
const SPAN := 9.6
const FADE_FEATHERS := 0.4

static var _meshes := {}

var look: Dictionary = {}
var clock := 0.0
## Pose, eased each frame towards what the flight asks for.
var beat := 0.0
var amp := 0.6
var spread := 1.0
var rake := 0.0
var jaw := 0.0
var fan := 0.4
var tail_pitch := 0.0
var head := Vector2.ZERO
## How far the wings are turned forward (up, on a man's back), radians.
var raised := 0.0
var dihedral := 0.12
var want := {"amp": 0.6, "spread": 1.0, "rake": 0.0, "jaw": 0.0, "fan": 0.4, "tail": 0.0, "head": Vector2.ZERO, "dihedral": 0.12, "rate": 7.0}
## Its burning away (0 whole .. 1 gone) and how high its hem of fire stands (0 .. 1).
var gone := 0.0
var fire := 1.0
## The ground's height under it (world), for its shadow.
var ground_y := 0.0
## Which way its shade on the ground lies (its own way when zero) and how much larger it is.
var shade_way := Vector3.ZERO
var shade_size := 1.0
var _bird: MeshInstance3D
var _hem: MeshInstance3D
var _under: MeshInstance3D
var _mats: Array[ShaderMaterial] = []
var _ground: ShaderMaterial
var _rows := PackedVector4Array()
var _world: Array[Transform3D] = []


## [param palette_of]: DarkRaven.palette of the raven it grows from. [param shadow]: only its
## shadow (the form's strikes): black, its edges alight, no shade on the ground.
## [param wings]: only its two wings and their fire (RavenForm wears them), its shade below.
static func make(palette_of: Dictionary, size := 1.0, shadow := false, wings := false) -> Node3D:
	var raven: Node3D = load("res://combat/chatur_ult/_giant_raven.gd").new()
	raven.name = "RavenWings" if wings else "GiantRaven"
	raven._dress(palette_of, size, shadow, wings)
	return raven


static func warm(slicer: SceneTree = null) -> void:
	for kind in ["bird", "hem", "wings", "wings_hem"]:
		mesh(kind)
		await FrameSlicer.pace(slicer)


static func triangles(wings := false) -> int:
	var n := 2
	for kind in (["wings", "wings_hem"] if wings else ["bird", "hem"]):
		n += int((mesh(kind) as ArrayMesh).surface_get_array_index_len(0) / 3.0)
	return n


func _dress(p: Dictionary, size: float, shadow: bool, wings: bool) -> void:
	look = p
	scale = Vector3.ONE * size
	_world.resize(PIVOT.size())
	_rows.resize(PIVOT.size() * 3)
	var fire_tint := (p.edge as Color).lerp(Color("8a3cff"), 0.55)
	var bird := ShaderMaterial.new()
	bird.shader = BIRD
	for pair in [["c_black", (p.black as Color).lerp(Color("08050f"), 0.6)], ["c_sheen", p.sheen], ["c_edge", (p.edge as Color).lerp(Color("b48cff"), 0.4)], ["c_tip", (p.edge as Color).lerp(Color.WHITE, 0.6)],
			["c_covert", p.covert], ["c_second", p.second], ["c_eye", p.eye], ["c_gold", p.accent], ["c_fire", fire_tint]]:
		bird.set_shader_parameter(pair[0], pair[1])
	bird.set_shader_parameter("shade", 1.0 if shadow else 0.0)
	_bird = _piece("Bird", mesh("wings" if wings else "bird"), bird)
	var hem := ShaderMaterial.new()
	hem.shader = FIRE
	hem.set_shader_parameter("c_fire", fire_tint)
	hem.set_shader_parameter("c_eye", p.eye)
	hem.render_priority = 1
	_hem = _piece("Hem", mesh("wings_hem" if wings else "hem"), hem)
	_mats = [bird, hem]
	if not shadow:
		_ground = ShaderMaterial.new()
		_ground.shader = GROUND
		_ground.render_priority = -1
		_under = _piece("Under", _card(), _ground)
		_under.top_level = true
	_push(0.0)


func _piece(label: String, geometry: Mesh, mat: ShaderMaterial) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = geometry
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 8.0
	add_child(node)
	return node


## How far it is only its own shadow: 0 .. 1.
func shadow(k: float) -> void:
	_mats[0].set_shader_parameter("shade", k)


## The seat, in the world: +Z the way the raven looks.
func seat() -> Transform3D:
	var t := global_transform * _world[Bone.BODY]
	return Transform3D(t.basis.orthonormalized(), t * SEAT)


## A point of a bone's own rest space, in the world (a claw, the beak, a wing tip).
func point(bone: int, at: Vector3) -> Vector3:
	return global_transform * (_world[bone] * at)


func claw(side: int) -> Vector3:
	return point(Bone.FOOT_L if side < 0 else Bone.FOOT_R, PIVOT[Bone.FOOT_L if side < 0 else Bone.FOOT_R] + Vector3(0, -0.25, 0.25))


func tip(side: int) -> Vector3:
	return point(Bone.HAND_L if side < 0 else Bone.HAND_R, Vector3(4.6 * side, 0.3, 0.6))


## One frame: [param stream] is the air rushing past, in the world (metres a second).
func pose(delta: float, stream := Vector3.ZERO) -> void:
	clock += delta
	var k := 1.0 - exp(-delta * 9.0)
	amp = lerpf(amp, float(want.amp), k)
	spread = lerpf(spread, float(want.spread), k)
	rake = lerpf(rake, float(want.rake), k)
	jaw = lerpf(jaw, float(want.jaw), 1.0 - exp(-delta * 16.0))
	fan = lerpf(fan, float(want.fan), k)
	tail_pitch = lerpf(tail_pitch, float(want.tail), k)
	head = head.lerp(want.head, k)
	dihedral = lerpf(dihedral, float(want.dihedral), k)
	beat += delta * float(want.rate)
	_push(delta, stream)


func _push(_delta: float, stream := Vector3.ZERO) -> void:
	var shut := 1.0 - spread
	var up := sin(beat)
	var rising := maxf(cos(beat), 0.0) * clampf(amp * 1.6, 0.0, 1.0)
	var turn: Array[Basis] = []
	turn.resize(PIVOT.size())
	turn[Bone.BODY] = Basis.IDENTITY
	turn[Bone.NECK] = Basis.from_euler(Vector3(-head.y * 0.5, head.x * 0.5, 0))
	turn[Bone.HEAD] = Basis.from_euler(Vector3(-head.y * 0.6 + 0.18, head.x * 0.6, 0))
	turn[Bone.JAW] = Basis(Vector3.RIGHT, jaw * 0.62)
	turn[Bone.TAIL] = Basis(Vector3.RIGHT, tail_pitch - up * amp * 0.12)
	for side in [-1.0, 1.0]:
		var arm := Bone.ARM_L if side < 0.0 else Bone.ARM_R
		var lift := dihedral + amp * up - shut * 0.1
		turn[arm] = Basis(Vector3.BACK, lift * side) * Basis(Vector3.UP, side * (shut * 0.72 + rising * 0.1 - raised)) * Basis(Vector3.RIGHT, -amp * cos(beat) * 0.16)
		turn[arm + 1] = Basis(Vector3.BACK, (amp * 0.42 * sin(beat - 0.7) - rising * 0.16) * side) * Basis(Vector3.UP, side * (-shut * 0.95 - rising * 0.18))
		turn[arm + 2] = Basis(Vector3.BACK, (amp * 0.55 * sin(beat - 1.25) - rising * 0.2) * side) * Basis(Vector3.UP, side * (shut * 1.62 + rising * 0.42))
		var leg := Bone.LEG_L if side < 0.0 else Bone.LEG_R
		# Tucked back under the tail, or thrown forward with the claws open.
		turn[leg] = Basis(Vector3.RIGHT, lerpf(1.72, -0.62, rake)) * Basis(Vector3.BACK, side * rake * 0.16)
		turn[leg + 2] = Basis(Vector3.RIGHT, lerpf(0.5, -0.35, rake))
	for i in PIVOT.size():
		var at: Vector3 = PIVOT[i]
		var own := Transform3D(turn[i], at - turn[i] * at)
		_world[i] = own if PARENT[i] < 0 else _world[PARENT[i]] * own
		var b := _world[i].basis
		var o := _world[i].origin
		_rows[i * 3] = Vector4(b.x.x, b.y.x, b.z.x, o.x)
		_rows[i * 3 + 1] = Vector4(b.x.y, b.y.y, b.z.y, o.y)
		_rows[i * 3 + 2] = Vector4(b.x.z, b.y.z, b.z.z, o.z)
	var flex := -cos(beat) * amp * 0.62 + 0.1 * spread
	var close := clampf(shut + rising * 0.24, 0.0, 1.0)
	var local := Vector3(0, 0, -0.9)
	if is_inside_tree() and stream.length() > 0.2:
		local = (global_basis.inverse() * stream) * global_basis.get_scale().x
		local = local.limit_length(14.0) * 0.11 + Vector3(0, 0, -0.25)
	for mat in _mats:
		mat.set_shader_parameter("bones", _rows)
		mat.set_shader_parameter("now", Vector4(close, flex, flex, clock))
	_mats[0].set_shader_parameter("gone", gone)
	_mats[1].set_shader_parameter("wind", local)
	_mats[1].set_shader_parameter("strength", clampf(fire * (1.0 - gone * 0.7), 0.0, 1.0))
	_bird.visible = gone < 0.99
	_hem.visible = fire > 0.02
	if _under and is_inside_tree():
		var high := maxf(global_position.y - ground_y, 0.0)
		var size := global_basis.get_scale().x
		var out := global_basis.z if shade_way == Vector3.ZERO else shade_way
		_under.global_transform = Transform3D(Basis(Vector3.UP, atan2(out.x, out.z) + PI) * Basis(Vector3.RIGHT, -PI / 2), Vector3(global_position.x, ground_y + 0.06, global_position.z)).scaled_local(Vector3.ONE * size * shade_size * 4.9)
		_ground.set_shader_parameter("strength", 0.5 * (1.0 - smoothstep(3.0, 13.0, high)) * (1.0 - gone))
		_ground.set_shader_parameter("soft", 0.05 + high * 0.012)
		_ground.set_shader_parameter("span", clampf(cos(dihedral + amp * up), 0.35, 1.0) * lerpf(0.55, 1.0, spread))
		_ground.set_shader_parameter("swept", shut)


# ---------------------------------------------------------------------------
# The sculpture
# ---------------------------------------------------------------------------
static func mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"bird": _meshes[kind] = _sculpt()
			"hem": _meshes[kind] = _fire()
			"wings_hem": _meshes[kind] = _fire(false)
			"wings":
				var c := Clay.new()
				for side in [-1.0, 1.0]:
					_wing(c, side)
				_meshes[kind] = c.commit()
	return _meshes[kind]


static func _card() -> Mesh:
	if not _meshes.has("card"):
		var quad := QuadMesh.new()
		quad.size = Vector2(2, 2)
		_meshes["card"] = quad
	return _meshes["card"]


## Indexed triangles with the raven's vertex layout.
class Clay:
	var at := PackedVector3Array()
	var n := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var quill := PackedFloat32Array()
	var idx := PackedInt32Array()
	var a := 0
	var b := 0
	var w := 0.0
	var part := 0
	var turn := 0.0
	var foot := Vector3.ZERO
	var seed_ := 0.0
	var big := 0.0

	func v(p: Vector3, normal: Vector3, u: Vector2, weight := -1.0) -> int:
		at.append(p)
		n.append(normal.normalized())
		col.append(Color(a / 255.0, b / 255.0, w if weight < 0.0 else weight, part / 255.0))
		uv.append(u)
		uv2.append(Vector2(seed_, big))
		for f in [foot.x, foot.y, foot.z, turn]:
			quill.append(f)
		return at.size() - 1

	func bind(first: int, second := -1, weight := 0.0) -> void:
		a = first
		b = second if second >= 0 else first
		w = weight

	func tri(i: int, j: int, k: int) -> void:
		idx.append(i)
		idx.append(j)
		idx.append(k)

	func quad(i: int, j: int, k: int, l: int) -> void:
		tri(i, j, k)
		tri(i, k, l)

	## A feather: a blade from its foot, [param along] (its whole length), bent over its back
	## by [param droop], its two vanes sloping from the quill. [param finger]: narrow at its
	## outer half, as a raven's first primaries are.
	func feather(from: Vector3, along: Vector3, width: float, face: Vector3, droop := 0.08, steps := 4, finger := false, lean := 0.5) -> void:
		var length := along.length()
		var dir := along / length
		var side := dir.cross(face).normalized()
		face = side.cross(dir).normalized()
		foot = from
		var before := -1
		for i in steps + 1:
			var t := float(i) / float(steps)
			# More steps near the tip, where it rounds off.
			t = t * (1.25 - 0.25 * t) if steps > 2 else t
			var c := from + dir * length * t - face * droop * length * t * t
			var half := width * (smoothstep(-0.12, 0.3, t)) * (1.0 if t < 0.72 else sqrt(maxf(0.0, 1.0 - pow((t - 0.72) / 0.285, 2.0))))
			if finger:
				half *= lerpf(1.0, 0.6, smoothstep(0.3, 0.55, t))
			var out := side * half
			var i0 := v(c - out * 2.0 * lean - face * width * 0.1, face - side * 0.55, Vector2(0.0, t))
			v(c + face * width * 0.12, face, Vector2(0.5, t))
			v(c + out * 2.0 * (1.0 - lean) - face * width * 0.1, face + side * 0.55, Vector2(1.0, t))
			if before >= 0:
				quad(before, i0, i0 + 1, before + 1)
				quad(before + 1, i0 + 1, i0 + 2, before + 2)
			before = i0

	## Rings [centre, half-axis x, half-axis y, weight of the second bone] joined to a skin.
	func loft(rings: Array, sides := 10) -> void:
		var before := -1
		for i in rings.size():
			var ring: Array = rings[i]
			var prev: Vector3 = rings[maxi(i - 1, 0)][0]
			var next: Vector3 = rings[mini(i + 1, rings.size() - 1)][0]
			var dir := (next - prev).normalized()
			var x := Vector3.UP.cross(dir)
			x = x.normalized() if x.length() > 0.05 else Vector3.RIGHT
			var y := dir.cross(x).normalized()
			var first := at.size()
			for j in sides + 1:
				var g := TAU * float(j) / float(sides)
				var out := x * cos(g) * float(ring[1]) + y * sin(g) * float(ring[2])
				var normal := x * cos(g) / maxf(float(ring[1]), 0.004) + y * sin(g) / maxf(float(ring[2]), 0.004)
				v(ring[0] + out, normal, Vector2(float(j) / float(sides), float(i) / float(rings.size() - 1)), float(ring[3]) if ring.size() > 3 else -1.0)
			if before >= 0:
				for j in sides:
					quad(before + j, first + j, first + j + 1, before + j + 1)
			before = first

	func ball(c: Vector3, r: float, sides := 8, bands := 5) -> void:
		var before := -1
		for i in bands + 1:
			var g := PI * float(i) / float(bands)
			var first := at.size()
			for j in sides + 1:
				var h := TAU * float(j) / float(sides)
				var d := Vector3(sin(g) * cos(h), cos(g), sin(g) * sin(h))
				v(c + d * r, d, Vector2(float(j) / float(sides), float(i) / float(bands)))
			if before >= 0:
				for j in sides:
					quad(before + j, first + j, first + j + 1, before + j + 1)
			before = first

	func commit() -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = at
		arrays[Mesh.ARRAY_NORMAL] = n
		arrays[Mesh.ARRAY_COLOR] = col
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_TEX_UV2] = uv2
		arrays[Mesh.ARRAY_CUSTOM0] = quill
		arrays[Mesh.ARRAY_INDEX] = idx
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		return out


static func _rand(k: float) -> float:
	return fposmod(sin(k * 12.9898 + 4.1) * 43758.5453, 1.0)


static func _out(side: float, degrees: float) -> Vector3:
	var g := deg_to_rad(degrees)
	return Vector3(side * cos(g), 0, sin(g))


const HAND_TIP := Vector3(3.32, 0.28, 0.56)

## The big feathers of one wing: [foot, whole length and way, width, bones a / b, weight,
## the turn that shuts the fan, finger, how big (0 covert .. 1 primary)].
static func _flight_feathers(side: float) -> Array:
	var out := []
	var arm: int = Bone.ARM_L if side < 0.0 else Bone.ARM_R
	var s := Vector3(0.42, 0.22, 0.62)
	var e := Vector3(1.45, 0.27, 0.16)
	var w := Vector3(2.5, 0.3, 0.72)
	var m := Vector3(side, 1, 1)
	for k in 10:
		var f := float(k) / 9.0
		var g := lerpf(17.0, -80.0, pow(f, 0.86))
		var length: float = [1.62, 1.95, 2.12, 2.14, 2.05, 1.95, 1.84, 1.75, 1.68, 1.62][k]
		out.append([HAND_TIP.lerp(w, f * 0.97) * m, _out(side, g) * length, 0.17 if k < 5 else 0.2, arm + 2, arm + 1, 0.0 if k < 8 else 0.14 * float(k - 7),
			side * deg_to_rad((17.0 - g) * 0.86), k < 5, 1.0])
	for k in 12:
		var f := float(k) / 11.0
		var foot := (w.lerp(e, f * 1.7) if f < 0.588 else e.lerp(s, (f - 0.588) * 2.05)) * m
		var g := lerpf(-82.0, -97.0, f)
		var on_arm := f > 0.588
		out.append([foot, _out(side, g) * lerpf(1.58, 1.18, f), 0.205, arm if on_arm else arm + 1, arm + 1 if on_arm else arm, clampf(0.5 - absf(f - 0.588) * 3.4, 0.0, 0.5), 0.0, false, 0.75])
	return out


static func _sculpt() -> Mesh:
	var c := Clay.new()
	var up := Vector3.UP
	# The skin: rump, belly, a deep chest, the neck rising into the head.
	c.part = Part.SKIN
	c.bind(Bone.BODY, Bone.NECK)
	c.loft([
		[Vector3(0, 0.13, -1.45), 0.05, 0.03, 0.0], [Vector3(0, 0.11, -1.2), 0.25, 0.15, 0.0], [Vector3(0, 0.05, -0.75), 0.42, 0.32, 0.0],
		[Vector3(0, -0.02, -0.15), 0.54, 0.46, 0.0], [Vector3(0, -0.04, 0.4), 0.58, 0.54, 0.0], [Vector3(0, 0.03, 0.85), 0.52, 0.51, 0.25],
		[Vector3(0, 0.2, 1.2), 0.4, 0.42, 0.7], [Vector3(0, 0.38, 1.5), 0.31, 0.34, 1.0], [Vector3(0, 0.52, 1.78), 0.27, 0.29, 1.0]], 12)
	c.bind(Bone.HEAD)
	c.loft([
		[Vector3(0, 0.5, 1.6), 0.2, 0.22], [Vector3(0, 0.56, 1.76), 0.29, 0.3], [Vector3(0, 0.62, 1.98), 0.3, 0.29], [Vector3(0, 0.61, 2.2), 0.25, 0.24],
		[Vector3(0, 0.57, 2.38), 0.18, 0.18], [Vector3(0, 0.56, 2.46), 0.05, 0.05]], 12)
	# The beak: heavy, hooked, its lower half on the jaw's own bone.
	c.part = Part.HORN
	c.loft([
		[Vector3(0, 0.63, 2.24), 0.17, 0.15], [Vector3(0, 0.645, 2.44), 0.15, 0.15], [Vector3(0, 0.64, 2.64), 0.12, 0.14], [Vector3(0, 0.61, 2.82), 0.088, 0.12],
		[Vector3(0, 0.55, 2.97), 0.055, 0.09], [Vector3(0, 0.47, 3.06), 0.026, 0.05], [Vector3(0, 0.37, 3.08), 0.004, 0.008]], 10)
	c.bind(Bone.JAW)
	c.loft([
		[Vector3(0, 0.45, 2.16), 0.145, 0.08], [Vector3(0, 0.445, 2.44), 0.12, 0.07], [Vector3(0, 0.45, 2.7), 0.075, 0.05], [Vector3(0, 0.47, 2.9), 0.008, 0.012]], 8)
	c.bind(Bone.HEAD)
	c.part = Part.EYE
	for side in [-1.0, 1.0]:
		c.ball(Vector3(side * 0.232, 0.69, 2.16), 0.075, 8, 5)
	_plumage(c, up)
	for side in [-1.0, 1.0]:
		_wing(c, side)
		_leg(c, side)
	_gold(c)
	return c.commit()


static func _plumage(c: Clay, up: Vector3) -> void:
	c.part = Part.FEATHER
	c.turn = 0.0
	# Body: rows of scale-like feathers, lying back one over the other.
	c.bind(Bone.BODY)
	var rows := [[-1.12, 0.1, 0.28, 0.18], [-0.86, 0.06, 0.42, 0.31], [-0.58, 0.03, 0.49, 0.4], [-0.28, -0.01, 0.55, 0.47], [0.02, -0.03, 0.58, 0.52], [0.32, -0.04, 0.6, 0.55], [0.62, -0.02, 0.59, 0.55]]
	for r in rows.size():
		var row: Array = rows[r]
		var n := 13
		for k in n:
			var g := TAU * (float(k) + 0.5 * float(r % 2)) / float(n)
			var out := Vector3(cos(g), sin(g), 0)
			c.seed_ = _rand(float(r * 20 + k))
			c.big = 0.12
			var from := Vector3(cos(g) * float(row[2]), float(row[1]) + sin(g) * float(row[3]), float(row[0]))
			c.feather(from, Vector3(out.x * 0.02, out.y * 0.02 + 0.02, -0.56), 0.17, out, 0.04, 2)
	# The mantle over the neck and the long beard of the throat.
	c.bind(Bone.NECK, Bone.BODY)
	var hackles := [[0.86, 0.06, 0.55, 0.52, 0.5], [1.06, 0.15, 0.48, 0.47, 0.25], [1.27, 0.26, 0.4, 0.4, 0.0], [1.47, 0.38, 0.34, 0.35, 0.0], [1.64, 0.48, 0.31, 0.32, 0.0]]
	for r in hackles.size():
		var row: Array = hackles[r]
		var n := 13
		for k in n:
			var g := TAU * (float(k) + 0.5 * float(r % 2)) / float(n)
			var out := Vector3(cos(g), sin(g), 0)
			var throat := smoothstep(0.2, -0.9, out.y)
			c.w = float(row[4])
			c.seed_ = _rand(float(r * 31 + k) + 7.0)
			c.big = 0.3 + 0.5 * throat
			var from := Vector3(cos(g) * float(row[2]), float(row[1]) + sin(g) * float(row[3]), float(row[0]))
			c.feather(from, Vector3(out.x * 0.16, out.y * 0.14 - throat * 0.52, -0.58 - 0.02 * throat), 0.105, out, 0.05 - 0.12 * throat, 3)
	# The head: short feathers, a brow like a frown, the crest behind the crown.
	c.bind(Bone.HEAD)
	for r in 3:
		for k in 9:
			var g := PI * (float(k) + 0.5 * float(r % 2)) / 8.0 - 0.1
			var out := Vector3(cos(g), sin(g), 0)
			c.seed_ = _rand(float(r * 17 + k) + 3.0)
			c.big = 0.05
			var z: float = [2.02, 1.88, 1.72][r]
			c.feather(Vector3(out.x * 0.29, 0.61 + out.y * 0.28, z + 0.16), Vector3(out.x * 0.05, out.y * 0.04, -0.34), 0.075, out, 0.1, 2)
	# The chin and the beard under it: long, loose, standing off the throat.
	for r in 4:
		for k in 8:
			var g := -PI * (float(k) + 0.5 * float(r % 2)) / 7.5
			var out := Vector3(cos(g), sin(g), 0)
			c.seed_ = _rand(float(r * 13 + k) + 21.0)
			c.big = 0.45
			var z: float = [2.14, 2.0, 1.86, 1.7][r]
			c.feather(Vector3(out.x * 0.27, 0.6 + out.y * 0.25, z), Vector3(out.x * 0.1, out.y * 0.16, -0.36 - 0.05 * float(r)), 0.07, out, -0.06, 3)
	for side in [-1.0, 1.0]:
		c.big = 0.9
		for k in 3:
			c.seed_ = 0.2 * float(k)
			c.feather(Vector3(side * (0.17 + 0.02 * float(k)), 0.75 + 0.012 * float(k), 2.36 - 0.05 * float(k)), Vector3(side * (0.13 + 0.03 * float(k)), 0.07 + 0.07 * float(k), -0.42 - 0.08 * float(k)), 0.05, Vector3(side * 0.55, 1, 0), 0.05, 3)
		# Bristles over the nostrils.
		c.big = 0.1
		for k in 2:
			c.feather(Vector3(side * (0.05 + 0.07 * float(k)), 0.74 - 0.05 * float(k), 2.3), Vector3(side * 0.04, -0.05, 0.34), 0.05, Vector3(side * 0.6, 1, 0), 0.12, 2)
	for k in 7:
		var x := float(k) - 3.0
		c.seed_ = _rand(float(k) + 90.0)
		c.big = 0.9
		c.feather(Vector3(x * 0.055, 0.86 - absf(x) * 0.02, 1.84), Vector3(x * 0.075, 0.3 - absf(x) * 0.05, -0.72 + absf(x) * 0.05), 0.07, Vector3(x * 0.15, 1, 0.3), 0.16, 4)
	# The wedge tail, its middle feathers longest, and the coverts over its root.
	c.bind(Bone.TAIL, Bone.BODY)
	for k in 12:
		var x := (float(k) - 5.5) / 5.5
		var g := deg_to_rad(x * 34.0)
		c.seed_ = _rand(float(k) + 50.0)
		c.big = 0.95
		c.w = 0.0
		c.turn = -g * 0.8
		var long := lerpf(2.0, 1.36, x * x)
		c.feather(Vector3(x * 0.2, 0.12 + 0.012 * (1.0 - absf(x)) * 6.0, -1.2), Vector3(sin(g), -0.04, -cos(g)) * long, 0.165, Vector3(x * 0.1, 1, 0), 0.05, 5)
	for k in 8:
		var x := (float(k) - 3.5) / 3.5
		var g := deg_to_rad(x * 30.0)
		c.seed_ = _rand(float(k) + 70.0)
		c.big = 0.2
		c.w = 0.3
		c.turn = -g * 0.6
		for level in 2:
			c.feather(Vector3(x * 0.2, (0.2 if level == 0 else 0.03), -1.08), Vector3(sin(g), 0.02 if level == 0 else -0.05, -cos(g)) * 0.78, 0.13, up if level == 0 else -up, 0.05, 2)
	c.turn = 0.0


static func _wing(c: Clay, side: float) -> void:
	var up := Vector3.UP
	var arm: int = Bone.ARM_L if side < 0.0 else Bone.ARM_R
	var m := Vector3(side, 1, 1)
	var s := Vector3(0.3, 0.2, 0.62)
	var e := Vector3(1.45, 0.27, 0.16)
	var w := Vector3(2.5, 0.3, 0.72)
	# The arm under the feathers.
	c.part = Part.SKIN
	c.turn = 0.0
	for bone in [[s, e, 0.23, 0.17, arm, arm + 1], [e, w, 0.17, 0.12, arm + 1, arm + 2], [w, HAND_TIP, 0.12, 0.04, arm + 2, arm + 2]]:
		c.bind(bone[4], bone[5])
		var rings := []
		for i in 4:
			var t := float(i) / 3.0
			rings.append([(bone[0] as Vector3).lerp(bone[1], t) * m, lerpf(bone[2], bone[3], t), lerpf(bone[2], bone[3], t) * 0.62, 0.5 * smoothstep(0.7, 1.0, t)])
		c.loft(rings, 7)
	# The big feathers, each tilted a little over its neighbour.
	c.part = Part.FEATHER
	var big := _flight_feathers(side)
	for k in big.size():
		var q: Array = big[k]
		c.bind(q[3], q[4], q[5])
		c.turn = q[6]
		c.seed_ = _rand(float(k) + (0.0 if side < 0.0 else 40.0))
		c.big = q[8]
		var way: Vector3 = q[1]
		var face := up.rotated(way.normalized(), side * 0.13)
		c.feather((q[0] as Vector3) + up * (0.004 * float(k)), way, q[2], face, 0.07 if q[7] else 0.09, 6 if q[7] else 5, q[7], 0.36 if side > 0.0 else 0.64)
	# Coverts over them: three rows down the arm, one on the hand; one row under the wing.
	var line := func(t: float) -> Vector3:
		if t < 0.4: return w.lerp(e, t / 0.4)
		return e.lerp(s, (t - 0.4) / 0.6)
	for row in [[15, 0.9, 0.15, 0.05, 0.04, 0.45], [15, 0.62, 0.135, 0.085, 0.1, 0.3], [14, 0.4, 0.125, 0.115, 0.17, 0.12], [12, 0.26, 0.11, 0.125, 0.22, 0.02], [13, 0.86, 0.16, -0.05, 0.0, 0.35], [12, 0.5, 0.14, -0.085, 0.08, 0.15]]:
		var under: bool = float(row[3]) < 0.0
		for k in int(row[0]):
			var t := (float(k) + 0.3) / float(row[0])
			var on_arm := t > 0.4
			c.bind(arm if on_arm else arm + 1, arm + 1 if on_arm else arm, clampf(0.5 - absf(t - 0.4) * 3.0, 0.0, 0.5))
			c.turn = 0.0
			c.seed_ = _rand(float(k) * 3.1 + float(row[1]) * 90.0 + side)
			c.big = row[5]
			var from: Vector3 = (line.call(t) + Vector3(0, float(row[3]), float(row[4]))) * m
			var way := _out(side, lerpf(-80.0, -96.0, t)) * float(row[1])
			c.feather(from, way, float(row[2]), (-up if under else up).rotated(way.normalized(), side * (-0.12 if under else 0.12)), 0.1 if not under else 0.02, 3 if float(row[1]) > 0.5 else 2)
	for row in [[9, 0.98, 0.115, 0.04, 0.4], [8, 0.6, 0.11, 0.075, 0.2], [7, 0.34, 0.1, 0.1, 0.05], [8, 0.9, 0.12, -0.045, 0.3]]:
		var under: bool = float(row[3]) < 0.0
		for k in int(row[0]):
			var f := float(k) / float(int(row[0]) - 1)
			var g := lerpf(14.0, -80.0, pow(f, 0.86))
			c.bind(arm + 2, arm + 1, 0.3 * smoothstep(0.75, 1.0, f))
			c.turn = side * deg_to_rad((17.0 - g) * 0.86)
			c.seed_ = _rand(float(k) * 2.3 + float(row[1]) * 60.0 + side)
			c.big = row[4]
			var way := _out(side, g) * float(row[1])
			c.feather((HAND_TIP.lerp(w, f) + Vector3(0, float(row[3]), 0.02)) * m, way, float(row[2]), (-up if under else up).rotated(way.normalized(), side * (-0.12 if under else 0.12)), 0.08, 3)
	# The thumb's three feathers at the wrist, standing off the leading edge.
	for k in 3:
		c.bind(arm + 2)
		c.turn = 0.0
		c.big = 0.8
		c.seed_ = 0.3 * float(k)
		c.feather((w + Vector3(0.02, 0.09 + 0.02 * float(k), 0.06)) * m, _out(side, 30.0 - 14.0 * float(k)) * (0.62 + 0.12 * float(k)), 0.075, up, 0.02, 3)


static func _leg(c: Clay, side: float) -> void:
	var leg: int = Bone.LEG_L if side < 0.0 else Bone.LEG_R
	var foot: int = Bone.FOOT_L if side < 0.0 else Bone.FOOT_R
	var m := Vector3(side, 1, 1)
	c.turn = 0.0
	c.part = Part.SKIN
	c.bind(leg)
	c.loft([[Vector3(0.24, -0.1, -0.3) * m, 0.2, 0.24], [Vector3(0.28, -0.45, -0.24) * m, 0.17, 0.2], [Vector3(0.31, -0.78, -0.26) * m, 0.08, 0.09]], 8)
	# Feathered breeches.
	c.part = Part.FEATHER
	c.big = 0.3
	for k in 8:
		var g := TAU * float(k) / 8.0
		var out := Vector3(cos(g), 0, sin(g))
		c.seed_ = _rand(float(k) + 33.0)
		c.feather(Vector3(0.27, -0.3, -0.27) * m + out * 0.15, Vector3(0, -0.62, 0) + out * 0.02, 0.1, out, 0.02, 2)
	c.part = Part.LEATHER
	c.loft([[Vector3(0.31, -0.72, -0.27) * m, 0.055, 0.055], [Vector3(0.32, -1.0, -0.36) * m, 0.045, 0.045], [Vector3(0.32, -1.2, -0.42) * m, 0.07, 0.06]], 6)
	c.part = Part.GOLD
	c.loft([[Vector3(0.315, -0.9, -0.33) * m, 0.085, 0.085], [Vector3(0.317, -1.0, -0.36) * m, 0.095, 0.095], [Vector3(0.32, -1.05, -0.38) * m, 0.07, 0.07]], 8)
	# Three toes forward and one back, each ending in a hook.
	c.bind(foot)
	for k in 4:
		var g: float = [0.0, 0.55, -0.55, PI][k]
		var way := Vector3(sin(g) * side, 0, cos(g))
		var root := Vector3(0.32, -1.18, -0.42) * m
		var knuckle := root + way * 0.3 + Vector3(0, -0.02, 0)
		var last := root + way * 0.55 + Vector3(0, -0.12, 0)
		c.part = Part.LEATHER
		c.loft([[root, 0.055, 0.055], [knuckle, 0.05, 0.05], [last, 0.045, 0.045]], 6)
		c.part = Part.HORN
		c.loft([[last, 0.05, 0.055], [last + way * 0.13 + Vector3(0, -0.05, 0), 0.035, 0.04], [last + way * 0.2 + Vector3(0, -0.2, 0), 0.004, 0.004]], 6)


## The crown it wears when small, the collar with its jewel, a plate on the brow.
static func _gold(c: Clay) -> void:
	c.turn = 0.0
	c.part = Part.GOLD
	c.bind(Bone.HEAD)
	var tilt := Basis(Vector3.RIGHT, -0.2)
	var at := Vector3(0, 0.88, 1.98)
	var n := 9
	var lower := []
	for k in n + 1:
		var g := TAU * float(k) / float(n)
		var out := Vector3(sin(g), 0, cos(g))
		lower.append([at + tilt * (out * 0.215), at + tilt * (out * 0.235 + Vector3.UP * 0.09), tilt * out])
	for k in n:
		var p: Array = lower[k]
		var q: Array = lower[k + 1]
		var i := c.v(p[0], p[2], Vector2(0, 0))
		c.v(q[0], q[2], Vector2(1, 0))
		c.v(q[1], q[2], Vector2(1, 1))
		c.v(p[1], p[2], Vector2(0, 1))
		c.quad(i, i + 1, i + 2, i + 3)
		var front := 1.0 - absf(fposmod(float(k) + 0.5 + float(n) * 0.5, float(n)) - float(n) * 0.5) / (float(n) * 0.5)
		var high := 0.16 + 0.26 * front * front
		var mid: Vector3 = ((p[1] as Vector3) + (q[1] as Vector3)) * 0.5
		var peak := mid + tilt * Vector3.UP * high + (p[2] as Vector3).lerp(q[2], 0.5) * 0.06
		var normal: Vector3 = (p[2] as Vector3).lerp(q[2], 0.5)
		var j := c.v(p[1], p[2], Vector2(0, 0))
		c.v(mid + normal * 0.03, normal, Vector2(0.5, 0))
		c.v(q[1], q[2], Vector2(1, 0))
		c.v(peak, normal, Vector2(0.5, 1))
		c.tri(j, j + 1, j + 3)
		c.tri(j + 1, j + 2, j + 3)
		c.part = Part.GEM
		c.ball(peak, 0.022 + 0.026 * front * front, 6, 4)
		c.part = Part.GOLD
	c.part = Part.GEM
	c.ball(at + tilt * Vector3(0, 0.05, 0.25), 0.06, 8, 5)
	# The collar: two rings of gold, points down the breast, the jewel between them.
	c.bind(Bone.NECK, Bone.BODY)
	c.part = Part.GOLD
	c.w = 0.2
	c.loft([[Vector3(0, 0.13, 1.0), 0.6, 0.6], [Vector3(0, 0.16, 1.06), 0.63, 0.63], [Vector3(0, 0.2, 1.13), 0.6, 0.6]], 16)
	for k in 7:
		var x := (float(k) - 3.0) / 3.0
		var g := -PI / 2 + x * 1.05
		var out := Vector3(cos(g), sin(g), 0)
		var base := Vector3(0, 0.15, 1.05) + out * 0.62
		var long := lerpf(0.34, 0.2, absf(x))
		c.loft([[base, 0.075, 0.03], [base + out * long * 0.4 + Vector3(0, 0, 0.05), 0.06, 0.03], [base + out * long + Vector3(0, 0, 0.02), 0.004, 0.004]], 5)
	c.part = Part.GEM
	c.ball(Vector3(0, -0.46, 1.14), 0.1, 8, 6)


## The black fire: a sheet of flame along each wing's hem and the tail's, one column at each
## big feather (it moves with that feather), and the light drawn out behind the eyes.
static func _fire(whole := true) -> Mesh:
	var c := Clay.new()
	c.part = 0
	var steps := 5
	for side in [-1.0, 1.0]:
		var big := _flight_feathers(side)
		var before := -1
		for k in big.size():
			var q: Array = big[k]
			c.bind(q[3], q[4], q[5])
			c.turn = q[6]
			c.foot = q[0]
			c.seed_ = 0.3 if side < 0.0 else 0.8
			c.big = lerpf(0.45, 1.15, smoothstep(0.1, 0.55, float(k) / float(big.size() - 1)))
			var way: Vector3 = q[1]
			var first := c.at.size()
			for i in steps + 1:
				var f := float(i) / float(steps)
				c.v((q[0] as Vector3) + way * lerpf(0.78, 1.04, minf(f * 2.5, 1.0)) + way.normalized() * maxf(f - 0.4, 0.0) * 1.1 * c.big + Vector3.UP * 0.03, Vector3.UP, Vector2(float(k) / float(big.size() - 1), f))
			if before >= 0:
				for i in steps:
					c.quad(before + i, before + i + 1, first + i + 1, first + i)
			before = first
	if not whole:
		return c.commit()
	c.bind(Bone.TAIL)
	var tail := -1
	for k in 9:
		var x := (float(k) - 4.0) / 4.0
		var g := deg_to_rad(x * 38.0)
		c.turn = -g * 0.8
		c.foot = Vector3(x * 0.2, 0.12, -1.2)
		c.seed_ = 0.55
		c.big = 0.85
		var way := Vector3(sin(g), -0.03, -cos(g)) * lerpf(2.0, 1.36, x * x)
		var first := c.at.size()
		for i in steps + 1:
			var f := float(i) / float(steps)
			c.v(c.foot + way * lerpf(0.6, 1.05, minf(f * 2.0, 1.0)) + way.normalized() * maxf(f - 0.5, 0.0), Vector3.UP, Vector2(float(k) / 8.0 * 0.6, f))
		if tail >= 0:
			for i in steps:
				c.quad(tail + i, tail + i + 1, first + i + 1, first + i)
		tail = first
	# The eyes' light.
	c.turn = 0.0
	c.part = 1
	c.bind(Bone.HEAD)
	for side in [-1.0, 1.0]:
		var eye := Vector3(side * 0.27, 0.7, 2.17)
		var last := -1
		for i in 5:
			var f := float(i) / 4.0
			c.foot = eye
			c.big = 0.5
			var i0 := c.v(eye + Vector3(side * f * 0.12, 0.055 - f * 0.02, -f * 0.7), Vector3.UP, Vector2(0, f))
			c.v(eye + Vector3(side * f * 0.12, -0.055 + f * 0.02, -f * 0.7), Vector3.UP, Vector2(1, f))
			if last >= 0:
				c.quad(last, i0, i0 + 1, last + 1)
			last = i0
	return c.commit()
