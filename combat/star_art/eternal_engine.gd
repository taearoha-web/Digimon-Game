extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/mechanic_art/mech_fx.gd")
const Meshes := preload("res://combat/mechanic_art/mech_meshes.gd")
const ID := "eternal_engine"
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("8a4a1a")}
const FIRE := {"c_core": Color("fff0b0"), "c_mid": Color("ff7a1a"), "c_edge": Color("8a1a0a")}
const COG_LOOK := {"glow": Color("fff0a0"), "rim": 1.0, "shadow": Color("6a3a10"), "tint": Color("ffe39a"), "ember": Color("ffd25a"), "motion": 0}

const HALO_UP := 1.1
const HALO_R := 0.95
const TILT := 0.22
const COG_SIZE := 0.42
const HALO_NAME := "EternalEngineHalo"


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	_halo(caster, time)
	return AscendSkillArt.buff_telegraph(art, caster, skill, point, time)


static func strike(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> bool:
	if index == 0 and is_instance_valid(parent):
		_start(parent, point)
	return AscendSkillArt.buff_strike(art, parent, skill, point, index, source)


static func _start(parent: Node3D, point: Vector3) -> void:
	var root := K.open(parent, point, 1.8, "EternalEngineStart", point)
	if not root:
		return
	root.rotation = Vector3.ZERO
	var cam := root.toward_camera()
	var back := -cam
	var at := back * 0.6 + Vector3.UP * 1.6
	root.add(Meshes.get_mesh("gear"), K.SOLID, COG_LOOK, at, Vector3.ONE * 1.1, Vector3(0, atan2(back.x, back.z), 0), 0.0, 1.2,
		{"grow": 0.3, "from": 0.2, "fin": 0.05, "fout": 0.4, "rot_curve": [0.0, 0.0, 1.2, 9.0], "rot_axis": Vector3.BACK})
	root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 2, "p1": 16.0, "p2": 0.45, "gain": 0.6}), at + back * 0.1, Vector3.ONE * 3.2, Vector3.ZERO, 0.1, 1.0,
		{"grow": 0.3, "from": 0.3, "yaw_cam": true, "fin": 0.05, "fout": 0.45})
	root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 0.8, "gain": 0.8}), Vector3.UP * 0.08, Vector3.ONE * 3.2, K.FLAT, 0.25, 0.6, {"fin": 0.01})
	var fx := Fx.new(root)
	var side := cam.cross(Vector3.UP).normalized()
	for s in [-1.0, 1.0]:
		fx.jet(back * 0.4 + side * 0.35 * s + Vector3.UP * 1.7, Vector3.UP * 0.8 + back * 0.6 + side * 0.4 * s, 1.8, 0.2, 0.8, 0.5)
	fx.flash(at, 2.0, FIRE, 0.25, 0.3)
	fx.sparks(Vector3.UP * 1.2, 14, GOLD, 0.25, 7.0, 0.55, 0.16, Vector3.UP, 1.0)
	fx.flush()


static func _halo(caster: Node3D, wait: float) -> void:
	if not is_instance_valid(caster) or not caster.is_inside_tree():
		return
	var old := caster.get_node_or_null(HALO_NAME) as Halo
	if old and not old.is_queued_for_deletion():
		old.wait = old.age + wait
		return
	var lean := K.lean()
	if not VfxBudget.can_decorate(3 if lean else 5):
		return
	var halo := Halo.new()
	halo.name = HALO_NAME
	halo.wait = wait
	caster.add_child(halo)
	halo.build(lean)


class Halo extends Node3D:
	const PERIOD := 5.0
	const SPIN := 3.2
	var age := 0.0
	var wait := 0.0
	var shown := 0.0
	var was_on := false
	var _orbit: Node3D
	var _cogs: Array[Node3D] = []
	var _mats: Array[ShaderMaterial] = []
	static func running(unit: Variant) -> bool:
		var list: Array = []
		if unit is Hero:
			list = (unit as Hero)._buffs
		elif unit is Companion:
			list = (unit as Companion)._book.buffs
		elif unit is Rival:
			list = (unit as Rival)._buff_art.buffs
		var now := Time.get_ticks_msec()
		for buff in list:
			if String(buff.get("skill_id", "")) == ID and int(buff.get("until", 0)) > now:
				return true
		return false
	func build(lean: bool) -> void:
		position = Vector3.UP * HALO_UP
		rotation.x = TILT
		_orbit = Node3D.new()
		add_child(_orbit)
		var count := 2 if lean else 3
		for k in count:
			var a := TAU * float(k) / float(count)
			var holder := Node3D.new()
			holder.position = Vector3(sin(a), 0, cos(a)) * HALO_R
			holder.rotation.y = a
			_orbit.add_child(holder)
			var cog := MeshInstance3D.new()
			cog.mesh = Meshes.get_mesh("gear")
			var mat := K.material(K.SOLID, COG_LOOK)
			cog.material_override = mat
			cog.scale = Vector3.ONE * COG_SIZE * (1.0 if k != 1 else 0.75)
			_keep(holder, cog, mat)
			_cogs.append(cog)
		var rim := MeshInstance3D.new()
		rim.mesh = K.mesh("quad")
		var rmat := K.material(K.GLOW, FIRE.merged({"mode": 5, "p1": 28.0, "gain": 0.8, "life": 1000000.0}))
		rim.material_override = rmat
		rim.rotation = Vector3(-PI / 2, 0, 0)
		rim.scale = Vector3.ONE * (HALO_R + 0.1)
		_keep(self, rim, rmat)
		if not lean:
			var glow := MeshInstance3D.new()
			glow.mesh = K.mesh("quad")
			var gmat := K.material(K.GLOW, FIRE.merged({"mode": 0, "billboard": true, "p1": 1.1, "gain": 0.55, "life": 1000000.0}))
			glow.material_override = gmat
			glow.position = Vector3(0, 0.35, -0.35)
			glow.scale = Vector3.ONE * 0.9
			_keep(self, glow, gmat)
		_apply()
	func _keep(holder: Node3D, node: GeometryInstance3D, mat: ShaderMaterial) -> void:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.extra_cull_margin = 2.0
		holder.add_child(node)
		VfxBudget.track_decoration(node)
		_mats.append(mat)
	func _process(delta: float) -> void:
		age += delta
		var on := running(get_parent())
		was_on = was_on or on
		shown = move_toward(shown, 1.0 if on else 0.0, delta * (4.0 if on else 2.5))
		if not on and shown <= 0.0 and (was_on or age > wait + 1.5):
			queue_free()
			return
		_apply()
	func _apply() -> void:
		visible = shown > 0.0
		if _orbit:
			_orbit.rotation.y = age * TAU / PERIOD
		for i in _cogs.size():
			_cogs[i].rotation.z = age * SPIN * (1.0 if i % 2 == 0 else -1.3)
		scale = Vector3.ONE * (0.6 + 0.4 * shown)
		for mat in _mats:
			mat.set_shader_parameter("fade", shown)
			mat.set_shader_parameter("age", age)
