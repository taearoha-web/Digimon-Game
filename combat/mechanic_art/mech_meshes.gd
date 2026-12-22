extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const BRASS := Color("d8a048")
const BRASS_DARK := Color("8a5a24")
const STEEL := Color("9aa6b6")
const STEEL_DARK := Color("4a5260")
const IRON := Color("3a3f48")
const COPPER := Color("c8703a")
const LEATHER := Color("5a3a24")
const HOT := Color("ff8a2a")
const BLUE := Color("6ad0ff")
const GOLD := Color("ffd25a")
static var _cache := {}


static func get_mesh(kind: String) -> Mesh:
	if not _cache.has(kind):
		var m: Mesh = null
		match kind:
			"gear": m = _gear_mesh()
			"hammer": m = _hammer_mesh()
			"bomb": m = _bomb_mesh()
			"cannon": m = _cannon_mesh()
			"ball": m = _ball_mesh()
			"shell": m = _shell_mesh()
			"plate": m = _plate_mesh()
			"piston": m = _piston_mesh()
			"magnet": m = _magnet_mesh()
			"anvil": m = _anvil_mesh()
			"turret": m = _turret_mesh()
			"titan": m = _titan_mesh()
			"titan_arm": m = _titan_arm_mesh()
			"nut": m = _nut_mesh()
			"pipe": m = _pipe_mesh()
			"swoosh": m = _swoosh_mesh()
			"gauge": m = _gauge_mesh()
			"needle": m = _needle_mesh()
			_: return null
		_cache[kind] = m
	return _cache[kind]


static func box(b: K.Build, c: Vector3, h: Vector3, col: Color, basis := Basis.IDENTITY, e := 0.0) -> void:
	var p := []
	for i in 8:
		p.append(c + basis * Vector3(h.x * (1.0 if i & 1 else -1.0), h.y * (1.0 if i & 2 else -1.0), h.z * (1.0 if i & 4 else -1.0)))
	var keep := b.emit
	b.emit = e
	for f in [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]:
		b.quad(p[f[0]], p[f[1]], p[f[2]], p[f[3]], col, col)
	b.emit = keep


static func cyl(b: K.Build, a: Vector3, z: Vector3, r: float, col: Color, sides := 12, e := 0.0, cap_col := Color(0, 0, 0, 0), cap_e := -1.0) -> void:
	var axis := (z - a).normalized()
	var ref := Vector3.UP if absf(axis.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT
	var u := axis.cross(ref).normalized() * r
	var w := axis.cross(u).normalized() * r
	var keep := b.emit
	b.emit = e
	var cc := col if cap_col.a == 0.0 else cap_col
	for j in sides:
		var a0 := TAU * float(j) / float(sides)
		var a1 := TAU * float(j + 1) / float(sides)
		var o0 := u * cos(a0) + w * sin(a0)
		var o1 := u * cos(a1) + w * sin(a1)
		b.v(a + o0, o0, col, e, b.alpha)
		b.v(z + o0, o0, col, e, b.alpha)
		b.v(z + o1, o1, col, e, b.alpha)
		b.v(a + o0, o0, col, e, b.alpha)
		b.v(z + o1, o1, col, e, b.alpha)
		b.v(a + o1, o1, col, e, b.alpha)
		var ce := e if cap_e < 0.0 else cap_e
		b.v(z, axis, cc, ce, b.alpha)
		b.v(z + o0, axis, cc, ce, b.alpha)
		b.v(z + o1, axis, cc, ce, b.alpha)
		b.v(a, -axis, col, e, b.alpha)
		b.v(a + o1, -axis, col, e, b.alpha)
		b.v(a + o0, -axis, col, e, b.alpha)
	b.emit = keep


static func ring(b: K.Build, c: Vector3, axis: Vector3, r: float, thick: float, col: Color, sides := 16, e := 0.0) -> void:
	var n := axis.normalized()
	var ref := Vector3.UP if absf(n.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT
	var u := n.cross(ref).normalized()
	var w := n.cross(u).normalized()
	var path := []
	for j in sides + 1:
		var a := TAU * float(j) / float(sides)
		path.append(c + (u * cos(a) + w * sin(a)) * r)
	var keep := b.emit
	b.emit = e
	b.tube(path, [thick], 6, col, col)
	b.emit = keep


static func rivet(b: K.Build, at: Vector3, r: float, col := BRASS) -> void:
	b.ball(at, Vector3.ONE * r, col.lightened(0.25), col, 6, 3)


static func cog_outline(teeth: int, root_r: float, tip_r: float, phase := 0.0) -> Array:
	var pts := []
	for i in teeth:
		var a := TAU * float(i) / float(teeth) + phase
		var s := TAU / float(teeth)
		for f in [[-0.5, root_r], [-0.28, tip_r], [0.12, tip_r], [0.34, root_r]]:
			var t: float = a + s * float(f[0])
			pts.append(Vector2(cos(t), sin(t)) * float(f[1]))
	return pts


static func cog(b: K.Build, frame: Transform3D, teeth: int, tip_r: float, thick: float, rim: Color, recess: Color, hub: Color, e := 0.0) -> void:
	var keep := b.xf
	b.xf = keep * frame
	var root_r := tip_r * 0.82
	var pts := cog_outline(teeth, root_r, tip_r)
	var z0 := -thick * 0.5
	var z1 := thick * 0.5
	var inner := tip_r * 0.6
	for i in pts.size():
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[(i + 1) % pts.size()]
		b.quad(Vector3(p0.x, p0.y, z0), Vector3(p1.x, p1.y, z0), Vector3(p1.x, p1.y, z1), Vector3(p0.x, p0.y, z1), rim.darkened(0.15), rim.darkened(0.15))
		var i0 := p0.normalized() * inner
		var i1 := p1.normalized() * inner
		for z in [z0, z1]:
			b.quad(Vector3(p0.x, p0.y, z), Vector3(p1.x, p1.y, z), Vector3(i1.x, i1.y, z), Vector3(i0.x, i0.y, z), rim, rim)
	var sides := 24
	for j in sides:
		var a0 := TAU * float(j) / float(sides)
		var a1 := TAU * float(j + 1) / float(sides)
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		for s in [-1.0, 1.0]:
			var z: float = s * thick * 0.3
			b.quad(Vector3(d0.x * inner, d0.y * inner, z), Vector3(d1.x * inner, d1.y * inner, z), Vector3(d1.x * inner * 0.4, d1.y * inner * 0.4, z), Vector3(d0.x * inner * 0.4, d0.y * inner * 0.4, z), recess, recess)
		b.quad(Vector3(d0.x * inner, d0.y * inner, z0), Vector3(d1.x * inner, d1.y * inner, z0), Vector3(d1.x * inner, d1.y * inner, z1), Vector3(d0.x * inner, d0.y * inner, z1), rim.darkened(0.3), rim.darkened(0.3))
	for k in 6:
		var a := TAU * float(k) / 6.0 + PI / 6.0
		var mid := Vector3(cos(a), sin(a), 0) * inner * 0.7
		box(b, mid, Vector3(inner * 0.32, tip_r * 0.07, thick * 0.36), rim.darkened(0.08), Basis(Vector3.BACK, a))
	cyl(b, Vector3(0, 0, -thick * 0.62), Vector3(0, 0, thick * 0.62), inner * 0.42, hub, 12, e)
	cyl(b, Vector3(0, 0, -thick * 0.7), Vector3(0, 0, thick * 0.7), inner * 0.16, STEEL_DARK, 8)
	b.xf = keep


static func _gear_mesh() -> Mesh:
	var b := K.Build.new()
	cog(b, Transform3D.IDENTITY, 12, 1.0, 0.24, BRASS, BRASS_DARK, STEEL)
	return b.commit()


static func _hammer_mesh() -> Mesh:
	var b := K.Build.new()
	cyl(b, Vector3(0, -0.25, 0), Vector3(0, 0.75, 0), 0.085, LEATHER, 8)
	for y in [-0.05, 0.3, 0.62]:
		cyl(b, Vector3(0, y, 0), Vector3(0, y + 0.07, 0), 0.1, BRASS, 8)
	b.ball(Vector3(0, -0.33, 0), Vector3.ONE * 0.14, BRASS.lightened(0.2), BRASS_DARK, 8, 4)
	cyl(b, Vector3(0, 0.75, 0), Vector3(0, 2.3, 0), 0.075, STEEL, 8)
	b.tube([Vector3(0.11, 0.9, -0.02), Vector3(0.12, 1.6, -0.03), Vector3(0.1, 2.25, -0.12)], [0.03], 5, COPPER, COPPER)
	cyl(b, Vector3(0, 1.45, 0), Vector3(0, 1.55, 0), 0.11, BRASS, 8)
	cyl(b, Vector3(0, 2.2, 0), Vector3(0, 2.32, 0), 0.16, BRASS, 10)
	var c := Vector3(0, 2.75, 0)
	cyl(b, c + Vector3(0, 0, -0.62), c + Vector3(0, 0, 0.62), 0.48, STEEL, 16, 0.0)
	cyl(b, c + Vector3(0, 0, 0.5), c + Vector3(0, 0, 0.72), 0.53, BRASS, 16, 0.0, Color(1.0, 0.62, 0.25, 0.75), 1.0)
	cyl(b, c + Vector3(0, 0, -0.72), c + Vector3(0, 0, -0.5), 0.53, BRASS, 16)
	ring(b, c, Vector3.BACK, 0.49, 0.045, BRASS_DARK, 18)
	for k in 8:
		var a := TAU * float(k) / 8.0
		var d := Vector3(cos(a), sin(a), 0)
		rivet(b, c + d * 0.53 + Vector3(0, 0, 0.36), 0.045)
		rivet(b, c + d * 0.53 + Vector3(0, 0, -0.36), 0.045)
	for s in [-1.0, 1.0]:
		cog(b, Transform3D(Basis(Vector3.UP, PI * 0.5), c + Vector3(s * 0.5, 0, 0)), 10, 0.34, 0.08, BRASS.lightened(0.08), BRASS_DARK, STEEL)
	cyl(b, c + Vector3(0, 0, -0.72), c + Vector3(0, 0, -0.98), 0.2, STEEL_DARK, 10)
	cyl(b, c + Vector3(0, 0, -0.98), c + Vector3(0, 0, -1.12), 0.28, BRASS, 10)
	cyl(b, c + Vector3(0, 0.46, 0.05), c + Vector3(0, 0.6, 0.05), 0.12, BRASS, 10, 0.0, Color("fff4d8"), 0.4)
	return b.commit()


static func _bomb_mesh() -> Mesh:
	var b := K.Build.new()
	b.ball(Vector3.ZERO, Vector3.ONE * 0.5, IRON.lightened(0.25), IRON.darkened(0.3), 14, 8)
	cog(b, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO), 14, 0.58, 0.14, BRASS, BRASS_DARK, BRASS)
	for k in 6:
		var a := TAU * float(k) / 6.0
		rivet(b, Vector3(cos(a) * 0.36, 0.33, sin(a) * 0.36), 0.04)
	cyl(b, Vector3(0, 0.42, 0), Vector3(0, 0.58, 0), 0.14, BRASS, 10)
	b.tube(K.Build.bezier(Vector3(0, 0.58, 0), Vector3(0.05, 0.78, 0.0), Vector3(0.18, 0.82, 0.04), 5), [0.035, 0.03, 0.025], 5, Color("3a2a1a"), Color("6a4a2a"))
	b.emit = 1.0
	b.ball(Vector3(0.19, 0.83, 0.04), Vector3.ONE * 0.08, Color(1.0, 0.85, 0.4, 0.4), Color(1.0, 0.5, 0.15, 0.8), 6, 3)
	b.emit = 0.0
	return b.commit()


static func _cannon_mesh() -> Mesh:
	var b := K.Build.new()
	b.tube([Vector3(0, 0, -0.45), Vector3(0, 0, 0.5), Vector3(0, 0, 1.3)], [0.3, 0.26, 0.22], 14, STEEL_DARK, STEEL)
	cyl(b, Vector3(0, 0, 1.25), Vector3(0, 0, 1.42), 0.3, BRASS, 14, 0.0, Color("1a1410"))
	for z in [-0.3, 0.25, 0.85]:
		cyl(b, Vector3(0, 0, z), Vector3(0, 0, z + 0.1), 0.31 - 0.05 * z, BRASS, 14)
	b.ball(Vector3(0, 0, -0.5), Vector3.ONE * 0.3, STEEL, STEEL_DARK, 12, 6)
	b.ball(Vector3(0, 0, -0.82), Vector3.ONE * 0.1, BRASS.lightened(0.2), BRASS, 8, 4)
	cyl(b, Vector3(0, 0.3, -0.5), Vector3(0, 0.3, 0.2), 0.16, COPPER, 10)
	cyl(b, Vector3(0, 0.44, -0.1), Vector3(0, 0.56, -0.1), 0.05, BRASS, 6)
	cyl(b, Vector3(0.3, 0.05, -0.1), Vector3(0.38, 0.05, -0.1), 0.12, BRASS, 12, 0.0, Color("fff4d8"), 0.3)
	box(b, Vector3(0, -0.36, -0.1), Vector3(0.22, 0.08, 0.3), BRASS_DARK)
	return b.commit()


static func _ball_mesh() -> Mesh:
	var b := K.Build.new()
	b.ball(Vector3.ZERO, Vector3.ONE, IRON.lightened(0.3), IRON.darkened(0.25), 14, 8)
	ring(b, Vector3.ZERO, Vector3.UP, 1.0, 0.1, BRASS, 18)
	return b.commit()


static func _shell_mesh() -> Mesh:
	var b := K.Build.new()
	b.tube([Vector3(0, 0, -0.8), Vector3(0, 0, 0.3)], [0.32, 0.32], 14, STEEL_DARK, STEEL)
	b.loft([
		[Vector3(0, 0, 0.3), Vector3(0.32, 0, 0), Vector3(0, 0.32, 0), STEEL],
		[Vector3(0, 0, 0.62), Vector3(0.26, 0, 0), Vector3(0, 0.26, 0), STEEL],
		[Vector3(0, 0, 0.8), Vector3(0.001, 0, 0), Vector3(0, 0.001, 0), BRASS],
	], 14)
	cyl(b, Vector3(0, 0, -0.55), Vector3(0, 0, -0.35), 0.35, COPPER, 14)
	cyl(b, Vector3(0, 0, -0.82), Vector3(0, 0, -0.78), 0.33, BRASS, 14, 0.0, Color(1.0, 0.7, 0.3, 0.7), 1.0)
	return b.commit()


static func _plate_mesh() -> Mesh:
	var b := K.Build.new()
	var cols := 6
	var r := 0.7
	var span := 1.1
	for side in [0.0, -0.06]:
		for i in cols:
			var a0 := lerpf(-span * 0.5, span * 0.5, float(i) / float(cols))
			var a1 := lerpf(-span * 0.5, span * 0.5, float(i + 1) / float(cols))
			var p0 := Vector3(sin(a0) * (r + side), 0, cos(a0) * (r + side) - r)
			var p1 := Vector3(sin(a1) * (r + side), 0, cos(a1) * (r + side) - r)
			var col := STEEL.lightened(0.1) if side == 0.0 else STEEL_DARK
			b.quad(p0 + Vector3(0, -0.45, 0), p1 + Vector3(0, -0.45, 0), p1 + Vector3(0, 0.45, 0), p0 + Vector3(0, 0.45, 0), col, col.lightened(0.08))
	for y in [-0.45, 0.45]:
		var path := []
		for i in cols + 1:
			var a := lerpf(-span * 0.5, span * 0.5, float(i) / float(cols))
			path.append(Vector3(sin(a) * (r + 0.01), y, cos(a) * (r + 0.01) - r))
		b.tube(path, [0.045], 5, BRASS, BRASS)
	for s in [-1.0, 1.0]:
		for y in [-0.3, 0.0, 0.3]:
			var a: float = s * span * 0.42
			rivet(b, Vector3(sin(a) * (r + 0.02), y, cos(a) * (r + 0.02) - r), 0.04)
	return b.commit()


static func _piston_mesh() -> Mesh:
	var b := K.Build.new()
	cyl(b, Vector3(0, 0.0, 0), Vector3(0, 0.42, 0), 0.62, STEEL, 16, 0.0)
	cyl(b, Vector3(0, -0.04, 0), Vector3(0, 0.04, 0), 0.6, STEEL, 16, 0.0, Color(1.0, 0.6, 0.25, 0.8), 0.9)
	cyl(b, Vector3(0, 0.4, 0), Vector3(0, 0.52, 0), 0.66, BRASS, 16)
	for k in 8:
		var a := TAU * float(k) / 8.0
		rivet(b, Vector3(cos(a) * 0.63, 0.22, sin(a) * 0.63), 0.05)
	cyl(b, Vector3(0, 0.52, 0), Vector3(0, 1.3, 0), 0.18, Color("dfe6ee"), 10)
	cyl(b, Vector3(0, 1.2, 0), Vector3(0, 2.6, 0), 0.42, STEEL_DARK, 14)
	for y in [1.3, 1.9, 2.5]:
		cyl(b, Vector3(0, y, 0), Vector3(0, y + 0.12, 0), 0.47, BRASS, 14)
	for s in [-1.0, 1.0]:
		b.tube([Vector3(s * 0.45, 1.4, 0), Vector3(s * 0.62, 1.8, 0), Vector3(s * 0.5, 2.4, 0)], [0.07], 6, COPPER, COPPER)
	return b.commit()


static func _magnet_mesh() -> Mesh:
	var b := K.Build.new()
	var red := Color("d8402a")
	var path := []
	for i in 13:
		var a := PI * float(i) / 12.0
		path.append(Vector3(cos(a) * 0.5, sin(a) * 0.5 + 0.1, 0))
	b.tube(path, [0.2], 10, red, red.darkened(0.15))
	for s in [-1.0, 1.0]:
		b.tube([Vector3(s * 0.5, 0.1, 0), Vector3(s * 0.5, -0.35, 0)], [0.2], 10, red.darkened(0.15), red)
		cyl(b, Vector3(s * 0.5, -0.35, 0), Vector3(s * 0.5, -0.6, 0), 0.21, Color("d8e8f8"), 10, 0.0, Color(0.7, 0.9, 1.0, 0.8), 1.0)
	ring(b, Vector3(0, 0.6, 0), Vector3.UP, 0.12, 0.02, BRASS)
	return b.commit()


static func _anvil_mesh() -> Mesh:
	var b := K.Build.new()
	var iron := Color("4a4e5a")
	box(b, Vector3(0, 0.12, 0), Vector3(0.62, 0.12, 0.42), iron.darkened(0.2))
	box(b, Vector3(0, 0.3, 0), Vector3(0.48, 0.08, 0.32), iron)
	b.loft([
		[Vector3(0, 0.36, 0), Vector3(0.34, 0, 0), Vector3(0, 0, 0.22), iron],
		[Vector3(0, 0.62, 0), Vector3(0.22, 0, 0), Vector3(0, 0, 0.16), iron],
		[Vector3(0, 0.82, 0), Vector3(0.45, 0, 0), Vector3(0, 0, 0.28), iron],
	], 4)
	box(b, Vector3(-0.12, 0.92, 0), Vector3(0.62, 0.1, 0.3), iron.lightened(0.12))
	b.loft([
		[Vector3(0.5, 0.92, 0), Vector3(0, 0.1, 0), Vector3(0, 0, 0.26), iron.lightened(0.12)],
		[Vector3(0.85, 0.9, 0), Vector3(0, 0.08, 0), Vector3(0, 0, 0.16), iron],
		[Vector3(1.18, 0.86, 0), Vector3(0, 0.01, 0), Vector3(0, 0, 0.01), iron],
	], 8)
	box(b, Vector3(-0.78, 0.92, 0), Vector3(0.06, 0.08, 0.26), iron)
	box(b, Vector3(-0.12, 1.025, 0), Vector3(0.58, 0.012, 0.27), Color(1.0, 0.7, 0.3, 0.8), Basis.IDENTITY, 0.9)
	box(b, Vector3(0, 0.3, 0.325), Vector3(0.36, 0.05, 0.012), GOLD)
	box(b, Vector3(0, 0.3, -0.325), Vector3(0.36, 0.05, 0.012), GOLD)
	cog(b, Transform3D(Basis.IDENTITY, Vector3(0, 0.6, 0.18)), 10, 0.16, 0.04, GOLD, BRASS_DARK, GOLD)
	cog(b, Transform3D(Basis.IDENTITY, Vector3(0, 0.6, -0.18)), 10, 0.16, 0.04, GOLD, BRASS_DARK, GOLD)
	return b.commit()


static func _turret_mesh() -> Mesh:
	var b := K.Build.new()
	cyl(b, Vector3(0, -0.15, 0), Vector3(0, 0.15, 0), 1.1, STEEL_DARK, 20)
	ring(b, Vector3.ZERO, Vector3.UP, 1.12, 0.08, BRASS, 24)
	b.ball(Vector3(0, 0.15, 0), Vector3(0.7, 0.45, 0.7), STEEL.lightened(0.1), STEEL_DARK, 14, 6)
	cyl(b, Vector3(0, 0.45, 0.55), Vector3(0, 0.62, 0.55), 0.12, BRASS, 8, 0.0, Color(0.6, 0.9, 1.0, 0.8), 1.0)
	for k in 4:
		var a := TAU * float(k) / 4.0 + PI / 4.0
		var at := Vector3(cos(a) * 0.62, -0.15, sin(a) * 0.62)
		cyl(b, at, at + Vector3(0, -0.75, 0), 0.13, STEEL, 10)
		cyl(b, at + Vector3(0, -0.7, 0), at + Vector3(0, -0.82, 0), 0.17, BRASS, 10, 0.0, Color("1a1410"))
	for k in 8:
		var a := TAU * float(k) / 8.0
		rivet(b, Vector3(cos(a) * 0.95, 0.16, sin(a) * 0.95), 0.06)
	for s in [-1.0, 1.0]:
		cog(b, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(s * 1.3, 0.1, 0)), 8, 0.35, 0.06, BRASS, BRASS_DARK, STEEL)
	return b.commit()


static func _titan_mesh() -> Mesh:
	var b := K.Build.new()
	var iron := Color("5a606c")
	var plate := STEEL
	for s in [-1.0, 1.0]:
		var x: float = s * 0.62
		box(b, Vector3(x, 0.2, 0.12), Vector3(0.42, 0.2, 0.55), iron.darkened(0.15))
		box(b, Vector3(x, 0.42, 0.12), Vector3(0.44, 0.03, 0.57), BRASS)
		cyl(b, Vector3(x, 0.4, 0), Vector3(x, 1.4, 0), 0.32, iron, 12)
		b.ball(Vector3(x, 1.35, 0.12), Vector3(0.32, 0.26, 0.24), plate, STEEL_DARK, 10, 5)
		cyl(b, Vector3(x, 1.4, 0), Vector3(x, 2.3, 0), 0.36, iron.lightened(0.05), 12)
		box(b, Vector3(x, 1.9, 0.28), Vector3(0.3, 0.36, 0.08), plate)
		rivet(b, Vector3(x, 2.15, 0.37), 0.06)
		rivet(b, Vector3(x, 1.65, 0.37), 0.06)
	box(b, Vector3(0, 2.45, 0), Vector3(0.95, 0.25, 0.55), STEEL_DARK)
	box(b, Vector3(0, 2.72, 0.02), Vector3(0.98, 0.04, 0.58), BRASS)
	b.loft([
		[Vector3(0, 2.75, 0), Vector3(0.95, 0, 0), Vector3(0, 0, 0.6), iron],
		[Vector3(0, 3.5, 0), Vector3(1.35, 0, 0), Vector3(0, 0, 0.85), iron.lightened(0.08)],
		[Vector3(0, 4.25, 0), Vector3(1.4, 0, 0), Vector3(0, 0, 0.82), iron.lightened(0.05)],
		[Vector3(0, 4.55, 0), Vector3(1.0, 0, 0), Vector3(0, 0, 0.6), iron],
	], 14)
	box(b, Vector3(0, 3.55, 0.8), Vector3(0.52, 0.42, 0.06), BRASS)
	box(b, Vector3(0, 3.55, 0.83), Vector3(0.42, 0.33, 0.04), Color(1.0, 0.55, 0.15, 0.6), Basis.IDENTITY, 1.0)
	for k in 4:
		box(b, Vector3(-0.3 + 0.2 * float(k), 3.55, 0.88), Vector3(0.025, 0.33, 0.025), STEEL_DARK)
	for k in 6:
		var a := -0.9 + 0.36 * float(k)
		rivet(b, Vector3(sin(a) * 1.38, 4.1, cos(a) * 0.82), 0.07)
	for s in [-1.0, 1.0]:
		b.ball(Vector3(s * 1.45, 4.35, 0), Vector3(0.6, 0.45, 0.6), plate, STEEL_DARK, 12, 6)
		ring(b, Vector3(s * 1.45, 4.1, 0), Vector3.UP, 0.58, 0.06, BRASS, 18)
	cyl(b, Vector3(-1.5, 4.0, 0), Vector3(-1.62, 3.0, 0.1), 0.28, iron, 10)
	cyl(b, Vector3(-1.62, 3.0, 0.1), Vector3(-1.6, 2.2, 0.35), 0.32, iron.lightened(0.05), 10)
	box(b, Vector3(-1.6, 2.0, 0.42), Vector3(0.36, 0.32, 0.36), STEEL_DARK)
	box(b, Vector3(-1.6, 2.2, 0.42), Vector3(0.38, 0.04, 0.38), BRASS)
	box(b, Vector3(0, 4.75, 0.08), Vector3(0.42, 0.35, 0.42), plate)
	box(b, Vector3(0, 4.78, 0.51), Vector3(0.3, 0.05, 0.02), Color(1.0, 0.85, 0.4, 0.7), Basis.IDENTITY, 1.0)
	box(b, Vector3(0, 5.12, 0.05), Vector3(0.08, 0.1, 0.4), BRASS)
	for s in [-1.0, 1.0]:
		cyl(b, Vector3(s * 0.55, 4.3, -0.7), Vector3(s * 0.62, 5.6, -0.8), 0.16, STEEL_DARK, 10)
		cyl(b, Vector3(s * 0.62, 5.55, -0.8), Vector3(s * 0.64, 5.75, -0.81), 0.22, BRASS, 10, 0.0, Color("1a1410"))
	cog(b, Transform3D(Basis.IDENTITY, Vector3(0, 3.8, -0.95)), 12, 0.95, 0.18, BRASS, BRASS_DARK, STEEL)
	return b.commit()


static func _titan_arm_mesh() -> Mesh:
	var b := K.Build.new()
	var iron := Color("5a606c")
	cyl(b, Vector3(0, 0, 0), Vector3(0, 0.9, 0), 0.3, iron, 10)
	b.ball(Vector3(0, 0.95, 0), Vector3.ONE * 0.3, STEEL, STEEL_DARK, 10, 5)
	cyl(b, Vector3(0, 0.95, 0), Vector3(0, 1.75, 0), 0.34, iron.lightened(0.06), 10)
	ring(b, Vector3(0, 1.3, 0), Vector3.UP, 0.35, 0.05, BRASS)
	box(b, Vector3(0, 1.95, 0), Vector3(0.34, 0.25, 0.34), STEEL_DARK)
	cyl(b, Vector3(0, 1.5, 0), Vector3(0, 3.7, 0), 0.13, STEEL, 8)
	cyl(b, Vector3(0, 2.6, 0), Vector3(0, 2.72, 0), 0.18, BRASS, 8)
	var c := Vector3(0, 4.2, 0)
	cyl(b, c + Vector3(0, 0, -1.0), c + Vector3(0, 0, 1.0), 0.78, STEEL, 18)
	cyl(b, c + Vector3(0, 0, 0.82), c + Vector3(0, 0, 1.15), 0.85, BRASS, 18, 0.0, Color(1.0, 0.6, 0.2, 0.7), 1.0)
	cyl(b, c + Vector3(0, 0, -1.15), c + Vector3(0, 0, -0.82), 0.85, BRASS, 18)
	for k in 10:
		var a := TAU * float(k) / 10.0
		var d := Vector3(cos(a), sin(a), 0)
		rivet(b, c + d * 0.83 + Vector3(0, 0, 0.55), 0.07)
		rivet(b, c + d * 0.83 + Vector3(0, 0, -0.55), 0.07)
	for s in [-1.0, 1.0]:
		cog(b, Transform3D(Basis(Vector3.UP, PI * 0.5), c + Vector3(s * 0.8, 0, 0)), 10, 0.55, 0.12, BRASS, BRASS_DARK, STEEL)
	return b.commit()


static func _nut_mesh() -> Mesh:
	var b := K.Build.new()
	var pts := []
	for k in 6:
		var a := TAU * float(k) / 6.0
		pts.append(Vector3(cos(a), sin(a), 0))
	for k in 6:
		var p0: Vector3 = pts[k]
		var p1: Vector3 = pts[(k + 1) % 6]
		b.quad(p0 + Vector3(0, 0, -0.3), p1 + Vector3(0, 0, -0.3), p1 + Vector3(0, 0, 0.3), p0 + Vector3(0, 0, 0.3), STEEL, STEEL)
		for z in [-0.3, 0.3]:
			b.quad(p0 + Vector3(0, 0, z), p1 + Vector3(0, 0, z), p1 * 0.45 + Vector3(0, 0, z), p0 * 0.45 + Vector3(0, 0, z), STEEL.lightened(0.15), STEEL.lightened(0.15))
	return b.commit()


static func _pipe_mesh() -> Mesh:
	var b := K.Build.new()
	b.tube([Vector3.ZERO, Vector3(0, 0.75, 0), Vector3(0, 1.0, 0)], [0.12, 0.12, 0.18], 10, STEEL_DARK, STEEL)
	cyl(b, Vector3(0, 0.95, 0), Vector3(0, 1.02, 0), 0.19, BRASS, 10, 0.0, Color("1a1410"))
	cyl(b, Vector3(0, 0.3, 0), Vector3(0, 0.38, 0), 0.14, BRASS, 10)
	return b.commit()


static func _swoosh_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 28
	var rows := []
	for i in n + 1:
		var t := float(i) / float(n)
		var a := lerpf(-1.75, 1.75, t)
		var w := 0.5 * pow(t, 0.7) * (1.0 - pow(t, 8.0)) + 0.02
		var radial := Vector3(cos(a), sin(a), 0)
		rows.append([radial * (1.0 + w * 0.2), radial * (1.0 - w * 0.8), 1.0 - t])
	for i in n:
		var r0: Array = rows[i]
		var r1: Array = rows[i + 1]
		var quad := [[r0[0], Vector2(0.0, r0[2])], [r1[0], Vector2(0.0, r1[2])], [r1[1], Vector2(1.0, r1[2])], [r0[1], Vector2(1.0, r0[2])]]
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3.BACK)
			st.set_uv(quad[idx][1])
			st.add_vertex(quad[idx][0])
	return st.commit()


static func _gauge_mesh() -> Mesh:
	var b := K.Build.new()
	var cream := Color("fff4dc")
	var sides := 32
	for j in sides:
		var a0 := TAU * float(j) / float(sides)
		var a1 := TAU * float(j + 1) / float(sides)
		b.tri(Vector3.ZERO, Vector3(cos(a0), sin(a0), 0) * 0.9, Vector3(cos(a1), sin(a1), 0) * 0.9, cream, cream, cream)
	var red := Color(1.0, 0.25, 0.15, 0.85)
	for j in 12:
		var c0 := deg_to_rad(40.0 + 90.0 * float(j) / 12.0)
		var c1 := deg_to_rad(40.0 + 90.0 * float(j + 1) / 12.0)
		var d0 := Vector3(sin(c0), cos(c0), 0)
		var d1 := Vector3(sin(c1), cos(c1), 0)
		b.emit = 0.6
		b.quad(d0 * 0.86 + Vector3(0, 0, 0.01), d1 * 0.86 + Vector3(0, 0, 0.01), d1 * 0.66 + Vector3(0, 0, 0.01), d0 * 0.66 + Vector3(0, 0, 0.01), red, red)
		b.emit = 0.0
	for k in 14:
		var c := deg_to_rad(-130.0 + 260.0 * float(k) / 13.0)
		var d := Vector3(sin(c), cos(c), 0)
		box(b, d * 0.76 + Vector3(0, 0, 0.02), Vector3(0.025, 0.09 if k % 2 == 0 else 0.05, 0.01), Color("2a2420"), Basis(Vector3.BACK, -c))
	ring(b, Vector3.ZERO, Vector3.BACK, 0.94, 0.08, BRASS, 28)
	cyl(b, Vector3(0, 0, -0.12), Vector3(0, 0, 0.0), 0.95, BRASS_DARK, 24)
	return b.commit()


static func _needle_mesh() -> Mesh:
	var b := K.Build.new()
	var red := Color("e8301a")
	b.tri(Vector3(-0.06, 0, 0.04), Vector3(0.06, 0, 0.04), Vector3(0, 0.85, 0.04), red, red, red.lightened(0.2))
	b.tri(Vector3(-0.05, 0, 0.04), Vector3(0.05, 0, 0.04), Vector3(0, -0.18, 0.04), red, red, red)
	cyl(b, Vector3(0, 0, 0.02), Vector3(0, 0, 0.08), 0.08, BRASS, 10)
	return b.commit()
