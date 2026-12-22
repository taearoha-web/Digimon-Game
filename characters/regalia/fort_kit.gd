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
