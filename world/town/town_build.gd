class_name TownBuild
extends RefCounted
## Builds the town from TownPlan: one script a quarter (QUARTERS), each with
##   static func build(t: TownBuild) -> void      what stands there (may await t.pace())
##   static func life(t: TownBuild) -> void       optional: what moves (few nodes, no physics)
## and puts it up through this class, which keeps the town cheap to draw: every `piece` is
## one mesh with one material, what repeats is a MultiMesh (`scatter`), lamps glow by one
## halo layer a square of 48 m, and nothing small is drawn from far away.
##
## Budgets a quarter (measured by tests/tools/town_audit): 45 draws, 90 000 triangles,
## 60 000 vertices.

const QUARTERS: Array[String] = ["heart", "avenue", "market", "academy", "temple", "portals", "castle", "lake", "forest", "rim"]
const PATH := "res://world/town/quarters/%s.gd"
## How far away a piece is still drawn (metres, times GameSettings.view_scale): furniture,
## houses, and the landmarks the skyline is made of.
const NEAR := 60.0
const FAR := 105.0
const SKYLINE := 260.0

var zone: Node3D
var root: Node3D
var rng := RandomNumberGenerator.new()
## [x, z, radius] circles random trees and rocks keep off.
var clear: Array[Vector3] = []
## See TownPlan.solids.
var solids: Array = []
## Circles that stay grass or soil inside the town, for the ground (x, z, radius).
var green: Array[Vector3] = []
var _halos: Array = []
var _body: StaticBody3D
## Null: built in one go (tests, tools).
var tree: SceneTree


## Builds the whole town into `zone`.
static func build(p_zone: Node3D, p_rng: RandomNumberGenerator, p_tree: SceneTree = null) -> TownBuild:
	var t := TownBuild.new()
	t.zone = p_zone
	t.tree = p_tree
	t.rng.seed = p_rng.randi()
	t.root = Node3D.new()
	t.root.name = "Town"
	p_zone.add_child(t.root)
	t._body = StaticBody3D.new()
	t._body.name = "Solids"
	t._body.collision_layer = 1
	t.root.add_child(t._body)
	for id in QUARTERS:
		await (load(PATH % id) as Script).build(t)
		await t.pace()
	t._glow()
	for s in TownPlan.squares():
		t.clear.append(s)
	TownPlan.survey(t.solids)
	return t


func life() -> void:
	for id in QUARTERS:
		var script := load(PATH % id) as Script
		if script.get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == "life"):
			await script.life(self)
			await pace()


## Gives the page a frame back when the work since the last one took long.
func pace() -> void:
	await FrameSlicer.pace(tree)


## One building or group as one mesh. `draw` gets a TownKit standing at `pos`, turned by
## `yaw` (0 faces south, +z). Options: "view" (NEAR, FAR, SKYLINE or metres), "shadow"
## (false: casts none), "open" (stands over a way: opens where it hides the hero), "size"
## (grows it all), "parent".
func piece(node_name: String, pos: Vector3, yaw: float, draw: Callable, o := {}) -> MeshInstance3D:
	var kit := TownKit.new()
	kit.at = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * float(o.get("size", 1.0))), Vector3.ZERO)
	draw.call(kit)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = pos
	mi.mesh = kit.mesh()
	if o.get("open", false) and mi.mesh != null:
		mi.material_override = TownKit.material(true)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if o.get("shadow", true) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = float(o.get("view", FAR)) * GameSettings.view_scale()
	(o.get("parent", root) as Node3D).add_child(mi)
	for l in kit.lights:
		_halos.append([(l[0] as Vector3) + pos, l[1], l[2]])
	return mi


## One mesh drawn many times (`draw` gets a TownKit at the origin): bushes, lamps, flowers.
## Split into squares of 48 m, each drawn only from near. "lights" of the mesh glow on each.
func scatter(node_name: String, draw: Callable, places: Array[Transform3D], o := {}) -> void:
	var kit := TownKit.new()
	draw.call(kit)
	var mesh := kit.mesh()
	var cells := {}
	for p in places:
		var cell := Vector2i(floori(p.origin.x / 48.0), floori(p.origin.z / 48.0))
		if not cells.has(cell):
			cells[cell] = []
		cells[cell].append(p)
		for l in kit.lights:
			_halos.append([p * (l[0] as Vector3), l[1], float(l[2]) * p.basis.get_scale().x])
	for cell: Vector2i in cells:
		var list: Array = cells[cell]
		var middle := Vector3((cell.x + 0.5) * 48.0, 0, (cell.y + 0.5) * 48.0)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, Transform3D(list[i].basis, list[i].origin - middle))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "%s_%d_%d" % [node_name, cell.x, cell.y]
		mmi.multimesh = mm
		mmi.position = middle
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if o.get("shadow", false) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = (float(o.get("view", NEAR)) + 24.0) * GameSettings.view_scale()
		root.add_child(mmi)


## A place for `scatter`.
static func put(x: float, z: float, size := 1.0, yaw := 0.0, y := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), Vector3(x, y, z))


## A solid box (`size` whole) standing on the ground, and its ground kept clear.
func solid(pos: Vector3, size: Vector3, yaw := 0.0) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = Vector3(pos.x, pos.y + size.y * 0.5, pos.z)
	shape.rotation.y = yaw
	_body.add_child(shape)
	solids.append([Vector2(pos.x, pos.z), Vector2(size.x, size.z) * 0.5, yaw])
	clear.append(Vector3(pos.x, pos.z, Vector2(size.x, size.z).length() * 0.5 + 1.0))


## A solid pillar.
func solid_round(pos: Vector3, r: float, h := 4.0) -> void:
	var shape := CollisionShape3D.new()
	var pillar := CylinderShape3D.new()
	pillar.radius = r
	pillar.height = h
	shape.shape = pillar
	shape.position = Vector3(pos.x, pos.y + h * 0.5, pos.z)
	_body.add_child(shape)
	solids.append([Vector2(pos.x, pos.z), r])
	clear.append(Vector3(pos.x, pos.z, r + 1.0))


func keep(x: float, z: float, r: float) -> void:
	clear.append(Vector3(x, z, r))


## Grass or soil instead of paving (the ground is laid after the quarters are built).
func lawn(x: float, z: float, r: float) -> void:
	green.append(Vector3(x, z, r))


## A name in the air (a shop's board, a quarter's gate).
func sign(text: String, pos: Vector3, yaw: float, size := 1.0, color := Color("fff6e0")) -> Label3D:
	var label := Label3D.new()
	label.name = "Sign"
	label.text = text
	label.font_size = 64
	label.pixel_size = 0.0075 * size
	label.outline_size = 10
	label.modulate = color
	label.outline_modulate = Color("3a2448")
	label.double_sided = false
	label.position = pos
	label.rotation.y = yaw
	label.visibility_range_end = 42.0
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(label)
	return label


## The lamps' glow: soft additive dots over every flame, no lights; brighter at night
## (DayNight, group "night_glow").
func _glow() -> void:
	if _halos.is_empty() or GameSettings.safe_picture:
		return
	var cells := {}
	for h in _halos:
		var cell := Vector2i(floori(h[0].x / 48.0), floori(h[0].z / 48.0))
		if not cells.has(cell):
			var places: Array[Transform3D] = []
			var tints: Array[Color] = []
			cells[cell] = [places, tints]
		cells[cell][0].append(Transform3D(Basis.from_scale(Vector3.ONE * 1.8 * float(h[2])), h[0]))
		cells[cell][1].append(Color(h[1], 0.42))
		cells[cell][0].append(Transform3D(Basis.from_scale(Vector3.ONE * 0.75 * float(h[2])), h[0]))
		cells[cell][1].append(Color((h[1] as Color).lightened(0.3), 0.5))
	for cell: Vector2i in cells:
		var halos := Scenery._billboards(root, "LanternHalos_%d_%d" % [cell.x, cell.y], cells[cell][0], cells[cell][1], true)
		halos.visibility_range_end = 80.0 * GameSettings.view_scale()
		halos.add_to_group("night_glow")
	_halos = []
