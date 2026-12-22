class_name LunarMoonSigil
extends Node3D

const AT := Vector3(-0.56, 1.8, -0.3)
const RADIUS := 0.15
const BOB := 0.045
const MOTES := 3

static var _disc: ArrayMesh
static var _halves: Array[ArrayMesh] = []
static var _ring: ArrayMesh
static var _mote: ArrayMesh

var side := LunarPhase.FULL
var _visual: Node3D
var _time := 0.0
var _poll := 0.0
var _unit: WeakRef
var _pivot: Node3D
var _halo: MeshInstance3D
var _left: MeshInstance3D
var _right: MeshInstance3D
var _rim: MeshInstance3D
var _seas: Array[MeshInstance3D] = []
var _motes: Array[MeshInstance3D] = []


static func _fan(from: float, to: float, segments: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segments:
		var a := lerpf(from, to, float(i) / float(segments))
		var b := lerpf(from, to, float(i + 1) / float(segments))
		for p in [Vector3.ZERO, Vector3(cos(b), sin(b), 0), Vector3(cos(a), sin(a), 0)]:
			st.set_normal(Vector3.BACK)
			st.add_vertex(p)
	return st.commit()


static func disc_mesh() -> ArrayMesh:
	if _disc == null:
		_disc = _fan(0.0, TAU, 32)
	return _disc


static func half_meshes() -> Array[ArrayMesh]:
	if _halves.is_empty():
		_halves.append(_fan(PI * 0.5, PI * 1.5, 16))
		_halves.append(_fan(-PI * 0.5, PI * 0.5, 16))
	return _halves


static func ring_mesh() -> ArrayMesh:
	if _ring == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := 36
		for i in n:
			var a := TAU * float(i) / float(n)
			var b := TAU * float(i + 1) / float(n)
			var o0 := Vector3(cos(a), sin(a), 0)
			var o1 := Vector3(cos(b), sin(b), 0)
			for p in [o0 * 0.86, o1, o0, o0 * 0.86, o1 * 0.86, o1]:
				st.set_normal(Vector3.BACK)
				st.add_vertex(p)
		_ring = st.commit()
	return _ring


static func mote_mesh() -> ArrayMesh:
	if _mote == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 4:
			var a := TAU * float(k) / 4.0
			var tip := Vector3(cos(a), sin(a), 0)
			var l := Vector3(cos(a + 0.6), sin(a + 0.6), 0) * 0.28
			var r := Vector3(cos(a - 0.6), sin(a - 0.6), 0) * 0.28
			for p in [Vector3.ZERO, tip, l, Vector3.ZERO, r, tip]:
				st.set_normal(Vector3.BACK)
				st.add_vertex(p)
		_mote = st.commit()
	return _mote


static func _material(color: Color, priority := 0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.render_priority = priority
	return mat


func _piece(mesh: Mesh, size: float, offset := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.scale = Vector3.ONE * size
	mi.position = offset
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.set_meta(&"no_outline", true)
	_pivot.add_child(mi)
	return mi


func setup(visual: Node3D) -> void:
	name = "LunarMoonSigil"
	_visual = visual
	position = AT
	_pivot = Node3D.new()
	_pivot.name = "Moon"
	add_child(_pivot)
	_halo = _piece(disc_mesh(), RADIUS * 1.6, Vector3(0, 0, -0.004))
	_left = _piece(half_meshes()[0], RADIUS)
	_right = _piece(half_meshes()[1], RADIUS)
	for sea in [[Vector3(-0.32, 0.28, 0), 0.26], [Vector3(0.3, -0.12, 0), 0.34], [Vector3(-0.12, -0.42, 0), 0.18]]:
		_seas.append(_piece(disc_mesh(), RADIUS * float(sea[1]), (sea[0] as Vector3) * RADIUS + Vector3(0, 0, 0.003)))
	_rim = _piece(ring_mesh(), RADIUS * 1.08, Vector3(0, 0, 0.006))
	for i in MOTES:
		_motes.append(_piece(mote_mesh(), 0.035, Vector3(0, 0, 0.009)))
	set_side(side, true)


func set_side(to: int, force := false) -> void:
	if to == side and not force:
		return
	side = clampi(to, LunarPhase.FULL, LunarPhase.BOTH)
	if _pivot == null:
		return
	var colors: Array = LunarPhase.COLORS[side]
	var silver := Color("f4f8ff")
	var night := Color("1a1040")
	var left := silver if side != LunarPhase.NEW else night
	var right := night if side != LunarPhase.FULL else silver
	_halo.material_override = _material(Color(colors[0], 0.28 if side != LunarPhase.NEW else 0.2), 0)
	_left.material_override = _material(left, 1)
	_right.material_override = _material(right, 1)
	for i in _seas.size():
		var sea := _seas[i]
		sea.visible = side == LunarPhase.FULL or (side == LunarPhase.BOTH and sea.position.x < 0.0)
		sea.material_override = _material(Color("c4d0ea"), 2)
	var rim_color: Color = {LunarPhase.FULL: Color("dbe8ff"), LunarPhase.NEW: Color("b89aff"), LunarPhase.BOTH: Color("ffd860")}[side]
	_rim.material_override = _material(rim_color, 3)
	_rim.scale = Vector3.ONE * RADIUS * (1.1 if side == LunarPhase.NEW else 1.06)
	for mote in _motes:
		mote.material_override = _material(colors[1], 4)


func _owner_unit() -> Node:
	if _unit != null:
		return _unit.get_ref() as Node
	var node: Node = get_parent()
	while node != null:
		if node is Hero or node is Companion or node is Rival:
			_unit = weakref(node)
			return node
		node = node.get_parent()
	return null


func _process(delta: float) -> void:
	var far := bool(_visual.get("_far")) if is_instance_valid(_visual) else false
	if visible == far:
		visible = not far
	if far or _pivot == null:
		return
	_time += delta
	_poll -= delta
	if _poll <= 0.0:
		_poll = 0.5
		var unit := _owner_unit()
		if unit != null:
			set_side(LunarPhase.shown(unit))
	_pivot.position.y = sin(_time * 1.6) * BOB
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		_pivot.global_basis = cam.global_basis.orthonormalized()
	_halo.scale = Vector3.ONE * RADIUS * (1.6 + 0.08 * sin(_time * 2.2))
	for i in _motes.size():
		var a := _time * 1.1 + TAU * float(i) / float(_motes.size())
		_motes[i].position = Vector3(cos(a) * RADIUS * 1.55, sin(a) * RADIUS * 1.55 * 0.55, 0.009)
		_motes[i].scale = Vector3.ONE * (0.03 + 0.012 * sin(_time * 3.0 + float(i) * 2.0))
