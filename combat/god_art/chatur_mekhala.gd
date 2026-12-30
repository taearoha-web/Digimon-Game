extends RefCounted
## The wind-up of ผีเสื้อแก้วพันตัว: the mage twirls the closed umbrella once; the light on the
## ground before her grows a butterfly's wings, vein by vein, and one single glass butterfly
## comes down and sits on the umbrella's tip.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Stage := preload("res://combat/chatur_ult/_butterfly_stage.gd")
const Glass := preload("res://combat/chatur_ult/_glass_butterfly.gd")
const Lone := preload("res://combat/chatur_ult/_lone_butterfly.gd")
const WINGS := preload("res://shaders/chatur_glass_wings.gdshader")
## It lands at this share of the wind-up; the rest is one held breath.
const LANDS := 0.62


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var id := String(skill.get("id", ""))
	var me := K.open(parent, caster.global_position, time + 0.3, "StarGodChatur_" + id, caster.global_position - (point - caster.global_position))
	if me == null:
		return true
	me.rotation = Vector3.ZERO
	me.bind(caster, id, time + 0.3, time)
	# Closed until the release, whatever the clip's own cue would do.
	var visual := StarSkillArt._visual(caster)
	if visual and not visual.has_meta(UmbrellaPose.HELD):
		UmbrellaPose.set_open(visual, 0.0, 0.1)
		UmbrellaPose.spin(visual, 1.0, time * 0.55)
	var camera := parent.get_viewport().get_camera_3d()
	var plan := Stage.plan_for(caster.global_position, camera, [], true, 0)
	var wings: Transform3D = plan.wings
	var patch := me.add(Glass.wings(), WINGS, {"cast": 0.55, "slope": plan.slope, "floor_y": caster.global_position.y + 0.05, "raised": Vector2(0.1, 0.05), "glow": 0.2, "grown": 0.0, "poured": 0.0},
		wings.origin - caster.global_position, wings.basis.get_scale(), wings.basis.get_euler(), 0.1, time + 0.1,
		{"fin": 0.05, "fout": 0.25, "priority": -2, "curves": {"grown": [0.0, 0.1, time * 0.85, 1.5], "poured": [time * 0.1, 0.0, time * 0.9, 1.5]}})
	if patch:
		patch.extra_cull_margin = 30.0
	if visual:
		Lone.open(me, visual, time * LANDS, time * (1.0 - LANDS), 0.42)
	return true
