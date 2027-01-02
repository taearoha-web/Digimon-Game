extends Node3D
## The eight crescent blades of ระบำเสี้ยวจันทร์ (chatur_moon_goddess.gd). A kit, never a skill's
## own script (its name starts with "_"). Cosmetic only.
##
## A full moon behind the caster's back parts into eight blades as tall as she is; they turn
## round her in two leaning rings and close to one circle; the circle rises over her head and
## clicks shut as the rim of a great moon of night and silver, the ground darkens, and the moon
## drops flat on it, cracks in eight and sends the blades out eight ways. Where a blade is at a
## moment is written once, in shaders/crescent_dance.gdshaderinc: the meshes are built once and
## kept, and a whole dance costs a few uniforms a frame. Draws: the steel, the ribbons of light,
## the shadows on the ground, the cuts on the foes; at both ends the moon, at the last the
## struck ground and the splinters.
##
##   var dance := Dance.call_up(field, caster, 1.5, true)   # the wind-up, 1.5 s before the release
##   Dance.of(caster)                                       # the one she has called up, or null
##   dance.play(clock)                                      # from the release on, by the skill's clock
##   dance.cut(foes, last)                                  # the blades go through these foes
##   dance.leave()                                          # the cast is over early

const BLADE := preload("res://shaders/crescent_blade.gdshader")
const RIBBON := preload("res://shaders/crescent_ribbon.gdshader")
const SHADOW := preload("res://shaders/crescent_shadow.gdshader")
const MOON := preload("res://shaders/crescent_moon.gdshader")
const SEAL := preload("res://shaders/crescent_seal.gdshader")
const SHARD := preload("res://shaders/crescent_shard.gdshader")
const CUT := preload("res://shaders/crescent_cut.gdshader")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")

const BLADES := 8
## The acts, in seconds after the release: the rings close to one circle, it stands whole, it
## rises, the last blade clicks home as the great moon's rim, the moon falls, it strikes the
## ground (with the last blow: ChaturSkillData.BEATS), the last splinter is gone.
const CLOSE := 5.72
const CIRCLE := 6.14
const RISE := 6.3
const LOCK := 7.0
const FALL := 7.34
const HIT := 7.6
const GONE := 9.2
## The great moon's radius, at most and at least (GREAT_OF of the height the picture has over
## her), and how high it may hang.
const GREAT := 4.2
const GREAT_LOW := 2.6
const GREAT_OF := 0.52
const HEAD_UP := 5.6
const META := &"crescent_dance"
## Cut marks alive at once (one MultiMesh).
const MARKS := 24
const MARK_LIFE := 0.55
## The caster's own sounds: each blade's ring of steel as it leaves the moon (higher and higher),
## the circle, its rise, the blades clicking home, the great moon, its fall, the blow.
## [clock, id, dB, pitch]
const SOUNDS := [
	[-0.36, &"blade_swish", -11.0, 0.9], [-0.285, &"blade_swish", -11.0, 0.97], [-0.21, &"blade_swish", -11.0, 1.04], [-0.135, &"blade_swish", -11.0, 1.12],
	[-0.06, &"blade_swish", -11.0, 1.2], [0.015, &"blade_swish", -11.0, 1.28], [0.09, &"blade_swish", -11.0, 1.36], [0.165, &"blade_swish", -10.0, 1.46],
	[0.3, &"moon_orbit", -8.0, 1.0], [5.72, &"moon_chime", -8.0, 0.85], [6.3, &"moon_flip", -7.0, 0.8],
	[6.77, &"blade_swish", -11.0, 1.1], [6.85, &"blade_swish", -10.0, 1.25], [6.92, &"blade_swish", -9.0, 1.4], [7.0, &"moon_chime", -3.0, 0.7],
	[7.34, &"moon_throw", -4.0, 0.75], [7.6, &"shield_quake", -2.0, 0.8], [7.62, &"drum_boom", -4.0, 0.7],
]

static var _meshes := {}

var who: Node3D
var clock := 0.0
var rich := true
## 0..1: every cut that lands makes the blades burn brighter.
var heat := 0.0
var _heat_to := 0.0
var _lead := 1.5
var _alone := true
var _leaving := -1.0
var _generation := -1
var _visual: WeakRef
var _mats: Array[ShaderMaterial] = []
var _moon: MeshInstance3D
var _seal: MeshInstance3D
var _shards: MeshInstance3D
var _marks: MultiMeshInstance3D
var _next_mark := 0
var _marked_at := -9.0
var _sounded := 0
var _head_up := HEAD_UP
var _great := GREAT
var _landed := false


static func warm(slicer: SceneTree = null) -> void:
	for kind in ["blades", "ribbons", "shadows", "shards", "card"]:
		mesh(kind)
		await FrameSlicer.pace(slicer)


## The dance of [param caster], from its wind-up of [param lead] seconds on. [param rich]: with
## every ribbon, its shadows and all its splinters.
static func call_up(parent: Node3D, caster: Node3D, lead: float, rich_ := true) -> Node3D:
	if not is_instance_valid(parent) or not parent.is_inside_tree() or not is_instance_valid(caster) or not VfxBudget.can_decorate(3):
		return null
	var old := of(caster)
	if old != null:
		old.leave()
	var dance: Node3D = new()
	dance.name = "CrescentDance"
	parent.add_child(dance)
	dance._build(caster, maxf(lead, 0.05), rich_ and not K.lean())
	caster.set_meta(META, weakref(dance))
	return dance


static func of(caster: Variant) -> Node3D:
	if caster == null or not is_instance_valid(caster) or not (caster as Node).has_meta(META):
		return null
	var ref: Variant = (caster as Node).get_meta(META)
	var dance: Node3D = (ref as WeakRef).get_ref() if ref is WeakRef else null
	return dance if is_instance_valid(dance) and not dance.is_queued_for_deletion() and dance._leaving < 0.0 else null


func _build(caster: Node3D, lead: float, rich_: bool) -> void:
	who = caster
	rich = rich_
	_lead = lead
	clock = -lead
	var visual := StarSkillArt._visual(caster)
	if visual:
		_visual = weakref(visual)
		_generation = visual.skill_generation
	if rich:
		_put(mesh("shadows"), SHADOW, -2, "Shadows")
	_moon = _put(mesh("card"), MOON, -1, "Moon")
	_put(mesh("ribbons" if rich else "ribbons_lean"), RIBBON, 0, "Ribbons")
	_put(mesh("blades" if rich else "blades_lean"), BLADE, 1, "Blades")
	process_priority = 10
	_follow()
	_paint()


func _put(shape: Mesh, shader: Shader, order: int, label: String) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = order
	mat.set_shader_parameter("lead", _lead)
	mat.set_shader_parameter("beat", Vector4(CLOSE, CIRCLE, RISE, LOCK))
	mat.set_shader_parameter("fall", Vector2(FALL, HIT))
	mat.set_shader_parameter("cuts", PackedFloat32Array(ChaturSkillData.beats(&"lunar").slice(0, 5).map(func(b): return float(b[0]))))
	mat.set_shader_parameter("reach", ChaturSkillData.REACH)
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = shape
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Its shape is only known to the shader: a box round the whole dance.
	node.custom_aabb = AABB(Vector3(-14, -1, -14), Vector3(28, 12, 28))
	add_child(node)
	VfxBudget.track_decoration(node)
	_mats.append(mat)
	return node


## By the skill's own clock from here on (called every frame).
func play(at: float) -> void:
	_alone = false
	clock = at


## The blades go through [param foes] now: a cut and a spark on each, and they burn brighter.
func cut(foes: Array[Node3D], last := false) -> void:
	if foes.is_empty() or not is_inside_tree():
		return
	_heat_to = minf(1.0, _heat_to + 0.1 + 0.03 * foes.size())
	Kit.sound(Kit.own(who), global_position, &"blade_swish", -7.0)
	if _marks == null:
		_marks = _mark_field()
		if _marks == null:
			return
	var count := mini(foes.size(), 12 if rich else 6)
	var camera := get_viewport().get_camera_3d()
	for i in count:
		var foe := foes[i]
		var body := (foe as Mob).body_radius() if foe is Mob else 0.4
		var at := (foe as Mob).hit_point() if foe is Mob else foe.global_position + Vector3.UP * 1.1
		var off := at - global_position
		# The rings turn: the cut runs along the circle there, as the camera sees it.
		var way := Vector3(-off.z, 0.0, off.x).normalized() * (1.0 if i % 2 == 0 else -1.0)
		if last:
			way = Vector3(off.x, 0.0, off.z).normalized()
		var slant := 0.4
		if camera:
			slant = atan2(way.dot(camera.global_basis.y), way.dot(camera.global_basis.x))
		slant += 0.5 * sin(float(_next_mark) * 2.4)
		# A wave runs through the pack: at the last cut as the blades reach them.
		var wait := clampf(Vector2(off.x, off.z).length() / 60.0, 0.0, 0.2) if last else 0.018 * float(i)
		_marks.multimesh.set_instance_transform(_next_mark, Transform3D(Basis.IDENTITY, at))
		_marks.multimesh.set_instance_custom_data(_next_mark, Color(clock + wait, slant, 1.2 + minf(body, 3.0) * 0.7, 1.0 if last else 0.0))
		_next_mark = (_next_mark + 1) % MARKS
	_marks.custom_aabb = AABB(global_position - Vector3(16, 2, 16), Vector3(32, 14, 32))
	_marked_at = clock


func _mark_field() -> MultiMeshInstance3D:
	if not VfxBudget.can_decorate():
		return null
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = mesh("card")
	many.instance_count = MARKS
	for i in MARKS:
		many.set_instance_transform(i, Transform3D.IDENTITY)
		many.set_instance_custom_data(i, Color(-99.0, 0.0, 1.0, 0.0))
	var mat := ShaderMaterial.new()
	mat.shader = CUT
	mat.render_priority = 3
	var node := MultiMeshInstance3D.new()
	node.name = "Cuts"
	node.multimesh = many
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The marks stay where they fell; the dance goes on with its caster.
	node.top_level = true
	add_child(node)
	node.global_transform = Transform3D.IDENTITY
	VfxBudget.track_decoration(node)
	return node


## The cast ended early: the blades fade where they are.
func leave() -> void:
	if _leaving < 0.0:
		_leaving = 0.0
		_alone = true


func _process(delta: float) -> void:
	if _alone:
		clock += delta
		# A cast cancelled in its wind-up, or one whose skill never came to play it (a hitch
		# of the game may bring it late).
		if _leaving < 0.0 and (clock > 0.8 or _cancelled()):
			leave()
	if _leaving >= 0.0:
		_leaving += delta
	if clock >= GONE or _leaving > 0.3 or not is_instance_valid(who) or not who.is_inside_tree():
		queue_free()
		return
	_sound()
	heat = move_toward(heat, _heat_to if clock < HIT + 0.3 else 0.0, delta * 1.6)
	_follow()
	_paint()


func _sound() -> void:
	while _sounded < SOUNDS.size() and clock >= float(SOUNDS[_sounded][0]):
		var note: Array = SOUNDS[_sounded]
		_sounded += 1
		if _leaving < 0.0 and Kit.own(who) and clock < float(note[0]) + 0.5 and AudioManager.has_sound(note[1]):
			AudioManager.play_sfx(note[1], float(note[2]), 0.02, float(note[3]))


func _cancelled() -> bool:
	if is_instance_valid(who) and who.has_method("is_dead") and who.is_dead():
		return true
	if _visual == null or clock >= 0.0:
		return false
	var visual := _visual.get_ref() as HeroVisual
	return not is_instance_valid(visual) or visual.skill_generation != _generation


## Round her wherever she goes, till the moon has struck: that ground stays where it is.
func _follow() -> void:
	if _landed:
		return
	_landed = clock >= HIT
	if is_instance_valid(who) and who.is_inside_tree():
		global_transform = Transform3D(Basis.IDENTITY, who.global_position)


func _paint() -> void:
	var eye := Vector3(0.0, 0.73, 0.68)
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera:
		var to := camera.global_position - global_position
		var ground := Vector2(to.x, to.z)
		if ground.length() > 0.1:
			var up := clampf(atan2(to.y, ground.length()), 0.35, 1.0)
			ground = ground.normalized() * cos(up)
			eye = Vector3(ground.x, sin(up), ground.y)
	if clock < RISE:
		# As great as the picture has room for, whole in it, its lower edge clear of her head.
		var room := GodSkillArt.headroom(self, global_position)
		var lie := maxf(Vector2(eye.x, eye.z).length(), 0.3)
		_great = clampf(room * GREAT_OF, GREAT_LOW, GREAT)
		_head_up = clampf(room - _great * 1.05 / lie, _great * lie + 0.5, HEAD_UP)
	var fade := 1.0 if _leaving < 0.0 else clampf(1.0 - _leaving / 0.3, 0.0, 1.0)
	_moon.visible = clock < 0.6 or clock > LOCK - 0.3 and clock < HIT
	if clock > RISE and _seal == null and VfxBudget.can_decorate():
		_seal = _put(mesh("card"), SEAL, -3, "Seal")
	if clock > HIT - 0.1 and _shards == null and VfxBudget.can_decorate():
		_shards = _put(mesh("shards" if rich else "shards_lean"), SHARD, 2, "Shards")
	for mat in _mats:
		mat.set_shader_parameter("clock", clock)
		mat.set_shader_parameter("eye", eye)
		mat.set_shader_parameter("head_up", _head_up)
		mat.set_shader_parameter("great", _great)
		mat.set_shader_parameter("heat", heat)
		if fade < 1.0:
			mat.set_shader_parameter("fade", fade)
	if _marks:
		_marks.visible = clock < _marked_at + MARK_LIFE + 0.3
		(_marks.material_override as ShaderMaterial).set_shader_parameter("clock", clock)


# ---------------------------------------------------------------------------
# The meshes
# ---------------------------------------------------------------------------

static func mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"blades": _meshes[kind] = _blades(26)
			"blades_lean": _meshes[kind] = _blades(14)
			"ribbons": _meshes[kind] = _ribbons(18, 3)
			"ribbons_lean": _meshes[kind] = _ribbons(16, 2)
			"shadows": _meshes[kind] = _shadows()
			"shards": _meshes[kind] = _shard_cards(72)
			"shards_lean": _meshes[kind] = _shard_cards(30)
			"card": _meshes[kind] = _card()
	return _meshes[kind]


## A blade is a moon's crescent: the round edge on one circle, the inner edge on another set
## back, 2.4 m from horn to horn round the outside and 0.62 m across the belly.
const ROUND := 1.2
const INNER := 1.063
const SET_BACK := 0.483
const HORN := 118.0
const HORN_IN := 94.3
## The blade turns about its belly, not about the empty middle.
const MIDDLE := 0.42


## At [param l] (0..1, horn to horn): the round edge, the inner edge, and which way is out of
## the blade at each (at the horns: on past the tip).
static func _edges(l: float) -> Array:
	var a := deg_to_rad(lerpf(-HORN, HORN, l))
	var b := deg_to_rad(lerpf(-HORN_IN, HORN_IN, l))
	var out_ := Vector2(cos(a), sin(a))
	var in_ := -Vector2(cos(b), sin(b))
	var round_ := out_ * ROUND - Vector2(MIDDLE, 0)
	var inner := -in_ * INNER - Vector2(SET_BACK + MIDDLE, 0)
	if l <= 0.001 or l >= 0.999:
		var on := Vector2(-sin(a), cos(a)) * (1.0 if l > 0.5 else -1.0) * 1.6
		return [round_, round_, on, on]
	return [round_, inner, out_, in_]


## Eight times one blade: hard bevels either side of an engraved flat, on both faces, a line
## of ink round it and a hem of light past it, the wider one within the crescent.
static func _blades(steps: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Across: from, to, how thick there, which way that facet looks (to the round edge or in).
	var facets := [[0.0, 0.24, 0.0, 0.075, 1.0], [0.24, 0.76, 0.075, 0.065, 0.0], [0.76, 1.0, 0.065, 0.0, -1.0]]
	for b in BLADES:
		var id := float(b)
		# The light and the ink first: the steel is drawn over them.
		for pass_ in [2, 1]:
			for side in 2:
				for i in steps:
					var quad := []
					for corner in [[0, 0], [1, 0], [1, 1], [0, 1]]:
						var l := float(i + corner[0]) / float(steps)
						var e := _edges(l)
						var far: float = 0.036 if pass_ == 1 else 0.08 + [0.2, 0.5][side] * sin(l * PI)
						var at: Vector2 = (e[side] as Vector2) + (e[2 + side] as Vector2) * far * float(corner[1])
						quad.append([Vector3(at.x, at.y, 0.0), Vector2(1.0 - float(corner[1]), l)])
					for face in [1.0, -1.0]:
						_quad(st, quad, Vector3(0, 0, face), (side == 0) == (face < 0.0), Vector2(id, float(pass_ + (side if pass_ == 2 else 0))))
		for face in [1.0, -1.0]:
			for f in facets:
				for i in steps:
					var quad := []
					var normal := Vector3.ZERO
					for corner in [[0, 0], [1, 0], [1, 1], [0, 1]]:
						var l := float(i + corner[0]) / float(steps)
						var e := _edges(l)
						var across: float = f[corner[1]]
						var at: Vector2 = (e[0] as Vector2).lerp(e[1] as Vector2, across)
						quad.append([Vector3(at.x, at.y, float(f[2 + corner[1]]) * face * sin(l * PI)), Vector2(across, l)])
						var way: Vector2 = (e[2] if float(f[4]) > 0.0 else e[3]) as Vector2
						normal += Vector3(way.x, way.y, 0.0) * absf(float(f[4])) * 0.8 + Vector3(0, 0, face)
					_quad(st, quad, normal.normalized(), face > 0.0, Vector2(id, 0.0))
	st.index()
	return st.commit()


static func _quad(st: SurfaceTool, quad: Array, normal: Vector3, flipped: bool, uv2: Vector2) -> void:
	for i in ([0, 2, 1, 0, 3, 2] if flipped else [0, 1, 2, 0, 2, 3]):
		st.set_normal(normal)
		st.set_uv(quad[i][1])
		st.set_uv2(uv2)
		st.add_vertex(quad[i][0])


static func _ribbons(steps: int, strips: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in BLADES:
		for strip in strips:
			# (The lean dance keeps the silk and one hair of light.)
			var kind := 2.0 if strip == 0 else float(strip - 1)
			for i in steps:
				for corner in [[0, -1], [1, -1], [1, 1], [0, -1], [1, 1], [0, 1]]:
					st.set_uv2(Vector2(float(b), 0.0))
					st.add_vertex(Vector3(float(i + corner[0]) / float(steps), float(corner[1]), kind))
	st.index()
	return st.commit()


static func _shadows() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in BLADES:
		for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			st.set_uv(c * 0.5 + Vector2(0.5, 0.5))
			st.set_uv2(Vector2(float(b), 0.0))
			st.add_vertex(Vector3(c.x, 0.0, c.y))
	return st.commit()


static func _shard_cards(count: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in count:
		for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			st.set_uv(Vector2(c.x * 0.5 + 0.5, 0.5 - c.y * 0.5))
			st.set_uv2(Vector2(K.rand(float(i) + 0.37), float(i)))
			st.add_vertex(Vector3(c.x, c.y, 0.0))
	return st.commit()


static func _card() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		st.set_uv(Vector2(c.x * 0.5 + 0.5, 0.5 - c.y * 0.5))
		st.add_vertex(Vector3(c.x, c.y, 0.0))
	return st.commit()
