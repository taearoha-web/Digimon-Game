extends Node3D
## เหมันต์ปะทะอัคคี's wind-up: frost gathers in the mage's left hand and a flame in his right,
## both grow and rise to either side of him, their lights cross on him, and the ground behind him parts into a blue half and an orange
## one. At the release the frost goes into the ground and the flame up into the sky. It
## follows his hands and goes with a cast that is broken off (GodRangedKit.bind).

const IceFire := preload("res://combat/chatur_ult/_ice_fire.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const HANDS := [["LeftHand", "wrist.l"], ["RightHand", "wrist.r"]]
## Seconds the two take to leave the hands after the release.
const LEAVE := 0.3
const REACH := 4.6
## Where the two stand when they are grown: out to the side, over the ground.
const OUT := 1.75
const HIGH := 2.35

var time := 1.0
var clock := 0.0
var _visual: HeroVisual
var _side := Vector3.RIGHT
var _ground: ShaderMaterial
var _frost: Node3D
var _flame: MeshInstance3D
var _mats: Array[ShaderMaterial] = []
var _lights: Array[OmniLight3D] = []


static func open(art: StarSkillArt, caster: Node3D, skill: Dictionary, seconds: float) -> Node3D:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return null
	var id := String(skill.get("id", ""))
	var at := caster.global_position * Vector3(1, 0, 1)
	var kit := K.open(parent, at, seconds + LEAVE, "StarGodChatur_" + id, at)
	if not kit:
		return null
	# (An AI's wind-up is opened under its own turning body.)
	kit.top_level = true
	kit.global_transform = Transform3D(Basis.IDENTITY, at)
	kit.bind(caster, id, seconds + LEAVE, seconds)
	var hands: Node3D = new()
	hands.time = seconds
	hands._visual = StarSkillArt._visual(caster)
	kit.add_child(hands)
	hands._build(kit.toward_camera())
	hands.step(0.0)
	return hands


func _build(near: Vector3) -> void:
	_side = Vector3.UP.cross(near).normalized()
	var ground := MeshInstance3D.new()
	ground.mesh = IceFire.mesh("floor")
	_ground = _dress(ground, IceFire.FLOOR, {"span": REACH, "reach": REACH, "gather": 0.01}, -3)
	# The blue half lies on the side of the left hand, whichever way he stands.
	var across := (hand(1) - hand(0)).dot(_side)
	if across < -0.05:
		_side = -_side
	ground.position = Vector3.UP * IceFire.LIFT - near * 0.9
	ground.rotation.y = atan2(near.x, near.z) + (PI if across < -0.05 else 0.0)
	ground.scale = Vector3(REACH, 1.0, REACH)
	add_child(ground)
	# The frost: a cut crystal with splinters round it, one MultiMesh.
	_frost = Node3D.new()
	add_child(_frost)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var bits := 5 if IceFire.lean() else 9
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = IceFire.mesh("spire")
	many.instance_count = bits
	for i in bits:
		var a := TAU * float(i) / float(maxi(bits - 1, 1))
		var way := Vector3.UP if i == bits - 1 else Vector3(cos(a), 0.15 + 0.5 * rng.randf(), sin(a)).normalized()
		var x := way.cross(Vector3(0.3, 0.2, 0.9)).normalized()
		var size := Vector3(0.16, 0.72, 0.16) if i == bits - 1 else Vector3(0.09, rng.randf_range(0.26, 0.44), 0.09)
		many.set_instance_transform(i, Transform3D(Basis(x, way, x.cross(way)) * Basis.from_scale(size), Vector3.ZERO))
		many.set_instance_custom_data(i, Color(0.12 + 0.05 * float(i), 0.6, rng.randf(), 0.0))
	var ice := MultiMeshInstance3D.new()
	ice.multimesh = many
	_mats.append(_dress(ice, IceFire.ICE, {"now": 0.0}, 2))
	_frost.add_child(ice)
	_flame = MeshInstance3D.new()
	_flame.mesh = IceFire.mesh("flame")
	_mats.append(_dress(_flame, IceFire.FLAME, {"bare": 0.0, "speed": 1.1}, 2))
	add_child(_flame)
	if VfxBudget.can_light():
		for c in [Color("4ab4ff"), Color("ff7a1e")]:
			var light := OmniLight3D.new()
			light.light_color = c
			light.omni_range = 4.2
			light.light_energy = 0.0
			light.shadow_enabled = false
			add_child(light)
			_lights.append(light)


func _dress(node: GeometryInstance3D, shader: Shader, params: Dictionary, order: int) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = order
	mat.set_shader_parameter("grain", IceFire.grain())
	for key in params:
		mat.set_shader_parameter(key, params[key])
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 4.0
	return mat


## Where his hand is (0 the left, 1 the right).
func hand(which: int) -> Vector3:
	var skeleton: Skeleton3D = _visual._skeleton if is_instance_valid(_visual) else null
	if is_instance_valid(skeleton):
		for bone in HANDS[which]:
			var i := skeleton.find_bone(bone)
			if i >= 0:
				return skeleton.global_transform * skeleton.get_bone_global_pose(i).origin
	return global_position + Vector3.UP * 1.3 + _side * (0.7 if which == 1 else -0.7)


func _process(delta: float) -> void:
	step(clock + delta)


func step(t: float) -> void:
	clock = t
	var grown := smoothstep(0.0, time * 0.75, t)
	var left := clampf((t - time) / LEAVE, 0.0, 1.0)
	_ground.set_shader_parameter("now", t)
	_ground.set_shader_parameter("gather", maxf(grown * 1.0, 0.01))
	_ground.set_shader_parameter("show", (1.0 - left) * smoothstep(0.0, 0.15, t))
	for mat in _mats:
		mat.set_shader_parameter("now", t)
	# Out of the palms and up; at the release the frost drops to the ground, the flame flies off.
	var rise := smoothstep(time * 0.25, time * 0.85, t)
	var cold := (hand(0) + Vector3.UP * 0.22).lerp(global_position - _side * OUT + Vector3.UP * (HIGH + 0.08 * sin(t * 5.0)), rise)
	var warm := (hand(1) + Vector3.UP * 0.22).lerp(global_position + _side * OUT + Vector3.UP * (HIGH - 0.25 + 0.08 * sin(t * 5.0 + 1.0)), rise)
	_frost.global_position = cold.lerp(cold * Vector3(1, 0, 1), left * left)
	_frost.rotation.y = t * 2.2
	_frost.scale = Vector3.ONE * maxf(0.01, (0.35 + 1.05 * grown) * (1.0 - left))
	_flame.global_position = warm + Vector3.UP * 14.0 * left * left
	_flame.basis = Basis(Vector3.RIGHT, -PI / 2.0) * Basis.from_scale(Vector3.ONE * maxf(0.01, (0.08 + 0.22 * grown) * (1.0 + left * 1.6)))
	for i in _lights.size():
		_lights[i].global_position = [cold, warm][i] + Vector3.UP * 0.15
		_lights[i].light_energy = 2.2 * grown * (1.0 - left)
