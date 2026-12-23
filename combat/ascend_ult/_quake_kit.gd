extends RefCounted
## The ground's part of the Warrior's ★500 ดาบเหินฟ้า (emperor_heavensword.gd): four bursts
## any script may put under a node standing on the ground (y up, metres).
##   eruption(parent, radius, seconds, seed)    lava-cracked spires shoot up, boulders fly on
##                                              real arcs and land, dust rolls; it cools, sinks
##   blast(parent, radius, seconds, seed)       a white-gold flash, a rolling wall of golden
##                                              dust, a fan of needles of light
##   crater(parent, radius, seconds, seed)      dark crystal blades with thin gold edges lean
##                                              outwards at the rim, gold cracks run over the
##                                              ground, one column of smoke
##   slash_ring(parent, radius, seconds, tilt)  the blade's trail turning round the hero
## Each returns its node (a Burst), runs by itself and frees itself after `seconds`; freeing
## it or its parent at any moment ends it at once.
##
## How it is made: a burst is at most three meshes (solid pieces, flat light on the ground,
## cards of dust and light), one draw each. Every piece carries its own delay, speed and
## foot; the vertex stage moves it (shaders/quake_*.gdshader), a Burst only sets the clock.
## The meshes are built once in code for a radius of UNIT m and shared by every cast (the
## node is scaled). A burst turns its composed side to the camera (the tall pieces stand
## behind and beside the fight), and pieces that come between the camera and the middle
## stay low, whichever way the camera turns afterwards. Cosmetic only.

const ROCK := preload("res://shaders/quake_rock.gdshader")
const CLOUD := preload("res://shaders/quake_cloud.gdshader")
const LIGHT := preload("res://shaders/quake_light.gdshader")
const PUFFS := preload("res://assets/textures/quake/quake_puffs.png")
const GRAIN := preload("res://assets/textures/quake/quake_noise.png")

## The radius the meshes are built for.
const UNIT := 10.0
## Metres one tile of the crust's pattern covers.
const CRUST := 2.6
const STONE := [Color("5e473c"), Color("6c5244"), Color("4e3f3a"), Color("765a49")]
const CRYSTAL := [Color("2c2029"), Color("35262c"), Color("241b26")]
const GOLD := Color("ffc24a")
const PALE := Color("ffe9b0")
const DUST := Color("f0cf94")
const SMOKE := Color("6a5d59")
const FACE := 9.0

static var _meshes := {}


## A burst's node: its clock. A skill may hurry it (leave_now) or simply free it.
class Burst:
	extends Node3D
	var age := 0.0
	var seconds := 1.0
	var mats: Array[ShaderMaterial] = []

	func _process(delta: float) -> void:
		show_at(age + delta)
		if age >= seconds:
			queue_free()

	func show_at(at: float) -> void:
		age = at
		for m in mats:
			m.set_shader_parameter("age", age)

	## Lets it sink and fade within [param time] from now.
	func leave_now(time := 0.3) -> void:
		seconds = minf(seconds, age + time)
		for m in mats:
			m.set_shader_parameter("life", seconds)
			m.set_shader_parameter("leave", time)


# ---------------------------------------------------------------------------
# The four bursts
# ---------------------------------------------------------------------------

static func eruption(parent: Node3D, radius: float, seconds: float, seed_value := 0) -> Node3D:
	var root := _burst(parent, "QuakeEruption", radius, seconds, seed_value)
	var leave := clampf(seconds * 0.3, 0.2, 0.7)
	_add(root, "rock", _mesh("eruption_rock"), _mat(ROCK, seconds, leave, {"heat": 1.0, "cold_at": 0.82}))
	_add(root, "ground", _mesh("eruption_ground"), _mat(LIGHT, seconds, leave, {"cold_at": 0.8, "run": 26.0, "burn": 1.4}), -1)
	_add(root, "dust", _mesh("eruption_dust"), _mat(CLOUD, seconds, leave, {"fire_at": Vector3(0, 0.2, -5.0), "fire_reach": 5.0, "fire_color": Color("ff8a2e")}), 1)
	return root


static func blast(parent: Node3D, radius: float, seconds: float, seed_value := 0) -> Node3D:
	var root := _burst(parent, "QuakeBlast", radius, seconds, seed_value)
	var leave := clampf(seconds * 0.3, 0.12, 0.4)
	_add(root, "ground", _mesh("blast_ground"), _mat(LIGHT, seconds, leave, {"burn": 1.3, "reach": UNIT * 1.08, "ring_time": 0.6}), -1)
	_add(root, "dust", _mesh("blast_dust"), _mat(CLOUD, seconds, leave, {"fire_at": Vector3(0, 0.4, 0), "fire_reach": 13.0, "fire_color": Color("ffc044")}), 2)
	return root


static func crater(parent: Node3D, radius: float, seconds: float, seed_value := 0) -> Node3D:
	var root := _burst(parent, "QuakeCrater", radius, seconds, seed_value)
	var leave := clampf(seconds * 0.4, 0.25, 1.0)
	_add(root, "rock", _mesh("crater_rock"), _mat(ROCK, seconds, leave, {"heat": 0.9, "cold_at": 0.75, "edge_color": GOLD}))
	_add(root, "ground", _mesh("crater_ground"), _mat(LIGHT, seconds, leave, {"cold_at": 0.95, "run": 24.0, "burn": 0.8}), -1)
	_add(root, "smoke", _mesh("crater_smoke"), _mat(CLOUD, seconds, leave, {"fire_at": Vector3(0, 0.2, -2.0), "fire_reach": 2.6, "fire_color": Color("ff9a3a"), "shade_color": Vector3(0.42, 0.36, 0.36)}), 1)
	return root


## [param tilt] (radians) leans the ring: its far side up, its near side down. It turns at
## the height of the hero's chest; a hero in the air moves the returned node with it.
static func slash_ring(parent: Node3D, radius: float, seconds: float, tilt := 0.0) -> Node3D:
	var root := _burst(parent, "QuakeSlashRing", radius, seconds, 0)
	root.position.y += 1.1
	var leave := clampf(seconds * 0.35, 0.1, 0.4)
	var ring := _add(root, "trail", _mesh("trail"), _mat(LIGHT, seconds, leave, {"turns": 1.7}), 2)
	if ring:
		ring.rotation.x = tilt
	return root


## Builds the meshes of the current quality ahead of the cast, so the release does not build
## them all in its own frame. A wind-up passes its [param tree]: one mesh a frame.
static func warm(tree: SceneTree = null) -> void:
	for key in ["eruption_rock", "eruption_dust", "eruption_ground", "crater_rock", "crater_ground", "crater_smoke", "blast_dust", "blast_ground", "trail"]:
		var built := _meshes.size()
		_mesh(key)
		if tree and _meshes.size() > built:
			await tree.process_frame


# ---------------------------------------------------------------------------
# Nodes
# ---------------------------------------------------------------------------

static func _burst(parent: Node3D, label: String, radius: float, seconds: float, seed_value: int) -> Burst:
	var root := Burst.new()
	root.name = label
	root.seconds = maxf(seconds, 0.1)
	parent.add_child(root)
	root.scale = Vector3.ONE * maxf(radius, 0.1) / UNIT
	# The composed side to the camera, never quite the same way twice.
	var turn := (float(posmod(seed_value * 37, 100)) / 100.0 - 0.5) * 0.5
	if root.is_inside_tree():
		var cam := root.get_viewport().get_camera_3d()
		if cam:
			var to := cam.global_position - root.global_position
			if Vector2(to.x, to.z).length() > 0.05:
				turn += atan2(to.x, to.z) - parent.global_rotation.y
	root.rotation.y = turn
	return root


## One piece of a burst (a VfxBudget decoration), or null when there is no room for it.
static func _add(root: Burst, label: String, mesh: Mesh, mat: ShaderMaterial, order := 0) -> MeshInstance3D:
	if not VfxBudget.can_decorate():
		return null
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	mat.render_priority = order
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	root.add_child(node)
	root.mats.append(mat)
	VfxBudget.track_decoration(node)
	return node


static func _mat(shader: Shader, seconds: float, leave: float, params: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("grain", GRAIN)
	if shader == CLOUD:
		m.set_shader_parameter("puffs", PUFFS)
	m.set_shader_parameter("life", seconds)
	m.set_shader_parameter("leave", leave)
	m.set_shader_parameter("age", 0.0)
	for key in params:
		m.set_shader_parameter(key, params[key])
	return m


## 2 everything, 1 medium quality or trimmed memory, 0 low quality or strict memory.
static func _level() -> int:
	return clampi(VfxBudget.quality() - MemoryGuard.pressure, 0, 2)


static func _mesh(kind: String) -> ArrayMesh:
	var level := _level()
	var key := "%s%d" % [kind, level]
	if _meshes.has(key):
		return _meshes[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	var share: float = [0.5, 0.75, 1.0][level]
	var mesh: ArrayMesh
	match kind:
		"eruption_rock": mesh = _eruption_rock(rng, share)
		"eruption_ground": mesh = _eruption_ground(rng, share)
		"eruption_dust": mesh = _eruption_dust(rng, share)
		"blast_ground": mesh = _blast_ground()
		"blast_dust": mesh = _blast_dust(rng, share)
		"crater_rock": mesh = _crater_rock(rng, share)
		"crater_ground": mesh = _crater_ground(rng, share)
		"crater_smoke": mesh = _crater_smoke(rng, share)
		"trail": mesh = _trail()
	_meshes[key] = mesh
	return mesh


# ---------------------------------------------------------------------------
# Mesh writers
# ---------------------------------------------------------------------------

## Triangles of any of the three shaders: their vertex arrays, side by side.
class Sheet:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var a := PackedVector4Array()
	var b := PackedVector4Array()
	var d := PackedVector4Array()

	func put(at: Vector3, color: Color, p_uv: Vector2, p_uv2: Vector2, p_a: Vector4, p_b: Vector4, p_d := Vector4.ZERO) -> void:
		v.append(at)
		c.append(color)
		uv.append(p_uv)
		uv2.append(p_uv2)
		a.append(p_a)
		b.append(p_b)
		d.append(p_d)

	## The bounds are the whole burst's: its pieces fly far from where they are written.
	func done(top := 12.0) -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		if n.size() == v.size():
			arrays[Mesh.ARRAY_NORMAL] = n
		arrays[Mesh.ARRAY_COLOR] = c
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_TEX_UV2] = uv2
		arrays[Mesh.ARRAY_CUSTOM0] = a.to_byte_array().to_float32_array()
		arrays[Mesh.ARRAY_CUSTOM1] = b.to_byte_array().to_float32_array()
		arrays[Mesh.ARRAY_CUSTOM2] = d.to_byte_array().to_float32_array()
		var f := Mesh.ARRAY_CUSTOM_RGBA_FLOAT
		var flags := (f << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (f << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (f << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
		mesh.custom_aabb = AABB(Vector3(-14, -1, -14), Vector3(28, top + 1.0, 28))
		return mesh


## Solid pieces: flat-shaded convex faces, each knowing how far its drawn edges are.
class Solid:
	extends Sheet
	var foot := Vector3.ZERO
	var delay := 0.0
	var move := Vector4.ZERO
	var rnd := 0.0
	var tint := Color.WHITE
	## Added to UV2.y: 2 for crystal.
	var kind := 0.0
	var tall := 1.0
	var shift := Vector2.ZERO
	## Its height share when it has no up (a thrown stone), -1: measured from the foot.
	var level := -1.0
	## The axis's length for a pattern wrapped round it (0: laid flat on each face).
	var wrap := 0.0

	func piece(rng: RandomNumberGenerator, at: Vector3, p_delay: float, p_move: Vector4, color: Color, height := 1.0) -> void:
		foot = at
		delay = p_delay
		move = p_move
		rnd = rng.randf()
		tint = color
		tall = height
		shift = Vector2(rng.randf(), rng.randf())

	## A flat convex face [param pts] looking away from [param inside]; [param glow] per
	## corner; [param lines] the edges (i: corner i to i + 1) drawn on it, three at most.
	func face(pts: Array, inside: Vector3, glow: Array, lines: Array) -> void:
		var mid := Vector3.ZERO
		for p: Vector3 in pts:
			mid += p
		mid /= pts.size()
		var nn := Vector3.ZERO
		for i in pts.size():
			nn += ((pts[i] as Vector3) - mid).cross((pts[(i + 1) % pts.size()] as Vector3) - mid)
		nn = nn.normalized()
		var turned := nn.dot(mid - inside) < 0.0
		if turned:
			nn = -nn
		var side := Vector3.UP.cross(nn)
		side = side.normalized() if side.length() > 0.05 else Vector3.RIGHT
		var rise := nn.cross(side)
		var shade := tint.darkened(rnd * 0.14)
		var count := pts.size()
		# The drawn edges: a point on each and its direction.
		var from: Array[Vector3] = []
		var along: Array[Vector3] = []
		for k: int in lines:
			var p0: Vector3 = pts[k]
			from.append(p0)
			along.append(((pts[(k + 1) % count] as Vector3) - p0).normalized())
		var turn := atan2(nn.x, nn.z) * wrap
		var us := PackedVector2Array()
		var ws := PackedVector2Array()
		var es := PackedVector4Array()
		for i in count:
			var p: Vector3 = pts[i]
			var e := Vector4(FACE, FACE, FACE, rnd)
			for k in from.size():
				e[k] = (p - from[k]).cross(along[k]).length()
			es.append(e)
			var h := p.y - foot.y
			us.append((Vector2(p.dot(side), p.dot(rise)) if wrap <= 0.0 else Vector2(p.dot(side) * 0.6 + turn, h)) / CRUST + shift)
			ws.append(Vector2(clampf(h / tall, 0.0, 1.0) if level < 0.0 else level, float(glow[i]) + kind))
		var base := Vector4(foot.x, foot.y, foot.z, delay)
		for i in range(1, count - 1):
			# Clockwise from outside.
			for k in 3:
				var j := 0 if k == 0 else (i + k - 1 if turned else i + 2 - k)
				v.append(pts[j])
				n.append(nn)
				c.append(shade)
				uv.append(us[j])
				uv2.append(ws[j])
				a.append(base)
				b.append(move)
				d.append(es[j])


## Cards of dust and light.
class Cards:
	extends Sheet

	func card(at: Vector3, color: Color, delay: float, time: float, speed: Vector3, drag: float, shape: Vector4, kind: Vector4) -> void:
		for q in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(1, -1)]:
			put(at, color, q, Vector2(delay, time), Vector4(speed.x, speed.y, speed.z, drag), shape, kind)

	func puff(rng: RandomNumberGenerator, at: Vector3, color: Color, delay: float, time: float, speed: Vector3, drag: float, s0: float, s1: float, fire := 1.0, fall := 0.0) -> void:
		card(at, color, delay, time, speed, drag, Vector4(s0, s1, rng.randf() * TAU, rng.randf_range(0.6, 1.4)), Vector4(0, rng.randi() % 4, fire, fall))

	func needle(at: Vector3, color: Color, delay: float, time: float, speed: Vector3, width: float, trail: float, drag := 1.0, fall := 6.0) -> void:
		card(at, color, delay, time, speed, drag, Vector4(width, trail, 0, 0), Vector4(1, 0, 0, fall))

	func ember(rng: RandomNumberGenerator, at: Vector3, color: Color, delay: float, time: float, speed: Vector3, size: float, drag := 1.2, fall := 5.0) -> void:
		card(at, color, delay, time, speed, drag, Vector4(size, 0, rng.randf() * TAU, rng.randf_range(-9, 9)), Vector4(3, 0, 0, fall))


# ---------------------------------------------------------------------------
# Rock
# ---------------------------------------------------------------------------

static func _on_ring(deg: float, r: float) -> Vector3:
	# 0 degrees lies behind the fight (away from the camera), 90 on its right.
	var a := deg_to_rad(deg)
	return Vector3(sin(a) * r, 0.0, -cos(a) * r)


static func _lean(at: Vector3, amount: float, rng: RandomNumberGenerator, stray := 0.12) -> Vector3:
	var out := Vector3(at.x, 0, at.z).normalized()
	return (Vector3.UP + out * amount + Vector3(rng.randf_range(-stray, stray), 0, rng.randf_range(-stray, stray))).normalized()


static func _axes(up: Vector3, yaw: float) -> Array:
	var x := up.cross(Vector3(sin(yaw), 0, cos(yaw))).normalized()
	return [x, x.cross(up)]


## One spire: a crooked, broken cone of stone.
static func _spire(s: Solid, rng: RandomNumberGenerator, at: Vector3, h: float, r: float, up: Vector3, delay: float, sides := 5) -> void:
	s.piece(rng, at, delay, Vector4(up.x, up.y, up.z, 0) * h * 1.2, STONE[rng.randi() % STONE.size()], h)
	s.wrap = r
	var ax := _axes(up, rng.randf() * TAU)
	var rows: Array = []
	var drift := Vector3.ZERO
	for row in [[-0.2, 1.15], [0.3, 0.86], [0.66, 0.5]]:
		var ring: Array = []
		drift += (ax[0] * rng.randf_range(-1, 1) + ax[1] * rng.randf_range(-1, 1)) * r * 0.16
		for i in sides:
			var a := TAU * (float(i) + rng.randf_range(-0.24, 0.24)) / sides
			var rr: float = r * float(row[1]) * rng.randf_range(0.8, 1.2)
			ring.append(at + drift + up * h * (float(row[0]) + rng.randf_range(-0.05, 0.05)) + (ax[0] * cos(a) + ax[1] * sin(a)) * rr)
		rows.append(ring)
	# A broken top: a slanting edge, not a needle.
	var cut: Vector3 = (ax[0] * rng.randf_range(-1, 1) + ax[1] * rng.randf_range(-1, 1)).normalized() * r * 0.2
	var tip_a: Vector3 = at + drift * 1.4 + up * h + cut
	var tip_b: Vector3 = at + drift * 1.4 + up * h * 0.88 - cut
	for i in sides:
		var j := (i + 1) % sides
		for k in 2:
			_quad(s, rows[k][i], rows[k][j], rows[k + 1][j], rows[k + 1][i], at + up * h * 0.3)
		var ma: Vector3 = rows[2][i]
		var mb: Vector3 = rows[2][j]
		var ta := tip_a if (ma - at - drift).dot(cut) > 0.0 else tip_b
		var tb := tip_a if (mb - at - drift).dot(cut) > 0.0 else tip_b
		s.face([ma, mb, ta], at + up * h * 0.5, [0, 0, 0], [0, 2] if ta != tb else [0, 1, 2])
		if ta != tb:
			s.face([mb, tb, ta], at + up * h * 0.5, [0, 0, 0], [0, 1])
	s.wrap = 0.0


## A bent quad as two flat triangles, its outer edges drawn.
static func _quad(s: Solid, a: Vector3, b: Vector3, c: Vector3, d: Vector3, inside: Vector3, glow := [0, 0, 0, 0]) -> void:
	s.face([a, b, c], inside, [glow[0], glow[1], glow[2]], [0, 1])
	s.face([a, c, d], inside, [glow[0], glow[2], glow[3]], [1, 2])


## A great spire: thick plates of crust standing round a molten core that shows between them.
static func _great(s: Solid, rng: RandomNumberGenerator, at: Vector3, h: float, r: float, up: Vector3, delay: float, plates := 5) -> void:
	var ax := _axes(up, rng.randf() * TAU)
	s.piece(rng, at, delay, Vector4(up.x, up.y, up.z, 0) * h * 1.2, STONE[2], h)
	# The core.
	var top: Vector3 = at + up * h * 0.8
	for i in 5:
		var a0 := TAU * float(i) / 5.0
		var a1 := TAU * float(i + 1) / 5.0
		var p0: Vector3 = at - up * h * 0.1 + (ax[0] * cos(a0) + ax[1] * sin(a0)) * r * 0.66
		var p1: Vector3 = at - up * h * 0.1 + (ax[0] * cos(a1) + ax[1] * sin(a1)) * r * 0.66
		s.face([p0, p1, top], at, [1, 1, 1], [])
	var lead := rng.randi() % plates
	for k in plates:
		s.tint = STONE[rng.randi() % STONE.size()]
		s.shift = Vector2(rng.randf(), rng.randf())
		var share := 1.0 if k == lead else rng.randf_range(0.5, 0.84)
		var a0 := TAU * (float(k) + 0.09) / plates + rng.randf_range(-0.05, 0.05)
		var a1 := TAU * (float(k) + 0.91) / plates + rng.randf_range(-0.05, 0.05)
		var o: Array = []
		var inn: Array = []
		for row in [[-0.2, 1.12], [0.32, 0.9], [0.68, 0.56]]:
			var y: float = float(row[0]) * share
			var rr: float = r * float(row[1]) * rng.randf_range(0.92, 1.1)
			var out_: Array = []
			var in_: Array = []
			for a: float in [a0, a1]:
				var dir: Vector3 = ax[0] * cos(a) + ax[1] * sin(a)
				var yy := y + rng.randf_range(-0.05, 0.05)
				out_.append(at + up * h * yy + dir * rr)
				in_.append(at + up * h * yy + dir * rr * 0.6)
			o.append(out_)
			inn.append(in_)
		var am := (a0 + a1) * 0.5 + rng.randf_range(-0.2, 0.2)
		var tip: Vector3 = at + up * h * share + (ax[0] * cos(am) + ax[1] * sin(am)) * r * (0.16 if k == lead else 0.36)
		var mid: Vector3 = at + up * h * 0.3 * share + (ax[0] * cos(am) + ax[1] * sin(am)) * r * 0.75
		s.wrap = r
		for row in 2:
			_quad(s, o[row][0], o[row][1], o[row + 1][1], o[row + 1][0], at + up * h * 0.3)
		var tan: Vector3 = (o[2][1] - o[2][0]).normalized() * r * rng.randf_range(0.1, 0.2)
		var slant := up * h * rng.randf_range(-0.05, 0.05)
		var tips: Array = [tip - tan - slant, tip + tan + slant]
		_quad(s, o[2][0], o[2][1], tips[1], tips[0], at + up * h * 0.4)
		s.wrap = 0.0
		for side in 2:
			for row in 2:
				s.face([o[row][side], o[row + 1][side], inn[row + 1][side], inn[row][side]], mid, [0.12, 0.12, 0.9, 0.9], [0])
			s.face([o[2][side], tips[side], inn[2][side]], mid, [0.1, 0.0, 0.7], [0])


## A broken plate of the ground tipped up, molten underneath, pointing away from the middle.
static func _plate(s: Solid, rng: RandomNumberGenerator, at: Vector3, length_m: float, width: float, tip_up: float, delay: float) -> void:
	var out := Vector3(at.x, 0, at.z).normalized()
	var side := Vector3(-out.z, 0, out.x)
	var up := (Vector3.UP * tip_up + out * 0.2).normalized()
	s.piece(rng, at, delay, Vector4(up.x, up.y, up.z, 0) * (tip_up * length_m + 0.7), STONE[rng.randi() % STONE.size()], tip_up * length_m + 0.3)
	var run := (out + Vector3.UP * tip_up).normalized()
	var thick := -run.cross(side).normalized() * rng.randf_range(0.28, 0.42)
	if thick.y > 0.0:
		thick = -thick
	var top: Array = []
	for p in [[-0.35, -0.42], [0.28, -0.5], [0.72, -0.22], [1.0, 0.05], [0.66, 0.36], [0.2, 0.5], [-0.35, 0.4]]:
		top.append(at + run * length_m * (float(p[0]) + rng.randf_range(-0.05, 0.05)) + side * width * (float(p[1]) + rng.randf_range(-0.06, 0.06)))
	var mid: Vector3 = at + run * length_m * 0.3 + thick * 0.5
	var zero: Array = []
	zero.resize(top.size())
	zero.fill(0)
	s.face(top, mid, zero, [2, 3, 4])
	for i in range(0, top.size() - 1):
		var a: Vector3 = top[i]
		var b: Vector3 = top[i + 1]
		s.face([a, b, b + thick, a + thick], mid, [0.05, 0.05, 1.0, 1.0], [0])


const _ICO := [
	Vector3(-0.526, 0.851, 0), Vector3(0.526, 0.851, 0), Vector3(-0.526, -0.851, 0), Vector3(0.526, -0.851, 0),
	Vector3(0, -0.526, 0.851), Vector3(0, 0.526, 0.851), Vector3(0, -0.526, -0.851), Vector3(0, 0.526, -0.851),
	Vector3(0.851, 0, -0.526), Vector3(0.851, 0, 0.526), Vector3(-0.851, 0, -0.526), Vector3(-0.851, 0, 0.526)]
const _ICO_FACES := [
	[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
	[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]


## A thrown boulder (twenty faces) or, small, a splinter (eight).
static func _chunk(s: Solid, rng: RandomNumberGenerator, at: Vector3, size: float, speed: Vector3, delay: float, small := false) -> void:
	s.piece(rng, at, delay, Vector4(speed.x, speed.y, speed.z, rng.randf_range(4.0, 9.0)), STONE[rng.randi() % STONE.size()], size * 3.0)
	s.level = 0.6
	var stretch := Vector3(rng.randf_range(0.8, 1.25), rng.randf_range(0.65, 0.95), rng.randf_range(0.75, 1.1)) * size
	if small:
		var p: Array = []
		for dir: Vector3 in [Vector3.UP, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN]:
			p.append(at + (dir + Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.3, 0.3), rng.randf_range(-0.3, 0.3))) * stretch)
		for i in 4:
			var j := i + 1
			var k := (i + 1) % 4 + 1
			s.face([p[0], p[j], p[k]], at, [0, 0, 0], [0, 1, 2])
			s.face([p[5], p[k], p[j]], at, [0, 0, 0], [1])
		s.level = -1.0
		return
	# A cube-like stone rather than a ball: its corners pulled out, its sides pressed flat.
	var pts: Array = []
	for d: Vector3 in _ICO:
		var push := 0.86 + 0.3 * (absf(d.x) + absf(d.y) + absf(d.z) - 1.2)
		pts.append(at + d * stretch * push * rng.randf_range(0.8, 1.18))
	for f: Array in _ICO_FACES:
		s.face([pts[f[0]], pts[f[1]], pts[f[2]]], at, [0, 0, 0], [0, 1, 2])
	s.level = -1.0


## A crystal blade: a flat six-sided shaft with sharp sides and a slanting tip.
static func _blade(s: Solid, rng: RandomNumberGenerator, at: Vector3, h: float, w: float, up: Vector3, yaw: float, delay: float) -> void:
	s.piece(rng, at, delay, Vector4(up.x, up.y, up.z, 0) * h * 1.2, CRYSTAL[rng.randi() % CRYSTAL.size()], h)
	s.kind = 2.0
	var ax := _axes(up, yaw)
	var x: Vector3 = ax[0]
	var z: Vector3 = ax[1]
	var t := w * rng.randf_range(0.3, 0.42)
	var skew := rng.randf_range(0.25, 0.55) * (1.0 if rng.randf() < 0.5 else -1.0)
	var ridge := rng.randf_range(0.2, 0.5)
	var low: Array = []
	var high: Array = []
	for p in [[-1.0, 0.0], [-ridge, 1.0], [ridge * 0.8, 1.0], [1.0, 0.0], [ridge * 0.8, -1.0], [-ridge, -1.0]]:
		var px := float(p[0])
		low.append(at - up * h * 0.2 + x * px * w * 0.62 + z * float(p[1]) * t * 0.7)
		# The shoulder is higher on the side the tip leans to.
		high.append(at + up * h * (0.66 + 0.16 * px * signf(skew)) + x * px * w + z * float(p[1]) * t)
	var tip: Vector3 = at + up * h + x * w * skew
	var mid: Vector3 = at + up * h * 0.4
	for i in 6:
		var j := (i + 1) % 6
		# Gold along the two sharp sides and one ridge of each face, up to the tip.
		var edges: Array = []
		var up_edges: Array = []
		if j in [0, 1, 3, 4]:
			edges.append(1)
			up_edges.append(1)
		if i in [0, 1, 3, 4]:
			edges.append(3)
			up_edges.append(2)
		s.face([low[i], low[j], high[j], high[i]], mid, [0, 0, 0, 0], edges)
		s.face([high[i], high[j], tip], mid, [0, 0, 0], up_edges)
	s.kind = 0.0


# ---------------------------------------------------------------------------
# The eruption
# ---------------------------------------------------------------------------

## Where the great spires break through: degrees, metres from the middle, height, girth.
const CLUSTERS := [[-34.0, 7.6, 5.0, 1.75], [44.0, 8.1, 4.1, 1.5], [5.0, 9.2, 3.0, 1.2], [-86.0, 8.0, 2.9, 1.2], [95.0, 8.4, 2.6, 1.15], [-140.0, 7.6, 1.8, 0.9], [150.0, 7.8, 1.7, 0.9]]


static func _eruption_rock(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Solid.new()
	for i in CLUSTERS.size():
		var c: Array = CLUSTERS[i]
		var at := _on_ring(c[0], c[1])
		var d := 0.02 + 0.035 * i
		var h: float = c[2]
		var r: float = c[3]
		_great(s, rng, at, h, r, _lean(at, 0.16, rng, 0.06), d, 5 if i < 3 else 4)
		# Its brood: smaller ones pressed against it, leaning away from it.
		var brood := int(round(([5, 5, 3, 4, 4, 2, 2][i]) * share))
		for k in brood:
			var a := float(c[0]) + rng.randf_range(-1.0, 1.0) * 4.0 + (float(k) - brood * 0.5 + 0.5) * 11.0
			var rr := float(c[1]) + rng.randf_range(-1.5, 0.6)
			var p := _on_ring(a, rr)
			var out := (p - at).normalized()
			var hh := h * rng.randf_range(0.3, 0.62)
			var up := (Vector3.UP + out * rng.randf_range(0.2, 0.5)).normalized()
			_spire(s, rng, p, hh, r * rng.randf_range(0.4, 0.6), up, d + 0.03 + rng.randf() * 0.07)
	# Broken plates of the ground, low, pointing outwards.
	var plates := int(round(9 * share))
	for i in plates:
		var a := 360.0 * (float(i) + 0.5) / plates + rng.randf_range(-12, 12)
		_plate(s, rng, _on_ring(a, rng.randf_range(4.0, 5.6)), rng.randf_range(1.5, 2.3), rng.randf_range(1.0, 1.5), rng.randf_range(0.25, 0.5), rng.randf_range(0.0, 0.08))
	# What flies: out and up from the breaks, down again a second later.
	for st: Array in _stones(int(round(15 * share)), int(round(24 * share))):
		_chunk(s, rng, st[0], st[1], st[2], st[3], st[4])
	return s.done()


## The eruption's thrown stones: [from, size, speed, delay, small]. The same list for the
## stones and for their shadows on the ground.
static func _stones(big: int, small: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var out: Array = []
	for i in big + small:
		var tiny := i >= big
		var c: Array = CLUSTERS[i % 5]
		var at := _on_ring(float(c[0]) + rng.randf_range(-9, 9), float(c[1]) - rng.randf_range(0.6, 1.8))
		var a := rng.randf() * TAU
		var flat := rng.randf_range(1.6, 5.0)
		var speed := Vector3(sin(a) * flat, rng.randf_range(6.5, 11.0), cos(a) * flat)
		# Not down on the fighters' heads: away from the middle.
		speed += Vector3(at.x, 0, at.z).normalized() * 1.6
		out.append([at + Vector3.UP * 0.4, rng.randf_range(0.09, 0.2) if tiny else rng.randf_range(0.32, 0.7), speed, 0.03 + rng.randf() * 0.12, tiny])
	return out


static func _eruption_ground(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Sheet.new()
	_disc(s, 10.4, Color("6a4836"), 1.0)
	for i in CLUSTERS.size():
		var c: Array = CLUSTERS[i]
		_crack(s, rng, _on_ring(c[0] + 14.0, 1.2), _on_ring(c[0], c[1]), 0.42, 0.0, 1.0, GOLD, 2 if share > 0.6 else 1)
	for i in int(round(7 * share)):
		var a := 360.0 * i / 7.0 + rng.randf_range(-14, 14) + 20.0
		_crack(s, rng, _on_ring(a, 2.0), _on_ring(a + rng.randf_range(-16, 16), rng.randf_range(6.0, 8.4)), 0.27, 0.02, 0.85, GOLD, 1)
	for st: Array in _stones(int(round(15 * share)), 0):
		_shadow(s, st[0], st[1] * 1.7, st[2], st[3])
	return s.done(1.0)


static func _eruption_dust(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Cards.new()
	var list: Array = []
	for i in CLUSTERS.size():
		var c: Array = CLUSTERS[i]
		var at := _on_ring(c[0], c[1])
		var d := 0.02 + 0.035 * i
		for k in int(round((8 if i < 3 else 6) * share)):
			var a := rng.randf() * TAU
			var dir := Vector3(sin(a), 0, cos(a)) + Vector3(at.x, 0, at.z).normalized() * 0.6
			list.append([at + dir * float(c[3]) + Vector3.UP * 0.5, Color(DUST.darkened(0.1 + rng.randf() * 0.25), 0.8), d + rng.randf() * 0.08, rng.randf_range(0.9, 1.5), dir * rng.randf_range(1.5, 3.8) + Vector3.UP * rng.randf_range(0.2, 1.6), 2.6, rng.randf_range(0.6, 1.0), rng.randf_range(1.5, 2.6), 2.2])
	list.sort_custom(func(p, q): return (p[0] as Vector3).z < (q[0] as Vector3).z)
	for p in list:
		s.puff(rng, p[0], p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8])
	for i in int(round(46 * share)):
		var c: Array = CLUSTERS[i % 5]
		var at := _on_ring(float(c[0]) + rng.randf_range(-6, 6), c[1]) + Vector3.UP * 0.5
		var speed := Vector3(rng.randf_range(-4, 4), rng.randf_range(6, 14), rng.randf_range(-4, 4))
		if i % 3 == 0:
			s.needle(at, Color("ffb03a"), rng.randf() * 0.1, rng.randf_range(0.35, 0.6), speed * 1.4, 0.06, 0.09)
		else:
			s.ember(rng, at, Color("ff9a2e") if i % 2 == 0 else GOLD, rng.randf() * 0.15, rng.randf_range(0.7, 1.4), speed, rng.randf_range(0.05, 0.12))
	return s.done()


# ---------------------------------------------------------------------------
# The blast
# ---------------------------------------------------------------------------

static func _blast_ground() -> ArrayMesh:
	var s := Sheet.new()
	_disc(s, 9.4, GOLD, 0.0) # a crater or an eruption scorches the ground, this only lights it
	var sides := 64
	for i in sides:
		var quad: Array = []
		for q in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(1, 0)]:
			var u: float = (float(i) + q.x) / sides
			quad.append([Vector3(sin(u * TAU), 0.08, cos(u * TAU)), Vector2(u, q.y)])
		for p in quad:
			s.put(p[0], GOLD, p[1], Vector2(4, 0.0), Vector4.ZERO, Vector4.ZERO)
	return s.done(1.0)


static func _blast_dust(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Cards.new()
	var list: Array = []
	# The wall: one low front that runs out fast, hollow behind it. Its puffs keep in line
	# (nearly one speed) and roll over their own feet; the sheet of _curtain stands in them.
	var front := int(round(50 * share))
	for i in front:
		var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / front
		var dir := Vector3(sin(a), 0, cos(a))
		var v := rng.randf_range(43.0, 47.0)
		list.append([dir * 0.6 + Vector3.UP * rng.randf_range(0.3, 0.6), DUST.lightened(rng.randf() * 0.2), 0.02 + rng.randf() * 0.015, rng.randf_range(0.62, 0.85), dir * v + Vector3.UP * rng.randf_range(0.5, 3.0), 4.6, 0.55, rng.randf_range(1.15, 1.85) / sqrt(share), 1.8])
	# One plume behind the middle.
	for i in int(round(8 * share)):
		var at := Vector3(rng.randf_range(-0.6, 0.6), 0.8, -2.0 - rng.randf())
		list.append([at, DUST.lightened(0.15), 0.02 + rng.randf() * 0.05, rng.randf_range(0.5, 0.8), Vector3(rng.randf_range(-1.6, 1.6), rng.randf_range(8.0, 20.0), rng.randf_range(-3, 0)), 3.2, 0.5, rng.randf_range(1.0, 1.6), 1.8])
	list.sort_custom(func(p, q): return (p[0] as Vector3).z < (q[0] as Vector3).z)
	for p in list:
		s.puff(rng, p[0], p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8])
	_curtain(s)
	s.card(Vector3.UP * 1.2, PALE, 0.0, 0.26, Vector3.ZERO, 1.0, Vector4(4.0, 9.0, 0, 0), Vector4(2, 0.3, 0, 0))
	# The fan of needles: thick over the middle, thinner to the sides.
	for i in int(round(56 * share)):
		var a := rng.randf() * TAU
		var open := pow(rng.randf(), 1.5) * 1.25 + 0.06
		var dir := Vector3(sin(a) * sin(open), cos(open), cos(a) * sin(open))
		var v := rng.randf_range(16.0, 36.0) * lerpf(1.0, 0.72, open)
		s.needle(dir * 0.9 + Vector3.UP * 0.4, PALE if i % 3 else GOLD, rng.randf() * 0.07, rng.randf_range(0.34, 0.62), dir * v, rng.randf_range(0.028, 0.06), rng.randf_range(0.1, 0.2), 1.7, 8.0)
	for i in int(round(26 * share)):
		var a := rng.randf() * TAU
		var dir := Vector3(sin(a), 0, cos(a))
		s.ember(rng, dir + Vector3.UP * 0.5, GOLD, rng.randf() * 0.05, rng.randf_range(0.6, 1.2), dir * rng.randf_range(5, 16) + Vector3.UP * rng.randf_range(5, 12), rng.randf_range(0.05, 0.11), 1.6, 9.0)
	return s.done(16.0)


## The sheet of dust the wall drags up from the ground, inside its puffs.
static func _curtain(s: Sheet) -> void:
	var sides := 48
	for i in sides:
		for k in 2:
			for q in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(1, 0)]:
				var u: float = (float(i) + q.x) / sides
				var a := u * TAU
				s.put(Vector3(sin(a) * 1.4, 0.02, cos(a) * 1.4), Color(DUST, 0.95), Vector2(u, (k + q.y) * 0.5), Vector2(0.02, 0.74), Vector4(42.0, 0, 0, 4.6), Vector4(2.7, 1.5, 0, 0), Vector4(4, 0, 0, 0))


# ---------------------------------------------------------------------------
# The crater
# ---------------------------------------------------------------------------

static func _crater_rock(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Solid.new()
	# Clusters of blades round the rim: a tall one and the ones it pushed aside. The tallest
	# stand behind and beside the fight.
	var groups := 13 if share > 0.6 else 10
	for i in groups:
		var deg := 360.0 * (float(i) + rng.randf_range(-0.22, 0.22)) / groups
		var behind := 0.5 + 0.5 * cos(deg_to_rad(deg))
		var tall := lerpf(2.6, 4.6, behind) * rng.randf_range(0.8, 1.2)
		var many := maxi(1, int(round((2 + rng.randi() % 3) * share)))
		for k in many:
			var off := (float(k) - (many - 1) * 0.5) * rng.randf_range(6.0, 8.5)
			var p := _on_ring(deg + off, rng.randf_range(8.4, 9.9))
			var h := tall * (1.0 if k == many / 2 else rng.randf_range(0.4, 0.72))
			var side := Vector3(-p.z, 0, p.x).normalized() * off * 0.03
			var up := (_lean(p, rng.randf_range(0.42, 0.85), rng) + side).normalized()
			_blade(s, rng, p, h, h * rng.randf_range(0.17, 0.24), up, atan2(p.x, p.z) + rng.randf_range(-0.7, 0.7), 0.05 + 0.09 * absf(sin(deg_to_rad(deg) * 0.5)) + rng.randf() * 0.06)
	# Splinters at their feet.
	for i in int(round(16 * share)):
		var p := _on_ring(rng.randf() * 360.0, rng.randf_range(7.4, 9.4))
		var h := rng.randf_range(0.7, 1.5)
		_blade(s, rng, p, h, h * rng.randf_range(0.2, 0.28), _lean(p, rng.randf_range(0.2, 0.9), rng, 0.3), rng.randf() * TAU, 0.08 + rng.randf() * 0.14)
	# The broken floor: low plates and rubble round the middle.
	var plates := int(round(12 * share))
	for i in plates:
		var a := 360.0 * (float(i) + 0.5) / plates + rng.randf_range(-10, 10)
		_plate(s, rng, _on_ring(a, rng.randf_range(4.6, 7.2)), rng.randf_range(0.9, 1.7), rng.randf_range(0.7, 1.2), rng.randf_range(0.2, 0.55), rng.randf_range(0.0, 0.06))
	for st: Array in _debris(int(round(12 * share)), int(round(26 * share))):
		_chunk(s, rng, st[0], st[1], st[2], st[3], st[4])
	return s.done()


## The crater's thrown stones: they start in the middle and come down round it.
static func _debris(big: int, small: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var out: Array = []
	for i in big + small:
		var tiny := i >= big
		var a := TAU * (float(i) * 0.381 + rng.randf_range(-0.05, 0.05))
		var dir := Vector3(sin(a), 0, cos(a))
		out.append([dir * rng.randf_range(0.8, 2.0) + Vector3.UP * 0.3, rng.randf_range(0.08, 0.18) if tiny else rng.randf_range(0.26, 0.52), dir * rng.randf_range(3.0, 7.5) + Vector3.UP * rng.randf_range(5.0, 10.0), rng.randf() * 0.05, tiny])
	return out


static func _crater_ground(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Sheet.new()
	_disc(s, 11.0, Color("5e4232"), 1.0)
	var many := int(round(12 * share))
	for i in many:
		var a := 360.0 * (float(i) + rng.randf_range(-0.25, 0.25)) / many
		_crack(s, rng, _on_ring(a, rng.randf_range(0.8, 1.6)), _on_ring(a + rng.randf_range(-14, 14), rng.randf_range(8.0, 9.8)), rng.randf_range(0.17, 0.3), 0.0, 1.0, GOLD, 2 if share > 0.6 else 1)
	for st: Array in _debris(int(round(12 * share)), 0):
		_shadow(s, st[0], st[1] * 1.7, st[2], st[3])
	return s.done(1.0)


static func _crater_smoke(rng: RandomNumberGenerator, share: float) -> ArrayMesh:
	var s := Cards.new()
	var list: Array = []
	# One column behind the middle: a thin stem, a heavy head that rolls over at the top.
	var many := int(round(22 * share))
	for i in many:
		var t := (float(i) + 0.5) / many
		var high := lerpf(0.6, 6.4, t)
		var wide := lerpf(0.8, 1.8, smoothstep(0.45, 0.9, t)) * rng.randf_range(0.85, 1.15) / sqrt(share)
		var sway := lerpf(0.25, 1.1, smoothstep(0.5, 0.9, t))
		var at := Vector3(rng.randf_range(-0.2, 0.2), 0.4, -2.6 + rng.randf_range(-0.2, 0.2))
		var to := Vector3(rng.randf_range(-sway, sway), high, rng.randf_range(-sway, sway) - 0.4)
		list.append([at, SMOKE.lerp(Color("9d9089"), t * 0.6 + rng.randf() * 0.2), 0.06 + (1.0 - t) * 0.35 + rng.randf() * 0.05, 1.9 + rng.randf() * 0.7, to * 1.9, 1.9, wide * 0.45, wide, 1.4, to.z])
	list.sort_custom(func(p, q): return float(p[9]) < float(q[9]))
	for p in list:
		s.puff(rng, p[0], p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8])
	# Dust still lying at the rim, and gold motes going up.
	var rim := int(round(20 * share))
	for i in rim:
		var a := 360.0 * (float(i) + rng.randf_range(-0.3, 0.3)) / rim
		var p := _on_ring(a, rng.randf_range(8.2, 9.8))
		s.puff(rng, p + Vector3.UP * 0.3, Color(DUST.darkened(0.08), 0.7), 0.16 + rng.randf() * 0.1, rng.randf_range(1.2, 2.0), p.normalized() * rng.randf_range(1.0, 2.5) + Vector3.UP * 0.3, 1.8, 1.2, rng.randf_range(2.0, 2.8) / sqrt(share), 0.4)
	for i in int(round(22 * share)):
		var p := _on_ring(rng.randf() * 360.0, rng.randf_range(1.5, 9.0))
		s.ember(rng, p + Vector3.UP * 0.2, GOLD, 0.15 + rng.randf() * 0.7, rng.randf_range(0.9, 1.6), Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(1.5, 4.0), rng.randf_range(-0.5, 0.5)), rng.randf_range(0.04, 0.08), 0.8, 0.0)
	return s.done()


# ---------------------------------------------------------------------------
# Flat light
# ---------------------------------------------------------------------------

static func _disc(s: Sheet, radius: float, color: Color, strength: float) -> void:
	var sides := 24
	var c := Color(color, strength)
	for i in sides:
		var a0 := TAU * float(i) / sides
		var a1 := TAU * float(i + 1) / sides
		for p in [Vector2.ZERO, Vector2(sin(a0), cos(a0)), Vector2(sin(a1), cos(a1))]:
			s.put(Vector3(p.x * radius, 0.045, p.y * radius), c, p, Vector2(0, 0), Vector4.ZERO, Vector4.ZERO)


## A crack from [param from] to [param to]: a crooked ribbon that thins out, with
## [param twigs] branches.
static func _crack(s: Sheet, rng: RandomNumberGenerator, from: Vector3, to: Vector3, width: float, delay: float, heat: float, color: Color, twigs := 0, start := 0.0) -> void:
	var steps := maxi(3, int(from.distance_to(to) / 0.85))
	var side := (to - from).normalized().cross(Vector3.UP)
	var pts: Array = []
	for i in steps + 1:
		var t := float(i) / steps
		var bend := 0.0 if i == 0 else rng.randf_range(0.14, 0.42) * (1.0 if i % 2 == 0 else -1.0)
		pts.append(from.lerp(to, t) + side * bend * (1.0 + t * 0.5))
	var along := start
	var c := Color(color, 1.0)
	for i in steps:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var l := a.distance_to(b)
		var wa := width * (1.0 - 0.9 * pow(float(i) / steps, 1.4)) * 1.5
		var wb := width * (1.0 - 0.9 * pow(float(i + 1) / steps, 1.4)) * 1.5
		var na := _miter(pts, i)
		var nb := _miter(pts, i + 1)
		var y := Vector3.UP * 0.07
		var q := [[a - na * wa, -1.0, along], [a + na * wa, 1.0, along], [b + nb * wb, 1.0, along + l], [b - nb * wb, -1.0, along + l]]
		for j in [0, 1, 2, 0, 2, 3]:
			s.put(q[j][0] + y, c, Vector2(q[j][1], q[j][2]), Vector2(1, delay), Vector4.ZERO, Vector4(heat, 0, 0, 0))
		along += l
		if twigs > 0 and i > 0 and i < steps - 1 and rng.randf() < 0.5:
			twigs -= 1
			var dir := (b - a).normalized().rotated(Vector3.UP, rng.randf_range(0.6, 1.1) * (1.0 if rng.randf() < 0.5 else -1.0))
			_crack(s, rng, b, b + dir * rng.randf_range(1.4, 3.0), width * 0.55, delay, heat * 0.9, color, 0, along)


static func _miter(pts: Array, i: int) -> Vector3:
	var a: Vector3 = pts[maxi(i - 1, 0)]
	var b: Vector3 = pts[mini(i + 1, pts.size() - 1)]
	return (b - a).normalized().cross(Vector3.UP)


static func _shadow(s: Sheet, from: Vector3, size: float, speed: Vector3, delay: float) -> void:
	for q in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(1, -1)]:
		s.put(from, Color.WHITE, q, Vector2(2, delay), Vector4(speed.x, speed.y, speed.z, size), Vector4.ZERO)


## The blade's trail: a band behind the blade, most of a turn long, its tip a little lower.
static func _trail() -> ArrayMesh:
	var s := Sheet.new()
	var sides := 56
	var sweep := TAU * 0.86
	for i in sides:
		for q in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(1, 0)]:
			var u: float = (float(i) + q.x) / sides
			var r: float = lerpf(0.3, 1.0, q.y) * UNIT
			var a := u * sweep
			s.put(Vector3(sin(a) * r, -0.06 * UNIT * q.y * q.y, cos(a) * r), GOLD, Vector2(u, q.y), Vector2(3, 0), Vector4.ZERO, Vector4.ZERO)
	return s.done(4.0)
