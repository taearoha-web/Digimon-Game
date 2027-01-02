extends Node3D
## The Lancer's four-armed war god as it stands on the field: the shared mesh of
## _war_god_body.gd, posed on the CPU (two-bone reach for every arm and leg, 25 bones) and
## drawn by the vertex shader. Cosmetic only: chatur_indra_vajra.gd owns its clock, its
## place and every blow.
##
## tick() moves it on: it breathes, it walks (stride), and one action at a time plays over
## that: thrust(0..3), stamp(), gather(), release(). [member windows] open it over the foes it covers.
const Body := preload("res://combat/chatur_ult/_war_god_body.gd")

## A pose is one flat row of numbers, so poses mix by simple arithmetic:
## hips (offset 3, turn 3), chest turn 3, head turn 3, four arms (fist 3, spear's way 3,
## elbow's side 3), two feet (ankle 3, turn, tilt). Metres and degrees, in the figure's axes.
const SIZE := 58
const ARMS := 12
const FEET := 48
## A thrust from its start: drawn back, at full stretch (the blow), held, back on guard.
const DRAW := 0.17
const HIT := 0.27
const HELD := 0.42
const DONE := 0.72
## The last fourfold thrust, from release().
const LAST_HIT := 0.12

var fine := true
var age := 0.0
## Metres a second it walks; its steps follow.
var speed := 0.0
## Up to four windows in it through which the player sees the foes it covers (own hero
## only): the middle on the screen, the radius in screen heights, how open (0..1).
var windows: Array[Vector4] = []
## 0..1 closing, 1 whole, ..2 breaking up (war_god_pose).
var build := 1.0
var glow := 0.0
var glow_tint := Color("ffdc80")
var kindle := [1.0, 1.0, 1.0, 1.0]
## How bright the elements round the spears burn at all.
var burn := 1.0
var wind := Vector3(0, 0, -0.25)
## Where the four spear points are, in the figure's axes (for trails and beams).
var points: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
## The spears' roots (the foot of each head).
var necks: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]

var _step := 0.0
var _walk := 0.0
var _now := PackedFloat32Array()
var _from := PackedFloat32Array()
var _keys := []
var _t := -1.0
var _legs := 1.0
var _bones := PackedVector3Array()
var _hull: MeshInstance3D
var _prime: MeshInstance3D
var _flare: MeshInstance3D
var _shade: MeshInstance3D
var _skin: ShaderMaterial
var _glass: ShaderMaterial
var _depth: ShaderMaterial
var _ink: ShaderMaterial
var _fire: ShaderMaterial
var _see := false

static var _poses := {}


func setup(full := true, detail := true) -> void:
	fine = full
	_bones.resize(Body.BONES * 4)
	var mesh := Body.mesh(full)
	var room := AABB(Vector3(-7, -0.5, -7), Vector3(14, 12, 15))
	_ink = _paint("war_god_ink")
	_skin = _paint("war_god")
	_skin.next_pass = _ink
	_skin.set_shader_parameter("detail", 1.0 if detail else 0.0)
	_hull = _part(mesh, _skin, room)
	_fire = _paint("war_god_flare")
	_flare = _part(Body.flare_mesh(), _fire, room)
	_shade = MeshInstance3D.new()
	_shade.mesh = _quad()
	_shade.material_override = _blot()
	_shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shade.rotation.x = -PI / 2
	_shade.position.y = 0.05
	_shade.scale = Vector3(5.4, 4.6, 1)
	add_child(_shade)
	_now = pose("guard").duplicate()
	tick(0.0)


func _part(mesh: Mesh, mat: Material, room: AABB) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = mat
	part.custom_aabb = room
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	return part


static func _paint(file: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/%s.gdshader" % file)
	return mat


static func _quad() -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	return q


static func _blot() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.04, 0.03, 0.12, 0.5)
	mat.albedo_texture = _soft()
	mat.render_priority = -3
	return mat


static func _soft() -> GradientTexture2D:
	if not _poses.has("soft"):
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(0.5, 0.0)
		tex.width = 64
		tex.height = 64
		_poses["soft"] = tex
	return _poses["soft"]


# ---------------------------------------------------------------------------
# Poses
# ---------------------------------------------------------------------------
## A pose by its parts; what is left out stays as in the guard.
static func _make(d: Dictionary) -> PackedFloat32Array:
	var p := (pose("guard") if not d.has("root") else PackedFloat32Array()).duplicate()
	if p.is_empty():
		p.resize(SIZE)
	for part: Array in [["hip", 0], ["hip_r", 3], ["chest_r", 6], ["head_r", 9]]:
		if d.has(part[0]):
			_put(p, part[1], d[part[0]])
	for i in 4:
		if d.has("arm%d" % i):
			var arm: Array = d["arm%d" % i]
			_put(p, ARMS + i * 9, arm[0])
			_put(p, ARMS + i * 9 + 3, (arm[1] as Vector3).normalized())
			_put(p, ARMS + i * 9 + 6, (arm[2] as Vector3).normalized())
	for i in 2:
		if d.has("foot%d" % i):
			var foot: Array = d["foot%d" % i]
			_put(p, FEET + i * 5, foot[0])
			p[FEET + i * 5 + 3] = foot[1]
			p[FEET + i * 5 + 4] = foot[2]
	return p


static func _put(p: PackedFloat32Array, at: int, v: Vector3) -> void:
	p[at] = v.x
	p[at + 1] = v.y
	p[at + 2] = v.z


static func _get3(p: PackedFloat32Array, at: int) -> Vector3:
	return Vector3(p[at], p[at + 1], p[at + 2])


static func pose(key: String) -> PackedFloat32Array:
	if _poses.has(key):
		return _poses[key]
	var d := {}
	match key:
		"guard":
			# Feet apart, chest out; two spears levelled low, two raised behind like wings.
			d = {"root": true, "hip": Vector3(0, -0.12, 0), "hip_r": Vector3(0, 8, 0), "chest_r": Vector3(2, -4, 0), "head_r": Vector3(6, -2, 0),
					"arm0": [Vector3(-1.95, 3.5, 0.95), Vector3(-0.32, -0.2, 1), Vector3(-0.9, -0.1, -0.9)],
					"arm1": [Vector3(1.9, 3.35, 1.1), Vector3(0.34, -0.24, 1), Vector3(0.9, -0.1, -0.9)],
					"arm2": [Vector3(-2.35, 5.75, -0.35), Vector3(-0.42, 0.86, 0.36), Vector3(-0.8, -0.8, -0.5)],
					"arm3": [Vector3(2.35, 5.75, -0.35), Vector3(0.42, 0.86, 0.36), Vector3(0.8, -0.8, -0.5)],
					"foot0": [Vector3(-0.72, 0, -0.42), -24.0, 0.0], "foot1": [Vector3(0.74, 0, 0.5), 14.0, 0.0]}
		"draw0":
			d = {"hip": Vector3(-0.1, -0.34, -0.35), "hip_r": Vector3(0, -22, 0), "chest_r": Vector3(-4, -26, 0), "head_r": Vector3(8, 40, 0),
					"arm0": [Vector3(-1.5, 3.95, -1.0), Vector3(0.1, -0.06, 1), Vector3(-1, 0.3, -0.8)],
					"arm1": [Vector3(1.6, 4.1, 1.6), Vector3(0.7, 0.35, 1), Vector3(0.9, -0.6, 0)]}
		"hit0":
			d = {"hip": Vector3(0.1, -0.55, 0.75), "hip_r": Vector3(6, 22, 0), "chest_r": Vector3(12, 26, 0), "head_r": Vector3(-4, -38, 0),
					"arm0": [Vector3(-0.45, 4.05, 2.55), Vector3(0.0, -0.17, 1), Vector3(-0.7, -0.8, 0)],
					"arm1": [Vector3(2.1, 3.6, -0.6), Vector3(0.75, -0.1, 0.8), Vector3(0.9, 0, -0.9)],
					"arm2": [Vector3(-2.2, 5.7, -0.7), Vector3(-0.6, 0.9, -0.1), Vector3(-0.8, -0.8, -0.5)]}
		"draw1":
			d = {"hip": Vector3(0.1, -0.2, -0.3), "hip_r": Vector3(0, 20, 0), "chest_r": Vector3(-8, 26, 0), "head_r": Vector3(10, -36, 0),
					"arm1": [Vector3(1.7, 4.9, -0.5), Vector3(-0.1, -0.35, 1), Vector3(1, 0.2, -0.6)],
					"arm0": [Vector3(-1.7, 4.0, 1.5), Vector3(-0.7, 0.3, 1), Vector3(-0.9, -0.6, 0)]}
		"hit1":
			# Down into the ground ahead: the ice springs from where its point goes in.
			d = {"hip": Vector3(-0.05, -0.8, 0.7), "hip_r": Vector3(8, -22, 0), "chest_r": Vector3(24, -26, 0), "head_r": Vector3(-14, 36, 0),
					"arm1": [Vector3(0.5, 3.1, 2.45), Vector3(0.0, -0.5, 1), Vector3(0.8, -0.5, 0.1)],
					"arm0": [Vector3(-2.1, 3.5, -0.6), Vector3(-0.8, 0.1, 0.8), Vector3(-0.9, 0, -0.9)],
					"arm3": [Vector3(2.3, 5.3, -0.8), Vector3(0.6, 0.9, -0.2), Vector3(0.8, -0.8, -0.5)]}
		"draw2":
			d = {"hip": Vector3(0, 0.02, -0.35), "hip_r": Vector3(0, -18, 0), "chest_r": Vector3(-14, -24, 0), "head_r": Vector3(16, 36, 0),
					"arm2": [Vector3(-1.75, 6.3, -1.35), Vector3(0.14, -0.12, 1), Vector3(-1, 0.1, 0.1)],
					"arm3": [Vector3(2.0, 5.9, 0.4), Vector3(0.6, 0.7, 0.6), Vector3(0.8, -0.8, -0.3)]}
		"hit2":
			d = {"hip": Vector3(0.05, -0.5, 0.7), "hip_r": Vector3(8, 20, 0), "chest_r": Vector3(18, 28, 0), "head_r": Vector3(-8, -40, 0),
					"arm2": [Vector3(-0.35, 5.35, 2.2), Vector3(0.0, -0.42, 1), Vector3(-0.9, 0.5, 0)],
					"arm3": [Vector3(2.3, 5.6, -0.9), Vector3(0.7, 0.8, -0.2), Vector3(0.8, -0.8, -0.5)],
					"arm0": [Vector3(-2.0, 3.4, -0.2), Vector3(-0.7, -0.2, 0.8), Vector3(-0.9, 0, -0.9)]}
		"draw3":
			d = {"hip": Vector3(0, 0.05, -0.35), "hip_r": Vector3(0, 18, 0), "chest_r": Vector3(-12, 24, 0), "head_r": Vector3(12, -34, 0),
					"arm3": [Vector3(1.8, 6.1, -1.3), Vector3(-0.12, -0.06, 1), Vector3(1, 0.1, 0.1)],
					"arm2": [Vector3(-2.0, 5.9, 0.4), Vector3(-0.6, 0.7, 0.6), Vector3(-0.8, -0.8, -0.3)]}
		"hit3":
			d = {"hip": Vector3(-0.05, -0.42, 0.85), "hip_r": Vector3(6, -20, 0), "chest_r": Vector3(14, -28, 0), "head_r": Vector3(-6, 40, 0),
					"arm3": [Vector3(0.4, 5.2, 2.35), Vector3(0.0, -0.24, 1), Vector3(0.9, 0.5, 0)],
					"arm2": [Vector3(-2.3, 5.6, -0.9), Vector3(-0.7, 0.8, -0.2), Vector3(-0.8, -0.8, -0.5)],
					"arm1": [Vector3(2.0, 3.4, -0.2), Vector3(0.7, -0.2, 0.8), Vector3(0.9, 0, -0.9)]}
		"rise":
			# The change: crouched round its own light, arms folded in.
			d = {"hip": Vector3(0, -1.15, 0), "hip_r": Vector3(14, 0, 0), "chest_r": Vector3(34, 0, 0), "head_r": Vector3(18, 0, 0),
					"arm0": [Vector3(-0.8, 2.9, 1.3), Vector3(-0.2, 1, 0.25), Vector3(-1, -0.2, 0)],
					"arm1": [Vector3(0.8, 2.9, 1.3), Vector3(0.2, 1, 0.25), Vector3(1, -0.2, 0)],
					"arm2": [Vector3(-1.4, 3.9, 0.7), Vector3(-0.5, 1, 0), Vector3(-1, 0.2, -0.5)],
					"arm3": [Vector3(1.4, 3.9, 0.7), Vector3(0.5, 1, 0), Vector3(1, 0.2, -0.5)],
					"foot0": [Vector3(-0.72, 0, -0.35), -20.0, 0.0], "foot1": [Vector3(0.72, 0, 0.3), 14.0, 0.0]}
		"unfold":
			# All four arms thrown wide, a foot raised for the stamp.
			d = {"hip": Vector3(-0.2, 0.05, 0), "hip_r": Vector3(-6, 0, 4), "chest_r": Vector3(-14, 0, 0), "head_r": Vector3(-4, 0, 0),
					"arm0": [Vector3(-2.75, 3.6, 0.5), Vector3(-0.85, -0.45, 0.6), Vector3(-0.3, -0.4, -1)],
					"arm1": [Vector3(2.75, 3.6, 0.5), Vector3(0.85, -0.45, 0.6), Vector3(0.3, -0.4, -1)],
					"arm2": [Vector3(-2.35, 6.6, -0.2), Vector3(-0.5, 1, 0.1), Vector3(-1, -0.4, -0.2)],
					"arm3": [Vector3(2.35, 6.6, -0.2), Vector3(0.5, 1, 0.1), Vector3(1, -0.4, -0.2)],
					"foot0": [Vector3(-0.66, 0, -0.2), -16.0, 0.0], "foot1": [Vector3(0.78, 0.95, 0.75), 14.0, -14.0]}
		"stamp":
			d = {"hip": Vector3(0.05, -0.62, 0.15), "hip_r": Vector3(6, 0, 0), "chest_r": Vector3(16, 0, 0), "head_r": Vector3(-10, 0, 0),
					"arm0": [Vector3(-2.3, 3.0, 0.9), Vector3(-0.7, -0.35, 0.9), Vector3(-0.9, 0.2, -0.6)],
					"arm1": [Vector3(2.3, 3.0, 0.9), Vector3(0.7, -0.35, 0.9), Vector3(0.9, 0.2, -0.6)],
					"arm2": [Vector3(-2.6, 5.5, 0.1), Vector3(-0.75, 0.75, 0.5), Vector3(-0.8, -0.8, -0.4)],
					"arm3": [Vector3(2.6, 5.5, 0.1), Vector3(0.75, 0.75, 0.5), Vector3(0.8, -0.8, -0.4)],
					"foot0": [Vector3(-0.8, 0, -0.5), -26.0, 0.0], "foot1": [Vector3(0.8, 0, 0.75), 12.0, 0.0]}
		"gather":
			# All four spears drawn back, level, their points together ahead of it.
			d = {"hip": Vector3(0, -0.5, -0.6), "hip_r": Vector3(-4, -10, 0), "chest_r": Vector3(-12, -6, 0), "head_r": Vector3(14, 14, 0),
					"arm0": [Vector3(-1.85, 3.45, -0.95), Vector3(0.24, 0.0, 1), Vector3(-0.9, 0.4, -0.8)],
					"arm1": [Vector3(1.85, 3.45, -0.95), Vector3(-0.24, 0.0, 1), Vector3(0.9, 0.4, -0.8)],
					"arm2": [Vector3(-1.75, 6.1, -1.5), Vector3(0.22, -0.3, 1), Vector3(-1, 0.3, 0)],
					"arm3": [Vector3(1.75, 6.1, -1.5), Vector3(-0.22, -0.3, 1), Vector3(1, 0.3, 0)],
					"foot0": [Vector3(-0.9, 0, -1.05), -34.0, 0.0], "foot1": [Vector3(0.8, 0, 0.75), 8.0, 0.0]}
		"release":
			d = {"hip": Vector3(0, -0.75, 1.0), "hip_r": Vector3(8, 0, 0), "chest_r": Vector3(22, 0, 0), "head_r": Vector3(-14, 0, 0),
					"arm0": [Vector3(-0.62, 3.55, 2.75), Vector3(0.1, -0.05, 1), Vector3(-1, -0.4, 0)],
					"arm1": [Vector3(0.62, 3.55, 2.75), Vector3(-0.1, -0.05, 1), Vector3(1, -0.4, 0)],
					"arm2": [Vector3(-0.72, 4.75, 2.5), Vector3(0.12, -0.24, 1), Vector3(-1, 0.6, 0)],
					"arm3": [Vector3(0.72, 4.75, 2.5), Vector3(-0.12, -0.24, 1), Vector3(1, 0.6, 0)],
					"foot0": [Vector3(-0.8, 0, -1.2), -30.0, 18.0], "foot1": [Vector3(0.75, 0, 1.55), 6.0, 0.0]}
	_poses[key] = _make(d)
	return _poses[key]


## [[seconds from now, pose, how it gets there (an ease curve)], ...]; then back to its
## guard. legs: how far the action rules the feet of a figure that stands.
func act(keys: Array, legs := 1.0) -> void:
	_from = _now.duplicate()
	_keys = keys
	_legs = legs
	_t = 0.0


func thrust(arm: int) -> void:
	act([[DRAW, "draw%d" % arm, 0.4], [HIT, "hit%d" % arm, 3.0], [HELD, "hit%d" % arm, 1.0], [DONE, "", -1.7]])


func stamp(before: float) -> void:
	act([[before * 0.32, "rise", 1.0], [before * 0.78, "unfold", 0.35], [before, "stamp", 3.0], [before + 0.22, "stamp", 1.0], [before + 0.55, "", -1.7]])


func gather(seconds: float) -> void:
	act([[seconds, "gather", 0.3], [seconds + 9.0, "gather", 1.0]])


func release() -> void:
	act([[LAST_HIT, "release", 2.5], [9.0, "release", 1.0]])


func busy() -> bool:
	return _t >= 0.0


# ---------------------------------------------------------------------------
# Every frame
# ---------------------------------------------------------------------------
func tick(delta: float) -> void:
	age += delta
	_walk = move_toward(_walk, clampf(speed / 3.0, 0.0, 1.0), delta * 5.0)
	_step = fposmod(_step + delta * maxf(speed, 1.5) * 0.155, 1.0) if _walk > 0.0 else 0.0
	var base := _base()
	if _t >= 0.0:
		_t += delta
		_act(base)
	else:
		_now = base
	_solve()
	_dress()


## Its guard, breathing; its walk over that.
func _base() -> PackedFloat32Array:
	var p := pose("guard").duplicate()
	var b := sin(age * 2.3)
	p[1] += b * 0.035
	p[6] += b * 1.2
	for i in 4:
		var at := ARMS + i * 9
		var s := sin(age * 2.3 - 0.5 - i * 0.6)
		p[at + 1] += s * 0.06
		p[at + 4] += s * 0.02
	if _walk > 0.0:
		var a := TAU * _step
		p[1] += (absf(sin(a)) * 0.22 - 0.2) * _walk
		p[2] += 0.12 * _walk
		p[4] = lerpf(p[4], sin(a) * 9.0, _walk)
		p[6] += 7.0 * _walk
		p[7] = lerpf(p[7], -sin(a) * 12.0, _walk)
		for i in 2:
			var at := FEET + i * 5
			var f := a + PI * i
			var side := -0.52 if i == 0 else 0.52
			p[at] = lerpf(p[at], side, _walk)
			p[at + 1] += maxf(-sin(f), 0.0) * 0.55 * _walk
			p[at + 2] = lerpf(p[at + 2], cos(f) * 1.05, _walk)
			p[at + 3] = lerpf(p[at + 3], 0.0, _walk)
			p[at + 4] = maxf(-sin(f + 0.7), 0.0) * 32.0 * _walk
		for i in 4:
			var at := ARMS + i * 9
			p[at + 2] += sin(a + (0.0 if i % 2 == 0 else PI)) * 0.22 * _walk
			p[at + 1] += absf(sin(a)) * 0.1 * _walk
	return p


func _act(base: PackedFloat32Array) -> void:
	var from := _from
	var t0 := 0.0
	for key: Array in _keys:
		var t1 := float(key[0])
		var to := base if key[1] == "" else pose(key[1])
		if _t < t1:
			var k := ease(clampf((_t - t0) / maxf(t1 - t0, 0.001), 0.0, 1.0), float(key[2]))
			for i in SIZE:
				_now[i] = lerpf(from[i], to[i], k)
			# On the move the feet keep walking under the blow.
			var free := maxf(_walk, 1.0 - _legs)
			if free > 0.0:
				for i in range(FEET, SIZE):
					_now[i] = lerpf(_now[i], base[i], free)
			return
		from = to
		t0 = t1
	_t = -1.0
	_now = base


static func _basis(deg: Vector3) -> Basis:
	return Basis.from_euler(deg * (PI / 180.0))


static func _limb(dir: Vector3, back: Vector3) -> Basis:
	# A limb whose rest is straight down: its -Z side turned towards [param back].
	var y := -dir
	var z := -(back - y * back.dot(y))
	if z.length_squared() < 0.0001:
		z = Vector3.BACK - y * y.z
	z = z.normalized()
	return Basis(y.cross(z), y, z)


## Two bones from [param root] to [param tip], the joint towards [param side]; the joint.
static func _joint(root: Vector3, tip: Vector3, side: Vector3, a: float, b: float) -> Vector3:
	var way := tip - root
	var d := clampf(way.length(), absf(a - b) + 0.05, (a + b) * 0.998)
	var dir := way.normalized()
	var along := (a * a - b * b + d * d) / (2.0 * d)
	var out := (side - dir * side.dot(dir)).normalized()
	return root + dir * along + out * sqrt(maxf(a * a - along * along, 0.0))


func _solve() -> void:
	var p := _now
	var hips := Transform3D(_basis(_get3(p, 3)), Vector3(0, Body.HIP_Y, 0) + _get3(p, 0))
	_bone(Body.HIPS, hips, Vector3(0, Body.HIP_Y, 0))
	var chest := Transform3D(hips.basis * _basis(_get3(p, 6)), hips * (Body.WAIST - Vector3(0, Body.HIP_Y, 0)))
	_bone(Body.CHEST, chest, Body.WAIST)
	_bone(Body.HEAD, Transform3D(chest.basis * _basis(_get3(p, 9)), chest * (Body.NECK - Body.WAIST)), Body.NECK)
	var shift := Vector3(p[0], p[1], p[2])
	for i in 4:
		var at := ARMS + i * 9
		var b := Body.ARM + i * 4
		var rest: Vector3 = Body.SHOULDERS[i]
		var root := chest * (rest - Body.WAIST)
		var fist := _get3(p, at) + shift
		var way := _get3(p, at + 3).normalized()
		var side := _get3(p, at + 6)
		# The fist closes round the shaft: its wrist lies back towards the shoulder.
		var arm := (fist - root).normalized()
		var up := (-arm + way * arm.dot(way)).normalized()
		var hand := Basis(up.cross(way), up, way)
		var wrist := fist - hand * Body.GRIP
		var reach := wrist - root
		var most := (Body.UPPER + Body.FORE) * 0.998
		if reach.length() > most:
			wrist = root + reach.normalized() * most
		var elbow := _joint(root, wrist, side, Body.UPPER, Body.FORE)
		var upper := _limb((elbow - root).normalized(), side)
		var lower := _limb((wrist - elbow).normalized(), side)
		_bone(b, Transform3D(chest.basis.orthonormalized().slerp(upper.orthonormalized(), 0.34 if i < 2 else 0.26), root), rest)
		_bone(b + 1, Transform3D(upper, root), rest)
		_bone(b + 2, Transform3D(lower, elbow), rest + Vector3(0, -Body.UPPER, 0))
		_bone(b + 3, Transform3D(hand, wrist), rest + Vector3(0, -Body.UPPER - Body.FORE, 0))
		var grip := wrist + hand * Body.GRIP
		points[i] = grip + way * (Body.POINT + 0.1)
		necks[i] = grip + way * Body.NECK_Z
	for i in 2:
		var at := FEET + i * 5
		var b := Body.LEG + i * 3
		var rest := Vector3(-Body.HIP_X if i == 0 else Body.HIP_X, Body.HIP_Y, 0)
		var root := hips * (rest - Vector3(0, Body.HIP_Y, 0))
		var foot := Basis.from_euler(Vector3(deg_to_rad(p[at + 4]), deg_to_rad(p[at + 3]), 0))
		var ankle := _get3(p, at) + Vector3(0, Body.ANKLE_Y, 0) + Vector3(0, absf(sin(deg_to_rad(p[at + 4]))) * 0.7, 0)
		var fore := foot * Vector3(0, 0, 1)
		var knee := _joint(root, ankle, fore + Vector3(-0.25 if i == 0 else 0.25, 0, 0), Body.THIGH, Body.SHIN)
		_bone(b, Transform3D(_limb((knee - root).normalized(), -fore), root), rest)
		_bone(b + 1, Transform3D(_limb((ankle - knee).normalized(), -fore), knee), rest + Vector3(0, -Body.THIGH, 0))
		_bone(b + 2, Transform3D(foot, ankle), rest + Vector3(0, -Body.THIGH - Body.SHIN, 0))


func _bone(i: int, at: Transform3D, rest: Vector3) -> void:
	_bones[i * 4] = at.basis.x
	_bones[i * 4 + 1] = at.basis.y
	_bones[i * 4 + 2] = at.basis.z
	_bones[i * 4 + 3] = at.origin - at.basis * rest


func _dress() -> void:
	var see := false
	for w in windows:
		see = see or w.w > 0.02
	if see != _see:
		_look_through(see)
	var lit := Vector4(kindle[0], kindle[1], kindle[2], kindle[3])
	for mat: ShaderMaterial in ([_glass, _depth, _ink, _fire] if see else [_skin, _ink, _fire]):
		mat.set_shader_parameter("bones", _bones)
		mat.set_shader_parameter("age", age)
		mat.set_shader_parameter("build", build)
		mat.set_shader_parameter("wind", wind)
	for mat: ShaderMaterial in ([_glass] if see else [_skin]):
		mat.set_shader_parameter("kindle", lit)
		mat.set_shader_parameter("glow", glow)
		mat.set_shader_parameter("glow_tint", glow_tint)
	if see:
		var open: Array[Vector4] = windows.duplicate()
		open.resize(4)
		for mat: ShaderMaterial in [_glass, _depth, _ink]:
			mat.set_shader_parameter("windows", open)
	_fire.set_shader_parameter("kindle", lit)
	var whole := clampf(1.0 - absf(build - 1.0) * 2.5, 0.0, 1.0)
	_fire.set_shader_parameter("fade", burn * whole)
	_flare.visible = burn * whole > 0.02 and lit != Vector4.ZERO
	_shade.visible = whole > 0.02
	(_shade.material_override as StandardMaterial3D).albedo_color.a = 0.5 * whole


## Solid, or with windows: then its depth goes first, its skin after, both transparent, and
## before the lights of the field.
func _look_through(on: bool) -> void:
	_see = on
	if on and _glass == null:
		_glass = _paint("war_god_glass")
		_glass.set_shader_parameter("detail", _skin.get_shader_parameter("detail"))
		_glass.render_priority = -1
		_glass.next_pass = null
		_depth = _paint("war_god_glass")
		_depth.set_shader_parameter("prime", 1.0)
		_depth.render_priority = -2
		# The ink line goes with the depth: solid, but for the windows.
		_depth.next_pass = _ink
		_prime = _part(_hull.mesh, _depth, _hull.custom_aabb)
	_hull.material_override = _glass if on else _skin
	_ink.set_shader_parameter("open", 1.0 if on else 0.0)
	if _prime != null:
		_prime.visible = on


static func warm(slicer: SceneTree = null) -> void:
	await Body.warm(slicer)
	for key in ["guard", "draw0", "hit0", "draw1", "hit1", "draw2", "hit2", "draw3", "hit3", "rise", "unfold", "stamp", "gather", "release"]:
		pose(key)
		await FrameSlicer.pace(slicer)
