class_name MountSculpt
extends RefCounted
## The sculpting tool of the mounts' bodies (the *_model.gd beside it: WolfModel, StagModel,
## GriffinModel, DrakeModel, DarkSteedModel): skins lofted ring by ring along smooth
## profiles, tubes, blobs and domes, the colours in the vertices, written into one mesh.
## Two materials draw all of it: lit() (toon light and a rim) and glow() (unshaded).
## A mesh is built once and shared: MountSculpt.mesh("wolf/body", func(s): ...).

static var _meshes: Dictionary = {}
static var _lit: StandardMaterial3D
static var _glow: StandardMaterial3D


## The shared mesh `key` ("wolf/head"), sculpted by `draw`(MountSculpt) the first time.
static func mesh(key: String, draw: Callable) -> ArrayMesh:
	if not _meshes.has(key):
		var s := MountSculpt.new()
		draw.call(s)
		_meshes[key] = s.commit()
	return _meshes[key]


## The lit paint: toon light, the colours in the vertices, a strong rim (the sheen of a
## black coat and of polished plate), both faces drawn (the armour's shells are open).
static func lit() -> StandardMaterial3D:
	if _lit == null:
		_lit = StandardMaterial3D.new()
		_lit.vertex_color_use_as_albedo = true
		_lit.vertex_color_is_srgb = true
		_lit.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		_lit.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		_lit.roughness = 1.0
		_lit.rim_enabled = true
		_lit.rim = 0.3
		_lit.rim_tint = 0.3
		_lit.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _lit


## The glowing paint: unshaded, the colours in the vertices (bright in daylight and in
## ยมโลก's dark alike).
static func glow() -> StandardMaterial3D:
	if _glow == null:
		_glow = StandardMaterial3D.new()
		_glow.vertex_color_use_as_albedo = true
		_glow.vertex_color_is_srgb = true
		_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _glow


var verts := PackedVector3Array()
var norms := PackedVector3Array()
var cols := PackedColorArray()
var idx := PackedInt32Array()


## A skin over `rings` ({c: centre, u, w: half axes, w2: the half axis below (optional),
## col | top/mid/low: colours by height on the ring}), `sides` round, from angle a0 to
## a1 (a full turn closes it). Smooth normals, measured on the skin itself.
func loft(rings: Array, sides: int, a0 := 0.0, a1 := TAU) -> void:
	var closed := absf((a1 - a0) - TAU) < 0.001
	var n := sides + 1
	var base := verts.size()
	var count := rings.size()
	for i in count:
		var r: Dictionary = rings[i]
		var c: Vector3 = r.c
		var u: Vector3 = r.u
		var w: Vector3 = r.w
		var w2: Vector3 = r.get("w2", w)
		for j in n:
			var a := lerpf(a0, a1, float(j) / float(sides))
			var s := sin(a)
			verts.append(c + u * cos(a) + (w if s >= 0.0 else w2) * s)
			cols.append(_tone(r, s))
			norms.append(Vector3.UP)
	for i in count:
		var c: Vector3 = rings[i].c
		var axis: Vector3 = (rings[mini(i + 1, count - 1)].c as Vector3) - (rings[maxi(i - 1, 0)].c as Vector3)
		for j in n:
			var jn := (j + 1) % sides if closed else mini(j + 1, sides)
			var jp := (j - 1 + sides) % sides if closed else maxi(j - 1, 0)
			var p := verts[base + i * n + j]
			var ta := verts[base + i * n + jn] - verts[base + i * n + jp]
			var ts := verts[base + mini(i + 1, count - 1) * n + j] - verts[base + maxi(i - 1, 0) * n + j]
			var nn := ts.cross(ta)
			var out := p - c
			if nn.length_squared() < 1e-12 or out.length_squared() < 1e-7:
				# A closed end: along the axis, away from the rest.
				nn = axis.normalized() * (1.0 if i == count - 1 else -1.0)
				if nn.length_squared() < 0.5:
					nn = Vector3.UP
			else:
				nn = nn.normalized()
				if nn.dot(out) < 0.0:
					nn = -nn
			norms[base + i * n + j] = nn
	for i in count - 1:
		for j in sides:
			var a := base + i * n + j
			idx.append(a)
			idx.append(a + n)
			idx.append(a + 1)
			idx.append(a + 1)
			idx.append(a + n)
			idx.append(a + n + 1)


static func _tone(r: Dictionary, s: float) -> Color:
	if r.has("col"):
		return r.col
	var mid: Color = r.mid
	if s >= 0.0:
		return mid.lerp(r.top, pow(s, 1.6))
	return mid.lerp(r.low, pow(-s, 1.3))


## A tube along `path`: radii[i] is Vector2(in the plane across `ref`, along `ref`),
## tones[i] its colour. `ref` is the direction the path never runs along. With
## `shade`, each ring runs from a darker edge to a lighter one across the first axis
## (a ribbon with depth: the flame locks).
func tube(path: Array, radii: Array, tones: Array, sides := 6, ref := Vector3.RIGHT, shade := 0.0) -> void:
	var rings := []
	for i in path.size():
		var t: Vector3 = ((path[mini(i + 1, path.size() - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var u := t.cross(ref)
		if u.length_squared() < 0.0001:
			u = t.cross(Vector3.UP)
		u = u.normalized()
		var w := u.cross(t).normalized()
		var r: Vector2 = radii[mini(i, radii.size() - 1)]
		var tone: Color = tones[mini(i, tones.size() - 1)]
		if shade > 0.0:
			rings.append({"c": path[i], "u": w * maxf(r.y, 0.0006), "w": u * maxf(r.x, 0.0006),
				"top": tone.darkened(shade), "mid": tone, "low": tone.lightened(shade * 0.7)})
		else:
			rings.append({"c": path[i], "u": u * maxf(r.x, 0.0006), "w": w * maxf(r.y, 0.0006), "col": tone})
	loft(rings, sides)


## An ellipsoid: half axes ax, ay, az, `top` at +ay to `low` at -ay.
func blob(c: Vector3, ax: Vector3, ay: Vector3, az: Vector3, top: Color, low: Color, sides := 8, bands := 5) -> void:
	var rings := []
	for i in bands + 1:
		var phi := PI * float(i) / float(bands)
		var rr := maxf(sin(phi), 0.03)
		rings.append({"c": c + ay * cos(phi), "u": ax * rr, "w": az * rr, "col": top.lerp(low, float(i) / float(bands))})
	loft(rings, sides)


func commit() -> ArrayMesh:
	_face_out()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out

## A dome (a lens) lying on a surface: centre c, facing `n`, `up` its top; half sizes
## rx, ry; `bulge` out at the middle. Colour from `top` to `low` down its height, all one
## tone with both the same.
func dome(c: Vector3, n: Vector3, up: Vector3, rx: float, ry: float, bulge: float, top: Color, low: Color, sides := 16, bands := 3) -> void:
	n = n.normalized()
	var x := up.cross(n).normalized()
	var y := n.cross(x).normalized()
	var base := verts.size()
	verts.append(c + n * bulge)
	norms.append(n)
	cols.append(top.lerp(low, 0.5))
	for b in range(1, bands + 1):
		var r := float(b) / float(bands)
		for j in sides:
			var a := TAU * float(j) / float(sides)
			var out := x * cos(a) * rx * r + y * sin(a) * ry * r
			verts.append(c + out + n * bulge * (1.0 - r * r))
			norms.append((n + out.normalized() * r * clampf(bulge / maxf(minf(rx, ry), 0.001), 0.0, 1.0)).normalized())
			cols.append(top.lerp(low, 0.5 - 0.5 * sin(a) * r))
	for j in sides:
		idx.append_array([base, base + 1 + (j + 1) % sides, base + 1 + j])
	for b in bands - 1:
		for j in sides:
			var p := base + 1 + b * sides + j
			var q := base + 1 + b * sides + (j + 1) % sides
			idx.append_array([p, q, p + sides, q, q + sides, p + sides])


## A big, glossy, happy eye for glow(): a dark lash rim, an iris that brightens downward,
## the pupil, a large highlight above and a small one below. `side` (+1 / -1) is the eye's
## side of the face: both highlights sit toward the same light. `size` is its half height.
func eye(c: Vector3, n: Vector3, up: Vector3, size: float, iris: Color, iris_low: Color, lash := Color("1a1220"), wide := 0.8) -> void:
	n = n.normalized()
	var x := up.cross(n).normalized()
	var y := n.cross(x).normalized()
	var b := size * 0.3
	dome(c, n, y, size * wide * 1.1, size * 1.08, b, lash, lash)
	dome(c + n * size * 0.05 - y * size * 0.04, n, y, size * wide * 0.96, size * 0.96, b, iris.darkened(0.45), iris_low)
	dome(c + n * size * 0.1 + y * size * 0.06, n, y, size * wide * 0.5, size * 0.56, b * 0.95, lash, iris.darkened(0.35))
	dome(c + n * size * 0.2 + y * size * 0.42 + x * size * wide * 0.3, n, y, size * wide * 0.36, size * 0.34, b * 0.7, Color.WHITE, Color.WHITE, 12, 2)
	dome(c + n * size * 0.2 - y * size * 0.46 - x * size * wide * 0.3, n, y, size * wide * 0.17, size * 0.16, b * 0.6, Color.WHITE, Color.WHITE, 10, 2)


## The same eye shut (a blink): a happy arc of lash.
func eye_shut(c: Vector3, n: Vector3, up: Vector3, size: float, lash := Color("1a1220"), wide := 0.8) -> void:
	n = n.normalized()
	var x := up.cross(n).normalized()
	var y := n.cross(x).normalized()
	var path := []
	var radii := []
	for i in 9:
		var t := float(i) / 8.0 * 2.0 - 1.0
		path.append(c + n * size * (0.1 + 0.24 * (1.0 - t * t)) + x * t * size * wide + y * size * (0.18 - 0.42 * t * t))
		var r := size * 0.1 * sqrt(maxf(1.0 - t * t * 0.8, 0.1))
		radii.append(Vector2(r, r))
	tube(path, radii, [lash], 6, n)


## A soft tuft (fur, a lock of mane, a feather's vane): a tapering tube from `root` along
## `dir`, bending toward `fall`; `size` its half width and half thickness at the root.
func tuft(root: Vector3, dir: Vector3, fall: Vector3, length: float, size: Vector2, from: Color, to: Color, ref := Vector3.RIGHT, steps := 5, sides := 6) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in steps + 1:
		var h := float(i) / float(steps)
		path.append(root + dir * length * h + fall * length * h * h)
		radii.append(size * (sin(PI * (0.28 + 0.72 * h)) + 0.02))
		tones.append(from.lerp(to, h))
	tube(path, radii, tones, sides, ref)


## Turns every triangle to the side its normals point to: drawn from behind, the two-sided
## paint flips the normal and lights the skin from the wrong side.
func _face_out() -> void:
	for t in range(0, idx.size(), 3):
		var a := idx[t]
		var b := idx[t + 1]
		var c := idx[t + 2]
		# (Godot's front faces run clockwise.)
		if (verts[b] - verts[a]).cross(verts[c] - verts[a]).dot(norms[a] + norms[b] + norms[c]) > 0.0:
			idx[t + 1] = c
			idx[t + 2] = b


## Triangles written so far (the budget).
func tris() -> int:
	return idx.size() / 3


## A profile's row at `t` (its first column), smooth through its keys.
static func sample(keys: Array, t: float) -> Array:
	var last := keys.size() - 1
	var up := float(keys[last][0]) > float(keys[0][0])
	var i := 0
	while i < last - 1 and (float(keys[i + 1][0]) < t if up else float(keys[i + 1][0]) > t):
		i += 1
	var a: Array = keys[i]
	var b: Array = keys[i + 1]
	var pre: Array = keys[maxi(i - 1, 0)]
	var post: Array = keys[mini(i + 2, last)]
	var span := float(b[0]) - float(a[0])
	var k := clampf((t - float(a[0])) / span, 0.0, 1.0) if absf(span) > 0.00001 else 0.0
	var out := [t]
	for n in range(1, a.size()):
		var lo := minf(float(a[n]), float(b[n]))
		var hi := maxf(float(a[n]), float(b[n]))
		# Never past the two keys it lies between (no bulge beside a sharp step).
		out.append(clampf(cubic_interpolate(float(a[n]), float(b[n]), float(pre[n]), float(post[n]), k), lo - (hi - lo) * 0.08, hi + (hi - lo) * 0.08))
	return out
