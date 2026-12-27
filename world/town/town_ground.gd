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

## The distance to the paving every metre (see [method off]), the meadow's and the flowers'
## colours every 6 m, and half the side they cover.
static var _off := PackedByteArray()
static var _tints := PackedByteArray()
## Where the quarters have put something on the ground (see [method built]).
static var _built := PackedByteArray()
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
	_tints = mesh.get_meta("tints")
	_built = mesh.get_meta("built", PackedByteArray())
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


## Every square metre round the middle (288 x 288): 1 where a quarter has something on the
## ground (tools/bake_town_footprint.gd).
static func built() -> PackedByteArray:
	if _off.is_empty():
		_land()
	return _built


## The meadow's colour at `p`, and the flowers' (a: how many grow there).
static func tints(p: Vector2) -> Array[Color]:
	if _tints.is_empty():
		_land()
	var x := clampi(int(round((p.x + _half) / 6.0)), 0, 48)
	var z := clampi(int(round((p.y + _half) / 6.0)), 0, 48)
	var i := (z * 49 + x) * 7
	return [Color8(_tints[i], _tints[i + 1], _tints[i + 2]), Color8(_tints[i + 3], _tints[i + 4], _tints[i + 5], _tints[i + 6])]


## Trees, bushes, grass and flowers where nothing stands (`clear`) and nothing is paved
## (TownGarden).
static func plant(parent: Node3D, rng: RandomNumberGenerator, clear: Array[Vector3], tree: SceneTree = null) -> void:
	await TownGarden.new().lay(parent, rng, clear, tree)
