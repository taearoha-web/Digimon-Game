extends Node3D
## What the จอมเวทย์ร่ม's two great buffs leave on the body while they last: ฉัตรหยกคุ้มกาย a
## nine-tier jade ฉัตร over the head, บุปผาไม่โรยรา a garland of flowers and petals that turn
## round the body and never fall. A child of the buffed body (hero, companion, rival, guild
## fighter); it follows the buff itself (AscendBuffsB.entries) and leaves with it.
const S := preload("res://combat/parasol_art/star_kit.gd")
const K := S.K
const NAME := "ParasolHalo_"
## Seconds after the cast's landing that the buff may take to appear.
const GRACE := 1.5

var id := ""
var age := 0.0
var wait := 0.0
var shown := 0.0
var was_on := false
var _look := 0.0
var _on := false
var _mats: Array[ShaderMaterial] = []
var _turning: Array = []


## Hangs the halo of [param skill_id] on [param caster]; it shows once the buff runs.
static func attach(caster: Node3D, skill_id: String, after: float) -> void:
	if not is_instance_valid(caster) or not caster.is_inside_tree():
		return
	var old := caster.get_node_or_null(NAME + skill_id)
	if old and not old.is_queued_for_deletion():
		old.wait = old.age + after
		return
	if not VfxBudget.can_decorate(3):
		return
	var halo: Node3D = (load("res://combat/parasol_art/buff_halo.gd") as GDScript).new()
	halo.name = NAME + skill_id
	halo.id = skill_id
	halo.wait = after
	caster.add_child(halo)
	if skill_id == "jade_canopy":
		halo._jade()
	else:
		halo._garland()
	halo._apply()


func _keep(node: GeometryInstance3D, mat: ShaderMaterial) -> void:
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 2.0
	add_child(node)
	VfxBudget.track_decoration(node)
	_mats.append(mat)


func _jade() -> void:
	var canopy := MeshInstance3D.new()
	canopy.mesh = S.P.get_mesh("chatr")
	canopy.position.y = 2.9
	canopy.scale = Vector3(0.78, 0.6, 0.78)
	_keep(canopy, K.material(S.P.PAPER, S.JADE_PAPER.merged({"open": 1.0})))
	_turning.append([canopy, 0.7, 2.9, 0.06])
	if K.lean():
		return
	var light := MeshInstance3D.new()
	light.mesh = K.mesh("column")
	light.scale = Vector3(0.85, 3.0, 0.85)
	_keep(light, K.material(S.P.SILK, S.JADE_SILK.merged({"mode": 6, "p1": 0.95, "panels": 9.0, "gain": 0.42})))
	_turning.append([light, -0.35, 0.02, 0.0])


func _garland() -> void:
	var lean := K.lean()
	for set_ in ([0] if lean else [0, 1]):
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_custom_data = true
		multi.mesh = S.P.get_mesh("sakura" if set_ == 0 else "petal")
		var n := 11 if set_ == 0 else 22
		multi.instance_count = n
		for k in n:
			# Two strands wind up round the body, from the ankles to over the head.
			var t := (float(k) + 0.5) / float(n)
			var a := TAU * (1.25 * t + 0.5 * float(k % 2)) + (0.6 if set_ == 1 else 0.0)
			var out := Vector3(sin(a), 0, cos(a))
			var r := (1.25 if set_ == 0 else 1.45) * (0.8 + 0.35 * sin(t * PI))
			var size := (0.4 if set_ == 0 else 0.34) * (0.8 + 0.4 * K.rand(float(k) * 2.7))
			multi.set_instance_transform(k, S.aim(out * r + Vector3.UP * (0.2 + 2.3 * t), out * 0.8 + Vector3.UP * (0.7 + 0.5 * K.rand(float(k))), size))
			multi.set_instance_custom_data(k, Color(0, K.rand(float(k) * 1.31 + set_), 0, 0))
		var node := MultiMeshInstance3D.new()
		node.multimesh = multi
		_keep(node, K.material(S.P.PETAL, (S.Fx.PINK if set_ == 0 else S.WHITE_PETALS).merged({"motion": 0, "life": 1000000.0, "breathe": 1.0})))
		_turning.append([node, 0.9 if set_ == 0 else -0.6, 0.0, 0.05])


func _running() -> bool:
	var now := Time.get_ticks_msec()
	for buff in AscendBuffsB.entries(get_parent()):
		if int(buff.get("until", 0)) > now and BuffBook.identity(buff) == id:
			return true
	return false


func _process(delta: float) -> void:
	age += delta
	_look -= delta
	if _look <= 0.0:
		_look = 0.15
		_on = _running()
	was_on = was_on or _on
	shown = move_toward(shown, 1.0 if _on else 0.0, delta * 2.5)
	if not _on and shown <= 0.0 and (was_on or age > wait + GRACE):
		queue_free()
		return
	_apply()


func _apply() -> void:
	visible = shown > 0.0
	for t in _turning:
		var node: Node3D = t[0]
		node.rotation.y = age * float(t[1])
		node.position.y = float(t[2]) + sin(age * 1.9) * float(t[3]) + (1.0 - shown) * (0.8 if id == "jade_canopy" else 0.0)
	for mat in _mats:
		mat.set_shader_parameter("fade", shown)
		mat.set_shader_parameter("age", age)
