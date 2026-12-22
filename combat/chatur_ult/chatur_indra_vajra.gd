extends "res://combat/chatur_ult/_chatur_ult.gd"

const K2 := preload("res://combat/god_art/_kit_ranged.gd")
const IVORY := Color("f6f3ec")
const IVORY_SHADE := Color("cfc8bc")
const GOLDC := Color("ffcc3a")
const GOLD_DEEP := Color("c98a1a")
const CLOTH := Color("c8203a")
const SKIN := Color("3fae6e")
const SKIN_DEEP := Color("1f7a4a")
const SAPPHIRE := Color("4a8cff")
const LOOK := {"tint": Color.WHITE, "ember": Color(1.0, 1.0, 1.0), "glow": Color("9cc4ff"), "shadow": Color("3a3f6a"), "rim": 0.65}

const LEAN := 0.42
const HAND := Vector3(1.62, 8.75, -0.35)
const BOLT := {"c_core": Color("ffffff"), "c_mid": Color("8cc0ff"), "c_edge": Color("2a52d8")}

static var _meshes := {}


static func warm() -> void:
	for kind in ["erawan", "indra", "vajra", "spear"]:
		mesh_of(kind)


static func mesh_of(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"erawan": _meshes[kind] = _erawan()
			"indra": _meshes[kind] = _indra()
			"vajra": _meshes[kind] = _vajra()
			"spear": _meshes[kind] = _spear()
	return _meshes.get(kind)


func god_art(g: GodRangedKit, life: float) -> void:
	var s := maxf(god_fit(9.5) * 1.05, 0.72)
	var lean := Basis(Vector3.RIGHT, LEAN)
	var tilt := Vector3(LEAN, 0, 0)
	var rise := {"grow": 0.45, "from": 0.55, "travel": lean * Vector3.UP * 1.8 * s, "tw": Vector2(0.0, 0.5), "ease": 2, "fin": 0.12, "fout": 0.55}
	var base := lean * Vector3(0, -1.8 * s, 0)
	var up := base + lean * Vector3.UP * 1.8 * s
	g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 1, "p1": 0.7, "gain": 0.9}), Vector3.UP * 0.1, Vector3.ONE * 5.0 * s, K2.FLAT, 0.05, 0.8,
		{"fin": 0.01, "fout": 0.3})
	g.add(K2.mesh("quad"), K2.GLOW, GOLD.merged({"mode": 17, "p1": 12.0, "p2": 0.3, "gain": 1.0}), Vector3.UP * 0.12, Vector3.ONE * 4.2 * s, K2.FLAT, 0.05, life - 0.1,
		{"spin": Vector3(0, 0.5, 0), "fin": 0.1, "fout": 0.5})
	g.add(K2.mesh("column"), K2.GLOW, MAIN.merged({"mode": 3, "p1": 2.0, "p2": 0.5, "gain": 0.4}), lean * Vector3(0, 0, -1.6 * s), Vector3(2.8 * s, 12.0 * s, 2.8 * s), tilt, 0.1, life - 0.2,
		{"fin": 0.05, "fout": 0.5, "priority": -1})
	g.add(mesh_of("erawan"), K2.SOLID, LOOK, base, Vector3.ONE * s, tilt, 0.08, life - 0.08, rise.merged({"bob": 0.06}))
	g.add(mesh_of("indra"), K2.SOLID, LOOK.merged({"glow": Color("ffe9a0")}), base, Vector3.ONE * s, tilt, 0.14, life - 0.14, rise.merged({"bob": 0.06}))
	var hand := up + lean * (HAND * s)
	var throw_at := ChaturSkillData.FINALE_AT - 0.45
	g.add(mesh_of("vajra"), K2.SOLID, LOOK.merged({"glow": Color("bfe0ff"), "rim": 0.9}), hand, Vector3.ONE * 1.4 * s, tilt + Vector3(0, 0, 0.2), 0.3, throw_at + 0.3,
		{"grow": 0.25, "from": 0.2, "spin": Vector3(0, 1.4, 0), "travel": Vector3.UP * 9.0 * s, "tw": Vector2(throw_at - 0.3, throw_at), "ease": 1, "fin": 0.05, "fout": 0.1})
	g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 2, "p1": 12.0, "p2": 0.3, "billboard": true, "gain": 0.7}), hand, Vector3.ONE * 2.6 * s, Vector3.ZERO, 0.3, throw_at - 0.3,
		{"grow": 0.3, "from": 0.2, "fin": 0.05, "fout": 0.15})
	g.add(K2.mesh("quad"), K2.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.0}), hand, Vector3.ONE * 2.2 * s, Vector3.ZERO, 0.35, throw_at - 0.35,
		{"fin": 0.05, "fout": 0.15})
	var n := 3 if K2.lean() else 7
	for k in n:
		var a := TAU * float(k) / float(n) + 0.7
		var at := hand + Vector3(cos(a) * 0.5, -0.3, sin(a) * 0.5) * s
		g.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 1.3}), at, Vector3(0.7, 0.24, 0.7) * s, Vector3(0, a, PI * 0.5 + 0.5 * sin(a)), 0.35 + 0.24 * float(k), 0.24,
			{"fin": 0.01, "fout": 0.08})
	g.add(K2.mesh("quad"), K2.GLOW, GOLD.merged({"mode": 2, "p1": 18.0, "p2": 0.5, "gain": 0.9}), up + lean * (Vector3(0, 7.55, -1.5) * s), Vector3.ONE * 2.2 * s, tilt, 0.3, life - 0.4,
		{"grow": 0.3, "from": 0.2, "fin": 0.1, "fout": 0.5, "spin": Vector3(0, 0, 0.4)})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var cap := 6 if K2.lean() else 12
	var from_god := (god_spot() - mid).normalized()
	for i in mini(live.size(), cap):
		var foe := live[i]
		var spot := foot(foe)
		var g := root(spot, 1.3, "Spear%d" % index)
		if not g:
			continue
		var tilt := Vector3.ZERO
		var lean := Vector3.ZERO
		if index == 1:
			lean = from_god * 3.5
			tilt = Vector3(0, atan2(from_god.x, from_god.z), 0)
		_dive(g, lean, index, 0.0, i)
		if index == 2:
			var side := Vector3.UP.cross(cam_dir).normalized() * (0.9 + Kit.body(foe))
			_dive(g, side * 0.6 + Vector3.UP * 0.0, index, 0.06, i)
			g.add(K2.mesh("quad"), K2.VEIL, SHADE.merged({"mode": 7, "gain": 0.9}), Vector3.UP * 0.05, Vector3.ONE * (2.4 + Kit.body(foe)), K2.FLAT, 0.16, 1.1,
				{"fin": 0.02, "fout": 0.5})
		g.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 0.85}), Vector3.UP * 0.2, Vector3(1.0, 1.0, 1.0), tilt + Vector3(0.38 if index == 1 else 0.0, 0, 0), 0.0, 0.38,
			{"fin": 0.01, "fout": 0.12})
		g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 1, "p1": 1.0, "gain": 0.8}), Vector3.UP * 0.12, Vector3.ONE * (2.4 + Kit.body(foe)), K2.FLAT, 0.08, 0.55,
			{"fin": 0.01, "fout": 0.2})
		g.add(K2.mesh("quad"), K2.GLOW, BOLT.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 0.7}), Vector3.UP * height(foe), Vector3.ONE * minf(height(foe) * 0.9, 1.0 + 0.4 * Kit.body(foe)), Vector3.ZERO, 0.08, 0.35,
			{"fin": 0.01, "fout": 0.2})


func _dive(g: GodRangedKit, off: Vector3, index: int, delay: float, k: int) -> void:
	var drop := 8.0
	var start := Vector3.UP * drop + off
	var fall := 0.09
	var yaw := 0.4 * float(k)
	var pitch := 0.0
	if off.length() > 0.1:
		var dir := (-start).normalized()
		var ax := Vector3.DOWN.cross(dir)
		pitch = asin(clampf(ax.length(), 0.0, 1.0))
		yaw = atan2(off.x, off.z) + PI * 0.5
	g.add(mesh_of("spear"), K2.SOLID, LOOK.merged({"glow": Color("bfe0ff"), "rim": 0.8}), start, Vector3.ONE * (2.0 if index == 2 else 1.8), Vector3(0, yaw, pitch), delay, 0.85,
		{"travel": -start + Vector3.DOWN * 0.5, "tw": Vector2(0.0, fall), "ease": 1, "fin": 0.01, "fout": 0.3})
	g.add(K2.mesh("shaft"), K2.GLOW, MAIN.merged({"mode": 3, "p1": 4.0, "p2": 1.0, "gain": 0.8}), start, Vector3(0.4, 5.0, 0.4), Vector3(0, yaw, pitch), delay, fall + 0.06,
		{"travel": -start, "tw": Vector2(0.0, fall), "ease": 1, "fin": 0.01, "fout": 0.04})


func finale_art(live: Array[Node3D]) -> void:
	var g := root(mid, 2.4, "Vajra")
	if not g:
		return
	var fit := GodSkillArt.fit(_field, mid, 9.0, 0.6)
	var drop := 10.0
	var fall := 0.12
	g.add(mesh_of("vajra"), K2.SOLID, LOOK.merged({"glow": Color("cfe6ff"), "rim": 1.0}), Vector3.UP * (drop + 3.4 * fit), Vector3.ONE * 6.5 * fit, Vector3(0, 0.3, 0), 0.0, 1.7,
		{"travel": Vector3.DOWN * drop, "tw": Vector2(0.0, fall), "ease": 1, "fin": 0.01, "fout": 0.6})
	g.add(K2.mesh("column"), K2.GLOW, BOLT.merged({"mode": 3, "p1": 5.0, "p2": 1.0, "gain": 0.6}), Vector3.ZERO, Vector3(1.6, 16.0 * fit, 1.6), Vector3.ZERO, 0.0, 0.45,
		{"fin": 0.01, "fout": 0.3})
	g.add(K2.mesh("sphere"), K2.GLOW, MAIN.merged({"mode": 15, "gain": 0.4}), Vector3.ZERO, Vector3(5.0, 3.2, 5.0), Vector3.ZERO, fall, 0.7,
		{"grow": 0.25, "from": 0.2, "fin": 0.01, "fout": 0.4})
	g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 1, "p1": 1.0, "p2": 0.6, "gain": 0.7}), Vector3.UP * 0.2, Vector3.ONE * ChaturSkillData.REACH * 0.8, K2.FLAT, fall, 0.8,
		{"fin": 0.01, "fout": 0.3})
	g.add(K2.mesh("quad"), K2.VEIL, SHADE.merged({"mode": 7, "gain": 1.0}), Vector3.UP * 0.06, Vector3.ONE * 5.5, K2.FLAT, fall, 2.1,
		{"fin": 0.02, "fout": 0.8})
	var targets: Array[Vector3] = []
	for foe in live:
		targets.append(foot(foe) - mid)
	var spokes := 4 if K2.lean() else 6
	for k in spokes:
		var a := TAU * float(k) / float(spokes) + 0.2
		targets.append(Vector3(sin(a), 0, cos(a)) * ChaturSkillData.REACH * 0.95)
	for k in mini(targets.size(), 8 if K2.lean() else 16):
		var d: Vector3 = targets[k]
		var length := d.length()
		if length < 0.6:
			continue
		var yaw := atan2(-d.x, -d.z)
		g.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 0.85}), Vector3.UP * 0.25, Vector3(0.7, length / 9.0, 0.7), Vector3(-PI / 2, yaw, 0), fall + 0.02 * float(k % 5), 0.32,
			{"fin": 0.01, "fout": 0.12})
	for foe in live:
		var f := root(foot(foe), 1.0, "VajraHit")
		if f:
			f.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 0.8}), Vector3.UP * 0.1, Vector3(0.6, 0.45, 0.6), Vector3(0, 0.6, 0), fall + 0.05, 0.25,
				{"fin": 0.01, "fout": 0.1})


static func _erawan() -> Mesh:
	var b := K2.Build.new()
	b.ball(Vector3(0, 3.1, -0.8), Vector3(2.3, 1.85, 2.7), IVORY, IVORY_SHADE, 16, 9)
	for leg in [Vector3(-1.35, 0, 0.75), Vector3(1.35, 0, 0.75), Vector3(-1.3, 0, -2.2), Vector3(1.3, 0, -2.2)]:
		b.tube([leg + Vector3.UP * 2.6, leg + Vector3.UP * 1.2, leg + Vector3.UP * 0.05], [0.72, 0.66, 0.7], 10, IVORY, IVORY_SHADE)
		b.emit = 0.35
		b.ball(leg + Vector3.UP * 0.55, Vector3(0.78, 0.16, 0.78), GOLDC, GOLD_DEEP, 10, 3)
		b.emit = 0.0
	b.tube([Vector3(0, 3.3, -3.3), Vector3(0, 2.4, -3.75), Vector3(0, 1.4, -3.7)], [0.16, 0.1, 0.05], 5, IVORY, IVORY_SHADE)
	b.ball(Vector3(0, 4.35, -0.9), Vector3(2.0, 0.42, 1.95), CLOTH, CLOTH.darkened(0.35), 14, 4)
	b.emit = 0.4
	b.tube(_ring(Vector3(0, 4.05, -0.9), 2.08, 1.98, 18), [0.11], 5, GOLDC, GOLDC)
	b.ball(Vector3(0, 4.75, -0.9), Vector3(1.25, 0.32, 1.15), GOLDC, GOLD_DEEP, 12, 4)
	for k in 6:
		var a := TAU * float(k) / 6.0
		b.ball(Vector3(sin(a) * 1.95, 3.85, -0.9 + cos(a) * 1.85), Vector3(0.16, 0.22, 0.16), Color("ff4a5a"), GOLDC, 6, 3)
	b.emit = 0.0
	for h in [[Vector3(0, 4.05, 1.75), 1.12, 0.0], [Vector3(-1.75, 3.6, 1.25), 0.98, -1.0], [Vector3(1.75, 3.6, 1.25), 0.98, 1.0]]:
		_head(b, h[0], h[1], h[2])
	return b.commit()


static func _ring(c: Vector3, rx: float, rz: float, n: int) -> Array:
	var out := []
	for k in n + 1:
		var a := TAU * float(k) / float(n)
		out.append(c + Vector3(sin(a) * rx, 0, cos(a) * rz))
	return out


static func _head(b: GodRangedKit.Build, c: Vector3, r: float, side: float) -> void:
	b.ball(c, Vector3(r * 0.95, r, r * 0.92), IVORY, IVORY_SHADE, 12, 7)
	for e: float in [-1.0, 1.0]:
		var ear := c + Vector3(e * r * 0.95, 0.05, -r * 0.35)
		b.ball(ear, Vector3(r * 0.62, r * 0.82, r * 0.14), IVORY.darkened(0.04), Color("f2c4c0"), 10, 5)
	var curl := side if side != 0.0 else 0.0
	var root_p := c + Vector3(0, -r * 0.35, r * 0.75)
	var path := [root_p, root_p + Vector3(curl * 0.1, -r * 1.0, r * 0.35), root_p + Vector3(curl * 0.25, -r * 2.0, r * 0.45), root_p + Vector3(curl * 0.6, -r * 2.55, r * 0.95), root_p + Vector3(curl * 0.8, -r * 2.35, r * 1.35)]
	b.tube(path, [r * 0.42, r * 0.34, r * 0.25, r * 0.18, r * 0.13], 9, IVORY, IVORY_SHADE)
	for e: float in [-1.0, 1.0]:
		var t0 := c + Vector3(e * r * 0.38, -r * 0.55, r * 0.7)
		b.emit = 0.2
		b.cone(t0, t0 + Vector3(e * r * 0.3, -r * 0.35, r * 1.05), r * 0.13, 6, Color("fffaf0"), Color("fff6d8"))
		b.emit = 0.0
	for e: float in [-1.0, 1.0]:
		b.ball(c + Vector3(e * r * 0.42, r * 0.12, r * 0.8), Vector3.ONE * r * 0.1, Color("1a1a2a"), Color("1a1a2a"), 6, 3)
	b.emit = 0.45
	b.ball(c + Vector3(0, r * 0.35, r * 0.78), Vector3(r * 0.5, r * 0.4, r * 0.14), GOLDC, GOLD_DEEP, 10, 4)
	b.ball(c + Vector3(0, r * 0.38, r * 0.9), Vector3.ONE * r * 0.12, Color("ff3a4a"), Color("ff3a4a"), 6, 3)
	var top := c + Vector3(0, r * 0.82, -r * 0.05)
	b.ball(top, Vector3(r * 0.52, r * 0.22, r * 0.52), GOLDC, GOLD_DEEP, 10, 4)
	b.tube([top, top + Vector3.UP * r * 0.55, top + Vector3.UP * r * 1.05, top + Vector3.UP * r * 1.5], [r * 0.4, r * 0.28, r * 0.17, 0.02], 8, GOLDC, Color("fff0a6"))
	for k in 3:
		b.ball(top + Vector3.UP * r * (0.3 + 0.38 * float(k)), Vector3(r * (0.42 - 0.1 * float(k)), r * 0.07, r * (0.42 - 0.1 * float(k))), Color("fff0a6"), GOLD_DEEP, 8, 2)
	b.emit = 0.0


static func _indra() -> Mesh:
	var b := K2.Build.new()
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	var seat := Vector3(0, 5.0, -0.85)
	b.tube([seat + Vector3(-0.85, 0.15, 0.45), seat + Vector3(0, 0.12, 0.65), seat + Vector3(0.85, 0.15, 0.45)], [0.32, 0.36, 0.32], 8, GOLDC, GOLD_DEEP)
	b.ball(seat + Vector3(0, 0.25, 0.05), Vector3(0.85, 0.35, 0.65), Color("e6b23a"), GOLD_DEEP, 10, 4)
	b.emit = 0.15
	b.loft([
		[seat + Vector3(0, 0.35, 0), x * 0.62, z * 0.42, GOLD_DEEP],
		[seat + Vector3(0, 1.0, 0), x * 0.56, z * 0.4, GOLDC],
		[seat + Vector3(0, 1.6, 0), x * 0.72, z * 0.46, GOLDC],
		[seat + Vector3(0, 1.95, 0), x * 0.6, z * 0.4, Color("fff0a6")],
		[seat + Vector3(0, 2.1, 0), x * 0.2, z * 0.2, SKIN]], 12)
	b.emit = 0.3
	b.tube([seat + Vector3(-0.6, 1.55, 0.35), seat + Vector3(0, 1.05, 0.48), seat + Vector3(0.6, 0.65, 0.3)], [0.1], 6, SAPPHIRE, SAPPHIRE)
	b.emit = 0.0
	var head := seat + Vector3(0, 2.5, 0.02)
	b.tube([seat + Vector3(0, 1.95, 0), head], [0.17, 0.17], 8, SKIN, SKIN)
	b.ball(head, Vector3(0.42, 0.47, 0.42), SKIN, SKIN_DEEP, 12, 7)
	for e: float in [-1.0, 1.0]:
		b.ball(head + Vector3(e * 0.15, 0.05, 0.37), Vector3(0.07, 0.05, 0.03), Color("1a1a2a"), Color("1a1a2a"), 6, 3)
	b.emit = 0.45
	b.ball(head + Vector3(0, 0.12, 0.4), Vector3(0.05, 0.06, 0.03), Color("ffe080"), Color("ffe080"), 5, 3)
	b.tube(_ring(head + Vector3(0, 0.3, 0), 0.44, 0.44, 14), [0.07], 5, GOLDC, GOLDC)
	var crown := head + Vector3(0, 0.38, -0.02)
	b.tube([crown, crown + Vector3.UP * 0.4, crown + Vector3.UP * 0.85, crown + Vector3.UP * 1.35, crown + Vector3.UP * 1.95], [0.4, 0.3, 0.2, 0.11, 0.015], 10, GOLDC, Color("fff4c0"))
	for k in 4:
		var y := 0.2 + 0.38 * float(k)
		b.ball(crown + Vector3.UP * y, Vector3(0.38 - 0.08 * float(k), 0.06, 0.38 - 0.08 * float(k)), Color("fff4c0"), GOLD_DEEP, 8, 2)
	for e: float in [-1.0, 1.0]:
		b.cone(head + Vector3(e * 0.42, 0.05, -0.05), head + Vector3(e * 0.72, 0.55, -0.12), 0.1, 4, GOLDC, Color("fff4c0"))
	for e: float in [-1.0, 1.0]:
		var sh := seat + Vector3(e * 0.78, 1.82, 0)
		b.ball(sh, Vector3(0.36, 0.24, 0.32), GOLDC, GOLD_DEEP, 8, 4)
		b.cone(sh + Vector3(e * 0.2, 0.05, 0), sh + Vector3(e * 0.65, 0.4, 0), 0.14, 4, GOLDC, Color("fff4c0"))
	b.emit = 0.0
	var ls := seat + Vector3(-0.82, 1.7, 0)
	b.tube([ls, ls + Vector3(-0.35, -0.7, 0.2), ls + Vector3(-0.15, -1.25, 0.55)], [0.18, 0.16, 0.14], 8, SKIN, SKIN_DEEP)
	b.ball(ls + Vector3(-0.15, -1.3, 0.6), Vector3.ONE * 0.18, SKIN, SKIN_DEEP, 8, 4)
	var rs := seat + Vector3(0.82, 1.7, 0)
	var elbow := rs + Vector3(0.6, 0.85, 0.15)
	var hand := Vector3(1.62, 8.75, -0.35) + Vector3.DOWN * 0.35
	b.tube([rs, elbow, hand], [0.19, 0.16, 0.14], 8, SKIN, SKIN_DEEP)
	b.emit = 0.4
	for p in [elbow + Vector3.DOWN * 0.05, hand + Vector3.DOWN * 0.25]:
		b.ball(p, Vector3(0.2, 0.1, 0.2), GOLDC, GOLD_DEEP, 8, 3)
	b.emit = 0.0
	b.ball(hand, Vector3.ONE * 0.2, SKIN, SKIN_DEEP, 8, 4)
	return b.commit()


static func _vajra() -> Mesh:
	var b := K2.Build.new()
	b.emit = 0.55
	b.ball(Vector3.ZERO, Vector3(0.2, 0.26, 0.2), Color("9cc8ff"), SAPPHIRE, 10, 5)
	for e: float in [-1.0, 1.0]:
		var up := Vector3.UP * e
		b.ball(up * 0.3, Vector3(0.26, 0.09, 0.26), GOLDC, GOLD_DEEP, 10, 3)
		b.tube([up * 0.3, up * 0.48], [0.13, 0.22], 8, GOLDC, GOLDC)
		var tip := up * 1.12
		b.cone(up * 0.45, tip, 0.11, 6, GOLDC, Color("fff6d0"))
		for k in 4:
			var a := TAU * float(k) / 4.0 + PI * 0.25
			var out := Vector3(cos(a), 0, sin(a))
			var path := GodRangedKit.Build.bezier(up * 0.48 + out * 0.18, up * 0.78 + out * 0.48, tip * 0.96, 6)
			b.tube(path, [0.06, 0.055, 0.045, 0.035, 0.025, 0.018, 0.01], 5, GOLDC, Color("fff6d0"))
	b.emit = 0.0
	return b.commit()


static func _spear() -> Mesh:
	var b := K2.Build.new()
	b.emit = 0.75
	b.cone(Vector3(0, 0.75, 0), Vector3.ZERO, 0.16, 6, Color("8cc0ff"), Color("ffffff"))
	for e: float in [-1.0, 1.0]:
		b.tube(GodRangedKit.Build.bezier(Vector3(e * 0.08, 0.8, 0), Vector3(e * 0.36, 0.6, 0), Vector3(e * 0.24, 0.12, 0), 5), [0.06, 0.05, 0.04, 0.03, 0.02, 0.01], 5, Color("8cc0ff"), Color("eaf4ff"))
	b.emit = 0.4
	b.ball(Vector3(0, 0.85, 0), Vector3(0.2, 0.1, 0.2), GOLDC, GOLD_DEEP, 8, 3)
	b.emit = 0.1
	b.tube([Vector3(0, 0.9, 0), Vector3(0, 3.4, 0)], [0.055, 0.05], 6, GOLDC, GOLD_DEEP)
	b.emit = 0.4
	b.ball(Vector3(0, 3.42, 0), Vector3.ONE * 0.09, GOLDC, GOLD_DEEP, 6, 3)
	return b.commit()
