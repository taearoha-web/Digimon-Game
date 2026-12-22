extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const SILVER := Color("f4f8ff")
const PALE := Color("dbe8ff")
const BLUE := Color("8fb8ff")
const DEEP := Color("5a7ad8")
const VIOLET := Color("9a7aff")
const NIGHT := Color("1a1040")
const GOLD := Color("ffe9a8")
static var _cache := {}


static func get_mesh(kind: String) -> Mesh:
	if not _cache.has(kind):
		match kind:
			"blade": _cache[kind] = _blade()
			"moon": _cache[kind] = _moon()
			"flip": _cache[kind] = _flip()
			"moth": _cache[kind] = _moth()
			"goddess": _cache[kind] = _goddess()
			"slash": _cache[kind] = _slash()
			_: return null
	return _cache[kind]


static func _arc(t: float) -> Array:
	var a := lerpf(0.5, TAU - 0.5, t)
	var radial := Vector3(cos(a), sin(a), 0)
	var width := 0.36 * pow(sin(t * PI), 0.85) + 0.004
	var outer := radial
	var inner := radial * (1.0 - width) + Vector3(width * 0.35, 0, 0)
	return [outer, inner]


static func _blade() -> Mesh:
	var b := K.Build.new()
	var n := 28
	var edge := Color("ffffff")
	var ridge := Color("e8f0ff")
	var spine := Color("8a9ad8")
	for i in n:
		var t0 := float(i) / float(n)
		var t1 := float(i + 1) / float(n)
		var p0: Array = _arc(t0)
		var p1: Array = _arc(t1)
		var o0: Vector3 = p0[0]
		var o1: Vector3 = p1[0]
		var i0: Vector3 = p0[1]
		var i1: Vector3 = p1[1]
		var thick0 := 0.06 * sin(t0 * PI) + 0.004
		var thick1 := 0.06 * sin(t1 * PI) + 0.004
		var m0 := o0.lerp(i0, 0.62)
		var m1 := o1.lerp(i1, 0.62)
		for side in [1.0, -1.0]:
			var r0 := m0 + Vector3(0, 0, thick0 * side)
			var r1 := m1 + Vector3(0, 0, thick1 * side)
			b.emit = 1.0
			b.quad(o0, o1, r1, r0, edge, ridge)
			b.emit = 0.55
			b.quad(r0, r1, i1, i0, ridge, spine)
	b.emit = 1.0
	b.ball(Vector3(-0.72, 0, 0), Vector3(0.09, 0.09, 0.09), Color("ffffff"), Color("c8d8ff"), 6, 4)
	return b.commit()

const MARIA := [
	[Vector3(-0.3, 0.45, 0.85), 0.42, 0.38, false], [Vector3(0.35, 0.2, 0.9), 0.3, 0.32, false],
	[Vector3(0.05, -0.35, 0.92), 0.36, 0.3, false], [Vector3(-0.55, -0.15, 0.8), 0.22, 0.26, false],
	[Vector3(0.6, -0.45, 0.65), 0.12, 0.22, true], [Vector3(-0.1, 0.05, 1.0), 0.08, 0.2, true],
	[Vector3(0.25, 0.65, 0.7), 0.1, 0.2, true], [Vector3(-0.7, 0.4, -0.5), 0.4, 0.3, false],
	[Vector3(0.6, 0.1, -0.75), 0.35, 0.28, false],
]


static func _moon_paint(n: Vector3) -> Color:
	var c := Color("f6f8ff")
	for m in MARIA:
		var dir: Vector3 = (m[0] as Vector3).normalized()
		var d := acos(clampf(n.dot(dir), -1.0, 1.0))
		var r := float(m[1])
		if bool(m[3]):
			var rim := 1.0 - smoothstep(0.0, r * 0.35, absf(d - r))
			c = c.lerp(Color("ffffff"), rim * 0.5)
			c = c.lerp(Color("9aa4c8"), (1.0 - smoothstep(r * 0.6, r, d)) * float(m[2]) * 2.0)
		else:
			c = c.lerp(Color("a8b2d4"), (1.0 - smoothstep(r * 0.55, r, d)) * float(m[2]) * 2.2)
	return c


static func _moon() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 16
	var sides := 28
	var grid := []
	for i in rings + 1:
		var phi := PI * float(i) / float(rings)
		var row := []
		for j in sides + 1:
			var th := TAU * float(j) / float(sides)
			row.append(Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th)))
		grid.append(row)
	for i in rings:
		for j in sides:
			var quad := [grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]]
			for idx in [0, 1, 2, 0, 2, 3]:
				var p: Vector3 = quad[idx]
				st.set_color(_moon_paint(p))
				st.set_normal(p)
				st.set_uv(Vector2(0.62, 1.0))
				st.add_vertex(p)
	return st.commit()


static func _flip() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 40
	var half := 0.07
	var put := func(p: Vector3, normal: Vector3, c: Color, e: float) -> void:
		st.set_color(c)
		st.set_normal(normal)
		st.set_uv(Vector2(e, 1.0))
		st.add_vertex(p)
	for k in n:
		var a0 := TAU * float(k) / float(n)
		var a1 := TAU * float(k + 1) / float(n)
		var e0 := Vector3(cos(a0), sin(a0), 0)
		var e1 := Vector3(cos(a1), sin(a1), 0)
		for ring in 3:
			var r0 := float(ring) / 3.0
			var r1 := float(ring + 1) / 3.0
			var pts := [e0 * r0, e0 * r1, e1 * r1, e1 * r0]
			for idx in [0, 1, 2, 0, 2, 3]:
				var p: Vector3 = pts[idx]
				var dome := Vector3(p.x, p.y, sqrt(maxf(0.0, 1.0 - p.length_squared())))
				put.call(p + Vector3(0, 0, half), Vector3.BACK, _moon_paint(dome), 0.7)
			for idx in [0, 2, 1, 0, 3, 2]:
				var p: Vector3 = pts[idx]
				var limb := smoothstep(0.78, 1.0, p.length())
				put.call(p - Vector3(0, 0, half), Vector3.FORWARD, NIGHT.lerp(VIOLET, 0.25 + 0.2 * p.length()).lerp(Color("e4d8ff"), limb), 0.55 + 0.45 * limb)
		var q := [e0 + Vector3(0, 0, half), e0 - Vector3(0, 0, half), e1 - Vector3(0, 0, half), e1 + Vector3(0, 0, half)]
		for idx in [0, 1, 2, 0, 2, 3]:
			put.call(q[idx], (q[idx] as Vector3) * Vector3(1, 1, 0), GOLD, 1.0)
	return st.commit()


static func _moth_wing(b: K.Build, side: float, pair: int, outline: Array, eye: Vector3, eye_r: float) -> void:
	b.uv2 = Vector2(side * float(pair), 0.0)
	var root := Vector3(0.16 * side, 0, (outline[0] as Vector3).z)
	var centre := Vector3.ZERO
	for p in outline:
		centre += p
	centre /= float(outline.size())
	centre.x *= side
	for i in outline.size():
		var a: Vector3 = outline[i]
		var c: Vector3 = outline[(i + 1) % outline.size()]
		a.x *= side
		c.x *= side
		b.emit = 0.8
		b.tri(centre, a, c, PALE, SILVER.lerp(BLUE, 0.5), SILVER.lerp(BLUE, 0.5))
	b.emit = 0.7
	b.tri(root, centre, Vector3((outline[0] as Vector3).x * side, 0, (outline[0] as Vector3).z), SILVER, PALE, PALE)
	var at := Vector3(eye.x * side, 0.012, eye.z)
	for k in 10:
		var a0 := TAU * float(k) / 10.0
		var a1 := TAU * float(k + 1) / 10.0
		b.emit = 0.9
		b.tri(at, at + Vector3(cos(a0), 0, sin(a0)) * eye_r, at + Vector3(cos(a1), 0, sin(a1)) * eye_r, Color("ffffff"), VIOLET, VIOLET)
	b.uv2 = Vector2.ZERO


static func _moth() -> Mesh:
	var b := K.Build.new()
	var fore := [Vector3(0.16, 0, 0.18), Vector3(0.6, 0, 0.42), Vector3(1.15, 0, 0.5), Vector3(1.25, 0, 0.3), Vector3(0.95, 0, -0.05), Vector3(0.45, 0, -0.12), Vector3(0.16, 0, -0.06)]
	var hind := [Vector3(0.16, 0, -0.04), Vector3(0.62, 0, -0.1), Vector3(0.82, 0, -0.38), Vector3(0.6, 0, -0.62), Vector3(0.42, 0, -1.25), Vector3(0.3, 0, -0.62), Vector3(0.16, 0, -0.3)]
	for side in [1.0, -1.0]:
		_moth_wing(b, side, 1, fore, Vector3(0.72, 0, 0.2), 0.12)
		_moth_wing(b, side, 2, hind, Vector3(0.55, 0, -0.34), 0.09)
	b.emit = 0.6
	b.tube([Vector3(0, 0, 0.36), Vector3(0, 0.02, 0.1), Vector3(0, 0, -0.3), Vector3(0, -0.02, -0.55)], [0.07, 0.11, 0.09, 0.02], 6, SILVER, PALE)
	b.emit = 1.0
	for side in [1.0, -1.0]:
		b.tube([Vector3(0.03 * side, 0.02, 0.36), Vector3(0.16 * side, 0.12, 0.6), Vector3(0.3 * side, 0.12, 0.72)], [0.018, 0.014, 0.008], 4, GOLD, SILVER)
	return b.commit()


static func _goddess() -> Mesh:
	var b := K.Build.new()
	var white := Color("ffffff")
	var silver := Color("e8eeff")
	var mist := Color("b8c8ff")
	var violet := Color("c0a8ff")
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	b.alpha = 0.82
	b.xf = Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.2))
	for side in [-1.0, 1.0]:
		K._wing(b, side, 1, Vector3(side * 0.16, 4.2, 0), 38.0, 4.2, violet)
		K._wing(b, side, 2, Vector3(side * 0.16, 3.9, 0), 2.0, 4.6, mist)
	b.xf = Transform3D.IDENTITY
	b.emit = 0.55
	b.loft([
		[Vector3(0, 0.0, 0.0), x * 1.2, z * 0.9, mist, 0.75, 0.25],
		[Vector3(0, 0.35, 0.0), x * 1.05, z * 0.78, mist, 0.6, 0.7],
		[Vector3(0, 1.6, 0.0), x * 0.72, z * 0.52, silver, 0.55, 0.82],
		[Vector3(0, 2.8, 0.0), x * 0.42, z * 0.3, white, 0.55, 0.86],
		[Vector3(0, 3.3, 0.0), x * 0.3, z * 0.22, Color("ffe9a8"), 0.85, 0.9],
		[Vector3(0, 3.42, 0.0), x * 0.3, z * 0.22, Color("ffe9a8"), 0.85, 0.9],
		[Vector3(0, 3.95, 0.02), x * 0.42, z * 0.25, white, 0.6, 0.9],
		[Vector3(0, 4.2, 0.0), x * 0.36, z * 0.2, white, 0.6, 0.9],
		[Vector3(0, 4.42, 0.0), x * 0.12, z * 0.11, white, 0.6, 0.9]], 12)
	b.alpha = 0.7
	b.emit = 0.9
	b.quad(Vector3(-0.12, 3.3, 0.3), Vector3(0.12, 3.3, 0.3), Vector3(0.2, 0.4, 0.8), Vector3(-0.2, 0.4, 0.8), Color("ffe9a8"), violet)
	b.alpha = 0.86
	b.emit = 0.6
	b.ball(Vector3(0, 4.75, 0.02), Vector3(0.3, 0.34, 0.3), white, silver, 10, 6)
	b.emit = 0.7
	b.loft([
		[Vector3(0, 5.02, -0.04), x * 0.3, z * 0.26, silver, 0.7, 0.9],
		[Vector3(0, 4.72, -0.2), x * 0.38, z * 0.26, silver, 0.7, 0.86],
		[Vector3(0, 3.8, -0.42), x * 0.44, z * 0.16, mist, 0.75, 0.7],
		[Vector3(0, 2.2, -0.7), x * 0.5, z * 0.1, violet, 0.8, 0.45],
		[Vector3(0, 0.6, -1.0), x * 0.3, z * 0.05, violet, 0.9, 0.0]], 8)
	b.emit = 0.55
	for side in [-1.0, 1.0]:
		b.tube([Vector3(side * 0.4, 4.15, 0), Vector3(side * 1.0, 3.85, 0.25), Vector3(side * 1.65, 4.05, 0.45)], [0.12, 0.09, 0.07], 6, white, silver)
		b.emit = 1.0
		var hand := Vector3(side * 1.75, 4.15, 0.48)
		var arc := []
		var radii := []
		for k in 11:
			var t := float(k) / 10.0
			var a := lerpf(0.7, TAU - 0.7, t)
			arc.append(hand + Vector3(0, 0.42, 0) + Vector3(cos(a) * side, sin(a), 0) * 0.32)
			radii.append(0.01 + 0.06 * sin(t * PI))
		b.tube(arc, radii, 6, Color("ffffff"), Color("ffe9a8"))
		b.emit = 0.55
	b.emit = 1.0
	b.alpha = 0.95
	var crown := []
	var crown_r := []
	for k in 17:
		var t := float(k) / 16.0
		var a := lerpf(-0.35, PI + 0.35, t)
		crown.append(Vector3(cos(a) * 0.55, 5.05 + sin(a) * 0.55 - 0.18, -0.12))
		crown_r.append(0.02 + 0.09 * sin(t * PI))
	b.tube(crown, crown_r, 6, Color("ffe9a8"), Color("ffffff"))
	var halo := []
	var halo_r := []
	for k in 25:
		var a := TAU * float(k) / 24.0
		halo.append(Vector3(cos(a) * 0.95, 5.0 + sin(a) * 0.95, -0.3))
		halo_r.append(0.03)
	b.tube(halo, halo_r, 5, violet, Color("ffffff"))
	b.ball(Vector3(0, 5.45, -0.1), Vector3.ONE * 0.12, Color("ffffff"), Color("ffe9a8"), 6, 4)
	return b.commit()


static func _slash() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 32
	var rows := []
	for i in n + 1:
		var t := float(i) / float(n)
		var a := lerpf(-1.75, 1.75, t)
		var w := 0.34 * pow(sin(t * PI), 0.7) + 0.01
		var radial := Vector3(cos(a), sin(a), 0)
		rows.append([radial * (1.0 + w * 0.25), radial * (1.0 - w * 0.75), 1.0 - t])
	for i in n:
		var r0: Array = rows[i]
		var r1: Array = rows[i + 1]
		var quad := [[r0[0], Vector2(0.0, r0[2])], [r1[0], Vector2(0.0, r1[2])], [r1[1], Vector2(1.0, r1[2])], [r0[1], Vector2(1.0, r0[2])]]
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3.BACK)
			st.set_uv(quad[idx][1])
			st.add_vertex(quad[idx][0])
	return st.commit()
