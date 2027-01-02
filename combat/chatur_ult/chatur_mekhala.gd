extends "res://combat/chatur_ult/_chatur_ult.gd"
## ผีเสื้อแก้วพันตัว (จอมเวทย์ร่ม): the umbrella opens into the wings of an immense glass butterfly
## behind the mage; their panes fly off as a thousand butterflies, a river that runs round the
## field and settles on every foe. They glow three times together (three light blows). The
## mage turns away and snaps the umbrella shut: a held breath, and every butterfly shatters
## (the great blow); the shards rush together over the foes into one colossal butterfly,
## which bursts (the last). All of it is drawn by one Stage, on this node's clock.
const Stage := preload("res://combat/chatur_ult/_butterfly_stage.gd")
const Lone := preload("res://combat/chatur_ult/_lone_butterfly.gd")

## How high the mage hangs in the air while the umbrella is open.
const LIFT := 0.6
## The three pulses' notes, a step higher each (glass_note's pitch).
const NOTES := [1.0, 1.189, 1.498]
## The mage's back is turned from just before the click until the shatter is over.
const TURN := [Stage.CLICK - 0.22, Stage.SHATTER + 0.35]
const LAST_ONE := 0.75

var _stage: Node3D
var _held := false
var _wings_were := -1
var _turned := false
var _cues := 0
var _lone: Node3D


static func warm(slicer: SceneTree = null) -> void:
	await Stage.warm(slicer)


func linger() -> float:
	return 1.7


func stage_open() -> void:
	if not is_instance_valid(_field) or not is_instance_valid(caster):
		return
	var spots := []
	for foe in _foes:
		var at := foe.global_position
		spots.append(Vector4(at.x, at.y, at.z, Kit.body(foe)))
	var camera := get_viewport().get_camera_3d()
	var plan := Stage.plan_for(caster.global_position, camera, spots, not own or K.lean(), K.quality())
	plan.there = Stage.colossus(plan.heart, plan.round, plan.yaw, plan.pitch, GodSkillArt.fit(_field, plan.heart, 6.6, 0.6))
	_stage = Stage.open(_field as Node3D, plan)
	_follow()
	var visual := _visual()
	if visual and not visual.has_meta(UmbrellaPose.HELD):
		_held = true
		UmbrellaPose.hold_open(visual, true, 0.45)
	# The mage's own wings fold away: these are the wings now.
	if visual is HeroVisual and (visual as HeroVisual).has_wings() and not (visual as HeroVisual).seated:
		_wings_were = (visual as HeroVisual).wing_mode
		(visual as HeroVisual).set_wing_mode(HeroVisual.WING_FOLD)


func _visual() -> Node3D:
	return caster.get("visual") as Node3D if is_instance_valid(caster) else null


## The foes as they stand now; one that fell gives its butterflies back.
func _follow() -> void:
	if not is_instance_valid(_stage):
		return
	for i in _foes.size():
		var foe: Variant = _foes[i]
		if Kit.valid(caster, by_hero, foe):
			_stage.foe(i, (foe as Node3D).global_position, height(foe) * 2.0, Kit.body(foe))
		else:
			_stage.fell(i)


func _process(delta: float) -> void:
	super._process(delta)
	if gone or not shown:
		return
	_follow()
	if is_instance_valid(_stage):
		_stage.play(clock, Stage.wings_place(caster.global_position + Vector3.UP * _lift(), _stage.plan.yaw, _stage.plan.pitch))
	_pose()
	_cue()


func _lift() -> float:
	return LIFT * smoothstep(0.05, 0.6, clock) * (1.0 - smoothstep(Stage.CLICK, Stage.CLICK + 0.16, clock))


## The mage: held a little off the ground, then turned away from it all. The hero's own walk
## and casts always come first.
func _pose() -> void:
	var visual := _visual()
	if visual == null or not (caster is Hero):
		return
	var hero := caster as Hero
	if hero.is_riding():
		return
	if clock < Stage.CLICK + 0.16:
		visual.position.y = maxf(visual.position.y, _lift())
	var free := not hero.casting_skill() and Vector2(hero.velocity.x, hero.velocity.z).length() < 0.4
	if clock > TURN[0] and clock < TURN[1] and free:
		_turned = true
		visual.rotation.y = lerp_angle(hero._facing, atan2(cam_dir.x, cam_dir.z), smoothstep(TURN[0], TURN[0] + 0.16, clock))
	elif _turned:
		_turned = false
		visual.rotation.y = hero._facing


## What is heard and felt between the blows, each once.
func _cue() -> void:
	var at: float = [0.02, Stage.RIVER, Stage.CLICK, Stage.SHATTER + Stage.AGAIN + LAST_ONE, 1e9][_cues]
	if clock < at:
		return
	_cues += 1
	match _cues:
		1:
			_sing(&"parasol_open", -2.0)
			_sing(&"parasol_rainbow", -6.0, 0.75)
		2:
			_sing(&"parasol_petal", -5.0, 0.8)
			_sing(&"parasol_spin", -7.0)
		3:
			_sing(&"glass_click", 1.0)
			_shut()
			_hush_screen()
		4:
			var visual := _visual()
			if own and not K.lean() and visual:
				Kit.with_room(own, func(): _lone = Lone.open(_field as Node3D, visual, 0.45, 0.35, 0.4, -1.0))


func _sing(id: StringName, db: float, pitch := 1.0) -> void:
	if own:
		AudioManager.play_sfx(id, db, 0.0, pitch)
	elif is_instance_valid(caster):
		AudioManager.play_sfx_at(caster.global_position, id, db - 4.0, pitch)


## The light goes out of the day for the one held breath between the click and the shatter.
func _hush_screen() -> void:
	_shade_screen()
	var layer := _tint.get_ref() as CanvasLayer if _tint else null
	if layer == null:
		return
	var tint := layer.get_node("Tint") as ColorRect
	var back := layer.create_tween()
	back.tween_interval(Stage.SHATTER - Stage.CLICK)
	back.tween_callback(layer.hide)
	back.tween_callback(layer.queue_free)
	tint.color = Color(0.86, 0.85, 0.93)


func _shut() -> void:
	var visual := _visual()
	if not _held or visual == null:
		return
	_held = false
	# The held beam opens it too: then it is not ours to shut.
	var skeleton := visual.get("_skeleton") as Node
	var beam := skeleton.get_node_or_null(BeamPose.NODE_NAME) as BeamPose if skeleton else null
	if beam and beam.on:
		return
	UmbrellaPose.hold_open(visual, false)
	UmbrellaPose.set_open(visual, 0.0, 0.07)


func stage_beat(index: int, _live: Array[Node3D]) -> void:
	if index < NOTES.size():
		_sing(&"glass_note", -4.0 + 1.5 * index, NOTES[index])
		return
	var last := index == _beats.size() - 1
	_sing(&"glass_shatter", 0.0 if last else 1.0, 0.8 if last else 1.0)
	if own:
		var camera := SkillFeel._camera(caster)
		if camera:
			camera.feel_shake(Vector3(0.1, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.55 if last else 0.35, 0.12)


func _end() -> void:
	_let_go()
	super._end()


func _exit_tree() -> void:
	_let_go()
	super._exit_tree()


## Nothing stays behind, however the cast ends.
func _let_go() -> void:
	_shut()
	if _wings_were >= 0 and _visual() is HeroVisual:
		var visual := _visual() as HeroVisual
		if visual.wing_mode == HeroVisual.WING_FOLD:
			visual.set_wing_mode(_wings_were)
	_wings_were = -1
	if _turned and is_instance_valid(caster) and caster is Hero and _visual():
		_turned = false
		_visual().rotation.y = (caster as Hero)._facing
	if is_instance_valid(_stage):
		_stage.leave()
	# The last butterfly outstays the cast, but not a mage who fell or left.
	if is_instance_valid(_lone) and not Kit.caster_ok(caster, _field, _zone):
		_lone.queue_free()
