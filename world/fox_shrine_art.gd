class_name FoxShrineArt
extends RefCounted
## The map of ศาลเจ้าจิ้งจอกเก้าหาง (FoxShrineData).

const RADIUS := 55.5
const BOSS_POS := Vector3(0, 0, -12)


static func layout(_zone_id: StringName = &"fox_shrine") -> Dictionary:
	return {"spawn": Vector3(0, 0, 46), "boss_pos": BOSS_POS, "exit": Vector3(0, 0, -52), "camp_positions": [],
		"paths": [PackedVector2Array([Vector2(0, 50), Vector2(0, 34), Vector2(0, 18)])]}


static func sign_spot() -> Vector3:
	return (layout().spawn as Vector3) + Vector3(6.4, 0, -2.6)


static func build(parent: Node3D, _zone_id: StringName = &"fox_shrine", tree: SceneTree = null) -> void:
	var root := Node3D.new()
	root.name = "FoxShrineArt"
	parent.add_child(root)
	await FrameSlicer.pace(tree)
	root.set_meta("zone_id", &"fox_shrine")
	root.set_meta("flat_walkable_radius", RADIUS)


## The killing stone in the middle of the court and the moon over it: whole and still while
## the fox sleeps, broken open (or gone) under a blood-red moon while it is awake.
static func set_awake(_zone: Node3D, _awake: bool, _instant := false) -> void:
	pass
