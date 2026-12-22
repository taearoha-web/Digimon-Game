class_name UmbrellaCanopy
extends RefCounted
## Builds GearedUmbrella's canopy: every vertex has two places, furled (a) and open (b),
## which become the mesh and its blend shape "open". Layer 0 is the silk and everything
## that rides on it, layer 1 the parts drawn as light.

const ACROSS := GearedUmbrella.ACROSS
const ALONG := GearedUmbrella.ALONG
const ACROSS_TOP := 4
const ALONG_TOP := 4
const OPEN := &"open"
## The furled silk's half-width along the shaft: a slim bud, cinched near its hem.
const BUD := [[0.0, 0.03], [0.12, 0.062], [0.42, 0.118], [0.68, 0.1], [0.79, 0.066], [0.88, 0.095], [1.0, 0.165], [1.4, 0.2]]
const CINCH := 0.79

static var _glow_material: StandardMaterial3D

var _a: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
var _b: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
var _na: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
var _nb: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
var _col: Array[PackedColorArray] = [PackedColorArray(), PackedColorArray()]
var _uv: Array[PackedVector2Array] = [PackedVector2Array(), PackedVector2Array()]
var _idx: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array()]


func draw(s: Dictionary, p: Dictionary) -> void:
	var main := s.duplicate()
	main.apex = 1.22 if s.has("layers") else 1.36
	main.len = 0.86 if s.has("layers") else 0.98
	main.main = true
	_layer(main, p, 0.0)
	var k := 1
	for l: Array in s.get("layers", []):
		var top := s.duplicate()
		top.merge({"apex": l[0], "r": l[1], "drop": l[2], "len": l[3], "rim": l[4], "main": false, "up": float(s.get("up", 0.0)) * 0.7,
			"fringe": float(s.get("fringe", 0.0)) * 0.7}, true)
		_layer(top, p, 0.5 * float(k % 2))
		k += 1


# --- The silk's two shapes ---------------------------------------------------------------

## The edge's reach at a panel's [param f] (0 on a rib .. 1 in its middle).
static func _reach(s: Dictionary, f: float) -> float:
	var round := sin(f * PI * 0.5)
	return 1.0 + float(s.rim) * lerpf(round, f, float(s.get("sharp", 0.0)))


## The open silk at angle [param a], [param v] along the rib (0 crown .. 1 edge).
static func open_at(s: Dictionary, a: float, v: float, f: float) -> Vector3:
	var t := v * lerpf(1.0, _reach(s, f), smoothstep(0.35, 1.0, v))
	var r := t
	var h := t
	match String(s.prof):
		"dome":
			r = sin(minf(t * 1.22, 1.55)) / sin(1.22)
			h = (1.0 - cos(t * 1.22)) / (1.0 - cos(1.22))
		"bell":
			r = sin(minf(t * 1.42, 1.56)) / sin(1.42)
			h = pow(t, 2.5)
		"pagoda":
			h = 1.0 - pow(maxf(0.0, 1.0 - t), 1.9) - maxf(0.0, t - 1.0) * 0.3
		_:
			h = t * 0.8 + t * t * 0.2
	# The silk hangs in a shallow trough between its ribs.
	var sag := 0.05 * f * sin(PI * minf(v, 1.0)) + 0.015 * f * v
	var up := float(s.get("up", 0.0)) * pow(v, 4.0) * (1.0 - f * f)
	return Vector3(cos(a) * r * float(s.r), float(s.apex) - h * float(s.drop) - sag * float(s.r) + up * float(s.r), sin(a) * r * float(s.r))


static func bud(v: float) -> float:
	for i in BUD.size() - 1:
		if v <= float(BUD[i + 1][0]):
			return lerpf(BUD[i][1], BUD[i + 1][1], smoothstep(BUD[i][0], BUD[i + 1][0], v))
	return BUD[-1][1]


## The furled silk: wound once round the shaft in deep pleats, flaring at the hem.
static func furled_at(s: Dictionary, a: float, v: float, f: float) -> Vector3:
	var t := v * lerpf(1.0, _reach(s, f), smoothstep(0.35, 1.0, v))
	var wide := bud(t) * (0.55 + 0.6 * float(s.r)) * (1.0 if bool(s.main) else 0.95)
	var pleat := lerpf(1.0, 1.32 - 0.72 * f, smoothstep(0.02, 0.2, v))
	var turn := a + v * 1.5 + f * 0.12
	return Vector3(cos(turn) * wide * pleat, float(s.apex) - 0.01 - t * float(s.len), sin(turn) * wide * pleat)


func _layer(s: Dictionary, p: Dictionary, shift: float) -> void:
	var n := int(s.ribs)
	# The upper storeys are small and never seen from below: coarser, and ribless.
	var across := ACROSS if bool(s.main) else ACROSS_TOP
	var along := ALONG if bool(s.main) else ALONG_TOP
	var cols := n * across
	var step := TAU / float(n)
	var inner := 0.0 if bool(s.main) else 0.32
	var glow_band := s.has("band")
	var grid_a: Array = []
	var grid_b: Array = []
	var start := _a[0].size()
	for i in cols + 1:
		var q := float(i) / float(across)
		var a := (q + shift) * step
		var f := 1.0 - absf(fposmod(q, 1.0) * 2.0 - 1.0)
		var row_a: Array[Vector3] = []
		var row_b: Array[Vector3] = []
		for j in along + 1:
			var v := pow(float(j) / float(along), 0.85)
			row_a.append(furled_at(s, a, v, f))
			row_b.append(open_at(s, a, v, f))
			_a[0].append(row_a[j])
			_b[0].append(row_b[j])
			_na[0].append(Vector3.ZERO)
			_nb[0].append(Vector3.ZERO)
			# Pressed pleats: a breath of shade along each rib.
			var shade := 0.86 + 0.14 * smoothstep(0.0, 0.34, f)
			_col[0].append(Color(shade, shade, shade))
			var u := lerpf(inner, 1.0, v) * 0.485
			_uv[0].append(Vector2(0.5 + cos(a) * u, 0.5 + sin(a) * u))
		grid_a.append(row_a)
		grid_b.append(row_b)
	var h := along + 1
	for i in cols:
		for j in along:
			var k := start + i * h + j
			_face(0, k, k + h, k + 1)
			_face(0, k + 1, k + h, k + h + 1)
	# One smooth seam where the last column meets the first.
	for j in h:
		var first := start + j
		var last := start + cols * h + j
		var sum_a := _na[0][first] + _na[0][last]
		var sum_b := _nb[0][first] + _nb[0][last]
		_na[0][first] = sum_a
		_na[0][last] = sum_a
		_nb[0][first] = sum_b
		_nb[0][last] = sum_b
	_edge(s, p, grid_a, grid_b, glow_band)
	if bool(s.main):
		_ribs(s, p, n, step, shift)
	for k in n:
		_hang(s, p, (float(k) + shift) * step, k, 1.0 if bool(s.main) else 0.62)


## The trim along the edge (gold thread, or a thread of light), and the valance under it.
func _edge(s: Dictionary, p: Dictionary, grid_a: Array, grid_b: Array, lit: bool) -> void:
	var fringe := float(s.get("fringe", 0.0))
	var main := bool(s.main)
	for i in grid_a.size() - 1:
		var pts_a: Array[Vector3] = []
		var pts_b: Array[Vector3] = []
		for k in [i, i + 1]:
			for g: Array in [[grid_a, pts_a], [grid_b, pts_b]]:
				var row: Array = g[0][k]
				var rim: Vector3 = row[-1]
				var into: Vector3 = (row[-2] - rim).normalized()
				(g[1] as Array).append_array([rim - into * 0.008, rim + into * 0.034])
		for side in (2 if main else 1):
			# Both faces, a hair off the silk.
			var off := Vector3(0, 0.007 if side == 0 else -0.007, 0)
			_quad(1 if lit and side == 0 else 0, p.glow if lit and side == 0 else p.metal, pts_a, pts_b, off, side == 1)
		if fringe > 0.0:
			var drop := fringe * (1.0 if i % 2 == 0 else 0.62)
			var next := fringe * (0.62 if i % 2 == 0 else 1.0)
			for layer in (2 if main else 1):
				var top_y := 0.0 if layer == 0 else -0.42
				var color: Color = p.metal if layer == 0 else (p.hang as Color).lightened(0.12)
				var fa: Array[Vector3] = []
				var fb: Array[Vector3] = []
				for k in 2:
					var low := (drop if k == 0 else next) * (0.45 if layer == 0 else 1.0)
					fa.append_array([pts_a[k * 2] + Vector3(0, top_y * fringe * 0.7, 0), pts_a[k * 2] - Vector3(0, low * 0.7, 0)])
					fb.append_array([pts_b[k * 2] + Vector3(0, top_y * fringe, 0), pts_b[k * 2] - Vector3(0, low, 0)])
				_quad(0, color, fa, fb, Vector3.ZERO, false)


func _ribs(s: Dictionary, p: Dictionary, n: int, step: float, shift: float) -> void:
	var r := float(s.r)
	var apex := float(s.apex)
	var run_a := apex - float(s.len) * 0.62
	var run_b := apex - float(s.drop) * 0.9 - r * 0.12
	for k in n:
		var a := (float(k) + shift) * step
		var pa: Array[Vector3] = []
		var pb: Array[Vector3] = []
		for j in 5:
			var v := 0.04 + 0.99 * float(j) / 4.0
			pa.append(furled_at(s, a, v, 0.0) * Vector3(0.93, 1, 0.93))
			pb.append(open_at(s, a, v, 0.0) - Vector3(0, 0.014, 0))
		_tube(p.rib, pa, pb, 0.0125, 3)
		# The stretcher from the runner on the shaft to the middle of the rib.
		var out := Vector3(cos(a), 0, sin(a))
		_tube((p.rib as Color).darkened(0.18), [out * 0.035 + Vector3(0, run_a, 0), furled_at(s, a, 0.5, 0.0) * Vector3(0.7, 1, 0.7)],
			[out * 0.045 + Vector3(0, run_b, 0), open_at(s, a, 0.52, 0.0) - Vector3(0, 0.02, 0)], 0.009, 3)
	_part(0, MeshKit.cylinder(), p.metal, _at(Vector3(0, run_a, 0), Vector3(0.1, 0.07, 0.1)), _at(Vector3(0, run_b, 0), Vector3(0.12, 0.08, 0.12)))
	# The strap that keeps it furled slips off as it opens.
	var cinch := furled_at(s, 0.0, CINCH, 0.0)
	var w := Vector2(cinch.x, cinch.z).length() * 2.0 * 1.06
	_part(0, MeshKit.cylinder(), p.metal, _at(Vector3(0, cinch.y, 0), Vector3(w, 0.045, w)), _at(Vector3(0, run_b, 0), Vector3(0.05, 0.02, 0.05)))


## What hangs from, or grows out of, a rib's end.
func _hang(s: Dictionary, p: Dictionary, a: float, k: int, size: float) -> void:
	var ea := furled_at(s, a, 1.0, 0.0)
	var eb := open_at(s, a, 1.0, 0.0)
	var pb := open_at(s, a, 0.86, 0.0)
	var pa := furled_at(s, a, 0.86, 0.0)
	var along_b := (eb - pb).normalized()
	var along_a := (ea - pa).normalized()
	var c: Color = p.hang
	var ball := _bead(0.05)
	match String(s.get("hang", "")):
		"stud", "bead":
			_ball(0, c, ea, eb, 0.05 * size)
		"tassel":
			_ball(0, p.metal, ea - Vector3(0, 0.02, 0), eb - Vector3(0, 0.02, 0), 0.046 * size)
			_part(0, _cone(), c, _at(ea - Vector3(0, 0.1, 0) * size, Vector3(0.05, 0.13, 0.05) * size), _at(eb - Vector3(0, 0.12, 0) * size, Vector3(0.075, 0.18, 0.075) * size))
		"bell":
			_ball(0, p.metal, ea - Vector3(0, 0.01, 0), eb - Vector3(0, 0.02, 0), 0.034 * size)
			_part(0, _cone(), c, _at(ea - Vector3(0, 0.06, 0) * size, Vector3(0.06, 0.08, 0.06) * size), _at(eb - Vector3(0, 0.08, 0) * size, Vector3(0.09, 0.12, 0.09) * size))
			_ball(1, p.gem, ea - Vector3(0, 0.1, 0) * size, eb - Vector3(0, 0.15, 0) * size, 0.034 * size)
		"flame", "spike", "claw", "ray", "crystal":
			var kind := String(s.hang)
			var long: float = {"flame": 0.17, "spike": 0.16, "claw": 0.15, "ray": 0.2, "crystal": 0.18}[kind] * (0.72 if kind == "ray" and k % 2 == 1 else 1.0) * size
			var wide: float = {"flame": 0.07, "spike": 0.05, "claw": 0.05, "ray": 0.075, "crystal": 0.075}[kind] * size
			var layer := 0 if kind == "claw" else 1
			var dir_b := (along_b + Vector3(0, 0.45 if kind == "flame" else (-0.5 if kind == "claw" else 0.0), 0)).normalized()
			_part(layer, _cone(), c, _along(ea, along_a, Vector3(wide * 0.8, long * 0.7, wide * 0.8)), _along(eb, dir_b, Vector3(wide, long, wide)))
			if kind == "crystal":
				_part(layer, _cone(), c.darkened(0.15), _along(ea, -along_a, Vector3(wide * 0.8, long * 0.3, wide * 0.8)), _along(eb, -dir_b, Vector3(wide, long * 0.35, wide)))
		"drop":
			_ball(1, c, ea, eb, 0.05 * size)
			_part(1, _cone(), c, _along(ea, Vector3.UP, Vector3(0.04, 0.05, 0.04) * size), _along(eb, Vector3.UP, Vector3(0.045, 0.06, 0.045) * size))
		"rain":
			for j in 3:
				var y := 0.05 + 0.075 * float(j)
				_ball(1 if j != 1 else 0, c if j != 1 else p.metal, ea - Vector3(0, y * 0.6, 0) * size, eb - Vector3(0, y, 0) * size, (0.034 + 0.012 * float(j)) * size)
		"pearls":
			# A string of pearls swung from rib end to rib end, a jewel under each.
			var step := TAU / float(int(s.ribs))
			var beads := 5 if bool(s.main) else 3
			for j in beads:
				var t := float(j) / float(beads)
				var lap := a + step * t
				var low := 0.13 * sin(PI * t) + 0.03
				_ball(0, c, furled_at(s, lap, 1.0, 0.0) - Vector3(0, low * 0.6, 0) * size, eb.rotated(Vector3.UP, -step * t) * Vector3(0.99, 1, 0.99) - Vector3(0, low, 0) * size, (0.056 if j == 0 else 0.036) * size)
			_part(1, ball, p.gem, _at(ea - Vector3(0, 0.1, 0) * size, Vector3(0.04, 0.09, 0.04) * size), _at(eb - Vector3(0, 0.12, 0) * size, Vector3(0.06, 0.12, 0.06) * size))
		"flower":
			for j in 5:
				var t := TAU * float(j) / 5.0
				var petal := Vector3(cos(t), 0, sin(t))
				_part(0, ball, c, _at(ea + petal * 0.026 * size, Vector3(0.04, 0.02, 0.04) * size), _at(eb + petal * 0.045 * size, Vector3(0.07, 0.03, 0.07) * size))
			_ball(1, p.glow, ea, eb + Vector3(0, 0.012, 0), 0.044 * size)
		"cloud":
			for j in 3:
				var side := (float(j) - 1.0) * 0.12
				var turned := eb.rotated(Vector3.UP, side)
				_ball(0, c, ea + Vector3(0, 0.02 * float(j), 0), turned, (0.13 if j == 1 else 0.09) * size)


# --- Pieces with two places --------------------------------------------------------------

static func _at(pos: Vector3, size: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale(size), pos)


## A unit piece standing on [param foot] along [param dir].
static func _along(foot: Vector3, dir: Vector3, size: Vector3) -> Transform3D:
	var y := dir.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	return Transform3D(Basis(x, y, x.cross(y)) * Basis.from_scale(size), foot + y * size.y * 0.5)


func _ball(layer: int, color: Color, a: Vector3, b: Vector3, size: float) -> void:
	_part(layer, _bead(size), color, _at(a, Vector3.ONE * size * 0.85), _at(b, Vector3.ONE * size))


static var _shapes := {}

## Small parts, there by the dozen: as few sides as their size can do with.
static func _bead(size := 0.1) -> Mesh:
	var fine := size > 0.06
	if not _shapes.has(fine):
		var m := SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = 6 if fine else 4
		m.rings = 3 if fine else 1
		_shapes[fine] = m
	return _shapes[fine]


static func _cone() -> Mesh:
	if not _shapes.has("cone"):
		var m := CylinderMesh.new()
		m.top_radius = 0.0
		m.bottom_radius = 0.5
		m.height = 1.0
		m.radial_segments = 5
		m.rings = 0
		m.cap_top = false
		_shapes["cone"] = m
	return _shapes["cone"]


func _part(layer: int, mesh: Mesh, color: Color, xa: Transform3D, xb: Transform3D) -> void:
	var arrays := MeshArrays.of(mesh, 0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var start := _a[layer].size()
	var ba := xa.basis.inverse().transposed()
	var bb := xb.basis.inverse().transposed()
	for i in verts.size():
		_a[layer].append(xa * verts[i])
		_b[layer].append(xb * verts[i])
		_na[layer].append((ba * normals[i]).normalized())
		_nb[layer].append((bb * normals[i]).normalized())
		_col[layer].append(color)
		_uv[layer].append(GearedUmbrella.WHITE_UV)
	for i in arrays[Mesh.ARRAY_INDEX] as PackedInt32Array:
		_idx[layer].append(start + i)


func _tube(color: Color, pa: Array, pb: Array, radius: float, sides := 4) -> void:
	var start := _a[0].size()
	for i in pa.size():
		for pts: Array in [pa, pb]:
			var along: Vector3 = ((pts[mini(i + 1, pts.size() - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
			var x := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
			var y := x.cross(along)
			for k in sides:
				var t := TAU * float(k) / float(sides)
				var dir := x * cos(t) + y * sin(t)
				if pts == pa:
					_a[0].append((pts[i] as Vector3) + dir * radius)
					_na[0].append(dir)
				else:
					_b[0].append((pts[i] as Vector3) + dir * radius)
					_nb[0].append(dir)
		for k in sides:
			_col[0].append(color)
			_uv[0].append(GearedUmbrella.WHITE_UV)
	for i in pa.size() - 1:
		for k in sides:
			var k2 := (k + 1) % sides
			var q := start + i * sides
			for v in [q + k, q + k2, q + sides + k, q + k2, q + sides + k2, q + sides + k]:
				_idx[0].append(v)


## [a0, a1, b0, b1]: a strip's near and far pair of points.
func _quad(layer: int, color: Color, pa: Array[Vector3], pb: Array[Vector3], off: Vector3, flip: bool) -> void:
	var start := _a[layer].size()
	for i in 4:
		_a[layer].append(pa[i] + off * 0.6)
		_b[layer].append(pb[i] + off)
		_na[layer].append(Vector3.ZERO)
		_nb[layer].append(Vector3.ZERO)
		_col[layer].append(color)
		_uv[layer].append(GearedUmbrella.WHITE_UV)
	if flip:
		_face(layer, start, start + 1, start + 2)
		_face(layer, start + 1, start + 3, start + 2)
	else:
		_face(layer, start, start + 2, start + 1)
		_face(layer, start + 1, start + 2, start + 3)


## A triangle whose corners gather its normal in both shapes (clockwise is the front).
func _face(layer: int, i: int, j: int, k: int) -> void:
	for idx in [i, j, k]:
		_idx[layer].append(idx)
	var na := (_a[layer][k] - _a[layer][i]).cross(_a[layer][j] - _a[layer][i])
	var nb := (_b[layer][k] - _b[layer][i]).cross(_b[layer][j] - _b[layer][i])
	for idx in [i, j, k]:
		_na[layer][idx] += na
		_nb[layer][idx] += nb


# --- Mesh ---------------------------------------------------------------------------------

func commit(silk: Material, fixed: float) -> ArrayMesh:
	if _glow_material == null:
		_glow_material = StandardMaterial3D.new()
		_glow_material.vertex_color_use_as_albedo = true
		_glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		MaterialKeeper.keep(_glow_material)
	var mesh := ArrayMesh.new()
	if fixed < 0.0:
		mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
		mesh.add_blend_shape(OPEN)
	for layer in 2:
		if _idx[layer].is_empty():
			continue
		var na := PackedVector3Array()
		var nb := PackedVector3Array()
		for i in _na[layer].size():
			na.append(_na[layer][i].normalized() if _na[layer][i] != Vector3.ZERO else Vector3.UP)
			nb.append(_nb[layer][i].normalized() if _nb[layer][i] != Vector3.ZERO else Vector3.UP)
		var base := _a[layer]
		if fixed >= 0.0:
			base = PackedVector3Array()
			for i in _a[layer].size():
				base.append(_a[layer][i].lerp(_b[layer][i], fixed))
				na[i] = na[i].lerp(nb[i], fixed).normalized()
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = base
		arrays[Mesh.ARRAY_NORMAL] = na
		arrays[Mesh.ARRAY_COLOR] = _col[layer]
		arrays[Mesh.ARRAY_TEX_UV] = _uv[layer]
		arrays[Mesh.ARRAY_INDEX] = _idx[layer]
		var shapes: Array[Array] = []
		if fixed < 0.0:
			var wide := []
			wide.resize(Mesh.ARRAY_MAX)
			wide[Mesh.ARRAY_VERTEX] = _b[layer]
			wide[Mesh.ARRAY_NORMAL] = nb
			shapes.append(wide)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, shapes)
		mesh.surface_set_material(mesh.get_surface_count() - 1, silk if layer == 0 else _glow_material)
	return mesh
