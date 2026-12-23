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


# --- The great works: wing webs, the dragon's skull, sails, antlers, talons, vajras ---
const P := preload("res://characters/regalia/plate_kit.gd")


## Ribs with a skin between them (a wing, an ear, a sea dragon's fan), seen from both faces:
## [param ribs] of [direction, length] from [param at], [param normal] the face. Options:
## sag (how deep the edge hangs between ribs), cup (the skin's belly), r (a rib's radius),
## claw (how far a rib runs past the skin), band (the border's share).
static func web(b: Dictionary, at: Vector3, normal: Vector3, ribs: Array, skin: Color, edge: Color, bone: Color, o := {}) -> void:
	var sag: float = o.get("sag", 0.2)
	var cup: float = o.get("cup", 0.0)
	var r: float = o.get("r", 0.008)
	var claw: float = o.get("claw", 0.1)
	var band: float = 1.0 - float(o.get("band", 0.13))
	var tip: Color = o.get("tip", skin.lightened(0.16))
	var far := 0.0
	for rib in ribs:
		far = maxf(far, float(rib[1]))
	var cells: int = o.get("cells", 4 if far > 0.2 else 2)
	for face in [1.0, -1.0]:
		for k in ribs.size() - 1:
			var a: Vector3 = (ribs[k][0] as Vector3).normalized() * float(ribs[k][1])
			var c: Vector3 = (ribs[k + 1][0] as Vector3).normalized() * float(ribs[k + 1][1])
			var pts := []
			var cols := []
			for q in [[0.03, skin.darkened(0.35)], [0.5, skin], [band, tip], [band, edge.darkened(0.06)], [1.0, edge.lightened(0.12)]]:
				var line := []
				var tint := []
				for j in cells + 1:
					var v := float(j) / cells
					var d := a.lerp(c, v)
					var u: float = q[0]
					line.append(at + d * u * (1.0 - sag * sin(PI * v) * u) + normal * (cup * sin(PI * v) * u * d.length() + 0.0016 * face))
					tint.append((q[1] as Color).darkened(0.1 * sin(PI * v)))
				pts.append(line)
				cols.append(tint)
			K.grid(b, pts, cols, normal * face)
	for rib in ribs:
		var d: Vector3 = (rib[0] as Vector3).normalized() * float(rib[1])
		Tailor.horn(b, [at, at + d * 0.5 + normal * cup * 0.1 * d.length(), at + d * (1.0 + claw)], [r, r * 0.86, 0.0006], [bone.darkened(0.1), bone, bone.lightened(0.25)], false, 5)


## The dragon's skull worn over the brow and the crown of the head: a snout above the
## forehead, two lit eyes under gold brows, a ridge that runs back between them; the hair
## shows on both sides. [param at] the middle of the head, [param r] its radius there.
static func skull(b: Dictionary, at: Vector3, tilt: Basis, r: float, q: Dictionary, o := {}) -> void:
	var plate: Color = o.get("plate", q.hide)
	var trim: Color = q.trim
	var wide: float = o.get("wide", 1.0)
	var spot := func(deg: float, x: float, lift: float) -> Vector3:
		var a := deg_to_rad(deg)
		return at + tilt * (Vector3(0, sin(a), cos(a)) * (sqrt(maxf(r * r - x * x, 0.0001)) + lift) + Vector3(x, 0, 0))
	var rows := [[7.0, 0.016, 0.014, 0.006], [11.0, 0.034, 0.034, 0.012], [20.0, 0.04, 0.034, 0.014], [30.0, 0.048, 0.026, 0.014], [40.0, 0.072, 0.03, 0.012], [52.0, 0.084, 0.03, 0.01], [74.0, 0.076, 0.02, 0.008], [102.0, 0.058, 0.014, 0.006], [132.0, 0.036, 0.01, 0.005], [154.0, 0.008, 0.006, 0.004]]
	var pts := []
	var cols := []
	var outs := []
	for row in rows:
		var line := []
		var tint := []
		var out := []
		var w: float = float(row[1]) * wide
		for c in [[-1.0, 0.0, trim.darkened(0.15)], [-0.9, 0.35, trim.lightened(0.14)], [-0.78, 0.3, trim], [-0.78, 0.3, plate.darkened(0.12)], [-0.42, 0.72, plate.lightened(0.02)], [0.0, 1.0, plate.lightened(0.2)], [0.42, 0.72, plate.lightened(0.02)], [0.78, 0.3, plate.darkened(0.12)], [0.78, 0.3, trim], [0.9, 0.35, trim.lightened(0.14)], [1.0, 0.0, trim.darkened(0.15)]]:
			var x: float = float(c[0]) * w
			var p: Vector3 = spot.call(row[0], x, lerpf(row[3], row[2], c[1]) if c[1] > 0.0 else 0.0)
			line.append(p)
			tint.append(c[2])
			out.append((tilt.inverse() * (p - at) + Vector3(x * 3.0, 0, 0)).normalized())
		pts.append(line)
		cols.append(tint)
		outs.append(out.map(func(v: Vector3) -> Vector3: return tilt * v))
	K.grid(b, pts, cols, outs)
	var light: Color = q.gem
	for side in [-1.0, 1.0]:
		# The eye, a nostril, a fang at the lip.
		P.tress(b, spot.call(31.0, side * 0.034 * wide, 0.021), (spot.call(45.0, side * 0.064 * wide, 0.022) - spot.call(31.0, side * 0.034 * wide, 0.021)).normalized(), (tilt * Vector3(side * 0.6, 0.6, 0.7)).normalized(), 0.056, 0.026, light.lightened(0.45), light, 0.0, 0.0, {"rows": 3, "glow": true, "belly": 0.45, "start": 0.3})
		P.tress(b, spot.call(29.0, side * 0.02 * wide, 0.034), (spot.call(56.0, side * 0.074 * wide, 0.034) - spot.call(29.0, side * 0.02 * wide, 0.034)).normalized(), (tilt * Vector3(side * 0.5, 1.0, 0.4)).normalized(), 0.13 * wide, 0.04, q.horn.darkened(0.08), q.horn.lightened(0.14), 0.1 * side, 0.12, {"rows": 3, "start": 0.7})
		K.boss(b, spot.call(12.0, side * 0.016 * wide, 0.034), tilt * Basis(Vector3.UP, side * 0.5) * Basis(Vector3.RIGHT, -0.5), 0.011, 0.008, q.horn, 6)
		P.tress(b, spot.call(11.0, side * 0.026 * wide, 0.018), tilt * Vector3(side * 0.12, -1, 0.05).normalized(), tilt * Vector3(side * 0.3, 0, 1).normalized(), 0.034, 0.016, Color("fff6df"), Color("fffdf4"), 0.0, 0.0, {"rows": 2, "start": 0.9})


## A sail along the crown of the head from [param from] to [param to] (degrees, 90 the top):
## ribs with a scalloped skin, both faces. [param high]: a Callable of 0…1 for the height.
static func sail(b: Dictionary, at: Vector3, tilt: Basis, r: float, from: float, to: float, n: int, high: Callable, sweep: float, skin: Color, edge: Color, bone: Color, cells := 3) -> void:
	var tip := func(u: float) -> Array:
		var a := deg_to_rad(lerpf(from, to, u))
		var h: float = high.call(u)
		var foot := Vector3(0, sin(a), cos(a)) * r
		var lean := a + sweep
		return [foot, Vector3(0, sin(lean), cos(lean)) * h]
	for face in [1.0, -1.0]:
		for k in n - 1:
			var p: Array = tip.call(float(k) / (n - 1))
			var o: Array = tip.call(float(k + 1) / (n - 1))
			var pts := []
			var cols := []
			for q in [[0.0, skin.darkened(0.35)], [0.5, skin], [0.86, skin.lightened(0.14)], [0.86, edge.darkened(0.06)], [1.0, edge.lightened(0.12)]]:
				var line := []
				var tint := []
				for j in cells + 1:
					var v := float(j) / cells
					var u: float = q[0]
					line.append(at + tilt * ((p[0] as Vector3).lerp(o[0], v) + (p[1] as Vector3).lerp(o[1], v) * u * (1.0 - 0.24 * sin(PI * v) * u) + Vector3(0.002 * face, 0, 0)))
					tint.append((q[1] as Color).darkened(0.1 * sin(PI * v)))
				pts.append(line)
				cols.append(tint)
			K.grid(b, pts, cols, tilt * Vector3(face, 0, 0))
	for k in n:
		var p: Array = tip.call(float(k) / (n - 1))
		Tailor.horn(b, [at + tilt * p[0], at + tilt * ((p[0] as Vector3) + (p[1] as Vector3) * 0.5), at + tilt * ((p[0] as Vector3) + (p[1] as Vector3) * 1.12)], [0.009, 0.008, 0.0006], [bone.darkened(0.1), bone, bone.lightened(0.25)], false, 5)


## A horn through [param pts], ringed near its root, [param r] thick there.
static func horn(b: Dictionary, pts: Array, r: float, color: Color, rings := 3, steps := 3, sides := 6) -> void:
	var path := Tailor.curve(pts, steps)
	var radii := []
	var ramp := []
	for k in path.size():
		var u := float(k) / (path.size() - 1)
		radii.append(r * (1.0 - pow(u, 1.7)) * (1.12 if k % 2 == 1 and k <= rings * 2 else 1.0) + 0.0012)
	ramp = [color.darkened(0.2), color, color.lightened(0.16), color.lightened(0.3)]
	Tailor.horn(b, path, radii, ramp, false, sides)


## A thunderbolt from [param at] along [param dir], [param s] long, its flat along [param
## normal].
static func strike(b: Dictionary, at: Vector3, dir: Vector3, normal: Vector3, s: float, rim: Color, light: Color, thick := 0.05) -> void:
	var y := -dir.normalized()
	var x := y.cross(normal).normalized()
	bolt(b, at, Basis(x, y, x.cross(y)), s, rim, light, thick)


## Indra's vajra head standing on the basis' +y: a lotus foot, four claws that close over a
## heart of lightning, [param s] tall.
static func vajra(b: Dictionary, at: Vector3, basis: Basis, s: float, trim: Color, field: Color, light: Color, claws := 4, sides := 5) -> void:
	Tailor.turn(b, at, basis, [Vector2(0.06, 0.1) * s, Vector2(0.17, 0.06) * s, Vector2(0.2, 0.0) * s, Vector2(0.13, -0.07) * s, Vector2(0.05, -0.1) * s], [trim.lightened(0.1), trim.lightened(0.2), field, trim, trim.darkened(0.2)], 8)
	Tailor.turn(b, at, basis, [Vector2(0.0005, 0.78) * s, Vector2(0.09, 0.5) * s, Vector2(0.12, 0.34) * s, Vector2(0.06, 0.12) * s], [light.lightened(0.5), light.lightened(0.2), light, light.lightened(0.3)], 6, true)
	for k in claws:
		var a := TAU * (k + 0.5) / claws
		var out := Vector3(sin(a), 0, cos(a))
		var path := Tailor.curve([at + basis * (out * 0.1 + Vector3(0, 0.02, 0)) * s, at + basis * (out * 0.32 + Vector3(0, 0.2, 0)) * s, at + basis * (out * 0.34 + Vector3(0, 0.52, 0)) * s, at + basis * (out * 0.17 + Vector3(0, 0.82, 0)) * s, at + basis * (out * 0.05 + Vector3(0, 1.0, 0)) * s], 2)
		var radii := []
		for j in path.size():
			var u := float(j) / (path.size() - 1)
			radii.append(s * (0.064 * (1.0 - 0.8 * u) + (0.022 if absf(u - 0.25) < 0.07 else 0.0)) + 0.0008)
		Tailor.horn(b, path, radii, [trim.darkened(0.12), trim, trim.lightened(0.14), trim.lightened(0.3)], false, sides)


## The three claws of a dragon's foot at the toe of a shoe.
static func talons(b: Dictionary, at: Vector3, s: float, color: Color) -> void:
	for x in [-1.0, 0.0, 1.0]:
		var out: Vector3 = Vector3(x * 0.42, 0, 1).normalized()
		var root: Vector3 = at + Vector3(x * 0.05, 0.0, -0.016 * absf(x)) * (s / 0.05)
		Tailor.horn(b, [root - out * 0.3 * s, root + out * 0.3 * s + Vector3(0, 0.12, 0) * s, root + out * 0.86 * s + Vector3(0, -0.42, 0) * s], [0.3 * s, 0.26 * s, 0.0008], [color.darkened(0.1), color, color.lightened(0.3)], false, 6)


## A row of dragon scales, each a pointed plate with a raised rim: hung from the head of
## every ground map in [param maps].
static func plates(b: Dictionary, maps: Array, w: float, long: float, field: Color, trim: Color, style := "scale") -> void:
	var line := K.outline([Vector2(0, 0.0), Vector2(w * 0.8, 0.0), Vector2(w, -long * 0.36), Vector2(w * 0.7, -long * 0.72), Vector2(0, -long)])
	match style:
		"fin": line = K.outline([Vector2(0, 0.0), Vector2(w * 0.6, 0.0), Vector2(w * 0.9, -long * 0.5), Vector2(w * 0.6, -long * 0.62), Vector2(w * 0.56, -long * 0.84), Vector2(0, -long)])
		"feather": line = K.outline([Vector2(0, 0.0), Vector2(w * 0.62, -long * 0.04), Vector2(w * 0.94, -long * 0.42), Vector2(w * 0.86, -long * 0.78), Vector2(0, -long)])
		"bolt": line = [Vector2(-w * 0.7, 0), Vector2(w * 0.9, 0), Vector2(w * 0.6, -long * 0.36), Vector2(w, -long * 0.36), Vector2(-w * 0.3, -long), Vector2(-w * 0.05, -long * 0.52), Vector2(-w * 0.55, -long * 0.52)]
		"prong": line = K.outline([Vector2(0, 0.0), Vector2(w, 0.0), Vector2(w * 0.7, -long * 0.3), Vector2(w * 0.9, -long * 0.62), Vector2(w * 0.3, -long * 0.8), Vector2(0, -long)])
	for map in maps:
		P.framed(b, map, line, w * 0.16, w * 0.18, trim, field, Vector2(0, -long * 0.38), 0.7)
