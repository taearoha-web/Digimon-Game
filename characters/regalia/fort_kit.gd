extends RefCounted
## The mason's tools of the defender: battlements, turrets with roofs and pennants, the
## castle mark, grown ice. On top of the plate-smith's heavy_kit.
const K := preload("res://characters/regalia/heavy_kit.gd")


## A block standing on [param at] along the basis' y, narrowing by [param taper] to its top.
static func block(b: Dictionary, at: Vector3, basis: Basis, size: Vector3, color: Color, taper := 1.0, glow := false) -> void:
	var c := []
	for y in 2:
		var s := 0.5 if y == 0 else 0.5 * taper
		for p in [[-1, 1], [1, 1], [1, -1], [-1, -1]]:
			c.append(at + basis * Vector3(p[0] * size.x * s, size.y * y, p[1] * size.z * s))
	for k in 4:
		var n := (k + 1) % 4
		var out: Vector3 = basis * [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)][k]
		var tone := color if k == 0 else color.darkened(0.12)
		K.grid(b, [[c[4 + k], c[4 + n]], [c[k], c[n]]], [[tone.lightened(0.14), tone.lightened(0.14)], [tone, tone]], out, glow)
	K.grid(b, [[c[4], c[5]], [c[7], c[6]]], [[color.lightened(0.28), color.lightened(0.28)], [color.lightened(0.2), color.lightened(0.2)]], basis.y, glow)


## Merlons round an ellipse [param r] (x, z), [param n] of them between two angles
## (degrees, 0 in front), leaning out by [param lean] degrees.
static func battlement(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, n: int, size: Vector3, color: Color, from := -180.0, to := 180.0, lean := 0.0, taper := 0.9) -> void:
	for k in n:
		var a := deg_to_rad(lerpf(from, to, (k + 0.5) / n))
		block(b, at + basis * Vector3(sin(a) * r.x, 0, cos(a) * r.y), basis * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, deg_to_rad(lean)), size, color, taper)


## A turret: a drum [param r] wide and [param h] high flaring into a parapet, lit windows,
## merlons, and from [param roof] > 0 a pointed roof that high with a gold ball, and a
## pennant on it when [param flag] is a colour.
static func turret(b: Dictionary, at: Vector3, basis: Basis, r: float, h: float, wall: Color, trim: Color, light: Color, roof := 0.0, roof_color := Color.WHITE, flag: Variant = null, side := 1.0, sides := 8) -> void:
	Tailor.turn(b, at, basis, [Vector2(r * 0.9, h), Vector2(r * 1.24, h), Vector2(r * 1.24, h * 0.8), Vector2(r * 1.2, h * 0.78), Vector2(r * 0.94, h * 0.62), Vector2(r, 0.0), Vector2(r * 0.2, -r * 0.9)], [wall.lightened(0.15), trim.lightened(0.1), trim, wall.darkened(0.2), wall.lightened(0.12), wall, wall.darkened(0.25)], sides)
	battlement(b, at + basis * Vector3(0, h * 0.98, 0), basis, Vector2(r, r) * 1.08, 6, Vector3(r * 0.6, r * 0.5, r * 0.32), wall.lightened(0.12))
	for k in 3:
		var a := deg_to_rad(-65.0 + 65.0 * k)
		var out := basis * Basis(Vector3.UP, a)
		block(b, at + out * Vector3(0, h * 0.2, r * 0.97), out, Vector3(r * 0.34, h * 0.34, r * 0.1), light, 0.6, true)
	if roof > 0.0:
		var top := at + basis * Vector3(0, h, 0)
		Tailor.turn(b, top, basis, [Vector2(0.0005, roof), Vector2(r * 0.3, roof * 0.55), Vector2(r * 0.82, r * 0.2), Vector2(r * 0.7, 0.0)], [roof_color.lightened(0.35), roof_color.lightened(0.1), roof_color, roof_color.darkened(0.3)], sides)
		if flag is Color:
			var pole := top + basis * Vector3(0, roof * 0.9, 0)
			block(b, pole, basis, Vector3(r * 0.12, r * 1.5, r * 0.12), trim, 0.8)
			K.tuft(b, pole + basis * Vector3(0, r * 1.15, 0), (basis * Vector3(side * 0.75, 0.1, -0.6)).normalized(), (basis * Vector3(0.5 * side, 0.0, 0.8)).normalized(), r * 2.3, r * 0.95, flag, (flag as Color).lightened(0.2), 0.12)
			K.tuft(b, pole + basis * Vector3(0, r * 1.15, 0), (basis * Vector3(side * 0.75, 0.1, -0.6)).normalized(), -(basis * Vector3(0.5 * side, 0.0, 0.8)).normalized(), r * 2.3, r * 0.95, flag, (flag as Color).lightened(0.2), -0.12)


## The castle mark in low relief: a tower with three merlons and a lit gate.
static func mark(b: Dictionary, at: Vector3, basis: Basis, s: float, color: Color, light: Variant = null) -> void:
	var line := K.outline([Vector2(0, 1.0), Vector2(0.17, 1.0), Vector2(0.17, 0.66), Vector2(0.4, 0.66), Vector2(0.4, 1.0), Vector2(0.72, 1.0), Vector2(0.72, 0.3), Vector2(0.5, 0.14), Vector2(0.5, -0.62), Vector2(0.72, -0.76), Vector2(0.72, -1.0), Vector2(0, -1.0)])
	for i in line.size():
		line[i] *= s
	K.board(b, at, basis, line, [[1.0, 0.0, color.darkened(0.18)], [0.84, s * 0.2, color.lightened(0.06)], [0.0, s * 0.24, color.lightened(0.2)]], Vector2(0, -s * 0.1))
	if light is Color:
		var gate := K.outline([Vector2(0, 0.16), Vector2(0.18, 0.04), Vector2(0.24, -0.24), Vector2(0.24, -0.86), Vector2(0, -0.86)])
		for i in gate.size():
			gate[i] *= s
		K.board(b, at + basis * Vector3(0, 0, s * 0.27), basis, gate, [[1.0, 0.0, light], [0.0, s * 0.02, (light as Color).lightened(0.4)]], Vector2(0, -s * 0.4), true)


## A little turret for a crown: the same shape in a few planes, one lit window outward.
static func spire(b: Dictionary, at: Vector3, basis: Basis, r: float, h: float, wall: Color, trim: Color, light: Color, roof: float, roof_color: Color) -> void:
	Tailor.turn(b, at, basis, [Vector2(r * 1.24, h), Vector2(r * 1.2, h * 0.72), Vector2(r * 0.9, h * 0.6), Vector2(r, 0.0)], [trim.lightened(0.12), trim, wall.lightened(0.08), wall.darkened(0.1)], 6)
	battlement(b, at + basis * Vector3(0, h * 0.98, 0), basis, Vector2(r, r) * 1.05, 4, Vector3(r * 0.75, r * 0.55, r * 0.34), wall.lightened(0.12), -180.0, 180.0)
	block(b, at + basis * Vector3(0, h * 0.12, r * 0.9), basis, Vector3(r * 0.5, h * 0.42, r * 0.12), light, 0.6, true)
	Tailor.turn(b, at + basis * Vector3(0, h, 0), basis, [Vector2(0.0005, roof), Vector2(r * 0.42, roof * 0.42), Vector2(r * 0.8, 0.0)], [roof_color.lightened(0.35), roof_color.lightened(0.05), roof_color.darkened(0.12)], 6)


## A crystal of grown ice or jade: a six-sided spike from [param at] along [param dir].
static func crystal(b: Dictionary, at: Vector3, dir: Vector3, length: float, r: float, root: Color, tip: Color, glow := false) -> void:
	var y := dir.normalized()
	var x := y.cross(Vector3(0.13, 0.2, 0.97)).normalized()
	var z := x.cross(y)
	var ring := func(k: int, u: float, s: float) -> Vector3:
		var a := TAU * k / 5.0
		return at + y * length * u + (x * cos(a) + z * sin(a)) * r * s
	for k in 5:
		var a := TAU * (k + 0.5) / 5.0
		var out := x * cos(a) + z * sin(a)
		var tone := 0.16 * float(k % 2) + (0.1 if k > 2 else 0.0)
		var c0 := root.darkened(tone)
		var c1 := root.lerp(tip, 0.55).darkened(tone)
		var c2 := tip.darkened(tone * 0.5)
		K.grid(b, [[ring.call(k, 0.0, 0.7), ring.call(k + 1, 0.0, 0.7)], [ring.call(k, 0.62, 1.0), ring.call(k + 1, 0.62, 1.0)]], [[c0, c0], [c1, c1]], out, glow)
		K.grid(b, [[ring.call(k, 0.62, 1.0), ring.call(k + 1, 0.62, 1.0)], [ring.call(k, 1.0, 0.0), ring.call(k + 1, 1.0, 0.0)]], [[c1.lightened(0.15), c1.lightened(0.15)], [c2, c2]], out, glow)


# --- The great works: towers with roofs of their own, gates, lamellar, ramparts ------
const P := preload("res://characters/regalia/plate_kit.gd")


## A roof on [param at]: [param style] "cone", "dome" (an onion), "spire" (hollow and tall)
## or "pagoda" (eaves that turn up at their corners), [param r] the wall's radius under it.
static func roof(b: Dictionary, at: Vector3, basis: Basis, r: float, high: float, color: Color, trim: Color, style := "cone", sides := 8, lite := false) -> void:
	if style == "pagoda":
		for tier in 2:
			var s := r * (1.0 - 0.36 * tier)
			var y0 := high * 0.46 * tier
			var rows := [[0.16, 0.5 if tier == 0 else 0.62, 0.0, color.lightened(0.1)], [0.62, 0.17, 0.0, color], [1.14, 0.05, 0.16, color.darkened(0.08)], [1.14, 0.05, 0.16, trim.lightened(0.05)], [1.3, 0.02, 0.24, trim.lightened(0.15)], [1.2, -0.06, 0.12, trim.darkened(0.25)], [0.7, -0.1, 0.0, trim.darkened(0.4)]]
			var pts := []
			var cols := []
			var outs := []
			for q in rows:
				var line := []
				var tint := []
				var out := []
				for k in 17:
					var a := TAU * k / 16.0
					var corner := pow(absf(sin(a * 2.0)), 3.0)
					var square: float = 1.0 + 0.34 * corner * float(q[0])
					line.append(at + basis * Vector3(sin(a) * s * float(q[0]) * square, y0 + high * float(q[1]) + s * float(q[2]) * 2.0 * corner, cos(a) * s * float(q[0]) * square))
					tint.append((q[3] as Color).darkened(0.12 if k % 2 == 1 and float(q[0]) < 1.1 else 0.0))
					out.append(basis * Vector3(sin(a), 0.8 if float(q[1]) > -0.05 else -1.0, cos(a)))
				pts.append(line)
				cols.append(tint)
				outs.append(out)
			K.grid(b, pts, cols, outs)
		Tailor.turn(b, at + basis * Vector3(0, high * 0.98, 0), basis, [Vector2(0.0005, high * 0.36), Vector2(r * 0.1, high * 0.2), Vector2(r * 0.2, high * 0.12), Vector2(r * 0.08, 0.0)], [trim.lightened(0.3), trim, trim.lightened(0.15), trim.darkened(0.1)], 5)
		return
	var shape: Array = {"cone": [[0.0, 1.0], [0.34, 0.58], [0.84, 0.12]], "dome": [[0.0, 1.24], [0.07, 1.02], [0.4, 0.84], [0.86, 0.5], [0.96, 0.24]], "spire": [[0.0, 1.0], [0.13, 0.66], [0.38, 0.3], [0.8, 0.08]]}[style]
	var profile := []
	var ramp := []
	for q in shape:
		profile.append(Vector2(maxf(r * float(q[0]) * 1.08, 0.0005), high * float(q[1])))
		ramp.append(color.lightened(0.22 * float(q[1])))
	if lite:
		profile.append(Vector2(r * 1.2, 0.0))
		ramp.append(color.darkened(0.16))
	else:
		profile.append_array([Vector2(r * 1.02, r * 0.1), Vector2(r * 1.02, r * 0.1), Vector2(r * 1.24, r * 0.02), Vector2(r * 1.12, -r * 0.12)])
		ramp.append_array([color.darkened(0.12), trim, trim.lightened(0.16), trim.darkened(0.2)])
	Tailor.turn(b, at, basis, profile, ramp, sides)
	var ball := high * (0.97 if style != "dome" else 1.2)
	if lite:
		Tailor.turn(b, at + basis * Vector3(0, ball, 0), basis, [Vector2(0.0005, r * 0.9), Vector2(r * 0.24, r * 0.3), Vector2(0.0005, -r * 0.1)], [trim.lightened(0.3), trim.lightened(0.14), trim], 4)
		return
	Tailor.turn(b, at + basis * Vector3(0, ball, 0), basis, [Vector2(0.0005, r * 0.7), Vector2(r * 0.1, r * 0.34), Vector2(r * 0.2, r * 0.16), Vector2(r * 0.06, -r * 0.06)], [trim.lightened(0.3), trim.lightened(0.1), trim.lightened(0.18), trim], 5)


## A round tower from [param at] up: a drum on a gold foot, lit arrow slits, a corbelled
## parapet with merlons. [param q]: plate, trim, gem. Options: roof (a style of [method
## roof]), high (its height), roof_color, windows, merlons, sides, flag (a pennant's colour),
## side, foot (true: it hangs on a corbel that runs to a point).
static func tower(b: Dictionary, at: Vector3, basis: Basis, r: float, h: float, q: Dictionary, o := {}) -> void:
	var wall: Color = o.get("wall", q.plate)
	var trim: Color = q.trim
	var sides: int = o.get("sides", 8)
	var profile := [Vector2(r * 1.02, h), Vector2(r * 1.26, h), Vector2(r * 1.28, h * 0.84), Vector2(r * 1.28, h * 0.84), Vector2(r * 1.22, h * 0.76), Vector2(r * 0.95, h * 0.62), Vector2(r * 0.95, h * 0.62), Vector2(r * 0.98, r * 0.24), Vector2(r * 0.98, r * 0.24), Vector2(r * 1.12, r * 0.14), Vector2(r * 1.1, 0.0)]
	var ramp := [wall.darkened(0.2), wall.lightened(0.16), wall.lightened(0.06), trim, trim.lightened(0.14), trim.darkened(0.2), wall.lightened(0.08), wall.darkened(0.08), trim, trim.lightened(0.12), trim.darkened(0.15)]
	var lite: bool = o.get("lite", false)
	if lite:
		profile = [Vector2(r * 1.02, h), Vector2(r * 1.28, h * 0.96), Vector2(r * 1.24, h * 0.72), Vector2(r * 0.95, h * 0.62), Vector2(r * 0.95, h * 0.62), Vector2(r * 1.0, 0.0)]
		ramp = [trim.darkened(0.1), trim.lightened(0.16), trim.darkened(0.12), trim.darkened(0.25), wall.lightened(0.1), wall.darkened(0.1)]
	if o.get("foot", false):
		profile.append(Vector2(0.004, -r * 1.6))
		ramp.append(trim.lightened(0.1))
	Tailor.turn(b, at, basis, profile, ramp, sides)
	var merlons: int = o.get("merlons", 6)
	if merlons > 0:
		battlement(b, at + basis * Vector3(0, h * 0.99, 0), basis, Vector2(r, r) * 1.13, merlons, Vector3(r * 2.9 / merlons, r * 0.46, r * 0.26), wall.lightened(0.1))
	for k in int(o.get("windows", 3)):
		var a := deg_to_rad(-62.0 + 62.0 * k) if int(o.get("windows", 3)) == 3 else 0.0
		var out := basis * Basis(Vector3.UP, a)
		var ground := P.on(at + out * Vector3(0, h * 0.22, r * 0.97), out)
		P.board(b, ground, K.outline([Vector2(0, h * 0.34), Vector2(r * 0.17, h * 0.2), Vector2(r * 0.17, 0.0), Vector2(0, 0.0)]), [[0.0, r * 0.04, q.gem], [0.0, r * 0.05, (q.gem as Color).lightened(0.45), 0.0]], Vector2(0, h * 0.14), true)
	var high: float = o.get("high", 0.0)
	if high > 0.0:
		var top := at + basis * Vector3(0, h * (1.0 if merlons == 0 else 1.04), 0)
		roof(b, top, basis, r * (0.86 if merlons > 0 else 1.05), high, o.get("roof_color", q.roof), trim, o.get("roof", "cone"), sides, lite)
		if o.get("flag") is Color:
			var flag: Color = o.flag
			var side: float = o.get("side", 1.0)
			var pole := top + basis * Vector3(0, high * 0.95, 0)
			block(b, pole, basis, Vector3(r * 0.1, r * 1.5, r * 0.1), trim, 0.8)
			P.sash(b, [pole + basis * Vector3(0, r * 1.15, 0), pole + basis * Vector3(side * r * 0.8, r * 1.3, -r * 0.3), pole + basis * Vector3(side * r * 1.6, r * 1.05, -r * 0.4), pole + basis * Vector3(side * r * 2.5, r * 1.3, -r * 0.7)], [r * 0.9, r * 0.75, r * 0.05], basis * Vector3(0.2, 0, 1), [flag, flag.lightened(0.15)], trim, 0.16)


## A castle gate in relief on [param map], [param w] half its width and [param h] its height
## from the ground at [param at]: an arch of plate in a gold frame, the light behind the
## portcullis, a keystone. [param point]: a pointed arch.
static func gate(b: Dictionary, map: Callable, at: Vector2, w: float, h: float, z: float, q: Dictionary, point := false, bars := 3, frame: Variant = null) -> void:
	var trim: Color = q.trim
	var stone: Color = frame if frame is Color else q.plate
	var arch := func(s: float, t: float) -> Array:
		var half := [Vector2(0, h * t), Vector2(w * 0.62 * s, h * (t - 0.12)), Vector2(w * s, h * (0.72 * t)), Vector2(w * s, 0.0), Vector2(0, 0.0)]
		if point:
			half = [Vector2(0, h * t * 1.12), Vector2(w * 0.42 * s, h * (t - 0.12)), Vector2(w * 0.86 * s, h * 0.76 * t), Vector2(w * s, h * 0.52 * t), Vector2(w * s, 0.0), Vector2(0, 0.0)]
		var out := []
		for v in K.outline(half):
			out.append((v as Vector2) + at)
		return out
	var line: Array = arch.call(1.0, 1.0)
	P.board(b, map, line, [[0.0, z, trim.darkened(0.2)], [w * 0.06, z + w * 0.3, trim.lightened(0.14)], [w * 0.17, z + w * 0.3, trim], [w * 0.17, z + w * 0.24, stone.darkened(0.1)], [w * 0.36, z + w * 0.24, stone.lightened(0.1)], [w * 0.42, z + w * 0.04, stone.darkened(0.45)]])
	P.board(b, map, inset_of(line, w * 0.4), [[0.0, z + w * 0.06, (q.gem as Color).darkened(0.1)], [0.0, z + w * 0.07, (q.gem as Color).lightened(0.5), 0.0]], at + Vector2(0, h * 0.42), true)
	var iron: Color = q.get("bars", q.dark)
	var inner := w * 0.6
	for k in bars:
		var x := (float(k + 1) / (bars + 1) * 2.0 - 1.0) * inner
		var tall := h * (0.86 - 0.22 * absf(x) / inner)
		_bar(b, map, at + Vector2(x, h * 0.02), at + Vector2(x, tall), w * 0.05, z + w * 0.16, iron)
	for y in ([0.26, 0.54] if bars > 0 else []):
		_bar(b, map, at + Vector2(-inner, h * y), at + Vector2(inner, h * y), w * 0.05, z + w * 0.14, iron)
	P.stone(b, map, at + Vector2(0, h * (0.93 if not point else 1.04)), Vector3(w * 0.16, w * 0.19, z + w * 0.42), q.get("jewel", q.gem), trim, "square")


static func inset_of(line: Array, d: float) -> Array:
	return P.inset(line, d)


static func _bar(b: Dictionary, map: Callable, from: Vector2, to: Vector2, w: float, z: float, color: Color) -> void:
	var side := (to - from).orthogonal().normalized() * w
	var pts := []
	var cols := []
	for u in [0.0, 1.0]:
		var p := from.lerp(to, u)
		pts.append([map.call(Vector3(p.x - side.x, p.y - side.y, z - w)), map.call(Vector3(p.x, p.y, z + w * 0.6)), map.call(Vector3(p.x + side.x, p.y + side.y, z - w))])
		cols.append([color.darkened(0.1), color.lightened(0.22), color])
	K.grid(b, pts, cols, (map.call(Vector3(0, 0, 1)) as Vector3) - (map.call(Vector3.ZERO) as Vector3))


## Courses of lamellar: plates laced side by side on a shell, [param rows] of Vector4(y,
## radius x, radius z, centre z) for the head of each course, [param drop] tall, [param n]
## plates between the angles [param from] and [param to]; every course hangs over the next.
static func lamellar(b: Dictionary, rows: Array, n: int, drop: float, plate: Color, trim: Color, from := -180.0, to := 180.0) -> void:
	for i in rows.size():
		var q: Vector4 = rows[i]
		var pts := []
		var cols := []
		var outs := []
		for e in 4:
			var line := []
			var tint := []
			var out := []
			var u: float = [0.0, 0.8, 0.8, 1.0][e]
			for j in n * 2 + 1:
				var a := deg_to_rad(lerpf(from, to, float(j) / (n * 2)))
				var bump := 0.005 if j % 2 == 1 else 0.0
				var r: float = bump + 0.007 * u + (0.003 if e >= 2 else 0.0)
				line.append(Vector3(sin(a) * (q.y + r), q.x - drop * u * (1.0 if j % 2 == 1 or e < 3 else 0.86), cos(a) * (q.z + r) + q.w))
				var tone: Color = trim if e >= 2 else plate.darkened(0.2 * (1.0 - u))
				tint.append(tone.lightened(0.12) if j % 2 == 1 else tone.darkened(0.3))
				out.append(Vector3(sin(a), 0, cos(a)))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		K.grid(b, pts, cols, outs)


## A standing wall round the neck or the brow between two angles (degrees, 0 in front):
## [param r0] its foot (x, z) and [param r1] its top, from [param y0] to [param y1], walk and
## merlons on it, both its faces.
static func rampart(b: Dictionary, at: Vector3, basis: Basis, r0: Vector2, r1: Vector2, y0: float, y1: float, from: float, to: float, n: int, wall: Color, trim: Color, inner: Color, merlon: Vector3) -> void:
	for face in [1.0, -1.0]:
		var pts := []
		var cols := []
		var outs := []
		for q in ([[0.0, wall.darkened(0.2)], [0.74, wall.lightened(0.05)], [0.74, trim], [0.9, trim.lightened(0.15)], [1.0, trim.darkened(0.12)]] if face > 0.0 else [[0.0, inner.darkened(0.3)], [0.86, inner], [0.86, trim.darkened(0.1)], [1.0, trim]]):
			var u: float = q[0]
			var line := []
			var tint := []
			var out := []
			for k in n + 1:
				var a := deg_to_rad(lerpf(from, to, float(k) / n))
				var r: Vector2 = r0.lerp(r1, u) + Vector2.ONE * (0.004 * face + (0.004 if u > 0.8 and face > 0.0 else 0.0))
				line.append(at + basis * Vector3(sin(a) * r.x, lerpf(y0, y1, u), cos(a) * r.y))
				tint.append(q[1])
				out.append(basis * Vector3(sin(a), 0.1, cos(a)) * face)
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		K.grid(b, pts, cols, outs)
	if merlon.y > 0.0:
		battlement(b, at + basis * Vector3(0, y1 - 0.001, 0), basis, r1, n, merlon, wall.lightened(0.1), from, to, rad_to_deg(atan2(r1.y - r0.y, y1 - y0)), 0.88)


## A cloud with curled lobes on [param map], [param s] half as wide as it is: a puffed board
## with a soft edge, two scrolls laid on it.
static func cloud(b: Dictionary, map: Callable, s: float, color: Color, edge: Color, turn := 1.0) -> void:
	var line := []
	for v in Tailor.curve([Vector3(-1.0, -0.2, 0), Vector3(-0.8, 0.12, 0), Vector3(-0.5, 0.14, 0), Vector3(-0.36, 0.5, 0), Vector3(0.06, 0.56, 0), Vector3(0.3, 0.3, 0), Vector3(0.62, 0.34, 0), Vector3(0.84, 0.04, 0), Vector3(1.3, -0.2, 0), Vector3(0.7, -0.24, 0), Vector3(0.0, -0.34, 0), Vector3(-0.6, -0.3, 0)], 1):
		line.append(Vector2(v.x * turn, v.y) * s)
	if turn < 0.0:
		line.reverse()
	P.board(b, map, line, [[0.0, 0.0, edge.darkened(0.1)], [s * 0.05, s * 0.12, edge], [s * 0.12, s * 0.12, color], [s * 0.2, s * 0.24, color.lightened(0.3), 0.0]], Vector2(0, 0.05 * s))
	P.scroll(b, map, [Vector2(-0.5 * turn, -0.12) * s, Vector2(-0.3 * turn, 0.2) * s, Vector2(0.06 * turn, 0.24) * s, Vector2(0.1 * turn, -0.02) * s, Vector2(-0.12 * turn, 0.0) * s], s * 0.1, s * 0.22, edge, 2)


## A broad square steel shoe over the foot: a toe course and an instep course, [param r]
## half wide and [param z] long from the ankle.
static func sabaton(b: Dictionary, at: Vector3, r: float, z: float, high: float, plate: Color, over: Color, trim: Color, full := 0.0) -> void:
	var bow := 2.6 + 1.6 * full
	for course in 2:
		var tone: Color = plate if course == 0 else over
		var pts := []
		var cols := []
		var outs := []
		var lift := 0.0 if course == 0 else 0.008
		for q in ([[0.86, 0.36, 0], [0.62, 0.72, 0], [0.24, 0.96, 0], [0.24, 1.0, 1], [0.13, 1.05, 2], [0.0, 1.02, 1]] if course == 0 else [[0.98, 0.3, 0], [0.86, 0.56, 0], [0.62, 0.8, 0], [0.62, 0.84, 1], [0.53, 0.89, 2], [0.45, 0.88, 1]]):
			var line := []
			var tint := []
			var out := []
			for k in 13:
				var x := float(k) / 12.0 * 2.0 - 1.0
				var a := deg_to_rad(x * (128.0 if course == 0 else 84.0))
				var c := cos(a)
				var s := sin(a)
				var square := pow(pow(absf(c), bow) + pow(absf(s), bow), -1.0 / bow)
				var u: float = lerpf(float(q[1]), pow(float(q[1]), 0.45), full) if int(q[2]) == 0 else float(q[1])
				line.append(at + Vector3(s * square * (r + lift) * u, high * float(q[0]) + lift, c * square * (z + lift) * u))
				tint.append((tone.lightened(0.18 * float(q[0])) if int(q[2]) == 0 else (trim.lightened(0.14) if int(q[2]) == 2 else trim.darkened(0.08))).darkened(0.12 * absf(x)))
				out.append(Vector3(s, 0.5 + 0.8 * float(q[0]), c))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		K.grid(b, pts, cols, outs)


## Half the width of the foot inside a shoe, on its inner and outer side, by the distance
## before the ankle (every hero body's foot, in its Foot bone's frame).
const FOOT := [[-0.076, 0.0, 0.0], [-0.056, -0.056, 0.04], [-0.01, -0.072, 0.059], [0.03, -0.07, 0.084], [0.07, -0.072, 0.098], [0.112, -0.063, 0.086], [0.136, -0.032, 0.05], [0.146, 0.006, 0.01]]


## A closed plate shoe on the foot itself (the Foot bone's frame, [param side] 1 the left):
## heel, instep and toe in one shell from the ankle down, a gold welt, a sole under it, a
## second plate over the instep. Options: toe (metres longer in the middle, a point), lite
## (no instep plate), sole.
static func shoe(b: Dictionary, side: float, plate: Color, over: Color, trim: Color, o := {}) -> void:
	var line := []
	for f in FOOT:
		line.append(Vector2(f[2], f[0]))
	for i in range(FOOT.size() - 2, 0, -1):
		line.append(Vector2(FOOT[i][1], FOOT[i][0]))
	line.append(line[0])
	var toe: float = o.get("toe", 0.0)
	var under: Color = o.get("sole", Color("2c2018"))
	# The ground runs a little downhill to the toes in the bone's frame.
	var ground := func(z: float) -> float: return -0.0705 - 0.19 * z
	var spot := func(v: Vector2, u: float, out: float) -> Vector3:
		var tip := v + Vector2(0.0, toe * pow(clampf(v.y / 0.144, 0.0, 1.0), 6.0))
		var from := (v - Vector2(0.006, 0.02)).normalized()
		var ankle := Vector2(0.002 + from.x * 0.052, from.y * 0.056 + (0.004 if from.y < 0.0 else 0.0))
		var at := ankle.lerp(tip, pow(u, 0.52)) + from * out
		var top := 0.03 + 0.004 * from.y
		return Vector3(at.x * side, lerpf(top, float(ground.call(at.y)) + 0.012, pow(u, 1.5)), at.y)
	var rows := [[0.0, 0.0, plate.lightened(0.16)], [0.42, 0.001, plate.lightened(0.05)], [0.86, 0.001, plate.darkened(0.12)], [0.86, 0.004, trim.darkened(0.08)], [0.96, 0.0085, trim.lightened(0.16)], [1.0, 0.005, trim.darkened(0.14)]]
	var pts := []
	var cols := []
	var outs := []
	for r in rows:
		var row := []
		var tint := []
		var out := []
		for v: Vector2 in line:
			row.append(spot.call(v, r[0], r[1]))
			tint.append((r[2] as Color).darkened(0.1 * absf(v.x) / 0.09))
			var from := (v - Vector2(0.006, 0.02)).normalized()
			out.append(Vector3(from.x * side, 0.9 - 0.6 * float(r[0]), from.y))
		pts.append(row)
		cols.append(tint)
		outs.append(out)
	K.grid(b, pts, cols, outs)
	# The sole: a dark edge under the welt, the tread closed under the foot.
	var foot := []
	var dark := []
	var down := []
	for r in [[1.0, 0.002, under.lightened(0.08), 0.0], [1.0, -0.013, under.lightened(0.06), -0.8], [0.0, -0.014, under.lightened(0.14), -1.0]]:
		var row := []
		var tint := []
		var out := []
		for v: Vector2 in line:
			var edge: Vector3 = spot.call(v, 1.0, 0.003)
			var from := (v - Vector2(0.006, 0.02)).normalized()
			var z := lerpf(0.03, edge.z, r[0])
			row.append(Vector3(lerpf(0.012 * side, edge.x, r[0]), float(ground.call(z)) + 0.012 + float(r[1]), z))
			tint.append(r[2])
			out.append(Vector3(from.x * side * (1.0 + float(r[3])), r[3], from.y * (1.0 + float(r[3]))))
		foot.append(row)
		dark.append(tint)
		down.append(out)
	K.grid(b, foot, dark, down)
	if o.get("lite", false):
		return
	# The instep's own plate, from the greave to the toes' joint.
	pts = []
	cols = []
	outs = []
	for r in [[0.02, 0.006, over.lightened(0.18)], [0.22, 0.01, over.lightened(0.1)], [0.44, 0.0085, over.lightened(0.02)], [0.44, 0.0085, trim], [0.55, 0.0125, trim.lightened(0.16)], [0.6, 0.004, trim.darkened(0.16)]]:
		var row := []
		var tint := []
		var out := []
		for i in range(2, line.size() - 3):
			var v: Vector2 = line[i]
			var from := (v - Vector2(0.006, 0.02)).normalized()
			# (it runs further out over the toes than at the sides)
			var far: float = float(r[0]) * lerpf(0.72, 1.12, clampf(from.y, 0.0, 1.0))
			row.append(spot.call(v, far, r[1]))
			tint.append((r[2] as Color).darkened(0.1 * absf(v.x) / 0.09))
			out.append(Vector3(from.x * side, 0.9 - 0.6 * float(r[0]), from.y))
		pts.append(row)
		cols.append(tint)
		outs.append(out)
	K.grid(b, pts, cols, outs)
