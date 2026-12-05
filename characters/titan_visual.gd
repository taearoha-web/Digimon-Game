class_name TitanVisual
extends MonsterVisual
## ★500 buff: covenant_of_beasts (พันธสัญญาไททัน) — the Titan's body, sculpted in code: a
## guardian colossus of warm sandstone armoured in carved basalt plates trimmed with gold,
## jade rune lines (the summoner's energy) burning along its limbs, a heart crystal in its
## chest, a crowned and horned head with glowing eyes under an angry brow, square stone
## fists, and a gold-and-jade halo turning at its back. Built at [param height] metres (the
## Summon's size scales the whole node).
##
## Cheap for phones: every limb's static parts are baked into one mesh per material (about
## 40 draws for the whole giant, no spirit overlay; see [method _bake]), the baked meshes are
## cached for the next Titan, and only the big stone surfaces cast shadows.
##
## Motion, all procedural: it rises out of the ground in a burst of dust and rubble, then
## flexes (the entrance); idle breathes, the runes pulse and pebbles hover round its feet;
## walk / run stride heavily; attack is an overhead two-fist slam whose fists strike the
## ground at 0.42 s, when the Summon's strike (AscendBuffsB.titan_slam) lands; hurt rocks
## it; [method crumble] breaks it apart when the covenant ends.

const SAND := Color("d2a463")
const SAND_DARK := Color("9c6b3c")
const BASALT := Color("4a3f5a")
const GOLD := Color("f2c24e")
const DUST := Color("e0c79a")
## When the fists strike the ground in the slam (the Summon's legend strike lands at 0.42 s).
const SLAM_HIT := 0.42
## The entrance: rising out of the ground, then the flex.
const RISE_SECS := 1.2
const FLEX_SECS := 0.7
const CRUMBLE_SECS := 1.1

## The baked limb meshes, shared by every Titan of one size and colour.
static var _bake_cache: Dictionary = {}

var _jade := Color("8af05a")
var _h := 6.4
var _body: Node3D
var _hips: Node3D
var _torso: Node3D
var _head: Node3D
var _legs: Array[Node3D] = []
var _shins: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _forearms: Array[Node3D] = []
var _halo: Node3D
var _core: MeshInstance3D
var _pebbles: Array[MeshInstance3D] = []
## This Titan's own glowing materials (they pulse, flare on a hit and die out at the end).
var _rune_mat: StandardMaterial3D
var _glow_mat: StandardMaterial3D
var _phase := 0.0
var _stride := 0.0
var _act := ""
var _act_t := 0.0
var _act_len := 0.0
var _held := false
var _pulse := 0.0
var _enter_t := -1.0
var _slam_dust := false
var _burst_done := false
var _crumble_t := -1.0
var _chunks: Array = []


func setup(_model_path: String, _target_height: float, _hover := 0.0, _tint := Color.WHITE, _skin: Texture2D = null) -> void:
	pass


## Sculpts the colossus [param p_height] metres tall, its runes in [param color] (its jade).
func build(p_height: float, color: Color) -> void:
	_h = maxf(p_height, 1.0)
	_jade = color
	height = _h
	current = "idle"
	var sand := MeshKit.toon(SAND, {"rim": true})
	var sand_dark := MeshKit.toon(SAND_DARK)
	var basalt := MeshKit.toon(BASALT, {"rim": true})
	var gold := MeshKit.toon(GOLD, {"emission": 0.3, "rim": true})
	_rune_mat = MeshKit.toon(_jade, {"emission": 1.4}).duplicate()
	_glow_mat = MeshKit.toon(_jade.lerp(Color.WHITE, 0.4), {"emission": 3.2, "unshaded": true}).duplicate()
	var rune := _rune_mat
	var glow := _glow_mat
	_body = MeshKit.pivot(self, "TitanBody")
	_hips = MeshKit.pivot(_body, "Hips", Vector3(0, 0.40 * _h, 0))
	# -- The pelvis: a stone girdle, a gold-buckled basalt belt and carved tassets.
	_p(_hips, MeshKit.sphere(), sand_dark, Vector3(0, 0.0, 0), Vector3(0.30, 0.15, 0.22))
	_p(_hips, MeshKit.cylinder(), basalt, Vector3(0, 0.035, 0), Vector3(0.32, 0.055, 0.245))
	_p(_hips, MeshKit.box(), gold, Vector3(0, 0.035, 0.122), Vector3(0.075, 0.065, 0.025))
	_p(_hips, MeshKit.box(), rune, Vector3(0, 0.035, 0.136), Vector3(0.03, 0.03, 0.01), Vector3(0, 0, 45))
	_p(_hips, MeshKit.box(), basalt, Vector3(0, -0.055, 0.11), Vector3(0.13, 0.11, 0.03), Vector3(-10, 0, 0))
	_p(_hips, MeshKit.box(), gold, Vector3(0, -0.108, 0.12), Vector3(0.135, 0.014, 0.035), Vector3(-10, 0, 0))
	for side in [-1.0, 1.0]:
		_p(_hips, MeshKit.box(), basalt, Vector3(side * 0.135, -0.045, 0.05), Vector3(0.09, 0.10, 0.03), Vector3(-6, side * 50.0, side * 8.0))
	# -- Legs: a thigh with a carved cuisse, a knee guard, a greaved shin and a broad foot.
	for side in [-1.0, 1.0]:
		var leg := MeshKit.pivot(_hips, "Leg%s" % _sn(side), Vector3(side * 0.095, -0.03, 0) * _h)
		_p(leg, MeshKit.capsule(), sand, Vector3(0, -0.085, 0), Vector3(0.15, 0.105, 0.15))
		_p(leg, MeshKit.box(), basalt, Vector3(side * 0.01, -0.075, 0.062), Vector3(0.125, 0.11, 0.04), Vector3(-6, 0, 0))
		_p(leg, MeshKit.box(), rune, Vector3(side * 0.01, -0.075, 0.084), Vector3(0.012, 0.085, 0.01), Vector3(-6, 0, 0))
		_p(leg, MeshKit.sphere(), basalt, Vector3(0, -0.165, 0.045), Vector3(0.11, 0.09, 0.075))
		_p(leg, MeshKit.box(), gold, Vector3(0, -0.165, 0.083), Vector3(0.035, 0.035, 0.012), Vector3(0, 0, 45))
		var shin := MeshKit.pivot(leg, "Shin%s" % _sn(side), Vector3(0, -0.17, 0) * _h)
		_p(shin, MeshKit.capsule(), sand, Vector3(0, -0.075, 0), Vector3(0.135, 0.085, 0.135))
		_p(shin, MeshKit.box(), basalt, Vector3(0, -0.075, 0.045), Vector3(0.145, 0.12, 0.07), Vector3(4, 0, 0))
		_p(shin, MeshKit.box(), rune, Vector3(0, -0.07, 0.082), Vector3(0.012, 0.09, 0.01), Vector3(4, 0, 0))
		_p(shin, MeshKit.cylinder(), gold, Vector3(0, -0.14, 0), Vector3(0.155, 0.018, 0.155))
		_p(shin, MeshKit.box(), sand_dark, Vector3(0, -0.175, 0.03), Vector3(0.17, 0.055, 0.23))
		_p(shin, MeshKit.box(), basalt, Vector3(0, -0.172, 0.14), Vector3(0.175, 0.05, 0.05))
		_p(shin, MeshKit.box(), gold, Vector3(0, -0.147, 0.14), Vector3(0.18, 0.012, 0.055))
		_legs.append(leg)
		_shins.append(shin)
	# -- The torso: a narrow carved waist under a barrel chest of stone and basalt plate.
	_torso = MeshKit.pivot(_hips, "Torso", Vector3(0, 0.05, 0) * _h)
	_p(_torso, MeshKit.sphere(), sand, Vector3(0, 0.07, 0), Vector3(0.25, 0.20, 0.18))
	for k in 2:
		_p(_torso, MeshKit.box(), sand_dark, Vector3(0, 0.035 + 0.055 * float(k), 0.08), Vector3(0.13 - 0.01 * float(k), 0.045, 0.03))
	_p(_torso, MeshKit.sphere(), sand, Vector3(0, 0.235, -0.005), Vector3(0.50, 0.30, 0.29))
	_p(_torso, MeshKit.box(), basalt, Vector3(0, 0.25, -0.12), Vector3(0.40, 0.24, 0.08))
	for side in [-1.0, 1.0]:
		var rot := Vector3(-12, side * 14.0, side * 8.0)
		_p(_torso, MeshKit.box(), basalt, Vector3(side * 0.105, 0.265, 0.115), Vector3(0.19, 0.14, 0.05), rot)
		_p(_torso, MeshKit.box(), gold, Vector3(side * 0.105, 0.197, 0.128), Vector3(0.195, 0.016, 0.055), rot)
		_p(_torso, MeshKit.box(), gold, Vector3(side * 0.012, 0.268, 0.142), Vector3(0.016, 0.14, 0.04), Vector3(-12, 0, 0))
		# Jade veins running down from the heart into the waist.
		_p(_torso, MeshKit.box(), rune, Vector3(side * 0.05, 0.13, 0.115), Vector3(0.012, 0.11, 0.012), Vector3(-15, 0, side * 22.0))
	_p(_torso, MeshKit.torus(), gold, Vector3(0, 0.265, 0.15), Vector3(0.13, 0.13, 0.13), Vector3(90, 0, 0))
	_core = MeshKit.part(_torso, MeshKit.box(), glow, Vector3(0, 0.265, 0.155) * _h, _core_scale(1.0), Vector3(0, 0, 45), "HeartCrystal")
	_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_core.set_meta(&"live", true)
	_p(_torso, MeshKit.torus(), gold, Vector3(0, 0.395, 0.0), Vector3(0.22, 0.12, 0.2))
	# -- Shoulders: domed basalt pauldrons with gold rims and crest fins; the arms hang below.
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 0.27, 0.33, 0)
		var tilt := Vector3(0, 0, -side * 16.0)
		_p(_torso, MeshKit.sphere(), sand, at + Vector3(side * 0.01, -0.01, 0), Vector3(0.19, 0.17, 0.19))
		_p(_torso, MeshKit.hemisphere(), basalt, at + Vector3(side * 0.025, 0.02, 0), Vector3(0.28, 0.26, 0.27), tilt)
		_p(_torso, MeshKit.torus(), gold, at + Vector3(side * 0.025, 0.02, 0), Vector3(0.275, 0.09, 0.265), tilt)
		_p(_torso, MeshKit.prism(), gold, at + Vector3(side * 0.045, 0.10, 0), Vector3(0.035, 0.09, 0.2), tilt)
		_p(_torso, MeshKit.box(), rune, at + Vector3(side * 0.075, 0.06, 0.0), Vector3(0.012, 0.012, 0.2), tilt)
		var arm := MeshKit.pivot(_torso, "Arm%s" % _sn(side), (at + Vector3(side * 0.05, -0.04, 0)) * _h)
		_p(arm, MeshKit.capsule(), sand, Vector3(side * 0.005, -0.10, 0), Vector3(0.135, 0.105, 0.135))
		_p(arm, MeshKit.cylinder(), gold, Vector3(side * 0.005, -0.06, 0), Vector3(0.145, 0.02, 0.145))
		var fore := MeshKit.pivot(arm, "Forearm%s" % _sn(side), Vector3(side * 0.008, -0.20, 0) * _h)
		_p(fore, MeshKit.sphere(), basalt, Vector3(0, 0, 0), Vector3(0.12, 0.11, 0.12))
		_p(fore, MeshKit.capsule(), sand, Vector3(0, -0.09, 0.005), Vector3(0.15, 0.09, 0.15))
		_p(fore, MeshKit.box(), basalt, Vector3(0, -0.105, 0.005), Vector3(0.175, 0.12, 0.175))
		_p(fore, MeshKit.box(), gold, Vector3(0, -0.04, 0.005), Vector3(0.185, 0.018, 0.185))
		_p(fore, MeshKit.box(), gold, Vector3(0, -0.168, 0.005), Vector3(0.185, 0.018, 0.185))
		_p(fore, MeshKit.box(), rune, Vector3(0, -0.105, 0.094), Vector3(0.012, 0.09, 0.01))
		_p(fore, MeshKit.box(), rune, Vector3(side * 0.089, -0.105, 0.005), Vector3(0.01, 0.09, 0.012))
		# The fist: a palm block, a basalt knuckle row bound in gold, and the thumb.
		_p(fore, MeshKit.box(), sand, Vector3(0, -0.235, 0.01), Vector3(0.15, 0.12, 0.15))
		_p(fore, MeshKit.box(), sand_dark, Vector3(0, -0.29, 0.035), Vector3(0.155, 0.06, 0.12))
		_p(fore, MeshKit.box(), gold, Vector3(0, -0.262, 0.04), Vector3(0.16, 0.014, 0.125))
		_p(fore, MeshKit.box(), sand_dark, Vector3(-side * 0.075, -0.23, 0.06), Vector3(0.045, 0.08, 0.055), Vector3(0, 0, side * 12.0))
		_arms.append(arm)
		_forearms.append(fore)
	# -- The head: square-jawed, helmed in basalt, an angry brow over glowing eyes, a gold
	# crown of three spikes and two horns sweeping back.
	_head = MeshKit.pivot(_torso, "Head", Vector3(0, 0.415, 0.03) * _h)
	_p(_head, MeshKit.cylinder(), sand_dark, Vector3(0, 0.0, -0.01), Vector3(0.11, 0.06, 0.11))
	_p(_head, MeshKit.sphere(), sand, Vector3(0, 0.07, 0), Vector3(0.145, 0.15, 0.145))
	_p(_head, MeshKit.box(), sand, Vector3(0, 0.025, 0.035), Vector3(0.115, 0.06, 0.09))
	_p(_head, MeshKit.hemisphere(), basalt, Vector3(0, 0.085, -0.005), Vector3(0.162, 0.17, 0.162))
	_p(_head, MeshKit.box(), basalt, Vector3(0, 0.025, 0.08), Vector3(0.05, 0.008, 0.01))
	for side in [-1.0, 1.0]:
		_p(_head, MeshKit.box(), basalt, Vector3(side * 0.034, 0.093, 0.07), Vector3(0.068, 0.024, 0.04), Vector3(8, 0, side * 16.0))
		_p(_head, MeshKit.box(), glow, Vector3(side * 0.033, 0.072, 0.074), Vector3(0.036, 0.016, 0.01), Vector3(0, 0, side * 10.0))
		_p(_head, MeshKit.cone(), basalt, Vector3(side * 0.075, 0.15, -0.025), Vector3(0.045, 0.15, 0.05), Vector3(-30, 0, -side * 38.0))
		_p(_head, MeshKit.cone(), gold, Vector3(side * 0.115, 0.205, -0.06), Vector3(0.022, 0.05, 0.024), Vector3(-30, 0, -side * 38.0))
		_p(_head, MeshKit.prism(), gold, Vector3(side * 0.045, 0.14, 0.06), Vector3(0.028, 0.055, 0.014), Vector3(-10, side * 30.0, 0))
	_p(_head, MeshKit.cylinder(), gold, Vector3(0, 0.112, 0.0), Vector3(0.168, 0.026, 0.168))
	_p(_head, MeshKit.prism(), gold, Vector3(0, 0.16, 0.07), Vector3(0.036, 0.085, 0.016), Vector3(-10, 0, 0))
	_p(_head, MeshKit.box(), rune, Vector3(0, 0.13, 0.08), Vector3(0.022, 0.022, 0.01), Vector3(-10, 0, 45))
	# -- The halo at its back: a gold ring, a jade ring and six rune glyphs, turning slowly.
	_halo = MeshKit.pivot(_torso, "Halo", Vector3(0, 0.36, -0.2) * _h)
	_p(_halo, VfxKit.torus_mesh(0.44, 0.5, 32, 6), gold, Vector3.ZERO, Vector3(0.52, 0.52, 0.52), Vector3(90, 0, 0))
	_p(_halo, VfxKit.torus_mesh(0.46, 0.5, 32, 4), rune, Vector3.ZERO, Vector3(0.42, 0.42, 0.42), Vector3(90, 0, 0))
	for k in 6:
		var a := TAU * float(k) / 6.0
		_p(_halo, MeshKit.prism(), rune, Vector3(cos(a), sin(a), 0) * 0.26, Vector3(0.03, 0.05, 0.012), Vector3(0, 0, rad_to_deg(a) - 90.0))
	# -- Pebbles hovering round its feet (the earth answering it).
	for k in 4:
		var a := TAU * (float(k) + 0.3) / 4.0
		var pebble := MeshKit.part(self, MeshKit.sphere_low(), basalt if k % 2 == 0 else sand_dark, Vector3(cos(a) * 0.26, 0.05, sin(a) * 0.22) * _h, Vector3(0.05, 0.04, 0.045) * _h * (1.0 - 0.15 * float(k % 3)), Vector3(k * 37, k * 53, 0))
		pebble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_pebbles.append(pebble)
	for node in [_hips, _torso, _head, _halo, _legs[0], _legs[1], _shins[0], _shins[1], _arms[0], _arms[1], _forearms[0], _forearms[1]]:
		_bake(node)
	# A touch more head: it reads as a face from the battle camera.
	_head.scale = Vector3.ONE * 1.15
	_enter_t = 0.0
	_pose(0.0)
	set_process(true)


## A part at fractions of the height ([param pos], [param scl]) under [param parent].
func _p(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, scl: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	return MeshKit.part(parent, mesh, mat, pos * _h, scl * _h, rot)


static func _sn(side: float) -> String:
	return "L" if side < 0.0 else "R"


func _core_scale(k: float) -> Vector3:
	return Vector3(0.06, 0.06, 0.035) * _h * k


## Merges [param pivot]'s own static parts into one mesh per material (one draw each).
## The stone casts shadows, the trim and the glow do not. The meshes are cached by size,
## colour, limb and material, so the next Titan builds no geometry.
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
		var key := "%.2f|%s|%s|%d" % [_h, _jade.to_html(), pivot.name, i]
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
		var stone: bool = mat is StandardMaterial3D and not (mat as StandardMaterial3D).emission_enabled
		baked.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if stone else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	_slam_dust = false


func hold(key: String) -> void:
	_held = true
	current = key
	_act = key
	_act_t = 0.0
	_act_len = 1.0


## A hit shows as a flare of the runes and a jolt of the body.
func flash(_color := Color(1, 1, 1), _duration := 0.16) -> void:
	_pulse = 1.0


## The covenant ends: the runes die out and the colossus breaks apart and sinks into the
## ground. Returns how long it takes (the Summon frees itself after that).
func crumble() -> float:
	if _crumble_t >= 0.0 or _body == null:
		return CRUMBLE_SECS
	_crumble_t = 0.0
	_held = true
	_act = ""
	var rng := RandomNumberGenerator.new()
	rng.seed = get_instance_id()
	for node in [_head, _arms[0], _arms[1], _forearms[0], _forearms[1], _halo, _shins[0], _shins[1]]:
		var n := node as Node3D
		var out := Vector3(signf(n.position.x) if absf(n.position.x) > 0.01 else rng.randf_range(-1.0, 1.0), rng.randf_range(0.4, 1.0), rng.randf_range(-0.3, 0.6))
		_chunks.append({"node": n, "vel": out * _h * 0.12, "spin": Vector3(rng.randf_range(-2.5, 2.5), rng.randf_range(-1.5, 1.5), rng.randf_range(-2.5, 2.5))})
	var field := _field()
	if field and VfxBudget.can_decorate(2):
		var at := global_position
		VfxKit.impact_smoke(field, at + Vector3(0, 0.2 * _h * scale_y(), 0), DUST, 2.2 * scale_y())
		VfxKit.sparks(field, at + Vector3(0, 0.45 * _h * scale_y(), 0), _jade, 26, 4.5, 0.9)
		_rubble(field, at, 6, 0.9, scale_y())
	return CRUMBLE_SECS


## The node's own height scale (the Summon / SummonMob grows its creature).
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


## The pose of this frame: rest, stride, breath, then the entrance or a clip on top.
func _pose(delta: float) -> void:
	var moving := current == "walk" or current == "run"
	if moving:
		_stride += delta * (4.2 if current == "run" else 3.0)
	var swing := sin(_stride) if moving else 0.0
	var breathe := sin(_phase * 1.5)
	var leg_a := deg_to_rad(24.0) * swing
	_legs[0].rotation = Vector3(leg_a, 0, deg_to_rad(-3.0))
	_legs[1].rotation = Vector3(-leg_a, 0, deg_to_rad(3.0))
	_shins[0].rotation.x = maxf(0.0, -sin(_stride + 0.9)) * deg_to_rad(30.0) if moving else 0.0
	_shins[1].rotation.x = maxf(0.0, sin(_stride + 0.9)) * deg_to_rad(30.0) if moving else 0.0
	var rest := deg_to_rad(13.0) + breathe * 0.015
	_arms[0].rotation = Vector3(-leg_a * 0.8 - 0.08, 0, -rest)
	_arms[1].rotation = Vector3(leg_a * 0.8 - 0.08, 0, rest)
	_forearms[0].rotation = Vector3(deg_to_rad(-22.0), 0, deg_to_rad(4.0))
	_forearms[1].rotation = Vector3(deg_to_rad(-22.0), 0, deg_to_rad(-4.0))
	_hips.position.y = 0.40 * _h + (-absf(swing) * 0.02 * _h if moving else breathe * 0.004 * _h)
	_hips.rotation = Vector3(0, sin(_stride) * 0.08 if moving else 0.0, 0)
	_torso.rotation = Vector3(deg_to_rad(8.0 if moving else 4.0), -sin(_stride) * 0.1 if moving else 0.0, 0)
	_torso.scale = Vector3(1.0 + breathe * 0.012, 1.0 + breathe * 0.008, 1.0 + breathe * 0.012) * (1.0 + _pulse * 0.03)
	_head.rotation = Vector3(deg_to_rad(-6.0) - breathe * 0.02, sin(_phase * 0.4) * 0.12 if not moving else 0.0, 0)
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
	_halo.rotation.z += delta * 0.5
	var glow_k := 0.75 + 0.25 * sin(_phase * 2.4) + _pulse * 1.2
	_rune_mat.emission_energy_multiplier = 1.4 * glow_k
	_glow_mat.emission_energy_multiplier = 3.2 * (0.85 + 0.15 * sin(_phase * 2.4) + _pulse)
	_core.scale = _core_scale(1.0 + 0.1 * sin(_phase * 3.0) + 0.45 * _pulse)
	for k in _pebbles.size():
		var a := _phase * 0.5 + TAU * float(k) / float(_pebbles.size())
		var p := _pebbles[k]
		p.position = Vector3(cos(a) * 0.27 * _h, (0.035 + 0.025 * sin(_phase * 1.7 + float(k) * 1.9)) * _h, sin(a) * 0.23 * _h)
		p.rotation.y += delta * 0.8


## The entrance: up out of the ground in a burst (stone shaking), then a flex with the
## fists out and the chest thrown back.
func _play_enter() -> void:
	var t := _enter_t
	if not _burst_done:
		_burst_done = true
		_burst()
	var rise := clampf(t / RISE_SECS, 0.0, 1.0)
	var eased := 1.0 - pow(1.0 - rise, 2.0)
	_body.position.y = -0.85 * _h * (1.0 - eased)
	_body.position.x = sin(t * 47.0) * 0.012 * _h * (1.0 - rise)
	_body.rotation.x = deg_to_rad(14.0) * (1.0 - eased)
	# Clawing up: the arms reach forward while it rises.
	var claw := 1.0 - smoothstep(0.55, 1.0, rise)
	for i in 2:
		_arms[i].rotation.x = lerpf(_arms[i].rotation.x, deg_to_rad(-70.0), claw)
	var f := clampf((t - RISE_SECS) / FLEX_SECS, 0.0, 1.0)
	if f > 0.0:
		var k := sin(f * PI)
		for i in 2:
			var side := -1.0 if i == 0 else 1.0
			_arms[i].rotation.z += side * deg_to_rad(42.0) * k
			_arms[i].rotation.x += deg_to_rad(-35.0) * k
			_forearms[i].rotation.x += deg_to_rad(-75.0) * k
		_torso.rotation.x -= deg_to_rad(12.0) * k
		_head.rotation.x -= deg_to_rad(14.0) * k
		_pulse = maxf(_pulse, 0.6 * k)
	if f >= 1.0:
		_enter_t = -1.0


## Dust, jade sparks and rubble thrown up where it breaks out of the ground.
func _burst() -> void:
	var field := _field()
	if field == null or not is_inside_tree():
		return
	# (The Summon is still growing in: the burst is drawn at the Titan's full size.)
	var at := global_position
	VfxKit.impact_smoke(field, at + Vector3(0, 0.15, 0), DUST, 2.4)
	if VfxBudget.can_decorate(2):
		VfxKit.impact_ring(field, at + Vector3(0, 0.08, 0), _jade, 0.32 * _h, 0.6)
		_rubble(field, at, 8, 1.2, 1.0)


## [param count] rocks flung out of the ground at [param at] that tumble and fall.
func _rubble(field: Node3D, at: Vector3, count: int, life: float, s: float) -> void:
	var mats := [MeshKit.toon(SAND_DARK), MeshKit.toon(BASALT)]
	for k in count:
		var a := TAU * (float(k) + randf() * 0.5) / float(count)
		var rock := MeshKit.part(field, MeshKit.sphere_low(), mats[k % 2], at + Vector3(cos(a), 0.2, sin(a)) * 0.12 * _h * s, Vector3(0.05, 0.04, 0.045) * _h * s * randf_range(0.6, 1.1), Vector3(randf() * 90.0, randf() * 90.0, 0))
		rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var out := Vector3(cos(a), 0, sin(a)) * randf_range(0.28, 0.45) * _h * s
		var top := at + out * 0.55 + Vector3(0, randf_range(0.2, 0.35) * _h * s, 0)
		var tw := rock.create_tween()
		tw.tween_property(rock, "global_position", top, life * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(rock, "global_position", at + out + Vector3(0, 0.05, 0), life * 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(rock, "scale", Vector3.ONE * 0.01, life * 0.25)
		tw.tween_callback(rock.queue_free)
		rock.create_tween().tween_property(rock, "rotation", rock.rotation + Vector3(5, 3, 4), life)


## The one-shot clips: the two-fisted slam, the hurt rock, the fall.
func _play_act() -> void:
	var t := _act_t
	match _act:
		"attack":
			# Wind up over 0.28 s (fists raised together over the head, leaning back), crash
			# down to strike the ground at SLAM_HIT, hold the crouch, then rise by the end.
			var up := smoothstep(0.0, 0.28, t)
			var down := smoothstep(0.28, SLAM_HIT, t)
			var back := smoothstep(SLAM_HIT + 0.12, maxf(_act_len, SLAM_HIT + 0.3), t)
			var lift := up * (1.0 - down)
			var crash := down * (1.0 - back)
			for i in 2:
				var side := -1.0 if i == 0 else 1.0
				_arms[i].rotation.x = lerpf(_arms[i].rotation.x, deg_to_rad(-152.0), lift)
				_arms[i].rotation.x = lerpf(_arms[i].rotation.x, deg_to_rad(-62.0), crash)
				_arms[i].rotation.z = lerpf(_arms[i].rotation.z, -side * deg_to_rad(16.0), maxf(lift, crash))
				_forearms[i].rotation.x = lerpf(_forearms[i].rotation.x, deg_to_rad(-38.0), lift)
				_forearms[i].rotation.x = lerpf(_forearms[i].rotation.x, deg_to_rad(-8.0), crash)
				_forearms[i].rotation.z = lerpf(_forearms[i].rotation.z, -side * deg_to_rad(10.0), maxf(lift, crash))
			_torso.rotation.x += deg_to_rad(-14.0) * lift + deg_to_rad(30.0) * crash
			_head.rotation.x += deg_to_rad(-10.0) * lift + deg_to_rad(-16.0) * crash
			_hips.position.y += 0.01 * _h * lift - 0.07 * _h * crash
			_hips.rotation.x = deg_to_rad(6.0) * crash
			for i in 2:
				_legs[i].rotation.x += deg_to_rad(-26.0) * crash
				_shins[i].rotation.x += deg_to_rad(36.0) * crash
			_pulse = maxf(_pulse, 0.5 * lift)
			if t >= SLAM_HIT and not _slam_dust:
				_slam_dust = true
				_pulse = 1.0
				_fist_dust()
		"hurt":
			var k := sin(clampf(t / maxf(_act_len, 0.01), 0.0, 1.0) * PI)
			_torso.rotation.x -= deg_to_rad(10.0) * k
			_head.rotation.x -= deg_to_rad(8.0) * k
		"die":
			var k := smoothstep(0.0, 1.0, t)
			_body.rotation.x = deg_to_rad(-70.0) * k
			_body.position.y = -0.25 * _h * k


## Dust where the fists strike the ground (the shockwave itself is the slam's own).
func _fist_dust() -> void:
	var field := _field()
	if field == null or not is_inside_tree() or not VfxBudget.can_decorate(1):
		return
	var at := (_forearms[0].global_position + _forearms[1].global_position) * 0.5
	var fwd := global_transform.basis.z.normalized()
	at = Vector3(at.x, global_position.y + 0.15, at.z) + fwd * 0.12 * _h * scale_y()
	VfxKit.impact_smoke(field, at, DUST, 1.6 * scale_y())


## The break-up: the runes go dark, the limbs tumble off and the body sinks.
func _crumble(delta: float) -> void:
	_crumble_t += delta
	var k := clampf(_crumble_t / CRUMBLE_SECS, 0.0, 1.0)
	var fade := 1.0 - k
	_rune_mat.emission_energy_multiplier = 1.4 * fade * fade
	_rune_mat.albedo_color = _jade.lerp(BASALT, k)
	_glow_mat.albedo_color = _jade.lerp(Color.WHITE, 0.4).lerp(BASALT, k)
	_glow_mat.emission_energy_multiplier = 3.2 * fade * fade
	for c in _chunks:
		var n: Node3D = c.node
		var vel: Vector3 = c.vel
		vel.y -= 0.9 * _h * delta
		c.vel = vel
		n.position += vel * delta
		n.rotation += (c.spin as Vector3) * delta
	_body.position.y = -0.55 * _h * k * k
	_body.position.x = sin(_crumble_t * 40.0) * 0.01 * _h * fade
	_body.rotation.x = deg_to_rad(10.0) * k
	var shrink := 1.0 - 0.6 * smoothstep(0.55, 1.0, k)
	_body.scale = Vector3.ONE * shrink
	for p in _pebbles:
		p.position.y -= delta * 0.2 * _h
