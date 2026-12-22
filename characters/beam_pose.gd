class_name BeamPose
extends SkeletonModifier3D
## The Parasol holding its beam (ParasolBeam): the upper body aims the umbrella straight
## ahead while the legs keep walking, standing or sitting a mount on their own clip.
## Runs after the animation each frame (as SaddlePose does): the spine and both arms take
## the casting clip's outstretched moment, then the wrist turns until the shaft points
## where the visual faces. It also keeps the place of the umbrella's tip as it is drawn.

const NODE_NAME := "BeamPose"
const CLIP := "Spellcast_Shoot"
const CLIP_AT := 0.5
## The magic umbrella (HeroVisual.umbrella) has its own steady two-handed hold.
const HELD_CLIP := "Spellcasting"
const IN := 0.16
const OUT := 0.22

var visual: HeroVisual
var on := false
## The tip in the visual's space, once the skeleton was posed.
var tip := Vector3.ZERO
var tip_ready := false
var _weight := 0.0
var _last := 0
var _bones := PackedInt32Array()
var _rotation: Array[Quaternion] = []
var _hand := -1
var _spine := -1


## Raises (or lowers) the umbrella; safe to call every frame: a rebuilt body gets a new one.
static func hold(p_visual: HeroVisual, up: bool) -> BeamPose:
	if p_visual == null or not is_instance_valid(p_visual) or p_visual._skeleton == null:
		return null
	var pose := p_visual._skeleton.get_node_or_null(NODE_NAME) as BeamPose
	if pose == null:
		if not up:
			return null
		pose = BeamPose.new()
		pose.name = NODE_NAME
		p_visual._skeleton.add_child(pose)
		pose._setup(p_visual)
	if up and not pose.on:
		pose.tip_ready = false
		pose._last = Time.get_ticks_msec()
	pose.on = up
	pose.active = pose.active or up
	return pose


func _setup(p_visual: HeroVisual) -> void:
	visual = p_visual
	var skeleton := p_visual._skeleton
	var names := {}
	for i in skeleton.get_bone_count():
		names[skeleton.get_bone_name(i).to_lower()] = i
	_spine = int(names.get("spine", -1))
	_hand = int(names.get("righthand", names.get("hand.r", -1)))
	var held := p_visual.get("umbrella") != null and p_visual.has_clip(HELD_CLIP)
	var pose_clip := HELD_CLIP if held else CLIP
	if _spine < 0 or p_visual.anim == null or not p_visual.anim.has_animation(pose_clip):
		return
	var open: Array[int] = [_spine]
	var at := {}
	while not open.is_empty():
		var bone: int = open.pop_back()
		at[skeleton.get_bone_name(bone)] = _bones.size()
		_bones.append(bone)
		_rotation.append(skeleton.get_bone_rest(bone).basis.get_rotation_quaternion())
		for child in skeleton.get_bone_children(bone):
			# The head and the hair keep their own life.
			if not skeleton.get_bone_name(child).to_lower() in ["neck", "head"]:
				open.append(child)
	var clip := p_visual.anim.get_animation(pose_clip)
	for track in clip.get_track_count():
		var bone_name := String(clip.track_get_path(track).get_concatenated_subnames())
		if at.has(bone_name) and clip.track_get_type(track) == Animation.TYPE_ROTATION_3D:
			_rotation[at[bone_name]] = clip.rotation_track_interpolate(track, minf(CLIP_AT, clip.length))


func _process_modification() -> void:
	var skeleton := get_skeleton()
	if skeleton == null or not is_instance_valid(visual):
		return
	var now := Time.get_ticks_msec()
	var step := clampf(float(now - _last) * 0.001, 0.0, 0.1)
	_last = now
	_weight = move_toward(_weight, 1.0 if on else 0.0, step / (IN if on else OUT))
	if _weight <= 0.0:
		if not on:
			active = false
		return
	var w := smoothstep(0.0, 1.0, _weight)
	for i in _bones.size():
		skeleton.set_bone_pose_rotation(_bones[i], skeleton.get_bone_pose_rotation(_bones[i]).slerp(_rotation[i], w))
	if _spine >= 0:
		# The push of the light: a small tremble back into the shoulders.
		var push := sin(float(now) * 0.031) * 0.012 + sin(float(now) * 0.0047) * 0.02
		skeleton.set_bone_pose_rotation(_spine, skeleton.get_bone_pose_rotation(_spine) * Quaternion(Vector3.RIGHT, push * w))
	var grip := visual._emission_grip
	if _hand < 0 or visual._emission_bone < 0 or not is_instance_valid(grip):
		return
	var slot := skeleton.get_bone_global_pose(visual._emission_bone)
	var axis := (slot.basis * grip.basis.y).normalized()
	var ahead := (skeleton.global_basis.inverse() * visual.global_basis.z).normalized()
	if axis.is_finite() and ahead.is_finite() and axis.length_squared() > 0.5:
		var hand := skeleton.get_bone_global_pose(_hand)
		var turn := Quaternion.IDENTITY.slerp(Quaternion(axis, ahead), w) if axis.dot(ahead) > -0.999 else Quaternion.IDENTITY
		var parent := skeleton.get_bone_parent(_hand)
		var over := skeleton.get_bone_global_pose(parent).basis if parent >= 0 else Basis.IDENTITY
		skeleton.set_bone_pose_rotation(_hand, (over.inverse() * (Basis(turn) * hand.basis)).get_rotation_quaternion())
		slot = skeleton.get_bone_global_pose(visual._emission_bone)
	tip = visual.global_transform.affine_inverse() * (skeleton.global_transform * (slot * (grip.transform * visual._emission_point)))
	tip_ready = tip.is_finite()
