extends "res://combat/chatur_ult/_chatur_ult.gd"

const LEAN_TILT := 0.32
const EMERALD := Color("19b043")
const EMERALD_DEEP := Color("0b6a2a")
const EMERALD_LIGHT := Color("7cf0a0")
const GOLDEN := Color("ffc93a")
const GOLD_PALE := Color("fff0b0")
const FACE := Color("2fb85a")
const BEAK := Color("ffb02a")
const RED := Color("d8283a")

static var _meshes := {}


static func warm() -> void:
	for kind in ["body", "wing_r", "wing_l", "dive", "arrow"]:
		mesh_of(kind)


static func mesh_of(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"body": _meshes[kind] = _body_mesh()
			"wing_r": _meshes[kind] = _wing_mesh(1.0, 0.0)
			"wing_l": _meshes[kind] = _wing_mesh(-1.0, 0.0)
			"dive": _meshes[kind] = _dive_mesh()
			"arrow": _meshes[kind] = _arrow_mesh()
	return _meshes[kind]


static func _body(b: GodRangedKit.Build) -> void:
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	for side in [-1.0, 1.0]:
		b.emit = 0.15
		b.tube([Vector3(side * 0.26, 1.55, 0.0), Vector3(side * 0.55, 1.0, 0.22), Vector3(side * 0.5, 0.4, 0.02)], [0.22, 0.2, 0.12], 8, EMERALD, EMERALD_DEEP)
		b.emit = 0.35
		b.tube([Vector3(side * 0.5, 0.42, 0.02), Vector3(side * 0.48, 0.1, 0.06)], [0.09, 0.08], 6, GOLDEN, GOLDEN)
		for t in 3:
			var spread := (float(t) - 1.0) * 0.18
			b.cone(Vector3(side * 0.48, 0.08, 0.08), Vector3(side * 0.48 + spread, 0.0, 0.46), 0.06, 4, GOLDEN, GOLD_PALE)
		b.cone(Vector3(side * 0.48, 0.08, 0.0), Vector3(side * 0.48, 0.0, -0.3), 0.05, 4, GOLDEN, GOLD_PALE)
		b.emit = 0.6
		b.tube(_circle(Vector3(side * 0.5, 0.44, 0.02), 0.13, 10), [0.035], 4, GOLDEN, GOLDEN)
		b.ball(Vector3(side * 0.56, 1.0, 0.34), Vector3(0.16, 0.16, 0.1), GOLD_PALE, GOLDEN, 8, 4)
	for k in 7:
		var a := (float(k) - 3.0) * 0.22
		var along := Vector3(sin(a) * 1.1, -1.25, -0.55)
		b.emit = 0.25
		b.feather(Vector3(0, 1.45, -0.25), along, 0.42, Vector3(0, 0.35, -1).normalized(), EMERALD_DEEP, GOLDEN if k % 2 == 0 else EMERALD_LIGHT)
	b.emit = 0.2
	b.loft([
		[Vector3(0, 1.15, 0.02), x * 0.5, z * 0.36, RED],
		[Vector3(0, 1.45, 0.0), x * 0.4, z * 0.3, RED],
		[Vector3(0, 1.7, 0.0), x * 0.32, z * 0.24, GOLDEN]], 12)
	b.emit = 0.55
	b.tube(_circle(Vector3(0, 1.66, 0.0), 0.34, 14), [0.06], 5, GOLDEN, GOLDEN)
	b.cone(Vector3(0, 1.6, 0.3), Vector3(0, 0.95, 0.42), 0.16, 4, GOLDEN, GOLD_PALE)
	b.emit = 0.12
	b.loft([
		[Vector3(0, 1.65, 0.0), x * 0.3, z * 0.22, EMERALD],
		[Vector3(0, 2.05, 0.02), x * 0.42, z * 0.28, EMERALD],
		[Vector3(0, 2.45, 0.0), x * 0.52, z * 0.3, EMERALD_LIGHT.lerp(EMERALD, 0.5)],
		[Vector3(0, 2.62, 0.0), x * 0.3, z * 0.2, EMERALD],
		[Vector3(0, 2.78, 0.02), x * 0.14, z * 0.13, FACE]], 12)
	b.emit = 0.5
	b.loft([
		[Vector3(0, 1.95, 0.2), x * 0.3, z * 0.1, GOLDEN],
		[Vector3(0, 2.25, 0.27), x * 0.36, z * 0.08, GOLD_PALE],
		[Vector3(0, 2.5, 0.24), x * 0.4, z * 0.06, GOLDEN]], 8)
	b.tube([Vector3(-0.45, 2.45, 0.12), Vector3(0, 2.05, 0.33), Vector3(0.38, 1.72, 0.25)], [0.035], 4, GOLDEN, GOLDEN)
	b.tube([Vector3(0.45, 2.45, 0.12), Vector3(0, 2.05, 0.33), Vector3(-0.38, 1.72, 0.25)], [0.035], 4, GOLDEN, GOLDEN)
	b.emit = 1.0
	b.ball(Vector3(0, 2.05, 0.34), Vector3.ONE * 0.09, EMERALD_LIGHT, EMERALD_LIGHT, 8, 4)
	b.emit = 0.55
	b.tube(_circle(Vector3(0, 2.58, 0.0), 0.44, 16), [0.06], 5, GOLDEN, GOLDEN)
	for k in 9:
		var a := PI * (0.15 + 0.7 * float(k) / 8.0)
		var root := Vector3(-cos(a) * 0.44, 2.55, sin(a) * 0.3 + 0.04)
		b.cone(root, root + Vector3(-cos(a) * 0.08, -0.22, 0.08), 0.05, 3, GOLDEN, GOLD_PALE)
	for side in [-1.0, 1.0]:
		var sh := Vector3(side * 0.5, 2.45, 0.0)
		var el := Vector3(side * 0.98, 2.85, 0.18)
		var hand := Vector3(side * 1.1, 3.45, 0.26)
		b.emit = 0.12
		b.tube([sh, el, hand], [0.14, 0.11, 0.09], 7, EMERALD, FACE)
		b.emit = 0.55
		b.ball(sh + Vector3(side * 0.04, 0.06, 0), Vector3(0.2, 0.14, 0.18), GOLD_PALE, GOLDEN, 8, 4)
		b.cone(sh + Vector3(side * 0.08, 0.12, 0), sh + Vector3(side * 0.42, 0.42, -0.05), 0.08, 4, GOLDEN, GOLD_PALE)
		b.tube(_circle(el.lerp(hand, 0.55), 0.11, 10, Vector3(0, 1, 0)), [0.035], 4, GOLDEN, GOLDEN)
		b.emit = 0.25
		b.ball(hand + Vector3(0, 0.08, 0), Vector3(0.11, 0.14, 0.08), FACE, FACE, 8, 4)
		for f in 3:
			var fs := (float(f) - 1.0) * 0.07
			b.cone(hand + Vector3(fs, 0.16, 0), hand + Vector3(fs * 1.6 + side * 0.04, 0.36, 0.04), 0.03, 3, FACE, GOLDEN)
	b.emit = 0.15
	b.ball(Vector3(0, 3.0, 0.04), Vector3(0.27, 0.3, 0.28), FACE, EMERALD, 12, 7)
	b.emit = 0.45
	b.cone(Vector3(0, 3.0, 0.22), Vector3(0, 2.86, 0.66), 0.14, 6, BEAK, GOLD_PALE)
	b.cone(Vector3(0, 2.92, 0.22), Vector3(0, 2.8, 0.5), 0.09, 5, BEAK, BEAK)
	for side in [-1.0, 1.0]:
		b.emit = 1.0
		b.ball(Vector3(side * 0.12, 3.07, 0.25), Vector3(0.065, 0.05, 0.04), GOLD_PALE, GOLD_PALE, 6, 4)
		b.emit = 0.4
		b.cone(Vector3(side * 0.05, 3.16, 0.27), Vector3(side * 0.28, 3.26, 0.16), 0.045, 3, RED, RED)
		b.emit = 0.6
		b.cone(Vector3(side * 0.24, 3.12, 0.0), Vector3(side * 0.62, 3.5, -0.1), 0.09, 4, GOLDEN, GOLD_PALE)
	b.emit = 0.55
	b.loft([
		[Vector3(0, 3.18, 0.0), x * 0.3, z * 0.29, GOLDEN],
		[Vector3(0, 3.34, 0.0), x * 0.29, z * 0.28, GOLD_PALE],
		[Vector3(0, 3.42, 0.0), x * 0.24, z * 0.23, GOLDEN],
		[Vector3(0, 3.62, 0.0), x * 0.19, z * 0.18, GOLD_PALE],
		[Vector3(0, 3.7, 0.0), x * 0.14, z * 0.14, GOLDEN],
		[Vector3(0, 3.95, 0.0), x * 0.1, z * 0.1, GOLD_PALE],
		[Vector3(0, 4.05, 0.0), x * 0.07, z * 0.07, GOLDEN],
		[Vector3(0, 4.55, 0.0), x * 0.005, z * 0.005, GOLD_PALE]], 10)
	for y in [3.35, 3.66, 3.98]:
		b.tube(_circle(Vector3(0, y, 0), 0.29 - (y - 3.35) * 0.35, 12), [0.03], 4, GOLD_PALE, GOLD_PALE)
	b.emit = 1.0
	b.ball(Vector3(0, 3.3, 0.29), Vector3.ONE * 0.07, EMERALD_LIGHT, EMERALD_LIGHT, 6, 4)


static func _circle(c: Vector3, r: float, n: int, axis := Vector3(0, 1, 0)) -> Array:
	var u := axis.cross(Vector3(0, 0, 1) if absf(axis.z) < 0.9 else Vector3(1, 0, 0)).normalized()
	var w := axis.cross(u).normalized()
	var out := []
	for k in n + 1:
		var a := TAU * float(k) / float(n)
		out.append(c + u * cos(a) * r + w * sin(a) * r)
	return out


static func _wing(b: GodRangedKit.Build, side: float) -> void:
	var face := Vector3(0, 0, 1)
	var bone := [Vector3.ZERO, Vector3(side * 1.3, 0.9, -0.1), Vector3(side * 2.8, 1.55, -0.18), Vector3(side * 4.0, 1.35, -0.24)]
	b.emit = 0.55
	b.tube(bone, [0.13, 0.11, 0.08, 0.04], 6, GOLDEN, GOLD_PALE)
	var along_bone := func(t: float) -> Vector3:
		var seg := clampf(t, 0.0, 0.999) * 3.0
		var i := int(seg)
		return (bone[i] as Vector3).lerp(bone[i + 1], seg - float(i))
	for k in 9:
		var t := 0.05 + 0.5 * float(k) / 8.0
		var root: Vector3 = along_bone.call(t)
		var length := 2.3 - 0.6 * absf(t - 0.3)
		b.emit = 0.18
		b.feather(root + Vector3(0, 0, -0.04), Vector3(side * (0.25 + 0.5 * t), -length, -0.05), 0.55, face, EMERALD_DEEP, EMERALD_LIGHT if k % 2 == 0 else EMERALD)
	for k in 8:
		var a := -0.55 + 1.35 * float(k) / 7.0
		var root: Vector3 = along_bone.call(0.62 + 0.36 * float(k) / 7.0)
		var dir := Vector3(side * cos(a), -sin(a) * 0.9 - 0.25, -0.06)
		b.emit = 0.22
		b.feather(root + Vector3(0, 0, -0.06), dir.normalized() * (2.6 + 0.4 * sin(float(k) * 0.7)), 0.6, face, EMERALD, GOLDEN if k % 2 == 0 else EMERALD_LIGHT)
	for row in 2:
		for k in 10:
			var t := 0.04 + 0.9 * float(k) / 9.0
			var root: Vector3 = along_bone.call(t)
			b.emit = 0.4 if row == 0 else 0.3
			b.feather(root + Vector3(0, 0.05, 0.03 + 0.03 * float(row)), Vector3(side * 0.2, -(0.75 + 0.45 * float(row)), 0.02), 0.42,
				face, GOLDEN if row == 0 else EMERALD, GOLD_PALE if row == 0 else EMERALD_LIGHT)


static func _body_mesh() -> Mesh:
	var b := GodRangedKit.Build.new()
	_body(b)
	return b.commit()


static func _wing_mesh(side: float, sweep: float) -> Mesh:
	var b := GodRangedKit.Build.new()
	b.xf = Transform3D(Basis(Vector3(0, 0, 1), sweep * side), Vector3.ZERO)
	_wing(b, side)
	return b.commit()


static func _dive_mesh() -> Mesh:
	var b := GodRangedKit.Build.new()
	_body(b)
	for side in [-1.0, 1.0]:
		b.xf = Transform3D(Basis(Vector3(1, 0, 0), -0.55) * Basis(Vector3(0, 0, 1), side * 0.75), Vector3(side * 0.45, 2.45, -0.3))
		_wing(b, side)
	return b.commit()


static func _arrow_mesh() -> Mesh:
	var b := GodRangedKit.Build.new()
	b.emit = 0.9
	b.cone(Vector3(0, 0.42, 0), Vector3.ZERO, 0.13, 4, GOLDEN, GOLD_PALE)
	b.emit = 0.5
	b.tube([Vector3(0, 0.4, 0), Vector3(0, 1.75, 0)], [0.035, 0.035], 5, GOLDEN, EMERALD_LIGHT)
	for k in 3:
		var a := TAU * float(k) / 3.0
		var out := Vector3(cos(a), 0, sin(a))
		b.emit = 0.55
		b.feather(Vector3(0, 1.25, 0), Vector3(0, 0.6, 0) + out * 0.08, 0.28, out.cross(Vector3.UP), EMERALD, EMERALD_LIGHT)
	b.emit = 1.0
	b.ball(Vector3(0, 0.5, 0), Vector3.ONE * 0.08, EMERALD_LIGHT, GOLD_PALE, 6, 3)
	b.alpha = 0.55
	b.tube([Vector3(0, 1.8, 0), Vector3(0, 3.4, 0), Vector3(0, 5.2, 0)], [0.12, 0.09, 0.02], 6, EMERALD_LIGHT, GOLD_PALE)
	b.alpha = 1.0
	return b.commit()


func _look() -> Dictionary:
	return {"tint": Color.WHITE, "ember": Color.WHITE, "glow": EMERALD_LIGHT, "shadow": EMERALD_DEEP.darkened(0.35), "rim": 0.75}


func _tilt() -> Basis:
	return Basis(Vector3(1, 0, 0), LEAN_TILT)


func god_art(g: GodRangedKit, life: float) -> void:
	var s := 2.35 * god_fit(10.5)
	var tilt := _tilt()
	var angles := Vector3(LEAN_TILT, 0, 0)
	var stand_until := ChaturSkillData.FINALE_AT - 0.32
	var rise := {"grow": 0.35, "from": 0.55, "travel": tilt * Vector3.UP * 1.6 * s, "tw": Vector2(0.0, 0.4), "ease": 2, "fin": 0.12, "fout": 0.12}
	var base := tilt * Vector3.DOWN * 1.6 * s
	g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 2, "p1": 10.0, "p2": 0.35, "gain": 0.6}), base + tilt * Vector3(0, 3.6, -0.9) * s + tilt * Vector3.UP * 1.6 * s, Vector3.ONE * 4.2 * s, angles, 0.1, stand_until,
		{"grow": 0.45, "from": 0.2, "fin": 0.2, "fout": 0.2, "priority": -1, "spin": Vector3(0, 0, -0.2)})
	g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 11, "p1": 3.0, "p2": 0.2, "gain": 0.45}), Vector3.UP * 0.12, Vector3.ONE * 3.0 * s, K.FLAT, 0.0, stand_until,
		{"grow": 0.4, "from": 0.2, "fin": 0.1, "fout": 0.2})
	g.add(mesh_of("body"), K.SOLID, _look(), base, Vector3.ONE * s, angles, 0.0, stand_until, rise)
	for side in [-1.0, 1.0]:
		var shoulder := base + tilt * (Vector3(side * 0.45, 2.45, -0.28) * s)
		var curve := [0.0, -side * 1.15, 0.28, -side * 1.0, 0.62, side * 0.08, 0.95, -side * 0.06, 1.3, side * 0.1, 1.65, -side * 0.05, stand_until, side * 0.35]
		g.add(mesh_of("wing_r" if side > 0.0 else "wing_l"), K.SOLID, _look(), shoulder, Vector3.ONE * s, angles, 0.0, stand_until,
			rise.merged({"rot_curve": curve, "rot_axis": Vector3(0, 0, 1)}))
		g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 0, "p1": 1.5, "gain": 0.5}), shoulder + tilt * Vector3(side * 2.9, 2.4, -0.4) * s, Vector3.ONE * 2.2 * s, angles, 0.55, stand_until - 0.55,
			{"fin": 0.2, "fout": 0.15, "priority": -1})
	g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.3}), base + tilt * Vector3(0, 4.6, 0.0) * s + tilt * Vector3.UP * 1.6 * s, Vector3.ONE * 1.4 * s, Vector3.ZERO, 0.4, stand_until - 0.4,
		{"fin": 0.08, "fout": 0.15})
	for k in (4 if K.lean() else 9):
		var at := Vector3((K.rand(float(k)) - 0.5) * 8.5, 3.0 + 4.0 * K.rand(float(k) + 2.0), (K.rand(float(k) + 5.0) - 0.5) * 2.0) * s * 0.55 + Vector3.UP * 1.6 * s
		g.add(K.mesh("feather"), K.SOLID, {"motion": 3, "hold": 1.6, "drift": Vector3(0.3, -1.2, 0.4), "sway": 0.5, "tumble": 2.5, "tint": EMERALD_LIGHT, "ember": EMERALD_LIGHT, "glow": GOLD_PALE, "rim": 0.6, "shadow": EMERALD_DEEP},
			at, Vector3.ONE * 1.4, Vector3.ZERO, 0.5 + 0.12 * float(k), 1.6)
	_dive(g, s)


func _dive(g: GodRangedKit, s: float) -> void:
	var land := g.global_basis.inverse() * (mid - g.global_position) + Vector3.UP * 0.6
	var from := Vector3(0, 7.5 * s * 0.55, -1.0)
	var dir := (land - from).normalized()
	var y := dir
	var x := y.cross(Vector3(0, 0, 1)).normalized() if absf(y.z) < 0.95 else Vector3(1, 0, 0)
	var z := x.cross(y).normalized()
	var angles := Basis(x, y, z).get_euler()
	var start := ChaturSkillData.FINALE_AT - 0.34
	var fly := 0.32
	var look := _look().merged({"glow": GOLD_PALE, "rim": 1.0})
	var crown := Basis(x, y, z) * Vector3(0, 4.2, 0) * s * 0.85
	g.add(mesh_of("dive"), K.SOLID, look, from - crown, Vector3.ONE * s * 0.85, angles, start, fly + 0.05,
		{"travel": land - from, "tw": Vector2(0.0, fly), "ease": 1, "fin": 0.03, "fout": 0.04})
	var yb := -dir
	var xb := yb.cross(Vector3(0, 0, 1)).normalized() if absf(yb.z) < 0.95 else Vector3(1, 0, 0)
	var zb := xb.cross(yb).normalized()
	g.add(K.mesh("column"), K.GLOW, MAIN.merged({"mode": 3, "p1": 6.0, "p2": 1.2, "gain": 0.9}), land, Vector3(0.55 * s, (land - from).length(), 0.55 * s),
		Basis(xb, yb, zb).get_euler(), start + 0.06, fly + 0.25, {"fin": 0.05, "fout": 0.2})


func _arrow_look(size_travel: float) -> Dictionary:
	return {"motion": 1, "flight": 0.18, "travel": size_travel, "hold": 0.55, "stick": 1.0, "accelerate": 0.6,
		"tint": Color.WHITE, "ember": Color.WHITE, "glow": EMERALD_LIGHT, "shadow": EMERALD_DEEP, "rim": 0.7}


func wave_art(index: int, live: Array[Node3D]) -> void:
	var lean := K.lean()
	var r := root(mid, 1.4, "GarudaRain%d" % index)
	if not r:
		return
	var sky := (-cam_dir * 0.55 + Vector3.UP).normalized()
	var xforms: Array = []
	var customs: Array = []
	var hits: Array[Vector3] = []
	var per: int = [1, 3, 1][index]
	var size: float = [2.4, 1.7, 2.1][index]
	for i in live.size():
		if lean and i >= 6:
			break
		var at := foot(live[i]) - mid
		for k in per:
			var off := Vector3.ZERO if per == 1 else K.scatter(k, per, 0.9, float(i) + 0.5)
			xforms.append(K.falling(at + off, -sky + Vector3(off.x, 0, off.z) * 0.05, size, float(k)))
			customs.append(Color(0.06 * float(k) + 0.015 * float(i % 4), K.rand(float(i * 3 + k)), 1.0, 0))
			hits.append(at + off)
	if index == 2:
		var n := 6 if lean else 12
		for k in n:
			var at := K.scatter(k, n, ChaturSkillData.REACH * 0.85, 2.0)
			xforms.append(K.falling(at, -sky, 1.8, float(k)))
			customs.append(Color(0.02 * float(k), K.rand(float(k) + 9.0), 1.0, 0))
			hits.append(at)
		r.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 11, "p1": 5.0, "p2": 0.12, "gain": 0.8}), Vector3.UP * 0.15, Vector3.ONE * ChaturSkillData.REACH * 0.7, K.FLAT, 0.0, 0.9,
			{"spin": Vector3(0, 2.4, 0), "fin": 0.05, "fout": 0.35})
	r.swarm(mesh_of("arrow"), K.SOLID, _arrow_look(4.5), xforms, customs, 0.0, 1.3, {"fin": 0.01, "fout": 0.15})
	for k in hits.size():
		if k >= (8 if lean else 16):
			break
		var delay := 0.2 + float(customs[k].r)
		r.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 1, "p1": 0.9, "gain": 1.0}), hits[k] + Vector3.UP * 0.1, Vector3.ONE * (1.6 if index != 1 else 1.1), K.FLAT, delay, 0.45,
			{"fin": 0.01, "fout": 0.2})
	for i in live.size():
		if i >= (4 if lean else 8):
			break
		var h := height(live[i])
		r.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 8, "billboard": true, "gain": 0.8}), foot(live[i]) - mid + Vector3.UP * h * 0.6, Vector3.ONE * 1.3, Vector3.ZERO, 0.22, 0.4,
			{"fin": 0.01, "fout": 0.2})


func finale_art(live: Array[Node3D]) -> void:
	var lean := K.lean()
	var reach := ChaturSkillData.REACH
	var f := facing_root(mid, 2.6, "GarudaLand")
	if not f:
		return
	f.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 0, "billboard": true, "p1": 1.4, "gain": 0.6}), Vector3.UP * 1.5, Vector3.ONE * 3.0, Vector3.ZERO, 0.0, 0.4,
		{"fin": 0.01, "fout": 0.3, "to": Vector3.ONE * 1.6})
	f.add(K.mesh("column"), K.GLOW, MAIN.merged({"mode": 3, "p1": 5.0, "p2": 1.4, "gain": 0.55}), Vector3.ZERO, Vector3(reach * 0.16, 8.0, reach * 0.16), Vector3.ZERO, 0.05, 1.1,
		{"fin": 0.05, "fout": 0.5, "to": Vector3(2.2, 1.0, 2.2), "spin": Vector3(0, 3.0, 0)})
	f.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 11, "p1": 7.0, "p2": 0.1, "gain": 0.6}), Vector3.UP * 0.18, Vector3.ONE * reach * 0.9, K.FLAT, 0.0, 1.3,
		{"spin": Vector3(0, -3.0, 0), "fin": 0.02, "fout": 0.6, "grow": 0.3, "from": 0.2})
	for side in [-1.0, 1.0]:
		f.add(mesh_of("wing_r" if side > 0.0 else "wing_l"), K.SOLID, _look().merged({"glow": GOLD_PALE, "rim": 1.0, "heat": 0.25}),
			Vector3(side * 0.6, 0.25, 0.0), Vector3.ONE * 1.45, Vector3(-PI / 2 + 0.25, 0, 0), 0.0, 1.6,
			{"grow": 0.25, "from": 0.4, "fin": 0.03, "fout": 0.7, "rot_curve": [0.0, -side * 0.6, 0.3, side * 0.08], "rot_axis": Vector3(0, 0, 1)})
	var n := 8 if lean else 16
	for k in n:
		var a := TAU * float(k) / float(n) + 0.2
		var out := Vector3(sin(a), 0.0, cos(a))
		f.add(K.mesh("feather"), K.SOLID, {"tint": EMERALD_LIGHT if k % 2 == 0 else GOLD_PALE, "ember": EMERALD_LIGHT, "glow": GOLD_PALE, "rim": 0.7, "shadow": EMERALD_DEEP},
			Vector3.UP * 1.2, Vector3.ONE * 2.2, Vector3(K.rand(float(k)) * 3.0, a, 0), 0.0, 1.2,
			{"travel": out * reach * (0.55 + 0.35 * K.rand(float(k) + 1.0)) + Vector3.UP * 1.5, "tw": Vector2(0.0, 1.0), "ease": 2, "lob": 2.5, "spin": Vector3(5.0, 2.0, 3.0), "fin": 0.02, "fout": 0.4})
	for i in live.size():
		if i >= (5 if lean else 10):
			break
		var at := f.global_basis.inverse() * (foot(live[i]) - mid) + Vector3.UP * height(live[i])
		f.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 1.3}), at, Vector3.ONE * 2.2, Vector3.ZERO, 0.05, 0.5, {"fin": 0.01, "fout": 0.3})
		f.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 8, "billboard": true, "gain": 0.9}), at, Vector3.ONE * 1.8, Vector3.ZERO, 0.0, 0.5, {"fin": 0.01, "fout": 0.3})
