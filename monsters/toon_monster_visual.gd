class_name ToonMonsterVisual
extends MonsterVisual
## A cartoon monster sculpted for this game (tools/monster_sculpt, baked into
## assets/models/monsters/toon/<look>.res): one skinned mesh, one draw and its ink outline,
## moved by code. The look's rig picks the gait (hop, biped, quad, fly, float, slither);
## every bone the animator knows by name (legs, arms, wings, tail, ears, jaw, eyes, sway_*,
## spin_*) joins in when the body has it.

const LOOK_DIR := "res://assets/models/monsters/toon/"
const FAR_SQ := 1100.0

static var _known: Dictionary = {}
static var _looks: Dictionary = {}
static var _mats: Dictionary = {}

## Off only in tests that measure the older bodies (still the fallback without a baked look).
static var enabled := true

var look := ""
var rig := "biped"
var strike := "smash"
var fit := 1.0
var skeleton: Skeleton3D
var body: MeshInstance3D

var _bone := {}
var _sways: Array = []
var _spins: Array = []
var _snake: Array = []
var _clock := 0.0
var _breath := 0.0
var _move := 0.0
var _move_goal := 0.0
var _act := 0
var _act_t := 0.0
var _act_impact := 0.14
var _hurt := 0.0
var _blink := 2.0
var _dying := false
var _far := false
var _far_check := 0.0
var _skip := 0


## The baked look of a monster template, "" when it has none.
static func look_of(template: Dictionary) -> String:
	if not enabled:
		return ""
	var id := String(template.get("toon", ""))
	if id == "":
		return ""
	if not _known.has(id):
		_known[id] = ResourceLoader.exists(LOOK_DIR + id + ".res")
	return id if _known[id] else ""


## The look's mesh, kept until the field is left (release_cache).
static func _look(id: String) -> ArrayMesh:
	if not _looks.has(id):
		_looks[id] = load(LOOK_DIR + id + ".res") as ArrayMesh
	return _looks[id]


static func release_cache() -> void:
	_looks.clear()
	_mats.clear()


static func make(parent: Node, template: Dictionary) -> ToonMonsterVisual:
	var v := ToonMonsterVisual.new()
	parent.add_child(v)
	# The body carries its own crown, wings and marks: no dressing is hung on it.
	v.set_meta("star_art_attached", true)
	v.build(look_of(template), float(template.height), float(template.get("hover", 0.0)), template.get("toon_tint", Color.WHITE), String(template.get("attack", "melee")) == "ranged")
	return v


func build(id: String, target_height: float, hover := 0.0, tint := Color.WHITE, ranged := false) -> void:
	look = id
	var mesh := _look(id)
	if mesh == null:
		push_error("ToonMonsterVisual: missing %s" % id)
		return
	if is_instance_valid(model):
		model.free()
	_bone.clear()
	_sways.clear()
	_spins.clear()
	_snake.clear()
	_flash_meshes.clear()
	var info: Dictionary = mesh.get_meta("toon")
	rig = info.rig
	strike = info.strike
	if strike == "":
		strike = "cast" if ranged else {"biped": "smash", "quad": "bite", "hop": "slam", "fly": "bite", "slither": "bite"}.get(rig, "cast")
	var tall := maxf(float(info.high) - float(info.low), 0.01)
	fit = target_height / tall
	model = Node3D.new()
	model.name = "ToonBody"
	model.scale = Vector3.ONE * fit
	add_child(model)
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton"
	model.add_child(skeleton)
	var names: PackedStringArray = info.bones
	for i in names.size():
		skeleton.add_bone(names[i])
		if int(info.parents[i]) >= 0:
			skeleton.set_bone_parent(i, int(info.parents[i]))
		skeleton.set_bone_rest(i, Transform3D(Basis(), info.rests[i]))
		skeleton.set_bone_pose_position(i, info.rests[i])
		_bone[names[i]] = i
		if names[i].begins_with("sway") or names[i].begins_with("ear") or names[i].begins_with("tail"):
			_sways.append([i, names[i].begins_with("tail"), float(names[i].hash() % 100) * 0.063, _sways.size()])
		elif names[i].begins_with("spin"):
			_spins.append(i)
		elif names[i].begins_with("seg"):
			_snake.append(i)
	body = MeshInstance3D.new()
	body.name = "Body"
	body.mesh = mesh
	if not mesh.has_meta("skin"):
		mesh.set_meta("skin", skeleton.create_skin_from_rest_transforms())
	body.skin = mesh.get_meta("skin")
	var width := 0.009 / maxf(fit, 0.001) if GameSettings.quality > 0 and outline else 0.0
	body.material_override = _material(info, tint, width)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if GameSettings.world_shadows() else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.extra_cull_margin = tall * 0.35
	skeleton.add_child(body)
	body.skeleton = NodePath("..")
	_rest_scale = model.scale
	_ground_offset = -float(info.low) * fit
	_hover = hover
	height = target_height + hover
	_breath = float(absi(get_instance_id()) % 997) * 0.37
	_clock = _breath * 0.13
	_blink = 1.0 + fmod(_breath, 3.0)
	current = "idle"
	_pose()
	set_process(true)


static func _material(info: Dictionary, tint: Color, width: float) -> ShaderMaterial:
	var key := "%s|%.2f|%s|%.4f" % [info.rim, info.rim_amount, tint, width]
	if not _mats.has(key):
		if _mats.size() > 160:
			_mats.clear()
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/toon_monster.gdshader")
		mat.set_shader_parameter("rim_color", info.rim)
		mat.set_shader_parameter("rim_amount", info.rim_amount)
		mat.set_shader_parameter("tint", tint)
		if width > 0.0:
			mat.next_pass = StorybookFinish.outline(width)
		_mats[key] = mat
	return _mats[key]


func _process(delta: float) -> void:
	if model == null or _bone.is_empty() or has_meta("freeze_expression"):
		return
	_move = move_toward(_move, _move_goal, delta * 4.0)
	_clock += delta * (0.25 + 1.35 * clampf(_move, 0.0, 1.0) + 0.75 * clampf(_move - 1.0, 0.0, 1.0))
	_breath += delta
	_hurt = move_toward(_hurt, 0.0, delta * 3.6)
	_blink -= delta
	if _blink < -0.13:
		_blink = randf_range(2.2, 5.5)
	if _act != 0:
		_act_t += delta
		if _act == 1 and _act_t > _act_impact + 0.45:
			_act = 0
	_far_check -= delta
	if _far_check <= 0.0:
		_far_check = 0.5
		var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
		_far = cam != null and cam.global_position.distance_squared_to(global_position) > FAR_SQ
	_skip = (_skip + 1) % 3
	if _far and _skip != 0 and _act == 0:
		return
	_pose()


## [wind-up, blow], each 0..1: the body draws back, strikes on the hit, then eases home.
func _swing() -> Vector2:
	if _act == 2:
		return Vector2(smoothstep(0.0, 1.0, _act_t / maxf(_act_impact, 0.1)), 0.0)
	if _act != 1:
		return Vector2.ZERO
	var lead := minf(0.13, _act_impact * 0.6)
	if _act_t < _act_impact - lead:
		return Vector2(smoothstep(0.0, 1.0, _act_t / maxf(_act_impact - lead, 0.04)), 0.0)
	if _act_t < _act_impact + 0.03:
		var s := clampf((_act_t - (_act_impact - lead)) / (lead + 0.03), 0.0, 1.0)
		return Vector2(1.0 - s, s)
	return Vector2(0.0, 1.0 - smoothstep(0.0, 1.0, (_act_t - _act_impact - 0.03) / 0.42))


func _turn(joint: String, euler: Vector3) -> void:
	var b: int = _bone.get(joint, -1)
	if b >= 0:
		skeleton.set_bone_pose_rotation(b, Quaternion.from_euler(euler))


## Both sides at once: `side` turns the left one and, mirrored in y and z, the right one.
func _pair(joint: String, left: Vector3, right: Vector3) -> void:
	_turn(joint + "_l", left)
	_turn(joint + "_r", Vector3(right.x, -right.y, -right.z))


func _pose() -> void:
	if _dying:
		return
	var walk := clampf(_move, 0.0, 1.0)
	var run := clampf(_move - 1.0, 0.0, 1.0)
	var rest := 1.0 - walk
	var ph := TAU * _clock
	var s := sin(ph)
	var slow := sin(_breath * 1.7)
	var sw := _swing()
	var up := sw.x
	var hit := sw.y
	var h := _hurt * _hurt
	var tall := height / fit
	var lift := 0.0
	var ahead := 0.0
	var lean := 0.0
	var roll := 0.0
	var squash := 1.0 + slow * 0.016 - h * 0.16
	var head := Vector3(0.03 * slow - 0.25 * h, sin(_breath * 0.5) * 0.22 * rest * (1.0 - up), sin(_breath * 0.37) * 0.05 * rest)
	var chest := Vector3(slow * 0.02 - 0.2 * h, 0, 0)
	var arm_l := Vector3(0, 0, 0.05 + slow * 0.03)
	var arm_r := arm_l
	match rig:
		"hop":
			# One hop a beat: gather, fly, land.
			var beat := fposmod(_clock * 1.15, 1.0)
			var air := sin(PI * clampf((beat - 0.18) / 0.64, 0.0, 1.0))
			var land := 1.0 - smoothstep(0.0, 0.16, minf(beat, 1.0 - beat))
			lift = air * tall * (0.22 + 0.08 * run) * walk
			squash += (air * 0.1 - land * 0.16) * walk + slow * 0.022 * rest
			lean = (0.12 * cos(PI * beat)) * walk
			_pair("leg", Vector3(-0.5 * air * walk, 0, 0), Vector3(-0.5 * air * walk, 0, 0))
			arm_l.z += 0.7 * air * walk
			arm_r = arm_l
		"quad":
			var stride := (0.5 + 0.25 * run) * walk
			_pair("leg_f", Vector3(s * stride, 0, 0), Vector3(-s * stride, 0, 0))
			_pair("leg_b", Vector3(-s * stride, 0, 0), Vector3(s * stride, 0, 0))
			head.x += sin(ph * 2.0) * 0.05 * walk
			lift = absf(cos(ph)) * 0.03 * tall * walk
			lean = 0.04 * run * sin(ph)
		"fly":
			lift = sin(_breath * 2.1) * 0.035 * tall
			lean = 0.12 * walk + 0.12 * run
			roll = sin(_breath * 1.1) * 0.05
			_pair("leg", Vector3(0.25 * walk + slow * 0.08, 0, 0), Vector3(0.25 * walk - slow * 0.08, 0, 0))
		"float":
			lift = sin(_breath * 1.6) * 0.04 * tall
			lean = 0.14 * walk + 0.08 * run
			roll = sin(_breath * 0.9) * 0.04
			arm_l.x = slow * 0.1 - 0.2 * walk
			arm_r.x = -slow * 0.1 - 0.2 * walk
		"slither":
			lean = 0.03 * walk
		_:
			var stride := (0.55 + 0.2 * run) * walk
			_pair("leg", Vector3(-s * stride, 0, 0), Vector3(s * stride, 0, 0))
			arm_l.x = s * stride * 0.8
			arm_r.x = -s * stride * 0.8
			chest.y = s * 0.1 * walk
			chest.x += 0.06 * walk + 0.08 * run
			lift = absf(cos(ph)) * 0.022 * tall * walk
			roll = s * 0.045 * walk
	for i in _snake.size():
		skeleton.set_bone_pose_rotation(_snake[i], Quaternion.from_euler(Vector3(0, sin(ph * 0.8 + _breath * 0.9 * rest - float(i) * 0.9) * (0.16 + 0.12 * walk), 0)))
	# The blow.
	match strike:
		"cast":
			arm_l += Vector3(-1.5 * up - 1.2 * hit, 0, 0.35 * up)
			arm_r += Vector3(-1.5 * up - 1.2 * hit, 0, 0.35 * up)
			chest.x += -0.2 * up + 0.3 * hit
			head.x += -0.25 * up + (0.0 if rig == "fly" else 0.12) * hit
			lift += 0.06 * tall * up
		"bite":
			head.x += -0.4 * up + 0.16 * hit
			lean += -0.18 * up + 0.2 * hit
			ahead = (0.26 * hit - 0.06 * up) * tall
			# A standing biter hops in, so its front feet clear the ground as it leans.
			if rig != "fly" and rig != "float":
				lift += 0.06 * tall * hit
		"slam":
			lift += 0.4 * tall * up
			squash += 0.14 * up - 0.26 * hit
			ahead = 0.18 * tall * hit
			arm_l.z += 1.6 * up
			arm_r.z += 1.6 * up
		"spin":
			arm_l.z += 1.3 * (up + hit)
			arm_r.z += 1.3 * (up + hit)
			ahead = 0.1 * tall * hit
		"punch":
			arm_r += Vector3(0.6 * up - 1.7 * hit, 0, 0.2 * up)
			arm_l += Vector3(-0.7 * up, 0, 0.1 * up)
			chest.y += -0.5 * up + 0.6 * hit
			ahead = 0.14 * tall * hit
		_:
			arm_r += Vector3(-2.5 * up - 0.9 * hit, 0, 0.25 * up)
			arm_l += Vector3(-0.4 * up + 0.3 * hit, 0, 0.3 * up)
			chest += Vector3(-0.2 * up + 0.4 * hit, -0.4 * up + 0.45 * hit, 0)
			head.x += 0.1 * up - 0.12 * hit
			ahead = 0.1 * tall * hit
	if rig == "quad":
		var fore := Vector3(-0.55 * up + 0.3 * hit, 0, 0)
		if up + hit > 0.01:
			_pair("leg_f", fore, fore)
	_turn("chest", chest)
	_turn("head", head)
	# (A biter already dives with its whole body: the neck stays, so the face is seen.)
	_turn("neck", Vector3(-0.2 * up + (0.0 if strike == "bite" else 0.3) * hit + slow * 0.03, 0, 0))
	_turn("jaw", Vector3(0.04 + slow * 0.03 + 0.55 * up - 0.2 * hit + 0.35 * h, 0, 0))
	_pair("arm", arm_l, arm_r)
	_pair("hand", Vector3(-0.15 * up, 0, 0), Vector3(-0.35 * up + 0.3 * hit, 0, 0))
	if _bone.has("wing_l"):
		var beat := _breath * (9.0 if rig == "fly" else 2.2) + _clock * 3.0 * walk
		var wide := 0.42 if rig == "fly" else 0.12
		var flap := sin(beat) * wide + 0.45 * up - 0.5 * hit
		var tip := sin(beat - 0.9) * wide * 0.8 + 0.3 * up - 0.3 * hit
		_pair("wing", Vector3(0, 0, flap), Vector3(0, 0, flap))
		_pair("wing2", Vector3(0, 0, tip), Vector3(0, 0, tip))
	if _bone.has("buzz_l"):
		var hum := sin(_breath * 46.0) * 0.55
		_pair("buzz", Vector3(0, 0, hum), Vector3(0, 0, hum))
	for w: Array in _sways:
		var t := _breath * (3.2 if w[1] else 2.3) + float(w[2]) - float(w[3]) * 0.35 * float(w[1])
		var k := 0.16 + 0.14 * walk if w[1] else 0.07 + 0.08 * walk
		skeleton.set_bone_pose_rotation(w[0], Quaternion.from_euler(Vector3(cos(t * 0.8) * k * 0.4 - 0.25 * h - 0.15 * up, sin(t) * k if w[1] else 0.0, 0.0 if w[1] else sin(t) * k)))
	for i in _spins.size():
		skeleton.set_bone_pose_rotation(_spins[i], Quaternion(Vector3.UP, _breath * (1.1 + 2.5 * up) * (1.0 if i % 2 == 0 else -0.8)))
	var open := 1.0
	if _blink < 0.0:
		open = 0.08 + 0.92 * absf(_blink / 0.13 + 0.5) * 2.0
	open = minf(open, 1.0 - 0.75 * h)
	for joint in ["eyes", "eyes2"]:
		if _bone.has(joint):
			skeleton.set_bone_pose_scale(_bone[joint], Vector3(1.0, clampf(open, 0.08, 1.0), 1.0))
	var whirl := 0.0
	if strike == "spin" and _act == 1:
		whirl = TAU * smoothstep(0.0, 1.0, (_act_t - (_act_impact - 0.22)) / 0.4)
	model.rotation = Vector3(lean - 0.12 * h, whirl, roll)
	model.scale = _rest_scale * Vector3(1.0 / sqrt(squash), squash, 1.0 / sqrt(squash))
	model.position = Vector3(0, _ground_offset * squash + _hover + lift * fit, ahead * fit)


func play(key: String, _speed := 1.0) -> void:
	if Time.get_ticks_msec() < busy_until or current == key:
		return
	current = key
	_move_goal = {"walk": 1.0, "run": 2.0}.get(key, 0.0)


func action(key: String, lock_ms := 450, _speed := 1.0) -> void:
	if model == null or _dying:
		return
	if key == "hurt":
		_hurt = 1.0
		busy_until = maxi(busy_until, Time.get_ticks_msec() + lock_ms)
		if _act == 0:
			current = key
		return
	if key == "die":
		hold(key)
		return
	busy_until = Time.get_ticks_msec() + lock_ms
	current = key
	_move_goal = 0.0
	_act = 1
	_act_t = 0.0
	_act_impact = float(lock_ms) / 1000.0 - 0.4 if lock_ms > 600 else 0.14


func hold(key: String) -> void:
	busy_until = Time.get_ticks_msec() + 3_600_000
	current = key
	if key != "die" or model == null or _dying:
		return
	_act = 0
	_hurt = 1.0
	_pose()
	_dying = true
	if _bone.has("eyes"):
		skeleton.set_bone_pose_scale(_bone["eyes"], Vector3(1.0, 0.1, 1.0))
	var t := create_tween()
	if rig in ["hop", "float", "fly"]:
		t.tween_property(model, "scale", _rest_scale * Vector3(1.35, 0.35, 1.35), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(model, "position:y", _ground_offset * 0.35, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	elif rig == "quad":
		t.tween_property(model, "rotation:z", 1.45, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(model, "position:y", 0.15 * height, 0.45)
	else:
		t.tween_property(model, "rotation:x", -1.4, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(model, "position:y", 0.12 * height, 0.5)
	t.tween_interval(0.12)
	t.tween_property(model, "scale", _rest_scale * 0.02, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)


func cast_body(pose: String) -> Dictionary:
	var p := super.cast_body(pose)
	return {"lean": float(p.lean) * 0.4, "lift": float(p.lift) * 0.6, "sx": 1.03, "sy": 1.05}


func _cast_clip_windup(secs: float, hold_secs: float, clip: String) -> void:
	if model == null or _dying:
		return
	busy_until = Time.get_ticks_msec() + int((secs + hold_secs + 1.0) * 1000.0)
	_cast_clip = clip
	current = clip
	_move_goal = 0.0
	_act = 2
	_act_t = 0.0
	_act_impact = maxf(secs, 0.1)


func _cast_clip_release(secs: float) -> void:
	if model == null or _cast_clip == "":
		_cast_clip = ""
		return
	busy_until = Time.get_ticks_msec() + int((secs + 0.3) * 1000.0)
	_act = 1
	_act_impact = 0.14
	_act_t = 0.0
	_cast_clip = ""


func cast_cancel() -> void:
	var was := _cast_clip != ""
	super.cast_cancel()
	if was and not _dying:
		_act = 0
		busy_until = 0
