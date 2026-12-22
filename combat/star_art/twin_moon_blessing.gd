extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Meshes := preload("res://combat/lunar_art/moon_meshes.gd")
const ID := "twin_moon_blessing"
const SILVER := {"c_core": Color("ffffff"), "c_mid": Color("b8d0ff"), "c_edge": Color("3a5ab8")}
const VIOLET := {"c_core": Color("f2e8ff"), "c_mid": Color("9a6aff"), "c_edge": Color("2a1070")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("8a4a1a")}
const FULL_LOOK := {"glow": Color("dbe8ff"), "rim": 1.0, "shadow": Color("7a8ac8"), "tint": Color("ffffff"), "ember": Color("f4f8ff"), "motion": 0}
const NEW_LOOK := {"glow": Color("b48aff"), "rim": 2.0, "shadow": Color("06030f"), "tint": Color("2a1f4a"), "ember": Color("3a2a6a"), "motion": 0}

const HALO_UP := 1.55
const HALO_R := 1.05
const TILT := 0.32
const MOON_SIZE := 0.24
const HALO_NAME := "TwinMoonHalo"


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	_halo(caster, time)
	return AscendSkillArt.buff_telegraph(art, caster, skill, point, time)


static func strike(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> bool:
	if index == 0 and is_instance_valid(parent):
		_meet(parent, point)
	return AscendSkillArt.buff_strike(art, parent, skill, point, index, source)


static func _meet(parent: Node3D, point: Vector3) -> void:
	var root := K.open(parent, point, 1.8, "TwinMoonMeet", point)
	if not root:
		return
	root.rotation = Vector3.ZERO
	var cam := root.toward_camera()
	var side := cam.cross(Vector3.UP).normalized()
	var top := Vector3.UP * 3.0
	for s in [1.0, -1.0]:
		var from: Vector3 = side * s * 1.8 + Vector3.UP * 0.8
		var look: Dictionary = FULL_LOOK if s > 0.0 else NEW_LOOK
		root.add(Meshes.get_mesh("moon"), K.SOLID, look, from, Vector3.ONE * 0.45, Vector3.ZERO, 0.0, 0.75,
			{"travel": top - from, "tw": Vector2(0.05, 0.6), "ease": 2, "fin": 0.05, "fout": 0.08, "spin": Vector3(0, 2.0, 0)})
		root.add(K.mesh("quad"), K.GLOW, (SILVER if s > 0.0 else VIOLET).merged({"mode": 0, "billboard": true, "p1": 1.2, "gain": 0.8}), from, Vector3.ONE * 1.1, Vector3.ZERO, 0.0, 0.75,
			{"travel": top - from, "tw": Vector2(0.05, 0.6), "ease": 2, "fin": 0.05, "fout": 0.08})
	root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 1.2, "life": 0.5}), top, Vector3.ONE * 2.4, Vector3.ZERO, 0.6, 0.5, {"fin": 0.01, "fout": 0.35})
	root.add(K.mesh("quad"), K.GLOW, SILVER.merged({"mode": 1, "p1": 1.0, "gain": 0.9}), top, Vector3.ONE * 3.0, Vector3.ZERO, 0.6, 0.6, {"fin": 0.01, "yaw_cam": true})
	root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 0.8, "gain": 0.8}), Vector3.UP * 0.08, Vector3.ONE * 3.2, K.FLAT, 0.65, 0.6, {"fin": 0.01})
	var dust := []
	var data := []
	for k in 16:
		var seed := K.rand(float(k) * 2.7)
		dust.append(K.card(K.scatter(k, 16, 1.6) + Vector3.UP * (1.0 + 2.2 * seed), 0.18 + 0.12 * seed))
		data.append(Color(0.6 + 0.4 * seed, seed, 0, 0))
	root.swarm(K.mesh("quad"), K.GLOW, SILVER.merged({"mode": 10, "billboard": true, "life": 0.9, "drift": Vector3(0, -0.6, 0), "sway": 0.3}), dust.slice(0, 8), data.slice(0, 8), 0.0, 1.7, {"fin": 0.01})
	root.swarm(K.mesh("quad"), K.GLOW, VIOLET.merged({"mode": 10, "billboard": true, "life": 0.9, "drift": Vector3(0, -0.6, 0), "sway": 0.3}), dust.slice(8), data.slice(8), 0.0, 1.7, {"fin": 0.01})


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
	const PERIOD := 4.2
	var age := 0.0
	var wait := 0.0
	var shown := 0.0
	var was_on := false
	var _orbit: Node3D
	var _moons: Array[Node3D] = []
	var _mats: Array[ShaderMaterial] = []
	func build(lean: bool) -> void:
		position = Vector3.UP * HALO_UP
		rotation.x = TILT
		_orbit = Node3D.new()
		add_child(_orbit)
		for k in 2:
			var a := PI * float(k)
			var at := Vector3(sin(a), 0, cos(a)) * HALO_R
			var moon := Node3D.new()
			moon.position = at
			_orbit.add_child(moon)
			_moons.append(moon)
			var body := MeshInstance3D.new()
			body.mesh = Meshes.get_mesh("moon")
			var look: Dictionary = FULL_LOOK if k == 0 else NEW_LOOK
			var mat := K.material(K.SOLID, look)
			body.material_override = mat
			body.scale = Vector3.ONE * MOON_SIZE
			_keep(moon, body, mat)
			if lean and k == 1:
				continue
			var glow := MeshInstance3D.new()
			glow.mesh = K.mesh("quad")
			var gmat := K.material(K.GLOW, (SILVER if k == 0 else VIOLET).merged({"mode": 0, "billboard": true, "p1": 1.1, "gain": 0.75, "life": 1000000.0}))
			glow.material_override = gmat
			glow.scale = Vector3.ONE * MOON_SIZE * 2.6
			_keep(moon, glow, gmat)
		var rim := MeshInstance3D.new()
		rim.mesh = K.mesh("quad")
		var rmat := K.material(K.GLOW, GOLD.merged({"mode": 5, "p1": 32.0, "gain": 0.8, "life": 1000000.0}))
		rim.material_override = rmat
		rim.rotation = Vector3(-PI / 2, 0, 0)
		rim.scale = Vector3.ONE * (HALO_R + 0.05)
		_keep(self, rim, rmat)
		_apply()
	func _keep(holder: Node3D, node: GeometryInstance3D, mat: ShaderMaterial) -> void:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.extra_cull_margin = 2.0
		holder.add_child(node)
		VfxBudget.track_decoration(node)
		_mats.append(mat)
	func _process(delta: float) -> void:
		age += delta
		var on := LunarPhase.both(get_parent())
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
		for i in _moons.size():
			_moons[i].rotation.y = -age * TAU / PERIOD
			_moons[i].position.y = sin(age * 2.3 + PI * float(i)) * 0.06
		scale = Vector3.ONE * (0.6 + 0.4 * shown)
		for mat in _mats:
			mat.set_shader_parameter("fade", shown)
			mat.set_shader_parameter("age", age)
