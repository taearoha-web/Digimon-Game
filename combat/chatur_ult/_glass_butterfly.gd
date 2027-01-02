extends RefCounted
## The glass butterfly of ผีเสื้อแก้วพันตัว (chatur_mekhala.gd), blown here in code once and kept.
## A kit, never a skill's own script (its name starts with "_").
##
## A real butterfly's plan: two fore wings swept to a point, two hind wings with a tail, a
## body with feelers. Each wing is leaded glass: panes between veins (a cell by the root,
## long panes fanning out of it, a dark border with a light in every scallop). The body lies
## along +Y (the head up), the wings spread along X, its back is +Z.
##
##   wings()      the pair of immense wings (no body), half a span = 1
##   butterfly()  one whole butterfly, half a span = 1: the few one sees from near
##   mote()       the same in a handful of triangles: the rest of the thousand
##   razors()     the flower of glass blades each foe's butterflies break into, 1 high
##   band()       the strip of light the river of them trails
##
## Every pane is a fan round its middle. What the shaders read (shaders/chatur_glass*.gdshader):
##   COLOR.rgb the glass, COLOR.a 0 the body .. 1 glass
##   UV.x      how far from the pane's lead (0 on it), UV.y 0 root .. 1 margin
##   UV2       x which wing (-1 / 1 the fore ones, -2 / 2 the hind ones, 0 the body), y its dice
##   CUSTOM0   the pane's middle, and its half width

const TEAL := Color("10d2bc")
const SAPPHIRE := Color("1a56e0")
const VIOLET := Color("8a34ee")
const ROSE := Color("f03a8c")
const NIGHT := Color("2430a4")
const ICE := Color("a6f4ff")
const PETAL := Color("ff9ac8")
const BAND_STEPS := 72

## The outlines: how a wing's edges run. u goes from the leading edge (0) round the margin to
## the trailing edge (1), v from the root (0) to the margin (1).
const FORE_LEAD := [Vector2(0.03, 0.05), Vector2(0.2, 0.33), Vector2(0.46, 0.6), Vector2(0.74, 0.76), Vector2(1.0, 0.8)]
const FORE_TRAIL := [Vector2(0.03, 0.01), Vector2(0.2, -0.015), Vector2(0.4, -0.005), Vector2(0.58, 0.01), Vector2(0.75, 0.0)]
const FORE_EDGE := [Vector2(1.0, 0.8), Vector2(0.965, 0.6), Vector2(0.9, 0.41), Vector2(0.84, 0.2), Vector2(0.75, 0.0)]
const HIND_LEAD := [Vector2(0.03, 0.0), Vector2(0.2, 0.0), Vector2(0.4, -0.01), Vector2(0.58, -0.02), Vector2(0.73, -0.07)]
const HIND_TRAIL := [Vector2(0.025, -0.03), Vector2(0.05, -0.16), Vector2(0.075, -0.29), Vector2(0.1, -0.41), Vector2(0.15, -0.53)]
const HIND_EDGE := [Vector2(0.73, -0.07), Vector2(0.8, -0.24), Vector2(0.71, -0.44), Vector2(0.55, -0.6), Vector2(0.5, -0.94), Vector2(0.4, -0.64), Vector2(0.27, -0.62), Vector2(0.15, -0.53)]

static var _meshes := {}


static func warm(slicer: SceneTree = null) -> void:
	wings()
	await FrameSlicer.pace(slicer)
	butterfly()
	await FrameSlicer.pace(slicer)
	mote()
	await FrameSlicer.pace(slicer)
	razors()
	await FrameSlicer.pace(slicer)
	band()
	await FrameSlicer.pace(slicer)


static func wings() -> ArrayMesh:
	if not _meshes.has("wings"):
		var g := Glazier.new()
		for side: float in [-1.0, 1.0]:
			_fore(g, side, true)
			_hind(g, side, true)
		_meshes["wings"] = g.mesh()
	return _meshes["wings"]


static func butterfly() -> ArrayMesh:
	if not _meshes.has("butterfly"):
		var g := Glazier.new()
		for side: float in [-1.0, 1.0]:
			_hind(g, side, false)
			_fore(g, side, false)
		_body(g, true)
		_meshes["butterfly"] = g.mesh()
	return _meshes["butterfly"]


static func mote() -> ArrayMesh:
	if not _meshes.has("mote"):
		var g := Glazier.new()
		for side: float in [-1.0, 1.0]:
			g.side = side * 2.0
			g.bend = 0.0
			g.pane([Vector2(0.03, 0.0), Vector2(0.4, 0.0), Vector2(0.73, -0.07), Vector2(0.78, -0.3), Vector2(0.56, -0.58)], SAPPHIRE.lerp(TEAL, 0.5), 0.1, 1.0)
			g.pane([Vector2(0.03, 0.0), Vector2(0.56, -0.58), Vector2(0.5, -0.94), Vector2(0.38, -0.64), Vector2(0.15, -0.53)], VIOLET, 0.1, 1.0)
			g.side = side
			g.pane([Vector2(0.03, 0.04), Vector2(0.2, 0.33), Vector2(0.5, 0.62), Vector2(0.8, 0.2), Vector2(0.75, 0.0)], SAPPHIRE, 0.0, 0.7)
			g.pane([Vector2(0.5, 0.62), Vector2(0.74, 0.76), Vector2(1.0, 0.8), Vector2(0.92, 0.45), Vector2(0.8, 0.2)], ROSE.lerp(VIOLET, 0.35), 0.7, 1.0)
		_body(g, false)
		_meshes["mote"] = g.mesh()
	return _meshes["mote"]


# ---------------------------------------------------------------------------
# The wings
# ---------------------------------------------------------------------------

## A point of a wing: the net of its three edges, pinched together at the root.
static func _at(lead: Array, trail: Array, edge: Array, u: float, v: float, scallops := 0.0) -> Vector2:
	var margin := _curve(edge, u)
	var a := _curve(lead, v)
	var b := _curve(trail, v)
	var flat: Vector2 = (edge[0] as Vector2).lerp(edge[edge.size() - 1], u)
	var bulge := (margin - flat) * v * v
	if scallops > 0.0:
		var out := (_curve(edge, minf(u + 0.02, 1.0)) - _curve(edge, maxf(u - 0.02, 0.0))).normalized()
		bulge += Vector2(-out.y, out.x) * -0.022 * absf(sin(u * PI * scallops)) * smoothstep(0.8, 1.0, v)
	return a.lerp(b, u) + bulge


static func _curve(points: Array, t: float) -> Vector2:
	var last := points.size() - 1
	var p := clampf(t, 0.0, 1.0) * last
	var k := mini(int(p), last - 1)
	var f := p - k
	var p0: Vector2 = points[maxi(k - 1, 0)]
	var p1: Vector2 = points[k]
	var p2: Vector2 = points[k + 1]
	var p3: Vector2 = points[mini(k + 2, last)]
	return 0.5 * ((2.0 * p1) + (p2 - p0) * f + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * f * f + (3.0 * p1 - p0 - 3.0 * p2 + p3) * f * f * f)


## A pane between two veins (u0..u1) and two rings (Callables of u, so that the panes on
## either side of a ring share its line); [param steps]: how finely it is cut across, along.
static func _cell(g: Glazier, net: Callable, u0: float, u1: float, inner: Callable, outer: Callable, c: Color, steps: Vector2i) -> void:
	var poly := []
	var v0 := 1.0
	var v1 := 0.0
	for i in steps.x:
		var u := lerpf(u0, u1, float(i) / steps.x)
		poly.append(net.call(u, inner.call(u)))
	for i in steps.y:
		poly.append(net.call(u1, lerpf(inner.call(u1), outer.call(u1), float(i) / steps.y)))
	for i in steps.x:
		var u := lerpf(u1, u0, float(i) / steps.x)
		poly.append(net.call(u, outer.call(u)))
	for i in steps.y:
		poly.append(net.call(u0, lerpf(outer.call(u0), inner.call(u0), float(i) / steps.y)))
	v0 = inner.call((u0 + u1) * 0.5)
	v1 = outer.call((u0 + u1) * 0.5)
	g.pane(poly, c, v0, v1)


## A ring across the wing at [param v], pointed outwards by [param lancet] between the veins.
static func _ring(fan: Array, v: Callable, lancet: float) -> Callable:
	return func(u: float) -> float:
		var i := 0
		while i < fan.size() - 2 and u > float(fan[i + 1]):
			i += 1
		return float(v.call(u)) + lancet * sin(clampf((u - float(fan[i])) / (float(fan[i + 1]) - float(fan[i])), 0.0, 1.0) * PI)


static func _flat(v: float) -> Callable:
	return func(_u: float) -> float: return v


static func _fore(g: Glazier, side: float, fine: bool) -> void:
	g.side = side
	g.bend = 0.12
	var veins := 7 if fine else 4
	var net := func(u: float, v: float) -> Vector2: return _at(FORE_LEAD, FORE_TRAIL, FORE_EDGE, u, v, float(veins))
	var fan: Array = [0.0, 0.13, 0.27, 0.41, 0.55, 0.7, 0.85, 1.0] if fine else [0.0, 0.22, 0.48, 0.74, 1.0]
	var foot := _flat(0.06)
	var margin := _flat(1.0)
	if not fine:
		var cell := _flat(0.5)
		var border := _flat(0.84)
		_cell(g, net, 0.0, 0.48, foot, cell, TEAL.lerp(SAPPHIRE, 0.25), Vector2i(1, 2))
		_cell(g, net, 0.48, 1.0, foot, cell, SAPPHIRE, Vector2i(1, 2))
		for i in veins:
			var c: Color = [ROSE, VIOLET.lerp(ROSE, 0.3), VIOLET, SAPPHIRE.lerp(VIOLET, 0.4)][i]
			_cell(g, net, fan[i], fan[i + 1], cell, border, c, Vector2i(1, 1))
			_cell(g, net, fan[i], fan[i + 1], border, margin, [NIGHT, ICE, NIGHT, ICE][i], Vector2i(1, 1))
		return
	# The cell by the root ends in a slant: long under the leading edge, short behind.
	var strip := _flat(0.72)
	var cell := _ring(fan, func(u: float) -> float: return lerpf(0.56, 0.4, smoothstep(0.1, 0.8, u)), 0.035)
	var half := _ring(fan, func(u: float) -> float: return lerpf(0.72, 0.65, u), 0.03)
	var border := _ring(fan, func(_u: float) -> float: return 0.86, 0.018)
	var lights := _ring(fan, func(_u: float) -> float: return 0.945, -0.022)
	var first := float(fan[1])
	_cell(g, net, 0.0, first, foot, _flat(0.4), SAPPHIRE.darkened(0.2), Vector2i(1, 5))
	_cell(g, net, 0.0, first, _flat(0.4), strip, VIOLET.darkened(0.12), Vector2i(1, 4))
	_cell(g, net, first, 0.41, foot, cell, TEAL, Vector2i(6, 5))
	_cell(g, net, 0.41, 0.7, foot, cell, TEAL.lerp(SAPPHIRE, 0.3), Vector2i(6, 4))
	_cell(g, net, 0.7, 1.0, foot, cell, TEAL.lerp(SAPPHIRE, 0.65), Vector2i(6, 4))
	for i in veins:
		var u0: float = fan[i]
		var u1: float = fan[i + 1]
		var f := float(i) / float(veins - 1)
		var c := ROSE.lerp(VIOLET, smoothstep(0.25, 0.9, f))
		if i == 0:
			_cell(g, net, u0, u1, strip, border, ROSE, Vector2i(4, 2))
		else:
			_cell(g, net, u0, u1, cell, half, SAPPHIRE.lerp(VIOLET, 0.25 * float(i % 2)), Vector2i(4, 2))
			_cell(g, net, u0, u1, half, border, c, Vector2i(4, 2))
		# The border: night glass, a light in every scallop.
		_cell(g, net, u0, u1, border, lights, NIGHT, Vector2i(4, 1))
		_cell(g, net, u0, u1, lights, margin, ICE if i % 2 == 0 else PETAL, Vector2i(5, 1))


static func _hind(g: Glazier, side: float, fine: bool) -> void:
	g.side = side * 2.0
	g.bend = 0.05
	var net := func(u: float, v: float) -> Vector2: return _at(HIND_LEAD, HIND_TRAIL, HIND_EDGE, u, v)
	# The tail (its tip at u 0.571) keeps panes of its own.
	var fan: Array = [0.0, 0.16, 0.32, 0.47, 0.67, 0.8, 0.9, 1.0] if fine else [0.0, 0.24, 0.47, 0.67, 1.0]
	var foot := _flat(0.07)
	var margin := _flat(1.0)
	if not fine:
		var cell := _flat(0.5)
		var border := _flat(0.82)
		_cell(g, net, 0.0, 0.47, foot, cell, TEAL, Vector2i(1, 2))
		_cell(g, net, 0.47, 1.0, foot, cell, TEAL.lerp(SAPPHIRE, 0.5), Vector2i(1, 2))
		for i in 4:
			_cell(g, net, fan[i], fan[i + 1], cell, border, [SAPPHIRE, SAPPHIRE.lerp(VIOLET, 0.6), VIOLET, VIOLET.lerp(ROSE, 0.6)][i], Vector2i(1, 1))
			_cell(g, net, fan[i], fan[i + 1], border, margin, [NIGHT, PETAL, ROSE, NIGHT][i], Vector2i(4 if i == 2 else 1, 1))
		return
	var cell := _ring(fan, func(u: float) -> float: return 0.48 + 0.05 * absf(u - 0.5), 0.035)
	var border := _ring(fan, func(_u: float) -> float: return 0.8, 0.02)
	var lights := _ring(fan, func(_u: float) -> float: return 0.9, -0.02)
	_cell(g, net, 0.0, 0.32, foot, cell, TEAL.lerp(SAPPHIRE, 0.45), Vector2i(4, 4))
	_cell(g, net, 0.32, 0.67, foot, cell, TEAL, Vector2i(4, 4))
	_cell(g, net, 0.67, 1.0, foot, cell, TEAL.lerp(SAPPHIRE, 0.6), Vector2i(6, 4))
	for i in 7:
		var u0: float = fan[i]
		var u1: float = fan[i + 1]
		var f := float(i) / 6.0
		var c := SAPPHIRE.lerp(VIOLET, minf(f * 2.6, 1.0)) if f < 0.4 else VIOLET.lerp(ROSE, minf((f - 0.4) * 2.4, 1.0))
		var tail := i == 3
		_cell(g, net, u0, u1, cell, border, c, Vector2i(4, 2))
		_cell(g, net, u0, u1, border, lights, NIGHT if not tail else VIOLET.darkened(0.3), Vector2i(4 if not tail else 8, 1))
		_cell(g, net, u0, u1, lights, margin, (PETAL if i % 2 == 0 else ICE) if not tail else ROSE, Vector2i(5 if not tail else 10, 1))


## Head, thorax, a tapering belly in rings, two feelers.
static func _body(g: Glazier, fine: bool) -> void:
	g.side = 0.0
	if not fine:
		g.lathe([[0.2, 0.0], [0.1, 0.05], [-0.1, 0.045], [-0.42, 0.0]], 4)
		return
	g.lathe([[0.27, 0.0], [0.24, 0.045], [0.19, 0.05], [0.15, 0.03], [0.1, 0.068], [0.0, 0.074], [-0.08, 0.045], [-0.16, 0.056], [-0.26, 0.05], [-0.36, 0.036], [-0.46, 0.0]], 7)
	for side: float in [-1.0, 1.0]:
		var path := []
		for i in 6:
			var f := i / 5.0
			path.append(Vector3(side * (0.02 + 0.2 * f * f + 0.04 * f), 0.24 + 0.34 * f - 0.06 * f * f, 0.03 + 0.05 * sin(f * PI)))
		g.feeler(path, 0.009, 0.022)


# ---------------------------------------------------------------------------
# The shatter
# ---------------------------------------------------------------------------

## A burst of long glass blades round a middle: a low crown of them, a steep one, a few
## straight up. Each is a four-sided splinter, in the wings' colours. CUSTOM0: the way it
## flies, and its dice.
static func razors() -> ArrayMesh:
	if _meshes.has("razors"):
		return _meshes["razors"]
	var g := Glazier.new()
	g.dice.seed = 41
	var hues := [SAPPHIRE.lightened(0.16), TEAL, VIOLET.lightened(0.08), ROSE, ICE, VIOLET.lightened(0.2), SAPPHIRE.lightened(0.3), PETAL]
	for row: Array in [[9, 0.1, 1.05, 0.105], [8, 0.5, 0.95, 0.12], [5, 1.0, 1.1, 0.1]]:
		var n := int(row[0])
		for i in n:
			var a := TAU * (float(i) + g.dice.randf_range(-0.22, 0.22)) / n + float(row[1]) * 3.0
			var up := float(row[1]) + g.dice.randf_range(-0.09, 0.12)
			var dir := Vector3(cos(a) * cos(up), sin(up), sin(a) * cos(up))
			g.splinter(dir, float(row[2]) * g.dice.randf_range(0.68, 1.12), float(row[3]) * g.dice.randf_range(0.8, 1.25), hues[(i * 3 + int(row[0])) % hues.size()])
	_meshes["razors"] = g.mesh()
	return _meshes["razors"]


## The river's band: a strip the shader lays along the way. UV.x -1..1 across, UV.y 0 at the
## head .. 1 at the tail.
static func band() -> ArrayMesh:
	if _meshes.has("band"):
		return _meshes["band"]
	var g := Glazier.new()
	for i in BAND_STEPS + 1:
		for x: float in [-1.0, 1.0]:
			g._pt(Vector3(x, 0, -float(i) / BAND_STEPS), Vector3.UP, Color.WHITE, Vector2(x, float(i) / BAND_STEPS), 0.0, Vector3.ZERO, 1.0)
		if i > 0:
			var b := i * 2
			g.idx.append_array([b - 2, b - 1, b + 1, b - 2, b + 1, b])
	_meshes["band"] = g.mesh()
	return _meshes["band"]


## Where [param count] butterflies sit in the wings before they are let go, those by the
## margin first (the wings shed from there): places in wings()'s own space.
static func perches(count: int, dice: RandomNumberGenerator) -> PackedVector3Array:
	var mids: PackedFloat32Array = wings().surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
	var spots := []
	for i in count:
		var k := dice.randi_range(0, mids.size() / 4 - 1) * 4
		var at := Vector3(mids[k], mids[k + 1], mids[k + 2]) + Vector3(dice.randf_range(-0.05, 0.05), dice.randf_range(-0.05, 0.05), 0.0)
		spots.append([-at.length() + dice.randf_range(-0.12, 0.12), at])
	spots.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var out := PackedVector3Array()
	for s: Array in spots:
		out.append(s[1])
	return out


## The glazier: gathers the panes.
class Glazier:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var mid := PackedFloat32Array()
	var idx := PackedInt32Array()
	var dice := RandomNumberGenerator.new()
	## The wing being glazed (UV2.x), and how much it is bowed.
	var side := 1.0
	var bend := 0.0

	func _init() -> void:
		dice.seed = 7

	func _pt(at: Vector3, nor: Vector3, tint: Color, tex: Vector2, seed: float, centre: Vector3, half: float) -> int:
		v.append(at)
		n.append(nor)
		var paint := tint.srgb_to_linear()
		c.append(Color(paint.r, paint.g, paint.b, tint.a))
		uv.append(tex)
		uv2.append(Vector2(side, seed))
		mid.append_array([centre.x, centre.y, centre.z, half])
		return v.size() - 1

	## The bow of the wing: it rises off the body and dips again to the margin.
	func _lift(p: Vector2) -> Vector3:
		return Vector3(p.x * signf(side), p.y, bend * sin(clampf(p.length() / 1.2, 0.0, 1.0) * PI * 0.8))

	func pane(poly: Array, tint: Color, v0: float, v1: float) -> void:
		var centre := Vector2.ZERO
		for p: Vector2 in poly:
			centre += p
		centre /= float(poly.size())
		var seed := dice.randf()
		var tone := tint.lightened(dice.randf_range(0.0, 0.1)) if dice.randf() < 0.5 else tint.darkened(dice.randf_range(0.0, 0.1))
		tone.a = 1.0
		# Every pane is set a little askew, so each catches the sun by itself.
		var askew := Vector3(dice.randf_range(-0.26, 0.26), dice.randf_range(-0.26, 0.26), 1.0).normalized()
		var at := _lift(centre)
		var spans := PackedFloat32Array()
		var area := 0.0
		var round := 0.0
		for i in poly.size():
			var a: Vector2 = poly[i]
			var b: Vector2 = poly[(i + 1) % poly.size()]
			spans.append(absf((b - a).cross(centre - a)) / maxf(a.distance_to(b), 0.0001))
			area += a.cross(b) * 0.5
			round += a.distance_to(b)
		var near := 2.0 * absf(area) / maxf(round, 0.0001)
		for i in poly.size():
			var a: Vector2 = poly[i]
			var b: Vector2 = poly[(i + 1) % poly.size()]
			if a.distance_to(b) < 0.0005:
				continue
			var x := _pt(_lift(a), askew, tone, Vector2(0.0, _out(a, v0, v1, centre)), seed, at, near)
			var y := _pt(_lift(b), askew, tone, Vector2(0.0, _out(b, v0, v1, centre)), seed, at, near)
			var z := _pt(at, askew, tone, Vector2(spans[i], (v0 + v1) * 0.5), seed, at, near)
			idx.append_array([x, y, z])

	func _out(p: Vector2, v0: float, v1: float, centre: Vector2) -> float:
		return lerpf(v0, v1, 0.0 if p.length() < centre.length() else 1.0)

	## A round body along Y: rows of [y, radius].
	func lathe(rows: Array, sides: int) -> void:
		var base := v.size()
		for i in rows.size():
			var tint := Color(0.32, 0.28, 0.72, 0.0) if i % 2 == 0 else Color(0.95, 0.68, 0.26, 0.0)
			for j in sides + 1:
				var a := TAU * j / sides
				var out := Vector3(cos(a), 0.0, sin(a))
				_pt(out * float(rows[i][1]) + Vector3(0, float(rows[i][0]), 0.02), out, tint, Vector2(1.0, 0.0), 0.5, Vector3(0, float(rows[i][0]), 0), 0.05)
		for i in rows.size() - 1:
			for j in sides:
				var a := base + i * (sides + 1) + j
				var b := a + sides + 1
				idx.append_array([a, a + 1, b + 1, a, b + 1, b])

	func feeler(path: Array, thin: float, club: float) -> void:
		var tint := Color(0.75, 0.5, 0.18, 0.0)
		for i in path.size() - 1:
			var a: Vector3 = path[i]
			var b: Vector3 = path[i + 1]
			var across := (b - a).cross(Vector3.BACK).normalized()
			var wa := lerpf(thin, club, float(i == path.size() - 2) * 0.6)
			var wb := club if i == path.size() - 2 else thin
			var q := [a - across * wa, a + across * wa, b + across * wb, b - across * wb]
			var base := v.size()
			for p: Vector3 in q:
				_pt(p, Vector3.BACK, tint, Vector2(1.0, 0.0), 0.5, a, 0.02)
			idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])

	## A blade of glass from near the middle out along [param dir].
	func splinter(dir: Vector3, long: float, wide: float, tint: Color) -> void:
		side = 1.0
		var x := dir.cross(Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT).normalized()
		var y := x.cross(dir).normalized()
		var turn := dice.randf() * TAU
		var u := x * cos(turn) + y * sin(turn)
		var w := dir.cross(u)
		var seed := dice.randf()
		var root := dir * 0.06
		var belly := dir * long * dice.randf_range(0.3, 0.42)
		var tip := dir * long
		var rim := [belly + u * wide, belly + w * wide * 0.42, belly - u * wide, belly - w * wide * 0.42]
		for i in 4:
			var a: Vector3 = rim[i]
			var b: Vector3 = rim[(i + 1) % 4]
			var tone := tint.lightened(0.12 * float(i % 2))
			tone.a = 1.0
			for end: Vector3 in [tip, root]:
				var nor := (b - a).cross(end - a).normalized()
				if nor.dot((a + b) * 0.5 - belly) < 0.0:
					nor = -nor
				# UV.x: 0 on the blade's two razor edges, 1 on its ridges.
				var p := _pt(a, nor, tone, Vector2(float(i % 2), 0.35), seed, dir, wide)
				var q := _pt(b, nor, tone, Vector2(float((i + 1) % 2), 0.35), seed, dir, wide)
				var r := _pt(end, nor, tone, Vector2(0.5, 1.0 if end == tip else 0.0), seed, dir, wide)
				idx.append_array([p, q, r])

	func mesh() -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		arrays[Mesh.ARRAY_NORMAL] = n
		arrays[Mesh.ARRAY_COLOR] = c
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_TEX_UV2] = uv2
		arrays[Mesh.ARRAY_CUSTOM0] = mid
		arrays[Mesh.ARRAY_INDEX] = idx
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		return out
