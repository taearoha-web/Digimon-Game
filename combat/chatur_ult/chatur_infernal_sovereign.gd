extends "res://combat/chatur_ult/_chatur_ult.gd"
## หงส์เพลิงหมื่นดาบ: the Warrior's skill of the full Chatur set (ChaturSkillData.BEATS). A phoenix of
## fire breaks out of the ground, burns a ring round the foes, sheds its feathers on them as
## swords in three volleys, and dives into the hero's planted sword for one cut across the whole
## field. Here is whom each of its six blows strikes and when; what one sees is _phoenix_stage.gd.
##
## Every blow strikes every foe marked at the release and still standing, so each takes the whole.

const Stage := preload("res://combat/chatur_ult/_phoenix_stage.gd")
const ID := "chatur_infernal_sovereign"
## The blows, in BEATS' order: it breaks out, the ring closes, three volleys, the cut.
enum {OUT, RING, FIRST, SECOND, THIRD, CUT}
## When its feathers come loose, before the first volley, and when the hero draws back for the cut.
const LOOSE := 0.66
const SWING := 0.46

var _stage: Node3D
var _loose := false
var _aimed := 0
var _swung := false


static func warm(slicer: SceneTree = null) -> void:
	await Stage.warm(slicer)


func stage_open() -> void:
	if not is_instance_valid(_field):
		return
	# It goes on from the wind-up: the same split in the earth, the same planted sword.
	var windup := _windup()
	var yaw: float = windup.global_rotation.y if windup else atan2(cam_dir.x, cam_dir.z)
	var back := Basis(Vector3.UP, -yaw)
	if windup:
		windup.queue_free()
	# The ring lies round the foes: its middle between them and the hero, as wide as they stand.
	var middle := Vector3.ZERO
	var far := 0.0
	for foe in _foes:
		middle += back * (foot(foe) - mid) / float(_foes.size())
	middle = (middle * 0.6).limit_length(3.0)
	for foe in _foes:
		far = maxf(far, (back * (foot(foe) - mid) - middle).length() + Kit.body(foe))
	_stage = Stage.open(_field as Node3D, mid, {"yaw": yaw, "middle": middle, "radius": clampf(far + 1.4, 5.8, 8.5),
			"rich": own and not K.lean(), "dusk": own, "times": [_beats[RING][0], _beats[FIRST][0], _beats[SECOND][0], _beats[THIRD][0], _beats[CUT][0]]})


## The wind-up's own scene (god_art/chatur_infernal_sovereign.gd), when it is still there.
func _windup() -> Node3D:
	for node in _field.get_children():
		if node is GodRangedKit and not node.is_queued_for_deletion() and int(node.get_meta(&"phoenix_of", 0)) == caster.get_instance_id():
			return node
	return null


func _process(delta: float) -> void:
	if not gone and is_instance_valid(_stage) and Kit.caster_ok(caster, _field, _zone):
		_lead(clock + delta)
	super(delta)


## What happens on the stage ahead of the blow it belongs to.
func _lead(now: float) -> void:
	if not _loose and now >= float(_beats[FIRST][0]) - LOOSE:
		_loose = true
		_stage.loosen()
	while _aimed < Stage.VOLLEYS and now >= float(_beats[FIRST + _aimed][0]) - Stage.DIVE:
		var live := live_foes()
		var spots: Array[Vector3] = []
		var bodies: Array[float] = []
		for i in live.size():
			# Few foes: three swords in each. A pack: one in each, a third of it a volley, or there
			# would be nothing to see of them.
			if live.size() <= 3 or i % Stage.VOLLEYS == _aimed:
				spots.append(foot(live[i]))
				bodies.append(Kit.body(live[i]))
		_stage.dive(_aimed, spots, bodies)
		_aimed += 1
	if not _swung and now >= float(_beats[CUT][0]) - SWING:
		_swung = true
		_swing()


## The hero sweeps his own blade through as the cut goes out, unless something else has his hands.
func _swing() -> void:
	if not (caster is Hero) or (caster as Hero).is_riding() or Time.get_ticks_msec() < (caster as Hero)._cast_until:
		return
	var visual := (caster as Hero).visual
	if is_instance_valid(visual) and visual.has_clip("1H_Melee_Attack_Slice_Horizontal"):
		visual.action("1H_Melee_Attack_Slice_Horizontal")


func stage_beat(index: int, _live: Array[Node3D]) -> void:
	if index == CUT and is_instance_valid(_stage):
		_stage.cut()
	if not own:
		return
	var cam := SkillFeel._camera(caster)
	if index == CUT:
		# The picture stands still for a breath while the line lies across it.
		HitFeel.hitstop(get_tree(), 0.1)
		if cam:
			cam.feel_shake(cam_dir.cross(Vector3.UP), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.5)
	elif cam and index != RING:
		cam.feel_shake(cam_dir, ThirdPersonCamera.FEEL_MAX_OFFSET * 0.45, 0.2, 0.05)


## Cut short (the caster fell, or left the field): the scene burns away with it.
func _end() -> void:
	if not finished and is_instance_valid(_stage):
		_stage.leave()
	super()
