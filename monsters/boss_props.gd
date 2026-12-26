class_name BossProps
extends RefCounted
## What the bosses' own blows are made of (BossActs, monsters/acts): small sculpted things
## that grow out of the ground, fly, fall and sink away. A prop is one mesh and one draw,
## its colours in the vertices, on three materials the whole game shares: solid (cartoon
## light, reads by day), glow (its own light, blended, reads by day) and flare (additive,
## for sparks over something dark). Meshes are built once, under a name, and kept until the
## field is left (release_cache). Everything frees itself; nothing here is a light or a
## particle system. Metres, y up, a prop stands on y 0 and faces +Z.

static var _meshes := {}
static var _solid: StandardMaterial3D
static var _glow: StandardMaterial3D
static var _flare: StandardMaterial3D


## Builds a prop's mesh out of simple solids. Each takes a colour, or two (foot, tip).
class Build:
	extends RefCounted
	var _st := SurfaceTool.new()
	## Where the next pieces go.
	var at := Transform3D.IDENTITY

	func _init() -> void:
		_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func _tri(a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
		var pa := at * a
		var pb := at * b
		var pc := at * c
		var n := (pc - pa).cross(pb - pa)
		if n.length_squared() < 1e-12:
			return
		n = n.normalized()
		for v: Array in [[pa, ca], [pb, cb], [pc, cc]]:
			_st.set_color(v[1])
			_st.set_normal(n)
			_st.add_vertex(v[0])

	func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, cab: Color, ccd: Color) -> void:
		_tri(a, b, c, cab, cab, ccd)
		_tri(a, c, d, cab, ccd, ccd)

	## Turned on a wheel round y: [param profile] of Vector2(radius, height) from the foot
	## up, [param colors] one per point (the last repeats).
	func lathe(profile: Array, colors: Array, sides := 10) -> Build:
		for i in profile.size() - 1:
			var p: Vector2 = profile[i]
			var q: Vector2 = profile[i + 1]
			var cp: Color = colors[mini(i, colors.size() - 1)]
			var cq: Color = colors[mini(i + 1, colors.size() - 1)]
			for s in sides:
				var a := TAU * float(s) / float(sides)
				var b := TAU * float(s + 1) / float(sides)
				_quad(Vector3(cos(a) * p.x, p.y, sin(a) * p.x), Vector3(cos(b) * p.x, p.y, sin(b) * p.x),
					Vector3(cos(b) * q.x, q.y, sin(b) * q.x), Vector3(cos(a) * q.x, q.y, sin(a) * q.x), cp, cq)
		return self

	## A tapering limb through [param points], radius [param r0] to [param r1] (0: a point):
	## a claw, a horn, a root, a tentacle, a bone, a lightning bolt.
	func limb(points: Array, r0: float, r1: float, c0: Color, c1: Color, sides := 6) -> Build:
		var rings: Array = []
		for i in points.size():
			var way: Vector3 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
			var side := way.cross(Vector3.FORWARD if absf(way.z) < 0.9 else Vector3.RIGHT).normalized()
			var up := side.cross(way).normalized()
			var u := float(i) / float(maxi(points.size() - 1, 1))
			var r := lerpf(r0, r1, u)
			var ring: Array = []
			for s in sides:
				var a := TAU * float(s) / float(sides)
				ring.append(points[i] + (side * cos(a) + up * sin(a)) * r)
			rings.append([ring, c0.lerp(c1, u)])
		for i in rings.size() - 1:
			for s in sides:
				var t := (s + 1) % sides
				_quad(rings[i][0][t], rings[i][0][s], rings[i + 1][0][s], rings[i + 1][0][t], rings[i][1], rings[i + 1][1])
		return self

	## A ball or an egg.
	func ball(center: Vector3, radii: Vector3, foot: Color, top: Color, sides := 8, rows := 5) -> Build:
		for i in rows:
			var u := PI * float(i) / float(rows) - PI * 0.5
			var v := PI * float(i + 1) / float(rows) - PI * 0.5
			var cu := foot.lerp(top, float(i) / float(rows))
			var cv := foot.lerp(top, float(i + 1) / float(rows))
			for s in sides:
				var a := TAU * float(s) / float(sides)
				var b := TAU * float(s + 1) / float(sides)
				_quad(center + Vector3(cos(a) * cos(u), sin(u), sin(a) * cos(u)) * radii, center + Vector3(cos(b) * cos(u), sin(u), sin(b) * cos(u)) * radii,
					center + Vector3(cos(b) * cos(v), sin(v), sin(b) * cos(v)) * radii, center + Vector3(cos(a) * cos(v), sin(v), sin(a) * cos(v)) * radii, cu, cv)
		return self

	## A crystal or a stone: a faceted column to a point, leaning by [param lean] metres.
	func shard(foot: Vector3, r: float, tall: float, c0: Color, c1: Color, lean := Vector3.ZERO, sides := 5, shoulder := 0.62) -> Build:
		var tip := foot + Vector3(0, tall, 0) + lean
		for s in sides:
			var a := TAU * float(s) / float(sides)
			var b := TAU * float(s + 1) / float(sides)
			var pa := foot + Vector3(cos(a), 0, sin(a)) * r
			var pb := foot + Vector3(cos(b), 0, sin(b)) * r
			var qa := foot + Vector3(cos(a), 0, sin(a)) * r * 0.86 + Vector3(0, tall * shoulder, 0) + lean * shoulder
			var qb := foot + Vector3(cos(b), 0, sin(b)) * r * 0.86 + Vector3(0, tall * shoulder, 0) + lean * shoulder
			var shade := c0.lerp(c1, 0.25 * float(s % 2))
			_quad(pa, pb, qb, qa, shade, shade.lerp(c1, 0.6))
			_tri(qa, qb, tip, shade.lerp(c1, 0.6), shade.lerp(c1, 0.6), c1)
		return self

	## A flat leaf, petal, feather or blade from [param foot] to [param tip], [param wide]
	## at its widest, both faces.
	func leaf(foot: Vector3, tip: Vector3, wide: Vector3, c0: Color, c1: Color, belly := 0.45, cup := Vector3.ZERO) -> Build:
		var mid := foot.lerp(tip, belly) + cup
		_tri(foot, mid + wide * 0.5, mid - wide * 0.5, c0, c0.lerp(c1, 0.5), c0.lerp(c1, 0.5))
		_tri(mid + wide * 0.5, tip, mid - wide * 0.5, c0.lerp(c1, 0.5), c1, c0.lerp(c1, 0.5))
		_tri(foot, mid - wide * 0.5, mid + wide * 0.5, c0, c0.lerp(c1, 0.5), c0.lerp(c1, 0.5))
		_tri(mid + wide * 0.5, mid - wide * 0.5, tip, c0.lerp(c1, 0.5), c0.lerp(c1, 0.5), c1)
		return self

	## A flat band on the ground from radius [param r0] to [param r1] (alpha in the colours).
	func disc(r0: float, r1: float, c0: Color, c1: Color, sides := 32, y := 0.05, from := 0.0, sweep := TAU) -> Build:
		for s in sides:
			var a := from + sweep * float(s) / float(sides)
			var b := from + sweep * float(s + 1) / float(sides)
			_quad(Vector3(cos(a) * r1, y, sin(a) * r1), Vector3(cos(b) * r1, y, sin(b) * r1), Vector3(cos(b) * r0, y, sin(b) * r0), Vector3(cos(a) * r0, y, sin(a) * r0), c1, c0)
		return self

	func done() -> ArrayMesh:
		return _st.commit()


## The mesh called [param key] ("<look>_<thing>"), made by [param make] (Build -> void) once.
static func mesh(key: String, make: Callable) -> ArrayMesh:
	if not _meshes.has(key):
		var b := Build.new()
		make.call(b)
		_meshes[key] = b.done()
	return _meshes[key]


static func release_cache() -> void:
	_meshes.clear()


static func solid() -> StandardMaterial3D:
	if _solid == null:
		_solid = _new_mat()
		_solid.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		_solid.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		_solid.roughness = 1.0
	return _solid


static func glow() -> StandardMaterial3D:
	if _glow == null:
		_glow = _new_mat()
		_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_glow.cull_mode = BaseMaterial3D.CULL_DISABLED
		_glow.disable_fog = true
	return _glow


static func flare() -> StandardMaterial3D:
	if _flare == null:
		_flare = _new_mat()
		_flare.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flare.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_flare.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_flare.cull_mode = BaseMaterial3D.CULL_DISABLED
		_flare.disable_fog = true
	return _flare


static func _new_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	MaterialKeeper.keep(m)
	return m


## Hangs [param mesh_] on [param parent] (a field, a cast, a socket) as it is.
static func put(parent: Node, mesh_: Mesh, pos: Vector3, opts := {}) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh_
	mi.material_override = opts.get("mat", solid())
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	if opts.get("world", false):
		mi.top_level = true
	mi.position = pos
	mi.rotation = Vector3(float(opts.get("tilt", 0.0)), float(opts.get("yaw", 0.0)), float(opts.get("lean", 0.0)))
	mi.scale = _size(opts)
	return mi


static func _size(opts: Dictionary) -> Vector3:
	var s: Variant = opts.get("size", 1.0)
	return s if s is Vector3 else Vector3.ONE * float(s)


## Bursts out of the ground at [param pos], stays, and sinks away. opts: size (float or
## Vector3), yaw, tilt, lean, delay, rise (0.16 s), hold (0.5), sink (0.35), spin (turns while
## it lives), flat (true: it spreads instead of rising), mat. Null when the screen is full of
## effects already (unless "must").
static func pop(parent: Node, mesh_: Mesh, pos: Vector3, opts := {}) -> MeshInstance3D:
	if not opts.get("must", false) and not VfxBudget.can_decorate():
		return null
	var mi := put(parent, mesh_, pos, opts)
	VfxBudget.track_decoration(mi)
	var full := mi.scale
	var flat := bool(opts.get("flat", false))
	var small := Vector3(full.x * 0.05, full.y, full.z * 0.05) if flat else Vector3(full.x * 0.6, full.y * 0.02, full.z * 0.6)
	mi.scale = small
	var rise := float(opts.get("rise", 0.16))
	var hold := float(opts.get("hold", 0.5))
	var sink := float(opts.get("sink", 0.35))
	var t := mi.create_tween()
	if float(opts.get("delay", 0.0)) > 0.0:
		mi.visible = false
		t.tween_interval(float(opts.delay))
		t.tween_callback(mi.show)
	t.tween_property(mi, "scale", full, rise).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if opts.has("spin"):
		var whirl := mi.create_tween()
		whirl.tween_property(mi, "rotation:y", mi.rotation.y + TAU * float(opts.spin), rise + hold + sink).set_delay(float(opts.get("delay", 0.0)))
	t.tween_interval(hold)
	t.tween_property(mi, "scale", Vector3(full.x * 0.02, full.y, full.z * 0.02) if flat else small, sink).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(mi.queue_free)
	return mi


## Many of the same at once in one draw: [param places] are Transform3D; they burst out one
## after the other over [param spread] seconds and sink together. opts as pop.
static func crowd(parent: Node, mesh_: Mesh, pos: Vector3, places: Array, spread := 0.0, opts := {}) -> MultiMeshInstance3D:
	if places.is_empty() or (not opts.get("must", false) and not VfxBudget.can_decorate()):
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh_
	mm.instance_count = places.size()
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = opts.get("mat", solid())
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.position = pos
	mi.rotation.y = float(opts.get("yaw", 0.0))
	VfxBudget.track_decoration(mi)
	var rise := float(opts.get("rise", 0.16))
	var hold := float(opts.get("hold", 0.5))
	var sink := float(opts.get("sink", 0.35))
	var n := places.size()
	var grow := func(age: float) -> void:
		for i in n:
			var born := age - spread * float(i) / float(maxi(n - 1, 1))
			var k := 0.0
			if born > 0.0:
				k = BossActs.eased(born / rise, BossActs.BACK)
			if age > rise + spread + hold:
				k = 1.0 - BossActs.eased((age - rise - spread - hold) / sink, BossActs.IN)
			var x: Transform3D = places[i]
			mm.set_instance_transform(i, Transform3D(x.basis * Basis.from_scale(Vector3.ONE * maxf(k, 0.001)), x.origin))
	grow.call(0.0)
	var life := rise + spread + hold + sink
	var t := mi.create_tween()
	t.tween_method(grow, 0.0, life, life)
	t.tween_callback(mi.queue_free)
	return mi


## Thrown from [param from] to [param to] in [param secs], over an arc [param arc] metres
## high; then [param landed] is called with where it fell. opts: size, spin (turns), mat, point
## (true: its +Z leads the way), keep (seconds it lies there).
static func throw(parent: Node, mesh_: Mesh, from: Vector3, to: Vector3, secs: float, arc := 2.0, opts := {}, landed := Callable()) -> MeshInstance3D:
	var mi := put(parent, mesh_, Vector3.ZERO, opts)
	mi.top_level = true
	mi.global_position = from
	secs = maxf(secs, 0.05)
	var t := mi.create_tween()
	var spin := float(opts.get("spin", 0.0))
	var turned := mi.rotation
	var point := bool(opts.get("point", false))
	t.tween_method(func(u: float) -> void:
		var p := from.lerp(to, u) + Vector3(0, arc * 4.0 * u * (1.0 - u), 0)
		if point and p.distance_squared_to(mi.global_position) > 1e-6:
			var way := (p - mi.global_position).normalized()
			mi.global_basis = Basis.looking_at(-way, Vector3.UP if absf(way.y) < 0.98 else Vector3.RIGHT) * Basis.from_scale(_size(opts))
		elif spin != 0.0:
			mi.rotation = turned + Vector3(TAU * spin * u, 0, 0)
		mi.global_position = p, 0.0, 1.0, secs)
	t.tween_callback(func() -> void:
		if landed.is_valid():
			landed.call(to))
	if float(opts.get("keep", 0.0)) > 0.0:
		t.tween_interval(float(opts.keep))
		t.tween_property(mi, "scale", _size(opts) * 0.02, 0.2)
	t.tween_callback(mi.queue_free)
	return mi


## A thing that follows [param where] (Callable -> Vector3) every frame until its parent goes:
## what gathers in the mouth or over the hands during a wind-up.
static func follow(parent: Node, mesh_: Mesh, where: Callable, opts := {}) -> MeshInstance3D:
	var mi := put(parent, mesh_, Vector3.ZERO, opts)
	mi.top_level = true
	mi.global_position = where.call()
	mi.scale = _size(opts) * 0.02
	mi.create_tween().tween_property(mi, "scale", _size(opts), float(opts.get("rise", 0.6))).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var spin := float(opts.get("spin", 0.0))
	var loop := mi.create_tween().set_loops()
	loop.tween_method(func(u: float) -> void:
		mi.global_position = where.call()
		if spin != 0.0:
			mi.rotation.y = TAU * u * spin, 0.0, 1.0, 1.0)
	return mi
