extends "res://combat/chatur_ult/_chatur_ult.gd"

const SKIN := Color("ffd9a0")
const ROBE := Color("fff8ec")
const GILT := Color("ffc93a")
const CRIMSON := Color("d8344a")
const PINK := Color("ff9ec4")
const BEARD := Color("fbf7ef")

const GOD_UNITS := 4.4
const GOD_SCALE := 2.4

const FORWARD := 3.2
const PINK_GLOW := {"c_core": Color("fff4f8"), "c_mid": Color("ff9ec4"), "c_edge": Color("b0406a")}
const LOOK := {"tint": Color.WHITE, "ember": Color("fff2c8"), "glow": Color("ffe68a"), "shadow": Color("8a5a3a"), "rim": 0.75}
const LOTUS_LOOK := {"tint": Color.WHITE, "ember": Color("ffd0e4"), "glow": Color("fff0a0"), "shadow": Color("a03a6a"), "rim": 0.7}

static var _meshes := {}


static func warm() -> void:
	for kind in ["brahma", "lotus", "petal"]:
		mesh_of(kind)


static func mesh_of(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"brahma": _meshes[kind] = _brahma()
			"lotus": _meshes[kind] = _lotus_mesh()
			"petal": _meshes[kind] = _petal_mesh()
	return _meshes[kind]


func god_art(g: GodRangedKit, life: float) -> void:
	var fwd := Vector3(0, 0, FORWARD)
	var fit := GodSkillArt.fit(_field, god_spot() + cam_dir * FORWARD, GOD_UNITS * GOD_SCALE, 0.6) if is_instance_valid(_field) else 1.0
	var s := GOD_SCALE * fit
	var lift := 0.3 * fit
	var head := fwd + Vector3(0, 2.88 * s + lift, 0)
	var appear := {"grow": 0.4, "from": 0.35, "travel": Vector3.DOWN * 3.0 * fit, "tw": Vector2(0.0, 0.5), "ease": 2, "fin": 0.2, "fout": 0.5, "bob": 0.12}
	g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 17, "p1": 16.0, "p2": 0.5, "gain": 0.85}), head + Vector3(0, -0.5 * s, -1.4), Vector3.ONE * 2.3 * s, Vector3.ZERO, 0.2, life - 0.2,
		{"spin": Vector3(0, 0, 0.35), "fin": 0.2, "fout": 0.5, "priority": -1})
	g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 2, "p1": 20.0, "p2": 0.3, "gain": 0.7}), head + Vector3(0, 0.1 * s, -1.0), Vector3.ONE * 1.7 * s, Vector3.ZERO, 0.25, life - 0.25,
		{"grow": 0.4, "from": 0.2, "fin": 0.2, "fout": 0.5, "spin": Vector3(0, 0, -0.2), "priority": -1})
	g.add(K.mesh("quad"), K.GLOW, PINK_GLOW.merged({"mode": 0, "p1": 1.4, "gain": 0.8}), fwd + Vector3(0, lift + 0.3 * s, 0.2), Vector3.ONE * 1.8 * s, Vector3(-PI / 2, 0, 0), 0.3, life - 0.3,
		{"fin": 0.2, "fout": 0.5})
	g.add(mesh_of("brahma"), K.SOLID, LOOK, fwd + Vector3(0, lift + 3.0 * fit, 0), Vector3.ONE * s, Vector3.ZERO, 0.0, life, appear)
	for k in (2 if K.lean() else 4):
		var a := TAU * float(k) / 4.0 + 0.4
		var at := head + Vector3(cos(a) * 1.6, sin(a) * 0.8 - 0.3, 0.3) * s
		g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.2}), at, Vector3.ONE * 0.7 * s, Vector3.ZERO, 0.45 + 0.08 * float(k), life - 0.5,
			{"fin": 0.15, "fout": 0.4, "bob": 0.25})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var cap := 5 if K.lean() else 10
	for i in live.size():
		if i >= cap:
			break
		var foe := live[i]
		var r := root(foot(foe), 0.6, "BrahmaRay%d" % index)
		if not r:
			continue
		var fit := GodSkillArt.fit(_field, foot(foe), 11.0, 0.55)
		var wide := 0.32 + 0.1 * float(index) + Kit.body(foe) * 0.3
		r.add(K.mesh("column"), K.GLOW, CORE.merged({"mode": 3, "p1": 4.0, "p2": 1.0, "gain": 0.9}), Vector3.ZERO, Vector3(wide, 11.0 * fit, wide), Vector3.ZERO, 0.0, 0.45,
			{"fin": 0.02, "fout": 0.25})
		if index == 2:
			r.add(K.mesh("quad"), K.GLOW, PINK_GLOW.merged({"mode": 17, "p1": 16.0, "p2": 3.0, "gain": 1.2}), Vector3.UP * 0.12, Vector3.ONE * (1.5 + Kit.body(foe)), K.FLAT, 0.0, 0.55,
				{"spin": Vector3(0, 1.4, 0), "fin": 0.02, "fout": 0.25})
		else:
			r.add(K.mesh("quad"), K.GLOW, (GOLD if index == 0 else PINK_GLOW).merged({"mode": 1, "p1": 0.8, "gain": 1.0}), Vector3.UP * 0.1, Vector3.ONE * (1.7 + Kit.body(foe)), K.FLAT, 0.03, 0.42,
				{"fin": 0.01, "fout": 0.2})
	if index == 2:
		_rise_lotus()


func _rise_lotus() -> void:
	var stand := ChaturSkillData.FINALE_AT - float(ChaturSkillData.WAVES[2])
	var g := root(mid, stand + 0.3, "BrahmaLotus")
	if not g:
		return
	g.add(mesh_of("lotus"), K.SOLID, LOTUS_LOOK, Vector3.UP * 0.05, Vector3.ONE * 3.0, Vector3.ZERO, 0.0, stand + 0.12,
		{"grow": stand * 0.8, "from": 0.05, "spin": Vector3(0, 0.5, 0), "fin": 0.02, "fout": 0.12})
	g.add(K.mesh("quad"), K.GLOW, PINK_GLOW.merged({"mode": 0, "p1": 1.2, "gain": 0.7}), Vector3.UP * 0.08, Vector3.ONE * 5.5, K.FLAT, 0.0, stand + 0.15,
		{"grow": stand * 0.7, "from": 0.1, "fin": 0.05, "fout": 0.12})


func finale_art(live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var g := root(mid, 2.0, "BrahmaBurst")
	if not g:
		return
	g.add(K.mesh("quad"), K.GLOW, PINK_GLOW.merged({"mode": 1, "p1": 1.2, "p2": 0.7, "gain": 1.0, "prism": 0.35}), Vector3.UP * 0.3, Vector3.ONE * reach * 1.2, K.FLAT, 0.05, 0.9,
		{"fin": 0.01, "fout": 0.3})
	var n := 6 if K.lean() else 12
	for k in n:
		var a := TAU * float(k) / float(n) + 0.15
		var out := Vector3(sin(a), 0, cos(a))
		var from := out * 1.8 + Vector3.UP * 1.2
		var yaw := atan2(out.x, out.z)
		g.add(mesh_of("petal"), K.SOLID, LOTUS_LOOK, from, Vector3.ONE * 1.6, Vector3(0.6, yaw, 0), 0.0, 1.3,
			{"travel": out * reach * (0.6 + 0.3 * K.rand(float(k))) + Vector3.UP * 0.3, "lob": 3.0, "ease": 2, "spin": Vector3(2.5, 0, 1.5), "fin": 0.02, "fout": 0.4})
	for i in live.size():
		if K.lean() and i >= 6:
			break
		var foe := live[i]
		var f := root(foot(foe), 1.6, "BrahmaWash")
		if not f:
			continue
		f.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 6, "billboard": true, "p1": 0.12, "p2": 3.0, "gain": 1.1}), Vector3.UP * (height(foe) + 0.4), Vector3.ONE * (1.4 + Kit.body(foe)), Vector3.ZERO, 0.05, 0.6,
			{"fin": 0.02, "fout": 0.3})


static func _petal(b: GodRangedKit.Build, base: Vector3, out: Vector3, length: float, width: float, curl: float, cb: Color, ct: Color) -> void:
	var side := out.cross(Vector3.UP).normalized()
	var spine := GodRangedKit.Build.bezier(base, base + out * length * 0.55 + Vector3.UP * length * 0.12, base + out * length * (0.75 - curl * 0.3) + Vector3.UP * length * curl, 6)
	for i in spine.size() - 1:
		var t0 := float(i) / 6.0
		var t1 := float(i + 1) / 6.0
		var w0 := width * sin(PI * pow(t0, 0.75)) * 0.5
		var w1 := width * sin(PI * pow(t1, 0.75)) * 0.5
		var p0: Vector3 = spine[i]
		var p1: Vector3 = spine[i + 1]
		var dip0 := Vector3.DOWN * w0 * 0.35
		var dip1 := Vector3.DOWN * w1 * 0.35
		var c0 := cb.lerp(ct, t0)
		var c1 := cb.lerp(ct, t1)
		b.quad(p0 - side * w0, p0 + dip0, p1 + dip1, p1 - side * w1, c0, c1)
		b.quad(p0 + dip0, p0 + side * w0, p1 + side * w1, p1 + dip1, c0, c1)


static func _lotus(b: GodRangedKit.Build, centre: Vector3, size: float, outer: Color, inner: Color, tip: Color) -> void:
	for k in 12:
		var a := TAU * float(k) / 12.0
		var out := Vector3(sin(a), 0, cos(a))
		_petal(b, centre + out * 0.35 * size, out, 1.1 * size, 0.62 * size, 0.45, outer, tip)
	for k in 9:
		var a := TAU * float(k) / 9.0 + 0.35
		var out := Vector3(sin(a), 0, cos(a))
		_petal(b, centre + out * 0.2 * size + Vector3.UP * 0.08 * size, out, 0.85 * size, 0.55 * size, 0.85, inner, tip)
	b.emit = minf(1.0, b.emit + 0.3)
	b.loft([[centre + Vector3.UP * 0.05 * size, Vector3(0.42, 0, 0) * size, Vector3(0, 0, 0.42) * size, GILT],
		[centre + Vector3.UP * 0.2 * size, Vector3(0.4, 0, 0) * size, Vector3(0, 0, 0.4) * size, Color("ffe68a")],
		[centre + Vector3.UP * 0.24 * size, Vector3(0.01, 0, 0) * size, Vector3(0, 0, 0.01) * size, Color("fff6c8")]], 12)
	b.emit = maxf(0.0, b.emit - 0.3)


static func _lotus_mesh() -> Mesh:
	var b := GodRangedKit.Build.new()
	b.emit = 0.55
	_lotus(b, Vector3.ZERO, 1.0, Color("ff6fa8"), Color("ffb0d0"), Color("fff4f8"))
	return b.commit()


static func _petal_mesh() -> Mesh:
	var b := GodRangedKit.Build.new()
	b.emit = 0.6
	_petal(b, Vector3(0, 0, -0.5), Vector3(0, 0, 1), 1.0, 0.55, 0.3, Color("ff7eb0"), Color("fff0f6"))
	return b.commit()


static func _box(b: GodRangedKit.Build, c: Vector3, size: Vector3, col: Color, top: Color) -> void:
	var h := size * 0.5
	var p := func(x: float, y: float, z: float) -> Vector3: return c + Vector3(x * h.x, y * h.y, z * h.z)
	b.quad(p.call(-1, -1, 1), p.call(1, -1, 1), p.call(1, 1, 1), p.call(-1, 1, 1), col, top)
	b.quad(p.call(1, -1, -1), p.call(-1, -1, -1), p.call(-1, 1, -1), p.call(1, 1, -1), col, top)
	b.quad(p.call(-1, 1, 1), p.call(1, 1, 1), p.call(1, 1, -1), p.call(-1, 1, -1), top, top)
	b.quad(p.call(-1, -1, -1), p.call(1, -1, -1), p.call(1, -1, 1), p.call(-1, -1, 1), col, col)
	b.quad(p.call(1, -1, 1), p.call(1, -1, -1), p.call(1, 1, -1), p.call(1, 1, 1), col, top)
	b.quad(p.call(-1, -1, -1), p.call(-1, -1, 1), p.call(-1, 1, 1), p.call(-1, 1, -1), col, top)


static func _head(b: GodRangedKit.Build, c: Vector3, r: float, face: Vector3) -> void:
	var side := face.cross(Vector3.UP).normalized()
	b.emit = 0.3
	b.ball(c, Vector3(r, r * 1.12, r), SKIN.lightened(0.1), SKIN, 12, 7)
	b.emit = 0.4
	b.loft([[c + face * r * 0.55 + Vector3.DOWN * r * 0.35, side * r * 0.62, face * r * 0.3, BEARD],
		[c + face * r * 0.72 + Vector3.DOWN * r * 0.95, side * r * 0.42, face * r * 0.22, BEARD],
		[c + face * r * 0.75 + Vector3.DOWN * r * 1.55, side * r * 0.04, face * r * 0.04, BEARD]], 8)
	b.emit = 0.0
	for sx in [-1.0, 1.0]:
		b.ball(c + face * r * 0.9 + side * sx * r * 0.36 + Vector3.UP * r * 0.08, Vector3.ONE * r * 0.13, Color("2a1a2a"), Color("2a1a2a"), 6, 4)
	b.emit = 1.0
	b.ball(c + face * r * 0.95 + Vector3.UP * r * 0.45, Vector3.ONE * r * 0.09, Color("fff2a0"), GILT, 6, 4)
	b.emit = 0.55
	var top := c + Vector3.UP * r * 0.75
	b.loft([[top, side * r * 0.95, face * r * 0.95, GILT],
		[top + Vector3.UP * r * 0.4, side * r * 0.82, face * r * 0.82, Color("ffe08a")],
		[top + Vector3.UP * r * 0.42, side * r * 0.66, face * r * 0.66, GILT],
		[top + Vector3.UP * r * 0.95, side * r * 0.58, face * r * 0.58, Color("ffe08a")],
		[top + Vector3.UP * r * 1.0, side * r * 0.45, face * r * 0.45, GILT],
		[top + Vector3.UP * r * 1.5, side * r * 0.32, face * r * 0.32, Color("ffe08a")],
		[top + Vector3.UP * r * 2.5, side * r * 0.02, face * r * 0.02, Color("fff6c8")]], 10)
	b.emit = 1.0
	b.ball(top + face * r * 0.9 + Vector3.UP * r * 0.2, Vector3.ONE * r * 0.16, Color("ff5a7a"), CRIMSON, 6, 4)


static func _brahma() -> Mesh:
	var b := GodRangedKit.Build.new()
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	b.emit = 0.9
	var halo := []
	var radii := []
	var hc := Vector3(0, 3.1, -0.45)
	for k in 33:
		var a := TAU * float(k) / 32.0
		halo.append(hc + Vector3(cos(a), sin(a), 0) * 1.15)
		radii.append(0.06)
	b.tube(halo, radii, 5, GILT, GILT)
	for k in 16:
		var a := TAU * float(k) / 16.0
		var out := Vector3(cos(a), sin(a), 0)
		b.cone(hc + out * 1.2, hc + out * (1.55 if k % 2 == 0 else 1.4), 0.07, 4, GILT, Color("fff6c8"))
	b.emit = 0.35
	_lotus(b, Vector3(0, 0.0, 0), 1.25, PINK, Color("ffd6e6"), Color("fff6fa"))
	b.emit = 0.2
	for sx in [-1.0, 1.0]:
		b.tube([Vector3(sx * 0.85, 0.62, -0.05), Vector3(sx * 0.55, 0.58, 0.45), Vector3(-sx * 0.15, 0.6, 0.62)], [0.24, 0.22, 0.2], 8, CRIMSON, CRIMSON.lightened(0.15))
		b.ball(Vector3(-sx * 0.25, 0.62, 0.62), Vector3(0.16, 0.1, 0.22), SKIN, SKIN, 6, 4)
	b.loft([[Vector3(0, 0.45, 0.0), x * 0.75, z * 0.55, CRIMSON],
		[Vector3(0, 0.8, 0.0), x * 0.72, z * 0.5, CRIMSON],
		[Vector3(0, 1.15, 0.0), x * 0.5, z * 0.38, GILT],
		[Vector3(0, 1.25, 0.0), x * 0.48, z * 0.36, GILT]], 12)
	b.emit = 0.3
	b.loft([[Vector3(0, 1.25, 0.0), x * 0.48, z * 0.36, SKIN],
		[Vector3(0, 1.7, 0.0), x * 0.52, z * 0.34, SKIN],
		[Vector3(0, 2.15, 0.0), x * 0.62, z * 0.36, SKIN.lightened(0.08)],
		[Vector3(0, 2.38, 0.0), x * 0.36, z * 0.26, SKIN],
		[Vector3(0, 2.5, 0.0), x * 0.15, z * 0.15, SKIN]], 12)
	b.emit = 0.7
	var collar := []
	var collar_r := []
	for k in 17:
		var a := PI * float(k) / 16.0
		collar.append(Vector3(cos(a) * 0.45, 2.28 - sin(a) * 0.32, 0.24 + sin(a) * 0.12))
		collar_r.append(0.05)
	b.tube(collar, collar_r, 5, GILT, GILT)
	b.tube([Vector3(0.5, 2.2, 0.12), Vector3(0.05, 1.75, 0.38), Vector3(-0.42, 1.3, 0.3)], [0.035, 0.035, 0.035], 4, ROBE, ROBE)
	b.emit = 0.35
	b.tube([Vector3(-0.62, 2.15, -0.05), Vector3(-0.3, 2.42, -0.3), Vector3(0.3, 2.42, -0.3), Vector3(0.62, 2.15, -0.05)], [0.1, 0.1, 0.1, 0.1], 6, ROBE, ROBE)
	b.emit = 0.3
	var shoulders := [Vector3(0.58, 2.12, 0.0), Vector3(-0.58, 2.12, 0.0)]
	var hands := {}
	for i in 2:
		var sx := 1.0 if i == 0 else -1.0
		var sh: Vector3 = shoulders[i]
		var up_hand := Vector3(sx * 1.25, 3.0, 0.2)
		var low_hand := Vector3(sx * 0.62, 1.42, 0.62)
		b.tube([sh, Vector3(sx * 1.08, 2.35, 0.05), up_hand], [0.13, 0.11, 0.09], 7, SKIN, SKIN)
		b.tube([sh + Vector3(0, -0.12, 0.05), Vector3(sx * 0.98, 1.75, 0.25), low_hand], [0.13, 0.11, 0.09], 7, SKIN, SKIN)
		b.emit = 0.75
		for at in [Vector3(sx * 1.08, 2.35, 0.05), Vector3(sx * 0.98, 1.75, 0.25)]:
			b.ball(at, Vector3.ONE * 0.13, GILT, GILT, 6, 4)
		b.emit = 0.3
		b.ball(up_hand, Vector3.ONE * 0.12, SKIN, SKIN, 6, 4)
		b.ball(low_hand, Vector3.ONE * 0.12, SKIN, SKIN, 6, 4)
		hands[i] = [up_hand, low_hand]
	b.emit = 0.8
	var rh: Vector3 = hands[0][0]
	for k in 14:
		var a := TAU * float(k) / 14.0
		b.ball(rh + Vector3(sin(a) * 0.26, -0.3 - cos(a) * 0.3, 0.06), Vector3.ONE * 0.07, Color("fff2c8"), GILT, 5, 3)
	var lh: Vector3 = hands[1][0]
	b.emit = 0.6
	_box(b, lh + Vector3(-0.05, 0.28, 0.08), Vector3(0.5, 0.42, 0.14), CRIMSON, CRIMSON.lightened(0.2))
	b.emit = 0.9
	_box(b, lh + Vector3(-0.05, 0.28, 0.16), Vector3(0.38, 0.3, 0.02), GILT, Color("fff2a0"))
	b.emit = 0.6
	_lotus(b, hands[0][1] + Vector3(0, 0.08, 0.05), 0.22, Color("ffb0cc"), Color("ffe0ec"), Color("ffffff"))
	b.emit = 0.7
	var pot: Vector3 = hands[1][1] + Vector3(0, 0.05, 0.1)
	b.ball(pot, Vector3(0.22, 0.2, 0.22), Color("ffe08a"), GILT, 10, 6)
	b.tube([pot + Vector3(0, 0.15, 0), pot + Vector3(0, 0.36, 0)], [0.07, 0.09], 6, GILT, GILT)
	b.tube([pot + Vector3(0.15, 0.05, 0.05), pot + Vector3(0.36, 0.2, 0.1)], [0.04, 0.025], 5, GILT, GILT)
	_head(b, Vector3(0, 2.88, 0.08), 0.32, Vector3(0, 0, 1))
	_head(b, Vector3(0.4, 2.8, -0.1), 0.27, Vector3(0.85, 0, 0.5).normalized())
	_head(b, Vector3(-0.4, 2.8, -0.1), 0.27, Vector3(-0.85, 0, 0.5).normalized())
	return b.commit()
