class_name FoxSummonFx
extends RefCounted
## The art of the summoned nine-tailed fox (FoxSummon): the world boss's own blows (FoxFx: the
## same meshes, brushes and shaders) at the size of a fox as tall as a person, the shrine gate it
## leaps out of, its landing, its little spirits, its little blood moon and the petals it leaves.
## Pictures only: nothing here hurts.
##
## The world boss's red warnings are the raid's alone. What this fox lights on the ground is its
## own: a row of small blue foxfires along the beam's lane, a ring of them round the moon's reach
## (and, for a fox on the enemy's side, round every other blow of its as well).
##
## `tier`: 2 all of it (the hero's own fox), 1 the painted pieces alone (an AI's fox, low
## quality), 0 the least that still shows what strikes whom (foxes past the first few).

const K := preload("res://combat/fox_fx/_kit.gd")
const LIGHT := preload("res://shaders/fox_summon_light.gdshader")
const SOLID := preload("res://shaders/fox_summon_body.gdshader")

## The gate's height at the first rank, metres.
const GATE_TALL := 3.7
## How high the little moon stands over the fox, and its card's half size, in fox heights.
const MOON_UP := 2.15
const MOON_SIZE := 0.62
## Metres between two foxfires of a mark.
const MARK_STEP := 1.35

static var _meshes := {}


## The fox against the world boss: 1 is as big as it.
static func unit(v: NineTailFoxVisual) -> float:
	return v.fit * v.global_basis.get_scale().y


static func ground(at: Vector3, y := 0.0) -> Vector3:
	return Vector3(at.x, y, at.z)


# ---------------------------------------------------------------------------
# Its coming
# ---------------------------------------------------------------------------

## The gate opening beside its summoner: nine foxfires, a small torii painted by them, the light
## inside. It stands `rise` seconds in the making, lets the fox out at `out` and burns away.
static func gate(parent: Node3D, at: Vector3, yaw: float, size: float, rise: float, out: float, tier: int) -> Node3D:
	if not _ok(parent):
		return null
	var root := K.clock(parent, "FoxGateOfLight", at, yaw, out + 0.75)
	root.scale = Vector3.ONE * size
	K.layer(root, "Torii", mesh("torii"), K.material(SOLID, {"mode": 0, "tall": GATE_TALL, "rise": rise * 0.8, "land": out + 0.1, "leave": 0.45}), 0)
	var light := K.layer(root, "Light", mesh("card"), K.material(LIGHT, {"mode": 1, "rise": rise, "land": out + 0.06, "leave": 0.3}), 1)
	light.position = Vector3(0, GATE_TALL * 0.40, -0.02)
	light.scale = Vector3(1.28, 1.52, 1.0)
	var fires := K.material(K.BLOW)
	K.layer(root, "Foxfires", mesh("nine_fires"), fires, 2)
	if tier > 1 and VfxBudget.can_decorate():
		var ring := K.layer(root, "Ground", K.mesh("gate"), K.material(K.BLOW), 1)
		ring.scale = Vector3.ONE * 0.62
	return root


## It comes down: the ground breaks into foxfire out to `reach` metres.
static func landing(parent: Node3D, at: Vector3, reach: float, tier: int, own: bool) -> void:
	if not _ok(parent):
		return
	var root := FoxFx._blow(parent, "FoxLanding", at, 0.0, 2.6, "emerge", reach / 46.0)
	if tier > 1:
		FoxFx._stones(root, "emerge_rock", 2.4)
		FoxFx._dust(root, "emerge_dust", 1.9, Color("7fd8ff"), 14.0, Vector3(0, 3, 0))
	if own:
		FoxFx.shake(root, at, 0.11, 0.42, 0.12, 60.0, 1.6)


## A leap's last trace in the air behind it: petals off its fur.
static func trail(parent: Node3D, v: FoxSummonVisual, tier: int) -> void:
	if tier < 2 or not _ok(parent) or not VfxBudget.can_decorate():
		return
	_petals(parent, v, 90, 0.9, Vector3(0, 2.0, 0), 0.25)


## It burns away into petals that rise.
static func leave(parent: Node3D, v: FoxSummonVisual, after: float, tier: int) -> void:
	if not _ok(parent) or not VfxBudget.can_decorate():
		return
	_petals(parent, v, [50, 130, 260][tier], 1.5, Vector3(0, 7.0, 0), after + 0.55)


static func _petals(parent: Node3D, v: FoxSummonVisual, n: int, life: float, up: Vector3, spread: float) -> void:
	var foot := v.global_position
	var root := K.clock(parent, "FoxPetals", foot, 0.0, life + spread + 0.1)
	FoxFx._petals(root, v.skin_points(n), {"life": life, "goal": foot + up, "heart": v.part_at("chest"), "unit": unit(v)}, spread, 0.42)


# ---------------------------------------------------------------------------
# The wind-up
# ---------------------------------------------------------------------------

## Light gathering on the fox for the move `kind` (and its marks on the ground); the nodes to end
## when the move is cut short.
static func windup(parent: Node3D, v: FoxSummonVisual, kind: String, shapes: Array, lead: float, tier: int, hostile: bool) -> Array:
	var out: Array = []
	if not _ok(parent) or shapes.is_empty():
		return out
	var foot := v.global_position
	foot.y = shapes[0].c.y
	var u := unit(v)
	var falls := kind in ["tails", "rain"]
	var last := FoxMoves.span(shapes)
	var goal := foot + Vector3(0, 46, -6) * u
	if kind == "moon":
		var moon := moon_disc(parent, v, foot, lead, tier)
		out.append(moon)
		goal = moon.global_position
	if hostile or kind in ["beam", "moon"]:
		out.append_array(marks(parent, kind, shapes, lead, hostile))
	if tier == 0:
		return out
	var root := K.clock(parent, "FoxSummonWindup", foot, 0.0, lead + (last if falls else 0.0) + 0.16)
	var mark: Array[Vector4] = []
	for i in 14:
		var m := Vector4.ZERO
		if falls and i < shapes.size():
			var s: Dictionary = shapes[i]
			var p: Vector3 = s.dir if kind == "tails" else s.c
			m = Vector4(p.x, p.y, p.z, lead + float(s.at))
		mark.append(m)
	var mat := K.material(K.WIND, {"lead": lead, "mark": mark, "foot": foot, "goal": goal, "unit": u})
	if kind == "tails":
		mat.set_shader_parameter("tail_len", float(shapes[0].len))
		mat.set_shader_parameter("tail_wide", float(shapes[0].w) * 1.15)
	K.layer(root, "Gather", K.mesh("wind_" + kind), mat, 2)
	var parts := FoxFx._parts(kind)
	# (Weakly: the fox may be gone before its light is.)
	var held: WeakRef = weakref(v)
	root.tick = func(_age: float) -> void:
		var fox := held.get_ref() as FoxSummonVisual
		if fox == null or not fox.is_inside_tree():
			root.queue_free()
			return
		var spots := PackedVector3Array()
		for i in 9:
			spots.append(fox.part_at(String(parts[mini(i, parts.size() - 1)])))
		mat.set_shader_parameter("spot", spots)
	root.tick.call(0.0)
	out.append(root)
	return out


## The little blood moon that rises over it.
static func moon_disc(parent: Node3D, v: FoxSummonVisual, foot: Vector3, lead: float, _tier: int) -> Node3D:
	var tall := v.height * v.global_basis.get_scale().y
	# (A grown fox's moon hangs hardly higher: from the field's camera there is no more sky.)
	var up := v.height * MOON_UP * lerpf(1.0, tall / v.height, 0.12)
	var root := K.clock(parent, "FoxBloodMoon", foot + Vector3.UP * up, 0.0, lead + 0.75)
	var disc := K.layer(root, "Disc", mesh("card"), K.material(LIGHT, {"mode": 0, "rise": lead * 0.62, "land": lead, "leave": 0.6}), -1)
	disc.scale = Vector3.ONE * tall * MOON_SIZE
	disc.extra_cull_margin = tall * 2.0
	return root


## The foxfires along the rim of what is coming.
static func marks(parent: Node3D, kind: String, shapes: Array, lead: float, hostile: bool) -> Array:
	var out: Array = []
	if kind == "rain":
		for s: Dictionary in shapes:
			var root := K.clock(parent, "FoxMark", s.c, 0.0, lead + float(s.at) + 0.1)
			K.layer(root, "Foxfires", _mark_mesh("circle", float(s.r), 0.0, lead), K.material(K.BLOW), 1)
			out.append(root)
		return out
	if kind == "spirits":
		return out
	var sh: Dictionary = shapes[0]
	var type := String(sh.type)
	var a := float(sh.get("r", 0.0))
	var b := float(sh.get("half", 0.0))
	var dir: Vector3 = sh.get("dir", Vector3.BACK)
	match kind:
		"beam":
			a = float(sh.len)
			b = float(sh.w)
		"tails":
			# Nine strips side by side: one wide fan.
			type = "fan"
			a = float(sh.len)
			b = 4.0 * TAU / 13.0 + atan(float(sh.w) * 0.5 / float(sh.len))
			dir = shapes[4].dir
		"moon":
			type = "circle"
	var root := K.clock(parent, "FoxMark", sh.c, atan2(dir.x, dir.z), lead + 0.15)
	var mat := K.material(K.BLOW)
	K.layer(root, "Foxfires", _mark_mesh(type, a, b, lead), mat, 1)
	if not hostile:
		root.scale.y = 0.72
	out.append(root)
	return out


static func _mark_mesh(type: String, a: float, b: float, lead: float) -> ArrayMesh:
	var key := "mark %s %.1f %.2f %.2f" % [type, a, b, lead]
	if _meshes.has(key):
		return _meshes[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var s := K.Paint.new()
	# [place, 0..1 when it lights]
	var at: Array = []
	match type:
		"circle":
			var n := maxi(6, int(round(TAU * a / MARK_STEP)))
			for i in n:
				at.append([K.way(TAU * float(i) / n) * a, absf(float(i) / n * 2.0 - 1.0)])
		"fan":
			var n := maxi(5, int(round(2.0 * b * a / MARK_STEP)))
			for i in n + 1:
				var f := float(i) / n * 2.0 - 1.0
				at.append([K.way(f * b) * a, absf(f)])
			for i in range(1, int(a / MARK_STEP / 1.4)):
				for side in [-1.0, 1.0]:
					at.append([K.way(side * b) * a * float(i) / (a / MARK_STEP / 1.4), 1.0])
		"line":
			var n := int(a / MARK_STEP)
			for i in n + 1:
				var z := lerpf(1.6, a, float(i) / n)
				for side in [-1.0, 1.0]:
					at.append([Vector3(side * b * 0.5, 0, z), float(i) / n])
			at.append([Vector3(0, 0, a), 1.0])
	for p: Array in at:
		var d := float(p[1]) * lead * 0.45
		var spot: Vector3 = p[0]
		s.torn(spot, Vector2(0.42, 0.42), rng.randf() * TAU, d, lead - d + 0.1, K.FOXFIRE, rng.randf(), 0.06, 0.9)
		s.flame(rng, spot, 0.30, rng.randf_range(1.0, 1.35), d, lead - d + 0.12, K.FOXFIRE)
	var m := K.sealed(s, AABB(Vector3(-a - 1.0, -0.5, -a - 1.0), Vector3(a * 2.0 + 2.0, 3.0, a * 2.0 + 2.0)))
	_meshes[key] = m
	return m


# ---------------------------------------------------------------------------
# The blows
# ---------------------------------------------------------------------------

## The blow of one shape, at the moment it lands.
static func strike(parent: Node3D, v: FoxSummonVisual, kind: String, shape: Dictionary, index: int, tier: int, own: bool) -> Node3D:
	if not _ok(parent):
		return null
	var at: Vector3 = shape.c
	var yaw := 0.0
	if shape.has("dir"):
		yaw = atan2((shape.dir as Vector3).x, (shape.dir as Vector3).z)
	match kind:
		"claw":
			var root := FoxFx._blow(parent, "FoxSummonClaw", at, yaw, 1.5, "claw", float(shape.r) / FoxMoves.CLAW_R)
			if tier > 1:
				FoxFx._stones(root, "claw_rock", 1.45)
				FoxFx._dust(root, "claw_dust", 1.3, Color("ff8440"), 9.0, Vector3(0, 0.5, 11))
			if own:
				FoxFx.shake(root, at, 0.05, 0.2, 0.03, 40.0)
		"tails":
			var root := FoxFx._blow(parent, "FoxSummonTail", at, yaw, 1.3, "tail", 1.0)
			var wide := float(shape.w) / FoxMoves.TAIL_W
			root.scale = Vector3(wide, wide * 0.8, float(shape.len) / FoxMoves.TAIL_LEN)
			if tier > 1 and index % 3 == 1:
				FoxFx._stones(root, "tail_rock", 1.2)
			if own and index % 4 == 0:
				FoxFx.shake(root, at, 0.04, 0.16, 0.03, 40.0)
		"rain":
			var root := FoxFx._blow(parent, "FoxSummonRain", at, float(hash(at) % 628) / 100.0, 1.05, "rain", float(shape.r) / FoxMoves.RAIN_R)
			if tier > 1 and index < 3:
				FoxFx._dust(root, "rain_dust", 1.0, Color("9fe4ff"), 5.0, Vector3(0, 0.4, 0))
		"beam":
			return _beam(parent, v, shape, yaw, tier, own)
		"moon":
			_moonfall(parent, shape, tier, own)
	return null


## The boss's beam in its own metres, in a node as small as the fox.
static func _beam(parent: Node3D, v: FoxSummonVisual, shape: Dictionary, yaw: float, tier: int, own: bool) -> Node3D:
	var at: Vector3 = shape.c
	var root := K.clock(parent, "FoxSummonBeam", at, yaw, 2.1)
	var u := unit(v)
	root.scale = Vector3.ONE * u
	var len_ := float(shape.len) / u
	var wide := float(shape.w) / u
	var stretch := Vector3(wide / FoxMoves.BEAM_W, 1.0, len_ / FoxMoves.BEAM_LEN)
	if tier > 0:
		K.layer(root, "Ground", K.mesh("beam_ground"), K.material(K.BLOW), 0).scale = stretch
	if tier > 1:
		if K.level() > 0 and VfxBudget.can_decorate():
			K.layer(root, "Stones", K.mesh("beam_rock"), K.rock_material(2.0, 0.6)).scale = stretch
		if K.level() > 0 and VfxBudget.can_decorate():
			K.layer(root, "Dust", K.mesh("beam_dust"), K.dust_material(2.0, Color("ffb060"), 26.0, Vector3(0, 3.0, 26)), 1).scale = stretch
	var mat := K.material(K.BEAM, {"reach": len_, "wide": wide * 0.42, "life": FoxFx.BEAM_SECONDS})
	K.layer(root, "Beam", K.mesh("beam"), mat, 2)
	var held: WeakRef = weakref(v)
	root.tick = func(_age: float) -> void:
		var fox := held.get_ref() as FoxSummonVisual
		if fox != null and fox.is_inside_tree():
			var p := root.global_transform.affine_inverse() * fox.part_at("mouth")
			mat.set_shader_parameter("mouth", Vector3(clampf(p.x, -3.0, 3.0), clampf(p.y, 1.5, 14.0), clampf(p.z, 1.0, 12.0)))
	root.tick.call(0.0)
	if own:
		var mid := at + (shape.dir as Vector3) * float(shape.len) * 0.4
		FoxFx.shake(root, mid, 0.07, 0.35, 0.05, 45.0)
		root.due.append([0.4, func(): FoxFx.shake(root, mid, 0.05, 0.35, 0.0, 45.0)])
	return root


## The moon comes down over everything within its ring.
static func _moonfall(parent: Node3D, shape: Dictionary, tier: int, own: bool) -> void:
	var life := 1.9
	var at: Vector3 = shape.c
	var root := K.clock(parent, "FoxSummonMoonfall", at + Vector3.UP * 0.16, 0.0, life)
	root.scale = Vector3.ONE * float(shape.r) / FoxMoves.MOON_R
	FoxFx._moon_floor(root, {"c": root.global_position, "r": FoxMoves.MOON_R}, 0.0, true, life)
	if tier > 0:
		K.layer(root, "Shafts", K.mesh("moon"), K.material(K.BLOW), 1)
	if own:
		FoxFx.flash(parent, Color(1.0, 0.45, 0.36), 0.16, 0.4)
		FoxFx.shake(root, at, 0.11, 0.5, 0.1, 60.0, 1.6)


# ---------------------------------------------------------------------------
# Its little spirits
# ---------------------------------------------------------------------------

## The little spirits bounding from round the fox to its foes. `runs`: [{who: which of them, at:
## the second it sets off, land: the second it strikes, foe: Node3D, to: where the foe was last
## seen}], a spirit's runs in order. One draw for all of them.
static func spirits(parent: Node3D, v: FoxSummonVisual, runs: Array, tier: int) -> Node3D:
	if not _ok(parent) or runs.is_empty():
		return null
	var foot := v.global_position
	var last := 0.0
	var n := 0
	for r: Dictionary in runs:
		last = maxf(last, float(r.land))
		n = maxi(n, int(r.who) + 1)
	var root := K.clock(parent, "FoxSpirits", foot, 0.0, last + 0.5)
	var big := v.height * v.global_basis.get_scale().y / 3.1
	var from: Array = []
	for i in n:
		from.append(foot + K.way(v.global_rotation.y + (float(i) - (n - 1) * 0.5) * 0.62 + PI) * 2.3 * big)
	if tier > 1:
		for p: Vector3 in from:
			FoxFx._blow(parent, "FoxSpiritGate", p, 0.0, 1.4, "gate", 0.38 * big)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh("spirit")
	mm.instance_count = n
	var node := MultiMeshInstance3D.new()
	node.name = "Foxes"
	node.multimesh = mm
	node.material_override = K.material(SOLID, {"mode": 1})
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 12, 40))
	root.add_child(node)
	root.mats.append(node.material_override)
	VfxBudget.track_decoration(node)
	var hidden := Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -5, 0))
	root.tick = func(age: float) -> void:
		for i in n:
			var place := hidden
			var start: Vector3 = from[i]
			for r: Dictionary in runs:
				if int(r.who) != i:
					continue
				# (Untyped: a foe may be freed on the way.)
				var foe: Variant = r.foe
				if is_instance_valid(foe) and (foe as Node3D).is_inside_tree():
					r.to = (foe as Node3D).global_position
				if age < float(r.at) or age > float(r.land) + 0.18:
					start = r.to
					continue
				var k := clampf((age - float(r.at)) / (float(r.land) - float(r.at)), 0.0, 1.0)
				var to: Vector3 = r.to
				var way := ground(to - start)
				var far := maxf(way.length(), 0.01)
				var hops := maxf(1.0, roundf(far / 3.6))
				var hop := fposmod(k * hops, 1.0) if k < 1.0 else 1.0
				var tall := 0.55 * big * (1.0 if k * hops < hops - 1.0 else 1.7)
				var pos := start.lerp(to, k) + Vector3.UP * (tall * 4.0 * hop * (1.0 - hop) + 0.06)
				if k >= 1.0:
					pos = to + way / far * (age - float(r.land)) * 9.0 + Vector3.UP * 0.5
				var pitch := (0.5 - hop) * 1.0
				var size := sqrt(big) * 1.55 * smoothstep(0.0, 0.14, age - float(r.at) + 0.04) * (1.0 - smoothstep(0.0, 0.18, age - float(r.land)))
				place = Transform3D(Basis(Vector3.UP, atan2(way.x, way.z)) * Basis(Vector3.RIGHT, -pitch) * Basis.from_scale(Vector3.ONE * maxf(size, 0.001)), pos - foot)
				break
			mm.set_instance_transform(i, place)
	root.tick.call(0.0)
	return root


## A spirit tears through a foe.
static func spirit_hit(parent: Node3D, at: Vector3, tier: int) -> void:
	if tier > 0 and _ok(parent):
		FoxFx._blow(parent, "FoxSpiritHit", at, randf() * TAU, 0.9, "rain", 0.26)


# ---------------------------------------------------------------------------
# Its own meshes
# ---------------------------------------------------------------------------

static func mesh(kind: String) -> ArrayMesh:
	if not _meshes.has(kind):
		match kind:
			"card": _meshes[kind] = _card()
			"torii": _meshes[kind] = _torii()
			"spirit": _meshes[kind] = _spirit()
			"nine_fires": _meshes[kind] = _nine_fires()
	return _meshes[kind]


static func _card() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, -1, 0), Vector3(-1, 1, 0), Vector3(1, 1, 0), Vector3(1, -1, 0)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


## The mounts' sculpting tool with a second coordinate: how a vertex swings.
class Sculpt:
	extends MountSculpt
	var swing := PackedVector2Array()

	## Everything written since the last call swings by `by`(place) -> Vector2.
	func swings(by: Callable) -> void:
		for i in range(swing.size(), verts.size()):
			swing.append(by.call(verts[i]))

	func done() -> ArrayMesh:
		swings(func(_p: Vector3): return Vector2.ZERO)
		_face_out()
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		arrays[Mesh.ARRAY_COLOR] = cols
		arrays[Mesh.ARRAY_TEX_UV2] = swing
		arrays[Mesh.ARRAY_INDEX] = idx
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return out


## A square beam from a to b (half sizes `h`), flat faces.
static func _timber(s: MountSculpt, a: Vector3, b: Vector3, h: Vector2, ref: Vector3, tone: Color, tip := 1.0) -> void:
	var y := (b - a).normalized()
	var x := y.cross(ref).normalized()
	var z := x.cross(y).normalized()
	var c := [[-1, -1], [1, -1], [1, 1], [-1, 1]]
	for k in 4:
		var p: Array = c[k]
		var q: Array = c[(k + 1) % 4]
		var n: Vector3 = (x * float(p[0] + q[0]) * 0.5 / 1.0 + z * float(p[1] + q[1]) * 0.5).normalized()
		_face(s, [a + x * p[0] * h.x + z * p[1] * h.y, a + x * q[0] * h.x + z * q[1] * h.y,
			b + (x * q[0] * h.x + z * q[1] * h.y) * tip, b + (x * p[0] * h.x + z * p[1] * h.y) * tip], n, tone)
	for end: Array in [[a, -y, 1.0], [b, y, tip]]:
		var pts: Array = []
		for p: Array in c:
			pts.append((end[0] as Vector3) + (x * p[0] * h.x + z * p[1] * h.y) * float(end[2]))
		_face(s, pts, end[1], tone.darkened(0.1))


static func _face(s: MountSculpt, pts: Array, n: Vector3, tone: Color) -> void:
	var base := s.verts.size()
	for p: Vector3 in pts:
		s.verts.append(p)
		s.norms.append(n)
		s.cols.append(tone)
	s.idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])


## The shrine gate: vermilion posts on black feet, a dark swept lintel edged with gold, a rope of
## straw with paper streamers.
static func _torii() -> ArrayMesh:
	var s := Sculpt.new()
	var red := Color("ec4327")
	var red_dk := Color("b92a22")
	var ink := Color("35182a")
	var gilt := Color("ffcf4a")
	var tall := GATE_TALL
	for side in [-1.0, 1.0]:
		var foot := Vector3(side * 1.52, 0, 0)
		var head := Vector3(side * 1.34, tall * 0.88, 0)
		s.tube([foot, foot.lerp(head, 0.5), head], [Vector2(0.17, 0.17), Vector2(0.155, 0.155), Vector2(0.14, 0.14)], [red_dk, red, red], 10)
		s.tube([foot, foot.lerp(head, 0.13)], [Vector2(0.23, 0.23), Vector2(0.21, 0.21)], [ink, ink], 10)
		s.tube([foot.lerp(head, 0.13), foot.lerp(head, 0.155)], [Vector2(0.225, 0.225), Vector2(0.225, 0.225)], [gilt, gilt], 10)
	# The tie beam and the strut between the two beams.
	_timber(s, Vector3(-1.95, tall * 0.70, 0), Vector3(1.95, tall * 0.70, 0), Vector2(0.09, 0.14), Vector3.UP, red)
	_timber(s, Vector3(0, tall * 0.70, 0), Vector3(0, tall * 0.9, 0), Vector2(0.14, 0.07), Vector3.BACK, gilt)
	# The lintel: red below, dark above, its ends swept up.
	for part: Array in [[tall * 0.88, 0.12, 0.13, red, 2.12], [tall * 0.945, 0.10, 0.20, ink, 2.42], [tall * 0.985, 0.03, 0.225, gilt, 2.50]]:
		var last := Vector3.ZERO
		for i in 9:
			var u := float(i) / 8.0 * 2.0 - 1.0
			var p := Vector3(u * float(part[4]), float(part[0]) + 0.34 * pow(absf(u), 2.6), 0)
			if i > 0:
				_timber(s, last - (p - last) * 0.03, p + (p - last) * 0.03, Vector2(float(part[2]), float(part[1])), Vector3.UP, part[3])
			last = p
	# The rope and its paper.
	var rope: Array = []
	for i in 9:
		var u := float(i) / 8.0 * 2.0 - 1.0
		rope.append(Vector3(u * 1.36, tall * 0.665 - 0.26 * (1.0 - u * u), 0.13))
	s.tube(rope, [Vector2(0.05, 0.05), Vector2(0.075, 0.075), Vector2(0.09, 0.09), Vector2(0.10, 0.10), Vector2(0.105, 0.105), Vector2(0.10, 0.10), Vector2(0.09, 0.09), Vector2(0.075, 0.075), Vector2(0.05, 0.05)], [Color("ffe9b8")], 6)
	for i in 4:
		var top: Vector3 = rope[1 + i * 2]
		for k in 3:
			var x := top.x + (0.07 if k % 2 else -0.07)
			_timber(s, Vector3(x, top.y - 0.07 - 0.15 * k, 0.15), Vector3(x, top.y - 0.23 - 0.15 * k, 0.15), Vector2(0.085, 0.012), Vector3.BACK, Color("fffaf0"))
	return s.done()


## Nine foxfires that light one by one on an arch round the gate, then rush into it.
static func _nine_fires() -> ArrayMesh:
	var s := K.Paint.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 9:
		var a := lerpf(-1.95, 1.95, float(i) / 8.0)
		var at := Vector3(sin(a) * 2.35, GATE_TALL * 0.52 + cos(a) * 2.0, 0.25)
		var d := 0.05 + 0.055 * float(i if i < 5 else 8 - i) + (0.03 if i > 4 else 0.0)
		s.flame(rng, at, 0.34, 1.15, d, 1.18 - d, K.FOXFIRE)
		s.flash(at + Vector3.UP * 0.25, 0.1, 0.62, d, 0.22, K.FOXFIRE, 0.2 + 0.05 * i)
		# The rush in, as the fox comes out.
		for k in 2:
			s.petal(rng, at + Vector3.UP * 0.3, 0.16, 1.02 + 0.03 * k, 0.4, K.FOXFIRE, (Vector3(0, GATE_TALL * 0.4, 0.4) - at) * 3.0, 0.4, 0.0)
	return K.sealed(s, AABB(Vector3(-4, -1, -4), Vector3(8, 8, 8)))


## A spirit: a small running fox of light, nose to +Z, about a metre long.
static func _spirit() -> ArrayMesh:
	var s := Sculpt.new()
	var body := Color(0.35, 0, 0)
	var pale := Color(0.75, 0, 0)
	var dark := Color(0, 0, 0.9)
	# Trunk, neck and head in one skin.
	s.tube([Vector3(0, 0.40, -0.34), Vector3(0, 0.44, -0.24), Vector3(0, 0.43, 0.0), Vector3(0, 0.46, 0.22), Vector3(0, 0.56, 0.36), Vector3(0, 0.60, 0.46)],
		[Vector2(0.03, 0.03), Vector2(0.12, 0.10), Vector2(0.12, 0.10), Vector2(0.15, 0.12), Vector2(0.11, 0.09), Vector2(0.05, 0.05)], [body], 8)
	s.blob(Vector3(0, 0.62, 0.47), Vector3(0.135, 0, 0), Vector3(0, 0.12, 0), Vector3(0, 0, 0.13), pale, body, 8, 5)
	s.tube([Vector3(0, 0.60, 0.54), Vector3(0, 0.575, 0.66), Vector3(0, 0.565, 0.75)], [Vector2(0.075, 0.085), Vector2(0.045, 0.05), Vector2(0.012, 0.012)], [pale], 6)
	for side in [-1.0, 1.0]:
		s.tube([Vector3(side * 0.075, 0.69, 0.44), Vector3(side * 0.10, 0.80, 0.41), Vector3(side * 0.12, 0.90, 0.37)], [Vector2(0.035, 0.055), Vector2(0.026, 0.04), Vector2(0.004, 0.004)], [body, body, dark], 6, Vector3.BACK)
		s.blob(Vector3(side * 0.062, 0.635, 0.575), Vector3(0.022, 0, 0), Vector3(0, 0.030, 0.006), Vector3(0, -0.004, 0.02), dark, dark, 6, 3)
	s.swings(func(_p: Vector3): return Vector2.ZERO)
	for leg: Array in [[0.09, 0.24, 0.0], [-0.09, 0.24, 0.12], [0.09, -0.22, 0.52], [-0.09, -0.22, 0.64]]:
		var x := float(leg[0])
		var z := float(leg[1])
		s.tube([Vector3(x, 0.42, z), Vector3(x, 0.20, z + 0.02), Vector3(x, 0.02, z + 0.05)], [Vector2(0.055, 0.065), Vector2(0.034, 0.038), Vector2(0.024, 0.028)], [body, body, dark], 6)
		s.swings(func(p: Vector3): return Vector2(clampf((0.42 - p.y) / 0.42, 0.0, 1.0), float(leg[2])))
	# Three tails.
	for i in 3:
		var side := float(i) - 1.0
		s.tube([Vector3(0, 0.44, -0.30), Vector3(side * 0.10, 0.56, -0.50), Vector3(side * 0.22, 0.66, -0.74), Vector3(side * 0.30, 0.64, -0.98), Vector3(side * 0.34, 0.58, -1.16)],
			[Vector2(0.03, 0.03), Vector2(0.075, 0.075), Vector2(0.095, 0.095), Vector2(0.06, 0.06), Vector2(0.004, 0.004)], [body, body, body, pale, pale], 6)
		s.swings(func(p: Vector3): return Vector2(clampf((-0.30 - p.z) / 0.86, 0.0, 1.0), 2.0))
	return s.done()


static func _ok(parent: Node3D) -> bool:
	return parent != null and is_instance_valid(parent) and parent.is_inside_tree()


## Every mesh of its moves, one a frame while the map loads (all at once without a tree).
const KINDS: Array[String] = ["torii", "card", "nine_fires", "spirit"]


static func warm(slicer: SceneTree = null) -> void:
	for kind in KINDS:
		mesh(kind)
		if slicer != null:
			await FrameSlicer.pace(slicer)
	NineTailFox.mesh(true)
	if slicer != null:
		await FrameSlicer.pace(slicer)
	await FoxFx.warm(slicer)
