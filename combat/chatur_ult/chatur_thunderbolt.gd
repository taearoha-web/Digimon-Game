extends "res://combat/chatur_ult/_chatur_ult.gd"

const K2 := preload("res://combat/god_art/_kit_ranged.gd")
const COAT := Color("3c4866")
const COAT_DEEP := Color("222a3e")
const LIME := Color("b6ff3a")
const GOLDC := Color("ffcc3a")
const GOLD_DEEP := Color("b07a14")
const SKIN := Color("f0c8a0")
const CLOUD := Color("7a8498")
const CLOUD_DEEP := Color("2a3040")
const LOOK := {"tint": Color.WHITE, "ember": Color(1.0, 1.0, 1.0), "glow": Color("d8ff8a"), "shadow": Color("2a2f48"), "rim": 0.7}
const BOLT := {"c_core": Color("ffffff"), "c_mid": Color("d4ff6a"), "c_edge": Color("4a9a10")}

const LEAN := 0.42
const MUZZLES := [Vector3(-2.75, 3.55, 3.35), Vector3(2.75, 3.55, 3.35)]

static var _meshes := {}


static func warm() -> void:
	for kind in ["thunder_god", "cloud"]:
		mesh_of(kind)


static func mesh_of(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"thunder_god": _meshes[kind] = _god()
			"cloud": _meshes[kind] = _cloud()
	return _meshes.get(kind)


func god_art(g: GodRangedKit, life: float) -> void:
	var s := maxf(god_fit(8.5) * 1.15, 0.82)
	var lean := Basis(Vector3.RIGHT, LEAN)
	var tilt := Vector3(LEAN, 0, 0)
	var rise := {"grow": 0.45, "from": 0.5, "travel": lean * Vector3.UP * 1.6 * s, "tw": Vector2(0.0, 0.5), "ease": 2, "fin": 0.12, "fout": 0.55}
	var base := lean * Vector3(0, -1.6 * s, 0)
	var up := base + lean * Vector3.UP * 1.6 * s
	g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 17, "p1": 12.0, "p2": 0.25, "gain": 0.75}), up + lean * (Vector3(0, 5.2, -1.6) * s), Vector3.ONE * 4.2 * s, tilt, 0.1, life - 0.2,
		{"spin": Vector3(0, 0, 0.5), "grow": 0.4, "from": 0.2, "fin": 0.1, "fout": 0.5, "priority": -1})
	g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 2, "p1": 10.0, "p2": 0.35, "gain": 0.4}), up + lean * (Vector3(0, 5.2, -1.8) * s), Vector3.ONE * 6.0 * s, tilt, 0.15, life - 0.3,
		{"grow": 0.4, "from": 0.2, "fin": 0.1, "fout": 0.5, "priority": -2})
	g.add(mesh_of("cloud"), K2.SOLID, LOOK.merged({"glow": Color("c8ff6a"), "rim": 0.9}), base, Vector3.ONE * s, tilt, 0.04, life - 0.04, rise.merged({"bob": 0.05}))
	g.add(mesh_of("thunder_god"), K2.SOLID, LOOK, base, Vector3.ONE * s, tilt, 0.12, life - 0.12, rise.merged({"bob": 0.08}))
	for k in MUZZLES.size():
		var at: Vector3 = up + lean * ((MUZZLES[k] as Vector3) * s) + Vector3(0, 0, 0.3 * s)
		g.add(K2.mesh("quad"), K2.GLOW, BOLT.merged({"mode": 17, "p1": 6.0, "p2": 0.3, "gain": 1.1}), at, Vector3.ONE * 1.3 * s, tilt + Vector3(-0.6, 0, 0), 0.4 + 0.1 * float(k), life - 0.8,
			{"spin": Vector3(0, 0, 1.6 * (1.0 if k == 0 else -1.0)), "grow": 0.2, "from": 0.2, "fin": 0.05, "fout": 0.4})
		g.add(K2.mesh("quad"), K2.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.2}), at, Vector3.ONE * 1.6 * s, Vector3.ZERO, 0.45, life - 0.9,
			{"fin": 0.05, "fout": 0.3})
	var n := 3 if K2.lean() else 7
	for k in n:
		var a := TAU * float(k) / float(n) + 0.3
		var at := up + lean * (Vector3(sin(a) * 3.0, 1.2 + 0.4 * sin(a * 2.0), cos(a) * 1.4) * s)
		g.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 1.3}), at, Vector3(0.6, 0.3, 0.6) * s, Vector3(0, a, PI * 0.5 + 0.6 * cos(a)), 0.3 + 0.25 * float(k), 0.22,
			{"fin": 0.01, "fout": 0.08})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var cap := 6 if K2.lean() else 12
	var count := mini(live.size(), cap)
	for i in count:
		var foe := live[i]
		var g := root(foot(foe), 1.3, "Thunder%d" % index)
		if not g:
			continue
		var h := height(foe)
		var r := 1.0 + Kit.body(foe)
		if index != 1:
			g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 17, "p1": 10.0, "p2": 0.0, "gain": 0.85}), Vector3.UP * 6.5, Vector3.ONE * (0.9 + 0.5 * r), K2.FLAT, 0.0, 0.5,
				{"spin": Vector3(0, 2.4, 0), "grow": 0.1, "from": 0.3, "fin": 0.02, "fout": 0.2})
			g.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 0.85}), Vector3.UP * 0.1, Vector3(0.9, 0.72, 0.9), Vector3(0, 0.5 * float(i), 0), 0.02, 0.36,
				{"fin": 0.01, "fout": 0.12})
		if index == 2:
			g.add(K2.mesh("bolt"), K2.GLOW, MAIN.merged({"mode": 13, "gain": 0.8}), Vector3(0.5, 0.1, -0.3), Vector3(0.9, 0.78, 0.9), Vector3(0, 1.3 + 0.5 * float(i), 0.12), 0.1, 0.3,
				{"fin": 0.01, "fout": 0.12})
			g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 17, "p1": 6.0, "p2": 0.2, "gain": 0.8}), Vector3.UP * 0.1, Vector3.ONE * (1.2 + 0.6 * r), K2.FLAT, 0.05, 0.9,
				{"spin": Vector3(0, -1.5, 0), "fin": 0.02, "fout": 0.4})
			g.add(K2.mesh("quad"), K2.VEIL, SHADE.merged({"mode": 7, "gain": 0.9}), Vector3.UP * 0.05, Vector3.ONE * (2.2 + r), K2.FLAT, 0.05, 1.2,
				{"fin": 0.02, "fout": 0.5})
		if index == 1 and i + 1 < count:
			var other := live[i + 1]
			_link(g, Vector3.UP * h, foot(other) - foot(foe) + Vector3.UP * height(other), 1.3, 0.0, 0.34)
		if index == 1 and i == 0:
			g.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 0.85}), Vector3.UP * 0.1, Vector3(0.9, 0.72, 0.9), Vector3.ZERO, 0.0, 0.3,
				{"fin": 0.01, "fout": 0.12})
		g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 1, "p1": 1.0, "gain": 0.75}), Vector3.UP * 0.12, Vector3.ONE * (1.6 + r), K2.FLAT, 0.05, 0.5,
			{"fin": 0.01, "fout": 0.2})
		g.add(K2.mesh("quad"), K2.GLOW, BOLT.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 0.7}), Vector3.UP * h, Vector3.ONE * minf(h * 0.9, 0.6 + 0.4 * r), Vector3.ZERO, 0.04, 0.3,
			{"fin": 0.01, "fout": 0.2})


func _link(g: GodRangedKit, a: Vector3, b: Vector3, width: float, start: float, seconds: float) -> void:
	var d := b - a
	var length := d.length()
	if length < 0.3:
		return
	var y := d / length
	var x := y.cross(cam_dir)
	if x.length_squared() < 0.001:
		x = y.cross(Vector3.UP)
	x = x.normalized()
	var z := x.cross(y).normalized()
	var angles := Basis(x, y, z).get_euler()
	g.add(K2.mesh("quad"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 0.9}), (a + b) * 0.5, Vector3(width * 0.5, length * 0.5, 1.0), angles, start, seconds,
		{"fin": 0.01, "fout": 0.12})


func finale_art(live: Array[Node3D]) -> void:
	var g := root(mid, 2.4, "Railgun")
	if not g:
		return
	var fit := GodSkillArt.fit(_field, mid, 12.0, 0.6)
	for k in 3:
		var y := (5.0 + 2.6 * float(k)) * fit
		g.add(K2.mesh("quad"), K2.GLOW, (BOLT if k != 1 else GOLD).merged({"mode": 17, "p1": [12.0, 8.0, 16.0][k], "p2": 0.0, "gain": 0.6}), Vector3.UP * y, Vector3.ONE * (3.0 - 0.7 * float(k)), K2.FLAT, 0.03 * float(k), 1.0,
			{"spin": Vector3(0, 2.0 * (1.0 if k % 2 == 0 else -1.0), 0), "grow": 0.12, "from": 0.2, "fin": 0.02, "fout": 0.4})
	g.add(K2.mesh("column"), K2.GLOW, MAIN.merged({"mode": 3, "p1": 6.0, "p2": 1.2, "gain": 0.45}), Vector3.ZERO, Vector3(1.4, 14.0 * fit, 1.4), Vector3.ZERO, 0.0, 0.55,
		{"fin": 0.01, "fout": 0.35, "to": Vector3(1.4, 1.0, 1.4)})
	g.add(K2.mesh("column"), K2.GLOW, CORE.merged({"mode": 3, "p1": 8.0, "p2": 1.5, "gain": 0.4}), Vector3.ZERO, Vector3(0.6, 14.0 * fit, 0.6), Vector3.ZERO, 0.0, 0.5,
		{"fin": 0.01, "fout": 0.3})
	for k in (2 if K2.lean() else 4):
		var a := TAU * float(k) / 4.0
		g.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 0.85}), Vector3(sin(a), 0, cos(a)) * 1.2, Vector3(1.0, 1.4 * fit, 1.0), Vector3(0, a, 0), 0.03 * float(k), 0.4,
			{"fin": 0.01, "fout": 0.12})
	g.add(K2.mesh("quad"), K2.VEIL, SHADE.merged({"mode": 7, "gain": 1.0}), Vector3.UP * 0.06, Vector3.ONE * 5.0, K2.FLAT, 0.0, 2.1,
		{"fin": 0.02, "fout": 0.8})
	g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 17, "p1": 12.0, "p2": 0.0, "gain": 0.85}), Vector3.UP * 0.1, Vector3.ONE * 4.0, K2.FLAT, 0.0, 1.6,
		{"spin": Vector3(0, -0.8, 0), "fin": 0.02, "fout": 0.7})
	g.add(K2.mesh("quad"), K2.GLOW, MAIN.merged({"mode": 1, "p1": 1.0, "p2": 0.6, "gain": 0.65}), Vector3.UP * 0.2, Vector3.ONE * ChaturSkillData.REACH * 0.8, K2.FLAT, 0.05, 0.8,
		{"fin": 0.01, "fout": 0.3})
	for i in mini(live.size(), 6 if K2.lean() else 12):
		var foe := live[i]
		var d := foot(foe) - mid
		var length := d.length()
		if length > 0.6:
			g.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 0.85}), Vector3.UP * 0.3, Vector3(0.8, length / 9.0, 0.8), Vector3(-PI / 2, atan2(-d.x, -d.z), 0), 0.05, 0.32,
				{"fin": 0.01, "fout": 0.12})
		var f := root(foot(foe), 1.0, "RailHit")
		if f:
			f.add(K2.mesh("bolt"), K2.GLOW, BOLT.merged({"mode": 13, "gain": 0.8}), Vector3.UP * 0.1, Vector3(0.7, 0.4, 0.7), Vector3(0, 0.9 * float(i), 0), 0.1, 0.28,
				{"fin": 0.01, "fout": 0.1})


static func _god() -> Mesh:
	var b := K2.Build.new()
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	b.loft([
		[Vector3(0, 0.6, -0.1), x * 1.7, z * 1.2, COAT_DEEP],
		[Vector3(0, 1.6, 0), x * 1.35, z * 0.95, COAT],
		[Vector3(0, 2.6, 0), x * 1.05, z * 0.75, COAT],
		[Vector3(0, 3.6, 0), x * 1.15, z * 0.78, COAT],
		[Vector3(0, 4.4, 0), x * 1.35, z * 0.8, COAT],
		[Vector3(0, 4.75, 0), x * 0.9, z * 0.6, COAT_DEEP],
		[Vector3(0, 4.95, 0), x * 0.3, z * 0.3, SKIN]], 12)
	b.emit = 0.85
	b.tube(_ring(Vector3(0, 0.65, -0.1), 1.72, 1.22, 18), [0.09], 5, LIME, LIME)
	b.tube(_ring(Vector3(0, 2.55, 0), 1.08, 0.78, 16), [0.08], 5, LIME, LIME)
	for e: float in [-1.0, 1.0]:
		b.tube([Vector3(e * 0.25, 4.75, 0.62), Vector3(e * 0.55, 3.8, 0.8), Vector3(e * 0.4, 2.7, 0.78), Vector3(e * 0.5, 0.8, 1.2)], [0.07], 5, LIME, LIME)
	b.emit = 0.3
	b.ball(Vector3(0, 3.95, 0.55), Vector3(0.75, 0.6, 0.32), GOLDC, GOLD_DEEP, 12, 5)
	b.emit = 0.9
	b.ball(Vector3(0, 4.0, 0.86), Vector3(0.2, 0.26, 0.08), LIME, LIME, 8, 4)
	b.emit = 0.0
	for e: float in [-1.0, 1.0]:
		var sh := Vector3(e * 1.3, 4.45, 0)
		b.emit = 0.25
		b.ball(sh, Vector3(0.55, 0.38, 0.5), GOLDC, GOLD_DEEP, 10, 4)
		b.emit = 0.8
		b.cone(sh + Vector3(e * 0.2, 0.2, 0), sh + Vector3(e * 0.75, 0.75, -0.1), 0.14, 4, LIME, Color("f4ffd8"))
		b.emit = 0.0
	var head := Vector3(0, 5.55, 0.08)
	b.tube([Vector3(0, 4.8, 0), head], [0.24, 0.24], 8, SKIN, SKIN)
	b.ball(head, Vector3(0.55, 0.6, 0.55), SKIN, Color("c8946a"), 12, 7)
	b.emit = 1.0
	for e: float in [-1.0, 1.0]:
		b.ball(head + Vector3(e * 0.2, 0.05, 0.48), Vector3(0.12, 0.06, 0.04), Color("eaffb0"), Color("eaffb0"), 6, 3)
	b.emit = 0.0
	b.tube([Vector3(-0.55, 4.85, 0.25), Vector3(0, 4.95, 0.52), Vector3(0.55, 4.85, 0.25)], [0.2, 0.22, 0.2], 6, Color("c02a2a"), Color("8a1a1a"))
	b.tube([Vector3(0.45, 4.85, 0.0), Vector3(0.9, 4.6, -0.6), Vector3(1.5, 4.3, -1.3)], [0.18, 0.14, 0.06], 5, Color("c02a2a"), Color("8a1a1a"))
	b.ball(head + Vector3(0, 0.42, 0), Vector3(1.45, 0.08, 1.35), COAT_DEEP, COAT, 16, 3)
	b.tube([head + Vector3(0, 0.42, 0), head + Vector3(0, 0.95, -0.02), head + Vector3(0, 1.15, -0.04)], [0.6, 0.5, 0.38], 12, COAT, COAT_DEEP)
	b.emit = 0.5
	b.tube(_ring(head + Vector3(0, 0.55, -0.01), 0.59, 0.59, 16), [0.07], 5, GOLDC, GOLDC)
	b.emit = 0.85
	b.feather(head + Vector3(0.45, 0.6, -0.1), Vector3(0.5, 1.1, -0.4), 0.35, Vector3(0, 0, 1), LIME, Color("f4ffd8"))
	b.emit = 0.0
	for k in 2:
		var e := -1.0 if k == 0 else 1.0
		var sh := Vector3(e * 1.3, 4.3, 0.1)
		var elbow := Vector3(e * 2.0, 3.85, 1.15)
		var hand := Vector3(e * 2.4, 3.6, 2.05)
		b.tube([sh, elbow, hand], [0.3, 0.26, 0.22], 8, COAT, COAT_DEEP)
		b.emit = 0.85
		b.tube(_ring_around(elbow + (hand - elbow) * 0.75, (hand - elbow).normalized(), 0.25, 10), [0.05], 4, LIME, LIME)
		b.emit = 0.0
		b.ball(hand, Vector3.ONE * 0.26, Color("2a2a2a"), Color("101010"), 8, 4)
		_revolver(b, hand, (MUZZLES[k] as Vector3))
	return b.commit()


static func _revolver(b: GodRangedKit.Build, hand: Vector3, muzzle: Vector3) -> void:
	var dir := (muzzle - hand).normalized()
	var drum := hand + dir * 0.45 + Vector3.UP * 0.18
	b.tube([hand + Vector3.UP * 0.1, hand - Vector3.UP * 0.55 - dir * 0.15], [0.16, 0.14], 6, Color("5a2a14"), Color("3a1a0a"))
	b.emit = 0.3
	b.ball(drum, Vector3(0.36, 0.36, 0.36), GOLDC, GOLD_DEEP, 10, 5)
	b.tube(_ring_around(drum, dir, 0.37, 12), [0.05], 4, Color("fff0a6"), Color("fff0a6"))
	b.emit = 0.0
	b.tube([drum, muzzle + Vector3.UP * 0.18], [0.2, 0.17], 8, Color("2a2e3a"), Color("1a1c24"))
	b.emit = 0.6
	b.tube([drum + dir * 0.4 + Vector3.UP * 0.22, muzzle + Vector3.UP * 0.4], [0.05, 0.04], 4, GOLDC, GOLDC)
	b.emit = 0.95
	b.tube(_ring_around(muzzle + Vector3.UP * 0.18, dir, 0.21, 12), [0.06], 4, LIME, LIME)
	b.emit = 0.0


static func _ring(c: Vector3, rx: float, rz: float, n: int) -> Array:
	var out := []
	for k in n + 1:
		var a := TAU * float(k) / float(n)
		out.append(c + Vector3(sin(a) * rx, 0, cos(a) * rz))
	return out


static func _ring_around(c: Vector3, axis: Vector3, r: float, n: int) -> Array:
	var u := axis.cross(Vector3.UP if absf(axis.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT).normalized()
	var w := axis.cross(u).normalized()
	var out := []
	for k in n + 1:
		var a := TAU * float(k) / float(n)
		out.append(c + (u * cos(a) + w * sin(a)) * r)
	return out


static func _cloud() -> Mesh:
	var b := K2.Build.new()
	var puffs := [[Vector3(0, 1.1, 0), Vector3(2.4, 1.2, 1.8)], [Vector3(-2.2, 0.9, 0.4), Vector3(1.5, 1.0, 1.3)], [Vector3(2.2, 0.9, 0.4), Vector3(1.5, 1.0, 1.3)],
		[Vector3(-1.1, 1.3, 1.3), Vector3(1.2, 0.9, 1.0)], [Vector3(1.2, 1.3, 1.3), Vector3(1.2, 0.9, 1.0)], [Vector3(-3.3, 0.7, -0.4), Vector3(1.1, 0.75, 1.0)],
		[Vector3(3.3, 0.7, -0.4), Vector3(1.1, 0.75, 1.0)], [Vector3(0, 0.8, -1.4), Vector3(2.0, 0.9, 1.1)]]
	for p in puffs:
		b.ball(p[0], p[1], CLOUD, CLOUD_DEEP, 12, 6)
	b.emit = 0.9
	for k in 5:
		var a := -1.0 + 0.5 * float(k)
		var c := Vector3(a * 2.6, 0.5 + 0.35 * absf(a), 1.3 - 0.4 * absf(a))
		b.tube([c, c + Vector3(0.3, -0.35, 0.25), c + Vector3(-0.1, -0.7, 0.45)], [0.06, 0.05, 0.01], 4, LIME, Color("f4ffd8"))
	b.emit = 0.0
	return b.commit()
