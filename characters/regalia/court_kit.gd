extends RefCounted
## The court tailor's bench: what the priest's, the bard's and the umbrella mage's
## regalia are cut with, on top of Tailor. Robes, capes, collars and sleeves of one smooth
## sheet with their borders sewn in; stoles and orphreys along a path; set stones, crosses,
## rosettes, sunbeams and scrollwork with real bevels.
## Same builder and frames as Tailor ([param basis]: x across, y up, z out).
const K := preload("res://characters/regalia/heavy_kit.gd")
const Drake := preload("res://characters/regalia/drake_kit.gd")


# --- Sheets ---------------------------------------------------------------------------

## A smooth sheet through [param pts] (rows from the top down) lit along [param outs] (one
## direction or one a point). [param weave] makes the cloth's motif that many times smaller,
## [param shift] moves it (in motifs): 0.5 sets a column of motifs down the middle.
## [param cloth]: the weave's place at every point, where the maker knows better than
## Tailor.measure (a flaring sheet measured row by row shears its motifs).
static func sheet(b: Dictionary, pts: Array, cols: Array, outs: Variant, glow := false, weave := 1.0, shift := Vector2.ZERO, laid := []) -> void:
	var rows := pts.size()
	var n: int = pts[0].size()
	var normals := []
	for i in rows:
		var line: PackedVector3Array = []
		line.resize(n)
		for j in n:
			var hint: Vector3 = outs if outs is Vector3 else outs[i][j]
			var across: Vector3 = pts[i][mini(j + 1, n - 1)] - pts[i][maxi(j - 1, 0)]
			var down: Vector3 = pts[mini(i + 1, rows - 1)][j] - pts[maxi(i - 1, 0)][j]
			var normal := across.cross(down)
			if normal.length_squared() < 1.0e-16:
				normal = hint
			normal = normal.normalized()
			line[j] = normal if normal.dot(hint) >= 0.0 else -normal
		normals.append(line)
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	var cloth: Array = laid
	if glow or not b.get("uv", false):
		cloth = []
	elif laid.is_empty():
		cloth = Tailor.measure(pts)
	var move := shift / 6.5
	var made := 0
	for i in rows - 1:
		for j in n - 1:
			for t in [[[i, j], [i, j + 1], [i + 1, j + 1]], [[i, j], [i + 1, j + 1], [i + 1, j]]]:
				var a: Vector3 = pts[t[0][0]][t[0][1]]
				var c: Vector3 = pts[t[1][0]][t[1][1]]
				var d: Vector3 = pts[t[2][0]][t[2][1]]
				var flat := (c - a).cross(d - a)
				if flat.length_squared() < 1.0e-15:
					continue
				var face: Vector3 = normals[t[0][0]][t[0][1]] + normals[t[1][0]][t[1][1]] + normals[t[2][0]][t[2][1]]
				var order: Array = [t[0], t[2], t[1]] if flat.dot(face) > 0.0 else t
				for k in order:
					st.set_color(cols[k[0]][k[1]])
					st.set_normal(normals[k[0]][k[1]])
					if not cloth.is_empty():
						st.set_uv((cloth[k[0]][k[1]] as Vector2) * weave + move)
					st.add_vertex(pts[k[0]][k[1]])
				made += 3
	b[layer + "_count"] += made
	if not cloth.is_empty():
		st.set_uv(Vector2.ZERO)


## A smooth profile through [param rows], as [points, share of the length, length].
static func _profile(rows: Array) -> Array:
	var out: Array[Vector4] = []
	for i in rows.size() - 1:
		var p0: Vector4 = rows[maxi(i - 1, 0)]
		var p1: Vector4 = rows[i]
		var p2: Vector4 = rows[i + 1]
		var p3: Vector4 = rows[mini(i + 2, rows.size() - 1)]
		for k in 6:
			out.append(_cubic(p0, p1, p2, p3, k / 6.0))
	out.append(rows[-1])
	var run: PackedFloat32Array = [0.0]
	for i in range(1, out.size()):
		var d := out[i] - out[i - 1]
		run.append(run[-1] + Vector2(d.x, maxf(absf(d.y), absf(d.z))).length())
	return [out, run]


static func _cubic(p0: Vector4, p1: Vector4, p2: Vector4, p3: Vector4, t: float) -> Vector4:
	return 0.5 * (2.0 * p1 + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t)


static func _on(profile: Array, u: float) -> Vector4:
	var line: Array[Vector4] = profile[0]
	var run: PackedFloat32Array = profile[1]
	var want := u * run[-1]
	for i in range(1, line.size()):
		if run[i] >= want or i == line.size() - 1:
			return line[i - 1].lerp(line[i], clampf((want - run[i - 1]) / maxf(run[i] - run[i - 1], 1.0e-6), 0.0, 1.0))
	return line[-1]


## Cloth (or plate) round the basis' y axis through [param rows], Vector4(y, half width,
## half depth, z of its middle), from the top down (from its root up for a collar), its
## border sewn into the same sheet.
## [param o]: from, to (degrees, 0 in front); n (pieces round), steps (pieces down);
## folds, deep (their depth as a share of the radius at the hem), gather (that share kept at
## the top); cut and drop (how much longer the hem falls: "back", "front", "sides", "points",
## "scallop", "tails", "rise", "slope", or a Callable(f, radians)), teeth, bite (how low the
## cut begins); trim (the border's colour), band and side (its width at the hem and down the
## edges), line [colour, width]: a second band above it; lining (the inside's colour) and
## inset (how far under the cloth it lies: more where a deep bell or fold would let it show);
## weave, shift, glow; shade (how dark the folds' valleys are).
static func robe(b: Dictionary, at: Vector3, basis: Basis, rows: Array, ramp: Array, o := {}) -> void:
	var from: float = o.get("from", -180.0)
	var to: float = o.get("to", 180.0)
	var open := to - from < 359.0
	var n: int = o.get("n", 24)
	var steps: int = o.get("steps", 4)
	var folds: float = o.get("folds", 0.0)
	var deep: float = o.get("deep", 0.0)
	var gather: float = o.get("gather", 0.2)
	var cutting: Variant = o.get("cut", "")
	var drop: float = o.get("drop", 0.0)
	var teeth: float = o.get("teeth", folds)
	var bite: float = o.get("bite", 2.0)
	var trim: Variant = o.get("trim")
	var band: float = o.get("band", 0.012)
	var side: float = o.get("side", band)
	var line: Variant = o.get("line")
	var dim: float = o.get("shade", 0.2)
	var glow: bool = o.get("glow", false)
	var profile := _profile(rows)
	var long: float = profile[1][-1]
	var last: float = 1.0
	# The rows: cloth, then the border's hard edges.
	var foot := []
	if trim is Color:
		last -= band / long
		foot = [[last, trim, band * 0.12], [last + band * 0.5 / long, (trim as Color).lightened(0.1), band * 0.26], [1.0, trim, 0.0]]
		if line is Array:
			var wide: float = line[1]
			var thin := band * 0.45
			var u0 := last - (wide + thin) / long
			foot = [[u0, trim, band * 0.12], [u0 + thin / long, (trim as Color).lightened(0.08), band * 0.12], [u0 + thin / long, line[0], band * 0.12], [last, line[0], band * 0.12]] + foot
			last = u0
	var us := []
	for i in steps + 1:
		us.append([last * i / steps, null, band * 0.12 if i == steps and trim is Color else 0.0])
	us.append_array(foot)
	var pts := []
	var cols := []
	var outs := []
	var laid := []
	var wide_at := _on(profile, 0.72)
	var spread := deg_to_rad(to - from) * (wide_at.y + wide_at.z) * 0.5
	for row in us:
		var u: float = row[0]
		var q := _on(profile, u)
		var arc := deg_to_rad(to - from) * maxf((q.y + q.z) * 0.5, 0.0001)
		var fs := []
		if open and trim is Color and side > 0.0:
			var w := clampf(side / arc, 0.0, 0.3)
			fs = [[0.0, 1], [w, 2], [w, 3]]
			for j in range(1, n):
				fs.append([lerpf(w, 1.0 - w, float(j) / n), 0])
			fs.append_array([[1.0 - w, 3], [1.0 - w, 2], [1.0, 1]])
		else:
			for j in n + 1:
				fs.append([float(j) / n, 0])
		var points: PackedVector3Array = []
		var paint: PackedColorArray = []
		var hints: PackedVector3Array = []
		var weft: PackedVector2Array = []
		var amp := deep * lerpf(gather, 1.0, u)
		for c in fs:
			var f: float = c[0]
			var a := deg_to_rad(lerpf(from, to, f))
			var wave := cos(folds * TAU * f) if folds > 0.0 else 0.0
			var lift: float = row[2] + (side * 0.2 if int(c[1]) >= 2 else 0.0)
			var out := 1.0 + amp * wave
			var y := q.x - drop * pow(u, bite) * _hem(cutting, f, a, teeth)
			points.append(at + basis * Vector3(sin(a) * (q.y * out + lift), y, cos(a) * (q.z * out + lift) + q.w))
			hints.append(basis * Vector3(sin(a), 0.0, cos(a)))
			weft.append(Vector2((f - 0.5) * spread, u * long))
			var tone: Color
			if row[1] is Color:
				tone = row[1]
			elif int(c[1]) in [1, 2]:
				tone = (trim as Color).lightened(0.1) if int(c[1]) == 2 else trim
			else:
				tone = Tailor.shade(ramp, u / last)
			if folds > 0.0:
				tone = tone.darkened(dim * (0.5 - 0.5 * wave) * lerpf(gather, 1.0, u))
			paint.append(tone)
		pts.append(points)
		cols.append(paint)
		outs.append(hints)
		laid.append(weft)
	sheet(b, pts, cols, outs, glow, o.get("weave", 1.0), o.get("shift", Vector2.ZERO), laid)
	if o.get("lining") is Color:
		var lining: Color = o.lining
		var inset: float = o.get("inset", 0.005)
		var inner := []
		var dye := []
		var hint := []
		for i in ([0, steps / 2, pts.size() - 1] if steps > 2 else [0, pts.size() - 1]):
			var p: PackedVector3Array = []
			var h: PackedVector3Array = []
			var tint: PackedColorArray = []
			var full: PackedVector3Array = pts[i]
			var last_j := full.size() - 1
			for j in range(0, full.size() + 1, 2):
				var k := mini(j, last_j)
				var away: Vector3 = outs[i][k]
				p.append(full[k] - away * inset)
				h.append(-away)
				tint.append(lining)
			inner.append(p)
			hint.append(h)
			dye.append(tint)
		sheet(b, inner, dye, hint)


static func _hem(cutting: Variant, f: float, a: float, teeth: float) -> float:
	if cutting is Callable:
		return cutting.call(f, a)
	match cutting:
		"back": return 0.5 - 0.5 * cos(a)
		"front": return 0.5 + 0.5 * cos(a)
		"sides": return sin(a) * sin(a)
		"tails": return absf(f * 2.0 - 1.0)
		"middle": return 1.0 - absf(f * 2.0 - 1.0)
		"slope": return f
		"rise": return 1.0 - f
		"points": return 1.0 - absf(fposmod(f * teeth, 1.0) * 2.0 - 1.0)
		"scallop": return sqrt(maxf(0.0, 1.0 - pow(fposmod(f * teeth, 1.0) * 2.0 - 1.0, 2.0)))
		"petal": return pow(absf(sin(PI * f * teeth)), 0.6)
	return 0.0


## A band of cloth along [param path] (any curve), its lit side along [param out] (one
## direction, or several spread evenly along it), [param width] wide (a number or a Callable(u)): stoles,
## orphreys, sashes, lapels, ribbons.
## [param o]: trim, edge (the border's width), bulge (how it rounds), end ("straight",
## "point", "swallow", "round") and tip (how long the end's cut is), fringe (its colour),
## weave (1.6), shift, glow, cols (pieces across), gems [colour, setting, size, count].
static func strip(b: Dictionary, path: Array, out: Variant, width: Variant, ramp: Array, o := {}) -> void:
	var n := path.size() - 1
	var trim: Variant = o.get("trim")
	var edge: float = o.get("edge", 0.006)
	var bulge: float = o.get("bulge", 0.05)
	var tip: float = o.get("tip", 0.0)
	var end: String = o.get("end", "straight")
	var glow: bool = o.get("glow", false)
	var inner: int = o.get("cols", 2)
	var run: PackedFloat32Array = [0.0]
	for i in range(1, n + 1):
		run.append(run[-1] + (path[i] as Vector3).distance_to(path[i - 1]))
	var long := run[-1]
	var us := []
	for i in n + 1:
		us.append([run[i] / long, 0])
	if trim is Color:
		var e := edge / long
		us = us.filter(func(q: Array) -> bool: return q[0] < 1.0 - e * 1.5)
		us.append_array([[1.0 - e, 3], [1.0 - e, 2], [1.0, 1]])
	var pts := []
	var cols := []
	var outs := []
	for row in us:
		var u: float = row[0]
		var k := 0
		while k < n - 1 and run[k + 1] < u * long:
			k += 1
		var t := clampf((u * long - run[k]) / maxf(run[k + 1] - run[k], 1.0e-6), 0.0, 1.0)
		var p: Vector3 = (path[k] as Vector3).lerp(path[k + 1], t)
		var d0: Vector3 = ((path[mini(k + 1, n)] as Vector3) - path[maxi(k - 1, 0)]).normalized()
		var d1: Vector3 = ((path[mini(k + 2, n)] as Vector3) - path[k]).normalized()
		var along := d0.lerp(d1, t).normalized()
		var up := _way(out, u)
		up = (up - along * up.dot(along)).normalized()
		var across := up.cross(along).normalized() * -1.0
		var w: float = (width.call(u) if width is Callable else width) * 0.5
		var xs := []
		if trim is Color:
			var e := clampf(edge / maxf(w, 0.0001), 0.0, 0.8)
			xs = [[-1.0, 1], [-1.0 + e, 2], [-1.0 + e, 3]]
			for j in range(1, inner):
				xs.append([lerpf(-1.0 + e, 1.0 - e, float(j) / inner), 0])
			xs.append_array([[1.0 - e, 3], [1.0 - e, 2], [1.0, 1]])
		else:
			for j in inner + 1:
				xs.append([lerpf(-1.0, 1.0, float(j) / inner), 0])
		var points: PackedVector3Array = []
		var paint: PackedColorArray = []
		var hints: PackedVector3Array = []
		for c in xs:
			var x: float = c[0]
			var kind := maxi(int(c[1]) % 3, int(row[1]) % 3)
			var cut := 0.0
			match end:
				"point": cut = 1.0 - absf(x)
				"swallow": cut = absf(x)
				"round": cut = sqrt(maxf(0.0, 1.0 - x * x))
			var lift := bulge * w * (1.0 - x * x) + (edge * 0.3 if int(c[1]) >= 2 or int(row[1]) >= 2 else 0.0)
			points.append(p + across * x * w + up * lift + along * tip * cut * pow(u, 3.0))
			hints.append(up)
			paint.append((trim as Color).lightened(0.1) if kind == 2 else (trim if kind == 1 else Tailor.shade(ramp, u).darkened(0.1 * absf(x))))
		pts.append(points)
		cols.append(paint)
		outs.append(hints)
	sheet(b, pts, cols, outs, glow, o.get("weave", 1.6), o.get("shift", Vector2(0.5, 0.0)))
	if o.get("fringe") is Color:
		var thread: Color = o.fringe
		var foot: PackedVector3Array = pts[-1]
		var above: PackedVector3Array = pts[-2]
		var hang := (foot[foot.size() / 2] - above[above.size() / 2]).normalized() * float(o.get("thread", 0.018))
		var low: PackedVector3Array = []
		var root: PackedColorArray = []
		var ends: PackedColorArray = []
		for j in foot.size():
			low.append(foot[j] + hang)
			root.append(thread.darkened(0.12))
			ends.append(thread.lightened(0.12) if j % 2 == 0 else thread.darkened(0.12))
		sheet(b, [foot, low], [root, ends], outs[-1][0])
	if o.get("gems") is Array:
		var g: Array = o.gems
		for k in int(g[3]):
			var u := (k + 0.5) / float(g[3])
			var i := clampi(int(u * n), 0, n - 1)
			var p: Vector3 = (path[i] as Vector3).lerp(path[i + 1], u * n - i)
			var along: Vector3 = ((path[i + 1] as Vector3) - path[i]).normalized()
			var up := _way(out, u)
			up = (up - along * up.dot(along)).normalized()
			var w: float = (width.call(u) if width is Callable else width) * 0.5
			gem(b, p + up * bulge * w, Basis(up.cross(along).normalized(), -along, up).orthonormalized(), g[2], g[0], g[1])


## The way a strip looks at [param u] along it: one direction, or several spread evenly.
static func _way(out: Variant, u: float) -> Vector3:
	if out is Vector3:
		return out
	var f: float = clampf(u, 0.0, 1.0) * (out.size() - 1)
	var i := mini(int(f), out.size() - 2)
	return (out[i] as Vector3).lerp(out[i + 1], f - i)


## A frame hanging down: a straight path from [param at] for [method strip], kicked out by
## [param kick] and drifting sideways by [param sway].
static func fall(at: Vector3, basis: Basis, length: float, kick := 0.03, sway := 0.0, steps := 6) -> Array:
	var out := []
	for i in steps + 1:
		var u := float(i) / steps
		out.append(at + basis * Vector3(sway * u * u, -length * u, kick * u * u))
	return out


## A hanging path lying [param lift] over the robe of [param rows], [param deg] round from
## the front, from height [param y] down [param long]: sashes, orphreys, chains on a skirt.
static func lay(rows: Array, deg: float, y: float, long: float, lift := 0.008, steps := 5) -> Array:
	var line: Array[Vector4] = _profile(rows)[0]
	var a := deg_to_rad(deg)
	var out := []
	for i in steps + 1:
		var want := y - long * i / steps
		var q := line[0]
		for k in range(1, line.size()):
			q = line[k]
			if line[k].x <= want:
				q = line[k - 1].lerp(line[k], clampf((line[k - 1].x - want) / maxf(line[k - 1].x - line[k].x, 1.0e-5), 0.0, 1.0))
				break
		out.append(Vector3(sin(a) * (q.y + lift), want, cos(a) * (q.z + lift) + q.w))
	return out


# --- Stones and metalwork ---------------------------------------------------------------

## A polished stone facing +z in a gold collar: [param size] wide, high and deep.
## [param shape]: "oval", "drop", "diamond", "square".
static func gem(b: Dictionary, at: Vector3, basis: Basis, size: Vector3, color: Color, metal: Variant = null, shape := "oval", sides := 8) -> void:
	var small := maxf(size.x, size.y) < 0.033
	var n := {"diamond": 4, "square": 4}.get(shape, mini(sides, 6) if small else sides) as int
	var ring: PackedVector2Array = []
	for k in n + 1:
		var a := TAU * k / n + (PI * 0.25 if shape == "square" else 0.0)
		var y := cos(a)
		if shape == "drop" and y > 0.0:
			y *= 1.45
			ring.append(Vector2(sin(a) * (1.0 - 0.35 * cos(a)), y) * 0.5)
		else:
			ring.append(Vector2(sin(a), y) * (0.5 if shape != "square" else 0.62))
	var rows := []
	if metal is Color:
		rows = [[1.42, 0.0, (metal as Color).darkened(0.12)], [1.2, 0.36, (metal as Color).lightened(0.15)], [1.0, 0.24, metal]]
		if small:
			rows.remove_at(2)
	rows.append_array([[1.2 if small and metal is Color else 1.0, 0.36 if small else 0.24, color.darkened(0.15)], [0.72, 0.78, color], [0.0, 1.0, color.lightened(0.18)]])
	if small:
		rows.remove_at(rows.size() - 2)
	var pts := []
	var cols := []
	var outs := []
	for r in rows:
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for q in ring:
			line.append(at + basis * Vector3(q.x * size.x * float(r[0]), q.y * size.y * float(r[0]), size.z * float(r[1])))
			tint.append(r[2])
			out.append(basis * Vector3(q.x, q.y, 0.8))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	sheet(b, pts, cols, outs)


## A bevelled ornament on an [param outline] (Vector2 points seen from its middle) facing
## +z: a rim of [param metal], then [param field] sunk or raised in it (null: solid).
static func plaque(b: Dictionary, at: Vector3, basis: Basis, outline: Array, metal: Color, field: Variant = null, thick := 0.006, rim := 0.8, both := false) -> void:
	for face: float in ([1.0, -1.0] if both else [1.0]):
		var turned := basis if face > 0.0 else basis * Basis(Vector3.UP, PI)
		var layers := [[1.0, 0.0, metal.darkened(0.1)], [lerpf(rim, 1.0, 0.45), thick, metal.lightened(0.12)]]
		if field is Color:
			layers.append_array([[rim, thick * 0.55, metal.darkened(0.08)], [rim, thick * 0.55, (field as Color).darkened(0.12)], [rim * 0.45, thick * 1.1, field], [0.0, thick * 1.3, (field as Color).lightened(0.14)]])
		else:
			layers.append_array([[0.45, thick * 1.6, metal], [0.0, thick * 2.0, metal.lightened(0.16)]])
		K.board(b, at, turned, outline, layers)


## Outlines for [method plaque], [param s] from the middle to the top.
static func cross_line(s: float, foot := 1.35, wide := 0.4, waist := 0.15) -> Array:
	var out := []
	var arms := [[0.0, 1.0], [1.0, 1.0], [2.0, foot], [3.0, 1.0]]
	for arm in arms:
		var turn := float(arm[0]) * PI * 0.5
		var long: float = arm[1]
		for q in [Vector2(-waist, waist), Vector2(-wide * 0.62, long * 0.82), Vector2(-wide * 0.3, long * 0.94), Vector2(0.0, long * 1.08), Vector2(wide * 0.3, long * 0.94), Vector2(wide * 0.62, long * 0.82)]:
			out.append(Vector2(q.x * cos(turn) + q.y * sin(turn), -q.x * sin(turn) + q.y * cos(turn)) * s)
	return out


static func star_line(s: float, points: int, inner := 0.45) -> Array:
	var out := []
	for k in points * 2:
		var a := PI * k / points
		out.append(Vector2(sin(a), cos(a)) * s * (1.0 if k % 2 == 0 else inner))
	return out


static func round_line(rx: float, ry: float, n := 14) -> Array:
	var out := []
	for k in n:
		var a := TAU * k / n
		out.append(Vector2(sin(a) * rx, cos(a) * ry))
	return out


## A church window [param w] by [param h] round its middle: straight below, a pointed arch
## above ([param belly] of the width at its foot).
static func arch_line(w: float, h: float, belly := 1.0) -> Array:
	return K.outline([Vector2(0, h * 0.5), Vector2(w * 0.16, h * 0.42), Vector2(w * 0.32, h * 0.28), Vector2(w * 0.44, h * 0.1), Vector2(w * 0.5, -h * 0.1), Vector2(w * 0.5 * belly, -h * 0.5), Vector2(0, -h * 0.5)])


## A heater shield [param w] by [param h]: a small point above, a long one below.
static func shield_line(w: float, h: float) -> Array:
	return K.outline([Vector2(0, h * 0.5), Vector2(w * 0.2, h * 0.43), Vector2(w * 0.46, h * 0.47), Vector2(w * 0.5, h * 0.12), Vector2(w * 0.42, -h * 0.14), Vector2(w * 0.24, -h * 0.35), Vector2(0, -h * 0.5)])


## A corner mount for a book or a panel: the corner at the origin, its arms along -x and -y
## [param s] long, a lily's hollow curve between them.
static func corner_line(s: float) -> Array:
	return [Vector2(0, 0), Vector2(0, -s), Vector2(-s * 0.16, -s * 1.02), Vector2(-s * 0.3, -s * 0.86), Vector2(-s * 0.32, -s * 0.62), Vector2(-s * 0.5, -s * 0.66), Vector2(-s * 0.7, -s * 0.7), Vector2(-s * 0.66, -s * 0.5), Vector2(-s * 0.62, -s * 0.32), Vector2(-s * 0.86, -s * 0.3), Vector2(-s * 1.02, -s * 0.16), Vector2(-s, 0)]


## A leaf or flame, pointed above, round below.
static func leaf_line(w: float, h: float) -> Array:
	return K.outline([Vector2(0, h * 0.6), Vector2(w * 0.2, h * 0.3), Vector2(w * 0.46, h * 0.02), Vector2(w * 0.42, -h * 0.22), Vector2(w * 0.18, -h * 0.38), Vector2(0, -h * 0.42)])


static func heart_line(w: float, h: float) -> Array:
	return K.outline([Vector2(0, h * 0.34), Vector2(w * 0.22, h * 0.5), Vector2(w * 0.46, h * 0.36), Vector2(w * 0.46, h * 0.06), Vector2(w * 0.24, -h * 0.26), Vector2(0, -h * 0.5)])


## A round brooch: a dished gold rim beaded by [param petals], a stone in its middle.
static func brooch(b: Dictionary, at: Vector3, basis: Basis, r: float, metal: Color, stone: Color, petals := 8, field: Variant = null) -> void:
	var line := []
	for k in petals * 2:
		var a := PI * k / petals
		line.append(Vector2(sin(a), cos(a)) * r * (1.0 if k % 2 == 0 else 0.84))
	var layers := [[1.0, 0.0, metal.darkened(0.12)], [0.78, r * 0.2, metal.lightened(0.14)]]
	if field is Color:
		layers.append_array([[0.78, r * 0.2, (field as Color).darkened(0.1)], [0.4, r * 0.24, field]])
	else:
		layers.append([0.4, r * 0.26, metal])
	K.board(b, at, basis, line, layers)
	gem(b, at + basis * Vector3(0, 0, r * 0.2), basis, Vector3(r, r, r * 0.42) * (0.8 if field is Color else 0.94), stone, metal.lightened(0.08))


## A flat sunbeam standing out of [param at] along [param angle] (radians from +y,
## clockwise): waisted at its root, full at a third, creased down its middle.
static func beam(b: Dictionary, at: Vector3, basis: Basis, angle: float, from: float, length: float, wide: float, color: Color, inlay: Variant = null, curl := 0.0) -> void:
	var turned := basis * Basis(Vector3.BACK, -angle)
	for face: float in [1.0, -1.0]:
		for s: float in [1.0, -1.0]:
			var pts := []
			var cols := []
			for q: Vector2 in [Vector2(0.0, 0.5), Vector2(0.3, 1.0), Vector2(0.66, 0.62), Vector2(1.0, 0.0)]:
				var bend := curl * length * q.x * q.x
				var root := Vector3(bend, from + length * q.x, 0)
				var ridge := root + Vector3(0, 0, face * wide * 0.16 * (1.0 - q.x))
				var rim := root + Vector3(s * wide * 0.5 * q.y, 0, 0)
				pts.append([at + turned * ridge, at + turned * rim])
				var tone: Color = (inlay as Color) if inlay is Color and q.x < 0.6 else color
				cols.append([tone.lightened(0.16) if s > 0.0 else tone, color.lightened(0.08) if s > 0.0 else color.darkened(0.14)])
			sheet(b, pts, cols, turned * Vector3(s * 0.5, 0, face))


## Scrollwork: a gold tendril through [param points] (Vector2, in the basis' plane at
## [param at]), thick at its root, ending in a bud.
static func scroll(b: Dictionary, at: Vector3, basis: Basis, points: Array, thick: float, color: Color, bud := true, steps := 3, sides := 5) -> void:
	var raw := []
	for p in points:
		raw.append(at + basis * Vector3(p.x, p.y, p.z if p is Vector3 else 0.0))
	var path := Tailor.curve(raw, steps)
	var radii := []
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append(thick * (0.55 + 0.45 * sin(PI * minf(u * 1.4 + 0.12, 1.0))) * (1.0 - 0.45 * u))
	Tailor.horn(b, path, radii, [color, color.lightened(0.12)], false, sides)
	if bud:
		ball(b, path[-1], thick * 1.35, color.lightened(0.1), 6)


## A smooth ball: pearls, bells, buds.
static func ball(b: Dictionary, at: Vector3, r: float, color: Color, sides := 8) -> void:
	var pts := []
	var cols := []
	var outs := []
	for i in 5:
		var lat := PI * (0.5 - i / 4.0)
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for k in sides + 1:
			var a := TAU * k / sides
			var d := Vector3(sin(a) * cos(lat), sin(lat), cos(a) * cos(lat))
			line.append(at + d * r)
			tint.append(color.lightened(0.12) if i < 2 else color.darkened(0.04 * i))
			out.append(d)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	sheet(b, pts, cols, outs)


## A turned body round the basis' y axis (rows from the top down as Vector2(radius, y)),
## smooth all along: knops, chalices, bells, crowns' caps.
static func turn(b: Dictionary, at: Vector3, basis: Basis, profile: Array, ramp: Array, sides := 12, smooth := 0) -> void:
	var line := profile
	if smooth > 0:
		var raw := []
		for q in profile:
			raw.append(Vector3(q.x, q.y, 0))
		line = []
		for q in Tailor.curve(raw, smooth):
			line.append(Vector2(maxf(q.x, 0.0), q.y))
	var pts := []
	var cols := []
	var outs := []
	for i in line.size():
		var q: Vector2 = line[i]
		var slope: Vector2 = (line[mini(i + 1, line.size() - 1)] as Vector2) - line[maxi(i - 1, 0)]
		var hint := Vector2(-slope.y, slope.x)
		var row: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for k in sides + 1:
			var a := TAU * k / sides
			row.append(at + basis * Vector3(sin(a) * q.x, q.y, cos(a) * q.x))
			tint.append(Tailor.shade(ramp, float(i) / (line.size() - 1)))
			out.append(basis * Vector3(sin(a) * hint.x, hint.y, cos(a) * hint.x))
		pts.append(row)
		cols.append(tint)
		outs.append(out)
	sheet(b, pts, cols, outs)


## A hoop of metal round the basis' z axis with a round section: halos, rims, rings.
## [param taper] thins it towards its two ends.
static func hoop(b: Dictionary, at: Vector3, basis: Basis, r: float, thick: float, color: Color, from := 0.0, to := 360.0, n := 24, taper := false, tall := 1.0, glow := false) -> void:
	var pts := []
	var cols := []
	var outs := []
	for i in 4:
		var s := TAU * i / 3.0 + PI * 0.5
		var row: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for k in n + 1:
			var u := float(k) / n
			var a := deg_to_rad(lerpf(from, to, u))
			var t := thick * (sqrt(maxf(sin(PI * u), 0.01)) if taper else 1.0)
			var d := Vector3(sin(a), cos(a) * tall, 0)
			row.append(at + basis * (d * (r + cos(s) * t) + Vector3(0, 0, sin(s) * t * 0.8)))
			out.append(basis * (d * cos(s) + Vector3(0, 0, sin(s))))
			tint.append(color)
		pts.append(row)
		cols.append(tint)
		outs.append(out)
	sheet(b, pts, cols, outs, glow)


## A pane of cut glass (stone) in a leaded frame, between two radii and two angles of a
## disc round [param at] (degrees, 0 up): windows, halos, wheels. [param tip] draws its
## outer edge to a pointed arch.
static func pane(b: Dictionary, at: Vector3, basis: Basis, r0: float, r1: float, a0: float, a1: float, glass: Color, lead: Color, tip := 0.0, frame := 0.008, thick := 0.008, steps := 4, both := true) -> void:
	var line := []
	var mid := deg_to_rad((a0 + a1) * 0.5)
	var middle := Vector2(sin(mid), cos(mid)) * (r0 + r1 + tip * 0.6) * 0.5
	for k in steps + 1:
		var f := float(k) / steps
		var a := deg_to_rad(lerpf(a0, a1, f))
		var r := r1 + tip * (1.0 - pow(absf(f * 2.0 - 1.0), 1.4))
		line.append(Vector2(sin(a), cos(a)) * r)
	for k in 2:
		var a := deg_to_rad(lerpf(a1, a0, k))
		line.append(Vector2(sin(a), cos(a)) * r0)
	var half := (r1 - r0 + tip) * 0.5
	var inset := 1.0 - clampf(frame / half, 0.05, 0.5) * 1.6
	for face: float in ([1.0, -1.0] if both else [1.0]):
		var turned := basis if face > 0.0 else basis * Basis(Vector3.UP, PI)
		var flat := line if face > 0.0 else line.map(func(q: Vector2) -> Vector2: return Vector2(-q.x, q.y))
		var hub := middle if face > 0.0 else Vector2(-middle.x, middle.y)
		K.board(b, at, turned, flat, [[1.0, 0.0, lead.darkened(0.06)], [lerpf(inset, 1.0, 0.4), thick, lead.lightened(0.14)], [inset, thick * 0.5, lead], [inset, thick * 0.5, glass.darkened(0.16)], [0.0, thick * 1.1, glass.lightened(0.22)]], hub)


## Feathers in overlapping rows round the basis' y axis on an ellipse: seraph's capes,
## plumed skirts. [param rows]: [y, radius x, radius z, count, length, width].
static func plumage(b: Dictionary, at: Vector3, basis: Basis, rows: Array, ramp: Array, tip: Color, from := -180.0, to := 180.0, flare := 24.0, cz := 0.0, bend := 0.02) -> void:
	for r in rows.size():
		var q: Array = rows[r]
		for k in int(q[3]):
			var deg := lerpf(from, to, (k + (0.5 if r % 2 == 0 or to - from < 359.0 else 0.0)) / float(q[3]))
			var a := deg_to_rad(deg)
			var face := basis * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -deg_to_rad(flare))
			feather(b, at + basis * Vector3(sin(a) * float(q[1]), float(q[0]), cos(a) * float(q[2]) + cz), face, float(q[4]), float(q[5]), ramp, tip, bend)


## One broad feather hanging down from [param at], cupped over its shaft.
static func feather(b: Dictionary, at: Vector3, basis: Basis, length: float, width: float, ramp: Array, tip: Color, bend := 0.02, rows := 4) -> void:
	var pts := []
	var cols := []
	for i in rows + 1:
		var u := float(i) / rows
		var half := width * 0.5 * (lerpf(0.62, 1.0, u / 0.55) if u < 0.55 else sqrt(maxf(0.0, 1.0 - pow((u - 0.55) / 0.45, 2.0))))
		var tone: Color = Tailor.shade(ramp, u) if i < rows - 1 else tip
		pts.append([at + basis * Vector3(-half, -length * u, bend * u * u), at + basis * Vector3(0, -length * u, bend * u * u + width * 0.12 * (1.0 - u * 0.6)), at + basis * Vector3(half, -length * u, bend * u * u)])
		cols.append([tone.darkened(0.08), tone.lightened(0.05), tone.darkened(0.14)])
	sheet(b, pts, cols, basis * Vector3(0, 0, 1))


## A wing of [param n] broad feathers fanned from [param at] towards the basis' +x, with a
## second, shorter row over their roots: shoulders, temples, weapon guards. Seen from both
## sides.
static func wing(b: Dictionary, at: Vector3, basis: Basis, length: float, n: int, ramp: Array, tip: Color, from := 72.0, to := -6.0, wide := 0.3, covert := true) -> void:
	for row in (2 if covert else 1):
		var count := n if row == 0 else maxi(n - 1, 2)
		for k in count:
			var u := float(k) / maxi(count - 1, 1)
			var deg := lerpf(from, to, u if row == 0 else lerpf(0.08, 0.92, u))
			var turned := basis * Basis(Vector3.BACK, deg_to_rad(deg + 90.0))
			var long := length * (1.0 - 0.42 * u) * (1.0 if row == 0 else 0.52)
			var tones := ramp if row == 0 else [ramp[0], (ramp[-1] as Color).lightened(0.12)]
			feather(b, at + basis * Vector3(length * 0.03 * row, -u * length * 0.1, length * (0.02 * k * 0.5 + 0.035 * row)), turned, long, length * wide * (1.0 - 0.3 * u), tones, tip if row == 0 else ramp[-1], 0.0, 4)


## A hanging tassel: a gold cap over a bell of thread.
static func tassel(b: Dictionary, at: Vector3, basis: Basis, length: float, thread: Color, cap: Color) -> void:
	turn(b, at, basis, [Vector2(0.0, 0.0), Vector2(length * 0.11, -length * 0.1), Vector2(length * 0.07, -length * 0.24), Vector2(length * 0.1, -length * 0.27)], [cap.lightened(0.15), cap], 7)
	turn(b, at, basis, [Vector2(length * 0.08, -length * 0.26), Vector2(length * 0.17, -length * 0.5), Vector2(length * 0.18, -length)], [thread.darkened(0.15), thread, thread.lightened(0.15)], 7)


## Half the width of a [method petal] at [param u] from its foot to its tip.
static func cut(shape: String, u: float) -> float:
	match shape:
		"lancet": return 0.5 * (lerpf(0.86, 1.0, sin(u / 0.45 * PI * 0.5)) if u < 0.45 else cos((u - 0.45) / 0.55 * PI * 0.5) * lerpf(1.0, 0.8, (u - 0.45) / 0.55))
		"lotus": return 0.5 * (lerpf(0.5, 1.0, sin(u / 0.5 * PI * 0.5)) if u < 0.5 else pow(maxf(0.0, 1.0 - pow((u - 0.5) / 0.5, 1.7)), 0.85))
		"tongue": return 0.5 * (lerpf(0.72, 1.0, u / 0.68) if u < 0.68 else sqrt(maxf(0.0, 1.0 - pow((u - 0.68) / 0.32, 2.0))))
		"spear": return 0.5 * (lerpf(0.66, 1.0, u / 0.72) if u < 0.72 else 1.0 - (u - 0.72) / 0.28)
		"heart": return 0.5 * (lerpf(0.42, 1.0, sin(u / 0.66 * PI * 0.5)) if u < 0.66 else sqrt(maxf(0.0, 1.0 - pow((u - 0.66) / 0.36, 2.0))))
		"straight": return 0.5
		"flare": return 0.5 * lerpf(0.6, 1.0, u)
	return Tailor.cut(shape, u)


## One leaf of cloth or metal standing up from [param at] ([method down] hangs it), curved
## across, with its border worked in: crown plates, collar and lotus petals, skirt leaves,
## tassets, scales. [param shape]: see [method cut].
## [param o]: lean (the tip's drift along +z), curl (a further one at the very tip), bulge
## (how far its middle stands out, a share of its width), edge (the border's width), sway,
## rows, both (seen from behind too, in the colour [back]), glow, weave, notch (a swallow's
## cut at the tip, a share of the height).
static func petal(b: Dictionary, at: Vector3, basis: Basis, h: float, w: float, shape: String, ramp: Array, trim: Variant = null, o := {}) -> void:
	var rows: int = o.get("rows", 6)
	var lean: float = o.get("lean", 0.0)
	var curl: float = o.get("curl", 0.0)
	var bulge: float = o.get("bulge", 0.16)
	var edge: float = o.get("edge", 0.007)
	var sway: float = o.get("sway", 0.0)
	var notch: float = o.get("notch", 0.0)
	var flat := shape in ["straight", "flare"] and trim is Color
	var us := []
	for i in rows + 1:
		var u := float(i) / rows
		if shape in ["round", "shield", "tongue", "heart", "lotus"]:
			u = lerpf(u, sin(PI * 0.5 * u), 0.7)
		us.append([u if not flat else u * (1.0 - edge / h), 0])
	if flat:
		us.append_array([[1.0 - edge / h, 1], [1.0, 1]])
	var pts := []
	var cols := []
	var laid := []
	for row in us:
		var weft: PackedVector2Array = []
		var u: float = row[0]
		var half := maxf(cut(shape, u) * w, 0.0002)
		var z := lean * u * u + curl * pow(u, 5.0)
		var puff := w * bulge * sin(PI * minf(0.14 + u * 0.86, 1.0))
		var e := minf(edge / half, 0.9) if trim is Color else 0.0
		var xs := [[-1.0, 0], [-0.5, 0], [0.0, 0], [0.5, 0], [1.0, 0]]
		if trim is Color:
			xs = [[-1.0, 1], [-1.0 + e, 2], [-1.0 + e, 3], [0.0, 0], [1.0 - e, 3], [1.0 - e, 2], [1.0, 1]]
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		for c in xs:
			var x: float = c[0]
			var kind := maxi(int(c[1]) % 3, int(row[1]))
			line.append(at + basis * Vector3(x * half + sway * u * u, h * (u - notch * u * u * (1.0 - absf(x))), z + puff * (1.0 - x * x) + (edge * 0.35 if int(c[1]) >= 2 else 0.0)))
			weft.append(Vector2(x * half, h * u))
			tint.append((trim as Color).lightened(0.12) if kind == 2 else ((trim as Color).darkened(0.04) if kind == 1 else Tailor.shade(ramp, u).darkened(0.09 * absf(x) + (0.05 if x > 0.0 else 0.0))))
		pts.append(line)
		cols.append(tint)
		laid.append(weft)
	sheet(b, pts, cols, basis * Vector3(0, 0, 1), o.get("glow", false), o.get("weave", 1.3), Vector2(0.5, 0.0), laid)
	if o.get("both", false):
		var tones: Array = o.back if o.get("back") is Array else [o.get("back", trim if trim is Color else ramp[-1])]
		var behind := []
		var dye := []
		for i in range(0, pts.size()):
			var p: PackedVector3Array = pts[i]
			var last := p.size() - 1
			var tone: Color = Tailor.shade(tones, us[i][0]) if tones.size() > 1 else tones[0]
			behind.append([p[0], p[last / 2] - basis.z * 0.004, p[last]])
			dye.append([tone, tone.darkened(0.08), tone.darkened(0.04)])
		sheet(b, behind, dye, basis * Vector3(0, 0, -1), o.get("glow", false))


## A basis turned to hang what stands: +y down, +z still out.
static func down(basis: Basis) -> Basis:
	return basis * Basis(Vector3.BACK, PI)


## Leaves of [method petal] round the basis' y axis on an ellipse, their feet at height
## [param y]: collars and crowns (tilt < 0 leans them out), skirts ([param hang]).
static func ring(b: Dictionary, at: Vector3, basis: Basis, y: float, r: Vector2, n: int, h: float, w: float, shape: String, ramp: Array, trim: Variant, tilt: float, from := -180.0, to := 180.0, o := {}, hang := false) -> void:
	for k in n:
		var deg := lerpf(from, to, (k + 0.5) / n) if to - from < 359.0 else from + (to - from) * k / n
		var a := deg_to_rad(deg)
		var face := basis * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, deg_to_rad(tilt))
		var tall := h * float((o.tall as Callable).call(deg)) if o.has("tall") else h
		petal(b, at + basis * Vector3(sin(a) * r.x, y, cos(a) * r.y), down(face) if hang else face, tall, w, shape, ramp if not o.has("other") or k % 2 == 0 else o.other, trim, o)


## A banded circlet (belts, crowns, cuffs): two raised rims of [param metal] with
## [param inlay] between them (null: one smooth hoop).
static func circlet(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, tall: float, metal: Color, inlay: Variant = null, n := 20, from := -180.0, to := 180.0) -> void:
	var hi := metal.lightened(0.14)
	var rows := [[1.0, 0.0, metal], [0.45, 0.45, hi], [-0.45, 0.45, metal], [-1.0, 0.0, metal.darkened(0.14)]]
	if inlay is Color:
		rows = [[1.0, 0.0, metal], [0.6, 0.4, hi], [0.6, 0.4, inlay], [-0.6, 0.4, inlay], [-0.6, 0.4, metal], [-1.0, 0.0, metal.darkened(0.14)]]
	var pts := []
	var cols := []
	var outs := []
	for q in rows:
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for k in n + 1:
			var a := deg_to_rad(lerpf(from, to, float(k) / n))
			var lift := tall * float(q[1])
			line.append(at + basis * Vector3(sin(a) * (r.x + lift), tall * float(q[0]), cos(a) * (r.y + lift)))
			tint.append(q[2])
			out.append(basis * Vector3(sin(a), 0, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	sheet(b, pts, cols, outs)


## Stones set round a [method circlet] at the angles [param degs].
static func studs(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, degs: Array, size: Vector3, stone: Color, metal: Color, shape := "oval") -> void:
	for deg in degs:
		var a := deg_to_rad(deg)
		gem(b, at + basis * Vector3(sin(a) * r.x, 0, cos(a) * r.y), basis * Basis(Vector3.UP, a), size, stone, metal, shape, 6)


## A cap of cloth or plate bulging along the basis' +z: [param r] half width, height and
## depth, [param lon] degrees round to either side, from latitude [param top] down to
## [param low] (degrees; [param dip] lower in the middle), its border sewn in.
## [param o]: flare, band (the border's share), ridge, n, rows, weave.
static func cap(b: Dictionary, at: Vector3, basis: Basis, r: Vector3, lon: float, top: float, low: float, ramp: Array, trim: Variant = null, dip := 0.0, o := {}) -> void:
	var n: int = o.get("n", 12)
	var rows: int = o.get("rows", 4)
	var band: float = o.get("band", 0.16) if trim is Color else 0.0
	var flare: float = o.get("flare", 0.08)
	var ridge: float = o.get("ridge", 0.0)
	var us := []
	for i in rows + 1:
		us.append([float(i) / rows * (1.0 - band), 0 if i < rows or not trim is Color else 3])
	if trim is Color:
		us.append_array([[1.0 - band, 2], [1.0 - band * 0.45, 2], [1.0, 1]])
	var pts := []
	var cols := []
	var outs := []
	var laid := []
	for row in us:
		var u: float = row[0]
		var kind: int = row[1]
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		var weft: PackedVector2Array = []
		for j in n + 1:
			var x := float(j) / n * 2.0 - 1.0
			var lat := deg_to_rad(lerpf(top, low - dip * (1.0 - absf(x)), u))
			var a := deg_to_rad(x * lon)
			var d := Vector3(sin(a) * cos(lat), sin(lat), cos(a) * cos(lat))
			line.append(at + basis * (d * r * (1.0 + flare * u * u + ridge * maxf(0.0, 1.0 - absf(x) * 5.0) + (0.04 if kind >= 2 else 0.0))))
			var c: Color = Tailor.shade(ramp, u) if kind in [0, 3] else ((trim as Color).lightened(0.12) if kind == 2 else (trim as Color).darkened(0.06))
			tint.append(c.darkened(0.08 * absf(x)))
			out.append(basis * d)
			weft.append(Vector2(a * r.x * 0.8, deg_to_rad(top) * r.y - lat * r.y))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
		laid.append(weft)
	sheet(b, pts, cols, outs, false, o.get("weave", 1.2), Vector2(0.5, 0.0), laid)


## A tablet facing +z, [param w] by [param h], its corners cut by [param corner]:
## [param layers] of [inset in from the edge, height, colour] from the rim to the field.
## Even borders all round: book covers, framed panels, buckles.
static func tablet(b: Dictionary, at: Vector3, basis: Basis, w: float, h: float, corner: float, layers: Array, weave := 1.0) -> void:
	var pts := []
	var cols := []
	var laid := []
	for l in layers:
		var inset: float = l[0]
		var x := maxf(w * 0.5 - inset, 0.0)
		var y := maxf(h * 0.5 - inset, 0.0)
		var c := minf(maxf(corner - inset * 0.6, 0.0), minf(x, y))
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var weft: PackedVector2Array = []
		for q: Vector2 in [Vector2(-x + c, y), Vector2(x - c, y), Vector2(x, y - c), Vector2(x, -y + c), Vector2(x - c, -y), Vector2(-x + c, -y), Vector2(-x, -y + c), Vector2(-x, y - c), Vector2(-x + c, y)]:
			line.append(at + basis * Vector3(q.x, q.y, l[1]))
			tint.append((l[2] as Color).darkened(0.06 if q.y < 0.0 else 0.0))
			weft.append(q)
		pts.append(line)
		cols.append(tint)
		laid.append(weft)
	sheet(b, pts, cols, basis * Vector3(0, 0, 1), false, weave, Vector2(0.5, 0.25), laid)
	# The field, flat inside the last layer.
	var last: PackedVector3Array = pts[-1]
	var tone: Color = layers[-1][2]
	var place: PackedVector2Array = laid[-1]
	sheet(b, [[last[0], last[1]], [last[7], last[2]], [last[6], last[3]], [last[5], last[4]]], [[tone.lightened(0.06), tone.lightened(0.06)], [tone, tone], [tone, tone], [tone.darkened(0.06), tone.darkened(0.06)]], basis * Vector3(0, 0, 1), false, weave, Vector2(0.5, 0.25), [[place[0], place[1]], [place[7], place[2]], [place[6], place[3]], [place[5], place[4]]])


## The body of a naga along [param path]: scales on the back, broad plates on the belly
## (the side facing [param inside], a point or a line's height ignored: the coil's axis),
## a crest of fins along the spine. [param thick] is a Callable(u) or a number.
static func serpent(b: Dictionary, path: Array, thick: Variant, back: Color, belly: Color, fin: Color, axis := Vector3.ZERO, fins := 12, sides := 7) -> void:
	var n := path.size() - 1
	var pts := []
	var cols := []
	var outs := []
	var spine := []
	for i in n + 1:
		var u := float(i) / n
		var at: Vector3 = path[i]
		var flow: Vector3 = ((path[mini(i + 1, n)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
		var out: Vector3 = at - axis
		out.y = 0.0 if absf(flow.y) < 0.9 else out.y
		out = (out - flow * out.dot(flow))
		out = out.normalized() if out.length() > 0.001 else flow.cross(Vector3.RIGHT).normalized()
		var side: Vector3 = flow.cross(out).normalized()
		var r: float = thick.call(u) if thick is Callable else thick
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var hint: PackedVector3Array = []
		for k in sides + 1:
			var a := TAU * k / sides
			var d: Vector3 = out * cos(a) + side * sin(a)
			line.append(at + d * r)
			hint.append(d)
			tint.append(belly if cos(a) < -0.45 else back.darkened(0.1 * absf(sin(a))))
		pts.append(line)
		cols.append(tint)
		outs.append(hint)
		spine.append([at, out, flow, r])
	sheet(b, pts, cols, outs, false, 0.8)
	for k in fins:
		var u := 0.1 + 0.86 * k / maxf(fins - 1, 1)
		var q: Array = spine[mini(int(u * n), n)]
		var r: float = q[3]
		var root: Vector3 = q[0] + (q[1] as Vector3) * r * 0.75
		var flow: Vector3 = q[2]
		var face := Basis(flow, q[1], flow.cross(q[1]))
		for s: float in [1.0, -1.0]:
			sheet(b, [[root + face * Vector3(r * 1.3, 0, 0), root + face * Vector3(-r * 1.1, 0, 0)], [root + face * Vector3(r * 0.5, r * 1.1, 0), root + face * Vector3(-r * 1.0, r * 0.8, 0)], [root + face * Vector3(-r * 1.5, r * 2.1, 0), root + face * Vector3(-r * 1.5, r * 2.05, 0)]], [[back, back], [fin, fin], [fin.lightened(0.25), fin.lightened(0.25)]], face.z * s)


## A naga's head looking along the basis' +z, crowned with a tall flame of a crest,
## [param s] about half its length. [param q]: hide, belly, horn (the crest's gold), fin, gem.
static func naga(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary) -> void:
	var hide: Color = q.hide
	var horn: Color = q.horn
	Drake.hull(b, at, basis, [[-0.55, 0.3, 0.26, 0.04, -0.2], [-0.15, 0.42, 0.42, 0.12, -0.16], [0.25, 0.36, 0.34, 0.1, -0.08], [0.6, 0.25, 0.2, 0.05, -0.05], [0.95, 0.22, 0.24, 0.06, -0.04], [1.14, 0.1, 0.14, 0.03, -0.02]], s, hide, q.belly)
	Drake.hull(b, at + basis * Vector3(0, -0.16, 0) * s, basis * Basis(Vector3.RIGHT, 0.42), [[-0.2, 0.28, 0.02, -0.04, -0.14], [0.4, 0.21, 0.0, -0.03, -0.12], [0.9, 0.1, 0.04, 0.0, -0.04]], s, hide.darkened(0.1), q.belly)
	# The crest: three flames, the middle one tallest, swept back.
	var up := basis * Basis(Vector3.UP, PI * 0.5)
	for f in [[0.1, 0.36, 1.5, 0.7, -0.5], [-0.3, 0.3, 1.1, 0.6, -1.0], [0.45, 0.28, 0.7, 0.42, -0.35]]:
		var o := {"both": true, "back": horn, "sway": -0.0, "edge": 0.07 * s, "bulge": 0.16, "rows": 5}
		petal(b, at + basis * Vector3(0, f[1], f[0]) * s, up * Basis(Vector3.BACK, -float(f[4])), float(f[2]) * s, float(f[3]) * s, "leaf", [q.fin, q.fin], horn, o)
	for side: float in [-1.0, 1.0]:
		gem(b, at + basis * Vector3(side * 0.34, 0.24, 0.3) * s, basis * Basis(Vector3.UP, side * 1.15) * Basis(Vector3.RIGHT, -0.3), Vector3(0.24, 0.17, 0.1) * s, q.gem, horn, "oval", 6)
		# Cheek fins and the curled beard of gold.
		for k in 2:
			petal(b, at + basis * Vector3(side * 0.34, 0.06 - 0.12 * k, -0.25) * s, basis * Basis(Vector3.UP, side * (PI * 0.5 + 0.5)) * Basis(Vector3.BACK, side * (1.0 + 0.45 * k)), (0.85 - 0.2 * k) * s, 0.36 * s, "leaf", [hide, q.fin], horn, {"both": true, "back": horn, "edge": 0.05 * s, "rows": 4})
		beam(b, at + basis * Vector3(side * 0.12, -0.06, 0.98) * s, basis * Basis(Vector3.UP, side * 1.2), PI, 0.0, 0.2 * s, 0.09 * s, Color("fffaf0"))


## A spiral of points climbing the y axis from [param y0] to [param y1], [param r] out (a
## Vector2: at the foot and at the top), [param turns] round, starting at [param a0].
static func coil(y0: float, y1: float, r: Vector2, turns: float, a0 := 0.0, n := 36) -> Array:
	var out := []
	for i in n + 1:
		var u := float(i) / n
		var a := a0 + TAU * turns * u
		var wide := lerpf(r.x, r.y, u)
		out.append(Vector3(sin(a) * wide, lerpf(y0, y1, u), cos(a) * wide))
	return out


# --- The stage: hats, frills, music -------------------------------------------------------

## A hat's brim round the basis' y axis from a crown [param r0] wide: [param reach] and
## [param lift] (Callable(radians, 0 in front)) say how far it goes out and turns up.
## [param top] is its upper cloth, [param under] the side a turned-up flap shows.
static func brim(b: Dictionary, at: Vector3, basis: Basis, r0: Vector2, reach: Callable, lift: Callable, top: Color, under: Color, trim: Color, n := 28, band := 0.012, curve := 1.7) -> void:
	for face: float in [1.0, -1.0]:
		var pts := []
		var cols := []
		var outs := []
		var laid := []
		for row in ([[0.0, 0], [0.4, 0], [0.75, 0], [-2.0, 0], [-2.0, 1], [-1.0, 2], [1.0, 1]] if face > 0.0 else [[0.0, 0], [0.4, 0], [0.75, 0], [-2.0, 0], [-2.0, 1], [1.0, 1]]):
			var line: PackedVector3Array = []
			var tint: PackedColorArray = []
			var hint: PackedVector3Array = []
			var weft: PackedVector2Array = []
			for k in n + 1:
				var a := TAU * k / n
				var out: float = reach.call(a)
				var up: float = lift.call(a)
				var long := maxf(Vector2(out, up).length(), 0.001)
				var u: float = row[0]
				if u < 0.0:
					u = 1.0 + (u + (1.0 if u == -2.0 else 0.5)) * minf(band / long, 0.4)
				var d := Vector3(sin(a), 0, cos(a))
				var h := up * pow(u, curve) + 0.0
				# (The two faces lie a hair apart, along their own normal.)
				var slope := Vector2(out, up * curve * pow(maxf(u, 0.05), curve - 1.0)).normalized()
				var gap := face * 0.0022 * (1.0 - pow(u, 6.0))
				line.append(at + basis * (Vector3(d.x * (r0.x + out * u - slope.y * gap), h + slope.x * gap, d.z * (r0.y + out * u - slope.y * gap))))
				hint.append(basis * (Vector3.UP - d * 0.6) * face)
				weft.append(Vector2(a * (r0.x + 0.05), long * u))
				var tone: Color = (top if face > 0.0 else under).darkened(0.14 * (1.0 - u))
				tint.append(tone if int(row[1]) == 0 else trim.lightened(0.12 if int(row[1]) == 2 else 0.0))
			pts.append(line)
			cols.append(tint)
			outs.append(hint)
			laid.append(weft)
		sheet(b, pts, cols, outs, false, 1.0, Vector2.ZERO, laid)


## A gathered frill round the basis' y axis: jabots, cuffs, ruffs, flounces.
static func frill(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, out: float, fall: float, waves: int, cloth: Color, trim: Variant = null, from := -180.0, to := 180.0, o := {}) -> void:
	var set := {"from": from, "to": to, "n": waves * 3, "steps": 2, "folds": float(waves), "deep": float(o.get("deep", 0.13)), "gather": 0.35, "trim": trim, "band": 0.006, "side": 0.0, "shade": 0.26, "lining": cloth.darkened(0.25) if o.get("back", true) else null}
	set.merge(o, true)
	robe(b, at, basis, [Vector4(0.0, r.x, r.y, 0), Vector4(-fall * 0.4, r.x + out * 0.7, r.y + out * 0.7, 0), Vector4(-fall, r.x + out, r.y + out, 0)], [cloth.darkened(0.06), cloth, cloth.lightened(0.04)], set)


## A gold note [param s] high standing on [param at], [param twin]: two under one beam.
static func note(b: Dictionary, at: Vector3, basis: Basis, s: float, metal: Color, twin := false) -> void:
	var span := s * 0.6
	var tops := []
	for k in (2 if twin else 1):
		var foot := at + basis * Vector3((k - 0.5) * span if twin else 0.0, k * s * 0.1, 0)
		plaque(b, foot, basis * Basis(Vector3.BACK, 0.42), round_line(s * 0.23, s * 0.165, 8), metal, null, s * 0.045, 0.8, true)
		var stem := foot + basis * Vector3(s * 0.185, s * 0.05, 0)
		var top := stem + basis * Vector3(0, s * 0.8, 0)
		Tailor.horn(b, [stem, top], [s * 0.036, s * 0.034], [metal, metal.lightened(0.1)], false, 4)
		tops.append(top)
	if twin:
		var beam_basis := basis * Basis(Vector3.BACK, atan2(0.1, 0.6))
		K.board(b, (tops[0] + tops[1]) * 0.5 - basis.y * s * 0.05, beam_basis, [Vector2(-span * 0.56, s * 0.08), Vector2(span * 0.56, s * 0.08), Vector2(span * 0.56, -s * 0.08), Vector2(-span * 0.56, -s * 0.08)], [[1.0, 0.0, metal.darkened(0.08)], [0.8, s * 0.04, metal.lightened(0.14)], [0.0, s * 0.04, metal]])
		K.board(b, (tops[0] + tops[1]) * 0.5 - basis.y * s * 0.05, basis * Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -atan2(0.1, 0.6)), [Vector2(-span * 0.56, s * 0.08), Vector2(span * 0.56, s * 0.08), Vector2(span * 0.56, -s * 0.08), Vector2(-span * 0.56, -s * 0.08)], [[1.0, 0.0, metal.darkened(0.08)], [0.8, s * 0.04, metal.lightened(0.14)], [0.0, s * 0.04, metal]])
	else:
		petal(b, tops[0] + basis * Vector3(-s * 0.02, s * 0.02, 0), basis * Basis(Vector3.BACK, -2.35), s * 0.5, s * 0.2, "leaf", [metal, metal.lightened(0.12)], null, {"both": true, "back": metal, "sway": s * 0.2, "rows": 4})


## The treble clef, [param s] from its middle to its top.
static func clef(b: Dictionary, at: Vector3, basis: Basis, s: float, metal: Color, stone: Variant = null) -> void:
	var line := []
	for q in [Vector2(0.02, -0.34), Vector2(-0.18, -0.2), Vector2(-0.08, 0.02), Vector2(0.18, 0.0), Vector2(0.32, -0.24), Vector2(0.2, -0.52), Vector2(-0.08, -0.58), Vector2(-0.38, -0.4), Vector2(-0.42, -0.06), Vector2(-0.2, 0.26), Vector2(0.1, 0.52), Vector2(0.22, 0.8), Vector2(0.1, 1.04), Vector2(-0.06, 0.84), Vector2(-0.04, 0.42), Vector2(0.08, -0.3), Vector2(0.14, -0.86), Vector2(-0.02, -1.08), Vector2(-0.2, -0.98)]:
		line.append(q * s)
	scroll(b, at, basis, line, s * 0.085, metal, true, 2, 4)
	if stone is Color:
		gem(b, at + basis * Vector3(0.03 * s, -0.26 * s, s * 0.06), basis, Vector3(s * 0.26, s * 0.26, s * 0.12), stone, metal)


## A lyre [param s] high round its middle: two curling arms, a yoke, strings of light.
static func lyre(b: Dictionary, at: Vector3, basis: Basis, s: float, metal: Color, stone: Color, light: Color, strings := 4, thick := 0.05) -> void:
	var fine := s > 0.13
	for side: float in [-1.0, 1.0]:
		scroll(b, at, basis, [Vector2(side * 0.04, -0.46) * s, Vector2(side * 0.34, -0.34) * s, Vector2(side * 0.42, -0.02) * s, Vector2(side * 0.26, 0.26) * s, Vector2(side * 0.36, 0.5) * s, Vector2(side * 0.56, 0.46) * s, Vector2(side * 0.52, 0.3) * s], s * thick, metal, fine, 2 if fine else 1, 5 if fine else 4)
	Tailor.horn(b, [at + basis * Vector3(-0.32 * s, 0.27 * s, 0), at + basis * Vector3(0.32 * s, 0.27 * s, 0)], [s * thick * 0.62, s * thick * 0.62], [metal.lightened(0.1), metal], false, 4)
	for k in strings:
		var x := ((k + 0.5) / strings - 0.5) * 0.4 * s
		Tailor.horn(b, [at + basis * Vector3(x * 0.8, -0.38 * s, 0), at + basis * Vector3(x, 0.27 * s, 0)], [s * 0.011, s * 0.011], [light, light], true, 3)
	gem(b, at + basis * Vector3(0, -0.42 * s, s * 0.04), basis, Vector3(0.2, 0.2, 0.09) * s, stone, metal)


## Piano keys round a disc: an arc of pearl keys between two gold rims with the dark
## ones laid on them.
static func keys(b: Dictionary, at: Vector3, basis: Basis, r0: float, r1: float, from: float, to: float, n: int, white: Color, black: Color, metal: Color, lone := 0) -> void:
	for face: float in [1.0, -1.0]:
		var pts := []
		var cols := []
		for e in 3:
			var line: PackedVector3Array = []
			var tint: PackedColorArray = []
			for k in n * 3 + 1:
				var key := k / 3
				var a := deg_to_rad(lerpf(from, to, (key + [0.0, 0.84, 0.92][k % 3]) / n if k < n * 3 else 1.0))
				var r: float = [r0, r0 + (r1 - r0) * 0.92, r1][e]
				line.append(at + basis * Vector3(sin(a) * r, cos(a) * r, face * ([0.004, 0.006, 0.0][e])))
				tint.append(white.darkened(0.45) if k % 3 == 2 else white)
			pts.append(line)
			cols.append(tint)
		sheet(b, pts, cols, basis * Vector3(0, 0, face))
		for k in n:
			# (Two and three between the whites, as on the instrument.)
			if k == 0 or (k + lone) % 7 in [0, 3]:
				continue
			var a := deg_to_rad(lerpf(from, to, float(k) / n))
			var half := deg_to_rad(absf(to - from) / n) * 0.3
			var line := []
			for q in [Vector2(-half, 1.0), Vector2(half, 1.0), Vector2(half, 0.42), Vector2(-half, 0.42)]:
				var r := lerpf(r0, r1, q.y)
				line.append(Vector2(sin(a + q.x) * r * face, cos(a + q.x) * r))
			var turned := basis if face > 0.0 else basis * Basis(Vector3.UP, PI)
			var hub := Vector2(sin(a) * face, cos(a)) * lerpf(r0, r1, 0.7)
			K.board(b, at + turned * Vector3(0, 0, 0.005), turned, line, [[1.0, 0.0, black.darkened(0.2)], [0.8, 0.007, black.lightened(0.1)], [0.0, 0.007, black]], hub)
	hoop(b, at, basis, r0, 0.009, metal, from, to, maxi(10, int(n * 1.3)))
	hoop(b, at, basis, r1, 0.009, metal, from, to, maxi(10, int(n * 1.3)))
