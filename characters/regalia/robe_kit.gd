extends RefCounted
## The cutter's table of the star, spirit and moon classes (mage, summoner, moon goddess):
## robes, sleeves, hats and trains cut as one folded sheet with rolled gold hems that follow
## every fold, bordered petals and plates, relief straps (scrolls, crescents, filigree),
## set stones on the solid layer. All drawn into StarGearArt's builder [param b].
## basis: x across, y up, z out of the body. Angles in degrees round +y, 0 is the front.
const K := preload("res://characters/regalia/heavy_kit.gd")
const I := Basis.IDENTITY


static func turned(deg: float, tilt := 0.0) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(deg)) * Basis(Vector3.RIGHT, deg_to_rad(tilt))


## Turned in the basis' own face: [param deg] clockwise as seen from its +z.
static func spun(deg: float) -> Basis:
	return Basis(Vector3.BACK, -deg_to_rad(deg))


## A grid of points, smooth-shaded, each point's lit side given by [param outs] (one
## direction or a grid of them). [param wrap] closes the seam between first and last column.
static func weave(b: Dictionary, pts: Array, cols: Array, outs: Variant, wrap := false, glow := false) -> void:
	var rows := pts.size()
	var n: int = pts[0].size()
	var normals := []
	for i in rows:
		var line: PackedVector3Array = []
		var up: Array = pts[maxi(i - 1, 0)]
		var low: Array = pts[mini(i + 1, rows - 1)]
		var row: Array = pts[i]
		for j in n:
			var right := j + 1
			var left := j - 1
			if right >= n:
				right = 1 if wrap else n - 1
			if left < 0:
				left = n - 2 if wrap else 0
			var hint: Vector3 = outs if outs is Vector3 else outs[i][j]
			var normal: Vector3 = ((row[right] as Vector3) - (row[left] as Vector3)).cross((low[j] as Vector3) - (up[j] as Vector3))
			if normal.length_squared() < 1.0e-16:
				normal = hint
			normal = normal.normalized()
			line.append(normal if normal.dot(hint) >= 0.0 else -normal)
		normals.append(line)
	sew(b, pts, cols, normals, glow)


## The same with every point's normal given: a single strip whose two sides lean apart
## shines like a rolled hem.
static func sew(b: Dictionary, pts: Array, cols: Array, normals: Array, glow := false) -> void:
	var rows := pts.size()
	var n: int = pts[0].size()
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	var cloth: Array = Tailor.measure(pts) if not glow and b.get("uv", false) else []
	for i in rows - 1:
		for j in n - 1:
			for t in [[i, j, i, j + 1, i + 1, j + 1], [i, j, i + 1, j + 1, i + 1, j]]:
				var a: Vector3 = pts[t[0]][t[1]]
				var flat := ((pts[t[2]][t[3]] as Vector3) - a).cross((pts[t[4]][t[5]] as Vector3) - a)
				if flat.length_squared() < 1.0e-15:
					continue
				var face: Vector3 = normals[t[0]][t[1]] + normals[t[2]][t[3]] + normals[t[4]][t[5]]
				for k in ([0, 4, 2] if flat.dot(face) > 0.0 else [0, 2, 4]):
					var r: int = t[k]
					var c: int = t[k + 1]
					st.set_color(cols[r][c])
					st.set_normal(normals[r][c])
					if not cloth.is_empty():
						st.set_uv(cloth[r][c])
					st.add_vertex(pts[r][c])
				b[layer + "_count"] += 3
	if not cloth.is_empty():
		st.set_uv(Vector2.ZERO)


# --- Cloth round the body ------------------------------------------------------------

## A cut of cloth hung round the basis' y axis. [param rows]: Vector4(y, half width, half
## depth, middle's z) from the top down, joined by a smooth line. [param folds] soft folds
## round the whole circle, [param deep] at the hem; [param hem]: Callable(deg) -> how much
## longer the cloth falls there; [param swell]: Callable(deg) -> how much wider it stands off.
## The other tools draw on what this returns.
static func cut(at: Vector3, rows: Array, from := -180.0, to := 180.0, folds := 0, deep := 0.0, hem := Callable(), basis := I, swell := Callable()) -> Dictionary:
	return {"at": at, "rows": rows, "from": from, "to": to, "folds": folds, "deep": deep, "hem": hem, "basis": basis, "swell": swell}


## The point of a cut at [param deg], [param u] (0 the top, 1 the hem), lifted off it.
static func on(c: Dictionary, deg: float, u: float, lift := 0.0) -> Vector3:
	var rows: Array = c.rows
	var last := rows.size() - 1
	var f := clampf(u, 0.0, 1.1) * last
	var i := clampi(int(f), 0, last - 1)
	var p: Vector4 = (rows[i] as Vector4).cubic_interpolate(rows[i + 1], rows[maxi(i - 1, 0)], rows[mini(i + 2, last)], f - i)
	var a := deg_to_rad(deg)
	var out := lift
	if int(c.folds) > 0:
		out += cos(a * int(c.folds)) * float(c.deep) * (0.1 + 0.9 * u)
	if (c.swell as Callable).is_valid():
		out += float((c.swell as Callable).call(deg)) * sqrt(clampf(u, 0.0, 1.0))
	var y := p.x
	if (c.hem as Callable).is_valid():
		y -= float((c.hem as Callable).call(deg)) * u * u
	return (c.at as Vector3) + (c.basis as Basis) * Vector3(sin(a) * (p.y + out), y, cos(a) * (p.z + out) + p.w)


## A seat for an ornament on a cut: x across, y up the cloth, z out of it.
static func seat(c: Dictionary, deg: float, u: float, lift := 0.0) -> Transform3D:
	var up := (on(c, deg, u - 0.03) - on(c, deg, u + 0.03)).normalized()
	var x := (on(c, deg + 2.0, u) - on(c, deg - 2.0, u)).normalized()
	var z := x.cross(up).normalized()
	return Transform3D(Basis(up.cross(z).normalized(), up, z), on(c, deg, u) + z * lift)


## [[u, colour], ...] into rows no wider than 1 / [param rows]; two stops at one u make a
## hard edge between two cloths.
static func _stops(tints: Array, rows: int) -> Array:
	var out := []
	for k in tints.size():
		out.append(tints[k])
		if k + 1 < tints.size():
			var gap: float = float(tints[k + 1][0]) - float(tints[k][0])
			var m := ceili(gap * rows - 0.05)
			for j in range(1, m):
				var v := float(j) / m
				out.append([lerpf(tints[k][0], tints[k + 1][0], v), (tints[k][1] as Color).lerp(tints[k + 1][1], v)])
	return out


## The cloth of a cut, [param n] strips round, coloured by stops [[u, colour], ...];
## [param inner] lines it from [param inside] down, [param dim] darkens its folds.
static func cloth(b: Dictionary, c: Dictionary, tints: Array, n: int, rows := 5, inner: Variant = null, dim := 0.2, inside := 0.0) -> void:
	var stops := _stops(tints, rows)
	var full: bool = float(c.to) - float(c.from) > 359.0
	var basis: Basis = c.basis
	var pts := []
	var cols := []
	var outs := []
	for s in stops:
		var line := []
		var tint := []
		var out := []
		for j in n + 1:
			var deg := lerpf(c.from, c.to, float(j) / n)
			var a := deg_to_rad(deg)
			line.append(on(c, deg, s[0]))
			var valley := 0.5 - 0.5 * cos(a * int(c.folds)) if int(c.folds) > 0 else 0.0
			tint.append((s[1] as Color).darkened(dim * valley * (0.25 + 0.75 * float(s[0]))))
			out.append(basis * Vector3(sin(a), 0.12, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	weave(b, pts, cols, outs, full)
	if inner is Color:
		pts = []
		cols = []
		outs = []
		for v: float in ([0.0, 0.5, 1.0] if inside == 0.0 else [0.0, 1.0]):
			var u := lerpf(inside, 1.0, v)
			var line := []
			var tint := []
			var out := []
			for j in n + 1:
				var deg := lerpf(c.from, c.to, float(j) / n)
				var a := deg_to_rad(deg)
				line.append(on(c, deg, u, -0.009 - 0.014 * sin(PI * u)))
				tint.append((inner as Color).darkened(0.4 * (1.0 - u)))
				out.append(basis * Vector3(-sin(a), -0.12, -cos(a)))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		weave(b, pts, cols, outs, full)


## A rolled border running round a cut between [param u0] and [param u1].
static func border(b: Dictionary, c: Dictionary, u0: float, u1: float, color: Color, lift := 0.005, n := 24) -> void:
	var basis: Basis = c.basis
	var pts := [[], []]
	var norms := [[], []]
	var cols := [[], []]
	for j in n + 1:
		var deg := lerpf(c.from, c.to, float(j) / n)
		var a := deg_to_rad(deg)
		var out: Vector3 = basis * Vector3(sin(a), 0.12, cos(a))
		var top := on(c, deg, u0, lift * 0.7)
		var foot := on(c, deg, u1, lift)
		var up := (top - foot).normalized()
		pts[0].append(top)
		pts[1].append(foot)
		norms[0].append((out + up * 0.75).normalized())
		norms[1].append((out - up * 0.75).normalized())
		cols[0].append(color)
		cols[1].append(color)
	sew(b, pts, cols, norms)


## Rolled borders down a cut's two open edges, [param width] metres wide, from
## [param u0] to [param u1].
static func edges(b: Dictionary, c: Dictionary, width: float, color: Color, lift := 0.005, rows := 5, u0 := 0.0, u1 := 1.0) -> void:
	for e in 2:
		var deg0: float = c.from if e == 0 else c.to
		var s := 1.0 if e == 0 else -1.0
		var a := deg_to_rad(deg0)
		var out: Vector3 = (c.basis as Basis) * Vector3(sin(a), 0.1, cos(a))
		var pts := []
		var cols := []
		var norms := []
		for i in rows + 1:
			var u := lerpf(u0, u1, float(i) / rows)
			var per := on(c, deg0, u).distance_to(on(c, deg0 + s * 4.0, u)) / 4.0
			var wide := width / maxf(per, 0.0001)
			var near := on(c, deg0 - s * wide * 0.06, u, lift)
			var far := on(c, deg0 + s * wide, u, lift * 0.7)
			var x := (far - near).normalized()
			pts.append([near, far])
			norms.append([(out - x * 0.75).normalized(), (out + x * 0.75).normalized()])
			cols.append([color, color])
		sew(b, pts, cols, norms)


## A stripe (a stole's band, an embroidered panel) laid on a cut from [param deg0] to
## [param deg1], coloured [param field], bordered [param rim].
static func stripe(b: Dictionary, c: Dictionary, deg0: float, deg1: float, u0: float, u1: float, field: Color, rim: Color, lift := 0.004, rows := 5, share := 0.16) -> void:
	var pts := []
	var cols := []
	var outs := []
	var a := deg_to_rad((deg0 + deg1) * 0.5)
	var way: Vector3 = (c.basis as Basis) * Vector3(sin(a), 0.1, cos(a))
	for i in rows + 1:
		var u := lerpf(u0, u1, float(i) / rows)
		var line := []
		var out := []
		for q in [[0.0, 0.0], [share * 0.5, 1.5], [share, 0.8], [share, 0.8], [1.0 - share, 0.8], [1.0 - share, 0.8], [1.0 - share * 0.5, 1.5], [1.0, 0.0]]:
			line.append(on(c, lerpf(deg0, deg1, q[0]), u, lift * float(q[1])))
			out.append(way)
		pts.append(line)
		cols.append([rim, rim, rim, field, field, rim, rim, rim])
		outs.append(out)
	weave(b, pts, cols, outs)


# --- Tubes, petals, straps ------------------------------------------------------------

## A smooth round tube along [param path] ([param radii] one a point; a Vector2 is an oval:
## across [param side], and the other way), coloured by stops along it: hats' cones, horns,
## antlers, tails, shafts.
static func tube(b: Dictionary, path: Array, radii: Array, tints: Array, sides := 10, glow := false, side := Vector3.ZERO) -> void:
	var last := path.size() - 1
	var up := side if side != Vector3.ZERO else (Vector3.BACK if absf((path[last] - path[0]).normalized().z) < 0.8 else Vector3.UP)
	var pts := []
	var cols := []
	var outs := []
	for i in path.size():
		var along: Vector3 = (path[mini(i + 1, last)] - path[maxi(i - 1, 0)]).normalized()
		var x := (up - along * up.dot(along)).normalized()
		up = x
		var y := along.cross(x).normalized()
		var r: Vector2 = radii[i] if radii[i] is Vector2 else Vector2(radii[i], radii[i])
		var tone := Tailor.shade(tints, float(i) / last)
		var line := []
		var tint := []
		var out := []
		for k in sides + 1:
			var a := TAU * k / sides
			var d := x * cos(a) * maxf(r.x, 0.0003) + y * sin(a) * maxf(r.y, 0.0003)
			line.append(path[i] + d)
			tint.append(tone)
			out.append(d.normalized())
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	weave(b, pts, cols, outs, true, glow)


## A bordered petal hanging from [param at] along the basis' -y, its face to +z: a scale of
## a mantle, a crown's leaf (turn the basis over), a flame, a plate. The border [param rim]
## is worked into the same sheet. [param kick] bends the tip outward, [param sway] curls it
## sideways, [param cup] rounds it across, [param ridge] creases it.
static func petal(b: Dictionary, at: Vector3, basis: Basis, length: float, width: float, shape: String, rim: Color, field: Array, kick := 0.0, cup := 0.14, sway := 0.0, ridge := 0.0, rows := 5, share := 0.2, back: Variant = null) -> void:
	var pts := []
	var cols := []
	for i in rows + 1:
		var v := float(i) / rows
		var u := sin(v * PI * 0.5) if shape in ["round", "shield"] else v
		var half := Tailor.cut(shape, u) * width
		var line := []
		var tint := []
		var tone := Tailor.shade(field, u)
		for q in [[-1.0, rim], [-1.0 + share, rim], [-1.0 + share, tone], [0.0, tone], [1.0 - share, tone], [1.0 - share, rim], [1.0, rim]]:
			var x: float = q[0]
			var high := width * cup * (1.0 - x * x) + (ridge if x == 0.0 else 0.0) + (width * 0.03 if absf(x) < 1.0 and q[1] == rim else 0.0)
			line.append(at + basis * Vector3(x * half + sway * u * u, -length * u, kick * u * u + high * sin(PI * minf(0.16 + u, 1.0))))
			tint.append((q[1] as Color).darkened(0.09 if x > 0.0 else 0.0))
		pts.append(line)
		cols.append(tint)
	weave(b, pts, cols, basis.z)
	if back is Color:
		var p2 := []
		var c2 := []
		for i in rows + 1:
			p2.append([pts[i][0] - basis.z * 0.001, pts[i][3] - basis.z * 0.003, pts[i][6] - basis.z * 0.001])
			c2.append([back, (back as Color).darkened(0.12), back])
		weave(b, p2, c2, -basis.z)


## A petal standing up along the basis' +y from [param at] (crown leaves, flames, feathers).
static func leaf(b: Dictionary, at: Vector3, basis: Basis, height: float, width: float, shape: String, rim: Color, field: Array, kick := 0.0, cup := 0.14, sway := 0.0, ridge := 0.0, rows := 5, share := 0.2, back: Variant = null) -> void:
	petal(b, at, Basis(-basis.x, -basis.y, basis.z), height, width, shape, rim, field, kick, cup, -sway, ridge, rows, share, back)


## [param n] petals round an ellipse [param r] (x, z) at [param at] from [param from] to
## [param to] degrees; [param lift]: degrees from hanging (0) to standing out (90).
## [param length] may be a Callable(deg).
static func petals(b: Dictionary, at: Vector3, r: Vector2, n: int, from: float, to: float, lift: float, length: Variant, width: float, shape: String, rim: Color, field: Array, kick := 0.0, cup := 0.14, ridge := 0.0, rows := 4, share := 0.2, back: Variant = null) -> void:
	for k in n:
		var deg := lerpf(from, to, (k + 0.5) / n)
		var a := deg_to_rad(deg)
		var long: float = (length as Callable).call(deg) if length is Callable else float(length)
		petal(b, at + Vector3(sin(a) * r.x, 0, cos(a) * r.y), turned(deg, -lift), long, width, shape, rim, field, kick, cup, 0.0, ridge, rows, share, back)


## A strap in relief along [param path], its face to [param out] (a direction, or one a
## point), half as wide as [param widths]: crescents, scrolls, filigree, rings. With
## [param face] it carries an inlay between two raised rims. [param both] draws its back.
static func strap(b: Dictionary, path: Array, out: Variant, widths: Array, thick: float, rim: Color, face: Variant = null, both := true, closed := false) -> void:
	var last := path.size() - 1
	# [across, height, colour, how far the normal leans out]
	var roof: Array = [[-1.0, 0.0, rim, -1.0], [0.0, 1.0, rim, 0.0], [1.0, 0.0, rim, 1.0]]
	var lanes: Array = roof
	if face is Color:
		lanes = [[-1.0, 0.0, rim, -1.2], [-0.78, 1.0, rim, 0.0], [-0.58, 0.6, rim, 0.7], [-0.58, 0.6, face, -0.35], [0.58, 0.6, face, 0.35], [0.58, 0.6, rim, -0.7], [0.78, 1.0, rim, 0.0], [1.0, 0.0, rim, 1.2]]
	for s: float in ([1.0, -1.0] if both else [1.0]):
		var pts := []
		var cols := []
		var norms := []
		for i in path.size():
			var from: Vector3 = path[last - 1] if closed and i == 0 else path[maxi(i - 1, 0)]
			var to: Vector3 = path[1] if closed and i == last else path[mini(i + 1, last)]
			var along := (to - from).normalized()
			var z: Vector3 = (out if out is Vector3 else out[i]) * s
			z = z.normalized()
			var x := along.cross(z).normalized() * s
			var w: float = maxf(widths[i], 0.0004)
			var high := thick * minf(1.0, w / maxf(thick * 0.8, 0.0001))
			var line := []
			var tint := []
			var norm := []
			for q in (lanes if s > 0.0 else roof):
				line.append((path[i] as Vector3) + x * w * float(q[0]) + z * high * float(q[1]))
				tint.append(q[2])
				norm.append((z + x * float(q[3])).normalized())
			pts.append(line)
			cols.append(tint)
			norms.append(norm)
		sew(b, pts, cols, norms)


## A crescent in relief facing the basis' +z, its horns [param open] degrees apart towards
## +y, [param waist] its widest part (of [param r]).
static func crescent(b: Dictionary, at: Vector3, basis: Basis, r: float, waist: float, open: float, thick: float, rim: Color, face: Variant = null, both := true, steps := 14, turn := 0.0) -> void:
	var path := []
	var widths := []
	var span := 360.0 - open
	for i in steps + 1:
		var u := float(i) / steps
		var a := deg_to_rad(180.0 + (u - 0.5) * span + turn)
		var w := r * waist * 0.5 * pow(maxf(sin(PI * u), 0.0), 0.8)
		# The outer line stays a circle; the inner one draws the moon.
		path.append(at + basis * Vector3(sin(a), cos(a), 0) * (r - w))
		widths.append(w)
	strap(b, path, basis.z, widths, thick, rim, face, both)


## A flat ring in relief facing the basis' +z between two angles (0 is up).
static func ring(b: Dictionary, at: Vector3, basis: Basis, r: float, half: float, thick: float, rim: Color, face: Variant = null, both := true, steps := 24, from := 0.0, to := 360.0, taper := false) -> void:
	var path := []
	var widths := []
	for i in steps + 1:
		var u := float(i) / steps
		var a := deg_to_rad(lerpf(from, to, u))
		path.append(at + basis * Vector3(sin(a), cos(a), 0) * r)
		widths.append(half * (maxf(0.05, sin(PI * u)) if taper else 1.0))
	strap(b, path, basis.z, widths, thick, rim, face, both, to - from > 359.0)


## A scroll: a strap winding in from [param r] through [param turns], thinning to its eye.
## It starts at [param start] degrees (0 is up) and winds clockwise ([param hand] 1).
static func scroll(b: Dictionary, at: Vector3, basis: Basis, r: float, turns: float, half: float, thick: float, rim: Color, face: Variant = null, start := 0.0, hand := 1.0, both := false, steps := 16, eye := 0.16) -> void:
	var path := []
	var widths := []
	for i in steps + 1:
		var u := float(i) / steps
		var a := deg_to_rad(start) * hand + hand * TAU * turns * u
		var far := r * lerpf(1.0, eye, pow(u, 0.85))
		path.append(at + basis * Vector3(sin(a), cos(a), 0) * far)
		widths.append(half * lerpf(1.0, 0.4, u) * (0.35 + 0.65 * minf(1.0, u * 6.0)))
	strap(b, path, basis.z, widths, thick, rim, face, both)
	knob(b, path[-1], basis, half * 0.8, thick * 1.3, rim)


## A polished dome facing the basis' +z.
static func knob(b: Dictionary, at: Vector3, basis: Basis, r: float, high: float, color: Color, sides := 8) -> void:
	K.boss(b, at, basis, r, high, color, sides)


# --- Stones --------------------------------------------------------------------------

static func _outline(shape: String, k: int, n: int) -> Vector2:
	var a := TAU * k / n
	var s := sin(a)
	var c := cos(a)
	match shape:
		"drop": return Vector2(s * (1.0 - 0.34 * maxf(0.0, c)), c * (1.3 if c > 0.0 else 1.0))
		"leaf": return Vector2(s * absf(s) * 0.2 + s * 0.8, c * (1.0 + 0.25 * absf(c) * absf(c) * absf(c)))
		"square":
			var q := maxf(absf(s), absf(c)) + 0.16 * minf(absf(s), absf(c))
			return Vector2(s, c) / q
	return Vector2(s, c)


## A cut stone facing +z on the solid layer (tag it GearFinish.gem or pearl), [param size]
## its width, height and depth, in a rolled bezel of [param metal] (null: none).
## [param shape]: "oval", "drop", "leaf" (pointed both ends) or "square".
static func stone(b: Dictionary, at: Vector3, basis: Basis, size: Vector3, color: Color, metal: Variant = null, shape := "oval", n := 8) -> void:
	var pts := []
	var cols := []
	var outs := []
	for r in [[0.98, 0.1, color.darkened(0.3)], [0.66, 0.78, color], [0.0, 1.0, color.lightened(0.22)]]:
		var line := []
		var tint := []
		var out := []
		for k in n + 1:
			var p := _outline(shape, k, n) * 0.5 * float(r[0])
			line.append(at + basis * Vector3(p.x * size.x, p.y * size.y, float(r[1]) * size.z))
			tint.append(r[2])
			out.append(basis * Vector3(p.x, p.y, 0.7))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	weave(b, pts, cols, outs, true)
	if metal is Color:
		pts = [[], []]
		cols = [[], []]
		var norms := [[], []]
		for k in n + 1:
			var p := _outline(shape, k, n) * 0.5
			var way := Vector3(p.x, p.y, 0).normalized()
			for e in 2:
				var grow := [0.95, 1.34][e] as float
				pts[e].append(at + basis * Vector3(p.x * size.x * grow, p.y * size.y * grow, [0.42, 0.0][e] * size.z))
				norms[e].append((basis * (way * [-0.5, 1.1][e] + Vector3(0, 0, 0.8))).normalized())
				cols[e].append(metal)
		sew(b, pts, cols, norms)


## A smooth ball: pearls, planets, globes. [param tilt] turns its poles.
static func ball(b: Dictionary, at: Vector3, r: float, tints: Array, sides := 10, rows := 5, basis := I, squash := 1.0, glow := false) -> void:
	var pts := []
	var cols := []
	var outs := []
	for i in rows + 1:
		var lat := PI * i / rows
		var line := []
		var tint := []
		var out := []
		for k in sides + 1:
			var a := TAU * k / sides
			var d := basis * Vector3(sin(a) * sin(lat), cos(lat) * squash, cos(a) * sin(lat))
			line.append(at + d * r)
			tint.append(Tailor.shade(tints, float(i) / rows))
			out.append(d)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	weave(b, pts, cols, outs, true, glow)


## A drop hanging from [param at]: a gold cap, then a pearl or stone [param long] high.
static func drop(b: Dictionary, at: Vector3, long: float, color: Color, cap: Color, basis := I) -> void:
	var w := long * 0.3
	Tailor.turn(b, at, basis, [Vector2(w * 0.1, long * 0.1), Vector2(w * 0.55, -long * 0.08), Vector2(w * 0.6, -long * 0.2)], [cap], 6)
	Tailor.turn(b, at, basis, [Vector2(w * 0.45, -long * 0.18), Vector2(w, -long * 0.66), Vector2(w * 0.72, -long * 0.9), Vector2(0.0, -long)], [color.lightened(0.2), color, color.darkened(0.15)], 7)


## A tassel: a cap and a flared skirt of thread.
static func tassel(b: Dictionary, at: Vector3, long: float, color: Color, cap: Color, basis := I) -> void:
	var w := long * 0.2
	Tailor.turn(b, at, basis, [Vector2(0.0, long * 0.12), Vector2(w * 0.8, 0.0), Vector2(w * 0.5, -long * 0.16), Vector2(w * 0.85, -long * 0.24)], [cap], 7)
	Tailor.turn(b, at, basis, [Vector2(w * 0.6, -long * 0.22), Vector2(w * 0.9, -long * 0.6), Vector2(w * 1.25, -long), Vector2(0.0, -long * 0.94)], [color, color.lightened(0.1), color.darkened(0.2)], 7)


## A band round the basis' y axis: a belt, a hat band, a cuff. [param rows] of [y, out]
## down its section on the half widths [param r], coloured by stops along the section.
static func band(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, rows: Array, cols_: Array, n := 24, from := -180.0, to := 180.0) -> void:
	var pts := []
	var cols := []
	var outs := []
	for i in rows.size():
		var line := []
		var tint := []
		var out := []
		for j in n + 1:
			var a := deg_to_rad(lerpf(from, to, float(j) / n))
			line.append(at + basis * Vector3(sin(a) * (r.x + float(rows[i][1])), rows[i][0], cos(a) * (r.y + float(rows[i][1]))))
			tint.append(cols_[i])
			out.append(basis * Vector3(sin(a), 0, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	weave(b, pts, cols, outs, to - from > 359.0)


## A belt: an inlay [param high] tall between two rolled rims.
static func girdle(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, high: float, rim: Color, field: Color, n := 20, thick := 0.009, from := -180.0, to := 180.0) -> void:
	var h := high * 0.5
	var w := minf(high * 0.3, 0.013)
	for q in [[h, h - w, thick, thick, rim, 0.75], [h - w * 0.8, -h + w * 0.8, thick * 0.55, thick * 0.55, field, 0.12], [-h + w, -h, thick, thick, rim, 0.75]]:
		var pts := [[], []]
		var norms := [[], []]
		var cols := [[], []]
		for j in n + 1:
			var a := deg_to_rad(lerpf(from, to, float(j) / n))
			for e in 2:
				var off: float = q[2 + e]
				pts[e].append(at + basis * Vector3(sin(a) * (r.x + off), q[e], cos(a) * (r.y + off)))
				norms[e].append((basis * Vector3(sin(a), float(q[5]) * (1.0 - 2.0 * e), cos(a))).normalized())
				cols[e].append(q[4])
		sew(b, pts, cols, norms)


# --- Hats ----------------------------------------------------------------------------

## A hat's brim round [param at]: from the crown's half widths [param crown] out to
## [param reach] (Callable deg -> how far from the middle), [param rise] (Callable deg, u ->
## how high). Coloured by stops on top and beneath, its rim rolled [param roll] thick.
static func brim(b: Dictionary, at: Vector3, basis: Basis, crown: Vector2, reach: Callable, rise: Callable, top: Array, under: Array, rim: Color, roll := 0.008, n := 28, rows := 3) -> void:
	var spot := func(deg: float, u: float, y: float) -> Vector3:
		var a := deg_to_rad(deg)
		var far: float = reach.call(deg)
		return at + basis * Vector3(sin(a) * lerpf(crown.x, far, u), float(rise.call(deg, u)) + y, cos(a) * lerpf(crown.y, far, u))
	for face in 2:
		var pts := []
		var cols := []
		for s in _stops(top if face == 0 else under, rows if face == 0 else 2):
			var line := []
			var tint := []
			for j in n + 1:
				line.append(spot.call(360.0 * j / n - 180.0, s[0], 0.0 if face == 0 else -roll))
				tint.append(s[1])
			pts.append(line)
			cols.append(tint)
		weave(b, pts, cols, basis.y if face == 0 else -basis.y, true)
	var pts := []
	var cols := []
	var norms := []
	for q in [[0.945, roll * 0.5, 0.95], [1.02, -roll * 0.4, 0.0], [0.945, -roll * 1.6, -0.95]]:
		var line := []
		var tint := []
		var norm := []
		for j in n + 1:
			var deg := 360.0 * j / n - 180.0
			var a := deg_to_rad(deg)
			line.append(spot.call(deg, q[0], q[1]))
			tint.append(rim)
			norm.append((basis * Vector3(sin(a) * (1.05 - absf(q[2])), q[2], cos(a) * (1.05 - absf(q[2])))).normalized())
		pts.append(line)
		cols.append(tint)
		norms.append(norm)
	sew(b, pts, cols, norms)


# --- Signs ---------------------------------------------------------------------------

## A sash floating along [param path], [param width] wide lying across [param side] (one
## direction, or one a point), bordered on both edges, its lit side towards [param face].
static func sash(b: Dictionary, path: Array, side: Variant, width: float, field: Array, rim: Variant = null, foot := 1.0, face := Vector3.ZERO) -> void:
	var last := path.size() - 1
	var pts := []
	var cols := []
	var outs := []
	for i in path.size():
		var u := float(i) / last
		var along: Vector3 = (path[mini(i + 1, last)] - path[maxi(i - 1, 0)]).normalized()
		var way: Vector3 = side if side is Vector3 else side[i]
		var x := (way - along * way.dot(along)).normalized()
		var z := x.cross(along).normalized()
		if face != Vector3.ZERO and z.dot(face) < 0.0:
			z = -z
		var w := width * 0.5 * lerpf(1.0, foot, u)
		var tone := Tailor.shade(field, u)
		var lanes := [[-1.0, tone], [0.0, tone], [1.0, tone]]
		if rim is Color:
			lanes = [[-1.0, rim], [-0.8, rim], [-0.8, tone], [0.0, tone], [0.8, tone], [0.8, rim], [1.0, rim]]
		var line := []
		var tint := []
		var out := []
		for q in lanes:
			line.append((path[i] as Vector3) + x * w * float(q[0]) + z * w * 0.2 * (1.0 - absf(q[0])))
			tint.append((q[1] as Color).darkened(0.08 * absf(q[0])))
			out.append(z)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	weave(b, pts, cols, outs)



# --- Arms ----------------------------------------------------------------------------

## A turned piece round the basis' y axis, smooth: [param rows] of [y, radius, colour] from
## the top down (two rows at one height: a hard edge). Shafts, pommels, cups, collars.
static func lathe(b: Dictionary, at: Vector3, basis: Basis, rows: Array, sides := 9) -> void:
	var pts := []
	var cols := []
	var norms := []
	var last := rows.size() - 1
	for i in rows.size():
		var up: Array = rows[maxi(i - 1, 0)]
		var low: Array = rows[mini(i + 1, last)]
		# Across a step the lean is the other side's.
		if is_equal_approx(up[0], rows[i][0]) and i > 0 and up[1] == rows[i][1]:
			up = rows[i]
		if is_equal_approx(low[0], rows[i][0]) and i < last and low[1] == rows[i][1]:
			low = rows[i]
		var fall := float(up[0]) - float(low[0])
		var lean := (float(low[1]) - float(up[1])) / maxf(absf(fall), 0.004)
		var line := []
		var tint := []
		var norm := []
		for k in sides + 1:
			var a := TAU * k / sides
			line.append(at + basis * Vector3(sin(a) * float(rows[i][1]), rows[i][0], cos(a) * float(rows[i][1])))
			tint.append(rows[i][2])
			norm.append((basis * Vector3(sin(a), clampf(lean, -2.5, 2.5), cos(a))).normalized())
		pts.append(line)
		cols.append(tint)
		norms.append(norm)
	sew(b, pts, cols, norms)


## A long body along [param path], scaled on its back, plated on its belly, a mane of
## flames down its spine. [param outs]: where the back faces at each point; [param radii]
## one a point. [param q]: hide, belly, fin.
static func wyrm(b: Dictionary, path: Array, outs: Array, radii: Array, q: Dictionary, spines := 2) -> void:
	var last := path.size() - 1
	var pts := []
	var cols := []
	var norms := []
	for i in path.size():
		var along: Vector3 = ((path[mini(i + 1, last)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var up: Vector3 = outs[i]
		up = (up - along * up.dot(along)).normalized()
		var x := along.cross(up)
		var r: float = radii[i]
		var line := []
		var tint := []
		var norm := []
		for e in [[0, 0], [48, 0], [95, 0], [122, 0], [122, 1], [180, 1], [238, 1], [238, 0], [265, 0], [312, 0], [360, 0]]:
			var a := deg_to_rad(e[0])
			var d := up * cos(a) + x * sin(a)
			line.append((path[i] as Vector3) + d * r * (1.0 if int(e[1]) == 0 else 0.94))
			tint.append(((q.hide as Color).darkened(0.16 * absf(sin(a)))) if int(e[1]) == 0 else (q.belly as Color).darkened(0.18 if i % 2 == 0 else 0.0))
			norm.append(d)
		pts.append(line)
		cols.append(tint)
		norms.append(norm)
		if spines > 0 and i % spines == 0 and i > 1 and i < last:
			K.tuft(b, (path[i] as Vector3) + up * r * 0.8, (up * 0.8 - along * 0.6).normalized(), (up * 0.6 + along * 0.8).normalized(), r * 1.5, r * 1.0, q.fin, (q.fin as Color).lightened(0.35), 0.0, 0.0, false, 2)
	sew(b, pts, cols, norms)


## The head of a dragon of the east, looking along the basis' +z with its crown to +y,
## [param s] about half its length: a long muzzle over open jaws, flaming brows, branched
## horns swept back, a mane and two whiskers. [param q]: hide, belly, fin, horn, gem.
## [param hood] spreads a naga's crest behind it.
static func wyrm_head(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary, hood := false) -> void:
	const D := preload("res://characters/regalia/drake_kit.gd")
	var hide: Color = q.hide
	var horn: Color = q.horn
	var ivory := Color("fffaf0")
	D.hull(b, at, basis, [[-0.55, 0.22, 0.26, 0.04, -0.2], [-0.2, 0.4, 0.44, 0.12, -0.18], [0.14, 0.37, 0.37, 0.1, -0.1], [0.45, 0.25, 0.2, 0.05, -0.07], [0.82, 0.23, 0.17, 0.04, -0.07], [1.04, 0.22, 0.25, 0.07, -0.05], [1.16, 0.08, 0.1, 0.04, -0.02]], s, hide, q.belly)
	D.hull(b, at + basis * Vector3(0, -0.17, -0.02) * s, basis * Basis(Vector3.RIGHT, 0.46), [[-0.24, 0.27, 0.03, -0.04, -0.15], [0.4, 0.2, 0.0, -0.03, -0.12], [0.9, 0.13, 0.04, 0.0, -0.07], [0.98, 0.03, 0.03, 0.0, -0.02]], s, q.belly, (q.belly as Color).darkened(0.2))
	# The tongue's red in the open mouth.
	K.grid(b, [[at + basis * Vector3(-0.16, -0.13, 0.0) * s, at + basis * Vector3(0.16, -0.13, 0.0) * s], [at + basis * Vector3(-0.09, -0.24, 0.78) * s, at + basis * Vector3(0.09, -0.24, 0.78) * s]], [[Color("b0283a"), Color("b0283a")], [Color("e85a52"), Color("e85a52")]], basis.y)
	for side: float in [-1.0, 1.0]:
		var spot := func(x: float, y: float, z: float) -> Vector3: return at + basis * Vector3(x * side, y, z) * s
		var way := func(x: float, y: float, z: float) -> Vector3: return (basis * Vector3(x * side, y, z)).normalized()
		stone(b, spot.call(0.33, 0.21, 0.24), basis * Basis(Vector3.UP, side * 1.05) * Basis(Vector3.RIGHT, -0.3), Vector3(0.27, 0.2, 0.09) * s, q.gem, horn, "leaf")
		K.tuft(b, spot.call(0.12, 0.27, 0.46), way.call(0.5, 0.62, -1.0), way.call(0.7, 0.9, 0.3), 0.72 * s, 0.26 * s, horn, q.fin, 0.2 * side, 0.0, false, 3)
		# Horn and tine.
		var path := Tailor.curve([spot.call(0.17, 0.36, -0.12), spot.call(0.3, 0.72, -0.42), spot.call(0.36, 0.86, -0.92), spot.call(0.3, 1.2, -1.3)], 2)
		tube(b, path, [0.1 * s, 0.095 * s, 0.085 * s, 0.075 * s, 0.06 * s, 0.04 * s, 0.006 * s], [horn.darkened(0.15), horn, horn], 6)
		tube(b, [spot.call(0.33, 0.8, -0.6), spot.call(0.48, 1.02, -0.62), spot.call(0.52, 1.24, -0.74)], [0.06 * s, 0.045 * s, 0.005 * s], [horn, horn], 5)
		for f in [[Vector3(0, -0.04, 1.02), Vector3(0, -1, 0.1), 0.2], [Vector3(0, -0.09, 0.7), Vector3(0, -1, 0.0), 0.13]]:
			K.tuft(b, spot.call(0.13, (f[0] as Vector3).y, (f[0] as Vector3).z), basis * (f[1] as Vector3), way.call(1, 0, 0.6), float(f[2]) * s, 0.09 * s, ivory, Color.WHITE, 0.0, 0.0, false, 1)
		# The mane streams from the cheeks.
		for k in 4:
			K.tuft(b, spot.call(0.3 - 0.04 * k, 0.26 - 0.17 * k, -0.3), way.call(0.85 - 0.12 * k, 0.55 - 0.42 * k, -0.9), way.call(0.55, 0.3, 0.8), (0.85 - 0.08 * k) * s, 0.32 * s, q.fin, (q.fin as Color).lightened(0.4), 0.28 * side * (1.0 if k < 2 else -1.0), 0.0, false, 3)
		# A whisker, back over the cheek.
		tube(b, Tailor.curve([spot.call(0.18, 0.06, 1.0), spot.call(0.52, 0.02, 1.02), spot.call(0.78, 0.2, 0.62), spot.call(0.86, 0.5, 0.1)], 2), [0.035 * s, 0.034 * s, 0.032 * s, 0.03 * s, 0.026 * s, 0.018 * s, 0.004 * s], [horn, horn], 4)
		if hood:
			for k in 3:
				leaf(b, spot.call(0.1 + 0.1 * k, 0.2 - 0.08 * k, -0.42), basis * spun(side * (14.0 + 34.0 * k)), (1.15 - 0.2 * k) * s, 0.46 * s, "leaf", horn, [q.hide, q.fin], -0.1 * s, 0.16, 0.0, 0.0, 4, 0.22, q.fin)
	K.tuft(b, at + basis * Vector3(0, 0.38, 0.0) * s, (basis * Vector3(0, 0.9, -0.9)).normalized(), (basis * Vector3(0, 0.7, 0.7)).normalized(), 0.8 * s, 0.34 * s, q.fin, (q.fin as Color).lightened(0.4), 0.0, 0.0, false, 3)
	K.tuft(b, at + basis * Vector3(0, -0.36, 0.6) * s, (basis * Vector3(0, -1.0, -0.2)).normalized(), basis.z, 0.42 * s, 0.24 * s, q.fin, (q.fin as Color).lightened(0.4), 0.0, 0.0, false, 2)


## A dragon's paw closing on a pearl: talons from [param at] round a ball of radius
## [param r] at [param pearl].
static func talons(b: Dictionary, at: Vector3, pearl: Vector3, r: float, q: Dictionary, n := 3, wide := 0.8) -> void:
	var axis := (pearl - at).normalized()
	var x := axis.cross(Vector3.BACK if absf(axis.z) < 0.8 else Vector3.UP).normalized()
	var y := axis.cross(x).normalized()
	ball(b, at + axis * r * 0.1, r * 0.34, [q.hide], 8, 4)
	for k in n:
		var a := TAU * (k + 0.25) / n
		var way := x * cos(a) + y * sin(a)
		var path := []
		for e in 4:
			var bend := lerpf(0.2, 1.5, e / 3.0) * wide
			path.append(pearl + (-axis * cos(bend) + way * sin(bend)) * r * 1.07)
		tube(b, path, [r * 0.17, r * 0.16, r * 0.11, r * 0.01], [q.hide, q.horn, q.horn], 6)


# --- Fur, horn and spirit --------------------------------------------------------------

## A lock of fur hanging from [param at] along the basis' -y, its face to +z: dark
## at the root, light at the tip.
static func lock(b: Dictionary, at: Vector3, basis: Basis, length: float, width: float, root: Color, tip: Color, kick := 0.0, sway := 0.0) -> void:
	var pts := []
	var cols := []
	for q in [[0.0, 0.62, 0.0], [0.38, 1.0, 0.2], [0.74, 0.66, 0.7], [1.0, 0.03, 1.0]]:
		var u: float = q[0]
		var half: float = float(q[1]) * width * 0.5
		var line := []
		for x: float in [-1.0, 0.0, 1.0]:
			line.append(at + basis * Vector3(x * half + sway * u * u, -length * u, kick * u * u + width * 0.24 * (1.0 - x * x) * (1.0 - u * 0.6)))
		pts.append(line)
		var tone := root.lerp(tip, q[2])
		cols.append([tone.darkened(0.14), tone, tone.darkened(0.06)])
	weave(b, pts, cols, basis.z)


## [param n] locks round an ellipse [param r] (x, z) at [param at], uneven as fur is;
## [param lift]: degrees from hanging (0) to standing out (90). [param length] may be a
## Callable(deg).
static func fur(b: Dictionary, at: Vector3, r: Vector2, n: int, from: float, to: float, lift: float, length: Variant, width: float, root: Color, tip: Color, kick := 0.0, seed := 0.0) -> void:
	for k in n:
		var deg := lerpf(from, to, (k + 0.5) / n)
		var a := deg_to_rad(deg)
		var wob := sin(k * 2.4 + seed)
		var long: float = (length as Callable).call(deg) if length is Callable else float(length)
		lock(b, at + Vector3(sin(a) * r.x, 0.004 * wob, cos(a) * r.y), turned(deg, -lift - 7.0 * wob), long * (1.0 + 0.15 * wob), width, root, tip, kick, width * 0.35 * cos(k * 1.7 + seed))


## Locks sewn along a cut of cloth at [param u]: a fur hem.
static func fringe(b: Dictionary, c: Dictionary, u: float, n: int, length: float, width: float, root: Color, tip: Color, lift := 18.0) -> void:
	for k in n:
		var deg := lerpf(c.from, c.to, (k + 0.5) / n)
		var s := seat(c, deg, u, 0.003)
		var wob := sin(k * 2.4)
		lock(b, s.origin, s.basis * Basis(Vector3.RIGHT, deg_to_rad(-lift - 6.0 * wob)), length * (1.0 + 0.16 * wob), width, root, tip, 0.0, width * 0.3 * cos(k * 1.7))


## An antler of the [param side] (-1, 1) growing from [param root]: [param beam] its points
## in units of [param size], [param tines] of [how far along, direction, length].
static func antler(b: Dictionary, root: Vector3, basis: Basis, side: float, size: float, beam: Array, tines: Array, thick: float, ramp: Array, sides := 7) -> Array:
	var line := []
	for v: Vector3 in beam:
		line.append(root + basis * (Vector3(v.x * side, v.y, v.z) * size))
	var path := Tailor.curve(line, 3)
	var last := path.size() - 1
	var radii := []
	for i in path.size():
		radii.append(thick * (1.0 - 0.93 * pow(float(i) / last, 1.5)))
	tube(b, path, radii, ramp, sides)
	for t in tines:
		var u: float = t[0]
		var i := clampi(roundi(u * last), 0, last)
		var way := basis * Vector3((t[1] as Vector3).x * side, (t[1] as Vector3).y, (t[1] as Vector3).z).normalized()
		var long: float = float(t[2]) * size
		var from: Vector3 = path[i]
		var r: float = radii[i]
		var tone := Tailor.shade(ramp, u)
		tube(b, [from, from + way * long * 0.42, from + way * long * 0.78 + basis.y * long * 0.09, from + way * long + basis.y * long * 0.3], [r * 0.82, r * 0.74, r * 0.5, 0.0012], [tone, ramp[-1], ramp[-1]], 6)
	return path


## A beast's tail along [param points]: slim at the root, full past the middle, drawn to a
## point; its last third dipped in [param tip], ragged where the two furs meet.
static func tail(b: Dictionary, points: Array, thick: float, root: Color, tip: Color, sides := 8, steps := 3) -> void:
	var path := Tailor.curve(points, steps)
	var last := path.size() - 1
	var radii := []
	for i in path.size():
		var u := float(i) / last
		var full := lerpf(0.36, 1.0, smoothstep(0.0, 0.58, u))
		if u > 0.58:
			full *= pow(cos((u - 0.58) / 0.42 * PI * 0.5), 0.75)
		radii.append(maxf(thick * full, 0.0008))
	var cut_at := int(last * 0.66)
	tube(b, path.slice(0, cut_at + 1), radii.slice(0, cut_at + 1), [root.darkened(0.22), root, root.lerp(tip, 0.12)], sides)
	tube(b, path.slice(cut_at), radii.slice(cut_at), [tip.darkened(0.05), tip, tip], sides)
	var i := cut_at
	var along: Vector3 = ((path[i + 1] as Vector3) - (path[i - 1] as Vector3)).normalized()
	var x := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.BACK).normalized()
	var z := x.cross(along)
	for k in 6:
		var a := TAU * k / 6.0
		var out := x * cos(a) + z * sin(a)
		lock(b, (path[i] as Vector3) + out * float(radii[i]) * 0.94 - along * thick * 0.3, Basis(along.cross(-out).normalized(), -along, out), thick * 1.35, thick * 1.12, root.lerp(tip, 0.12), root)


## A fox spirit's mask looking along the basis' +z, [param s] about half its height:
## [param face] its lacquer, [param mark] the paint, [param metal] its rim, [param eye] stones.
static func mask(b: Dictionary, at: Vector3, basis: Basis, s: float, face: Color, mark: Color, metal: Color, eye: Color, ears := true) -> void:
	var pts := []
	var cols := []
	for q in [[0.5, 0.3, 0.08, -0.12], [0.3, 0.5, 0.17, -0.16], [0.06, 0.56, 0.22, -0.18], [-0.14, 0.42, 0.34, -0.1], [-0.32, 0.22, 0.5, 0.1], [-0.46, 0.1, 0.56, 0.3], [-0.52, 0.02, 0.5, 0.42]]:
		var line := []
		var tint := []
		for x: float in [-1.0, -0.74, -0.44, -0.16, 0.0, 0.16, 0.44, 0.74, 1.0]:
			var deep := lerpf(q[2], q[3], pow(absf(x), 1.7))
			if absf(x) == 0.44 and float(q[0]) in [0.06, 0.3]:
				deep -= 0.045
			line.append(at + basis * Vector3(x * float(q[1]), q[0], deep) * s)
			tint.append(face.darkened(0.12 * absf(x)))
		pts.append(line)
		cols.append(tint)
	weave(b, pts, cols, basis.z)
	stone(b, at + basis * Vector3(0, -0.44, 0.55) * s, basis * Basis(Vector3.RIGHT, 0.3), Vector3(0.15, 0.11, 0.06) * s, Color("241c2c"), null, "oval", 7)
	for e: float in [-1.0, 1.0]:
		var spot := func(x: float, y: float, z: float) -> Vector3: return at + basis * Vector3(x * e, y, z) * s
		stone(b, spot.call(0.25, 0.1, 0.17), basis * Basis(Vector3.UP, e * 0.5) * spun(e * 62.0), Vector3(0.12, 0.3, 0.05) * s, eye, mark, "leaf", 8)
		petal(b, spot.call(0.47, -0.02, 0.05), basis * Basis(Vector3.UP, e * 0.95) * spun(e * 58.0), 0.3 * s, 0.09 * s, "flame", mark, [mark, mark], 0.0, 0.05, 0.0, 0.0, 2)
		if ears:
			var turn := basis * Basis(Vector3.UP, e * 0.2) * spun(e * 20.0)
			leaf(b, spot.call(0.33, 0.32, -0.02), turn, 0.66 * s, 0.4 * s, "point", face, [face, face], 0.0, 0.16, 0.0, 0.0, 3, 0.22, face.darkened(0.1))
			leaf(b, spot.call(0.34, 0.36, 0.045), turn, 0.46 * s, 0.22 * s, "point", mark, [mark, mark], 0.0, 0.14, 0.0, 0.0, 2)
	leaf(b, at + basis * Vector3(0, 0.22, 0.185) * s, basis * Basis(Vector3.RIGHT, -0.28), 0.36 * s, 0.2 * s, "flame", metal, [eye, eye], 0.0, 0.14, 0.0, 0.0, 3, 0.26)


## A string of beads hung between two points, sagging [param sag].
static func beads(b: Dictionary, from: Vector3, to: Vector3, sag: float, n: int, r: float, tints: Array) -> void:
	for k in n:
		var u := (k + 0.5) / n
		ball(b, from.lerp(to, u) - Vector3(0, sag * 4.0 * u * (1.0 - u), 0), r * (1.0 if k % 2 == 0 else 0.76), [tints[k % tints.size()]], 6, 4)
