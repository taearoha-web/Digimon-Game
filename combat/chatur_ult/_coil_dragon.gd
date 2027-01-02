extends Node3D
## The guardian dragon of มังกรขดพิทักษ์ (chatur_four_guardians.gd). A kit, never a skill's own
## script (its name starts with "_").
##
## One creature, sculpted here in code once and kept: a broad calm head with kind, stern
## eyes under gold brows, a kite shield on its brow, deer's antlers, long whiskers and an
## ivory mane that curls like clouds; a long armoured body whose every scale is a small kite
## shield with a gold rim; four short strong legs; a fan of a tail.
##
## The mesh lies along +Z (0 = the nose); its vertex shader lays it on a spine of SPINE
## points (shaders/chatur_coil.gdshaderinc) that _coil_path.gd bends anew every frame, and
## lifts the scales in a running wave. Two draws: the dragon and its shadow.
##
##   var dragon := CoilDragon.call_up(field, rich)
##   dragon.pose(spine, ups)            # SPINE points an even STEP apart from the nose
##   dragon.look(slim, clock, jaw, gone, wall)
##
## Cosmetic only: whoever calls it frees it.

const SKIN := preload("res://shaders/chatur_coil_dragon.gdshader")
const SHADOW := preload("res://shaders/chatur_coil_shadow.gdshader")
const SHIELD := preload("res://shaders/chatur_coil_shield.gdshader")
const DOME := preload("res://shaders/chatur_coil_dome.gdshader")
const Sculpt := preload("res://combat/ascend_ult/_sky_dragon.gd")

const SPINE := 64
## The mesh, in metres behind the nose: the stiff skull, the body's end, the tail's tip.
const SKULL := 3.6
const BODY_END := 71.0
const LENGTH := 78.0
const STEP := LENGTH / float(SPINE - 1)
## The parts, as the shader knows them (COLOR.g, in eighths).
enum {BODY, PAINT, LOCK, GOLD, EYE, SCALE, PLATE, IVORY}

static var _meshes := {}

var _mats: Array[ShaderMaterial] = []
var _skin: ShaderMaterial


static func call_up(parent: Node3D, rich := true) -> Node3D:
	var dragon: Node3D = new()
	dragon.name = "CoilDragon"
	parent.add_child(dragon)
	dragon._put(shadow_mesh(), SHADOW, -2, "CoilShadow")
	dragon._skin = dragon._put(dragon_mesh(rich and VfxBudget.quality() > 0), SKIN, 2, "CoilBody")
	return dragon


## Its meshes, sculpted ahead of the first cast (AscendUlt.warm_class).
static func warm(slicer: SceneTree = null) -> void:
	dragon_mesh(VfxBudget.quality() > 0)
	await FrameSlicer.pace(slicer)
	shadow_mesh()
	await FrameSlicer.pace(slicer)
	shield_mesh()
	await FrameSlicer.pace(slicer)
	great_shield()
	await FrameSlicer.pace(slicer)
	dome_mesh()
	await FrameSlicer.pace(slicer)


func _put(mesh: Mesh, shader: Shader, order: int, label: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = order
	mat.set_shader_parameter("spacing", STEP)
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Its shape is only known to the shader: a box round all it does.
	node.custom_aabb = AABB(Vector3(-16, -4, -16), Vector3(32, 24, 32))
	add_child(node)
	VfxBudget.track_decoration(node)
	_mats.append(mat)
	return mat


func pose(spine: PackedVector3Array, ups: PackedVector3Array) -> void:
	for mat in _mats:
		mat.set_shader_parameter("pts", spine)
		mat.set_shader_parameter("ups", ups)


## [param wall]: the scales (rest angle, how far the wave has run, how high it lifts, shine).
func look(slim: float, clock: float, jaw: float, gone: float, wall: Vector4, body := 1.0, near_body := 1.0) -> void:
	for mat in _mats:
		mat.set_shader_parameter("now", Vector4(slim, clock, jaw, gone))
	_skin.set_shader_parameter("wall", wall)
	_skin.set_shader_parameter("body", body)
	_skin.set_shader_parameter("near_body", near_body)


# ---------------------------------------------------------------------------
# The sculpture
# ---------------------------------------------------------------------------

## The body's half width [param s] metres behind the nose.
static func girth(s: float) -> float:
	var f := clampf((s - SKULL) / (BODY_END - SKULL), 0.0, 1.0)
	return lerpf(0.74, 0.98, smoothstep(0.0, 0.16, f)) * (1.0 - 0.8 * smoothstep(0.5, 1.0, f))


## The dragon. [param fine] false: fewer, larger scales and locks (low quality, an AI's).
static func dragon_mesh(fine := true) -> ArrayMesh:
	var key := "dragon_%s" % fine
	if not _meshes.has(key):
		var k: Sculpt.Clay = Sculpt.Clay.new()
		k.dice.seed = 31
		_trunk(k, fine)
		_scales(k, fine)
		_crest(k, fine)
		_head(k, fine)
		_mane(k, fine)
		for side: float in [-1.0, 1.0]:
			_leg(k, 11.5, side, true, fine)
			_leg(k, 40.0, side, false, fine)
		_tail(k, fine)
		_meshes[key] = k.mesh()
	return _meshes[key]


static func _trunk(k: Sculpt.Clay, fine: bool) -> void:
	k.part = BODY
	k.opacity = 0.96
	var rings := []
	var tones := []
	var turns := PackedFloat32Array()
	var sides := 12 if fine else 8
	var steps := 76 if fine else 50
	for i in steps + 1:
		var s := lerpf(2.9, BODY_END, float(i) / steps)
		var g := girth(s) * 0.94
		var ring := PackedVector3Array()
		for j in sides + 1:
			var a := TAU * j / sides
			ring.append(Vector3(cos(a) * g, sin(a) * g * (1.0 if sin(a) > 0.0 else 0.9), s))
		rings.append(ring)
		tones.append(Vector2(0.4, 0.9))
		turns.append(s * 1.7)
	k.loft(rings, tones, turns)


## A kite shield: its top edge at [param at], its point towards [param along], its face
## towards [param out]. Returns the first vertex.
static func _kite(k: Sculpt.Clay, at: Vector3, along: Vector3, out: Vector3, wide: float, long: float, proud: float, tone: float) -> int:
	var first := k.v.size()
	var side := along.cross(out).normalized()
	# [across, along]: a flat top with a small point, straight shoulders, a long tip.
	var line := [Vector2(-0.46, 0.04), Vector2(0.0, -0.1), Vector2(0.46, 0.04), Vector2(0.47, 0.5), Vector2(0.0, 1.0), Vector2(-0.47, 0.5)]
	var hub := k.pt(at + along * long * 0.4 + out * proud, out, tone, Vector2(1.0, 0.4))
	for p: Vector2 in line:
		var lean := (side * p.x * 1.1 + along * (p.y - 0.42) * 0.8 + out * 1.0).normalized()
		k.pt(at + side * p.x * wide + along * p.y * long, lean, tone, Vector2(0.0, p.y))
	var n := line.size()
	for i in n:
		k.tri(hub, hub + 1 + i, hub + 1 + (i + 1) % n)
	return first


## The armour: rows of kite shields over the back and flanks, each row between the last
## one's; the shader hinges them on their top edge.
static func _scales(k: Sculpt.Clay, fine: bool) -> void:
	k.part = SCALE
	k.opacity = 0.9
	var s := 3.1
	var row := 0
	var coarse := 1.0 if fine else 1.5
	while s < BODY_END - 1.0:
		var g := girth(s)
		var wide := maxf(g, 0.36) * 0.86 * coarse
		var long := maxf(g, 0.5) * 1.12 * coarse
		var step := 40.0 * coarse
		var count := (5 if row % 2 == 0 else 4) if fine else (3 if row % 2 == 0 else 4)
		for i in count:
			var off := (float(i) - float(count - 1) * 0.5) * step
			var a := PI * 0.5 + deg_to_rad(off)
			var out := Vector3(cos(a), sin(a), 0.0)
			var proud := g * 0.13
			var tone := 0.45 + 0.35 * k.dice.randf()
			var first := _kite(k, Vector3(cos(a) * g * 0.95, sin(a) * g * 0.95, s), Vector3(0, 0, 1), out, wide, long, proud, tone)
			for v in range(first, k.v.size()):
				k.move[v * 4] = a
				k.move[v * 4 + 1] = k.v[v].z - s
				k.move[v * 4 + 2] = k.v[v].x * out.x + k.v[v].y * out.y - g * 0.95
				k.move[v * 4 + 3] = 0.0
		s += long * 0.52
		row += 1


## A low crest of curled fins from the neck to the tail.
static func _crest(k: Sculpt.Clay, fine: bool) -> void:
	k.part = LOCK
	k.opacity = 1.0
	var s := 6.0
	var i := 0
	while s < BODY_END:
		var g := girth(s)
		var tall := g * (0.95 + 0.25 * float(i % 2))
		k.phase = s * 0.6
		k.blade([Vector3(0, g * 0.85, s - 0.35 * g), Vector3(0, g * 1.0 + tall * 0.55, s + g * 0.15), Vector3(0, g + tall * 0.95, s + g * 0.75), Vector3(0, g + tall * 0.8, s + g * 1.35)], Vector3.RIGHT, g * 0.36, g * 0.08, 0.45, 0.04, 3 if fine else 2)
		s += g * (0.95 if fine else 1.4)
		i += 1
	k.phase = 0.0


## The skull and the jaw, the eyes under their brows, the shield on the brow, the antlers,
## the cheeks' plates, the whiskers and the beard.
static func _head(k: Sculpt.Clay, fine: bool) -> void:
	k.part = PAINT
	k.opacity = 1.0
	var sides := 16 if fine else 10
	# [z, half width, top, bottom]: a square calm muzzle, a dip, a wide brow, the skull.
	var skull := [[0.0, 0.24, 0.22, 0.0], [0.05, 0.48, 0.45, -0.1], [0.32, 0.68, 0.58, -0.16], [0.72, 0.62, 0.42, -0.17], [1.15, 0.64, 0.42, -0.19],
			[1.55, 0.8, 0.68, -0.21], [2.0, 1.02, 0.98, -0.28], [2.5, 1.1, 1.12, -0.48], [3.05, 0.96, 1.0, -0.68], [3.6, 0.78, 0.82, -0.74]]
	var rings := []
	var tones := []
	var turns := PackedFloat32Array()
	for r: Array in skull:
		rings.append(Sculpt._oval(float(r[0]), float(r[1]), float(r[2]), float(r[3]), sides))
		tones.append(Vector2(0.15, 0.9 if float(r[0]) > 0.1 else 0.45) if float(r[0]) < 1.3 else Vector2(0.1, 0.7))
		turns.append(float(r[0]))
	k.loft(rings, tones, turns, true)
	k.jaw = 1.0
	rings = []
	tones = []
	turns = PackedFloat32Array()
	for r: Array in [[0.2, 0.24, -0.2, -0.34], [0.34, 0.48, -0.17, -0.47], [0.85, 0.56, -0.19, -0.56], [1.5, 0.68, -0.21, -0.64], [2.1, 0.88, -0.24, -0.72], [2.65, 0.84, -0.3, -0.72]]:
		var mid := (float(r[2]) + float(r[3])) * 0.5
		var ring := PackedVector3Array()
		for j in 11:
			var a := TAU * j / 10.0
			ring.append(Vector3(cos(a) * float(r[1]), mid + sin(a) * (float(r[2]) - mid), float(r[0])))
		rings.append(ring)
		tones.append(Vector2(0.95, 0.25))
		turns.append(float(r[0]))
	k.loft(rings, tones, turns, true)
	# Inside the mouth: a warm glow and a tongue.
	k.part = EYE
	k.face([Vector3(-0.36, -0.15, 0.4), Vector3(0.36, -0.15, 0.4), Vector3(0.6, -0.16, 2.0), Vector3(-0.6, -0.16, 2.0)], Vector3.UP, 0.22)
	k.part = GOLD
	k.blade([Vector3(0, -0.11, 1.9), Vector3(0, -0.01, 1.3), Vector3(0, -0.05, 0.7), Vector3(0, 0.05, 0.34)], Vector3.UP, 0.2, 0.05, 0.4, 0.0)
	# The beard: an elder's, one long lock between shorter ones.
	k.part = LOCK
	for i in 5:
		var x := float(i - 2)
		var long: float = [0.5, 0.78, 1.0, 0.78, 0.5][i]
		k.phase = float(i) * 0.9
		k.blade([Vector3(x * 0.15, -0.4, 0.46 + absf(x) * 0.12), Vector3(x * 0.26, -0.95 * long - 0.1, 0.4 + absf(x) * 0.2), Vector3(x * 0.4, -1.75 * long, 0.95 + absf(x) * 0.2), Vector3(x * 0.42, -2.45 * long, 0.75 + absf(x) * 0.2)], Vector3(0, 0.1, 1), 0.19, 0.06, 0.85, 0.16, 7 if fine else 4)
	k.phase = 0.0
	k.jaw = 0.0
	for side: float in [-1.0, 1.0]:
		k.part = PAINT
		# A broad ox's nose: flared nostrils low at its sides, a gold line curled round each.
		k.ball(Vector3(side * 0.42, 0.24, 0.3), Vector3(0.24, 0.17, 0.32), 0.75, 9, 6, 0.0, side * 0.3)
		k.part = EYE
		k.ball(Vector3(side * 0.43, 0.2, 0.03), Vector3(0.1, 0.05, 0.05), 0.0, 6, 4, 0.0, side * 0.5)
		k.part = GOLD
		k.tube([Vector3(side * 0.2, 0.3, 0.0), Vector3(side * 0.34, 0.41, 0.08), Vector3(side * 0.56, 0.4, 0.2), Vector3(side * 0.7, 0.27, 0.4), Vector3(side * 0.66, 0.16, 0.62), Vector3(side * 0.6, 0.24, 0.78)], [0.0, 0.035, 0.045, 0.045, 0.04, 0.0], 5, 0.9)
		# The eye, set to look up and out: a dark almond, the white, a gold iris, a round pupil.
		k.part = EYE
		var eye := Vector3(side * 0.62, 0.53, 1.6)
		var gaze := Vector3(side * 0.74, 0.42, -0.52).normalized()
		k.ball(eye, Vector3(0.165, 0.21, 0.375), 0.03, 10, 7, 0.2, side * 0.35)
		k.part = IVORY
		k.ball(eye + gaze * 0.05, Vector3(0.155, 0.185, 0.35), 1.0, 10, 7, 0.2, side * 0.35)
		k.part = EYE
		k.ball(eye + gaze * 0.125, Vector3(0.105, 0.145, 0.17), 0.42, 9, 6, 0.2, side * 0.35)
		k.ball(eye + gaze * 0.185, Vector3(0.06, 0.09, 0.095), 0.0, 8, 5, 0.2, side * 0.35)
		k.ball(eye + gaze * 0.235 + Vector3(0, 0.05, -0.04), Vector3(0.03, 0.035, 0.035), 1.0, 5, 4)
		k.part = PAINT
		# The lids: the upper one low and level, which makes it kind.
		k.tube([Vector3(side * 0.52, 0.52, 1.16), Vector3(side * 0.66, 0.74, 1.4), Vector3(side * 0.74, 0.8, 1.66), Vector3(side * 0.92, 0.7, 2.02)], [0.03, 0.07, 0.075, 0.0], 6, 1.0)
		k.tube([Vector3(side * 0.56, 0.42, 1.18), Vector3(side * 0.76, 0.34, 1.42), Vector3(side * 0.9, 0.38, 1.72), Vector3(side * 0.98, 0.54, 2.02)], [0.0, 0.05, 0.05, 0.0], 5, 0.9)
		# The brow: a gold roll, and an old sage's long ivory eyebrows streaming off it.
		k.part = GOLD
		k.tube([Vector3(side * 0.12, 0.5, 0.95), Vector3(side * 0.3, 0.74, 1.12), Vector3(side * 0.6, 0.97, 1.44), Vector3(side * 0.9, 1.06, 1.84), Vector3(side * 1.14, 1.04, 2.2), Vector3(side * 1.24, 1.22, 2.42), Vector3(side * 1.12, 1.36, 2.36)], [0.03, 0.1, 0.13, 0.12, 0.1, 0.07, 0.02], 7, 0.85)
		k.part = LOCK
		for i in 3:
			var u := float(i)
			k.phase = u + side
			k.blade([Vector3(side * (0.6 + 0.2 * u), 0.98 + 0.03 * u, 1.34 + 0.3 * u), Vector3(side * (1.0 + 0.16 * u), 1.36 - 0.06 * u, 1.62 + 0.3 * u), Vector3(side * (1.5 + 0.12 * u), 1.4 - 0.2 * u, 2.2 + 0.26 * u), Vector3(side * (1.95 + 0.05 * u), 1.05 - 0.26 * u, 2.6 + 0.3 * u)], Vector3(-side * 0.3, 0.85, -0.45), 0.17, 0.06, 1.0, 0.1, 5 if fine else 3)
		# The lip's gold edge.
		k.part = GOLD
		k.tube([Vector3(side * 0.36, 0.04, 0.03), Vector3(side * 0.67, -0.02, 0.36), Vector3(side * 0.66, -0.08, 0.95), Vector3(side * 0.82, 0.0, 1.55), Vector3(side * 1.06, 0.2, 2.1)], [0.02, 0.042, 0.042, 0.045, 0.0], 5, 0.7)
		# Fangs above, two short tusks below.
		k.part = IVORY
		k.spike(Vector3(side * 0.48, 0.0, 0.34), Vector3(side * 0.5, -0.46, 0.28), 0.1, 6, 1.0)
		for i in 3:
			k.spike(Vector3(side * (0.57 + 0.03 * i), -0.08, 0.72 + 0.32 * i), Vector3(side * (0.58 + 0.03 * i), -0.26, 0.7 + 0.32 * i), 0.075, 4, 1.0)
		k.jaw = 1.0
		k.spike(Vector3(side * 0.46, -0.24, 0.62), Vector3(side * 0.6, 0.16, 0.54), 0.085, 6, 1.0)
		k.jaw = 0.0
		# A deer's antlers: a round beam swept up and back, its tines.
		k.part = GOLD
		k.ball(Vector3(side * 0.52, 1.04, 2.36), Vector3(0.22, 0.15, 0.22), 0.6, 8, 5)
		var beam := 7 if fine else 5
		k.tube([Vector3(side * 0.5, 0.95, 2.34), Vector3(side * 0.74, 1.62, 2.52), Vector3(side * 1.2, 2.26, 2.98), Vector3(side * 1.68, 2.94, 3.66), Vector3(side * 1.82, 3.62, 4.26), Vector3(side * 1.56, 4.26, 4.66)], [0.17, 0.155, 0.14, 0.115, 0.08, 0.0], beam, 0.75)
		k.tube([Vector3(side * 0.74, 1.56, 2.5), Vector3(side * 0.94, 2.0, 2.12), Vector3(side * 0.98, 2.54, 1.98)], [0.12, 0.09, 0.0], 6, 0.85)
		k.tube([Vector3(side * 1.14, 2.2, 2.92), Vector3(side * 1.7, 2.54, 2.86), Vector3(side * 2.02, 3.04, 2.92)], [0.115, 0.08, 0.0], 6, 0.85)
		k.tube([Vector3(side * 1.6, 2.82, 3.54), Vector3(side * 2.12, 3.2, 3.78), Vector3(side * 2.4, 3.74, 3.98)], [0.1, 0.07, 0.0], 6, 0.85)
		if fine:
			k.tube([Vector3(side * 1.8, 3.46, 4.12), Vector3(side * 1.46, 3.7, 4.68), Vector3(side * 1.4, 3.98, 5.08)], [0.08, 0.055, 0.0], 5, 0.85)
		# A leaf of an ear.
		k.part = LOCK
		k.blade([Vector3(side * 0.92, 0.84, 2.5), Vector3(side * 1.5, 1.0, 2.76), Vector3(side * 2.1, 0.9, 3.3)], Vector3(0, 0.75, -0.65), 0.32, 0.08, 0.2, 0.05, 4)
		# The cheek's armour: three kite shields fanned back.
		k.part = PLATE
		for i in 3:
			var u := float(i)
			var out := Vector3(side, 0.35 - 0.35 * u, -0.25).normalized()
			var back := Vector3(side * 0.42, 0.12 - 0.42 * u, 1.0)
			back = (back - out * back.dot(out)).normalized()
			_kite(k, Vector3(side * (1.02 - 0.05 * u), 0.36 - 0.38 * u, 2.06 + 0.06 * u), back, out, 0.6, 1.05 - 0.12 * u, 0.13, 0.7)
		# The whiskers: long, thrown out sideways in an easy curve.
		k.part = EYE
		k.phase = side
		var way := []
		var thin := []
		var n := 24 if fine else 12
		for i in n + 1:
			var u := float(i) / n
			way.append(Vector3(side * (0.6 + 2.9 * sin(u * 2.1) + 0.5 * u), 0.2 + 1.0 * sin(u * 4.2) - 0.3 * u, 0.36 - 1.2 * sin(u * PI) * (1.0 - u) + 7.6 * pow(u, 1.6)))
			thin.append(lerpf(0.07, 0.018, u))
		k.tube(way, thin, 4, 0.72, 0.55)
		k.phase = 0.0
	# The shield on its brow, a gem in it, and the ridge of its nose.
	k.part = PLATE
	_kite(k, Vector3(0, 1.17, 2.44), Vector3(0, -0.42, -0.9).normalized(), Vector3(0, 0.9, -0.42).normalized(), 0.72, 1.24, 0.18, 0.9)
	k.part = PAINT
	k.ball(Vector3(0, 0.34, 0.2), Vector3(0.27, 0.2, 0.3), 0.9, 9, 6)
	k.part = IVORY
	k.ball(Vector3(0, 1.14, 1.92), Vector3(0.14, 0.11, 0.17), 0.7, 9, 6, 0.45)
	k.part = GOLD
	k.tube([Vector3(0, 0.5, 0.2), Vector3(0, 0.6, 0.36), Vector3(0, 0.46, 0.76), Vector3(0, 0.46, 1.06), Vector3(0, 0.66, 1.34)], [0.0, 0.07, 0.06, 0.06, 0.0], 5, 0.8)


## The mane: broad ivory locks swept back off the skull that curl at their ends like clouds.
static func _mane(k: Sculpt.Clay, fine: bool) -> void:
	k.part = LOCK
	k.opacity = 1.0
	# [locks, where they root, how far out, their length, their width, tone]
	var layers := [[15, 3.75, 1.5, 4.2, 0.42, 0.25], [13, 3.25, 1.55, 3.2, 0.38, 0.55], [9, 2.85, 1.3, 2.2, 0.34, 0.85]]
	for l in layers.size():
		var row: Array = layers[l]
		var count := int(row[0]) if fine else int(row[0]) * 2 / 3
		for i in count:
			# All the way round but for the throat.
			var a := lerpf(-0.85, PI + 0.85, (float(i) + 0.5 * float(l % 2)) / float(count - 1 + (l % 2)))
			var out := Vector3(cos(a), sin(a), 0.0)
			var long := float(row[3]) * k.dice.randf_range(0.86, 1.14)
			var far := float(row[2]) * k.dice.randf_range(0.92, 1.1)
			var z := float(row[1])
			var swirl := Vector3(-out.y, out.x, 0.0) * (0.5 if i % 2 == 0 else -0.5)
			k.phase = k.dice.randf() * TAU
			# It lies back, swells, and its tip curls outward and round, as a cloud's does.
			k.blade([out * 0.7 + Vector3(0, 0.05, z - 0.35), out * far * 0.92 + Vector3(0, 0.05, z + long * 0.16),
					out * far * 1.14 + swirl * 0.5 + Vector3(0, 0.05, z + long * 0.46), out * far * 1.0 + swirl * 0.8 + Vector3(0, 0.1, z + long * 0.76),
					out * far * 1.26 + swirl * 0.4 + Vector3(0, 0.16, z + long * 1.0), out * far * 1.62 - swirl * 0.1 + Vector3(0, 0.2, z + long * 0.96), out * far * 1.66 - swirl * 0.3 + Vector3(0, 0.2, z + long * 0.8)],
					(out + Vector3(0, 0, -0.4)).normalized(), float(row[4]), 0.09, float(row[5]), 0.2, 9 if fine else 5)
	k.phase = 0.0


## One leg: a strong thigh under three shields, a short shin, a broad paw with four claws.
static func _leg(k: Sculpt.Clay, s: float, side: float, fore: bool, fine: bool) -> void:
	var from := k.v.size()
	var g := girth(s)
	k.phase = (0.0 if fore else 2.2) + (0.0 if side > 0.0 else 2.6)
	var hip := Vector3(side * g * 0.68, -g * 0.3, s)
	var knee := hip + (Vector3(side * 0.74, -0.5, 0.7) if fore else Vector3(side * 0.74, -0.5, -0.55))
	var wrist := knee + (Vector3(side * 0.2, -0.72, -0.7) if fore else Vector3(side * 0.16, -0.7, 0.75))
	var paw := wrist + Vector3(side * 0.06, -0.2, -0.32)
	k.part = PAINT
	k.opacity = 1.0
	k.tube([hip - Vector3(side * 0.4, 0, 0), hip.lerp(knee, 0.1), hip.lerp(knee, 0.5) + Vector3(0, 0.1, 0), knee, knee.lerp(wrist, 0.5), wrist, paw], [0.2, 0.6, 0.6, 0.42, 0.36, 0.28, 0.3], 10 if fine else 7, 0.75)
	k.ball(paw, Vector3(0.42, 0.26, 0.42), 0.95, 8, 5)
	for i in 4:
		var turn := [-0.7, 0.0, 0.7, PI][i] as float
		var ahead := Vector3(sin(turn) + side * 0.12, -0.1, -cos(turn)).normalized()
		var tip := paw + ahead * (0.66 if i < 3 else 0.46)
		k.part = PAINT
		k.tube([paw, paw.lerp(tip, 0.6) + Vector3(0, 0.12, 0), tip], [0.2, 0.18, 0.13], 6, 0.95)
		k.part = GOLD
		k.tube([tip - ahead * 0.06, tip + ahead * 0.24 + Vector3(0, -0.04, 0), tip + ahead * 0.42 + Vector3(0, -0.24, 0)], [0.14, 0.1, 0.0], 6, 0.9)
	k.part = PLATE
	for i in 3:
		var u := float(i)
		var out := Vector3(side * 0.35, 0.9 - 0.1 * u, (0.12 if fore else -0.12) * u).normalized()
		var along := (knee - hip).normalized()
		along = (along - out * along.dot(out)).normalized()
		_kite(k, hip.lerp(knee, 0.02 + 0.36 * u) + out * (0.6 - 0.06 * u), along, out, 0.92 - 0.12 * u, 0.86, 0.14, 0.6 + 0.1 * u)
	k.part = LOCK
	for i in 2:
		var u := float(i)
		k.blade([knee + Vector3(0, 0.1 - 0.2 * u, 0.1), knee + Vector3(side * (0.45 + 0.1 * u), 0.3 - 0.34 * u, 0.6), knee + Vector3(side * (0.4 + 0.2 * u), 0.75 - 0.5 * u, 1.15)], Vector3(side, 0.35, 0), 0.26, 0.07, 0.8 - 0.2 * u, 0.08, 4)
	for i in range(from, k.v.size()):
		k.move[i * 4 + 2] = 0.16 * clampf((k.v[i] - hip).length() / 1.8, 0.0, 1.0) * (1.0 if fore else -1.0)
	k.phase = 0.0


## The tail: a fan of broad locks round a gold-rimmed kite shield.
static func _tail(k: Sculpt.Clay, fine: bool) -> void:
	k.part = LOCK
	k.opacity = 1.0
	var count := 14 if fine else 9
	for i in count:
		var ring := i % 2
		var a := TAU * float(i) / float(count)
		var out := Vector3(cos(a), sin(a) * 0.75, 0.0)
		var long: float = [6.4, 4.4][ring] * k.dice.randf_range(0.9, 1.08)
		var wide: float = [0.85, 1.35][ring] * k.dice.randf_range(0.9, 1.1)
		var z := BODY_END - 0.6 * float(ring)
		k.phase = k.dice.randf() * 2.0
		k.blade([out * 0.14 + Vector3(0, 0, z - 0.6), out * wide * 0.7 + Vector3(0, 0, z + long * 0.2), out * wide + Vector3(0, 0, z + long * 0.5),
				out * wide * 0.75 + Vector3(0, 0.1, z + long * 0.8), out * wide * 1.3 + Vector3(0, 0.2, z + long)],
				(out + Vector3(0, 0, -0.2)).normalized(), 0.5, 0.09, [0.2, 0.6][ring], 0.3, 7 if fine else 4)
	k.phase = 0.0


static func shadow_mesh() -> ArrayMesh:
	if _meshes.has("shadow"):
		return _meshes.shadow
	var k: Sculpt.Clay = Sculpt.Clay.new()
	var steps := 62
	for i in steps + 1:
		var f := float(i) / steps
		var s := lerpf(0.0, LENGTH, f)
		var w := 2.1 if s > 1.0 and s < 6.5 else girth(clampf(s, SKULL, BODY_END)) * 1.75 + (0.7 if s > BODY_END else 0.0)
		for x: float in [-1.0, 1.0]:
			k.pt(Vector3(x * w, 0, s), Vector3.UP, 1.0, Vector2(x * 0.5 + 0.5, f))
		if i > 0:
			var b := i * 2
			k.solid.append_array([b - 2, b - 1, b + 1, b - 2, b + 1, b])
	_meshes["shadow"] = k.mesh()
	return _meshes.shadow


# ---------------------------------------------------------------------------
# Its shields and its dome
# ---------------------------------------------------------------------------

## A scale by itself: 1 m tall, its point down at -0.5 m, its face towards +Z.
static func shield_mesh() -> ArrayMesh:
	if not _meshes.has("shield"):
		var k: Sculpt.Clay = Sculpt.Clay.new()
		_kite(k, Vector3(0, 0.42, 0), Vector3.DOWN, Vector3.BACK, 0.78, 0.92, 0.16, 0.6)
		_strip(k)
		_meshes["shield"] = k.mesh()
	return _meshes.shield


## The shield the Defender plants (2.6 m, its point at the origin's foot), with the marks
## of the four guardians round its boss.
static func great_shield() -> ArrayMesh:
	if not _meshes.has("great"):
		var k: Sculpt.Clay = Sculpt.Clay.new()
		_kite(k, Vector3(0, 2.42, 0), Vector3.DOWN, Vector3.BACK, 1.9, 2.5, 0.34, 0.6)
		var marks := k.v.size()
		for i in 4:
			var a := PI * 0.25 + PI * 0.5 * float(i)
			var at := Vector3(sin(a) * 0.4, 1.5 + cos(a) * 0.46, 0.27)
			var hub := k.pt(at + Vector3(0, 0, 0.09), Vector3.BACK, float(i + 1) / 5.0, Vector2.ONE)
			for j in 4:
				var b := TAU * float(j) / 4.0
				k.pt(at + Vector3(sin(b) * 0.13, cos(b) * 0.2, 0.0), Vector3.BACK, float(i + 1) / 5.0, Vector2.ZERO)
			for j in 4:
				k.tri(hub, hub + 1 + j, hub + 1 + (j + 1) % 4)
		_strip(k)
		for i in range(marks, k.v.size()):
			k.c[i].g = 1.0
		_meshes["great"] = k.mesh()
	return _meshes.great


## (The shield's shader knows no parts.)
static func _strip(k: Sculpt.Clay) -> void:
	for i in k.c.size():
		k.c[i].g = 0.0


## The dome: rows of six-sided plates on the upper half of a unit ball.
static func dome_mesh() -> ArrayMesh:
	if not _meshes.has("dome"):
		var k: Sculpt.Clay = Sculpt.Clay.new()
		k.dice.seed = 5
		var rows := 7
		for row in rows:
			var up := deg_to_rad(6.0 + 84.0 * float(row) / float(rows - 1))
			var count := maxi(1, int(round(cos(up) * 22.0)))
			for i in count:
				var a := TAU * (float(i) + 0.5 * float(row % 2)) / float(count)
				var c := Vector3(sin(a) * cos(up), sin(up), cos(a) * cos(up))
				var side := Vector3.UP.cross(c).normalized() if count > 1 else Vector3.RIGHT
				var top := c.cross(side).normalized()
				var from := k.v.size()
				var seed := k.dice.randf()
				var hub := k.pt(c * 1.012, c, 1.0, Vector2.ONE)
				for j in 6:
					var b := TAU * float(j) / 6.0
					var p := (c + (side * sin(b) + top * cos(b)) * 0.158).normalized()
					k.pt(p, c, 1.0, Vector2.ZERO)
				for j in 6:
					k.tri(hub, hub + 1 + j, hub + 1 + (j + 1) % 6)
				for v in range(from, k.v.size()):
					k.move[v * 4] = c.x
					k.move[v * 4 + 1] = c.y
					k.move[v * 4 + 2] = c.z
					k.move[v * 4 + 3] = seed
		_meshes["dome"] = k.mesh()
	return _meshes.dome


static func shield_material(params := {}) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = SHIELD
	for key in params:
		mat.set_shader_parameter(key, params[key])
	return mat
