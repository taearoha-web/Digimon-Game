extends "res://combat/chatur_ult/_chatur_ult.gd"

const SIZE := 1.95

const STAFF_HEAD := Vector3(1.32, 4.95, 0.35)
const HAND := Vector3(-1.05, 2.55, 0.55)
const FIRE := {"c_core": Color("fff2c0"), "c_mid": Color("ff8a2a"), "c_edge": Color("a02a0a")}
const ICE := {"c_core": Color("ffffff"), "c_mid": Color("8ae4ff"), "c_edge": Color("1a5aa8")}
const VOLT := {"c_core": Color("fbfdff"), "c_mid": Color("b89aff"), "c_edge": Color("4a2ab0")}
const ELEMENTS := [FIRE, ICE, VOLT]
const LOOK := {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("d8b4ff"), "shadow": Color("2a1450"), "rim": 0.75}

static var _mage: ArrayMesh

var _scale := SIZE
var _basis := Basis.IDENTITY


static func warm() -> void:
	mage_mesh()


static func mage_mesh() -> ArrayMesh:
	if _mage == null:
		_mage = _build_mage()
	return _mage


static func _build_mage() -> ArrayMesh:
	var b := K.Build.new()
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	var deep := Color("2a1066")
	var violet := Color("5a2ad0")
	var bright := Color("8a5aff")
	var gold := Color("ffc94a")
	var cream := Color("fff1d0")
	var white := Color("f6f2ff")
	b.emit = 0.12
	b.loft([
		[Vector3(0, 0.0, -0.1), x * 1.15, z * 0.85, deep],
		[Vector3(0, 0.55, -0.05), x * 0.9, z * 0.66, deep],
		[Vector3(0, 1.3, 0.0), x * 0.58, z * 0.42, violet],
		[Vector3(0, 1.75, 0.0), x * 0.46, z * 0.34, violet],
		[Vector3(0, 2.35, 0.0), x * 0.56, z * 0.38, bright],
		[Vector3(0, 2.75, 0.0), x * 0.7, z * 0.38, bright],
		[Vector3(0, 2.95, 0.0), x * 0.3, z * 0.24, violet],
		[Vector3(0, 3.05, 0.0), x * 0.14, z * 0.14, violet]], 14)
	b.emit = 0.65
	b.loft([
		[Vector3(0, 0.02, -0.1), x * 1.17, z * 0.87, gold],
		[Vector3(0, 0.22, -0.08), x * 1.06, z * 0.79, gold]], 14)
	b.loft([
		[Vector3(0, 1.62, 0.0), x * 0.5, z * 0.37, gold],
		[Vector3(0, 1.82, 0.0), x * 0.48, z * 0.36, gold]], 14)
	b.quad(Vector3(-0.16, 2.65, 0.4), Vector3(0.16, 2.65, 0.4), Vector3(0.3, 0.05, 0.9), Vector3(-0.3, 0.05, 0.9), gold, gold)
	b.emit = 1.0
	for k in 4:
		var y := 0.45 + 0.5 * float(k)
		b.ball(Vector3(0, y, lerpf(0.86, 0.45, float(k) / 3.0) + 0.04), Vector3.ONE * 0.07, white, Color("d0b0ff"), 6, 4)
	b.emit = 0.55
	for side in [-1.0, 1.0]:
		b.tri(Vector3(0, 2.85, -0.2), Vector3(side * 0.62, 3.55, -0.3), Vector3(side * 0.22, 2.95, 0.0), gold, gold, cream)
		b.tri(Vector3(0, 2.85, -0.2), Vector3(side * 0.22, 2.95, 0.0), Vector3(side * 0.62, 3.55, -0.3), gold, cream, gold)
	b.emit = 0.0
	b.ball(Vector3(0, 3.28, 0.02), Vector3(0.27, 0.3, 0.27), Color("e8c8a8"), Color("c89a80"), 10, 6)
	b.emit = 1.0
	for side in [-1.0, 1.0]:
		b.ball(Vector3(side * 0.1, 3.33, 0.25), Vector3(0.05, 0.035, 0.03), Color.WHITE, Color("e0d0ff"), 6, 3)
	b.emit = 0.35
	b.loft([
		[Vector3(0, 3.18, 0.18), x * 0.24, z * 0.1, white],
		[Vector3(0, 2.8, 0.3), x * 0.22, z * 0.12, white],
		[Vector3(0, 2.3, 0.38), x * 0.14, z * 0.08, white],
		[Vector3(0, 1.95, 0.42), x * 0.01, z * 0.01, white]], 8)
	b.emit = 0.08
	b.loft([
		[Vector3(0, 3.0, -0.05), x * 0.42, z * 0.4, violet],
		[Vector3(0, 3.35, -0.08), x * 0.38, z * 0.38, bright],
		[Vector3(0, 3.55, -0.08), x * 0.46, z * 0.44, deep]], 12)
	b.emit = 0.7
	b.loft([
		[Vector3(0, 3.5, -0.08), x * 0.5, z * 0.48, gold],
		[Vector3(0, 3.66, -0.08), x * 0.46, z * 0.44, gold]], 12)
	b.emit = 0.1
	var hat := K.Build.bezier(Vector3(0, 3.6, -0.08), Vector3(0, 4.7, -0.1), Vector3(-0.35, 5.25, -0.5), 8)
	var hat_r := []
	for i in hat.size():
		hat_r.append(lerpf(0.4, 0.02, float(i) / float(hat.size() - 1)))
	b.tube(hat, hat_r, 10, violet, bright)
	b.emit = 1.0
	b.ball(hat[hat.size() - 1], Vector3.ONE * 0.14, Color.WHITE, Color("ffe8a0"), 6, 4)
	b.emit = 0.12
	b.loft([
		[Vector3(0.6, 2.7, 0.0), x * 0.2, z * 0.2, bright],
		[Vector3(0.95, 3.1, 0.15), x * 0.24, z * 0.24, violet],
		[Vector3(1.22, 3.55, 0.3), x * 0.34, z * 0.3, deep]], 8)
	b.loft([
		[Vector3(-0.6, 2.7, 0.0), x * 0.2, z * 0.2, bright],
		[Vector3(-0.85, 2.55, 0.3), x * 0.24, z * 0.24, violet],
		[Vector3(-1.0, 2.45, 0.5), x * 0.34, z * 0.3, deep]], 8)
	b.emit = 0.7
	b.loft([
		[Vector3(1.22, 3.52, 0.3), x * 0.35, z * 0.31, gold],
		[Vector3(1.24, 3.62, 0.31), x * 0.33, z * 0.3, gold]], 8)
	b.loft([
		[Vector3(-1.0, 2.42, 0.5), x * 0.35, z * 0.31, gold],
		[Vector3(-1.02, 2.5, 0.52), x * 0.33, z * 0.3, gold]], 8)
	b.emit = 0.0
	b.ball(Vector3(1.3, 3.72, 0.34), Vector3.ONE * 0.13, Color("e8c8a8"), Color("c89a80"), 6, 4)
	b.emit = 0.6
	b.tube([STAFF_HEAD + Vector3(0, -4.6, 0), STAFF_HEAD + Vector3(0, -0.35, 0)], [0.06, 0.06], 6, gold, gold)
	for side in [-1.0, 1.0]:
		var claw := K.Build.bezier(STAFF_HEAD + Vector3(0, -0.4, 0), STAFF_HEAD + Vector3(side * 0.42, -0.05, 0), STAFF_HEAD + Vector3(side * 0.12, 0.42, 0), 6)
		b.tube(claw, [0.06, 0.05, 0.045, 0.04, 0.03, 0.02, 0.01], 5, gold, cream)
	b.emit = 1.0
	b.loft([
		[STAFF_HEAD + Vector3(0, -0.34, 0), x * 0.004, z * 0.004, Color("8a5aff")],
		[STAFF_HEAD, x * 0.22, z * 0.22, Color("e8d8ff")],
		[STAFF_HEAD + Vector3(0, 0.38, 0), x * 0.004, z * 0.004, Color.WHITE]], 6)
	b.emit = 0.55
	var book := HAND + Vector3(0, 0.32, 0.05)
	for side in [-1.0, 1.0]:
		b.quad(book, book + Vector3(side * 0.5, 0.12, -0.05), book + Vector3(side * 0.5, 0.12, 0.55), book + Vector3(0, 0, 0.6), Color("6a1a2a"), Color("6a1a2a"))
		b.emit = 0.95
		b.quad(book + Vector3(0, 0.03, 0.03), book + Vector3(side * 0.45, 0.16, -0.01), book + Vector3(side * 0.45, 0.16, 0.5), book + Vector3(0, 0.03, 0.55), cream, Color("fff8e8"))
		b.emit = 0.55
	return b.commit()

const AHEAD := 3.0


func staff_world() -> Vector3:
	return god_spot() + _basis * (STAFF_HEAD * _scale + Vector3(0, 0, AHEAD))


func god_art(g: GodRangedKit, life: float) -> void:
	var fit := GodSkillArt.fit(_field, god_spot() + cam_dir * AHEAD, 10.5, 0.6) if is_instance_valid(_field) else 1.0
	_scale = SIZE * fit
	_basis = Basis(Vector3.UP, atan2(cam_dir.x, cam_dir.z))
	var s := _scale
	var lean := K.lean()
	var hover := Vector3(0, 0.35 * s, AHEAD)
	var back := Vector3(0, 2.7 * s, AHEAD - 0.9)
	g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 4, "p1": 0.75, "gain": 1.0}), back + Vector3(0, 0, -0.05), Vector3.ONE * 2.9 * s, Vector3.ZERO, 0.1, life,
		{"grow": 0.45, "from": 0.1, "fin": 0.2, "fout": 0.5, "priority": -3})
	g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 12.0, "p2": 0.25, "gain": 1.2}), back, Vector3.ONE * 3.2 * s, Vector3.ZERO, 0.1, life,
		{"spin": Vector3(0, 0, 0.35), "fin": 0.15, "fout": 0.5, "priority": -1})
	g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 17, "p1": 10.0, "p2": 0.3, "gain": 1.3}), back + Vector3(0, 0, 0.05), Vector3.ONE * 2.35 * s, Vector3.ZERO, 0.2, life - 0.1,
		{"spin": Vector3(0, 0, -0.6), "fin": 0.15, "fout": 0.5, "priority": -1})
	if not lean:
		g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 17, "p1": 6.0, "p2": 0.35, "gain": 1.1}), back + Vector3(0, 0, 0.1), Vector3.ONE * 1.45 * s, Vector3.ZERO, 0.3, life - 0.2,
			{"spin": Vector3(0, 0, 1.0), "fin": 0.15, "fout": 0.5, "priority": -1})
	for k in 2:
		var y := (0.3 + 2.0 * float(k)) * s
		var r := (1.8 - 0.5 * float(k)) * s
		g.add(K.mesh("quad"), K.GLOW, (MAIN if k % 2 == 0 else GOLD).merged({"mode": 17, "p1": 8.0 + 4.0 * float(k), "p2": 0.3, "gain": 1.1}), Vector3(0, y, 0) + hover, Vector3.ONE * r, K.FLAT,
			0.15 + 0.12 * float(k), life - 0.15 - 0.12 * float(k), {"spin": Vector3(0, 0.7 if k % 2 == 0 else -0.9, 0), "bob": 0.12, "fin": 0.15, "fout": 0.5})
	g.add(mage_mesh(), K.SOLID, LOOK, hover, Vector3.ONE * s, Vector3.ZERO, 0.12, life - 0.1,
		{"grow": 0.35, "from": 0.55, "bob": 0.18, "fin": 0.25, "fout": 0.5})
	g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 2, "billboard": true, "p1": 10.0, "p2": 0.3, "gain": 1.0}), STAFF_HEAD * s + hover, Vector3.ONE * 1.6 * s * 0.6, Vector3.ZERO, 0.3, life - 0.3,
		{"fin": 0.15, "fout": 0.4, "bob": 0.18})
	g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.2}), STAFF_HEAD * s + hover + Vector3(0, 0, 0.2), Vector3.ONE * 1.5 * s * 0.6, Vector3.ZERO, 0.3, life - 0.3,
		{"fin": 0.15, "fout": 0.4, "bob": 0.18, "spin": Vector3(0, 0, 0.8)})
	var n := 3 if lean else 4
	for k in n:
		var a := PI * (0.12 + 0.76 * float(k) / float(n - 1))
		var at := Vector3(cos(a) * 2.4 * s, (1.0 + 2.4 * sin(a)) * s * 0.8, AHEAD + 0.6)
		var el: Dictionary = ELEMENTS[k % 3]
		g.add(K.mesh("quad"), K.GLOW, el.merged({"mode": 2, "billboard": true, "p1": 8.0, "p2": 0.35, "gain": 1.2}), at, Vector3.ONE * 0.75 * s, Vector3.ZERO, 0.35 + 0.05 * float(k), life - 0.4,
			{"bob": 0.3, "fin": 0.15, "fout": 0.4})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var el: Dictionary = ELEMENTS[index % 3]
	var from := staff_world()
	var s := root(from, 0.1, "MageCast%d" % index)
	if s:
		s.add(K.mesh("quad"), K.GLOW, el.merged({"mode": 1, "billboard": true, "p1": 0.8, "gain": 1.1}), Vector3.ZERO, Vector3.ONE * 2.4, Vector3.ZERO, 0.0, 0.45, {"fin": 0.01, "fout": 0.2})
	var fly := 0.22
	for i in live.size():
		if i >= (5 if K.lean() else 8):
			break
		var foe := live[i]
		var at := foot(foe)
		var h := height(foe)
		var f := root(at, 0.1, "MageWave%d" % index)
		if not f:
			continue
		var start := from - at
		var delay := 0.02 * float(i)
		f.add(K.mesh("quad"), K.GLOW, el.merged({"mode": 0, "billboard": true, "p1": 1.2, "gain": 1.3}), start, Vector3.ONE * 0.9, Vector3.ZERO, delay, fly,
			{"travel": Vector3.UP * h - start, "ease": 1, "fin": 0.02, "fout": 0.03})
		var hit := delay + fly
		match index:
			0:
				f.add(K.mesh("quad"), K.GLOW, FIRE.merged({"mode": 8, "billboard": true, "gain": 1.2}), Vector3.UP * h * 0.8, Vector3.ONE * (1.6 + Kit.body(foe)), Vector3.ZERO, hit, 0.7,
					{"grow": 0.12, "from": 0.4, "fin": 0.01, "fout": 0.3})
				f.add(K.mesh("quad"), K.GLOW, FIRE.merged({"mode": 7, "gain": 0.9}), Vector3.UP * 0.05, Vector3.ONE * (1.4 + Kit.body(foe)), K.FLAT, hit, 0.9, {"fin": 0.01, "fout": 0.4})
			1:
				f.add(K.mesh("ice"), K.SOLID, {"tint": Color.WHITE, "ember": Color("d8f6ff"), "glow": Color("9ae8ff"), "shadow": Color("1a3a6a"), "rim": 0.9}, Vector3.ZERO, Vector3.ONE * (0.75 + 0.3 * Kit.body(foe)),
					Vector3(0, K.rand(float(i)) * TAU, 0), hit, 1.1, {"grow": 0.12, "from": 0.1, "fin": 0.01, "fout": 0.35})
				f.add(K.mesh("quad"), K.GLOW, ICE.merged({"mode": 1, "p1": 0.8, "gain": 1.0}), Vector3.UP * 0.1, Vector3.ONE * 2.4, K.FLAT, hit, 0.5, {"fin": 0.01, "fout": 0.2})
			_:
				f.add(K.mesh("bolt"), K.GLOW, VOLT.merged({"mode": 13, "gain": 1.0}), Vector3.ZERO, Vector3(0.35, 0.75, 0.35), Vector3(0, K.rand(float(i) + 2.0) * TAU, 0), hit - 0.05, 0.3,
					{"fin": 0.01, "fout": 0.12})
				f.add(K.mesh("quad"), K.GLOW, VOLT.merged({"mode": 10, "billboard": true, "gain": 1.2}), Vector3.UP * h, Vector3.ONE * (1.8 + Kit.body(foe)), Vector3.ZERO, hit, 0.3,
					{"fin": 0.01, "fout": 0.2})
	if index == 2:
		_arcane_star()


func _arcane_star() -> void:
	var wait := ChaturSkillData.FINALE_AT - float(ChaturSkillData.WAVES[2])
	var fit := GodSkillArt.fit(_field, mid, 8.0, 0.6)
	var at := Vector3.UP * 5.5 * fit
	var g := root(mid, 0.1, "MageStar")
	if not g:
		return
	g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 11, "billboard": true, "p1": 4.0, "p2": 0.25, "gain": 1.1, "prism": 0.3}), at, Vector3.ONE * 3.6, Vector3.ZERO, 0.0, wait + 0.05,
		{"grow": wait, "from": 0.2, "fin": 0.1, "fout": 0.05})
	g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 2, "billboard": true, "p1": 14.0, "p2": 0.35, "gain": 1.2}), at, Vector3.ONE * 2.4, Vector3.ZERO, 0.0, wait + 0.05,
		{"grow": wait, "from": 0.15, "fin": 0.1, "fout": 0.05})
	g.add(K.mesh("quad"), K.GLOW, WHITE.merged({"mode": 10, "billboard": true, "gain": 1.4}), at, Vector3.ONE * 3.0, Vector3.ZERO, 0.1, wait - 0.05,
		{"grow": wait - 0.1, "from": 0.2, "spin": Vector3(0, 0, 1.4), "fin": 0.1, "fout": 0.05})
	for k in 4:
		var a := TAU * float(k) / 4.0 + PI * 0.25
		var from := Vector3(sin(a), 0.3, cos(a)) * ChaturSkillData.REACH * 0.7
		g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 9, "billboard": true, "gain": 1.2}), from, Vector3.ONE * 0.8, Vector3.ZERO, 0.03 * float(k), wait - 0.05,
			{"travel": at - from, "ease": 1, "fin": 0.05, "fout": 0.05})


func finale_art(live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var fit := GodSkillArt.fit(_field, mid, 8.0, 0.6)
	var at := Vector3.UP * 5.5 * fit
	var g := root(mid, 0.1, "MageNova")
	if not g:
		return
	var lean := K.lean()
	g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 1.0}), at, Vector3.ONE * 2.6, Vector3.ZERO, 0.0, 0.3,
		{"scale_curve": [0.0, 0.5, 0.06, 1.3, 0.3, 1.5], "fin": 0.01, "fout": 0.25})
	g.add(K.mesh("quad"), K.GLOW, SHADE.merged({"mode": 1, "billboard": true, "p1": 0.7, "gain": 0.7, "prism": 0.5}), at, Vector3.ONE * 5.0, Vector3.ZERO, 0.02, 0.7,
		{"fin": 0.01, "fout": 0.3})
	g.add(K.mesh("quad"), K.GLOW, SHADE.merged({"mode": 2, "billboard": true, "p1": 18.0, "p2": 0.25, "gain": 0.8}), at, Vector3.ONE * 4.2, Vector3.ZERO, 0.0, 0.9,
		{"grow": 0.25, "from": 0.3, "fin": 0.01, "fout": 0.5, "spin": Vector3(0, 0, 0.6)})
	g.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 4, "p1": 0.9, "gain": 1.0}), Vector3.UP * 0.13, Vector3.ONE * reach * 0.6, K.FLAT, 0.0, 1.6,
		{"grow": 0.3, "from": 0.2, "fin": 0.02, "fout": 0.7, "priority": -1})
	g.add(K.mesh("quad"), K.GLOW, SHADE.merged({"mode": 11, "p1": 5.0, "p2": 0.2, "gain": 0.45, "prism": 0.2}), Vector3.UP * 0.16, Vector3.ONE * reach * 0.5, K.FLAT, 0.0, 1.4,
		{"spin": Vector3(0, 1.6, 0), "fin": 0.02, "fout": 0.6})
	g.add(K.mesh("quad"), K.GLOW, SHADE.merged({"mode": 1, "p1": 0.6, "gain": 0.55, "prism": 0.4}), Vector3.UP * 0.3, Vector3.ONE * reach * 1.05, K.FLAT, 0.1, 0.8,
		{"fin": 0.01, "fout": 0.3})
	var n := 5 if lean else 8
	for k in n:
		var a := TAU * float(k) / float(n) + 0.2
		var out := Vector3(sin(a), -0.3 - 0.3 * K.rand(float(k)), cos(a)).normalized()
		var length := reach * (0.5 + 0.3 * K.rand(float(k) + 7.0))
		g.add(K.mesh("crystal"), K.SOLID, LOOK, at, Vector3.ONE * 0.7, Vector3(K.rand(float(k)) * 2.0, a, 0.0), 0.02, 0.7,
			{"travel": out * length, "ease": 2, "spin": Vector3(4.0, 0, 3.0), "fin": 0.01, "fout": 0.2})
	for i in live.size():
		if i >= (4 if lean else 8):
			break
		var foe := live[i]
		var f := root(foot(foe), 0.1, "MageNovaHit")
		if not f:
			continue
		f.add(K.mesh("quad"), K.GLOW, SHADE.merged({"mode": 2, "billboard": true, "p1": 10.0, "p2": 0.35, "gain": 0.7}), Vector3.UP * height(foe), Vector3.ONE * (1.8 + Kit.body(foe)), Vector3.ZERO, 0.05, 0.5,
			{"grow": 0.1, "from": 0.4, "fin": 0.01, "fout": 0.3})
