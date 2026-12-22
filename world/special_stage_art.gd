class_name SpecialStageArt
extends RefCounted
## The floors of the special combat stages: one flat inlaid disc each, all its pattern in the
## shader (special_stage_floor.gdshader), kept quieter than the red circles bosses draw on it.
## What stands round them is world/decor/stages.gd. No colliders, scripts, lights or particles.

const FLOOR_SHADER := preload("res://shaders/special_stage_floor.gdshader")
const FLOOR_RADIUS := 54.5


static func build(parent: Node3D, stage: StringName) -> void:
	var trial := stage == AscensionData.STAGE_ID
	if stage not in [&"tower", &"arena", StoryChapter2.STAGE_ID] and not trial:
		return
	if parent.has_node("SpecialStageArt"):
		return
	GameSettings.load_settings()
	var root := Node3D.new()
	root.name = "SpecialStageArt"
	root.set_meta("stage", String(stage))
	root.set_meta("visual_only", true)
	parent.add_child(root)
	if trial:
		floor_disc(root, &"trial", "CelestialMarble", FLOOR_RADIUS, Vector2(AscendTrial.ALTAR.x, AscendTrial.ALTAR.z))
	elif stage == StoryChapter2.STAGE_ID:
		# The chapter 2 throne court: a dark floor with the eclipse before the throne.
		floor_disc(root, &"throne", "WornInlaidFloor", FLOOR_RADIUS, Vector2(StoryStage.THRONE.x, StoryStage.THRONE.z))
		StoryChapter2Art.throne_court(root)
	elif stage == &"tower":
		floor_disc(root, &"tower", "WornInlaidFloor")
	else:
		floor_disc(root, &"arena", "WeatheredGardenSand")


## The looks of [method floor_disc]: [surface_kind of the shader, stone, accent, inlay metal,
## dark stone]. The stages' coloured light tints them, so each leans the other way (cool under
## the red temple's, warm under the green tomb's) and still reads as stone.
const FLOORS := {
	&"tower": [0, Color("667280"), Color("6f8fd0"), Color("eef08c"), Color("262c50")],
	&"arena": [1, Color("bfa273"), Color("6f8c48"), Color("b57a24"), Color("66747a")],
	&"pvp": [2, Color("c9a565"), Color("4d61a8"), Color("dba83a"), Color("8a6c40")],
	&"raid": [3, Color("4c5a5c"), Color("5a4a4c"), Color("b8a468"), Color("22282a")],
	&"dungeon": [4, Color("84686a"), Color("666a3c"), Color("ffb884"), Color("3a2e30")],
	&"throne": [5, Color("5c6674"), Color("8a7ad0"), Color("dcecd8"), Color("1c1f38")],
	&"trial": [6, Color("a497b6"), Color("6a8fd0"), Color("d09a34"), Color("6c5f92")],
}


## The inlaid floor of a stage: one flat disc facing up (its triangles wound clockwise seen
## from above, or it would be lit from below), all its pattern in the shader. `focus` is the
## middle of its second medallion, where the boss stands.
static func floor_disc(parent: Node3D, look: StringName, title: String, radius := FLOOR_RADIUS, focus := Vector2.ZERO) -> MeshInstance3D:
	var verts := PackedVector3Array([Vector3.ZERO])
	var normals := PackedVector3Array([Vector3.UP])
	var idx := PackedInt32Array()
	for i in 128:
		var a := TAU * float(i) / 128.0
		verts.append(Vector3(cos(a), 0, sin(a)) * radius)
		normals.append(Vector3.UP)
		idx.append_array([0, 1 + i, 1 + (i + 1) % 128])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var set_up: Array = FLOORS[look]
	var mat := ShaderMaterial.new()
	mat.shader = FLOOR_SHADER
	mat.set_shader_parameter("surface_kind", set_up[0])
	mat.set_shader_parameter("base_color", set_up[1])
	mat.set_shader_parameter("accent_color", set_up[2])
	mat.set_shader_parameter("inlay_color", set_up[3])
	mat.set_shader_parameter("deep_color", set_up[4])
	mat.set_shader_parameter("focus", focus)
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.name = title
	floor_mesh.mesh = mesh
	floor_mesh.material_override = mat
	floor_mesh.position.y = 0.014
	floor_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(floor_mesh)
	return floor_mesh


## The ranked coliseum's inlaid floor: one disc in place of a stack of plain ones.
static func decorate_pvp(parent: Node3D) -> void:
	var floor_root := parent.get_node_or_null("ArenaFloor") as Node3D
	if floor_root != null:
		floor_disc(floor_root, &"pvp", "InlaidSunFloor", 37.0)
