class_name RuneChamberPips
extends MultiMeshInstance3D
## The gunslinger's Rune Chamber (RuneChamber) shown over its head: a small revolver
## cylinder of RuneChamber.MAX rune pips turning slowly in a ring between the head and the
## name plate. A loaded round is a bright cyan rune diamond with a gold core, an empty
## chamber a small dark slot; a full chamber pulses. One node and one draw: a MultiMesh
## of ONE shared low-poly diamond with ONE unshaded material coloured per instance; no
## light, no shadow. Far from the camera (HeroVisual.set_far) it hides and stops updating.
## The count comes from RuneChamber.sync on every load / spend, and is re-read from the
## shooter twice a second so a chamber that ran dry (RuneChamber.HOLD) empties here too.

## Over the crown of the gunslinger's hat.
const HEIGHT := 2.74
const RADIUS := 0.36
const SPIN := 0.9
const SIZE := 0.085
const LOADED := Color("8ff4ff")
const FULL := Color("fff2a8")
const EMPTY := Color(0.2, 0.3, 0.42, 0.7)

static var _mesh: SphereMesh
static var _mat: StandardMaterial3D

var rounds := 0
var _visual: Node3D
var _time := 0.0
var _poll := 0.0
var _unit: WeakRef


static func mesh() -> SphereMesh:
	if _mesh == null:
		_mesh = SphereMesh.new()
		_mesh.radius = SIZE
		_mesh.height = SIZE * 2.6
		_mesh.radial_segments = 4
		_mesh.rings = 2
		_mesh.material = material()
	return _mesh


static func material() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat.vertex_color_use_as_albedo = true
		_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat.no_depth_test = true
		_mat.render_priority = 1
	return _mat


func setup(visual: Node3D) -> void:
	name = "RuneChamberPips"
	_visual = visual
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh()
	mm.instance_count = RuneChamber.MAX
	multimesh = mm
	_place()


func set_rounds(n: int) -> void:
	n = clampi(n, 0, RuneChamber.MAX)
	if n == rounds:
		return
	rounds = n
	_place()


## The body this indicator floats over (a Hero, Companion or Rival above the visual).
func _owner_unit() -> Node:
	if _unit != null:
		return _unit.get_ref() as Node
	var node: Node = get_parent()
	while node != null:
		if node is Hero or node is Companion or node is Rival:
			_unit = weakref(node)
			return node
		node = node.get_parent()
	return null


func _process(delta: float) -> void:
	var far := bool(_visual.get("_far")) if is_instance_valid(_visual) else false
	if visible == far:
		visible = not far
	if far:
		return
	_time += delta
	_poll -= delta
	if _poll <= 0.0:
		_poll = 0.5
		var unit := _owner_unit()
		if unit != null:
			set_rounds(RuneChamber.count(unit))
	_place()


func _place() -> void:
	if multimesh == null:
		return
	var full := rounds >= RuneChamber.MAX
	var pulse := 1.0 + (0.18 * sin(_time * 7.0) if full else 0.0)
	for i in RuneChamber.MAX:
		var a := _time * SPIN + TAU * float(i) / float(RuneChamber.MAX)
		var loaded := i < rounds
		var s := (1.0 if loaded else 0.55) * pulse
		var at := Vector3(cos(a) * RADIUS, HEIGHT, sin(a) * RADIUS)
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, -a).scaled(Vector3.ONE * s), at))
		multimesh.set_instance_color(i, (FULL if full else LOADED) if loaded else EMPTY)
