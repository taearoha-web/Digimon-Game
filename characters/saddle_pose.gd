class_name SaddlePose
extends SkeletonModifier3D
## Fighting from the saddle (Hero.ride): the rider's clips play on the upper body only.
## Runs after the animation each frame while HeroVisual.seated: the hips and the legs hold
## the rider's seat, astride (upright hips where the floor-sit clip has them, a thigh over
## either flank, the knee bent and the foot down in its stirrup), so the ready stance
## (Hero.RIDE_UPPER), a swing, a cast or a recoil turns the spine, arms, head and weapon
## while the rider stays sat on the mount instead of standing up through it.
## (Godot 4.3 restores the animated pose after drawing, like ShieldAside.)

const CLIP := "Sit_Floor_Idle"
## Astride: which way the left thigh and shin point (out, up, ahead); the right ones mirror
## them. A mount's back is about 0.35 m to a side under the thigh, 0.45 m at the shin.
const THIGH := Vector3(0.78, -0.30, 0.55)
const SHIN := Vector3(0.24, -0.96, -0.12)
## The toes turned out, and lifted (degrees).
const TOES := Vector2(24.0, 8.0)
## The hips tipped forward (degrees): sat up, over the withers.
const LEAN := 5.0
const LEG_BONES := {"left": ["LeftUpperLeg", "LeftLowerLeg", "LeftFoot"], "right": ["RightUpperLeg", "RightLowerLeg", "RightFoot"],
	"l": ["upperleg.l", "lowerleg.l", "foot.l"], "r": ["upperleg.r", "lowerleg.r", "foot.r"]}

var visual: HeroVisual
## Bones held in the seated pose, and that pose (bone-local position / rotation / scale).
var bones := PackedInt32Array()
var _position: Array[Vector3] = []
var _rotation: Array[Quaternion] = []
var _scale: Array[Vector3] = []
## The floor-sit clip's own pose of the same bones (a stall keeper on the ground).
var _floor: Array[Transform3D] = []
var _hips := -1
## Indexes into [member bones] from the top of the skeleton down to the hips.
var _chain: Array[int] = []


func setup(p_visual: HeroVisual, skeleton: Skeleton3D, player: AnimationPlayer) -> void:
	visual = p_visual
	bones = PackedInt32Array()
	_position.clear()
	_rotation.clear()
	_scale.clear()
	_floor.clear()
	_chain.clear()
	var hips := skeleton.find_bone("Hips")
	if hips < 0:
		hips = skeleton.find_bone("hips")
	if hips < 0 or player == null or not player.has_animation(CLIP):
		return
	_hips = hips
	# The hips, whatever carries them (a root bone), and everything hanging off the
	# hips except the spine: the upper body stays free for the action.
	var parent := skeleton.get_bone_parent(hips)
	while parent >= 0:
		bones.append(parent)
		parent = skeleton.get_bone_parent(parent)
	var open: Array[int] = [hips]
	while not open.is_empty():
		var bone: int = open.pop_back()
		bones.append(bone)
		for child in skeleton.get_bone_children(bone):
			if bone == hips and skeleton.get_bone_name(child).to_lower().begins_with("spine"):
				continue
			open.append(child)
	for i in bones.size():
		if bones[i] == hips:
			break
		_chain.push_front(i)
	_chain.append(bones.find(hips))
	var at := {}
	for i in bones.size():
		var rest := skeleton.get_bone_rest(bones[i])
		_position.append(rest.origin)
		_rotation.append(rest.basis.get_rotation_quaternion())
		_scale.append(rest.basis.get_scale())
		at[skeleton.get_bone_name(bones[i])] = i
	var clip := player.get_animation(CLIP)
	for track in clip.get_track_count():
		var bone_name := String(clip.track_get_path(track).get_concatenated_subnames())
		if not at.has(bone_name):
			continue
		var i: int = at[bone_name]
		match clip.track_get_type(track):
			Animation.TYPE_POSITION_3D:
				_position[i] = clip.position_track_interpolate(track, 0.0)
			Animation.TYPE_ROTATION_3D:
				_rotation[i] = clip.rotation_track_interpolate(track, 0.0)
			Animation.TYPE_SCALE_3D:
				_scale[i] = clip.scale_track_interpolate(track, 0.0)
	for i in bones.size():
		_floor.append(Transform3D(Basis(_rotation[i]) * Basis.from_scale(_scale[i]), _position[i]))
	_astride(skeleton)


## The rider's seat: the hips upright where the clip has them, the legs over the flanks.
func _astride(skeleton: Skeleton3D) -> void:
	var hips := bones.find(_hips)
	for i in bones.size():
		var rest := skeleton.get_bone_rest(bones[i])
		if i != hips:
			_position[i] = rest.origin
		_rotation[i] = rest.basis.get_rotation_quaternion()
		_scale[i] = rest.basis.get_scale()
	_turn(skeleton, hips, Quaternion(Vector3.RIGHT, deg_to_rad(LEAN)))
	for side: String in LEG_BONES:
		var leg: Array[int] = []
		for bone: String in LEG_BONES[side]:
			leg.append(skeleton.find_bone(bone))
		if leg.has(-1):
			continue
		var out := 1.0 if side.begins_with("l") else -1.0
		var joints: Array[Vector3] = []
		for bone in leg:
			joints.append(skeleton.get_bone_global_rest(bone).origin)
		for k in 2:
			var to: Vector3 = [THIGH, SHIN][k]
			_turn(skeleton, bones.find(leg[k]), Quaternion((joints[k + 1] - joints[k]).normalized(), Vector3(to.x * out, to.y, to.z).normalized()))
		_turn(skeleton, bones.find(leg[2]), Quaternion(Vector3.UP, deg_to_rad(TOES.x) * out) * Quaternion(Vector3.RIGHT, -deg_to_rad(TOES.y)))


## Bone [param i] turned by [param turn] from how it stands at rest, in the skeleton's space,
## whatever its parents (set before it) do.
func _turn(skeleton: Skeleton3D, i: int, turn: Quaternion) -> void:
	var parent := skeleton.get_bone_parent(bones[i])
	var over := Quaternion.IDENTITY
	if parent >= 0:
		over = _held(skeleton, parent, false).basis.get_rotation_quaternion()
	_rotation[i] = over.inverse() * turn * skeleton.get_bone_global_rest(bones[i]).basis.get_rotation_quaternion()


func _process_modification() -> void:
	var skeleton := get_skeleton()
	if skeleton == null or not is_instance_valid(visual) or not visual.seated:
		return
	for i in bones.size():
		skeleton.set_bone_pose_position(bones[i], _position[i])
		skeleton.set_bone_pose_rotation(bones[i], _rotation[i])
		skeleton.set_bone_pose_scale(bones[i], _scale[i])


## Where [param bone] stands in the skeleton while seated: a held bone, whatever the
## upper body plays (SeatedSkirt lays the skirt over the knees). On foot: sat on the floor.
func seated_pose(skeleton: Skeleton3D, bone: int) -> Transform3D:
	return _held(skeleton, bone, not visual.seated)


func _held(skeleton: Skeleton3D, bone: int, on_floor: bool) -> Transform3D:
	var out := Transform3D.IDENTITY
	while bone >= 0:
		var i := bones.find(bone)
		if i < 0:
			break
		out = (_floor[i] if on_floor else Transform3D(Basis(_rotation[i]) * Basis.from_scale(_scale[i]), _position[i])) * out
		bone = skeleton.get_bone_parent(bone)
	return out


## Turns a skeleton-space point of the animated (standing) pose into where it is
## drawn on the seat: the hips sit lower than the swing's clip puts them. Identity
## when not seated. (Outside skeleton_updated the bones read back unmodified.)
func seat_offset(skeleton: Skeleton3D) -> Transform3D:
	if _hips < 0 or not is_instance_valid(visual) or not visual.seated:
		return Transform3D.IDENTITY
	var seated := Transform3D.IDENTITY
	for i in _chain:
		seated = seated * Transform3D(Basis(_rotation[i]) * Basis.from_scale(_scale[i]), _position[i])
	return seated * skeleton.get_bone_global_pose(_hips).affine_inverse()
