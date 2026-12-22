class_name UnderworldVisual
extends MonsterVisual

var kind := ""
var rig := "biped"

var fit := 1.0

var joints := {}
var skeleton: Skeleton3D

var body: MeshInstance3D
var _rest := {}
var _clock := 0.0
var _breath := 0.0
var _move := 0.0
var _move_goal := 0.0

var _act := 0
var _act_t := 0.0
var _act_impact := 0.12
var _act_whirl := false
var _hurt := 0.0
var _dying := false
var _skip := 0
var _far := false
var _far_check := 0.0
var _spin := 0.0

const REST := {
	"reaper": {"arm_r": Vector3(-0.55, 0, -0.12), "arm_l": Vector3(-0.3, 0, 0.14), "head": Vector3(0.12, 0, 0)},
	"preta": {"chest": Vector3(0.2, 0, 0), "head": Vector3(-0.1, 0, 0), "arm_l": Vector3(-0.18, 0, 0.1), "arm_r": Vector3(-0.18, 0, -0.1)},
	"warden": {"arm_r": Vector3(-0.45, 0, -0.14), "arm_l": Vector3(-0.12, 0, 0.16)},
	"ox": {"arm_r": Vector3(-0.4, 0, -0.2), "arm_l": Vector3(-0.1, 0, 0.24), "chest": Vector3(0.06, 0, 0)},
	"horse": {"arm_r": Vector3(-0.3, 0, -0.2), "arm_l": Vector3(-0.1, 0, 0.2)},
	"judge": {"arm_r": Vector3(-0.12, 0, -0.3), "arm_l": Vector3(-0.85, 0, 0.3), "arm2_l": Vector3(-0.35, 0, 0.42), "arm2_r": Vector3(-0.8, 0, -0.42)},
}


static func has(p_kind: String) -> bool:
	return UnderworldModel.has(p_kind)


static func make(parent: Node, template: Dictionary) -> UnderworldVisual:
	var v := UnderworldVisual.new()
	parent.add_child(v)
	v.build(String(template.get("shade", "")), float(template.height), float(template.get("hover", 0.0)))
	return v


func build(p_kind: String, target_height: float, hover := 0.0) -> void:
	kind = p_kind if UnderworldModel.has(p_kind) else "warden"
	if is_instance_valid(model):
		model.free()
	joints.clear()
	var figure := UnderworldModel.figure(kind)
	rig = String(figure.rig)
	fit = target_height / float(figure.height)
	model = Node3D.new()
	model.name = "UnderworldBody"
	model.scale = Vector3.ONE * fit
	model.position.y = hover
	add_child(model)
	var skin: Dictionary = UnderworldModel.skinned(kind)
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton"
	model.add_child(skeleton)
	var bones: Array = skin.bones
	for i in bones.size():
		skeleton.add_bone(String(bones[i]))
		if int(skin.parents[i]) >= 0:
			skeleton.set_bone_parent(i, int(skin.parents[i]))
		skeleton.set_bone_rest(i, Transform3D(Basis(), skin.rests[i]))
		skeleton.set_bone_pose_position(i, skin.rests[i])
		skeleton.set_bone_pose_rotation(i, Quaternion.IDENTITY)
		skeleton.set_bone_pose_scale(i, Vector3.ONE)
		joints[String(bones[i])] = i
	body = MeshInstance3D.new()
	body.name = "Body"
	body.mesh = skin.mesh
	if skin.has("skin"):
		body.skin = skin.skin
	else:
		skin["skin"] = skeleton.create_skin_from_rest_transforms()
		body.skin = skin.skin
	body.material_override = UnderworldModel.material(kind)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if GameSettings.world_shadows() else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.extra_cull_margin = 0.5
	skeleton.add_child(body)
	body.skeleton = NodePath("..")
	_rest = REST.get(kind, {})
	_rest_scale = model.scale
	_ground_offset = 0.0
	_hover = hover
	height = target_height + hover
	_flash_meshes.clear()
	_breath = float(absi(get_instance_id()) % 997) * 0.37
	_clock = _breath * 0.13
	current = "idle"
	_pose()
	set_process(true)


func _process(delta: float) -> void:
	if model == null or joints.is_empty():
		return
	_move = move_toward(_move, _move_goal, delta * 3.5)
	_clock += delta * (0.2 + 1.3 * clampf(_move, 0.0, 1.0) + 0.7 * clampf(_move - 1.0, 0.0, 1.0))
	_breath += delta
	_spin += delta
	_hurt = move_toward(_hurt, 0.0, delta * 4.0)
	if _act == 1:
		_act_t += delta
		if _act_t > _act_impact + 0.5:
			_act = 0
	elif _act == 2:
		_act_t += delta
	_far_check -= delta
	if _far_check <= 0.0:
		_far_check = 0.5
		var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
		_far = cam != null and cam.global_position.distance_squared_to(global_position) > 1100.0
	_skip = (_skip + 1) % 3
	if _far and _skip != 0 and _act == 0:
		return
	_pose()


func _swing() -> Vector2:
	if _act == 2:
		var up := clampf(_act_t / maxf(_act_impact, 0.1), 0.0, 1.0)
		return Vector2(up * up * (3.0 - 2.0 * up), 0.0)
	if _act != 1:
		return Vector2.ZERO
	var lead := minf(0.14, _act_impact * 0.6)
	var t := _act_t
	if t < _act_impact - lead:
		var up := clampf(t / maxf(_act_impact - lead, 0.04), 0.0, 1.0)
		return Vector2(up * up * (3.0 - 2.0 * up), 0.0)
	if t < _act_impact + 0.04:
		var s := clampf((t - (_act_impact - lead)) / (lead + 0.04), 0.0, 1.0)
		return Vector2(1.0 - s, s)
	return Vector2(0.0, clampf(1.0 - (t - _act_impact - 0.04) / 0.42, 0.0, 1.0))


func _turn(joint_name: String, add: Vector3) -> void:
	_set_turn(joint_name, (_rest.get(joint_name, Vector3.ZERO) as Vector3) + add)


func _set_turn(joint_name: String, euler: Vector3) -> void:
	var bone: int = joints.get(joint_name, -1)
	if bone >= 0:
		skeleton.set_bone_pose_rotation(bone, Quaternion.from_euler(euler))


func _pose() -> void:
	if _dying:
		return
	var walk := clampf(_move, 0.0, 1.0)
	var run := clampf(_move - 1.0, 0.0, 1.0)
	var ph := TAU * _clock
	var s := sin(ph)
	var breathe := sin(_breath * 1.6)
	var sw := _swing()
	var raise := sw.x
	var strike := sw.y
	var h := _hurt * _hurt
	var lift := 0.0
	var lunge := 0.0
	var lean := 0.0
	match rig:
		"biped":
			var stride := (0.5 + 0.2 * run) * walk
			_turn("leg_l", Vector3(-s * stride, 0, 0))
			_turn("leg_r", Vector3(s * stride, 0, 0))
			_turn("arm_l", Vector3(s * stride * 0.7 - 0.5 * raise + 0.3 * strike, 0, breathe * 0.02 + 0.2 * raise))
			_turn("arm_r", Vector3(-s * stride * 0.35 - 1.5 * raise - 0.75 * strike, 0, -breathe * 0.02 - 0.45 * raise + 0.25 * strike))
			_turn("chest", Vector3(breathe * 0.025 + 0.08 * walk - 0.18 * raise + 0.42 * strike - 0.26 * h, s * 0.1 * walk - 0.75 * raise + 0.8 * strike, 0))
			_turn("head", Vector3(-0.1 * strike + 0.1 * raise - 0.2 * h, sin(_breath * 0.45) * 0.3 * (1.0 - walk) * (1.0 - raise) + 0.4 * raise - 0.4 * strike, 0))
			_turn("hips", Vector3(0.05 * walk + 0.14 * strike, s * -0.08 * walk, 0))
			var tall := height / fit
			lift = (absf(cos(ph)) * 0.012 * walk - 0.02 * raise) * tall
			lunge = 0.05 * strike * tall
		"quad":
			var stride := (0.5 + 0.25 * run) * walk
			_turn("leg_fl", Vector3(s * stride - 0.5 * raise + 0.7 * strike, 0, 0))
			_turn("leg_br", Vector3(s * stride + 0.25 * raise - 0.4 * strike, 0, 0))
			_turn("leg_fr", Vector3(-s * stride - 0.5 * raise + 0.7 * strike, 0, 0))
			_turn("leg_bl", Vector3(-s * stride + 0.25 * raise - 0.4 * strike, 0, 0))
			_turn("head", Vector3(sin(ph * 2.0) * 0.05 * walk + breathe * 0.03 - 0.45 * raise + 0.5 * strike - 0.3 * h, sin(_breath * 0.5) * 0.25 * (1.0 - walk) * (1.0 - raise), 0))
			_turn("tail", Vector3(-0.2 * run + 0.3 * raise, sin(_breath * (3.0 + 4.0 * walk)) * 0.4, 0))
			lean = -0.28 * raise + 0.22 * strike
			lift = absf(cos(ph)) * 0.08 * walk + 0.2 * raise
			lunge = 0.7 * strike
		"float":
			_turn("arm_l", Vector3(breathe * 0.12 - 0.9 * raise + 0.9 * strike - 0.3 * walk, 0, 0.12 + breathe * 0.05 + 0.5 * raise))
			_turn("arm_r", Vector3(-breathe * 0.12 - 1.5 * raise + 0.8 * strike - 0.3 * walk, 0, -0.12 - breathe * 0.05 - 0.5 * raise))
			_turn("chest", Vector3(breathe * 0.03 - 0.2 * raise + 0.45 * strike - 0.25 * h, -0.8 * raise + 0.8 * strike, 0))
			_turn("head", Vector3(-0.15 * strike - 0.2 * h, sin(_breath * 0.5) * 0.3 * (1.0 - walk) * (1.0 - raise), 0))
			_set_turn("orbit", Vector3(0, _spin * (1.4 + 3.0 * raise), 0))
			lean = 0.16 * walk + 0.08 * run - 0.2 * raise + 0.4 * strike - 0.2 * h
			lift = sin(_breath * 1.7) * 0.1 + 0.2 * raise - 0.1 * strike
			lunge = 0.5 * strike
		"judge":
			_turn("arm_r", Vector3(-s * 0.05 * walk - 1.5 * raise - 0.55 * strike, 0, -0.3 * raise))
			_turn("arm_l", Vector3(breathe * 0.04 - 0.6 * raise + 0.5 * strike, 0, 0.5 * raise))
			_turn("arm2_l", Vector3(breathe * 0.06 - 0.5 * raise + 0.2 * strike, 0, 0.3 * raise))
			_turn("arm2_r", Vector3(-breathe * 0.06 - 0.5 * raise + 0.4 * strike, 0, -0.3 * raise))
			_turn("chest", Vector3(breathe * 0.02 - 0.16 * raise + 0.34 * strike - 0.12 * h, s * 0.04 * walk - 0.3 * raise + 0.35 * strike, 0))
			_turn("head", Vector3(-0.12 * strike + 0.1 * raise - 0.1 * h, sin(_breath * 0.4) * 0.22 * (1.0 - raise), 0))
			_turn("hips", Vector3(0.03 * walk, s * 0.05 * walk, s * 0.02 * walk))
			_set_turn("orbit", Vector3(0, 0, _spin * (0.5 + 2.5 * raise)))
			lift = sin(_breath * 1.1) * 0.06 + 0.25 * raise - 0.1 * strike
			lunge = 0.5 * strike
	var whirl := 0.0
	if _act_whirl and _act == 1:
		var lead := minf(0.3, _act_impact * 0.6)
		var f := clampf((_act_t - (_act_impact - lead)) / (lead + 0.12), 0.0, 1.0)
		whirl = TAU * f * f * (3.0 - 2.0 * f)
	model.rotation = Vector3(lean, whirl, 0)
	model.position = Vector3(0, _hover + lift * fit, lunge * fit)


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
	var secs := float(lock_ms) / 1000.0
	_act = 1
	_act_t = 0.0
	_act_impact = secs - 0.4 if lock_ms > 600 else 0.14
	_act_whirl = lock_ms > 600 and kind in ["reaper", "warden"]


func hold(key: String) -> void:
	busy_until = Time.get_ticks_msec() + 3600000
	current = key
	if key != "die" or model == null or _dying:
		return
	_pose()
	_dying = true
	_act = 0
	var t := create_tween().set_parallel(true)
	if rig == "float":
		t.tween_property(model, "scale", _rest_scale * Vector3(0.2, 1.5, 0.2), 0.45).set_trans(Tween.TRANS_SINE)
		t.tween_property(model, "position:y", _hover + 0.6, 0.45)
	elif rig == "quad":
		t.tween_property(model, "rotation:z", 1.45, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.tween_property(model, "position:y", 0.3 * fit, 0.5)
	else:
		t.tween_property(model, "rotation:x", -1.35, 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.tween_property(model, "position:y", 0.12 * height, 0.6)
	t.chain().tween_property(model, "scale", _rest_scale * 0.02, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func cast_body(pose: String) -> Dictionary:
	var p := super.cast_body(pose)
	return {"lean": float(p.lean) * 0.35, "lift": float(p.lift) * 0.5, "sx": 1.03, "sy": 1.05}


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
	_act_whirl = false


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


func cast_point(part: String) -> Vector3:
	if part == "mouth":
		return Vector3(0, height * 0.72, height * 0.12)
	return Vector3(0, height * 0.52, height * 0.1)
