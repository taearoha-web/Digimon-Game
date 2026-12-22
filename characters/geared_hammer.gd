class_name GearedHammer
extends RefCounted

const KIND := "hammer"

const TIERS := [
	[Color("7e858e"), Color("c0904a"), Color("ff8a3a"), Color("7a5030")],
	[Color("98a0aa"), Color("b8873a"), Color("ff9a40"), Color("4a3428")],
	[Color("7c9cb6"), Color("c89a3a"), Color("ffb04a"), Color("2e3c58")],
	[Color("a4a8b4"), Color("d8b048"), Color("ffc060"), Color("6a2a3a")],
	[Color("4a3634"), Color("d0602e"), Color("ff5a1a"), Color("2a1816")],
	[Color("86aac8"), Color("4a8ac8"), Color("8ae8ff"), Color("2a3a5a")],
	[Color("4e4262"), Color("9a7ad0"), Color("b88aff"), Color("1a1424")],
	[Color("bca880"), Color("e0b850"), Color("ffe080"), Color("6a4a2e")],
	[Color("7a88a6"), Color("3a4aa0"), Color("9ad8ff"), Color("1a2040")],
	[Color("c49a52"), Color("b86a2a"), Color("ff9a2a"), Color("5a2a14")],
]

const HEAD_Y := 1.42
const HEAD_LENGTH := 0.7
const HEAD_DIAMETER := 0.36

const POMMEL_Y := -0.36
const HANDLE_TOP := 1.2
const HANDLE := 0.078

const SUPPORT := 0.5

const HEAD := Vector3(0.0, HEAD_Y, 0.0)

const ICON_ROTATION := Vector3(0, 24, -30)

static var _meshes := {}


static func is_look(look: String) -> bool:
	return StarGearData.kind_from_look(look) == KIND


static func palette(look: String) -> Array:
	if look.begins_with("star_"):
		var stars := StarGearData.stars_from_look(look)
		var p := StarGearData.palette(stars, "mechanic")
		return [Color("646c78").lerp(p.edge, 0.15), p.metal, (p.gem as Color).lerp(Color("ff9a3a"), 0.6), p.dark, 0.6 + float(stars) / 400.0]
	if look.begins_with("divine_"):
		return [Color("9aa0ac"), Color("ffc83a"), Color("ff8a20"), Color("3a2414"), 1.0]
	if look.begins_with("set_"):
		var s: Dictionary = SetGearData.PALETTES.get("mechanic", SetGearData.PALETTES.warrior)
		return [Color("6e7682"), s.metal, s.gem, s.cloth, 0.9]
	if look.begins_with("sky_"):
		var k := Star350Gear.palette("mechanic")
		return [Color("7890aa"), k.metal, k.glow, k.dark, 0.9]
	if look.begins_with("dragon_"):
		return [DragonGearData.JADE_LIGHT, DragonGearData.GOLD, DragonGearData.GLOW, DragonGearData.JADE_DEEP, 0.9]
	if look.begins_with("heaven_"):
		return [Color("c0b08a"), Star500Gear.GOLD, Color("ffa848"), Star500Gear.JADE_DEEP, 1.1]
	var tier := clampi(int(look.rsplit("_", true, 1)[-1]), 0, TIERS.size() - 1)
	var row: Array = TIERS[tier]
	return [row[0], row[1], row[2], row[3], 0.5 if tier >= 3 else 0.3]


static func grade(look: String) -> int:
	if look.begins_with("divine_") or look.begins_with("dragon_") or look.begins_with("set_") or look.begins_with("heaven_") or look.begins_with("sky_"):
		return 3
	if look.begins_with("star_"):
		return 2 if StarGearData.stars_from_look(look) < 150 else 3
	var tier := int(look.rsplit("_", true, 1)[-1])
	return 0 if tier < 3 else (1 if tier < 6 else (2 if tier < 9 else 3))


static func _cyl() -> Mesh:
	if not _meshes.has("cyl"):
		var m := CylinderMesh.new()
		m.top_radius = 0.5
		m.bottom_radius = 0.5
		m.height = 1.0
		m.radial_segments = 10
		m.rings = 0
		_meshes["cyl"] = m
	return _meshes["cyl"]


static func _ball() -> Mesh:
	if not _meshes.has("ball"):
		var m := SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = 8
		m.rings = 4
		_meshes["ball"] = m
	return _meshes["ball"]


static func _cone() -> Mesh:
	if not _meshes.has("cone"):
		var m := CylinderMesh.new()
		m.top_radius = 0.0
		m.bottom_radius = 0.5
		m.height = 1.0
		m.radial_segments = 8
		m.rings = 0
		_meshes["cone"] = m
	return _meshes["cone"]


static func gear_mesh(teeth: int, hole := 0.0, depth := 0.2) -> ArrayMesh:
	var key := "gear|%d|%.3f|%.3f" % [teeth, hole, depth]
	if _meshes.has(key):
		return _meshes[key]
	var outer: Array[Vector2] = []
	var step := TAU / float(teeth)
	var root_r := 1.0 - depth
	for i in teeth:
		var a := step * float(i)
		for f in [[0.0, root_r], [0.2, 1.0], [0.5, 1.0], [0.7, root_r]]:
			var t := a + step * float(f[0])
			outer.append(Vector2(cos(t), sin(t)) * float(f[1]))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := outer.size()
	for i in n:
		var p0 := outer[i]
		var p1 := outer[(i + 1) % n]
		var i0 := p0.normalized() * hole
		var i1 := p1.normalized() * hole
		for face: float in [1.0, -1.0]:
			var z := 0.5 * face
			var a3 := Vector3(p0.x, p0.y, z)
			var b3 := Vector3(p1.x, p1.y, z)
			var c3 := Vector3(i1.x, i1.y, z)
			var d3 := Vector3(i0.x, i0.y, z)
			_tri(st, a3, b3, c3, Vector3(0, 0, face))
			if hole > 0.0:
				_tri(st, a3, c3, d3, Vector3(0, 0, face))
		var mid := (p0 + p1) * 0.5
		var out := Vector3(p1.y - p0.y, p0.x - p1.x, 0.0)
		if out.dot(Vector3(mid.x, mid.y, 0.0)) < 0.0:
			out = -out
		_quad(st, Vector3(p0.x, p0.y, 0.5), Vector3(p1.x, p1.y, 0.5), Vector3(p1.x, p1.y, -0.5), Vector3(p0.x, p0.y, -0.5), out)
	st.index()
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, out: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1.0e-12:
		return
	if n.dot(out) > 0.0:
		var swap := b
		b = c
		c = swap
	for p in [a, b, c]:
		st.set_normal(out.normalized())
		st.add_vertex(p)


static func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, out: Vector3) -> void:
	_tri(st, p0, p1, p2, out)
	_tri(st, p0, p2, p3, out)


static func _add(out: Array, mesh: Mesh, color: Color, pos: Vector3, size: Vector3, rot := Vector3.ZERO, light := 0.0) -> void:
	out.append([mesh, color, pos, size, rot, light])


static func _gear(out: Array, at: Vector3, r: float, thick: float, teeth: int, color: Color, hub: Color, core: Color, glow: float) -> void:
	_add(out, gear_mesh(teeth, 0.62, 0.22), color, at, Vector3(r, r, thick))
	var spokes := 4 if teeth < 12 else 6
	for k in spokes:
		var a := 180.0 * float(k) / float(spokes)
		_add(out, MeshKit.box(), color.darkened(0.08), at, Vector3(r * 1.3, r * 0.16, thick * 0.8), Vector3(0, 0, a))
	_add(out, _cyl(), hub, at, Vector3(r * 0.42, thick * 1.5, r * 0.42), Vector3(90, 0, 0))
	if glow > 0.0:
		_add(out, _ball(), core, at, Vector3(r * 0.26, r * 0.26, thick * 1.8), Vector3.ZERO, glow)


static func parts(head: Color, accent: Color, glow_color: Color, handle: Color, glow: float, g: int, halo := true) -> Array:
	var out := []
	var dark := handle.darkened(0.35)
	var brass := accent
	var length := HEAD_LENGTH + 0.05 * float(g)
	var dia := HEAD_DIAMETER + 0.03 * float(g)
	var hy := HEAD_Y
	var steel_dark := head.darkened(0.28)
	_add(out, _cyl(), handle, Vector3(0, (POMMEL_Y + HANDLE_TOP) * 0.5, 0), Vector3(HANDLE, HANDLE_TOP - POMMEL_Y, HANDLE))
	for centre: float in [0.0, SUPPORT]:
		_add(out, _cyl(), handle.lerp(Color("5a3420"), 0.5).darkened(0.1), Vector3(0, centre, 0), Vector3(HANDLE * 1.22, 0.27, HANDLE * 1.22))
		for k: float in [-1.0, 1.0]:
			_add(out, _cyl(), dark, Vector3(0, centre + k * 0.13, 0), Vector3(HANDLE * 1.42, 0.035, HANDLE * 1.42))
	for y: float in [0.27, 0.86]:
		_add(out, _cyl(), steel_dark, Vector3(0, y, 0), Vector3(HANDLE * 1.35, 0.045, HANDLE * 1.35))
	_add(out, gear_mesh(8, 0.0, 0.24), brass, Vector3(0, POMMEL_Y, 0), Vector3(0.085, 0.085, 0.05), Vector3(90, 0, 0))
	_add(out, _ball(), steel_dark, Vector3(0, POMMEL_Y - 0.035, 0), Vector3(0.08, 0.07, 0.08))
	_add(out, _cyl(), brass, Vector3(0, HANDLE_TOP - 0.02, 0), Vector3(0.13, 0.14, 0.13))
	_add(out, _cyl(), brass.darkened(0.2), Vector3(0, HANDLE_TOP - 0.1, 0), Vector3(0.15, 0.035, 0.15))
	for side: float in [-1.0, 1.0]:
		_add(out, MeshKit.box(), steel_dark, Vector3(0, HANDLE_TOP + 0.04, side * 0.07), Vector3(0.07, 0.22, 0.025))
	var housing := length * 0.4
	_add(out, MeshKit.box(), head.darkened(0.1), Vector3(0, hy, 0), Vector3(housing, dia * 1.04, dia * 0.86))
	for side: float in [-1.0, 1.0]:
		_add(out, MeshKit.box(), brass, Vector3(side * housing * 0.5, hy, 0), Vector3(0.035, dia * 1.12, dia * 0.94))
		for k: float in [-1.0, 1.0]:
			_add(out, MeshKit.box(), brass.lightened(0.25), Vector3(side * housing * 0.32, hy + dia * 0.52, k * dia * 0.3), Vector3.ONE * 0.035, Vector3(0, 45, 0))
		var block := (length * 0.5 - housing * 0.5) - 0.07
		var bx := side * (housing * 0.5 + block * 0.5)
		_add(out, _cyl(), head, Vector3(bx, hy, 0), Vector3(dia * 0.9, block, dia * 0.9), Vector3(0, 0, 90))
		var face_x := side * (length * 0.5 - 0.055)
		_add(out, _cyl(), head.lightened(0.08), Vector3(face_x, hy, 0), Vector3(dia * 1.3, 0.11, dia * 1.3), Vector3(0, 0, 90))
		_add(out, _cyl(), steel_dark, Vector3(face_x - side * 0.06, hy, 0), Vector3(dia * 1.16, 0.04, dia * 1.16), Vector3(0, 0, 90))
		_add(out, _cyl(), steel_dark.lightened(0.12), Vector3(face_x + side * 0.055, hy, 0), Vector3(dia * 1.0, 0.02, dia * 1.0), Vector3(0, 0, 90))
	var gear_r := dia * (0.5 + 0.03 * float(g))
	var teeth := 10 if g < 2 else 12
	for side: float in [-1.0, 1.0]:
		var at := Vector3(0, hy, side * dia * 0.46)
		_gear(out, at, gear_r, 0.05, teeth, brass, steel_dark, glow_color, (0.7 + glow) if g >= 1 else 0.0)
		if g == 0:
			_add(out, _ball(), steel_dark, at, Vector3(gear_r * 0.3, gear_r * 0.3, 0.08))
	if g >= 1:
		for side: float in [-1.0, 1.0]:
			var px := side * length * 0.16
			_add(out, _cyl(), steel_dark, Vector3(px, hy + dia * 0.52 + 0.05, 0), Vector3(0.1, length * 0.26, 0.1), Vector3(0, 0, 90))
			_add(out, _cyl(), head.lightened(0.35), Vector3(px + side * length * 0.17, hy + dia * 0.52 + 0.05, 0), Vector3(0.045, length * 0.14, 0.045), Vector3(0, 0, 90))
			_add(out, MeshKit.box(), brass, Vector3(px - side * length * 0.1, hy + dia * 0.52 + 0.02, 0), Vector3(0.05, 0.07, 0.07))
		_add(out, _cyl(), brass, Vector3(0, HANDLE_TOP - 0.05, 0.085), Vector3(0.1, 0.03, 0.1), Vector3(90, 0, 0))
		_add(out, _cyl(), glow_color.lerp(Color.WHITE, 0.45), Vector3(0, HANDLE_TOP - 0.05, 0.1), Vector3(0.075, 0.012, 0.075), Vector3(90, 0, 0), 0.6 + glow * 0.5)
		_add(out, MeshKit.box(), dark, Vector3(0.012, HANDLE_TOP - 0.04, 0.108), Vector3(0.008, 0.035, 0.006), Vector3(0, 0, -35))
	if g >= 2:
		for side: float in [-1.0, 1.0]:
			var fx := side * (length * 0.5 + 0.005)
			_add(out, _cyl(), glow_color, Vector3(fx, hy, 0), Vector3(dia * 0.7, 0.02, dia * 0.7), Vector3(0, 0, 90), 0.8 + glow)
			for k in 3:
				_add(out, MeshKit.box(), steel_dark, Vector3(fx + side * 0.012, hy + (float(k) - 1.0) * dia * 0.2, 0), Vector3(0.025, 0.04, dia * 0.68))
		_add(out, _cyl(), steel_dark, Vector3(-length * 0.3, hy + dia * 0.4 + 0.1, -dia * 0.3), Vector3(0.075, 0.2, 0.075))
		_add(out, _cyl(), brass, Vector3(-length * 0.3, hy + dia * 0.4 + 0.2, -dia * 0.3), Vector3(0.1, 0.04, 0.1))
	if g >= 3:
		if halo:
			_add(out, gear_mesh(16, 0.86, 0.14), brass.lerp(glow_color, 0.45), Vector3(0, hy, -0.01), Vector3(dia * 1.55, dia * 1.55, 0.03), Vector3.ZERO, 0.45 + glow * 0.4)
		for side: float in [-1.0, 1.0]:
			var fx := side * (length * 0.5 + 0.02)
			for k in 4:
				var a := TAU * float(k) / 4.0 + PI / 4.0
				_add(out, _cone(), head.lightened(0.25), Vector3(fx + side * 0.03, hy + cos(a) * dia * 0.46, sin(a) * dia * 0.46), Vector3(0.07, 0.11, 0.07), Vector3(0, 0, -90.0 * side))
		_add(out, _cyl(), steel_dark, Vector3(length * 0.3, hy + dia * 0.4 + 0.07, -dia * 0.3), Vector3(0.06, 0.14, 0.06))
		_add(out, _ball(), glow_color.lerp(Color.WHITE, 0.5), Vector3(length * 0.3, hy + dia * 0.4 + 0.16, -dia * 0.3), Vector3.ONE * 0.05, Vector3.ZERO, 0.8 + glow)
	return out


static func look_parts(look: String) -> Array:
	var p := palette(look)
	return parts(p[0], p[1], p[2], p[3], p[4], grade(look))


static func build(look: String) -> Node3D:
	if ChaturGearArt.is_look(look):
		return ChaturGearArt.build(look)
	var top := Node3D.new()
	top.name = look
	if look.begins_with("dragon_"):
		return DragonGearArt.build(look)
	var root := Node3D.new()
	root.name = "Hammer"
	top.add_child(root)
	for part in look_parts(look):
		var opts := {}
		if float(part[5]) > 0.0:
			opts["emission"] = float(part[5])
		var mi := MeshKit.part(root, part[0], MeshKit.toon(part[1], opts), part[2], part[3], part[4])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	MeshMerge.merge(top, "hammer|" + look)
	return top


static func into(b: Dictionary, head: Color, accent: Color, glow_color: Color, handle: Color, g: int) -> void:
	for part in parts(head, accent, glow_color, handle, 1.0, g, false):
		StarGearArt._part(b, part[0], part[1], part[2], part[3], part[4], float(part[5]) > 0.0)


static func emblem(b: Dictionary, at: Vector3, r: float, color: Color, core := Color(0, 0, 0, 0), deep := 0.0, teeth := 10) -> void:
	var d := deep if deep > 0.0 else r * 0.25
	StarGearArt._part(b, gear_mesh(teeth, 0.5, 0.24), color, at, Vector3(r, r, d))
	StarGearArt._part(b, MeshKit.cylinder(), color.darkened(0.25), at, Vector3(r * 0.55, d * 0.8, r * 0.55), Vector3(90, 0, 0))
	if core.a > 0.0:
		StarGearArt._part(b, MeshKit.sphere_low(), core, at + Vector3(0, 0, d * 0.3), Vector3(r * 0.4, r * 0.4, d), Vector3.ZERO, true)


static func all_looks() -> Array[String]:
	var out: Array[String] = []
	for i in TIERS.size():
		out.append("%s_%d" % [KIND, i])
	return out
