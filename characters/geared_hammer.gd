class_name GearedHammer
extends RefCounted

const KIND := "hammer"

const ARMS := preload("res://characters/regalia/arms/hammer_arms.gd")

const HEAD_Y := 1.42

const POMMEL_Y := -0.36
const HANDLE_TOP := 1.2
const HANDLE := 0.078

const SUPPORT := 0.5

const HEAD := Vector3(0.0, HEAD_Y, 0.0)

const ICON_ROTATION := Vector3(0, 24, -30)

static var _meshes := {}


static func is_look(look: String) -> bool:
	return StarGearData.kind_from_look(look) == KIND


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


## The rank (Regalia) and the palette a look is drawn in (regalia/arms/hammer_arms.gd).
static func _spec(look: String) -> Array:
	if look.begins_with("star_"):
		var stars := StarGearData.stars_from_look(look)
		return [Regalia.STAR + StarGearData.index(stars), StarGearData.palette(stars, "mechanic")]
	if look.begins_with("divine_"):
		return [Regalia.DIVINE, {"gem": Color("ff8a20")}]
	if look.begins_with("set_") or look.begins_with("sky_"):
		var sky := look.begins_with("sky_")
		return [Regalia.SKY if sky else Regalia.SET, SetGearArt._palette("mechanic", sky)]
	if look.begins_with("heaven_"):
		return [Regalia.HEAVEN, Star500GearArt.palette("mechanic")]
	var tier := clampi(int(look.rsplit("_", true, 1)[-1]), 0, 9)
	return [Regalia.PLAIN + tier, Regalia.plain_palette(tier)]


static func build(look: String) -> Node3D:
	if ChaturGearArt.is_look(look):
		return ChaturGearArt.build(look)
	if look.begins_with("dragon_"):
		return DragonGearArt.build(look)
	var root := Node3D.new()
	root.name = look
	var key := "arms_" + look
	if not StarGearArt._cache.has(key):
		var spec := _spec(look)
		var b := StarGearArt._builder()
		ARMS.draw(b, spec[1], spec[0])
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	return root


static func emblem(b: Dictionary, at: Vector3, r: float, color: Color, core := Color(0, 0, 0, 0), deep := 0.0, teeth := 10) -> void:
	var d := deep if deep > 0.0 else r * 0.25
	StarGearArt._part(b, gear_mesh(teeth, 0.5, 0.24), color, at, Vector3(r, r, d))
	StarGearArt._part(b, MeshKit.cylinder(), color.darkened(0.25), at, Vector3(r * 0.55, d * 0.8, r * 0.55), Vector3(90, 0, 0))
	if core.a > 0.0:
		StarGearArt._part(b, MeshKit.sphere_low(), core, at + Vector3(0, 0, d * 0.3), Vector3(r * 0.4, r * 0.4, d), Vector3.ZERO, true)
