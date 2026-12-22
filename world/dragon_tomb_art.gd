class_name DragonTombArt
extends RefCounted
## The mechanics dungeon's arena (DungeonData): the inlaid, moss-grown floor
## (SpecialStageArt.floor_disc), a rune circle where the dragon rises, and the skeleton of a
## colossal dragon coiled once round the rim, its skull in the north. The rest of the tomb
## (kerb, treasure, coffins, mushrooms, crypt towers) is world/decor/stages.gd, which also
## draws the bones. No lights, colliders or particles; everything raised stands outside 52 m.

const RUNE := Color("5cf28a")


static func build(parent: Node3D) -> void:
	if parent.has_node("DragonTombArt"):
		return
	var root := Node3D.new()
	root.name = "DragonTombArt"
	root.set_meta("stage", String(DungeonData.ID))
	root.set_meta("visual_only", true)
	parent.add_child(root)
	SpecialStageArt.floor_disc(root, &"dungeon", "TombFloor", SpecialStageArt.FLOOR_RADIUS, Vector2(DragonRun.CENTER.x, DragonRun.CENTER.z - 6.0))
	_rune_circle(root, DragonRun.CENTER + Vector3(0, 0, -6))
	var kit := DecorKit.new()
	kit.root = root
	kit.q = GameSettings.quality
	load("res://world/decor/stages.gd").skeleton(kit)


## Flat rings and claw-mark spokes where the dragon rises: unshaded, a few cm high.
static func _rune_circle(parent: Node3D, center: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in [[12.0, 12.2], [14.5, 14.65], [2.4, 2.55]]:
		_ring(st, center, float(ring[0]), float(ring[1]), 64)
	for k in 5:
		var a := TAU * float(k) / 5.0
		var dir := Vector3(cos(a), 0, sin(a))
		var side := dir.rotated(Vector3.UP, PI * 0.5) * 0.10
		var p0 := center + dir * 2.5
		var p1 := center + dir * 3.6
		for p in [p0 - side, p1 - side, p1 + side, p0 - side, p1 + side, p0 + side]:
			st.set_normal(Vector3.UP)
			st.add_vertex(p + Vector3(0, 0.03, 0))
	var mesh := MeshInstance3D.new()
	mesh.name = "RuneCircle"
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
	var tween := mesh.create_tween().set_loops()
	tween.tween_property(mat, "albedo_color:a", 0.2, 1.8)
	tween.tween_property(mat, "albedo_color:a", 0.5, 1.8)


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
