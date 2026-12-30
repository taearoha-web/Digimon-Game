extends RefCounted
## The pieces of วิหารศักดิ์สิทธิ์ (sacred_sanctuary.gd). A kit, never a skill's own script (its
## name starts with "_"). The sky opens (a wreath of small clouds round a halo), a pillar of
## light comes down on the Priest, four gilded wing clasps close round him and hold him where
## he stands, white feathers ride round the ring. Four draws: the floor's rose window, the
## pillar, the gilded pieces, the feathers; each mesh is sculpted here in code once and kept.
## Cosmetic only.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const LIGHT := preload("res://shaders/sanctum_light.gdshader")
const SEAL := preload("res://shaders/sanctum_seal.gdshader")
const GILD := preload("res://shaders/sanctum_gild.gdshader")
const FEATHER := preload("res://shaders/sanctum_feather.gdshader")

## The four clasps stand at the view's corners, so none hides the Priest.
const CORNERS := [0.125, 0.375, 0.625, 0.875]
## Where a clasp stands, and how much bigger than drawn; the halo's radius.
const REACH := 1.35
const CLASP := 1.32
const REACH_SKY := 1.75
const LIFT_SKY := 0.55
## Turns of the script round the pillar, from the halo to the ground.
const WINDS := 2.25

static var _meshes := {}


static func mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"pillar": _meshes[kind] = _pillar(true)
			"pillar_lean": _meshes[kind] = _pillar(false)
			"gild": _meshes[kind] = _gild(true)
			"clasps": _meshes[kind] = _gild(false)
			"ray": _meshes[kind] = _ray()
	return _meshes[kind]


## Its meshes, ready before the first cast.
static func warm() -> void:
	for kind in (["pillar", "gild", "ray"] if VfxBudget.quality() > 0 else ["pillar_lean", "clasps"]):
		mesh(kind)


# ---------------------------------------------------------------------------
# The pillar: UV (round, height in halos), COLOR (the part / 4, near half, along the script)
# ---------------------------------------------------------------------------
## [height, half width]: a skirt where it stands, a waist, a throat at the halo, the sky above.
const VEIL := [[0.0, 2.05], [0.02, 1.84], [0.07, 1.68], [0.2, 1.58], [0.5, 1.52], [0.86, 1.60], [1.0, 1.72], [1.16, 2.15], [1.42, 3.3]]
const CORE := [[0.0, 0.46], [0.3, 0.44], [1.0, 0.56], [1.42, 1.1]]


static func _pillar(fine: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 32 if fine else 20
	_tube(st, VEIL, sides, 0, 0.0)
	_script(st, 0.0, fine)
	_tube(st, CORE, 12 if fine else 8, 1, 0.0)
	_script(st, 1.0, fine)
	_tube(st, VEIL, sides, 0, 1.0)
	return st.commit()


static func _tube(st: SurfaceTool, profile: Array, sides: int, part: int, near: float) -> void:
	for i in profile.size() - 1:
		for j in sides:
			var corners := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]
			for c in corners:
				var ring: Array = profile[c[0]]
				var a := TAU * float(c[1]) / float(sides)
				st.set_color(Color(float(part) / 4.0, near, 0.0))
				st.set_uv(Vector2(float(c[1]) / float(sides), float(ring[0])))
				st.set_normal(Vector3(sin(a), 0, cos(a)))
				st.add_vertex(Vector3(sin(a) * float(ring[1]), float(ring[0]), cos(a) * float(ring[1])))


static func _script(st: SurfaceTool, near: float, fine: bool) -> void:
	var steps := 44 if fine else 28
	for strand in 2:
		for i in steps:
			for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var f := float(i + int(c[0])) / float(steps)
				var a := TAU * (f * WINDS + 0.5 * float(strand))
				var h := lerpf(0.02, 0.99, f) + (float(c[1]) - 0.5) * 0.066
				var r := lerpf(1.24, 1.32, f)
				st.set_color(Color(0.5, near, f))
				st.set_uv(Vector2(float(c[1]), h))
				st.set_normal(Vector3(sin(a), 0, cos(a)))
				st.add_vertex(Vector3(sin(a) * r, h, cos(a) * r))


## The light on someone healed: a short open cone.
static func _ray() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
			var a := TAU * float(i + int(c[0])) / 16.0
			var h := float(c[1])
			var r := lerpf(0.94, 0.80, h)
			st.set_color(Color(0.75, 1.0, 0.0))
			st.set_uv(Vector2(float(i + int(c[0])) / 16.0, h))
			st.set_normal(Vector3(sin(a), 0, cos(a)))
			st.add_vertex(Vector3(sin(a) * r, h * 2.4, cos(a) * r))
	return st.commit()


# ---------------------------------------------------------------------------
# The gilded pieces: UV2.x the piece (0 cloud, 1 halo, 2 clasp), UV2.y its own seed or corner
# ---------------------------------------------------------------------------
static func _gild(sky: bool) -> ArrayMesh:
	var b := K.Build.new()
	if sky:
		_wreath(b)
		_halo(b)
	for corner in CORNERS:
		b.uv2 = Vector2(2.0, corner)
		_clasp(b)
	return b.commit()


static func _wreath(b: K.Build) -> void:
	var n := 11
	for hull in 2:
		for k in n:
			var a := TAU * float(k) / float(n)
			var s := K.rand(float(k) * 2.3 + 1.0)
			var way := Vector3(sin(a), 0, cos(a))
			var side := Vector3(cos(a), 0, -sin(a))
			b.uv2 = Vector2(3.0 * float(hull), 0.0)
			# (Heavy behind and at the sides, wisps towards the camera: the pillar stays in sight.)
			var near := smoothstep(0.15, 0.95, cos(a))
			var big := (0.58 + 0.42 * s) * (1.0 - 0.52 * near)
			var small := 1.0 - 0.45 * near
			var rim := 0.055 * float(hull)
			b.ball(way * (2.30 + 0.10 * s - 0.24 * near) + Vector3.UP * (0.10 * s), Vector3(big, big * 0.66, big) + Vector3.ONE * rim, Color.WHITE, Color.WHITE, 12, 7)
			b.ball(way * (2.90 + 0.16 * s - 0.62 * near) + side * 0.46 * small - Vector3.UP * 0.14, Vector3(0.46, 0.32, 0.46) * small + Vector3.ONE * rim, Color.WHITE, Color.WHITE, 9, 5)


static func _halo(b: K.Build) -> void:
	b.uv2 = Vector2(1.0, 0.0)
	var n := 36
	var rings := []
	for i in n + 1:
		var a := TAU * float(i) / float(n)
		var way := Vector3(sin(a), 0, cos(a))
		rings.append([way * REACH_SKY + Vector3.UP * LIFT_SKY, way * 0.13, Vector3.UP * 0.085])
	b.loft(rings, 5)
	for i in 12:
		var a := TAU * float(i) / 12.0
		var way := Vector3(sin(a), 0, cos(a))
		var side := Vector3(cos(a), 0, -sin(a))
		var reach := 0.95 if i % 3 == 0 else 0.5
		var foot := way * (REACH_SKY + 0.06) + Vector3.UP * LIFT_SKY
		var tip := foot + way * reach + Vector3.UP * 0.22
		var top := foot + Vector3.UP * 0.12
		b.tri(foot - side * 0.11, tip, top)
		b.tri(top, tip, foot + side * 0.11)
		b.tri(foot + side * 0.11, tip, foot - side * 0.11)


## One clasp, shut, its foot at REACH along +Z: a folded wing of five feathers that
## leans in over the Priest, rooted in a gilded boss.
static func _clasp(b: K.Build) -> void:
	b.xf = Transform3D(Basis.from_scale(Vector3.ONE * CLASP), Vector3(0, 0, REACH - CLASP))
	for blade: Array in [[-58.0, 0.66, 0.30], [58.0, 0.66, 0.30], [-30.0, 0.96, 0.36], [30.0, 0.96, 0.36], [0.0, 1.20, 0.42]]:
		_blade(b, deg_to_rad(float(blade[0])), float(blade[1]), float(blade[2]))
	b.emit = 0.5
	b.alpha = 0.3
	b.ball(Vector3(0, 0.08, 1.02), Vector3(0.19, 0.16, 0.16), Color.WHITE, Color.WHITE, 7, 4)
	b.xf = Transform3D.IDENTITY


static func _blade(b: K.Build, lean: float, tall: float, wide: float) -> void:
	var steps := 6
	var spine := []
	for i in steps + 1:
		var t := float(i) / float(steps)
		var up := tall * t
		var bow := 0.20 * sin(PI * minf(t * 1.05, 1.0)) - 0.46 * pow(t, 2.2) * tall
		var half := wide * 0.5 * 1.75 * pow(t + 0.02, 0.5) * pow(1.0 - t, 0.5)
		var at := Vector3(sin(lean) * up, 0.06 + cos(lean) * up, 1.0 + bow - absf(sin(lean)) * 0.10)
		spine.append([at, Vector3(cos(lean), -sin(lean), 0.0) * half, t])
	for i in steps:
		var p: Array = spine[i]
		var q: Array = spine[i + 1]
		var ridge := Vector3(0, 0, 0.055)
		for side in [-1.0, 1.0]:
			var a: Vector3 = p[0] + p[1] * side
			var c: Vector3 = q[0] + q[1] * side
			var m: Vector3 = p[0] + ridge * (1.0 - float(p[2]))
			var o: Vector3 = q[0] + ridge * (1.0 - float(q[2]))
			var n := (o - m).cross(a - m) if side < 0.0 else (a - m).cross(o - m)
			if n.length_squared() < 0.0000001:
				n = Vector3(0, 0, 1)
			n = n.normalized()
			var edge := 0.5 + 0.5 * float(side)
			for v: Array in [[m, 0.5, p[2]], [a, edge, p[2]], [c, edge, q[2]], [m, 0.5, p[2]], [c, edge, q[2]], [o, 0.5, q[2]]]:
				b.v(v[0], n, Color.WHITE, float(v[1]), float(v[2]))


# ---------------------------------------------------------------------------
# The feathers' places
# ---------------------------------------------------------------------------
static func feather_places(count: int) -> Array:
	var out := []
	for k in count:
		var s := (float(k) + 0.5) / float(count)
		var far := lerpf(5.4, 8.4, K.rand(float(k) * 3.1 + 2.0))
		var high := lerpf(0.5, 3.6, K.rand(float(k) * 7.7 + 5.0))
		out.append(Color(s, far / 16.0, high / 8.0, fposmod(float(k) * 0.381966, 1.0)))
	return out
