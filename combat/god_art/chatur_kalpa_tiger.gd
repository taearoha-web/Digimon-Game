extends RefCounted
## The wind-up of หมัดพันพยัคฆ์ (combat/chatur_ult/chatur_kalpa_tiger.gd): the boxer sinks into
## its guard, the air is drawn in to it over the ground, and tiger's paws of flame wind up
## both arms.

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Tiger := preload("res://combat/chatur_ult/_tiger_kit.gd")


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var from := caster.global_position
	var me := K.open(parent, from, time, "StarGodChatur_" + String(skill.get("id", "")), from - (point - from))
	if me == null:
		return true
	me.bind(caster, String(skill.get("id", "")), time, time)
	var gather := Gather.new()
	gather.name = "Gather"
	gather.time = time
	me.add_child(gather)
	gather.open(caster)
	return true


class Gather extends Node3D:
	var time := 1.5
	var clock := 0.0
	var _arms: Tiger.Arms
	var _air: MeshInstance3D
	var _skin: WeakRef

	func open(caster: Node3D) -> void:
		var fine := VfxBudget.quality() > 0 and not K.lean()
		_air = Tiger.piece(self, Tiger.card_mesh(), Tiger.mark(Tiger.INHALE), "Air", -1)
		if _air:
			_air.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(Vector3(5.0, 5.0, 1.0)), Vector3.UP * 0.08)
		var visual := MuayThai.visual_of(caster) if not (caster is HeroVisual) else caster as HeroVisual
		_arms = Tiger.arms(self, visual, fine)
		if visual:
			_skin = weakref(visual)
			Tiger.fold_wings(visual)

	## Broken off before the release: the wings open again (the skill keeps them folded).
	func _exit_tree() -> void:
		if _skin == null or not is_inside_tree():
			return
		var skin := _skin
		get_tree().create_timer(0.3).timeout.connect(func():
			var visual := skin.get_ref() as HeroVisual
			if is_instance_valid(visual) and not visual.has_meta(Tiger.FIGHTS):
				Tiger.open_wings(visual))

	func _process(delta: float) -> void:
		clock += delta
		var t := clampf(clock / time, 0.0, 1.0)
		if _arms:
			_arms.form = smoothstep(0.12, 0.62, t)
			# A last breath before the run.
			_arms.size = Tiger.Arms.SIZE * (1.0 + 0.25 * smoothstep(0.7, 1.0, t))
		if _air:
			var mat := _air.material_override as ShaderMaterial
			mat.set_shader_parameter("now", clock * lerpf(0.8, 1.5, t))
			mat.set_shader_parameter("fade", smoothstep(0.05, 0.3, t) * (1.0 - smoothstep(0.86, 1.0, t)))
