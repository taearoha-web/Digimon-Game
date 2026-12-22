extends "res://combat/chatur_ult/_chatur_ult.gd"

const ID := "chatur_infernal_sovereign"
const ARMOR := Color("2a0a10")
const PLATE := Color("6e1220")
const TRIM := Color("e0a63c")
const FIRE := Color("ff4a1a")
const HOT := Color("ffd27a")
const FLAME := {"c_core": Color("fff2b0"), "c_mid": Color("ff6a1a"), "c_edge": Color("8a0e10")}
const EMBER := {"c_core": Color("fff6d0"), "c_mid": Color("ffb040"), "c_edge": Color("b02a10")}

const TALL := 10.0
const BLADE := 3.0

const NEAR := 2.6

static var _sovereign: Mesh
static var _sword: Mesh


static func warm() -> void:
	sovereign_mesh()
	sword_mesh()


func god_art(g: GodRangedKit, life: float) -> void:
	var o := Vector3(0, 0, NEAR)
	var s := GodSkillArt.fit(_field, god_spot() + cam_dir * NEAR, TALL, 0.72)
	var look := {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("ff7a3a"), "shadow": Color("2a1020"), "rim": 0.9}
	g.add(sovereign_mesh(), K.SOLID, look, o + Vector3.DOWN * 3.0 * s, Vector3.ONE * s, Vector3.ZERO, 0.1, life,
		{"grow": 0.45, "from": 0.7, "travel": Vector3.UP * 3.0 * s, "tw": Vector2(0.0, 0.5), "ease": 2, "fin": 0.1, "fout": 0.55})
	g.add(K.mesh("column"), K.GLOW, FLAME.merged({"mode": 14, "p1": 2.2, "p2": 1.2, "gain": 0.85}), o + Vector3(0, 0, -0.6 * s), Vector3(2.6 * s, 4.2 * s, 1.6 * s), Vector3.ZERO, 0.25, life - 0.3,
		{"grow": 0.4, "from": 0.2, "fin": 0.15, "fout": 0.5, "priority": -1})
	g.add(K.mesh("quad"), K.GLOW, EMBER.merged({"mode": 0, "billboard": true, "p1": 1.4, "gain": 1.2}), o + Vector3(0, 4.9 * s, 1.1 * s), Vector3.ONE * 1.3 * s, Vector3.ZERO, 0.5, life - 0.6,
		{"fin": 0.2, "fout": 0.4})
	for sx in [-1.0, 1.0]:
		g.add(K.mesh("quad"), K.GLOW, EMBER.merged({"mode": 10, "billboard": true, "gain": 1.3}), o + Vector3(sx * 0.22 * s, 6.62 * s, 0.75 * s), Vector3.ONE * 0.7 * s, Vector3.ZERO, 0.55, life - 0.6,
			{"fin": 0.1, "fout": 0.4})
	var puffs := 2 if K.lean() else 4
	for k in puffs:
		var t := 0.35 + float(k) * (life - 1.0) / float(puffs)
		for sx in [-1.0, 1.0]:
			g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 8, "billboard": true, "gain": 1.0}), o + Vector3(sx * 1.85 * s, 6.5 * s, 0.1 * s), Vector3.ONE * 1.5 * s, Vector3.ZERO, t, 0.9,
				{"fin": 0.05, "fout": 0.3, "travel": Vector3.UP * 0.8 * s})
		g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 8, "billboard": true, "gain": 1.0}), o + Vector3(0, 7.6 * s, 0.1 * s), Vector3.ONE * 1.6 * s, Vector3.ZERO, t + 0.2, 0.9,
			{"fin": 0.05, "fout": 0.3, "travel": Vector3.UP * 0.9 * s})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var look := _blade_look()
	var n := 0
	for foe in live:
		if n >= (4 if K.lean() else 7):
			break
		n += 1
		var f := root(foot(foe), 1.3, "Sword%d" % index)
		if not f:
			continue
		var tilt := Vector3(0.18 * sin(float(index * 7 + n)), float(n) * 1.3, 0.18 * cos(float(index * 5 + n)))
		var size := (1.25 + 0.25 * float(index)) * (1.0 + 0.3 * Kit.body(foe))
		f.add(sword_mesh(), K.SOLID, look.merged({"motion": 1, "flight": 0.16, "travel": 9.0, "hold": 0.5, "stick": 1.0, "accelerate": 1.0}), Vector3.DOWN * 0.5 * size, Vector3.ONE * size, tilt, 0.0, 0.8,
			{"fin": 0.01, "fout": 0.2})
		var puff := 1.4 + Kit.body(foe)
		f.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 8, "billboard": true, "gain": 0.85}), Vector3.UP * (puff * 0.75 + 0.2), Vector3.ONE * puff, Vector3.ZERO, 0.15, 0.7,
			{"fin": 0.02, "fout": 0.3})
		f.add(K.mesh("quad"), K.GLOW, EMBER.merged({"mode": 1, "p1": 0.7, "gain": 1.0}), Vector3.UP * 0.1, Vector3.ONE * (2.2 + Kit.body(foe)), K.FLAT, 0.15, 0.5,
			{"fin": 0.01, "fout": 0.2})


func finale_art(live: Array[Node3D]) -> void:
	var g := root(mid, 2.8, "Greatsword")
	if not g:
		return
	var reach := ChaturSkillData.REACH
	var fit := GodSkillArt.fit(_field, mid - cam_dir * 2.2, 11.0, 0.75)
	var big := 3.0 * fit
	var plunge := -cam_dir * 2.2 + Vector3.DOWN * 0.9 * big
	g.add(sword_mesh(), K.SOLID, _blade_look().merged({"motion": 1, "flight": 0.2, "travel": 12.0, "hold": 1.7, "stick": 1.0, "accelerate": 1.0}), plunge, Vector3.ONE * big,
		Vector3(0, atan2(cam_dir.x, cam_dir.z), 0), 0.0, 2.4, {"fin": 0.01, "fout": 0.5})
	g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 7, "gain": 1.0}), Vector3.UP * 0.06, Vector3.ONE * reach * 0.6, K.FLAT, 0.18, 2.5,
		{"fin": 0.02, "fout": 0.9})
	g.add(K.mesh("column"), K.GLOW, FLAME.merged({"mode": 14, "p1": 3.0, "p2": 2.0, "gain": 0.5}), -cam_dir * 2.2, Vector3(2.2, 3.6 * fit, 2.2), Vector3.ZERO, 0.22, 1.5,
		{"grow": 0.25, "from": 0.3, "to": Vector3(1.4, 0.8, 1.4), "fin": 0.02, "fout": 0.6})
	g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 1, "p1": 1.2, "p2": 0.5, "gain": 0.8}), Vector3.UP * 0.2, Vector3.ONE * reach * 1.0, K.FLAT, 0.2, 0.9,
		{"fin": 0.01, "fout": 0.3})
	var n := 5 if K.lean() else 9
	for k in n:
		var a := TAU * float(k) / float(n)
		var at := Vector3(sin(a), 0, cos(a)) * reach * (0.25 + 0.5 * K.rand(float(k) + 0.7))
		g.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 8, "billboard": true, "gain": 1.0}), at + Vector3.UP * 1.9, Vector3.ONE * 2.2, Vector3.ZERO, 0.22 + 0.04 * float(k), 0.8,
			{"fin": 0.02, "fout": 0.3, "travel": Vector3.UP * 1.2})
		g.add(K.mesh("quad"), K.GLOW, EMBER.merged({"mode": 9, "billboard": true, "gain": 1.3}), at * 0.6 + Vector3.UP * 0.6, Vector3.ONE * 0.5, Vector3.ZERO, 0.22 + 0.03 * float(k), 1.2,
			{"fin": 0.02, "fout": 0.3, "travel": Vector3(at.x * 0.3, 4.0 + 2.0 * K.rand(float(k)), at.z * 0.3)})
	for foe in live:
		var f := root(foot(foe), 1.2, "SovereignBurn")
		if f:
			f.add(K.mesh("quad"), K.GLOW, FLAME.merged({"mode": 8, "billboard": true, "gain": 0.9}), Vector3.UP * maxf(height(foe), 1.4), Vector3.ONE * (1.7 + Kit.body(foe)), Vector3.ZERO, 0.2, 0.8,
				{"fin": 0.02, "fout": 0.3})


func _blade_look() -> Dictionary:
	return {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("ffb05a"), "shadow": Color("3a1020"), "rim": 0.9}


static func sword_mesh() -> Mesh:
	if _sword:
		return _sword
	var b := K.Build.new()
	b.emit = 1.0
	var rings := []
	var steps := [[0.0, 0.01], [0.4, 0.26], [1.2, 0.34], [2.4, 0.38], [BLADE, 0.4]]
	for i in steps.size():
		var y := float(steps[i][0])
		var w := float(steps[i][1])
		var c := HOT.lerp(FIRE, y / BLADE)
		rings.append([Vector3(0, y, 0), Vector3(w, 0, 0), Vector3(0, 0, w * 0.22), c, 1.0, 1.0])
	b.loft(rings, 4)
	b.emit = 0.0
	b.tube([Vector3(-0.7, BLADE - 0.12, 0), Vector3(-0.35, BLADE + 0.02, 0), Vector3(0, BLADE + 0.05, 0), Vector3(0.35, BLADE + 0.02, 0), Vector3(0.7, BLADE - 0.12, 0)], [0.08, 0.11, 0.14, 0.11, 0.08], 6, TRIM, TRIM)
	b.emit = 1.0
	b.ball(Vector3(-0.74, BLADE - 0.16, 0), Vector3(0.11, 0.11, 0.11), HOT, FIRE, 6, 4)
	b.ball(Vector3(0.74, BLADE - 0.16, 0), Vector3(0.11, 0.11, 0.11), HOT, FIRE, 6, 4)
	b.ball(Vector3(0, BLADE + 0.05, 0.1), Vector3(0.12, 0.12, 0.06), HOT, FIRE, 6, 4)
	b.emit = 0.0
	b.tube([Vector3(0, BLADE + 0.05, 0), Vector3(0, BLADE + 0.75, 0)], [0.07, 0.06], 6, ARMOR, ARMOR)
	b.ball(Vector3(0, BLADE + 0.82, 0), Vector3(0.12, 0.12, 0.12), TRIM, TRIM, 6, 4)
	_sword = b.commit()
	return _sword


static func sovereign_mesh() -> Mesh:
	if _sovereign:
		return _sovereign
	var b := K.Build.new()
	for sx in [-1.0, 1.0]:
		b.tube([Vector3(sx * 0.7, 3.4, 0), Vector3(sx * 0.82, 1.8, 0.12), Vector3(sx * 0.95, 0.25, 0.05)], [0.55, 0.48, 0.42], 8, PLATE, ARMOR)
		b.ball(Vector3(sx * 0.82, 1.85, 0.3), Vector3(0.36, 0.32, 0.3), TRIM, TRIM.darkened(0.3), 8, 4)
		b.ball(Vector3(sx * 0.97, 0.22, 0.38), Vector3(0.44, 0.24, 0.72), PLATE, ARMOR, 8, 4)
	b.loft([[Vector3(0, 3.75, 0), Vector3(1.05, 0, 0), Vector3(0, 0, 0.78), PLATE, 0.0, 1.0],
		[Vector3(0, 2.2, 0), Vector3(1.45, 0, 0), Vector3(0, 0, 1.05), ARMOR, 0.0, 1.0]], 10)
	b.loft([[Vector3(0, 2.32, 0), Vector3(1.47, 0, 0), Vector3(0, 0, 1.07), TRIM, 0.0, 1.0],
		[Vector3(0, 2.18, 0), Vector3(1.5, 0, 0), Vector3(0, 0, 1.1), TRIM.darkened(0.3), 0.0, 1.0]], 10)
	b.loft([[Vector3(0, 3.4, 0), Vector3(0.95, 0, 0), Vector3(0, 0, 0.7), ARMOR, 0.0, 1.0],
		[Vector3(0, 4.5, 0.05), Vector3(1.35, 0, 0), Vector3(0, 0, 0.88), PLATE, 0.0, 1.0],
		[Vector3(0, 5.5, 0), Vector3(1.62, 0, 0), Vector3(0, 0, 0.92), PLATE, 0.0, 1.0],
		[Vector3(0, 6.05, 0), Vector3(0.75, 0, 0), Vector3(0, 0, 0.6), ARMOR, 0.0, 1.0]], 10)
	b.loft([[Vector3(0, 3.72, 0), Vector3(1.02, 0, 0), Vector3(0, 0, 0.76), TRIM, 0.0, 1.0],
		[Vector3(0, 3.42, 0), Vector3(0.98, 0, 0), Vector3(0, 0, 0.74), TRIM.darkened(0.25), 0.0, 1.0]], 10)
	b.tube([Vector3(-0.85, 5.55, 0.8), Vector3(-0.4, 4.6, 0.95), Vector3(0, 4.2, 0.95), Vector3(0.4, 4.6, 0.95), Vector3(0.85, 5.55, 0.8)], [0.08, 0.1, 0.11, 0.1, 0.08], 6, TRIM, TRIM)
	b.emit = 1.0
	b.ball(Vector3(0, 4.95, 0.9), Vector3(0.34, 0.46, 0.16), HOT, FIRE, 8, 5)
	b.emit = 0.0
	for sx in [-1.0, 1.0]:
		b.ball(Vector3(sx * 1.78, 5.72, 0), Vector3(0.88, 0.62, 0.82), PLATE, ARMOR, 10, 5)
		b.loft([[Vector3(sx * 1.78, 5.55, 0), Vector3(0.9, 0, 0), Vector3(0, 0, 0.84), TRIM, 0.0, 1.0],
			[Vector3(sx * 1.78, 5.4, 0), Vector3(0.86, 0, 0), Vector3(0, 0, 0.8), TRIM.darkened(0.3), 0.0, 1.0]], 10)
		for k in 3:
			var base := Vector3(sx * (1.5 + 0.38 * float(k)), 6.15 - 0.05 * float(k), -0.15 + 0.15 * float(k))
			b.cone(base, base + Vector3(sx * 0.35, 0.95 - 0.15 * float(k), 0), 0.17, 5, TRIM, HOT)
	for sx in [-1.0, 1.0]:
		b.tube([Vector3(sx * 1.75, 5.45, 0.05), Vector3(sx * 1.95, 4.6, 0.7), Vector3(sx * 0.42, 4.55, 1.45)], [0.44, 0.38, 0.34], 8, ARMOR, PLATE)
		b.ball(Vector3(sx * 1.95, 4.6, 0.7), Vector3(0.36, 0.34, 0.34), TRIM, TRIM.darkened(0.3), 8, 4)
		b.ball(Vector3(sx * 0.33, 4.55, 1.5), Vector3(0.36, 0.32, 0.32), TRIM, PLATE, 8, 4)
	var hilt := Vector3(0, 4.85, 1.55)
	b.ball(hilt + Vector3.UP * 0.35, Vector3(0.22, 0.22, 0.22), TRIM, TRIM, 8, 4)
	b.tube([hilt + Vector3.UP * 0.3, hilt + Vector3.DOWN * 0.55], [0.1, 0.1], 6, ARMOR, ARMOR)
	b.tube([hilt + Vector3(-1.05, -0.4, 0), hilt + Vector3(-0.45, -0.68, 0), hilt + Vector3(0, -0.72, 0), hilt + Vector3(0.45, -0.68, 0), hilt + Vector3(1.05, -0.4, 0)],
		[0.1, 0.16, 0.2, 0.16, 0.1], 6, TRIM, TRIM)
	b.emit = 1.0
	b.ball(hilt + Vector3(0, -0.72, 0.12), Vector3(0.18, 0.18, 0.08), HOT, FIRE, 6, 4)
	var top := hilt.y - 0.75
	b.loft([[Vector3(0, top, 1.6), Vector3(0.46, 0, 0), Vector3(0, 0, 0.09), FIRE, 1.0, 1.0],
		[Vector3(0, top * 0.45, 1.62), Vector3(0.42, 0, 0), Vector3(0, 0, 0.09), HOT.lerp(FIRE, 0.4), 1.0, 1.0],
		[Vector3(0, 0.05, 1.65), Vector3(0.02, 0, 0), Vector3(0, 0, 0.02), HOT, 1.0, 1.0]], 4)
	b.emit = 0.0
	b.ball(Vector3(0, 6.1, 0), Vector3(0.45, 0.3, 0.42), ARMOR, ARMOR, 8, 4)
	b.ball(Vector3(0, 6.62, 0.05), Vector3(0.62, 0.72, 0.64), PLATE, ARMOR, 10, 6)
	b.ball(Vector3(0, 6.45, 0.48), Vector3(0.42, 0.42, 0.22), ARMOR, ARMOR, 8, 4)
	b.emit = 1.0
	b.ball(Vector3(0, 6.62, 0.62), Vector3(0.38, 0.05, 0.06), HOT, FIRE, 6, 3)
	b.emit = 0.0
	b.loft([[Vector3(0, 7.12, 0.02), Vector3(0.6, 0, 0), Vector3(0, 0, 0.6), TRIM, 0.0, 1.0],
		[Vector3(0, 6.98, 0.02), Vector3(0.64, 0, 0), Vector3(0, 0, 0.64), TRIM.darkened(0.3), 0.0, 1.0]], 10)
	for k in 5:
		var a := -0.9 + 0.45 * float(k)
		var base := Vector3(sin(a) * 0.55, 7.1, cos(a) * 0.55)
		b.cone(base, base + Vector3(sin(a) * 0.1, 0.55 + (0.3 if k == 2 else 0.0), cos(a) * 0.1), 0.13, 4, TRIM, HOT)
	for sx in [-1.0, 1.0]:
		b.tube([Vector3(sx * 0.5, 6.85, 0), Vector3(sx * 1.05, 7.25, -0.1), Vector3(sx * 1.3, 7.95, -0.25), Vector3(sx * 1.15, 8.45, -0.3)], [0.17, 0.14, 0.09, 0.02], 6, TRIM.darkened(0.2), HOT)
	var cape := ARMOR.lerp(PLATE, 0.4)
	for k in 6:
		var x0 := lerpf(-1.7, 1.7, float(k) / 6.0)
		var x1 := lerpf(-1.7, 1.7, float(k + 1) / 6.0)
		var b0 := lerpf(-2.3, 2.3, float(k) / 6.0)
		var b1 := lerpf(-2.3, 2.3, float(k + 1) / 6.0)
		var hem := 0.9 + 0.35 * float(k % 2)
		b.quad(Vector3(x0, 5.75, -0.75), Vector3(x1, 5.75, -0.75), Vector3(b1, hem, -1.35), Vector3(b0, hem, -1.35), cape, cape.darkened(0.3))
		b.emit = 1.0
		var mid_x := (b0 + b1) * 0.5
		b.tri(Vector3(b0, hem, -1.36), Vector3(b1, hem, -1.36), Vector3(mid_x, hem - 0.7, -1.4), FIRE, FIRE, HOT)
		b.emit = 0.0
	_sovereign = b.commit()
	return _sovereign
