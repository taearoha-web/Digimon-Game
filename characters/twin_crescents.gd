class_name TwinCrescents
extends RefCounted

const KIND := "crescent"

const TIERS := [
	[Color("b9c2cc"), Color("6a4a3a"), Color("b8d4ff")],
	[Color("cdd5de"), Color("4a3a5a"), Color("c8dcff")],
	[Color("c4e2ff"), Color("3a4a8a"), Color("a8e8ff")],
	[Color("e8ecf4"), Color("c8a040"), Color("dbe8ff")],
	[Color("f4e2d8"), Color("b8402e"), Color("ff9a6a")],
	[Color("dcf4ff"), Color("3a7ac0"), Color("9ae8ff")],
	[Color("a898c8"), Color("2a1a40"), Color("b88aff")],
	[Color("fff8ea"), Color("e0b850"), Color("fff2b0")],
	[Color("e4ecff"), Color("2a3a8a"), Color("9ad8ff")],
	[Color("f6f8ff"), Color("d8b048"), Color("c8b0ff")],
]

const SIZE := 1.45

const RADIUS := 0.24
const CENTRE := Vector3(0.04, 0.0, 0.0)
const SWEEP := 112.0
const WIDTH := 0.36
const THICK := 0.032

const EDGE := (CENTRE + Vector3(RADIUS, 0.0, 0.0)) * SIZE

const ICON_ROTATION := Vector3(0, 18, -18)

static var _meshes := {}


static func is_look(look: String) -> bool:
	return StarGearData.kind_from_look(look) == KIND


static func palette(look: String) -> Array:
	if look.begins_with("star_"):
		var stars := StarGearData.stars_from_look(look)
		var p := StarGearData.palette(stars, "lunar")
		return [(p.edge as Color).lerp(Color("e4ecff"), 0.45), p.metal, (p.gem as Color).lerp(Color("c8b8ff"), 0.35), 0.8 + float(stars) / 200.0]
	if look.begins_with("divine_"):
		return [Color("f4f8ff"), Color("ffd24a"), Color("b8a0ff"), 1.8]
	if look.begins_with("set_"):
		var s: Dictionary = SetGearData.PALETTES.get("lunar", SetGearData.PALETTES.warrior)
		return [s.cloth, s.metal, s.gem, 1.3]
	if look.begins_with("sky_"):
		var k := Star350Gear.palette("lunar")
		return [(k.edge as Color).lerp(k.cloth, 0.3), k.metal, k.glow, 1.45]
	if look.begins_with("dragon_"):
		return [DragonGearData.JADE_LIGHT, DragonGearData.GOLD, DragonGearData.GLOW, 1.4]
	if look.begins_with("heaven_"):
		return [Star500Gear.PEARL, Star500Gear.GOLD, Color("c8b8ff"), 1.6]
	var tier := clampi(int(look.rsplit("_", true, 1)[-1]), 0, TIERS.size() - 1)
	var row: Array = TIERS[tier]
	return [row[0], row[1], row[2], 0.6 if tier >= 3 else 0.35]


static func grade(look: String) -> int:
	if look.begins_with("divine_") or look.begins_with("dragon_") or look.begins_with("set_") or look.begins_with("heaven_") or look.begins_with("sky_"):
		return 3
	if look.begins_with("star_"):
		return 2 if StarGearData.stars_from_look(look) < 150 else 3
	var tier := int(look.rsplit("_", true, 1)[-1])
	return 0 if tier < 3 else (1 if tier < 6 else (2 if tier < 9 else 3))


static func crescent_mesh(width: float, sweep := SWEEP, segments := 28) -> ArrayMesh:
	var key := "%.3f|%.1f|%d" % [width, sweep, segments]
	if _meshes.has(key):
		return _meshes[key]
	var a := deg_to_rad(sweep)
	var outer: Array[Vector3] = []
	var spine_f: Array[Vector3] = []
	var spine_b: Array[Vector3] = []
	var inner_f: Array[Vector3] = []
	var inner_b: Array[Vector3] = []
	for i in segments + 1:
		var t := -1.0 + 2.0 * float(i) / float(segments)
		var n := Vector3(cos(t * a), sin(t * a), 0.0)
		var w := width * pow(maxf(0.0, 1.0 - t * t), 0.7)
		var z := 0.5 * maxf(0.08, pow(maxf(0.0, 1.0 - t * t), 0.5))
		outer.append(n)
		spine_f.append(n * (1.0 - w * 0.55) + Vector3(0, 0, z))
		spine_b.append(n * (1.0 - w * 0.55) - Vector3(0, 0, z))
		inner_f.append(n * (1.0 - w) + Vector3(0, 0, z * 0.7))
		inner_b.append(n * (1.0 - w) - Vector3(0, 0, z * 0.7))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segments:
		var j := i + 1
		var mid := (outer[i] + outer[j]) * 0.5
		_quad(st, outer[i], outer[j], spine_f[j], spine_f[i], Vector3(0, 0, 1) + mid * 0.6)
		_quad(st, spine_f[i], spine_f[j], inner_f[j], inner_f[i], Vector3(0, 0, 1) - mid * 0.25)
		_quad(st, outer[i], outer[j], spine_b[j], spine_b[i], Vector3(0, 0, -1) + mid * 0.6)
		_quad(st, spine_b[i], spine_b[j], inner_b[j], inner_b[i], Vector3(0, 0, -1) - mid * 0.25)
		_quad(st, inner_f[i], inner_f[j], inner_b[j], inner_b[i], -mid)
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


static func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, out: Vector3) -> void:
	for tri in [[p0, p1, p2], [p0, p2, p3]]:
		var a: Vector3 = tri[0]
		var b: Vector3 = tri[1]
		var c: Vector3 = tri[2]
		var n := (b - a).cross(c - a)
		if n.length_squared() < 1.0e-12:
			continue
		if n.dot(out) > 0.0:
			var swap := b
			b = c
			c = swap
			n = -n
		var normal := -n.normalized()
		for p in [a, b, c]:
			st.set_normal(normal)
			st.add_vertex(p)


static func _add(out: Array, mesh: Mesh, color: Color, pos: Vector3, size: Vector3, rot := Vector3.ZERO, light := 0.0) -> void:
	out.append([mesh, color, pos, size, rot, light])


static func _bar(out: Array, color: Color, a: Vector3, b: Vector3, thick: float, deep: float, light := 0.0) -> void:
	var d := b - a
	_add(out, MeshKit.box(), color, (a + b) * 0.5, Vector3(d.length(), thick, deep), Vector3(0, 0, rad_to_deg(atan2(d.y, d.x))), light)


static func blade_point(t: float, depth: float, radius := RADIUS) -> Vector3:
	var a := deg_to_rad(SWEEP) * t
	var w := WIDTH * pow(maxf(0.0, 1.0 - t * t), 0.7)
	return CENTRE + Vector3(cos(a), sin(a), 0.0) * radius * (1.0 - w * depth)


static func parts(blade: Color, accent: Color, glow_color: Color, glow: float, g: int) -> Array:
	var out := []
	var dark := accent.darkened(0.35)
	var radius := RADIUS * (1.0 + 0.04 * float(g))
	_add(out, crescent_mesh(WIDTH), blade, CENTRE, Vector3(radius, radius, THICK))
	_add(out, crescent_mesh(0.07), glow_color if g >= 1 else blade.lightened(0.35), CENTRE, Vector3(radius * 1.03, radius * 1.03, THICK * 0.36), Vector3.ZERO, (1.1 + glow) if g >= 1 else 0.0)
	_add(out, MeshKit.cylinder(), accent, Vector3.ZERO, Vector3(0.042, 0.15, 0.042))
	for k in 3:
		_add(out, MeshKit.torus(), dark, Vector3(0.0, -0.045 + 0.045 * float(k), 0.0), Vector3(0.05, 0.03, 0.05))
	for side in [1.0, -1.0]:
		var cap := Vector3(0.0, 0.082 * side, 0.0)
		_add(out, MeshKit.sphere_low(), blade.darkened(0.1) if g < 2 else accent.lightened(0.15), cap, Vector3(0.05, 0.04, 0.05))
		var joint := blade_point(0.44 * side, 0.92, radius)
		_bar(out, blade.darkened(0.18) if g < 2 else accent, cap, joint, 0.026, 0.022)
	if g >= 1:
		var jewel := blade_point(0.0, 0.6, radius)
		for z in [1.0, -1.0]:
			_add(out, MeshKit.sphere_low(), glow_color, jewel + Vector3(0, 0, z * THICK * 0.42), Vector3(0.05, 0.05, 0.02), Vector3.ZERO, 1.3 + glow)
		_add(out, MeshKit.torus(), accent, jewel, Vector3(0.068, 0.068, 0.068), Vector3(90, 0, 0))
	if g >= 2:
		_add(out, crescent_mesh(0.055, SWEEP * 0.86), accent, CENTRE, Vector3(radius * 0.88, radius * 0.88, THICK * 1.08), Vector3.ZERO, 0.0)
		for side in [1.0, -1.0]:
			var horn := blade_point(0.9 * side, 0.4, radius)
			_add(out, MeshKit.sphere_low(), glow_color, horn, Vector3(0.026, 0.026, 0.026), Vector3.ZERO, 1.4 + glow)
	if g >= 3:
		_add(out, crescent_mesh(0.12, SWEEP * 0.7), glow_color, CENTRE + Vector3(0.035, 0, 0), Vector3(radius * 1.2, radius * 1.2, THICK * 0.18), Vector3.ZERO, 1.6 + glow)
		for side in [1.0, -1.0]:
			for f in 2:
				_add(out, MeshKit.prism(), blade.lerp(glow_color, 0.35), Vector3(-0.035 - 0.022 * f, 0.1 * side, 0.0), Vector3(0.03, 0.075 - 0.015 * f, 0.008), Vector3(0, 0, side * (150.0 - 25.0 * f)))
		_add(out, MeshKit.sphere_low(), glow_color.lightened(0.3), blade_point(0.0, 0.6, radius), Vector3(0.03, 0.03, 0.06), Vector3.ZERO, 2.0 + glow)
	return out


static func build(look: String) -> Node3D:
	if ChaturGearArt.is_look(look):
		return ChaturGearArt.build(look)
	var top := Node3D.new()
	top.name = look
	var root := Node3D.new()
	root.name = "Crescent"
	root.scale = Vector3.ONE * SIZE
	top.add_child(root)
	var p := palette(look)
	for part in parts(p[0], p[1], p[2], p[3], grade(look)):
		var opts := {}
		if float(part[5]) > 0.0:
			opts["emission"] = float(part[5])
		var mi := MeshKit.part(root, part[0], MeshKit.toon(part[1], opts), part[2], part[3], part[4])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	MeshMerge.merge(top, "crescent|" + look)
	return top


static func into(b: Dictionary, blade: Color, accent: Color, gem: Color, g: int) -> void:
	for part in parts(blade, accent, gem, 1.0, g):
		StarGearArt._part(b, part[0], part[1], (part[2] as Vector3) * SIZE, (part[3] as Vector3) * SIZE, part[4], float(part[5]) > 0.0)


static func emblem(b: Dictionary, at: Vector3, r: float, color: Color, glow := false, roll := -90.0, deep := 0.0) -> void:
	StarGearArt._part(b, crescent_mesh(0.42, 118.0, 18), color, at, Vector3(r, r, deep if deep > 0.0 else r * 0.22), Vector3(0, 0, roll), glow)


static func fit(item: Node3D, hand: Vector3, left: bool, kaykit := false) -> void:
	TwinPistols.fit(item, hand, left, kaykit)


static func all_looks() -> Array[String]:
	var out: Array[String] = []
	for i in TIERS.size():
		out.append("%s_%d" % [KIND, i])
	return out
