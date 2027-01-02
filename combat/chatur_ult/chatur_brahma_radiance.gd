extends "res://combat/chatur_ult/_chatur_ult.gd"
## The Priest's ★500, ฝ่ามือสวรรค์: a golden hand comes down out of the torn clouds, presses the
## whole circle flat twice, closes into a fist round the light and bursts. The hand itself is
## _heaven_palm.gd; here are its cast, its blows (ChaturSkillData.BEATS), what they feel like.

const Palm := preload("res://combat/chatur_ult/_heaven_palm.gd")
## Foes that get a spark of their own, whatever the number struck.
const SPARKS := 8

var _palm: Node3D


static func warm(slicer: SceneTree = null) -> void:
	await Palm.warm(slicer)


func stage_open() -> void:
	if not is_instance_valid(_field):
		return
	# The light of a red-gold dusk.
	c_shade = Color("8a2808")
	_shade_screen()
	_palm = Palm.open(_field as Node3D, mid, cam_dir)


func stage_beat(index: int, live: Array[Node3D]) -> void:
	var last := index == _beats.size() - 1
	if index == 0 and is_instance_valid(_palm):
		_palm.hold_down(live)
	if last:
		_lift_screen()
	for i in mini(live.size(), SPARKS / 2 if K.lean() else SPARKS):
		var foe := live[i]
		var f := root(foot(foe), 0.6, "PalmHit%d" % index)
		if f:
			f.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.2}), Vector3.UP * height(foe), Vector3.ONE * ((2.2 if last else 1.5) + Kit.body(foe)), Vector3.ZERO, 0.0, 0.4,
				{"fin": 0.01, "fout": 0.25})
	if own:
		_feel(index)


## Its weight: the ground jumps with each blow, the burst most.
func _feel(index: int) -> void:
	var cam := SkillFeel._camera(caster)
	var most := ThirdPersonCamera.FEEL_MAX_OFFSET
	match index:
		0, 1:
			if cam:
				cam.feel_shake(cam_dir, most, 0.45 + 0.1 * index, most)
				cam.feel_punch(3.0 + index)
			HitFeel.hitstop(get_tree(), 0.06 + 0.02 * index)
		2:
			if cam:
				cam.feel_shake(Vector3.UP.cross(cam_dir), most * 0.5, 0.3)
		_:
			if cam:
				cam.feel_shake(Vector3(0.1, 0, 1), most, 0.6, most)
				cam.feel_punch(6.0)
			HitFeel.hitstop(get_tree(), 0.09)


func _exit_tree() -> void:
	super()
	# Cut short (the caster fell, or left): the hand lets go at once.
	if not finished and is_instance_valid(_palm):
		_palm.let_go()
