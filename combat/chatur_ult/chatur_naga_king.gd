extends "res://combat/chatur_ult/_chatur_ult.gd"

const NAGA := Color("17a894")
const NAGA_DEEP := Color("0a4f4e")
const NAGA_LIGHT := Color("7af0dc")
const BELLY := Color("f4e2a8")
const GOLDEN := Color("ffc93a")
const GOLD_PALE := Color("fff0b0")
const FOAM := Color("f2fffc")
const SEA := {"c_core": Color("f4fffd"), "c_mid": Color("5ae8d8"), "c_edge": Color("0a5a66")}
const FOAMY := {"c_core": Color("ffffff"), "c_mid": Color("dafff8"), "c_edge": Color("4ab8c0")}

const FORK := Vector3(0, 3.0, -0.05)

static var _meshes := {}

var _god: WeakRef
var _scale := 1.0


static func warm() -> void:
	for kind in ["naga", "head", "wave"]:
		mesh_of(kind)


static func mesh_of(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"naga": _meshes[kind] = _naga_mesh()
			"head": _meshes[kind] = _strike_mesh()
			"wave": _meshes[kind] = _wave_mesh()
	return _meshes[kind]


static func head_at(k: int) -> Vector3:
	var a := (float(k) - 3.0) * 0.4
	var reach := 2.0 if k != 3 else 2.25
	return FORK + Vector3(sin(a) * reach * 1.1, cos(a) * reach * 0.8 - absf(float(k) - 3.0) * 0.1, 0.4)


static func _head(b: GodRangedKit.Build, at: Vector3, look: Vector3, size: float, crown: bool) -> void:
	var f := look.normalized()
	var side := f.cross(Vector3.UP).normalized()
	if side.length() < 0.1:
		side = Vector3(1, 0, 0)
	var up := side.cross(f).normalized()
	b.emit = 0.18
	b.ball(at, Vector3(0.3, 0.27, 0.34) * size, NAGA_LIGHT.lerp(NAGA, 0.4), NAGA, 10, 6)
	b.tube([at + f * 0.1 * size, at + f * 0.42 * size + up * -0.04 * size, at + f * 0.66 * size + up * -0.08 * size], [0.2 * size, 0.15 * size, 0.08 * size], 8, NAGA, NAGA_LIGHT)
	b.emit = 0.3
	b.tube([at - up * 0.14 * size, at + f * 0.5 * size - up * 0.18 * size], [0.13 * size, 0.06 * size], 6, BELLY, BELLY)
	for s in [-1.0, 1.0]:
		b.emit = 1.0
		b.ball(at + f * 0.2 * size + side * s * 0.17 * size + up * 0.1 * size, Vector3.ONE * 0.065 * size, GOLD_PALE, GOLDEN, 6, 4)
		b.emit = 0.7
		b.cone(at + f * 0.5 * size + side * s * 0.07 * size - up * 0.1 * size, at + f * 0.54 * size + side * s * 0.07 * size - up * 0.3 * size, 0.035 * size, 3, FOAM, FOAM)
	for k in 5:
		var a := (float(k) - 2.0) * 0.38
		var tip := at + up * (0.3 + 0.12 * cos(a)) * size - f * 0.5 * size + side * sin(a) * 0.32 * size
		b.emit = 0.6
		b.cone(at + up * 0.14 * size - f * 0.1 * size, tip, 0.07 * size, 4, GOLDEN, GOLD_PALE)
	if crown:
		b.emit = 0.65
		b.loft([
			[at + up * 0.22 * size, side * 0.17 * size, f * 0.15 * size, GOLDEN],
			[at + up * 0.42 * size, side * 0.12 * size, f * 0.1 * size, GOLD_PALE],
			[at + up * 0.62 * size, side * 0.07 * size, f * 0.06 * size, GOLDEN],
			[at + up * 1.05 * size, side * 0.005, f * 0.005, GOLD_PALE]], 8)


static func _naga_mesh() -> Mesh:
	var b := GodRangedKit.Build.new()
	var coil := []
	var radii := []
	for k in 25:
		var t := float(k) / 24.0
		var a := t * TAU * 1.5 + 0.6
		var r := lerpf(1.35, 0.35, t)
		coil.append(Vector3(cos(a) * r, 0.15 + t * 0.9, sin(a) * r * 0.8 - 0.2))
		radii.append(lerpf(0.26, 0.42, t))
	b.emit = 0.12
	b.tube(coil, radii, 9, NAGA_DEEP, NAGA)
	var trunk := [coil[coil.size() - 1], Vector3(0.1, 1.6, 0.05), Vector3(-0.05, 2.4, 0.08), FORK]
	b.tube(trunk, [0.42, 0.44, 0.42, 0.4], 10, NAGA, NAGA_LIGHT.lerp(NAGA, 0.5))
	b.emit = 0.22
	b.tube([Vector3(0.12, 1.2, 0.38), Vector3(0.1, 1.7, 0.44), Vector3(-0.02, 2.4, 0.44), FORK + Vector3(0, 0, 0.36)], [0.2, 0.24, 0.24, 0.2], 6, BELLY, BELLY)
	b.emit = 0.5
	for y in [1.35, 1.95, 2.55]:
		var ring := []
		for k in 13:
			var a := TAU * float(k) / 12.0
			ring.append(Vector3(cos(a) * 0.47, y, sin(a) * 0.47 + 0.05))
		b.tube(ring, [0.045], 4, GOLDEN, GOLDEN)
	for k in 7:
		var head := head_at(k)
		var bend := FORK.lerp(head, 0.5) + Vector3((head.x - FORK.x) * 0.15, 0.25, 0.25)
		b.emit = 0.14
		b.tube(GodRangedKit.Build.bezier(FORK, bend, head - Vector3(0, 0.15, 0.15), 6), [0.38, 0.34, 0.31, 0.29, 0.28, 0.27, 0.27], 8, NAGA, NAGA_LIGHT.lerp(NAGA, 0.45))
		b.emit = 0.24
		b.tube(GodRangedKit.Build.bezier(FORK + Vector3(0, 0, 0.22), bend + Vector3(0, 0, 0.2), head - Vector3(0, 0.25, 0.0), 6), [0.13, 0.12, 0.11, 0.1, 0.1, 0.1, 0.09], 5, BELLY, BELLY)
		var look := Vector3((head.x - FORK.x) * 0.3, -0.45, 1.0)
		_head(b, head, look, 1.75 if k == 3 else 1.4, k == 3)
	return b.commit()


static func _strike_mesh() -> Mesh:
	var b := GodRangedKit.Build.new()
	_head(b, Vector3(0, 0, -0.62), Vector3(0, 0, 1), 1.0, false)
	b.emit = 0.18
	b.tube([Vector3(0, -0.05, -0.75), Vector3(0.15, 0.1, -1.6), Vector3(-0.1, 0.0, -2.6), Vector3(0.05, 0.15, -3.8)], [0.24, 0.24, 0.22, 0.05], 8, NAGA, NAGA_DEEP)
	b.emit = 0.3
	b.tube([Vector3(0, -0.2, -0.8), Vector3(0.15, -0.08, -1.6), Vector3(-0.1, -0.16, -2.6)], [0.1, 0.1, 0.06], 5, BELLY, BELLY)
	return b.commit()


static func _wave_mesh() -> Mesh:
	var b := GodRangedKit.Build.new()
	var profile := [Vector2(-2.4, 0.0), Vector2(-1.2, 0.5), Vector2(-0.3, 1.6), Vector2(0.2, 2.8), Vector2(0.8, 3.9), Vector2(1.7, 4.5), Vector2(2.6, 4.2), Vector2(3.1, 3.4), Vector2(3.0, 2.8)]
	var cols := [NAGA_DEEP, NAGA_DEEP, NAGA_DEEP.lerp(NAGA, 0.5), NAGA, NAGA, Color("3ad8c8"), NAGA_LIGHT, NAGA_LIGHT.lerp(FOAM, 0.6), FOAM]
	var emits := [0.0, 0.04, 0.08, 0.12, 0.16, 0.22, 0.3, 0.38, 0.4]
	var n := 20
	for i in n:
		var x0 := -1.0 + 2.0 * float(i) / float(n)
		var x1 := -1.0 + 2.0 * float(i + 1) / float(n)
		var h0 := maxf(0.04, 1.0 - x0 * x0 * x0 * x0)
		var h1 := maxf(0.04, 1.0 - x1 * x1 * x1 * x1)
		var lag0 := 0.6 * x0 * x0
		var lag1 := 0.6 * x1 * x1
		for j in profile.size() - 1:
			var p: Vector2 = profile[j]
			var q: Vector2 = profile[j + 1]
			var a := Vector3(x0, p.y * h0, p.x - lag0)
			var c := Vector3(x1, p.y * h1, p.x - lag1)
			var d := Vector3(x1, q.y * h1, q.x - lag1)
			var e := Vector3(x0, q.y * h0, q.x - lag0)
			b.emit = emits[j]
			b.quad(a, c, d, e, cols[j], cols[j + 1])
	return b.commit()


func _look() -> Dictionary:
	return {"tint": Color.WHITE, "ember": Color.WHITE, "glow": NAGA_LIGHT, "shadow": NAGA_DEEP.darkened(0.4), "rim": 0.75}


func _tilt() -> Basis:
	return Basis(Vector3(1, 0, 0), 0.45)


func god_art(g: GodRangedKit, life: float) -> void:
	_god = weakref(g)
	var s := 2.3 * god_fit(11.0)
	_scale = s
	var tilt := _tilt()
	var stand_until := ChaturSkillData.FINALE_AT - 0.05
	g.add(K.mesh("quad"), K.VEIL, SEA.merged({"mode": 0, "p1": 1.4, "gain": 0.6, "c_core": NAGA_DEEP, "c_mid": NAGA_DEEP, "c_edge": Color("04201f")}), Vector3.UP * 0.05, Vector3.ONE * 3.4 * s, K.FLAT, 0.0, life,
		{"grow": 0.4, "from": 0.2, "fin": 0.1, "fout": 0.4, "priority": -2})
	g.add(K.mesh("quad"), K.GLOW, SEA.merged({"mode": 11, "p1": 4.0, "p2": 0.12, "gain": 0.9}), Vector3.UP * 0.1, Vector3.ONE * 3.2 * s, K.FLAT, 0.0, life,
		{"spin": Vector3(0, -2.2, 0), "grow": 0.4, "from": 0.2, "fin": 0.1, "fout": 0.4})
	for k in (2 if K.lean() else 3):
		g.add(K.mesh("quad"), K.GLOW, FOAMY.merged({"mode": 1, "p1": 0.7, "gain": 0.8}), Vector3.UP * 0.12, Vector3.ONE * 4.0 * s, K.FLAT, 0.2 + 0.5 * float(k), 0.9,
			{"fin": 0.02, "fout": 0.3})
	g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 2, "p1": 7.0, "p2": 0.38, "gain": 0.6}), tilt * Vector3(0, 4.3, -0.8) * s, Vector3.ONE * 3.6 * s, Vector3(0.3, 0, 0), 0.25, stand_until - 0.25,
		{"grow": 0.45, "from": 0.2, "fin": 0.2, "fout": 0.2, "priority": -1, "spin": Vector3(0, 0, 0.18)})
	g.add(mesh_of("naga"), K.SOLID, _look(), tilt * Vector3.DOWN * 3.2 * s, Vector3.ONE * s, Vector3(0.45, 0, 0), 0.0, stand_until,
		{"travel": tilt * Vector3.UP * 3.2 * s, "tw": Vector2(0.0, 0.55), "ease": 2, "bob": 0.18 * s, "rot_curve": [0.0, -0.12, 0.6, 0.0, 1.2, 0.1, 1.8, -0.06, 2.4, 0.08], "rot_axis": Vector3(0, 0, 1), "fin": 0.12, "fout": 0.15})
	for k in 7:
		var at := tilt * (head_at(k) + Vector3(0, 0.15, 0.35)) * s
		g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.1}), at, Vector3.ONE * (0.9 if k != 3 else 1.3) * s * 0.55, Vector3.ZERO, 0.55 + 0.04 * float(k), 0.45,
			{"fin": 0.05, "fout": 0.3})
	for k in (3 if K.lean() else 6):
		var a := TAU * float(k) / 6.0
		g.add(K.mesh("quad"), K.GLOW, FOAMY.merged({"mode": 8, "billboard": true, "gain": 0.8}), Vector3(cos(a) * 1.3, 0.5, sin(a) * 1.0) * s, Vector3.ONE * 1.4 * s, Vector3.ZERO, 0.1 * float(k), 0.6,
			{"travel": Vector3.UP * 1.5 * s, "fin": 0.02, "fout": 0.3})
	_tidal(g, s)


func _tidal(g: GodRangedKit, s: float) -> void:
	var start := ChaturSkillData.FINALE_AT - 0.42
	var land := g.global_basis.inverse() * (mid - g.global_position)
	var reach := ChaturSkillData.REACH
	var width := reach * 1.05
	var from := Vector3(0, 0, -2.0)
	var to := Vector3(land.x, 0, land.z + reach * 0.35)
	g.add(mesh_of("wave"), K.SOLID, {"tint": Color.WHITE, "ember": Color.WHITE, "glow": FOAM, "shadow": Color("06363a"), "rim": 0.85},
		from, Vector3(width * 0.85, 1.7, 1.3), Vector3.ZERO, start, 0.85,
		{"travel": to - from, "tw": Vector2(0.0, 0.45), "ease": 1, "scale_curve": [0.0, 0.45, 0.3, 1.0, 0.5, 1.0, 0.85, 0.2], "fin": 0.08, "fout": 0.3})
	g.add(K.mesh("quad"), K.GLOW, SEA.merged({"mode": 16, "p1": 3.0, "gain": 0.7}), from + Vector3(0, 7.4, 2.0), Vector3(0.7, width * 0.8, 1.0), Vector3(0, 0, PI / 2), start + 0.08, 0.45,
		{"travel": to - from, "tw": Vector2(0.0, 0.45), "ease": 1, "fin": 0.05, "fout": 0.15})


func _head_world(k: int) -> Vector3:
	var g := _god.get_ref() as GodRangedKit if _god else null
	if is_instance_valid(g):
		return g.global_transform * (_tilt() * head_at(k) * _scale)
	return god_spot() + Vector3.UP * 6.0


func _lunge(r: GodRangedKit, from: Vector3, foe: Node3D, delay: float) -> void:
	var to := foot(foe) + Vector3.UP * height(foe) - r.global_position
	var start := from - r.global_position
	var d := to - start
	var length := d.length()
	if length < 0.5:
		return
	var yaw := atan2(d.x, d.z)
	var pitch := -asin(clampf(d.y / length, -1.0, 1.0))
	var fly := 0.22
	r.add(mesh_of("head"), K.SOLID, _look(), start, Vector3.ONE * 1.1, Vector3(pitch, yaw, 0), delay, fly + 0.22,
		{"travel": d, "tw": Vector2(0.0, fly), "ease": 1, "fin": 0.04, "fout": 0.12})
	r.add(K.mesh("column"), K.GLOW, SEA.merged({"mode": 3, "p1": 5.0, "p2": 1.0, "gain": 0.32}), to, Vector3(0.2, length, 0.2), _up_to(-d), delay + 0.04, fly + 0.18,
		{"fin": 0.04, "fout": 0.15})
	_splash(r, to, delay + fly, 1.0)


static func _up_to(dir: Vector3) -> Vector3:
	var y := dir.normalized()
	var x := y.cross(Vector3(0, 0, 1)).normalized() if absf(y.z) < 0.95 else Vector3(1, 0, 0)
	return Basis(x, y, x.cross(y).normalized()).get_euler()


func _splash(r: GodRangedKit, at: Vector3, delay: float, size: float) -> void:
	r.add(K.mesh("quad"), K.GLOW, FOAMY.merged({"mode": 8, "billboard": true, "gain": 0.5}), at, Vector3.ONE * 1.6 * size, Vector3.ZERO, delay, 0.45,
		{"fin": 0.01, "fout": 0.25, "to": Vector3.ONE * 1.4})
	r.add(K.mesh("quad"), K.GLOW, SEA.merged({"mode": 1, "p1": 0.8, "gain": 0.9}), Vector3(at.x, 0.1, at.z), Vector3.ONE * 2.2 * size, K.FLAT, delay, 0.5,
		{"fin": 0.01, "fout": 0.25})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var lean := K.lean()
	var r := root(mid, 1.3, "NagaStrike%d" % index)
	if not r:
		return
	var limit: int = [4, 7, 3][index]
	if lean:
		limit = mini(limit, 3)
	for i in live.size():
		if i >= limit:
			break
		var k := (i * 3 + index * 2 + 1) % 7
		_lunge(r, _head_world(k), live[i], 0.04 * float(i))
	if index == 2:
		for i in live.size():
			if lean and i >= 6:
				break
			var at := foot(live[i]) - mid
			r.add(K.mesh("column"), K.GLOW, SEA.merged({"mode": 3, "p1": 4.0, "p2": 1.0, "gain": 0.9}), at, Vector3(0.9, 5.0, 0.9), Vector3.ZERO, 0.02 * float(i), 0.7,
				{"fin": 0.02, "fout": 0.3, "grow": 0.15, "from": 0.3})
			r.add(K.mesh("column"), K.GLOW, FOAMY.merged({"mode": 3, "p1": 5.0, "p2": 1.2, "gain": 0.7}), at, Vector3(0.4, 5.5, 0.4), Vector3.ZERO, 0.02 * float(i), 0.6,
				{"fin": 0.02, "fout": 0.3})
			_splash(r, at + Vector3.UP * 0.3, 0.02 * float(i), 1.2)
		r.add(K.mesh("quad"), K.GLOW, SEA.merged({"mode": 11, "p1": 4.0, "p2": 0.12, "gain": 0.6}), Vector3.UP * 0.12, Vector3.ONE * ChaturSkillData.REACH * 0.75, K.FLAT, 0.0, 0.9,
			{"spin": Vector3(0, -2.0, 0), "fin": 0.05, "fout": 0.4})


func finale_art(live: Array[Node3D]) -> void:
	var lean := K.lean()
	var reach := ChaturSkillData.REACH
	var f := root(mid, 2.4, "NagaTide")
	if not f:
		return
	f.add(K.mesh("quad"), K.VEIL, SEA.merged({"mode": 0, "p1": 1.2, "gain": 0.5, "c_core": NAGA, "c_mid": NAGA_DEEP, "c_edge": NAGA_DEEP}), Vector3.UP * 0.15, Vector3.ONE * reach * 0.95, K.FLAT, 0.0, 1.2,
		{"fin": 0.02, "fout": 0.6, "priority": -2})
	f.add(K.mesh("quad"), K.GLOW, SEA.merged({"mode": 1, "p1": 1.3, "p2": 0.9, "gain": 0.75}), Vector3.UP * 0.22, Vector3.ONE * reach * 1.2, K.FLAT, 0.0, 1.0,
		{"fin": 0.01, "fout": 0.3})
	f.add(K.mesh("quad"), K.GLOW, SEA.merged({"mode": 11, "p1": 6.0, "p2": 0.1, "gain": 0.9}), Vector3.UP * 0.18, Vector3.ONE * reach * 0.9, K.FLAT, 0.0, 1.6,
		{"spin": Vector3(0, -3.0, 0), "fin": 0.02, "fout": 0.8})
	var n := 5 if lean else 9
	for k in n:
		var at := K.scatter(k, n, reach * 0.9, 4.0) + Vector3.UP * 0.6
		f.add(K.mesh("quad"), K.GLOW, SEA.merged({"mode": 8, "billboard": true, "gain": 0.45}), at, Vector3.ONE * (1.6 + 1.0 * K.rand(float(k))), Vector3.ZERO, 0.03 * float(k), 0.65,
			{"travel": Vector3.UP * 1.8, "fin": 0.02, "fout": 0.35, "to": Vector3.ONE * 1.5})
	for i in live.size():
		if i >= (5 if lean else 10):
			break
		var at := foot(live[i]) - mid
		f.add(K.mesh("column"), K.GLOW, SEA.merged({"mode": 3, "p1": 4.0, "p2": 1.0, "gain": 0.75}), at, Vector3(1.0, 6.0, 1.0), Vector3.ZERO, 0.05, 0.8,
			{"fin": 0.02, "fout": 0.4, "grow": 0.12, "from": 0.3})
		_splash(f, at + Vector3.UP * height(live[i]), 0.05, 1.3)
