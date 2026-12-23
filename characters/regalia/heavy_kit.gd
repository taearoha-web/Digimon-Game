extends RefCounted
## The plate-smith's tools of the heavy classes (warrior, defender, lancer), on top of
## Tailor: fitted shells of plate, bordered cloaks, bevelled blades, domed boards for
## shields and medallions, and tufts of fur, flame or fin. All drawn into StarGearArt's
## builder [param b]. basis: x across, y up, z out.


## How high up the whole ladder a rank stands: 0-9 the plain tiers, 10-13 the stars,
## 14 divine, 15 set, 16 dragon, 17 sky, 18 heaven, 19 Chatur.
static func grade(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return rank - Regalia.PLAIN
	return [10, 11, 12, 13, 15, 17, 18, 19, 14, 16][rank]


## A value for a grade out of steps [[from grade, value], ...], the last one reached.
static func step(g: int, steps: Array) -> Variant:
	var out: Variant = steps[0][1]
	for s in steps:
		if g >= int(s[0]):
			out = s[1]
	return out


## A sheet through a grid of points, smooth-shaded, its lit side along [param out]: one
## direction, or a direction for every point (rows like the points').
static func grid(b: Dictionary, pts: Array, cols: Array, out: Variant, glow := false) -> void:
	var rows := pts.size()
	var n: int = pts[0].size()
	var normals := []
	for i in rows:
		var line := []
		for j in n:
			var hint: Vector3 = out if out is Vector3 else out[i][j]
			var across: Vector3 = pts[i][mini(j + 1, n - 1)] - pts[i][maxi(j - 1, 0)]
			var down: Vector3 = pts[mini(i + 1, rows - 1)][j] - pts[maxi(i - 1, 0)][j]
			var normal := across.cross(down)
			if normal.length_squared() < 1.0e-16:
				normal = hint
			normal = normal.normalized()
			line.append(normal if normal.dot(hint) >= 0.0 else -normal)
		normals.append(line)
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	var cloth: Array = Tailor.measure(pts) if not glow and b.get("uv", false) else []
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
						st.set_uv(cloth[k[0]][k[1]])
					st.add_vertex(pts[k[0]][k[1]])
				b[layer + "_count"] += 3
	if not cloth.is_empty():
		st.set_uv(Vector2.ZERO)


## A shell of plate or cloth round the body: [param rows] hold Vector4(y, radius x, radius
## z, centre z) from the top down, [param cols] a colour a row (two rows at one height make
## a clean edge between colours), between the angles [param from] and [param to] (degrees,
## 0 in front). [param lumps]: [deg, y, spread deg, spread y, height] raised (or sunk)
## spots, mirrored left and right. [param hem]: Callable(deg) -> how far the foot drops.
static func shell(b: Dictionary, at: Vector3, basis: Basis, rows: Array, cols: Array, from := -180.0, to := 180.0, n := 16, lumps := [], hem := Callable(), glow := false) -> void:
	var pts := []
	var tints := []
	var outs := []
	for i in rows.size():
		var q: Vector4 = rows[i]
		var line := []
		var tint := []
		var out := []
		for j in n + 1:
			var deg := lerpf(from, to, float(j) / n)
			var a := deg_to_rad(deg)
			var off := 0.0
			for l in lumps:
				var d := (absf(deg) - float(l[0])) / float(l[2])
				var e := (q.x - float(l[1])) / float(l[3])
				off += float(l[4]) * exp(-d * d - e * e)
			var y := q.x
			if hem.is_valid():
				var u: float = (rows[0].x - q.x) / maxf(rows[0].x - rows[-1].x, 0.0001)
				y -= float(hem.call(deg)) * u * u * u
			line.append(at + basis * Vector3(sin(a) * (q.y + off), y, cos(a) * (q.z + off) + q.w))
			tint.append((cols[i] as Color).darkened(0.12 * absf(sin(a)) * absf(sin(a))))
			out.append(basis * Vector3(sin(a), 0.0, cos(a)))
		pts.append(line)
		tints.append(tint)
		outs.append(out)
	grid(b, pts, tints, outs, glow)


## Both halves of an outline from its right half (from the top point down to the foot),
## smoothed when [param steps] > 0.
static func outline(half: Array, steps := 0) -> Array:
	var right := []
	for p in half:
		right.append(Vector3(p.x, p.y, 0))
	if steps > 0:
		right = Tailor.curve(right, steps)
	var out := []
	for p in right:
		out.append(Vector2(p.x, p.y))
	for i in range(right.size() - 1, -1, -1):
		if absf(right[i].x) > 0.0001 or (i > 0 and i < right.size() - 1):
			out.append(Vector2(-right[i].x, right[i].y))
	return out


## A domed board on an outline: a shield, a breast medallion, a buckle. [param layers] run
## from the rim inward: [scale of the outline, z, colour]. [param middle] is what the
## outline shrinks to.
static func board(b: Dictionary, at: Vector3, basis: Basis, line: Array, layers: Array, middle := Vector2.ZERO, glow := false) -> void:
	var pts := []
	var cols := []
	var outs := []
	for l in layers:
		var row := []
		var tint := []
		var out := []
		for k in line.size() + 1:
			var p: Vector2 = line[k % line.size()]
			var q := middle + (p - middle) * float(l[0])
			row.append(at + basis * Vector3(q.x, q.y, float(l[1])))
			tint.append(l[2] if p.x < 0.0 else (l[2] as Color).darkened(0.07))
			out.append(basis * Vector3(0, 0, 1))
		pts.append(row)
		cols.append(tint)
		outs.append(out)
	grid(b, pts, cols, outs, glow)


## A bevelled blade lying in XY: [param rows] of [y, left x, right x, thickness] from the
## hilt to the point; [param edge] the honed border ([param hone] of the half width),
## [param flat] the flats, [param core] a fuller [param full] wide (glowing if [param lit]).
static func blade(b: Dictionary, at: Vector3, basis: Basis, rows: Array, edge: Color, flat: Color, core: Color, lit := true, hone := 0.3, full := 0.16) -> void:
	for face in [1.0, -1.0]:
		var outs: Vector3 = basis * Vector3(0, 0, face)
		var strips := [[], [], [], [], []]
		for r in rows:
			var y: float = r[0]
			var l: float = r[1]
			var w: float = float(r[2]) - l
			var t: float = float(r[3]) * face
			var h := hone * 0.5
			var f := full * 0.5
			var x := [l, l + w * h, l + w * (0.5 - f), l + w * (0.5 + f), l + w * (1.0 - h), l + w]
			var z := [0.0, t * 0.72, t, t, t * 0.72, 0.0]
			for s in 5:
				strips[s].append([at + basis * Vector3(x[s], y, z[s]), at + basis * Vector3(x[s + 1], y, z[s + 1])])
		for s in 5:
			var cols := []
			for i in rows.size():
				var u := float(i) / (rows.size() - 1)
				var c: Color = [edge, flat, core, flat.darkened(0.16), edge.darkened(0.12)][s]
				c = c.lerp(edge, 0.35 * u) if s in [1, 3] else c
				cols.append([c, c])
			grid(b, strips[s], cols, outs + basis * Vector3([-0.8, -0.25, 0.0, 0.25, 0.8][s], 0, 0), lit and s == 2)


## A pointed tuft (fur, flame, fin, thorn): out from [param at] along [param dir], its face
## to [param normal], creased down its middle, bending sideways by [param curl] and up the
## normal by [param lift].
static func tuft(b: Dictionary, at: Vector3, dir: Vector3, normal: Vector3, length: float, width: float, root: Color, tip: Color, curl := 0.0, lift := 0.0, glow := false, rows := 3) -> void:
	var side := dir.cross(normal).normalized()
	var ls := []
	var rs := []
	var cl := []
	var cr := []
	for i in rows + 1:
		var u := float(i) / rows
		var half := width * 0.5 * (lerpf(0.55, 1.0, u / 0.34) if u < 0.34 else (1.0 - pow((u - 0.34) / 0.66, 1.5)))
		var p := at + dir * length * u + side * curl * length * u * u + normal * lift * length * u * u
		var mid := p + normal * width * 0.3 * (1.0 - u)
		ls.append([p - side * half, mid])
		rs.append([mid, p + side * half])
		var c := root.lerp(tip, u)
		cl.append([c.lightened(0.1), c.lightened(0.1)])
		cr.append([c.darkened(0.1), c.darkened(0.1)])
	grid(b, ls, cl, normal - side * 0.7, glow)
	grid(b, rs, cr, normal + side * 0.7, glow)


## A ruff of [param n] tufts round an ellipse [param r] (x, z) at [param at]: a mane or fur
## collar, [param dip] lower in front. [param lift] degrees from hanging (0) to standing straight out (90) and up; the
## tufts behind are [param behind] times as long. [param length]: [front, side].
static func ruff(b: Dictionary, at: Vector3, r: Vector2, n: int, length: Array, width: float, root: Color, tip: Color, lift: float, behind := 1.0, turn := 0.0, from := -180.0, to := 180.0, glow := false, up := 0.0, dip := 0.0) -> void:
	for k in n:
		var deg := lerpf(from, to, (k + 0.5 + turn) / n)
		var a := deg_to_rad(deg)
		var front := 0.5 + 0.5 * cos(a)
		var side := absf(sin(a))
		var long := lerpf(lerpf(float(length[1]) * behind, float(length[0]), front), float(length[1]), side) * (0.92 + 0.16 * float(k % 2))
		var raised := deg_to_rad(lift + up * (1.0 - front))
		var out := Vector3(sin(a), 0, cos(a))
		var dir := out * sin(raised) - Vector3.UP * cos(raised)
		var normal := out * cos(raised) + Vector3.UP * sin(raised)
		tuft(b, at + Vector3(sin(a) * r.x, -dip * front * front, cos(a) * r.y), dir, normal, long, width, root, tip, 0.12 * (1.0 if k % 2 == 0 else -1.0), -0.12, glow)


## A cloak hanging from [param at], bordered on its sides and foot in [param trim].
## [param o]: folds, back (how far the foot stands off), cut (round, points, swallow, tail),
## band (border width), x0 / x1 (a part of its width: a split cloak in two calls), wrap
## (how its sides come round the body), deep (folds' depth), line (an inner stripe colour).
static func mantle(b: Dictionary, at: Vector3, basis: Basis, length: float, top: float, hem: float, ramp: Array, trim: Color, o := {}) -> void:
	var folds: int = o.get("folds", 5)
	var back: float = o.get("back", 0.1)
	var band: float = o.get("band", 0.014)
	var x0: float = o.get("x0", -1.0)
	var x1: float = o.get("x1", 1.0)
	var wrap: float = o.get("wrap", 0.3)
	var deep: float = o.get("deep", 0.011)
	var cutting: String = o.get("cut", "round")
	var points: float = o.get("points", 5.0)
	var glow: bool = o.get("glow", false)
	var bx := band / (hem * 0.5)
	var by := band / length
	var xs := [[x0, 1], [x0 + bx, 1], [x0 + bx, 0]]
	var n := maxi(3, roundi(folds * 3 * (x1 - x0) * 0.5))
	for k in range(1, n):
		xs.append([lerpf(x0 + bx, x1 - bx, float(k) / n), 0])
	xs.append_array([[x1 - bx, 0], [x1 - bx, 1], [x1, 1]])
	var us := [[0.0, 0], [0.14, 0], [0.32, 0], [0.52, 0], [0.74, 0], [1.0 - by, 0], [1.0 - by, 1], [1.0, 1]]
	var pts := []
	var cols := []
	for row in us:
		var u: float = row[0]
		var line := []
		var tint := []
		for col in xs:
			var x: float = col[0]
			var m := (x - x0) / (x1 - x0) * 2.0 - 1.0
			var long := 1.0
			match cutting:
				"round": long = 1.0 - 0.16 * x * x
				"swallow": long = 0.76 + 0.24 * sin(PI * absf(x))
				"points": long = 1.0 - 0.15 * absf(fposmod((x + 1.0) * 0.5 * points, 1.0) * 2.0 - 1.0)
				"tail": long = 1.0 - 0.26 * absf(m)
				"banner": long = 1.0 - 0.17 * (1.0 - absf(m))
				"flame": long = 1.0 - 0.2 * absf(fposmod((x + 1.0) * 0.5 * points, 1.0) * 2.0 - 1.0) * (0.6 + 0.4 * cos(x * 5.0))
			var fold := cos(PI * folds * (x + 1.0)) * deep * (0.3 + u)
			line.append(at + basis * Vector3(x * 0.5 * lerpf(top, hem, pow(u, 0.8)), -length * u * long, back * u * u - wrap * top * x * x * (1.0 - 0.45 * u) + fold))
			var c := Tailor.shade(ramp, u).darkened(0.13 - 0.12 * fold / (deep * 1.3))
			tint.append(trim.darkened(0.06 - 0.06 * fold / (deep * 1.3)) if int(row[1]) == 1 or int(col[1]) == 1 else c)
		pts.append(line)
		cols.append(tint)
	grid(b, pts, cols, basis * Vector3(0, 0.1, 1), glow)


## Where a cloak of [method mantle] runs at [param u] down its middle: to pin a crest on.
static func on_mantle(at: Vector3, basis: Basis, length: float, u: float, back := 0.1, deep := 0.011) -> Vector3:
	return at + basis * Vector3(0, -length * u, back * u * u + deep * 1.4)


## One armour skirt leaf (tasset, tabard, coat tail) hanging from the waist at
## [param deg] round it, standing off by [param flare] degrees.
static func leaf(b: Dictionary, deg: float, r: Vector2, y: float, length: float, width: float, ramp: Array, rim: Variant, shape := "shield", flare := 9.0, kick := 0.02, edge := 0.006, ridge := 0.0, rows := 5, cz := -0.008) -> void:
	var a := deg_to_rad(deg)
	var basis := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -deg_to_rad(flare))
	Tailor.panel(b, Vector3(sin(a) * r.x, y, cos(a) * r.y + cz), basis, length, width, ramp, rim, shape, kick, 0.1, ridge, 0.0, edge, false, rows)


## A rounded stud or boss (a shallow dome) facing the basis' +z.
static func boss(b: Dictionary, at: Vector3, basis: Basis, r: float, high: float, color: Color, sides := 8, glow := false) -> void:
	var pts := []
	var cols := []
	for i in 3:
		var u := [0.0, 0.62, 1.0][i] as float
		var line := []
		var tint := []
		for k in sides + 1:
			var a := TAU * k / sides
			line.append(at + basis * Vector3(sin(a) * r * u, cos(a) * r * u, high * (1.0 - u * u)))
			tint.append(color.lightened(0.18 * (1.0 - u)))
		pts.append(line)
		cols.append(tint)
	grid(b, pts, cols, basis * Vector3(0, 0, 1), glow)


## A finger ring round the x axis.
static func finger_ring(b: Dictionary, r: float, thick: float, color: Color) -> void:
	var path := []
	var radii := []
	for k in 11:
		var a := TAU * k / 10.0
		path.append(Vector3(0, cos(a) * r, sin(a) * r))
		radii.append(thick)
	Tailor.horn(b, path, radii, [color], false, 5)


## The two halves of a round guard, a halo or a hoop in the basis' xy plane between two
## angles (degrees, 0 is up): a flat ring [param wide] across, raised by [param high].
static func arc(b: Dictionary, at: Vector3, basis: Basis, r: float, wide: float, high: float, from: float, to: float, color: Color, n := 18, taper := false, glow := false) -> void:
	for face in [1.0, -1.0]:
		var pts := [[], [], []]
		var cols := [[], [], []]
		for k in n + 1:
			var u := float(k) / n
			var a := deg_to_rad(lerpf(from, to, u))
			var w := wide * (sin(PI * u) if taper else 1.0) * 0.5
			var d := Vector3(sin(a), cos(a), 0)
			pts[0].append(at + basis * (d * (r + w)))
			pts[1].append(at + basis * (d * r + Vector3(0, 0, high * face)))
			pts[2].append(at + basis * (d * (r - w)))
			cols[0].append(color.darkened(0.05))
			cols[1].append(color.lightened(0.2))
			cols[2].append(color.darkened(0.15))
		grid(b, pts, cols, basis * Vector3(0, 0, face), glow)


## A curved plate on a ball round [param at], like Tailor.plate, with its border [param band]
## (a share of its height) worked into the same sheet: lames, caps, cops. It covers
## [param lon] degrees either side of the basis' +z, from latitude [param top] down to
## [param low]; [param dip] points its foot, [param flare] opens it, [param ridge] creases it.
static func dome(b: Dictionary, at: Vector3, basis: Basis, r: Vector3, lon: float, top: float, low: float, ramp: Array, trim: Variant = null, dip := 0.0, flare := 0.0, n := 10, rows := 4, band := 0.2, ridge := 0.0) -> void:
	var us := []
	for i in rows + 1:
		us.append([float(i) / rows * (1.0 - band if trim is Color else 1.0), 0])
	if trim is Color:
		us.append_array([[1.0 - band, 1], [1.0 - band * 0.45, 2], [1.0, 1]])
	var pts := []
	var cols := []
	var outs := []
	for row in us:
		var u: float = row[0]
		var line := []
		var tint := []
		var out := []
		for j in n + 1:
			var x := float(j) / n * 2.0 - 1.0
			var lat := deg_to_rad(lerpf(top, low - dip * (1.0 - absf(x)), u))
			var a := deg_to_rad(x * lon)
			var d := Vector3(sin(a) * cos(lat), sin(lat), cos(a) * cos(lat))
			var big := 1.0 + flare * u * u + ridge * maxf(0.0, 1.0 - absf(x) * 5.0) + (0.045 if int(row[1]) == 2 else 0.0) + (0.02 if int(row[1]) == 1 else 0.0)
			line.append(at + basis * (d * r * big))
			var c: Color = Tailor.shade(ramp, u) if int(row[1]) == 0 else ((trim as Color).lightened(0.12) if int(row[1]) == 2 else (trim as Color).darkened(0.06))
			tint.append(c.darkened(0.1 * absf(x)))
			out.append(basis * d)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	grid(b, pts, cols, outs)


## The inside of a shield as its bearer sees it: a rim, a lined board and two bands of iron.
static func inside(b: Dictionary, at: Vector3, line: Array, rim: Color, field: Color, band: Color, bands: Array) -> void:
	var turn := Basis(Vector3.UP, PI)
	board(b, at, turn, line, [[1.0, 0.0, rim.darkened(0.2)], [0.96, 0.012, rim], [0.87, 0.012, rim.lightened(0.1)], [0.87, -0.004, field.darkened(0.2)], [0.45, -0.02, field], [0.0, -0.024, field.lightened(0.08)]])
	for y in bands:
		var wide: float = y[1]
		grid(b, [[at + Vector3(wide, y[0] + 0.035, 0.002), at + Vector3(0, y[0] + 0.035, -0.006), at + Vector3(-wide, y[0] + 0.035, 0.002)], [at + Vector3(wide, y[0] - 0.035, 0.002), at + Vector3(0, y[0] - 0.035, -0.006), at + Vector3(-wide, y[0] - 0.035, 0.002)]], [[band.lightened(0.12), band.lightened(0.2), band], [band.darkened(0.1), band, band.darkened(0.2)]], Vector3(0, 0, -1))
		for side in [-1.0, 1.0]:
			boss(b, at + Vector3(side * wide * 0.82, y[0], -0.004), turn, 0.022, 0.014, rim.lightened(0.15), 6)


## Everything drawn into [param from], moved by [param xform], added to [param b].
static func add(b: Dictionary, from: Dictionary, xform: Transform3D) -> void:
	for layer in ["solid", "glow"]:
		if int(from[layer + "_count"]) > 0:
			(b[layer] as SurfaceTool).append_from((from[layer] as SurfaceTool).commit(), 0, xform)
			b[layer + "_count"] += int(from[layer + "_count"])
