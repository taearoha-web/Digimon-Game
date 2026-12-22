extends "res://combat/chatur_ult/_chatur_ult.gd"

const ID := "chatur_kalpa_tiger"
const FUR := Color("ff8a1a")
const FUR_DARK := Color("c8460a")
const STRIPE := Color("2a0e06")
const CREAM := Color("fff0d0")
const FANG := Color("ffffff")
const HOT := Color("ffe08a")
const MAW := Color("ff3a10")
const FLAME := {"c_core": Color("fff2b0"), "c_mid": Color("ff7a1a"), "c_edge": Color("9a2008")}
const EMBER := {"c_core": Color("fff6d0"), "c_mid": Color("ffb040"), "c_edge": Color("b03a10")}

const TALL := 9.0
const NEAR := 2.2

const LEAP := 0.3

static var _tiger: Mesh
static var _claw: Mesh


static func warm() -> void:
	tiger_mesh()
	claw_mesh()


func god_art(g: GodRangedKit, life: float) -> void:
	var o := Vector3(0, 0, NEAR)
	var s := GodSkillArt.fit(_field, god_spot() + cam_dir * NEAR, TALL, 0.72)
	var look := {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("ffb040"), "shadow": Color("5a1a10"), "rim": 0.9}
	var leap_at := ChaturSkillData.FINALE_AT - LEAP
	g.add(tiger_mesh(), K.SOLID, look, o + Vector3.UP * 7.0 * s, Vector3.ONE * s, Vector3.ZERO, 0.05, leap_at - 0.05,
		{"grow": 0.4, "from": 0.6, "travel": Vector3.DOWN * 7.0 * s, "tw": Vector2(0.0, 0.42), "ease": 1, "fin": 0.1, "fout": 0.12})
	var to_mid := Vector3(0, 0, ChaturSkillData.REACH * 0.62) - o
	g.add(tiger_mesh(), K.SOLID, look, o, Vector3.ONE * s * 0.8, Vector3(0.25, 0, 0), leap_at, LEAP + 0.25,
		{"travel": to_mid, "tw": Vector2(0.0, LEAP), "ease": 1, "lob": 4.0 * s, "fin": 0.04, "fout": 0.22, "to": Vector3.ONE * 0.85})
	g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 1, "p1": 1.0, "gain": 1.0}), o + Vector3(0, 0.15, 1.5 * s), Vector3.ONE * 5.0 * s, K.FLAT, 0.47, 0.6,
		{"fin": 0.01, "fout": 0.3})
	g.add(K.mesh("column"), K.GLOW, FLAME.merged({"mode": 14, "p1": 2.4, "p2": 1.3, "gain": 0.8}), o + Vector3(0, 0, -1.2 * s), Vector3(2.8 * s, 5.5 * s, 1.4 * s), Vector3.ZERO, 0.45, leap_at - 0.45,
		{"grow": 0.3, "from": 0.2, "fin": 0.15, "fout": 0.2, "priority": -1})
	var puffs := 3 if K.lean() else 5
	for k in puffs:
		var t := 0.5 + float(k) * (leap_at - 1.0) / float(puffs)
		for j in 3:
			var a := -0.9 + 0.9 * float(j)
			g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 8, "billboard": true, "gain": 0.95}), o + Vector3(sin(a) * 1.7 * s, (6.7 + cos(a) * 1.4) * s, 0.0), Vector3.ONE * 1.5 * s, Vector3.ZERO,
				t + 0.1 * float(j), 0.8, {"fin": 0.05, "fout": 0.3, "travel": Vector3.UP * 0.8 * s})
	for sx in [-1.0, 1.0]:
		g.add(K.mesh("quad"), K.GLOW, EMBER.merged({"mode": 10, "billboard": true, "gain": 1.3}), o + Vector3(sx * 0.52 * s, 6.9 * s, 1.95 * s), Vector3.ONE * 0.8 * s, Vector3.ZERO, 0.45, leap_at - 0.45,
			{"fin": 0.1, "fout": 0.12})
	g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 1, "p1": 0.6, "p2": 0.7, "gain": 0.8}), o + Vector3(0, 5.7 * s, 2.4 * s), Vector3.ONE * 3.5 * s, Vector3.ZERO, 0.5, 0.7,
		{"fin": 0.01, "fout": 0.3})
	g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 1, "p1": 0.6, "gain": 0.7}), o + Vector3(0, 5.7 * s, 2.5 * s), Vector3.ONE * 3.0 * s, Vector3.ZERO, 0.72, 0.7,
		{"fin": 0.01, "fout": 0.3})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var look := {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("fff0c0"), "shadow": Color("5a1a10"), "rim": 0.6}
	var yaw := atan2(cam_dir.x, cam_dir.z)
	var n := 0
	for foe in live:
		if n >= (4 if K.lean() else 6):
			break
		n += 1
		var f := root(foot(foe), 0.9, "Claw%d" % index)
		if not f:
			continue
		var h := maxf(height(foe), 1.0)
		var size := 1.35 + 0.4 * Kit.body(foe) + 0.15 * float(index)
		var tilts: Array = [[0.6], [-0.6], [0.7, -0.7]][index]
		for t in tilts:
			f.add(claw_mesh(), K.SOLID, look, Vector3.UP * h, Vector3.ONE * size, Vector3(0, yaw, float(t)), 0.0, 0.55,
				{"grow": 0.08, "from": 0.3, "fin": 0.01, "fout": 0.12})
		var puff := 1.3 + Kit.body(foe)
		f.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 8, "billboard": true, "gain": 0.85}), Vector3.UP * (puff * 0.75 + 0.2), Vector3.ONE * puff, Vector3.ZERO, 0.08, 0.6,
			{"fin": 0.02, "fout": 0.3})


func finale_art(live: Array[Node3D]) -> void:
	var g := root(mid, 2.6, "Pounce")
	if not g:
		return
	var reach := ChaturSkillData.REACH
	var land := -cam_dir * 1.5
	g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 7, "gain": 1.0}), land + Vector3.UP * 0.06, Vector3.ONE * reach * 0.45, K.FLAT, 0.0, 2.4,
		{"fin": 0.02, "fout": 0.9})
	var look := {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("fff0c0"), "shadow": Color("5a1a10"), "rim": 0.6}
	var yaw := atan2(cam_dir.x, cam_dir.z)
	for k in 4:
		var a := yaw + PI + (-0.5 + float(k) / 3.0) * 0.9
		var dir := Vector3(sin(a), 0, cos(a))
		g.add(claw_mesh(), K.SOLID, look, land + dir * reach * 0.42 + Vector3.UP * 0.12, Vector3.ONE * reach * 0.32, Vector3(-PI / 2, a + PI / 2, 0), 0.04 * float(k), 1.6,
			{"grow": 0.12, "from": 0.2, "fin": 0.01, "fout": 0.6})
	g.add(K.mesh("column"), K.GLOW, FLAME.merged({"mode": 14, "p1": 3.0, "p2": 2.0, "gain": 0.5}), land, Vector3(1.8, 3.2, 1.8), Vector3.ZERO, 0.0, 1.3,
		{"grow": 0.2, "from": 0.3, "to": Vector3(1.6, 0.7, 1.6), "fin": 0.02, "fout": 0.5})
	g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 1, "p1": 1.2, "p2": 0.5, "gain": 0.8}), Vector3.UP * 0.2, Vector3.ONE * reach * 1.0, K.FLAT, 0.05, 0.9,
		{"fin": 0.01, "fout": 0.3})
	var n := 4 if K.lean() else 8
	for k in n:
		var a := TAU * float(k) / float(n)
		var at := land + Vector3(sin(a), 0, cos(a)) * reach * (0.2 + 0.35 * K.rand(float(k) + 0.4))
		g.add(K.mesh("quad"), K.GLOW, EMBER.merged({"mode": 9, "billboard": true, "gain": 1.3}), at + Vector3.UP * 0.5, Vector3.ONE * 0.55, Vector3.ZERO, 0.03 * float(k), 1.1,
			{"fin": 0.02, "fout": 0.3, "travel": Vector3((at - land).x * 0.4, 3.5 + 2.0 * K.rand(float(k)), (at - land).z * 0.4)})
	for foe in live:
		var f := root(foot(foe), 1.0, "PounceBurn")
		if f:
			f.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 8, "billboard": true, "gain": 0.9}), Vector3.UP * maxf(height(foe), 1.4), Vector3.ONE * (1.7 + Kit.body(foe)), Vector3.ZERO, 0.1, 0.8,
				{"fin": 0.02, "fout": 0.3})


static func claw_mesh() -> Mesh:
	if _claw:
		return _claw
	var b := K.Build.new()
	b.emit = 1.0
	for i in 3:
		var off := (float(i) - 1.0) * 0.42
		var steps := 12
		for j in steps:
			var t0 := float(j) / float(steps)
			var t1 := float(j + 1) / float(steps)
			var p0 := _claw_point(t0, off)
			var p1 := _claw_point(t1, off)
			var w0 := 0.24 * sin(t0 * PI)
			var w1 := 0.24 * sin(t1 * PI)
			var n0 := Vector3(-p0.y, p0.x, 0).normalized() if p0.length() > 0.01 else Vector3.UP
			var c0 := HOT.lerp(MAW, absf(t0 - 0.5) * 1.6)
			var c1 := HOT.lerp(MAW, absf(t1 - 0.5) * 1.6)
			b.quad(p0 - n0 * w0, p1 - n0 * w1, p1 + n0 * w1, p0 + n0 * w0, c0, c1)
	_claw = b.commit()
	return _claw


static func _claw_point(t: float, off: float) -> Vector3:
	var a := lerpf(-0.95, 0.95, t)
	return Vector3(sin(a) * 1.3, (cos(a) - 0.75) * 1.3 + off, 0)


static func tiger_mesh() -> Mesh:
	if _tiger:
		return _tiger
	var b := K.Build.new()
	b.loft([[Vector3(0, 0.0, -0.4), Vector3(2.0, 0, 0), Vector3(0, 0, 1.3), FUR_DARK, 0.0, 1.0],
		[Vector3(0, 2.0, 0.0), Vector3(2.3, 0, 0), Vector3(0, 0, 1.55), FUR, 0.0, 1.0],
		[Vector3(0, 3.8, 0.2), Vector3(2.25, 0, 0), Vector3(0, 0, 1.5), FUR, 0.0, 1.0],
		[Vector3(0, 5.2, 0.4), Vector3(1.45, 0, 0), Vector3(0, 0, 1.15), FUR, 0.0, 1.0]], 12)
	b.ball(Vector3(0, 2.8, 1.15), Vector3(1.25, 1.9, 0.6), CREAM, CREAM.darkened(0.1), 10, 5)
	for sx in [-1.0, 1.0]:
		b.tube([Vector3(sx * 1.55, 3.6, 0.5), Vector3(sx * 1.85, 2.0, 1.3), Vector3(sx * 1.9, 0.45, 2.1)], [0.78, 0.62, 0.55], 8, FUR, FUR_DARK)
		b.ball(Vector3(sx * 1.9, 0.38, 2.35), Vector3(0.78, 0.44, 0.88), FUR, FUR_DARK, 10, 5)
		for k in 4:
			var tx: float = sx * 1.9 + (float(k) - 1.5) * 0.36
			b.ball(Vector3(tx, 0.35, 3.05), Vector3(0.2, 0.2, 0.24), CREAM, CREAM, 6, 3)
			b.emit = 1.0
			b.cone(Vector3(tx, 0.3, 3.2), Vector3(tx, 0.05, 3.6), 0.08, 4, HOT, FANG)
			b.emit = 0.0
		for k in 3:
			var y := 1.2 + 0.75 * float(k)
			b.tube([Vector3(sx * 1.25, y + 0.2, 1.2 + 0.25 * (2.0 - float(k))), Vector3(sx * 1.9, y, 1.75 + 0.25 * (2.0 - float(k))), Vector3(sx * 2.45, y + 0.2, 1.2 + 0.25 * (2.0 - float(k)))],
				[0.04, 0.11, 0.04], 5, STRIPE, STRIPE)
	for sx in [-1.0, 1.0]:
		for k in 3:
			var y := 2.6 + 0.8 * float(k)
			b.tube([Vector3(sx * 1.2, y + 0.35, 1.2), Vector3(sx * 1.95, y, 0.9), Vector3(sx * 2.25, y - 0.3, 0.2)], [0.04, 0.12, 0.04], 5, STRIPE, STRIPE)
	var hc := Vector3(0, 6.6, 0.7)
	b.ball(hc, Vector3(1.4, 1.2, 1.3), FUR, FUR_DARK, 12, 6)
	for sx in [-1.0, 1.0]:
		b.ball(hc + Vector3(sx * 1.2, -0.55, 0.35), Vector3(0.65, 0.75, 0.55), CREAM, FUR, 8, 4)
		b.cone(hc + Vector3(sx * 1.3, -0.9, 0.3), hc + Vector3(sx * 2.0, -1.35, 0.1), 0.35, 5, CREAM, FUR)
		b.cone(hc + Vector3(sx * 0.95, 0.85, -0.2), hc + Vector3(sx * 1.25, 1.8, -0.3), 0.48, 6, FUR, FUR_DARK)
		b.cone(hc + Vector3(sx * 0.95, 0.9, -0.05), hc + Vector3(sx * 1.2, 1.6, -0.1), 0.26, 5, CREAM, CREAM)
		b.tube([hc + Vector3(sx * 0.25, 0.42, 1.25), hc + Vector3(sx * 0.7, 0.55, 1.05), hc + Vector3(sx * 1.05, 0.4, 0.75)], [0.06, 0.1, 0.04], 5, STRIPE, STRIPE)
		for k in 2:
			b.tube([hc + Vector3(sx * 1.05, -0.2 - 0.3 * float(k), 0.95), hc + Vector3(sx * 1.45, -0.3 - 0.3 * float(k), 0.6), hc + Vector3(sx * 1.6, -0.25 - 0.3 * float(k), 0.2)],
				[0.04, 0.09, 0.03], 5, STRIPE, STRIPE)
	for k in 3:
		var y := 0.65 + 0.28 * float(k)
		b.tube([hc + Vector3(-0.45, y + 0.12, 1.08 - 0.08 * float(k)), hc + Vector3(0, y - 0.05, 1.2 - 0.08 * float(k)), hc + Vector3(0.45, y + 0.12, 1.08 - 0.08 * float(k))],
			[0.04, 0.09, 0.04], 5, STRIPE, STRIPE)
	b.ball(hc + Vector3(0, -0.45, 1.05), Vector3(0.82, 0.48, 0.62), CREAM, CREAM.darkened(0.08), 10, 5)
	b.ball(hc + Vector3(0, -0.2, 1.6), Vector3(0.3, 0.2, 0.18), STRIPE, STRIPE, 8, 4)
	b.emit = 1.0
	b.ball(hc + Vector3(0, -0.95, 1.2), Vector3(0.55, 0.32, 0.35), MAW, MAW.darkened(0.3), 8, 4)
	b.emit = 0.0
	b.ball(hc + Vector3(0, -1.35, 0.95), Vector3(0.68, 0.24, 0.62), CREAM, FUR, 10, 4)
	for sx in [-1.0, 1.0]:
		b.cone(hc + Vector3(sx * 0.36, -0.72, 1.4), hc + Vector3(sx * 0.32, -1.25, 1.45), 0.11, 4, FANG, FANG)
		b.cone(hc + Vector3(sx * 0.3, -1.28, 1.3), hc + Vector3(sx * 0.28, -0.95, 1.35), 0.08, 4, FANG, FANG)
	b.emit = 1.0
	for sx in [-1.0, 1.0]:
		b.ball(hc + Vector3(sx * 0.52, 0.22, 1.2), Vector3(0.25, 0.15, 0.1), HOT, HOT, 8, 4)
	b.emit = 0.0
	_tiger = b.commit()
	return _tiger
