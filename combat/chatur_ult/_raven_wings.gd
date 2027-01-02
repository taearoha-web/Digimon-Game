extends Node3D
## What the raven is while it lives inside its lord (RavenForm): two great wings of feathers and
## black fire out of his back, a crown of feathers made of light round his head, his eyes
## alight, and the shade of a bird under a man. Five draws at most. Cosmetic only.
const Giant := preload("res://combat/chatur_ult/_giant_raven.gd")
const SIZE := 0.8

static var _crown_mesh: Mesh

var wings: Node3D
## 0 shut and gone .. 1 thrown open.
var open := 0.0
var _crown: MeshInstance3D
var _mat: StandardMaterial3D
var _lord: WeakRef
var _chest := -1
var _head := -1
var _clock := 0.0
var _snap := 0.0


static func make(visual: HeroVisual, palette: Dictionary) -> Node3D:
	var node: Node3D = load("res://combat/chatur_ult/_raven_wings.gd").new()
	node.name = "RavenFormWings"
	node._lord = weakref(visual)
	node._build(palette)
	return node


static func warm(slicer: SceneTree = null) -> void:
	_halo()
	await FrameSlicer.pace(slicer)


func _build(palette: Dictionary) -> void:
	top_level = true
	wings = Giant.make(palette, SIZE, false, true)
	wings.want = {"amp": 0.24, "spread": 0.0, "rake": 0.0, "jaw": 0.0, "fan": 0.0, "tail": 0.0, "head": Vector2.ZERO, "dihedral": 0.1, "rate": 3.2}
	wings.spread = 0.0
	wings.gone = 1.0
	add_child(wings)
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.vertex_color_use_as_albedo = true
	_mat.disable_fog = true
	_mat.render_priority = 1
	_crown = MeshInstance3D.new()
	_crown.name = "FeatherCrown"
	_crown.mesh = _halo()
	_crown.material_override = _mat
	_crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_crown)


## A stroke harder than the rest (a strike of his lord's).
func snap() -> void:
	_snap = 1.0


## One frame: [param shown] how far they are open, [param ground] the height under him,
## [param speed] how fast he goes (metres a second, in the world).
func tick(delta: float, shown: float, ground: float, speed: Vector3) -> void:
	var visual := _lord.get_ref() as HeroVisual if _lord else null
	if not is_instance_valid(visual) or not visual.is_inside_tree() or not is_inside_tree():
		visible = false
		return
	visible = visual.is_visible_in_tree()
	open = shown
	_clock += delta
	_snap = maxf(0.0, _snap - delta * 3.0)
	var bones: Skeleton3D = visual._skeleton
	if is_instance_valid(bones) and _chest < 0:
		for label in ["Chest", "chest", "UpperChest", "Spine"]:
			if _chest < 0:
				_chest = bones.find_bone(label)
		_head = maxi(bones.find_bone("Head"), bones.find_bone("head"))
	var body := visual.global_basis.orthonormalized()
	var back := visual.global_position + body * Vector3(0, 0.95, -0.24)
	if _chest >= 0 and is_instance_valid(bones):
		back = (bones.global_transform * bones.get_bone_global_pose(_chest)).origin + body * Vector3(0, 0.12, -0.24)
	# Laid well back, their insides to the sky: the game's camera looks down on them, so from
	# every side he shows it two whole wings and not two edges.
	var ahead := speed.dot(body.z)
	var tilt := 1.02 - clampf(ahead * 0.05, -0.15, 0.3)
	var up := (body.y * cos(tilt) - body.z * sin(tilt)).normalized()
	var dorsal := (-body.z * cos(tilt) - body.y * sin(tilt)).normalized()
	var x := dorsal.cross(up).normalized()
	wings.want.spread = shown
	wings.want.amp = 0.2 + 0.25 * _snap + clampf(speed.length() * 0.02, 0.0, 0.14)
	wings.want.dihedral = 0.1 - 0.35 * _snap
	wings.want.rate = 3.0 + 4.0 * _snap + clampf(speed.length() * 0.25, 0.0, 2.0)
	wings.raised = 0.62 * shown - 0.35 * _snap
	wings.gone = clampf(1.0 - shown * 1.4, 0.0, 1.0)
	wings.fire = shown
	wings.ground_y = ground
	wings.shade_way = body.z
	wings.shade_size = 0.85
	var size := SIZE * lerpf(0.45, 1.0, shown)
	var frame := Basis(x, dorsal, up)
	# (Its shoulders, not its middle, sit on his back.)
	wings.global_transform = Transform3D(frame.scaled(Vector3.ONE * size), back - frame * Vector3(0, 0.2, 0.62) * size)
	wings.pose(delta, Vector3.UP * -5.0 - speed)
	_crown.visible = shown > 0.05
	_mat.albedo_color = Color(1, 1, 1, smoothstep(0.2, 0.9, shown) * (0.9 + 0.1 * sin(_clock * 5.0)))
	if _head >= 0 and is_instance_valid(bones):
		var head := bones.global_transform * bones.get_bone_global_pose(_head)
		var turned := head.basis.orthonormalized()
		_crown.global_transform = Transform3D(turned.scaled(Vector3.ONE * lerpf(0.4, 1.0, shown)), head.origin)
	else:
		_crown.global_transform = Transform3D(body, visual.global_position + Vector3.UP * 1.4)


## A crown of eleven feathers of light standing round the head, the tallest behind, and two
## eyes burning past the temples.
static func _halo() -> Mesh:
	if _crown_mesh != null:
		return _crown_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pale := Color("f4e8ff")
	var violet := Color("8a34ff")
	for k in 11:
		var g := PI + TAU * float(k) / 11.0
		var round_ := Vector3(sin(g), 0, cos(g))
		var behind := 0.5 - 0.5 * round_.z
		var out := (round_ * 0.62 + Vector3.UP).normalized()
		var side := round_.cross(Vector3.UP).normalized()
		var long := lerpf(0.42, 0.95, behind)
		var from := Vector3(0, 0.5, -0.02) + round_ * 0.5
		var rows := [[0.0, 0.015, 0.9], [0.2, 0.06, 1.0], [0.55, 0.1, 1.0], [0.82, 0.065, 1.0], [1.0, 0.004, 0.9]]
		var last: Array = []
		for row: Array in rows:
			var c: Vector3 = from + out * long * float(row[0]) + round_ * 0.16 * float(row[0]) * float(row[0])
			var w := float(row[1]) * lerpf(0.7, 1.0, behind)
			var now := [[c - side * w * 1.8, Color(violet, 0.0)], [c - side * w, Color(violet, 0.95 * float(row[2]))], [c, Color(pale, float(row[2]))], [c + side * w, Color(violet, 0.95 * float(row[2]))], [c + side * w * 1.8, Color(violet, 0.0)]]
			if not last.is_empty():
				for i in 4:
					for pair: Array in [last[i], now[i], now[i + 1], last[i], now[i + 1], last[i + 1]]:
						st.set_color(pair[1])
						st.add_vertex(pair[0])
			last = now
	for s in [-1.0, 1.0]:
		var eye := Vector3(s * 0.135, 0.2, 0.4)
		var tip := eye + Vector3(s * 0.34, 0.14, -0.2)
		for part in [[0.075, violet, 0.55], [0.036, pale, 1.0]]:
			var r: float = part[0]
			var c := Color(part[1] as Color, float(part[2]))
			for i in 10:
				var a := TAU * float(i) / 10.0
				var b := TAU * float(i + 1) / 10.0
				for pair: Array in [[eye, c], [eye + Vector3(cos(a), sin(a), 0) * r, Color(c, c.a * 0.4)], [eye + Vector3(cos(b), sin(b), 0) * r, Color(c, c.a * 0.4)]]:
					st.set_color(pair[1])
					st.add_vertex(pair[0])
			for pair: Array in [[eye + Vector3(0, r * 0.8, 0), c], [tip, Color(violet, 0.0)], [eye - Vector3(0, r * 0.8, 0), c]]:
				st.set_color(pair[1])
				st.add_vertex(pair[0])
	_crown_mesh = st.commit()
	return _crown_mesh
