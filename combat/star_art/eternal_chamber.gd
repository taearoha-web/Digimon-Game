extends RefCounted
## Gunslinger Ascension buff (★500): ลูกโม่นิรันดร์. The Ascension's crown over the
## shooter (AscendSkillArt) and its own beat: six spectral pistols twirl round it while the
## six chambers of its cylinder light up for good (GunslingerSkillArt), and the six rounds
## load one after another into a ring round the hips, click by click.
## While the buff lasts (RuneChamber.eternal) a revolver cylinder halo turns round the
## shooter: six gold rune rounds standing in six cyan chamber glyphs inside a dashed rim,
## indexing one chamber at a time like a cylinder under a hammer (Halo: three draws, two at
## the low quality; it fades out and frees itself when the buff ends). Cosmetic only.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Ult := preload("res://combat/ascend_ult/chrono_six_judgment.gd")
const ID := "eternal_chamber"
const RUNE := {"c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("c0601a")}
const BULLET_LOOK := {"glow": Color("fff2b0"), "rim": 0.8, "shadow": Color("5a3a10"), "tint": Color("ffe9a8"), "ember": Color("8ff4ff"), "motion": 0}
## The halo: its height round the shooter, its radius, the rounds' size.
const HALO_UP := 0.72
const HALO_R := 0.95
const ROUND_SIZE := 2.3
const HALO_NAME := "EternalChamberHalo"


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	_halo(caster, time)
	return AscendSkillArt.buff_telegraph(art, caster, skill, point, time)


static func strike(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> bool:
	if index == 0 and is_instance_valid(parent):
		GunslingerSkillArt.chamber_crown(parent, point)
		_load(parent, point)
	return AscendSkillArt.buff_strike(art, parent, skill, point, index, source)


## The six rounds load into the ring one after another: a gold star at each chamber in
## turn, a rune ring snapping shut on the ground.
static func _load(parent: Node3D, point: Vector3) -> void:
	var root := K.open(parent, point, 1.2, "EternalLoad", point)
	if not root:
		return
	root.rotation = Vector3.ZERO
	var stars := []
	var data := []
	for k in 6:
		var a := TAU * float(k) / 6.0
		stars.append(K.card(Vector3(sin(a) * HALO_R, HALO_UP + 0.25, cos(a) * HALO_R), 0.55))
		data.append(Color(0.07 * float(k), K.rand(float(k)), 0, 0))
	root.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "life": 0.3, "gain": 1.0}), stars, data, 0.0, 0.8, {"fin": 0.01})
	root.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 1, "p1": 0.8, "gain": 0.8}), Vector3.UP * 0.08, Vector3.ONE * 2.4, K.FLAT, 0.42, 0.5, {"fin": 0.01})


## Puts the lasting halo on the shooter (one at a time); it shows once the buff is up.
static func _halo(caster: Node3D, wait: float) -> void:
	if not is_instance_valid(caster) or not caster.is_inside_tree():
		return
	var old := caster.get_node_or_null(HALO_NAME) as Halo
	if old and not old.is_queued_for_deletion():
		old.wait = old.age + wait
		return
	var lean := K.lean()
	if not VfxBudget.can_decorate(2 if lean else 3):
		return
	var halo := Halo.new()
	halo.name = HALO_NAME
	halo.wait = wait
	caster.add_child(halo)
	halo.build(lean)


## The revolver cylinder halo: lives on the shooter while the buff lasts.
class Halo extends Node3D:
	## Seconds between two clicks of the cylinder, and how long a click turns.
	const PERIOD := 0.6
	const CLICK := 0.16
	var age := 0.0
	var wait := 0.0
	var shown := 0.0
	var was_on := false
	var _mats: Array[ShaderMaterial] = []

	func build(lean: bool) -> void:
		position = Vector3.UP * HALO_UP
		var rounds := []
		var chambers := []
		for k in 6:
			var a := TAU * float(k) / 6.0
			var at := Vector3(sin(a), 0, cos(a)) * HALO_R
			rounds.append(Transform3D(Basis.from_euler(Vector3(0, a, 0)).scaled(Vector3.ONE * ROUND_SIZE), at))
			chambers.append(Transform3D(Basis.from_euler(Vector3(-PI / 2, 0, 0)).scaled(Vector3.ONE * 0.32), at + Vector3.DOWN * 0.08))
		_multi(Ult.bullet_mesh(), K.material(K.SOLID, BULLET_LOOK), rounds)
		if not lean:
			_multi(K.mesh("quad"), K.material(K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 0.0, "gain": 1.0, "life": 1.0e6})), chambers)
		var rim := MeshInstance3D.new()
		rim.mesh = K.mesh("quad")
		var mat := K.material(K.GLOW, RUNE.merged({"mode": 5, "p1": 24.0, "gain": 1.0, "life": 1.0e6}))
		rim.material_override = mat
		rim.rotation = Vector3(-PI / 2, 0, 0)
		rim.scale = Vector3.ONE * (HALO_R + 0.3)
		rim.position = Vector3.DOWN * 0.08
		_keep(rim, mat)
		_apply()

	func _multi(mesh: Mesh, mat: ShaderMaterial, xforms: Array) -> void:
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_custom_data = true
		multi.use_colors = true
		multi.mesh = mesh
		multi.instance_count = xforms.size()
		for i in xforms.size():
			multi.set_instance_transform(i, xforms[i])
			multi.set_instance_color(i, Color.WHITE)
			multi.set_instance_custom_data(i, Color(0, float(i) * 0.17, 0, 0))
		var node := MultiMeshInstance3D.new()
		node.multimesh = multi
		node.material_override = mat
		_keep(node, mat)

	func _keep(node: GeometryInstance3D, mat: ShaderMaterial) -> void:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.extra_cull_margin = 2.0
		add_child(node)
		VfxBudget.track_decoration(node)
		_mats.append(mat)

	func _process(delta: float) -> void:
		age += delta
		var on := RuneChamber.eternal(get_parent())
		was_on = was_on or on
		shown = move_toward(shown, 1.0 if on else 0.0, delta * (4.0 if on else 2.5))
		if not on and shown <= 0.0 and (was_on or age > wait + 1.5):
			queue_free()
			return
		_apply()

	func _apply() -> void:
		visible = shown > 0.0
		# Indexing: one chamber a click, snapping on with a little overshoot.
		var n := floorf(age / PERIOD)
		var f := clampf((age - n * PERIOD) / CLICK, 0.0, 1.0)
		var snap := 1.0 + 2.7 * pow(f - 1.0, 3.0) + 1.7 * pow(f - 1.0, 2.0)
		rotation.y = -(n + snap) * TAU / 6.0
		position.y = HALO_UP + sin(age * 2.1) * 0.04
		for mat in _mats:
			mat.set_shader_parameter("fade", shown)
			mat.set_shader_parameter("age", age)
