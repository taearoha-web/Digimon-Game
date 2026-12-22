extends RefCounted
## The dragon-rider's tools: dragon heads, courses of scale mail, swept fins, thunderbolts
## and streaming pennon tails. On top of the plate-smith's heavy_kit.
const K := preload("res://characters/regalia/heavy_kit.gd")


## A skin over cross sections along the basis' +z: [param secs] of [z, half width, top y,
## side y, bottom y], creased along the top.
static func hull(b: Dictionary, at: Vector3, basis: Basis, secs: Array, s: float, back: Color, belly: Color) -> void:
	var pts := []
	var cols := []
	var outs := []
	for q in secs:
		var line := []
		var tint := []
		var out := []
		for v in [[0.0, q[4], belly, Vector3(0, -1, 0)], [-0.72, lerpf(q[4], q[3], 0.35), belly, Vector3(-0.5, -0.8, 0)], [-1.0, q[3], back, Vector3(-1, 0.1, 0)], [-0.5, lerpf(q[3], q[2], 0.8), back, Vector3(-0.6, 0.8, 0)], [0.0, q[2], back.lightened(0.2), Vector3(0, 1, 0)], [0.5, lerpf(q[3], q[2], 0.8), back, Vector3(0.6, 0.8, 0)], [1.0, q[3], back, Vector3(1, 0.1, 0)], [0.72, lerpf(q[4], q[3], 0.35), belly, Vector3(0.5, -0.8, 0)], [0.0, q[4], belly, Vector3(0, -1, 0)]]:
			line.append(at + basis * Vector3(float(v[0]) * float(q[1]), v[1], q[0]) * s)
			tint.append((v[2] as Color).darkened(0.1 if float(v[0]) > 0.0 else 0.0))
			out.append(basis * (v[3] as Vector3))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	K.grid(b, pts, cols, outs)


## A dragon's head looking along the basis' +z, [param s] about half its length: a wedge of
## a skull, an open jaw with fangs, lit eyes, swept horns and cheek fins. [param grand] 0
## the small one (buckles, knees), 1 with its fins, 2 with a second pair of horns.
static func dragon(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary, grand := 1) -> void:
	var hide: Color = q.hide
	var horn: Color = q.horn
	hull(b, at, basis, [[-0.5, 0.26, 0.3, 0.08, -0.12], [-0.15, 0.4, 0.44, 0.12, -0.14], [0.2, 0.36, 0.38, 0.1, -0.08], [0.5, 0.24, 0.2, 0.04, -0.05], [0.9, 0.2, 0.17, 0.03, -0.05], [1.12, 0.1, 0.06, 0.0, -0.05]], s, hide, hide.darkened(0.2))
	# The lower jaw hangs open.
	var jaw := basis * Basis(Vector3.RIGHT, 0.4)
	hull(b, at + basis * Vector3(0, -0.14, 0.0) * s, jaw, [[-0.2, 0.28, 0.02, -0.04, -0.16], [0.4, 0.2, 0.0, -0.03, -0.12], [0.86, 0.1, 0.02, 0.0, -0.06]], s, hide.darkened(0.1), hide.darkened(0.25))
	for side in [-1.0, 1.0]:
		var spot := func(x: float, y: float, z: float) -> Vector3: return at + basis * Vector3(x * side, y, z) * s
		# Eye under a hard brow.
		var c: Color = q.gem
		K.grid(b, [[spot.call(0.35, 0.27, 0.12), spot.call(0.27, 0.2, 0.42)], [spot.call(0.4, 0.14, 0.14), spot.call(0.29, 0.13, 0.4)]], [[c.lightened(0.4), c.lightened(0.4)], [c, c]], basis * Vector3(side, 0.2, 0.3), true)
		K.tuft(b, spot.call(0.2, 0.26, 0.5), (basis * Vector3(side * 0.32, 0.36, -1)).normalized(), (basis * Vector3(side * 0.7, 1, 0.2)).normalized(), 0.62 * s, 0.2 * s, horn.darkened(0.15), horn, 0.0, 0.0, false, 2)
		# The horn, sweeping back and up.
		var path := Tailor.curve([spot.call(0.2, 0.3, -0.1), spot.call(0.32, 0.5, -0.55), spot.call(0.4, 0.6, -1.0), spot.call(0.38, 0.92, -1.4)], 1 if grand == 0 else 2)
		var radii := []
		for k in path.size():
			radii.append(0.11 * s * (1.0 - pow(float(k) / (path.size() - 1), 1.4)) + 0.002)
		Tailor.horn(b, path, radii, [horn.darkened(0.2), horn, horn.lightened(0.3)], false, 5)
		# Fangs.
		K.tuft(b, spot.call(0.12, -0.02, 0.98), basis * Vector3(0, -1, 0.05), (basis * Vector3(side, 0, 0.6)).normalized(), 0.2 * s, 0.09 * s, Color("fffaf0"), Color.WHITE, 0.0, 0.0, false, 1)
		if grand >= 1:
			for k in 3:
				K.tuft(b, spot.call(0.34, 0.08 - 0.08 * k, -0.2), (basis * Vector3(side * (0.75 - 0.1 * k), 0.4 - 0.42 * k, -0.8)).normalized(), (basis * Vector3(side * 0.8, 0.2, 0.7)).normalized(), (0.66 - 0.1 * k) * s, 0.24 * s, hide, q.fin, 0.0, 0.0, false, 2)
		if grand >= 2:
			var low := Tailor.curve([spot.call(0.32, 0.16, -0.2), spot.call(0.6, 0.16, -0.5), spot.call(0.72, 0.36, -0.9)], 2)
			var thin := []
			for k in low.size():
				thin.append(0.08 * s * (1.0 - pow(float(k) / (low.size() - 1), 1.4)) + 0.002)
			Tailor.horn(b, low, thin, [horn.darkened(0.2), horn, horn.lightened(0.3)], false, 5)


## Scale mail: courses of pointed scales over a shell, [param rows] of Vector4(y, radius
## x, radius z, centre z) for the head of each course, [param n] scales round.
static func mail(b: Dictionary, rows: Array, n: int, drop: float, root: Color, tip: Color, from := -180.0, to := 180.0) -> void:
	for i in rows.size():
		var q: Vector4 = rows[i]
		var pts := [[], [], []]
		var cols := [[], [], []]
		var outs := [[], [], []]
		var steps := n * 2
		for j in steps + 1:
			var odd := (j + i) % 2 == 1
			var a := deg_to_rad(lerpf(from, to, float(j) / steps))
			var tone := root.lerp(tip, 0.12 * float(i))
			for e in 3:
				var y: float = q.x - drop * [0.0, 0.55, 1.35 if odd else 0.62][e]
				var r: float = [0.0, 0.005, 0.009 if odd else 0.002][e]
				pts[e].append(Vector3(sin(a) * (q.y + r), y, cos(a) * (q.z + r) + q.w))
				cols[e].append([tone.darkened(0.28), tone.lightened(0.04 if odd else 0.0), tip if odd else tone.darkened(0.2)][e])
				outs[e].append(Vector3(sin(a), 0, cos(a)))
		K.grid(b, pts, cols, outs)


## A fan of swept fins: blades of [param length] from [param at], turning from the way
## [param first] to the way [param last], joined by a membrane of [param web] when a colour.
static func fins(b: Dictionary, at: Vector3, first: Vector3, last: Vector3, normal: Vector3, n: int, length: float, width: float, root: Color, tip: Color, web: Variant = null, fall := 0.4, glow_tip := false) -> void:
	var tips := []
	for k in n:
		var u := float(k) / maxi(n - 1, 1)
		var dir := first.slerp(last, u).normalized()
		var long := length * (1.0 - fall * u)
		tips.append([at, dir, long])
		K.tuft(b, at + normal * 0.002, dir, normal, long, width, root, tip, 0.0, 0.0, glow_tip and k % 2 == 1, 3)
	if web is Color:
		for k in n - 1:
			var p: Array = tips[k]
			var o: Array = tips[k + 1]
			var a: Vector3 = p[0] + p[1] * p[2] * 0.86
			var c: Vector3 = o[0] + o[1] * o[2] * 0.86
			var m: Vector3 = at + (p[1] + o[1]).normalized() * minf(p[2], o[2]) * 0.62
			K.grid(b, [[at, at, at], [a, m, c]], [[(web as Color).darkened(0.25), (web as Color).darkened(0.25), (web as Color).darkened(0.25)], [web, (web as Color).lightened(0.1), web]], normal)


## A thunderbolt lying in the basis' xy plane, its point down from [param at], [param s]
## long: a gold body with a lit heart.
static func bolt(b: Dictionary, at: Vector3, basis: Basis, s: float, rim: Color, light: Color, thick := 0.05) -> void:
	var shape := [[0.0, -0.06, 0.24], [-0.42, -0.2, 0.06], [-0.44, -0.02, 0.28], [-0.72, -0.12, 0.1], [-0.74, -0.02, 0.2], [-1.12, -0.12, -0.1]]
	for face in [1.0, -1.0]:
		for layer in 2:
			var lines := []
			var cols := []
			for r in shape:
				var mid: float = (float(r[1]) + float(r[2])) * 0.5
				var half: float = (float(r[2]) - float(r[1])) * (0.5 if layer == 0 else 0.24)
				var z: float = (thick if layer == 0 else thick * 1.35) * face
				var c := rim if layer == 0 else light
				lines.append([at + basis * Vector3(mid - half, r[0], 0.0 if layer == 0 else z) * s, at + basis * Vector3(mid, r[0], z) * s, at + basis * Vector3(mid + half, r[0], 0.0 if layer == 0 else z) * s])
				cols.append([c.lightened(0.12), c, c.darkened(0.12)])
			K.grid(b, lines, cols, basis * Vector3(0, 0, face), layer == 1)


## The dragon's eye mark: a slit in a pointed almond with three talons over it.
static func mark(b: Dictionary, at: Vector3, basis: Basis, s: float, color: Color, light: Color) -> void:
	for k in 3:
		var a := deg_to_rad(-38.0 + 38.0 * k)
		K.tuft(b, at + basis * Vector3(sin(a) * 0.2, 0.05, 0.02) * s, basis * Vector3(sin(a), cos(a), 0), basis * Vector3(0, 0, 1), (1.0 if k == 1 else 0.8) * s, 0.46 * s, color, color.lightened(0.3), 0.0, 0.0, false, 2)
	K.tuft(b, at + basis * Vector3(0, 0.12, 0.02) * s, basis * Vector3(0, -1, 0), basis * Vector3(0, 0, 1), 1.1 * s, 0.6 * s, color.darkened(0.08), color.lightened(0.15), 0.0, 0.0, false, 2)
	Tailor.jewel(b, at + basis * Vector3(0, 0.02, 0.16) * s, basis, Vector3(0.36, 0.56, 0.2) * s, light, null, "drop")


## A pennon tail streaming from [param at]: long, bordered, cut to two points.
static func pennon(b: Dictionary, at: Vector3, basis: Basis, length: float, top: float, hem: float, ramp: Array, trim: Color, back := 0.2, cutting := "swallow") -> void:
	K.mantle(b, at, basis, length, top, hem, ramp, trim, {"folds": 2, "back": back, "cut": cutting, "band": 0.011, "wrap": 0.0, "deep": 0.012})
