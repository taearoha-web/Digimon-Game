class_name FoxFx
extends RefCounted
## The art of the nine-tailed fox's fight: the warnings on the ground, the wind-ups at its
## mouth, tails and paws, and the blows (FoxMoves' shapes). Pictures only: nothing here hurts.
## Every call is safe on any device: it draws less, or nothing, at low quality, in the safe
## picture and under memory pressure. `fox`: the boss's Mob (its visual is a NineTailFoxVisual).
##
## The look: vermilion ink and gold for what hurts, blue-white foxfire on its edges, crimson for
## the blood moon, still blue-white water for its safe circles. The warnings and the safe
## circles are the fight's rules, so they are drawn in full on every device; everything else
## thins out with the quality (combat/fox_fx/_kit.gd: level, meshes, clock).
## Draws: a warning 1 (the moon 2), a wind-up 1, a blow 1 to 4. Every node keeps its own clock
## and frees itself; `stop` ends the warnings and wind-ups of a move that was cut short.

const K := preload("res://combat/fox_fx/_kit.gd")
const WARN := preload("res://shaders/fox_fx_warn.gdshader")
const MOON := preload("res://shaders/fox_fx_moon.gdshader")
## How high over the court the warnings lie.
const LIFT := 0.09
## Seconds a warning takes to leave once its last shape has landed.
const LEAVE := 0.25
## Group of the nodes `stop` removes.
const CAST_GROUP := &"fox_fx_cast"
## Farther than this from the blow the camera stays still.
const SHAKE_REACH := 70.0
## The least time between two flashes of the whole screen (never a flicker).
const FLASH_GAP := 2500

const SIGN := {"claw": 1.0, "beam": 2.0, "tails": 2.0, "rain": 3.0, "spirits": 3.0}

static var _flash_ms := -100000


# ---------------------------------------------------------------------------
# The warning
# ---------------------------------------------------------------------------

## The warning of a move: every shape on the ground, filling up until it lands (`lead`
## seconds plus the shape's own `at`). Frees itself. null when nothing is drawn.
static func telegraph(parent: Node3D, kind: String, shapes: Array, lead: float) -> Node3D:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree() or shapes.is_empty():
		return null
	if not K.ready_for_level():
		_rebuild(parent.get_tree())
	var last := 0.0
	for s in shapes:
		last = maxf(last, float(s.get("at", 0.0)))
	var at: Vector3 = shapes[0].c
	var root := K.clock(parent, "FoxWarning", at, 0.0, lead + last + LEAVE)
	root.add_to_group(CAST_GROUP)
	root.set_meta("kind", kind)
	var plain: Array = []
	for s in shapes:
		if String(s.type) == "outside":
			_moon_floor(root, s, lead + float(s.get("at", 0.0)))
			_wards(root, s, lead + float(s.get("at", 0.0)), false)
		else:
			plain.append(s)
	if not plain.is_empty():
		K.layer(root, "Ink", warning_mesh(kind, plain, at, lead), K.material(WARN), -1)
	return root


## Ends every warning and wind-up under [param parent] now (the fox fell, the move was cut).
static func stop(parent: Node) -> void:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	for node in parent.get_tree().get_nodes_in_group(CAST_GROUP):
		if parent == node.get_parent() or parent.is_ancestor_of(node):
			node.queue_free()


## One mesh for all [param shapes], placed round [param origin]: a flat sheet for each (the
## shader draws the exact shape on it) and the foxfire standing on its rim.
static func warning_mesh(kind: String, shapes: Array, origin: Vector3, lead: float) -> ArrayMesh:
	var s := K.Q.Sheet.new()
	var tone := 1.0 if kind == "spirits" else 0.0
	var box := AABB(Vector3.ZERO, Vector3.ZERO)
	for i in shapes.size():
		var sh: Dictionary = shapes[i]
		var c: Vector3 = sh.c - origin
		c.y = LIFT + 0.0015 * float(i)
		var land := lead + float(sh.get("at", 0.0))
		var ahead: Vector3 = sh.get("dir", Vector3.BACK)
		ahead = Vector3(ahead.x, 0, ahead.z).normalized()
		var side := Vector3(ahead.z, 0, -ahead.x)
		var type := 0.0
		var x0 := 0.0
		var x1 := 0.0
		var y0 := 0.0
		var y1 := 0.0
		var a := Vector4(0, 0, 0, fposmod(float(i) * 0.37, 1.0))
		var b := Vector4(0, 0, float(SIGN.get(kind, 0.0)), 0)
		match String(sh.type):
			"circle":
				a.y = float(sh.r)
				x1 = a.y
				x0 = -x1
				y0 = -x1
				y1 = x1
			"fan":
				type = 1.0
				a.y = float(sh.r)
				a.z = float(sh.half)
				x1 = a.y * (sin(a.z) if a.z < PI * 0.5 else 1.0)
				x0 = -x1
				y0 = minf(-0.5, a.y * cos(a.z))
				y1 = a.y
			"line":
				type = 2.0
				a.y = float(sh.len)
				a.z = float(sh.w)
				x1 = a.z * 0.5
				x0 = -x1
				y1 = a.y
				# Strips from one spot share their rims: each draws its half up to the next one.
				b.x = _neighbour(shapes, i, -1.0)
				b.y = _neighbour(shapes, i, 1.0)
		a.x = type
		var m := 0.1
		for q in K.CELL:
			var p := Vector2(lerpf(x0 - m, x1 + m, q.x), lerpf(y0 - m, y1 + m, q.y))
			s.put(c + side * p.x + ahead * p.y, Color(tone, 0, 0), p, Vector2(0, land), a, b)
		var rim := outline(sh, 14 if K.level() == 0 else 26)
		var along := 0.0
		var tall := 1.15 if type == 2.0 and a.z > 6.0 else (0.8 if type == 0.0 else 0.95)
		for k in rim.size() - 1:
			var p0: Vector2 = rim[k]
			var p1: Vector2 = rim[k + 1]
			var l := p0.distance_to(p1)
			var mid := (p0 + p1) * 0.5
			var world: Vector3 = sh.c + side * mid.x + ahead * mid.y
			if type == 2.0 and _inside_other(shapes, i, world):
				along += l
				continue
			for q in K.CELL:
				var p := p0.lerp(p1, q.x)
				s.put(c + side * p.x + ahead * p.y, Color(tone, 0, 0), Vector2(along + l * q.x, q.y), Vector2(1, land), Vector4(type, a.y, a.z, tall), b)
			along += l
		box = box.expand(c + side * x0 + ahead * y1).expand(c + side * x1 + ahead * y1).expand(c + side * x0 + ahead * y0).expand(c + side * x1 + ahead * y0)
	return K.sealed(s, box.grow(1.5))


## The rim of a shape in its own metres (x across, y ahead), a little inside its true edge.
static func outline(shape: Dictionary, segments: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	match String(shape.type):
		"circle", "outside":
			for i in segments + 1:
				out.append(Vector2.from_angle(TAU * float(i) / segments) * (float(shape.r) - 0.08))
		"fan":
			var r := float(shape.r) - 0.08
			var half := float(shape.half)
			for i in 9:
				out.append(Vector2(sin(-half), cos(-half)) * r * float(i) / 8.0)
			for i in range(1, segments):
				var a := lerpf(-half, half, float(i) / segments)
				out.append(Vector2(sin(a), cos(a)) * r)
			for i in 9:
				out.append(Vector2(sin(half), cos(half)) * r * (1.0 - float(i) / 8.0))
		"line":
			var x := float(shape.w) * 0.5 - 0.08
			var len_ := float(shape.len)
			for i in 13:
				out.append(Vector2(-x, len_ * float(i) / 12.0))
			for i in range(1, 4):
				out.append(Vector2(lerpf(-x, x, float(i) / 3.0), len_ - 0.08))
			for i in range(1, 13):
				out.append(Vector2(x, len_ * (1.0 - float(i) / 12.0)))
	return out


## The angle to the nearest strip on one side of strip [param i] from the same spot, 0: none.
static func _neighbour(shapes: Array, i: int, side: float) -> float:
	var me: Dictionary = shapes[i]
	var best := 0.0
	for j in shapes.size():
		if j == i or String(shapes[j].type) != "line" or not (shapes[j].c as Vector3).is_equal_approx(me.c):
			continue
		var a := (me.dir as Vector3).signed_angle_to(shapes[j].dir, Vector3.UP) * side
		if a > 0.001 and a < 1.5 and (best == 0.0 or a < best):
			best = a
	return best


static func _inside_other(shapes: Array, i: int, at: Vector3) -> bool:
	for j in shapes.size():
		if j != i and String(shapes[j].type) == "line" and FoxMoves.hits(shapes[j], at):
			return true
	return false


## The crimson flood with the safe circles left out of it.
static func _moon_floor(root: K.Clock, shape: Dictionary, land: float, blow := false, life := 1.6) -> void:
	var mesh := ArrayMesh.new()
	var r := float(shape.r)
	var c: Vector3 = (shape.c as Vector3) - root.global_position
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array([c + Vector3.UP * LIFT])
	var uv := PackedVector2Array([Vector2.ZERO])
	var idx := PackedInt32Array()
	var sides := 40
	var far := r / cos(PI / sides)
	for i in sides:
		var p := Vector2.from_angle(TAU * float(i) / sides) * far
		v.append(c + Vector3(p.x, LIFT, p.y))
		uv.append(p)
		idx.append_array([0, i + 1, (i + 1) % sides + 1])
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	K.layer(root, "Flood", mesh, K.material(MOON, {"safe": _safe(shape), "reach": r, "land": land, "blow": 1.0 if blow else 0.0, "life": life}), -1)


static func _wards(root: K.Clock, shape: Dictionary, land: float, blow: bool, life := 1.6) -> void:
	var node := K.layer(root, "Wards", K.mesh("ward"), K.material(K.WARD, {"safe": _safe(shape), "land": land, "blow": 1.0 if blow else 0.0, "life": life}), 3)
	node.global_position = shape.c


## The safe circles for the shaders: x, z from the shape's middle, radius.
static func _safe(shape: Dictionary) -> Array[Vector4]:
	var out: Array[Vector4] = []
	var list: Array = shape.get("safe", [])
	for i in 4:
		if i < list.size():
			var d: Vector3 = (list[i][0] as Vector3) - (shape.c as Vector3)
			out.append(Vector4(d.x, d.z, float(list[i][1]), 0))
		else:
			out.append(Vector4.ZERO)
	return out


# ---------------------------------------------------------------------------
# The wind-up
# ---------------------------------------------------------------------------

## The gathering of power on the fox itself while the warning fills.
static func windup(fox: Node3D, kind: String, shapes: Array, lead: float) -> void:
	var parent := _ground_of(fox)
	if parent == null or shapes.is_empty() or not FoxMoves.MOVES.has(kind):
		return
	var last := 0.0
	for s in shapes:
		last = maxf(last, float(s.get("at", 0.0)))
	var falls := kind in ["tails", "rain", "spirits"]
	var root := K.clock(parent, "FoxWindup", Vector3(fox.global_position.x, 0, fox.global_position.z), 0.0, lead + (last if falls else 0.0) + 0.16)
	root.add_to_group(CAST_GROUP)
	var mark: Array[Vector4] = []
	for i in 14:
		var m := Vector4.ZERO
		if falls and i < shapes.size():
			var s: Dictionary = shapes[i]
			var p: Vector3 = s.dir if kind == "tails" else s.c
			m = Vector4(p.x, p.y, p.z, lead + float(s.get("at", 0.0)))
		mark.append(m)
	var foot := Vector3(fox.global_position.x, 0, fox.global_position.z)
	var mat := K.material(K.WIND, {"lead": lead, "mark": mark, "foot": foot, "goal": foot + Vector3(0, 46, -6), "near_by": 1.0 if kind == "spirits" else 0.0})
	if kind == "tails":
		mat.set_shader_parameter("tail_len", float(shapes[0].len))
		mat.set_shader_parameter("tail_wide", float(shapes[0].w) * 1.12)
	K.layer(root, "Gather", K.mesh("wind_" + kind), mat, 2)
	var parts := _parts(kind)
	root.tick = func(_age: float) -> void:
		if not is_instance_valid(fox) or not fox.is_inside_tree() or (fox.has_method("is_dead") and fox.call("is_dead")):
			root.queue_free()
			return
		mat.set_shader_parameter("spot", _spots(fox, parts))
	root.tick.call(0.0)


static func _parts(kind: String) -> Array:
	match kind:
		"claw": return ["paw_r"]
		"beam": return ["mouth", "tail1", "tail2", "tail3", "tail4", "tail5", "tail6", "tail7", "tail8"]
		"roar": return ["mouth"]
	return ["tail0", "tail1", "tail2", "tail3", "tail4", "tail5", "tail6", "tail7", "tail8"]


static func _spots(fox: Node3D, parts: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in 9:
		out.append(part(fox, String(parts[mini(i, parts.size() - 1)])))
	return out


## Where a part of the fox is now (NineTailFoxVisual.part_at), its middle for any other body.
static func part(fox: Node3D, name: String) -> Vector3:
	var visual: Variant = fox.get("visual")
	if visual is Node3D and is_instance_valid(visual) and (visual as Node3D).is_inside_tree() and (visual as Node3D).has_method("part_at"):
		var p: Vector3 = (visual as Node3D).call("part_at", name)
		if p.is_finite():
			return p
	return fox.global_position + Vector3(0, 8, 0)


# ---------------------------------------------------------------------------
# The blows
# ---------------------------------------------------------------------------

## The blow of one shape, at the moment it lands.
static func strike(parent: Node3D, fox: Node3D, kind: String, shape: Dictionary) -> void:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree() or shape.is_empty():
		return
	var at: Vector3 = shape.c
	var yaw := 0.0
	if shape.has("dir"):
		yaw = atan2((shape.dir as Vector3).x, (shape.dir as Vector3).z)
	match kind:
		"claw":
			var root := _blow(parent, "FoxClaw", at, yaw, 1.5, "claw", float(shape.r) / FoxMoves.CLAW_R)
			_stones(root, "claw_rock", 1.45)
			_dust(root, "claw_dust", 1.3, Color("ff8440"), 9.0, Vector3(0, 0.5, 11))
			shake(root, at + (shape.dir as Vector3) * 10.0, 0.12, 0.34, 0.07)
		"tails":
			var root := _blow(parent, "FoxTail", at, yaw, 1.3, "tail", 1.0)
			root.scale = Vector3(float(shape.w) / FoxMoves.TAIL_W, 1.0, float(shape.len) / FoxMoves.TAIL_LEN)
			_stones(root, "tail_rock", 1.2)
			_dust(root, "tail_dust", 1.1, Color("ff7a3c"), 7.0, Vector3(0, 0.4, 20))
			shake(root, at + (shape.dir as Vector3) * 18.0, 0.075, 0.2, 0.05)
		"rain":
			var root := _blow(parent, "FoxRain", at, float(hash(at) % 628) / 100.0, 1.05, "rain", float(shape.r) / FoxMoves.RAIN_R)
			_dust(root, "rain_dust", 1.0, Color("9fe4ff"), 5.0, Vector3(0, 0.4, 0))
			shake(root, at, 0.05, 0.16, 0.0, 26.0)
		"spirits":
			_blow(parent, "FoxGate", at, 0.0, 1.55, "gate", float(shape.r) / 2.0)
		"beam":
			_beam(parent, fox, shape, yaw)
		"moon":
			_moonfall(parent, shape)


## A blow's node with its painted pieces.
static func _blow(parent: Node3D, label: String, at: Vector3, yaw: float, seconds: float, mesh: String, size: float) -> K.Clock:
	var root := K.clock(parent, label, at, yaw, seconds)
	root.scale = Vector3.ONE * maxf(size, 0.05)
	K.layer(root, "Paint", K.mesh(mesh), K.material(K.BLOW), 1)
	return root


static func _stones(root: K.Clock, mesh: String, seconds: float) -> void:
	if K.level() > 0 and VfxBudget.can_decorate():
		K.layer(root, "Stones", K.mesh(mesh), K.rock_material(seconds))


static func _dust(root: K.Clock, mesh: String, seconds: float, fire: Color, reach: float, from: Vector3) -> void:
	if K.level() > 0 and VfxBudget.can_decorate():
		K.layer(root, "Dust", K.mesh(mesh), K.dust_material(seconds, fire, reach, from), 0)


## The beam holds for BEAM seconds out of the fox's mouth, the court burning beside it.
const BEAM_SECONDS := 1.45

static func _beam(parent: Node3D, fox: Node3D, shape: Dictionary, yaw: float) -> void:
	var at: Vector3 = shape.c
	var root := K.clock(parent, "FoxBeam", at, yaw, 2.1)
	var len_ := float(shape.len)
	var wide := float(shape.w)
	var stretch := Vector3(wide / FoxMoves.BEAM_W, 1.0, len_ / FoxMoves.BEAM_LEN)
	var ground := K.layer(root, "Ground", K.mesh("beam_ground"), K.material(K.BLOW), 0)
	ground.scale = stretch
	if K.level() > 0:
		if VfxBudget.can_decorate():
			K.layer(root, "Stones", K.mesh("beam_rock"), K.rock_material(2.0, 0.6)).scale = stretch
		if VfxBudget.can_decorate():
			K.layer(root, "Dust", K.mesh("beam_dust"), K.dust_material(2.0, Color("ffb060"), 26.0, Vector3(0, 3.0, 26)), 1).scale = stretch
	var mat := K.material(K.BEAM, {"reach": len_, "wide": wide * 0.5, "life": BEAM_SECONDS})
	K.layer(root, "Beam", K.mesh("beam"), mat, 2)
	var aim := func(_age: float) -> void:
		if fox != null and is_instance_valid(fox) and fox.is_inside_tree():
			var p := root.global_transform.affine_inverse() * part(fox, "mouth")
			mat.set_shader_parameter("mouth", Vector3(clampf(p.x, -3.0, 3.0), clampf(p.y, 1.5, 14.0), clampf(p.z, 1.0, 12.0)))
	root.tick = aim
	aim.call(0.0)
	var mid := at + (shape.dir as Vector3) * len_ * 0.4
	shake(root, mid, 0.13, 0.4, 0.08)
	for i in 3:
		root.due.append([0.3 + 0.3 * i, func(): shake(root, mid, 0.085, 0.36, 0.0)])


static func _moonfall(parent: Node3D, shape: Dictionary) -> void:
	var at: Vector3 = shape.c
	var life := 1.9
	var root := K.clock(parent, "FoxMoonfall", at, 0.0, life)
	_moon_floor(root, shape, 0.0, true, life)
	var mat := K.material(K.BLOW, {"safe": _safe(shape)})
	K.layer(root, "Shafts", K.mesh("moon"), mat, 1).scale = Vector3(float(shape.r) / FoxMoves.MOON_R, 1, float(shape.r) / FoxMoves.MOON_R)
	_wards(root, shape, 0.0, true, life)
	flash(parent, Color(1.0, 0.45, 0.36), 0.30, 0.55)
	shake(root, at, 0.13, 0.55, 0.1, 200.0, 4.0)
	root.due.append([0.35, func(): shake(root, at, 0.08, 0.5, 0.0, 200.0)])


# ---------------------------------------------------------------------------
# Its coming, its roar, its fall, its sleep
# ---------------------------------------------------------------------------

## The seal breaking and the fox coming out at `at`.
static func emerge(parent: Node3D, at: Vector3) -> void:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var root := _blow(parent, "FoxEmerge", Vector3(at.x, 0, at.z), 0.0, 3.0, "emerge", 1.0)
	_stones(root, "emerge_rock", 2.9)
	_dust(root, "emerge_dust", 2.2, Color("7fd8ff"), 14.0, Vector3(0, 3, 0))
	flash(parent, Color(0.75, 0.93, 1.0), 0.26, 0.6)
	shake(root, at, 0.13, 0.6, 0.1, 200.0, 3.5)
	root.due.append([0.4, func(): shake(root, at, 0.08, 0.6, 0.0, 200.0)])


## A roar at the start of a phase (1, 2), or the last rage (3).
static func roar(fox: Node3D, phase: int) -> void:
	var parent := _ground_of(fox)
	if parent == null:
		return
	var at := Vector3(fox.global_position.x, 0, fox.global_position.z)
	var root := _blow(parent, "FoxRoar", at, 0.0, 2.2, "roar", 1.0)
	var paint := root.mats[0]
	paint.set_shader_parameter("hue", 1.0 if phase >= 3 else 0.0)
	var mat := K.material(K.WIND, {"lead": 5.0, "foot": at, "hue": 1.0 if phase >= 3 else 0.0})
	mat.set_shader_parameter("spot", _spots(fox, _parts("roar")))
	K.layer(root, "Air", K.mesh("wind_roar"), mat, 2)
	if phase >= 3:
		flash(parent, Color(1.0, 0.25, 0.22), 0.22, 0.6)
	shake(root, at, 0.11, 0.55, 0.04, 200.0, 2.5)
	for i in 2:
		root.due.append([0.32 + 0.3 * i, func(): shake(root, at, 0.075, 0.4, 0.0, 200.0)])


## The fox falling: it breaks up into foxfire that rises to the moon.
static func fall(parent: Node3D, fox: Node3D) -> void:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree() or fox == null or not is_instance_valid(fox) or not fox.is_inside_tree():
		return
	stop(parent)
	var foot := Vector3(fox.global_position.x, 0, fox.global_position.z)
	var life := 4.4
	var root := _blow(parent, "FoxFall", foot, 0.0, life + 1.8, "fall", 1.0)
	var goal := foot + Vector3(0, 62, -26)
	# Its nine tails go first, as streams of light.
	var mat := K.material(K.WIND, {"lead": 2.6, "foot": foot, "goal": goal, "lift": 1.0, "spot": _spots(fox, _parts("tails"))})
	K.layer(root, "Tails", K.mesh("wind_fall"), mat, 2)
	_petals(root, body_points(fox, [360, 800, 1500][K.level()]), {"life": life, "goal": goal, "heart": part(fox, "chest")}, 1.7, 1.7)
	shake(root, foot, 0.09, 0.6, 0.06, 200.0)


## The fox going back into its stone when the hour ends.
static func seal(parent: Node3D, at: Vector3) -> void:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	stop(parent)
	var foot := Vector3(at.x, 0, at.z)
	var root := _blow(parent, "FoxSeal", foot, 0.0, 3.0, "seal", 1.0)
	var points := PackedVector3Array()
	var n: int = [120, 260, 420][K.level()]
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in n:
		points.append(foot + K.way(rng.randf() * TAU) * rng.randf_range(7.0, 24.0) + Vector3.UP * rng.randf_range(0.5, 15.0))
	_petals(root, points, {"life": 1.7, "draw_in": 1.0, "goal": foot + Vector3(0, 3, 0), "heart": foot}, 0.5)
	root.due.append([1.95, func(): shake(root, foot, 0.08, 0.35, 0.05, 90.0)])


## Points all over the fox's body as it stands: on its skin (NineTailFoxVisual.skin_points),
## for any other body along a trunk, a neck and nine tails.
static func body_points(fox: Node3D, n: int) -> PackedVector3Array:
	var visual: Variant = fox.get("visual")
	if visual is Node3D and is_instance_valid(visual) and (visual as Node3D).is_inside_tree() and (visual as Node3D).has_method("skin_points"):
		return (visual as Node3D).call("skin_points", n)
	var out := PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var chest := part(fox, "chest")
	var head := part(fox, "head")
	var ground := fox.global_position.y
	var ahead := (head - chest) * Vector3(1, 0, 1)
	ahead = ahead.normalized() if ahead.length() > 0.3 else Vector3(sin(fox.global_rotation.y), 0, cos(fox.global_rotation.y))
	var hips := chest - ahead * 4.5 - Vector3.UP * minf(1.0, (chest.y - ground) * 0.2)
	for i in n:
		var t := rng.randf()
		var stray := Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.5
		var p: Vector3
		if i % 20 < 8:
			var tip := part(fox, "tail%d" % (i % 9)) if i < 9 or out.size() < 9 else out[i % 9]
			if i >= 9:
				var over := hips.lerp(tip, 0.45) + (hips - chest).normalized() * 3.0
				p = hips.lerp(over, t).lerp(over.lerp(tip, t), t) + stray * lerpf(1.0, 2.2, sin(t * PI))
			else:
				p = tip
		elif i % 20 < 11:
			p = chest.lerp(head, t) + stray * 3.2
		elif i % 20 < 16:
			p = hips.lerp(chest, t) + stray * 3.6
		else:
			p = hips.lerp(chest, float(rng.randi() % 2)) + (Vector3(ahead.z, 0, -ahead.x) * rng.randf_range(-1.8, 1.8)) + stray
			p.y = lerpf(ground, chest.y, t)
		p.y = maxf(p.y, ground + 0.1)
		out.append(p)
	return out


## A swarm of petals from [param points]: one MultiMesh, everything moved by its shader.
static func _petals(root: K.Clock, points: PackedVector3Array, params: Dictionary, spread: float, size := 1.0) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = K.mesh("petal")
	mm.instance_count = points.size()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var buf := PackedFloat32Array()
	buf.resize(points.size() * 16)
	var base := root.global_position
	for i in points.size():
		var o := i * 16
		var p := points[i] - base
		buf[o] = 1.0
		buf[o + 5] = 1.0
		buf[o + 10] = 1.0
		buf[o + 3] = p.x
		buf[o + 7] = p.y
		buf[o + 11] = p.z
		var wait := rng.randf()
		buf[o + 12] = wait * wait * spread
		buf[o + 13] = rng.randf()
		buf[o + 14] = rng.randf_range(0.16, 0.42) * size
		buf[o + 15] = 0.0 if i % 5 == 0 else 1.0
	mm.buffer = buf
	var node := MultiMeshInstance3D.new()
	node.name = "Petals"
	node.multimesh = mm
	var mat := K.material(K.PETAL, params)
	mat.render_priority = 2
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-40, -1, -50), Vector3(80, 75, 90))
	root.add_child(node)
	root.mats.append(mat)
	VfxBudget.track_decoration(node)


# ---------------------------------------------------------------------------
# The camera and the screen
# ---------------------------------------------------------------------------

static func _ground_of(fox: Node3D) -> Node3D:
	if fox == null or not is_instance_valid(fox) or not fox.is_inside_tree():
		return null
	return fox.get_parent() as Node3D


## Shakes the player's camera (its own setting "สั่นจอ" decides, ThirdPersonCamera), less the
## farther the blow is.
static func shake(from: Node, at: Vector3, amp: float, seconds: float, down: float, reach := SHAKE_REACH, punch := 0.0) -> void:
	if from == null or not is_instance_valid(from) or not from.is_inside_tree():
		return
	var cam := from.get_viewport().get_camera_3d()
	var rig: Node = cam
	while rig != null and not rig is ThirdPersonCamera:
		rig = rig.get_parent()
	if rig == null:
		return
	var off := cam.global_position - at
	var k := 1.0 - clampf(off.length() / reach, 0.0, 1.0)
	if k <= 0.02:
		return
	k = minf(1.0, k * 1.8)
	(rig as ThirdPersonCamera).feel_shake(off * Vector3(1, 0, 1), amp * k * (0.6 if VfxBudget.quality() == 0 else 1.0), seconds, down * k)
	if punch > 0.0 and VfxBudget.quality() >= 1:
		(rig as ThirdPersonCamera).feel_punch(punch * k)


## One soft wash of [param color] over the picture (never two close together, never in the
## safe picture): the moon falling, the seal breaking, the last rage.
static func flash(from: Node, color: Color, strength: float, seconds: float) -> void:
	var now := Time.get_ticks_msec()
	if GameSettings.safe_picture or not GameSettings.screen_shake or now - _flash_ms < FLASH_GAP or from == null or not from.is_inside_tree():
		return
	_flash_ms = now
	var layer := CanvasLayer.new()
	layer.name = "FoxFlash"
	layer.layer = 0
	var rect := ColorRect.new()
	rect.color = Color(color, 0.0)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)
	from.add_child(layer)
	var t := layer.create_tween()
	t.tween_property(rect, "color:a", minf(strength, 0.35), 0.08)
	t.tween_property(rect, "color:a", 0.0, seconds).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(layer.queue_free)


# ---------------------------------------------------------------------------
# Loading
# ---------------------------------------------------------------------------

## Builds the meshes of every move while the map loads, one a frame, so no blow builds its
## own in the fight (ShaderWarm calls it for the fox's map).
static func warm(slicer: SceneTree = null) -> void:
	for kind in K.KINDS:
		K.mesh(kind)
		if slicer != null:
			await FrameSlicer.pace(slicer)


## The quality or the memory changed in the middle of the fight: the blows' meshes of the new
## level are built one a frame while the warning still fills.
static func _rebuild(tree: SceneTree) -> void:
	for kind in K.KINDS:
		K.mesh(kind)
		await tree.process_frame
