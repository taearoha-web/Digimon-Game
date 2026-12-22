extends "res://combat/chatur_ult/_chatur_ult.gd"

const TALL := 8.8
const OBS := Color("261e2e")
const OBS_HI := Color("4a3e58")
const CRIMSON := Color("ff2a44")
const HOT := Color("ffc8b0")
const GILT := Color("e9b443")
const SKIN := Color("2f6050")
const FANG := Color("fff6e8")

const GRIP := Vector3(2.95, 5.9, 0.75)
const NOOSE := Vector3(-2.95, 3.0, 1.7)

const FRONT := 1.6

static var _meshes := {}


static func warm() -> void:
	for kind in ["yama", "club", "chain", "seal"]:
		_mesh(kind)


static func _mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"yama":
				_meshes[kind] = _build_yama()
			"club":
				_meshes[kind] = _build_club()
			"chain":
				_meshes[kind] = _build_chain()
			"seal":
				_meshes[kind] = _build_seal()
	return _meshes[kind]


static func _ring(b: GodRangedKit.Build, c: Vector3, rx: float, rz: float, thick: float, col: Color, n := 18, y_wave := 0.0) -> void:
	var path := []
	for k in n + 1:
		var a := TAU * float(k) / float(n)
		path.append(c + Vector3(sin(a) * rx, sin(a * 4.0) * y_wave, cos(a) * rz))
	b.tube(path, [thick], 4, col, col)


static func _build_yama() -> ArrayMesh:
	var b := GodRangedKit.Build.new()
	var prof := [[-0.6, 1.75, 1.15], [0.6, 1.62, 1.05], [1.8, 1.75, 1.1], [3.0, 2.05, 1.22], [3.9, 2.15, 1.18], [4.4, 1.05, 0.8], [4.75, 0.5, 0.45]]
	var rings := []
	for i in prof.size():
		var y := float(prof[i][0])
		rings.append([Vector3(0, y, 0.08), Vector3(float(prof[i][1]), 0, 0), Vector3(0, 0, float(prof[i][2])), OBS.lerp(OBS_HI, clampf(y / 4.4, 0.0, 1.0)), 0.0, 1.0])
	b.loft(rings, 16)
	_ring(b, Vector3(0, 0.75, 0.08), 1.66, 1.08, 0.12, GILT, 22)
	b.emit = 1.0
	b.tube([Vector3(-1.6, 3.7, 0.95), Vector3(-0.7, 2.5, 1.2), Vector3(0, 1.4, 1.17)], [0.07], 4, CRIMSON, CRIMSON)
	b.tube([Vector3(1.6, 3.7, 0.95), Vector3(0.7, 2.5, 1.2), Vector3(0, 1.4, 1.17)], [0.07], 4, CRIMSON, CRIMSON)
	b.tube([Vector3(-1.9, 3.3, 0.9), Vector3(0, 3.55, 1.3), Vector3(1.9, 3.3, 0.9)], [0.06], 4, CRIMSON, CRIMSON)
	b.ball(Vector3(0, 2.55, 1.25), Vector3(0.36, 0.36, 0.2), HOT, CRIMSON, 10, 5)
	b.emit = 0.0
	b.ball(Vector3(0, 2.55, 1.15), Vector3(0.52, 0.52, 0.2), GILT, GILT.darkened(0.3), 10, 5)
	for side in [-1.0, 1.0]:
		var sh := Vector3(side * 2.1, 4.05, 0.05)
		b.ball(sh, Vector3(1.0, 0.72, 0.92), OBS_HI, OBS, 12, 6)
		b.ball(sh + Vector3(side * 0.25, -0.45, 0.05), Vector3(0.95, 0.5, 0.88), OBS, OBS, 12, 5)
		_ring(b, sh + Vector3(0, -0.1, 0), 1.0, 0.92, 0.07, GILT, 18)
		b.emit = 1.0
		for j in 2:
			var base := sh + Vector3(side * (0.35 + 0.35 * j), 0.45, -0.1 + 0.15 * j)
			b.cone(base, base + Vector3(side * (0.55 + 0.2 * j), 1.1 - 0.25 * j, -0.2), 0.2, 5, CRIMSON, HOT)
		b.emit = 0.0
	var head := Vector3(0, 5.25, 0.2)
	b.ball(head, Vector3(0.74, 0.82, 0.72), SKIN.lightened(0.12), SKIN.darkened(0.25), 14, 7)
	b.tube([head + Vector3(-0.55, 0.25, 0.55), head + Vector3(-0.15, 0.12, 0.7)], [0.1, 0.07], 4, OBS, OBS)
	b.tube([head + Vector3(0.55, 0.25, 0.55), head + Vector3(0.15, 0.12, 0.7)], [0.1, 0.07], 4, OBS, OBS)
	b.emit = 1.0
	for side in [-1.0, 1.0]:
		b.ball(head + Vector3(side * 0.28, 0.02, 0.66), Vector3(0.14, 0.1, 0.07), Color("fff4c8"), Color("ffb040"), 8, 4)
	b.emit = 0.0
	b.ball(head + Vector3(0, -0.42, 0.55), Vector3(0.38, 0.13, 0.16), Color("1a0a10"), Color("1a0a10"), 8, 4)
	for side in [-1.0, 1.0]:
		b.cone(head + Vector3(side * 0.22, -0.36, 0.66), head + Vector3(side * 0.26, -0.72, 0.68), 0.07, 4, FANG, FANG)
	var crown := []
	var tiers := [[5.75, 0.8], [6.15, 0.7], [6.6, 0.52], [7.1, 0.36], [7.65, 0.2], [8.5, 0.02]]
	for i in tiers.size():
		crown.append([Vector3(0, float(tiers[i][0]), 0.15), Vector3(float(tiers[i][1]), 0, 0), Vector3(0, 0, float(tiers[i][1])), GILT.lightened(0.1 * float(i % 2)), 0.0, 1.0])
	b.loft(crown, 12)
	_ring(b, Vector3(0, 5.78, 0.15), 0.84, 0.84, 0.09, GILT.darkened(0.15), 18, 0.06)
	b.emit = 1.0
	for i in 3:
		var t: Array = tiers[i + 1]
		_ring(b, Vector3(0, float(t[0]), 0.15), float(t[1]) + 0.02, float(t[1]) + 0.02, 0.05, CRIMSON, 14)
	b.ball(Vector3(0, 6.05, 0.95), Vector3(0.17, 0.2, 0.1), HOT, CRIMSON, 8, 4)
	b.emit = 0.0
	for side in [-1.0, 1.0]:
		var e := Vector3(side * 0.82, 5.55, 0.15)
		b.tri(e, e + Vector3(side * 0.55, 0.55, -0.1), e + Vector3(side * 0.1, -0.55, 0.0), GILT, GILT.lightened(0.2), GILT.darkened(0.2))
	b.tube([Vector3(2.15, 3.95, 0.1), Vector3(3.05, 4.65, 0.5), GRIP + Vector3(0, -0.25, 0)], [0.62, 0.52, 0.45], 8, OBS_HI, OBS)
	_ring(b, Vector3(3.0, 4.95, 0.55), 0.5, 0.5, 0.07, GILT, 14)
	b.ball(GRIP, Vector3(0.42, 0.42, 0.42), SKIN, SKIN.darkened(0.2), 8, 4)
	b.tube([Vector3(-2.15, 3.95, 0.1), Vector3(-2.9, 3.4, 0.85), NOOSE], [0.62, 0.52, 0.44], 8, OBS_HI, OBS)
	_ring(b, Vector3(-2.9, 3.35, 0.95), 0.5, 0.5, 0.07, GILT, 14)
	b.ball(NOOSE, Vector3(0.4, 0.4, 0.4), SKIN, SKIN.darkened(0.2), 8, 4)
	b.emit = 1.0
	b.tube([NOOSE + Vector3(0, -0.3, 0.1), NOOSE + Vector3(0.1, -1.0, 0.25)], [0.07], 4, CRIMSON, CRIMSON)
	var loop := []
	var lc := NOOSE + Vector3(0.1, -1.9, 0.3)
	for k in 21:
		var a := TAU * float(k) / 20.0
		loop.append(lc + Vector3(sin(a) * 0.85, cos(a) * 0.9, 0.0))
	b.tube(loop, [0.08], 5, CRIMSON, HOT)
	b.emit = 0.0
	return b.commit()


static func _build_club() -> ArrayMesh:
	var b := GodRangedKit.Build.new()
	b.tube([Vector3(0, -0.9, 0), Vector3(0, 3.0, 0)], [0.17, 0.28], 6, OBS_HI, OBS)
	for y in [-0.6, 0.9, 2.4]:
		_ring(b, Vector3(0, y, 0), 0.24 + 0.02 * y, 0.24 + 0.02 * y, 0.07, GILT, 12)
	var head := Vector3(0, 3.55, 0)
	b.ball(head, Vector3(0.75, 0.95, 0.75), OBS_HI, OBS, 12, 6)
	_ring(b, head + Vector3(0, -0.55, 0), 0.62, 0.62, 0.09, GILT, 14)
	b.emit = 1.0
	for k in 10:
		var a := TAU * float(k) / 10.0
		var up := 0.35 * (1.0 if k % 2 == 0 else -1.0)
		var base := head + Vector3(sin(a) * 0.6, up, cos(a) * 0.6)
		b.cone(base, base + Vector3(sin(a) * 0.6, up * 0.8, cos(a) * 0.6), 0.16, 4, CRIMSON, HOT)
	b.cone(head + Vector3(0, 0.8, 0), head + Vector3(0, 1.6, 0), 0.2, 5, CRIMSON, HOT)
	b.emit = 0.0
	return b.commit()


static func _build_chain() -> ArrayMesh:
	var b := GodRangedKit.Build.new()
	var n := 12
	for i in n:
		var c := Vector3(0, 0.25 + 0.5 * float(i), 0)
		var across := Vector3(1, 0, 0) if i % 2 == 0 else Vector3(0, 0, 1)
		var path := []
		for k in 13:
			var a := TAU * float(k) / 12.0
			path.append(c + across * sin(a) * 0.17 + Vector3.UP * cos(a) * 0.3)
		b.emit = 0.55 if i % 2 == 0 else 0.0
		b.tube(path, [0.065], 4, CRIMSON if i % 2 == 0 else OBS_HI, CRIMSON.darkened(0.2) if i % 2 == 0 else OBS_HI)
	b.emit = 1.0
	b.cone(Vector3(0, 6.0, 0), Vector3(0, 6.7, 0), 0.22, 4, CRIMSON, HOT)
	return b.commit()


static func _build_seal() -> ArrayMesh:
	var b := GodRangedKit.Build.new()
	var n := 32
	for k in n:
		var a0 := TAU * float(k) / float(n)
		var a1 := TAU * float(k + 1) / float(n)
		b.tri(Vector3.ZERO, Vector3(sin(a0), 0, cos(a0)), Vector3(sin(a1), 0, cos(a1)), OBS, OBS_HI, OBS_HI)
	_ring(b, Vector3(0, 0.03, 0), 1.0, 1.0, 0.045, GILT, 32)
	b.emit = 1.0
	_ring(b, Vector3(0, 0.04, 0), 0.82, 0.82, 0.025, CRIMSON, 32)
	_ring(b, Vector3(0, 0.04, 0), 0.42, 0.42, 0.03, CRIMSON, 24)
	for k in 8:
		var a := TAU * float(k) / 8.0
		b.tube([Vector3(sin(a), 0, cos(a)) * 0.42 + Vector3.UP * 0.04, Vector3(sin(a), 0, cos(a)) * 0.82 + Vector3.UP * 0.04], [0.022], 4, CRIMSON, HOT)
		var tip := Vector3(sin(a + 0.2), 0, cos(a + 0.2)) * 0.62 + Vector3.UP * 0.04
		b.ball(tip, Vector3(0.05, 0.02, 0.05), HOT, CRIMSON, 6, 3)
	b.ball(Vector3(0, 0.05, 0), Vector3(0.2, 0.04, 0.12), HOT, CRIMSON, 10, 4)
	return b.commit()


func _solid() -> Dictionary:
	return {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("ff3048"), "shadow": Color("120a14"), "rim": 1.0}


static func _aim(a: Vector3, b: Vector3) -> Vector3:
	var y := (b - a).normalized()
	var ref := Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT
	var x := y.cross(ref).normalized()
	var z := x.cross(y).normalized()
	return Basis(x, y, z).get_euler()


func _chain(a: Vector3, b: Vector3, start: float, seconds: float, label: String) -> void:
	var length := (b - a).length()
	if length < 0.3:
		return
	var r := root(a, seconds + start + 0.1, label)
	if not r:
		return
	var thick := clampf(length / 6.0, 1.0, 1.6) * 1.5
	r.add(_mesh("chain"), K.SOLID, _solid(), Vector3.ZERO, Vector3(thick, length / 6.0, thick), _aim(a, b), start, seconds,
		{"grow": 0.12, "from": 0.04, "fin": 0.02, "fout": 0.25})


func god_art(g: GodRangedKit, life: float) -> void:
	g.global_position += cam_dir * FRONT
	var fit := _fit()
	var rise := {"grow": 0.45, "from": 0.8, "travel": Vector3.UP * 5.2 * fit, "tw": Vector2(0.0, 0.6), "ease": 2, "fin": 0.25, "fout": 0.55}
	var sunk := Vector3.DOWN * 5.2 * fit
	g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 1.2, "gain": 0.95}), Vector3.UP * 0.05, Vector3.ONE * 4.2 * fit, K.FLAT, 0.0, life,
		{"grow": 0.25, "from": 0.2, "fin": 0.1, "fout": 0.5})
	g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 7, "gain": 0.9}), Vector3.UP * 0.07, Vector3.ONE * 4.6 * fit, K.FLAT, 0.0, life, {"fin": 0.1, "fout": 0.5})
	g.add(_mesh("seal"), K.SOLID, _solid(), Vector3.UP * 0.04, Vector3(3.3, 1.0, 3.3) * fit, Vector3.ZERO, 0.0, life,
		{"grow": 0.3, "from": 0.3, "fin": 0.1, "fout": 0.5, "spin": Vector3(0, 0.25, 0)})
	g.add(K.mesh("column"), K.VEIL, SHADE.merged({"mode": 14, "p1": 2.4, "p2": 2.2, "gain": 0.7}), Vector3.ZERO, Vector3(3.0 * fit, 1.8 * fit, 2.4 * fit), Vector3.ZERO, 0.0, life,
		{"fin": 0.15, "fout": 0.5})
	g.add(K.mesh("column"), K.GLOW, MAIN.merged({"mode": 14, "p1": 3.0, "p2": 2.6, "gain": 0.95}), Vector3.ZERO, Vector3(2.7 * fit, 2.0 * fit, 2.15 * fit), Vector3.ZERO, 0.05, life - 0.05,
		{"fin": 0.15, "fout": 0.5})
	g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 0.9, "gain": 0.75}), Vector3(0, 4.6 * fit, -1.7 * fit), Vector3(6.8, 6.4, 1.0) * fit, Vector3.ZERO, 0.1, life - 0.1,
		{"grow": 0.4, "from": 0.3, "fin": 0.2, "fout": 0.5, "priority": -2})
	g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 2, "p1": 14.0, "p2": 0.45, "gain": 0.9}), Vector3(0, 5.6 * fit, -1.0 * fit), Vector3.ONE * 4.2 * fit, Vector3.ZERO, 0.35, life - 0.35,
		{"grow": 0.35, "from": 0.2, "fin": 0.2, "fout": 0.5, "priority": -1, "spin": Vector3(0, 0, 0.5)})
	g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 12.0, "p2": 0.5, "gain": 0.8}), Vector3(0, 5.6 * fit, -0.95 * fit), Vector3.ONE * 3.0 * fit, Vector3.ZERO, 0.35, life - 0.35,
		{"fin": 0.2, "fout": 0.5, "priority": -1, "spin": Vector3(0, 0, -0.6)})
	g.add(_mesh("yama"), K.SOLID, _solid(), sunk, Vector3.ONE * fit, Vector3.ZERO, 0.0, life, rise)
	var swing := [0.0, -0.15, 0.6, -0.35, 1.85, -0.55, 2.1, 1.35, 2.6, 1.2]
	g.add(_mesh("club"), K.SOLID, _solid(), sunk + GRIP * fit, Vector3.ONE * fit, Vector3.ZERO, 0.0, life,
		rise.merged({"rot_curve": swing, "rot_axis": Vector3(1, 0, 0)}))
	for side in [-1.0, 1.0]:
		g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 0, "billboard": true, "p1": 2.2, "gain": 1.3}), Vector3(side * 0.28, 5.27, 0.95) * fit, Vector3.ONE * 0.7 * fit, Vector3.ZERO, 0.55, life - 0.55,
			{"fin": 0.15, "fout": 0.45})
	for k in (4 if K.lean() else 8):
		var a := TAU * float(k) / (4.0 if K.lean() else 8.0)
		g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 9, "billboard": true, "gain": 1.2}), Vector3(sin(a) * 2.4, 0.4, cos(a) * 1.8) * fit, Vector3.ONE * 0.35 * fit, Vector3.ZERO,
			0.2 + 0.25 * K.rand(float(k)), 1.4, {"travel": Vector3.UP * (3.0 + 2.0 * K.rand(float(k) + 2.0)) * fit, "fin": 0.1, "fout": 0.4})


func _fit() -> float:
	return GodSkillArt.fit(_field, god_spot() + cam_dir * FRONT, TALL + 1.0, 0.6) if is_instance_valid(_field) else 1.0


func _noose_world() -> Vector3:
	var fit := _fit()
	var yaw := atan2(cam_dir.x, cam_dir.z)
	return god_spot() + cam_dir * FRONT + Basis(Vector3.UP, yaw) * ((NOOSE + Vector3(0.1, -1.9, 0.3)) * fit)


func wave_art(index: int, live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var q := quarters()
	var noose := _noose_world()
	for i in live.size():
		if K.lean() and i >= 5:
			break
		var foe := live[i]
		var hit := foe.global_position + Vector3.UP * height(foe)
		var delay := 0.03 * float(i % 4)
		match index:
			0:
				for side in [-1.0, 1.0]:
					var from: Vector3 = foot(foe) + Vector3.UP.cross(cam_dir).normalized() * float(side) * (1.2 + Kit.body(foe))
					_chain(from, hit + Vector3.UP * 1.6, delay, 0.75, "YamaChainUp")
			1:
				_chain(noose, hit, delay, 0.7, "YamaChainNoose")
			_:
				var near := q[0]
				for p in q:
					if p.distance_squared_to(foe.global_position) < near.distance_squared_to(foe.global_position):
						near = p
				_chain(near + Vector3.UP * 4.0, hit, delay, 0.7, "YamaChainQuarter")
		var f := root(foot(foe), 0.9, "YamaBite%d" % index)
		if not f:
			continue
		f.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 7, "gain": 0.85}), Vector3.UP * 0.06, Vector3.ONE * (1.4 + Kit.body(foe)), K.FLAT, delay, 0.85, {"fin": 0.02, "fout": 0.4})
		f.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 8, "billboard": true, "gain": 0.75}), Vector3.UP * height(foe) * 0.5, Vector3.ONE * (1.2 + Kit.body(foe)), Vector3.ZERO, delay + 0.1, 0.6,
			{"travel": Vector3.UP * 0.9, "fin": 0.03, "fout": 0.35})


func finale_art(live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var g := root(mid, 2.2, "YamaJudgment")
	if g:
		var drop := 11.0 * GodSkillArt.fit(_field, mid, 11.0, 0.6)
		g.add(_mesh("seal"), K.SOLID, _solid(), Vector3.UP * (0.2 + drop), Vector3(reach * 0.5, 1.0, reach * 0.5), Vector3(0, 0.3, 0), 0.0, 1.4,
			{"travel": Vector3.DOWN * drop, "tw": Vector2(0.0, 0.16), "ease": 1, "fin": 0.02, "fout": 0.5, "spin": Vector3(0, -0.6, 0)})
		g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 17, "p1": 10.0, "p2": 0.0, "gain": 0.7}), Vector3.UP * 0.14, Vector3.ONE * reach * 0.98, K.FLAT, 0.12, 1.6,
			{"spin": Vector3(0, 0.5, 0), "fin": 0.04, "fout": 0.6})
		g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 1.0, "gain": 0.85}), Vector3.UP * 0.06, Vector3.ONE * reach * 1.0, K.FLAT, 0.1, 1.8,
			{"grow": 0.25, "from": 0.3, "fin": 0.03, "fout": 0.8})
		g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 1, "p1": 1.2, "gain": 0.7}), Vector3.UP * 0.2, Vector3.ONE * reach * 1.15, K.FLAT, 0.14, 0.9, {"fin": 0.01, "fout": 0.3})
		g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 1, "p1": 1.0, "p2": 0.4, "gain": 0.35}), Vector3.UP * 0.25, Vector3.ONE * reach * 1.1, K.FLAT, 0.18, 0.9, {"fin": 0.01, "fout": 0.3})
		var n := 4 if K.lean() else 8
		for k in n:
			var a := TAU * float(k) / float(n)
			var at := Vector3(sin(a), 0, cos(a)) * reach * 0.86
			g.add(K.mesh("column"), K.GLOW, MAIN.merged({"mode": 14, "p1": 3.0, "p2": 1.5, "gain": 0.4}), at, Vector3(0.8, 2.8, 0.8), Vector3.ZERO, 0.18 + 0.02 * float(k), 1.0,
				{"grow": 0.15, "from": 0.2, "fin": 0.03, "fout": 0.4})
	for i in live.size():
		if K.lean() and i >= 6:
			break
		var foe := live[i]
		var f := root(foot(foe), 1.5, "YamaHellfire")
		if not f:
			continue
		var w := 1.0 + Kit.body(foe) * 0.6
		f.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "billboard": true, "p1": 1.3, "gain": 0.65}), Vector3.UP * 1.2, Vector3.ONE * (2.0 + Kit.body(foe)), Vector3.ZERO, 0.15, 0.9,
			{"grow": 0.25, "from": 0.4, "travel": Vector3.UP * 1.0, "fin": 0.03, "fout": 0.5})
		f.add(K.mesh("column"), K.GLOW, MAIN.merged({"mode": 14, "p1": 3.6, "p2": 2.2, "gain": 0.55}), Vector3.ZERO, Vector3(w * 0.8, 4.2, w * 0.8), Vector3.ZERO, 0.17, 1.0,
			{"grow": 0.12, "from": 0.2, "fin": 0.03, "fout": 0.45})
		f.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 0.85}), Vector3.UP * height(foe), Vector3.ONE * (2.2 + Kit.body(foe)), Vector3.ZERO, 0.15, 0.4,
			{"fin": 0.01, "fout": 0.25})
