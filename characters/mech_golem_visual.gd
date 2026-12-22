class_name MechGolemVisual
extends MonsterVisual

const STEEL := Color("b4c0cc")
const PLATE := Color("8c98a6")
const GUNMETAL := Color("4c535e")
const CHROME := Color("e8eef4")
const BRASS := Color("c8923a")
const GOLD := Color("f0b828")
const FIRE := Color("ff9a3a")
const EYE := Color("8ff0ff")
const ELEC := Color("bfe6ff")
const SMOKE := Color("8a8a8e")

const STRIKE := 0.18
const DROP_SECS := 0.45

const TITAN_SCALE := 1.08

const SHORT_SECS := 0.6
const FALL_SECS := 0.8
const LIE_UNTIL := 3.1
const CRUMBLE_SECS := 3.6

const CLIPS := ["attack", "hurt", "die", "punch", "stomp", "rockets"]

const HIT_SHARE := {"punch": 0.45, "stomp": 0.5, "rockets": 0.3}

static var _bake_cache: Dictionary = {}

static var _metals: Dictionary = {}

var _h := 2.3
var _titan := false
var _body: Node3D
var _hips: Node3D
var _torso: Node3D
var _head: Node3D
var _gear: Node3D
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _forearms: Array[Node3D] = []

var _pods: Array[Node3D] = []

var _hit_at := 0.0
var _furnace: MeshInstance3D
var _core_scale := Vector3.ONE
var _fire_mat: StandardMaterial3D
var _eye_mat: StandardMaterial3D
var _phase := 0.0
var _stride := 0.0
var _act := ""
var _act_t := 0.0
var _act_len := 0.0
var _held := false
var _pulse := 0.0
var _enter_t := -1.0
var _landed := false
var _struck := false
var _puff_t := 0.0
var _crumble_t := -1.0
var _broken := false
var _arc_t := 0.0
var _rng := RandomNumberGenerator.new()

var _chunks: Array = []


func setup(_model_path: String, _target_height: float, _hover := 0.0, _tint := Color.WHITE, _skin: Texture2D = null) -> void:
	pass


static func metal(color: Color, metallic := 0.6, roughness := 0.32, glow := 0.1) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%.2f" % [color.to_html(false), metallic, roughness, glow]
	if _metals.has(key):
		return _metals[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	m.metallic_specular = 0.9
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	m.rim_enabled = true
	m.rim = 0.35
	m.rim_tint = 0.3
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	_metals[key] = m
	return MaterialKeeper.keep(m) as StandardMaterial3D


func build(p_height: float, titan := false) -> void:
	_h = maxf(p_height, 0.5)
	_titan = titan
	height = _h
	current = "idle"
	_rng.seed = get_instance_id()
	var steel := metal(STEEL, 0.85, 0.22, 0.06)
	var plate := metal(PLATE, 0.8, 0.28, 0.05)
	var dark := metal(GUNMETAL, 0.7, 0.34, 0.04)
	var chrome := metal(CHROME, 0.95, 0.12, 0.1)
	var rivet := metal(BRASS, 0.7, 0.3, 0.25)
	var edge := metal(GOLD, 0.75, 0.22, 0.4) if titan else chrome
	var gold := metal(GOLD, 0.75, 0.22, 0.4)
	_fire_mat = MeshKit.toon(FIRE, {"emission": 2.4, "unshaded": true}).duplicate()
	_eye_mat = MeshKit.toon(EYE, {"emission": 3.0, "unshaded": true}).duplicate()
	var fire := _fire_mat
	var eye := _eye_mat
	_body = MeshKit.pivot(self, "GolemBody")
	_hips = MeshKit.pivot(_body, "Hips", Vector3(0, 0.36 * _h, 0))
	_p(_hips, MeshKit.box(), dark, Vector3(0, 0, 0), Vector3(0.3, 0.1, 0.18))
	_p(_hips, MeshKit.box(), steel, Vector3(0, 0.035, 0), Vector3(0.33, 0.05, 0.21))
	_p(_hips, MeshKit.box(), edge, Vector3(0, 0.035, 0.106), Vector3(0.2, 0.015, 0.01))
	_p(_hips, MeshKit.box(), plate, Vector3(0, -0.05, 0.095), Vector3(0.12, 0.09, 0.04), Vector3(-8, 0, 0))
	for side in [-1.0, 1.0]:
		var leg := MeshKit.pivot(_hips, "Leg%s" % _sn(side), Vector3(side * 0.11, -0.04, 0) * _h)
		_p(leg, MeshKit.sphere(), dark, Vector3(0, 0, 0), Vector3(0.1, 0.1, 0.1))
		_p(leg, MeshKit.cylinder(), dark, Vector3(0, -0.08, 0), Vector3(0.075, 0.13, 0.075))
		_p(leg, MeshKit.box(), plate, Vector3(side * 0.035, -0.075, 0), Vector3(0.03, 0.1, 0.09))
		_p(leg, MeshKit.cylinder(), chrome, Vector3(0, -0.08, 0.048), Vector3(0.022, 0.13, 0.022))
		_p(leg, MeshKit.sphere(), dark, Vector3(0, -0.155, 0), Vector3(0.09, 0.09, 0.09))
		_p(leg, MeshKit.box(), steel, Vector3(0, -0.15, 0.05), Vector3(0.075, 0.06, 0.03), Vector3(10, 0, 0))
		_p(leg, MeshKit.box(), steel, Vector3(0, -0.23, 0.0), Vector3(0.13, 0.13, 0.13))
		_p(leg, MeshKit.box(), dark, Vector3(0, -0.205, 0.0), Vector3(0.135, 0.012, 0.135))
		for k in 2:
			_p(leg, MeshKit.sphere_low(), rivet, Vector3(-0.035 + 0.07 * float(k), -0.255, 0.066), Vector3.ONE * 0.018)
		_p(leg, MeshKit.cylinder(), dark, Vector3(0, -0.3, 0.0), Vector3(0.09, 0.03, 0.09))
		_p(leg, MeshKit.box(), steel, Vector3(0, -0.315, 0.03), Vector3(0.16, 0.055, 0.22))
		_p(leg, MeshKit.box(), dark, Vector3(0, -0.325, 0.145), Vector3(0.165, 0.04, 0.03))
		_legs.append(leg)
	_torso = MeshKit.pivot(_hips, "Torso", Vector3(0, 0.06, 0) * _h)
	_p(_torso, MeshKit.box(), dark, Vector3(0, 0.05, 0), Vector3(0.22, 0.1, 0.15))
	for side in [-1.0, 1.0]:
		_p(_torso, MeshKit.cylinder(), chrome, Vector3(side * 0.07, 0.06, 0.07), Vector3(0.022, 0.11, 0.022))
	_p(_torso, MeshKit.box(), steel, Vector3(0, 0.235, 0), Vector3(0.42, 0.24, 0.26))
	_p(_torso, MeshKit.box(), edge, Vector3(0, 0.36, 0.0), Vector3(0.43, 0.02, 0.27))
	_p(_torso, MeshKit.box(), edge, Vector3(0, 0.115, 0.0), Vector3(0.4, 0.02, 0.25))
	for side in [-1.0, 1.0]:
		_p(_torso, MeshKit.box(), steel, Vector3(side * 0.105, 0.27, 0.135), Vector3(0.17, 0.11, 0.035), Vector3(-10, side * 8.0, 0))
		_p(_torso, MeshKit.sphere_low(), rivet, Vector3(side * 0.175, 0.31, 0.15), Vector3.ONE * 0.018)
		_p(_torso, MeshKit.sphere_low(), rivet, Vector3(side * 0.175, 0.15, 0.135), Vector3.ONE * 0.018)
		for k in 3:
			_p(_torso, MeshKit.box(), dark, Vector3(side * 0.212, 0.19 + 0.045 * float(k), 0.0), Vector3(0.01, 0.018, 0.17))
	if titan:
		for side in [-1.0, 1.0]:
			_p(_torso, MeshKit.box(), gold, Vector3(side * 0.06, 0.31, 0.156), Vector3(0.13, 0.018, 0.01), Vector3(0, 0, side * 28.0))
	_p(_torso, MeshKit.torus(), chrome, Vector3(0, 0.215, 0.135), Vector3(0.13, 0.1, 0.13), Vector3(90, 0, 0))
	_core_scale = Vector3(0.085, 0.02, 0.085) * _h
	_furnace = MeshKit.part(_torso, MeshKit.cylinder(), fire, Vector3(0, 0.215, 0.14) * _h, _core_scale, Vector3(90, 0, 0), "Furnace")
	_furnace.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_furnace.set_meta(&"live", true)
	_p(_torso, MeshKit.box(), dark, Vector3(0, 0.215, 0.152), Vector3(0.09, 0.01, 0.008))
	_p(_torso, MeshKit.box(), dark, Vector3(0, 0.215, 0.152), Vector3(0.01, 0.09, 0.008))
	_p(_torso, MeshKit.box(), dark, Vector3(0, 0.375, 0.0), Vector3(0.2, 0.04, 0.16))
	_p(_torso, MeshKit.box(), plate, Vector3(0, 0.25, -0.16), Vector3(0.3, 0.2, 0.08))
	for side in [-1.0, 1.0]:
		_p(_torso, MeshKit.cylinder(), steel, Vector3(side * 0.09, 0.4, -0.17), Vector3(0.05, 0.12, 0.05), Vector3(-8, 0, side * 6.0))
		_p(_torso, MeshKit.cylinder(), dark, Vector3(side * 0.095, 0.46, -0.178), Vector3(0.06, 0.02, 0.06), Vector3(-8, 0, side * 6.0))
	_gear = MeshKit.pivot(_torso, "Gear", Vector3(0, 0.25, -0.205) * _h)
	var cog := gold if titan else plate
	_p(_gear, VfxKit.torus_mesh(0.42, 0.5, 20, 4), cog, Vector3.ZERO, Vector3(0.22, 0.22, 0.22), Vector3(90, 0, 0))
	for k in 8:
		var a := TAU * float(k) / 8.0
		_p(_gear, MeshKit.box(), cog, Vector3(cos(a), sin(a), 0) * 0.115, Vector3(0.035, 0.03, 0.025), Vector3(0, 0, rad_to_deg(a)))
	_p(_gear, MeshKit.cylinder(), dark, Vector3.ZERO, Vector3(0.05, 0.03, 0.05), Vector3(90, 0, 0))
	for side in [-1.0, 1.0]:
		var pod := MeshKit.pivot(_torso, "Pod%s" % _sn(side), Vector3(side * 0.2, 0.37, -0.17) * _h)
		_p(pod, MeshKit.box(), plate, Vector3(0, 0.035, 0.02), Vector3(0.1, 0.06, 0.13))
		_p(pod, MeshKit.box(), edge, Vector3(0, 0.067, 0.02), Vector3(0.105, 0.008, 0.135))
		for k in 2:
			var x := -0.024 + 0.048 * float(k)
			_p(pod, MeshKit.cylinder(), dark, Vector3(x, 0.035, 0.088), Vector3(0.03, 0.012, 0.03), Vector3(90, 0, 0))
			_p(pod, MeshKit.sphere_low(), metal(FIRE, 0.3, 0.4, 0.6), Vector3(x, 0.035, 0.095), Vector3.ONE * 0.022)
		_pods.append(pod)
	var pauldron := 1.2 if titan else 1.0
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 0.25, 0.34, 0)
		var tilt := Vector3(0, 0, -side * 14.0)
		_p(_torso, MeshKit.sphere(), dark, at, Vector3(0.11, 0.11, 0.11))
		_p(_torso, MeshKit.box(), steel, at + Vector3(side * 0.025, 0.06, 0), Vector3(0.18, 0.06, 0.21) * pauldron, tilt)
		_p(_torso, MeshKit.box(), plate, at + Vector3(side * 0.06, 0.015, 0), Vector3(0.12, 0.05, 0.19) * pauldron, tilt + Vector3(0, 0, -side * 16.0))
		_p(_torso, MeshKit.box(), edge, at + Vector3(side * 0.03, 0.093 * pauldron, 0), Vector3(0.17, 0.012, 0.215) * pauldron, tilt)
		for k in 2:
			_p(_torso, MeshKit.sphere_low(), rivet, at + Vector3(side * 0.03, 0.095 * pauldron, -0.06 + 0.12 * float(k)), Vector3.ONE * 0.017)
		var arm := MeshKit.pivot(_torso, "Arm%s" % _sn(side), (at + Vector3(side * 0.05, -0.04, 0)) * _h)
		_p(arm, MeshKit.cylinder(), dark, Vector3(side * 0.01, -0.09, 0), Vector3(0.07, 0.15, 0.07))
		_p(arm, MeshKit.box(), steel, Vector3(side * 0.01, -0.045, 0), Vector3(0.1, 0.07, 0.1))
		_p(arm, MeshKit.cylinder(), chrome, Vector3(side * 0.055, -0.1, 0), Vector3(0.02, 0.12, 0.02))
		var fore := MeshKit.pivot(arm, "Forearm%s" % _sn(side), Vector3(side * 0.01, -0.18, 0) * _h)
		_p(fore, MeshKit.sphere(), dark, Vector3.ZERO, Vector3(0.085, 0.085, 0.085))
		_p(fore, MeshKit.box(), steel, Vector3(0, -0.09, 0.01), Vector3(0.125, 0.13, 0.125))
		_p(fore, MeshKit.box(), edge, Vector3(0, -0.035, 0.01), Vector3(0.13, 0.015, 0.13))
		_p(fore, MeshKit.sphere_low(), rivet, Vector3(side * 0.064, -0.09, 0.01), Vector3.ONE * 0.017)
		_p(fore, MeshKit.box(), steel, Vector3(0, -0.21, 0.015), Vector3(0.15, 0.12, 0.15))
		_p(fore, MeshKit.box(), dark, Vector3(0, -0.24, 0.085), Vector3(0.155, 0.03, 0.03))
		_p(fore, MeshKit.box(), dark, Vector3(0, -0.195, 0.085), Vector3(0.155, 0.025, 0.025))
		_arms.append(arm)
		_forearms.append(fore)
	_head = MeshKit.pivot(_torso, "Head", Vector3(0, 0.42, 0.03) * _h)
	_p(_head, MeshKit.cylinder(), dark, Vector3(0, -0.005, 0), Vector3(0.07, 0.04, 0.07))
	_p(_head, MeshKit.box(), steel, Vector3(0, 0.06, 0), Vector3(0.15, 0.12, 0.14))
	_p(_head, MeshKit.box(), plate, Vector3(0, 0.128, -0.005), Vector3(0.125, 0.025, 0.12))
	_p(_head, MeshKit.box(), dark, Vector3(0, 0.07, 0.07), Vector3(0.13, 0.042, 0.012))
	_p(_head, MeshKit.box(), eye, Vector3(0, 0.07, 0.077), Vector3(0.11, 0.016, 0.006))
	for k in 3:
		_p(_head, MeshKit.box(), dark, Vector3(-0.03 + 0.03 * float(k), 0.022, 0.071), Vector3(0.012, 0.03, 0.008))
	for side in [-1.0, 1.0]:
		_p(_head, MeshKit.cylinder(), dark, Vector3(side * 0.078, 0.06, 0), Vector3(0.045, 0.02, 0.045), Vector3(0, 0, 90))
	_p(_head, MeshKit.cylinder(), dark, Vector3(0.045, 0.17, -0.03), Vector3(0.008, 0.06, 0.008))
	_p(_head, MeshKit.sphere_low(), eye, Vector3(0.045, 0.205, -0.03), Vector3.ONE * 0.02)
	if titan:
		_p(_head, MeshKit.prism(), gold, Vector3(0, 0.165, 0.0), Vector3(0.02, 0.07, 0.12))
		for side in [-1.0, 1.0]:
			_p(_head, MeshKit.cone(), gold, Vector3(side * 0.08, 0.125, -0.01), Vector3(0.025, 0.07, 0.025), Vector3(-20, 0, -side * 40.0))
	for node in [_hips, _torso, _head, _gear, _legs[0], _legs[1], _arms[0], _arms[1], _forearms[0], _forearms[1], _pods[0], _pods[1]]:
		_bake(node)
	_head.scale = Vector3.ONE * 1.15
	_enter_t = 0.0
	_pose(0.0)
	set_process(true)


func _p(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, scl: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	return MeshKit.part(parent, mesh, mat, pos * _h, scl * _h, rot)


static func _sn(side: float) -> String:
	return "L" if side < 0.0 else "R"


func _bake(pivot: Node3D) -> void:
	var groups := {}
	var order: Array = []
	for child in pivot.get_children():
		var mi := child as MeshInstance3D
		if mi == null or mi.has_meta(&"live"):
			continue
		var mat := mi.material_override
		if not groups.has(mat):
			groups[mat] = []
			order.append(mat)
		(groups[mat] as Array).append(mi)
	var i := 0
	for mat in order:
		var key := "%.2f|%s|%s|%d" % [_h, "titan" if _titan else "iron", pivot.name, i]
		var mesh: Mesh = _bake_cache.get(key)
		if mesh == null:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for mi in groups[mat]:
				MeshArrays.append(st, (mi as MeshInstance3D).mesh, (mi as MeshInstance3D).transform)
			mesh = st.commit()
			_bake_cache[key] = mesh
		var baked := MeshInstance3D.new()
		baked.name = "Baked%d" % i
		baked.mesh = mesh
		baked.material_override = mat
		var sm := mat as StandardMaterial3D
		var plate: bool = sm != null and sm.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED and sm.albedo_color != BRASS
		baked.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if plate else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(baked)
		for mi in groups[mat]:
			pivot.remove_child(mi)
			(mi as Node).free()
		i += 1


func play(key: String, _speed := 1.0) -> void:
	if _held or _crumble_t >= 0.0 or Time.get_ticks_msec() < busy_until:
		return
	current = key


func action(key: String, lock_ms := 450, _speed := 1.0) -> void:
	if _held or _crumble_t >= 0.0:
		return
	busy_until = Time.get_ticks_msec() + lock_ms
	current = key
	_act = key
	_act_t = 0.0
	_act_len = maxf(float(lock_ms) / 1000.0, 0.3)
	_struck = false
	if not key in CLIPS:
		_act = "attack"
	_hit_at = STRIKE if _act == "attack" else _act_len * float(HIT_SHARE.get(_act, 0.5))


func hold(key: String) -> void:
	_held = true
	current = key
	_act = key
	_act_t = 0.0
	_act_len = 1.0


func flash(_color := Color(1, 1, 1), _duration := 0.16) -> void:
	if _crumble_t < 0.0:
		_pulse = 1.0


func dying() -> bool:
	return _crumble_t >= 0.0


static func of(node: Node) -> MechGolemVisual:
	if node == null or not is_instance_valid(node):
		return null
	if node is MechGolemVisual:
		return node
	for key in ["_visual", "visual"]:
		var v = node.get(key)
		if v is MechGolemVisual:
			return v
	return null


func rocket_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for pod in _pods:
		out.append(pod.global_transform * (Vector3(0, 0.035, 0.11) * _h))
	return out


func fist_point() -> Vector3:
	return _forearms[1].global_transform * (Vector3(0, -0.22, 0.05) * _h)


func crumble() -> float:
	if _crumble_t >= 0.0 or _body == null:
		return CRUMBLE_SECS
	_crumble_t = 0.0
	_held = true
	_act = ""
	_arc_t = 0.0
	var field := _field()
	if field and is_inside_tree():
		var chest := _torso.global_transform * (Vector3(0, 0.25, 0.1) * _h)
		VfxKit.impact_smoke(field, chest, SMOKE, 0.6 * scale_y())
		if VfxBudget.can_decorate(1):
			VfxKit.sparks(field, chest, ELEC, 14, 4.0, 0.45)
	return CRUMBLE_SECS


func scale_y() -> float:
	return global_transform.basis.get_scale().y if is_inside_tree() else 1.0


func _field() -> Node3D:
	var owner_node := get_parent()
	if owner_node == null:
		return null
	return owner_node.get_parent() as Node3D


func _process(delta: float) -> void:
	if _body == null:
		return
	_phase += delta
	_pulse = maxf(0.0, _pulse - delta * 3.0)
	if _crumble_t >= 0.0:
		_crumble(delta)
		return
	_pose(delta)


func _pose(delta: float) -> void:
	var moving := current == "walk" or current == "run"
	if moving:
		_stride += delta * (5.0 if current == "run" else 3.6)
	var swing := sin(_stride) if moving else 0.0
	var breathe := sin(_phase * 1.8)
	var leg_a := deg_to_rad(22.0) * swing
	_legs[0].rotation = Vector3(leg_a, 0, deg_to_rad(-2.0))
	_legs[1].rotation = Vector3(-leg_a, 0, deg_to_rad(2.0))
	var rest := deg_to_rad(10.0) + breathe * 0.02
	_arms[0].rotation = Vector3(-leg_a * 0.9 - 0.1, 0, -rest)
	_arms[1].rotation = Vector3(leg_a * 0.9 - 0.1, 0, rest)
	_forearms[0].rotation = Vector3(deg_to_rad(-18.0), 0, 0)
	_forearms[1].rotation = Vector3(deg_to_rad(-18.0), 0, 0)
	_hips.position.y = 0.36 * _h + (-absf(swing) * 0.025 * _h if moving else breathe * 0.005 * _h)
	_hips.rotation = Vector3(0, sin(_stride) * 0.1 if moving else 0.0, sin(_stride) * 0.04 if moving else 0.0)
	_torso.rotation = Vector3(deg_to_rad(6.0 if moving else 2.0), -sin(_stride) * 0.12 if moving else 0.0, 0)
	_torso.scale = Vector3.ONE * (1.0 + breathe * 0.01 + _pulse * 0.04)
	_head.rotation = Vector3(deg_to_rad(-4.0), sin(_phase * 0.5) * 0.15 if not moving else 0.0, 0)
	for pod in _pods:
		pod.rotation = Vector3.ZERO
	_body.position = Vector3.ZERO
	_body.rotation = Vector3.ZERO
	if _enter_t >= 0.0:
		_enter_t += delta
		_play_enter()
	if _act != "":
		_act_t += delta
		_play_act()
		if _act_t >= _act_len and not _held:
			_act = ""
	_gear.rotation.z += delta * (1.2 + 3.0 * _pulse)
	_fire_mat.emission_energy_multiplier = 2.4 * (0.8 + 0.2 * sin(_phase * 3.1) + _pulse * 1.2)
	_furnace.scale = _core_scale * (1.0 + 0.06 * sin(_phase * 3.1) + 0.2 * _pulse)
	_puff_t -= delta
	if _puff_t <= 0.0:
		_puff_t = 2.2 if not moving else 1.0
		_puff()


func _play_enter() -> void:
	var t := _enter_t
	var fall := clampf(t / DROP_SECS, 0.0, 1.0)
	_body.position.y = 0.8 * _h * (1.0 - fall * fall)
	if fall >= 1.0 and not _landed:
		_landed = true
		_pulse = 1.0
		_land()
	var squash := clampf((t - DROP_SECS) / 0.3, 0.0, 1.0)
	if squash > 0.0 and squash < 1.0:
		var k := sin(squash * PI)
		_hips.position.y -= 0.06 * _h * k
		for i in 2:
			_legs[i].rotation.x -= deg_to_rad(12.0) * k
			_arms[i].rotation.z += (-1.0 if i == 0 else 1.0) * deg_to_rad(30.0) * k
	if squash >= 1.0:
		_enter_t = -1.0


func _land() -> void:
	var field := _field()
	if field == null or not is_inside_tree():
		return
	var at := global_position
	VfxKit.impact_smoke(field, at + Vector3(0, 0.15, 0), Color("eef3f6"), 1.6)
	if VfxBudget.can_decorate(2):
		VfxKit.impact_ring(field, at + Vector3(0, 0.08, 0), GOLD if _titan else STEEL, 0.5 * _h, 0.5)
		VfxKit.sparks(field, at + Vector3(0, 0.3, 0), FIRE, 12, 4.0, 0.5)


func _puff() -> void:
	var field := _field()
	if field == null or not is_inside_tree() or not VfxBudget.can_decorate(1):
		return
	var top := _torso.global_transform * (Vector3(0, 0.5, -0.18) * _h)
	VfxKit.impact_smoke(field, top, SMOKE, 0.4 * scale_y())


func _play_act() -> void:
	var t := _act_t
	match _act:
		"attack":
			var up := smoothstep(0.0, 0.1, t)
			var down := smoothstep(0.1, STRIKE, t)
			var back := smoothstep(STRIKE + 0.06, maxf(_act_len, STRIKE + 0.2), t)
			var lift := up * (1.0 - down)
			var crash := down * (1.0 - back)
			for i in 2:
				var side := -1.0 if i == 0 else 1.0
				_arms[i].rotation.x = lerpf(_arms[i].rotation.x, deg_to_rad(-160.0), lift)
				_arms[i].rotation.x = lerpf(_arms[i].rotation.x, deg_to_rad(-70.0), crash)
				_arms[i].rotation.z = lerpf(_arms[i].rotation.z, -side * deg_to_rad(18.0), maxf(lift, crash))
				_forearms[i].rotation.x = lerpf(_forearms[i].rotation.x, deg_to_rad(-30.0), lift)
				_forearms[i].rotation.x = lerpf(_forearms[i].rotation.x, deg_to_rad(-10.0), crash)
			_torso.rotation.x += deg_to_rad(-12.0) * lift + deg_to_rad(24.0) * crash
			_hips.position.y -= 0.05 * _h * crash
			for i in 2:
				_legs[i].rotation.x += deg_to_rad(-16.0) * crash
			if t >= STRIKE and not _struck:
				_struck = true
				_pulse = 1.0
				_strike_puff()
		"punch":
			_clip_punch(t)
		"stomp":
			_clip_stomp(t)
		"rockets":
			_clip_rockets(t)
		"hurt":
			var k := sin(clampf(t / maxf(_act_len, 0.01), 0.0, 1.0) * PI)
			_torso.rotation.x -= deg_to_rad(10.0) * k
			_head.rotation.x -= deg_to_rad(8.0) * k
		"die":
			var k := smoothstep(0.0, 1.0, t)
			_body.rotation.x = deg_to_rad(-70.0) * k
			_body.position.y = -0.2 * _h * k


func _clip_punch(t: float) -> void:
	var pull := smoothstep(0.0, maxf(_hit_at - 0.08, 0.05), t)
	var drive := smoothstep(_hit_at - 0.08, _hit_at, t)
	var back := smoothstep(lerpf(_hit_at, _act_len, 0.35), _act_len, t)
	var load := pull * (1.0 - drive)
	var punch := drive * (1.0 - back)
	_arms[1].rotation.x = lerpf(lerpf(_arms[1].rotation.x, deg_to_rad(35.0), load), deg_to_rad(-88.0), punch)
	_arms[1].rotation.z = lerpf(_arms[1].rotation.z, deg_to_rad(-6.0), maxf(load, punch))
	_forearms[1].rotation.x = lerpf(lerpf(_forearms[1].rotation.x, deg_to_rad(-80.0), load), 0.0, punch)
	_arms[0].rotation.x = lerpf(_arms[0].rotation.x, deg_to_rad(-40.0), load + punch * 0.5)
	_forearms[0].rotation.x = lerpf(_forearms[0].rotation.x, deg_to_rad(-70.0), maxf(load, punch))
	_torso.rotation.y += 0.35 * load - 0.3 * punch
	_torso.rotation.x += deg_to_rad(10.0) * punch
	_legs[0].rotation.x += deg_to_rad(-14.0) * punch
	_legs[1].rotation.x += deg_to_rad(10.0) * punch
	if t >= _hit_at and not _struck:
		_struck = true
		_pulse = 1.0


func _clip_stomp(t: float) -> void:
	var charge := smoothstep(0.0, maxf(_hit_at - 0.1, 0.05), t)
	var slam := smoothstep(_hit_at - 0.1, _hit_at, t)
	var back := smoothstep(lerpf(_hit_at, _act_len, 0.35), _act_len, t)
	var up := charge * (1.0 - slam)
	var down := slam * (1.0 - back)
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		_arms[i].rotation.z = lerpf(_arms[i].rotation.z, side * deg_to_rad(80.0), up)
		_arms[i].rotation.x = lerpf(_arms[i].rotation.x, deg_to_rad(-25.0), down)
		_arms[i].rotation.z = lerpf(_arms[i].rotation.z, side * deg_to_rad(28.0), down)
		_forearms[i].rotation.x = lerpf(_forearms[i].rotation.x, deg_to_rad(-60.0), up)
		_legs[i].rotation.z += side * deg_to_rad(8.0) * (up + down)
	_torso.rotation.x += deg_to_rad(-8.0) * up + deg_to_rad(18.0) * down
	_hips.position.y -= 0.07 * _h * down
	_pulse = maxf(_pulse, up * 0.8)
	if t >= _hit_at and not _struck:
		_struck = true
		_pulse = 1.0


func _clip_rockets(t: float) -> void:
	var open := smoothstep(0.0, minf(0.2, _hit_at), t) * (1.0 - smoothstep(_act_len * 0.7, _act_len, t))
	var fire := _hit_at
	var kick := smoothstep(fire, fire + 0.06, t) * (1.0 - smoothstep(fire + 0.06, lerpf(fire, _act_len, 0.6), t))
	for pod in _pods:
		pod.rotation.x = deg_to_rad(-55.0) * open
	_torso.rotation.x += deg_to_rad(-6.0) * open - deg_to_rad(6.0) * kick
	_hips.position.y -= 0.03 * _h * open
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		_arms[i].rotation.z = lerpf(_arms[i].rotation.z, side * deg_to_rad(28.0), open)
		_legs[i].rotation.z += side * deg_to_rad(6.0) * open
	if t >= fire and not _struck:
		_struck = true
		_pulse = 1.0


func _strike_puff() -> void:
	var field := _field()
	if field == null or not is_inside_tree() or not VfxBudget.can_decorate(1):
		return
	var at := (_forearms[0].global_position + _forearms[1].global_position) * 0.5
	var fwd := global_transform.basis.z.normalized()
	at = Vector3(at.x, global_position.y + 0.15, at.z) + fwd * 0.2 * _h * scale_y()
	VfxKit.sparks(field, at, FIRE, 8, 4.0, 0.4)


func _crumble(delta: float) -> void:
	_crumble_t += delta
	var t := _crumble_t
	if t < SHORT_SECS:
		_short(delta, t / SHORT_SECS)
		return
	if not _broken:
		_break_apart()
	var lie := t - SHORT_SECS
	for c in _chunks:
		_fall(c, delta, lie)
	if t > LIE_UNTIL:
		var k := smoothstep(LIE_UNTIL, CRUMBLE_SECS, t)
		for c in _chunks:
			var n: Node3D = c.node
			n.position.y = float(c.rest) - k * float(c.rest) * 3.0
			n.scale = Vector3.ONE * (1.0 - 0.75 * k)


func _short(delta: float, k: float) -> void:
	_pose(0.0)
	var jolt := 1.0 - 0.5 * k
	_body.position = Vector3(_rng.randf_range(-1.0, 1.0), 0.0, _rng.randf_range(-1.0, 1.0)) * 0.012 * _h * jolt
	_hips.position.y -= 0.05 * _h * k
	_torso.rotation += Vector3(_rng.randf_range(-0.12, 0.12) + 0.2 * k, _rng.randf_range(-0.1, 0.1), _rng.randf_range(-0.1, 0.1)) * jolt
	_head.rotation += Vector3(_rng.randf_range(-0.3, 0.3) + 0.3 * k, _rng.randf_range(-0.35, 0.35), _rng.randf_range(-0.2, 0.2))
	for i in 2:
		_arms[i].rotation += Vector3(_rng.randf_range(-0.35, 0.35), 0, _rng.randf_range(-0.25, 0.25)) * jolt
		_forearms[i].rotation.x += _rng.randf_range(-0.5, 0.2)
		_legs[i].rotation.x -= 0.25 * k
	var on := 0.15 if _rng.randf() < 0.45 else 1.0
	var life := (1.0 - k) * (1.0 - k)
	_fire_mat.emission_energy_multiplier = 3.0 * on * life
	_eye_mat.emission_energy_multiplier = 3.5 * on * life
	_fire_mat.albedo_color = FIRE.lerp(GUNMETAL, k * (1.0 if on < 0.5 else 0.5))
	_eye_mat.albedo_color = EYE.lerp(GUNMETAL, k * (1.0 if on < 0.5 else 0.5))
	_arc_t -= delta
	if _arc_t <= 0.0:
		_arc_t = 0.15
		_crackle()


func _crackle() -> void:
	var field := _field()
	if field == null or not is_inside_tree():
		return
	var spots: Array[Vector3] = [
		_head.global_transform * (Vector3(0, 0.07, 0.07) * _h),
		_torso.global_transform * (Vector3(0, 0.22, 0.14) * _h),
		_forearms[0].global_transform * (Vector3(0, -0.2, 0) * _h),
		_forearms[1].global_transform * (Vector3(0, -0.2, 0) * _h),
		_legs[0].global_transform * (Vector3(0, -0.2, 0) * _h),
		_legs[1].global_transform * (Vector3(0, -0.2, 0) * _h),
		_torso.global_transform * (Vector3(0, 0.36, 0) * _h),
	]
	var a := _rng.randi_range(0, spots.size() - 1)
	var b := (a + _rng.randi_range(1, spots.size() - 1)) % spots.size()
	VfxArt.painted_lightning(field, spots[a], spots[b], ELEC)
	if VfxBudget.can_decorate(1):
		VfxKit.sparks(field, spots[b], ELEC, 6, 3.0, 0.3)


func _break_apart() -> void:
	_broken = true
	_fire_mat.emission_energy_multiplier = 0.0
	_eye_mat.emission_energy_multiplier = 0.0
	_fire_mat.albedo_color = GUNMETAL
	_eye_mat.albedo_color = GUNMETAL
	_body.position = Vector3.ZERO
	var field := _field()
	if field and is_inside_tree():
		var chest := _torso.global_transform * (Vector3(0, 0.25, 0.1) * _h)
		VfxKit.impact_smoke(field, chest, SMOKE, 0.9 * scale_y())
		if VfxBudget.can_decorate(1):
			VfxKit.sparks(field, chest, ELEC, 16, 5.0, 0.5)
			VfxKit.sparks(field, chest, FIRE, 10, 4.0, 0.45)
	var order: Array[Node3D] = [_forearms[0], _forearms[1], _arms[0], _arms[1], _head, _gear, _legs[0], _legs[1], _torso, _hips]
	for part in order:
		_loosen(part)


func _loosen(part: Node3D) -> void:
	var box := AABB()
	var first := true
	for child in part.get_children():
		var mi := child as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var b: AABB = mi.transform * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	var middle := box.get_center() if not first else Vector3.ZERO
	var at := to_local(part.global_transform * middle)
	var holder := Node3D.new()
	holder.name = "Loose%s" % part.name
	add_child(holder)
	holder.position = at
	part.reparent(holder, true)
	var size := box.size if not first else Vector3.ONE * 0.1 * _h
	var thin := minf(size.x, minf(size.y, size.z))
	var out := Vector2(at.x, at.z)
	if out.length() < 0.05 * _h:
		out = Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.6, 1.0))
	out = out.normalized()
	var big := part == _torso or part == _hips
	var speed := (0.3 if big else _rng.randf_range(0.45, 0.8)) * _h
	var up := (0.6 if big else _rng.randf_range(1.0, 1.5)) * _h
	if part == _legs[0] or part == _legs[1]:
		speed = 0.45 * _h
		up = 0.4 * _h
	var spin := Vector3(_rng.randf_range(-7.0, 7.0), _rng.randf_range(-3.0, 3.0), _rng.randf_range(-7.0, 7.0))
	if big:
		spin = Vector3(_rng.randf_range(-3.0, -2.0) if part == _torso else 1.5, 0.0, _rng.randf_range(-1.0, 1.0))
	_chunks.append({"node": holder, "vel": Vector3(out.x * speed, up, out.y * speed), "spin": spin, "rest": maxf(thin * 0.45, 0.03 * _h), "landed": 0, "big": part == _torso})


func _fall(c: Dictionary, delta: float, _since: float) -> void:
	var n: Node3D = c.node
	if int(c.landed) >= 2:
		return
	var vel: Vector3 = c.vel
	vel.y -= 4.2 * _h * delta
	n.position += vel * delta
	n.rotation += (c.spin as Vector3) * delta
	var rest := float(c.rest)
	if n.position.y <= rest and vel.y < 0.0:
		n.position.y = rest
		c.landed = int(c.landed) + 1
		if int(c.landed) == 1 and vel.y < -0.5 * _h:
			vel = Vector3(vel.x * 0.4, -vel.y * 0.3, vel.z * 0.4)
			c.spin = (c.spin as Vector3) * 0.35
			if bool(c.big):
				_thud(n)
		else:
			vel = Vector3.ZERO
			c.spin = Vector3.ZERO
			c.landed = 2
	c.vel = vel


func _thud(n: Node3D) -> void:
	var field := _field()
	if field == null or not is_inside_tree():
		return
	VfxKit.impact_smoke(field, n.global_position, Color("d8d2c4"), 0.9 * scale_y())
	if VfxBudget.can_decorate(1):
		VfxKit.sparks(field, n.global_position, FIRE, 8, 3.0, 0.35)
