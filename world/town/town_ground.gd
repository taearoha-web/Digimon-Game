class_name TownGround
extends RefCounted
## The town's floor (one mesh, one material) and what grows on it.


## Lays the ground and the flat floor body. `green`: circles (x, z, radius) inside the town
## that stay grass or soil (TownBuild.lawn).
static func build(parent: Node3D, _green: Array[Vector3]) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Ground"
	var plane := PlaneMesh.new()
	plane.size = Vector2(440, 440)
	mi.mesh = plane
	mi.material_override = MeshKit.toon(Color("8fc47a"))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	var body := StaticBody3D.new()
	body.name = "Floor"
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	shape.shape = WorldBoundaryShape3D.new()
	body.add_child(shape)
	parent.add_child(body)
	return mi


## Trees, bushes, grass and flowers where nothing stands (`clear`) and nothing is paved.
static func plant(_parent: Node3D, _rng: RandomNumberGenerator, _clear: Array[Vector3], _tree: SceneTree = null) -> void:
	pass
