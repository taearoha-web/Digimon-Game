extends Node3D
## A body held in a block of ice (เหมันต์ปะทะอัคคี): it stops at once, in the middle of whatever
## it was doing, and stands inside its own clear block until the time is up, somebody wakes
## it, or it dies; then the block cracks and falls off and it goes on from there.
##
## What stops: the body's visual (its skeleton, breathing, capes, a mount under it) is put
## out of the running and kept where it was; the rules that hold the body (Mob._stun,
## Hero and Companion ice_hold) stay with the body, this only shows them. The block is one
## shared mesh and one draw a body: a cut shell the body is seen through, blades and mist at
## its foot, and a small sign over it, a ring that empties.
##
##   IceHold.put(mob, 10.0, 2.1)   # its block shows after 2.1 s (inside the mountain till then)
##   IceHold.on(mob)               # the block it is in, or null

const SHADER := preload("res://shaders/ice_hold.gdshader")
const IceFire := preload("res://combat/chatur_ult/_ice_fire.gd")
const NAME := "IceHold"
## The last stretch, in which the ice trembles and cracks; how long its pieces fly.
const CRACK := 1.0
const FALL := 0.45
const GROW := 0.16
## The frost on the body itself: added light, and how much of it.
const FROST := Color(0.16, 0.46, 0.86)
const FROST_DEPTH := 0.78

static var _mesh: ArrayMesh
static var _last_crack := 0

## Seconds left, and of how many.
var left := 0.0
var whole := 1.0

var _body: Node3D
var _visual: Node3D
var _still: Array[Node3D] = []
var _was: Array[Transform3D] = []
var _cover := 0.0
var _age := 0.0
var _broken := -1.0
var _shell: MeshInstance3D
var _mat: ShaderMaterial
var _frost: Tween


## Holds [param body] for [param seconds]; its block of ice shows after [param cover]
## seconds. One already held keeps the longer time.
static func put(body: Node3D, seconds: float, cover := 0.0) -> Node3D:
	if not is_instance_valid(body) or not body.is_inside_tree() or seconds <= 0.0:
		return null
	var hold := on(body)
	if hold:
		hold.whole = maxf(hold.whole, seconds)
		hold.left = maxf(hold.left, seconds)
		return hold
	hold = new()
	hold.name = NAME
	hold._body = body
	hold.left = seconds
	hold.whole = seconds
	hold._cover = cover
	body.add_child(hold)
	return hold


static func on(body: Node) -> Node3D:
	if not is_instance_valid(body):
		return null
	for child in body.get_children():
		if child.has_method("thaw") and child.get("_broken") < 0.0:
			return child
	return null


static func warm(slicer: SceneTree = null) -> void:
	mesh()
	await FrameSlicer.pace(slicer)
	IceFire.grain()
	await FrameSlicer.pace(slicer)


func _ready() -> void:
	# After everything that moves the body this frame.
	process_priority = 1000
	_visual = _body.get("visual") as Node3D
	if not is_instance_valid(_visual):
		queue_free()
		return
	_settle()
	_still.append(_visual)
	var mount: Variant = _body.get("mount")
	if mount is Node3D and is_instance_valid(mount):
		_still.append(mount)
	for node in _still:
		_was.append(node.transform)
	_shell = MeshInstance3D.new()
	_shell.mesh = mesh()
	_shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shell.extra_cull_margin = 2.0
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter("grain", IceFire.grain())
	_shell.material_override = _mat
	add_child(_shell)
	var tall := 2.0
	if _visual is MonsterVisual:
		tall = maxf((_visual as MonsterVisual).height, 0.7)
	if _still.size() > 1:
		tall += 0.9
	var girth := float(_body.call("body_radius")) if _body.has_method("body_radius") else 0.45
	girth = clampf(maxf(girth * 1.35, tall * 0.42), 0.55, 4.0)
	_shell.scale = Vector3(girth, tall * 1.16 + maxf(_visual.position.y, 0.0), girth)
	_shell.rotation.y = float(get_instance_id() % 97) * 0.4
	_mat.set_shader_parameter("sign_size", clampf(0.26 + tall * 0.03, 0.3, 0.5))
	_hold_still(0.0)
	_draw()


## A toss or a squash under way ends here: the body stands on the ground in its ice.
func _settle() -> void:
	for key in [&"feel_arc", &"feel_tilt"]:
		if _visual.has_meta(key):
			var tween: Variant = _visual.get_meta(key)
			if tween is Tween and tween.is_valid():
				tween.kill()
			_visual.remove_meta(key)
			_visual.rotation.x = 0.0
			if key == &"feel_arc":
				_visual.position.y = 0.0


func _process(delta: float) -> void:
	_age += delta
	if _broken >= 0.0:
		_broken += delta
		if _broken >= FALL:
			queue_free()
			return
		_draw()
		return
	left -= delta
	if _body.has_method("ice_left"):
		left = minf(left, float(_body.call("ice_left")))
	if left <= 0.0 or (_body.has_method("is_dead") and bool(_body.call("is_dead"))) or not is_instance_valid(_visual):
		thaw()
		return
	_hold_still(delta)
	_draw()


## Keeps the body as it was, whatever moved it since.
func _hold_still(delta: float) -> void:
	for i in _still.size():
		var node := _still[i]
		if not is_instance_valid(node):
			continue
		if node.process_mode != Node.PROCESS_MODE_DISABLED:
			node.process_mode = Node.PROCESS_MODE_DISABLED
		node.transform = _was[i]
	if _body.get("_root_until") != null:
		_body.set("_root_until", GameClock.msec() + 120)
	_chill(delta)


## The hero's body inside a rival's or a remote player's visual.
func _skin() -> Node3D:
	return (_visual as RivalVisual).hero_visual if _visual is RivalVisual else _visual


## Frost on the body, through its own hit flash: a hit still flashes white, then the frost
## comes back.
func _chill(delta: float) -> void:
	var skin := _skin()
	if not is_instance_valid(skin) or not skin.has_method("flash"):
		return
	if skin.get("_flash_overlay") == null:
		if MemoryGuard.pressure > 0:
			return
		skin.call("flash", FROST, 1.0)
		_frost = skin.get("_tween")
	var now: Tween = skin.get("_tween")
	var mat: StandardMaterial3D = skin.get("_flash_mat")
	if now == _frost:
		if mat:
			mat.albedo_color = Color(FROST, FROST_DEPTH)
	elif now and now.is_valid():
		# The visual stands still, so its tweens do: the flash is walked on from here.
		now.custom_step(delta)


## Something stands over its block for [param seconds] yet: the block shows after them.
func cover(seconds: float) -> void:
	_cover = maxf(_cover, _age + seconds)


## What stood over its block is gone before its time: the block shows.
func uncover() -> void:
	_cover = minf(_cover, _age)


## Out of the ice: the body moves again and the block breaks.
func thaw() -> void:
	if _broken >= 0.0:
		return
	_broken = 0.0
	_let_go()
	if _cover < _age and is_inside_tree():
		var now := Time.get_ticks_msec()
		if now - _last_crack > 90:
			_last_crack = now
			AudioManager.play_sfx_at(global_position, &"ice", -9.0)
	_draw()


func _let_go() -> void:
	for node in _still:
		if is_instance_valid(node):
			node.process_mode = Node.PROCESS_MODE_DISABLED if _body.get("_dormant") == true and node == _visual else Node.PROCESS_MODE_INHERIT
	_still.clear()
	var skin := _skin() if is_instance_valid(_visual) else null
	if is_instance_valid(skin) and _frost and skin.get("_tween") == _frost:
		_frost.kill()
		skin.call("_end_flash")
	_frost = null


func _exit_tree() -> void:
	if not _still.is_empty() and is_instance_valid(_body):
		_let_go()


func _draw() -> void:
	if _shell == null:
		return
	var shown := _age - _cover
	_shell.visible = shown >= 0.0
	if not _shell.visible:
		return
	_mat.set_shader_parameter("age", _age)
	_mat.set_shader_parameter("left", clampf(left / maxf(whole, 0.01), 0.0, 1.0))
	_mat.set_shader_parameter("crack", clampf(1.0 - left / CRACK, 0.0, 1.0) if _broken < 0.0 else 1.0)
	_mat.set_shader_parameter("broken", _broken)
	# Under the mountain it closed with it, so it stands whole when that breaks.
	_mat.set_shader_parameter("grown", 1.0 if _cover > 0.0 else 1.0 - pow(1.0 - clampf(shown / GROW, 0.0, 1.0), 3.0))


static func mesh() -> ArrayMesh:
	if _mesh:
		return _mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	var put_ := func(p: Vector3, n: Vector3, uv: Vector2, third: float, part: float) -> void:
		st.set_normal(n)
		st.set_uv(uv)
		st.set_uv2(Vector2(third, part))
		st.add_vertex(p)
	# The mist: a flat ring round the foot.
	var sides := 14
	for j in sides:
		var a := TAU * float(j) / float(sides)
		var b := TAU * float(j + 1) / float(sides)
		var p := [Vector3(cos(a), 0, sin(a)), Vector3(cos(b), 0, sin(b))]
		for c in [[0, 0.5, 0.08], [0, 2.1, 0.06], [1, 2.1, 0.06], [0, 0.5, 0.08], [1, 2.1, 0.06], [1, 0.5, 0.08]]:
			put_.call(p[c[0]] * float(c[1]) + Vector3.UP * float(c[2]), Vector3.UP, Vector2((float(c[1]) - 0.5) / 1.6, 0.0), 0.0, 0.0)
	# A facet, its corners' distances from its real edges as in _ice_fire.gd (_cut).
	var facet := func(a: Vector3, b: Vector3, c: Vector3, open: int, middle: Vector3, part: float) -> void:
		var n := (b - a).cross(c - a)
		var corners := [[a, Vector3(1, 0, 0)], [b, Vector3(0, 1, 0)], [c, Vector3(0, 0, 1)]]
		if n.dot((a + b + c) / 3.0 - middle) > 0.0:
			corners = [corners[0], corners[2], corners[1]]
			n = -n
		for corner in corners:
			var e: Vector3 = corner[1]
			if open >= 0:
				e[open] = 1.0
			put_.call(corner[0], -n.normalized(), Vector2(e.x, e.y), e.z, part)
	# Blades at the foot.
	for j in 9:
		var a := TAU * (float(j) + rng.randf() * 0.5) / 9.0
		var way := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-way.z, 0, way.x)
		var base := way * rng.randf_range(0.86, 1.02)
		var r := rng.randf_range(0.11, 0.2)
		var tip := base + way * rng.randf_range(0.25, 0.5) + Vector3.UP * rng.randf_range(0.16, 0.38)
		var foot := [base + side * r, base + way * r, base - side * r, base - way * r]
		for k in 4:
			facet.call(foot[k], foot[(k + 1) % 4], tip, -1, base + Vector3.UP * 0.05, 1.0)
	# The block round the body, and the crystals grown against it: a few flat sides each, a
	# waist, a point knocked off the middle.
	var shaft := func(foot: Vector3, r: float, h: float, lean: Vector3, n_: int, part: float) -> void:
		var loops: Array = []
		var turn := rng.randf() * TAU
		var lay := []
		for j in n_:
			lay.append(turn + TAU * (float(j) + rng.randf_range(-0.2, 0.2)) / float(n_))
		for ring in [[-0.02, 0.96, 0.0], [0.42, 1.0, 0.05], [0.74, 0.86, 0.07]]:
			var loop := PackedVector3Array()
			for j in n_:
				var out := r * float(ring[1]) * rng.randf_range(0.9, 1.06)
				loop.append(foot + lean * float(ring[0]) + Vector3(cos(lay[j]) * out, (float(ring[0]) + rng.randf_range(-1.0, 1.0) * float(ring[2])) * h, sin(lay[j]) * out))
			loops.append(loop)
		var heart := foot + lean * 0.4 + Vector3.UP * h * 0.4
		var tip := foot + lean + Vector3(r * 0.22, h, -r * 0.15)
		for j in n_:
			var k := (j + 1) % n_
			for i in 2:
				facet.call(loops[i][j], loops[i][k], loops[i + 1][k], 1, heart, part)
				facet.call(loops[i][j], loops[i + 1][k], loops[i + 1][j], 2, heart, part)
			facet.call(loops[2][j], loops[2][k], tip, -1, heart, part)
	shaft.call(Vector3.ZERO, 0.98, 1.16, Vector3(0.06, 0, 0.02), 7, 2.0)
	for side in [[0.5, 0.36, 0.78], [2.3, 0.42, 0.62], [3.5, 0.32, 0.9], [5.2, 0.38, 0.5]]:
		var way := Vector3(cos(side[0]), 0, sin(side[0]))
		shaft.call(way * 0.84, float(side[1]), float(side[2]), way * 0.3, 5, 2.0)
	# The sign over it.
	for c in [Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]:
		put_.call(Vector3(0, 1.1, 0), Vector3.UP, c, 0.0, 3.0)
	_mesh = st.commit()
	return _mesh
