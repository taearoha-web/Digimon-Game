class_name ParasolMeshes
extends RefCounted
## The umbrella caster's procedural pieces, built once and cached (get_mesh):
##   for PAPER (shaders/parasol_paper.gdshader; its "open" uniform folds them)
##     parasol       the painted umbrella, canopy radius 1: hub near the origin, tip at
##                   +0.62 Y, handle down to -1.3 Y        parasol_lite  the same for swarms
##     canopy        the paper alone, no handle (a canopy as wide as the sky)
##     chatr         the nine-tier crystal ฉัตร, widest tier radius 1, 2.75 high from its foot
##   for PETAL (shaders/parasol_petal.gdshader; "bloom" opens the flowers)
##     petal         one loose petal, 1 long     sakura  a light five-petal flower (swarms)
##     blossom       a fuller flower facing +Y   peony   the great blossom of four layers
##   for SILK (shaders/parasol_silk.gdshader)
##     curtain       a tube of cloth, radius 1, foot at 0, 1 high
##     spiral        a ribbon winding up round +Y, radius 1, 1 high, two turns
## and strip(): a ribbon along any path for SILK mode 0.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const PAPER := preload("res://shaders/parasol_paper.gdshader")
const PETAL := preload("res://shaders/parasol_petal.gdshader")
const SILK := preload("res://shaders/parasol_silk.gdshader")
const RIBS := 10
const APEX := 0.3
const GOLD := Color("ffd878")
const BAMBOO := Color("e2b06a")
const VERMILION := Color("f0485a")
static var _cache := {}


static func get_mesh(kind: String) -> Mesh:
	if not _cache.has(kind):
		match kind:
			"parasol": _cache[kind] = _parasol(4, 5, true)
			"parasol_lite": _cache[kind] = _parasol(2, 3, false)
			"canopy": _cache[kind] = _parasol(4, 6, false, false)
			"chatr": _cache[kind] = _chatr()
			"petal": _cache[kind] = _petal()
			"sakura": _cache[kind] = _flower([[5, 1.0, 0.86]], 2, 2)
			"blossom": _cache[kind] = _flower([[5, 1.0, 0.86], [5, 0.62, 0.55]], 3, 4)
			"peony": _cache[kind] = _flower([[8, 1.0, 0.72], [7, 0.84, 0.66], [6, 0.62, 0.56], [5, 0.42, 0.42]], 3, 5)
			"curtain": _cache[kind] = _curtain()
			"spiral": _cache[kind] = _spiral()
			_: return null
	return _cache[kind]


# --- the umbrella -----------------------------------------------------------
static func _canopy_point(r: float, turn: float) -> Vector3:
	var f := fposmod(turn * float(RIBS), 1.0) - 0.5
	var sag := cos(f * PI) * r * r
	var a := TAU * turn
	var rr := r * (1.0 - 0.075 * sag)
	return Vector3(sin(a) * rr, APEX - 0.42 * pow(r, 1.75) - 0.025 * sag, cos(a) * rr)


static func _parasol(per_panel: int, rings: int, full: bool, handle := true) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := RIBS * per_panel
	for i in rings:
		for j in sides:
			for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var r: float = float(i + c[0]) / float(rings)
				var t: float = float(j + c[1]) / float(sides)
				var p := _canopy_point(r, t)
				var dr := _canopy_point(minf(r + 0.02, 1.0), t) - _canopy_point(maxf(r - 0.02, 0.0), t)
				var dt := _canopy_point(maxf(r, 0.05), t + 0.004) - _canopy_point(maxf(r, 0.05), t - 0.004)
				st.set_color(Color.WHITE)
				st.set_normal(dt.cross(dr).normalized() * -1.0 if dt.cross(dr).y < 0.0 else dt.cross(dr).normalized())
				st.set_uv(Vector2(t, r))
				st.set_uv2(Vector2(1, 1))
				st.add_vertex(p)
	if not handle:
		return st.commit()
	var solid := func(path: Array, radii: Array, n: int, ca: Color, cb: Color, folds := 0.0) -> void:
		_tube(st, path, radii, n, ca, cb, folds)
	var side := 6 if full else 4
	# The shaft, its crook wrapped in red silk and the jewelled tip.
	solid.call([Vector3(0, APEX, 0), Vector3(0, -1.05, 0)], [0.028, 0.032], side, BAMBOO, BAMBOO)
	solid.call([Vector3(0, -0.98, 0), Vector3(0, -1.3, 0)], [0.052, 0.045], side, VERMILION, Color("a82440"))
	solid.call([Vector3(0, APEX - 0.02, 0), Vector3(0, APEX + 0.05, 0), Vector3(0, APEX + 0.1, 0)], [0.09, 0.06, 0.03], side, GOLD, GOLD)
	solid.call([Vector3(0, APEX + 0.09, 0), Vector3(0, APEX + 0.18, 0), Vector3(0, APEX + 0.32, 0)], [0.03, 0.062, 0.002], side, Color(0.62, 0.92, 1.0, 1.0), Color(1, 1, 1, 1))
	if not full:
		return st.commit()
	solid.call([Vector3(0, -1.28, 0), Vector3(0, -1.34, 0), Vector3(0, -1.4, 0)], [0.045, 0.07, 0.01], side, GOLD, GOLD)
	solid.call([Vector3(0, -0.2, 0), Vector3(0, -0.28, 0)], [0.06, 0.06], side, GOLD, GOLD)
	# Bamboo stretchers under the canopy and a silk tassel at every rib's end.
	for k in RIBS:
		var t := float(k) / float(RIBS)
		var out := _canopy_point(0.58, t)
		_strut(st, Vector3(0, -0.24, 0), out - Vector3(0, 0.015, 0), 0.016)
		var tip := _canopy_point(1.0, t)
		_tassel(st, tip)
	return st.commit()


static func _vert(st: SurfaceTool, p: Vector3, n: Vector3, c: Color, folds: float) -> void:
	st.set_color(c)
	st.set_normal(n)
	st.set_uv(Vector2(0.0, 0.0))
	st.set_uv2(Vector2(folds, 0))
	st.add_vertex(p)


## A round tube along a path; COLOR.a is how self-lit it is (GOLD and the jewel glow).
static func _tube(st: SurfaceTool, path: Array, radii: Array, sides: int, ca: Color, cb: Color, folds := 0.0) -> void:
	for i in path.size() - 1:
		var axis: Vector3 = (path[i + 1] - path[i]).normalized()
		var ref := Vector3.RIGHT if absf(axis.x) < 0.9 else Vector3.FORWARD
		var u := axis.cross(ref).normalized()
		var w := axis.cross(u).normalized()
		for j in sides:
			for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var a: float = TAU * float(j + c[1]) / float(sides)
				var n: Vector3 = u * cos(a) + w * sin(a)
				var col := ca.lerp(cb, float(i + c[0]) / float(path.size() - 1))
				col.a = 0.35
				_vert(st, path[i + c[0]] + n * float(radii[i + c[0]]), n, col, folds)


static func _strut(st: SurfaceTool, a: Vector3, b: Vector3, w: float) -> void:
	var side := Vector3.UP.cross(b - a).normalized() * w
	var n := side.cross(b - a).normalized()
	var ca := Color(BAMBOO, 0.3)
	for c in [[a - side, 0.0], [b - side, 1.0], [b + side, 1.0], [a - side, 0.0], [b + side, 1.0], [a + side, 0.0]]:
		_vert(st, c[0], n, ca, c[1])


static func _tassel(st: SurfaceTool, at: Vector3) -> void:
	var red := Color(VERMILION, 0.35)
	var gold := Color(GOLD, 0.6)
	for pair in [[at, at + Vector3(0, -0.07, 0), 0.03, gold], [at + Vector3(0, -0.2, 0), at + Vector3(0, -0.06, 0), 0.034, red]]:
		for j in 4:
			var a0 := TAU * float(j) / 4.0
			var a1 := TAU * float(j + 1) / 4.0
			var o0 := Vector3(sin(a0), 0, cos(a0))
			var o1 := Vector3(sin(a1), 0, cos(a1))
			_vert(st, pair[1], o0, pair[3], 1.0)
			_vert(st, pair[0] + o0 * float(pair[2]), o0, pair[3], 1.0)
			_vert(st, pair[0] + o1 * float(pair[2]), o1, pair[3], 1.0)


## ฉัตรเก้าชั้น: nine crystal tiers on a golden staff, each a low cone with a hanging hem.
static func _chatr() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 24
	for tier in 9:
		var f := float(tier) / 8.0
		var r := lerpf(1.0, 0.2, pow(f, 0.85))
		var y := 0.25 + 1.95 * f
		var rows := [[0.12 * r, y + 0.16, 0.0], [r, y, 0.7], [r * 1.02, y - 0.15 + 0.07 * f, 1.0]]
		for i in 2:
			for j in sides:
				for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
					var row: Array = rows[i + c[0]]
					var a: float = TAU * float(j + c[1]) / float(sides)
					var out := Vector3(sin(a), 0, cos(a))
					st.set_color(Color.WHITE)
					st.set_normal((out + Vector3.UP * (1.6 if i == 0 else 0.0)).normalized())
					st.set_uv(Vector2(float(j + c[1]) / float(sides), row[2]))
					st.set_uv2(Vector2(0, 2 + tier))
					st.add_vertex(out * float(row[0]) + Vector3.UP * float(row[1]))
	_tube(st, [Vector3(0, 0, 0), Vector3(0, 2.35, 0)], [0.03, 0.02], 6, GOLD, GOLD)
	_tube(st, [Vector3(0, 2.3, 0), Vector3(0, 2.42, 0), Vector3(0, 2.75, 0)], [0.03, 0.07, 0.002], 6, GOLD, Color("fffbe0"))
	return st.commit()


# --- petals -----------------------------------------------------------------
## One petal lying along +Z from its foot at the origin, cupped upwards.
static func _petal_grid(st: SurfaceTool, length: float, width: float, across: int, along: int, tag: Vector2, z0 := 0.0, centred := false) -> void:
	var at := func(u: float, t: float) -> Vector3:
		var w := width * 0.5 * pow(sin(clampf(lerpf(0.08, 0.94, t), 0.0, 1.0) * PI), 0.75) * (0.72 + 0.45 * t)
		var x := (u * 2.0 - 1.0) * w
		var notch := 0.1 * length * t * t * t * t * (1.0 - absf(u * 2.0 - 1.0))
		var y := 0.35 * x * x / maxf(width, 0.01) + 0.13 * length * t * t
		return Vector3(x, y, z0 + t * length - notch - (length * 0.5 if centred else 0.0))
	for i in along:
		for j in across:
			for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var t: float = float(i + c[0]) / float(along)
				var u: float = float(j + c[1]) / float(across)
				var dx: Vector3 = at.call(minf(u + 0.1, 1.0), t) - at.call(maxf(u - 0.1, 0.0), t)
				var dz: Vector3 = at.call(u, minf(t + 0.1, 1.0)) - at.call(u, maxf(t - 0.1, 0.0))
				var n := dz.cross(dx).normalized()
				st.set_color(Color.WHITE)
				st.set_normal(n if n.length_squared() > 0.5 else Vector3.UP)
				st.set_uv(Vector2(u, t))
				st.set_uv2(tag)
				st.add_vertex(at.call(u, t))


static func _petal() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_petal_grid(st, 1.0, 0.78, 2, 3, Vector2.ZERO, 0.0, true)
	return st.commit()


## [param layers]: [petals, length, width] from the outside in; a golden heart on top.
static func _flower(layers: Array, across: int, along: int) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l in layers.size():
		var spec: Array = layers[l]
		for k in int(spec[0]):
			_petal_grid(st, float(spec[1]), float(spec[2]), across, along, Vector2(TAU * (float(k) + 0.5 * float(l % 2)) / float(spec[0]), l + 1))
	var hr := 0.17 if layers.size() < 3 else 0.13
	var hy := 0.05 + 0.03 * float(layers.size())
	var n := 6 if along < 3 else 8
	for j in n:
		var a0 := TAU * float(j) / float(n)
		var a1 := TAU * float(j + 1) / float(n)
		var p0 := Vector3(sin(a0) * hr, hy, cos(a0) * hr)
		var p1 := Vector3(sin(a1) * hr, hy, cos(a1) * hr)
		var top := Vector3(0, hy + hr * 0.55, 0)
		for v in [[top, Vector3.UP], [p0, p0 + Vector3.UP * 0.1], [p1, p1 + Vector3.UP * 0.1], [p0, p0], [Vector3(0, hy - hr, 0), Vector3.DOWN], [p1, p1]]:
			st.set_color(Color.WHITE)
			st.set_normal((v[1] as Vector3).normalized())
			st.set_uv(Vector2(0.5, 0.5))
			st.set_uv2(Vector2(0, -1))
			st.add_vertex(v[0])
	return st.commit()


# --- cloth and ribbons --------------------------------------------------------
static func _curtain() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 40
	for i in 4:
		for j in sides:
			for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var y: float = 1.0 - float(i + c[0]) / 4.0
				var t: float = float(j + c[1]) / float(sides)
				var out := Vector3(sin(TAU * t), 0, cos(TAU * t))
				st.set_normal(out)
				st.set_uv(Vector2(t, 1.0 - y))
				st.add_vertex(out * lerpf(1.06, 0.9, y) + Vector3.UP * y)
	return st.commit()


static func _spiral() -> Mesh:
	var points := []
	for i in 73:
		var t := float(i) / 72.0
		var a := TAU * 2.0 * t
		points.append(Vector3(sin(a), t * 0.86, cos(a)))
	return strip(points, 0.14, Vector3.UP)


## A ribbon of [param width] along [param points] (UV.y 1 at its start): lying across
## [param up] it reads from the high field camera; with [param view] (towards the eye) it
## turns its face to the viewer wherever it runs.
static func strip(points: Array, width: float, up := Vector3.ZERO, view := Vector3.ZERO) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	add_strip(st, points, width, up, Color.WHITE, view)
	return st.commit()


## One strip painted [param color] into [param st] (many ribbons, one mesh).
static func add_strip(st: SurfaceTool, points: Array, width: float, up := Vector3.ZERO, color := Color.WHITE, view := Vector3.ZERO) -> void:
	var n := points.size()
	var rows := []
	for i in n:
		var p: Vector3 = points[i]
		var d: Vector3 = (points[mini(i + 1, n - 1)] - points[maxi(i - 1, 0)])
		d = d.normalized() if d.length_squared() > 0.000001 else Vector3.FORWARD
		var side := up if up != Vector3.ZERO else d.cross(view if view != Vector3.ZERO else Vector3.UP)
		side = side.normalized() if side.length_squared() > 0.0001 else Vector3.RIGHT
		rows.append([p - side * width * 0.5, p + side * width * 0.5, d.cross(side).normalized(), 1.0 - float(i) / float(maxi(n - 1, 1))])
	for i in n - 1:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		for v in [[a, 0], [b, 0], [b, 1], [a, 0], [b, 1], [a, 1]]:
			st.set_color(color)
			st.set_normal(v[0][2])
			st.set_uv(Vector2(float(v[1]), v[0][3]))
			st.add_vertex(v[0][v[1]])
