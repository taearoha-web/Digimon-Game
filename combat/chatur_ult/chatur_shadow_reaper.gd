extends "res://combat/chatur_ult/_chatur_ult.gd"

const TALL := 9.6
const ROBE := Color("2e1436")
const ROBE_DEEP := Color("10060e")
const BONE := Color("eadff0")
const IRON := Color("3c3548")
const STEEL := Color("6c5a7a")
const EDGE := Color("ff7ad8")
const HOT := Color("ffd8f4")

const GRIP := Vector3(2.15, 4.75, 1.1)
const LIFT := 0.9

const FRONT := 2.2

static var _meshes := {}


static func warm() -> void:
	for kind in ["reaper", "scythe", "slash"]:
		_mesh(kind)


static func _mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"reaper":
				_meshes[kind] = _build_reaper()
			"scythe":
				_meshes[kind] = _build_scythe()
			"slash":
				_meshes[kind] = _build_slash()
	return _meshes[kind]


static func _build_reaper() -> ArrayMesh:
	var b := GodRangedKit.Build.new()
	b.xf = Transform3D(Basis.IDENTITY, Vector3(0, LIFT, 0))
	var prof := [[0.0, 2.4, 1.8], [0.9, 2.05, 1.55], [2.2, 1.7, 1.28], [3.6, 1.48, 1.12], [4.9, 1.6, 1.08], [5.8, 1.75, 1.02], [6.35, 0.95, 0.72]]
	var rings := []
	for i in prof.size():
		var y := float(prof[i][0])
		rings.append([Vector3(0, y, 0.12 * y / 6.35), Vector3(float(prof[i][1]), 0, 0), Vector3(0, 0, float(prof[i][2])), ROBE_DEEP.lerp(ROBE, y / 6.35), 0.0, 1.0])
	b.loft(rings, 16)
	for k in 16:
		var a := TAU * float(k) / 16.0
		var at := Vector3(sin(a) * 2.3, 0.25, cos(a) * 1.72)
		var tip := Vector3(at.x * 1.12, -0.75 - 0.5 * GodRangedKit.rand(float(k) + 0.4), at.z * 1.12)
		b.cone(at, tip, 0.42, 4, ROBE_DEEP, ROBE_DEEP)
	b.emit = 1.0
	var hem := []
	for k in 25:
		var a := TAU * float(k) / 24.0
		hem.append(Vector3(sin(a) * 2.28, 0.32, cos(a) * 1.7))
	b.tube(hem, [0.07], 4, EDGE, EDGE)
	b.tube([Vector3(0, 0.4, 1.72), Vector3(0, 2.4, 1.32), Vector3(0, 4.4, 1.2), Vector3(0, 5.9, 1.1)], [0.06], 4, EDGE, HOT)
	b.emit = 0.0
	for side in [-1.0, 1.0]:
		var sh := Vector3(side * 1.55, 5.95, 0.05)
		b.ball(sh, Vector3(0.7, 0.48, 0.65), IRON.lightened(0.15), IRON, 10, 5)
		for j in 3:
			var base := sh + Vector3(side * (0.15 + 0.22 * j), 0.3, -0.15 + 0.2 * j)
			b.cone(base, base + Vector3(side * (0.45 + 0.1 * j), 0.95 - 0.15 * j, -0.1), 0.17, 5, BONE.darkened(0.2), BONE)
	b.ball(Vector3(0, 7.05, 0.12), Vector3(1.08, 1.18, 1.08), ROBE, ROBE_DEEP, 14, 7)
	b.tube([Vector3(0, 7.7, -0.35), Vector3(0, 8.3, -0.95), Vector3(0, 8.35, -1.6)], [0.62, 0.38, 0.05], 6, ROBE, ROBE_DEEP)
	b.ball(Vector3(0, 6.95, 0.8), Vector3(0.66, 0.78, 0.36), Color("050206"), Color("050206"), 12, 6)
	b.emit = 0.85
	var rim := []
	for k in 19:
		var a := TAU * float(k) / 18.0
		rim.append(Vector3(sin(a) * 0.7, 6.95 + cos(a) * 0.84, 0.98 - 0.08 * cos(a)))
	b.tube(rim, [0.07], 4, EDGE, EDGE)
	b.emit = 1.0
	for side in [-1.0, 1.0]:
		b.ball(Vector3(side * 0.23, 7.08, 1.08), Vector3(0.14, 0.11, 0.08), HOT, EDGE, 8, 4)
	b.emit = 0.0
	b.ball(Vector3(0, 6.6, 0.98), Vector3(0.32, 0.17, 0.16), BONE, BONE.darkened(0.3), 8, 4)
	b.tube([Vector3(1.5, 5.75, 0.15), Vector3(2.35, 4.95, 0.55), GRIP + Vector3(0, 0, -0.1)], [0.58, 0.52, 0.42], 8, ROBE, ROBE_DEEP)
	b.ball(GRIP, Vector3(0.32, 0.32, 0.32), BONE, BONE.darkened(0.25), 8, 4)
	var left := Vector3(-2.7, 5.9, 1.65)
	b.tube([Vector3(-1.5, 5.75, 0.15), Vector3(-2.45, 5.25, 0.85), left], [0.58, 0.5, 0.4], 8, ROBE, ROBE_DEEP)
	b.ball(left, Vector3(0.3, 0.3, 0.3), BONE, BONE.darkened(0.25), 8, 4)
	for j in 4:
		var f := left + Vector3(-0.1 + 0.08 * j, 0.15, 0.1)
		b.cone(f, f + Vector3(-0.25 + 0.17 * j, 0.55, 0.3), 0.07, 4, BONE, BONE.darkened(0.1))
	return b.commit()


static func _build_scythe() -> ArrayMesh:
	var b := GodRangedKit.Build.new()
	b.tube([Vector3(0, -3.6, 0), Vector3(0.05, 1.5, 0), Vector3(-0.05, 6.2, 0)], [0.13, 0.14, 0.12], 6, IRON, IRON.lightened(0.1))
	b.emit = 1.0
	for y in [-3.2, -1.0, 1.9, 4.3]:
		b.tube([Vector3(0, y, 0), Vector3(0, y + 0.22, 0)], [0.18], 6, EDGE, EDGE)
	b.emit = 0.0
	var head := Vector3(-0.05, 6.2, 0)
	b.ball(head + Vector3(0, 0.1, 0.05), Vector3(0.42, 0.4, 0.38), BONE, BONE.darkened(0.3), 10, 5)
	b.emit = 1.0
	for side in [-1.0, 1.0]:
		b.ball(head + Vector3(side * 0.14, 0.15, 0.37), Vector3(0.08, 0.07, 0.05), HOT, EDGE, 6, 3)
	b.emit = 0.0
	b.cone(head + Vector3(0, 0.35, 0), head + Vector3(0.15, 1.3, 0), 0.12, 5, BONE, BONE.darkened(0.2))
	var n := 16
	var spine := []
	var edge := []
	for i in n + 1:
		var t := float(i) / float(n)
		var a := t * 1.75
		var p := head + Vector3(-sin(a) * 4.6, 0.35 - (1.0 - cos(a)) * 1.9 + sin(t * PI) * 0.5, 0.0)
		var w := 1.05 * pow(1.0 - t, 0.65) + 0.04
		var inward := Vector3(sin(a) * 0.35, -1.0, 0).normalized()
		spine.append(p)
		edge.append(p + inward * w)
	for i in n:
		var p0: Vector3 = spine[i]
		var p1: Vector3 = spine[i + 1]
		var e0: Vector3 = edge[i]
		var e1: Vector3 = edge[i + 1]
		var m0 := p0.lerp(e0, 0.72)
		var m1 := p1.lerp(e1, 0.72)
		b.emit = 0.0
		b.quad(p0, p1, m1, m0, STEEL.lightened(0.1), STEEL)
		b.quad(p0 + Vector3(0, 0, 0.06), p1 + Vector3(0, 0, 0.06), p1 + Vector3(0, 0, -0.06), p0 + Vector3(0, 0, -0.06), IRON, IRON)
		b.emit = 1.0
		b.quad(m0, m1, e1, e0, EDGE, HOT)
	return b.commit()


static func _build_slash() -> ArrayMesh:
	var b := GodRangedKit.Build.new()
	b.emit = 1.0
	var n := 18
	for i in n:
		var t0 := float(i) / float(n)
		var t1 := float(i + 1) / float(n)
		var a0 := lerpf(-1.35, 1.35, t0)
		var a1 := lerpf(-1.35, 1.35, t1)
		var w0 := 0.26 * sin(PI * t0) + 0.01
		var w1 := 0.26 * sin(PI * t1) + 0.01
		var o0 := Vector3(sin(a0), cos(a0) - 1.0, 0)
		var o1 := Vector3(sin(a1), cos(a1) - 1.0, 0)
		var i0 := Vector3(sin(a0), cos(a0), 0) * (1.0 - w0) - Vector3(0, 1, 0)
		var i1 := Vector3(sin(a1), cos(a1), 0) * (1.0 - w1) - Vector3(0, 1, 0)
		var m0 := o0.lerp(i0, 0.4)
		var m1 := o1.lerp(i1, 0.4)
		b.alpha = lerpf(0.35, 0.99, t0)
		var a_next := lerpf(0.35, 0.99, t1)
		b.v(o0, Vector3.BACK, HOT, 1.0, b.alpha); b.v(o1, Vector3.BACK, HOT, 1.0, a_next); b.v(m1, Vector3.BACK, HOT, 1.0, a_next)
		b.v(o0, Vector3.BACK, HOT, 1.0, b.alpha); b.v(m1, Vector3.BACK, HOT, 1.0, a_next); b.v(m0, Vector3.BACK, HOT, 1.0, b.alpha)
		b.v(m0, Vector3.BACK, HOT, 1.0, b.alpha); b.v(m1, Vector3.BACK, HOT, 1.0, a_next); b.v(i1, Vector3.BACK, EDGE, 1.0, a_next)
		b.v(m0, Vector3.BACK, HOT, 1.0, b.alpha); b.v(i1, Vector3.BACK, EDGE, 1.0, a_next); b.v(i0, Vector3.BACK, EDGE, 1.0, b.alpha)
	return b.commit()


func _solid() -> Dictionary:
	return {"tint": Color.WHITE, "ember": Color.WHITE, "glow": c_main, "shadow": Color("140a1a"), "rim": 0.9}


func _slash_look() -> Dictionary:
	return {"tint": Color.WHITE, "ember": Color.WHITE, "glow": c_core, "shadow": c_shade, "rim": 0.3}


func god_art(g: GodRangedKit, life: float) -> void:
	var front := Vector3(0, 0, FRONT)
	var fit := GodSkillArt.fit(_field, god_spot() + cam_dir * FRONT, TALL + 1.0, 0.6) if is_instance_valid(_field) else 1.0
	var rise := {"grow": 0.4, "from": 0.75, "travel": Vector3.UP * 3.2 * fit, "tw": Vector2(0.0, 0.55), "ease": 2, "fin": 0.3, "fout": 0.55, "bob": 0.12}
	var sunk := Vector3.DOWN * 3.2 * fit + front
	g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 1.3, "gain": 0.85}), front + Vector3.UP * 0.06, Vector3.ONE * 3.6 * fit, K.FLAT, 0.0, life,
		{"grow": 0.3, "from": 0.2, "fin": 0.1, "fout": 0.5})
	g.add(K.mesh("column"), K.VEIL, SHADE.merged({"mode": 14, "p1": 2.2, "p2": 2.0, "gain": 0.9}), front, Vector3(2.9 * fit, 2.6 * fit, 2.4 * fit), Vector3.ZERO, 0.0, life,
		{"fin": 0.15, "fout": 0.5})
	g.add(K.mesh("column"), K.GLOW, MAIN.merged({"mode": 14, "p1": 2.6, "p2": 2.4, "gain": 0.75}), front, Vector3(2.6 * fit, 1.6 * fit, 2.1 * fit), Vector3.ZERO, 0.05, life - 0.05,
		{"fin": 0.15, "fout": 0.5})
	g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 0.9, "gain": 0.7}), front + Vector3(0, 5.6 * fit, -1.6 * fit), Vector3(5.8, 6.6, 1.0) * fit, Vector3.ZERO, 0.1, life - 0.1,
		{"grow": 0.4, "from": 0.3, "fin": 0.2, "fout": 0.5, "priority": -2})
	g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 2, "p1": 11.0, "p2": 0.38, "gain": 0.8}), front + Vector3(0, 7.9 * fit, -0.9 * fit), Vector3.ONE * 3.6 * fit, Vector3.ZERO, 0.3, life - 0.3,
		{"grow": 0.35, "from": 0.2, "fin": 0.2, "fout": 0.5, "priority": -1, "spin": Vector3(0, 0, -0.4)})
	g.add(_mesh("reaper"), K.SOLID, _solid(), sunk, Vector3.ONE * fit, Vector3.ZERO, 0.0, life, rise)
	var swing := [0.0, 0.0, 0.5, 0.32, 1.85, 0.5, 2.12, -1.75, 2.6, -1.95]
	g.add(_mesh("scythe"), K.SOLID, _solid(), sunk + (GRIP + Vector3(0, LIFT, 0)) * fit, Vector3.ONE * fit, Vector3.ZERO, 0.0, life,
		rise.merged({"rot_curve": swing, "rot_axis": Vector3(0, 0, 1)}))
	for side in [-1.0, 1.0]:
		g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 0, "billboard": true, "p1": 2.2, "gain": 1.4}), front + (Vector3(side * 0.23, 7.1 + LIFT, 1.25) * fit), Vector3.ONE * 0.95 * fit, Vector3.ZERO, 0.5, life - 0.5,
			{"fin": 0.15, "fout": 0.45})
	for k in (2 if K.lean() else 4):
		var x := (-1.8 + 1.2 * float(k)) * fit
		g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "billboard": true, "p1": 1.5, "gain": 0.55}), front + Vector3(x, (1.0 + 0.6 * K.rand(float(k))) * fit, 1.0 * fit), Vector3.ONE * 1.5 * fit, Vector3.ZERO,
			0.3 + 0.22 * float(k), 1.0, {"travel": Vector3.UP * 2.0 * fit, "fin": 0.1, "fout": 0.5})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var d := root(mid, 0.8, "ReaperSweep%d" % index)
	if d:
		var yaw: float = atan2(cam_dir.x, cam_dir.z) + float([0.6, 2.7, -1.6][index])
		var turn: float = [-7.0, 7.0, -8.0][index]
		d.add(_mesh("slash"), K.SOLID, _slash_look(), Vector3.UP * 0.25, Vector3.ONE * reach * 0.6, Vector3(-PI / 2, yaw, 0.0), 0.0, 0.36,
			{"spin": Vector3(0, turn, 0), "fin": 0.03, "fout": 0.2})
		d.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 7, "gain": 0.7}), Vector3.UP * 0.05, Vector3.ONE * reach * 0.45, Vector3(-PI / 2, yaw, 0.0), 0.05, 0.75,
			{"fin": 0.05, "fout": 0.4})
	var roll: float = [0.75, -0.8, 1.57][index]
	for i in live.size():
		if K.lean() and i >= 5:
			break
		var foe := live[i]
		var f := facing_root(foot(foe), 0.8, "ReaperCut%d" % index)
		if not f:
			continue
		var h := height(foe)
		var s := 2.3 + Kit.body(foe)
		f.add(_mesh("slash"), K.SOLID, _slash_look(), Vector3.UP * h, Vector3.ONE * s, Vector3(0, 0, roll + 0.25 * K.rand(float(i))), 0.02 * float(i % 4), 0.5,
			{"spin": Vector3(0, 0, -3.0 if index != 1 else 3.0), "fin": 0.02, "fout": 0.3})
		f.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "billboard": true, "p1": 1.2, "gain": 0.75}), Vector3.UP * h, Vector3.ONE * (1.6 + Kit.body(foe)), Vector3.ZERO, 0.05, 0.6,
			{"grow": 0.2, "from": 0.4, "fin": 0.03, "fout": 0.35})
		f.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 1, "p1": 0.7, "gain": 1.0}), Vector3.UP * 0.12, Vector3.ONE * (1.4 + Kit.body(foe)), K.FLAT, 0.04, 0.45,
			{"fin": 0.01, "fout": 0.2})


func finale_art(live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var g := root(mid, 1.8, "ReaperHarvest")
	if g:
		var yaw := atan2(cam_dir.x, cam_dir.z)
		g.add(_mesh("slash"), K.SOLID, _slash_look(), Vector3.UP * 0.3, Vector3.ONE * reach * 1.0, Vector3(-PI / 2, yaw + 2.4, 0.0), 0.0, 0.5,
			{"spin": Vector3(0, -11.0, 0), "fin": 0.02, "fout": 0.2})
		g.add(_mesh("slash"), K.SOLID, _slash_look(), Vector3.UP * 0.35, Vector3.ONE * reach * 0.62, Vector3(-PI / 2, yaw - 0.8, 0.0), 0.06, 0.45,
			{"spin": Vector3(0, 12.0, 0), "fin": 0.02, "fout": 0.2})
		g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 1.1, "gain": 0.8}), Vector3.UP * 0.07, Vector3.ONE * reach * 0.95, K.FLAT, 0.0, 1.5,
			{"grow": 0.2, "from": 0.4, "fin": 0.02, "fout": 0.8})
		g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 1, "p1": 1.1, "p2": 0.5, "gain": 0.35}), Vector3.UP * 0.3, Vector3.ONE * reach * 1.15, K.FLAT, 0.08, 0.8,
			{"fin": 0.01, "fout": 0.3})
		var n := 6 if K.lean() else 10
		for k in n:
			var a := TAU * float(k) / float(n) + 0.2
			var at := Vector3(sin(a), 0.0, cos(a)) * reach * 0.78
			g.add(_mesh("slash"), K.SOLID, _slash_look(), at + Vector3.UP * 2.4, Vector3.ONE * 2.4, Vector3(0, a + PI / 2, PI), 0.03 * float(k), 0.75,
				{"grow": 0.12, "from": 0.05, "fin": 0.02, "fout": 0.3})
	for i in live.size():
		if K.lean() and i >= 6:
			break
		var foe := live[i]
		var f := facing_root(foot(foe), 1.2, "ReaperX")
		if not f:
			continue
		var h := height(foe)
		var s := 2.4 + Kit.body(foe)
		f.add(_mesh("slash"), K.SOLID, _slash_look(), Vector3.UP * h, Vector3.ONE * s, Vector3(0, 0, 0.8), 0.0, 0.36, {"spin": Vector3(0, 0, -5.0), "fin": 0.02, "fout": 0.18})
		f.add(_mesh("slash"), K.SOLID, _slash_look(), Vector3.UP * h, Vector3.ONE * s, Vector3(0, 0, -0.8 + PI), 0.08, 0.36, {"spin": Vector3(0, 0, 5.0), "fin": 0.02, "fout": 0.18})
		f.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "billboard": true, "p1": 1.3, "gain": 0.7}), Vector3.UP * h * 0.7, Vector3.ONE * (2.0 + Kit.body(foe)), Vector3.ZERO, 0.1, 0.8,
			{"grow": 0.25, "from": 0.4, "fin": 0.03, "fout": 0.45})
		f.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 0.85}), Vector3.UP * h, Vector3.ONE * (2.4 + Kit.body(foe)), Vector3.ZERO, 0.08, 0.4,
			{"fin": 0.01, "fout": 0.25})
