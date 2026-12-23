class_name TwinCrescents
extends RefCounted

const KIND := "crescent"
const Arms := preload("res://characters/regalia/arms/crescent_arms.gd")

## The plain tiers' steel and the cloth their enamel takes after.
const TIERS := [
	[Color("b9c2cc"), Color("6a4a3a")],
	[Color("cdd5de"), Color("4a3a5a")],
	[Color("c4e2ff"), Color("3a4a8a")],
	[Color("e8ecf4"), Color("c8a040")],
	[Color("f4e2d8"), Color("b8402e")],
	[Color("dcf4ff"), Color("3a7ac0")],
	[Color("a898c8"), Color("2a1a40")],
	[Color("fff8ea"), Color("e0b850")],
	[Color("e4ecff"), Color("2a3a8a")],
	[Color("f6f8ff"), Color("d8b048")],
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


## Which of Regalia's ranks a look is (crescent_arms.gd draws by it).
static func rank_of(look: String) -> int:
	if look.begins_with("star_"):
		return StarGearData.index(StarGearData.stars_from_look(look))
	for row in [["divine_", Regalia.DIVINE], ["set_", Regalia.SET], ["sky_", Regalia.SKY], ["dragon_", Regalia.DRAGON], ["heaven_", Regalia.HEAVEN]]:
		if look.begins_with(row[0]):
			return row[1]
	return Regalia.PLAIN + _tier(look)


static func _tier(look: String) -> int:
	return clampi(int(look.rsplit("_", true, 1)[-1]), 0, TIERS.size() - 1)


static func build(look: String) -> Node3D:
	if ChaturGearArt.is_look(look):
		return ChaturGearArt.build(look)
	var top := Node3D.new()
	top.name = look
	var key := "crescent|" + look
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		draw_look(b, look)
		StarGearArt._store(key, b)
	StarGearArt._attach(top, key)
	if look.begins_with("dragon_"):
		# As DragonGearArt dresses its own: the glow surface runs the dragon's pulse of light.
		(top.get_child(0) as MeshInstance3D).set_surface_override_material(1, DragonGearArt.glow_material())
		top.set_meta("star_gear", true)
		top.set_meta("dragon_gear", true)
		top.set_meta("weapon_kind", KIND)
		return top
	top.get_child(0).name = "Crescent"
	return top


## The blade of [param look] in a builder of StarGearArt's (the Chatur looks come here from
## chatur_styles/god_lunar.gd).
static func draw_look(b: Dictionary, look: String) -> void:
	var rank := Regalia.CHATUR if ChaturGearArt.is_look(look) else rank_of(look)
	var row: Array = TIERS[_tier(look) if rank >= Regalia.PLAIN else 0]
	Arms.draw(b, rank, row[0], row[1])


## The Dragon God's blade, for DragonGearArt's list of kinds.
static func into(b: Dictionary, _blade: Color, _accent: Color, _gem: Color, _g: int) -> void:
	Arms.draw(b, Regalia.DRAGON)


static func emblem(b: Dictionary, at: Vector3, r: float, color: Color, glow := false, roll := -90.0, deep := 0.0) -> void:
	StarGearArt._part(b, crescent_mesh(0.42, 118.0, 18), color, at, Vector3(r, r, deep if deep > 0.0 else r * 0.22), Vector3(0, 0, roll), glow)


static func fit(item: Node3D, hand: Vector3, left: bool, kaykit := false) -> void:
	TwinPistols.fit(item, hand, left, kaykit)


static func all_looks() -> Array[String]:
	var out: Array[String] = []
	for i in TIERS.size():
		out.append("%s_%d" % [KIND, i])
	return out
