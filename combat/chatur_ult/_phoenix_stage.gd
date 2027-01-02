extends Node3D
## The scene of หงส์เพลิงหมื่นดาบ (chatur_infernal_sovereign.gd), cosmetic only. A kit, never a
## skill's own script (its name starts with "_").
##
## The earth has split in the shape of two wings (the wind-up, god_art/…); fire stands up out of
## them and the phoenix (_fire_phoenix.gd) lifts out of the fire, flies once round the foes, its
## tail burning a ring into the ground behind it, and climbs over them with its wings thrown wide.
## Its sword feathers come loose, hang over the field in three ranks and dive, rank after rank,
## and stand where they strike. It folds its wings and stoops into the hero's planted sword: one
## line of fire crosses the whole picture and parts in two. Feathers of fire drift down, and the
## standing swords go out one after another.
##
## One node on the field, not turned nor scaled, with one clock; it frees itself. All of a kind
## is one draw: at most twelve at a time (an AI's cast: seven). Seen from the camera: x to its
## right, y up, z towards it.

const FirePhoenix := preload("res://combat/chatur_ult/_fire_phoenix.gd")
const FIRE := preload("res://shaders/phoenix_fire.gdshader")
const STEEL := preload("res://shaders/phoenix_sword.gdshader")
const CUT := preload("res://shaders/phoenix_cut.gdshader")
enum {GROUND, CRACK, WALL, CARD, FEATHER}

const VOLLEYS := 3
## Swords a volley: the hero's own cast, and an AI's.
const RANK := 10
const RANK_LEAN := 6
## The sword's length from its tip to the end of its quill, in its own metres.
const LONG := 3.8
## Where the hero's sword of fire stands, seen from the camera: before him in the picture, so his
## own wings never hide it; the split earth has its middle between them.
const PLANTED := Vector3(0.0, 0.0, 1.9)
const SPLIT := Vector3(0.0, 0.0, 1.1)
## How long a sword takes from its rank to the foe, and how long the last of a volley lags.
const DIVE := 0.2
const RAGGED := 0.12
## Where the bird joins its ring (radians from the far side, by the left), as wide as the ring is
## for an ordinary field, and the seconds the scene lasts after the cut.
const JOINS := 0.96
const RING := 6.5
const AFTER := 2.2

static var _meshes := {}

var clock := 0.0
var yaw := 0.0
var rich := true
## The ring's middle and radius, and the planted sword, seen from the camera.
var middle := Vector3.ZERO
var radius := RING
var planted := PLANTED
## Seconds after the release: the ring closes, the three volleys strike, the cut.
var closes := 1.6
var strikes := [2.55, 2.75, 2.95]
var cuts := 3.55
var bird: Node3D
var _turn := Basis.IDENTITY
var _mats := {}
var _nodes := {}
var _steel: MultiMesh
var _cards: MultiMesh
var _swords: Array[Dictionary] = []
var _left_at := -1.0


# ---------------------------------------------------------------------------
# The scene
# ---------------------------------------------------------------------------

## Opens it on [param field] round [param at] (the hero's place on the ground): what must not
## change under way is in [param how]: yaw, middle, radius, planted, times ([closes, strike,
## strike, strike, cut]), rich, dusk (the dark over the hero's own picture).
static func open(field: Node3D, at: Vector3, how: Dictionary) -> Node3D:
	var stage: Node3D = new()
	stage.name = "PhoenixStage"
	field.add_child(stage)
	stage.global_position = at
	stage._build(how)
	return stage


## Its meshes, sculpted ahead of the first cast (AscendUlt.warm_class, by the skill's warm()).
static func warm(slicer: SceneTree = null) -> void:
	await FirePhoenix.warm(slicer)
	for kind in ["cracks", "wings", "wall", "sword", "feathers"]:
		mesh(kind)
		await FrameSlicer.pace(slicer)


func _build(how: Dictionary) -> void:
	yaw = float(how.get("yaw", 0.0))
	_turn = Basis(Vector3.UP, yaw)
	middle = how.get("middle", Vector3.ZERO)
	radius = float(how.get("radius", RING))
	planted = how.get("planted", planted)
	rich = bool(how.get("rich", true))
	var times: Array = how.get("times", [closes] + strikes + [cuts])
	closes = float(times[0])
	strikes = times.slice(1, 1 + VOLLEYS)
	cuts = float(times.back())
	# The last number is the order they are drawn in: the damage numbers (1 and up) stay on top.
	if bool(how.get("dusk", false)):
		_add("dusk", mesh("card"), CUT, {"dusk": true, "fade": 1.0}, -13)
	_add("ground", mesh("ground"), FIRE, {"mode": GROUND, "ring": Vector4(middle.x, middle.z, radius, 0.5), "lay": Vector4(JOINS + PI, TAU, 0.0, 0.0)}, -8)
	_add("cracks", mesh("cracks"), FIRE, {"mode": CRACK, "lit": 20.0}, -7)
	_add("wings", mesh("wings"), FIRE, {"mode": WALL, "tall": 2.7}, -4)
	_add("wall", mesh("wall"), FIRE, {"mode": WALL, "tall": 3.2}, -4)
	for label in ["cracks", "wings"]:
		(_nodes[label] as Node3D).position = _turn * SPLIT
	(_nodes.wall as Node3D).position = _turn * middle
	(_nodes.wall as Node3D).scale = Vector3(radius, 1.0, radius)
	var count := VOLLEYS * (RANK if rich else RANK_LEAN)
	_steel = _many("swords", mesh("sword"), STEEL, {}, count + 1, -3)
	_cards = _many("cards", mesh("card"), FIRE, {"mode": CARD}, count, -1)
	for i in count:
		_cards.set_instance_custom_data(i, Color(999.0, 999.0, 0.0, 0.0))
		_swords.append({"loose": cuts, "out": 999.0})
	bird = FirePhoenix.call_up(self, _flight(), yaw, 1.0, rich)
	_show(0.0)


func _add(label: String, shape: Mesh, shader: Shader, params: Dictionary, order: int) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = shape
	_place(node, label, shader, params, order)
	return node


func _many(label: String, shape: Mesh, shader: Shader, params: Dictionary, count: int, order: int) -> MultiMesh:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.mesh = shape
	multi.instance_count = count
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	_place(node, label, shader, params, order)
	node.rotation = Vector3.ZERO
	return multi


func _place(node: GeometryInstance3D, label: String, shader: Shader, params: Dictionary, order: int) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = order
	for key in params:
		mat.set_shader_parameter(key, params[key])
	node.name = label.capitalize()
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-30, -4, -30), Vector3(60, 24, 60))
	node.rotation.y = yaw
	add_child(node)
	VfxBudget.track_decoration(node)
	_mats[label] = mat
	_nodes[label] = node


func _set_all(label: String, params: Dictionary) -> void:
	if _mats.has(label):
		for key in params:
			(_mats[label] as ShaderMaterial).set_shader_parameter(key, params[key])


## A piece whose part is over leaves at once: its draw and its room are free again.
func _drop(label: String) -> void:
	if _nodes.has(label):
		(_nodes[label] as Node).queue_free()
		_nodes.erase(label)
		_mats.erase(label)


func _process(delta: float) -> void:
	clock += delta
	if clock >= cuts + AFTER or (_left_at >= 0.0 and clock >= _left_at + 0.3):
		queue_free()
		return
	_show(clock)


## A cast cut short: everything burns away at once.
func leave() -> void:
	if _left_at < 0.0:
		_left_at = clock


func _show(now: float) -> void:
	var gone := clampf((now - _left_at) / 0.3, 0.0, 1.0) if _left_at >= 0.0 else 0.0
	var fade := 1.0 - gone
	if is_instance_valid(bird):
		bird.burnt = gone
		bird.fly(now)
	var since := now - cuts
	# As the cut goes out the field sinks a shade deeper for a breath: the line alone is bright.
	_set_all("dusk", {"fade": fade * (1.0 - smoothstep(0.15, 1.1, since)) * (1.0 + 0.4 * smoothstep(-0.12, 0.02, since))})
	# The ring runs behind the tail, then its two ends rush together.
	var laid := 0.4 * clampf((now - 0.68) / (closes - 0.92), 0.0, 1.0) + 0.6 * pow(clampf((now - closes + 0.42) / 0.42, 0.0, 1.0), 1.4)
	var dying := smoothstep(0.1, 1.0, since)
	_set_all("ground", {"clock": now, "lit": laid, "spent": dying, "fade": fade * (1.0 - smoothstep(0.9, AFTER - 0.1, since)),
			"lay": Vector4(JOINS + PI, TAU, middle.z, smoothstep(0.12, 0.3, since) * (1.0 - smoothstep(0.5, 1.7, since)))})
	_set_all("wall", {"clock": now, "lit": laid * 1.25, "spent": dying, "fade": fade})
	_set_all("cracks", {"clock": now, "spent": smoothstep(0.15, 1.3, now), "fade": fade})
	_set_all("wings", {"clock": now, "lit": now * 5.5, "spent": smoothstep(0.32, 0.8, now), "fade": fade})
	if now > 1.3:
		_drop("cracks")
		_drop("wings")
	if since > 1.05:
		_drop("wall")
		_drop("dusk")
	_set_all("feathers", {"clock": since, "fade": fade})
	_set_all("cards", {"clock": now, "fade": fade})
	_set_all("swords", {"clock": now})
	if _nodes.has("cut"):
		_set_all("cut", {"clock": since, "drawn": clampf(since / 0.05 + 0.25, 0.0, 1.0), "gap": 1.15 * (1.0 - pow(1.0 - clampf((since - 0.1) / 0.5, 0.0, 1.0), 2.4)),
				"spent": smoothstep(0.24, 0.72, since), "fade": fade})
		if since > 0.75:
			_drop("cut")
	_forge(now, gone)


# ---------------------------------------------------------------------------
# What the skill tells it
# ---------------------------------------------------------------------------

## The phoenix's feathers come loose: each sword starts from its place in the open wing.
func loosen() -> void:
	var per := _swords.size() / VOLLEYS
	var view := get_viewport().get_visible_rect().size
	var wide := clampf(view.x / maxf(view.y, 1.0) / 1.7, 0.4, 1.0)
	for i in _swords.size():
		var volley := i % VOLLEYS
		var m := i / VOLLEYS
		var s: Dictionary = _swords[i]
		s.loose = clock + 0.012 * float(i)
		s.wing = _in_wing(i)
		# Its rank: the three stand out to both sides of the field like a second pair of wings,
		# every blade turned on the foes.
		var side := 1.0 if m % 2 == 0 else -1.0
		var a := lerpf(0.5, 1.95, (float(m / 2) + 0.5) / ceilf(per * 0.5))
		var out := Vector3(sin(a) * side, 0.0, -cos(a))
		var spot: Vector3 = middle + out * (radius * 0.72 + [0.6, 2.0, 3.4][volley] * wide) + Vector3.UP * [1.5, 2.3, 3.1][volley]
		spot.y = clampf(spot.y, 0.8, maxf(0.8, GodSkillArt.headroom(self, global_position + _turn * Vector3(spot.x, 0.0, spot.z)) - 2.4))
		s.rank = Transform3D(_blade(out * 0.75 + Vector3.UP, Vector3(0.0, 0.5, 1.0)), spot)
		s.at = 999.0


## Volley [param volley] dives on [param spots] (on the field, feet of the foes; none: it stands
## round the middle): it strikes DIVE seconds from now.
func dive(volley: int, spots: Array[Vector3], bodies: Array[float]) -> void:
	var per := _swords.size() / VOLLEYS
	var dice := RandomNumberGenerator.new()
	dice.seed = 7 + volley
	for m in per:
		var i := m * VOLLEYS + volley
		var s: Dictionary = _swords[i]
		if not s.has("rank"):
			continue
		var foot := Vector3.ZERO
		var lean := Vector3.ZERO
		if m < spots.size():
			# In the foe: the three volleys from three sides, the hilts leaning out.
			var a := TAU * (float(volley) / VOLLEYS + 0.13 * float(m)) + 0.5
			var out := Vector3(sin(a), 0, cos(a) * 0.8)
			foot = _turn.inverse() * (spots[m] - global_position) + out * bodies[m] * 0.55
			lean = out * 0.42
		else:
			# The others stand round them, inside the fire.
			var left := per - spots.size()
			var a := (float(m - spots.size()) + float(volley) / VOLLEYS + 0.2) / float(left) * TAU + dice.randf_range(-0.08, 0.08)
			var far := radius * dice.randf_range(0.66, 0.9)
			foot = middle + Vector3(sin(a) * far, 0, cos(a) * far)
			lean = Vector3(sin(a) * 0.22 + dice.randf_range(-0.08, 0.08), 0, cos(a) * 0.2)
		foot.y = -0.4
		s.stand = Transform3D(_blade(Vector3.UP + lean, Vector3(0.0, 0.1, 1.0)), foot)
		s.at = clock + DIVE + RAGGED * float(m) / per
		s.out = cuts + 0.3 + 1.25 * float((i * 7) % _swords.size()) / _swords.size()
		_cards.set_instance_transform(i, Transform3D(Basis.IDENTITY, _turn * Vector3(foot.x, 0.0, foot.z)))
		_cards.set_instance_custom_data(i, Color(s.at, s.out, float((i * 37) % 100) / 100.0, 1.35))


## The one cut.
func cut() -> void:
	var line := _add("cut", mesh("card"), CUT, {"dusk": false}, 0)
	line.position = _turn * (middle + Vector3.UP * 1.1)
	if rich:
		_add("feathers", mesh("feathers"), FIRE, {"mode": FEATHER}, 0)
		(_nodes.feathers as Node3D).position = _turn * middle


# ---------------------------------------------------------------------------
# The swords
# ---------------------------------------------------------------------------

## A blade whose hilt points along [param hilt], its flat turned to [param face].
static func _blade(hilt: Vector3, face: Vector3) -> Basis:
	var y := hilt.normalized()
	var x := y.cross(face).normalized()
	return Basis(x, y, x.cross(y))


## Where sword [param i] sits in the open wing now, seen from the camera.
func _in_wing(i: int) -> Transform3D:
	var side := 1.0 if i % 2 == 0 else -1.0
	var s := FirePhoenix.sword((i / 2) % FirePhoenix.SWORDS)
	var hand: Transform3D = (bird.bones as Array)[2] if is_instance_valid(bird) and not (bird.bones as Array).is_empty() else Transform3D.IDENTITY
	var mirror := Vector3(side, 1, 1)
	var tip: Vector3 = hand * ((s.root as Vector3) + (s.dir as Vector3) * float(s.long)) * mirror
	var root: Vector3 = hand * (s.root as Vector3) * mirror
	var trunk: Transform3D = Transform3D(_turn.inverse(), Vector3.ZERO) * (bird.trunk as Transform3D) if is_instance_valid(bird) else Transform3D(Basis.IDENTITY, Vector3.UP * 4.0)
	return Transform3D(_blade(trunk.basis * (root - tip), trunk.basis.y), trunk * tip)


## Lays every sword where it is at [param now]: in the wing, on its way to its rank, hanging,
## diving, standing, going out.
func _forge(now: float, gone: float) -> void:
	var last := _swords.size()
	for i in last:
		var s: Dictionary = _swords[i]
		if now < float(s.loose) or not s.has("rank"):
			_steel.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.DOWN * 5.0))
			continue
		var wing: Transform3D = s.wing
		var rank: Transform3D = s.rank
		var f := 1.0 - pow(1.0 - clampf((now - float(s.loose)) / 0.42, 0.0, 1.0), 3.0)
		var pose := Transform3D(Basis(wing.basis.get_rotation_quaternion().slerp(rank.basis.get_rotation_quaternion(), smoothstep(0.0, 1.0, f))),
				wing.origin.lerp(rank.origin, f) + Vector3.UP * sin(f * PI) * 0.8)
		pose.origin.y += sin(now * 5.0 + float(i)) * 0.07
		var size := lerpf(0.95, 1.08, f)
		var glow := 0.5 * (1.0 - f)
		var long := 1.0
		if s.has("stand"):
			var stand: Transform3D = s.stand
			var left := (float(s.at) - now) / DIVE
			if left > 0.0:
				# Drawn back a hand's breadth, then down.
				var d := clampf(1.0 - left, 0.0, 1.0)
				var run := d * d * d - 0.09 * sin(minf(d * 2.2, 1.0) * PI)
				pose = Transform3D(Basis(pose.basis.get_rotation_quaternion().slerp(stand.basis.get_rotation_quaternion(), smoothstep(0.0, 0.5, d))), pose.origin.lerp(stand.origin, run))
				glow = 0.45 * d
				long = 1.0 + 0.35 * d * d
			else:
				var after := now - float(s.at)
				pose = stand
				pose.basis = Basis(stand.basis.z, sin(after * 46.0) * 0.12 * exp(-after * 9.0)) * stand.basis
				glow = 0.75 * exp(-after * 6.0)
		glow = maxf(glow, 0.8 * exp(-pow((now - cuts) * 7.0, 2.0)))
		var burnt := clampf((now - float(s.out)) / 0.45, 0.0, 1.0)
		_lay(i, pose, Vector3(size, size * long, size), maxf(burnt, gone), glow, float((i * 29) % 100) / 100.0)
	# The hero's own, planted since the wind-up: the phoenix goes into it, and the cut comes out.
	var fed := smoothstep(cuts - 0.2, cuts - 0.02, now)
	_lay(last, Transform3D(_blade(Vector3(0.1, 1.0, 0.02), Vector3(0.0, 0.1, 1.0)), planted + Vector3.DOWN * 0.45), Vector3.ONE * (1.08 + 0.12 * fed), maxf(clampf((now - cuts - 0.02) / 0.4, 0.0, 1.0), gone), maxf(fed * 1.4, 0.5 * exp(-now * 4.0)), 0.3)


func _lay(i: int, pose: Transform3D, size: Vector3, burnt: float, glow: float, seed_value: float) -> void:
	_steel.set_instance_transform(i, Transform3D(_turn * pose.basis * Basis.from_scale(size), _turn * pose.origin))
	_steel.set_instance_custom_data(i, Color(burnt, glow, seed_value, 0.0))


# ---------------------------------------------------------------------------
# The phoenix's way
# ---------------------------------------------------------------------------

## A point of the ring, [param a] radians from its far side by the left.
func _round(a: float, high: float) -> Vector3:
	return middle + Vector3(-sin(a) * radius, high, -cos(a) * radius)


func _flight() -> Dictionary:
	var hilt := planted + Vector3(0.0, 2.9, 0.0)
	var points: Array[Vector3] = [Vector3(0.0, -3.0, 4.2), Vector3(0.0, -1.3, 1.5), Vector3(-0.3, 1.9, -1.5),
			_round(JOINS, 3.3), _round(1.57, 3.0), _round(2.2, 2.8), _round(2.9, 2.8), _round(3.6, 2.9), _round(4.2, 3.0),
			Vector3(2.4, 3.0, 1.2), Vector3(0.7, 3.4, -1.9), Vector3(-0.8, 4.1, -4.4),
			Vector3(-4.4, 5.2, -5.6), Vector3(-8.0, 6.2, -4.0), Vector3(-7.4, 6.2, -1.2), hilt, hilt + Vector3(4.0, -1.8, 1.7)]
	# Never out of the picture's top, however the player has set the camera.
	for i in points.size():
		if points[i].y > 3.0 and is_inside_tree():
			points[i].y = clampf(points[i].y, 2.6, maxf(2.6, GodSkillArt.headroom(self, global_position + _turn * Vector3(points[i].x, 0.0, points[i].z), 0.1)))
	var backs: Array[Vector3] = [Vector3(0, 1, 0.3), Vector3(0, 1, 0.3), Vector3(-0.3, 1, 0.5)]
	for a: float in [JOINS, 1.57, 2.2, 2.9, 3.6, 4.2]:
		backs.append(Vector3(sin(a) * 0.55, 1.0, cos(a) * 0.55))
	backs.append_array([Vector3(-0.35, 1, 0.3), Vector3(0, 0.8, 0.6), Vector3(-0.3, 0.8, 0.5), Vector3(-0.6, 0.9, 0.5), Vector3(0.6, 1.0, 0.4), Vector3(0.7, 1, 0.3), Vector3(0.3, 1, 0.4), Vector3(0, 1, 0.4)])
	var open_at := closes + 0.35
	var go: float = strikes[0] - 0.12
	return {"points": points, "backs": backs, "keys": [
		[0.0, 0.8, 1.3, 0.35, 1.5, 0.5, 0.0, 0.0, -0.5, 0.0, 0.35],
		[0.3, 2.0, 1.2, 0.95, 1.7, 0.7, 0.1, 0.0, -0.5, 0.0, 0.4],
		[0.6, 3.1, 1.0, 0.85, 1.6, 0.9, 0.0, 0.0, -0.6, 0.0, 0.46],
		[closes - 0.1, 8.2, 1.0, 0.7, 1.5, 1.0, 0.0, 0.0, -0.6, 0.0, 0.46],
		[open_at, 9.85, 1.42, 0.2, 0.8, 1.6, 0.08, 0.7, -0.5, -0.9, 0.0],
		[go, 10.3, 1.42, 0.16, 0.8, 1.6, 0.08, 0.7, -0.5, -0.9, 0.0],
		[cuts - 0.62, 12.6, 1.05, 0.8, 1.7, 0.7, 0.0, 0.0, -0.6, 0.0, 0.46],
		[cuts - 0.42, 13.9, 0.2, 0.2, 1.2, 0.2, 0.0, 0.0, -0.9, 0.0, 0.8],
		[cuts - 0.08, 14.8, 0.0, 0.0, 1.0, 0.1, 0.0, 0.0, -1.0, 0.0, 0.9, 0.0],
		[cuts + 0.06, 15.2, 0.0, 0.0, 1.0, 0.1, 0.0, 0.0, -1.0, 0.0, 0.9, 1.0],
	]}


# ---------------------------------------------------------------------------
# The shapes
# ---------------------------------------------------------------------------

static func mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"card":
				_meshes[kind] = _quad(Vector2(-0.5, -0.5), Vector2(0.5, 0.5), Rect2(0, 0, 1, 1), false)
			"ground":
				_meshes[kind] = _quad(Vector2(-19, -19), Vector2(19, 19), Rect2(-19, -19, 38, 38), true)
			"cracks":
				_meshes[kind] = _crack_mesh()
			"wings":
				_meshes[kind] = _wing_fire()
			"wall":
				_meshes[kind] = _ring_fire()
			"sword":
				_meshes[kind] = _sword_mesh()
			"feathers":
				_meshes[kind] = _feather_mesh()
	return _meshes[kind]


static func _quad(a: Vector2, b: Vector2, uv: Rect2, flat: bool) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array()
	var t := PackedVector2Array()
	for k: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var p := a + (b - a) * k
		v.append(Vector3(p.x, 0.045, p.y) if flat else Vector3(p.x, -p.y, 0.0))
		t.append(uv.position + uv.size * k)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = t
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


## The lines of the phoenix's own open wings, laid on the ground: [points, half width where it
## starts, where it ends].
static func _wing_lines() -> Array:
	var out := []
	for side: float in [-1.0, 1.0]:
		var on := Vector3(side, 1, 1)
		var arm: Array[Vector3] = [Vector3(0.1, 0, 0.0), Vector3(1.3, 0, -0.85), Vector3(2.6, 0, -1.5), Vector3(3.6, 0, -1.4)]
		out.append([arm.map(func(p: Vector3) -> Vector3: return p * on), 0.2, 0.17])
		for i in 10:
			var a := lerpf(-0.62, 1.32, pow(float(i) / 9.0, 0.9))
			var root := Vector3(lerpf(3.6, 2.5, float(i) / 9.0), 0, lerpf(-1.4, -1.45, float(i) / 9.0))
			var dir := Vector3(cos(a), 0, sin(a))
			var long: float = [3.9, 4.2, 4.3, 4.2, 4.0, 3.8, 3.5, 3.3, 3.1, 2.9][i]
			out.append([[root * on, (root + dir * long * 0.5 + Vector3(-dir.z, 0, dir.x) * 0.18) * on, (root + dir * long + Vector3(-dir.z, 0, dir.x) * 0.55) * on], 0.14, 0.02])
		for i in 5:
			var u := (float(i) + 0.5) / 5.0
			var root := Vector3(lerpf(2.2, 0.55, u), 0, lerpf(-1.35, -0.3, u))
			out.append([[root * on, (root + Vector3(0.12, 0, 1.1)) * on, (root + Vector3(-0.05, 0, lerpf(2.4, 1.9, u))) * on], 0.11, 0.02])
	for x: float in [-1.0, 0.0, 1.0]:
		out.append([[Vector3(0, 0, 0.2), Vector3(x * 0.4, 0, 2.2), Vector3(x * 1.7, 0, 4.4 + 1.2 * (1.0 - absf(x))), Vector3(x * 3.1, 0, 5.6 + 1.6 * (1.0 - absf(x)))], 0.15, 0.03])
	out.append([[Vector3(0, 0, 0.2), Vector3(0, 0, -1.2), Vector3(0.15, 0, -2.2)], 0.16, 0.04])
	return out


## The split earth: jagged ribbons along those lines.
static func _crack_mesh() -> ArrayMesh:
	var dice := RandomNumberGenerator.new()
	dice.seed = 12
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array()
	var t := PackedVector2Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()
	for line: Array in _wing_lines():
		var way: Array = line[0]
		var steps := 4 * way.size()
		var seed_value := dice.randf()
		for i in steps + 1:
			var f := float(i) / steps
			var here := FirePhoenix._bend(way, f)
			var dir := (FirePhoenix._bend(way, minf(f + 0.05, 1.0)) - FirePhoenix._bend(way, maxf(f - 0.05, 0.0))).normalized()
			var across := Vector3(-dir.z, 0, dir.x)
			here += across * dice.randf_range(-0.1, 0.1) * (1.0 if i > 0 and i < steps else 0.0)
			# Wider than it glows: the dark lips of the split are drawn in it too.
			var half := lerpf(line[1], line[2], f) * dice.randf_range(0.8, 1.25) * 1.9
			for x: float in [-1.0, 1.0]:
				v.append(here + across * x * half + Vector3.UP * 0.07)
				t.append(Vector2(x, here.length()))
				c.append(Color(seed_value, 0, 0))
			if i > 0:
				var b := v.size() - 4
				ix.append_array([b, b + 1, b + 3, b, b + 3, b + 2])
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = t
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_INDEX] = ix
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


## Fire standing up along the wings' lines.
static func _wing_fire() -> ArrayMesh:
	var strips := []
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	for line: Array in _wing_lines():
		var way: Array = line[0]
		var strip := []
		var steps := 8
		for i in steps + 1:
			var f := float(i) / steps
			var here := FirePhoenix._bend(way, f)
			strip.append([here, clampf(here.length() / 9.0, 0.0, 1.0), (0.25 + 0.75 * sin(clampf(f * 0.9 + 0.1, 0.0, 1.0) * PI)) * dice.randf_range(0.7, 1.15)])
		strips.append(strip)
	return _standing(strips)


## The ring of fire, a metre in radius (its node is scaled): lower on the camera's side.
static func _ring_fire() -> ArrayMesh:
	var strip := []
	var dice := RandomNumberGenerator.new()
	dice.seed = 3
	for i in 97:
		var f := float(i) / 96.0
		var a := JOINS + TAU * f
		strip.append([Vector3(-sin(a), 0, -cos(a)), f, lerpf(0.7, 1.15, 0.5 + 0.5 * cos(a)) * dice.randf_range(0.85, 1.12)])
	return _standing([strip], RING)


## Standing strips of [place, when it takes fire (0..1), how high] (phoenix_fire's WALL).
static func _standing(strips: Array, scale_by := 1.0) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array()
	var t := PackedVector2Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()
	var run := 0.0
	for strip: Array in strips:
		run += 5.3
		for i in strip.size():
			if i > 0:
				run += (strip[i][0] as Vector3).distance_to(strip[i - 1][0]) * scale_by
			for y: float in [0.0, 1.0]:
				v.append(strip[i][0])
				t.append(Vector2(run, y))
				c.append(Color(strip[i][1], minf(float(strip[i][2]) * 0.7, 1.0), 0))
			if i > 0:
				var b := v.size() - 4
				ix.append_array([b, b + 1, b + 3, b, b + 3, b + 2])
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = t
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_INDEX] = ix
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


## A sword feather, its tip at the origin, its hilt up: a blade ground to a ridge, a golden guard
## like two small wings, a feather for a grip. COLOR.g the part, COLOR.a which flat is lit.
static func _sword_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var guard := 2.7
	# [height, half width]
	var blade := [[0.0, 0.0], [0.24, 0.1], [0.7, 0.19], [1.3, 0.235], [1.9, 0.215], [2.4, 0.185], [guard, 0.17]]
	for face: float in [1.0, -1.0]:
		for i in blade.size() - 1:
			var y0: float = blade[i][0]
			var y1: float = blade[i + 1][0]
			var w0: float = blade[i][1]
			var w1: float = blade[i + 1][1]
			for side: float in [1.0, -1.0]:
				var nor := Vector3(side * 0.55, 0, face).normalized()
				var c := Color(0, 0, 0, 1.0 if side * face > 0.0 else 0.0)
				_face(st, nor, c, [Vector3(side * w0, y0, 0), Vector3(0, y0, face * w0 * 0.3), Vector3(0, y1, face * w1 * 0.3), Vector3(side * w1, y1, 0)],
						[Vector2(0, 1.0 - y0 / guard), Vector2(1, 1.0 - y0 / guard), Vector2(1, 1.0 - y1 / guard), Vector2(0, 1.0 - y1 / guard)])
	# The guard: two slender wings that dip over the blade and turn up at their ends.
	var golden := Color(0, 1.0 / 16.0, 0, 1)
	var wing := [[0.0, 0.0, 0.13], [0.2, -0.05, 0.1], [0.4, -0.04, 0.065], [0.56, 0.08, 0.0]]
	for side: float in [1.0, -1.0]:
		for face: float in [1.0, -1.0]:
			for i in wing.size() - 1:
				var a: Array = wing[i]
				var b: Array = wing[i + 1]
				var deep := 0.07 - 0.02 * i
				_face(st, Vector3(0, 0.35, face).normalized(), golden, [Vector3(side * a[0], guard + a[1] - a[2], 0), Vector3(side * a[0], guard + a[1], face * deep), Vector3(side * b[0], guard + b[1], face * (deep - 0.02)), Vector3(side * b[0], guard + b[1] - b[2], 0)],
						[Vector2(0, 0), Vector2(0, 0.6), Vector2(0, 0.6), Vector2(0, 0)])
				_face(st, Vector3(0, 0.8, face).normalized(), golden, [Vector3(side * a[0], guard + a[1], face * deep), Vector3(side * a[0], guard + a[1] + a[2] * 0.6, 0), Vector3(side * b[0], guard + b[1] + b[2] * 0.6, 0), Vector3(side * b[0], guard + b[1], face * (deep - 0.02))],
						[Vector2(0, 0.6), Vector2(0, 1), Vector2(0, 1), Vector2(0, 0.6)])
	# The quill: one long feather, a little bent.
	var vane := Color(0, 2.0 / 16.0, 0, 1)
	var quill := [[0.05, 0.0, 0.03], [0.3, 0.01, 0.115], [0.62, 0.04, 0.13], [0.9, 0.09, 0.085], [1.1, 0.15, 0.0]]
	for face: float in [1.0, -1.0]:
		for side: float in [1.0, -1.0]:
			for i in quill.size() - 1:
				var a: Array = quill[i]
				var b: Array = quill[i + 1]
				_face(st, Vector3(side * 0.4, 0, face).normalized(), vane, [Vector3(a[1], guard + a[0], face * 0.03), Vector3(a[1] + side * a[2], guard + a[0], 0), Vector3(b[1] + side * b[2], guard + b[0], 0), Vector3(b[1], guard + b[0], face * 0.03 if i < 3 else 0.0)],
						[Vector2(1, a[0] / 1.1), Vector2(0, a[0] / 1.1), Vector2(0, b[0] / 1.1), Vector2(1, b[0] / 1.1)])
	return st.commit()


## Four corners, wound to face the way [param nor] does.
static func _face(st: SurfaceTool, nor: Vector3, c: Color, p: Array, t: Array) -> void:
	var over := ((p[1] as Vector3) - (p[0] as Vector3)).cross((p[2] as Vector3) - (p[0] as Vector3))
	if over.length_squared() < 0.0000000001:
		over = ((p[2] as Vector3) - (p[0] as Vector3)).cross((p[3] as Vector3) - (p[0] as Vector3))
	var order := [0, 2, 1, 0, 3, 2] if over.dot(nor) > 0.0 else [0, 1, 2, 0, 2, 3]
	for k: int in order:
		st.set_normal(nor)
		st.set_color(c)
		st.set_uv(t[k])
		st.add_vertex(p[k])


## The feathers of fire that drift down after the cut (UV2: when, how long; COLOR: its dice).
static func _feather_mesh() -> ArrayMesh:
	var dice := RandomNumberGenerator.new()
	dice.seed = 21
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array()
	var t := PackedVector2Array()
	var t2 := PackedVector2Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()
	for i in 26:
		var a := float(i) * 2.39996
		var far := 8.5 * sqrt((float(i) + 0.5) / 26.0)
		var at := Vector3(sin(a) * far, dice.randf_range(2.6, 5.2), cos(a) * far * 0.8)
		var own := Color(dice.randf(), dice.randf(), dice.randf())
		var when := Vector2(dice.randf_range(0.05, 0.6), dice.randf_range(1.0, 1.7))
		for k: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			v.append(at)
			t.append(k)
			t2.append(when)
			c.append(own)
		var b := i * 4
		ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = t
	arrays[Mesh.ARRAY_TEX_UV2] = t2
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_INDEX] = ix
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out
