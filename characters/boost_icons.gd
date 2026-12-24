class_name BoostIcons
extends RefCounted

const NAME := "BoostIcons"
const CANDY := "candy"
const SANTA := "santa"
const POTION := "potion"

const SPACING := 0.42
const GAP := 0.05

const HALF := 0.17

const PREWARM_USEC := 1500
const SHADER := preload("res://shaders/boost_icon.gdshader")

const SWAY := 0.5

static var _meshes := {}
static var _materials := {}


static func hero_kinds() -> PackedStringArray:
	var out := PackedStringArray()
	if not Game.has_profile:
		return out
	if Candy.left() > 0.0:
		out.append(CANDY)
	if SantaBox.left() > 0.0:
		out.append(SANTA)
	if Game.exp_boost_left() > 0.0:
		out.append(POTION)
	return out


static func world_kinds(i: int, t: float, was := PackedStringArray()) -> PackedStringArray:
	var out := PackedStringArray()
	if i < 0 or i >= WorldPlayers.size():
		return out
	if Candy.ai_on and WorldPlayers.played_minutes(i, t) > WorldPlayers._candy_from(i) and not WorldPlayers.session_at(i, t).is_empty():
		out.append(CANDY)
	if SantaBox.ai_on:
		if SantaBox.prewarm(i, t, Time.get_ticks_usec() + PREWARM_USEC):
			if not SantaBox.ai_running(i, t).is_empty():
				out.append(SANTA)
		elif was.has(SANTA):
			out.append(SANTA)
	if WorldPlayers.halloween_mult(i, t) > 1:
		out.append(POTION)
	return out


static func update_hero(hero: Hero) -> void:
	if is_instance_valid(hero):
		show(hero._name_plate, hero_kinds())


static func update_player(c: Companion, i: int, t: float) -> void:
	if is_instance_valid(c) and is_instance_valid(c._label):
		show(c._label, world_kinds(i, t, shown(c._label)), c._bar)


static func shown(label: Label3D) -> PackedStringArray:
	var row := label.get_node_or_null(NAME) if is_instance_valid(label) else null
	return row.get_meta(&"kinds", PackedStringArray()) if row != null else PackedStringArray()


static func show(label: Label3D, kinds: PackedStringArray, avoid: Node3D = null) -> Node3D:
	if not is_instance_valid(label):
		return null
	var row := label.get_node_or_null(NAME) as Node3D
	if kinds.is_empty():
		if row != null:
			label.remove_child(row)
			row.queue_free()
		return null
	var still := GameSettings.quality == 0
	if row == null:
		row = Node3D.new()
		row.name = NAME
		label.add_child(row)
	if row.get_meta(&"kinds", PackedStringArray()) != kinds or bool(row.get_meta(&"still", false)) != still:
		_fill(row, kinds, still, label.visibility_range_end)
	_place(row, label, avoid)
	return row


static func _fill(row: Node3D, kinds: PackedStringArray, still: bool, range_end: float) -> void:
	for old in row.get_children():
		row.remove_child(old)
		old.queue_free()
	var n := kinds.size()
	for k in n:
		var mi := MeshInstance3D.new()
		mi.name = kinds[k]
		mi.mesh = mesh(kinds[k])
		mi.material_override = material(float(k) - float(n - 1) * 0.5, still, kinds[k] == CANDY)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.visibility_range_end = range_end
		mi.rotation.y = randf() * TAU
		row.add_child(mi)
	row.set_meta(&"kinds", kinds)
	row.set_meta(&"still", still)


static func _place(row: Node3D, label: Label3D, avoid: Node3D) -> void:
	var font: Font = label.font if label.font != null else ThemeDB.fallback_font
	var line_h := (font.get_height(label.font_size) + label.line_spacing) * label.pixel_size
	var top := float(label.text.count("\n") + 1) * line_h * 0.5
	var plate := label.get_node_or_null("CrownPlate") as Node3D
	if plate != null:
		top = maxf(top, plate.position.y + font.get_height(MazeCrown.PLATE_FONT) * label.pixel_size * MazeCrown.PLATE_SCALE * 0.5)
	if is_instance_valid(avoid) and avoid.get_parent() == label.get_parent():
		top = maxf(top, avoid.position.y - label.position.y + (FieldHpBar.HEIGHT + 0.07) * 0.5)
	var s := BattleVfx.text_scale
	row.scale = Vector3.ONE * s
	row.position = Vector3(0, top + (GAP + HALF) * s, 0)


static func material(slot: float, still: bool, sways := false) -> ShaderMaterial:
	var key := "%s|%s|%s" % [slot, still, sways]
	var m: ShaderMaterial = _materials.get(key)
	if m == null:
		m = ShaderMaterial.new()
		m.shader = SHADER
		m.set_shader_parameter(&"slot", slot * SPACING)
		m.set_shader_parameter(&"motion", 0.0 if still else 1.0)
		m.set_shader_parameter(&"sway", SWAY if sways else 0.0)
		_materials[key] = m
	return m


static func mesh(kind: String) -> ArrayMesh:
	var m: ArrayMesh = _meshes.get(kind)
	if m == null:
		var b := _Builder.new()
		match kind:
			SANTA:
				_gift_box(b)
			CANDY:
				_candy(b)
			_:
				_flask(b)
		m = b.commit()
		m.custom_aabb = AABB(Vector3(-SPACING - 0.3, -0.3, -SPACING - 0.3), Vector3(SPACING * 2.0 + 0.6, 0.65, SPACING * 2.0 + 0.6))
		_meshes[kind] = m
	return m


static func _gift_box(b: _Builder) -> void:
	b.phase = 0.35
	var red := Color("e0262e")
	var lid := Color("f23d3a")
	var gold := Color("ffcf3a")
	b.box(Vector3(0, -0.05, 0), Vector3(0.25, 0.2, 0.25), red)
	b.box(Vector3(0, 0.08, 0), Vector3(0.285, 0.07, 0.285), lid)
	b.box(Vector3(0, -0.035, 0), Vector3(0.06, 0.24, 0.262), gold)
	b.box(Vector3(0, -0.035, 0), Vector3(0.262, 0.24, 0.06), gold)
	b.box(Vector3(0, 0.08, 0), Vector3(0.065, 0.078, 0.297), gold)
	b.box(Vector3(0, 0.08, 0), Vector3(0.297, 0.078, 0.065), gold)
	for k in 4:
		var round_y := Basis(Vector3.UP, PI * 0.5 * float(k))
		var loop := round_y * Basis(Vector3.FORWARD, 0.55) * Basis(Vector3.RIGHT, PI * 0.5)
		b.torus(round_y * Vector3(0.056, 0.165, 0), 0.054, 0.016, gold.lightened(0.12) if k % 2 == 0 else gold, loop)
	b.ellipsoid(Vector3(0, 0.14, 0), Vector3(0.036, 0.034, 0.036), gold.darkened(0.08))


static func _candy(b: _Builder) -> void:
	b.phase = 0.0
	var tip := Basis(Vector3.BACK, 0.3)
	var pink := Color("ff4f97")
	var white := Color("fff6fb")
	var wrap := Color("ffd84a")
	var along := tip * Basis(Vector3.BACK, PI * 0.5)
	b.ellipsoid(Vector3.ZERO, Vector3(0.088, 0.105, 0.088), pink, along, 12, 12, [pink, pink, pink, white, pink, pink, pink, pink, pink, white, pink, pink, pink])
	for side in [-1.0, 1.0]:
		var out := tip * Basis(Vector3.BACK, -float(side) * PI * 0.5)
		b.cone(tip * Vector3(float(side) * 0.145, 0, 0), 0.0, 0.07, 0.09, wrap, out)
		b.ellipsoid(tip * Vector3(float(side) * 0.1, 0, 0), Vector3(0.022, 0.03, 0.03), wrap.darkened(0.1), tip)


static func _flask(b: _Builder) -> void:
	b.phase = 0.7
	b.ellipsoid(Vector3(0, -0.05, 0), Vector3(0.11, 0.105, 0.11), Color("ff8a1f"))
	b.cone(Vector3(0, 0.075, 0), 0.042, 0.042, 0.09, Color("d8f0ff"))
	b.torus(Vector3(0, 0.05, 0), 0.046, 0.014, Color("8a3fd6"))
	b.cone(Vector3(0, 0.14, 0), 0.05, 0.046, 0.05, Color("a86b38"))


class _Builder:
	var phase := 0.0
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	func _add(p: Vector3, n: Vector3, xf: Transform3D, nb: Basis, c: Color) -> void:
		verts.append(xf * p)
		normals.append((nb * n).normalized())
		colors.append(c)
	func _color(c: Color) -> Color:
		var l := c.srgb_to_linear()
		return Color(l.r, l.g, l.b, phase)
	func box(at: Vector3, size: Vector3, c: Color, turn := Basis()) -> void:
		var xf := Transform3D(turn * Basis.from_scale(size * 0.5), at)
		var nb := xf.basis.inverse().transposed()
		var col := _color(c)
		for axis in 3:
			for sgn in [-1.0, 1.0]:
				var n := Vector3.ZERO
				n[axis] = sgn
				var u := Vector3.ZERO
				u[(axis + 1) % 3] = 1.0
				var v := Vector3.ZERO
				v[(axis + 2) % 3] = 1.0
				var base := verts.size()
				for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
					_add(n + u * float(q[0]) + v * float(q[1]), n, xf, nb, col)
				index.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	func ellipsoid(at: Vector3, r: Vector3, c: Color, turn := Basis(), seg := 12, rings := 8, bands := []) -> void:
		var xf := Transform3D(turn * Basis.from_scale(r), at)
		var nb := xf.basis.inverse().transposed()
		var col := _color(c)
		var base := verts.size()
		for j in rings + 1:
			if j < bands.size():
				col = _color(bands[j])
			var phi := PI * float(j) / float(rings)
			for i in seg + 1:
				var th := TAU * float(i) / float(seg)
				var p := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
				_add(p, p, xf, nb, col)
		for j in rings:
			for i in seg:
				var a := base + j * (seg + 1) + i
				var d := a + seg + 1
				index.append_array([a, a + 1, d, a + 1, d + 1, d])
	func cone(at: Vector3, r0: float, r1: float, h: float, c: Color, turn := Basis(), seg := 12) -> void:
		var xf := Transform3D(turn, at)
		var nb := xf.basis.inverse().transposed()
		var col := _color(c)
		var slope := (r0 - r1) / h
		var base := verts.size()
		for i in seg + 1:
			var th := TAU * float(i) / float(seg)
			var d := Vector3(cos(th), 0, sin(th))
			var n := (d + Vector3(0, slope, 0)).normalized()
			_add(d * r0 + Vector3(0, -h * 0.5, 0), n, xf, nb, col)
			_add(d * r1 + Vector3(0, h * 0.5, 0), n, xf, nb, col)
		for i in seg:
			var a := base + i * 2
			index.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
		for end in [[-1.0, r0], [1.0, r1]]:
			if float(end[1]) <= 0.0:
				continue
			var y := float(end[0]) * h * 0.5
			var n := Vector3(0, float(end[0]), 0)
			var mid := verts.size()
			_add(Vector3(0, y, 0), n, xf, nb, col)
			for i in seg + 1:
				var th := TAU * float(i) / float(seg)
				_add(Vector3(cos(th) * float(end[1]), y, sin(th) * float(end[1])), n, xf, nb, col)
			for i in seg:
				index.append_array([mid, mid + 1 + i, mid + 2 + i])
	func torus(at: Vector3, big: float, small: float, c: Color, turn := Basis(), seg := 16, sides := 6) -> void:
		var xf := Transform3D(turn, at)
		var nb := xf.basis.inverse().transposed()
		var col := _color(c)
		var base := verts.size()
		for i in seg + 1:
			var th := TAU * float(i) / float(seg)
			var d := Vector3(cos(th), 0, sin(th))
			for j in sides + 1:
				var ph := TAU * float(j) / float(sides)
				var n := d * cos(ph) + Vector3(0, sin(ph), 0)
				_add(d * big + n * small, n, xf, nb, col)
		for i in seg:
			for j in sides:
				var a := base + i * (sides + 1) + j
				var e := a + sides + 1
				index.append_array([a, a + 1, e, a + 1, e + 1, e])
	func commit() -> ArrayMesh:
		for t in range(0, index.size(), 3):
			var a := verts[index[t]]
			var n := normals[index[t]] + normals[index[t + 1]] + normals[index[t + 2]]
			if (verts[index[t + 1]] - a).cross(verts[index[t + 2]] - a).dot(n) > 0.0:
				var k := index[t + 1]
				index[t + 1] = index[t + 2]
				index[t + 2] = k
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = index
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return m
