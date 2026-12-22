extends "res://combat/chatur_ult/_chatur_ult.gd"

const K2 := preload("res://combat/god_art/_kit_ranged.gd")
const BRONZE := Color("8a5528")
const BRASS := Color("ffb43c")
const GOLDC := Color("ffd45a")
const ROBE := Color("c8662a")
const SKIN := Color("e8b48a")
const HOT := {"c_core": Color("fff6d8"), "c_mid": Color("ffb43c"), "c_edge": Color("8a3a0a")}
const BODY := {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("ffd890"), "shadow": Color("3a2410"), "rim": 0.75}

const SAGE := 1.9
const CHAKRA_AT := Vector3(0, 5.1, 0.15)

const NEAR := 2.5

static var _sage_mesh: Mesh
static var _chakra_mesh: Mesh


static func warm() -> void:
	sage_mesh()
	chakra_mesh()


func sage_scale() -> float:
	if not is_instance_valid(_field):
		return SAGE
	return SAGE * GodSkillArt.fit(_field, god_spot() + cam_dir * NEAR, SAGE * 6.6, 0.4)


func god_art(g: GodRangedKit, life: float) -> void:
	if not g:
		return
	var s := sage_scale()
	var near := Vector3(0, 0, NEAR)
	var rise := {"grow": 0.35, "from": 0.4, "travel": Vector3.UP * 1.4 * s * 0.4, "tw": Vector2(0.0, 0.4), "ease": 2, "fin": 0.1, "fout": 0.5}
	g.add(sage_mesh(), K2.SOLID, BODY, near + Vector3(0, -0.56 * s, 0.4), Vector3.ONE * s, Vector3.ZERO, 0.15, life - 0.15, rise)
	var c := near + CHAKRA_AT * s + Vector3(0, 0, 0.4)
	g.add(K2.mesh("quad"), K2.GLOW, HOT.merged({"mode": 2, "p1": 16.0, "p2": 0.5, "gain": 0.75}), c + Vector3(0, 0, -0.3), Vector3.ONE * 2.6 * s, Vector3.ZERO, 0.3, life - 0.35,
		{"grow": 0.3, "from": 0.2, "fin": 0.15, "fout": 0.5, "priority": -1})
	g.add(chakra_mesh(), K2.SOLID, BODY, c, Vector3.ONE * 1.45 * s, Vector3.ZERO, 0.3, life - 0.35,
		{"grow": 0.35, "from": 0.1, "spin": Vector3(0, 0, -3.2), "fin": 0.1, "fout": 0.5})
	g.add(K2.mesh("quad"), K2.GLOW, CORE.merged({"mode": 1, "p1": 0.7, "gain": 0.9}), c + Vector3(0, 0, 0.1), Vector3.ONE * 2.2 * s, Vector3.ZERO, 0.3, 0.7, {"fin": 0.01, "fout": 0.3})
	for side in [-1.0, 1.0]:
		var at := near + Vector3(2.0 * side, 2.6, 0.0) * s
		g.add(chakra_mesh(), K2.SOLID, BODY, at, Vector3.ONE * 0.55 * s, Vector3.ZERO, 0.45, life - 0.5,
			{"grow": 0.3, "from": 0.1, "spin": Vector3(0, 0, 2.4 * side), "bob": 0.12, "fin": 0.1, "fout": 0.5})
		g.add(K2.mesh("quad"), K2.GLOW, HOT.merged({"mode": 0, "p1": 1.6, "gain": 0.55}), at + Vector3(0, 0, -0.2), Vector3.ONE * 1.3 * s, Vector3.ZERO, 0.45, life - 0.5,
			{"fin": 0.15, "fout": 0.5, "priority": -1})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var lean := K2.lean()
	var s := sage_scale()
	var chakra_world := god_spot() + cam_dir * (0.4 + NEAR) + Vector3.UP * CHAKRA_AT.y * s
	if index == 1:
		var g := root(mid, 1.1, "Saw")
		if g:
			var reach := ChaturSkillData.REACH
			g.add(chakra_mesh(), K2.SOLID, BODY, Vector3.UP * 0.5, Vector3(reach * 0.62, reach * 0.62, 0.6), Vector3(-PI / 2, 0, 0), 0.0, 0.85,
				{"grow": 0.2, "from": 0.2, "spin": Vector3(0, 0, 6.0), "fin": 0.04, "fout": 0.3})
			g.add(K2.mesh("quad"), K2.GLOW, HOT.merged({"mode": 11, "p1": 6.0, "p2": 0.2, "gain": 0.5}), Vector3.UP * 0.6, Vector3.ONE * reach * 0.7, K2.FLAT, 0.0, 0.85,
				{"fin": 0.04, "fout": 0.3})
	for i in live.size():
		if lean and i >= 6:
			break
		var foe := live[i]
		var h := height(foe)
		var f := facing_root(foot(foe), 1.0, "Gear%d" % index)
		if not f:
			continue
		var size := 0.9 + 0.35 * Kit.body(foe)
		var delay := 0.03 * float(i % 4)
		if index == 0:
			var local := f.global_basis.inverse() * (chakra_world - f.global_position)
			var hit := Vector3(0, h, 0.4)
			f.add(chakra_mesh(), K2.SOLID, BODY.merged({"heat": 0.25}), local, Vector3.ONE * size, Vector3.ZERO, delay, 0.6,
				{"travel": hit - local, "tw": Vector2(0.0, 0.2), "ease": 1, "spin": Vector3(0, 0, 14.0), "fin": 0.02, "fout": 0.2})
			f.add(K2.mesh("quad"), K2.GLOW, HOT.merged({"mode": 10, "billboard": true, "gain": 1.2}), hit, Vector3.ONE * (1.8 + size), Vector3.ZERO, delay + 0.2, 0.35, {"fin": 0.01, "fout": 0.2})
		elif index == 2:
			f.add(chakra_mesh(), K2.SOLID, BODY.merged({"heat": 0.2}), Vector3(0, -size, 0.5), Vector3.ONE * size * 1.2, Vector3.ZERO, delay, 0.75,
				{"travel": Vector3.UP * (size + h * 0.9), "tw": Vector2(0.0, 0.16), "ease": 2, "spin": Vector3(0, 0, -11.0), "fin": 0.02, "fout": 0.25})
			f.add(K2.mesh("column"), K2.GLOW, HOT.merged({"mode": 3, "p1": 3.0, "p2": 0.8, "gain": 0.9}), Vector3.ZERO, Vector3(0.6, 3.2, 0.6), Vector3.ZERO, delay, 0.5, {"fin": 0.02, "fout": 0.25})
		else:
			f.add(K2.mesh("quad"), K2.GLOW, HOT.merged({"mode": 10, "billboard": true, "gain": 1.1}), Vector3.UP * h, Vector3.ONE * (1.6 + size), Vector3.ZERO, 0.12 + delay, 0.3, {"fin": 0.01, "fout": 0.2})
		if not lean:
			f.add(K2.mesh("quad"), K2.GLOW, GOLD.merged({"mode": 1, "p1": 0.8, "gain": 1.0}), Vector3(0, 0.1, 0.3), Vector3.ONE * (2.2 + size), K2.FLAT, delay + 0.18, 0.45, {"fin": 0.01, "fout": 0.2})


func finale_art(_live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var g := root(mid, 2.6, "Chakra")
	if not g:
		return
	var fit := GodSkillArt.fit(_field, mid, 13.0, 0.6)
	var big := reach * 0.42
	g.add(chakra_mesh(), K2.SOLID, BODY.merged({"heat": 0.15}), Vector3.UP * (13.0 * fit + 0.4), Vector3(big, big, 1.2), Vector3(-PI / 2, 0, 0), 0.0, 1.7,
		{"travel": Vector3.DOWN * 13.0 * fit, "tw": Vector2(0.0, 0.24), "ease": 1, "spin": Vector3(0, 0, 7.0), "fin": 0.02, "fout": 0.5})
	g.add(K2.mesh("quad"), K2.GLOW, HOT.merged({"mode": 11, "p1": 8.0, "p2": 0.15, "gain": 0.5}), Vector3.UP * 0.5, Vector3.ONE * big * 1.25, K2.FLAT, 0.24, 1.2,
		{"fin": 0.03, "fout": 0.45, "spin": Vector3(0, 2.0, 0)})
	g.add(K2.mesh("quad"), K2.GLOW, HOT.merged({"mode": 1, "p1": 1.2, "p2": 0.6, "gain": 0.9}), Vector3.UP * 0.2, Vector3.ONE * reach * 1.15, K2.FLAT, 0.24, 0.9, {"fin": 0.01, "fout": 0.3})
	g.add(K2.mesh("quad"), K2.VEIL, SHADE.merged({"mode": 7, "gain": 0.8}), Vector3.UP * 0.04, Vector3.ONE * big * 1.3, K2.FLAT, 0.24, 2.2, {"fin": 0.02, "fout": 0.8})
	var n := 6 if K2.lean() else 8
	for k in n:
		var a := TAU * float(k) / float(n)
		var dir := Vector3(sin(a), 0, cos(a))
		ground_band(g, dir * big * 0.9, dir * reach * 0.98, 0.5, HOT.merged({"gain": 1.0}), 0.26, 0.8)
		var from := dir * big * 0.7 + Vector3.UP * 0.8
		g.add(chakra_mesh(), K2.SOLID, BODY, from, Vector3.ONE * (0.45 + 0.2 * K2.rand(float(k))), Vector3(0, a, 0), 0.26, 0.9,
			{"travel": dir * reach * 0.35, "lob": 2.0, "tw": Vector2(0.0, 0.7), "ease": 2, "spin": Vector3(0, 0, 9.0), "fin": 0.02, "fout": 0.3})


static func chakra_mesh() -> Mesh:
	if _chakra_mesh:
		return _chakra_mesh
	var b := K2.Build.new()
	var n := 32
	var teeth := 16
	var half := 0.07
	for i in n:
		var a0 := TAU * float(i) / float(n)
		var a1 := TAU * float(i + 1) / float(n)
		var d0 := Vector3(sin(a0), cos(a0), 0)
		var d1 := Vector3(sin(a1), cos(a1), 0)
		for zf in [half, -half]:
			b.quad(d0 * 0.7 + Vector3(0, 0, zf), d1 * 0.7 + Vector3(0, 0, zf), d1 * 0.88 + Vector3(0, 0, zf), d0 * 0.88 + Vector3(0, 0, zf), BRONZE.lightened(0.15), BRASS)
		b.quad(d0 * 0.88 + Vector3(0, 0, half), d1 * 0.88 + Vector3(0, 0, half), d1 * 0.88 - Vector3(0, 0, half), d0 * 0.88 - Vector3(0, 0, half), BRONZE, BRONZE)
		b.emit = 0.7
		b.quad(d0 * 0.6 + Vector3(0, 0, half + 0.01), d1 * 0.6 + Vector3(0, 0, half + 0.01), d1 * 0.68 + Vector3(0, 0, half + 0.01), d0 * 0.68 + Vector3(0, 0, half + 0.01), Color("fff2b0"), GOLDC)
		b.emit = 0.0
	for t in teeth:
		var a := TAU * (float(t) + 0.5) / float(teeth)
		var w := TAU / float(teeth) * 0.28
		var p0 := Vector3(sin(a - w), cos(a - w), 0)
		var p1 := Vector3(sin(a + w), cos(a + w), 0)
		var q0 := Vector3(sin(a - w * 0.7), cos(a - w * 0.7), 0)
		var q1 := Vector3(sin(a + w * 0.7), cos(a + w * 0.7), 0)
		for zf in [half, -half]:
			b.quad(p0 * 0.86 + Vector3(0, 0, zf), p1 * 0.86 + Vector3(0, 0, zf), q1 * 1.0 + Vector3(0, 0, zf), q0 * 1.0 + Vector3(0, 0, zf), BRASS, GOLDC)
		b.quad(q0 + Vector3(0, 0, half), q1 + Vector3(0, 0, half), q1 - Vector3(0, 0, half), q0 - Vector3(0, 0, half), GOLDC, BRONZE)
	for k in 8:
		var a := TAU * float(k) / 8.0
		var d := Vector3(sin(a), cos(a), 0)
		var side := Vector3(cos(a), -sin(a), 0) * 0.045
		for zf in [half * 0.8, -half * 0.8]:
			b.quad(d * 0.2 - side + Vector3(0, 0, zf), d * 0.2 + side + Vector3(0, 0, zf), d * 0.62 + side + Vector3(0, 0, zf), d * 0.62 - side + Vector3(0, 0, zf), BRONZE.lightened(0.1), BRASS)
	b.emit = 0.6
	for k in 8:
		var a := TAU * float(k) / 8.0 + TAU / 16.0
		var d := Vector3(sin(a), cos(a), 0)
		var side := Vector3(cos(a), -sin(a), 0) * 0.09
		var c := Vector3(0, 0, half + 0.03)
		b.tri(c, c + d * 0.14 + side, c + d * 0.3, Color("fff6d8"), GOLDC, BRASS)
		b.tri(c, c + d * 0.3, c + d * 0.14 - side, Color("fff6d8"), BRASS, GOLDC)
	b.ball(Vector3(0, 0, half + 0.05), Vector3(0.12, 0.12, 0.08), Color("fffbe6"), GOLDC, 8, 4)
	b.emit = 0.0
	_chakra_mesh = b.commit()
	return _chakra_mesh


static func sage_mesh() -> Mesh:
	if _sage_mesh:
		return _sage_mesh
	var b := K2.Build.new()
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	b.loft([
		[Vector3(0, 0.0, 0), x * 1.0, z * 0.75, GOLDC],
		[Vector3(0, 0.12, 0), x * 0.98, z * 0.74, ROBE.darkened(0.15)],
		[Vector3(0, 1.2, 0), x * 0.72, z * 0.56, ROBE],
		[Vector3(0, 1.75, 0), x * 0.6, z * 0.46, GOLDC],
		[Vector3(0, 1.85, 0), x * 0.6, z * 0.46, BRONZE],
		[Vector3(0, 2.6, 0), x * 0.66, z * 0.44, ROBE.lightened(0.1)],
		[Vector3(0, 2.95, 0), x * 0.34, z * 0.28, ROBE]], 12)
	b.emit = 0.35
	b.loft([
		[Vector3(0, 2.62, 0), x * 0.7, z * 0.5, GOLDC],
		[Vector3(0, 2.82, 0), x * 0.5, z * 0.38, BRASS]], 12)
	b.emit = 0.0
	for side in [-1.0, 1.0]:
		b.ball(Vector3(0.62 * side, 2.68, 0), Vector3(0.3, 0.28, 0.3), BRONZE.lightened(0.1), BRONZE, 8, 4)
	for side in [-1.0, 1.0]:
		b.tube([Vector3(0.66 * side, 2.75, 0), Vector3(1.05 * side, 3.5, 0.05), Vector3(0.85 * side, 4.35, 0.12)], [0.16, 0.14, 0.13], 7, SKIN, SKIN)
		b.ball(Vector3(0.82 * side, 4.42, 0.14), Vector3(0.15, 0.15, 0.15), SKIN, SKIN, 6, 3)
		b.tube([Vector3(1.0 * side, 3.45, 0.05), Vector3(1.0 * side, 3.6, 0.05)], [0.18, 0.18], 7, GOLDC, GOLDC)
	b.tube([Vector3(0.62, 2.55, 0), Vector3(0.95, 2.0, 0.25), Vector3(0.95, 1.55, 0.55)], [0.15, 0.13, 0.12], 7, SKIN, SKIN)
	b.tube([Vector3(-0.62, 2.55, 0), Vector3(-0.95, 2.0, 0.25), Vector3(-0.95, 1.55, 0.55)], [0.15, 0.13, 0.12], 7, SKIN, SKIN)
	b.tube([Vector3(0.95, 1.2, 0.55), Vector3(0.95, 2.6, 0.55)], [0.06, 0.06], 6, BRONZE, BRONZE.lightened(0.2))
	b.emit = 0.3
	b.tube([Vector3(0.65, 2.65, 0.55), Vector3(1.25, 2.65, 0.55)], [0.2, 0.2], 8, BRASS, GOLDC)
	b.tube([Vector3(-0.95, 0.4, 0.55), Vector3(-0.95, 3.0, 0.55)], [0.05, 0.05], 6, GOLDC, Color("fff2b0"))
	b.ball(Vector3(-0.95, 3.05, 0.55), Vector3(0.1, 0.1, 0.1), Color("fffbe6"), GOLDC, 6, 3)
	b.emit = 0.0
	b.ball(Vector3(0, 3.25, 0.03), Vector3(0.36, 0.4, 0.36), SKIN, SKIN.darkened(0.1), 10, 6)
	b.loft([
		[Vector3(0, 3.12, 0.22), x * 0.3, z * 0.14, Color("f4f0e6")],
		[Vector3(0, 2.75, 0.3), x * 0.24, z * 0.12, Color("e8e2d4")],
		[Vector3(0, 2.35, 0.32), x * 0.02, z * 0.02, Color("d8d0c0")]], 8)
	b.emit = 0.8
	for side in [-1.0, 1.0]:
		b.ball(Vector3(0.13 * side, 3.3, 0.34), Vector3(0.06, 0.035, 0.03), Color("fff6d8"), BRASS, 6, 3)
	b.emit = 0.3
	b.loft([
		[Vector3(0, 3.48, 0), x * 0.4, z * 0.4, GOLDC],
		[Vector3(0, 3.62, 0), x * 0.42, z * 0.42, BRASS],
		[Vector3(0, 3.85, 0), x * 0.28, z * 0.28, GOLDC],
		[Vector3(0, 4.05, 0), x * 0.22, z * 0.22, BRASS],
		[Vector3(0, 4.3, 0), x * 0.14, z * 0.14, GOLDC],
		[Vector3(0, 4.75, 0), x * 0.01, z * 0.01, Color("fff8d8")]], 8)
	b.emit = 0.0
	_sage_mesh = b.commit()
	return _sage_mesh
