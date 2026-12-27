class_name MountVisual
extends Node3D
## A ridden mount (MountData): each kind's body is sculpted by its own model file (WolfModel,
## StagModel, GriffinModel, DrakeModel, SkyDragonModel, DarkSteedModel, FoxMountModel) with MountSculpt:
## shared meshes and two shared materials, no lights or particles (glow is unshaded paint). Faces +Z. [member body] carries everything above the legs and bobs; the
## rider's hips go on [member seat]. Idle: slow breathing bob, head and tail sway,
## wings beat softly. Running: the legs gallop, the body rocks, wings flap hard.
## Far LOD (world players' and guild-war fighters' mounts, set_far): the small detail
## parts (eyes, highlights, trims) hide, nothing casts a shadow, and the gait is posed
## every lod_step-th frame.
## carry() is the per-frame riding step shared by the hero (Hero), the AI world
## players (Companion) and the guild-war fighters (GuildFighter): the rider sits seated
## (SaddlePose) on the bobbing saddle; mount_up / step_down get the AI riders on and off.

const RUN_RATE := 10.5
const FLAME_FLICKER := 17.0

var id := ""
## Everything above the legs (bobs and rocks).
var body: Node3D
## The rider's hip point (child of body).
var seat: Node3D
var head: Node3D
var tail: Node3D
var legs: Array[Node3D] = []
var _leg_phase: Array[float] = []
var _leg_swing: Array[float] = []
## [pivot, side (+1 = +X side), resting raise (rad), beat share (1), beat lag (rad, 0)]:
## the last two are for a wing's outer half, hung on the inner one, whipping after it.
var _wings: Array = []
var _flames: Array[Node3D] = []
var _flame_scale: Array[Vector3] = []

var _sway: Array = []
## The sky dragon's body material (CelestialDragon "mount"): its clock runs with the gait.
var _dragon: ShaderMaterial
var _dragon_clock := 0.0
## [open eyes, shut eyes]: a blink now and then, up close only (blinks()).
var _eyes: Array = []
var _t := 0.0
var _gait := 0.0
var _run := 0.0
var _moving := false
var _speed_scale := 1.0
var _wing_rest := 0.3
var _wing_amp := 0.6
## Far LOD: the small parts hidden far away, the parts that cast a shadow up close.
var _details: Array[MeshInstance3D] = []
var _shadow_parts: Array[MeshInstance3D] = []
var _far := false
var _shadows := true
## Pose every Nth frame (1 = every frame), with the time gathered since.
var lod_step := 1
var _lod_frame := 0
var _lod_time := 0.0
## Rider hip lowered below the saddle point (the seated clip's hips sit this high).
const RIDE_HIP := 0.13
## Rider set back by this: the held hips (SaddlePose) sit 0.31 in front of the rider's root,
## and so 0.06 behind the saddle point, in the middle of the saddle.
const RIDE_BACK := 0.37
## A part this small (largest scale axis) is a detail the far LOD hides.
const DETAIL_SIZE := 0.14


static func _mat(color: Color, glow := 0.0) -> StandardMaterial3D:
	if glow > 0.0:
		return MeshKit.toon(color, {"emission": glow})
	return MeshKit.toon(color, {"rim": true})


## Merged meshes of the merged build ("id|anchor|group" -> ArrayMesh), made once per kind.
static var _merged_meshes: Dictionary = {}
## Merged build (set before build): the parts that move together are baked into one mesh
## per material (_merge_parts), for crowds of riders (the guild war's fighters).
var merged := false


func build(p_id: String) -> void:
	id = p_id if MountData.exists(p_id) else "thunder_wolf"
	name = "Mount_" + id
	for child in get_children():
		child.free()
	legs.clear()
	_leg_phase.clear()
	_leg_swing.clear()
	_wings.clear()
	_flames.clear()
	_flame_scale.clear()
	_sway.clear()
	_eyes.clear()
	_dragon = null
	body = MeshKit.pivot(self, "Body")
	tail = null
	head = null
	match id:
		"glow_stag": StagModel.build(self)
		"griffin": GriffinModel.build(self)
		"fire_drake": DrakeModel.build(self)
		"sky_dragon": SkyDragonModel.build(self)
		"dark_steed": DarkSteedModel.build(self)
		"nine_tail_fox": FoxMountModel.build(self)
		_: WolfModel.build(self)
	var shadow := MeshKit.blob_shadow(self, 0.7)
	shadow.scale = Vector3(1.6, 2.6, 1.0)
	if _dragon != null:
		# The long body's shadow.
		shadow.scale = Vector3(2.2, 7.6, 1.0)
		shadow.position.z = -1.6
	_details.clear()
	_shadow_parts.clear()
	if merged:
		_merge_parts()
		for node in find_children("*", "MeshInstance3D", true, false):
			if node.has_meta("sculpt"):
				_sort_part(node as MeshInstance3D)
	else:
		for node in body.find_children("*", "MeshInstance3D", true, false) + _leg_meshes():
			_sort_part(node as MeshInstance3D)
	var was_far := _far
	_far = false
	if was_far:
		set_far(true)
	elif not _shadows:
		_apply_shadows()


func _sort_part(mi: MeshInstance3D) -> void:
	if mi.has_meta("detail") or maxf(mi.scale.x, maxf(mi.scale.y, mi.scale.z)) < DETAIL_SIZE:
		_details.append(mi)
	# A detail (an ear) casts a shadow up close too, so set_shadows must reach it.
	if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		_shadow_parts.append(mi)


## The merged build: every part is baked, with its place under the nearest moving pivot
## (body, head, tail, a leg or a wing), into one mesh per pivot and size class (details
## apart, so the far LOD still hides them): the plain paint of every colour in one mesh
## with vertex colours (one shared material), glowing and unshaded parts one mesh per
## material. Same look, a fraction of the draws and nodes: about 15 instead of 80 a
## mount. The flames keep their own flicker.
func _merge_parts() -> void:
	var anchors: Array[Node3D] = [body]
	for n in [head, tail]:
		if n != null:
			anchors.append(n)
	anchors.append_array(legs)
	for w in _wings:
		anchors.append(w[0])
	var groups := {}
	var order: Array[String] = []
	var baked: Array[MeshInstance3D] = []
	for node in find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		# The sky dragon's body keeps its own mesh and shader (laid on its pose in the vertex stage).
		if mi.name == "BlobShadow" or _flames.has(mi) or mi.material_override == null or mi.has_meta("unmerged"):
			continue
		var xf := mi.transform
		var up := mi.get_parent() as Node3D
		while up != null and not anchors.has(up):
			xf = up.transform * xf
			up = up.get_parent() as Node3D
		if up == null:
			continue
		var at := anchors.find(up)
		var detail := maxf(mi.scale.x, maxf(mi.scale.y, mi.scale.z)) < DETAIL_SIZE
		# Plain toon paint of any colour shares one material (its colour goes into the
		# vertices); glowing and unshaded parts keep their own.
		var paint := _paint(mi.material_override)
		var key := "%d|%s|%d" % [at, "paint" if paint else str(mi.material_override.get_instance_id()), int(detail)]
		if not groups.has(key):
			groups[key] = {"anchor": up, "mat": _paint_material() if paint else mi.material_override, "detail": detail, "parts": []}
			order.append(key)
		var tint := (mi.material_override as StandardMaterial3D).albedo_color if paint else Color.WHITE
		(groups[key].parts as Array).append([mi.mesh, xf, tint])
		baked.append(mi)
	for mi in baked:
		# A part that holds other nodes stays as an empty holder.
		if mi.get_child_count() > 0:
			mi.mesh = null
		else:
			mi.get_parent().remove_child(mi)
			mi.free()
	for i in order.size():
		var g: Dictionary = groups[order[i]]
		var cache_key := "%s|%d|%d" % [id, anchors.find(g.anchor), i]
		if not _merged_meshes.has(cache_key):
			_merged_meshes[cache_key] = _bake(g.parts)
		var out := MeshInstance3D.new()
		out.name = "Merged%d" % i
		out.mesh = _merged_meshes[cache_key]
		out.material_override = g.mat
		(g.anchor as Node3D).add_child(out)
		if bool(g.detail):
			out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_details.append(out)
		else:
			_shadow_parts.append(out)
	for flame in _flames:
		if flame is MeshInstance3D and (flame as MeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			_shadow_parts.append(flame as MeshInstance3D)


static var _paint_mat: StandardMaterial3D


## True for a mount's plain toon paint (MountVisual._mat without glow): opaque, lit.
static func _paint(mat: Material) -> bool:
	var m := mat as StandardMaterial3D
	return m != null and not m.emission_enabled and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED \
		and m.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED and m.rim_enabled and m.albedo_texture == null


## The shared paint of merged mounts: the toon rim material, coloured by the vertices.
static func _paint_material() -> StandardMaterial3D:
	if _paint_mat == null:
		_paint_mat = (_mat(Color.WHITE) as StandardMaterial3D).duplicate() as StandardMaterial3D
		_paint_mat.vertex_color_use_as_albedo = true
		_paint_mat.vertex_color_is_srgb = true
	return _paint_mat


## One mesh of `parts` ([mesh, transform, colour] each): vertices moved into place, normals turned
## with the inverse transpose (the parts are squashed spheres, so not just the basis).
static func _bake(parts: Array) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	for part in parts:
		var mesh := part[0] as Mesh
		var xf: Transform3D = part[1]
		var tint: Color = part[2]
		var arrays := MeshArrays.of(mesh)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var n: Variant = arrays[Mesh.ARRAY_NORMAL]
		var uv: Variant = arrays[Mesh.ARRAY_TEX_UV]
		var idx: Variant = arrays[Mesh.ARRAY_INDEX]
		var nb := xf.basis.inverse().transposed()
		var base := verts.size()
		for k in v.size():
			verts.append(xf * v[k])
			normals.append((nb * (n as PackedVector3Array)[k]).normalized() if n is PackedVector3Array and not (n as PackedVector3Array).is_empty() else Vector3.UP)
			uvs.append((uv as PackedVector2Array)[k] if uv is PackedVector2Array and not (uv as PackedVector2Array).is_empty() else Vector2.ZERO)
			colors.append(tint)
		var flip := xf.basis.determinant() < 0.0
		if idx is PackedInt32Array and not (idx as PackedInt32Array).is_empty():
			var ids := idx as PackedInt32Array
			for k in range(0, ids.size() - 2, 3):
				index.append(base + ids[k])
				index.append(base + (ids[k + 2] if flip else ids[k + 1]))
				index.append(base + (ids[k + 1] if flip else ids[k + 2]))
		else:
			for k in range(0, v.size() - 2, 3):
				index.append(base + k)
				index.append(base + (k + 2 if flip else k + 1))
				index.append(base + (k + 1 if flip else k + 2))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = index
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


func _leg_meshes() -> Array:
	var out: Array = []
	for leg in legs:
		out.append_array(leg.find_children("*", "MeshInstance3D", true, false))
	return out


## Far from the camera: details hidden, no shadows (FieldPlayer's LOD).
func set_far(far: bool) -> void:
	if far == _far:
		return
	_far = far
	for mi in _details:
		if is_instance_valid(mi):
			mi.visible = not far
	_apply_shadows()


## Off: the mount casts no real shadow even up close, only its blob (a crowd of riders,
## the guild war's fighters, where each shadow would be drawn again in the shadow pass).
func set_shadows(on: bool) -> void:
	if on == _shadows:
		return
	_shadows = on
	_apply_shadows()


func _apply_shadows() -> void:
	var cast := _shadows and not _far
	for mi in _shadow_parts:
		if is_instance_valid(mi):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func is_far() -> bool:
	return _far


## Number of mesh parts drawn now (tests: the far LOD draws fewer).
func drawn_parts() -> int:
	var n := 0
	for node in find_children("*", "MeshInstance3D", true, false):
		if (node as MeshInstance3D).is_visible_in_tree():
			n += 1
	return n


## Seats `visual` on a new mount `id` under `parent` (the rider's body node, or the node
## that turns it), facing `facing` in the parent's space: the shared "get on" step of the
## AI riders (Companion, GuildFighter). The rider's own blob shadow (on `owner`) hides
## under the mount's, and flying wings fold to standing. A `spare` mount of the same id
## put away by step_down (keep) is shown again instead of building a new one.
static func mount_up(owner: Node3D, parent: Node3D, visual: HeroVisual, id: String, facing := 0.0, spare: MountVisual = null, merge := false) -> MountVisual:
	var mount := spare
	if is_instance_valid(mount) and mount.id == id and mount.get_parent() == parent:
		mount.visible = true
		mount.set_process(true)
	else:
		if is_instance_valid(mount):
			mount.queue_free()
		mount = MountVisual.new()
		mount.merged = merge
		parent.add_child(mount)
		mount.build(id)
	mount.rotation.y = facing
	visual.set_seated(true)
	if visual.flying():
		visual.set_wing_mode(HeroVisual.WING_STAND)
	_show_shadow(owner, false)
	return mount


## The shared "get off" step: frees `mount` (or with [param keep] hides it for mount_up
## to bring back: a guild-war fighter falls and returns every few seconds), stands
## `visual` back on the ground (or keeps its height when [param keep_height], wings
## lifting it) and shows the rider's blob shadow again.
static func step_down(owner: Node3D, mount: MountVisual, visual: HeroVisual, keep_height := false, keep := false) -> void:
	if is_instance_valid(mount):
		if keep:
			mount.visible = false
			mount.set_process(false)
		else:
			mount.queue_free()
	_show_shadow(owner, true)
	if not is_instance_valid(visual):
		return
	visual.set_seated(false)
	visual.position = Vector3(0, visual.position.y if keep_height else 0.0, 0)


static func _show_shadow(owner: Node3D, on: bool) -> void:
	var shadow := owner.get_node_or_null("BlobShadow") as Node3D
	if shadow != null:
		shadow.visible = on


## One riding frame for a rider on `mount` (Hero._ride_step, Companion): the mount turns
## with the rider and gallops with its speed, the rider sits astride (HeroVisual.set_seated,
## SaddlePose) on the bobbing saddle in `upper` (its ready stance; attacks and skills
## play over it on the upper body), wings never beating. Returns the rider's lift.
static func carry(mount: MountVisual, visual: HeroVisual, facing: float, speed: float, top_speed: float, upper: String) -> float:
	mount.rotation.y = facing
	visual.set_seated(true)
	mount.set_motion(speed > 0.6, speed / maxf(top_speed, 0.1))
	visual.set_wing_moving(false)
	visual.play(upper, 0.2)
	visual.position = Vector3(0, mount.seat_height() - RIDE_HIP, 0) + Basis(Vector3.UP, facing) * Vector3(0, 0, mount.seat.position.z - RIDE_BACK)
	visual.settle_aura(visual.position.y, mount.seat.position.y - RIDE_HIP, RIDE_BACK - mount.seat.position.z if mount.id != "sky_dragon" else 0.0)
	if visual.model != null:
		visual.model.rotation.x = 0.0
	return visual.position.y


## Rider hip height above the ground right now (follows the bob).
func seat_height() -> float:
	return body.position.y + (body.basis * seat.position).y


func set_motion(moving: bool, speed_scale := 1.0) -> void:
	_moving = moving
	_speed_scale = clampf(speed_scale, 0.6, 1.6)


func is_running() -> bool:
	return _run > 0.5


func _process(delta: float) -> void:
	if lod_step > 1:
		_lod_time += delta
		_lod_frame += 1
		if _lod_frame % lod_step != 0:
			return
		delta = _lod_time
		_lod_time = 0.0
	_t += delta
	_run = move_toward(_run, 1.0 if _moving else 0.0, delta * 4.0)
	_gait = fmod(_gait + delta * lerpf(1.2, RUN_RATE * _speed_scale, _run), TAU * 8.0)
	var idle := 1.0 - _run
	body.position.y = idle * sin(_t * 2.2) * 0.03 + _run * absf(sin(_gait)) * 0.1
	body.rotation.x = _run * sin(_gait + 0.8) * 0.06
	for i in legs.size():
		legs[i].rotation.x = sin(_gait + _leg_phase[i]) * _leg_swing[i] * _run
	if head != null:
		head.rotation.x = idle * sin(_t * 1.6) * 0.05 + _run * (sin(_gait * 2.0 + 0.6) * 0.07 - 0.06)
		head.rotation.y = idle * sin(_t * 0.45) * 0.14
	if tail != null:
		tail.rotation.y = idle * sin(_t * 2.3) * 0.28 + _run * sin(_gait) * 0.12
		tail.rotation.x = _run * (0.3 + sin(_gait * 2.0) * 0.12)
	if not _wings.is_empty():
		var clock := _t * lerpf(2.4, 11.0, _run)
		var amp := lerpf(0.12, _wing_amp, _run)
		for w in _wings:
			var share := float(w[3]) if w.size() > 3 else 1.0
			var lag := float(w[4]) if w.size() > 4 else 0.0
			(w[0] as Node3D).rotation.z = float(w[1]) * (float(w[2]) + amp * share * sin(clock - lag))
	if _dragon != null:
		# The body's wave runs from the neck to the tail (stilled under the saddle): slow
		# while hovering, quick and snaking at speed.
		_dragon_clock += delta * lerpf(1.0, 3.2, _run)
		_dragon.set_shader_parameter("clock", _dragon_clock)
	for s in _sway:
		var lock := s[0] as Node3D
		var ph := float(s[1])
		var amt := float(s[2])
		lock.rotation.z = (idle * sin(_t * 1.5 + ph) * 0.07 + _run * sin(_gait * 2.0 + ph) * 0.08) * amt
		lock.rotation.x = (idle * sin(_t * 1.1 + ph * 1.7) * 0.04 - _run * (0.2 + sin(_gait * 2.0 + ph) * 0.07)) * amt
	if not _eyes.is_empty():
		var beat := fmod(_t, 3.7)
		var shut := not _far and (beat < 0.13 or (beat > 0.3 and beat < 0.4))
		if (_eyes[1] as Node3D).visible != shut:
			(_eyes[0] as Node3D).visible = not shut
			(_eyes[1] as Node3D).visible = shut
	for i in _flames.size():
		var k := 1.0 + 0.16 * sin(_t * FLAME_FLICKER + i * 1.7) + 0.08 * sin(_t * 31.0 + i)
		_flames[i].scale = Vector3(_flame_scale[i].x * (2.0 - k), _flame_scale[i].y * k, _flame_scale[i].z * (2.0 - k))


# ---------------------------------------------------------------------------
# Shared pieces
# ---------------------------------------------------------------------------

## A swinging leg: a pivot at the hip; parts are added by the caller.
func _leg(pos: Vector3, phase: float, swing := 0.75) -> Node3D:
	var pivot := MeshKit.pivot(self, "Leg%d" % legs.size(), pos)
	legs.append(pivot)
	_leg_phase.append(phase)
	_leg_swing.append(swing)
	return pivot


## A sculpted part for the *_model.gd files: the mesh `key` ("wolf/head"), drawn once by
## `draw`(MountSculpt) and shared, hung on `parent`. `glow`: the unshaded paint (casts no
## shadow); `detail`: hidden far away.
func sculpt(parent: Node3D, key: String, draw: Callable, glow := false, detail := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = key.get_file().capitalize().replace(" ", "")
	mi.mesh = MountSculpt.mesh(key, draw)
	mi.material_override = MountSculpt.glow() if glow else MountSculpt.lit()
	mi.set_meta("unmerged", true)
	mi.set_meta("sculpt", true)
	if detail:
		mi.set_meta("detail", true)
	if glow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## The eyes blink: `shut` shows for a moment in place of `open`.
func blinks(open: Node3D, shut: Node3D) -> void:
	shut.visible = false
	_eyes = [open, shut]


## `node` flutters around its scale (a flame).
func flickers(node: Node3D) -> void:
	_flames.append(node)
	_flame_scale.append(node.scale)
