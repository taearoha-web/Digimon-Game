extends "res://combat/chatur_ult/_chatur_ult.gd"

const SIZE := 2.05
const AHEAD := 3.0

const HANDS := [Vector3(-1.05, 2.35, 0.45), Vector3(1.05, 2.35, 0.45)]
const SILVER := {"c_core": Color("ffffff"), "c_mid": Color("dbe8ff"), "c_edge": Color("5a6aa8")}
const LOOK := {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("bfe2ff"), "shadow": Color("3a4a7a"), "rim": 0.85}
const MOON_LOOK := {"tint": Color("dfe8ff"), "ember": Color("c8d8ff"), "glow": Color("9ac8ff"), "shadow": Color("4a5890"), "rim": 0.9}

const MOON_R := 2.6
const MOON_FROM := 16.0

static var _goddess: ArrayMesh
static var _moon: ArrayMesh

var _scale := SIZE
var _basis := Basis.IDENTITY


static func warm() -> void:
	goddess_mesh()
	moon_mesh()


static func goddess_mesh() -> ArrayMesh:
	if _goddess == null:
		_goddess = _build_goddess()
	return _goddess


static func moon_mesh() -> ArrayMesh:
	if _moon == null:
		_moon = _build_moon()
	return _moon


static func _build_goddess() -> ArrayMesh:
	var b := K.Build.new()
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	var white := Color("fbfcff")
	var pale := Color("dfe9ff")
	var blue := Color("8fb2f0")
	var deep := Color("4a62b8")
	var gold := Color("ffe39a")
	var skin := Color("fde6dc")
	var hair := Color("cfe6ff")
	b.emit = 0.25
	b.loft([
		[Vector3(0, 0.0, -0.35), x * 0.04, z * 0.04, deep],
		[Vector3(0, 0.25, -0.25), x * 0.55, z * 0.42, blue],
		[Vector3(0, 0.75, -0.1), x * 0.72, z * 0.5, pale],
		[Vector3(0, 1.35, 0.0), x * 0.48, z * 0.34, white],
		[Vector3(0, 1.75, 0.0), x * 0.26, z * 0.2, white],
		[Vector3(0, 2.15, 0.0), x * 0.32, z * 0.22, pale],
		[Vector3(0, 2.45, 0.0), x * 0.42, z * 0.22, white],
		[Vector3(0, 2.6, 0.0), x * 0.14, z * 0.12, skin]], 14)
	b.emit = 0.8
	b.loft([
		[Vector3(0, 1.68, 0.0), x * 0.28, z * 0.215, gold],
		[Vector3(0, 1.8, 0.0), x * 0.27, z * 0.21, gold]], 12)
	b.emit = 1.0
	b.ball(Vector3(0, 1.74, 0.22), Vector3.ONE * 0.07, Color.WHITE, Color("9ad8ff"), 6, 4)
	b.emit = 0.8
	b.loft([
		[Vector3(0, 2.44, 0.0), x * 0.44, z * 0.24, gold],
		[Vector3(0, 2.52, 0.0), x * 0.36, z * 0.21, gold]], 12)
	b.emit = 0.15
	b.ball(Vector3(0, 2.86, 0.02), Vector3(0.24, 0.27, 0.24), skin, Color("f4d2c8"), 10, 6)
	b.emit = 1.0
	for side in [-1.0, 1.0]:
		b.tube([Vector3(side * 0.085, 2.88, 0.225), Vector3(side * 0.035, 2.875, 0.235)], [0.012, 0.012], 4, Color("4a5aa0"), Color("4a5aa0"))
	b.emit = 0.6
	b.loft([
		[Vector3(0, 3.1, -0.02), x * 0.27, z * 0.27, hair],
		[Vector3(0, 2.85, -0.12), x * 0.33, z * 0.26, hair],
		[Vector3(0, 2.3, -0.28), x * 0.36, z * 0.14, hair],
		[Vector3(0, 1.6, -0.42), x * 0.42, z * 0.1, Color("e8f4ff")],
		[Vector3(0, 0.9, -0.58), x * 0.12, z * 0.04, Color("ffffff")]], 10)
	b.emit = 0.95
	var arc := []
	var radii := []
	for i in 15:
		var t := float(i) / 14.0
		var a := lerpf(PI * 1.18, PI * 1.82, t)
		arc.append(Vector3(cos(a) * 0.36, 3.3 + sin(a) * 0.36 + 0.36, 0.06))
		radii.append(0.015 + 0.06 * sin(t * PI))
	b.tube(arc, radii, 6, gold, Color.WHITE)
	b.ball(Vector3(0, 3.06, 0.2), Vector3.ONE * 0.06, Color.WHITE, Color("9ad8ff"), 6, 4)
	b.emit = 0.3
	for side in [-1.0, 1.0]:
		var hand: Vector3 = HANDS[0 if side < 0 else 1]
		b.tube([Vector3(side * 0.36, 2.42, 0.0), Vector3(side * 0.72, 2.18, 0.18), hand], [0.1, 0.085, 0.07], 7, white, pale)
		b.loft([
			[Vector3(side * 0.7, 2.2, 0.18), x * 0.12, z * 0.12, pale],
			[Vector3(side * 0.85, 1.85, 0.2), x * 0.26, z * 0.16, blue],
			[Vector3(side * 0.9, 1.45, 0.15), x * 0.02, z * 0.02, deep]], 7)
		b.emit = 0.2
		b.ball(hand, Vector3.ONE * 0.09, skin, skin, 6, 4)
		b.emit = 0.3
	b.emit = 0.85
	for side in [-1.0, 1.0]:
		var path := K.Build.bezier(Vector3(side * 0.4, 2.45, -0.1), Vector3(side * 2.2, 2.9, -0.2), Vector3(side * 1.5, 0.4, 0.3), 12)
		for i in path.size() - 1:
			var w := 0.16 * (1.0 - float(i) / float(path.size()))
			var c0 := Color("bfe0ff").lerp(Color.WHITE, float(i) / float(path.size()))
			var p0: Vector3 = path[i]
			var p1: Vector3 = path[i + 1]
			b.quad(p0 + Vector3(0, w, 0), p1 + Vector3(0, w * 0.9, 0), p1 - Vector3(0, w * 0.9, 0), p0 - Vector3(0, w, 0), c0, c0)
	return b.commit()


static func _build_moon() -> ArrayMesh:
	var b := K.Build.new()
	b.emit = 0.55
	b.ball(Vector3.ZERO, Vector3.ONE, Color("ffffff"), Color("dfe6f6"), 18, 12)
	b.emit = 0.3
	for k in 9:
		var a := TAU * K.rand(float(k) * 3.3)
		var e := (K.rand(float(k) * 5.1) - 0.5) * 2.2
		var n := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e)).normalized()
		var r := 0.14 + 0.2 * K.rand(float(k) + 0.7)
		b.ball(n * (1.0 - r * 0.35), Vector3.ONE * r, Color("b8c4e0"), Color("a4b2d6"), 8, 5)
	return b.commit()


func _hand_world(side: int) -> Vector3:
	return god_spot() + _basis * ((HANDS[side] as Vector3) * _scale + Vector3(0, 0.9 * _scale, AHEAD))


func god_art(g: GodRangedKit, life: float) -> void:
	var fit := GodSkillArt.fit(_field, god_spot() + cam_dir * AHEAD, 10.0, 0.6) if is_instance_valid(_field) else 1.0
	_scale = SIZE * fit
	_basis = Basis(Vector3.UP, atan2(cam_dir.x, cam_dir.z))
	var s := _scale
	var lean := K.lean()
	var hover := Vector3(0, 0.9 * s, AHEAD)
	var back := Vector3(0, 2.6 * s, AHEAD - 1.0)
	g.add(K.mesh("quad"), K.VEIL, {"c_core": Color("e8f2ff"), "c_mid": Color("4a5ab0"), "c_edge": Color("0a1030"), "mode": 4, "p1": 0.85, "gain": 1.0}, back + Vector3(0, 0, -0.1), Vector3.ONE * 3.0 * s, Vector3.ZERO, 0.1, life,
		{"grow": 0.45, "from": 0.1, "fin": 0.2, "fout": 0.5, "priority": -3})
	g.add(K.mesh("quad"), K.GLOW, SILVER.merged({"mode": 2, "p1": 20.0, "p2": 0.5, "gain": 0.75}), back + Vector3(0, 0.4 * s, -0.05), Vector3.ONE * 2.2 * s, Vector3.ZERO, 0.2, life - 0.1,
		{"grow": 0.4, "from": 0.3, "fin": 0.2, "fout": 0.5, "priority": -2})
	g.add(K.mesh("crescent"), K.SOLID, {"tint": Color.WHITE, "ember": Color("eaf4ff"), "glow": c_main, "shadow": Color("4a5a9a"), "rim": 1.0}, back + Vector3(0, 0.2 * s, 0.3), Vector3.ONE * 1.85 * s,
		Vector3(0, 0, -0.5), 0.15, life - 0.1, {"grow": 0.4, "from": 0.4, "rot_curve": [0.0, 0.0, life, 0.25], "rot_axis": Vector3(0, 0, 1), "fin": 0.2, "fout": 0.5})
	g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 17, "p1": 12.0, "p2": 0.3, "gain": 1.0}), back + Vector3(0, 0, 0.35), Vector3.ONE * 2.5 * s, Vector3.ZERO, 0.25, life - 0.2,
		{"spin": Vector3(0, 0, -0.4), "fin": 0.2, "fout": 0.5, "priority": -1})
	g.add(K.mesh("quad"), K.GLOW, SILVER.merged({"mode": 17, "p1": 16.0, "p2": 0.3, "gain": 1.0}), Vector3(0, 0.7 * s, AHEAD), Vector3.ONE * 1.6 * s, K.FLAT, 0.2, life - 0.2,
		{"spin": Vector3(0, 0.8, 0), "bob": 0.2, "fin": 0.15, "fout": 0.5})
	g.add(goddess_mesh(), K.SOLID, LOOK, hover, Vector3.ONE * s, Vector3.ZERO, 0.1, life - 0.1,
		{"grow": 0.35, "from": 0.6, "travel": Vector3.DOWN * 0.8 * s, "tw": Vector2(0.0, 0.45), "ease": 2, "bob": 0.22, "fin": 0.25, "fout": 0.5})
	for side in 2:
		g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.1}), (HANDS[side] as Vector3) * s + hover + Vector3(0, 0.25 * s, 0.1), Vector3.ONE * 0.9 * s, Vector3.ZERO,
			0.4, life - 0.4, {"bob": 0.22, "fin": 0.15, "fout": 0.4, "spin": Vector3(0, 0, 0.7)})
	for k in (2 if lean else 5):
		var a := PI * (0.1 + 0.8 * float(k) / 4.0)
		var at := Vector3(cos(a) * 2.7 * s, (1.2 + 2.6 * sin(a)) * s, AHEAD + 0.4)
		g.add(K.mesh("quad"), K.GLOW, SILVER.merged({"mode": 10, "billboard": true, "gain": 1.0}), at, Vector3.ONE * 0.6 * s, Vector3.ZERO, 0.3 + 0.07 * float(k), life - 0.4,
			{"bob": 0.25, "fin": 0.15, "fout": 0.4})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var cap := 5 if K.lean() else 8
	match index:
		0:
			for i in live.size():
				if i >= cap:
					break
				var foe := live[i]
				var at := foot(foe)
				var h := height(foe)
				var f := root(at, 0.1, "MoonBlade")
				if not f:
					continue
				var from := _hand_world(i % 2) - at
				var fly := 0.24
				f.add(K.mesh("crescent"), K.SOLID, {"tint": Color.WHITE, "ember": Color("eef6ff"), "glow": c_main, "shadow": Color("4a5a9a"), "rim": 1.0}, from, Vector3.ONE * 0.75,
					Vector3(PI / 2, 0, 0), 0.02 * float(i), fly + 0.05, {"travel": Vector3.UP * h - from, "ease": 1, "spin": Vector3(0, 0, 18.0), "fin": 0.02, "fout": 0.05})
				_moon_hit(f, foe, 0.02 * float(i) + fly)
		1:
			var g := root(mid, 0.1, "MoonSweep")
			if g:
				g.add(K.mesh("crescent"), K.SOLID, {"tint": Color.WHITE, "ember": Color("eef6ff"), "glow": c_main, "shadow": Color("4a5a9a"), "rim": 1.0}, Vector3.UP * 1.0, Vector3.ONE * reach * 0.72,
					Vector3(-PI / 2, 0, 0), 0.0, 0.5, {"spin": Vector3(0, -9.0, 0), "grow": 0.1, "from": 0.4, "fin": 0.04, "fout": 0.15})
				g.add(K.mesh("quad"), K.GLOW, SILVER.merged({"mode": 11, "p1": 6.0, "p2": 0.5, "gain": 0.9}), Vector3.UP * 0.2, Vector3.ONE * reach * 0.85, K.FLAT, 0.0, 0.6,
					{"spin": Vector3(0, -6.0, 0), "fin": 0.04, "fout": 0.3})
			for i in live.size():
				if i >= cap:
					break
				var f := root(foot(live[i]), 0.1, "MoonSweepHit")
				if f:
					_moon_hit(f, live[i], 0.08 + 0.03 * float(i))
		_:
			for i in live.size():
				if i >= cap:
					break
				var foe := live[i]
				var f := root(foot(foe), 0.1, "MoonRain")
				if not f:
					continue
				for k in (1 if K.lean() else 2):
					var off := Vector3((K.rand(float(i * 3 + k)) - 0.5) * 1.2, 0.0, (K.rand(float(i * 5 + k) + 2.0) - 0.5) * 1.2)
					var start := 0.03 * float(i) + 0.08 * float(k)
					f.add(K.mesh("crescent"), K.SOLID, {"tint": Color.WHITE, "ember": Color("eef6ff"), "glow": c_main, "shadow": Color("4a5a9a"), "rim": 1.0}, off + Vector3.UP * 9.0, Vector3.ONE * 0.6,
						Vector3(0, K.rand(float(i + k)) * TAU, 0.3), start, 0.3, {"travel": Vector3.DOWN * 8.4, "ease": 1, "spin": Vector3(0, 0, 10.0), "fin": 0.02, "fout": 0.04})
				_moon_hit(f, foe, 0.03 * float(i) + 0.3)
			_falling_moon()


func _moon_hit(f: GodRangedKit, foe: Node3D, at: float) -> void:
	f.add(K.mesh("quad"), K.GLOW, SILVER.merged({"mode": 1, "billboard": true, "p1": 0.8, "gain": 1.2}), Vector3.UP * height(foe), Vector3.ONE * (1.9 + Kit.body(foe)), Vector3.ZERO, at, 0.4,
		{"fin": 0.01, "fout": 0.2})


func _falling_moon() -> void:
	var wait := ChaturSkillData.FINALE_AT - float(ChaturSkillData.WAVES[2])
	var g := root(mid, 0.1, "MoonFall")
	if not g:
		return
	var land := Vector3.UP * MOON_R * 0.55
	var top := Vector3.UP * MOON_FROM
	g.add(moon_mesh(), K.SOLID, MOON_LOOK, top, Vector3.ONE * MOON_R, Vector3.ZERO, 0.0, wait + 0.25,
		{"travel": land - top, "tw": Vector2(0.0, wait), "ease": 1, "spin": Vector3(0, 0.6, 0.2), "fin": 0.1, "fout": 0.2})
	g.add(K.mesh("quad"), K.GLOW, SHADE.merged({"mode": 2, "billboard": true, "p1": 22.0, "p2": 0.45, "gain": 0.55}), top, Vector3.ONE * MOON_R * 2.0, Vector3.ZERO, 0.0, wait + 0.1,
		{"travel": land - top, "tw": Vector2(0.0, wait), "ease": 1, "fin": 0.1, "fout": 0.1})
	g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 1.4, "gain": 0.6}), Vector3.UP * 0.15, Vector3.ONE * MOON_R * 1.6, K.FLAT, 0.0, wait + 0.1,
		{"grow": wait, "from": 0.2, "fin": 0.2, "fout": 0.1})


func finale_art(live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var lean := K.lean()
	var g := root(mid, 0.1, "MoonLand")
	if not g:
		return
	g.add(moon_mesh(), K.SOLID, MOON_LOOK, Vector3.UP * MOON_R * 0.55, Vector3.ONE * MOON_R, Vector3.ZERO, 0.0, 0.55,
		{"to": Vector3.ONE * 1.25, "fin": 0.01, "fout": 0.35})
	g.add(K.mesh("quad"), K.GLOW, SHADE.merged({"mode": 2, "billboard": true, "p1": 16.0, "p2": 0.45, "gain": 0.6}), Vector3.UP * MOON_R * 0.6, Vector3.ONE * MOON_R * 1.5, Vector3.ZERO, 0.0, 0.45,
		{"scale_curve": [0.0, 0.8, 0.1, 1.2, 0.45, 1.4], "fin": 0.01, "fout": 0.3})
	g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 1.2, "gain": 0.7}), Vector3.UP * 0.06, Vector3.ONE * MOON_R * 2.2, K.FLAT, 0.0, 1.6, {"fin": 0.02, "fout": 0.7, "priority": -1})
	g.add(K.mesh("quad"), K.GLOW, SHADE.merged({"mode": 1, "p1": 0.6, "gain": 0.6}), Vector3.UP * 0.22, Vector3.ONE * reach * 1.0, K.FLAT, 0.05, 0.8, {"fin": 0.01, "fout": 0.3})
	for k in (4 if lean else 6):
		var a := TAU * float(k) / (4.0 if lean else 6.0) + 0.4
		var out := Vector3(sin(a), 0.0, cos(a)) * reach * (0.45 + 0.25 * K.rand(float(k) + 1.1))
		g.add(K.mesh("crescent"), K.SOLID, {"tint": Color.WHITE, "ember": Color("eef6ff"), "glow": c_main, "shadow": Color("4a5a9a"), "rim": 1.0}, Vector3.UP * 1.0, Vector3.ONE * 0.6,
			Vector3(PI / 2, a, 0), 0.02, 0.6, {"travel": out + Vector3.UP * 0.5, "lob": 1.5, "ease": 2, "spin": Vector3(0, 0, 14.0), "fin": 0.01, "fout": 0.2})
	for i in live.size():
		if i >= (4 if lean else 8):
			break
		var f := root(foot(live[i]), 0.1, "MoonLandHit")
		if f:
			f.add(K.mesh("quad"), K.GLOW, SHADE.merged({"mode": 2, "billboard": true, "p1": 12.0, "p2": 0.35, "gain": 0.7}), Vector3.UP * height(live[i]), Vector3.ONE * (1.8 + Kit.body(live[i])),
				Vector3.ZERO, 0.04, 0.55, {"grow": 0.1, "from": 0.4, "fin": 0.01, "fout": 0.3})
