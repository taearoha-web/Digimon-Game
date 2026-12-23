extends RefCounted
## Shapes of the dark lord's, the boxer's and the engineer's regalia, on top of Tailor,
## Atelier and HeavyKit: crisp blades and feathers with a ridge and an even border, coats
## and panels with woven borders, standing collars of any outline, stones on the solid
## layer (GearFinish.gem). All of it draws into StarGearArt's builder. Preload it as K.

const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")


## Half the width of a blade at [param u] up it, of a unit half width.
static func girth(shape: String, u: float) -> float:
	match shape:
		"feather": return lerpf(0.5, 1.0, sin(minf(u / 0.5, 1.0) * PI * 0.5)) if u < 0.5 else pow(1.0 - pow((u - 0.5) / 0.5, 2.2), 0.8)
		"spear": return lerpf(0.55, 1.0, sin(minf(u / 0.34, 1.0) * PI * 0.5)) if u < 0.34 else 1.0 - pow((u - 0.34) / 0.66, 1.15)
		"flame": return lerpf(0.7, 1.0, sin(u / 0.28 * PI * 0.5)) if u < 0.28 else pow(1.0 - (u - 0.28) / 0.72, 1.35)
		"petal": return lerpf(0.35, 1.0, sin(minf(u / 0.62, 1.0) * PI * 0.5)) if u < 0.62 else sqrt(maxf(0.0, 1.0 - pow((u - 0.62) / 0.38, 2.0)))
		"fang": return pow(1.0 - u, 0.75)
		"sword": return 1.0 if u < 0.72 else 1.0 - pow((u - 0.72) / 0.28, 1.2)
		"tongue": return 1.0 if u < 0.6 else sqrt(maxf(0.0, 1.0 - pow((u - 0.6) / 0.4, 2.0)))
		"point": return 1.0 if u < 0.66 else 1.0 - (u - 0.66) / 0.34
	return 1.0


const STEPS := {
	3: [0.0, 0.3, 0.7, 1.0], 4: [0.0, 0.25, 0.55, 0.82, 1.0], 5: [0.0, 0.2, 0.42, 0.66, 0.87, 1.0],
	6: [0.0, 0.16, 0.34, 0.52, 0.71, 0.89, 1.0], 8: [0.0, 0.12, 0.25, 0.4, 0.55, 0.7, 0.84, 0.95, 1.0]}


## A blade, feather, spike, petal or flame from [param root] along [param dir], its face to
## [param normal]: a crisp ridge and an even border [param rim] in one sheet. [param o]:
## shape, bend (Vector3: how far the tip strays, of its length), wave (an S to its side, of
## its length), ridge (height, of its width), edge (the border's width), rows, glow, hollow
## (the ridge sinks instead: a gutter), side (Color: its other half's colour).
static func blade(b: Dictionary, root: Vector3, dir: Vector3, normal: Vector3, long: float, wide: float, ramp: Array, rim: Variant = null, o := {}) -> void:
	var d := dir.normalized()
	var x := d.cross(normal).normalized()
	var z := x.cross(d).normalized()
	var bend: Vector3 = o.get("bend", Vector3.ZERO)
	var wave: float = o.get("wave", 0.0)
	var ridge: float = float(o.get("ridge", 0.16)) * wide
	var edge: float = o.get("edge", 0.0045) if rim is Color else 0.0
	var shape: String = o.get("shape", "feather")
	var us: Array = STEPS[int(o.get("rows", 5))]
	var spots := []
	for u: float in us:
		spots.append(root + d * long * u + bend * long * u * u + x * wave * long * sin(PI * u * 1.35) * u)
	var pts := []
	var cols := []
	for i in us.size():
		var u: float = us[i]
		var along: Vector3 = ((spots[mini(i + 1, us.size() - 1)] as Vector3) - spots[maxi(i - 1, 0)]).normalized()
		var across := (x - along * x.dot(along)).normalized()
		var face := across.cross(along).normalized()
		if face.dot(z) < 0.0:
			face = -face
		var half := girth(shape, u) * wide * 0.5
		var body := maxf(0.0, half - edge)
		var p: Vector3 = spots[i]
		var top := face * ridge * (1.0 - 0.75 * u)
		var c := T.shade(ramp, u)
		var line := []
		var tint := []
		if edge > 0.0:
			line.append_array([p - across * half - face * 0.001, p - across * body + face * edge * 0.55])
			tint.append_array([(rim as Color).darkened(0.05), rim])
		# (The body starts on the border's own inner line: one skin, no step between them.)
		var brim := face * edge * 0.55
		line.append_array([p - across * body + brim, p + top, p + top, p + across * body + brim])
		var right: Color = o.side if o.has("side") else c.darkened(0.1)
		tint.append_array([c, c.lightened(0.06), right, right])
		if edge > 0.0:
			line.append_array([p + across * body + face * edge * 0.55, p + across * half - face * 0.001])
			tint.append_array([rim, (rim as Color).darkened(0.05)])
		pts.append(line)
		cols.append(tint)
	H.grid(b, pts, cols, z, bool(o.get("glow", false)))
	if o.get("back", false):
		# The same from behind: a solid plate, bevelled both ways from its rim.
		var o2 := o.duplicate()
		o2.back = false
		o2["wave"] = -wave
		blade(b, root, dir, -normal, long, wide, ramp, rim, o2)


## Feathers or blades fanned from [param at]: [param dirs] is a list of
## [direction, normal, length, width]; [param step] moves each root along.
static func fan(b: Dictionary, at: Vector3, step: Vector3, dirs: Array, ramp: Array, rim: Variant, o := {}) -> void:
	for k in dirs.size():
		var s: Array = dirs[k]
		blade(b, at + step * k, s[0], s[1], s[2], s[3], ramp, rim, o)


## A cut stone facing +z on the solid layer (GearFinish.gem), in a bezel of [param metal].
## [param shape]: "oval", "drop", "square", "kite", "eye", "round".
static func stone(b: Dictionary, at: Vector3, basis: Basis, size: Vector3, color: Color, metal: Variant = null, shape := "oval", thick := 0.3) -> void:
	var n: int = {"drop": 9, "square": 4, "kite": 4, "eye": 8, "oval": 8, "round": 7}.get(shape, 8)
	var c := GearFinish.gem(color)
	var spot := func(k: int, s: float, z: float) -> Vector3:
		var a := TAU * k / n + (PI * 0.25 if shape == "square" else 0.0)
		var y := cos(a) * s
		var x := sin(a) * s
		match shape:
			"drop":
				if y > 0.0:
					y *= 1.55
					x *= 0.86
			"kite":
				if y < 0.0:
					y *= 1.6
			"eye":
				y *= 1.0 - 0.45 * absf(sin(a))
		return at + basis * Vector3(x * size.x, y * size.y, z * size.z)
	var top := [[], []]
	for k in n + 1:
		for e in 2:
			top[e].append(spot.call(k, [0.56, 1.0][e], [1.0, 0.35][e]))
	var up := basis.z
	for k in n:
		var tone := c.lightened(0.22) if k in [0, n - 1] else (c if k % 2 == 0 else c.darkened(0.14))
		H.grid(b, [[top[0][k], top[0][k + 1]], [top[1][k], top[1][k + 1]]], [[tone, tone], [tone, tone]], up)
		H.grid(b, [[at + basis * Vector3(0, 0, size.z * 1.02), at + basis * Vector3(0, 0, size.z * 1.02)], [top[0][k], top[0][k + 1]]], [[c.lightened(0.3), c.lightened(0.3)], [c.lightened(0.1), c.lightened(0.1)]], up)
	if metal is Color:
		var ring := [[], [], []]
		var dye := [[], [], []]
		for k in n + 1:
			ring[0].append(spot.call(k, 1.0, 0.36))
			ring[1].append(spot.call(k, 1.0 + thick * 0.45, 0.5))
			ring[2].append(spot.call(k, 1.0 + thick, 0.0))
			dye[0].append((metal as Color).darkened(0.12))
			dye[1].append((metal as Color).lightened(0.12))
			dye[2].append((metal as Color).darkened(0.1))
		H.grid(b, ring, dye, up)


## Cloth round the body with a woven border on its hem and its open edges, in one sheet.
## [param rows]: Vector3(y, half width, half depth) from the top down. [param border]: bands
## from the edge inward [[width, colour], ...]. [param o]: folds, deep, n (columns), hem
## (Callable(x 0..1) -> how far that part of the hem drops, + down), lining (Color), sides
## (false: the border on the hem only), cz, low (rows of the inner cloth), glow.
static func coat(b: Dictionary, at: Vector3, basis: Basis, rows: Array, from: float, to: float, ramp: Array, border: Array, o := {}) -> void:
	var folds: float = o.get("folds", 0.0)
	var deep: float = o.get("deep", 0.0)
	var n: int = o.get("n", 10)
	var hem: Callable = o.get("hem", Callable())
	var last := rows.size() - 1
	var top: float = (rows[0] as Vector3).x
	var tall := top - (rows[last] as Vector3).x
	var spot := func(j: float, u: float, lift: float) -> Vector3:
		var y := top - tall * u
		var k := 0
		while k < last - 1 and (rows[k + 1] as Vector3).x > y:
			k += 1
		var q: Vector3 = rows[k]
		var r: Vector3 = rows[k + 1]
		var f := clampf((q.x - y) / maxf(q.x - r.x, 0.0001), 0.0, 1.0)
		var a := deg_to_rad(lerpf(from, to, j))
		var out := lift + deep * u * cos(TAU * folds * j)
		if hem.is_valid():
			y -= float(hem.call(j)) * u * u
		return at + basis * Vector3(sin(a) * (lerpf(q.y, r.y, f) + out), y, cos(a) * (lerpf(q.z, r.z, f) + out))
	var wide := deg_to_rad(absf(to - from)) * ((rows[last] as Vector3).y + (rows[last] as Vector3).z) * 0.5
	var us := []
	for r in rows:
		us.append([(top - (r as Vector3).x) / tall, border.size()])
	us.pop_back()
	var xs := []
	var sum := 0.0
	var side: bool = o.get("sides", true)
	for k in border.size():
		sum += float(border[k][0])
	while us.size() > 1 and float(us[-1][0]) > 1.0 - sum / tall - 0.03:
		us.pop_back()
	var foot := []
	var edge := []
	var run := 0.0
	for k in border.size():
		foot.append_array([[1.0 - run / tall, k], [1.0 - (run + float(border[k][0])) / tall, k]])
		edge.append_array([[run / wide, k], [(run + float(border[k][0])) / wide, k]])
		run += float(border[k][0])
	foot.reverse()
	us.append([foot[0][0] if not foot.is_empty() else 1.0, border.size()])
	us.append_array(foot)
	var pad := run / wide if side else 0.0
	if side:
		xs.append_array(edge)
	for k in n + 1:
		xs.append([lerpf(pad, 1.0 - pad, float(k) / n), border.size()])
	if side:
		for k in range(edge.size() - 1, -1, -1):
			xs.append([1.0 - float(edge[k][0]), edge[k][1]])
	var pts := []
	var cols := []
	var outs := []
	for r in us:
		var line := []
		var tint := []
		var out := []
		for q in xs:
			var j: float = q[0]
			var band := mini(int(r[1]), int(q[1]))
			line.append(spot.call(j, r[0], 0.0 if band == border.size() else 0.0018))
			var fold := 0.07 - 0.07 * cos(TAU * folds * j) if folds > 0.0 else 0.0
			tint.append((T.shade(ramp, r[0]) if band == border.size() else (border[band][1] as Color)).darkened(fold))
			var a := deg_to_rad(lerpf(from, to, j))
			out.append(basis * Vector3(sin(a), 0.0, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs, bool(o.get("glow", false)))
	if o.get("lining") is Color:
		var inner := []
		var dye := []
		var back := []
		var m := maxi(4, int(n * 0.6))
		for u: float in [0.0, 0.35, 0.7, 0.985]:
			var line := []
			var tint := []
			var out := []
			for k in m + 1:
				var j := float(k) / m
				line.append(spot.call(j, u, -0.009 - deep * 1.4))
				tint.append((o.lining as Color).darkened(0.18 * (1.0 - u)))
				var a := deg_to_rad(lerpf(from, to, j))
				out.append(basis * Vector3(-sin(a), 0.0, -cos(a)))
			inner.append(line)
			dye.append(tint)
			back.append(out)
		H.grid(b, inner, dye, back)


## A wall of cloth or metal standing on an ellipse [param r] from [param from] to
## [param to] degrees (180 behind): a collar, a crown. It leans out by [param lean] degrees
## and curls on by [param curl]; [param high]: Callable(degrees) -> its height there. Outside
## in [param ramp] (foot to lip), inside in [param lining], its lip bordered in [param rim].
static func standing(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, from: float, to: float, lean: float, curl: float, high: Callable, ramp: Array, lining: Variant, rim: Variant, edge := 0.006, n := 20, rows := 2) -> void:
	var t := deg_to_rad(lean)
	var spot := func(j: float, u: float, lift: float) -> Vector3:
		var deg := lerpf(from, to, j)
		var a := deg_to_rad(deg)
		var h: float = high.call(deg)
		var out := sin(t) * h * u + curl * h * u * u + lift
		return at + basis * Vector3(sin(a) * (r.x + out), cos(t) * h * u - curl * h * 0.35 * u * u, cos(a) * (r.y + out))
	for face in 2 if lining is Color else 1:
		var pts := []
		var cols := []
		var outs := []
		for i in rows + 1:
			var u := float(i) / rows
			var line := []
			var tint := []
			var out := []
			for k in n + 1:
				var j := float(k) / n
				var a := deg_to_rad(lerpf(from, to, j))
				line.append(spot.call(j, u, 0.0 if face == 0 else -0.005))
				tint.append(T.shade(ramp, u) if face == 0 else (lining as Color).darkened(0.22 * (1.0 - u)))
				out.append(basis * Vector3(sin(a), -0.2, cos(a)) * (1.0 if face == 0 else -1.0))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		H.grid(b, pts, cols, outs)
	if rim is Color:
		# The lip: a border rolled over both faces, of even width whatever the outline does.
		var line := []
		for k in n + 1:
			line.append(spot.call(float(k) / n, 1.0, -0.0025))
		piping(b, line, edge, rim, 3)


## A flat-bottomed bead of [param r] along a line of points: piping, borders, filigree.
static func piping(b: Dictionary, line: Array, r: float, color: Color, sides := 4) -> void:
	var radii := []
	radii.resize(line.size())
	radii.fill(r)
	radii[0] = r * 0.7
	radii[-1] = r * 0.7
	T.horn(b, line, radii, [color.lightened(0.08), color, color.lightened(0.08)], false, sides)


## A tapering curl of [param turns] rolled up in the plane of [param x] and [param y]:
## clouds, kanok tips, ironwork. It starts at [param at] heading along [param x].
static func scroll(b: Dictionary, at: Vector3, x: Vector3, y: Vector3, r: float, turns: float, thick: float, ramp: Array, steps := 12, sides := 5, tail := 0.0) -> void:
	var path := []
	var radii := []
	if tail > 0.0:
		path.append(at - x * tail)
		radii.append(thick * 0.35)
	for k in steps + 1:
		var u := float(k) / steps
		var a := -PI * 0.5 + TAU * turns * u
		var q := r * (1.0 - 0.72 * u)
		path.append(at + y * r + (x * cos(a) + y * sin(a)) * q)
		radii.append(thick * lerpf(1.0, 0.45, u))
	T.horn(b, path, radii, ramp, false, sides)


## A chain between two shoulders: links of alternate girth along [param path].
static func chain(b: Dictionary, path: Array, r: float, color: Color) -> void:
	A.rope(b, path, r, color, color.darkened(0.35), 4)


## A raven with spread wings in relief, facing +z, [param s] from wing tip to body.
static func raven(b: Dictionary, at: Vector3, basis: Basis, s: float, ramp: Array, gem: Variant = null, plumes := 4) -> void:
	var up := basis.y
	var face := basis.z
	for side: float in [-1.0, 1.0]:
		for k in plumes:
			var a := deg_to_rad(lerpf(58.0, -28.0, float(k) / maxi(plumes - 1, 1)))
			var d := basis.x * side * cos(a) + up * sin(a)
			blade(b, at + basis.x * side * s * 0.12 - up * s * 0.05 * k + face * s * 0.02 * (plumes - k), d, face + basis.x * side * 0.25, s * (1.0 - 0.13 * k), s * 0.27, ramp, null, {"rows": 3, "ridge": 0.2, "bend": up * 0.16})
	for k in 3:
		var a := (k - 1) * 0.4
		blade(b, at - up * s * 0.2, -up * cos(a) + basis.x * sin(a), face, s * (0.72 - 0.1 * absf(k - 1.0)), s * 0.24, ramp, null, {"rows": 3, "ridge": 0.2})
	A.ball(b, at + up * s * 0.4 + face * s * 0.08, basis, Vector3(0.13, 0.16, 0.13) * s, ramp, false, 6, 3)
	blade(b, at + up * s * 0.42 + face * s * 0.16, basis.x * 0.9 - up * 0.35, face, s * 0.3, s * 0.13, [ramp[-1]], null, {"rows": 3, "shape": "fang", "ridge": 0.4})
	if gem is Color:
		stone(b, at + face * s * 0.05, basis, Vector3(0.2, 0.3, 0.2) * s, gem, ramp[-1], "drop")
	else:
		A.ball(b, at, basis, Vector3(0.18, 0.36, 0.16) * s, ramp, false, 6, 4)


## A stone between small wings of metal: the buckle, the ring and other small places.
static func badge(b: Dictionary, at: Vector3, basis: Basis, s: float, ramp: Array, gem: Color, n := 3, shape := "oval") -> void:
	for side: float in [-1.0, 1.0]:
		for k in n:
			var a := deg_to_rad(lerpf(52.0, -34.0, float(k) / maxi(n - 1, 1)))
			blade(b, at + basis * Vector3(side * s * 0.16, -s * 0.04 * k, 0.0), basis * Vector3(side * cos(a), sin(a), 0), basis * Vector3(side * 0.25, 0, 1), s * (1.0 - 0.14 * k), s * 0.32, ramp, null, {"rows": 3, "ridge": 0.22, "bend": basis.y * 0.16})
	stone(b, at + basis.z * s * 0.06, basis, Vector3(0.27, 0.33, 0.22) * s, gem, ramp[-1], shape)


## Fire rising from [param at]: an outer tongue and a bright heart on the glow layer.
static func fire(b: Dictionary, at: Vector3, up: Vector3, face: Vector3, long: float, wide: float, color: Color, sway := 0.0) -> void:
	# (Red and orange burn yellow at the heart, the other colours white.)
	var hot := color.lerp(Color(1.0, 0.86, 0.3) if color.r > color.g else Color.WHITE, 0.6)
	blade(b, at, up, face, long, wide, [color, color, color.lerp(hot, 0.5)], null, {"shape": "flame", "wave": sway, "ridge": 0.1, "glow": true, "rows": 4})
	blade(b, at + face.normalized() * wide * 0.14, up, face, long * 0.62, wide * 0.55, [hot, hot, color.lerp(hot, 0.4)], null, {"shape": "flame", "wave": sway, "ridge": 0.1, "glow": true, "rows": 3})


## A Thai flame (kanok): a tongue bent at its tip with a lesser one at either side of its
## foot, all leaning to [param lean] (+1 the normal's right, -1 its left, 0 upright).
static func kanok(b: Dictionary, root: Vector3, dir: Vector3, normal: Vector3, long: float, wide: float, ramp: Array, rim: Variant, lean := 0.0, heart: Variant = null, edge := 0.004) -> void:
	var d := dir.normalized()
	var x := d.cross(normal).normalized()
	var z := x.cross(d).normalized()
	for side: float in [-1.0, 1.0]:
		blade(b, root + x * side * wide * 0.3 - z * wide * 0.05, d * 0.8 + x * side * 0.62, z, long * 0.56, wide * 0.6, ramp, rim, {"shape": "flame", "rows": 4, "bend": (d * 0.5 - x * side * 0.42), "ridge": 0.14, "edge": edge * 0.85})
	blade(b, root + z * wide * 0.06, d, z, long, wide, ramp, rim, {"shape": "flame", "rows": 6, "wave": 0.16 * lean, "bend": x * lean * 0.1, "ridge": 0.16, "edge": edge})
	if heart is Color:
		blade(b, root + z * wide * 0.2 + d * long * 0.06, d, z, long * 0.52, wide * 0.42, [heart, (heart as Color).lightened(0.2)], null, {"shape": "flame", "rows": 4, "wave": 0.12 * lean, "ridge": 0.2})


## The sleeve over the upper arm (the shoulder at the origin, the elbow [param long] below),
## from [param r0] to [param r1] wide, its cuff bordered.
static func sleeve(b: Dictionary, side: float, r0: float, r1: float, long: float, ramp: Array, border: Array, lining: Variant = null) -> void:
	var y := Vector3(-side * 0.5, 0.86, -0.03).normalized()
	var x := Vector3(1, 0, 0)
	x = (x - y * x.dot(y)).normalized()
	var o := {"n": 10, "sides": false, "folds": 5.0, "deep": 0.003}
	if lining is Color:
		o["lining"] = lining
	coat(b, Vector3.ZERO, Basis(x, y, x.cross(y)), [Vector3(0.02, r0 * 0.8, r0 * 0.8), Vector3(-long * 0.3, r0, r0), Vector3(-long * 0.7, lerpf(r0, r1, 0.6), lerpf(r0, r1, 0.6)), Vector3(-long, r1, r1)], 0, 360, ramp, border, o)


## A smooth tapering tube along [param path] in one skin (horns, bodies, talons, rods),
## [param ramp] from root to tip. [param o]: belly (Color: the side towards [face]), face
## (Vector3), ring (every other row fuller by this share: a ringed horn), hint (up at the root).
static func tube(b: Dictionary, path: Array, radii: Array, ramp: Array, sides := 7, o := {}) -> void:
	var up: Vector3 = o.get("hint", Vector3.UP)
	var first: Vector3 = ((path[1] as Vector3) - path[0]).normalized()
	if absf(first.dot(up)) > 0.92:
		up = Vector3.BACK if absf(first.z) < 0.9 else Vector3.RIGHT
	var pts := []
	var cols := []
	var outs := []
	var last := path.size() - 1
	for i in path.size():
		var along: Vector3 = ((path[mini(i + 1, last)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
		var x := along.cross(up).normalized()
		up = x.cross(along).normalized()
		var r: float = maxf(radii[mini(i, radii.size() - 1)], 0.0003) * (1.0 + float(o.get("ring", 0.0)) * (i % 2))
		var line := []
		var tint := []
		var out := []
		for k in sides + 1:
			var a := TAU * k / sides
			var d := x * cos(a) + up * sin(a)
			line.append((path[i] as Vector3) + d * r)
			var c := T.shade(ramp, float(i) / last)
			if o.has("belly") and d.dot(o.get("face", Vector3.BACK)) > 0.55:
				c = o.belly
			tint.append(c)
			out.append(d)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs, bool(o.get("glow", false)))


## The radii of a horn or tail along [param n] points: [param thick] at the root.
static func taper(n: int, thick: float, power := 0.7, tip := 0.0) -> Array:
	var out := []
	for k in n:
		out.append(maxf(tip, thick * pow(1.0 - float(k) / (n - 1), power)))
	return out


## A body of revolution round +y with a colour a row ([param rows]: [y, radius, colour] from
## the top down; two rows at one height make a clean edge): rods, necks, pommels, spires.
static func lathe(b: Dictionary, at: Vector3, basis: Basis, rows: Array, sides := 10) -> void:
	var pts := []
	var cols := []
	var outs := []
	var last := rows.size() - 1
	for i in rows.size():
		var q: Array = rows[i]
		var p: Array = rows[maxi(i - 1, 0)]
		var n: Array = rows[mini(i + 1, last)]
		var fall := float(p[0]) - float(n[0])
		var grow := float(n[1]) - float(p[1])
		var line := []
		var tint := []
		var out := []
		for k in sides + 1:
			var a := TAU * k / sides
			var d := Vector3(sin(a), 0, cos(a))
			line.append(at + basis * (d * float(q[1]) + Vector3(0, float(q[0]), 0)))
			tint.append(q[2])
			out.append(basis * (d * maxf(absf(fall), 0.0005) + Vector3(0, grow, 0)).normalized())
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)


## A sash or ribbon along [param line], bordered in [param rim], its face to [param face]
## (a Vector3) or, without one, away from the body's axis.
static func sash(b: Dictionary, line: Array, w0: float, w1: float, ramp: Array, rim: Color, face: Variant = null, edge := 0.005, point := 0.0) -> void:
	var pts := []
	var cols := []
	var outs := []
	var last := line.size() - 1
	for i in line.size():
		var p: Vector3 = line[i]
		var u := float(i) / last
		var along: Vector3 = ((line[mini(i + 1, last)] as Vector3) - line[maxi(i - 1, 0)]).normalized()
		var out: Vector3 = face if face is Vector3 else Vector3(p.x, 0.0, p.z).normalized()
		var x := along.cross(out).normalized()
		var n := x.cross(along).normalized()
		n = n if n.dot(out) >= 0.0 else -n
		var w := lerpf(w0, w1, u) * 0.5
		var c := T.shade(ramp, u)
		var drop := along * point * (1.0 if i == last else 0.0)
		pts.append([p - x * w, p - x * (w - edge), p - x * (w - edge), p + n * w * 0.22 + drop, p + n * w * 0.22 + drop, p + x * (w - edge), p + x * (w - edge), p + x * w])
		cols.append([rim, rim, c, c, c.darkened(0.08), c.darkened(0.08), rim, rim])
		outs.append([n, n, n, n, n, n, n, n])
	H.grid(b, pts, cols, outs)


## A cut crystal standing on [param root] along [param dir]: six sides, a long point above
## and a short one below; flat facets on the solid layer.
static func crystal(b: Dictionary, root: Vector3, dir: Vector3, long: float, wide: float, color: Color, high := 0.42, sides := 6) -> void:
	var y := dir.normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	var c := GearFinish.gem(color)
	for k in sides:
		var a0 := TAU * k / sides
		var a1 := TAU * (k + 1) / sides
		var d0 := x * cos(a0) + z * sin(a0)
		var d1 := x * cos(a1) + z * sin(a1)
		var tone: Color = [c.lightened(0.24), c, c.darkened(0.18)][k % 3]
		var lo := root + y * long * high * 0.55
		var hi := root + y * long * high
		H.grid(b, [[root, root], [lo + d0 * wide * 0.42, lo + d1 * wide * 0.42], [hi + d0 * wide * 0.5, hi + d1 * wide * 0.5]], [[tone.darkened(0.2), tone.darkened(0.2)], [tone, tone], [tone, tone]], d0 + d1)
		H.grid(b, [[hi + d0 * wide * 0.5, hi + d1 * wide * 0.5], [root + y * long, root + y * long]], [[tone, tone], [tone.lightened(0.35), tone.lightened(0.35)]], d0 + d1)


## Talons closing on a ball of radius [param r] at [param at] from below along [param up],
## [param n] of them, [param reach] of the way over it.
static func talons(b: Dictionary, at: Vector3, basis: Basis, r: float, n: int, reach: float, thick: float, ramp: Array, turn := 0.0) -> void:
	for c in n:
		var a := TAU * c / n + turn
		var path := []
		for u: float in [0.0, 0.16, 0.34, 0.52, 0.7, 0.86, 1.0]:
			var t := deg_to_rad(lerpf(-78.0, -78.0 + reach, u))
			var q := r * (1.12 + 0.12 * sin(PI * u))
			if u == 1.0:
				q = r * 1.02
			path.append(at + basis * (Vector3(sin(a) * cos(t), sin(t), cos(a) * cos(t)) * q))
		tube(b, path, [thick * 0.8, thick * 1.15, thick * 0.9, thick * 1.1, thick * 0.8, thick * 0.55, 0.0], ramp, 5)


## A dragon's or naga's body along [param path]: scales over a pale belly, a crest of fins
## up its back. [param belly_to]: the way the belly faces at a point (Callable(i) -> Vector3).
static func serpent(b: Dictionary, path: Array, radii: Array, hide: Array, belly: Color, fin: Color, belly_to: Callable, fins := 0, fin_long := 1.6, sides := 8) -> void:
	var pts := []
	var cols := []
	var outs := []
	var last := path.size() - 1
	for i in path.size():
		var along: Vector3 = ((path[mini(i + 1, last)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
		var low: Vector3 = belly_to.call(i)
		low = (low - along * low.dot(along)).normalized()
		var x := along.cross(low).normalized()
		var r: float = maxf(radii[mini(i, radii.size() - 1)], 0.0004)
		var line := []
		var tint := []
		var out := []
		for k in sides + 1:
			# (Two points at each edge of the belly keep it crisp.)
			var a := TAU * k / sides
			var d := low * cos(a) + x * sin(a)
			line.append((path[i] as Vector3) + d * r)
			tint.append(belly if cos(a) > 0.6 else T.shade(hide, float(i) / last).lightened(0.1 * maxf(0.0, -cos(a))))
			out.append(d)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)
	for k in fins:
		var f := (k + 0.5) / fins * last
		var i := mini(int(f), last - 1)
		var p: Vector3 = (path[i] as Vector3).lerp(path[i + 1], f - i)
		var along: Vector3 = ((path[i + 1] as Vector3) - path[i]).normalized()
		var low: Vector3 = belly_to.call(i)
		low = (low - along * low.dot(along)).normalized()
		var r: float = lerpf(radii[mini(i, radii.size() - 1)], radii[mini(i + 1, radii.size() - 1)], f - i)
		blade(b, p - low * r * 0.8, -low - along * 0.7, along.cross(low), r * fin_long, r * 1.1, [fin.darkened(0.2), fin], null, {"shape": "fang", "rows": 3, "ridge": 0.12, "bend": -along * 0.3})


## A great Thai flame: one long tongue swept by [param bend], [param buds] lesser ones
## leaving its [param side] edge (+1 / -1 of dir x normal) and a heart laid on it.
static func flare(b: Dictionary, root: Vector3, dir: Vector3, normal: Vector3, long: float, wide: float, ramp: Array, rim: Variant, heart: Variant, bend: Vector3, side := 1.0, buds := 2, edge := 0.006, solid := false) -> void:
	var d := dir.normalized()
	var x := d.cross(normal).normalized()
	var z := x.cross(d).normalized()
	for k in buds:
		var u := 0.06 + 0.24 * k
		var p := root + d * long * u + bend * long * u * u + x * side * wide * 0.2 - z * wide * 0.06 * (k + 1)
		blade(b, p, (d + bend * u * 1.6) * 0.85 + x * side * 0.6, z, long * (0.56 - 0.1 * k), wide * 0.6, ramp, rim, {"shape": "flame", "rows": 4, "bend": (bend * 0.55 - x * side * 0.24) if bend != Vector3.ZERO else d * 0.3 - x * side * 0.3, "ridge": 0.13 if not solid else 0.24, "edge": edge * 0.85, "back": solid})
	blade(b, root, d, z, long, wide, ramp, rim, {"shape": "flame", "rows": 6, "bend": bend, "ridge": 0.14 if not solid else 0.24, "edge": edge, "back": solid})
	if heart is Color:
		blade(b, root + z * wide * (0.1 if not solid else 0.19) + d * long * 0.07, d, z, long * 0.55, wide * 0.4, [(heart as Color).darkened(0.08), heart], null, {"shape": "flame", "rows": 4, "bend": bend * 0.6, "ridge": 0.2})


## A naga's head looking along the basis' +z, [param s] long: a flat skull drawn to an
## upturned snout, an open jaw, a flame of a crest, lit eyes. [param q]: hide, belly,
## crest, rim, gem.
static func naga(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary) -> void:
	const D := preload("res://characters/regalia/drake_kit.gd")
	var hide: Color = q.hide
	D.hull(b, at, basis, [[-0.42, 0.2, 0.22, 0.02, -0.18], [-0.08, 0.33, 0.33, 0.08, -0.14], [0.26, 0.28, 0.24, 0.06, -0.07], [0.6, 0.18, 0.13, 0.05, -0.02], [0.86, 0.12, 0.2, 0.1, 0.04], [0.98, 0.02, 0.24, 0.2, 0.16]], s, hide, q.belly)
	D.hull(b, at + basis * Vector3(0, -0.13, -0.02) * s, basis * Basis(Vector3.RIGHT, 0.42), [[-0.2, 0.22, 0.02, -0.04, -0.13], [0.35, 0.15, 0.0, -0.03, -0.1], [0.72, 0.03, 0.05, 0.03, 0.0]], s, hide.darkened(0.1), q.belly)
	for side: float in [-1.0, 1.0]:
		stone(b, at + basis * Vector3(side * 0.24, 0.17, 0.2) * s, basis * Basis(Vector3.UP, side * 1.0), Vector3(0.1, 0.08, 0.07) * s, q.gem, q.rim, "round")
		blade(b, at + basis * Vector3(side * 0.1, 0.0, 0.62) * s, basis * Vector3(0, -1, 0.1), basis * Vector3(side, 0, 0.5), 0.2 * s, 0.09 * s, [Color("fffaf0")], null, {"shape": "fang", "rows": 3})
		# The fins behind the jaw.
		blade(b, at + basis * Vector3(side * 0.24, 0.02, -0.12) * s, basis * Vector3(side * 0.9, 0.35, -0.75), basis * Vector3(side * 0.6, 0.2, 0.8), 0.62 * s, 0.3 * s, [q.crest, q.crest], q.rim, {"shape": "flame", "rows": 4, "bend": basis * Vector3(-side * 0.1, 0.4, 0), "edge": 0.045 * s})
	# The crest: a flame standing on the brow, one behind it.
	blade(b, at + basis * Vector3(0, 0.24, 0.12) * s, basis * Vector3(0, 1, -0.32), basis * Vector3(0, 0.3, 1), 0.98 * s, 0.4 * s, [q.crest, q.crest], q.rim, {"shape": "flame", "rows": 5, "bend": basis * Vector3(0, 0.05, 0.22), "ridge": 0.2, "edge": 0.055 * s})
	for side: float in [-1.0, 1.0]:
		blade(b, at + basis * Vector3(side * 0.12, 0.24, 0.02) * s, basis * Vector3(side * 0.5, 1, -0.5), basis * Vector3(side * 0.4, 0.3, 1), 0.68 * s, 0.28 * s, [q.crest, q.crest], q.rim, {"shape": "flame", "rows": 4, "bend": basis * Vector3(-side * 0.12, 0.1, 0.1), "ridge": 0.2, "edge": 0.045 * s})


## A tiger's head looking along the basis' +z, [param s] wide: brow stripes, a pale muzzle,
## fangs, round ears and a ruff. [param q]: fur, stripe, cream, gem, rim. [param jaw]: with
## its lower jaw, the mouth open.
static func tiger(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary, jaw := true) -> void:
	var fur: Color = q.fur
	var cream := Color(q.cream as Color, 1.0)
	var skin := Color(fur, 1.0)
	var dark: Color = q.stripe
	# The ruff.
	for side: float in [-1.0, 1.0]:
		for k in 4:
			var a := deg_to_rad(34.0 - 34.0 * k)
			var d := basis * Vector3(side * cos(a), sin(a), -0.35)
			blade(b, at + basis * Vector3(side * 0.28 * cos(a), 0.26 * sin(a), -0.02) * s, d, basis * Vector3(side * 0.35, 0.1, 1), 0.48 * s, 0.32 * s, [fur, fur, q.cream], null, {"shape": "flame", "rows": 3, "bend": basis * Vector3(0, -0.12, 0), "ridge": 0.16})
	A.ball(b, at, basis, Vector3(0.42, 0.38, 0.4) * s, [skin.lightened(0.08), skin, skin.darkened(0.12)], false, 10, 6)
	A.ball(b, at + basis * Vector3(0, 0.03, 0.32) * s, basis, Vector3(0.16, 0.2, 0.2) * s, [skin], false, 7, 4)
	for side: float in [-1.0, 1.0]:
		A.ball(b, at + basis * Vector3(side * 0.1, -0.1, 0.4) * s, basis, Vector3(0.15, 0.12, 0.15) * s, [cream], false, 7, 4)
		blade(b, at + basis * Vector3(side * 0.12, -0.16, 0.48) * s, basis * Vector3(0, -1, 0.12), basis * Vector3(side * 0.3, 0, 1), 0.27 * s, 0.1 * s, [Color("fffaf0")], null, {"shape": "fang", "rows": 3, "ridge": 0.4})
		stone(b, at + basis * Vector3(side * 0.2, 0.1, 0.33) * s, basis * Basis(Vector3.UP, side * 0.55) * Basis(Vector3.BACK, side * 0.35), Vector3(0.09, 0.055, 0.06) * s, q.gem, dark, "eye")
		# Ears, then the stripes of brow and cheek.
		blade(b, at + basis * Vector3(side * 0.25, 0.22, 0.02) * s, basis * Vector3(side * 0.55, 1, -0.05), basis * Vector3(side * 0.15, 0.1, 1), 0.36 * s, 0.32 * s, [fur, fur, dark], q.rim, {"shape": "petal", "rows": 5, "ridge": -0.1, "edge": 0.03 * s})
		blade(b, at + basis * Vector3(side * 0.27, 0.27, 0.045) * s, basis * Vector3(side * 0.55, 1, -0.05), basis * Vector3(side * 0.15, 0.1, 1), 0.2 * s, 0.18 * s, [cream], null, {"shape": "petal", "rows": 3, "ridge": -0.1})
		for k in 2:
			blade(b, at + basis * Vector3(side * (0.1 + 0.09 * k), 0.37 - 0.05 * k, 0.17 + 0.03 * k) * s, basis * Vector3(side * 0.42, -0.62, 0.62), basis * Vector3(side * 0.25, 0.75, 0.7), (0.24 - 0.03 * k) * s, 0.09 * s, [dark], null, {"shape": "flame", "rows": 3, "ridge": 0.3})
			blade(b, at + basis * Vector3(side * 0.4, 0.02 - 0.13 * k, 0.12) * s, basis * Vector3(-side * 0.55, 0.05, 0.8), basis * Vector3(side, 0.1, 0.6), 0.2 * s, 0.08 * s, [dark], null, {"shape": "flame", "rows": 3, "ridge": 0.3})
	blade(b, at + basis * Vector3(0, 0.4, 0.12) * s, basis * Vector3(0, -0.55, 0.8), basis * Vector3(0, 0.8, 0.6), 0.28 * s, 0.09 * s, [dark], null, {"shape": "spear", "rows": 3, "ridge": 0.3})
	A.ball(b, at + basis * Vector3(0, 0.0, 0.52) * s, basis, Vector3(0.09, 0.06, 0.05) * s, [dark], false, 6, 3)
	if jaw:
		A.ball(b, at + basis * Vector3(0, -0.22, 0.3) * s, basis, Vector3(0.17, 0.1, 0.17) * s, [Color("8a1a14")], false, 7, 4)
		A.ball(b, at + basis * Vector3(0, -0.33, 0.26) * s, basis, Vector3(0.19, 0.08, 0.2) * s, [cream], false, 8, 4)
