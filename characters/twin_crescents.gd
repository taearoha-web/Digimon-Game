class_name TwinCrescents
extends RefCounted

const KIND := "crescent"
const Arms := preload("res://characters/regalia/arms/crescent_arms.gd")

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


## The ladder's step of a look (Weaver.grade: 0-11), which crescent_arms.gd draws.
static func step(look: String) -> int:
	if look.begins_with("star_"):
		return 4 + StarGearData.index(StarGearData.stars_from_look(look))
	for row in [["divine_", 8], ["set_", 8], ["sky_", 9], ["dragon_", 9], ["heaven_", 10]]:
		if look.begins_with(row[0]):
			return row[1]
	return [0, 0, 0, 1, 1, 1, 2, 2, 2, 3][clampi(int(look.rsplit("_", true, 1)[-1]), 0, 9)]


static func build(look: String) -> Node3D:
	if ChaturGearArt.is_look(look):
		return ChaturGearArt.build(look)
	var top := Node3D.new()
	top.name = look
	var key := "crescent|" + look
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		var p := palette(look)
		_draw(b, p[0], p[1], p[2], step(look))
		StarGearArt._store(key, b)
	StarGearArt._attach(top, key)
	top.get_child(0).name = "Crescent"
	return top


static func _draw(b: Dictionary, blade: Color, accent: Color, gem: Color, g: int) -> void:
	var dark := accent.lerp(Color("3a2a78"), 0.75) if g > 0 else accent
	Arms.draw(b, {"blade": blade if g != 7 else Color("2a2142"), "accent": accent, "gem": gem, "dark": dark}, g)


## The Dragon God's crescents ride on this blade (DragonGearArt).
static func into(b: Dictionary, blade: Color, accent: Color, gem: Color, _g: int) -> void:
	_draw(b, blade, accent, gem, 6)


static func emblem(b: Dictionary, at: Vector3, r: float, color: Color, glow := false, roll := -90.0, deep := 0.0) -> void:
	StarGearArt._part(b, crescent_mesh(0.42, 118.0, 18), color, at, Vector3(r, r, deep if deep > 0.0 else r * 0.22), Vector3(0, 0, roll), glow)


static func fit(item: Node3D, hand: Vector3, left: bool, kaykit := false) -> void:
	TwinPistols.fit(item, hand, left, kaykit)


static func all_looks() -> Array[String]:
	var out: Array[String] = []
	for i in TIERS.size():
		out.append("%s_%d" % [KIND, i])
	return out
