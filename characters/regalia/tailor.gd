class_name Tailor
extends RefCounted
## The cloth and metal every class's regalia and arms are cut from: smooth-shaded sheets,
## panels, plates, capes, horns, crowns and jewels, drawn into StarGearArt's builder
## ([param b]: a solid and a glow surface with vertex colours, one mesh a piece).
## [param basis]: x across, y up, z out of the body. Colour rows run from the top down.


## A sheet through a grid of points (rows of equal length), smooth-shaded, coloured by
## [param cols] (the same grid), its lit side away from [param inside].
static func sheet(b: Dictionary, pts: Array, cols: Array, inside: Vector3, glow := false) -> void:
	var rows := pts.size()
	var n: int = pts[0].size()
	var normals := []
	for i in rows:
		var line := []
		for j in n:
			var across: Vector3 = pts[i][mini(j + 1, n - 1)] - pts[i][maxi(j - 1, 0)]
			var down: Vector3 = pts[mini(i + 1, rows - 1)][j] - pts[maxi(i - 1, 0)][j]
			var normal := across.cross(down)
			if normal.length_squared() < 1.0e-14:
				normal = pts[i][j] - inside
			normal = normal.normalized()
			line.append(normal if normal.dot(pts[i][j] - inside) >= 0.0 else -normal)
		normals.append(line)
	var cloth: Array = measure(pts) if not glow and b.get("uv", false) else []
	weave(b, pts, cols, normals, glow, cloth, 1.0e-14, false)
	if not cloth.is_empty():
		(b.solid as SurfaceTool).set_uv(Vector2.ZERO)


## The cloth of a sheet laid flat, for its weave (GearFinish): metres from the middle column
## across and from the top row down.
static func measure(pts: Array) -> Array:
	var n: int = pts[0].size()
	var mid := n / 2
	var out := []
	for i in pts.size():
		var line: PackedVector2Array = []
		line.resize(n)
		var down: float = 0.0 if i == 0 else (out[i - 1][mid] as Vector2).y + (pts[i][mid] as Vector3).distance_to(pts[i - 1][mid])
		var x := 0.0
		line[mid] = Vector2(0, down)
		for j in range(mid + 1, n):
			x += (pts[i][j] as Vector3).distance_to(pts[i][j - 1])
			line[j] = Vector2(x, down)
		x = 0.0
		for j in range(mid - 1, -1, -1):
			x -= (pts[i][j] as Vector3).distance_to(pts[i][j + 1])
			line[j] = Vector2(x, down)
		out.append(line)
	return out


## The triangles of a grid of points, two a cell, each clockwise seen from its lit side (the
## material turns the normal of a back face): the side its first corner's normal looks to, or
## with [param by_all] its three corners' together. One thinner than [param thin] is left out.
static func weave(b: Dictionary, pts: Array, cols: Array, normals: Array, glow: bool, cloth: Array, thin: float, by_all: bool) -> void:
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	var n: int = pts[0].size()
	var clad := not cloth.is_empty()
	var made := 0
	var uq := Vector2.ZERO
	var ur := Vector2.ZERO
	for i in pts.size() - 1:
		var pa: Variant = pts[i]
		var pb: Variant = pts[i + 1]
		var na: Variant = normals[i]
		var nb: Variant = normals[i + 1]
		var ca: Variant = cols[i]
		var cb: Variant = cols[i + 1]
		for j in n - 1:
			var p0: Vector3 = pa[j]
			var n0: Vector3 = na[j]
			var c0: Color = ca[j]
			# The cell's far corner is in both its triangles.
			var p2: Vector3 = pb[j + 1]
			var n2: Vector3 = nb[j + 1]
			var c2: Color = cb[j + 1]
			for second in 2:
				var q: Vector3 = p2 if second == 1 else pa[j + 1]
				var r: Vector3 = pb[j] if second == 1 else p2
				var flat := (q - p0).cross(r - p0)
				if flat.length_squared() < thin:
					continue
				var nq: Vector3 = n2 if second == 1 else na[j + 1]
				var nr: Vector3 = nb[j] if second == 1 else n2
				var cq: Color = c2 if second == 1 else ca[j + 1]
				var cr: Color = cb[j] if second == 1 else c2
				if clad:
					uq = cloth[i + 1][j + 1] if second == 1 else cloth[i][j + 1]
					ur = cloth[i + 1][j] if second == 1 else cloth[i + 1][j + 1]
					st.set_uv(cloth[i][j])
				st.set_color(c0)
				st.set_normal(n0)
				st.add_vertex(p0)
				if flat.dot(n0 + nq + nr if by_all else n0) > 0.0:
					if clad:
						st.set_uv(ur)
					st.set_color(cr)
					st.set_normal(nr)
					st.add_vertex(r)
					if clad:
						st.set_uv(uq)
					st.set_color(cq)
					st.set_normal(nq)
					st.add_vertex(q)
				else:
					if clad:
						st.set_uv(uq)
					st.set_color(cq)
					st.set_normal(nq)
					st.add_vertex(q)
					if clad:
						st.set_uv(ur)
					st.set_color(cr)
					st.set_normal(nr)
					st.add_vertex(r)
				made += 3
	b[layer + "_count"] += made


## [param u] 0..1 along a list of colours.
static func shade(ramp: Array, u: float) -> Color:
	if ramp.size() == 1:
		return ramp[0]
	var f := clampf(u, 0.0, 1.0) * (ramp.size() - 1)
	var i := mini(int(f), ramp.size() - 2)
	return (ramp[i] as Color).lerp(ramp[i + 1], f - i)


## Half the width of a cut at [param u] down it, of a unit width.
static func cut(shape: String, u: float) -> float:
	match shape:
		"round": return 0.5 * (lerpf(0.72, 1.0, u / 0.6) if u < 0.6 else sqrt(maxf(0.0, 1.0 - pow((u - 0.6) / 0.4, 2.0))))
		"point": return 0.5 * (lerpf(0.72, 1.0, u / 0.62) if u < 0.62 else lerpf(1.0, 0.0, (u - 0.62) / 0.38))
		"leaf": return 0.5 * sin(PI * clampf(0.12 + u * 0.88, 0.0, 1.0))
		"flame": return 0.5 * (lerpf(0.75, 1.0, u / 0.4) if u < 0.4 else lerpf(1.0, 0.0, pow((u - 0.4) / 0.6, 1.4)))
		"shield": return 0.5 * (1.0 if u < 0.45 else cos((u - 0.45) / 0.55 * PI * 0.5))
	return 0.5 * lerpf(0.72, 1.0, u)


## A panel hanging from [param at]: skirt leaves, tassets, coat tails, scale plates, banners.
## [param ramp] colours it from the top down, [param rim] trims it by [param edge];
## [param kick] flares the hem outward, [param bulge] rounds it across, [param ridge]
## raises a crease down the middle, [param sway] curls it sideways.
static func panel(b: Dictionary, at: Vector3, basis: Basis, length: float, width: float, ramp: Array, rim: Variant = null, shape := "round", kick := 0.03, bulge := 0.13, ridge := 0.0, sway := 0.0, edge := 0.006, glow := false, rows := 8) -> void:
	var u_of := func(i: int) -> float: return sin(PI * 0.5 * float(i) / rows) if shape in ["round", "shield"] else float(i) / rows
	var across := [-1.0, -0.55, 0.0, 0.55, 1.0]
	var pts := []
	var cols := []
	var border := []
	for i in rows + 1:
		var u: float = u_of.call(i)
		var half := cut(shape, u) * width
		var line := []
		var tint := []
		var out := kick * u * u
		var side := sway * u * u
		for x in across:
			line.append(at + basis * Vector3(x * half + side, -length * u, out + width * bulge * (1.0 - x * x) * sin(PI * minf(0.12 + u, 1.0)) + (ridge if x == 0.0 else 0.0)))
			tint.append(shade(ramp, u).darkened(0.07 * absf(x)))
		pts.append(line)
		cols.append(tint)
		border.append([at + basis * Vector3(-half - edge + side, -length * u - edge * u, out - 0.001), at + basis * Vector3(half + edge + side, -length * u - edge * u, out - 0.001)])
	var inside := at + basis * Vector3(0, -length * 0.4, -1.0)
	sheet(b, pts, cols, inside, glow)
	if rim is Color and edge > 0.0:
		for s in 2:
			var strip := []
			var rims := []
			for i in rows + 1:
				strip.append([pts[i][0 if s == 0 else 4], border[i][s]])
				rims.append([rim, rim])
			sheet(b, strip, rims, inside)


## A curved armour plate on a ball round [param at]: a pauldron's lame, a breastplate, a
## greave, a helm's bowl. It covers [param lon] degrees either side of the basis' +z and
## runs from latitude [param top] down to [param low] (degrees, 90 is +y), on the radii
## [param r]; [param dip] draws its lower edge to a point (negative: arches it).
static func plate(b: Dictionary, at: Vector3, basis: Basis, r: Vector3, lon: float, top: float, low: float, ramp: Array, rim: Variant = null, dip := 0.0, ridge := 0.0, edge := 0.18, flare := 0.0, glow := false, cols_n := 8, rows := 5) -> void:
	var spot := func(j: float, u: float, lift: float) -> Vector3:
		var x := j * 2.0 - 1.0
		var lat := deg_to_rad(lerpf(top, low - dip * (1.0 - absf(x)), u))
		var a := deg_to_rad(x * lon)
		var out := 1.0 + lift + flare * u * u + ridge * maxf(0.0, 1.0 - absf(x) * 5.0)
		return at + basis * (Vector3(sin(a) * cos(lat), sin(lat), cos(a) * cos(lat)) * r * out)
	var pts := []
	var cols := []
	for i in rows + 1:
		var u := float(i) / rows
		var line := []
		var tint := []
		for j in cols_n + 1:
			line.append(spot.call(float(j) / cols_n, u, 0.0))
			tint.append(shade(ramp, u).darkened(0.1 * absf(float(j) / cols_n * 2.0 - 1.0)))
		pts.append(line)
		cols.append(tint)
	sheet(b, pts, cols, at, glow)
	if rim is Color:
		var strip := []
		var rims := []
		for u in [1.0 - edge, 1.0 - edge * 0.45, 1.01]:
			var line := []
			var tint := []
			for j in cols_n + 1:
				line.append(spot.call(float(j) / cols_n, u, 0.05 if u < 1.0 and u > 1.0 - edge * 0.9 else 0.015))
				tint.append(rim)
			strip.append(line)
			rims.append(tint)
		sheet(b, strip, rims, at)


## A cloth falling from [param at] with [param folds] soft folds, [param top] wide at the
## shoulders and [param hem] wide at its foot; [param back] pushes the hem out along +z.
## [param cutting]: "straight", "round", "swallow" (two tails) or "torn" (points).
static func cape(b: Dictionary, at: Vector3, basis: Basis, length: float, top: float, hem: float, ramp: Array, rim: Variant = null, folds := 5, back := 0.08, cutting := "round", deep := 0.012, glow := false) -> void:
	var n := folds * 4
	var rows := 8
	var pts := []
	var cols := []
	var strip := []
	var rims := []
	for i in rows + 1:
		var u := float(i) / rows
		var line := []
		var tint := []
		for j in n + 1:
			var x := float(j) / n * 2.0 - 1.0
			var long := 1.0
			match cutting:
				"round": long = 1.0 - 0.16 * x * x
				"swallow": long = 0.72 + 0.28 * sin(PI * absf(x))
				"torn": long = 1.0 - 0.12 * absf(sin(PI * folds * 0.5 * (x + 1.0)))
			var fold := cos(PI * folds * (x + 1.0)) * deep * (0.35 + u)
			line.append(at + basis * Vector3(x * 0.5 * lerpf(top, hem, pow(u, 0.8)), -length * u * long, back * u * u - 0.35 * top * x * x * (1.0 - 0.5 * u) + fold))
			tint.append(shade(ramp, u).darkened(0.1 - 0.1 * fold / (deep * 1.35)))
		pts.append(line)
		cols.append(tint)
	var inside := at + basis * Vector3(0, -length * 0.5, -1.0)
	sheet(b, pts, cols, inside, glow)
	if rim is Color:
		for u in 2:
			var line := []
			var tint := []
			for j in n + 1:
				var foot: Vector3 = pts[rows][j]
				var above: Vector3 = pts[rows - 1][j]
				line.append(foot.lerp(above, 0.34 if u == 0 else -0.05) + basis * Vector3(0, 0, 0.003))
				tint.append(rim)
			strip.append(line)
			rims.append(tint)
		sheet(b, strip, rims, inside)


## A round tapering tube along [param path] ([param radii]: one a point), coloured from its
## root to its tip: horns, tails, staff shafts, tendrils, handles.
static func horn(b: Dictionary, path: Array, radii: Array, ramp: Array, glow := false, sides := 7) -> void:
	var up := Vector3.UP
	var first: Vector3 = (path[1] - path[0]).normalized()
	if absf(first.dot(up)) > 0.9:
		up = Vector3.BACK
	var pts := []
	var cols := []
	for i in path.size():
		var along: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var x := along.cross(up).normalized()
		up = x.cross(along).normalized()
		var line := []
		var tint := []
		for k in sides + 1:
			var a := TAU * k / sides
			line.append(path[i] + (x * cos(a) + up * sin(a)) * maxf(radii[i], 0.0004))
			tint.append(shade(ramp, float(i) / (path.size() - 1)))
		pts.append(line)
		cols.append(tint)
	# Each stretch turns its lit side from its own middle.
	for i in path.size() - 1:
		sheet(b, [pts[i], pts[i + 1]], [cols[i], cols[i + 1]], ((path[i] as Vector3) + path[i + 1]) * 0.5, glow)


## A smooth curve through [param points] (Catmull-Rom), [param steps] pieces a stretch.
static func curve(points: Array, steps := 5) -> Array:
	var out := []
	for i in points.size() - 1:
		var p0: Vector3 = points[maxi(i - 1, 0)]
		var p3: Vector3 = points[mini(i + 2, points.size() - 1)]
		for k in steps:
			out.append((points[i] as Vector3).cubic_interpolate(points[i + 1], p0, p3, float(k) / steps))
	out.append(points[-1])
	return out


## A body of revolution round the basis' y axis: [param profile] holds Vector2(radius, y)
## from the top down. Pommels, vases, bells, lantern caps, helm bowls, hammer necks.
static func turn(b: Dictionary, at: Vector3, basis: Basis, profile: Array, ramp: Array, sides := 12, glow := false) -> void:
	for i in profile.size() - 1:
		var pts := [[], []]
		var cols := [[], []]
		for k in sides + 1:
			var a := TAU * k / sides
			for e in 2:
				var q: Vector2 = profile[i + e]
				pts[e].append(at + basis * Vector3(sin(a) * q.x, q.y, cos(a) * q.x))
				cols[e].append(shade(ramp, float(i + e) / (profile.size() - 1)))
		var y := ((profile[i] as Vector2).y + (profile[i + 1] as Vector2).y) * 0.5
		var tilt := ((profile[i + 1] as Vector2).x - (profile[i] as Vector2).x)
		sheet(b, pts, cols, at + basis * Vector3(0, y - tilt, 0), glow)


## A cut stone facing +z, [param size] wide, high and deep, in a claw setting of
## [param metal] (null: none). [param shape]: "drop", "oval", "square" or "star".
static func jewel(b: Dictionary, at: Vector3, basis: Basis, size: Vector3, color: Color, metal: Variant = null, shape := "oval") -> void:
	var n := {"drop": 9, "oval": 8, "square": 4, "star": 10}.get(shape, 8) as int
	var spot := func(k: int, s: float, z: float) -> Vector3:
		var a := TAU * k / n + (PI * 0.25 if shape == "square" else 0.0)
		var r := s * (0.5 if shape != "star" or k % 2 == 0 else 0.26)
		var y := cos(a) * r
		if shape == "drop" and y > 0.0:
			y *= 1.5
		return at + basis * Vector3(sin(a) * r * size.x * (0.8 if shape == "drop" and k == 0 else 1.0), y * size.y, z * size.z)
	for k in n:
		var bright := color.lightened(0.45) if k in [0, n - 1, 1] else (color.lightened(0.15) if k % 2 == 0 else color.darkened(0.12))
		sheet(b, [[spot.call(k, 0.5, 1.0), spot.call(k + 1, 0.5, 1.0)], [spot.call(k, 1.0, 0.3), spot.call(k + 1, 1.0, 0.3)]], [[bright, bright], [bright.darkened(0.1), bright.darkened(0.1)]], at - basis.z, true)
		sheet(b, [[at + basis * Vector3(0, 0, size.z), at + basis * Vector3(0, 0, size.z)], [spot.call(k, 0.5, 1.0), spot.call(k + 1, 0.5, 1.0)]], [[color.lightened(0.3), color.lightened(0.3)], [color, color]], at - basis.z, true)
		if metal is Color:
			sheet(b, [[spot.call(k, 1.0, 0.45), spot.call(k + 1, 1.0, 0.45)], [spot.call(k, 1.34, 0.0), spot.call(k + 1, 1.34, 0.0)]], [[metal, metal], [(metal as Color).darkened(0.18), (metal as Color).darkened(0.18)]], at - basis.z)


## A crown: a band of radius [param r] (x, z) at [param at] with [param n] leaves standing
## on it between the angles [param from] and [param to] (degrees, 0 is the brow), the
## tallest in front; [param lean] tips them outward.
static func crown(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, band: float, n: int, height: float, metal: Color, inlay: Color, shape := "point", from := -180.0, to := 180.0, lean := 0.02) -> void:
	var steps := 20
	var pts := [[], [], []]
	var cols := [[], [], []]
	for k in steps + 1:
		var a := deg_to_rad(lerpf(from, to, float(k) / steps))
		for e in 3:
			var out := [1.0, 1.035, 1.0][e] as float
			pts[e].append(at + basis * Vector3(sin(a) * r.x * out, band * (0.5 - 0.5 * e), cos(a) * r.y * out))
			cols[e].append([metal.lightened(0.15), metal, metal.darkened(0.15)][e])
	sheet(b, pts, cols, at)
	for k in n:
		var deg := lerpf(from, to, (k + 0.5) / n)
		var a := deg_to_rad(deg)
		var tall := height * (0.62 + 0.38 * cos(a))
		var out := basis * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI)
		# Panels hang down; turned over they stand up.
		var root := at + basis * Vector3(sin(a) * r.x, band * 0.4, cos(a) * r.y)
		var turned := Basis(-out.x, out.y, -out.z)
		panel(b, root, turned, tall, tall * 0.55, [metal, metal.lightened(0.12)], metal.lightened(0.3), shape, lean, 0.1, 0.0, 0.0, tall * 0.05)
		panel(b, root + turned * Vector3(0, -tall * 0.12, tall * 0.06), turned, tall * 0.62, tall * 0.26, [inlay, inlay.lightened(0.3)], null, shape, lean * 0.6, 0.1)


## A bird's or spirit's wing of [param n] feathers fanned from [param at] towards the
## basis' +x: shoulder wings, helm wings, guard wings.
static func wing(b: Dictionary, at: Vector3, basis: Basis, length: float, n: int, ramp: Array, rim: Variant = null, from := 75.0, to := -10.0, glow := false) -> void:
	for k in n:
		var u := float(k) / maxi(n - 1, 1)
		var a := deg_to_rad(lerpf(from, to, u))
		var dir := Vector3(cos(a), sin(a), 0)
		var turned := basis * Basis(Vector3(-dir.y, dir.x, 0), -dir, Vector3.BACK)
		var long := length * (1.0 - 0.5 * u)
		panel(b, at + basis * Vector3(0, -u * length * 0.12, u * length * 0.05), turned, long, long * 0.26, ramp, rim, "leaf", 0.0, 0.1, 0.0, 0.0, length * 0.014, glow, 5)
