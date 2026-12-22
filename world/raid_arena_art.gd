class_name RaidArenaArt
extends RefCounted
## The party raid's arena (RaidData): the inlaid temple floor (SpecialStageArt.floor_disc), a
## ring of obelisks with burning caps outside the playable radius and a summoning circle where
## the boss stands. Idol, chains, blood falls and altar are world/decor/stages.gd. Batched into
## a handful of meshes, no lights, colliders or particles; all raised stands outside 52 m.

const BLOOD := Color("4c4a4c")
const BLOOD_LIGHT := Color("6c6664")
const TRIM := Color("c4b468")
const EMBER := Color("ff8a4a")
const RUNE := Color("ffa040")


static func build(parent: Node3D) -> void:
	if parent.has_node("RaidArenaArt"):
		return
	var root := Node3D.new()
	root.name = "RaidArenaArt"
	root.set_meta("stage", String(RaidData.ID))
	root.set_meta("visual_only", true)
	parent.add_child(root)
	SpecialStageArt.floor_disc(root, &"raid", "BloodInlaidFloor", SpecialStageArt.FLOOR_RADIUS, Vector2(RaidRun.CENTER.x, RaidRun.CENTER.z - 6.0))
	_obelisks(root)
	_summoning_circle(root, RaidRun.CENTER + Vector3(0, 0, -6))


## The tops of the obelisks: twelve (eight on low quality) round the arena, a gap in the
## north where the temple's idol sits (world/decor/stages.gd hangs its chains from them).
static func obelisks() -> Array[Vector3]:
	var out: Array[Vector3] = []
	var count := 8 if GameSettings.quality == 0 else 12
	for i in count:
		var angle := -PI * 0.5 + TAU * (float(i) + 0.5) / float(count)
		var r := 59.0 + float(i % 2) * 2.5
		out.append(Vector3(cos(angle) * r, 13.0 + float((i * 5) % 4) * 1.6, sin(angle) * r))
	return out


## The obelisks, each with an ember cap and each its own mesh: one that comes between the
## camera and the hero fades out (ThirdPersonCamera.FADE_GROUP).
static func _obelisks(parent: Node3D) -> void:
	var kit := DecorKit.new()
	kit.root = parent
	var stages: GDScript = load("res://world/decor/stages.gd")
	var tops := obelisks()
	for i in tops.size():
		var at := Vector3(tops[i].x, 0, tops[i].z)
		var node := kit.site("BloodObelisk%d" % i, at, PI * 0.5 - atan2(at.z, at.x), func(b: DecorKit.Brush) -> void:
			stages.obelisk(b, tops[i].y, BLOOD if i % 2 else BLOOD_LIGHT, TRIM, EMBER),
			0.0, true)
		node.add_to_group(ThirdPersonCamera.FADE_GROUP)


## Flat rings and spokes where the boss rises: unshaded, a few cm high.
static func _summoning_circle(parent: Node3D, center: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in [[12.95, 13.15], [15.0, 15.15], [2.6, 2.75]]:
		_ring(st, center, float(ring[0]), float(ring[1]), 64)
	for k in 6:
		var a := TAU * float(k) / 6.0
		var dir := Vector3(cos(a), 0, sin(a))
		var side := dir.rotated(Vector3.UP, PI * 0.5) * 0.10
		var p0 := center + dir * 2.7
		var p1 := center + dir * 3.6
		for p in [p0 - side, p1 - side, p1 + side, p0 - side, p1 + side, p0 + side]:
			st.set_normal(Vector3.UP)
			st.add_vertex(p + Vector3(0, 0.03, 0))
	var mesh := MeshInstance3D.new()
	mesh.name = "SummoningCircle"
	mesh.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(RUNE.r, RUNE.g, RUNE.b, 0.45)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh)
	# It breathes slowly (one tween on one material).
	var tween := mesh.create_tween().set_loops()
	tween.tween_property(mat, "albedo_color:a", 0.2, 1.6)
	tween.tween_property(mat, "albedo_color:a", 0.5, 1.6)


static func _ring(st: SurfaceTool, center: Vector3, inner: float, outer: float, sides: int) -> void:
	for i in sides:
		var a := TAU * float(i) / float(sides)
		var b := TAU * float(i + 1) / float(sides)
		var ia := center + Vector3(cos(a) * inner, 0.03, sin(a) * inner)
		var ib := center + Vector3(cos(b) * inner, 0.03, sin(b) * inner)
		var oa := center + Vector3(cos(a) * outer, 0.03, sin(a) * outer)
		var ob := center + Vector3(cos(b) * outer, 0.03, sin(b) * outer)
		for p in [ia, oa, ob, ia, ob, ib]:
			st.set_normal(Vector3.UP)
			st.add_vertex(p)
