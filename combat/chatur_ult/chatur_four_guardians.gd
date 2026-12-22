extends "res://combat/chatur_ult/_chatur_ult.gd"

const K2 := preload("res://combat/god_art/_kit_ranged.gd")
const SILVER := Color("eef3fb")
const STEEL := Color("8fa4c8")
const NAVY := Color("26345e")
const TRIM := Color("ffd45a")
const ICE_C := Color("9fd0ff")
const ICE := {"c_core": Color("ffffff"), "c_mid": Color("9fd0ff"), "c_edge": Color("2a5aa8")}
const BODY := {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("bfe2ff"), "shadow": Color("2a3660"), "rim": 0.75}

const KING_TALL := 4.7

static var _king_mesh: Mesh
static var _shield_mesh: Mesh


static func warm() -> void:
	king_mesh()
	shield_mesh()


func god_art(g: GodRangedKit, life: float) -> void:
	var fit := god_fit(11.0)
	if g:
		g.add(shield_mesh(), K2.SOLID, BODY, Vector3(0, 6.0 * fit, -0.6), Vector3.ONE * 2.3 * fit, Vector3.ZERO, 0.2, life - 0.2,
			{"grow": 0.4, "from": 0.2, "bob": 0.15, "fin": 0.15, "fout": 0.5})
		g.add(K2.mesh("quad"), K2.GLOW, ICE.merged({"mode": 2, "p1": 10.0, "p2": 0.35, "gain": 0.7}), Vector3(0, 6.0 * fit, -0.9), Vector3.ONE * 5.0 * fit, Vector3.ZERO, 0.25, life - 0.3,
			{"grow": 0.4, "from": 0.3, "fin": 0.15, "fout": 0.5, "priority": -1})
	var q := quarters()
	for k in q.size():
		var near := k >= 2
		var at := mid + (q[k] - mid) * 0.86
		var s := (0.62 if near else 1.15) * GodSkillArt.fit(_field, at, KING_TALL * 1.15, 0.6)
		var r := facing_root(at, life + 0.2, "King%d" % k)
		if not r:
			continue
		var start := 0.1 + 0.08 * float(k)
		var rise := {"grow": 0.32, "from": 0.35, "travel": Vector3.UP * 1.2 * s, "tw": Vector2(0.0, 0.35), "ease": 2, "fin": 0.08, "fout": 0.5}
		r.add(king_mesh(), K2.SOLID, BODY, Vector3.DOWN * 1.2 * s, Vector3.ONE * s, Vector3.ZERO, start, life - start, rise)
		r.add(shield_mesh(), K2.SOLID, BODY, Vector3(-0.95, 1.95, 0.75) * s + Vector3.DOWN * 1.2 * s, Vector3.ONE * 0.95 * s, Vector3(0, 0.25, 0.05), start, life - start, rise)
		r.add(K2.mesh("quad"), K2.GLOW, ICE.merged({"mode": 1, "p1": 0.8, "gain": 1.0}), Vector3.UP * 0.1, Vector3.ONE * 2.6 * s, K2.FLAT, start, 0.6, {"fin": 0.01, "fout": 0.25})
		r.add(K2.mesh("quad"), K2.GLOW, ICE.merged({"mode": 0, "p1": 1.5, "gain": 0.45}), Vector3(0, 2.4 * s, -0.3), Vector3.ONE * 2.6 * s, Vector3.ZERO, start + 0.2, life - start - 0.3,
			{"fin": 0.2, "fout": 0.5, "priority": -1})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var lean := K2.lean()
	for i in live.size():
		if lean and i >= 6:
			break
		var foe := live[i]
		var f := facing_root(foot(foe), 1.1, "Shield%d" % index)
		if not f:
			continue
		var s := 0.9 + 0.35 * Kit.body(foe)
		var tilt := 0.0 if index != 1 else (0.22 if i % 2 == 0 else -0.22)
		var drop := 0.05 * float(i % 3)
		f.add(shield_mesh(), K2.SOLID, BODY, Vector3(0, 1.0 * s + 9.0, -0.6), Vector3.ONE * s, Vector3(0, 0, tilt), drop, 0.55,
			{"travel": Vector3.DOWN * 9.0, "tw": Vector2(0.0, 0.15), "ease": 1, "fin": 0.02, "fout": 0.25})
		f.add(K2.mesh("quad"), K2.GLOW, ICE.merged({"mode": 1, "p1": 0.9, "gain": 1.1}), Vector3(0, 0.12, -0.3), Vector3.ONE * (2.4 + s), K2.FLAT, drop + 0.15, 0.5, {"fin": 0.01, "fout": 0.2})
		f.add(K2.mesh("quad"), K2.GLOW, WHITE.merged({"mode": 0, "billboard": true, "p1": 1.3, "gain": 1.0}), Vector3(0, 0.8, -0.3), Vector3.ONE * 2.0, Vector3.ZERO, drop + 0.15, 0.25, {"fin": 0.01, "fout": 0.15})
		if not lean:
			f.add(K2.mesh("quad"), K2.VEIL, SHADE.merged({"mode": 7, "gain": 0.7}), Vector3(0, 0.05, -0.4), Vector3.ONE * (1.5 + s * 0.5), K2.FLAT, drop + 0.15, 0.9, {"fin": 0.02, "fout": 0.4})
		if index == 1:
			var h := height(foe)
			f.add(K2.mesh("sphere"), K2.GLOW, ICE.merged({"mode": 15, "p1": 1.6, "gain": 0.9}), Vector3.UP * h * 0.8, Vector3.ONE * (1.2 + Kit.body(foe)), Vector3.ZERO, 0.12, 0.85,
				{"grow": 0.18, "from": 0.3, "fin": 0.04, "fout": 0.3})
	if index == 2:
		var g := root(mid, 1.0, "Bands")
		if g:
			for at in quarters():
				ground_band(g, (at - mid) * 0.86, Vector3.ZERO, 0.8, ICE.merged({"gain": 1.2}), 0.0, 0.8)
				g.add(K2.mesh("quad"), K2.GLOW, ICE.merged({"mode": 1, "p1": 0.8, "gain": 1.1}), (at - mid) * 0.86 + Vector3.UP * 0.1, Vector3.ONE * 3.0, K2.FLAT, 0.0, 0.5, {"fin": 0.01, "fout": 0.2})


func finale_art(_live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var g := root(mid, 2.6, "Seal")
	if not g:
		return
	var fit := GodSkillArt.fit(_field, mid, 12.0, 0.6)
	for at in quarters():
		var from := (at - mid) * 0.8
		var to := from.normalized() * 2.4
		var dir := -from.normalized()
		var yaw := atan2(dir.x, dir.z)
		g.add(shield_mesh(), K2.SOLID, BODY, from + Vector3.UP * 2.6, Vector3.ONE * 2.6, Vector3(0, yaw, 0), 0.0, 1.6,
			{"travel": to - from, "tw": Vector2(0.0, 0.22), "ease": 1, "fin": 0.04, "fout": 0.45})
		ground_band(g, from, to, 0.8, ICE.merged({"gain": 0.8}), 0.0, 0.5)
	g.add(shield_mesh(), K2.SOLID, BODY, Vector3.UP * (13.0 * fit + 0.5), Vector3(4.2, 4.2, 2.0), Vector3(-PI / 2, atan2(cam_dir.x, cam_dir.z), 0), 0.12, 1.9,
		{"travel": Vector3.DOWN * 13.0 * fit, "tw": Vector2(0.0, 0.24), "ease": 1, "fin": 0.03, "fout": 0.55})
	g.add(K2.mesh("quad"), K2.GLOW, ICE.merged({"mode": 1, "p1": 1.2, "p2": 0.6, "gain": 0.9}), Vector3.UP * 0.2, Vector3.ONE * reach * 1.15, K2.FLAT, 0.36, 0.9, {"fin": 0.01, "fout": 0.3})
	g.add(K2.mesh("sphere"), K2.GLOW, ICE.merged({"mode": 15, "p1": 1.8, "gain": 0.6}), Vector3.ZERO, Vector3(reach * 0.62, reach * 0.42, reach * 0.62), Vector3.ZERO, 0.4, 1.4,
		{"grow": 0.3, "from": 0.4, "fin": 0.05, "fout": 0.5})
	var n := 6 if K2.lean() else 10
	for k in n:
		var a := TAU * float(k) / float(n) + 0.2
		var r := reach * (0.42 + 0.12 * K2.rand(float(k) + 5.0))
		g.add(K2.mesh("ice"), K2.SOLID, BODY.merged({"motion": 2, "hold": 1.0}), Vector3(sin(a) * r, 0.0, cos(a) * r), Vector3.ONE * (1.1 + 0.5 * K2.rand(float(k))),
			Vector3(0, a, 0), 0.38 + 0.02 * float(k), 1.4, {"fin": 0.01, "fout": 0.3})


static func king_mesh() -> Mesh:
	if _king_mesh:
		return _king_mesh
	var b := K2.Build.new()
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	b.loft([
		[Vector3(0, 0.25, -0.35), x * 0.95, z * 0.35, NAVY],
		[Vector3(0, 1.6, -0.3), x * 0.8, z * 0.3, NAVY.lightened(0.1)],
		[Vector3(0, 2.75, -0.15), x * 0.62, z * 0.22, NAVY.lightened(0.15)]], 10)
	for side in [-1.0, 1.0]:
		b.tube([Vector3(0.32 * side, 0.0, 0.05), Vector3(0.3 * side, 0.7, 0.0), Vector3(0.28 * side, 1.35, 0.0)], [0.26, 0.22, 0.24], 8, STEEL, SILVER)
		b.ball(Vector3(0.32 * side, 0.12, 0.12), Vector3(0.24, 0.16, 0.32), SILVER, STEEL, 8, 4)
	b.loft([
		[Vector3(0, 0.95, 0), x * 0.72, z * 0.5, STEEL],
		[Vector3(0, 1.45, 0), x * 0.6, z * 0.42, SILVER],
		[Vector3(0, 1.55, 0), x * 0.6, z * 0.43, TRIM]], 10)
	b.loft([
		[Vector3(0, 1.5, 0), x * 0.55, z * 0.38, TRIM],
		[Vector3(0, 1.62, 0), x * 0.56, z * 0.4, SILVER],
		[Vector3(0, 2.3, 0.02), x * 0.72, z * 0.48, SILVER],
		[Vector3(0, 2.75, 0), x * 0.58, z * 0.4, STEEL],
		[Vector3(0, 2.9, 0), x * 0.3, z * 0.25, STEEL]], 10)
	b.emit = 0.6
	b.ball(Vector3(0, 2.25, 0.47), Vector3(0.2, 0.2, 0.08), Color("fff2b0"), TRIM, 8, 4)
	b.emit = 0.0
	for side in [-1.0, 1.0]:
		b.ball(Vector3(0.78 * side, 2.68, 0), Vector3(0.46, 0.34, 0.44), SILVER, STEEL, 10, 5)
		b.ball(Vector3(0.86 * side, 2.52, 0), Vector3(0.44, 0.16, 0.42), TRIM, TRIM.darkened(0.3), 10, 3)
	b.tube([Vector3(0.82, 2.55, 0), Vector3(1.0, 2.05, 0.15), Vector3(1.02, 1.7, 0.45)], [0.2, 0.18, 0.17], 7, SILVER, STEEL)
	b.tube([Vector3(-0.82, 2.55, 0), Vector3(-0.95, 2.1, 0.3), Vector3(-0.9, 1.95, 0.62)], [0.2, 0.18, 0.17], 7, SILVER, STEEL)
	b.ball(Vector3(1.02, 1.68, 0.45), Vector3(0.18, 0.18, 0.18), STEEL, STEEL, 6, 3)
	b.tube([Vector3(1.02, 0.25, 0.45), Vector3(1.02, 3.9, 0.45)], [0.07, 0.07], 6, TRIM.darkened(0.2), TRIM)
	b.emit = 0.35
	b.ball(Vector3(1.02, 4.05, 0.45), Vector3(0.3, 0.36, 0.3), TRIM, Color("fff2b0"), 8, 4)
	b.cone(Vector3(1.02, 4.3, 0.45), Vector3(1.02, 4.75, 0.45), 0.1, 5, TRIM, Color("fff8d8"))
	b.emit = 0.0
	b.ball(Vector3(0, 3.22, 0.02), Vector3(0.38, 0.4, 0.38), Color("6fa0c8"), Color("4f7aa8"), 10, 6)
	b.ball(Vector3(0, 3.32, -0.02), Vector3(0.42, 0.34, 0.42), SILVER, STEEL, 10, 5)
	b.emit = 1.0
	for side in [-1.0, 1.0]:
		b.ball(Vector3(0.14 * side, 3.22, 0.36), Vector3(0.07, 0.04, 0.03), Color.WHITE, ICE_C, 6, 3)
	b.emit = 0.25
	b.loft([
		[Vector3(0, 3.5, 0), x * 0.42, z * 0.42, TRIM],
		[Vector3(0, 3.62, 0), x * 0.44, z * 0.44, TRIM.darkened(0.15)],
		[Vector3(0, 3.82, 0), x * 0.3, z * 0.3, TRIM],
		[Vector3(0, 4.0, 0), x * 0.24, z * 0.24, TRIM.darkened(0.15)],
		[Vector3(0, 4.25, 0), x * 0.15, z * 0.15, TRIM],
		[Vector3(0, 4.7, 0), x * 0.01, z * 0.01, Color("fff8d8")]], 8)
	for side in [-1.0, 1.0]:
		b.cone(Vector3(0.4 * side, 3.6, 0), Vector3(0.78 * side, 3.95, -0.05), 0.08, 4, TRIM, Color("fff2b0"))
	b.emit = 0.0
	_king_mesh = b.commit()
	return _king_mesh


static func shield_mesh() -> Mesh:
	if _shield_mesh:
		return _shield_mesh
	var b := K2.Build.new()
	var outline: Array[Vector2] = []
	var n := 24
	for i in n:
		var t := float(i) / float(n)
		var a := TAU * t
		var px := sin(a)
		var py := cos(a)
		var w := 0.72 if py > 0.0 else 0.72 * (0.25 + 0.75 * pow(py + 1.0, 0.8))
		var y := py * (0.75 if py > 0.0 else 1.0) + 0.05
		outline.append(Vector2(px * w, y))
	var front := 0.09
	var back := -0.07
	var centre := Vector3(0, 0.05, front + 0.02)
	for i in n:
		var p0 := outline[i]
		var p1 := outline[(i + 1) % n]
		var in0 := Vector3(p0.x * 0.8, 0.05 + (p0.y - 0.05) * 0.8, front + 0.015)
		var in1 := Vector3(p1.x * 0.8, 0.05 + (p1.y - 0.05) * 0.8, front + 0.015)
		b.tri(centre, in1, in0, SILVER, SILVER, SILVER)
		b.quad(in0, in1, Vector3(p1.x, p1.y, front), Vector3(p0.x, p0.y, front), STEEL, STEEL)
		b.tri(Vector3(0, 0.05, back), Vector3(p0.x, p0.y, back), Vector3(p1.x, p1.y, back), NAVY, NAVY, NAVY)
		b.quad(Vector3(p0.x, p0.y, front), Vector3(p1.x, p1.y, front), Vector3(p1.x * 1.04, p1.y * 1.03, back), Vector3(p0.x * 1.04, p0.y * 1.03, back), TRIM, TRIM.darkened(0.3))
	b.emit = 0.55
	var c := Vector3(0, 0.12, front + 0.05)
	var arms := [Vector3(0, 0.62, 0), Vector3(0.46, 0, 0), Vector3(0, -0.72, 0), Vector3(-0.46, 0, 0)]
	for k in 4:
		var tip: Vector3 = c + arms[k]
		var l: Vector3 = c + (arms[(k + 3) % 4] as Vector3).normalized() * 0.13
		var r: Vector3 = c + (arms[(k + 1) % 4] as Vector3).normalized() * 0.13
		b.tri(c + Vector3(0, 0, 0.04), l, tip, Color("fff2b0"), TRIM, TRIM)
		b.tri(c + Vector3(0, 0, 0.04), tip, r, Color("fff2b0"), TRIM, TRIM)
	b.ball(c + Vector3(0, 0, 0.04), Vector3(0.16, 0.16, 0.1), Color("fffbe6"), TRIM, 8, 4)
	b.emit = 0.0
	_shield_mesh = b.commit()
	return _shield_mesh
