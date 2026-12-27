class_name TownGround
extends RefCounted
## The town's floor and what grows on it. The ground is baked from TownPlan by
## tools/bake_town_ground.gd (run it again when the plan changes): one mesh of meadow, hills
## beyond the walkable ground, kerb stones and the medallions in the streets, drawn with
## shaders/town_ground.gdshader from two small textures.

const LAND := "res://assets/textures/town/ground_land.res"
const MASK := "res://assets/textures/town/ground_mask.png"
const TILE := "res://assets/textures/town/ground_tile.png"
## As many lawns as the shader has room for.
const LAWNS := 32

## The distance to the paving every metre (see [method off]), and half the side it covers.
static var _off := PackedByteArray()
static var _half := 144.0


## Lays the ground and the flat floor body. `green`: circles (x, z, radius) inside the town
## that stay grass or soil (TownBuild.lawn).
static func build(parent: Node3D, green: Array[Vector3]) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Ground"
	mi.mesh = _land()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/town_ground.gdshader")
	mat.set_shader_parameter("mask", load(MASK))
	mat.set_shader_parameter("tile", load(TILE))
	var lawns := PackedVector3Array()
	for g in green:
		# Only what lies in the paving: elsewhere the meadow is there already.
		if lawns.size() < LAWNS and off(Vector2(g.x, g.y)) < g.z:
			lawns.append(g)
	mat.set_shader_parameter("lawn_count", lawns.size())
	lawns.resize(LAWNS)
	mat.set_shader_parameter("lawns", lawns)
	mi.material_override = mat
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


static func _land() -> ArrayMesh:
	var mesh := load(LAND) as ArrayMesh
	_off = mesh.get_meta("off")
	_half = mesh.get_meta("half")
	return mesh


## Metres from `p` to the paving's edge, below 0 on it (as TownPlan.off_street, but read from
## the baked ground: cheap enough for thousands of plants; exact to a metre or so, 21 at most).
static func off(p: Vector2) -> float:
	if _off.is_empty():
		_land()
	var side := int(_half * 2.0)
	var x := int(p.x + _half)
	var z := int(p.y + _half)
	if x < 0 or z < 0 or x >= side or z >= side:
		return 21.0
	return (_off[z * side + x] - 40) * 0.1


## Trees, bushes, grass and flowers where nothing stands (`clear`) and nothing is paved.
static func plant(_parent: Node3D, _rng: RandomNumberGenerator, _clear: Array[Vector3], _tree: SceneTree = null) -> void:
	pass
